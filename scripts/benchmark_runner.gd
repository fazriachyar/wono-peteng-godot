class_name BenchmarkRunner
extends CanvasLayer

signal finished()

const WARMUP_SEC: float = 1.5

var active: bool = false

var _main: Node = null
var _stages: Array[Dictionary] = []
var _stage_idx: int = -1
var _stage_elapsed: float = 0.0
var _in_warmup: bool = true

var _frame_ms_samples: PackedFloat32Array = PackedFloat32Array()
var _dc_samples: PackedInt32Array = PackedInt32Array()
var _prim_samples: PackedInt32Array = PackedInt32Array()
var _ram_peak_mb: float = 0.0
var _stage_results: Array[Dictionary] = []

var _saved_state: Dictionary = {}
var _live_ui_accum: float = 0.0
var _last_report_text: String = ""
var _last_saved_paths: PackedStringArray = PackedStringArray()

# UI Nodes
var _hud_bar: PanelContainer = null
var _stage_lbl: Label = null
var _metrics_lbl: Label = null
var _progress_bar: ProgressBar = null
var _result_overlay: Control = null
var _result_box: TextEdit = null
var _copy_btn: Button = null
var _path_lbl: Label = null


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false


func setup(main_node: Node) -> void:
	_main = main_node


func start_benchmark() -> void:
	if active or _main == null:
		return
	active = true
	visible = true
	_stage_results.clear()
	_last_report_text = ""
	_last_saved_paths = PackedStringArray()
	_result_overlay.visible = false
	_hud_bar.visible = true

	# Simpan state lama agar save/progress pemain tidak berubah
	_saved_state = {
		"state": GameManager.state,
		"chapter": GameManager.current_chapter,
		"day": GameManager.current_day,
		"hour": GameManager.hour_of_day,
		"flashlight_on": GameManager.flashlight_on,
		"ch1_sub_zone": GameManager.ch1_sub_zone,
		"ch2_zone": GameManager.ch2_zone,
		"mouse_mode": Input.get_mouse_mode(),
	}

	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Hentikan cutscene / audio sementara agar tidak mengganggu pengukuran
	AudioManager.stop_voice()
	if _main.mobile_hud != null and _main.mobile_hud.has_method("set_benchmark_mode"):
		_main.mobile_hud.call("set_benchmark_mode", true)

	_stages = [
		{
			"id": "indoor_pos",
			"name": "1/4 Indoor Pos Sektor IV & Rak Arsip",
			"duration": 8.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"day": 1,
			"hour": 20.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "forest_grass",
			"name": "2/4 Hutan Terbuka + Rumput Dinamis",
			"duration": 10.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"day": 1,
			"hour": 14.5,
			"flashlight": true,
			"rebuild": false,
		},
		{
			"id": "night_rain",
			"name": "3/4 Malam Hujan Deras + Kabut + Senter",
			"duration": 10.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"day": 4,
			"hour": 22.5,
			"flashlight": true,
			"rebuild": false,
		},
		{
			"id": "ch2_forest",
			"name": "4/4 Hutan Larangan Bab 2 (Kabut Pekat)",
			"duration": 10.0,
			"chapter": GameManager.ChapterId.CHAPTER_2,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
		},
	]

	_stage_idx = -1
	_advance_stage()


func cancel_benchmark() -> void:
	if not active:
		return
	active = false
	_finish_and_restore()


func step(delta: float) -> void:
	if not active or _stage_idx < 0 or _stage_idx >= _stages.size():
		return

	var st: Dictionary = _stages[_stage_idx]
	var dur: float = float(st["duration"])
	_stage_elapsed += delta

	# Gerakkan kamera & pemain sesuai skenario tahap aktif
	_animate_stage_camera(str(st["id"]), _stage_elapsed, dur + WARMUP_SEC)

	if _in_warmup:
		if _stage_elapsed >= WARMUP_SEC:
			_in_warmup = false
			_stage_elapsed = 0.0
			_frame_ms_samples.clear()
			_dc_samples.clear()
			_prim_samples.clear()
			_ram_peak_mb = 0.0
	else:
		var ms: float = maxf(delta * 1000.0, 0.1)
		_frame_ms_samples.append(ms)
		var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var prims: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var ram_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		_dc_samples.append(dc)
		_prim_samples.append(prims)
		if ram_mb > _ram_peak_mb:
			_ram_peak_mb = ram_mb

		if _stage_elapsed >= dur:
			_record_stage_result(st)
			_advance_stage()
			return

	_live_ui_accum += delta
	if _live_ui_accum >= 0.15:
		_live_ui_accum = 0.0
		_update_live_hud(st, dur)


func _advance_stage() -> void:
	_stage_idx += 1
	if _stage_idx >= _stages.size():
		_complete_benchmark()
		return

	var st: Dictionary = _stages[_stage_idx]
	_stage_elapsed = 0.0
	_in_warmup = true
	_frame_ms_samples.clear()
	_dc_samples.clear()
	_prim_samples.clear()
	_ram_peak_mb = 0.0

	GameManager.current_day = int(st["day"])
	GameManager.hour_of_day = float(st["hour"])
	GameManager.flashlight_on = bool(st["flashlight"])
	GameManager.ch1_sub_zone = GameManager.Ch1SubZone.POS_SEKTOR_IV
	GameManager.ch2_zone = GameManager.ForestZone.LOOP_FOREST
	GameManager.horror_tension = 0.25 if str(st["id"]) == "ch2_forest" else 0.0

	var target_chap: GameManager.ChapterId = st["chapter"] as GameManager.ChapterId
	if bool(st["rebuild"]) or GameManager.current_chapter != target_chap:
		GameManager.current_chapter = target_chap
		_main.call("_rebuild_world", target_chap)

	if _main.player != null:
		_main.player.input_locked = true
		_main.player.visible = true
		_main.player.camera.current = true
		if _main.menu_camera != null:
			_main.menu_camera.current = false
		_main.player.call("_apply_flashlight_state")

	_animate_stage_camera(str(st["id"]), 0.0, float(st["duration"]) + WARMUP_SEC)
	_update_live_hud(st, float(st["duration"]))


func _animate_stage_camera(stage_id: String, t: float, total_t: float) -> void:
	if _main == null or _main.player == null:
		return
	var p: Node3D = _main.player as Node3D
	var u: float = clampf(t / maxf(total_t, 0.1), 0.0, 1.0)
	var is_ch2: bool = (stage_id == "ch2_forest")

	match stage_id:
		"indoor_pos":
			# Dalam Pos Sektor IV menghadap rak arsip (-4.04, fy, -0.75) & interior ruangan
			var px: float = lerpf(-1.0, -1.6, sin(u * PI))
			var pz: float = lerpf(-1.6, 0.8, u)
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.35
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, lerpf(deg_to_rad(55.0), deg_to_rad(135.0), u), 0.0)
			if p.has_node("Head"):
				(p.get_node("Head") as Node3D).rotation = Vector3(deg_to_rad(-6.0), 0.0, 0.0)
		"forest_grass":
			# Jalan cepat menyusuri jalan setapak hutan untuk uji chunking, rumput dinamis, & terrain shader
			var pz: float = lerpf(-16.0, -54.0, u)
			var px: float = sin(u * TAU) * 1.4
			var py: float = TerrainBuilder.height_at(px, pz, false)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.5) * 0.65, 0.0)
			if p.has_node("Head"):
				(p.get_node("Head") as Node3D).rotation = Vector3(deg_to_rad(-10.0), 0.0, 0.0)
		"night_rain":
			# Hutan malam hujan deras + kabut + sapuan 360 derajat penuh
			var pz: float = lerpf(-22.0, -48.0, u)
			var px: float = cos(u * TAU) * 1.8
			var py: float = TerrainBuilder.height_at(px, pz, false)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, u * TAU, 0.0)
			if p.has_node("Head"):
				(p.get_node("Head") as Node3D).rotation = Vector3(deg_to_rad(-4.0 + sin(u * TAU) * 8.0), 0.0, 0.0)
		"ch2_forest":
			# Hutan Larangan Bab 2 berkabut pekat + vegetasi terpadat
			var pz: float = lerpf(46.0, 2.0, u)
			var px: float = TerrainBuilder.ch2_trail_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, true)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.5) * 0.75, 0.0)
			if p.has_node("Head"):
				(p.get_node("Head") as Node3D).rotation = Vector3(deg_to_rad(-6.0), 0.0, 0.0)

	if _main.forest_spawner != null:
		_main.forest_spawner.update_player_focus(p.global_position)


func _record_stage_result(st: Dictionary) -> void:
	var n: int = _frame_ms_samples.size()
	if n == 0:
		return

	var sum_ms: float = 0.0
	var max_ms: float = 0.0
	var sorted_ms: Array[float] = []
	sorted_ms.resize(n)
	for i: int in range(n):
		var v: float = _frame_ms_samples[i]
		sum_ms += v
		if v > max_ms:
			max_ms = v
		sorted_ms[i] = v
	sorted_ms.sort()

	var avg_ms: float = sum_ms / float(n)
	var avg_fps: float = 1000.0 / maxf(avg_ms, 0.1)
	var min_fps: float = 1000.0 / maxf(max_ms, 0.1)
	# 1% Low FPS = 1000 / frame time persentil ke-99 (indikator stutter paling akurat)
	var p99_idx: int = clampi(int(floorf(float(n) * 0.99)), 0, n - 1)
	var p99_ms: float = sorted_ms[p99_idx]
	var low1_fps: float = 1000.0 / maxf(p99_ms, 0.1)

	var sum_dc: int = 0
	var max_dc: int = 0
	for dc: int in _dc_samples:
		sum_dc += dc
		if dc > max_dc:
			max_dc = dc
	var avg_dc: float = float(sum_dc) / float(maxi(1, _dc_samples.size()))

	var sum_prim: int = 0
	for pr: int in _prim_samples:
		sum_prim += pr
	var avg_prim: int = int(float(sum_prim) / float(maxi(1, _prim_samples.size())))

	_stage_results.append({
		"name": str(st["name"]),
		"frames": n,
		"avg_fps": avg_fps,
		"low1_fps": low1_fps,
		"min_fps": min_fps,
		"avg_ms": avg_ms,
		"max_ms": max_ms,
		"avg_dc": avg_dc,
		"max_dc": max_dc,
		"avg_prim": avg_prim,
		"ram_mb": _ram_peak_mb,
	})


func _complete_benchmark() -> void:
	active = false
	_hud_bar.visible = false
	_last_report_text = _build_report_text()
	_last_saved_paths = _export_report_txt(_last_report_text)

	_result_box.text = _last_report_text
	if _last_saved_paths.is_empty():
		_path_lbl.text = "Gagal menulis file .txt (gunakan tombol Salin Hasil di bawah)."
	else:
		_path_lbl.text = "Tersimpan ke:\n" + "\n".join(_last_saved_paths)
	_copy_btn.text = "SALIN HASIL (CLIPBOARD)"
	_result_overlay.visible = true


func _build_report_text() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var ts_str: String = "%04d-%02d-%02d %02d:%02d:%02d" % [
		int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1)),
		int(dt.get("hour", 0)), int(dt.get("minute", 0)), int(dt.get("second", 0))
	]
	var app_ver: String = str(ProjectSettings.get_setting("application/config/version", "0.38.0"))
	var eng_v: Dictionary = Engine.get_version_info()
	var godot_ver: String = "%d.%d.%d" % [int(eng_v.get("major", 4)), int(eng_v.get("minor", 8)), int(eng_v.get("patch", 0))]
	var win_sz: Vector2i = DisplayServer.window_get_size()
	var vp: Viewport = get_viewport()
	var sc3d: float = vp.scaling_3d_scale if vp != null else GameManager.gfx_render_scale
	var render_w: int = int(roundf(float(win_sz.x) * sc3d))
	var render_h: int = int(roundf(float(win_sz.y) * sc3d))

	var lines: PackedStringArray = PackedStringArray()
	lines.append("============================================================")
	lines.append("WONO PETENG - LAPORAN BENCHMARK PERFORMA GLES3")
	lines.append("============================================================")
	lines.append("Waktu Uji     : %s" % ts_str)
	lines.append("Versi Game    : v%s (Godot %s | %s)" % [app_ver, godot_ver, RenderingServer.get_current_rendering_method()])
	lines.append("Perangkat     : %s | %s" % [OS.get_name(), OS.get_model_name()])
	lines.append("CPU           : %s (%d core)" % [OS.get_processor_name(), OS.get_processor_count()])
	lines.append("GPU           : %s (%s)" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()])
	lines.append("Resolusi      : Layar %dx%d | Render 3D %dx%d (Skala %.2fx)" % [win_sz.x, win_sz.y, render_w, render_h, sc3d])
	lines.append("Preset Grafis : %s | Max FPS: %d | Shadows: %s | LowFX: %s | Rumput: %.0fm" % [
		GameManager.gfx_preset.to_upper(),
		GameManager.gfx_max_fps,
		"ON" if GameManager.gfx_shadows_enabled else "OFF",
		"ON" if GameManager.gfx_low_fx else "OFF",
		GameManager.gfx_grass_distance
	])
	lines.append("------------------------------------------------------------")

	var total_avg_fps: float = 0.0
	var total_low1: float = 0.0
	var total_dc: float = 0.0
	var peak_dc_all: int = 0
	var peak_ram_all: float = 0.0

	for r: Dictionary in _stage_results:
		lines.append("%s (%d frame)" % [str(r["name"]), int(r["frames"])])
		lines.append("  FPS        : Avg %.1f | 1%% Low %.1f | Min %.1f" % [float(r["avg_fps"]), float(r["low1_fps"]), float(r["min_fps"])])
		lines.append("  Frame Time : Avg %.1f ms | Max %.1f ms" % [float(r["avg_ms"]), float(r["max_ms"])])
		lines.append("  Render     : Avg DC %.0f (Max %d) | Avg Primitives %dK | RAM %.0f MB" % [
			float(r["avg_dc"]), int(r["max_dc"]), int(int(r["avg_prim"]) / 1000), float(r["ram_mb"])
		])
		lines.append("")
		total_avg_fps += float(r["avg_fps"])
		total_low1 += float(r["low1_fps"])
		total_dc += float(r["avg_dc"])
		peak_dc_all = maxi(peak_dc_all, int(r["max_dc"]))
		peak_ram_all = maxf(peak_ram_all, float(r["ram_mb"]))

	var st_cnt: float = float(maxi(1, _stage_results.size()))
	var ov_fps: float = total_avg_fps / st_cnt
	var ov_low1: float = total_low1 / st_cnt
	var ov_dc: float = total_dc / st_cnt

	var rating: String = "PERLU OPTIMASI / TURUNKAN PRESET"
	if ov_fps >= 52.0 and ov_low1 >= 40.0:
		rating = "SANGAT LANCAR (60 FPS CLASS)"
	elif ov_fps >= 38.0 and ov_low1 >= 28.0:
		rating = "LANCAR (45 FPS CLASS)"
	elif ov_fps >= 26.0 and ov_low1 >= 20.0:
		rating = "STABIL PLAYABLE (30 FPS CLASS)"

	lines.append("------------------------------------------------------------")
	lines.append("RINGKASAN KESELURUHAN")
	lines.append("  Rata-rata FPS     : %.1f FPS (1%% Low: %.1f FPS)" % [ov_fps, ov_low1])
	lines.append("  Rata-rata DC      : %.0f (Puncak: %d DC)" % [ov_dc, peak_dc_all])
	lines.append("  Puncak RAM Statis : %.0f MB" % peak_ram_all)
	lines.append("  Status Performa   : %s" % rating)
	lines.append("============================================================")
	return "\n".join(lines)


func _export_report_txt(report_text: String) -> PackedStringArray:
	var saved: PackedStringArray = PackedStringArray()
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var fname: String = "wono_peteng_bench_%04d%02d%02d_%02d%02d%02d_%s.txt" % [
		int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1)),
		int(dt.get("hour", 0)), int(dt.get("minute", 0)), int(dt.get("second", 0)),
		GameManager.gfx_preset
	]

	# 1. Selalu simpan di user://benchmarks/ (100% aman di Android tanpa izin storage tambahan)
	DirAccess.make_dir_recursive_absolute("user://benchmarks")
	var user_path: String = "user://benchmarks/" + fname
	var f1: FileAccess = FileAccess.open(user_path, FileAccess.WRITE)
	if f1 != null:
		f1.store_string(report_text)
		f1.close()
		saved.append(ProjectSettings.globalize_path(user_path))

	# 2. Coba simpan salinan di folder Download agar mudah dibuka lewat File Manager
	var dl_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if not dl_dir.is_empty():
		var dl_path: String = dl_dir.path_join(fname)
		var f2: FileAccess = FileAccess.open(dl_path, FileAccess.WRITE)
		if f2 != null:
			f2.store_string(report_text)
			f2.close()
			saved.append(dl_path)

	return saved


func _update_live_hud(st: Dictionary, dur: float) -> void:
	var fps_v: int = int(Performance.get_monitor(Performance.TIME_FPS))
	var ms_v: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var dc_v: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prim_k: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)
	var ram_mb: int = int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)

	if _in_warmup:
		_stage_lbl.text = "%s  (Pemanasan Shader...)" % str(st["name"])
		_progress_bar.value = 0.0
	else:
		var rem: float = maxf(0.0, dur - _stage_elapsed)
		_stage_lbl.text = "%s  (Sisa %.1f dtk)" % [str(st["name"]), rem]
		_progress_bar.value = clampf((_stage_elapsed / maxf(dur, 0.1)) * 100.0, 0.0, 100.0)

	_metrics_lbl.text = "FPS: %d (%.1f ms)  |  DC: %d  |  Tris: %dK  |  RAM: %d MB  |  Preset: %s" % [
		fps_v, ms_v, dc_v, prim_k, ram_mb, GameManager.gfx_preset.to_upper()
	]


func _finish_and_restore() -> void:
	visible = false
	_result_overlay.visible = false
	_hud_bar.visible = false

	if not _saved_state.is_empty():
		GameManager.current_day = int(_saved_state.get("day", 1))
		GameManager.hour_of_day = float(_saved_state.get("hour", 17.65))
		GameManager.flashlight_on = bool(_saved_state.get("flashlight_on", false))
		GameManager.ch1_sub_zone = _saved_state.get("ch1_sub_zone", GameManager.Ch1SubZone.POS_SEKTOR_IV)
		GameManager.ch2_zone = _saved_state.get("ch2_zone", GameManager.ForestZone.LOOP_FOREST)
		GameManager.current_chapter = GameManager.ChapterId.CHAPTER_1
		GameManager.set_state(GameManager.GameState.MAIN_MENU)

	if _main != null:
		_main.call("_rebuild_world", GameManager.ChapterId.CHAPTER_1)
		if _main.player != null:
			_main.player.input_locked = false
		if _main.mobile_hud != null and _main.mobile_hud.has_method("set_benchmark_mode"):
			_main.mobile_hud.call("set_benchmark_mode", false)

	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	finished.emit()


func _build_ui() -> void:
	# 1. Bar Live Benchmark di bagian atas layar
	_hud_bar = PanelContainer.new()
	_hud_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hud_bar.offset_left = 18
	_hud_bar.offset_right = -18
	_hud_bar.offset_top = 14
	_hud_bar.offset_bottom = 96
	var bar_sb: StyleBoxFlat = StyleBoxFlat.new()
	bar_sb.bg_color = Color(0.05, 0.07, 0.10, 0.88)
	bar_sb.border_color = Color(0.32, 0.78, 0.94, 0.85)
	bar_sb.set_border_width_all(2)
	bar_sb.set_corner_radius_all(10)
	bar_sb.set_content_margin_all(10)
	_hud_bar.add_theme_stylebox_override("panel", bar_sb)
	add_child(_hud_bar)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	_hud_bar.add_child(hb)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	hb.add_child(vb)

	_stage_lbl = Label.new()
	_stage_lbl.text = "Menyiapkan Benchmark..."
	_stage_lbl.add_theme_font_size_override("font_size", 15)
	_stage_lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 0.45))
	vb.add_child(_stage_lbl)

	_metrics_lbl = Label.new()
	_metrics_lbl.text = "FPS: -- | DC: --"
	_metrics_lbl.add_theme_font_size_override("font_size", 13)
	_metrics_lbl.add_theme_color_override("font_color", Color(0.86, 0.94, 0.98))
	vb.add_child(_metrics_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(0, 8)
	vb.add_child(_progress_bar)

	var cancel_btn: Button = Button.new()
	cancel_btn.text = "BATALKAN"
	cancel_btn.custom_minimum_size = Vector2(108, 44)
	cancel_btn.add_theme_font_size_override("font_size", 13)
	cancel_btn.pressed.connect(cancel_benchmark)
	hb.add_child(cancel_btn)

	# 2. Popup Hasil Benchmark + Export .txt + Salin ke Clipboard
	_result_overlay = ColorRect.new()
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.02, 0.03, 0.05, 0.88)
	_result_overlay.visible = false
	add_child(_result_overlay)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 480)
	var card_sb: StyleBoxFlat = StyleBoxFlat.new()
	card_sb.bg_color = Color(0.07, 0.09, 0.12, 0.98)
	card_sb.border_color = Color(0.32, 0.78, 0.94, 0.90)
	card_sb.set_border_width_all(2)
	card_sb.set_corner_radius_all(14)
	card_sb.set_content_margin_all(18)
	card.add_theme_stylebox_override("panel", card_sb)
	center.add_child(card)

	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	card.add_child(cvb)

	var title: Label = Label.new()
	title.text = "HASIL BENCHMARK PERFORMA WONO PETENG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(0.96, 0.84, 0.42))
	cvb.add_child(title)

	_path_lbl = Label.new()
	_path_lbl.text = ""
	_path_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_path_lbl.add_theme_font_size_override("font_size", 11)
	_path_lbl.add_theme_color_override("font_color", Color(0.64, 0.88, 0.74))
	cvb.add_child(_path_lbl)

	_result_box = TextEdit.new()
	_result_box.editable = false
	_result_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_result_box.custom_minimum_size = Vector2(0, 290)
	_result_box.add_theme_font_size_override("font_size", 12)
	cvb.add_child(_result_box)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	cvb.add_child(btn_row)

	_copy_btn = Button.new()
	_copy_btn.text = "SALIN HASIL (CLIPBOARD)"
	_copy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_copy_btn.custom_minimum_size = Vector2(0, 44)
	_copy_btn.add_theme_font_size_override("font_size", 13)
	_copy_btn.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(_last_report_text)
		_copy_btn.text = "TERSALIN KE CLIPBOARD!"
	)
	btn_row.add_child(_copy_btn)

	var retry_btn: Button = Button.new()
	retry_btn.text = "ULANGI"
	retry_btn.custom_minimum_size = Vector2(110, 44)
	retry_btn.add_theme_font_size_override("font_size", 13)
	retry_btn.pressed.connect(func() -> void:
		_result_overlay.visible = false
		start_benchmark()
	)
	btn_row.add_child(retry_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "TUTUP"
	close_btn.custom_minimum_size = Vector2(120, 44)
	close_btn.add_theme_font_size_override("font_size", 13)
	close_btn.pressed.connect(_finish_and_restore)
	btn_row.add_child(close_btn)
