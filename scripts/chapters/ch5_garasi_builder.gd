class_name Ch5GarasiBuilder
extends RefCounted

# Sub-Zona 5C (Bab 5 - Pos Induk Kehutanan): Garasi Dinas & Tempat Pembakaran Berkas (Akses Utara)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch5GarasiSubZone"
	parent.add_child(root)

	var mat_asphalt: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/asphalt_road.png", "res://assets/textures/asphalt_road.png", Color(0.76, 0.76, 0.78), 0.90, 0.0, Vector3(3.0, 3.0, 3.0), false, "res://assets/textures/asphalt_road_normal.png", "res://assets/textures/asphalt_road_normal.png")
	var mat_brick: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_depot_brick_aged.jpg", "res://assets/textures/ch4_depot_brick_aged.jpg", Color(0.72, 0.66, 0.62), 0.92, 0.0, Vector3(2.2, 2.2, 2.2), false, "res://assets/textures/ch4_depot_brick_aged_normal.png", "res://assets/textures/ch4_depot_brick_aged_normal.png")
	var mat_concrete: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch2b_concrete_pillar.png", "res://assets/textures/ch2b_concrete_pillar.png", Color(0.72, 0.72, 0.70), 0.90, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch2b_concrete_pillar_normal.png", "res://assets/textures/ch2b_concrete_pillar_normal.png")
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_iron_oil.jpg", "res://assets/textures/ch4_loco_iron_oil.jpg", Color(0.52, 0.48, 0.44), 0.74, 0.45, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/ch4_loco_iron_oil_normal.png", "res://assets/textures/ch4_loco_iron_oil_normal.png")
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/bridge_wood_planks.png", "res://assets/textures/bridge_wood_planks.png", Color(0.72, 0.66, 0.60), 0.90, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_normal.png")

	# 1. Gerbang Kembali ke Kompleks Pos Induk Kehutanan di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch5GarasiReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PillarL", Vector3(-2.3, 1.7, 0.0), Vector3(0.38, 3.4, 0.38), mat_brick, true)
	ChapterHelpers.spawn_box(ret_gate, "PillarR", Vector3(2.3, 1.7, 0.0), Vector3(0.38, 3.4, 0.38), mat_brick, true)
	ChapterHelpers.spawn_box(ret_gate, "Header", Vector3(0.0, 3.45, 0.0), Vector3(5.2, 0.34, 0.44), mat_concrete, false)
	ChapterHelpers.spawn_box(ret_gate, "SignPlank", Vector3(0.0, 2.95, -0.24), Vector3(3.0, 0.42, 0.08), mat_iron, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.8, -0.6)
	l_ret.light_color = Color(1.0, 0.64, 0.28)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch5_return_hub_from_garasi", "Kembali ke Kompleks Pos Induk Kehutanan", "ch5_return_hub_from_garasi", Vector3(0.0, 1.25, 0.0), Vector3(4.0, 2.6, 2.4))

	# 2. Jalan aspal akses garasi dari z = 54 sampai z = -12
	for zi in range(-12, 56, 8):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "AsphaltStrip_%d" % zi, Vector3(0.0, py + 0.04, zf), Vector3(5.4, 0.10, 8.2), mat_asphalt, false)

	# 3. Bangsal Garasi Mobil Dinas di x = -4.0, z = -30.0
	var gy: float = TerrainBuilder.height_at(-4.0, -30.0, false)
	var garage: Node3D = Node3D.new()
	garage.name = "BangsalGarasiDinas"
	garage.position = Vector3(-4.0, gy, -30.0)
	root.add_child(garage)

	ChapterHelpers.spawn_box(garage, "GarageFloor", Vector3(0.0, 0.10, 0.0), Vector3(13.8, 0.20, 10.8), mat_concrete, true)
	ChapterHelpers.spawn_box(garage, "WallNorth", Vector3(0.0, 2.35, -5.2), Vector3(13.6, 4.5, 0.34), mat_brick, true)
	ChapterHelpers.spawn_box(garage, "WallWest", Vector3(-6.65, 2.35, 0.0), Vector3(0.34, 4.5, 10.6), mat_brick, true)
	ChapterHelpers.spawn_box(garage, "WallEast", Vector3(6.65, 2.35, 0.0), Vector3(0.34, 4.5, 10.6), mat_brick, true)
	# Pilar bukaan garasi selatan
	ChapterHelpers.spawn_box(garage, "FrontColL", Vector3(-6.4, 2.35, 5.1), Vector3(0.45, 4.5, 0.45), mat_concrete, true)
	ChapterHelpers.spawn_box(garage, "FrontColM", Vector3(0.0, 2.35, 5.1), Vector3(0.42, 4.5, 0.42), mat_concrete, true)
	ChapterHelpers.spawn_box(garage, "FrontColR", Vector3(6.4, 2.35, 5.1), Vector3(0.45, 4.5, 0.45), mat_concrete, true)
	ChapterHelpers.spawn_box(garage, "FrontBeam", Vector3(0.0, 4.45, 5.1), Vector3(13.8, 0.46, 0.50), mat_concrete, false)
	ChapterHelpers.spawn_box(garage, "RoofDeck", Vector3(0.0, 4.78, 0.0), Vector3(14.4, 0.34, 11.4), mat_iron, true)
	ChapterHelpers.spawn_box(garage, "RoofBeamWood", Vector3(0.0, 4.55, 0.0), Vector3(13.2, 0.24, 0.28), mat_wood, false)

	# 2 Mobil Dinas & perlengkapan bengkel
	ChapterHelpers.spawn_glb(garage, "ServiceCarA", "res://assets/models/ch5/ch5_service_car.glb", Vector3(-3.2, 0.22, -0.4), Vector3(0.0, 6.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "ServiceCarB", "res://assets/models/ch5/ch5_service_car.glb", Vector3(3.2, 0.22, 0.2), Vector3(0.0, -4.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "ToolCabA", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(-5.6, 0.22, -4.2), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(garage, "WorkBench", "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(4.2, 0.22, -4.1), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(garage, "GarageFuel1", "res://assets/models/fuel_jerrycan.glb", Vector3(-5.8, 0.22, 2.4), Vector3(0.0, 30.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(garage, "CarKitBattery", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(4.2, 1.08, -4.1), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.2)
	# Prop bengkel dinas & lampu neon plafon (GLB PBR, semua masuk culling garage)
	ChapterHelpers.spawn_glb(garage, "NeonGarasiL", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(-3.2, 4.52, -0.5), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "NeonGarasiR", "res://assets/models/ch5/ch5_neon_fixture.glb", Vector3(3.2, 4.52, -0.5), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "BenchChainsaw", "res://assets/models/props_ch2/ch2_chainsaw_vintage.glb", Vector3(3.55, 1.08, -4.05), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(garage, "BenchMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(4.82, 1.08, -4.25), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "BenchFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(4.78, 1.08, -3.88), Vector3(0.0, -10.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(garage, "GarasiMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-5.7, 0.22, -2.2), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(garage, "GarasiShovel", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(5.9, 0.22, -3.5), Vector3(0.0, -78.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(garage, "GarasiNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(0.0, 2.2, -4.98), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(garage, "GarasiFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(5.6, 0.22, 3.6), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(garage, "GarasiOilDrums", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-4.2, 0.22, -3.2), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(garage, "GarasiToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-4.4, 0.22, 1.4), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(garage, "GarasiJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(4.2, 0.22, 2.2), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.15)

	# Interactable #1: Perbekalan Bagasi Mobil Dinas
	ChapterHelpers.spawn_interactable(garage, "Int_ch5_garasi_service_kit", "Ambil Perbekalan Darurat Mobil Dinas", "ch5_garasi_service_kit", Vector3(3.8, 1.20, -3.5), Vector3(2.4, 1.6, 2.0))

	var l_gar: OmniLight3D = OmniLight3D.new()
	l_gar.position = Vector3(0.0, 3.85, 0.5)
	l_gar.light_color = Color(1.0, 0.68, 0.34)
	l_gar.light_energy = 1.6
	l_gar.omni_range = 13.0
	l_gar.shadow_enabled = false
	garage.add_child(l_gar)
	ChapterHelpers.apply_prop_cull(garage, 64.0, 1.5, 28.0)

	# 4. Tungku Insinerator Pembakaran Berkas di x = +7.5, z = -26.0
	var iy: float = TerrainBuilder.height_at(7.5, -26.0, false)
	var incin: Node3D = Node3D.new()
	incin.name = "TungkuPembakaranBerkas"
	incin.position = Vector3(7.5, iy, -26.0)
	root.add_child(incin)

	ChapterHelpers.spawn_box(incin, "IncinPad", Vector3(0.0, 0.14, 0.0), Vector3(4.8, 0.28, 4.8), mat_concrete, true)
	ChapterHelpers.spawn_box(incin, "FurnaceBase", Vector3(0.0, 1.05, 0.0), Vector3(2.4, 1.7, 2.2), mat_brick, true)
	ChapterHelpers.spawn_box(incin, "Chimney", Vector3(0.0, 3.4, -0.35), Vector3(0.85, 3.2, 0.85), mat_brick, true)
	ChapterHelpers.spawn_box(incin, "FurnaceDoor", Vector3(0.0, 0.95, 1.12), Vector3(1.1, 0.85, 0.12), mat_iron, false)
	ChapterHelpers.spawn_glb(incin, "BurnedDossier", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.25, 0.28, 1.55), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(incin, "BurnPileCab", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(-1.85, 0.28, 0.6), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(incin, "IncinShovel", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(-1.2, 0.28, 1.6), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(incin, "IncinLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-1.8, 0.28, 1.45), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.05)

	# Cahaya bara api hangat dari mulut tungku insinerator
	var l_ember: OmniLight3D = OmniLight3D.new()
	l_ember.position = Vector3(0.0, 1.05, 1.45)
	l_ember.light_color = Color(1.0, 0.44, 0.14)
	l_ember.light_energy = 1.75
	l_ember.omni_range = 8.5
	l_ember.shadow_enabled = false
	incin.add_child(l_ember)

	# Variasi prop halaman insinerator
	ChapterHelpers.spawn_glb(incin, "IncinRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(2.1, 0.28, -1.6), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)
	# Interactable #2: Sisa Berkas di Tungku Pembakaran
	ChapterHelpers.spawn_interactable(incin, "Int_ch5_garasi_burned_dossier", "Periksa Sisa Berkas 1966 di Tungku Pembakaran", "ch5_garasi_burned_dossier", Vector3(0.15, 1.05, 1.45), Vector3(2.4, 1.8, 2.2))
	ChapterHelpers.apply_prop_cull(incin, 58.0, 1.5, 26.0)
