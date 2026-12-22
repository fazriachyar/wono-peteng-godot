class_name DeviceThermalMonitor
extends RefCounted

## Pembaca suhu perangkat & status termal untuk Debug HUD dan Benchmark Runner.
## - Android: Memakai API resmi Android (BatteryManager.EXTRA_TEMPERATURE & PowerManager
##   getCurrentThermalStatus / getThermalHeadroom) lewat built-in AndroidRuntime +
##   JavaClassWrapper Godot 4.8 (tanpa perlu rebuild APK atau izin tambahan).
## - CPU / GPU: Best-effort membaca /sys/class/thermal/thermal_zone*/temp (aman jika
##   diblokir SELinux Android 13-15, otomatis fallback ke Status Termal OS).
## - Throttled setiap 1.5 detik agar beban CPU 0% terhadap frame rate.

const SAMPLE_INTERVAL_MS: int = 1500

static var _initialized: bool = false
static var _is_android: bool = false
static var _has_ar_singleton: bool = false
static var _sdk_int: int = 0
static var _android_runtime: Object = null
static var _app_ctx: Variant = null
static var _power_mgr: Variant = null
static var _battery_mgr: Variant = null
static var _intent_filter_cls: Variant = null

static var _cpu_zone_path: String = ""
static var _gpu_zone_path: String = ""
static var _bat_zone_path: String = ""
static var _last_diag: String = ""

static var _last_sample_ms: int = -100000
static var _cached: Dictionary = {
	"battery_c": -1.0,
	"cpu_c": -1.0,
	"gpu_c": -1.0,
	"thermal_status": -1,
	"thermal_label": "",
	"headroom": -1.0,
	"battery_pct": -1,
}


static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	_is_android = OS.has_feature("android")

	if _is_android:
		_has_ar_singleton = Engine.has_singleton("AndroidRuntime")
		if _has_ar_singleton:
			_android_runtime = Engine.get_singleton("AndroidRuntime")
			if _android_runtime != null:
				if _android_runtime.has_method("getApplicationContext"):
					_app_ctx = _android_runtime.call("getApplicationContext")
				if _app_ctx == null and _android_runtime.has_method("getActivity"):
					_app_ctx = _android_runtime.call("getActivity")
			_intent_filter_cls = JavaClassWrapper.wrap("android.content.IntentFilter")
			var build_ver: Variant = JavaClassWrapper.wrap("android.os.Build$VERSION")
			if build_ver != null:
				var sdk_val: Variant = build_ver.SDK_INT
				if sdk_val != null:
					_sdk_int = int(sdk_val)
			if _app_ctx != null:
				_power_mgr = _app_ctx.getSystemService("power")
				_battery_mgr = _app_ctx.getSystemService("batterymanager")

	_discover_thermal_zones()


static func _discover_thermal_zones() -> void:
	var fallback_cpu: String = ""
	var missing_streak: int = 0
	for i: int in range(64):
		var base: String = "/sys/class/thermal/thermal_zone%d" % i
		var type_path: String = base + "/type"
		var temp_path: String = base + "/temp"
		if not FileAccess.file_exists(type_path):
			missing_streak += 1
			if i >= 12 and missing_streak >= 8:
				break
			continue
		missing_streak = 0
		var ztype: String = _read_text_file(type_path).strip_edges().to_lower()
		if ztype.is_empty():
			continue
		var test_c: float = _read_temp_file(temp_path)
		if test_c < 0.0:
			continue
		if _gpu_zone_path.is_empty() and (
			ztype.contains("gpu") or ztype.contains("kgsl") or ztype.contains("adreno") or ztype.contains("mali")
		):
			_gpu_zone_path = temp_path
		elif _cpu_zone_path.is_empty() and (
			ztype.contains("cpu") or ztype.contains("coretemp") or ztype.contains("x86_pkg") or ztype.contains("k10temp")
		):
			_cpu_zone_path = temp_path
		elif fallback_cpu.is_empty() and (
			ztype.contains("soc") or ztype.contains("tsens") or ztype.contains("ap_") or ztype.contains("acpitz")
		):
			fallback_cpu = temp_path
		elif _bat_zone_path.is_empty() and (ztype.contains("battery") or ztype.contains("batt")):
			_bat_zone_path = temp_path

	if _cpu_zone_path.is_empty() and not fallback_cpu.is_empty():
		_cpu_zone_path = fallback_cpu

	if _bat_zone_path.is_empty():
		var bat_candidates: PackedStringArray = PackedStringArray([
			"/sys/class/power_supply/battery/temp",
			"/sys/class/power_supply/bms/temp",
			"/sys/class/power_supply/BAT0/temp",
		])
		for p: String in bat_candidates:
			if FileAccess.file_exists(p) and _read_temp_file(p) > 0.0:
				_bat_zone_path = p
				break


static func _read_text_file(path: String) -> String:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var txt: String = f.get_as_text()
	f.close()
	return txt


static func _read_temp_file(path: String) -> float:
	if path.is_empty():
		return -1.0
	var raw: String = _read_text_file(path).strip_edges()
	if raw.is_empty() or not raw.is_valid_float():
		return -1.0
	var v: float = float(raw)
	if v <= 0.0:
		return -1.0
	if v >= 10000.0:
		v /= 1000.0
	elif v >= 200.0:
		v /= 10.0
	if v < 5.0 or v > 125.0:
		return -1.0
	return v


static func thermal_status_to_label(status_code: int) -> String:
	match status_code:
		0:
			return "Normal"
		1:
			return "Hangat"
		2:
			return "Sedang"
		3:
			return "Panas"
		4:
			return "Kritis"
		5, 6:
			return "Darurat"
		_:
			return ""


static func force_refresh() -> Dictionary:
	_last_sample_ms = -100000
	return get_snapshot()


static func get_diag_string() -> String:
	_ensure_init()
	return _last_diag


static func get_snapshot() -> Dictionary:
	_ensure_init()
	var now_ms: int = Time.get_ticks_msec()
	if (now_ms - _last_sample_ms) < SAMPLE_INTERVAL_MS:
		return _cached
	_last_sample_ms = now_ms

	var bat_c: float = -1.0
	var bat_pct: int = -1
	var thermal_status: int = -1
	var headroom: float = -1.0
	var diag_parts: PackedStringArray = PackedStringArray()

	if _is_android:
		if not _has_ar_singleton:
			diag_parts.append("AndroidRuntime=MISSING")
		elif _app_ctx == null:
			diag_parts.append("AppContext=NULL")
		else:
			if _intent_filter_cls == null:
				diag_parts.append("IntentFilter=NULL")
			else:
				var filter_obj: Variant = _intent_filter_cls.IntentFilter("android.intent.action.BATTERY_CHANGED")
				if filter_obj == null:
					diag_parts.append("FilterObj=NULL")
				else:
					var bat_intent: Variant = _app_ctx.registerReceiver(null, filter_obj)
					if bat_intent == null:
						diag_parts.append("BatteryIntent=NULL")
					else:
						var raw_tenths: int = int(bat_intent.getIntExtra("temperature", -1))
						if raw_tenths > 0:
							bat_c = float(raw_tenths) / 10.0
						else:
							diag_parts.append("BatTempExtra=%d" % raw_tenths)
						var b_lvl: int = int(bat_intent.getIntExtra("level", -1))
						var b_scale: int = int(bat_intent.getIntExtra("scale", -1))
						if b_lvl >= 0 and b_scale > 0:
							bat_pct = clampi(int(roundf(float(b_lvl) * 100.0 / float(b_scale))), 0, 100)

			if bat_pct < 0 and _battery_mgr != null:
				# BATTERY_PROPERTY_CAPACITY = 4
				var cap_prop: Variant = _battery_mgr.getIntProperty(4)
				if cap_prop != null and int(cap_prop) >= 0 and int(cap_prop) <= 100:
					bat_pct = int(cap_prop)

			if _power_mgr == null:
				diag_parts.append("PowerMgr=NULL")
			else:
				if _sdk_int >= 29 or _sdk_int == 0:
					var st_val: Variant = _power_mgr.getCurrentThermalStatus()
					if st_val != null:
						thermal_status = int(st_val)
					else:
						diag_parts.append("ThermalStatus=NULL")
				if _sdk_int >= 30:
					var hr_val: Variant = _power_mgr.getThermalHeadroom(10)
					if hr_val != null:
						var hr_f: float = float(hr_val)
						if not is_nan(hr_f) and hr_f >= 0.0 and hr_f < 10.0:
							headroom = hr_f

	# Fallback suhu baterai dari sysfs jika Android API tidak tersedia
	if bat_c < 0.0 and not _bat_zone_path.is_empty():
		bat_c = _read_temp_file(_bat_zone_path)

	var cpu_c: float = _read_temp_file(_cpu_zone_path)
	var gpu_c: float = _read_temp_file(_gpu_zone_path)
	if bat_pct < 0:
		var cap_raw: String = _read_text_file("/sys/class/power_supply/battery/capacity").strip_edges()
		if cap_raw.is_empty():
			cap_raw = _read_text_file("/sys/class/power_supply/BAT0/capacity").strip_edges()
		if cap_raw.is_valid_int():
			bat_pct = clampi(int(cap_raw), 0, 100)

	if _is_android and cpu_c < 0.0 and gpu_c < 0.0:
		diag_parts.append("sysfs=blocked")
	if _is_android and _sdk_int > 0:
		diag_parts.append("SDK=%d" % _sdk_int)
	_last_diag = ", ".join(diag_parts)

	_cached = {
		"battery_c": bat_c,
		"cpu_c": cpu_c,
		"gpu_c": gpu_c,
		"thermal_status": thermal_status,
		"thermal_label": thermal_status_to_label(thermal_status),
		"headroom": headroom,
		"battery_pct": bat_pct,
	}
	return _cached


static func format_hud_line() -> String:
	var s: Dictionary = get_snapshot()
	var parts: PackedStringArray = PackedStringArray()

	var bat_c: float = float(s.get("battery_c", -1.0))
	var bat_pct: int = int(s.get("battery_pct", -1))
	if bat_c > 0.0:
		if bat_pct >= 0:
			parts.append("Bat: %.1f°C (%d%%)" % [bat_c, bat_pct])
		else:
			parts.append("Bat: %.1f°C" % bat_c)
	elif bat_pct >= 0:
		parts.append("Bat: %d%%" % bat_pct)

	var cpu_c: float = float(s.get("cpu_c", -1.0))
	var gpu_c: float = float(s.get("gpu_c", -1.0))
	if cpu_c > 0.0:
		parts.append("CPU: %.1f°C" % cpu_c)
	if gpu_c > 0.0:
		parts.append("GPU: %.1f°C" % gpu_c)

	var t_lbl: String = str(s.get("thermal_label", ""))
	var hr: float = float(s.get("headroom", -1.0))
	if not t_lbl.is_empty():
		if hr >= 0.0:
			parts.append("SoC: %s (%d%%)" % [t_lbl, int(roundf(hr * 100.0))])
		else:
			parts.append("SoC: %s" % t_lbl)

	if parts.is_empty():
		return ""
	return "  |  ".join(parts)


static func format_compact_bench() -> String:
	var s: Dictionary = get_snapshot()
	var parts: PackedStringArray = PackedStringArray()
	var bat_c: float = float(s.get("battery_c", -1.0))
	var cpu_c: float = float(s.get("cpu_c", -1.0))
	var gpu_c: float = float(s.get("gpu_c", -1.0))
	var t_lbl: String = str(s.get("thermal_label", ""))
	if bat_c > 0.0:
		parts.append("Bat %.1f°C" % bat_c)
	if cpu_c > 0.0:
		parts.append("CPU %.1f°C" % cpu_c)
	if gpu_c > 0.0:
		parts.append("GPU %.1f°C" % gpu_c)
	if not t_lbl.is_empty() and cpu_c < 0.0 and gpu_c < 0.0:
		parts.append("SoC %s" % t_lbl)
	return " | ".join(parts)
