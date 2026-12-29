class_name Ch4GerbongBuilder
extends RefCounted

# Sub-Zona 4A (Bab 4 - Stasiun Loko Tua): Jalur Rel Mati & Deretan Gerbong Kayu (Timur)
# Area rel panjang berkabut dengan 3 gerbong kayu berkarat, manifest 1966, dan peti suplai.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch4JalurGerbongTimur"
	parent.add_child(root)

	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_carriage_wood.png",
		"res://assets/textures/wood_teak.png",
		Color(0.84, 0.78, 0.72), 0.90, 0.0, Vector3(2.2, 2.2, 2.2), true
	)
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_loco_iron_oil.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.76, 0.72, 0.68), 0.72, 0.55, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_rail: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_rusty_rail.png",
		"res://assets/textures/rusted_metal.png",
		Color(0.74, 0.66, 0.58), 0.68, 0.62, Vector3(1.5, 1.5, 1.5), true
	)
	var mat_brick: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_brick_aged.jpg",
		"res://assets/textures/weathered_wall.png",
		Color(0.80, 0.74, 0.68), 0.92, 0.0, Vector3(2.2, 2.2, 2.2), true
	)
	var mat_manifest: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_manifest_1966.png",
		"res://assets/textures/ch4_depot_schedule_board.png",
		Color.WHITE, 0.85, 0.0, Vector3.ONE, false
	)

	# 1. GERBANG KEMBALI KE DEPO STASIUN LOKO TUA (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "GerbangKembaliDepo"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PostL", Vector3(-2.8, 1.8, 0.0), Vector3(0.38, 3.6, 0.38), mat_iron, true)
	ChapterHelpers.spawn_box(gate, "PostR", Vector3(2.8, 1.8, 0.0), Vector3(0.38, 3.6, 0.38), mat_iron, true)
	ChapterHelpers.spawn_box(gate, "Beam", Vector3(0.0, 3.5, 0.0), Vector3(6.2, 0.34, 0.38), mat_wood, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 3.5, -0.26), "JALAN KEMBALI\nDEPO STASIUN LOKO TUA", 180.0)
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-2.45, 2.6, -0.35), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	ChapterHelpers.spawn_local_light(gate, "GateLight", Vector3(-2.45, 2.4, -0.5), Color(1.0, 0.62, 0.28), 1.45, 14.0)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4ReturnHubFromGerbong",
		"Kembali ke Depo Stasiun Loko Tua",
		"ch4_return_hub_from_gerbong",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. REL LORI MATI & BANTALAN KAYU SEPANJANG JALUR (z = +56 ke -42)
	var rail_root: Node3D = Node3D.new()
	rail_root.name = "RelMatiTimur"
	root.add_child(rail_root)
	for zi: int in range(32):
		var rz: float = 54.0 - float(zi) * 3.0
		var ry: float = TerrainBuilder.height_at(0.0, rz, false)
		ChapterHelpers.spawn_box(rail_root, "Sleeper_%d" % zi, Vector3(0.0, ry + 0.06, rz), Vector3(2.6, 0.12, 0.32), mat_wood, false)
	for seg: int in range(10):
		var sz: float = 49.0 - float(seg) * 9.6
		var sy: float = TerrainBuilder.height_at(0.0, sz, false)
		ChapterHelpers.spawn_box(rail_root, "RailL_%d" % seg, Vector3(-0.78, sy + 0.16, sz), Vector3(0.11, 0.14, 9.65), mat_rail, false)
		ChapterHelpers.spawn_box(rail_root, "RailR_%d" % seg, Vector3(0.78, sy + 0.16, sz), Vector3(0.11, 0.14, 9.65), mat_rail, false)

	# Penahan ujung rel + tiang sinyal tua
	var buf_y: float = TerrainBuilder.height_at(0.0, -43.5, false)
	ChapterHelpers.spawn_glb(root, "RailBufferEnd", "res://assets/models/props_ch4/ch4_rail_buffer_stop.glb", Vector3(0.0, buf_y, -43.5), Vector3(0.0, 180.0, 0.0), Vector3(1.15, 1.15, 1.15))
	var sig_y: float = TerrainBuilder.height_at(4.8, 16.0, false)
	ChapterHelpers.spawn_glb(root, "SignalPostMid", "res://assets/models/props_ch4/ch4_railway_signal_post.glb", Vector3(4.8, sig_y, 16.0), Vector3(0.0, -24.0, 0.0), Vector3(1.1, 1.1, 1.1))

	# 3. TIGA GERBONG KAYU TUA BERKARAT (PBR kayu + besi oli, gerbong ujung walk-in)
	var car_configs: Array[Dictionary] = [
		{"name": "GerbongKayu_1", "x": -6.2, "z": 28.0, "rot": 6.0, "walkin": false},
		{"name": "GerbongKayu_2", "x": 6.5, "z": 2.0, "rot": -5.0, "walkin": false},
		{"name": "GerbongUjung_04", "x": 0.0, "z": -30.0, "rot": 0.0, "walkin": true},
	]
	for cfg: Dictionary in car_configs:
		var cx: float = float(cfg["x"])
		var cz: float = float(cfg["z"])
		var cy: float = TerrainBuilder.height_at(cx, cz, false)
		var car: Node3D = Node3D.new()
		car.name = str(cfg["name"])
		car.position = Vector3(cx, cy, cz)
		car.rotation_degrees.y = float(cfg["rot"])
		root.add_child(car)
		# Sasis besi oli + bodi kayu gerbong
		ChapterHelpers.spawn_box(car, "Chassis", Vector3(0.0, 0.45, 0.0), Vector3(3.4, 0.55, 10.6), mat_iron, true)
		if bool(cfg["walkin"]):
			# Gerbong walk-in terbuka di sisi selatan (+5.1)
			ChapterHelpers.spawn_box(car, "Floor", Vector3(0.0, 0.78, 0.0), Vector3(3.2, 0.14, 10.2), mat_wood, true)
			ChapterHelpers.spawn_box(car, "WallL", Vector3(-1.55, 2.05, 0.0), Vector3(0.18, 2.5, 10.2), mat_wood, true)
			ChapterHelpers.spawn_box(car, "WallR", Vector3(1.55, 2.05, 0.0), Vector3(0.18, 2.5, 10.2), mat_wood, true)
			ChapterHelpers.spawn_box(car, "WallBack", Vector3(0.0, 2.05, -5.0), Vector3(3.2, 2.5, 0.18), mat_wood, true)
			ChapterHelpers.spawn_box(car, "Roof", Vector3(0.0, 3.38, 0.0), Vector3(3.6, 0.22, 10.8), mat_iron, false)
			# Tangga naik kayu dari rel ke lantai gerbong
			ChapterHelpers.spawn_box(car, "Step1", Vector3(0.0, 0.28, 5.55), Vector3(2.0, 0.28, 0.7), mat_wood, true)
			ChapterHelpers.spawn_box(car, "Step2", Vector3(0.0, 0.54, 5.15), Vector3(2.0, 0.28, 0.7), mat_wood, true)
			# Papan Manifest 1966 menempel di dinding belakang + prop interior gerbong (GLB PBR)
			ChapterHelpers.spawn_box(car, "ManifestBoard", Vector3(0.0, 1.95, -4.85), Vector3(1.4, 1.0, 0.06), mat_manifest, false)
			ChapterHelpers.spawn_glb(car, "CarLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 2.95, -2.2), Vector3.ZERO, Vector3(1.05, 1.05, 1.05))
			ChapterHelpers.spawn_glb(car, "CarCrateL", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-0.95, 0.85, -3.5), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 0.92)
			ChapterHelpers.spawn_glb(car, "CarLogbook", "res://assets/models/darma_logbook.glb", Vector3(-0.95, 1.52, -3.5), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.1)
			ChapterHelpers.spawn_glb(car, "CarMealCrateR", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(0.95, 0.85, -3.2), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 0.92)
			ChapterHelpers.spawn_glb(car, "CarFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.95, 1.52, -3.2), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 1.0)
			ChapterHelpers.spawn_glb(car, "CarFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-0.95, 0.85, 1.4), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.0)
			ChapterHelpers.spawn_glb(car, "CarBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(1.0, 0.85, 2.2), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.05)
			ChapterHelpers.spawn_glb(car, "CarJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(-1.05, 0.85, 3.4), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
			ChapterHelpers.spawn_local_light(car, "CarWarmLight", Vector3(0.0, 2.6, -2.2), Color(1.0, 0.58, 0.24), 1.65, 14.0)
			_spawn_signboard(car, "CarNo", Vector3(0.0, 3.0, 5.18), "GERBONG KAYU NO. 04\nANGKUTAN 1966", 0.0)
		else:
			ChapterHelpers.spawn_box(car, "Body", Vector3(0.0, 2.05, 0.0), Vector3(3.3, 2.6, 10.2), mat_wood, true)
			ChapterHelpers.spawn_box(car, "Roof", Vector3(0.0, 3.42, 0.0), Vector3(3.5, 0.22, 10.6), mat_iron, false)

	# Prop suasana: drum oli berkarat, peti kayu, fondasi bata penopang rel
	var d1_y: float = TerrainBuilder.height_at(4.5, 22.0, false)
	ChapterHelpers.spawn_glb(root, "OilDrums1", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(4.5, d1_y, 22.0), Vector3(0.0, 28.0, 0.0), Vector3(1.08, 1.08, 1.08))
	var d2_y: float = TerrainBuilder.height_at(-5.2, -14.0, false)
	ChapterHelpers.spawn_glb(root, "OilDrums2", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-5.2, d2_y, -14.0), Vector3(0.0, -35.0, 0.0), Vector3(1.08, 1.08, 1.08))
	var pl_y: float = TerrainBuilder.height_at(-4.5, -26.0, false)
	ChapterHelpers.spawn_box(root, "BrickPlatform", Vector3(-4.8, pl_y + 0.35, -26.0), Vector3(3.4, 0.7, 8.2), mat_brick, true)

	# 4. INTERACTABLES SUB-ZONA 4A: Manifest 1966 + Peti Suplai Gerbong
	var end_y: float = TerrainBuilder.height_at(0.0, -33.5, false)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4GerbongManifestLog",
		"Periksa Manifest Pengangkutan Kayu 1966 di Gerbong Ujung",
		"ch4_gerbong_manifest_log",
		Vector3(0.0, end_y + 1.55, -33.6),
		Vector3(1.8, 1.5, 1.6),
		null,
		true,
		false
	)
	var cr_y: float = TerrainBuilder.height_at(-4.8, -26.0, false)
	ChapterHelpers.spawn_glb(root, "GerbongCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-4.8, cr_y + 0.72, -26.0), Vector3(0.0, 15.0, 0.0), Vector3(1.08, 1.08, 1.08))
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4GerbongSupplyDrum",
		"Ambil Baterai & Ransum di Peti Peron Gerbong",
		"ch4_gerbong_supply_drum",
		Vector3(-4.8, cr_y + 1.25, -26.0),
		Vector3(1.5, 1.2, 1.5),
		null,
		true,
		false
	)

	# Variasi prop kargo rel & alam tepi jalur mati (GLB PBR)
	ChapterHelpers.spawn_glb(root, "GerbongCarriageFrame", "res://assets/models/ch4/ch4_carriage_frame.glb", Vector3(6.8, TerrainBuilder.height_at(6.8, -18.0, false), -18.0), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 0.92)
	ChapterHelpers.spawn_glb(root, "GerbongTimberLorry", "res://assets/models/ch4/ch4_timber_lorry.glb", Vector3(-6.8, TerrainBuilder.height_at(-6.8, -4.0, false), -4.0), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(root, "GerbongRailLever", "res://assets/models/ch4/ch4_rail_lever_base.glb", Vector3(3.2, TerrainBuilder.height_at(3.2, 14.0, false), 14.0), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "GerbongShovel", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(-3.8, TerrainBuilder.height_at(-3.8, -22.5, false), -22.5), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "GerbongToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-5.4, TerrainBuilder.height_at(-5.4, -10.5, false), -10.5), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(root, "GerbongMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-5.0, TerrainBuilder.height_at(-5.0, -28.0, false), -28.0), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "GerbongFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(7.4, TerrainBuilder.height_at(7.4, 14.0, false), 14.0), Vector3(0.0, 62.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "GerbongStump", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(7.8, TerrainBuilder.height_at(7.8, 26.0, false), 26.0), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(root, "GerbongBoulder", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-8.0, TerrainBuilder.height_at(-8.0, 8.0, false), 8.0), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_survival_pickup(root, "Ch4GerbongBerry", Vector3(5.6, TerrainBuilder.height_at(5.6, -12.0, false), -12.0), "berry", "Ambil Buah Berry Tepi Rel", 0.3)
	ChapterHelpers.apply_prop_cull(root, 62.0, 1.2, 30.0)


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
