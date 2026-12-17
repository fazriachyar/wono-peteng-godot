class_name TerrainBuilder
extends RefCounted

# Procedural terrain generator with organic moss patches & muddy forest trails.
# Single MeshInstance3D + single ConcavePolygonShape3D (1 draw call, GLES3 mobile-friendly).

static var _noise_hills: FastNoiseLite
static var _noise_moss: FastNoiseLite
static var _noise_damp: FastNoiseLite


static func clear_cache() -> void:
	_noise_hills = null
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

	_noise_moss = FastNoiseLite.new()
	_noise_moss.seed = 8821
	_noise_moss.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_moss.frequency = 0.11
	_noise_moss.fractal_octaves = 3

	_noise_damp = FastNoiseLite.new()
	_noise_damp.seed = 2319
	_noise_damp.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_damp.frequency = 0.065
	_noise_damp.fractal_octaves = 2


static func smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func height_at(x: float, z: float, is_ch2: bool) -> float:
	_ensure_noise()
	if is_ch2:
		# Lembah Hutan Larangan: jalur setapak di tengah, kamp pembalak datar di (-7, -12), gua di z >= 40
		var cave_flat: float = smoothstep(32.0, 42.0, z) * (1.0 - smoothstep(5.5, 9.0, absf(x)))
		var camp_dist: float = Vector2(x + 7.0, z + 12.0).length()
		var camp_flat: float = 1.0 - smoothstep(3.0, 7.0, camp_dist)
		var path_factor: float = 0.25 if absf(x) < 2.6 else 1.0
		var hills: float = _noise_hills.get_noise_2d(x * 1.2, z * 1.2) * 2.4 * path_factor
		hills *= (1.0 - camp_flat * 0.85) * (1.0 - cave_flat * 0.92)
		var side_cliff: float = smoothstep(18.0, 34.0, absf(x)) * 8.5
		var back_cliff: float = smoothstep(-36.0, -48.0, z) * 7.0
		var front_mountain: float = smoothstep(42.0, 52.0, z) * smoothstep(5.0, 15.0, absf(x)) * 9.0
		return hills + maxf(side_cliff, maxf(back_cliff, front_mountain)) * (1.0 - cave_flat)
	else:
		# Chapter 1: Pos Sektor IV datar di sekitar (0, 0), jalan aspal datar di z ~= 52
		var dx: float = maxf(absf(x) - 7.5, 0.0)
		var dz: float = maxf(absf(z) - 8.0, 0.0)
		var house_flat: float = smoothstep(0.0, 6.0, Vector2(dx, dz).length())
		var road_flat: float = smoothstep(0.0, 5.0, maxf(absf(z - 52.0) - 4.8, 0.0))
		var path_factor: float = 0.35 if absf(x) < 2.4 else 1.0
		var hills: float = _noise_hills.get_noise_2d(x, z) * 3.1 * path_factor
		return house_flat * road_flat * hills


static func build_terrain(parent: Node3D, is_ch2: bool) -> MeshInstance3D:
	_ensure_noise()
	var half_extent: float = 64.0 if not is_ch2 else 56.0
	var subdivisions: int = 64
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

			var path_amount: float = (1.0 - smoothstep(1.9, 3.3, absf(x)))
			if not is_ch2 and z > 46.5 and z < 57.5:
				path_amount = 1.0

			var moss_val: float = 0.5 + 0.5 * _noise_moss.get_noise_2d(x, z)
			var damp_val: float = 0.5 + 0.5 * _noise_damp.get_noise_2d(x, z)
			var moss_mask: float = smoothstep(0.44, 0.72, moss_val) * (1.0 - path_amount)
			var damp_mask: float = smoothstep(0.48, 0.78, damp_val) * (1.0 - path_amount * 0.65)

			var base_col: Color = Color(0.36, 0.33, 0.25) if not is_ch2 else Color(0.24, 0.26, 0.21)
			var moss_col: Color = Color(0.16, 0.34, 0.14)
			var damp_col: Color = Color(0.19, 0.18, 0.14)
			var trail_col: Color = Color(0.44, 0.36, 0.26)
			var tint: Color = base_col.lerp(moss_col, moss_mask * 0.85).lerp(damp_col, damp_mask * 0.48).lerp(trail_col, path_amount * 0.85)
			if not is_ch2 and absf(z - 52.0) < 3.8:
				tint = Color(0.18, 0.19, 0.20) # Jalan aspal gelap

			var idx: int = iz * verts_per_side + ix
			positions[idx] = Vector3(x, y, z)
			normals[idx] = n
			uvs[idx] = Vector2(x * 0.32, z * 0.32)
			colors[idx] = tint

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

	var mesh: ArrayMesh = st.commit()

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TerrainMesh"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.94
	if ResourceLoader.exists("res://assets/textures/forest_ground.png"):
		mat.albedo_texture = ResourceLoader.load("res://assets/textures/forest_ground.png") as Texture2D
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
