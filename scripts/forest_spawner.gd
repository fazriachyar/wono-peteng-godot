class_name ForestSpawner
extends Node3D

# Sistem vegetasi hutan lebat & detail tinggi (setara bevy_flora) berbasis MultiMeshInstance3D per chunk.
# - Pohon: Batang meruncing berakar + dahan kayu + mahkota daun berlapis bertekstur (bukan kerucut polos!)
# - Rumput: Rumpun 9 helai melengkung padat (opaque shader tanpa alpha discard -> kencang di Mali/PowerVR)
# - Pakis & Semak: 8 pelepah pakis melengkung + batu berlumut di lantai hutan

const CHUNK_SIZE: float = 24.0
const GRASS_VISIBILITY_DIST: float = 46.0
const FERN_VISIBILITY_DIST: float = 58.0
const TREE_VISIBILITY_DIST: float = 128.0

var _grass_mesh: ArrayMesh
var _fern_mesh: ArrayMesh
var _trunk_mesh: ArrayMesh
var _canopy_mesh: ArrayMesh
var _rock_mesh: ArrayMesh

var _grass_mat: ShaderMaterial
var _fern_mat: ShaderMaterial
var _trunk_mat: StandardMaterial3D
var _canopy_mat: ShaderMaterial
var _rock_mat: StandardMaterial3D


func _ensure_resources() -> void:
	if _grass_mesh != null:
		return

	_grass_mesh = _build_grass_clump_mesh()
	_fern_mesh = _build_fern_cluster_mesh()
	_trunk_mesh = _build_detailed_trunk_mesh()
	_canopy_mesh = _build_detailed_canopy_mesh()
	_rock_mesh = _build_mossy_rock_mesh()

	var grass_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_opaque.gdshader") as Shader
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = grass_shader
	_grass_mat.set_shader_parameter("root_color", Color(0.06, 0.11, 0.05, 1.0))
	_grass_mat.set_shader_parameter("tip_color", Color(0.24, 0.39, 0.17, 1.0))
	_grass_mat.set_shader_parameter("wind_strength", 0.10)
	_grass_mat.set_shader_parameter("wind_speed", 1.95)

	_fern_mat = ShaderMaterial.new()
	_fern_mat.shader = grass_shader
	_fern_mat.set_shader_parameter("root_color", Color(0.05, 0.13, 0.06, 1.0))
	_fern_mat.set_shader_parameter("tip_color", Color(0.19, 0.37, 0.16, 1.0))
	_fern_mat.set_shader_parameter("wind_strength", 0.055)
	_fern_mat.set_shader_parameter("wind_speed", 1.25)

	_trunk_mat = StandardMaterial3D.new()
	_trunk_mat.albedo_color = Color(0.72, 0.64, 0.56)
	_trunk_mat.roughness = 0.94
	if ResourceLoader.exists("res://assets/textures/tree_bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/tree_bark.png") as Texture2D

	var foliage_shader: Shader = ResourceLoader.load("res://shaders/wind_foliage.gdshader") as Shader
	_canopy_mat = ShaderMaterial.new()
	_canopy_mat.shader = foliage_shader
	_canopy_mat.set_shader_parameter("tint_color", Color(0.46, 0.64, 0.42, 1.0))
	_canopy_mat.set_shader_parameter("wind_strength", 0.15)
	_canopy_mat.set_shader_parameter("wind_speed", 1.45)
	if ResourceLoader.exists("res://assets/textures/tree_foliage.png"):
		_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/tree_foliage.png"))

	_rock_mat = StandardMaterial3D.new()
	_rock_mat.albedo_color = Color(0.36, 0.42, 0.34)
	_rock_mat.roughness = 0.95
	_rock_mat.uv1_triplanar = true
	_rock_mat.uv1_scale = Vector3(0.5, 0.5, 0.5)
	if ResourceLoader.exists("res://assets/textures/cave_limestone.png"):
		_rock_mat.albedo_texture = ResourceLoader.load("res://assets/textures/cave_limestone.png") as Texture2D


func populate_forest(is_ch2: bool) -> void:
	_ensure_resources()
	for child: Node in get_children():
		child.queue_free()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202602 if is_ch2 else 202601

	var half_extent: float = 52.0 if is_ch2 else 58.0
	var is_mobile: bool = GameManager.quality_low

	# Hutan benar-benar lebat & rapat seperti hutan pinus tropis, tetap ringan via chunked MultiMesh
	var grass_per_chunk: int = 260 if is_mobile else 380
	var ferns_per_chunk: int = 72 if is_mobile else 108
	var trees_per_chunk: int = 24 if is_mobile else 32
	var rocks_per_chunk: int = 7 if is_mobile else 10

	var min_cx: int = int(floorf(-half_extent / CHUNK_SIZE))
	var max_cx: int = int(floorf(half_extent / CHUNK_SIZE))

	var collider_root: StaticBody3D = StaticBody3D.new()
	collider_root.name = "TreeColliders"
	collider_root.collision_layer = 1
	collider_root.collision_mask = 0
	add_child(collider_root)

	for cz: int in range(min_cx, max_cx + 1):
		for cx: int in range(min_cx, max_cx + 1):
			var chunk_origin_x: float = float(cx) * CHUNK_SIZE
			var chunk_origin_z: float = float(cz) * CHUNK_SIZE

			var grass_xforms: Array[Transform3D] = []
			var grass_colors: Array[Color] = []
			var fern_xforms: Array[Transform3D] = []
			var fern_colors: Array[Color] = []
			var trunk_xforms: Array[Transform3D] = []
			var canopy_xforms: Array[Transform3D] = []
			var rock_xforms: Array[Transform3D] = []

			# 1. Rumput lebat berumpun
			for i: int in range(grass_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.82, 1.52)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.85, 1.4), s))
				grass_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.03, wz)))
				var shade: float = rng.randf_range(0.68, 1.15)
				grass_colors.append(Color(shade * 0.90, shade, shade * 0.84, 1.0))

			# 2. Pakis & semak daun lantai hutan lebat
			for i: int in range(ferns_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.95, 1.85)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.85, 1.35), s))
				fern_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.04, wz)))
				var shade: float = rng.randf_range(0.64, 1.10)
				fern_colors.append(Color(shade * 0.84, shade, shade * 0.84, 1.0))

			# 3. Pohon pinus & rimba tinggi rapat (batang bercabang + kanopi daun bertekstur)
			for i: int in range(trees_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				var wz: float = chunk_origin_z + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var h_scale: float = rng.randf_range(0.90, 1.55)
				var r_scale: float = rng.randf_range(0.85, 1.35)
				var yaw: float = rng.randf_range(0.0, TAU)
				var lean_x: float = rng.randf_range(-0.045, 0.045)
				var lean_z: float = rng.randf_range(-0.045, 0.045)
				var rot: Basis = Basis.from_euler(Vector3(lean_x, yaw, lean_z))

				var tree_basis: Basis = rot.scaled(Vector3(r_scale, h_scale, r_scale))
				var tree_pos: Vector3 = Vector3(wx, wy - 0.15, wz)
				trunk_xforms.append(Transform3D(tree_basis, tree_pos))
				canopy_xforms.append(Transform3D(tree_basis, tree_pos))

				if absf(wx) < 36.0 and absf(wz) < 52.0:
					var cs: CollisionShape3D = CollisionShape3D.new()
					var cyl: CylinderShape3D = CylinderShape3D.new()
					cyl.radius = 0.34 * r_scale
					cyl.height = 4.2
					cs.shape = cyl
					cs.position = Vector3(wx, wy + 2.0, wz)
					collider_root.add_child(cs)

			# 4. Batu hutan berlumut
			for i: int in range(rocks_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(1.0, CHUNK_SIZE - 1.0)
				var wz: float = chunk_origin_z + rng.randf_range(1.0, CHUNK_SIZE - 1.0)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var rs: Vector3 = Vector3(rng.randf_range(0.5, 1.4), rng.randf_range(0.35, 0.85), rng.randf_range(0.5, 1.3))
				var rb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(rs)
				rock_xforms.append(Transform3D(rb, Vector3(wx, wy - 0.08, wz)))

			if not grass_xforms.is_empty():
				_spawn_chunk_multimesh("Grass_%d_%d" % [cx, cz], _grass_mesh, _grass_mat, grass_xforms, grass_colors, false, GRASS_VISIBILITY_DIST)
			if not fern_xforms.is_empty():
				_spawn_chunk_multimesh("Ferns_%d_%d" % [cx, cz], _fern_mesh, _fern_mat, fern_xforms, fern_colors, false, FERN_VISIBILITY_DIST)
			if not trunk_xforms.is_empty():
				_spawn_chunk_multimesh("Trunks_%d_%d" % [cx, cz], _trunk_mesh, _trunk_mat, trunk_xforms, [], true, TREE_VISIBILITY_DIST)
			if not canopy_xforms.is_empty():
				_spawn_chunk_multimesh("Canopy_%d_%d" % [cx, cz], _canopy_mesh, _canopy_mat, canopy_xforms, [], not is_mobile, TREE_VISIBILITY_DIST)
			if not rock_xforms.is_empty():
				_spawn_chunk_multimesh("Rocks_%d_%d" % [cx, cz], _rock_mesh, _rock_mat, rock_xforms, [], false, FERN_VISIBILITY_DIST)

	_spawn_foraging_items(rng, is_ch2)


func _spawn_chunk_multimesh(
	node_name: String,
	mesh: Mesh,
	mat: Material,
	xforms: Array[Transform3D],
	colors: Array[Color],
	cast_shadows: bool,
	vis_dist: float
) -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colors.is_empty()
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
		if mm.use_colors:
			mm.set_instance_color(i, colors[i])

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = vis_dist
	mmi.visibility_range_end_margin = 5.0
	add_child(mmi)


func _is_excluded_for_grass(x: float, z: float, is_ch2: bool) -> bool:
	if absf(x) < 1.9:
		return true
	if is_ch2:
		if Vector2(x + 7.0, z + 12.0).length() < 4.4:
			return true
		if z > 36.0 and absf(x) < 7.2:
			return true
		if absf(x) > 28.0:
			return true
	else:
		if absf(x) < 7.8 and absf(z) < 8.6:
			return true
		if absf(z - 52.0) < 5.0:
			return true
		if z > 55.5 and z < 63.0 and absf(x) < 4.0:
			return true
	return false


func _is_excluded_for_tree(x: float, z: float, is_ch2: bool) -> bool:
	if absf(x) < 3.1:
		return true
	if is_ch2:
		if Vector2(x + 7.0, z + 12.0).length() < 6.4:
			return true
		if z > 34.0 and absf(x) < 9.2:
			return true
		if absf(x) > 26.0:
			return true
	else:
		if absf(x) < 9.6 and absf(z) < 10.6:
			return true
		if absf(z - 52.0) < 6.6:
			return true
		if z > 55.0 and z < 63.5 and absf(x) < 5.5:
			return true
	return false


func _spawn_foraging_items(rng: RandomNumberGenerator, is_ch2: bool) -> void:
	var items_catalog: Array[Dictionary] = [
		{"id": "berry", "label": "Berry Hutan", "color": Color(0.72, 0.14, 0.24)},
		{"id": "mushroom", "label": "Jamur Liar", "color": Color(0.84, 0.70, 0.48)},
		{"id": "herb", "label": "Herbal Hutan", "color": Color(0.24, 0.66, 0.28)},
		{"id": "honey", "label": "Madu Liar", "color": Color(0.90, 0.66, 0.14)},
		{"id": "bamboo_water", "label": "Air Bambu", "color": Color(0.32, 0.64, 0.34)},
		{"id": "resin", "label": "Getah Pinus", "color": Color(0.78, 0.46, 0.16)},
	]

	var count: int = 18 if not is_ch2 else 14
	for i: int in range(count):
		var entry: Dictionary = items_catalog[i % items_catalog.size()]
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var wx: float = side * rng.randf_range(3.2, 16.0)
		var wz: float = rng.randf_range(-28.0, 42.0) if not is_ch2 else rng.randf_range(-24.0, 30.0)
		if not is_ch2 and absf(wx) < 9.0 and absf(wz) < 9.5:
			continue
		var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)

		var pickup: Interactable = Interactable.new()
		pickup.name = "Forage_%s_%d" % [str(entry["id"]), i]
		pickup.prompt_label = "Ambil %s" % str(entry["label"])
		pickup.consumable_id = str(entry["id"])
		pickup.consumable_label = str(entry["label"])
		pickup.one_shot = true
		pickup.disappear_on_use = true
		pickup.interact_radius = 3.2
		pickup.position = Vector3(wx, wy + 0.18, wz)

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = entry["color"] as Color
		mat.emission_enabled = true
		mat.emission = (entry["color"] as Color) * 0.24
		mat.roughness = 0.65

		# Cluster kecil 3 buah/tangkai agar lebih organik daripada 1 bola
		for j: int in range(3):
			var mi: MeshInstance3D = MeshInstance3D.new()
			var mesh: SphereMesh = SphereMesh.new()
			mesh.radius = 0.12 + float(j == 0) * 0.04
			mesh.height = 0.24 + float(j == 0) * 0.06
			mesh.radial_segments = 8
			mesh.rings = 4
			mi.mesh = mesh
			mi.position = Vector3(cos(float(j) * 2.1) * 0.14, float(j == 0) * 0.05, sin(float(j) * 2.1) * 0.14)
			mi.material_override = mat
			pickup.add_child(mi)

		var cs: CollisionShape3D = CollisionShape3D.new()
		var sphere: SphereShape3D = SphereShape3D.new()
		sphere.radius = 0.48
		cs.shape = sphere
		pickup.add_child(cs)
		add_child(pickup)


func _build_grass_clump_mesh() -> ArrayMesh:
	# 9 helai rumput melengkung rapat dalam 1 clump solid (tampak lebat & alami tanpa alpha discard!)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for idx: int in range(9):
		var ang: float = float(idx) * (TAU / 9.0) + float(idx % 2) * 0.22
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var ring_r: float = 0.05 + float(idx % 3) * 0.07
		var offset: Vector3 = dir * ring_r
		var half_w: float = 0.048
		var height: float = 0.42 + float(idx % 4) * 0.15
		var bend: Vector3 = dir * (0.14 + float(idx % 3) * 0.06)

		var b0: Vector3 = offset - perp * half_w
		var b1: Vector3 = offset + perp * half_w
		var m0: Vector3 = offset - perp * (half_w * 0.52) + Vector3(0.0, height * 0.56, 0.0) + bend * 0.38
		var m1: Vector3 = offset + perp * (half_w * 0.52) + Vector3(0.0, height * 0.56, 0.0) + bend * 0.38
		var tip: Vector3 = offset + Vector3(0.0, height, 0.0) + bend
		var n: Vector3 = Vector3(dir.x * 0.25, 0.96, dir.z * 0.25).normalized()

		_add_tri(st, b0, b1, m1, Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.56), n)
		_add_tri(st, b0, m1, m0, Vector2(0, 0), Vector2(1, 0.56), Vector2(0, 0.56), n)
		_add_tri(st, m0, m1, tip, Vector2(0, 0.56), Vector2(1, 0.56), Vector2(0.5, 1.0), n)
	return st.commit()


func _build_fern_cluster_mesh() -> ArrayMesh:
	# 8 pelepah pakis bertingkat (luar melengkung rendah + dalam tegak)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(8):
		var is_inner: bool = (i >= 5)
		var ang: float = float(i) * (TAU / 5.0) + (0.6 if is_inner else 0.0)
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var len_f: float = (0.58 if is_inner else 0.92) + float(i % 2) * 0.16
		var h_mid: float = 0.52 if is_inner else 0.42
		var h_tip: float = 0.44 if is_inner else 0.20
		var w_base: float = 0.11
		var w_mid: float = 0.24

		var b0: Vector3 = -perp * w_base
		var b1: Vector3 = perp * w_base
		var m0: Vector3 = dir * (len_f * 0.52) + Vector3(0.0, h_mid, 0.0) - perp * w_mid
		var m1: Vector3 = dir * (len_f * 0.52) + Vector3(0.0, h_mid, 0.0) + perp * w_mid
		var tip: Vector3 = dir * len_f + Vector3(0.0, h_tip, 0.0)
		var n: Vector3 = Vector3(dir.x * 0.18, 0.98, dir.z * 0.18).normalized()

		_add_tri(st, b0, b1, m1, Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.55), n)
		_add_tri(st, b0, m1, m0, Vector2(0, 0), Vector2(1, 0.55), Vector2(0, 0.55), n)
		_add_tri(st, m0, m1, tip, Vector2(0, 0.55), Vector2(1, 0.55), Vector2(0.5, 1.0), n)
	return st.commit()


func _build_detailed_trunk_mesh() -> ArrayMesh:
	# Batang pinus 8 sisi berakar melebar + 6 cabang kayu menjulur keluar (bukan silinder polos!)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings: Array = [
		[0.0, 0.46, 0.0],
		[1.0, 0.34, 0.6],
		[3.6, 0.28, 2.2],
		[6.4, 0.20, 4.0],
		[9.2, 0.10, 5.8],
		[10.8, 0.03, 6.8],
	]
	var segs: int = 8
	for r_idx: int in range(rings.size() - 1):
		var y0: float = float(rings[r_idx][0])
		var rad0: float = float(rings[r_idx][1])
		var v0: float = float(rings[r_idx][2])
		var y1: float = float(rings[r_idx + 1][0])
		var rad1: float = float(rings[r_idx + 1][1])
		var v1: float = float(rings[r_idx + 1][2])
		for s: int in range(segs):
			var a0: float = float(s) * TAU / float(segs)
			var a1: float = float(s + 1) * TAU / float(segs)
			var u0: float = float(s) / float(segs)
			var u1: float = float(s + 1) / float(segs)
			var p00: Vector3 = Vector3(cos(a0) * rad0, y0, sin(a0) * rad0)
			var p10: Vector3 = Vector3(cos(a1) * rad0, y0, sin(a1) * rad0)
			var p01: Vector3 = Vector3(cos(a0) * rad1, y1, sin(a0) * rad1)
			var p11: Vector3 = Vector3(cos(a1) * rad1, y1, sin(a1) * rad1)
			var n: Vector3 = Vector3(cos((a0 + a1) * 0.5), 0.1, sin((a0 + a1) * 0.5)).normalized()
			_add_tri(st, p00, p10, p11, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), n)
			_add_tri(st, p00, p11, p01, Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1), n)

	# 6 dahan kayu menyamping di ketinggian 3.2m..7.8m
	for b: int in range(6):
		var by: float = 3.2 + float(b) * 0.85
		var bang: float = float(b) * 2.15
		var bdir: Vector3 = Vector3(cos(bang), 0.12, sin(bang)).normalized()
		var bperp: Vector3 = Vector3(-bdir.z, 0.0, bdir.x).normalized()
		var blen: float = 2.3 - float(b) * 0.18
		var root_p: Vector3 = Vector3(0.0, by, 0.0)
		var tip_p: Vector3 = root_p + bdir * blen + Vector3(0.0, -0.25, 0.0)
		var w0: float = 0.09
		var w1: float = 0.03
		_add_tri(st, root_p - bperp * w0, root_p + bperp * w0, tip_p + bperp * w1, Vector2(0, 0), Vector2(0.3, 0), Vector2(0.3, 1.5), Vector3.UP)
		_add_tri(st, root_p - bperp * w0, tip_p + bperp * w1, tip_p - bperp * w1, Vector2(0, 0), Vector2(0.3, 1.5), Vector2(0, 1.5), Vector3.UP)

	return st.commit()


func _build_detailed_canopy_mesh() -> ArrayMesh:
	# 16 cabang daun pinus/rimba bertekstur menyebar ke segala arah (seperti pohon Bevy!)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var layers: Array = [
		[2.8, 3.1, 6],  # [y_height, branch_radius, bough_count]
		[4.4, 2.75, 6],
		[6.1, 2.25, 5],
		[7.7, 1.65, 4],
		[9.2, 1.05, 3],
	]
	for l_idx: int in range(layers.size()):
		var y_h: float = float(layers[l_idx][0])
		var rad: float = float(layers[l_idx][1])
		var cnt: int = int(layers[l_idx][2])
		for b: int in range(cnt):
			var ang: float = float(b) * (TAU / float(cnt)) + float(l_idx) * 0.55
			var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
			var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
			var w: float = rad * 0.58
			var p_in: Vector3 = Vector3(0.0, y_h + 0.35, 0.0)
			var p_out: Vector3 = dir * rad + Vector3(0.0, y_h - 0.55, 0.0)

			# Kartu daun datar miring ke bawah (drooping pine bough)
			var c0: Vector3 = p_in - perp * (w * 0.55)
			var c1: Vector3 = p_in + perp * (w * 0.55)
			var c2: Vector3 = p_out + perp * w
			var c3: Vector3 = p_out - perp * w
			var n_up: Vector3 = Vector3(dir.x * 0.25, 0.96, dir.z * 0.25).normalized()
			_add_tri(st, c0, c1, c2, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), n_up)
			_add_tri(st, c0, c2, c3, Vector2(0, 0), Vector2(1, 1), Vector2(0, 1), n_up)

			# Kartu daun vertikal silang agar siluet dari samping selalu penuh & rimbun
			var v0: Vector3 = p_in + Vector3(0.0, 0.55, 0.0)
			var v1: Vector3 = p_in + Vector3(0.0, -0.35, 0.0)
			var v2: Vector3 = p_out + Vector3(0.0, -0.55, 0.0)
			var v3: Vector3 = p_out + Vector3(0.0, 0.38, 0.0)
			_add_tri(st, v0, v1, v2, Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), perp)
			_add_tri(st, v0, v2, v3, Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), perp)

	return st.commit()


func _build_mossy_rock_mesh() -> ArrayMesh:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.55
	sphere.height = 0.78
	sphere.radial_segments = 8
	sphere.rings = 5
	var st: SurfaceTool = SurfaceTool.new()
	st.create_from(sphere, 0)
	return st.commit()


func _add_tri(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	ua: Vector2,
	ub: Vector2,
	uc: Vector2,
	n: Vector3
) -> void:
	st.set_color(Color.WHITE)
	st.set_normal(n)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_normal(n)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_normal(n)
	st.set_uv(uc)
	st.add_vertex(c)
