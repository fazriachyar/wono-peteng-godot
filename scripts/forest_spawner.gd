class_name ForestSpawner
extends Node3D

# Sistem vegetasi hutan lebat & bervariasi (terinspirasi bevy_flora) berbasis MultiMeshInstance3D per chunk.
# - 5 arketipe pohon 3D organik berbeda:
#   0: Pinus Tinggi Asimetris (batang melengkung + dahan 3D + ranting jarum pinus RGBA cutout)
#   1: Pohon Rimba Tropis Berkanopi Lebar (batang berbanir bercabang 4 dahan utama + tajuk daun lebar)
#   2: Pohon Tua Bengkok / Gnarled (batang miring berliku + cabang tak beraturan, sangat atmosferik)
#   3: Pinus Muda Ramping (pengisi tajuk menengah agar siluet hutan berlapis)
#   4: Pohon Mati / Snag Kering (batang & dahan patah tanpa daun untuk variasi siluet horor)
# - Rumput & pakis melengkung halus (opaque shader tanpa alpha discard -> kencang di Android)

const CHUNK_SIZE: float = 24.0
const GRASS_VISIBILITY_DIST: float = 46.0
const FERN_VISIBILITY_DIST: float = 58.0
const TREE_VISIBILITY_DIST: float = 128.0
const ARCHETYPE_COUNT: int = 5

var _grass_mesh: ArrayMesh
var _fern_mesh: ArrayMesh
var _rock_mesh: ArrayMesh

# Array berisi 5 ArrayMesh batang (index 0..4) dan 5 ArrayMesh kanopi (index 4 null untuk snag mati)
var _trunk_meshes: Array = []
var _canopy_meshes: Array = []
var _canopy_is_broadleaf: Array = [false, true, true, false, false]

var _grass_mat: ShaderMaterial
var _fern_mat: ShaderMaterial
var _trunk_mat: StandardMaterial3D
var _pine_canopy_mat: ShaderMaterial
var _broadleaf_canopy_mat: ShaderMaterial
var _rock_mat: StandardMaterial3D


func _ensure_resources() -> void:
	if _grass_mesh != null:
		return

	_grass_mesh = _build_grass_clump_mesh()
	_fern_mesh = _build_fern_cluster_mesh()
	_rock_mesh = _build_mossy_rock_mesh()

	_trunk_meshes.clear()
	_canopy_meshes.clear()
	_build_all_tree_archetypes()

	var grass_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_opaque.gdshader") as Shader
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = grass_shader
	_grass_mat.set_shader_parameter("root_color", Color(0.06, 0.11, 0.05, 1.0))
	_grass_mat.set_shader_parameter("tip_color", Color(0.24, 0.39, 0.17, 1.0))
	_grass_mat.set_shader_parameter("wind_strength", 0.10)
	_grass_mat.set_shader_parameter("wind_speed", 1.95)

	_fern_mat = ShaderMaterial.new()
	_fern_mat.shader = grass_shader
	_fern_mat.set_shader_parameter("root_color", Color(0.05, 0.12, 0.05, 1.0))
	_fern_mat.set_shader_parameter("tip_color", Color(0.18, 0.35, 0.15, 1.0))
	_fern_mat.set_shader_parameter("wind_strength", 0.055)
	_fern_mat.set_shader_parameter("wind_speed", 1.25)

	_trunk_mat = StandardMaterial3D.new()
	_trunk_mat.albedo_color = Color(0.68, 0.60, 0.52)
	_trunk_mat.roughness = 0.94
	_trunk_mat.vertex_color_use_as_albedo = true
	if ResourceLoader.exists("res://assets/textures/tree_bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/tree_bark.png") as Texture2D

	var foliage_shader: Shader = ResourceLoader.load("res://shaders/wind_foliage.gdshader") as Shader

	_pine_canopy_mat = ShaderMaterial.new()
	_pine_canopy_mat.shader = foliage_shader
	_pine_canopy_mat.set_shader_parameter("tint_color", Color(0.76, 0.88, 0.72, 1.0))
	_pine_canopy_mat.set_shader_parameter("wind_strength", 0.14)
	_pine_canopy_mat.set_shader_parameter("wind_speed", 1.38)
	if ResourceLoader.exists("res://assets/textures/pine_bough_alpha.png"):
		_pine_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/pine_bough_alpha.png"))

	_broadleaf_canopy_mat = ShaderMaterial.new()
	_broadleaf_canopy_mat.shader = foliage_shader
	_broadleaf_canopy_mat.set_shader_parameter("tint_color", Color(0.78, 0.90, 0.70, 1.0))
	_broadleaf_canopy_mat.set_shader_parameter("wind_strength", 0.17)
	_broadleaf_canopy_mat.set_shader_parameter("wind_speed", 1.55)
	if ResourceLoader.exists("res://assets/textures/jungle_leaf_alpha.png"):
		_broadleaf_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/jungle_leaf_alpha.png"))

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

	var grass_per_chunk: int = 240 if is_mobile else 350
	var ferns_per_chunk: int = 64 if is_mobile else 96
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
			var rock_xforms: Array[Transform3D] = []

			# Per-arketipe arrays (untyped outer Array agar lolos parser Godot 4.3)
			var arch_xforms: Array = []
			var arch_trunk_colors: Array = []
			var arch_canopy_colors: Array = []
			for a_idx: int in range(ARCHETYPE_COUNT):
				var xf_list: Array[Transform3D] = []
				var tc_list: Array[Color] = []
				var cc_list: Array[Color] = []
				arch_xforms.append(xf_list)
				arch_trunk_colors.append(tc_list)
				arch_canopy_colors.append(cc_list)

			# 1. Rumput lebat berumpun
			for i: int in range(grass_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.82, 1.48)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.85, 1.35), s))
				grass_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.03, wz)))
				var shade: float = rng.randf_range(0.68, 1.12)
				grass_colors.append(Color(shade * 0.90, shade, shade * 0.84, 1.0))

			# 2. Pakis & semak daun lantai hutan melengkung halus
			for i: int in range(ferns_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.88, 1.65)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.82, 1.25), s))
				fern_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.04, wz)))
				var shade: float = rng.randf_range(0.64, 1.08)
				fern_colors.append(Color(shade * 0.84, shade, shade * 0.84, 1.0))

			# 3. 5 arketipe pohon rimba & pinus dengan variasi bentuk, kemiringan, dan warna daun
			for i: int in range(trees_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				var wz: float = chunk_origin_z + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)

				var roll: float = rng.randf()
				var arch: int = 0
				if roll < 0.30:
					arch = 0 # Tall Highland Pine
				elif roll < 0.58:
					arch = 1 # Broad Tropical Rainforest
				elif roll < 0.76:
					arch = 2 # Gnarled Old Forest Tree
				elif roll < 0.92:
					arch = 3 # Slender Young Pine
				else:
					arch = 4 # Dead Crooked Snag

				var h_scale: float = rng.randf_range(0.86, 1.38)
				var r_scale: float = rng.randf_range(0.84, 1.28)
				if arch == 3:
					h_scale = rng.randf_range(0.78, 1.18)
					r_scale = rng.randf_range(0.78, 1.12)
				elif arch == 4:
					h_scale = rng.randf_range(0.80, 1.25)

				var yaw: float = rng.randf_range(0.0, TAU)
				var lean_lim: float = 0.075 if (arch == 2 or arch == 4) else 0.045
				var lean_x: float = rng.randf_range(-lean_lim, lean_lim)
				var lean_z: float = rng.randf_range(-lean_lim, lean_lim)
				var rot: Basis = Basis.from_euler(Vector3(lean_x, yaw, lean_z))

				var tree_basis: Basis = rot.scaled(Vector3(r_scale, h_scale, r_scale))
				var tree_pos: Vector3 = Vector3(wx, wy - 0.16, wz)

				var xf_arr: Array = arch_xforms[arch]
				var tc_arr: Array = arch_trunk_colors[arch]
				var cc_arr: Array = arch_canopy_colors[arch]
				xf_arr.append(Transform3D(tree_basis, tree_pos))

				# Variasi warna kulit kayu (cokelat lembap, abu tua berlumut, kayu mati pucat)
				var bark_v: float = rng.randf_range(0.74, 1.08)
				if arch == 4:
					tc_arr.append(Color(bark_v * 0.78, bark_v * 0.76, bark_v * 0.74, 1.0))
				else:
					tc_arr.append(Color(bark_v * 0.96, bark_v * 0.92, bark_v * 0.86, 1.0))

				# Variasi warna daun per pohon agar tidak seragam
				var leaf_v: float = rng.randf_range(0.70, 1.12)
				var olive_shift: float = rng.randf_range(-0.08, 0.10)
				cc_arr.append(Color(
					clampf(leaf_v * (0.90 + olive_shift), 0.45, 1.2),
					clampf(leaf_v * 1.02, 0.50, 1.2),
					clampf(leaf_v * (0.84 - olive_shift * 0.5), 0.42, 1.15),
					1.0
				))

				if absf(wx) < 36.0 and absf(wz) < 52.0:
					var cs: CollisionShape3D = CollisionShape3D.new()
					var cyl: CylinderShape3D = CylinderShape3D.new()
					cyl.radius = (0.26 if arch == 3 else 0.36) * r_scale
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
			if not rock_xforms.is_empty():
				_spawn_chunk_multimesh("Rocks_%d_%d" % [cx, cz], _rock_mesh, _rock_mat, rock_xforms, [], false, FERN_VISIBILITY_DIST)

			for a_idx: int in range(ARCHETYPE_COUNT):
				var xf_list: Array = arch_xforms[a_idx]
				if xf_list.is_empty():
					continue
				var tc_list: Array = arch_trunk_colors[a_idx]
				var cc_list: Array = arch_canopy_colors[a_idx]
				_spawn_chunk_multimesh("Trunks_A%d_%d_%d" % [a_idx, cx, cz], _trunk_meshes[a_idx], _trunk_mat, xf_list, tc_list, true, TREE_VISIBILITY_DIST)
				if _canopy_meshes[a_idx] != null:
					var c_mat: ShaderMaterial = _broadleaf_canopy_mat if bool(_canopy_is_broadleaf[a_idx]) else _pine_canopy_mat
					_spawn_chunk_multimesh("Canopy_A%d_%d_%d" % [a_idx, cx, cz], _canopy_meshes[a_idx], c_mat, xf_list, cc_list, not is_mobile, TREE_VISIBILITY_DIST)

	_spawn_foraging_items(rng, is_ch2)


func _spawn_chunk_multimesh(
	node_name: String,
	mesh: Mesh,
	mat: Material,
	xforms: Array,
	colors: Array,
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


func _dist_point_to_segment_2d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)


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
		# Bersihkan area depan lensa kamera Main Menu agar tidak tertutup semak/pakis
		if x > 2.2 and x < 10.6 and z > 10.8 and z < 20.8:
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
		# Koridor pandang kamera Main Menu ke Pos Sektor IV tetap bersih
		if _dist_point_to_segment_2d(Vector2(x, z), Vector2(6.4, 15.8), Vector2(-0.3, 1.2)) < 3.8:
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


# ==============================================================================
# PEMBANGUNAN 5 ARKETIPE POHON ORGANIK (TUBULAR TRUNKS + 3D LIMBS + ALPHA CLUSTERS)
# ==============================================================================

func _build_all_tree_archetypes() -> void:
	# 0: Tall Asymmetric Highland Pine
	var t0: SurfaceTool = SurfaceTool.new()
	var c0: SurfaceTool = SurfaceTool.new()
	t0.begin(Mesh.PRIMITIVE_TRIANGLES)
	c0.begin(Mesh.PRIMITIVE_TRIANGLES)
	_gen_archetype_tall_pine(t0, c0)
	_trunk_meshes.append(t0.commit())
	_canopy_meshes.append(c0.commit())

	# 1: Broad-Canopy Tropical Rainforest / Dipterocarp
	var t1: SurfaceTool = SurfaceTool.new()
	var c1: SurfaceTool = SurfaceTool.new()
	t1.begin(Mesh.PRIMITIVE_TRIANGLES)
	c1.begin(Mesh.PRIMITIVE_TRIANGLES)
	_gen_archetype_tropical_broad(t1, c1)
	_trunk_meshes.append(t1.commit())
	_canopy_meshes.append(c1.commit())

	# 2: Gnarled Twisted Old Forest Tree
	var t2: SurfaceTool = SurfaceTool.new()
	var c2: SurfaceTool = SurfaceTool.new()
	t2.begin(Mesh.PRIMITIVE_TRIANGLES)
	c2.begin(Mesh.PRIMITIVE_TRIANGLES)
	_gen_archetype_gnarled_old(t2, c2)
	_trunk_meshes.append(t2.commit())
	_canopy_meshes.append(c2.commit())

	# 3: Slender Young Pine / Understory Sapling
	var t3: SurfaceTool = SurfaceTool.new()
	var c3: SurfaceTool = SurfaceTool.new()
	t3.begin(Mesh.PRIMITIVE_TRIANGLES)
	c3.begin(Mesh.PRIMITIVE_TRIANGLES)
	_gen_archetype_young_pine(t3, c3)
	_trunk_meshes.append(t3.commit())
	_canopy_meshes.append(c3.commit())

	# 4: Dead / Dry Crooked Snag Tree (tanpa daun)
	var t4: SurfaceTool = SurfaceTool.new()
	t4.begin(Mesh.PRIMITIVE_TRIANGLES)
	_gen_archetype_dead_snag(t4)
	_trunk_meshes.append(t4.commit())
	_canopy_meshes.append(null)


func _gen_archetype_tall_pine(st_t: SurfaceTool, st_c: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1001
	var spine: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.44],
		[Vector3(0.06, 1.4, -0.04), 0.33],
		[Vector3(0.14, 3.8, -0.09), 0.27],
		[Vector3(0.05, 6.6, 0.04), 0.20],
		[Vector3(-0.08, 9.5, 0.11), 0.11],
		[Vector3(-0.14, 12.2, 0.06), 0.03],
	]
	_add_polyline_tube(st_t, spine, 7, Color(0.86, 0.82, 0.78))

	# Dahan pinus asimetris bertingkat dengan celah alami (bukan kerucut simetris)
	var tier_heights: Array = [3.6, 4.9, 6.1, 7.4, 8.7, 9.9, 11.0]
	for t_idx: int in range(tier_heights.size()):
		var ty: float = float(tier_heights[t_idx])
		var progress: float = float(t_idx) / float(tier_heights.size() - 1)
		var base_origin: Vector3 = _sample_spine(spine, ty)
		var branch_count: int = 4 if t_idx < 4 else 3
		for b: int in range(branch_count):
			# Celah alami acak agar siluet tidak kaku
			if t_idx > 0 and t_idx < 5 and rng.randf() < 0.16:
				continue
			var ang: float = float(b) * (TAU / float(branch_count)) + float(t_idx) * 0.92 + rng.randf_range(-0.32, 0.32)
			var b_len: float = lerpf(2.85, 0.95, progress) * rng.randf_range(0.75, 1.25)
			var droop: float = lerpf(-0.68, 0.18, progress) + rng.randf_range(-0.15, 0.12)
			var b_dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
			var mid_p: Vector3 = base_origin + b_dir * (b_len * 0.52) + Vector3(0.0, droop * 0.35 + 0.10, 0.0)
			var tip_p: Vector3 = base_origin + b_dir * b_len + Vector3(0.0, droop, 0.0)

			var b_rad: float = lerpf(0.095, 0.035, progress)
			_add_polyline_tube(st_t, [[base_origin, b_rad], [mid_p, b_rad * 0.62], [tip_p, 0.02]], 4, Color(0.75, 0.70, 0.65))

			# 2 rumpun ranting jarum pinus di tengah & ujung dahan
			var c_size_mid: float = lerpf(1.45, 0.72, progress) * rng.randf_range(0.85, 1.18)
			var c_size_tip: float = lerpf(1.65, 0.85, progress) * rng.randf_range(0.88, 1.22)
			_add_pine_bough_sprig(st_c, mid_p, b_dir, c_size_mid, lerpf(0.68, 0.92, progress), rng)
			_add_pine_bough_sprig(st_c, tip_p, b_dir, c_size_tip, lerpf(0.82, 1.05, progress), rng)

	# Pucuk pinus melancip tidak rata di puncak
	var top_p: Vector3 = _sample_spine(spine, 11.7)
	_add_leaf_cluster_3d(st_c, top_p + Vector3(0.0, 0.35, 0.0), 1.05, 1.35, 1.02, rng)


func _gen_archetype_tropical_broad(st_t: SurfaceTool, st_c: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2002
	# Batang utama kokoh berbanir lalu bercabang di y = 4.6m
	var trunk: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.56],
		[Vector3(-0.05, 1.1, 0.04), 0.39],
		[Vector3(-0.10, 2.9, 0.09), 0.34],
		[Vector3(-0.04, 4.7, 0.03), 0.28],
	]
	_add_polyline_tube(st_t, trunk, 7, Color(0.82, 0.78, 0.74))

	var fork_origin: Vector3 = Vector3(-0.04, 4.55, 0.03)
	var limb_count: int = 5
	for i: int in range(limb_count):
		var ang: float = float(i) * (TAU / float(limb_count)) + rng.randf_range(-0.28, 0.28)
		var reach: float = rng.randf_range(2.6, 3.9)
		var top_y: float = rng.randf_range(7.8, 9.9)
		var dir2: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir2.z, 0.0, dir2.x)
		var bend: float = rng.randf_range(-0.55, 0.55)

		var p1: Vector3 = fork_origin + dir2 * (reach * 0.45) + perp * (bend * 0.5) + Vector3(0.0, (top_y - 4.55) * 0.52, 0.0)
		var p2: Vector3 = fork_origin + dir2 * reach + perp * bend + Vector3(0.0, (top_y - 4.55), 0.0)
		_add_polyline_tube(st_t, [[fork_origin, 0.20], [p1, 0.13], [p2, 0.055]], 5, Color(0.76, 0.72, 0.66))

		# Sub-cabang menyamping untuk melebarkan kanopi payung tropis
		var sub_ang: float = ang + (0.65 if i % 2 == 0 else -0.65)
		var sub_dir: Vector3 = Vector3(cos(sub_ang), 0.0, sin(sub_ang))
		var p_sub: Vector3 = p1 + sub_dir * rng.randf_range(1.4, 2.2) + Vector3(0.0, rng.randf_range(1.1, 1.9), 0.0)
		_add_polyline_tube(st_t, [[p1, 0.10], [p_sub, 0.04]], 4, Color(0.74, 0.70, 0.64))

		# Gugusan daun lebar membentuk tajuk rimbun kubah organik
		_add_leaf_cluster_3d(st_c, p2 + Vector3(0.0, 0.25, 0.0), rng.randf_range(2.15, 2.75), rng.randf_range(1.45, 1.95), 0.98, rng)
		_add_leaf_cluster_3d(st_c, p_sub + Vector3(0.0, 0.15, 0.0), rng.randf_range(1.75, 2.35), rng.randf_range(1.25, 1.65), 0.86, rng)
		_add_leaf_cluster_3d(st_c, p1.lerp(p2, 0.55) + Vector3(0.0, 0.45, 0.0), rng.randf_range(1.65, 2.15), rng.randf_range(1.20, 1.55), 0.74, rng)

	# Puncak tengah kubah daun
	_add_leaf_cluster_3d(st_c, Vector3(0.0, 9.6, 0.0), 2.85, 1.85, 1.05, rng)


func _gen_archetype_gnarled_old(st_t: SurfaceTool, st_c: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3003
	# Batang tua melengkung tajam & berliku
	var spine: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.50],
		[Vector3(0.32, 1.3, 0.15), 0.36],
		[Vector3(0.76, 2.8, -0.10), 0.30],
		[Vector3(0.54, 4.6, -0.35), 0.23],
		[Vector3(0.18, 6.4, -0.18), 0.14],
		[Vector3(-0.15, 7.9, 0.08), 0.06],
	]
	_add_polyline_tube(st_t, spine, 6, Color(0.76, 0.73, 0.68))

	# 4 dahan tua panjang tidak beraturan
	var limb_specs: Array = [
		[2.9, 0.45, 3.2, 1.4],
		[4.1, 2.35, 3.5, 1.9],
		[5.2, 4.10, 2.9, 2.1],
		[6.4, 5.55, 2.3, 1.8],
	]
	for spec_idx: int in range(limb_specs.size()):
		var sy: float = float(limb_specs[spec_idx][0])
		var ang: float = float(limb_specs[spec_idx][1])
		var reach: float = float(limb_specs[spec_idx][2])
		var rise: float = float(limb_specs[spec_idx][3])
		var p0: Vector3 = _sample_spine(spine, sy)
		var dir2: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var p1: Vector3 = p0 + dir2 * (reach * 0.55) + Vector3(0.0, rise * 0.35 - 0.18, 0.0)
		var p2: Vector3 = p0 + dir2 * reach + Vector3(0.0, rise, 0.0)
		_add_polyline_tube(st_t, [[p0, 0.16], [p1, 0.10], [p2, 0.04]], 4, Color(0.72, 0.69, 0.64))

		_add_leaf_cluster_3d(st_c, p2 + Vector3(0.0, 0.2, 0.0), rng.randf_range(1.85, 2.45), rng.randf_range(1.30, 1.75), 0.90, rng)
		_add_leaf_cluster_3d(st_c, p1 + Vector3(0.0, 0.35, 0.0), rng.randf_range(1.40, 1.85), rng.randf_range(1.05, 1.35), 0.72, rng)

	var top_p: Vector3 = _sample_spine(spine, 7.6)
	_add_leaf_cluster_3d(st_c, top_p + Vector3(0.0, 0.3, 0.0), 2.10, 1.45, 0.98, rng)


func _gen_archetype_young_pine(st_t: SurfaceTool, st_c: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4004
	var spine: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.22],
		[Vector3(-0.04, 2.0, 0.05), 0.16],
		[Vector3(0.03, 4.6, 0.02), 0.10],
		[Vector3(0.07, 7.2, -0.04), 0.025],
	]
	_add_polyline_tube(st_t, spine, 5, Color(0.84, 0.78, 0.72))

	var heights: Array = [2.2, 3.2, 4.3, 5.4, 6.3]
	for idx: int in range(heights.size()):
		var ty: float = float(heights[idx])
		var p_ratio: float = float(idx) / float(heights.size() - 1)
		var origin: Vector3 = _sample_spine(spine, ty)
		for b: int in range(3):
			var ang: float = float(b) * (TAU / 3.0) + float(idx) * 1.15 + rng.randf_range(-0.35, 0.35)
			var b_len: float = lerpf(1.55, 0.65, p_ratio) * rng.randf_range(0.75, 1.25)
			var b_dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
			var tip_p: Vector3 = origin + b_dir * b_len + Vector3(0.0, lerpf(-0.18, 0.22, p_ratio), 0.0)
			_add_polyline_tube(st_t, [[origin, 0.048], [tip_p, 0.015]], 4, Color(0.74, 0.68, 0.62))
			_add_pine_bough_sprig(st_c, tip_p, b_dir, lerpf(1.15, 0.68, p_ratio), lerpf(0.78, 1.02, p_ratio), rng)

	_add_leaf_cluster_3d(st_c, _sample_spine(spine, 6.9) + Vector3(0.0, 0.25, 0.0), 0.85, 1.10, 1.02, rng)


func _gen_archetype_dead_snag(st_t: SurfaceTool) -> void:
	# Pohon mati kering dengan cabang-cabang patah menjulur ke kabut
	var spine: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.40],
		[Vector3(-0.12, 1.8, 0.08), 0.31],
		[Vector3(-0.28, 4.1, 0.16), 0.24],
		[Vector3(-0.14, 6.7, 0.04), 0.15],
		[Vector3(0.06, 8.9, -0.10), 0.06],
	]
	_add_polyline_tube(st_t, spine, 6, Color(0.68, 0.66, 0.63))

	var dead_branches: Array = [
		[3.1, 0.35, 2.4, 0.8],
		[4.2, 2.25, 2.8, 1.3],
		[5.3, 4.30, 2.2, 1.5],
		[6.4, 1.15, 1.9, 1.4],
		[7.4, 3.60, 1.6, 1.2],
		[8.2, 5.40, 1.2, 0.9],
	]
	for idx: int in range(dead_branches.size()):
		var sy: float = float(dead_branches[idx][0])
		var ang: float = float(dead_branches[idx][1])
		var reach: float = float(dead_branches[idx][2])
		var rise: float = float(dead_branches[idx][3])
		var p0: Vector3 = _sample_spine(spine, sy)
		var d: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var p1: Vector3 = p0 + d * (reach * 0.55) + Vector3(0.0, rise * 0.45, 0.0)
		var p2: Vector3 = p0 + d * reach + Vector3(0.0, rise, 0.0)
		_add_polyline_tube(st_t, [[p0, 0.11], [p1, 0.065], [p2, 0.022]], 4, Color(0.64, 0.62, 0.59))

		# Ranting patah kecil mencuat
		var sub_d: Vector3 = Vector3(cos(ang + 0.75), 0.0, sin(ang + 0.75))
		var p_sub: Vector3 = p1 + sub_d * (reach * 0.42) + Vector3(0.0, rise * 0.55, 0.0)
		_add_polyline_tube(st_t, [[p1, 0.05], [p_sub, 0.015]], 3, Color(0.60, 0.58, 0.55))


# ==============================================================================
# HELPER GEOMETRI 3D (TUBE POLYLINE, PINE SPRIG, BROADLEAF 3D CLUSTER)
# ==============================================================================

func _sample_spine(spine: Array, target_y: float) -> Vector3:
	for i: int in range(spine.size() - 1):
		var p0: Vector3 = spine[i][0] as Vector3
		var p1: Vector3 = spine[i + 1][0] as Vector3
		if target_y <= p1.y or i == spine.size() - 2:
			var span: float = maxf(0.001, p1.y - p0.y)
			var t: float = clampf((target_y - p0.y) / span, 0.0, 1.0)
			return p0.lerp(p1, t)
	return spine[0][0] as Vector3


func _add_polyline_tube(st: SurfaceTool, pts: Array, segs: int, tint: Color) -> void:
	var v_accum: float = 0.0
	for i: int in range(pts.size() - 1):
		var p0: Vector3 = pts[i][0] as Vector3
		var r0: float = float(pts[i][1])
		var p1: Vector3 = pts[i + 1][0] as Vector3
		var r1: float = float(pts[i + 1][1])
		var axis: Vector3 = p1 - p0
		var seg_len: float = axis.length()
		if seg_len < 0.001:
			continue
		var dir: Vector3 = axis / seg_len
		var ref_up: Vector3 = Vector3.RIGHT if absf(dir.y) > 0.92 else Vector3.UP
		var u_vec: Vector3 = dir.cross(ref_up).normalized()
		var v_vec: Vector3 = dir.cross(u_vec).normalized()

		var v0: float = v_accum
		var v1: float = v_accum + seg_len * 0.65
		v_accum = v1

		for s: int in range(segs):
			var a0: float = float(s) * TAU / float(segs)
			var a1: float = float(s + 1) * TAU / float(segs)
			var u0: float = float(s) / float(segs)
			var u1: float = float(s + 1) / float(segs)

			var n0: Vector3 = (u_vec * cos(a0) + v_vec * sin(a0)).normalized()
			var n1: Vector3 = (u_vec * cos(a1) + v_vec * sin(a1)).normalized()
			var n_mid: Vector3 = (n0 + n1).normalized()

			var q00: Vector3 = p0 + n0 * r0
			var q10: Vector3 = p0 + n1 * r0
			var q01: Vector3 = p1 + n0 * r1
			var q11: Vector3 = p1 + n1 * r1

			_add_tri_col(st, q00, q10, q11, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), n_mid, tint)
			_add_tri_col(st, q00, q11, q01, Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1), n_mid, tint)


func _add_pine_bough_sprig(
	st: SurfaceTool,
	center: Vector3,
	out_dir: Vector3,
	size: float,
	ao_shade: float,
	rng: RandomNumberGenerator
) -> void:
	# 2 kartu bough pinus melengkung miring (horizontal drooping + diagonal silang)
	var fwd: Vector3 = Vector3(out_dir.x, 0.0, out_dir.z).normalized()
	if fwd.length_squared() < 0.01:
		fwd = Vector3.FORWARD
	var right: Vector3 = Vector3(-fwd.z, 0.0, fwd.x)
	var col_in: Color = Color(ao_shade * 0.72, ao_shade * 0.76, ao_shade * 0.70, 1.0)
	var col_out: Color = Color(ao_shade * 1.02, ao_shade * 1.06, ao_shade * 0.96, 1.0)

	# Kartu 1: Ranting pinus mendatar sedikit terkulai
	var half_w: float = size * 0.62
	var p_in: Vector3 = center - fwd * (size * 0.42) + Vector3(0.0, 0.18, 0.0)
	var p_out: Vector3 = center + fwd * (size * 0.78) + Vector3(0.0, -size * 0.24, 0.0)
	var c0: Vector3 = p_in - right * (half_w * 0.65)
	var c1: Vector3 = p_in + right * (half_w * 0.65)
	var c2: Vector3 = p_out + right * half_w
	var c3: Vector3 = p_out - right * half_w
	var n1: Vector3 = Vector3(fwd.x * 0.28, 0.95, fwd.z * 0.28).normalized()
	_add_quad_grad(st, c0, c1, c2, c3, n1, col_in, col_out)

	# Kartu 2: Ranting miring menyilang agar bervolume saat dilihat dari samping/bawah
	var tilt_ang: float = rng.randf_range(0.55, 0.95) * (1.0 if rng.randf() > 0.5 else -1.0)
	var side_up: Vector3 = (right * cos(tilt_ang) + Vector3.UP * sin(tilt_ang)).normalized()
	var s0: Vector3 = p_in - side_up * (half_w * 0.55)
	var s1: Vector3 = p_in + side_up * (half_w * 0.55)
	var s2: Vector3 = p_out + side_up * (half_w * 0.85)
	var s3: Vector3 = p_out - side_up * (half_w * 0.85)
	var n2: Vector3 = (fwd * 0.25 + Vector3.UP * 0.75 + right * 0.35).normalized()
	_add_quad_grad(st, s0, s1, s2, s3, n2, col_in, col_out)


func _add_leaf_cluster_3d(
	st: SurfaceTool,
	center: Vector3,
	width: float,
	height: float,
	ao_shade: float,
	rng: RandomNumberGenerator
) -> void:
	# 3 kartu daun lebar menyilang di sudut organik membentuk rumpun tajuk 3D padat
	var base_yaw: float = rng.randf_range(0.0, TAU)
	var col_bot: Color = Color(ao_shade * 0.66, ao_shade * 0.72, ao_shade * 0.64, 1.0)
	var col_top: Color = Color(ao_shade * 1.04, ao_shade * 1.08, ao_shade * 0.96, 1.0)

	for k: int in range(3):
		var yaw: float = base_yaw + float(k) * (TAU / 3.0) + rng.randf_range(-0.22, 0.22)
		var pitch: float = rng.randf_range(-0.42, 0.42)
		var roll: float = rng.randf_range(-0.35, 0.35)
		var rot: Basis = Basis.from_euler(Vector3(pitch, yaw, roll))
		var rx: Vector3 = rot.x * (width * 0.55)
		var ry: Vector3 = rot.y * (height * 0.55)
		var jitter: Vector3 = Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(-0.14, 0.16), rng.randf_range(-0.18, 0.18))
		var c: Vector3 = center + jitter

		var q0: Vector3 = c - rx - ry
		var q1: Vector3 = c + rx - ry
		var q2: Vector3 = c + rx + ry
		var q3: Vector3 = c - rx + ry
		var n: Vector3 = (rot.z * 0.35 + Vector3.UP * 0.85).normalized()
		_add_quad_grad(st, q0, q1, q2, q3, n, col_bot, col_top)


func _add_quad_grad(
	st: SurfaceTool,
	q0: Vector3,
	q1: Vector3,
	q2: Vector3,
	q3: Vector3,
	n: Vector3,
	col_a: Color,
	col_b: Color
) -> void:
	# Segitiga 1: q0(0,1), q1(1,1), q2(1,0)
	st.set_color(col_a)
	st.set_normal(n)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(q0)
	st.set_color(col_a)
	st.set_normal(n)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(q1)
	st.set_color(col_b)
	st.set_normal(n)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(q2)

	# Segitiga 2: q0(0,1), q2(1,0), q3(0,0)
	st.set_color(col_a)
	st.set_normal(n)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(q0)
	st.set_color(col_b)
	st.set_normal(n)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(q2)
	st.set_color(col_b)
	st.set_normal(n)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(q3)


# ==============================================================================
# RUMPUT, PAKIS HALUS, & BATU BERLUMUT
# ==============================================================================

func _build_grass_clump_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for idx: int in range(9):
		var ang: float = float(idx) * (TAU / 9.0) + float(idx % 2) * 0.22
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var ring_r: float = 0.05 + float(idx % 3) * 0.07
		var offset: Vector3 = dir * ring_r
		var half_w: float = 0.044
		var height: float = 0.40 + float(idx % 4) * 0.14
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
	# 10 pelepah pakis ramping melengkung dalam 3 segmen (lebih organik, tidak kotak-kotak)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(10):
		var is_inner: bool = (i >= 6)
		var count_ring: float = 4.0 if is_inner else 6.0
		var ang: float = float(i) * (TAU / count_ring) + (0.48 if is_inner else 0.0)
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var len_f: float = (0.56 if is_inner else 0.90) + float(i % 2) * 0.14
		var h1: float = 0.34 if is_inner else 0.28
		var h2: float = 0.48 if is_inner else 0.38
		var h_tip: float = 0.36 if is_inner else 0.14
		var w0: float = 0.055
		var w1: float = 0.135
		var w2: float = 0.105

		var b0: Vector3 = -perp * w0
		var b1: Vector3 = perp * w0
		var m0: Vector3 = dir * (len_f * 0.36) + Vector3(0.0, h1, 0.0) - perp * w1
		var m1: Vector3 = dir * (len_f * 0.36) + Vector3(0.0, h1, 0.0) + perp * w1
		var u0: Vector3 = dir * (len_f * 0.72) + Vector3(0.0, h2, 0.0) - perp * w2
		var u1: Vector3 = dir * (len_f * 0.72) + Vector3(0.0, h2, 0.0) + perp * w2
		var tip: Vector3 = dir * len_f + Vector3(0.0, h_tip, 0.0)
		var n: Vector3 = Vector3(dir.x * 0.18, 0.98, dir.z * 0.18).normalized()

		_add_tri(st, b0, b1, m1, Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.36), n)
		_add_tri(st, b0, m1, m0, Vector2(0, 0), Vector2(1, 0.36), Vector2(0, 0.36), n)
		_add_tri(st, m0, m1, u1, Vector2(0, 0.36), Vector2(1, 0.36), Vector2(1, 0.72), n)
		_add_tri(st, m0, u1, u0, Vector2(0, 0.36), Vector2(1, 0.72), Vector2(0, 0.72), n)
		_add_tri(st, u0, u1, tip, Vector2(0, 0.72), Vector2(1, 0.72), Vector2(0.5, 1.0), n)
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
	_add_tri_col(st, a, b, c, ua, ub, uc, n, Color.WHITE)


func _add_tri_col(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	ua: Vector2,
	ub: Vector2,
	uc: Vector2,
	n: Vector3,
	col: Color
) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_color(col)
	st.set_normal(n)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_color(col)
	st.set_normal(n)
	st.set_uv(uc)
	st.add_vertex(c)
