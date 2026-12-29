class_name Ch5MenaraRadioBuilder
extends RefCounted

# Sub-Zona 5B (Bab 5 - Pos Induk Kehutanan): Menara Pemancar Radio & Gudang Logistik (Akses Barat)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch5MenaraRadioSubZone"
	parent.add_child(root)

	var mat_wall: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch5_office_wall.png", "res://assets/textures/ch5_office_wall.png", Color(0.84, 0.82, 0.78), 0.88, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch5_office_wall_normal.png", "res://assets/textures/ch5_office_wall_normal.png")
	var mat_floor: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch5_tile_floor.png", "res://assets/textures/ch5_tile_floor.png", Color(0.76, 0.76, 0.74), 0.84, 0.0, Vector3(3.0, 3.0, 3.0), false, "res://assets/textures/ch5_tile_floor_normal.png", "res://assets/textures/ch5_tile_floor_normal.png")
	var mat_concrete: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch2b_concrete_pillar.png", "res://assets/textures/ch2b_concrete_pillar.png", Color(0.72, 0.72, 0.70), 0.90, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch2b_concrete_pillar_normal.png", "res://assets/textures/ch2b_concrete_pillar_normal.png")
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_iron_oil.jpg", "res://assets/textures/ch4_loco_iron_oil.jpg", Color(0.56, 0.50, 0.44), 0.72, 0.50, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/ch4_loco_iron_oil_normal.png", "res://assets/textures/ch4_loco_iron_oil_normal.png")
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/bridge_wood_planks.png", "res://assets/textures/bridge_wood_planks.png", Color(0.74, 0.68, 0.62), 0.90, 0.0, Vector3(1.6, 1.6, 1.6), false, "res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_normal.png")

	# 1. Gerbang Kembali ke Kompleks Pos Induk Kehutanan di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch5RadioReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PillarL", Vector3(-2.1, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_iron, true)
	ChapterHelpers.spawn_box(ret_gate, "PillarR", Vector3(2.1, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_iron, true)
	ChapterHelpers.spawn_box(ret_gate, "Header", Vector3(0.0, 3.35, 0.0), Vector3(4.8, 0.30, 0.38), mat_wood, false)
	ChapterHelpers.spawn_box(ret_gate, "SignPlank", Vector3(0.0, 2.86, -0.20), Vector3(2.9, 0.42, 0.08), mat_concrete, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.75, -0.55)
	l_ret.light_color = Color(1.0, 0.64, 0.30)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch5_return_hub_from_radio", "Kembali ke Kompleks Pos Induk Kehutanan", "ch5_return_hub_from_radio", Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))

	# 2. Anak tangga & jalur semen menanjak menuju bukit pemancar (z = 48..-12)
	for zi in range(-12, 50, 6):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "StepSlab_%d" % zi, Vector3(0.0, py + 0.05, zf), Vector3(3.2, 0.12, 4.4), mat_concrete, false)
		if zi % 12 == 0:
			ChapterHelpers.spawn_box(root, "RailPostL_%d" % zi, Vector3(-2.1, py + 0.65, zf), Vector3(0.14, 1.3, 0.14), mat_wood, true)
			ChapterHelpers.spawn_box(root, "RailPostR_%d" % zi, Vector3(2.1, py + 0.65, zf), Vector3(0.14, 1.3, 0.14), mat_wood, true)

	# 3. Menara Pemancar Radio Baja (4 kaki penopang + palang silang + lampu suar merah hangat) di x = +7.5, z = -26.0
	var my: float = TerrainBuilder.height_at(7.5, -26.0, false)
	var tower: Node3D = Node3D.new()
	tower.name = "MenaraPemancarRadio"
	tower.position = Vector3(7.5, my, -26.0)
	root.add_child(tower)
	ChapterHelpers.spawn_box(tower, "TowerPad", Vector3(0.0, 0.25, 0.0), Vector3(5.6, 0.50, 5.6), mat_concrete, true)
	var legs: Array[Vector2] = [Vector2(-1.8, -1.8), Vector2(1.8, -1.8), Vector2(-1.8, 1.8), Vector2(1.8, 1.8)]
	for li: int in range(legs.size()):
		var lp: Vector2 = legs[li]
		ChapterHelpers.spawn_box(tower, "LegLower_%d" % li, Vector3(lp.x, 4.5, lp.y), Vector3(0.24, 9.0, 0.24), mat_iron, true)
		ChapterHelpers.spawn_box(tower, "LegUpper_%d" % li, Vector3(lp.x * 0.55, 12.5, lp.y * 0.55), Vector3(0.18, 8.0, 0.18), mat_iron, false)
	for bh: float in [3.2, 6.4, 9.6, 13.0, 16.0]:
		var span: float = 3.8 if bh < 9.0 else 2.2
		ChapterHelpers.spawn_box(tower, "RingN_%d" % int(bh), Vector3(0.0, bh, -span * 0.5), Vector3(span, 0.14, 0.14), mat_iron, false)
		ChapterHelpers.spawn_box(tower, "RingS_%d" % int(bh), Vector3(0.0, bh, span * 0.5), Vector3(span, 0.14, 0.14), mat_iron, false)
		ChapterHelpers.spawn_box(tower, "RingW_%d" % int(bh), Vector3(-span * 0.5, bh, 0.0), Vector3(0.14, 0.14, span), mat_iron, false)
		ChapterHelpers.spawn_box(tower, "RingE_%d" % int(bh), Vector3(span * 0.5, bh, 0.0), Vector3(0.14, 0.14, span), mat_iron, false)
	ChapterHelpers.spawn_box(tower, "AntennaMast", Vector3(0.0, 19.0, 0.0), Vector3(0.14, 5.2, 0.14), mat_iron, false)
	var l_beacon: OmniLight3D = OmniLight3D.new()
	l_beacon.position = Vector3(0.0, 21.4, 0.0)
	l_beacon.light_color = Color(1.0, 0.34, 0.18)
	l_beacon.light_energy = 1.8
	l_beacon.omni_range = 14.0
	l_beacon.shadow_enabled = false
	tower.add_child(l_beacon)
	ChapterHelpers.apply_prop_cull(tower, 85.0, 1.4, 42.0)

	# 4. Pos Operator Radio & Gudang Logistik di x = -1.5, z = -30.0
	var ry: float = TerrainBuilder.height_at(-1.5, -30.0, false)
	var cabin: Node3D = Node3D.new()
	cabin.name = "PosOperatorRadio"
	cabin.position = Vector3(-1.5, ry, -30.0)
	root.add_child(cabin)

	ChapterHelpers.spawn_box(cabin, "FloorBase", Vector3(0.0, 0.14, 0.0), Vector3(11.4, 0.28, 9.4), mat_concrete, true)
	ChapterHelpers.spawn_box(cabin, "TileTop", Vector3(0.0, 0.30, 0.0), Vector3(10.6, 0.06, 8.6), mat_floor, false)
	ChapterHelpers.spawn_box(cabin, "WallN", Vector3(0.0, 2.15, -4.3), Vector3(10.8, 3.8, 0.30), mat_wall, true)
	ChapterHelpers.spawn_box(cabin, "WallW", Vector3(-5.25, 2.15, 0.0), Vector3(0.30, 3.8, 8.8), mat_wall, true)
	ChapterHelpers.spawn_box(cabin, "WallE", Vector3(5.25, 2.15, 0.0), Vector3(0.30, 3.8, 8.8), mat_wall, true)
	ChapterHelpers.spawn_box(cabin, "WallSL", Vector3(-3.3, 2.15, 4.3), Vector3(4.1, 3.8, 0.30), mat_wall, true)
	ChapterHelpers.spawn_box(cabin, "WallSR", Vector3(3.3, 2.15, 4.3), Vector3(4.1, 3.8, 0.30), mat_wall, true)
	ChapterHelpers.spawn_box(cabin, "DoorHeader", Vector3(0.0, 3.45, 4.3), Vector3(2.8, 1.2, 0.32), mat_concrete, false)
	ChapterHelpers.spawn_box(cabin, "RoofSlab", Vector3(0.0, 4.20, 0.0), Vector3(12.0, 0.32, 10.0), mat_concrete, true)

	# Prop GLB ruang operator radio
	ChapterHelpers.spawn_glb(cabin, "RadioConsole", "res://assets/models/ch5/ch5_radio_console.glb", Vector3(-1.4, 0.32, -2.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(cabin, "RadioRackA", "res://assets/models/ch5/ch5_radio_rack.glb", Vector3(-3.8, 0.32, -3.2), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(cabin, "RadioRackB", "res://assets/models/ch5/ch5_radio_rack.glb", Vector3(1.6, 0.32, -3.4), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(cabin, "OpChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-1.2, 0.32, -1.1), Vector3(0.0, 165.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(cabin, "FreqBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(-5.05, 2.1, -0.4), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(cabin, "LogShelf", "res://assets/models/archive_bookshelf.glb", Vector3(4.2, 0.32, -1.4), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(cabin, "GrateFront", "res://assets/models/ch5/ch5_window_grate.glb", Vector3(3.2, 2.0, 4.48), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)

	# Lampu neon plafon & prop interior operator radio 1980-an (GLB PBR)
	ChapterHelpers.spawn_glb(cabin, "NeonRadioL", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(-2.0, 3.96, 0.0), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(cabin, "NeonRadioR", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(2.0, 3.96, 0.0), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(cabin, "TelegraphDesk", "res://assets/models/props_ch4/ch4_signal_desk_telegraph.glb", Vector3(-3.8, 0.32, 2.2), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(cabin, "OpPatrolBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-2.5, 0.32, 3.2), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(cabin, "RadioToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(3.9, 0.32, -3.3), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(cabin, "OpFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-3.9, 0.32, 3.3), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(cabin, "RadioNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(5.02, 2.0, 1.6), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)

	# Interactable #1: Log Frekuensi Darurat Pos Induk di meja konsol radio
	ChapterHelpers.spawn_glb(cabin, "FreqLogBook", "res://assets/models/darma_logbook.glb", Vector3(-0.6, 1.12, -2.35), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(cabin, "ConsoleHT", "res://assets/models/radio_ht.glb", Vector3(-1.95, 1.12, -2.35), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(cabin, "ConsoleMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-0.18, 1.12, -2.55), Vector3(0.0, 30.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(cabin, "ConsoleFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-1.35, 1.12, -2.72), Vector3(0.0, 6.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_interactable(cabin, "Int_ch5_radio_freq_log", "Baca Log Frekuensi Darurat Pos Induk 1996", "ch5_radio_freq_log", Vector3(-1.0, 1.20, -2.2), Vector3(2.2, 1.5, 1.8))

	# Interactable #2: Kotak P3K Ruang Operator di meja samping timur
	ChapterHelpers.spawn_glb(cabin, "SideTable", "res://assets/models/ch5/ch5_reception_desk.glb", Vector3(3.4, 0.32, 1.8), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 0.85)
	ChapterHelpers.spawn_glb(cabin, "OpMedkit", "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(3.4, 1.15, 1.8), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(cabin, "SideBriefcaseRadio", "res://assets/models/props_ch4/ch4_hendra_briefcase_radio.glb", Vector3(3.1, 1.14, 2.3), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(cabin, "SideLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(3.45, 1.14, 1.28), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_interactable(cabin, "Int_ch5_radio_supply_med", "Ambil Kotak P3K Ruang Operator", "ch5_radio_supply_med", Vector3(3.4, 1.25, 1.8), Vector3(1.8, 1.5, 1.6))

	var l_cabin: OmniLight3D = OmniLight3D.new()
	l_cabin.position = Vector3(0.0, 3.45, -0.5)
	l_cabin.light_color = Color(1.0, 0.70, 0.36)
	l_cabin.light_energy = 1.6
	l_cabin.omni_range = 11.5
	l_cabin.shadow_enabled = false
	cabin.add_child(l_cabin)

	ChapterHelpers.apply_prop_cull(cabin, 62.0, 1.5, 26.0)
