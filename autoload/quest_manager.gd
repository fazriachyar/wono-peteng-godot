extends Node

signal quest_updated()
signal inventory_updated()
signal dialogue_logged(speaker: String, text: String)

# Chapter 1 flags — Alur Cerita 3 Hari di Pos Sektor IV
# Hari 1: Serah Terima yang Janggal
var ch1_arrived_post: bool = false
var ch1_logbook_read: bool = false
var ch1_fuel_collected: bool = false
var ch1_genset_running: bool = false
var ch1_day1_radio_done: bool = false
var ch1_day1_slept: bool = false

# Hari 2: Gangguan & Jejak di Sekitar Pos
var ch1_patok_checked: Array[bool] = [false, false, false]
var ch1_supply_collected: bool = false
var ch1_day2_radio_done: bool = false
var ch1_day2_slept: bool = false

# Hari 3: Terjebak & Titik Tanpa Kembali
var ch1_road_checked: bool = false
var ch1_torn_pages_found: bool = false

# Chapter 2 flags — Investigasi Murni Petunjuk Hutan Larangan (Tanpa Tebang Kayu!)
var ch2_clue_pembalak: bool = false
var ch2_clue_jurang: bool = false
var ch2_clue_rawa: bool = false
var ch2_final_log_found: bool = false
var ch2_escaped: bool = false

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
	ch1_logbook_read = false
	ch1_fuel_collected = false
	ch1_genset_running = false
	ch1_day1_radio_done = false
	ch1_day1_slept = false
	ch1_patok_checked = [false, false, false]
	ch1_supply_collected = false
	ch1_day2_radio_done = false
	ch1_day2_slept = false
	ch1_road_checked = false
	ch1_torn_pages_found = false

	ch2_clue_pembalak = false
	ch2_clue_jurang = false
	ch2_clue_rawa = false
	ch2_final_log_found = false
	ch2_escaped = false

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


func get_patok_count() -> int:
	var c: int = 0
	for checked: bool in ch1_patok_checked:
		if checked:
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
	return ch1_torn_pages_found


func get_chapter_title() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return "Penutup — Pos Sektor IV"
		return "Hari %d — Pos Sektor IV" % GameManager.current_day
	return "Hutan Larangan — %s" % GameManager.get_forest_zone_name()


func get_active_objective() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return "Gunakan Radio HT di meja jaga untuk menentukan keputusan akhir: Lapor ke Pak Hendra atau Lanjut ke Desa Sela."
		# Hari 1
		if not ch1_arrived_post:
			return "[Hari 1] Susuri jalan setapak menuju Pos Pengawasan Sektor IV."
		if not ch1_logbook_read:
			return "[Hari 1] Masuk ke Ruang Arsip dan periksa Buku Log Pak Darma."
		if not ch1_fuel_collected:
			return "[Hari 1] Ambil Jeriken Bensin di gudang samping pos."
		if not ch1_genset_running:
			return "[Hari 1] Nyalakan Genset di belakang pos agar listrik & radio menyala."
		if not ch1_day1_radio_done:
			return "[Hari 1] Lapor ke Pak Hendra lewat Radio HT di meja jaga."
		if not ch1_day1_slept:
			return "[Hari 1] Hari sudah gelap. Istirahat & tidur di ranjang kamar tidur pos."
		# Hari 2
		if get_patok_count() < 3:
			return "[Hari 2] Patroli dan periksa 3 Patok Batas Hutan di sekitar pos (%d/3)." % get_patok_count()
		if not ch1_supply_collected:
			return "[Hari 2] Ambil Kardus Paket Suplai di pinggir jalan aspal & baca nota kurir."
		if not ch1_day2_radio_done:
			return "[Hari 2] Radio HT di meja jaga menyala sendiri! Segera periksa."
		if not ch1_day2_slept:
			return "[Hari 2] Kembali ke kamar tidur untuk beristirahat sebelum esok hari."
		# Hari 3
		if not ch1_road_checked:
			return "[Hari 3] Pergi ke jalan aspal selatan untuk mengecek akses keluar & sinyal HP."
		if not ch1_torn_pages_found:
			return "[Hari 3] Jalan keluar buntu! Periksa laci Nakas di kamar tidur mencari catatan tersembunyi Pak Darma."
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
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return [
				{"text": "Kembali ke Pos Sektor IV dengan Buku Log Terakhir", "done": true},
				{"text": "Tentukan Keputusan Akhir di Radio HT (Lapor Pak Hendra / Ke Desa Sela)", "done": false},
			]
		return [
			{"text": "[H1] Tiba di Pos Sektor IV", "done": ch1_arrived_post},
			{"text": "[H1] Periksa Buku Log Pak Darma di Ruang Arsip", "done": ch1_logbook_read},
			{"text": "[H1] Ambil Jeriken Bensin & Nyalakan Genset", "done": ch1_genset_running},
			{"text": "[H1] Lapor ke Pak Hendra via Radio HT", "done": ch1_day1_radio_done},
			{"text": "[H1] Tidur di Kamar Tidur Pos", "done": ch1_day1_slept},
			{"text": "[H2] Patroli 3 Patok Batas Hutan (%d/3)" % get_patok_count(), "done": get_patok_count() >= 3},
			{"text": "[H2] Ambil Paket Suplai & Baca Nota Kurir", "done": ch1_supply_collected},
			{"text": "[H2] Cek Transmisi Misterius Radio HT & Tidur", "done": ch1_day2_slept},
			{"text": "[H3] Cek Jalan Aspal Keluar & Sinyal HP", "done": ch1_road_checked},
			{"text": "[H3] Temukan Halaman Sobekan Log di Nakas Kamar", "done": ch1_torn_pages_found},
			{"text": "[H3] Masuk Gerbang Hutan Larangan", "done": false},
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


func handle_story_action(action_id: String) -> bool:
	match action_id:
		# === HARI 1 ===
		"arrive_post":
			if ch1_arrived_post:
				return false
			ch1_arrived_post = true
			_add_log("Bima (Hari 1)", "Pos Sektor IV tampak sepi dan dingin. Lebih baik cek buku log Pak Darma di ruang arsip.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_intro.ogg")
			GameManager.cutscene_requested.emit("arrive_post")

		"read_logbook":
			if not ch1_arrived_post:
				ch1_arrived_post = true
			if ch1_logbook_read:
				GameManager.push_notification("Buku Log Pak Darma", "Tiga halaman terakhir sobek paksa. Lanjutkan tugas aktifmu.", 4.0)
				return false
			ch1_logbook_read = true
			_add_log("Arsip Pak Darma", "Catatan harian mendadak terhenti — 3 halaman terakhir buku log sobek paksa.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_clue_logbook.ogg")
			GameManager.cutscene_requested.emit("read_logbook")

		"pickup_fuel":
			if ch1_fuel_collected:
				return false
			if not ch1_logbook_read:
				GameManager.push_notification("Belum Waktunya", "Periksa Buku Log Pak Darma di ruang arsip terlebih dahulu.", 4.0)
				return false
			ch1_fuel_collected = true
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg")
			GameManager.push_notification("Jeriken Bensin Diambil", "Bawa ke Genset di belakang pos untuk menyalakan listrik.", 4.5)

		"start_genset":
			if ch1_genset_running:
				return false
			if not ch1_fuel_collected:
				GameManager.push_notification("Genset Kosong", "Ambil Jeriken Bahan Bakar di gudang samping pos terlebih dahulu.", 4.0)
				return false
			ch1_genset_running = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 18.25)
			AudioManager.play_sfx("res://assets/audio/sfx/generator_loop.ogg", -10.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_power_genset.ogg")
			_add_log("Bima (Hari 1)", "Genset menyala! Lampu pos hidup, sekarang lapor ke Pak Hendra lewat Radio HT.")
			GameManager.cutscene_requested.emit("start_genset")

		"use_radio":
			# Jika Bima baru pulang dari Hutan Larangan -> Tentukan Keputusan Akhir!
			if GameManager.ch2_returned_to_post:
				GameManager.final_decision_requested.emit()
				return true
			if not ch1_genset_running:
				GameManager.push_notification("Radio Mati", "Nyalakan Genset di belakang pos dulu agar pemancar aktif.", 4.0)
				return false
			# Hari 1: Lapor Pak Hendra
			if not ch1_day1_radio_done:
				ch1_day1_radio_done = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 20.30)
				AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -9.0, 0.05)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day1_radio.wav")
				_add_log("Radio HT (Hari 1)", "Lapor ke Pak Hendra terputus-putus. Suara kentongan terdengar dari utara — istirahat di kamar dulu.")
				GameManager.cutscene_requested.emit("day1_radio")
			# Hari 2 Malam: Radio HT menyala sendiri menangkap suara Pak Darma!
			elif ch1_day1_slept and ch1_supply_collected and not ch1_day2_radio_done:
				ch1_day2_radio_done = true
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 21.15)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_radio_night.wav")
				_add_log("Radio HT (Hari 2)", "Radio menyala sendiri menangkap suara Pak Darma dari dalam hutan! Sinyal kantor pusat mati total.")
				GameManager.cutscene_requested.emit("day2_radio_night")
			else:
				GameManager.push_notification("Radio HT", "Hanya suara desis statis... selesaikan tugas aktif saat ini dulu.", 3.5)
				return false

		"sleep_bed":
			# Tidur Hari 1 -> Bangun Pagi Hari 2
			if ch1_day1_radio_done and not ch1_day1_slept:
				ch1_day1_slept = true
				GameManager.current_day = 2
				GameManager.hour_of_day = 7.30
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 2 — Pagi", "Bangun di Pos Sektor IV. Hawa dingin masuk dari teras — saatnya patroli 3 Patok Batas Hutan.")
				GameManager.cutscene_requested.emit("sleep_to_day2")
			# Tidur Hari 2 -> Bangun Pagi Hari 3
			elif ch1_day2_radio_done and not ch1_day2_slept:
				ch1_day2_slept = true
				GameManager.current_day = 3
				GameManager.hour_of_day = 8.15
				GameManager.heal_and_feed(35.0, 20.0, 100.0, 35.0)
				GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				_add_log("Hari 3 — Pagi", "Terbangun gelisah. Harus ke jalan aspal selatan mengecek akses keluar dan mencari sinyal HP.")
				GameManager.cutscene_requested.emit("sleep_to_day3")
			else:
				GameManager.push_notification("Belum Waktunya Tidur", "Selesaikan tugas aktifmu hari ini terlebih dahulu sebelum beristirahat.", 4.0)
				return false

		# === HARI 2 ===
		"patok_0", "patok_1", "patok_2":
			if not ch1_day1_slept:
				GameManager.push_notification("Belum Waktunya Patroli", "Selesaikan tugas Hari 1 dan istirahat di kamar tidur dulu.", 4.0)
				return false
			var idx: int = int(action_id.split("_")[1])
			if ch1_patok_checked[idx]:
				return false
			ch1_patok_checked[idx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -8.0)
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.12)
			if get_patok_count() >= 3:
				GameManager.hour_of_day = maxf(GameManager.hour_of_day, 15.30)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_patok.wav")
				_add_log("Patroli Hari 2", "Ketiga patok batas penuh cakaran dalam dan sobekan kain seragam Polhut!")
				GameManager.cutscene_requested.emit("day2_patok")
			else:
				GameManager.push_notification(
					"Patok Batas #%d Diperiksa" % (idx + 1),
					"Ditemukan bekas cakaran dalam & lumut hitam. (%d/3 selesai)" % get_patok_count(),
					4.5
				)

		"pickup_road_supply":
			if ch1_supply_collected:
				return false
			if get_patok_count() < 3:
				GameManager.push_notification("Paket Belum Tiba", "Selesaikan patroli 3 Patok Batas Hutan terlebih dahulu.", 4.5)
				return false
			ch1_supply_collected = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 19.30)
			add_consumable("herb", 2)
			add_consumable("bamboo_water", 2)
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day2_supply.wav")
			_add_log("Nota Kurir (Hari 2)", "Kurir kabur ketakutan melihat petugas tua berseragam Polhut berdiri diam di depan Gerbang Utara.")
			GameManager.cutscene_requested.emit("day2_supply")

		# === HARI 3 ===
		"check_road_blocked":
			if not ch1_day2_slept:
				GameManager.push_notification("Jalan Aspal", "Belum ada alasan meninggalkan pos. Selesaikan tugas harimu dulu.", 4.0)
				return false
			if ch1_road_checked:
				GameManager.push_notification("Jalan Tertutup", "Pohon tumbang & kabut tebal menutup jalan keluar. Cari catatan tersembunyi di kamar!", 4.5)
				return false
			ch1_road_checked = true
			GameManager.hour_of_day = maxf(GameManager.hour_of_day, 16.45)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_day3_road_blocked.wav")
			_add_log("Hari 3 — Terjebak", "Jalan aspal keluar tertutup pohon tumbang dan kabut pekat. Sinyal HP nol bar!")
			GameManager.cutscene_requested.emit("day3_road_blocked")

		"read_torn_pages":
			if not ch1_road_checked:
				GameManager.push_notification("Nakas Kamar", "Laci nakas terlihat rapat. Coba cek akses jalan keluar di jalan aspal dulu.", 4.0)
				return false
			if ch1_torn_pages_found:
				return false
			ch1_torn_pages_found = true
			GameManager.hour_of_day = 20.15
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
			# Jika baru selesai di bioma ke-1 atau ke-2 -> kembali ke persimpangan untuk mencari bioma lain!
			if GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0:
				GameManager.push_notification("Gua Labirin di Depan!", "Ambil Buku Log Terakhir di dalam Gua Labirin Petilasan sebelum pulang ke Pos!", 5.0)
				return false
			GameManager.return_to_forest_crossroads()
			quest_updated.emit()
			return true

		_:
			return false

	quest_updated.emit()
	GameManager.save_game()
	return true


func _add_log(speaker: String, text: String) -> void:
	journal_entries.append("[%s] %s" % [speaker, text])
	if journal_entries.size() > 16:
		journal_entries.pop_front()
	dialogue_logged.emit(speaker, text)


func serialize() -> Dictionary:
	return {
		"ch1_arrived_post": ch1_arrived_post,
		"ch1_logbook_read": ch1_logbook_read,
		"ch1_fuel_collected": ch1_fuel_collected,
		"ch1_genset_running": ch1_genset_running,
		"ch1_day1_radio_done": ch1_day1_radio_done,
		"ch1_day1_slept": ch1_day1_slept,
		"ch1_patok_checked": ch1_patok_checked,
		"ch1_supply_collected": ch1_supply_collected,
		"ch1_day2_radio_done": ch1_day2_radio_done,
		"ch1_day2_slept": ch1_day2_slept,
		"ch1_road_checked": ch1_road_checked,
		"ch1_torn_pages_found": ch1_torn_pages_found,
		"ch2_clue_pembalak": ch2_clue_pembalak,
		"ch2_clue_jurang": ch2_clue_jurang,
		"ch2_clue_rawa": ch2_clue_rawa,
		"ch2_final_log_found": ch2_final_log_found,
		"ch2_escaped": ch2_escaped,
		"consumables": consumables,
		"selected_consumable": selected_consumable,
		"journal_entries": journal_entries,
	}


func deserialize(data: Dictionary) -> void:
	ch1_arrived_post = bool(data.get("ch1_arrived_post", false))
	ch1_logbook_read = bool(data.get("ch1_logbook_read", false))
	ch1_fuel_collected = bool(data.get("ch1_fuel_collected", false))
	ch1_genset_running = bool(data.get("ch1_genset_running", false))
	ch1_day1_radio_done = bool(data.get("ch1_day1_radio_done", false))
	ch1_day1_slept = bool(data.get("ch1_day1_slept", false))
	var patoks: Variant = data.get("ch1_patok_checked", [false, false, false])
	if patoks is Array and patoks.size() == 3:
		ch1_patok_checked = [bool(patoks[0]), bool(patoks[1]), bool(patoks[2])]
	ch1_supply_collected = bool(data.get("ch1_supply_collected", false))
	ch1_day2_radio_done = bool(data.get("ch1_day2_radio_done", false))
	ch1_day2_slept = bool(data.get("ch1_day2_slept", false))
	ch1_road_checked = bool(data.get("ch1_road_checked", false))
	ch1_torn_pages_found = bool(data.get("ch1_torn_pages_found", false))
	ch2_clue_pembalak = bool(data.get("ch2_clue_pembalak", false))
	ch2_clue_jurang = bool(data.get("ch2_clue_jurang", false))
	ch2_clue_rawa = bool(data.get("ch2_clue_rawa", false))
	ch2_final_log_found = bool(data.get("ch2_final_log_found", false))
	ch2_escaped = bool(data.get("ch2_escaped", false))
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
