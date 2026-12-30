extends Node

signal quest_updated()
signal inventory_updated()
signal dialogue_logged(speaker: String, text: String)
signal ch7_boss_attacked()
signal ch7_stalker_attacked(stalker_index: int)
signal ch2_monster_attacked(monster_id: String)
signal logbook_reader_requested(first_time: bool)
signal keypad_puzzle_requested(puzzle_id: String, title: String, clue_text: String, expected_code: String)
signal warung_shop_requested()
signal handgun_fired(origin: Vector3, direction: Vector3)
signal notice_board_opened()
signal darma_photo_inspect_requested()
signal subzone_barricade_triggered(zone_key: String)
signal subzone_escape_triggered(zone_key: String)

# === HARI 1: Briefing Pak Hendra, Adaptasi & Rutinitas Pos ===
var ch1_arrived_post: bool = false
var ch1_hendra_briefed: bool = false
var ch1_day1_unpacked: bool = false
var ch1_axe_collected: bool = false
var ch2_golok_collected: bool = false
var ch2_kayu_sakti_collected: bool = false
var ch2_belati_karat_collected: bool = false
var ch1_secret_clue_golok: bool = false
var ch1_secret_clue_belati: bool = false
var ch1_secret_clue_kayu: bool = false
var subzone_barricades: Dictionary = {}
var ch2_miniboss_cs_seen: Dictionary = {}
var ch2_miniboss_defeated: Dictionary = {}
var quick_slots: Array[String] = ["flashlight", "", "", "", ""]
var ch1_phone_tutorial_done: bool = false
var ch1_phone_tutorial_apps: Array[String] = []
var ch1_logbook_read: bool = false
var ch1_notice_board_inspected: bool = false
var harvested_mushrooms: Dictionary = {}
var ch2_supplies_taken: Dictionary = {}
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
var ch1_day3_forest_patrol_started: bool = false
var ch1_day3_biome_patoks: Dictionary = {}
var ch1_day3_forest_patrol_done: bool = false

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
var ch1_day4_village_clues: Dictionary = {}
var _npc_talk_cycle: Dictionary = {}
var ch1_busi_collected: bool = false
var ch1_busi_installed: bool = false
var ch1_day5_warned_sari_jaka: bool = false
var rupiah: int = 150000
var warung_upgrades: Dictionary = {}
var warung_stock_bought: Dictionary = {}
var titipan_warga: Dictionary = {}
var patrol_stipend_claimed: Dictionary = {}
var ch2_armory_key_found: bool = false
var ch5_handgun_found: bool = false
var ch7_handgun_ammo_found: bool = false
var handgun_ammo: int = 0
var armory_secret_hint_logged: bool = false
var ch1_day4_returned_post: bool = false
var ch1_day5_office_visited: bool = false
var ch1_day5_nita_greeted: bool = false
var ch1_day5_office_monologue_done: bool = false
var ch1_day5_darma_desk_checked: bool = false
var ch1_day5_returned_post: bool = false
var ch1_day6_halte_note_found: bool = false
var ch1_day6_kalirejo_visited: bool = false
var ch1_day6_houses_checked: Dictionary = {}
var ch1_day6_kalirejo_checked: bool = false
var ch1_day6_returned_post: bool = false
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
var ch3_kentongan_strikes: int = 0
var ch3_kentongan_signal_done: bool = false
var ch3_kades_box_opened: bool = false
var ch3_note_klinik_read: bool = false
var ch3_note_kades_read: bool = false
var ch3_talked_sari: bool = false
var ch3_talked_jaka: bool = false
var ch3_confronted_darma: bool = false
var ch3_hendra_arrived: bool = false
var ch3_ladang_done: bool = false
var ch3_ladang_supply_taken: bool = false
var ch3_sendang_done: bool = false
var ch3_sendang_bag_read: bool = false
var ch3_lereng_done: bool = false
var ch3_pos_supply_taken: bool = false

# === CHAPTER 4: Stasiun Loko Tua & Jalur Kayu (5 Babak) ===
var ch4_chase_completed: bool = false
var ch4_talked_sari: bool = false
var ch4_talked_jaka: bool = false
var ch4_talked_darma: bool = false
var ch4_car_inspected: bool = false
var ch4_clue_depot_log: bool = false
var ch4_clue_carriage_note: bool = false
var ch4_signal_unlocked: bool = false
var ch4_lever_pulled: bool = false
var ch4_brake_key_taken: bool = false
var ch4_note_telegraph_read: bool = false
var ch4_lorry_stage: int = 0 # 0..3 (3 = gerbang terowongan jebol)
var ch4_tunnel_talked_sari: bool = false
var ch4_tunnel_talked_jaka: bool = false
var ch4_tunnel_talked_darma: bool = false
var ch4_gerbong_done: bool = false
var ch4_gerbong_supply_taken: bool = false
var ch4_sinyal_done: bool = false
var ch4_sinyal_case_read: bool = false
var ch4_bengkel_done: bool = false
var ch4_bengkel_med_taken: bool = false

# === CHAPTER 5: Pos Induk Kehutanan & Gudang Arsip Lama (5 Babak) ===
var ch5_hendra_confessed: bool = false
var ch5_archive_key_found: bool = false
var ch5_clue_lobby_ledger: bool = false
var ch5_clue_radio_log: bool = false
var ch5_safe_unlocked: bool = false
var ch5_blackout_active: bool = false
var ch5_breaker_restored: bool = false
var ch5_note_darma_photo_read: bool = false
var ch5_pendopo_key_received: bool = false
var ch5_genset_done: bool = false
var ch5_genset_bat_taken: bool = false
var ch5_radio_done: bool = false
var ch5_radio_med_taken: bool = false
var ch5_garasi_done: bool = false
var ch5_garasi_kit_taken: bool = false
var ch5_battery_taken: bool = false
var ch5_medkit_taken: bool = false

# === CHAPTER 6: Rawa Paku Bumi & Tiga Petilasan ===
var ch6_clue_camp_1996: bool = false
var ch6_clue_boat_1996: bool = false
var ch6_note_bagus_dogtag: bool = false
var ch6_camp_done: bool = false
var ch6_camp_med_taken: bool = false
var ch6_dermaga_done: bool = false
var ch6_dermaga_oil_taken: bool = false
var ch6_sumur_done: bool = false
var ch6_sumur_charm_taken: bool = false
var ch7_akar_done: bool = false
var ch7_akar_supply_taken: bool = false
var ch7_gamelan_done: bool = false
var ch7_gamelan_supply_taken: bool = false
var ch7_petilasan_done: bool = false
var ch7_petilasan_supply_taken: bool = false
var subzones_intro_seen: Array[String] = []
var ch6_braziers_lit: Array[bool] = [false, false, false]
var ch6_patok_states: Array[String] = ["", "", ""]
var ch6_pending_patok_idx: int = -1
var ch6_guardian_left_aligned: bool = false
var ch6_guardian_right_aligned: bool = false
var ch6_pursuit_started: bool = false

# === CHAPTER 7: Jantung Wono Peteng (Klimaks Final & 4 Ending) ===
var ch7_clue_prasasti_1966: bool = false
var ch7_clue_darma_diary: bool = false
var ch7_note_sesajen_1966: bool = false
var ch7_lanterns_lit: Array[bool] = [false, false, false]
var ch7_gong_struck: bool = false
var ch7_cauldron_left_lit: bool = false
var ch7_cauldron_right_lit: bool = false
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
	"kopi_tubruk": 0,
	"jamu_tolak": 0,
	"battery_alkaline": 0,
	"p3k_warung": 0,
	"ransum_kaleng": 0,
}

var selected_consumable: String = ""
var journal_entries: Array[String] = []


func reset_all() -> void:
	ch1_arrived_post = false
	ch1_hendra_briefed = false
	ch1_day1_unpacked = false
	ch1_axe_collected = false
	ch2_golok_collected = false
	ch2_kayu_sakti_collected = false
	ch2_belati_karat_collected = false
	ch1_secret_clue_golok = false
	ch1_secret_clue_belati = false
	ch1_secret_clue_kayu = false
	subzone_barricades.clear()
	ch2_miniboss_cs_seen.clear()
	ch2_miniboss_defeated.clear()
	quick_slots = ["flashlight", "", "", "", ""]
	ch1_phone_tutorial_done = false
	ch1_phone_tutorial_apps.clear()
	ch1_logbook_read = false
	ch1_notice_board_inspected = false
	harvested_mushrooms.clear()
	ch2_supplies_taken.clear()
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
	ch1_day3_forest_patrol_started = false
	ch1_day3_biome_patoks.clear()
	ch1_day3_forest_patrol_done = false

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
	ch1_day4_village_clues.clear()
	_npc_talk_cycle.clear()
	ch1_busi_collected = false
	ch1_busi_installed = false
	ch1_day5_warned_sari_jaka = false
	rupiah = 150000
	warung_upgrades.clear()
	warung_stock_bought.clear()
	titipan_warga.clear()
	patrol_stipend_claimed.clear()
	ch2_armory_key_found = false
	ch5_handgun_found = false
	ch7_handgun_ammo_found = false
	handgun_ammo = 0
	armory_secret_hint_logged = false
	ch1_day4_returned_post = false
	ch1_day5_office_visited = false
	ch1_day5_nita_greeted = false
	ch1_day5_office_monologue_done = false
	ch1_day5_darma_desk_checked = false
	ch1_day5_returned_post = false
	ch1_day6_halte_note_found = false
	ch1_day6_kalirejo_visited = false
	ch1_day6_houses_checked.clear()
	ch1_day6_kalirejo_checked = false
	ch1_day6_returned_post = false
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
	ch3_kentongan_strikes = 0
	ch3_kentongan_signal_done = false
	ch3_kades_box_opened = false
	ch3_note_klinik_read = false
	ch3_note_kades_read = false
	ch3_talked_sari = false
	ch3_talked_jaka = false
	ch3_confronted_darma = false
	ch3_hendra_arrived = false
	ch3_ladang_done = false
	ch3_ladang_supply_taken = false
	ch3_sendang_done = false
	ch3_sendang_bag_read = false
	ch3_lereng_done = false
	ch3_pos_supply_taken = false
	ch4_chase_completed = false
	ch4_talked_sari = false
	ch4_talked_jaka = false
	ch4_talked_darma = false
	ch4_car_inspected = false
	ch4_clue_depot_log = false
	ch4_clue_carriage_note = false
	ch4_signal_unlocked = false
	ch4_lever_pulled = false
	ch4_brake_key_taken = false
	ch4_note_telegraph_read = false
	ch4_lorry_stage = 0
	ch4_tunnel_talked_sari = false
	ch4_tunnel_talked_jaka = false
	ch4_tunnel_talked_darma = false
	ch4_gerbong_done = false
	ch4_gerbong_supply_taken = false
	ch4_sinyal_done = false
	ch4_sinyal_case_read = false
	ch4_bengkel_done = false
	ch4_bengkel_med_taken = false
	ch5_hendra_confessed = false
	ch5_archive_key_found = false
	ch5_clue_lobby_ledger = false
	ch5_clue_radio_log = false
	ch5_safe_unlocked = false
	ch5_blackout_active = false
	ch5_breaker_restored = false
	ch5_note_darma_photo_read = false
	ch5_pendopo_key_received = false
	ch5_genset_done = false
	ch5_genset_bat_taken = false
	ch5_radio_done = false
	ch5_radio_med_taken = false
	ch5_garasi_done = false
	ch5_garasi_kit_taken = false
	ch5_battery_taken = false
	ch5_medkit_taken = false
	ch6_clue_camp_1996 = false
	ch6_clue_boat_1996 = false
	ch6_note_bagus_dogtag = false
	ch6_camp_done = false
	ch6_camp_med_taken = false
	ch6_dermaga_done = false
	ch6_dermaga_oil_taken = false
	ch6_sumur_done = false
	ch6_sumur_charm_taken = false
	ch7_akar_done = false
	ch7_akar_supply_taken = false
	ch7_gamelan_done = false
	ch7_gamelan_supply_taken = false
	ch7_petilasan_done = false
	ch7_petilasan_supply_taken = false
	subzones_intro_seen.clear()
	ch6_braziers_lit = [false, false, false]
	ch6_patok_states = ["", "", ""]
	ch6_pending_patok_idx = -1
	ch6_guardian_left_aligned = false
	ch6_guardian_right_aligned = false
	ch6_pursuit_started = false
	ch7_clue_prasasti_1966 = false
	ch7_clue_darma_diary = false
	ch7_note_sesajen_1966 = false
	ch7_lanterns_lit = [false, false, false]
	ch7_gong_struck = false
	ch7_cauldron_left_lit = false
	ch7_cauldron_right_lit = false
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
		"kopi_tubruk": 0,
		"jamu_tolak": 0,
		"battery_alkaline": 0,
		"p3k_warung": 0,
		"ransum_kaleng": 0,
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


func get_ch6_braziers_lit_count() -> int:
	var c: int = 0
	for b: bool in ch6_braziers_lit:
		if b:
			c += 1
	return c


func is_ch6_guardians_aligned() -> bool:
	return ch6_guardian_left_aligned and ch6_guardian_right_aligned


func get_ch7_lantern_count() -> int:
	var c7: int = 0
	for lit: bool in ch7_lanterns_lit:
		if lit:
			c7 += 1
	return c7


func is_ch7_lanterns_done() -> bool:
	return get_ch7_lantern_count() >= 3


func is_ch7_cauldrons_lit() -> bool:
	return ch7_cauldron_left_lit and ch7_cauldron_right_lit


func is_ch7_ritual_ready() -> bool:
	return is_ch7_lanterns_done() and ch7_gong_struck and is_ch7_cauldrons_lit()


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


func get_ch3_subzone_done_count() -> int:
	return (1 if ch3_ladang_done else 0) + (1 if ch3_sendang_done else 0) + (1 if ch3_lereng_done else 0)


func get_ch4_subzone_done_count() -> int:
	return (1 if ch4_gerbong_done else 0) + (1 if ch4_sinyal_done else 0) + (1 if ch4_bengkel_done else 0)


func get_ch5_subzone_done_count() -> int:
	return (1 if ch5_genset_done else 0) + (1 if ch5_radio_done else 0) + (1 if ch5_garasi_done else 0)


func get_ch6_subzone_done_count() -> int:
	return (1 if ch6_camp_done else 0) + (1 if ch6_dermaga_done else 0) + (1 if ch6_sumur_done else 0)


func get_ch7_subzone_done_count() -> int:
	return (1 if ch7_akar_done else 0) + (1 if ch7_gamelan_done else 0) + (1 if ch7_petilasan_done else 0)

func mark_subzone_intro_seen(cs_id: String) -> bool:
	if cs_id.is_empty() or subzones_intro_seen.has(cs_id):
		return false
	subzones_intro_seen.append(cs_id)
	return true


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
			return Loc.t("chapter.2b")
		GameManager.ChapterId.CHAPTER_3:
			return Loc.t("chapter.3")
		GameManager.ChapterId.CHAPTER_4:
			return Loc.t("chapter.4")
		GameManager.ChapterId.CHAPTER_5:
			return Loc.t("chapter.5")
		GameManager.ChapterId.CHAPTER_6:
			return Loc.t("chapter.6")
		GameManager.ChapterId.CHAPTER_7:
			return Loc.t("chapter.7")
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch2_returned_to_post:
				return Loc.t("chapter.1_to_dukuh")
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
				return Loc.tf("chapter.1_desa", [GameManager.current_day])
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
				return Loc.tf("chapter.1_kantor", [GameManager.current_day])
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				return "Hari %d · Jalur Setapak Kalirejo" % GameManager.current_day
			return Loc.tf("chapter.1_post", [GameManager.current_day])
		_:
			if GameManager.ch2_day_patrol_mode:
				return "Hari %d · %s (Patroli Siang)" % [GameManager.current_day, Loc.tr_story(GameManager.get_forest_zone_name())]
			return Loc.tf("chapter.2_forest", [Loc.tr_story(GameManager.get_forest_zone_name())])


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
		"title": Loc.tr_story(title),
		"short_hud_text": Loc.tr_story(short_hud_text),
		"phone_detail": Loc.tr_story(phone_detail),
		"location_hint": Loc.tr_story(location_hint),
		"target_npc": target_npc,
		"target_pos": target_pos,
		"chapter": int(GameManager.current_chapter),
		"day": GameManager.current_day,
		"is_completed": is_completed,
	}


func _get_active_subzone_override_obj() -> Dictionary:
	# Cegah bug waypoint HUD menunjuk ke koordinat Hub jika pemain masuk sub-zona lebih awal atau setelah babak selesai.
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_3:
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.LADANG_TEMBAKAU:
				if not ch3_ladang_done:
					return _make_obj("ch3_ladang_log_pengungsi", "Los Pengeringan Tembakau", "[Ladang] Cari Catatan Pengungsi di dalam Los Pengeringan (%d/3 bukti)." % get_ch3_subzone_done_count(), "Masuk ke Los Pengeringan Tembakau dan periksa catatan terakhir para warga yang mengungsi saat kabut turun.", "Dalam Los Pengeringan Tembakau (0, -31.2)", "", Vector2(0.0, -31.2))
				return _make_obj("ch3_return_hub_from_ladang", "Gerbang Kembali ke Dukuh Sela", "[Ladang] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % get_ch3_subzone_done_count(), "Kembali ke gerbang selatan menuju Alun-Alun Dukuh Sela untuk melanjutkan misi utama.", "Gerbang Selatan Ladang", "", Vector2(0.0, 61.2))
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.PEMAKAMAN_SENDANG:
				if not ch3_sendang_done:
					return _make_obj("ch3_sendang_prasasti", "Prasasti Sendang Keramat", "[Sendang] Periksa Prasasti 1966 di tepi Sendang Keramat (%d/3 bukti)." % get_ch3_subzone_done_count(), "Susuri jalur pemakaman tua menuju Sendang Keramat dan baca ukiran batu Prasasti 1966.", "Batu Prasasti Sendang (0, -27.2)", "", Vector2(0.0, -27.2))
				return _make_obj("ch3_return_hub_from_sendang", "Gerbang Kembali ke Dukuh Sela", "[Sendang] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % get_ch3_subzone_done_count(), "Kembali ke gerbang selatan menuju Alun-Alun Dukuh Sela untuk melanjutkan misi utama.", "Gerbang Selatan Sendang", "", Vector2(0.0, 61.2))
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN:
				if not ch3_lereng_done:
					return _make_obj("ch3_pos_hendra_memo", "Pos Ronda Lereng Selatan", "[Pos Lereng] Ambil Surat Perintah Pak Hendra di Pos Ronda (%d/3 bukti)." % get_ch3_subzone_done_count(), "Periksa meja dalam Pos Ronda Lereng Selatan untuk mengambil bukti perintah penutupan akses Dukuh Sela.", "Dalam Pos Ronda Lereng (-6.8, -24.4)", "", Vector2(-6.8, -24.4))
				return _make_obj("ch3_return_hub_from_lereng", "Gerbang Kembali ke Dukuh Sela", "[Pos Lereng] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % get_ch3_subzone_done_count(), "Kembali ke gerbang selatan menuju Alun-Alun Dukuh Sela untuk melanjutkan misi utama.", "Gerbang Selatan Pos Lereng", "", Vector2(0.0, 61.2))
		GameManager.ChapterId.CHAPTER_4:
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.JALUR_GERBONG:
				if not ch4_gerbong_done:
					return _make_obj("ch4_gerbong_manifest_log", "Gerbong Ujung (Manifest 1966)", "[Jalur Gerbong] Periksa Manifest Pengangkutan 1966 di Gerbong Ujung (%d/3 bukti)." % get_ch4_subzone_done_count(), "Susuri deretan gerbong kayu tua di jalur rel mati hingga gerbong ujung utara untuk mengamankan Manifest Pengangkutan Kayu 1966.", "Gerbong Ujung Utara (0, -33.6)", "", Vector2(0.0, -33.6))
				return _make_obj("ch4_return_hub_from_gerbong", "Gerbang Kembali ke Stasiun Loko", "[Jalur Gerbong] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % get_ch4_subzone_done_count(), "Kembali ke gerbang selatan menuju peron utama Stasiun Loko Tua untuk melanjutkan misi utama.", "Gerbang Selatan Jalur Gerbong", "", Vector2(0.0, 61.2))
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL:
				if not ch4_sinyal_done:
					return _make_obj("ch4_sinyal_telegraph_1996", "Mesin Telegraf Gardu Sinyal", "[Gardu Sinyal] Periksa Pita Telegraf & Log Sinyal 1996 di menara (%d/3 bukti)." % get_ch4_subzone_done_count(), "Naiki bukit menuju Gardu Sinyal & Rumah Wesel lalu periksa mesin telegraf 1996.", "Dalam Gardu Sinyal (0, -30.5)", "", Vector2(0.0, -30.5))
				return _make_obj("ch4_return_hub_from_sinyal", "Gerbang Kembali ke Stasiun Loko", "[Gardu Sinyal] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % get_ch4_subzone_done_count(), "Kembali ke gerbang selatan menuju peron utama Stasiun Loko Tua untuk melanjutkan misi utama.", "Gerbang Selatan Gardu Sinyal", "", Vector2(0.0, 61.2))
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.BENGKEL_LOKO:
				if not ch4_bengkel_done:
					return _make_obj("ch4_bengkel_log_mekanik", "Buku Servis Mekanik Loko", "[Bengkel Loko] Baca Buku Perawatan Lokomotif & Jadwal 1966 (%d/3 bukti)." % get_ch4_subzone_done_count(), "Masuki Bangsal Bengkel Lokomotif dan periksa Buku Servis Mekanik 1966.", "Meja Mekanik Bengkel (3.2, -32.4)", "", Vector2(3.2, -32.4))
				return _make_obj("ch4_return_hub_from_bengkel", "Gerbang Kembali ke Stasiun Loko", "[Bengkel Loko] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % get_ch4_subzone_done_count(), "Kembali ke gerbang selatan menuju peron utama Stasiun Loko Tua untuk melanjutkan misi utama.", "Gerbang Selatan Bengkel Loko", "", Vector2(0.0, 61.2))
		GameManager.ChapterId.CHAPTER_5:
			if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.RUMAH_GENSET:
				if not ch5_genset_done:
					return _make_obj("ch5_genset_wiring_log", "Catatan Beban Listrik 1996", "[Rumah Genset] Periksa Catatan Beban Listrik 1996 di dalam gardu (%d/3 bukti)." % get_ch5_subzone_done_count(), "Masuki Rumah Genset & Gardu Listrik Lama untuk memeriksa catatan teknisi 1996.", "Dalam Rumah Genset (0.2, -28.6)", "", Vector2(0.2, -28.6))
				return _make_obj("ch5_return_hub_from_genset", "Gerbang Kembali ke Pos Induk", "[Rumah Genset] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % get_ch5_subzone_done_count(), "Kembali ke gerbang selatan menuju kompleks utama Pos Induk untuk melanjutkan misi utama.", "Gerbang Selatan Rumah Genset", "", Vector2(0.0, 62.0))
			if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.MENARA_RADIO:
				if not ch5_radio_done:
					return _make_obj("ch5_radio_freq_log", "Log Frekuensi Darurat 1996", "[Menara Radio] Baca Log Frekuensi Darurat 1996 di ruang operator (%d/3 bukti)." % get_ch5_subzone_done_count(), "Naiki bukit menuju kabin operator Menara Pemancar Radio dan periksa Log Frekuensi Darurat 1996.", "Kabin Operator Radio (-2.5, -32.2)", "", Vector2(-2.5, -32.2))
				return _make_obj("ch5_return_hub_from_radio", "Gerbang Kembali ke Pos Induk", "[Menara Radio] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % get_ch5_subzone_done_count(), "Kembali ke gerbang selatan menuju kompleks utama Pos Induk untuk melanjutkan misi utama.", "Gerbang Selatan Menara Radio", "", Vector2(0.0, 62.0))
			if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.GARASI_INSINERATOR:
				if not ch5_garasi_done:
					return _make_obj("ch5_garasi_burned_dossier", "Tungku Pembakaran Berkas", "[Garasi & Insinerator] Periksa sisa berkas 1966 di Tungku Pembakaran (%d/3 bukti)." % get_ch5_subzone_done_count(), "Periksa tungku insinerator tua di sisi timur Garasi Dinas untuk menyelamatkan sobekan peta 1966.", "Tungku Insinerator (7.65, -24.55)", "", Vector2(7.65, -24.55))
				return _make_obj("ch5_return_hub_from_garasi", "Gerbang Kembali ke Pos Induk", "[Garasi & Insinerator] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % get_ch5_subzone_done_count(), "Kembali ke gerbang selatan menuju kompleks utama Pos Induk untuk melanjutkan misi utama.", "Gerbang Selatan Garasi Dinas", "", Vector2(0.0, 62.0))
		GameManager.ChapterId.CHAPTER_6:
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.PERKEMAHAN_1996:
				if not ch6_camp_done:
					return _make_obj("ch6_camp_radio_tape", "Jurnal Komandan Regu 1996", "[Perkemahan 1996] Periksa Jurnal Komandan Regu Polhut 1996 (%d/3 bukti)." % get_ch6_subzone_done_count(), "Susuri titian kayu menuju lokasi perkemahan terakhir Regu Polhut 1996 dan periksa jurnal komandan regu.", "Tenda Utama Perkemahan (0.6, -31.6)", "", Vector2(0.6, -31.6))
				return _make_obj("ch6_return_hub_from_camp", "Gerbang Kembali ke Rawa Paku Bumi", "[Perkemahan 1996] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % get_ch6_subzone_done_count(), "Kembali ke gerbang selatan menuju lingkar utama Rawa Paku Bumi.", "Gerbang Selatan Perkemahan", "", Vector2(0.0, 62.0))
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.DERMAGA_TENGGELAM:
				if not ch6_dermaga_done:
					return _make_obj("ch6_dermaga_boat_ledger", "Catatan Penyeberangan 1966", "[Dermaga Tenggelam] Periksa Catatan Penyeberangan Perahu 1966 (%d/3 bukti)." % get_ch6_subzone_done_count(), "Telusuri jembatan dermaga bakau hingga ke perahu karam untuk memeriksa catatan penyeberangan 1966.", "Dermaga Perahu Karam (-3.2, -32.4)", "", Vector2(-3.2, -32.4))
				return _make_obj("ch6_return_hub_from_dermaga", "Gerbang Kembali ke Rawa Paku Bumi", "[Dermaga Tenggelam] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % get_ch6_subzone_done_count(), "Kembali ke gerbang selatan menuju lingkar utama Rawa Paku Bumi.", "Gerbang Selatan Dermaga", "", Vector2(0.0, 62.0))
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.SUMUR_TUA:
				if not ch6_sumur_done:
					return _make_obj("ch6_sumur_relief_1966", "Prasasti Candi & Sumur Tua", "[Sumur Tua] Baca Prasasti Candi & Sumur Darah Tua (%d/3 bukti)." % get_ch6_subzone_done_count(), "Masuki pelataran reruntuhan candi batu berlumut dan baca ukiran Prasasti Sumur Darah Tua.", "Prasasti Reruntuhan Candi (0, -34.4)", "", Vector2(0.0, -34.4))
				return _make_obj("ch6_return_hub_from_sumur", "Gerbang Kembali ke Rawa Paku Bumi", "[Sumur Tua] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % get_ch6_subzone_done_count(), "Kembali ke gerbang selatan menuju lingkar utama Rawa Paku Bumi.", "Gerbang Selatan Sumur Tua", "", Vector2(0.0, 62.0))
		GameManager.ChapterId.CHAPTER_7:
			if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.AKAR_BERINGIN:
				if not ch7_akar_done:
					return _make_obj("ch7_akar_prasasti_note", "Ukiran Akar Silsilah Wono Peteng", "[Akar Beringin] Baca Ukiran Akar Silsilah Wono Peteng (%d/3 ritual)." % get_ch7_subzone_done_count(), "Susuri Lorong Akar Beringin Purba hingga ruang akar inti dan baca ukiran silsilah.", "Ruang Akar Beringin (0, -26.2)", "", Vector2(0.0, -26.2))
				return _make_obj("ch7_return_hub_from_akar", "Gerbang Kembali ke Inti Wono Peteng", "[Akar Beringin] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % get_ch7_subzone_done_count(), "Kembali ke gerbang selatan menuju arena Pendopo Inti.", "Gerbang Selatan Akar Beringin", "", Vector2(0.0, 62.0))
			if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.BALE_GAMELAN:
				if not ch7_gamelan_done:
					return _make_obj("ch7_gamelan_gong_inspect", "Gong Keramat & Kidung Tolak Bala", "[Bale Gamelan] Periksa Gong Keramat & Kidung Tolak Bala (%d/3 ritual)." % get_ch7_subzone_done_count(), "Masuki Bale Gamelan kuno dan pelajari Kidung Tolak Bala.", "Bale Gamelan Keramat (0, -23.6)", "", Vector2(0.0, -23.6))
				return _make_obj("ch7_return_hub_from_gamelan", "Gerbang Kembali ke Inti Wono Peteng", "[Bale Gamelan] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % get_ch7_subzone_done_count(), "Kembali ke gerbang selatan menuju arena Pendopo Inti.", "Gerbang Selatan Bale Gamelan", "", Vector2(0.0, 62.0))
			if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.PETILASAN_SESEPUH:
				if not ch7_petilasan_done:
					return _make_obj("ch7_petilasan_wasiat_1966", "Wasiat Sesepuh Kalirejo 1966", "[Petilasan Sesepuh] Baca Wasiat Sesepuh Kalirejo 1966 (%d/3 ritual)." % get_ch7_subzone_done_count(), "Naiki undakan batu menuju Petilasan Sesepuh 1966 dan baca wasiat terakhir para sesepuh.", "Altar Petilasan Sesepuh (0, -26.1)", "", Vector2(0.0, -26.1))
				return _make_obj("ch7_return_hub_from_petilasan", "Gerbang Kembali ke Inti Wono Peteng", "[Petilasan Sesepuh] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % get_ch7_subzone_done_count(), "Kembali ke gerbang selatan menuju arena Pendopo Inti.", "Gerbang Selatan Petilasan Sesepuh", "", Vector2(0.0, 62.0))
	return {}


# Single Source of Truth untuk HUD atas-tengah, Panel Quest, HP Tasks/Map, & NpcMarker 3D!
func get_active_objective_data() -> Dictionary:
	var sub_override: Dictionary = _get_active_subzone_override_obj()
	if not sub_override.is_empty():
		return sub_override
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
			if not ch4_signal_unlocked:
				if not ch4_clue_depot_log:
					return _make_obj(
						"ch4_clue_depot_log",
						"Manifest 1966 (Depo Loko)",
						"[Stasiun Loko] Cari petunjuk sandi tuas wesel di meja kerja Depo Loko Tua.",
						"Kotak pengunci tuas wesel di Pos Jaga Rel membutuhkan sandi 4 digit. Periksa Manifest Penutupan Jalur 1966 di meja kerja dalam Depo Loko Tua.",
						"Meja kerja Depo Loko Tua (-19.5, -8.3)",
						"",
						Vector2(-19.55, -8.3)
					)
				if not ch4_clue_carriage_note:
					return _make_obj(
						"ch4_clue_carriage_note",
						"Catatan Masinis (Gerbong #1)",
						"[Stasiun Loko] Periksa Catatan Masinis Terakhir di Gerbong Kayu Timur #1.",
						"Manifest 1966 menyebut nomor lokomotif terakhir disimpan oleh masinis di Gerbong Kayu Timur #1. Temukan 2 digit terakhir sandi panel wesel di sana.",
						"Gerbong Kayu Timur #1 (20, 8)",
						"",
						Vector2(20.0, 8.0)
					)
				if get_ch4_subzone_done_count() < 3:
					var ch4_sub_done: int = get_ch4_subzone_done_count()
					if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.JALUR_GERBONG:
						if not ch4_gerbong_done:
							return _make_obj(
								"ch4_gerbong_manifest_log",
								"Gerbong Ujung (Manifest 1966)",
								"[Jalur Gerbong] Periksa Manifest Pengangkutan 1966 di Gerbong Ujung (%d/3 bukti)." % ch4_sub_done,
								"Susuri deretan gerbong kayu tua di jalur rel mati hingga gerbong ujung utara untuk mengamankan Manifest Pengangkutan Kayu 1966.",
								"Gerbong Ujung Utara (0, -33.6)",
								"",
								Vector2(0.0, -33.6)
							)
						return _make_obj(
							"ch4_return_hub_from_gerbong",
							"Gerbang Kembali ke Stasiun Loko",
							"[Jalur Gerbong] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % ch4_sub_done,
							"Manifest Gerbong #04 sudah diamankan. Kembali ke gerbang selatan untuk menuju sub-zona Stasiun Loko berikutnya.",
							"Gerbang Selatan Jalur Gerbong",
							"",
							Vector2(0.0, 61.2)
						)
					if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL:
						if not ch4_sinyal_done:
							return _make_obj(
								"ch4_sinyal_telegraph_1996",
								"Mesin Telegraf Gardu Sinyal",
								"[Gardu Sinyal] Periksa Pita Telegraf & Log Sinyal 1996 di menara (%d/3 bukti)." % ch4_sub_done,
								"Naiki bukit menuju Gardu Sinyal & Rumah Wesel lalu periksa mesin telegraf 1996 untuk mengungkap perintah penguncian wesel utara.",
								"Dalam Gardu Sinyal (0, -30.5)",
								"",
								Vector2(0.0, -30.5)
							)
						return _make_obj(
							"ch4_return_hub_from_sinyal",
							"Gerbang Kembali ke Stasiun Loko",
							"[Gardu Sinyal] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % ch4_sub_done,
							"Pita Telegraf 1996 sudah dicatat. Kembali ke gerbang selatan untuk menuju sub-zona Stasiun Loko berikutnya.",
							"Gerbang Selatan Gardu Sinyal",
							"",
							Vector2(0.0, 61.2)
						)
					if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.BENGKEL_LOKO:
						if not ch4_bengkel_done:
							return _make_obj(
								"ch4_bengkel_log_mekanik",
								"Buku Servis Mekanik Loko",
								"[Bengkel Loko] Baca Buku Perawatan Lokomotif & Jadwal 1966 (%d/3 bukti)." % ch4_sub_done,
								"Masuki Bangsal Bengkel Lokomotif dan periksa Buku Servis Mekanik 1966 untuk mengetahui titik lemah gerbang terowongan utara.",
								"Meja Mekanik Bengkel (3.2, -32.4)",
								"",
								Vector2(3.2, -32.4)
							)
						return _make_obj(
							"ch4_return_hub_from_bengkel",
							"Gerbang Kembali ke Stasiun Loko",
							"[Bengkel Loko] Bukti didapat (%d/3)! Kembali ke Depo Stasiun Loko Tua." % ch4_sub_done,
							"Buku Servis Mekanik Loko sudah dicatat. Kembali ke gerbang selatan menuju peron utama Stasiun Loko Tua.",
							"Gerbang Selatan Bengkel Loko",
							"",
							Vector2(0.0, 61.2)
						)
					var next_ch4_sub_id: String = "ch4_enter_gerbong"
					var next_ch4_sub_title: String = "Gerbang Jalur Rel Mati (Timur)"
					var next_ch4_sub_pos: Vector2 = Vector2(30.0, 4.0)
					var next_ch4_sub_loc: String = "Gerbang Timur Stasiun (30, 4)"
					var next_ch4_sub_detail: String = "Sebelum membuka panel tuas wesel, kumpulkan 3 arsip bukti sektor stasiun: Jalur Gerbong (Timur), Bukit Gardu Sinyal (Barat), dan Bengkel Lokomotif (Barat Laut)."
					if ch4_gerbong_done and not ch4_sinyal_done:
						next_ch4_sub_id = "ch4_enter_sinyal"
						next_ch4_sub_title = "Gerbang Bukit Gardu Sinyal (Barat)"
						next_ch4_sub_pos = Vector2(-32.0, -20.0)
						next_ch4_sub_loc = "Gerbang Barat Stasiun (-32, -20)"
						next_ch4_sub_detail = "Manifest Gerbong sudah diamankan. Sekarang periksa Pita Telegraf 1996 di Bukit Gardu Sinyal & Rumah Wesel (Barat)."
					elif ch4_gerbong_done and ch4_sinyal_done and not ch4_bengkel_done:
						next_ch4_sub_id = "ch4_enter_bengkel"
						next_ch4_sub_title = "Gerbang Bengkel Lokomotif (Barat Laut)"
						next_ch4_sub_pos = Vector2(-24.0, -48.0)
						next_ch4_sub_loc = "Gerbang Barat Laut Stasiun (-24, -48)"
						next_ch4_sub_detail = "Tinggal satu arsip lagi: periksa Buku Servis Mekanik di Bengkel Lokomotif & Gudang Batu Bara (Barat Laut)."
					return _make_obj(
						next_ch4_sub_id,
						next_ch4_sub_title,
						"[Stasiun Loko] Investigasi 3 sub-zona sekitar stasiun (%d/3)." % ch4_sub_done,
						next_ch4_sub_detail,
						next_ch4_sub_loc,
						"",
						next_ch4_sub_pos
					)
				if GameManager.ch4_sub_zone != GameManager.Ch4SubZone.STASIUN_HUB:
					return _make_obj(
						"ch4_return_hub_final",
						"Gerbang Kembali ke Stasiun Loko",
						"[Stasiun Loko] 3/3 bukti sektor terkumpul! Kembali ke Pos Jaga Rel.",
						"Semua bukti dari tiga sub-zona Stasiun Loko sudah lengkap. Kembali ke peron utama untuk membuka panel tuas wesel di Pos Jaga Rel.",
						"Gerbang Selatan Kembali ke Stasiun",
						"",
						Vector2(0.0, 61.2)
					)
				return _make_obj(
					"ch4_lever_switch",
					"Panel Sandi Tuas (Pos Jaga)",
					"[Stasiun Loko] Masukkan sandi 4 digit di Pos Jaga Rel (Tahun Tutup + No. Loko).",
					"Gabungkan 2 digit tahun penutupan jalur (1966) dan 2 digit nomor lokomotif terakhir (Loko 04) untuk membuka gembok panel tuas wesel di Pos Jaga Rel.",
					"Pos Jaga Rel (-11.5, -26)",
					"",
					Vector2(-11.5, -26.0)
				)
			if not ch4_lever_pulled:
				return _make_obj(
					"ch4_lever_switch",
					"Tuas Jalur Rel (Pos Jaga)",
					"[Stasiun Loko] Tarik tuas pemindah jalur rel di dalam Pos Jaga Rel.",
					"Gembok panel wesel sudah terbuka! Tarik tuas wesel ke jalur utama utara agar lori kayu bisa menghantam gerbang terowongan.",
					"Pos Jaga Rel (-11.5, -26)",
					"",
					Vector2(-11.5, -26.0)
				)
			if not ch4_brake_key_taken:
				return _make_obj(
					"ch4_clue_brake_key",
					"Kunci Rem Lori (Gerbong #2)",
					"[Stasiun Loko] Ambil Kunci Pelepas Rem Lori di Gerbong Kayu Timur #2.",
					"Rem besi lori kayu terkunci akibat sabotase tahun 1996. Cari Kunci Pelepas Rem di dalam Gerbong Kayu Timur #2 agar lori bisa didorong.",
					"Gerbong Kayu Timur #2 (20, -16)",
					"",
					Vector2(20.0, -16.0)
				)
			if ch4_lorry_stage < 3:
				var lz_map: Array[float] = [-18.0, -34.0, -50.0]
				return _make_obj(
					"ch4_lorry_push",
					"Lori Kayu (%d/3)" % ch4_lorry_stage,
					"[Stasiun Loko] Dorong lori kayu untuk mendobrak gerbang terowongan (%d/3)!" % ch4_lorry_stage,
					"Rem lori sudah dilepas! Dorong lori kayu berat di rel utama sebanyak 3 kali untuk menjebol gerbang besi terowongan utara. Suara derit lori memancing Pemburu Kabut, tetap waspada!",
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
			if not ch5_safe_unlocked and not GameManager.ch5_archive_1966_found:
				if not ch5_clue_lobby_ledger:
					return _make_obj(
						"ch5_clue_lobby_ledger",
						"Register Mutasi 1996 (Lobi)",
						"[Pos Induk] Periksa Buku Register Mutasi di Meja Piket Lobi (clue sandi brankas).",
						"Berkas 1966 di Ruang Arsip terkunci dalam brankas sandi 4 digit. Cek Buku Register Mutasi di Meja Piket Lobi untuk mencari tahun manipulasi tragedi Regu Polhut.",
						"Meja Piket Lobi (-1.55, 8.6)",
						"",
						Vector2(-1.55, 8.6)
					)
				if not ch5_clue_radio_log:
					return _make_obj(
						"ch5_clue_radio_log",
						"Pita Log Radio (Ruang Radio)",
						"[Pos Induk] Periksa Pita Log Transmisi di konsol Ruang Radio Pusat.",
						"Cari 2 digit terakhir sandi brankas (tahun penugasan Pak Darma) pada Pita Log Transmisi di meja konsol Ruang Radio Pusat.",
						"Konsol Ruang Radio (-9.55, 4.35)",
						"",
						Vector2(-9.55, 4.35)
					)
				if get_ch5_subzone_done_count() < 3:
					var ch5_sub_done: int = get_ch5_subzone_done_count()
					if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.RUMAH_GENSET:
						if not ch5_genset_done:
							return _make_obj(
								"ch5_genset_wiring_log",
								"Catatan Beban Listrik 1996",
								"[Rumah Genset] Periksa Catatan Beban Listrik 1996 di dalam gardu (%d/3 bukti)." % ch5_sub_done,
								"Masuki Rumah Genset & Gardu Listrik Lama untuk mencari catatan teknisi tentang sakelar pemutus darurat ruang arsip.",
								"Dalam Rumah Genset (0.2, -28.6)",
								"",
								Vector2(0.2, -28.6)
							)
						return _make_obj(
							"ch5_return_hub_from_genset",
							"Gerbang Kembali ke Pos Induk",
							"[Rumah Genset] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % ch5_sub_done,
							"Catatan listrik 1996 sudah diamankan. Kembali ke gerbang selatan untuk menuju sub-zona Pos Induk berikutnya.",
							"Gerbang Selatan Rumah Genset",
							"",
							Vector2(0.0, 62.0)
						)
					if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.MENARA_RADIO:
						if not ch5_radio_done:
							return _make_obj(
								"ch5_radio_freq_log",
								"Log Frekuensi Darurat 1996",
								"[Menara Radio] Baca Log Frekuensi Darurat 1996 di ruang operator (%d/3 bukti)." % ch5_sub_done,
								"Naiki bukit menuju kabin operator Menara Pemancar Radio dan periksa Log Frekuensi Darurat 1996.",
								"Kabin Operator Radio (-2.5, -32.2)",
								"",
								Vector2(-2.5, -32.2)
							)
						return _make_obj(
							"ch5_return_hub_from_radio",
							"Gerbang Kembali ke Pos Induk",
							"[Menara Radio] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % ch5_sub_done,
							"Log Frekuensi 1996 sudah dicatat. Kembali ke gerbang selatan untuk menuju sub-zona Pos Induk berikutnya.",
							"Gerbang Selatan Menara Radio",
							"",
							Vector2(0.0, 62.0)
						)
					if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.GARASI_INSINERATOR:
						if not ch5_garasi_done:
							return _make_obj(
								"ch5_garasi_burned_dossier",
								"Tungku Pembakaran Berkas",
								"[Garasi & Insinerator] Periksa sisa berkas 1966 di Tungku Pembakaran (%d/3 bukti)." % ch5_sub_done,
								"Periksa tungku insinerator tua di sisi timur Garasi Dinas untuk menyelamatkan sobekan peta 3 titik Paku Bumi.",
								"Tungku Insinerator (7.65, -24.55)",
								"",
								Vector2(7.65, -24.55)
							)
						return _make_obj(
							"ch5_return_hub_from_garasi",
							"Gerbang Kembali ke Pos Induk",
							"[Garasi & Insinerator] Bukti didapat (%d/3)! Kembali ke Kompleks Pos Induk." % ch5_sub_done,
							"Sobekan peta 1966 sudah diamankan. Kembali ke gerbang selatan menuju kompleks utama Pos Induk.",
							"Gerbang Selatan Garasi Dinas",
							"",
							Vector2(0.0, 62.0)
						)
					var next_ch5_sub_id: String = "ch5_enter_genset"
					var next_ch5_sub_title: String = "Gerbang Rumah Genset (Timur)"
					var next_ch5_sub_pos: Vector2 = Vector2(44.0, -10.0)
					var next_ch5_sub_loc: String = "Gerbang Timur Pos Induk (44, -10)"
					var next_ch5_sub_detail: String = "Sebelum membuka Brankas Arsip 1966, kumpulkan 3 bukti lapangan di sekitar Pos Induk: Rumah Genset (Timur), Menara Radio (Barat), dan Garasi Insinerator (Utara)."
					if ch5_genset_done and not ch5_radio_done:
						next_ch5_sub_id = "ch5_enter_radio"
						next_ch5_sub_title = "Gerbang Menara Radio (Barat)"
						next_ch5_sub_pos = Vector2(-44.0, -10.0)
						next_ch5_sub_loc = "Gerbang Barat Pos Induk (-44, -10)"
						next_ch5_sub_detail = "Catatan Rumah Genset sudah diamankan. Sekarang periksa Log Frekuensi Darurat 1996 di Bukit Menara Radio (Barat)."
					elif ch5_genset_done and ch5_radio_done and not ch5_garasi_done:
						next_ch5_sub_id = "ch5_enter_garasi"
						next_ch5_sub_title = "Gerbang Garasi & Insinerator (Utara)"
						next_ch5_sub_pos = Vector2(0.0, -48.0)
						next_ch5_sub_loc = "Gerbang Utara Pos Induk (0, -48)"
						next_ch5_sub_detail = "Tinggal satu bukti lagi: periksa sisa berkas 1966 di Garasi Dinas & Tungku Pembakaran (Utara)."
					return _make_obj(
						next_ch5_sub_id,
						next_ch5_sub_title,
						"[Pos Induk] Investigasi 3 sub-zona kompleks Pos Induk (%d/3)." % ch5_sub_done,
						next_ch5_sub_detail,
						next_ch5_sub_loc,
						"",
						next_ch5_sub_pos
					)
				if GameManager.ch5_sub_zone != GameManager.Ch5SubZone.POS_INDUK_HUB:
					return _make_obj(
						"ch5_return_hub_final",
						"Gerbang Kembali ke Pos Induk",
						"[Pos Induk] 3/3 bukti kompleks terkumpul! Kembali ke Ruang Arsip.",
						"Semua bukti dari tiga sub-zona Pos Induk sudah lengkap. Kembali ke kompleks utama untuk membuka Brankas Arsip 1966.",
						"Gerbang Selatan Kembali ke Pos Induk",
						"",
						Vector2(0.0, 62.0)
					)
				return _make_obj(
					"ch5_archive_1966",
					"Brankas Arsip 1966",
					"[Pos Induk] Buka Brankas Ruang Arsip (Sandi: Tahun Regu 96 + Tugas Darma 11).",
					"Masuk ke Ruang Arsip di sayap barat utara dan masukkan sandi 4 digit (9611) untuk membuka Brankas Berkas Asli Perjanjian 1966.",
					"Ruang Arsip (-8.2, -6.5)",
					"",
					Vector2(-8.2, -6.5)
				)
			if not GameManager.ch5_archive_1966_found:
				return _make_obj(
					"ch5_archive_1966",
					"Berkas Perjanjian 1966",
					"[Pos Induk] Baca Berkas Asli Perjanjian 1966 di meja Ruang Arsip.",
					"Brankas arsip sudah terbuka! Baca Berkas Asli Perjanjian 1966 tentang 3 Paku Bumi dan Sang Penunggu.",
					"Ruang Arsip (-8.2, -6.5)",
					"",
					Vector2(-8.2, -6.5)
				)
			if not ch5_pendopo_key_received:
				return _make_obj(
					"ch5_return_hendra",
					"Pak Hendra (BLACKOUT!)",
					"[Pos Induk] LISTRIK PADAM! Kembali ke Ruang Radio menemui Pak Hendra sekarang!",
					"Seluruh lampu gedung padam setelah berkas 1966 dibuka! Suara ketukan & entitas mengelilingi halaman parkir. Segera kembali ke Ruang Radio untuk mendapatkan Kunci Pendopo Petilasan.",
					"Ruang Radio Pusat (-8.2, 6.2)",
					"pak_hendra_ch5",
					Vector2(-8.2, 6.2)
				)
			if not ch5_breaker_restored:
				return _make_obj(
					"ch5_breaker_switch",
					"Panel Sekring Darurat (Gudang)",
					"[Pos Induk] Nyalakan Panel Sekring Darurat di Gudang Peralatan agar Gerbang Utara terbuka!",
					"Kunci magnetik Gerbang Parkir Utara mati akibat blackout! Masuk ke Gudang Peralatan (sayap timur utara) dan naikkan tuas Panel Sekring Darurat.",
					"Gudang Peralatan (6.8, -0.3)",
					"",
					Vector2(6.8, -0.3)
				)
			return _make_obj(
				"ch5_exit_north_gate",
				"Gerbang Parkir Utara",
				"[Pos Induk] Daya gerbang pulih! Bawa Kunci Pendopo & keluar lewat Gerbang Utara!",
				"Kunci Pendopo sudah di tangan dan daya gerbang utara aktif kembali. Lewati halaman parkir berkabut menuju Rawa Paku Bumi.",
				"Gerbang Parkir Utara (0, -46)",
				"",
				Vector2(0.0, -46.0)
			)
		GameManager.ChapterId.CHAPTER_6:
			if not ch6_clue_camp_1996 and get_ch6_braziers_lit_count() == 0 and get_ch6_patok_done_count() == 0:
				return _make_obj(
					"ch6_clue_camp_1996",
					"Kamp Regu Polhut 1996",
					"[Rawa Paku Bumi] Periksa Tas Lapangan Regu Polhut 1996 di persimpangan dermaga.",
					"Di persimpangan awal jembatan kayu terdapat sisa peralatan Regu Polhut 1996 yang hilang. Periksa catatan mereka untuk mengetahui cara menyibak selubung kabut pada 3 Patok Paku Bumi.",
					"Persimpangan Dermaga (-2, 26)",
					"",
					Vector2(-1.95, 26.2)
				)
			if get_ch6_subzone_done_count() < 3 and get_ch6_patok_done_count() == 0:
				var ch6_sub_done: int = get_ch6_subzone_done_count()
				if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.PERKEMAHAN_1996:
					if not ch6_camp_done:
						return _make_obj(
							"ch6_camp_radio_tape",
							"Jurnal Komandan Regu 1996",
							"[Perkemahan 1996] Periksa Jurnal Komandan Regu Polhut 1996 (%d/3 bukti)." % ch6_sub_done,
							"Susuri titian kayu menuju lokasi perkemahan terakhir Regu Polhut 1996 dan periksa jurnal komandan regu di tenda utama.",
							"Tenda Utama Perkemahan (0.6, -31.6)",
							"",
							Vector2(0.6, -31.6)
						)
					return _make_obj(
						"ch6_return_hub_from_camp",
						"Gerbang Kembali ke Rawa Paku Bumi",
						"[Perkemahan 1996] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % ch6_sub_done,
						"Jurnal Regu Polhut 1996 sudah dicatat. Kembali ke gerbang selatan untuk menuju sub-zona Rawa Paku Bumi berikutnya.",
						"Gerbang Selatan Perkemahan",
						"",
						Vector2(0.0, 62.0)
					)
				if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.DERMAGA_TENGGELAM:
					if not ch6_dermaga_done:
						return _make_obj(
							"ch6_dermaga_boat_ledger",
							"Catatan Penyeberangan 1966",
							"[Dermaga Tenggelam] Periksa Catatan Penyeberangan Perahu 1966 (%d/3 bukti)." % ch6_sub_done,
							"Telusuri jembatan dermaga bakau yang berkabut hingga ke perahu karam untuk memeriksa catatan penyeberangan 1966.",
							"Dermaga Perahu Karam (-3.2, -32.4)",
							"",
							Vector2(-3.2, -32.4)
						)
					return _make_obj(
						"ch6_return_hub_from_dermaga",
						"Gerbang Kembali ke Rawa Paku Bumi",
						"[Dermaga Tenggelam] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % ch6_sub_done,
						"Catatan Penyeberangan 1966 sudah diamankan. Kembali ke gerbang selatan menuju Rawa Paku Bumi.",
						"Gerbang Selatan Dermaga",
						"",
						Vector2(0.0, 62.0)
					)
				if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.SUMUR_TUA:
					if not ch6_sumur_done:
						return _make_obj(
							"ch6_sumur_relief_1966",
							"Prasasti Candi & Sumur Tua",
							"[Sumur Tua] Baca Prasasti Candi & Sumur Darah Tua (%d/3 bukti)." % ch6_sub_done,
							"Masuki pelataran reruntuhan candi batu berlumut dan baca ukiran Prasasti Sumur Darah Tua.",
							"Prasasti Reruntuhan Candi (0, -34.4)",
							"",
							Vector2(0.0, -34.4)
						)
					return _make_obj(
						"ch6_return_hub_from_sumur",
						"Gerbang Kembali ke Rawa Paku Bumi",
						"[Sumur Tua] Bukti didapat (%d/3)! Kembali ke Rawa Paku Bumi." % ch6_sub_done,
						"Prasasti Sumur Tua sudah dicatat. Kembali ke gerbang selatan menuju lingkar utama Rawa Paku Bumi.",
						"Gerbang Selatan Sumur Tua",
						"",
						Vector2(0.0, 62.0)
					)
				var next_ch6_sub_id: String = "ch6_enter_camp"
				var next_ch6_sub_title: String = "Gerbang Perkemahan 1996 (Timur)"
				var next_ch6_sub_pos: Vector2 = Vector2(56.0, 22.0)
				var next_ch6_sub_loc: String = "Gerbang Timur Rawa (56, 22)"
				var next_ch6_sub_detail: String = "Sebelum menyalakan Angklo Bara dan menyentuh 3 Patok Paku Bumi, telusuri 3 sub-zona sekitar rawa: Perkemahan 1996 (Timur), Dermaga Tenggelam (Barat), dan Reruntuhan Sumur Tua (Timur Laut)."
				if ch6_camp_done and not ch6_dermaga_done:
					next_ch6_sub_id = "ch6_enter_dermaga"
					next_ch6_sub_title = "Gerbang Dermaga Tenggelam (Barat)"
					next_ch6_sub_pos = Vector2(-56.0, 22.0)
					next_ch6_sub_loc = "Gerbang Barat Rawa (-56, 22)"
					next_ch6_sub_detail = "Jurnal Perkemahan 1996 sudah diamankan. Sekarang periksa Catatan Penyeberangan 1966 di Dermaga Perahu Tenggelam (Barat)."
				elif ch6_camp_done and ch6_dermaga_done and not ch6_sumur_done:
					next_ch6_sub_id = "ch6_enter_sumur"
					next_ch6_sub_title = "Gerbang Reruntuhan Sumur Tua (Timur Laut)"
					next_ch6_sub_pos = Vector2(38.0, -38.0)
					next_ch6_sub_loc = "Gerbang Timur Laut Rawa (38, -38)"
					next_ch6_sub_detail = "Tinggal satu petunjuk lagi: baca Prasasti Candi di Reruntuhan Sumur Darah Tua (Timur Laut)."
				return _make_obj(
					next_ch6_sub_id,
					next_ch6_sub_title,
					"[Rawa Paku Bumi] Investigasi 3 sub-zona sekitar rawa (%d/3)." % ch6_sub_done,
					next_ch6_sub_detail,
					next_ch6_sub_loc,
					"",
					next_ch6_sub_pos
				)
			if GameManager.ch6_sub_zone != GameManager.Ch6SubZone.RAWA_HUB:
				return _make_obj(
					"ch6_return_hub_final",
					"Gerbang Kembali ke Rawa Paku Bumi",
					"[Rawa Paku Bumi] 3/3 jejak rawa terkumpul! Kembali ke Lingkar 3 Patok.",
					"Semua bukti dari tiga sub-zona Rawa Paku Bumi sudah lengkap. Kembali ke rawa utama untuk menyalakan Angklo Bara dan memproses 3 Patok Paku Bumi.",
					"Gerbang Selatan Kembali ke Rawa",
					"",
					Vector2(0.0, 62.0)
				)
			if not is_ch6_patoks_done():
				var p_pos6: Array[Vector2] = [Vector2(-42.0, 10.0), Vector2(0.0, -8.0), Vector2(42.0, 10.0)]
				var b_pos6: Array[Vector2] = [Vector2(-38.4, 13.4), Vector2(-3.6, -4.8), Vector2(38.4, 13.4)]
				var p_names6: Array[String] = ["Petilasan Barat (Beringin Tua)", "Petilasan Tengah (Sumur Darah)", "Petilasan Timur (Batu Altar)"]
				var p_idx6: int = 0
				for i6: int in range(3):
					if ch6_patok_states[i6].is_empty():
						p_idx6 = i6
						break
				if not ch6_braziers_lit[p_idx6]:
					return _make_obj(
						"ch6_brazier_%d" % (p_idx6 + 1),
						"Angklo Bara - %s" % p_names6[p_idx6],
						"[Rawa Paku Bumi] Nyalakan Angklo Bara di %s untuk menyibak selubung Patok (%d/3)." % [p_names6[p_idx6], get_ch6_patok_done_count()],
						"Patok Paku Bumi di %s masih terbungkus kabut gaib. Nyalakan Angklo Bara besi di tepi pelataran batu agar segel patok bisa disentuh!" % p_names6[p_idx6],
						p_names6[p_idx6],
						"",
						b_pos6[p_idx6]
					)
				return _make_obj(
					"ch6_patoks",
					p_names6[p_idx6],
					"[Rawa Paku Bumi] Proses Patok %s (%d/3 - Patah: %d | Kuat: %d)." % [p_names6[p_idx6], get_ch6_patok_done_count(), GameManager.ch6_patok_broken, GameManager.ch6_patok_reinforced],
					"Angklo Bara sudah menyala dan selubung kabut terbuka! Pilih untuk MEMATAHKAN atau MEMPERKUAT Patok Paku Bumi sambil mewaspadai bayangan Pak Darma.",
					p_names6[p_idx6],
					"",
					p_pos6[p_idx6]
				)
			if not is_ch6_guardians_aligned():
				var g_pos: Vector2 = Vector2(-5.1, -62.35) if not ch6_guardian_left_aligned else Vector2(5.1, -62.35)
				var g_done: int = (1 if ch6_guardian_left_aligned else 0) + (1 if ch6_guardian_right_aligned else 0)
				return _make_obj(
					"ch6_guardians",
					"Arca Dwarapala Gerbang Utara (%d/2)" % g_done,
					"[Rawa Paku Bumi] Putar kedua Arca Dwarapala di Gerbang Utara saling berhadapan (%d/2)!" % g_done,
					"Ketiga Patok sudah diproses, tapi segel Gerbang Pendopo masih terkunci! Putar kedua Arca Dwarapala batu di kanan-kiri gerbang agar saling menghadap ke tengah gerbang sambil menghindari kejaran!",
					"Gerbang Pendopo Utara (0, -62)",
					"",
					g_pos
				)
			return _make_obj(
				"ch6_exit_pendopo",
				"Gerbang Pendopo Inti (Utara)",
				"[Rawa Paku Bumi] SEGEL TERBUKA! Terobos Gerbang Pendopo Inti sekarang!",
				"Kedua Arca Dwarapala sudah sejajar dan segel Gerbang Utara runtuh! Lari masuk ke Jantung Wono Peteng (Chapter 7) sekarang!",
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
				var boss_hint_detail: String = "Penunggu Wono Peteng telah tumbang! Nyalakan sisa Lentera Penanda Arah (Barat Daya, Tenggara, Utara) untuk membuka Altar Segel." if ch7_boss_defeated else "Wujud Asli Penunggu Wono Peteng berpatroli di sekitar pendopo. Nyalakan ketiga Lentera Penanda Arah (Barat Daya, Tenggara, Utara). Sorot dengan senter dari jarak dekat untuk menghentikannya sesaat, lalu serang sebelum ia sempat pulih kembali."
				return _make_obj(
					"ch7_lanterns",
					l_names7[l_idx7],
					"[Jantung Wono Peteng] " + boss_hint_short,
					boss_hint_detail,
					l_names7[l_idx7],
					"",
					l_pos7[l_idx7]
				)
			if get_ch7_subzone_done_count() < 3 and not ch7_gong_struck:
				var ch7_sub_done: int = get_ch7_subzone_done_count()
				if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.AKAR_BERINGIN:
					if not ch7_akar_done:
						return _make_obj(
							"ch7_akar_prasasti_note",
							"Ukiran Akar Silsilah Wono Peteng",
							"[Akar Beringin] Baca Ukiran Akar Silsilah Wono Peteng (%d/3 ritual)." % ch7_sub_done,
							"Susuri Lorong Akar Beringin Purba hingga ruang akar inti dan baca ukiran silsilah yang mengikat kekuatan Sang Penunggu.",
							"Ruang Akar Beringin (0, -26.2)",
							"",
							Vector2(0.0, -26.2)
						)
					return _make_obj(
						"ch7_return_hub_from_akar",
						"Gerbang Kembali ke Inti Wono Peteng",
						"[Akar Beringin] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % ch7_sub_done,
						"Ukiran Akar Purba sudah dicatat. Kembali ke gerbang selatan menuju arena Pendopo Inti.",
						"Gerbang Selatan Akar Beringin",
						"",
						Vector2(0.0, 62.0)
					)
				if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.BALE_GAMELAN:
					if not ch7_gamelan_done:
						return _make_obj(
							"ch7_gamelan_gong_inspect",
							"Gong Keramat & Kidung Tolak Bala",
							"[Bale Gamelan] Periksa Gong Keramat & Kidung Tolak Bala (%d/3 ritual)." % ch7_sub_done,
							"Masuki Bale Gamelan kuno dan pelajari Kidung Tolak Bala untuk mengetahui resonansi Gong Perunggu Pendopo.",
							"Bale Gamelan Keramat (0, -23.6)",
							"",
							Vector2(0.0, -23.6)
						)
					return _make_obj(
						"ch7_return_hub_from_gamelan",
						"Gerbang Kembali ke Inti Wono Peteng",
						"[Bale Gamelan] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % ch7_sub_done,
						"Kidung Tolak Bala sudah dicatat. Kembali ke gerbang selatan menuju arena Pendopo Inti.",
						"Gerbang Selatan Bale Gamelan",
						"",
						Vector2(0.0, 62.0)
					)
				if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.PETILASAN_SESEPUH:
					if not ch7_petilasan_done:
						return _make_obj(
							"ch7_petilasan_wasiat_1966",
							"Wasiat Sesepuh Kalirejo 1966",
							"[Petilasan Sesepuh] Baca Wasiat Sesepuh Kalirejo 1966 (%d/3 ritual)." % ch7_sub_done,
							"Naiki undakan batu menuju Petilasan Sesepuh 1966 dan baca wasiat terakhir tentang segel altar dan kemenyan.",
							"Altar Petilasan Sesepuh (0, -26.1)",
							"",
							Vector2(0.0, -26.1)
						)
					return _make_obj(
						"ch7_return_hub_from_petilasan",
						"Gerbang Kembali ke Inti Wono Peteng",
						"[Petilasan Sesepuh] Petunjuk didapat (%d/3)! Kembali ke Pendopo Inti." % ch7_sub_done,
						"Wasiat Sesepuh 1966 sudah dicatat. Kembali ke gerbang selatan menuju arena Pendopo Inti.",
						"Gerbang Selatan Petilasan Sesepuh",
						"",
						Vector2(0.0, 62.0)
					)
				var next_ch7_sub_id: String = "ch7_enter_akar"
				var next_ch7_sub_title: String = "Celah Lorong Akar Beringin (Timur)"
				var next_ch7_sub_pos: Vector2 = Vector2(32.0, 6.0)
				var next_ch7_sub_loc: String = "Celah Timur Pendopo (32, 6)"
				var next_ch7_sub_detail: String = "Sebelum menabuh Gong Perunggu Pendopo, selidiki 3 sub-zona Inti Wono Peteng: Lorong Akar Beringin (Timur), Bale Gamelan (Barat), dan Petilasan Sesepuh 1966 (Barat Laut)."
				if ch7_akar_done and not ch7_gamelan_done:
					next_ch7_sub_id = "ch7_enter_gamelan"
					next_ch7_sub_title = "Celah Bale Gamelan & Gong (Barat)"
					next_ch7_sub_pos = Vector2(-32.0, 6.0)
					next_ch7_sub_loc = "Celah Barat Pendopo (-32, 6)"
					next_ch7_sub_detail = "Ukiran Akar Purba sudah dicatat. Sekarang pelajari Kidung Tolak Bala di Bale Gamelan & Gong Keramat (Barat)."
				elif ch7_akar_done and ch7_gamelan_done and not ch7_petilasan_done:
					next_ch7_sub_id = "ch7_enter_petilasan"
					next_ch7_sub_title = "Undakan Petilasan Sesepuh (Barat Laut)"
					next_ch7_sub_pos = Vector2(-24.0, -24.0)
					next_ch7_sub_loc = "Undakan Barat Laut (-24, -24)"
					next_ch7_sub_detail = "Tinggal satu petunjuk lagi: baca Wasiat Sesepuh Kalirejo 1966 di Petilasan Sesepuh (Barat Laut)."
				return _make_obj(
					next_ch7_sub_id,
					next_ch7_sub_title,
					"[Inti Wono Peteng] Selidiki 3 sub-zona sekitar pendopo (%d/3)." % ch7_sub_done,
					next_ch7_sub_detail,
					next_ch7_sub_loc,
					"",
					next_ch7_sub_pos
				)
			if GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB:
				return _make_obj(
					"ch7_return_hub_final",
					"Gerbang Kembali ke Inti Wono Peteng",
					"[Klimaks] 3/3 petunjuk ritual terkumpul! Kembali ke Pendopo Inti.",
					"Semua petunjuk dari tiga sub-zona Inti Wono Peteng sudah lengkap. Kembali ke arena utama untuk menabuh Gong Perunggu Pendopo.",
					"Gerbang Selatan Kembali ke Pendopo",
					"",
					Vector2(0.0, 62.0)
				)
			if not ch7_gong_struck:
				return _make_obj(
					"ch7_ritual_gong",
					"Gong Perunggu Pendopo",
					"[Klimaks] 3 Lentera & 3 ritual aktif! Tabuh Gong Perunggu di sudut Pendopo untuk meruntuhkan perisai Altar!",
					"Ketiga Lentera Penanda Arah dan 3 petunjuk sub-zona sudah lengkap. Naik ke Pendopo Segel Inti dan tabuh Gong Perunggu kuno di sisi barat laut untuk meruntuhkan perisai resonansi Altar Segel.",
					"Gong Perunggu Pendopo (-4.6, -4.35)",
					"",
					Vector2(-4.6, -4.35)
				)
			if not is_ch7_cauldrons_lit():
				var c_pos7: Vector2 = Vector2(-3.55, -1.55) if not ch7_cauldron_left_lit else Vector2(3.55, -1.55)
				var c_done7: int = (1 if ch7_cauldron_left_lit else 0) + (1 if ch7_cauldron_right_lit else 0)
				return _make_obj(
					"ch7_cauldrons",
					"Kuali Pedupaan Kemenyan (%d/2)" % c_done7,
					"[Klimaks] Nyalakan kedua Kuali Pedupaan Kemenyan pengapit Altar (%d/2)!" % c_done7,
					"Perisai Altar sudah runtuh oleh dentuman Gong! Nyalakan kedua Kuali Pedupaan Kemenyan di kiri dan kanan Altar Segel untuk membuka Keputusan Final.",
					"Pendopo Segel Inti (pengapit Altar)",
					"",
					c_pos7
				)
			return _make_obj(
				"ch7_seal_altar",
				"Altar Segel Inti",
				"[Klimaks] Ritual Pendopo lengkap! Tebas / aktifkan Altar Segel untuk Keputusan Final!",
				"Ketiga Lentera, Gong Perunggu, dan kedua Kuali Kemenyan telah selaras! Tebas dengan Kapak atau aktifkan Altar Segel untuk menentukan akhir Wono Peteng.",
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
				"Buka Peta Dukuh Sela di menu Arsip Foto HP bila perlu. Susuri jalur hutan pinus berliku ke utara hingga mencapai Jembatan Gantung kayu di atas Jurang Kabut, lalu seberangi pelan-pelan.",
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
				next_pos = Vector2(-14.2, 42.6)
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
		if not ch3_kentongan_signal_done:
			return _make_obj(
				"ch3_kentongan",
				"Gardu Ronda (Sandi Kentongan)",
				"[Dukuh Sela] Bunyikan Sandi Aman Warga di Kentongan Gardu Ronda (%d/3 ketukan)." % ch3_kentongan_strikes,
				"Terdengar tangisan samar dari Langgar Tua, tetapi penghuninya takut keluar. Dari Buku Daftar Warga tertulis Sandi Aman Warga: pukul Kentongan di Gardu Ronda 3 kali agar warga yang bersembunyi berani muncul.",
				"Gardu Ronda Miring (Selatan)",
				"",
				Vector2(-7.5, 60.5)
			)
		if not ch3_talked_sari:
			return _make_obj(
				"ch3_talk_sari",
				"Langgar Tua (Barat)",
				"[Dukuh Sela] Sandi kentongan terjawab! Temui warga yang keluar di Langgar Tua.",
				"Setelah 3 ketukan sandi aman, pintu belakang Langgar Tua terdengar dibuka pelan. Dekati serambi Langgar Tua di barat desa untuk menemui Sari.",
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
		if get_ch3_subzone_done_count() < 3:
			var sub_done: int = get_ch3_subzone_done_count()
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.LADANG_TEMBAKAU:
				if not ch3_ladang_done:
					return _make_obj(
						"ch3_ladang_log_pengungsi",
						"Los Pengeringan Tembakau",
						"[Ladang] Cari Catatan Pengungsi di dalam Los Pengeringan (%d/3 bukti)." % sub_done,
						"Masuk ke Los Pengeringan Tembakau dan periksa catatan terakhir para warga yang mengungsi saat kabut turun.",
						"Dalam Los Pengeringan Tembakau (0, -31.2)",
						"",
						Vector2(0.0, -31.2)
					)
				return _make_obj(
					"ch3_return_hub_from_ladang",
					"Gerbang Kembali ke Dukuh Sela",
					"[Ladang] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % sub_done,
					"Catatan Pengungsi sudah diamankan. Kembali ke gerbang selatan untuk menuju sub-zona Dukuh Sela berikutnya.",
					"Gerbang Selatan Ladang",
					"",
					Vector2(0.0, 61.2)
				)
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.PEMAKAMAN_SENDANG:
				if not ch3_sendang_done:
					return _make_obj(
						"ch3_sendang_prasasti",
						"Prasasti Sendang Keramat",
						"[Sendang] Periksa Prasasti 1966 di tepi Sendang Keramat (%d/3 bukti)." % sub_done,
						"Susuri jalur pemakaman tua menuju Sendang Keramat dan baca ukiran batu Prasasti 1966.",
						"Batu Prasasti Sendang (0, -27.2)",
						"",
						Vector2(0.0, -27.2)
					)
				return _make_obj(
					"ch3_return_hub_from_sendang",
					"Gerbang Kembali ke Dukuh Sela",
					"[Sendang] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % sub_done,
					"Prasasti 1966 sudah dicatat. Kembali ke gerbang selatan untuk menuju sub-zona Dukuh Sela berikutnya.",
					"Gerbang Selatan Sendang",
					"",
					Vector2(0.0, 61.2)
				)
			if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN:
				if not ch3_lereng_done:
					return _make_obj(
						"ch3_pos_hendra_memo",
						"Pos Ronda Lereng Selatan",
						"[Pos Lereng] Ambil Surat Perintah Pak Hendra di Pos Ronda (%d/3 bukti)." % sub_done,
						"Periksa meja dalam Pos Ronda Lereng Selatan untuk mengambil bukti perintah penutupan akses Dukuh Sela.",
						"Dalam Pos Ronda Lereng (-6.8, -24.4)",
						"",
						Vector2(-6.8, -24.4)
					)
				return _make_obj(
					"ch3_return_hub_from_lereng",
					"Gerbang Kembali ke Dukuh Sela",
					"[Pos Lereng] Bukti didapat (%d/3)! Kembali ke Alun-Alun Dukuh Sela." % sub_done,
					"Surat perintah Pak Hendra sudah di tanganmu. Kembali ke gerbang selatan menuju Alun-Alun Dukuh Sela.",
					"Gerbang Selatan Pos Lereng",
					"",
					Vector2(0.0, 61.2)
				)
			var next_sub_title: String = "Gerbang Ladang Tembakau (Barat)"
			var next_sub_id: String = "ch3_enter_ladang"
			var next_sub_pos: Vector2 = Vector2(-52.0, 17.5)
			var next_sub_loc: String = "Gerbang Barat Dukuh Sela"
			var next_sub_detail: String = "Jaka meminta bukti lengkap sebelum membuka Peti Arsip Kades. Kunjungi Ladang Tembakau (Barat), Pemakaman & Sendang (Timur), serta Pos Lereng (Selatan)."
			if ch3_ladang_done and not ch3_sendang_done:
				next_sub_title = "Gerbang Pemakaman & Sendang (Timur)"
				next_sub_id = "ch3_enter_sendang"
				next_sub_pos = Vector2(50.0, 10.0)
				next_sub_loc = "Gerbang Timur Dukuh Sela"
				next_sub_detail = "Catatan pengungsi Ladang sudah ditemukan. Sekarang periksa Prasasti 1966 di Pemakaman Tua & Sendang Keramat (Timur)."
			elif ch3_ladang_done and ch3_sendang_done and not ch3_lereng_done:
				next_sub_title = "Gerbang Pos Lereng (Selatan)"
				next_sub_id = "ch3_enter_lereng"
				next_sub_pos = Vector2(22.0, 54.0)
				next_sub_loc = "Gerbang Tenggara Dukuh Sela"
				next_sub_detail = "Tinggal satu bukti lagi: cari Surat Perintah Pak Hendra di Jalan Lereng & Pos Ronda Selatan."
			return _make_obj(
				next_sub_id,
				next_sub_title,
				"[Dukuh Sela] Kumpulkan bukti 3 sub-zona sekitar desa (%d/3)." % sub_done,
				next_sub_detail,
				next_sub_loc,
				"",
				next_sub_pos
			)
		if not ch3_kades_box_opened:
			if GameManager.ch3_sub_zone != GameManager.Ch3SubZone.DUKUH_SELA_HUB:
				return _make_obj(
					"ch3_return_hub_final",
					"Gerbang Kembali ke Dukuh Sela",
					"[Dukuh Sela] 3/3 bukti terkumpul! Kembali ke Balai Desa Tua.",
					"Semua bukti dari tiga sub-zona sudah lengkap. Kembali ke Alun-Alun Dukuh Sela untuk membuka Peti Arsip Kades.",
					"Gerbang Kembali ke Dukuh Sela",
					"",
					Vector2(0.0, 61.2)
				)
			return _make_obj(
				"ch3_kades_lockbox",
				"Peti Arsip Kades (Balai Desa)",
				"[Dukuh Sela] Pecahkan kode gembok Peti Arsip Kades di Balai Desa Tua.",
				"Semua bukti sub-zona lengkap! Gabungkan jumlah nama yang dicoret di Buku Daftar + kode waktu 18:15 dari Prasasti Sendang untuk membuka Peti Arsip Kades.",
				"Balai Desa Tua (tengah desa)",
				"",
				Vector2(-0.15, 2.45)
			)
		if not ch3_confronted_darma:
			return _make_obj(
				"ch3_confront_darma",
				"Pak Darma (Gerbang Segel Utara)",
				"[Dukuh Sela] Bawa bukti Kontrak 1966 ke Gerbang Segel Utara & hadapi Pak Darma!",
				"Salinan Kontrak 1966 dan bukti tanda tangan Pak Hendra sudah di tanganmu. Berjalanlah ke Gerbang Segel Utara yang berkabut pekat untuk menghadapi Pak Darma.",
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
				"[Hari 1] Buka HP Bima (ikon berkedip) - cek Peta GPS, Equipment & Galeri (%d/2)." % mini(ch1_phone_tutorial_apps.size(), 2),
				"Sebelum mulai bertugas di hutan, ketuk ikon HP yang berkedip di pojok kanan atas untuk mengenal Peta GPS, Equipment perlengkapan, dan Galeri investigasi Bima.",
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
				"[Hari 2] Cek pinggir jalan aspal selatan - pesan kurir logistik masuk: paket suplai sudah diturunkan.",
				"Pesan singkat dari kurir logistik baru saja masuk ke HP: kardus paket suplai sudah diletakkan di tepi jalan aspal KM 14 selatan.",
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
		if not ch1_day3_forest_patrol_done and not ch1_day3_slept:
			return _make_obj(
				"day3_forest_patrol",
				"Gerbang Hutan Larangan (Utara)",
				"[Hari 3] Patroli siang Hutan Larangan: cek 3 patok batas bioma (%d/3)." % ch1_day3_biome_patoks.size(),
				"Mumpung masih siang cerah dan kabut belum turun, masuk lewat Gerbang Utara untuk mengecek 3 Patok Batas Sektor di Jurang Akar, Rawa Kabut, dan Rimba Pembalak.",
				"Gerbang Utara (-Z, 76 m dari pos)",
				"",
				Vector2(0.0, -76.5)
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
				"Patroli siang 3 patok Hutan Larangan beres dan bekal hutan sudah terkumpul! Bersihkan 2 batang kayu baru yang jatuh menghalangi jalur selatan pos dengan Kapak.",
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
					"Warung Desa Kalirejo",
					"[Hari 4] Hampiri Warung Pak Slamet untuk mencari busi genset cadangan.",
					"Kamu sudah tiba di Desa Kalirejo. Hampiri Warung Pak Slamet di seberang halte untuk menanyakan stok busi cadangan genset.",
					"Warung Desa Kalirejo (seberang selatan jalan raya)",
					"",
					Vector2(-1.5, 36.8)
				)
			return _make_obj(
				"ch1_bus_to_desa",
				"Halte Bus Sektor IV KM 14",
				"[Hari 4] Jalan ke Halte KM 14 & naik bus ke Warung Desa Kalirejo cari busi genset.",
				"Busi cadangan genset habis. Mumpung masih siang, jalan ke Halte Sektor IV di pinggir jalan aspal selatan dan naik bus antar-desa ke Desa Kalirejo.",
				"Halte Sektor IV (jalan aspal selatan)",
				"",
				Vector2(-2.2, 58.0)
			)
		if not ch1_day4_returned_post and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_busi_collected:
			var v_cnt: int = get_day4_village_clue_count()
			if not bool(ch1_day4_village_clues.get("sumur", false)):
				return _make_obj(
					"kalirejo_quest_sumur",
					"Ibu Warga di Sumur Kampung",
					"[Hari 4] Cari busi genset bersama Jaka & Sari (%d/3): Tanya ibu di Sumur Kampung." % v_cnt,
					"Stok busi warung kosong. Masuk ke gang warga bersama Jaka & Sari, lalu tanya ibu di sumur komunal di mana petani pompa air berada.",
					"Sumur Kampung (tengah gang Desa Kalirejo)",
					"",
					Vector2(TerrainBuilder.kalirejo_gang_x(78.0) - 3.5, 78.0)
				)
			if not bool(ch1_day4_village_clues.get("lincak", false)):
				return _make_obj(
					"kalirejo_quest_lincak",
					"Mbah di Lincak Teras",
					"[Hari 4] Cari busi genset bersama Jaka & Sari (%d/3): Tanya Mbah di Lincak Teras." % v_cnt,
					"Petani pompa air baru saja lewat dan mengobrol dengan Mbah di lincak teras. Lanjutkan jalan bersama Jaka & Sari untuk menanyakan arahnya.",
					"Lincak Teras (sisi timur gang Desa Kalirejo)",
					"",
					Vector2(TerrainBuilder.kalirejo_gang_x(84.5) + 4.0, 84.5)
				)
			return _make_obj(
				"kalirejo_quest_sawah",
				"Petani Pompa Air (Pematang Sawah)",
				"[Hari 4] Cari busi genset bersama Jaka & Sari (%d/3): Ambil busi dari petani sawah." % v_cnt,
				"Petani pompa air sudah turun ke pematang sawah belakang kampung. Jalan sampai ujung selatan gang bersama Jaka & Sari untuk mendapatkan busi genset cadangan.",
				"Pematang & Saung Sawah (ujung selatan Desa Kalirejo)",
				"",
				Vector2(TerrainBuilder.kalirejo_gang_x(140.0) + sin((148.5 - 140.0) * 0.085) * 1.45 + 1.05, 148.5)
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
					Vector2(1.45, 7.2)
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
				"Foto 1996 & memo di balik figura Pak Darma membuktikan Pak Hendra berbohong! Kamu bisa sempatkan titip pesan untuk Jaka & Sari lewat Pak Slamet di Warung seberang selatan, lalu naik bus pulang ke Pos Sektor IV dari halte.",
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
		if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			if not ch1_day6_kalirejo_checked:
				return _make_obj(
					"day6_trail_enter_kalirejo",
					"Pintu Pematang Sawah Kalirejo",
					"[Hari 6] Susuri jalur setapak hutan turun lembah kali dan naik punggung bukit menuju Desa Kalirejo.",
					"Ikuti patok-patok kayu jalur setapak gunung ke arah selatan. Lewati jembatan kayu lembah kali dan punggung bukit untuk tembus di pematang sawah Desa Kalirejo.",
					"Ujung selatan Jalur Setapak Kalirejo",
					"",
					Vector2(TerrainBuilder.ch1_mountain_trail_x(87.5), 87.5)
				)
			return _make_obj(
				"day6_trail_return_post",
				"Jalur Naik ke Pos Sektor IV",
				"[Hari 6] Susuri jalur setapak hutan mendaki kembali ke Pos Sektor IV.",
				"Ikuti patok kayu jalur setapak ke arah utara melewati punggung bukit dan jembatan lembah kali untuk kembali ke Pos Sektor IV.",
				"Ujung utara Jalur Setapak Kalirejo",
				"",
				Vector2(TerrainBuilder.ch1_mountain_trail_x(-87.5), -87.5)
			)
		if not ch1_day6_kalirejo_visited:
			return _make_obj(
				"day6_walk_to_kalirejo",
				"Jalur Setapak Pintas Hutan",
				"[Hari 6] Jalan aspal buntu! Jalan kaki menyusuri jalur setapak kiri belakang pos untuk memotong ke Desa Kalirejo.",
				"Pohon tumbang menutup jalan raya total. Cari tanda kecil jalur setapak di sebelah kiri belakang Pos Sektor IV (sebelum Gerbang Hutan Larangan) untuk memotong jalan ke pematang sawah Desa Kalirejo.",
				"Hutan kiri belakang Pos Sektor IV",
				"",
				Vector2(-46.0, TerrainBuilder.ch1_shortcut_z(-46.0))
			)
		if not ch1_day6_kalirejo_checked:
			var h_cnt: int = ch1_day6_houses_checked.size()
			var next_hz: float = 116.0 if not ch1_day6_houses_checked.has("house_1") else (86.0 if not ch1_day6_houses_checked.has("house_2") else 60.0)
			var next_hx: float = TerrainBuilder.kalirejo_gang_x(next_hz) + (-4.2 if next_hz != 86.0 else 4.2)
			return _make_obj(
				"day6_check_houses",
				"Rumah Warga Desa Kalirejo (%d/2)" % mini(h_cnt, 2),
				"[Hari 6] Desa Kalirejo mendadak sunyi! Susuri pematang sawah masuk gang dan ketuk rumah-rumah warga (%d/2)." % mini(h_cnt, 2),
				"Kamu tembus di pematang sawah kaki Gunung Sela. Suasana Desa Kalirejo mencekam dan sepi. Datangi dan ketuk pintu rumah warga di sepanjang gang kampung untuk mencari tahu apa yang terjadi.",
				"Gang Kampung Desa Kalirejo",
				"",
				Vector2(next_hx, next_hz)
			)
		if not ch1_day6_returned_post:
			var ret_x6: float = TerrainBuilder.kalirejo_gang_x(140.0) + sin((190.5 - 140.0) * 0.085) * 1.45
			return _make_obj(
				"day6_return_post_shortcut",
				"Jalur Setapak Kaki Gunung Sela",
				"[Hari 6] Warga mengunci pintu ketakutan! Kembali ke Pos Sektor IV lewat jalur setapak di ujung sawah.",
				"Seluruh warga Kalirejo mengunci diri di dalam rumah karena kabut dingin Gunung Sela. Kembali ke ujung selatan pematang sawah untuk memotong jalan pulang ke Pos Sektor IV.",
				"Ujung selatan pematang sawah (Tugu Batas)",
				"",
				Vector2(ret_x6, 189.8)
			)
		if not ch1_day3_supplies_packed:
			return _make_obj(
				"day3_supplies",
				"Bekal Darurat Dapur",
				"[Hari 6] Tidak ada bantuan dari desa! Kumpulkan bekal darurat (air, herbal & resin) di dapur.",
				"Warga Kalirejo mengunci rumah dan jalan raya buntu total. Segera kembali ke dapur pos untuk mengemas logistik darurat.",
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
	if GameManager.ch2_day_patrol_mode:
		var p_cnt: int = ch1_day3_biome_patoks.size()
		if p_cnt >= 3:
			if GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST:
				return _make_obj(
					"day3_patrol_back_fork",
					"Gerbang Selatan Bioma",
					"[Patroli Siang] Semua 3 patok batas selesai dicek! Kembali ke Persimpangan Hutan.",
					"Ketiga patok batas bioma sudah dicatat. Berjalanlah ke Gerbang Selatan untuk kembali ke persimpangan utama.",
					"Gerbang Selatan (-Z)",
					"",
					Vector2(0.0, -113.4)
				)
			return _make_obj(
				"day3_patrol_return_post",
				"Gerbang Pulang ke Pos Sektor IV",
				"[Patroli Siang] Patroli 3 bioma selesai (3/3)! Pulang ke Pos Sektor IV lewat Gerbang Selatan.",
				"Semua 3 patok batas Hutan Larangan sudah diperiksa di siang hari. Keluar melalui Gerbang Selatan untuk kembali ke Pos Sektor IV.",
				"Gerbang Batas Hutan Larangan (-Z)",
				"",
				Vector2(0.0, -113.4)
			)
		if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
			var next_dir_lbl: String = "Kanan: Jurang Akar"
			var next_dir_pos: Vector2 = Vector2(-24.0, 74.0)
			if not ch1_day3_biome_patoks.has("jurang"):
				next_dir_lbl = "Kanan: Jurang Akar"
				next_dir_pos = Vector2(-24.0, 74.0)
			elif not ch1_day3_biome_patoks.has("rawa"):
				next_dir_lbl = "Lurus: Rawa Kabut"
				next_dir_pos = Vector2(0.0, 84.0)
			else:
				next_dir_lbl = "Kiri: Rimba Pembalak"
				next_dir_pos = Vector2(24.0, 74.0)
			return _make_obj(
				"day3_patrol_fork",
				"Pertigaan Hutan (%s)" % next_dir_lbl,
				"[Patroli Siang] Cek 3 Patok Batas Hutan Larangan (%d/3) - %s." % [p_cnt, next_dir_lbl],
				"Ikuti papan penunjuk di pertigaan hutan untuk mengecek patok batas sektor di Jurang Akar (Kanan), Rawa Kabut (Lurus), dan Rimba Pembalak (Kiri).",
				"Pertigaan Hutan Larangan (+Z)",
				"",
				next_dir_pos
			)
		if GameManager.ch2_zone == GameManager.ForestZone.JURANG_AKAR and not ch1_day3_biome_patoks.has("jurang"):
			return _make_obj(
				"day3_patok_jurang",
				"Patok Sektor IV-A (Jurang Akar)",
				"[Patroli Siang] Periksa Patok Batas Sektor IV-A di Jurang Akar (%d/3)." % p_cnt,
				"Susuri jalur Jurang Akar dan periksa kondisi Patok Batas Sektor IV-A di tepi jalur.",
				"Tepi jalur Jurang Akar",
				"",
				Vector2(TerrainBuilder.ch2_trail_x(26.0) + 2.4, 26.0)
			)
		if GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT and not ch1_day3_biome_patoks.has("rawa"):
			return _make_obj(
				"day3_patok_rawa",
				"Patok Sektor IV-B (Rawa Kabut)",
				"[Patroli Siang] Periksa Patok Batas Sektor IV-B di Rawa Kabut (%d/3)." % p_cnt,
				"Susuri jalur Rawa Kabut dan periksa kondisi Patok Batas Sektor IV-B di tepi rawa.",
				"Tepi jalur Rawa Kabut",
				"",
				Vector2(TerrainBuilder.ch2_trail_x(28.0) - 2.4, 28.0)
			)
		if GameManager.ch2_zone == GameManager.ForestZone.RIMBA_PEMBALAK and not ch1_day3_biome_patoks.has("rimba"):
			return _make_obj(
				"day3_patok_rimba",
				"Patok Sektor IV-C (Rimba Pembalak)",
				"[Patroli Siang] Periksa Patok Batas Sektor IV-C di Rimba Pembalak (%d/3)." % p_cnt,
				"Susuri jalur Rimba Pembalak dan periksa kondisi Patok Batas Sektor IV-C di tepi hutan.",
				"Tepi jalur Rimba Pembalak",
				"",
				Vector2(TerrainBuilder.ch2_trail_x(18.0) + 2.6, 18.0)
			)
		return _make_obj(
			"day3_patrol_next_biome",
			"Gerbang Selatan Bioma",
			"[Patroli Siang] Patok bioma ini beres (%d/3)! Kembali ke Pertigaan untuk cek bioma lain." % p_cnt,
			"Kembali ke Gerbang Selatan bioma ini untuk masuk ke cabang bioma berikutnya dari Pertigaan Hutan Larangan.",
			"Gerbang Selatan (-Z)",
			"",
			Vector2(0.0, -113.4)
		)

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
			"Buku Log & Petunjuk Terakhir Pak Darma ditemukan! Tetap SNEAK di dalam gua, lalu susuri lorong KANAN (bertanda lentera pecah & kain merah) menuju celah keluar ke Dukuh Sela.",
			"Gerbang Selatan menuju Jalur Jurang Kabut",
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
			var ch4_clue_count: int = (1 if ch4_clue_depot_log else 0) + (1 if ch4_clue_carriage_note else 0)
			return [
				{"text": "Babak 1: Koordinasi dengan Sari, Jaka & Pak Darma (%d/3)" % get_ch4_briefing_count(), "done": is_ch4_briefing_done()},
				{"text": "Babak 2: Periksa mobil dinas terperosok (Peta 3 Patok & Kaset 1996)", "done": ch4_car_inspected},
				{"text": "Babak 3: Kumpulkan petunjuk sandi wesel (Depo & Gerbong #1: %d/2)" % ch4_clue_count, "done": ch4_clue_count >= 2 or ch4_signal_unlocked},
				{"text": "Babak 4: Investigasi 3 sub-zona Stasiun Loko (%d/3)" % get_ch4_subzone_done_count(), "done": get_ch4_subzone_done_count() >= 3 or ch4_signal_unlocked},
				{"text": "Babak 5: Buka sandi panel & tarik tuas pemindah jalur rel", "done": ch4_lever_pulled},
				{"text": "Babak 6: Ambil Kunci Rem Lori (Gerbong #2) & dobrak terowongan (%d/3)" % ch4_lorry_stage, "done": ch4_lorry_stage >= 3},
				{"text": "Babak 7: Masuki terowongan menuju Pos Induk Kehutanan (Ch 5)", "done": false},
			]
		GameManager.ChapterId.CHAPTER_5:
			var ch5_clue_count: int = (1 if ch5_clue_lobby_ledger else 0) + (1 if ch5_clue_radio_log else 0)
			return [
				{"text": "Babak 1: Temukan Pak Hendra di Ruang Radio Pusat", "done": ch5_hendra_confessed},
				{"text": "Babak 2: Ambil Kunci Ruang Arsip di Ruang Rapat Lama", "done": ch5_archive_key_found},
				{"text": "Babak 3: Kumpulkan petunjuk sandi brankas (Lobi & Radio: %d/2)" % ch5_clue_count, "done": ch5_clue_count >= 2 or ch5_safe_unlocked},
				{"text": "Babak 4: Investigasi 3 sub-zona kompleks Pos Induk (%d/3)" % get_ch5_subzone_done_count(), "done": get_ch5_subzone_done_count() >= 3 or ch5_safe_unlocked},
				{"text": "Babak 5: Buka Brankas Ruang Arsip & baca Berkas 1966", "done": GameManager.ch5_archive_1966_found},
				{"text": "Babak 6: Hadapi Blackout, temui Pak Hendra & aktifkan Sekring Gudang", "done": ch5_pendopo_key_received and ch5_breaker_restored},
				{"text": "Babak 7: Buka Gerbang Utara menuju Rawa Paku Bumi (Ch 6)", "done": false},
			]
		GameManager.ChapterId.CHAPTER_6:
			return [
				{"text": "Babak 1: Selidiki jejak Regu Polhut 1996 di Kamp Dermaga", "done": ch6_clue_camp_1996},
				{"text": "Babak 2: Investigasi 3 sub-zona Rawa Paku Bumi (%d/3)" % get_ch6_subzone_done_count(), "done": get_ch6_subzone_done_count() >= 3 or get_ch6_patok_done_count() > 0},
				{"text": "Babak 3: Nyalakan Angklo Bara & proses Patok Barat (Beringin Tua)", "done": not ch6_patok_states[0].is_empty()},
				{"text": "Babak 4: Nyalakan Angklo Bara & proses Patok Tengah (Sumur Darah)", "done": not ch6_patok_states[1].is_empty()},
				{"text": "Babak 5: Nyalakan Angklo Bara & proses Patok Timur (Batu Altar)", "done": not ch6_patok_states[2].is_empty()},
				{"text": "Babak 6: Putar 2 Arca Dwarapala Gerbang Utara (%d/2) & masuk Pendopo (Ch 7)" % ((1 if ch6_guardian_left_aligned else 0) + (1 if ch6_guardian_right_aligned else 0)), "done": is_ch6_guardians_aligned()},
			]
		GameManager.ChapterId.CHAPTER_7:
			return [
				{"text": "Babak 1: Nyalakan 3 Lentera Penanda Arah (%d/3)" % get_ch7_lantern_count(), "done": is_ch7_lanterns_done()},
				{"text": "Babak 2: Selidiki 3 sub-zona Inti Wono Peteng (%d/3)" % get_ch7_subzone_done_count(), "done": get_ch7_subzone_done_count() >= 3 or ch7_gong_struck},
				{"text": "Babak 3: Tabuh Gong Perunggu Pendopo untuk meruntuhkan perisai Altar", "done": ch7_gong_struck},
				{"text": "Babak 4: Nyalakan 2 Kuali Pedupaan Kemenyan pengapit Altar (%d/2)" % ((1 if ch7_cauldron_left_lit else 0) + (1 if ch7_cauldron_right_lit else 0)), "done": is_ch7_cauldrons_lit()},
				{"text": "Babak 5: Aktifkan / Tebas Altar Segel Inti & Tentukan Akhir Wono Peteng", "done": GameManager.state == GameManager.GameState.ENDING},
			]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		return [
			{"text": "Susuri hutan berliku & seberangi Jembatan Gantung Jurang Kabut", "done": ch2b_hendra_ht_done},
			{"text": "Tiba di Gapura Batu Desa Kosong Dukuh Sela", "done": false},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		return [
			{"text": "Babak 1: Kumpulkan petunjuk awal di desa kosong (%d/3)" % get_ch3_clue_count(), "done": is_ch3_clues_done()},
			{"text": "Babak 2: Bunyikan Sandi Aman Warga (3 ketukan kentongan Gardu Ronda)", "done": ch3_kentongan_signal_done},
			{"text": "Babak 3: Temui Sari yang keluar dari persembunyian di Langgar Tua", "done": ch3_talked_sari},
			{"text": "Babak 4: Temui Jaka yang terluka di dekat Gudang Kayu Timur", "done": ch3_talked_jaka},
			{"text": "Babak 5: Kumpulkan bukti dari 3 sub-zona Dukuh Sela (%d/3)" % get_ch3_subzone_done_count(), "done": get_ch3_subzone_done_count() >= 3},
			{"text": "Babak 6: Buka Peti Arsip Kades di Balai Desa (kode 4 digit)", "done": ch3_kades_box_opened},
			{"text": "Babak 7: Hadapi Pak Darma di Gerbang Segel Utara dengan bukti 1966", "done": ch3_confronted_darma},
			{"text": "Babak 8: Hadapi Pak Hendra di Gerbang Selatan Dukuh Sela", "done": not GameManager.ch3_choice.is_empty()},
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
			{"text": "[H1] Kenali HP Bima (Peta GPS, Equipment & Galeri)", "done": ch1_phone_tutorial_done},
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
		var loc_txt: String = Loc.tr_story(str(item["text"]))
		if bool(item["done"]):
			visible.append({"text": loc_txt, "done": true, "active": false})
		else:
			visible.append({"text": loc_txt, "done": false, "active": true})
			break
	return visible


func get_completed_ratio() -> String:
	var items: Array[Dictionary] = get_quest_checklist()
	var done_count: int = 0
	for item: Dictionary in items:
		if bool(item["done"]):
			done_count += 1
	return "%d/%d" % [done_count, items.size()]


func is_quick_item_owned(item_id: String) -> bool:
	if item_id.is_empty():
		return false
	if item_id == "flashlight":
		return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1
	if item_id == "axe":
		return ch1_axe_collected or int(GameManager.current_chapter) >= 2 or GameManager.current_day >= 2 or GameManager.god_mode_enabled
	if item_id == "golok":
		return ch2_golok_collected or GameManager.god_mode_enabled
	if item_id == "kayu_sakti":
		return ch2_kayu_sakti_collected or GameManager.god_mode_enabled
	if item_id == "belati_karat":
		return ch2_belati_karat_collected or GameManager.god_mode_enabled
	if item_id == "handgun":
		return ch5_handgun_found
	return int(consumables.get(item_id, 0)) > 0


func _ensure_quick_slots_size() -> void:
	while quick_slots.size() < 5:
		quick_slots.append("")
	if quick_slots.size() > 5:
		quick_slots.resize(5)


func cleanup_quick_slots() -> void:
	_ensure_quick_slots_size()
	for i: int in range(5):
		var iid: String = quick_slots[i]
		if not iid.is_empty() and not is_quick_item_owned(iid):
			quick_slots[i] = ""


func auto_assign_quick_slot(item_id: String) -> void:
	if item_id.is_empty() or not is_quick_item_owned(item_id):
		return
	cleanup_quick_slots()
	if quick_slots.has(item_id):
		return
	for i: int in range(5):
		if quick_slots[i].is_empty():
			quick_slots[i] = item_id
			return


func set_quick_slot(slot_idx: int, item_id: String) -> void:
	_ensure_quick_slots_size()
	if slot_idx < 0 or slot_idx >= 5:
		return
	if item_id.is_empty():
		quick_slots[slot_idx] = ""
		inventory_updated.emit()
		return
	var prev_idx: int = quick_slots.find(item_id)
	if prev_idx == slot_idx:
		return
	if prev_idx >= 0:
		var displaced: String = quick_slots[slot_idx]
		quick_slots[prev_idx] = displaced
	quick_slots[slot_idx] = item_id
	inventory_updated.emit()


func clear_quick_slot(slot_idx: int) -> void:
	_ensure_quick_slots_size()
	if slot_idx < 0 or slot_idx >= 5:
		return
	quick_slots[slot_idx] = ""
	inventory_updated.emit()


func get_quick_slot_index(item_id: String) -> int:
	_ensure_quick_slots_size()
	return quick_slots.find(item_id)


func add_consumable(item_id: String, amount: int = 1) -> void:
	consumables[item_id] = int(consumables.get(item_id, 0)) + amount
	selected_consumable = item_id
	auto_assign_quick_slot(item_id)
	inventory_updated.emit()


const ALL_CONSUMABLE_KEYS: Array[String] = [
	"kopi_tubruk", "jamu_tolak", "battery_alkaline", "p3k_warung", "ransum_kaleng",
	"berry", "herb", "honey", "bamboo_water", "mushroom", "resin"
]


func cycle_consumable() -> void:
	var keys: Array[String] = ALL_CONSUMABLE_KEYS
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
	for key: String in ALL_CONSUMABLE_KEYS:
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
	cleanup_quick_slots()
	match selected_consumable:
		"berry":
			GameManager.heal_and_feed(5.0, 22.0, 15.0)
			GameManager.push_notification("Makan Berry Hutan", "Rasa manisnya cukup mengganjal perut dan menyegarkan napas.", 2.5)
		"herb":
			GameManager.heal_and_feed(28.0, 8.0, 20.0)
			GameManager.push_notification("Kunyah Herbal Hutan", "Daun herbal pahit mulai meredakan perih luka dan letih.", 2.5)
		"honey":
			GameManager.heal_and_feed(15.0, 35.0, 35.0)
			GameManager.push_notification("Minum Madu Liar", "Madu hutan hangat mengembalikan tenaga dan meredakan lapar.", 2.5)
		"bamboo_water":
			GameManager.heal_and_feed(10.0, 18.0, 45.0)
			GameManager.push_notification("Minum Air Bambu", "Air embun dingin menyegarkan tenggorokan dan memulihkan napas.", 2.5)
		"mushroom":
			GameManager.heal_and_feed(8.0, 26.0, 10.0)
			GameManager.push_notification("Makan Jamur Liar", "Jamur liar cukup mengganjal perut yang kosong.", 2.5)
		"resin":
			var resin_batt: float = 56.0 if has_upgrade("upg_powerbank") else 45.0
			GameManager.heal_and_feed(0.0, 0.0, 10.0, resin_batt)
			GameManager.push_notification("Olah Getah Pinus", "Getah pinus membantu memulihkan daya darurat senter.", 2.5)
		"kopi_tubruk":
			GameManager.heal_and_feed(4.0, 8.0, 40.0, 0.0, 0.22)
			GameManager.push_notification("Minum Kopi Tubruk", "Kopi hitam pekat mengembalikan fokus dan menenangkan detak jantung.", 2.8)
		"jamu_tolak":
			GameManager.heal_and_feed(38.0, 10.0, 28.0, 0.0, 0.18)
			GameManager.push_notification("Minum Jamu Bu Ratna", "Hangatnya ramuan Bu Ratna meredakan luka, letih, dan rasa gemetar.", 2.8)
		"battery_alkaline":
			var alk_batt: float = 82.0 if has_upgrade("upg_powerbank") else 65.0
			GameManager.heal_and_feed(0.0, 0.0, 5.0, alk_batt)
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.06)
			GameManager.push_notification("Ganti Baterai Alkaline", "Baterai baru terpasang, cahaya senter kembali terang.", 2.8)
		"p3k_warung":
			GameManager.heal_and_feed(70.0, 0.0, 15.0, 0.0, 0.08)
			GameManager.push_notification("Pakai Kotak P3K", "Luka dibalut perban steril, rasa nyeri jauh berkurang.", 2.8)
		"ransum_kaleng":
			GameManager.heal_and_feed(12.0, 55.0, 20.0)
			GameManager.push_notification("Makan Ransum Kaleng", "Perut kembali terisi penuh dan tenaga berangsur pulih.", 2.8)

	if int(consumables[selected_consumable]) <= 0:
		cycle_consumable()
	inventory_updated.emit()
	return true


func is_mushroom_harvested(spot_key: String) -> bool:
	return bool(harvested_mushrooms.get(spot_key, false))


func is_ch2_supply_taken(spot_key: String) -> bool:
	return bool(ch2_supplies_taken.get(spot_key, false))


func is_action_available(action_id: String) -> bool:
	if action_id.begins_with("ch2_attack_monster_"):
		return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2
	if action_id.begins_with("harvest_mushroom:"):
		return not is_mushroom_harvested(action_id.substr(17))
	if action_id.begins_with("ch2_supply:"):
		var sp_parts: PackedStringArray = action_id.split(":")
		if sp_parts.size() >= 3:
			return not is_ch2_supply_taken(sp_parts[1])
		return true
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
			"ch4_clue_depot_log":
				return ch4_chase_completed and not ch4_clue_depot_log
			"ch4_clue_carriage_note":
				return ch4_chase_completed and not ch4_clue_carriage_note
			"ch4_clue_brake_key":
				return ch4_chase_completed and not ch4_brake_key_taken
			"ch4_note_telegraph":
				return ch4_chase_completed and not ch4_note_telegraph_read
			"ch4_lever_switch":
				return is_ch4_briefing_done() and ch4_car_inspected and not ch4_lever_pulled
			"ch4_lorry_push":
				return ch4_lever_pulled and ch4_lorry_stage < 3
			"ch4_exit_tunnel":
				return ch4_lorry_stage >= 3
			"ch4_enter_gerbong", "ch4_enter_sinyal", "ch4_enter_bengkel":
				return ch4_chase_completed and GameManager.ch4_sub_zone == GameManager.Ch4SubZone.STASIUN_HUB
			"ch4_return_hub_from_gerbong":
				return GameManager.ch4_sub_zone == GameManager.Ch4SubZone.JALUR_GERBONG
			"ch4_return_hub_from_sinyal":
				return GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL
			"ch4_return_hub_from_bengkel":
				return GameManager.ch4_sub_zone == GameManager.Ch4SubZone.BENGKEL_LOKO
			"ch4_gerbong_manifest_log":
				return not ch4_gerbong_done
			"ch4_gerbong_supply_drum":
				return not ch4_gerbong_supply_taken
			"ch4_sinyal_telegraph_1996":
				return not ch4_sinyal_done
			"ch4_sinyal_hendra_case":
				return not ch4_sinyal_case_read
			"sub_barricade_ch4_sinyal":
				return GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL and not bool(subzone_barricades.get("ch4_sinyal", false))
			"sub_escape_ch4_sinyal":
				return GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL
			"ch4_bengkel_log_mekanik":
				return not ch4_bengkel_done
			"ch4_bengkel_med_crate":
				return not ch4_bengkel_med_taken
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		match action_id:
			"ch5_talk_hendra":
				return (not ch5_hendra_confessed) or (GameManager.ch5_archive_1966_found and not ch5_pendopo_key_received)
			"ch5_archive_key":
				return ch5_hendra_confessed and not ch5_archive_key_found
			"ch5_clue_lobby_ledger":
				return not ch5_clue_lobby_ledger
			"ch5_clue_radio_log":
				return not ch5_clue_radio_log
			"ch5_note_darma_photo":
				return ch5_archive_key_found and not ch5_note_darma_photo_read
			"ch5_archive_1966":
				return ch5_archive_key_found and not GameManager.ch5_archive_1966_found
			"ch5_choose_redeem_hendra", "ch5_choose_abandon_hendra":
				return GameManager.ch5_archive_1966_found and not ch5_pendopo_key_received
			"ch5_breaker_switch":
				return ch5_blackout_active and not ch5_breaker_restored
			"ch5_armory_locker":
				return not ch5_handgun_found
			"ch5_pickup_battery":
				return not ch5_battery_taken
			"ch5_pickup_medkit":
				return not ch5_medkit_taken
			"kalirejo_house_loot_rupiah", "kalirejo_house_loot_bandage", "kalirejo_house_loot_battery":
				return true
			"ch5_exit_north_gate":
				return ch5_pendopo_key_received
			"ch5_enter_genset", "ch5_enter_radio", "ch5_enter_garasi":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.POS_INDUK_HUB
			"ch5_return_hub_from_genset":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.RUMAH_GENSET
			"ch5_return_hub_from_radio":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.MENARA_RADIO
			"ch5_return_hub_from_garasi":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.GARASI_INSINERATOR
			"ch5_genset_wiring_log":
				return not ch5_genset_done
			"ch5_genset_battery_pack":
				return not ch5_genset_bat_taken
			"sub_barricade_ch5_genset":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.RUMAH_GENSET and not bool(subzone_barricades.get("ch5_genset", false))
			"sub_escape_ch5_genset":
				return GameManager.ch5_sub_zone == GameManager.Ch5SubZone.RUMAH_GENSET
			"ch5_radio_freq_log":
				return not ch5_radio_done
			"ch5_radio_supply_med":
				return not ch5_radio_med_taken
			"ch5_garasi_burned_dossier":
				return not ch5_garasi_done
			"ch5_garasi_service_kit":
				return not ch5_garasi_kit_taken
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		match action_id:
			"ch7_pickup_handgun_ammo":
				return ch5_handgun_found and not ch7_handgun_ammo_found
			"ch7_lantern_1":
				return not ch7_lanterns_lit[0]
			"ch7_lantern_2":
				return not ch7_lanterns_lit[1]
			"ch7_lantern_3":
				return not ch7_lanterns_lit[2]
			"ch7_clue_prasasti_1966":
				return not ch7_clue_prasasti_1966
			"ch7_clue_darma_diary":
				return not ch7_clue_darma_diary
			"ch7_note_sesajen_1966":
				return not ch7_note_sesajen_1966
			"ch7_ritual_gong":
				return is_ch7_lanterns_done() and not ch7_gong_struck
			"ch7_cauldron_left":
				return ch7_gong_struck and not ch7_cauldron_left_lit
			"ch7_cauldron_right":
				return ch7_gong_struck and not ch7_cauldron_right_lit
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
			"ch7_enter_akar", "ch7_enter_gamelan", "ch7_enter_petilasan":
				return GameManager.ch7_sub_zone == GameManager.Ch7SubZone.INTI_HUB
			"ch7_return_hub_from_akar":
				return GameManager.ch7_sub_zone == GameManager.Ch7SubZone.AKAR_BERINGIN
			"ch7_return_hub_from_gamelan":
				return GameManager.ch7_sub_zone == GameManager.Ch7SubZone.BALE_GAMELAN
			"ch7_return_hub_from_petilasan":
				return GameManager.ch7_sub_zone == GameManager.Ch7SubZone.PETILASAN_SESEPUH
			"ch7_akar_prasasti_note":
				return not ch7_akar_done
			"ch7_akar_herbal_satchel":
				return not ch7_akar_supply_taken
			"ch7_gamelan_gong_inspect":
				return not ch7_gamelan_done
			"ch7_gamelan_supply_box":
				return not ch7_gamelan_supply_taken
			"ch7_petilasan_wasiat_1966":
				return not ch7_petilasan_done
			"ch7_petilasan_field_pack":
				return not ch7_petilasan_supply_taken
			_:
				return false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
		match action_id:
			"ch6_clue_camp_1996":
				return not ch6_clue_camp_1996
			"ch6_clue_boat_1996":
				return not ch6_clue_boat_1996
			"ch6_note_bagus_dogtag":
				return not ch6_note_bagus_dogtag
			"ch6_brazier_1":
				return not ch6_braziers_lit[0]
			"ch6_brazier_2":
				return not ch6_braziers_lit[1]
			"ch6_brazier_3":
				return not ch6_braziers_lit[2]
			"ch6_patok_1":
				return ch6_patok_states[0].is_empty()
			"ch6_patok_2":
				return ch6_patok_states[1].is_empty()
			"ch6_patok_3":
				return ch6_patok_states[2].is_empty()
			"ch6_guardian_left":
				return is_ch6_patoks_done() and not ch6_guardian_left_aligned
			"ch6_guardian_right":
				return is_ch6_patoks_done() and not ch6_guardian_right_aligned
			"ch6_exit_pendopo":
				return is_ch6_patoks_done()
			"ch6_enter_camp", "ch6_enter_dermaga", "ch6_enter_sumur":
				return GameManager.ch6_sub_zone == GameManager.Ch6SubZone.RAWA_HUB
			"ch6_return_hub_from_camp":
				return GameManager.ch6_sub_zone == GameManager.Ch6SubZone.PERKEMAHAN_1996
			"ch6_return_hub_from_dermaga":
				return GameManager.ch6_sub_zone == GameManager.Ch6SubZone.DERMAGA_TENGGELAM
			"ch6_return_hub_from_sumur":
				return GameManager.ch6_sub_zone == GameManager.Ch6SubZone.SUMUR_TUA
			"ch6_camp_radio_tape":
				return not ch6_camp_done
			"ch6_camp_field_med":
				return not ch6_camp_med_taken
			"ch6_dermaga_boat_ledger":
				return not ch6_dermaga_done
			"ch6_dermaga_lantern_oil":
				return not ch6_dermaga_oil_taken
			"ch6_sumur_relief_1966":
				return not ch6_sumur_done
			"ch6_sumur_offering_charm":
				return not ch6_sumur_charm_taken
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
			"ch3_note_klinik":
				return not ch3_note_klinik_read
			"ch3_note_kades":
				return not ch3_note_kades_read
			"ch3_talk_sari":
				return is_ch3_clues_done() and ch3_kentongan_signal_done and not ch3_talked_sari
			"ch3_talk_jaka":
				return ch3_talked_sari and not ch3_talked_jaka
			"ch3_kades_lockbox":
				return not ch3_kades_box_opened
			"ch3_confront_darma":
				return ch3_talked_sari and ch3_talked_jaka and ch3_kades_box_opened and not ch3_confronted_darma
			"ch3_confront_hendra":
				return ch3_confronted_darma and GameManager.ch3_choice.is_empty()
			"ch3_choose_save_villagers", "ch3_choose_chase_hendra":
				return ch3_confronted_darma and GameManager.ch3_choice.is_empty()
			"ch3_enter_ladang", "ch3_enter_sendang", "ch3_enter_lereng":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.DUKUH_SELA_HUB
			"ch3_return_hub_from_ladang":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.LADANG_TEMBAKAU
			"ch3_return_hub_from_sendang":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.PEMAKAMAN_SENDANG
			"ch3_return_hub_from_lereng":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN
			"ch3_ladang_log_pengungsi":
				return not ch3_ladang_done
			"ch3_ladang_supply_crate":
				return not ch3_ladang_supply_taken
			"ch3_sendang_prasasti":
				return not ch3_sendang_done
			"ch3_sendang_darma_bag":
				return not ch3_sendang_bag_read
			"ch3_pos_hendra_memo":
				return not ch3_lereng_done
			"ch3_pos_supply_box":
				return not ch3_pos_supply_taken
			"sub_barricade_ch3_lereng":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN and not bool(subzone_barricades.get("ch3_lereng", false))
			"sub_escape_ch3_lereng":
				return GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN
			_:
				return false
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
	if is_ch2:
		match action_id:
			"day3_patok_jurang":
				return GameManager.ch2_day_patrol_mode and not ch1_day3_biome_patoks.has("jurang")
			"day3_patok_rawa":
				return GameManager.ch2_day_patrol_mode and not ch1_day3_biome_patoks.has("rawa")
			"day3_patok_rimba":
				return GameManager.ch2_day_patrol_mode and not ch1_day3_biome_patoks.has("rimba")
			"ch2_clue_pembalak":
				return not GameManager.ch2_day_patrol_mode and not ch2_clue_pembalak
			"ch2_armory_key":
				return not GameManager.ch2_day_patrol_mode and is_armory_secret_unlocked() and not ch2_armory_key_found
			"ch2_clue_jurang":
				return not GameManager.ch2_day_patrol_mode and not ch2_clue_jurang
			"ch2_clue_rawa":
				return not GameManager.ch2_day_patrol_mode and not ch2_clue_rawa
			"ch2_final_log":
				return not GameManager.ch2_day_patrol_mode and not ch2_final_log_found
			"ch2_cave_exit_sela":
				return not GameManager.ch2_day_patrol_mode and not ch2_escaped
			"ch2_exit_gate":
				return ch2_final_log_found or GameManager.ch2_day_patrol_mode or GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST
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
		"pickup_kitchen_axe":
			return not ch1_axe_collected
		"pickup_pembalak_golok":
			return ch1_secret_clue_golok and not ch2_golok_collected
		"pickup_jurang_kayu_sakti":
			return ch1_secret_clue_kayu and not ch2_kayu_sakti_collected
		"pickup_rawa_belati_karat":
			return ch1_secret_clue_belati and not ch2_belati_karat_collected
		"ch1_clue_weapon_golok":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not ch1_secret_clue_golok
		"ch1_clue_weapon_belati":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and day >= 5 and not ch1_secret_clue_belati
		"ch1_clue_weapon_kayu":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not ch1_secret_clue_kayu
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
				return ch1_day7_gate_checked and not ch1_day7_coffee_done
			return false
		"wait_time":
			if day == 1 and ch1_day1_coffee_done and not ch1_day1_waited_dusk:
				return true
			if day == 1 and ch1_day1_door_locked and not ch1_day1_waited_night:
				return true
			if day == 2 and ch1_supply_collected and not ch1_day2_waited_night:
				return true
			if day == 3 and ch1_day3_forest_patrol_done and get_day3_extra_log_count() >= 2 and not ch1_day3_waited_d3_night:
				return true
			if day == 4 and ch1_day4_returned_post and not ch1_day4_waited_rain:
				return true
			if day == 5 and ch1_day5_returned_post and not ch1_day5_waited_rain:
				return true
			if day >= 7 and ch1_day7_gate_checked and ch1_day7_coffee_done and not ch1_day3_waited_night:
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
			return day == 3 and get_ch1_forage_count() >= 6 and ch1_day3_forest_patrol_done and get_day3_extra_log_count() < 2 and e3i < ch1_extra_logs_cleared.size() and not ch1_extra_logs_cleared[e3i]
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
		"day6_walk_to_kalirejo":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day6_halte_note_found and not ch1_day6_returned_post
		"day6_trail_enter_kalirejo":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO
		"day6_trail_return_post":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO
		"day6_knock_house_1":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_day6_houses_checked.has("house_1")
		"day6_knock_house_2":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_day6_houses_checked.has("house_2")
		"day6_knock_house_3":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_day6_houses_checked.has("house_3")
		"day6_return_post_shortcut":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and ch1_day6_kalirejo_checked and not ch1_day6_returned_post
		"pack_emergency_supplies":
			return day == 6 and ch1_day6_returned_post and not ch1_day3_supplies_packed
		"read_torn_pages":
			return day == 6 and ch1_day3_supplies_packed and not ch1_torn_pages_found
		"ch1_bus_to_desa":
			return day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and get_day4_extra_log_count() >= 2 and not ch1_day4_desa_visited
		"kalirejo_quest_sawah":
			return not ch1_busi_collected
		"npc_talk_slamet", "npc_talk_karno", "npc_talk_teguh", "npc_talk_wiro", "npc_talk_udin", "npc_talk_dimas", "npc_talk_agus", "kalirejo_quest_sumur", "kalirejo_quest_lincak", "npc_talk_bu_ratna", "npc_talk_mbak_rini", "npc_talk_mbak_tari", "npc_talk_pak_hendro", "npc_talk_mas_agus", "npc_talk_bang_dedi", "npc_talk_bu_yanti", "npc_talk_pak_budi", "npc_talk_mbah_suro", "npc_talk_mbak_lastri", "npc_talk_mas_dani", "npc_talk_pak_eko", "npc_talk_bu_ningsih", "npc_talk_bu_minah", "npc_talk_pak_tarno", "npc_talk_kang_ujang", "kalirejo_sela_road_sign", "kalirejo_house_loot_rupiah", "kalirejo_house_loot_bandage", "kalirejo_house_loot_battery":
			return true
		"day4_talk_sari_jaka":
			return (day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and not ch1_day4_desa_visited) or (day == 5 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS) and ch1_day5_darma_desk_checked and not ch1_day5_warned_sari_jaka)
		"inspect_notice_board":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV
		"harvest_mushroom", "forage_mushroom":
			return true
		"day4_shop_warung":
			return (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS)) or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5
		"ch1_bus_to_office":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day5_antenna_checked and not ch1_day5_office_visited
		"day5_talk_hendra_office":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and not ch1_day5_office_visited
		"day5_check_darma_desk":
			return day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and ch1_day5_office_visited and not ch1_day5_darma_desk_checked
		"ch1_bus_return_post":
			return (day == 4 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and ch1_day4_desa_visited and ch1_busi_collected and not ch1_day4_returned_post) or (day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS and ch1_day5_darma_desk_checked and not ch1_day5_returned_post)
		"day6_check_halte_note":
			return day == 6 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_road_checked and not ch1_day6_halte_note_found
		"day7_check_halte_fog":
			return day == 7 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and not ch1_day7_halte_checked
		"day7_check_north_gate":
			return day == 7 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and ch1_day7_halte_checked and not ch1_day7_gate_checked
		"enter_chapter_2":
			return (day >= 7 and ch1_day3_radio_done) or (day == 3 and get_ch1_forage_count() >= 6 and not ch1_day3_forest_patrol_done and GameManager.is_peaceful_daytime() and not GameManager.ch2_returned_to_post)
		"ch2b_hendra_ht":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B and not ch2b_hendra_ht_done
		"ch6_choose_break_patok", "ch6_choose_reinforce_patok":
			return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6 and ch6_pending_patok_idx >= 0
		_:
			return true


func handle_story_action(action_id: String) -> bool:
	if action_id.begins_with("ch2_attack_monster_"):
		if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2:
			return false
		ch2_monster_attacked.emit(action_id.substr(19))
		return true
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
	if action_id.begins_with("ch2_supply:"):
		var sp_parts: PackedStringArray = action_id.split(":")
		if sp_parts.size() < 3:
			return false
		var sp_key: String = sp_parts[1]
		var sp_kind: String = sp_parts[2]
		if is_ch2_supply_taken(sp_key):
			return false
		ch2_supplies_taken[sp_key] = true
		match sp_kind:
			"battery_pack":
				GameManager.heal_and_feed(0.0, 0.0, 8.0, 65.0)
				AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.06)
				GameManager.push_notification("Baterai Cadangan (+65%)", "Daya senter terisi kembali. Hemat penggunaannya di dalam hutan.", 3.6)
			"resin":
				add_consumable("resin", 2)
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.10)
				GameManager.push_notification("Getah Pinus (+2)", "Bisa dipakai dari tas atau hotbar untuk mengisi ulang daya senter.", 3.4)
			"ration":
				add_consumable("berry", 1)
				add_consumable("bamboo_water", 1)
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.08)
				GameManager.push_notification("Bekal Lapangan (+1 Buah, +1 Air)", "Lumayan untuk menahan lapar dan memulihkan stamina.", 3.4)
			"herb":
				add_consumable("herb", 1)
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.10)
				GameManager.push_notification("Daun Obat Hutan (+1)", "Masuk ke tas untuk memulihkan luka saat darurat.", 3.0)
			_:
				add_consumable("battery_alkaline", 1)
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.10)
				GameManager.push_notification("Suplai Hutan (+1)", "Masuk ke tas perlengkapan.", 2.6)
		quest_updated.emit()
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
			_add_log("Hari 1 - Kamar Pos", "Ransel diletakkan di kamar tidur. Cek pesan & fitur HP Bima (Peta GPS, Equipment, Galeri) sebelum membaca Buku Log.")
			GameManager.push_notification("Pesan Pak Hendra (HP)", "Buka ikon HP berkedip di pojok kanan atas untuk mengenal Peta GPS, Equipment & Galeri.", 5.5)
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

		"pickup_kitchen_axe":
			if ch1_axe_collected:
				return false
			ch1_axe_collected = true
			auto_assign_quick_slot("axe")
			AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -4.0, 0.05)
			_add_log("Hari 1 - Dapur Pos", "Mengambil Kapak Dinas yang tergantung di dinding dapur Pos Sektor IV.")
			GameManager.push_notification("Kapak Dinas Diambil", "Kapak Polhut dari dinding dapur kini tersedia di Equipment & slot cepat.", 4.5)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch1_clue_weapon_golok":
			if ch1_secret_clue_golok:
				return false
			if not ch1_day4_desa_visited and GameManager.current_day < 5:
				GameManager.push_notification("Belum Akrab", "Bicaralah dulu dengan Pak Slamet di Warung Desa Kalirejo agar warga lebih terbuka.", 4.5)
				return false
			if rupiah < 10000:
				GameManager.push_notification("Uang Tidak Cukup", "Kang Karman minta traktir kopi dan rokok Rp10.000 dulu sebelum mau berbagi cerita.", 4.5)
				return false
			rupiah -= 10000
			ch1_secret_clue_golok = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -6.0, 0.08)
			_add_log("Petunjuk Senjata - Golok Pembalak", "Info Kang Karman (Desa Kalirejo): Golok tebang tua masih tertancap di tunggul berlumut sisi kanan jalur Rimba Pembalak, dekat bekas tenda pembalak.")
			GameManager.push_notification("Petunjuk Baru: Golok Pembalak", "Lokasi Golok Pembalak di Rimba Pembalak tercatat di Buku Catatan (-Rp10.000).", 5.0)
			GameManager.cutscene_requested.emit("ch1_clue_weapon_golok")
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch1_clue_weapon_belati":
			if ch1_secret_clue_belati:
				return false
			if not ch1_day5_darma_desk_checked:
				GameManager.push_notification("Periksa Meja Pak Darma Dulu", "Cek dulu berkas di meja kerja Pak Darma agar tahu nomor arsip Regu 1996 yang dicari.", 4.5)
				return false
			ch1_secret_clue_belati = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -6.0, 0.08)
			_add_log("Petunjuk Senjata - Belati Karat", "Berita Acara Regu 1996 (Gudang Kantor Dinas): Belati tua milik regu tertinggal di gundukan lumpur sisi kiri danau Rawa Kabut, dekat pancang kayu miring.")
			GameManager.push_notification("Petunjuk Baru: Belati Karat", "Lokasi Belati Karat di Rawa Kabut tercatat di Buku Catatan.", 5.0)
			GameManager.cutscene_requested.emit("ch1_clue_weapon_belati")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch1_clue_weapon_kayu":
			if ch1_secret_clue_kayu:
				return false
			if not ch1_day3_forest_patrol_done:
				GameManager.push_notification("Belum Tahu Medan", "Catatan peta ini memakai kode patok batas Hutan Larangan. Selesaikan Patroli Siang Hari 3 terlebih dulu.", 4.5)
				return false
			ch1_secret_clue_kayu = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -6.0, 0.08)
			_add_log("Petunjuk Senjata - Kayu Sakti", "Catatan Terlipat Pak Darma (Gudang Pos): Sebatang kayu tua disandarkan di batu besar bertanda kain putih kusam sisi kanan jalur dalam Jurang Akar.")
			GameManager.push_notification("Petunjuk Baru: Kayu Sakti", "Lokasi Kayu Sakti di Jurang Akar tercatat di Buku Catatan.", 5.0)
			GameManager.cutscene_requested.emit("ch1_clue_weapon_kayu")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"pickup_pembalak_golok":
			if ch2_golok_collected:
				return false
			ch2_golok_collected = true
			auto_assign_quick_slot("golok")
			AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -4.0, 0.14)
			_add_log("Kamp Pembalak", "Menemukan Golok Pembalak yang tergeletak di tanah dekat tenda pembalak liar.")
			GameManager.push_notification("Golok Pembalak Diambil", "Golok peninggalan pembalak liar kini tersimpan di ransel.", 4.5)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"pickup_jurang_kayu_sakti":
			if ch2_kayu_sakti_collected:
				return false
			ch2_kayu_sakti_collected = true
			auto_assign_quick_slot("kayu_sakti")
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -8.0, 0.06)
			_add_log("Temuan Langka - Jurang Akar", "Menemukan sebatang kayu tua di ujung terpencil Jurang Akar. Permukaannya terasa hangat aneh saat digenggam, namun bobotnya seperti memberatkan langkah.")
			GameManager.push_notification("Kayu Sakti Ditemukan", "Sebatang kayu tua dari ujung Jurang Akar. Terasa hangat di tangan, namun langkah terasa lebih berat.", 5.0)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"pickup_rawa_belati_karat":
			if ch2_belati_karat_collected:
				return false
			ch2_belati_karat_collected = true
			auto_assign_quick_slot("belati_karat")
			AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -5.0, 0.22)
			_add_log("Temuan Langka - Rawa Kabut", "Menemukan belati tua yang lama tenggelam di dasar Rawa Kabut. Karat kehijauannya berbau amis dan terasa perih di kulit.")
			GameManager.push_notification("Belati Karat Ditemukan", "Belati tua dari dasar Rawa Kabut. Bilahnya berkarat pekat dan terasa perih bila terlalu lama digenggam.", 5.0)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"clear_yard_log_0", "clear_yard_log_1", "clear_yard_log_2", "clear_yard_log_3", "clear_yard_log_4", "clear_yard_log_5":
			if not ch1_logbook_read:
				GameManager.push_notification("Belum Waktunya", "Taruh ransel di kamar dan baca Buku Log Pak Darma di ruang arsip dulu.", 4.0)
				return false
			if not ch1_axe_collected and GameManager.current_day == 1 and not GameManager.god_mode_enabled:
				GameManager.push_notification("Butuh Kapak Dinas", "Ambil Kapak Dinas yang tergantung di dinding Dapur Pos Sektor IV terlebih dahulu!", 4.5)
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
			elif day_c == 7 and ch1_day7_gate_checked and not ch1_day7_coffee_done:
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
			elif day == 3 and ch1_day3_forest_patrol_done and get_day3_extra_log_count() >= 2 and not ch1_day3_waited_d3_night:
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
			elif day >= 7 and ch1_day7_gate_checked and ch1_day7_coffee_done and not ch1_day3_waited_night:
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
					_add_log("Hari 4 - Genset & Busi Cadangan", "Busi Genset Cadangan dari Mas Pardi berhasil dipasang! Mesin genset stabil kembali di bawah hujan deras. Segera masuk & lapor HT!")
					GameManager.push_notification("Busi Cadangan Terpasang!", "Genset kembali stabil berkat busi dari Mas Pardi di Desa Kalirejo. Cepat masuk & lapor lewat Radio HT!", 5.5)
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
				var d6_next_msg: String = "Periksa tas & catatan Jaka di bangku Halte Sektor IV." if not ch1_day6_halte_note_found else ("Susuri jalur setapak kiri belakang pos untuk memotong ke Desa Kalirejo." if not ch1_day6_returned_post else "Kumpulkan bekal darurat di dapur pos!")
				GameManager.push_notification("Jalan Tertutup", "Pohon raksasa tumbang & kabut tebal menutup jalan keluar. " + d6_next_msg, 4.5)
				return false
			ch1_road_checked = true
			GameManager.hour_of_day = minf(GameManager.hour_of_day + 0.12, 15.5)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -6.0, 0.04)
			_add_log("Hari 6 — Terjebak", "Jalan aspal keluar tertutup pohon raksasa tumbang dan kabut pekat. Sinyal HP nol bar!")
			GameManager.cutscene_requested.emit("day3_road_blocked")

		"pack_emergency_supplies":
			if not ch1_day6_returned_post:
				GameManager.push_notification("Rak Dapur", "Periksa dulu kondisi jalan keluar, catatan di halte, dan cari bantuan ke Desa Kalirejo lewat jalur setapak.", 4.5)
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
			_add_log("Sobekan Log Pak Darma (Hari 6)", "Sesuai memo dari Kantor Dinas, di atas nakas kamar tidur Pos Sektor IV terselip sobekan halaman log: \"Aku tidak cuti! Jangan percaya laporan kantor. Segel Dukuh Sela melemah - jangan keluar jalur malam!\" Tidur sebelum Hari ke-7.")
			GameManager.push_notification(
				"Sobekan Kertas — Catatan Pak Darma",
				"\"AKU TIDAK CUTI! JANGAN PERCAYA LAPORAN KANTOR. SEGEL DUKUH SELA MELEMAH.\" Istirahat di ranjang kamar tidur sebelum menghadapi Hari ke-7.",
				7.0
			)
			GameManager.cutscene_requested.emit("day3_torn_pages")

		# === HARI 4-7: Transit Bus, Desa Kalirejo, Kantor Dinas & Halte ===
		"ch1_bus_to_desa":
			if GameManager.current_day != 4 or get_day4_extra_log_count() < 2 or ch1_day4_desa_visited:
				return false
			GameManager.cutscene_requested.emit("ch1_bus_to_desa")
		"npc_talk_slamet":
			if GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_warung_slamet_d6.ogg", -1.0)
				GameManager.push_notification("Pak Slamet - Penjaga Warung", "\"Warung hari ini sepi banget, Mas Bima. Banyak tetangga milih ngunci pintu sejak subuh gara-gara kabut dingin dari Gunung Sela nggak turun-turun.\"", 11.4)
			elif GameManager.current_day >= 5:
				_play_npc_variant("slamet_d5", "Pak Slamet - Penjaga Warung", [
					["res://assets/audio/voices/voice_npc_warung_slamet_d5.ogg", "\"Eh, Mas Bima pagi-pagi sudah turun lagi, mau ke Kantor Dinas ya? Tadi subuh dua anak muda teman Mas yang kemarin itu sempat mampir beli air, terus langsung jalan ke arah utara. Katanya mau cari jejak Pak Darma. Hati-hati ya Mas, hawanya hari ini dingin banget.\"", 18.5],
					["res://assets/audio/voices/voice_npc_warung_slamet_v2.ogg", "\"Kalau mau kopi hitam atau teh hangat buat bekal di jalan, bilang saja ya Mas Bima. Belakangan ini pembeli dari arah atas memang lagi sepi, paling cuma warga sekitar sini yang mampir.\"", 12.0],
				])
				if ch1_day5_darma_desk_checked and not ch1_day5_warned_sari_jaka:
					ch1_day5_warned_sari_jaka = true
					AchievementManager.unlock("good_neighbor")
					_add_log("Hari 5 - Titip Pesan untuk Jaka & Sari", "Bima menitip pesan peringatan lewat Pak Slamet di warung agar Jaka dan Sari segera kembali jika turun dari arah hutan.")
					quest_updated.emit()
			else:
				_play_npc_variant("slamet_d4", "Pak Slamet - Penjaga Warung", [
					["res://assets/audio/voices/voice_npc_warung_slamet.ogg", "\"Wis dua mingguan ini orang Dukuh Sela nggak ada yang turun belanja ke warung, Mas. Tumben banget lho.\"", 6.8],
					["res://assets/audio/voices/voice_npc_warung_slamet_v2.ogg", "\"Kalau mau kopi hitam atau teh hangat buat bekal di jalan, bilang saja ya Mas Bima. Belakangan ini pembeli dari arah atas memang lagi sepi, paling cuma warga sekitar sini yang mampir.\"", 12.0],
				])
			_activate_titipan_if_new("slamet_resin", "Titipan Pak Slamet", "Pak Slamet butuh 2 Getah Pinus untuk penerangan warung. Cek tab Titipan di Warung.")
			return true
		"npc_talk_karno":
			if GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_karno_d6.ogg", -1.0)
				GameManager.push_notification("Bu Ratna - Warga Kalirejo", "\"Dari tadi burung di sawah nggak ada yang bunyi, Mas. Saya cuma ambil air sebentar di sumur, habis ini langsung masuk rumah.\"", 7.6)
			elif GameManager.current_day >= 5:
				_play_npc_variant("karno_d5", "Bu Ratna - Warga Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_karno_d5.ogg", "\"Pagi, Mas Bima, mau menghadap ke Kantor Dinas ya? Semalam hujannya deras banget sampai subuh, tapi anehnya suara dari arah hutan utara malah kedengaran sampai teras rumah. Pagi ini warga jadi agak malas keluar.\"", 17.0],
					["res://assets/audio/voices/voice_kalirejo_bu_ratna_v2.ogg", "\"Habis hujan begini udara dari Gunung Sela langsung turun dingin, Mas. Kalau jaga di pos atas jangan lupa pakai jaket tebal ya, angin malamnya suka masuk sampai ke tulang.\"", 11.7],
				])
			else:
				_play_npc_variant("karno_d4", "Bu Ratna - Warga Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_karno.ogg", "\"Sejak truk-truk kayu liar sering lewat ke utara, kabut dari hutan kok jadi sering banget turun sampai jalan aspal ya, Mas.\"", 8.2],
					["res://assets/audio/voices/voice_kalirejo_bu_ratna_v2.ogg", "\"Habis hujan begini udara dari Gunung Sela langsung turun dingin, Mas. Kalau jaga di pos atas jangan lupa pakai jaket tebal ya, angin malamnya suka masuk sampai ke tulang.\"", 11.7],
				])
			_activate_titipan_if_new("ratna_herbal", "Titipan Bu Ratna", "Bu Ratna mencari 2 Jamur Hutan segar untuk racikan jamu. Serahkan di tab Titipan Warung.")
			return true
		"npc_talk_teguh":
			if GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_teguh_d6.ogg", -1.0)
				GameManager.push_notification("Mbak Rini - Warga Kalirejo", "\"Mas Bima, kemarin sore warga dekat sawah dengar suara kentongan dari arah utara padahal di sini nggak ada yang mukul. Desa mendadak sepi banget.\"", 9.8)
			elif GameManager.current_day >= 5:
				_play_npc_variant("teguh_d5", "Mbak Rini - Warga Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_teguh_d5.ogg", "\"Lho, Mas Bima mau ke Kantor Dinas ya? Tadi pagi saya lihat Pak Hendra sudah masuk duluan dari jalan depan, mukanya kelihatan serius dan buru-buru banget. Masuk saja Mas, pintunya sudah dibuka dari tadi kok.\"", 12.3],
					["res://assets/audio/voices/voice_kalirejo_mbak_rini_v2.ogg", "\"Desa Kalirejo biasanya ramai tiap pagi, Mas, tapi seminggu terakhir warga jarang ada yang mau lewat dekat perbatasan hutan. Katanya suasananya kerasa beda sejak kabut sering turun.\"", 12.5],
				])
			else:
				_play_npc_variant("teguh_d4", "Mbak Rini - Warga Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_teguh.ogg", "\"Kata sopir bus sih, tiap sore dekat tikungan hutan selalu ada orang berdiri diam aja di pinggir jalan, Mas.\"", 9.4],
					["res://assets/audio/voices/voice_kalirejo_mbak_rini_v2.ogg", "\"Desa Kalirejo biasanya ramai tiap pagi, Mas, tapi seminggu terakhir warga jarang ada yang mau lewat dekat perbatasan hutan. Katanya suasananya kerasa beda sejak kabut sering turun.\"", 12.5],
				])
			return true
		"npc_talk_wiro":
			if GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_warga_wiro_d6.ogg", -1.0)
				GameManager.push_notification("Mbah Wiro - Sesepuh Kalirejo", "\"Sudah mulai datang tandanya, Le. Langitnya berat, anginnya diam. Sebelum matahari tenggelam, jangan lengah di batas utara.\"", 15.4)
			elif GameManager.current_day >= 5:
				_play_npc_variant("wiro_d5", "Mbah Wiro - Sesepuh Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_wiro_d5.ogg", "\"Mau ke Kantor Dinas ya, Le? Angin pagi ini beda rasanya. Orang luar yang nekat masuk hutan utara sehabis hujan biasanya cuma lewat sebentar, tapi kalau terlalu jauh ke dalam, jalan pulangnya suka muter sendiri. Jaga diri baik-baik, Le.\"", 24.0],
					["res://assets/audio/voices/voice_npc_warga_wiro_v2.ogg", "\"Kalau dengar suara memanggil dari balik kabut di dekat patok tua, jangan pernah dijawab ya, Le. Cukup jalan terus dan jangan menoleh ke belakang.\"", 15.5],
				])
			else:
				_play_npc_variant("wiro_d4", "Mbah Wiro - Sesepuh Kalirejo", [
					["res://assets/audio/voices/voice_npc_warga_wiro.ogg", "\"Dari tahun 66, patok Wono Peteng itu nggak boleh digeser, Le. Kalau dilanggar, kabutnya pasti nagih.\"", 14.8],
					["res://assets/audio/voices/voice_npc_warga_wiro_v2.ogg", "\"Kalau dengar suara memanggil dari balik kabut di dekat patok tua, jangan pernah dijawab ya, Le. Cukup jalan terus dan jangan menoleh ke belakang.\"", 15.5],
				])
			_activate_titipan_if_new("wiro_patok", "Titipan Mbah Wiro", "Mbah Wiro berpesan agar Bima memeriksa catatan lama Pos Sektor IV. Klaim Minyak Gosok di tab Titipan Warung.")
			return true
		"npc_talk_udin":
			if GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_sopir_udin_d6.ogg", -1.0)
				GameManager.push_notification("Mbak Tari - Penumpang Bus Desa", "\"Sopir bus tadi bilang mungkin besok nggak berani lewat jalur hutan lagi, Mas. Kabutnya makin tebal tiap sore.\"", 6.8)
			elif GameManager.current_day >= 5:
				_play_npc_variant("udin_d5", "Mbak Tari - Penumpang Bus Desa", [
					["res://assets/audio/voices/voice_npc_sopir_udin_d5.ogg", "\"Pagi, Mas Bima. Saya baru turun dari bus pertama tadi, di tikungan dekat pos sektor kabutnya masih tebal banget sampai sopirnya jalan pelan-pelan. Kalau nanti urusan di Kantor Dinas sudah selesai, usahakan naik bus sebelum sore ya Mas.\"", 15.2],
					["res://assets/audio/voices/voice_kalirejo_mbak_tari_v2.ogg", "\"Bus jalur sini kadang datang sedikit lebih cepat kalau langit mulai mendung, Mas. Enaknya nunggu di halte agak awal saja biar nggak ketinggalan.\"", 9.7],
				])
			else:
				_play_npc_variant("udin_d4", "Mbak Tari - Penumpang Bus Desa", [
					["res://assets/audio/voices/voice_npc_sopir_udin.ogg", "\"Bus terakhir lewat sebelum maghrib, Mas. Katanya dulu mesin bus pernah mati mendadak pas lewat depan hutan.\"", 7.6],
					["res://assets/audio/voices/voice_kalirejo_mbak_tari_v2.ogg", "\"Bus jalur sini kadang datang sedikit lebih cepat kalau langit mulai mendung, Mas. Enaknya nunggu di halte agak awal saja biar nggak ketinggalan.\"", 9.7],
				])
			return true
		"npc_talk_dimas":
			if ch1_day5_office_visited:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_resepsionis_nita_after.ogg", -1.0)
				GameManager.push_notification("Mbak Nita - Resepsionis Dinas", "\"Pak Hendra baru saja masuk ke ruang arsip belakang, Mas Bima. Silakan tunggu sebentar di lobi ya.\"", 6.2)
			else:
				AudioManager.play_voice("res://assets/audio/voices/voice_npc_resepsionis_dimas.ogg", -1.0)
				GameManager.push_notification("Mbak Nita - Resepsionis Dinas", "\"Selamat siang, Mas Bima. Kebetulan Pak Hendra baru saja keluar dan sedang ada di sebelah sini. Silakan langsung temui beliau ya.\"", 7.5)
			return true
		"npc_talk_agus":
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_staf_agus.ogg", -1.0)
			GameManager.push_notification("Pak Agus - Staf Radio Polhut", "\"Sst, Mas Bima... semalam frekuensi Sektor Empat sempat nangkap suara mirip Pak Darma dari arah Dukuh Sela. Hati-hati ya.\"", 11.4)
			return true
		"kalirejo_quest_sumur":
			if GameManager.current_day == 4 and not ch1_day4_desa_visited:
				GameManager.push_notification("Ke Warung Pak Slamet Dulu", "Tanyakan dulu stok busi cadangan genset di Warung Pak Slamet dekat halte.", 4.2)
				return false
			if GameManager.current_day == 4:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_q_sumur.ogg", -1.0)
				GameManager.push_notification("Ibu Warga di Sumur Kampung", "\"Oh, Mas Bima polhut baru sama teman-temannya ya? Kalau cari Mas Pardi yang punya mesin pompa air sawah, barusan lewat sini kok, tadi sempat ngobrol sama Mbah Wiro di lincak teras depan. Oh iya, dua minggu lalu Pak Darma juga sempat lewat gang sini buru-buru bawa tas lapangan.\"", 19.5)
				if not bool(ch1_day4_village_clues.get("sumur", false)):
					ch1_day4_village_clues["sumur"] = true
					_add_log("Busi Genset & Jejak Pak Darma - Sumur Kampung", "Ibu warga di sumur mengarahkan Bima, Jaka, dan Sari ke Mbah Wiro di lincak teras untuk mencari Mas Pardi (petani pompa air), sekaligus menyebut Pak Darma sempat lewat gang kampung dua minggu lalu.")
					quest_updated.emit()
					GameManager.save_game()
				return true
			return handle_story_action("npc_talk_karno")
		"kalirejo_quest_lincak":
			if GameManager.current_day == 4 and not ch1_day4_desa_visited:
				GameManager.push_notification("Ke Warung Pak Slamet Dulu", "Tanyakan dulu stok busi cadangan genset di Warung Pak Slamet dekat halte.", 4.2)
				return false
			if GameManager.current_day == 4:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_q_lincak.ogg", -1.0)
				GameManager.push_notification("Mbah di Lincak Teras", "\"Iya, Le, tadi petani pompa airnya baru saja jalan ke selatan menuju pematang sawah belakang. Bilang saja butuh busi cadangan buat pos hutan. Kalau soal Pak Darma, dulu beliau sering mampir sini, katanya patok batas tua di balik sawah sana bergeser.\"", 29.5)
				if not bool(ch1_day4_village_clues.get("lincak", false)):
					ch1_day4_village_clues["lincak"] = true
					_add_log("Busi Genset & Jejak Pak Darma - Lincak Teras", "Mbah di lincak teras memastikan petani pompa air baru saja turun ke pematang sawah belakang, dan mengingat Pak Darma pernah bercerita soal patok batas tua di balik sawah yang bergeser.")
					quest_updated.emit()
					GameManager.save_game()
				return true
			return handle_story_action("npc_talk_wiro")
		"kalirejo_quest_sawah":
			if GameManager.current_day == 4 and not ch1_day4_desa_visited:
				GameManager.push_notification("Ke Warung Pak Slamet Dulu", "Mampir dulu ke Warung Pak Slamet di dekat halte untuk menanyakan stok busi genset.", 4.2)
				return false
			if GameManager.current_day == 4 and not ch1_busi_collected:
				GameManager.cutscene_requested.emit("ch1_day4_sawah_meet")
				return true
			if GameManager.current_day == 4:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_q_sawah.ogg", -1.0)
				GameManager.push_notification("Mas Pardi (Petani Pompa Air)", "\"Wah, butuh busi genset buat Pos Sektor Empat ya, Mas? Untung di tas perkakas pompa airku masih ada satu busi dua tak baru, ambil saja buat jaga-jaga badai malam ini. Hati-hati ya Mas, Mbak, kemarin magrib kabut turun cepat banget dari kaki Gunung Sela.\"", 16.5)
				return true
			return handle_story_action("npc_talk_slamet")
		"kalirejo_sela_road_sign":
			if GameManager.world_phase == GameManager.WorldPhase.SILENT:
				GameManager.push_notification("Batas Jalan Dukuh Sela", "Bima: \"Tali portal bambunya putus... dan kabut dingin turun langsung dari kaki Gunung Sela lewat jalan tanah ini. Sunyi banget.\"", 7.5)
			elif GameManager.world_phase == GameManager.WorldPhase.UNEASY:
				GameManager.push_notification("Batas Jalan Dukuh Sela", "Bima: \"Ada jejak sepatu basah menyelinap di bawah palang bambu arah selatan... Jangan-jangan Sari dan Jaka nekat lewat jalur ini?\"", 7.5)
			else:
				GameManager.push_notification("Batas Jalan Dukuh Sela", "Bima: \"Jadi ini jalan tanah penghubung dari Kalirejo ke Dukuh Sela. Sementara dipalang warga karena rawan longsor dan kabut tebal dari Gunung Sela.\"", 7.5)
			return true
		"kalirejo_house_loot_rupiah":
			var loot_rp: int = (randi() % 3 + 1) * 5000
			rupiah += loot_rp
			inventory_updated.emit()
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.08)
			GameManager.push_notification("Uang Receh Ditemukan", "Menemukan uang cadangan Rp %d di rumah warga (Saldo: Rp %d)." % [loot_rp, rupiah], 3.8)
			return true
		"kalirejo_house_loot_bandage":
			add_consumable("herb", 1)
			GameManager.heal_and_feed(20.0, 0.0, 12.0, 0.0)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.0, 0.04)
			GameManager.push_notification("Perban & Minyak Gosok", "Menemukan perlengkapan P3K warga (+1 herbal, kondisi pulih).", 3.8)
			return true
		"kalirejo_house_loot_battery":
			add_consumable("battery_alkaline", 1)
			GameManager.heal_and_feed(0.0, 0.0, 5.0, 35.0)
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.push_notification("Baterai Cadangan", "Menemukan baterai cadangan di rumah warga (daya senter +35%, +1 cadangan).", 3.8)
			return true
		"npc_talk_bu_ratna":
			if GameManager.current_day >= 5:
				_play_npc_variant("bu_ratna_d5", "Bu Ratna (Warga Kalirejo)", [
					["res://assets/audio/voices/voice_npc_warga_karno_d5.ogg", "\"Pagi, Mas Bima, mau menghadap ke Kantor Dinas ya? Semalam hujannya deras banget sampai subuh, tapi anehnya suara dari arah hutan utara malah kedengaran sampai teras rumah. Pagi ini warga jadi agak malas keluar.\"", 17.0],
					["res://assets/audio/voices/voice_kalirejo_bu_ratna_v2.ogg", "\"Habis hujan begini udara dari Gunung Sela langsung turun dingin, Mas. Kalau jaga di pos atas jangan lupa pakai jaket tebal ya, angin malamnya suka masuk sampai ke tulang.\"", 11.7],
				])
			else:
				_play_npc_variant("bu_ratna", "Bu Ratna (Warga Kalirejo)", [
					["res://assets/audio/voices/voice_kalirejo_bu_ratna.ogg", "\"Siang, Mas petugas baru. Kopi di warung Pak Slamet sini paling enak se-Kalirejo, lho. Kalau sore mendung sudah turun dari utara, jangan pulang kemalaman ya Mas.\"", 12.8],
					["res://assets/audio/voices/voice_kalirejo_bu_ratna_v2.ogg", "\"Habis hujan begini udara dari Gunung Sela langsung turun dingin, Mas. Kalau jaga di pos atas jangan lupa pakai jaket tebal ya, angin malamnya suka masuk sampai ke tulang.\"", 11.7],
				])
			return true
		"npc_talk_mbak_rini":
			if GameManager.current_day >= 5:
				_play_npc_variant("mbak_rini_d5", "Mbak Rini (Warga Kalirejo)", [
					["res://assets/audio/voices/voice_npc_warga_teguh_d5.ogg", "\"Lho, Mas Bima mau ke Kantor Dinas ya? Tadi pagi saya lihat Pak Hendra sudah masuk duluan dari jalan depan, mukanya kelihatan serius dan buru-buru banget. Masuk saja Mas, pintunya sudah dibuka dari tadi kok.\"", 12.3],
					["res://assets/audio/voices/voice_kalirejo_mbak_rini_v2.ogg", "\"Desa Kalirejo biasanya ramai tiap pagi, Mas, tapi seminggu terakhir warga jarang ada yang mau lewat dekat perbatasan hutan. Katanya suasananya kerasa beda sejak kabut sering turun.\"", 12.5],
				])
			else:
				_play_npc_variant("mbak_rini", "Mbak Rini (Warga Kalirejo)", [
					["res://assets/audio/voices/voice_kalirejo_mbak_rini.ogg", "\"Eh, Mas Bima ya yang baru dinas di pos atas? Hati-hati ya Mas, akhir-akhir ini anjing kampung sering menggonggong ke arah jalan hutan setiap menjelang magrib.\"", 11.2],
					["res://assets/audio/voices/voice_kalirejo_mbak_rini_v2.ogg", "\"Desa Kalirejo biasanya ramai tiap pagi, Mas, tapi seminggu terakhir warga jarang ada yang mau lewat dekat perbatasan hutan. Katanya suasananya kerasa beda sejak kabut sering turun.\"", 12.5],
				])
			return true
		"npc_talk_mbak_tari":
			if GameManager.current_day >= 5:
				_play_npc_variant("mbak_tari_d5", "Mbak Tari (Penumpang Bus Desa)", [
					["res://assets/audio/voices/voice_npc_sopir_udin_d5.ogg", "\"Pagi, Mas Bima. Saya baru turun dari bus pertama tadi, di tikungan dekat pos sektor kabutnya masih tebal banget sampai sopirnya jalan pelan-pelan. Kalau nanti urusan di Kantor Dinas sudah selesai, usahakan naik bus sebelum sore ya Mas.\"", 15.2],
					["res://assets/audio/voices/voice_kalirejo_mbak_tari_v2.ogg", "\"Bus jalur sini kadang datang sedikit lebih cepat kalau langit mulai mendung, Mas. Enaknya nunggu di halte agak awal saja biar nggak ketinggalan.\"", 9.7],
				])
			else:
				_play_npc_variant("mbak_tari", "Mbak Tari (Penumpang Bus Desa)", [
					["res://assets/audio/voices/voice_kalirejo_mbak_tari.ogg", "\"Siang, Mas. Kalau mau naik bus sore arah Pos Sektor Empat, usahakan jangan lewat jam empat sore ya, soalnya sopirnya suka ngebut kalau langit utara sudah mulai berkabut.\"", 12.0],
					["res://assets/audio/voices/voice_kalirejo_mbak_tari_v2.ogg", "\"Bus jalur sini kadang datang sedikit lebih cepat kalau langit mulai mendung, Mas. Enaknya nunggu di halte agak awal saja biar nggak ketinggalan.\"", 9.7],
				])
			return true
		"npc_talk_pak_hendro":
			_play_npc_variant("pak_hendro", "Pak Hendro (Pemilik Toko Kelontong)", [
				["res://assets/audio/voices/voice_kalirejo_pak_hendro_v2.ogg", "\"Stok baterai, korek, sama mie instan di toko saya masih lengkap kok, Mas. Kalau habis dari Kantor Dinas mau mampir belanja buat bekal di pos, silakan saja.\"", 9.1] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_pak_hendro.ogg", "\"Selamat siang, Mas Polhut. Kalau butuh baterai senter atau perlengkapan rumah tangga, toko kelontong saya buka sampai sore kok, asal belum turun hujan lebat.\"", 11.0],
				["res://assets/audio/voices/voice_kalirejo_pak_hendro.ogg", "\"Selamat siang, Mas Polhut. Kalau butuh baterai senter atau perlengkapan rumah tangga, toko kelontong saya buka sampai sore kok, asal belum turun hujan lebat.\"", 11.0] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_pak_hendro_v2.ogg", "\"Stok baterai, korek, sama mie instan di toko saya masih lengkap kok, Mas. Kalau habis dari Kantor Dinas mau mampir belanja buat bekal di pos, silakan saja.\"", 9.1],
			])
			return true
		"npc_talk_mas_agus":
			_play_npc_variant("mas_agus", "Mas Agus (Warung Kopi Barat)", [
				["res://assets/audio/voices/voice_kalirejo_mas_agus_v2.ogg", "\"Wah, sibuk terus nih Mas Polhut bolak-balik pos sama desa. Kalau sempat mampir ngopi dulu, gorengannya baru mateng tuh hangat-hangat.\"", 8.8] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_mas_agus.ogg", "\"Wih, polhut baru ya, Mas? Santai dulu, ngopi di sini dulu kalau capek. Jalan ke arah pos hutan sekarang lumayan licin habis hujan semalam.\"", 10.2],
				["res://assets/audio/voices/voice_kalirejo_mas_agus.ogg", "\"Wih, polhut baru ya, Mas? Santai dulu, ngopi di sini dulu kalau capek. Jalan ke arah pos hutan sekarang lumayan licin habis hujan semalam.\"", 10.2] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_mas_agus_v2.ogg", "\"Wah, sibuk terus nih Mas Polhut bolak-balik pos sama desa. Kalau sempat mampir ngopi dulu, gorengannya baru mateng tuh hangat-hangat.\"", 8.8],
			])
			return true
		"npc_talk_bang_dedi":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_bang_dedi_v2.ogg", -1.0)
				GameManager.push_notification("Bang Dedi (Montir Bengkel Desa)", "\"Kalau motor dinas atau genset pos ada kendala lagi, kabari saya saja ya Mas. Kemarin habis hujan banyak warga sini juga motornya mogok kena air.\"", 8.6)
			else:
				_play_npc_variant("bang_dedi", "Bang Dedi (Montir Bengkel Desa)", [
					["res://assets/audio/voices/voice_kalirejo_bang_dedi.ogg", "\"Waduh, kalau busi motor saya banyak, Mas, tapi busi genset dua tak yang pendek itu kebetulan kosong. Coba tanya petani pompa air di sawah belakang, biasanya mereka punya stok.\"", 11.5],
					["res://assets/audio/voices/voice_kalirejo_bang_dedi_v2.ogg", "\"Kalau motor dinas atau genset pos ada kendala lagi, kabari saya saja ya Mas. Kemarin habis hujan banyak warga sini juga motornya mogok kena air.\"", 8.6],
				])
			return true
		"npc_talk_bu_yanti":
			_play_npc_variant("bu_yanti", "Bu Yanti (Warga Belanja Sembako)", [
				["res://assets/audio/voices/voice_kalirejo_bu_yanti_v2.ogg", "\"Harga beras di toko sembako sini masih aman kok, Mas, cuma kiriman sayur dari arah Dukuh Sela memang sudah lama nggak turun lagi.\"", 7.2] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_bu_yanti.ogg", "\"Halo Mas Polhut, lagi belanja kebutuhan pos ya? Tadi pagi saya sempat beli minyak sama beras buat stok, takutnya malam ini hujan deras banget.\"", 10.5],
				["res://assets/audio/voices/voice_kalirejo_bu_yanti.ogg", "\"Halo Mas Polhut, lagi belanja kebutuhan pos ya? Tadi pagi saya sempat beli minyak sama beras buat stok, takutnya malam ini hujan deras banget.\"", 10.5] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_bu_yanti_v2.ogg", "\"Harga beras di toko sembako sini masih aman kok, Mas, cuma kiriman sayur dari arah Dukuh Sela memang sudah lama nggak turun lagi.\"", 7.2],
			])
			return true
		"npc_talk_pak_budi":
			_play_npc_variant("pak_budi", "Pak Budi (Warga Gang Kampung)", [
				["res://assets/audio/voices/voice_kalirejo_pak_budi_v2.ogg", "\"Semalam sempat hujan angin cukup kencang di gang sini, Mas. Untung pohon-pohon besar di belakang rumah warga nggak ada yang tumbang.\"", 8.5] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_pak_budi.ogg", "\"Mari, Mas, jalan terus saja ikutin gang tanah ini. Warga sini jarang naik ke hutan utara, paling cuma petugas kehutanan sama rombongan peneliti yang kadang lewat.\"", 12.0],
				["res://assets/audio/voices/voice_kalirejo_pak_budi.ogg", "\"Mari, Mas, jalan terus saja ikutin gang tanah ini. Warga sini jarang naik ke hutan utara, paling cuma petugas kehutanan sama rombongan peneliti yang kadang lewat.\"", 12.0] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_pak_budi_v2.ogg", "\"Semalam sempat hujan angin cukup kencang di gang sini, Mas. Untung pohon-pohon besar di belakang rumah warga nggak ada yang tumbang.\"", 8.5],
			])
			return true
		"npc_talk_mbah_suro":
			_play_npc_variant("mbah_suro", "Mbah Suro (Sesepuh Gang)", [
				["res://assets/audio/voices/voice_kalirejo_mbah_suro_v2.ogg", "\"Anak muda zaman sekarang memang berani-berani ya, Le. Dulu orang tua di sini kalau melihat kabut turun dari Gunung Sela pasti langsung menyalakan lampu teras sebelum sore.\"", 17.0] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_mbah_suro.ogg", "\"Pelan-pelan saja, Le. Dulu waktu saya masih muda, hutan di utara itu tenang. Baru belakangan ini hawanya sering turun dingin sampai ke desa.\"", 18.8],
				["res://assets/audio/voices/voice_kalirejo_mbah_suro.ogg", "\"Pelan-pelan saja, Le. Dulu waktu saya masih muda, hutan di utara itu tenang. Baru belakangan ini hawanya sering turun dingin sampai ke desa.\"", 18.8] if GameManager.current_day >= 5 else ["res://assets/audio/voices/voice_kalirejo_mbah_suro_v2.ogg", "\"Anak muda zaman sekarang memang berani-berani ya, Le. Dulu orang tua di sini kalau melihat kabut turun dari Gunung Sela pasti langsung menyalakan lampu teras sebelum sore.\"", 17.0],
			])
			return true
		"npc_talk_mbak_lastri":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_mbak_lastri_v2.ogg", -1.0)
				GameManager.push_notification("Mbak Lastri (Tetangga Sumur)", "\"Pagi ini air sumur kerasa lebih dingin dari biasanya, Mas. Padahal mataharinya sempat keluar sebentar, tapi angin dari kaki gunung masih terasa lembap.\"", 9.6)
			else:
				_play_npc_variant("mbak_lastri", "Mbak Lastri (Tetangga Sumur)", [
					["res://assets/audio/voices/voice_kalirejo_mbak_lastri.ogg", "\"Mari, Mas, Mbak, silakan lewat. Sumur sini airnya langsung dari mata air kaki bukit, jadi kalau hawa gunung lagi dingin, airnya langsung kerasa kayak es.\"", 10.8],
					["res://assets/audio/voices/voice_kalirejo_mbak_lastri_v2.ogg", "\"Pagi ini air sumur kerasa lebih dingin dari biasanya, Mas. Padahal mataharinya sempat keluar sebentar, tapi angin dari kaki gunung masih terasa lembap.\"", 9.6],
				])
			return true
		"npc_talk_mas_dani":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_mas_dani_v2.ogg", -1.0)
				GameManager.push_notification("Mas Dani (Pemuda Kampung)", "\"Lagi patroli sampai ke gang sini ya, Mas Bima? Tadi pagi jalan setapak di belakang sawah kelihatan agak licin bekas hujan semalam, hati-hati kalau lewat sana.\"", 9.2)
			else:
				_play_npc_variant("mas_dani", "Mas Dani (Pemuda Kampung)", [
					["res://assets/audio/voices/voice_kalirejo_mas_dani.ogg", "\"Eh, Mas Bima sama teman-temannya mau ke sawah ya? Lurus dikit lagi sudah kelihatan saung bambunya kok, Mas Pardi tadi lewat sini bawa kotak perkakas.\"", 9.0],
					["res://assets/audio/voices/voice_kalirejo_mas_dani_v2.ogg", "\"Lagi patroli sampai ke gang sini ya, Mas Bima? Tadi pagi jalan setapak di belakang sawah kelihatan agak licin bekas hujan semalam, hati-hati kalau lewat sana.\"", 9.2],
				])
			return true
		"npc_talk_pak_eko":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_pak_eko_v2.ogg", -1.0)
				GameManager.push_notification("Pak Eko (Warga Ujung Gang)", "\"Saluran irigasi di pinggir sawah tadi pagi penuh banget habis hujan deras, Mas. Untung tanggul jalannya masih kuat jadi masih enak dilewati.\"", 10.9)
			else:
				_play_npc_variant("pak_eko", "Pak Eko (Warga Ujung Gang)", [
					["res://assets/audio/voices/voice_kalirejo_pak_eko.ogg", "\"Siang, Mas. Kalau mau ke pematang sawah, hati-hati jalannya agak becek di dekat saluran irigasi. Semoga cepat ketemu busi cadangannya ya.\"", 10.0],
					["res://assets/audio/voices/voice_kalirejo_pak_eko_v2.ogg", "\"Saluran irigasi di pinggir sawah tadi pagi penuh banget habis hujan deras, Mas. Untung tanggul jalannya masih kuat jadi masih enak dilewati.\"", 10.9],
				])
			return true
		"npc_talk_bu_ningsih":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_bu_ningsih_v2.ogg", -1.0)
				GameManager.push_notification("Bu Ningsih (Warga Lincak)", "\"Mari, Mas Bima, silakan lewat. Kalau sedang ada urusan di desa atau di Kantor Dinas, jangan lupa istirahat sebentar ya, kelihatannya jadwal dinasnya padat terus.\"", 13.0)
			else:
				_play_npc_variant("bu_ningsih", "Bu Ningsih (Warga Lincak)", [
					["res://assets/audio/voices/voice_kalirejo_bu_ningsih.ogg", "\"Mari mampir duduk dulu, Mas, Mbak. Siang-siang begini angin dari sawah enak banget buat istirahat sebentar di lincak teras.\"", 9.8],
					["res://assets/audio/voices/voice_kalirejo_bu_ningsih_v2.ogg", "\"Mari, Mas Bima, silakan lewat. Kalau sedang ada urusan di desa atau di Kantor Dinas, jangan lupa istirahat sebentar ya, kelihatannya jadwal dinasnya padat terus.\"", 13.0],
				])
			return true
		"npc_talk_bu_minah":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_bu_minah_v2.ogg", -1.0)
				GameManager.push_notification("Bu Minah (Lincak Dekat Sawah)", "\"Dari pagi tadi kabut tipis di lereng Gunung Sela belum juga naik sepenuhnya, Mas. Biasanya kalau jam segini sudah terang bersih.\"", 8.2)
			else:
				_play_npc_variant("bu_minah", "Bu Minah (Lincak Dekat Sawah)", [
					["res://assets/audio/voices/voice_kalirejo_bu_minah.ogg", "\"Sudah dekat sawah kok, Mas, tinggal lurus sedikit ke selatan. Kalau mau cari Mas Pardi, biasanya dia lagi cek saluran pompa air di pematang sana.\"", 11.0],
					["res://assets/audio/voices/voice_kalirejo_bu_minah_v2.ogg", "\"Dari pagi tadi kabut tipis di lereng Gunung Sela belum juga naik sepenuhnya, Mas. Biasanya kalau jam segini sudah terang bersih.\"", 8.2],
				])
			return true
		"npc_talk_pak_tarno":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_pak_tarno_v2.ogg", -1.0)
				GameManager.push_notification("Pak Tarno (Petani Saung Sawah)", "\"Sawah hari ini sepi, Mas, banyak petani yang cuma ngecek saluran air sebentar lalu pulang. Katanya mau siap-siap takut sore turun hujan lagi.\"", 12.0)
			else:
				_play_npc_variant("pak_tarno", "Pak Tarno (Petani Saung Sawah)", [
					["res://assets/audio/voices/voice_kalirejo_pak_tarno.ogg", "\"Mari, Mas, Mbak, istirahat dulu di saung kalau capek. Mas Pardi yang pegang pompa air ada di pematang sebelah sana lagi ngecek aliran air.\"", 11.4],
					["res://assets/audio/voices/voice_kalirejo_pak_tarno_v2.ogg", "\"Sawah hari ini sepi, Mas, banyak petani yang cuma ngecek saluran air sebentar lalu pulang. Katanya mau siap-siap takut sore turun hujan lagi.\"", 12.0],
				])
			return true
		"npc_talk_kang_ujang":
			if GameManager.current_day >= 5:
				AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_kang_ujang_v2.ogg", -1.0)
				GameManager.push_notification("Kang Ujang (Petani Saung)", "\"Hati-hati ya Mas kalau jalan sampai dekat perbatasan Dukuh Sela. Dari kemarin sore angin dari balik pepohonan sana dinginnya nggak biasa.\"", 8.8)
			else:
				_play_npc_variant("kang_ujang", "Kang Ujang (Petani Saung)", [
					["res://assets/audio/voices/voice_kalirejo_kang_ujang.ogg", "\"Wah, ramai nih bertiga jalan ke sawah! Kalau mau lihat Gunung Sela paling jelas memang dari saung sini, Mas. Cuma sore ini mendungnya turun cepat banget.\"", 11.6],
					["res://assets/audio/voices/voice_kalirejo_kang_ujang_v2.ogg", "\"Hati-hati ya Mas kalau jalan sampai dekat perbatasan Dukuh Sela. Dari kemarin sore angin dari balik pepohonan sana dinginnya nggak biasa.\"", 8.8],
				])
			return true
		"day4_talk_sari_jaka":
			if GameManager.current_day == 5 and ch1_day5_darma_desk_checked and not ch1_day5_warned_sari_jaka:
				ch1_day5_warned_sari_jaka = true
				AchievementManager.unlock("good_neighbor")
				_add_log("Hari 5 — Peringatan ke Jaka & Sari", "Bima menceritakan Foto 1996 dan kebohongan Pak Hendra. Sari & Jaka berjanji meninggalkan catatan di Halte Sektor IV jika mereka bergerak ke utara sebelum jalan ditutup.")
				GameManager.push_notification("Jaka & Sari Diperingatkan", "Mereka akan meninggalkan catatan di Halte bila segera menuju Dukuh Sela.", 4.8)
				quest_updated.emit()
				GameManager.save_game()
				return true
			if ch1_day4_desa_visited:
				return false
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
			grant_patrol_stipend("day5_ops", 40000, "Uang Operasional Polhut (Hari 5)")
			_add_log("Hari 5 — Kantor Dinas Kehutanan", "Pak Hendra bersikeras Pak Darma hanya cuti berobat dan melarang Bima ikut campur urusan Sari maupun Dukuh Sela. Ia keluar sebentar mengambil surat tugas.")
			GameManager.cutscene_requested.emit("ch1_day5_hendra_office")
		"day5_check_darma_desk":
			if not ch1_day5_office_visited or ch1_day5_darma_desk_checked:
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -12.0, 0.06)
			darma_photo_inspect_requested.emit()
			return true
		"ch1_bus_return_post":
			if GameManager.current_day == 4 and ch1_day4_desa_visited and not ch1_day4_returned_post:
				if not ch1_busi_collected:
					GameManager.push_notification("Busi Genset Belum Didapat", "Stok warung kosong! Ikuti petunjuk Pak Slamet bersama Jaka & Sari menyusuri gang kampung menuju petani pompa air di pematang sawah dulu.", 5.2)
					return false
				ch1_day4_returned_post = true
				GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.75, 14.0, 17.5)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				GameManager.cutscene_requested.emit("ch1_day4_halte_farewell")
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
		"day6_walk_to_kalirejo":
			if GameManager.current_day != 6 or not ch1_day6_halte_note_found or ch1_day6_returned_post:
				return false
			GameManager.ch1_trail_from_kalirejo = false
			GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.10, 10.5, 16.5)
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO)
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_trail_enter_kalirejo":
			if GameManager.current_day != 6 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				return false
			ch1_day6_kalirejo_visited = true
			GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.25, 10.5, 16.5)
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.DESA_PENYANGGA)
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_trail_return_post":
			if GameManager.current_day != 6 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				return false
			if ch1_day6_kalirejo_checked:
				ch1_day6_returned_post = true
			GameManager.ch1_return_from_shortcut = true
			GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.25, 10.5, 16.5)
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.POS_SEKTOR_IV)
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_knock_house_1":
			ch1_day6_houses_checked["house_1"] = true
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.06)
			GameManager.push_notification("Rumah Warga Selatan (Terkunci)", "Bima mengetuk pintu kayu... Dari balik jendela tertutup terdengar bisikan gemetar: \"Jangan buka pintu, Mas... kabut dari Gunung Sela sudah turun sejak subuh!\"", 8.0)
			if ch1_day6_houses_checked.size() >= 2 and not ch1_day6_kalirejo_checked:
				ch1_day6_kalirejo_checked = true
				_add_log("Hari 6 - Desa Kalirejo Mengunci Diri", "Bima memotong jalan lewat hutan hingga tembus di pematang sawah kaki Gunung Sela. Hampir seluruh warga Kalirejo mengunci pintu ketakutan; tidak ada bantuan yang bisa diharapkan dari desa.")
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_knock_house_2":
			ch1_day6_houses_checked["house_2"] = true
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.06)
			GameManager.push_notification("Rumah Warga Tengah Gang (Terkunci)", "Bima mengetuk keras pintu depan... Hanya terdengar suara palang kayu digeser makin rapat dari dalam, lalu sunyi total.", 7.5)
			if ch1_day6_houses_checked.size() >= 2 and not ch1_day6_kalirejo_checked:
				ch1_day6_kalirejo_checked = true
				_add_log("Hari 6 - Desa Kalirejo Mengunci Diri", "Bima memotong jalan lewat hutan hingga tembus di pematang sawah kaki Gunung Sela. Hampir seluruh warga Kalirejo mengunci pintu ketakutan; tidak ada bantuan yang bisa diharapkan dari desa.")
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_knock_house_3":
			ch1_day6_houses_checked["house_3"] = true
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.06)
			GameManager.push_notification("Rumah Warga Dekat Warung (Terkunci)", "Tidak ada sahutan sama sekali. Tirai jendela tertutup rapat dan teras rumah dingin berembun meski masih siang.", 7.5)
			if ch1_day6_houses_checked.size() >= 2 and not ch1_day6_kalirejo_checked:
				ch1_day6_kalirejo_checked = true
				_add_log("Hari 6 - Desa Kalirejo Mengunci Diri", "Bima memotong jalan lewat hutan hingga tembus di pematang sawah kaki Gunung Sela. Hampir seluruh warga Kalirejo mengunci pintu ketakutan; tidak ada bantuan yang bisa diharapkan dari desa.")
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day6_return_post_shortcut":
			if GameManager.current_day != 6 or not ch1_day6_kalirejo_checked or ch1_day6_returned_post:
				return false
			GameManager.ch1_trail_from_kalirejo = true
			GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.10, 11.0, 16.5)
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO)
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day7_check_halte_fog":
			if GameManager.current_day != 7 or ch1_day7_halte_checked:
				return false
			ch1_day7_halte_checked = true
			_add_log("Hari 7 - Halte Mati", "Halte Sektor IV diselimuti kabut tebal tanpa satu pun kendaraan melintas. Tidak ada jalan pulang ke selatan.")
			GameManager.cutscene_requested.emit("ch1_day7_halte_fog")
			quest_updated.emit()
			GameManager.save_game()
			return true
		"day7_check_north_gate":
			if GameManager.current_day != 7 or not ch1_day7_halte_checked or ch1_day7_gate_checked:
				return false
			ch1_day7_gate_checked = true
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.14)
			_add_log("Hari 7 - Gerbang Utara", "Gembok Gerbang Hutan Larangan masih terkunci di siang hari, namun penuh bekas cakaran baru dan suara bisikan dari balik kabut.")
			GameManager.cutscene_requested.emit("ch1_day7_gate_check")
			quest_updated.emit()
			GameManager.save_game()
			return true

		"enter_chapter_2":
			if GameManager.ch2_returned_to_post:
				GameManager.push_notification("Lapor ke Radio HT", "Kamu sudah membawa bukti dari Hutan Larangan. Laporkan temuanmu lewat Radio HT di pos untuk melanjutkan pencarian ke Dukuh Sela!", 5.0)
				return false
			# Patroli Polhut siang hari ke Hutan Larangan khusus Hari 3 setelah bekal 6/6 terkumpul
			if GameManager.current_day == 3 and get_ch1_forage_count() >= 6 and not ch1_day3_forest_patrol_done and GameManager.is_peaceful_daytime():
				var play_d3_enter_cs: bool = (GameManager.current_day == 3 and not ch1_day3_forest_patrol_started)
				if play_d3_enter_cs:
					ch1_day3_forest_patrol_started = true
				GameManager.ch2_day_patrol_mode = true
				GameManager.ch2_zone = GameManager.ForestZone.LOOP_FOREST
				GameManager.ch2_loop_count = 0
				AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg")
				_add_log("Patroli Siang Hutan Larangan", "Memasuki kawasan Hutan Larangan di siang hari untuk mengecek 3 patok batas bioma (Jurang Akar, Rawa Kabut, Rimba Pembalak).")
				GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
				quest_updated.emit()
				if play_d3_enter_cs:
					GameManager.cutscene_requested.emit("ch1_day3_forest_patrol_enter")
				else:
					GameManager.push_notification("Patroli Polhut: Hutan Larangan", "Kawasan hutan terbuka untuk patroli siang. Cek 3 patok batas bioma lalu kembali lewat gerbang.", 5.5)
				return true
			if not is_ch1_gate_unlocked():
				GameManager.push_notification(
					"Gerbang Hutan Larangan Terkunci",
					"Selesaikan alur tugas di pos terlebih dahulu: " + get_active_objective(),
					5.0
				)
				return false
			GameManager.ch2_day_patrol_mode = false
			if not ch2_clue_pembalak and not ch2_clue_jurang and not ch2_clue_rawa and not ch2_final_log_found:
				GameManager.ch2_visited_biomes.clear()
				GameManager.ch2_cave_biome = 0
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg")
			_add_log("Hutan Larangan", "Memasuki Hutan Larangan untuk mencari petunjuk & Pemancar Darurat Pak Darma.")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
			quest_updated.emit()
			GameManager.save_game()
			return true

		# === HARI 3 PATROLI SIANG 3 BIOMA HUTAN LARANGAN ===
		"day3_patok_jurang", "day3_patok_rawa", "day3_patok_rimba":
			var pk_key: String = "jurang" if action_id == "day3_patok_jurang" else ("rawa" if action_id == "day3_patok_rawa" else "rimba")
			if ch1_day3_biome_patoks.has(pk_key):
				return false
			ch1_day3_biome_patoks[pk_key] = true
			var pk_cnt: int = ch1_day3_biome_patoks.size()
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -6.0, 0.05)
			var pk_title: String = "Patok Sektor IV-A (Jurang Akar)"
			var pk_line: String = "Bima: \"Patok Sektor IV-A di Jurang Akar masih berdiri utuh, cat nomornya cuma agak ketutup lumut. Jalurnya masih aman dilewati kalau siang.\""
			var pk_voice: String = "res://assets/audio/voices/voice_ch1_day3_patok_jurang.ogg"
			if pk_key == "rawa":
				pk_title = "Patok Sektor IV-B (Rawa Kabut)"
				pk_line = "Bima: \"Patok Sektor IV-B di pinggir Rawa Kabut aman. Tanahnya lumayan becek, tapi batas rawanya masih kelihatan jelas.\""
				pk_voice = "res://assets/audio/voices/voice_ch1_day3_patok_rawa.ogg"
			elif pk_key == "rimba":
				pk_title = "Patok Sektor IV-C (Rimba Pembalak)"
				pk_line = "Bima: \"Patok Sektor IV-C di bekas jalur pembalak masih ada, cuma agak miring sedikit. Bekas tebangan lamanya sudah mulai ketutup semak baru.\""
				pk_voice = "res://assets/audio/voices/voice_ch1_day3_patok_rimba.ogg"
			_add_log("Patroli Siang: %s (%d/3)" % [pk_title, pk_cnt], pk_line)
			if pk_cnt >= 3:
				AudioManager.play_voice_sequence([pk_voice, "res://assets/audio/voices/voice_ch1_day3_patrol_all_done.ogg"], -1.0)
				GameManager.push_notification("Semua Patok Batas Dicek (3/3)", pk_line + " Kembali ke Persimpangan lalu pulang ke Pos Sektor IV.", 9.5)
			else:
				AudioManager.play_voice(pk_voice, -1.0)
				GameManager.push_notification("%s (%d/3)" % [pk_title, pk_cnt], pk_line, 8.5)
			quest_updated.emit()
			GameManager.save_game()
			return true

		# === CHAPTER 2 — MURNI PETUNJUK ===
		"ch2_clue_pembalak":
			if ch2_clue_pembalak:
				return false
			ch2_clue_pembalak = true
			GameManager.sync_ch2_biome_progression()
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.04)
			_add_log("Catatan Kamp Pembalak", "Para pembalak menebang pohon batas keramat, lalu diteror tiap kali langit tiba-tiba gelap pekat & kabut turun.")
			GameManager.cutscene_requested.emit("clue_pembalak")

		"ch2_clue_jurang":
			if ch2_clue_jurang:
				return false
			ch2_clue_jurang = true
			GameManager.sync_ch2_biome_progression()
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_ch2_tape.ogg")
			_add_log("Lencana & Peringatan Pak Darma", "Peringatan Pak Darma: Matikan senter & diam saat langit mendadak gelap; mengendap-endaplah di dalam gua!")
			GameManager.cutscene_requested.emit("clue_jurang")

		"ch2_clue_rawa":
			if ch2_clue_rawa:
				return false
			ch2_clue_rawa = true
			GameManager.sync_ch2_biome_progression()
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
			_add_log("Petunjuk Terakhir Pak Darma (Jalur Gua)", "Catatan terakhir Pak Darma: di persimpangan gua ada tiga lorong. Jangan masuk lorong kiri (sesajen) atau lorong lurus (berair), keduanya buntu. Ikuti lorong KANAN bertanda lentera pecah & kain merah pudar menuju celah keluar ke Dukuh Sela.")
			GameManager.horror_pulse.emit(0.7)
			GameManager.cutscene_requested.emit("clue_final_log")

		"ch2_cave_exit_sela":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2:
				return false
			if not ch2_final_log_found:
				GameManager.push_notification("Celah Gua Gelap", "Terlalu berisiko keluar tanpa catatan jalur Pak Darma. Ambil dulu Buku Log Terakhir Pak Darma di ruang persimpangan gua.", 5.0)
				return false
			ch2_escaped = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -5.0, 0.05)
			_add_log("Tembus Celah Gua ke Dukuh Sela", "Mengikuti petunjuk terakhir Pak Darma lewat lorong kanan gua, Bima menembus celah tebing menuju Jalur Jurang Kabut arah Dukuh Sela.")
			quest_updated.emit()
			GameManager.save_game()
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2B)
			return true

		# === RAHASIA SENJATA REGU 1996 (CH2 -> CH5 -> CH7) ===
		"ch2_armory_key":
			if ch2_armory_key_found:
				return false
			if not is_armory_secret_unlocked():
				GameManager.push_notification("Kotak Besi Berkarat", "Terkunci rapat oleh segel dinas lama.", 3.0)
				return false
			ch2_armory_key_found = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -6.0, 0.05)
			_add_log("Rahasia Regu 1996 - Kunci Lemari Senjata", "Menemukan Kunci Gembok Lemari Senjata Pos Induk di ceruk tersembunyi Jurang Akar. Hanya bisa dibuka saat darurat di Ruang Arsip Pos Induk (Bab 5).")
			GameManager.push_notification("Item Rahasia Didapat!", "Kunci Lemari Senjata Regu 1996 disimpan ke tas.", 4.6)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch5_armory_locker":
			if ch5_handgun_found:
				return false
			if not ch2_armory_key_found:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -6.0, 0.05)
				GameManager.push_notification("Lemari Senjata Terkunci", "Gembok baja Regu 1996. Butuh kunci khusus yang hilang di Jurang Akar.", 4.0)
				return false
			if not GameManager.ch5_archive_1966_found:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -6.0, 0.05)
				GameManager.push_notification("Kunci Elektronik Aktif", "Kunci darurat lemari hanya terlepas otomatis bila listrik Pos Induk padam!", 4.2)
				return false
			ch5_handgun_found = true
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_handgun_rack.ogg", -4.0, 0.04)
			_add_log("Rahasia Regu 1996 - Pistol Dinas (Kosong)", "Mengambil Pistol Dinas Polhut 1996 (HK USP 9mm) dari lemari besi saat listrik padam. Magasinnya kosong; cari amunisi sisa milik Pak Darma di dekat Pendopo Petilasan.")
			GameManager.push_notification("Pistol Dinas Polhut 1996 (Kosong)", "Masuk ke Equipment! Cari magasin 9mm Pak Darma di gerbang Bab 7 untuk menggunakannya.", 5.2)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch7_pickup_handgun_ammo":
			if ch7_handgun_ammo_found or not ch5_handgun_found:
				return false
			ch7_handgun_ammo_found = true
			handgun_ammo = 5
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_handgun_rack.ogg", -3.0, 0.03)
			_add_log("Warisan Regu 1996 - Pistol Siap Pakai", "Menemukan magasin 9mm berisi 5 peluru di tas lapangan Pak Darma. Pistol Dinas Polhut 1996 kini siap digunakan di Pendopo Petilasan!")
			GameManager.push_notification("Pistol Dinas Siap! (5 Peluru)", "Gunakan tombol Pistol di HUD (atau tombol 3) untuk menembak Penunggu & Boss!", 5.5)
			inventory_updated.emit()
			quest_updated.emit()
			GameManager.save_game()
			return true

		"ch2_exit_gate":
			if GameManager.ch2_day_patrol_mode:
				AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.05)
				if GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST:
					GameManager.return_to_forest_crossroads()
					quest_updated.emit()
					return true
				var completed_d3_now: bool = (GameManager.current_day == 3 and ch1_day3_biome_patoks.size() >= 3 and not ch1_day3_forest_patrol_done)
				if completed_d3_now:
					ch1_day3_forest_patrol_done = true
					grant_patrol_stipend("day3_forest_patrol_3biomes", 25000, "Insentif patroli 3 patok batas Hutan Larangan")
					_add_log("Patroli 3 Bioma Selesai", "Ketiga patok batas sektor di Jurang Akar, Rawa Kabut, dan Rimba Pembalak selesai diperiksa di siang hari tanpa kendala.")
				GameManager.ch2_day_patrol_mode = false
				GameManager.ch1_return_at_north_gate = true
				GameManager.ch1_sub_zone = GameManager.Ch1SubZone.POS_SEKTOR_IV
				GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_1)
				quest_updated.emit()
				GameManager.save_game()
				if completed_d3_now:
					GameManager.cutscene_requested.emit("ch1_day3_forest_patrol_done")
				else:
					GameManager.push_notification("Kembali ke Pos Sektor IV", "Kamu kembali ke halaman Pos Sektor IV.", 4.5)
				return true
			if ch2_final_log_found:
				GameManager.push_notification("Celah Keluar Ada di Dalam Gua", "Catatan Pak Darma menunjuk celah keluar lewat lorong KANAN di dalam gua (lentera pecah & kain merah). Kembali ke dalam gua!", 5.5)
				return false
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
			GameManager.save_game()
			return true

		"sub_barricade_ch3_lereng", "sub_barricade_ch4_sinyal", "sub_barricade_ch5_genset":
			var b_key: String = action_id.replace("sub_barricade_", "")
			if bool(subzone_barricades.get(b_key, false)):
				return false
			subzone_barricades[b_key] = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -5.0, 0.06)
			GameManager.push_notification("Barikade Terpasang!", "Pintu depan diganjal rapat. Ambil berkas secepatnya lalu kabur lewat rute belakang!", 4.8)
			subzone_barricade_triggered.emit(b_key)
			quest_updated.emit()
			GameManager.save_game()
			return true

		"sub_escape_ch3_lereng", "sub_escape_ch4_sinyal", "sub_escape_ch5_genset":
			var e_key: String = action_id.replace("sub_escape_", "")
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -5.0, 0.08)
			subzone_escape_triggered.emit(e_key)
			return true

		"ch2b_enter_dukuh_sela":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2B:
				return false
			_add_log("Tiba di Gapura Dukuh Sela", "Setelah menyeberangi Jembatan Gantung Jurang Kabut, Bima akhirnya mencapai gerbang Desa Kosong Dukuh Sela.")
			quest_updated.emit()
			GameManager.save_game()
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_3)
			return true

		# === CHAPTER 3: Desa Kosong Dukuh Sela (7 Babak Investigasi & Puzzle) ===
		"ch3_kentongan":
			ch3_kentongan_rung = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -4.0, 0.04)
			if is_ch3_clues_done() and not ch3_kentongan_signal_done:
				ch3_kentongan_strikes += 1
				if ch3_kentongan_strikes == 1:
					GameManager.push_notification("Sandi Kentongan (1/3)", "Tung! Gema pertama memecah kabut Dukuh Sela. Pukul 2 kali lagi untuk Sandi Aman Warga.", 4.5)
				elif ch3_kentongan_strikes == 2:
					AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -8.0, 0.05)
					GameManager.push_notification("Sandi Kentongan (2/3)", "Tung! Tangisan samar di arah Langgar Tua mendadak berhenti. Satu ketukan lagi...", 4.5)
				else:
					ch3_kentongan_signal_done = true
					AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -5.0, 0.03)
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch3_kentongan_done.ogg", -1.0)
					GameManager.horror_pulse.emit(0.45)
					_add_log("Sandi Kentongan Terjawab", "Tiga ketukan kentongan (Sandi Aman Warga) membuat penyintas di Langgar Tua Barat berani membuka pintu persembunyiannya.")
					GameManager.push_notification("Sandi Aman Warga (3/3)!", "Pintu belakang Langgar Tua di barat terdengar terbuka pelan. Seseorang berani keluar menemuimu!", 6.5)
			else:
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -8.0, 0.06)
				GameManager.horror_pulse.emit(0.30)
				GameManager.push_notification("Kentongan Gardu Ronda", "Suara kentongan tua menggema di desa kosong... sesuatu berbisik dari balik kabut.", 4.5)

		"ch3_clue_daftar":
			if ch3_clue_daftar:
				return false
			ch3_clue_daftar = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Balai Desa Tua", "Buku daftar warga berhenti di tanggal 14: 18 nama dicoret tinta merah ('tidak mengungsi, diambil'). Catatan sampul: 'Sandi Aman Warga: pukul kentongan Gardu Ronda 3 kali agar warga di Langgar berani keluar.'")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Warga Bersembunyi di Langgar!", "Terdengar tangisan di barat, tapi pintu dikunci dari dalam. Bunyikan Sandi Aman Warga (3 ketukan kentongan di Gardu Ronda)!", 7.5)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "18 nama dicoret tinta merah & catatan Sandi Kentongan 3 ketukan ditemukan!", 5.5)

		"ch3_clue_pesan":
			if ch3_clue_pesan:
				return false
			ch3_clue_pesan = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.0, 0.04)
			_add_log("Rumah Selatan-Barat", "Pesan terakhir warga: 'Kalau kabut turun, lari ke Langgar dan tunggu 3 ketukan kentongan. Sebelum hilang, Pak Kades mengunci bukti perjanjian 1966 di Peti Arsip Balai Desa.'")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Warga Bersembunyi di Langgar!", "Terdengar tangisan di barat, tapi pintu dikunci dari dalam. Bunyikan Sandi Aman Warga (3 ketukan kentongan di Gardu Ronda)!", 7.5)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "Pesan warga: tunggu 3 ketukan kentongan & Pak Kades mengunci arsip 1966 di Balai Desa.", 5.5)

		"ch3_clue_sesajen":
			if ch3_clue_sesajen:
				return false
			ch3_clue_sesajen = true
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_scratch_wood.ogg", -6.0, 0.05)
			_add_log("Sumur Tua Berlumut", "Jejak sesajen kemenyan dingin dengan goresan lama buatan 1996 bertuliskan '15 TAHUN' (1966, 1981, 1996). Hingga 1996 sudah tiga kali pergantian penjaga, dan nama ketiga bukan warga desa.")
			if is_ch3_clues_done():
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -6.0, 0.04)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification("Warga Bersembunyi di Langgar!", "Terdengar tangisan di barat, tapi pintu dikunci dari dalam. Bunyikan Sandi Aman Warga (3 ketukan kentongan di Gardu Ronda)!", 7.5)
			else:
				GameManager.push_notification("Petunjuk Dukuh Sela (%d/3)" % get_ch3_clue_count(), "Goresan '15 TAHUN' (1966-1981-1996) ditemukan di tepi sumur!", 5.5)

		"ch3_note_klinik":
			if ch3_note_klinik_read:
				return false
			ch3_note_klinik_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch3_note_klinik.ogg", -1.0)
			_add_log("Catatan Bidan Desa", "Tiga malam sebelum desa kosong, semua warga mengigau mendengar suara peluit lori kayu 1966 dari arah stasiun utara. Siapa pun yang menjawab suara itu langsung hilang saat fajar.")
			GameManager.push_notification("Catatan Bidan Desa", "Warga mengaku mendengar suara peluit lori kayu 1966 dari utara sebelum menghilang.", 6.0)

		"ch3_note_kades":
			if ch3_note_kades_read:
				return false
			ch3_note_kades_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch3_note_kades.ogg", -1.0)
			_add_log("Surat Robek Pak Kades", "'Orang berseragam hijau dari Pos Induk mengancam desa agar tutup mulut soal Regu Polhut 1996 yang tewas di Rawa Paku Bumi. Jika terjadi apa-apa padaku, buka peti besi di Balai Desa!'")
			GameManager.push_notification("Surat Robek Pak Kades", "Pak Kades diancam pejabat Pos Induk agar membungkam tragedi Regu Polhut 1996!", 6.5)

		"ch3_enter_ladang":
			if ch3_hendra_arrived:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Gerbang Segel sudah pecah! Segera tentukan pilihan akhir di Dukuh Sela!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.LADANG_TEMBAKAU)
			GameManager.push_notification("Ladang Tembakau & Gudang Pengeringan", "Jejak kaki warga mengarah ke los pengeringan tembakau di ujung ladang berkabut.", 5.0)

		"ch3_enter_sendang":
			if ch3_hendra_arrived:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Gerbang Segel sudah pecah! Segera tentukan pilihan akhir di Dukuh Sela!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.PEMAKAMAN_SENDANG)
			GameManager.push_notification("Pemakaman Tua & Sendang Keramat", "Hawa dingin menusuk dari balik nisan tua menuju mata air Sendang 1966.", 5.0)

		"ch3_enter_lereng":
			if ch3_hendra_arrived:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Gerbang Segel sudah pecah! Segera tentukan pilihan akhir di Dukuh Sela!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.POS_LERENG_SELATAN)
			GameManager.push_notification("Jalan Lereng & Pos Ronda Selatan", "Jalan keluar selatan diblokir barikade Dinas Kehutanan di dekat pos ronda tua.", 5.0)

		"ch3_return_hub_from_ladang":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.DUKUH_SELA_HUB, 1)
			GameManager.push_notification("Alun-Alun Dukuh Sela", "Kembali ke pemukiman Dukuh Sela dari arah Ladang Tembakau Barat.", 4.0)

		"ch3_return_hub_from_sendang":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.DUKUH_SELA_HUB, 2)
			GameManager.push_notification("Alun-Alun Dukuh Sela", "Kembali ke pemukiman Dukuh Sela dari arah Pemakaman Tua Timur.", 4.0)

		"ch3_return_hub_from_lereng":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -7.0, 0.05)
			GameManager.set_ch3_sub_zone(GameManager.Ch3SubZone.DUKUH_SELA_HUB, 3)
			GameManager.push_notification("Alun-Alun Dukuh Sela", "Kembali ke pemukiman Dukuh Sela dari arah Pos Ronda Lereng Selatan.", 4.0)

		"ch3_ladang_log_pengungsi":
			if ch3_ladang_done:
				return false
			ch3_ladang_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Catatan Pengungsi Ladang Tembakau", "Malam listrik padam, puluhan warga sempat bersembunyi di Los Pengeringan Tembakau. Mereka menulis bahwa kabut turun dari arah Sendang Timur tepat pukul 18:15 sebelum semua suara mendadak hilang.")
			GameManager.push_notification("Temuan Ladang Tembakau (%d/3)" % get_ch3_subzone_done_count(), "Warga sempat mengungsi di los ini sebelum kabut turun pukul 18:15 dari arah Sendang.", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch3_ladang_supply_crate":
			if ch3_ladang_supply_taken:
				return false
			ch3_ladang_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 45.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.heal_and_feed(0.0, 22.0, 20.0)
			GameManager.push_notification("Peti Logistik Ladang", "Baterai senter terisi +45% dan perbekalan darurat memulihkan stamina.", 5.0)

		"ch3_sendang_prasasti":
			if ch3_sendang_done:
				return false
			ch3_sendang_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Prasasti Sendang Sela 1966", "Ukiran batu mencatat perjanjian lama tahun 1966: 18 nama keluarga pendiri dan siklus 15 tahun yang jatuh tepat saat lonceng magrib berhenti pukul 18:15. Kombinasi 1815 ini cocok dengan gembok Peti Arsip Kades di Balai Desa.")
			GameManager.push_notification("Prasasti Sendang 1966 (%d/3)" % get_ch3_subzone_done_count(), "Ditemukan ukiran perjanjian 1966 dan kode waktu 18:15 (1815) untuk Peti Arsip Kades!", 6.5)
			GameManager.cutscene_requested.emit("ch3_sub_sendang_reveal")
			quest_updated.emit()
			GameManager.save_game()

		"ch3_sendang_darma_bag":
			if ch3_sendang_bag_read:
				return false
			ch3_sendang_bag_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Lentera Rusak Pak Darma (Sendang)", "Di samping lentera pecah milik Pak Darma terselip sobekan catatan: 'Segel di Sendang sudah retak. Hendra memblokir jalan lereng selatan agar tidak ada yang keluar melapor.'")
			GameManager.push_notification("Jejak Pak Darma di Sendang", "Pak Darma sempat kemari dan mencatat bahwa Pak Hendra memblokir jalan lereng selatan.", 6.0)

		"ch3_pos_hendra_memo":
			if ch3_lereng_done:
				return false
			ch3_lereng_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Surat Perintah Pak Hendra (Pos Lereng)", "Surat resmi berstempel Pos Induk ditandatangani Pak Hendra: seluruh regu patroli dilarang memasuki Dukuh Sela dan akses lereng selatan wajib dirantai hingga pengumuman lebih lanjut.")
			GameManager.push_notification("Surat Perintah Pak Hendra (%d/3)" % get_ch3_subzone_done_count(), "Terbukti Pak Hendra sengaja menghentikan patroli dan menutup akses Dukuh Sela!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch3_pos_supply_box":
			if ch3_pos_supply_taken:
				return false
			ch3_pos_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.heal_and_feed(35.0, 0.0, 0.0)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 35.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Peti Cadangan Polhut", "Obat darurat (+35 HP) dan baterai cadangan (+35%) berhasil diambil.", 5.0)

		"ch3_talk_sari":
			if not is_ch3_clues_done() or not ch3_kentongan_signal_done or ch3_talked_sari:
				return false
			ch3_talked_sari = true
			_add_log("Sari (Langgar Tua)", "Warga tidak semuanya pergi — Wono Peteng meminta penjaga pengganti tiap 15 tahun. Pak Darma sengaja memancingmu ke sini! Cari Jaka di dekat Gudang Kayu Timur.")
			GameManager.cutscene_requested.emit("ch3_sari_found")

		"ch3_talk_jaka":
			if not ch3_talked_sari or ch3_talked_jaka:
				return false
			ch3_talked_jaka = true
			AudioManager.play_voice("res://assets/audio/voices/voice_jaka_ch3.ogg")
			_add_log("Jaka (Gudang Timur)", "Laporan cuti Pak Darma palsu — tim penyegel Pak Hendra menuju Dukuh Sela! Jaka berbisik: 'Buka Peti Arsip Kades di Balai Desa dulu! Kodenya: jumlah nama yang dicoret di Buku Daftar + siklus tahun di Sumur Tua.'")
			GameManager.cutscene_requested.emit("ch3_jaka_found")

		"ch3_kades_lockbox":
			if ch3_kades_box_opened:
				return false
			if not ch3_talked_jaka:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -5.0, 0.04)
				GameManager.push_notification("Peti Arsip Terkunci", "Peti besi ini digembok 4 angka. Cari penyintas di desa dulu untuk tahu kombinasi kodenya.", 5.0)
				return false
			if get_ch3_subzone_done_count() < 3:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -5.0, 0.04)
				GameManager.push_notification("Bukti Belum Lengkap (%d/3)" % get_ch3_subzone_done_count(), "Kunjungi Ladang Tembakau, Pemakaman & Sendang, serta Pos Lereng untuk mengumpulkan semua bukti dan kode.", 5.5)
				return false
			keypad_puzzle_requested.emit(
				"ch3_kades_lockbox",
				"PETI ARSIP KADES (1966)",
				"Petunjuk Jaka: gabungkan 2 digit jumlah nama warga yang dicoret tinta merah di Buku Daftar + 2 digit siklus tahun pergantian penjaga di Sumur Tua.",
				"1815"
			)
			return true

		"ch3_confront_darma":
			if not ch3_talked_jaka or not ch3_kades_box_opened or ch3_confronted_darma:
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
			var sari_ch4_note: String = "Meski Bima sempat mengejar Pak Hendra di Dukuh Sela, Sari dan Jaka berhasil lolos lewat lereng timur dan menyusul ke Stasiun Loko. Sari kini merawat luka Jaka sambil mengawasi kabut selatan." if GameManager.ch3_choice == "chase_hendra" else "Sari berjaga di dinding kayu sambil merawat luka Jaka dan mengawasi kabut selatan agar Bima bisa aman mencari petunjuk."
			_add_log("Sari (Stasiun Loko)", sari_ch4_note)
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

		"ch4_clue_depot_log":
			if not ch4_chase_completed or ch4_clue_depot_log:
				return false
			ch4_clue_depot_log = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch4_depot_log.ogg", -1.0)
			_add_log(
				"Manifest Penutupan Jalur 1966",
				"Ditemukan di meja kerja Depo Loko Tua: Jalur lori kayu resmi ditutup mendadak pada 14 Oktober 1966 atas perintah Pos Induk. Catatan kaki di pojok halaman menyebut: 'Sandi kunci wesel: 2 digit tahun tutup + 2 digit nomor lokomotif terakhir. Buku masinis tertinggal di Gerbong Timur #1.'"
			)
			GameManager.push_notification(
				"Clue Sandi #1: Tahun 1966",
				"2 digit pertama sandi panel wesel: 66. Cari nomor lokomotif terakhir di Gerbong Kayu Timur #1!",
				7.0
			)

		"ch4_clue_carriage_note":
			if not ch4_chase_completed or ch4_clue_carriage_note:
				return false
			ch4_clue_carriage_note = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch4_carriage_note.ogg", -1.0)
			GameManager.horror_pulse.emit(0.35)
			_add_log(
				"Catatan Masinis Terakhir (Gerbong #1)",
				"'Loko No. 04 mati total tepat di mulut terowongan saat sirene penutupan dibunyikan. Gerbang besi sudah dikunci dari luar! Dan suara peluit kereta di kabut itu bukan milik kami... makhluk itu menirunya untuk memancing pekerja keluar gerbong.'"
			)
			GameManager.push_notification(
				"Clue Sandi #2: Loko No. 04",
				"2 digit terakhir sandi panel wesel: 04. Gabungkan dengan tahun penutupan jalur (1966) di Pos Jaga Rel!",
				7.0
			)

		"ch4_clue_brake_key":
			if not ch4_chase_completed or ch4_brake_key_taken:
				return false
			ch4_brake_key_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch4_brake_key.ogg", -1.0)
			_add_log(
				"Kunci Rem Lori & Catatan Regu Polhut 1996",
				"Di Gerbong Timur #2 ditemukan Kunci Pelepas Rem Lori beserta sobekan laporan Regu Polhut 1996: 'Kami sempat sampai di Stasiun Loko, tapi rem lori disabotase dan dikunci dari dalam sebelum kami tiba. Kami terpaksa mundur ke Rawa Paku Bumi...'"
			)
			GameManager.push_notification(
				"Kunci Pelepas Rem Diambil",
				"Kunci rem lori & catatan Regu Polhut 1996 didapat! Sekarang lori kayu di rel utama bisa didorong.",
				6.5
			)

		"ch4_note_telegraph":
			if not ch4_chase_completed or ch4_note_telegraph_read:
				return false
			ch4_note_telegraph_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch4_note_telegraph.ogg", -1.0)
			GameManager.horror_pulse.emit(0.42)
			_add_log(
				"Transkrip Telegram Darurat 14 Okt 1966",
				"Diterima di meja telegraf Pos Jaga Rel dari Pos Induk Kehutanan: 'SEGEL GERBANG TEROWONGAN SEKARANG. KUNCI TUAS WESEL. BIARKAN PENUMPANG LOKO 04 DI DALAM. JANGAN ADA SAKSI KELUAR SEKTOR IV.'"
			)
			GameManager.push_notification(
				"Arsip Telegram 1966",
				"Pos Induk sengaja menyegel terowongan dan mengorbankan pekerja Loko 04 pada 1966. Dicatat di Logbook.",
				7.0
			)

		"ch4_lever_switch":
			if not is_ch4_briefing_done() or not ch4_car_inspected or ch4_lever_pulled:
				return false
			if not ch4_signal_unlocked and get_ch4_subzone_done_count() < 3:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
				GameManager.push_notification(
					"Bukti Sektor Stasiun Belum Lengkap (%d/3)" % get_ch4_subzone_done_count(),
					"Selesaikan investigasi 3 sub-zona (Jalur Gerbong, Gardu Sinyal, Bengkel Loko) sebelum membuka panel tuas wesel!",
					6.0
				)
				return false
			if not ch4_signal_unlocked:
				var hint_parts: Array[String] = []
				if ch4_clue_depot_log:
					hint_parts.append("Tahun tutup jalur: 1966")
				else:
					hint_parts.append("2 digit awal: cek Manifest 1966 di meja kerja Depo Loko Tua")
				if ch4_clue_carriage_note:
					hint_parts.append("Lokomotif terakhir: No. 04")
				else:
					hint_parts.append("2 digit akhir: cek Catatan Masinis di Gerbong Kayu Timur #1")
				keypad_puzzle_requested.emit(
					"ch4_signal_lockbox",
					"GEMBOK PANEL TUAS WESEL",
					"Masukkan 4 digit sandi (Tahun Tutup + No. Loko).
" + " | ".join(hint_parts),
					"6604"
				)
				return true
			ch4_lever_pulled = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -3.0, 0.04, "res://assets/audio/sfx/door_lock.ogg")
			GameManager.emit_noise(Vector3(-11.5, 0.0, -26.0), 34.0, "lever")
			_add_log("Pos Jaga Rel", "Tuas wesel ditarik dengan dentang keras! Jalur rel kini lurus mengarah ke gerbang besi terowongan utara.")
			GameManager.cutscene_requested.emit("ch4_lever_switch")

		"ch4_lorry_push":
			if not ch4_lever_pulled or ch4_lorry_stage >= 3:
				return false
			if not ch4_brake_key_taken:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
				GameManager.push_notification(
					"Rem Lori Terkunci!",
					"Roda lori kayu digembok sabotase! Cari Kunci Pelepas Rem di Gerbong Kayu Timur #2 terlebih dahulu.",
					6.0
				)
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

		"ch4_enter_gerbong":
			if not ch4_chase_completed:
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.JALUR_GERBONG)
			GameManager.push_notification("Jalur Rel Mati & Deretan Gerbong Kayu", "Rel cabang timur yang dipenuhi gerbong kargo kayu peninggalan proyek 1966.", 5.0)

		"ch4_return_hub_from_gerbong":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.STASIUN_HUB, 1)
			GameManager.push_notification("Stasiun Loko Tua", "Kembali ke peron utama Stasiun Loko Tua dari jalur gerbong timur.", 4.0)

		"ch4_enter_sinyal":
			if not ch4_chase_completed:
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.MENARA_SINYAL)
			GameManager.push_notification("Bukit Gardu Sinyal & Rumah Wesel", "Gardu sinyal kayu bertingkat di bukit barat yang mengawasi seluruh lintasan depo.", 5.0)

		"ch4_return_hub_from_sinyal":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.STASIUN_HUB, 2)
			GameManager.push_notification("Stasiun Loko Tua", "Kembali ke peron utama Stasiun Loko Tua dari Bukit Gardu Sinyal.", 4.0)

		"ch4_enter_bengkel":
			if not ch4_chase_completed:
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.BENGKEL_LOKO)
			GameManager.push_notification("Bengkel Lokomotif & Gudang Batu Bara", "Bangsal perbaikan loko uap dan bunker batu bara di ujung barat laut depo.", 5.0)

		"ch4_return_hub_from_bengkel":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch4_sub_zone(GameManager.Ch4SubZone.STASIUN_HUB, 3)
			GameManager.push_notification("Stasiun Loko Tua", "Kembali ke peron utama Stasiun Loko Tua dari Bengkel Lokomotif.", 4.0)

		"ch4_gerbong_manifest_log":
			if ch4_gerbong_done:
				return false
			ch4_gerbong_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Manifest Gerbong Kargo 1966", "Daftar muatan Gerbong #04 mencatat pengiriman peti besi bersegel merah dari Rawa Paku Bumi menuju Pos Induk Kehutanan. Tujuh pekerja rel tidak pernah kembali setelah perjalanan malam ketiga.")
			GameManager.push_notification("Manifest Gerbong #04 (%d/3)" % get_ch4_subzone_done_count(), "Arsip pengiriman peti bersegel 1966 dari Rawa Paku Bumi ke Pos Induk ditemukan!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch4_gerbong_supply_drum":
			if ch4_gerbong_supply_taken:
				return false
			ch4_gerbong_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 40.0)
			add_consumable("battery_alkaline", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Baterai & Perbekalan Gerbong", "Ditemukan baterai senter cadangan (+40% daya) di dekat drum oli jalur mati.", 5.0)

		"ch4_sinyal_telegraph_1996":
			if ch4_sinyal_done:
				return false
			ch4_sinyal_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Pita Telegraf Gardu Sinyal 1996", "Transmisi darurat operator gardu barat: 'Regu Polhut 1996 terputus di tikungan Rawa Paku Bumi. Atasan memerintahkan wesel utara dikunci dan lampu sinyal dimatikan total agar tak ada saksi.'")
			GameManager.push_notification("Pita Telegraf 1996 (%d/3)" % get_ch4_subzone_done_count(), "Bukti perintah penguncian wesel utara untuk menutupi tragedi Regu Polhut 1996!", 6.5)
			GameManager.cutscene_requested.emit("ch4_sub_sinyal_reveal")
			quest_updated.emit()
			GameManager.save_game()

		"ch4_sinyal_hendra_case":
			if ch4_sinyal_case_read:
				return false
			ch4_sinyal_case_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			_add_log("Koper Radio Hendra di Gardu Barat", "Di dalam koper radio lapangan terdapat frekuensi darurat Pos Induk dan catatan sandi: 'Jangan izinkan Pak Darma mencapai ruang arsip sebelum pembakaran berkas selesai.'")
			GameManager.push_notification("Koper Radio Hendra", "Hendra berniat membakar berkas 1966 di Pos Induk sebelum Pak Darma tiba!", 6.5)

		"ch4_bengkel_log_mekanik":
			if ch4_bengkel_done:
				return false
			ch4_bengkel_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Buku Servis Mekanik Loko", "Catatan terakhir kepala mekanik sebelum penutupan 1966: 'Roda lori kayu di rel utama masih utuh, tapi gembok gerbang terowongan utara rapuh dimakan karat lembap. Hanya dorongan penuh lori di atas rel lurus yang sanggup menjebolnya.'")
			GameManager.push_notification("Buku Servis Mekanik Loko (%d/3)" % get_ch4_subzone_done_count(), "Ditemukan catatan teknis tentang kelemahan gerbang besi terowongan utara.", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch4_bengkel_med_crate":
			if ch4_bengkel_med_taken:
				return false
			ch4_bengkel_med_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 35.0)
			GameManager.stamina = minf(100.0, GameManager.stamina + 30.0)
			add_consumable("p3k_warung", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Peti P3K Bengkel", "Luka dibalut (+35 HP) dan tambahan 1 Kotak P3K tersimpan di tas.", 5.0)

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

		"ch5_clue_lobby_ledger":
			if ch5_clue_lobby_ledger:
				return false
			ch5_clue_lobby_ledger = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch5_lobby_ledger.ogg", -1.0)
			_add_log(
				"Buku Register Mutasi 1996 (Lobi)",
				"Seluruh laporan hilangnya Regu Polhut Sektor IV pada November 1996 dicoret tinta merah dan diubah menjadi 'Mengundurkan Diri Massal' dengan paraf Kepala Dinas. Di margin halaman tertulis: 'Sandi brankas arsip: Tahun Regu 96 + Tahun Tugas Pengganti.'"
			)
			GameManager.push_notification(
				"Clue Brankas #1: Tahun 1996",
				"2 digit pertama sandi brankas arsip: 96. Cari tahun penugasan pengganti (Pak Darma) di Ruang Radio!",
				7.0
			)

		"ch5_clue_radio_log":
			if ch5_clue_radio_log:
				return false
			ch5_clue_radio_log = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch5_radio_log.ogg", -1.0)
			GameManager.horror_pulse.emit(0.35)
			_add_log(
				"Pita Log Transmisi Radio 2011",
				"Catatan transmisi 12 Agustus 2011: 'Penugasan tunggal Darmawan ke Pos Sektor 4 disetujui. Putus jalur radio darurat setelah 15 hari agar kontrak 1966 tidak bocor ke publik. TTD: Hendra.'"
			)
			GameManager.push_notification(
				"Clue Brankas #2: Tahun 2011",
				"2 digit terakhir sandi brankas arsip: 11. Gabungkan dengan tahun tragedi 1996 di Brankas Ruang Arsip!",
				7.0
			)

		"ch5_note_darma_photo":
			if not ch5_archive_key_found or ch5_note_darma_photo_read:
				return false
			ch5_note_darma_photo_read = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch5_note_darma_photo.ogg", -1.0)
			GameManager.horror_pulse.emit(0.40)
			_add_log(
				"Catatan Balik Foto Polhut 1996",
				"Tulisan tangan Pak Darma di belakang bingkai: 'Baris depan: Hendra, Bagus (adikku), Suyono, Tarto. Hanya Hendra yang kembali dari Rawa Paku Bumi. Aku bersedia menjaga Sektor 4 sejak 2011 bukan demi dinas, melainkan agar jasad Bagus tidak pernah jadi tumbal berikutnya.'"
			)
			GameManager.push_notification(
				"Rahasia Foto Polhut 1996",
				"Adik Pak Darma ikut hilang dalam regu 1996 di Rawa Paku Bumi. Dicatat di Logbook.",
				7.0
			)

		"ch5_archive_1966":
			if not ch5_archive_key_found or GameManager.ch5_archive_1966_found:
				return false
			if not ch5_safe_unlocked and get_ch5_subzone_done_count() < 3:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
				GameManager.push_notification(
					"Bukti Kompleks Pos Induk Belum Lengkap (%d/3)" % get_ch5_subzone_done_count(),
					"Selesaikan investigasi 3 sub-zona (Rumah Genset, Menara Radio, Garasi Insinerator) sebelum membuka Brankas Arsip 1966!",
					6.0
				)
				return false
			if not ch5_safe_unlocked:
				var ch5_hints: Array[String] = []
				if ch5_clue_lobby_ledger:
					ch5_hints.append("Tragedi Regu Polhut: 1996")
				else:
					ch5_hints.append("2 digit awal: cek Buku Register di Meja Piket Lobi")
				if ch5_clue_radio_log:
					ch5_hints.append("Penugasan Pak Darma: 2011")
				else:
					ch5_hints.append("2 digit akhir: cek Pita Log di Konsol Ruang Radio")
				keypad_puzzle_requested.emit(
					"ch5_archive_safe",
					"BRANKAS ARSIP RAHASIA 1966",
					"Masukkan 4 digit sandi (Tahun Regu + Tahun Tugas Darma).\n" + " | ".join(ch5_hints),
					"9611"
				)
				return true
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

		"ch5_breaker_switch":
			if not ch5_blackout_active or ch5_breaker_restored:
				return false
			ch5_breaker_restored = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -3.5, 0.04, "res://assets/audio/sfx/door_lock.ogg")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch5_breaker_restored.ogg", -1.0)
			GameManager.horror_pulse.emit(0.45)
			_add_log(
				"Panel Sekring Darurat & Catatan Teknisi 1996",
				"Tuas sekring darurat dinaikkan! Daya kunci elektromagnetik Gerbang Parkir Utara kembali aktif. Di balik pintu panel tertempel memo teknisi 1996: 'Di Rawa Paku Bumi, memperkuat 3 patok hanya menunda siklus 15 tahun lagi; menghancurkannya akan memaksa Sang Penunggu keluar ke Pendopo Inti.'"
			)
			GameManager.push_notification(
				"Daya Gerbang Utara Pulih!",
				"Panel sekring aktif & catatan 3 Paku Bumi ditemukan! Segera keluar lewat Gerbang Parkir Utara.",
				6.5
			)

		"ch5_enter_genset":
			if ch5_blackout_active:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Listrik padam dan entitas mengepung halaman! Kembali ke Ruang Radio atau Gudang Sekring!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.RUMAH_GENSET)
			GameManager.push_notification("Rumah Genset & Gardu Listrik Lama", "Jalur pemeliharaan timur menuju ruang genset cadangan Pos Induk.", 5.0)

		"ch5_return_hub_from_genset":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.POS_INDUK_HUB, 1)
			GameManager.push_notification("Pos Induk Kehutanan", "Kembali ke kompleks utama Pos Induk dari arah Rumah Genset.", 4.0)

		"ch5_enter_radio":
			if ch5_blackout_active:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Listrik padam dan entitas mengepung halaman! Kembali ke Ruang Radio atau Gudang Sekring!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.MENARA_RADIO)
			GameManager.push_notification("Menara Pemancar Radio & Gudang Logistik", "Tanjakan bukit barat menuju menara pemancar dan pos operator radio.", 5.0)

		"ch5_return_hub_from_radio":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.POS_INDUK_HUB, 2)
			GameManager.push_notification("Pos Induk Kehutanan", "Kembali ke kompleks utama Pos Induk dari Bukit Menara Radio.", 4.0)

		"ch5_enter_garasi":
			if ch5_blackout_active:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Listrik padam dan entitas mengepung halaman! Kembali ke Ruang Radio atau Gudang Sekring!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.GARASI_INSINERATOR)
			GameManager.push_notification("Garasi Dinas & Tempat Pembakaran Berkas", "Bangsal kendaraan dinas dan tungku insinerator tua di sisi utara kompleks.", 5.0)

		"ch5_return_hub_from_garasi":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch5_sub_zone(GameManager.Ch5SubZone.POS_INDUK_HUB, 3)
			GameManager.push_notification("Pos Induk Kehutanan", "Kembali ke kompleks utama Pos Induk dari arah Garasi Dinas.", 4.0)

		"ch5_genset_wiring_log":
			if ch5_genset_done:
				return false
			ch5_genset_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Catatan Beban Listrik Pos Induk 1996", "Teknisi mencatat ada sakelar pemutus rahasia yang memadamkan seluruh blok kantor begitu pintu brankas arsip 1966 dibuka, demi menghalangi siapa pun membaca berkas di malam hari.")
			GameManager.push_notification("Catatan Listrik 1996 (%d/3)" % get_ch5_subzone_done_count(), "Terungkap alasan blackout mendadak saat Ruang Arsip dibuka!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch5_genset_battery_pack":
			if ch5_genset_bat_taken:
				return false
			ch5_genset_bat_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 45.0)
			add_consumable("battery_alkaline", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Paket Baterai Teknisi", "Baterai senter terisi (+45%) dan 1 baterai cadangan masuk ke tas.", 5.0)

		"ch5_radio_freq_log":
			if ch5_radio_done:
				return false
			ch5_radio_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Log Frekuensi Darurat Pos Induk 1996", "Rekaman transmisi terakhir Regu Polhut 1996 meminta evakuasi dari Rawa Paku Bumi. Operator menara diperintahkan memutus relay ke dinas provinsi dan menghapus seluruh log malam itu.")
			GameManager.push_notification("Log Frekuensi 1996 (%d/3)" % get_ch5_subzone_done_count(), "Bukti sabotase sinyal darurat Regu Polhut 1996 di Menara Radio!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch5_radio_supply_med":
			if ch5_radio_med_taken:
				return false
			ch5_radio_med_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 35.0)
			add_consumable("p3k_warung", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Kotak P3K Ruang Operator", "Kesehatan pulih (+35 HP) dan 1 Kotak P3K tersimpan di tas.", 5.0)

		"ch5_garasi_burned_dossier":
			if ch5_garasi_done:
				return false
			ch5_garasi_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Sobekan Peta Tungku Insinerator", "Dari tumpukan kertas setengah hangus ditemukan sketsa tiga patok Paku Bumi di Rawa Paku Bumi: Patok Barat (Beringin Tua), Patok Tengah (Sumur Darah), dan Patok Timur (Batu Altar).")
			GameManager.push_notification("Sobekan Peta 1966 (%d/3)" % get_ch5_subzone_done_count(), "Sketsa lokasi 3 titik Paku Bumi berhasil diselamatkan dari tungku pembakaran!", 6.5)
			GameManager.cutscene_requested.emit("ch5_sub_garasi_reveal")
			quest_updated.emit()
			GameManager.save_game()

		"ch5_garasi_service_kit":
			if ch5_garasi_kit_taken:
				return false
			ch5_garasi_kit_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.stamina = minf(100.0, GameManager.stamina + 40.0)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 35.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Perbekalan Mobil Dinas", "Stamina pulih (+40%) dan baterai senter bertambah (+35%).", 5.0)

		"ch5_exit_north_gate":
			if not ch5_pendopo_key_received:
				GameManager.push_notification("Gerbang Terkunci", "Kembali ke Ruang Radio dan dapatkan Kunci Pendopo Petilasan dari Pak Hendra!", 4.5)
				return false
			if not ch5_breaker_restored:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
				GameManager.push_notification("Kunci Magnetik Mati!", "Gerbang Parkir Utara tidak mendapat daya akibat blackout! Nyalakan Panel Sekring Darurat di Gudang Peralatan dulu.", 6.0)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.03)
			_add_log("Rawa Paku Bumi", "Menembus halaman parkir berkabut menuju Lingkar Tiga Patok / Rawa Paku Bumi (Chapter 6).")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_6)
			quest_updated.emit()
			return true

		# === CHAPTER 6: Rawa Paku Bumi & Tiga Petilasan ===
		"ch6_clue_camp_1996":
			if ch6_clue_camp_1996:
				return false
			ch6_clue_camp_1996 = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_camp_1996.ogg", -1.0)
			_add_log(
				"Catatan Lapangan Bagus (Regu Polhut 1996)",
				"Ditemukan di tas lapangan persimpangan rawa: 'Hendra lari duluan ke selatan setelah rem lori disabotase. Suyono dan Tarto tertahan di dekat perahu timur. Tiga Patok Paku Bumi di sini diselimuti kabut dingin yang tidak bisa disentuh; nyalakan dulu Angklo Bara besi di tiap pelataran untuk menyibak selubungnya.'"
			)
			GameManager.push_notification(
				"Catatan Regu Polhut 1996",
				"Nyalakan Angklo Bara di tiap pulau Petilasan dulu untuk menyibak selubung kabut pada Patok!",
				7.0
			)

		"ch6_clue_boat_1996":
			if ch6_clue_boat_1996:
				return false
			ch6_clue_boat_1996 = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_boat_1996.ogg", -1.0)
			GameManager.horror_pulse.emit(0.42)
			_add_log(
				"Jurnal Terakhir Suyono & Tarto (Perahu 1996)",
				"'Jangan percaya sosok penjaga yang berkeliaran di kabut rawa! Sang Penunggu meniru rupa orang yang memikul rasa bersalah paling berat. Untuk membuka Gerbang Utara Pendopo setelah 3 Patok selesai, putar kedua Arca Dwarapala batu agar saling berhadapan ke tengah gerbang.'"
			)
			GameManager.push_notification(
				"Petunjuk Gerbang Pendopo",
				"Sosok di rawa hanyalah gema rasa bersalah Pak Darma. Putar 2 Arca Dwarapala di Gerbang Utara nanti!",
				7.0
			)

		"ch6_enter_camp":
			if ch6_pursuit_started:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Pak Darma sedang mengejar! Lari ke Gerbang Pendopo Utara sekarang!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.PERKEMAHAN_1996)
			GameManager.push_notification("Perkemahan Survei Polhut 1996", "Titian papan kayu menuju lokasi perkemahan terakhir Regu Polhut 1996.", 5.0)

		"ch6_return_hub_from_camp":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.RAWA_HUB, 1)
			GameManager.push_notification("Rawa Paku Bumi", "Kembali ke Rawa Paku Bumi dari arah Perkemahan Survei 1996.", 4.0)

		"ch6_enter_dermaga":
			if ch6_pursuit_started:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Pak Darma sedang mengejar! Lari ke Gerbang Pendopo Utara sekarang!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.DERMAGA_TENGGELAM)
			GameManager.push_notification("Dermaga Perahu Tenggelam & Rawa Bakau", "Jembatan dermaga tua di sisi barat yang dipenuhi kabut dan perahu karam.", 5.0)

		"ch6_return_hub_from_dermaga":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.RAWA_HUB, 2)
			GameManager.push_notification("Rawa Paku Bumi", "Kembali ke Rawa Paku Bumi dari Dermaga Perahu Tenggelam.", 4.0)

		"ch6_enter_sumur":
			if ch6_pursuit_started:
				GameManager.push_notification("Jalur Tertutup Kabut!", "Pak Darma sedang mengejar! Lari ke Gerbang Pendopo Utara sekarang!", 4.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.SUMUR_TUA)
			GameManager.push_notification("Reruntuhan Candi & Sumur Darah Tua", "Jalan batu berlumut menuju reruntuhan candi purba di timur laut rawa.", 5.0)

		"ch6_return_hub_from_sumur":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch6_sub_zone(GameManager.Ch6SubZone.RAWA_HUB, 3)
			GameManager.push_notification("Rawa Paku Bumi", "Kembali ke Rawa Paku Bumi dari Reruntuhan Sumur Tua.", 4.0)

		"ch6_camp_radio_tape":
			if ch6_camp_done:
				return false
			ch6_camp_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Jurnal Komandan Regu Polhut 1996", "Malam gerhana 1996, kabut rawa berubah merah pekat saat salah satu patok Paku Bumi goyah. Regu Polhut (Bagus adik Pak Darma, Suyono, dan Tarto) terperangkap di pulau rawa sementara Hendra kabur duluan ke selatan membawa lentera hingga fajar.")
			GameManager.push_notification("Jurnal Regu Polhut 1996 (%d/3)" % get_ch6_subzone_done_count(), "Terungkap malam gerhana 1996: Hendra kabur meninggalkan Bagus (adik Pak Darma), Suyono, dan Tarto.", 6.5)
			GameManager.cutscene_requested.emit("ch6_sub_camp_reveal")
			quest_updated.emit()
			GameManager.save_game()

		"ch6_camp_field_med":
			if ch6_camp_med_taken:
				return false
			ch6_camp_med_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 35.0)
			add_consumable("p3k_warung", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Ransel P3K Regu 1996", "Luka dibalut (+35 HP) dan 1 Kotak P3K tersimpan di tas.", 5.0)

		"ch6_dermaga_boat_ledger":
			if ch6_dermaga_done:
				return false
			ch6_dermaga_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Catatan Penyeberangan Perahu 1966", "Daftar perahu kayu mencatat tiga sesepuh desa menyeberangkan peti segel besi menuju Pendopo Inti Wono Peteng pada malam perjanjian 1966. Perahu mereka kembali kosong sebelum subuh.")
			GameManager.push_notification("Catatan Perahu 1966 (%d/3)" % get_ch6_subzone_done_count(), "Jejak penyeberangan peti segel 1966 menuju Pendopo Inti ditemukan!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch6_dermaga_lantern_oil":
			if ch6_dermaga_oil_taken:
				return false
			ch6_dermaga_oil_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 45.0)
			GameManager.stamina = minf(100.0, GameManager.stamina + 30.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Baterai & Bekal Perahu", "Baterai senter terisi (+45%) dan stamina pulih (+30%).", 5.0)

		"ch6_sumur_relief_1966":
			if ch6_sumur_done:
				return false
			ch6_sumur_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Prasasti Candi & Sumur Darah Tua", "Ukiran batu purba menyebut Pendopo Inti berdiri tepat di atas mata air yang mengikat Sang Penunggu. Tiga Paku Bumi hanyalah kunci penahan; segel sejatinya berada di akar beringin raksasa di jantung Wono Peteng.")
			GameManager.push_notification("Prasasti Sumur Tua (%d/3)" % get_ch6_subzone_done_count(), "Terungkap rahasia hubungan antara Sumur Tua, 3 Paku Bumi, dan Pendopo Inti!", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch6_sumur_offering_charm":
			if ch6_sumur_charm_taken:
				return false
			ch6_sumur_charm_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 30.0)
			GameManager.stamina = minf(100.0, GameManager.stamina + 35.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Obat Herbal & Bekal Reruntuhan", "Kesehatan (+30 HP) dan stamina (+35%) berhasil dipulihkan.", 5.0)

		"ch6_note_bagus_dogtag":
			if ch6_note_bagus_dogtag:
				return false
			ch6_note_bagus_dogtag = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.5, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_note_bagus.ogg", -1.0)
			GameManager.horror_pulse.emit(0.48)
			_add_log(
				"Lencana Polhut Bagus (Adik Pak Darma)",
				"Lencana logam berlumur lumpur ditemukan di tepi Sumur Darah Kering. Di belakangnya tergores pesan dengan ujung pisau: 'Untuk Mas Darma - Jangan pernah kembali ke rawa ini. Biarkan aku yang jadi batas terakhir.'"
			)
			GameManager.push_notification(
				"Lencana Bagus (1996)",
				"Pesan terakhir adik Pak Darma di Sumur Darah Kering telah dicatat ke Logbook.",
				7.0
			)

		"ch6_brazier_1", "ch6_brazier_2", "ch6_brazier_3":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			var b_idx6: int = int(action_id.substr(action_id.length() - 1)) - 1
			if b_idx6 < 0 or b_idx6 > 2 or ch6_braziers_lit[b_idx6]:
				return false
			if get_ch6_subzone_done_count() < 3:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
				GameManager.push_notification(
					"Jejak Rawa Belum Lengkap (%d/3)" % get_ch6_subzone_done_count(),
					"Selidiki dulu 3 sub-zona Rawa Paku Bumi (Perkemahan 1996, Dermaga Tenggelam, Sumur Tua) sebelum menyalakan Angklo Bara!",
					6.0
				)
				return false
			ch6_braziers_lit[b_idx6] = true
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -3.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_brazier_lit.ogg", -1.0)
			GameManager.horror_pulse.emit(0.45)
			var b_names6: Array[String] = ["Petilasan Barat (Beringin Tua)", "Petilasan Tengah (Sumur Darah)", "Petilasan Timur (Batu Altar)"]
			_add_log("Angklo Bara Menyala (%d/3)" % get_ch6_braziers_lit_count(), "Bara ritual di %s berkobar menembus kabut! Selubung gaib pada Patok Paku Bumi terbuka." % b_names6[b_idx6])
			GameManager.push_notification(
				"Angklo Bara Menyala!",
				"Selubung kabut %s terbuka! Sekarang periksa Patok Paku Bumi di tengah pelataran." % b_names6[b_idx6],
				5.5
			)

		"ch6_patok_1", "ch6_patok_2", "ch6_patok_3":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			var p_idx6: int = int(action_id.substr(action_id.length() - 1)) - 1
			if p_idx6 < 0 or p_idx6 > 2 or not ch6_patok_states[p_idx6].is_empty():
				return false
			if not ch6_braziers_lit[p_idx6]:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
				GameManager.push_notification(
					"Patok Terbungkus Kabut!",
					"Nyalakan dulu Angklo Bara besi di tepi pelataran batu ini untuk menyibak selubung Patok!",
					5.5
				)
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

		"ch6_guardian_left":
			if not is_ch6_patoks_done() or ch6_guardian_left_aligned:
				return false
			ch6_guardian_left_aligned = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -2.5, 0.04, "res://assets/audio/sfx/door_wood_creak.ogg")
			GameManager.horror_pulse.emit(0.55)
			if is_ch6_guardians_aligned():
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_guardians_aligned.ogg", -1.0)
				_add_log("Segel Dwarapala Terbuka", "Kedua Arca Dwarapala kini saling berhadapan! Penghalang segel Gerbang Utara Pendopo runtuh.")
				GameManager.push_notification("Segel Gerbang Runtuh!", "Kedua Arca Dwarapala sejajar! Terobos masuk ke Gerbang Pendopo Inti sekarang!", 6.0)
			else:
				GameManager.push_notification("Arca Dwarapala Kiri Sejajar (1/2)", "Putar juga Arca Dwarapala di sisi kanan gerbang agar saling berhadapan!", 5.0)

		"ch6_guardian_right":
			if not is_ch6_patoks_done() or ch6_guardian_right_aligned:
				return false
			ch6_guardian_right_aligned = true
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_lever_clank.ogg", -2.5, 0.04, "res://assets/audio/sfx/door_wood_creak.ogg")
			GameManager.horror_pulse.emit(0.55)
			if is_ch6_guardians_aligned():
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch6_guardians_aligned.ogg", -1.0)
				_add_log("Segel Dwarapala Terbuka", "Kedua Arca Dwarapala kini saling berhadapan! Penghalang segel Gerbang Utara Pendopo runtuh.")
				GameManager.push_notification("Segel Gerbang Runtuh!", "Kedua Arca Dwarapala sejajar! Terobos masuk ke Gerbang Pendopo Inti sekarang!", 6.0)
			else:
				GameManager.push_notification("Arca Dwarapala Kanan Sejajar (1/2)", "Putar juga Arca Dwarapala di sisi kiri gerbang agar saling berhadapan!", 5.0)

		"ch6_exit_pendopo":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
				return false
			if not is_ch6_patoks_done():
				GameManager.push_notification("Gerbang Pendopo Tersegel", "Selesaikan %d Patok Petilasan lagi sebelum masuk ke Jantung Wono Peteng!" % (3 - get_ch6_patok_done_count()), 4.5)
				return false
			if not is_ch6_guardians_aligned():
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
				GameManager.push_notification("Segel Dwarapala Masih Terkunci!", "Putar kedua Arca Dwarapala batu di kiri dan kanan gerbang agar saling berhadapan!", 5.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			_add_log("Jantung Wono Peteng", "Bima berhasil lolos dari kejaran Pak Darma dan menembus Gerbang Pendopo Inti (Chapter 7).")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_7)
			GameManager.push_notification("Bab Final: Tanpa Kesempatan Ulang", "Jika nyawamu habis di Pendopo Inti, Wono Peteng langsung bangkit (Bad Ending). Jaga kesehatan dan sentermu!", 6.5)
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
				_add_log("Lentera Penanda Arah", "Ketiga lentera menyala selaras dan kabut Pendopo tersibak! Tuntaskan 3 sub-zona sekitar, tabuh Gong Perunggu, lalu nyalakan kedua Kuali Kemenyan untuk membuka Altar Segel.")
				GameManager.push_notification("Kabut Pendopo Tersibak!", "Ketiga lentera menyala! Selesaikan 3 sub-zona, tabuh Gong Perunggu, lalu nyalakan 2 Kuali Kemenyan untuk membuka Altar.", 6.5)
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

		"ch7_clue_prasasti_1966":
			if ch7_clue_prasasti_1966:
				return false
			ch7_clue_prasasti_1966 = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_prasasti_1966.ogg", -1.0)
			_add_log(
				"Prasasti Asal-Usul Perjanjian 1966",
				"Pahatan batu di reruntuhan candi mengungkap kebenaran 1966: saat proyek rel kayu menggusur tanah larangan ini, para mandor dan tetua menancapkan 3 Paku Bumi dengan kontrak darah 15 tahunan. Tata cara membuka Altar Segel Inti: Nyalakan 3 Lentera, tabuh Gong Perunggu Pendopo, lalu nyalakan 2 Kuali Kemenyan pengapit Altar."
			)
			GameManager.push_notification(
				"Prasasti Perjanjian 1966",
				"Urutan ritual Pendopo: nyalakan 3 Lentera, tabuh Gong Perunggu, nyalakan 2 Kuali Kemenyan, lalu buka Altar Segel.",
				7.5
			)

		"ch7_clue_darma_diary":
			if ch7_clue_darma_diary:
				return false
			ch7_clue_darma_diary = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_darma_diary.ogg", -1.0)
			GameManager.horror_pulse.emit(0.42)
			_add_log(
				"Buku Harian Terakhir Pak Darma",
				"Terselip di ransel dekat Altar: 'Aku menahan Sang Penunggu di gerbang terowongan agar Bima, Sari, dan Jaka bisa lolos. Aku sudah ikhlas melepaskan Bagus di rawa 1996. Bima, jangan biarkan aku atau Hendra mengulang siklus 15 tahun lagi. Akhiri semua di Altar malam ini.'"
			)
			GameManager.push_notification(
				"Pesan Terakhir Pak Darma",
				"Catatan perpisahan Pak Darma di dalam Pendopo telah dicatat ke Logbook.",
				6.5
			)

		"ch7_note_sesajen_1966":
			if ch7_note_sesajen_1966:
				return false
			ch7_note_sesajen_1966 = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.5, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_note_cycles.ogg", -1.0)
			GameManager.horror_pulse.emit(0.45)
			_add_log(
				"Daftar Korban 4 Siklus Terdahulu & Siklus Ke-5 (1966-2026)",
				"Gulungan kain di samping lentera pecah mencatat 4 siklus 15 tahun terdahulu hingga siklus ke-5 malam ini: 1966 (Pekerja Loko 04 disegel di terowongan), 1981 (18 warga Dukuh Sela hilang dalam kabut), 1996 (Regu Polhut Bagus, Suyono, Tarto gugur di Rawa Paku Bumi), 2011 (Pak Darma dikorbankan menjaga Pos 4), dan 2026 (Bima)."
			)
			GameManager.push_notification(
				"Arsip Siklus Wono Peteng (1966-2026)",
				"Seluruh rangkaian 4 siklus terdahulu hingga siklus ke-5 (2026) kini utuh di Logbook.",
				7.0
			)

		"ch7_ritual_gong":
			if not is_ch7_lanterns_done() or ch7_gong_struck:
				return false
			if get_ch7_subzone_done_count() < 3:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.04)
				GameManager.push_notification(
					"Petunjuk Ritual Inti Belum Lengkap (%d/3)" % get_ch7_subzone_done_count(),
					"Selidiki dulu 3 sub-zona Inti Wono Peteng (Akar Beringin, Bale Gamelan, Petilasan Sesepuh) sebelum menabuh Gong Perunggu!",
					6.0
				)
				return false
			ch7_gong_struck = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -1.0, 0.02)
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_gong_struck.ogg", -1.0)
			GameManager.horror_pulse.emit(0.75)
			_add_log("Gong Perunggu Pendopo Ditabuh", "Dentuman gong perunggu membelah kabut kaldera dan meruntuhkan perisai resonansi Altar! Nyalakan kedua Kuali Pedupaan Kemenyan di kiri dan kanan Altar.")
			GameManager.push_notification("Perisai Altar Runtuh!", "Dentuman Gong membangunkan kuali ritual! Nyalakan kedua Kuali Pedupaan Kemenyan pengapit Altar (0/2)!", 6.5)

		"ch7_cauldron_left":
			if not ch7_gong_struck or ch7_cauldron_left_lit:
				return false
			ch7_cauldron_left_lit = true
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -3.0, 0.04)
			GameManager.horror_pulse.emit(0.55)
			if is_ch7_cauldrons_lit():
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_cauldrons_done.ogg", -1.0)
				_add_log("Ritual Pendopo Sempurna", "Kedua Kuali Kemenyan menyala terang! Altar Segel Inti kini terbuka penuh untuk Keputusan Final.")
				GameManager.push_notification("Altar Segel Terbuka Penuh!", "Kedua Kuali Kemenyan menyala! Tebas atau aktifkan Altar Segel di tengah Pendopo sekarang!", 6.5)
			else:
				GameManager.push_notification("Kuali Kemenyan Kiri Menyala (1/2)", "Nyalakan juga Kuali Pedupaan Kemenyan di sisi kanan Altar!", 5.0)

		"ch7_cauldron_right":
			if not ch7_gong_struck or ch7_cauldron_right_lit:
				return false
			ch7_cauldron_right_lit = true
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -3.0, 0.04)
			GameManager.horror_pulse.emit(0.55)
			if is_ch7_cauldrons_lit():
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch7_cauldrons_done.ogg", -1.0)
				_add_log("Ritual Pendopo Sempurna", "Kedua Kuali Kemenyan menyala terang! Altar Segel Inti kini terbuka penuh untuk Keputusan Final.")
				GameManager.push_notification("Altar Segel Terbuka Penuh!", "Kedua Kuali Kemenyan menyala! Tebas atau aktifkan Altar Segel di tengah Pendopo sekarang!", 6.5)
			else:
				GameManager.push_notification("Kuali Kemenyan Kanan Menyala (1/2)", "Nyalakan juga Kuali Pedupaan Kemenyan di sisi kiri Altar!", 5.0)

		"ch7_seal_altar":
			if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7:
				return false
			if not is_ch7_lanterns_done():
				GameManager.push_notification("Altar Masih Terkunci", "Nyalakan %d Lentera Penanda Arah lagi di sekitar pendopo!" % (3 - get_ch7_lantern_count()), 4.0)
				return false
			if not ch7_gong_struck:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
				GameManager.push_notification("Perisai Resonansi Aktif!", "Tabuh Gong Perunggu Pendopo di sudut barat laut terlebih dahulu!", 5.5)
				return false
			if not is_ch7_cauldrons_lit():
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -3.5, 0.04)
				GameManager.push_notification("Kuali Kemenyan Belum Menyala!", "Nyalakan kedua Kuali Pedupaan Kemenyan di kiri dan kanan Altar terlebih dahulu!", 5.5)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.04)
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -3.0, 0.0)
			GameManager.horror_pulse.emit(0.70)
			GameManager.final_decision_requested.emit()
			quest_updated.emit()
			return true

		"ch7_enter_akar":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.AKAR_BERINGIN)
			GameManager.push_notification("Lorong Akar Beringin Purba", "Celah timur menuju lorong akar raksasa yang mengikat segel Wono Peteng.", 5.0)

		"ch7_return_hub_from_akar":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.INTI_HUB, 1)
			GameManager.push_notification("Inti Wono Peteng", "Kembali ke arena Pendopo Inti dari Lorong Akar Beringin Purba.", 4.0)

		"ch7_enter_gamelan":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.BALE_GAMELAN)
			GameManager.push_notification("Bale Gamelan & Gong Keramat", "Celah barat menuju pendopo gamelan kuno tempat kidung tolak bala ditabuh.", 5.0)

		"ch7_return_hub_from_gamelan":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.INTI_HUB, 2)
			GameManager.push_notification("Inti Wono Peteng", "Kembali ke arena Pendopo Inti dari Bale Gamelan & Gong Keramat.", 4.0)

		"ch7_enter_petilasan":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.PETILASAN_SESEPUH)
			GameManager.push_notification("Petilasan Sesepuh 1966", "Undakan candi barat laut tempat para sesepuh Kalirejo mengikat perjanjian 1966.", 5.0)

		"ch7_return_hub_from_petilasan":
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.5, 0.04)
			GameManager.set_ch7_sub_zone(GameManager.Ch7SubZone.INTI_HUB, 3)
			GameManager.push_notification("Inti Wono Peteng", "Kembali ke arena Pendopo Inti dari Petilasan Sesepuh 1966.", 4.0)

		"ch7_akar_prasasti_note":
			if ch7_akar_done:
				return false
			ch7_akar_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Ukiran Akar Silsilah Wono Peteng", "Akar beringin purba tumbuh melingkari batu segel sejak 1966. Selama lentera penjuru padam, entitas inti menyedot kabut dari akar ini untuk memulihkan tubuhnya.")
			GameManager.push_notification("Ukiran Akar Purba (%d/3)" % get_ch7_subzone_done_count(), "Terungkap rahasia ikatan akar beringin terhadap kekuatan Entitas Inti.", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch7_akar_herbal_satchel":
			if ch7_akar_supply_taken:
				return false
			ch7_akar_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -6.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 40.0)
			add_consumable("p3k_warung", 1)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Kantong Ramuan & Bekal", "Luka pulih (+40 HP) dan 1 Kotak P3K tersimpan untuk pertarungan akhir.", 5.0)

		"ch7_gamelan_gong_inspect":
			if ch7_gamelan_done:
				return false
			ch7_gamelan_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Kidung Tolak Bala Bale Gamelan", "Getaran gong perunggu meruntuhkan perisai ghaib di sekitar Altar Inti. Dahulu, para penabuh bergantian menjaga irama sepanjang malam gerhana agar penunggu hutan tetap tertidur.")
			GameManager.push_notification("Kidung Tolak Bala (%d/3)" % get_ch7_subzone_done_count(), "Catatan resonansi gong keramat berhasil disimpan ke Jurnal.", 6.5)
			quest_updated.emit()
			GameManager.save_game()

		"ch7_gamelan_supply_box":
			if ch7_gamelan_supply_taken:
				return false
			ch7_gamelan_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 50.0)
			GameManager.stamina = minf(100.0, GameManager.stamina + 35.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Peti Sesaji & Bekal Darurat", "Baterai senter terisi (+50%) dan stamina pulih (+35%).", 5.0)

		"ch7_petilasan_wasiat_1966":
			if ch7_petilasan_done:
				return false
			ch7_petilasan_done = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -5.0, 0.03)
			_add_log("Wasiat Sesepuh Kalirejo 1966", "Bila segel 1966 retak lagi, jangan hanya menghancurkan batu altar tanpa menenangkan kemenyan. Pilihlah dengan sadar: mengunci ulang demi desa, atau memutus kutukan selamanya.")
			GameManager.push_notification("Wasiat Sesepuh 1966 (%d/3)" % get_ch7_subzone_done_count(), "Pesan terakhir para sesepuh 1966 tentang Keputusan Final telah dicatat!", 6.5)
			GameManager.cutscene_requested.emit("ch7_sub_petilasan_reveal")
			quest_updated.emit()
			GameManager.save_game()

		"ch7_petilasan_field_pack":
			if ch7_petilasan_supply_taken:
				return false
			ch7_petilasan_supply_taken = true
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -5.0, 0.04)
			GameManager.health = minf(100.0, GameManager.health + 30.0)
			GameManager.flashlight_battery = minf(100.0, GameManager.flashlight_battery + 45.0)
			GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
			GameManager.push_notification("Bekal Petilasan 1966", "Kesehatan (+30 HP) dan baterai senter (+45%) terisi penuh.", 5.0)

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
				if ch7_boss_defeated:
					return false
				AudioManager.play_voice("res://assets/audio/voices/voice_ch7_sari_gate.ogg" if is_sari7 else "res://assets/audio/voices/voice_ch7_jaka_gate.ogg", -1.2)
				GameManager.push_notification(
					"Sari (Pengingat Taktis)" if is_sari7 else "Jaka (Pengingat Taktis)",
					"\"Ingat, sosok-sosok itu nggak tahan cahaya langsung. Sorot matanya, lalu langsung lari ke lentera berikutnya!\"",
					11.0
				)
				return true
			ch7_ally_talked = true
			var ally_name7: String = "Sari" if is_sari7 else "Jaka"
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_sari_gate.ogg" if is_sari7 else "res://assets/audio/voices/voice_ch7_jaka_gate.ogg")
			var ally_line7: String = "\"Maaf kami terpisah di balik Pos Induk — engkel Jaka tak sanggup lewat rawa, jadi kami memutar lewat punggung bukit timur hingga Gerbang Selatan ini. Aku berjaga di sini sambil menjaga jalur mundur; sosok-sosok itu benci cahaya langsung — sorot matanya lalu lari ke lentera berikutnya!\"" if is_sari7 else "\"Sejak lolos dari Dukuh Sela lewat lereng timur, kami terus menyusulmu hingga memutar lewat punggung bukit menghindari rawa. Sari menjaga jalur belakang sementara aku berjaga di sini; sosok-sosok itu benci cahaya langsung — sorot matanya lalu lari ke lentera berikutnya!\""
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


func complete_day5_darma_photo_inspection() -> void:
	if ch1_day5_darma_desk_checked:
		return
	ch1_day5_darma_desk_checked = true
	AchievementManager.check_archivist()
	GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.14)
	_add_log("Hari 5 - Meja Pak Darma", "Di balik figura foto Regu Polhut 1996 di meja kerja lama Pak Darma tertempel memo tulisan tangan: 'Hendra berbohong, aku tidak cuti. Kalau terjadi apa-apa, periksa sobekan catatanku di atas nakas kamar tidur Pos Sektor IV!'")
	GameManager.sync_profile_evidence_from_run()
	_check_armory_secret_hint()
	quest_updated.emit()
	GameManager.save_game()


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
		"ch1_axe_collected": ch1_axe_collected,
		"ch2_golok_collected": ch2_golok_collected,
		"ch2_kayu_sakti_collected": ch2_kayu_sakti_collected,
		"ch2_belati_karat_collected": ch2_belati_karat_collected,
		"ch1_secret_clue_golok": ch1_secret_clue_golok,
		"ch1_secret_clue_belati": ch1_secret_clue_belati,
		"ch1_secret_clue_kayu": ch1_secret_clue_kayu,
		"subzone_barricades": subzone_barricades.duplicate(),
		"ch2_miniboss_cs_seen": ch2_miniboss_cs_seen.duplicate(),
		"ch2_miniboss_defeated": ch2_miniboss_defeated.duplicate(),
		"quick_slots": quick_slots.duplicate(),
		"ch1_phone_tutorial_done": ch1_phone_tutorial_done,
		"ch1_phone_tutorial_apps": ch1_phone_tutorial_apps.duplicate(),
		"ch1_logbook_read": ch1_logbook_read,
		"ch1_notice_board_inspected": ch1_notice_board_inspected,
		"ach_run_stats": AchievementManager.serialize_run_stats(),
		"harvested_mushrooms": harvested_mushrooms.duplicate(),
		"ch2_supplies_taken": ch2_supplies_taken.duplicate(),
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
		"ch1_day3_forest_patrol_started": ch1_day3_forest_patrol_started,
		"ch1_day3_biome_patoks": ch1_day3_biome_patoks.duplicate(),
		"ch1_day3_forest_patrol_done": ch1_day3_forest_patrol_done,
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
		"ch1_day4_village_clues": ch1_day4_village_clues,
		"ch1_busi_collected": ch1_busi_collected,
		"ch1_busi_installed": ch1_busi_installed,
		"ch1_day5_warned_sari_jaka": ch1_day5_warned_sari_jaka,
		"rupiah": rupiah,
		"warung_upgrades": warung_upgrades,
		"warung_stock_bought": warung_stock_bought,
		"titipan_warga": titipan_warga,
		"patrol_stipend_claimed": patrol_stipend_claimed,
		"ch2_armory_key_found": ch2_armory_key_found,
		"ch5_handgun_found": ch5_handgun_found,
		"ch7_handgun_ammo_found": ch7_handgun_ammo_found,
		"handgun_ammo": handgun_ammo,
		"armory_secret_hint_logged": armory_secret_hint_logged,
		"ch1_day4_returned_post": ch1_day4_returned_post,
		"ch1_day5_office_visited": ch1_day5_office_visited,
		"ch1_day5_nita_greeted": ch1_day5_nita_greeted,
		"ch1_day5_office_monologue_done": ch1_day5_office_monologue_done,
		"ch1_day5_darma_desk_checked": ch1_day5_darma_desk_checked,
		"ch1_day5_returned_post": ch1_day5_returned_post,
		"ch1_day6_halte_note_found": ch1_day6_halte_note_found,
		"ch1_day6_kalirejo_visited": ch1_day6_kalirejo_visited,
		"ch1_day6_houses_checked": ch1_day6_houses_checked.duplicate(),
		"ch1_day6_kalirejo_checked": ch1_day6_kalirejo_checked,
		"ch1_day6_returned_post": ch1_day6_returned_post,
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
		"ch3_kentongan_strikes": ch3_kentongan_strikes,
		"ch3_kentongan_signal_done": ch3_kentongan_signal_done,
		"ch3_kades_box_opened": ch3_kades_box_opened,
		"ch3_note_klinik_read": ch3_note_klinik_read,
		"ch3_note_kades_read": ch3_note_kades_read,
		"ch3_talked_sari": ch3_talked_sari,
		"ch3_talked_jaka": ch3_talked_jaka,
		"ch3_confronted_darma": ch3_confronted_darma,
		"ch3_hendra_arrived": ch3_hendra_arrived,
		"ch3_ladang_done": ch3_ladang_done,
		"ch3_ladang_supply_taken": ch3_ladang_supply_taken,
		"ch3_sendang_done": ch3_sendang_done,
		"ch3_sendang_bag_read": ch3_sendang_bag_read,
		"ch3_lereng_done": ch3_lereng_done,
		"ch3_pos_supply_taken": ch3_pos_supply_taken,
		"ch4_chase_completed": ch4_chase_completed,
		"ch4_talked_sari": ch4_talked_sari,
		"ch4_talked_jaka": ch4_talked_jaka,
		"ch4_talked_darma": ch4_talked_darma,
		"ch4_car_inspected": ch4_car_inspected,
		"ch4_clue_depot_log": ch4_clue_depot_log,
		"ch4_clue_carriage_note": ch4_clue_carriage_note,
		"ch4_signal_unlocked": ch4_signal_unlocked,
		"ch4_lever_pulled": ch4_lever_pulled,
		"ch4_brake_key_taken": ch4_brake_key_taken,
		"ch4_note_telegraph_read": ch4_note_telegraph_read,
		"ch4_lorry_stage": ch4_lorry_stage,
		"ch4_tunnel_talked_sari": ch4_tunnel_talked_sari,
		"ch4_tunnel_talked_jaka": ch4_tunnel_talked_jaka,
		"ch4_tunnel_talked_darma": ch4_tunnel_talked_darma,
		"ch4_gerbong_done": ch4_gerbong_done,
		"ch4_gerbong_supply_taken": ch4_gerbong_supply_taken,
		"ch4_sinyal_done": ch4_sinyal_done,
		"ch4_sinyal_case_read": ch4_sinyal_case_read,
		"ch4_bengkel_done": ch4_bengkel_done,
		"ch4_bengkel_med_taken": ch4_bengkel_med_taken,
		"ch5_hendra_confessed": ch5_hendra_confessed,
		"ch5_archive_key_found": ch5_archive_key_found,
		"ch5_clue_lobby_ledger": ch5_clue_lobby_ledger,
		"ch5_clue_radio_log": ch5_clue_radio_log,
		"ch5_safe_unlocked": ch5_safe_unlocked,
		"ch5_blackout_active": ch5_blackout_active,
		"ch5_breaker_restored": ch5_breaker_restored,
		"ch5_note_darma_photo_read": ch5_note_darma_photo_read,
		"ch5_pendopo_key_received": ch5_pendopo_key_received,
		"ch5_genset_done": ch5_genset_done,
		"ch5_genset_bat_taken": ch5_genset_bat_taken,
		"ch5_radio_done": ch5_radio_done,
		"ch5_radio_med_taken": ch5_radio_med_taken,
		"ch5_garasi_done": ch5_garasi_done,
		"ch5_garasi_kit_taken": ch5_garasi_kit_taken,
		"ch5_battery_taken": ch5_battery_taken,
		"ch5_medkit_taken": ch5_medkit_taken,
		"ch6_clue_camp_1996": ch6_clue_camp_1996,
		"ch6_clue_boat_1996": ch6_clue_boat_1996,
		"ch6_note_bagus_dogtag": ch6_note_bagus_dogtag,
		"ch6_camp_done": ch6_camp_done,
		"ch6_camp_med_taken": ch6_camp_med_taken,
		"ch6_dermaga_done": ch6_dermaga_done,
		"ch6_dermaga_oil_taken": ch6_dermaga_oil_taken,
		"ch6_sumur_done": ch6_sumur_done,
		"ch6_sumur_charm_taken": ch6_sumur_charm_taken,
		"ch7_akar_done": ch7_akar_done,
		"ch7_akar_supply_taken": ch7_akar_supply_taken,
		"ch7_gamelan_done": ch7_gamelan_done,
		"ch7_gamelan_supply_taken": ch7_gamelan_supply_taken,
		"ch7_petilasan_done": ch7_petilasan_done,
		"ch7_petilasan_supply_taken": ch7_petilasan_supply_taken,
		"subzones_intro_seen": subzones_intro_seen.duplicate(),
		"ch6_braziers_lit": ch6_braziers_lit,
		"ch6_patok_states": ch6_patok_states,
		"ch6_guardian_left_aligned": ch6_guardian_left_aligned,
		"ch6_guardian_right_aligned": ch6_guardian_right_aligned,
		"ch6_pursuit_started": ch6_pursuit_started,
		"ch7_clue_prasasti_1966": ch7_clue_prasasti_1966,
		"ch7_clue_darma_diary": ch7_clue_darma_diary,
		"ch7_note_sesajen_1966": ch7_note_sesajen_1966,
		"ch7_lanterns_lit": ch7_lanterns_lit,
		"ch7_gong_struck": ch7_gong_struck,
		"ch7_cauldron_left_lit": ch7_cauldron_left_lit,
		"ch7_cauldron_right_lit": ch7_cauldron_right_lit,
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
	ch1_axe_collected = bool(data.get("ch1_axe_collected", (GameManager.current_day >= 2 or int(GameManager.current_chapter) >= 2)))
	ch2_golok_collected = bool(data.get("ch2_golok_collected", false))
	ch2_kayu_sakti_collected = bool(data.get("ch2_kayu_sakti_collected", false))
	ch2_belati_karat_collected = bool(data.get("ch2_belati_karat_collected", false))
	ch1_secret_clue_golok = bool(data.get("ch1_secret_clue_golok", false))
	ch1_secret_clue_belati = bool(data.get("ch1_secret_clue_belati", false))
	ch1_secret_clue_kayu = bool(data.get("ch1_secret_clue_kayu", false))
	subzone_barricades = (data.get("subzone_barricades", {}) as Dictionary).duplicate() if data.get("subzone_barricades", null) is Dictionary else {}
	ch2_miniboss_cs_seen = (data.get("ch2_miniboss_cs_seen", {}) as Dictionary).duplicate() if data.get("ch2_miniboss_cs_seen", null) is Dictionary else {}
	ch2_miniboss_defeated = (data.get("ch2_miniboss_defeated", {}) as Dictionary).duplicate() if data.get("ch2_miniboss_defeated", null) is Dictionary else {}
	var saved_qs: Variant = data.get("quick_slots", null)
	if saved_qs is Array and (saved_qs as Array).size() > 0:
		quick_slots.clear()
		for qv: Variant in (saved_qs as Array):
			quick_slots.append(str(qv))
		_ensure_quick_slots_size()
		cleanup_quick_slots()
	else:
		quick_slots = ["flashlight", "", "", "", ""]
		if ch1_axe_collected or GameManager.current_day >= 2 or int(GameManager.current_chapter) >= 2:
			auto_assign_quick_slot("axe")
		if ch2_golok_collected:
			auto_assign_quick_slot("golok")
		if ch2_kayu_sakti_collected:
			auto_assign_quick_slot("kayu_sakti")
		if ch2_belati_karat_collected:
			auto_assign_quick_slot("belati_karat")
		for cid_s: String in get_owned_consumable_list():
			auto_assign_quick_slot(cid_s)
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
	if data.get("ch2_supplies_taken", null) is Dictionary:
		ch2_supplies_taken = (data["ch2_supplies_taken"] as Dictionary).duplicate()
	else:
		ch2_supplies_taken.clear()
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
	ch1_day3_forest_patrol_started = bool(data.get("ch1_day3_forest_patrol_started", false))
	var raw_d3_patoks: Variant = data.get("ch1_day3_biome_patoks", {})
	ch1_day3_biome_patoks = (raw_d3_patoks as Dictionary).duplicate() if raw_d3_patoks is Dictionary else {}
	ch1_day3_forest_patrol_done = bool(data.get("ch1_day3_forest_patrol_done", false))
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
	ch1_day4_village_clues = data.get("ch1_day4_village_clues", {}).duplicate() if data.get("ch1_day4_village_clues") is Dictionary else {}
	ch1_busi_collected = bool(data.get("ch1_busi_collected", false))
	ch1_busi_installed = bool(data.get("ch1_busi_installed", false))
	ch1_day5_warned_sari_jaka = bool(data.get("ch1_day5_warned_sari_jaka", false))
	rupiah = int(data.get("rupiah", 150000))
	warung_upgrades = data.get("warung_upgrades", {}).duplicate() if data.get("warung_upgrades") is Dictionary else {}
	warung_stock_bought = data.get("warung_stock_bought", {}).duplicate() if data.get("warung_stock_bought") is Dictionary else {}
	titipan_warga = data.get("titipan_warga", {}).duplicate() if data.get("titipan_warga") is Dictionary else {}
	patrol_stipend_claimed = data.get("patrol_stipend_claimed", {}).duplicate() if data.get("patrol_stipend_claimed") is Dictionary else {}
	ch2_armory_key_found = bool(data.get("ch2_armory_key_found", false))
	ch5_handgun_found = bool(data.get("ch5_handgun_found", false))
	ch7_handgun_ammo_found = bool(data.get("ch7_handgun_ammo_found", false))
	handgun_ammo = int(data.get("handgun_ammo", 0))
	armory_secret_hint_logged = bool(data.get("armory_secret_hint_logged", false))
	ch1_day4_returned_post = bool(data.get("ch1_day4_returned_post", false))
	ch1_day5_office_visited = bool(data.get("ch1_day5_office_visited", false))
	ch1_day5_nita_greeted = bool(data.get("ch1_day5_nita_greeted", false))
	ch1_day5_office_monologue_done = bool(data.get("ch1_day5_office_monologue_done", false))
	ch1_day5_darma_desk_checked = bool(data.get("ch1_day5_darma_desk_checked", false))
	ch1_day5_returned_post = bool(data.get("ch1_day5_returned_post", false))
	ch1_day6_halte_note_found = bool(data.get("ch1_day6_halte_note_found", false))
	ch1_day6_kalirejo_visited = bool(data.get("ch1_day6_kalirejo_visited", false))
	ch1_day6_houses_checked = data.get("ch1_day6_houses_checked", {}).duplicate() if data.get("ch1_day6_houses_checked") is Dictionary else {}
	ch1_day6_kalirejo_checked = bool(data.get("ch1_day6_kalirejo_checked", false))
	ch1_day6_returned_post = bool(data.get("ch1_day6_returned_post", false))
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
	ch3_kentongan_strikes = int(data.get("ch3_kentongan_strikes", 3 if ch3_talked_sari else 0))
	ch3_kentongan_signal_done = bool(data.get("ch3_kentongan_signal_done", ch3_talked_sari))
	ch3_kades_box_opened = bool(data.get("ch3_kades_box_opened", ch3_confronted_darma))
	ch3_note_klinik_read = bool(data.get("ch3_note_klinik_read", false))
	ch3_note_kades_read = bool(data.get("ch3_note_kades_read", false))
	ch3_talked_jaka = bool(data.get("ch3_talked_jaka", false))
	ch3_confronted_darma = bool(data.get("ch3_confronted_darma", false))
	ch3_hendra_arrived = bool(data.get("ch3_hendra_arrived", false))
	ch3_ladang_done = bool(data.get("ch3_ladang_done", false))
	ch3_ladang_supply_taken = bool(data.get("ch3_ladang_supply_taken", false))
	ch3_sendang_done = bool(data.get("ch3_sendang_done", false))
	ch3_sendang_bag_read = bool(data.get("ch3_sendang_bag_read", false))
	ch3_lereng_done = bool(data.get("ch3_lereng_done", false))
	ch3_pos_supply_taken = bool(data.get("ch3_pos_supply_taken", false))
	ch4_chase_completed = bool(data.get("ch4_chase_completed", false))
	ch4_talked_sari = bool(data.get("ch4_talked_sari", GameManager.ch4_ally_saved))
	ch4_talked_jaka = bool(data.get("ch4_talked_jaka", GameManager.ch4_ally_saved))
	ch4_talked_darma = bool(data.get("ch4_talked_darma", GameManager.ch4_ally_saved))
	ch4_car_inspected = bool(data.get("ch4_car_inspected", false))
	ch4_lever_pulled = bool(data.get("ch4_lever_pulled", false))
	ch4_lorry_stage = clampi(int(data.get("ch4_lorry_stage", 0)), 0, 3)
	ch4_clue_depot_log = bool(data.get("ch4_clue_depot_log", ch4_lever_pulled))
	ch4_clue_carriage_note = bool(data.get("ch4_clue_carriage_note", ch4_lever_pulled))
	ch4_signal_unlocked = bool(data.get("ch4_signal_unlocked", ch4_lever_pulled))
	ch4_brake_key_taken = bool(data.get("ch4_brake_key_taken", ch4_lorry_stage > 0))
	ch4_note_telegraph_read = bool(data.get("ch4_note_telegraph_read", false))
	ch4_tunnel_talked_sari = bool(data.get("ch4_tunnel_talked_sari", false))
	ch4_tunnel_talked_jaka = bool(data.get("ch4_tunnel_talked_jaka", false))
	ch4_tunnel_talked_darma = bool(data.get("ch4_tunnel_talked_darma", false))
	ch4_gerbong_done = bool(data.get("ch4_gerbong_done", false))
	ch4_gerbong_supply_taken = bool(data.get("ch4_gerbong_supply_taken", false))
	ch4_sinyal_done = bool(data.get("ch4_sinyal_done", false))
	ch4_sinyal_case_read = bool(data.get("ch4_sinyal_case_read", false))
	ch4_bengkel_done = bool(data.get("ch4_bengkel_done", false))
	ch4_bengkel_med_taken = bool(data.get("ch4_bengkel_med_taken", false))
	ch5_hendra_confessed = bool(data.get("ch5_hendra_confessed", false))
	ch5_archive_key_found = bool(data.get("ch5_archive_key_found", false))
	ch5_blackout_active = bool(data.get("ch5_blackout_active", false))
	ch5_pendopo_key_received = bool(data.get("ch5_pendopo_key_received", false))
	ch5_genset_done = bool(data.get("ch5_genset_done", false))
	ch5_genset_bat_taken = bool(data.get("ch5_genset_bat_taken", false))
	ch5_radio_done = bool(data.get("ch5_radio_done", false))
	ch5_radio_med_taken = bool(data.get("ch5_radio_med_taken", false))
	ch5_garasi_done = bool(data.get("ch5_garasi_done", false))
	ch5_garasi_kit_taken = bool(data.get("ch5_garasi_kit_taken", false))
	ch5_clue_lobby_ledger = bool(data.get("ch5_clue_lobby_ledger", GameManager.ch5_archive_1966_found))
	ch5_clue_radio_log = bool(data.get("ch5_clue_radio_log", GameManager.ch5_archive_1966_found))
	ch5_safe_unlocked = bool(data.get("ch5_safe_unlocked", GameManager.ch5_archive_1966_found))
	ch5_breaker_restored = bool(data.get("ch5_breaker_restored", ch5_pendopo_key_received and GameManager.current_chapter > GameManager.ChapterId.CHAPTER_5))
	ch5_note_darma_photo_read = bool(data.get("ch5_note_darma_photo_read", false))
	ch5_battery_taken = bool(data.get("ch5_battery_taken", false))
	ch5_medkit_taken = bool(data.get("ch5_medkit_taken", false))
	var patoks6: Variant = data.get("ch6_patok_states", ["", "", ""])
	if patoks6 is Array and patoks6.size() == 3:
		ch6_patok_states = [str(patoks6[0]), str(patoks6[1]), str(patoks6[2])]
	else:
		ch6_patok_states = ["", "", ""]
	var braz6: Variant = data.get("ch6_braziers_lit", null)
	if braz6 is Array and (braz6 as Array).size() >= 3:
		ch6_braziers_lit = [bool(braz6[0]), bool(braz6[1]), bool(braz6[2])]
	else:
		ch6_braziers_lit = [not ch6_patok_states[0].is_empty(), not ch6_patok_states[1].is_empty(), not ch6_patok_states[2].is_empty()]
	ch6_clue_camp_1996 = bool(data.get("ch6_clue_camp_1996", get_ch6_patok_done_count() > 0))
	ch6_clue_boat_1996 = bool(data.get("ch6_clue_boat_1996", false))
	ch6_note_bagus_dogtag = bool(data.get("ch6_note_bagus_dogtag", false))
	ch6_camp_done = bool(data.get("ch6_camp_done", false))
	ch6_camp_med_taken = bool(data.get("ch6_camp_med_taken", false))
	ch6_dermaga_done = bool(data.get("ch6_dermaga_done", false))
	ch6_dermaga_oil_taken = bool(data.get("ch6_dermaga_oil_taken", false))
	ch6_sumur_done = bool(data.get("ch6_sumur_done", false))
	ch6_sumur_charm_taken = bool(data.get("ch6_sumur_charm_taken", false))
	ch7_akar_done = bool(data.get("ch7_akar_done", false))
	ch7_akar_supply_taken = bool(data.get("ch7_akar_supply_taken", false))
	ch7_gamelan_done = bool(data.get("ch7_gamelan_done", false))
	ch7_gamelan_supply_taken = bool(data.get("ch7_gamelan_supply_taken", false))
	ch7_petilasan_done = bool(data.get("ch7_petilasan_done", false))
	ch7_petilasan_supply_taken = bool(data.get("ch7_petilasan_supply_taken", false))
	subzones_intro_seen.clear()
	var raw_sub_intro: Variant = data.get("subzones_intro_seen", [])
	if raw_sub_intro is Array:
		for s_item: Variant in raw_sub_intro:
			var s_str: String = str(s_item)
			if not s_str.is_empty() and not subzones_intro_seen.has(s_str):
				subzones_intro_seen.append(s_str)
	var past_ch6: bool = GameManager.current_chapter > GameManager.ChapterId.CHAPTER_6
	ch6_guardian_left_aligned = bool(data.get("ch6_guardian_left_aligned", past_ch6))
	ch6_guardian_right_aligned = bool(data.get("ch6_guardian_right_aligned", past_ch6))
	ch6_pursuit_started = bool(data.get("ch6_pursuit_started", false))
	var lanterns7: Variant = data.get("ch7_lanterns_lit", [false, false, false])
	if lanterns7 is Array and lanterns7.size() == 3:
		ch7_lanterns_lit = [bool(lanterns7[0]), bool(lanterns7[1]), bool(lanterns7[2])]
	else:
		ch7_lanterns_lit = [false, false, false]
	ch7_clue_prasasti_1966 = bool(data.get("ch7_clue_prasasti_1966", false))
	ch7_clue_darma_diary = bool(data.get("ch7_clue_darma_diary", false))
	ch7_note_sesajen_1966 = bool(data.get("ch7_note_sesajen_1966", false))
	ch7_gong_struck = bool(data.get("ch7_gong_struck", false))
	ch7_cauldron_left_lit = bool(data.get("ch7_cauldron_left_lit", false))
	ch7_cauldron_right_lit = bool(data.get("ch7_cauldron_right_lit", false))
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
			_add_log("Hari 1 - Orientasi HP", "HP Bima siap dipakai untuk memantau Peta GPS, Equipment survival, Galeri, dan Pesan.")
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


static func format_rupiah(amount: int) -> String:
	var neg: bool = amount < 0
	var digits: String = str(absi(amount))
	var out: String = ""
	var count: int = 0
	for i: int in range(digits.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "." + out
		out = digits[i] + out
		count += 1
	return ("-Rp " if neg else "Rp ") + out


func has_upgrade(upg_id: String) -> bool:
	return bool(warung_upgrades.get(upg_id, false))


func grant_patrol_stipend(stipend_key: String, amount: int, reason: String) -> void:
	if bool(patrol_stipend_claimed.get(stipend_key, false)):
		return
	patrol_stipend_claimed[stipend_key] = true
	rupiah += amount
	_add_log(reason, "Menerima %s untuk kebutuhan operasional lapangan di Desa Kalirejo." % format_rupiah(amount))
	GameManager.push_notification(reason, "Saldo +%s (Total: %s)." % [format_rupiah(amount), format_rupiah(rupiah)], 4.0)
	inventory_updated.emit()


func get_day4_village_clue_count() -> int:
	var cnt: int = 0
	for k: String in ["sumur", "lincak", "sawah"]:
		if bool(ch1_day4_village_clues.get(k, false)):
			cnt += 1
	return cnt

func mark_day4_desa_meet_done() -> void:
	if ch1_day4_desa_visited:
		return
	ch1_day4_desa_visited = true
	grant_patrol_stipend("day4_transport", 25000, "Uang Transport Dinas (Hari 4)")
	add_consumable("herb", 1)
	inventory_updated.emit()
	_add_log("Hari 4 - Warung Desa Kalirejo", "Stok busi genset di Warung Pak Slamet kosong, sehingga Pak Slamet mengarahkan ke petani pompa air di sawah belakang kampung. Jaka & Sari yang mendengar soal Pak Darma ikut menemani Bima berkeliling gang warga.")
	quest_updated.emit()
	GameManager.save_game()

func complete_day4_sawah_busi() -> void:
	if ch1_busi_collected and bool(ch1_day4_village_clues.get("sawah", false)):
		return
	ch1_day4_village_clues["sawah"] = true
	ch1_busi_collected = true
	inventory_updated.emit()
	grant_patrol_stipend("day4_kalirejo_survey", 15000, "Tanda Terima Kasih Warga Kalirejo")
	_add_log("Busi Genset Didapat - Pematang Sawah", "Mas Pardi (petani pompa air) memberikan satu busi 2-tak cadangan untuk genset Pos Sektor IV, dan memperingatkan Bima, Jaka, serta Sari soal kabut cepat dari kaki Gunung Sela.")
	GameManager.push_notification("Item Kunci Didapat!", "Busi Genset Cadangan masuk ke Inventory HP. Kembali ke Halte Bus Desa Kalirejo bersama Jaka & Sari sebelum badai turun!", 6.2)
	quest_updated.emit()
	GameManager.save_game()


func _activate_titipan_if_new(titipan_id: String, title: String, desc: String) -> void:
	if int(titipan_warga.get(titipan_id, 0)) == 0:
		titipan_warga[titipan_id] = 1
		_add_log(title, desc)
		quest_updated.emit()


func get_warung_phase_key() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		return "ch5"
	if GameManager.current_day >= 5:
		return "day5"
	return "day4"


func get_warung_discount_rate() -> float:
	return 0.20 if int(titipan_warga.get("slamet_resin", 0)) >= 2 else 0.0


func get_warung_price(base_price: int) -> int:
	var disc: float = get_warung_discount_rate()
	if disc <= 0.0:
		return base_price
	var discounted: int = int(round((float(base_price) * (1.0 - disc)) / 1000.0)) * 1000
	return maxi(1000, discounted)


func get_warung_stock_max(base_stock: int) -> int:
	var phase: String = get_warung_phase_key()
	if phase == "ch5":
		return maxi(1, base_stock - 2)
	if phase == "day5":
		return maxi(1, base_stock - 1)
	return base_stock


func get_warung_stock_remaining(item_id: String, base_stock: int) -> int:
	var max_s: int = get_warung_stock_max(base_stock)
	var key: String = "%s:%s" % [get_warung_phase_key(), item_id]
	var bought: int = int(warung_stock_bought.get(key, 0))
	return maxi(0, max_s - bought)


func _localize_catalog(items: Array[Dictionary]) -> Array[Dictionary]:
	if Loc.get_active_language() == Loc.DEFAULT_FALLBACK_LANG:
		return items
	for entry: Dictionary in items:
		for k: String in ["name", "label", "desc", "effect", "npc", "title", "reward_text", "progress_text"]:
			if entry.has(k) and entry[k] is String:
				entry[k] = Loc.tr_story(str(entry[k]))
	return items


func get_warung_buy_catalog() -> Array[Dictionary]:
	return _localize_catalog([
		{
			"id": "kopi_tubruk",
			"name": "Kopi Tubruk Sachet",
			"effect": "Menyegarkan tenaga & menenangkan pikiran",
			"desc": "Kopi hitam pekat khas warung desa untuk menjaga fokus saat malam.",
			"price": 18000,
			"stock": 4,
			"icon": "res://assets/textures/items/item_kopi_tubruk.png",
		},
		{
			"id": "battery_alkaline",
			"name": "Baterai Alkaline AA",
			"effect": "Mengisi ulang daya senter",
			"desc": "Masuk ke tas sebagai cadangan daya saat ekspedisi hutan gelap.",
			"price": 32000,
			"stock": 3,
			"icon": "res://assets/textures/items/item_battery_alkaline.png",
		},
		{
			"id": "jamu_tolak",
			"name": "Jamu Racikan Bu Ratna",
			"effect": "Memulihkan luka, tenaga & meredakan panik",
			"desc": "Ramuan empon-empon hangat untuk memulihkan luka dan meredakan gemetar.",
			"price": 28000,
			"stock": 3,
			"icon": "res://assets/textures/items/item_jamu_tolak.png",
		},
		{
			"id": "ransum_kaleng",
			"name": "Ransum Kaleng Dinas",
			"effect": "Mengenyangkan & memulihkan tenaga",
			"desc": "Makanan kaleng padat kalori, tahan lama untuk patroli panjang.",
			"price": 26000,
			"stock": 3,
			"icon": "res://assets/textures/items/item_ration.png",
		},
		{
			"id": "p3k_warung",
			"name": "Kotak P3K Lapangan",
			"effect": "Perawatan darurat untuk luka berat",
			"desc": "Perban steril dan antiseptik lengkap untuk cedera berat.",
			"price": 48000,
			"stock": 2,
			"icon": "res://assets/textures/items/item_medkit.png",
		},
		{
			"id": "bamboo_water",
			"name": "Air Mineral / Bambu",
			"effect": "Menyegarkan napas & meredakan dahaga",
			"desc": "Bekal minum bersih untuk mencegah kelelahan saat berlari.",
			"price": 14000,
			"stock": 4,
			"icon": "res://assets/textures/items/item_bamboo_water.png",
		},
	])


func get_warung_upgrade_catalog() -> Array[Dictionary]:
	return _localize_catalog([
		{
			"id": "upg_led_module",
			"name": "Modul LED Hemat Daya",
			"effect": "Daya senter jauh lebih hemat",
			"desc": "Reflektor LED efisien yang langsung menggantikan bohlam standar senter dinas.",
			"price": 85000,
			"icon": "res://assets/textures/items/item_upg_led.png",
		},
		{
			"id": "upg_jungle_boots",
			"name": "Sepatu Boot Hutan Polhut",
			"effect": "Langkah lari lebih ringan & napas cepat pulih",
			"desc": "Sol karet tebal anti-selip. Sangat membantu saat menghindar di jalur berlumpur.",
			"price": 95000,
			"icon": "res://assets/textures/items/item_upg_boots.png",
		},
		{
			"id": "upg_powerbank",
			"name": "Powerbank Lapangan",
			"effect": "Daya senter cepat pulih & baterai lebih awet",
			"desc": "Cadangan daya kedap air untuk menjaga senter dan HP tetap hidup di hutan.",
			"price": 110000,
			"icon": "res://assets/textures/items/item_upg_powerbank.png",
		},
		{
			"id": "upg_amulet_oil",
			"name": "Minyak Rempah Mbah Wiro",
			"effect": "Rasa panik cepat reda secara pasif",
			"desc": "Minyak gosok herbal beraroma cengkih dan serai. Bisa didapat gratis lewat Titipan Mbah Wiro.",
			"price": 75000,
			"icon": "res://assets/textures/items/item_upg_oil.png",
		},
	])


func get_warung_sell_catalog() -> Array[Dictionary]:
	return _localize_catalog([
		{"id": "mushroom", "name": "Jamur Hutan", "price": 12000, "icon": "res://assets/textures/items/item_mushroom.png"},
		{"id": "berry", "name": "Buah Berry Hutan", "price": 10000, "icon": "res://assets/textures/items/item_berry.png"},
		{"id": "herb", "name": "Daun Herbal Hutan", "price": 16000, "icon": "res://assets/textures/items/item_herb.png"},
		{"id": "resin", "name": "Getah Pinus (Resin)", "price": 22000, "icon": "res://assets/textures/items/item_resin.png"},
		{"id": "honey", "name": "Sarang Madu Liar", "price": 32000, "icon": "res://assets/textures/items/item_honey.png"},
		{"id": "bamboo_water", "name": "Air Bambu", "price": 9000, "icon": "res://assets/textures/items/item_bamboo_water.png"},
	])


func get_titipan_catalog() -> Array[Dictionary]:
	var mush_have: int = int(consumables.get("mushroom", 0))
	var resin_have: int = int(consumables.get("resin", 0))
	var wiro_proof: bool = ch1_notice_board_inspected or ch1_logbook_read or ch1_day5_darma_desk_checked
	return _localize_catalog([
		{
			"id": "ratna_herbal",
			"giver": "Bu Ratna (Warga Kalirejo)",
			"title": "Bahan Jamu Segar",
			"desc": "Bu Ratna butuh 2 Jamur Hutan segar dari sekitar Sektor IV untuk bahan jamu hangat.",
			"progress_text": "Jamur Hutan: %d / 2" % mini(mush_have, 2),
			"reward_text": "+Rp 45.000  &  2x Jamu Bu Ratna",
			"can_claim": mush_have >= 2,
			"done": int(titipan_warga.get("ratna_herbal", 0)) >= 2,
			"icon": "res://assets/textures/items/item_jamu_tolak.png",
		},
		{
			"id": "slamet_resin",
			"giver": "Pak Slamet (Penjaga Warung)",
			"title": "Getah Pinus Penerangan",
			"desc": "Pak Slamet meminta 2 Getah Pinus untuk bahan obor cadangan bila listrik desa padam.",
			"progress_text": "Getah Pinus: %d / 2" % mini(resin_have, 2),
			"reward_text": "+Rp 50.000  &  Diskon Warung 20%",
			"can_claim": resin_have >= 2,
			"done": int(titipan_warga.get("slamet_resin", 0)) >= 2,
			"icon": "res://assets/textures/items/item_resin.png",
		},
		{
			"id": "wiro_patok",
			"giver": "Mbah Wiro (Sesepuh Kalirejo)",
			"title": "Catatan Lama Sektor IV",
			"desc": "Periksa Buku Log Pak Darma atau Papan Pengumuman di Pos Sektor IV lalu laporkan kabarnya.",
			"progress_text": "Catatan Pos Diperiksa: %s" % ("Sudah" if wiro_proof else "Belum"),
			"reward_text": "Minyak Rempah Mbah Wiro (Permanen)",
			"can_claim": wiro_proof,
			"done": int(titipan_warga.get("wiro_patok", 0)) >= 2,
			"icon": "res://assets/textures/items/item_upg_oil.png",
		},
	])


func get_ready_titipan_count() -> int:
	var ready: int = 0
	for t: Dictionary in get_titipan_catalog():
		if not bool(t.get("done", false)) and bool(t.get("can_claim", false)):
			ready += 1
	return ready


func buy_warung_item(item_id: String, price: int, label: String, is_upgrade: bool = false, base_stock: int = 99) -> bool:
	if is_upgrade and has_upgrade(item_id):
		GameManager.push_notification("Sudah Terpasang", "%s sudah aktif pada perlengkapan Bima." % label, 2.6)
		return false
	if not is_upgrade and base_stock < 99:
		if get_warung_stock_remaining(item_id, base_stock) <= 0:
			AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -10.0, 0.05)
			GameManager.push_notification("Stok Habis", "Persediaan %s di warung sedang kosong." % label, 2.8)
			return false
	if rupiah < price:
		AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -10.0, 0.05)
		GameManager.push_notification("Uang Tidak Cukup", "Saldo %s. Butuh %s untuk %s." % [format_rupiah(rupiah), format_rupiah(price), label], 3.0)
		return false
	rupiah -= price
	if is_upgrade:
		warung_upgrades[item_id] = true
		_add_log("Perlengkapan Baru: %s" % label, "Dibeli di Warung Kalirejo seharga %s dan langsung terpasang." % format_rupiah(price))
		AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.04)
		GameManager.push_notification("Upgrade Terpasang", "%s aktif permanen! Sisa saldo: %s." % [label, format_rupiah(rupiah)], 3.6)
	else:
		if base_stock < 99:
			var skey: String = "%s:%s" % [get_warung_phase_key(), item_id]
			warung_stock_bought[skey] = int(warung_stock_bought.get(skey, 0)) + 1
		if item_id == "battery":
			GameManager.heal_and_feed(0.0, 0.0, 0.0, 50.0)
		else:
			add_consumable(item_id, 1)
		AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -8.0, 0.04)
		GameManager.push_notification("Pembelian Berhasil", "Membeli %s (%s). Sisa: %s." % [label, format_rupiah(price), format_rupiah(rupiah)], 3.0)
	inventory_updated.emit()
	quest_updated.emit()
	return true


func sell_forest_item(item_id: String, sell_price: int, label: String) -> bool:
	var qty: int = int(consumables.get(item_id, 0))
	if qty <= 0:
		return false
	consumables[item_id] = qty - 1
	rupiah += sell_price
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -10.0, 0.08)
	GameManager.push_notification("Hasil Hutan Terjual", "Menjual 1x %s (+%s). Saldo: %s." % [label, format_rupiah(sell_price), format_rupiah(rupiah)], 2.8)
	inventory_updated.emit()
	return true


func claim_titipan_warga(titipan_id: String) -> bool:
	if int(titipan_warga.get(titipan_id, 0)) >= 2:
		return false
	match titipan_id:
		"ratna_herbal":
			if int(consumables.get("mushroom", 0)) < 2:
				return false
			consumables["mushroom"] = int(consumables.get("mushroom", 0)) - 2
			titipan_warga["ratna_herbal"] = 2
			rupiah += 45000
			add_consumable("jamu_tolak", 2)
			_add_log("Titipan Bu Ratna Selesai", "Menyerahkan 2 Jamur Hutan ke Bu Ratna. Mendapat Rp 45.000 dan 2 botol Jamu Racikan.")
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -6.0, 0.05)
			GameManager.push_notification("Titipan Bu Ratna Selesai!", "Dapat +Rp 45.000 dan 2x Jamu Racikan Bu Ratna.", 4.2)
		"slamet_resin":
			if int(consumables.get("resin", 0)) < 2:
				return false
			consumables["resin"] = int(consumables.get("resin", 0)) - 2
			titipan_warga["slamet_resin"] = 2
			rupiah += 50000
			_add_log("Titipan Pak Slamet Selesai", "Menyerahkan 2 Getah Pinus ke Pak Slamet. Mendapat Rp 50.000 dan Diskon Warung 20% permanen.")
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -6.0, 0.05)
			GameManager.push_notification("Titipan Pak Slamet Selesai!", "Dapat +Rp 50.000 dan Diskon Warung 20% permanen!", 4.5)
		"wiro_patok":
			var wiro_proof: bool = ch1_notice_board_inspected or ch1_logbook_read or ch1_day5_darma_desk_checked
			if not wiro_proof:
				return false
			titipan_warga["wiro_patok"] = 2
			warung_upgrades["upg_amulet_oil"] = true
			_add_log("Titipan Mbah Wiro Selesai", "Mbah Wiro menitipkan Minyak Rempah tradisional. Aromanya membantu menjaga kesadaran Bima saat kabut menebal.")
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.04)
			GameManager.push_notification("Titipan Mbah Wiro Selesai!", "Minyak Rempah Mbah Wiro aktif permanen (meredam panik).", 4.5)
		_:
			return false
	_check_armory_secret_hint()
	inventory_updated.emit()
	quest_updated.emit()
	return true


func is_armory_secret_unlocked() -> bool:
	var all_titipan: bool = int(titipan_warga.get("ratna_herbal", 0)) >= 2 and int(titipan_warga.get("slamet_resin", 0)) >= 2 and int(titipan_warga.get("wiro_patok", 0)) >= 2
	return all_titipan and ch1_day5_darma_desk_checked


func is_handgun_usable_now() -> bool:
	if GameManager.god_mode_enabled and ch5_handgun_found and ch7_handgun_ammo_found:
		return true
	return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7 and ch5_handgun_found and ch7_handgun_ammo_found


func seed_debug_prerequisites_for(chapter: GameManager.ChapterId, sub_zone: GameManager.Ch1SubZone = GameManager.Ch1SubZone.POS_SEKTOR_IV) -> void:
	var is_ch2b: bool = (chapter == GameManager.ChapterId.CHAPTER_2B)
	var ch_ord: int = int(chapter)
	if is_ch2b:
		ch_ord = 2
	var need_ch1_d1_3: bool = (ch_ord >= 2) or (chapter == GameManager.ChapterId.CHAPTER_1 and sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV)
	var need_ch1_d4: bool = (ch_ord >= 2) or (chapter == GameManager.ChapterId.CHAPTER_1 and (sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS or sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO))
	var need_ch1_d5: bool = (ch_ord >= 2) or (chapter == GameManager.ChapterId.CHAPTER_1 and sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO)
	var need_ch1_all: bool = (ch_ord >= 2)

	if need_ch1_d1_3:
		ch1_arrived_post = true
		ch1_hendra_briefed = true
		ch1_day1_unpacked = true
		ch1_phone_tutorial_done = true
		ch1_logbook_read = true
		ch1_day1_coffee_done = true
		ch1_day1_waited_dusk = true
		ch1_fuel_collected = true
		ch1_genset_running = true
		ch1_day1_door_locked = true
		ch1_day1_waited_night = true
		ch1_day1_radio_done = true
		ch1_day1_slept = true
		ch1_axe_collected = true
		if not quick_slots.has("axe"):
			quick_slots.append("axe")
		ch1_day2_door_inspected = true
		ch1_day2_coffee_done = true
		ch1_day2_antenna_checked = true
		ch1_supply_collected = true
		ch1_day2_supply_notified = true
		ch1_day2_waited_night = true
		ch1_day2_radio_done = true
		ch1_day2_slept = true
		ch1_day3_waited_d3_night = true
		ch1_day3_d3_radio_done = true
		ch1_day3_forest_patrol_started = true
		ch1_day3_biome_patoks = {"jurang": true, "rawa": true, "rimba": true}
		ch1_day3_forest_patrol_done = true
		ch1_day3_slept = true
		ch1_day4_coffee_done = true
		for i_yl: int in range(ch1_yard_logs_cleared.size()):
			ch1_yard_logs_cleared[i_yl] = true
		for i_pt: int in range(ch1_patok_checked.size()):
			ch1_patok_checked[i_pt] = true
		for i_pl: int in range(ch1_patrol_logs_cleared.size()):
			ch1_patrol_logs_cleared[i_pl] = true
		for i_fg: int in range(ch1_forage_collected.size()):
			ch1_forage_collected[i_fg] = true
		for i_ex: int in range(ch1_extra_logs_cleared.size()):
			ch1_extra_logs_cleared[i_ex] = true

	if need_ch1_d4:
		ch1_day4_desa_visited = true
		ch1_day4_village_clues = {"sumur": true, "lincak": true, "sawah": true}
		ch1_busi_collected = true
		ch1_busi_installed = true
		ch1_day4_returned_post = true
		ch1_day4_waited_rain = true
		ch1_day4_rain_genset_checked = true
		ch1_day4_radio_done = true
		ch1_day4_slept = true
		ch1_day5_antenna_checked = true

	if need_ch1_d5:
		ch1_day5_office_visited = true
		ch1_day5_nita_greeted = true
		ch1_day5_office_monologue_done = true
		ch1_day5_darma_desk_checked = true
		ch1_day5_warned_sari_jaka = true
		ch1_day5_returned_post = true
		ch1_day5_waited_rain = true
		ch1_day5_door_locked = true
		ch1_day5_radio_done = true
		ch1_day5_slept = true
		ch1_day3_genset_checked = true
		ch1_road_checked = true
		ch1_day6_halte_note_found = true

	if need_ch1_all:
		ch1_day6_kalirejo_visited = true
		ch1_day6_kalirejo_checked = true
		ch1_day6_returned_post = true
		ch1_day3_supplies_packed = true
		ch1_torn_pages_found = true
		ch1_day6_slept = true
		ch1_day7_coffee_done = true
		ch1_day7_halte_checked = true
		ch1_day7_gate_checked = true
		ch1_day3_waited_night = true
		ch1_day3_radio_done = true

	if is_ch2b or ch_ord >= 3:
		ch2_clue_pembalak = true
		ch2_clue_jurang = true
		ch2_clue_rawa = true
		ch2_final_log_found = true
		ch2_golok_collected = true
		if not quick_slots.has("golok"):
			quick_slots.append("golok")

	if (not is_ch2b) and ch_ord >= 3:
		ch2_escaped = true
		ch2b_hendra_ht_done = true

	if (not is_ch2b) and ch_ord >= 4:
		ch3_clue_daftar = true
		ch3_clue_pesan = true
		ch3_clue_sesajen = true
		ch3_kentongan_rung = true
		ch3_kentongan_strikes = 3
		ch3_kentongan_signal_done = true
		ch3_kades_box_opened = true
		ch3_note_klinik_read = true
		ch3_note_kades_read = true
		ch3_talked_sari = true
		ch3_talked_jaka = true
		ch3_confronted_darma = true
		ch3_hendra_arrived = true

	if (not is_ch2b) and ch_ord >= 5:
		ch4_chase_completed = true
		ch4_talked_sari = true
		ch4_talked_jaka = true
		ch4_talked_darma = true
		ch4_car_inspected = true
		ch4_clue_depot_log = true
		ch4_clue_carriage_note = true
		ch4_signal_unlocked = true
		ch4_lever_pulled = true
		ch4_brake_key_taken = true
		ch4_note_telegraph_read = true
		ch4_lorry_stage = 3
		ch4_tunnel_talked_sari = true
		ch4_tunnel_talked_jaka = true
		ch4_tunnel_talked_darma = true

	if (not is_ch2b) and ch_ord >= 6:
		ch5_hendra_confessed = true
		ch5_archive_key_found = true
		ch5_clue_lobby_ledger = true
		ch5_clue_radio_log = true
		ch5_safe_unlocked = true
		ch5_blackout_active = false
		ch5_breaker_restored = true
		ch5_note_darma_photo_read = true
		ch5_pendopo_key_received = true

	if (not is_ch2b) and ch_ord >= 7:
		ch6_clue_camp_1996 = true
		ch6_clue_boat_1996 = true
		ch6_note_bagus_dogtag = true
		ch6_braziers_lit = [true, true, true]
		ch6_patok_states = ["broken", "broken", "reinforced"]
		ch6_guardian_left_aligned = true
		ch6_guardian_right_aligned = true
		ch6_pursuit_started = true

	inventory_updated.emit()
	quest_updated.emit()


func apply_god_mode_unlocks() -> void:
	rupiah = 999000
	for k: String in ALL_CONSUMABLE_KEYS:
		consumables[k] = 5
	selected_consumable = "kopi_tubruk"
	warung_upgrades = {
		"upg_led_module": true,
		"upg_jungle_boots": true,
		"upg_powerbank": true,
		"upg_amulet_oil": true,
	}
	ch1_supply_collected = true
	ch1_axe_collected = true
	ch2_golok_collected = true
	ch2_kayu_sakti_collected = true
	ch2_belati_karat_collected = true
	quick_slots = ["flashlight", "axe", "golok", "belati_karat", "kayu_sakti"]
	ch1_logbook_read = true
	ch1_notice_board_inspected = true
	ch1_busi_collected = true
	ch2_armory_key_found = true
	ch5_handgun_found = true
	ch7_handgun_ammo_found = true
	handgun_ammo = 99
	_add_log("GOD MODE AKTIF", "New Game debug dengan semua item, Rp 999.000, 4 Upgrade Warung, dan Pistol Dinas Polhut 1996 (99 peluru) terbuka sejak awal.")
	GameManager.push_notification("GOD MODE AKTIF", "Semua item, Kapak, Golok Pembalak, Rp 999.000, Upgrade, & Pistol HK USP (99 peluru) terbuka!", 5.0)
	inventory_updated.emit()
	quest_updated.emit()


func _check_armory_secret_hint() -> void:
	if armory_secret_hint_logged or not is_armory_secret_unlocked():
		return
	armory_secret_hint_logged = true
	_add_log("Petunjuk Rahasia Regu 1996", "Dari keterangan warga Kalirejo & memo Pak Darma: kunci lemari senjata besi Pos Induk terjatuh di ceruk akar tersembunyi di sisi kiri Jurang Akar (Bab 2).")
	GameManager.push_notification("Petunjuk Rahasia Terbuka", "Cek catatan Log HP mengenai Kunci Lemari Senjata Regu 1996!", 5.0)


# Alias terbaca untuk flag legacy Hari 6/7 (key JSON tetap sama agar save lama 100% aman)
func is_day6_genset_checked() -> bool:
	return ch1_day3_genset_checked

func is_day6_supplies_packed() -> bool:
	return ch1_day3_supplies_packed

func is_day7_waited_night() -> bool:
	return ch1_day3_waited_night


func complete_keypad_puzzle(puzzle_id: String) -> void:
	match puzzle_id:
		"ch3_kades_lockbox":
			if ch3_kades_box_opened:
				return
			ch3_kades_box_opened = true
			AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -4.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch3_kades_box.ogg", -1.0)
			GameManager.horror_pulse.emit(0.55)
			_add_log("Bukti Peti Arsip Kades (1815)", "Salinan Kontrak Segel 1966 & Surat Tugas Palsu Pak Darma ditemukan! Tertera tanda tangan basah Pak Hendra sebagai Koordinator Penyegel Sektor IV. Sekarang hadapi Pak Darma di Gerbang Segel Utara!")
			GameManager.push_notification("Bukti Kontrak 1966 Ditemukan!", "Salinan kontrak bertanda tangan Pak Hendra ada di tanganmu. Hadapi Pak Darma di Gerbang Segel Utara!", 7.0)
			quest_updated.emit()
			GameManager.save_game()
		"ch4_signal_lockbox":
			if ch4_signal_unlocked:
				return
			ch4_signal_unlocked = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch4_signal_unlocked.ogg", -1.0)
			_add_log("Panel Tuas Wesel Terbuka (6604)", "Gembok pengaman tuas wesel di Pos Jaga Rel berhasil dibuka dengan sandi 6604. Sekarang tarik tuas wesel untuk meluruskan jalur rel ke terowongan utara!")
			GameManager.push_notification("Panel Wesel Terbuka!", "Sandi 6604 diterima! Tarik tuas wesel sekarang untuk meluruskan jalur lori kayu.", 6.5)
			quest_updated.emit()
			GameManager.save_game()
		"ch5_archive_safe":
			if ch5_safe_unlocked:
				return
			ch5_safe_unlocked = true
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch5_safe_unlocked.ogg", -1.0)
			_add_log("Brankas Arsip Terbuka (9611)", "Pintu brankas baja terbuka dengan sandi 9611! Di dalamnya tersimpan map tebal bertanda segel merah: Berkas Asli Perjanjian 1966.")
			GameManager.push_notification("Brankas Arsip Terbuka!", "Sandi 9611 benar! Baca Berkas Asli Perjanjian 1966 di meja sekarang.", 6.5)
			quest_updated.emit()
			GameManager.save_game()


func _play_npc_variant(npc_key: String, speaker: String, variants: Array) -> void:
	if variants.is_empty():
		return
	var idx: int = int(_npc_talk_cycle.get(npc_key, 0)) % variants.size()
	_npc_talk_cycle[npc_key] = idx + 1
	var entry: Array = variants[idx] as Array
	if entry.size() < 3:
		return
	AudioManager.play_voice(str(entry[0]), -1.0)
	GameManager.push_notification(speaker, str(entry[1]), float(entry[2]))
