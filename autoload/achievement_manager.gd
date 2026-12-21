extends Node

signal achievement_unlocked(ach_data: Dictionary)
signal achievements_changed

const SAVE_PATH: String = "user://wono_peteng_achievements.json"
const BADGES_SHEET_PATH: String = "res://assets/textures/ui/achievement_badges_4x4.png"
const CREST_LOGO_PATH: String = "res://assets/textures/ui/achievement_crest.png"

# 16 lencana achievement dengan nama istilah bahasa Inggris (1-2 kata) & koordinat grid 4x4 (col, row)
const DEFINITIONS: Array[Dictionary] = [
	{
		"id": "first_shift",
		"name": "First Shift",
		"desc": "Selesaikan Hari 1 tugas jaga di Pos Pengawasan Sektor IV.",
		"col": 0, "row": 0,
	},
	{
		"id": "coffee_addict",
		"name": "Coffee Addict",
		"desc": "Seduh kopi hangat sebanyak 5 kali dalam satu permainan.",
		"col": 1, "row": 0,
	},
	{
		"id": "lumberjack",
		"name": "Lumberjack",
		"desc": "Tebang total 12 kayu tumbang dalam satu permainan.",
		"col": 2, "row": 0,
	},
	{
		"id": "forager",
		"name": "Forager",
		"desc": "Kumpulkan 20 item hasil hutan & suplai dalam satu permainan.",
		"col": 3, "row": 0,
	},
	{
		"id": "mycologist",
		"name": "Mycologist",
		"desc": "Kumpulkan 100 jamur hutan dalam satu permainan.",
		"col": 0, "row": 1,
	},
	{
		"id": "open_door",
		"name": "Open Door",
		"desc": "Tamatkan game tanpa pernah menutup pintu secara manual.",
		"col": 1, "row": 1,
	},
	{
		"id": "speedrunner",
		"name": "Speedrunner",
		"desc": "Tamatkan permainan dengan total waktu bermain di bawah 1 jam.",
		"col": 2, "row": 1,
	},
	{
		"id": "archivist",
		"name": "Archivist",
		"desc": "Kumpulkan seluruh arsip foto & dokumen bukti di HP Bima.",
		"col": 3, "row": 1,
	},
	{
		"id": "good_neighbor",
		"name": "Good Neighbor",
		"desc": "Peringatkan Jaka & Sari di Warung Kalirejo pada Hari 5.",
		"col": 0, "row": 2,
	},
	{
		"id": "mechanic",
		"name": "Mechanic",
		"desc": "Pasang Busi Genset Cadangan dari Jaka di malam hujan Hari 4.",
		"col": 1, "row": 2,
	},
	{
		"id": "silent_shadow",
		"name": "Silent Shadow",
		"desc": "Tembus Gua Labirin & Stasiun Loko tanpa terluka oleh monster.",
		"col": 2, "row": 2,
	},
	{
		"id": "redemption",
		"name": "Redemption",
		"desc": "Bawa Pak Hendra ikut menebus kesalahannya di Bab 5.",
		"col": 3, "row": 2,
	},
	{
		"id": "cold_blood",
		"name": "Cold Blood",
		"desc": "Tinggalkan Pak Hendra di Ruang Radio Pos Induk pada Bab 5.",
		"col": 0, "row": 3,
	},
	{
		"id": "iconoclast",
		"name": "Iconoclast",
		"desc": "Patahkan seluruh 3 Patok Paku Bumi di Rawa Paku Bumi (Bab 6).",
		"col": 1, "row": 3,
	},
	{
		"id": "true_dawn",
		"name": "True Dawn",
		"desc": "Raih True Ending — Memutus Perjanjian Wono Peteng.",
		"col": 2, "row": 3,
	},
	{
		"id": "completionist",
		"name": "Completionist",
		"desc": "Buka seluruh 4 Ending Bab 7 (True, Sacrifice, Dark, & Bad).",
		"col": 3, "row": 3,
	},
]

var unlocked: Dictionary = {}
var unlocked_endings: Dictionary = {}
var shown_popups: Dictionary = {}

# Statistik sesi (run) berjalan — ikut disimpan & dipulihkan lewat save slot
var run_play_time_sec: float = 0.0
var run_mushrooms_collected: int = 0
var run_forage_items: int = 0
var run_coffee_brewed: int = 0
var run_logs_chopped: int = 0
var run_doors_closed: int = 0
var run_stealth_damaged: bool = false

var _badges_tex: Texture2D = null


func _ready() -> void:
	_load_persistent()


func _process(delta: float) -> void:
	if GameManager.state == GameManager.GameState.PLAYING:
		run_play_time_sec += delta


func reset_run_stats() -> void:
	run_play_time_sec = 0.0
	run_mushrooms_collected = 0
	run_forage_items = 0
	run_coffee_brewed = 0
	run_logs_chopped = 0
	run_doors_closed = 0
	run_stealth_damaged = false


func serialize_run_stats() -> Dictionary:
	return {
		"run_play_time_sec": run_play_time_sec,
		"run_mushrooms_collected": run_mushrooms_collected,
		"run_forage_items": run_forage_items,
		"run_coffee_brewed": run_coffee_brewed,
		"run_logs_chopped": run_logs_chopped,
		"run_doors_closed": run_doors_closed,
		"run_stealth_damaged": run_stealth_damaged,
	}


func deserialize_run_stats(data: Dictionary) -> void:
	run_play_time_sec = float(data.get("run_play_time_sec", 0.0))
	run_mushrooms_collected = int(data.get("run_mushrooms_collected", 0))
	run_forage_items = int(data.get("run_forage_items", 0))
	run_coffee_brewed = int(data.get("run_coffee_brewed", 0))
	run_logs_chopped = int(data.get("run_logs_chopped", 0))
	run_doors_closed = int(data.get("run_doors_closed", 0))
	run_stealth_damaged = bool(data.get("run_stealth_damaged", false))


func is_unlocked(ach_id: String) -> bool:
	return bool(unlocked.get(ach_id, false))


func get_unlocked_count() -> int:
	var c: int = 0
	for d: Dictionary in DEFINITIONS:
		if is_unlocked(str(d.get("id", ""))):
			c += 1
	return c


func get_total_count() -> int:
	return DEFINITIONS.size()


func get_badge_atlas(col: int, row: int) -> Texture2D:
	if _badges_tex == null and ResourceLoader.exists(BADGES_SHEET_PATH):
		_badges_tex = ResourceLoader.load(BADGES_SHEET_PATH) as Texture2D
	if _badges_tex == null:
		return null
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = _badges_tex
	var cell_w: float = float(_badges_tex.get_width()) / 4.0
	var cell_h: float = float(_badges_tex.get_height()) / 4.0
	at.region = Rect2(float(col) * cell_w, float(row) * cell_h, cell_w, cell_h)
	return at


func unlock(ach_id: String, emit_toast: bool = true) -> Dictionary:
	if is_unlocked(ach_id):
		return {}
	var found: Dictionary = {}
	for d: Dictionary in DEFINITIONS:
		if str(d.get("id", "")) == ach_id:
			found = d
			break
	if found.is_empty():
		return {}
	unlocked[ach_id] = true
	var should_toast: bool = emit_toast and not bool(shown_popups.get(ach_id, false))
	if should_toast:
		shown_popups[ach_id] = true
	_save_persistent()
	if should_toast:
		achievement_unlocked.emit(found)
	achievements_changed.emit()
	return found


func record_coffee() -> void:
	run_coffee_brewed += 1
	if run_coffee_brewed >= 5:
		unlock("coffee_addict")


func record_log_chopped() -> void:
	run_logs_chopped += 1
	if run_logs_chopped >= 12:
		unlock("lumberjack")


func record_forage(count: int = 1) -> void:
	run_forage_items += count
	if run_forage_items >= 20:
		unlock("forager")


func record_mushroom(count: int = 1) -> void:
	run_mushrooms_collected += count
	record_forage(count)
	if run_mushrooms_collected >= 100:
		unlock("mycologist")


func record_door_closed() -> void:
	run_doors_closed += 1


func record_damage(_amount: float) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		run_stealth_damaged = true


func check_archivist() -> void:
	if QuestManager.ch1_day5_darma_desk_checked \
		and QuestManager.ch1_torn_pages_found \
		and QuestManager.ch1_day6_halte_note_found \
		and QuestManager.ch2_final_log_found \
		and GameManager.ch5_archive_1966_found:
		unlock("archivist")


func on_ch4_completed() -> void:
	if not run_stealth_damaged:
		unlock("silent_shadow")


func on_game_completed(ending_type: String) -> void:
	if not ending_type.is_empty():
		unlocked_endings[ending_type] = true
		_save_persistent()
	var newly_unlocked: Array[Dictionary] = []
	if ending_type == "break_pact":
		var a1: Dictionary = unlock("true_dawn", false)
		if not a1.is_empty():
			newly_unlocked.append(a1)
	if run_play_time_sec > 0.0 and run_play_time_sec < 3600.0:
		var a2: Dictionary = unlock("speedrunner", false)
		if not a2.is_empty():
			newly_unlocked.append(a2)
	if run_doors_closed == 0:
		var a3: Dictionary = unlock("open_door", false)
		if not a3.is_empty():
			newly_unlocked.append(a3)
	if unlocked_endings.has("break_pact") \
		and unlocked_endings.has("replace_keeper") \
		and unlocked_endings.has("cover_up") \
		and unlocked_endings.has("wono_peteng_rises"):
		var a4: Dictionary = unlock("completionist", false)
		if not a4.is_empty():
			newly_unlocked.append(a4)
	if not newly_unlocked.is_empty():
		var fresh_toasts: Array[Dictionary] = []
		for item: Dictionary in newly_unlocked:
			var aid: String = str(item.get("id", ""))
			if not bool(shown_popups.get(aid, false)):
				shown_popups[aid] = true
				fresh_toasts.append(item)
		_save_persistent()
		if fresh_toasts.size() == 1:
			achievement_unlocked.emit(fresh_toasts[0])
		elif fresh_toasts.size() > 1:
			var combined: Dictionary = fresh_toasts[0].duplicate()
			var names: PackedStringArray = PackedStringArray()
			for ft: Dictionary in fresh_toasts:
				names.append(str(ft.get("name", "")))
			combined["name"] = "%s (+%d Lainnya)" % [str(fresh_toasts[0].get("name", "")), fresh_toasts.size() - 1]
			combined["desc"] = "Terbuka: %s" % ", ".join(names)
			achievement_unlocked.emit(combined)
	achievements_changed.emit()


func format_play_time() -> String:
	var total: int = int(run_play_time_sec)
	var hrs: int = total / 3600
	var mins: int = (total % 3600) / 60
	var secs: int = total % 60
	return "%02d:%02d:%02d" % [hrs, mins, secs]


func _save_persistent() -> void:
	var payload: Dictionary = {
		"unlocked": unlocked,
		"unlocked_endings": unlocked_endings,
		"shown_popups": shown_popups,
	}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.close()


func _load_persistent() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		if d.get("unlocked", null) is Dictionary:
			unlocked = (d["unlocked"] as Dictionary).duplicate()
		if d.get("unlocked_endings", null) is Dictionary:
			unlocked_endings = (d["unlocked_endings"] as Dictionary).duplicate()
		if d.get("shown_popups", null) is Dictionary:
			shown_popups = (d["shown_popups"] as Dictionary).duplicate()
		# Pastikan semua achievement yang sudah pernah terbuka tidak pernah pop-up ulang
		for k: Variant in unlocked.keys():
			if bool(unlocked.get(k, false)):
				shown_popups[str(k)] = true
