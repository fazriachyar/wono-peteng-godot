class_name Ch7GamelanBuilder
extends RefCounted

# Sub-Zona 7B (Bab 7 - Inti Wono Peteng): Bale Gamelan & Gong Keramat (Akses Barat)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch7GamelanSubZone"
	parent.add_child(root)

	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_petilasan_stone.png", "res://assets/textures/ch6_petilasan_stone.png", Color(0.68, 0.68, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch6_petilasan_stone_normal.png", "res://assets/textures/ch6_petilasan_stone_normal.png")
	var mat_volcanic: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.64, 0.64, 0.62), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/forbidden_gate_wood.png", "res://assets/textures/forbidden_gate_wood.png", Color(0.62, 0.56, 0.50), 0.90, 0.0, Vector3(1.6, 1.6, 1.6), false, "res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_normal.png")
	var mat_roof: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/house_roof_tile.png", "res://assets/textures/house_roof_tile.png", Color(0.58, 0.50, 0.46), 0.90, 0.0, Vector3(2.6, 2.6, 2.6), false, "res://assets/textures/house_roof_tile_normal.png", "res://assets/textures/house_roof_tile_normal.png")
	var mat_mandala: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_sanctum_floor_mandala.png", "res://assets/textures/ch7_sanctum_floor_mandala.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var mat_relief: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_pendopo_seal_relief.png", "res://assets/textures/ch6_pendopo_seal_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)

	# 1. Gerbang Kembali ke Inti Wono Peteng di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch7GamelanReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PostL", Vector3(-2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "PostR", Vector3(2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "Beam", Vector3(0.0, 3.7, 0.0), Vector3(5.0, 0.44, 0.56), mat_volcanic, false)
	ChapterHelpers.spawn_box(ret_gate, "ReliefSign", Vector3(0.0, 3.22, -0.32), Vector3(2.4, 0.72, 0.10), mat_relief, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.7, -0.65)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.55
	l_ret.omni_range = 10.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch7_return_hub_from_gamelan", "Kembali ke Inti Wono Peteng", "ch7_return_hub_from_gamelan", Vector3(0.0, 1.3, 0.0), Vector3(4.0, 2.8, 2.5))

	# 2. Koridor umbul-umbul & arca penjaga menuju Bale Gamelan (z = 50..-8)
	for zi in range(-8, 52, 8):
		var zf: float = float(zi)
		var gy: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "StonePath_%d" % zi, Vector3(0.0, gy + 0.07, zf), Vector3(3.6, 0.14, 6.2), mat_stone, true)
		if zi % 16 == 0:
			ChapterHelpers.spawn_glb(root, "BannerL_%d" % zi, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-3.2, gy, zf), Vector3(0.0, 10.0, 0.0), Vector3.ONE * 1.1)
			ChapterHelpers.spawn_glb(root, "BannerR_%d" % zi, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(3.2, gy, zf), Vector3(0.0, -10.0, 0.0), Vector3.ONE * 1.1)

	# 3. Bale Gamelan & Gong Keramat di z = -22
	var gy_bale: float = TerrainBuilder.height_at(0.0, -22.0, false)
	var bale: Node3D = Node3D.new()
	bale.name = "SacredGamelanBale"
	bale.position = Vector3(0.0, gy_bale, -22.0)
	root.add_child(bale)

	# Umpak batu, lantai mandala, tiang joglo ukir, dan atap genteng
	ChapterHelpers.spawn_box(bale, "BaleBase", Vector3(0.0, 0.22, 0.0), Vector3(13.2, 0.44, 11.8), mat_stone, true)
	ChapterHelpers.spawn_box(bale, "MandalaFloor", Vector3(0.0, 0.46, 0.0), Vector3(5.6, 0.06, 5.6), mat_mandala, false)
	ChapterHelpers.spawn_box(bale, "BaleRoofTier1", Vector3(0.0, 4.35, 0.0), Vector3(13.6, 0.34, 12.2), mat_roof, false)
	ChapterHelpers.spawn_box(bale, "BaleRoofTier2", Vector3(0.0, 4.95, 0.0), Vector3(8.6, 0.65, 7.6), mat_roof, false)
	ChapterHelpers.spawn_box(bale, "BaleBeamN", Vector3(0.0, 4.05, -4.6), Vector3(11.6, 0.28, 0.30), mat_wood, false)
	ChapterHelpers.spawn_box(bale, "BaleBeamS", Vector3(0.0, 4.05, 4.6), Vector3(11.6, 0.28, 0.30), mat_wood, false)

	# Prop GLB joglo, gong keramat, pedupaan kemenyan, dan arca penjaga
	ChapterHelpers.spawn_glb(bale, "BalePillarNW", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(-4.8, 0.44, -4.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "BalePillarNE", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(4.8, 0.44, -4.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "BalePillarSW", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(-4.8, 0.44, 4.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "BalePillarSE", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(4.8, 0.44, 4.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "SacredGong", "res://assets/models/props_ch7/ch7_ritual_gong_stand.glb", Vector3(0.0, 0.46, -1.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(bale, "CauldronL", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-3.0, 0.44, 1.6), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "CauldronR", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(3.0, 0.44, 1.6), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GuardianW", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(-5.8, 0.0, 6.2), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(bale, "GuardianE", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(5.8, 0.0, 6.2), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(bale, "GongOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.46, 0.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)

	# Interactable #1: Gong Keramat & Kidung Tolak Bala
	ChapterHelpers.spawn_interactable(bale, "Int_ch7_gamelan_gong_inspect", "Periksa Gong Keramat & Kidung Tolak Bala", "ch7_gamelan_gong_inspect", Vector3(0.0, 1.35, -1.6), Vector3(2.6, 2.0, 2.2))

	# Peti kayu sesaji & bekal darurat (GLB PBR, Interactable #2)
	ChapterHelpers.spawn_glb(bale, "SupplyChest", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(3.6, 0.44, -2.4), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(bale, "SupplyMedkit", "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(3.6, 1.14, -2.4), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_interactable(bale, "Int_ch7_gamelan_supply_box", "Buka Peti Sesaji & Bekal Darurat", "ch7_gamelan_supply_box", Vector3(3.6, 1.1, -2.4), Vector3(2.0, 1.6, 1.8))

	# Variasi prop sakral Bale Gamelan (GLB PBR)
	ChapterHelpers.spawn_glb(bale, "GamelanBedug", "res://assets/models/props_ch3/ch3_langgar_bedug.glb", Vector3(-3.2, 0.44, -2.2), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanKentongan", "res://assets/models/props_ch3/ch3_wooden_kentongan.glb", Vector3(-4.6, 2.1, 4.1), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanLanternPillar", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-5.4, 0.32, 3.6), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanLanternPillarR", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(5.4, 0.32, 3.6), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBrokenCandi", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(6.4, 0.20, -4.8), Vector3(0.0, -38.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(bale, "GamelanBrokenCandiL", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-6.4, 0.20, -4.8), Vector3(0.0, 38.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_glb(bale, "GamelanBannerL", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-5.6, 0.0, -0.5), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBannerR", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(5.6, 0.0, -0.5), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBrazierL", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-3.2, 0.44, 4.2), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBrazierR", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(3.2, 0.44, 4.2), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(2.8, 0.44, -2.8), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(bale, "GamelanBanyanL", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(-8.2, 0.0, -5.6), Vector3(0.0, 26.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(bale, "GamelanBanyanR", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(8.2, 0.0, -5.6), Vector3(0.0, -32.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(bale, "GamelanOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-1.8, 0.56, -1.2), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "GamelanMossBoulder", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-6.8, 0.15, -3.5), Vector3(0.0, 52.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(bale, "GamelanMossBoulderR", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(6.8, 0.15, -3.5), Vector3(0.0, -45.0, 0.0), Vector3.ONE * 1.15)
	# Cahaya hangat pedupaan kemenyan di Bale Gamelan
	var l_bale: OmniLight3D = OmniLight3D.new()
	l_bale.position = Vector3(0.0, 2.35, 0.4)
	l_bale.light_color = Color(1.0, 0.56, 0.22)
	l_bale.light_energy = 1.95
	l_bale.omni_range = 15.0
	l_bale.shadow_enabled = false
	bale.add_child(l_bale)

	ChapterHelpers.apply_prop_cull(bale, 64.0, 1.4, 28.0)
	ChapterHelpers.apply_prop_cull(root, 64.0, 1.4, 30.0)
