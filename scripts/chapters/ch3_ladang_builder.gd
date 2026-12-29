class_name Ch3LadangBuilder
extends RefCounted

# Sub-Zona 3A (Bab 3 - Dukuh Sela): Ladang Tembakau & Gudang Pengeringan (Barat)
# Area eksplorasi terpisah yang terhubung bolak-balik dengan Alun-Alun Dukuh Sela.


static func build(parent: Node3D) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "Ch3LadangTembakau"
	parent.add_child(root)

	var lanterns: Array[OmniLight3D] = []

	var mat_wood_aged: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_wood_aged.png",
		"res://assets/textures/wood_teak.png",
		Color(0.86, 0.80, 0.74), 0.90, 0.0, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_wood_teak: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/wood_teak.png",
		"res://assets/textures/village_wood_aged.png",
		Color(0.82, 0.75, 0.66), 0.86, 0.0, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_roof: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png",
		"res://assets/textures/kalirejo_clay_roof.png",
		Color(0.76, 0.66, 0.58), 0.92, 0.0, Vector3(3.0, 3.0, 3.0), true
	)
	var mat_bamboo: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/bamboo_fence_natural.png",
		"res://assets/textures/wood_teak.png",
		Color(0.82, 0.78, 0.68), 0.90, 0.0, Vector3(2.5, 1.2, 1.0), false
	)
	var mat_soil: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/dirt_path_detail.png",
		"res://assets/textures/forest_ground.png",
		Color(0.54, 0.46, 0.38), 0.96, 0.0, Vector3(4.0, 4.0, 4.0), true
	)
	var mat_canvas: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/fabric_canvas.png",
		"res://assets/textures/camp_tarp.png",
		Color(0.76, 0.70, 0.58), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false
	)
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.72, 0.74, 0.70), 0.94, 0.0, Vector3(2.0, 2.0, 2.0), true
	)

	# 1. GERBANG KEMBALI KE ALUN-ALUN DUKUH SELA (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "GerbangKembaliDukuhSela"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PostL", Vector3(-2.6, 1.7, 0.0), Vector3(0.32, 3.4, 0.32), mat_wood_aged, true)
	ChapterHelpers.spawn_box(gate, "PostR", Vector3(2.6, 1.7, 0.0), Vector3(0.32, 3.4, 0.32), mat_wood_aged, true)
	ChapterHelpers.spawn_box(gate, "BeamTop", Vector3(0.0, 3.35, 0.0), Vector3(5.8, 0.28, 0.34), mat_wood_teak, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 3.35, -0.22), "JALAN KEMBALI\nALUN-ALUN DUKUH SELA", 180.0)
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-2.35, 2.55, -0.35), Vector3.ZERO, Vector3(1.05, 1.05, 1.05))
	var l_gate: OmniLight3D = ChapterHelpers.spawn_local_light(gate, "GateWarmLight", Vector3(-2.35, 2.45, -0.5), Color(1.0, 0.64, 0.28), 1.35, 13.0)
	lanterns.append(l_gate)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3ReturnHubFromLadang",
		"Kembali ke Alun-Alun Dukuh Sela",
		"ch3_return_hub_from_ladang",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. BEDENGAN LADANG TEMBAKAU & PAGAR BAMBU DI KIRI-KANAN JALUR SETAPAK
	var beds_root: Node3D = Node3D.new()
	beds_root.name = "BedenganLadangTembakau"
	root.add_child(beds_root)
	for row_i: int in range(9):
		var rz: float = 44.0 - float(row_i) * 6.8
		for side_s: float in [-1.0, 1.0]:
			var rx: float = side_s * (11.5 + (1.8 if (row_i % 2 == 0) else 0.0))
			if TerrainBuilder.ch3_sub_trail_dist(rx, rz) < 5.5:
				continue
			var ry: float = TerrainBuilder.height_at(rx, rz, false)
			ChapterHelpers.spawn_box(
				beds_root,
				"Bed_%d_%d" % [row_i, int(side_s + 2)],
				Vector3(rx, ry + 0.16, rz),
				Vector3(8.5, 0.36, 2.2),
				mat_soil,
				false
			)
			# Ajir bambu & ikatan daun tembakau yang mulai layu
			for st_i: int in range(3):
				var sx: float = rx - 3.0 + float(st_i) * 3.0
				ChapterHelpers.spawn_box(
					beds_root,
					"Stake_%d_%d_%d" % [row_i, int(side_s + 2), st_i],
					Vector3(sx, ry + 0.82, rz),
					Vector3(0.08, 1.35, 0.08),
					mat_bamboo,
					false
				)
	# Pagar bambu tepi jalur
	for fz_i: int in range(6):
		var fz: float = 48.0 - float(fz_i) * 11.0
		for fside: float in [-1.0, 1.0]:
			var fx: float = fside * 5.8 + sin(fz * 0.05) * 3.0
			var fy: float = TerrainBuilder.height_at(fx, fz, false)
			ChapterHelpers.spawn_box(beds_root, "Fence_%d_%d" % [fz_i, int(fside + 2)], Vector3(fx, fy + 0.55, fz), Vector3(0.14, 1.1, 4.2), mat_bamboo, true)

	# Prop suasana ladang ditinggalkan (gerobak, tong hujan, bale bambu, totem ranting)
	var hc_y: float = TerrainBuilder.height_at(-6.8, 28.0, false)
	ChapterHelpers.spawn_glb(root, "LadangHandcart", "res://assets/models/props_ch3/ch3_village_handcart.glb", Vector3(-6.8, hc_y, 28.0), Vector3(0.0, 38.0, 0.0), Vector3(1.08, 1.08, 1.08))
	var rb_y: float = TerrainBuilder.height_at(7.4, 12.0, false)
	ChapterHelpers.spawn_glb(root, "LadangRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(7.4, rb_y, 12.0), Vector3(0.0, -25.0, 0.0), Vector3(1.05, 1.05, 1.05))
	var bl_y: float = TerrainBuilder.height_at(-7.5, -2.0, false)
	ChapterHelpers.spawn_glb(root, "LadangBale", "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(-7.5, bl_y, -2.0), Vector3(0.0, 16.0, 0.0), Vector3(1.05, 1.05, 1.05))
	var tt_y: float = TerrainBuilder.height_at(8.2, -10.5, false)
	ChapterHelpers.spawn_glb(root, "LadangTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(8.2, tt_y, -10.5), Vector3(0.0, -40.0, 0.0), Vector3(1.18, 1.18, 1.18))

	# 3. GUDANG PENGERINGAN TEMBAKAU (LOS KAYU WALK-IN) di (0, -28)
	var barn_y: float = TerrainBuilder.height_at(0.0, -28.0, false)
	var barn: Node3D = Node3D.new()
	barn.name = "GudangPengeringanTembakau"
	barn.position = Vector3(0.0, barn_y, -28.0)
	root.add_child(barn)
	# Fondasi batu & lantai papan
	ChapterHelpers.spawn_box(barn, "BarnFloor", Vector3(0.0, 0.14, 0.0), Vector3(10.8, 0.28, 12.4), mat_stone, true)
	ChapterHelpers.spawn_box(barn, "BarnDeck", Vector3(0.0, 0.30, 0.0), Vector3(10.4, 0.08, 12.0), mat_wood_aged, true)
	# Dinding kiri, kanan, belakang, dan depan dengan bukaan pintu lebar di tengah (z = +6.0)
	ChapterHelpers.spawn_box(barn, "BarnWallL", Vector3(-5.1, 2.25, 0.0), Vector3(0.24, 4.0, 12.0), mat_wood_aged, true)
	ChapterHelpers.spawn_box(barn, "BarnWallR", Vector3(5.1, 2.25, 0.0), Vector3(0.24, 4.0, 12.0), mat_wood_aged, true)
	ChapterHelpers.spawn_box(barn, "BarnWallBack", Vector3(0.0, 2.25, -5.9), Vector3(10.4, 4.0, 0.24), mat_wood_aged, true)
	ChapterHelpers.spawn_box(barn, "BarnWallFrontL", Vector3(-3.3, 2.25, 5.9), Vector3(3.8, 4.0, 0.24), mat_wood_aged, true)
	ChapterHelpers.spawn_box(barn, "BarnWallFrontR", Vector3(3.3, 2.25, 5.9), Vector3(3.8, 4.0, 0.24), mat_wood_aged, true)
	ChapterHelpers.spawn_box(barn, "BarnHeader", Vector3(0.0, 3.55, 5.9), Vector3(2.8, 1.4, 0.24), mat_wood_teak, false)
	# Atap pelana dua sisi
	var roof_l: MeshInstance3D = ChapterHelpers.spawn_box(barn, "BarnRoofL", Vector3(-2.9, 5.15, 0.0), Vector3(6.6, 0.22, 13.4), mat_roof, false)
	roof_l.rotation_degrees.z = 24.0
	var roof_r: MeshInstance3D = ChapterHelpers.spawn_box(barn, "BarnRoofR", Vector3(2.9, 5.15, 0.0), Vector3(6.6, 0.22, 13.4), mat_roof, false)
	roof_r.rotation_degrees.z = -24.0
	_spawn_signboard(barn, "BarnSign", Vector3(0.0, 3.45, 6.12), "LOS PENGERINGAN TEMBAKAU\nDUKUH SELA", 0.0)

	# Rak pengering tembakau & tirai karung goni di dalam gudang
	for r_i: int in range(3):
		var r_z: float = -3.4 + float(r_i) * 3.0
		ChapterHelpers.spawn_box(barn, "RackL_%d" % r_i, Vector3(-3.1, 1.9, r_z), Vector3(2.4, 0.14, 0.14), mat_bamboo, false)
		ChapterHelpers.spawn_box(barn, "RackClothL_%d" % r_i, Vector3(-3.1, 1.35, r_z), Vector3(1.9, 0.95, 0.06), mat_canvas, false)
		ChapterHelpers.spawn_box(barn, "RackR_%d" % r_i, Vector3(3.1, 1.9, r_z), Vector3(2.4, 0.14, 0.14), mat_bamboo, false)
		ChapterHelpers.spawn_box(barn, "RackClothR_%d" % r_i, Vector3(3.1, 1.35, r_z), Vector3(1.9, 0.95, 0.06), mat_canvas, false)

	# Prop interior gudang: meja bambu, kursi rotan, tas lapangan, lentera, berkas (GLB PBR)
	ChapterHelpers.spawn_glb(barn, "BarnTable", "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(0.0, 0.34, -3.2), Vector3.ZERO, Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(barn, "BarnChair", "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(-1.4, 0.34, -2.5), Vector3(0.0, 42.0, 0.0), Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(barn, "BarnChairR", "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(1.5, 0.34, -2.2), Vector3(0.0, -35.0, 0.0), Vector3(1.02, 1.02, 1.02))
	ChapterHelpers.spawn_glb(barn, "BarnLogbook", "res://assets/models/darma_logbook.glb", Vector3(-0.45, 1.05, -3.1), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(barn, "BarnMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(0.45, 1.05, -3.0), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(1.3, 0.34, -3.8), Vector3(0.0, -28.0, 0.0), Vector3(1.08, 1.08, 1.08))
	ChapterHelpers.spawn_glb(barn, "BarnMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-3.6, 0.34, -4.6), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnKettle", "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(2.2, 0.34, -4.5), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-3.2, 0.34, 4.2), Vector3(0.0, 36.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(3.8, 0.34, 3.8), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(barn, "BarnOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-3.8, 0.34, 1.8), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(-4.95, 2.0, 0.0), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(barn, "BarnKentongan", "res://assets/models/props_ch3/ch3_wooden_kentongan.glb", Vector3(4.75, 1.9, 4.5), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(barn, "BarnTalisman", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(0.0, 2.95, 5.72), Vector3.ZERO, Vector3(1.2, 1.2, 1.2))
	ChapterHelpers.spawn_glb(barn, "BarnLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 3.15, -2.0), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	var l_barn: OmniLight3D = ChapterHelpers.spawn_local_light(barn, "BarnWarmLight", Vector3(0.0, 2.85, -2.0), Color(1.0, 0.58, 0.24), 1.65, 15.0)
	lanterns.append(l_barn)

	# 4. INTERACTABLE UTAMA SUB-ZONA 3A: Catatan Pengungsi Warga + Peti Suplai
	ChapterHelpers.spawn_glb(barn, "RefugeeFolder", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.0, 1.05, -3.2), Vector3(0.0, 18.0, 0.0), Vector3(1.12, 1.12, 1.12))
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3LadangLogPengungsi",
		"Baca Catatan Pengungsi Ladang Tembakau",
		"ch3_ladang_log_pengungsi",
		Vector3(0.0, barn_y + 1.15, -31.2),
		Vector3(1.6, 1.4, 1.6),
		null,
		true,
		false
	)
	var cr_y: float = TerrainBuilder.height_at(3.4, -31.5, false)
	ChapterHelpers.spawn_glb(root, "LadangSupplyCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(3.4, barn_y + 0.34, -31.5), Vector3(0.0, -24.0, 0.0), Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3LadangSupplyCrateObj",
		"Periksa Peti Logistik Ladang (Suplai Darurat)",
		"ch3_ladang_supply_crate",
		Vector3(3.4, cr_y + 0.9, -31.5),
		Vector3(1.5, 1.2, 1.5),
		null,
		true,
		false
	)

	# Variasi prop luar ladang tembakau (GLB PBR)
	ChapterHelpers.spawn_glb(root, "LadangBicycle", "res://assets/models/props_ch3/ch3_abandoned_bicycle.glb", Vector3(6.4, TerrainBuilder.height_at(6.4, 32.0, false), 32.0), Vector3(0.0, -42.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "LadangBucket", "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3(-6.4, TerrainBuilder.height_at(-6.4, 16.0, false), 16.0), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "LadangFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(8.4, TerrainBuilder.height_at(8.4, -2.0, false), -2.0), Vector3(0.0, 58.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "LadangBoulder", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-8.8, TerrainBuilder.height_at(-8.8, -16.0, false), -16.0), Vector3(0.0, 30.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "LadangStump", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(8.6, TerrainBuilder.height_at(8.6, -22.0, false), -22.0), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.15)
	# Pickup survival opsional di ladang
	ChapterHelpers.spawn_survival_pickup(root, "Ch3LadangBerry", Vector3(-6.2, TerrainBuilder.height_at(-6.2, 14.5, false), 14.5), "berry", "Ambil Buah Berry Tepi Ladang", 0.4)
	ChapterHelpers.spawn_survival_pickup(root, "Ch3LadangHerb", Vector3(6.8, TerrainBuilder.height_at(6.8, -14.0, false), -14.0), "herb", "Ambil Daun Herbal Ladang", -0.6)

	ChapterHelpers.apply_prop_cull(barn, 58.0, 1.4, 26.0)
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
