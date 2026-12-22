class_name MenuDioramaBuilder
extends RefCounted

const MENU_ORIGIN: Vector3 = Vector3(-1600.0, 20.0, 0.0)


static func build(parent: Node3D) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "MainMenuGateDiorama"
	root.position = MENU_ORIGIN
	parent.add_child(root)

	# --- Materials (GLES3 mobile-friendly PBR) ---
	var mat_ground: StandardMaterial3D = StandardMaterial3D.new()
	mat_ground.albedo_color = Color(0.045, 0.052, 0.048)
	mat_ground.roughness = 0.72

	var mat_mud: StandardMaterial3D = StandardMaterial3D.new()
	mat_mud.albedo_color = Color(0.068, 0.056, 0.044)
	mat_mud.roughness = 0.34
	mat_mud.metallic = 0.08

	var mat_puddle: StandardMaterial3D = StandardMaterial3D.new()
	mat_puddle.albedo_color = Color(0.035, 0.048, 0.062, 0.88)
	mat_puddle.roughness = 0.05
	mat_puddle.metallic = 0.32
	mat_puddle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var mat_stone: StandardMaterial3D = StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.14, 0.155, 0.15)
	mat_stone.roughness = 0.82

	var mat_moss: StandardMaterial3D = StandardMaterial3D.new()
	mat_moss.albedo_color = Color(0.08, 0.145, 0.078)
	mat_moss.roughness = 0.92

	var mat_wood: StandardMaterial3D = StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.14, 0.10, 0.072)
	mat_wood.roughness = 0.68
	if ResourceLoader.exists("res://assets/textures/bridge_wood_planks.png"):
		var wood_tex: Texture2D = ResourceLoader.load("res://assets/textures/bridge_wood_planks.png") as Texture2D
		if wood_tex != null:
			mat_wood.albedo_texture = wood_tex
			mat_wood.albedo_color = Color(0.42, 0.36, 0.30)

	var mat_iron: StandardMaterial3D = StandardMaterial3D.new()
	mat_iron.albedo_color = Color(0.08, 0.085, 0.095)
	mat_iron.roughness = 0.42
	mat_iron.metallic = 0.72

	var mat_roof: StandardMaterial3D = StandardMaterial3D.new()
	mat_roof.albedo_color = Color(0.095, 0.078, 0.066)
	mat_roof.roughness = 0.52

	# --- 1. Ground, Wet Muddy Path & Reflective Puddles ---
	var ground_mi: MeshInstance3D = MeshInstance3D.new()
	var g_plane: PlaneMesh = PlaneMesh.new()
	g_plane.size = Vector2(96.0, 96.0)
	ground_mi.mesh = g_plane
	ground_mi.material_override = mat_ground
	ground_mi.position = Vector3(0.0, 0.0, -14.0)
	root.add_child(ground_mi)

	var path_mi: MeshInstance3D = MeshInstance3D.new()
	var p_plane: PlaneMesh = PlaneMesh.new()
	p_plane.size = Vector2(4.6, 56.0)
	path_mi.mesh = p_plane
	path_mi.material_override = mat_mud
	path_mi.position = Vector3(0.0, 0.02, -8.0)
	root.add_child(path_mi)

	var puddle_defs: Array[Array] = [
		[Vector3(-0.9, 0.035, 5.2), Vector2(2.1, 3.6), 0.14],
		[Vector3(0.85, 0.035, 2.4), Vector2(1.9, 3.2), -0.18],
		[Vector3(-0.35, 0.035, -1.6), Vector2(2.4, 3.8), 0.08],
		[Vector3(0.55, 0.035, -6.4), Vector2(2.0, 3.4), -0.10],
		[Vector3(-0.45, 0.035, 8.1), Vector2(2.2, 2.8), 0.20],
	]
	for pd: Array in puddle_defs:
		var pud: MeshInstance3D = MeshInstance3D.new()
		var pm: PlaneMesh = PlaneMesh.new()
		pm.size = pd[1] as Vector2
		pud.mesh = pm
		pud.material_override = mat_puddle
		pud.position = pd[0] as Vector3
		pud.rotation.y = float(pd[2])
		root.add_child(pud)

	# --- 2. Gerbang Hutan Larangan (Stone Pillars + Timber Arch + Pitched Roof + Ajar Doors) ---
	var gate_root: Node3D = Node3D.new()
	gate_root.name = "GerbangHutanLarangan"
	root.add_child(gate_root)

	for side: float in [-1.0, 1.0]:
		var px: float = side * 3.15
		# Stepped stone plinth
		_add_box(gate_root, Vector3(px, 0.35, 0.0), Vector3(1.55, 0.70, 1.55), mat_stone)
		_add_box(gate_root, Vector3(px, 0.82, 0.0), Vector3(1.30, 0.28, 1.30), mat_stone)
		# Main mossy stone pillar body
		_add_box(gate_root, Vector3(px, 2.65, 0.0), Vector3(1.06, 3.40, 1.06), mat_stone)
		# Stone capital
		_add_box(gate_root, Vector3(px, 4.46, 0.0), Vector3(1.32, 0.30, 1.32), mat_stone)
		# Moss patches clinging to pillars
		_add_box(gate_root, Vector3(px - side * 0.42, 1.55, 0.34), Vector3(0.32, 0.95, 0.45), mat_moss)
		_add_box(gate_root, Vector3(px + side * 0.25, 3.35, 0.46), Vector3(0.55, 0.72, 0.22), mat_moss)
		# Low stone boundary wall flanking outward
		_add_box(gate_root, Vector3(px + side * 2.55, 0.75, 0.25), Vector3(4.10, 1.50, 0.62), mat_stone)
		_add_box(gate_root, Vector3(px + side * 2.55, 1.54, 0.25), Vector3(4.24, 0.16, 0.74), mat_moss)
		# Timber post rising into roof eaves
		_add_box(gate_root, Vector3(px, 5.15, 0.0), Vector3(0.42, 1.15, 0.42), mat_wood)

	# Heavy timber cross-lintel beams
	_add_box(gate_root, Vector3(0.0, 4.78, 0.0), Vector3(7.90, 0.46, 0.56), mat_wood)
	_add_box(gate_root, Vector3(0.0, 5.38, 0.0), Vector3(8.50, 0.34, 0.48), mat_wood)

	# Decorative carved wooden nameplate board on the lintel
	_add_box(gate_root, Vector3(0.0, 5.05, 0.34), Vector3(3.45, 0.72, 0.10), mat_wood)
	var sign_lbl: Label3D = Label3D.new()
	sign_lbl.text = "HUTAN LARANGAN"
	sign_lbl.position = Vector3(0.0, 5.06, 0.41)
	sign_lbl.pixel_size = 0.0046
	sign_lbl.font_size = 46
	sign_lbl.modulate = Color(0.84, 0.72, 0.52, 0.88)
	sign_lbl.outline_size = 8
	sign_lbl.outline_modulate = Color(0.04, 0.03, 0.02, 0.92)
	if ResourceLoader.exists("res://assets/fonts/Cinzel-Bold.ttf"):
		var cf: Font = ResourceLoader.load("res://assets/fonts/Cinzel-Bold.ttf") as Font
		if cf != null:
			sign_lbl.font = cf
	gate_root.add_child(sign_lbl)

	# Pitched Javanese-style overhanging timber roof (2 angled slopes + ridge beam)
	var roof_front: MeshInstance3D = _add_box(gate_root, Vector3(0.0, 5.95, 0.92), Vector3(9.60, 0.16, 2.35), mat_roof)
	roof_front.rotation.x = 0.36
	var roof_back: MeshInstance3D = _add_box(gate_root, Vector3(0.0, 5.95, -0.92), Vector3(9.60, 0.16, 2.35), mat_roof)
	roof_back.rotation.x = -0.36
	_add_box(gate_root, Vector3(0.0, 6.42, 0.0), Vector3(9.75, 0.24, 0.28), mat_wood)

	# Ajar heavy wooden gate doors (inviting player inside the dark forest)
	for side_d: float in [-1.0, 1.0]:
		var hinge: Node3D = Node3D.new()
		hinge.position = Vector3(side_d * 2.55, 0.0, 0.0)
		hinge.rotation.y = deg_to_rad(-34.0 if side_d < 0.0 else 28.0)
		gate_root.add_child(hinge)
		var leaf_x: float = -side_d * 1.18
		_add_box(hinge, Vector3(leaf_x, 2.05, 0.0), Vector3(2.32, 3.85, 0.14), mat_wood)
		# Horizontal iron strap hinges
		_add_box(hinge, Vector3(leaf_x, 3.15, 0.08), Vector3(2.26, 0.12, 0.04), mat_iron)
		_add_box(hinge, Vector3(leaf_x, 1.15, 0.08), Vector3(2.26, 0.12, 0.04), mat_iron)

	# --- 3. Hanging Warm Oil Lantern (Left Pillar) ---
	_add_box(gate_root, Vector3(-2.32, 3.72, 0.56), Vector3(0.86, 0.07, 0.07), mat_iron)
	var lantern_pivot: Node3D = Node3D.new()
	lantern_pivot.name = "HangingLanternPivot"
	lantern_pivot.position = Vector3(-1.95, 3.68, 0.56)
	gate_root.add_child(lantern_pivot)

	# Chain + lantern cage
	_add_box(lantern_pivot, Vector3(0.0, -0.22, 0.0), Vector3(0.035, 0.44, 0.035), mat_iron)
	_add_box(lantern_pivot, Vector3(0.0, -0.46, 0.0), Vector3(0.26, 0.06, 0.26), mat_iron)
	_add_box(lantern_pivot, Vector3(0.0, -0.86, 0.0), Vector3(0.24, 0.06, 0.24), mat_iron)

	var mat_glass: StandardMaterial3D = StandardMaterial3D.new()
	mat_glass.albedo_color = Color(1.0, 0.78, 0.42)
	mat_glass.emission_enabled = true
	mat_glass.emission = Color(1.0, 0.62, 0.20)
	mat_glass.emission_energy_multiplier = 4.2
	_add_box(lantern_pivot, Vector3(0.0, -0.66, 0.0), Vector3(0.16, 0.34, 0.16), mat_glass)

	var lantern_light: OmniLight3D = OmniLight3D.new()
	lantern_light.name = "MenuLanternLight"
	lantern_light.position = Vector3(0.0, -0.66, 0.12)
	lantern_light.light_color = Color(1.0, 0.66, 0.28)
	lantern_light.light_energy = 3.2
	lantern_light.omni_range = 15.5
	lantern_light.omni_attenuation = 1.45
	lantern_light.shadow_enabled = false
	lantern_pivot.add_child(lantern_light)

	# --- 4. Dark Forest Silhouettes (MultiMeshInstance3D: Trunks + Pine Canopies) ---
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 48126
	var tree_transforms: Array[Transform3D] = []
	for i: int in range(54):
		var side_t: float = -1.0 if (i % 2 == 0) else 1.0
		var tz: float = rng.randf_range(-38.0, 12.5)
		var min_x: float = 3.8 if tz < -1.5 else 5.2
		var tx: float = side_t * rng.randf_range(min_x, 22.0)
		var sc: float = rng.randf_range(0.85, 1.55)
		var rot_y: float = rng.randf_range(0.0, TAU)
		var b: Basis = Basis(Vector3.UP, rot_y).scaled(Vector3(sc, sc * rng.randf_range(0.95, 1.25), sc))
		tree_transforms.append(Transform3D(b, Vector3(tx, 0.0, tz)))

	# Add a few distant silhouettes right behind the deep forest corridor
	for j: int in range(10):
		var dx: float = rng.randf_range(-9.0, 9.0)
		var dz: float = rng.randf_range(-42.0, -24.0)
		if absf(dx) < 2.2 and dz > -30.0:
			dx += 3.2 if dx >= 0.0 else -3.2
		var dsc: float = rng.randf_range(1.15, 1.65)
		var db: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(dsc, dsc * 1.2, dsc))
		tree_transforms.append(Transform3D(db, Vector3(dx, 0.0, dz)))

	var mat_trunk: StandardMaterial3D = StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.055, 0.045, 0.038)
	mat_trunk.roughness = 0.92

	var trunk_mesh: CylinderMesh = CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = 9.5
	trunk_mesh.radial_segments = 6

	var mm_trunks: MultiMesh = MultiMesh.new()
	mm_trunks.transform_format = MultiMesh.TRANSFORM_3D
	mm_trunks.mesh = trunk_mesh
	mm_trunks.instance_count = tree_transforms.size()

	var mat_canopy: StandardMaterial3D = StandardMaterial3D.new()
	mat_canopy.albedo_color = Color(0.032, 0.052, 0.042)
	mat_canopy.roughness = 0.95

	var canopy_mesh: CylinderMesh = CylinderMesh.new()
	canopy_mesh.top_radius = 0.12
	canopy_mesh.bottom_radius = 2.65
	canopy_mesh.height = 8.4
	canopy_mesh.radial_segments = 7

	var mm_canopies: MultiMesh = MultiMesh.new()
	mm_canopies.transform_format = MultiMesh.TRANSFORM_3D
	mm_canopies.mesh = canopy_mesh
	mm_canopies.instance_count = tree_transforms.size()

	for k: int in range(tree_transforms.size()):
		var t_base: Transform3D = tree_transforms[k]
		var t_trunk: Transform3D = Transform3D(t_base.basis, t_base.origin + Vector3(0.0, 4.75 * t_base.basis.get_scale().y, 0.0))
		var t_can: Transform3D = Transform3D(t_base.basis, t_base.origin + Vector3(0.0, 9.2 * t_base.basis.get_scale().y, 0.0))
		mm_trunks.set_instance_transform(k, t_trunk)
		mm_canopies.set_instance_transform(k, t_can)

	var mmi_trunks: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi_trunks.multimesh = mm_trunks
	mmi_trunks.material_override = mat_trunk
	root.add_child(mmi_trunks)

	var mmi_canopies: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi_canopies.multimesh = mm_canopies
	mmi_canopies.material_override = mat_canopy
	root.add_child(mmi_canopies)

	# --- 5. Low Drifting Ground Mist Strips ---
	var mist_nodes: Array[MeshInstance3D] = []
	var mat_mist: StandardMaterial3D = StandardMaterial3D.new()
	mat_mist.albedo_color = Color(0.55, 0.65, 0.74, 0.085)
	mat_mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_mist.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_mist.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_mist.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if ResourceLoader.exists("res://assets/textures/ch2b_mist_wisp.png"):
		var mt: Texture2D = ResourceLoader.load("res://assets/textures/ch2b_mist_wisp.png") as Texture2D
		if mt != null:
			mat_mist.albedo_texture = mt
			mat_mist.albedo_color = Color(0.68, 0.76, 0.84, 0.18)

	var mist_positions: Array[Vector3] = [
		Vector3(-2.4, 1.05, -2.5),
		Vector3(2.2, 1.25, -6.5),
		Vector3(0.0, 1.15, -11.5),
		Vector3(-1.8, 0.95, 3.8),
	]
	for mp: Vector3 in mist_positions:
		var mq: MeshInstance3D = MeshInstance3D.new()
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(9.5, 3.2)
		mq.mesh = qm
		mq.material_override = mat_mist
		mq.position = mp
		root.add_child(mq)
		mist_nodes.append(mq)

	# --- 6. Realistic Storm Lightning Light + Distant Forked Bolt Silhouette ---
	var lightning_light: DirectionalLight3D = DirectionalLight3D.new()
	lightning_light.name = "MenuLightningFlashLight"
	lightning_light.light_color = Color(0.76, 0.88, 1.0)
	lightning_light.light_energy = 0.0
	lightning_light.shadow_enabled = false
	lightning_light.rotation_degrees = Vector3(-42.0, 18.0, 0.0)
	root.add_child(lightning_light)

	var lightning_bolt: Node3D = _build_lightning_bolt()
	lightning_bolt.position = Vector3(6.0, 16.5, -46.0)
	lightning_bolt.visible = false
	root.add_child(lightning_bolt)

	return {
		"root": root,
		"origin": MENU_ORIGIN,
		"lantern_pivot": lantern_pivot,
		"lantern_light": lantern_light,
		"lightning_light": lightning_light,
		"lightning_bolt": lightning_bolt,
		"mist_nodes": mist_nodes,
	}


static func _build_lightning_bolt() -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = "MenuLightningBolt"
	var mat_bolt: StandardMaterial3D = StandardMaterial3D.new()
	mat_bolt.albedo_color = Color(0.90, 0.95, 1.0)
	mat_bolt.emission_enabled = true
	mat_bolt.emission = Color(0.78, 0.90, 1.0)
	mat_bolt.emission_energy_multiplier = 8.5
	mat_bolt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Jagged main trunk + 2 fork branches
	var segs: Array[Array] = [
		[Vector3(0.0, 13.0, 0.0), Vector3(-1.4, 8.5, 0.0), 0.24],
		[Vector3(-1.4, 8.5, 0.0), Vector3(0.8, 4.4, 0.0), 0.20],
		[Vector3(0.8, 4.4, 0.0), Vector3(-0.7, 0.2, 0.0), 0.16],
		[Vector3(-0.7, 0.2, 0.0), Vector3(0.4, -3.5, 0.0), 0.12],
		# Fork 1
		[Vector3(-1.4, 8.5, 0.0), Vector3(-3.8, 5.2, 0.0), 0.12],
		[Vector3(-3.8, 5.2, 0.0), Vector3(-4.9, 2.8, 0.0), 0.08],
		# Fork 2
		[Vector3(0.8, 4.4, 0.0), Vector3(3.1, 1.6, 0.0), 0.11],
	]
	for seg: Array in segs:
		var a: Vector3 = seg[0] as Vector3
		var b: Vector3 = seg[1] as Vector3
		var w: float = float(seg[2])
		var mid: Vector3 = (a + b) * 0.5
		var diff: Vector3 = b - a
		var length: float = diff.length()
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(w, length, w)
		mi.mesh = bm
		mi.material_override = mat_bolt
		mi.position = mid
		var angle_z: float = atan2(diff.x, diff.y)
		mi.rotation.z = -angle_z
		holder.add_child(mi)
	return holder


static func _add_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
