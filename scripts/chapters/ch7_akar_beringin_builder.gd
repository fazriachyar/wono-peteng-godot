class_name Ch7AkarBeringinBuilder
extends RefCounted

# Sub-Zona 7A (Bab 7 - Inti Wono Peteng): Lorong Akar Beringin Purba (Akses Timur)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch7AkarBeringinSubZone"
	parent.add_child(root)

	var mat_banyan: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_banyan_bark.png", "res://assets/textures/ch7_banyan_bark.png", Color(0.64, 0.60, 0.56), 0.94, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/ch7_banyan_bark_normal.png", "res://assets/textures/ch7_banyan_bark_normal.png")
	var mat_root: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/sacred_root_bark.png", "res://assets/textures/sacred_root_bark.png", Color(0.62, 0.58, 0.52), 0.94, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/sacred_root_bark_normal.png", "res://assets/textures/sacred_root_bark_normal.png")
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.66, 0.66, 0.64), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var mat_boulder: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_boulder.png", "res://assets/textures/mossy_boulder.png", Color(0.64, 0.68, 0.62), 0.94, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/mossy_boulder_normal.png", "res://assets/textures/mossy_boulder_normal.png")
	var mat_kala: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_kala_lintel_relief.png", "res://assets/textures/ch7_kala_lintel_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var mat_rune: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_seal_rune.png", "res://assets/textures/ch7_seal_rune.png", Color(0.86, 0.82, 0.74), 0.86, 0.0, Vector3(1.0, 1.0, 1.0), false)

	# 1. Gerbang Kembali ke Inti Wono Peteng di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch7AkarReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PostL", Vector3(-2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_stone, true)
	ChapterHelpers.spawn_box(ret_gate, "PostR", Vector3(2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_stone, true)
	ChapterHelpers.spawn_box(ret_gate, "Beam", Vector3(0.0, 3.7, 0.0), Vector3(5.0, 0.46, 0.58), mat_stone, false)
	ChapterHelpers.spawn_box(ret_gate, "KalaLintel", Vector3(0.0, 3.25, -0.32), Vector3(2.4, 0.72, 0.12), mat_kala, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.7, -0.65)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.55
	l_ret.omni_range = 10.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch7_return_hub_from_akar", "Kembali ke Inti Wono Peteng", "ch7_return_hub_from_akar", Vector3(0.0, 1.3, 0.0), Vector3(4.0, 2.8, 2.5))

	# 2. Jalan setapak batu & akar beringin raksasa (z = 50..-10)
	for zi in range(-10, 52, 6):
		var zf: float = float(zi)
		var gy: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "StoneStep_%d" % zi, Vector3(0.0, gy + 0.06, zf), Vector3(3.4, 0.14, 4.4), mat_stone, true)
		if zi % 12 == 0:
			ChapterHelpers.spawn_box(root, "RootArchL_%d" % zi, Vector3(-2.6, gy + 1.5, zf), Vector3(0.65, 3.2, 0.72), mat_root, true)
			ChapterHelpers.spawn_box(root, "RootArchR_%d" % zi, Vector3(2.6, gy + 1.5, zf), Vector3(0.65, 3.2, 0.72), mat_root, true)
			ChapterHelpers.spawn_box(root, "RootArchTop_%d" % zi, Vector3(0.0, gy + 3.05, zf), Vector3(5.8, 0.48, 0.66), mat_banyan, false)
			ChapterHelpers.spawn_glb(root, "RootShrine_%d" % zi, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-3.6 if (zi % 24 == 0) else 3.6, gy, zf), Vector3(0.0, 15.0 if (zi % 24 == 0) else -15.0, 0.0), Vector3.ONE * 1.05)

	# 3. Relung Akar Beringin Purba di z = -22
	var gy_hub: float = TerrainBuilder.height_at(0.0, -22.0, false)
	var grove: Node3D = Node3D.new()
	grove.name = "AncientBanyanGrove"
	grove.position = Vector3(0.0, gy_hub, -22.0)
	root.add_child(grove)

	# Pelataran batu & lingkar akar beringin
	ChapterHelpers.spawn_box(grove, "GroveFloor", Vector3(0.0, 0.12, 0.0), Vector3(12.8, 0.24, 12.2), mat_stone, true)
	ChapterHelpers.spawn_box(grove, "RuneSlab", Vector3(0.0, 0.26, -0.4), Vector3(2.8, 0.06, 2.8), mat_rune, false)
	ChapterHelpers.spawn_box(grove, "RootWallN", Vector3(0.0, 1.35, -6.2), Vector3(9.4, 2.7, 1.6), mat_banyan, true)
	ChapterHelpers.spawn_box(grove, "BoulderW", Vector3(-6.4, 0.85, -1.8), Vector3(2.2, 1.7, 5.4), mat_boulder, true)
	ChapterHelpers.spawn_box(grove, "BoulderE", Vector3(6.4, 0.85, -1.8), Vector3(2.2, 1.7, 5.4), mat_boulder, true)
	# Prop GLB beringin purba, meja sesaji bambu, pedupaan, arca, dan totem ranting (PBR)
	ChapterHelpers.spawn_glb(grove, "OfferBench", "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(3.4, 0.24, -2.0), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "MainBanyanL", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(-5.6, 0.0, -5.8), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(grove, "MainBanyanR", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(5.6, 0.0, -5.8), Vector3(0.0, -34.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(grove, "CarvedPillarL", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(-3.8, 0.24, 3.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "CarvedPillarR", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(3.8, 0.24, 3.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveBrazierL", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-2.6, 0.24, 2.2), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(grove, "GroveBrazierR", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(2.6, 0.24, 2.2), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(grove, "GroveCauldronL", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-1.6, 0.24, -3.2), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveCauldronR", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(1.6, 0.24, -3.2), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveRuinL", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-5.2, 0.24, 1.8), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(grove, "GroveRuinR", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(5.2, 0.24, 1.8), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(grove, "GroveBannerL", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-4.2, 0.24, -3.6), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveBannerR", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(4.2, 0.24, -3.6), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveStakeL", "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(-3.2, 0.24, -0.4), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveStakeR", "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(3.2, 0.24, -0.4), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveGuardianL", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(-4.4, 0.24, 5.2), Vector3(0.0, 16.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(grove, "GroveGuardianR", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(4.4, 0.24, 5.2), Vector3(0.0, -16.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(grove, "GroveWardL", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-3.8, 2.4, 3.6), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "GroveWardR", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(3.8, 2.4, 3.6), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(grove, "RootOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.30, -3.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(grove, "TwigTotemW", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-4.4, 0.24, -1.6), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(grove, "SupplySatchel", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(3.4, 0.96, -2.0), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(grove, "BenchLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(2.85, 0.96, -2.0), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(grove, "GroveStumpL", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(-7.6, 0.0, 3.2), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(grove, "GroveStumpR", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(7.6, 0.0, 3.2), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(grove, "GroveFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(6.8, 0.0, -4.4), Vector3(0.0, 44.0, 0.0), Vector3.ONE * 1.15)

	# Interactable #1: Ukiran Akar Silsilah Wono Peteng
	ChapterHelpers.spawn_box(grove, "RootTablet", Vector3(0.0, 1.05, -4.5), Vector3(1.5, 1.8, 0.32), mat_stone, true)
	ChapterHelpers.spawn_box(grove, "RootTabletRelief", Vector3(0.0, 1.12, -4.32), Vector3(1.15, 1.25, 0.06), mat_rune, false)
	ChapterHelpers.spawn_interactable(grove, "Int_ch7_akar_prasasti_note", "Baca Ukiran Akar Silsilah Wono Peteng", "ch7_akar_prasasti_note", Vector3(0.0, 1.15, -4.2), Vector3(2.2, 1.8, 2.0))

	# Interactable #2: Kantong Ramuan & Peluru Cadangan
	ChapterHelpers.spawn_interactable(grove, "Int_ch7_akar_herbal_satchel", "Ambil Kantong Ramuan & Bekal Cadangan", "ch7_akar_herbal_satchel", Vector3(3.4, 1.05, -2.0), Vector3(2.0, 1.6, 1.8))

	# Cahaya bara anglo hangat di relung akar
	var l_grove: OmniLight3D = OmniLight3D.new()
	l_grove.position = Vector3(0.0, 2.1, 1.2)
	l_grove.light_color = Color(1.0, 0.56, 0.22)
	l_grove.light_energy = 1.9
	l_grove.omni_range = 14.5
	l_grove.shadow_enabled = false
	grove.add_child(l_grove)

	ChapterHelpers.apply_prop_cull(grove, 64.0, 1.4, 28.0)
	ChapterHelpers.apply_prop_cull(root, 64.0, 1.4, 30.0)
