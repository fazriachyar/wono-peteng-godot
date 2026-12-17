extends Node3D

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var menu_camera: Camera3D = $MenuCamera
@onready var player: PlayerController = $Player
@onready var world_root: Node3D = $WorldRoot
@onready var forest_spawner: ForestSpawner = $ForestSpawner
@onready var mobile_hud: Control = $HudLayer/MobileHud

var _sky_mat: ShaderMaterial = null
var _house_lights: Array[OmniLight3D] = []
var _guardian: Node3D = null
var _guardian_phase: float = 0.0
var _guardian_hit_cooldown: float = 0.0
var _menu_time: float = 0.0
var _ambient_scare_timer: float = 28.0


func _ready() -> void:
	menu_camera.near = 0.15
	menu_camera.far = 165.0
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if GameManager.quality_low else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun_light.directional_shadow_max_distance = 62.0

	_setup_dynamic_sky()

	GameManager.state_changed.connect(_on_state_changed)
	GameManager.chapter_changed.connect(_on_chapter_changed)

	if mobile_hud.has_method("bind_player"):
		mobile_hud.call("bind_player", player)

	_rebuild_world(GameManager.ChapterId.CHAPTER_1)
	_on_state_changed(GameManager.state)
	AudioManager.play_music("res://assets/audio/music/music_main_menu.ogg", -15.0)
	AudioManager.play_ambient("res://assets/audio/sfx/leaves_wind.ogg", -17.0)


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
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR


func _rebuild_world(chapter: GameManager.ChapterId) -> void:
	for child: Node in world_root.get_children():
		child.queue_free()
	_house_lights.clear()
	_guardian = null

	var is_ch2: bool = (chapter == GameManager.ChapterId.CHAPTER_2)
	TerrainBuilder.build_terrain(world_root, is_ch2)
	var built: Dictionary = WorldBuilder.build_chapter_2(world_root) if is_ch2 else WorldBuilder.build_chapter_1(world_root)
	if forest_spawner != null and forest_spawner.has_method("populate_forest"):
		forest_spawner.populate_forest(is_ch2)
	if built.has("house_lights") and built["house_lights"] is Array:
		for light_item: Variant in built["house_lights"]:
			if light_item is OmniLight3D:
				_house_lights.append(light_item)
	if built.has("guardian") and built["guardian"] is Node3D:
		_guardian = built["guardian"] as Node3D

	if is_ch2:
		var sy: float = TerrainBuilder.height_at(0.0, -28.0, true)
		player.teleport_to(Vector3(0.0, sy + 1.0, -28.0), PI)
		AudioManager.play_music("res://assets/audio/music/music_forbidden_forest.ogg", -14.0)
		AudioManager.play_ambient("res://assets/audio/sfx/night_crickets.ogg", -15.0)
	else:
		# Spawn awal di seberang selatan jalan aspal (z = 59.5), menghadap utara ke jalan & gang hutan
		var sy: float = TerrainBuilder.height_at(0.0, 59.5, false)
		player.teleport_to(Vector3(0.0, sy + 0.08, 59.5), 0.0)
		AudioManager.play_music("res://assets/audio/music/music_intro_fade.ogg", -16.0)
		AudioManager.play_ambient("res://assets/audio/sfx/leaves_wind.ogg", -16.0)
	forest_spawner.update_player_focus(menu_camera.global_position if GameManager.state == GameManager.GameState.MAIN_MENU else player.global_position)


func _on_chapter_changed(new_chapter: GameManager.ChapterId) -> void:
	_rebuild_world(new_chapter)


func _on_state_changed(new_state: GameManager.GameState) -> void:
	var is_menu: bool = (new_state == GameManager.GameState.MAIN_MENU)
	menu_camera.current = is_menu
	player.camera.current = not is_menu
	if is_menu:
		AudioManager.play_music("res://assets/audio/music/music_main_menu.ogg", -15.0)


func _process(delta: float) -> void:
	_menu_time += delta
	_update_atmosphere(delta)

	if GameManager.state == GameManager.GameState.MAIN_MENU:
		_animate_menu_camera()
		forest_spawner.update_player_focus(menu_camera.global_position)
		return

	forest_spawner.update_player_focus(player.global_position)

	if GameManager.state != GameManager.GameState.PLAYING:
		return

	# Auto-trigger tiba di Pos Sektor IV saat pemain mendekati rumah pos di Chapter 1
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not QuestManager.ch1_arrived_post:
		if Vector2(player.global_position.x, player.global_position.z).length() < 9.5:
			QuestManager.handle_story_action("arrive_post")

	# Patroli & ancaman Penjaga Hutan Larangan di Chapter 2
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and _guardian != null and is_instance_valid(_guardian):
		_update_ch2_guardian(delta)

	# Suara horor ambien berkala agar hutan selalu terasa mencekam
	_ambient_scare_timer -= delta
	if _ambient_scare_timer <= 0.0:
		_ambient_scare_timer = randf_range(26.0, 44.0)
		var scares: Array[String] = [
			"res://assets/audio/sfx/distant_night_bird.ogg",
			"res://assets/audio/sfx/wall_knock.ogg",
			"res://assets/audio/sfx/kentongan.ogg",
		]
		AudioManager.play_sfx(scares[randi() % scares.size()], -12.0, 0.08)


func _animate_menu_camera() -> void:
	# Kamera 3D horor sinematik menyapu Pos Sektor IV berkabut tanpa terhalang semak
	var sway: float = sin(_menu_time * 0.14)
	var drift: float = cos(_menu_time * 0.08)
	var pos: Vector3 = Vector3(6.4 + sway * 1.1, 2.35 + sin(_menu_time * 0.22) * 0.10, 15.8 + drift * 1.1)
	var target: Vector3 = Vector3(-0.3 + sway * 0.25, 2.55, 1.2)
	menu_camera.global_position = pos
	menu_camera.look_at(target, Vector3.UP)
	menu_camera.rotate_object_local(Vector3.FORWARD, 0.02 + sin(_menu_time * 0.1) * 0.008)


func _update_atmosphere(_delta: float) -> void:
	var env: Environment = world_env.environment
	if env == null:
		return

	var in_menu: bool = (GameManager.state == GameManager.GameState.MAIN_MENU)
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)

	# Menu utama tampil pada senja dramatis (17:40) agar Pos Sektor IV & langit awan terlihat sinematik;
	# Begitu masuk gameplay Chapter 1 dimulai tepat jam 13:00 (siang hari terang) dan matahari/bulan terus bergerak!
	var active_hour: float = 17.65 if in_menu else GameManager.hour_of_day
	if not in_menu and is_ch2:
		active_hour = fmod(GameManager.hour_of_day, 24.0)

	# Orbit fisik Matahari (06:00 terbit Timur -> 12:00 puncak -> 13:00 tinggi condong Barat -> 18:00 terbenam Barat)
	var solar_angle: float = ((active_hour - 6.0) / 24.0) * TAU
	var sun_dir: Vector3 = Vector3(
		cos(solar_angle) * 0.94,
		sin(solar_angle),
		-0.24
	).normalized()
	var moon_dir: Vector3 = (-sun_dir).normalized()

	var sun_elev: float = sun_dir.y
	var day_factor: float = clampf((sun_elev + 0.08) / 0.36, 0.0, 1.0)
	if not in_menu and is_ch2:
		day_factor *= 0.25

	# Puncak senja/fajar saat matahari dekat cakrawala
	var sunset_factor: float = clampf(1.0 - absf(sun_elev - 0.05) / 0.24, 0.0, 1.0)
	if not in_menu and is_ch2:
		sunset_factor *= 0.35

	# Perbarui shader langit (fisik matahari, fisik bulan, awan bergerak)
	if _sky_mat != null:
		_sky_mat.set_shader_parameter("sun_dir", sun_dir)
		_sky_mat.set_shader_parameter("moon_dir", moon_dir)
		_sky_mat.set_shader_parameter("day_factor", day_factor)
		_sky_mat.set_shader_parameter("sunset_factor", sunset_factor)
		_sky_mat.set_shader_parameter("cloud_coverage", 0.68 if is_ch2 else 0.54)

	# Arah cahaya utama mengikuti Matahari di siang/senja, dan berpindah halus ke Bulan saat malam
	var use_moon_light: bool = (sun_elev < -0.02)
	var light_dir: Vector3 = moon_dir if use_moon_light else sun_dir
	if light_dir.y < 0.14:
		light_dir.y = 0.14
		light_dir = light_dir.normalized()
	sun_light.look_at_from_position(light_dir * 30.0, Vector3.ZERO, Vector3.UP)

	# Warna & intensitas cahaya siang jam 13:00 yang cerah alami -> hangat saat senja -> biru dingin malam
	var day_light_col: Color = Color(1.0, 0.97, 0.91)
	var sunset_light_col: Color = Color(1.0, 0.62, 0.34)
	var moon_light_col: Color = Color(0.46, 0.58, 0.78)
	var active_light_col: Color = moon_light_col.lerp(day_light_col, day_factor).lerp(sunset_light_col, sunset_factor * 0.78)
	sun_light.light_color = active_light_col
	sun_light.light_energy = lerpf(0.28, 1.48, day_factor) * (0.55 if (not in_menu and is_ch2) else 1.0)

	# Ambient & kabut atmosferik: siang jam 13:00 cerah & tipis, malam/Chapter 2 makin pekat & mencekam
	var day_amb: Color = Color(0.62, 0.70, 0.78)
	var sunset_amb: Color = Color(0.54, 0.40, 0.36)
	var night_amb: Color = Color(0.14, 0.19, 0.28)
	env.ambient_light_color = night_amb.lerp(day_amb, day_factor).lerp(sunset_amb, sunset_factor * 0.65)
	env.ambient_light_energy = lerpf(0.28, 0.76, day_factor)

	var day_fog_col: Color = Color(0.64, 0.76, 0.85)
	var sunset_fog_col: Color = Color(0.68, 0.44, 0.32)
	var night_fog_col: Color = Color(0.05, 0.075, 0.11)
	env.fog_light_color = night_fog_col.lerp(day_fog_col, day_factor).lerp(sunset_fog_col, sunset_factor * 0.75)

	var base_fog: float = lerpf(0.022, 0.0072, day_factor)
	if in_menu:
		base_fog = 0.016
	elif is_ch2:
		base_fog = 0.030 + GameManager.horror_tension * 0.008
	env.fog_density = base_fog + sin(_menu_time * 0.35) * 0.0006

	# Lampu pos menyala terang saat genset aktif
	var genset_mult: float = 1.65 if QuestManager.ch1_genset_running else 0.55
	var flicker: float = 1.0 + sin(_menu_time * 13.0) * 0.05
	for i: int in range(_house_lights.size()):
		var l: OmniLight3D = _house_lights[i]
		if is_instance_valid(l):
			l.light_energy = (2.1 if i == 0 else 1.5) * genset_mult * flicker


func _update_ch2_guardian(delta: float) -> void:
	_guardian_phase += delta * (1.8 if QuestManager.ch2_final_log_found else 1.1)
	_guardian_hit_cooldown = maxf(0.0, _guardian_hit_cooldown - delta)

	var p_pos: Vector3 = player.global_position
	var g_pos: Vector3 = _guardian.global_position
	var dist: float = g_pos.distance_to(p_pos)

	var chase_range: float = 22.0 if QuestManager.ch2_final_log_found else (14.0 if GameManager.flashlight_on else 7.5)
	if dist < chase_range:
		var move_dir: Vector3 = (p_pos - g_pos)
		move_dir.y = 0.0
		if move_dir.length_squared() > 0.01:
			var speed: float = 3.8 if QuestManager.ch2_final_log_found else 2.5
			var next_pos: Vector3 = g_pos + move_dir.normalized() * speed * delta
			next_pos.y = TerrainBuilder.height_at(next_pos.x, next_pos.z, true) + 1.35
			_guardian.global_position = next_pos
		if dist < 2.2 and _guardian_hit_cooldown <= 0.0:
			_guardian_hit_cooldown = 2.4
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger.wav", -5.0, 0.05)
			GameManager.apply_damage(26.0, "Penjaga Hutan Larangan menyerangmu!")
	else:
		var anchor: Vector3 = Vector3(sin(_guardian_phase) * 3.0, 0.0, 41.5 + cos(_guardian_phase * 0.7) * 2.5)
		anchor.y = TerrainBuilder.height_at(anchor.x, anchor.z, true) + 1.35
		_guardian.global_position = g_pos.lerp(anchor, delta * 2.0)


func _exit_tree() -> void:
	TerrainBuilder.clear_cache()
