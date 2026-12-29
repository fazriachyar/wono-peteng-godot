class_name Ch6SumurBuilder
extends RefCounted

# Sub-Zona 6C (Bab 6 - Rawa Paku Bumi): Reruntuhan Candi & Sumur Darah Tua (Akses Timur Laut)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch6SumurSubZone"
	parent.add_child(root)

	var mat_volcanic: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.68, 0.66, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var mat_petilasan: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_petilasan_stone.png", "res://assets/textures/ch6_petilasan_stone.png", Color(0.66, 0.66, 0.62), 0.92, 0.0, Vector3(2.2, 2.2, 2.2), false, "res://assets/textures/ch6_petilasan_stone_normal.png", "res://assets/textures/ch6_petilasan_stone_normal.png")
	var mat_boulder: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_boulder.png", "res://assets/textures/mossy_boulder.png", Color(0.64, 0.66, 0.60), 0.94, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/mossy_boulder_normal.png", "res://assets/textures/mossy_boulder_normal.png")
	var mat_root_bark: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/sacred_root_bark.png", "res://assets/textures/sacred_root_bark.png", Color(0.62, 0.56, 0.50), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/sacred_root_bark_normal.png", "res://assets/textures/sacred_root_bark_normal.png")
	var mat_relief: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_pendopo_seal_relief.png", "res://assets/textures/ch6_pendopo_seal_relief.png", Color(0.84, 0.80, 0.72), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)

	# 1. Gerbang Kembali ke Rawa Paku Bumi di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch6SumurReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "CandiPillarL", Vector3(-2.1, 1.8, 0.0), Vector3(0.65, 3.6, 0.65), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "CandiPillarR", Vector3(2.1, 1.8, 0.0), Vector3(0.65, 3.6, 0.65), mat_volcanic, true)
	ChapterHelpers.spawn_box(ret_gate, "CandiCrownL", Vector3(-2.1, 3.85, 0.0), Vector3(0.45, 0.55, 0.45), mat_petilasan, false)
	ChapterHelpers.spawn_box(ret_gate, "CandiCrownR", Vector3(2.1, 3.85, 0.0), Vector3(0.45, 0.55, 0.45), mat_petilasan, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.5, -0.55)
	l_ret.light_color = Color(1.0, 0.52, 0.20)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch6_return_hub_from_sumur", "Kembali ke Rawa Paku Bumi", "ch6_return_hub_from_sumur", Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))

	# 2. Jalan batu candi berlumut sepanjang koridor (z = 50..-14)
	for zi in range(-14, 52, 7):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "StonePath_%d" % zi, Vector3(0.0, py + 0.06, zf), Vector3(3.4, 0.14, 5.4), mat_petilasan, false)
		if zi % 14 == 0:
			ChapterHelpers.spawn_box(root, "RuinStumpL_%d" % zi, Vector3(-3.6, py + 0.95, zf), Vector3(0.75, 1.9, 0.75), mat_volcanic, true)
			ChapterHelpers.spawn_box(root, "RuinStumpR_%d" % zi, Vector3(3.6, py + 0.95, zf), Vector3(0.75, 1.9, 0.75), mat_volcanic, true)
			if zi % 28 == 0:
				ChapterHelpers.spawn_glb(root, "RuinWard_%d" % zi, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-3.2 if zi == 0 else 3.2, py + 1.55, zf), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.0)

	# 3. Pelataran Reruntuhan Candi & Sumur Darah Tua di z = -30
	var sy: float = TerrainBuilder.height_at(0.0, -30.0, false)
	var ruin: Node3D = Node3D.new()
	ruin.name = "ReruntuhanSumurTua"
	ruin.position = Vector3(0.0, sy, -30.0)
	root.add_child(ruin)

	# Pelataran batu bertingkat
	ChapterHelpers.spawn_box(ruin, "CourtBase", Vector3(0.0, 0.14, 0.0), Vector3(14.0, 0.28, 13.0), mat_petilasan, true)
	ChapterHelpers.spawn_box(ruin, "CourtInner", Vector3(0.0, 0.34, 0.0), Vector3(9.4, 0.20, 8.8), mat_volcanic, true)

	# Tembok reruntuhan candi di sisi utara, barat, timur
	ChapterHelpers.spawn_box(ruin, "RuinWallN", Vector3(0.0, 1.95, -6.1), Vector3(11.0, 3.4, 0.85), mat_volcanic, true)
	ChapterHelpers.spawn_box(ruin, "RuinWallW", Vector3(-6.4, 1.45, -1.2), Vector3(0.85, 2.4, 8.2), mat_boulder, true)
	ChapterHelpers.spawn_box(ruin, "RuinWallE", Vector3(6.4, 1.45, -1.2), Vector3(0.85, 2.4, 8.2), mat_boulder, true)
	ChapterHelpers.spawn_box(ruin, "RootArch", Vector3(-3.8, 2.4, -5.4), Vector3(1.1, 3.6, 1.1), mat_root_bark, true)

	# Prop GLB utama: Sumur Darah Tua, Penjaga Candi, Altar Batu, Paku Bumi, Anglo Api
	ChapterHelpers.spawn_glb(ruin, "AncientWell", "res://assets/models/props_ch6/ch6_ancient_blood_well.glb", Vector3(0.0, 0.44, -0.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(ruin, "GuardianL", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(-3.8, 0.28, 4.4), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "GuardianR", "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(3.8, 0.28, 4.4), Vector3(0.0, -15.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "StoneAltar", "res://assets/models/props_ch6/ch6_east_stone_altar.glb", Vector3(0.0, 0.44, -4.4), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "OldStake", "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(-4.2, 0.44, -2.4), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "BrazierL", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-2.6, 0.44, 1.8), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "BrazierR", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(2.6, 0.44, 1.8), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "AltarOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(3.6, 0.44, -2.6), Vector3(0.0, -20.0, 0.0), Vector3.ONE * 1.15)
	# Variasi prop reruntuhan candi, pedupaan, lentera batu, dan beringin tua (GLB PBR)
	ChapterHelpers.spawn_glb(ruin, "CandiRuinNW", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-5.8, 0.28, -5.2), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "CandiRuinNE", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(5.8, 0.28, -5.2), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "IncenseCauldron", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(0.0, 0.44, -2.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(ruin, "ShrinePillarL", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-4.6, 0.28, 1.2), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "ShrinePillarR", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(4.6, 0.28, 1.2), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "BannerPoleL", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-5.2, 0.28, -3.2), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(ruin, "BannerPoleR", "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(5.2, 0.28, -3.2), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(ruin, "CaveShrineE", "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(4.8, 0.44, -0.6), Vector3(0.0, -80.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(ruin, "WellBucket", "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3(1.45, 0.44, -0.2), Vector3(0.0, -35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(ruin, "RuinTotemL", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-5.4, 0.28, 4.2), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(ruin, "RuinTotemR", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(5.4, 0.28, 4.2), Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(ruin, "RuinBanyanNW", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(-8.4, 0.0, -5.8), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "RuinBanyanNE", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(8.2, 0.0, -4.6), Vector3(0.0, -40.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "RuinBoulderW", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.2, 0.0, 2.2), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "RuinBoulderE", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(7.4, 0.0, 1.8), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(ruin, "RuinFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(6.8, 0.0, 5.2), Vector3(0.0, 48.0, 0.0), Vector3.ONE * 1.12)

	# Interactable #1: Prasasti Relief Candi & Sumur Tua
	ChapterHelpers.spawn_box(ruin, "SealReliefSlab", Vector3(0.0, 2.05, -5.60), Vector3(2.6, 1.5, 0.16), mat_relief, false)
	ChapterHelpers.spawn_interactable(ruin, "Int_ch6_sumur_relief_1966", "Baca Prasasti Candi & Sumur Tua", "ch6_sumur_relief_1966", Vector3(0.0, 1.45, -4.4), Vector3(2.6, 1.8, 2.2))

	# Interactable #2: Bekal Sesajen & Obat Herbal
	ChapterHelpers.spawn_interactable(ruin, "Int_ch6_sumur_offering_charm", "Periksa Bekal Sesajen & Obat Herbal", "ch6_sumur_offering_charm", Vector3(3.6, 1.05, -2.6), Vector3(2.0, 1.5, 2.0))

	# Cahaya api anglo hangat menyinari sumur & relief
	var l_ruin: OmniLight3D = OmniLight3D.new()
	l_ruin.position = Vector3(0.0, 2.15, 0.8)
	l_ruin.light_color = Color(1.0, 0.50, 0.18)
	l_ruin.light_energy = 1.9
	l_ruin.omni_range = 14.0
	l_ruin.shadow_enabled = false
	ruin.add_child(l_ruin)

	ChapterHelpers.apply_prop_cull(ruin, 66.0, 1.4, 30.0)
