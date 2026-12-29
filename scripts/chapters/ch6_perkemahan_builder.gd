class_name Ch6PerkemahanBuilder
extends RefCounted

# Sub-Zona 6A (Bab 6 - Rawa Paku Bumi): Perkemahan Survei Polhut 1996 (Akses Timur)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch6PerkemahanSubZone"
	parent.add_child(root)

	var mat_plank: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/bridge_wood_planks.png", "res://assets/textures/bridge_wood_planks.png", Color(0.66, 0.60, 0.54), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_normal.png")
	var mat_gate_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/forbidden_gate_wood.png", "res://assets/textures/forbidden_gate_wood.png", Color(0.64, 0.58, 0.52), 0.90, 0.0, Vector3(1.6, 1.6, 1.6), false, "res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_normal.png")
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_petilasan_stone.png", "res://assets/textures/ch6_petilasan_stone.png", Color(0.68, 0.68, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), false, "res://assets/textures/ch6_petilasan_stone_normal.png", "res://assets/textures/ch6_petilasan_stone_normal.png")
	var mat_boulder: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_boulder.png", "res://assets/textures/mossy_boulder.png", Color(0.66, 0.68, 0.62), 0.94, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/mossy_boulder_normal.png", "res://assets/textures/mossy_boulder_normal.png")
	var mat_sign: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_swamp_warning_sign.png", "res://assets/textures/ch6_swamp_warning_sign.png", Color(0.86, 0.84, 0.80), 0.86, 0.0, Vector3(1.0, 1.0, 1.0), false)

	# 1. Gerbang Kembali ke Rawa Paku Bumi di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch6CampReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.spawn_box(ret_gate, "PostL", Vector3(-1.95, 1.65, 0.0), Vector3(0.30, 3.3, 0.30), mat_gate_wood, true)
	ChapterHelpers.spawn_box(ret_gate, "PostR", Vector3(1.95, 1.65, 0.0), Vector3(0.30, 3.3, 0.30), mat_gate_wood, true)
	ChapterHelpers.spawn_box(ret_gate, "Beam", Vector3(0.0, 3.25, 0.0), Vector3(4.5, 0.28, 0.34), mat_plank, false)
	ChapterHelpers.spawn_box(ret_gate, "SignBoard", Vector3(0.0, 2.75, -0.20), Vector3(2.4, 0.56, 0.08), mat_sign, false)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.65, -0.55)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.spawn_interactable(ret_gate, "Int_ch6_return_hub_from_camp", "Kembali ke Rawa Paku Bumi", "ch6_return_hub_from_camp", Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))

	# 2. Titian papan kayu melintasi rawa berlumpur (z = 52..-14)
	for zi in range(-14, 54, 6):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.spawn_box(root, "Boardwalk_%d" % zi, Vector3(0.0, py + 0.16, zf), Vector3(2.8, 0.12, 5.8), mat_plank, true)
		ChapterHelpers.spawn_box(root, "StiltL_%d" % zi, Vector3(-1.25, py - 0.15, zf), Vector3(0.20, 0.70, 0.20), mat_gate_wood, false)
		ChapterHelpers.spawn_box(root, "StiltR_%d" % zi, Vector3(1.25, py - 0.15, zf), Vector3(0.20, 0.70, 0.20), mat_gate_wood, false)
		if zi % 18 == 0:
			ChapterHelpers.spawn_glb(root, "Totem_%d" % zi, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-3.4 if zi % 36 == 0 else 3.4, py, zf), Vector3(0.0, float(zi * 5), 0.0), Vector3.ONE * 1.1)

	# 3. Pulau Perkemahan Survei Regu Polhut 1996 di z = -30
	var cy: float = TerrainBuilder.height_at(0.0, -30.0, false)
	var camp: Node3D = Node3D.new()
	camp.name = "PulauPerkemahan1996"
	camp.position = Vector3(0.0, cy, -30.0)
	root.add_child(camp)

	# Dek kayu kamp & batu pembatas
	ChapterHelpers.spawn_box(camp, "CampDeck", Vector3(0.0, 0.14, 0.0), Vector3(11.6, 0.24, 10.4), mat_plank, true)
	ChapterHelpers.spawn_box(camp, "CampStoneN", Vector3(0.0, 0.55, -5.6), Vector3(6.2, 1.1, 1.4), mat_boulder, true)
	ChapterHelpers.spawn_box(camp, "CampStoneW", Vector3(-6.2, 0.50, -1.2), Vector3(1.6, 1.0, 5.2), mat_stone, true)
	ChapterHelpers.spawn_box(camp, "CampRoofPost1", Vector3(-3.8, 1.65, -3.2), Vector3(0.22, 3.1, 0.22), mat_gate_wood, true)
	ChapterHelpers.spawn_box(camp, "CampRoofPost2", Vector3(3.8, 1.65, -3.2), Vector3(0.22, 3.1, 0.22), mat_gate_wood, true)
	ChapterHelpers.spawn_box(camp, "CampRoofPost3", Vector3(-3.8, 1.50, 1.8), Vector3(0.22, 2.8, 0.22), mat_gate_wood, true)
	ChapterHelpers.spawn_box(camp, "CampRoofPost4", Vector3(3.8, 1.50, 1.8), Vector3(0.22, 2.8, 0.22), mat_gate_wood, true)
	ChapterHelpers.spawn_box(camp, "ShelterRoof", Vector3(0.0, 3.15, -0.7), Vector3(8.4, 0.18, 5.8), mat_plank, false)

	# Prop GLB puing survei Polhut 1996
	ChapterHelpers.spawn_glb(camp, "SurveyWreckA", "res://assets/models/props_ch6/ch6_polhut_survey_wreck.glb", Vector3(-1.8, 0.26, -1.2), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(camp, "CampBrazier", "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(0.0, 0.26, 2.8), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(camp, "BrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(1.6, 0.26, 0.8), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(camp, "PolhutPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(3.2, 0.26, -1.8), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(camp, "CampBanyan", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(7.4, 0.0, -4.6), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.1)

	# Meja lapangan bambu + Jurnal Komandan Regu 1996 (GLB PBR, Interactable #1)
	ChapterHelpers.spawn_glb(camp, "FieldTable", "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(0.6, 0.26, -1.6), Vector3(0.0, 0.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "FieldChair", "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(0.6, 0.26, -0.45), Vector3(0.0, 170.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(camp, "Journal1996", "res://assets/models/darma_logbook.glb", Vector3(0.6, 1.0, -1.6), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(camp, "CampRadioHT", "res://assets/models/radio_ht.glb", Vector3(1.0, 1.0, -1.55), Vector3(0.0, -24.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(camp, "CampMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(0.2, 1.0, -1.45), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.15, 1.0, -1.8), Vector3(0.0, -8.0, 0.0), Vector3.ONE * 0.95)
	ChapterHelpers.spawn_interactable(camp, "Int_ch6_camp_radio_tape", "Periksa Jurnal Lapangan Komandan Regu 1996", "ch6_camp_radio_tape", Vector3(0.6, 1.15, -1.6), Vector3(2.0, 1.5, 1.8))

	# Ransel & Kotak P3K Regu 1996 (Interactable #2)
	ChapterHelpers.spawn_glb(camp, "CampMedkit", "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(3.2, 0.26, -1.1), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_interactable(camp, "Int_ch6_camp_field_med", "Ambil Ransel P3K Regu Polhut 1996", "ch6_camp_field_med", Vector3(3.2, 0.95, -1.8), Vector3(1.8, 1.5, 1.8))

	# Variasi prop perkemahan regu Polhut 1996 (GLB PBR, bebas tumpang tindih)
	ChapterHelpers.spawn_glb(camp, "CampLanternL", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-3.8, 2.68, 1.8), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampLanternR", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(3.8, 2.68, 1.8), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampKettle", "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(0.95, 0.26, 2.4), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.10)
	ChapterHelpers.spawn_glb(camp, "CampFieldPack2", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-3.8, 0.26, 0.6), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(camp, "CampBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-2.8, 0.26, 1.1), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.2, 0.26, 0.6), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(camp, "CampJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(-4.4, 0.26, -2.8), Vector3(0.0, 25.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(camp, "CampRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(4.6, 0.26, -3.2), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampWard", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-3.8, 2.1, -3.2), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(camp, "CampMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-3.4, 0.26, -1.4), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(camp, "CampStump", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(-7.2, 0.0, -4.8), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(camp, "CampFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(-5.8, 0.15, 4.2), Vector3(0.0, 48.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(camp, "CampSwampBoulder", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(6.2, 0.10, 3.6), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.15)
	# Api anglo hangat di depan perkemahan
	var l_camp: OmniLight3D = OmniLight3D.new()
	l_camp.position = Vector3(0.0, 1.65, 2.8)
	l_camp.light_color = Color(1.0, 0.54, 0.20)
	l_camp.light_energy = 1.85
	l_camp.omni_range = 13.0
	l_camp.shadow_enabled = false
	camp.add_child(l_camp)

	ChapterHelpers.apply_prop_cull(camp, 62.0, 1.4, 28.0)
