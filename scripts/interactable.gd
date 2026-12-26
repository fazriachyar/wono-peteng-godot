class_name Interactable
extends StaticBody3D

@export var prompt_label: String = "Periksa"
@export var action_id: String = ""
@export var interact_context: String = ""
@export var consumable_id: String = ""
@export var consumable_label: String = ""
@export var one_shot: bool = false
@export var disappear_on_use: bool = false
@export var interact_radius: float = 3.2

var used: bool = false
static var last_interacted_node: Interactable = null


func _ready() -> void:
	# Layer 3 (bit 4) khusus untuk RayCast3D interaksi & proximity mobile
	collision_layer = 4
	collision_mask = 0
	add_to_group("interactables")


func can_interact() -> bool:
	if one_shot and used:
		return false
	if not visible:
		return false
	if not action_id.is_empty() and not QuestManager.is_action_available(action_id):
		return false
	return true


func get_prompt() -> String:
	if action_id == "front_door_check":
		if GameManager.current_day == 1 or GameManager.current_day == 5:
			return "Kunci Pintu Depan Pos"
		return "Periksa Pintu Terbuka & Jejak Lumpur"
	if action_id == "start_genset":
		if GameManager.current_day >= 6:
			return "Periksa Genset Rusak (Sabotase)"
		if GameManager.current_day == 4:
			return "Periksa & Stabilkan Genset (Hujan Deras)"
		return "Nyalakan Genset Pos"
	if action_id == "wait_time":
		return QuestManager.get_wait_prompt_label()
	if action_id == "ch4_lever_switch":
		if not QuestManager.ch4_signal_unlocked:
			return "Buka Sandi Panel Tuas Wesel (4 Digit)"
		return "Tarik Tuas Pemindah Jalur Rel"
	if action_id == "ch4_lorry_push":
		if not QuestManager.ch4_brake_key_taken:
			return "Periksa Rem Lori (Terkunci)"
		var stg: int = QuestManager.ch4_lorry_stage
		if stg >= 2:
			return "Dorong Lori Kayu - Dobrak Gerbang! (3/3)"
		return "Dorong Lori Kayu (Tahap %d/3)" % (stg + 1)
	if action_id == "ch5_talk_hendra":
		return "Temui Pak Hendra (Kunci Pendopo)" if QuestManager.ch5_hendra_confessed else "Bicara dengan Pak Hendra"
	if action_id == "ch5_archive_1966":
		if not QuestManager.ch5_safe_unlocked:
			return "Buka Sandi Brankas Arsip 1966 (4 Digit)"
		return "Baca Berkas Asli Perjanjian 1966"
	if action_id == "ch5_exit_north_gate":
		if not QuestManager.ch5_breaker_restored:
			return "Gerbang Utara (Daya Mati - Cek Gudang)"
		return "Buka Gerbang Utara Menuju Rawa Paku Bumi (Chapter 6)"
	if action_id == "ch6_patok_1" or action_id == "ch6_patok_2" or action_id == "ch6_patok_3":
		var idx_p6: int = int(action_id.substr(action_id.length() - 1)) - 1
		if idx_p6 >= 0 and idx_p6 < 3 and not QuestManager.ch6_braziers_lit[idx_p6]:
			return "Patok Terbungkus Kabut (Nyalakan Angklo Bara Dulu)"
	if action_id == "ch6_exit_pendopo":
		if not QuestManager.is_ch6_guardians_aligned():
			return "Gerbang Pendopo Tersegel (Putar 2 Arca Dwarapala)"
		return "Masuk Gerbang Pendopo Inti (Chapter 7)"
	if action_id == "ch7_attack_boss":
		return "Tebas Penunggu (Kapak)"
	if action_id == "ch7_seal_altar":
		if QuestManager.is_ch7_ritual_ready():
			return "Tebas / Aktifkan Altar Segel (Keputusan Final)"
		if not QuestManager.is_ch7_lanterns_done():
			return "Altar Segel (Nyalakan Lentera %d/3 dulu)" % QuestManager.get_ch7_lantern_count()
		if not QuestManager.ch7_gong_struck:
			return "Altar Segel (Tabuh Gong Perunggu Pendopo dulu)"
		return "Altar Segel (Nyalakan 2 Kuali Kemenyan dulu)" 
	return prompt_label


func get_interact_context() -> String:
	if not interact_context.is_empty():
		return interact_context
	if not consumable_id.is_empty():
		return "pickup"
	match action_id:
		"read_logbook", "read_torn_pages", "ch2_clue_pembalak", "ch2_final_log", "ch3_clue_daftar", "ch3_clue_pesan", "ch3_note_klinik", "ch3_note_kades", "ch4_car_archive", "ch4_clue_depot_log", "ch4_clue_carriage_note", "ch4_note_telegraph", "ch5_archive_1966", "ch5_clue_lobby_ledger", "ch5_clue_radio_log", "ch5_note_darma_photo", "ch6_clue_camp_1996", "ch6_clue_boat_1996", "ch6_note_bagus_dogtag", "ch7_clue_prasasti_1966", "ch7_clue_darma_diary", "ch7_note_sesajen_1966":
			return "read"
		"use_radio", "ch2_clue_rawa":
			return "radio"
		"pickup_fuel":
			return "fuel"
		"start_genset", "ch4_lever_switch", "ch5_breaker_switch", "ch6_brazier_1", "ch6_brazier_2", "ch6_brazier_3", "ch6_guardian_left", "ch6_guardian_right", "ch7_ritual_gong", "ch7_cauldron_left", "ch7_cauldron_right":
			return "power"
		"pickup_road_supply", "day1_unpack", "pack_emergency_supplies", "ch4_lorry_push", "ch5_pickup_battery", "ch5_pickup_medkit":
			return "box"
		"brew_coffee":
			return "coffee"
		"front_door_check":
			return "lock"
		"sleep_bed", "wait_time":
			return "bed"
		"check_antenna":
			return "antenna"
		"clear_yard_log_0", "clear_yard_log_1", "clear_yard_log_2", "clear_yard_log_3", "clear_yard_log_4", "clear_yard_log_5", "clear_patrol_log_0", "clear_patrol_log_1", "clear_patrol_log_2", "clear_patrol_log_3", "clear_patrol_log_4", "clear_extra_log_0", "clear_extra_log_1", "clear_extra_log_2", "clear_extra_log_3", "clear_extra_log_4", "clear_extra_log_5":
			return "chop"
		"patok_0", "patok_1", "patok_2", "ch2_clue_jurang", "check_road_blocked":
			return "inspect"
		"enter_chapter_2", "ch2_exit_gate", "ch2b_enter_dukuh_sela", "ch4_exit_tunnel", "ch5_exit_north_gate":
			return "gate"
		"ch3_talk_sari", "ch3_talk_jaka", "ch3_confront_darma", "ch3_confront_hendra", "ch1_talk_hendra", "ch3_clue_sesajen", "ch3_kentongan", "ch3_kades_lockbox", "ch4_ally_rescue", "ch4_talk_sari", "ch4_talk_jaka", "ch4_talk_darma", "ch4_tunnel_talk_sari", "ch4_tunnel_talk_jaka", "ch4_tunnel_talk_darma", "ch4_clue_brake_key", "ch5_talk_hendra":
			return "inspect"
		"pickup_kitchen_axe", "pickup_pembalak_golok", "pickup_jurang_kayu_sakti", "pickup_rawa_belati_karat", "ch2_armory_key", "ch5_archive_key":
			return "default"
		"ch7_lantern_1", "ch7_lantern_2", "ch7_lantern_3":
			return "power"
		"ch7_seal_altar":
			return "chop" if QuestManager.is_ch7_lanterns_done() else "inspect"
		"ch7_attack_boss":
			return "chop"
		"ch7_talk_ally", "ch7_talk_hendra", "ch7_talk_darma":
			return "inspect"
		_:
			var lower: String = prompt_label.to_lower()
			if lower.contains("pintu"):
				return "door_open"
			if lower.contains("buku") or lower.contains("catatan") or lower.contains("baca"):
				return "read"
			if lower.contains("radio") or lower.contains("repeater"):
				return "radio"
			if lower.contains("bensin") or lower.contains("jeriken") or lower.contains("bahan bakar"):
				return "fuel"
			if lower.contains("genset") or lower.contains("nyalakan"):
				return "power"
			if lower.contains("paket") or lower.contains("kardus") or lower.contains("peti"):
				return "box"
			if lower.contains("tebas") or lower.contains("potong"):
				return "chop"
			if lower.contains("gerbang") or lower.contains("masuk") or lower.contains("keluar"):
				return "gate"
			if lower.contains("ambil"):
				return "pickup"
			if lower.contains("periksa") or lower.contains("inspeksi") or lower.contains("patok"):
				return "inspect"
			return "default"


func interact() -> void:
	if not can_interact():
		return

	if not consumable_id.is_empty():
		QuestManager.add_consumable(consumable_id, 1)
		var st_c: SceneTree = get_tree()
		var pl_c: Array[Node] = st_c.get_nodes_in_group("player") if st_c != null else []
		if not pl_c.is_empty() and pl_c[0].has_method("play_body_action"):
			pl_c[0].call("play_body_action", "PickUp_Table", 0.72)
		var cid_l: String = consumable_id.to_lower()
		var pickup_sfx: String = "res://assets/audio/sfx/branch_snap.ogg"
		if cid_l.contains("battery") or cid_l.contains("baterai") or cid_l.contains("key") or cid_l.contains("kunci"):
			pickup_sfx = "res://assets/audio/sfx/flashlight_click.ogg"
		elif cid_l.contains("med") or cid_l.contains("bandage") or cid_l.contains("perban") or cid_l.contains("coffee") or cid_l.contains("kopi"):
			pickup_sfx = "res://assets/audio/sfx/paper_tear.ogg"
		AudioManager.play_sfx(pickup_sfx, -6.5, 0.06)
		GameManager.trigger_haptic(16, 0.30)
		GameManager.push_notification("Item Hutan Diambil", "%s masuk ke tas." % consumable_label, 2.8)
		used = true
		if disappear_on_use:
			visible = false
			collision_layer = 0
			queue_free()
		return

	if not action_id.is_empty():
		Interactable.last_interacted_node = self
		var success: bool = QuestManager.handle_story_action(action_id)
		if success:
			GameManager.trigger_haptic(14, 0.28)
			# Jika aksi memicu pindah bab/zona (mis. masuk Hutan Larangan), node ini bisa langsung dilepas dari SceneTree
			if not is_inside_tree():
				return
			var st_a: SceneTree = get_tree()
			if st_a == null:
				return
			var npc_holder: Node3D = get_parent() as Node3D
			if npc_holder != null and npc_holder.is_in_group("dynamic_npc"):
				npc_holder.set_meta("talk_timer", 7.2)
				var pl_nodes: Array[Node] = st_a.get_nodes_in_group("player")
				if not pl_nodes.is_empty() and pl_nodes[0] is Node3D:
					var to_pl: Vector3 = (pl_nodes[0] as Node3D).global_position - npc_holder.global_position
					if to_pl.length_squared() > 0.01:
						npc_holder.set_meta("target_yaw", atan2(to_pl.x, to_pl.z))
				var ap_npc: AnimationPlayer = WorldBuilder._find_animation_player(npc_holder)
				if ap_npc != null:
					WorldBuilder.play_npc_animation(ap_npc, str(npc_holder.get_meta("talk_anim", "Idle_Talking")), true)
			var pl_a: Array[Node] = st_a.get_nodes_in_group("player")
			if not pl_a.is_empty() and pl_a[0].has_method("play_body_action") and not action_id.begins_with("npc_talk_"):
				var aid_l: String = action_id.to_lower()
				if aid_l.contains("desk") or aid_l.contains("arsip") or aid_l.contains("chest") or aid_l.contains("laci") or aid_l.contains("kotak"):
					pl_a[0].call("play_body_action", "Chest_Open", 0.90)
				elif aid_l.contains("antenna") or aid_l.contains("patok") or aid_l.contains("fix") or aid_l.contains("repair"):
					pl_a[0].call("play_body_action", "Fixing_Kneeling", 1.15)
				elif aid_l.contains("harvest") or aid_l.contains("pickup") or aid_l.contains("take") or aid_l.contains("note") or aid_l.contains("key") or aid_l.contains("kunci") or aid_l.contains("baterai"):
					pl_a[0].call("play_body_action", "PickUp_Table", 0.72)
				else:
					pl_a[0].call("play_body_action", "Interact", 0.65)
			if one_shot:
				used = true
			if disappear_on_use:
				if has_meta("defer_hide_after_cutscene") and bool(get_meta("defer_hide_after_cutscene", false)):
					collision_layer = 0
				else:
					visible = false
					collision_layer = 0
					queue_free()
