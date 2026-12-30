class_name Ch4MenaraSinyalBuilder
extends RefCounted

# Sub-Zona 4B (Bab 4 - Stasiun Loko Tua): Bukit Gardu Sinyal & Rumah Wesel (Barat)
# Jalur menanjak berkabut ke gardu sinyal bata tua dengan mesin telegraf 1996 dan koper radio Hendra.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch4BukitMenaraSinyal"
	parent.add_child(root)

	var mat_brick: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_brick_aged.jpg",
		"res://assets/textures/ch4_depot_wall.png",
		Color(0.84, 0.78, 0.72), 0.92, 0.0, Vector3(2.2, 2.2, 2.2), true
	)
	var mat_sig_wall: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_signal_wall.png",
		"res://assets/textures/ch4_depot_wall.png",
		Color(0.82, 0.80, 0.76), 0.90, 0.0, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_floor: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_floor.png",
		"res://assets/textures/ch4_tunnel_stone.png",
		Color(0.76, 0.74, 0.70), 0.88, 0.0, Vector3(2.5, 2.5, 2.5), true
	)
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_loco_iron_oil.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.74, 0.70, 0.66), 0.72, 0.50, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_roof: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png",
		"res://assets/textures/kalirejo_clay_roof.png",
		Color(0.72, 0.62, 0.54), 0.92, 0.0, Vector3(2.5, 2.5, 2.5), true
	)
	var mat_sched: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_schedule_board.png",
		"res://assets/textures/ch4_station_sign.png",
		Color.WHITE, 0.86, 0.0, Vector3.ONE, false
	)

	# 1. GERBANG KEMBALI KE DEPO STASIUN LOKO TUA (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "GerbangKembaliDepoBarat"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PostL", Vector3(-2.7, 1.8, 0.0), Vector3(0.42, 3.6, 0.42), mat_brick, true)
	ChapterHelpers.spawn_box(gate, "PostR", Vector3(2.7, 1.8, 0.0), Vector3(0.42, 3.6, 0.42), mat_brick, true)
	ChapterHelpers.spawn_box(gate, "Beam", Vector3(0.0, 3.5, 0.0), Vector3(6.0, 0.34, 0.42), mat_iron, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 3.5, -0.28), "JALAN KEMBALI\nDEPO STASIUN LOKO TUA", 180.0)
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(2.35, 2.6, -0.35), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	ChapterHelpers.spawn_local_light(gate, "GateLight", Vector3(2.35, 2.4, -0.5), Color(1.0, 0.62, 0.28), 1.45, 14.0)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4ReturnHubFromSinyal",
		"Kembali ke Depo Stasiun Loko Tua",
		"ch4_return_hub_from_sinyal",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. TIANG SINYAL SEPANJANG TANJAKAN BUKIT WESEL
	var sig_coords: Array[Vector2] = [Vector2(-5.5, 36.0), Vector2(5.2, 14.0), Vector2(-6.0, -8.0)]
	for si: int in range(sig_coords.size()):
		var sp: Vector2 = sig_coords[si]
		var sy: float = TerrainBuilder.height_at(sp.x, sp.y, false)
		ChapterHelpers.spawn_glb(root, "HillSignal_%d" % si, "res://assets/models/props_ch4/ch4_railway_signal_post.glb", Vector3(sp.x, sy, sp.y), Vector3(0.0, 15.0 * float(si - 1), 0.0), Vector3(1.12, 1.12, 1.12))

	# 3. GARDU SINYAL & RUMAH WESEL BUKIT (WALK-IN) di (0, -28)
	var tower_y: float = TerrainBuilder.height_at(0.0, -28.0, false)
	var tower: Node3D = Node3D.new()
	tower.name = "GarduSinyalBukit"
	tower.position = Vector3(0.0, tower_y, -28.0)
	root.add_child(tower)
	ChapterHelpers.spawn_box(tower, "BaseFloor", Vector3(0.0, 0.22, 0.0), Vector3(8.4, 0.44, 8.4), mat_floor, true)
	ChapterHelpers.spawn_box(tower, "WallL", Vector3(-4.0, 2.1, 0.0), Vector3(0.28, 3.8, 8.0), mat_brick, true)
	ChapterHelpers.spawn_box(tower, "WallR", Vector3(4.0, 2.1, 0.0), Vector3(0.28, 3.8, 8.0), mat_brick, true)
	# Bukaan jendela kabur belakang utara pada WallBack (sisi timur x = +1.7)
	ChapterHelpers.spawn_box(tower, "WallBackL", Vector3(-1.65, 2.1, -4.0), Vector3(4.7, 3.8, 0.28), mat_sig_wall, true)
	ChapterHelpers.spawn_box(tower, "WallBackR", Vector3(3.35, 2.1, -4.0), Vector3(1.3, 3.8, 0.28), mat_sig_wall, true)
	ChapterHelpers.spawn_box(tower, "WallBackSill", Vector3(1.7, 0.65, -4.0), Vector3(2.0, 0.85, 0.30), mat_brick, true)
	ChapterHelpers.spawn_box(tower, "WallBackTop", Vector3(1.7, 3.35, -4.0), Vector3(2.0, 1.3, 0.28), mat_sig_wall, false)
	# Barikade Pintu Depan Selatan Gardu Sinyal (ala RE4)
	var bar_grp_4: Node3D = Node3D.new()
	bar_grp_4.name = "BarricadeGroup_ch4_sinyal"
	tower.add_child(bar_grp_4)
	var bar_vis_4: bool = bool(QuestManager.subzone_barricades.get("ch4_sinyal", false))
	var bar_b1_4: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_4, "PlankHi", Vector3(0.0, 1.65, 3.88), Vector3(2.7, 0.26, 0.20), mat_iron, true)
	var bar_b2_4: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_4, "PlankLo", Vector3(0.0, 0.95, 3.88), Vector3(2.7, 0.26, 0.20), mat_iron, true)
	bar_grp_4.visible = bar_vis_4
	for b_m: MeshInstance3D in [bar_b1_4, bar_b2_4]:
		for ch: Node in b_m.get_children():
			if ch is StaticBody3D:
				for cs: Node in ch.get_children():
					if cs is CollisionShape3D:
						(cs as CollisionShape3D).disabled = not bar_vis_4
	ChapterHelpers.spawn_interactable(tower, "Ch4SinyalBarricadeObj", "Pasang Barikade Pintu Gardu Sinyal", "sub_barricade_ch4_sinyal", Vector3(0.0, 1.30, 3.35), Vector3(2.2, 1.8, 1.3), null, false, false)
	ChapterHelpers.spawn_interactable(tower, "Ch4SinyalEscapeObj", "Lompat Keluar Jendela Belakang (Rute Kabur)", "sub_escape_ch4_sinyal", Vector3(1.7, 1.35, -3.45), Vector3(1.9, 1.8, 1.3), null, false, false)
	ChapterHelpers.spawn_box(tower, "WallFrontL", Vector3(-2.6, 2.1, 4.0), Vector3(2.8, 3.8, 0.28), mat_sig_wall, true)
	ChapterHelpers.spawn_box(tower, "WallFrontR", Vector3(2.6, 2.1, 4.0), Vector3(2.8, 3.8, 0.28), mat_sig_wall, true)
	ChapterHelpers.spawn_box(tower, "FrontHeader", Vector3(0.0, 3.35, 4.0), Vector3(2.4, 1.3, 0.28), mat_brick, false)
	# Atap limas datar + menara pengawas atas (dekoratif bertekstur bata/besi)
	ChapterHelpers.spawn_box(tower, "Roof", Vector3(0.0, 4.15, 0.0), Vector3(9.2, 0.30, 9.2), mat_roof, false)
	ChapterHelpers.spawn_box(tower, "UpperCupola", Vector3(0.0, 5.2, 0.0), Vector3(4.2, 1.8, 4.2), mat_sig_wall, false)
	ChapterHelpers.spawn_box(tower, "CupolaRoof", Vector3(0.0, 6.25, 0.0), Vector3(5.0, 0.28, 5.0), mat_roof, false)
	_spawn_signboard(tower, "TowerSign", Vector3(0.0, 3.35, 4.22), "GARDU SINYAL BUKIT\nSTASIUN LOKO TUA", 0.0)

	# Papan jadwal kereta 1966 + jendela depo + interior gardu sinyal (GLB PBR)
	ChapterHelpers.spawn_box(tower, "ScheduleBoard", Vector3(-3.82, 2.1, -0.5), Vector3(0.08, 1.25, 2.1), mat_sched, false)
	ChapterHelpers.spawn_glb(tower, "WindowW", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(-4.15, 2.1, 1.4), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(tower, "WindowE", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(4.15, 2.1, 1.4), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(tower, "TelegraphDesk", "res://assets/models/props_ch4/ch4_signal_desk_telegraph.glb", Vector3(0.0, 0.44, -2.5), Vector3.ZERO, Vector3(1.12, 1.12, 1.12))
	ChapterHelpers.spawn_glb(tower, "SignalChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(0.0, 0.44, -1.2), Vector3(0.0, 172.0, 0.0), Vector3.ONE * 0.98)
	ChapterHelpers.spawn_glb(tower, "SignalLogbook", "res://assets/models/darma_logbook.glb", Vector3(-0.45, 1.28, -2.35), Vector3(0.0, 10.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(tower, "SignalRadioHT", "res://assets/models/radio_ht.glb", Vector3(0.62, 1.28, -2.4), Vector3(0.0, -24.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(tower, "SinyalCoffeeMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(0.92, 1.28, -2.2), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(tower, "SinyalWorkbench", "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(-2.6, 0.44, -2.6), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 0.92)
	ChapterHelpers.spawn_glb(tower, "SinyalFolderStack", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-2.55, 1.28, -2.95), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(tower, "SinyalBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-2.55, 1.28, -2.15), Vector3(0.0, 38.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(tower, "SignalCabinet", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(3.1, 0.44, -3.1), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(tower, "SignalNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(3.84, 2.1, -0.5), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(tower, "SignalBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-3.0, 0.44, 2.4), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(tower, "SignalFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(3.0, 0.44, 2.2), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(tower, "HendraRadioCase", "res://assets/models/props_ch4/ch4_hendra_briefcase_radio.glb", Vector3(2.5, 0.44, -1.6), Vector3(0.0, -32.0, 0.0), Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(tower, "TowerLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 3.35, -1.2), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	ChapterHelpers.spawn_local_light(tower, "TowerWarmLight", Vector3(0.0, 3.0, -1.2), Color(1.0, 0.56, 0.22), 1.75, 15.0)
	ChapterHelpers.apply_prop_cull(tower, 58.0, 1.4, 26.0)

	# 4. INTERACTABLES SUB-ZONA 4B: Mesin Telegraf 1996 + Koper Radio Hendra
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4SinyalTelegraph1996",
		"Periksa Mesin Telegraf & Log Sinyal 1996",
		"ch4_sinyal_telegraph_1996",
		Vector3(0.0, tower_y + 1.35, -30.5),
		Vector3(1.9, 1.4, 1.6),
		null,
		true,
		false
	)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4SinyalHendraCase",
		"Periksa Koper Radio Dinas di Gardu Sinyal",
		"ch4_sinyal_hendra_case",
		Vector3(2.5, tower_y + 0.95, -29.6),
		Vector3(1.5, 1.2, 1.5),
		null,
		true,
		false
	)

	# Variasi prop halaman gardu sinyal & bukit rel (GLB PBR)
	ChapterHelpers.spawn_glb(root, "SinyalRailLever", "res://assets/models/ch4/ch4_rail_lever_base.glb", Vector3(-3.8, TerrainBuilder.height_at(-3.8, -20.0, false), -20.0), Vector3(0.0, 25.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "SinyalOilDrums", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(5.6, TerrainBuilder.height_at(5.6, -20.5, false), -20.5), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(root, "SinyalToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.8, TerrainBuilder.height_at(4.8, -24.5, false), -24.5), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "SinyalFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(7.2, TerrainBuilder.height_at(7.2, 4.0, false), 4.0), Vector3(0.0, 52.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "SinyalHillBoulder", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.4, TerrainBuilder.height_at(-7.4, -14.0, false), -14.0), Vector3(0.0, 44.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_survival_pickup(root, "Ch4SinyalHerb", Vector3(-5.8, TerrainBuilder.height_at(-5.8, -22.0, false), -22.0), "herb", "Ambil Daun Herbal Bukit Sinyal", 0.4)
	ChapterHelpers.apply_prop_cull(root, 64.0, 1.2, 32.0)


static func _spawn_signboard(parent: Node3D, node_name: String, pos: Vector3, text: String, rot_y_deg: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.name = node_name
	lbl.text = text
	lbl.position = pos
	lbl.rotation_degrees.y = rot_y_deg
	lbl.font_size = 34
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.95, 0.89, 0.76)
	lbl.outline_modulate = Color(0.10, 0.08, 0.06)
	lbl.outline_size = 8
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	parent.add_child(lbl)
