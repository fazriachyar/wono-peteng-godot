class_name WorldDetailProps
extends Node3D

## Modular World Detailing & Environmental Storytelling Component (Godot 4.8)
## Seluruh MultiMesh memakai tekstur PBR asli (albedo + normal map) dari assets/textures/
## tanpa material warna solid datar, plus vignette naratif GLB untuk Bab 1 sampai Bab 7.

var _firefly_mm: MultiMesh = null
var _firefly_mmi: MultiMeshInstance3D = null
var _firefly_mat: StandardMaterial3D = null
var _firefly_bases: PackedVector3Array = PackedVector3Array()
var _firefly_phases: PackedFloat32Array = PackedFloat32Array()
var _firefly_time: float = 0.0
var _firefly_is_ember: bool = false
var _firefly_night_only: bool = false


static func populate_chapter(chapter: GameManager.ChapterId, parent: Node3D) -> void:
	if parent == null:
		return
	var detail_node: WorldDetailProps = WorldDetailProps.new()
	detail_node.name = "WorldDetailPropsRoot"
	parent.add_child(detail_node)
	detail_node._build_for_chapter(chapter)


func _build_for_chapter(chapter: GameManager.ChapterId) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 481920 + int(chapter) * 9137

	match chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV:
				_spawn_trail_stepping_stones(rng, false, -32.0, 52.0, 3.2, 58)
				_spawn_bamboo_trail_stakes(rng, false, -30.0, 46.0, 14)
				_spawn_leaf_litter_clusters(rng, false, -36.0, 52.0, 76)
				_spawn_fallen_twigs(rng, false, -34.0, 50.0, 40)
				_spawn_ch1_porch_vignettes()
				_setup_firefly_field(rng, false, Vector3(0.0, 0.0, 12.0), 34.0, 28, false, true)
		GameManager.ChapterId.CHAPTER_2:
			_spawn_trail_stepping_stones(rng, true, -95.0, 16.0, 3.8, 70)
			_spawn_bamboo_trail_stakes(rng, true, -90.0, 10.0, 18)
			_spawn_leaf_litter_clusters(rng, true, -96.0, 18.0, 92)
			_spawn_fallen_twigs(rng, true, -94.0, 16.0, 48)
			_spawn_ch2_trail_vignettes()
			_setup_firefly_field(rng, true, Vector3(0.0, 0.0, -40.0), 48.0, 34, false, false)
		GameManager.ChapterId.CHAPTER_3:
			_spawn_trail_stepping_stones(rng, false, -58.0, 42.0, 4.2, 54)
			_spawn_leaf_litter_clusters(rng, false, -58.0, 42.0, 68)
			_spawn_fallen_twigs(rng, false, -56.0, 40.0, 34)
			_spawn_ch3_crossroad_vignettes()
			_setup_firefly_field(rng, false, Vector3(0.0, 0.0, -8.0), 42.0, 30, false, false)
		GameManager.ChapterId.CHAPTER_4:
			_spawn_industrial_floor_debris(rng, Vector3(0.0, 0.0, -18.0), 28.0, 48, false)
		GameManager.ChapterId.CHAPTER_5:
			_spawn_industrial_floor_debris(rng, Vector3(0.0, 0.0, -6.0), 22.0, 56, true)
		GameManager.ChapterId.CHAPTER_6:
			_spawn_trail_stepping_stones(rng, true, -68.0, 24.0, 4.0, 52)
			_spawn_bamboo_trail_stakes(rng, true, -64.0, 18.0, 12)
			_spawn_leaf_litter_clusters(rng, true, -68.0, 24.0, 72)
			_spawn_fallen_twigs(rng, true, -66.0, 22.0, 36)
			_setup_firefly_field(rng, true, Vector3(0.0, 0.0, -22.0), 40.0, 30, false, false)
		GameManager.ChapterId.CHAPTER_7:
			_spawn_ritual_basalt_shards(rng, Vector3(0.0, 0.0, -10.0), 24.0, 42)
			_setup_firefly_field(rng, true, Vector3(0.0, 0.0, -10.0), 26.0, 36, true, false)

	set_process(_firefly_mm != null)


func _make_pbr_mat(
	albedo_path: String,
	normal_path: String,
	tint: Color,
	rough: float = 0.90,
	uv_scale: Vector3 = Vector3.ONE,
	triplanar: bool = false,
	normal_scale: float = 0.85
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar = triplanar
	if not albedo_path.is_empty() and ResourceLoader.exists(albedo_path):
		mat.albedo_texture = ResourceLoader.load(albedo_path) as Texture2D
	if not normal_path.is_empty() and ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_texture = ResourceLoader.load(normal_path) as Texture2D
		mat.normal_scale = normal_scale
	return mat


func _process(delta: float) -> void:
	if _firefly_mm == null or _firefly_mmi == null:
		set_process(false)
		return
	if _firefly_night_only:
		var nf: float = GameManager.get_night_factor()
		var show_ff: bool = nf >= 0.35
		_firefly_mmi.visible = show_ff
		if not show_ff:
			return
		if _firefly_mat != null:
			var glow_a: float = clampf((nf - 0.35) / 0.45, 0.0, 1.0)
			_firefly_mat.emission_energy_multiplier = lerpf(0.25, 2.2, glow_a)

	_firefly_time += delta
	var cnt: int = _firefly_bases.size()
	for i: int in range(cnt):
		var base_p: Vector3 = _firefly_bases[i]
		var ph: float = _firefly_phases[i]
		var pos: Vector3
		if _firefly_is_ember:
			var cycle: float = fmod(_firefly_time * 0.42 + ph, 1.0)
			pos = Vector3(
				base_p.x + sin(_firefly_time * 1.6 + ph * 6.28) * 0.45,
				base_p.y + cycle * 4.2,
				base_p.z + cos(_firefly_time * 1.3 + ph * 4.71) * 0.45
			)
		else:
			pos = Vector3(
				base_p.x + sin(_firefly_time * 0.72 + ph) * 0.65,
				base_p.y + sin(_firefly_time * 1.25 + ph * 1.7) * 0.32,
				base_p.z + cos(_firefly_time * 0.64 + ph * 1.3) * 0.65
			)
		var pulse: float = 0.65 + 0.55 * sin(_firefly_time * 2.8 + ph * 3.1)
		var sc: float = (0.048 if _firefly_is_ember else 0.036) * pulse
		var b: Basis = Basis.from_scale(Vector3(sc, sc, sc))
		_firefly_mm.set_instance_transform(i, Transform3D(b, pos))


func _spawn_trail_stepping_stones(rng: RandomNumberGenerator, is_ch2: bool, z_min: float, z_max: float, half_w: float, count: int) -> void:
	var stone_mesh: SphereMesh = SphereMesh.new()
	stone_mesh.radius = 0.25
	stone_mesh.height = 0.16
	stone_mesh.radial_segments = 8
	stone_mesh.rings = 4

	var mat: StandardMaterial3D = _make_pbr_mat(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder_normal.png",
		Color(0.84, 0.86, 0.80),
		0.92,
		Vector3(1.8, 1.8, 1.8),
		true,
		0.95
	)

	var xforms: Array[Transform3D] = []
	for _i: int in range(count * 2):
		if xforms.size() >= count:
			break
		var z: float = rng.randf_range(z_min, z_max)
		if not is_ch2 and z > -5.5 and z < 6.0:
			continue
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		var x: float = side * rng.randf_range(0.55, half_w) + rng.randf_range(-0.4, 0.4)
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) + 0.015
		var sx: float = rng.randf_range(0.65, 1.55)
		var sy: float = rng.randf_range(0.45, 0.85)
		var sz: float = rng.randf_range(0.65, 1.45)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.14, 0.14), rng.randf_range(0.0, TAU), rng.randf_range(-0.14, 0.14))).scaled(Vector3(sx, sy, sz))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	_create_static_multimesh("TrailSteppingStonesMM", stone_mesh, mat, xforms, 42.0)


func _spawn_bamboo_trail_stakes(rng: RandomNumberGenerator, is_ch2: bool, z_min: float, z_max: float, count: int) -> void:
	var stake_mesh: CylinderMesh = CylinderMesh.new()
	stake_mesh.top_radius = 0.025
	stake_mesh.bottom_radius = 0.034
	stake_mesh.height = 1.05
	stake_mesh.radial_segments = 8

	var bamboo_mat: StandardMaterial3D = _make_pbr_mat(
		"res://assets/textures/wood_teak.png",
		"res://assets/textures/wood_teak_normal.png",
		Color(0.76, 0.74, 0.54),
		0.84,
		Vector3(1.0, 2.5, 1.0),
		false,
		0.85
	)

	var ribbon_mesh: BoxMesh = BoxMesh.new()
	ribbon_mesh.size = Vector3(0.095, 0.19, 0.012)
	var ribbon_mat: StandardMaterial3D = _make_pbr_mat(
		"res://assets/textures/fabric_canvas.png",
		"res://assets/textures/fabric_canvas_normal.png",
		Color(0.80, 0.20, 0.16),
		0.90,
		Vector3(2.0, 2.0, 1.0),
		false,
		0.75
	)
	ribbon_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var stake_xforms: Array[Transform3D] = []
	var ribbon_xforms: Array[Transform3D] = []
	var step_z: float = (z_max - z_min) / float(maxi(1, count))
	for i: int in range(count):
		var z: float = z_min + (float(i) + 0.45) * step_z + rng.randf_range(-1.4, 1.4)
		if not is_ch2 and z > -6.5 and z < 6.5:
			continue
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var x: float = side * rng.randf_range(2.6, 4.1)
		var y: float = TerrainBuilder.height_at(x, z, is_ch2)
		var tilt_x: float = rng.randf_range(-0.12, 0.12)
		var tilt_z: float = rng.randf_range(-0.14, 0.14)
		var yaw: float = rng.randf_range(0.0, TAU)
		var sb: Basis = Basis.from_euler(Vector3(tilt_x, yaw, tilt_z))
		var stake_pos: Vector3 = Vector3(x, y + 0.46, z)
		stake_xforms.append(Transform3D(sb, stake_pos))

		var rib_pos: Vector3 = stake_pos + sb * Vector3(0.045, 0.34, 0.0)
		var rb: Basis = sb * Basis.from_euler(Vector3(0.08, 0.25, -0.22))
		ribbon_xforms.append(Transform3D(rb, rib_pos))

	_create_static_multimesh("BambooTrailStakesMM", stake_mesh, bamboo_mat, stake_xforms, 46.0)
	_create_static_multimesh("TrailWarningRibbonsMM", ribbon_mesh, ribbon_mat, ribbon_xforms, 46.0)


func _build_leaf_cluster_mesh() -> ArrayMesh:
	# 3 helai daun bersilang rendah dengan UV penuh untuk tekstur alpha-cutout jungle_leaf_alpha.png
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var specs: Array[Array] = [
		[0.0, 0.025, 0.0, 0.0, 0.14],
		[0.14, 0.032, -0.09, 2.08, 0.18],
		[-0.12, 0.028, 0.11, 4.18, 0.15],
	]
	for sp: Array in specs:
		var ox: float = float(sp[0])
		var oy: float = float(sp[1])
		var oz: float = float(sp[2])
		var yaw: float = float(sp[3])
		var pitch: float = float(sp[4])
		var b: Basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))
		var hw: float = 0.24
		var hl: float = 0.30
		var v0: Vector3 = Vector3(ox, oy, oz) + b * Vector3(-hw, 0.0, -hl)
		var v1: Vector3 = Vector3(ox, oy, oz) + b * Vector3(hw, 0.0, -hl)
		var v2: Vector3 = Vector3(ox, oy, oz) + b * Vector3(hw, 0.0, hl)
		var v3: Vector3 = Vector3(ox, oy, oz) + b * Vector3(-hw, 0.0, hl)
		var n: Vector3 = (b * Vector3.UP).normalized()
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(v1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(v3)
	return st.commit()


func _spawn_leaf_litter_clusters(rng: RandomNumberGenerator, is_ch2: bool, z_min: float, z_max: float, count: int) -> void:
	var leaf_mesh: ArrayMesh = _build_leaf_cluster_mesh()
	var leaf_mat: StandardMaterial3D = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.46, 0.37, 0.24)
	leaf_mat.roughness = 0.92
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/jungle_leaf_alpha.png"):
		leaf_mat.albedo_texture = ResourceLoader.load("res://assets/textures/jungle_leaf_alpha.png") as Texture2D
		leaf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		leaf_mat.alpha_scissor_threshold = 0.42
	elif ResourceLoader.exists("res://assets/textures/forest_ground.png"):
		leaf_mat.albedo_texture = ResourceLoader.load("res://assets/textures/forest_ground.png") as Texture2D

	var xforms: Array[Transform3D] = []
	for _i: int in range(count * 2):
		if xforms.size() >= count:
			break
		var z: float = rng.randf_range(z_min, z_max)
		if not is_ch2 and z > -5.5 and z < 6.0:
			continue
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		var x: float = side * rng.randf_range(1.4, 11.5)
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) + 0.012
		var sc: float = rng.randf_range(0.75, 1.55)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.10, 0.10), rng.randf_range(0.0, TAU), rng.randf_range(-0.10, 0.10))).scaled(Vector3(sc, sc, sc))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	_create_static_multimesh("TeakLeafLitterMM", leaf_mesh, leaf_mat, xforms, 38.0)


func _spawn_fallen_twigs(rng: RandomNumberGenerator, is_ch2: bool, z_min: float, z_max: float, count: int) -> void:
	var twig_mesh: CylinderMesh = CylinderMesh.new()
	twig_mesh.top_radius = 0.018
	twig_mesh.bottom_radius = 0.032
	twig_mesh.height = 0.72
	twig_mesh.radial_segments = 6

	var bark_mat: StandardMaterial3D = _make_pbr_mat(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark_normal.png",
		Color(0.76, 0.70, 0.62),
		0.94,
		Vector3(1.0, 2.0, 1.0),
		false,
		0.90
	)

	var xforms: Array[Transform3D] = []
	for _i: int in range(count * 2):
		if xforms.size() >= count:
			break
		var z: float = rng.randf_range(z_min, z_max)
		if not is_ch2 and z > -5.5 and z < 6.0:
			continue
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		var x: float = side * rng.randf_range(1.2, 8.5)
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) + 0.025
		var sc: float = rng.randf_range(0.70, 1.45)
		var b: Basis = Basis.from_euler(Vector3(PI * 0.5 + rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.12, 0.12))).scaled(Vector3(sc, sc, sc))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	_create_static_multimesh("FallenTwigsMM", twig_mesh, bark_mat, xforms, 36.0)


func _spawn_industrial_floor_debris(rng: RandomNumberGenerator, center: Vector3, radius: float, count: int, is_paper: bool) -> void:
	var m: BoxMesh = BoxMesh.new()
	m.size = Vector3(0.24, 0.006, 0.32) if is_paper else Vector3(0.42, 0.055, 0.14)
	var mat: StandardMaterial3D
	if is_paper:
		mat = _make_pbr_mat(
			"res://assets/textures/ch5_ledger_1996.png",
			"res://assets/textures/fabric_canvas_normal.png",
			Color(0.92, 0.89, 0.82),
			0.92,
			Vector3.ONE,
			false,
			0.35
		)
	else:
		mat = _make_pbr_mat(
			"res://assets/textures/ch4_carriage_wood.png",
			"res://assets/textures/wood_teak_normal.png",
			Color(0.76, 0.72, 0.66),
			0.92,
			Vector3(1.5, 1.5, 1.5),
			true,
			0.85
		)

	var xforms: Array[Transform3D] = []
	for _i: int in range(count):
		var x: float = center.x + rng.randf_range(-radius, radius)
		var z: float = center.z + rng.randf_range(-radius, radius)
		var y: float = TerrainBuilder.height_at(x, z, false) + (0.02 if is_paper else 0.03)
		var b: Basis = Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(rng.randf_range(0.75, 1.25), 1.0, rng.randf_range(0.75, 1.25)))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	_create_static_multimesh("ScatteredPapersMM" if is_paper else "StationTimberDebrisMM", m, mat, xforms, 36.0)


func _spawn_ritual_basalt_shards(rng: RandomNumberGenerator, center: Vector3, radius: float, count: int) -> void:
	var m: PrismMesh = PrismMesh.new()
	m.size = Vector3(0.42, 0.72, 0.36)
	var mat: StandardMaterial3D = _make_pbr_mat(
		"res://assets/textures/cliff_rock_dark.png",
		"res://assets/textures/cliff_rock_dark_normal.png",
		Color(0.66, 0.66, 0.70),
		0.88,
		Vector3(1.6, 1.6, 1.6),
		true,
		1.0
	)

	var xforms: Array[Transform3D] = []
	for i: int in range(count):
		var ang: float = (float(i) / float(count)) * TAU + rng.randf_range(-0.18, 0.18)
		var dist: float = rng.randf_range(8.5, radius)
		var x: float = center.x + cos(ang) * dist
		var z: float = center.z + sin(ang) * dist
		var y: float = TerrainBuilder.height_at(x, z, true) + 0.18
		var sc: float = rng.randf_range(0.7, 1.65)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.22, 0.22), ang + rng.randf_range(-0.5, 0.5), rng.randf_range(-0.22, 0.22))).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.4), sc))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	_create_static_multimesh("RitualBasaltShardsMM", m, mat, xforms, 52.0)


func _setup_firefly_field(
	rng: RandomNumberGenerator,
	is_ch2: bool,
	center: Vector3,
	radius: float,
	count: int,
	is_ember: bool,
	night_only: bool
) -> void:
	_firefly_is_ember = is_ember
	_firefly_night_only = night_only
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 5
	sphere.rings = 3

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if is_ember:
		mat.albedo_color = Color(1.0, 0.44, 0.16)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.36, 0.12)
		mat.emission_energy_multiplier = 2.4
	else:
		mat.albedo_color = Color(0.84, 0.96, 0.52)
		mat.emission_enabled = true
		mat.emission = Color(0.78, 0.96, 0.42)
		mat.emission_energy_multiplier = 1.85
	_firefly_mat = mat

	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sphere
	mm.instance_count = count

	_firefly_bases.clear()
	_firefly_phases.clear()
	for i: int in range(count):
		var ang: float = rng.randf_range(0.0, TAU)
		var dist: float = rng.randf_range(4.0, radius)
		var x: float = center.x + cos(ang) * dist
		var z: float = center.z + sin(ang) * dist
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) + rng.randf_range(0.65, 2.65)
		var p: Vector3 = Vector3(x, y, z)
		_firefly_bases.append(p)
		_firefly_phases.append(rng.randf_range(0.0, TAU))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(0.035, 0.035, 0.035)), p))

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "RitualEmbersMM" if is_ember else "ForestFirefliesMM"
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 44.0
	add_child(mmi)
	_firefly_mm = mm
	_firefly_mmi = mmi


func _spawn_ch1_porch_vignettes() -> void:
	var pack_y: float = TerrainBuilder.height_at(-4.35, 4.95, false)
	_try_spawn_glb_prop("Ch1PolhutFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-4.35, pack_y, 4.95), Vector3(0.95, 0.95, 0.95), 0.52)

	var off_y: float = TerrainBuilder.height_at(5.85, -18.4, false)
	_try_spawn_glb_prop("Ch1EdgeOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(5.85, off_y, -18.4), Vector3(0.95, 0.95, 0.95), -0.4)

	var tot_y: float = TerrainBuilder.height_at(-6.2, -26.5, false)
	_try_spawn_glb_prop("Ch1BoundaryTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-6.2, tot_y, -26.5), Vector3(1.05, 1.05, 1.05), 0.35)


func _spawn_ch2_trail_vignettes() -> void:
	var items: Array[Array] = [
		["Ch2TrailBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", -2.8, -14.5, 1.0, 0.4],
		["Ch2TrailTwigTotemA", "res://assets/models/props_ch1/ch1_twig_totem.glb", 4.6, -29.0, 1.15, -0.6],
		["Ch2TrailToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", -4.4, -47.5, 0.95, 0.25],
		["Ch2TrailRitualOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", 3.5, -66.0, 1.0, 1.1],
		["Ch2TrailTwigTotemB", "res://assets/models/props_ch1/ch1_twig_totem.glb", -4.8, -81.0, 1.2, 0.85],
	]
	for it: Array in items:
		var x: float = float(it[2])
		var z: float = float(it[3])
		var sc: float = float(it[4])
		var y: float = TerrainBuilder.height_at(x, z, true)
		_try_spawn_glb_prop(String(it[0]), String(it[1]), Vector3(x, y, z), Vector3(sc, sc, sc), float(it[5]))


func _spawn_ch3_crossroad_vignettes() -> void:
	var items: Array[Array] = [
		["Ch3CrossroadOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", 3.6, 12.5, 1.0, 0.3],
		["Ch3CrossroadTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", -5.2, -14.0, 1.1, -0.45],
		["Ch3AbandonedLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", 4.1, -31.5, 1.0, 0.7],
	]
	for it: Array in items:
		var x: float = float(it[2])
		var z: float = float(it[3])
		var sc: float = float(it[4])
		var y: float = TerrainBuilder.height_at(x, z, false)
		_try_spawn_glb_prop(String(it[0]), String(it[1]), Vector3(x, y, z), Vector3(sc, sc, sc), float(it[5]))


func _try_spawn_glb_prop(node_name: String, path: String, pos: Vector3, sc: Vector3, yaw_rad: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var packed: Resource = ResourceLoader.load(path)
	if packed is PackedScene:
		var inst: Node = (packed as PackedScene).instantiate()
		if inst is Node3D:
			var n3: Node3D = inst as Node3D
			n3.name = node_name
			n3.position = pos
			n3.scale = sc
			n3.rotation.y = yaw_rad
			add_child(n3)
			_apply_cull_recursive(n3, 46.0)


func _apply_cull_recursive(root: Node, max_dist: float) -> void:
	if root is GeometryInstance3D:
		var gi: GeometryInstance3D = root as GeometryInstance3D
		gi.visibility_range_end = max_dist
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in root.get_children():
		_apply_cull_recursive(ch, max_dist)


func _create_static_multimesh(
	node_name: String,
	mesh: Mesh,
	mat: Material,
	xforms: Array[Transform3D],
	cull_dist: float
) -> void:
	if xforms.is_empty():
		return
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = cull_dist
	add_child(mmi)
