class_name Ch7Builder
extends RefCounted

# Arena Klimaks Final Chapter 7 — "Jantung Wono Peteng" (~140x140 m, berkabut pekat)
# - Pusat: Pendopo Segel Inti yang dililit Pohon Beringin Raksasa & Altar Segel
# - 3 Lentera Penanda Arah (ch7_lantern_1..3) + 1 cahaya inti altar (= 4 OmniLight3D total)
# - NPC sekutu dinamis berdasarkan flag Ch 3-5 + Pak Darma terikat di dekat altar
# - MultiMesh lingkar akar/batu luar untuk performa GLES3 Android
# - Boss Ch7EntityBoss ("Wujud Asli Penunggu Wono Peteng")


static func _spawn_ramp(parent: Node3D, node_name: String, from_pos: Vector3, to_pos: Vector3, width: float, mat: Material) -> void:
	var dir: Vector3 = to_pos - from_pos
	var length: float = dir.length()
	var mid: Vector3 = (from_pos + to_pos) * 0.5
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(width, 0.14, length)
	mi.mesh = bm
	mi.material_override = mat
	mi.transform = Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP), mid)
	parent.add_child(mi)

	var body: StaticBody3D = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(width, 0.18, length + 0.15)
	cs.shape = shape
	body.add_child(cs)
	mi.add_child(body)


static func _spawn_solid_root(parent: Node3D, node_name: String, from_pos: Vector3, to_pos: Vector3, radius_a: float, radius_b: float, mat: Material) -> void:
	var diff: Vector3 = to_pos - from_pos
	var length: float = diff.length()
	if length < 0.2:
		return
	var mid: Vector3 = (from_pos + to_pos) * 0.5
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = radius_b
	cyl.bottom_radius = radius_a
	cyl.height = length
	cyl.radial_segments = 8

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = cyl
	mi.material_override = mat
	var up_dir: Vector3 = diff.normalized()
	var ref_up: Vector3 = Vector3.FORWARD if absf(up_dir.dot(Vector3.UP)) > 0.94 else Vector3.UP
	var x_axis: Vector3 = ref_up.cross(up_dir).normalized()
	var z_axis: Vector3 = x_axis.cross(up_dir).normalized()
	mi.transform = Transform3D(Basis(x_axis, up_dir, z_axis), mid)
	parent.add_child(mi)

	var body: StaticBody3D = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = maxf(radius_a, radius_b) * 0.88
	shape.height = length
	cs.shape = shape
	body.add_child(cs)
	mi.add_child(body)


static func _build_outer_ring_multimesh(hub: Node3D, banyan_mat: Material, stone_mat: Material) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 701966

	# 32 tunggul / akar luar melingkari kaldera arena (r = 35..46 m)
	var root_mesh: CylinderMesh = CylinderMesh.new()
	root_mesh.top_radius = 0.24
	root_mesh.bottom_radius = 0.72
	root_mesh.height = 5.4
	root_mesh.radial_segments = 7
	var root_mm: MultiMesh = MultiMesh.new()
	root_mm.transform_format = MultiMesh.TRANSFORM_3D
	root_mm.mesh = root_mesh
	root_mm.instance_count = 32
	for i: int in range(32):
		var ang: float = (float(i) / 32.0) * TAU + rng.randf_range(-0.06, 0.06)
		var rad: float = rng.randf_range(35.0, 44.5)
		var wx: float = cos(ang) * rad
		var wz: float = sin(ang) * rad
		# Sisakan celah masuk di gerbang selatan (x ~ 0, z > 30)
		if absf(wx) < 6.0 and wz > 28.0:
			wx += 8.5 if wx >= 0.0 else -8.5
		var wy: float = TerrainBuilder.height_at(wx, wz, false)
		var lean_x: float = rng.randf_range(-0.18, 0.18)
		var lean_z: float = rng.randf_range(-0.18, 0.18)
		var s_h: float = rng.randf_range(0.8, 1.65)
		var s_w: float = rng.randf_range(0.85, 1.35)
		var b: Basis = Basis.from_euler(Vector3(lean_x, rng.randf_range(0.0, TAU), lean_z)).scaled(Vector3(s_w, s_h, s_w))
		root_mm.set_instance_transform(i, Transform3D(b, Vector3(wx, wy + 2.0 * s_h, wz)))
	var root_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	root_mmi.name = "Ch7OuterRootsMM"
	root_mmi.multimesh = root_mm
	root_mmi.material_override = banyan_mat
	root_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root_mmi.visibility_range_end = 74.0
	root_mmi.visibility_range_end_margin = 6.0
	hub.add_child(root_mmi)

	# 28 batu berlumut luar
	var rock_mesh: BoxMesh = BoxMesh.new()
	rock_mesh.size = Vector3(2.4, 1.5, 2.0)
	var rock_mm: MultiMesh = MultiMesh.new()
	rock_mm.transform_format = MultiMesh.TRANSFORM_3D
	rock_mm.mesh = rock_mesh
	rock_mm.instance_count = 28
	for j: int in range(28):
		var ang2: float = (float(j) / 28.0) * TAU + rng.randf_range(-0.08, 0.08)
		var rad2: float = rng.randf_range(29.0, 42.0)
		var rx: float = cos(ang2) * rad2
		var rz: float = sin(ang2) * rad2
		if absf(rx) < 5.5 and rz > 26.0:
			rx += 7.5 if rx >= 0.0 else -7.5
		var ry: float = TerrainBuilder.height_at(rx, rz, false)
		var rs: Vector3 = Vector3(rng.randf_range(0.75, 1.55), rng.randf_range(0.65, 1.6), rng.randf_range(0.75, 1.45))
		var rb: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.12, 0.12))).scaled(rs)
		rock_mm.set_instance_transform(j, Transform3D(rb, Vector3(rx, ry + 0.35 * rs.y, rz)))
	var rock_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rock_mmi.name = "Ch7OuterStonesMM"
	rock_mmi.multimesh = rock_mm
	rock_mmi.material_override = stone_mat
	rock_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock_mmi.visibility_range_end = 70.0
	rock_mmi.visibility_range_end_margin = 6.0
	hub.add_child(rock_mmi)


static func build(world_root: Node3D) -> void:
	var hub: Node3D = Node3D.new()
	hub.name = "Ch7HeartSanctum"
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	hub.position = Vector3(0.0, base_y, 0.0)
	world_root.add_child(hub)

	var banyan_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_banyan_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.32, 0.30, 0.27), 0.86, 0.0, Vector3(2.4, 2.4, 1.0), true,
		"res://assets/textures/ch7_banyan_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)
	var cliff_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/cliff_rock_dark.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.30, 0.32, 0.35), 0.78, 0.03, Vector3(2.5, 2.5, 1.0), true,
		"res://assets/textures/cliff_rock_dark_normal.png",
		"res://assets/textures/cliff_rock_dark_normal.png"
	)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.36, 0.40, 0.36), 0.80, 0.02, Vector3(2.2, 2.2, 1.0), true,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_wood_aged.png",
		"res://assets/textures/village_wood_aged.png",
		Color(0.38, 0.32, 0.26), 0.82, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/forbidden_gate_wood_normal.png",
		"res://assets/textures/forbidden_gate_wood_normal.png"
	)
	var roof_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png",
		"res://assets/textures/house_roof_tile.png",
		Color(0.32, 0.27, 0.24), 0.84, 0.0, Vector3(2.6, 2.6, 1.0), true,
		"res://assets/textures/house_roof_tile_normal.png",
		"res://assets/textures/house_roof_tile_normal.png"
	)
	var leaf_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/jungle_leaf_alpha.png",
		"res://assets/textures/jungle_leaf_alpha.png",
		Color(0.16, 0.24, 0.17), 0.88, 0.0, Vector3(3.0, 3.0, 1.0), true
	)
	var rune_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_seal_rune.png",
		"res://assets/textures/bus_stop_sign.png",
		Color(0.92, 0.62, 0.34), 0.42, 0.18
	)
	rune_mat.emission_enabled = true
	rune_mat.emission = Color(0.90, 0.22, 0.14)
	rune_mat.emission_energy_multiplier = 1.35
	rune_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# === 1. PENDOPO SEGEL INTI (16x16 m) + 8 PILAR SOLID (Stealth Cover!) ===
	ChapterHelpers.spawn_box(hub, "PendopoFloor", Vector3(0.0, 0.18, 0.0), Vector3(16.0, 0.36, 16.0), cliff_mat, true)
	_spawn_ramp(hub, "PendopoRampS", Vector3(0.0, -0.04, 10.1), Vector3(0.0, 0.34, 7.9), 4.2, stone_mat)
	# Sisi utara tertutup batang beringin; ramp barat/timur digeser ke z=+4 agar tidak tertabrak akar banir
	_spawn_ramp(hub, "PendopoRampW", Vector3(-10.1, -0.04, 4.0), Vector3(-7.9, 0.34, 4.0), 3.6, stone_mat)
	_spawn_ramp(hub, "PendopoRampE", Vector3(10.1, -0.04, 4.0), Vector3(7.9, 0.34, 4.0), 3.6, stone_mat)

	var pillar_coords: Array[Vector2] = [
		Vector2(-6.6, -6.6), Vector2(0.0, -6.6), Vector2(6.6, -6.6),
		Vector2(-6.6, 0.0), Vector2(6.6, 0.0),
		Vector2(-6.6, 6.6), Vector2(0.0, 6.6), Vector2(6.6, 6.6),
	]
	for pi: int in range(pillar_coords.size()):
		var pc: Vector2 = pillar_coords[pi]
		ChapterHelpers.spawn_box(hub, "PendopoPillarBase_%d" % pi, Vector3(pc.x, 0.56, pc.y), Vector3(1.02, 0.42, 1.02), stone_mat, false)
		ChapterHelpers.spawn_box(hub, "PendopoPillar_%d" % pi, Vector3(pc.x, 2.76, pc.y), Vector3(0.72, 4.8, 0.72), wood_mat, true)

	# Balok & atap joglo bertingkat (tanpa collision)
	ChapterHelpers.spawn_box(hub, "PendopoRoofLower", Vector3(0.0, 5.45, 0.0), Vector3(18.2, 0.55, 18.2), roof_mat, false)
	ChapterHelpers.spawn_box(hub, "PendopoRoofMid", Vector3(0.0, 6.45, 0.0), Vector3(12.6, 1.35, 12.6), roof_mat, false)
	ChapterHelpers.spawn_box(hub, "PendopoRoofCrown", Vector3(0.0, 7.65, 0.0), Vector3(6.4, 1.15, 6.4), roof_mat, false)

	# === 2. POHON BERINGIN RAKSASA MELILIT PENDOPO ===
	var banyan_root: Node3D = Node3D.new()
	banyan_root.name = "GiantBanyanTree"
	hub.add_child(banyan_root)

	var trunk_cyl: CylinderMesh = CylinderMesh.new()
	trunk_cyl.top_radius = 1.9
	trunk_cyl.bottom_radius = 2.7
	trunk_cyl.height = 16.0
	trunk_cyl.radial_segments = 14
	var trunk_mi: MeshInstance3D = MeshInstance3D.new()
	trunk_mi.name = "BanyanTrunk"
	trunk_mi.mesh = trunk_cyl
	trunk_mi.position = Vector3(0.0, 7.8, -7.2)
	trunk_mi.material_override = banyan_mat
	banyan_root.add_child(trunk_mi)
	var trunk_body: StaticBody3D = StaticBody3D.new()
	trunk_body.collision_layer = 1
	trunk_body.collision_mask = 0
	var trunk_cs: CollisionShape3D = CollisionShape3D.new()
	var trunk_shape: CylinderShape3D = CylinderShape3D.new()
	trunk_shape.radius = 2.45
	trunk_shape.height = 15.0
	trunk_cs.shape = trunk_shape
	trunk_body.add_child(trunk_cs)
	trunk_mi.add_child(trunk_body)

	# Kanopi lebar di atas pendopo
	var canopy_offsets: Array[Vector4] = [
		Vector4(0.0, 15.8, -5.0, 8.8),
		Vector4(-7.5, 14.5, -6.5, 6.4),
		Vector4(7.5, 14.5, -6.5, 6.4),
		Vector4(0.0, 14.2, 2.2, 6.0),
	]
	for ci: int in range(canopy_offsets.size()):
		var co: Vector4 = canopy_offsets[ci]
		var csp: SphereMesh = SphereMesh.new()
		csp.radius = co.w
		csp.height = co.w * 0.85
		csp.radial_segments = 10
		csp.rings = 6
		var cmi: MeshInstance3D = MeshInstance3D.new()
		cmi.name = "BanyanCanopy_%d" % ci
		cmi.mesh = csp
		cmi.position = Vector3(co.x, co.y, co.z)
		cmi.material_override = leaf_mat
		banyan_root.add_child(cmi)

	# 8 akar banir & akar gantung besar melilit pendopo dan menyebar ke radius 12..28 m (cover stealth solid!)
	var root_specs: Array = [
		[Vector3(-1.8, 3.6, -6.2), Vector3(-13.5, 0.2, 2.0), 0.78, 0.42],
		[Vector3(1.8, 3.6, -6.2), Vector3(13.5, 0.2, 2.0), 0.78, 0.42],
		[Vector3(-2.1, 4.4, -7.8), Vector3(-16.5, 0.2, -16.5), 0.84, 0.46],
		[Vector3(2.1, 4.4, -7.8), Vector3(16.5, 0.2, -16.5), 0.84, 0.46],
		[Vector3(-1.2, 6.8, -5.0), Vector3(-8.4, 0.3, 12.6), 0.62, 0.36],
		[Vector3(1.2, 6.8, -5.0), Vector3(8.4, 0.3, 12.6), 0.62, 0.36],
		[Vector3(-2.2, 2.8, -8.5), Vector3(-24.0, 0.1, -6.5), 0.76, 0.40],
		[Vector3(2.2, 2.8, -8.5), Vector3(24.0, 0.1, -6.5), 0.76, 0.40],
	]
	for ri: int in range(root_specs.size()):
		var rs: Array = root_specs[ri]
		_spawn_solid_root(banyan_root, "BanyanRoot_%d" % ri, rs[0] as Vector3, rs[1] as Vector3, float(rs[2]), float(rs[3]), banyan_mat)
	ChapterHelpers.apply_prop_cull(banyan_root, 72.0, 0.85, 42.0)

	# === 3. ALTAR SEGEL INTI & RUNE ===
	ChapterHelpers.spawn_box(hub, "AltarBase", Vector3(0.0, 0.91, -1.8), Vector3(2.4, 1.1, 1.8), stone_mat, true)
	var rune_mi: MeshInstance3D = MeshInstance3D.new()
	rune_mi.name = "AltarSealRune"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.6, 1.6)
	rune_mi.mesh = qm
	rune_mi.position = Vector3(0.0, 1.56, -1.05)
	rune_mi.rotation_degrees = Vector3(-48.0, 0.0, 0.0)
	rune_mi.material_override = rune_mat
	hub.add_child(rune_mi)

	var altar_int: Interactable = ChapterHelpers.spawn_interactable(
		hub, "Ch7SealAltarInteract", "Tebas / Aktifkan Altar Segel", "ch7_seal_altar",
		Vector3(0.0, 1.1, -1.8), Vector3(2.6, 1.4, 2.0), null, false, false
	)
	altar_int.interact_radius = 4.0

	# Cahaya 1/4: Inti Altar
	var altar_light: OmniLight3D = ChapterHelpers.spawn_local_light(
		hub, "Ch7AltarCoreLight", Vector3(0.0, 2.55, -1.4), Color(0.92, 0.28, 0.18), 0.85, 16.0
	)

	# === 4. TIGA LENTERA PENANDA ARAH (Cahaya 2/4, 3/4, 4/4 — Total 4 OmniLight3D!) ===
	var lantern_coords: Array[Vector2] = [
		Vector2(-22.0, 13.0), # Barat Daya
		Vector2(22.0, 13.0),  # Tenggara
		Vector2(0.0, -25.0),  # Utara di balik Beringin
	]
	var lantern_labels: Array[String] = [
		"Nyalakan Lentera Penanda Barat Daya",
		"Nyalakan Lentera Penanda Tenggara",
		"Nyalakan Lentera Penanda Utara",
	]
	var lantern_lights: Array[OmniLight3D] = []
	var lantern_mats: Array[StandardMaterial3D] = []
	var lantern_interacts: Array[Interactable] = []

	for li: int in range(lantern_coords.size()):
		var lc: Vector2 = lantern_coords[li]
		var ly: float = TerrainBuilder.height_at(lc.x, lc.y, false) - base_y
		var l_root: Node3D = Node3D.new()
		l_root.name = "Ch7Lantern_%d" % (li + 1)
		l_root.position = Vector3(lc.x, ly, lc.y)
		hub.add_child(l_root)

		ChapterHelpers.spawn_box(l_root, "Pedestal", Vector3(0.0, 0.72, 0.0), Vector3(0.92, 1.44, 0.92), stone_mat, true)
		ChapterHelpers.spawn_box(l_root, "Cap", Vector3(0.0, 1.98, 0.0), Vector3(1.18, 0.18, 1.18), cliff_mat, false)

		var l_mat: StandardMaterial3D = StandardMaterial3D.new()
		l_mat.albedo_color = Color(0.55, 0.28, 0.14)
		l_mat.emission_enabled = true
		l_mat.emission = Color(0.45, 0.20, 0.10)
		l_mat.emission_energy_multiplier = 0.8
		var orb: MeshInstance3D = MeshInstance3D.new()
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = 0.26
		sp.height = 0.52
		orb.mesh = sp
		orb.position = Vector3(0.0, 1.66, 0.0)
		orb.material_override = l_mat
		l_root.add_child(orb)
		lantern_mats.append(l_mat)

		var l_light: OmniLight3D = ChapterHelpers.spawn_local_light(
			l_root, "LanternLight_%d" % (li + 1), Vector3(0.0, 1.95, 0.0), Color(0.95, 0.55, 0.24), 0.25, 16.0
		)
		lantern_lights.append(l_light)

		var l_int: Interactable = ChapterHelpers.spawn_interactable(
			l_root, "LanternInteract_%d" % (li + 1), lantern_labels[li], "ch7_lantern_%d" % (li + 1),
			Vector3(0.0, 1.2, 0.0), Vector3(1.25, 2.0, 1.25), null, true, false
		)
		l_int.interact_radius = 4.2
		lantern_interacts.append(l_int)
		ChapterHelpers.apply_prop_cull(l_root, 62.0, 0.85, 40.0)

	# === 5. GERBANG MASUK SELATAN ===
	var gy_s: float = TerrainBuilder.height_at(0.0, 39.0, false) - base_y
	ChapterHelpers.spawn_box(hub, "SouthGatePillarL", Vector3(-3.2, gy_s + 2.5, 39.0), Vector3(1.0, 5.0, 1.0), cliff_mat, true)
	ChapterHelpers.spawn_box(hub, "SouthGatePillarR", Vector3(3.2, gy_s + 2.5, 39.0), Vector3(1.0, 5.0, 1.0), cliff_mat, true)
	ChapterHelpers.spawn_box(hub, "SouthGateLintel", Vector3(0.0, gy_s + 4.9, 39.0), Vector3(8.0, 0.9, 1.1), cliff_mat, false)

	# === 6. NPC SEKUTU DINAMIS + PAK DARMA TERIKAT ===
	var npcs: Dictionary = {}
	if GameManager.ch4_ally_saved:
		var is_sari: bool = (GameManager.ch3_choice == "save_villagers")
		var ay: float = TerrainBuilder.height_at(-10.5, 22.0, false) - base_y
		var ally_dict: Dictionary = ChapterHelpers.spawn_npc(
			hub,
			"Ch7AllyNpc",
			"res://assets/models/npcs/npc_sari.glb" if is_sari else "res://assets/models/npcs/npc_jaka.glb",
			Vector3(-10.5, ay, 22.0),
			155.0,
			"crouching_idle" if is_sari else "injured_idle",
			"Bicara dengan %s" % ("Sari" if is_sari else "Jaka"),
			"ch7_talk_ally",
			1.0,
			"ally_ch7"
		)
		npcs["ally"] = ally_dict

	if GameManager.ch5_hendra_fate == "redeemed":
		var hy: float = TerrainBuilder.height_at(10.5, 22.0, false) - base_y
		var hendra_dict: Dictionary = ChapterHelpers.spawn_npc(
			hub,
			"Ch7HendraNpc",
			"res://assets/models/npcs/npc_pak_hendra.glb",
			Vector3(10.5, hy, 22.0),
			-155.0,
			"idle",
			"Bicara dengan Pak Hendra",
			"ch7_talk_hendra",
			1.0,
			"hendra_ch7"
		)
		npcs["hendra"] = hendra_dict

	var darma_dict: Dictionary = ChapterHelpers.spawn_npc(
		hub,
		"Ch7DarmaNpc",
		"res://assets/models/npcs/npc_pak_darma.glb",
		Vector3(2.4, 0.36, -2.8),
		-28.0,
		"crouching_idle",
		"Bicara dengan Pak Darma",
		"ch7_talk_darma",
		1.0,
		"darma_ch7"
	)
	npcs["darma"] = darma_dict

	# 3 sulur akar gelap melilit kaki/lutut Pak Darma
	for npc_key: String in npcs.keys():
		var nd: Dictionary = npcs[npc_key] as Dictionary
		var mk: NpcMarker = nd.get("marker", null) as NpcMarker
		var it: Interactable = nd.get("interact", null) as Interactable
		if mk != null and it != null:
			mk.set_available_action(it.action_id)
	var d_node: Node3D = darma_dict.get("node", null) as Node3D
	if d_node != null:
		for ti: int in range(3):
			var tendril: MeshInstance3D = MeshInstance3D.new()
			var tc: CylinderMesh = CylinderMesh.new()
			tc.top_radius = 0.06
			tc.bottom_radius = 0.11
			tc.height = 1.05
			tc.radial_segments = 6
			tendril.mesh = tc
			var ta: float = float(ti) * (TAU / 3.0)
			tendril.position = Vector3(cos(ta) * 0.32, 0.42, sin(ta) * 0.32)
			tendril.rotation_degrees = Vector3(cos(ta) * 28.0, rad_to_deg(ta), sin(ta) * 28.0)
			tendril.material_override = banyan_mat
			d_node.add_child(tendril)

	# === 7. MULTIMESH AKAR & BATU LINGKAR LUAR ===
	_build_outer_ring_multimesh(hub, banyan_mat, stone_mat)

	# === 8. BOSS: WUJUD ASLI PENUNGGU WONO PETENG ===
	var boss: Ch7EntityBoss = Ch7EntityBoss.new()
	boss.name = "Ch7EntityBoss"
	boss.position = Vector3(16.0, TerrainBuilder.height_at(16.0, -16.0, false) - base_y, -16.0)
	var waypoints: Array[Vector3] = [
		Vector3(16.0, TerrainBuilder.height_at(16.0, -16.0, false), -16.0),
		Vector3(24.0, TerrainBuilder.height_at(24.0, 6.0, false), 6.0),
		Vector3(12.0, TerrainBuilder.height_at(12.0, 22.0, false), 22.0),
		Vector3(-14.0, TerrainBuilder.height_at(-14.0, 20.0, false), 20.0),
		Vector3(-24.0, TerrainBuilder.height_at(-24.0, 2.0, false), 2.0),
		Vector3(-16.0, TerrainBuilder.height_at(-16.0, -18.0, false), -18.0),
	]
	boss.set_patrol_points(waypoints)
	hub.add_child(boss)

	# 2 Penunggu Bayangan tambahan (creepy_monster.glb, tanpa lampu tambahan agar thermal mobile aman)
	var stalkers: Array[Dictionary] = []
	var stalker_spawns: Array[Vector3] = [
		Vector3(-22.0, TerrainBuilder.height_at(-22.0, 14.0, false) - base_y, 14.0),
		Vector3(22.0, TerrainBuilder.height_at(22.0, 12.0, false) - base_y, 12.0),
	]
	for si: int in range(stalker_spawns.size()):
		var sn: Node3D = Node3D.new()
		sn.name = "Ch7Stalker_%d" % si
		sn.position = stalker_spawns[si]
		var s_res: Dictionary = WorldBuilder.spawn_creepy_monster(sn, "StalkerModel_%d" % si, Vector3.ZERO, PI, "mutant_idle", 0.96)

		# Collider tebasan kapak agar Penunggu Bayangan bisa dilawan seperti Boss utama
		var s_hit: Interactable = Interactable.new()
		s_hit.name = "StalkerHitInteract_%d" % si
		s_hit.prompt_label = "Tebas Penunggu Bayangan (Kapak)"
		s_hit.action_id = "ch7_attack_stalker_%d" % si
		s_hit.interact_context = "chop"
		s_hit.one_shot = false
		s_hit.disappear_on_use = false
		s_hit.interact_radius = 3.5
		s_hit.position = Vector3(0.0, 1.35, 0.0)
		var s_cs: CollisionShape3D = CollisionShape3D.new()
		var s_cap: CapsuleShape3D = CapsuleShape3D.new()
		s_cap.radius = 0.90
		s_cap.height = 2.55
		s_cs.shape = s_cap
		s_hit.add_child(s_cs)
		sn.add_child(s_hit)

		# 3D HP Bar di atas kepala Penunggu Bayangan
		var s_hp_root: Node3D = Node3D.new()
		s_hp_root.name = "StalkerHealthBar3D_%d" % si
		s_hp_root.position = Vector3(0.0, 2.75, 0.0)
		sn.add_child(s_hp_root)

		var s_b_mat: StandardMaterial3D = StandardMaterial3D.new()
		s_b_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s_b_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s_b_mat.albedo_color = Color(0.24, 0.05, 0.05, 0.92)
		s_b_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var s_b_mi: MeshInstance3D = MeshInstance3D.new()
		var s_b_q: QuadMesh = QuadMesh.new()
		s_b_q.size = Vector2(1.18, 0.17)
		s_b_mi.mesh = s_b_q
		s_b_mi.position = Vector3(0.0, 0.0, -0.004)
		s_b_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s_b_mi.material_override = s_b_mat
		s_hp_root.add_child(s_b_mi)

		var s_bg_mat: StandardMaterial3D = StandardMaterial3D.new()
		s_bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s_bg_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s_bg_mat.albedo_color = Color(0.05, 0.04, 0.05, 0.90)
		s_bg_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var s_bg_mi: MeshInstance3D = MeshInstance3D.new()
		var s_bg_q: QuadMesh = QuadMesh.new()
		s_bg_q.size = Vector2(1.12, 0.12)
		s_bg_mi.mesh = s_bg_q
		s_bg_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s_bg_mi.material_override = s_bg_mat
		s_hp_root.add_child(s_bg_mi)

		var s_fill_pivot: Node3D = Node3D.new()
		s_fill_pivot.name = "HpFillPivot"
		s_fill_pivot.position = Vector3(-0.53, 0.0, 0.008)
		s_hp_root.add_child(s_fill_pivot)

		var s_fill_mat: StandardMaterial3D = StandardMaterial3D.new()
		s_fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s_fill_mat.albedo_color = Color(0.92, 0.34, 0.14)
		s_fill_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var s_fill_mi: MeshInstance3D = MeshInstance3D.new()
		var s_fill_q: QuadMesh = QuadMesh.new()
		s_fill_q.size = Vector2(1.06, 0.085)
		s_fill_mi.mesh = s_fill_q
		s_fill_mi.position = Vector3(0.53, 0.0, 0.0)
		s_fill_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s_fill_mi.material_override = s_fill_mat
		s_fill_pivot.add_child(s_fill_mi)

		hub.add_child(sn)
		stalkers.append({
			"node": sn,
			"anim": s_res.get("anim", null),
			"anim_name": "mutant_idle",
			"target": Vector3(stalker_spawns[si].x, TerrainBuilder.height_at(stalker_spawns[si].x, stalker_spawns[si].z, false), stalker_spawns[si].z),
			"wait": float(si) * 1.4,
			"attack_cd": 0.0,
			"hp": 45.0,
			"max_hp": 45.0,
			"dead": false,
			"hit_cd": 0.0,
			"hit_react": 0.0,
			"hp_bar_root": s_hp_root,
			"hp_fill_pivot": s_fill_pivot,
			"hp_fill_mat": s_fill_mat,
			"hit_interact": s_hit,
		})

	world_root.set_meta("ch7_refs", {
		"boss": boss,
		"stalkers": stalkers,
		"lantern_lights": lantern_lights,
		"lantern_mats": lantern_mats,
		"lantern_interacts": lantern_interacts,
		"altar_light": altar_light,
		"altar_rune_mat": rune_mat,
		"altar_interact": altar_int,
		"npcs": npcs,
	})
