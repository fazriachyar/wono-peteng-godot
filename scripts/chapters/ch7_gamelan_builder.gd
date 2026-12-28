class_name Ch7GamelanBuilder
extends RefCounted

# Sub-Zona 7B (Bab 7 - Inti Wono Peteng): Bale Gamelan & Gong Keramat (Akses Barat)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch7GamelanSubZone"
	parent.add_child(root)

	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_petilasan_stone.png", Color(0.68, 0.68, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0),
		"res://assets/textures/ch6_petilasan_stone_normal.png", "res://assets/textures/ch6_petilasan_stone_orm.png"
	)
	var mat_volcanic: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/gate_volcanic_stone.jpg", Color(0.64, 0.64, 0.62), 0.92, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_orm.png"
	)
	var mat_wood: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/forbidden_gate_wood.png", Color(0.62, 0.56, 0.50), 0.90, 0.0, Vector3(1.6, 1.6, 1.6),
		"res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_orm.png"
	)
	var mat_plank: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/bridge_wood_planks.png", Color(0.64, 0.58, 0.50), 0.92, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_orm.png"
	)
	var mat_roof: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png", Color(0.58, 0.50, 0.46), 0.90, 0.0, Vector3(2.6, 2.6, 2.6),
		"res://assets/textures/house_roof_tile_normal.png"
	)
	var mat_mandala: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_sanctum_floor_mandala.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)
	var mat_relief: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_pendopo_seal_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)

	# 1. Gerbang Kembali ke Inti Wono Peteng di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch7GamelanReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.add_box(ret_gate, "PostL", Vector3(-2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.add_box(ret_gate, "PostR", Vector3(2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.add_box(ret_gate, "Beam", Vector3(0.0, 3.7, 0.0), Vector3(5.0, 0.44, 0.56), mat_volcanic, false)
	ChapterHelpers.add_box(ret_gate, "ReliefSign", Vector3(0.0, 3.22, -0.32), Vector3(2.4, 0.72, 0.10), mat_relief, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.7, -0.65)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.55
	l_ret.omni_range = 10.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.add_interactable(
		ret_gate, "ch7_return_hub_from_gamelan",
		"Kembali ke Inti Wono Peteng",
		Vector3(0.0, 1.3, 0.0), Vector3(4.0, 2.8, 2.5)
	)

	# 2. Koridor umbul-umbul & arca penjaga menuju Bale Gamelan (z = 50..-8)
	for zi in range(-8, 52, 8):
		var zf: float = float(zi)
		var gy: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.add_box(root, "StonePath_%d" % zi, Vector3(0.0, gy + 0.07, zf), Vector3(3.6, 0.14, 6.2), mat_stone, true)
		if zi % 16 == 0:
			ChapterHelpers.place_glb(root, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", "BannerL_%d" % zi, Vector3(-3.2, gy, zf), 10.0, 1.1)
			ChapterHelpers.place_glb(root, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", "BannerR_%d" % zi, Vector3(3.2, gy, zf), -10.0, 1.1)

	# 3. Bale Gamelan & Gong Keramat di z = -22
	var gy_bale: float = TerrainBuilder.height_at(0.0, -22.0, false)
	var bale: Node3D = Node3D.new()
	bale.name = "SacredGamelanBale"
	bale.position = Vector3(0.0, gy_bale, -22.0)
	root.add_child(bale)

	# Umpak batu, lantai mandala, tiang joglo ukir, dan atap genteng
	ChapterHelpers.add_box(bale, "BaleBase", Vector3(0.0, 0.22, 0.0), Vector3(13.2, 0.44, 11.8), mat_stone, true)
	ChapterHelpers.add_box(bale, "MandalaFloor", Vector3(0.0, 0.46, 0.0), Vector3(5.6, 0.06, 5.6), mat_mandala, false)
	ChapterHelpers.add_box(bale, "BaleRoofTier1", Vector3(0.0, 4.35, 0.0), Vector3(13.6, 0.34, 12.2), mat_roof, false)
	ChapterHelpers.add_box(bale, "BaleRoofTier2", Vector3(0.0, 4.95, 0.0), Vector3(8.6, 0.65, 7.6), mat_roof, false)
	ChapterHelpers.add_box(bale, "BaleBeamN", Vector3(0.0, 4.05, -4.6), Vector3(11.6, 0.28, 0.30), mat_wood, false)
	ChapterHelpers.add_box(bale, "BaleBeamS", Vector3(0.0, 4.05, 4.6), Vector3(11.6, 0.28, 0.30), mat_wood, false)

	# Prop GLB joglo, gong keramat, pedupaan kemenyan, dan arca penjaga
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "BalePillarNW", Vector3(-4.8, 0.44, -4.4), 0.0, 1.15)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "BalePillarNE", Vector3(4.8, 0.44, -4.4), 0.0, 1.15)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "BalePillarSW", Vector3(-4.8, 0.44, 4.4), 0.0, 1.15)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "BalePillarSE", Vector3(4.8, 0.44, 4.4), 0.0, 1.15)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_ritual_gong_stand.glb", "SacredGong", Vector3(0.0, 0.46, -1.6), 0.0, 1.25)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", "CauldronL", Vector3(-3.0, 0.44, 1.6), 20.0, 1.05)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", "CauldronR", Vector3(3.0, 0.44, 1.6), -20.0, 1.05)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", "GuardianW", Vector3(-5.8, 0.0, 6.2), 18.0, 1.1)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", "GuardianE", Vector3(5.8, 0.0, 6.2), -18.0, 1.1)
	ChapterHelpers.place_glb(bale, "res://assets/models/props_ch1/ch1_ritual_offering.glb", "GongOffering", Vector3(0.0, 0.46, 0.4), 0.0, 1.15)

	# Interactable #1: Gong Keramat & Kidung Tolak Bala
	ChapterHelpers.add_interactable(
		bale, "ch7_gamelan_gong_inspect",
		"Periksa Gong Keramat & Kidung Tolak Bala",
		Vector3(0.0, 1.35, -1.6), Vector3(2.6, 2.0, 2.2)
	)

	# Peti kayu sesaji & bekal darurat (Interactable #2)
	ChapterHelpers.add_box(bale, "SupplyChest", Vector3(3.6, 0.84, -2.4), Vector3(1.4, 0.78, 0.92), mat_plank, true)
	ChapterHelpers.add_box(bale, "SupplyChestLid", Vector3(3.6, 1.26, -2.4), Vector3(1.48, 0.10, 0.98), mat_wood, false)
	ChapterHelpers.add_interactable(
		bale, "ch7_gamelan_supply_box",
		"Buka Peti Sesaji & Bekal Darurat",
		Vector3(3.6, 1.1, -2.4), Vector3(2.0, 1.6, 1.8)
	)

	# Cahaya hangat pedupaan kemenyan di Bale Gamelan
	var l_bale: OmniLight3D = OmniLight3D.new()
	l_bale.position = Vector3(0.0, 2.35, 0.4)
	l_bale.light_color = Color(1.0, 0.56, 0.22)
	l_bale.light_energy = 1.95
	l_bale.omni_range = 15.0
	l_bale.shadow_enabled = false
	bale.add_child(l_bale)

	ChapterHelpers.apply_prop_cull(bale, 86.0, 1.2, 46.0)
