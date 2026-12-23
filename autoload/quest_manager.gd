extends Node

signal quest_updated()
signal inventory_updated()
signal dialogue_logged(speaker: String, text: String)
signal ch7_boss_attacked()
signal ch7_stalker_attacked(stalker_index: int)
signal logbook_reader_requested(first_time: bool)
signal warung_shop_requested()
signal notice_board_opened()

# === HARI 1: Briefing Pak Hendra, Adaptasi & Rutinitas Pos ===
var ch1_arrived_post: bool = false
var ch1_hendra_briefed: bool = false
var ch1_day1_unpacked: bool = false
var ch1_phone_tutorial_done: bool = false
var ch1_phone_tutorial_apps: Array[String] = []
var ch1_logbook_read: bool = false
var ch1_notice_board_inspected: bool = false
var harvested_mushrooms: Dictionary = {}
var discovered_items: Dictionary = {}
var ch1_day2_supply_notified: bool = false
var ch1_yard_logs_cleared: Array[bool] = [false, false, false, false, false, false]
var ch1_day1_coffee_done: bool = false
var ch1_day1_waited_dusk: bool = false
var ch1_fuel_collected: bool = false
var ch1_genset_running: bool = false
var ch1_day1_door_locked: bool = false
var ch1_day1_waited_night: bool = false
var ch1_day1_radio_done: bool = false
var ch1_day1_slept: bool = false

# === HARI 2: Embun Pagi Pekat, Rutinitas Lapangan Berat + Kejanggalan ===
var ch1_day2_door_inspected: bool = false
var ch1_day2_coffee_done: bool = false
var ch1_patok_checked: Array[bool] = [false, false, false]
var ch1_patrol_logs_cleared: Array[bool] = [false, false, false, false, false]
var ch1_day2_antenna_checked: bool = false
var ch1_supply_collected: bool = false
var ch1_day2_waited_night: bool = false
var ch1_day2_radio_done: bool = false
var ch1_day2_slept: bool = false

# === HARI 3: Suplai Habis — Looting Hutan (Makanan, Madu & Getah Pinus) + Kayu Susulan ===
var ch1_forage_collected: Array[bool] = [false, false, false, false, false, false]
var ch1_extra_logs_cleared: Array[bool] = [false, false, false, false, false, false]
var ch1_day3_waited_d3_night: bool = false
var ch1_day3_d3_radio_done: bool = false
var ch1_day3_slept: bool = false

# === HARI 4: Embun Pekat & Malam Hujan Deras (Tetap Berjaga Cek Genset) ===
var ch1_day4_coffee_done: bool = false
var ch1_day4_waited_rain: bool = false
var ch1_day4_rain_genset_checked: bool = false
var ch1_day4_radio_done: bool = false
var ch1_day4_slept: bool = false

# === HARI 5: Teror Malam Hujan & Penampakan Dekat Pos ===
var ch1_day5_antenna_checked: bool = false
var ch1_day5_waited_rain: bool = false
var ch1_day5_door_locked: bool = false
var ch1_day5_radio_done: bool = false
var ch1_day5_slept: bool = false

# === HARI 6: Sabotase Genset, Jalan Tertutup & Sobekan Log Pak Darma (nama kunci legacy day3_* dijaga untuk kompatibilitas save) ===
var ch1_day3_genset_checked: bool = false
var ch1_road_checked: bool = false
var ch1_day3_supplies_packed: bool = false
var ch1_torn_pages_found: bool = false
var ch1_day6_slept: bool = false
var ch1_day4_desa_visited: bool = false
var ch1_busi_collected: bool = false
var ch1_busi_installed: bool = false
var ch1_day5_warned_sari_jaka: bool = false
var rupiah: int = 150000
var ch1_day4_returned_post: bool = false
var ch1_day5_office_visited: bool = false
var ch1_day5_darma_desk_checked: bool = false
var ch1_day5_returned_post: bool = false
var ch1_day6_halte_note_found: bool = false
var ch1_day7_halte_checked: bool = false
var ch1_day7_gate_checked: bool = false

# === HARI 7: Klimaks Chapter 1 — Malam Tanpa Kembali ===
var ch1_day7_coffee_done: bool = false
var ch1_day3_waited_night: bool = false
var ch1_day3_radio_done: bool = false

# Transient state untuk cutscene transisi waktu ("wait_time_transition")
var pending_wait_target_hour: float = 18.25
var pending_wait_label: String = ""

# === CHAPTER 2: Investigasi Murni Petunjuk Hutan Larangan ===
var ch2_clue_pembalak: bool = false
var ch2_clue_jurang: bool = false
var ch2_clue_rawa: bool = false
var ch2_final_log_found: bool = false
var ch2_escaped: bool = false
var ch2b_hendra_ht_done: bool = false

# === CHAPTER 3: Desa Kosong Dukuh Sela (Investigasi 5 Babak + NPC Rigged Mixamo) ===
var ch3_clue_daftar: bool = false
var ch3_clue_pesan: bool = false
var ch3_clue_sesajen: bool = false
var ch3_kentongan_rung: bool = false
var ch3_talked_sari: bool = false
var ch3_talked_jaka: bool = false
var ch3_confronted_darma: bool = false
var ch3_hendra_arrived: bool = false

# === CHAPTER 4: Stasiun Loko Tua & Jalur Kayu (5 Babak) ===
var ch4_chase_completed: bool = false
var ch4_talked_sari: bool = false
var ch4_talked_jaka: bool = false
var ch4_talked_darma: bool = false
var ch4_car_inspected: bool = false
var ch4_lever_pulled: bool = false
var ch4_lorry_stage: int = 0 # 0..3 (3 = gerbang terowongan jebol)
var ch4_tunnel_talked_sari: bool = false
var ch4_tunnel_talked_jaka: bool = false
var ch4_tunnel_talked_darma: bool = false

# === CHAPTER 5: Pos Induk Kehutanan & Gudang Arsip Lama (5 Babak) ===
var ch5_hendra_confessed: bool = false
var ch5_archive_key_found: bool = false
var ch5_blackout_active: bool = false
var ch5_pendopo_key_received: bool = false
var ch5_battery_taken: bool = false
var ch5_medkit_taken: bool = false

# === CHAPTER 6: Rawa Paku Bumi & Tiga Petilasan ===
var ch6_patok_states: Array[String] = ["", "", ""]
var ch6_pending_patok_idx: int = -1
var ch6_pursuit_started: bool = false

# === CHAPTER 7: Jantung Wono Peteng (Klimaks Final & 4 Ending) ===
var ch7_lanterns_lit: Array[bool] = [false, false, false]
var ch7_boss_defeated: bool = false
var ch7_darma_talked: bool = false
var ch7_ally_talked: bool = false
var ch7_hendra_talked: bool = false

# Inventory consumable & key items
var consumables: Dictionary = {
	"berry": 0,
	"mushroom": 0,
	"herb": 0,
	"honey": 0,
	"bamboo_water": 0,
	"resin": 0,
}

var selected_consumable: String = ""
var journal_entries: Array[String] = []


func reset_all() -> void:
	ch1_arrived_post = false
	ch1_hendra_briefed = false
	ch1_day1_unpacked = false
	ch1_phone_tutorial_done = false
	ch1_phone_tutorial_apps.clear()
	ch1_logbook_read = false
	ch1_notice_board_inspected = false
	harvested_mushrooms.clear()
	discovered_items.clear()
	ch1_day2_supply_notified = false
	ch1_yard_logs_cleared = [false, false, false, false, false, false]
	ch1_day1_coffee_done = false
	ch1_day1_waited_dusk = false
	ch1_fuel_collected = false
	ch1_genset_running = false
	ch1_day1_door_locked = false
	ch1_day1_waited_night = false
	ch1_day1_radio_done = false
	ch1_day1_slept = false

	ch1_day2_door_inspected = false
	ch1_day2_coffee_done = false
	ch1_patok_checked = [false, false, false]
	ch1_patrol_logs_cleared = [false, false, false, false, false]
	ch1_day2_antenna_checked = false
	ch1_supply_collected = false
	ch1_day2_waited_night = false
	ch1_day2_radio_done = false
	ch1_day2_slept = false

	ch1_forage_collected = [false, false, false, false, false, false]
	ch1_extra_logs_cleared = [false, false, false, false, false, false]
	ch1_day3_waited_d3_night = false
	ch1_day3_d3_radio_done = false
	ch1_day3_slept = false

	ch1_day4_coffee_done = false
	ch1_day4_waited_rain = false
	ch1_day4_rain_genset_checked = false
	ch1_day4_radio_done = false
	ch1_day4_slept = false

	ch1_day5_antenna_checked = false
	ch1_day5_waited_rain = false
	ch1_day5_door_locked = false
	ch1_day5_radio_done = false
	ch1_day5_slept = false

	ch1_day3_genset_checked = false
	ch1_road_checked = false
	ch1_day3_supplies_packed = false
	ch1_torn_pages_found = false
	ch1_day6_slept = false
	ch1_day4_desa_visited = false
	ch1_busi_collected = false
	ch1_busi_installed = false
	ch1_day5_warned_sari_jaka = false
	rupiah = 150000
	ch1_day4_returned_post = false
	ch1_day5_office_visited = false
	ch1_day5_darma_desk_checked = false
	ch1_day5_returned_post = false
	ch1_day6_halte_note_found = false
	ch1_day7_halte_checked = false
	ch1_day7_gate_checked = false

	ch1_day7_coffee_done = false
	ch1_day3_waited_night = false
	ch1_day3_radio_done = false

	pending_wait_target_hour = 18.25
	pending_wait_label = ""

	ch2_clue_pembalak = false
	ch2_clue_jurang = false
	ch2_clue_rawa = false
	ch2_final_log_found = false
	ch2_escaped = false
	ch2b_hendra_ht_done = false
	ch3_clue_daftar = false
	ch3_clue_pesan = false
	ch3_clue_sesajen = false
	ch3_kentongan_rung = false
	ch3_talked_sari = false
	ch3_talked_jaka = false
	ch3_confronted_darma = false
	ch3_hendra_arrived = false
	ch4_chase_completed = false
	ch4_talked_sari = false
	ch4_talked_jaka = false
	ch4_talked_darma = false
	ch4_car_inspected = false
	ch4_lever_pulled = false
	ch4_lorry_stage = 0
	ch4_tunnel_talked_sari = false
	ch4_tunnel_talked_jaka = false
	ch4_tunnel_talked_darma = false
	ch5_hendra_confessed = false
	ch5_archive_key_found = false
	ch5_blackout_active = false
	ch5_pendopo_key_received = false
	ch5_battery_taken = false
	ch5_medkit_taken = false
	ch6_patok_states = ["", "", ""]
	ch6_pending_patok_idx = -1
	ch6_pursuit_started = false
	ch7_lanterns_lit = [false, false, false]
	ch7_boss_defeated = false
	ch7_darma_talked = false
	ch7_ally_talked = false
	ch7_hendra_talked = false

	consumables = {
		"berry": 0,
		"mushroom": 0,
		"herb": 0,
		"honey": 0,
		"bamboo_water": 0,
		"resin": 0,
	}
	selected_consumable = ""
	journal_entries = [
		"[HARI 1 - POS SEKTOR IV] Bima tiba untuk menggantikan Pak Darma. Temui Pak Hendra di depan Pos Sektor IV untuk briefing tugas."
	]
	quest_updated.emit()
	inventory_updated.emit()


func get_yard_log_count() -> int:
	var c: int = 0
	for done: bool in ch1_yard_logs_cleared:
		if done:
			c += 1
	return c


func get_ch6_patok_done_count() -> int:
	var c6: int = 0
	for st: String in ch6_patok_states:
		if not st.is_empty():
			c6 += 1
	return c6


func is_ch6_patoks_done() -> bool:
	return get_ch6_patok_done_count() >= 3


func get_ch7_lantern_count() -> int:
	var c7: int = 0
	for lit: bool in ch7_lanterns_lit:
		if lit:
			c7 += 1
	return c7


func is_ch7_lanterns_done() -> bool:
	return get_ch7_lantern_count() >= 3


func get_patrol_log_count() -> int:
	var c: int = 0
	for done: bool in ch1_patrol_logs_cleared:
		if done:
			c += 1
	return c


func get_patok_count() -> int:
	var c: int = 0
	for checked: bool in ch1_patok_checked:
		if checked:
			c += 1
	return c


func is_day2_fieldwork_done() -> bool:
	return get_patok_count() >= 3 and get_patrol_log_count() >= 4


func get_ch1_forage_count() -> int:
	var c: int = 0
	for done: bool in ch1_forage_collected:
		if done:
			c += 1
	return c


func get_day3_extra_log_count() -> int:
	var c: int = 0
	for i: int in range(mini(3, ch1_extra_logs_cleared.size())):
		if ch1_extra_logs_cleared[i]:
			c += 1
	return c


func get_day4_extra_log_count() -> int:
	var c: int = 0
	for i: int in range(3, mini(6, ch1_extra_logs_cleared.size())):
		if ch1_extra_logs_cleared[i]:
			c += 1
	return c


func get_ch2_clue_count() -> int:
	var c: int = 0
	if ch2_clue_pembalak:
		c += 1
	if ch2_clue_jurang:
		c += 1
	if ch2_clue_rawa:
		c += 1
	return c


func is_ch1_gate_unlocked() -> bool:
	return ch1_day3_radio_done


func get_ch4_briefing_count() -> int:
	var c: int = 0
	if ch4_talked_sari:
		c += 1
	if ch4_talked_jaka:
		c += 1
	if ch4_talked_darma:
		c += 1
	return c


func is_ch4_briefing_done() -> bool:
	return get_ch4_briefing_count() >= 3


func get_ch3_clue_count() -> int:
	var c: int = 0
	if ch3_clue_daftar:
		c += 1
	if ch3_clue_pesan:
		c += 1
	if ch3_clue_sesajen:
		c += 1
	return c


func is_ch3_clues_done() -> bool:
	return get_ch3_clue_count() >= 3


func is_patok_claw_event_active() -> bool:
	return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day >= 2 and ch1_day2_door_inspected


func is_genset_sabotaged() -> bool:
	return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day >= 6


func get_wait_prompt_label() -> String:
	var day: int = GameManager.current_day
	if day == 1 and ch1_day1_coffee_done and not ch1_day1_waited_dusk:
		return "Menunggu / Beristirahat hingga Petang (18:15)"
	if day == 1 and ch1_day1_door_locked and not ch1_day1_waited_night:
		return "Berjaga di Pos hingga Malam (20:30)"
	if day == 2 and ch1_supply_collected and not ch1_day2_waited_night:
		return "Berjaga di Pos hingga Malam (21:00)"
	if day == 3 and get_day3_extra_log_count() >= 2 and not ch1_day3_waited_d3_night:
		return "Berjaga di Pos hingga Malam (20:30)"
	if day == 4 and ch1_day4_returned_post and not ch1_day4_waited_rain:
		return "Berjaga hingga Malam Hujan (20:15)"
	if day == 5 and ch1_day5_returned_post and not ch1_day5_waited_rain:
		return "Berjaga hingga Malam Hujan Deras (20:30)"
	if day >= 7 and ch1_day7_coffee_done and not ch1_day3_waited_night:
		return "Berjaga di Pos hingga Malam Puncak (20:15)"
	return "Beristirahat / Menunggu di Pos"


func get_chapter_title() -> String:
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_2B:
			return "Chapter 2B — Jalur Jurang Kabut"
		GameManager.ChapterId.CHAPTER_3:
			return "Chapter 3 — Dukuh Sela"
		GameManager.ChapterId.CHAPTER_4:
			return "Chapter 4 — Stasiun Loko Tua"
		GameManager.ChapterId.CHAPTER_5:
			return "Chapter 5 — Pos Induk Kehutanan"
		GameManager.ChapterId.CHAPTER_6:
			return "Chapter 6 — Rawa Paku Bumi"
		GameManager.ChapterId.CHAPTER_7:
			return "Chapter 7 — Jantung Wono Peteng"
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch2_returned_to_post:
				return "Menuju Dukuh Sela — Pos Sektor IV"
			return "Hari %d — Pos Sektor IV" % GameManager.current_day
		_:
			return "Hutan Larangan — %s" % GameManager.get_forest_zone_name()


func _make_obj(
	id: String,
	title: String,
	short_hud_text: String,
	phone_detail: String,
	location_hint: String,
	target_npc: String,
	target_pos: Vector2,
	is_completed: bool = false
) -> Dictionary:
	return {
		"id": id,
		"title": title,
		"short_hud_text": short_hud_text,
		"phone_detail": phone_detail,
		"location_hint": location_hint,
		"target_npc": target_npc,
		"target_pos": target_pos,
		"chapter": int(GameManager.current_chapter),
		"day": GameManager.current_day,
		"is_completed": is_completed,
	}


# Single Source of Truth untuk HUD atas-tengah, Panel Quest, HP Tasks/Map, & NpcMarker 3D!
func get_active_objective_data() -> Dictionary:
	# === CHAPTER 4-7: FONDASI MODULAR ===
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_4:
			if not is_ch4_briefing_done():
				var next_npc_id: String = "ch4_sari"
				var next_npc_title: String = "Sari (Depo Loko Tua)"
				var next_npc_pos: Vector2 = Vector2(-15.0, 1.4)
				if ch4_talked_sari and not ch4_talked_jaka:
					next_npc_id = "ch4_jaka"
					next_npc_title = "Jaka (Depo Loko Tua)"
					next_npc_pos = Vector2(-13.8, 2.6)
				elif ch4_talked_sari and ch4_talked_jaka and not ch4_talked_darma:
					next_npc_id = "ch4_darma"
					next_npc_title = "Pak Darma (Depo Loko Tua)"
					next_npc_pos = Vector2(-15.2, 3.4)
				return _make_obj(
					"ch4_survivor_briefing",
					next_npc_title,
					"[Stasiun Loko] Koordinasi dengan penyintas di dekat Depo Loko Tua (%d/3)." % get_ch4_briefing_count(),
					"Kalian berhasil lolos dari kejaran dan bersembunyi di dekat dinding Depo Loko Tua. Bicaralah dengan Sari, Jaka, dan Pak Darma untuk membagi peran sebelum memeriksa area stasiun.",
					"Sisi timur Depo Loko Tua (-14.5, 2.2)",
					next_npc_id,
					next_npc_pos
				)
			if not ch4_car_inspected:
				return _make_obj(
					"ch4_car_archive",
					"Mobil Dinas Terperosok",
					"[Stasiun Loko] Periksa mobil dinas Pak Hendra yang terperosok di sisi barat rel.",
					"Sesuai petunjuk Pak Darma, periksa mobil dinas tim penyegel di sisi barat jalur rel untuk mengambil Peta 3 Patok Induk Segel dan Kaset Rekaman 1996. Hati-hati — jangan buat suara keras!",
					"Sisi barat rel selatan (-16.5, 36)",
					"",
					Vector2(-16.5, 36.0)
				)
			if not ch4_lever_pulled:
				return _make_obj(
					"ch4_lever_switch",
					"Tuas Jalur Rel (Pos Jaga)",
					"[Stasiun Loko] Tarik tuas pemindah jalur rel di dalam Pos Jaga Rel.",
					"Sesuai rencana Jaka, masuklah ke Pos Jaga Rel di sisi barat rel dan tarik tuas wesel ke jalur utama utara agar lori kayu bisa menghantam gerbang terowongan.",
					"Pos Jaga Rel (-11.5, -26)",
					"",
					Vector2(-11.5, -26.0)
				)
			if ch4_lorry_stage < 3:
				var lz_map: Array[float] = [-18.0, -34.0, -50.0]
				return _make_obj(
					"ch4_lorry_push",
					"Lori Kayu (%d/3)" % ch4_lorry_stage,
					"[Stasiun Loko] Dorong lori kayu untuk mendobrak gerbang terowongan (%d/3)!" % ch4_lorry_stage,
					"Dorong lori kayu berat di rel utama sebanyak 3 kali untuk menjebol gerbang besi terowongan utara. Suara derit lori bisa memancing ancaman — tetap waspada!",
					"Rel utama utara",
					"",
					Vector2(0.0, lz_map[clampi(ch4_lorry_stage, 0, 2)])
				)
			return _make_obj(
				"ch4_exit_tunnel",
				"Terowongan Utara",
				"[Stasiun Loko] Gerbang besi jebol! Temui penyintas (opsional) & masuki terowongan ke Pos Induk.",
				"Gerbang besi terowongan sudah didobrak lori kayu! Sari, Jaka, dan Pak Darma menunggu di dekat mulut terowongan utara. Masuki terowongan menuju Pos Induk Kehutanan.",
				"Dalam terowongan utara (0, -76)",
				"",
				Vector2(0.0, -76.0)
			)
		GameManager.ChapterId.CHAPTER_5:
			if not ch5_hendra_confessed:
				return _make_obj(
					"ch5_talk_hendra",
					"Ruang Radio Pusat",
					"[Pos Induk] Masuk lobi dan periksa sumber suara statis di Ruang Radio Pusat (kiri).",
					"Suara statis radio terdengar dari sayap kiri gedung Pos Induk. Buka pintu Ruang Radio Pusat untuk memeriksa siapa yang berada di dalam.",
					"Ruang Radio Pusat (-8.2, 6.2)",
					"pak_hendra_ch5",
					Vector2(-8.2, 6.2)
				)
			if not ch5_archive_key_found:
				return _make_obj(
					"ch5_archive_key",
					"Kunci Arsip (Ruang Rapat)",
					"[Pos Induk] Cari Kunci Ruang Arsip di dalam Ruang Rapat Lama (kanan).",
					"Pak Hendra mengaku selamat dari insiden 1996 (30 tahun lalu) dan dipaksa menutupi arsipnya, sebelum Pak Darma bertugas 15 tahun sejak 2011. Masuk ke Ruang Rapat Lama di sisi timur lobi untuk mengambil Kunci Ruang Arsip.",
					"Ruang Rapat Lama (7.6, 5.4)",
					"",
					Vector2(7.6, 5.4)
				)
			if not GameManager.ch5_archive_1966_found:
				return _make_obj(
					"ch5_archive_1966",
					"Berkas Perjanjian 1966",
					"[Pos Induk] Buka Ruang Arsip & baca Berkas Asli Perjanjian 1966.",
					"Gunakan kunci untuk membuka pintu Ruang Arsip di sayap barat utara gedung. Baca dokumen asli tentang 3 Paku Bumi & Sang Penunggu.",
					"Ruang Arsip (-8.2, -6.5)",
					"",
					Vector2(-8.2, -6.5)
				)
			if not ch5_pendopo_key_received:
				return _make_obj(
					"ch5_return_hendra",
					"Pak Hendra (BLACKOUT!)",
					"[Pos Induk] LISTRIK PADAM! Kembali ke Ruang Radio menemui Pak Hendra sekarang!",
					"Seluruh lampu gedung padam setelah berkas 1966 dibuka! Suara ketukan & entitas mengelilingi halaman parkir — segera kembali ke Ruang Radio untuk mendapatkan Kunci Pendopo Petilasan.",
					"Ruang Radio Pusat (-8.2, 6.2)",
					"pak_hendra_ch5",
					Vector2(-8.2, 6.2)
				)
			return _make_obj(
				"ch5_exit_north_gate",
				"Gerbang Parkir Utara",
				"[Pos Induk] Bawa Kunci Pendopo & buka Gerbang Utara menuju Rawa Paku Bumi!",
				"Keputusan sudah diambil dan Kunci Pendopo Petilasan ada di tanganmu. Keluar lewat pintu utara melewati halaman parkir menuju Rawa Paku Bumi.",
				"Gerbang Parkir Utara (0, -46)",
				"",
				Vector2(0.0, -46.0)
			)
		GameManager.ChapterId.CHAPTER_6:
			if not is_ch6_patoks_done():
				var p_pos6: Array[Vector2] = [Vector2(-42.0, 10.0), Vector2(0.0, -8.0), Vector2(42.0, 10.0)]
				var p_names6: Array[String] = ["Petilasan Barat (Beringin Tua)", "Petilasan Tengah (Sumur Darah)", "Petilasan Timur (Batu Altar)"]
				var p_idx6: int = 0
				for i6: int in range(3):
					if ch6_patok_states[i6].is_empty():
						p_idx6 = i6
						break
				return _make_obj(
					"ch6_patoks",
					p_names6[p_idx6],
					"[Rawa Paku Bumi] Proses 3 Patok Petilasan (%d/3 — Patah: %d | Kuat: %d)." % [get_ch6_patok_done_count(), GameManager.ch6_patok_broken, GameManager.ch6_patok_reinforced],
					"Susuri jembatan papan rawa menuju 3 Petilasan Kuno (Barat, Tengah, Timur). Di tiap patok, tentukan apakah akan mematahkannya dengan kapak atau memperkuatnya.",
					p_names6[p_idx6],
					"",
					p_pos6[p_idx6]
				)
			return _make_obj(
				"ch6_exit_pendopo",
				"Gerbang Pendopo Inti (Utara)",
				"[Rawa Paku Bumi] LARI! Pak Darma mengejar — tembus Gerbang Pendopo Inti di Utara!",
				"Ketiga patok telah ditentukan nasibnya dan Gerbang Utara terbuka! Hindari Pak Darma yang dirasuki kabut dan lari masuk ke Jantung Wono Peteng.",
				"Gerbang Pendopo Inti (-Z)",
				"",
				Vector2(0.0, -64.0)
			)
		GameManager.ChapterId.CHAPTER_7:
			if not is_ch7_lanterns_done():
				var l_pos7: Array[Vector2] = [Vector2(-22.0, 13.0), Vector2(22.0, 13.0), Vector2(0.0, -25.0)]
				var l_names7: Array[String] = ["Lentera Barat Daya", "Lentera Tenggara", "Lentera Utara"]
				var l_idx7: int = 0
				for i7: int in range(3):
					if not ch7_lanterns_lit[i7]:
						l_idx7 = i7
						break
				var boss_hint_short: String = "Arena aman! Nyalakan 3 Lentera (%d/3)." % get_ch7_lantern_count() if ch7_boss_defeated else "Nyalakan 3 Lentera (%d/3). Sorot senter/tebas Penunggu!" % get_ch7_lantern_count()
				var boss_hint_detail: String = "Penunggu Wono Peteng telah tumbang! Nyalakan sisa Lentera Penanda Arah (Barat Daya, Tenggara, Utara) untuk membuka Altar Segel." if ch7_boss_defeated else "Wujud Asli Penunggu Wono Peteng berpatroli di sekitar pendopo. Nyalakan ketiga Lentera Penanda Arah (Barat Daya, Tenggara, Utara). Arahkan senter <12m untuk stun 4 detik, lalu dekati & tebas dengan Kapak (waspadai regenerasi HP bila tidak diserang!)."
				return _make_obj(
					"ch7_lanterns",
					l_names7[l_idx7],
					"[Jantung Wono Peteng] " + boss_hint_short,
					boss_hint_detail,
					l_names7[l_idx7],
					"",
					l_pos7[l_idx7]
				)
			return _make_obj(
				"ch7_seal_altar",
				"Altar Segel Inti",
				"[Klimaks] Semua lentera aktif! Tebas / aktifkan Altar Segel di Pendopo untuk Keputusan Final!",
				"Ketiga Lentera Penanda Arah telah menyala dan rune Altar Segel berpendar. Naik ke Pendopo Segel Inti, lalu tebas dengan Kapak atau aktifkan Altar Segel. Pilihan akhir yang tersedia bergantung pada keputusanmu sejak Chapter 3 hingga Chapter 6.",
				"Pendopo Segel Inti (tengah arena)",
				"",
				Vector2(0.0, -1.8)
			)

	# === CHAPTER 2B: JALUR JURANG KABUT MENUJU DUKUH SELA ===
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		if not ch2b_hendra_ht_done:
			return _make_obj(
				"ch2b_bridge",
				"Jembatan Gantung Jurang Kabut",
				"Ikuti jalur hutan berliku menuju Jembatan Gantung Jurang Kabut.",
				"Buka Peta Dukuh Sela di HP -> Arsip Foto bila perlu. Susuri jalur hutan pinus berliku ke utara hingga mencapai Jembatan Gantung kayu di atas Jurang Kabut, lalu seberangi pelan-pelan.",
				"Jembatan Gantung Utara (Jurang Kabut)",
				"",
				Vector2(0.0, 18.0)
			)
		return _make_obj(
			"ch2b_gapura",
			"Gapura Desa Kosong Dukuh Sela",
			"Susuri punggung bukit utara menuju Gapura Batu Dukuh Sela.",
			"Kamu telah menyeberangi Jurang Kabut dan sinyal HT Pak Hendra terputus. Ikuti patok batu kuno hingga tiba di Gapura Batu Dukuh Sela.",
			"Gapura Batu Dukuh Sela (Ujung Utara)",
			"",
			Vector2(0.0, -78.0)
		)

	# === CHAPTER 3: DESA KOSONG DUKUH SELA (5 BABAK INVESTIGASI) ===
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		if not is_ch3_clues_done():
			var next_title: String = "Balai Desa Tua"
			var next_pos: Vector2 = Vector2(-2.0, 4.0)
			var next_loc: String = "Balai Desa (tengah desa)"
			var next_detail: String = "Desa ini benar-benar sunyi dan terbengkalai. Periksa Buku Daftar Warga Hilang di meja Balai Desa Tua, pesan terakhir di Rumah Warga Selatan-Barat, dan jejak sesajen di Sumur Tua."
			if ch3_clue_daftar and not ch3_clue_pesan:
				next_title = "Rumah Selatan-Barat"
				next_pos = Vector2(-17.2, 41.2)
				next_loc = "Teras Rumah Warga Selatan-Barat"
				next_detail = "Buku daftar warga terhenti mendadak. Selidiki pesan & foto terakhir warga di teras Rumah Selatan-Barat."
			elif ch3_clue_daftar and ch3_clue_pesan and not ch3_clue_sesajen:
				next_title = "Sumur Tua Berlumut"
				next_pos = Vector2(0.0, -32.2)
				next_loc = "Sumur Tua (utara Balai Desa)"
				next_detail = "Satu petunjuk lagi — periksa jejak sesajen tua di tepi Sumur Berlumut di utara Balai Desa."
			return _make_obj(
				"ch3_clues",
				next_title,
				"[Dukuh Sela] Selidiki desa kosong & temukan petunjuk awal (%d/3)." % get_ch3_clue_count(),
				next_detail,
				next_loc,
				"",
				next_pos
			)
		if not ch3_talked_sari:
			return _make_obj(
				"ch3_talk_sari",
				"Langgar Tua (Barat)",
				"[Dukuh Sela] Terdengar suara tangisan dari barat! Periksa Langgar Tua sekarang.",
				"Setelah 3 petunjuk terkumpul, terdengar bisikan dan tangisan samar dari arah barat desa. Dekati Langgar/Mushola Tua terbengkalai untuk memeriksa siapa yang bersembunyi di sana.",
				"Belakang serambi Langgar Tua (Barat)",
				"sari",
				Vector2(-50.8, -14.2)
			)
		if not ch3_talked_jaka:
			return _make_obj(
				"ch3_talk_jaka",
				"Jaka (Gudang Kayu Timur)",
				"[Dukuh Sela] Susuri sisi timur desa untuk menemui Jaka di dekat Gudang Kayu.",
				"Sari mengungkap rahasia penjaga pengganti 15 tahun. Susuri jalan tanah menuju Warung/Gudang Kayu Tua di timur desa untuk menemui Jaka.",
				"Dekat Warung/Gudang Kayu (Timur)",
				"jaka",
				Vector2(52.8, -26.5)
			)
		if not ch3_confronted_darma:
			return _make_obj(
				"ch3_confront_darma",
				"Pak Darma (Gerbang Segel Utara)",
				"[Dukuh Sela] Menuju Gerbang Segel Utara! Hadapi Pak Darma di tengah kabut.",
				"Jaka membongkar motif tim penyegel Pak Hendra. Berjalanlah ke Gerbang Segel Utara yang berkabut pekat untuk menghadapi Pak Darma.",
				"Gerbang Segel Utara (-Z)",
				"pak_darma",
				Vector2(0.0, -70.5)
			)
		return _make_obj(
			"ch3_confront_hendra",
			"Pak Hendra (Gerbang Selatan)",
			"[Dukuh Sela] Pak Hendra tiba di Gerbang Selatan! Hadapi dia sekarang.",
			"Konfrontasi dengan Pak Darma selesai. Pak Hendra telah tiba di Gerbang Selatan — hadapi dia sebelum segel makin tak terkendali.",
			"Gerbang Selatan Dukuh Sela (+Z)",
			"pak_hendra_ch3",
			Vector2(0.0, 64.0)
		)

	# === CHAPTER 1: POS PENGAWASAN SEKTOR IV ===
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return _make_obj(
				"ch2_return_decision",
				"Radio HT (Menuju Dukuh Sela)",
				"Gunakan Radio HT di meja jaga (lapor Pak Hendra atau langsung berangkat ke Dukuh Sela).",
				"Semua bukti dari Hutan Larangan dan Buku Log Terakhir sudah berada di tanganmu. Operasikan Radio HT di meja jaga Pos Sektor IV — lapor dulu ke Pak Hendra atau langsung berangkat menuju Dukuh Sela.",
				"Meja Jaga Pos Sektor IV",
				"",
				Vector2(-1.08, 2.45)
			)

		# --- HARI 1 ---
		if not ch1_hendra_briefed:
			return _make_obj(
				"ch1_talk_hendra",
				"Pak Hendra (Depan Pos)",
				"[Hari 1] Temui Pak Hendra di depan Pos Sektor IV untuk briefing tugas.",
				"Kepala Sektor Pak Hendra sedang menunggumu di depan beranda Pos Sektor IV. Dekati dan bicara dengannya untuk menerima arahan tugas jaga, lokasi genset, buku log, dan aturan patroli.",
				"Halaman depan Pos Sektor IV",
				"pak_hendra_ch1",
				Vector2(1.55, 7.6)
			)
		if not ch1_day1_unpacked:
			return _make_obj(
				"day1_unpack",
				"Ransel Kamar Tidur",
				"[Hari 1] Masuk ke kamar tidur dan letakkan ranselmu di samping ranjang.",
				"Briefing selesai dan Pak Hendra sudah pamit kembali ke jalan raya. Masuk ke kamar tidur di sisi kanan pos lalu taruh ransel dinasmu di samping ranjang.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(2.35, -0.95)
			)
		if not ch1_phone_tutorial_done and GameManager.current_day == 1:
			return _make_obj(
				"ch1_phone_tutorial",
				"HP Bima (Pojok Kanan Atas)",
				"[Hari 1] Buka HP Bima (ikon berkedip) — cek Peta GPS, Equipment & Stat (%d/2)." % mini(ch1_phone_tutorial_apps.size(), 2),
				"Sebelum mulai bertugas di hutan, ketuk ikon HP yang berkedip di pojok kanan atas untuk mengenal Peta GPS, Equipment perlengkapan, dan Stat kondisi fisik Bima.",
				"Ikon HP berkedip di pojok kanan atas layar",
				"",
				Vector2(-3.05, 3.05)
			)
		if not ch1_logbook_read:
			return _make_obj(
				"read_logbook",
				"Buku Log Pak Darma",
				"[Hari 1] Masuk ke Ruang Arsip dan periksa Buku Log Pak Darma.",
				"Periksa catatan tugas terakhir Pak Darma di atas meja Ruang Arsip (sisi kiri dalam pos) untuk memastikan status serah terima Sektor IV.",
				"Ruang Arsip (kiri dalam pos)",
				"",
				Vector2(-3.05, 3.05)
			)
		if get_yard_log_count() < 5 and not ch1_day1_slept:
			var ylogs: Array[Vector2] = [Vector2(-3.8, 12.5), Vector2(4.6, 16.0), Vector2(-6.5, -1.5), Vector2(6.8, 7.2), Vector2(-4.4, -10.5), Vector2(3.8, -11.5)]
			var next_idx: int = 0
			for i: int in range(mini(ylogs.size(), ch1_yard_logs_cleared.size())):
				if not ch1_yard_logs_cleared[i]:
					next_idx = i
					break
			return _make_obj(
				"clear_yard_logs",
				"Kayu Tumbang Pos #%d" % (next_idx + 1),
				"[Hari 1] Bersihkan kayu/dahan tumbang di halaman pos dengan Kapak (%d/5)." % get_yard_log_count(),
				"Tiga halaman terakhir Buku Log sobek paksa! Sambil menenangkan diri, bereskan 5 batang kayu tumbang di sekitar halaman pos menggunakan Kapak.",
				"Halaman sekitar Pos Sektor IV",
				"",
				ylogs[next_idx]
			)
		if not ch1_day1_coffee_done:
			return _make_obj(
				"day1_coffee",
				"Kompor Kopi Dapur",
				"[Hari 1] Masak air & seduh kopi hangat di kompor dapur pos.",
				"Halaman pos sudah bersih dari kayu tumbang. Masuk ke dapur belakang pos untuk memasak air dan menyeduh kopi hangat guna memulihkan tenaga.",
				"Dapur belakang pos",
				"",
				Vector2(-2.55, -4.56)
			)
		if not ch1_day1_waited_dusk:
			return _make_obj(
				"wait_day1_dusk",
				"Kursi Teras / Meja Pos",
				"[Hari 1] Beristirahat / menunggu di kursi teras atau meja pos hingga petang (18:15).",
				"Tugas siang sudah beres. Duduk menunggu di kursi teras depan atau meja jaga hingga petang tiba (18:15 WIB) sebelum menyalakan genset pos.",
				"Kursi teras depan / meja jaga",
				"",
				Vector2(-2.60, 4.72)
			)
		if not ch1_fuel_collected:
			return _make_obj(
				"pickup_fuel",
				"Jeriken Bensin (Gudang)",
				"[Hari 1] Petang tiba — ambil Jeriken Bensin di gudang samping kanan pos.",
				"Hari sudah masuk petang. Ambil jeriken bahan bakar di gudang kayu sisi kanan luar pos agar genset bisa dinyalakan sebelum malam gelap.",
				"Gudang samping kanan pos",
				"",
				Vector2(6.2, -1.8)
			)
		if not ch1_genset_running and not ch1_day1_slept:
			return _make_obj(
				"start_genset",
				"Genset Belakang Pos",
				"[Hari 1] Nyalakan Genset di belakang pos agar listrik & radio aktif.",
				"Bawa jeriken bensin ke unit genset di belakang pos untuk menghidupkan lampu ruangan dan pemancar Radio HT.",
				"Halaman belakang pos",
				"",
				Vector2(0.0, -7.8)
			)
		if not ch1_day1_door_locked:
			return _make_obj(
				"lock_front_door",
				"Pintu Depan Pos",
				"[Hari 1] Kunci pintu depan pos sebelum malam makin gelap.",
				"Genset menyala dan lampu pos hidup. Periksa dan kunci grendel pintu depan pos rapat-rapat demi keamanan jaga malam.",
				"Pintu utama pos",
				"",
				Vector2(0.0, 4.35)
			)
		if not ch1_day1_waited_night:
			return _make_obj(
				"wait_day1_night",
				"Meja Jaga / Kursi Teras",
				"[Hari 1] Berjaga di meja pos atau kursi teras hingga malam (20:30) sebelum lapor HT.",
				"Pintu depan sudah terkunci rapat. Berjaga sejenak di meja pos atau kursi teras hingga jam laporan malam tiba (20:30 WIB).",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day1_radio_done:
			return _make_obj(
				"day1_radio",
				"Radio HT Pos",
				"[Hari 1] Lapor laporan harian Hari 1 ke Pak Hendra lewat Radio HT.",
				"Sudah waktunya laporan jaga malam Hari 1. Gunakan Radio HT di meja jaga untuk melapor kondisi pos dan 3 halaman buku log yang sobek.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		if not ch1_day1_slept:
			return _make_obj(
				"sleep_day1",
				"Ranjang Kamar Tidur",
				"[Hari 1] Istirahat & tidur di ranjang kamar tidur pos.",
				"Laporan malam Hari 1 terputus dan kentongan jauh sempat terdengar dari utara. Beristirahatlah di ranjang kamar tidur untuk melanjutkan tugas esok pagi.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 2 ---
		if not ch1_day2_door_inspected:
			return _make_obj(
				"day2_door",
				"Pintu Depan Pos",
				"[Hari 2] Periksa pintu depan pos yang terasa dingin & terbuka sedikit!",
				"Kamu terbangun karena hawa dingin dari ruang depan. Periksa pintu utama pos — padahal semalam sudah dikunci rapat.",
				"Pintu utama pos",
				"",
				Vector2(0.0, 4.35)
			)
		if not ch1_day2_coffee_done:
			return _make_obj(
				"day2_coffee",
				"Kompor Kopi Dapur",
				"[Hari 2] Seduh kopi hangat di dapur sebelum berangkat patroli.",
				"Jejak lumpur basah ditemukan di teras depan. Tenangkan diri dengan menyeduh kopi hangat di dapur sebelum menjalankan patroli batas hutan.",
				"Dapur belakang pos",
				"",
				Vector2(-2.55, -4.56)
			)
		if not is_day2_fieldwork_done():
			var next_pos: Vector2 = Vector2(-26.0, 26.0)
			var next_title: String = "Patok Batas #1"
			if get_patok_count() < 3:
				var patoks: Array[Vector2] = [Vector2(-26.0, 26.0), Vector2(28.0, 12.0), Vector2(-24.0, -40.0)]
				for i: int in range(3):
					if not ch1_patok_checked[i]:
						next_pos = patoks[i]
						next_title = "Patok Batas #%d" % (i + 1)
						break
			else:
				var plogs: Array[Vector2] = [Vector2(-15.5, 19.5), Vector2(16.5, 8.5), Vector2(-18.0, -24.0), Vector2(14.0, -14.5), Vector2(-12.5, 4.5)]
				for i: int in range(mini(plogs.size(), ch1_patrol_logs_cleared.size())):
					if not ch1_patrol_logs_cleared[i]:
						next_pos = plogs[i]
						next_title = "Kayu Jalur Patroli #%d" % (i + 1)
						break
			return _make_obj(
				"day2_patrol",
				next_title,
				"[Hari 2] Patroli Patok Batas (%d/3) & bersihkan kayu jalur (%d/4)." % [get_patok_count(), get_patrol_log_count()],
				"Lakukan inspeksi 3 Patok Batas Hutan di jalur patroli, sekaligus bersihkan 4 kayu tumbang yang menghalangi jalan dengan Kapak.",
				"Area hutan sekitar pos (cek GPS)",
				"",
				next_pos
			)
		if not ch1_day2_antenna_checked:
			return _make_obj(
				"day2_antenna",
				"Antena Radio Pos",
				"[Hari 2] Periksa tiang Antena Radio di samping kanan pos — sinyal mulai terganggu.",
				"Patroli selesai dengan temuan cakaran & sobekan seragam Polhut. Sinyal HT mendadak mendesis keras — cek tiang Antena Radio di sisi kanan luar pos.",
				"Sisi kanan luar Pos Sektor IV",
				"",
				Vector2(4.85, 2.2)
			)
		if not ch1_supply_collected:
			if not ch1_day2_supply_notified:
				return _make_obj(
					"day2_post_antenna",
					"Halaman Pos Sektor IV",
					"[Hari 2] Tenangkan diri di sekitar pos setelah melihat siluet di balik kabut.",
					"Kabel antena radio sempat tertarik lepas dan sosok samar terlihat di balik kabut utara lalu menghilang.",
					"Halaman sekitar Pos Sektor IV",
					"",
					Vector2(0.0, 6.0)
				)
			return _make_obj(
				"day2_supply",
				"Kardus Paket Suplai",
				"[Hari 2] Cek pinggir jalan aspal selatan — terdengar klakson mobil kurir suplai.",
				"Terdengar suara klakson mobil dari arah jalan raya selatan. Kemungkinan kurir baru saja menurunkan paket suplai di tepi jalan aspal KM 14.",
				"Tepi utara jalan aspal selatan",
				"",
				Vector2(4.4, 47.4)
			)
		if not ch1_day2_waited_night:
			return _make_obj(
				"wait_day2_night",
				"Meja Jaga / Kursi Teras",
				"[Hari 2] Berjaga di meja pos atau kursi teras hingga malam (21:00) sebelum lapor HT.",
				"Nota kurir menyebut sosok tua berseragam Polhut berdiri di depan gerbang utara. Berjaga di dalam pos hingga jadwal laporan malam (21:00 WIB).",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day2_radio_done:
			return _make_obj(
				"day2_radio",
				"Radio HT Pos",
				"[Hari 2] Lapor laporan harian Hari 2 ke Pak Hendra di Radio HT meja jaga.",
				"Malam Hari 2 telah tiba. Gunakan Radio HT di meja jaga untuk melaporkan temuan cakaran patok, siluet Gerbang Utara, dan nota kurir.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		if not ch1_day2_slept:
			return _make_obj(
				"sleep_day2",
				"Ranjang Kamar Tidur",
				"[Hari 2] Kembali ke kamar tidur untuk beristirahat sebelum esok hari.",
				"Frekuensi kantor pusat tidak bisa dihubungi dan justru suara Pak Darma masuk dari dalam hutan. Istirahatlah di ranjang kamar tidur pos.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 3: Suplai Habis — Looting Hutan (Makanan, Madu & Getah Pinus) + Kayu Susulan ---
		if get_ch1_forage_count() < 6:
			var f_coords: Array[Vector2] = [
				Vector2(-11.5, 11.0), Vector2(12.0, 15.5),
				Vector2(-14.0, -7.5), Vector2(13.5, -6.0),
				Vector2(-11.0, -24.5), Vector2(11.5, -26.5),
			]
			var f_names: Array[String] = [
				"Berry Hutan #1", "Berry Hutan #2",
				"Madu Liar #1", "Madu Liar #2",
				"Getah Pinus / Resin #1", "Getah Pinus / Resin #2",
			]
			var f_idx: int = 0
			for fi: int in range(6):
				if not ch1_forage_collected[fi]:
					f_idx = fi
					break
			return _make_obj(
				"day3_looting",
				"Cari Bekal Hutan",
				"[Hari 3] Stok menipis! Cari sesuatu di sekitar hutan yang bisa dimanfaatkan (%d/6)." % get_ch1_forage_count(),
				"Persediaan makanan menipis dan baterai senter hampir habis. Jelajahi pinggir hutan sekitar pos untuk mencari bahan atau barang apa saja yang bisa dimanfaatkan.",
				"Pinggir hutan sekitar Pos Sektor IV",
				"",
				f_coords[f_idx]
			)
		if get_day3_extra_log_count() < 2 and not ch1_day3_slept:
			var e3_coords: Array[Vector2] = [Vector2(-5.2, 22.0), Vector2(5.8, 25.5), Vector2(-2.2, 27.0)]
			var e3_i: int = 0
			for i3: int in range(3):
				if not ch1_extra_logs_cleared[i3]:
					e3_i = i3
					break
			return _make_obj(
				"day3_extra_logs",
				"Kayu Tumbang Susulan #%d" % (e3_i + 1),
				"[Hari 3] Tebang kayu tumbang baru di jalur selatan pos dengan Kapak (%d/2)." % get_day3_extra_log_count(),
				"Bekal hutan & resin senter sudah terkumpul! Bersihkan 2 batang kayu baru yang jatuh menghalangi jalur selatan pos dengan Kapak.",
				"Jalur selatan sekitar pos",
				"",
				e3_coords[e3_i]
			)
		if not ch1_day3_waited_d3_night:
			return _make_obj(
				"wait_day3_d3_night",
				"Meja Jaga / Kursi Teras",
				"[Hari 3] Berjaga di pos hingga malam (20:30) sebelum lapor HT Hari 3.",
				"Kayu sudah dibersihkan dan perbekalan hutan siap. Berjaga di meja pos atau kursi teras hingga malam (20:30 WIB).",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day3_d3_radio_done:
			return _make_obj(
				"day3_d3_radio",
				"Radio HT Pos",
				"[Hari 3] Lapor kondisi harian Hari 3 lewat Radio HT meja jaga.",
				"Malam Hari 3 tiba. Lapor perkembangan pos dan kekurangan suplai lewat Radio HT di meja jaga.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		if not ch1_day3_slept:
			return _make_obj(
				"sleep_day3",
				"Ranjang Kamar Tidur",
				"[Hari 3] Tidur di kamar tidur pos untuk beristirahat menuju Hari 4.",
				"Radio hanya menangkap desisan aneh. Istirahatlah di ranjang kamar tidur pos.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 4: Embun Pekat & Malam Hujan Deras Tetap Berjaga ---
		if not ch1_day4_coffee_done:
			return _make_obj(
				"day4_coffee",
				"Kompor Kopi Dapur",
				"[Hari 4] Embun pagi pekat! Seduh kopi hangat di dapur sebelum kerja lapangan.",
				"Pagi Hari 4 diselimuti embun sangat tebal. Hangatkan badan dengan menyeduh kopi di kompor dapur dulu.",
				"Dapur belakang pos",
				"",
				Vector2(-2.55, -4.56)
			)
		if get_day4_extra_log_count() < 2 and not ch1_day4_slept:
			var e4_coords: Array[Vector2] = [Vector2(-9.5, -18.0), Vector2(9.2, -21.0), Vector2(0.5, -24.5)]
			var e4_i: int = 0
			for i4: int in range(3):
				if not ch1_extra_logs_cleared[3 + i4]:
					e4_i = i4
					break
			return _make_obj(
				"day4_extra_logs",
				"Kayu Badai Utara #%d" % (e4_i + 1),
				"[Hari 4] Tebang kayu tumbang akibat angin di sisi utara pos (%d/2)." % get_day4_extra_log_count(),
				"Angin semalam menumbangkan 2 batang kayu lagi di jalur utara pos. Bersihkan dengan Kapak sebelum hujan turun.",
				"Sisi utara halaman pos",
				"",
				e4_coords[e4_i]
			)
		if not ch1_day4_desa_visited:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
				return _make_obj(
					"day4_talk_sari_jaka",
					"Jaka & Sari (Warung Desa)",
					"[Hari 4] Temui Jaka & Sari di Warung Desa Kalirejo untuk ambil busi genset & bertukar kabar.",
					"Kamu sudah tiba di Desa Kalirejo. Hampiri Jaka dan Sari di depan warung untuk mengambil suku cadang genset sekaligus menanyakan kabar Pak Darma.",
					"Depan Warung Desa Kalirejo (seberang selatan jalan raya)",
					"",
					Vector2(0.0, 36.2)
				)
			return _make_obj(
				"ch1_bus_to_desa",
				"Halte Bus Sektor IV KM 14",
				"[Hari 4] Jalan ke Halte KM 14 & naik bus ke Warung Desa Kalirejo ambil busi genset.",
				"Busi cadangan genset habis. Mumpung masih siang, jalan ke Halte Sektor IV di pinggir jalan aspal selatan dan naik bus antar-desa ke Desa Kalirejo.",
				"Halte Sektor IV (jalan aspal selatan)",
				"",
				Vector2(-2.2, 58.0)
			)
		if not ch1_day4_returned_post:
			return _make_obj(
				"ch1_bus_return_post",
				"Halte Bus Desa Kalirejo",
				"[Hari 4] Naik bus sore kembali ke Pos Sektor IV sebelum badai hujan turun.",
				"Busi genset sudah didapat dan kontak Sari serta Jaka sudah tersimpan di HP. Kembali ke halte dan naik bus arah utara pulang ke Pos Sektor IV.",
				"Halte Desa Kalirejo (sisi selatan jalan raya)",
				"",
				Vector2(-4.2, 29.2)
			)
		if not ch1_day4_waited_rain:
			return _make_obj(
				"wait_day4_rain",
				"Meja Jaga / Kursi Teras",
				"[Hari 4] Berjaga di pos hingga malam hujan deras tiba (20:15).",
				"Langit mulai mendung gelap. Berjaga di meja pos hingga malam (20:15 WIB) — siap-siap menghadapi hujan deras.",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day4_rain_genset_checked:
			return _make_obj(
				"day4_rain_genset",
				"Genset Belakang (Hujan Deras)",
				"[Hari 4] Hujan deras malam hari! Keluar & periksa Genset belakang pos yang tersendat.",
				"Hujan deras dan petir mengguyur Pos Sektor IV! Meski hujan lebat, kamu wajib keluar mengecek dan menstabilkan Genset di belakang pos.",
				"Halaman belakang pos (tengah hujan)",
				"",
				Vector2(0.0, -7.8)
			)
		if not ch1_day4_radio_done:
			return _make_obj(
				"day4_radio",
				"Radio HT Pos",
				"[Hari 4] Kembali ke dalam & lapor kondisi jaga malam hujan lewat Radio HT.",
				"Genset kembali stabil di tengah hujan. Segera masuk dan lapor situasi malam Hari 4 lewat Radio HT.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		if not ch1_day4_slept:
			return _make_obj(
				"sleep_day4",
				"Ranjang Kamar Tidur",
				"[Hari 4] Istirahat & tidur di kamar tidur pos diiringi suara hujan.",
				"Tugas jaga malam di tengah hujan deras selesai. Tidurlah di kamar untuk memulihkan tenaga.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 5: Teror Malam Hujan & Penampakan Dekat Pos ---
		if not ch1_day5_antenna_checked:
			return _make_obj(
				"day5_antenna",
				"Antena Radio Pos",
				"[Hari 5] Embun pagi masih menyelimuti pos — cek Antena Radio yang tersambar angin hujan.",
				"Hujan deras semalam membuat tiang antena radio kembali goyah. Periksa kotak sambungan antena di sisi kanan luar pos.",
				"Sisi kanan luar Pos Sektor IV",
				"",
				Vector2(4.85, 2.2)
			)
		if not ch1_day5_office_visited:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
				return _make_obj(
					"day5_talk_hendra_office",
					"Pak Hendra (Kantor Dinas)",
					"[Hari 5] Masuk ke Kantor Dinas Kehutanan dan temui Pak Hendra.",
					"Kamu tiba di Kantor Dinas Kehutanan. Masuk ke ruang utama dan tanyakan langsung soal kabar Pak Darma kepada Pak Hendra.",
					"Lobi / Ruang Utama Kantor Dinas (sisi utara jalan raya)",
					"",
					Vector2(-0.6, 7.2)
				)
			return _make_obj(
				"ch1_bus_to_office",
				"Halte Bus Sektor IV KM 14",
				"[Hari 5] Naik bus dari Halte KM 14 menuju Kantor Dinas Kehutanan menemui Pak Hendra.",
				"Cerita Sari & Jaka makin janggal. Mumpung bus pagi masih beroperasi, pergi ke Halte KM 14 untuk naik bus ke Kantor Dinas Kehutanan.",
				"Halte Sektor IV (jalan aspal selatan)",
				"",
				Vector2(-2.2, 58.0)
			)
		if not ch1_day5_darma_desk_checked:
			return _make_obj(
				"day5_check_darma_desk",
				"Meja Kerja Lama Pak Darma",
				"[Hari 5] Mumpung Pak Hendra keluar, periksa meja kerja lama Pak Darma!",
				"Pak Hendra tampak defensif saat ditanya soal Dukuh Sela dan keluar mengambil berkas. Cepat periksa map di atas meja kerja lama Pak Darma di sayap barat-utara ruangan!",
				"Meja Kerja Lama (sayap barat-utara Kantor Dinas)",
				"",
				Vector2(-8.2, -6.5)
			)
		if not ch1_day5_returned_post:
			return _make_obj(
				"ch1_bus_return_post",
				"Halte Bus Kantor Dinas",
				"[Hari 5] Cepat naik bus kembali ke Pos Sektor IV sebelum Pak Hendra curiga!",
				"Foto 1996 & memo Pak Darma membuktikan Pak Hendra berbohong! Kamu bisa sempatkan memperingatkan Jaka & Sari di Warung seberang selatan, lalu naik bus pulang ke Pos Sektor IV dari halte.",
				"Halte seberang selatan Kantor Dinas",
				"",
				Vector2(-4.2, 29.2)
			)
		if not ch1_day5_waited_rain:
			return _make_obj(
				"wait_day5_rain",
				"Meja Jaga / Kursi Teras",
				"[Hari 5] Berjaga di pos hingga malam hujan kembali turun (20:30).",
				"Awan hitam kembali menggantung di atas hutan. Berjaga di meja pos hingga malam (20:30 WIB).",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day5_door_locked:
			return _make_obj(
				"day5_lock_door",
				"Pintu Depan Pos",
				"[Hari 5] Sosok Polhut di bawah hujan! Cepat kunci rapat pintu depan pos!",
				"Kamu baru saja melihat sosok berseragam Polhut berdiri menatapmu di tengah hujan! Kunci grendel pintu depan pos sekarang juga!",
				"Pintu utama pos",
				"",
				Vector2(0.0, 4.35)
			)
		if not ch1_day5_radio_done:
			return _make_obj(
				"day5_radio",
				"Radio HT Pos",
				"[Hari 5] Cek Radio HT - paksa Pak Hendra menjawab soal sosok di luar pos!",
				"Pintu sudah terkunci! Segera gunakan Radio HT di meja jaga untuk melaporkan penampakan di luar pos.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		if not ch1_day5_slept:
			return _make_obj(
				"sleep_day5",
				"Ranjang Kamar Tidur",
				"[Hari 5] Coba beristirahat di kamar tidur meski ketegangan memuncak.",
				"Frekuensi kantor tidak menjawab. Cobalah tidur sebentar di kamar tidur pos menuju Hari 6.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 6: Sabotase Genset, Jalan Keluar Tertutup & Sobekan Log Pak Darma ---
		if not ch1_day3_genset_checked:
			return _make_obj(
				"day3_genset",
				"Genset Belakang Pos",
				"[Hari 6] Listrik pos padam total! Cek Genset di belakang pos sekarang.",
				"Kamu terbangun dalam gelap dan suara mesin genset lenyap. Segera periksa kondisi genset di halaman belakang pos.",
				"Halaman belakang pos",
				"",
				Vector2(0.0, -7.8)
			)
		if not ch1_road_checked:
			return _make_obj(
				"day3_road",
				"Jalan Aspal Keluar",
				"[Hari 6] Lari ke jalan aspal selatan untuk mengecek akses keluar & sinyal HP!",
				"Genset telah disabotase — kabel utamanya putus dan bodinya penuh bekas cakaran! Periksa jalan aspal selatan untuk mencari jalur evakuasi atau sinyal HP.",
				"Jalan aspal KM 14 (sisi timur)",
				"",
				Vector2(14.5, 52.0)
			)
		if not ch1_day6_halte_note_found:
			return _make_obj(
				"day6_check_halte_note",
				"Bangku Halte Sektor IV",
				"[Hari 6] Jalur bus putus! Periksa tas & catatan tertinggal di bangku Halte Sektor IV.",
				"Pohon raksasa memutus jalan raya dan tidak ada lagi bus yang bisa melintas. Di bangku Halte Sektor IV tampak tas kain & catatan tergesa-gesa milik Jaka.",
				"Halte Sektor IV (seberang jalan aspal)",
				"",
				Vector2(-2.2, 58.0)
			)
		if not ch1_day3_supplies_packed:
			return _make_obj(
				"day3_supplies",
				"Bekal Darurat Dapur",
				"[Hari 6] Jalan keluar buntu! Kumpulkan bekal darurat (air, herbal & resin) di dapur.",
				"Pohon raksasa tumbang menutup jalan aspal dan sinyal HP nol bar. Segera kembali ke dapur pos untuk mengemas logistik darurat.",
				"Dapur belakang pos",
				"",
				Vector2(2.4, -4.55)
			)
		if not ch1_torn_pages_found:
			return _make_obj(
				"day3_torn_pages",
				"Sobekan Kertas (Nakas)",
				"[Hari 6] Periksa sobekan kertas catatan tersembunyi di atas nakas kamar tidur.",
				"Bekal darurat sudah siap. Periksa sobekan kertas menguning di atas nakas kamar tidur untuk menemukan catatan terakhir yang disembunyikan Pak Darma.",
				"Atas nakas kamar tidur",
				"",
				Vector2(3.66, 2.90)
			)
		if not ch1_day6_slept:
			return _make_obj(
				"sleep_day6",
				"Ranjang Kamar Tidur",
				"[Hari 6] Istirahat terakhir sebelum Hari ke-7 di Pos Sektor IV.",
				"Sobekan kertas membuktikan Pak Darma tidak cuti — segel Dukuh Sela melemah! Istirahat sejenak untuk bersiap menghadapi Hari ke-7.",
				"Kamar tidur (kanan dalam pos)",
				"",
				Vector2(3.45, -0.25)
			)

		# --- HARI 7: KLIMAKS CHAPTER 1 — Malam Tanpa Kembali ---
		if not ch1_day7_halte_checked:
			return _make_obj(
				"day7_check_halte_fog",
				"Halte Sektor IV (Berkabut)",
				"[Hari 7] Cek terakhir Halte Sektor IV di jalan selatan yang tertutup kabut pekat.",
				"Genap 7 hari terkurung. Pastikan sekali lagi kondisi Halte Sektor IV di selatan apakah ada harapan bantuan atau bus yang bisa menembus kabut.",
				"Halte Sektor IV (jalan aspal selatan)",
				"",
				Vector2(-2.2, 58.0)
			)
		if not ch1_day7_gate_checked:
			return _make_obj(
				"day7_check_north_gate",
				"Gerbang Hutan Larangan (Utara)",
				"[Hari 7] Periksa gembok & bekas cakaran baru di Gerbang Utara Hutan Larangan.",
				"Tidak ada jalan keluar dari selatan. Periksa kondisi Gerbang Utara di ujung halaman pos sebelum bersiap menghadapi malam ketujuh.",
				"Gerbang Utara (-Z, 77 m dari pos)",
				"",
				Vector2(0.0, -76.5)
			)
		if not ch1_day7_coffee_done:
			return _make_obj(
				"day7_coffee",
				"Kompor Kopi Dapur",
				"[Hari 7] Hari terakhir di pos — seduh kopi terakhir untuk menguatkan diri.",
				"Genap 7 hari terkurung di Pos Sektor IV. Seduh kopi terakhir di dapur sebelum menunggu jendela frekuensi malam puncak.",
				"Dapur belakang pos",
				"",
				Vector2(-2.55, -4.56)
			)
		if not ch1_day3_waited_night:
			return _make_obj(
				"wait_day3_night",
				"Meja Jaga / Kursi Teras",
				"[Hari 7] Berjaga di pos hingga malam puncak (20:15) sebelum panggilan darurat HT.",
				"Malam ketujuh segera tiba. Berjaga di meja pos hingga jendela frekuensi malam (20:15 WIB) untuk panggilan darurat terakhir.",
				"Meja jaga / kursi teras",
				"",
				Vector2(-0.52, 2.55)
			)
		if not ch1_day3_radio_done:
			return _make_obj(
				"day3_radio",
				"Radio HT (Panggilan Darurat)",
				"[Hari 7] Lakukan panggilan darurat terakhir ke Pak Hendra lewat Radio HT.",
				"Malam ketujuh telah tiba. Kirim panggilan darurat terakhir lewat Radio HT meja jaga sebelum memutuskan masuk ke Hutan Larangan.",
				"Meja jaga dalam pos",
				"",
				Vector2(-1.08, 2.45)
			)
		return _make_obj(
			"enter_ch2",
			"Gerbang Hutan Larangan",
			"[Hari 7] Gerbang Utara terbuka! Masuk ke Hutan Larangan mencari Pak Darma.",
			"Panggilan darurat gagal dan Gerbang Hutan Larangan di sisi utara terbuka sendiri di tengah malam ketujuh. Melangkahlah ke utara untuk memulai Chapter 2.",
			"Gerbang Utara (-Z, 78 m dari pos)",
			"",
			Vector2(0.0, -78.0)
		)

	# === CHAPTER 2: HUTAN LARANGAN & GUA PETILASAN ===
	if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
		var loop_text: String = "Susuri jalur Hutan Larangan menuju persimpangan tanpa tanda. (Petunjuk: %d/3)" % get_ch2_clue_count()
		if GameManager.ch2_loop_count > 0:
			loop_text = "Jalur terasa berulang... terus melangkah dan pilih cabang di persimpangan."
		return _make_obj(
			"ch2_loop",
			"Persimpangan Hutan Larangan",
			loop_text,
			"Kabut pekat membuat sinyal GPS error total. Ikuti jalan setapak ke utara dan pilih cabang jalan hingga menembus bioma tujuan berikutnya. (Petunjuk terkumpul: %d/3)" % get_ch2_clue_count(),
			"Jalur hutan berliku",
			"",
			Vector2(0.0, 82.0)
		)

	match GameManager.ch2_zone:
		GameManager.ForestZone.RIMBA_PEMBALAK:
			if not ch2_clue_pembalak:
				return _make_obj(
					"ch2_clue_pembalak",
					"Catatan Kamp Pembalak",
					"Cari & baca Catatan Kamp Pembalak di area Hutan Gundul.",
					"Telusuri bekas kamp pembalak liar di Hutan Gundul untuk membaca catatan mengapa para pekerja kabur ketakutan.",
					"Kamp Pembalak (sisi timur jalur)",
					"",
					Vector2(TerrainBuilder.ch2_trail_x(-6.0) + 6.8, -6.0)
				)
		GameManager.ForestZone.JURANG_AKAR:
			if not ch2_clue_jurang:
				return _make_obj(
					"ch2_clue_jurang",
					"Lencana Pak Darma",
					"Temukan Lencana & Catatan Peringatan Pak Darma di pangkal akar raksasa.",
					"Cari lencana dan rekaman peringatan Pak Darma di bawah lilitan akar pohon raksasa di Jurang Akar.",
					"Pangkal akar raksasa (kiri jalur)",
					"",
					Vector2(TerrainBuilder.ch2_trail_x(18.0) - 2.3, 18.0)
				)
		GameManager.ForestZone.RAWA_KABUT:
			if not ch2_clue_rawa:
				return _make_obj(
					"ch2_clue_rawa",
					"Repeater HT Pak Darma",
					"Periksa Tas Lapangan & Repeater HT Pak Darma di pinggir Rawa Kabut.",
					"Periksa tas lapangan dan pemancar HT Pak Darma di tepi rawa berkabut untuk melacak posisi terakhirnya.",
					"Tepi Rawa Kabut (kanan jalur)",
					"",
					Vector2(TerrainBuilder.ch2_trail_x(24.0) + 2.6, 24.0)
				)

	if GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0:
		if not ch2_final_log_found:
			return _make_obj(
				"ch2_cave_log",
				"Altar Gua Labirin",
				"Masuk ke Gua Labirin Petilasan (WAJIB SNEAK!) dan ambil Buku Log Terakhir.",
				"Ini adalah area terakhir. Masuklah ke Gua Labirin Petilasan dengan posisi mengendap-endap (Sneak) agar tidak memicu Penunggu Gua, lalu ambil Buku Log Terakhir di altar dalam.",
				"Gua Labirin (ujung utara jalur)",
				"",
				Vector2(0.0, 117.5)
			)
		return _make_obj(
			"ch2_return_gate",
			"Jalur Rahasia Dukuh Sela",
			"Keluar pelan dari gua dan ikuti Peta Rahasia Dukuh Sela lewat Gerbang Selatan!",
			"Buku Log Terakhir & Peta Jalur Rahasia Dukuh Sela telah ditemukan! Mengendap keluar dari Gua Labirin lalu menuju Gerbang Selatan untuk memasuki Jalur Jurang Kabut menuju Dukuh Sela.",
			"Gerbang Selatan (-Z) -> Jalur Jurang Kabut",
			"",
			Vector2(0.0, -114.0)
		)

	return _make_obj(
		"ch2_next_biome",
		"Gerbang Selatan",
		"Petunjuk area ini sudah ditemukan (%d/3). Kembali ke Gerbang Selatan untuk mencari jalur bioma lain." % get_ch2_clue_count(),
		"Petunjuk di bioma ini sudah diamankan. Kembali ke Gerbang Selatan untuk kembali ke persimpangan dan menuju area bioma berikutnya.",
		"Gerbang Selatan (-Z)",
		"",
		Vector2(0.0, -114.0)
	)


func get_active_objective() -> String:
	return str(get_active_objective_data().get("short_hud_text", ""))


func get_quest_checklist() -> Array[Dictionary]:
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_4:
			return [
				{"text": "Babak 1: Koordinasi dengan Sari, Jaka & Pak Darma (%d/3)" % get_ch4_briefing_count(), "done": is_ch4_briefing_done()},
				{"text": "Babak 2: Periksa mobil dinas terperosok (Peta 3 Patok & Kaset 1996)", "done": ch4_car_inspected},
				{"text": "Babak 3: Tarik tuas pemindah jalur rel di pos jaga", "done": ch4_lever_pulled},
				{"text": "Babak 4: Dorong lori kayu mendobrak gerbang terowongan (%d/3)" % ch4_lorry_stage, "done": ch4_lorry_stage >= 3},
				{"text": "Babak 5: Masuki terowongan menuju Pos Induk Kehutanan (Ch 5)", "done": false},
			]
		GameManager.ChapterId.CHAPTER_5:
			return [
				{"text": "Babak 1: Temukan Pak Hendra di Ruang Radio Pusat", "done": ch5_hendra_confessed},
				{"text": "Babak 2: Ambil Kunci Ruang Arsip di Ruang Rapat Lama", "done": ch5_archive_key_found},
				{"text": "Babak 3: Buka Ruang Arsip & baca Berkas Perjanjian 1966", "done": GameManager.ch5_archive_1966_found},
				{"text": "Babak 4: Hadapi Event Blackout & kembali ke Pak Hendra", "done": ch5_pendopo_key_received},
				{"text": "Babak 5: Buka Gerbang Utara menuju Rawa Paku Bumi (Ch 6)", "done": false},
			]
		GameManager.ChapterId.CHAPTER_6:
			return [
				{"text": "Babak 1: Petilasan Barat — Pohon Beringin Tua (%s)" % ("Selesai" if not ch6_patok_states[0].is_empty() else "Belum"), "done": not ch6_patok_states[0].is_empty()},
				{"text": "Babak 2: Petilasan Tengah — Sumur Darah Kering (%s)" % ("Selesai" if not ch6_patok_states[1].is_empty() else "Belum"), "done": not ch6_patok_states[1].is_empty()},
				{"text": "Babak 3: Petilasan Timur — Batu Altar Timur (%s)" % ("Selesai" if not ch6_patok_states[2].is_empty() else "Belum"), "done": not ch6_patok_states[2].is_empty()},
				{"text": "Babak 4: Lolos dari Pak Darma & Masuki Gerbang Pendopo Inti (Ch 7)", "done": false},
			]
		GameManager.ChapterId.CHAPTER_7:
			return [
				{"text": "Babak 1: Nyalakan 3 Lentera Penanda Arah (%d/3)" % get_ch7_lantern_count(), "done": is_ch7_lanterns_done()},
				{"text": "Babak 2: Aktifkan / Tebas Altar Segel Inti & Tentukan Akhir Wono Peteng", "done": GameManager.state == GameManager.GameState.ENDING},
			]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		return [
			{"text": "Susuri hutan berliku & seberangi Jembatan Gantung Jurang Kabut", "done": ch2b_hendra_ht_done},
			{"text": "Tiba di Gapura Batu Desa Kosong Dukuh Sela", "done": false},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		return [
			{"text": "Babak 1: Kumpulkan petunjuk awal di desa kosong (%d/3)" % get_ch3_clue_count(), "done": is_ch3_clues_done()},
			{"text": "Babak 2: Temukan Sari yang bersembunyi di Langgar Tua Barat", "done": ch3_talked_sari},
			{"text": "Babak 3: Temukan Jaka yang terluka di dekat Gudang Timur", "done": ch3_talked_jaka},
			{"text": "Babak 4: Hadapi Pak Darma di Gerbang Segel Utara", "done": ch3_confronted_darma},
			{"text": "Babak 5: Hadapi Pak Hendra di Gerbang Selatan Dukuh Sela", "done": not GameManager.ch3_choice.is_empty()},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return [
				{"text": "Kembali ke Pos Sektor IV dengan Buku Log Terakhir", "done": true},
				{"text": "Operasikan Radio HT & berangkat menuju Desa Kosong Dukuh Sela", "done": false},
			]
		return [
			{"text": "[H1] Temui Pak Hendra di depan Pos (Briefing Tugas)", "done": ch1_hendra_briefed},
			{"text": "[H1] Taruh Ransel di Kamar Tidur", "done": ch1_day1_unpacked},
			{"text": "[H1] Kenali HP Bima (Peta GPS, Equipment & Stat)", "done": ch1_phone_tutorial_done},
			{"text": "[H1] Periksa Buku Log Pak Darma di Ruang Arsip", "done": ch1_logbook_read},
			{"text": "[H1] Bersihkan Kayu Tumbang Sekitar Pos (%d/5)" % mini(get_yard_log_count(), 5), "done": get_yard_log_count() >= 5 or ch1_day1_slept},
			{"text": "[H1] Seduh Kopi Hangat di Kompor Dapur", "done": ch1_day1_coffee_done or ch1_day1_slept},
			{"text": "[H1] Menunggu di Kursi Teras / Meja Pos hingga Petang", "done": ch1_day1_waited_dusk or ch1_day1_slept},
			{"text": "[H1] Ambil Bensin & Nyalakan Genset Pos", "done": ch1_genset_running or ch1_day1_slept},
			{"text": "[H1] Kunci Pintu Depan & Berjaga hingga Malam", "done": ch1_day1_waited_night},
			{"text": "[H1] Lapor Harian Hari 1 (Radio HT) & Tidur", "done": ch1_day1_slept},
			{"text": "[H2] Cek Pintu Terbuka & Sarapan Kopi Dapur", "done": ch1_day2_coffee_done},
			{"text": "[H2] Patroli Patok (%d/3) & Bersihkan Kayu (%d/4)" % [get_patok_count(), mini(get_patrol_log_count(), 4)], "done": is_day2_fieldwork_done() or ch1_day2_slept},
			{"text": "[H2] Cek Antena Radio & Ambil Paket Suplai", "done": ch1_supply_collected or ch1_day2_slept},
			{"text": "[H2] Berjaga hingga Malam, Lapor HT & Tidur", "done": ch1_day2_slept},
			{"text": "[H3] Looting Hutan: Berry, Madu & Getah Pinus (%d/6)" % get_ch1_forage_count(), "done": get_ch1_forage_count() >= 6 or ch1_day3_slept},
			{"text": "[H3] Tebang Kayu Susulan (%d/2), Lapor HT & Tidur" % mini(get_day3_extra_log_count(), 2), "done": ch1_day3_slept},
			{"text": "[H4] Kopi Pagi & Tebang Kayu Badai (%d/2)" % mini(get_day4_extra_log_count(), 2), "done": get_day4_extra_log_count() >= 2 or ch1_day4_slept},
			{"text": "[H4] Jaga Malam Hujan Deras: Cek Genset, Lapor HT & Tidur", "done": ch1_day4_slept},
			{"text": "[H5] Cek Antena Radio & Jaga Malam Hujan (Kunci Pintu & Lapor HT)", "done": ch1_day5_slept},
			{"text": "[H6] Cek Genset Sabotase & Cek Jalan Aspal Keluar", "done": ch1_road_checked},
			{"text": "[H6] Bekal Darurat Dapur, Sobekan Nakas & Tidur", "done": ch1_day6_slept},
			{"text": "[H7] Kopi Terakhir, Berjaga hingga Malam & Panggilan Darurat HT", "done": ch1_day3_radio_done},
			{"text": "[H7] Masuk Gerbang Utara ke Hutan Larangan", "done": false},
		]
	return [
		{"text": "Petunjuk 1: Catatan Kamp Pembalak (Hutan Gundul)", "done": ch2_clue_pembalak},
		{"text": "Petunjuk 2: Lencana & Peringatan Pak Darma (Jurang Akar)", "done": ch2_clue_jurang},
		{"text": "Petunjuk 3: Tas Lapangan & Repeater HT (Rawa Kabut)", "done": ch2_clue_rawa},
		{"text": "Petunjuk Terakhir: Buku Log di Gua Labirin (Bioma Terakhir)", "done": ch2_final_log_found},
		{"text": "Ikuti Peta Rahasia menuju Jalur Jurang Kabut (Dukuh Sela)", "done": ch2_escaped},
	]


func get_visible_quest_checklist() -> Array[Dictionary]:
	var all_items: Array[Dictionary] = get_quest_checklist()
	var visible: Array[Dictionary] = []
	for item: Dictionary in all_items:
		if bool(item["done"]):
			visible.append({"text": str(item["text"]), "done": true, "active": false})
		else:
			visible.append({"text": str(item["text"]), "done": false, "active": true})
			break
	return visible


func get_completed_ratio() -> String:
	var items: Array[Dictionary] = get_quest_checklist()
	var done_count: int = 0
	for item: Dictionary in items:
		if bool(item["done"]):
			done_count += 1
	return "%d/%d" % [done_count, items.size()]


func add_consumable(item_id: String, amount: int = 1) -> void:
	consumables[item_id] = int(consumables.get(item_id, 0)) + amount
	selected_consumable = item_id
	inventory_updated.emit()


func cycle_consumable() -> void:
	var keys: Array[String] = ["berry", "herb", "honey", "bamboo_water", "mushroom", "resin"]
	var idx: int = keys.find(selected_consumable)
	for offset: int in range(1, keys.size() + 1):
		var candidate: String = keys[(idx + offset) % keys.size()]
		if int(consumables.get(candidate, 0)) > 0:
			selected_consumable = candidate
			inventory_updated.emit()
			return


func use_consumable_by_id(item_id: String) -> bool:
	if int(consumables.get(item_id, 0)) <= 0:
		return false
	selected_consumable = item_id
	return use_selected_consumable()


func get_owned_consumable_list() -> Array[String]:
	var owned: Array[String] = []
	for key: String in ["berry", "herb", "honey", "bamboo_water", "mushroom", "resin"]:
		if int(consumables.get(key, 0)) > 0:
			owned.append(key)
	return owned


func use_selected_consumable() -> bool:
	var qty: int = int(consumables.get(selected_consumable, 0))
	if qty <= 0:
		cycle_consumable()
		qty = int(consumables.get(selected_consumable, 0))
		if qty <= 0:
			GameManager.push_notification("Tas Kosong", "Cari buah berry, herbal, madu, atau air bambu di hutan.", 3.0)
			return false

	consumables[selected_consumable] = qty - 1
	match selected_consumable:
		"berry":
			GameManager.heal_and_feed(5.0, 22.0, 15.0)
			GameManager.push_notification("Makan Berry Hutan", "Lapar +22%, Stamina +15%.", 2.5)
		"herb":
			GameManager.heal_and_feed(28.0, 8.0, 20.0)
			GameManager.push_notification("Kunyah Herbal Hutan", "Nyawa +28, Stamina +20%.", 2.5)
		"honey":
			GameManager.heal_and_feed(15.0, 35.0, 35.0)
			GameManager.push_notification("Minum Madu Liar", "Lapar +35%, Stamina +35%, Nyawa +15.", 2.5)
		"bamboo_water":
			GameManager.heal_and_feed(10.0, 18.0, 45.0)
			GameManager.push_notification("Minum Air Bambu", "Stamina +45%, Lapar +18%.", 2.5)
		"mushroom":
			GameManager.heal_and_feed(8.0, 26.0, 10.0)
			GameManager.push_notification("Makan Jamur Liar", "Lapar +26%, Nyawa +8.", 2.5)
		"resin":
			GameManager.heal_and_feed(0.0, 0.0, 10.0, 45.0)
			GameManager.push_notification("Olah Getah Pinus", "Energi cadangan senter +45%.", 2.5)

	if int(consumables[selected_consumable]) <= 0:
		cycle_consumable()
	inventory_updated.emit()
	return true


func is_mushroom_harvested(spot_key: String) -> bool:
	return bool(harvested_mushrooms.get(spot_key, false))


func is_action_available(action_id: String) -> bool:
	if action_id.begins_with("harvest_mushroom:"):
		return not is_mushroom_harvested(action_id.substr(17))
	if action_id.is_empty():
		return true
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		match action_id:
			"ch4_talk_sari":
				return ch4_chase_completed and not ch4_talked_sari and ch4_lorry_stage < 3
			"ch4_talk_jaka":
				return ch4_chase_completed and not ch4_talked_jaka and ch4_lorry_stage < 3
			"ch4_talk_darma":
				return ch4_chase_completed and not ch4_talked_darma and ch4_lorry_stage < 3
			"ch4_tunnel_talk_sari":
				return ch4_lorry_stage >= 3 and not ch4_tunnel_talked_sari
			"ch4_tunnel_talk_jaka":
				return ch4_lorry_stage >= 3 and not ch4_tunnel_talked_jaka
			"ch4_tunnel_talk_darma":
				return ch4_lorry_stage >= 3 and not ch4_tunnel_talked_darma
			"ch4_car_archive":
				return ch4_chase_completed and not ch4_car_inspected
			"ch4_lever_switch":
				return is_ch4_briefing_done() and ch4_car_inspected and not ch4_lever_pulled
			"ch4_lorry_push":
				return ch4_lever_pulled and ch4_lorry_stage < 3
			"ch4_exit_tunnel":
				return ch4_lorry_stage >= 3
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		match action_id:
			"ch5_talk_hendra":
				return (not ch5_hendra_confessed) or (GameManager.ch5_archive_1966_found and not ch5_pendopo_key_received)
			"ch5_archive_key":
				return ch5_hendra_confessed and not ch5_archive_key_found
			"ch5_archive_1966":
				return ch5_archive_key_found and not GameManager.ch5_archive_1966_found
			"ch5_choose_redeem_hendra", "ch5_choose_abandon_hendra":
				return GameManager.ch5_archive_1966_found and not ch5_pendopo_key_received
			"ch5_pickup_battery":
				return not ch5_battery_taken
			"ch5_pickup_medkit":
				return not ch5_medkit_taken
			"ch5_exit_north_gate":
				return ch5_pendopo_key_received
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		match action_id:
			"ch7_lantern_1":
				return not ch7_lanterns_lit[0]
			"ch7_lantern_2":
				return not ch7_lanterns_lit[1]
			"ch7_lantern_3":
				return not ch7_lanterns_lit[2]
			"ch7_seal_altar":
				return true
			"ch7_attack_boss":
				return not ch7_boss_defeated
			"ch7_attack_stalker_0", "ch7_attack_stalker_1":
				return not ch7_boss_defeated
			"ch7_talk_darma":
				return not ch7_darma_talked
			"ch7_talk_ally":
				if not GameManager.ch4_ally_saved:
					return false
				if not ch7_ally_talked:
					return true
				return GameManager.ch3_choice == "save_villagers" and not ch7_boss_defeated
			"ch7_talk_hendra":
				return GameManager.ch5_hendra_fate == "redeemed" and not ch7_hendra_talked
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
		match action_id:
			"ch6_patok_1":
				return ch6_patok_states[0].is_empty()
			"ch6_patok_2":
				return ch6_patok_states[1].is_empty()
			"ch6_patok_3":
				return ch6_patok_states[2].is_empty()
			"ch6_exit_pendopo":
				return is_ch6_patoks_done()
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		match action_id:
			"ch2b_enter_dukuh_sela", "forage_mushroom":
				return true
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		match action_id:
			"ch3_kentongan":
				return true
			"ch3_clue_daftar":
				return not ch3_clue_daftar
			"ch3_clue_pesan":
				return not ch3_clue_pesan
			"ch3_clue_sesajen":
				return not ch3_clue_sesajen
			"ch3_talk_sari":
				return is_ch3_clues_done() and not ch3_talked_sari
			"ch3_talk_jaka":
				return ch3_talked_sari and not ch3_talked_jaka
			"ch3_confront_darma":
				return ch3_talked_sari and ch3_talked_jaka and not ch3_confronted_darma
			"ch3_confront_hendra":
				return ch3_confronted_darma and GameManager.ch3_choice.is_empty()
			"ch3_choose_save_villagers", "ch3_choose_chase_hendra":
				return ch3_confronted_darma and GameManager.ch3_choice.is_empty()
			_:
				return false
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
	if is_ch2:
		match action_id:
			"ch2_clue_pembalak":
				return not ch2_clue_pembalak
			"ch2_clue_jurang":
				return not ch2_clue_jurang
			"ch2_clue_rawa":
				return not ch2_clue_rawa
			"ch2_final_log":
				return not ch2_final_log_found
			"ch2_exit_gate":
				return ch2_final_log_found or GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST
			_:
				return false

	# Chapter 1 (Pos Sektor IV) — strict gating agar tidak overlap
	if GameManager.ch2_returned_to_post:
		return action_id == "use_radio" or action_id == "ch2_post_report_hendra"

	var day: int = GameManager.current_day
	match action_id:
		"ch1_talk_hendra":
			return day == 1 and not ch1_hendra_briefed
		"day1_unpack":
			return day == 1 and ch1_hendra_briefed and not ch1_day1_unpacked
		"read_logbook":
			return ch1_day1_unpacked or day >= 2
		"clear_yard_log_0", "clear_yard_log_1", "clear_yard_log_2", "clear_yard_log_3", "clear_yard_log_4", "clear_yard_log_5":
			var yi: int = int(action_id.split("_")[3])
			return day == 1 and ch1_logbook_read and get_yard_log_count() < 5 and yi < ch1_yard_logs_cleared.size() and not ch1_yard_logs_cleared[yi]
		"brew_coffee":
			if day == 1:
				return get_yard_log_count() >= 5 and not ch1_day1_coffee_done
			if day == 2:
				return ch1_day2_door_inspected and not ch1_day2_coffee_done
			if day == 4:
				return not ch1_day4_coffee_done
			if day == 7:
				return not ch1_day7_coffee_done
			return false
		"wait_time":
			if day == 1 and ch1_day1_coffee_done and not ch1_day1_waited_dusk:
				return true
			if day == 1 and ch1_day1_door_locked and not ch1_day1_waited_night:
				return true
			if day == 2 and ch1_supply_collected and not ch1_day2_waited_night:
				return true
			if day == 3 and get_day3_extra_log_count() >= 2 and not ch1_day3_waited_d3_night:
				return true
			if day == 4 and ch1_day4_returned_post and not ch1_day4_waited_rain:
				return true
			if day == 5 and ch1_day5_returned_post and not ch1_day5_waited_rain:
				return true
			if day >= 7 and ch1_day7_coffee_done and not ch1_day3_waited_night:
				return true
			return false
		"pickup_fuel":
			return day == 1 and ch1_day1_waited_dusk and not ch1_fuel_collected
		"start_genset":
			if day == 1:
				return ch1_fuel_collected and not ch1_genset_running
			if day == 4:
				return ch1_day4_waited_rain and not ch1_day4_rain_genset_checked
			if day == 6:
				return not ch1_day3_genset_checked
			return false
		"front_door_check":
			if day == 1:
				return ch1_genset_running and not ch1_day1_door_locked
			if day == 2:
				return not ch1_day2_door_inspected
			if day == 5:
				return ch1_day5_waited_rain and not ch1_day5_door_locked
			return false
		"use_radio":
			if day == 1:
				return ch1_day1_waited_night and not ch1_day1_radio_done
			if day == 2:
				return ch1_day2_waited_night and not ch1_day2_radio_done
			if day == 3:
				return ch1_day3_waited_d3_night and not ch1_day3_d3_radio_done
			if day == 4:
				return ch1_day4_rain_genset_checked and not ch1_day4_radio_done
			if day == 5:
				return ch1_day5_door_locked and not ch1_day5_radio_done
			if day >= 7:
				return ch1_day3_waited_night and not ch1_day3_radio_done
			return false
		"sleep_bed":
			if day == 1:
				return ch1_day1_radio_done and not ch1_day1_slept
			if day == 2:
				return ch1_day2_radio_done and not ch1_day2_slept
			if day == 3:
				return ch1_day3_d3_radio_done and not ch1_day3_slept
			if day == 4:
				return ch1_day4_radio_done and not ch1_day4_slept
			if day == 5:
				return ch1_day5_radio_done and not ch1_day5_slept
			if day == 6:
				return ch1_torn_pages_found and not ch1_day6_slept
			return false
		"patok_0", "patok_1", "patok_2":
			var pi: int = int(action_id.split("_")[1])
			return day == 2 and ch1_day2_coffee_done and not ch1_patok_checked[pi]
		"clear_patrol_log_0", "clear_patrol_log_1", "clear_patrol_log_2", "clear_patrol_log_3", "clear_patrol_log_4":
			var pli: int = int(action_id.split("_")[3])
			return day == 2 and ch1_day2_coffee_done and get_patrol_log_count() < 4 and pli < ch1_patrol_logs_cleared.size() and not ch1_patrol_logs_cleared[pli]
		"clear_extra_log_0", "clear_extra_log_1", "clear_extra_log_2":
			var e3i: int = int(action_id.split("_")[3])
			return day == 3 and get_ch1_forage_count() >= 6 and get_day3_extra_log_count() < 2 and e3i < ch1_extra_logs_cleared.size() and not ch1_extra_logs_cleared[e3i]
		"clear_extra_log_3", "clear_extra_log_4", "clear_extra_log_5":
			var e4i: int = int(action_id.split("_")[3])
			return day == 4 and ch1_day4_coffee_done and get_day4_extra_log_count() < 2 and e4i < ch1_extra_logs_cleared.size() and not ch1_extra_logs_cleared[e4i]
		"ch1_loot_berry_0":
			return day == 3 and not ch1_forage_collected[0]
		"ch1_loot_berry_1":
			return day == 3 and not ch1_forage_collected[1]
		"ch1_loot_honey_0":
			return day == 3 and not ch1_forage_collected[2]
		"ch1_loot_honey_1":
			return day == 3 and not ch1_forage_collected[3]
		"ch1_loot_resin_0":
			return day == 3 and not ch1_forage_collected[4]
		"ch1_loot_resin_1":
			return day == 3 and not ch1_forage_collected[5]
		"check_antenna":
			if day == 2:
				return get_patok_count() >= 3 and get_patrol_log_count() >= 4 and not ch1_day2_antenna_checked
			if day == 5:
				return not ch1_day5_antenna_checked
			return false
		"pickup_road_supply":
			return day == 2 and ch1_day2_antenna_checked and not ch1_supply_collected
		"check_road_blocked":
			return day == 6 and ch1_day3_genset_checked and not ch1_road_checked
		"pack_emergency_supplies":
			return day == 6 and ch1_day6_halte_note_found and not ch1_day3_supplies_packed
		"read_torn_pages":
			return day == 6 and ch1_day3_supplies_packed and not ch1_torn_pages_found
		"ch1_bus_to_desa":
			return day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and get_day4_extra_log_count() >= 2 and not ch1_day4_desa_visited
		"npc_talk_slamet", "npc_talk_karno", "npc_talk_teguh", "npc_talk_wiro", "npc_talk_udin", "npc_talk_dimas", "npc_talk_agus":
			return true
		"day4_talk_sari_jaka":
			return (day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_day4_desa_visited) or (day == 5 and GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day5_darma_desk_checked and not ch1_day5_warned_sari_jaka)
		"inspect_notice_board":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV
		"harvest_mushroom", "forage_mushroom":
			return true
		"day4_shop_warung":
			return (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV) or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5
		"ch1_bus_to_office":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day5_antenna_checked and not ch1_day5_office_visited
		"day5_talk_hendra_office":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and not ch1_day5_office_visited
		"day5_check_darma_desk":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and ch1_day5_office_visited and not ch1_day5_darma_desk_checked
		"ch1_bus_return_post":
			return (day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and ch1_day4_desa_visited and not ch1_day4_returned_post) or (day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and ch1_day5_darma_desk_checked and not ch1_day5_returned_post)
		"day6_check_halte_note":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_road_checked and not ch1_day6_halte_note_found
		"day7_check_halte_fog":
			return day == 7 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and not ch1_day7_halte_checked
		"day7_check_north_gate":
			return day == 7 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day7_halte_checked and not ch1_day7_gate_checked
		"enter_chapter_2":
			return day >= 7 and ch1_day3_radio_done
		_:
			return true


func handle_story_action(action_id: String) -> bool:
	if action_id.begins_with("harvest_mushroom:"):
		var m_key: String = action_id.substr(17)
		if is_mushroom_harvested(m_key):
			return false
		harvested_mushrooms[m_key] = true
		add_consumable("mushroom", 1)
		AchievementManager.record_mushroom(1)
		AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.12)
		if not bool(discovered_items.get("mushroom", false)):
			discovered_items["mushroom"] = true
			GameManager.cutscene_requested.emit("first_item_mushroom")
		else:
			GameManager.push_notification("Jamur Hutan (+1)", "Jamur hutan masuk ke tas.", 2.2)
		return true
	match action_id:
		# === HARI 1 ===
		"arrive_post":
			if ch1_arrived_post:
				return false
			ch1_arrived_post = true
			if not ch1_hendra_briefed:
				GameManager.push_notification(
					"Pak Hendra Menunggu",
					"Pak Hendra berdiri di depan Pos Sektor IV. Dekati dan bicara dengannya untuk briefing tugas.",
					5.5
				)
			quest_updated.emit()
			return true

		"ch1_talk_hendra":
			if ch1_hendra_briefed:
				return false
			ch1_arrived_post = true
			ch1_hendra_briefed = true
			AudioManager.play_voice("res://assets/audio/voices/voice_hendra_ch1_welcome.ogg")
			_add_log("Pak Hendra (Briefing Hari 1)", "Tugasmu: taruh barang di kamar tidur, baca buku log di ruang arsip, bersihkan kayu tumbang, nyalakan genset sebelum malam, kunci pintu, dan lapor rutin lewat HT. Setelah briefing, Pak Hendra berpamitan kembali ke jalan raya.")
			GameManager.cutscene_requested.emit("ch1_hendra_welcome")

		"day1_unpack":
			if not ch1_hendra_briefed:
				GameManager.push_notification("Temui Pak Hendra Dulu", "Bicara dengan Pak Hendra di depan Pos Sektor IV terlebih dahulu.", 4.0)
				return false
			if ch1_day1_unpacked:
				return false
			ch1_arrived_post = true
			ch1_day1_unpacked = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -9.0)
			_add_log("Hari 1 — Kamar Pos", "Ransel diletakkan di kamar tidur. Cek pesan & fitur HP Bima (Peta GPS, Equipment, Stat) sebelum membaca Buku Log.")
			GameManager.push_notification("Pesan Pak Hendra (HP)", "Buka ikon HP berkedip di pojok kanan atas untuk mengenal Peta GPS, Equipment & Stat.", 5.5)
			GameManager.cutscene_requested.emit("day1_unpack")

		"read_logbook":
			if not ch1_day1_unpacked and GameManager.current_day == 1:
				GameManager.push_notification("Taruh Ransel Dulu", "Masuk ke kamar tidur di sebelah kanan dan taruh ranselmu dulu.", 4.0)
				return false
			if not ch1_phone_tutorial_done:
				ch1_phone_tutorial_done = true
				quest_updated.emit()
			logbook_reader_requested.emit(not ch1_logbook_read)
			return true

		"clear_yard_log_0", "clear_yard_log_1", "clear_yard_log_2", "clear_yard_log_3", "clear_yard_log_4", "clear_yard_log_5":
			if not ch1_logbook_read:
				GameManager.push_notification("Belum Waktunya", "Taruh ransel di kamar dan baca Buku Log Pak Darma di ruang arsip dulu.", 4.0)
				return false
			var yidx: int = int(action_id.split("_")[3])
			if ch1_yard_logs_cleared[yidx]:
				return false
			ch1_yard_logs_cleared[yidx] = true
			AchievementManager.record_log_chopped()
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.08)
			if get_yard_log_count() >= 5:
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.15, 16.5)
				_add_log("Hari 1 — Bersih-Bersih", "Kelima kayu tumbang di sekitar rumah pos sudah dibersihkan dengan kapak. Waktunya bikin kopi di dapur.")
				GameManager.cutscene_requested.emit("day1_clear_logs")
			else:
				GameManager.push_notification("Kayu Tumbang Dibersihkan (%d/5)" % get_yard_log_count(), "Bagus! Bersihkan sisa batang kayu tumbang di sekitar halaman pos.", 3.5)

		"ch1_loot_berry_0", "ch1_loot_berry_1", "ch1_loot_honey_0", "ch1_loot_honey_1", "ch1_loot_resin_0", "ch1_loot_resin_1":
			var loot_map: Dictionary = {
				"ch1_loot_berry_0": [0, "berry", "Buah Berry Hutan"],
				"ch1_loot_berry_1": [1, "berry", "Buah Berry Hutan"],
				"ch1_loot_honey_0": [2, "honey", "Madu Liar Hutan"],
				"ch1_loot_honey_1": [3, "honey", "Madu Liar Hutan"],
				"ch1_loot_resin_0": [4, "resin", "Getah Pinus / Resin Senter"],
				"ch1_loot_resin_1": [5, "resin", "Getah Pinus / Resin Senter"],
			}
			var info: Array = loot_map[action_id]
			var li: int = int(info[0])
			var item_k: String = str(info[1])
			var item_n: String = str(info[2])
			if ch1_forage_collected[li]:
				return false
			ch1_forage_collected[li] = true
			AchievementManager.record_forage(1)
			add_consumable(item_k, 1)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.0, 0.06)
			var first_cs: String = ""
			if item_k in ["berry", "honey", "resin"] and not bool(discovered_items.get(item_k, false)):
				discovered_items[item_k] = true
				first_cs = "first_item_" + item_k
			if get_ch1_forage_count() >= 6:
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.25, 14.5)
				_add_log("Hari 3 - Bekal Hutan", "Berhasil mengumpulkan cukup bahan dari hutan sekitar pos untuk jaga-jaga.")
				GameManager.cutscene_requested.emit("day3_looting_done")
			elif not first_cs.is_empty():
				GameManager.cutscene_requested.emit(first_cs)
			else:
				GameManager.push_notification("%s Diambil (%d/6)" % [item_n, get_ch1_forage_count()], "Masuk ke ransel (slot bawah).", 3.2)

		"clear_extra_log_0", "clear_extra_log_1", "clear_extra_log_2", "clear_extra_log_3", "clear_extra_log_4", "clear_extra_log_5":
			var eidx: int = int(action_id.split("_")[3])
			if ch1_extra_logs_cleared[eidx]:
				return false
			ch1_extra_logs_cleared[eidx] = true
			AchievementManager.record_log_chopped()
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.08)
			if GameManager.current_day == 3:
				if get_day3_extra_log_count() >= 2:
					GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.20, 17.5)
					_add_log("Hari 3 — Jalur Bersih", "Dua kayu tumbang susulan sudah dibersihkan. Berjaga di pos hingga malam (20:30) untuk lapor HT.")
					GameManager.push_notification("Kayu Susulan Bersih (2/2)", "Tugas siang Hari 3 selesai! Berjaga di meja pos hingga malam (20:30).", 5.0)
				else:
					GameManager.push_notification("Kayu Susulan Dibersihkan (1/2)", "Sisa 1 kayu tumbang lagi di jalur selatan pos.", 3.5)
			elif GameManager.current_day == 4:
				if get_day4_extra_log_count() >= 2:
					GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.20, 17.8)
					_add_log("Hari 4 — Kayu Badai Bersih", "Dua kayu tumbang sisi utara beres. Busi cadangan genset habis — segera ke Halte KM 14 naik bus ke Warung Desa Kalirejo!")
					GameManager.push_notification("Kayu Badai Bersih (2/2)", "Busi cadangan genset habis! Segera ke Halte KM 14 naik bus ke Warung Desa Kalirejo.", 5.5)
				else:
					GameManager.push_notification("Kayu Badai Dibersihkan (1/2)", "Sisa 1 kayu tumbang lagi di sisi utara pos.", 3.5)

		"brew_coffee":
			var day_c: int = GameManager.current_day
			if day_c == 1 and get_yard_log_count() >= 5 and not ch1_day1_coffee_done:
				ch1_day1_coffee_done = true
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 16.8)
				GameManager.heal_and_feed(15.0, 45.0, 50.0)
				AudioManager.play_sfx("res://assets/audio/sfx/kettle_boil.ogg", -3.0, 0.02)
				_add_log("Hari 1 — Dapur", "Menyeduh kopi hangat di kompor pos. Tugas siang beres — beristirahat/menunggu di kursi teras atau meja pos hingga petang (18:15).")
				GameManager.cutscene_requested.emit("day1_coffee")
			elif day_c == 2 and ch1_day2_door_inspected and not ch1_day2_coffee_done:
				ch1_day2_coffee_done = true
				GameManager.heal_and_feed(15.0, 45.0, 60.0)
				AudioManager.play_sfx("res://assets/audio/sfx/kettle_boil.ogg", -3.0, 0.02)
				GameManager.push_notification("Sarapan Kopi Hangat", "Stamina & lapar terisi! Sekarang patroli 3 Patok Batas & bersihkan 4 kayu tumbang di jalur patroli.", 5.0)
			elif day_c == 4 and not ch1_day4_coffee_done:
				ch1_day4_coffee_done = true
				GameManager.heal_and_feed(15.0, 45.0, 60.0)
				AudioManager.play_sfx("res://assets/audio/sfx/kettle_boil.ogg", -3.0, 0.02)
				GameManager.push_notification("Kopi Pagi Hari 4", "Badan lebih hangat! Genset semalam mulai brebet dan busi cadangan di rak habis - bereskan 2 kayu utara dulu sebelum cari busi ke desa.", 5.5)
			elif day_c == 7 and not ch1_day7_coffee_done:
				ch1_day7_coffee_done = true
				GameManager.heal_and_feed(25.0, 50.0, 80.0)
				AudioManager.play_sfx("res://assets/audio/sfx/kettle_boil.ogg", -3.0, 0.02)
				GameManager.push_notification("Kopi Terakhir Hari 7", "Tenaga penuh. Berjaga di meja pos hingga malam puncak (20:15) untuk panggilan darurat terakhir.", 5.5)
			else:
				GameManager.push_notification("Kompor Dapur", "Belum waktunya menyeduh kopi. Ikuti tugas aktifmu terlebih dahulu.", 3.5)
				return false
			AchievementManager.record_coffee()

		"wait_time":
			var day: int = GameManager.current_day
			var custom_cs: String = "wait_time_transition"
			if day == 1 and ch1_day1_coffee_done and not ch1_day1_waited_dusk:
				ch1_day1_waited_dusk = true
				pending_wait_target_hour = maxf(GameManager.hour_of_day + 0.1, 18.25)
				pending_wait_label = "Bima menunggu di pos hingga petang (18:15)..."
				_add_log("Hari 1 — Petang", "Menunggu hingga petang (18:15 WIB). Langit mulai meredup — saatnya ambil jeriken bensin & nyalakan genset.")
			elif day == 1 and ch1_day1_door_locked and not ch1_day1_waited_night:
				ch1_day1_waited_night = true
				pending_wait_target_hour = maxf(GameManager.hour_of_day + 0.1, 20.50)
				pending_wait_label = "Bima berjaga di pos hingga malam (20:30)..."
				_add_log("Hari 1 — Malam", "Berjaga hingga malam (20:30 WIB). Saatnya lapor harian ke Pak Hendra lewat Radio HT.")
			elif day == 2 and ch1_supply_collected and not ch1_day2_waited_night:
				ch1_day2_waited_night = true
				pending_wait_target_hour = maxf(GameManager.hour_of_day + 0.1, 21.00)
				pending_wait_label = "Bima berjaga di pos hingga malam (21:00)..."
				_add_log("Hari 2 — Malam", "Berjaga hingga malam (21:00 WIB). Waktunya melapor kejadian aneh hari ini lewat Radio HT.")
			elif day == 3 and get_day3_extra_log_count() >= 2 and not ch1_day3_waited_d3_night:
				ch1_day3_waited_d3_night = true
				pending_wait_target_hour = maxf(GameManager.hour_of_day + 0.1, 20.50)
				pending_wait_label = "Bima berjaga di pos hingga malam Hari 3 (20:30)..."
				_add_log("Hari 3 — Malam", "Malam Hari 3 tiba. Saatnya lapor harian lewat Radio HT.")
			elif day == 4 and ch1_day4_returned_post and not ch1_day4_waited_rain:
				ch1_day4_waited_rain = true
				GameManager.hour_of_day = 20.25
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 4 — Malam Hujan Deras", "Hujan deras & petir mengguyur pos! Lampu berkedip dan genset tersendat — wajib keluar cek genset di tengah hujan!")
				custom_cs = "day4_rain_watch"
			elif day == 5 and ch1_day5_returned_post and not ch1_day5_waited_rain:
				ch1_day5_waited_rain = true
				GameManager.hour_of_day = 20.50
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 5 — Teror Hujan Malam", "Sosok berseragam Polhut berdiri menatap dari balik pohon di tengah hujan deras! Kunci pintu depan sekarang!")
				custom_cs = "day5_night_terror"
			elif day >= 7 and ch1_day7_coffee_done and not ch1_day3_waited_night:
				ch1_day3_waited_night = true
				pending_wait_target_hour = maxf(GameManager.hour_of_day + 0.1, 20.25)
				pending_wait_label = "Bima berjaga dalam gelap hingga malam ketujuh (20:15)..."
				_add_log("Hari 7 — Malam Puncak", "Malam ketujuh tiba (20:15 WIB). Lakukan panggilan darurat terakhir lewat Radio HT!")
			else:
				GameManager.push_notification("Belum Perlu Menunggu", "Selesaikan tugas aktif saat ini terlebih dahulu.", 3.5)
				return false
			GameManager.heal_and_feed(5.0, 0.0, 25.0)
			if custom_cs == "wait_time_transition":
				AudioManager.play_sfx("res://assets/audio/sfx/amb_indoor_silence.ogg", -10.0, 0.0)
			GameManager.cutscene_requested.emit(custom_cs)

		"pickup_fuel":
			if ch1_fuel_collected:
				return false
			if not ch1_day1_waited_dusk:
				GameManager.push_notification("Belum Waktunya", "Beristirahat / menunggu di kursi teras atau meja pos hingga petang (18:15) dulu.", 4.0)
				return false
			ch1_fuel_collected = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg")
			GameManager.push_notification("Jeriken Bensin Diambil", "Bawa ke Genset di belakang pos untuk menyalakan listrik.", 4.5)

		"start_genset":
			# Hari 4 Malam Hujan: Cek & stabilkan genset di tengah hujan deras!
			if GameManager.current_day == 4 and ch1_day4_waited_rain and not ch1_day4_rain_genset_checked:
				ch1_day4_rain_genset_checked = true
				ch1_genset_running = true
				AudioManager.play_sfx("res://assets/audio/sfx/genset_start.ogg", -4.0, 0.02)
				if ch1_busi_collected and not ch1_busi_installed:
					ch1_busi_installed = true
					AchievementManager.unlock("mechanic")
					inventory_updated.emit()
					_add_log("Hari 4 — Genset & Busi Cadangan", "Busi Genset Cadangan dari Jaka berhasil dipasang! Mesin genset stabil kembali di bawah hujan deras. Segera masuk & lapor HT!")
					GameManager.push_notification("Busi Cadangan Terpasang!", "Genset kembali stabil berkat busi dari Jaka. Cepat masuk & lapor lewat Radio HT!", 5.5)
				else:
					_add_log("Hari 4 — Genset di Tengah Hujan", "Berhasil menstabilkan genset di bawah guyuran hujan deras. Segera masuk ke pos & lapor HT!")
					GameManager.push_notification("Genset Stabil Kembali!", "Lampu pos kembali menyala terang. Cepat masuk & lapor lewat Radio HT!", 5.5)
				quest_updated.emit()
				GameManager.save_game()
				return true
			# Hari 6 Pagi: Cek Genset yang mati mendadak & tercakar!
			if GameManager.current_day == 6 and not ch1_day3_genset_checked:
				ch1_day3_genset_checked = true
				ch1_genset_running = false
				AudioManager.play_sfx("res://assets/audio/sfx/genset_misfire.ogg", -3.0, 0.03)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_genset_sabotaged.ogg")
				var busi_note: String = " Busi cadangan yang kamu pasang di Hari 4 ikut dicabut paksa!" if ch1_busi_installed else ""
				_add_log("Hari 6 — Sabotase Genset", "Genset mati total! Kabel utama putus dan ada bekas cakaran dalam di bodi besinya!" + busi_note)
				GameManager.cutscene_requested.emit("day3_genset_sabotaged")
				quest_updated.emit()
				GameManager.save_game()
				return true
			if ch1_genset_running:
				return false
			if not ch1_fuel_collected:
				GameManager.push_notification("Genset Kosong", "Ambil Jeriken Bahan Bakar di gudang samping pos terlebih dahulu.", 4.0)
				return false
			ch1_genset_running = true
			GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 18.85)
			AudioManager.play_sfx("res://assets/audio/sfx/genset_start.ogg", -4.0, 0.02)
			_add_log("Hari 1 — Genset Aktif", "Genset menyala! Lampu pos hidup — kunci pintu depan pos sebelum malam makin gelap.")
			GameManager.cutscene_requested.emit("start_genset")

		"front_door_check":
			# Hari 1 Petang: Kunci pintu depan
			if ch1_genset_running and not ch1_day1_door_locked:
				ch1_day1_door_locked = true
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.10, 19.1)
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -2.0, 0.02)
				_add_log("Hari 1 — Kunci Pintu", "Pintu depan dikunci rapat. Berjaga di meja pos atau kursi teras hingga malam (20:30) untuk lapor HT.")
				GameManager.cutscene_requested.emit("day1_lock_door")
			# Hari 2 Pagi: Cek pintu terbuka sendiri & jejak lumpur di teras! (Sekaligus memicu event cakaran patok!)
			elif ch1_day1_slept and not ch1_day2_door_inspected:
				ch1_day2_door_inspected = true
				AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -7.0, 0.03)
				_add_log("Hari 2 — Kejanggalan", "Pintu depan terbuka sendiri padahal semalam dikunci! Ditemukan jejak lumpur basah di teras.")
				GameManager.cutscene_requested.emit("day2_door_open")
			# Hari 5 Malam Hujan: Kunci pintu setelah penampakan sosok Polhut!
			elif GameManager.current_day == 5 and ch1_day5_waited_rain and not ch1_day5_door_locked:
				ch1_day5_door_locked = true
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -1.5, 0.02)
				_add_log("Hari 5 — Pintu Terkunci", "Pintu depan digrendel rapat di tengah hujan deras! Segera lapor Pak Hendra lewat Radio HT.")
				GameManager.push_notification("Pintu Terkunci Rapat!", "Napas masih memburu... segera lapor lewat Radio HT di meja jaga!", 5.0)
			else:
				GameManager.push_notification("Pintu Depan Pos", "Pintu pos dalam kondisi normal saat ini.", 3.0)
				return false

		"use_radio":
			# Pulang dari Hutan Larangan -> Keputusan Akhir!
			if GameManager.ch2_returned_to_post:
				GameManager.final_decision_requested.emit()
				return true
			# Hari 7 Malam: Panggilan darurat terakhir -> dibajak + Bima merespon + Gerbang Utara terbuka!
			if GameManager.current_day >= 7 and ch1_day3_waited_night and not ch1_day3_radio_done:
				ch1_day3_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -7.0, 0.04)
				AudioManager.play_voice_sequence([
					"res://assets/audio/voices/voice_darma_ht_day3.ogg",
					"res://assets/audio/voices/voice_bima_ht_day7_resp.ogg",
				], -1.0)
				_add_log("Hari 7 — Gerbang Terbuka", "Panggilan darurat ke Pak Hendra gagal total. Kentongan bertalu dari utara dan Gerbang Hutan Larangan terbuka sendiri!")
				GameManager.cutscene_requested.emit("day3_radio_last")
				quest_updated.emit()
				GameManager.save_game()
				return true
			if not ch1_genset_running:
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -8.0, 0.05)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ht_static_react.ogg", -0.5)
				GameManager.push_notification("Radio Mati", "Nyalakan Genset di belakang pos dulu agar pemancar aktif.", 4.0)
				return false
			if GameManager.current_day == 1 and ch1_day1_waited_night and not ch1_day1_radio_done:
				ch1_day1_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -7.5, 0.04)
				AudioManager.play_voice_sequence([
					"res://assets/audio/voices/voice_darma_ht_day1.ogg",
					"res://assets/audio/voices/voice_bima_ht_day1_resp.ogg",
				], -1.0)
				_add_log("Laporan Hari 1 (Radio HT)", "Lapor harian terputus-putus & disela pesan misterius lewat HT. Kentongan jauh terdengar dari utara — tidur di kamar.")
				GameManager.cutscene_requested.emit("day1_radio")
			elif GameManager.current_day == 2 and ch1_day2_waited_night and not ch1_day2_radio_done:
				ch1_day2_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -7.5, 0.04)
				AudioManager.play_voice_sequence([
					"res://assets/audio/voices/voice_darma_ht_day2.ogg",
					"res://assets/audio/voices/voice_bima_ht_day2_resp.ogg",
				], -1.0)
				_add_log("Laporan Hari 2 (Radio HT)", "Kantor pusat tidak bisa dihubungi! Justru suara terputus-putus Pak Darma masuk dari dalam hutan.")
				GameManager.cutscene_requested.emit("day2_radio_night")
			elif GameManager.current_day == 3 and ch1_day3_waited_d3_night and not ch1_day3_d3_radio_done:
				ch1_day3_d3_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -6.0, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ht_day3_static.ogg", -0.5)
				_add_log("Laporan Hari 3 (Radio HT)", "Frekuensi penuh statis & suara samar yang meniru panggilan petugas. Tidurlah di kamar menuju Hari 4.")
				GameManager.push_notification("Radio HT Hari 3", "Bima: \"Cuma kresek-kresek doang... tapi kok kayak ada yang ngikutin suaraku ya? Udah, mending istirahat dulu.\"", 7.5)
			elif GameManager.current_day == 4 and ch1_day4_rain_genset_checked and not ch1_day4_radio_done:
				ch1_day4_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -5.5, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ht_day4_static.ogg", -0.5)
				_add_log("Laporan Hari 4 (Hujan Deras)", "Sinyal tertutup badai hujan. Tidurlah di kamar tidur untuk memulihkan tenaga.")
				GameManager.push_notification("Radio HT Hari 4 (Badai)", "Bima: \"Halo, kantor pusat? Nggak masuk sama sekali, ketutup hujan. Ya udah, istirahat dulu malam ini.\"", 9.0)
			elif GameManager.current_day == 5 and ch1_day5_door_locked and not ch1_day5_radio_done:
				ch1_day5_radio_done = true
				AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
				AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -6.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ht_day5_static.ogg", -0.5)
				_add_log("Laporan Hari 5 (Teror Hujan)", "Tidak ada jawaban dari kantor pusat, hanya bisikan dingin lewat speaker HT. Cobalah beristirahat di kamar.")
				GameManager.push_notification("Radio HT Hari 5", "Bima: \"Nggak ada jawaban... malah ada suara bisikan di speaker. Ya Tuhan, radio ini kenapa sih?\"", 9.5)
			else:
				GameManager.push_notification("Radio HT", "Selesaikan tugas aktif & tunggu jam laporan malam sebelum menggunakan Radio HT.", 4.0)
				return false

		"sleep_bed":
			if ch1_day1_radio_done and not ch1_day1_slept:
				ch1_day1_slept = true
				AchievementManager.unlock("first_shift")
				GameManager.current_day = 2
				GameManager.hour_of_day = 7.30
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 2 — Embun Pagi", "Bangun di tengah embun pagi pekat. Hawa dingin masuk dari teras — periksa pintu depan!")
				GameManager.cutscene_requested.emit("sleep_to_day2")
			elif ch1_day2_radio_done and not ch1_day2_slept:
				ch1_day2_slept = true
				GameManager.current_day = 3
				GameManager.hour_of_day = 7.20
				GameManager.hunger = minf(GameManager.hunger, 42.0)
				GameManager.flashlight_battery = minf(GameManager.flashlight_battery, 28.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 3 — Suplai Habis", "Embun pagi sangat pekat, stok dapur habis & baterai senter menipis! Looting Berry, Madu & Getah Pinus di hutan sekitar pos.")
				GameManager.cutscene_requested.emit("sleep_to_day3")
			elif ch1_day3_d3_radio_done and not ch1_day3_slept:
				ch1_day3_slept = true
				GameManager.current_day = 4
				GameManager.hour_of_day = 7.15
				GameManager.heal_and_feed(30.0, 15.0, 100.0, 25.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 4 — Embun Pagi Pekat", "Hari ke-4 diselimuti embun pekat. Seduh kopi di dapur lalu bersihkan kayu tumbang & bersiap menghadapi malam hujan.")
				GameManager.cutscene_requested.emit("sleep_to_day4")
			elif ch1_day4_radio_done and not ch1_day4_slept:
				ch1_day4_slept = true
				GameManager.current_day = 5
				GameManager.hour_of_day = 7.40
				GameManager.heal_and_feed(30.0, 15.0, 100.0, 25.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 5 — Setelah Hujan", "Embun pagi menebal sisa hujan semalam. Periksa tiang antena radio di luar sisi kanan pos.")
				GameManager.cutscene_requested.emit("sleep_to_day5")
			elif ch1_day5_radio_done and not ch1_day5_slept:
				ch1_day5_slept = true
				ch1_genset_running = false # Hari 6 pagi genset padam karena disabotase!
				GameManager.current_day = 6
				GameManager.hour_of_day = 8.15
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 6 — Sabotase", "Terbangun dalam pos yang gelap — genset padam mendadak! Cek genset di belakang pos.")
				GameManager.cutscene_requested.emit("sleep_to_day6")
			elif ch1_torn_pages_found and not ch1_day6_slept:
				ch1_day6_slept = true
				GameManager.current_day = 7
				GameManager.hour_of_day = 8.00
				GameManager.heal_and_feed(35.0, 25.0, 100.0, 40.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 7 - Klimaks Pos Sektor IV", "Genap seminggu terkurung. Cek kondisi sekitar pos dan siapkan diri untuk panggilan darurat terakhir malam ini.")
				GameManager.cutscene_requested.emit("sleep_to_day7")
			else:
				GameManager.push_notification("Belum Waktunya Tidur", "Selesaikan laporan harian & tugas aktifmu hari ini dulu sebelum beristirahat.", 4.0)
				return false

		# === HARI 2: Patroli, Bersih Kayu Jalur Patroli, Antena & Suplai ===
		"patok_0", "patok_1", "patok_2":
			if not ch1_day2_coffee_done:
				GameManager.push_notification("Belum Waktunya Patroli", "Periksa pintu depan & sarapan kopi di dapur terlebih dahulu.", 4.0)
				return false
			var idx: int = int(action_id.split("_")[1])
			if ch1_patok_checked[idx]:
				return false
			ch1_patok_checked[idx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_scratch_wood.ogg", -5.0, 0.05)
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.10)
			if is_day2_fieldwork_done():
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.15, 16.2)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.04)
				_add_log("Patroli Hari 2", "Semua patok & kayu tumbang patroli beres, namun ditemukan cakaran dalam & sobekan seragam Polhut!")
				GameManager.cutscene_requested.emit("day2_patok")
			else:
				GameManager.push_notification(
					"Patok Batas #%d Diperiksa (%d/3)" % [idx + 1, get_patok_count()],
					"Ditemukan bekas cakaran dalam & lumut hitam. (Kayu jalur patroli: %d/4)" % get_patrol_log_count(),
					4.5
				)

		"clear_patrol_log_0", "clear_patrol_log_1", "clear_patrol_log_2", "clear_patrol_log_3", "clear_patrol_log_4":
			if not ch1_day2_coffee_done:
				GameManager.push_notification("Belum Waktunya Patroli", "Periksa pintu depan & sarapan kopi di dapur terlebih dahulu.", 4.0)
				return false
			var pidx: int = int(action_id.split("_")[3])
			if ch1_patrol_logs_cleared[pidx]:
				return false
			ch1_patrol_logs_cleared[pidx] = true
			AchievementManager.record_log_chopped()
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.08)
			if is_day2_fieldwork_done():
				GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.15, 16.2)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.04)
				_add_log("Patroli Hari 2", "Jalur patroli sudah bersih dan semua patok diperiksa. Sekarang cek tiang antena radio di samping pos!")
				GameManager.cutscene_requested.emit("day2_patok")
			else:
				GameManager.push_notification("Kayu Jalur Patroli Dibersihkan (%d/4)" % get_patrol_log_count(), "Jalur patroli terbuka! (Patok batas: %d/3)" % get_patok_count(), 3.5)

		"check_antenna":
			if GameManager.current_day == 5 and not ch1_day5_antenna_checked:
				ch1_day5_antenna_checked = true
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -5.0)
				_add_log("Hari 5 — Antena Radio", "Kabel antena sudah diperbaiki setelah badai hujan semalam. Mumpung bus pagi masih lewat, segera ke Halte KM 14 menuju Kantor Dinas menemui Pak Hendra!")
				GameManager.push_notification("Antena Radio Diperbaiki (Hari 5)", "Kabel antena beres. Mumpung bus pagi masih lewat, segera ke Halte KM 14 menuju Kantor Dinas!", 5.5)
				quest_updated.emit()
				GameManager.save_game()
				return true
			if not is_day2_fieldwork_done():
				GameManager.push_notification("Antena Radio", "Selesaikan patroli 3 Patok Batas & bersihkan 4 kayu tumbang jalur patroli dulu.", 4.0)
				return false
			if ch1_day2_antenna_checked:
				return false
			ch1_day2_antenna_checked = true
			GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 16.6)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -5.0)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
			_add_log("Hari 2 — Siluet Utara", "Saat cek antena radio, Bima melihat siluet tipis berseragam Polhut berdiri diam di arah utara lalu lenyap ke kabut! Sesaat kemudian, pesan kurir masuk tentang Kardus Paket Suplai di jalan aspal selatan.")
			GameManager.cutscene_requested.emit("day2_antenna")

		"pickup_road_supply":
			if ch1_supply_collected:
				return false
			if not ch1_day2_antenna_checked:
				GameManager.push_notification("Paket Belum Tiba", "Cek tiang Antena Radio di samping pos terlebih dahulu.", 4.5)
				return false
			ch1_supply_collected = true
			GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 16.9)
			add_consumable("herb", 2)
			add_consumable("bamboo_water", 2)
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.04)
			_add_log("Nota Kurir (Hari 2)", "Kurir kabur ketakutan melihat petugas tua berseragam Polhut berdiri diam di depan Gerbang Utara. Berjaga di pos hingga malam (21:00)!")
			GameManager.cutscene_requested.emit("day2_supply")

		# === HARI 3: Jalan Buntu, Bekal Darurat, Sobekan Kertas, Berjaga, Panggilan Terakhir ===
		"check_road_blocked":
			if not ch1_day3_genset_checked:
				GameManager.push_notification("Jalan Aspal", "Cek dulu kenapa genset pos mati mendadak pagi ini.", 4.0)
				return false
			if ch1_road_checked:
				GameManager.push_notification("Jalan Tertutup", "Pohon raksasa tumbang & kabut tebal menutup jalan keluar. Kumpulkan bekal darurat di dapur!", 4.5)
				return false
			ch1_road_checked = true
			GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 15.5)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -6.0, 0.04)
			_add_log("Hari 6 — Terjebak", "Jalan aspal keluar tertutup pohon raksasa tumbang dan kabut pekat. Sinyal HP nol bar!")
			GameManager.cutscene_requested.emit("day3_road_blocked")

		"pack_emergency_supplies":
			if not ch1_road_checked:
				GameManager.push_notification("Rak Dapur", "Cek akses jalan aspal keluar dulu sebelum mengambil bekal darurat.", 4.0)
				return false
			if ch1_day3_supplies_packed:
				return false
			ch1_day3_supplies_packed = true
			add_consumable("herb", 2)
			add_consumable("bamboo_water", 2)
			add_consumable("resin", 2)
			GameManager.heal_and_feed(20.0, 30.0, 40.0, 100.0)
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0)
			_add_log("Hari 6 — Bekal Darurat", "Air bambu, herbal, dan baterai senter cadangan dikemas. Periksa sobekan kertas di atas nakas kamar!")
			GameManager.cutscene_requested.emit("day3_supplies_packed")

		"read_torn_pages":
			if not ch1_day3_supplies_packed:
				GameManager.push_notification("Nakas Kamar", "Kumpulkan dulu bekal darurat di dapur sebelum memeriksa sobekan kertas di nakas.", 4.0)
				return false
			if ch1_torn_pages_found:
				return false
			ch1_torn_pages_found = true
			AchievementManager.check_archivist()
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_torn_pages.ogg")
			_add_log("Sobekan Log Pak Darma (Hari 6)", "Sesuai memo dari Kantor Dinas, di atas nakas kamar tidur Pos Sektor IV terselip sobekan halaman log: \"Darma tidak cuti! Jangan percaya laporan kantor. Segel Dukuh Sela melemah - jangan keluar jalur malam!\" Tidur sebelum Hari ke-7.")
			GameManager.push_notification(
				"Sobekan Kertas — Catatan Pak Darma",
				"\"DARMA TIDAK CUTI! JANGAN PERCAYA LAPORAN KANTOR. SEGEL DUKUH SELA MELEMAH.\" Istirahat di ranjang kamar tidur sebelum menghadapi Hari ke-7.",
				7.0
			)
			GameManager.cutscene_requested.emit("day3_torn_pages")

		# === HARI 4-7: Transit Bus, Desa Kalirejo, Kantor Dinas & Halte ===
		"ch1_bus_to_desa":
			if GameManager.current_day != 4 or get_day4_extra_log_count() < 2 or ch1_day4_desa_visited:
				return false
			GameManager.cutscene_requested.emit("ch1_bus_to_desa")
		"npc_talk_slamet":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_warung_slamet.ogg", -1.0)
			GameManager.push_notification("Pak Slamet - Penjaga Warung", "\"Wis dua mingguan ini orang Dukuh Sela nggak ada yang turun belanja ke warung, Mas. Tumben banget lho.\"", 6.8)
			return true
		"npc_talk_karno":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_karno.ogg", -1.0)
			GameManager.push_notification("Bu Ratna - Warga Kalirejo", "\"Sejak truk-truk kayu liar sering lewat ke utara, kabut dari hutan kok jadi sering banget turun sampai jalan aspal ya, Mas.\"", 8.2)
			return true
		"npc_talk_teguh":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_teguh.ogg", -1.0)
			GameManager.push_notification("Mbak Rini - Warga Kalirejo", "\"Kata sopir bus sih, tiap sore dekat tikungan hutan selalu ada orang berdiri diam aja di pinggir jalan, Mas.\"", 9.4)
			return true
		"npc_talk_wiro":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_wiro.ogg", -1.0)
			GameManager.push_notification("Mbah Wiro - Sesepuh Kalirejo", "\"Dari tahun 66, patok Wono Peteng itu nggak boleh digeser, Le. Kalau dilanggar, kabutnya pasti nagih.\"", 14.8)
			return true
		"npc_talk_udin":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_sopir_udin.ogg", -1.0)
			GameManager.push_notification("Mbak Tari - Penumpang Bus Desa", "\"Bus terakhir lewat sebelum maghrib, Mas. Katanya dulu mesin bus pernah mati mendadak pas lewat depan hutan.\"", 7.6)
			return true
		"npc_talk_dimas":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_resepsionis_dimas.ogg", -1.0)
			GameManager.push_notification("Mbak Nita - Resepsionis Dinas", "\"Selamat siang, Mas Bima. Pak Hendra sudah menunggu di ruang kantor sebelah utara. Silakan langsung masuk.\"", 6.4)
			return true
		"npc_talk_agus":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_staf_agus.ogg", -1.0)
			GameManager.push_notification("Pak Agus - Staf Radio Polhut", "\"Sst, Mas Bima... semalam frekuensi Sektor Empat sempat nangkap suara mirip Pak Darma dari arah Dukuh Sela. Hati-hati ya.\"", 11.4)
			return true
		"day4_talk_sari_jaka":
			if GameManager.current_day == 5 and ch1_day5_darma_desk_checked and not ch1_day5_warned_sari_jaka:
				ch1_day5_warned_sari_jaka = true
				AchievementManager.unlock("good_neighbor")
				_add_log("Hari 5 — Peringatan ke Jaka & Sari", "Bima menceritakan Foto 1996 dan kebohongan Pak Hendra. Sari & Jaka berjanji meninggalkan catatan di Halte Sektor IV jika mereka bergerak ke utara sebelum jalan ditutup.")
				GameManager.push_notification("Jaka & Sari Diperingatkan", "Mereka akan meninggalkan catatan di Halte bila segera menuju Dukuh Sela.", 4.8)
				quest_updated.emit()
				return true
			if ch1_day4_desa_visited:
				return false
			ch1_day4_desa_visited = true
			ch1_busi_collected = true
			add_consumable("herb", 1)
			inventory_updated.emit()
			_add_log("Hari 4 — Warung Desa Kalirejo", "Bertemu Jaka & Sari di Desa Kalirejo. Busi genset cadangan masuk ke Inventory HP, nomor HP Sari & Jaka tersimpan. Sari mencari Pak Darma yang mendadak hilang sebelum wawancara soal Dukuh Sela.")
			GameManager.push_notification("Item Kunci Didapat", "Busi Genset Cadangan disimpan ke Inventory (Equipment HP).", 4.2)
			GameManager.cutscene_requested.emit("ch1_day4_desa_meet")
		"inspect_notice_board":
			ch1_notice_board_inspected = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -10.0, 0.08)
			notice_board_opened.emit()
			quest_updated.emit()
			return true
		"harvest_mushroom", "forage_mushroom":
			add_consumable("mushroom", 1)
			AchievementManager.record_mushroom(1)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.12)
			GameManager.push_notification("Jamur Hutan (+1)", "Jamur hutan masuk ke tas.", 2.2)
			return true
		"day4_shop_warung":
			warung_shop_requested.emit()
			return true
		"ch1_bus_to_office":
			if GameManager.current_day != 5 or not ch1_day5_antenna_checked or ch1_day5_office_visited:
				return false
			GameManager.cutscene_requested.emit("ch1_bus_to_office")
		"day5_talk_hendra_office":
			if ch1_day5_office_visited:
				return false
			ch1_day5_office_visited = true
			_add_log("Hari 5 — Kantor Dinas Kehutanan", "Pak Hendra bersikeras Pak Darma hanya cuti berobat dan melarang Bima ikut campur urusan Sari maupun Dukuh Sela. Ia keluar sebentar mengambil surat tugas.")
			GameManager.cutscene_requested.emit("ch1_day5_hendra_office")
		"day5_check_darma_desk":
			if not ch1_day5_office_visited or ch1_day5_darma_desk_checked:
				return false
			ch1_day5_darma_desk_checked = true
			AchievementManager.check_archivist()
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.14)
			_add_log("Hari 5 - Meja Pak Darma", "Brankas berkas 1966 masih terkunci rapat di dalam ruang arsip. Di meja kerja lama Pak Darma ditemukan foto tahun 1996 serta memo: 'Hendra berbohong, aku tidak cuti. Cek atas nakas kamar tidur Pos Sektor IV!'")
			GameManager.cutscene_requested.emit("ch1_day5_darma_desk")
		"ch1_bus_return_post":
			if GameManager.current_day == 4 and ch1_day4_desa_visited and not ch1_day4_returned_post:
				ch1_day4_returned_post = true
				GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.75, 14.0, 17.5)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				GameManager.cutscene_requested.emit("ch1_bus_return_post")
			elif GameManager.current_day == 5 and ch1_day5_darma_desk_checked and not ch1_day5_returned_post:
				ch1_day5_returned_post = true
				GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.75, 14.0, 17.5)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				GameManager.cutscene_requested.emit("ch1_bus_return_post")
			else:
				return false
		"day6_check_halte_note":
			if GameManager.current_day != 6 or not ch1_road_checked or ch1_day6_halte_note_found:
				return false
			ch1_day6_halte_note_found = true
			AchievementManager.check_archivist()
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.12)
			_add_log("Hari 6 — Catatan Jaka di Halte", "Bus berhenti beroperasi total. Di bangku halte ditemukan tas kain & catatan Jaka: ia dan Sari nekat masuk lewat jalan setapak utara mencari Pak Darma sebelum jalan tertutup.")
			GameManager.cutscene_requested.emit("ch1_day6_halte_note")
		"day7_check_halte_fog":
			if GameManager.current_day != 7 or ch1_day7_halte_checked:
				return false
			ch1_day7_halte_checked = true
			_add_log("Hari 7 — Halte Mati", "Halte Sektor IV diselimuti kabut tebal tanpa satu pun kendaraan melintas. Tidak ada jalan pulang ke selatan.")
			GameManager.cutscene_requested.emit("ch1_day7_halte_fog")
		"day7_check_north_gate":
			if GameManager.current_day != 7 or not ch1_day7_halte_checked or ch1_day7_gate_checked:
				return false
			ch1_day7_gate_checked = true
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.14)
			_add_log("Hari 7 — Gerbang Utara", "Gembok Gerbang Hutan Larangan masih terkunci di siang hari, namun penuh bekas cakaran baru dan suara bisikan dari balik kabut.")
			GameManager.cutscene_requested.emit("ch1_day7_gate_check")

		"enter_chapter_2":
			if GameManager.ch2_returned_to_post:
				GameManager.push_notification("Tugas di Pos", "Kamu sudah membawa bukti dari Hutan Larangan. Tentukan keputusan akhir di Radio HT pos!", 5.0)
				return false
			if not is_ch1_gate_unlocked():
				GameManager.push_notification(
					"Gerbang Hutan Larangan Terkunci",
					"Selesaikan alur tugas di pos terlebih dahulu: " + get_active_objective(),
					5.0
				)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg")
			_add_log("Hutan Larangan", "Memasuki Hutan Larangan untuk mencari petunjuk & Pemancar Darurat Pak Darma.")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
			quest_updated.emit()
			return true

		# === CHAPTER 2 — MURNI PETUNJUK ===
		"ch2_clue_pembalak":
			if ch2_clue_pembalak:
				return false
			ch2_clue_pembalak = true
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.04)
			_add_log("Catatan Kamp Pembalak", "Para pembalak menebang pohon batas keramat, lalu diteror tiap kali langit tiba-tiba gelap pekat & kabut turun.")
			GameManager.cutscene_requested.emit("clue_pembalak")

		"ch2_clue_jurang":
			if ch2_clue_jurang:
				return false
			ch2_clue_jurang = true
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_ch2_tape.ogg")
			_add_log("Lencana & Peringatan Pak Darma", "Peringatan Pak Darma: Matikan senter & diam saat langit mendadak gelap; mengendap-endaplah di dalam gua!")
			GameManager.cutscene_requested.emit("clue_jurang")

		"ch2_clue_rawa":
			if ch2_clue_rawa:
				return false
			ch2_clue_rawa = true
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_ch2_rawa_tape.ogg")
			_add_log("Tas Lapangan & Repeater Pak Darma", "Rekaman terakhir menyebut Pak Darma berlari ke Gua Labirin Petilasan membawa Buku Log Terakhir.")
			GameManager.cutscene_requested.emit("clue_rawa")

		"ch2_final_log":
			if ch2_final_log_found:
				return false
			ch2_final_log_found = true
			AchievementManager.check_archivist()
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -6.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2_final_log.ogg")
			_add_log("Buku Log Terakhir & Peta Dukuh Sela", "Di balik sampul Buku Log Terakhir terselip Peta Jalur Rahasia menuju Desa Kosong Dukuh Sela lewat Jembatan Jurang Kabut! (Tersimpan di HP -> Arsip Foto)")
			GameManager.horror_pulse.emit(0.7)
			GameManager.cutscene_requested.emit("clue_final_log")

		"ch2_exit_gate":
			if ch2_final_log_found:
				ch2_escaped = true
				_add_log("Menuju Jalur Jurang Kabut", "Berbekal Peta Rahasia dari Gua Labirin, Bima menembus jalur hutan berliku menuju Jembatan Jurang Kabut dan Dukuh Sela.")
				quest_updated.emit()
				GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2B)
				return true
			if GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST:
				var is_cave_biome: bool = (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0)
				if is_cave_biome:
					GameManager.push_notification("Gua Labirin Petilasan", "Buku Log Terakhir Pak Darma ada di dalam Gua Labirin di bioma ini. Temukan dulu sebelum keluar!", 5.0)
					return false
				AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.05)
				GameManager.return_to_forest_crossroads()
				return true
			return false

		"ch2b_hendra_ht":
			if ch2b_hendra_ht_done:
				return false
			ch2b_hendra_ht_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -3.0, 0.02)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -7.0, 0.05)
			_add_log("Radio HT Terputus di Jurang Kabut", "Pak Hendra sempat memanggil lewat HT melarang Bima ke Dukuh Sela, tapi sinyal langsung terputus statis di balik kabut jurang.")
			GameManager.push_notification("Radio HT — Pak Hendra (Statis)", "\"Bima! Jangan ke Dukuh Sela, pulang seka— KRRRKK—\" [Sinyal terputus kabut jurang]", 7.0)
			quest_updated.emit()
			return true

		"ch2b_enter_dukuh_sela":
			_add_log("Tiba di Gapura Dukuh Sela", "Setelah menyeberangi Jembatan Gantung Jurang Kabut, Bima akhirnya mencapai gerbang Desa Kosong Dukuh Sela.")
			quest_updated.emit()
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_3)
			return true

		# === CHAPTER 3: Desa Kosong Dukuh Sela (5 Babak Investigasi) ===
		"ch3_kentongan":
			ch3_kentongan_rung = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -4.0, 0.04)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -8.0, 0.06)
			GameManager.horror_pulse.emit(0.35)
			GameManager.push_notification("Kentongan Gardu Ronda", "Suara kentongan tua menggema di desa kosong... sesuatu berbisik dari balik kabut.", 4.5)

		"ch3_clue_daftar":
			if ch3_clue_daftar:
				return false
			ch3_clue_daftar = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Balai Desa Tua", "Buku daftar warga berhenti di tanggal 14: 18 nama dicoret dengan tinta merah — 'tidak mengungsi, diambil'.")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Suara dari Barat!", "Terdengar tangisan & bisikan samar dari arah Langgar Tua di barat desa! Seseorang bersembunyi di sana...", 7.0)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "Buku daftar warga: 18 nama dicoret tinta merah. Cari petunjuk lainnya!", 5.0)

		"ch3_clue_pesan":
			if ch3_clue_pesan:
				return false
			ch3_clue_pesan = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.0, 0.04)
			_add_log("Rumah Selatan-Barat", "Pesan terakhir warga: 'Kalau pintu diketuk 3 kali setelah kentongan, lari ke Langgar — jangan ke Gerbang Utara!'")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Suara dari Barat!", "Terdengar tangisan & bisikan samar dari arah Langgar Tua di barat desa! Seseorang bersembunyi di sana...", 7.0)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "Pesan terakhir ditemukan! Warga sempat bersembunyi di Langgar Tua.", 5.0)

		"ch3_clue_sesajen":
			if ch3_clue_sesajen:
				return false
			ch3_clue_sesajen = true
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_scratch_wood.ogg", -6.0, 0.05)
			_add_log("Sumur Tua Berlumut", "Jejak sesajen tua masih berbau kemenyan dingin — di sampingnya tergores angka '15 TAHUN'.")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Suara dari Barat!", "Terdengar tangisan & bisikan samar dari arah Langgar Tua di barat desa! Seseorang bersembunyi di sana...", 7.0)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "Jejak sesajen '15 TAHUN' ditemukan di tepi sumur!", 5.0)

		"ch3_talk_sari":
			if not is_ch3_clues_done() or ch3_talked_sari:
				return false
			ch3_talked_sari = true
			_add_log("Sari (Langgar Tua)", "Warga tidak semuanya pergi — Wono Peteng meminta penjaga pengganti tiap 15 tahun. Pak Darma sengaja memancingmu ke sini! Cari Jaka di dekat Gudang Kayu Timur.")
			GameManager.cutscene_requested.emit("ch3_sari_found")

		"ch3_talk_jaka":
			if not ch3_talked_sari or ch3_talked_jaka:
				return false
			ch3_talked_jaka = true
			AudioManager.play_voice("res://assets/audio/voices/voice_jaka_ch3.ogg")
			_add_log("Jaka (Gudang Timur)", "Laporan cuti Pak Darma palsu — tim penyegel Pak Hendra menuju Dukuh Sela untuk menutup semua saksi! Pak Darma menunggumu di Gerbang Segel Utara.")
			GameManager.cutscene_requested.emit("ch3_jaka_found")

		"ch3_confront_darma":
			if not ch3_talked_jaka or ch3_confronted_darma:
				return false
			ch3_confronted_darma = true
			ch3_hendra_arrived = true
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -5.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_ch3_confront.ogg")
			GameManager.horror_pulse.emit(0.65)
			_add_log("Pak Darma (Gerbang Segel)", "Maafkan aku, Bima... aku cuma ingin pulang setelah 15 tahun menjaga segel. Pak Hendra sudah tiba di Gerbang Selatan!")
			GameManager.cutscene_requested.emit("ch3_darma_confront")

		"ch2_post_report_hendra":
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
			AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -7.0, 0.04)
			AudioManager.play_voice(
				"res://assets/audio/voices/voice_hendra_post_ch2_suspicious.ogg",
				-1.5,
				"res://assets/audio/voices/voice_hendra_ch3.ogg"
			)
			_add_log("Radio HT — Pak Hendra", "\"Jangan dekati Dukuh Sela, Bima! Serahkan buku log itu dan tunggu... *krrzzzt*\" Sinyal mendadak diputus. Bima tetap memutuskan berangkat ke Dukuh Sela.")
			GameManager.cutscene_requested.emit("ch2_post_radio_report")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch3_confront_hendra":
			if not ch3_confronted_darma or not GameManager.ch3_choice.is_empty():
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			GameManager.horror_pulse.emit(0.90)
			_add_log("Gerbang Segel Retak", "Konflik Pak Darma dan Pak Hendra memecahkan Gerbang Segel Utara! Kabut hitam meledak, Pak Darma terdesak mundur dari gerbang, dan Gerbang Selatan ambruk.")
			GameManager.cutscene_requested.emit("ch3_cliffhanger")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch3_choose_save_villagers":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_3:
				return false
			GameManager.ch3_choice = "save_villagers"
			var cliff_v_save: String = AudioManager.resolve_audio_path(
				"res://assets/audio/voices/voice_ch3_cliffhanger.ogg",
				"res://assets/audio/voices/voice_darma_ch3_confront.ogg"
			)
			if not cliff_v_save.is_empty():
				AudioManager.play_voice(cliff_v_save)
			_add_log("Pilihan Akhir Dukuh Sela", "Bima memilih membantu Sari & Jaka kabur lewat jalur belakang menuju Chapter 4!")
			quest_updated.emit()
			GameManager.save_game()
			GameManager.cutscene_requested.emit("ch3_cliffhanger_outro")
			return true

		"ch3_choose_chase_hendra":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_3:
				return false
			GameManager.ch3_choice = "chase_hendra"
			var cliff_v_chase: String = AudioManager.resolve_audio_path(
				"res://assets/audio/voices/voice_ch3_cliffhanger.ogg",
				"res://assets/audio/voices/voice_darma_ch3_confront.ogg"
			)
			if not cliff_v_chase.is_empty():
				AudioManager.play_voice(cliff_v_chase)
			_add_log("Pilihan Akhir Dukuh Sela", "Bima memilih mengejar Pak Hendra untuk merebut berkas arsip menuju Chapter 4!")
			quest_updated.emit()
			GameManager.save_game()
			GameManager.cutscene_requested.emit("ch3_cliffhanger_outro")
			return true

		# === CHAPTER 4: Stasiun Loko Tua & Jalur Kayu (5 Babak) ===
		"ch4_talk_sari":
			if ch4_talked_sari:
				return false
			ch4_talked_sari = true
			if is_ch4_briefing_done():
				GameManager.ch4_ally_saved = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_talk_sari.ogg", -1.0)
			_add_log("Sari (Stasiun Loko)", "Sari berjaga di dinding kayu sambil merawat luka Jaka dan mengawasi kabut selatan agar Bima bisa aman mencari petunjuk.")
			GameManager.cutscene_requested.emit("ch4_talk_sari")

		"ch4_talk_jaka":
			if ch4_talked_jaka:
				return false
			ch4_talked_jaka = true
			if is_ch4_briefing_done():
				GameManager.ch4_ally_saved = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_talk_jaka.ogg", -1.0)
			_add_log("Jaka (Stasiun Loko)", "Engkel Jaka terkilir saat pelarian. Ia menjelaskan cara kerja tuas wesel di Pos Jaga Rel barat untuk meluruskan jalur lori kayu ke gerbang terowongan.")
			GameManager.cutscene_requested.emit("ch4_talk_jaka")

		"ch4_talk_darma":
			if ch4_talked_darma:
				return false
			ch4_talked_darma = true
			if is_ch4_briefing_done():
				GameManager.ch4_ally_saved = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_talk_darma.ogg", -1.0)
			_add_log("Pak Darma (Stasiun Loko)", "Pak Darma melihat mobil dinas Pak Hendra terperosok di sisi barat rel — mungkin ada peta & rekaman penting di sana. Ia mengingatkan Bima menghindari suara keras.")
			GameManager.cutscene_requested.emit("ch4_talk_darma")

		"ch4_tunnel_talk_sari":
			if ch4_lorry_stage < 3 or ch4_tunnel_talked_sari:
				return false
			ch4_tunnel_talked_sari = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_tunnel_sari.ogg", -1.0)
			_add_log("Sari (Terowongan Utara)", "\"Gerbangnya akhirnya jebol! Ayo jangan berlama-lama di sini, kita harus segera mencapai Pos Induk Kehutanan!\"")
			GameManager.cutscene_requested.emit("ch4_tunnel_talk_sari")

		"ch4_tunnel_talk_jaka":
			if ch4_lorry_stage < 3 or ch4_tunnel_talked_jaka:
				return false
			ch4_tunnel_talked_jaka = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_tunnel_jaka.ogg", -1.0)
			_add_log("Jaka (Terowongan Utara)", "\"Kerja bagus, Bima! Terowongan itu tembus langsung ke belakang Pos Induk Kehutanan. Pak Hendra harus jawab semua ini!\"")
			GameManager.cutscene_requested.emit("ch4_tunnel_talk_jaka")

		"ch4_tunnel_talk_darma":
			if ch4_lorry_stage < 3 or ch4_tunnel_talked_darma:
				return false
			ch4_tunnel_talked_darma = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch4_tunnel_darma.ogg", -1.0)
			_add_log("Pak Darma (Terowongan Utara)", "\"Berkas asli 1966 ada di Pos Induk di balik terowongan ini. Masuklah dulu, Bima — aku tahan kabut di belakang, sementara Sari dan Jaka cari jalur bukit timur bila kondisi memburuk!\"")
			GameManager.cutscene_requested.emit("ch4_tunnel_talk_darma")

		"ch4_car_archive":
			if ch4_car_inspected:
				return false
			ch4_car_inspected = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice(
				"res://assets/audio/voices/voice_ch4_tape_1996.ogg",
				-1.5,
				"res://assets/audio/voices/voice_darma_ch2_tape.ogg"
			)
			_add_log("Mobil Dinas — Kaset 1996", "Ditemukan Peta 3 Patok Induk Segel & rekaman 1996: penutupan jalur lori dilakukan agar tidak ada saksi keluar dari hutan! Saatnya tarik tuas wesel di Pos Jaga Rel.")
			GameManager.cutscene_requested.emit("ch4_car_archive")

		"ch4_lever_switch":
			if not is_ch4_briefing_done() or not ch4_car_inspected or ch4_lever_pulled:
				return false
			ch4_lever_pulled = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -3.0, 0.04, "res://assets/audio/sfx/door_lock.ogg")
			GameManager.emit_noise(Vector3(-11.5, 0.0, -26.0), 34.0, "lever")
			_add_log("Pos Jaga Rel", "Tuas wesel ditarik dengan dentang keras! Jalur rel kini lurus mengarah ke gerbang besi terowongan utara.")
			GameManager.cutscene_requested.emit("ch4_lever_switch")

		"ch4_lorry_push":
			if not ch4_lever_pulled or ch4_lorry_stage >= 3:
				return false
			ch4_lorry_stage += 1
			var l_pos_z: Array[float] = [-18.0, -34.0, -50.0, -65.0]
			var push_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, l_pos_z[ch4_lorry_stage], false), l_pos_z[ch4_lorry_stage])
			AudioManager.play_sfx_3d(
				"res://assets/audio/sfx/ch4_lorry_creak.ogg",
				push_pos, -2.0, 48.0,
				"res://assets/audio/sfx/amb_old_wood_creak.ogg"
			)
			GameManager.emit_noise(push_pos, 72.0, "lorry")
			GameManager.horror_pulse.emit(0.55 if ch4_lorry_stage < 3 else 0.85)
			if ch4_lorry_stage >= 3:
				AudioManager.play_sfx_3d(
					"res://assets/audio/sfx/wood_chop.ogg",
					Vector3(0.0, push_pos.y + 1.5, -67.0), -1.0, 52.0
				)
				_add_log("Gerbang Terowongan Jebol", "Hantaman ketiga lori kayu menjebol gerbang besi tua! Segera masuk ke terowongan utara menuju Pos Induk Kehutanan.")
				GameManager.cutscene_requested.emit("ch4_tunnel_breach")
			else:
				GameManager.push_notification(
					"Lori Kayu Bergeser (%d/3)" % ch4_lorry_stage,
					"Suara derit roda memancing Pemburu Kabut! Jongkok (Sneak) & diam jika ia mendekat, lalu dorong lagi.",
					5.5
				)

		"ch4_exit_tunnel":
			if ch4_lorry_stage < 3:
				GameManager.push_notification("Gerbang Terowongan Tertutup", "Dobrak gerbang besi terlebih dahulu dengan mendorong lori kayu (3 tahap)!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.03)
			_add_log("Terowongan Utara", "Bima menerobos terowongan gelap menuju Pos Induk (Chapter 5). Sari & Jaka terpaksa memutar lewat punggung bukit timur karena engkel Jaka terkilir, sementara Pak Darma berbalik menahan Sang Penunggu di gerbang rel.")
			AchievementManager.on_ch4_completed()
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_5)
			quest_updated.emit()
			return true

		# === CHAPTER 5: Pos Induk Kehutanan & Gudang Arsip Lama (5 Babak) ===
		"ch5_talk_hendra":
			if not ch5_hendra_confessed:
				ch5_hendra_confessed = true
				AudioManager.play_voice(
					"res://assets/audio/voices/voice_ch5_hendra_confess.ogg",
					-1.5,
					"res://assets/audio/voices/voice_hendra_ch3.ogg"
				)
				_add_log("Pengakuan Pak Hendra", "Usai lolos dari Dukuh Sela lewat jalan bukit selatan, Pak Hendra lebih dulu sampai ke Pos Induk. Sejak kunjungan Bima di Hari 5, ia mengunci ulang Ruang Arsip dan menyembunyikan Berkas Asli Perjanjian 1966 di sana — kini ia meminta Bima membukanya.")
				GameManager.cutscene_requested.emit("ch5_hendra_confess")
			elif GameManager.ch5_archive_1966_found and not ch5_pendopo_key_received:
				AudioManager.play_voice(
					"res://assets/audio/voices/voice_ch5_hendra_decision.ogg",
					-1.5,
					"res://assets/audio/voices/voice_hendra_ch3.ogg"
				)
				GameManager.cutscene_requested.emit("ch5_hendra_key_handoff")
				quest_updated.emit()
				return true
			else:
				return false

		"ch5_archive_key":
			if not ch5_hendra_confessed or ch5_archive_key_found:
				return false
			ch5_archive_key_found = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.05)
			_add_log("Ruang Rapat Lama", "Kunci Ruang Arsip ditemukan di bawah berkas rapat tua. Sekarang buka Ruang Arsip di sayap barat utara.")
			GameManager.push_notification("Kunci Ruang Arsip Diambil", "Pintu Ruang Arsip di koridor utara-barat kini bisa dibuka!", 5.0)

		"ch5_archive_1966":
			if not ch5_archive_key_found or GameManager.ch5_archive_1966_found:
				return false
			GameManager.ch5_archive_1966_found = true
			AchievementManager.check_archivist()
			ch5_blackout_active = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_sfx("res://assets/audio/sfx/ch5_power_down.ogg", -2.5, 0.02, "res://assets/audio/sfx/genset_misfire.ogg")
			AudioManager.play_sfx_3d(
				"res://assets/audio/sfx/ghost_knock_door.ogg",
				Vector3(-12.0, 1.5, -6.0), -2.5, 36.0
			)
			AudioManager.play_sfx_3d(
				"res://assets/audio/sfx/jumpscare_guardian_ch2.ogg",
				Vector3(0.0, 1.8, -28.0), -3.5, 48.0
			)
			GameManager.horror_pulse.emit(0.90)
			_add_log("Berkas Perjanjian 1966", "BLACKOUT! Dokumen 1966 membongkar rahasia 3 Paku Bumi & Sang Penunggu. Seluruh lampu gedung padam — kembali ke Ruang Radio!")
			GameManager.cutscene_requested.emit("ch5_blackout_event")

		"ch5_choose_redeem_hendra":
			if not GameManager.ch5_archive_1966_found or ch5_pendopo_key_received:
				return false
			GameManager.ch5_hendra_fate = "redeemed"
			AchievementManager.unlock("redemption")
			ch5_pendopo_key_received = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.5, 0.02)
			_add_log("Kunci Pendopo Petilasan", "Bima membawa Pak Hendra untuk menebus kesalahannya. Gerbang Utara halaman parkir siap dibuka menuju Rawa Paku Bumi!")
			GameManager.push_notification("Pak Hendra Ikut", "Kunci Pendopo diterima! Segera menuju Gerbang Parkir Utara (Chapter 6).", 5.5)

		"ch5_choose_abandon_hendra":
			if not GameManager.ch5_archive_1966_found or ch5_pendopo_key_received:
				return false
			GameManager.ch5_hendra_fate = "abandoned"
			AchievementManager.unlock("cold_blood")
			ch5_pendopo_key_received = true
			AudioManager.play_sfx_3d(
				"res://assets/audio/sfx/ghost_footstep_rush.ogg",
				Vector3(-8.2, 1.5, 6.2), -2.0, 32.0
			)
			_add_log("Kunci Pendopo Petilasan", "Bima meninggalkan Pak Hendra di Ruang Radio untuk memancing entitas. Segera kabur lewat Gerbang Parkir Utara!")
			GameManager.push_notification("Pak Hendra Ditinggalkan", "Kunci Pendopo di tanganmu! Lari ke Gerbang Parkir Utara sebelum entitas berbalik!", 5.5)

		"ch5_pickup_battery":
			if ch5_battery_taken:
				return false
			ch5_battery_taken = true
			add_consumable("resin", 2)
			GameManager.heal_and_feed(0.0, 0.0, 10.0, 100.0)
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.push_notification("Baterai Senter Cadangan", "Baterai senter penuh 100% + 2 cadangan energi.", 3.5)

		"ch5_pickup_medkit":
			if ch5_medkit_taken:
				return false
			ch5_medkit_taken = true
			add_consumable("herb", 2)
			GameManager.heal_and_feed(50.0, 15.0, 35.0, 0.0)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.0, 0.04)
			GameManager.push_notification("Kotak P3K Diambil", "Nyawa +50, Stamina +35%, +2 herbal cadangan.", 3.5)

		"ch5_exit_north_gate":
			if not ch5_pendopo_key_received:
				GameManager.push_notification("Gerbang Terkunci", "Kembali ke Ruang Radio dan dapatkan Kunci Pendopo Petilasan dari Pak Hendra!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.03)
			_add_log("Rawa Paku Bumi", "Menembus halaman parkir berkabut menuju Lingkar Tiga Patok / Rawa Paku Bumi (Chapter 6).")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_6)
			quest_updated.emit()
			return true

		# === CHAPTER 6: Rawa Paku Bumi & Tiga Petilasan ===
		"ch6_patok_1", "ch6_patok_2", "ch6_patok_3":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			var p_idx6: int = int(action_id.substr(action_id.length() - 1)) - 1
			if p_idx6 < 0 or p_idx6 > 2 or not ch6_patok_states[p_idx6].is_empty():
				return false
			ch6_pending_patok_idx = p_idx6
			var echo_pos6: Array[Vector3] = [Vector3(-42.0, 2.0, 10.0), Vector3(0.0, 2.0, -8.0), Vector3(42.0, 2.0, 10.0)]
			AudioManager.play_sfx_3d(
				"res://assets/audio/voices/voice_ch6_darma_echo.ogg",
				echo_pos6[p_idx6], -1.5, 36.0,
				"res://assets/audio/voices/voice_darma_ch3_confront.ogg"
			)
			GameManager.final_decision_requested.emit()
			return true

		"ch6_choose_break_patok", "ch6_choose_reinforce_patok":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			var idx6: int = ch6_pending_patok_idx
			if idx6 < 0 or idx6 > 2 or not ch6_patok_states[idx6].is_empty():
				return false
			ch6_pending_patok_idx = -1
			var p_label6: Array[String] = ["Petilasan Barat (Beringin Tua)", "Petilasan Tengah (Sumur Darah)", "Petilasan Timur (Batu Altar)"]
			if action_id == "ch6_choose_break_patok":
				ch6_patok_states[idx6] = "broken"
				GameManager.ch6_patok_broken += 1
				if GameManager.ch6_patok_broken >= 3:
					AchievementManager.unlock("iconoclast")
				AudioManager.play_sfx("res://assets/audio/sfx/ch6_patok_break.ogg", -2.5, 0.04, "res://assets/audio/sfx/wood_chop.ogg")
				GameManager.trigger_haptic(80, 0.90)
				GameManager.horror_pulse.emit(0.68)
				_add_log(p_label6[idx6], "Bima mematahkan Patok Paku Bumi dengan kapak! Kabut meraung — sosok di rawa bergerak makin agresif.")
				GameManager.push_notification("Patok Dipatahkan (%d/3)" % get_ch6_patok_done_count(), "Segel melemah! Hati-hati, entitas rawa makin cepat memburu!", 4.5)
			else:
				ch6_patok_states[idx6] = "reinforced"
				GameManager.ch6_patok_reinforced += 1
				AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -5.0, 0.02)
				GameManager.horror_tension = maxf(0.0, GameManager.horror_tension - 0.25)
				_add_log(p_label6[idx6], "Bima memperkuat ikatan Patok Paku Bumi dengan sesajen. Kabut mereda sesaat.")
				GameManager.push_notification("Patok Diperkuat (%d/3)" % get_ch6_patok_done_count(), "Ikatan lama diperkuat — kabut di sekitar rawa sedikit mereda.", 4.5)
			if is_ch6_patoks_done():
				ch6_pursuit_started = true
				GameManager.horror_pulse.emit(0.85)
				_add_log("Gerbang Pendopo Terbuka!", "Ketiga patok telah ditentukan! Pak Darma yang dirasuki kabut muncul mengejar — lari ke Gerbang Utara menuju Jantung Wono Peteng!")
				GameManager.push_notification("PAK DARMA MENGEJAR!", "Gerbang Pendopo Utara terbuka! Lari ke utara menuju Jantung Wono Peteng sekarang!", 6.0)
				GameManager.cutscene_requested.emit("ch6_pursuit_awakening")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch6_exit_pendopo":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			if not is_ch6_patoks_done():
				GameManager.push_notification("Gerbang Pendopo Tersegel", "Selesaikan %d Patok Petilasan lagi sebelum masuk ke Jantung Wono Peteng!" % (3 - get_ch6_patok_done_count()), 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			_add_log("Jantung Wono Peteng", "Bima berhasil lolos dari kejaran Pak Darma dan menembus Gerbang Pendopo Inti (Chapter 7).")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_7)
			quest_updated.emit()
			return true

		# === CHAPTER 7: Jantung Wono Peteng (Klimaks Final & 4 Ending) ===
		"ch7_lantern_1", "ch7_lantern_2", "ch7_lantern_3":
			var l_idx: int = int(action_id.substr(action_id.length() - 1)) - 1
			if l_idx < 0 or l_idx > 2 or ch7_lanterns_lit[l_idx]:
				return false
			ch7_lanterns_lit[l_idx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -6.0, 0.04)
			GameManager.horror_pulse.emit(0.45)
			if is_ch7_lanterns_done():
				_add_log("Lentera Penanda Arah", "Ketiga lentera menyala selaras! Rune Altar Segel berpendar — naik ke Pendopo dan tentukan akhir Wono Peteng.")
				GameManager.push_notification("Altar Segel Terbuka!", "Ketiga Lentera Penanda Arah menyala. Tebas / aktifkan Altar Segel di Pendopo untuk Keputusan Final!", 6.0)
				GameManager.cutscene_requested.emit("ch7_altar_awakening")
			else:
				GameManager.push_notification("Lentera Menyala (%d/3)" % get_ch7_lantern_count(), "Cahaya lentera memancing Sang Penunggu dan bayangan-bayangan kabutnya! Sorot senter atau sembunyi di balik akar.", 4.5)

		"ch7_attack_boss":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or ch7_boss_defeated:
				return false
			ch7_boss_attacked.emit()
			return true

		"ch7_attack_stalker_0", "ch7_attack_stalker_1":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or ch7_boss_defeated:
				return false
			var s_idx7: int = 0 if action_id.ends_with("_0") else 1
			ch7_stalker_attacked.emit(s_idx7)
			return true

		"ch7_seal_altar":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7:
				return false
			if not is_ch7_lanterns_done():
				GameManager.push_notification("Altar Masih Terkunci", "Nyalakan %d Lentera Penanda Arah lagi di sekitar pendopo!" % (3 - get_ch7_lantern_count()), 4.0)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.04)
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			GameManager.horror_pulse.emit(0.70)
			GameManager.final_decision_requested.emit()
			quest_updated.emit()
			return true

		"ch7_talk_darma":
			if ch7_darma_talked:
				return false
			ch7_darma_talked = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_darma_bound.ogg")
			_add_log("Pak Darma (Terikat Akar)", "\"Saat kalian menerobos ke Pos Induk, aku kembali ke gerbang rel menahan Sang Penunggu. Akarnya menyeretku ke Rawa Paku Bumi — kabut merasuki tubuhku untuk memburumu di tiga patok tadi, lalu menarik dan mengikatku di altar ini begitu kau menembus gerbang! Perjanjian 1966 hanya putus bila Paku Bumi dipatahkan dan arsip aslinya dibawa ke sini.\"")
			GameManager.push_notification("Pak Darma", "Akar beringin melilit kakinya. Ia memohon Bima menyalakan 3 lentera sebelum Sang Penunggu kembali.", 5.5)

		"ch7_talk_ally":
			if not GameManager.ch4_ally_saved:
				return false
			var is_sari7: bool = (GameManager.ch3_choice == "save_villagers")
			if ch7_ally_talked:
				if not is_sari7 or ch7_boss_defeated:
					return false
				AudioManager.play_voice("res://assets/audio/voices/voice_sari_ch3.ogg", -1.2)
				GameManager.push_notification(
					"Sari (Pengingat Taktis)",
					"\"Kami tadi muter lewat bukit, karena kaki Jaka nggak kuat lewat rawa. Aku jaga jalur belakang. Ingat, sosok-sosok itu nggak tahan cahaya langsung. Sorot matanya, lalu langsung lari ke lentera berikutnya.\"",
					13.0
				)
				return true
			ch7_ally_talked = true
			var ally_name7: String = "Sari" if is_sari7 else "Jaka"
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_sari_gate.ogg" if is_sari7 else "res://assets/audio/voices/voice_ch7_jaka_gate.ogg")
			var ally_line7: String = "\"Maaf kami terpisah di balik Pos Induk — engkel Jaka tak sanggup lewat rawa, jadi kami memutar lewat punggung bukit timur hingga Gerbang Selatan ini. Aku berjaga di sini sambil menjaga jalur mundur; sosok-sosok itu benci cahaya langsung — sorot matanya lalu lari ke lentera berikutnya!\"" if is_sari7 else "\"Maaf kami terpisah di balik Pos Induk — kami memutar lewat punggung bukit timur menghindari rawa sampai ke Gerbang Selatan ini. Sari menjaga jalur belakang sementara aku berjaga di sini; sosok-sosok itu benci cahaya langsung — sorot matanya lalu lari ke lentera berikutnya!\""
			_add_log("%s (Gerbang Selatan)" % ally_name7, ally_line7)
			GameManager.heal_and_feed(20.0, 10.0, 30.0)
			GameManager.push_notification(ally_name7, "%s membalut lukamu. Nyawa +20, Stamina +30%%." % ally_name7, 4.5)

		"ch7_talk_hendra":
			if ch7_hendra_talked or GameManager.ch5_hendra_fate != "redeemed":
				return false
			ch7_hendra_talked = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_hendra_redeemed.ogg")
			_add_log("Pak Hendra (Menebus Kesalahan)", "\"Tiga puluh tahun aku menutup mata. Malam ini aku berjaga di belakangmu, Bima — apa pun yang kau putuskan di altar.\"")
			GameManager.heal_and_feed(0.0, 0.0, 15.0, 60.0)
			GameManager.push_notification("Pak Hendra", "Pak Hendra menyerahkan baterai senter cadangan. Senter +60%.", 4.5)

		_:
			return false

	quest_updated.emit()
	GameManager.save_game()
	return true


func _add_log(speaker: String, text: String) -> void:
	journal_entries.append("[%s] %s" % [speaker, text])
	if journal_entries.size() > 20:
		journal_entries.pop_front()
	dialogue_logged.emit(speaker, text)


func serialize() -> Dictionary:
	return {
		"ch1_arrived_post": ch1_arrived_post,
		"ch1_hendra_briefed": ch1_hendra_briefed,
		"ch1_day1_unpacked": ch1_day1_unpacked,
		"ch1_phone_tutorial_done": ch1_phone_tutorial_done,
		"ch1_phone_tutorial_apps": ch1_phone_tutorial_apps.duplicate(),
		"ch1_logbook_read": ch1_logbook_read,
		"ch1_notice_board_inspected": ch1_notice_board_inspected,
		"ach_run_stats": AchievementManager.serialize_run_stats(),
		"harvested_mushrooms": harvested_mushrooms.duplicate(),
		"ch1_yard_logs_cleared": ch1_yard_logs_cleared,
		"ch1_day1_coffee_done": ch1_day1_coffee_done,
		"ch1_day1_waited_dusk": ch1_day1_waited_dusk,
		"ch1_fuel_collected": ch1_fuel_collected,
		"ch1_genset_running": ch1_genset_running,
		"ch1_day1_door_locked": ch1_day1_door_locked,
		"ch1_day1_waited_night": ch1_day1_waited_night,
		"ch1_day1_radio_done": ch1_day1_radio_done,
		"ch1_day1_slept": ch1_day1_slept,
		"ch1_day2_door_inspected": ch1_day2_door_inspected,
		"ch1_day2_coffee_done": ch1_day2_coffee_done,
		"ch1_patok_checked": ch1_patok_checked,
		"ch1_patrol_logs_cleared": ch1_patrol_logs_cleared,
		"ch1_day2_antenna_checked": ch1_day2_antenna_checked,
		"ch1_day2_supply_notified": ch1_day2_supply_notified,
		"discovered_items": discovered_items,
		"ch1_supply_collected": ch1_supply_collected,
		"ch1_day2_waited_night": ch1_day2_waited_night,
		"ch1_day2_radio_done": ch1_day2_radio_done,
		"ch1_day2_slept": ch1_day2_slept,
		"ch1_forage_collected": ch1_forage_collected,
		"ch1_extra_logs_cleared": ch1_extra_logs_cleared,
		"ch1_day3_waited_d3_night": ch1_day3_waited_d3_night,
		"ch1_day3_d3_radio_done": ch1_day3_d3_radio_done,
		"ch1_day3_slept": ch1_day3_slept,
		"ch1_day4_coffee_done": ch1_day4_coffee_done,
		"ch1_day4_waited_rain": ch1_day4_waited_rain,
		"ch1_day4_rain_genset_checked": ch1_day4_rain_genset_checked,
		"ch1_day4_radio_done": ch1_day4_radio_done,
		"ch1_day4_slept": ch1_day4_slept,
		"ch1_day5_antenna_checked": ch1_day5_antenna_checked,
		"ch1_day5_waited_rain": ch1_day5_waited_rain,
		"ch1_day5_door_locked": ch1_day5_door_locked,
		"ch1_day5_radio_done": ch1_day5_radio_done,
		"ch1_day5_slept": ch1_day5_slept,
		"ch1_day6_slept": ch1_day6_slept,
		"ch1_day4_desa_visited": ch1_day4_desa_visited,
		"ch1_busi_collected": ch1_busi_collected,
		"ch1_busi_installed": ch1_busi_installed,
		"ch1_day5_warned_sari_jaka": ch1_day5_warned_sari_jaka,
		"rupiah": rupiah,
		"ch1_day4_returned_post": ch1_day4_returned_post,
		"ch1_day5_office_visited": ch1_day5_office_visited,
		"ch1_day5_darma_desk_checked": ch1_day5_darma_desk_checked,
		"ch1_day5_returned_post": ch1_day5_returned_post,
		"ch1_day6_halte_note_found": ch1_day6_halte_note_found,
		"ch1_day7_halte_checked": ch1_day7_halte_checked,
		"ch1_day7_gate_checked": ch1_day7_gate_checked,
		"ch1_day7_coffee_done": ch1_day7_coffee_done,
		"ch1_day3_genset_checked": ch1_day3_genset_checked,
		"ch1_road_checked": ch1_road_checked,
		"ch1_day3_supplies_packed": ch1_day3_supplies_packed,
		"ch1_torn_pages_found": ch1_torn_pages_found,
		"ch1_day3_waited_night": ch1_day3_waited_night,
		"ch1_day3_radio_done": ch1_day3_radio_done,
		"ch2_clue_pembalak": ch2_clue_pembalak,
		"ch2_clue_jurang": ch2_clue_jurang,
		"ch2_clue_rawa": ch2_clue_rawa,
		"ch2_final_log_found": ch2_final_log_found,
		"ch2_escaped": ch2_escaped,
		"ch2b_hendra_ht_done": ch2b_hendra_ht_done,
		"ch3_clue_daftar": ch3_clue_daftar,
		"ch3_clue_pesan": ch3_clue_pesan,
		"ch3_clue_sesajen": ch3_clue_sesajen,
		"ch3_kentongan_rung": ch3_kentongan_rung,
		"ch3_talked_sari": ch3_talked_sari,
		"ch3_talked_jaka": ch3_talked_jaka,
		"ch3_confronted_darma": ch3_confronted_darma,
		"ch3_hendra_arrived": ch3_hendra_arrived,
		"ch4_chase_completed": ch4_chase_completed,
		"ch4_talked_sari": ch4_talked_sari,
		"ch4_talked_jaka": ch4_talked_jaka,
		"ch4_talked_darma": ch4_talked_darma,
		"ch4_car_inspected": ch4_car_inspected,
		"ch4_lever_pulled": ch4_lever_pulled,
		"ch4_lorry_stage": ch4_lorry_stage,
		"ch4_tunnel_talked_sari": ch4_tunnel_talked_sari,
		"ch4_tunnel_talked_jaka": ch4_tunnel_talked_jaka,
		"ch4_tunnel_talked_darma": ch4_tunnel_talked_darma,
		"ch5_hendra_confessed": ch5_hendra_confessed,
		"ch5_archive_key_found": ch5_archive_key_found,
		"ch5_blackout_active": ch5_blackout_active,
		"ch5_pendopo_key_received": ch5_pendopo_key_received,
		"ch5_battery_taken": ch5_battery_taken,
		"ch5_medkit_taken": ch5_medkit_taken,
		"ch6_patok_states": ch6_patok_states,
		"ch6_pursuit_started": ch6_pursuit_started,
		"ch7_lanterns_lit": ch7_lanterns_lit,
		"ch7_boss_defeated": ch7_boss_defeated,
		"ch7_darma_talked": ch7_darma_talked,
		"ch7_ally_talked": ch7_ally_talked,
		"ch7_hendra_talked": ch7_hendra_talked,
		"consumables": consumables,
		"selected_consumable": selected_consumable,
		"journal_entries": journal_entries,
	}


func deserialize(data: Dictionary) -> void:
	ch1_arrived_post = bool(data.get("ch1_arrived_post", false))
	ch1_day1_unpacked = bool(data.get("ch1_day1_unpacked", false))
	ch1_phone_tutorial_done = bool(data.get("ch1_phone_tutorial_done", bool(data.get("ch1_logbook_read", false))))
	ch1_phone_tutorial_apps.clear()
	var pt_raw: Variant = data.get("ch1_phone_tutorial_apps", [])
	if pt_raw is Array:
		for pt_item: Variant in pt_raw:
			var ps: String = str(pt_item)
			if not ps.is_empty() and not ch1_phone_tutorial_apps.has(ps):
				ch1_phone_tutorial_apps.append(ps)
	ch1_hendra_briefed = bool(data.get("ch1_hendra_briefed", ch1_day1_unpacked))
	ch1_logbook_read = bool(data.get("ch1_logbook_read", false))
	ch1_notice_board_inspected = bool(data.get("ch1_notice_board_inspected", false))
	if data.get("ach_run_stats", null) is Dictionary:
		AchievementManager.deserialize_run_stats(data["ach_run_stats"] as Dictionary)
	if data.get("harvested_mushrooms", null) is Dictionary:
		harvested_mushrooms = (data["harvested_mushrooms"] as Dictionary).duplicate()
	else:
		harvested_mushrooms.clear()
	var ylogs: Variant = data.get("ch1_yard_logs_cleared", [false, false, false, false, false, false])
	if ylogs is Array and ylogs.size() >= 3:
		ch1_yard_logs_cleared = [false, false, false, false, false, false]
		for yi_d: int in range(mini(6, ylogs.size())):
			ch1_yard_logs_cleared[yi_d] = bool(ylogs[yi_d])
	ch1_day1_coffee_done = bool(data.get("ch1_day1_coffee_done", false))
	ch1_fuel_collected = bool(data.get("ch1_fuel_collected", false))
	ch1_day1_waited_dusk = bool(data.get("ch1_day1_waited_dusk", ch1_fuel_collected))
	ch1_genset_running = bool(data.get("ch1_genset_running", false))
	ch1_day1_door_locked = bool(data.get("ch1_day1_door_locked", false))
	ch1_day1_radio_done = bool(data.get("ch1_day1_radio_done", false))
	ch1_day1_waited_night = bool(data.get("ch1_day1_waited_night", ch1_day1_radio_done))
	ch1_day1_slept = bool(data.get("ch1_day1_slept", false))
	ch1_day2_door_inspected = bool(data.get("ch1_day2_door_inspected", false))
	ch1_day2_coffee_done = bool(data.get("ch1_day2_coffee_done", false))
	var patoks: Variant = data.get("ch1_patok_checked", [false, false, false])
	if patoks is Array and patoks.size() == 3:
		ch1_patok_checked = [bool(patoks[0]), bool(patoks[1]), bool(patoks[2])]
	var plogs: Variant = data.get("ch1_patrol_logs_cleared", [false, false, false, false, false])
	if plogs is Array and plogs.size() >= 2:
		ch1_patrol_logs_cleared = [false, false, false, false, false]
		for pi_d: int in range(mini(5, plogs.size())):
			ch1_patrol_logs_cleared[pi_d] = bool(plogs[pi_d])
	ch1_day2_antenna_checked = bool(data.get("ch1_day2_antenna_checked", false))
	ch1_day2_supply_notified = bool(data.get("ch1_day2_supply_notified", ch1_day2_antenna_checked))
	var di_raw: Variant = data.get("discovered_items", {})
	discovered_items = di_raw.duplicate() if di_raw is Dictionary else {}
	ch1_supply_collected = bool(data.get("ch1_supply_collected", false))
	ch1_day2_radio_done = bool(data.get("ch1_day2_radio_done", false))
	ch1_day2_waited_night = bool(data.get("ch1_day2_waited_night", ch1_day2_radio_done))
	ch1_day2_slept = bool(data.get("ch1_day2_slept", false))
	var flist: Variant = data.get("ch1_forage_collected", [false, false, false, false, false, false])
	if flist is Array:
		ch1_forage_collected = [false, false, false, false, false, false]
		for fi_d: int in range(mini(6, flist.size())):
			ch1_forage_collected[fi_d] = bool(flist[fi_d])
	var elist: Variant = data.get("ch1_extra_logs_cleared", [false, false, false, false, false, false])
	if elist is Array:
		ch1_extra_logs_cleared = [false, false, false, false, false, false]
		for ei_d: int in range(mini(6, elist.size())):
			ch1_extra_logs_cleared[ei_d] = bool(elist[ei_d])
	ch1_day3_waited_d3_night = bool(data.get("ch1_day3_waited_d3_night", false))
	ch1_day3_d3_radio_done = bool(data.get("ch1_day3_d3_radio_done", false))
	ch1_day3_slept = bool(data.get("ch1_day3_slept", false))
	ch1_day4_coffee_done = bool(data.get("ch1_day4_coffee_done", false))
	ch1_day4_waited_rain = bool(data.get("ch1_day4_waited_rain", false))
	ch1_day4_rain_genset_checked = bool(data.get("ch1_day4_rain_genset_checked", false))
	ch1_day4_radio_done = bool(data.get("ch1_day4_radio_done", false))
	ch1_day4_slept = bool(data.get("ch1_day4_slept", false))
	ch1_day5_antenna_checked = bool(data.get("ch1_day5_antenna_checked", false))
	ch1_day5_waited_rain = bool(data.get("ch1_day5_waited_rain", false))
	ch1_day5_door_locked = bool(data.get("ch1_day5_door_locked", false))
	ch1_day5_radio_done = bool(data.get("ch1_day5_radio_done", false))
	ch1_day5_slept = bool(data.get("ch1_day5_slept", false))
	ch1_day6_slept = bool(data.get("ch1_day6_slept", false))
	ch1_day4_desa_visited = bool(data.get("ch1_day4_desa_visited", false))
	ch1_busi_collected = bool(data.get("ch1_busi_collected", false))
	ch1_busi_installed = bool(data.get("ch1_busi_installed", false))
	ch1_day5_warned_sari_jaka = bool(data.get("ch1_day5_warned_sari_jaka", false))
	rupiah = int(data.get("rupiah", 150000))
	ch1_day4_returned_post = bool(data.get("ch1_day4_returned_post", false))
	ch1_day5_office_visited = bool(data.get("ch1_day5_office_visited", false))
	ch1_day5_darma_desk_checked = bool(data.get("ch1_day5_darma_desk_checked", false))
	ch1_day5_returned_post = bool(data.get("ch1_day5_returned_post", false))
	ch1_day6_halte_note_found = bool(data.get("ch1_day6_halte_note_found", false))
	ch1_day7_halte_checked = bool(data.get("ch1_day7_halte_checked", false))
	ch1_day7_gate_checked = bool(data.get("ch1_day7_gate_checked", false))
	ch1_day7_coffee_done = bool(data.get("ch1_day7_coffee_done", false))
	ch1_day3_genset_checked = bool(data.get("ch1_day3_genset_checked", false))
	ch1_road_checked = bool(data.get("ch1_road_checked", false))
	ch1_day3_supplies_packed = bool(data.get("ch1_day3_supplies_packed", false))
	ch1_torn_pages_found = bool(data.get("ch1_torn_pages_found", false))
	ch1_day3_radio_done = bool(data.get("ch1_day3_radio_done", false))
	ch1_day3_waited_night = bool(data.get("ch1_day3_waited_night", ch1_day3_radio_done))
	ch2_clue_pembalak = bool(data.get("ch2_clue_pembalak", false))
	ch2_clue_jurang = bool(data.get("ch2_clue_jurang", false))
	ch2_clue_rawa = bool(data.get("ch2_clue_rawa", false))
	ch2_final_log_found = bool(data.get("ch2_final_log_found", false))
	ch2_escaped = bool(data.get("ch2_escaped", false))
	ch2b_hendra_ht_done = bool(data.get("ch2b_hendra_ht_done", false))
	ch3_talked_sari = bool(data.get("ch3_talked_sari", false))
	ch3_clue_daftar = bool(data.get("ch3_clue_daftar", ch3_talked_sari))
	ch3_clue_pesan = bool(data.get("ch3_clue_pesan", ch3_talked_sari))
	ch3_clue_sesajen = bool(data.get("ch3_clue_sesajen", ch3_talked_sari))
	ch3_kentongan_rung = bool(data.get("ch3_kentongan_rung", false))
	ch3_talked_jaka = bool(data.get("ch3_talked_jaka", false))
	ch3_confronted_darma = bool(data.get("ch3_confronted_darma", false))
	ch3_hendra_arrived = bool(data.get("ch3_hendra_arrived", false))
	ch4_chase_completed = bool(data.get("ch4_chase_completed", false))
	ch4_talked_sari = bool(data.get("ch4_talked_sari", GameManager.ch4_ally_saved))
	ch4_talked_jaka = bool(data.get("ch4_talked_jaka", GameManager.ch4_ally_saved))
	ch4_talked_darma = bool(data.get("ch4_talked_darma", GameManager.ch4_ally_saved))
	ch4_car_inspected = bool(data.get("ch4_car_inspected", false))
	ch4_lever_pulled = bool(data.get("ch4_lever_pulled", false))
	ch4_lorry_stage = clampi(int(data.get("ch4_lorry_stage", 0)), 0, 3)
	ch4_tunnel_talked_sari = bool(data.get("ch4_tunnel_talked_sari", false))
	ch4_tunnel_talked_jaka = bool(data.get("ch4_tunnel_talked_jaka", false))
	ch4_tunnel_talked_darma = bool(data.get("ch4_tunnel_talked_darma", false))
	ch5_hendra_confessed = bool(data.get("ch5_hendra_confessed", false))
	ch5_archive_key_found = bool(data.get("ch5_archive_key_found", false))
	ch5_blackout_active = bool(data.get("ch5_blackout_active", false))
	ch5_pendopo_key_received = bool(data.get("ch5_pendopo_key_received", false))
	ch5_battery_taken = bool(data.get("ch5_battery_taken", false))
	ch5_medkit_taken = bool(data.get("ch5_medkit_taken", false))
	var patoks6: Variant = data.get("ch6_patok_states", ["", "", ""])
	if patoks6 is Array and patoks6.size() == 3:
		ch6_patok_states = [str(patoks6[0]), str(patoks6[1]), str(patoks6[2])]
	else:
		ch6_patok_states = ["", "", ""]
	ch6_pursuit_started = bool(data.get("ch6_pursuit_started", false))
	var lanterns7: Variant = data.get("ch7_lanterns_lit", [false, false, false])
	if lanterns7 is Array and lanterns7.size() == 3:
		ch7_lanterns_lit = [bool(lanterns7[0]), bool(lanterns7[1]), bool(lanterns7[2])]
	else:
		ch7_lanterns_lit = [false, false, false]
	ch7_boss_defeated = bool(data.get("ch7_boss_defeated", false))
	ch7_darma_talked = bool(data.get("ch7_darma_talked", false))
	ch7_ally_talked = bool(data.get("ch7_ally_talked", false))
	ch7_hendra_talked = bool(data.get("ch7_hendra_talked", false))
	if data.has("consumables") and data["consumables"] is Dictionary:
		consumables = data["consumables"]
	selected_consumable = str(data.get("selected_consumable", "berry"))
	var logs: Variant = data.get("journal_entries", [])
	if logs is Array:
		journal_entries.clear()
		for entry: Variant in logs:
			journal_entries.append(str(entry))
	quest_updated.emit()
	inventory_updated.emit()


func mark_phone_tutorial_app(app_id: String) -> void:
	if ch1_phone_tutorial_done:
		return
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1 or not ch1_day1_unpacked:
		return
	if not (app_id in ["map", "equipment", "stats", "messages", "quest"]):
		return
	if not ch1_phone_tutorial_apps.has(app_id):
		ch1_phone_tutorial_apps.append(app_id)
		if ch1_phone_tutorial_apps.size() >= 2:
			ch1_phone_tutorial_done = true
			_add_log("Hari 1 — Orientasi HP", "HP Bima siap dipakai untuk memantau Peta GPS, Equipment survival, Stat fisik, dan Pesan.")
			GameManager.push_notification(
				"HP Bima Siap Dipakai!",
				"Kamu sudah mengenal fitur HP tugas. Sekarang periksa Buku Log Pak Darma di Ruang Arsip.",
				4.5
			)
		quest_updated.emit()


func complete_logbook_torn_page() -> void:
	if ch1_logbook_read:
		return
	ch1_logbook_read = true
	_add_log("Arsip Pak Darma", "Catatan harian mendadak terhenti — 3 halaman terakhir sobek paksa. Bersihkan jalur sekitar pos dulu.")
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.04)
	GameManager.cutscene_requested.emit("read_logbook")
	quest_updated.emit()
	GameManager.save_game()


func buy_warung_item(item_id: String, price: int, label: String) -> bool:
	if rupiah < price:
		GameManager.push_notification("Uang Tidak Cukup", "Saldo tersisa Rp %d. Butuh Rp %d untuk %s." % [rupiah, price, label], 3.0)
		return false
	rupiah -= price
	if item_id == "battery":
		GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 50.0)
		GameManager.stats_changed.emit()
	else:
		add_consumable(item_id, 1)
	AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -8.0, 0.03)
	GameManager.push_notification("Pembelian Berhasil", "Membeli %s (Rp %d). Sisa saldo: Rp %d." % [label, price, rupiah], 3.2)
	inventory_updated.emit()
	return true


# Alias terbaca untuk flag legacy Hari 6/7 (key JSON tetap sama agar save lama 100% aman)
func is_day6_genset_checked() -> bool:
	return ch1_day3_genset_checked

func is_day6_supplies_packed() -> bool:
	return ch1_day3_supplies_packed

func is_day7_waited_night() -> bool:
	return ch1_day3_waited_night
