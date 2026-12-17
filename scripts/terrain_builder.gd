class_name TerrainBuilder
extends RefCounted

# Procedural terrain generator with anti-tiling multi-layer splat shader:
# - Forest floor (pine needles + damp loam) + muddy dirt trail + steep-slope mossy volcanic rock
# - Normal maps for micro-relief under sunlight & flashlight
# - Real-time drifting cloud shadows synchronized with realistic_sky.gdshader
# Single MeshInstance3D + single ConcavePolygonShape3D (1 draw call, GLES3 mobile-friendly).

static var _noise_hills: FastNoiseLite
static var _noise_micro: FastNoiseLite
static var _noise_moss: FastNoiseLite
static var _noise_damp: FastNoiseLite


static func clear_cache() -> void:
	_noise_hills = null
	_noise_micro = null
	_noise_moss = null
	_noise_damp = null


static func _ensure_noise() -> void:
	if _noise_hills != null:
		return
	_noise_hills = FastNoiseLite.new()
	_noise_hills.seed = 4107
	_noise_hills.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_hills.frequency = 0.028
	_noise_hills.fractal_octaves = 3

	_noise_micro = FastNoiseLite.new()
	_noise_micro.seed = 6151
	_noise_micro.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_micro.frequency = 0.115
	_noise_micro.fractal_octaves = 2

	_noise_moss = FastNoiseLite.new()
	_noise_moss.seed = 8821
	_noise_moss.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_moss.frequency = 0.095
	_noise_moss.fractal_octaves = 3

	_noise_damp = FastNoiseLite.new()
	_noise_damp.seed = 2319
	_noise_damp.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_damp.frequency = 0.055
	_noise_damp.fractal_octaves = 2


static func smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func mix_f(a: float, b: float, t: float) -> float:
	return a + (b - a) * clampf(t, 0.0, 1.0)


static func height_at(x: float, z: float, is_ch2: bool) -> float:
	_ensure_noise()
	if is_ch2:
		# Lembah Hutan Larangan: jalur setapak di tengah, kamp pembalak datar di (-7, -12), gua di z >= 40
		var cave_flat: float = smoothstep(32.0, 42.0, z) * (1.0 - smoothstep(5.5, 9.0, absf(x)))
		var camp_dist: float = Vector2(x + 7.0, z + 12.0).length()
		var camp_flat: float = 1.0 - smoothstep(3.0, 7.0, camp_dist)
		var path_factor: float = 0.25 if absf(x) < 2.6 else 1.0
		var off_path: float = smoothstep(2.4, 5.5, absf(x))
		var micro: float = _noise_micro.get_noise_2d(x, z) * 0.34 * off_path
		var hills: float = (_noise_hills.get_noise_2d(x * 1.2, z * 1.2) * 2.5 + micro) * path_factor
		hills *= (1.0 - camp_flat * 0.85) * (1.0 - cave_flat * 0.92)
		var side_cliff: float = smoothstep(18.0, 34.0, absf(x)) * 8.5
		var back_cliff: float = smoothstep(-36.0, -48.0, z) * 7.0
		var front_mountain: float = smoothstep(42.0, 52.0, z) * smoothstep(5.0, 15.0, absf(x)) * 9.0
		return hills + maxf(side_cliff, maxf(back_cliff, front_mountain)) * (1.0 - cave_flat)
	else:
		# Chapter 1: Pos Sektor IV datar di sekitar (0, 0), jalan aspal datar di z ~= 52,
		# dikelilingi perbukitan hutan & lembah berkontur alami yang dramatis (tidak rata!)
		var dx: float = maxf(absf(x) - 7.2, 0.0)
		var dz: float = maxf(absf(z) - 7.8, 0.0)
		var house_flat: float = smoothstep(0.0, 5.5, Vector2(dx, dz).length())
		var road_flat: float = smoothstep(0.0, 4.5, maxf(absf(z - 52.0) - 4.4, 0.0))
		var spawn_flat: float = smoothstep(0.0, 3.5, maxf(Vector2(x, z - 59.5).length() - 2.8, 0.0))
		var off_path: float = smoothstep(2.0, 5.2, absf(x))
		var path_factor: float = mix_f(0.30, 1.0, off_path)
		var micro: float = _noise_micro.get_noise_2d(x, z) * 0.62 * off_path
		var hills: float = (_noise_hills.get_noise_2d(x, z) * 5.2 + micro) * path_factor
		var side_ridge: float = smoothstep(12.0, 38.0, absf(x)) * 5.8
		var north_ridge: float = smoothstep(-32.0, -54.0, z) * smoothstep(4.5, 16.0, absf(x)) * 6.4
		return house_flat * road_flat * spawn_flat * (hills + side_ridge + north_ridge)


static func build_terrain(parent: Node3D, is_ch2: bool) -> MeshInstance3D:
	_ensure_noise()
	var half_extent: float = 64.0 if not is_ch2 else 56.0
	var subdivisions: int = 88
	var verts_per_side: int = subdivisions + 1
	var step: float = (half_extent * 2.0) / float(subdivisions)

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var positions: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()

	positions.resize(verts_per_side * verts_per_side)
	normals.resize(verts_per_side * verts_per_side)
	uvs.resize(verts_per_side * verts_per_side)
	colors.resize(verts_per_side * verts_per_side)

	var eps: float = 0.35
	for iz: int in range(verts_per_side):
		var z: float = -half_extent + float(iz) * step
		for ix: int in range(verts_per_side):
			var x: float = -half_extent + float(ix) * step
			var y: float = height_at(x, z, is_ch2)

			var hl: float = height_at(x - eps, z, is_ch2)
			var hr: float = height_at(x + eps, z, is_ch2)
			var hd: float = height_at(x, z - eps, is_ch2)
			var hu: float = height_at(x, z + eps, is_ch2)
			var n: Vector3 = Vector3(hl - hr, 2.0 * eps, hd - hu).normalized()

			# Splat weights untuk terrain_blend.gdshader:
			# R = jalan setapak tanah, G = lumut/kelembapan, B = bahu aspal, A = keterbukaan langit (teduh di bawah tajuk)
			var trail_w: float = 1.0 - smoothstep(1.6, 3.2, absf(x))
			if not is_ch2:
				var yard_dist: float = Vector2(x, z - 2.0).length()
				trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 8.2, yard_dist)) * 0.72)
				if z > 55.2 and z < 61.5 and absf(x) < 4.5:
					trail_w = maxf(trail_w, 0.78)

			var moss_val: float = 0.5 + 0.5 * _noise_moss.get_noise_2d(x, z)
			var damp_val: float = 0.5 + 0.5 * _noise_damp.get_noise_2d(x, z)
			var moss_w: float = clampf(smoothstep(0.36, 0.74, moss_val) * 0.78 + smoothstep(0.45, 0.80, damp_val) * 0.35, 0.0, 1.0)
			moss_w *= (1.0 - trail_w * 0.85)

			var road_w: float = 0.0
			if not is_ch2:
				road_w = 1.0 - smoothstep(3.4, 4.4, absf(z - 52.0))

			# Area terbuka (jalan setapak, halaman pos, jalan aspal) lebih terang; kedalaman hutan lebih teduh alami
			var deep_forest: float = smoothstep(3.0, 11.0, absf(x)) * (1.0 - road_w)
			if not is_ch2:
				var yard_open: float = 1.0 - smoothstep(6.5, 11.5, Vector2(x, z).length())
				deep_forest *= (1.0 - yard_open)
			var canopy_open: float = clampf(1.0 - deep_forest * (0.36 + damp_val * 0.22), 0.42, 1.0)

			var idx: int = iz * verts_per_side + ix
			positions[idx] = Vector3(x, y, z)
			normals[idx] = n
			uvs[idx] = Vector2(x * 0.24, z * 0.24)
			colors[idx] = Color(trail_w, moss_w, road_w, canopy_open)

	for iz: int in range(subdivisions):
		for ix: int in range(subdivisions):
			var i00: int = iz * verts_per_side + ix
			var i10: int = i00 + 1
			var i01: int = i00 + verts_per_side
			var i11: int = i01 + 1
			for tri_idx: int in [i00, i10, i11, i00, i11, i01]:
				st.set_normal(normals[tri_idx])
				st.set_uv(uvs[tri_idx])
				st.set_color(colors[tri_idx])
				st.add_vertex(positions[tri_idx])

	st.generate_tangents()
	var mesh: ArrayMesh = st.commit()

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TerrainMesh"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var terrain_shader: Shader = ResourceLoader.load("res://shaders/terrain_blend.gdshader") as Shader
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = terrain_shader
	mat.set_shader_parameter("detail_scale", 0.25)
	mat.set_shader_parameter("macro_scale", 0.075)
	mat.set_shader_parameter("roughness_base", 0.92)
	mat.set_shader_parameter("normal_strength", 0.95)
	mat.set_shader_parameter("cloud_shadow_strength", 0.42)
	mat.set_shader_parameter("cloud_shadow_scale", 0.011)
	mat.set_shader_parameter("cloud_speed", 0.0055)
	if ResourceLoader.exists("res://assets/textures/forest_ground.png"):
		mat.set_shader_parameter("forest_tex", ResourceLoader.load("res://assets/textures/forest_ground.png"))
	if ResourceLoader.exists("res://assets/textures/forest_ground_normal.png"):
		mat.set_shader_parameter("forest_normal", ResourceLoader.load("res://assets/textures/forest_ground_normal.png"))
	if ResourceLoader.exists("res://assets/textures/dirt_path_detail.png"):
		mat.set_shader_parameter("trail_tex", ResourceLoader.load("res://assets/textures/dirt_path_detail.png"))
	if ResourceLoader.exists("res://assets/textures/dirt_path_detail_normal.png"):
		mat.set_shader_parameter("trail_normal", ResourceLoader.load("res://assets/textures/dirt_path_detail_normal.png"))
	if ResourceLoader.exists("res://assets/textures/mossy_boulder.png"):
		mat.set_shader_parameter("rock_tex", ResourceLoader.load("res://assets/textures/mossy_boulder.png"))
	if ResourceLoader.exists("res://assets/textures/mossy_boulder_normal.png"):
		mat.set_shader_parameter("rock_normal", ResourceLoader.load("res://assets/textures/mossy_boulder_normal.png"))
	if ResourceLoader.exists("res://assets/textures/sky_clouds.png"):
		mat.set_shader_parameter("cloud_shadow_tex", ResourceLoader.load("res://assets/textures/sky_clouds.png"))
	mi.material_override = mat
	parent.add_child(mi)

	var body: StaticBody3D = StaticBody3D.new()
	body.name = "TerrainBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var col: CollisionShape3D = CollisionShape3D.new()
	col.shape = mesh.create_trimesh_shape()
	body.add_child(col)
	mi.add_child(body)

	return mi
