class_name Ch6DermagaBuilder
extends RefCounted

# Sub-Zona 6B (Bab 6 - Rawa Paku Bumi): Dermaga Perahu Tenggelam & Rawa Bakau (Akses Barat)
# Seluruh permukaan menggunakan tekstur PBR penuh (albedo + normal + ORM) dan prop GLB resmi.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch6DermagaSubZone"
	parent.add_child(root)

	var mat_plank: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/bridge_wood_planks.png", Color(0.62, 0.56, 0.50), 0.92, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/bridge_wood_planks_normal.png", "res://assets/textures/bridge_wood_planks_orm.png"
	)
	var mat_bark: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png", Color(0.66, 0.66, 0.60), 0.94, 0.0, Vector3(1.8, 1.8, 1.8),
		"res://assets/textures/mossy_bark_normal.png", "res://assets/textures/mossy_bark_orm.png"
	)
	var mat_mud: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_swamp_mud.png", Color(0.54, 0.52, 0.48), 0.82, 0.0, Vector3(3.0, 3.0, 3.0),
		"res://assets/textures/ch6_swamp_mud_normal.png", "res://assets/textures/ch6_swamp_mud_orm.png"
	)
	var mat_gate_wood: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/forbidden_gate_wood.png", Color(0.62, 0.56, 0.50), 0.90, 0.0, Vector3(1.5, 1.5, 1.5),
		"res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_orm.png"
	)
	var mat_journal: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_polhut_journal_1996.png", Color(0.88, 0.84, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)

	# 1. Gerbang Kembali ke Rawa Paku Bumi di z = +62
	var gy_ret: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var ret_gate: Node3D = Node3D.new()
	ret_gate.name = "Ch6DermagaReturnGate"
	ret_gate.position = Vector3(0.0, gy_ret, 62.0)
	root.add_child(ret_gate)
	ChapterHelpers.add_box(ret_gate, "PostL", Vector3(-1.95, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_bark, true)
	ChapterHelpers.add_box(ret_gate, "PostR", Vector3(1.95, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mat_bark, true)
	ChapterHelpers.add_box(ret_gate, "Beam", Vector3(0.0, 3.25, 0.0), Vector3(4.5, 0.28, 0.34), mat_plank, false)
	ChapterHelpers.place_glb(ret_gate, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", "RetLantern", Vector3(0.0, 2.75, -0.32), 0.0, 1.15)
	var l_ret: OmniLight3D = OmniLight3D.new()
	l_ret.position = Vector3(0.0, 2.65, -0.55)
	l_ret.light_color = Color(1.0, 0.58, 0.24)
	l_ret.light_energy = 1.45
	l_ret.omni_range = 9.0
	l_ret.shadow_enabled = false
	ret_gate.add_child(l_ret)
	ChapterHelpers.add_interactable(
		ret_gate, "ch6_return_hub_from_dermaga",
		"Kembali ke Rawa Paku Bumi",
		Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4)
	)

	# 2. Jembatan dermaga panjang di atas lumpur rawa (z = 52..-18)
	for zi in range(-18, 54, 6):
		var zf: float = float(zi)
		var py: float = TerrainBuilder.height_at(0.0, zf, false)
		ChapterHelpers.add_box(root, "JettyPlank_%d" % zi, Vector3(0.0, py + 0.22, zf), Vector3(3.0, 0.14, 5.9), mat_plank, true)
		ChapterHelpers.add_box(root, "PilingL_%d" % zi, Vector3(-1.45, py + 0.35, zf), Vector3(0.22, 1.4, 0.22), mat_bark, true)
		ChapterHelpers.add_box(root, "PilingR_%d" % zi, Vector3(1.45, py + 0.35, zf), Vector3(0.22, 1.4, 0.22), mat_bark, true)
		if zi % 18 == 0:
			ChapterHelpers.place_glb(root, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", "Ward_%d" % zi, Vector3(-1.55 if zi % 36 == 0 else 1.55, py + 0.92, zf), 0.0, 1.0)

	# 3. Dermaga Utama Perahu Tenggelam di z = -30
	var dy: float = TerrainBuilder.height_at(0.0, -30.0, false)
	var pier: Node3D = Node3D.new()
	pier.name = "DermagaPerahuTenggelam"
	pier.position = Vector3(0.0, dy, -30.0)
	root.add_child(pier)

	# Lantai dermaga luas & gundukan lumpur rawa di sekitar
	ChapterHelpers.add_box(pier, "PierPlatform", Vector3(0.0, 0.22, 0.0), Vector3(12.2, 0.24, 9.6), mat_plank, true)
	ChapterHelpers.add_box(pier, "MudBankW", Vector3(-8.4, -0.05, -2.5), Vector3(5.6, 0.55, 7.5), mat_mud, false)
	ChapterHelpers.add_box(pier, "MudBankE", Vector3(8.4, -0.05, -1.5), Vector3(5.6, 0.55, 7.5), mat_mud, false)

	# Gubuk penjaga dermaga terbuka di sisi barat
	ChapterHelpers.add_box(pier, "ShedPost1", Vector3(-5.2, 1.7, -3.6), Vector3(0.24, 3.2, 0.24), mat_gate_wood, true)
	ChapterHelpers.add_box(pier, "ShedPost2", Vector3(-1.2, 1.7, -3.6), Vector3(0.24, 3.2, 0.24), mat_gate_wood, true)
	ChapterHelpers.add_box(pier, "ShedPost3", Vector3(-5.2, 1.55, 0.4), Vector3(0.24, 2.9, 0.24), mat_gate_wood, true)
	ChapterHelpers.add_box(pier, "ShedPost4", Vector3(-1.2, 1.55, 0.4), Vector3(0.24, 2.9, 0.24), mat_gate_wood, true)
	ChapterHelpers.add_box(pier, "ShedRoof", Vector3(-3.2, 3.25, -1.6), Vector3(4.8, 0.20, 4.8), mat_plank, false)
	ChapterHelpers.add_box(pier, "ShedBackWall", Vector3(-3.2, 1.65, -3.6), Vector3(4.2, 3.0, 0.20), mat_gate_wood, true)

	# Perahu kayu tua tenggelam sebagian & pohon beringin rawa
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", "SunkenBoatA", Vector3(4.2, 0.05, -2.2), 28.0, 1.2)
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", "SunkenBoatB", Vector3(2.4, 0.18, 2.8), -16.0, 1.05)
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", "SwampBanyanW", Vector3(-8.8, 0.0, -3.5), 15.0, 1.25)
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", "PierLantern", Vector3(-1.2, 2.65, 0.4), 0.0, 1.15)
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch1/ch1_ritual_offering.glb", "PierOffering", Vector3(0.4, 0.34, -3.8), 10.0, 1.1)

	# Interactable #1: Catatan Penyeberangan Perahu 1966 di meja gubuk dermaga
	ChapterHelpers.add_box(pier, "DockCrate", Vector3(-3.2, 0.72, -2.4), Vector3(1.5, 0.85, 1.0), mat_gate_wood, true)
	ChapterHelpers.add_box(pier, "BoatLedger", Vector3(-3.2, 1.18, -2.4), Vector3(0.46, 0.06, 0.34), mat_journal, false)
	ChapterHelpers.add_interactable(
		pier, "ch6_dermaga_boat_ledger",
		"Periksa Catatan Penyeberangan Perahu 1966",
		Vector3(-3.2, 1.25, -2.4), Vector3(2.0, 1.5, 1.8)
	)

	# Interactable #2: Baterai & Bekal Perahu di sisi perahu kayu
	ChapterHelpers.place_glb(pier, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", "BoatSupplyPack", Vector3(2.8, 0.34, 1.6), 45.0, 1.1)
	ChapterHelpers.add_interactable(
		pier, "ch6_dermaga_lantern_oil",
		"Ambil Baterai & Bekal Perahu",
		Vector3(2.8, 1.0, 1.6), Vector3(2.0, 1.5, 1.8)
	)

	var l_pier: OmniLight3D = OmniLight3D.new()
	l_pier.position = Vector3(-1.2, 2.35, 0.4)
	l_pier.light_color = Color(1.0, 0.60, 0.24)
	l_pier.light_energy = 1.75
	l_pier.omni_range = 13.0
	l_pier.shadow_enabled = false
	pier.add_child(l_pier)

	ChapterHelpers.apply_prop_cull(pier, 84.0, 1.2, 46.0)
