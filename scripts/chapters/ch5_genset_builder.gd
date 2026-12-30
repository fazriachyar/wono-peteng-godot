class_name Ch5GensetBuilder
extends RefCounted

# Sub-Zona 5A (Bab 5 - Pos Induk Kehutanan): Rumah Genset & Gardu Listrik Lama (Akses Timur)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch5GensetSubZone"
	parent.add_child(root)

	var mat_plaster: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch5_office_plaster_80s.jpg", "res://assets/textures/ch5_office_plaster_80s.jpg", Color(0.84, 0.82, 0.78), 0.90, 0.0, Vector3(2.2, 2.2, 2.2), false, "res://assets/textures/ch5_office_plaster_80s_normal.png", "res://assets/textures/ch5_office_plaster_80s_normal.png")
	var mat_brick: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_depot_brick_aged.jpg", "res://assets/textures/ch4_depot_brick_aged.jpg", Color(0.76, 0.72, 0.68), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch4_depot_brick_aged_normal.png", "res://assets/textures/ch4_depot_brick_aged_normal.png")
	var mat_concrete: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch2b_concrete_pillar.png", "res://assets/textures/ch2b_concrete_pillar.png", Color(0.74, 0.74, 0.72), 0.90, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch2b_concrete_pillar_normal.png", "res://assets/textures/ch2b_concrete_pillar_normal.png")
	var mat_tile: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch5_ceramic_tile_80s.jpg", "res://assets/textures/ch5_ceramic_tile_80s.jpg", Color(0.78, 0.76, 0.72), 0.84, 0.0, Vector3(3.0, 3.0, 3.0), false, "res://assets/textures/ch5_ceramic_tile_80s_normal.png", "res://assets/textures/ch5_ceramic_tile_80s_normal.png")
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_iron_oil.jpg", "res://assets/textures/ch4_loco_iron_oil.jpg", Color(0.54, 0.50, 0.46), 0.72, 0.48, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/ch4_loco_iron_oil_normal.png", "res://assets/textures/ch4_loco_iron_oil_normal.png")
	var mat_breaker: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch5_breaker_panel.png", "res://assets/textures/ch5_breaker_panel.png", Color(0.86, 0.86, 0.84), 0.65, 0.25, Vector3(1.0, 1.0, 1.0), false)
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/bridge_wood_planks.png", "res://assets/textures/bridge_wood_planks.png", Color(0.72, 0.68, 0.62), 0.90, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_normal.png")

	# 1. Gerbang Kembali ke Kompleks Pos Induk Kehutanan di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch5GensetReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PillarL", Vector3(-2.1, 1.65, 0.0), Vector3(0.36, 3.3, 0.36), mat_concrete, true)
	ChapterHelpers.spawn_box(ret_gate, "PillarR", Vector3(2.1, 1.65, 0.0), Vector3(0.36, 3.3, 0.36), mat_concrete, true)
	ChapterHelpers.spawn_box(ret_gate, "Header", Vector3(0.0, 3.35, 0.0), Vector3(4.8, 0.32, 0.42), mat_brick, false)
	ChapterHelpers.spawn_box(ret_gate, "SignPlank", Vector3(0.0, 2.88, -0.22), Vector3(2.9, 0.42, 0.08), mat_iron, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.75, -0.55)
	l_ret.light_color = Color(1.0, 0.66, 0.32)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch5_return_hub_from_genset", "Kembali ke Kompleks Pos Induk Kehutanan", "ch5_return_hub_from_genset", Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))

	# 2. Jalur beton pemeliharaan & tiang kabel listrik sepanjang koridor (z = 50..-14)
	for zi in range(-14, 52, 8):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "Slab_%d" % zi, Vector3(0.0, py + 0.04, zf), Vector3(3.4, 0.10, 6.2), mat_concrete, false)
		if zi % 16 == 0:
			var pole_x: float = -4.2 if (zi % 32 == 0) else 4.2
			var pole_y: float = TerrainBuilder.height_at(pole_x, zf, false)
			ChapterHelpers.spawn_box(root, "PowerPole_%d" % zi, Vector3(pole_x, pole_y + 2.8, zf), Vector3(0.24, 5.6, 0.24), mat_iron, true)
			ChapterHelpers.spawn_box(root, "CrossArm_%d" % zi, Vector3(pole_x, pole_y + 5.1, zf), Vector3(1.6, 0.14, 0.14), mat_iron, false)

	# 3. Gardu Trafo Terbuka di sisi barat jalur (x = -7.5, z = 12.0)
	var ty: float = TerrainBuilder.height_at(-7.5, 12.0, false)
	var trafo: Node3D = Node3D.new()
	trafo.name = "GarduTrafoLama"
	trafo.position = Vector3(-7.5, ty, 12.0)
	root.add_child(trafo)
	ChapterHelpers.spawn_box(trafo, "Pad", Vector3(0.0, 0.15, 0.0), Vector3(4.6, 0.30, 4.2), mat_concrete, true)
	ChapterHelpers.spawn_box(trafo, "TrafoBody", Vector3(0.0, 1.35, 0.0), Vector3(2.2, 2.1, 1.8), mat_iron, true)
	ChapterHelpers.spawn_box(trafo, "BreakerFace", Vector3(1.12, 1.45, 0.0), Vector3(0.08, 1.1, 0.9), mat_breaker, false)
	ChapterHelpers.spawn_box(trafo, "FenceN", Vector3(0.0, 1.1, -2.0), Vector3(4.4, 2.0, 0.14), mat_iron, true)
	ChapterHelpers.spawn_box(trafo, "FenceS", Vector3(0.0, 1.1, 2.0), Vector3(4.4, 2.0, 0.14), mat_iron, true)
	ChapterHelpers.apply_prop_cull(trafo, 60.0, 1.2, 34.0)

	# 4. Bangunan Utama: Rumah Genset Pos Induk di z = -30
	var by: float = TerrainBuilder.height_at(0.0, -30.0, false)
	var bldg: Node3D = Node3D.new()
	bldg.name = "RumahGensetUtama"
	bldg.position = Vector3(0.0, by, -30.0)
	root.add_child(bldg)

	# Lantai keramik 80-an & pondasi beton
	ChapterHelpers.spawn_box(bldg, "FloorSlab", Vector3(0.0, 0.12, 0.0), Vector3(13.6, 0.24, 10.6), mat_concrete, true)
	ChapterHelpers.spawn_box(bldg, "TileFloor", Vector3(0.0, 0.26, 0.0), Vector3(12.8, 0.06, 9.8), mat_tile, false)

	# Dinding bata & plester dengan bukaan pintu lebar di selatan (z = +4.9)
	# Bukaan pintu servis belakang utara pada WallNorth (x = +2.6)
	ChapterHelpers.spawn_box(bldg, "WallNorthL", Vector3(-2.4, 2.25, -4.9), Vector3(8.4, 4.2, 0.32), mat_plaster, true)
	ChapterHelpers.spawn_box(bldg, "WallNorthR", Vector3(5.0, 2.25, -4.9), Vector3(3.2, 4.2, 0.32), mat_plaster, true)
	ChapterHelpers.spawn_box(bldg, "WallNorthHeader", Vector3(2.6, 3.65, -4.9), Vector3(1.8, 1.4, 0.34), mat_concrete, false)
	# Barikade Pintu Utama Selatan Rumah Genset (ala RE4)
	var bar_grp_5: Node3D = Node3D.new()
	bar_grp_5.name = "BarricadeGroup_ch5_genset"
	bldg.add_child(bar_grp_5)
	var bar_vis_5: bool = bool(QuestManager.subzone_barricades.get("ch5_genset", false))
	var bar_b1_5: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_5, "PlankHi", Vector3(0.0, 1.65, 4.75), Vector3(3.4, 0.28, 0.22), mat_iron, true)
	var bar_b2_5: MeshInstance3D = ChapterHelpers.spawn_box(bar_grp_5, "PlankLo", Vector3(0.0, 0.95, 4.75), Vector3(3.4, 0.28, 0.22), mat_wood, true)
	bar_grp_5.visible = bar_vis_5
	for b_m: MeshInstance3D in [bar_b1_5, bar_b2_5]:
		for ch: Node in b_m.get_children():
			if ch is StaticBody3D:
				for cs: Node in ch.get_children():
					if cs is CollisionShape3D:
						(cs as CollisionShape3D).disabled = not bar_vis_5
	ChapterHelpers.spawn_interactable(bldg, "Ch5GensetBarricadeObj", "Pasang Barikade Pintu Rumah Genset", "sub_barricade_ch5_genset", Vector3(0.0, 1.30, 4.25), Vector3(2.6, 1.8, 1.4), null, false, false)
	ChapterHelpers.spawn_interactable(bldg, "Ch5GensetEscapeObj", "Kabur Lewat Pintu Servis Belakang", "sub_escape_ch5_genset", Vector3(2.6, 1.30, -4.35), Vector3(1.8, 1.9, 1.3), null, false, false)
	ChapterHelpers.spawn_box(bldg, "WallWest", Vector3(-6.45, 2.25, 0.0), Vector3(0.32, 4.2, 10.0), mat_brick, true)
	ChapterHelpers.spawn_box(bldg, "WallEast", Vector3(6.45, 2.25, 0.0), Vector3(0.32, 4.2, 10.0), mat_brick, true)
	ChapterHelpers.spawn_box(bldg, "WallSouthL", Vector3(-4.1, 2.25, 4.9), Vector3(5.0, 4.2, 0.32), mat_plaster, true)
	ChapterHelpers.spawn_box(bldg, "WallSouthR", Vector3(4.1, 2.25, 4.9), Vector3(5.0, 4.2, 0.32), mat_plaster, true)
	ChapterHelpers.spawn_box(bldg, "DoorLintel", Vector3(0.0, 3.65, 4.9), Vector3(3.4, 1.4, 0.34), mat_concrete, false)
	# Atap dak beton & balok kayu penopang
	ChapterHelpers.spawn_box(bldg, "RoofSlab", Vector3(0.0, 4.48, 0.0), Vector3(14.2, 0.34, 11.2), mat_concrete, true)
	ChapterHelpers.spawn_box(bldg, "RoofFascia", Vector3(0.0, 4.30, 5.55), Vector3(14.3, 0.24, 0.14), mat_wood, false)

	# Jendela berteralis GLB
	ChapterHelpers.spawn_glb(bldg, "GrateL", "res://assets/models/ch5/ch5_window_grate.glb", Vector3(-4.0, 2.2, 5.08), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "GrateR", "res://assets/models/ch5/ch5_window_grate.glb", Vector3(4.0, 2.2, 5.08), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)

	# Unit Genset utama & deretan jeriken solar
	ChapterHelpers.spawn_glb(bldg, "GensetUnitA", "res://assets/models/genset.glb", Vector3(-3.2, 0.28, -1.6), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(bldg, "GensetUnitB", "res://assets/models/genset.glb", Vector3(2.8, 0.28, -1.8), Vector3(0.0, -10.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bldg, "Jerrycan1", "res://assets/models/fuel_jerrycan.glb", Vector3(-5.1, 0.28, 2.2), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(bldg, "Jerrycan2", "res://assets/models/fuel_jerrycan.glb", Vector3(-4.4, 0.28, 2.7), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(bldg, "BreakerCabinet", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(5.2, 0.28, -3.4), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_box(bldg, "MainBreakerBoard", Vector3(0.0, 2.05, -4.70), Vector3(2.6, 1.4, 0.14), mat_breaker, false)

	# Lampu neon plafon & prop interior bengkel genset 1980-an (GLB PBR)
	ChapterHelpers.spawn_glb(bldg, "NeonGensetL", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(-2.8, 4.22, 0.0), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "NeonGensetR", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(2.8, 4.22, 0.0), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "GensetOilDrums", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-5.2, 0.28, -3.5), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(bldg, "GensetToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(5.1, 0.28, 3.6), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "GensetShovel", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(-5.9, 0.28, 0.4), Vector3(0.0, 82.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "GensetNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(6.22, 2.0, -0.5), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "GensetFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-3.2, 0.28, 3.6), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.0)

	# Meja teknisi + Buku Catatan Beban Listrik 1996 (Interactable #1)
	ChapterHelpers.spawn_glb(bldg, "TechDesk", "res://assets/models/ch5/ch5_meeting_table.glb", Vector3(0.2, 0.28, 1.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 0.92)
	ChapterHelpers.spawn_glb(bldg, "TechChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(0.2, 0.28, 2.45), Vector3(0.0, 175.0, 0.0), Vector3.ONE * 0.98)
	ChapterHelpers.spawn_glb(bldg, "WiringLogBook", "res://assets/models/darma_logbook.glb", Vector3(0.2, 1.08, 1.4), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bldg, "TechCoffeeMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(0.72, 1.08, 1.18), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bldg, "TechFolderStack", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-0.36, 1.08, 1.28), Vector3(0.0, 8.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(bldg, "TechLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(0.68, 1.08, 1.62), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_interactable(bldg, "Int_ch5_genset_wiring_log", "Periksa Buku Catatan Beban Listrik 1996", "ch5_genset_wiring_log", Vector3(0.2, 1.15, 1.4), Vector3(1.8, 1.4, 1.6))

	# Meja kerja teknisi & paket baterai cadangan (Interactable #2)
	ChapterHelpers.spawn_glb(bldg, "SupplyWorkbench", "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(4.8, 0.28, 2.2), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(bldg, "SpareBatteryPack", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(4.8, 1.14, 2.2), Vector3(0.0, 25.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_interactable(bldg, "Int_ch5_genset_battery_pack", "Ambil Paket Baterai Cadangan Teknisi", "ch5_genset_battery_pack", Vector3(4.8, 1.35, 2.2), Vector3(1.8, 1.6, 1.6))

	# Lampu darurat hangat di dalam rumah genset (GLES3 friendly, 1 light)
	var l_indoor: OmniLight3D = OmniLight3D.new()
	l_indoor.position = Vector3(0.0, 3.65, 0.0)
	l_indoor.light_color = Color(1.0, 0.68, 0.34)
	l_indoor.light_energy = 1.65
	l_indoor.omni_range = 12.0
	l_indoor.shadow_enabled = false
	bldg.add_child(l_indoor)

	ChapterHelpers.apply_prop_cull(bldg, 62.0, 1.5, 26.0)
