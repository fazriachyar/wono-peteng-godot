class_name ForestSpawner
extends Node3D

# Sistem vegetasi hutan lebat & organik menggunakan plugin FrogCosmonaut/cosmo_tree_gen
# (multi-level branching, roots, broken branches, canopy normals + inner AO, limited-mipmap leaves shader)
# yang di-instance massal via MultiMeshInstance3D per chunk agar tetap kencang di Android GLES3!


const CHUNK_SIZE: float = 56.0
const GRASS_VISIBILITY_DIST: float = 40.0
const FERN_VISIBILITY_DIST: float = 54.0
const TREE_VISIBILITY_DIST: float = 128.0
const ARCHETYPE_COUNT: int = 6

var _grass_mesh: ArrayMesh
var _grass_far_mesh: ArrayMesh
var _fern_mesh: ArrayMesh
var _shrub_mesh: ArrayMesh
var _reed_mesh: ArrayMesh
var _flower_mesh: ArrayMesh
var _rock_mesh: ArrayMesh
var _fallen_log_mesh: ArrayMesh

# Dynamic Player-Centered Dense Grass Ring (1 Draw Call, world-locked deterministic grid)
var _dyn_grass_mmi: MultiMeshInstance3D = null
var _dyn_grass_mm: MultiMesh = null
var _dyn_grass_last_center: Vector2 = Vector2(99999.0, 99999.0)
var _last_shader_focus_pos: Vector3 = Vector3(99999.0, 99999.0, 99999.0)
var _dyn_grass_radius: float = 25.0
var _dyn_grass_cell: float = 1.05
var _grass_work_buf: PackedFloat32Array = PackedFloat32Array()
var _grass_job_active: bool = false
var _grass_job_center: Vector2 = Vector2.ZERO
var _grass_job_cell: float = 0.46
var _grass_job_r2: float = 484.0
var _grass_job_half_extent: float = 104.0
var _grass_job_min_gx: int = 0
var _grass_job_max_gx: int = 0
var _grass_job_gz: int = 0
var _grass_job_max_gz: int = 0
var _grass_job_cap: int = 0
var _grass_job_count: int = 0

# Dual-Ring Far LOD Grass Carpet (1 extra Draw Call, 4 tris/clump, forward-biased up to ~37m)
var _dyn_grass_far_mmi: MultiMeshInstance3D = null
var _dyn_grass_far_mm: MultiMesh = null
var _dyn_grass_far_last_center: Vector2 = Vector2(99999.0, 99999.0)
var _dyn_grass_far_radius: float = 30.0
var _dyn_grass_far_inner: float = 14.0
var _dyn_grass_far_cell: float = 1.05
var _grass_far_work_buf: PackedFloat32Array = PackedFloat32Array()
var _grass_far_job_active: bool = false
var _grass_far_job_center: Vector2 = Vector2.ZERO
var _grass_far_job_inner_center: Vector2 = Vector2.ZERO
var _grass_far_job_cell: float = 1.05
var _grass_far_job_r2: float = 900.0
var _grass_far_job_inner_r2: float = 196.0
var _grass_far_job_half_extent: float = 104.0
var _grass_far_job_min_gx: int = 0
var _grass_far_job_max_gx: int = 0
var _grass_far_job_gz: int = 0
var _grass_far_job_max_gz: int = 0
var _grass_far_job_cap: int = 0
var _grass_far_job_count: int = 0
var _current_is_ch2: bool = false
var _cloud_shadows_active: bool = true
var _tree_cells: Dictionary = {}
var _tree_chunks: Array[MultiMeshInstance3D] = []
var _canopy_chunks: Array[MultiMeshInstance3D] = []
var _understory_chunks: Array[MultiMeshInstance3D] = []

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
var _grass_far_mat: ShaderMaterial
var _fern_mat: ShaderMaterial
var _shrub_mat: ShaderMaterial
var _reed_mat: ShaderMaterial
var _flower_mat: ShaderMaterial
var _trunk_mat: StandardMaterial3D
var _pine_canopy_mat: ShaderMaterial
var _tropical_canopy_mat: ShaderMaterial
var _olive_canopy_mat: ShaderMaterial
var _rock_mat: StandardMaterial3D


func _ensure_resources() -> void:
	if _grass_mesh != null:
		return

	_grass_mesh = _build_grass_clump_mesh()
	_grass_far_mesh = _build_grass_far_lod_mesh()
	_fern_mesh = _build_fern_cluster_mesh()
	_shrub_mesh = _build_shrub_cluster_mesh()
	_reed_mesh = _build_tall_reed_mesh()
	_flower_mesh = _build_wildflower_cluster_mesh()
	_rock_mesh = _build_mossy_rock_mesh()
	_fallen_log_mesh = _build_fallen_log_mesh()

	var cloud_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/textures/sky_clouds.png"):
		cloud_tex = ResourceLoader.load("res://assets/textures/sky_clouds.png") as Texture2D

	var is_low: bool = GameManager.gfx_low_fx
	var is_mobile: bool = GameManager.quality_low
	var is_mob_os_res: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var req_dist: float = clampf(GameManager.gfx_grass_distance, 8.0, 22.0)
	_dyn_grass_radius = minf(req_dist, 16.0) if not is_low else req_dist
	_dyn_grass_cell = 0.90 if is_low else (0.72 if is_mobile else (0.64 if is_mob_os_res else 0.56))
	_dyn_grass_far_inner = maxf(_dyn_grass_radius - 2.2, 6.0)
	_dyn_grass_far_radius = _dyn_grass_radius + (12.0 if is_mobile else 14.0)
	_dyn_grass_far_cell = 1.15 if is_mobile else 1.05

	var grass_shader_path: String = "res://shaders/wind_grass_opaque_low.gdshader" if is_low else "res://shaders/wind_grass_opaque.gdshader"
	var grass_shader: Shader = ResourceLoader.load(grass_shader_path) as Shader
	var card_shader_path: String = "res://shaders/wind_grass_card_low.gdshader" if is_low else "res://shaders/wind_grass_card.gdshader"
	var card_shader: Shader = ResourceLoader.load(card_shader_path) as Shader
	var grass_card_tex: Texture2D = ResourceLoader.load("res://assets/textures/tropical_grass_tuft_alpha.png") as Texture2D if ResourceLoader.exists("res://assets/textures/tropical_grass_tuft_alpha.png") else (ResourceLoader.load("res://assets/textures/grass_tuft_alpha.png") as Texture2D if ResourceLoader.exists("res://assets/textures/grass_tuft_alpha.png") else null)
	var shrub_card_tex: Texture2D = ResourceLoader.load("res://assets/textures/shrub_broadleaf_alpha.png") as Texture2D if ResourceLoader.exists("res://assets/textures/shrub_broadleaf_alpha.png") else null
	var flower_card_tex: Texture2D = ResourceLoader.load("res://assets/textures/wildflower_tuft_alpha.png") as Texture2D if ResourceLoader.exists("res://assets/textures/wildflower_tuft_alpha.png") else null

	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = card_shader
	_grass_mat.set_shader_parameter("low_quality", is_low)
	if grass_card_tex != null:
		_grass_mat.set_shader_parameter("albedo_texture", grass_card_tex)
	_grass_mat.set_shader_parameter("tint_color", Color(0.28, 0.36, 0.22, 1.0))
	_grass_mat.set_shader_parameter("dry_tint_color", Color(0.38, 0.35, 0.20, 1.0))
	_grass_mat.set_shader_parameter("alpha_scissor_threshold", 0.38)
	_grass_mat.set_shader_parameter("mip_bias", 0.25)
	_grass_mat.set_shader_parameter("saturation", 0.88)
	_grass_mat.set_shader_parameter("wind_strength", 0.10)
	_grass_mat.set_shader_parameter("wind_speed", 1.85)
	_grass_mat.set_shader_parameter("backlight_strength", 0.05)
	_grass_mat.set_shader_parameter("fade_start", maxf(6.5, _dyn_grass_radius - 2.4))
	_grass_mat.set_shader_parameter("fade_end", _dyn_grass_radius - 0.2)
	_grass_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_grass_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	# Far Ring pakai opaque zero-discard agar Early-Z Adreno aktif penuh di kejauhan (hemat panas GPU!)
	_grass_far_mat = ShaderMaterial.new()
	_grass_far_mat.shader = grass_shader
	_grass_far_mat.set_shader_parameter("low_quality", is_low)
	_grass_far_mat.set_shader_parameter("root_color", Color(0.052, 0.068, 0.036, 1.0))
	_grass_far_mat.set_shader_parameter("tip_color", Color(0.135, 0.175, 0.082, 1.0))
	_grass_far_mat.set_shader_parameter("dry_tip_color", Color(0.20, 0.19, 0.10, 1.0))
	_grass_far_mat.set_shader_parameter("wind_strength", 0.08)
	_grass_far_mat.set_shader_parameter("wind_speed", 1.75)
	_grass_far_mat.set_shader_parameter("fade_start", maxf(10.0, _dyn_grass_far_radius - 3.8))
	_grass_far_mat.set_shader_parameter("fade_end", _dyn_grass_far_radius - 0.3)
	_grass_far_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_grass_far_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_fern_mat = ShaderMaterial.new()
	_fern_mat.shader = card_shader
	_fern_mat.set_shader_parameter("low_quality", is_low)
	if shrub_card_tex != null:
		_fern_mat.set_shader_parameter("albedo_texture", shrub_card_tex)
	_fern_mat.set_shader_parameter("tint_color", Color(0.32, 0.40, 0.27, 1.0))
	_fern_mat.set_shader_parameter("dry_tint_color", Color(0.40, 0.41, 0.26, 1.0))
	_fern_mat.set_shader_parameter("alpha_scissor_threshold", 0.45)
	_fern_mat.set_shader_parameter("mip_bias", 0.95)
	_fern_mat.set_shader_parameter("saturation", 0.66)
	_fern_mat.set_shader_parameter("wind_strength", 0.055)
	_fern_mat.set_shader_parameter("wind_speed", 1.25)
	_fern_mat.set_shader_parameter("backlight_strength", 0.06)
	_fern_mat.set_shader_parameter("fade_start", 18.0 if is_low else (32.0 if is_mobile else 38.0))
	_fern_mat.set_shader_parameter("fade_end", 22.5 if is_low else (37.0 if is_mobile else 43.0))
	_fern_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_fern_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_shrub_mat = ShaderMaterial.new()
	_shrub_mat.shader = card_shader
	_shrub_mat.set_shader_parameter("low_quality", is_low)
	if shrub_card_tex != null:
		_shrub_mat.set_shader_parameter("albedo_texture", shrub_card_tex)
	_shrub_mat.set_shader_parameter("tint_color", Color(0.36, 0.41, 0.30, 1.0))
	_shrub_mat.set_shader_parameter("dry_tint_color", Color(0.44, 0.42, 0.29, 1.0))
	_shrub_mat.set_shader_parameter("alpha_scissor_threshold", 0.46)
	_shrub_mat.set_shader_parameter("mip_bias", 0.90)
	_shrub_mat.set_shader_parameter("saturation", 0.66)
	_shrub_mat.set_shader_parameter("wind_strength", 0.05)
	_shrub_mat.set_shader_parameter("wind_speed", 1.20)
	_shrub_mat.set_shader_parameter("backlight_strength", 0.06)
	_shrub_mat.set_shader_parameter("fade_start", 18.0 if is_low else (32.0 if is_mobile else 38.0))
	_shrub_mat.set_shader_parameter("fade_end", 22.5 if is_low else (37.0 if is_mobile else 43.0))
	_shrub_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_shrub_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_reed_mat = ShaderMaterial.new()
	_reed_mat.shader = card_shader
	_reed_mat.set_shader_parameter("low_quality", is_low)
	if grass_card_tex != null:
		_reed_mat.set_shader_parameter("albedo_texture", grass_card_tex)
	_reed_mat.set_shader_parameter("tint_color", Color(0.48, 0.48, 0.34, 1.0))
	_reed_mat.set_shader_parameter("dry_tint_color", Color(0.58, 0.50, 0.32, 1.0))
	_reed_mat.set_shader_parameter("alpha_scissor_threshold", 0.44)
	_reed_mat.set_shader_parameter("mip_bias", 1.15)
	_reed_mat.set_shader_parameter("saturation", 0.68)
	_reed_mat.set_shader_parameter("wind_strength", 0.14)
	_reed_mat.set_shader_parameter("wind_speed", 1.80)
	_reed_mat.set_shader_parameter("backlight_strength", 0.07)
	_reed_mat.set_shader_parameter("fade_start", 17.0 if is_low else (30.0 if is_mobile else 36.0))
	_reed_mat.set_shader_parameter("fade_end", 21.5 if is_low else (35.0 if is_mobile else 41.0))
	_reed_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_reed_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_flower_mat = ShaderMaterial.new()
	_flower_mat.shader = card_shader
	_flower_mat.set_shader_parameter("low_quality", is_low)
	if flower_card_tex != null:
		_flower_mat.set_shader_parameter("albedo_texture", flower_card_tex)
	_flower_mat.set_shader_parameter("tint_color", Color(0.46, 0.48, 0.42, 1.0))
	_flower_mat.set_shader_parameter("dry_tint_color", Color(0.52, 0.50, 0.42, 1.0))
	_flower_mat.set_shader_parameter("alpha_scissor_threshold", 0.45)
	_flower_mat.set_shader_parameter("mip_bias", 0.95)
	_flower_mat.set_shader_parameter("saturation", 0.70)
	_flower_mat.set_shader_parameter("wind_strength", 0.09)
	_flower_mat.set_shader_parameter("wind_speed", 1.90)
	_flower_mat.set_shader_parameter("backlight_strength", 0.06)
	_flower_mat.set_shader_parameter("fade_start", 15.0 if is_low else (26.0 if is_mobile else 32.0))
	_flower_mat.set_shader_parameter("fade_end", 19.0 if is_low else (31.0 if is_mobile else 37.0))
	_flower_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.42)
	if cloud_tex != null:
		_flower_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)

	_trunk_mat = StandardMaterial3D.new()
	_trunk_mat.albedo_color = Color(0.86, 0.84, 0.80)
	_trunk_mat.roughness = 0.94
	_trunk_mat.vertex_color_use_as_albedo = true
	if ResourceLoader.exists("res://assets/textures/mossy_bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D
		if ResourceLoader.exists("res://assets/textures/mossy_bark_normal.png"):
			_trunk_mat.normal_enabled = not is_low
			_trunk_mat.normal_scale = 0.80
			_trunk_mat.normal_texture = ResourceLoader.load("res://assets/textures/mossy_bark_normal.png") as Texture2D
		if not is_low and ResourceLoader.exists("res://assets/textures/mossy_bark_orm.png"):
			var bark_orm: Texture2D = ResourceLoader.load("res://assets/textures/mossy_bark_orm.png") as Texture2D
			if bark_orm != null:
				_trunk_mat.ao_enabled = true
				_trunk_mat.ao_texture = bark_orm
				_trunk_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				_trunk_mat.ao_light_affect = 0.16
				_trunk_mat.roughness = 1.0
				_trunk_mat.roughness_texture = bark_orm
				_trunk_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		WorldBuilder.register_wettable_mat(_trunk_mat, "res://assets/textures/mossy_bark.png", 0.80)
	elif ResourceLoader.exists("res://addons/cosmo_tree_gen/textures/bark.png"):
		_trunk_mat.albedo_texture = ResourceLoader.load("res://addons/cosmo_tree_gen/textures/bark.png") as Texture2D

	var leaves_shader_path: String = "res://shaders/cosmo_leaves_low.gdshader" if is_low else "res://shaders/cosmo_leaves.gdshader"
	var cosmo_leaves_shader: Shader = ResourceLoader.load(leaves_shader_path) as Shader

	# Harmonized normalized highland forest canopy palette + drifting cloud shadows + organic wind
	_pine_canopy_mat = ShaderMaterial.new()
	_pine_canopy_mat.shader = cosmo_leaves_shader
	_pine_canopy_mat.set_shader_parameter("low_quality", is_low)
	_pine_canopy_mat.set_shader_parameter("albedo", Color(0.42, 0.58, 0.36, 1.0))
	_pine_canopy_mat.set_shader_parameter("backlight", Color(0.30, 0.44, 0.21, 1.0))
	_pine_canopy_mat.set_shader_parameter("ao_light_affect", 0.36)
	_pine_canopy_mat.set_shader_parameter("wind_strength", 0.14)
	_pine_canopy_mat.set_shader_parameter("wind_speed", 1.35)
	_pine_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.38)
	if cloud_tex != null:
		_pine_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://assets/textures/pine_bough_alpha.png"):
		_pine_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/pine_bough_alpha.png"))

	_tropical_canopy_mat = ShaderMaterial.new()
	_tropical_canopy_mat.shader = cosmo_leaves_shader
	_tropical_canopy_mat.set_shader_parameter("low_quality", is_low)
	_tropical_canopy_mat.set_shader_parameter("albedo", Color(0.35, 0.53, 0.27, 1.0))
	_tropical_canopy_mat.set_shader_parameter("backlight", Color(0.36, 0.52, 0.23, 1.0))
	_tropical_canopy_mat.set_shader_parameter("ao_light_affect", 0.38)
	_tropical_canopy_mat.set_shader_parameter("wind_strength", 0.18)
	_tropical_canopy_mat.set_shader_parameter("wind_speed", 1.50)
	_tropical_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.38)
	if cloud_tex != null:
		_tropical_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://assets/textures/branchlet_01.png"):
		_tropical_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/branchlet_01.png"))

	_olive_canopy_mat = ShaderMaterial.new()
	_olive_canopy_mat.shader = cosmo_leaves_shader
	_olive_canopy_mat.set_shader_parameter("low_quality", is_low)
	_olive_canopy_mat.set_shader_parameter("albedo", Color(0.41, 0.49, 0.25, 1.0))
	_olive_canopy_mat.set_shader_parameter("backlight", Color(0.38, 0.47, 0.22, 1.0))
	_olive_canopy_mat.set_shader_parameter("ao_light_affect", 0.40)
	_olive_canopy_mat.set_shader_parameter("wind_strength", 0.16)
	_olive_canopy_mat.set_shader_parameter("wind_speed", 1.40)
	_olive_canopy_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if is_low else 0.38)
	if cloud_tex != null:
		_olive_canopy_mat.set_shader_parameter("cloud_shadow_tex", cloud_tex)
	if ResourceLoader.exists("res://assets/textures/branchlet_01.png"):
		_olive_canopy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load("res://assets/textures/branchlet_01.png"))

	_rock_mat = StandardMaterial3D.new()
	_rock_mat.albedo_color = Color(0.86, 0.89, 0.84)
	_rock_mat.roughness = 0.94
	_rock_mat.uv1_triplanar = true
	_rock_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	if ResourceLoader.exists("res://assets/textures/mossy_boulder.png"):
		_rock_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_boulder.png") as Texture2D
		if ResourceLoader.exists("res://assets/textures/mossy_boulder_normal.png"):
			_rock_mat.normal_enabled = not is_low
			_rock_mat.normal_scale = 0.82
			_rock_mat.normal_texture = ResourceLoader.load("res://assets/textures/mossy_boulder_normal.png") as Texture2D
		if not is_low and ResourceLoader.exists("res://assets/textures/mossy_boulder_orm.png"):
			var rock_orm: Texture2D = ResourceLoader.load("res://assets/textures/mossy_boulder_orm.png") as Texture2D
			if rock_orm != null:
				_rock_mat.ao_enabled = true
				_rock_mat.ao_texture = rock_orm
				_rock_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				_rock_mat.ao_light_affect = 0.16
				_rock_mat.roughness = 1.0
				_rock_mat.roughness_texture = rock_orm
				_rock_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		WorldBuilder.apply_macro_detail_if_broad(_rock_mat, "res://assets/textures/mossy_boulder.png")
		WorldBuilder.register_wettable_mat(_rock_mat, "res://assets/textures/mossy_boulder.png", 1.0)
	elif ResourceLoader.exists("res://assets/textures/cave_limestone.png"):
		_rock_mat.albedo_texture = ResourceLoader.load("res://assets/textures/cave_limestone.png") as Texture2D

	_trunk_meshes.clear()
	_canopy_meshes.clear()
	_canopy_mats.clear()
	_build_cosmo_tree_archetypes()


func get_tree_archetype_bundle() -> Dictionary:
	_ensure_resources()
	return {
		"trunk_meshes": _trunk_meshes,
		"canopy_meshes": _canopy_meshes,
		"trunk_mat": _trunk_mat,
		"canopy_mats": _canopy_mats,
	}


func populate_forest(is_ch2: bool) -> void:
	_ensure_resources()
	for child: Node in get_children():
		child.queue_free()
	_dyn_grass_mmi = null
	_dyn_grass_mm = null
	_dyn_grass_last_center = Vector2(99999.0, 99999.0)
	_dyn_grass_far_mmi = null
	_dyn_grass_far_mm = null
	_dyn_grass_far_last_center = Vector2(99999.0, 99999.0)
	_grass_far_job_active = false
	_grass_job_active = false
	_current_is_ch2 = is_ch2
	_tree_cells.clear()
	_tree_chunks.clear()
	_canopy_chunks.clear()
	_understory_chunks.clear()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = (202602 + TerrainBuilder.ch2_variant * 131 + TerrainBuilder.ch2_biome * 977) if is_ch2 else 202601

	var is_ch1_mtrail_f: bool = (not is_ch2) and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO
	var half_extent: float = 128.0 if (not is_ch2 and TerrainBuilder.active_chapter == 4) else (122.0 if (is_ch2 or is_ch1_mtrail_f or TerrainBuilder.active_chapter == 8) else 104.0)
	var is_low: bool = GameManager.gfx_low_fx
	var is_mobile: bool = GameManager.quality_low
	var is_mob_os_pop: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var tree_vis_dist: float = 48.0 if is_low else (76.0 if is_mobile else (88.0 if is_mob_os_pop else TREE_VISIBILITY_DIST))
	var under_vis_dist: float = 22.0 if is_low else (36.0 if is_mobile else (42.0 if is_mob_os_pop else FERN_VISIBILITY_DIST))
	if (is_mob_os_pop or is_mobile) and _is_dense_fog_chapter():
		tree_vis_dist = minf(tree_vis_dist, 64.0)
		under_vis_dist = minf(under_vis_dist, 34.0)

	# CHUNK_SIZE = 56.0 (4x luas area vs 28.0) -> 4x lebih sedikit draw call MultiMesh di Android GLES3!
	var ferns_per_chunk: int = 92 if is_low else (210 if is_mobile else 280)
	var shrubs_per_chunk: int = 36 if is_low else (90 if is_mobile else 125)
	var reeds_per_chunk: int = 28 if is_low else (75 if is_mobile else 110)
	var flowers_per_chunk: int = 18 if is_low else (55 if is_mobile else 85)
	var trees_per_chunk: int = (64 if is_low else (112 if is_mobile else 140)) if is_ch2 else (54 if is_low else (92 if is_mobile else 118))
	var rocks_per_chunk: int = (24 if is_low else (34 if is_mobile else 44)) if is_ch2 else (18 if is_low else (24 if is_mobile else 32))
	var logs_per_chunk: int = (12 if is_low else (16 if is_mobile else 22)) if is_ch2 else (8 if is_low else (12 if is_mobile else 16))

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
			var shrub_xforms: Array[Transform3D] = []
			var shrub_colors: Array[Color] = []
			var reed_xforms: Array[Transform3D] = []
			var reed_colors: Array[Color] = []
			var flower_xforms: Array[Transform3D] = []
			var flower_colors: Array[Color] = []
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

			# 1. Pakis & semak lantai hutan
			for i: int in range(ferns_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.0, CHUNK_SIZE)
				var wz: float = chunk_origin_z + rng.randf_range(0.0, CHUNK_SIZE)
				if _is_excluded_for_grass(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
				var s: float = rng.randf_range(0.68, 1.18)
				var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.82, 1.25), s))
				fern_xforms.append(Transform3D(basis, Vector3(wx, wy + 0.01, wz)))
				var shade: float = rng.randf_range(0.66, 1.06)
				fern_colors.append(Color(shade * 0.88, shade, shade * 0.85, 1.0))

			# 1b. Semak perdu berdaun lebar berkelompok (layer tengah 0.4-1.1m)
			var shrub_spawned: int = 0
			while shrub_spawned < shrubs_per_chunk:
				var cl_x: float = chunk_origin_x + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_z: float = chunk_origin_z + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_n: int = mini(rng.randi_range(2, 4), shrubs_per_chunk - shrub_spawned)
				for ci: int in range(cl_n):
					shrub_spawned += 1
					var wx: float = cl_x + rng.randf_range(-2.2, 2.2)
					var wz: float = cl_z + rng.randf_range(-2.2, 2.2)
					if _is_excluded_for_grass(wx, wz, is_ch2):
						continue
					var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
					var s_w: float = rng.randf_range(0.75, 1.32)
					var s_h: float = rng.randf_range(0.72, 1.45)
					var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s_w, s_h, s_w))
					shrub_xforms.append(Transform3D(basis, Vector3(wx, wy + 0.01, wz)))
					var sv: float = rng.randf_range(0.68, 1.08)
					shrub_colors.append(Color(sv * 0.90, sv, sv * 0.84, 1.0))

			# 1c. Ilalang / alang-alang tinggi melengkung berkelompok (0.75-1.15m)
			var reed_spawned: int = 0
			while reed_spawned < reeds_per_chunk:
				var cl_x: float = chunk_origin_x + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_z: float = chunk_origin_z + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_n: int = mini(rng.randi_range(3, 5), reeds_per_chunk - reed_spawned)
				for ci: int in range(cl_n):
					reed_spawned += 1
					var wx: float = cl_x + rng.randf_range(-1.9, 1.9)
					var wz: float = cl_z + rng.randf_range(-1.9, 1.9)
					if _is_excluded_for_grass(wx, wz, is_ch2):
						continue
					var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
					var r_w: float = rng.randf_range(0.82, 1.28)
					var r_h: float = rng.randf_range(0.84, 1.32)
					var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(r_w, r_h, r_w))
					reed_xforms.append(Transform3D(basis, Vector3(wx, wy + 0.01, wz)))
					var rv: float = rng.randf_range(0.74, 1.08)
					reed_colors.append(Color(rv * 0.98, rv, rv * 0.86, 1.0))

			# 1d. Bunga liar hutan pucat alami (bergerombol tipis, tanpa cahaya/glow)
			var flower_spawned: int = 0
			while flower_spawned < flowers_per_chunk:
				var cl_x: float = chunk_origin_x + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_z: float = chunk_origin_z + rng.randf_range(1.2, CHUNK_SIZE - 1.2)
				var cl_n: int = mini(rng.randi_range(2, 4), flowers_per_chunk - flower_spawned)
				for ci: int in range(cl_n):
					flower_spawned += 1
					var wx: float = cl_x + rng.randf_range(-1.8, 1.8)
					var wz: float = cl_z + rng.randf_range(-1.8, 1.8)
					if _is_excluded_for_grass(wx, wz, is_ch2):
						continue
					var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
					var f_s: float = rng.randf_range(0.78, 1.26)
					var basis: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(f_s, f_s * rng.randf_range(0.88, 1.22), f_s))
					flower_xforms.append(Transform3D(basis, Vector3(wx, wy + 0.01, wz)))
					var fv: float = rng.randf_range(0.80, 1.04)
					flower_colors.append(Color(fv, fv * 0.99, fv * 0.94, 1.0))

			# 2. 6 arketipe pohon CosmoTreeGen dengan distribusi rapat organik
			for i: int in range(trees_per_chunk):
				var wx: float = chunk_origin_x + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				var wz: float = chunk_origin_z + rng.randf_range(0.8, CHUNK_SIZE - 0.8)
				if _is_excluded_for_tree(wx, wz, is_ch2):
					continue
				var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)

				var tkey: int = int(floorf(wx / 4.0)) * 100003 + int(floorf(wz / 4.0))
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

				var h_scale: float = rng.randf_range(0.88, 1.38)
				var r_scale: float = rng.randf_range(0.86, 1.26)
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

				var needs_col: bool = false
				if is_ch2:
					needs_col = (absf(wx - TerrainBuilder.ch2_trail_x(wz)) < 26.0 and wz > -114.0 and wz < 84.0) or (TerrainBuilder.ch2_biome == 0 and TerrainBuilder.ch2_fork_trail_dist(wx, wz) < 18.0)
				else:
					needs_col = absf(wx) < 52.0 and wz > -86.0 and wz < 68.0
				if needs_col:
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
				_understory_chunks.append(_spawn_chunk_multimesh("Ferns_%d_%d" % [cx, cz], _fern_mesh, _fern_mat, fern_xforms, fern_colors, false, under_vis_dist))
			if not shrub_xforms.is_empty():
				_understory_chunks.append(_spawn_chunk_multimesh("Shrubs_%d_%d" % [cx, cz], _shrub_mesh, _shrub_mat, shrub_xforms, shrub_colors, false, under_vis_dist))
			if not reed_xforms.is_empty():
				_understory_chunks.append(_spawn_chunk_multimesh("Reeds_%d_%d" % [cx, cz], _reed_mesh, _reed_mat, reed_xforms, reed_colors, false, under_vis_dist))
			if not flower_xforms.is_empty():
				_understory_chunks.append(_spawn_chunk_multimesh("Flowers_%d_%d" % [cx, cz], _flower_mesh, _flower_mat, flower_xforms, flower_colors, false, under_vis_dist))
			if not rock_xforms.is_empty():
				_understory_chunks.append(_spawn_chunk_multimesh("Rocks_%d_%d" % [cx, cz], _rock_mesh, _rock_mat, rock_xforms, [], false, under_vis_dist))
			if not log_xforms.is_empty():
				_understory_chunks.append(_spawn_chunk_multimesh("FallenLogs_%d_%d" % [cx, cz], _fallen_log_mesh, _trunk_mat, log_xforms, log_colors, false, under_vis_dist))

			var is_mob_os: bool = OS.has_feature("android") or OS.has_feature("mobile")
			var cast_tree_shadows: bool = GameManager.gfx_shadows_enabled and not is_low
			var cast_canopy_shadows: bool = cast_tree_shadows and not is_mobile and not is_mob_os
			for a_idx: int in range(ARCHETYPE_COUNT):
				var xf_list: Array = arch_xforms[a_idx]
				if xf_list.is_empty():
					continue
				var tc_list: Array = arch_trunk_colors[a_idx]
				if _trunk_meshes[a_idx] != null:
					_tree_chunks.append(_spawn_chunk_multimesh("Trunks_C%d_%d_%d" % [a_idx, cx, cz], _trunk_meshes[a_idx], _trunk_mat, xf_list, tc_list, cast_tree_shadows, tree_vis_dist))
				if _canopy_meshes[a_idx] != null:
					# Jangan kirim instance color ke canopy agar COLOR.r (inner AO bawaan CosmoTreeGen) tetap utuh!
					_canopy_chunks.append(_spawn_chunk_multimesh("Canopy_C%d_%d_%d" % [a_idx, cx, cz], _canopy_meshes[a_idx], _canopy_mats[a_idx], xf_list, [], cast_canopy_shadows, tree_vis_dist))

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
	_grass_work_buf.resize(capacity * 16)
	_grass_job_active = false

	_dyn_grass_mmi = MultiMeshInstance3D.new()
	_dyn_grass_mmi.name = "DynamicPlayerGrassRing"
	_dyn_grass_mmi.multimesh = _dyn_grass_mm
	_dyn_grass_mmi.material_override = _grass_mat
	_dyn_grass_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Keep bounding box generous so frustum culling never clips the moving player-centered ring
	_dyn_grass_mmi.extra_cull_margin = 220.0
	add_child(_dyn_grass_mmi)

	# Far LOD Ring (4 tris/clump, 1.42x wider carpet) untuk jangkauan ~30-37m tanpa korbankan FPS
	var far_cells_side: int = int(ceilf((_dyn_grass_far_radius * 2.0) / _dyn_grass_far_cell)) + 2
	var far_cap: int = far_cells_side * far_cells_side
	_dyn_grass_far_mm = MultiMesh.new()
	_dyn_grass_far_mm.transform_format = MultiMesh.TRANSFORM_3D
	_dyn_grass_far_mm.use_colors = true
	_dyn_grass_far_mm.mesh = _grass_far_mesh
	_dyn_grass_far_mm.instance_count = far_cap
	_dyn_grass_far_mm.visible_instance_count = 0
	_grass_far_work_buf.resize(far_cap * 16)
	_grass_far_job_active = false

	_dyn_grass_far_mmi = MultiMeshInstance3D.new()
	_dyn_grass_far_mmi.name = "DynamicPlayerGrassFarRing"
	_dyn_grass_far_mmi.multimesh = _dyn_grass_far_mm
	_dyn_grass_far_mmi.material_override = _grass_far_mat
	_dyn_grass_far_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dyn_grass_far_mmi.extra_cull_margin = 240.0
	_dyn_grass_far_mmi.visible = not GameManager.gfx_low_fx
	add_child(_dyn_grass_far_mmi)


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
			var key: int = (cx + dx) * 100003 + (cz + dz)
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


const CH3_GRASS_PADS: Array[Vector3] = [
	# Landmark Dukuh Sela (Balai, Langgar, Warung Timur, Sumur Tua, Pos/Gapura)
	Vector3(-2.0, 4.0, 64.0), Vector3(-46.0, -12.0, 49.0), Vector3(48.0, -22.0, 49.0),
	Vector3(0.0, -34.0, 25.0), Vector3(-7.5, 60.5, 25.0), Vector3(0.0, 70.0, 49.0), Vector3(0.0, -74.0, 49.0),
	# 16 Rumah Warga Dukuh Sela (radius kuadrat 49.0 = radius 7.0m agar nol rumput tembus lantai & teras!)
	Vector3(-20.0, 42.0, 49.0), Vector3(-20.5, 31.2, 49.0), Vector3(-33.5, 39.5, 49.0), Vector3(-34.0, 29.0, 49.0),
	Vector3(22.0, 38.0, 49.0), Vector3(21.5, 27.2, 49.0), Vector3(34.5, 36.5, 49.0), Vector3(34.8, 25.8, 49.0),
	Vector3(-21.5, 16.5, 49.0), Vector3(-34.5, 14.5, 49.0), Vector3(21.8, 15.8, 49.0), Vector3(35.0, 13.5, 49.0),
	Vector3(-20.0, -28.0, 49.0), Vector3(-20.8, -39.0, 49.0), Vector3(21.5, -26.5, 49.0), Vector3(22.0, -37.8, 49.0),
]
var _is_mobile_os_cached: bool = false


func _ready() -> void:
	_is_mobile_os_cached = OS.has_feature("android") or OS.has_feature("mobile")
	set_process(false)


func _process(_delta: float) -> void:
	# Mobile Android: jalankan 1 job rumput per frame (near prioritas, far giliran berikutnya) agar bebas spike CPU
	if _is_mobile_os_cached:
		if _grass_job_active:
			_step_grass_job(2)
		elif _grass_far_job_active:
			_step_grass_far_job(2)
	else:
		if _grass_job_active:
			_step_grass_job(6)
		if _grass_far_job_active:
			_step_grass_far_job(4)
	if not _grass_job_active and not _grass_far_job_active:
		set_process(false)


func _start_grass_job(cur_xz: Vector2, immediate: bool) -> void:
	_dyn_grass_last_center = cur_xz
	var cell: float = _dyn_grass_cell
	var r: float = _dyn_grass_radius
	var cap: int = _dyn_grass_mm.instance_count
	if _grass_work_buf.size() != cap * 16:
		_grass_work_buf.resize(cap * 16)

	_grass_job_center = cur_xz
	_grass_job_cell = cell
	_grass_job_r2 = r * r
	var is_kalirejo_g: bool = (not _current_is_ch2) and ((GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS)) or (TerrainBuilder.active_chapter == 5 and TerrainBuilder.ch5_sub_zone_id == 0))
	var is_mtrail_g: bool = (not _current_is_ch2) and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO
	_grass_job_half_extent = 196.0 if is_kalirejo_g else (128.0 if (not _current_is_ch2 and TerrainBuilder.active_chapter == 4) else (122.0 if (_current_is_ch2 or is_mtrail_g or TerrainBuilder.active_chapter == 8) else 104.0))
	_grass_job_min_gx = int(floorf((cur_xz.x - r) / cell))
	_grass_job_max_gx = int(ceilf((cur_xz.x + r) / cell))
	_grass_job_gz = int(floorf((cur_xz.y - r) / cell))
	_grass_job_max_gz = int(ceilf((cur_xz.y + r) / cell))
	_grass_job_cap = cap
	_grass_job_count = 0
	_grass_job_active = true

	if immediate:
		_step_grass_job(9999)
	else:
		set_process(true)


func _step_grass_job(max_rows: int) -> void:
	if not _grass_job_active or _dyn_grass_mm == null:
		_grass_job_active = false
		set_process(false)
		return

	var cell: float = _grass_job_cell
	var r2: float = _grass_job_r2
	var half_extent: float = _grass_job_half_extent
	var cx_center: float = _grass_job_center.x
	var cz_center: float = _grass_job_center.y
	var min_gx: int = _grass_job_min_gx
	var max_gx: int = _grass_job_max_gx
	var max_gz: int = _grass_job_max_gz
	var cap: int = _grass_job_cap
	var count: int = _grass_job_count
	var low_fx: bool = GameManager.gfx_low_fx
	var is_ch2: bool = _current_is_ch2
	var rows_done: int = 0

	while _grass_job_gz <= max_gz and rows_done < max_rows and count < cap:
		var gz: int = _grass_job_gz
		for gx: int in range(min_gx, max_gx + 1):
			if count >= cap:
				break
			var jx: float = _hash2(gx, gz, 11)
			var jz: float = _hash2(gx, gz, 29)
			var wx: float = (float(gx) + jx * 0.92) * cell
			var wz: float = (float(gz) + jz * 0.92) * cell

			if absf(wx) > half_extent or absf(wz) > half_extent:
				continue
			var dx: float = wx - cx_center
			var dz: float = wz - cz_center
			if dx * dx + dz * dz > r2:
				continue
			if _is_excluded_for_grass(wx, wz, is_ch2):
				continue

			# Understory shading (dilewati di mode Hemat agar loop CPU jauh lebih ringan)
			var shade_under: float = 0.0 if low_fx else _tree_shade_factor(wx, wz)
			if shade_under > 0.55:
				var h_keep: float = _hash2(gx, gz, 47)
				if h_keep < shade_under * 0.25:
					continue

			var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
			# Macro Patch Noise + feathered road edge (rumput melandai lembut di pinggir jalan, bukan tembok sawah)
			var patch_h: float = clampf(0.5 + 0.30 * sin(wx * 0.17 + wz * 0.13) + 0.20 * cos(wx * 0.31 - wz * 0.27), 0.0, 1.0)
			var patch_mul: float = lerpf(0.60, 1.38, patch_h)
			var edge_mul: float = _road_edge_height_factor(wx, wz, is_ch2)
			var patch_dry: float = 0.5 + 0.5 * sin(wx * 0.11 - wz * 0.15 + 1.4)
			var h_scale: float = (0.74 + _hash2(gx, gz, 67) * 0.40) * patch_mul * edge_mul * (1.0 - shade_under * 0.18)
			var w_scale: float = (0.94 + _hash2(gx, gz, 83) * 0.42) * lerpf(0.92, 1.24, patch_h) * lerpf(0.76, 1.0, edge_mul)
			var yaw: float = _hash2(gx, gz, 101) * TAU
			var c_w: float = cos(yaw) * w_scale
			var s_w: float = sin(yaw) * w_scale
			var tone: float = (0.70 + _hash2(gx, gz, 131) * 0.36) * lerpf(0.88, 1.08, patch_h) * (1.0 - shade_under * 0.24)
			var r_mul: float = lerpf(0.86, 1.06, patch_dry)
			var b_mul: float = lerpf(0.90, 0.76, patch_dry)

			# Tulis langsung ke PackedFloat32Array (12 float Transform3D row-major + 4 float RGBA)
			# tanpa alokasi Basis/Transform3D/Color per sel.
			var idx: int = count * 16
			_grass_work_buf[idx] = c_w
			_grass_work_buf[idx + 1] = 0.0
			_grass_work_buf[idx + 2] = s_w
			_grass_work_buf[idx + 3] = wx
			_grass_work_buf[idx + 4] = 0.0
			_grass_work_buf[idx + 5] = h_scale
			_grass_work_buf[idx + 6] = 0.0
			_grass_work_buf[idx + 7] = wy + 0.015
			_grass_work_buf[idx + 8] = -s_w
			_grass_work_buf[idx + 9] = 0.0
			_grass_work_buf[idx + 10] = c_w
			_grass_work_buf[idx + 11] = wz
			_grass_work_buf[idx + 12] = tone * r_mul
			_grass_work_buf[idx + 13] = tone
			_grass_work_buf[idx + 14] = tone * b_mul
			_grass_work_buf[idx + 15] = 1.0
			count += 1
		_grass_job_gz += 1
		rows_done += 1

	_grass_job_count = count
	if _grass_job_gz > max_gz or count >= cap:
		_dyn_grass_mm.buffer = _grass_work_buf
		_dyn_grass_mm.visible_instance_count = count
		_grass_job_active = false
		if not _grass_far_job_active:
			set_process(false)


func _start_grass_far_job(far_xz: Vector2, near_xz: Vector2, immediate: bool) -> void:
	if _dyn_grass_far_mm == null or GameManager.gfx_low_fx:
		if _dyn_grass_far_mm != null:
			_dyn_grass_far_mm.visible_instance_count = 0
		_grass_far_job_active = false
		return
	_dyn_grass_far_last_center = far_xz
	var cell: float = _dyn_grass_far_cell
	var r: float = _dyn_grass_far_radius
	var cap: int = _dyn_grass_far_mm.instance_count
	if _grass_far_work_buf.size() != cap * 16:
		_grass_far_work_buf.resize(cap * 16)

	_grass_far_job_center = far_xz
	_grass_far_job_inner_center = near_xz
	_grass_far_job_cell = cell
	_grass_far_job_r2 = r * r
	_grass_far_job_inner_r2 = _dyn_grass_far_inner * _dyn_grass_far_inner
	var is_kalirejo_fg: bool = (not _current_is_ch2) and ((GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS)) or (TerrainBuilder.active_chapter == 5 and TerrainBuilder.ch5_sub_zone_id == 0))
	var is_mtrail_fg: bool = (not _current_is_ch2) and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO
	_grass_far_job_half_extent = 196.0 if is_kalirejo_fg else (128.0 if (not _current_is_ch2 and TerrainBuilder.active_chapter == 4) else (122.0 if (_current_is_ch2 or is_mtrail_fg or TerrainBuilder.active_chapter == 8) else 104.0))
	_grass_far_job_min_gx = int(floorf((far_xz.x - r) / cell))
	_grass_far_job_max_gx = int(ceilf((far_xz.x + r) / cell))
	_grass_far_job_gz = int(floorf((far_xz.y - r) / cell))
	_grass_far_job_max_gz = int(ceilf((far_xz.y + r) / cell))
	_grass_far_job_cap = cap
	_grass_far_job_count = 0
	_grass_far_job_active = true

	if immediate:
		_step_grass_far_job(9999)
	else:
		set_process(true)


func _step_grass_far_job(max_rows: int) -> void:
	if not _grass_far_job_active or _dyn_grass_far_mm == null:
		_grass_far_job_active = false
		if not _grass_job_active:
			set_process(false)
		return

	var cell: float = _grass_far_job_cell
	var r2: float = _grass_far_job_r2
	var inner_r2: float = _grass_far_job_inner_r2
	var half_extent: float = _grass_far_job_half_extent
	var cx_center: float = _grass_far_job_center.x
	var cz_center: float = _grass_far_job_center.y
	var ix_center: float = _grass_far_job_inner_center.x
	var iz_center: float = _grass_far_job_inner_center.y
	var min_gx: int = _grass_far_job_min_gx
	var max_gx: int = _grass_far_job_max_gx
	var max_gz: int = _grass_far_job_max_gz
	var cap: int = _grass_far_job_cap
	var count: int = _grass_far_job_count
	var is_ch2: bool = _current_is_ch2
	var rows_done: int = 0

	while _grass_far_job_gz <= max_gz and rows_done < max_rows and count < cap:
		var gz: int = _grass_far_job_gz
		for gx: int in range(min_gx, max_gx + 1):
			if count >= cap:
				break
			var jx: float = _hash2(gx, gz, 17)
			var jz: float = _hash2(gx, gz, 37)
			var wx: float = (float(gx) + jx * 0.90) * cell
			var wz: float = (float(gz) + jz * 0.90) * cell

			if absf(wx) > half_extent or absf(wz) > half_extent:
				continue
			var dx: float = wx - cx_center
			var dz: float = wz - cz_center
			if dx * dx + dz * dz > r2:
				continue
			var idx_near: float = wx - ix_center
			var idz_near: float = wz - iz_center
			if idx_near * idx_near + idz_near * idz_near < inner_r2:
				continue
			if _is_excluded_for_grass(wx, wz, is_ch2):
				continue

			var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)
			var patch_h: float = clampf(0.5 + 0.30 * sin(wx * 0.17 + wz * 0.13) + 0.20 * cos(wx * 0.31 - wz * 0.27), 0.0, 1.0)
			var patch_mul: float = lerpf(0.62, 1.32, patch_h)
			var edge_mul: float = _road_edge_height_factor(wx, wz, is_ch2)
			var patch_dry: float = 0.5 + 0.5 * sin(wx * 0.11 - wz * 0.15 + 1.4)
			var h_scale: float = (0.76 + _hash2(gx, gz, 71) * 0.38) * patch_mul * edge_mul
			var w_scale: float = (1.30 + _hash2(gx, gz, 89) * 0.38) * lerpf(0.94, 1.20, patch_h)
			var yaw: float = _hash2(gx, gz, 107) * TAU
			var c_w: float = cos(yaw) * w_scale
			var s_w: float = sin(yaw) * w_scale
			var tone: float = (0.70 + _hash2(gx, gz, 137) * 0.32) * lerpf(0.88, 1.08, patch_h)
			var r_mul: float = lerpf(0.86, 1.06, patch_dry)
			var b_mul: float = lerpf(0.90, 0.76, patch_dry)

			var idx: int = count * 16
			_grass_far_work_buf[idx] = c_w
			_grass_far_work_buf[idx + 1] = 0.0
			_grass_far_work_buf[idx + 2] = s_w
			_grass_far_work_buf[idx + 3] = wx
			_grass_far_work_buf[idx + 4] = 0.0
			_grass_far_work_buf[idx + 5] = h_scale
			_grass_far_work_buf[idx + 6] = 0.0
			_grass_far_work_buf[idx + 7] = wy + 0.015
			_grass_far_work_buf[idx + 8] = -s_w
			_grass_far_work_buf[idx + 9] = 0.0
			_grass_far_work_buf[idx + 10] = c_w
			_grass_far_work_buf[idx + 11] = wz
			_grass_far_work_buf[idx + 12] = tone * r_mul
			_grass_far_work_buf[idx + 13] = tone
			_grass_far_work_buf[idx + 14] = tone * b_mul
			_grass_far_work_buf[idx + 15] = 1.0
			count += 1
		_grass_far_job_gz += 1
		rows_done += 1

	_grass_far_job_count = count
	if _grass_far_job_gz > max_gz or count >= cap:
		_dyn_grass_far_mm.buffer = _grass_far_work_buf
		_dyn_grass_far_mm.visible_instance_count = count
		_grass_far_job_active = false
		if not _grass_job_active:
			set_process(false)


func update_player_focus(focus_world_pos: Vector3) -> void:
	# Forward-Biased Ring: geser pusat cincin ke arah pandang kamera agar jangkauan depan +40% lebih jauh
	var fwd_xz: Vector2 = Vector2.ZERO
	var vp: Viewport = get_viewport()
	if vp != null:
		var cam: Camera3D = vp.get_camera_3d()
		if cam != null and is_instance_valid(cam):
			var f3: Vector3 = -cam.global_transform.basis.z
			var f2: Vector2 = Vector2(f3.x, f3.z)
			if f2.length_squared() > 0.001:
				fwd_xz = f2.normalized()

	var cur_xz: Vector2 = Vector2(focus_world_pos.x, focus_world_pos.z)
	var is_low: bool = GameManager.gfx_low_fx
	var near_xz: Vector2 = cur_xz + fwd_xz * (2.0 if is_low else 3.6)
	var far_xz: Vector2 = cur_xz + fwd_xz * 7.5

	if focus_world_pos.distance_squared_to(_last_shader_focus_pos) >= 0.0025 or near_xz.distance_squared_to(_dyn_grass_last_center) >= 0.25:
		_last_shader_focus_pos = focus_world_pos
		if _grass_mat != null:
			_grass_mat.set_shader_parameter("player_pos", Vector3(near_xz.x, focus_world_pos.y, near_xz.y))
			_grass_mat.set_shader_parameter("actor_pos", focus_world_pos)
		if _grass_far_mat != null:
			_grass_far_mat.set_shader_parameter("player_pos", Vector3(far_xz.x, focus_world_pos.y, far_xz.y))
		if _fern_mat != null:
			_fern_mat.set_shader_parameter("player_pos", focus_world_pos)
			_fern_mat.set_shader_parameter("actor_pos", focus_world_pos)
		if _shrub_mat != null:
			_shrub_mat.set_shader_parameter("player_pos", focus_world_pos)
			_shrub_mat.set_shader_parameter("actor_pos", focus_world_pos)
		if _reed_mat != null:
			_reed_mat.set_shader_parameter("player_pos", focus_world_pos)
			_reed_mat.set_shader_parameter("actor_pos", focus_world_pos)
		if _flower_mat != null:
			_flower_mat.set_shader_parameter("player_pos", focus_world_pos)
			_flower_mat.set_shader_parameter("actor_pos", focus_world_pos)
	if _dyn_grass_mm == null:
		return

	var dist_sq: float = near_xz.distance_squared_to(_dyn_grass_last_center)
	if dist_sq > 256.0:
		# Lompatan besar: isi cincin dekat langsung 1x, cincin jauh bertahap asinkron agar bebas hitch CPU
		_start_grass_job(near_xz, true)
		_start_grass_far_job(far_xz, near_xz, not _is_mobile_os_cached)
		return
	var step_thresh: float = 3.2 if is_low else 2.6
	if not _grass_job_active and dist_sq >= step_thresh * step_thresh:
		_start_grass_job(near_xz, false)
	if not is_low and not _grass_far_job_active:
		var far_dist_sq: float = far_xz.distance_squared_to(_dyn_grass_far_last_center)
		if far_dist_sq >= 20.25:
			_start_grass_far_job(far_xz, near_xz, false)


func _spawn_chunk_multimesh(
	node_name: String,
	mesh: Mesh,
	mat: Material,
	xforms: Array,
	colors: Array,
	cast_shadows: bool,
	vis_dist: float
) -> MultiMeshInstance3D:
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
	return mmi


func _dist_point_to_segment_2d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _road_edge_height_factor(wx: float, wz: float, is_ch2: bool) -> float:
	var d_edge: float = 99.0
	if is_ch2:
		d_edge = TerrainBuilder.ch2_trail_perp_dist(wx, wz) - 1.45
		if TerrainBuilder.ch2_biome == 0:
			d_edge = minf(d_edge, TerrainBuilder.ch2_fork_trail_dist(wx, wz) - 1.35)
	elif TerrainBuilder.is_ch3_village and TerrainBuilder.ch3_sub_zone_id > 0:
		d_edge = TerrainBuilder.ch3_sub_trail_dist(wx, wz) - 2.35
	elif TerrainBuilder.is_ch3_village:
		d_edge = TerrainBuilder.ch3_road_dist(wx, wz) - 2.45
	elif TerrainBuilder.active_chapter == 8:
		d_edge = TerrainBuilder.ch2b_trail_perp_dist(wx, wz) - 2.1
	elif TerrainBuilder.active_chapter == 4:
		d_edge = absf(wx) - 3.6
	elif TerrainBuilder.active_chapter == 6:
		d_edge = absf(wx) - 4.2
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
		d_edge = absf(wx - TerrainBuilder.ch1_mountain_trail_x(wz)) - 1.55
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV:
		if wz > -80.0 and wz < 63.0:
			d_edge = absf(wx) - 2.30
		if wx <= -2.0 and wx >= -49.0:
			d_edge = minf(d_edge, absf(wz - TerrainBuilder.ch1_shortcut_z(wx)) - 1.75)
	if d_edge >= 2.1:
		return 1.0
	return lerpf(0.50, 1.0, smoothstep(0.0, 2.0, maxf(d_edge, 0.0)))


func _is_excluded_for_grass(x: float, z: float, is_ch2: bool) -> bool:
	if is_ch2:
		var trail_d: float = TerrainBuilder.ch2_trail_perp_dist(x, z)
		var edge_j2: float = sin(z * 0.52) * 0.22 + cos(z * 1.25) * 0.11
		if TerrainBuilder.ch2_biome == 0:
			if z > -115.0 and z < 60.0 and trail_d < (1.18 + edge_j2):
				return true
			if TerrainBuilder.ch2_fork_trail_dist(x, z) < (1.32 + edge_j2 * 0.8):
				return true
		else:
			if z > -115.0 and z < 86.0 and trail_d < (1.42 + edge_j2):
				return true
			if z > 76.0 and absf(x) < 20.5:
				return true
		if TerrainBuilder.ch2_biome == 2 and z > -50.0 and z < 56.0 and absf(x) < 15.0:
			return true
		if TerrainBuilder.ch2_biome == 3 and z > -45.0 and z < 48.0 and absf(x) < 28.0:
			return true
		if absf(x) > 106.0 or z < -118.0 or z > 122.0:
			return true
	else:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			var mt_d: float = absf(x - TerrainBuilder.ch1_mountain_trail_x(z))
			var edge_jmt: float = sin(z * 0.50) * 0.20 + cos(z * 1.20) * 0.10
			if z > -94.0 and z < 94.0 and mt_d < (1.65 + edge_jmt):
				return true
			if absf(z + 8.0) < 4.5:
				return true
			return absf(x) > 106.0 or absf(z) > 112.0
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS):
			return TerrainBuilder.is_in_kalirejo_building_or_path(x, z, 0.45)
		if TerrainBuilder.is_ch3_village and TerrainBuilder.ch3_sub_zone_id > 0:
			if TerrainBuilder.ch3_sub_trail_dist(x, z) < 2.6:
				return true
			if Vector2(x, z - 62.0).length() < 8.5 or Vector2(x, z + 30.0).length() < 14.5 or Vector2(x + 6.8, z + 24.0).length() < 8.5:
				return true
			if absf(x) < 16.5 and z > -8.0 and z < 48.0:
				return true
			return absf(x) > 58.0 or z < -62.0 or z > 78.0
		if TerrainBuilder.is_ch3_village:
			if TerrainBuilder.ch3_road_dist(x, z) < 2.45:
				return true
			for gp: Vector3 in CH3_GRASS_PADS:
				var dx_g: float = x - gp.x
				var dz_g: float = z - gp.y
				if dx_g * dx_g + dz_g * dz_g < gp.z:
					return true
			return false
		if TerrainBuilder.active_chapter == 8:
			if absf(z) < 21.5:
				return true
			if z > -82.0 and z < 96.0 and TerrainBuilder.ch2b_trail_perp_dist(x, z) < 2.2:
				return true
			if Vector2(x, z - 92.0).length() < 6.5 or Vector2(x, z + 78.0).length() < 7.5:
				return true
			if Vector2(x + 18.0, z - 54.0).length() < 5.5:
				return true
			return false
		if TerrainBuilder.active_chapter == 4 and TerrainBuilder.ch4_sub_zone_id > 0:
			if absf(x) < 10.5 and z > -46.0 and z < 70.0:
				return true
			if Vector2(x, z - 62.0).length() < 9.5 or Vector2(x, z + 31.0).length() < 15.5:
				return true
			return absf(x) > 54.0 or z > 78.0 or z < -54.0
		if TerrainBuilder.active_chapter == 4:
			if absf(x) < 3.6 and z > -84.0 and z < 122.0:
				return true
			if absf(x - 20.0) < 4.8 and z > -24.0 and z < 18.0:
				return true
			if x > -32.0 and x < -15.0 and z > -14.0 and z < 6.0:
				return true
			if Vector2(x + 16.5, z - 36.0).length() < 6.0:
				return true
			if Vector2(x + 11.5, z + 26.0).length() < 5.5:
				return true
			if Vector2(x, z + 72.0).length() < 10.0:
				return true
			return false
		if TerrainBuilder.active_chapter == 5 and TerrainBuilder.ch5_sub_zone_id > 0:
			if absf(x) < 10.5 and z > -46.0 and z < 70.0:
				return true
			if Vector2(x, z - 62.0).length() < 9.5 or Vector2(x, z + 30.0).length() < 16.5 or Vector2(x - 7.5, z + 26.0).length() < 8.5:
				return true
			return absf(x) > 54.0 or z > 78.0 or z < -54.0
		if TerrainBuilder.active_chapter == 5:
			return TerrainBuilder.is_in_kalirejo_building_or_path(x, z, 0.45)
		if TerrainBuilder.active_chapter == 7 and TerrainBuilder.ch7_sub_zone_id > 0:
			if absf(x) < 10.0 and z > -46.0 and z < 70.0:
				return true
			if Vector2(x, z - 62.0).length() < 9.5 or Vector2(x, z + 22.0).length() < 16.5:
				return true
			return absf(x) > 54.0 or z > 78.0 or z < -54.0
		if TerrainBuilder.active_chapter == 7:
			if Vector2(x, z).length() < 34.0:
				return true
			if absf(x) < 5.0 and z > 30.0 and z < 46.0:
				return true
			return absf(x) > 74.0 or absf(z) > 74.0
		if TerrainBuilder.active_chapter == 6 and TerrainBuilder.ch6_sub_zone_id > 0:
			if absf(x) < 10.0 and z > -46.0 and z < 70.0:
				return true
			if Vector2(x, z - 62.0).length() < 9.5 or Vector2(x, z + 30.0).length() < 16.5:
				return true
			return absf(x) > 54.0 or z > 78.0 or z < -54.0
		if TerrainBuilder.active_chapter == 6:
			for pt6g: Vector2 in [Vector2(0.0, 56.0), Vector2(-42.0, 10.0), Vector2(0.0, -8.0), Vector2(42.0, 10.0), Vector2(0.0, -64.0)]:
				if Vector2(x, z).distance_to(pt6g) < 11.5:
					return true
			if absf(x) < 4.2 and z > -66.0 and z < 58.0:
				return true
			return absf(x) > 92.0 or absf(z) > 92.0
		var edge_j: float = sin(z * 0.48) * 0.22 + cos(z * 1.18) * 0.10
		if z > -80.0 and z < 63.0 and absf(x) < (2.28 + edge_j):
			return true
		if absf(x) < 7.8 and absf(z) < 8.6:
			return true
		if absf(z - 52.0) < 5.0:
			return true
		if z > 55.5 and z < 63.0 and absf(x) < 4.0:
			return true
		if z < -74.0 and z > -82.0 and absf(x) < 4.8:
			return true
		if x > 2.2 and x < 10.6 and z > 10.8 and z < 20.8:
			return true
		if x <= -2.0 and x >= -49.0 and absf(z - TerrainBuilder.ch1_shortcut_z(x)) < 1.85:
			return true
	return false


func _is_excluded_for_tree(x: float, z: float, is_ch2: bool) -> bool:
	if is_ch2:
		var trail_d: float = TerrainBuilder.ch2_trail_perp_dist(x, z)
		# Jalur World 2 sengaja sempit & penuh pohon menghimpit kiri-kanan!
		if TerrainBuilder.ch2_biome == 0:
			if z > -115.0 and z < 60.0 and trail_d < 2.1:
				return true
			if TerrainBuilder.ch2_fork_trail_dist(x, z) < 2.45:
				return true
			if Vector2(x, z - 58.0).length() < 4.2:
				return true
		else:
			if z > -115.0 and z < 86.0 and trail_d < 2.35:
				return true
			if z > 75.0 and absf(x) < 21.5:
				return true
		# Area gerbang keluar & spawn selatan
		if z < -104.0 and z > -118.0 and absf(x) < 6.0:
			return true
		# Bioma khusus: Rawa Kabut (koridor rawa terbuka) & Rimba Pembalak (hutan gundul + camp kosong)
		if TerrainBuilder.ch2_biome == 2 and z > -48.0 and z < 58.0 and absf(x) < 16.5:
			return true
		if TerrainBuilder.ch2_biome == 3 and z > -48.0 and z < 56.0 and absf(x) < 34.0:
			return true
		# Ruang kecil bebas pohon tepat di titik objek cerita jalur
		if Vector2(x - (TerrainBuilder.ch2_trail_x(-52.0) + 2.1), z + 52.0).length() < 3.4:
			return true
		if Vector2(x - TerrainBuilder.ch2_trail_x(-10.0), z + 10.0).length() < 4.4:
			return true
		if Vector2(x - (TerrainBuilder.ch2_trail_x(28.0) - 2.3), z - 28.0).length() < 3.2:
			return true
		if Vector2(x - (TerrainBuilder.ch2_trail_x(64.0) + 2.8), z - 64.0).length() < 3.5:
			return true
		if absf(x) > 108.0 or z < -118.0 or z > 124.0:
			return true
	else:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			var mt_td: float = absf(x - TerrainBuilder.ch1_mountain_trail_x(z))
			if z > -94.0 and z < 94.0 and mt_td < 4.25:
				return true
			if absf(z + 8.0) < 10.5 and absf(x - TerrainBuilder.ch1_mountain_trail_x(-8.0)) < 22.0:
				return true
			if Vector2(x - TerrainBuilder.ch1_mountain_trail_x(-87.0), z + 87.0).length() < 5.5:
				return true
			if Vector2(x - TerrainBuilder.ch1_mountain_trail_x(87.0), z - 87.0).length() < 5.5:
				return true
			return absf(x) > 108.0 or absf(z) > 114.0
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS):
			if (z >= 16.5 and z <= 32.5) or (absf(x) <= 80.0 and z >= -56.0 and z <= 202.0):
				return true
			return absf(x) > 125.0 or z < -85.0 or z > 135.0
		if TerrainBuilder.is_ch3_village and TerrainBuilder.ch3_sub_zone_id > 0:
			if TerrainBuilder.ch3_sub_trail_dist(x, z) < 4.2:
				return true
			if Vector2(x, z - 62.0).length() < 11.0 or Vector2(x, z + 31.0).length() < 16.5 or Vector2(x + 6.8, z + 24.0).length() < 10.5:
				return true
			if absf(x) < 19.0 and z > -12.0 and z < 50.0:
				return true
			return absf(x) > 74.0 or z < -72.0 or z > 84.0
		if TerrainBuilder.is_ch3_village:
			if TerrainBuilder.ch3_road_dist(x, z) < 3.6:
				return true
			var t_pads: Array[Vector3] = [
				Vector3(-2.0, 4.0, 12.2), Vector3(-46.0, -12.0, 9.8), Vector3(48.0, -22.0, 9.8),
				Vector3(0.0, -34.0, 7.2), Vector3(-7.5, 60.5, 7.4), Vector3(0.0, 70.0, 9.2), Vector3(0.0, -74.0, 11.2),
				# 16 Rumah Warga Dukuh Sela (radius 8.4m bebas pohon & dahan!)
				Vector3(-20.0, 42.0, 8.4), Vector3(-20.5, 31.2, 8.4), Vector3(-33.5, 39.5, 8.4), Vector3(-34.0, 29.0, 8.4),
				Vector3(22.0, 38.0, 8.4), Vector3(21.5, 27.2, 8.4), Vector3(34.5, 36.5, 8.4), Vector3(34.8, 25.8, 8.4),
				Vector3(-21.5, 16.5, 8.4), Vector3(-34.5, 14.5, 8.4), Vector3(21.8, 15.8, 8.4), Vector3(35.0, 13.5, 8.4),
				Vector3(-20.0, -28.0, 8.4), Vector3(-20.8, -39.0, 8.4), Vector3(21.5, -26.5, 8.4), Vector3(22.0, -37.8, 8.4),
				# 3 Gerbang Sub-Zone Dukuh Sela (Ladang Tembakau, Pemakaman Sendang, Pos Lereng Selatan)
				Vector3(-47.0, 17.5, 9.0), Vector3(45.0, 10.0, 9.0), Vector3(22.0, 49.0, 9.0),
			]
			for tp: Vector3 in t_pads:
				if Vector2(x - tp.x, z - tp.y).length() < tp.z:
					return true
			if absf(x) > 102.0 or z < -102.0 or z > 98.0:
				return true
			return false
		if TerrainBuilder.active_chapter == 8:
			if absf(z) < 23.0:
				return true
			if z > -84.0 and z < 98.0 and TerrainBuilder.ch2b_trail_perp_dist(x, z) < 3.6:
				return true
			if Vector2(x, z - 92.0).length() < 8.5 or Vector2(x, z + 78.0).length() < 10.0:
				return true
			if Vector2(x + 18.0, z - 54.0).length() < 7.0:
				return true
			if Vector2(x - (TerrainBuilder.ch2b_trail_x(46.0) + 6.8), z - 46.0).length() < 6.0:
				return true
			return absf(x) > 96.0 or z > 106.0 or z < -96.0
		if TerrainBuilder.active_chapter == 4 and TerrainBuilder.ch4_sub_zone_id > 0:
			if absf(x) < 12.5 and z > -48.0 and z < 72.0:
				return true
			if Vector2(x, z - 62.0).length() < 12.0 or Vector2(x, z + 31.0).length() < 17.5:
				return true
			return absf(x) > 58.0 or z > 82.0 or z < -58.0
		if TerrainBuilder.active_chapter == 4:
			if absf(x) < 6.0 and z > -84.0 and z < 122.0:
				return true
			if absf(x - 20.0) < 7.5 and z > -26.0 and z < 20.0:
				return true
			if x > -36.0 and x < -14.0 and z > -17.0 and z < 9.0:
				return true
			if Vector2(x + 16.5, z - 36.0).length() < 8.5:
				return true
			if Vector2(x + 11.5, z + 26.0).length() < 8.0:
				return true
			if Vector2(x, z + 72.0).length() < 13.5:
				return true
			if Vector2(x, z - 68.0).length() < 9.5:
				return true
			# 3 Gerbang Sub-Zone Stasiun Loko Tua (Jalur Gerbong, Menara Sinyal, Bengkel Loko)
			for ch4_g: Vector2 in [Vector2(26.5, 4.0), Vector2(-28.5, -20.0), Vector2(-20.5, -44.5)]:
				if Vector2(x, z).distance_to(ch4_g) < 9.5:
					return true
			if absf(x) > 124.0 or z < -118.0 or z > 124.0:
				return true
			return false
		if TerrainBuilder.active_chapter == 5 and TerrainBuilder.ch5_sub_zone_id > 0:
			if absf(x) < 12.5 and z > -48.0 and z < 72.0:
				return true
			if Vector2(x, z - 62.0).length() < 12.0 or Vector2(x, z + 30.0).length() < 18.5 or Vector2(x - 7.5, z + 26.0).length() < 10.5:
				return true
			return absf(x) > 58.0 or z > 82.0 or z < -58.0
		if TerrainBuilder.active_chapter == 5:
			if (z >= 18.0 and z <= 31.0) or (absf(x) < 80.0 and z > -56.0 and z < 202.0):
				return true
			if absf(x) > 125.0 or z < -85.0 or z > 135.0:
				return true
			return false
		if TerrainBuilder.active_chapter == 7 and TerrainBuilder.ch7_sub_zone_id > 0:
			if absf(x) < 12.0 and z > -48.0 and z < 72.0:
				return true
			if Vector2(x, z - 62.0).length() < 12.0 or Vector2(x, z + 22.0).length() < 18.5:
				return true
			return absf(x) > 58.0 or z > 82.0 or z < -58.0
		if TerrainBuilder.active_chapter == 7:
			if Vector2(x, z).length() < 41.0:
				return true
			if absf(x) < 7.0 and z > 30.0 and z < 52.0:
				return true
			return absf(x) > 74.0 or absf(z) > 74.0
		if TerrainBuilder.active_chapter == 6 and TerrainBuilder.ch6_sub_zone_id > 0:
			if absf(x) < 12.0 and z > -48.0 and z < 72.0:
				return true
			if Vector2(x, z - 62.0).length() < 12.0 or Vector2(x, z + 30.0).length() < 18.5:
				return true
			return absf(x) > 58.0 or z > 82.0 or z < -58.0
		if TerrainBuilder.active_chapter == 6:
			for pt6t: Vector2 in [Vector2(0.0, 56.0), Vector2(-42.0, 10.0), Vector2(0.0, -8.0), Vector2(42.0, 10.0), Vector2(0.0, -64.0)]:
				if Vector2(x, z).distance_to(pt6t) < 13.5:
					return true
			# 3 Gerbang Sub-Zone Rawa Paku Bumi (Perkemahan 1996, Dermaga Tenggelam, Sumur Tua)
			for ch6_g: Vector2 in [Vector2(52.0, 22.0), Vector2(-52.0, 22.0), Vector2(34.5, -34.5)]:
				if Vector2(x, z).distance_to(ch6_g) < 11.5:
					return true
			if absf(x) < 5.2 and z > -66.0 and z < 58.0:
				return true
			if z > 7.0 and z < 28.0 and absf(x) < 44.0:
				var expected_z: float = lerpf(24.0, 12.0, clampf(absf(x) / 36.0, 0.0, 1.0))
				if absf(z - expected_z) < 4.5:
					return true
			return absf(x) > 96.0 or absf(z) > 96.0
		if z > -80.0 and z < 63.0 and absf(x) < 3.1:
			return true
		if absf(x) < 9.6 and absf(z) < 10.6:
			return true
		if absf(z - 52.0) < 6.6:
			return true
		if z > 55.0 and z < 63.5 and absf(x) < 5.5:
			return true
		if z < -72.0 and z > -84.0 and absf(x) < 6.5:
			return true
		if _dist_point_to_segment_2d(Vector2(x, z), Vector2(6.4, 15.8), Vector2(-0.3, 1.2)) < 3.8:
			return true
		if x <= -2.0 and x >= -49.5 and absf(z - TerrainBuilder.ch1_shortcut_z(x)) < 3.8:
			return true
		if Vector2(x + 46.0, z - TerrainBuilder.ch1_shortcut_z(-46.0)).length() < 5.5:
			return true
		# Bebaskan pohon dari semua titik kayu tumbang tebang Bab 1 (halaman, patroli, & susulan Hari 3/4)
		for log_pt: Vector2 in [
			Vector2(-3.8, 12.5), Vector2(4.6, 16.0), Vector2(-6.5, -1.5), Vector2(6.8, 7.2), Vector2(-4.4, -10.5), Vector2(3.8, -11.5),
			Vector2(-15.5, 19.5), Vector2(16.5, 8.5), Vector2(-18.0, -24.0), Vector2(14.0, -14.5), Vector2(-12.5, 4.5),
			Vector2(-5.2, 22.0), Vector2(5.8, 25.5), Vector2(-2.2, 27.0), Vector2(-9.5, -18.0), Vector2(9.2, -21.0), Vector2(0.5, -24.5),
		]:
			if Vector2(x - log_pt.x, z - log_pt.y).length() < 2.85:
				return true
	return false


func _spawn_foraging_items(rng: RandomNumberGenerator, is_ch2: bool) -> void:
	if not is_ch2 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV:
		return
	var items_catalog: Array[Dictionary] = [
		{"id": "berry", "label": "Berry Hutan", "color": Color(0.62, 0.11, 0.19)},
		{"id": "mushroom", "label": "Jamur Liar", "color": Color(0.76, 0.62, 0.42)},
		{"id": "herb", "label": "Herbal Hutan", "color": Color(0.20, 0.54, 0.23)},
		{"id": "honey", "label": "Madu Liar", "color": Color(0.84, 0.58, 0.12)},
		{"id": "bamboo_water", "label": "Air Bambu", "color": Color(0.28, 0.54, 0.28)},
		{"id": "resin", "label": "Getah Pinus", "color": Color(0.72, 0.40, 0.14)},
	]

	var bark_tex: Texture2D = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D if ResourceLoader.exists("res://assets/textures/mossy_bark.png") else null
	var leaf_mat: StandardMaterial3D = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.14, 0.28, 0.12)
	leaf_mat.roughness = 0.96
	leaf_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if bark_tex != null:
		leaf_mat.albedo_texture = bark_tex

	var count: int = 26 if not is_ch2 else 22
	var spawned: int = 0
	var attempts: int = 0
	while spawned < count and attempts < count * 5:
		attempts += 1
		var entry: Dictionary = items_catalog[spawned % items_catalog.size()]
		var side: float = -1.0 if (spawned % 2 == 0) else 1.0
		var wz: float = rng.randf_range(-68.0, 44.0) if not is_ch2 else rng.randf_range(-96.0, 68.0)
		var base_x: float = TerrainBuilder.ch2_trail_x(wz) if is_ch2 else 0.0
		var wx: float = base_x + side * rng.randf_range(3.2, 22.0 if not is_ch2 else 14.0)

		# Jangan pernah spawn buah di jalur, halaman pos, atau koridor kamera cutscene Main Menu!
		if _is_excluded_for_grass(wx, wz, is_ch2):
			continue
		if not is_ch2:
			if absf(wx) < 10.5 and absf(wz) < 11.5:
				continue
			if _dist_point_to_segment_2d(Vector2(wx, wz), Vector2(6.4, 15.8), Vector2(-0.3, 1.2)) < 9.5:
				continue

		var wy: float = TerrainBuilder.height_at(wx, wz, is_ch2)

		var pickup: Interactable = Interactable.new()
		pickup.name = "Forage_%s_%d" % [str(entry["id"]), spawned]
		pickup.prompt_label = "Ambil %s" % str(entry["label"])
		pickup.consumable_id = str(entry["id"])
		pickup.consumable_label = str(entry["label"])
		pickup.one_shot = true
		pickup.disappear_on_use = true
		pickup.interact_radius = 3.2
		# Menapak tepat di permukaan tanah (y = wy, TIDAK melayang!)
		pickup.position = Vector3(wx, wy, wz)

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = entry["color"] as Color
		mat.emission_enabled = true
		mat.emission = (entry["color"] as Color) * 0.16
		mat.roughness = 0.72
		if bark_tex != null:
			mat.albedo_texture = bark_tex

		# Alas semak/tanah kecil tertanam di permukaan agar buah selalu terlihat tumbuh dari tanah
		var base_mi: MeshInstance3D = MeshInstance3D.new()
		var base_cyl: CylinderMesh = CylinderMesh.new()
		base_cyl.top_radius = 0.24
		base_cyl.bottom_radius = 0.30
		base_cyl.height = 0.14
		base_cyl.radial_segments = 8
		base_mi.mesh = base_cyl
		base_mi.position = Vector3(0.0, 0.01, 0.0)
		base_mi.material_override = leaf_mat
		pickup.add_child(base_mi)

		var item_glb_map: Dictionary = {
			"berry": "res://assets/models/items/item_berry_cluster.glb",
			"mushroom": "res://assets/models/items/item_mushroom_cluster.glb",
			"herb": "res://assets/models/items/item_herb_bundle.glb",
			"honey": "res://assets/models/items/item_honeycomb.glb",
			"bamboo_water": "res://assets/models/items/item_bamboo_canteen.glb",
			"resin": "res://assets/models/items/item_pine_resin.glb",
		}
		var glb_res_path: String = str(item_glb_map.get(str(entry["id"]), ""))
		var spawned_glb: bool = false
		if not glb_res_path.is_empty() and ResourceLoader.exists(glb_res_path):
			var packed_f: PackedScene = ResourceLoader.load(glb_res_path) as PackedScene
			if packed_f != null:
				var f_node: Node3D = packed_f.instantiate() as Node3D
				if f_node != null:
					f_node.position = Vector3(0.0, 0.06, 0.0)
					f_node.rotation.y = rng.randf_range(0.0, TAU)
					f_node.scale = Vector3.ONE * 1.35
					pickup.add_child(f_node)
					spawned_glb = true
		if not spawned_glb:
			for j: int in range(3):
				var ox: float = cos(float(j) * 2.1) * 0.13
				var oz: float = sin(float(j) * 2.1) * 0.13
				var local_ground_y: float = TerrainBuilder.height_at(wx + ox, wz + oz, is_ch2) - wy
				var mi: MeshInstance3D = MeshInstance3D.new()
				var mesh: SphereMesh = SphereMesh.new()
				mesh.radius = 0.095 + float(j == 0) * 0.025
				mesh.height = 0.18 + float(j == 0) * 0.04
				mesh.radial_segments = 8
				mesh.rings = 4
				mi.mesh = mesh
				mi.position = Vector3(ox, local_ground_y + 0.075, oz)
				mi.material_override = mat
				pickup.add_child(mi)

		var cs: CollisionShape3D = CollisionShape3D.new()
		var sphere: SphereShape3D = SphereShape3D.new()
		sphere.radius = 0.48
		cs.shape = sphere
		cs.position = Vector3(0.0, 0.18, 0.0)
		pickup.add_child(cs)
		add_child(pickup)
		spawned += 1


# ==============================================================================
# LOADER 6 ARKETIPE POHON PRE-BAKED COSMO_TREE_GEN (100% AMAN ANDROID APK)
# ==============================================================================

func _build_cosmo_tree_archetypes() -> void:
	var canopy_mat_map: Array = [
		_pine_canopy_mat,
		_tropical_canopy_mat,
		_olive_canopy_mat,
		_tropical_canopy_mat,
		_pine_canopy_mat,
		null,
	]
	for idx: int in range(ARCHETYPE_COUNT):
		var t_path: String = "res://assets/models/trees/tree_arch_%d_trunk.res" % idx
		var c_path: String = "res://assets/models/trees/tree_arch_%d_canopy.res" % idx
		var trunk_m: ArrayMesh = ResourceLoader.load(t_path) as ArrayMesh if ResourceLoader.exists(t_path) else null
		var canopy_m: ArrayMesh = ResourceLoader.load(c_path) as ArrayMesh if ResourceLoader.exists(c_path) else null
		_trunk_meshes.append(trunk_m)
		_canopy_meshes.append(canopy_m)
		_canopy_mats.append(canopy_mat_map[idx])


func _build_crossed_card_mesh(quad_count: int, half_w: float, height: float, top_flare: float, base_offset: float = 0.0) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: int in range(quad_count):
		var ang: float = float(q) * (PI / float(quad_count)) + 0.28 + float(q % 2) * 0.14
		var right: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var fwd: Vector3 = Vector3(-right.z, 0.0, right.x)
		var sign_f: float = 1.0 if (q % 2 == 0) else -1.0
		var base_shift: Vector3 = fwd * (base_offset * sign_f)
		var flare: Vector3 = fwd * (top_flare * sign_f)
		var b0: Vector3 = base_shift - right * half_w + Vector3(0.0, -0.025, 0.0)
		var b1: Vector3 = base_shift + right * half_w + Vector3(0.0, -0.025, 0.0)
		var t0: Vector3 = base_shift - right * half_w + Vector3(0.0, height, 0.0) + flare
		var t1: Vector3 = base_shift + right * half_w + Vector3(0.0, height, 0.0) + flare
		var n: Vector3 = Vector3(0.0, 1.0, 0.0)
		# UV.y = 1.0 di bawah (akar), 0.0 di atas (pucuk) sesuai orientasi PNG standar
		_add_tri(st, b0, b1, t1, Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), n)
		_add_tri(st, b0, t1, t0, Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), n)
	return st.commit()


func _build_grass_clump_mesh() -> ArrayMesh:
	# 3 crossed tropical grass alpha-cards (6 tris/rumpun): siluet 360 derajat rimbun & tajam tanpa tampak pipih dari sudut manapun!
	return _build_crossed_card_mesh(3, 0.54, 0.48, 0.15, 0.03)


func _build_grass_far_lod_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Far LOD opaque zero-discard (4 tris/rumpun): pulihkan Early-Z Adreno agar HP tetap adem!
	for idx: int in range(4):
		var ang: float = float(idx) * (PI * 0.5) + 0.35 + float(idx % 2) * 0.22
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var perp: Vector3 = Vector3(-dir.z, 0.0, dir.x)
		var offset: Vector3 = dir * 0.16
		var half_w: float = 0.135
		var height: float = 0.26 + float(idx % 2) * 0.07
		var bend: Vector3 = dir * 0.22
		var b0: Vector3 = offset - perp * half_w
		var b1: Vector3 = offset + perp * half_w
		var tip: Vector3 = offset + Vector3(0.0, height, 0.0) + bend
		var n: Vector3 = Vector3(dir.x * 0.10, 0.995, dir.z * 0.10).normalized()
		_add_tri(st, b0, b1, tip, Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.5, 1.0), n)
	return st.commit()


func _build_fern_cluster_mesh() -> ArrayMesh:
	# Understory rendah berdaun lembut (2 kartu miring halus = 4 tris, hilangkan bentuk segitiga poligon tajam!)
	return _build_crossed_card_mesh(2, 0.58, 0.52, 0.20, 0.04)


func _build_shrub_cluster_mesh() -> ArrayMesh:
	# 3 crossed alpha-cards semak perdu berdaun lebar (6 tris/semak)
	return _build_crossed_card_mesh(3, 0.66, 1.05, 0.22)


func _build_tall_reed_mesh() -> ArrayMesh:
	# 3 crossed alpha-cards ilalang tinggi melengkung (6 tris/rumpun)
	return _build_crossed_card_mesh(2, 0.52, 0.88, 0.14)


func _build_wildflower_cluster_mesh() -> ArrayMesh:
	# 3 crossed alpha-cards bunga liar hutan putih krem & ungu pucat (6 tris/rumpun)
	return _build_crossed_card_mesh(2, 0.64, 0.64, 0.14)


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


func _is_dense_fog_chapter() -> bool:
	var ch: GameManager.ChapterId = GameManager.current_chapter
	return _current_is_ch2 or ch == GameManager.ChapterId.CHAPTER_2 or ch == GameManager.ChapterId.CHAPTER_3 or ch == GameManager.ChapterId.CHAPTER_6 or ch == GameManager.ChapterId.CHAPTER_7


func apply_graphics_settings() -> void:
	var is_low: bool = GameManager.gfx_low_fx
	var is_mobile: bool = GameManager.quality_low
	var is_mob_os: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var req_dist: float = clampf(GameManager.gfx_grass_distance, 8.0, 22.0)
	var new_radius: float = minf(req_dist, 16.0) if not is_low else req_dist
	var new_cell: float = 0.90 if is_low else (0.72 if is_mobile else (0.64 if is_mob_os else 0.56))
	var need_grass_realloc: bool = (absf(new_radius - _dyn_grass_radius) > 0.1 or absf(new_cell - _dyn_grass_cell) > 0.01)
	_dyn_grass_radius = new_radius
	_dyn_grass_cell = new_cell
	if need_grass_realloc and _dyn_grass_mm != null:
		var max_cells_side: int = int(ceilf((_dyn_grass_radius * 2.0) / _dyn_grass_cell)) + 2
		var capacity: int = max_cells_side * max_cells_side
		if _dyn_grass_mm.instance_count != capacity:
			_dyn_grass_mm.instance_count = capacity
			_dyn_grass_mm.visible_instance_count = 0
			_grass_work_buf.resize(capacity * 16)
			_grass_job_active = false

	var new_far_inner: float = maxf(_dyn_grass_radius - 2.2, 6.0)
	var new_far_radius: float = _dyn_grass_radius + (12.0 if is_mobile else 14.0)
	var new_far_cell: float = 1.15 if is_mobile else 1.05
	var need_far_realloc: bool = (absf(new_far_radius - _dyn_grass_far_radius) > 0.1 or absf(new_far_cell - _dyn_grass_far_cell) > 0.01)
	_dyn_grass_far_inner = new_far_inner
	_dyn_grass_far_radius = new_far_radius
	_dyn_grass_far_cell = new_far_cell
	if _dyn_grass_far_mmi != null and is_instance_valid(_dyn_grass_far_mmi):
		_dyn_grass_far_mmi.visible = not is_low
	if need_far_realloc and _dyn_grass_far_mm != null:
		var far_cells_side: int = int(ceilf((_dyn_grass_far_radius * 2.0) / _dyn_grass_far_cell)) + 2
		var far_cap: int = far_cells_side * far_cells_side
		if _dyn_grass_far_mm.instance_count != far_cap:
			_dyn_grass_far_mm.instance_count = far_cap
			_dyn_grass_far_mm.visible_instance_count = 0
			_grass_far_work_buf.resize(far_cap * 16)
			_grass_far_job_active = false

	var want_grass_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_opaque_low.gdshader" if is_low else "res://shaders/wind_grass_opaque.gdshader") as Shader
	var want_card_shader: Shader = ResourceLoader.load("res://shaders/wind_grass_card_low.gdshader" if is_low else "res://shaders/wind_grass_card.gdshader") as Shader
	if _grass_mat != null:
		if want_card_shader != null and _grass_mat.shader != want_card_shader:
			_grass_mat.shader = want_card_shader
		_grass_mat.set_shader_parameter("low_quality", is_low)
		_grass_mat.set_shader_parameter("fade_start", maxf(6.5, _dyn_grass_radius - 2.4))
		_grass_mat.set_shader_parameter("fade_end", _dyn_grass_radius - 0.2)
		_grass_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _grass_far_mat != null:
		if want_grass_shader != null and _grass_far_mat.shader != want_grass_shader:
			_grass_far_mat.shader = want_grass_shader
		_grass_far_mat.set_shader_parameter("low_quality", is_low)
		_grass_far_mat.set_shader_parameter("fade_start", maxf(10.0, _dyn_grass_far_radius - 3.8))
		_grass_far_mat.set_shader_parameter("fade_end", _dyn_grass_far_radius - 0.3)
		_grass_far_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _fern_mat != null:
		if want_card_shader != null and _fern_mat.shader != want_card_shader:
			_fern_mat.shader = want_card_shader
		_fern_mat.set_shader_parameter("low_quality", is_low)
		_fern_mat.set_shader_parameter("fade_start", 18.0 if is_low else (32.0 if is_mobile else 38.0))
		_fern_mat.set_shader_parameter("fade_end", 22.5 if is_low else (37.0 if is_mobile else 43.0))
		_fern_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _shrub_mat != null:
		if want_card_shader != null and _shrub_mat.shader != want_card_shader:
			_shrub_mat.shader = want_card_shader
		_shrub_mat.set_shader_parameter("low_quality", is_low)
		_shrub_mat.set_shader_parameter("fade_start", 18.0 if is_low else (32.0 if is_mobile else 38.0))
		_shrub_mat.set_shader_parameter("fade_end", 22.5 if is_low else (37.0 if is_mobile else 43.0))
		_shrub_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _reed_mat != null:
		if want_card_shader != null and _reed_mat.shader != want_card_shader:
			_reed_mat.shader = want_card_shader
		_reed_mat.set_shader_parameter("low_quality", is_low)
		_reed_mat.set_shader_parameter("fade_start", 17.0 if is_low else (30.0 if is_mobile else 36.0))
		_reed_mat.set_shader_parameter("fade_end", 21.5 if is_low else (35.0 if is_mobile else 41.0))
		_reed_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _flower_mat != null:
		if want_card_shader != null and _flower_mat.shader != want_card_shader:
			_flower_mat.shader = want_card_shader
		_flower_mat.set_shader_parameter("low_quality", is_low)
		_flower_mat.set_shader_parameter("fade_start", 15.0 if is_low else (26.0 if is_mobile else 32.0))
		_flower_mat.set_shader_parameter("fade_end", 19.0 if is_low else (31.0 if is_mobile else 37.0))
		_flower_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.42)
	if _trunk_mat != null:
		_trunk_mat.normal_enabled = (not is_low) and (_trunk_mat.normal_texture != null)
	if _rock_mat != null:
		_rock_mat.normal_enabled = (not is_low) and (_rock_mat.normal_texture != null)
	var want_leaves_shader: Shader = ResourceLoader.load("res://shaders/cosmo_leaves_low.gdshader" if is_low else "res://shaders/cosmo_leaves.gdshader") as Shader
	for c_mat: ShaderMaterial in [_pine_canopy_mat, _tropical_canopy_mat, _olive_canopy_mat]:
		if c_mat != null:
			if want_leaves_shader != null and c_mat.shader != want_leaves_shader:
				c_mat.shader = want_leaves_shader
			c_mat.set_shader_parameter("low_quality", is_low)
			c_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if (is_low or not _cloud_shadows_active) else 0.38)

	var tree_vis_dist: float = 48.0 if is_low else (76.0 if is_mobile else (88.0 if is_mob_os else TREE_VISIBILITY_DIST))
	var under_vis_dist: float = 22.0 if is_low else (36.0 if is_mobile else (42.0 if is_mob_os else FERN_VISIBILITY_DIST))
	if (is_mob_os or is_mobile) and _is_dense_fog_chapter():
		tree_vis_dist = minf(tree_vis_dist, 64.0)
		under_vis_dist = minf(under_vis_dist, 34.0)
	var cast_tree_shadows: bool = GameManager.gfx_shadows_enabled and not is_low
	var cast_canopy_shadows: bool = cast_tree_shadows and not is_mobile and not is_mob_os
	for mmi: MultiMeshInstance3D in _tree_chunks:
		if is_instance_valid(mmi):
			mmi.visibility_range_end = tree_vis_dist
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_tree_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mmi: MultiMeshInstance3D in _canopy_chunks:
		if is_instance_valid(mmi):
			mmi.visibility_range_end = tree_vis_dist
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_canopy_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mmi: MultiMeshInstance3D in _understory_chunks:
		if is_instance_valid(mmi):
			mmi.visibility_range_end = under_vis_dist
	_grass_job_active = false
	_grass_far_job_active = false
	_dyn_grass_last_center = Vector2(99999.0, 99999.0)
	_dyn_grass_far_last_center = Vector2(99999.0, 99999.0)


func set_cloud_shadow_enabled(enabled: bool) -> void:
	if _cloud_shadows_active == enabled:
		return
	_cloud_shadows_active = enabled
	var is_low: bool = GameManager.gfx_low_fx
	var grass_cs: float = 0.0 if (is_low or not enabled) else 0.42
	var canopy_cs: float = 0.0 if (is_low or not enabled) else 0.38
	if _grass_mat != null:
		_grass_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	if _grass_far_mat != null:
		_grass_far_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	if _fern_mat != null:
		_fern_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	if _shrub_mat != null:
		_shrub_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	if _reed_mat != null:
		_reed_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	if _flower_mat != null:
		_flower_mat.set_shader_parameter("cloud_shadow_strength", grass_cs)
	for c_mat: ShaderMaterial in [_pine_canopy_mat, _tropical_canopy_mat, _olive_canopy_mat]:
		if c_mat != null:
			c_mat.set_shader_parameter("cloud_shadow_strength", canopy_cs)
