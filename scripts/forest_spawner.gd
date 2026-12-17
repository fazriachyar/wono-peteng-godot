class_name ForestSpawner
extends Node3D

# Pengganti bevy_flora yang ramah GPU mobile (Adreno, Mali, PowerVR):
# - MultiMeshInstance3D dibagi per chunk 24x24m untuk frustum culling & distance culling optimal
# - Rumput & pakis memakai mesh solid low-poly (tanpa alpha discard -> Early-Z tetap aktif!)
# - Kanopi daun pohon memakai ALPHA_SCISSOR_THRESHOLD = 0.5 dengan wind_foliage.gdshader
# - Shadow dimatikan pada rumput/pakis; hanya aktif pada pohon besar

const CHUNK_SIZE: float = 24.0
const GRASS_VISIBILITY_DIST: float = 42.0
const FERN_VISIBILITY_DIST: float = 52.0
const TREE_VISIBILITY_DIST: float = 115.0

var _grass_mesh: ArrayMesh
var _fern_mesh: ArrayMesh
var _trunk_mesh: CylinderMesh
var _canopy_mesh: ArrayMesh

var _grass_mat: ShaderMaterial
var _fern_mat: ShaderMaterial
var _trunk_mat: StandardMaterial3D
var _canopy_mat: ShaderMaterial


func _ensure_resources() -> void:
	if _grass_mesh != null:
		return

	_grass_mesh = _build_grass_clump_mesh()
	_fern_mesh = _build_fern_cluster_mesh()
	_canopy_mesh = _build_pine_canopy_mesh()

	_trunk_mesh = CylinderMesh.new()
	_trunk_mesh.top_radius = 0.16
	_trunk_mesh.bottom_radius = 0.34
	_trunk_mesh.height = 7.6
	_trunk_mesh.radial_segments = 6
	_trunk_mesh.rings = 1

	var grass_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_opaque.gdshader") as Shader
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = grass_shader
	_grass_mat.set_shader_parameter("root_color", Color(0.07, 0.12, 0.06, 1.0))
	_grass_mat.set_shader_parameter("tip_color", Color(0.22, 0.35, 0.16, 1.0))
	_grass_mat.set_shader_parameter("wind_strength", 0.095)
	_grass_mat.set_shader_parameter("wind_speed", 1.85)

	_fern_mat = ShaderMaterial.new()
	_fern_mat.shader = grass_shader
	_fern_mat.set_shader_parameter("root_color", Color(0.06, 0.14, 0.07, 1.0))
	_fern_mat.set_shader_parameter("tip_color", Color(0.18, 0.34, 0.17, 1.0))
	_fern_mat.set_shader_parameter("wind_strength", 0.045)
	_fern_mat.set_shader_parameter("wind_speed", 1.2)

	_trunk_mat = StandardMaterial3D.new()
	_trunk_mat.albedo_color = Color(0.45, 0.35, 0.27)
	_trunk_mat.roughness = 0.94
	if ResourceLoader.exists("res://assets/textures/tree_bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/tree_bark.png") as Texture2D

	var foliage_shader: Shader = ResourceLoader.load("res://shaders/wind_foliage.gdshader") as Shader
	_canopy_mat = ShaderMaterial.new()
	_canopy_mat.shader = foliage_shader
	_canopy_mat.set_shader_parameter("tint_color", Color(0.32, 0.48, 0.30, 1.0))
	_canopy_mat.set_shader_parameter("wind_strength", 0.14)
	_canopy_mat.set_shader_parameter("wind_speed", 1.4)
	if ResourceLoader.exists("res://assets/textures/tree_foliage.png"):
		_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/tree_foliage.png"))


func populate_forest(is_ch2: bool) -> void:
	_ensure_resources()
	for child: Node in get_children():
		child.queue_free()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202602 if is_ch2 else 202601

	var half_extent: float = 52.0 if is_ch2 else 58.0
	var is_mobile: bool = GameManager.quality_low

	# Kerapatan tinggi namun tetap ringan karena MultiMesh per chunk + solid opaque blades
	var grass_per_chunk: int = 165 if is_mobile else 250
	var ferns_per_chunk: int = 44 if is_mobile else 68
	var trees_per_chunk: int = 13 if is_mobile else 18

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

			# 1. Rumput lebat per chunk
			for i: int in range(grass_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.75, 1.38)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.85, 1.3), s))
				grass_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.03, wz)))
				var shade: float = rng.randf_range(0.72, 1.12)
				grass_colors.append(Color(shade * 0.92, shade, shade * 0.88, 1.0))

			# 2. Pakis & semak daun statis lebat per chunk
			for i: int in range(ferns_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.95, 1.65)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.85, 1.25), s))
				fern_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.04, wz)))
				var shade: float = rng.randf_range(0.68, 1.08)
				fern_colors.append(Color(shade * 0.85, shade, shade * 0.86, 1.0))

			# 3. Pohon pinus & hutan tinggi per chunk
			for i: int in range(trees_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(1.5, CHUNK_SIZE - 1.5)
				var wz: float = chunk_origin_z + rng.randf_range(1.5, CHUNK_SIZE - 1.5)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var h_scale: float = rng.randf_range(0.85, 1.45)
				var r_scale: float = rng.randf_range(0.82, 1.28)
				var yaw: float = rng.randf_range(0.0, TAU)
				var lean_x: float = rng.randf_range(-0.04, 0.04)
				var lean_z: float = rng.randf_range(-0.04, 0.04)
				var rot: Basis = Basis.from_euler(Vector3(lean_x, yaw, lean_z))

				var trunk_basis: Basis = rot.scaled(Vector3(r_scale, h_scale, r_scale))
				trunk_xforms.append(Transform3D(trunk_basis, Vector3(wx, wy + 3.75 * h_scale, wz)))

				var canopy_basis: Basis = rot.scaled(Vector3(r_scale * 1.15, h_scale * 1.05, r_scale * 1.15))
				canopy_xforms.append(Transform3D(canopy_basis, Vector3(wx, wy + 3.4 * h_scale, wz)))

				# Collider batang pohon di area yang bisa dilalui pemain
				if absf(wx) < 34.0 and absf(wz) < 50.0:
					var cs: CollisionShape3D = CollisionShape3D.new()
					var cyl: CylinderShape3D = CylinderShape3D.new()
					cyl.radius = 0.36 * r_scale
					cyl.height = 4.0
					cs.shape = cyl
					cs.position = Vector3(wx, wy + 2.0, wz)
					collider_root.add_child(cs)

			if not grass_xforms.is_empty():
				_spawn_chunk_multimesh("Grass_%d_%d" % [cx, cz], _grass_mesh, _grass_mat, grass_xforms, grass_colors, false, GRASS_VISIBILITY_DIST)
			if not fern_xforms.is_empty():
				_spawn_chunk_multimesh("Ferns_%d_%d" % [cx, cz], _fern_mesh, _fern_mat, fern_xforms, fern_colors, false, FERN_VISIBILITY_DIST)
			if not trunk_xforms.is_empty():
				_spawn_chunk_multimesh("Trunks_%d_%d" % [cx, cz], _trunk_mesh, _trunk_mat, trunk_xforms, [], true, TREE_VISIBILITY_DIST)
			if not canopy_xforms.is_empty():
				_spawn_chunk_multimesh("Canopy_%d_%d" % [cx, cz], _canopy_mesh, _canopy_mat, canopy_xforms, [], not is_mobile, TREE_VISIBILITY_DIST)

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
	mmi.visibility_range_end_margin = 4.0
	add_child(mmi)


func _is_excluded_for_grass(x: float, z: float, is_ch2: bool) -> bool:
	if absf(x) < 1.85:
		return true # Jalur setapak bersih
	if is_ch2:
		if Vector2(x + 7.0, z + 12.0).length() < 4.2:
			return true # Kamp pembalak
		if z > 36.0 and absf(x) < 7.0:
			return true # Mulut & lorong gua
		if absf(x) > 28.0:
			return true # Tebing curam
	else:
		if absf(x) < 7.2 and absf(z) < 7.8:
			return true # Area rumah pos
		if absf(z - 52.0) < 4.5:
			return true # Jalan aspal
	return false


func _is_excluded_for_tree(x: float, z: float, is_ch2: bool) -> bool:
	if absf(x) < 3.6:
		return true
	if is_ch2:
		if Vector2(x + 7.0, z + 12.0).length() < 6.5:
			return true
		if z > 34.0 and absf(x) < 9.5:
			return true
		if absf(x) > 25.0:
			return true
	else:
		if absf(x) < 10.0 and absf(z) < 10.5:
			return true
		if absf(z - 52.0) < 6.8:
			return true
	return false


func _spawn_foraging_items(rng: RandomNumberGenerator, is_ch2: bool) -> void:
	var items_catalog: Array[Dictionary] = [
		{"id": "berry", "label": "Berry Hutan", "color": Color(0.68, 0.14, 0.22)},
		{"id": "mushroom", "label": "Jamur Liar", "color": Color(0.82, 0.68, 0.48)},
		{"id": "herb", "label": "Herbal Hutan", "color": Color(0.24, 0.64, 0.28)},
		{"id": "honey", "label": "Madu Liar", "color": Color(0.88, 0.64, 0.14)},
		{"id": "bamboo_water", "label": "Air Bambu", "color": Color(0.32, 0.62, 0.34)},
		{"id": "resin", "label": "Getah Pinus", "color": Color(0.76, 0.45, 0.16)},
	]

	var count: int = 16 if not is_ch2 else 12
	for i: int in range(count):
		var entry: Dictionary = items_catalog[i % items_catalog.size()]
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var wx: float = side * rng.randf_range(3.5, 16.0)
		var wz: float = rng.randf_range(-28.0, 42.0) if not is_ch2 else rng.randf_range(-24.0, 30.0)
		if not is_ch2 and absf(wx) < 8.5 and absf(wz) < 8.5:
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
		pickup.position = Vector3(wx, wy + 0.22, wz)

		var mi: MeshInstance3D = MeshInstance3D.new()
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 0.20
		mesh.height = 0.34
		mesh.radial_segments = 8
		mesh.rings = 4
		mi.mesh = mesh
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = entry["color"] as Color
		mat.emission_enabled = true
		mat.emission = (entry["color"] as Color) * 0.28
		mat.roughness = 0.6
		mi.material_override = mat
		pickup.add_child(mi)

		var cs: CollisionShape3D = CollisionShape3D.new()
		var sphere: SphereShape3D = SphereShape3D.new()
		sphere.radius = 0.45
		cs.shape = sphere
		pickup.add_child(cs)
		add_child(pickup)


func _build_grass_clump_mesh() -> ArrayMesh:
	# 5 helai rumput runcing miring dalam 1 clump solid (opaque penuh, tanpa alpha cutout!)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var angles: Array[float] = [0.0, 1.25, 2.51, 3.77, 5.02]
	for idx: int in range(angles.size()):
		var ang: float = angles[idx]
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var offset: Vector3 = dir * 0.08
		var half_w: float = 0.055
		var height: float = 0.46 + float(idx % 3) * 0.14
		var bend: Vector3 = dir * 0.15

		var b0: Vector3 = offset - perp * half_w
		var b1: Vector3 = offset + perp * half_w
		var mid0: Vector3 = offset - perp * (half_w * 0.55) + Vector3(0.0, height * 0.55, 0.0) + bend * 0.35
		var mid1: Vector3 = offset + perp * (half_w * 0.55) + Vector3(0.0, height * 0.55, 0.0) + bend * 0.35
		var tip: Vector3 = offset + Vector3(0.0, height, 0.0) + bend
		var n: Vector3 = Vector3(dir.x * 0.3, 0.95, dir.z * 0.3).normalized()

		# Segmen bawah
		_add_tri(st, b0, b1, mid1, Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.55), n)
		_add_tri(st, b0, mid1, mid0, Vector2(0, 0), Vector2(1, 0.55), Vector2(0, 0.55), n)
		# Segmen atas runcing
		_add_tri(st, mid0, mid1, tip, Vector2(0, 0.55), Vector2(1, 0.55), Vector2(0.5, 1.0), n)
	return st.commit()


func _build_fern_cluster_mesh() -> ArrayMesh:
	# 6 pelepah pakis melengkung keluar untuk semak bawah hutan lebat
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(6):
		var ang: float = float(i) * (TAU / 6.0) + 0.25
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var len_f: float = 0.72 + float(i % 2) * 0.18
		var h_mid: float = 0.38
		var h_tip: float = 0.22
		var w_base: float = 0.12
		var w_mid: float = 0.22

		var b0: Vector3 = -perp * w_base
		var b1: Vector3 = perp * w_base
		var m0: Vector3 = dir * (len_f * 0.55) + Vector3(0.0, h_mid, 0.0) - perp * w_mid
		var m1: Vector3 = dir * (len_f * 0.55) + Vector3(0.0, h_mid, 0.0) + perp * w_mid
		var tip: Vector3 = dir * len_f + Vector3(0.0, h_tip, 0.0)
		var n: Vector3 = Vector3(dir.x * 0.2, 0.98, dir.z * 0.2).normalized()

		_add_tri(st, b0, b1, m1, Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.6), n)
		_add_tri(st, b0, m1, m0, Vector2(0, 0), Vector2(1, 0.6), Vector2(0, 0.6), n)
		_add_tri(st, m0, m1, tip, Vector2(0, 0.6), Vector2(1, 0.6), Vector2(0.5, 1.0), n)
	return st.commit()


func _build_pine_canopy_mesh() -> ArrayMesh:
	# 3 tingkat kerucut pinus bersusun dalam 1 mesh ringan (low-poly, silhouette lebat)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tiers: Array[Array] = [
		[0.0, 2.75, 3.1],  # [y_base, radius, height]
		[1.8, 2.25, 2.9],
		[3.5, 1.60, 2.7],
	]
	var segs: int = 7
	for tier: Array in tiers:
		var yb: float = float(tier[0])
		var rad: float = float(tier[1])
		var h: float = float(tier[2])
		var apex: Vector3 = Vector3(0.0, yb + h, 0.0)
		for s: int in range(segs):
			var a0: float = float(s) * TAU / float(segs)
			var a1: float = float(s + 1) * TAU / float(segs)
			var p0: Vector3 = Vector3(cos(a0) * rad, yb, sin(a0) * rad)
			var p1: Vector3 = Vector3(cos(a1) * rad, yb, sin(a1) * rad)
			var n: Vector3 = ((p0 + p1) * 0.5 - Vector3(0.0, yb - 1.2, 0.0)).normalized()
			_add_tri(st, p0, p1, apex, Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(0.5, 0.0), n)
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
