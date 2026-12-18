extends Node

signal quest_updated()
signal inventory_updated()
signal dialogue_logged(speaker: String, text: String)

# Chapter 1 flags (alur cerita terstruktur & berurutan ketat)
var ch1_arrived_post: bool = false
var ch1_logbook_read: bool = false
var ch1_fuel_collected: bool = false
var ch1_genset_running: bool = false
var ch1_radio_listened: bool = false
var ch1_supply_collected: bool = false # Berisi Parang & Baterai Repeater
var ch1_patok_checked: Array[bool] = [false, false, false]

# Chapter 2 flags (Hutan Larangan & Gua Petilasan)
var ch2_camp_note_read: bool = false
var ch2_tree_chops: int = 0
var ch2_badge_found: bool = false
var ch2_repeater_powered: bool = false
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
	ch1_radio_listened = false
	ch1_supply_collected = false
	ch1_patok_checked = [false, false, false]

	ch2_camp_note_read = false
	ch2_tree_chops = 0
	ch2_badge_found = false
	ch2_repeater_powered = false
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
		"[POS SEKTOR IV] Bima ditugaskan menggantikan Pak Darma yang hilang kontak sejak 3 hari lalu."
	]
	quest_updated.emit()
	inventory_updated.emit()


func get_patok_count() -> int:
	var c: int = 0
	for checked: bool in ch1_patok_checked:
		if checked:
			c += 1
	return c


func is_ch1_gate_unlocked() -> bool:
	return ch1_genset_running and ch1_radio_listened and ch1_supply_collected and get_patok_count() >= 3


func get_chapter_title() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		return "Chapter 1 - Pos Sektor IV"
	return "Chapter 2 - %s" % GameManager.get_forest_zone_name()


func get_active_objective() -> String:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if not ch1_arrived_post:
			return "Jalan menyusuri setapak menuju Pos Pengawasan Sektor IV."
		if not ch1_logbook_read:
			return "Masuk ke Pos Sektor IV dan periksa Buku Log Pak Darma di meja arsip."
		if not ch1_fuel_collected:
			return "Ambil Jeriken Bahan Bakar di gudang samping pos."
		if not ch1_genset_running:
			return "Nyalakan Genset di belakang pos agar listrik & radio aktif."
		if not ch1_radio_listened:
			return "Aktifkan Radio HT di dalam pos untuk menerima transmisi."
		if not ch1_supply_collected:
			return "Ambil Kardus Paket Suplai (Parang & Baterai Repeater) di pinggir jalan aspal."
		if get_patok_count() < 3:
			return "Inspeksi Patok Batas Hutan yang rusak (%d/3)." % get_patok_count()
		return "Menuju Gerbang Utara untuk memasuki Hutan Larangan (Chapter 2)."
	else:
		if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
			if GameManager.ch2_loop_count == 0:
				return "Susuri jalur Hutan Larangan menuju persimpangan di ujung jalan. (Peta GPS: NO SIGNAL)"
			return "Jalur terasa berulang... terus melangkah dan pilih arah di persimpangan tanpa tanda."
		if not ch2_camp_note_read and GameManager.ch2_zone == GameManager.ForestZone.RIMBA_PEMBALAK:
			return "Periksa Camp Pembalak kosong dan baca Catatan Pembalak Liar."
		if ch2_tree_chops < 3:
			return "Tebas Pohon Tumbang penghalang jalur gua dengan Parang (%d/3)." % ch2_tree_chops
		if not ch2_badge_found:
			return "Ikuti sinyal SOS di jalur tebing dan temukan Lencana Pak Darma."
		if not ch2_repeater_powered:
			return "Pasang Baterai pada Repeater HT Darurat di dekat pendekatan gua."
		if not ch2_final_log_found:
			return "Masuk ke Gua Labirin Petilasan (jalan pelan!), hindari Penunggu Gua, dan ambil Buku Log Terakhir."
		return "Kembali ke Gerbang Keluar Hutan Larangan dengan selamat!"


func get_quest_checklist() -> Array[Dictionary]:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		return [
			{"text": "Tiba di Pos Sektor IV", "done": ch1_arrived_post},
			{"text": "Baca Buku Log Pak Darma", "done": ch1_logbook_read},
			{"text": "Ambil Jeriken Bahan Bakar", "done": ch1_fuel_collected},
			{"text": "Nyalakan Genset Pos", "done": ch1_genset_running},
			{"text": "Dengarkan Transmisi Radio HT", "done": ch1_radio_listened},
			{"text": "Ambil Kardus Paket Suplai di Pinggir Jalan Aspal", "done": ch1_supply_collected},
			{"text": "Inspeksi Patok Batas (%d/3)" % get_patok_count(), "done": get_patok_count() >= 3},
			{"text": "Masuk Gerbang Hutan Larangan", "done": false},
		]
	return [
		{"text": "Temukan Catatan Pembalak Liar di Jalur Hutan", "done": ch2_camp_note_read},
		{"text": "Tebas Pohon Tumbang (%d/3)" % ch2_tree_chops, "done": ch2_tree_chops >= 3},
		{"text": "Temukan Lencana Pak Darma", "done": ch2_badge_found},
		{"text": "Nyalakan Repeater HT Dekat Gua", "done": ch2_repeater_powered},
		{"text": "Ambil Buku Log Terakhir di Altar Gua Labirin", "done": ch2_final_log_found},
		{"text": "Keluar dari Hutan Larangan", "done": ch2_escaped},
	]


func get_visible_quest_checklist() -> Array[Dictionary]:
	# Tampilkan hanya riwayat quest yang sudah selesai + 1 quest aktif saat ini agar alur tidak lompat!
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
		"arrive_post":
			if ch1_arrived_post:
				return false
			ch1_arrived_post = true
			_add_log("Bima", "Pos Sektor IV tampak sepi dan dingin. Lebih baik cek buku log Pak Darma di dalam.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_intro.ogg")
		"read_logbook":
			if not ch1_arrived_post:
				ch1_arrived_post = true
			ch1_logbook_read = true
			_add_log("Arsip Pak Darma", "Catatan terakhir menyebut suara kentongan dan kabut pekat datang dari Gerbang Utara setiap senja.")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_clue_logbook.ogg")
			GameManager.push_notification("Buku Log Dibaca", "Genset di belakang pos mati. Cari jeriken bensin di gudang samping.", 5.0)
		"pickup_fuel":
			if ch1_fuel_collected:
				return false
			if not ch1_logbook_read:
				GameManager.push_notification("Belum Waktunya", "Periksa Buku Log Pak Darma di dalam pos terlebih dahulu.", 4.0)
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
			AudioManager.play_sfx("res://assets/audio/sfx/generator_loop.ogg", -10.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_power_genset.ogg")
			_add_log("Bima", "Genset menyala! Lampu pos hidup, sekarang coba cek Radio HT di dalam.")
			GameManager.push_notification("Genset Aktif", "Listrik pos kembali menyala. Periksa Radio HT di meja jaga!", 5.0)
		"use_radio":
			if not ch1_genset_running:
				GameManager.push_notification("Radio Mati", "Nyalakan Genset di belakang pos dulu agar pemancar aktif.", 4.0)
				return false
			ch1_radio_listened = true
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_radio_distress.ogg")
			_add_log("Radio HT (Pak Darma)", "...Bima... jangan masuk Hutan Larangan tanpa parang dan repeater... kabutnya hidup...")
			GameManager.push_notification("Transmisi Darurat!", "Ambil Kardus Paket Suplai di pinggir jalan aspal terlebih dahulu.", 5.5)
		"pickup_road_supply":
			if ch1_supply_collected:
				return false
			if not ch1_radio_listened:
				GameManager.push_notification("Paket Belum Diperintahkan", "Selesaikan tugas aktif di pos (dengarkan Radio HT) terlebih dahulu.", 4.5)
				return false
			ch1_supply_collected = true
			add_consumable("herb", 2)
			add_consumable("bamboo_water", 1)
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg")
			_add_log("Paket Suplai Jalan Aspal", "Mendapatkan Parang Lapangan, Baterai Repeater HT, dan bekal herbal.")
			GameManager.push_notification("Paket Suplai Diambil!", "Dapat Parang + Baterai Repeater. Sekarang cek 3 Patok Batas Hutan.", 5.0)
		"patok_0", "patok_1", "patok_2":
			if not ch1_supply_collected:
				GameManager.push_notification("Belum Siap Patroli", "Ambil Kardus Paket Suplai di pinggir jalan aspal dulu sebelum memeriksa patok.", 4.5)
				return false
			var idx: int = int(action_id.split("_")[1])
			if ch1_patok_checked[idx]:
				return false
			ch1_patok_checked[idx] = true
			AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -8.0)
			GameManager.horror_tension = minf(1.0, GameManager.horror_tension + 0.15)
			if get_patok_count() == 2:
				AudioManager.play_voice("res://assets/audio/voices/voice_ghost_call_1.ogg", -6.0)
			GameManager.push_notification(
				"Patok Batas #%d Diperiksa" % (idx + 1),
				"Tanda cakaran dan lumut hitam ditemukan. (%d/3 selesai)" % get_patok_count(),
				4.5
			)
		"enter_chapter_2":
			if not is_ch1_gate_unlocked():
				GameManager.push_notification(
					"Gerbang Hutan Larangan Terkunci",
					"Selesaikan tugas aktif saat ini terlebih dahulu: " + get_active_objective(),
					5.0
				)
				return false
			AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_world2_forest.ogg")
			_add_log("Chapter 2", "Memasuki Hutan Larangan untuk melacak sinyal SOS Pak Darma.")
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
			quest_updated.emit()
			return true
		"ch2_camp_note":
			ch2_camp_note_read = true
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_self_talk_1.ogg")
			_add_log("Catatan Pembalak", "Kami kabur melihat petugas tua berjalan lurus ke arah gua tanpa suara langkah.")
			GameManager.push_notification("Catatan Pembalak", "Lanjutkan menyusuri jalur berliku menuju pohon tumbang!", 5.0)
		"ch2_chop_tree":
			ch2_camp_note_read = true
			if ch2_tree_chops >= 3:
				return false
			ch2_tree_chops += 1
			AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -3.0)
			if ch2_tree_chops < 3:
				GameManager.push_notification("Menebas Pohon Tumbang", "Tebasan %d/3 - terus tebas untuk membuka jalan!" % ch2_tree_chops, 2.5)
			else:
				GameManager.push_notification("Jalur Gua Terbuka!", "Pohon tumbang berhasil disingkirkan. Ikuti sinyal SOS di jalur tebing.", 4.5)
		"ch2_badge":
			if ch2_tree_chops < 3:
				GameManager.push_notification("Belum Waktunya", "Tebas Pohon Tumbang penghalang jalur terlebih dahulu.", 4.0)
				return false
			if ch2_badge_found:
				return false
			ch2_badge_found = true
			AudioManager.play_voice("res://assets/audio/voices/voice_darma_tape.ogg")
			_add_log("Lencana Pak Darma", "Lencana Polhut ditemukan berlumur lumpur. Sinyal terkuat berasal dari mulut gua.")
			GameManager.push_notification("Lencana Pak Darma Ditemukan", "Nyalakan Repeater HT di dekat mulut gua!", 5.0)
		"ch2_repeater":
			if not ch2_badge_found:
				GameManager.push_notification("Belum Waktunya", "Temukan Lencana Polhut Pak Darma di jalur tebing terlebih dahulu.", 4.0)
				return false
			if ch2_repeater_powered:
				return false
			ch2_repeater_powered = true
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -4.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ghost_call_2.ogg", -5.0)
			_add_log("Repeater HT Aktif", "Sinyal darurat terhubung. Sekarang masuk ke Gua Labirin dan ambil Buku Log Terakhir.")
			GameManager.push_notification("Repeater Menyala!", "Jalan pelan di dalam gua agar Penunggu Gua tidak menerkammu!", 5.5)
		"ch2_final_log":
			if not ch2_repeater_powered:
				GameManager.push_notification("Belum Waktunya", "Nyalakan Repeater HT Darurat di dekat mulut gua terlebih dahulu.", 4.5)
				return false
			if ch2_final_log_found:
				return false
			ch2_final_log_found = true
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger.wav", -6.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_fear_reaction.ogg")
			_add_log("Buku Log Terakhir", "Pak Darma menuju Desa Kosong Dukuh Sela. Kabut batas mulai melebar - segera kembali ke gerbang keluar!")
			GameManager.horror_pulse.emit(0.9)
			GameManager.push_notification("Buku Log Terakhir Diambil!", "Keluar pelan dari gua lalu kembali ke Gerbang Selatan!", 6.0)
		"ch2_exit_gate":
			if not ch2_final_log_found:
				GameManager.push_notification("Belum Selesai", "Ambil Buku Log Terakhir Pak Darma di dalam gua terlebih dahulu!", 4.0)
				return false
			ch2_escaped = true
			_add_log("Selamat!", "Bima berhasil keluar dari Hutan Larangan membawa Buku Log Pak Darma.")
			quest_updated.emit()
			GameManager.trigger_ending()
			return true
		_:
			return false

	quest_updated.emit()
	GameManager.save_game()
	return true


func _add_log(speaker: String, text: String) -> void:
	journal_entries.append("[%s] %s" % [speaker, text])
	if journal_entries.size() > 12:
		journal_entries.pop_front()
	dialogue_logged.emit(speaker, text)


func serialize() -> Dictionary:
	return {
		"ch1_arrived_post": ch1_arrived_post,
		"ch1_logbook_read": ch1_logbook_read,
		"ch1_fuel_collected": ch1_fuel_collected,
		"ch1_genset_running": ch1_genset_running,
		"ch1_radio_listened": ch1_radio_listened,
		"ch1_supply_collected": ch1_supply_collected,
		"ch1_patok_checked": ch1_patok_checked,
		"ch2_camp_note_read": ch2_camp_note_read,
		"ch2_tree_chops": ch2_tree_chops,
		"ch2_badge_found": ch2_badge_found,
		"ch2_repeater_powered": ch2_repeater_powered,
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
	ch1_radio_listened = bool(data.get("ch1_radio_listened", false))
	ch1_supply_collected = bool(data.get("ch1_supply_collected", false))
	var patoks: Variant = data.get("ch1_patok_checked", [false, false, false])
	if patoks is Array and patoks.size() == 3:
		ch1_patok_checked = [bool(patoks[0]), bool(patoks[1]), bool(patoks[2])]
	ch2_camp_note_read = bool(data.get("ch2_camp_note_read", false))
	ch2_tree_chops = int(data.get("ch2_tree_chops", 0))
	ch2_badge_found = bool(data.get("ch2_badge_found", false))
	ch2_repeater_powered = bool(data.get("ch2_repeater_powered", false))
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
