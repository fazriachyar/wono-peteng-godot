class_name Ch7AkarBeringinBuilder
extends RefCounted

# Sub-Zona 7A (Bab 7 - Inti Wono Peteng): Lorong Akar Beringin Purba (Akses Timur)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch7AkarBeringinSubZone"
	parent.add_child(root)

	var mat_banyan: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_banyan_bark.png", Color(0.64, 0.60, 0.56), 0.94, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/ch7_banyan_bark_normal.png", "res://assets/textures/ch7_banyan_bark_orm.png"
	)
	var mat_root: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/sacred_root_bark.png", Color(0.62, 0.58, 0.52), 0.94, 0.0, Vector3(2.0, 2.0, 2.0),
		"res://assets/textures/sacred_root_bark_normal.png", "res://assets/textures/sacred_root_bark_orm.png"
	)
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/gate_volcanic_stone.jpg", Color(0.66, 0.66, 0.64), 0.92, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_orm.png"
	)
	var mat_boulder: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png", Color(0.64, 0.68, 0.62), 0.94, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/mossy_boulder_normal.png", "res://assets/textures/mossy_boulder_orm.png"
	)
	var mat_plank: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/bridge_wood_planks.png", Color(0.60, 0.54, 0.48), 0.92, 0.0, Vector3(1.6, 1.6, 1.6),
		"res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_orm.png"
	)
	var mat_kala: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_kala_lintel_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)
	var mat_rune: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_seal_rune.png", Color(0.86, 0.82, 0.74), 0.86, 0.0, Vector3(1.0, 1.0, 1.0)
	)

	# 1. Gerbang Kembali ke Inti Wono Peteng di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch7AkarReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.add_box(ret_gate, "PostL", Vector3(-2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_stone, true)
	ChapterHelpers.add_box(ret_gate, "PostR", Vector3(2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_stone, true)
	ChapterHelpers.add_box(ret_gate, "Beam", Vector3(0.0, 3.7, 0.0), Vector3(5.0, 0.46, 0.58), mat_stone, false)
	ChapterHelpers.add_box(ret_gate, "KalaLintel", Vector3(0.0, 3.25, -0.32), Vector3(2.4, 0.72, 0.12), mat_kala, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.7, -0.65)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.55
	l_ret.omni_range = 10.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.add_interactable(
		ret_gate, "ch7_return_hub_from_akar",
		"Kembali ke Inti Wono Peteng",
		Vector3(0.0, 1.3, 0.0), Vector3(4.0, 2.8, 2.5)
	)

	# 2. Jalan setapak batu & akar beringin raksasa (z = 50..-10)
	for zi in range(-10, 52, 6):
		var zf: float = float(zi)
		var gy: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.add_box(root, "StoneStep_%d" % zi, Vector3(0.0, gy + 0.06, zf), Vector3(3.4, 0.14, 4.4), mat_stone, true)
		if zi % 12 == 0:
			ChapterHelpers.add_box(root, "RootArchL_%d" % zi, Vector3(-2.6, gy + 1.5, zf), Vector3(0.65, 3.2, 0.72), mat_root, true)
			ChapterHelpers.add_box(root, "RootArchR_%d" % zi, Vector3(2.6, gy + 1.5, zf), Vector3(0.65, 3.2, 0.72), mat_root, true)
			ChapterHelpers.add_box(root, "RootArchTop_%d" % zi, Vector3(0.0, gy + 3.05, zf), Vector3(5.8, 0.48, 0.66), mat_banyan, false)
			ChapterHelpers.place_glb(root, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", "RootShrine_%d" % zi, Vector3(-3.6 if (zi % 24 == 0) else 3.6, gy, zf), 15.0 if (zi % 24 == 0) else -15.0, 1.05)

	# 3. Relung Akar Beringin Purba di z = -22
	var gy_hub: float = TerrainBuilder.height_at(0.0, -22.0, false)
	var grove: Node3D = Node3D.new()
	grove.name = "AncientBanyanGrove"
	grove.position = Vector3(0.0, gy_hub, -22.0)
	root.add_child(grove)

	# Pelataran batu & lingkar akar beringin
	ChapterHelpers.add_box(grove, "GroveFloor", Vector3(0.0, 0.12, 0.0), Vector3(12.8, 0.24, 12.2), mat_stone, true)
	ChapterHelpers.add_box(grove, "RuneSlab", Vector3(0.0, 0.26, -0.4), Vector3(2.8, 0.06, 2.8), mat_rune, false)
	ChapterHelpers.add_box(grove, "RootWallN", Vector3(0.0, 1.35, -6.2), Vector3(9.4, 2.7, 1.6), mat_banyan, true)
	ChapterHelpers.add_box(grove, "BoulderW", Vector3(-6.4, 0.85, -1.8), Vector3(2.2, 1.7, 5.4), mat_boulder, true)
	ChapterHelpers.add_box(grove, "BoulderE", Vector3(6.4, 0.85, -1.8), Vector3(2.2, 1.7, 5.4), mat_boulder, true)
	ChapterHelpers.add_box(grove, "OfferBench", Vector3(3.4, 0.56, -2.0), Vector3(1.8, 0.72, 1.1), mat_plank, true)

	# Prop GLB beringin purba, anglo, sesaji, dan totem ranting
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", "MainBanyanL", Vector3(-5.6, 0.0, -5.8), 22.0, 1.25)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", "MainBanyanR", Vector3(5.6, 0.0, -5.8), -34.0, 1.25)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "CarvedPillarL", Vector3(-3.8, 0.24, 3.6), 0.0, 1.05)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", "CarvedPillarR", Vector3(3.8, 0.24, 3.6), 0.0, 1.05)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", "GroveBrazierL", Vector3(-2.6, 0.24, 2.2), 12.0, 1.1)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", "GroveBrazierR", Vector3(2.6, 0.24, 2.2), -12.0, 1.1)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch1/ch1_ritual_offering.glb", "RootOffering", Vector3(0.0, 0.30, -3.4), 0.0, 1.2)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch1/ch1_twig_totem.glb", "TwigTotemW", Vector3(-4.4, 0.24, -1.6), 35.0, 1.1)
	ChapterHelpers.place_glb(grove, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", "SupplySatchel", Vector3(3.4, 0.94, -2.0), -25.0, 1.15)

	# Interactable #1: Ukiran Akar Silsilah Wono Peteng
	ChapterHelpers.add_box(grove, "RootTablet", Vector3(0.0, 1.05, -4.5), Vector3(1.5, 1.8, 0.32), mat_stone, true)
	ChapterHelpers.add_box(grove, "RootTabletRelief", Vector3(0.0, 1.12, -4.32), Vector3(1.15, 1.25, 0.06), mat_rune, false)
	ChapterHelpers.add_interactable(
		grove, "ch7_akar_prasasti_note",
		"Baca Ukiran Akar Silsilah Wono Peteng",
		Vector3(0.0, 1.15, -4.2), Vector3(2.2, 1.8, 2.0)
	)

	# Interactable #2: Kantong Ramuan & Peluru Cadangan
	ChapterHelpers.add_interactable(
		grove, "ch7_akar_herbal_satchel",
		"Ambil Kantong Ramuan & Bekal Cadangan",
		Vector3(3.4, 1.05, -2.0), Vector3(2.0, 1.6, 1.8)
	)

	# Cahaya bara anglo hangat di relung akar
	var l_grove: OmniLight3D = OmniLight3D.new()
	l_grove.position = Vector3(0.0, 2.1, 1.2)
	l_grove.light_color = Color(1.0, 0.56, 0.22)
	l_grove.light_energy = 1.9
	l_grove.omni_range = 14.5
	l_grove.shadow_enabled = false
	grove.add_child(l_grove)

	ChapterHelpers.apply_prop_cull(grove, 86.0, 1.2, 46.0)
