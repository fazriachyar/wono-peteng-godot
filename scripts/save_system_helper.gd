class_name SaveSystemHelper
extends RefCounted

const SAVE_VERSION: int = 2
const SLOT_COUNT: int = 3
const LEGACY_SAVE_PATH: String = "user://wono_peteng_save.json"
const LEGACY_MIGRATED_PATH: String = "user://wono_peteng_save.legacy.bak"
const SLOT_FILE_TEMPLATE: String = "user://wono_peteng_slot_%d.json"


static func is_valid_slot(slot: int) -> bool:
	return slot >= 1 and slot <= SLOT_COUNT


static func get_slot_path(slot: int) -> String:
	var s: int = clampi(slot, 1, SLOT_COUNT)
	return SLOT_FILE_TEMPLATE % s


static func get_backup_path(slot: int) -> String:
	return get_slot_path(slot) + ".bak"


static func get_temp_path(slot: int) -> String:
	return get_slot_path(slot) + ".tmp"


static func vec3_to_dict(v: Vector3) -> Dictionary:
	return {
		"x": snappedf(v.x, 0.001),
		"y": snappedf(v.y, 0.001),
		"z": snappedf(v.z, 0.001),
	}


static func dict_to_vec3(raw: Variant, fallback: Vector3 = Vector3.ZERO) -> Vector3:
	if raw is Dictionary:
		var d: Dictionary = raw
		if d.has("x") and d.has("y") and d.has("z"):
			return Vector3(float(d["x"]), float(d["y"]), float(d["z"]))
	return fallback


static func format_chapter_label(chapter: int) -> String:
	match chapter:
		1:
			return "Bab 1 — Pos Sektor IV"
		2:
			return "Bab 2 — Hutan Larangan"
		8:
			return "Bab 2B — Jembatan Gantung"
		3:
			return "Bab 3 — Dukuh Sela"
		4:
			return "Bab 4 — Stasiun Loko Tua"
		5:
			return "Bab 5 — Pos Induk"
		6:
			return "Bab 6 — Rawa Paku Bumi"
		7:
			return "Bab 7 — Inti Wono Peteng"
		_:
			return "Bab 1 — Pos Sektor IV"


static func format_difficulty_label(diff: int) -> String:
	match clampi(diff, 0, 2):
		0:
			return "Cerita"
		2:
			return "Mimpi Buruk"
		_:
			return "Bertahan"


static func format_clock_str(day: int, hour: float) -> String:
	var h: int = int(floorf(hour)) % 24
	var m: int = int(floorf((hour - floorf(hour)) * 60.0)) % 60
	return "Hari %d · %02d:%02d" % [maxi(1, day), h, m]


static func format_timestamp_now() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d %02d:%02d" % [
		int(dt.get("year", 2026)),
		int(dt.get("month", 1)),
		int(dt.get("day", 1)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
	]


static func migrate_legacy_save_if_needed() -> bool:
	if not FileAccess.file_exists(LEGACY_SAVE_PATH):
		return false
	if has_slot_save(1):
		return false
	var legacy_data: Dictionary = _read_json_dict(LEGACY_SAVE_PATH)
	if legacy_data.is_empty():
		return false
	var migrated: Dictionary = _migrate_payload_to_latest(legacy_data, 1)
	var ok: bool = save_slot(1, migrated)
	if ok:
		var abs_old: String = ProjectSettings.globalize_path(LEGACY_SAVE_PATH)
		var abs_bak: String = ProjectSettings.globalize_path(LEGACY_MIGRATED_PATH)
		DirAccess.rename_absolute(abs_old, abs_bak)
	return ok


static func save_slot(slot: int, payload: Dictionary) -> bool:
	if not is_valid_slot(slot):
		push_error("SaveSystemHelper: slot tidak valid: %d" % slot)
		return false

	var data: Dictionary = payload.duplicate(true)
	data["save_version"] = SAVE_VERSION
	data["slot"] = slot
	var unix_now: int = int(Time.get_unix_time_from_system())
	data["saved_unix"] = unix_now
	if not data.has("meta") or not (data["meta"] is Dictionary):
		data["meta"] = {}
	var meta: Dictionary = data["meta"]
	if not meta.has("saved_at") or str(meta["saved_at"]).is_empty():
		meta["saved_at"] = format_timestamp_now()
	meta["saved_unix"] = unix_now
	data["meta"] = meta

	var json_text: String = JSON.stringify(data, "\t")
	if json_text.is_empty():
		push_error("SaveSystemHelper: gagal serialisasi JSON untuk slot %d" % slot)
		return false

	var target_path: String = get_slot_path(slot)
	var backup_path: String = get_backup_path(slot)
	var temp_path: String = get_temp_path(slot)

	var tmp_file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if tmp_file == null:
		push_error("SaveSystemHelper: gagal membuka file sementara untuk slot %d" % slot)
		return false
	tmp_file.store_string(json_text)
	tmp_file.flush()
	tmp_file.close()

	var abs_target: String = ProjectSettings.globalize_path(target_path)
	var abs_backup: String = ProjectSettings.globalize_path(backup_path)
	var abs_temp: String = ProjectSettings.globalize_path(temp_path)

	if FileAccess.file_exists(target_path):
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(abs_backup)
		DirAccess.rename_absolute(abs_target, abs_backup)

	var rename_err: Error = DirAccess.rename_absolute(abs_temp, abs_target)
	if rename_err != OK:
		# Fallback tulis langsung jika filesystem platform menolak rename lintas path
		var direct: FileAccess = FileAccess.open(target_path, FileAccess.WRITE)
		if direct == null:
			push_error("SaveSystemHelper: gagal menulis save file slot %d" % slot)
			return false
		direct.store_string(json_text)
		direct.flush()
		direct.close()
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(abs_temp)

	return true


static func load_slot(slot: int) -> Dictionary:
	if not is_valid_slot(slot):
		return {}
	var target_path: String = get_slot_path(slot)
	var data: Dictionary = _read_json_dict(target_path)
	if data.is_empty():
		var backup_path: String = get_backup_path(slot)
		if FileAccess.file_exists(backup_path):
			data = _read_json_dict(backup_path)
			if not data.is_empty():
				push_warning("SaveSystemHelper: slot %d pulih dari cadangan (.bak)" % slot)
	if data.is_empty():
		return {}
	return _migrate_payload_to_latest(data, slot)


static func delete_slot(slot: int) -> bool:
	if not is_valid_slot(slot):
		return false
	var removed_any: bool = false
	for p: String in [get_slot_path(slot), get_backup_path(slot), get_temp_path(slot)]:
		if FileAccess.file_exists(p):
			var err: Error = DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
			if err == OK:
				removed_any = true
	return removed_any


static func has_slot_save(slot: int) -> bool:
	if not is_valid_slot(slot):
		return false
	return FileAccess.file_exists(get_slot_path(slot)) or FileAccess.file_exists(get_backup_path(slot))


static func has_any_save() -> bool:
	for s: int in range(1, SLOT_COUNT + 1):
		if has_slot_save(s):
			return true
	return false


static func get_most_recent_slot() -> int:
	var best_slot: int = 1
	var best_unix: int = -1
	for s: int in range(1, SLOT_COUNT + 1):
		var summary: Dictionary = get_slot_summary(s)
		if bool(summary.get("occupied", false)):
			var ux: int = int(summary.get("saved_unix", 0))
			if ux > best_unix:
				best_unix = ux
				best_slot = s
	return best_slot


static func get_slot_summary(slot: int) -> Dictionary:
	var base: Dictionary = {
		"slot": slot,
		"occupied": false,
		"corrupted": false,
		"chapter": 1,
		"chapter_title": "",
		"day": 1,
		"hour": 13.0,
		"clock_str": "",
		"location_label": "",
		"saved_at": "",
		"saved_unix": 0,
		"health": 100.0,
		"difficulty": 1,
		"difficulty_label": "Bertahan",
		"has_exact_pos": false,
	}
	if not has_slot_save(slot):
		return base
	var data: Dictionary = load_slot(slot)
	if data.is_empty():
		base["occupied"] = true
		base["corrupted"] = true
		return base
	var ch: int = clampi(int(data.get("chapter", 1)), 1, 7)
	var day_val: int = maxi(1, int(data.get("day", 1)))
	var hour_val: float = float(data.get("hour", 13.0))
	var meta: Dictionary = data.get("meta", {}) if data.get("meta", null) is Dictionary else {}
	var pstate: Dictionary = data.get("player_state", {}) if data.get("player_state", null) is Dictionary else {}
	var has_pos: bool = pstate.has("pos") and pstate["pos"] is Dictionary
	base["occupied"] = true
	base["chapter"] = ch
	base["chapter_title"] = str(meta.get("chapter_title", format_chapter_label(ch)))
	base["day"] = day_val
	base["hour"] = hour_val
	base["clock_str"] = str(meta.get("clock_str", format_clock_str(day_val, hour_val)))
	base["location_label"] = str(meta.get("location_label", format_chapter_label(ch)))
	base["saved_at"] = str(meta.get("saved_at", "Data Tersimpan"))
	base["saved_unix"] = int(data.get("saved_unix", meta.get("saved_unix", 0)))
	var diff_val: int = clampi(int(data.get("difficulty", meta.get("difficulty", 1))), 0, 2)
	base["health"] = float(data.get("health", 100.0))
	base["difficulty"] = diff_val
	base["difficulty_label"] = str(meta.get("difficulty_label", format_difficulty_label(diff_val)))
	base["has_exact_pos"] = has_pos
	return base


static func get_all_slot_summaries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for s: int in range(1, SLOT_COUNT + 1):
		result.append(get_slot_summary(s))
	return result


static func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw_text: String = file.get_as_text()
	file.close()
	if raw_text.strip_edges().is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return {}
	var dict: Dictionary = parsed
	if not dict.has("chapter"):
		return {}
	return dict


static func _migrate_payload_to_latest(data: Dictionary, slot: int) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var ver: int = int(out.get("save_version", 1))
	if ver < 2:
		var ch: int = clampi(int(out.get("chapter", 1)), 1, 7)
		var day_val: int = maxi(1, int(out.get("day", 1)))
		var hour_val: float = float(out.get("hour", 13.0))
		if not out.has("flashlight_on"):
			out["flashlight_on"] = false
		if not out.has("horror_tension"):
			out["horror_tension"] = 0.25 if ch == 1 else 0.72
		if not out.has("player_state"):
			out["player_state"] = {}
		if not out.has("world_state"):
			out["world_state"] = {}
		if not out.has("meta") or not (out["meta"] is Dictionary):
			out["meta"] = {
				"chapter_title": format_chapter_label(ch),
				"clock_str": format_clock_str(day_val, hour_val),
				"location_label": format_chapter_label(ch) + " (Migrasi Save Lama)",
				"saved_at": format_timestamp_now(),
			}
		out["save_version"] = SAVE_VERSION
	if not out.has("difficulty"):
		out["difficulty"] = 1
	out["slot"] = slot
	return out
