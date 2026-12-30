class_name Ch3PosLerengBuilder
extends RefCounted

# Sub-Zona 3C (Bab 3 - Dukuh Sela): Jalan Lereng & Pos Ronda Selatan
# Jalur akses lereng selatan yang terblokir menuju lembah stasiun, dengan berkas Pak Hendra.


static func build(parent: Node3D) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "Ch3PosLerengSelatan"
	parent.add_child(root)

	var lanterns: Array[OmniLight3D] = []

	var mat_wall: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/weathered_wall.png",
		"res://assets/textures/house_wall_ext.png",
		Color(0.82, 0.80, 0.76), 0.92, 0.0, Vector3(2.2, 2.2, 2.2), true
	)
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/gate_aged_teak.jpg",
		"res://assets/textures/wood_teak.png",
		Color(0.84, 0.78, 0.70), 0.88, 0.0, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_roof: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png",
		"res://assets/textures/kalirejo_clay_roof.png",
		Color(0.74, 0.64, 0.56), 0.92, 0.0, Vector3(2.5, 2.5, 2.5), true
	)
	var mat_metal: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/rusted_metal.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.70, 0.64, 0.58), 0.76, 0.45, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.74, 0.75, 0.72), 0.94, 0.0, Vector3(2.0, 2.0, 2.0), true
	)

	# 1. PORTAL KEMBALI KE ALUN-ALUN DUKUH SELA (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "PortalUtaraPosLereng"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PostL", Vector3(-2.8, 1.75, 0.0), Vector3(0.36, 3.5, 0.36), mat_wood, true)
	ChapterHelpers.spawn_box(gate, "PostR", Vector3(2.8, 1.75, 0.0), Vector3(0.36, 3.5, 0.36), mat_wood, true)
	ChapterHelpers.spawn_box(gate, "Beam", Vector3(0.0, 3.4, 0.0), Vector3(6.2, 0.32, 0.36), mat_wood, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 3.4, -0.24), "JALAN KEMBALI\nALUN-ALUN DUKUH SELA", 180.0)
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(2.4, 2.6, -0.35), Vector3.ZERO, Vector3.ONE * 1.1)
	var l_gate: OmniLight3D = ChapterHelpers.spawn_local_light(gate, "LerengGateLight", Vector3(2.4, 2.5, -0.5), Color(1.0, 0.62, 0.28), 1.35, 13.0)
	lanterns.append(l_gate)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3ReturnHubFromLereng",
		"Kembali ke Alun-Alun Dukuh Sela",
		"ch3_return_hub_from_lereng",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. PATOK JALAN LERENG & PAGAR PENGAMAN TEBING
	for pi: int in range(8):
		var pz: float = 48.0 - float(pi) * 10.5
		var py_l: float = TerrainBuilder.height_at(-5.2, pz, false)
		var py_r: float = TerrainBuilder.height_at(5.2, pz, false)
		ChapterHelpers.spawn_box(root, "RoadPostL_%d" % pi, Vector3(-5.2, py_l + 0.55, pz), Vector3(0.24, 1.1, 0.24), mat_stone, true)
		ChapterHelpers.spawn_box(root, "RoadPostR_%d" % pi, Vector3(5.2, py_r + 0.55, pz), Vector3(0.24, 1.1, 0.24), mat_stone, true)

	# Sepeda tua ditinggalkan di bahu jalan
	var bk_y: float = TerrainBuilder.height_at(4.4, 18.0, false)
	ChapterHelpers.spawn_glb(root, "LerengBicycle", "res://assets/models/props_ch3/ch3_abandoned_bicycle.glb", Vector3(4.4, bk_y, 18.0), Vector3(0.0, -52.0, 0.0), Vector3(1.08, 1.08, 1.08))

	# 3. POS RONDA & GARDU LERENG SELATAN di (-6.8, -24.0)
	var pos_y: float = TerrainBuilder.height_at(-6.8, -24.0, false)
	var gardu: Node3D = Node3D.new()
	gardu.name = "PosRondaLereng"
	gardu.position = Vector3(-6.8, pos_y, -24.0)
	root.add_child(gardu)
	ChapterHelpers.spawn_box(gardu, "Floor", Vector3(0.0, 0.24, 0.0), Vector3(5.4, 0.48, 5.4), mat_stone, true)
	ChapterHelpers.spawn_box(gardu, "WallBack", Vector3(-2.55, 1.75, 0.0), Vector3(0.22, 2.9, 5.0), mat_wall, true)
	# Bukaan jendela rute kabur utara pada WallNorth
	ChapterHelpers.spawn_box(gardu, "WallNorthL", Vector3(-1.68, 1.15, -2.55), Vector3(1.65, 1.6, 0.22), mat_wall, true)
	ChapterHelpers.spawn_box(gardu, "WallNorthR", Vector3(1.68, 1.15, -2.55), Vector3(1.65, 1.6, 0.22), mat_wall, true)
	ChapterHelpers.spawn_box(gardu, "WallNorthSill", Vector3(0.0, 0.66, -2.55), Vector3(1.75, 0.62, 0.24), mat_wood, true)
	# Palang Barikade Pintu Depan Timur (aktif saat pemain memasang barikade ala RE4)
	var bar_grp_3: Node3D = Node3D.new()
	bar_grp_3.name = "BarricadeGroup_ch3_lereng"
	gardu.add_child(bar_grp_3)
	var bar_vis_3: bool = bool(QuestManager.subzone_barricades.get("ch3_lereng", false))
	var bar_b1_3: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_3, "PlankHi", Vector3(2.42, 1.55, 0.0), Vector3(0.16, 0.24, 4.7), mat_wood, true)
	var bar_b2_3: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_3, "PlankLo", Vector3(2.42, 0.92, 0.0), Vector3(0.16, 0.24, 4.7), mat_wood, true)
	bar_grp_3.visible = bar_vis_3
	for b_m: MeshInstance3D in [bar_b1_3, bar_b2_3]:
		for ch: Node in b_m.get_children():
			if ch is StaticBody3D:
				for cs: Node in ch.get_children():
					if cs is CollisionShape3D:
						(cs as CollisionShape3D).disabled = not bar_vis_3
	ChapterHelpers.spawn_interactable(gardu, "Ch3LerengBarricadeObj", "Pasang Palang Barikade Pintu Pos", "sub_barricade_ch3_lereng", Vector3(2.05, 1.25, 0.0), Vector3(1.2, 1.8, 2.2), null, false, false)
	ChapterHelpers.spawn_interactable(gardu, "Ch3LerengEscapeObj", "Lompat Keluar Jendela Utara (Rute Kabur)", "sub_escape_ch3_lereng", Vector3(0.0, 1.25, -2.15), Vector3(1.8, 1.8, 1.2), null, false, false)
	ChapterHelpers.spawn_box(gardu, "WallSouth", Vector3(0.0, 1.15, 2.55), Vector3(5.0, 1.6, 0.22), mat_wall, true)
	for cx: float in [-2.4, 2.4]:
		for cz: float in [-2.4, 2.4]:
			ChapterHelpers.spawn_box(gardu, "Pillar_%d_%d" % [int(cx), int(cz)], Vector3(cx, 1.85, cz), Vector3(0.22, 3.2, 0.22), mat_wood, true)
	var g_roof: MeshInstance3D = ChapterHelpers.spawn_box(gardu, "Roof", Vector3(0.0, 3.55, 0.0), Vector3(6.4, 0.28, 6.4), mat_roof, false)
	g_roof.rotation_degrees.z = -5.0
	_spawn_signboard(gardu, "PosSign", Vector3(2.65, 2.95, 0.0), "POS RONDA LERENG\nBATAS DUKUH SELA", 90.0)

	# Prop pos ronda: kentongan, papan pengumuman, meja & tumpukan berkas Hendra, ceret kopi
	ChapterHelpers.spawn_glb(gardu, "PosKentongan", "res://assets/models/props_ch3/ch3_wooden_kentongan.glb", Vector3(2.2, 1.75, 1.9), Vector3(0.0, 25.0, 0.0), Vector3(1.08, 1.08, 1.08))
	ChapterHelpers.spawn_glb(gardu, "PosBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(-2.35, 1.85, 0.0), Vector3(0.0, 90.0, 0.0), Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(gardu, "PosTable", "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(-0.3, 0.48, -0.4), Vector3(0.0, 90.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(gardu, "HendraFolder", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-0.3, 1.18, -0.4), Vector3(0.0, -14.0, 0.0), Vector3(1.18, 1.18, 1.18))
	ChapterHelpers.spawn_glb(gardu, "PosChair", "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(1.2, 0.48, -0.4), Vector3(0.0, -85.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(gardu, "PosLogbook", "res://assets/models/darma_logbook.glb", Vector3(-0.3, 1.18, 0.05), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(gardu, "PosMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-0.72, 1.18, -0.65), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(gardu, "PosRadioHT", "res://assets/models/radio_ht.glb", Vector3(0.1, 1.18, -0.7), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(gardu, "PosBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-1.6, 0.48, 1.6), Vector3(0.0, 30.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(gardu, "PosFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-1.6, 0.48, -1.6), Vector3(0.0, 48.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(gardu, "PosWard", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(2.4, 2.55, -2.4), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(gardu, "PosKettle", "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(0.8, 0.48, -1.6), Vector3.ZERO, Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(gardu, "PosLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(1.1, 2.85, 0.0), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	var l_pos: OmniLight3D = ChapterHelpers.spawn_local_light(gardu, "PosWarmLight", Vector3(1.1, 2.55, 0.0), Color(1.0, 0.56, 0.22), 1.65, 15.0)
	lanterns.append(l_pos)

	# 4. BARIKADE JALAN TERPUTUS MENUJU LEMBAH STASIUN di (0, -36)
	var bar_y: float = TerrainBuilder.height_at(0.0, -36.0, false)
	var bar: Node3D = Node3D.new()
	bar.name = "BarikadeLerengSelatan"
	bar.position = Vector3(0.0, bar_y, -36.0)
	root.add_child(bar)
	ChapterHelpers.spawn_box(bar, "BarBeam1", Vector3(0.0, 0.95, 0.0), Vector3(7.6, 0.24, 0.24), mat_wood, true)
	ChapterHelpers.spawn_box(bar, "BarBeam2", Vector3(0.0, 0.48, 0.0), Vector3(7.6, 0.22, 0.22), mat_wood, true)
	ChapterHelpers.spawn_box(bar, "BarDrumL", Vector3(-3.4, 0.55, 0.3), Vector3(0.75, 1.1, 0.75), mat_metal, true)
	ChapterHelpers.spawn_box(bar, "BarDrumR", Vector3(3.4, 0.55, 0.3), Vector3(0.75, 1.1, 0.75), mat_metal, true)
	ChapterHelpers.spawn_glb(bar, "BarPadlock", "res://assets/models/props_ch1/ch1_rusty_chain_padlock.glb", Vector3(0.0, 0.95, 0.22), Vector3.ZERO, Vector3(1.35, 1.35, 1.35))
	ChapterHelpers.spawn_glb(bar, "BarOilDrumsL", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-4.4, 0.0, 0.4), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(bar, "BarOilDrumsR", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(4.4, 0.0, 0.4), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 0.95)
	_spawn_signboard(bar, "BarSign", Vector3(0.0, 1.55, 0.25), "JALAN DITUTUP\nPERINTAH DINAS KEHUTANAN", 0.0)

	# 5. INTERACTABLE SUB-ZONA 3C: Surat Perintah Pak Hendra + Peti Cadangan Polhut
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3PosHendraMemo",
		"Periksa Surat Perintah Penghentian Patroli Pak Hendra",
		"ch3_pos_hendra_memo",
		Vector3(-6.8, pos_y + 1.25, -24.4),
		Vector3(1.8, 1.4, 1.8),
		null,
		true,
		false
	)
	var sup_y: float = TerrainBuilder.height_at(5.6, -31.0, false)
	ChapterHelpers.spawn_glb(root, "PosSupplyCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(5.6, sup_y, -31.0), Vector3(0.0, -32.0, 0.0), Vector3(1.12, 1.12, 1.12))
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3PosSupplyBox",
		"Buka Peti Cadangan Polhut (Baterai & Obat)",
		"ch3_pos_supply_box",
		Vector3(5.6, sup_y + 0.75, -31.0),
		Vector3(1.5, 1.2, 1.5),
		null,
		true,
		false
	)

	# Variasi prop jalan lereng & sekitar pos ronda (GLB PBR)
	ChapterHelpers.spawn_glb(root, "LerengHandcart", "res://assets/models/props_ch3/ch3_village_handcart.glb", Vector3(-5.8, TerrainBuilder.height_at(-5.8, 28.0, false), 28.0), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "LerengRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(-6.2, TerrainBuilder.height_at(-6.2, -19.5, false), -19.5), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "LerengToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.8, TerrainBuilder.height_at(4.8, -29.5, false), -29.5), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "LerengBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(3.8, TerrainBuilder.height_at(3.8, -34.2, false), -34.2), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(root, "LerengTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(6.6, TerrainBuilder.height_at(6.6, 4.0, false), 4.0), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(root, "LerengBoulder", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.6, TerrainBuilder.height_at(-7.6, -4.0, false), -4.0), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "LerengFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(7.2, TerrainBuilder.height_at(7.2, -18.0, false), -18.0), Vector3(0.0, 52.0, 0.0), Vector3.ONE * 1.15)
	# Pickup survival opsional
	ChapterHelpers.spawn_survival_pickup(root, "Ch3LerengHoney", Vector3(-6.0, TerrainBuilder.height_at(-6.0, 8.0, false), 8.0), "honey", "Ambil Madu Hutan Lereng", 0.5)
	ChapterHelpers.spawn_survival_pickup(root, "Ch3LerengHerb", Vector3(6.4, TerrainBuilder.height_at(6.4, -10.0, false), -10.0), "herb", "Ambil Daun Herbal Lereng", -0.5)

	ChapterHelpers.apply_prop_cull(gardu, 58.0, 1.4, 26.0)
	ChapterHelpers.apply_prop_cull(root, 62.0, 1.2, 30.0)
	return {"village_lanterns": lanterns}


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
