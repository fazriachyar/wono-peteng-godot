extends Node3D

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var menu_camera: Camera3D = $MenuCamera
@onready var player: PlayerController = $Player
@onready var world_root: Node3D = $WorldRoot
@onready var forest_spawner: ForestSpawner = $ForestSpawner
@onready var mobile_hud: Control = $HudLayer/MobileHud

var _sky_mat: ShaderMaterial = null
var _post_fx_layer: CanvasLayer = null
var _post_fx_mat: ShaderMaterial = null
var _last_night_render_opt: int = -1
var _house_lights: Array[OmniLight3D] = []
var _ch3_lanterns: Array[OmniLight3D] = []
var _day2_mud_group: Node3D = null
var _day2_plog_group: Node3D = null
var _ch1_extra_log_group: Node3D = null
var _ch1_forage_group: Node3D = null
var _day3_road_group: Node3D = null
var _rain_particles: GPUParticles3D = null
var _forest_dust_particles: GPUParticles3D = null
var _forest_leaf_particles: GPUParticles3D = null
var _rain_mat: ShaderMaterial = null
var _impact_spark_mesh_entity: BoxMesh = null
var _impact_spark_mesh_env: BoxMesh = null
var _impact_mist_mesh: BoxMesh = null
var _gles3_prewarmed: bool = false
var _rain_active: bool = false
var _road_puddles_mm: MultiMeshInstance3D = null
var _road_puddle_mat: ShaderMaterial = null
var _post_rain_wetness: float = 0.0
var _lightning_timer: float = 9.0
var _lightning_flash: float = 0.0
var _menu_diorama: Dictionary = {}
var _menu_lightning_timer: float = 4.2
var _menu_lightning_phase: int = 0
var _menu_lightning_phase_t: float = 0.0
var _menu_lightning_flash: float = 0.0
var _menu_lightning_double: bool = true
var _menu_thunder_delay: float = -1.0
var _menu_thunder_close: bool = true
var _menu_gate_transition_active: bool = false
var _menu_gate_transition_t: float = 0.0
var _menu_gate_transition_cb: Callable = Callable()
var _menu_gate_transition_fired: bool = false
var _story_bima: Node3D = null
var _story_bima_anim: AnimationPlayer = null
var _ch3_npcs: Dictionary = {}
var _ch4_refs: Dictionary = {}
var _ch4_lorry_tween: Tween = null
var _ch4_chase: Ch4ChaseController = null
var _ch4_chase_starting: bool = false
var _title_card: TitleCardHelper = null
var _last_presented_chapter: int = -1
var _pending_cutscene_after_title_card: String = ""
var _ch1_anomaly_day_done: int = -1
var _ch1_anomaly_wait: float = 0.0
var _ch1_anomaly_flicker: float = 0.0
var _ambient_micro_timer: float = 34.0
var _ambient_micro_last_idx: int = -1
var _cs_monster_node: Node3D = null
var _cs_monster_anim: AnimationPlayer = null
var _cs_extra_actors: Array[Node3D] = []
var _ch4_last_evaded: int = 0
var _ch4_last_total: int = 15
var _ch5_refs: Dictionary = {}
var _ch5_ent_target: Vector3 = Vector3(0.0, 0.0, -28.0)
var _ch5_ent_wait: float = 0.0
var _ch5_ent_anim_name: String = "mutant_idle"
var _ch5_ent_attack_cd: float = 0.0
var _ch5_rampage_played: bool = false
var _ch5_blackout_sfx_timer: float = 0.0
var _ch6_refs: Dictionary = {}
var _ch6_pursuit_triggered: bool = false
var _ch7_refs: Dictionary = {}
var _ch2b_refs: Dictionary = {}
var _ch2b_sway_time: float = 0.0
var _ch2b_creak_timer: float = 0.0
var _ch2b_wind_boosted: bool = false
var _ch2b_bridge_enter_voiced: bool = false
var _ch2b_bridge_mid_voiced: bool = false
var _ch2b_gapura_voiced: bool = false
var _ch2b_cave_emerge_played: bool = false
var _ch2b_entering_ch3: bool = false
var _day2_supply_delay_timer: float = -1.0
var _ch2_fork_visits: int = 0
var _ch2_in_fork_zone: bool = false
var _ch1_hendra: Dictionary = {}
var _ch1_sub_npcs: Dictionary = {}
var _day4_companion_anim_state: Dictionary = {}
var _day4_last_player_pos: Vector3 = Vector3.ZERO
var _day4_walk_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
var _day4_banter_played: Dictionary = {}
var _day4_offroute_cd: float = 0.0
var _day4_offroute_toggle: int = 0
var _day4_min_obj_dist: float = 9999.0
var _day4_last_obj_id: String = ""
var _ch1_transit_bus: Node3D = null
var _genset_obj: Node3D = null
var _fuel_obj: Interactable = null
var _patok_claw_groups: Array[Node3D] = []
var _wait_start_hour: float = 13.0
var _wait_target_hour: float = 18.25
var _wait_ambient_switched: bool = false
var _last_synced_day: int = -1
var _cave_hit_cooldown: float = 0.0
var _cave_entered_notified: bool = false
var _cave_noise_meter: float = 0.0
var _night_stalker: Node3D = null
var _night_stalker_anim: AnimationPlayer = null
var _night_stalker_light: OmniLight3D = null
var _jumpscare_lock_timer: float = 0.0
var _jumpscare_anim_toggle: bool = false
var _jumpscare_elapsed: float = 0.0
var _jumpscare_total: float = 0.92
var _jumpscare_side: float = 1.0
var _jumpscare_blackout_done: bool = false
var _player_default_fov: float = 72.0
var _night_grass_timer: float = 0.0
var _night_grass_jumpscare_timer: float = 0.0
var _night_grass_cooldown: float = 0.0
var _night_grass_warned: bool = false
var _menu_time: float = 0.0
var _is_mobile_platform: bool = OS.has_feature("android") or OS.has_feature("mobile")
var _ambient_scare_timer: float = 28.0
var _fork_trigger_cooldown: float = 0.0

# Mekanik Event Kabut & Langit Tiba-Tiba Gelap Total di Hutan Larangan (wajib diam & matikan senter!)
var _blackout_state: int = 0
var _ch2_dark_fog_cs_played: bool = false
var _ch2_monsters: Array[Dictionary] = []
var _ch2_next_fog_monster_uid: int = 1
var _ch2_cs_target_monster: Node3D = null
var _ch2_cs_target_anim: AnimationPlayer = null
var _ch2_cs_target_light: OmniLight3D = null

# Sistem Quick Dodge QTE acak di seluruh layar sentuh saat musuh menyerang
var _dodge_qte_active: bool = false
var _dodge_qte_timer: float = 0.0
var _dodge_qte_damage: float = 0.0
var _dodge_qte_source: String = ""
var _dodge_qte_attacker_pos: Vector3 = Vector3.ZERO
var _dodge_qte_attacker_kind: String = ""
var _dodge_qte_attacker_ref: Variant = null
var _dodge_qte_last_pos: Vector2 = Vector2(0.5, 0.44)
var _ch2_red_eyes_root: Node3D = null
var _cs_ghost_darma: Node3D = null
var _cs_ghost_darma_mats: Array[BaseMaterial3D] = []
var _cs_ch4_bima_anim: AnimationPlayer = null
var _ch3_sari_orig_pos: Vector3 = Vector3.ZERO
var _ch3_sari_orig_rot_y: float = 0.0 # 0=idle, 1=warning, 2=active, 3=recovering
var _blackout_timer: float = 24.0
var _blackout_factor: float = 0.0
var _blackout_violation: float = 0.0
var _flow_last_obj_id: String = ""
var _flow_stagnant_timer: float = 0.0
var _ch2_rain_fade_voiced: bool = false
var _sky_update_accum: float = 1.0
var _atmo_update_accum: float = 1.0
var _last_pfx_day: float = -1.0
var _last_pfx_vig: float = -1.0
var _last_pfx_ten: float = -1.0
var _last_sun_dir: Vector3 = Vector3.ZERO
var _last_rain_intensity: float = 0.0
var _last_rain_amb_db: float = -999.0
var _last_rain_ratio: float = -1.0
var _last_rain_flash: float = -1.0
var _last_puddle_wet: float = -1.0
var _last_puddle_rain: float = -1.0
var _last_puddle_flash: float = -1.0
var _surface_wetness: float = 0.0
var _last_wet_in_menu: bool = true
var _npc_update_accum: float = 0.0
var _phantom_update_accum: float = 0.0
var _benchmark_runner: BenchmarkRunner = null

# State Cutscene Cinematic Awal (Bima turun dari bus) & Cutscene Cerita GTA-Style
var _intro_active: bool = false
var _intro_time: float = 0.0
var _intro_stage: int = 0
var _intro_bus: Node3D = null
var _intro_bima: Node3D = null
var _intro_bima_anim: AnimationPlayer = null

var _story_cs_active: bool = false
var _story_cs_id: String = ""
var _cs_deferred_hide_item: Interactable = null
var _story_cs_time: float = 0.0
var _story_cs_duration: float = 5.0
var _story_cs_voice_played: bool = false
var _story_cs_beat: int = 0
var _sleep_waiting_title_card: bool = false
var _sleep_card_shown: bool = false
var _sleep_target_hour: float = -1.0
var _story_cs_cam_start: Vector3 = Vector3.ZERO
var _story_cs_cam_end: Vector3 = Vector3.ZERO
var _story_cs_look_start: Vector3 = Vector3.ZERO
var _story_cs_look_end: Vector3 = Vector3.ZERO
var _hendra_choice_branch: String = ""
var _hendra_phase_time: float = 0.0
var _hendra_sub_stage: int = 0
var _hendra_walk_start: Vector3 = Vector3.ZERO


func _ready() -> void:
	menu_camera.near = 0.15
	menu_camera.far = 195.0
	sun_light.shadow_enabled = true
	sun_light.shadow_bias = 0.025
	sun_light.shadow_normal_bias = 0.65
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if GameManager.quality_low else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun_light.directional_shadow_max_distance = 62.0

	_setup_dynamic_sky()
	_setup_cinematic_post_fx()
	_setup_rain_particles()
	_setup_forest_atmosphere_particles()
	call_deferred("_prewarm_gles3_shaders")

	GameManager.register_runtime_capture(Callable(self, "_capture_runtime_save_state"))
	GameManager.state_changed.connect(_on_state_changed)
	GameManager.chapter_changed.connect(_on_chapter_changed)
	GameManager.forest_zone_changed.connect(_on_forest_zone_changed)
	GameManager.ch1_sub_zone_changed.connect(_on_ch1_sub_zone_changed)
	GameManager.ch3_sub_zone_changed.connect(_on_ch3_sub_zone_changed)
	GameManager.ch4_sub_zone_changed.connect(_on_ch4_sub_zone_changed)
	GameManager.ch5_sub_zone_changed.connect(_on_ch5_sub_zone_changed)
	GameManager.ch6_sub_zone_changed.connect(_on_ch6_sub_zone_changed)
	GameManager.ch7_sub_zone_changed.connect(_on_ch7_sub_zone_changed)
	GameManager.cutscene_requested.connect(_on_cutscene_requested)
	GameManager.distraction_stone_thrown.connect(_on_distraction_stone_thrown)
	QuestManager.quest_updated.connect(_sync_ch1_day_props)
	QuestManager.ch7_boss_attacked.connect(_on_ch7_boss_attacked)
	QuestManager.handgun_fired.connect(_on_ch7_handgun_fired)
	QuestManager.ch7_stalker_attacked.connect(_on_ch7_stalker_attacked)
	QuestManager.ch2_monster_attacked.connect(_on_ch2_monster_attacked)
	GameManager.graphics_settings_changed.connect(_apply_graphics_settings)
	if get_viewport() != null:
		get_viewport().use_occlusion_culling = true
	_apply_graphics_settings()
	GameManager.time_changed.connect(_on_day_or_time_changed)

	if mobile_hud.has_method("bind_player"):
		mobile_hud.call("bind_player", player)
	if mobile_hud.has_signal("cutscene_skip_requested"):
		mobile_hud.connect("cutscene_skip_requested", _on_skip_any_cutscene)
	if mobile_hud.has_signal("cutscene_choice_selected"):
		mobile_hud.connect("cutscene_choice_selected", _on_cutscene_choice_selected)
	if mobile_hud.has_signal("qte_tapped"):
		mobile_hud.connect("qte_tapped", _on_qte_tapped)
	if mobile_hud.has_signal("runner_action"):
		mobile_hud.connect("runner_action", _on_ch4_runner_action)
	if mobile_hud.has_signal("game_over_retry_requested"):
		mobile_hud.connect("game_over_retry_requested", _on_game_over_retry)
	if mobile_hud.has_signal("benchmark_requested"):
		mobile_hud.connect("benchmark_requested", _on_benchmark_requested)
	if mobile_hud.has_signal("menu_start_transition_requested"):
		mobile_hud.connect("menu_start_transition_requested", _on_menu_gate_transition_requested)
	_ensure_menu_diorama()
	_benchmark_runner = BenchmarkRunner.new()
	_benchmark_runner.name = "BenchmarkRunner"
	_benchmark_runner.setup(self)
	add_child(_benchmark_runner)
	_title_card = TitleCardHelper.new()
	_title_card.name = "TitleCardHelper"
	add_child(_title_card)

	_ch4_chase = Ch4ChaseController.new()
	_ch4_chase.name = "Ch4ChaseController"
	add_child(_ch4_chase)
	_ch4_chase.phase_changed.connect(_on_ch4_phase_changed)
	_ch4_chase.qte_requested.connect(_on_ch4_qte_requested)
	_ch4_chase.qte_ended.connect(_on_ch4_qte_ended)
	_ch4_chase.chase_finished.connect(_on_ch4_chase_finished)
	_ch4_chase.chase_failed.connect(_on_ch4_chase_failed)
	_ch4_chase.runner_hud_updated.connect(_on_ch4_runner_hud_updated)
	QuestManager.subzone_barricade_triggered.connect(_on_subzone_barricade_triggered)
	QuestManager.subzone_escape_triggered.connect(_on_subzone_escape_triggered)

	_rebuild_world(GameManager.ChapterId.CHAPTER_1)
	_on_state_changed(GameManager.state)
	AudioManager.play_music("res://assets/audio/music/music_main_menu.ogg", -15.0)
	AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", -11.0)


func _setup_dynamic_sky() -> void:
	var env: Environment = world_env.environment
	if env == null:
		return
	var sky_shader: Shader = ResourceLoader.load("res://shaders/realistic_sky.gdshader") as Shader
	if sky_shader == null:
		return
	_sky_mat = ShaderMaterial.new()
	_sky_mat.shader = sky_shader
	if ResourceLoader.exists("res://assets/textures/sky_clouds.png"):
		_sky_mat.set_shader_parameter("cloud_texture", ResourceLoader.load("res://assets/textures/sky_clouds.png"))
	_sky_mat.set_shader_parameter("cloud_coverage", 0.56)
	_sky_mat.set_shader_parameter("cloud_speed", 0.0055)

	var sky: Sky = Sky.new()
	sky.sky_material = _sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.78
	var is_vk_env: bool = GameManager.is_active_vulkan_renderer()
	# Gunakan ACES di Vulkan maupun GLES3 agar kontras gelap & tone horor tetap realistis (tidak pucat/kartun seperti AgX + LUT)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_color_correction = null
	if is_vk_env:
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_normalized = true
	env.glow_intensity = 0.28 if is_vk_env else 0.24
	env.glow_strength = 0.62 if is_vk_env else 0.58
	env.glow_bloom = 0.04 if is_vk_env else 0.02
	env.glow_hdr_threshold = 1.08 if is_vk_env else 1.38
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT


func _setup_cinematic_post_fx() -> void:
	if _post_fx_layer != null:
		return
	var use_vk_lens: bool = (OS.has_feature("android") or OS.has_feature("mobile")) and GameManager.is_active_vulkan_renderer()
	var sh_path: String = "res://shaders/vulkan_lens_overlay.gdshader" if use_vk_lens else "res://shaders/cinematic_post.gdshader"
	var sh: Shader = ResourceLoader.load(sh_path) as Shader
	if sh == null:
		return
	_post_fx_layer = CanvasLayer.new()
	_post_fx_layer.name = "CinematicPostFxLayer"
	_post_fx_layer.layer = 0
	add_child(_post_fx_layer)
	var rect: ColorRect = ColorRect.new()
	rect.name = "PostFxRect"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post_fx_mat = ShaderMaterial.new()
	_post_fx_mat.shader = sh
	if GameManager.is_active_vulkan_renderer():
		_post_fx_mat.set_shader_parameter("sharpen_strength", 0.0)
	rect.material = _post_fx_mat
	_post_fx_layer.add_child(rect)


func _rebuild_world(chapter: GameManager.ChapterId) -> void:
	_atmo_update_accum = 1.0
	_last_sun_dir = Vector3.ZERO
	var loaded_snap: Dictionary = GameManager.consume_pending_loaded_snapshot()
	var has_loaded_snap: bool = not loaded_snap.is_empty()
	var loaded_player_state: Dictionary = loaded_snap.get("player_state", {}) if has_loaded_snap and loaded_snap.get("player_state", null) is Dictionary else {}
	var loaded_world_state: Dictionary = loaded_snap.get("world_state", {}) if has_loaded_snap and loaded_snap.get("world_state", null) is Dictionary else {}
	var has_loaded_pos: bool = has_loaded_snap and loaded_player_state.has("pos") and loaded_player_state["pos"] is Dictionary
	if has_loaded_snap:
		_last_presented_chapter = int(chapter)
	_cleanup_intro_cutscene()
	_finish_story_cutscene()
	if player != null and player.has_method("clear_interact_target"):
		player.clear_interact_target()
	for child: Node in world_root.get_children():
		world_root.remove_child(child)
		child.queue_free()
	_house_lights.clear()
	_last_night_render_opt = -1
	_ch3_lanterns.clear()
	_day2_mud_group = null
	_day2_plog_group = null
	_ch1_extra_log_group = null
	_ch1_forage_group = null
	_day3_road_group = null
	_ch3_npcs = {}
	if _ch4_chase != null and _ch4_chase.active:
		_ch4_chase.stop_chase()
	if forest_spawner != null:
		forest_spawner.visible = true
		if mobile_hud != null:
			if mobile_hud.has_method("hide_qte_prompt"):
				mobile_hud.call("hide_qte_prompt")
			if mobile_hud.has_method("set_runner_controls_visible"):
				mobile_hud.call("set_runner_controls_visible", false)
	_ch4_refs = {}
	_ch5_refs = {}
	_ch6_refs = {}
	_ch6_pursuit_triggered = false
	_ch7_refs = {}
	_ch5_blackout_sfx_timer = 0.0
	if _ch4_lorry_tween != null and _ch4_lorry_tween.is_valid():
		_ch4_lorry_tween.kill()
	_ch4_lorry_tween = null
	_ch1_hendra = {}
	_ch1_sub_npcs = {}
	_day4_companion_anim_state.clear()
	_day4_banter_played.clear()
	_day4_offroute_cd = 0.0
	_day4_min_obj_dist = 9999.0
	_day4_last_obj_id = ""
	_ch1_transit_bus = null
	_genset_obj = null
	_fuel_obj = null
	_clear_ch2_red_eyes()
	_clear_day2_darma_apparition()
	_cs_ch4_bima_anim = null
	_patok_claw_groups.clear()
	_last_synced_day = -1
	_cave_entered_notified = false
	_cave_noise_meter = 0.0
	_cave_hit_cooldown = 0.0
	_blackout_state = 0
	_blackout_timer = randf_range(22.0, 32.0)
	_blackout_factor = 0.0
	_blackout_violation = 0.0
	_night_stalker = null
	_night_stalker_anim = null
	_night_stalker_light = null
	_jumpscare_lock_timer = 0.0
	_night_grass_timer = 0.0
	_night_grass_jumpscare_timer = 0.0
	_night_grass_cooldown = 0.0
	_night_grass_warned = false
	if player != null and player.camera != null:
		player.camera.fov = _player_default_fov

	if AudioManager.has_method("clear_chapter_audio_cache"):
		AudioManager.clear_chapter_audio_cache()
	var is_ch2: bool = (chapter == GameManager.ChapterId.CHAPTER_2)
	if is_ch2:
		WorldBuilder.prewarm_ch2_monster_assets(int(GameManager.ch2_zone))
	var is_ch2b: bool = (chapter == GameManager.ChapterId.CHAPTER_2B)
	var is_ch3: bool = (chapter == GameManager.ChapterId.CHAPTER_3)
	var is_ch4_plus: bool = (int(chapter) >= 4 and int(chapter) <= 7)
	_ch2b_refs.clear()
	_ch2b_wind_boosted = false
	_ch2b_bridge_enter_voiced = false
	_ch2b_bridge_mid_voiced = false
	_ch2b_gapura_voiced = false
	_ch2b_entering_ch3 = false
	_day2_supply_delay_timer = -1.0
	_clear_combat_dodge_qte()
	_ch2_monsters.clear()
	_ch2_cs_target_monster = null
	_ch2_cs_target_anim = null
	_ch2_cs_target_light = null
	_ch2_in_fork_zone = false
	_fork_trigger_cooldown = 2.0
	TerrainBuilder.ch2_variant = GameManager.ch2_loop_seed if is_ch2 else 0
	TerrainBuilder.ch2_biome = int(GameManager.ch2_zone) if is_ch2 else 0
	TerrainBuilder.is_ch3_village = is_ch3
	TerrainBuilder.active_chapter = int(chapter)
	TerrainBuilder.ch1_sub_zone_id = int(GameManager.ch1_sub_zone) if chapter == GameManager.ChapterId.CHAPTER_1 else 0
	TerrainBuilder.ch3_sub_zone_id = int(GameManager.ch3_sub_zone) if is_ch3 else 0
	TerrainBuilder.ch4_sub_zone_id = int(GameManager.ch4_sub_zone) if chapter == GameManager.ChapterId.CHAPTER_4 else 0
	TerrainBuilder.ch5_sub_zone_id = int(GameManager.ch5_sub_zone) if chapter == GameManager.ChapterId.CHAPTER_5 else 0
	TerrainBuilder.ch6_sub_zone_id = int(GameManager.ch6_sub_zone) if chapter == GameManager.ChapterId.CHAPTER_6 else 0
	TerrainBuilder.ch7_sub_zone_id = int(GameManager.ch7_sub_zone) if chapter == GameManager.ChapterId.CHAPTER_7 else 0
	TerrainBuilder.build_terrain(world_root, is_ch2)
	var built: Dictionary = WorldBuilder.build_chapter(chapter, world_root)
	WorldBuilder.attach_auto_occluders(world_root)
	if forest_spawner != null and forest_spawner.has_method("populate_forest"):
		forest_spawner.populate_forest(is_ch2)
	_spawn_road_puddles(chapter, is_ch2)
	_day2_mud_group = built.get("day2_mud_group", null) as Node3D
	_day2_plog_group = built.get("day2_plog_group", null) as Node3D
	_ch1_extra_log_group = built.get("ch1_extra_log_group", null) as Node3D
	_ch1_forage_group = built.get("ch1_forage_group", null) as Node3D
	_day3_road_group = built.get("day3_road_group", null) as Node3D
	_ch3_npcs = built.get("npcs", {}) if built.has("npcs") and built["npcs"] is Dictionary else {}
	_ch1_hendra = built.get("ch1_hendra", {}) if built.has("ch1_hendra") and built["ch1_hendra"] is Dictionary else {}
	_ch1_sub_npcs = built.get("ch1_sub_npcs", {}) if built.has("ch1_sub_npcs") and built["ch1_sub_npcs"] is Dictionary else {}
	_genset_obj = built.get("genset_obj", null) as Node3D
	_fuel_obj = built.get("fuel_obj", null) as Interactable
	_patok_claw_groups.clear()
	if built.has("patok_claw_groups") and built["patok_claw_groups"] is Array:
		for cg: Variant in built["patok_claw_groups"]:
			if cg is Node3D:
				_patok_claw_groups.append(cg as Node3D)
	if built.has("house_lights") and built["house_lights"] is Array:
		for light_item: Variant in built["house_lights"]:
			if light_item is OmniLight3D:
				_house_lights.append(light_item)
	if built.has("village_lanterns") and built["village_lanterns"] is Array:
		for l_item: Variant in built["village_lanterns"]:
			if l_item is OmniLight3D:
				_ch3_lanterns.append(l_item)

	_night_stalker = WorldBuilder.create_night_stalker()
	world_root.add_child(_night_stalker)
	_night_stalker_anim = WorldBuilder._find_animation_player(_night_stalker)
	_night_stalker_light = _night_stalker.get_node_or_null("JumpscareFaceLight") as OmniLight3D

	if is_ch2b:
		var sy2b: float = TerrainBuilder.height_at(0.0, 89.0, false)
		player.teleport_to(Vector3(0.0, sy2b + 0.22, 89.0), 0.0)
		if world_root.has_meta("ch2b_refs"):
			_ch2b_refs = world_root.get_meta("ch2b_refs") as Dictionary
		AudioManager.play_music("res://assets/audio/music/music_ch2_forest.ogg", -15.5)
		AudioManager.play_ambient("res://assets/audio/sfx/amb_canyon_wind.ogg", -11.5)
	elif is_ch3:
		var ch3_spawn_pos: Vector3 = Vector3(0.0, 0.0, 68.0)
		var ch3_spawn_yaw: float = 0.0
		if GameManager.ch3_sub_zone != GameManager.Ch3SubZone.DUKUH_SELA_HUB:
			ch3_spawn_pos = Vector3(0.0, 0.0, 57.5)
			ch3_spawn_yaw = 0.0
		elif GameManager.ch3_return_from_subzone == 1:
			ch3_spawn_pos = Vector3(-47.0, 0.0, 17.5)
			ch3_spawn_yaw = -PI * 0.5
			GameManager.ch3_return_from_subzone = 0
		elif GameManager.ch3_return_from_subzone == 2:
			ch3_spawn_pos = Vector3(45.0, 0.0, 10.0)
			ch3_spawn_yaw = PI * 0.5
			GameManager.ch3_return_from_subzone = 0
		elif GameManager.ch3_return_from_subzone == 3:
			ch3_spawn_pos = Vector3(22.0, 0.0, 49.0)
			ch3_spawn_yaw = 0.0
			GameManager.ch3_return_from_subzone = 0
		ch3_spawn_pos.y = TerrainBuilder.height_at(ch3_spawn_pos.x, ch3_spawn_pos.z, false) + 0.15
		player.teleport_to(ch3_spawn_pos, ch3_spawn_yaw)
		AudioManager.play_music("res://assets/audio/music/music_ch3_village.ogg", -14.5)
		var ch3_amb: String = "res://assets/audio/sfx/amb_old_wood_creak.ogg"
		if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.LADANG_TEMBAKAU:
			ch3_amb = "res://assets/audio/sfx/amb_bamboo_wind.ogg"
		elif GameManager.ch3_sub_zone == GameManager.Ch3SubZone.PEMAKAMAN_SENDANG:
			ch3_amb = "res://assets/audio/sfx/amb_forest_crickets.ogg"
		elif GameManager.ch3_sub_zone == GameManager.Ch3SubZone.POS_LERENG_SELATAN:
			ch3_amb = "res://assets/audio/sfx/amb_canyon_wind.ogg"
		AudioManager.play_ambient(ch3_amb, -14.0)
		if GameManager.ch3_sub_zone == GameManager.Ch3SubZone.DUKUH_SELA_HUB:
			_sync_ch3_npcs()
	elif is_ch4_plus:
		if chapter == GameManager.ChapterId.CHAPTER_4:
			var ch4_spawn_pos: Vector3 = Vector3(0.0, 0.0, 68.0)
			var ch4_spawn_yaw: float = 0.0
			var ch4_returned_sub: bool = (GameManager.ch4_return_from_subzone != 0)
			if GameManager.ch4_sub_zone != GameManager.Ch4SubZone.STASIUN_HUB:
				ch4_spawn_pos = Vector3(0.0, 0.0, 57.5)
				ch4_spawn_yaw = 0.0
			elif GameManager.ch4_return_from_subzone == 1:
				ch4_spawn_pos = Vector3(26.5, 0.0, 4.0)
				ch4_spawn_yaw = deg_to_rad(90.0)
				GameManager.ch4_return_from_subzone = 0
			elif GameManager.ch4_return_from_subzone == 2:
				ch4_spawn_pos = Vector3(-28.5, 0.0, -20.0)
				ch4_spawn_yaw = deg_to_rad(-90.0)
				GameManager.ch4_return_from_subzone = 0
			elif GameManager.ch4_return_from_subzone == 3:
				ch4_spawn_pos = Vector3(-20.5, 0.0, -44.5)
				ch4_spawn_yaw = deg_to_rad(-135.0)
				GameManager.ch4_return_from_subzone = 0
			ch4_spawn_pos.y = TerrainBuilder.height_at(ch4_spawn_pos.x, ch4_spawn_pos.z, false) + 0.15
			player.teleport_to(ch4_spawn_pos, ch4_spawn_yaw)
			if world_root.has_meta("ch4_refs"):
				_ch4_refs = world_root.get_meta("ch4_refs") as Dictionary
			AudioManager.play_music("res://assets/audio/music/music_ch4_depot.ogg", -13.0, "res://assets/audio/music/music_ch2_forest.ogg")
			var ch4_amb: String = "res://assets/audio/sfx/amb_ch4_station_wind.ogg"
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.JALUR_GERBONG:
				ch4_amb = "res://assets/audio/sfx/amb_old_wood_creak.ogg"
			elif GameManager.ch4_sub_zone == GameManager.Ch4SubZone.MENARA_SINYAL:
				ch4_amb = "res://assets/audio/sfx/amb_canyon_wind.ogg"
			elif GameManager.ch4_sub_zone == GameManager.Ch4SubZone.BENGKEL_LOKO:
				ch4_amb = "res://assets/audio/sfx/amb_ch4_station_wind.ogg"
			AudioManager.play_ambient(ch4_amb, -13.5, "res://assets/audio/sfx/amb_old_wood_creak.ogg")
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.STASIUN_HUB:
				_sync_ch4_props(true)
			var bench_running_ch4: bool = (_benchmark_runner != null and _benchmark_runner.active)
			if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.STASIUN_HUB and not bench_running_ch4 and not QuestManager.ch4_chase_completed and _ch4_chase != null:
				if GameManager.state == GameManager.GameState.PLAYING and _title_card != null:
					if _last_presented_chapter != int(GameManager.ChapterId.CHAPTER_4):
						if _title_card.is_active():
							_title_card.cancel()
						_present_chapter_title_card(GameManager.ChapterId.CHAPTER_4, Callable(self, "_start_ch4_blockbuster_chase"))
					elif _title_card.is_active():
						_pending_cutscene_after_title_card = "__ch4_chase__"
					else:
						call_deferred("_start_ch4_blockbuster_chase")
				else:
					call_deferred("_start_ch4_blockbuster_chase")
			else:
				if GameManager.ch4_sub_zone == GameManager.Ch4SubZone.STASIUN_HUB and not ch4_returned_sub:
					var sy4_done_r: float = TerrainBuilder.height_at(-11.2, 1.8, false)
					player.teleport_to(Vector3(-11.2, sy4_done_r + 0.15, 1.8), PI * 0.5)
				player.unequip_right_item()
				player.input_locked = false
				player.visible = true
				player.camera.current = true
				if menu_camera != null:
					menu_camera.current = false
		elif chapter == GameManager.ChapterId.CHAPTER_5:
			var ch5_spawn_pos: Vector3 = Vector3(0.0, 0.0, 24.0)
			var ch5_spawn_yaw: float = 0.0
			if GameManager.ch5_sub_zone != GameManager.Ch5SubZone.POS_INDUK_HUB:
				ch5_spawn_pos = Vector3(0.0, 0.0, 57.5)
				ch5_spawn_yaw = 0.0
			elif GameManager.ch5_return_from_subzone == 1:
				ch5_spawn_pos = Vector3(40.0, 0.0, -10.0)
				ch5_spawn_yaw = deg_to_rad(90.0)
				GameManager.ch5_return_from_subzone = 0
			elif GameManager.ch5_return_from_subzone == 2:
				ch5_spawn_pos = Vector3(-40.0, 0.0, -10.0)
				ch5_spawn_yaw = deg_to_rad(-90.0)
				GameManager.ch5_return_from_subzone = 0
			elif GameManager.ch5_return_from_subzone == 3:
				ch5_spawn_pos = Vector3(0.0, 0.0, -44.0)
				ch5_spawn_yaw = deg_to_rad(180.0)
				GameManager.ch5_return_from_subzone = 0
			ch5_spawn_pos.y = TerrainBuilder.height_at(ch5_spawn_pos.x, ch5_spawn_pos.z, false) + 0.15
			player.teleport_to(ch5_spawn_pos, ch5_spawn_yaw)
			if world_root.has_meta("ch5_refs"):
				_ch5_refs = world_root.get_meta("ch5_refs") as Dictionary
			AudioManager.play_music("res://assets/audio/music/music_ch5_hq.ogg", -14.0, "res://assets/audio/music/music_ch1_night.ogg")
			var ch5_amb: String = "res://assets/audio/sfx/amb_ch5_hq_hum.ogg"
			if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.MENARA_RADIO:
				ch5_amb = "res://assets/audio/sfx/amb_canyon_wind.ogg"
			elif GameManager.ch5_sub_zone == GameManager.Ch5SubZone.GARASI_INSINERATOR:
				ch5_amb = "res://assets/audio/sfx/amb_old_wood_creak.ogg"
			AudioManager.play_ambient(ch5_amb, -14.5, "res://assets/audio/sfx/amb_indoor_silence.ogg")
			if GameManager.ch5_sub_zone == GameManager.Ch5SubZone.POS_INDUK_HUB:
				_sync_ch5_props()
		elif chapter == GameManager.ChapterId.CHAPTER_7:
			var ch7_spawn_pos: Vector3 = Vector3(0.0, 0.0, 36.0)
			var ch7_spawn_yaw: float = 0.0
			if GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB:
				ch7_spawn_pos = Vector3(0.0, 0.0, 57.5)
				ch7_spawn_yaw = 0.0
			elif GameManager.ch7_return_from_subzone == 1:
				ch7_spawn_pos = Vector3(28.5, 0.0, 6.0)
				ch7_spawn_yaw = deg_to_rad(90.0)
				GameManager.ch7_return_from_subzone = 0
			elif GameManager.ch7_return_from_subzone == 2:
				ch7_spawn_pos = Vector3(-28.5, 0.0, 6.0)
				ch7_spawn_yaw = deg_to_rad(-90.0)
				GameManager.ch7_return_from_subzone = 0
			elif GameManager.ch7_return_from_subzone == 3:
				ch7_spawn_pos = Vector3(-21.2, 0.0, -21.2)
				ch7_spawn_yaw = deg_to_rad(-135.0)
				GameManager.ch7_return_from_subzone = 0
			var sy7: float = TerrainBuilder.height_at(ch7_spawn_pos.x, ch7_spawn_pos.z, false)
			player.teleport_to(Vector3(ch7_spawn_pos.x, sy7 + 0.15, ch7_spawn_pos.z), ch7_spawn_yaw)
			if GameManager.ch7_sub_zone == GameManager.Ch7SubZone.INTI_HUB:
				if world_root.has_meta("ch7_refs"):
					_ch7_refs = world_root.get_meta("ch7_refs") as Dictionary
				var boss7: Ch7EntityBoss = _ch7_refs.get("boss", null) as Ch7EntityBoss
				if is_instance_valid(boss7):
					boss7.bind_player(player)
					if boss7.has_signal("attack_strike_requested") and not boss7.attack_strike_requested.is_connected(_on_ch7_boss_strike_requested):
						boss7.attack_strike_requested.connect(_on_ch7_boss_strike_requested)
					if boss7.has_signal("boss_dodged_attack") and not boss7.boss_dodged_attack.is_connected(_on_ch7_boss_dodged_attack):
						boss7.boss_dodged_attack.connect(_on_ch7_boss_dodged_attack)
				_sync_ch7_props()
			else:
				_ch7_refs = {}
			AudioManager.play_music("res://assets/audio/music/music_ch7_climax.ogg", -13.0, "res://assets/audio/music/music_ch3_village.ogg")
			AudioManager.play_ambient("res://assets/audio/sfx/amb_swamp_night.ogg", -13.5)
		elif chapter == GameManager.ChapterId.CHAPTER_6:
			var ch6_spawn_pos: Vector3 = Vector3(0.0, 0.0, 56.0)
			var ch6_spawn_yaw: float = 0.0
			if GameManager.ch6_sub_zone != GameManager.Ch6SubZone.RAWA_HUB:
				ch6_spawn_pos = Vector3(0.0, 0.0, 57.5)
				ch6_spawn_yaw = 0.0
			elif GameManager.ch6_return_from_subzone == 1:
				ch6_spawn_pos = Vector3(52.0, 0.0, 22.0)
				ch6_spawn_yaw = deg_to_rad(90.0)
				GameManager.ch6_return_from_subzone = 0
			elif GameManager.ch6_return_from_subzone == 2:
				ch6_spawn_pos = Vector3(-52.0, 0.0, 22.0)
				ch6_spawn_yaw = deg_to_rad(-90.0)
				GameManager.ch6_return_from_subzone = 0
			elif GameManager.ch6_return_from_subzone == 3:
				ch6_spawn_pos = Vector3(34.5, 0.0, -34.5)
				ch6_spawn_yaw = deg_to_rad(135.0)
				GameManager.ch6_return_from_subzone = 0
			ch6_spawn_pos.y = TerrainBuilder.height_at(ch6_spawn_pos.x, ch6_spawn_pos.z, false) + 0.15
			player.teleport_to(ch6_spawn_pos, ch6_spawn_yaw)
			if world_root.has_meta("ch6_refs"):
				_ch6_refs = world_root.get_meta("ch6_refs") as Dictionary
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.RAWA_HUB:
				var stalker6: Ch6DarmaStalker = _ch6_refs.get("stalker", null) as Ch6DarmaStalker
				if is_instance_valid(stalker6):
					stalker6.bind_player(player)
			AudioManager.play_music("res://assets/audio/music/music_ch6_swamp.ogg", -13.5, "res://assets/audio/music/music_ch2_forest.ogg")
			var ch6_amb: String = "res://assets/audio/sfx/amb_swamp_night.ogg"
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.SUMUR_TUA:
				ch6_amb = "res://assets/audio/sfx/amb_canyon_wind.ogg"
			AudioManager.play_ambient(ch6_amb, -13.0)
			if GameManager.ch6_sub_zone == GameManager.Ch6SubZone.RAWA_HUB:
				_sync_ch6_props()
	elif is_ch2:
		var spawn_x: float = 0.0
		var spawn_z: float = -108.0
		var spawn_yaw: float = PI
		if GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST and GameManager.ch2_return_from_zone != GameManager.ForestZone.LOOP_FOREST:
			var from_zone: GameManager.ForestZone = GameManager.ch2_return_from_zone
			GameManager.ch2_return_from_zone = GameManager.ForestZone.LOOP_FOREST
			match from_zone:
				GameManager.ForestZone.RIMBA_PEMBALAK:
					# Keluar dari cabang kiri (+X) -> muncul di mulut cabang kiri menghadap persimpangan
					spawn_x = 14.0
					spawn_z = 69.0
					spawn_yaw = atan2(14.0, 11.0)
				GameManager.ForestZone.RAWA_KABUT:
					# Keluar dari cabang tengah (+Z) -> muncul di mulut cabang tengah menghadap selatan
					spawn_x = 0.0
					spawn_z = 74.5
					spawn_yaw = 0.0
				GameManager.ForestZone.JURANG_AKAR:
					# Keluar dari cabang kanan (-X) -> muncul di mulut cabang kanan menghadap persimpangan
					spawn_x = -14.0
					spawn_z = 69.0
					spawn_yaw = atan2(-14.0, 11.0)
			_fork_trigger_cooldown = 2.5
			_ch2_in_fork_zone = true
		var sy: float = TerrainBuilder.height_at(spawn_x, spawn_z, true)
		player.teleport_to(Vector3(spawn_x, sy + 0.35, spawn_z), spawn_yaw)
		if GameManager.ch2_day_patrol_mode:
			AudioManager.play_music("res://assets/audio/music/music_ch1_day.ogg", -16.5)
			AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_day_alive.ogg", -12.5)
		else:
			AudioManager.play_music("res://assets/audio/music/music_ch2_forest.ogg", -14.0)
			var amb_path: String = "res://assets/audio/sfx/amb_forest_crickets.ogg"
			match GameManager.ch2_zone:
				GameManager.ForestZone.JURANG_AKAR:
					amb_path = "res://assets/audio/sfx/amb_old_wood_creak.ogg"
				GameManager.ForestZone.RAWA_KABUT:
					amb_path = "res://assets/audio/sfx/amb_swamp_night.ogg"
				GameManager.ForestZone.RIMBA_PEMBALAK:
					amb_path = "res://assets/audio/sfx/amb_bamboo_wind.ogg"
			AudioManager.play_ambient(amb_path, -13.0)
			_spawn_ch2_biome_miniboss(int(GameManager.ch2_zone))
	else:
		if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
			if GameManager.current_day == 6:
				# Hari 6 (UNEASY): Bima keluar dari gerbang kayu jalur setapak di bahu barat pematang, langsung menghadap UTARA (-Z = yaw 0.0) ke Desa Kalirejo!
				var d6_rx: float = TerrainBuilder.kalirejo_gang_x(140.0) + sin((186.9 - 140.0) * 0.085) * 1.45 - 0.65
				var d6_ry: float = TerrainBuilder.height_at(d6_rx, 186.9, false)
				player.teleport_to(Vector3(d6_rx, d6_ry + 0.14, 186.9), 0.0)
				GameManager.push_notification("Pematang Sawah Kaki Gunung Sela", "Bima: \"Akhirnya tembus ke pematang sawah Kalirejo lewat jalur gunung. Kok sepi banget ya... Coba datangi rumah-rumah warga di dalam gang.\"", 7.5)
			else:
				var dy_s: float = TerrainBuilder.height_at(0.0, 28.0, false)
				player.teleport_to(Vector3(0.0, dy_s + 0.14, 28.0), PI)
		elif GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
			var oy_s: float = TerrainBuilder.height_at(0.0, 20.0, false)
			player.teleport_to(Vector3(0.0, oy_s + 0.14, 20.0), 0.0)
		elif GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			if GameManager.ch1_trail_from_kalirejo:
				GameManager.ch1_trail_from_kalirejo = false
				var mts_x: float = TerrainBuilder.ch1_mountain_trail_x(82.5)
				var mts_y: float = TerrainBuilder.height_at(mts_x, 82.5, false)
				# Menghadap UTARA (-Z = yaw 0.0) pulang naik menuju Pos Sektor IV
				player.teleport_to(Vector3(mts_x, mts_y + 0.16, 82.5), 0.0)
				AudioManager.play_voice("res://assets/audio/voice/voice_ch1_day6_trail_return.ogg", 0.0)
				GameManager.push_notification("Jalur Setapak Gunung (Arah Pos)", "Bima: \"Lumayan nanjak lagi baliknya lewat punggung bukit sama lembah kali. Aku harus cepat sampai pos sebelum hari mulai gelap.\"", 9.5)
			else:
				var mtn_x: float = TerrainBuilder.ch1_mountain_trail_x(-82.5)
				var mtn_y: float = TerrainBuilder.height_at(mtn_x, -82.5, false)
				# Menghadap SELATAN (+Z = yaw PI) turun menyusuri jalur menuju Desa Kalirejo
				player.teleport_to(Vector3(mtn_x, mtn_y + 0.16, -82.5), PI)
				AudioManager.play_voice("res://assets/audio/voice/voice_ch1_day6_trail_outbound.ogg", 0.0)
				GameManager.push_notification("Jalur Setapak Gunung ke Kalirejo", "Bima: \"Jalan setapaknya lumayan curam turun ke lembah kali, habis itu naik punggung bukit lagi ke arah pematang sawah Kalirejo. Aku ikuti saja patok-patok kayunya.\"", 11.0)
		elif GameManager.ch1_return_from_shortcut:
			GameManager.ch1_return_from_shortcut = false
			# Muncul tepat di depan gerbang kayu jalur setapak (x = -42.0) menghadap timur (-PI * 0.5) pulang ke Pos Sektor IV
			var rsc_z: float = TerrainBuilder.ch1_shortcut_z(-42.0)
			var rsc_y: float = TerrainBuilder.height_at(-42.0, rsc_z, false)
			player.teleport_to(Vector3(-42.0, rsc_y + 0.14, rsc_z), -PI * 0.5)
			if QuestManager.ch1_day6_kalirejo_checked:
				GameManager.push_notification("Kembali ke Pos Sektor IV", "Bima: \"Warga Kalirejo semua mengunci pintu. Nggak ada bantuan dari luar... Aku harus cepat kemas bekal darurat di dapur pos.\"", 6.5)
			else:
				GameManager.push_notification("Kembali ke Pos Sektor IV", "Bima: \"Balik lagi ke belakang pos. Kalau mau cek kondisi Kalirejo, jalan setapaknya masih di sini.\"", 5.5)
		elif GameManager.ch1_return_at_north_gate:
			GameManager.ch1_return_at_north_gate = false
			var ngy: float = TerrainBuilder.height_at(0.0, -72.0, false)
			player.teleport_to(Vector3(0.0, ngy + 0.14, -72.0), PI)
		elif GameManager.ch2_returned_to_post:
			var ry: float = TerrainBuilder.height_at(0.0, 8.2, false)
			player.teleport_to(Vector3(0.0, ry + 0.12, 8.2), 0.0)
		else:
			# Spawn awal di seberang selatan jalan aspal (z = 59.5), menghadap utara ke jalan & gang hutan
			var sy: float = TerrainBuilder.height_at(0.0, 59.5, false)
			player.teleport_to(Vector3(0.0, sy + 0.08, 59.5), 0.0)
		var is_ch1_night: bool = GameManager.get_night_factor() >= 0.55
		AudioManager.play_music("res://assets/audio/music/music_ch1_night.ogg" if is_ch1_night else "res://assets/audio/music/music_ch1_day.ogg", -15.5)
		AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_crickets.ogg" if is_ch1_night else "res://assets/audio/sfx/amb_forest_day_alive.ogg", -13.5)
		var bench_running_ch1: bool = (_benchmark_runner != null and _benchmark_runner.active)
		if not bench_running_ch1 and GameManager.state == GameManager.GameState.PLAYING and GameManager.intro_cutscene_pending:
			GameManager.intro_cutscene_pending = false
			if _title_card != null:
				if player != null:
					player.input_locked = true
					player.set_virtual_move(Vector2.ZERO)
				# Tandai chapter 1 sudah diklaim agar _on_chapter_changed tidak langsung membatalkan disclaimer
				_last_presented_chapter = int(GameManager.ChapterId.CHAPTER_1)
				_title_card.play_fiction_disclaimer(func() -> void:
					_present_chapter_title_card(GameManager.ChapterId.CHAPTER_1, Callable(self, "_start_intro_cutscene"))
				)
			else:
				_start_intro_cutscene()
	_sync_ch1_day_props()
	if has_loaded_snap:
		_apply_loaded_world_snapshot(chapter, is_ch2, loaded_player_state, loaded_world_state)
	forest_spawner.update_player_focus(menu_camera.global_position if GameManager.state == GameManager.GameState.MAIN_MENU else player.global_position)


func _on_chapter_changed(new_chapter: GameManager.ChapterId) -> void:
	_rebuild_world(new_chapter)
	var need_d4_desa_cs: bool = (
		new_chapter == GameManager.ChapterId.CHAPTER_1
		and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA
		and GameManager.current_day == 4
		and not QuestManager.ch1_day4_desa_visited
		and GameManager.state == GameManager.GameState.PLAYING
		and not _intro_active
		and not _story_cs_active
	)
	var need_d5_office_cs: bool = (
		new_chapter == GameManager.ChapterId.CHAPTER_1
		and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS
		and GameManager.current_day == 5
		and not QuestManager.ch1_day5_nita_greeted
		and not QuestManager.ch1_day5_office_visited
		and GameManager.state == GameManager.GameState.PLAYING
		and not _intro_active
		and not _story_cs_active
	)
	if new_chapter == GameManager.ChapterId.CHAPTER_2 and GameManager.ch2_day_patrol_mode:
		# Patroli siang Hari 3 masih bagian dari Bab 1: JANGAN tampilkan Title Card BAB 2!
		_last_presented_chapter = int(GameManager.ChapterId.CHAPTER_1)
		return
	if GameManager.state == GameManager.GameState.PLAYING and _title_card != null and not _intro_active and not _story_cs_active:
		if _last_presented_chapter != int(new_chapter):
			if _title_card.is_active():
				_title_card.cancel()
			if need_d4_desa_cs:
				_pending_cutscene_after_title_card = "ch1_day4_desa_meet"
			elif need_d5_office_cs:
				_pending_cutscene_after_title_card = "ch1_day5_office_arrival"
			elif new_chapter == GameManager.ChapterId.CHAPTER_2B and not _ch2b_cave_emerge_played and not QuestManager.ch2b_hendra_ht_done:
				_ch2b_cave_emerge_played = true
				_pending_cutscene_after_title_card = "ch2b_cave_emerge"
			_present_chapter_title_card(new_chapter, Callable())
			return
	if need_d4_desa_cs:
		call_deferred("_start_day4_desa_arrival_cutscene")
	elif need_d5_office_cs:
		call_deferred("_start_day5_office_arrival_cutscene")


func _present_chapter_title_card(chapter: GameManager.ChapterId, after_cb: Callable) -> void:
	if _title_card == null:
		if after_cb.is_valid():
			after_cb.call()
		return
	_last_presented_chapter = int(chapter)
	if player != null:
		player.input_locked = true
		player.set_virtual_move(Vector2.ZERO)
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_title_card.play_chapter_intro(
		chapter,
		GameManager.current_day,
		GameManager.hour_of_day,
		func() -> void:
			if after_cb.is_valid():
				after_cb.call()
			elif not _pending_cutscene_after_title_card.is_empty():
				var queued_cs: String = _pending_cutscene_after_title_card
				_pending_cutscene_after_title_card = ""
				if queued_cs == "__ch4_chase__":
					_start_ch4_blockbuster_chase()
				else:
					_start_story_cutscene(queued_cs)
			elif GameManager.state == GameManager.GameState.PLAYING and not _intro_active and not _story_cs_active and (_ch4_chase == null or not _ch4_chase.active):
				if player != null:
					player.input_locked = false
					player.visible = true
				if not GameManager.is_touch_mode():
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
				_trigger_chapter_entry_murmur(chapter)
	)


func _on_cutscene_requested(cutscene_id: String) -> void:
	if _title_card != null and _title_card.is_active() and not cutscene_id.begins_with("sleep_to_day"):
		_pending_cutscene_after_title_card = cutscene_id
		return
	_start_story_cutscene(cutscene_id)


func _on_forest_zone_changed(_zone: GameManager.ForestZone, _loop_count: int) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2:
		_rebuild_world(GameManager.ChapterId.CHAPTER_2)


func _on_ch1_sub_zone_changed(_new_zone: GameManager.Ch1SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		_rebuild_world(GameManager.ChapterId.CHAPTER_1)


func _on_ch3_sub_zone_changed(_new_zone: GameManager.Ch3SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		_rebuild_world(GameManager.ChapterId.CHAPTER_3)
		_maybe_trigger_subzone_entry_cutscene(GameManager.ChapterId.CHAPTER_3)


func _on_ch4_sub_zone_changed(_new_zone: GameManager.Ch4SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		_rebuild_world(GameManager.ChapterId.CHAPTER_4)
		_maybe_trigger_subzone_entry_cutscene(GameManager.ChapterId.CHAPTER_4)


func _on_ch5_sub_zone_changed(_new_zone: GameManager.Ch5SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		_rebuild_world(GameManager.ChapterId.CHAPTER_5)
		_maybe_trigger_subzone_entry_cutscene(GameManager.ChapterId.CHAPTER_5)


func _on_ch6_sub_zone_changed(_new_zone: GameManager.Ch6SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
		_rebuild_world(GameManager.ChapterId.CHAPTER_6)
		_maybe_trigger_subzone_entry_cutscene(GameManager.ChapterId.CHAPTER_6)


func _on_ch7_sub_zone_changed(_new_zone: GameManager.Ch7SubZone) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		_rebuild_world(GameManager.ChapterId.CHAPTER_7)
		_maybe_trigger_subzone_entry_cutscene(GameManager.ChapterId.CHAPTER_7)


func _maybe_trigger_subzone_entry_cutscene(chapter: GameManager.ChapterId) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or GameManager.is_loading_save or _intro_active or _story_cs_active:
		return
	if _benchmark_runner != null and _benchmark_runner.active:
		return
	var cs_id: String = ""
	match chapter:
		GameManager.ChapterId.CHAPTER_3:
			match GameManager.ch3_sub_zone:
				GameManager.Ch3SubZone.LADANG_TEMBAKAU: cs_id = "ch3_sub_ladang_intro"
				GameManager.Ch3SubZone.PEMAKAMAN_SENDANG: cs_id = "ch3_sub_sendang_intro"
				GameManager.Ch3SubZone.POS_LERENG_SELATAN: cs_id = "ch3_sub_lereng_intro"
		GameManager.ChapterId.CHAPTER_4:
			match GameManager.ch4_sub_zone:
				GameManager.Ch4SubZone.JALUR_GERBONG: cs_id = "ch4_sub_gerbong_intro"
				GameManager.Ch4SubZone.MENARA_SINYAL: cs_id = "ch4_sub_sinyal_intro"
				GameManager.Ch4SubZone.BENGKEL_LOKO: cs_id = "ch4_sub_bengkel_intro"
		GameManager.ChapterId.CHAPTER_5:
			match GameManager.ch5_sub_zone:
				GameManager.Ch5SubZone.RUMAH_GENSET: cs_id = "ch5_sub_genset_intro"
				GameManager.Ch5SubZone.MENARA_RADIO: cs_id = "ch5_sub_radio_intro"
				GameManager.Ch5SubZone.GARASI_INSINERATOR: cs_id = "ch5_sub_garasi_intro"
		GameManager.ChapterId.CHAPTER_6:
			match GameManager.ch6_sub_zone:
				GameManager.Ch6SubZone.PERKEMAHAN_1996: cs_id = "ch6_sub_camp_intro"
				GameManager.Ch6SubZone.DERMAGA_TENGGELAM: cs_id = "ch6_sub_dermaga_intro"
				GameManager.Ch6SubZone.SUMUR_TUA: cs_id = "ch6_sub_sumur_intro"
		GameManager.ChapterId.CHAPTER_7:
			match GameManager.ch7_sub_zone:
				GameManager.Ch7SubZone.AKAR_BERINGIN: cs_id = "ch7_sub_akar_intro"
				GameManager.Ch7SubZone.BALE_GAMELAN: cs_id = "ch7_sub_gamelan_intro"
				GameManager.Ch7SubZone.PETILASAN_SESEPUH: cs_id = "ch7_sub_petilasan_intro"
	if cs_id.is_empty():
		return
	if not QuestManager.mark_subzone_intro_seen(cs_id):
		return
	call_deferred("_start_story_cutscene", cs_id)


func _should_bima_wear_backpack() -> bool:
	if int(GameManager.current_chapter) >= int(GameManager.ChapterId.CHAPTER_2):
		return true
	return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day == 1 and not QuestManager.ch1_day1_unpacked


func _on_state_changed(new_state: GameManager.GameState) -> void:
	var is_menu: bool = (new_state == GameManager.GameState.MAIN_MENU)
	if new_state != GameManager.GameState.PLAYING:
		_stop_monster_jumpscare()
	if is_menu:
		_last_presented_chapter = -1
		_pending_cutscene_after_title_card = ""
		_ch1_anomaly_day_done = -1
		_ch1_anomaly_wait = 0.0
		_ch1_anomaly_flicker = 0.0
		_ch2_rain_fade_voiced = false
		AudioManager.stop_voice()
		AudioManager.stop_bio_audio()
		if _title_card != null:
			_title_card.cancel()
	if is_menu and _intro_active:
		_cleanup_intro_cutscene()
	if is_menu and _story_cs_active:
		_finish_story_cutscene()
	if is_menu and _ch4_chase != null and _ch4_chase.active:
		_ch4_chase.stop_chase()
		if forest_spawner != null:
			forest_spawner.visible = true
		var lorry_menu: Node3D = _ch4_refs.get("lorry", null) as Node3D
		if is_instance_valid(lorry_menu):
			lorry_menu.visible = true
		if mobile_hud != null:
			if mobile_hud.has_method("hide_qte_prompt"):
				mobile_hud.call("hide_qte_prompt")
			if mobile_hud.has_method("set_runner_controls_visible"):
				mobile_hud.call("set_runner_controls_visible", false)
			if mobile_hud.has_method("set_cutscene_active"):
				mobile_hud.call("set_cutscene_active", false)
	var is_ch4_chase: bool = (_ch4_chase != null and _ch4_chase.active)
	menu_camera.current = is_menu or (_intro_active and _intro_stage < 3) or _story_cs_active or is_ch4_chase
	if player != null:
		if player.camera != null:
			player.camera.current = not menu_camera.current
		if is_menu:
			player.visible = false
		elif new_state == GameManager.GameState.PLAYING and not _intro_active and not _story_cs_active and not is_ch4_chase:
			player.visible = true
	_sync_ch1_day_props()
	if is_menu and (GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV):
		GameManager.ch1_sub_zone = GameManager.Ch1SubZone.POS_SEKTOR_IV
		GameManager.ch3_sub_zone = GameManager.Ch3SubZone.DUKUH_SELA_HUB
		GameManager.ch4_sub_zone = GameManager.Ch4SubZone.STASIUN_HUB
		GameManager.ch5_sub_zone = GameManager.Ch5SubZone.POS_INDUK_HUB
		GameManager.ch6_sub_zone = GameManager.Ch6SubZone.RAWA_HUB
		GameManager.ch7_sub_zone = GameManager.Ch7SubZone.INTI_HUB
		_rebuild_world(GameManager.ChapterId.CHAPTER_1)
	_ensure_menu_diorama()
	var diorama_root: Node3D = _menu_diorama.get("root", null) as Node3D
	if is_instance_valid(diorama_root):
		diorama_root.visible = is_menu
	if is_menu:
		_menu_gate_transition_active = false
		_menu_gate_transition_fired = false
		_menu_gate_transition_t = 0.0
		_menu_gate_transition_cb = Callable()
		_menu_lightning_timer = randf_range(3.2, 5.8)
		_menu_lightning_phase = 0
		_menu_lightning_flash = 0.0
		_menu_thunder_delay = -1.0
		if mobile_hud != null and mobile_hud.has_method("set_menu_fade_alpha"):
			mobile_hud.call("set_menu_fade_alpha", 0.0)
		AudioManager.play_music("res://assets/audio/music/music_main_menu.ogg", -15.0)
		AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", -11.0)
	else:
		_menu_gate_transition_active = false
		_menu_gate_transition_fired = false
		if mobile_hud != null and mobile_hud.has_method("fade_out_menu_curtain"):
			mobile_hud.call("fade_out_menu_curtain")
		if new_state == GameManager.GameState.PLAYING and _title_card != null and not _title_card.is_active():
			_title_card.hide_loading()
		if new_state == GameManager.GameState.PLAYING and _title_card != null and not _title_card.is_active() and not _intro_active and not _story_cs_active and not is_ch4_chase and not GameManager.intro_cutscene_pending and not GameManager.is_loading_save:
			var defer_ch4_chase: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4 and not QuestManager.ch4_chase_completed)
			if not defer_ch4_chase and _last_presented_chapter != int(GameManager.current_chapter):
				_present_chapter_title_card(GameManager.current_chapter, Callable())


func _start_intro_cutscene() -> void:
	_intro_active = true
	_intro_time = 0.0
	_intro_stage = 0
	player.input_locked = true
	player.force_unequip_all()
	player.visible = false
	menu_camera.current = true
	player.camera.current = false
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Spawn Bus Antar-Desa menepi tepat di sisi Halte Desa (lajur selatan z = 54.6, pintu menghadap Halte di z = 58.6!)
	_intro_bus = _build_intro_bus()
	var bus_y: float = TerrainBuilder.height_at(-1.8, 54.6, false) + 0.06
	_intro_bus.position = Vector3(-1.8, bus_y, 54.6)
	world_root.add_child(_intro_bus)
	if ResourceLoader.exists("res://assets/models/standing_man_cutscene.glb"):
		var bima_packed: PackedScene = ResourceLoader.load("res://assets/models/standing_man_cutscene.glb") as PackedScene
		if bima_packed != null:
			_intro_bima = bima_packed.instantiate() as Node3D
			if _intro_bima != null:
				_intro_bima.name = "IntroBimaActor"
				# Bima berdiri tepat di atas lantai beton Halte Desa (-2.0, 57.85), menghadap bus & jalan utara
				var b0y: float = TerrainBuilder.height_at(-2.0, 57.85, false) + 0.16
				_intro_bima.position = Vector3(-2.0, b0y, 57.85)
				_intro_bima.rotation.y = PI - 0.30
				world_root.add_child(_intro_bima)
				EquipmentRig.apply_bima_skin_tone(_intro_bima)
				WorldBuilder.attach_backpack_to_character(_intro_bima, false)
				_intro_bima_anim = WorldBuilder._find_animation_player(_intro_bima)
				WorldBuilder.play_npc_animation(_intro_bima_anim, "idle")

	# Fase 0: Low-angle wide establishing shot — bus melaju menjauh menyingkap Bima & siluet hutan pinus
	AudioManager.play_sfx("res://assets/audio/sfx/genset_loop.ogg", -12.0, 0.0)
	menu_camera.fov = 62.0
	var cam0_y: float = TerrainBuilder.height_at(-8.4, 50.6, false) + 1.18
	menu_camera.global_position = Vector3(-8.4, cam0_y, 50.6)
	menu_camera.look_at(Vector3(1.2, TerrainBuilder.height_at(-2.0, 57.85, false) + 1.48, 55.4), Vector3.UP)
	if _intro_bima != null and is_instance_valid(_intro_bima):
		_intro_bima.rotation.y = PI - 0.85
	if mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", true)
	if mobile_hud.has_method("set_cutscene_subtitle"):
		mobile_hud.call("set_cutscene_subtitle", "13:00 WIB - Halte Desa Sektor IV KM 14.\nBus antar-desa langsung melaju meninggalkan halte, menjauh ke arah timur...")


func _build_intro_bus() -> Node3D:
	var bus: Node3D = Node3D.new()
	bus.name = "IntroBus"

	var body_mat: StandardMaterial3D = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.16, 0.30, 0.22)
	body_mat.roughness = 0.58
	body_mat.metallic = 0.12

	var roof_mat: StandardMaterial3D = StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.84, 0.80, 0.70)
	roof_mat.roughness = 0.72

	var side_mat: StandardMaterial3D = StandardMaterial3D.new()
	side_mat.roughness = 0.52
	side_mat.metallic = 0.08
	if ResourceLoader.exists("res://assets/textures/bus_indonesia_side.png"):
		side_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bus_indonesia_side.png") as Texture2D
	else:
		side_mat.albedo_color = Color(0.18, 0.34, 0.24)

	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.05, 0.08, 0.10)
	glass_mat.roughness = 0.12
	glass_mat.metallic = 0.48

	var bumper_mat: StandardMaterial3D = StandardMaterial3D.new()
	bumper_mat.albedo_color = Color(0.14, 0.15, 0.16)
	bumper_mat.roughness = 0.78

	var wheel_mat: StandardMaterial3D = StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.07, 0.07, 0.08)
	wheel_mat.roughness = 0.92

	var rim_mat: StandardMaterial3D = StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.62, 0.64, 0.66)
	rim_mat.roughness = 0.45
	rim_mat.metallic = 0.45

	var head_mat: StandardMaterial3D = StandardMaterial3D.new()
	head_mat.albedo_color = Color(1.0, 0.94, 0.74)
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.90, 0.62)
	head_mat.emission_energy_multiplier = 4.5

	var tail_mat: StandardMaterial3D = StandardMaterial3D.new()
	tail_mat.albedo_color = Color(0.95, 0.15, 0.10)
	tail_mat.emission_enabled = true
	tail_mat.emission = Color(1.0, 0.14, 0.08)
	tail_mat.emission_energy_multiplier = 3.6

	# Bodi utama bus antar-desa Indonesia (menghadap +X sepanjang jalan aspal)
	var main_box: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(8.8, 2.55, 2.42)
	main_box.mesh = bm
	main_box.position = Vector3(0.0, 1.78, 0.0)
	main_box.material_override = body_mat
	bus.add_child(main_box)

	# Panel samping kiri & kanan dengan tekstur AI bis antar-desa Indonesia (tanpa distorsi!)
	for side_sign: float in [-1.0, 1.0]:
		var panel_mi: MeshInstance3D = MeshInstance3D.new()
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(8.82, 2.58)
		panel_mi.mesh = qm
		panel_mi.position = Vector3(0.0, 1.78, side_sign * 1.225)
		if side_sign < 0.0:
			panel_mi.rotation_degrees.y = 180.0
		panel_mi.material_override = side_mat
		bus.add_child(panel_mi)

	# Atap krem + rak bagasi sederhana
	var roof_mi: MeshInstance3D = MeshInstance3D.new()
	var rbm: BoxMesh = BoxMesh.new()
	rbm.size = Vector3(8.7, 0.24, 2.38)
	roof_mi.mesh = rbm
	roof_mi.position = Vector3(0.0, 3.12, 0.0)
	roof_mi.material_override = roof_mat
	bus.add_child(roof_mi)

	var rack_mi: MeshInstance3D = MeshInstance3D.new()
	var rm: BoxMesh = BoxMesh.new()
	rm.size = Vector3(5.8, 0.18, 1.85)
	rack_mi.mesh = rm
	rack_mi.position = Vector3(-0.6, 3.30, 0.0)
	rack_mi.material_override = bumper_mat
	bus.add_child(rack_mi)

	# Kaca depan, kaca belakang, bemper depan/belakang & grille sederhana
	var wind_mi: MeshInstance3D = MeshInstance3D.new()
	var wm: BoxMesh = BoxMesh.new()
	wm.size = Vector3(0.08, 1.15, 2.18)
	wind_mi.mesh = wm
	wind_mi.position = Vector3(4.42, 2.18, 0.0)
	wind_mi.material_override = glass_mat
	bus.add_child(wind_mi)

	# Panel belakang bis dengan tekstur Gemini AI selaras bodi samping (menghadap -X)
	var back_mat: StandardMaterial3D = StandardMaterial3D.new()
	back_mat.roughness = 0.52
	back_mat.metallic = 0.08
	if ResourceLoader.exists("res://assets/textures/bus_indonesia_back.png"):
		back_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bus_indonesia_back.png") as Texture2D
	else:
		back_mat.albedo_color = Color(0.18, 0.34, 0.24)
	var back_panel: MeshInstance3D = MeshInstance3D.new()
	var bqm: QuadMesh = QuadMesh.new()
	bqm.size = Vector2(2.44, 2.58)
	back_panel.mesh = bqm
	back_panel.position = Vector3(-4.415, 1.78, 0.0)
	back_panel.rotation_degrees.y = -90.0
	back_panel.material_override = back_mat
	bus.add_child(back_panel)

	for bx: float in [-4.48, 4.48]:
		var bump: MeshInstance3D = MeshInstance3D.new()
		var bbm: BoxMesh = BoxMesh.new()
		bbm.size = Vector3(0.24, 0.34, 2.48)
		bump.mesh = bbm
		bump.position = Vector3(bx, 0.68, 0.0)
		bump.material_override = bumper_mat
		bus.add_child(bump)

	# Lampu depan (+X) & lampu rem belakang (-X)
	for lz: float in [-0.82, 0.82]:
		var hl: MeshInstance3D = MeshInstance3D.new()
		var hbm: BoxMesh = BoxMesh.new()
		hbm.size = Vector3(0.10, 0.24, 0.36)
		hl.mesh = hbm
		hl.position = Vector3(4.44, 1.05, lz)
		hl.material_override = head_mat
		bus.add_child(hl)

		var tl: MeshInstance3D = MeshInstance3D.new()
		var tbm: BoxMesh = BoxMesh.new()
		tbm.size = Vector3(0.10, 0.22, 0.32)
		tl.mesh = tbm
		tl.position = Vector3(-4.44, 1.08, lz)
		tl.material_override = tail_mat
		bus.add_child(tl)

	var head_glow: OmniLight3D = OmniLight3D.new()
	head_glow.position = Vector3(5.4, 1.15, 0.0)
	head_glow.light_color = Color(1.0, 0.90, 0.66)
	head_glow.light_energy = 2.8
	head_glow.omni_range = 18.0
	bus.add_child(head_glow)

	# 4 Roda Bus + velg
	for wx: float in [-2.55, 2.55]:
		for wz: float in [-1.14, 1.14]:
			var wh: MeshInstance3D = MeshInstance3D.new()
			var wc: CylinderMesh = CylinderMesh.new()
			wc.top_radius = 0.54
			wc.bottom_radius = 0.54
			wc.height = 0.36
			wc.radial_segments = 14
			wh.mesh = wc
			wh.rotation_degrees.x = 90.0
			wh.position = Vector3(wx, 0.54, wz)
			wh.material_override = wheel_mat
			bus.add_child(wh)

			var rim: MeshInstance3D = MeshInstance3D.new()
			var rc: CylinderMesh = CylinderMesh.new()
			rc.top_radius = 0.28
			rc.bottom_radius = 0.28
			rc.height = 0.38
			rc.radial_segments = 10
			rim.mesh = rc
			rim.rotation_degrees.x = 90.0
			rim.position = Vector3(wx, 0.54, wz)
			rim.material_override = rim_mat
			bus.add_child(rim)

	return bus


func _update_intro_cutscene(delta: float) -> void:
	_intro_time += delta
	var b0y: float = TerrainBuilder.height_at(-2.0, 57.85, false) + 0.16
	var handoff_y: float = TerrainBuilder.height_at(0.0, 46.8, false)
	# Micro-drift handheld organik agar kamera tidak terasa kaku seperti rel linear
	var breath_x: float = sin(_intro_time * 0.85) * 0.032 + sin(_intro_time * 1.92) * 0.011
	var breath_y: float = cos(_intro_time * 1.15) * 0.024 + sin(_intro_time * 2.40) * 0.008
	var breath_roll: float = sin(_intro_time * 0.72) * 0.009

	# Fase 0 (0.0 - 4.8s): Low-angle wide establishing shot, bus melaju pergi dengan ayunan suspensi
	if _intro_time < 4.8:
		var t0: float = clampf(_intro_time / 4.8, 0.0, 1.0)
		var s0: float = t0 * t0 * t0 * (t0 * (6.0 * t0 - 15.0) + 10.0)
		var bus_ease: float = pow(t0, 1.62)
		if _intro_bus != null and is_instance_valid(_intro_bus):
			var bx0: float = lerpf(-1.8, 66.0, bus_ease)
			_intro_bus.position.x = bx0
			var bus_bounce: float = sin(_intro_time * 9.2) * 0.028 * clampf(t0 * 2.4, 0.0, 1.0)
			_intro_bus.position.y = TerrainBuilder.height_at(bx0, 54.6, false) + 0.06 + bus_bounce
			_intro_bus.rotation.z = lerpf(0.018, 0.0, s0) + sin(_intro_time * 4.5) * 0.006
		if _intro_bima != null and is_instance_valid(_intro_bima):
			_intro_bima.position = Vector3(-2.0, b0y, 57.85)
			# Bima menoleh mengikuti bus yang menjauh ke timur lalu perlahan kembali menatap jalan utara
			var follow_yaw: float = lerpf(PI - 0.85, PI - 1.18, clampf(t0 * 1.45, 0.0, 1.0)) if t0 < 0.58 else lerpf(PI - 1.18, PI - 0.14, clampf((t0 - 0.58) / 0.42, 0.0, 1.0))
			_intro_bima.rotation.y = lerp_angle(_intro_bima.rotation.y, follow_yaw, minf(1.0, delta * 3.8))
		# Kamera naik perlahan dari low-angle sambil bergeser melengkung menyingkap Bima
		var arc0: float = sin(t0 * PI) * 0.65
		var cx0: float = lerpf(-8.4, -5.6, s0) - arc0 * 0.35 + breath_x
		var cz0: float = lerpf(50.6, 53.2, s0) - arc0 * 0.55
		var cy0: float = TerrainBuilder.height_at(cx0, cz0, false) + lerpf(1.18, 1.62, s0) + breath_y
		menu_camera.global_position = Vector3(cx0, cy0, cz0)
		menu_camera.fov = lerpf(62.0, 54.0, s0)
		var look0: Vector3 = Vector3(lerpf(1.2, -1.85, s0), b0y + lerpf(1.32, 1.46, s0), lerpf(55.4, 57.65, s0))
		menu_camera.look_at(look0, Vector3.UP)
		menu_camera.rotation.z += breath_roll * (1.0 - s0 * 0.3)

	# Fase 1 (4.8 - 10.0s): Arc dolly intim di sekitar Bima sambil mengamati sunyinya halte & hutan
	elif _intro_time < 10.0:
		if _intro_stage < 1:
			_intro_stage = 1
			if _intro_bima_anim != null:
				WorldBuilder.play_npc_animation(_intro_bima_anim, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_intro.ogg", -1.5)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Akhirnya sampai juga... lumayan jauh ya dari kota.\"")
		if _intro_bus != null and is_instance_valid(_intro_bus):
			if _intro_bus.position.x < 125.0:
				_intro_bus.position.x += delta * 25.0
				_intro_bus.position.y = TerrainBuilder.height_at(_intro_bus.position.x, 54.6, false) + 0.06
			else:
				_intro_bus.visible = false
		var t1: float = clampf((_intro_time - 4.8) / 5.2, 0.0, 1.0)
		var s1: float = t1 * t1 * t1 * (t1 * (6.0 * t1 - 15.0) + 10.0)
		# Orbit melengkung halus mengelilingi depan Bima dengan lensa sinematik 48 FOV
		var orbit_ang: float = lerpf(-2.18, -0.58, s1)
		var orbit_r: float = lerpf(5.85, 3.65, s1)
		var cx1: float = -2.0 + sin(orbit_ang) * orbit_r + breath_x
		var cz1: float = 57.85 + cos(orbit_ang) * orbit_r
		var cy1: float = TerrainBuilder.height_at(cx1, cz1, false) + lerpf(1.62, 1.54, s1) + breath_y
		menu_camera.global_position = Vector3(cx1, cy1, cz1)
		menu_camera.fov = lerpf(54.0, 48.0, s1)
		if _intro_bima != null and is_instance_valid(_intro_bima):
			_intro_bima.position = Vector3(-2.0, b0y, 57.85)
			# Gestur alami: melirik pelan ke pepohonan barat lalu kembali ke utara (Pos Sektor IV)
			var glance_yaw: float = PI + sin(t1 * PI * 1.45) * 0.28 - (1.0 - s1) * 0.14
			_intro_bima.rotation.y = lerp_angle(_intro_bima.rotation.y, glance_yaw, minf(1.0, delta * 3.0))
			menu_camera.look_at(_intro_bima.global_position + Vector3(0.0, 1.46, 0.0), Vector3.UP)
			menu_camera.rotation.z += breath_roll * 0.75

	# Fase 2 (10.0 - 15.8s): Bima melangkah kurva S menyeberang jalan; kamera over-the-shoulder menyingkap Pos Sektor IV
	elif _intro_time < 15.8:
		if _intro_stage < 2:
			_intro_stage = 2
			if _intro_bus != null and is_instance_valid(_intro_bus):
				_intro_bus.visible = false
			if _intro_bima_anim != null:
				WorldBuilder.play_npc_animation(_intro_bima_anim, "walking")
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_intro_2.ogg", -1.5)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Sepi banget di sini. Udah kayak bukan jam kerja aja.\"")
		var walk_t: float = clampf((_intro_time - 10.0) / 5.8, 0.0, 1.0)
		# Ease-in & ease-out lembut agar awal langkah & berhenti terasa berbobot (bukan kecepatan konstan kaku)
		var ws: float = walk_t * walk_t * (3.0 - 2.0 * walk_t)
		var next_t: float = minf(1.0, walk_t + 0.025)
		var next_ws: float = next_t * next_t * (3.0 - 2.0 * next_t)
		var walk_x: float = lerpf(-2.0, 0.0, ws) + sin(ws * PI) * 0.42
		var walk_z: float = lerpf(57.85, 46.8, ws)
		var next_x: float = lerpf(-2.0, 0.0, next_ws) + sin(next_ws * PI) * 0.42
		var next_z: float = lerpf(57.85, 46.8, next_ws)
		# Turun trotoar halte lebih realistis (kurva cepat di awal lalu rata di aspal)
		var curb_drop: float = 0.16 * pow(maxf(0.0, 1.0 - walk_t * 6.5), 2.0)
		var walk_y: float = TerrainBuilder.height_at(walk_x, walk_z, false) + curb_drop
		if _intro_bima != null and is_instance_valid(_intro_bima):
			_intro_bima.position = Vector3(walk_x, walk_y, walk_z)
			var move_dx: float = next_x - walk_x
			var move_dz: float = next_z - walk_z
			if absf(move_dx) + absf(move_dz) > 0.001:
				var move_yaw: float = atan2(move_dx, move_dz)
				# Lirik kiri-kanan halus saat menyeberang jalan sepi
				var scan_offset: float = sin(walk_t * PI * 2.0) * 0.16 * (1.0 - walk_t * 0.6)
				_intro_bima.rotation.y = lerp_angle(_intro_bima.rotation.y, move_yaw + scan_offset, minf(1.0, delta * 5.2))
		var cs2: float = walk_t * walk_t * walk_t * (walk_t * (6.0 * walk_t - 15.0) + 10.0)
		var cam_off_x: float = lerpf(-2.15, 0.72, cs2) + breath_x * (1.0 - cs2 * 0.5)
		var cam_off_z: float = lerpf(-3.25, 2.35, cs2)
		var cam_off_y: float = lerpf(1.52, 1.78, cs2) + breath_y * (1.0 - cs2 * 0.5)
		menu_camera.global_position = Vector3(walk_x + cam_off_x, walk_y + cam_off_y, walk_z + cam_off_z)
		menu_camera.fov = lerpf(48.0, 58.0, cs2)
		# Titik fokus bergeser dari punggung Bima jauh ke depan (Pos Sektor IV & hutan pinus)
		var look2: Vector3 = Vector3(
			lerpf(walk_x, 0.0, cs2 * 0.85),
			walk_y + lerpf(1.42, 1.66, cs2),
			lerpf(walk_z - 1.2, walk_z - 12.0, cs2)
		)
		menu_camera.look_at(look2, Vector3.UP)
		menu_camera.rotation.z += breath_roll * (1.0 - cs2)

	# Fase 3 (15.8 - 19.2s): Seamless glide masuk ke mata Bima (first-person) tanpa jump-cut!
	else:
		if _intro_stage < 3:
			_intro_stage = 3
			if _intro_bima_anim != null:
				WorldBuilder.play_npc_animation(_intro_bima_anim, "idle")
			player.teleport_to(Vector3(0.0, handoff_y + 0.08, 46.8), 0.0)
			# Tetap sembunyikan model player sampai kamera tepat masuk ke FPS agar tidak muncul 2 Bima bersamaan
			player.visible = false
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -5.0, 0.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Ponsel bergetar di saku... Pak Hendra sudah menunggu di depan Pos Sektor IV!")
		var th: float = clampf((_intro_time - 15.8) / 1.15, 0.0, 1.0)
		var sh: float = th * th * th * (th * (6.0 * th - 15.0) + 10.0)
		if th < 1.0 and player.camera != null:
			var start_pos: Vector3 = Vector3(0.72, handoff_y + 1.78, 49.15)
			var target_pos: Vector3 = player.camera.global_position
			menu_camera.global_position = start_pos.lerp(target_pos, sh)
			menu_camera.fov = lerpf(58.0, 70.0, sh)
			var fwd_look: Vector3 = target_pos + Vector3(0.0, -0.04, -14.0)
			menu_camera.look_at(fwd_look, Vector3.UP)
			if _intro_bima != null and is_instance_valid(_intro_bima) and th > 0.72:
				_intro_bima.visible = false
		elif menu_camera.current:
			if _intro_bima != null and is_instance_valid(_intro_bima):
				_intro_bima.visible = false
			player.visible = true
			menu_camera.fov = 70.0
			menu_camera.current = false
			player.camera.current = true
		if _intro_time >= 18.2 and (not AudioManager.is_voice_playing() or _intro_time >= 19.8):
			_finish_intro_cutscene()

func _finish_intro_cutscene() -> void:
	if not _intro_active:
		return
	_cleanup_intro_cutscene()
	if mobile_hud != null and mobile_hud.has_method("mark_intro_chat_unread"):
		mobile_hud.call("mark_intro_chat_unread")
	GameManager.push_notification(
		"Pak Hendra Menunggu di Depan Pos",
		"Berjalanlah ke depan Pos Sektor IV dan temui Pak Hendra (ikon ?) untuk briefing tugas.",
		6.5
	)


func _cleanup_intro_cutscene() -> void:
	_intro_active = false
	if player != null:
		player.visible = true
	if menu_camera != null:
		menu_camera.fov = 70.0
	_intro_time = 0.0
	_intro_stage = 0
	if _intro_bus != null and is_instance_valid(_intro_bus):
		_intro_bus.queue_free()
	if _intro_bima != null and is_instance_valid(_intro_bima):
		_intro_bima.queue_free()
	_intro_bima = null
	_intro_bima_anim = null
	_intro_bus = null
	if player != null:
		player.visible = true
		player.input_locked = false
		if player.equipment_rig != null:
			player.equipment_rig.set_phone_open(false)
	if mobile_hud != null and mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", false)
	menu_camera.fov = 70.0
	if GameManager.state == GameManager.GameState.PLAYING:
		menu_camera.current = false
		player.camera.current = true
		if not GameManager.is_touch_mode():
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_benchmark_requested() -> void:
	if _benchmark_runner != null:
		_benchmark_runner.open_benchmark_picker()


func _update_vulkan_sun_glow() -> void:
	if not ((OS.has_feature("android") or OS.has_feature("mobile")) and GameManager.is_active_vulkan_renderer()):
		return
	if _post_fx_mat == null or _post_fx_layer == null or not _post_fx_layer.visible:
		return
	if sun_light == null or not is_instance_valid(sun_light) or sun_light.light_energy < 0.35:
		_post_fx_mat.set_shader_parameter("sun_flare_strength", 0.0)
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return
	var sun_dir: Vector3 = sun_light.global_basis.z.normalized()
	var cam_fwd: Vector3 = -cam.global_basis.z.normalized()
	var align: float = cam_fwd.dot(sun_dir)
	if align <= 0.12 or sun_dir.y < 0.03:
		_post_fx_mat.set_shader_parameter("sun_flare_strength", 0.0)
		return
	var far_pt: Vector3 = cam.global_position + sun_dir * 200.0
	if cam.is_position_behind(far_pt):
		_post_fx_mat.set_shader_parameter("sun_flare_strength", 0.0)
		return
	var scr_pos: Vector2 = cam.unproject_position(far_pt)
	var vis_sz: Vector2 = vp.get_visible_rect().size
	if vis_sz.x <= 1.0 or vis_sz.y <= 1.0:
		return
	var uv: Vector2 = Vector2(scr_pos.x / vis_sz.x, scr_pos.y / vis_sz.y)
	var flare: float = clampf((align - 0.12) / 0.88, 0.0, 1.0)
	flare *= clampf((sun_light.light_energy - 0.35) / 1.05, 0.0, 1.0)
	flare *= clampf(1.0 - _last_rain_intensity * 0.85, 0.0, 1.0)
	_post_fx_mat.set_shader_parameter("sun_screen_uv", uv)
	_post_fx_mat.set_shader_parameter("sun_flare_strength", flare * 0.72)
	_post_fx_mat.set_shader_parameter("sun_flare_color", sun_light.light_color.lerp(Color(1.0, 0.92, 0.76), 0.45))


func _process(delta: float) -> void:
	_menu_time += delta
	_update_atmosphere(delta)
	_update_vulkan_sun_glow()

	if _benchmark_runner != null and _benchmark_runner.active:
		_benchmark_runner.step(delta)
		return

	if GameManager.state == GameManager.GameState.MAIN_MENU:
		AudioManager.stop_bio_audio()
		_update_menu_diorama_and_storm(delta)
		if _menu_gate_transition_active:
			_update_menu_gate_transition(delta)
		else:
			_animate_menu_camera()
		forest_spawner.update_player_focus(menu_camera.global_position)
		return

	if _ch4_chase != null and _ch4_chase.active:
		AudioManager.update_bio_audio(0.82 if _ch4_chase.playable_phase else 0.45, 0.55 if _ch4_chase.playable_phase else 0.0, true)
		_ch4_chase.step(delta)
		return

	if _intro_active:
		_update_intro_cutscene(delta)
		forest_spawner.update_player_focus(player.global_position)
		return

	if _story_cs_active:
		_update_story_cutscene(delta)
		forest_spawner.update_player_focus(player.global_position)
		return

	forest_spawner.update_player_focus(player.global_position)

	if GameManager.state != GameManager.GameState.PLAYING:
		AudioManager.stop_bio_audio()
		return

	_step_distraction_stones(delta)
	var tc_on: bool = (_title_card != null and _title_card.is_active())
	var low_hp_bio: float = clampf((45.0 - GameManager.health) / 45.0, 0.0, 1.0)
	var tension_bio: float = maxf(clampf((GameManager.horror_tension - 0.55) / 0.45, 0.0, 1.0), low_hp_bio)
	var fatigue_bio: float = clampf((28.0 - GameManager.stamina) / 28.0, 0.0, 1.0)
	if GameManager.is_holding_breath:
		tension_bio *= 0.48
		fatigue_bio = 0.0
	AudioManager.update_bio_audio(tension_bio, fatigue_bio, not tc_on)
	if not tc_on:
		_update_day4_kalirejo_companions(delta)
	if GameManager.state == GameManager.GameState.PLAYING and not _story_cs_active and not _intro_active and player != null:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and GameManager.current_day == 6:
			if QuestManager.ch1_day6_halte_note_found and not QuestManager.ch1_day6_returned_post:
				var p_sc: Vector3 = player.global_position
				if p_sc.x <= -44.5 and absf(p_sc.z - TerrainBuilder.ch1_shortcut_z(p_sc.x)) <= 4.2:
					QuestManager.handle_story_action("day6_walk_to_kalirejo")
		_update_ch1_night_anomaly(delta)
		_update_ambient_micro_events(delta)

	# Auto-trigger tiba di Pos Sektor IV saat pemain mendekati rumah pos di Chapter 1
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not QuestManager.ch1_arrived_post:
		if Vector2(player.global_position.x, player.global_position.z).length() < 9.5:
			QuestManager.handle_story_action("arrive_post")

	# Hari 2: klakson mobil kurir & notifikasi paket suplai 5 detik setelah cutscene antena
	if _day2_supply_delay_timer > 0.0 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		_day2_supply_delay_timer -= delta
		if _day2_supply_delay_timer <= 0.0:
			_day2_supply_delay_timer = -1.0
			QuestManager.ch1_day2_supply_notified = true
			AudioManager.play_sfx("res://assets/audio/sfx/car_horn_distant.ogg", -4.0, 0.02)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day2_supply_arrive.ogg", -1.2)
			GameManager.push_notification("Suara Klakson di Jalan Raya", "Bima: \"Eh, suara klakson mobil? Kayaknya paket suplai baru aja diturunin di pinggir jalan. Coba cek ke depan deh.\"", 5.0)
			QuestManager.quest_updated.emit()

	# Deteksi perempatan tanpa tanda di Hutan Larangan P.T. (menghadap +Z: Kiri = +X, Lurus = +Z, Kanan = -X)
	_fork_trigger_cooldown = maxf(0.0, _fork_trigger_cooldown - delta)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST:
		var fp: Vector3 = player.global_position
		if fp.z > 52.0 and fp.z < 76.0 and absf(fp.x) < 16.0:
			if not _ch2_in_fork_zone:
				_ch2_in_fork_zone = true
				_ch2_fork_visits += 1
				if _ch2_fork_visits == 1 and not AudioManager.is_voice_playing():
					if GameManager.ch2_day_patrol_mode:
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day3_fork_sign.ogg", -1.0)
						GameManager.push_notification("Pertigaan Jalur Patroli", "Bima: \"Nah, ini pertigaan jalur sektor dalam. Papan penunjuknya masih kebaca jelas. Tinggal susuri satu per satu buat cek kondisi patok batasnya.\"", 6.5)
					else:
						AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2_fork_1.ogg", -1.2)
						GameManager.push_notification("Pertigaan Hutan Larangan", "Bima: \"Lho, jalannya bercabang tiga? Di peta dinas nggak ada persimpangan ini. Coba cek satu-satu deh.\"", 4.5)
				elif _ch2_fork_visits == 2 and not AudioManager.is_voice_playing():
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2_fork_2.ogg", -1.2)
					GameManager.push_notification("Pertigaan Hutan Larangan", "Bima: \"Balik ke pertigaan lagi. Oke, tinggal cek jalur yang belum aku lewatin.\"", 4.0)
		elif fp.z < 42.0:
			_ch2_in_fork_zone = false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST and _fork_trigger_cooldown <= 0.0:
		var pp: Vector3 = player.global_position
		if pp.x > 21.0 and pp.z > 71.0:
			_fork_trigger_cooldown = 2.5
			GameManager.choose_forest_branch("left")
			return
		elif pp.x < -21.0 and pp.z > 71.0:
			_fork_trigger_cooldown = 2.5
			GameManager.choose_forest_branch("right")
			return
		elif absf(pp.x) < 9.5 and pp.z > 81.0:
			_fork_trigger_cooldown = 2.5
			GameManager.choose_forest_branch("straight")
			return

	# Mekanik Stealth/Sneak di Gua Labirin & Event Kabut Gelap Tiba-Tiba (Hutan Larangan Ch 2 & Stasiun Loko Ch 4!)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and not GameManager.ch2_day_patrol_mode:
		_update_cave_stealth(delta)
		_update_blackout_fog_event(delta)
		_update_ch2_monsters(delta)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4 and QuestManager.ch4_chase_completed and (_ch4_chase == null or not _ch4_chase.active):
		_update_blackout_fog_event(delta)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5 and GameManager.ch5_sub_zone == GameManager.Ch5SubZone.POS_INDUK_HUB and QuestManager.ch5_blackout_active:
		_update_ch5_blackout_entity(delta)
	_update_combat_dodge_qte(delta)
	_update_ch7_stalkers(delta)
	_update_dynamic_npcs(delta)
	_update_phantom_apparitions(delta)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		_update_ch2b_bridge_and_wind(delta)

	# Flow Theory: soft-hint monolog Bima otomatis jika pemain tersesat > 55 detik
	_update_flow_soft_hint(delta)

	# Jumpscare malam (> 20:00) jika keluar dari jalan setapak ke tanah rerumputan!
	_update_night_grass_jumpscare(delta)

	# Suara horor ambien berkala — HANYA aktif di malam hari / fase horor (nol horor di siang hari!)
	if GameManager.is_peaceful_daytime() or GameManager.get_night_factor() < 0.45:
		_ambient_scare_timer = maxf(_ambient_scare_timer, 15.0)
	else:
		_ambient_scare_timer -= delta
		if _ambient_scare_timer <= 0.0:
			_ambient_scare_timer = randf_range(26.0, 44.0)
			var scares: Array[String] = [
				"res://assets/audio/sfx/ghost_whisper_far.ogg",
				"res://assets/audio/sfx/ghost_knock_door.ogg",
				"res://assets/audio/sfx/ghost_scratch_wood.ogg",
				"res://assets/audio/sfx/ghost_footstep_rush.ogg",
				"res://assets/audio/sfx/kentongan.ogg",
			]
			AudioManager.play_sfx(scares[randi() % scares.size()], -12.0, 0.08)


func _get_north_gate_origin() -> Vector3:
	var gy: float = TerrainBuilder.height_at(0.0, -78.0, false)
	return Vector3(0.0, gy, -78.0)


func _ensure_menu_diorama() -> void:
	if not _menu_diorama.is_empty():
		var existing: Node3D = _menu_diorama.get("root", null) as Node3D
		if is_instance_valid(existing):
			return
	# Ringan: hanya efek badai petir (DirectionalLight3D + siluet kilat bercabang) di atas Halaman Utara Pos Sektor IV yang asli!
	var gate_pos: Vector3 = _get_north_gate_origin()
	var root: Node3D = Node3D.new()
	root.name = "MainMenuNorthStormFX"
	root.position = gate_pos
	add_child(root)

	var lightning_light: DirectionalLight3D = DirectionalLight3D.new()
	lightning_light.name = "MenuLightningFlashLight"
	lightning_light.light_color = Color(0.76, 0.88, 1.0)
	lightning_light.light_energy = 0.0
	lightning_light.shadow_enabled = false
	lightning_light.rotation_degrees = Vector3(-40.0, 16.0, 0.0)
	root.add_child(lightning_light)

	var lightning_bolt: Node3D = MenuDioramaBuilder.build_lightning_bolt()
	lightning_bolt.position = Vector3(8.0, 20.0, -52.0)
	lightning_bolt.visible = false
	root.add_child(lightning_bolt)

	_menu_diorama = {
		"root": root,
		"lightning_light": lightning_light,
		"lightning_bolt": lightning_bolt,
	}


func _on_menu_gate_transition_requested(on_done: Callable) -> void:
	if _menu_gate_transition_active:
		return
	_ensure_menu_diorama()
	var diorama_root: Node3D = _menu_diorama.get("root", null) as Node3D
	if is_instance_valid(diorama_root):
		diorama_root.visible = true
	_menu_gate_transition_active = true
	_menu_gate_transition_t = 0.0
	_menu_gate_transition_cb = on_done
	_menu_gate_transition_fired = false
	AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -11.0, 0.05)


func _update_menu_gate_transition(delta: float) -> void:
	_menu_gate_transition_t += delta
	var dur: float = 1.70
	var t: float = clampf(_menu_gate_transition_t / dur, 0.0, 1.0)
	var ease_t: float = t * t * (3.0 - 2.0 * t)
	var cam_z: float = lerpf(-66.4, -84.5, ease_t)
	var ground_y: float = TerrainBuilder.height_at(0.0, cam_z, false)
	var cam_y: float = ground_y + lerpf(2.20, 2.02, ease_t) + sin(t * PI * 3.0) * 0.045 * (1.0 - t * 0.5)
	var gate_y: float = TerrainBuilder.height_at(0.0, -78.0, false)
	var look_start: Vector3 = Vector3(0.0, gate_y + 2.55, -78.5)
	var look_end: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, -96.0, false) + 2.05, -98.0)
	menu_camera.global_position = Vector3(0.0, cam_y, cam_z)
	menu_camera.look_at(look_start.lerp(look_end, ease_t), Vector3.UP)
	menu_camera.fov = lerpf(56.0, 46.0, ease_t)
	var fade_a: float = clampf((t - 0.42) / 0.54, 0.0, 1.0)
	if mobile_hud != null and mobile_hud.has_method("set_menu_fade_alpha"):
		mobile_hud.call("set_menu_fade_alpha", fade_a)
	if t >= 1.0 and not _menu_gate_transition_fired:
		_menu_gate_transition_fired = true
		var cb: Callable = _menu_gate_transition_cb
		_menu_gate_transition_cb = Callable()
		if cb.is_valid():
			_fire_cb_with_loading(cb)


func _fire_cb_with_loading(cb: Callable) -> void:
	if _title_card != null:
		_title_card.show_loading()
		await get_tree().process_frame
		await get_tree().process_frame
	if cb.is_valid():
		cb.call()
	if _title_card != null and not _title_card.is_active():
		_title_card.hide_loading()


func _update_menu_diorama_and_storm(delta: float) -> void:
	_ensure_menu_diorama()
	var diorama_root: Node3D = _menu_diorama.get("root", null) as Node3D
	if is_instance_valid(diorama_root) and not diorama_root.visible:
		diorama_root.visible = true

	# Animasi lentera gantung asli di Gerbang Utara Pos Sektor IV (berayun kena angin hujan & kerlip api)
	if world_root != null:
		var lantern_pivot: Node3D = world_root.get_node_or_null("GateHangingLanternPivot") as Node3D
		if is_instance_valid(lantern_pivot):
			lantern_pivot.rotation.z = sin(_menu_time * 1.55) * 0.09 + sin(_menu_time * 3.2) * 0.03
			lantern_pivot.rotation.x = cos(_menu_time * 1.18) * 0.045
			var l_omni: OmniLight3D = lantern_pivot.get_node_or_null("GateHangingLanternLight") as OmniLight3D
			if is_instance_valid(l_omni):
				l_omni.light_energy = 3.25 + sin(_menu_time * 7.3) * 0.25 + sin(_menu_time * 13.7) * 0.14

	# Ritme petir badai realistis (multi-pulse flash + siluet kilat bercabang + jeda suara guntur fisik)
	var bolt: Node3D = _menu_diorama.get("lightning_bolt", null) as Node3D
	if _menu_lightning_phase == 0:
		_menu_lightning_timer -= delta
		_menu_lightning_flash = maxf(0.0, _menu_lightning_flash - delta * 4.5)
		if is_instance_valid(bolt):
			bolt.visible = false
		if _menu_lightning_timer <= 0.0:
			_menu_lightning_timer = randf_range(6.8, 16.5)
			_menu_lightning_double = (randf() < 0.68)
			_menu_thunder_close = (randf() < 0.55)
			_menu_thunder_delay = randf_range(0.32, 0.78) if _menu_thunder_close else randf_range(1.05, 1.95)
			_menu_lightning_phase = 1 if _menu_lightning_double else 3
			_menu_lightning_phase_t = 0.0
			if is_instance_valid(bolt):
				bolt.position = Vector3(randf_range(-16.0, 16.0), randf_range(17.5, 22.0), -52.0)
				bolt.rotation.z = randf_range(-0.14, 0.14)
				bolt.scale.x = -1.0 if randf() < 0.5 else 1.0
	elif _menu_lightning_phase == 1:
		_menu_lightning_phase_t += delta
		_menu_lightning_flash = 0.62
		if is_instance_valid(bolt):
			bolt.visible = _menu_thunder_close
		if _menu_lightning_phase_t >= 0.06:
			_menu_lightning_phase = 2
			_menu_lightning_phase_t = 0.0
	elif _menu_lightning_phase == 2:
		_menu_lightning_phase_t += delta
		_menu_lightning_flash = 0.08
		if is_instance_valid(bolt):
			bolt.visible = false
		if _menu_lightning_phase_t >= 0.075:
			_menu_lightning_phase = 3
			_menu_lightning_phase_t = 0.0
	elif _menu_lightning_phase == 3:
		_menu_lightning_phase_t += delta
		_menu_lightning_flash = 1.0 if _menu_thunder_close else 0.78
		if is_instance_valid(bolt):
			bolt.visible = true
		if _menu_lightning_phase_t >= 0.14:
			_menu_lightning_phase = 4
			_menu_lightning_phase_t = 0.0
	elif _menu_lightning_phase == 4:
		if is_instance_valid(bolt):
			bolt.visible = false
		_menu_lightning_flash = maxf(0.0, _menu_lightning_flash - delta * 3.6)
		if _menu_lightning_flash <= 0.01:
			_menu_lightning_flash = 0.0
			_menu_lightning_phase = 0

	var l_light: DirectionalLight3D = _menu_diorama.get("lightning_light", null) as DirectionalLight3D
	if is_instance_valid(l_light):
		l_light.light_energy = _menu_lightning_flash * (3.6 if _menu_thunder_close else 2.2)

	if _menu_thunder_delay >= 0.0:
		_menu_thunder_delay -= delta
		if _menu_thunder_delay <= 0.0:
			_menu_thunder_delay = -1.0
			if _menu_thunder_close:
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_thunder_close.ogg", -4.5, 0.07, "res://assets/audio/sfx/sfx_thunder_rumble.ogg")
			else:
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_thunder_rumble.ogg", -7.5, 0.08, "res://assets/audio/sfx/sfx_thunder_close.ogg")


func _animate_menu_camera() -> void:
	var sway: float = sin(_menu_time * 0.20)
	var drift: float = cos(_menu_time * 0.13)
	var cx: float = sway * 0.45
	var cz: float = -66.4 + drift * 0.35
	var cy: float = TerrainBuilder.height_at(cx, cz, false) + 2.20 + sin(_menu_time * 0.28) * 0.055
	var gate_y: float = TerrainBuilder.height_at(0.0, -78.0, false)
	var target: Vector3 = Vector3(sway * 0.12, gate_y + 1.85, -78.5)
	menu_camera.fov = 56.0
	menu_camera.global_position = Vector3(cx, cy, cz)
	menu_camera.look_at(target, Vector3.UP)
	menu_camera.rotate_object_local(Vector3.FORWARD, sin(_menu_time * 0.14) * 0.004)


func _update_atmosphere(_delta: float) -> void:
	var env: Environment = world_env.environment
	if env == null:
		return

	var bench_active: bool = (_benchmark_runner != null and _benchmark_runner.active)
	var urgent_atmo: bool = _menu_lightning_flash > 0.01 or _lightning_flash > 0.01 or _blackout_factor > 0.001
	_atmo_update_accum += _delta
	var atmo_interval: float = 0.08 if _is_mobile_platform else 0.05
	if not urgent_atmo and _atmo_update_accum < atmo_interval:
		_sky_update_accum += _delta
		return
	_atmo_update_accum = 0.0
	var in_menu: bool = (GameManager.state == GameManager.GameState.MAIN_MENU) and not bench_active
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
	var is_day_patrol: bool = (is_ch2 and GameManager.ch2_day_patrol_mode)
	var is_ch3: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3)
	var is_ch4_plus: bool = (int(GameManager.current_chapter) >= 4 and int(GameManager.current_chapter) <= 7)
	var has_cave_here: bool = is_ch2 and not is_day_patrol and (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0)
	var in_cave: bool = (not in_menu) and has_cave_here and player.global_position.z >= 81.5 and absf(player.global_position.x) < 22.0

	var active_hour: float = 23.4 if in_menu else GameManager.hour_of_day
	if not in_menu and is_ch2:
		active_hour = fmod(GameManager.hour_of_day, 24.0)

	var solar_angle: float = ((active_hour - 6.0) / 24.0) * TAU
	var sun_dir: Vector3 = Vector3(
		cos(solar_angle) * 0.82 + 0.24,
		minf(sin(solar_angle), 0.68),
		-0.56
	).normalized()
	var moon_dir: Vector3 = (-sun_dir).normalized()

	var sun_elev: float = sun_dir.y
	var day_factor: float = clampf((sun_elev + 0.08) / 0.36, 0.0, 1.0)
	if not in_menu and is_ch2 and not is_day_patrol:
		day_factor *= 0.25

	var sunset_factor: float = clampf(1.0 - absf(sun_elev - 0.05) / 0.24, 0.0, 1.0)
	if not in_menu and is_ch2 and not is_day_patrol:
		sunset_factor *= 0.35

	var use_simple_bg: bool = GameManager.gfx_low_fx and not in_menu
	var want_bg_mode: Environment.BGMode = Environment.BG_COLOR if use_simple_bg else Environment.BG_SKY
	if env.background_mode != want_bg_mode:
		env.background_mode = want_bg_mode
	_sky_update_accum += _delta
	var sky_interval: float = 0.20 if _is_mobile_platform else 0.12
	var do_sky_sync: bool = (_sky_update_accum >= sky_interval)
	if do_sky_sync:
		_sky_update_accum = 0.0
	if _sky_mat != null and do_sky_sync and not use_simple_bg:
		_sky_mat.set_shader_parameter("sun_dir", sun_dir)
		_sky_mat.set_shader_parameter("moon_dir", moon_dir)
		_sky_mat.set_shader_parameter("day_factor", day_factor)
		_sky_mat.set_shader_parameter("sunset_factor", sunset_factor)
		_sky_mat.set_shader_parameter("cloud_coverage", 0.68 if (is_ch2 and not is_day_patrol) else 0.56)

	var use_moon_light: bool = (sun_elev < -0.02)
	var light_dir: Vector3 = moon_dir if use_moon_light else sun_dir
	if light_dir.y < 0.14:
		light_dir.y = 0.14
		light_dir = light_dir.normalized()
	if light_dir.distance_squared_to(_last_sun_dir) > 0.00001:
		_last_sun_dir = light_dir
		sun_light.look_at_from_position(light_dir * 30.0, Vector3.ZERO, Vector3.UP)

	var day_light_col: Color = Color(1.0, 0.93, 0.82)
	var sunset_light_col: Color = Color(1.0, 0.58, 0.30)
	var moon_light_col: Color = Color(0.46, 0.58, 0.78)
	var active_light_col: Color = moon_light_col.lerp(day_light_col, day_factor).lerp(sunset_light_col, sunset_factor * 0.78)
	var is_peaceful_day: bool = (not in_menu and not in_cave and GameManager.is_peaceful_daytime())
	if is_peaceful_day:
		GameManager.horror_tension = 0.0
	var is_uneasy_wp: bool = (not in_menu and GameManager.world_phase == GameManager.WorldPhase.UNEASY)
	var is_silent_wp: bool = (not in_menu and GameManager.world_phase == GameManager.WorldPhase.SILENT)
	var wp_sun_scale: float = 0.76 if (is_silent_wp and day_factor > 0.25) else (0.86 if (is_uneasy_wp and day_factor > 0.25) else 1.0)
	sun_light.light_color = active_light_col.lerp(Color(0.76, 0.80, 0.84), (0.35 if is_silent_wp else (0.18 if is_uneasy_wp else 0.0)) * day_factor)
	sun_light.light_energy = (0.08 if in_cave else (lerpf(0.28, 1.44, day_factor) * wp_sun_scale * (0.55 if (not in_menu and is_ch2 and not is_day_patrol) else 1.0)))

	var day_amb: Color = Color(0.52, 0.60, 0.66) if is_peaceful_day else Color(0.46, 0.54, 0.62)
	var sunset_amb: Color = Color(0.48, 0.37, 0.33)
	var night_amb: Color = Color(0.14, 0.19, 0.28)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if (in_cave or use_simple_bg) else Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.0 if (in_cave or use_simple_bg) else lerpf(0.25, 0.68, day_factor)
	env.ambient_light_color = Color(0.08, 0.09, 0.10) if in_cave else night_amb.lerp(day_amb, day_factor).lerp(sunset_amb, sunset_factor * 0.65)
	env.ambient_light_energy = 0.24 if in_cave else lerpf(0.28, 0.78 if is_peaceful_day else 0.68, day_factor)
	var is_vk_atmo: bool = GameManager.is_active_vulkan_renderer()
	env.fog_sun_scatter = 0.0 if in_cave else lerpf(0.05 if is_vk_atmo else 0.04, (0.24 if is_vk_atmo else 0.18) if is_peaceful_day else (0.18 if is_vk_atmo else 0.14), day_factor)
	env.fog_aerial_perspective = 0.0 if in_cave else lerpf(0.0, 0.30 if is_vk_atmo else 0.24, day_factor)
	env.adjustment_contrast = lerpf(1.05, 1.06, day_factor) if is_vk_atmo else lerpf(1.04, 1.05, day_factor)
	env.adjustment_saturation = lerpf(0.92, 0.98 if is_peaceful_day else 0.86, day_factor) if is_vk_atmo else lerpf(0.96, 1.08 if is_peaceful_day else 0.88, day_factor)
	env.adjustment_brightness = lerpf(1.00, 1.02 if is_peaceful_day else 1.00, day_factor) if is_vk_atmo else lerpf(1.0, 1.04 if is_peaceful_day else 1.02, day_factor)
	if _post_fx_mat != null:
		var pfx_day: float = 0.0 if in_cave else day_factor * (1.0 if is_peaceful_day else 0.92)
		var pfx_vig: float = lerpf(0.18, 0.05 if is_peaceful_day else 0.20, day_factor)
		var low_hp_stress: float = clampf((35.0 - GameManager.health) / 35.0, 0.0, 1.0) * 0.72
		var stress_fx: float = 0.0 if (in_menu or bench_active or is_peaceful_day) else clampf(maxf(GameManager.horror_tension, low_hp_stress), 0.0, 1.0)
		if absf(pfx_day - _last_pfx_day) > 0.003:
			_last_pfx_day = pfx_day
			_post_fx_mat.set_shader_parameter("day_grade_mix", pfx_day)
		if absf(pfx_vig - _last_pfx_vig) > 0.003:
			_last_pfx_vig = pfx_vig
			_post_fx_mat.set_shader_parameter("vignette_strength", pfx_vig)
		if absf(stress_fx - _last_pfx_ten) > 0.003:
			_last_pfx_ten = stress_fx
			_post_fx_mat.set_shader_parameter("tension_amount", stress_fx)

	var day_fog_col: Color = Color(0.54, 0.66, 0.74) if is_peaceful_day else Color(0.32, 0.39, 0.43)
	var sunset_fog_col: Color = Color(0.68, 0.44, 0.32)
	var night_fog_col: Color = Color(0.05, 0.075, 0.11)
	if is_ch2 and not in_menu and not is_day_patrol:
		match GameManager.ch2_zone:
			GameManager.ForestZone.JURANG_AKAR:
				night_fog_col = Color(0.055, 0.062, 0.064)
			GameManager.ForestZone.RAWA_KABUT:
				night_fog_col = Color(0.062, 0.074, 0.068)
			GameManager.ForestZone.RIMBA_PEMBALAK:
				night_fog_col = Color(0.075, 0.07, 0.065)
	env.fog_light_color = Color(0.03, 0.035, 0.04) if in_cave else night_fog_col.lerp(day_fog_col, day_factor).lerp(sunset_fog_col, sunset_factor * 0.75)

	var is_kalirejo_vista: bool = (not in_menu and (
		(GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS))
		or (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5 and GameManager.ch5_sub_zone == GameManager.Ch5SubZone.POS_INDUK_HUB)
	))
	var kalirejo_day_fog: float = 0.0046 if is_silent_wp else (0.0028 if is_uneasy_wp else 0.00145)
	var day_fog_target: float = kalirejo_day_fog if (is_peaceful_day and is_kalirejo_vista) else (0.0042 if is_peaceful_day else (0.0068 if is_kalirejo_vista else 0.0155))
	var base_fog: float = lerpf(0.034, day_fog_target, day_factor)
	var is_ch1_play: bool = (not in_menu and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1)
	var is_rainy_night: bool = is_ch1_play and (
		(GameManager.current_day == 4 and active_hour >= 19.5)
		or (GameManager.current_day == 5 and active_hour >= 19.5)
		or (GameManager.current_day >= 7 and active_hour >= 19.5)
		or (_story_cs_active and (_story_cs_id == "day4_rain_watch" or _story_cs_id == "day5_night_terror"))
	)
	if in_menu:
		base_fog = 0.028
	elif in_cave:
		base_fog = 0.048 + GameManager.horror_tension * 0.012
	elif is_ch2:
		if is_day_patrol:
			base_fog = 0.0072
		else:
			base_fog = 0.040 + GameManager.horror_tension * 0.010
			if GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT:
				base_fog += 0.012
	elif is_ch1_play:
		# Embun pekat di pagi hari (Hari 2 - Hari 7, jam 06:00 - 10:30 WIB)
		if GameManager.current_day >= 2 and active_hour >= 5.5 and active_hour < 10.5:
			var morning_mist: float = clampf((10.5 - active_hour) / 3.0, 0.0, 1.0)
			var day_mist_boost: float = 1.0 + clampf(float(GameManager.current_day - 2) * 0.12, 0.0, 0.45)
			base_fog += morning_mist * 0.022 * day_mist_boost
			env.fog_light_color = env.fog_light_color.lerp(Color(0.46, 0.52, 0.56), morning_mist * 0.62)
		# Monolog pagi Hari ke-5 (tanpa cutscene) menjelaskan alasan Bima harus ke Kantor Dinas menemui Pak Hendra soal Pak Darma
		if GameManager.current_day == 5 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV and not QuestManager.ch1_day5_office_visited and not QuestManager.ch1_day5_office_monologue_done:
			if GameManager.state == GameManager.GameState.PLAYING and not _intro_active and not _story_cs_active and (_title_card == null or not _title_card.is_active()) and not AudioManager.is_voice_playing():
				QuestManager.ch1_day5_office_monologue_done = true
				AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_office_plan.ogg", -1.2)
				GameManager.push_notification("Gumaman Bima", "\"Oh iya, mumpung pagi ini masih ada bus, habis cek antena aku harus ke kantor dinas deh. Kemarin aku janji sama Sari dan Jaka mau tanyain langsung ke Pak Hendra soal Pak Darma.\"", 11.5)
	var ch2_drizzle: float = 0.0
	if is_ch2 and not is_day_patrol and not in_menu and not in_cave and GameManager.ch2_zone == GameManager.ForestZone.LOOP_FOREST and GameManager.ch2_loop_count == 0:
		# Gerimis sisa badai Hari 7 di pintu masuk Hutan Larangan (z=-108), lalu reda mendadak saat masuk lebih dalam (z>=-58)
		ch2_drizzle = clampf((-58.0 - player.global_position.z) / 48.0, 0.0, 1.0) * 0.48
		if not _ch2_rain_fade_voiced and GameManager.state == GameManager.GameState.PLAYING and not _intro_active and not _story_cs_active and (_title_card == null or not _title_card.is_active()) and player.global_position.z >= -78.0:
			_ch2_rain_fade_voiced = true
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2_rain_fade.ogg")
			GameManager.push_notification("Gumaman Bima", "\"Aneh... baru beberapa langkah masuk hutan, hujannya langsung reda sendiri. Malah jadi sunyi banget begini...\"", 6.5)

	var rain_intensity: float = 0.94 if in_menu else (1.0 if is_rainy_night else ch2_drizzle)
	if not in_menu:
		if GameManager.debug_rain_override == 1:
			rain_intensity = 1.0
		elif GameManager.debug_rain_override == 0:
			rain_intensity = 0.0
	if _sky_mat != null and do_sky_sync and not use_simple_bg:
		_sky_mat.set_shader_parameter("rain_darken", rain_intensity)
	if rain_intensity > 0.01:
		base_fog += 0.016 * rain_intensity
		sun_light.light_energy *= lerpf(1.0, 0.42, rain_intensity)
		env.ambient_light_energy *= lerpf(1.0, 0.48, rain_intensity)
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.032, 0.045, 0.068), rain_intensity * 0.72)
		env.fog_light_color = env.fog_light_color.lerp(Color(0.018, 0.028, 0.044), rain_intensity * 0.80)
		env.tonemap_exposure = lerpf(1.0, 0.94, rain_intensity)
		if _sky_mat != null and do_sky_sync and not use_simple_bg:
			_sky_mat.set_shader_parameter("cloud_coverage", lerpf(0.68, 0.96, rain_intensity))
	else:
		env.tonemap_exposure = lerpf(1.0, 0.96, day_factor)
	if _ch4_chase != null and _ch4_chase.active:
		# Angkat cahaya bulan & visibilitas kabut saat adegan kejar-kejaran Bab 4 agar jalur dan rintangan terbaca jelas
		sun_light.light_energy = maxf(sun_light.light_energy, 0.76)
		sun_light.light_color = Color(0.70, 0.80, 0.95)
		env.ambient_light_energy = maxf(env.ambient_light_energy, 0.64)
		env.ambient_light_color = Color(0.24, 0.30, 0.38)
		base_fog = minf(base_fog, 0.018)
		env.fog_light_color = Color(0.13, 0.17, 0.23)
		env.tonemap_exposure = 1.15
	if in_menu and _menu_lightning_flash > 0.01:
		env.ambient_light_energy += _menu_lightning_flash * 0.58
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.46, 0.58, 0.78), _menu_lightning_flash * 0.72)
		env.fog_light_color = env.fog_light_color.lerp(Color(0.32, 0.42, 0.58), _menu_lightning_flash * 0.65)
		sun_light.light_energy += _menu_lightning_flash * 1.15
		sun_light.light_color = sun_light.light_color.lerp(Color(0.80, 0.90, 1.0), _menu_lightning_flash * 0.75)
	_last_rain_intensity = rain_intensity
	var target_wet: float = (0.35 if in_menu else rain_intensity)
	var menu_transition: bool = (_last_wet_in_menu != in_menu)
	_last_wet_in_menu = in_menu
	if in_menu or menu_transition or WorldBuilder.needs_wetness_resync():
		_surface_wetness = target_wet
		WorldBuilder.set_rain_wetness(_surface_wetness, true)
	else:
		var wet_rate: float = 0.10 if target_wet > _surface_wetness else 0.05
		_surface_wetness = move_toward(_surface_wetness, target_wet, maxf(_delta, 0.05) * wet_rate)
		WorldBuilder.set_rain_wetness(_surface_wetness, false)
	_update_rain_weather(_delta, rain_intensity)
	_update_forest_atmosphere_particles(_delta, rain_intensity)
	var is_ch4_explore: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4 and QuestManager.ch4_chase_completed and (_ch4_chase == null or not _ch4_chase.active))
	var blk: float = _blackout_factor if ((is_ch2 or is_ch4_explore) and not in_menu and not in_cave) else 0.0
	if blk > 0.001:
		sun_light.light_energy = lerpf(sun_light.light_energy, 0.0, blk)
		env.ambient_light_energy = lerpf(env.ambient_light_energy, 0.015, blk)
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.01, 0.012, 0.015), blk)
		env.fog_light_color = env.fog_light_color.lerp(Color(0.006, 0.008, 0.010), blk)
		base_fog = lerpf(base_fog, 0.095, blk)
	env.fog_density = base_fog + sin(_menu_time * 0.35) * 0.0006
	# Jaga agar kabut malam tidak menghapus detail awan, bulan, dan bintang di langit (kecuali saat Kabut Gelap Total!)
	env.fog_sky_affect = lerpf(0.48 if (in_cave or (is_ch2 and GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT)) else 0.36, 1.0, blk)
	if use_simple_bg:
		env.background_color = env.fog_light_color

	var is_ch2b_env: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B)
	if is_ch2b_env and not in_menu:
		# Atmosfer Jalur Jurang Kabut (Bab 2B): cahaya bulan pegunungan sejuk + kabut jurang lembut agar jembatan & dasar jurang terlihat detail
		sun_light.light_color = Color(0.50, 0.60, 0.80)
		sun_light.light_energy = 0.25
		env.ambient_light_color = Color(0.09, 0.115, 0.155)
		env.ambient_light_energy = 0.23
		env.fog_light_color = Color(0.055, 0.078, 0.108)
		env.fog_density = 0.0185 + sin(_menu_time * 0.28) * 0.0006
		env.fog_sky_affect = 0.34
	elif is_ch3 and not in_menu:
		# Atmosfer Desa Kosong Dukuh Sela: gelap pekat, kabut lembap rendah, minim cahaya (andalkan senter Bima!)
		sun_light.light_color = Color(0.38, 0.48, 0.68)
		sun_light.light_energy = 0.16
		env.ambient_light_color = Color(0.06, 0.08, 0.11)
		env.ambient_light_energy = 0.15
		env.fog_light_color = Color(0.04, 0.055, 0.07)
		var near_seal: float = clampf((-player.global_position.z - 42.0) / 30.0, 0.0, 1.0)
		env.fog_density = 0.036 + GameManager.horror_tension * 0.010 + near_seal * 0.012 + sin(_menu_time * 0.32) * 0.0008
		env.fog_sky_affect = 0.42
		var p_pos_ch3: Vector3 = player.global_position if (player != null and is_instance_valid(player)) else Vector3.ZERO
		var ch3_l_max_sq: float = 676.0 if _is_mobile_platform else 999999.0
		for li: int in range(_ch3_lanterns.size()):
			var vl: OmniLight3D = _ch3_lanterns[li]
			if is_instance_valid(vl):
				if vl.global_position.distance_squared_to(p_pos_ch3) > ch3_l_max_sq:
					vl.light_energy = 0.0
				else:
					var lf: float = 0.72 + 0.28 * sin(_menu_time * (5.2 + float(li) * 2.1)) * sin(_menu_time * 1.9 + float(li))
					vl.light_energy = (1.35 if li < 2 else 1.25) * lf
	elif is_ch4_plus and not in_menu:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
			# Stasiun Loko Tua: berkabut sedang-tebal, abu-biru dingin (lebih jernih saat chase agar 4 karakter & indikator terbaca jelas)
			var chasing_ch4: bool = (_ch4_chase != null and _ch4_chase.active)
			sun_light.light_color = Color(0.46, 0.54, 0.68) if chasing_ch4 else Color(0.42, 0.50, 0.64)
			sun_light.light_energy = 0.30 if chasing_ch4 else 0.22
			env.ambient_light_color = Color(0.10, 0.12, 0.16) if chasing_ch4 else Color(0.08, 0.10, 0.13)
			env.ambient_light_energy = 0.28 if chasing_ch4 else 0.20
			env.fog_light_color = Color(0.06, 0.08, 0.105)
			env.fog_density = 0.024 if chasing_ch4 else (0.042 + GameManager.horror_tension * 0.010 + sin(_menu_time * 0.28) * 0.0009)
			env.fog_sky_affect = 0.36 if chasing_ch4 else 0.48
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
			var bo: bool = QuestManager.ch5_blackout_active
			sun_light.light_color = Color(0.28, 0.34, 0.46) if bo else Color(0.38, 0.46, 0.62)
			sun_light.light_energy = 0.08 if bo else 0.18
			env.ambient_light_color = Color(0.03, 0.035, 0.05) if bo else Color(0.07, 0.09, 0.12)
			env.ambient_light_energy = 0.07 if bo else 0.20
			env.fog_light_color = Color(0.025, 0.03, 0.045) if bo else Color(0.045, 0.06, 0.08)
			env.fog_density = 0.038 if bo else 0.029
			env.fog_sky_affect = 0.44
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
			# Rawa Paku Bumi: kabut merah-kelabu pekat
			sun_light.light_color = Color(0.46, 0.30, 0.32)
			sun_light.light_energy = 0.16
			env.ambient_light_color = Color(0.08, 0.055, 0.06)
			env.ambient_light_energy = 0.16
			env.fog_light_color = Color(0.085, 0.042, 0.042)
			env.fog_density = 0.044 + GameManager.horror_tension * 0.010 + sin(_menu_time * 0.28) * 0.0008
			env.fog_sky_affect = 0.50
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
			var dawn7: bool = (GameManager.state == GameManager.GameState.ENDING and GameManager.ending_type == "break_pact")
			if dawn7:
				# True Ending: fajar keemasan hangat menyingsing di atas Wono Peteng
				sun_light.light_color = Color(1.0, 0.74, 0.46)
				sun_light.light_energy = 0.95
				env.ambient_light_color = Color(0.48, 0.40, 0.34)
				env.ambient_light_energy = 0.55
				env.fog_light_color = Color(0.78, 0.56, 0.40)
				env.fog_density = 0.011
				env.fog_sky_affect = 0.24
			else:
				# Klimaks: kabut pekat kelabu-merah tua redup
				sun_light.light_color = Color(0.36, 0.32, 0.30)
				sun_light.light_energy = 0.14
				env.ambient_light_color = Color(0.07, 0.05, 0.06)
				env.ambient_light_energy = 0.15
				env.fog_light_color = Color(0.07, 0.035, 0.035)
				env.fog_density = 0.046 + GameManager.horror_tension * 0.010 + sin(_menu_time * 0.31) * 0.0009
				env.fog_sky_affect = 0.52
		else:
			sun_light.light_color = Color(0.36, 0.44, 0.64)
			sun_light.light_energy = 0.18
			env.ambient_light_color = Color(0.06, 0.08, 0.12)
			env.ambient_light_energy = 0.16
			env.fog_light_color = Color(0.035, 0.05, 0.075)
			env.fog_density = 0.032 + GameManager.horror_tension * 0.010 + sin(_menu_time * 0.30) * 0.0008
			env.fog_sky_affect = 0.42
	else:
		var power_dead: bool = QuestManager.is_genset_sabotaged() or (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day >= 6 and not QuestManager.ch1_genset_running)
		var genset_mult: float = 0.0 if power_dead else (1.65 if QuestManager.ch1_genset_running else 0.55)
		var flicker: float = 1.0 + sin(_menu_time * 13.0) * 0.05
		var p_pos_hl: Vector3 = player.global_position if (player != null and is_instance_valid(player)) else Vector3.ZERO
		var hl_max_sq: float = 676.0 if GameManager.gfx_low_fx else (1296.0 if _is_mobile_platform else 999999.0)
		for i: int in range(_house_lights.size()):
			var l: OmniLight3D = _house_lights[i]
			if is_instance_valid(l):
				var far_culled: bool = l.global_position.distance_squared_to(p_pos_hl) > hl_max_sq
				if power_dead or far_culled:
					l.light_energy = 0.0
				else:
					var anom_flk: float = (0.15 if (_ch1_anomaly_flicker > 0.0 and randf() < 0.45) else 1.0)
					l.light_energy = (2.1 if i == 0 else 1.5) * genset_mult * flicker * anom_flk

	# Optimasi zero-visual-loss khusus malam pekat (sun_light adalah cahaya bulan redup <= 0.32 di balik kabut):
	# 1) Di Android High, perkecil directional_shadow_max_distance ke 32m saat malam (tanpa mengubah directional_shadow_mode
	#    agar driver GLES3 TIDAK pernah memicu kompilasi ulang varian shader 130-150 ms saat transisi siang/malam!).
	# 2) Matikan sampling cloud_shadow_tex siang yang tak terlihat di gelap malam pada terrain, rumput, pakis, & kanopi pohon.
	var base_sun_energy: float = sun_light.light_energy - (_lightning_flash * 1.45 if _lightning_flash > 0.01 else 0.0)
	var want_night_opt: int = 1 if (base_sun_energy <= 0.32 and not in_menu) else 0
	if want_night_opt != _last_night_render_opt:
		_last_night_render_opt = want_night_opt
		var is_high_opt: bool = GameManager.gfx_shadows_enabled and not GameManager.gfx_low_fx and not GameManager.quality_low
		if is_high_opt and _is_mobile_platform:
			sun_light.directional_shadow_max_distance = 30.0 if want_night_opt == 1 else 44.0
		var cs_on: bool = (want_night_opt == 0) and not GameManager.gfx_low_fx
		if world_root != null:
			var t_mi_opt: MeshInstance3D = world_root.get_node_or_null("TerrainMesh") as MeshInstance3D
			if t_mi_opt != null and t_mi_opt.material_override is ShaderMaterial:
				(t_mi_opt.material_override as ShaderMaterial).set_shader_parameter("cloud_shadow_strength", 0.42 if cs_on else 0.0)
		if forest_spawner != null and forest_spawner.has_method("set_cloud_shadow_enabled"):
			forest_spawner.call("set_cloud_shadow_enabled", cs_on)


func _on_skip_any_cutscene() -> void:
	if _ch4_chase != null and _ch4_chase.active:
		return
	AudioManager.stop_voice()
	if _intro_active:
		_finish_intro_cutscene()
	elif _story_cs_active:
		_finish_story_cutscene()


func _start_story_cutscene(cutscene_id: String) -> void:
	if _intro_active or GameManager.state != GameManager.GameState.PLAYING:
		return
	_story_cs_active = true
	_story_cs_id = cutscene_id
	_story_cs_time = 0.0
	_story_cs_voice_played = false
	_story_cs_beat = 0
	_sleep_waiting_title_card = false
	_sleep_card_shown = false
	_sleep_target_hour = -1.0
	player.input_locked = true
	player.set_sneaking(false)
	player.force_unequip_all()
	if mobile_hud != null and mobile_hud.has_method("close_phone_if_open"):
		mobile_hud.call("close_phone_if_open")
	# Sembunyikan badan FPS Bima (tanpa kepala) di semua cutscene kamera sinematik
	if player != null:
		player.visible = false
	menu_camera.current = true
	player.camera.current = false
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", true)
	if mobile_hud.has_method("set_cutscene_fade"):
		mobile_hud.call("set_cutscene_fade", 0.0)

	var fy: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.18
	var p_pos: Vector3 = player.global_position
	var fwd: Vector3 = -player.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.01:
		fwd = Vector3(0.0, 0.0, -1.0)
	fwd = fwd.normalized()
	var side: Vector3 = player.global_transform.basis.x
	side.y = 0.0
	side = side.normalized()

	var subtitle: String = ""
	_story_cs_duration = 5.2

	match cutscene_id:
		"ch1_hendra_welcome":
			_story_cs_duration = 19.0
			_hendra_choice_branch = ""
			_hendra_phase_time = 0.0
			_hendra_sub_stage = 0
			var hy_ch1: float = TerrainBuilder.height_at(1.55, 7.6, false)
			_hendra_walk_start = Vector3(1.55, hy_ch1, 7.6)
			_story_cs_cam_start = Vector3(0.15, hy_ch1 + 1.62, 10.65)
			_story_cs_cam_end = Vector3(2.45, hy_ch1 + 1.56, 10.15)
			_story_cs_look_start = Vector3(1.55, hy_ch1 + 1.48, 7.6)
			_story_cs_look_end = Vector3(1.45, hy_ch1 + 1.48, 7.6)
			var h_node_w: Node3D = _ch1_hendra.get("node", null) as Node3D
			var h_anim_w: AnimationPlayer = _ch1_hendra.get("anim", null) as AnimationPlayer
			if is_instance_valid(h_node_w):
				h_node_w.visible = true
				h_node_w.global_position = _hendra_walk_start
				h_node_w.rotation.y = deg_to_rad(-14.0)
			WorldBuilder.play_npc_animation(h_anim_w, "talking")
			subtitle = "Pak Hendra: \"Selamat datang di Pos Sektor Empat, Bima. Setelah ini bereskan barangmu di kamar, pelajari buku log di ruang arsip, dan pastikan halaman pos rapi sebelum sore. Jangan lupa nyalakan genset sebelum gelap serta lapor rutin lewat HT setiap malam.\""
		"wait_time_transition":
			_story_cs_duration = 5.4
			_wait_start_hour = GameManager.hour_of_day
			_wait_target_hour = maxf(_wait_start_hour + 0.05, QuestManager.pending_wait_target_hour)
			_wait_ambient_switched = false
			_story_cs_cam_start = menu_camera.global_position if menu_camera.current else player.camera.global_position
			_story_cs_cam_end = _story_cs_cam_start
			_story_cs_look_start = player.global_position + Vector3(0.0, 1.4, -2.5)
			_story_cs_look_end = _story_cs_look_start
			subtitle = QuestManager.pending_wait_label
		"arrive_post":
			_story_cs_duration = 5.5
			_story_cs_cam_start = Vector3(3.8, fy + 2.2, 11.5)
			_story_cs_cam_end = Vector3(-2.6, fy + 2.4, 8.2)
			_story_cs_look_start = Vector3(0.0, fy + 1.9, 1.0)
			_story_cs_look_end = Vector3(0.0, fy + 2.1, 0.5)
			subtitle = "HARI 1 - POS PENGAWASAN SEKTOR IV.\nBima: \"Oh, itu Pos Sektor Empat! Kayaknya Pak Hendra udah nunggu di depan.\""
		"day1_unpack":
			_sync_ch1_day_props()
			_story_cs_duration = 9.0
			_story_cs_cam_start = Vector3(1.15, fy + 1.68, 0.15)
			_story_cs_cam_end = Vector3(2.65, fy + 1.32, 0.45)
			_story_cs_look_start = Vector3(2.35, fy + 0.42, -0.95)
			_story_cs_look_end = Vector3(2.35, fy + 0.35, -0.95)
			subtitle = "Bima: \"Oke, ransel udah rapi. Coba cek HP dulu deh, siapa tahu ada pesan masuk atau catatan tugas.\""
		"day1_clear_logs":
			_story_cs_duration = 7.5
			var b_pos_c: Vector3 = Vector3(p_pos.x, TerrainBuilder.height_at(p_pos.x, p_pos.z, false), p_pos.z)
			_spawn_story_bima(b_pos_c, player.rotation.y + PI, "idle")
			_story_cs_cam_start = b_pos_c + Vector3(0.0, 1.55, 0.0) - fwd * 2.6 + side * 1.7
			_story_cs_cam_end = b_pos_c + Vector3(0.0, 1.85, 0.0) - fwd * 3.0 - side * 1.5
			_story_cs_look_start = b_pos_c + Vector3(0.0, 1.15, 0.0)
			_story_cs_look_end = b_pos_c + Vector3(0.0, 1.25, 0.0)
			subtitle = "Bima: \"Hah, lumayan juga tenaganya. Bikin kopi dulu deh di dapur, biar segeran dikit.\""
		"day1_coffee":
			_story_cs_duration = 8.6
			_story_cs_cam_start = Vector3(-1.35, fy + 1.58, -3.25)
			_story_cs_cam_end = Vector3(-2.15, fy + 1.32, -3.65)
			_story_cs_look_start = Vector3(-2.55, fy + 1.06, -4.56)
			_story_cs_look_end = Vector3(-2.55, fy + 1.08, -4.56)
			subtitle = "Bima: \"Ah, mantap! Lumayan bikin melek. Tugas siang udah kelar... duduk santai bentar deh sambil nunggu sore.\""
		"day1_lock_door":
			_story_cs_duration = 6.0
			_set_main_door_locked_closed()
			_story_cs_cam_start = Vector3(1.15, fy + 1.52, 2.85)
			_story_cs_cam_end = Vector3(-0.75, fy + 1.42, 3.15)
			_story_cs_look_start = Vector3(0.0, fy + 1.15, 4.35)
			_story_cs_look_end = Vector3(0.0, fy + 1.18, 4.35)
			subtitle = "Bima: \"Oke, pintu udah terkunci rapat. Tinggal nunggu jam laporan malam entar lagi.\""
		"day2_door_open":
			_story_cs_duration = 24.0
			_story_cs_cam_start = Vector3(0.95, fy + 0.92, 3.10)
			_story_cs_cam_end = Vector3(-0.85, fy + 1.55, 5.50)
			_story_cs_look_start = Vector3(0.0, fy + 0.22, 4.95)
			_story_cs_look_end = Vector3(0.0, fy + 1.55, 14.5)
			subtitle = "Bima: \"Lho? Ini pintunya kok kebuka? Padahal semalam jelas-jelas udah kukunci rapat. Halo? Ada orang di dalam? Nggak ada siapa-siapa. Tapi ini bekas lumpur sepatu siapa? Aduh, tanganku sampai dingin gini. Aku butuh bikin kopi hangat dulu biar agak tenang, habis itu baru cek patok batas.\""
		"day2_antenna":
			_story_cs_duration = 8.5
			var ant_y: float = TerrainBuilder.height_at(4.85, 2.2, false)
			var darma_y: float = TerrainBuilder.height_at(0.0, -34.0, false)
			# Kamera meluncur keluar ke sisi kanan & naik lalu mengarah lurus ke koridor utara menuju siluet Pak Darma
			_story_cs_cam_start = Vector3(7.4, ant_y + 1.90, 3.6)
			_story_cs_cam_end = Vector3(2.4, ant_y + 2.35, -13.5)
			_story_cs_look_start = Vector3(4.85, ant_y + 1.55, 2.2)
			_story_cs_look_end = Vector3(0.0, darma_y + 1.45, -34.0)
			_spawn_day2_darma_apparition(Vector3(0.0, darma_y, -34.0), Vector3(2.4, darma_y, -13.5))
			subtitle = "Bima: \"Kabel antenanya ketarik lepas. Eh, tunggu! Siapa tuh yang berdiri di balik kabut?! Hei!! ...Kok langsung hilang?!\""
		"first_item_mushroom", "first_item_berry", "first_item_honey", "first_item_resin":
			if is_instance_valid(Interactable.last_interacted_node):
				_cs_deferred_hide_item = Interactable.last_interacted_node
				_cs_deferred_hide_item.set_meta("defer_hide_after_cutscene", true)
				_cs_deferred_hide_item.visible = true
				_cs_deferred_hide_item.collision_layer = 0
				var item_pos: Vector3 = _cs_deferred_hide_item.global_position
				var item_y_off: float = 0.16 if cutscene_id == "first_item_mushroom" else 0.56
				var to_item: Vector3 = item_pos - p_pos
				to_item.y = 0.0
				var item_dir: Vector3 = to_item.normalized() if to_item.length_squared() > 0.01 else fwd
				var item_side: Vector3 = Vector3(-item_dir.z, 0.0, item_dir.x)
				_story_cs_cam_start = item_pos + Vector3(0.0, item_y_off + 0.95, 0.0) - item_dir * 1.85 + item_side * 0.85
				_story_cs_cam_end = item_pos + Vector3(0.0, item_y_off + 0.55, 0.0) - item_dir * 1.15 - item_side * 0.65
				_story_cs_look_start = item_pos + Vector3(0.0, item_y_off, 0.0)
				_story_cs_look_end = item_pos + Vector3(0.0, item_y_off - 0.04, 0.0)
			else:
				_story_cs_cam_start = p_pos + Vector3(0.0, 1.55, 0.0) - fwd * 1.6 + side * 0.9
				_story_cs_cam_end = p_pos + Vector3(0.0, 1.25, 0.0) + fwd * 0.2 - side * 0.7
				_story_cs_look_start = p_pos + Vector3(0.0, 0.55, 0.0) + fwd * 1.4
				_story_cs_look_end = p_pos + Vector3(0.0, 0.45, 0.0) + fwd * 1.5
			match cutscene_id:
				"first_item_mushroom":
					_story_cs_duration = 7.6
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_first_mushroom.ogg", -1.2)
					subtitle = "Bima: \"Eh, ada jamur liar tumbuh di sini! Kayaknya jenis yang aman dimakan nih, lumayan banget buat nambah stok makanan.\""
				"first_item_berry":
					_story_cs_duration = 7.0
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_first_berry.ogg", -1.2)
					subtitle = "Bima: \"Wah, ada semak berry hutan. Masih segar-segar lagi, lumayan buat ganjel lapar nanti.\""
				"first_item_honey":
					_story_cs_duration = 9.9
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_first_honey.ogg", -1.2)
					subtitle = "Bima: \"Lho, ada sarang madu liar di batang pohon ini? Aman kayaknya, lebahnya udah nggak ada. Ini bagus banget buat balikin tenaga.\""
				"first_item_resin":
					_story_cs_duration = 9.6
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_first_resin.ogg", -1.2)
					subtitle = "Bima: \"Oh, getah pinus! Lumayan banget nih buat bahan bakar darurat atau jaga-jaga kalau baterai senter mepet. Ambil dulu deh.\""
		"day3_genset_sabotaged":
			_story_cs_duration = 10.6
			var gys: float = TerrainBuilder.height_at(0.0, -7.8, false)
			_story_cs_cam_start = Vector3(2.3, gys + 1.35, -6.1)
			_story_cs_cam_end = Vector3(-2.1, gys + 1.55, -9.2)
			_story_cs_look_start = Vector3(0.0, gys + 0.72, -7.8)
			_story_cs_look_end = Vector3(0.0, gys + 0.78, -7.8)
			subtitle = "Bima: \"Kabel utamanya putus, ada bekas cakaran dalam lagi. Kayaknya mustahil kalau hewan yang ngelakuin ini! Sebaiknya aku cari sinyal ke arah jalan raya, siapa tahu bisa kontak Pak Hendra.\""
		"day3_supplies_packed":
			_story_cs_duration = 8.4
			_story_cs_cam_start = Vector3(1.25, fy + 1.58, -3.25)
			_story_cs_cam_end = Vector3(2.10, fy + 1.30, -3.65)
			_story_cs_look_start = Vector3(2.40, fy + 1.02, -4.55)
			_story_cs_look_end = Vector3(2.40, fy + 1.04, -4.55)
			subtitle = "Bima: \"Oke, bekal udah masuk tas. Baru ingat catatan Pak Darma di kantor kemarin. Coba cek laci nakas di kamar tidur.\""
		"day3_radio_last":
			if player != null:
				player.visible = false
			_story_cs_duration = 19.2
			_story_cs_cam_start = Vector3(-0.18, fy + 1.48, 1.75)
			_story_cs_cam_end = Vector3(-1.35, fy + 1.68, 2.15)
			_story_cs_look_start = Vector3(-1.08, fy + 0.96, 2.45)
			_story_cs_look_end = Vector3(0.0, fy + 1.95, -24.0)
			subtitle = "Pak Darma (Radio HT): \"Gerbangnya kebuka... kalau kamu masuk, ikutin patok lama. Matiin senter kalau langit tiba-tiba gelap...\""
		"read_logbook":
			_story_cs_duration = 13.3
			_story_cs_cam_start = Vector3(-2.1, fy + 1.75, 2.0)
			_story_cs_cam_end = Vector3(-2.75, fy + 1.28, 2.55)
			_story_cs_look_start = Vector3(-3.05, fy + 0.90, 3.05)
			_story_cs_look_end = Vector3(-3.05, fy + 0.88, 3.05)
			subtitle = "Bima: \"Lho, tiga halaman terakhirnya kok disobek ya? Aneh banget. Ya udah deh, kayaknya yang harus kulakukan duluan itu bersihin area sekitar laman pos dulu.\""
		"start_genset":
			_story_cs_duration = 6.2
			var gy: float = TerrainBuilder.height_at(0.0, -7.8, false)
			_story_cs_cam_start = Vector3(2.8, gy + 1.6, -5.8)
			_story_cs_cam_end = Vector3(-2.4, gy + 2.5, -10.8)
			_story_cs_look_start = Vector3(0.0, gy + 0.85, -7.8)
			_story_cs_look_end = Vector3(0.0, fy + 2.2, -2.5)
			subtitle = "Bima: \"Sip, nyala juga gensetnya. Hah, udah mulai gelap. Kunci pintu depan dulu deh.\""
		"day1_radio":
			if player != null:
				player.visible = false
			_story_cs_duration = 19.0
			_story_cs_cam_start = Vector3(-0.15, fy + 1.55, 1.85)
			_story_cs_cam_end = Vector3(-0.85, fy + 1.32, 2.15)
			_story_cs_look_start = Vector3(-1.08, fy + 0.96, 2.45)
			_story_cs_look_end = Vector3(-1.08, fy + 0.98, 2.45)
			subtitle = "Pak Darma (Radio HT): \"Petugas baru... jangan buka pintu kalau ada yang ketuk malam.\""
		"sleep_to_day2":
			if player != null:
				player.visible = false
			_sleep_target_hour = GameManager.hour_of_day
			GameManager.hour_of_day = 22.0
			_story_cs_duration = 8.4
			_story_cs_cam_start = Vector3(3.45, fy + 0.82, -0.78)
			_story_cs_cam_end = Vector3(2.45, fy + 1.62, -0.20)
			_story_cs_look_start = Vector3(3.45, fy + 2.6, 0.5)
			_story_cs_look_end = Vector3(1.4, fy + 1.4, 0.8)
			menu_camera.global_position = _story_cs_cam_start
			menu_camera.look_at(_story_cs_look_start, Vector3.UP)
			subtitle = "Malam Hari 1 berlalu dengan gelisah..."
		"day2_patok":
			_story_cs_duration = 11.0
			var b_pos_p: Vector3 = Vector3(p_pos.x, TerrainBuilder.height_at(p_pos.x, p_pos.z, false), p_pos.z)
			_spawn_story_bima(b_pos_p, player.rotation.y + PI, "idle")
			_story_cs_cam_start = b_pos_p + Vector3(0.0, 1.55, 0.0) - fwd * 2.5 + side * 1.5
			_story_cs_cam_end = b_pos_p + Vector3(0.0, 1.85, 0.0) - fwd * 3.1 - side * 1.3
			_story_cs_look_start = b_pos_p + Vector3(0.0, 1.25, 0.0)
			_story_cs_look_end = b_pos_p + Vector3(0.0, 1.30, 0.0) + fwd * 1.6
			subtitle = "Bima: \"Tunggu... bekas cakaran ini dalam banget. Kok ada sobekan kain nyangkut di sini juga? Radio di pinggang kenapa tiba-tiba kresek-kresek terus ya?\""
		"day2_supply":
			_story_cs_duration = 9.4
			var sup_y: float = TerrainBuilder.height_at(4.4, 47.4, false)
			_story_cs_cam_start = Vector3(2.2, sup_y + 1.55, 49.6)
			_story_cs_cam_end = Vector3(5.6, sup_y + 1.95, 45.2)
			_story_cs_look_start = Vector3(4.4, sup_y + 0.5, 47.4)
			_story_cs_look_end = Vector3(0.0, sup_y + 2.2, 10.0)
			subtitle = "Bima: \"Petugas tua berdiri di depan gerbang utara... maksud kurirnya siapa sih? Bawa masuk dulu deh, nanti malam harus kutanyain ke Pak Hendra.\""
		"day2_radio_night":
			_story_cs_duration = 20.8
			_story_cs_cam_start = Vector3(-0.2, fy + 1.55, 1.7)
			_story_cs_cam_end = Vector3(-0.92, fy + 1.25, 2.18)
			_story_cs_look_start = Vector3(-1.08, fy + 0.96, 2.45)
			_story_cs_look_end = Vector3(-1.08, fy + 0.96, 2.45)
			subtitle = "Pak Darma (Radio HT): \"Bima... saya Darma... jangan percaya laporan kantor... jangan masuk hutan tanpa...\""
		"sleep_to_day3", "sleep_to_day4", "sleep_to_day5", "sleep_to_day6", "sleep_to_day7":
			if player != null:
				player.visible = false
			_sleep_target_hour = GameManager.hour_of_day
			GameManager.hour_of_day = 22.0
			_story_cs_duration = 9.0 if (cutscene_id == "sleep_to_day5" or cutscene_id == "sleep_to_day6") else 12.2
			_story_cs_cam_start = Vector3(3.45, fy + 0.82, -0.78)
			_story_cs_cam_end = Vector3(2.45, fy + 1.62, -0.20)
			_story_cs_look_start = Vector3(3.45, fy + 2.6, 0.5)
			_story_cs_look_end = Vector3(1.4, fy + 1.4, 0.8)
			menu_camera.global_position = _story_cs_cam_start
			menu_camera.look_at(_story_cs_look_start, Vector3.UP)
			match cutscene_id:
				"sleep_to_day3":
					subtitle = "Malam Hari 2 berlalu dalam dingin — embun pagi pekat mulai menyelimuti Pos Sektor IV..."
				"sleep_to_day4":
					subtitle = "Malam Hari 3 penuh desisan radio — pagi Hari 4 tiba dalam kabut embun tebal..."
				"sleep_to_day5":
					subtitle = "Malam Hari 4 berlalu diiringi gemuruh hujan deras..."
				"sleep_to_day6":
					subtitle = "Malam Hari 5 penuh ketegangan — suara mesin genset tiba-tiba padam menjelang pagi..."
				"sleep_to_day7":
					subtitle = "HARI KE-7 — Tepat seminggu Bima terkurung di Pos Sektor IV..."
		"day3_looting_done":
			_story_cs_duration = 14.1
			var bl_pos: Vector3 = Vector3(p_pos.x, TerrainBuilder.height_at(p_pos.x, p_pos.z, false), p_pos.z)
			_spawn_story_bima(bl_pos, player.rotation.y + PI, "talking")
			_story_cs_cam_start = bl_pos + Vector3(0.0, 1.52, 0.0) - fwd * 2.4 + side * 1.1
			_story_cs_cam_end = bl_pos + Vector3(0.0, 1.62, 0.0) - fwd * 2.7 - side * 1.1
			_story_cs_look_start = bl_pos + Vector3(0.0, 1.38, 0.0)
			_story_cs_look_end = bl_pos + Vector3(0.0, 1.38, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day3_looting_done.ogg", -1.5)
			subtitle = "Bima: \"Huh, lumayan. Segini udah cukup buat jaga-jaga. Mumpung masih siang cerah, aku cek tiga patok batas Hutan Larangan lewat Gerbang Utara dulu, baru nanti beresin kayu tumbang di jalur selatan.\""
		"ch1_bus_to_desa":
			_story_cs_duration = 10.2
			var hy_b4: float = TerrainBuilder.height_at(-2.2, 58.0, false)
			_ch1_transit_bus = _build_intro_bus()
			_ch1_transit_bus.position = Vector3(-28.0, TerrainBuilder.height_at(-28.0, 54.6, false) + 0.06, 54.6)
			world_root.add_child(_ch1_transit_bus)
			_story_cs_cam_start = Vector3(-5.8, hy_b4 + 1.85, 61.2)
			_story_cs_cam_end = Vector3(1.8, hy_b4 + 1.75, 59.8)
			_story_cs_look_start = Vector3(-6.0, hy_b4 + 1.4, 54.6)
			_story_cs_look_end = Vector3(-1.8, hy_b4 + 1.4, 54.6)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_bus_depart.ogg", -1.2)
			subtitle = "Bima: \"Beres. Busi cadangan genset di pos udah habis nih. Mumpung masih siang, ke halte dulu deh naik bus ke Warung Kalirejo cari gantinya.\""
		"ch1_day4_desa_meet":
			_story_cs_duration = 71.5
			var wy4: float = TerrainBuilder.height_at(0.0, 40.5, false) + 0.24
			_spawn_story_bima(Vector3(-0.6, TerrainBuilder.height_at(-0.6, 30.8, false), 30.8), atan2(-0.95, 5.8), "walk")
			_story_cs_cam_start = Vector3(2.8, wy4 + 2.05, 29.2)
			_story_cs_cam_end = Vector3(2.5, wy4 + 1.72, 33.0)
			_story_cs_look_start = Vector3(-0.8, wy4 + 1.35, 34.5)
			_story_cs_look_end = Vector3(0.2, wy4 + 1.35, 37.8)
			if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
				var j_nd_s: Node3D = _ch1_sub_npcs["jaka"].get("node", null) as Node3D
				if is_instance_valid(j_nd_s):
					j_nd_s.position = Vector3(3.45, _kalirejo_surface_y(3.45, 37.6), 37.6)
					j_nd_s.rotation.y = deg_to_rad(75.0)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "talking")
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				var s_nd_s: Node3D = _ch1_sub_npcs["sari"].get("node", null) as Node3D
				if is_instance_valid(s_nd_s):
					s_nd_s.position = Vector3(4.55, _kalirejo_surface_y(4.55, 37.95), 37.95)
					s_nd_s.rotation.y = deg_to_rad(-105.0)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
			if _ch1_sub_npcs.has("slamet") and _ch1_sub_npcs["slamet"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["slamet"].get("anim", null) as AnimationPlayer, "Idle_FoldArms")
			subtitle = "Bima berjalan menuju Warung Desa Kalirejo untuk mencari busi cadangan genset..."
		"ch1_day4_sawah_meet":
			_story_cs_duration = 45.5
			var gx_sw: float = TerrainBuilder.kalirejo_gang_x(140.0)
			var road_x_sw: float = gx_sw + sin((148.5 - 140.0) * 0.085) * 1.45
			var px_sw: float = road_x_sw + 1.05
			var py_sw: float = _kalirejo_surface_y(px_sw, 148.5)
			var b_sw_pos: Vector3 = Vector3(road_x_sw - 0.15, _kalirejo_surface_y(road_x_sw - 0.15, 146.3), 146.3)
			_spawn_story_bima(b_sw_pos, atan2(px_sw - b_sw_pos.x, 148.5 - b_sw_pos.z), "talking")
			if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
				var j_sw: Node3D = _ch1_sub_npcs["jaka"].get("node", null) as Node3D
				if is_instance_valid(j_sw):
					j_sw.position = Vector3(road_x_sw - 1.25, _kalirejo_surface_y(road_x_sw - 1.25, 146.8), 146.8)
					j_sw.rotation.y = atan2(px_sw - j_sw.position.x, 148.5 - j_sw.position.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "idle")
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				var s_sw: Node3D = _ch1_sub_npcs["sari"].get("node", null) as Node3D
				if is_instance_valid(s_sw):
					s_sw.position = Vector3(road_x_sw + 0.95, _kalirejo_surface_y(road_x_sw + 0.95, 146.5), 146.5)
					s_sw.rotation.y = atan2(px_sw - s_sw.position.x, 148.5 - s_sw.position.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
			if _ch1_sub_npcs.has("pardi") and _ch1_sub_npcs["pardi"] is Dictionary:
				var p_sw: Node3D = _ch1_sub_npcs["pardi"].get("node", null) as Node3D
				if is_instance_valid(p_sw):
					p_sw.position = Vector3(px_sw, py_sw, 148.5)
					p_sw.rotation.y = atan2(b_sw_pos.x - p_sw.position.x, b_sw_pos.z - p_sw.position.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["pardi"].get("anim", null) as AnimationPlayer, "Idle")
			_story_cs_cam_start = Vector3(road_x_sw + 2.4, py_sw + 1.75, 144.2)
			_story_cs_cam_end = Vector3(road_x_sw - 2.6, py_sw + 1.68, 144.6)
			_story_cs_look_start = Vector3(road_x_sw + 0.55, py_sw + 1.35, 148.0)
			_story_cs_look_end = Vector3(road_x_sw + 0.15, py_sw + 1.35, 147.2)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_sawah_bima.ogg", -1.0)
			subtitle = "Bima: \"Permisi, Mas Pardi? Saya Bima, polhut baru Pos Sektor Empat, ini teman saya Jaka dan Sari. Kata Pak Slamet di warung, Mas punya busi cadangan mesin pompa air dua tak ya? Genset pos lagi butuh banget buat jaga-jaga badai malam ini.\""
		"ch1_bus_to_office":
			_story_cs_duration = 10.8
			var hy_b5: float = TerrainBuilder.height_at(-2.2, 58.0, false)
			_ch1_transit_bus = _build_intro_bus()
			_ch1_transit_bus.position = Vector3(-28.0, TerrainBuilder.height_at(-28.0, 54.6, false) + 0.06, 54.6)
			world_root.add_child(_ch1_transit_bus)
			_story_cs_cam_start = Vector3(-5.8, hy_b5 + 1.85, 61.2)
			_story_cs_cam_end = Vector3(1.8, hy_b5 + 1.75, 59.8)
			_story_cs_look_start = Vector3(-6.0, hy_b5 + 1.4, 54.6)
			_story_cs_look_end = Vector3(-1.8, hy_b5 + 1.4, 54.6)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_bus_office.ogg", -1.2)
			subtitle = "Bima: \"Oke, antena aman. Mumpung bus pagi masih jalan, aku ke kantor dinas aja deh. Mau tanya langsung ke Pak Hendra soal Pak Darma.\""
		"ch1_day5_office_arrival":
			_story_cs_duration = 7.6
			var oy5_arr: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
			var b_arr_pos: Vector3 = Vector3(0.15, oy5_arr, 10.35)
			_spawn_story_bima(b_arr_pos, atan2(-1.55 - b_arr_pos.x, 7.78 - b_arr_pos.z), "idle")
			_story_cs_cam_start = Vector3(1.15, oy5_arr + 1.58, 11.10)
			_story_cs_cam_end = Vector3(-0.45, oy5_arr + 1.58, 10.75)
			_story_cs_look_start = Vector3(-1.35, oy5_arr + 1.38, 7.85)
			_story_cs_look_end = Vector3(1.15, oy5_arr + 1.38, 7.30)
			if _ch1_sub_npcs.has("nita") and _ch1_sub_npcs["nita"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["nita"].get("anim", null) as AnimationPlayer, "Idle_Talking")
			if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["hendra"].get("anim", null) as AnimationPlayer, "idle")
			AudioManager.play_voice("res://assets/audio/voices/voice_npc_resepsionis_dimas.ogg", -1.0)
			subtitle = "Mbak Nita: \"Selamat siang, Mas Bima. Kebetulan Pak Hendra baru saja keluar dan sedang ada di sebelah sini. Silakan langsung temui beliau ya.\""
		"ch1_day5_hendra_office":
			_story_cs_duration = 49.0
			var oy5: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
			var b_hen_pos: Vector3 = Vector3(0.45, oy5, 9.25)
			_spawn_story_bima(b_hen_pos, atan2(1.45 - b_hen_pos.x, 7.2 - b_hen_pos.z), "idle")
			_story_cs_cam_start = Vector3(-0.55, oy5 + 1.58, 9.85)
			_story_cs_cam_end = Vector3(1.75, oy5 + 1.56, 10.25)
			_story_cs_look_start = Vector3(1.35, oy5 + 1.40, 7.35)
			_story_cs_look_end = Vector3(0.95, oy5 + 1.40, 8.10)
			if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
				var h_cs_nd: Node3D = _ch1_sub_npcs["hendra"].get("node", null) as Node3D
				if is_instance_valid(h_cs_nd):
					h_cs_nd.rotation.y = atan2(b_hen_pos.x - h_cs_nd.position.x, b_hen_pos.z - h_cs_nd.position.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["hendra"].get("anim", null) as AnimationPlayer, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_hendra_office.ogg", -1.0)
			subtitle = "Pak Hendra: \"Loh, Bima? Ada urusan mendadak sampai turun ke kantor? Soal Pak Darma, beliau sedang cuti berobat. Jadi kamu fokus saja jaga pos. Tunggu sebentar ya, saya ambilkan surat tugas di ruangan sebelah.\""
		"ch1_day5_darma_desk":
			_story_cs_duration = 27.0
			var dy5: float = TerrainBuilder.height_at(0.0, 0.0, false)
			_story_cs_cam_start = Vector3(-7.0, dy5 + 1.85, -4.6)
			_story_cs_cam_end = Vector3(-7.55, dy5 + 1.52, -5.65)
			_story_cs_look_start = Vector3(-8.2, dy5 + 1.22, -6.5)
			_story_cs_look_end = Vector3(-8.0, dy5 + 1.24, -6.55)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_darma_desk.ogg", -1.0)
			if mobile_hud != null and mobile_hud.has_method("show_photo_evidence"):
				mobile_hud.call("show_photo_evidence", "res://assets/textures/photo_1996_polhut.png", "FOTO POLHUT 1996 — Pak Hendra, Pak Darma & Regu Sektor IV (14-08-1996)")
			subtitle = "Bima: \"Tunggu... di berkas ini nama Pak Darma nggak ada di daftar cuti. Terus ini tulisan tangannya: cek laci nakas pos. Eh, ada langkah kaki! Cepat balik ke halte!\""
		"ch1_clue_weapon_golok":
			_story_cs_duration = 22.8
			var ky_g: float = _kalirejo_surface_y(6.8, 36.2)
			var b_g_pos: Vector3 = Vector3(5.85, _kalirejo_surface_y(5.85, 35.15), 35.15)
			_spawn_story_bima(b_g_pos, atan2(6.8 - b_g_pos.x, 36.2 - b_g_pos.z), "idle")
			if _ch1_sub_npcs.has("karman") and _ch1_sub_npcs["karman"] is Dictionary:
				var k_nd: Node3D = _ch1_sub_npcs["karman"].get("node", null) as Node3D
				if is_instance_valid(k_nd):
					k_nd.rotation.y = atan2(b_g_pos.x - k_nd.position.x, b_g_pos.z - k_nd.position.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["karman"].get("anim", null) as AnimationPlayer, "talking")
			_story_cs_cam_start = Vector3(4.75, ky_g + 1.58, 34.45)
			_story_cs_cam_end = Vector3(5.35, ky_g + 1.54, 34.65)
			_story_cs_look_start = Vector3(6.65, ky_g + 1.38, 36.05)
			_story_cs_look_end = Vector3(6.75, ky_g + 1.36, 36.15)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_clue_golok_karman.ogg", -1.0)
			subtitle = "Kang Karman: \"Makasih kopinya, Mas. Dulu waktu kami kabur dari Rimba Pembalak, golok tebang besi tua saya masih tertancap di tunggul berlumut sisi kanan jalan setapak, tidak jauh dari bekas tenda. Kalau Mas terpaksa masuk malam hari, ambil saja buat jaga diri.\""
		"ch1_clue_weapon_belati":
			_story_cs_duration = 17.0
			var by_c: float = TerrainBuilder.height_at(0.0, 0.0, false)
			_story_cs_cam_start = Vector3(7.35, by_c + 1.65, -4.75)
			_story_cs_cam_end = Vector3(7.75, by_c + 1.48, -5.15)
			_story_cs_look_start = Vector3(8.60, by_c + 0.85, -5.80)
			_story_cs_look_end = Vector3(8.60, by_c + 0.82, -5.80)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_clue_belati_bima.ogg", -1.0)
			subtitle = "Bima: \"Berita Acara Regu 1996... di sini tertulis satu belati tua milik regu tertinggal di gundukan lumpur sisi kiri danau Rawa Kabut, dekat pancang kayu miring. Catat dulu, bisa berguna kalau nanti harus masuk Rawa Kabut.\""
		"ch1_clue_weapon_kayu":
			_story_cs_duration = 19.8
			var ky_p: float = TerrainBuilder.height_at(7.05, -2.75, false)
			_story_cs_cam_start = Vector3(5.85, ky_p + 1.55, -1.85)
			_story_cs_cam_end = Vector3(6.25, ky_p + 1.38, -2.15)
			_story_cs_look_start = Vector3(7.05, ky_p + 0.65, -2.75)
			_story_cs_look_end = Vector3(7.05, ky_p + 0.60, -2.75)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_clue_kayu_bima.ogg", -1.0)
			subtitle = "Bima: \"Catatan terlipat Pak Darma... katanya di sisi kanan jalur dalam Jurang Akar ada batu besar bertanda kain putih kusam. Di situ disandarkan sebatang kayu tua yang anehnya bikin penunggu hutan mundur. Aku tandai di buku catatan.\""
		"ch1_day4_halte_farewell":
			_story_cs_duration = 47.4
			var hy_fw: float = _kalirejo_surface_y(-4.2, 29.2)
			var b_fw_pos: Vector3 = Vector3(-4.95, _kalirejo_surface_y(-4.95, 29.05), 29.05)
			var j_fw_pos: Vector3 = Vector3(-3.25, _kalirejo_surface_y(-3.25, 29.05), 29.05)
			var s_fw_pos: Vector3 = Vector3(-3.85, _kalirejo_surface_y(-3.85, 29.35), 29.35)
			_spawn_story_bima(b_fw_pos, atan2(j_fw_pos.x - b_fw_pos.x, j_fw_pos.z - b_fw_pos.z), "idle")
			if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
				var j_fw_nd: Node3D = _ch1_sub_npcs["jaka"].get("node", null) as Node3D
				if is_instance_valid(j_fw_nd):
					j_fw_nd.position = j_fw_pos
					j_fw_nd.rotation.y = atan2(b_fw_pos.x - j_fw_pos.x, b_fw_pos.z - j_fw_pos.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "talking")
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				var s_fw_nd: Node3D = _ch1_sub_npcs["sari"].get("node", null) as Node3D
				if is_instance_valid(s_fw_nd):
					s_fw_nd.position = s_fw_pos
					s_fw_nd.rotation.y = atan2(b_fw_pos.x - s_fw_pos.x, b_fw_pos.z - s_fw_pos.z)
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
			_story_cs_cam_start = Vector3(-5.65, hy_fw + 1.56, 25.65)
			_story_cs_cam_end = Vector3(-2.45, hy_fw + 1.56, 25.75)
			_story_cs_look_start = Vector3(-4.05, hy_fw + 1.38, 28.05)
			_story_cs_look_end = Vector3(-4.15, hy_fw + 1.38, 28.05)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_farewell_jaka.ogg", -1.0)
			subtitle = "Jaka: \"Bim, kita sampai sini dulu ya. Makasih banyak tadi sudah ditemani sampai ke sawah. Aku sama Sari mau cari penginapan dulu di sekitar Kalirejo, sekalian cari info lain soal Pak Darma. Kamu hati-hati ya di jalan, sebentar lagi bus sore lewat tuh.\""
		"ch1_bus_return_post":
			var is_day4_ret: bool = (GameManager.current_day == 4)
			_story_cs_duration = 10.2 if is_day4_ret else 8.7
			var hy_r: float = TerrainBuilder.height_at(-4.2, 29.8, false)
			_ch1_transit_bus = _build_intro_bus()
			_ch1_transit_bus.position = Vector3(-24.0, TerrainBuilder.height_at(-24.0, 25.8, false) + 0.06, 25.8)
			world_root.add_child(_ch1_transit_bus)
			_story_cs_cam_start = Vector3(-6.2, hy_r + 1.82, 30.8)
			_story_cs_cam_end = Vector3(1.2, hy_r + 1.72, 30.4)
			_story_cs_look_start = Vector3(-4.5, hy_r + 1.4, 25.8)
			_story_cs_look_end = Vector3(-1.8, hy_r + 1.4, 25.8)
			if is_day4_ret:
				AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_bus_return.ogg", -1.0)
				subtitle = "Bima: \"Akhirnya bus arah balik datang juga. Untung busi gensetnya sudah dapat, jadi aku bisa cepat balik ke pos sebelum hujan turun.\""
			else:
				AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_bus_return.ogg", -1.0)
				subtitle = "Bima: \"Akhirnya bus arah balik datang juga. Harus cepat pulang ke pos sebelum Pak Hendra sadar aku tadi bongkar meja Pak Darma.\""
		"ch1_day6_halte_note":
			_story_cs_duration = 23.5
			var hy6: float = TerrainBuilder.height_at(-2.2, 58.6, false)
			_story_cs_cam_start = Vector3(-5.0, hy6 + 1.65, 55.2)
			_story_cs_cam_end = Vector3(-1.2, hy6 + 1.32, 57.1)
			_story_cs_look_start = Vector3(-2.2, hy6 + 0.95, 58.9)
			_story_cs_look_end = Vector3(-2.2, hy6 + 0.65, 59.0)
			if QuestManager.ch1_day5_warned_sari_jaka:
				AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day6_halte_note_warned.ogg", -1.0)
				subtitle = "Bima: \"Benar saja, Mas Jaka menepati janjinya ninggalin catatan di halte sebelum mereka masuk jalur utara. Jalan aspal buntu total, bus nggak mungkin lewat. Aku harus coba memotong lewat jalur setapak di kiri belakang pos ke Desa Kalirejo, cari bantuan warga.\""
			else:
				AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day6_halte_note.ogg", -1.0)
				subtitle = "Bima: \"Lho, ini kan tas sama catatan punyanya Mas Jaka? Mereka nekat cari jalur masuk ke utara? Jalan aspal buntu total, bus nggak mungkin lewat. Aku harus coba memotong lewat jalur setapak di kiri belakang pos ke Desa Kalirejo, cari bantuan warga.\""
		"ch1_day7_halte_fog":
			_story_cs_duration = 8.0
			var hy7: float = TerrainBuilder.height_at(-2.2, 58.6, false)
			_story_cs_cam_start = Vector3(-4.8, hy7 + 1.75, 54.0)
			_story_cs_cam_end = Vector3(2.4, hy7 + 1.85, 55.4)
			_story_cs_look_start = Vector3(-2.2, hy7 + 1.3, 58.6)
			_story_cs_look_end = Vector3(6.0, hy7 + 1.2, 56.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day7_halte_fog.ogg", -1.0)
			subtitle = "Bima: \"Makin parah... ujung jalannya aja udah nggak kelihatan. Sekalian cek gerbang utara deh sebelum balik.\""
		"ch1_day3_forest_patrol_enter":
			if GameManager.hour_of_day < 8.5 or GameManager.hour_of_day > 16.0:
				GameManager.hour_of_day = 11.5
			GameManager.horror_tension = 0.0
			_story_cs_duration = 19.8
			var py3e: float = TerrainBuilder.height_at(0.0, -104.0, true)
			_spawn_story_bima(Vector3(0.0, py3e, -104.0), 0.0, "idle")
			_story_cs_cam_start = Vector3(-2.6, py3e + 1.85, -108.5)
			_story_cs_cam_end = Vector3(2.4, py3e + 2.05, -101.0)
			_story_cs_look_start = Vector3(0.0, py3e + 1.45, -104.0)
			_story_cs_look_end = Vector3(0.0, py3e + 1.55, -86.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day3_patrol_enter.ogg", -1.0)
			subtitle = "Bima: \"Oke, mumpung siang ini cerah dan kabut belum turun, aku sekalian cek tiga patok batas sektor di dalam Hutan Larangan. Jurang Akar di kanan, Rawa Kabut lurus, sama Rimba Pembalak di kiri. Beres cek semua, langsung balik ke pos.\""
		"ch1_day3_forest_patrol_done":
			_story_cs_duration = 10.0
			var py3d: float = TerrainBuilder.height_at(0.0, -72.0, false)
			_spawn_story_bima(Vector3(0.0, py3d, -72.0), PI, "idle")
			_story_cs_cam_start = Vector3(-2.5, py3d + 1.75, -68.2)
			_story_cs_cam_end = Vector3(2.2, py3d + 1.70, -68.8)
			_story_cs_look_start = Vector3(0.0, py3d + 1.45, -72.0)
			_story_cs_look_end = Vector3(0.0, py3d + 1.45, -72.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day3_patrol_return.ogg", -1.0)
			subtitle = "Bima: \"Alhamdulillah, patroli tiga sektor dalam Hutan Larangan beres tanpa kendala. Tinggal tebang kayu tumbang di jalur selatan pos sebelum sore.\""
		"ch1_day7_gate_check":
			_story_cs_duration = 12.6
			var gy7: float = TerrainBuilder.height_at(0.0, -77.1, false)
			_story_cs_cam_start = Vector3(-3.2, gy7 + 1.65, -72.8)
			_story_cs_cam_end = Vector3(2.6, gy7 + 1.75, -73.4)
			_story_cs_look_start = Vector3(0.0, gy7 + 1.55, -77.1)
			_story_cs_look_end = Vector3(0.0, gy7 + 1.70, -79.5)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -7.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day7_gate_check.ogg", -1.0)
			subtitle = "Bima: \"Gemboknya masih ketutup rapat, tapi bekas cakaran di besinya masih baru banget. Tanganku sampai dingin. Balik ke dalam pos dulu deh, bikin kopi biar agak tenang.\""
		"day4_rain_watch":
			_story_cs_duration = 7.8
			var py4: float = TerrainBuilder.height_at(0.0, 6.2, false)
			_spawn_story_bima(Vector3(0.0, py4, 6.2), PI, "talking_2")
			_story_cs_cam_start = Vector3(-2.4, py4 + 1.65, 9.2)
			_story_cs_cam_end = Vector3(2.3, py4 + 1.58, 8.8)
			_story_cs_look_start = Vector3(0.0, py4 + 1.42, 6.2)
			_story_cs_look_end = Vector3(0.0, py4 + 1.42, 6.2)
			AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", -11.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_rain_watch.ogg", -1.2)
			subtitle = "Bima: \"Waduh, hujannya deres banget! Lampu kok kedip-kedip gini? Gensetnya pasti bermasalah nih, harus dicek sekarang!\""
		"day5_night_terror":
			_story_cs_duration = 13.0
			var py5: float = TerrainBuilder.height_at(0.0, 6.2, false)
			var dy5: float = TerrainBuilder.height_at(1.6, 19.5, false)
			_spawn_story_bima(Vector3(0.0, py5, 6.2), 0.0, "walking")
			_spawn_day2_darma_apparition(Vector3(1.6, dy5, 19.5), Vector3(0.0, py5, 6.2))
			_set_day2_darma_alpha(0.0)
			_story_cs_cam_start = Vector3(-1.55, py5 + 1.55, 5.3)
			_story_cs_cam_end = Vector3(-1.25, py5 + 1.60, 7.5)
			_story_cs_look_start = Vector3(0.4, py5 + 1.42, 15.5)
			_story_cs_look_end = Vector3(1.6, dy5 + 1.48, 19.5)
			AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", -10.0)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -7.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_night_terror.ogg", -1.2)
			subtitle = "Bima: \"Suara langkah di teras...? Halo, siapa di luar?\""
		"day3_road_blocked":
			_story_cs_duration = 9.6
			var by: float = TerrainBuilder.height_at(14.5, 52.0, false)
			_spawn_story_bima(Vector3(10.8, TerrainBuilder.height_at(10.8, 52.0, false), 52.0), PI * 0.5, "idle")
			_story_cs_cam_start = Vector3(8.5, by + 1.7, 55.0)
			_story_cs_cam_end = Vector3(11.8, by + 2.3, 48.2)
			_story_cs_look_start = Vector3(12.2, by + 1.2, 52.0)
			_story_cs_look_end = Vector3(16.5, by + 1.4, 52.0)
			subtitle = "Bima: \"Gila, pohon segede ini tumbang nutupin jalan! Sinyal HP juga mati total. Coba cek ke halte deh, siapa tahu ada orang atau kendaraan lewat.\""
		"day3_torn_pages":
			_story_cs_duration = 17.5
			_story_cs_cam_start = Vector3(2.8, fy + 1.55, 2.0)
			_story_cs_cam_end = Vector3(3.35, fy + 1.15, 2.45)
			_story_cs_look_start = Vector3(3.62, fy + 0.72, 2.86)
			_story_cs_look_end = Vector3(3.62, fy + 0.70, 2.86)
			subtitle = "Bima: \"Darma tidak cuti. Jangan percaya laporan kantor. Segel Dukuh Sela melemah... Jadi selama ini Pak Hendra bohong? Kepalaku rasanya penuh banget. Istirahat dulu sampai besok.\""
		"enter_forest":
			_story_cs_duration = 11.8
			var fy2: float = TerrainBuilder.height_at(0.0, -108.0, true)
			_story_cs_cam_start = Vector3(-4.2, fy2 + 2.8, -116.5)
			_story_cs_cam_end = Vector3(2.8, fy2 + 2.1, -101.0)
			_story_cs_look_start = Vector3(0.0, fy2 + 1.6, -108.0)
			_story_cs_look_end = Vector3(0.0, fy2 + 2.4, -76.0)
			if player != null and player.equipment_rig != null:
				player.equipment_rig.set_backpack_worn(true)
				if player.equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.FLASHLIGHT:
					player.equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_enter_forest_pack.ogg", -1.0)
			subtitle = "Bima: \"Oke, tas ransel udah siap, senter juga udah kencang di tali bahu. Kabutnya makin tebel. Harus pelan-pelan, jangan sampai keluar dari jalur setapak.\""
		"arrive_biome":
			_story_cs_duration = 10.5
			var by2: float = TerrainBuilder.height_at(0.0, -105.0, true)
			_story_cs_cam_start = Vector3(-3.8, by2 + 2.6, -111.5)
			_story_cs_cam_end = Vector3(3.6, by2 + 2.2, -98.0)
			_story_cs_look_start = Vector3(0.0, by2 + 1.8, -88.0)
			_story_cs_look_end = Vector3(0.0, by2 + 2.8, -58.0)
			var is_cave_biome: bool = (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0)
			var cave_tail: String = " Lalu cari Gua Labirin Petilasan di ujung area (WAJIB SNEAK!)." if is_cave_biome else ""
			match GameManager.ch2_zone:
				GameManager.ForestZone.RAWA_KABUT:
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_biome_rawa.ogg", -1.2)
					subtitle = "MEMASUKI RAWA KABUT. Bima: \"Duh, sepatuku langsung amblas. Baunya amis banget di sini. Pelan-pelan susuri tepi rawa ini deh, siapa tahu ada jejak yang ditinggalin.\"" + cave_tail
				GameManager.ForestZone.JURANG_AKAR:
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_biome_jurang_akar.ogg", -1.2)
					subtitle = "MEMASUKI JURANG AKAR. Bima: \"Gila, akar pohonnya sampai nutupin langit gini. Anginnya juga bunyi aneh banget. Coba cek sekitar sini, barangkali ada petunjuk.\"" + cave_tail
				GameManager.ForestZone.RIMBA_PEMBALAK:
					AudioManager.play_voice("res://assets/audio/voices/voice_bima_biome_pembalak.ogg", -1.2)
					subtitle = "MEMASUKI RIMBA PEMBALAK. Bima: \"Lho, alat-alat tebang sama tendanya ditinggal gitu aja? Kayak pada kabur buru-buru. Coba periksa kamp ini dulu deh.\"" + cave_tail
				_:
					subtitle = "MEMASUKI %s.\nKabut tersibak... waspadai langit gelap mendadak dan kumpulkan petunjuk di area ini." % GameManager.get_forest_zone_name().to_upper()
		"clue_pembalak", "clue_jurang", "clue_rawa":
			_story_cs_duration = 12.2
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.5, 0.0) - fwd * 2.2 + side * 1.4
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.8, 0.0) - fwd * 2.5 - side * 1.2
			_story_cs_look_start = p_pos + Vector3(0.0, 1.0, 0.0) + fwd * 1.2
			_story_cs_look_end = p_pos + Vector3(0.0, 1.1, 0.0) + fwd * 1.2
			var cave_here: bool = (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0 and not QuestManager.ch2_final_log_found)
			if cave_here:
				subtitle = "PETUNJUK DITEMUKAN (%d/3)!\nMasuk ke Gua Labirin Petilasan di ujung area ini (WAJIB SNEAK!) untuk mengambil Buku Log Terakhir." % QuestManager.get_ch2_clue_count()
			else:
				subtitle = "PETUNJUK DITEMUKAN (%d/3)!\nKembali ke Gerbang Selatan untuk mencari jalur bioma lain." % QuestManager.get_ch2_clue_count()
		"clue_final_log":
			_story_cs_duration = 23.8
			var cy: float = TerrainBuilder.height_at(0.0, 102.5, true)
			_story_cs_cam_start = Vector3(-1.6, cy + 1.52, 99.8)
			_story_cs_cam_end = Vector3(1.1, cy + 1.65, 100.4)
			_story_cs_look_start = Vector3(0.0, cy + 0.98, 102.5)
			_story_cs_look_end = Vector3(-4.8, cy + 1.05, 102.6)
			if mobile_hud != null and mobile_hud.has_method("show_photo_evidence"):
				mobile_hud.call("show_photo_evidence", "res://assets/textures/map_dukuh_sela.png", "PETUNJUK JALUR GUA PAK DARMA — Ambil lorong KANAN (lentera pecah & kain merah) menuju celah keluar Dukuh Sela")
			subtitle = "PETUNJUK TERAKHIR PAK DARMA DITEMUKAN!\nDi persimpangan gua, ikuti lorong KANAN bertanda lentera pecah & kain merah untuk tembus ke Dukuh Sela (tetap SNEAK)!"
		"ch2b_cave_emerge":
			_story_cs_duration = 17.2
			var cy2b: float = TerrainBuilder.height_at(0.0, 89.0, false)
			_spawn_story_bima(Vector3(0.0, cy2b, 89.0), PI, "idle")
			_story_cs_cam_start = Vector3(2.45, cy2b + 1.62, 91.4)
			_story_cs_cam_end = Vector3(-2.15, cy2b + 1.82, 85.4)
			_story_cs_look_start = Vector3(0.0, cy2b + 1.38, 88.8)
			_story_cs_look_end = Vector3(0.0, cy2b + 1.25, 76.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2b_cave_emerge.ogg", -0.8)
			subtitle = "Bima: \"Akhirnya tembus juga keluar dari gua itu. Angin jurangnya dingin sekali... berarti petunjuk Pak Darma benar. Ikuti jalur pinus ini lurus ke utara, menyeberang jembatan gantung, terus sampai ke Dukuh Sela.\""
		"return_post":
			_story_cs_duration = 7.2
			_story_cs_cam_start = Vector3(-3.4, fy + 2.1, 13.0)
			_story_cs_cam_end = Vector3(2.8, fy + 2.0, 9.2)
			_story_cs_look_start = Vector3(0.0, fy + 1.7, 2.0)
			_story_cs_look_end = Vector3(0.0, fy + 1.8, 1.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_enter_forest.ogg")
			subtitle = "KEMBALI KE POS SEKTOR IV (CAMP POLHUT).\nSemua bukti sudah di tangan Bima. Gunakan Radio HT untuk menentukan keputusan akhir..."
		"ch2_miniboss_jurang_akar":
			_story_cs_duration = 8.8
			var mb_j: Node3D = _ch2_cs_target_monster
			var m_pos_j: Vector3 = mb_j.global_position if is_instance_valid(mb_j) else (p_pos + fwd * 8.0)
			var to_p_j: Vector3 = Vector3(p_pos.x - m_pos_j.x, 0.0, p_pos.z - m_pos_j.z)
			to_p_j = to_p_j.normalized() if to_p_j.length_squared() > 0.01 else Vector3(0.0, 0.0, -1.0)
			var right_j: Vector3 = Vector3.UP.cross(to_p_j).normalized()
			if is_instance_valid(mb_j):
				mb_j.look_at(Vector3(p_pos.x, mb_j.global_position.y, p_pos.z), Vector3.UP)
				_attach_ch2_cs_rim_light(mb_j, Color(0.90, 0.16, 0.12), 2.8)
			_story_cs_cam_start = m_pos_j + to_p_j * 5.2 - right_j * 1.4 + Vector3(0.0, 0.55, 0.0)
			_story_cs_cam_end = m_pos_j + to_p_j * 2.85 + right_j * 0.45 + Vector3(0.0, 1.82, 0.0)
			_story_cs_look_start = m_pos_j + Vector3(0.0, 0.65, 0.0)
			_story_cs_look_end = m_pos_j + Vector3(0.0, 1.92, 0.0)
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, -0.12)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_miniboss_jurang.ogg", -0.8)
			GameManager.horror_pulse.emit(0.85)
			subtitle = "Bima: \"Ya Tuhan... makhluk apa itu?! Tubuhnya penuh akar sama darah kering... Mundur, jangan sampai ketangkap!\""
		"ch2_miniboss_rawa_kabut":
			_story_cs_duration = 10.8
			var mb_r: Node3D = _ch2_cs_target_monster
			var m_pos_r: Vector3 = mb_r.global_position if is_instance_valid(mb_r) else (p_pos + fwd * 8.0)
			var to_p_r: Vector3 = Vector3(p_pos.x - m_pos_r.x, 0.0, p_pos.z - m_pos_r.z)
			to_p_r = to_p_r.normalized() if to_p_r.length_squared() > 0.01 else Vector3(0.0, 0.0, -1.0)
			var right_r: Vector3 = Vector3.UP.cross(to_p_r).normalized()
			if is_instance_valid(mb_r):
				mb_r.look_at(Vector3(p_pos.x, mb_r.global_position.y, p_pos.z), Vector3.UP)
				_attach_ch2_cs_rim_light(mb_r, Color(0.32, 0.85, 0.42), 2.5)
			_story_cs_cam_start = m_pos_r + to_p_r * 4.4 - right_r * 4.2 + Vector3(0.0, 0.82, 0.0)
			_story_cs_cam_end = m_pos_r + to_p_r * 3.15 + right_r * 2.1 + Vector3(0.0, 1.58, 0.0)
			_story_cs_look_start = m_pos_r + Vector3(0.0, 1.25, 0.0)
			_story_cs_look_end = m_pos_r + Vector3(0.0, 1.78, 0.0)
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -2.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_miniboss_rawa.ogg", -0.8)
			GameManager.horror_pulse.emit(0.82)
			subtitle = "Bima: \"Bau bangkai apa ini... Ya ampun, ada sesuatu keluar dari rawa! Kulitnya membusuk semua... sial, dia langsung ngarah ke sini!\""
		"ch2_miniboss_rimba_pembalak":
			_story_cs_duration = 8.2
			var mb_p: Node3D = _ch2_cs_target_monster
			var m_pos_p: Vector3 = mb_p.global_position if is_instance_valid(mb_p) else (p_pos + fwd * 8.0)
			var to_p_p: Vector3 = Vector3(p_pos.x - m_pos_p.x, 0.0, p_pos.z - m_pos_p.z)
			to_p_p = to_p_p.normalized() if to_p_p.length_squared() > 0.01 else Vector3(0.0, 0.0, -1.0)
			var right_p: Vector3 = Vector3.UP.cross(to_p_p).normalized()
			if is_instance_valid(mb_p):
				mb_p.look_at(Vector3(p_pos.x, mb_p.global_position.y, p_pos.z), Vector3.UP)
				_attach_ch2_cs_rim_light(mb_p, Color(0.98, 0.34, 0.14), 3.0)
			_story_cs_cam_start = m_pos_p + to_p_p * 5.6 + right_p * 2.6 + Vector3(0.0, 1.65, 0.0)
			_story_cs_cam_end = m_pos_p + to_p_p * 2.55 - right_p * 0.35 + Vector3(0.0, 1.52, 0.0)
			_story_cs_look_start = m_pos_p + Vector3(0.0, 1.45, 0.0)
			_story_cs_look_end = m_pos_p + Vector3(0.0, 1.88, 0.0)
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -3.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_miniboss_pembalak.ogg", -0.8)
			GameManager.horror_pulse.emit(0.92)
			subtitle = "Bima: \"Pantas aja kamp pembalak ini kosong melompong... Dia yang ngabisin mereka semua! Awas, siapkan senjata!\""
		"ch2_dark_fog_eyes":
			_story_cs_duration = 35.5
			_blackout_factor = 1.0
			_cleanup_story_cs_extras()
			_spawn_ch2_red_eyes(p_pos, fwd)
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.68, 0.0) - fwd * 1.1 + side * 0.45
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.55, 0.0) - fwd * 0.4 - side * 0.65
			_story_cs_look_start = p_pos + fwd * 12.0 + Vector3(0.0, 1.9, 0.0) - side * 3.5
			_story_cs_look_end = p_pos + fwd * 11.0 + Vector3(0.0, 1.8, 0.0) + side * 4.0
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_dark_fog_eyes.ogg", -1.0)
			GameManager.horror_pulse.emit(0.90)
			subtitle = "Bima: \"Ya Tuhan, apa itu? Banyak banget mata di balik pohon... Diam, Bima, diam.\""
		"ch3_sari_found":
			_story_cs_duration = 32.0
			var sy3_s: float = TerrainBuilder.height_at(-50.8, -14.2, false)
			if _ch3_npcs.has("sari") and _ch3_npcs["sari"] is Dictionary:
				var s_nd: Node3D = _ch3_npcs["sari"].get("node", null) as Node3D
				var s_an: AnimationPlayer = _ch3_npcs["sari"].get("anim", null) as AnimationPlayer
				if is_instance_valid(s_nd):
					_ch3_sari_orig_pos = s_nd.global_position
					_ch3_sari_orig_rot_y = s_nd.rotation.y
					s_nd.visible = true
					var start_sy: float = TerrainBuilder.height_at(-54.8, -16.8, false)
					s_nd.global_position = Vector3(-54.8, start_sy, -16.8)
					s_nd.rotation.y = deg_to_rad(56.0)
				WorldBuilder.play_npc_animation(s_an, "walking")
			_story_cs_cam_start = Vector3(-44.8, sy3_s + 1.62, -10.8)
			_story_cs_cam_end = Vector3(-48.0, sy3_s + 1.56, -12.6)
			_story_cs_look_start = Vector3(-54.5, sy3_s + 1.42, -16.6)
			_story_cs_look_end = Vector3(-50.8, sy3_s + 1.44, -14.2)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.5, 0.04)
			GameManager.horror_pulse.emit(0.75)
			AudioManager.play_voice_sequence([
				"res://assets/audio/voices/voice_ch3_sari_meet_bima1.ogg",
				"res://assets/audio/voices/voice_ch3_sari_meet_dialogue.ogg",
			], -1.0)
			subtitle = "Bima: \"Eh, siapa tuh? Mbak Sari?! Kok Mbak bisa sampai masuk ke desa ini?\""
		"ch3_jaka_found":
			_story_cs_duration = 7.2
			var jy_s: float = TerrainBuilder.height_at(52.8, -26.5, false)
			_story_cs_cam_start = Vector3(49.5, jy_s + 1.52, -24.2)
			_story_cs_cam_end = Vector3(50.2, jy_s + 1.45, -28.0)
			_story_cs_look_start = Vector3(52.8, jy_s + 1.28, -26.5)
			_story_cs_look_end = Vector3(52.8, jy_s + 1.32, -26.5)
			subtitle = "Jaka: \"Aduh, untung kamu datang, Bim. Pak Darma tadi lari ke arah gerbang utara. Cepat susul ke sana sebelum terlambat!\""
		"ch3_darma_confront":
			_story_cs_duration = 11.0
			if _ch3_npcs.has("darma") and _ch3_npcs["darma"] is Dictionary:
				var dc_nd: Node3D = _ch3_npcs["darma"].get("node", null) as Node3D
				var dc_an: AnimationPlayer = _ch3_npcs["darma"].get("anim", null) as AnimationPlayer
				if is_instance_valid(dc_nd):
					dc_nd.visible = true
				if is_instance_valid(dc_an):
					WorldBuilder.play_npc_animation(dc_an, "disappointed")
					dc_an.advance(0.05)
			var dy_s: float = TerrainBuilder.height_at(0.0, -70.5, false)
			_story_cs_cam_start = Vector3(-2.6, dy_s + 1.68, -66.5)
			_story_cs_cam_end = Vector3(2.4, dy_s + 1.78, -65.8)
			_story_cs_look_start = Vector3(0.0, dy_s + 1.55, -70.5)
			_story_cs_look_end = Vector3(0.0, dy_s + 2.25, -74.0)
			subtitle = "Pak Darma: \"Maafin saya, Bima... 15 tahun saya tahan tempat ini sendirian. Saya cuma pengen pulang.\""
		"ch2_post_radio_report":
			_story_cs_duration = 10.0
			_story_cs_cam_start = Vector3(-0.20, fy + 1.48, 1.72)
			_story_cs_cam_end = Vector3(-1.15, fy + 1.38, 2.08)
			_story_cs_look_start = Vector3(-1.08, fy + 0.96, 2.45)
			_story_cs_look_end = Vector3(-1.08, fy + 0.98, 2.45)
			subtitle = "Pak Hendra (Radio HT): \"Bima, dengar saya! Jangan sekali-kali kamu melangkah ke arah Dukuh Sela! Serahkan buku log itu dan tunggu di pos.\""
		"ch3_cliffhanger":
			_story_cs_duration = 38.6
			_cleanup_story_cs_extras()
			var yn_m0: float = TerrainBuilder.height_at(0.0, -76.0, false)
			var m_ch3: Dictionary = WorldBuilder.spawn_creepy_monster(world_root, "Ch3GapuraMonster", Vector3(0.0, yn_m0, -79.0), 0.0, "run", 1.30)
			_cs_monster_node = m_ch3.get("node", null) as Node3D
			_cs_monster_anim = m_ch3.get("anim", null) as AnimationPlayer
			if _cs_monster_anim != null:
				_cs_monster_anim.speed_scale = 0.78
			_attach_cs_monster_rim_light(_cs_monster_node)
			_story_cs_cam_start = Vector3(-3.2, yn_m0 + 2.1, -64.5)
			_story_cs_cam_end = Vector3(2.8, yn_m0 + 2.3, -66.0)
			_story_cs_look_start = Vector3(0.0, yn_m0 + 1.8, -75.0)
			_story_cs_look_end = Vector3(0.0, yn_m0 + 1.8, -75.0)
			subtitle = "Sari: \"Bima, lihat ke gerbang utara! Kabutnya makin pekat... ada sesuatu yang gede banget keluar dari sana!\""
		"ch4_chase_victory":
			_story_cs_duration = 51.0
			_cleanup_story_cs_extras()
			_sync_ch4_props(true)
			var vy4: float = TerrainBuilder.height_at(-14.5, 2.2, false)
			var vic_yaw: float = atan2(-14.5 - 0.0, 2.2 - 4.0)
			var m_vic: Dictionary = WorldBuilder.spawn_creepy_monster(world_root, "Ch4VictoryMonster", Vector3(0.0, TerrainBuilder.height_at(0.0, 4.0, false), 4.0), vic_yaw, "mutant_idle", 1.25)
			_cs_monster_node = m_vic.get("node", null) as Node3D
			_cs_monster_anim = m_vic.get("anim", null) as AnimationPlayer
			_attach_cs_monster_rim_light(_cs_monster_node)
			_spawn_ch4_cutscene_survivors(Vector3(-13.2, TerrainBuilder.height_at(-13.2, 1.6, false), 1.6), true)
			_story_cs_cam_start = Vector3(-17.0, vy4 + 1.85, 5.2)
			_story_cs_cam_end = Vector3(-15.8, vy4 + 2.05, 6.2)
			_story_cs_look_start = Vector3(0.0, TerrainBuilder.height_at(0.0, 4.0, false) + 1.7, 4.0)
			_story_cs_look_end = Vector3(0.0, TerrainBuilder.height_at(0.0, 4.0, false) + 1.7, 4.0)
			subtitle = "Bima: \"Masuk! Merunduk di balik dinding! Matiin semua lampu, jangan ada yang bersuara!\""
		"ch4_chase_fail_sari":
			_story_cs_duration = 19.6
			_cleanup_story_cs_extras()
			var fy4: float = TerrainBuilder.height_at(0.0, 42.0, false)
			var fail_yaw: float = atan2(0.3 - 0.6, 42.5 - 49.5)
			var m_fail: Dictionary = WorldBuilder.spawn_creepy_monster(world_root, "Ch4FailMonster", Vector3(0.6, TerrainBuilder.height_at(0.6, 49.5, false), 49.5), fail_yaw, "run", 1.28)
			_cs_monster_node = m_fail.get("node", null) as Node3D
			_cs_monster_anim = m_fail.get("anim", null) as AnimationPlayer
			if _cs_monster_anim != null:
				_cs_monster_anim.speed_scale = 1.35
			_attach_cs_monster_rim_light(_cs_monster_node)
			_spawn_ch4_fail_sari_actors(Vector3(0.0, fy4, 42.0))
			_story_cs_cam_start = Vector3(-3.4, fy4 + 1.75, 38.2)
			_story_cs_cam_end = Vector3(-1.8, fy4 + 1.45, 40.2)
			_story_cs_look_start = Vector3(0.3, fy4 + 1.25, 43.0)
			_story_cs_look_end = Vector3(0.3, fy4 + 1.15, 43.0)
			subtitle = "Sari: \"Bima! Kakiku nyangkut akar! Tolong!\""
		"ch3_cliffhanger_outro":
			_story_cs_duration = 5.0
			_story_cs_cam_start = menu_camera.global_position if menu_camera.current else player.camera.global_position
			_story_cs_cam_end = _story_cs_cam_start
			_story_cs_look_start = player.global_position + Vector3(0.0, 1.4, -2.5)
			_story_cs_look_end = _story_cs_look_start
			if GameManager.ch3_choice == "save_villagers":
				subtitle = "Bima memutar badan ke arah Sari dan Jaka: \"Ikut aku lewat jalur belakang!\"\nKabut hitam menelan Dukuh Sela di belakang mereka..."
			else:
				subtitle = "Bima menerobos kabut mengejar bayangan Pak Hendra: \"Serahkan berkas arsip itu!\"\nPak Hendra lolos lewat bukit selatan — Bima terpaksa bergabung lagi dengan Sari, Jaka, & Pak Darma menuju rel utara..."
		"ch4_talk_sari":
			_story_cs_duration = 9.8
			var s4y: float = TerrainBuilder.height_at(-15.0, 1.4, false)
			_story_cs_cam_start = Vector3(-12.0, s4y + 1.56, 0.2)
			_story_cs_cam_end = Vector3(-12.6, s4y + 1.48, 1.6)
			_story_cs_look_start = Vector3(-15.0, s4y + 1.22, 1.4)
			_story_cs_look_end = Vector3(-15.0, s4y + 1.26, 1.4)
			subtitle = "Sari: \"Biar aku yang awasi kabut di selatan sambil jaga Jaka. Kamu cek mobil dinas sama buka jalur terowongan ya. Hati-hati, jangan bikin suara keras.\""
		"ch4_talk_jaka":
			_story_cs_duration = 13.8
			var j4y: float = TerrainBuilder.height_at(-13.8, 2.6, false)
			_story_cs_cam_start = Vector3(-11.4, j4y + 1.52, 1.2)
			_story_cs_cam_end = Vector3(-11.8, j4y + 1.42, 2.6)
			_story_cs_look_start = Vector3(-13.8, j4y + 1.22, 2.6)
			_story_cs_look_end = Vector3(-13.8, j4y + 1.25, 2.6)
			subtitle = "Jaka: \"Kakiku keseleo parah pas lari tadi... Denger, di pos jaga sisi barat ada tuas pemindah rel. Tarik ke jalur utara, terus dorong lori kayu buat jebol gerbang terowongan.\""
		"ch4_talk_darma":
			_story_cs_duration = 10.6
			var d4y: float = TerrainBuilder.height_at(-15.2, 3.4, false)
			_story_cs_cam_start = Vector3(-12.2, d4y + 1.62, 2.2)
			_story_cs_cam_end = Vector3(-12.8, d4y + 1.52, 3.4)
			_story_cs_look_start = Vector3(-15.2, d4y + 1.38, 3.4)
			_story_cs_look_end = Vector3(-15.2, d4y + 1.40, 3.4)
			subtitle = "Pak Darma: \"Di sisi barat rel ada mobil dinas Pak Hendra yang nyangkut. Coba kamu cek ke sana dulu. Kayaknya peta patok sama rekaman lama masih ada di dalam.\""
		"ch4_tunnel_talk_sari":
			_story_cs_duration = 5.4
			var ts4y: float = TerrainBuilder.height_at(-3.6, -58.6, false)
			_story_cs_cam_start = Vector3(-1.2, ts4y + 1.58, -56.4)
			_story_cs_cam_end = Vector3(-2.0, ts4y + 1.50, -57.2)
			_story_cs_look_start = Vector3(-3.6, ts4y + 1.34, -58.6)
			_story_cs_look_end = Vector3(-3.6, ts4y + 1.34, -58.6)
			subtitle = "Sari: \"Akhirnya kebuka! Ayo, jangan lama-lama di sini, langsung ke pos induk!\""
		"ch4_tunnel_talk_jaka":
			_story_cs_duration = 7.8
			var tj4y: float = TerrainBuilder.height_at(-2.4, -57.8, false)
			_story_cs_cam_start = Vector3(-0.2, tj4y + 1.56, -55.6)
			_story_cs_cam_end = Vector3(-1.0, tj4y + 1.48, -56.6)
			_story_cs_look_start = Vector3(-2.4, tj4y + 1.34, -57.8)
			_story_cs_look_end = Vector3(-2.4, tj4y + 1.34, -57.8)
			subtitle = "Jaka: \"Mantap, Bim! Terowongan itu tembus langsung ke belakang pos induk. Saatnya minta penjelasan dari Pak Hendra!\""
		"ch4_tunnel_talk_darma":
			_story_cs_duration = 6.6
			var td4y: float = TerrainBuilder.height_at(-4.5, -57.2, false)
			_story_cs_cam_start = Vector3(-2.1, td4y + 1.62, -55.0)
			_story_cs_cam_end = Vector3(-2.8, td4y + 1.54, -55.8)
			_story_cs_look_start = Vector3(-4.5, td4y + 1.38, -57.2)
			_story_cs_look_end = Vector3(-4.5, td4y + 1.38, -57.2)
			subtitle = "Pak Darma: \"Berkas asli tahun 66 ada di pos induk di balik terowongan ini. Kamu duluan masuk, Bima. Aku jaga belakang.\""
		"ch4_car_archive":
			_story_cs_duration = 14.6
			var cy_4: float = TerrainBuilder.height_at(-16.5, 36.0, false)
			_story_cs_cam_start = Vector3(-12.2, cy_4 + 1.8, 39.2)
			_story_cs_cam_end = Vector3(-13.8, cy_4 + 1.5, 35.6)
			_story_cs_look_start = Vector3(-16.5, cy_4 + 1.0, 36.0)
			_story_cs_look_end = Vector3(-16.5, cy_4 + 1.0, 36.0)
			var car_next: String = "Segera tarik tuas wesel di Pos Jaga Rel barat!" if QuestManager.is_ch4_briefing_done() else "Selesaikan koordinasi dengan Sari, Jaka & Pak Darma di tempat sembunyi!"
			subtitle = "Kaset Rekaman 1996: \"Catatan tim 96. Kalau lori didorong ke terowongan, jangan bunyikan apa-apa. Makhluk itu nggak lihat cahaya, dia ngejar suara.\"\n" + car_next
		"ch4_lever_switch":
			_story_cs_duration = 4.6
			var sby_4: float = TerrainBuilder.height_at(-11.5, -26.0, false)
			_story_cs_cam_start = Vector3(-9.2, sby_4 + 1.65, -24.0)
			_story_cs_cam_end = Vector3(-8.4, sby_4 + 1.8, -28.0)
			_story_cs_look_start = Vector3(-10.7, sby_4 + 1.15, -26.9)
			_story_cs_look_end = Vector3(0.0, sby_4 + 1.2, -40.0)
			subtitle = "KLANK! Tuas jalur rel berbunyi keras — jalur utama kini lurus ke terowongan!\nSegera dorong lori kayu di rel utama (3 tahap) untuk menjebol gerbang terowongan."
		"ch4_tunnel_breach":
			_story_cs_duration = 11.8
			var ty_4: float = TerrainBuilder.height_at(0.0, -67.0, false)
			_story_cs_cam_start = Vector3(-4.5, ty_4 + 2.4, -56.5)
			_story_cs_cam_end = Vector3(3.8, ty_4 + 2.2, -59.5)
			_story_cs_look_start = Vector3(0.0, ty_4 + 1.9, -67.0)
			_story_cs_look_end = Vector3(0.0, ty_4 + 2.0, -72.0)
			subtitle = "BRAKKK!! Lori kayu menghantam & menjebol gerbang besi terowongan!\nSari, Jaka & Pak Darma langsung berlari mendekati mulut terowongan utara..."
		"ch5_hendra_confess":
			_story_cs_duration = 22.5
			var fy5_c: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
			_story_cs_cam_start = Vector3(-4.6, fy5_c + 1.65, 5.2)
			_story_cs_cam_end = Vector3(-5.2, fy5_c + 1.55, 7.6)
			_story_cs_look_start = Vector3(-8.2, fy5_c + 1.38, 6.2)
			_story_cs_look_end = Vector3(-8.2, fy5_c + 1.38, 6.2)
			subtitle = "Pak Hendra: \"Tiga puluh tahun lalu, saya satu-satunya yang selamat dari sana. Lalu saya dipaksa menutup semua laporannya. Kalau kamu mau lihat kebenarannya, kunci ruang arsip masih saya simpan di ruang rapat sebelah timur.\""
		"ch5_blackout_event":
			_story_cs_duration = 6.4
			var fy5_b: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
			_story_cs_cam_start = Vector3(-5.2, fy5_b + 1.65, -5.2)
			_story_cs_cam_end = Vector3(0.0, fy5_b + 2.1, -18.5)
			_story_cs_look_start = Vector3(-8.2, fy5_b + 1.1, -6.5)
			_story_cs_look_end = Vector3(0.0, fy5_b + 1.8, -32.0)
			_sync_ch5_props()
			subtitle = "KLIK — LISTRIK POS INDUK PADAM TOTAL!\nBerkas 1966 mengungkap 3 Paku Bumi & Sang Penunggu. Sesuatu menembus halaman parkir!"
		"ch5_monster_rampage":
			_story_cs_duration = 5.2
			var fy5_r: float = TerrainBuilder.height_at(0.0, -28.0, false)
			_story_cs_cam_start = Vector3(-9.5, fy5_r + 2.4, -18.0)
			_story_cs_cam_end = Vector3(6.5, fy5_r + 1.85, -16.5)
			_story_cs_look_start = Vector3(0.0, fy5_r + 1.65, -34.0)
			_story_cs_look_end = Vector3(0.0, fy5_r + 1.85, -24.0)
			_sync_ch5_props()
			var p_anim: AnimationPlayer = _ch5_refs.get("parking_anim", null) as AnimationPlayer
			if p_anim != null and is_instance_valid(p_anim):
				WorldBuilder.play_npc_animation(p_anim, "mutant_run")
			AudioManager.play_sfx_3d("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", Vector3(0.0, fy5_r + 1.8, -28.0), -1.0, 56.0)
			GameManager.horror_pulse.emit(0.95)
			subtitle = "WUJUD ASLI PENUNGGU WONO PETENG MENGAMUK DI HALAMAN PARKIR!\nMatikan senter saat menyelinap — kembali ke Ruang Radio & temui Pak Hendra!"
		"ch5_hendra_key_handoff":
			_story_cs_duration = 8.4
			var fy5_k: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
			_story_cs_cam_start = Vector3(-5.0, fy5_k + 1.62, 6.8)
			_story_cs_cam_end = Vector3(-5.6, fy5_k + 1.55, 5.4)
			_story_cs_look_start = Vector3(-8.2, fy5_k + 1.35, 6.2)
			_story_cs_look_end = Vector3(-8.2, fy5_k + 1.35, 6.2)
			subtitle = "Pak Hendra: \"Ini kunci menuju gerbang utara. Listrik sudah mati. Waktumu nggak banyak lagi, Bima. Putuskan sekarang.\""
		"ch6_pursuit_awakening":
			_story_cs_duration = 4.8
			var y6_p: float = TerrainBuilder.height_at(0.0, -56.0, false)
			_story_cs_cam_start = Vector3(-6.0, y6_p + 2.4, -38.0)
			_story_cs_cam_end = Vector3(5.2, y6_p + 2.1, -46.0)
			_story_cs_look_start = Vector3(0.0, y6_p + 1.5, -54.0)
			_story_cs_look_end = Vector3(0.0, y6_p + 2.0, -68.0)
			GameManager.horror_pulse.emit(0.85)
			AudioManager.play_sfx("res://assets/audio/sfx/ch6_patok_break.ogg", -4.5, 0.04)
			subtitle = "Pak Darma: \"Bima! Berhenti! Jangan rusak semuanya!\""
		"ch7_altar_awakening":
			_story_cs_duration = 5.4
			var y7_a: float = TerrainBuilder.height_at(0.0, 0.0, false)
			_story_cs_cam_start = Vector3(-9.5, y7_a + 3.2, 11.5)
			_story_cs_cam_end = Vector3(7.5, y7_a + 2.6, 8.5)
			_story_cs_look_start = Vector3(0.0, y7_a + 1.8, 0.0)
			_story_cs_look_end = Vector3(0.0, y7_a + 1.4, -1.5)
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -5.0, 0.02)
			subtitle = "Bima: \"Ketiga lenteranya nyala! Kabutnya kebuka... itu altar segelnya di tengah!\""
		"ch3_sub_ladang_intro":
			_story_cs_duration = 13.5
			var y_s3l: float = TerrainBuilder.height_at(0.0, -18.0, false)
			_story_cs_cam_start = Vector3(-9.0, TerrainBuilder.height_at(-9.0, 32.0, false) + 4.4, 32.0)
			_story_cs_cam_end = Vector3(7.5, TerrainBuilder.height_at(7.5, 10.0, false) + 3.4, 10.0)
			_story_cs_look_start = Vector3(0.0, y_s3l + 2.4, -22.0)
			_story_cs_look_end = Vector3(0.0, y_s3l + 2.0, -31.0)
			subtitle = "Bima: \"Sunyi banget ladang tembakau ini... kayak ditinggal buru-buru. Los pengeringan di ujung sana masih berdiri, coba cek ke dalam deh, siapa tahu warga ninggalin catatan.\""
		"ch3_sub_sendang_intro":
			_story_cs_duration = 13.27
			var y_s3s: float = TerrainBuilder.height_at(0.0, -24.0, false)
			_story_cs_cam_start = Vector3(8.5, TerrainBuilder.height_at(8.5, 30.0, false) + 4.2, 30.0)
			_story_cs_cam_end = Vector3(-6.5, TerrainBuilder.height_at(-6.5, 8.0, false) + 3.2, 8.0)
			_story_cs_look_start = Vector3(0.0, y_s3s + 1.8, -18.0)
			_story_cs_look_end = Vector3(0.0, y_s3s + 1.6, -27.2)
			subtitle = "Bima: \"Hawanya langsung dingin pas masuk area makam. Di ujung jalur itu kayaknya sendang keramat yang warga omongin. Pelan-pelan aja, lihat ada batu prasasti atau nggak di pinggir air.\""
		"ch3_sub_lereng_intro":
			_story_cs_duration = 12.83
			var y_s3p: float = TerrainBuilder.height_at(-6.8, -24.4, false)
			_story_cs_cam_start = Vector3(8.0, TerrainBuilder.height_at(8.0, 28.0, false) + 4.8, 28.0)
			_story_cs_cam_end = Vector3(-4.0, TerrainBuilder.height_at(-4.0, 6.0, false) + 3.6, 6.0)
			_story_cs_look_start = Vector3(-4.0, y_s3p + 2.2, -18.0)
			_story_cs_look_end = Vector3(-6.8, y_s3p + 1.8, -24.4)
			subtitle = "Bima: \"Anginnya kenceng banget di lereng selatan. Itu pos rondanya di depan... aneh, jalur keluar dukuh malah dirantai begini. Harus dicek meja di dalam pos, pasti ada surat perintahnya.\""
		"ch4_sub_gerbong_intro":
			_story_cs_duration = 13.11
			var y_s4g: float = TerrainBuilder.height_at(0.0, -26.0, false)
			_story_cs_cam_start = Vector3(-8.5, TerrainBuilder.height_at(-8.5, 32.0, false) + 4.4, 32.0)
			_story_cs_cam_end = Vector3(7.0, TerrainBuilder.height_at(7.0, 8.0, false) + 3.4, 8.0)
			_story_cs_look_start = Vector3(0.0, y_s4g + 2.0, -16.0)
			_story_cs_look_end = Vector3(0.0, y_s4g + 2.0, -33.6)
			subtitle = "Bima: \"Deretan gerbong kayu tua semua... udah puluhan tahun mangkrak di rel mati ini. Coba susuri sampai gerbong paling ujung, kali aja manifest muatannya masih kebaca.\""
		"ch4_sub_sinyal_intro":
			_story_cs_duration = 14.4
			var y_s4s: float = TerrainBuilder.height_at(0.0, -30.5, false)
			_story_cs_cam_start = Vector3(9.0, TerrainBuilder.height_at(9.0, 26.0, false) + 5.2, 26.0)
			_story_cs_cam_end = Vector3(-6.5, TerrainBuilder.height_at(-6.5, 4.0, false) + 4.4, 4.0)
			_story_cs_look_start = Vector3(0.0, y_s4s + 3.6, -24.0)
			_story_cs_look_end = Vector3(0.0, y_s4s + 2.8, -30.5)
			subtitle = "Bima: \"Gardu sinyalnya lumayan tinggi juga di atas bukit. Dari sini semua jalur wesel kelihatan jelas. Coba naik dan cek mesin telegrafnya, siapa tahu log tahun sembilan enam masih nyangkut.\""
		"ch4_sub_bengkel_intro":
			_story_cs_duration = 13.81
			var y_s4b: float = TerrainBuilder.height_at(3.2, -32.4, false)
			_story_cs_cam_start = Vector3(-8.0, TerrainBuilder.height_at(-8.0, 30.0, false) + 4.6, 30.0)
			_story_cs_cam_end = Vector3(7.5, TerrainBuilder.height_at(7.5, 8.0, false) + 3.6, 8.0)
			_story_cs_look_start = Vector3(0.0, y_s4b + 2.5, -20.0)
			_story_cs_look_end = Vector3(3.2, y_s4b + 2.0, -32.4)
			subtitle = "Bima: \"Bau karat sama oli lama masih nyengat banget di bengkel ini. Meja mekaniknya di bagian dalam bangsal... coba cari buku servis loko, mungkin ada petunjuk soal jalur terowongan.\""
		"ch5_sub_genset_intro":
			_story_cs_duration = 11.68
			var y_s5g: float = TerrainBuilder.height_at(0.2, -28.6, false)
			_story_cs_cam_start = Vector3(-8.5, TerrainBuilder.height_at(-8.5, 28.0, false) + 4.5, 28.0)
			_story_cs_cam_end = Vector3(7.5, TerrainBuilder.height_at(7.5, 6.0, false) + 3.4, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s5g + 2.2, -20.0)
			_story_cs_look_end = Vector3(0.2, y_s5g + 1.8, -28.6)
			subtitle = "Bima: \"Dengungan kabelnya masih terasa samar. Ini rumah genset utama Pos Induk... pasti ada buku catatan teknisi di dalam gardu soal jaringan listrik kantor ini.\""
		"ch5_sub_radio_intro":
			_story_cs_duration = 13.07
			var y_s5r: float = TerrainBuilder.height_at(-2.5, -32.2, false)
			_story_cs_cam_start = Vector3(9.5, TerrainBuilder.height_at(9.5, 28.0, false) + 5.6, 28.0)
			_story_cs_cam_end = Vector3(-7.0, TerrainBuilder.height_at(-7.0, 6.0, false) + 4.4, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s5r + 6.5, -28.0)
			_story_cs_look_end = Vector3(-2.5, y_s5r + 2.4, -32.2)
			subtitle = "Bima: \"Menara pemancarnya tinggi banget, nyaris ketutup kabut. Kabin operatornya di bawah kaki menara itu. Kalau transmisi tahun sembilan enam diputus dari sini, log frekuensinya pasti ada di dalam.\""
		"ch5_sub_garasi_intro":
			_story_cs_duration = 14.73
			var y_s5i: float = TerrainBuilder.height_at(7.65, -24.55, false)
			_story_cs_cam_start = Vector3(-7.5, TerrainBuilder.height_at(-7.5, 28.0, false) + 4.5, 28.0)
			_story_cs_cam_end = Vector3(9.0, TerrainBuilder.height_at(9.0, 6.0, false) + 3.5, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s5i + 2.2, -20.0)
			_story_cs_look_end = Vector3(7.65, y_s5i + 1.8, -24.55)
			subtitle = "Bima: \"Bau asap kertas kebakar... masih belum hilang sepenuhnya. Di sebelah timur garasi dinas itu ada tungku insinerator. Cepat cek ke sana sebelum semua berkasnya beneran jadi abu.\""
		"ch6_sub_camp_intro":
			_story_cs_duration = 13.4
			var y_s6c: float = TerrainBuilder.height_at(0.6, -31.6, false)
			_story_cs_cam_start = Vector3(-8.0, TerrainBuilder.height_at(-8.0, 28.0, false) + 4.2, 28.0)
			_story_cs_cam_end = Vector3(7.0, TerrainBuilder.height_at(7.0, 6.0, false) + 3.2, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s6c + 1.8, -20.0)
			_story_cs_look_end = Vector3(0.6, y_s6c + 1.6, -31.6)
			subtitle = "Bima: \"Ini titik perkemahan terakhir Regu Polhut sembilan enam... tenda-tendanya udah lapuk ketelan rawa. Coba periksa tenda utama di ujung titian, mungkin jurnal komandan regunya masih ada.\""
		"ch6_sub_dermaga_intro":
			_story_cs_duration = 15.09
			var y_s6d: float = TerrainBuilder.height_at(-3.2, -32.4, false)
			_story_cs_cam_start = Vector3(8.5, TerrainBuilder.height_at(8.5, 28.0, false) + 4.0, 28.0)
			_story_cs_cam_end = Vector3(-7.0, TerrainBuilder.height_at(-7.0, 6.0, false) + 3.0, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s6d + 1.6, -18.0)
			_story_cs_look_end = Vector3(-3.2, y_s6d + 1.4, -32.4)
			subtitle = "Bima: \"Jembatan kayunya udah separuh tenggelam, licin banget. Di ujung dermaga sana ada bangkai perahu tua. Hati-hati melangkah, lihat apa yang masih tersisa di dekat perahu itu.\""
		"ch6_sub_sumur_intro":
			_story_cs_duration = 14.35
			var y_s6s: float = TerrainBuilder.height_at(0.0, -34.4, false)
			_story_cs_cam_start = Vector3(-9.0, TerrainBuilder.height_at(-9.0, 28.0, false) + 4.8, 28.0)
			_story_cs_cam_end = Vector3(7.5, TerrainBuilder.height_at(7.5, 6.0, false) + 3.8, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s6s + 2.6, -24.0)
			_story_cs_look_end = Vector3(0.0, y_s6s + 2.0, -34.4)
			subtitle = "Bima: \"Nggak nyangka ada reruntuhan candi setua ini di tengah rawa... lumutnya tebal banget. Di pelataran dekat sumur tua itu kayaknya ada prasasti batu, harus kubaca dulu.\""
		"ch7_sub_akar_intro":
			_story_cs_duration = 15.94
			var y_s7a: float = TerrainBuilder.height_at(0.0, -26.2, false)
			_story_cs_cam_start = Vector3(-7.5, TerrainBuilder.height_at(-7.5, 28.0, false) + 4.4, 28.0)
			_story_cs_cam_end = Vector3(6.5, TerrainBuilder.height_at(6.5, 6.0, false) + 3.4, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s7a + 2.4, -16.0)
			_story_cs_look_end = Vector3(0.0, y_s7a + 2.0, -26.2)
			subtitle = "Bima: \"Akar-akar beringinnya gede banget sampai membentuk lorong sendiri... udara di sini berat. Terus masuk ke ruang akar inti, aku harus tahu gimana akar ini nyambung ke segel.\""
		"ch7_sub_gamelan_intro":
			_story_cs_duration = 15.21
			var y_s7g: float = TerrainBuilder.height_at(0.0, -23.6, false)
			_story_cs_cam_start = Vector3(8.0, TerrainBuilder.height_at(8.0, 26.0, false) + 4.4, 26.0)
			_story_cs_cam_end = Vector3(-6.5, TerrainBuilder.height_at(-6.5, 6.0, false) + 3.2, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s7g + 2.2, -16.0)
			_story_cs_look_end = Vector3(0.0, y_s7g + 1.8, -23.6)
			subtitle = "Bima: \"Bale gamelannya masih utuh di tengah hutan segelap ini... merinding juga lihat gong perunggu sebesar itu. Coba dekati, mungkin ada catatan soal kidung tolak balanya.\""
		"ch7_sub_petilasan_intro":
			_story_cs_duration = 11.46
			var y_s7p: float = TerrainBuilder.height_at(0.0, -26.1, false)
			_story_cs_cam_start = Vector3(-8.0, TerrainBuilder.height_at(-8.0, 26.0, false) + 4.8, 26.0)
			_story_cs_cam_end = Vector3(6.5, TerrainBuilder.height_at(6.5, 6.0, false) + 3.8, 6.0)
			_story_cs_look_start = Vector3(0.0, y_s7p + 2.6, -18.0)
			_story_cs_look_end = Vector3(0.0, y_s7p + 2.0, -26.1)
			subtitle = "Bima: \"Undakan batu ini mengarah ke petilasan para sesepuh tahun enam enam. Sebelum balik ke Pendopo Inti, aku perlu baca wasiat terakhir mereka di atas altar sana.\""
		"ch3_sub_sendang_reveal":
			_story_cs_duration = 14.72
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.85, 0.0) - fwd * 2.4 + side * 1.9
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.55, 0.0) - fwd * 1.9 - side * 1.6
			_story_cs_look_start = p_pos + Vector3(0.0, 1.25, 0.0) + fwd * 1.6
			_story_cs_look_end = p_pos + Vector3(0.0, 1.15, 0.0) + fwd * 1.8
			GameManager.horror_pulse.emit(0.45)
			subtitle = "Bima: \"Delapan belas nama keluarga pendiri, siklus lima belas tahun, dan lonceng berhenti jam 18:15... 1815! Ini pasti kode gembok peti arsip di Balai Desa.\""
		"ch4_sub_sinyal_reveal":
			_story_cs_duration = 9.37
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.75, 0.0) - fwd * 2.1 + side * 1.6
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.60, 0.0) - fwd * 1.8 - side * 1.4
			_story_cs_look_start = p_pos + Vector3(0.0, 1.25, 0.0) + fwd * 1.4
			_story_cs_look_end = p_pos + Vector3(0.0, 1.20, 0.0) + fwd * 1.5
			GameManager.horror_pulse.emit(0.55)
			subtitle = "Bima: \"Jadi wesel utara sengaja dikunci dan lampu sinyal dimatiin biar nggak ada saksi waktu regu '96 terjebak... mereka beneran ditutup-tutupi dari atas.\""
		"ch5_sub_garasi_reveal":
			_story_cs_duration = 10.46
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.85, 0.0) - fwd * 2.3 + side * 1.8
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.55, 0.0) - fwd * 1.9 - side * 1.5
			_story_cs_look_start = p_pos + Vector3(0.0, 1.20, 0.0) + fwd * 1.5
			_story_cs_look_end = p_pos + Vector3(0.0, 1.15, 0.0) + fwd * 1.7
			GameManager.horror_pulse.emit(0.45)
			subtitle = "Bima: \"Untung belum kebakar habis! Di sobekan peta ini jelas tertulis tiga Paku Bumi di rawa: Beringin Tua, Sumur Darah, sama Batu Altar. Peta ini bakal nyelametin kita nanti.\""
		"ch6_sub_camp_reveal":
			_story_cs_duration = 17.18
			_story_cs_cam_start = p_pos + Vector3(0.0, 1.85, 0.0) - fwd * 2.4 + side * 1.8
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.60, 0.0) - fwd * 2.0 - side * 1.6
			_story_cs_look_start = p_pos + Vector3(0.0, 1.20, 0.0) + fwd * 1.5
			_story_cs_look_end = p_pos + Vector3(0.0, 1.15, 0.0) + fwd * 1.7
			GameManager.horror_pulse.emit(0.62)
			subtitle = "Bima: \"Jadi malam gerhana '96 itu... Pak Hendra kabur duluan ninggalin Bagus, adiknya Pak Darma, bareng Suyono dan Tarto di rawa ini. Pantes Pak Darma nggak pernah mau percaya sama dinas lagi.\""
		"ch7_sub_petilasan_reveal":
			_story_cs_duration = 11.9
			_story_cs_cam_start = p_pos + Vector3(0.0, 2.05, 0.0) - fwd * 2.6 + side * 2.0
			_story_cs_cam_end = p_pos + Vector3(0.0, 1.70, 0.0) - fwd * 2.1 - side * 1.8
			_story_cs_look_start = p_pos + Vector3(0.0, 1.35, 0.0) + fwd * 1.7
			_story_cs_look_end = p_pos + Vector3(0.0, 1.25, 0.0) + fwd * 1.9
			GameManager.horror_pulse.emit(0.58)
			subtitle = "Bima: \"Mengunci ulang demi desa, atau memutus kutukan ini selamanya... semua sekarang ada di tanganku. Ayo balik ke Pendopo Inti dan selesaikan ini.\""
		_:
			_finish_story_cutscene()
			return

	# Jaminan voice line untuk setiap cutscene cerita Ch 1 - Ch 7 (tanpa overlap bila voice sudah aktif)
	var cs_voice_map: Dictionary = {
		"ch1_hendra_welcome": "res://assets/audio/voices/voice_hendra_ch1_welcome.ogg",
		"arrive_post": "res://assets/audio/voices/voice_ch1_arrive_post.ogg",
		"day1_unpack": "res://assets/audio/voices/voice_ch1_day1_unpack.ogg",
		"read_logbook": "res://assets/audio/voices/voice_ch1_read_logbook.ogg",
		"day1_clear_logs": "res://assets/audio/voices/voice_ch1_day1_clear_logs.ogg",
		"day1_coffee": "res://assets/audio/voices/voice_ch1_day1_coffee.ogg",
		"start_genset": "res://assets/audio/voices/voice_ch1_start_genset.ogg",
		"day1_lock_door": "res://assets/audio/voices/voice_ch1_day1_lock_door.ogg",
		"day1_radio": "res://assets/audio/voices/voice_darma_ht_day1.ogg",
		"day2_door_open": "res://assets/audio/voices/voice_ch1_day2_door_open.ogg",
		"day2_patok": "res://assets/audio/voices/voice_ch1_day2_patok.ogg",
		"day2_antenna": "res://assets/audio/voices/voice_ch1_day2_antenna.ogg",
		"day2_supply": "res://assets/audio/voices/voice_ch1_day2_supply.ogg",
		"day2_radio_night": "res://assets/audio/voices/voice_darma_ht_day2.ogg",
		"day3_genset_sabotaged": "res://assets/audio/voices/voice_bima_genset_sabotaged.ogg",
		"day3_road_blocked": "res://assets/audio/voices/voice_ch1_day3_road_blocked.ogg",
		"day3_supplies_packed": "res://assets/audio/voices/voice_ch1_day3_supplies_packed.ogg",
		"day3_torn_pages": "res://assets/audio/voices/voice_bima_torn_pages.ogg",
		"day3_radio_last": "res://assets/audio/voices/voice_darma_ht_day3.ogg",
		"ch2_post_radio_report": "res://assets/audio/voices/voice_hendra_post_ch2_suspicious.ogg",
		"ch3_cliffhanger": "res://assets/audio/voices/voice_ch3_gapura_monster.ogg",
		"ch4_chase_victory": "res://assets/audio/voices/voice_ch4_chase_victory.ogg",
		"ch4_chase_fail_sari": "res://assets/audio/voices/voice_ch4_chase_fail_sari.ogg",
		"ch4_car_archive": "res://assets/audio/voices/voice_ch4_tape_1996.ogg",
		"ch4_talk_sari": "res://assets/audio/voices/voice_ch4_talk_sari.ogg",
		"ch4_talk_jaka": "res://assets/audio/voices/voice_ch4_talk_jaka.ogg",
		"ch4_talk_darma": "res://assets/audio/voices/voice_ch4_talk_darma.ogg",
		"ch4_tunnel_talk_sari": "res://assets/audio/voices/voice_ch4_tunnel_sari.ogg",
		"ch4_tunnel_talk_jaka": "res://assets/audio/voices/voice_ch4_tunnel_jaka.ogg",
		"ch4_tunnel_talk_darma": "res://assets/audio/voices/voice_ch4_tunnel_darma.ogg",
		"ch5_hendra_confess": "res://assets/audio/voices/voice_ch5_hendra_confess.ogg",
		"ch5_hendra_key_handoff": "res://assets/audio/voices/voice_ch5_hendra_decision.ogg",
		"ch6_pursuit_awakening": "res://assets/audio/voices/voice_ch6_pursuit_start.ogg",
		"ch7_altar_awakening": "res://assets/audio/voices/voice_ch7_altar_open.ogg",
		"ch3_sub_ladang_intro": "res://assets/audio/voices/voice_bima_sub_ch3_ladang.ogg",
		"ch3_sub_sendang_intro": "res://assets/audio/voices/voice_bima_sub_ch3_sendang.ogg",
		"ch3_sub_lereng_intro": "res://assets/audio/voices/voice_bima_sub_ch3_lereng.ogg",
		"ch4_sub_gerbong_intro": "res://assets/audio/voices/voice_bima_sub_ch4_gerbong.ogg",
		"ch4_sub_sinyal_intro": "res://assets/audio/voices/voice_bima_sub_ch4_sinyal.ogg",
		"ch4_sub_bengkel_intro": "res://assets/audio/voices/voice_bima_sub_ch4_bengkel.ogg",
		"ch5_sub_genset_intro": "res://assets/audio/voices/voice_bima_sub_ch5_genset.ogg",
		"ch5_sub_radio_intro": "res://assets/audio/voices/voice_bima_sub_ch5_radio.ogg",
		"ch5_sub_garasi_intro": "res://assets/audio/voices/voice_bima_sub_ch5_garasi.ogg",
		"ch6_sub_camp_intro": "res://assets/audio/voices/voice_bima_sub_ch6_camp.ogg",
		"ch6_sub_dermaga_intro": "res://assets/audio/voices/voice_bima_sub_ch6_dermaga.ogg",
		"ch6_sub_sumur_intro": "res://assets/audio/voices/voice_bima_sub_ch6_sumur.ogg",
		"ch7_sub_akar_intro": "res://assets/audio/voices/voice_bima_sub_ch7_akar.ogg",
		"ch7_sub_gamelan_intro": "res://assets/audio/voices/voice_bima_sub_ch7_gamelan.ogg",
		"ch7_sub_petilasan_intro": "res://assets/audio/voices/voice_bima_sub_ch7_petilasan.ogg",
		"ch3_sub_sendang_reveal": "res://assets/audio/voices/voice_bima_reveal_ch3_sendang.ogg",
		"ch4_sub_sinyal_reveal": "res://assets/audio/voices/voice_bima_reveal_ch4_sinyal.ogg",
		"ch5_sub_garasi_reveal": "res://assets/audio/voices/voice_bima_reveal_ch5_garasi.ogg",
		"ch6_sub_camp_reveal": "res://assets/audio/voices/voice_bima_reveal_ch6_camp.ogg",
		"ch7_sub_petilasan_reveal": "res://assets/audio/voices/voice_bima_reveal_ch7_petilasan.ogg",
	}
	if cs_voice_map.has(cutscene_id) and not AudioManager.is_voice_playing():
		AudioManager.play_voice(str(cs_voice_map[cutscene_id]), -1.5)

	if mobile_hud.has_method("set_cutscene_subtitle"):
		mobile_hud.call("set_cutscene_subtitle", subtitle)


func _update_story_cutscene(delta: float) -> void:
	if _sleep_waiting_title_card:
		return
	_story_cs_time += delta
	var t: float = clampf(_story_cs_time / maxf(0.1, _story_cs_duration), 0.0, 1.0)
	var ease_t: float = t * t * (3.0 - 2.0 * t)

	if _story_cs_id == "ch1_hendra_welcome":
		var h_node_u: Node3D = _ch1_hendra.get("node", null) as Node3D
		var h_anim_u: AnimationPlayer = _ch1_hendra.get("anim", null) as AnimationPlayer
		if _story_cs_beat == 0:
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
			menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
			if _story_cs_time >= 17.3 and (not AudioManager.is_voice_playing() or _story_cs_time >= 19.0):
				_story_cs_beat = 1
				_hendra_phase_time = 0.0
				WorldBuilder.play_npc_animation(h_anim_u, "talking")
				AudioManager.play_voice("res://assets/audio/voices/voice_hendra_ask_understand.ogg", -1.5)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Sudah jelas semua tugasnya, Bima? Ada yang perlu saya ulang?\"")
				if mobile_hud.has_method("show_cutscene_choices"):
					mobile_hud.call("show_cutscene_choices", "Pak Hendra: \"Kamu paham tidak?\"", [
						{"id": "not_understood", "label": "Belum paham, Pak (Tolong jelaskan ulang)"},
						{"id": "understood", "label": "Sudah paham, Pak"},
					])
			return
		elif _story_cs_beat == 1:
			_hendra_phase_time += delta
			menu_camera.global_position = _story_cs_cam_end
			menu_camera.look_at(_story_cs_look_end, Vector3.UP)
			if _hendra_phase_time >= 3.8 and not AudioManager.is_voice_playing():
				WorldBuilder.play_npc_animation(h_anim_u, "idle")
			return
		elif _story_cs_beat == 2:
			_hendra_phase_time += delta
			var b2_cam_pos: Vector3 = _story_cs_cam_end.lerp(Vector3(0.45, _hendra_walk_start.y + 1.58, 10.45), clampf(_hendra_phase_time / 20.0, 0.0, 1.0))
			menu_camera.global_position = b2_cam_pos
			menu_camera.look_at(_hendra_walk_start + Vector3(0.0, 1.48, 0.0), Vector3.UP)
			if _hendra_sub_stage == 0:
				var bima_max_t: float = 6.2 if _hendra_choice_branch == "not_understood" else 5.4
				var bima_min_t: float = 4.0 if _hendra_choice_branch == "not_understood" else 3.5
				if _hendra_phase_time >= bima_max_t or (not AudioManager.is_voice_playing() and _hendra_phase_time >= bima_min_t):
					_hendra_sub_stage = 1
					_hendra_phase_time = 0.0
					WorldBuilder.play_npc_animation(h_anim_u, "talking")
					if _hendra_choice_branch == "not_understood":
						AudioManager.play_voice("res://assets/audio/voices/voice_hendra_reexplain.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Baik, saya ringkas. Taruh barang di kamar, cek buku log, bersihkan halaman, nyalakan genset menjelang gelap, lalu lapor lewat HT jam setengah sembilan malam.\"")
					else:
						AudioManager.play_voice("res://assets/audio/voices/voice_hendra_understood.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Bagus. Satu pesan penting: kalau kabut malam sudah turun, jangan pernah keluar dari jalur setapak. Saya kembali ke kantor dulu.\"")
				return
			var walk_trigger_t: float = 12.4 if _hendra_choice_branch == "not_understood" else 10.2
			if _hendra_phase_time >= walk_trigger_t or (not AudioManager.is_voice_playing() and _hendra_phase_time >= 4.0):
				_story_cs_beat = 3
				_hendra_phase_time = 0.0
				_hendra_sub_stage = 0
				WorldBuilder.play_npc_animation(h_anim_u, "idle")
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch1_hendra_bye.ogg", 1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Siap, Pak Hendra. Terima kasih arahannya. Hati-hati di jalan, Pak.\"")
			return
		elif _story_cs_beat == 3:
			_hendra_phase_time += delta
			menu_camera.global_position = Vector3(0.45, _hendra_walk_start.y + 1.58, 10.45)
			menu_camera.look_at(_hendra_walk_start + Vector3(0.0, 1.48, 0.0), Vector3.UP)
			if _hendra_sub_stage == 0:
				if _hendra_phase_time >= 3.7 or (not AudioManager.is_voice_playing() and _hendra_phase_time >= 2.5):
					_hendra_sub_stage = 1
					_hendra_phase_time = 0.0
					WorldBuilder.play_npc_animation(h_anim_u, "talking")
					AudioManager.play_voice("res://assets/audio/voices/voice_hendra_ch1_bye.ogg", -1.0)
					if mobile_hud.has_method("set_cutscene_subtitle"):
						mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Sama-sama, Bima. Jaga pos baik-baik. Kalau ada apa-apa, langsung lapor lewat HT. Saya jalan dulu.\"")
				return
			if _hendra_phase_time >= 7.3 or (not AudioManager.is_voice_playing() and _hendra_phase_time >= 5.0):
				_story_cs_beat = 4
				_hendra_phase_time = 0.0
				_hendra_sub_stage = 0
				WorldBuilder.play_npc_animation(h_anim_u, "walking")
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Pak Hendra berjalan kembali meninggalkan Pos Sektor IV...")
			return
		elif _story_cs_beat == 4:
			_hendra_phase_time += delta
			var walk_dur_h: float = 8.5
			var wt_h: float = clampf(_hendra_phase_time / walk_dur_h, 0.0, 1.0)
			if is_instance_valid(h_node_u):
				var target_road: Vector3 = Vector3(0.25, TerrainBuilder.height_at(0.25, 25.0, false), 25.0)
				var cur_h: Vector3 = _hendra_walk_start.lerp(target_road, wt_h)
				cur_h.y = TerrainBuilder.height_at(cur_h.x, cur_h.z, false)
				h_node_u.global_position = cur_h
				var face_dir: Vector3 = target_road - _hendra_walk_start
				var target_yaw: float = atan2(face_dir.x, face_dir.z)
				h_node_u.rotation.y = lerp_angle(h_node_u.rotation.y, target_yaw, minf(1.0, delta * 5.0))
				var cam_follow: Vector3 = Vector3(0.45, _hendra_walk_start.y + 1.62, 10.45).lerp(Vector3(-0.35, _hendra_walk_start.y + 1.85, 11.8), wt_h)
				menu_camera.global_position = cam_follow
				menu_camera.look_at(cur_h + Vector3(0.0, 1.38, 0.0), Vector3.UP)
			if _hendra_phase_time >= walk_dur_h and (not AudioManager.is_voice_playing() or _hendra_phase_time >= 13.5):
				_finish_story_cutscene()
			return
	elif _story_cs_id == "ch2_post_radio_report":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 7.3 and _story_cs_beat < 1:
			_story_cs_beat = 1
			AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -6.0, 0.04)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Sinyal terputus total. Jawaban Pak Hendra terlalu mencurigakan...\nBima mengambil Buku Log Terakhir dan tetap berangkat ke Dukuh Sela!")
	elif _story_cs_id == "ch3_cliffhanger":
		var yn_c: float = TerrainBuilder.height_at(0.0, -74.0, false)
		var ys_c: float = TerrainBuilder.height_at(0.0, 72.0, false)
		if _story_cs_time < 12.8:
			var bt0: float = clampf(_story_cs_time / 12.8, 0.0, 1.0)
			var walk_t0: float = clampf(_story_cs_time / 7.0, 0.0, 1.0)
			if _cs_monster_node != null and is_instance_valid(_cs_monster_node):
				var mz0: float = lerpf(-79.0, -73.5, walk_t0)
				_cs_monster_node.global_position = Vector3(0.0, TerrainBuilder.height_at(0.0, mz0, false), mz0)
				_cs_monster_node.rotation.y = 0.0
			if _story_cs_time >= 7.0 and _story_cs_beat < 1:
				_story_cs_beat = 1
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "scream")
					_cs_monster_anim.speed_scale = 1.0
				AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_cliff_b1.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Mundur, Sari! Jangan mendekat ke gapura! Itu bukan manusia... sosok itu meremukkan batu segelnya!\"")
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, bt0)
			menu_camera.look_at(Vector3(0.0, yn_c + 1.9, -74.0), Vector3.UP)
		elif _story_cs_time < 18.7:
			if _story_cs_beat < 2:
				_story_cs_beat = 2
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "attack_2")
				AudioManager.play_sfx_3d("res://assets/audio/sfx/jumpscare_stinger_short.ogg", Vector3(0.0, yn_c + 2.5, -74.0), -1.5, 95.0)
				AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.0, 0.05)
				GameManager.horror_pulse.emit(0.95)
				if _ch3_npcs.has("darma") and _ch3_npcs["darma"] is Dictionary:
					var d_nd: Node3D = _ch3_npcs["darma"].get("node", null) as Node3D
					if is_instance_valid(d_nd):
						d_nd.visible = false
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_cliff_b2.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Ya Tuhan, Pak Darma! Pak Darma masih dekat gerbang! Gapura batunya mulai retak!\"")
			var bt1: float = clampf((_story_cs_time - 12.8) / 5.9, 0.0, 1.0)
			var shake_x: float = sin(_story_cs_time * 38.0) * 0.16 * (1.0 - bt1 * 0.45)
			menu_camera.global_position = Vector3(-4.2 + bt1 * 8.4 + shake_x, yn_c + 2.35, -62.5)
			menu_camera.look_at(Vector3(0.0, yn_c + 2.0, -73.5), Vector3.UP)
		elif _story_cs_time < 24.9:
			if _story_cs_beat < 3:
				_story_cs_beat = 3
				if _cs_monster_node != null and is_instance_valid(_cs_monster_node):
					_cs_monster_node.global_position = Vector3(0.0, ys_c, 70.5)
					_cs_monster_node.rotation.y = PI
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "attack")
				AudioManager.play_sfx_3d("res://assets/audio/sfx/wood_chop.ogg", Vector3(0.0, ys_c + 2.0, 72.0), -1.0, 60.0)
				AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.5, 0.04)
				GameManager.horror_pulse.emit(1.0)
				_collapse_ch3_south_gate()
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_cliff_b3.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Awas, semuanya menunduk! Gapura Dukuh Sela ambruk! Jalan pulang kita tertutup total!\"")
			var bt2: float = clampf((_story_cs_time - 18.7) / 6.2, 0.0, 1.0)
			var shake_s: float = sin(_story_cs_time * 42.0) * 0.18 * (1.0 - bt2 * 0.6)
			menu_camera.global_position = Vector3(3.8 - bt2 * 3.2 + shake_s, ys_c + 2.15, 60.5)
			menu_camera.look_at(Vector3(0.0, ys_c + 1.85, 70.8), Vector3.UP)
		else:
			if _story_cs_beat < 4:
				_story_cs_beat = 4
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "scream")
				AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.0, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_cliff_b4.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Sosok itu menatap ke arah kita, Bima! Dia mulai berlari mengejar kita!\"")
			if _story_cs_time >= 29.5 and _story_cs_beat < 5:
				_story_cs_beat = 5
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "run")
					_cs_monster_anim.speed_scale = 1.4
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -2.5, 0.04)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_cliff_b5.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Jangan diam di sini! Ikuti aku ke jalur rel lori tua di utara! Lari sekarang, jangan menoleh ke belakang!\"")
			var bt3: float = clampf((_story_cs_time - 25.5) / 9.0, 0.0, 1.0)
			if _cs_monster_node != null and is_instance_valid(_cs_monster_node) and _story_cs_time >= 29.2:
				var charge_t: float = clampf((_story_cs_time - 29.2) / 5.3, 0.0, 1.0)
				var mz_charge: float = lerpf(70.5, 61.5, charge_t)
				_cs_monster_node.global_position = Vector3(0.0, TerrainBuilder.height_at(0.0, mz_charge, false), mz_charge)
			menu_camera.global_position = Vector3(lerpf(0.6, -2.2, bt3), ys_c + 1.85, lerpf(60.5, 57.5, bt3))
			menu_camera.look_at(Vector3(0.0, ys_c + 1.65, lerpf(70.5, 62.0, bt3)), Vector3.UP)
			if _story_cs_time >= 36.6 and mobile_hud.has_method("set_cutscene_fade"):
				mobile_hud.call("set_cutscene_fade", clampf((_story_cs_time - 35.5) / 2.0, 0.0, 1.0))
	elif _story_cs_id == "ch4_chase_victory":
		var vy_c: float = TerrainBuilder.height_at(-14.5, 2.2, false)
		var my_c: float = TerrainBuilder.height_at(0.0, 4.0, false)
		if _story_cs_time < 16.0:
			var vt0: float = clampf(_story_cs_time / 16.0, 0.0, 1.0)
			if _story_cs_time >= 6.8 and _story_cs_beat < 1:
				_story_cs_beat = 1
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "scream")
				AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -4.0, 0.05)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_vic_b1.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Dia... dia berhenti di dekat rel utama, Bima. Napasnya terdengar keras sekali... apa dia melihat kita?\"")
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, vt0)
			menu_camera.look_at(Vector3(0.0, my_c + 1.8, 4.0), Vector3.UP)
		elif _story_cs_time < 27.5:
			if _story_cs_beat < 2:
				_story_cs_beat = 2
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "run")
					_cs_monster_anim.speed_scale = 1.32
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -5.5, 0.05)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_vic_b2.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Diam, Sari. Lihat... makhluk itu ragu mendekati kawasan depo ini. Dia berbalik... dia lari masuk kembali ke dalam hutan gelap!\"")
			var vt1: float = clampf((_story_cs_time - 13.0) / 14.5, 0.0, 1.0)
			if _cs_monster_node != null and is_instance_valid(_cs_monster_node):
				var fx_m: float = lerpf(0.0, 28.0, vt1)
				var fz_m: float = lerpf(4.0, 26.0, vt1)
				_cs_monster_node.global_position = Vector3(fx_m, TerrainBuilder.height_at(fx_m, fz_m, false), fz_m)
				var target_flee_yaw: float = atan2(28.0, 22.0)
				_cs_monster_node.rotation.y = lerp_angle(_cs_monster_node.rotation.y, target_flee_yaw, clampf(delta * 5.0, 0.0, 1.0))
				if vt1 >= 0.92:
					_cs_monster_node.visible = false
			menu_camera.global_position = Vector3(lerpf(-15.8, -9.8, vt1), vy_c + 2.2, lerpf(6.2, 6.8, vt1))
			menu_camera.look_at(Vector3(lerpf(0.0, 22.0, vt1), my_c + 1.6, lerpf(4.0, 20.0, vt1)), Vector3.UP)
		else:
			if _story_cs_beat < 3:
				_story_cs_beat = 3
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_vic_b3.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					var sari_relieved_line: String = "Sari: \"Syukurlah... untung kau sempat balik bergabung setelah mengejar Pak Hendra tadi. Kaki Jaka dan Pak Darma sudah gemetar semua.\"" if GameManager.ch3_choice == "chase_hendra" else "Sari: \"Syukurlah... kaki Jaka dan Pak Darma sudah gemetar semua. Kita benar-benar nyaris tidak selamat tadi.\""
					mobile_hud.call("set_cutscene_subtitle", sari_relieved_line)
			if _story_cs_time >= 39.2 and _story_cs_beat < 4:
				_story_cs_beat = 4
				if _cs_ch4_bima_anim != null and is_instance_valid(_cs_ch4_bima_anim):
					WorldBuilder.play_npc_animation(_cs_ch4_bima_anim, "talking")
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_vic_b4.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Kalian tetap bersembunyi di dekat Depo Loko Tua ini, jangan keluar dulu. Aku akan berkeliling memeriksa sekitar stasiun untuk mencari informasi dan jalan keluar.\"")
			var vt2: float = clampf((_story_cs_time - 27.5) / 22.5, 0.0, 1.0)
			menu_camera.global_position = Vector3(lerpf(-10.2, -11.2, vt2), vy_c + 1.65, lerpf(0.2, 4.8, vt2))
			menu_camera.look_at(Vector3(-14.5, vy_c + 1.20, 2.2), Vector3.UP)
			if _story_cs_time >= 49.0 and mobile_hud.has_method("set_cutscene_fade"):
				mobile_hud.call("set_cutscene_fade", clampf((_story_cs_time - 48.3) / 1.7, 0.0, 1.0))
	elif _story_cs_id == "ch4_chase_fail_sari":
		var fy_f: float = TerrainBuilder.height_at(0.0, 42.0, false)
		if _story_cs_time < 9.2:
			var ft0: float = clampf(_story_cs_time / 9.2, 0.0, 1.0)
			if _cs_monster_node != null and is_instance_valid(_cs_monster_node):
				var mx_f: float = lerpf(0.6, 0.3, ft0)
				var mz_f: float = lerpf(49.5, 43.4, ft0)
				_cs_monster_node.global_position = Vector3(mx_f, TerrainBuilder.height_at(mx_f, mz_f, false), mz_f)
				_cs_monster_node.rotation.y = atan2(0.3 - mx_f, 42.5 - mz_f)
			if _story_cs_time >= 3.6 and _story_cs_beat < 1:
				_story_cs_beat = 1
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_fail_b1.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Sari! Tahan, aku balik menolongmu! Jangan mendekat, sialan!\"")
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ft0)
			menu_camera.look_at(Vector3(0.2, fy_f + 1.25, 42.8), Vector3.UP)
		else:
			if _story_cs_beat < 2:
				_story_cs_beat = 2
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "attack")
					_cs_monster_anim.speed_scale = 1.25
				AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.0, 0.03)
				AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -1.0, 0.03)
				GameManager.horror_pulse.emit(1.0)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_fail_b2.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Aaaakh! Dia menangkapku! Bima, lari!!\"")
			if _story_cs_time >= 14.0 and _story_cs_beat < 3:
				_story_cs_beat = 3
				if _cs_monster_anim != null:
					WorldBuilder.play_npc_animation(_cs_monster_anim, "attack_2")
				GameManager.horror_pulse.emit(1.0)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_fail_b3.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"TIDAK!! SARI!!\"")
			var ft1: float = clampf((_story_cs_time - 9.2) / 9.6, 0.0, 1.0)
			var sh_f: float = sin(_story_cs_time * 46.0) * 0.22 * (1.0 - ft1 * 0.4)
			menu_camera.global_position = Vector3(-1.8 + sh_f, fy_f + 1.45, 40.0 + ft1 * 0.6)
			menu_camera.look_at(Vector3(0.25, fy_f + 1.10, 42.6), Vector3.UP)
			if _story_cs_time >= 17.7 and mobile_hud.has_method("set_cutscene_fade"):
				mobile_hud.call("set_cutscene_fade", clampf((_story_cs_time - 16.6) / 2.2, 0.0, 1.0))
	elif _story_cs_id == "ch3_cliffhanger_outro":
		var out_fade: float = clampf((_story_cs_time - 2.6) / 2.2, 0.0, 1.0)
		if mobile_hud.has_method("set_cutscene_fade"):
			mobile_hud.call("set_cutscene_fade", out_fade)
	elif _story_cs_id == "wait_time_transition":
		var w_fade: float = 0.0
		if _story_cs_time < 1.3:
			w_fade = clampf(_story_cs_time / 1.2, 0.0, 1.0)
		elif _story_cs_time < 3.7:
			w_fade = 1.0
			var w_prog: float = clampf((_story_cs_time - 1.3) / 2.4, 0.0, 1.0)
			GameManager.hour_of_day = lerpf(_wait_start_hour, _wait_target_hour, w_prog)
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
			if not _wait_ambient_switched and w_prog >= 0.45:
				_wait_ambient_switched = true
				var is_night_t: bool = _wait_target_hour >= 19.0
				AudioManager.play_music("res://assets/audio/music/music_ch1_night.ogg" if is_night_t else "res://assets/audio/music/music_ch1_day.ogg", -15.5)
				AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_crickets.ogg" if is_night_t else "res://assets/audio/sfx/amb_forest_day_alive.ogg", -13.5)
		else:
			w_fade = clampf(1.0 - (_story_cs_time - 3.7) / 1.7, 0.0, 1.0)
		if mobile_hud.has_method("set_cutscene_fade"):
			mobile_hud.call("set_cutscene_fade", w_fade)
	elif _story_cs_id == "day5_night_terror":
		var py5_u: float = TerrainBuilder.height_at(0.0, 6.2, false)
		var dy5_u: float = TerrainBuilder.height_at(1.6, 19.5, false)
		if _story_cs_time < 3.4:
			# Fase 1: Bima melangkah hati-hati dari teras ke halaman sambil memantau gelapnya hujan
			var t1: float = clampf(_story_cs_time / 3.4, 0.0, 1.0)
			var e1: float = t1 * t1 * (3.0 - 2.0 * t1)
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, e1)
			menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, e1), Vector3.UP)
			menu_camera.fov = lerpf(62.0, 54.0, e1)
			if _story_bima != null and is_instance_valid(_story_bima):
				var wz: float = lerpf(6.2, 8.4, t1)
				_story_bima.global_position = Vector3(0.0, TerrainBuilder.height_at(0.0, wz, false), wz)
				_story_bima.rotation.y = 0.0
		elif _story_cs_time < 7.8:
			# Fase 2: Kilat menyambar, sosok berseragam Polhut diam menatap di tepi pepohonan
			if _story_cs_beat < 1:
				_story_cs_beat = 1
				WorldBuilder.play_npc_animation(_story_bima_anim, "idle")
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_thunder_close.ogg", -4.5, 0.03)
				AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -7.5, 0.03)
				GameManager.horror_pulse.emit(0.85)
			if _story_cs_time >= 4.5 and _story_cs_beat < 2:
				_story_cs_beat = 2
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Itu... seragam Polhut? Kenapa cuma diam di tengah hujan...\"")
			var t2: float = clampf((_story_cs_time - 3.4) / 4.4, 0.0, 1.0)
			var e2: float = t2 * t2 * (3.0 - 2.0 * t2)
			menu_camera.global_position = _story_cs_cam_end.lerp(Vector3(-0.35, py5_u + 1.56, 11.4), e2)
			menu_camera.look_at(Vector3(1.6, dy5_u + 1.48, 19.5), Vector3.UP)
			menu_camera.fov = lerpf(54.0, 42.0, e2)
			var ghost_a: float = clampf((_story_cs_time - 3.4) / 0.75, 0.0, 1.0) * 0.54
			if _story_cs_time > 4.2:
				ghost_a = clampf(0.50 + sin(_story_cs_time * 5.2) * 0.04, 0.42, 0.58)
			_set_day2_darma_alpha(ghost_a)
		else:
			# Fase 3: Kilat kedua, sosok lenyap seketika, Bima berbalik lari kembali ke teras pos
			if _story_cs_beat < 3:
				_story_cs_beat = 3
				_clear_day2_darma_apparition()
				AudioManager.play_sfx("res://assets/audio/sfx/sfx_thunder_rumble.ogg", -4.0, 0.03)
				GameManager.horror_pulse.emit(0.90)
				WorldBuilder.play_npc_animation(_story_bima_anim, "running")
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Hilang...! Cepat masuk dan kunci pintu pos!\"")
			var t3: float = clampf((_story_cs_time - 7.8) / 3.8, 0.0, 1.0)
			var e3: float = t3 * t3 * (3.0 - 2.0 * t3)
			menu_camera.global_position = Vector3(2.15, py5_u + 1.62, 5.2).lerp(Vector3(1.75, py5_u + 1.54, 4.3), e3)
			menu_camera.fov = 58.0
			if _story_bima != null and is_instance_valid(_story_bima):
				var rz: float = lerpf(8.4, 4.7, t3)
				_story_bima.global_position = Vector3(0.0, TerrainBuilder.height_at(0.0, rz, false), rz)
				_story_bima.rotation.y = PI
				menu_camera.look_at(_story_bima.global_position + Vector3(0.0, 1.35, 0.0), Vector3.UP)
				if t3 >= 1.0 and _story_cs_beat < 4:
					_story_cs_beat = 4
					WorldBuilder.play_npc_animation(_story_bima_anim, "idle")
			if _story_cs_time >= 12.1 and mobile_hud.has_method("set_cutscene_fade"):
				mobile_hud.call("set_cutscene_fade", clampf((_story_cs_time - 12.1) / 0.85, 0.0, 1.0))
	elif _story_cs_id == "sleep_to_day2" or _story_cs_id == "sleep_to_day3" or _story_cs_id == "sleep_to_day4" or _story_cs_id == "sleep_to_day5" or _story_cs_id == "sleep_to_day6" or _story_cs_id == "sleep_to_day7":
		# Animasi tidur & bangun tidur: langsung merem ke hitam (malam) -> kartu tanggal/waktu di layar hitam -> buka mata pagi & bangkit!
		var fade_a: float = 0.0
		if _story_cs_time < 1.65:
			fade_a = clampf(_story_cs_time / 1.50, 0.0, 1.0)
		elif _story_cs_time < 2.25:
			fade_a = 1.0
			if not _sleep_card_shown:
				_sleep_card_shown = true
				if _sleep_target_hour >= 0.0:
					GameManager.hour_of_day = _sleep_target_hour
					_sleep_target_hour = -1.0
					GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
				if mobile_hud.has_method("set_cutscene_fade"):
					mobile_hud.call("set_cutscene_fade", 1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "")
				if _title_card != null:
					var wmeta: Dictionary = TitleCardHelper.get_wakeup_meta(_story_cs_id)
					_sleep_waiting_title_card = true
					_title_card.play_location_card(
						String(wmeta.get("location", "Kamar Tidur — Pos Sektor IV")),
						String(wmeta.get("date", TitleCardHelper.get_date_for_day(maxi(1, GameManager.current_day)))),
						String(wmeta.get("time", "06:30 WIB")),
						String(wmeta.get("note", "")),
						func() -> void:
							_sleep_waiting_title_card = false
							_story_cs_time = 2.25
					)
					return
		elif _story_cs_time < 3.65:
			fade_a = clampf(1.0 - (_story_cs_time - 2.30) / 1.35, 0.0, 1.0)
			if not _story_cs_voice_played:
				_story_cs_voice_played = true
				var fy: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.18
				player.teleport_to(Vector3(2.30, fy + 0.08, -0.25), -PI * 0.5)
				_sync_ch1_day_props()
				AudioManager.play_music("res://assets/audio/music/music_ch1_day.ogg", -15.5)
				AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_day_alive.ogg", -13.5)
				match _story_cs_id:
					"sleep_to_day2":
						_set_main_door_ajar_day2()
						AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg", -8.0, 0.04)
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_sleep_day2.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 2 - 07:30 WIB. Bima: \"Kok pagi ini dingin banget ya? Anginnya masuk dari mana ya? Coba cek keluar kamar deh.\"")
					"sleep_to_day3":
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day3_looting_intro.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 3, 07:20 WIB. Bima: \"Aduh, stok makanan udah menipis, baterai senter juga hampir habis. Terpaksa keliling sekitar pos dulu deh, cari sesuatu di hutan yang sekiranya bisa dimanfaatin.\"")
					"sleep_to_day4":
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_morning_mist.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 4, 07:15 WIB. Bima: \"Wah, embun pagi ini tebel banget. Bikin kopi dulu deh di dapur biar badan agak hangat.\"")
					"sleep_to_day5":
						AudioManager.play_sfx("res://assets/audio/sfx/amb_bamboo_wind.ogg", -14.0, 0.0)
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_morning.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 5, 07:40 WIB. Bima: \"Hujannya udah reda, tapi semalam anginnya kenceng banget. Cek tiang antena di luar dulu deh, takutnya miring lagi.\"")
					"sleep_to_day6":
						AudioManager.play_sfx("res://assets/audio/sfx/amb_indoor_silence.ogg", -10.0, 0.0)
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_sleep_day3.ogg", -1.5)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 6, 08:15 WIB. Bima: \"Lho, kok mati lampu semua? Suara gensetnya nggak kedengaran sama sekali. Cek ke belakang sekarang.\"")
					"sleep_to_day7":
						var py7: float = TerrainBuilder.height_at(0.0, 6.4, false)
						_spawn_story_bima(Vector3(0.0, py7, 6.4), PI, "talking_2")
						_story_cs_cam_start = Vector3(-2.4, py7 + 1.62, 9.4)
						_story_cs_cam_end = Vector3(2.2, py7 + 1.56, 8.8)
						_story_cs_look_start = Vector3(0.0, py7 + 1.44, 6.4)
						_story_cs_look_end = Vector3(0.0, py7 + 1.44, 6.4)
						AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day7_morning_climax.ogg", -1.2)
						if mobile_hud.has_method("set_cutscene_subtitle"):
							mobile_hud.call("set_cutscene_subtitle", "HARI 7, 08:00 WIB. Bima: \"Udah tujuh hari di sini. Coba cek ke halte sekali lagi deh, siapa tahu kabutnya mulai tipis.\"")
		else:
			fade_a = 0.0
		if mobile_hud.has_method("set_cutscene_fade"):
			mobile_hud.call("set_cutscene_fade", fade_a)
		var wake_t: float = clampf((_story_cs_time - 2.30) / maxf(0.1, _story_cs_duration - 2.30), 0.0, 1.0)
		var wake_ease: float = wake_t * wake_t * (3.0 - 2.0 * wake_t)
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, wake_ease)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, wake_ease), Vector3.UP)
	elif _story_cs_id == "ch1_bus_to_desa" or _story_cs_id == "ch1_bus_to_office" or _story_cs_id == "ch1_bus_return_post":
		if is_instance_valid(_ch1_transit_bus):
			var bt: float = clampf(_story_cs_time / 4.2, 0.0, 1.0)
			var be: float = 1.0 - pow(1.0 - bt, 3.0)
			var target_z: float = 25.8 if _story_cs_id == "ch1_bus_return_post" else 54.6
			var bx: float = lerpf(-26.0, -1.8, be)
			_ch1_transit_bus.position = Vector3(bx, TerrainBuilder.height_at(bx, target_z, false) + 0.06, target_z)
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= (_story_cs_duration - 1.2) and mobile_hud.has_method("set_cutscene_fade"):
			mobile_hud.call("set_cutscene_fade", clampf((_story_cs_time - (_story_cs_duration - 1.2)) / 1.1, 0.0, 1.0))
	elif _story_cs_id == "ch1_day4_desa_meet":
		var wy4_u: float = TerrainBuilder.height_at(0.0, 40.5, false) + 0.24
		var j_nd_u: Node3D = _ch1_sub_npcs["jaka"].get("node", null) as Node3D if (_ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary) else null
		var s_nd_u: Node3D = _ch1_sub_npcs["sari"].get("node", null) as Node3D if (_ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary) else null
		var j_an_u: AnimationPlayer = _ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer if (_ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary) else null
		var s_an_u: AnimationPlayer = _ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer if (_ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary) else null
		var sl_an_u: AnimationPlayer = _ch1_sub_npcs["slamet"].get("anim", null) as AnimationPlayer if (_ch1_sub_npcs.has("slamet") and _ch1_sub_npcs["slamet"] is Dictionary) else null
		# Fase 0 (0.0 - 3.4s): Bima berjalan dari tepi jalan menuju depan Warung Pak Slamet
		if _story_cs_time < 3.4:
			var wt_d4: float = clampf(_story_cs_time / 3.4, 0.0, 1.0)
			var we_d4: float = wt_d4 * wt_d4 * (3.0 - 2.0 * wt_d4)
			var bx_d4: float = lerpf(-0.6, -1.55, we_d4)
			var bz_d4: float = lerpf(30.8, 36.6, we_d4)
			if is_instance_valid(_story_bima):
				_story_bima.position = Vector3(bx_d4, _kalirejo_surface_y(bx_d4, bz_d4), bz_d4)
				_story_bima.rotation.y = atan2(-0.95, 5.8)
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, we_d4)
			menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, we_d4), Vector3.UP)
		else:
			# Kamera dinamis: menyorot obrolan Bima & Pak Slamet, lalu bergeser ke trio bersama Jaka & Sari
			var cam_t_d4: float = clampf((_story_cs_time - 3.4) / 67.0, 0.0, 1.0)
			var cam_pos_d4: Vector3 = Vector3(2.5, wy4_u + 1.72, 33.0).lerp(Vector3(-2.6, wy4_u + 1.66, 33.4), cam_t_d4)
			var look_pos_d4: Vector3 = Vector3(-1.3, wy4_u + 1.38, 38.2).lerp(Vector3(0.35, wy4_u + 1.38, 36.7), clampf((_story_cs_time - 28.0) / 8.0, 0.0, 1.0))
			menu_camera.global_position = cam_pos_d4
			menu_camera.look_at(look_pos_d4, Vector3.UP)
		# Beat 1 (3.4s): Bima tiba di depan warung & bertanya ke Pak Slamet
		if _story_cs_time >= 3.4 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if is_instance_valid(_story_bima):
				_story_bima.position = Vector3(-1.55, _kalirejo_surface_y(-1.55, 36.6), 36.6)
				_story_bima.rotation.y = atan2(-1.9 - (-1.55), 39.2 - 36.6)
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_bima_warung.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Permisi, Pak Slamet. Saya Bima, polhut baru yang gantiin Pak Darma di Pos Sektor Empat. Mau cari busi cadangan buat genset dua tak di pos, punya stok nggak ya Pak? Malam ini takutnya hujan badai.\"")
		# Beat 2 (14.6s): Pak Slamet menjawab stok kosong & mengarahkan ke petani pompa air di gang warga
		if _story_cs_time >= 14.6 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "idle")
			if sl_an_u != null:
				WorldBuilder.play_npc_animation(sl_an_u, "Idle_Talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_slamet_warung.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Pak Slamet: \"Waduh, kebetulan busi genset di warung lagi kosong, Mas Bima. Kalau butuh hari ini, coba masuk aja ke gang warga di belakang warung. Ada petani pompa air di pematang sawah selatan yang biasanya nyimpen busi cadangan.\"")
		# Jaka & Sari menoleh ke arah Bima saat mendengar nama Pak Darma
		if _story_cs_time >= 16.5 and _story_cs_time < 30.7:
			if is_instance_valid(j_nd_u):
				j_nd_u.rotation.y = lerp_angle(j_nd_u.rotation.y, atan2(-1.55 - j_nd_u.position.x, 36.6 - j_nd_u.position.z), minf(1.0, delta * 3.5))
			if is_instance_valid(s_nd_u):
				s_nd_u.rotation.y = lerp_angle(s_nd_u.rotation.y, atan2(-1.55 - s_nd_u.position.x, 36.6 - s_nd_u.position.z), minf(1.0, delta * 3.0))
		# Beat 3 (30.7s): Jaka menyaut dari pinggir warung lalu berjalan mendekat bersama Sari
		if _story_cs_time >= 30.7 and _story_cs_beat < 3:
			_story_cs_beat = 3
			if sl_an_u != null:
				WorldBuilder.play_npc_animation(sl_an_u, "Idle_FoldArms")
			if j_an_u != null:
				WorldBuilder.play_npc_animation(j_an_u, "walk")
			if s_an_u != null:
				WorldBuilder.play_npc_animation(s_an_u, "walk")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_jaka_saut.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Jaka: \"Eh, sebentar Mas! Maaf nimbrung ya, tadi nggak sengaja denger. Mas polhut baru yang gantiin Pak Darma di Pos Sektor Empat? Kebetulan banget! Aku Jaka, ini temanku Sari.\"")
		# Animasi jalan Jaka & Sari mendekat dari pinggir timur warung (30.7s - 33.9s)
		if _story_cs_time >= 30.7 and _story_cs_time < 33.9:
			var mt_d4: float = clampf((_story_cs_time - 30.7) / 3.2, 0.0, 1.0)
			var me_d4: float = mt_d4 * mt_d4 * (3.0 - 2.0 * mt_d4)
			if is_instance_valid(j_nd_u):
				var jx_d4: float = lerpf(3.45, 0.35, me_d4)
				var jz_d4: float = lerpf(37.6, 36.55, me_d4)
				j_nd_u.position = Vector3(jx_d4, _kalirejo_surface_y(jx_d4, jz_d4), jz_d4)
				j_nd_u.rotation.y = atan2(0.35 - 3.45, 36.55 - 37.6)
			if is_instance_valid(s_nd_u):
				var sx_d4: float = lerpf(4.55, 1.35, me_d4)
				var sz_d4: float = lerpf(37.95, 36.85, me_d4)
				s_nd_u.position = Vector3(sx_d4, _kalirejo_surface_y(sx_d4, sz_d4), sz_d4)
				s_nd_u.rotation.y = atan2(1.35 - 4.55, 36.85 - 37.95)
			if is_instance_valid(_story_bima):
				_story_bima.rotation.y = lerp_angle(_story_bima.rotation.y, atan2(0.8 - (-1.55), 36.7 - 36.6), minf(1.0, delta * 4.5))
		elif _story_cs_time >= 33.9 and _story_cs_beat == 3:
			_story_cs_beat = 31
			if is_instance_valid(j_nd_u):
				j_nd_u.position = Vector3(0.35, _kalirejo_surface_y(0.35, 36.55), 36.55)
				j_nd_u.rotation.y = atan2(-1.55 - 0.35, 36.6 - 36.55)
			if is_instance_valid(s_nd_u):
				s_nd_u.position = Vector3(1.35, _kalirejo_surface_y(1.35, 36.85), 36.85)
				s_nd_u.rotation.y = atan2(-1.55 - 1.35, 36.6 - 36.85)
			if j_an_u != null:
				WorldBuilder.play_npc_animation(j_an_u, "talking")
			if s_an_u != null:
				WorldBuilder.play_npc_animation(s_an_u, "idle")
		# Beat 4 (42.0s): Sari memperkenalkan diri & minta ikut menemani keliling kampung mencari Pak Darma
		if _story_cs_time >= 42.0 and _story_cs_beat < 40:
			_story_cs_beat = 40
			if j_an_u != null:
				WorldBuilder.play_npc_animation(j_an_u, "idle")
			if s_an_u != null:
				WorldBuilder.play_npc_animation(s_an_u, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_sari_ikut.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Sari: \"Halo Mas Bima. Maaf langsung nanya, aku ada janji wawancara riset Dukuh Sela sama Pak Darma, tapi beliau mendadak hilang tanpa kabar. Sekalian Mas cari busi ke gang warga, boleh kami ikut nemenin keliling kampung? Siapa tahu warga ada yang lihat beliau.\"")
		# Beat 5 (59.5s): Bima menyetujui & mengajak mereka bertiga masuk gang warga
		if _story_cs_time >= 59.5 and _story_cs_beat < 50:
			_story_cs_beat = 50
			if s_an_u != null:
				WorldBuilder.play_npc_animation(s_an_u, "idle")
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_bima_ajak.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Wah, aku sendiri juga belum pernah ketemu Pak Darma sejak masuk dinas. Boleh banget, Mbak Sari, Mas Jaka. Ayo kita jalan bareng masuk gang warga, sekalian tanya di mana petani pompa airnya.\"")
	elif _story_cs_id == "ch1_day4_sawah_meet":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 13.8 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "idle")
			if _ch1_sub_npcs.has("pardi") and _ch1_sub_npcs["pardi"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["pardi"].get("anim", null) as AnimationPlayer, "Idle_Talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_kalirejo_q_sawah.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Mas Pardi: \"Wah, butuh busi genset buat Pos Sektor Empat ya, Mas? Untung di tas perkakas pompa airku masih ada satu busi dua tak baru, ambil saja buat jaga-jaga badai malam ini. Hati-hati ya Mas, Mbak, kemarin magrib kabut turun cepat banget dari kaki Gunung Sela.\"")
		if _story_cs_time >= 30.0 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if _ch1_sub_npcs.has("pardi") and _ch1_sub_npcs["pardi"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["pardi"].get("anim", null) as AnimationPlayer, "Idle")
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_sawah_sari_jaka.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Sari: \"Makasih banyak ya, Mas Pardi. Tuh kan, Mas Bima, kabut di kaki Gunung Sela itu jelas nggak wajar. Besok kita wajib cari tahu soal Pak Darma.\"")
		if _story_cs_time >= 38.2 and _story_cs_beat < 3:
			_story_cs_beat = 3
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
			if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "talking")
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Jaka: \"Setuju! Busi udah di tangan nih. Yuk balik ke halte sebelum mendung makin gelap, nanti keburu ketinggalan bus sore!\"")
	elif _story_cs_id == "ch1_day4_halte_farewell":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 16.8 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "idle")
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_farewell_sari.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Sari: \"Iya Bim, makasih ya. Langitnya sudah mulai gelap, kelihatannya mau turun hujan deras. Besok kalau kamu jadi ke Kantor Dinas, tolong tanyakan ke Pak Hendra soal Pak Darma ya. Nanti kalau ada kabar apa-apa, kita langsung kabari kamu.\"")
		if _story_cs_time >= 31.7 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_farewell_bima.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Siap Jak, Sar. Kalian juga hati-hati ya di sini. Jangan nekat jalan ke arah perbatasan Gunung Sela kalau sudah sore, kabutnya cepat sekali turun. Besok pagi aku langsung ke Kantor Dinas buat temui Pak Hendra. Aku naik bus dulu ya, sampai ketemu lagi!\"")
	elif _story_cs_id == "ch1_day5_hendra_office":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 14.0 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["hendra"].get("anim", null) as AnimationPlayer, "idle")
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_hendra_b1.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Maaf Pak, kemarin di Desa Kalirejo warga dan peneliti bernama Sari bilang Pak Darma menghilang tanpa kabar, dan saya seperti dengar suara beliau di HT.\"")
		if _story_cs_time >= 26.0 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if is_instance_valid(_story_bima_anim):
				WorldBuilder.play_npc_animation(_story_bima_anim, "idle")
			if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
				WorldBuilder.play_npc_animation(_ch1_sub_npcs["hendra"].get("anim", null) as AnimationPlayer, "talking")
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_hendra_b2.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Kamu terlalu banyak mendengar cerita mistis warga. Pak Darma sedang cuti berobat, berkas cutinya saya sendiri yang tanda tangani.\"")
		if _story_cs_time >= 36.5 and _story_cs_beat < 3:
			_story_cs_beat = 3
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_hendra_b3.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Pak Hendra: \"Cukup, Bima! Fokus saja jaga pos. Jangan ikut campur urusan Sari atau jalur utara. Tunggu sebentar, saya ambil surat tugas di ruang arsip belakang.\"")
	elif _story_cs_id == "ch1_day5_darma_desk":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 14.2 and _story_cs_beat < 1:
			_story_cs_beat = 1
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day5_darma_memo.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Memo Pak Darma: \"Hendra berbohong, aku tidak cuti. Kalau terjadi apa-apa, periksa sobekan catatanku di atas nakas kamar tidur Pos Sektor IV!\"")
	elif _story_cs_id == "ch1_day6_halte_note":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		if _story_cs_time >= 16.3 and _story_cs_beat < 1:
			_story_cs_beat = 1
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day6_jaka_note.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Catatan Jaka: \"Mas Bima, aku dan Mbak Sari nekat masuk lewat jalan setapak utara mencari jejak Pak Darma sebelum jalan tertutup total...\"")
	elif _story_cs_id == "day2_antenna":
		var cam_t_a: float = clampf(_story_cs_time / 5.2, 0.0, 1.0)
		var cam_e_a: float = cam_t_a * cam_t_a * (3.0 - 2.0 * cam_t_a)
		var arc_y: float = sin(cam_t_a * PI) * 1.4
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, cam_e_a) + Vector3(0.0, arc_y, 0.0)
		var look_t_a: float = clampf((_story_cs_time - 0.8) / 3.0, 0.0, 1.0)
		var look_e_a: float = look_t_a * look_t_a * (3.0 - 2.0 * look_t_a)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, look_e_a), Vector3.UP)
		menu_camera.fov = lerpf(64.0, 48.0, cam_e_a)
		if _story_cs_time < 1.8:
			_set_day2_darma_alpha(0.0)
		elif _story_cs_time < 3.4:
			var fi: float = clampf((_story_cs_time - 1.8) / 1.6, 0.0, 1.0)
			_set_day2_darma_alpha(lerpf(0.0, 0.40, fi * fi * (3.0 - 2.0 * fi)))
		elif _story_cs_time < 6.2:
			_set_day2_darma_alpha(clampf(0.39 + sin(_story_cs_time * 4.5) * 0.03, 0.32, 0.45))
		elif _story_cs_time < 8.0:
			var fo: float = clampf((_story_cs_time - 6.2) / 1.8, 0.0, 1.0)
			_set_day2_darma_alpha(lerpf(0.40, 0.0, fo * fo * (3.0 - 2.0 * fo)))
		else:
			_clear_day2_darma_apparition()
		if _story_cs_time >= 5.6 and _story_cs_beat < 1:
			_story_cs_beat = 1
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -8.0, 0.02)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Sosok itu perlahan lenyap ditelan kabut... Tiba-tiba ponsel bergetar — pesan kurir logistik masuk: Kardus Paket Suplai ditinggal di pinggir jalan aspal selatan!")
	elif _story_cs_id == "ch4_tunnel_breach":
		var ty_u: float = TerrainBuilder.height_at(0.0, -67.0, false)
		if _story_cs_time < 5.5:
			var bt_tb0: float = clampf(_story_cs_time / 5.5, 0.0, 1.0)
			var be_tb0: float = bt_tb0 * bt_tb0 * (3.0 - 2.0 * bt_tb0)
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, be_tb0)
			menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, be_tb0), Vector3.UP)
			menu_camera.fov = lerpf(64.0, 56.0, be_tb0)
		else:
			if _story_cs_beat < 1:
				_story_cs_beat = 1
				_sync_ch4_props(true)
				AudioManager.play_voice("res://assets/audio/voices/voice_ch4_tunnel_breach.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Gerbangnya akhirnya jebol!\"  Pak Darma: \"Cepat terobos terowongan utara ke Pos Induk, Bima — aku tahan kabut dari belakang!\"")
			var bt_tb1: float = clampf((_story_cs_time - 5.5) / 6.3, 0.0, 1.0)
			var be_tb1: float = bt_tb1 * bt_tb1 * (3.0 - 2.0 * bt_tb1)
			menu_camera.global_position = Vector3(lerpf(1.4, 0.4, be_tb1), ty_u + 1.82, lerpf(-54.0, -53.2, be_tb1))
			menu_camera.look_at(Vector3(-3.5, ty_u + 1.32, -57.9), Vector3.UP)
			menu_camera.fov = lerpf(58.0, 52.0, be_tb1)
	elif _story_cs_id == "ch2_miniboss_jurang_akar":
		var sh_j: float = sin(_story_cs_time * 28.0) * (0.045 if (_story_cs_time >= 1.2 and _story_cs_time <= 3.6) else 0.015)
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t) + Vector3(sh_j, sh_j * 0.6, 0.0)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		menu_camera.fov = lerpf(64.0, 46.0, ease_t)
		if _story_cs_time >= 1.2 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "scream")
			GameManager.trigger_haptic(85, 0.9)
		if _story_cs_time >= 5.2 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "attack")
	elif _story_cs_id == "ch2_miniboss_rawa_kabut":
		var sway_r: float = sin(_story_cs_time * 1.9) * 0.14
		var sh_r: float = sin(_story_cs_time * 22.0) * (0.04 if (_story_cs_time >= 5.6 and _story_cs_time <= 7.8) else 0.012)
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t) + Vector3(sh_r, sway_r, 0.0)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		menu_camera.fov = lerpf(66.0, 48.0, ease_t)
		if _story_cs_time >= 2.0 and _story_cs_beat < 1:
			_story_cs_beat = 1
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "attack_2")
		if _story_cs_time >= 5.6 and _story_cs_beat < 2:
			_story_cs_beat = 2
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.2, 0.08)
			GameManager.horror_pulse.emit(0.88)
			GameManager.trigger_haptic(80, 0.88)
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "scream")
	elif _story_cs_id == "ch2_miniboss_rimba_pembalak":
		var snap_t: float = clampf(_story_cs_time / 2.2, 0.0, 1.0)
		var snap_e: float = 1.0 - pow(1.0 - snap_t, 3.0)
		var sh_p: float = sin(_story_cs_time * 34.0) * (0.06 if (_story_cs_time >= 1.0 and _story_cs_time <= 3.2) else 0.018)
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, snap_e) + Vector3(sh_p, -sh_p * 0.5, 0.0)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, snap_e), Vector3.UP)
		menu_camera.fov = lerpf(58.0, 42.0, snap_e)
		if _story_cs_time >= 1.0 and _story_cs_beat < 1:
			_story_cs_beat = 1
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.8, 0.02)
			GameManager.trigger_haptic(95, 0.95)
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "scream")
		if _story_cs_time >= 4.6 and _story_cs_beat < 2:
			_story_cs_beat = 2
			if is_instance_valid(_ch2_cs_target_anim):
				WorldBuilder.play_npc_animation(_ch2_cs_target_anim, "attack_2")
	elif _story_cs_id == "ch2_dark_fog_eyes":
		_blackout_factor = 1.0
		var sweep: float = sin(_story_cs_time * 0.45) * 0.5 + 0.5
		var shake_f: float = sin(_story_cs_time * 24.0) * 0.035
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t) + Vector3(shake_f, 0.0, 0.0)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, sweep), Vector3.UP)
		menu_camera.fov = lerpf(64.0, 50.0, clampf(_story_cs_time / 14.0, 0.0, 1.0))
		if _ch2_red_eyes_root != null and is_instance_valid(_ch2_red_eyes_root):
			var fade_out_eyes: float = 1.0
			if _story_cs_time >= 22.0:
				fade_out_eyes = clampf(1.0 - (_story_cs_time - 22.0) / 7.5, 0.0, 1.0)
			for eye_pair: Node in _ch2_red_eyes_root.get_children():
				if eye_pair is Node3D:
					var ep: Node3D = eye_pair as Node3D
					var peek_delay: float = float(ep.get_meta("peek_delay", 0.0))
					var open_k: float = clampf((_story_cs_time - peek_delay) / 0.75, 0.0, 1.0)
					var open_e: float = open_k * open_k * (3.0 - 2.0 * open_k)
					var b_phase: float = float(ep.get_meta("blink_phase", 0.0))
					var b_period: float = maxf(2.2, float(ep.get_meta("blink_period", 4.2)))
					var blink_s: float = 0.08 if (fmod(_story_cs_time + b_phase, b_period) > b_period - 0.22) else 1.0
					ep.scale.y = maxf(0.01, open_e * blink_s * fade_out_eyes)
					ep.visible = (fade_out_eyes > 0.02 and open_e > 0.01)
					var base_ep: Vector3 = ep.get_meta("base_pos", ep.position) as Vector3
					var drift_amp: float = float(ep.get_meta("drift_amp", 0.14))
					var ep_right: Vector3 = ep.basis.x
					ep.position = base_ep + ep_right * sin(_story_cs_time * 0.65 + b_phase) * drift_amp
		if _story_cs_time >= 12.2 and _story_cs_beat < 1:
			_story_cs_beat = 1
			GameManager.set_flashlight(false)
			if player != null and player.flashlight != null:
				player.flashlight.visible = false
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -5.0, 0.04)
			AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -3.0, 0.02)
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -6.0, 0.03)
			GameManager.horror_pulse.emit(0.95)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_dark_fog_b1.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "KLIK! Bima reflek mematikan senternya di tengah kegelapan!\nBima (berbisik panik): \"Senterku... harus kumatikan sekarang! Jangan bergerak, tahan napas...\"")
		if _story_cs_time >= 19.5 and _story_cs_beat < 2:
			_story_cs_beat = 2
			AudioManager.play_voice("res://assets/audio/voices/voice_ch2_dark_fog_b2.ogg", -1.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bima: \"Sepasang demi sepasang mata itu perlahan menghilang selama senter mati dan aku membeku... Kalau kabut hitam turun lagi, langsung matikan senter dan diam!\"")
	elif _story_cs_id == "ch3_sari_found":
		var walk_dur: float = 6.5
		if _story_cs_time < walk_dur:
			var wt3: float = clampf(_story_cs_time / maxf(1.0, walk_dur), 0.0, 1.0)
			var w_ease: float = wt3 * wt3 * (3.0 - 2.0 * wt3)
			var sp_cur: Vector3 = Vector3(-54.8, TerrainBuilder.height_at(-54.8, -16.8, false), -16.8).lerp(_ch3_sari_orig_pos, w_ease)
			sp_cur.y = TerrainBuilder.height_at(sp_cur.x, sp_cur.z, false)
			if _ch3_npcs.has("sari") and _ch3_npcs["sari"] is Dictionary:
				var s_nd_w: Node3D = _ch3_npcs["sari"].get("node", null) as Node3D
				if is_instance_valid(s_nd_w):
					s_nd_w.global_position = sp_cur
			menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, w_ease)
			menu_camera.look_at(sp_cur + Vector3(0.0, 1.42, 0.0), Vector3.UP)
			menu_camera.fov = lerpf(62.0, 52.0, w_ease)
		else:
			if _story_cs_beat < 1:
				_story_cs_beat = 1
				if _ch3_npcs.has("sari") and _ch3_npcs["sari"] is Dictionary:
					var s_nd_t: Node3D = _ch3_npcs["sari"].get("node", null) as Node3D
					var s_an_t: AnimationPlayer = _ch3_npcs["sari"].get("anim", null) as AnimationPlayer
					if is_instance_valid(s_nd_t):
						s_nd_t.global_position = _ch3_sari_orig_pos
						s_nd_t.rotation.y = _ch3_sari_orig_rot_y
					WorldBuilder.play_npc_animation(s_an_t, "talking")
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Sst, pelan-pelan. Syukurlah kamu selamat, Bim. Tadi aku sama Jaka kepisah waktu kabut turun. Tolong bantu cari dia di dekat gudang kayu sebelah timur.\"")
			if _story_cs_time >= walk_dur + 11.4 and _story_cs_beat < 2:
				_story_cs_beat = 2
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_sari_found_b2.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Hutan Wono Peteng menuntut penjaga pengganti tiap 15 tahun, dan waktu Pak Darma hampir habis. Segel utaranya mulai retak!\"")
			if _story_cs_time >= walk_dur + 19.8 and _story_cs_beat < 3:
				_story_cs_beat = 3
				AudioManager.play_voice("res://assets/audio/voices/voice_ch3_sari_found_b3.ogg", -1.0)
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Sari: \"Cepat temui Jaka di sisi timur desa — dia tahu siapa saja yang datang dari kantor kehutanan malam ini!\"")
			var dt3: float = clampf((_story_cs_time - walk_dur) / maxf(1.0, _story_cs_duration - walk_dur), 0.0, 1.0)
			var orbit_ang: float = lerpf(-0.35, 0.45, dt3)
			var cam_r: float = 3.1
			var orb_pos: Vector3 = _ch3_sari_orig_pos + Vector3(cos(orbit_ang) * cam_r, 1.56, sin(orbit_ang) * cam_r + 0.8)
			menu_camera.global_position = orb_pos
			menu_camera.look_at(_ch3_sari_orig_pos + Vector3(0.0, 1.44, 0.0), Vector3.UP)
			menu_camera.fov = lerpf(52.0, 56.0, dt3)
	elif _story_cs_id == "day1_radio" or _story_cs_id == "day2_radio_night" or _story_cs_id == "day3_radio_last":
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		menu_camera.fov = lerpf(64.0, 56.0, ease_t)
		if _story_cs_beat < 1:
			if _story_cs_id == "day1_radio" and _story_cs_time >= 6.0:
				_story_cs_beat = 1
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Halo, Pak Hendra? Ini Bima, Sektor Empat... Sinyalnya putus-putus. Eh, suara siapa barusan? Ah, paling gangguan frekuensi. Istirahat dulu deh.\"")
			elif _story_cs_id == "day2_radio_night" and _story_cs_time >= 6.7:
				_story_cs_beat = 1
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Pak Darma?! Pak, ini Bima! Bapak di mana sekarang? Halo? Sial, mati lagi... Kepalaku pusing banget. Lebih baik aku rebahan sebentar deh buat nenangin diri.\"")
			elif _story_cs_id == "day3_radio_last" and _story_cs_time >= 9.5:
				_story_cs_beat = 1
				if mobile_hud.has_method("set_cutscene_subtitle"):
					mobile_hud.call("set_cutscene_subtitle", "Bima: \"Pak Hendra! Genset rusak, jalan keluar ketutup total! Halo?! Eh... bunyi kentongan dari utara... gerbangnya kebuka sendiri?!\"")
	else:
		menu_camera.global_position = _story_cs_cam_start.lerp(_story_cs_cam_end, ease_t)
		menu_camera.look_at(_story_cs_look_start.lerp(_story_cs_look_end, ease_t), Vector3.UP)
		menu_camera.fov = lerpf(64.0, 56.0, ease_t)

	var wait_for_voice: bool = (_story_cs_id != "wait_time_transition") and AudioManager.is_voice_playing()
	if _story_cs_time >= _story_cs_duration and (not wait_for_voice or _story_cs_time >= _story_cs_duration + 16.0):
		_finish_story_cutscene()


func _on_cutscene_choice_selected(choice_id: String) -> void:
	if not _story_cs_active or _story_cs_id != "ch1_hendra_welcome":
		return
	_hendra_choice_branch = choice_id
	_story_cs_beat = 2
	_hendra_phase_time = 0.0
	_hendra_sub_stage = 0
	var h_anim_c: AnimationPlayer = _ch1_hendra.get("anim", null) as AnimationPlayer
	WorldBuilder.play_npc_animation(h_anim_c, "idle")
	if choice_id == "not_understood":
		AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch1_hendra_repeat.ogg", 1.0)
		if mobile_hud.has_method("set_cutscene_subtitle"):
			mobile_hud.call("set_cutscene_subtitle", "Bima: \"Maaf, Pak, boleh diulang sekali lagi urutannya? Takut ada yang terlewat di hari pertama ini.\"")
	else:
		AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch1_hendra_understood.ogg", 1.0)
		if mobile_hud.has_method("set_cutscene_subtitle"):
			mobile_hud.call("set_cutscene_subtitle", "Bima: \"Siap, Pak Hendra. Semua sudah jelas. Saya langsung bereskan barang dan cek buku log dulu.\"")


func _finish_story_cutscene() -> void:
	if not _story_cs_active:
		return
	if mobile_hud != null and mobile_hud.has_method("hide_photo_evidence"):
		mobile_hud.call("hide_photo_evidence")
	var finished_id: String = _story_cs_id
	_story_cs_active = false
	_story_cs_id = ""
	_story_cs_time = 0.0
	_story_cs_beat = 0
	_hendra_choice_branch = ""
	_hendra_phase_time = 0.0
	_hendra_sub_stage = 0
	_clear_story_bima()
	_clear_day2_darma_apparition()
	_cs_ch4_bima_anim = null
	if is_instance_valid(_cs_deferred_hide_item):
		var deferred_it: Interactable = _cs_deferred_hide_item
		_cs_deferred_hide_item = null
		if deferred_it.has_meta("defer_hide_after_cutscene"):
			deferred_it.remove_meta("defer_hide_after_cutscene")
		deferred_it.visible = false
		deferred_it.collision_layer = 0
		if deferred_it.disappear_on_use:
			deferred_it.queue_free()
	else:
		_cs_deferred_hide_item = null
	if mobile_hud.has_method("hide_cutscene_choices"):
		mobile_hud.call("hide_cutscene_choices")
	if mobile_hud.has_method("set_cutscene_fade"):
		mobile_hud.call("set_cutscene_fade", 0.0)
	if mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", false)
	if player != null:
		player.input_locked = false
		player.reset_after_cutscene()
		if GameManager.state == GameManager.GameState.PLAYING:
			player.visible = true
	if GameManager.state == GameManager.GameState.PLAYING:
		menu_camera.current = false
		player.camera.current = true
		if not GameManager.is_touch_mode():
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if finished_id == "ch1_hendra_welcome":
		_sync_ch1_day_props()
	elif finished_id == "ch1_day7_gate_check":
		AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day7_shoulder_light.ogg", -1.0)
		GameManager.push_notification("Persiapan Hutan Larangan", "Bima: \"Mending senternya aku jepit sekalian di tali bahu tas aja, biar dua tangan bebas pegang kapak atau senjata.\"", 7.5)
	elif finished_id == "day2_antenna" and not QuestManager.ch1_day2_supply_notified:
		_day2_supply_delay_timer = 5.2
	elif finished_id == "ch3_darma_confront":
		AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -4.0, 0.02)
		_sync_ch3_npcs()
	elif finished_id == "ch2_miniboss_jurang_akar" or finished_id == "ch2_miniboss_rawa_kabut" or finished_id == "ch2_miniboss_rimba_pembalak":
		if is_instance_valid(_ch2_cs_target_light):
			_ch2_cs_target_light.queue_free()
		_ch2_cs_target_light = null
		_ch2_cs_target_monster = null
		_ch2_cs_target_anim = null
	elif finished_id == "ch2_dark_fog_eyes":
		GameManager.set_flashlight(false)
		if player != null and player.flashlight != null:
			player.flashlight.visible = false
		_clear_ch2_red_eyes()
		_cleanup_story_cs_extras()
		_blackout_state = 3
		_blackout_timer = 3.0
		GameManager.push_notification(
			"Kabut Gelap Mereda",
			"Ingat: tiap kali kabut hitam turun & langit gelap, MATIKAN SENTER dan DIAM di tempat!",
			5.5
		)
	elif finished_id == "ch3_sari_found" or finished_id == "ch3_jaka_found":
		if finished_id == "ch3_sari_found" and _ch3_npcs.has("sari") and _ch3_npcs["sari"] is Dictionary:
			var s_nd_f: Node3D = _ch3_npcs["sari"].get("node", null) as Node3D
			if is_instance_valid(s_nd_f) and _ch3_sari_orig_pos != Vector3.ZERO:
				s_nd_f.global_position = _ch3_sari_orig_pos
				s_nd_f.rotation.y = _ch3_sari_orig_rot_y
		_sync_ch3_npcs()
	elif finished_id == "ch2_post_radio_report":
		GameManager.call_deferred("transition_to_chapter", GameManager.ChapterId.CHAPTER_3)
	elif finished_id == "ch3_cliffhanger":
		_cleanup_story_cs_extras()
		if _ch3_npcs.has("darma") and _ch3_npcs["darma"] is Dictionary:
			var d_hide: Node3D = _ch3_npcs["darma"].get("node", null) as Node3D
			if is_instance_valid(d_hide):
				d_hide.visible = false
		_collapse_ch3_south_gate()
		GameManager.final_decision_requested.emit()
	elif finished_id == "ch3_cliffhanger_outro":
		_cleanup_story_cs_extras()
		GameManager.call_deferred("transition_to_chapter", GameManager.ChapterId.CHAPTER_4)
	elif finished_id == "ch4_chase_victory":
		_cleanup_story_cs_extras()
		_finalize_ch4_post_chase_gameplay()
	elif finished_id == "ch4_chase_fail_sari":
		_cleanup_story_cs_extras()
		if mobile_hud != null and mobile_hud.has_method("show_game_over"):
			mobile_hud.call(
				"show_game_over",
				"GAME OVER — SARI TERTANGKAP",
				"Sari terjatuh dan diserang oleh Sosok Penunggu Hutan saat pelarian dari Dukuh Sela.\nUlangi pelarian Chapter 4 dan lindungi seluruh penyintas."
			)
	elif finished_id.begins_with("ch4_"):
		_sync_ch4_props(false)
	elif finished_id == "ch5_hendra_confess":
		_sync_ch5_props()
	elif finished_id == "ch5_blackout_event":
		_sync_ch5_props()
		if not _ch5_rampage_played:
			_ch5_rampage_played = true
			_start_story_cutscene("ch5_monster_rampage")
	elif finished_id == "ch5_monster_rampage":
		_sync_ch5_props()
	elif finished_id == "ch5_hendra_key_handoff":
		_sync_ch5_props()
		GameManager.final_decision_requested.emit()
	elif finished_id == "wait_time_transition":
		GameManager.hour_of_day = maxf(GameManager.hour_of_day, _wait_target_hour)
		GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
		var is_night_end: bool = _wait_target_hour >= 19.0
		AudioManager.play_music("res://assets/audio/music/music_ch1_night.ogg" if is_night_end else "res://assets/audio/music/music_ch1_day.ogg", -15.5)
		AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_crickets.ogg" if is_night_end else "res://assets/audio/sfx/amb_forest_day_alive.ogg", -13.5)
	elif finished_id == "ch1_bus_to_desa":
		if is_instance_valid(_ch1_transit_bus):
			_ch1_transit_bus.queue_free()
		_ch1_transit_bus = null
		GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.50, 10.0, 16.0)
		GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
		GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.DESA_PENYANGGA)
		if _title_card != null:
			_title_card.play_location_card(
				"Warung & Halte Desa Kalirejo",
				TitleCardHelper.get_date_for_day(GameManager.current_day),
				"13:15 WIB",
				"Perbatasan Selatan Sektor IV",
				Callable(self, "_start_day4_desa_arrival_cutscene")
			)
		else:
			_start_day4_desa_arrival_cutscene()
	elif finished_id == "ch1_day4_desa_meet":
		if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
			var j_nd_f: Node3D = _ch1_sub_npcs["jaka"].get("node", null) as Node3D
			if is_instance_valid(j_nd_f):
				j_nd_f.position = Vector3(0.35, _kalirejo_surface_y(0.35, 36.55), 36.55)
				j_nd_f.rotation.y = atan2(-1.55 - 0.35, 36.6 - 36.55)
			var j_in_f: Interactable = _ch1_sub_npcs["jaka"].get("interact", null) as Interactable
			if j_in_f != null:
				j_in_f.visible = false
				j_in_f.collision_layer = 0
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "idle")
		if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
			var s_nd_f: Node3D = _ch1_sub_npcs["sari"].get("node", null) as Node3D
			if is_instance_valid(s_nd_f):
				s_nd_f.position = Vector3(1.35, _kalirejo_surface_y(1.35, 36.85), 36.85)
				s_nd_f.rotation.y = atan2(-1.55 - 1.35, 36.6 - 36.85)
			var s_in_f: Interactable = _ch1_sub_npcs["sari"].get("interact", null) as Interactable
			if s_in_f != null:
				s_in_f.visible = false
				s_in_f.collision_layer = 0
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
		if _ch1_sub_npcs.has("slamet") and _ch1_sub_npcs["slamet"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["slamet"].get("anim", null) as AnimationPlayer, "Idle_FoldArms")
		if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["hendra"].get("anim", null) as AnimationPlayer, "idle")
		if player != null:
			var py_d4: float = _kalirejo_surface_y(-1.1, 36.2)
			player.teleport_to(Vector3(-1.1, py_d4 + 0.10, 36.2), PI)
			_day4_last_player_pos = Vector3(-1.1, py_d4 + 0.10, 36.2)
			_day4_walk_dir = Vector3(0.0, 0.0, 1.0)
		_day4_companion_anim_state.clear()
		QuestManager.mark_day4_desa_meet_done()
		GameManager.push_notification("Keliling Kampung Bersama Jaka & Sari", "Jaka & Sari ikut menemanimu masuk gang warga! Ikuti petunjuk Pak Slamet mencari petani pompa air di pematang sawah.", 6.5)
	elif finished_id == "ch1_day4_sawah_meet":
		if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "idle")
		if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
		if _ch1_sub_npcs.has("pardi") and _ch1_sub_npcs["pardi"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["pardi"].get("anim", null) as AnimationPlayer, "Idle")
		_day4_companion_anim_state.clear()
		QuestManager.complete_day4_sawah_busi()
	elif finished_id == "ch1_bus_to_office":
		if is_instance_valid(_ch1_transit_bus):
			_ch1_transit_bus.queue_free()
		_ch1_transit_bus = null
		GameManager.hour_of_day = clampf(GameManager.hour_of_day + 0.55, 10.0, 15.5)
		GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
		GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.KANTOR_DINAS)
		if _title_card != null:
			_title_card.play_location_card(
				"Kantor Dinas Kehutanan — Sektor IV",
				TitleCardHelper.get_date_for_day(GameManager.current_day),
				"11:30 WIB",
				"Gedung Administrasi Kehutanan",
				Callable(self, "_start_day5_office_arrival_cutscene")
			)
		else:
			call_deferred("_start_day5_office_arrival_cutscene")
	elif finished_id == "ch1_day5_office_arrival":
		QuestManager.ch1_day5_nita_greeted = true
		if _ch1_sub_npcs.has("nita") and _ch1_sub_npcs["nita"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["nita"].get("anim", null) as AnimationPlayer, "Idle")
		if player != null:
			var arr_y: float = TerrainBuilder.height_at(-0.2, 10.4, false) + 0.32
			player.teleport_to(Vector3(-0.2, arr_y, 10.4), PI)
		GameManager.save_game()
	elif finished_id == "ch1_day5_hendra_office":
		if _ch1_sub_npcs.has("hendra") and _ch1_sub_npcs["hendra"] is Dictionary:
			var h_nd_off: Node3D = _ch1_sub_npcs["hendra"].get("node", null) as Node3D
			var h_in_off: Interactable = _ch1_sub_npcs["hendra"].get("interact", null) as Interactable
			if is_instance_valid(h_nd_off):
				h_nd_off.visible = false
			if is_instance_valid(h_in_off):
				h_in_off.collision_layer = 0
		GameManager.push_notification("Kesempatan Investigasi", "Pak Hendra keluar ke ruang arsip belakang. Cepat periksa meja kerja lama Pak Darma di sayap barat-utara ruangan!", 6.0)
	elif finished_id == "ch1_day5_darma_desk":
		GameManager.push_notification("Bukti Ditemukan!", "Foto 1996 & memo Pak Darma mengarah ke nakas kamar Pos Sektor IV. Sempatkan peringatkan Sari & Jaka di Warung seberang, atau langsung naik bus pulang!", 6.5)
	elif finished_id == "ch1_day4_halte_farewell":
		if _ch1_sub_npcs.has("jaka") and _ch1_sub_npcs["jaka"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["jaka"].get("anim", null) as AnimationPlayer, "idle")
		if _ch1_sub_npcs.has("sari") and _ch1_sub_npcs["sari"] is Dictionary:
			WorldBuilder.play_npc_animation(_ch1_sub_npcs["sari"].get("anim", null) as AnimationPlayer, "idle")
		call_deferred("_start_story_cutscene", "ch1_bus_return_post")
	elif finished_id == "ch1_bus_return_post":
		if is_instance_valid(_ch1_transit_bus):
			_ch1_transit_bus.queue_free()
		_ch1_transit_bus = null
		GameManager.set_ch1_sub_zone(GameManager.Ch1SubZone.POS_SEKTOR_IV)
		if _title_card != null:
			_title_card.play_location_card(
				"Pos Pengawasan Sektor IV — Wono Peteng",
				TitleCardHelper.get_date_for_day(GameManager.current_day),
				"16:20 WIB",
				"Kembali dari Perjalanan Bus",
				Callable()
			)
		if GameManager.current_day == 5:
			GameManager.push_notification("Pesan Baru dari Sari & Jaka", "Sari & Jaka mengirim pesan di HP: mereka bergerak ke jalur utara mencari jejak Pak Darma!", 6.5)
	elif finished_id == "ch1_day6_halte_note":
		GameManager.push_notification("Pesan Sari Terputus!", "Pesan terakhir Sari masuk terpotong sebelum sinyal mati total. Kembali ke dapur pos untuk mengemas bekal darurat!", 6.0)
	elif finished_id.begins_with("sleep_to_day"):
		_sleep_waiting_title_card = false
		_sleep_card_shown = false
		if _title_card != null and _title_card.is_active():
			_title_card.cancel()
		if _sleep_target_hour >= 0.0:
			GameManager.hour_of_day = _sleep_target_hour
			_sleep_target_hour = -1.0
			GameManager.time_changed.emit(GameManager.current_day, GameManager.hour_of_day)
		if not _story_cs_voice_played:
			var fy: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.18
			player.teleport_to(Vector3(2.30, fy + 0.08, -0.25), -PI * 0.5)
			_sync_ch1_day_props()
			if finished_id == "sleep_to_day2":
				_set_main_door_ajar_day2()
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_knock_door.ogg" if finished_id == "sleep_to_day2" else "res://assets/audio/sfx/amb_indoor_silence.ogg", -7.0, 0.03)


func _start_monster_jumpscare(duration: float = 0.92, lock_duration: float = 0.72) -> void:
	if _night_grass_jumpscare_timer <= 0.0 and player != null and player.camera != null:
		_player_default_fov = player.camera.fov
	_jumpscare_total = clampf(duration, 0.85, 1.10)
	_jumpscare_elapsed = 0.0
	_jumpscare_side = -1.0 if randf() < 0.5 else 1.0
	_jumpscare_blackout_done = false
	_night_grass_jumpscare_timer = _jumpscare_total
	_jumpscare_lock_timer = maxf(_jumpscare_lock_timer, lock_duration)
	if player != null:
		player.input_locked = true
		player.set_virtual_move(Vector2.ZERO)
	GameManager.horror_tension = 1.0
	GameManager.horror_pulse.emit(1.0)
	_jumpscare_anim_toggle = not _jumpscare_anim_toggle
	var anim_pick: String = "scream" if _jumpscare_anim_toggle else "attack"
	if _night_stalker_anim != null and is_instance_valid(_night_stalker_anim):
		WorldBuilder.play_npc_animation(_night_stalker_anim, anim_pick)
		_night_stalker_anim.seek(0.0, true)
		_night_stalker_anim.speed_scale = 1.45
	if _night_stalker_light != null and is_instance_valid(_night_stalker_light):
		_night_stalker_light.light_color = Color(0.86, 0.85, 0.82)
	_position_jumpscare_stalker(0.016)


func _position_jumpscare_stalker(delta: float) -> void:
	if _night_stalker == null or not is_instance_valid(_night_stalker) or player == null or player.camera == null:
		return
	_jumpscare_elapsed += delta
	var t: float = _jumpscare_elapsed
	var blackout_start: float = _jumpscare_total * 0.66
	var recover_start: float = _jumpscare_total * 0.84

	# Fase 3 & 4: Smash-cut blackout singkat (0.16 dtk) lalu fade-in pemulihan tanpa monster hilang mendadak di depan mata
	if t >= blackout_start:
		if not _jumpscare_blackout_done:
			_jumpscare_blackout_done = true
			_night_stalker.visible = false
			if _night_stalker_anim != null and is_instance_valid(_night_stalker_anim):
				_night_stalker_anim.stop()
			if _night_stalker_light != null and is_instance_valid(_night_stalker_light):
				_night_stalker_light.visible = false
			if AudioManager.has_method("trigger_scare_silence"):
				AudioManager.trigger_scare_silence(0.65)
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_heavy_breathing.ogg", -13.5, 0.05)
		if mobile_hud != null and mobile_hud.has_method("set_cutscene_fade"):
			if t < recover_start:
				mobile_hud.set_cutscene_fade(1.0)
			else:
				var rec_u: float = clampf((t - recover_start) / maxf(0.05, _jumpscare_total - recover_start), 0.0, 1.0)
				mobile_hud.set_cutscene_fade(1.0 - rec_u)
		player.camera.fov = lerpf(player.camera.fov, _player_default_fov, clampf(delta * 12.0, 0.0, 1.0))
		if player.head != null:
			player.head.rotation.z = lerpf(player.head.rotation.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
		return

	var cam_pos: Vector3 = player.camera.global_position
	var cam_fwd: Vector3 = -player.camera.global_transform.basis.z
	cam_fwd.y = 0.0
	if cam_fwd.length_squared() < 0.001:
		cam_fwd = Vector3(0.0, 0.0, -1.0)
	cam_fwd = cam_fwd.normalized()
	var cam_right: Vector3 = player.camera.global_transform.basis.x
	cam_right.y = 0.0
	if cam_right.length_squared() < 0.001:
		cam_right = Vector3(1.0, 0.0, 0.0)
	cam_right = cam_right.normalized()

	# Fase 1: Terjangan cepat (lunge) dari tepi gelap 2.65m ke 0.84m dalam 0.18 detik (tanpa getar sinus mekanis)
	var lunge_u: float = clampf(t / 0.18, 0.0, 1.0)
	var lunge_ease: float = 1.0 - pow(1.0 - lunge_u, 3.0)
	var creep: float = clampf((t - 0.18) * 0.18, 0.0, 0.09)
	var dist: float = lerpf(2.65, 0.84, lunge_ease) - creep
	var side_off: float = lerpf(0.38 * _jumpscare_side, 0.0, lunge_ease)
	var micro_tremor: Vector3 = cam_right * randf_range(-0.014, 0.014) + Vector3(0.0, randf_range(-0.010, 0.010), 0.0)

	var m_pos: Vector3 = cam_pos + cam_fwd * dist + cam_right * side_off + micro_tremor
	m_pos.y = cam_pos.y - lerpf(1.74, 1.60, lunge_ease)
	var to_cam: Vector3 = cam_pos - m_pos
	_night_stalker.global_position = m_pos
	_night_stalker.rotation = Vector3(0.0, atan2(to_cam.x, to_cam.z), 0.0)
	_night_stalker.visible = true

	# Fase 2: Pencahayaan strobo senter konslet (2 kilat singkat redup, sisanya siluet remang)
	if _night_stalker_light != null and is_instance_valid(_night_stalker_light):
		_night_stalker_light.visible = true
		var strobe_e: float = 0.20
		if t >= 0.05 and t <= 0.13:
			strobe_e = 1.25
		elif t >= 0.25 and t <= 0.35:
			strobe_e = 1.55
		elif t >= 0.44 and t <= 0.49:
			strobe_e = 0.85
		_night_stalker_light.light_energy = strobe_e

	# Recoil kamera: sentakan FOV & roll miring organik saat terhempas
	player.camera.fov = lerpf(player.camera.fov, 55.5, clampf(delta * 18.0, 0.0, 1.0))
	if player.head != null:
		var target_roll: float = deg_to_rad(8.5 * _jumpscare_side) * (1.0 - clampf((t - 0.14) * 1.4, 0.0, 0.55))
		player.head.rotation.z = lerpf(player.head.rotation.z, target_roll, clampf(delta * 20.0, 0.0, 1.0))


func _stop_monster_jumpscare() -> void:
	_night_grass_jumpscare_timer = 0.0
	_jumpscare_elapsed = 0.0
	_jumpscare_blackout_done = false
	if _night_stalker != null and is_instance_valid(_night_stalker):
		_night_stalker.visible = false
	if _night_stalker_anim != null and is_instance_valid(_night_stalker_anim):
		_night_stalker_anim.stop()
	if _night_stalker_light != null and is_instance_valid(_night_stalker_light):
		_night_stalker_light.visible = false
	if mobile_hud != null and mobile_hud.has_method("set_cutscene_fade") and not _intro_active and not _story_cs_active:
		mobile_hud.set_cutscene_fade(0.0)
	if _jumpscare_lock_timer > 0.0:
		_jumpscare_lock_timer = 0.0
		if player != null and not _intro_active and not _story_cs_active and (_ch4_chase == null or not _ch4_chase.active):
			player.input_locked = false
	if player != null and player.camera != null:
		player.camera.fov = _player_default_fov
	if player != null and player.head != null:
		player.head.rotation.z = 0.0


func _trigger_instant_jumpscare(damage: float, reason: String) -> void:
	_start_monster_jumpscare(0.92, 0.72)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2:
		AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", -1.5, 0.03)
		AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.04)
	else:
		AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -1.5, 0.04)
		AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -4.0, 0.04)
	GameManager.apply_damage(damage, reason)


func _update_cave_stealth(delta: float) -> void:
	_cave_hit_cooldown = maxf(0.0, _cave_hit_cooldown - delta)
	if GameManager.ch2_day_patrol_mode:
		_cave_noise_meter = 0.0
		return
	var has_cave_here: bool = (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0)
	if not has_cave_here:
		_cave_noise_meter = 0.0
		return

	var p_pos: Vector3 = player.global_position
	var in_cave: bool = (p_pos.z >= 81.5 and absf(p_pos.x) < 22.0)
	if not in_cave:
		_cave_noise_meter = maxf(0.0, _cave_noise_meter - delta * 1.4)
		return

	if not _cave_entered_notified:
		_cave_entered_notified = true
		AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -4.0, 0.04)
		GameManager.push_notification(
			"Gua Labirin Petilasan",
			"WAJIB SNEAK (mengendap-endap)! Berjalan biasa atau berlari di dalam gua akan langsung memicu jumpscare!",
			6.5
		)

	# Hantu patroli DIHAPUS - jumpscare murni dipicu bila player berjalan/berlari TANPA Sneak di dalam gua!
	var horiz_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
	if horiz_speed > 0.45 and not player.is_sneaking:
		var rate: float = 3.2 if horiz_speed > 5.0 else 1.65
		_cave_noise_meter += delta * rate
	else:
		_cave_noise_meter = maxf(0.0, _cave_noise_meter - delta * 1.4)

	if _cave_noise_meter >= 1.0 and _cave_hit_cooldown <= 0.0:
		_cave_noise_meter = 0.0
		_cave_hit_cooldown = 5.5
		_trigger_instant_jumpscare(28.0, "Langkahmu terdengar di Gua Labirin! Aktifkan SNEAK saat bergerak di dalam gua!")


func _update_blackout_fog_event(delta: float) -> void:
	if GameManager.ch2_day_patrol_mode:
		_blackout_state = 0
		_blackout_factor = 0.0
		return
	var has_cave_here: bool = (GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0)
	var in_cave: bool = has_cave_here and player.global_position.z >= 81.5 and absf(player.global_position.x) < 22.0
	if in_cave:
		_blackout_state = 0
		_blackout_factor = maxf(0.0, _blackout_factor - delta * 1.5)
		return

	match _blackout_state:
		0: # Idle menunggu event berikutnya
			_blackout_factor = maxf(0.0, _blackout_factor - delta * 0.8)
			_blackout_timer -= delta
			if _blackout_timer <= 0.0:
				if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and not _ch2_dark_fog_cs_played and not _story_cs_active:
					_ch2_dark_fog_cs_played = true
					_blackout_state = 1
					_blackout_factor = 1.0
					_blackout_timer = 1.0
					_start_story_cutscene("ch2_dark_fog_eyes")
					return
				_blackout_state = 1
				_blackout_timer = 3.4
				_blackout_violation = 0.0
				AudioManager.play_sfx("res://assets/audio/sfx/amb_bamboo_wind.ogg", -6.0, 0.04)
				AudioManager.play_voice_random_no_repeat("blackout_fog", [
					"res://assets/audio/voices/voice_bima_blackout_fog.ogg",
					"res://assets/audio/voices/voice_bima_blackout_fog_2.ogg",
					"res://assets/audio/voices/voice_bima_blackout_fog_3.ogg",
					"res://assets/audio/voices/voice_bima_blackout_fog_4.ogg",
				], -0.8)
				GameManager.horror_pulse.emit(0.55)
				GameManager.push_notification(
					"KABUT & LANGIT GELAP TOTAL!",
					"MATIKAN SENTER & DIAM DI TEMPAT sekarang juga sebelum sesuatu menemukanmu!",
					4.5
				)
		1: # Warning 3.2 detik: langit & kabut cepat menghitam
			_blackout_factor = minf(1.0, _blackout_factor + delta * 0.42)
			_blackout_timer -= delta
			if _blackout_timer <= 0.0:
				_blackout_state = 2
				_blackout_timer = 6.2
				_blackout_violation = 0.0
		2: # Active Blackout: langit & kabut gelap pekat! Senter menyala atau bergerak -> JUMPSCARE!
			_blackout_factor = 1.0
			_blackout_timer -= delta
			var horiz_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
			var viol_grace: float = 0.45 + (0.20 if GameManager.get_qte_bonus_seconds("blackout_fog") > 0.0 else 0.0)
			if GameManager.flashlight_on or horiz_speed > 0.65:
				_blackout_violation += delta
				if _blackout_violation >= viol_grace:
					_blackout_state = 3
					_blackout_timer = 2.5
					GameManager.record_segment_fail("blackout_fog")
					var is_ch2_fog: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
					var msg: String = "Sentermu menyala saat langit gelap total! Sosok gelap langsung menerkammu!" if GameManager.flashlight_on else "Kamu bergerak di tengah kabut gelap total! Sosok gelap langsung menerkammu!"
					_trigger_instant_jumpscare(18.0 if is_ch2_fog else 28.0, msg)
					if is_ch2_fog:
						_summon_ch2_dark_fog_monster()
			else:
				_blackout_violation = maxf(0.0, _blackout_violation - delta)
			if _blackout_timer <= 0.0:
				_blackout_state = 3
				_blackout_timer = 2.5
				GameManager.reset_segment_fail("blackout_fog")
				GameManager.push_notification("Kabut Gelap Mereda", "Langit perlahan terang kembali... napasmu sedikit lega.", 4.0)
		3: # Recovery (Tension-Release Cooldown 52-72 detik agar ritme horor tetap segar)
			_blackout_factor = maxf(0.0, _blackout_factor - delta * 0.55)
			_blackout_timer -= delta
			if _blackout_timer <= 0.0:
				_blackout_state = 0
				_blackout_timer = randf_range(52.0, 72.0)


func _update_flow_soft_hint(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or _intro_active or _story_cs_active:
		return
	if _ch4_chase != null and _ch4_chase.active:
		return
	if player != null and player.input_locked:
		return
	var obj: Dictionary = QuestManager.get_active_objective_data()
	var obj_id: String = str(obj.get("id", ""))
	if obj_id.is_empty():
		return
	if obj_id != _flow_last_obj_id:
		_flow_last_obj_id = obj_id
		_flow_stagnant_timer = 0.0
		return
	_flow_stagnant_timer += delta
	if _flow_stagnant_timer >= 55.0:
		_flow_stagnant_timer = -20.0 # Ulangi tiap 75 detik jika pemain masih tersesat
		var loc: String = str(obj.get("location_hint", ""))
		var short_t: String = str(obj.get("short_hud_text", ""))
		var hint_body: String = ("Bima: \"Kayaknya aku harus menuju ke %s — %s\"" % [loc, short_t]) if not loc.is_empty() else ("Bima: \"Fokus dulu: %s\"" % short_t)
		GameManager.push_notification("Gumaman Bima", hint_body, 5.0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	TerrainBuilder.clear_cache()


func _update_night_grass_jumpscare(delta: float) -> void:
	if GameManager.ch2_day_patrol_mode:
		return
	if _jumpscare_lock_timer > 0.0:
		_jumpscare_lock_timer = maxf(0.0, _jumpscare_lock_timer - delta)
		if _jumpscare_lock_timer <= 0.0 and player != null and not _intro_active and not _story_cs_active and (_ch4_chase == null or not _ch4_chase.active):
			player.input_locked = false
	if _night_stalker == null or not is_instance_valid(_night_stalker):
		return
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		_night_stalker.visible = false
		if _night_stalker_anim != null and is_instance_valid(_night_stalker_anim) and _night_stalker_anim.is_playing():
			_night_stalker_anim.stop()
		if _night_stalker_light != null and is_instance_valid(_night_stalker_light):
			_night_stalker_light.visible = false
		return
	_night_grass_cooldown = maxf(0.0, _night_grass_cooldown - delta)

	var p_pos: Vector3 = player.global_position
	# Animasi jumpscare creepy_monster.glb aktif di depan wajah pemain (1.15 detik)
	if _night_grass_jumpscare_timer > 0.0:
		_night_grass_jumpscare_timer -= delta
		_position_jumpscare_stalker(delta)
		if _night_grass_jumpscare_timer <= 0.0:
			_stop_monster_jumpscare()
		return

	if GameManager.is_peaceful_daytime() or GameManager.get_night_factor() < 0.45:
		_night_grass_timer = 0.0
		return
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
	# Di 3 biome Hutan Larangan, nonaktifkan jumpscare rerumputan malam agar pemain bebas eksplorasi & looting
	if is_ch2 and int(GameManager.ch2_zone) != 0:
		_night_grass_timer = 0.0
		_night_grass_warned = false
		return
	var is_after_8pm: bool = (GameManager.hour_of_day >= 20.0 or GameManager.hour_of_day < 5.0)
	var on_safe_path: bool = TerrainBuilder.is_on_safe_trail_or_structure(p_pos.x, p_pos.z, is_ch2)

	# Di jalan setapak / jalan aspal / area pos atau sebelum jam 20:00 -> 100% AMAN (tidak ada jumpscare)
	if (not is_after_8pm) or on_safe_path:
		_night_grass_timer = maxf(0.0, _night_grass_timer - delta * 2.5)
		if _night_grass_timer <= 0.05:
			_night_grass_warned = false
		return

	# Lewat jam 20:00 dan menginjak tanah rerumputan di luar jalan setapak!
	if _night_grass_cooldown > 0.0:
		return
	_night_grass_timer += delta
	if _night_grass_timer >= 1.1 and not _night_grass_warned:
		_night_grass_warned = true
		AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.0, 0.08)
		AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -13.0, 0.10)
		GameManager.horror_tension = maxf(GameManager.horror_tension, 0.62)
		GameManager.horror_pulse.emit(0.32)
		GameManager.push_notification(
			"Rerumputan Malam Berbahaya!",
			"Sudah lewat jam 20:00! Segera kembali ke jalan setapak sebelum sosok gelap menerkammu!",
			3.5
		)
	if _night_grass_timer >= 2.6:
		_night_grass_timer = 0.0
		_night_grass_warned = false
		_night_grass_cooldown = 10.0
		_start_monster_jumpscare(1.15, 0.60)
		AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger_short.ogg", -1.5, 0.04)
		AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.04)
		AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -4.0, 0.04)
		GameManager.apply_damage(22.0, "Sosok gelap di rerumputan malam menerkammu! Tetaplah di jalan setapak lewat jam 20:00.")


func _find_main_door() -> DoorInteractable:
	if world_root == null:
		return null
	var door_node: Node = world_root.find_child("MainDoor", true, false)
	return door_node as DoorInteractable


func _set_main_door_locked_closed() -> void:
	var door: DoorInteractable = _find_main_door()
	if door != null:
		door.set_door_state(false, false)


func _set_main_door_ajar_day2() -> void:
	var door: DoorInteractable = _find_main_door()
	if door != null:
		door.set_door_ajar(-38.0, true)


func _collapse_ch3_south_gate() -> void:
	if world_root == null:
		return
	var gate_s: Node3D = world_root.get_node_or_null("GerbangSelatanDesa") as Node3D
	if gate_s == null:
		return
	var beam: Node3D = gate_s.get_node_or_null("CrossBeam") as Node3D
	if beam != null:
		beam.position = Vector3(0.4, 0.55, -0.3)
		beam.rotation_degrees = Vector3(8.0, 12.0, -18.0)
	var pil_r: Node3D = gate_s.get_node_or_null("PillarR") as Node3D
	if pil_r != null:
		pil_r.rotation_degrees = Vector3(6.0, 0.0, -16.0)


func _sync_ch3_npcs() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_3 or _ch3_npcs.is_empty():
		return
	var show_sari: bool = QuestManager.is_ch3_clues_done() and QuestManager.ch3_kentongan_signal_done
	var show_jaka: bool = QuestManager.ch3_talked_sari
	var show_darma: bool = QuestManager.ch3_talked_jaka and QuestManager.ch3_kades_box_opened
	var show_hendra: bool = QuestManager.ch3_confronted_darma

	if _ch3_npcs.has("sari") and _ch3_npcs["sari"] is Dictionary:
		var s_node: Node3D = _ch3_npcs["sari"].get("node", null) as Node3D
		var s_int: Interactable = _ch3_npcs["sari"].get("interact", null) as Interactable
		if is_instance_valid(s_node):
			s_node.visible = show_sari
		if is_instance_valid(s_int):
			s_int.collision_layer = 4 if (show_sari and not QuestManager.ch3_talked_sari) else 0
		if show_sari:
			var s_anim: AnimationPlayer = _ch3_npcs["sari"].get("anim", null) as AnimationPlayer
			WorldBuilder.play_npc_animation(s_anim, "idle" if QuestManager.ch3_talked_sari else "crouching_idle")
	if _ch3_npcs.has("jaka") and _ch3_npcs["jaka"] is Dictionary:
		var j_node: Node3D = _ch3_npcs["jaka"].get("node", null) as Node3D
		var j_int: Interactable = _ch3_npcs["jaka"].get("interact", null) as Interactable
		if is_instance_valid(j_node):
			j_node.visible = show_jaka
		if is_instance_valid(j_int):
			j_int.collision_layer = 4 if (show_jaka and not QuestManager.ch3_talked_jaka) else 0
		if show_jaka:
			var j_anim: AnimationPlayer = _ch3_npcs["jaka"].get("anim", null) as AnimationPlayer
			WorldBuilder.play_npc_animation(j_anim, "standing_arguing" if QuestManager.ch3_talked_jaka else "injured_idle")
	if _ch3_npcs.has("darma") and _ch3_npcs["darma"] is Dictionary:
		var d_node: Node3D = _ch3_npcs["darma"].get("node", null) as Node3D
		var d_int: Interactable = _ch3_npcs["darma"].get("interact", null) as Interactable
		if is_instance_valid(d_node):
			d_node.visible = show_darma
		if is_instance_valid(d_int):
			d_int.collision_layer = 4 if (show_darma and not QuestManager.ch3_confronted_darma) else 0
		if show_darma:
			var d_anim: AnimationPlayer = _ch3_npcs["darma"].get("anim", null) as AnimationPlayer
			WorldBuilder.play_npc_animation(d_anim, "disappointed" if QuestManager.ch3_confronted_darma else "idle")
	if _ch3_npcs.has("hendra") and _ch3_npcs["hendra"] is Dictionary:
		var h_node: Node3D = _ch3_npcs["hendra"].get("node", null) as Node3D
		var h_int: Interactable = _ch3_npcs["hendra"].get("interact", null) as Interactable
		if is_instance_valid(h_node):
			h_node.visible = show_hendra
		if is_instance_valid(h_int):
			h_int.collision_layer = 4 if show_hendra else 0
		if show_hendra:
			var h_anim: AnimationPlayer = _ch3_npcs["hendra"].get("anim", null) as AnimationPlayer
			WorldBuilder.play_npc_animation(h_anim, "pointing")


func _sync_ch4_props(instant: bool = false) -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_4 or _ch4_refs.is_empty():
		return
	var lever_pivot: Node3D = _ch4_refs.get("lever_pivot", null) as Node3D
	if is_instance_valid(lever_pivot):
		lever_pivot.rotation_degrees.x = 34.0 if QuestManager.ch4_lever_pulled else -32.0

	var lorry: Node3D = _ch4_refs.get("lorry", null) as Node3D
	if is_instance_valid(lorry):
		var z_targets: Array[float] = [-18.0, -34.0, -50.0, -64.8]
		var target_z: float = z_targets[clampi(QuestManager.ch4_lorry_stage, 0, 3)]
		var target_y: float = TerrainBuilder.height_at(0.0, target_z, false) + 0.16
		if instant:
			lorry.position = Vector3(0.0, target_y, target_z)
		else:
			if _ch4_lorry_tween != null and _ch4_lorry_tween.is_valid():
				_ch4_lorry_tween.kill()
			_ch4_lorry_tween = create_tween()
			_ch4_lorry_tween.tween_property(lorry, "position", Vector3(0.0, target_y, target_z), 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var lorry_int: Interactable = _ch4_refs.get("lorry_interact", null) as Interactable
	if is_instance_valid(lorry_int):
		lorry_int.collision_layer = 4 if (QuestManager.ch4_lever_pulled and QuestManager.ch4_lorry_stage < 3) else 0

	var breached: bool = (QuestManager.ch4_lorry_stage >= 3)
	var t_gate: Node3D = _ch4_refs.get("tunnel_gate", null) as Node3D
	if is_instance_valid(t_gate):
		var wl: Node3D = t_gate.get_node_or_null("GateWingL") as Node3D
		var wr: Node3D = t_gate.get_node_or_null("GateWingR") as Node3D
		if is_instance_valid(wl):
			wl.rotation_degrees = Vector3(14.0 if breached else 0.0, -98.0 if breached else 0.0, 0.0)
		if is_instance_valid(wr):
			wr.rotation_degrees = Vector3(-10.0 if breached else 0.0, 102.0 if breached else 0.0, 0.0)
	var t_blocker: StaticBody3D = _ch4_refs.get("tunnel_blocker", null) as StaticBody3D
	if is_instance_valid(t_blocker):
		t_blocker.collision_layer = 0 if breached else 1

	if _ch4_refs.has("npcs") and _ch4_refs["npcs"] is Dictionary:
		var npcs_d: Dictionary = _ch4_refs["npcs"] as Dictionary
		var hide_for_chase_or_vic: bool = (
			(_ch4_chase != null and _ch4_chase.active)
			or (_story_cs_active and (_story_cs_id == "ch4_chase_victory" or _story_cs_id == "ch4_chase_fail_sari"))
			or not QuestManager.ch4_chase_completed
		)
		var npc_specs: Array[Dictionary] = [
			{
				"key": "sari",
				"shelter_pos": Vector3(-15.0, TerrainBuilder.height_at(-15.0, 1.4, false), 1.4), "shelter_yaw": 65.0,
				"shelter_anim": "nervously_look_around" if QuestManager.ch4_talked_sari else "crouching_idle",
				"shelter_action": "ch4_talk_sari", "shelter_prompt": "Koordinasi dengan Sari",
				"tunnel_pos": Vector3(-3.6, TerrainBuilder.height_at(-3.6, -58.6, false), -58.6), "tunnel_yaw": 165.0,
				"tunnel_anim": "nervously_look_around",
				"tunnel_action": "ch4_tunnel_talk_sari", "tunnel_prompt": "Bicara dengan Sari (Terowongan Terbuka)",
			},
			{
				"key": "jaka",
				"shelter_pos": Vector3(-13.8, TerrainBuilder.height_at(-13.8, 2.6, false), 2.6), "shelter_yaw": 35.0,
				"shelter_anim": "breathing_idle" if QuestManager.ch4_talked_jaka else "injured_idle",
				"shelter_action": "ch4_talk_jaka", "shelter_prompt": "Koordinasi dengan Jaka",
				"tunnel_pos": Vector3(-2.4, TerrainBuilder.height_at(-2.4, -57.8, false), -57.8), "tunnel_yaw": 190.0,
				"tunnel_anim": "idle",
				"tunnel_action": "ch4_tunnel_talk_jaka", "tunnel_prompt": "Bicara dengan Jaka (Terowongan Terbuka)",
			},
			{
				"key": "darma",
				"shelter_pos": Vector3(-15.2, TerrainBuilder.height_at(-15.2, 3.4, false), 3.4), "shelter_yaw": 55.0,
				"shelter_anim": "idle" if QuestManager.ch4_talked_darma else "disappointed",
				"shelter_action": "ch4_talk_darma", "shelter_prompt": "Koordinasi dengan Pak Darma",
				"tunnel_pos": Vector3(-4.5, TerrainBuilder.height_at(-4.5, -57.2, false), -57.2), "tunnel_yaw": 150.0,
				"tunnel_anim": "idle",
				"tunnel_action": "ch4_tunnel_talk_darma", "tunnel_prompt": "Bicara dengan Pak Darma (Terowongan Terbuka)",
			},
		]
		for sp: Dictionary in npc_specs:
			var nkey: String = str(sp["key"])
			if not npcs_d.has(nkey) or not (npcs_d[nkey] is Dictionary):
				continue
			var nd_dict: Dictionary = npcs_d[nkey] as Dictionary
			var n_node: Node3D = nd_dict.get("node", null) as Node3D
			var n_anim: AnimationPlayer = nd_dict.get("anim", null) as AnimationPlayer
			var n_int: Interactable = nd_dict.get("interact", null) as Interactable
			var n_mk: NpcMarker = nd_dict.get("marker", null) as NpcMarker
			var cur_action: String = str(sp["tunnel_action"]) if breached else str(sp["shelter_action"])
			var cur_prompt: String = str(sp["tunnel_prompt"]) if breached else str(sp["shelter_prompt"])
			var cur_anim: String = str(sp["tunnel_anim"]) if breached else str(sp["shelter_anim"])
			if is_instance_valid(n_node):
				n_node.visible = not hide_for_chase_or_vic
				n_node.position = (sp["tunnel_pos"] as Vector3) if breached else (sp["shelter_pos"] as Vector3)
				n_node.rotation_degrees.y = float(sp["tunnel_yaw"]) if breached else float(sp["shelter_yaw"])
			if is_instance_valid(n_int):
				n_int.action_id = cur_action
				n_int.prompt_label = cur_prompt
				var can_talk_n: bool = (not hide_for_chase_or_vic) and QuestManager.is_action_available(cur_action)
				n_int.collision_layer = 4 if can_talk_n else 0
			if is_instance_valid(n_mk):
				n_mk.set_available_action(cur_action)
			if n_anim != null and not hide_for_chase_or_vic:
				WorldBuilder.play_npc_animation(n_anim, cur_anim)


func _update_ch5_blackout_entity(delta: float) -> void:
	_ch5_blackout_sfx_timer -= delta
	if _ch5_blackout_sfx_timer <= 0.0:
		_ch5_blackout_sfx_timer = randf_range(5.5, 9.5)
		var angle: float = randf_range(0.0, TAU)
		var sfx_pos: Vector3 = Vector3(cos(angle) * 14.0, 1.8, sin(angle) * 14.0)
		var pool: Array[String] = [
			"res://assets/audio/sfx/ghost_knock_door.ogg",
			"res://assets/audio/sfx/ghost_scratch_wood.ogg",
			"res://assets/audio/sfx/jumpscare_guardian_ch2.ogg",
		]
		AudioManager.play_sfx_3d(pool[randi() % pool.size()], sfx_pos, -4.5, 42.0)

	var ent: Node3D = _ch5_refs.get("parking_entity", null) as Node3D
	if not is_instance_valid(ent) or not ent.visible:
		return
	_ch5_ent_attack_cd = maxf(0.0, _ch5_ent_attack_cd - delta)
	var p_anim: AnimationPlayer = _ch5_refs.get("parking_anim", null) as AnimationPlayer
	var dist_p: float = Vector2(player.global_position.x - ent.global_position.x, player.global_position.z - ent.global_position.z).length()
	var detect_r: float = 20.0 if GameManager.flashlight_on else 10.5
	var speed: float = 2.6
	var desired_anim: String = "mutant_walk"
	var chase_mode: bool = false
	if player.global_position.z < -11.5 and dist_p < detect_r:
		# Deteksi pemain di halaman parkir: langsung buru!
		_ch5_ent_target = Vector3(player.global_position.x, ent.position.y, player.global_position.z)
		_ch5_ent_wait = 0.0
		speed = 4.6
		desired_anim = "mutant_run"
		chase_mode = true
	elif GameManager.ch5_hendra_fate == "abandoned":
		# Jika Pak Hendra ditinggal, monster menggedor luar Ruang Radio
		_ch5_ent_target = Vector3(-13.8, ent.position.y, 6.2)
		speed = 3.8
		desired_anim = "mutant_run"
	else:
		# Cari posisi strategis secara acak (mobil dinas, gerbang utara, pintu parkir) — bukan muter kaku
		if _ch5_ent_wait > 0.0:
			_ch5_ent_wait -= delta
			desired_anim = "mutant_idle"
			speed = 0.0
		else:
			var dt: float = Vector2(_ch5_ent_target.x - ent.global_position.x, _ch5_ent_target.z - ent.global_position.z).length()
			if dt < 2.2:
				var spots: Array[Vector3] = [
					Vector3(-10.5, ent.position.y, -24.0),
					Vector3(10.5, ent.position.y, -32.0),
					Vector3(0.0, ent.position.y, -44.0),
					Vector3(0.0, ent.position.y, -15.5),
					Vector3(-16.0, ent.position.y, -38.0),
					Vector3(16.0, ent.position.y, -20.0),
				]
				_ch5_ent_target = spots[randi() % spots.size()]
				_ch5_ent_wait = randf_range(0.8, 2.0)
	if speed > 0.0:
		var dir: Vector3 = _ch5_ent_target - ent.global_position
		dir.y = 0.0
		if dir.length_squared() > 0.04:
			dir = dir.normalized()
			ent.global_position += dir * speed * delta
			ent.global_position.y = TerrainBuilder.height_at(ent.global_position.x, ent.global_position.z, false)
			var look_t: Vector3 = ent.global_position + dir
			ent.look_at(look_t, Vector3.UP)
	if chase_mode and dist_p < 2.0 and _ch5_ent_attack_cd <= 0.0:
		_ch5_ent_attack_cd = 4.0
		AudioManager.play_sfx_3d("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", ent.global_position, -1.0, 40.0)
		GameManager.apply_damage(26.0, "Serangan Penunggu di Halaman Parkir Pos Induk")
	if p_anim != null and is_instance_valid(p_anim) and _ch5_ent_anim_name != desired_anim:
		_ch5_ent_anim_name = desired_anim
		WorldBuilder.play_npc_animation(p_anim, desired_anim)


func _sync_ch5_props() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_5 or GameManager.ch5_sub_zone != GameManager.Ch5SubZone.POS_INDUK_HUB or _ch5_refs.is_empty():
		return
	var bo: bool = QuestManager.ch5_blackout_active
	if _ch5_refs.has("hq_lights") and _ch5_refs["hq_lights"] is Array:
		for l_item: Variant in _ch5_refs["hq_lights"]:
			if l_item is OmniLight3D:
				var ol: OmniLight3D = l_item as OmniLight3D
				ol.visible = not bo
				ol.light_energy = 0.0 if bo else 1.45

	var ent: Node3D = _ch5_refs.get("parking_entity", null) as Node3D
	if is_instance_valid(ent):
		ent.visible = bo

	if _ch5_refs.has("hendra") and _ch5_refs["hendra"] is Dictionary:
		var hd: Dictionary = _ch5_refs["hendra"] as Dictionary
		var h_node: Node3D = hd.get("node", null) as Node3D
		var h_anim: AnimationPlayer = hd.get("anim", null) as AnimationPlayer
		var h_int: Interactable = hd.get("interact", null) as Interactable
		var can_talk: bool = (not QuestManager.ch5_hendra_confessed) or (GameManager.ch5_archive_1966_found and not QuestManager.ch5_pendopo_key_received)
		if is_instance_valid(h_int):
			h_int.collision_layer = 4 if can_talk else 0
		if is_instance_valid(h_node):
			if GameManager.ch5_hendra_fate == "redeemed":
				var py5: float = TerrainBuilder.height_at(1.8, -16.0, false)
				h_node.position = Vector3(1.8, py5, -16.0)
				h_node.rotation_degrees.y = 180.0
		if h_anim != null:
			var anim_name: String = "crouching_idle"
			if QuestManager.ch5_pendopo_key_received and GameManager.ch5_hendra_fate == "redeemed":
				anim_name = "idle"
			elif QuestManager.ch5_hendra_confessed:
				anim_name = "idle"
			WorldBuilder.play_npc_animation(h_anim, anim_name)


func _sync_ch6_props() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6 or GameManager.ch6_sub_zone != GameManager.Ch6SubZone.RAWA_HUB or _ch6_refs.is_empty():
		return
	var pillars6: Array = _ch6_refs.get("patok_pillars", []) as Array
	var lights6: Array = _ch6_refs.get("patok_lights", []) as Array
	var mats6: Array = _ch6_refs.get("patok_flame_mats", []) as Array
	var braziers6: Array = _ch6_refs.get("brazier_flames", []) as Array
	for i: int in range(3):
		var st: String = QuestManager.ch6_patok_states[i]
		var braz_lit: bool = QuestManager.ch6_braziers_lit[i]
		if i < braziers6.size() and braziers6[i] is MeshInstance3D:
			(braziers6[i] as MeshInstance3D).visible = braz_lit
		if i < pillars6.size() and pillars6[i] is Node3D:
			var ph: Node3D = pillars6[i] as Node3D
			ph.rotation_degrees.z = 52.0 if st == "broken" else 0.0
		if i < lights6.size() and lights6[i] is OmniLight3D:
			var ol6: OmniLight3D = lights6[i] as OmniLight3D
			if st == "broken":
				ol6.light_color = Color(0.95, 0.16, 0.14)
				ol6.light_energy = 0.45
			elif st == "reinforced":
				ol6.light_color = Color(0.45, 0.94, 0.62)
				ol6.light_energy = 1.90
			elif braz_lit:
				ol6.light_color = Color(1.0, 0.56, 0.24)
				ol6.light_energy = 1.65
			else:
				ol6.light_color = Color(0.36, 0.34, 0.32)
				ol6.light_energy = 0.40
		if i < mats6.size() and mats6[i] is StandardMaterial3D:
			var fm6: StandardMaterial3D = mats6[i] as StandardMaterial3D
			if st == "broken":
				fm6.emission = Color(0.90, 0.14, 0.12)
				fm6.emission_energy_multiplier = 0.9
			elif st == "reinforced":
				fm6.emission = Color(0.45, 0.95, 0.62)
				fm6.emission_energy_multiplier = 3.4
			elif braz_lit:
				fm6.emission = Color(1.0, 0.52, 0.18)
				fm6.emission_energy_multiplier = 3.0
			else:
				fm6.emission = Color(0.30, 0.28, 0.26)
				fm6.emission_energy_multiplier = 0.6
	var g_nodes6: Array = _ch6_refs.get("guardian_nodes", []) as Array
	if g_nodes6.size() >= 2:
		if g_nodes6[0] is Node3D:
			(g_nodes6[0] as Node3D).rotation.y = (PI * 0.5) if QuestManager.ch6_guardian_left_aligned else (PI + 0.18)
		if g_nodes6[1] is Node3D:
			(g_nodes6[1] as Node3D).rotation.y = (-PI * 0.5) if QuestManager.ch6_guardian_right_aligned else (PI - 0.18)
	var done6: bool = QuestManager.is_ch6_patoks_done() and QuestManager.is_ch6_guardians_aligned()
	var gate_seal: MeshInstance3D = _ch6_refs.get("gate_seal", null) as MeshInstance3D
	if is_instance_valid(gate_seal):
		gate_seal.visible = not done6
		for c: Node in gate_seal.get_children():
			if c is StaticBody3D:
				(c as StaticBody3D).collision_layer = 0 if done6 else 1
	var gate_l: OmniLight3D = _ch6_refs.get("gate_light", null) as OmniLight3D
	if is_instance_valid(gate_l):
		gate_l.light_color = Color(1.0, 0.78, 0.34) if done6 else Color(0.92, 0.24, 0.18)
		gate_l.light_energy = 2.2 if done6 else 0.75
	if QuestManager.ch6_pursuit_started and not _ch6_pursuit_triggered:
		_ch6_pursuit_triggered = true
		var stalker6: Ch6DarmaStalker = _ch6_refs.get("stalker", null) as Ch6DarmaStalker
		if is_instance_valid(stalker6) and is_instance_valid(player):
			stalker6.trigger_final_pursuit(player.global_position)


func _on_ch7_boss_attacked() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB or _ch7_refs.is_empty():
		return
	var boss7: Ch7EntityBoss = _ch7_refs.get("boss", null) as Ch7EntityBoss
	if is_instance_valid(boss7) and player != null:
		var melee_id: String = player.get_active_melee_weapon()
		boss7.receive_axe_hit(player.global_position, melee_id)


func _on_ch7_handgun_fired(origin: Vector3, direction: Vector3) -> void:
	var dir: Vector3 = direction.normalized()
	var best_kind: String = ""
	var best_score: float = 0.92
	var best_stalker: Dictionary = {}
	var boss7: Ch7EntityBoss = null
	var best_ch2_mon: Dictionary = {}
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and not _ch2_monsters.is_empty():
		for entry_m: Dictionary in _ch2_monsters:
			if bool(entry_m.get("dead", false)):
				continue
			var mn: Node3D = entry_m.get("node", null) as Node3D
			if mn == null or not is_instance_valid(mn):
				continue
			var m_target: Vector3 = mn.global_position + Vector3(0.0, 1.35, 0.0)
			var to_m: Vector3 = m_target - origin
			var dist_m: float = to_m.length()
			if dist_m > 0.2 and dist_m <= 26.0:
				var dot_m: float = dir.dot(to_m / dist_m)
				if dot_m >= best_score:
					best_score = dot_m
					best_kind = "ch2_monster"
					best_ch2_mon = entry_m
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7 and not _ch7_refs.is_empty():
		boss7 = _ch7_refs.get("boss", null) as Ch7EntityBoss
		if is_instance_valid(boss7) and not QuestManager.ch7_boss_defeated:
			var b_target: Vector3 = boss7.global_position + Vector3(0.0, 1.45, 0.0)
			var to_b: Vector3 = b_target - origin
			var dist_b: float = to_b.length()
			if dist_b > 0.2 and dist_b <= 26.0:
				var dot_b: float = dir.dot(to_b / dist_b)
				if dot_b >= best_score:
					best_score = dot_b
					best_kind = "boss"
		if _ch7_refs.has("stalkers") and _ch7_refs["stalkers"] is Array:
			for entry_v: Variant in _ch7_refs["stalkers"]:
				if not (entry_v is Dictionary):
					continue
				var d: Dictionary = entry_v as Dictionary
				if bool(d.get("dead", false)):
					continue
				var sn: Node3D = d.get("node", null) as Node3D
				if sn == null or not is_instance_valid(sn):
					continue
				var s_target: Vector3 = sn.global_position + Vector3(0.0, 1.25, 0.0)
				var to_s: Vector3 = s_target - origin
				var dist_s: float = to_s.length()
				if dist_s > 0.2 and dist_s <= 26.0:
					var dot_s: float = dir.dot(to_s / dist_s)
					if dot_s >= best_score:
						best_score = dot_s
						best_kind = "stalker"
						best_stalker = d

	if best_kind == "ch2_monster" and not best_ch2_mon.is_empty():
		var mn_hit: Node3D = best_ch2_mon.get("node", null) as Node3D
		var mon_hit_ok: bool = _apply_ch2_monster_damage(best_ch2_mon, 34.0, "handgun", origin)
		if player != null and player.has_method("add_camera_punch"):
			player.call("add_camera_punch", 0.34 if mon_hit_ok else 0.18)
		if mon_hit_ok:
			if mn_hit != null and is_instance_valid(mn_hit):
				_spawn_bullet_impact_vfx(mn_hit.global_position + Vector3(0.0, 1.35, 0.0), true)
			if mobile_hud != null and mobile_hud.has_method("trigger_handgun_hitmarker"):
				mobile_hud.call("trigger_handgun_hitmarker", bool(best_ch2_mon.get("dead", false)))
		return
	if best_kind == "boss" and is_instance_valid(boss7):
		var boss_hit_ok: bool = boss7.receive_gunshot_hit(origin)
		if player != null and player.has_method("add_camera_punch"):
			player.call("add_camera_punch", 0.36 if boss_hit_ok else 0.18)
		if boss_hit_ok:
			_spawn_bullet_impact_vfx(boss7.global_position + Vector3(0.0, 1.45, 0.0), true)
			if mobile_hud != null and mobile_hud.has_method("trigger_handgun_hitmarker"):
				mobile_hud.call("trigger_handgun_hitmarker", QuestManager.ch7_boss_defeated)
		return
	elif best_kind == "stalker" and not best_stalker.is_empty():
		var sn_hit: Node3D = best_stalker.get("node", null) as Node3D
		if sn_hit != null and is_instance_valid(sn_hit):
			_spawn_bullet_impact_vfx(sn_hit.global_position + Vector3(0.0, 1.25, 0.0), true)
		AudioManager.play_sfx("res://assets/audio/sfx/sfx_axe_boss_impact.ogg", -1.0, 0.06)
		GameManager.trigger_haptic(95, 0.95)
		if player != null and player.has_method("add_camera_punch"):
			player.call("add_camera_punch", 0.32)
		if mobile_hud != null and mobile_hud.has_method("trigger_handgun_hitmarker"):
			mobile_hud.call("trigger_handgun_hitmarker", true)
		_defeat_ch7_stalker(best_stalker)
		GameManager.push_notification("Penunggu Bayangan Tumbang!", "Satu tembakan langsung melumpuhkan bayangan penjaga Altar!", 3.2)
		return

	# Dampak lingkungan (tanah/pohon/dinding) agar tembakan di luar target tetap terasa nyata
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
		if space != null:
			var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + dir * 35.0, 1)
			q.collide_with_areas = false
			q.collide_with_bodies = true
			if player != null:
				q.exclude = [player.get_rid()]
			var res: Dictionary = space.intersect_ray(q)
			if not res.is_empty():
				var hp: Vector3 = res.get("position", origin + dir * 8.0) as Vector3
				var hn: Vector3 = res.get("normal", Vector3.UP) as Vector3
				_spawn_bullet_impact_vfx(hp + hn * 0.04, false)


func _spawn_bullet_impact_vfx(hit_pos: Vector3, is_entity_hit: bool = true) -> void:
	if world_root == null or not is_instance_valid(world_root):
		return
	var fx_root: Node3D = Node3D.new()
	fx_root.name = "BulletImpactVfx"
	fx_root.position = hit_pos
	world_root.add_child(fx_root)

	# Kilatan dampak singkat tanpa bayangan (mobile-friendly)
	var flash: OmniLight3D = OmniLight3D.new()
	flash.light_color = Color(1.0, 0.68, 0.28) if is_entity_hit else Color(0.95, 0.86, 0.68)
	flash.light_energy = 4.2 if is_entity_hit else 1.8
	flash.omni_range = 4.8 if is_entity_hit else 2.6
	flash.shadow_enabled = false
	fx_root.add_child(flash)

	# Pastikan mesh & material percikan dampak ter-cache sekali (zero allocation per tembakan)
	if _impact_spark_mesh_entity == null:
		_impact_spark_mesh_entity = BoxMesh.new()
		_impact_spark_mesh_entity.size = Vector3(0.042, 0.042, 0.042)
		var smat_e: StandardMaterial3D = StandardMaterial3D.new()
		smat_e.albedo_color = Color(1.0, 0.78, 0.36)
		smat_e.emission_enabled = true
		smat_e.emission = Color(1.0, 0.56, 0.18)
		smat_e.emission_energy_multiplier = 2.6
		_impact_spark_mesh_entity.material = smat_e
	if _impact_spark_mesh_env == null:
		_impact_spark_mesh_env = BoxMesh.new()
		_impact_spark_mesh_env.size = Vector3(0.032, 0.032, 0.032)
		var smat_w: StandardMaterial3D = StandardMaterial3D.new()
		smat_w.albedo_color = Color(0.76, 0.70, 0.60)
		smat_w.roughness = 0.92
		_impact_spark_mesh_env.material = smat_w
	if _impact_mist_mesh == null:
		_impact_mist_mesh = BoxMesh.new()
		_impact_mist_mesh.size = Vector3(0.14, 0.14, 0.14)
		var mmat_c: StandardMaterial3D = StandardMaterial3D.new()
		mmat_c.albedo_color = Color(0.14, 0.10, 0.12, 0.78)
		mmat_c.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mmat_c.roughness = 1.0
		_impact_mist_mesh.material = mmat_c

	# Percikan api/debu dampak peluru
	var low_fx: bool = GameManager.gfx_low_fx
	var sparks: CPUParticles3D = CPUParticles3D.new()
	sparks.one_shot = true
	sparks.explosiveness = 0.95
	sparks.amount = (10 if low_fx else 16) if is_entity_hit else (6 if low_fx else 9)
	sparks.lifetime = 0.34 if is_entity_hit else 0.24
	sparks.spread = 64.0
	sparks.initial_velocity_min = 2.2 if is_entity_hit else 1.4
	sparks.initial_velocity_max = 5.6 if is_entity_hit else 3.4
	sparks.gravity = Vector3(0.0, -7.8, 0.0)
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.mesh = _impact_spark_mesh_entity if is_entity_hit else _impact_spark_mesh_env
	fx_root.add_child(sparks)
	sparks.emitting = true

	# Kepulan kabut gelap singkat saat mengenai entitas (hemat overdraw di mode Hemat)
	if is_entity_hit and not low_fx:
		var mist: CPUParticles3D = CPUParticles3D.new()
		mist.one_shot = true
		mist.explosiveness = 0.88
		mist.amount = 8
		mist.lifetime = 0.44
		mist.spread = 85.0
		mist.initial_velocity_min = 0.8
		mist.initial_velocity_max = 2.4
		mist.gravity = Vector3(0.0, 0.6, 0.0)
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mist.mesh = _impact_mist_mesh
		fx_root.add_child(mist)
		mist.emitting = true

	var tw: Tween = fx_root.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.14)
	tw.tween_interval(0.32)
	tw.tween_callback(fx_root.queue_free)


func _on_ch7_stalker_attacked(stalker_index: int) -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB or _ch7_refs.is_empty() or player == null:
		return
	if not _ch7_refs.has("stalkers") or not (_ch7_refs["stalkers"] is Array):
		return
	var stalkers: Array = _ch7_refs["stalkers"]
	if stalker_index < 0 or stalker_index >= stalkers.size():
		return
	if not (stalkers[stalker_index] is Dictionary):
		return
	var d: Dictionary = stalkers[stalker_index] as Dictionary
	if bool(d.get("dead", false)) or float(d.get("hit_cd", 0.0)) > 0.0:
		return
	var sn: Node3D = d.get("node", null) as Node3D
	if sn == null or not is_instance_valid(sn):
		return
	var wid_s: String = player.get_active_melee_weapon()
	d["hit_cd"] = 0.30 if wid_s == "belati_karat" else (0.32 if wid_s == "golok" else (0.50 if wid_s == "kayu_sakti" else 0.45))
	d["hit_react"] = 0.36 if wid_s == "belati_karat" else (0.38 if wid_s == "golok" else (0.32 if wid_s == "kayu_sakti" else 0.48))
	# Urutan damage dasar: Kapak (24) > Golok (14) > Belati Karat (10.5 + Racun Tinggi) > Kayu Sakti (6)
	var melee_dmg: float = 6.0 if wid_s == "kayu_sakti" else (10.5 if wid_s == "belati_karat" else (14.0 if wid_s == "golok" else 24.0))
	var new_hp: float = maxf(0.0, float(d.get("hp", 45.0)) - melee_dmg)
	d["hp"] = new_hp
	if wid_s == "belati_karat" and new_hp > 0.0:
		d["poison_timer"] = 6.0
		d["poison_dps"] = 4.5
	var away: Vector3 = Vector3(sn.global_position.x - player.global_position.x, 0.0, sn.global_position.z - player.global_position.z)
	if away.length_squared() < 0.001:
		away = Vector3(0.0, 0.0, -1.0)
	away = away.normalized()
	var nx: float = sn.global_position.x + away.x * 0.85
	var nz: float = sn.global_position.z + away.z * 0.85
	sn.global_position = Vector3(nx, TerrainBuilder.height_at(nx, nz, false), nz)
	AudioManager.play_sfx("res://assets/audio/sfx/sfx_axe_boss_impact.ogg", -1.5, 0.08)
	AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -3.0, 0.08)
	GameManager.trigger_haptic(55, 0.85)
	GameManager.horror_pulse.emit(0.45)
	var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
	if sa != null and is_instance_valid(sa):
		d["anim_name"] = "reaction_hit"
		WorldBuilder.play_npc_animation(sa, "reaction_hit")
	if new_hp <= 0.0:
		_defeat_ch7_stalker(d)
		GameManager.push_notification("Penunggu Bayangan Tumbang!", "Satu bayangan penjaga Altar berhasil dipukul mundur!", 3.2)


func _defeat_ch7_stalker(d: Dictionary) -> void:
	d["dead"] = true
	d["hp"] = 0.0
	var hp_root: Node3D = d.get("hp_bar_root", null) as Node3D
	if hp_root != null and is_instance_valid(hp_root):
		hp_root.visible = false
	var hit_int: Interactable = d.get("hit_interact", null) as Interactable
	if hit_int != null and is_instance_valid(hit_int):
		hit_int.visible = false
		hit_int.collision_layer = 0
	var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
	if sa != null and is_instance_valid(sa):
		var chosen_d: String = ""
		for an: String in sa.get_animation_list():
			if an.to_lower().contains("death"):
				chosen_d = an
				break
		if not chosen_d.is_empty():
			var ar: Animation = sa.get_animation(chosen_d)
			if ar != null:
				ar.loop_mode = Animation.LOOP_NONE
			d["anim_name"] = chosen_d
			sa.speed_scale = 1.0
			sa.play(chosen_d, 0.12)


func _attach_ch2_cs_rim_light(target: Node3D, col: Color, energy: float) -> void:
	if is_instance_valid(_ch2_cs_target_light):
		_ch2_cs_target_light.queue_free()
	var rl: OmniLight3D = OmniLight3D.new()
	rl.name = "Ch2CutsceneRimLight"
	rl.position = Vector3(0.0, 1.75, 1.15)
	rl.light_color = col
	rl.light_energy = energy
	rl.omni_range = 6.5
	rl.shadow_enabled = false
	target.add_child(rl)
	_ch2_cs_target_light = rl


func _build_ch2_combat_monster(mon_id: String, display_name: String, spawn_pos: Vector3, scale_mult: float, max_hp: float, speed_patrol: float, speed_chase: float, atk_dmg: float, is_miniboss: bool, biome_zone: int, custom_glb: String, gore_tex: String) -> Dictionary:
	if world_root == null or not is_instance_valid(world_root):
		return {}
	var holder: Node3D = Node3D.new()
	holder.name = "Ch2Monster_" + mon_id
	holder.position = spawn_pos
	world_root.add_child(holder)
	var m_res: Dictionary = WorldBuilder.spawn_creepy_monster(holder, "Model_" + mon_id, Vector3.ZERO, PI, "mutant_idle", scale_mult, custom_glb, gore_tex)

	var hit_int: Interactable = Interactable.new()
	hit_int.name = "Ch2MonsterHit_" + mon_id
	hit_int.prompt_label = "Serang %s" % display_name
	hit_int.action_id = "ch2_attack_monster_" + mon_id
	hit_int.interact_context = "chop"
	hit_int.one_shot = false
	hit_int.disappear_on_use = false
	hit_int.interact_radius = 3.55
	hit_int.position = Vector3(0.0, 1.35, 0.0)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.95 if is_miniboss else 0.88
	cap.height = 2.65 if is_miniboss else 2.45
	cs.shape = cap
	hit_int.add_child(cs)
	holder.add_child(hit_int)

	var entry: Dictionary = {
		"id": mon_id,
		"name": display_name,
		"node": holder,
		"anim": m_res.get("anim", null),
		"anim_name": "mutant_idle",
		"hit_interact": hit_int,
		"hp_bar_root": null,
		"hp_fill_pivot": null,
		"hp_fill_mat": null,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed_patrol": speed_patrol,
		"speed_chase": speed_chase,
		"atk_dmg": atk_dmg,
		"is_miniboss": is_miniboss,
		"biome_zone": biome_zone,
		"dodge_cd": 0.0,
		"home": spawn_pos,
		"target": spawn_pos,
		"wait": 0.4,
		"hit_cd": 0.0,
		"hit_react": 0.0,
		"attack_cd": 1.2,
		"poison_timer": 0.0,
		"poison_dps": 4.5,
		"dead": false,
		"force_aggro": not is_miniboss,
	}
	_ch2_monsters.append(entry)
	return entry


func _spawn_ch2_biome_miniboss(zone_i: int) -> void:
	if zone_i < 1 or zone_i > 3:
		return
	if bool(QuestManager.ch2_miniboss_defeated.get(str(zone_i), false)):
		return
	var mb_name: String = "Penunggu Akar Berdarah"
	var mz: float = 36.0
	var mx_off: float = 5.5
	var max_hp: float = 150.0
	var sc: float = 0.96
	var sp_p: float = 2.3
	var sp_c: float = 4.0
	var dmg: float = 22.0
	if zone_i == 2:
		mb_name = "Penunggu Bangkai Rawa"
		mz = 28.0
		mx_off = -6.0
		max_hp = 155.0
		sc = 0.95
		sp_p = 2.2
		sp_c = 3.9
		dmg = 22.0
	elif zone_i == 3:
		mb_name = "Penunggu Jagal Rimba"
		mz = 30.0
		mx_off = 6.5
		max_hp = 170.0
		sc = 0.98
		sp_p = 2.4
		sp_c = 4.15
		dmg = 24.0
	var mx: float = TerrainBuilder.ch2_trail_x(mz) + mx_off
	var my: float = TerrainBuilder.height_at(mx, mz, true)
	var custom_glb: String = str(WorldBuilder.CH2_MINIBOSS_MODEL_PATHS.get(zone_i, ""))
	var gore_tex: String = str(WorldBuilder.CH2_MINIBOSS_GORE_TEXTURES.get(zone_i, ""))
	_build_ch2_combat_monster(
		"miniboss_%d" % zone_i,
		mb_name,
		Vector3(mx, my, mz),
		sc,
		max_hp,
		sp_p,
		sp_c,
		dmg,
		true,
		zone_i,
		custom_glb,
		gore_tex
	)


func _has_alive_ch2_miniboss() -> bool:
	for d: Dictionary in _ch2_monsters:
		if bool(d.get("is_miniboss", false)) and not bool(d.get("dead", false)):
			var mn: Node3D = d.get("node", null) as Node3D
			if mn != null and is_instance_valid(mn):
				return true
	return false


func _summon_ch2_dark_fog_monster() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2 or player == null or not is_instance_valid(player):
		return
	if _has_alive_ch2_miniboss():
		return
	var alive_fog: int = 0
	for d: Dictionary in _ch2_monsters:
		if not bool(d.get("is_miniboss", false)) and not bool(d.get("dead", false)):
			alive_fog += 1
	if alive_fog >= 2:
		return
	var fwd: Vector3 = -player.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3(0.0, 0.0, 1.0)
	var side: Vector3 = Vector3.UP.cross(fwd).normalized()
	var flank_sign: float = -1.0 if (randi() % 2 == 0) else 1.0
	var dist_spawn: float = randf_range(13.5, 17.0)
	var raw_pos: Vector3 = player.global_position + fwd * (dist_spawn * 0.72) + side * (flank_sign * dist_spawn * 0.68)
	var sx: float = clampf(raw_pos.x, -24.0, 24.0)
	var sz: float = clampf(raw_pos.z, -52.0, 72.0)
	var sy: float = TerrainBuilder.height_at(sx, sz, true)
	var uid: int = _ch2_next_fog_monster_uid
	_ch2_next_fog_monster_uid += 1
	var entry: Dictionary = _build_ch2_combat_monster(
		"fog_%d" % uid,
		"Pemburu Kabut",
		Vector3(sx, sy, sz),
		0.94,
		85.0,
		2.5,
		4.1,
		16.0,
		false,
		int(GameManager.ch2_zone),
		"",
		""
	)
	if not entry.is_empty():
		AchievementManager.unlock_bestiary("pemburu_kabut")
		AudioManager.play_sfx_3d("res://assets/audio/sfx/ch7_boss_roar.ogg", Vector3(sx, sy + 1.5, sz), -2.5, 42.0)
		AudioManager.play_sfx_3d("res://assets/audio/sfx/ghost_footstep_rush.ogg", Vector3(sx, sy + 1.0, sz), -3.0, 32.0)
		GameManager.push_notification("Sosok Muncul dari Balik Pepohonan!", "Cahaya dan gerakanmu memancing pemburu keluar dari kabut gelap!", 4.2)


func _update_ch2_monsters(delta: float) -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2 or GameManager.state != GameManager.GameState.PLAYING:
		return
	if player == null or not is_instance_valid(player) or _ch2_monsters.is_empty():
		return
	var cam_live: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	for d: Dictionary in _ch2_monsters:
		var mn: Node3D = d.get("node", null) as Node3D
		if mn == null or not is_instance_valid(mn) or bool(d.get("dead", false)):
			continue
		var hp_root: Node3D = d.get("hp_bar_root", null) as Node3D
		if hp_root != null and is_instance_valid(hp_root):
			var dist_bar: float = player.global_position.distance_to(mn.global_position)
			hp_root.visible = (dist_bar <= 24.0)
			if hp_root.visible and cam_live != null:
				var look_t: Vector3 = hp_root.global_position * 2.0 - cam_live.global_position
				look_t.y = hp_root.global_position.y
				if hp_root.global_position.distance_squared_to(look_t) > 0.001:
					hp_root.look_at(look_t, Vector3.UP)
			var fill_p: Node3D = d.get("hp_fill_pivot", null) as Node3D
			if fill_p != null and is_instance_valid(fill_p):
				fill_p.scale.x = maxf(0.001, clampf(float(d.get("hp", 42.0)) / maxf(1.0, float(d.get("max_hp", 42.0))), 0.0, 1.0))
			var fill_m: StandardMaterial3D = d.get("hp_fill_mat", null) as StandardMaterial3D
			if fill_m != null:
				var base_c: Color = Color(0.86, 0.16, 0.12) if bool(d.get("is_miniboss", false)) else Color(0.92, 0.36, 0.14)
				fill_m.albedo_color = Color(1.0, 0.95, 0.78) if float(d.get("hit_react", 0.0)) > 0.20 else (Color(0.32, 0.94, 0.36) if float(d.get("poison_timer", 0.0)) > 0.0 else base_c)
		if _intro_active or _story_cs_active or player.input_locked:
			continue

		var dist_p: float = Vector2(player.global_position.x - mn.global_position.x, player.global_position.z - mn.global_position.z).length()
		# Cutscene cinematic pertama kali bertemu Mini Boss di tiap bioma
		if bool(d.get("is_miniboss", false)) and dist_p <= 20.0:
			var bz: int = int(d.get("biome_zone", 0))
			var bz_key: String = str(bz)
			if bz in [1, 2, 3] and not bool(QuestManager.ch2_miniboss_cs_seen.get(bz_key, false)):
				QuestManager.ch2_miniboss_cs_seen[bz_key] = true
				var best_id: String = "miniboss_jurang" if bz == 1 else ("miniboss_rawa" if bz == 2 else "miniboss_rimba")
				AchievementManager.unlock_bestiary(best_id)
				_ch2_cs_target_monster = mn
				_ch2_cs_target_anim = d.get("anim", null) as AnimationPlayer
				var cs_id: String = "ch2_miniboss_jurang_akar" if bz == 1 else ("ch2_miniboss_rawa_kabut" if bz == 2 else "ch2_miniboss_rimba_pembalak")
				_start_story_cutscene(cs_id)
				return

		# Poison DoT dari Belati Karat Rawa
		var p_tmr: float = float(d.get("poison_timer", 0.0))
		if p_tmr > 0.0:
			p_tmr = maxf(0.0, p_tmr - delta)
			d["poison_timer"] = p_tmr
			var p_hp: float = maxf(0.0, float(d.get("hp", 42.0)) - float(d.get("poison_dps", 4.5)) * delta)
			d["hp"] = p_hp
			if p_hp <= 0.0:
				_defeat_ch2_monster(d)
				continue

		d["hit_cd"] = maxf(0.0, float(d.get("hit_cd", 0.0)) - delta)
		d["dodge_cd"] = maxf(0.0, float(d.get("dodge_cd", 0.0)) - delta)
		var hit_react: float = maxf(0.0, float(d.get("hit_react", 0.0)) - delta)
		d["hit_react"] = hit_react
		if hit_react > 0.0:
			continue
		var atk_cd: float = maxf(0.0, float(d.get("attack_cd", 0.0)) - delta)
		d["attack_cd"] = atk_cd

		var force_aggro: bool = bool(d.get("force_aggro", false))
		var detect_r: float = 28.0 if force_aggro else (19.0 if GameManager.flashlight_on else 12.5)
		var tgt: Vector3 = d.get("target", mn.global_position) as Vector3
		var wait_t: float = float(d.get("wait", 0.0))
		var spd: float = float(d.get("speed_patrol", 2.3))
		var want_anim: String = "mutant_idle"
		if dist_p < detect_r:
			tgt = player.global_position
			d["target"] = tgt
			wait_t = 0.0
			spd = float(d.get("speed_chase", 4.0)) * GameManager.get_enemy_speed_multiplier("ch2_monster")
			want_anim = "run"
		elif wait_t > 0.0:
			wait_t -= delta
			spd = 0.0
			want_anim = "mutant_idle"
		else:
			var d_tgt: float = Vector2(tgt.x - mn.global_position.x, tgt.z - mn.global_position.z).length()
			if d_tgt < 2.2:
				var home_p: Vector3 = d.get("home", mn.global_position) as Vector3
				var ang: float = randf() * TAU
				var rad: float = randf_range(5.0, 11.5)
				var nx_t: float = clampf(home_p.x + cos(ang) * rad, -22.0, 22.0)
				var nz_t: float = clampf(home_p.z + sin(ang) * rad, -45.0, 70.0)
				tgt = Vector3(nx_t, TerrainBuilder.height_at(nx_t, nz_t, true), nz_t)
				d["target"] = tgt
				wait_t = randf_range(0.8, 2.0)
		d["wait"] = wait_t
		if spd > 0.0:
			var dir: Vector3 = tgt - mn.global_position
			dir.y = 0.0
			if dir.length_squared() > 0.04:
				dir = dir.normalized()
				var npx: float = mn.global_position.x + dir.x * spd * delta
				var npz: float = mn.global_position.z + dir.z * spd * delta
				mn.global_position = Vector3(npx, TerrainBuilder.height_at(npx, npz, true), npz)
				mn.look_at(mn.global_position + dir, Vector3.UP)
		if dist_p < 2.05 and atk_cd <= 0.0:
			d["attack_cd"] = 3.2 if bool(d.get("is_miniboss", false)) else 3.8
			want_anim = "attack"
			AudioManager.play_sfx_3d("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", mn.global_position, -2.0, 36.0)
			_trigger_combat_dodge_qte(float(d.get("atk_dmg", 18.0)), "Serangan %s" % str(d.get("name", "Penunggu")), mn.global_position, "ch2", d)
		var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
		if sa != null and is_instance_valid(sa) and str(d.get("anim_name", "")) != want_anim:
			d["anim_name"] = want_anim
			WorldBuilder.play_npc_animation(sa, want_anim)


func _on_ch2_monster_attacked(monster_id: String) -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2 or player == null:
		return
	for d: Dictionary in _ch2_monsters:
		if str(d.get("id", "")) == monster_id:
			if bool(d.get("dead", false)) or float(d.get("hit_cd", 0.0)) > 0.0:
				return
			var wid_s: String = player.get_active_melee_weapon()
			var melee_dmg: float = 6.0 if wid_s == "kayu_sakti" else (10.5 if wid_s == "belati_karat" else (14.0 if wid_s == "golok" else 24.0))
			_apply_ch2_monster_damage(d, melee_dmg, wid_s, player.global_position)
			return


func _on_ch7_boss_dodged_attack() -> void:
	if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
		mobile_hud.show_qte_feedback(false, Loc.t("boss_dodge_main"))


func _compute_ch2_miniboss_dodge_chance(biome_zone: int, weapon_id: String) -> float:
	# Peluang mengelak dipengaruhi jenis mini boss (bioma), kecepatan senjata, dan tingkat kesulitan
	var base_boss: float = 0.10
	if biome_zone == 2:
		base_boss = 0.16
	elif biome_zone == 3:
		base_boss = 0.22
	var weapon_mod: float = 0.0
	match weapon_id:
		"axe":
			weapon_mod = 0.14
		"kayu_sakti":
			weapon_mod = 0.06
		"golok":
			weapon_mod = -0.08
		"belati_karat":
			weapon_mod = -0.12
		"handgun":
			weapon_mod = -0.18
		_:
			weapon_mod = 0.0
	var diff_mod: float = 0.0
	if GameManager.difficulty == GameManager.Difficulty.STORY:
		diff_mod = -0.08
	elif GameManager.difficulty == GameManager.Difficulty.NIGHTMARE:
		diff_mod = 0.10
	return clampf(base_boss + weapon_mod + diff_mod, 0.04, 0.55)


func _perform_ch2_miniboss_dodge(d: Dictionary, from_pos: Vector3) -> void:
	var mn: Node3D = d.get("node", null) as Node3D
	if mn == null or not is_instance_valid(mn):
		return
	d["dodge_cd"] = 3.2
	d["hit_cd"] = 0.25
	d["force_aggro"] = true
	var to_mon: Vector3 = Vector3(mn.global_position.x - from_pos.x, 0.0, mn.global_position.z - from_pos.z)
	if to_mon.length_squared() < 0.001:
		to_mon = Vector3(0.0, 0.0, -1.0)
	to_mon = to_mon.normalized()
	var side: Vector3 = Vector3(-to_mon.z, 0.0, to_mon.x)
	if randf() < 0.5:
		side = -side
	var dash_dir: Vector3 = (side * 0.88 + to_mon * 0.38).normalized()
	var nx: float = clampf(mn.global_position.x + dash_dir.x * 2.2, -24.0, 24.0)
	var nz: float = clampf(mn.global_position.z + dash_dir.z * 2.2, -52.0, 72.0)
	var target_pos: Vector3 = Vector3(nx, TerrainBuilder.height_at(nx, nz, true), nz)
	var tw: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mn, "global_position", target_pos, 0.20)
	var orig_scale: Vector3 = mn.scale
	mn.scale = Vector3(orig_scale.x * 0.86, orig_scale.y * 1.09, orig_scale.z * 1.12)
	tw.tween_property(mn, "scale", orig_scale, 0.24)
	var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
	if sa != null and is_instance_valid(sa):
		d["anim_name"] = "run"
		WorldBuilder.play_npc_animation(sa, "run")
	AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -1.5, 0.12)
	AudioManager.play_sfx("res://assets/audio/sfx/sfx_ch6_darma_growl.ogg", -6.0, 0.10)
	GameManager.trigger_haptic(35, 0.55)
	if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
		mobile_hud.show_qte_feedback(false, Loc.t("boss_dodge_mini"))


func _apply_ch2_monster_damage(d: Dictionary, dmg: float, weapon_id: String, from_pos: Vector3) -> bool:
	if bool(d.get("dead", false)):
		return false
	var mn: Node3D = d.get("node", null) as Node3D
	if mn == null or not is_instance_valid(mn):
		return false
	var is_counter: bool = (Time.get_ticks_msec() < int(d.get("counter_until_ms", 0)))
	if not is_counter and bool(d.get("is_miniboss", false)) and float(d.get("dodge_cd", 0.0)) <= 0.0:
		var dodge_chance: float = _compute_ch2_miniboss_dodge_chance(int(d.get("biome_zone", 1)), weapon_id)
		if randf() < dodge_chance:
			_perform_ch2_miniboss_dodge(d, from_pos)
			return false
	if is_counter:
		d["counter_until_ms"] = 0
		dmg *= 1.45
		if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
			mobile_hud.call("show_qte_feedback", true, Loc.t("qte_counter_hit"))
	d["hit_cd"] = 0.28 if weapon_id == "belati_karat" else (0.30 if weapon_id == "golok" else (0.48 if weapon_id == "kayu_sakti" else 0.42))
	d["hit_react"] = 0.34 if weapon_id == "belati_karat" else (0.36 if weapon_id == "golok" else (0.30 if weapon_id == "kayu_sakti" else 0.46))
	d["force_aggro"] = true
	var new_hp: float = maxf(0.0, float(d.get("hp", 42.0)) - dmg)
	d["hp"] = new_hp
	if weapon_id == "belati_karat" and new_hp > 0.0:
		d["poison_timer"] = 6.0
		d["poison_dps"] = 4.5
	var away: Vector3 = Vector3(mn.global_position.x - from_pos.x, 0.0, mn.global_position.z - from_pos.z)
	away = away.normalized() if away.length_squared() > 0.001 else Vector3(0.0, 0.0, -1.0)
	var nx: float = mn.global_position.x + away.x * 0.95
	var nz: float = mn.global_position.z + away.z * 0.95
	mn.global_position = Vector3(nx, TerrainBuilder.height_at(nx, nz, true), nz)
	AudioManager.play_sfx("res://assets/audio/sfx/sfx_axe_boss_impact.ogg", -1.5, 0.08)
	if weapon_id != "handgun":
		AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -3.0, 0.08)
	GameManager.trigger_haptic(55, 0.85)
	GameManager.horror_pulse.emit(0.45)
	var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
	if sa != null and is_instance_valid(sa):
		d["anim_name"] = "reaction_hit"
		WorldBuilder.play_npc_animation(sa, "reaction_hit")
	if new_hp <= 0.0:
		_defeat_ch2_monster(d)
	return true


func _defeat_ch2_monster(d: Dictionary) -> void:
	d["dead"] = true
	d["hp"] = 0.0
	var hp_root: Node3D = d.get("hp_bar_root", null) as Node3D
	if hp_root != null and is_instance_valid(hp_root):
		hp_root.visible = false
	var hit_int: Interactable = d.get("hit_interact", null) as Interactable
	if hit_int != null and is_instance_valid(hit_int):
		hit_int.visible = false
		hit_int.collision_layer = 0
	var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
	if sa != null and is_instance_valid(sa):
		var chosen_d: String = ""
		for an: String in sa.get_animation_list():
			if an.to_lower().contains("death"):
				chosen_d = an
				break
		if not chosen_d.is_empty():
			var ar: Animation = sa.get_animation(chosen_d)
			if ar != null:
				ar.loop_mode = Animation.LOOP_NONE
			d["anim_name"] = chosen_d
			sa.speed_scale = 1.0
			sa.play(chosen_d, 0.12)
	if bool(d.get("is_miniboss", false)):
		var bz: int = int(d.get("biome_zone", 0))
		if bz in [1, 2, 3]:
			QuestManager.ch2_miniboss_defeated[str(bz)] = true
		GameManager.push_notification("%s Tumbang!" % str(d.get("name", "Penunggu")), "Suasana hutan sedikit mereda... tetap waspada saat melangkah.", 4.2)
	else:
		GameManager.push_notification("Pemburu Kabut Tumbang!", "Sosok dari balik kabut berhasil dipukul mundur.", 3.4)


func _sync_ch7_props() -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB or _ch7_refs.is_empty():
		return
	var lights7: Array = _ch7_refs.get("lantern_lights", []) as Array
	var mats7: Array = _ch7_refs.get("lantern_mats", []) as Array
	for i: int in range(3):
		var lit: bool = QuestManager.ch7_lanterns_lit[i]
		if i < lights7.size() and lights7[i] is OmniLight3D:
			var ol: OmniLight3D = lights7[i] as OmniLight3D
			ol.light_energy = 1.85 if lit else 0.25
			ol.light_color = Color(1.0, 0.76, 0.36) if lit else Color(0.95, 0.55, 0.24)
		if i < mats7.size() and mats7[i] is StandardMaterial3D:
			var lm: StandardMaterial3D = mats7[i] as StandardMaterial3D
			lm.emission = Color(1.0, 0.78, 0.30) if lit else Color(0.45, 0.20, 0.10)
			lm.emission_energy_multiplier = 3.5 if lit else 0.8
	var c_flames7: Array = _ch7_refs.get("cauldron_flames", []) as Array
	if c_flames7.size() >= 2:
		if c_flames7[0] is MeshInstance3D:
			(c_flames7[0] as MeshInstance3D).visible = QuestManager.ch7_cauldron_left_lit
		if c_flames7[1] is MeshInstance3D:
			(c_flames7[1] as MeshInstance3D).visible = QuestManager.ch7_cauldron_right_lit
	var ritual_ready7: bool = QuestManager.is_ch7_ritual_ready()
	var gong_done7: bool = QuestManager.ch7_gong_struck
	var altar_l: OmniLight3D = _ch7_refs.get("altar_light", null) as OmniLight3D
	if is_instance_valid(altar_l):
		if ritual_ready7:
			altar_l.light_energy = 2.5
			altar_l.light_color = Color(1.0, 0.78, 0.34)
		elif gong_done7:
			altar_l.light_energy = 1.65
			altar_l.light_color = Color(1.0, 0.52, 0.24)
		else:
			altar_l.light_energy = 0.85
			altar_l.light_color = Color(0.92, 0.28, 0.18)
	var rune7: StandardMaterial3D = _ch7_refs.get("altar_rune_mat", null) as StandardMaterial3D
	if rune7 != null:
		rune7.emission_energy_multiplier = 3.2 if ritual_ready7 else (1.8 if gong_done7 else 0.9)


func _sync_ch1_day_props() -> void:
	if player != null and player.equipment_rig != null:
		player.equipment_rig.set_backpack_worn(_should_bima_wear_backpack())
	_sync_ch3_npcs()
	_sync_ch4_props(false)
	_sync_ch5_props()
	_sync_ch6_props()
	_sync_ch7_props()
	if world_root == null or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV:
		return
	var day: int = GameManager.current_day
	_last_synced_day = day

	var bag_vis: Node3D = world_root.get_node_or_null("BimaBackpackVisual") as Node3D
	if bag_vis != null:
		bag_vis.visible = (day >= 2 or QuestManager.ch1_day1_unpacked)

	var k_axe_vis: Node3D = world_root.get_node_or_null("KitchenAxeVisual") as Node3D
	if k_axe_vis != null:
		k_axe_vis.visible = (not QuestManager.ch1_axe_collected and day == 1)

	var torn_note_vis: Node3D = world_root.get_node_or_null("TornNoteMesh") as Node3D
	if torn_note_vis != null:
		torn_note_vis.visible = QuestManager.ch1_torn_pages_found

	var mud_group: Node3D = _day2_mud_group if is_instance_valid(_day2_mud_group) else world_root.get_node_or_null("Day2MudPrints") as Node3D
	if mud_group != null:
		mud_group.visible = (day >= 2)

	var d3_twigs: Node3D = world_root.get_node_or_null("Ch1Day3TwigSign") as Node3D
	if d3_twigs != null:
		d3_twigs.visible = (day >= 3)
	var d4_off: Node3D = world_root.get_node_or_null("Ch1Day4Offerings") as Node3D
	if d4_off != null:
		d4_off.visible = (day >= 4)
	var d6_halte: Node3D = world_root.get_node_or_null("Ch1Day6HalteProp") as Node3D
	if d6_halte != null:
		d6_halte.visible = (day >= 6)
	var d6_sc: Node3D = world_root.get_node_or_null("Day6ForestShortcutGroup") as Node3D
	if d6_sc != null:
		d6_sc.visible = (day >= 6)
		for sc_c: Node in d6_sc.get_children():
			if sc_c is Interactable:
				var sc_it: Interactable = sc_c as Interactable
				sc_it.visible = (day >= 6)
				sc_it.collision_layer = 4 if day >= 6 else 0
	var gate_broken_d7: bool = (day >= 7 and QuestManager.ch1_day3_radio_done)
	var d7_gate: Node3D = world_root.get_node_or_null("Ch1Day7GateScratch") as Node3D
	if d7_gate != null:
		d7_gate.visible = gate_broken_d7
	for gp_name: String in ["GatePadlockPlate", "GatePadlockBody"]:
		var gp_n: Node3D = world_root.get_node_or_null(gp_name) as Node3D
		if gp_n != null:
			gp_n.visible = not gate_broken_d7

	var plog_group: Node3D = _day2_plog_group if is_instance_valid(_day2_plog_group) else world_root.get_node_or_null("Day2PatrolLogs") as Node3D
	if plog_group != null:
		plog_group.visible = (day >= 2)
		for c: Node in plog_group.get_children():
			if c is Interactable:
				var it: Interactable = c as Interactable
				var active_log: bool = (day >= 2 and not it.used)
				it.visible = active_log
				it.collision_layer = 4 if active_log else 0

	var elog_group: Node3D = _ch1_extra_log_group if is_instance_valid(_ch1_extra_log_group) else world_root.get_node_or_null("Ch1ExtraStormLogs") as Node3D
	if elog_group != null:
		elog_group.visible = (day >= 3)
		var el_idx: int = 0
		for c: Node in elog_group.get_children():
			if c is Interactable:
				var it_e: Interactable = c as Interactable
				var req_day: int = 3 if el_idx < 3 else 4
				var active_e: bool = (day == req_day and not it_e.used and el_idx < QuestManager.ch1_extra_logs_cleared.size() and not QuestManager.ch1_extra_logs_cleared[el_idx])
				it_e.visible = active_e
				it_e.collision_layer = 4 if active_e else 0
				el_idx += 1

	_ensure_ch1_log_fallback(day)

	var fg_group: Node3D = _ch1_forage_group if is_instance_valid(_ch1_forage_group) else world_root.get_node_or_null("Ch1ForageGroup") as Node3D
	if fg_group != null:
		fg_group.visible = (day >= 3)
		var fg_idx: int = 0
		for c: Node in fg_group.get_children():
			if c is Interactable:
				var it_f: Interactable = c as Interactable
				var keep_for_cs: bool = (_story_cs_active and _story_cs_id.begins_with("first_item_") and it_f == _cs_deferred_hide_item)
				var active_f: bool = (day == 3 and not it_f.used and fg_idx < QuestManager.ch1_forage_collected.size() and not QuestManager.ch1_forage_collected[fg_idx])
				it_f.visible = active_f or keep_for_cs
				it_f.collision_layer = 4 if active_f else 0
				fg_idx += 1

	var rb_group: Node3D = _day3_road_group if is_instance_valid(_day3_road_group) else world_root.get_node_or_null("Day3RoadBlock") as Node3D
	if rb_group != null:
		rb_group.visible = (day >= 6)
		for c: Node in rb_group.get_children():
			if c is Node3D:
				(c as Node3D).visible = (day >= 6)
			if c is Interactable:
				var it: Interactable = c as Interactable
				it.collision_layer = 4 if (day >= 6) else 0
			elif c is StaticBody3D:
				(c as StaticBody3D).collision_layer = 1 if (day >= 6) else 0

	# Pak Hendra HANYA muncul saat bermain Hari 1 sebelum selesai briefing (tersembunyi di Main Menu & pergi selamanya setelah briefing selesai)
	if not _ch1_hendra.is_empty():
		var h_node: Node3D = _ch1_hendra.get("node", null) as Node3D
		var h_int: Interactable = _ch1_hendra.get("interact", null) as Interactable
		var in_hendra_cs: bool = (_story_cs_active and _story_cs_id == "ch1_hendra_welcome")
		var show_hendra: bool = (GameManager.state != GameManager.GameState.MAIN_MENU and day == 1 and (not QuestManager.ch1_hendra_briefed or in_hendra_cs))
		if is_instance_valid(h_node):
			h_node.visible = show_hendra
		if is_instance_valid(h_int):
			h_int.collision_layer = 4 if (show_hendra and not QuestManager.ch1_hendra_briefed) else 0
			h_int.prompt_label = "Bicara dengan Pak Hendra (Briefing Hari 1)"

	# Detail sabotase genset (kabel putus & bekas cakaran) aktif pada Hari 6
	if is_instance_valid(_genset_obj):
		var sab_node: Node = _genset_obj.find_child("SabotageDetails", true, false)
		if sab_node is Node3D:
			(sab_node as Node3D).visible = QuestManager.is_genset_sabotaged()

	# Jeriken bensin di gudang samping kanan hilang rapi begitu sudah diambil (tanpa melayang!)
	if is_instance_valid(_fuel_obj):
		var show_fuel: bool = not QuestManager.ch1_fuel_collected
		_fuel_obj.visible = show_fuel
		_fuel_obj.collision_layer = 4 if show_fuel else 0

	# Cakaran patok batas HANYA muncul setelah event pemicu Hari 2 aktif
	var show_claws: bool = QuestManager.is_patok_claw_event_active()
	for claw_grp: Node3D in _patok_claw_groups:
		if is_instance_valid(claw_grp):
			claw_grp.visible = show_claws


func _on_day_or_time_changed(day: int, _hour: float) -> void:
	if day != _last_synced_day:
		_sync_ch1_day_props()


func _apply_graphics_settings() -> void:
	GameManager.apply_runtime_graphics()
	_sky_update_accum = 1.0
	_atmo_update_accum = 1.0
	_last_sun_dir = Vector3.ZERO
	_last_night_render_opt = -1
	var is_mob_os: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var is_high_gfx: bool = GameManager.gfx_shadows_enabled and not GameManager.gfx_low_fx and not GameManager.quality_low
	var use_smooth_shadow: bool = GameManager.gfx_shadows_enabled and not GameManager.gfx_low_fx
	# Manfaatkan headroom GPU dari render 720p/640p untuk bayangan 2048px + PCF soft + 2-split blend agar tidak patah-patah
	var dir_shadow_res: int = 2048 if use_smooth_shadow else 1024
	RenderingServer.directional_shadow_atlas_set_size(dir_shadow_res, true)
	var is_android_vk: bool = is_mob_os and GameManager.is_active_vulkan_renderer()
	if not use_smooth_shadow:
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
		RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
	elif is_android_vk:
		# Android Vulkan Tinggi: 2048px + 2-split blend + PCF SOFT_MEDIUM (halus & tetap 60 FPS tanpa 37-tap SOFT_HIGH)
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if is_high_gfx else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
		RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	elif is_high_gfx:
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
		RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	else:
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	var vp_gfx: Viewport = get_viewport()
	if vp_gfx != null:
		vp_gfx.positional_shadow_atlas_size = (2048 if (is_android_vk and is_high_gfx) else 1024) if use_smooth_shadow else 256
	if world_env != null and world_env.environment != null:
		# Godot #98531: multi-pass HDR glow di Vulkan mobile Android menurunkan FPS; andalkan AgX + LUT 1D + Debanding
		world_env.environment.glow_enabled = (not GameManager.gfx_low_fx) and (not is_android_vk)
	if _post_fx_layer != null and is_instance_valid(_post_fx_layer):
		# Android Vulkan memakai vulkan_lens_overlay.gdshader (alpha-blended zero-copy, tanpa hint_screen_texture)
		_post_fx_layer.visible = not GameManager.gfx_low_fx
		if _post_fx_mat != null:
			var sharp_v: float = 0.0 if GameManager.is_active_vulkan_renderer() else (0.28 if is_high_gfx else 0.22)
			_post_fx_mat.set_shader_parameter("sharpen_strength", sharp_v)
	if sun_light != null and is_instance_valid(sun_light):
		sun_light.shadow_enabled = GameManager.gfx_shadows_enabled
		sun_light.shadow_bias = 0.024 if is_high_gfx else 0.028
		sun_light.shadow_normal_bias = 1.25 if is_high_gfx else 1.40
		sun_light.shadow_blur = (1.85 if is_android_vk else 2.20) if is_high_gfx else 1.85
		sun_light.directional_shadow_fade_start = 0.82 if is_android_vk else 0.80
		sun_light.directional_shadow_split_1 = 0.24 if (is_android_vk and is_high_gfx) else 0.20
		sun_light.directional_shadow_blend_splits = use_smooth_shadow
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if use_smooth_shadow else DirectionalLight3D.SHADOW_ORTHOGONAL
		sun_light.directional_shadow_max_distance = 28.0 if GameManager.gfx_low_fx else (34.0 if GameManager.quality_low else ((58.0 if is_android_vk else 44.0) if is_mob_os else 64.0))
	if player != null and is_instance_valid(player):
		if player.flashlight != null:
			var is_mob_fl: bool = OS.has_feature("android") or OS.has_feature("mobile")
			# Khusus Vulkan Tinggi: aktifkan bayangan dinamis senter real-time untuk atmosfer horor malam & indoor
			var fl_shadow_on: bool = GameManager.gfx_shadows_enabled and not GameManager.quality_low and (not is_mob_fl or is_android_vk)
			player.flashlight.shadow_enabled = fl_shadow_on
			if fl_shadow_on and is_android_vk:
				player.flashlight.shadow_bias = 0.03
				player.flashlight.shadow_blur = 1.60
	if _rain_particles != null and is_instance_valid(_rain_particles):
		var is_mob_rp: bool = OS.has_feature("android") or OS.has_feature("mobile")
		var want_rain_amt: int = 72 if GameManager.gfx_low_fx else (120 if GameManager.quality_low else ((240 if is_android_vk else 150) if is_mob_rp else 340))
		if _rain_particles.amount != want_rain_amt:
			_rain_particles.amount = want_rain_amt
	if world_root != null:
		var t_mi: MeshInstance3D = world_root.get_node_or_null("TerrainMesh") as MeshInstance3D
		if t_mi != null and t_mi.material_override is ShaderMaterial:
			var t_mat: ShaderMaterial = t_mi.material_override as ShaderMaterial
			var want_t_shader: Shader = ResourceLoader.load("res://shaders/terrain_blend_low.gdshader" if GameManager.gfx_low_fx else "res://shaders/terrain_blend.gdshader") as Shader
			if want_t_shader != null and t_mat.shader != want_t_shader:
				t_mat.shader = want_t_shader
			t_mat.set_shader_parameter("low_quality", GameManager.gfx_low_fx)
			t_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if GameManager.gfx_low_fx else 0.42)
	if forest_spawner != null and forest_spawner.has_method("apply_graphics_settings"):
		forest_spawner.call("apply_graphics_settings")


func _spawn_ch2_red_eyes(origin: Vector3, fwd: Vector3) -> void:
	_clear_ch2_red_eyes()
	if world_root == null:
		return
	_ch2_red_eyes_root = Node3D.new()
	_ch2_red_eyes_root.name = "Ch2DarkFogRedEyes"
	world_root.add_child(_ch2_red_eyes_root)

	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.08, 0.04)
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.disable_fog = false
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.05, 0.02)
	eye_mat.emission_energy_multiplier = 5.2

	var eye_mesh: SphereMesh = SphereMesh.new()
	eye_mesh.radius = 0.058
	eye_mesh.height = 0.082
	eye_mesh.radial_segments = 8
	eye_mesh.rings = 4

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202666
	var base_yaw: float = atan2(fwd.x, fwd.z)
	for i: int in range(20):
		var ang: float = base_yaw + rng.randf_range(-1.45, 1.45)
		var dist: float = rng.randf_range(5.5, 16.5)
		var ex: float = origin.x + sin(ang) * dist
		var ez: float = origin.z + cos(ang) * dist
		var ey: float = TerrainBuilder.height_at(ex, ez, true) + rng.randf_range(1.15, 2.85)
		var pair: Node3D = Node3D.new()
		pair.name = "RedEyePair_%d" % i
		pair.position = Vector3(ex, ey, ez)
		pair.scale.y = 0.01
		pair.set_meta("base_pos", Vector3(ex, ey, ez))
		pair.set_meta("blink_phase", rng.randf_range(0.0, 6.0))
		pair.set_meta("blink_period", rng.randf_range(2.8, 5.8))
		pair.set_meta("peek_delay", rng.randf_range(0.2, 4.2))
		pair.set_meta("drift_amp", rng.randf_range(0.08, 0.24))
		_ch2_red_eyes_root.add_child(pair)
		pair.look_at(origin + Vector3(0.0, 1.5, 0.0), Vector3.UP)
		for sx: float in [-0.088, 0.088]:
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = eye_mesh
			mi.material_override = eye_mat
			mi.position = Vector3(sx, 0.0, 0.0)
			pair.add_child(mi)


func _clear_ch2_red_eyes() -> void:
	if _ch2_red_eyes_root != null and is_instance_valid(_ch2_red_eyes_root):
		_ch2_red_eyes_root.queue_free()
	_ch2_red_eyes_root = null


func _spawn_day2_darma_apparition(pos: Vector3, look_target: Vector3) -> void:
	_clear_day2_darma_apparition()
	if world_root == null or not ResourceLoader.exists("res://assets/models/npcs/npc_pak_darma.glb"):
		return
	var packed: PackedScene = ResourceLoader.load("res://assets/models/npcs/npc_pak_darma.glb") as PackedScene
	if packed == null:
		return
	_cs_ghost_darma = packed.instantiate() as Node3D
	if _cs_ghost_darma == null:
		return
	_cs_ghost_darma.name = "Day2DarmaApparition"
	_cs_ghost_darma.position = pos
	_cs_ghost_darma.rotation.y = atan2(look_target.x - pos.x, look_target.z - pos.z)
	_cs_ghost_darma.visible = false
	world_root.add_child(_cs_ghost_darma)
	var ap: AnimationPlayer = WorldBuilder._find_animation_player(_cs_ghost_darma)
	if ap != null:
		WorldBuilder.play_npc_animation(ap, "idle")
	var stack: Array[Node] = [_cs_ghost_darma]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.mesh != null:
				for s_i: int in range(mi.mesh.get_surface_count()):
					var mat: Material = mi.get_active_material(s_i)
					if mat is BaseMaterial3D:
						var dup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
						dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
						var col: Color = dup.albedo_color
						dup.albedo_color = Color(col.r * 0.85, col.g * 0.90, col.b * 0.98, 0.0)
						mi.set_surface_override_material(s_i, dup)
						_cs_ghost_darma_mats.append(dup)
		for child: Node in cur.get_children():
			stack.append(child)


func _set_day2_darma_alpha(alpha: float) -> void:
	if _cs_ghost_darma == null or not is_instance_valid(_cs_ghost_darma):
		return
	var clamped_a: float = clampf(alpha, 0.0, 1.0)
	_cs_ghost_darma.visible = (clamped_a > 0.005)
	for mat: BaseMaterial3D in _cs_ghost_darma_mats:
		if is_instance_valid(mat):
			var c: Color = mat.albedo_color
			c.a = clamped_a
			mat.albedo_color = c


func _clear_day2_darma_apparition() -> void:
	if _cs_ghost_darma != null and is_instance_valid(_cs_ghost_darma):
		_cs_ghost_darma.queue_free()
	_cs_ghost_darma = null
	_cs_ghost_darma_mats.clear()


func _prewarm_gles3_shaders() -> void:
	if _gles3_prewarmed or not is_inside_tree():
		return
	_gles3_prewarmed = true
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null or not is_instance_valid(cam):
		cam = menu_camera
	if cam == null or not is_instance_valid(cam):
		return

	# Kompilasi dini varian shader GLES3 yang sebelumnya memicu lonjakan 144-148 ms saat pertama masuk layar:
	# 1) Triplanar + Normal PBR props, 2) MultiMesh Alpha-Scissor (ilalang Bab 3), 3) GPUParticles3D hujan + Spot/Omni light.
	var stage: Node3D = Node3D.new()
	stage.name = "Gles3ShaderPrewarmStage"
	stage.position = Vector3(0.0, 0.0, -2.2)
	cam.add_child(stage)

	var spot: SpotLight3D = SpotLight3D.new()
	spot.position = Vector3(0.0, 0.2, 1.2)
	spot.light_energy = 0.02
	spot.spot_range = 6.0
	spot.spot_angle = 35.0
	spot.shadow_enabled = false
	stage.add_child(spot)

	var omni: OmniLight3D = OmniLight3D.new()
	omni.position = Vector3(0.25, 0.15, 0.5)
	omni.light_energy = 0.02
	omni.omni_range = 5.0
	omni.shadow_enabled = false
	stage.add_child(omni)

	# 1) Triplanar + Normal PBR material (dipakai seluruh props_ch* GLB)
	var pbr_mi: MeshInstance3D = MeshInstance3D.new()
	var pbr_box: BoxMesh = BoxMesh.new()
	pbr_box.size = Vector3(0.02, 0.02, 0.02)
	pbr_mi.mesh = pbr_box
	pbr_mi.position = Vector3(-0.08, -0.08, 0.0)
	pbr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pbr_mat: StandardMaterial3D = StandardMaterial3D.new()
	pbr_mat.uv1_triplanar = true
	pbr_mat.uv1_world_triplanar = false
	pbr_mat.roughness = 0.85
	if ResourceLoader.exists("res://assets/textures/pbr_props/prop_weathered_teak.png"):
		pbr_mat.albedo_texture = ResourceLoader.load("res://assets/textures/pbr_props/prop_weathered_teak.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/pbr_props/prop_weathered_teak_normal.png"):
		pbr_mat.normal_enabled = true
		pbr_mat.normal_texture = ResourceLoader.load("res://assets/textures/pbr_props/prop_weathered_teak_normal.png") as Texture2D
	pbr_mi.material_override = pbr_mat
	stage.add_child(pbr_mi)

	# 2) MultiMesh + TRANSPARENCY_ALPHA_SCISSOR + CULL_DISABLED (ilalang Bab 3)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var mq: QuadMesh = QuadMesh.new()
	mq.size = Vector2(0.02, 0.02)
	mm.mesh = mq
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis.IDENTITY, Vector3(0.08, -0.08, 0.0)))
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var weed_mat: StandardMaterial3D = StandardMaterial3D.new()
	weed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/jungle_leaf_alpha.png"):
		weed_mat.albedo_texture = ResourceLoader.load("res://assets/textures/jungle_leaf_alpha.png") as Texture2D
		weed_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		weed_mat.alpha_scissor_threshold = 0.35
	mmi.material_override = weed_mat
	stage.add_child(mmi)

	# 3) GPUParticles3D hujan (ParticleProcessMaterial + BILLBOARD_FIXED_Y + TRANSPARENCY_ALPHA)
	var rain_pw: GPUParticles3D = GPUParticles3D.new()
	rain_pw.amount = 2
	rain_pw.lifetime = 0.25
	rain_pw.emitting = true
	rain_pw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	rpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rpm.emission_box_extents = Vector3(0.02, 0.02, 0.02)
	rpm.gravity = Vector3(0.0, -5.0, 0.0)
	rain_pw.process_material = rpm
	var rqm: QuadMesh = QuadMesh.new()
	rqm.size = Vector2(0.01, 0.02)
	if ResourceLoader.exists("res://shaders/rain_streak.gdshader"):
		var rsh: ShaderMaterial = ShaderMaterial.new()
		rsh.shader = ResourceLoader.load("res://shaders/rain_streak.gdshader") as Shader
		rsh.set_shader_parameter("rain_color", Color(0.74, 0.84, 0.96, 0.05))
		rqm.material = rsh
	else:
		var rmat: StandardMaterial3D = StandardMaterial3D.new()
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.albedo_color = Color(0.70, 0.80, 0.92, 0.05)
		rmat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		rqm.material = rmat
	rain_pw.draw_pass_1 = rqm
	stage.add_child(rain_pw)

	# 3b) Pre-warm rain_puddle.gdshader (cegah hitch kompilasi 140ms saat hujan malam pertama aktif)
	if ResourceLoader.exists("res://shaders/rain_puddle.gdshader"):
		var pud_pw: MeshInstance3D = MeshInstance3D.new()
		var pud_q: QuadMesh = QuadMesh.new()
		pud_q.size = Vector2(0.02, 0.02)
		pud_pw.mesh = pud_q
		pud_pw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pud_sm: ShaderMaterial = ShaderMaterial.new()
		pud_sm.shader = ResourceLoader.load("res://shaders/rain_puddle.gdshader") as Shader
		pud_sm.set_shader_parameter("wetness", 0.5)
		pud_sm.set_shader_parameter("rain_strength", 0.5)
		pud_pw.material_override = pud_sm
		stage.add_child(pud_pw)

	# 4) Emissive + Alpha-Blended impact FX shaders (cegah stutter tembakan/tebasan pertama)
	var imp_em_mi: MeshInstance3D = MeshInstance3D.new()
	var imp_box: BoxMesh = BoxMesh.new()
	imp_box.size = Vector3(0.015, 0.015, 0.015)
	imp_em_mi.mesh = imp_box
	imp_em_mi.position = Vector3(-0.04, 0.06, 0.0)
	imp_em_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var imp_em_mat: StandardMaterial3D = StandardMaterial3D.new()
	imp_em_mat.albedo_color = Color(1.0, 0.78, 0.36)
	imp_em_mat.emission_enabled = true
	imp_em_mat.emission = Color(1.0, 0.56, 0.18)
	imp_em_mat.emission_energy_multiplier = 2.0
	imp_em_mi.material_override = imp_em_mat
	stage.add_child(imp_em_mi)
	var imp_al_mi: MeshInstance3D = MeshInstance3D.new()
	imp_al_mi.mesh = imp_box
	imp_al_mi.position = Vector3(0.04, 0.06, 0.0)
	imp_al_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var imp_al_mat: StandardMaterial3D = StandardMaterial3D.new()
	imp_al_mat.albedo_color = Color(0.14, 0.10, 0.12, 0.15)
	imp_al_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	imp_al_mi.material_override = imp_al_mat
	stage.add_child(imp_al_mi)

	for _f: int in range(3):
		if not is_inside_tree():
			break
		await get_tree().process_frame

	if is_instance_valid(stage):
		stage.queue_free()


func _setup_rain_particles() -> void:
	if _rain_particles != null and is_instance_valid(_rain_particles):
		return
	_rain_particles = GPUParticles3D.new()
	_rain_particles.name = "NightRainParticles"
	var is_mob_rs: bool = OS.has_feature("android") or OS.has_feature("mobile")
	_rain_particles.amount = 72 if GameManager.gfx_low_fx else (120 if GameManager.quality_low else (160 if is_mob_rs else 320))
	_rain_particles.lifetime = 0.72
	_rain_particles.fixed_fps = 30 if is_mob_rs else 0
	_rain_particles.interpolate = not is_mob_rs
	_rain_particles.emitting = false
	_rain_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_particles.visibility_aabb = AABB(Vector3(-12.0, -12.0, -12.0), Vector3(24.0, 20.0, 24.0))
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(7.2, 0.9, 7.2)
	pm.direction = Vector3(0.08, -1.0, 0.04)
	pm.spread = 2.6
	pm.gravity = Vector3(0.0, -24.0, 0.0)
	pm.initial_velocity_min = 18.0
	pm.initial_velocity_max = 25.0
	pm.lifetime_randomness = 0.28
	pm.scale_min = 0.72
	pm.scale_max = 1.32
	_rain_particles.process_material = pm
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.036, 0.92) if is_mob_rs else Vector2(0.032, 0.86)
	if ResourceLoader.exists("res://shaders/rain_streak.gdshader"):
		_rain_mat = ShaderMaterial.new()
		_rain_mat.shader = ResourceLoader.load("res://shaders/rain_streak.gdshader") as Shader
		_rain_mat.set_shader_parameter("rain_color", Color(0.74, 0.84, 0.96, 0.44))
		_rain_mat.set_shader_parameter("lightning_boost", 0.0)
		_rain_mat.set_shader_parameter("wind_slant", 0.08)
		qm.material = _rain_mat
	else:
		var rmat: StandardMaterial3D = StandardMaterial3D.new()
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.albedo_color = Color(0.70, 0.80, 0.92, 0.46)
		rmat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		qm.material = rmat
	_rain_particles.draw_pass_1 = qm
	add_child(_rain_particles)
	# Prewarm audio petir & hujan di cache AudioManager agar nol spike I/O saat petir pertama menyambar (Map 3)
	if AudioManager.has_method("_load_stream"):
		AudioManager._load_stream("res://assets/audio/sfx/sfx_thunder_close.ogg")
		AudioManager._load_stream("res://assets/audio/sfx/sfx_thunder_rumble.ogg")
		AudioManager._load_stream("res://assets/audio/sfx/amb_night_rain.ogg")


func _setup_forest_atmosphere_particles() -> void:
	if _forest_dust_particles != null and is_instance_valid(_forest_dust_particles):
		return
	var is_mob_fa: bool = OS.has_feature("android") or OS.has_feature("mobile")

	# 1) Debu hutan / serbuk sari pagi tipis (bukan glowing/neon, 28 partikel, <0.03ms GPU)
	_forest_dust_particles = GPUParticles3D.new()
	_forest_dust_particles.name = "ForestDustParticles"
	_forest_dust_particles.amount = 28 if is_mob_fa else 42
	_forest_dust_particles.lifetime = 5.5
	_forest_dust_particles.preprocess = 2.0
	_forest_dust_particles.fixed_fps = 30 if is_mob_fa else 0
	_forest_dust_particles.emitting = false
	_forest_dust_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_forest_dust_particles.visibility_aabb = AABB(Vector3(-12.0, -4.0, -12.0), Vector3(24.0, 12.0, 24.0))
	var dpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	dpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	dpm.emission_box_extents = Vector3(8.5, 2.8, 8.5)
	dpm.direction = Vector3(0.4, 0.12, 0.25)
	dpm.spread = 45.0
	dpm.gravity = Vector3(0.0, -0.02, 0.0)
	dpm.initial_velocity_min = 0.08
	dpm.initial_velocity_max = 0.24
	dpm.scale_min = 0.65
	dpm.scale_max = 1.35
	var dgrad: Gradient = Gradient.new()
	dgrad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	dgrad.colors = PackedColorArray([
		Color(0.88, 0.85, 0.76, 0.0),
		Color(0.88, 0.85, 0.76, 0.20),
		Color(0.88, 0.85, 0.76, 0.18),
		Color(0.88, 0.85, 0.76, 0.0),
	])
	var dgt: GradientTexture1D = GradientTexture1D.new()
	dgt.gradient = dgrad
	dpm.color_ramp = dgt
	_forest_dust_particles.process_material = dpm
	var dqm: QuadMesh = QuadMesh.new()
	dqm.size = Vector2(0.032, 0.032)
	var dmat: StandardMaterial3D = StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	dmat.vertex_color_use_as_albedo = true
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dmat.albedo_color = Color(0.90, 0.88, 0.80, 1.0)
	dqm.material = dmat
	_forest_dust_particles.draw_pass_1 = dqm
	add_child(_forest_dust_particles)

	# 2) Daun kering gugur sesekali dari kanopi (12 partikel, <0.02ms GPU)
	_forest_leaf_particles = GPUParticles3D.new()
	_forest_leaf_particles.name = "ForestFallingLeaves"
	_forest_leaf_particles.amount = 12 if is_mob_fa else 18
	_forest_leaf_particles.lifetime = 6.5
	_forest_leaf_particles.preprocess = 2.5
	_forest_leaf_particles.fixed_fps = 30 if is_mob_fa else 0
	_forest_leaf_particles.emitting = false
	_forest_leaf_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_forest_leaf_particles.visibility_aabb = AABB(Vector3(-14.0, -8.0, -14.0), Vector3(28.0, 16.0, 28.0))
	var lpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	lpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	lpm.emission_box_extents = Vector3(9.5, 1.2, 9.5)
	lpm.direction = Vector3(0.55, -0.75, 0.25)
	lpm.spread = 32.0
	lpm.gravity = Vector3(0.08, -0.45, 0.04)
	lpm.initial_velocity_min = 0.25
	lpm.initial_velocity_max = 0.65
	lpm.angular_velocity_min = -45.0
	lpm.angular_velocity_max = 45.0
	lpm.scale_min = 0.70
	lpm.scale_max = 1.25
	var lgrad: Gradient = Gradient.new()
	lgrad.offsets = PackedFloat32Array([0.0, 0.12, 0.85, 1.0])
	lgrad.colors = PackedColorArray([
		Color(0.24, 0.26, 0.14, 0.0),
		Color(0.24, 0.26, 0.14, 0.95),
		Color(0.22, 0.20, 0.12, 0.90),
		Color(0.22, 0.20, 0.12, 0.0),
	])
	var lgt: GradientTexture1D = GradientTexture1D.new()
	lgt.gradient = lgrad
	lpm.color_ramp = lgt
	_forest_leaf_particles.process_material = lpm
	var lqm: QuadMesh = QuadMesh.new()
	lqm.size = Vector2(0.11, 0.14)
	var lmat: StandardMaterial3D = StandardMaterial3D.new()
	lmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	lmat.vertex_color_use_as_albedo = true
	lmat.roughness = 0.98
	lmat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	lmat.albedo_color = Color(0.68, 0.66, 0.56, 1.0)
	if ResourceLoader.exists("res://assets/textures/jungle_leaf_alpha.png"):
		lmat.albedo_texture = ResourceLoader.load("res://assets/textures/jungle_leaf_alpha.png") as Texture2D
		lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		lmat.alpha_scissor_threshold = 0.42
	else:
		lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lqm.material = lmat
	_forest_leaf_particles.draw_pass_1 = lqm
	add_child(_forest_leaf_particles)


func _update_forest_atmosphere_particles(_delta: float, rain_intensity: float) -> void:
	if _forest_dust_particles == null or not is_instance_valid(_forest_dust_particles):
		return
	var allow_fx: bool = (not GameManager.gfx_low_fx) and (rain_intensity < 0.20)
	var is_outdoor_forest: bool = (
		GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1
		or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2
		or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5
	)
	var is_indoors: bool = false
	var focus_pos: Vector3 = Vector3.ZERO
	if player != null and is_instance_valid(player):
		focus_pos = player.global_position
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
			is_indoors = (absf(focus_pos.x) < 4.5 and focus_pos.z > -5.3 and focus_pos.z < 3.9)
	var night_f: float = GameManager.get_night_factor()
	var want_dust: bool = allow_fx and is_outdoor_forest and (not is_indoors) and (night_f < 0.55)
	var want_leaves: bool = allow_fx and is_outdoor_forest and (not is_indoors) and (night_f < 0.75)
	if _forest_dust_particles.emitting != want_dust:
		_forest_dust_particles.emitting = want_dust
	if _forest_leaf_particles != null and is_instance_valid(_forest_leaf_particles):
		if _forest_leaf_particles.emitting != want_leaves:
			_forest_leaf_particles.emitting = want_leaves
		if want_leaves:
			_forest_leaf_particles.global_position = focus_pos + Vector3(0.0, 5.2, 0.0)
	if want_dust:
		_forest_dust_particles.global_position = focus_pos + Vector3(0.0, 2.2, 0.0)


func _update_rain_weather(delta: float, rain_intensity: float) -> void:
	if _rain_particles == null or not is_instance_valid(_rain_particles):
		return
	var should_rain: bool = rain_intensity > 0.03
	if should_rain:
		var want_ratio: float = clampf(rain_intensity, 0.14, 1.0)
		if absf(want_ratio - _last_rain_ratio) >= 0.04:
			_last_rain_ratio = want_ratio
			_rain_particles.amount_ratio = want_ratio
	if should_rain != _rain_active:
		_rain_active = should_rain
		_rain_particles.emitting = should_rain
		if not should_rain:
			_last_rain_amb_db = -999.0
		if should_rain:
			var init_rain_db: float = lerpf(-23.0, -10.5, rain_intensity)
			_last_rain_amb_db = init_rain_db
			AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", init_rain_db)
		elif GameManager.state == GameManager.GameState.PLAYING:
			if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
				var is_n: bool = GameManager.get_night_factor() >= 0.55
				AudioManager.play_ambient("res://assets/audio/sfx/amb_forest_crickets.ogg" if is_n else "res://assets/audio/sfx/amb_forest_day_alive.ogg", -13.5)
			elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2:
				AudioManager.play_ambient("res://assets/audio/sfx/amb_bamboo_wind.ogg", -14.5)
			elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
				AudioManager.play_ambient("res://assets/audio/sfx/amb_canyon_wind.ogg", -11.5)
	if should_rain:
		var anchor_pos: Vector3 = menu_camera.global_position if menu_camera.current else player.global_position
		var in_menu_rain: bool = (GameManager.state == GameManager.GameState.MAIN_MENU) and not (_benchmark_runner != null and _benchmark_runner.active)
		# Anti-hujan-masuk-rumah: Pos Sektor IV (atap x in [-5.6..5.6], z in [-6.3..6.5], gudang x in [4.6..7.8], z in [-3.6..0.2])
		var in_ch1: bool = (not in_menu_rain) and (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1)
		var indoors: bool = in_ch1 and (
			(absf(anchor_pos.x) < 5.6 and anchor_pos.z > -6.3 and anchor_pos.z < 6.5)
			or (anchor_pos.x >= 4.6 and anchor_pos.x <= 7.8 and anchor_pos.z >= -3.6 and anchor_pos.z <= 0.2)
		)
		var emit_pos: Vector3 = anchor_pos + Vector3(0.0, 8.8, 0.0)
		if in_ch1:
			# Jaga agar kotak emisi (±9.5m) TIDAK pernah menembus atap/ruangan Pos Sektor IV
			if indoors:
				# Di dalam rumah / teras beratap: hujan tetap terlihat deras di halaman depan lewat jendela & pintu, nol tetes di dalam!
				emit_pos = Vector3(0.0, anchor_pos.y + 8.5, 16.8)
			else:
				if anchor_pos.z <= -6.3:
					emit_pos.z = minf(anchor_pos.z, -16.4)
				elif anchor_pos.z >= 6.5:
					emit_pos.z = maxf(anchor_pos.z, 16.6)
				elif anchor_pos.x <= -5.6:
					emit_pos.x = minf(anchor_pos.x, -15.6)
				elif anchor_pos.x >= 5.6:
					emit_pos.x = maxf(anchor_pos.x, 15.6)
		_rain_particles.global_position = emit_pos
		if _rain_mat != null:
			var flash_b: float = maxf(_lightning_flash, _menu_lightning_flash if in_menu_rain else 0.0)
			if absf(flash_b - _last_rain_flash) >= 0.02:
				_last_rain_flash = flash_b
				_rain_mat.set_shader_parameter("lightning_boost", flash_b)
		var rain_db: float = lerpf(-24.0, -17.0, rain_intensity) if indoors else lerpf(-23.0, -10.0, rain_intensity)
		if absf(rain_db - _last_rain_amb_db) >= 0.5:
			_last_rain_amb_db = rain_db
			AudioManager.play_ambient("res://assets/audio/sfx/amb_night_rain.ogg", rain_db)
		if not in_menu_rain:
			if rain_intensity >= 0.72:
				_lightning_timer -= delta
			else:
				_lightning_timer = maxf(_lightning_timer, 4.0)
			if _lightning_timer <= 0.0:
				_lightning_timer = randf_range(8.5, 17.5)
				_lightning_flash = 1.0
				var th_path: String = "res://assets/audio/sfx/sfx_thunder_close.ogg" if randf() < 0.5 else "res://assets/audio/sfx/sfx_thunder_rumble.ogg"
				AudioManager.play_sfx(th_path, -7.0 if indoors else -4.5, 0.08)
		if _lightning_flash > 0.01:
			_lightning_flash = maxf(0.0, _lightning_flash - delta * 4.5)
			if sun_light != null and is_instance_valid(sun_light):
				sun_light.light_energy += _lightning_flash * 1.45
				sun_light.light_color = sun_light.light_color.lerp(Color(0.82, 0.90, 1.0), _lightning_flash * 0.7)
	var in_menu_p: bool = (GameManager.state == GameManager.GameState.MAIN_MENU) and not (_benchmark_runner != null and _benchmark_runner.active)
	var morning_after_rain: bool = (not in_menu_p and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.current_day == 5 or GameManager.current_day == 6) and GameManager.hour_of_day < 11.5)
	if should_rain:
		_post_rain_wetness = minf(1.0, _post_rain_wetness + delta * (0.35 if in_menu_p else 0.10))
	elif morning_after_rain:
		_post_rain_wetness = maxf(_post_rain_wetness, 0.82)
	else:
		_post_rain_wetness = maxf(0.0, _post_rain_wetness - delta * 0.0085)
	if _road_puddles_mm != null and is_instance_valid(_road_puddles_mm) and _road_puddle_mat != null:
		var show_puddles: bool = (not GameManager.gfx_low_fx) and (_post_rain_wetness > 0.015)
		if _road_puddles_mm.visible != show_puddles:
			_road_puddles_mm.visible = show_puddles
		if show_puddles:
			var df_p: float = clampf(1.0 - GameManager.get_night_factor(), 0.0, 1.0)
			var sky_r: Color = Color(0.16, 0.22, 0.34).lerp(Color(0.56, 0.68, 0.80), df_p)
			var flash_p: float = maxf(_lightning_flash, _menu_lightning_flash if in_menu_p else 0.0)
			var cur_rain_s: float = rain_intensity if should_rain else 0.0
			if absf(_post_rain_wetness - _last_puddle_wet) >= 0.05 or absf(cur_rain_s - _last_puddle_rain) >= 0.05 or absf(flash_p - _last_puddle_flash) >= 0.02:
				_last_puddle_wet = _post_rain_wetness
				_last_puddle_rain = cur_rain_s
				_last_puddle_flash = flash_p
				_road_puddle_mat.set_shader_parameter("wetness", _post_rain_wetness)
				_road_puddle_mat.set_shader_parameter("rain_strength", cur_rain_s)
				_road_puddle_mat.set_shader_parameter("sky_reflect_color", sky_r)
				_road_puddle_mat.set_shader_parameter("lightning_boost", flash_p)


func _spawn_road_puddles(chapter: GameManager.ChapterId, is_ch2: bool) -> void:
	_road_puddles_mm = null
	if not ResourceLoader.exists("res://shaders/rain_puddle.gdshader"):
		return
	var spots: Array[Array] = []
	var is_kalirejo: bool = (chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS)) or (chapter == GameManager.ChapterId.CHAPTER_5 and GameManager.ch5_sub_zone == GameManager.Ch5SubZone.POS_INDUK_HUB)
	if is_kalirejo:
		spots = [
			[Vector2(-16.0, 23.6), Vector2(3.8, 2.3), 0.2],
			[Vector2(-6.5, 24.4), Vector2(4.2, 2.5), -0.3],
			[Vector2(3.2, 23.5), Vector2(3.6, 2.2), 0.4],
			[Vector2(14.5, 24.8), Vector2(4.0, 2.4), -0.2],
			[Vector2(-2.0, 15.8), Vector2(3.2, 2.1), 0.5],
			[Vector2(4.8, 17.5), Vector2(2.8, 1.9), -0.4],
			[Vector2(-11.0, 32.5), Vector2(3.4, 2.2), 0.15],
			[Vector2(8.5, 32.8), Vector2(3.1, 2.0), -0.35],
		]
	elif chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
		spots = [
			[Vector2(TerrainBuilder.ch1_mountain_trail_x(-22.0), -22.0), Vector2(2.6, 1.8), 0.2],
			[Vector2(TerrainBuilder.ch1_mountain_trail_x(6.0), 6.0), Vector2(2.8, 1.9), -0.3],
			[Vector2(TerrainBuilder.ch1_mountain_trail_x(62.0), 62.0), Vector2(2.4, 1.6), 0.35],
		]
	elif chapter == GameManager.ChapterId.CHAPTER_1:
		spots = [
			[Vector2(-1.8, 11.2), Vector2(3.1, 2.0), 0.25],
			[Vector2(2.4, 15.6), Vector2(3.5, 2.2), -0.35],
			[Vector2(-0.8, 22.4), Vector2(3.2, 2.1), 0.18],
			[Vector2(1.5, 31.0), Vector2(3.6, 2.3), -0.22],
			[Vector2(-2.2, 41.5), Vector2(3.4, 2.0), 0.4],
			[Vector2(-7.8, 51.8), Vector2(4.2, 2.4), 0.1],
			[Vector2(0.8, 52.4), Vector2(4.6, 2.6), -0.15],
			[Vector2(8.5, 51.6), Vector2(3.9, 2.2), 0.3],
			[Vector2(-0.6, -15.5), Vector2(2.8, 1.9), 0.5],
			[Vector2(1.2, -32.0), Vector2(3.2, 2.0), -0.4],
			[Vector2(-1.4, -52.5), Vector2(3.0, 2.1), 0.2],
		]
	elif is_ch2:
		for pz: float in [-58.0, -40.0, -24.0, -8.0, 8.0, 24.0, 42.0, 58.0]:
			var px: float = TerrainBuilder.ch2_trail_x(pz) + (0.6 if int(absf(pz)) % 16 == 0 else -0.5)
			spots.append([Vector2(px, pz), Vector2(2.8, 2.0), pz * 0.13])
	elif chapter == GameManager.ChapterId.CHAPTER_3:
		for pz: float in [-52.0, -36.0, -18.0, -2.0, 14.0, 30.0, 46.0]:
			spots.append([Vector2(1.2 if int(absf(pz)) % 12 == 0 else -1.1, pz), Vector2(3.4, 2.2), pz * 0.11])
	else:
		return
	if spots.is_empty():
		return
	if _road_puddle_mat == null:
		_road_puddle_mat = ShaderMaterial.new()
		_road_puddle_mat.shader = ResourceLoader.load("res://shaders/rain_puddle.gdshader") as Shader
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(1.0, 1.0)
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = plane
	mm.instance_count = spots.size()
	for i: int in range(spots.size()):
		var sp: Array = spots[i] as Array
		var pt: Vector2 = sp[0] as Vector2
		var sz: Vector2 = sp[1] as Vector2
		var yaw: float = float(sp[2])
		var hy: float = TerrainBuilder.height_at(pt.x, pt.y, is_ch2)
		var hx: float = TerrainBuilder.height_at(pt.x + 0.6, pt.y, is_ch2) - TerrainBuilder.height_at(pt.x - 0.6, pt.y, is_ch2)
		var hz: float = TerrainBuilder.height_at(pt.x, pt.y + 0.6, is_ch2) - TerrainBuilder.height_at(pt.x, pt.y - 0.6, is_ch2)
		var up_n: Vector3 = Vector3(-hx, 1.2, -hz).normalized()
		var fwd: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
		var right: Vector3 = up_n.cross(fwd).normalized()
		fwd = right.cross(up_n).normalized()
		var b: Basis = Basis(right * sz.x, up_n, fwd * sz.y)
		mm.set_instance_transform(i, Transform3D(b, Vector3(pt.x, hy + 0.045, pt.y)))
	_road_puddles_mm = MultiMeshInstance3D.new()
	_road_puddles_mm.name = "RoadPuddlesMM"
	_road_puddles_mm.multimesh = mm
	_road_puddles_mm.material_override = _road_puddle_mat
	_road_puddles_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_road_puddles_mm.visibility_range_end = 44.0
	_road_puddles_mm.visible = (not GameManager.gfx_low_fx) and (_post_rain_wetness > 0.015)
	world_root.add_child(_road_puddles_mm)


func _spawn_story_bima(pos: Vector3, rot_y: float, anim_name: String) -> void:
	_clear_story_bima()
	if player != null:
		player.visible = false
	if world_root == null or not ResourceLoader.exists("res://assets/models/standing_man_cutscene.glb"):
		return
	var packed: PackedScene = ResourceLoader.load("res://assets/models/standing_man_cutscene.glb") as PackedScene
	if packed == null:
		return
	_story_bima = packed.instantiate() as Node3D
	if _story_bima == null:
		return
	_story_bima.name = "StoryBimaActor"
	_story_bima.position = pos
	_story_bima.rotation.y = rot_y
	world_root.add_child(_story_bima)
	EquipmentRig.apply_bima_skin_tone(_story_bima)
	if _should_bima_wear_backpack():
		WorldBuilder.attach_backpack_to_character(_story_bima, false)
	_story_bima_anim = WorldBuilder._find_animation_player(_story_bima)
	WorldBuilder.play_npc_animation(_story_bima_anim, anim_name)


func _clear_story_bima() -> void:
	if _story_bima != null and is_instance_valid(_story_bima):
		_story_bima.queue_free()
	_story_bima = null
	_story_bima_anim = null


func _ensure_ch1_log_fallback(day: int) -> void:
	if world_root == null or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV:
		return
	var need: int = 0
	var action_prefix: String = ""
	var start_idx: int = 0
	var max_idx: int = 0
	var cleared_arr: Array[bool] = []
	var search_root: Node3D = world_root
	var fallback_coords: Array[Vector2] = []
	if day == 1:
		need = maxi(0, 5 - QuestManager.get_yard_log_count())
		action_prefix = "clear_yard_log_"
		start_idx = 0
		max_idx = QuestManager.ch1_yard_logs_cleared.size()
		cleared_arr = QuestManager.ch1_yard_logs_cleared
		search_root = world_root
		fallback_coords = [Vector2(-3.8, 12.5), Vector2(4.6, 16.0), Vector2(-6.5, -1.5), Vector2(6.8, 7.2), Vector2(-4.4, -10.5), Vector2(3.8, -11.5)]
	elif day == 2:
		need = maxi(0, 4 - QuestManager.get_patrol_log_count())
		action_prefix = "clear_patrol_log_"
		start_idx = 0
		max_idx = QuestManager.ch1_patrol_logs_cleared.size()
		cleared_arr = QuestManager.ch1_patrol_logs_cleared
		search_root = _day2_plog_group if is_instance_valid(_day2_plog_group) else world_root.get_node_or_null("Day2PatrolLogs") as Node3D
		fallback_coords = [Vector2(-15.5, 19.5), Vector2(16.5, 8.5), Vector2(-18.0, -24.0), Vector2(14.0, -14.5), Vector2(-12.5, 4.5)]
	elif day == 3:
		need = maxi(0, 2 - QuestManager.get_day3_extra_log_count())
		action_prefix = "clear_extra_log_"
		start_idx = 0
		max_idx = mini(3, QuestManager.ch1_extra_logs_cleared.size())
		cleared_arr = QuestManager.ch1_extra_logs_cleared
		search_root = _ch1_extra_log_group if is_instance_valid(_ch1_extra_log_group) else world_root.get_node_or_null("Ch1ExtraStormLogs") as Node3D
		fallback_coords = [Vector2(-5.2, 22.0), Vector2(5.8, 25.5), Vector2(-2.2, 27.0)]
	elif day == 4:
		need = maxi(0, 2 - QuestManager.get_day4_extra_log_count())
		action_prefix = "clear_extra_log_"
		start_idx = 3
		max_idx = mini(6, QuestManager.ch1_extra_logs_cleared.size())
		cleared_arr = QuestManager.ch1_extra_logs_cleared
		search_root = _ch1_extra_log_group if is_instance_valid(_ch1_extra_log_group) else world_root.get_node_or_null("Ch1ExtraStormLogs") as Node3D
		fallback_coords = [Vector2(-9.5, -18.0), Vector2(9.2, -21.0), Vector2(0.5, -24.5)]
	else:
		return

	if need <= 0 or search_root == null:
		return

	var available: int = 0
	var existing_actions: Dictionary = {}
	for c: Node in search_root.get_children():
		if c is Interactable:
			var it: Interactable = c as Interactable
			if it.action_id.begins_with(action_prefix):
				var idx_num: int = int(it.action_id.split("_")[3])
				if idx_num >= start_idx and idx_num < max_idx:
					existing_actions[idx_num] = it
					if not cleared_arr[idx_num]:
						it.used = false
						it.visible = true
						it.collision_layer = 4
						available += 1

	# Jika kayu di scene kurang dari sisa target quest, otomatis spawn kayu fallback baru agar tidak pernah stuck!
	if available < need:
		var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.54, 0.44, 0.34), 0.92, 0.45)
		for idx_f: int in range(start_idx, max_idx):
			if available >= need:
				break
			if not cleared_arr[idx_f] and not existing_actions.has(idx_f):
				var local_i: int = (idx_f - start_idx) % fallback_coords.size()
				var fp: Vector2 = fallback_coords[local_i]
				var fy_l: float = TerrainBuilder.height_at(fp.x, fp.y, false)
				var f_node: Interactable = WorldBuilder._spawn_fallen_chop_log(
					search_root, "FallbackLog_D%d_%d" % [day, idx_f],
					"Potong Kayu Tumbang Cadangan #%d (Kapak)" % (idx_f + 1),
					"%s%d" % [action_prefix, idx_f],
					Vector3(fp.x, fy_l, fp.y), 25.0 * float(local_i + 1), bark_mat
				)
				f_node.visible = true
				f_node.collision_layer = 4
				available += 1


func _start_ch4_blockbuster_chase() -> void:
	if _ch4_chase_starting or _ch4_chase == null or world_root == null or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_4:
		return
	if QuestManager.ch4_chase_completed or GameManager.state != GameManager.GameState.PLAYING:
		return
	_ch4_chase_starting = true
	if _title_card != null:
		_title_card.show_loading()
	await get_tree().process_frame
	if not is_instance_valid(self) or world_root == null or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_4 or GameManager.state != GameManager.GameState.PLAYING:
		_ch4_chase_starting = false
		if _title_card != null:
			_title_card.hide_loading()
		return
	# Matikan ForestSpawner utama (seluruh rumput & pakis map utama) selama stage pelarian agar ringan dan fokus ke pohon koridor
	if forest_spawner != null:
		forest_spawner.visible = false
	if player != null:
		player.visible = false
		player.input_locked = true
		player.set_phone_open(false)
		player.set_sneaking(false)
		player.set_virtual_move(Vector2.ZERO)
		player.camera.current = false
	var lorry_hide: Node3D = _ch4_refs.get("lorry", null) as Node3D
	if is_instance_valid(lorry_hide):
		lorry_hide.visible = false
	if menu_camera != null:
		menu_camera.current = true
	if mobile_hud != null:
		if mobile_hud.has_method("set_runner_controls_visible"):
			mobile_hud.call("set_runner_controls_visible", false)
		if mobile_hud.has_method("set_cutscene_active"):
			mobile_hud.call("set_cutscene_active", true, "BAB 4 — PELARIAN HUTAN LARANGAN! Lari menembus hutan berkabut menuju tempat persembunyian di dekat Stasiun Loko Tua!", false)
	_ch4_chase.start_chase(world_root, menu_camera)
	# Beri 2 frame agar GPU selesai mengunggah seluruh MultiMesh pohon koridor sebelum loading ditutup
	await get_tree().process_frame
	await get_tree().process_frame
	_ch4_chase_starting = false
	if _title_card != null:
		_title_card.hide_loading()


func _on_ch4_qte_requested(prompt_text: String, norm_pos: Vector2, duration: float) -> void:
	if mobile_hud != null and mobile_hud.has_method("show_qte_prompt"):
		mobile_hud.call("show_qte_prompt", prompt_text, norm_pos, duration)


func _on_ch4_qte_ended(success: bool, feedback_text: String) -> void:
	if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
		mobile_hud.call("show_qte_feedback", success, feedback_text)


func _on_ch4_runner_hud_updated(current_lane: int, progress: float, safe_lanes: Array, action_hint: String) -> void:
	if mobile_hud != null and mobile_hud.has_method("update_runner_hud"):
		mobile_hud.call("update_runner_hud", current_lane, progress, safe_lanes, action_hint)


func _get_combat_dodge_qte_duration() -> float:
	match GameManager.difficulty:
		GameManager.Difficulty.STORY:
			return 1.20
		GameManager.Difficulty.NIGHTMARE:
			return 0.64
		_:
			return 0.88


func _pick_random_dodge_qte_pos() -> Vector2:
	var best: Vector2 = Vector2(0.5, 0.44)
	for _attempt: int in range(8):
		var nx: float = randf_range(0.18, 0.82)
		var ny: float = randf_range(0.24, 0.68)
		# Hindari area joystick kiri bawah & tombol aksi kanan bawah agar selalu mudah disentuh
		if ny > 0.54 and (nx < 0.30 or nx > 0.70):
			ny = randf_range(0.24, 0.50)
		var cand: Vector2 = Vector2(nx, ny)
		best = cand
		if cand.distance_to(_dodge_qte_last_pos) >= 0.18:
			break
	_dodge_qte_last_pos = best
	return best


func _clear_combat_dodge_qte() -> void:
	if _dodge_qte_active:
		_dodge_qte_active = false
		_dodge_qte_timer = 0.0
		_dodge_qte_attacker_ref = null
		Engine.time_scale = 1.0
		if mobile_hud != null and mobile_hud.has_method("hide_qte_prompt"):
			mobile_hud.call("hide_qte_prompt")
		if not GameManager.is_touch_mode() and GameManager.state == GameManager.GameState.PLAYING and not _intro_active and not _story_cs_active:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_ch7_boss_strike_requested(damage: float, source_label: String, boss_pos: Vector3) -> void:
	var boss7: Ch7EntityBoss = _ch7_refs.get("boss", null) as Ch7EntityBoss
	_trigger_combat_dodge_qte(damage, source_label, boss_pos, "ch7_boss", boss7)


func _trigger_combat_dodge_qte(damage: float, source_label: String, attacker_pos: Vector3, attacker_kind: String = "", attacker_ref: Variant = null) -> void:
	if _dodge_qte_active or _intro_active or _story_cs_active or GameManager.state != GameManager.GameState.PLAYING:
		GameManager.apply_damage(damage, source_label)
		return
	if _ch4_chase != null and _ch4_chase.active:
		GameManager.apply_damage(damage, source_label)
		return
	if mobile_hud == null or not mobile_hud.has_method("show_qte_prompt"):
		GameManager.apply_damage(damage, source_label)
		return
	var dur: float = _get_combat_dodge_qte_duration()
	var npos: Vector2 = _pick_random_dodge_qte_pos()
	_dodge_qte_active = true
	_dodge_qte_timer = dur
	_dodge_qte_damage = damage
	_dodge_qte_source = source_label
	_dodge_qte_attacker_pos = attacker_pos
	_dodge_qte_attacker_kind = attacker_kind
	_dodge_qte_attacker_ref = attacker_ref
	Engine.time_scale = 0.52
	mobile_hud.call("show_qte_prompt", Loc.t("qte_dodge_prompt"), npos, dur, Loc.t("qte_dodge_btn"))
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -4.0, -0.24)
	GameManager.trigger_haptic(26, 0.60)


func _update_combat_dodge_qte(delta: float) -> void:
	if not _dodge_qte_active:
		return
	if GameManager.state != GameManager.GameState.PLAYING or _intro_active or _story_cs_active:
		_clear_combat_dodge_qte()
		return
	var rt_dt: float = delta / maxf(0.1, Engine.time_scale)
	_dodge_qte_timer -= rt_dt
	if _dodge_qte_timer <= 0.0:
		var dmg_hit: float = _dodge_qte_damage
		var src_hit: String = _dodge_qte_source
		_clear_combat_dodge_qte()
		if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
			mobile_hud.call("show_qte_feedback", false, Loc.t("qte_dodge_fail"))
		GameManager.apply_damage(dmg_hit, src_hit)


func _on_qte_tapped() -> void:
	if _dodge_qte_active:
		var atk_pos: Vector3 = _dodge_qte_attacker_pos
		var atk_kind: String = _dodge_qte_attacker_kind
		var atk_ref: Variant = _dodge_qte_attacker_ref
		_clear_combat_dodge_qte()
		if mobile_hud != null and mobile_hud.has_method("show_qte_feedback"):
			mobile_hud.call("show_qte_feedback", true, Loc.t("qte_dodge_success"))
		AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -4.5, 0.28)
		GameManager.trigger_haptic(42, 0.85)
		if player != null and is_instance_valid(player):
			var away: Vector3 = Vector3(player.global_position.x - atk_pos.x, 0.0, player.global_position.z - atk_pos.z)
			away = away.normalized() if away.length_squared() > 0.01 else player.global_transform.basis.x
			var side_dodge: Vector3 = (away * 0.72 + player.global_transform.basis.x * (0.68 if (randi() % 2 == 0) else -0.68)).normalized()
			player.velocity.x = side_dodge.x * 9.5
			player.velocity.z = side_dodge.z * 9.5
			if player.has_method("add_camera_punch"):
				player.call("add_camera_punch", 0.20)
		if atk_kind == "ch7_boss" and atk_ref is Ch7EntityBoss:
			(atk_ref as Ch7EntityBoss).open_counter_window(2.6)
		elif (atk_kind == "ch2" or atk_kind == "ch7_stalker") and atk_ref is Dictionary:
			var d_ref: Dictionary = atk_ref as Dictionary
			d_ref["hit_react"] = maxf(float(d_ref.get("hit_react", 0.0)), 1.05)
			d_ref["dodge_cd"] = maxf(float(d_ref.get("dodge_cd", 0.0)), 2.6)
			d_ref["counter_until_ms"] = Time.get_ticks_msec() + 2600
		return
	if _ch4_chase != null and _ch4_chase.active:
		_ch4_chase.trigger_qte_tap()


func _attach_cs_monster_rim_light(monster_node: Node3D) -> void:
	if monster_node == null or not is_instance_valid(monster_node):
		return
	var rim: OmniLight3D = OmniLight3D.new()
	rim.name = "CsMonsterRimLight"
	rim.position = Vector3(0.0, 2.2, 0.85)
	rim.light_color = Color(0.85, 0.24, 0.16)
	rim.light_energy = 1.4
	rim.omni_range = 8.5
	rim.shadow_enabled = false
	monster_node.add_child(rim)


func _cleanup_story_cs_extras() -> void:
	_clear_ch2_red_eyes()
	_clear_day2_darma_apparition()
	_cs_ch4_bima_anim = null
	if _cs_monster_node != null and is_instance_valid(_cs_monster_node):
		_cs_monster_node.queue_free()
	_cs_monster_node = null
	_cs_monster_anim = null
	for nd: Node3D in _cs_extra_actors:
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	_cs_extra_actors.clear()


func _spawn_ch4_cutscene_survivors(base_pos: Vector3, _crouched: bool) -> void:
	if world_root == null:
		return
	_cs_ch4_bima_anim = null
	var specs: Array[Dictionary] = [
		{"path": "res://assets/models/standing_man_cutscene.glb", "pos": Vector3(base_pos.x, 0.0, base_pos.z), "rot": deg_to_rad(90.0), "anim": "idle", "is_bima": true},
		{"path": "res://assets/models/npcs/npc_sari.glb", "pos": Vector3(-15.0, 0.0, 1.4), "rot": deg_to_rad(65.0), "anim": "crouching_idle", "is_bima": false},
		{"path": "res://assets/models/npcs/npc_jaka.glb", "pos": Vector3(-13.8, 0.0, 2.6), "rot": deg_to_rad(35.0), "anim": "injured_idle", "is_bima": false},
		{"path": "res://assets/models/npcs/npc_pak_darma.glb", "pos": Vector3(-15.2, 0.0, 3.4), "rot": deg_to_rad(55.0), "anim": "disappointed", "is_bima": false},
	]
	for sp: Dictionary in specs:
		var pth: String = str(sp["path"])
		if not ResourceLoader.exists(pth):
			continue
		var pk: PackedScene = ResourceLoader.load(pth) as PackedScene
		if pk == null:
			continue
		var act: Node3D = pk.instantiate() as Node3D
		if act == null:
			continue
		var p_in: Vector3 = sp["pos"] as Vector3
		act.position = Vector3(p_in.x, TerrainBuilder.height_at(p_in.x, p_in.z, false), p_in.z)
		act.rotation.y = float(sp["rot"])
		world_root.add_child(act)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(act)
		if ap != null:
			WorldBuilder.play_npc_animation(ap, str(sp["anim"]))
			if bool(sp["is_bima"]):
				EquipmentRig.apply_bima_skin_tone(act)
				_cs_ch4_bima_anim = ap
		_cs_extra_actors.append(act)


func _spawn_ch4_fail_sari_actors(_base_pos: Vector3) -> void:
	if world_root == null:
		return
	var specs: Array[Dictionary] = [
		{"path": "res://assets/models/npcs/npc_sari.glb", "pos": Vector3(0.3, 0.0, 42.5), "rot": 0.0, "anim": "crouching_idle"},
		{"path": "res://assets/models/standing_man_cutscene.glb", "pos": Vector3(-1.3, 0.0, 40.4), "rot": atan2(0.3 - (-1.3), 42.5 - 40.4), "anim": "idle"},
	]
	for sp: Dictionary in specs:
		var pth: String = str(sp["path"])
		if not ResourceLoader.exists(pth):
			continue
		var pk: PackedScene = ResourceLoader.load(pth) as PackedScene
		if pk == null:
			continue
		var act: Node3D = pk.instantiate() as Node3D
		if act == null:
			continue
		var p_in: Vector3 = sp["pos"] as Vector3
		act.position = Vector3(p_in.x, TerrainBuilder.height_at(p_in.x, p_in.z, false), p_in.z)
		act.rotation.y = float(sp["rot"])
		world_root.add_child(act)
		if pth.contains("standing_man"):
			EquipmentRig.apply_bima_skin_tone(act)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(act)
		if ap != null:
			WorldBuilder.play_npc_animation(ap, str(sp["anim"]))
		_cs_extra_actors.append(act)


func _on_ch4_chase_finished(evaded_count: int, total_qtes: int) -> void:
	if _ch4_chase != null and _ch4_chase.active:
		_ch4_chase.stop_chase()
	if forest_spawner != null:
		forest_spawner.visible = true
	_ch4_last_evaded = evaded_count
	_ch4_last_total = total_qtes
	QuestManager.ch4_chase_completed = true
	AchievementManager.on_ch4_chase_perfect(evaded_count, total_qtes)
	var lorry_show: Node3D = _ch4_refs.get("lorry", null) as Node3D
	if is_instance_valid(lorry_show):
		lorry_show.visible = true
	_sync_ch4_props(true)
	if mobile_hud != null:
		if mobile_hud.has_method("hide_qte_prompt"):
			mobile_hud.call("hide_qte_prompt")
		if mobile_hud.has_method("set_runner_controls_visible"):
			mobile_hud.call("set_runner_controls_visible", false)
	_start_story_cutscene("ch4_chase_victory")


func _finalize_ch4_post_chase_gameplay() -> void:
	if menu_camera != null:
		menu_camera.fov = 70.0
		menu_camera.current = false
	if player != null:
		player.unequip_right_item()
		var sy4_done: float = TerrainBuilder.height_at(-11.2, 1.8, false)
		player.teleport_to(Vector3(-11.2, sy4_done + 0.15, 1.8), PI * 0.5)
		player.visible = true
		player.input_locked = false
		player.set_phone_open(false)
		player.set_sneaking(false)
		player.set_virtual_move(Vector2.ZERO)
		player.camera.current = true
	_sync_ch4_props(true)
	if not GameManager.is_touch_mode() and GameManager.state == GameManager.GameState.PLAYING:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	GameManager.push_notification(
		"SELAMAT DI DEPO LOKO TUA (%d/%d Lolos)" % [_ch4_last_evaded, _ch4_last_total],
		"Sari, Jaka & Pak Darma bersembunyi di dekat dinding Depo Loko Tua. Temui mereka (ikon ?) untuk koordinasi!",
		6.5
	)
	GameManager.save_game()


func _on_ch4_chase_failed(_reason: String) -> void:
	if _ch4_chase != null and _ch4_chase.active:
		_ch4_chase.stop_chase()
	if forest_spawner != null:
		forest_spawner.visible = true
	if mobile_hud != null:
		if mobile_hud.has_method("hide_qte_prompt"):
			mobile_hud.call("hide_qte_prompt")
		if mobile_hud.has_method("set_runner_controls_visible"):
			mobile_hud.call("set_runner_controls_visible", false)
	_start_story_cutscene("ch4_chase_fail_sari")


func _on_game_over_retry() -> void:
	_cleanup_story_cs_extras()
	QuestManager.ch4_chase_completed = false
	GameManager.health = 100.0
	GameManager.stamina = 100.0
	GameManager.stats_changed.emit(GameManager.health, GameManager.stamina, GameManager.hunger, GameManager.flashlight_battery)
	GameManager.set_state(GameManager.GameState.PLAYING)
	GameManager.call_deferred("transition_to_chapter", GameManager.ChapterId.CHAPTER_4)


func _on_ch4_phase_changed(phase_name: String, subtitle_text: String) -> void:
	if mobile_hud != null:
		if mobile_hud.has_method("set_cutscene_subtitle"):
			mobile_hud.call("set_cutscene_subtitle", subtitle_text)
		if mobile_hud.has_method("set_runner_controls_visible"):
			mobile_hud.call("set_runner_controls_visible", phase_name == "playable")
	if phase_name == "playable" and not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_ch4_runner_action(act: String) -> void:
	if _ch4_chase == null or not _ch4_chase.active:
		return
	match act:
		"left":
			_ch4_chase.move_lane(-1)
		"right":
			_ch4_chase.move_lane(1)
		"jump":
			_ch4_chase.do_jump()
		"duck":
			_ch4_chase.do_duck()


func _trigger_chapter_entry_murmur(chapter: GameManager.ChapterId) -> void:
	var voice_path: String = ""
	match chapter:
		GameManager.ChapterId.CHAPTER_3:
			voice_path = "res://assets/audio/voices/voice_bima_ch3_entry.ogg"
		GameManager.ChapterId.CHAPTER_5:
			voice_path = "res://assets/audio/voices/voice_bima_ch5_entry.ogg"
		GameManager.ChapterId.CHAPTER_6:
			voice_path = "res://assets/audio/voices/voice_bima_ch6_entry.ogg"
		_:
			return
	if not is_inside_tree():
		return
	var expected_ch: GameManager.ChapterId = chapter
	var t: SceneTreeTimer = get_tree().create_timer(1.1)
	t.timeout.connect(func() -> void:
		if GameManager.state != GameManager.GameState.PLAYING or GameManager.current_chapter != expected_ch:
			return
		if _intro_active or _story_cs_active or (_title_card != null and _title_card.is_active()):
			return
		AudioManager.play_voice(voice_path, -0.5)
	)


func _update_ch1_night_anomaly(delta: float) -> void:
	if _ch1_anomaly_flicker > 0.0:
		_ch1_anomaly_flicker = maxf(0.0, _ch1_anomaly_flicker - delta)
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1 or GameManager.ch1_sub_zone != GameManager.Ch1SubZone.POS_SEKTOR_IV:
		return
	if GameManager.hour_of_day < 18.5:
		_ch1_anomaly_wait = 0.0
		return
	var d: int = GameManager.current_day
	if _ch1_anomaly_day_done == d:
		return
	_ch1_anomaly_wait += delta
	if _ch1_anomaly_wait < 11.5:
		return
	_ch1_anomaly_day_done = d
	_ch1_anomaly_wait = 0.0
	var door_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, 5.2, false) + 1.4, 5.2)
	match d:
		1:
			AudioManager.play_sfx_3d("res://assets/audio/sfx/sfx_ch1_anomaly_knock.ogg", door_pos, -2.5, 22.0)
			GameManager.push_notification("Suara di Luar Pos", "Bima: \"Tunggu... siapa yang mengetuk pintu jam segini?\"", 4.0)
		2:
			AudioManager.play_sfx_3d("res://assets/audio/sfx/ghost_scratch_wood.ogg", door_pos + Vector3(3.2, 0.0, -2.0), -2.0, 24.0)
			GameManager.horror_pulse.emit(0.32)
			GameManager.push_notification("Cakaran di Dinding Kayu", "Bima: \"Suara kuku menggaruk papan luar... bukan hewan biasa.\"", 4.0)
		3:
			_ch1_anomaly_flicker = 1.9
			AudioManager.play_sfx_3d("res://assets/audio/sfx/ghost_whisper_far.ogg", door_pos + Vector3(-4.0, 0.5, -3.5), -1.5, 26.0)
			GameManager.horror_pulse.emit(0.45)
			GameManager.push_notification("Lampu Pos Berkedip", "Bima: \"Seperti ada yang memanggil namaku dari balik kabut...\"", 4.0)
		4, 5:
			_ch1_anomaly_flicker = 2.5
			AudioManager.play_sfx_3d("res://assets/audio/sfx/sfx_ch1_anomaly_knock.ogg", door_pos, -1.0, 26.0)
			AudioManager.play_sfx_3d("res://assets/audio/sfx/ghost_footstep_rush.ogg", door_pos + Vector3(4.5, 0.0, -4.0), -1.5, 28.0)
			GameManager.horror_tension = maxf(GameManager.horror_tension, 0.72)
			GameManager.horror_pulse.emit(0.60)
			GameManager.push_notification("Langkah Cepat Mengelilingi Pos", "Bima: \"Ada yang berlari mengelilingi pos ini!\"", 4.2)
		_:
			_ch1_anomaly_flicker = 3.2
			AudioManager.play_sfx_3d("res://assets/audio/sfx/sfx_ch1_anomaly_knock.ogg", door_pos, 0.0, 28.0)
			AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -6.0, 0.08)
			AudioManager.play_voice_random_no_repeat("noise", [
				"res://assets/audio/voices/voice_bima_react_noise_1.ogg",
				"res://assets/audio/voices/voice_bima_react_noise_2.ogg",
				"res://assets/audio/voices/voice_bima_react_noise_3.ogg",
			], -0.5)
			GameManager.horror_tension = maxf(GameManager.horror_tension, 0.85)
			GameManager.horror_pulse.emit(0.78)
			GameManager.push_notification("Anomali Pos Sektor IV", "Bima: \"Bayangan hitam baru saja melintas di luar jendela!\"", 4.5)


func _update_ambient_micro_events(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or player == null:
		return
	if _intro_active or _story_cs_active or (_ch4_chase != null and _ch4_chase.active):
		return
	var ch: GameManager.ChapterId = GameManager.current_chapter
	# Siang hari yang damai: tidak ada suara horor/bisikan/kentongan, hanya kicau burung alami di tajuk pohon!
	if GameManager.is_peaceful_daytime() or GameManager.get_night_factor() < 0.45:
		_ambient_micro_timer -= delta
		if _ambient_micro_timer > 0.0:
			return
		_ambient_micro_timer = randf_range(18.0, 34.0)
		if AudioManager.is_voice_playing():
			return
		var bird_angle: float = randf_range(0.0, TAU)
		var bird_dist: float = randf_range(10.0, 22.0)
		var bx: float = player.global_position.x + cos(bird_angle) * bird_dist
		var bz: float = player.global_position.z + sin(bird_angle) * bird_dist
		var by: float = player.global_position.y + randf_range(4.5, 9.0)
		AudioManager.play_sfx_3d("res://assets/audio/sfx/sfx_day_bird_chirp.ogg", Vector3(bx, by, bz), -9.0, 38.0)
		return
	var eligible: bool = (
		(ch == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day >= 2)
		or ch == GameManager.ChapterId.CHAPTER_2
		or ch == GameManager.ChapterId.CHAPTER_2B
		or ch == GameManager.ChapterId.CHAPTER_3
		or ch == GameManager.ChapterId.CHAPTER_4
		or ch == GameManager.ChapterId.CHAPTER_5
		or ch == GameManager.ChapterId.CHAPTER_6
		or ch == GameManager.ChapterId.CHAPTER_7
	)
	if not eligible:
		return
	_ambient_micro_timer -= delta
	if _ambient_micro_timer > 0.0:
		return
	if AudioManager.is_voice_playing():
		_ambient_micro_timer = 8.0
		return
	var is_nm: bool = (GameManager.difficulty == GameManager.Difficulty.NIGHTMARE)
	_ambient_micro_timer = randf_range(34.0, 58.0) if is_nm else randf_range(44.0, 74.0)
	var pool: Array[String] = []
	if ch == GameManager.ChapterId.CHAPTER_1:
		pool = [
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			"res://assets/audio/sfx/branch_snap.ogg",
			"res://assets/audio/sfx/ghost_scratch_wood.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
	elif ch == GameManager.ChapterId.CHAPTER_4:
		pool = [
			"res://assets/audio/sfx/ch4_lorry_creak.ogg",
			"res://assets/audio/sfx/ch4_hunter_growl.ogg",
			"res://assets/audio/sfx/amb_old_wood_creak.ogg",
			"res://assets/audio/sfx/ghost_footstep_rush.ogg",
		]
	elif ch == GameManager.ChapterId.CHAPTER_5:
		pool = [
			"res://assets/audio/sfx/ghost_knock_door.ogg",
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			"res://assets/audio/sfx/amb_old_wood_creak.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
	elif ch == GameManager.ChapterId.CHAPTER_6:
		pool = [
			"res://assets/audio/sfx/sfx_ch6_darma_growl.ogg",
			"res://assets/audio/sfx/branch_snap.ogg",
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
	elif ch == GameManager.ChapterId.CHAPTER_7:
		pool = [
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			"res://assets/audio/sfx/ch4_hunter_growl.ogg",
			"res://assets/audio/sfx/ghost_scratch_wood.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
	else:
		pool = [
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			"res://assets/audio/sfx/ghost_footstep_rush.ogg",
			"res://assets/audio/sfx/branch_snap.ogg",
			"res://assets/audio/sfx/wood_chop.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
	var pick: int = randi() % pool.size()
	if pick == _ambient_micro_last_idx and pool.size() > 1:
		pick = (pick + 1) % pool.size()
	_ambient_micro_last_idx = pick
	var fwd: Vector3 = -player.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.001:
		fwd = Vector3(0.0, 0.0, -1.0)
	else:
		fwd = fwd.normalized()
	var yaw_off: float = randf_range(PI * 0.65, PI * 1.35)
	var dir: Vector3 = fwd.rotated(Vector3.UP, yaw_off)
	var dist: float = randf_range(9.0, 17.5)
	var sx: float = player.global_position.x + dir.x * dist
	var sz: float = player.global_position.z + dir.z * dist
	var sy: float = TerrainBuilder.height_at(sx, sz, false) + 1.35
	AudioManager.play_sfx_3d(pool[pick], Vector3(sx, sy, sz), -4.5, 34.0)
	GameManager.horror_tension = maxf(GameManager.horror_tension, 0.42)
	GameManager.horror_pulse.emit(0.24)
	GameManager.trigger_haptic(22, 0.35)


func _capture_runtime_save_state() -> Dictionary:
	var p_state: Dictionary = {}
	if player != null and is_instance_valid(player):
		p_state = player.capture_save_state()

	var doors_state: Dictionary = {}
	if world_root != null and is_instance_valid(world_root):
		for node: Node in get_tree().get_nodes_in_group("interactables"):
			if node is DoorInteractable and world_root.is_ancestor_of(node):
				var rel_path: String = str(world_root.get_path_to(node))
				doors_state[rel_path] = (node as DoorInteractable).is_open

	var w_state: Dictionary = {
		"blackout_state": _blackout_state,
		"blackout_timer": snappedf(_blackout_timer, 0.01),
		"blackout_factor": snappedf(_blackout_factor, 0.001),
		"ch2_dark_fog_cs_played": _ch2_dark_fog_cs_played,
		"ch2_rain_fade_voiced": _ch2_rain_fade_voiced,
		"ch1_anomaly_day_done": _ch1_anomaly_day_done,
		"ch1_anomaly_wait": snappedf(_ch1_anomaly_wait, 0.01),
		"ch6_pursuit_triggered": _ch6_pursuit_triggered,
		"cave_entered_notified": _cave_entered_notified,
		"doors": doors_state,
	}

	return {
		"player_state": p_state,
		"world_state": w_state,
		"location_label": _get_current_location_label(),
	}


func _apply_loaded_world_snapshot(chapter: GameManager.ChapterId, is_ch2: bool, player_state: Dictionary, world_state: Dictionary) -> void:
	if not world_state.is_empty():
		_blackout_state = clampi(int(world_state.get("blackout_state", 0)), 0, 3)
		_blackout_timer = maxf(2.0, float(world_state.get("blackout_timer", 24.0)))
		_blackout_factor = clampf(float(world_state.get("blackout_factor", 0.0)), 0.0, 1.0)
		_ch2_dark_fog_cs_played = bool(world_state.get("ch2_dark_fog_cs_played", false))
		_ch2_rain_fade_voiced = bool(world_state.get("ch2_rain_fade_voiced", false))
		_ch1_anomaly_day_done = int(world_state.get("ch1_anomaly_day_done", -1))
		_ch1_anomaly_wait = maxf(0.0, float(world_state.get("ch1_anomaly_wait", 0.0)))
		_ch6_pursuit_triggered = bool(world_state.get("ch6_pursuit_triggered", false))
		_cave_entered_notified = bool(world_state.get("cave_entered_notified", false))

		var doors_raw: Variant = world_state.get("doors", {})
		if doors_raw is Dictionary and world_root != null and is_instance_valid(world_root):
			var doors_dict: Dictionary = doors_raw
			for rel_key: Variant in doors_dict.keys():
				var door_node: Node = world_root.get_node_or_null(NodePath(str(rel_key)))
				if door_node is DoorInteractable:
					(door_node as DoorInteractable).set_door_state(bool(doors_dict[rel_key]), true)

	if player != null and is_instance_valid(player):
		if not player_state.is_empty():
			var min_y: float = -9999.0
			if player_state.has("pos") and player_state["pos"] is Dictionary:
				var p_vec: Vector3 = SaveSystemHelper.dict_to_vec3(player_state["pos"], player.global_position)
				min_y = TerrainBuilder.height_at(p_vec.x, p_vec.z, is_ch2) - 0.35
			player.apply_save_state(player_state, min_y)
		player.input_locked = false
		player.visible = true
		player.camera.current = true
	if menu_camera != null:
		menu_camera.current = false
	_last_presented_chapter = int(chapter)
	if not GameManager.is_touch_mode() and GameManager.state == GameManager.GameState.PLAYING:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _get_current_location_label() -> String:
	var p: Vector3 = player.global_position if player != null and is_instance_valid(player) else Vector3.ZERO
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
				return "Warung & Desa Kalirejo"
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
				return "Kantor Dinas Kehutanan"
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				return "Jalur Setapak Gunung ke Kalirejo"
			if absf(p.x) <= 6.2 and p.z >= -6.5 and p.z <= 6.5:
				return "Di Dalam Pos Sektor IV"
			if p.z > 42.0:
				return "Jalan Aspal & Halte Desa"
			if p.z < -26.0:
				return "Jalur Patroli Utara — Hutan"
			return "Halaman Pos Sektor IV"
		GameManager.ChapterId.CHAPTER_2:
			match GameManager.ch2_zone:
				GameManager.ForestZone.JURANG_AKAR:
					return "Hutan Larangan — Jurang Akar"
				GameManager.ForestZone.RAWA_KABUT:
					return "Hutan Larangan — Rawa Kabut"
				GameManager.ForestZone.RIMBA_PEMBALAK:
					return "Hutan Larangan — Rimba Pembalak"
				_:
					return "Hutan Larangan — Persimpangan"
		GameManager.ChapterId.CHAPTER_2B:
			if player != null and absf(player.global_position.z) < 20.0:
				return "Jembatan Gantung — Jurang Kabut"
			return "Jalur Jurang Kabut — Menuju Dukuh Sela"
		GameManager.ChapterId.CHAPTER_3:
			return GameManager.get_ch3_sub_zone_name()
		GameManager.ChapterId.CHAPTER_4:
			return GameManager.get_ch4_sub_zone_name()
		GameManager.ChapterId.CHAPTER_5:
			return GameManager.get_ch5_sub_zone_name()
		GameManager.ChapterId.CHAPTER_6:
			return GameManager.get_ch6_sub_zone_name()
		GameManager.ChapterId.CHAPTER_7:
			return GameManager.get_ch7_sub_zone_name()
		_:
			return SaveSystemHelper.format_chapter_label(int(GameManager.current_chapter))


func _update_ch7_stalkers(delta: float) -> void:
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7 or GameManager.ch7_sub_zone != GameManager.Ch7SubZone.INTI_HUB or GameManager.state != GameManager.GameState.PLAYING:
		return
	if player == null or not is_instance_valid(player):
		return
	if not _ch7_refs.has("stalkers") or not (_ch7_refs["stalkers"] is Array):
		return
	var cam_live: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	var stalkers: Array = _ch7_refs["stalkers"]
	for item: Variant in stalkers:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var sn: Node3D = d.get("node", null) as Node3D
		if sn == null or not is_instance_valid(sn):
			continue
		if QuestManager.ch7_boss_defeated and not bool(d.get("dead", false)):
			_defeat_ch7_stalker(d)
			continue
		if bool(d.get("dead", false)):
			continue
		# Selalu hadapkan 3D HP bar ke kamera pemain
		var hp_root: Node3D = d.get("hp_bar_root", null) as Node3D
		if hp_root != null and is_instance_valid(hp_root):
			hp_root.visible = true
			if cam_live != null:
				var look_t: Vector3 = hp_root.global_position * 2.0 - cam_live.global_position
				look_t.y = hp_root.global_position.y
				if hp_root.global_position.distance_squared_to(look_t) > 0.001:
					hp_root.look_at(look_t, Vector3.UP)
			var fill_p: Node3D = d.get("hp_fill_pivot", null) as Node3D
			if fill_p != null and is_instance_valid(fill_p):
				fill_p.scale.x = maxf(0.001, clampf(float(d.get("hp", 45.0)) / maxf(1.0, float(d.get("max_hp", 45.0))), 0.0, 1.0))
			var fill_m: StandardMaterial3D = d.get("hp_fill_mat", null) as StandardMaterial3D
			if fill_m != null:
				fill_m.albedo_color = Color(1.0, 0.95, 0.78) if float(d.get("hit_react", 0.0)) > 0.22 else (Color(0.32, 0.94, 0.36) if float(d.get("poison_timer", 0.0)) > 0.0 else Color(0.92, 0.34, 0.14))
		if player.input_locked:
			continue
		var p_tmr: float = float(d.get("poison_timer", 0.0))
		if p_tmr > 0.0:
			p_tmr = maxf(0.0, p_tmr - delta)
			d["poison_timer"] = p_tmr
			var p_hp: float = maxf(0.0, float(d.get("hp", 45.0)) - float(d.get("poison_dps", 4.5)) * delta)
			d["hp"] = p_hp
			if p_hp <= 0.0:
				_defeat_ch7_stalker(d)
				continue
		var hit_cd: float = maxf(0.0, float(d.get("hit_cd", 0.0)) - delta)
		d["hit_cd"] = hit_cd
		var hit_react: float = maxf(0.0, float(d.get("hit_react", 0.0)) - delta)
		d["hit_react"] = hit_react
		if hit_react > 0.0:
			continue
		var atk_cd: float = maxf(0.0, float(d.get("attack_cd", 0.0)) - delta)
		d["attack_cd"] = atk_cd
		var wait_t: float = float(d.get("wait", 0.0))
		var tgt: Vector3 = d.get("target", sn.global_position) as Vector3
		var dist_p: float = Vector2(player.global_position.x - sn.global_position.x, player.global_position.z - sn.global_position.z).length()
		var detect_r: float = 17.0 if GameManager.flashlight_on else 9.0
		var spd: float = 2.4
		var want_anim: String = "mutant_walk"
		if dist_p < detect_r:
			tgt = player.global_position
			d["target"] = tgt
			wait_t = 0.0
			spd = 3.9
			want_anim = "mutant_run"
		elif wait_t > 0.0:
			wait_t -= delta
			spd = 0.0
			want_anim = "mutant_idle"
		else:
			var d_tgt: float = Vector2(tgt.x - sn.global_position.x, tgt.z - sn.global_position.z).length()
			if d_tgt < 2.2:
				# Bergerak secara acak terarah ke kuadran arena/lentera (tidak muter kaku)
				var ang: float = randf() * TAU
				var rad: float = randf_range(12.0, 28.0)
				var nx: float = cos(ang) * rad
				var nz: float = sin(ang) * rad
				tgt = Vector3(nx, TerrainBuilder.height_at(nx, nz, false), nz)
				d["target"] = tgt
				wait_t = randf_range(0.7, 2.2)
		d["wait"] = wait_t
		if spd > 0.0:
			var dir: Vector3 = tgt - sn.global_position
			dir.y = 0.0
			if dir.length_squared() > 0.04:
				dir = dir.normalized()
				var npx: float = sn.global_position.x + dir.x * spd * delta
				var npz: float = sn.global_position.z + dir.z * spd * delta
				sn.global_position = Vector3(npx, TerrainBuilder.height_at(npx, npz, false), npz)
				sn.look_at(sn.global_position + dir, Vector3.UP)
		if dist_p < 1.9 and atk_cd <= 0.0:
			d["attack_cd"] = 4.5
			AudioManager.play_sfx_3d("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", sn.global_position, -2.0, 36.0)
			AchievementManager.unlock_bestiary("bayangan_pendopo")
			_trigger_combat_dodge_qte(18.0, "Serangan Penunggu Bayangan", sn.global_position, "ch7_stalker", d)
		var sa: AnimationPlayer = d.get("anim", null) as AnimationPlayer
		if sa != null and is_instance_valid(sa) and str(d.get("anim_name", "")) != want_anim:
			d["anim_name"] = want_anim
			WorldBuilder.play_npc_animation(sa, want_anim)


func _on_subzone_barricade_triggered(zone_key: String) -> void:
	if world_root != null:
		var grp: Node = world_root.find_child("BarricadeGroup_" + zone_key, true, false)
		if grp is Node3D:
			(grp as Node3D).visible = true
			var stack: Array[Node] = [grp]
			while not stack.is_empty():
				var cur: Node = stack.pop_back()
				if cur is CollisionShape3D:
					(cur as CollisionShape3D).disabled = false
				for ch: Node in cur.get_children():
					stack.append(ch)
	if player != null and player.has_method("_play_tps_action"):
		player.call("_play_tps_action", "door_interact", 0.72, 1.55, 0.30)
	# Efek tegang ala RE4: gedoran ancaman dari luar pintu tertahan barikade
	if is_inside_tree():
		for delay_s: float in [2.1, 3.6, 5.2]:
			var t_k: SceneTreeTimer = get_tree().create_timer(delay_s)
			t_k.timeout.connect(func() -> void:
				if GameManager.state != GameManager.GameState.PLAYING:
					return
				AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.5, 0.12)
				GameManager.horror_pulse.emit(0.42)
			)


func _on_subzone_escape_triggered(zone_key: String) -> void:
	if player == null:
		return
	var dst: Vector3 = player.global_position
	var yaw: float = 0.0
	match zone_key:
		"ch3_lereng":
			dst = Vector3(-6.8, TerrainBuilder.height_at(-6.8, -28.4, false) + 0.22, -28.4)
			yaw = 0.0
		"ch4_sinyal":
			dst = Vector3(1.7, TerrainBuilder.height_at(1.7, -33.8, false) + 0.22, -33.8)
			yaw = 0.0
		"ch5_genset":
			dst = Vector3(2.6, TerrainBuilder.height_at(2.6, -36.6, false) + 0.22, -36.6)
			yaw = 0.0
	player.teleport_to(dst, yaw)
	if player.has_method("play_climb_top"):
		player.call("play_climb_top")
	elif player.has_method("_play_tps_action"):
		player.call("_play_tps_action", "roll", 0.72, 1.85, 0.28)
	GameManager.push_notification("Rute Kabur Belakang", "Berhasil melompat keluar lewat jalur belakang!", 3.2)


func _update_ch2b_bridge_and_wind(delta: float) -> void:
	if player == null or _story_cs_active or _ch2b_entering_ch3 or (_title_card != null and _title_card.is_active()):
		return
	_ch2b_sway_time += delta
	var p: Vector3 = player.global_position
	var on_bridge: bool = (absf(p.z) <= 18.6 and absf(p.x) <= 2.8)
	var sway_root: Node3D = _ch2b_refs.get("bridge_sway_root", null) as Node3D
	if is_instance_valid(sway_root):
		var base_pos: Vector3 = _ch2b_refs.get("bridge_base_pos", Vector3(0.0, 2.2, 0.0)) as Vector3
		var speed_factor: float = clampf(player.velocity.length() / 4.2, 0.0, 1.0) if on_bridge else 0.0
		var amp: float = 1.0 + (0.95 + speed_factor * 0.65 if on_bridge else 0.0)
		var roll_rad: float = (sin(_ch2b_sway_time * 1.15) * 0.018 + sin(_ch2b_sway_time * 2.35) * 0.008) * amp
		var lat_x: float = sin(_ch2b_sway_time * 0.95) * 0.08 * amp
		var bob_y: float = sin(_ch2b_sway_time * 1.85) * 0.045 * amp
		sway_root.position = base_pos + Vector3(lat_x, bob_y, 0.0)
		sway_root.rotation.z = roll_rad

	# Kabut jurang melayang halus ditiup angin
	var mist_arr: Variant = _ch2b_refs.get("mist_layers", [])
	if mist_arr is Array:
		for i: int in range((mist_arr as Array).size()):
			var ml: MeshInstance3D = (mist_arr as Array)[i] as MeshInstance3D
			if is_instance_valid(ml):
				var dir: float = 1.0 if (i % 2 == 0) else -1.0
				ml.position.x = sin(_ch2b_sway_time * (0.14 + float(i) * 0.03) * dir + float(i) * 1.3) * 9.5

	# Dinamika volume angin jurang & derit kayu jembatan gantung
	if on_bridge != _ch2b_wind_boosted:
		_ch2b_wind_boosted = on_bridge
		AudioManager.play_ambient("res://assets/audio/sfx/amb_canyon_wind.ogg", -6.2 if on_bridge else -11.5)
	if on_bridge:
		_ch2b_creak_timer -= delta
		if _ch2b_creak_timer <= 0.0:
			_ch2b_creak_timer = randf_range(3.0, 4.8)
			AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -11.0, 0.14)

	# Voiceline momen besar Bab 2B: naik jembatan gantung, tengah jembatan, dan melihat Gapura Dukuh Sela
	if on_bridge and not _ch2b_bridge_enter_voiced:
		_ch2b_bridge_enter_voiced = true
		AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2b_bridge_enter.ogg", -1.0)
		GameManager.push_notification("Jembatan Gantung Jurang", "Bima: \"Serius harus nyebrang lewat sini? Jurangnya dalam banget. Pelan-pelan, Bima, jangan lihat ke bawah.\"", 4.5)
	if on_bridge and absf(p.z) <= 5.0 and not _ch2b_bridge_mid_voiced and not AudioManager.is_voice_playing():
		_ch2b_bridge_mid_voiced = true
		AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2b_bridge_mid.ogg", -1.0)
		GameManager.push_notification("Tengah Jembatan", "Bima: \"Aduh, goyang banget lagi. Tahan, dikit lagi sampai seberang.\"", 3.8)
	if p.z <= -55.0 and not _ch2b_gapura_voiced and not AudioManager.is_voice_playing():
		_ch2b_gapura_voiced = true
		AudioManager.play_voice("res://assets/audio/voices/voice_bima_ch2b_see_gapura.ogg", -1.0)
		GameManager.push_notification("Gapura Dukuh Sela", "Bima: \"Dukuh Sela. Jadi beneran ada di balik jurang ini.\"", 4.2)

	# Panggilan Radio HT Pak Hendra yang terputus statis setelah menyeberang ke punggung bukit utara
	if p.z < -24.0 and not QuestManager.ch2b_hendra_ht_done:
		QuestManager.handle_story_action("ch2b_hendra_ht")

	# Fallback otomatis: jika pemain berjalan menembus Gapura Dukuh Sela (z <= -79.4), langsung masuk Bab 3
	if p.z <= -79.4 and absf(p.x) <= 5.2 and GameManager.state == GameManager.GameState.PLAYING:
		_ch2b_entering_ch3 = true
		QuestManager.handle_story_action("ch2b_enter_dukuh_sela")
		return

	# Jaring pengaman jika pemain terjatuh jauh ke dalam jurang
	if p.y < -15.0:
		GameManager.apply_damage(15.0, "Terjatuh ke Jurang Kabut")
		AudioManager.play_sfx("res://assets/audio/sfx/amb_canyon_wind.ogg", -4.0, 0.08)
		GameManager.push_notification("Terjatuh ke Jurang Kabut!", "Bima berhasil berpegangan di tepi tebing selatan. Seberangi jembatan gantung dengan hati-hati!", 4.5)
		player.teleport_to(Vector3(0.0, TerrainBuilder.height_at(0.0, 20.6, false) + 0.25, 20.6), 0.0)


func _update_dynamic_npcs(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	_npc_update_accum += delta
	if _npc_update_accum < 0.10:
		return
	var step_dt: float = _npc_update_accum
	_npc_update_accum = 0.0
	delta = step_dt
	var npcs: Array[Node] = get_tree().get_nodes_in_group("dynamic_npc")
	if npcs.is_empty():
		return
	var p_pos: Vector3 = player.global_position if player != null else Vector3.ZERO
	var max_anim_dist_sq: float = (32.0 * 32.0) if GameManager.gfx_low_fx else (48.0 * 48.0)
	const ONESHOT_ANIMS: PackedStringArray = ["Interact", "PickUp_Table", "Yes", "Idle_Rail_Call", "Chest_Open", "Consume"]
	for n: Node in npcs:
		var npc: Node3D = n as Node3D
		if npc == null or not is_instance_valid(npc) or not npc.visible:
			continue
		var is_far_npc: bool = player != null and npc.global_position.distance_squared_to(p_pos) > max_anim_dist_sq
		var ap_cull: AnimationPlayer = npc.get_meta("cached_ap", null) as AnimationPlayer
		if ap_cull == null or not is_instance_valid(ap_cull):
			ap_cull = WorldBuilder._find_animation_player(npc)
			if ap_cull != null:
				npc.set_meta("cached_ap", ap_cull)
		if ap_cull != null:
			if ap_cull.active == is_far_npc:
				ap_cull.active = not is_far_npc
		if is_far_npc:
			continue
		var is_seated: bool = str(npc.get_meta("talk_anim", "")).begins_with("Sitting")
		if not is_seated:
			var target_yaw: float = float(npc.get_meta("target_yaw", npc.rotation.y))
			npc.rotation.y = lerp_angle(npc.rotation.y, target_yaw, minf(delta * 5.0, 1.0))

		var talk_t: float = float(npc.get_meta("talk_timer", 0.0))
		if talk_t > 0.0:
			var voice_active: bool = AudioManager.is_voice_playing()
			if voice_active:
				talk_t = maxf(talk_t - delta, 0.35)
			elif talk_t < 6.6:
				talk_t = 0.0
			else:
				talk_t -= delta
			npc.set_meta("talk_timer", maxf(0.0, talk_t))
			if talk_t <= 0.0:
				npc.set_meta("target_yaw", float(npc.get_meta("base_yaw", npc.rotation.y)))
				var pool_r: PackedStringArray = npc.get_meta("anim_pool", PackedStringArray(["Idle"])) as PackedStringArray
				var idle_back: String = "Sitting_Idle" if is_seated else (pool_r[0] if not pool_r.is_empty() else "Idle")
				if ap_cull != null:
					WorldBuilder.play_npc_animation(ap_cull, idle_back, true)
				npc.set_meta("pose_timer", randf_range(7.0, 13.0))
			continue

		var oneshot_t: float = float(npc.get_meta("oneshot_return_timer", 0.0))
		if oneshot_t > 0.0:
			oneshot_t -= delta
			npc.set_meta("oneshot_return_timer", maxf(0.0, oneshot_t))
			if oneshot_t <= 0.0:
				var pool_o: PackedStringArray = npc.get_meta("anim_pool", PackedStringArray(["Idle"])) as PackedStringArray
				if ap_cull != null and not pool_o.is_empty():
					WorldBuilder.play_npc_animation(ap_cull, pool_o[0], true)
			continue

		var pose_t: float = float(npc.get_meta("pose_timer", 9.0)) - delta
		if pose_t <= 0.0:
			var pool: PackedStringArray = npc.get_meta("anim_pool", PackedStringArray()) as PackedStringArray
			if pool.size() > 1:
				var cur_i: int = int(npc.get_meta("pose_index", 0))
				var next_i: int = (cur_i + 1 + (randi() % maxi(1, pool.size() - 1))) % pool.size()
				npc.set_meta("pose_index", next_i)
				var next_anim: String = pool[next_i]
				var is_oneshot: bool = ONESHOT_ANIMS.has(next_anim)
				if ap_cull != null:
					WorldBuilder.play_npc_animation(ap_cull, next_anim, not is_oneshot)
				if is_oneshot:
					npc.set_meta("oneshot_return_timer", 2.6)
			npc.set_meta("pose_timer", randf_range(8.5, 14.5))
		else:
			npc.set_meta("pose_timer", pose_t)


func _update_phantom_apparitions(delta: float) -> void:
	if player == null or GameManager.ch2_day_patrol_mode:
		return
	_phantom_update_accum += delta
	if _phantom_update_accum < 0.10:
		return
	_phantom_update_accum = 0.0
	var nodes: Array[Node] = get_tree().get_nodes_in_group("phantom_apparition")
	if nodes.is_empty():
		return
	var p_pos: Vector3 = player.global_position
	for n: Node in nodes:
		var ph: Node3D = n as Node3D
		if ph == null or not is_instance_valid(ph) or bool(ph.get_meta("triggered", false)):
			continue
		var trig_d: float = float(ph.get_meta("trigger_dist", 12.5))
		var dist_sq: float = p_pos.distance_squared_to(ph.global_position)
		var pre_d: float = trig_d + 6.5
		if not bool(ph.get_meta("pre_react_done", false)) and dist_sq <= pre_d * pre_d:
			ph.set_meta("pre_react_done", true)
			var to_p: Vector3 = p_pos - ph.global_position
			if to_p.length_squared() > 0.01:
				ph.rotation.y = atan2(to_p.x, to_p.z)
			var ap_ph: AnimationPlayer = WorldBuilder._find_animation_player(ph)
			if ap_ph != null:
				WorldBuilder.play_npc_animation(ap_ph, "Zombie_Scratch", false)
		if dist_sq <= trig_d * trig_d:
			ph.set_meta("triggered", true)
			var v_path: String = str(ph.get_meta("voice_path", ""))
			if not v_path.is_empty():
				AudioManager.play_voice(v_path, -1.5)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -7.0, 0.06)
			GameManager.horror_pulse.emit(0.55)
			GameManager.push_notification(
				str(ph.get_meta("whisper_title", "Penampakan di Kabut")),
				str(ph.get_meta("whisper_text", "Sosok bayangan itu lenyap ditelan kabut...")),
				6.0
			)
			var tw: Tween = ph.create_tween()
			tw.tween_property(ph, "scale", Vector3(0.05, 1.35, 0.05), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.tween_callback(ph.queue_free)


func _start_day4_desa_arrival_cutscene() -> void:
	if _story_cs_active or _intro_active:
		return
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1:
		return
	if GameManager.ch1_sub_zone != GameManager.Ch1SubZone.DESA_PENYANGGA:
		return
	if GameManager.current_day != 4 or QuestManager.ch1_day4_desa_visited:
		return
	_start_story_cutscene("ch1_day4_desa_meet")


func _start_day5_office_arrival_cutscene() -> void:
	if _story_cs_active or _intro_active:
		return
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_1:
		return
	if GameManager.ch1_sub_zone != GameManager.Ch1SubZone.KANTOR_DINAS:
		return
	if GameManager.current_day != 5 or QuestManager.ch1_day5_nita_greeted or QuestManager.ch1_day5_office_visited:
		return
	_start_story_cutscene("ch1_day5_office_arrival")


func _kalirejo_surface_y(x: float, z: float) -> float:
	var ty: float = TerrainBuilder.height_at(x, z, false)
	if absf(x) <= 12.2 and absf(z) <= 12.2:
		var office_slab_y: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.32
		return maxf(ty, office_slab_y)
	if x >= -6.9 and x <= -1.5 and z >= 28.4 and z <= 31.2:
		var halte_slab_y: float = TerrainBuilder.height_at(-4.2, 29.8, false) + 0.16
		return maxf(ty, halte_slab_y)
	if absf(x) <= 3.3 and z >= 27.9 and z <= 37.7:
		var walkway_slab_y: float = TerrainBuilder.height_at(0.0, 0.0, false) + 0.10
		return maxf(ty, walkway_slab_y)
	if absf(x) <= 5.95 and z >= 36.2 and z <= 44.4:
		var warung_slab_y: float = TerrainBuilder.height_at(0.0, 40.5, false) + 0.24
		return maxf(ty, warung_slab_y)
	if z >= 138.5 and z <= 194.0:
		var road_cx: float = TerrainBuilder.kalirejo_gang_x(140.0) + sin((z - 140.0) * 0.085) * 1.45
		if absf(x - road_cx) <= 2.25:
			return maxf(ty, 0.11)
	return ty


func _update_day4_kalirejo_companions(delta: float) -> void:
	if player == null:
		return
	var trio_active: bool = (
		GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1
		and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA
		and GameManager.current_day == 4
		and QuestManager.ch1_day4_desa_visited
		and not QuestManager.ch1_day4_returned_post
	)
	player.sprint_disabled = trio_active
	if not trio_active:
		return

	var p_pos: Vector3 = player.global_position
	# Perbarui arah jalan hanya ketika Bima benar-benar berpindah posisi (bukan saat hanya menengok kamera!)
	var move_delta: Vector3 = Vector3(p_pos.x - _day4_last_player_pos.x, 0.0, p_pos.z - _day4_last_player_pos.z)
	var player_moved: bool = move_delta.length_squared() > 0.0036
	if player_moved:
		_day4_walk_dir = _day4_walk_dir.lerp(move_delta.normalized(), minf(1.0, delta * 8.0)).normalized()
		_day4_last_player_pos = p_pos
	elif _day4_last_player_pos == Vector3.ZERO:
		_day4_last_player_pos = p_pos

	var right: Vector3 = Vector3(_day4_walk_dir.z, 0.0, -_day4_walk_dir.x)
	var specs: Array[Dictionary] = [
		{"key": "jaka", "back": 1.85, "side": -1.10},
		{"key": "sari", "back": 2.15, "side": 1.10},
	]
	for sp: Dictionary in specs:
		var ck: String = str(sp["key"])
		if not _ch1_sub_npcs.has(ck) or not (_ch1_sub_npcs[ck] is Dictionary):
			continue
		var c_node: Node3D = _ch1_sub_npcs[ck].get("node", null) as Node3D
		var c_anim: AnimationPlayer = _ch1_sub_npcs[ck].get("anim", null) as AnimationPlayer
		if not is_instance_valid(c_node):
			continue
		var cur_st: String = str(_day4_companion_anim_state.get(ck, "idle"))
		var to_p_dx: float = p_pos.x - c_node.position.x
		var to_p_dz: float = p_pos.z - c_node.position.z
		var dist_to_player: float = sqrt(to_p_dx * to_p_dx + to_p_dz * to_p_dz)
		var tgt: Vector3 = p_pos - _day4_walk_dir * float(sp["back"]) + right * float(sp["side"])
		var dx: float = tgt.x - c_node.position.x
		var dz: float = tgt.z - c_node.position.z
		var dist_sq: float = dx * dx + dz * dz
		if dist_to_player > 18.0:
			var ny_tp: float = _kalirejo_surface_y(tgt.x, tgt.z)
			c_node.position = Vector3(tgt.x, ny_tp, tgt.z)
			if cur_st != "idle":
				_day4_companion_anim_state[ck] = "idle"
				WorldBuilder.play_npc_animation(c_anim, "idle")
			continue
		# Jika Bima diam (hanya menengok) dan pendamping sudah dekat (< 3.4m), jangan ikut geser/memutari Bima
		var should_walk: bool = (dist_to_player > 3.4) or (player_moved and dist_sq > (0.85 if cur_st == "walk" else 1.55) * (0.85 if cur_st == "walk" else 1.55)) or (cur_st == "walk" and dist_sq > 0.90 * 0.90 and dist_to_player > 2.2)
		if should_walk and dist_sq > 0.25:
			var dist: float = sqrt(dist_sq)
			var spd: float = clampf(dist * 1.35, 1.75, 3.65)
			var step_d: float = minf(dist, spd * delta)
			var nx: float = c_node.position.x + (dx / dist) * step_d
			var nz: float = c_node.position.z + (dz / dist) * step_d
			var ny: float = _kalirejo_surface_y(nx, nz)
			c_node.position = Vector3(nx, ny, nz)
			c_node.rotation.y = lerp_angle(c_node.rotation.y, atan2(dx, dz), minf(1.0, delta * 7.5))
			if cur_st != "walk":
				_day4_companion_anim_state[ck] = "walk"
				WorldBuilder.play_npc_animation(c_anim, "walk")
		else:
			if dist_to_player > 0.4:
				c_node.rotation.y = lerp_angle(c_node.rotation.y, atan2(to_p_dx, to_p_dz), minf(1.0, delta * 3.5))
			if cur_st != "idle":
				_day4_companion_anim_state[ck] = "idle"
				WorldBuilder.play_npc_animation(c_anim, "idle")

	# Obrolan santai bertiga sambil berjalan menyusuri gang warga (masing-masing 1x)
	if not QuestManager.ch1_busi_collected:
		if p_pos.z >= 50.0 and not bool(_day4_banter_played.get("b1", false)):
			_day4_banter_played["b1"] = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_walk_banter_1.ogg", -1.5)
			GameManager.push_notification("Obrolan di Gang Kampung", "Jaka: \"Lumayan adem juga ya gang Desa Kalirejo ini...\"  Bima: \"Untung kalian mau ikut nemenin.\"", 15.0)
		elif p_pos.z >= 72.0 and not bool(_day4_banter_played.get("b2", false)):
			_day4_banter_played["b2"] = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_walk_banter_2.ogg", -1.5)
			GameManager.push_notification("Obrolan di Gang Kampung", "Sari: \"Pernah dengar warga cerita soal Dukuh Sela nggak?\"  Bima: \"Di buku log pos memang ada beberapa catatan aneh di jalur utara.\"", 18.5)
		elif p_pos.z >= 110.0 and not bool(_day4_banter_played.get("b3", false)):
			_day4_banter_played["b3"] = true
			AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_walk_banter_3.ogg", -1.5)
			GameManager.push_notification("Menuju Hamparan Sawah", "Jaka: \"Wah, di ujung gang langsung hamparan sawah luas ya.\"  Sari: \"Tapi kabut di lereng atas Gunung Sela dari siang tadi nggak kunjung hilang.\"", 16.5)

		# Teguran Jaka / Sari jika pemain menjauh dari arah objektif gang warga
		_day4_offroute_cd = maxf(0.0, _day4_offroute_cd - delta)
		var active_obj: Dictionary = QuestManager.get_active_objective_data()
		var obj_id: String = str(active_obj.get("id", ""))
		var obj_pos2: Vector2 = active_obj.get("target_pos", Vector2.ZERO) as Vector2
		if obj_id in ["kalirejo_quest_sumur", "kalirejo_quest_lincak", "kalirejo_quest_sawah"]:
			var obj_dist: float = Vector2(p_pos.x, p_pos.z).distance_to(obj_pos2)
			if obj_id != _day4_last_obj_id:
				_day4_last_obj_id = obj_id
				_day4_min_obj_dist = obj_dist
			elif obj_dist < _day4_min_obj_dist:
				_day4_min_obj_dist = obj_dist
			var off_north: bool = p_pos.z < 18.0
			var gang_cx: float = TerrainBuilder.kalirejo_gang_x(clampf(p_pos.z, 36.0, 152.0))
			var off_corridor: bool = absf(p_pos.x - gang_cx) > 16.5
			var drifted_away: bool = off_corridor and obj_dist > (_day4_min_obj_dist + 16.0) and obj_dist > 22.0
			if (off_north or drifted_away) and _day4_offroute_cd <= 0.0:
				_day4_offroute_cd = 18.0
				_day4_min_obj_dist = obj_dist
				_day4_offroute_toggle += 1
				if (_day4_offroute_toggle % 2) == 1:
					AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_offroute_jaka.ogg", -1.0)
					GameManager.push_notification("Jaka Mengingatkan", "\"Eh Mas Bima, kayaknya bukan lewat sini deh! Tadi Pak Slamet bilang masuk gang warga ke arah selatan.\"", 7.0)
				else:
					AudioManager.play_voice("res://assets/audio/voices/voice_ch1_day4_offroute_sari.ogg", -1.0)
					GameManager.push_notification("Sari Mengingatkan", "\"Mas Bima, kita agak kejauhan dari arah tujuan nih. Ayo balik ke gang kampung, petani pompa airnya ada di sawah belakang.\"", 7.5)


var _active_stones: Array[Dictionary] = []


func _on_distraction_stone_thrown(origin: Vector3, velocity: Vector3) -> void:
	var stone := MeshInstance3D.new()
	stone.name = "DistractionStone"
	var sm := SphereMesh.new()
	sm.radius = 0.075
	sm.height = 0.13
	sm.radial_segments = 8
	sm.rings = 5
	stone.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.22, 0.20)
	mat.roughness = 0.94
	stone.material_override = mat
	add_child(stone)
	stone.global_position = origin
	_active_stones.append({
		"node": stone,
		"vel": velocity,
		"bounced": false,
		"life": 3.5,
	})


func _step_distraction_stones(delta: float) -> void:
	if _active_stones.is_empty():
		return
	var flat_kalirejo: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1)
	var i: int = _active_stones.size() - 1
	while i >= 0:
		var st: Dictionary = _active_stones[i]
		var node: Node3D = st["node"] as Node3D
		var vel: Vector3 = st["vel"] as Vector3
		var life: float = float(st["life"]) - delta
		st["life"] = life
		if node == null or not is_instance_valid(node) or life <= 0.0:
			if node != null and is_instance_valid(node):
				node.queue_free()
			_active_stones.remove_at(i)
			i -= 1
			continue
		vel.y -= 18.5 * delta
		var next_pos: Vector3 = node.global_position + vel * delta
		var ground_y: float = TerrainBuilder.height_at(next_pos.x, next_pos.z, flat_kalirejo) + 0.06
		if next_pos.y <= ground_y:
			next_pos.y = ground_y
			if not bool(st["bounced"]):
				st["bounced"] = true
				vel.x *= 0.38
				vel.z *= 0.38
				vel.y = absf(vel.y) * 0.26
				AudioManager.play_sfx_3d("res://assets/audio/sfx/footsteps_horror.ogg", next_pos, -4.5, 36.0)
				GameManager.noise_emitted.emit(next_pos, 34.0, "distraction_stone")
				st["life"] = minf(life, 1.4)
			else:
				vel = Vector3.ZERO
		node.global_position = next_pos
		st["vel"] = vel
		i -= 1
