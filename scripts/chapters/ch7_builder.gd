class_name Ch7Builder
extends RefCounted

# Arena Klimaks Final Chapter 7 — "Jantung Wono Peteng" (~140x140 m, berkabut pekat)
# - Pusat: Pendopo Segel Inti yang dililit Pohon Beringin Raksasa & Altar Segel
# - 3 Lentera Penanda Arah (ch7_lantern_1..3) + 1 cahaya inti altar (= 4 OmniLight3D total)
# - NPC sekutu dinamis berdasarkan flag Ch 3-5 + Pak Darma terikat di dekat altar
# - MultiMesh lingkar akar/batu/pakis luar untuk performa GLES3 Android
# - Boss Ch7EntityBoss ("Wujud Asli Penunggu Wono Peteng")


static func _spawn_static_box_collider(parent: Node3D, node_name: String, pos: Vector3, size: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	parent.add_child(body)


static func _spawn_textured_panel(
	parent: Node3D,
	node_name: String,
	tex_path: String,
	pos: Vector3,
	size: Vector2,
	rot_deg: Vector3
) -> void:
	var tex: Texture2D = ChapterHelpers.load_tex_fallback(tex_path, "")
	if tex == null:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	mi.rotation_degrees = rot_deg
	var qm: QuadMesh = QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.84
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	parent.add_child(mi)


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


static func _build_outer_ring_multimesh(hub: Node3D, banyan_mat: Material, stone_mat: Material, base_y: float) -> void:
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
		var wy: float = TerrainBuilder.height_at(wx, wz, false) - base_y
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

	# 28 bongkahan batu berlumut luar (SphereMesh organik)
	var rock_mesh: SphereMesh = SphereMesh.new()
	rock_mesh.radius = 1.35
	rock_mesh.height = 1.75
	rock_mesh.radial_segments = 7
	rock_mesh.rings = 4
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
		var ry: float = TerrainBuilder.height_at(rx, rz, false) - base_y
		var rs: Vector3 = Vector3(rng.randf_range(0.75, 1.55), rng.randf_range(0.60, 1.35), rng.randf_range(0.75, 1.45))
		var rb: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(0.0, TAU), rng.randf_range(-0.15, 0.15))).scaled(rs)
		rock_mm.set_instance_transform(j, Transform3D(rb, Vector3(rx, ry + 0.25 * rs.y, rz)))
	var rock_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rock_mmi.name = "Ch7OuterStonesMM"
	rock_mmi.multimesh = rock_mm
	rock_mmi.material_override = stone_mat
	rock_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock_mmi.visibility_range_end = 70.0
	rock_mmi.visibility_range_end_margin = 6.0
	hub.add_child(rock_mmi)

	# 180 rumpun pakis / semak gelap melingkari pinggiran kaldera (1 draw call alpha-scissor)
	var fern_st: SurfaceTool = SurfaceTool.new()
	fern_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a_deg: float in [0.0, 60.0, 120.0]:
		var fb: Basis = Basis(Vector3.UP, deg_to_rad(a_deg))
		var p0: Vector3 = fb * Vector3(-0.62, 0.0, 0.0)
		var p1: Vector3 = fb * Vector3(0.62, 0.0, 0.0)
		var p2: Vector3 = fb * Vector3(0.50, 1.25, 0.08)
		var p3: Vector3 = fb * Vector3(-0.50, 1.25, -0.08)
		fern_st.set_uv(Vector2(0, 1)); fern_st.add_vertex(p0)
		fern_st.set_uv(Vector2(1, 1)); fern_st.add_vertex(p1)
		fern_st.set_uv(Vector2(1, 0)); fern_st.add_vertex(p2)
		fern_st.set_uv(Vector2(0, 1)); fern_st.add_vertex(p0)
		fern_st.set_uv(Vector2(1, 0)); fern_st.add_vertex(p2)
		fern_st.set_uv(Vector2(0, 0)); fern_st.add_vertex(p3)
	fern_st.generate_normals()
	var fern_mesh: ArrayMesh = fern_st.commit()

	var fern_mat: StandardMaterial3D = StandardMaterial3D.new()
	fern_mat.albedo_color = Color(0.16, 0.22, 0.14)
	fern_mat.roughness = 0.92
	fern_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var leaf_tex: Texture2D = ChapterHelpers.load_tex_fallback("res://assets/textures/tropical_fern_bush_alpha.png", "res://assets/textures/jungle_leaf_alpha.png")
	if leaf_tex != null:
		fern_mat.albedo_texture = leaf_tex
		fern_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		fern_mat.alpha_scissor_threshold = 0.35

	var fern_xforms: Array[Transform3D] = []
	for _k: int in range(600):
		if fern_xforms.size() >= 180:
			break
		var ang3: float = rng.randf_range(0.0, TAU)
		var rad3: float = rng.randf_range(15.5, 41.0)
		var fx: float = cos(ang3) * rad3
		var fz: float = sin(ang3) * rad3
		if absf(fx) < 5.0 and fz > 8.0:
			continue
		if Vector2(fx, fz).distance_to(Vector2(-22.0, 13.0)) < 4.5 or Vector2(fx, fz).distance_to(Vector2(22.0, 13.0)) < 4.5 or Vector2(fx, fz).distance_to(Vector2(0.0, -25.0)) < 4.5:
			continue
		var fy: float = TerrainBuilder.height_at(fx, fz, false) - base_y
		var sc: float = rng.randf_range(0.75, 1.45)
		var gb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.25), sc))
		fern_xforms.append(Transform3D(gb, Vector3(fx, fy - 0.04, fz)))

	var fern_mm: MultiMesh = MultiMesh.new()
	fern_mm.transform_format = MultiMesh.TRANSFORM_3D
	fern_mm.mesh = fern_mesh
	fern_mm.instance_count = fern_xforms.size()
	for fi: int in range(fern_xforms.size()):
		fern_mm.set_instance_transform(fi, fern_xforms[fi])
	var fern_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	fern_mmi.name = "Ch7CalderaFernsMM"
	fern_mmi.multimesh = fern_mm
	fern_mmi.material_override = fern_mat
	fern_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fern_mmi.visibility_range_end = 64.0
	hub.add_child(fern_mmi)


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

	# === 1. PENDOPO SEGEL INTI (16x16 m) + 8 PILAR SOKO GURU UKIR (Stealth Cover!) ===
	ChapterHelpers.spawn_box(hub, "PendopoFloor", Vector3(0.0, 0.18, 0.0), Vector3(16.0, 0.36, 16.0), cliff_mat, true)
	# Inlay mandala batu Jawa di pusat lantai Pendopo
	_spawn_textured_panel(
		hub, "PendopoFloorMandala",
		"res://assets/textures/ch7_sanctum_floor_mandala.png",
		Vector3(0.0, 0.372, 0.0), Vector2(11.8, 11.8), Vector3(-90.0, 0.0, 0.0)
	)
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
		WorldBuilder._try_spawn_glb(
			hub, "res://assets/models/props_ch7/ch7_joglo_carved_pillar.glb",
			Vector3(pc.x, 0.36, pc.y), Vector3.ONE, float(pi) * (PI * 0.5)
		)
		_spawn_static_box_collider(hub, "PendopoPillarCol_%d" % pi, Vector3(pc.x, 2.76, pc.y), Vector3(0.72, 4.8, 0.72))

	# Balok & atap joglo bertingkat (tanpa collision) + Relief Kala Makara di fasad selatan
	ChapterHelpers.spawn_box(hub, "PendopoRoofLower", Vector3(0.0, 5.45, 0.0), Vector3(18.2, 0.55, 18.2), roof_mat, false)
	ChapterHelpers.spawn_box(hub, "PendopoRoofMid", Vector3(0.0, 6.45, 0.0), Vector3(12.6, 1.35, 12.6), roof_mat, false)
	ChapterHelpers.spawn_box(hub, "PendopoRoofCrown", Vector3(0.0, 7.65, 0.0), Vector3(6.4, 1.15, 6.4), roof_mat, false)
	_spawn_textured_panel(
		hub, "PendopoKalaFriezeS",
		"res://assets/textures/ch7_kala_lintel_relief.png",
		Vector3(0.0, 4.88, 9.14), Vector2(7.6, 1.25), Vector3.ZERO
	)

	# === 1B. DETAILING INTERIOR PENDOPO & PANJI RITUAL ===
	var sanctum_props: Node3D = Node3D.new()
	sanctum_props.name = "Ch7SanctumProps"
	hub.add_child(sanctum_props)

	# Gong Ageng pusaka di sayap barat laut pendopo
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ritual_gong_stand.glb", Vector3(-4.6, 0.36, -4.35), Vector3(1.05, 1.05, 1.05), 0.55)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch3/ch3_langgar_bedug.glb", Vector3(4.6, 0.36, -4.35), Vector3(1.02, 1.02, 1.02), -0.55)
	_spawn_static_box_collider(sanctum_props, "RitualGongCol", Vector3(-4.6, 1.45, -4.35), Vector3(2.2, 2.2, 0.85))
	ChapterHelpers.spawn_interactable(
		hub, "Ch7RitualGongInteract", "Tabuh Gong Perunggu Pendopo (Runtuhkan Perisai Altar)", "ch7_ritual_gong",
		Vector3(-4.6, 1.35, -3.75), Vector3(2.4, 2.4, 2.2), null, true, false
	)
	# Kuali pedupaan kemenyan raksasa mengapit Altar Segel & tangga selatan (0 extra OmniLight3D)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-3.55, 0.36, -1.55), Vector3(1.05, 1.05, 1.05), 0.4)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(3.55, 0.36, -1.55), Vector3(1.05, 1.05, 1.05), -0.4)
	var cauldron_flames: Array = []
	for ci_idx: int in range(2):
		var cx: float = -3.55 if ci_idx == 0 else 3.55
		var c_fmat: StandardMaterial3D = StandardMaterial3D.new()
		c_fmat.albedo_color = Color(1.0, 0.72, 0.28)
		c_fmat.emission_enabled = true
		c_fmat.emission = Color(1.0, 0.62, 0.20)
		c_fmat.emission_energy_multiplier = 3.5
		var c_flame: MeshInstance3D = MeshInstance3D.new()
		var csm: SphereMesh = SphereMesh.new()
		csm.radius = 0.28
		csm.height = 0.54
		c_flame.mesh = csm
		c_flame.position = Vector3(cx, 1.48, -1.55)
		c_flame.material_override = c_fmat
		c_flame.visible = false
		hub.add_child(c_flame)
		cauldron_flames.append(c_flame)
	ChapterHelpers.spawn_interactable(
		hub, "Ch7CauldronLeftInteract", "Nyalakan Kuali Pedupaan Kemenyan Kiri", "ch7_cauldron_left",
		Vector3(-3.55, 1.15, -1.55), Vector3(1.8, 2.0, 1.8), null, true, false
	)
	ChapterHelpers.spawn_interactable(
		hub, "Ch7CauldronRightInteract", "Nyalakan Kuali Pedupaan Kemenyan Kanan", "ch7_cauldron_right",
		Vector3(3.55, 1.15, -1.55), Vector3(1.8, 2.0, 1.8), null, true, false
	)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-3.1, 0.36, 7.15), Vector3(0.95, 0.95, 0.95), 0.2)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(3.1, 0.36, 7.15), Vector3(0.95, 0.95, 0.95), -0.2)
	# Sesajen di depan altar & perlengkapan Pak Darma yang terjatuh di dekat ikatannya
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.36, -0.28), Vector3(1.2, 1.2, 1.2), 0.0)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(3.35, 0.36, -3.10), Vector3(1.12, 1.12, 1.12), 0.85)
	ChapterHelpers.spawn_interactable(
		hub, "Ch7CyclesLoreObj", "Baca Catatan Daftar Korban 4 Siklus (1966-2026)", "ch7_note_sesajen_1966",
		Vector3(3.35, 0.85, -3.10), Vector3(1.3, 1.2, 1.3), null, true, false
	)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(1.55, 0.36, -3.55), Vector3(1.08, 1.08, 1.08), -0.65)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/darma_logbook.glb", Vector3(1.9, 0.36, -3.35), Vector3(1.00, 1.00, 1.00), 0.45)
	WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(1.15, 0.36, -3.75), Vector3(0.95, 0.95, 0.95), -0.3)
	for t_pos: Vector3 in [
		Vector3(-6.6, 3.2, 6.2), Vector3(6.6, 3.2, 6.2),
		Vector3(-6.6, 3.2, -6.2), Vector3(6.6, 3.2, -6.2),
	]:
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", t_pos, Vector3(1.08, 1.08, 1.08), 0.0 if t_pos.z > 0.0 else PI)
	ChapterHelpers.spawn_interactable(
		hub, "Ch7DarmaDiaryObj", "Baca Buku Harian Terakhir Pak Darma", "ch7_clue_darma_diary",
		Vector3(1.55, 0.85, -3.55), Vector3(1.4, 1.2, 1.4), null, true, false
	)
	ChapterHelpers.spawn_survival_pickup(hub, "Ch7PickupDarmaHoney", Vector3(2.45, 0.36, -3.85), "honey", "Ambil Bekal Madu Pak Darma", -0.35)
	ChapterHelpers.spawn_survival_pickup(hub, "Ch7PickupGongWater", Vector3(-3.35, 0.36, -4.45), "bamboo_water", "Ambil Air Bambu Darurat", 0.55)
	ChapterHelpers.spawn_survival_pickup(hub, "Ch7PickupRuinHerb", Vector3(-14.6, TerrainBuilder.height_at(-14.6, 17.8, false) - base_y, 17.8), "herb", "Ambil Daun Herbal Pelataran", 0.8)
	# Umbul-umbul ritual mengapit tangga masuk Pendopo
	for bpt: Array in [
		[Vector2(-2.9, 10.6), 0.0],
		[Vector2(2.9, 10.6), PI],
		[Vector2(-10.5, 6.2), PI * 0.5],
		[Vector2(10.5, 6.2), -PI * 0.5],
	]:
		var bp: Vector2 = bpt[0] as Vector2
		var by: float = TerrainBuilder.height_at(bp.x, bp.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(bp.x, by, bp.y), Vector3(1.0, 1.0, 1.0), float(bpt[1]))

	# 4 Reruntuhan dinding candi kuno di lingkar arena kaldera (siluet horor & orientasi ruang)
	for ruin_spec: Array in [
		[Vector2(-17.5, 19.5), 0.65],
		[Vector2(18.0, 18.5), -0.70],
		[Vector2(-21.0, -11.5), 2.15],
		[Vector2(21.0, -11.5), -2.15],
	]:
		var rp: Vector2 = ruin_spec[0] as Vector2
		var ry: float = TerrainBuilder.height_at(rp.x, rp.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(rp.x, ry, rp.y), Vector3(1.12, 1.12, 1.12), float(ruin_spec[1]))
		_spawn_static_box_collider(sanctum_props, "CandiRuinCol_%d_%d" % [int(rp.x), int(rp.y)], Vector3(rp.x, ry + 1.35, rp.y), Vector3(3.1, 2.7, 1.6))

	var pras_y: float = TerrainBuilder.height_at(-16.2, 18.4, false) - base_y
	if ResourceLoader.exists("res://assets/textures/ch7_prasasti_1966.png"):
		var pras_stele: Node3D = Node3D.new()
		pras_stele.name = "Ch7Prasasti1966Stele"
		pras_stele.position = Vector3(-16.2, pras_y + 0.92, 18.4)
		pras_stele.rotation_degrees.y = 138.0
		sanctum_props.add_child(pras_stele)
		ChapterHelpers.spawn_box(pras_stele, "SteleStoneBody", Vector3.ZERO, Vector3(1.18, 1.62, 0.24), stone_mat, false)
		var pras_mat: StandardMaterial3D = StandardMaterial3D.new()
		pras_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch7_prasasti_1966.png") as Texture2D
		pras_mat.roughness = 0.88
		WorldBuilder._spawn_textured_quad(pras_stele, "SteleReliefFace", Vector3(0.0, 0.02, 0.126), Vector2(1.04, 1.42), 0.0, pras_mat)
	ChapterHelpers.spawn_interactable(
		hub, "Ch7Prasasti1966Obj", "Baca Prasasti Asal-Usul Perjanjian 1966 (Reruntuhan Candi)", "ch7_clue_prasasti_1966",
		Vector3(-16.2, pras_y + 1.15, 18.4), Vector3(2.2, 2.2, 2.2), null, true, false
	)
	# Pengayaan lingkar kaldera luar Pendopo (0 extra OmniLight3D)
	for stake_p: Array in [[Vector2(-15.5, 17.5), 0.4], [Vector2(16.0, 16.5), -0.45]]:
		var spv: Vector2 = stake_p[0] as Vector2
		var spy: float = TerrainBuilder.height_at(spv.x, spv.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb", Vector3(spv.x, spy, spv.y), Vector3(1.08, 1.08, 1.08), float(stake_p[1]))
	for shrine_p: Array in [[Vector2(-19.5, -10.5), 0.85], [Vector2(19.5, -10.5), -0.85]]:
		var shv: Vector2 = shrine_p[0] as Vector2
		var shy: float = TerrainBuilder.height_at(shv.x, shv.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(shv.x, shy, shv.y), Vector3(1.08, 1.08, 1.08), float(shrine_p[1]))
	for ban_p: Array in [[Vector2(-24.0, -20.0), 0.5], [Vector2(24.0, -20.0), -0.5]]:
		var bnv: Vector2 = ban_p[0] as Vector2
		var bny: float = TerrainBuilder.height_at(bnv.x, bnv.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb", Vector3(bnv.x, bny, bnv.y), Vector3(1.15, 1.15, 1.15), float(ban_p[1]))
	for st_p: Array in [[Vector2(-16.0, 8.0), 0.3], [Vector2(16.0, 8.0), -0.3]]:
		var stv: Vector2 = st_p[0] as Vector2
		var sty: float = TerrainBuilder.height_at(stv.x, stv.y, false) - base_y
		WorldBuilder._try_spawn_glb(sanctum_props, "res://assets/models/nature/nat_buttress_stump.glb", Vector3(stv.x, sty, stv.y), Vector3(1.12, 1.12, 1.12), float(st_p[1]))
	ChapterHelpers.apply_prop_cull(sanctum_props, 62.0, 1.30, 30.0)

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
	ChapterHelpers.apply_prop_cull(banyan_root, 66.0, 1.00, 32.0)

	# === 3. ALTAR SEGEL INTI & RUNE ===
	WorldBuilder._try_spawn_glb(
		hub, "res://assets/models/props_ch7/ch7_core_seal_altar.glb",
		Vector3(0.0, 0.36, -1.8), Vector3.ONE, 0.0
	)
	_spawn_static_box_collider(hub, "AltarBaseCol", Vector3(0.0, 0.92, -1.8), Vector3(2.5, 1.14, 1.9))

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

		WorldBuilder._try_spawn_glb(
			l_root, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb",
			Vector3.ZERO, Vector3.ONE, float(li) * 0.7
		)
		_spawn_static_box_collider(l_root, "LanternShrineCol", Vector3(0.0, 0.92, 0.0), Vector3(0.98, 1.85, 0.98))
		WorldBuilder._try_spawn_glb(l_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.0, 0.02, 0.85), Vector3(1.05, 1.05, 1.05), float(li))

		var l_mat: StandardMaterial3D = StandardMaterial3D.new()
		l_mat.albedo_color = Color(0.55, 0.28, 0.14)
		l_mat.emission_enabled = true
		l_mat.emission = Color(0.45, 0.20, 0.10)
		l_mat.emission_energy_multiplier = 0.8
		var orb: MeshInstance3D = MeshInstance3D.new()
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = 0.24
		sp.height = 0.48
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
		ChapterHelpers.apply_prop_cull(l_root, 56.0, 1.00, 30.0)

	# === 5. GERBANG MASUK SELATAN + RELIEF KALA MAKARA & ARCA DWARAPALA ===
	var gy_s: float = TerrainBuilder.height_at(0.0, 39.0, false) - base_y
	var s_gate: Node3D = Node3D.new()
	s_gate.name = "Ch7SouthSanctumGate"
	s_gate.position = Vector3(0.0, gy_s, 39.0)
	hub.add_child(s_gate)

	ChapterHelpers.spawn_box(s_gate, "SouthGatePillarL", Vector3(-3.2, 2.5, 0.0), Vector3(1.0, 5.0, 1.0), cliff_mat, true)
	ChapterHelpers.spawn_box(s_gate, "SouthGatePillarR", Vector3(3.2, 2.5, 0.0), Vector3(1.0, 5.0, 1.0), cliff_mat, true)
	ChapterHelpers.spawn_box(s_gate, "SouthGateLintel", Vector3(0.0, 4.9, 0.0), Vector3(8.0, 1.25, 1.1), cliff_mat, false)
	_spawn_textured_panel(s_gate, "SouthGateKalaFront", "res://assets/textures/ch7_kala_lintel_relief.png", Vector3(0.0, 4.9, 0.58), Vector2(7.6, 1.25), Vector3.ZERO)
	_spawn_textured_panel(s_gate, "SouthGateKalaBack", "res://assets/textures/ch7_kala_lintel_relief.png", Vector3(0.0, 4.9, -0.58), Vector2(7.6, 1.25), Vector3(0.0, 180.0, 0.0))
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(-4.95, 0.0, 1.2), Vector3(1.1, 1.1, 1.1), 0.22)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3(4.95, 0.0, 1.2), Vector3(1.1, 1.1, 1.1), -0.22)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-4.4, 0.0, -1.8), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(4.4, 0.0, -1.8), Vector3(1.05, 1.05, 1.05), PI)
	if QuestManager.ch5_handgun_found and not QuestManager.ch7_handgun_ammo_found:
		var ammo_pos: Vector3 = Vector3(-3.8, TerrainBuilder.height_at(-3.8, 16.5, false) - base_y + 0.16, 16.5)
		var am_mat: StandardMaterial3D = StandardMaterial3D.new()
		am_mat.albedo_color = Color(0.22, 0.26, 0.19)
		am_mat.roughness = 0.72
		am_mat.emission_enabled = true
		am_mat.emission = Color(0.42, 0.30, 0.12)
		am_mat.emission_energy_multiplier = 0.45
		ChapterHelpers.spawn_interactable(
			hub, "Ch7HandgunAmmoObj", "Ambil Magasin 9mm Pak Darma (5 Peluru)", "ch7_pickup_handgun_ammo",
			ammo_pos, Vector3(0.32, 0.18, 0.26), am_mat, true, true
		)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-3.8, 0.0, 2.2), Vector3(1.05, 1.05, 1.05), 0.4)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(3.8, 0.0, 2.2), Vector3(1.05, 1.05, 1.05), -0.4)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-5.8, 0.0, -0.4), Vector3(1.05, 1.05, 1.05), 0.25)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(5.8, 0.0, -0.4), Vector3(1.05, 1.05, 1.05), -0.25)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-2.4, 0.0, 1.8), Vector3(1.12, 1.12, 1.12), 0.3)
	WorldBuilder._try_spawn_glb(s_gate, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(2.4, 0.0, 1.8), Vector3(1.12, 1.12, 1.12), -0.3)
	ChapterHelpers.apply_prop_cull(s_gate, 62.0, 1.35, 30.0)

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

	# === 7. MULTIMESH AKAR, BATU & PAKIS LINGKAR LUAR ===
	_build_outer_ring_multimesh(hub, banyan_mat, stone_mat, base_y)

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

		hub.add_child(sn)
		stalkers.append({
			"node": sn,
			"anim": s_res.get("anim", null),
			"anim_name": "mutant_idle",
			"target": Vector3(stalker_spawns[si].x, TerrainBuilder.height_at(stalker_spawns[si].x, stalker_spawns[si].z, false), stalker_spawns[si].z),
			"wait": float(si) * 1.4,
			"attack_cd": 0.0,
			"hp": 95.0,
			"max_hp": 95.0,
			"dead": false,
			"hit_cd": 0.0,
			"hit_react": 0.0,
			"hp_bar_root": null,
			"hp_fill_pivot": null,
			"hp_fill_mat": null,
			"hit_interact": s_hit,
		})

	# 7. Tiga Gerbang Sub-Zona Eksplorasi Inti Wono Peteng (PBR penuh, di lingkar luar arena)
	var sub_stone_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.66, 0.66, 0.64), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var sub_relief_a: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_kala_lintel_relief.png", "res://assets/textures/ch7_kala_lintel_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var sub_relief_b: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch6_pendopo_seal_relief.png", "res://assets/textures/ch6_pendopo_seal_relief.png", Color(0.84, 0.80, 0.74), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var sub_relief_c: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch7_prasasti_1966.png", "res://assets/textures/ch7_prasasti_1966.png", Color(0.86, 0.82, 0.76), 0.88, 0.0, Vector3(1.0, 1.0, 1.0), false)
	var sub_gates_ch7: Array[Dictionary] = [
		{
			"name": "Ch7GateAkarBeringin",
			"pos": Vector2(32.0, 6.0),
			"rot_y": -90.0,
			"action_id": "ch7_enter_akar",
			"prompt": "Masuk Lorong Akar Beringin Purba",
			"sign_mat": sub_relief_a,
		},
		{
			"name": "Ch7GateBaleGamelan",
			"pos": Vector2(-32.0, 6.0),
			"rot_y": 90.0,
			"action_id": "ch7_enter_gamelan",
			"prompt": "Masuk Bale Gamelan & Gong Keramat",
			"sign_mat": sub_relief_b,
		},
		{
			"name": "Ch7GatePetilasanSesepuh",
			"pos": Vector2(-24.0, -24.0),
			"rot_y": 45.0,
			"action_id": "ch7_enter_petilasan",
			"prompt": "Masuk Petilasan Sesepuh 1966",
			"sign_mat": sub_relief_c,
		},
	]
	for sg7: Dictionary in sub_gates_ch7:
		var sp7: Vector2 = sg7["pos"]
		var sy7_g: float = TerrainBuilder.height_at(sp7.x, sp7.y, false)
		var gnode7: Node3D = Node3D.new()
		gnode7.name = String(sg7["name"])
		gnode7.position = Vector3(sp7.x, sy7_g, sp7.y)
		gnode7.rotation_degrees.y = float(sg7["rot_y"])
		world_root.add_child(gnode7)
		ChapterHelpers.spawn_box(gnode7, "PostL", Vector3(-1.95, 1.85, 0.0), Vector3(0.48, 3.7, 0.48), sub_stone_mat, true)
		ChapterHelpers.spawn_box(gnode7, "PostR", Vector3(1.95, 1.85, 0.0), Vector3(0.48, 3.7, 0.48), sub_stone_mat, true)
		ChapterHelpers.spawn_box(gnode7, "Beam", Vector3(0.0, 3.6, 0.0), Vector3(4.6, 0.42, 0.54), sub_stone_mat, false)
		ChapterHelpers.spawn_box(gnode7, "Relief", Vector3(0.0, 3.15, 0.30), Vector3(2.2, 0.68, 0.10), sg7["sign_mat"], false)
		var gl7: OmniLight3D = OmniLight3D.new()
		gl7.position = Vector3(0.0, 2.65, 0.65)
		gl7.light_color = Color(1.0, 0.56, 0.22)
		gl7.light_energy = 1.45
		gl7.omni_range = 9.5
		gl7.shadow_enabled = false
		gnode7.add_child(gl7)
		WorldBuilder._try_spawn_glb(gnode7, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(-3.0, 0.0, 0.4), Vector3(0.95, 0.95, 0.95), 0.2)
		WorldBuilder._try_spawn_glb(gnode7, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(1.95, 2.4, 0.28), Vector3(1.08, 1.08, 1.08), 0.0)
		ChapterHelpers.spawn_interactable(gnode7, "Int_" + String(sg7["action_id"]), String(sg7["prompt"]), String(sg7["action_id"]), Vector3(0.0, 1.25, 0.0), Vector3(3.8, 2.6, 2.4))
		ChapterHelpers.apply_prop_cull(gnode7, 58.0, 1.35, 28.0)

	# Titik persembunyian stealth Bab 7 (sinergi Tahan Napas di Arena Pendopo)
	ChapterHelpers.spawn_hide_spot(hub, "Ch7HideSpotWest", "Bersembunyi di Ceruk Kayu Barat", Vector3(-18.5, TerrainBuilder.height_at(-18.5, 4.0, false) - base_y, 4.0), 85.0)
	ChapterHelpers.spawn_hide_spot(hub, "Ch7HideSpotEast", "Bersembunyi di Ceruk Kayu Timur", Vector3(18.5, TerrainBuilder.height_at(18.5, -4.0, false) - base_y, -4.0), -85.0)

	world_root.set_meta("ch7_refs", {
		"boss": boss,
		"stalkers": stalkers,
		"lantern_lights": lantern_lights,
		"lantern_mats": lantern_mats,
		"lantern_interacts": lantern_interacts,
		"cauldron_flames": cauldron_flames,
		"altar_light": altar_light,
		"altar_rune_mat": rune_mat,
		"altar_interact": altar_int,
		"npcs": npcs,
	})
