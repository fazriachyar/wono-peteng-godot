class_name Ch7PetilasanSesepuhBuilder
extends RefCounted

# Sub-Zona 7C (Bab 7 - Inti Wono Peteng): Petilasan Sesepuh 1966 & Altar Kemenyan (Akses Barat Laut)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch7PetilasanSesepuhSubZone"
	parent.add_child(root)

	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_petilasan_stone.png", "res://assets/textures/ch6_petilasan_stone.png", Color(0.68, 0.68, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch6_petilasan_stone_normal.png", "res://assets/textures/ch6_petilasan_stone_normal.png")
	var mat_volcanic: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.64, 0.64, 0.62), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var mat_cliff: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/cliff_rock_dark.png", "res://assets/textures/cliff_rock_dark.png", Color(0.62, 0.62, 0.60), 0.95, 0.0, Vector3(2.4, 2.4, 2.4), false, "res://assets/textures/cliff_rock_dark_normal.png", "res://assets/textures/cliff_rock_dark_normal.png")
	var mat_boulder: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_boulder.png", "res://assets/textures/mossy_boulder.png", Color(0.66, 0.68, 0.62), 0.94, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/mossy_boulder_normal.png", "res://assets/textures/mossy_boulder_normal.png")
	var mat_prasasti: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_prasasti_1966.png", "res://assets/textures/ch7_prasasti_1966.png", Color(0.88, 0.84, 0.78), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var mat_kala: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_kala_lintel_relief.png", "res://assets/textures/ch7_kala_lintel_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var mat_rune: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_seal_rune.png", "res://assets/textures/ch7_seal_rune.png", Color(0.86, 0.82, 0.74), 0.86, 0.0, Vector3(1.0, 1.0, 1.0), false)

	# 1. Gerbang Kembali ke Inti Wono Peteng di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch7PetilasanReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PostL", Vector3(-2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "PostR", Vector3(2.1, 1.9, 0.0), Vector3(0.52, 3.8, 0.52), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "Beam", Vector3(0.0, 3.7, 0.0), Vector3(5.0, 0.46, 0.58), mat_volcanic, false)
	ChapterHelpers.spawn_box(ret_gate, "KalaSign", Vector3(0.0, 3.25, -0.32), Vector3(2.4, 0.72, 0.12), mat_kala, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.7, -0.65)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.55
	l_ret.omni_range = 10.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch7_return_hub_from_petilasan", "Kembali ke Inti Wono Peteng", "ch7_return_hub_from_petilasan", Vector3(0.0, 1.3, 0.0), Vector3(4.0, 2.8, 2.5))

	# 2. Undakan batu candi & patok paku bumi menuju Petilasan Sesepuh (z = 50..-8)
	for zi in range(-8, 52, 6):
		var zf: float = float(zi)
		var gy: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "TempleStep_%d" % zi, Vector3(0.0, gy + 0.08, zf), Vector3(3.4, 0.16, 4.4), mat_stone, true)
		if zi % 12 == 0:
			ChapterHelpers.spawn_glb(root, "StakeL_%d" % zi, "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(-2.6, gy, zf), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.05)
			ChapterHelpers.spawn_glb(root, "StakeR_%d" % zi, "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(2.6, gy, zf), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.05)

	# 3. Petilasan Sesepuh 1966 & Altar Kemenyan di z = -22
	var gy_sanct: float = TerrainBuilder.height_at(0.0, -22.0, false)
	var sanct: Node3D = Node3D.new()
	sanct.name = "ElderSanctuary1966"
	sanct.position = Vector3(0.0, gy_sanct, -22.0)
	root.add_child(sanct)

	# Pelataran batu berundak, dinding tebing belakang, dan prasasti 1966
	ChapterHelpers.spawn_box(sanct, "SanctBase1", Vector3(0.0, 0.18, 0.0), Vector3(13.0, 0.36, 12.6), mat_stone, true)
	ChapterHelpers.spawn_box(sanct, "SanctBase2", Vector3(0.0, 0.42, -1.6), Vector3(7.6, 0.24, 6.8), mat_volcanic, true)
	ChapterHelpers.spawn_box(sanct, "SealFloor", Vector3(0.0, 0.56, -1.2), Vector3(3.2, 0.06, 3.2), mat_rune, false)
	ChapterHelpers.spawn_box(sanct, "CliffBack", Vector3(0.0, 2.1, -7.2), Vector3(13.6, 4.2, 2.2), mat_cliff, true)
	ChapterHelpers.spawn_box(sanct, "MossWallW", Vector3(-6.8, 1.1, -1.5), Vector3(2.0, 2.2, 7.6), mat_boulder, true)
	ChapterHelpers.spawn_box(sanct, "MossWallE", Vector3(6.8, 1.1, -1.5), Vector3(2.0, 2.2, 7.6), mat_boulder, true)

	# Prop GLB reruntuhan candi, altar segel, pedupaan, lentera tua & tas lapangan
	ChapterHelpers.spawn_glb(sanct, "CandiRuinW", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-4.8, 0.36, -4.6), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "CandiRuinE", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(4.8, 0.36, -4.6), Vector3(0.0, -24.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "ElderAltar", "res://assets/models/props_ch7/ch7_core_seal_altar.glb", Vector3(0.0, 0.54, -1.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderCauldronL", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-2.6, 0.54, 0.8), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderCauldronR", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(2.6, 0.54, 0.8), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderLanternL", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-4.6, 0.36, 3.8), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(sanct, "ElderLanternR", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(4.6, 0.36, 3.8), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(sanct, "OldLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(2.8, 0.36, -3.2), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "ElderLogbook", "res://assets/models/darma_logbook.glb", Vector3(2.4, 0.36, -3.0), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(sanct, "ElderFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(3.8, 0.36, 2.2), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "ElderBattery", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(3.3, 0.36, 2.5), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "ElderGuardianL", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(-5.2, 0.36, 5.2), Vector3(0.0, 16.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(sanct, "ElderGuardianR", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(5.2, 0.36, 5.2), Vector3(0.0, -16.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(sanct, "ElderBannerL", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-4.6, 0.36, -1.2), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderBannerR", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(4.6, 0.36, -1.2), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderPillarL", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(-3.6, 0.54, -4.4), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderPillarR", "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb", Vector3(3.6, 0.54, -4.4), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.54, 1.2), Vector3.ZERO, Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(sanct, "ElderShrineW", "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(-4.8, 0.36, 1.4), Vector3(0.0, 80.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sanct, "ElderTotemL", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-5.8, 0.36, 3.6), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(sanct, "ElderTotemR", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(5.8, 0.36, 3.6), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(sanct, "ElderBanyanW", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(-8.2, 0.0, -5.6), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(sanct, "ElderBanyanE", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(8.2, 0.0, -5.6), Vector3(0.0, -34.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(sanct, "ElderBoulderW", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.6, 0.0, 2.8), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(sanct, "ElderBoulderE", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(7.6, 0.0, 2.8), Vector3(0.0, -24.0, 0.0), Vector3.ONE * 1.15)

	# Prasasti Wasiat Sesepuh 1966 (Interactable #1)
	ChapterHelpers.spawn_box(sanct, "PrasastiStele", Vector3(0.0, 1.55, -4.6), Vector3(1.8, 2.1, 0.36), mat_volcanic, true)
	ChapterHelpers.spawn_box(sanct, "PrasastiFace", Vector3(0.0, 1.62, -4.40), Vector3(1.42, 1.55, 0.06), mat_prasasti, false)
	ChapterHelpers.spawn_interactable(sanct, "Int_ch7_petilasan_wasiat_1966", "Baca Wasiat Sesepuh Kalirejo 1966", "ch7_petilasan_wasiat_1966", Vector3(0.0, 1.4, -4.1), Vector3(2.4, 2.0, 2.0))

	# Tas Bekal & Baterai Senter Cadangan (Interactable #2)
	ChapterHelpers.spawn_interactable(sanct, "Int_ch7_petilasan_field_pack", "Ambil Bekal & Baterai Senter Cadangan", "ch7_petilasan_field_pack", Vector3(3.8, 1.0, 2.2), Vector3(2.0, 1.6, 1.8))

	# Cahaya hangat altar kemenyan Sesepuh 1966
	var l_sanct: OmniLight3D = OmniLight3D.new()
	l_sanct.position = Vector3(0.0, 2.35, -0.4)
	l_sanct.light_color = Color(1.0, 0.54, 0.20)
	l_sanct.light_energy = 1.95
	l_sanct.omni_range = 15.0
	l_sanct.shadow_enabled = false
	sanct.add_child(l_sanct)

	ChapterHelpers.apply_prop_cull(sanct, 52.0, 1.6, 22.0)
	ChapterHelpers.apply_prop_cull(root, 54.0, 1.6, 24.0)
