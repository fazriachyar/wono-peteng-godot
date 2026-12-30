class_name Ch6DermagaBuilder
extends RefCounted

# Sub-Zona 6B (Bab 6 - Rawa Paku Bumi): Dermaga Perahu Tenggelam & Rawa Bakau (Akses Barat)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch6DermagaSubZone"
	parent.add_child(root)

	var mat_plank: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/bridge_wood_planks.png", "res://assets/textures/bridge_wood_planks.png", Color(0.62, 0.56, 0.50), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_normal.png")
	var mat_bark: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_bark.png", "res://assets/textures/mossy_bark.png", Color(0.66, 0.66, 0.60), 0.94, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/mossy_bark_normal.png", "res://assets/textures/mossy_bark_normal.png")
	var mat_mud: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_swamp_mud.png", "res://assets/textures/ch6_swamp_mud.png", Color(0.54, 0.52, 0.48), 0.82, 0.0, Vector3(3.0, 3.0, 3.0), false, "res://assets/textures/ch6_swamp_mud_normal.png", "res://assets/textures/ch6_swamp_mud_normal.png")
	var mat_gate_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/forbidden_gate_wood.png", "res://assets/textures/forbidden_gate_wood.png", Color(0.62, 0.56, 0.50), 0.90, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_normal.png")

	# 1. Gerbang Kembali ke Rawa Paku Bumi di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch6DermagaReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PostL", Vector3(-1.95, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_bark, true)
	ChapterHelpers.spawn_box(ret_gate, "PostR", Vector3(1.95, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_bark, true)
	ChapterHelpers.spawn_box(ret_gate, "Beam", Vector3(0.0, 3.25, 0.0), Vector3(4.5, 0.28, 0.34), mat_plank, false)
	ChapterHelpers.spawn_glb(ret_gate, "RetLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 2.75, -0.32), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.65, -0.55)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch6_return_hub_from_dermaga", "Kembali ke Rawa Paku Bumi", "ch6_return_hub_from_dermaga", Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))

	# 2. Jembatan dermaga panjang di atas lumpur rawa (z = 52..-18)
	for zi in range(-18, 54, 6):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "JettyPlank_%d" % zi, Vector3(0.0, py + 0.22, zf), Vector3(3.0, 0.14, 5.9), mat_plank, true)
		ChapterHelpers.spawn_box(root, "PilingL_%d" % zi, Vector3(-1.45, py + 0.35, zf), Vector3(0.22, 1.4, 0.22), mat_bark, true)
		ChapterHelpers.spawn_box(root, "PilingR_%d" % zi, Vector3(1.45, py + 0.35, zf), Vector3(0.22, 1.4, 0.22), mat_bark, true)
		if zi % 18 == 0:
			ChapterHelpers.spawn_glb(root, "Ward_%d" % zi, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-1.55 if zi % 36 == 0 else 1.55, py + 0.92, zf), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)

	# 3. Dermaga Utama Perahu Tenggelam di z = -30
	var dy: float = TerrainBuilder.height_at(0.0, -30.0, false)
	var pier: Node3D = Node3D.new()
	pier.name = "DermagaPerahuTenggelam"
	pier.position = Vector3(0.0, dy, -30.0)
	root.add_child(pier)

	# Lantai dermaga luas + 8 tiang pancang menancap solid ke dasar lumpur rawa & gundukan lumpur di sekitar
	ChapterHelpers.spawn_box(pier, "PierPlatform", Vector3(0.0, 0.22, 0.0), Vector3(12.2, 0.24, 9.6), mat_plank, true)
	for px_p: float in [-5.6, -1.8, 1.8, 5.6]:
		for pz_p: float in [-4.3, 4.3]:
			ChapterHelpers.spawn_box(pier, "PierPiling_%d_%d" % [int(px_p * 10), int(pz_p * 10)], Vector3(px_p, -0.58, pz_p), Vector3(0.26, 1.65, 0.26), mat_gate_wood, false)
	ChapterHelpers.spawn_box(pier, "MudBankW", Vector3(-8.4, -0.05, -2.5), Vector3(5.6, 0.55, 7.5), mat_mud, false)
	ChapterHelpers.spawn_box(pier, "MudBankE", Vector3(8.4, -0.05, -1.5), Vector3(5.6, 0.55, 7.5), mat_mud, false)

	# Gubuk penjaga dermaga terbuka di sisi barat (semua 4 tiang menyambung rapat ke atap, nol celah mengambang)
	ChapterHelpers.spawn_box(pier, "ShedPost1", Vector3(-5.2, 1.70, -3.6), Vector3(0.24, 3.20, 0.24), mat_gate_wood, true)
	ChapterHelpers.spawn_box(pier, "ShedPost2", Vector3(-1.2, 1.70, -3.6), Vector3(0.24, 3.20, 0.24), mat_gate_wood, true)
	ChapterHelpers.spawn_box(pier, "ShedPost3", Vector3(-5.2, 1.70, 0.4), Vector3(0.24, 3.20, 0.24), mat_gate_wood, true)
	ChapterHelpers.spawn_box(pier, "ShedPost4", Vector3(-1.2, 1.70, 0.4), Vector3(0.24, 3.20, 0.24), mat_gate_wood, true)
	ChapterHelpers.spawn_box(pier, "ShedRoof", Vector3(-3.2, 3.32, -1.6), Vector3(4.9, 0.20, 4.9), mat_plank, false)
	ChapterHelpers.spawn_box(pier, "ShedBackWall", Vector3(-3.2, 1.65, -3.6), Vector3(4.2, 3.0, 0.20), mat_gate_wood, true)

	# Perahu kayu tua tenggelam sebagian & pohon beringin rawa
	ChapterHelpers.spawn_glb(pier, "SunkenBoatA", "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", Vector3(4.2, 0.05, -2.2), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(pier, "SunkenBoatB", "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", Vector3(2.4, 0.18, 2.8), Vector3(0.0, -16.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(pier, "SwampBanyanW", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(-8.8, 0.0, -3.5), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(pier, "PierLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-1.2, 2.65, 0.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(pier, "PierOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.4, 0.34, -3.8), Vector3(0.0, 10.0, 0.0), Vector3.ONE * 1.1)

	# Interactable #1: Catatan Penyeberangan Perahu 1966 di gubuk dermaga (GLB PBR)
	ChapterHelpers.spawn_glb(pier, "DockCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-3.2, 0.34, -2.4), Vector3(0.0, 8.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(pier, "BoatLedger", "res://assets/models/darma_logbook.glb", Vector3(-3.2, 1.05, -2.4), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(pier, "DockBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-2.72, 1.05, -2.25), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(pier, "DockMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-3.62, 1.05, -2.5), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(pier, "DockChair", "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(-4.2, 0.34, -1.4), Vector3(0.0, 65.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(pier, "DockMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-4.4, 0.34, -2.8), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_interactable(pier, "Int_ch6_dermaga_boat_ledger", "Periksa Catatan Penyeberangan Perahu 1966", "ch6_dermaga_boat_ledger", Vector3(-3.2, 1.25, -2.4), Vector3(2.0, 1.5, 1.8))

	# Interactable #2: Baterai & Bekal Perahu di sisi perahu kayu (GLB PBR)
	ChapterHelpers.spawn_glb(pier, "BoatSupplyPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(2.8, 0.34, 1.6), Vector3(0.0, 45.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(pier, "BoatJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(2.15, 0.34, 1.2), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(pier, "BoatBattery", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(3.35, 0.34, 1.9), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_interactable(pier, "Int_ch6_dermaga_lantern_oil", "Ambil Baterai & Bekal Perahu", "ch6_dermaga_lantern_oil", Vector3(2.8, 1.0, 1.6), Vector3(2.0, 1.5, 1.8))

	# Variasi prop dermaga & rawa bakau (GLB PBR)
	ChapterHelpers.spawn_glb(pier, "PierRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(-4.8, 0.34, 1.6), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(pier, "PierBucket", "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3(1.2, 0.34, -3.4), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(pier, "PierBrazier", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-0.4, 0.34, 2.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(pier, "PierTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(5.4, 0.34, -3.8), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(pier, "PierFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(7.8, 0.0, -3.2), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(pier, "PierBoulderW", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.8, 0.0, 2.4), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(pier, "PierStumpE", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(8.2, 0.0, 2.8), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.15)

	var l_pier: OmniLight3D = OmniLight3D.new()
	l_pier.position = Vector3(-1.2, 2.35, 0.4)
	l_pier.light_color = Color(1.0, 0.60, 0.24)
	l_pier.light_energy = 1.75
	l_pier.omni_range = 13.0
	l_pier.shadow_enabled = false
	pier.add_child(l_pier)

	ChapterHelpers.apply_prop_cull(pier, 64.0, 1.4, 28.0)
