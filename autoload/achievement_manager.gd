extends Node

signal achievement_unlocked(ach_data: Dictionary)
signal achievements_changed
signal bestiary_unlocked(entry_id: String)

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
		"desc": "Seduh kopi hangat sebanyak 4 kali dalam satu permainan.",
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
		"secret": true,
		"col": 0, "row": 2,
	},
	{
		"id": "warisan_1996",
		"title": "Warisan Regu 1996",
		"desc": "Buka rantai rahasia Pistol Dinas Polhut 1996 dan tumbangkan Penunggu di Bab 7.",
		"icon": "res://assets/textures/items/item_handgun_1996.png",
		"secret": true,
	},
	{
		"id": "mechanic",
		"name": "Mechanic",
		"desc": "Pasang Busi Genset Cadangan dari Jaka di malam hujan Hari 4.",
		"secret": true,
		"col": 1, "row": 2,
	},
	{
		"id": "silent_shadow",
		"name": "Silent Shadow",
		"desc": "Tembus Gua Labirin & Stasiun Loko tanpa terluka oleh monster.",
		"secret": true,
		"col": 2, "row": 2,
	},
	{
		"id": "redemption",
		"name": "Redemption",
		"desc": "Bawa Pak Hendra ikut menebus kesalahannya di Bab 5.",
		"secret": true,
		"col": 3, "row": 2,
	},
	{
		"id": "cold_blood",
		"name": "Cold Blood",
		"desc": "Tinggalkan Pak Hendra di Ruang Radio Pos Induk pada Bab 5.",
		"secret": true,
		"col": 0, "row": 3,
	},
	{
		"id": "iconoclast",
		"name": "Iconoclast",
		"desc": "Patahkan seluruh 3 Patok Paku Bumi di Rawa Paku Bumi (Bab 6).",
		"secret": true,
		"col": 1, "row": 3,
	},
	{
		"id": "true_dawn",
		"name": "True Dawn",
		"desc": "Raih True Ending - Memutus Perjanjian Wono Peteng.",
		"secret": true,
		"col": 2, "row": 3,
	},
	{
		"id": "completionist",
		"name": "Completionist",
		"desc": "Buka seluruh 4 Ending Bab 7 (True, Sacrifice, Dark, & Bad).",
		"secret": true,
		"col": 3, "row": 3,
	},
	{
		"id": "forest_phantom",
		"name": "Forest Phantom",
		"desc": "Lolos sempurna dari pelarian Hutan Larangan Bab 4 tanpa menabrak rintangan atau gagal QTE.",
		"secret": true,
		"col": 2, "row": 2,
	},
	{
		"id": "nightmare_survivor",
		"name": "Nightmare Survivor",
		"desc": "Tamatkan Wono Peteng pada tingkat kesulitan Mimpi Buruk.",
		"secret": true,
		"col": 3, "row": 3,
	},
]

const ENDING_DEFINITIONS: Array[Dictionary] = [
	{
		"id": "break_pact",
		"tag": "TRUE ENDING",
		"title": "Memutus Perjanjian 1966",
		"color": Color(0.46, 0.94, 0.62),
		"desc": "Bima menebas inti perjanjian kuno bersama Pak Hendra dan para penyintas. Kabut Wono Peteng akhirnya surut dan 18 warga yang hilang mendapat keadilan.",
		"hint": "Temukan Berkas Asli Perjanjian 1966 di Bab 5 dan patahkan minimal 2 Patok Paku Bumi di Bab 6, lalu putus perjanjian di Bab 7.",
	},
	{
		"id": "replace_keeper",
		"tag": "SACRIFICE ENDING",
		"title": "Penjaga Baru 15 Tahun",
		"color": Color(0.96, 0.72, 0.28),
		"desc": "Bima mengambil alih sumpah penjaga agar Sari, Jaka, dan desa selamat dari murka hutan, melanjutkan siklus kesunyian selama 15 tahun ke depan.",
		"hint": "Pilih mengambil alih sumpah penjaga saat keputusan akhir di Jantung Wono Peteng (Bab 7).",
	},
	{
		"id": "cover_up",
		"tag": "DARK ENDING",
		"title": "Bungkam & Tutup Arsip",
		"color": Color(0.94, 0.48, 0.24),
		"desc": "Segel diperkuat kembali dan rahasia 1966 dikubur dalam arsip dinas. Hutan tenang sementara, tetapi kebenaran tetap terbungkam.",
		"hint": "Pertahankan segel dan ambil jalur penutupan arsip pada keputusan akhir Bab 7.",
	},
	{
		"id": "wono_peteng_rises",
		"tag": "BAD ENDING",
		"title": "Wono Peteng Bangkit",
		"color": Color(0.96, 0.28, 0.26),
		"desc": "Perjanjian gagal diputus dengan sempurna. Kabut gelap meluap keluar batas sektor dan menelan seluruh lembah.",
		"hint": "Coba memutus perjanjian di Bab 7 tanpa memenuhi seluruh syarat True Ending.",
	},
]

const CHAPTER_CATALOG: Array[Dictionary] = [
	{"id": 1, "code": "BAB 1", "title": "Pos Pengawasan Sektor IV", "desc": "Hari-hari jaga hutan, komunikasi Radio HT, perbaikan antena, dan teror malam pertama."},
	{"id": 2, "code": "BAB 2", "title": "Hutan Larangan", "desc": "Menembus kabut pekat Rimba Pembalak, Jurang Akar, dan Rawa Kabut tanpa sinyal GPS."},
	{"id": 8, "code": "BAB 2B", "title": "Jembatan Kabut", "desc": "Lintasan jurang berkabut yang memisahkan Hutan Larangan menuju pemukiman tua."},
	{"id": 3, "code": "BAB 3", "title": "Desa Kosong Dukuh Sela", "desc": "Menemukan Sari dan Jaka, menghadapi Pak Darma, dan runtuhnya Gapura Dukuh Sela."},
	{"id": 4, "code": "BAB 4", "title": "Stasiun Loko Tua", "desc": "Pelarian menegangkan dari Penunggu Hutan, tuas wesel rel, dan terowongan utara."},
	{"id": 5, "code": "BAB 5", "title": "Pos Induk Kehutanan", "desc": "Membongkar arsip rahasia 1966 di kantor pusat tua dan menentukan nasib Pak Hendra."},
	{"id": 6, "code": "BAB 6", "title": "Rawa Paku Bumi", "desc": "Menentukan nasib tiga patok segel kuno di tengah rawa sambil menghindari Pak Darma."},
	{"id": 7, "code": "BAB 7", "title": "Jantung Wono Peteng", "desc": "Pertarungan klimaks melawan Wujud Asli Penunggu Hutan dan 4 cabang Ending."},
]

const BESTIARY_DEFINITIONS: Array[Dictionary] = [
	{
		"id": "pemburu_kabut",
		"name": "Pemburu Kabut",
		"habitat": "Hutan Larangan (Bab 2)",
		"note": "Muncul mendadak dari balik pepohonan saat kabut gelap menyelimuti hutan jika senter tetap menyala atau langkah tak berhenti. Matikan cahaya dan diam saat langit mendadak gelap, atau bersiap mengelak jika ia menerjang.",
	},
	{
		"id": "miniboss_jurang",
		"name": "Penunggu Jurang Akar",
		"habitat": "Jurang Akar (Bioma 1)",
		"note": "Sosok tinggi dengan tubuh terbelit akar tua dan noda darah kering. Sangat lincah menghindari ayunan senjata berat, namun goyah sesaat setelah serangannya berhasil dihindari.",
	},
	{
		"id": "miniboss_rawa",
		"name": "Penunggu Rawa Kabut",
		"habitat": "Rawa Kabut (Bioma 2)",
		"note": "Menyeruak dari lumpur rawa dengan bau bangkai menyengat dan kulit pucat membusuk. Gemar mengejar agresif di tepi rawa dan sigap mengelak dari serangan depan.",
	},
	{
		"id": "miniboss_rimba",
		"name": "Penunggu Rimba Pembalak",
		"habitat": "Rimba Pembalak (Bioma 3)",
		"note": "Penguasa ganas yang mengosongkan kamp pembalak liar. Gerakannya cepat dan refleks mengelaknya paling tajam di antara para penunggu bioma; manfaatkan celah serangan balik setelah mengelak.",
	},
	{
		"id": "bayangan_pendopo",
		"name": "Bayangan Pendopo",
		"habitat": "Pelataran Pendopo Inti (Bab 7)",
		"note": "Entitas bayangan yang berkeliaran menjaga ketiga lentera di sekitar Pendopo. Bergerak senyap di balik kabut tebal dan menerjang bila jarak terlalu dekat.",
	},
	{
		"id": "wujud_asli",
		"name": "Wujud Asli Penunggu Wono Peteng",
		"habitat": "Jantung Wono Peteng (Bab 7)",
		"note": "Manifestasi inti dari perjanjian berdarah tahun 1966. Mampu mengelak dari tebasan biasa dan memulihkan diri di kegelapan, tetapi tersilaukan oleh sorotan senter jarak dekat serta terbuka lebar sesudah serangannya berhasil dihindari.",
	},
]

var unlocked: Dictionary = {}
var unlocked_endings: Dictionary = {}
var unlocked_chapters: Dictionary = {"1": true}
var unlocked_bestiary: Dictionary = {}
var shown_popups: Dictionary = {}

# Statistik sesi (run) berjalan — ikut disimpan & dipulihkan lewat save slot
var run_play_time_sec: float = 0.0
var run_mushrooms_collected: int = 0
var run_forage_items: int = 0
var run_coffee_brewed: int = 0
var run_logs_chopped: int = 0
var run_doors_closed: int = 0
var run_stealth_damaged: bool = false
var run_started_from_chapter_select: bool = false

var _badges_tex: Texture2D = null


func _ready() -> void:
	_load_persistent()
	if GameManager != null and GameManager.has_signal("chapter_changed"):
		GameManager.chapter_changed.connect(_on_chapter_changed)


func _on_chapter_changed(new_chapter: GameManager.ChapterId) -> void:
	unlock_chapter(int(new_chapter))


func _process(delta: float) -> void:
	if GameManager.state == GameManager.GameState.PLAYING:
		run_play_time_sec += delta


func reset_run_stats(from_chapter_select: bool = false) -> void:
	run_play_time_sec = 0.0
	run_mushrooms_collected = 0
	run_forage_items = 0
	run_coffee_brewed = 0
	run_logs_chopped = 0
	run_doors_closed = 0
	run_stealth_damaged = false
	run_started_from_chapter_select = from_chapter_select


func serialize_run_stats() -> Dictionary:
	return {
		"run_play_time_sec": run_play_time_sec,
		"run_mushrooms_collected": run_mushrooms_collected,
		"run_forage_items": run_forage_items,
		"run_coffee_brewed": run_coffee_brewed,
		"run_logs_chopped": run_logs_chopped,
		"run_doors_closed": run_doors_closed,
		"run_stealth_damaged": run_stealth_damaged,
		"run_started_from_chapter_select": run_started_from_chapter_select,
	}


func deserialize_run_stats(data: Dictionary) -> void:
	run_play_time_sec = float(data.get("run_play_time_sec", 0.0))
	run_mushrooms_collected = int(data.get("run_mushrooms_collected", 0))
	run_forage_items = int(data.get("run_forage_items", 0))
	run_coffee_brewed = int(data.get("run_coffee_brewed", 0))
	run_logs_chopped = int(data.get("run_logs_chopped", 0))
	run_doors_closed = int(data.get("run_doors_closed", 0))
	run_stealth_damaged = bool(data.get("run_stealth_damaged", false))
	run_started_from_chapter_select = bool(data.get("run_started_from_chapter_select", false))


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


func is_ending_unlocked(ending_id: String) -> bool:
	return bool(unlocked_endings.get(ending_id, false))


func get_unlocked_endings_count() -> int:
	var c: int = 0
	for d: Dictionary in ENDING_DEFINITIONS:
		if is_ending_unlocked(str(d.get("id", ""))):
			c += 1
	return c


func has_completed_any_ending() -> bool:
	return unlocked_endings.size() > 0 or get_unlocked_endings_count() > 0



func get_total_endings_count() -> int:
	return ENDING_DEFINITIONS.size()


func unlock_chapter(chapter_id: int) -> void:
	var key: String = str(chapter_id)
	if bool(unlocked_chapters.get(key, false)):
		return
	unlocked_chapters[key] = true
	_save_persistent()
	achievements_changed.emit()


func is_chapter_unlocked(chapter_id: int) -> bool:
	if chapter_id == 1:
		return true
	return bool(unlocked_chapters.get(str(chapter_id), false))


func get_unlocked_chapters_count() -> int:
	var c: int = 0
	for d: Dictionary in CHAPTER_CATALOG:
		if is_chapter_unlocked(int(d.get("id", 1))):
			c += 1
	return c


func get_total_chapters_count() -> int:
	return CHAPTER_CATALOG.size()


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
	if run_coffee_brewed >= 4:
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


func on_ch4_chase_perfect(evaded: int, total: int) -> void:
	if total > 0 and evaded >= total:
		unlock("forest_phantom")


func on_ch4_completed() -> void:
	if not run_stealth_damaged and not run_started_from_chapter_select:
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
	if (not run_started_from_chapter_select) and run_play_time_sec > 0.0 and run_play_time_sec < 3600.0:
		var a2: Dictionary = unlock("speedrunner", false)
		if not a2.is_empty():
			newly_unlocked.append(a2)
	if (not run_started_from_chapter_select) and run_doors_closed == 0:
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
	if (not run_started_from_chapter_select) and GameManager.difficulty == GameManager.Difficulty.NIGHTMARE:
		var a5: Dictionary = unlock("nightmare_survivor", false)
		if not a5.is_empty():
			newly_unlocked.append(a5)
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


func is_bestiary_unlocked(entry_id: String) -> bool:
	return bool(unlocked_bestiary.get(entry_id, false))


func get_unlocked_bestiary_count() -> int:
	var cnt: int = 0
	for d: Dictionary in BESTIARY_DEFINITIONS:
		if is_bestiary_unlocked(str(d.get("id", ""))):
			cnt += 1
	return cnt


func get_total_bestiary_count() -> int:
	return BESTIARY_DEFINITIONS.size()


func unlock_bestiary(entry_id: String) -> void:
	if entry_id.is_empty() or is_bestiary_unlocked(entry_id):
		return
	unlocked_bestiary[entry_id] = true
	_save_persistent()
	bestiary_unlocked.emit(entry_id)
	var entry_name: String = entry_id
	for d: Dictionary in BESTIARY_DEFINITIONS:
		if str(d.get("id", "")) == entry_id:
			entry_name = Loc.tr_story(str(d.get("name", entry_id)))
			break
	GameManager.push_notification(
		Loc.t("bestiary_unlocked_notif_title"),
		Loc.tf("bestiary_unlocked_notif_body", [entry_name]),
		3.6
	)


func _save_persistent() -> void:
	var payload: Dictionary = {
		"unlocked": unlocked,
		"unlocked_endings": unlocked_endings,
		"unlocked_bestiary": unlocked_bestiary,
		"unlocked_chapters": unlocked_chapters,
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
		if d.get("unlocked_bestiary", null) is Dictionary:
			unlocked_bestiary = (d["unlocked_bestiary"] as Dictionary).duplicate()
		if d.get("unlocked_chapters", null) is Dictionary:
			unlocked_chapters = (d["unlocked_chapters"] as Dictionary).duplicate()
		unlocked_chapters["1"] = true
		# Backfill otomatis bab terbuka jika pemain sudah pernah menamatkan ending atau meraih lencana bab lanjut
		if not unlocked_endings.is_empty():
			for ch_d: Dictionary in CHAPTER_CATALOG:
				unlocked_chapters[str(int(ch_d.get("id", 1)))] = true
		elif is_unlocked("iconoclast"):
			for cid: int in [1, 2, 8, 3, 4, 5, 6]:
				unlocked_chapters[str(cid)] = true
		elif is_unlocked("redemption") or is_unlocked("cold_blood"):
			for cid: int in [1, 2, 8, 3, 4, 5]:
				unlocked_chapters[str(cid)] = true
		elif is_unlocked("silent_shadow"):
			for cid: int in [1, 2, 8, 3, 4]:
				unlocked_chapters[str(cid)] = true
		if d.get("shown_popups", null) is Dictionary:
			shown_popups = (d["shown_popups"] as Dictionary).duplicate()
		# Pastikan semua achievement yang sudah pernah terbuka tidak pernah pop-up ulang
		for k: Variant in unlocked.keys():
			if bool(unlocked.get(k, false)):
				shown_popups[str(k)] = true
