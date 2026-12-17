class_name ForestSpawner
extends Node3D

# Sistem vegetasi hutan lebat & organik menggunakan plugin FrogCosmonaut/cosmo_tree_gen
# (multi-level branching, roots, broken branches, canopy normals + inner AO, limited-mipmap leaves shader)
# yang di-instance massal via MultiMeshInstance3D per chunk agar tetap kencang di Android GLES3!

const CosmoTreeBuilder = preload("res://addons/cosmo_tree_gen/core/tree_builder.gd")

const CHUNK_SIZE: float = 24.0
const GRASS_VISIBILITY_DIST: float = 46.0
const FERN_VISIBILITY_DIST: float = 58.0
const TREE_VISIBILITY_DIST: float = 128.0
const ARCHETYPE_COUNT: int = 6

var _grass_mesh: ArrayMesh
var _fern_mesh: ArrayMesh
var _rock_mesh: ArrayMesh
var _fallen_log_mesh: ArrayMesh

# Dynamic Player-Centered Dense Grass Ring (1 Draw Call, world-locked deterministic grid)
var _dyn_grass_mmi: MultiMeshInstance3D = null
var _dyn_grass_mm: MultiMesh = null
var _dyn_grass_last_center: Vector2 = Vector2(99999.0, 99999.0)
var _dyn_grass_radius: float = 25.0
var _dyn_grass_cell: float = 1.05
var _current_is_ch2: bool = false
var _tree_cells: Dictionary = {}

# 6 arketipe pohon hasil CosmoTreeBuilder.build():
# 0: Pinus Tinggi Pegunungan (pine_bough_alpha.png)
# 1: Pohon Rimba Tropis Berkanopi Lebar (branchlet_01.png)
# 2: Pohon Tua Gnarled Multi-Batang (branchlet_01.png, olive tint)
# 3: Pohon Rimba Raksasa / Emergent (branchlet_01.png, deep emerald tint)
# 4: Pinus Muda Ramping (pine_bough_alpha.png)
# 5: Pohon Mati / Snag Kering Berdahan Patah (tanpa daun)
var _trunk_meshes: Array = []
var _canopy_meshes: Array = []
var _canopy_mats: Array = []

var _grass_mat: ShaderMaterial
var _fern_mat: ShaderMaterial
var _trunk_mat: StandardMaterial3D
var _pine_canopy_mat: ShaderMaterial
var _tropical_canopy_mat: ShaderMaterial
var _olive_canopy_mat: ShaderMaterial
var _rock_mat: StandardMaterial3D


func _ensure_resources() -> void:
	if _grass_mesh != null:
		return

	_grass_mesh = _build_grass_clump_mesh()
	_fern_mesh = _build_fern_cluster_mesh()
	_rock_mesh = _build_mossy_rock_mesh()
	_fallen_log_mesh = _build_fallen_log_mesh()

	var cloud_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/textures/sky_clouds.png"):
		cloud_tex = ResourceLoader.load("res://assets/textures/sky_clouds.png") as Texture2D

	var is_mobile: bool = GameManager.quality_low
	_dyn_grass_radius = 23.0 if is_mobile else 28.5
	_dyn_grass_cell = 1.12 if is_mobile else 0.94

	var grass_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_opaque.gdshader") as Shader
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = grass_shader
	_grass_mat.set_shader_parameter("root_color", Color(0.06, 0.11, 0.05, 1.0))
	_grass_mat.set_shader_parameter("tip_color", Color(0.27, 0.42, 0.18, 1.0))
	_grass_mat.set_shader_parameter("dry_tip_color", Color(0.41, 0.43, 0.21, 1.0))
	_grass_mat.set_shader_parameter("wind_strength", 0.14)
	_grass_mat.set_shader_parameter("wind_speed", 2.15)
	_grass_mat.set_shader_parameter("fade_start", _dyn_grass_radius - 6.5)
	_grass_mat.set_shader_parameter("fade_end", _dyn_grass_radius - 0.5)
	_grass_mat.set_shader_parameter("cloud_shadow_strength", 0.42)
	if cloud_tex != null:
		_grass_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_fern_mat = ShaderMaterial.new()
	_fern_mat.shader = grass_shader
	_fern_mat.set_shader_parameter("root_color", Color(0.05, 0.11, 0.05, 1.0))
	_fern_mat.set_shader_parameter("tip_color", Color(0.20, 0.36, 0.16, 1.0))
	_fern_mat.set_shader_parameter("dry_tip_color", Color(0.28, 0.38, 0.17, 1.0))
	_fern_mat.set_shader_parameter("wind_strength", 0.075)
	_fern_mat.set_shader_parameter("wind_speed", 1.35)
	_fern_mat.set_shader_parameter("fade_start", 48.0)
	_fern_mat.set_shader_parameter("fade_end", 62.0)
	_fern_mat.set_shader_parameter("cloud_shadow_strength", 0.42)
	if cloud_tex != null:
		_fern_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_trunk_mat = StandardMaterial3D.new()
	_trunk_mat.albedo_color = Color(0.86, 0.84, 0.80)
	_trunk_mat.roughness = 0.94
	_trunk_mat.vertex_color_use_as_albedo = true
	if ResourceLoader.exists("res://assets/textures/mossy_bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D
		if ResourceLoader.exists("res://assets/textures/mossy_bark_normal.png"):
			_trunk_mat.normal_enabled = true
			_trunk_mat.normal_scale = 1.05
			_trunk_mat.normal_texture = ResourceLoader.load("res://assets/textures/mossy_bark_normal.png") as Texture2D
	elif ResourceLoader.exists("res://addons/cosmo_tree_gen/textures/bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://addons/cosmo_tree_gen/textures/bark.png") as Texture2D

	var cosmo_leaves_shader: Shader = ResourceLoader.load("res://addons/cosmo_tree_gen/shaders/leaves.gdshader") as Shader

	# Harmonized normalized highland forest canopy palette + drifting cloud shadows + organic wind
	_pine_canopy_mat = ShaderMaterial.new()
	_pine_canopy_mat.shader = cosmo_leaves_shader
	_pine_canopy_mat.set_shader_parameter("albedo", Color(0.42, 0.58, 0.36, 1.0))
	_pine_canopy_mat.set_shader_parameter("backlight", Color(0.30, 0.44, 0.21, 1.0))
	_pine_canopy_mat.set_shader_parameter("ao_light_affect", 0.58)
	_pine_canopy_mat.set_shader_parameter("wind_strength", 0.14)
	_pine_canopy_mat.set_shader_parameter("wind_speed", 1.35)
	_pine_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.38)
	if cloud_tex != null:
		_pine_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://assets/textures/pine_bough_alpha.png"):
		_pine_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/pine_bough_alpha.png"))

	_tropical_canopy_mat = ShaderMaterial.new()
	_tropical_canopy_mat.shader = cosmo_leaves_shader
	_tropical_canopy_mat.set_shader_parameter("albedo", Color(0.35, 0.53, 0.27, 1.0))
	_tropical_canopy_mat.set_shader_parameter("backlight", Color(0.36, 0.52, 0.23, 1.0))
	_tropical_canopy_mat.set_shader_parameter("ao_light_affect", 0.60)
	_tropical_canopy_mat.set_shader_parameter("wind_strength", 0.18)
	_tropical_canopy_mat.set_shader_parameter("wind_speed", 1.50)
	_tropical_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.38)
	if cloud_tex != null:
		_tropical_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://addons/cosmo_tree_gen/textures/branchlet_01.png"):
		_tropical_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://addons/cosmo_tree_gen/textures/branchlet_01.png"))

	_olive_canopy_mat = ShaderMaterial.new()
	_olive_canopy_mat.shader = cosmo_leaves_shader
	_olive_canopy_mat.set_shader_parameter("albedo", Color(0.41, 0.49, 0.25, 1.0))
	_olive_canopy_mat.set_shader_parameter("backlight", Color(0.38, 0.47, 0.22, 1.0))
	_olive_canopy_mat.set_shader_parameter("ao_light_affect", 0.62)
	_olive_canopy_mat.set_shader_parameter("wind_strength", 0.16)
	_olive_canopy_mat.set_shader_parameter("wind_speed", 1.40)
	_olive_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.38)
	if cloud_tex != null:
		_olive_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://addons/cosmo_tree_gen/textures/branchlet_01.png"):
		_olive_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://addons/cosmo_tree_gen/textures/branchlet_01.png"))

	_rock_mat = StandardMaterial3D.new()
	_rock_mat.albedo_color = Color(0.86, 0.89, 0.84)
	_rock_mat.roughness = 0.94
	_rock_mat.uv1_triplanar = true
	_rock_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	if ResourceLoader.exists("res://assets/textures/mossy_boulder.png"):
		_rock_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_boulder.png") as Texture2D
		if ResourceLoader.exists("res://assets/textures/mossy_boulder_normal.png"):
			_rock_mat.normal_enabled = true
			_rock_mat.normal_scale = 1.15
			_rock_mat.normal_texture = ResourceLoader.load("res://assets/textures/mossy_boulder_normal.png") as Texture2D
	elif ResourceLoader.exists("res://assets/textures/cave_limestone.png"):
		_rock_mat.albedo_texture = ResourceLoader.load("res://assets/textures/cave_limestone.png") as Texture2D

	_trunk_meshes.clear()
	_canopy_meshes.clear()
	_canopy_mats.clear()
	_build_cosmo_tree_archetypes()


func populate_forest(is_ch2: bool) -> void:
	_ensure_resources()
	for child: Node in get_children():
		child.queue_free()
	_dyn_grass_mmi = null
	_dyn_grass_mm = null
	_dyn_grass_last_center = Vector2(99999.0, 99999.0)
	_current_is_ch2 = is_ch2
	_tree_cells.clear()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202602 if is_ch2 else 202601

	var half_extent: float = 52.0 if is_ch2 else 58.0
	var is_mobile: bool = GameManager.quality_low

	var ferns_per_chunk: int = 70 if is_mobile else 104
	var trees_per_chunk: int = 23 if is_mobile else 31
	var rocks_per_chunk: int = 8 if is_mobile else 11
	var logs_per_chunk: int = 3 if is_mobile else 5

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

			var fern_xforms: Array[Transform3D] = []
			var fern_colors: Array[Color] = []
			var rock_xforms: Array[Transform3D] = []
			var log_xforms: Array[Transform3D] = []
			var log_colors: Array[Color] = []

			var arch_xforms: Array = []
			var arch_trunk_colors: Array = []
			for a_idx: int in range(ARCHETYPE_COUNT):
				var xf_list: Array[Transform3D] = []
				var tc_list: Array[Color] = []
				arch_xforms.append(xf_list)
				arch_trunk_colors.append(tc_list)

			# 1. Pakis & semak lantai hutan (tumbuh subur juga di bawah kanopi teduh!)
			for i: int in range(ferns_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.88, 1.65)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.82, 1.25), s))
				fern_xforms.append(Transform3D(basis, Vector3(wx, wy - 0.04, wz)))
				var shade: float = rng.randf_range(0.66, 1.06)
				fern_colors.append(Color(shade * 0.88, shade, shade * 0.85, 1.0))

			# 2. 6 arketipe pohon CosmoTreeGen dengan distribusi organik + catat posisi untuk understory shading
			for i: int in range(trees_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				var wz: float = chunk_origin_z + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)

				var tkey: Vector2i = Vector2i(int(floorf(wx / 4.0)), int(floorf(wz / 4.0)))
				if not _tree_cells.has(tkey):
					_tree_cells[tkey] = []
				(_tree_cells[tkey] as Array).append(Vector2(wx, wz))

				var roll: float = rng.randf()
				var arch: int = 0
				if roll < 0.24:
					arch = 0
				elif roll < 0.48:
					arch = 1
				elif roll < 0.66:
					arch = 2
				elif roll < 0.80:
					arch = 3
				elif roll < 0.92:
					arch = 4
				else:
					arch = 5

				var h_scale: float = rng.randf_range(0.86, 1.34)
				var r_scale: float = rng.randf_range(0.86, 1.24)
				var yaw: float = rng.randf_range(0.0, TAU)
				var lean_x: float = rng.randf_range(-0.045, 0.045)
				var lean_z: float = rng.randf_range(-0.045, 0.045)
				var rot: Basis = Basis.from_euler(Vector3(lean_x, yaw, lean_z))

				var tree_basis: Basis = rot.scaled(Vector3(r_scale, h_scale, r_scale))
				var tree_pos: Vector3 = Vector3(wx, wy - 0.08, wz)

				var xf_arr: Array = arch_xforms[arch]
				var tc_arr: Array = arch_trunk_colors[arch]
				xf_arr.append(Transform3D(tree_basis, tree_pos))

				var bark_v: float = rng.randf_range(0.76, 1.06)
				if arch == 5:
					tc_arr.append(Color(bark_v * 0.78, bark_v * 0.76, bark_v * 0.74, 1.0))
				else:
					tc_arr.append(Color(bark_v * 0.96, bark_v * 0.94, bark_v * 0.88, 1.0))

				if absf(wx) < 36.0 and absf(wz) < 52.0:
					var cs: CollisionShape3D = CollisionShape3D.new()
					var cyl: CylinderShape3D = CylinderShape3D.new()
					cyl.radius = (0.26 if arch == 4 else 0.38) * r_scale
					cyl.height = 4.2
					cs.shape = cyl
					cs.position = Vector3(wx, wy + 2.0, wz)
					collider_root.add_child(cs)

			# 3. Batu hutan berlumut (tekstur Nano Banana + normal map)
			for i: int in range(rocks_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(1.0, CHUNK_SIZE - 1.0)
				var wz: float = chunk_origin_z + rng.randf_range(1.0, CHUNK_SIZE - 1.0)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var rs: Vector3 = Vector3(rng.randf_range(0.55, 1.55), rng.randf_range(0.35, 0.90), rng.randf_range(0.55, 1.45))
				var rb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(rs)
				rock_xforms.append(Transform3D(rb, Vector3(wx, wy - 0.10, wz)))

			# 4. Batang pohon tumbang berlumut di lantai hutan (detail organik)
			for i: int in range(logs_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(2.0, CHUNK_SIZE - 2.0)
				var wz: float = chunk_origin_z + rng.randf_range(2.0, CHUNK_SIZE - 2.0)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var yaw: float = rng.randf_range(0.0, TAU)
				var l_len: float = rng.randf_range(0.75, 1.45)
				var l_rad: float = rng.randf_range(0.75, 1.25)
				var lb: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.08, 0.08), yaw, PI * 0.5 + rng.randf_range(-0.08, 0.08))).scaled(Vector3(l_rad, l_len, l_rad))
				log_xforms.append(Transform3D(lb, Vector3(wx, wy + 0.14 * l_rad, wz)))
				var lv: float = rng.randf_range(0.72, 0.96)
				log_colors.append(Color(lv * 0.92, lv, lv * 0.86, 1.0))

			if not fern_xforms.is_empty():
				_spawn_chunk_multimesh("Ferns_%d_%d" % [cx, cz], _fern_mesh, _fern_mat, fern_xforms, fern_colors, false, FERN_VISIBILITY_DIST)
			if not rock_xforms.is_empty():
				_spawn_chunk_multimesh("Rocks_%d_%d" % [cx, cz], _rock_mesh, _rock_mat, rock_xforms, [], false, FERN_VISIBILITY_DIST)
			if not log_xforms.is_empty():
				_spawn_chunk_multimesh("FallenLogs_%d_%d" % [cx, cz], _fallen_log_mesh, _trunk_mat, log_xforms, log_colors, false, FERN_VISIBILITY_DIST)

			for a_idx: int in range(ARCHETYPE_COUNT):
				var xf_list: Array = arch_xforms[a_idx]
				if xf_list.is_empty():
					continue
				var tc_list: Array = arch_trunk_colors[a_idx]
				if _trunk_meshes[a_idx] != null:
					_spawn_chunk_multimesh("Trunks_C%d_%d_%d" % [a_idx, cx, cz], _trunk_meshes[a_idx], _trunk_mat, xf_list, tc_list, true, TREE_VISIBILITY_DIST)
				if _canopy_meshes[a_idx] != null:
					# Jangan kirim instance color ke canopy agar COLOR.r (inner AO bawaan CosmoTreeGen) tetap utuh!
					_spawn_chunk_multimesh("Canopy_C%d_%d_%d" % [a_idx, cx, cz], _canopy_meshes[a_idx], _canopy_mats[a_idx], xf_list, [], not is_mobile, TREE_VISIBILITY_DIST)

	_setup_dynamic_grass_ring()
	_spawn_foraging_items(rng, is_ch2)


func _setup_dynamic_grass_ring() -> void:
	var max_cells_side: int = int(ceilf((_dyn_grass_radius * 2.0) / _dyn_grass_cell)) + 2
	var capacity: int = max_cells_side * max_cells_side
	_dyn_grass_mm = MultiMesh.new()
	_dyn_grass_mm.transform_format = MultiMesh.TRANSFORM_3D
	_dyn_grass_mm.use_colors = true
	_dyn_grass_mm.mesh = _grass_mesh
	_dyn_grass_mm.instance_count = capacity
	_dyn_grass_mm.visible_instance_count = 0

	_dyn_grass_mmi = MultiMeshInstance3D.new()
	_dyn_grass_mmi.name = "DynamicPlayerGrassRing"
	_dyn_grass_mmi.multimesh = _dyn_grass_mm
	_dyn_grass_mmi.material_override = _grass_mat
	_dyn_grass_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Keep bounding box generous so frustum culling never clips the moving player-centered ring
	_dyn_grass_mmi.extra_cull_margin = 160.0
	add_child(_dyn_grass_mmi)


func _hash2(gx: int, gz: int, salt: int) -> float:
	var n: int = (gx * 374761393 + gz * 668265263 + salt * 1442695041) & 0x7FFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
	return float(n & 0xFFFF) / 65535.0


func _tree_shade_factor(wx: float, wz: float) -> float:
	var cx: int = int(floorf(wx / 4.0))
	var cz: int = int(floorf(wz / 4.0))
	var min_d2: float = 999.0
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var key: Vector2i = Vector2i(cx + dx, cz + dz)
			if not _tree_cells.has(key):
				continue
			var arr: Array = _tree_cells[key]
			for tpos: Vector2 in arr:
				var d2: float = (tpos.x - wx) * (tpos.x - wx) + (tpos.y - wz) * (tpos.y - wz)
				if d2 < min_d2:
					min_d2 = d2
	# 1.0 = langsung di bawah batang pohon, 0.0 = area terbuka
	if min_d2 >= 11.5:
		return 0.0
	return clampf(1.0 - sqrt(min_d2) / 3.4, 0.0, 1.0)


func update_player_focus(focus_world_pos: Vector3) -> void:
	if _grass_mat != null:
		_grass_mat.set_shader_parameter("player_pos", focus_world_pos)
	if _dyn_grass_mm == null:
		return

	var cur_xz: Vector2 = Vector2(focus_world_pos.x, focus_world_pos.z)
	if cur_xz.distance_to(_dyn_grass_last_center) < 1.35:
		return
	_dyn_grass_last_center = cur_xz

	var cell: float = _dyn_grass_cell
	var r: float = _dyn_grass_radius
	var r2: float = r * r
	var half_extent: float = 52.0 if _current_is_ch2 else 58.0

	var min_gx: int = int(floorf((cur_xz.x - r) / cell))
	var max_gx: int = int(ceilf((cur_xz.x + r) / cell))
	var min_gz: int = int(floorf((cur_xz.y - r) / cell))
	var max_gz: int = int(ceilf((cur_xz.y + r) / cell))

	var cap: int = _dyn_grass_mm.instance_count
	var count: int = 0

	for gz: int in range(min_gz, max_gz + 1):
		for gx: int in range(min_gx, max_gx + 1):
			if count >= cap:
				break
			var jx: float = _hash2(gx, gz, 11)
			var jz: float = _hash2(gx, gz, 29)
			var wx: float = (float(gx) + jx * 0.92) * cell
			var wz: float = (float(gz) + jz * 0.92) * cell

			if absf(wx) > half_extent or absf(wz) > half_extent:
				continue
			var dx: float = wx - cur_xz.x
			var dz: float = wz - cur_xz.y
			if dx * dx + dz * dz > r2:
				continue
			if _is_excluded_for_grass(wx, wz, _current_is_ch2):
				continue

			# Understory thinning: area tepat di bawah tajuk pohon lebih tipis & pendek agar serasah daun terlihat natural
			var shade_under: float = _tree_shade_factor(wx, wz)
			var h_keep: float = _hash2(gx, gz, 47)
			if shade_under > 0.25 and h_keep < shade_under * 0.68:
				continue

			var wy: float = TerrainBuilder.height_at(wx, wz, _current_is_ch2)
			var h_scale: float = (0.78 + _hash2(gx, gz, 67) * 0.78) * (1.0 - shade_under * 0.36)
			var w_scale: float = 0.85 + _hash2(gx, gz, 83) * 0.62
			var yaw: float = _hash2(gx, gz, 101) * TAU
			var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(w_scale, h_scale, w_scale))

			_dyn_grass_mm.set_instance_transform(count, Transform3D(basis, Vector3(wx, wy - 0.03, wz)))
			var tone: float = (0.72 + _hash2(gx, gz, 131) * 0.38) * (1.0 - shade_under * 0.24)
			_dyn_grass_mm.set_instance_color(count, Color(tone * 0.92, tone, tone * 0.86, 1.0))
			count += 1

	_dyn_grass_mm.visible_instance_count = count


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
# GENERATOR 6 ARKETIPE POHON BERBASIS PLUGIN COSMO_TREE_GEN
# ==============================================================================

func _make_conical_curve() -> Curve:
	var c: Curve = Curve.new()
	c.add_point(Vector2(0.0, 1.0))
	c.add_point(Vector2(0.55, 0.72))
	c.add_point(Vector2(1.0, 0.22))
	return c


func _make_roots_level() -> CosmoBranchLevel:
	var roots: CosmoBranchLevel = CosmoBranchLevel.new()
	roots.count = 4
	roots.start = 0.02
	roots.end = 0.10
	roots.angle = 72.0
	roots.length = 0.16
	roots.radius = 0.45
	roots.segments = 2
	roots.gnarl = 0.35
	roots.up_force = -1.6
	return roots


func _build_cosmo_mesh_pair(
	seed_val: int,
	trunk_p: CosmoTrunkParams,
	levels: Array[CosmoBranchLevel],
	foliage_p: CosmoFoliageParams,
	canopy_mat: ShaderMaterial
) -> void:
	var gen: CosmoTreeGen = CosmoTreeGen.new()
	gen.noise_seed = seed_val
	gen.combine_trunk_and_foliage = false
	gen.generate_lod = false
	gen.collision_type = CosmoTreeGen.CollisionType.NONE
	gen.foliage_collision_type = CosmoTreeGen.FoliageCollisionType.NONE
	gen.trunk_params = trunk_p
	gen.branch_levels = levels
	gen.foliage_params = foliage_p
	gen.trunk_material = _trunk_mat
	gen.foliage_material = canopy_mat
	gen.create_trunk = true
	gen.create_foliage = (foliage_p != null and foliage_p.type != CosmoFoliageParams.Type.NONE)

	var res = CosmoTreeBuilder.build(gen)
	var trunk_m: ArrayMesh = null
	var foliage_m: ArrayMesh = null
	if not res.lods.is_empty():
		var lod0 = res.lods[0]
		trunk_m = lod0.meshes.get(CosmoTreeBuilder.Part.TRUNK, null)
		foliage_m = lod0.meshes.get(CosmoTreeBuilder.Part.FOLIAGE, null)
	gen.free()

	_trunk_meshes.append(trunk_m)
	_canopy_meshes.append(foliage_m)
	_canopy_mats.append(canopy_mat)


func _build_cosmo_tree_archetypes() -> void:
	var mobile: bool = GameManager.quality_low

	# --- 0: Tall Highland Pine ---
	var t0: CosmoTrunkParams = CosmoTrunkParams.new()
	t0.quality = 1
	t0.height = 11.4
	t0.radius_bottom = 0.42
	t0.radius_top = 0.04
	t0.lean = 0.48
	t0.wobble = 0.14
	t0.flare = 0.65
	t0.sink_depth = 0.35
	t0.roots = _make_roots_level()

	var b0_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b0_l1.count = 12 if mobile else 15
	b0_l1.start = 0.28
	b0_l1.end = 0.94
	b0_l1.angle = 68.0
	b0_l1.length = 0.34
	b0_l1.length_curve = _make_conical_curve()
	b0_l1.radius = 0.36
	b0_l1.segments = 2
	b0_l1.gnarl = 0.22
	b0_l1.up_force = -0.38
	b0_l1.broken_chance = 0.14

	var f0: CosmoFoliageParams = CosmoFoliageParams.new()
	f0.type = CosmoFoliageParams.Type.LEAVES
	f0.leaf_count = 6 if mobile else 8
	f0.leaf_tip = true
	f0.leaf_size = 1.48
	f0.leaf_start = 0.15
	f0.leaf_angle = 46.0
	f0.leaf_gravity = 0.18
	f0.leaf_double = true
	f0.leaf_canopy_normals = 0.78
	f0.leaf_inner_ao = 0.36
	_build_cosmo_mesh_pair(1017, t0, [b0_l1], f0, _pine_canopy_mat)

	# --- 1: Broad-Canopy Tropical Rainforest / Ash ---
	var t1: CosmoTrunkParams = CosmoTrunkParams.new()
	t1.quality = 1
	t1.height = 9.0
	t1.radius_bottom = 0.50
	t1.radius_top = 0.14
	t1.lean = 0.68
	t1.wobble = 0.24
	t1.flare = 1.15
	t1.flare_lobes = 0.75
	t1.sink_depth = 0.35
	t1.roots = _make_roots_level()

	var b1_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b1_l1.count = 5 if mobile else 6
	b1_l1.start = 0.42
	b1_l1.end = 0.96
	b1_l1.angle = 46.0
	b1_l1.length = 0.56
	b1_l1.radius = 0.54
	b1_l1.segments = 3
	b1_l1.gnarl = 0.42
	b1_l1.up_force = 0.62

	var b1_l2: CosmoBranchLevel = CosmoBranchLevel.new()
	b1_l2.count = 3 if mobile else 4
	b1_l2.start = 0.35
	b1_l2.end = 0.95
	b1_l2.angle = 44.0
	b1_l2.length = 0.48
	b1_l2.radius = 0.48
	b1_l2.segments = 2
	b1_l2.gnarl = 0.35
	b1_l2.up_force = 0.25

	var f1: CosmoFoliageParams = CosmoFoliageParams.new()
	f1.type = CosmoFoliageParams.Type.LEAVES
	f1.leaf_count = 5 if mobile else 7
	f1.leaf_tip = true
	f1.leaf_size = 1.38
	f1.leaf_start = 0.22
	f1.leaf_angle = 42.0
	f1.leaf_double = true
	f1.leaf_canopy_normals = 0.85
	f1.leaf_inner_ao = 0.32
	_build_cosmo_mesh_pair(2029, t1, [b1_l1, b1_l2], f1, _tropical_canopy_mat)

	# --- 2: Gnarled Ancient Multi-Trunk Mountain Tree ---
	var t2: CosmoTrunkParams = CosmoTrunkParams.new()
	t2.quality = 1
	t2.amount = 2
	t2.spread = 0.72
	t2.height = 8.2
	t2.radius_bottom = 0.38
	t2.radius_top = 0.11
	t2.lean = 1.10
	t2.wobble = 0.40
	t2.flare = 0.90
	t2.sink_depth = 0.35

	var b2_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b2_l1.count = 4 if mobile else 5
	b2_l1.start = 0.36
	b2_l1.end = 0.92
	b2_l1.angle = 54.0
	b2_l1.length = 0.54
	b2_l1.radius = 0.52
	b2_l1.segments = 3
	b2_l1.gnarl = 0.70
	b2_l1.up_force = 0.32
	b2_l1.broken_chance = 0.18

	var b2_l2: CosmoBranchLevel = CosmoBranchLevel.new()
	b2_l2.count = 3
	b2_l2.start = 0.40
	b2_l2.end = 0.95
	b2_l2.angle = 48.0
	b2_l2.length = 0.44
	b2_l2.radius = 0.45
	b2_l2.segments = 2
	b2_l2.gnarl = 0.55

	var f2: CosmoFoliageParams = CosmoFoliageParams.new()
	f2.type = CosmoFoliageParams.Type.LEAVES
	f2.leaf_count = 4 if mobile else 6
	f2.leaf_tip = true
	f2.leaf_size = 1.28
	f2.leaf_start = 0.25
	f2.leaf_double = true
	f2.leaf_canopy_normals = 0.82
	f2.leaf_inner_ao = 0.30
	_build_cosmo_mesh_pair(3041, t2, [b2_l1, b2_l2], f2, _olive_canopy_mat)

	# --- 3: Tall Rainforest Emergent ---
	var t3: CosmoTrunkParams = CosmoTrunkParams.new()
	t3.quality = 1
	t3.height = 12.8
	t3.radius_bottom = 0.48
	t3.radius_top = 0.12
	t3.lean = 0.52
	t3.wobble = 0.16
	t3.flare = 0.95
	t3.sink_depth = 0.35
	t3.roots = _make_roots_level()

	var b3_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b3_l1.count = 5 if mobile else 7
	b3_l1.start = 0.56
	b3_l1.end = 0.96
	b3_l1.angle = 48.0
	b3_l1.length = 0.44
	b3_l1.radius = 0.50
	b3_l1.segments = 3
	b3_l1.gnarl = 0.38
	b3_l1.up_force = 0.55

	var b3_l2: CosmoBranchLevel = CosmoBranchLevel.new()
	b3_l2.count = 3 if mobile else 4
	b3_l2.start = 0.38
	b3_l2.end = 0.94
	b3_l2.angle = 45.0
	b3_l2.length = 0.46
	b3_l2.radius = 0.45
	b3_l2.segments = 2
	b3_l2.gnarl = 0.30

	var f3: CosmoFoliageParams = CosmoFoliageParams.new()
	f3.type = CosmoFoliageParams.Type.LEAVES
	f3.leaf_count = 5 if mobile else 6
	f3.leaf_tip = true
	f3.leaf_size = 1.42
	f3.leaf_start = 0.20
	f3.leaf_double = true
	f3.leaf_canopy_normals = 0.85
	f3.leaf_inner_ao = 0.34
	_build_cosmo_mesh_pair(4057, t3, [b3_l1, b3_l2], f3, _tropical_canopy_mat)

	# --- 4: Slender Young Pine / Sapling ---
	var t4: CosmoTrunkParams = CosmoTrunkParams.new()
	t4.quality = 1
	t4.height = 6.8
	t4.radius_bottom = 0.22
	t4.radius_top = 0.03
	t4.lean = 0.30
	t4.wobble = 0.12
	t4.sink_depth = 0.25

	var b4_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b4_l1.count = 9 if mobile else 11
	b4_l1.start = 0.26
	b4_l1.end = 0.95
	b4_l1.angle = 62.0
	b4_l1.length = 0.36
	b4_l1.length_curve = _make_conical_curve()
	b4_l1.radius = 0.35
	b4_l1.segments = 2
	b4_l1.gnarl = 0.18
	b4_l1.up_force = -0.15

	var f4: CosmoFoliageParams = CosmoFoliageParams.new()
	f4.type = CosmoFoliageParams.Type.LEAVES
	f4.leaf_count = 4 if mobile else 5
	f4.leaf_tip = true
	f4.leaf_size = 1.08
	f4.leaf_start = 0.18
	f4.leaf_double = true
	f4.leaf_canopy_normals = 0.78
	f4.leaf_inner_ao = 0.38
	_build_cosmo_mesh_pair(5077, t4, [b4_l1], f4, _pine_canopy_mat)

	# --- 5: Dead / Dry Crooked Snag Tree (tanpa daun) ---
	var t5: CosmoTrunkParams = CosmoTrunkParams.new()
	t5.quality = 1
	t5.height = 8.6
	t5.radius_bottom = 0.38
	t5.radius_top = 0.06
	t5.lean = 1.05
	t5.wobble = 0.38
	t5.flare = 0.70
	t5.sink_depth = 0.35

	var b5_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b5_l1.count = 7
	b5_l1.start = 0.32
	b5_l1.end = 0.94
	b5_l1.angle = 56.0
	b5_l1.length = 0.48
	b5_l1.radius = 0.45
	b5_l1.segments = 3
	b5_l1.gnarl = 0.82
	b5_l1.up_force = 0.20
	b5_l1.broken_chance = 0.55

	var b5_l2: CosmoBranchLevel = CosmoBranchLevel.new()
	b5_l2.count = 3
	b5_l2.start = 0.40
	b5_l2.end = 0.92
	b5_l2.angle = 52.0
	b5_l2.length = 0.40
	b5_l2.radius = 0.40
	b5_l2.segments = 2
	b5_l2.gnarl = 0.65
	b5_l2.broken_chance = 0.65

	var f5: CosmoFoliageParams = CosmoFoliageParams.new()
	f5.type = CosmoFoliageParams.Type.NONE
	_build_cosmo_mesh_pair(6089, t5, [b5_l1, b5_l2], f5, _pine_canopy_mat)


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
	sphere.radius = 0.58
	sphere.height = 0.80
	sphere.radial_segments = 10
	sphere.rings = 6
	var st: SurfaceTool = SurfaceTool.new()
	st.create_from(sphere, 0)
	st.generate_tangents()
	return st.commit()


func _build_fallen_log_mesh() -> ArrayMesh:
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.26
	cyl.height = 3.4
	cyl.radial_segments = 8
	cyl.rings = 2
	var st: SurfaceTool = SurfaceTool.new()
	st.create_from(cyl, 0)
	st.generate_tangents()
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
