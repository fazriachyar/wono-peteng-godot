extends Node

signal quest_updated()
signal inventory_updated()
signal dialogue_logged(speaker: String, text: String)

# === HARI 1: Adaptasi & Rutinitas Normal Polhut ===
var ch1_arrived_post: bool = false
var ch1_day1_unpacked: bool = false
var ch1_logbook_read: bool = false
var ch1_yard_logs_cleared: Array[bool] = [false, false, false]
var ch1_day1_coffee_done: bool = false
var ch1_fuel_collected: bool = false
var ch1_genset_running: bool = false
var ch1_day1_door_locked: bool = false
var ch1_day1_radio_done: bool = false
var ch1_day1_slept: bool = false

# === HARI 2: Rutinitas Lapangan Berat + Kejanggalan ===
var ch1_day2_door_inspected: bool = false
var ch1_day2_coffee_done: bool = false
var ch1_patok_checked: Array[bool] = [false, false, false]
var ch1_patrol_logs_cleared: Array[bool] = [false, false]
var ch1_day2_antenna_checked: bool = false
var ch1_supply_collected: bool = false
var ch1_day2_radio_done: bool = false
var ch1_day2_slept: bool = false

# === HARI 3: Rutinitas Kacau & Titik Tanpa Kembali ===
var ch1_day3_genset_checked: bool = false
var ch1_road_checked: bool = false
var ch1_day3_supplies_packed: bool = false
var ch1_torn_pages_found: bool = false
var ch1_day3_radio_done: bool = false

# === CHAPTER 2: Investigasi Murni Petunjuk Hutan Larangan ===
var ch2_clue_pembalak: bool = false
var ch2_clue_jurang: bool = false
var ch2_clue_rawa: bool = false
var ch2_final_log_found: bool = false
var ch2_escaped: bool = false

# === CHAPTER 3: Desa Kosong Dukuh Sela (NPC Rigged Mixamo) ===
var ch3_talked_sari: bool = false
var ch3_talked_jaka: bool = false
var ch3_confronted_darma: bool = false
var ch3_hendra_arrived: bool = false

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
	ch1_day1_unpacked = false
	ch1_logbook_read = false
	ch1_yard_logs_cleared = [false, false, false]
	ch1_day1_coffee_done = false
	ch1_fuel_collected = false
	ch1_genset_running = false
	ch1_day1_door_locked = false
	ch1_day1_radio_done = false
	ch1_day1_slept = false

	ch1_day2_door_inspected = false
	ch1_day2_coffee_done = false
	ch1_patok_checked = [false, false, false]
	ch1_patrol_logs_cleared = [false, false]
	ch1_day2_antenna_checked = false
	ch1_supply_collected = false
	ch1_day2_radio_done = false
	ch1_day2_slept = false

	ch1_day3_genset_checked = false
	ch1_road_checked = false
	ch1_day3_supplies_packed = false
	ch1_torn_pages_found = false
	ch1_day3_radio_done = false

	ch2_clue_pembalak = false
	ch2_clue_jurang = false
	ch2_clue_rawa = false
	ch2_final_log_found = false
	ch2_escaped = false
	ch3_talked_sari = false
	ch3_talked_jaka = false
	ch3_confronted_darma = false
	ch3_hendra_arrived = false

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
		"[HARI 1 - POS SEKTOR IV] Bima ditugaskan menggantikan Pak Darma yang mendadak cuti tanpa serah terima."
	]
	quest_updated.emit()
	inventory_updated.emit()


func get_yard_log_count() -> int:
	var c: int = 0
	for done: bool in ch1_yard_logs_cleared:
		if done:
			c += 1
	return c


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
	return get_patok_count() >= 3 and get_patrol_log_count() >= 2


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


func get_chapter_title() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		return "Chapter 3 — Dukuh Sela"
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return "Menuju Dukuh Sela — Pos Sektor IV"
		return "Hari %d — Pos Sektor IV" % GameManager.current_day
	return "Hutan Larangan — %s" % GameManager.get_forest_zone_name()


func get_active_objective() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		if not ch3_talked_sari:
			return "[Dukuh Sela] Temui & bicara dengan Sari di dekat Balai Desa."
		if not ch3_talked_jaka:
			return "[Dukuh Sela] Temui Jaka yang terluka di dekat tumpukan kayu timur."
		if not ch3_confronted_darma:
			return "[Dukuh Sela] Hadapi Pak Darma di depan Gerbang Segel Utara."
		return "[Dukuh Sela] Pak Hendra tiba di Gerbang Selatan! Tentukan nasib Dukuh Sela."
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return "Gunakan Radio HT di meja jaga untuk keputusan akhir: Lapor Pak Hendra atau Lanjut ke Desa Sela."
		# === HARI 1 ===
		if not ch1_arrived_post:
			return "[Hari 1] Susuri jalan setapak menuju Pos Pengawasan Sektor IV."
		if not ch1_day1_unpacked:
			return "[Hari 1] Masuk ke kamar tidur dan letakkan ranselmu di samping ranjang."
		if not ch1_logbook_read:
			return "[Hari 1] Masuk ke Ruang Arsip dan periksa Buku Log Pak Darma."
		if get_yard_log_count() < 3:
			return "[Hari 1] Bersihkan kayu/dahan tumbang di sekitar halaman pos dengan Kapak (%d/3)." % get_yard_log_count()
		if not ch1_day1_coffee_done:
			return "[Hari 1] Masak air & seduh kopi hangat di kompor dapur pos."
		if not ch1_fuel_collected:
			return "[Hari 1] Matahari mulai turun — ambil Jeriken Bensin di gudang samping pos."
		if not ch1_genset_running:
			return "[Hari 1] Nyalakan Genset di belakang pos agar listrik & radio aktif."
		if not ch1_day1_door_locked:
			return "[Hari 1] Kunci pintu depan pos sebelum malam makin gelap."
		if not ch1_day1_radio_done:
			return "[Hari 1] Lapor laporan harian Hari 1 ke Pak Hendra lewat Radio HT."
		if not ch1_day1_slept:
			return "[Hari 1] Istirahat & tidur di ranjang kamar tidur pos."
		# === HARI 2 ===
		if not ch1_day2_door_inspected:
			return "[Hari 2] Periksa pintu depan pos yang terasa dingin & terbuka sedikit!"
		if not ch1_day2_coffee_done:
			return "[Hari 2] Seduh kopi hangat di dapur sebelum berangkat patroli."
		if not is_day2_fieldwork_done():
			return "[Hari 2] Patroli Patok Batas (%d/3) & bersihkan kayu tumbang jalur patroli (%d/2)." % [get_patok_count(), get_patrol_log_count()]
		if not ch1_day2_antenna_checked:
			return "[Hari 2] Periksa tiang Antena Radio di samping kanan pos — sinyal mulai terganggu."
		if not ch1_supply_collected:
			return "[Hari 2] Ambil Kardus Paket Suplai di pinggir jalan aspal & baca nota kurir."
		if not ch1_day2_radio_done:
			return "[Hari 2] Lapor laporan harian Hari 2 ke Pak Hendra di Radio HT meja jaga."
		if not ch1_day2_slept:
			return "[Hari 2] Kembali ke kamar tidur untuk beristirahat sebelum esok hari."
		# === HARI 3 ===
		if not ch1_day3_genset_checked:
			return "[Hari 3] Listrik pos padam! Cek Genset di belakang pos sekarang."
		if not ch1_road_checked:
			return "[Hari 3] Lari ke jalan aspal selatan untuk mengecek akses keluar & sinyal HP!"
		if not ch1_day3_supplies_packed:
			return "[Hari 3] Jalan keluar buntu! Kumpulkan bekal darurat (air, herbal & baterai) di dapur."
		if not ch1_torn_pages_found:
			return "[Hari 3] Geledah laci Nakas di kamar tidur mencari catatan tersembunyi Pak Darma."
		if not ch1_day3_radio_done:
			return "[Hari 3] Lakukan panggilan darurat terakhir ke Pak Hendra lewat Radio HT."
		return "[Hari 3] Gerbang Utara terbuka! Masuk ke Hutan Larangan mencari Pak Darma & pemancar darurat."
	else:
		if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
			if GameManager.ch2_loop_count == 0:
				return "Susuri jalur Hutan Larangan menuju persimpangan tanpa tanda. (Petunjuk: %d/3)" % get_ch2_clue_count()
			return "Jalur terasa berulang... terus melangkah dan pilih cabang di persimpangan."
		match GameManager.ch2_zone:
			GameManager.ForestZone.RIMBA_PEMBALAK:
				if not ch2_clue_pembalak:
					return "Cari & baca Catatan Kamp Pembalak di area Hutan Gundul."
			GameManager.ForestZone.JURANG_AKAR:
				if not ch2_clue_jurang:
					return "Temukan Lencana & Catatan Peringatan Pak Darma di pangkal akar raksasa."
			GameManager.ForestZone.RAWA_KABUT:
				if not ch2_clue_rawa:
					return "Periksa Tas Lapangan & Repeater HT Pak Darma di pinggir Rawa Kabut."
		if GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0:
			if not ch2_final_log_found:
				return "Masuk ke Gua Labirin Petilasan (WAJIB SNEAK / mengendap-endap!) dan ambil Buku Log Terakhir."
			return "Keluar pelan dari gua dan pulang ke Pos Sektor IV lewat Gerbang Selatan!"
		return "Petunjuk area ini sudah ditemukan (%d/3). Kembali ke Gerbang Selatan untuk mencari jalur bioma lain." % get_ch2_clue_count()


func get_quest_checklist() -> Array[Dictionary]:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		return [
			{"text": "Bicara dengan Sari (penyintas Dukuh Sela)", "done": ch3_talked_sari},
			{"text": "Bicara dengan Jaka (pembalak yang terluka)", "done": ch3_talked_jaka},
			{"text": "Hadapi Pak Darma di Gerbang Segel Utara", "done": ch3_confronted_darma},
			{"text": "Tentukan Keputusan Akhir bersama Pak Hendra", "done": false},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return [
				{"text": "Kembali ke Pos Sektor IV dengan Buku Log Terakhir", "done": true},
				{"text": "Tentukan Keputusan Akhir di Radio HT (Lapor Pak Hendra / Ke Desa Sela)", "done": false},
			]
		return [
			{"text": "[H1] Tiba di Pos Sektor IV & Taruh Ransel di Kamar", "done": ch1_day1_unpacked},
			{"text": "[H1] Periksa Buku Log Pak Darma di Ruang Arsip", "done": ch1_logbook_read},
			{"text": "[H1] Bersihkan Kayu Tumbang Sekitar Pos (%d/3)" % get_yard_log_count(), "done": get_yard_log_count() >= 3},
			{"text": "[H1] Seduh Kopi Hangat di Kompor Dapur", "done": ch1_day1_coffee_done},
			{"text": "[H1] Ambil Bensin & Nyalakan Genset Pos", "done": ch1_genset_running},
			{"text": "[H1] Kunci Pintu Depan & Lapor Harian Hari 1", "done": ch1_day1_radio_done},
			{"text": "[H1] Tidur di Kamar Tidur Pos", "done": ch1_day1_slept},
			{"text": "[H2] Cek Pintu Terbuka & Sarapan Kopi Dapur", "done": ch1_day2_coffee_done},
			{"text": "[H2] Patroli Patok (%d/3) & Bersihkan Kayu (%d/2)" % [get_patok_count(), get_patrol_log_count()], "done": is_day2_fieldwork_done()},
			{"text": "[H2] Cek Antena Radio & Ambil Paket Suplai", "done": ch1_supply_collected},
			{"text": "[H2] Lapor Harian Hari 2 (Radio HT) & Tidur", "done": ch1_day2_slept},
			{"text": "[H3] Cek Genset Mati & Cek Jalan Aspal Keluar", "done": ch1_road_checked},
			{"text": "[H3] Kumpulkan Bekal Darurat di Dapur", "done": ch1_day3_supplies_packed},
			{"text": "[H3] Temukan Sobekan Buku Log di Nakas Kamar", "done": ch1_torn_pages_found},
			{"text": "[H3] Panggilan Darurat Radio HT & Masuk Hutan Larangan", "done": false},
		]
	return [
		{"text": "Petunjuk 1: Catatan Kamp Pembalak (Hutan Gundul)", "done": ch2_clue_pembalak},
		{"text": "Petunjuk 2: Lencana & Peringatan Pak Darma (Jurang Akar)", "done": ch2_clue_jurang},
		{"text": "Petunjuk 3: Tas Lapangan & Repeater HT (Rawa Kabut)", "done": ch2_clue_rawa},
		{"text": "Petunjuk Terakhir: Buku Log di Gua Labirin (Bioma Terakhir)", "done": ch2_final_log_found},
		{"text": "Pulang ke Pos Sektor IV (Camp Polhut)", "done": ch2_escaped},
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



func is_action_available(action_id: String) -> bool:
	if action_id.is_empty():
		return true
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		match action_id:
			"ch3_talk_sari":
				return not ch3_talked_sari
			"ch3_talk_jaka":
				return ch3_talked_sari and not ch3_talked_jaka
			"ch3_confront_darma":
				return ch3_talked_sari and ch3_talked_jaka and not ch3_confronted_darma
			"ch3_confront_hendra":
				return ch3_confronted_darma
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
				return ch2_final_log_found
			_:
				return false

	# Chapter 1 (Pos Sektor IV) — cegah semua aksi yang belum waktunya atau sudah selesai agar tidak pernah overlap!
	if GameManager.ch2_returned_to_post:
		return action_id == "use_radio"

	var day: int = GameManager.current_day
	match action_id:
		"day1_unpack":
			return day == 1 and ch1_arrived_post and not ch1_day1_unpacked
		"read_logbook":
			return day == 1 and ch1_day1_unpacked and not ch1_logbook_read
		"clear_yard_log_0":
			return day == 1 and ch1_logbook_read and not ch1_yard_logs_cleared[0]
		"clear_yard_log_1":
			return day == 1 and ch1_logbook_read and not ch1_yard_logs_cleared[1]
		"clear_yard_log_2":
			return day == 1 and ch1_logbook_read and not ch1_yard_logs_cleared[2]
		"brew_coffee":
			if day == 1:
				return get_yard_log_count() >= 3 and not ch1_day1_coffee_done
			if day == 2:
				return ch1_day2_door_inspected and not ch1_day2_coffee_done
			return false
		"pickup_fuel":
			return day == 1 and ch1_day1_coffee_done and not ch1_fuel_collected
		"start_genset":
			if day == 1:
				return ch1_fuel_collected and not ch1_genset_running
			if day >= 3:
				return not ch1_day3_genset_checked
			return false
		"front_door_check":
			if day == 1:
				return ch1_genset_running and not ch1_day1_door_locked
			if day == 2:
				return not ch1_day2_door_inspected
			return false
		"use_radio":
			if day == 1:
				return ch1_day1_door_locked and not ch1_day1_radio_done
			if day == 2:
				return ch1_supply_collected and not ch1_day2_radio_done
			if day >= 3:
				return ch1_torn_pages_found and not ch1_day3_radio_done
			return false
		"sleep_bed":
			if day == 1:
				return ch1_day1_radio_done and not ch1_day1_slept
			if day == 2:
				return ch1_day2_radio_done and not ch1_day2_slept
			return false
		"patok_0":
			return day == 2 and ch1_day2_coffee_done and not ch1_patok_checked[0]
		"patok_1":
			return day == 2 and ch1_day2_coffee_done and not ch1_patok_checked[1]
		"patok_2":
			return day == 2 and ch1_day2_coffee_done and not ch1_patok_checked[2]
		"clear_patrol_log_0":
			return day == 2 and ch1_day2_coffee_done and not ch1_patrol_logs_cleared[0]
		"clear_patrol_log_1":
			return day == 2 and ch1_day2_coffee_done and not ch1_patrol_logs_cleared[1]
		"check_antenna":
			return day == 2 and get_patok_count() >= 3 and get_patrol_log_count() >= 2 and not ch1_day2_antenna_checked
		"pickup_road_supply":
			return day == 2 and ch1_day2_antenna_checked and not ch1_supply_collected
		"check_road_blocked":
			return day >= 3 and ch1_day3_genset_checked and not ch1_road_checked
		"pack_emergency_supplies":
			return day >= 3 and ch1_road_checked and not ch1_day3_supplies_packed
		"read_torn_pages":
			return day >= 3 and ch1_day3_supplies_packed and not ch1_torn_pages_found
		"enter_chapter_2":
			return day >= 3 and ch1_day3_radio_done
		_:
			return true


func handle_story_action(action_id: String) -> bool:
	match action_id:
		# === HARI 1 ===
		"arrive_post":
			if ch1_arrived_post:
				return false
			ch1_arrived_post = true
			_add_log("Bima (Hari 1)", "Pos Sektor IV tampak sepi dan dingin. Taruh ransel dulu di kamar tidur lalu cek buku log.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_intro.ogg")
			GameManager.cutscene_requested.emit("arrive_post")

		"day1_unpack":
			if ch1_day1_unpacked:
				return false
			ch1_arrived_post = true
			ch1_day1_unpacked = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -10.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_unpack.wav")
			_add_log("Hari 1 — Kamar Pos", "Ransel diletakkan di kamar tidur. Selanjutnya cek Buku Log Pak Darma di ruang arsip.")
			GameManager.cutscene_requested.emit("day1_unpack")

		"read_logbook":
			if not ch1_day1_unpacked:
				GameManager.push_notification("Taruh Ransel Dulu", "Masuk ke kamar tidur di sebelah kanan dan taruh ranselmu dulu.", 4.0)
				return false
			if ch1_logbook_read:
				GameManager.push_notification("Buku Log Pak Darma", "Tiga halaman terakhir sobek paksa. Lanjutkan tugas aktifmu.", 4.0)
				return false
			ch1_logbook_read = true
			_add_log("Arsip Pak Darma", "Catatan harian mendadak terhenti — 3 halaman terakhir sobek paksa. Bersihkan jalur sekitar pos dulu.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_clue_logbook.ogg")
			GameManager.cutscene_requested.emit("read_logbook")

		"clear_yard_log_0", "clear_yard_log_1", "clear_yard_log_2":
			if not ch1_logbook_read:
				GameManager.push_notification("Belum Waktunya", "Taruh ransel di kamar dan baca Buku Log Pak Darma di ruang arsip dulu.", 4.0)
				return false
			var yidx: int = int(action_id.split("_")[3])
			if ch1_yard_logs_cleared[yidx]:
				return false
			ch1_yard_logs_cleared[yidx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_wood_chop.wav", -2.5, 0.08)
			if get_yard_log_count() >= 3:
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 15.40)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_clear_logs.wav")
				_add_log("Hari 1 — Bersih-Bersih", "Ketiga kayu tumbang di sekitar rumah pos sudah dibersihkan dengan kapak. Waktunya bikin kopi di dapur.")
				GameManager.cutscene_requested.emit("day1_clear_logs")
			else:
				GameManager.push_notification("Kayu Tumbang Dibersihkan (%d/3)" % get_yard_log_count(), "Bagus! Bersihkan sisa dahan tumbang di sekitar halaman pos.", 3.5)

		"brew_coffee":
			# Hari 1 Sore: bikin kopi hangat setelah bersih-bersih kayu
			if get_yard_log_count() >= 3 and not ch1_day1_coffee_done:
				ch1_day1_coffee_done = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 16.45)
				GameManager.heal_and_feed(15.0, 45.0, 50.0)
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_kettle_boil.wav", -3.0, 0.02)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_coffee.wav")
				_add_log("Hari 1 — Dapur", "Menyeduh kopi hangat di kompor pos. Matahari mulai turun — saatnya ambil bensin & nyalakan genset.")
				GameManager.cutscene_requested.emit("day1_coffee")
			# Hari 2 Pagi: sarapan kopi hangat sebelum patroli
			elif ch1_day2_door_inspected and not ch1_day2_coffee_done:
				ch1_day2_coffee_done = true
				GameManager.heal_and_feed(15.0, 45.0, 60.0)
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_kettle_boil.wav", -3.0, 0.02)
				GameManager.push_notification("Sarapan Kopi Hangat", "Stamina & lapar terisi! Sekarang patroli 3 Patok Batas & bersihkan 2 kayu tumbang di jalur patroli.", 5.0)
			else:
				GameManager.push_notification("Kompor Dapur", "Belum waktunya menyeduh kopi. Ikuti tugas aktifmu terlebih dahulu.", 3.5)
				return false

		"pickup_fuel":
			if ch1_fuel_collected:
				return false
			if not ch1_day1_coffee_done:
				GameManager.push_notification("Belum Waktunya", "Selesaikan bersih-bersih kayu & bikin kopi di dapur terlebih dahulu.", 4.0)
				return false
			ch1_fuel_collected = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg")
			GameManager.push_notification("Jeriken Bensin Diambil", "Bawa ke Genset di belakang pos untuk menyalakan listrik.", 4.5)

		"start_genset":
			# Hari 3 Pagi: Cek Genset yang mati mendadak & tercakar!
			if ch1_day2_slept and not ch1_day3_genset_checked:
				ch1_day3_genset_checked = true
				ch1_genset_running = false
				AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -4.0)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_genset_sabotaged.wav")
				_add_log("Hari 3 — Sabotase Genset", "Genset mati total! Kabel utama putus dan ada bekas cakaran dalam di bodi besinya!")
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
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 18.45)
			AudioManager.play_sfx("res://assets/audio/sfx/generator_loop.ogg", -10.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_power_genset.ogg")
			_add_log("Hari 1 — Genset Aktif", "Genset menyala! Lampu pos hidup — kunci pintu depan pos sebelum malam makin gelap.")
			GameManager.cutscene_requested.emit("start_genset")

		"front_door_check":
			# Hari 1 Malam: Kunci pintu depan
			if ch1_genset_running and not ch1_day1_door_locked:
				ch1_day1_door_locked = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 19.45)
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_door_lock.wav", -2.0, 0.02)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_lock_door.wav")
				_add_log("Hari 1 — Kunci Pintu", "Pintu depan dikunci rapat sebelum malam. Sekarang lapor harian ke Pak Hendra lewat Radio HT.")
				GameManager.cutscene_requested.emit("day1_lock_door")
			# Hari 2 Pagi: Cek pintu terbuka sendiri & jejak lumpur di teras!
			elif ch1_day1_slept and not ch1_day2_door_inspected:
				ch1_day2_door_inspected = true
				AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg", -5.0)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_door_open.wav")
				_add_log("Hari 2 — Kejanggalan", "Pintu depan terbuka sendiri padahal semalam dikunci! Ditemukan jejak lumpur basah di teras.")
				GameManager.cutscene_requested.emit("day2_door_open")
			else:
				GameManager.push_notification("Pintu Depan Pos", "Pintu pos dalam kondisi normal saat ini.", 3.0)
				return false

		"use_radio":
			# Pulang dari Hutan Larangan -> Keputusan Akhir!
			if GameManager.ch2_returned_to_post:
				GameManager.final_decision_requested.emit()
				return true
			# Hari 3 Malam: Panggilan darurat terakhir -> hanya statis + Gerbang Utara terbuka!
			if ch1_torn_pages_found and not ch1_day3_radio_done:
				ch1_day3_radio_done = true
				GameManager.hour_of_day = 20.45
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -5.0, 0.03)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_radio_last.wav")
				_add_log("Hari 3 — Gerbang Terbuka", "Panggilan darurat ke Pak Hendra gagal total. Kentongan bertalu dari utara dan Gerbang Hutan Larangan terbuka sendiri!")
				GameManager.cutscene_requested.emit("day3_radio_last")
				quest_updated.emit()
				GameManager.save_game()
				return true
			if not ch1_genset_running:
				GameManager.push_notification("Radio Mati", "Nyalakan Genset di belakang pos dulu agar pemancar aktif.", 4.0)
				return false
			# Hari 1 Malam: Lapor Harian Hari 1 ke Pak Hendra
			if ch1_day1_door_locked and not ch1_day1_radio_done:
				ch1_day1_radio_done = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 20.30)
				AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -9.0, 0.05)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_radio.wav")
				_add_log("Laporan Hari 1 (Radio HT)", "Lapor harian ke Pak Hendra terputus-putus. Suara kentongan jauh terdengar dari utara — tidur di kamar.")
				GameManager.cutscene_requested.emit("day1_radio")
			# Hari 2 Malam: Lapor Harian Hari 2 -> dibajak suara Pak Darma!
			elif ch1_day1_slept and ch1_supply_collected and not ch1_day2_radio_done:
				ch1_day2_radio_done = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 21.15)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_radio_night.wav")
				_add_log("Laporan Hari 2 (Radio HT)", "Kantor pusat tidak bisa dihubungi! Justru suara terputus-putus Pak Darma masuk dari dalam hutan.")
				GameManager.cutscene_requested.emit("day2_radio_night")
			else:
				GameManager.push_notification("Radio HT", "Selesaikan tugas aktif saat ini terlebih dahulu sebelum melapor ke Pak Hendra.", 4.0)
				return false

		"sleep_bed":
			if ch1_day1_radio_done and not ch1_day1_slept:
				ch1_day1_slept = true
				GameManager.current_day = 2
				GameManager.hour_of_day = 7.30
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 2 — Pagi", "Bangun di Pos Sektor IV. Hawa dingin masuk dari teras — periksa pintu depan!")
				GameManager.cutscene_requested.emit("sleep_to_day2")
			elif ch1_day2_radio_done and not ch1_day2_slept:
				ch1_day2_slept = true
				ch1_genset_running = false # Hari 3 pagi genset padam karena disabotase!
				GameManager.current_day = 3
				GameManager.hour_of_day = 8.15
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 3 — Pagi", "Terbangun dalam pos yang gelap — genset padam mendadak! Cek genset di belakang pos.")
				GameManager.cutscene_requested.emit("sleep_to_day3")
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
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -8.0)
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.10)
			if is_day2_fieldwork_done():
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 15.10)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_patok.wav")
				_add_log("Patroli Hari 2", "Semua patok & kayu tumbang patroli beres, namun ditemukan cakaran dalam & sobekan seragam Polhut!")
				GameManager.cutscene_requested.emit("day2_patok")
			else:
				GameManager.push_notification(
					"Patok Batas #%d Diperiksa (%d/3)" % [idx + 1, get_patok_count()],
					"Ditemukan bekas cakaran dalam & lumut hitam. (Kayu jalur patroli: %d/2)" % get_patrol_log_count(),
					4.5
				)

		"clear_patrol_log_0", "clear_patrol_log_1":
			if not ch1_day2_coffee_done:
				GameManager.push_notification("Belum Waktunya Patroli", "Periksa pintu depan & sarapan kopi di dapur terlebih dahulu.", 4.0)
				return false
			var pidx: int = int(action_id.split("_")[3])
			if ch1_patrol_logs_cleared[pidx]:
				return false
			ch1_patrol_logs_cleared[pidx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_wood_chop.wav", -2.5, 0.08)
			if is_day2_fieldwork_done():
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 15.10)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_patok.wav")
				_add_log("Patroli Hari 2", "Jalur patroli sudah bersih dan semua patok diperiksa. Sekarang cek tiang antena radio di samping pos!")
				GameManager.cutscene_requested.emit("day2_patok")
			else:
				GameManager.push_notification("Kayu Jalur Patroli Dibersihkan (%d/2)" % get_patrol_log_count(), "Jalur patroli terbuka! (Patok batas: %d/3)" % get_patok_count(), 3.5)

		"check_antenna":
			if not is_day2_fieldwork_done():
				GameManager.push_notification("Antena Radio", "Selesaikan patroli 3 Patok Batas & bersihkan 2 kayu tumbang jalur patroli dulu.", 4.0)
				return false
			if ch1_day2_antenna_checked:
				return false
			ch1_day2_antenna_checked = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 16.40)
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -5.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_antenna.wav")
			_add_log("Hari 2 — Siluet Utara", "Saat cek antena radio, Bima melihat siluet berseragam berdiri diam dekat Gerbang Utara lalu lenyap!")
			GameManager.cutscene_requested.emit("day2_antenna")

		"pickup_road_supply":
			if ch1_supply_collected:
				return false
			if not ch1_day2_antenna_checked:
				GameManager.push_notification("Paket Belum Tiba", "Cek tiang Antena Radio di samping pos terlebih dahulu.", 4.5)
				return false
			ch1_supply_collected = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 19.30)
			add_consumable("herb", 2)
			add_consumable("bamboo_water", 2)
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_supply.wav")
			_add_log("Nota Kurir (Hari 2)", "Kurir kabur ketakutan melihat petugas tua berseragam Polhut berdiri diam di depan Gerbang Utara.")
			GameManager.cutscene_requested.emit("day2_supply")

		# === HARI 3: Jalan Buntu, Bekal Darurat, Sobekan Log, Panggilan Terakhir ===
		"check_road_blocked":
			if not ch1_day3_genset_checked:
				GameManager.push_notification("Jalan Aspal", "Cek dulu kenapa genset pos mati mendadak pagi ini.", 4.0)
				return false
			if ch1_road_checked:
				GameManager.push_notification("Jalan Tertutup", "Pohon raksasa tumbang & kabut tebal menutup jalan keluar. Kumpulkan bekal darurat di dapur!", 4.5)
				return false
			ch1_road_checked = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 14.30)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_road_blocked.wav")
			_add_log("Hari 3 — Terjebak", "Jalan aspal keluar tertutup pohon raksasa tumbang dan kabut pekat. Sinyal HP nol bar!")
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
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg", -6.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_supplies_packed.wav")
			_add_log("Hari 3 — Bekal Darurat", "Air bambu, herbal, dan baterai senter cadangan dikemas. Sekarang geledah laci nakas kamar!")
			GameManager.cutscene_requested.emit("day3_supplies_packed")

		"read_torn_pages":
			if not ch1_day3_supplies_packed:
				GameManager.push_notification("Nakas Kamar", "Kumpulkan dulu bekal darurat di dapur sebelum menggeledah kamar.", 4.0)
				return false
			if ch1_torn_pages_found:
				return false
			ch1_torn_pages_found = true
			GameManager.hour_of_day = 20.10
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -6.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_torn_pages.wav")
			_add_log("Sobekan Log Pak Darma", "Pak Darma tidak pernah cuti! Ia masuk Hutan Larangan membawa Pemancar Darurat untuk melacak pembalak hilang.")
			GameManager.cutscene_requested.emit("day3_torn_pages")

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
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg")
			_add_log("Hutan Larangan", "Memasuki Hutan Larangan untuk mencari petunjuk & Pemancar Darurat Pak Darma.")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
			quest_updated.emit()
			return true

		# === CHAPTER 2 — MURNI PETUNJUK (TANPA TEBANG KAYU) ===
		"ch2_clue_pembalak":
			if ch2_clue_pembalak:
				return false
			ch2_clue_pembalak = true
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_self_talk_1.ogg")
			_add_log("Catatan Kamp Pembalak", "Para pembalak menebang pohon batas keramat, lalu diteror tiap kali langit tiba-tiba gelap pekat & kabut turun.")
			GameManager.cutscene_requested.emit("clue_pembalak")

		"ch2_clue_jurang":
			if ch2_clue_jurang:
				return false
			ch2_clue_jurang = true
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_tape.ogg")
			_add_log("Lencana & Peringatan Pak Darma", "Peringatan Pak Darma: Matikan senter & diam saat langit mendadak gelap; mengendap-endaplah di dalam gua!")
			GameManager.cutscene_requested.emit("clue_jurang")

		"ch2_clue_rawa":
			if ch2_clue_rawa:
				return false
			ch2_clue_rawa = true
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -5.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_radio_distress.ogg")
			_add_log("Tas Lapangan & Repeater Pak Darma", "Rekaman terakhir menyebut Pak Darma berlari ke Gua Labirin Petilasan membawa Buku Log Terakhir.")
			GameManager.cutscene_requested.emit("clue_rawa")

		"ch2_final_log":
			if ch2_final_log_found:
				return false
			ch2_final_log_found = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -6.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_clue_final.wav")
			_add_log("Buku Log Terakhir", "Semua jejak mengarah ke Desa Kosong Dukuh Sela! Pulang ke Pos Sektor IV sekarang untuk memutuskan langkah akhir.")
			GameManager.horror_pulse.emit(0.7)
			GameManager.cutscene_requested.emit("clue_final_log")

		"ch2_exit_gate":
			if ch2_final_log_found:
				ch2_escaped = true
				_add_log("Pulang ke Pos Sektor IV", "Bima berhasil keluar dari Hutan Larangan membawa semua petunjuk menuju Camp Polhut.")
				quest_updated.emit()
				GameManager.return_to_post_after_ch2()
				return true
			if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
				GameManager.push_notification("Gerbang Tertutup Kabut", "Jalan pulang tertutup kabut tebal. Susuri jalur ke depan untuk mencari petunjuk Pak Darma!", 4.5)
				return false
			if GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0:
				GameManager.push_notification("Gua Labirin di Depan!", "Ambil Buku Log Terakhir di dalam Gua Labirin Petilasan sebelum pulang ke Pos!", 5.0)
				return false
			GameManager.return_to_forest_crossroads()
			quest_updated.emit()
			return true

		# === CHAPTER 3: Desa Kosong Dukuh Sela ===
		"ch3_talk_sari":
			if ch3_talked_sari:
				return false
			ch3_talked_sari = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -9.0)
			_add_log("Sari (Dukuh Sela)", "Wono Peteng meminta penjaga pengganti setiap 15 tahun. Pak Darma sengaja memancingmu ke sini!")
			GameManager.push_notification("Sari — Rahasia 15 Tahun", "\"Pak Darma tidak hilang... dia mencari pengganti agar bisa keluar dari hutan ini!\" Temui Jaka di timur.", 7.0)

		"ch3_talk_jaka":
			if ch3_talked_jaka:
				return false
			ch3_talked_jaka = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -8.0, 0.04)
			_add_log("Jaka (Pembalak)", "Tim penyegel Pak Hendra sedang menuju Dukuh Sela! Mereka mau mengunci semua saksi di dalam desa.")
			GameManager.push_notification("Jaka — Bahaya dari Selatan", "\"Pak Hendra bukan mau menyelamatkan kita! Dia menyuruh timnya menyegel desa ini!\" Hadapi Pak Darma di utara.", 7.0)

		"ch3_confront_darma":
			if ch3_confronted_darma:
				return false
			ch3_confronted_darma = true
			ch3_hendra_arrived = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -4.0, 0.02)
			GameManager.horror_pulse.emit(0.65)
			_add_log("Pak Darma", "Maafkan aku, Bima... aku cuma ingin pulang. Tapi sekarang Pak Hendra sudah datang menutup gerbang.")
			GameManager.push_notification("Pak Hendra Tiba!", "Suara tegas terdengar dari Gerbang Selatan! Temui Pak Hendra untuk keputusan terakhir.", 7.0)

		"ch3_confront_hendra":
			GameManager.final_decision_requested.emit()
			return true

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
		"ch1_day1_unpacked": ch1_day1_unpacked,
		"ch1_logbook_read": ch1_logbook_read,
		"ch1_yard_logs_cleared": ch1_yard_logs_cleared,
		"ch1_day1_coffee_done": ch1_day1_coffee_done,
		"ch1_fuel_collected": ch1_fuel_collected,
		"ch1_genset_running": ch1_genset_running,
		"ch1_day1_door_locked": ch1_day1_door_locked,
		"ch1_day1_radio_done": ch1_day1_radio_done,
		"ch1_day1_slept": ch1_day1_slept,
		"ch1_day2_door_inspected": ch1_day2_door_inspected,
		"ch1_day2_coffee_done": ch1_day2_coffee_done,
		"ch1_patok_checked": ch1_patok_checked,
		"ch1_patrol_logs_cleared": ch1_patrol_logs_cleared,
		"ch1_day2_antenna_checked": ch1_day2_antenna_checked,
		"ch1_supply_collected": ch1_supply_collected,
		"ch1_day2_radio_done": ch1_day2_radio_done,
		"ch1_day2_slept": ch1_day2_slept,
		"ch1_day3_genset_checked": ch1_day3_genset_checked,
		"ch1_road_checked": ch1_road_checked,
		"ch1_day3_supplies_packed": ch1_day3_supplies_packed,
		"ch1_torn_pages_found": ch1_torn_pages_found,
		"ch1_day3_radio_done": ch1_day3_radio_done,
		"ch2_clue_pembalak": ch2_clue_pembalak,
		"ch2_clue_jurang": ch2_clue_jurang,
		"ch2_clue_rawa": ch2_clue_rawa,
		"ch2_final_log_found": ch2_final_log_found,
		"ch2_escaped": ch2_escaped,
		"ch3_talked_sari": ch3_talked_sari,
		"ch3_talked_jaka": ch3_talked_jaka,
		"ch3_confronted_darma": ch3_confronted_darma,
		"ch3_hendra_arrived": ch3_hendra_arrived,
		"consumables": consumables,
		"selected_consumable": selected_consumable,
		"journal_entries": journal_entries,
	}


func deserialize(data: Dictionary) -> void:
	ch1_arrived_post = bool(data.get("ch1_arrived_post", false))
	ch1_day1_unpacked = bool(data.get("ch1_day1_unpacked", false))
	ch1_logbook_read = bool(data.get("ch1_logbook_read", false))
	var ylogs: Variant = data.get("ch1_yard_logs_cleared", [false, false, false])
	if ylogs is Array and ylogs.size() == 3:
		ch1_yard_logs_cleared = [bool(ylogs[0]), bool(ylogs[1]), bool(ylogs[2])]
	ch1_day1_coffee_done = bool(data.get("ch1_day1_coffee_done", false))
	ch1_fuel_collected = bool(data.get("ch1_fuel_collected", false))
	ch1_genset_running = bool(data.get("ch1_genset_running", false))
	ch1_day1_door_locked = bool(data.get("ch1_day1_door_locked", false))
	ch1_day1_radio_done = bool(data.get("ch1_day1_radio_done", false))
	ch1_day1_slept = bool(data.get("ch1_day1_slept", false))
	ch1_day2_door_inspected = bool(data.get("ch1_day2_door_inspected", false))
	ch1_day2_coffee_done = bool(data.get("ch1_day2_coffee_done", false))
	var patoks: Variant = data.get("ch1_patok_checked", [false, false, false])
	if patoks is Array and patoks.size() == 3:
		ch1_patok_checked = [bool(patoks[0]), bool(patoks[1]), bool(patoks[2])]
	var plogs: Variant = data.get("ch1_patrol_logs_cleared", [false, false])
	if plogs is Array and plogs.size() == 2:
		ch1_patrol_logs_cleared = [bool(plogs[0]), bool(plogs[1])]
	ch1_day2_antenna_checked = bool(data.get("ch1_day2_antenna_checked", false))
	ch1_supply_collected = bool(data.get("ch1_supply_collected", false))
	ch1_day2_radio_done = bool(data.get("ch1_day2_radio_done", false))
	ch1_day2_slept = bool(data.get("ch1_day2_slept", false))
	ch1_day3_genset_checked = bool(data.get("ch1_day3_genset_checked", false))
	ch1_road_checked = bool(data.get("ch1_road_checked", false))
	ch1_day3_supplies_packed = bool(data.get("ch1_day3_supplies_packed", false))
	ch1_torn_pages_found = bool(data.get("ch1_torn_pages_found", false))
	ch1_day3_radio_done = bool(data.get("ch1_day3_radio_done", false))
	ch2_clue_pembalak = bool(data.get("ch2_clue_pembalak", false))
	ch2_clue_jurang = bool(data.get("ch2_clue_jurang", false))
	ch2_clue_rawa = bool(data.get("ch2_clue_rawa", false))
	ch2_final_log_found = bool(data.get("ch2_final_log_found", false))
	ch2_escaped = bool(data.get("ch2_escaped", false))
	ch3_talked_sari = bool(data.get("ch3_talked_sari", false))
	ch3_talked_jaka = bool(data.get("ch3_talked_jaka", false))
	ch3_confronted_darma = bool(data.get("ch3_confronted_darma", false))
	ch3_hendra_arrived = bool(data.get("ch3_hendra_arrived", false))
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
