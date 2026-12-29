class_name Ch3SendangBuilder
extends RefCounted

# Sub-Zona 3B (Bab 3 - Dukuh Sela): Pemakaman Tua & Sendang Keramat (Timur)
# Area eksplorasi pemakaman berkabut & mata air sendang 1966 terhubung bolak-balik ke Alun-Alun.


static func build(parent: Node3D) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "Ch3PemakamanSendang"
	parent.add_child(root)

	var lanterns: Array[OmniLight3D] = []

	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/gate_volcanic_stone.jpg",
		"res://assets/textures/mossy_boulder.png",
		Color(0.76, 0.78, 0.74), 0.94, 0.0, Vector3(2.2, 2.2, 2.2), true
	)
	var mat_tugu: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/tugu_batas_stone.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.78, 0.78, 0.74), 0.92, 0.0, Vector3(1.5, 1.5, 1.5), true
	)
	var mat_wet_rock: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/cave_rock_wet.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.68, 0.72, 0.70), 0.62, 0.04, Vector3(2.5, 2.5, 2.5), true
	)
	var mat_root_bark: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/sacred_root_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.74, 0.70, 0.64), 0.92, 0.0, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_water: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/swamp_water.png",
		"res://assets/textures/cave_rock_wet.png",
		Color(0.24, 0.30, 0.28, 0.88), 0.16, 0.08, Vector3(3.0, 3.0, 3.0), false
	)
	mat_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# 1. GAPURA BATU PEMAKAMAN (KEMBALI KE ALUN-ALUN DUKUH SELA) di (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "GapuraPemakamanDukuhSela"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PillarL", Vector3(-2.7, 2.1, 0.0), Vector3(0.75, 4.2, 0.75), mat_stone, true)
	ChapterHelpers.spawn_box(gate, "PillarR", Vector3(2.7, 2.1, 0.0), Vector3(0.75, 4.2, 0.75), mat_stone, true)
	ChapterHelpers.spawn_box(gate, "Lintel", Vector3(0.0, 4.1, 0.0), Vector3(6.6, 0.55, 0.85), mat_stone, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 4.1, -0.48), "JALAN KEMBALI\nALUN-ALUN DUKUH SELA", 180.0)
	ChapterHelpers.spawn_glb(gate, "WardL", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-1.3, 3.7, -0.4), Vector3.ZERO, Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(gate, "WardR", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(1.3, 3.7, -0.4), Vector3.ZERO, Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-2.3, 2.8, -0.4), Vector3.ZERO, Vector3.ONE * 1.1)
	var l_gate: OmniLight3D = ChapterHelpers.spawn_local_light(gate, "CemeteryGateLight", Vector3(0.0, 3.1, -0.6), Color(0.98, 0.56, 0.24), 1.30, 13.0)
	lanterns.append(l_gate)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3ReturnHubFromSendang",
		"Kembali ke Alun-Alun Dukuh Sela",
		"ch3_return_hub_from_sendang",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. KOMPLEKS MAKAM TUA DUKUH SELA (16 Kijing & Nisan Batu Berlumut)
	var graves_root: Node3D = Node3D.new()
	graves_root.name = "KompleksMakamTua"
	root.add_child(graves_root)
	var grave_coords: Array[Vector2] = [
		Vector2(-8.5, 44.0), Vector2(-13.5, 41.0), Vector2(-9.2, 34.0), Vector2(-14.2, 30.5),
		Vector2(-8.8, 22.0), Vector2(-13.0, 17.5), Vector2(-9.5, 8.5), Vector2(-14.5, 4.0),
		Vector2(8.5, 42.0), Vector2(13.5, 38.0), Vector2(9.2, 31.0), Vector2(14.0, 26.5),
		Vector2(8.8, 18.0), Vector2(13.2, 13.0), Vector2(9.0, 4.5), Vector2(13.8, -1.5),
	]
	for gi: int in range(grave_coords.size()):
		var gp: Vector2 = grave_coords[gi]
		var gy: float = TerrainBuilder.height_at(gp.x, gp.y, false)
		var g_node: Node3D = Node3D.new()
		g_node.name = "Makam_%d" % gi
		g_node.position = Vector3(gp.x, gy, gp.y)
		g_node.rotation_degrees.y = -8.0 + float((gi * 7) % 17)
		graves_root.add_child(g_node)
		# Kijing batu rendah + nisan kepala & kaki
		ChapterHelpers.spawn_box(g_node, "Kijing", Vector3(0.0, 0.22, 0.0), Vector3(0.95, 0.44, 2.05), mat_stone, true)
		var nisan_h: MeshInstance3D = ChapterHelpers.spawn_box(g_node, "NisanHead", Vector3(0.0, 0.68, -0.78), Vector3(0.32, 0.68, 0.16), mat_tugu, false)
		nisan_h.rotation_degrees.z = -4.0 + float(gi % 3) * 3.5
		ChapterHelpers.spawn_box(g_node, "NisanFoot", Vector3(0.0, 0.56, 0.78), Vector3(0.26, 0.46, 0.14), mat_tugu, false)
		if gi % 5 == 0:
			ChapterHelpers.spawn_glb(g_node, "Offering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.44, 0.15), Vector3.ZERO, Vector3(0.92, 0.92, 0.92))

	# Tembok keliling batu pendek & gerbang tengah pemakaman
	for wi: int in range(5):
		var wz: float = 46.0 - float(wi) * 12.0
		var wyl: float = TerrainBuilder.height_at(-17.5, wz, false)
		var wyr: float = TerrainBuilder.height_at(17.5, wz, false)
		ChapterHelpers.spawn_box(graves_root, "WallL_%d" % wi, Vector3(-17.5, wyl + 0.65, wz), Vector3(0.45, 1.3, 8.5), mat_stone, true)
		ChapterHelpers.spawn_box(graves_root, "WallR_%d" % wi, Vector3(17.5, wyr + 0.65, wz), Vector3(0.45, 1.3, 8.5), mat_stone, true)

	# 3. SENDANG KERAMAT 1966 & PETILASAN BATU di (0, -34)
	var sendang_y: float = TerrainBuilder.height_at(0.0, -34.0, false)
	var sendang: Node3D = Node3D.new()
	sendang.name = "SendangKeramat1966"
	sendang.position = Vector3(0.0, sendang_y, -34.0)
	root.add_child(sendang)

	# Kolam sendang batu berlumut + permukaan air tenang
	ChapterHelpers.spawn_box(sendang, "PoolRimN", Vector3(0.0, 0.38, -5.2), Vector3(11.0, 0.85, 0.9), mat_wet_rock, true)
	ChapterHelpers.spawn_box(sendang, "PoolRimS", Vector3(0.0, 0.28, 5.2), Vector3(11.0, 0.58, 0.9), mat_wet_rock, true)
	ChapterHelpers.spawn_box(sendang, "PoolRimW", Vector3(-5.2, 0.35, 0.0), Vector3(0.9, 0.76, 10.6), mat_wet_rock, true)
	ChapterHelpers.spawn_box(sendang, "PoolRimE", Vector3(5.2, 0.35, 0.0), Vector3(0.9, 0.76, 10.6), mat_wet_rock, true)
	ChapterHelpers.spawn_box(sendang, "WaterSurface", Vector3(0.0, 0.12, 0.0), Vector3(9.8, 0.08, 9.8), mat_water, false)

	# Akar beringin kuno melengkung di belakang sendang
	for ai: int in range(4):
		var ax: float = -4.2 + float(ai) * 2.8
		var root_col: MeshInstance3D = ChapterHelpers.spawn_box(sendang, "BanyanRoot_%d" % ai, Vector3(ax, 2.4, -6.6), Vector3(0.68, 5.2, 0.72), mat_root_bark, true)
		root_col.rotation_degrees = Vector3(12.0, 0.0, -8.0 + float(ai) * 5.0)

	# Shrine batu & Prasasti 1966 di sisi utara sendang
	ChapterHelpers.spawn_glb(sendang, "ShrineL", "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(-3.4, 0.0, -6.0), Vector3(0.0, 22.0, 0.0), Vector3(1.25, 1.25, 1.25))
	ChapterHelpers.spawn_glb(sendang, "ShrineR", "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(3.4, 0.0, -6.0), Vector3(0.0, -22.0, 0.0), Vector3(1.25, 1.25, 1.25))
	ChapterHelpers.spawn_box(sendang, "PrasastiStele", Vector3(0.0, 1.15, 5.8), Vector3(1.35, 2.25, 0.42), mat_tugu, true)
	_spawn_signboard(sendang, "PrasastiText", Vector3(0.0, 1.45, 6.08), "SENDANG SELA\n1966 - 18:15", 0.0)
	ChapterHelpers.spawn_glb(sendang, "SendangOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.05, 6.8), Vector3.ZERO, Vector3(1.25, 1.25, 1.25))
	ChapterHelpers.spawn_glb(sendang, "SendangCauldron", "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(0.0, 0.05, 7.6), Vector3.ZERO, Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sendang, "SendangLanternL", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-5.8, 0.0, 5.2), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(sendang, "SendangLanternR", "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(5.8, 0.0, 5.2), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(sendang, "SendangRuinW", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-6.6, 0.0, -5.8), Vector3(0.0, 26.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sendang, "SendangRuinE", "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(6.6, 0.0, -5.8), Vector3(0.0, -26.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(sendang, "SendangBanyan", "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(0.0, 0.0, -8.2), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.2)
	ChapterHelpers.spawn_glb(sendang, "SendangWardL", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-3.4, 1.4, -5.6), Vector3.ZERO, Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(sendang, "SendangWardR", "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(3.4, 1.4, -5.6), Vector3.ZERO, Vector3.ONE * 1.0)
	var l_sendang: OmniLight3D = ChapterHelpers.spawn_local_light(sendang, "SendangEmberLight", Vector3(0.0, 2.1, 6.6), Color(0.95, 0.44, 0.20), 1.45, 15.0)
	lanterns.append(l_sendang)

	# 4. INTERACTABLE SUB-ZONA 3B: Prasasti Sendang 1966 + Lentera Rusak Pak Darma
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3SendangPrasasti",
		"Periksa Prasasti & Petilasan Sendang 1966",
		"ch3_sendang_prasasti",
		Vector3(0.0, sendang_y + 1.15, -27.2),
		Vector3(2.0, 2.0, 1.6),
		null,
		true,
		false
	)
	var dl_y: float = TerrainBuilder.height_at(-6.2, -29.5, false)
	ChapterHelpers.spawn_glb(root, "DarmaBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-6.2, dl_y + 0.05, -29.5), Vector3(0.0, 35.0, 0.0), Vector3(1.25, 1.25, 1.25))
	ChapterHelpers.spawn_glb(root, "DarmaSeniorPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-5.6, dl_y, -28.8), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.08)
	ChapterHelpers.spawn_glb(root, "DarmaSeniorLog", "res://assets/models/darma_logbook.glb", Vector3(-6.5, dl_y + 0.05, -29.1), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch3SendangDarmaBag",
		"Periksa Lentera Rusak & Catatan Senior",
		"ch3_sendang_darma_bag",
		Vector3(-6.2, dl_y + 0.65, -29.5),
		Vector3(1.5, 1.2, 1.5),
		null,
		true,
		false
	)

	# Pickup survival opsional
	ChapterHelpers.spawn_survival_pickup(root, "Ch3SendangMushroom", Vector3(7.2, TerrainBuilder.height_at(7.2, -16.0, false), -16.0), "mushroom", "Ambil Jamur Hutan Pemakaman", 0.3)
	# Variasi prop alam & petilasan sendang (anti repetitif)
	ChapterHelpers.spawn_glb(root, "SendangBoulderW", "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-7.6, TerrainBuilder.height_at(-7.6, -24.0, false), -24.0), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "SendangBoulderE", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(7.8, TerrainBuilder.height_at(7.8, -32.0, false), -32.0), Vector3(0.0, -48.0, 0.0), Vector3.ONE * 1.10)
	ChapterHelpers.spawn_glb(root, "SendangStump", "res://assets/models/nature/nat_buttress_stump.glb", Vector3(-8.2, TerrainBuilder.height_at(-8.2, 8.0, false), 8.0), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.25)
	ChapterHelpers.spawn_glb(root, "SendangPulleyBucket", "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3(4.6, TerrainBuilder.height_at(4.6, -29.2, false), -29.2), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(root, "SendangTwigTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(6.4, TerrainBuilder.height_at(6.4, 24.0, false), 24.0), Vector3(0.0, -40.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(root, "SendangBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-3.8, TerrainBuilder.height_at(-3.8, -26.5, false), -26.5), Vector3(0.0, 55.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "SendangTotemW", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-6.8, TerrainBuilder.height_at(-6.8, 36.0, false), 36.0), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(root, "SendangFallenLog", "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(7.4, TerrainBuilder.height_at(7.4, 10.0, false), 10.0), Vector3(0.0, -45.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(root, "SendangMidBoulder", "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(-7.8, TerrainBuilder.height_at(-7.8, -6.0, false), -6.0), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_survival_pickup(root, "Ch3SendangWater", Vector3(5.8, TerrainBuilder.height_at(5.8, -28.0, false), -28.0), "bamboo_water", "Ambil Air Bambu Tepi Sendang", -0.4)

	ChapterHelpers.apply_prop_cull(sendang, 62.0, 1.4, 28.0)
	ChapterHelpers.apply_prop_cull(graves_root, 58.0, 1.2, 28.0)
	ChapterHelpers.apply_prop_cull(root, 62.0, 1.2, 30.0)
	return {"village_lanterns": lanterns}


static func _spawn_signboard(parent: Node3D, node_name: String, pos: Vector3, text: String, rot_y_deg: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.name = node_name
	lbl.text = text
	lbl.position = pos
	lbl.rotation_degrees.y = rot_y_deg
	lbl.font_size = 34
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.95, 0.89, 0.76)
	lbl.outline_modulate = Color(0.10, 0.08, 0.06)
	lbl.outline_size = 8
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	parent.add_child(lbl)
