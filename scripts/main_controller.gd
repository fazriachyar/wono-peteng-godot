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
var _guardian_wp_idx: int = 0
var _cave_entered_notified: bool = false
var _cave_noise_meter: float = 0.0
var _jumpscare_timer: float = 0.0
var _night_stalker: Node3D = null
var _night_grass_timer: float = 0.0
var _night_grass_jumpscare_timer: float = 0.0
var _night_grass_cooldown: float = 0.0
var _night_grass_warned: bool = false
var _menu_time: float = 0.0
var _ambient_scare_timer: float = 28.0
var _fork_trigger_cooldown: float = 0.0

# State Cutscene Cinematic Awal (Bima turun dari bus di jalan aspal -> terima chat Pak Hendra)
var _intro_active: bool = false
var _intro_time: float = 0.0
var _intro_stage: int = 0
var _intro_bus: Node3D = null

# Waypoint patroli Penunggu Gua yang mengikuti lorong labirin berkelok baru (z = 84..120)
const CAVE_PATROL_WAYPOINTS: Array[Vector3] = [
	Vector3(-10.5, 0.0, 91.5),
	Vector3(0.0, 0.0, 91.5),
	Vector3(10.5, 0.0, 91.5),
	Vector3(10.5, 0.0, 106.5),
	Vector3(0.0, 0.0, 106.5),
	Vector3(-10.5, 0.0, 106.5),
	Vector3(-0.5, 0.0, 113.5),
]


func _ready() -> void:
	menu_camera.near = 0.15
	menu_camera.far = 195.0
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if GameManager.quality_low else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun_light.directional_shadow_max_distance = 62.0

	_setup_dynamic_sky()

	GameManager.state_changed.connect(_on_state_changed)
	GameManager.chapter_changed.connect(_on_chapter_changed)
	GameManager.forest_zone_changed.connect(_on_forest_zone_changed)

	if mobile_hud.has_method("bind_player"):
		mobile_hud.call("bind_player", player)
	if mobile_hud.has_signal("cutscene_skip_requested"):
		mobile_hud.connect("cutscene_skip_requested", _finish_intro_cutscene)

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
	_cleanup_intro_cutscene()
	for child: Node in world_root.get_children():
		child.queue_free()
	_house_lights.clear()
	_guardian = null
	_guardian_wp_idx = 0
	_cave_entered_notified = false
	_cave_noise_meter = 0.0
	_jumpscare_timer = 0.0
	_guardian_hit_cooldown = 0.0
	_night_stalker = null
	_night_grass_timer = 0.0
	_night_grass_jumpscare_timer = 0.0
	_night_grass_cooldown = 0.0
	_night_grass_warned = false

	var is_ch2: bool = (chapter == GameManager.ChapterId.CHAPTER_2)
	_fork_trigger_cooldown = 2.0
	TerrainBuilder.ch2_variant = GameManager.ch2_loop_seed if is_ch2 else 0
	TerrainBuilder.ch2_biome = int(GameManager.ch2_zone) if is_ch2 else 0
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
	_night_stalker = WorldBuilder.create_night_stalker()
	world_root.add_child(_night_stalker)

	if is_ch2:
		var sy: float = TerrainBuilder.height_at(0.0, -108.0, true)
		player.teleport_to(Vector3(0.0, sy + 0.35, -108.0), PI)
		AudioManager.play_music("res://assets/audio/music/music_forbidden_forest.ogg", -14.5)
		var amb_path: String = "res://assets/audio/sfx/amb_pt_loop.wav"
		match GameManager.ch2_zone:
			GameManager.ForestZone.JURANG_AKAR:
				amb_path = "res://assets/audio/sfx/amb_jurang_akar.wav"
			GameManager.ForestZone.RAWA_KABUT:
				amb_path = "res://assets/audio/sfx/amb_rawa_kabut.wav"
			GameManager.ForestZone.RIMBA_PEMBALAK:
				amb_path = "res://assets/audio/sfx/amb_rimba_pembalak.wav"
		AudioManager.play_ambient(amb_path, -13.0)
	else:
		# Spawn awal di seberang selatan jalan aspal (z = 59.5), menghadap utara ke jalan & gang hutan
		var sy: float = TerrainBuilder.height_at(0.0, 59.5, false)
		player.teleport_to(Vector3(0.0, sy + 0.08, 59.5), 0.0)
		AudioManager.play_music("res://assets/audio/music/music_intro_fade.ogg", -16.0)
		AudioManager.play_ambient("res://assets/audio/sfx/leaves_wind.ogg", -16.0)
		if GameManager.state == GameManager.GameState.PLAYING and GameManager.intro_cutscene_pending:
			GameManager.intro_cutscene_pending = false
			_start_intro_cutscene()
	forest_spawner.update_player_focus(menu_camera.global_position if GameManager.state == GameManager.GameState.MAIN_MENU else player.global_position)


func _on_chapter_changed(new_chapter: GameManager.ChapterId) -> void:
	_rebuild_world(new_chapter)


func _on_forest_zone_changed(_zone: GameManager.ForestZone, _loop_count: int) -> void:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2:
		_rebuild_world(GameManager.ChapterId.CHAPTER_2)


func _on_state_changed(new_state: GameManager.GameState) -> void:
	var is_menu: bool = (new_state == GameManager.GameState.MAIN_MENU)
	if is_menu and _intro_active:
		_cleanup_intro_cutscene()
	menu_camera.current = is_menu or (_intro_active and _intro_stage < 2)
	player.camera.current = not menu_camera.current
	if is_menu:
		AudioManager.play_music("res://assets/audio/music/music_main_menu.ogg", -15.0)


func _start_intro_cutscene() -> void:
	_intro_active = true
	_intro_time = 0.0
	_intro_stage = 0
	player.input_locked = true
	menu_camera.current = true
	player.camera.current = false
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Spawn Bus Antar-Desa di jalan aspal tepat di seberang Bima (z = 52.0)
	_intro_bus = _build_intro_bus()
	var bus_y: float = TerrainBuilder.height_at(2.0, 52.0, false) + 0.06
	_intro_bus.position = Vector3(2.0, bus_y, 52.0)
	world_root.add_child(_intro_bus)

	AudioManager.play_sfx("res://assets/audio/sfx/generator_loop.ogg", -14.0, 0.0)
	if mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", true)
	if mobile_hud.has_method("set_cutscene_subtitle"):
		mobile_hud.call("set_cutscene_subtitle", "13:00 WIB — Jalan Lintas Sektor IV KM 14.\nBima baru saja turun dari bus antar-desa dan berdiri di seberang jalan...")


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

	var back_win: MeshInstance3D = MeshInstance3D.new()
	var bwm: BoxMesh = BoxMesh.new()
	bwm.size = Vector3(0.08, 0.92, 2.05)
	back_win.mesh = bwm
	back_win.position = Vector3(-4.42, 2.20, 0.0)
	back_win.material_override = glass_mat
	bus.add_child(back_win)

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

	# Fase 0 (0.0 - 4.5s): Tempo santai & sinematik — bus berhenti di seberang jalan, kamera meluncur pelan
	if _intro_time < 4.5:
		var t0: float = _intro_time / 4.5
		var smooth0: float = t0 * t0 * (3.0 - 2.0 * t0)
		var cam_pos: Vector3 = Vector3(lerpf(-3.2, -1.5, smooth0), TerrainBuilder.height_at(-2.0, 61.5, false) + 1.82, lerpf(62.0, 60.5, smooth0))
		menu_camera.global_position = cam_pos
		if _intro_bus != null and is_instance_valid(_intro_bus):
			menu_camera.look_at(_intro_bus.global_position + Vector3(0.0, 1.65, 0.0), Vector3.UP)
	# Fase 1 (4.5 - 11.5s): Bus perlahan melaju meninggalkan KM 14 (7 detik penuh), kamera mengikuti lalu menoleh ke hutan
	elif _intro_time < 11.5:
		if _intro_stage < 1:
			_intro_stage = 1
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bus antar-desa perlahan melaju meninggalkan jalan aspal.\nKini hanya tersisa sunyi dan jalan setapak menuju Pos Sektor IV...")
		var t1: float = (_intro_time - 4.5) / 7.0
		var bus_ease: float = t1 * t1 * (2.2 - 1.2 * t1)
		if _intro_bus != null and is_instance_valid(_intro_bus):
			var bx: float = lerpf(2.0, 92.0, clampf(bus_ease, 0.0, 1.0))
			_intro_bus.position.x = bx
			_intro_bus.position.y = TerrainBuilder.height_at(bx, 52.0, false) + 0.06
		var cam_smooth: float = t1 * t1 * (3.0 - 2.0 * t1)
		var cam_pos: Vector3 = Vector3(lerpf(-1.5, 0.0, cam_smooth), TerrainBuilder.height_at(0.0, 59.5, false) + 1.72, lerpf(60.5, 59.5, cam_smooth))
		menu_camera.global_position = cam_pos
		var pan_t: float = clampf((t1 - 0.18) / 0.82, 0.0, 1.0)
		var pan_smooth: float = pan_t * pan_t * (3.0 - 2.0 * pan_t)
		var look_target: Vector3 = Vector3(lerpf(16.0, 0.0, pan_smooth), TerrainBuilder.height_at(0.0, 42.0, false) + 1.75, lerpf(52.0, 32.0, pan_smooth))
		menu_camera.look_at(look_target, Vector3.UP)
	# Fase 2 (11.5 - 13.5s): Masuk POV Bima, terdengar nada pesan masuk — chat dibaca saat pemain membuka HP!
	else:
		if _intro_stage < 2:
			_intro_stage = 2
			menu_camera.current = false
			player.camera.current = true
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -5.0, 0.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Ponsel bergetar di saku... Ada pesan masuk dari Pak Hendra.")
		if _intro_bus != null and is_instance_valid(_intro_bus):
			_intro_bus.position.x += delta * 18.0
		if _intro_time >= 13.5:
			_finish_intro_cutscene()


func _finish_intro_cutscene() -> void:
	if not _intro_active:
		return
	_cleanup_intro_cutscene()
	if mobile_hud != null and mobile_hud.has_method("mark_intro_chat_unread"):
		mobile_hud.call("mark_intro_chat_unread")
	GameManager.push_notification(
		"Pesan Masuk — Pak Hendra",
		"Buka HP [P] atau ketuk ikon HP di kanan atas untuk membaca chat tugas dari Pak Hendra.",
		6.5
	)


func _cleanup_intro_cutscene() -> void:
	_intro_active = false
	_intro_time = 0.0
	_intro_stage = 0
	if _intro_bus != null and is_instance_valid(_intro_bus):
		_intro_bus.queue_free()
	_intro_bus = null
	if player != null:
		player.input_locked = false
		if player.equipment_rig != null:
			player.equipment_rig.set_phone_open(false)
	if mobile_hud != null and mobile_hud.has_method("set_cutscene_active"):
		mobile_hud.call("set_cutscene_active", false)
	if GameManager.state == GameManager.GameState.PLAYING:
		menu_camera.current = false
		player.camera.current = true
		if not GameManager.is_touch_mode():
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _process(delta: float) -> void:
	_menu_time += delta
	_update_atmosphere(delta)

	if GameManager.state == GameManager.GameState.MAIN_MENU:
		_animate_menu_camera()
		forest_spawner.update_player_focus(menu_camera.global_position)
		return

	if _intro_active:
		_update_intro_cutscene(delta)
		forest_spawner.update_player_focus(player.global_position)
		return

	forest_spawner.update_player_focus(player.global_position)

	if GameManager.state != GameManager.GameState.PLAYING:
		return

	# Auto-trigger tiba di Pos Sektor IV saat pemain mendekati rumah pos di Chapter 1
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not QuestManager.ch1_arrived_post:
		if Vector2(player.global_position.x, player.global_position.z).length() < 9.5:
			QuestManager.handle_story_action("arrive_post")

	# Deteksi perempatan tanpa tanda di Hutan Larangan P.T. (menghadap +Z: Kiri = +X, Lurus = +Z, Kanan = -X)
	_fork_trigger_cooldown = maxf(0.0, _fork_trigger_cooldown - delta)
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

	# Patroli & mekanik jumpscare Penunggu Gua di Chapter 2
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and _guardian != null and is_instance_valid(_guardian):
		_update_ch2_guardian(delta)

	# Jumpscare malam (> 20:00) jika keluar dari jalan setapak ke tanah rerumputan!
	_update_night_grass_jumpscare(delta)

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
	var in_cave: bool = (not in_menu) and is_ch2 and (GameManager.ch2_zone != GameManager.ForestZone.LOOP_FOREST) and player.global_position.z >= 81.5 and absf(player.global_position.x) < 17.5

	var active_hour: float = 17.65 if in_menu else GameManager.hour_of_day
	if not in_menu and is_ch2:
		active_hour = fmod(GameManager.hour_of_day, 24.0)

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

	var sunset_factor: float = clampf(1.0 - absf(sun_elev - 0.05) / 0.24, 0.0, 1.0)
	if not in_menu and is_ch2:
		sunset_factor *= 0.35

	if _sky_mat != null:
		_sky_mat.set_shader_parameter("sun_dir", sun_dir)
		_sky_mat.set_shader_parameter("moon_dir", moon_dir)
		_sky_mat.set_shader_parameter("day_factor", day_factor)
		_sky_mat.set_shader_parameter("sunset_factor", sunset_factor)
		_sky_mat.set_shader_parameter("cloud_coverage", 0.68 if is_ch2 else 0.54)

	var use_moon_light: bool = (sun_elev < -0.02)
	var light_dir: Vector3 = moon_dir if use_moon_light else sun_dir
	if light_dir.y < 0.14:
		light_dir.y = 0.14
		light_dir = light_dir.normalized()
	sun_light.look_at_from_position(light_dir * 30.0, Vector3.ZERO, Vector3.UP)

	var day_light_col: Color = Color(1.0, 0.97, 0.91)
	var sunset_light_col: Color = Color(1.0, 0.62, 0.34)
	var moon_light_col: Color = Color(0.46, 0.58, 0.78)
	var active_light_col: Color = moon_light_col.lerp(day_light_col, day_factor).lerp(sunset_light_col, sunset_factor * 0.78)
	sun_light.light_color = active_light_col
	sun_light.light_energy = (0.08 if in_cave else (lerpf(0.28, 1.48, day_factor) * (0.55 if (not in_menu and is_ch2) else 1.0)))

	var day_amb: Color = Color(0.62, 0.70, 0.78)
	var sunset_amb: Color = Color(0.54, 0.40, 0.36)
	var night_amb: Color = Color(0.14, 0.19, 0.28)
	env.ambient_light_color = Color(0.08, 0.09, 0.10) if in_cave else night_amb.lerp(day_amb, day_factor).lerp(sunset_amb, sunset_factor * 0.65)
	env.ambient_light_energy = 0.24 if in_cave else lerpf(0.28, 0.76, day_factor)

	var day_fog_col: Color = Color(0.64, 0.76, 0.85)
	var sunset_fog_col: Color = Color(0.68, 0.44, 0.32)
	var night_fog_col: Color = Color(0.05, 0.075, 0.11)
	if is_ch2 and not in_menu:
		match GameManager.ch2_zone:
			GameManager.ForestZone.JURANG_AKAR:
				night_fog_col = Color(0.055, 0.06, 0.095)
			GameManager.ForestZone.RAWA_KABUT:
				night_fog_col = Color(0.065, 0.105, 0.10)
			GameManager.ForestZone.RIMBA_PEMBALAK:
				night_fog_col = Color(0.075, 0.07, 0.065)
	env.fog_light_color = Color(0.03, 0.035, 0.04) if in_cave else night_fog_col.lerp(day_fog_col, day_factor).lerp(sunset_fog_col, sunset_factor * 0.75)

	var base_fog: float = lerpf(0.022, 0.0072, day_factor)
	if in_menu:
		base_fog = 0.016
	elif in_cave:
		base_fog = 0.034 + GameManager.horror_tension * 0.010
	elif is_ch2:
		base_fog = 0.026 + GameManager.horror_tension * 0.008
		if GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT:
			base_fog += 0.008
	env.fog_density = base_fog + sin(_menu_time * 0.35) * 0.0006
	# Jaga agar kabut malam tidak menghapus detail awan, bulan, dan bintang di langit!
	env.fog_sky_affect = 0.24 if (in_cave or (is_ch2 and GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT)) else 0.16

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
	var in_cave: bool = (p_pos.z >= 81.5 and absf(p_pos.x) < 17.5)

	if _jumpscare_timer > 0.0:
		_jumpscare_timer -= delta
		var cam_fwd: Vector3 = -player.camera.global_transform.basis.z
		cam_fwd.y = 0.0
		if cam_fwd.length_squared() < 0.001:
			cam_fwd = Vector3(0.0, 0.0, 1.0)
		cam_fwd = cam_fwd.normalized()
		var jitter: Vector3 = Vector3(sin(_menu_time * 55.0) * 0.06, cos(_menu_time * 48.0) * 0.05, 0.0)
		_guardian.global_position = Vector3(p_pos.x, p_pos.y + 0.15, p_pos.z) + cam_fwd * 1.35 + jitter
		_guardian.look_at(Vector3(p_pos.x, _guardian.global_position.y, p_pos.z), Vector3.UP)
		if _jumpscare_timer <= 0.0:
			var retreat_wp: Vector3 = CAVE_PATROL_WAYPOINTS[(_guardian_wp_idx + 3) % CAVE_PATROL_WAYPOINTS.size()]
			retreat_wp.y = TerrainBuilder.height_at(retreat_wp.x, retreat_wp.z, true) + 1.35
			_guardian.global_position = retreat_wp
		return

	if in_cave:
		if not _cave_entered_notified:
			_cave_entered_notified = true
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_cave_whisper.wav")
			GameManager.push_notification(
				"Gua Labirin Petilasan",
				"Melangkahlah pelan di dalam gua! Berjalan terlalu cepat atau berlari akan memicu Penunggu Gua.",
				6.0
			)

		var horiz_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
		if horiz_speed > 5.2:
			_cave_noise_meter += delta * 2.4
		elif horiz_speed > 4.1:
			_cave_noise_meter += delta * 0.45
		else:
			_cave_noise_meter = maxf(0.0, _cave_noise_meter - delta * 0.90)

		var dist: float = g_pos.distance_to(p_pos)
		if (_cave_noise_meter >= 1.0 or dist < 2.35) and _guardian_hit_cooldown <= 0.0:
			var reason: String = "Langkahmu terlalu cepat! Penunggu Gua menerkammu!" if _cave_noise_meter >= 1.0 else "Penunggu Gua bermata merah menerkammu!"
			_cave_noise_meter = 0.0
			_guardian_hit_cooldown = 5.0
			_jumpscare_timer = 0.65
			GameManager.horror_tension = 1.0
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger.wav", -2.0, 0.04)
			AudioManager.play_sfx("res://assets/audio/voices/voice_ghost_call_1.ogg", -4.0, 0.06)
			GameManager.apply_damage(28.0, reason)
			return
	else:
		_cave_noise_meter = maxf(0.0, _cave_noise_meter - delta * 1.2)

	var dist_now: float = g_pos.distance_to(p_pos)
	var chase_range: float = 16.0 if (in_cave and QuestManager.ch2_final_log_found) else (10.5 if (in_cave and GameManager.flashlight_on) else 6.0)
	if in_cave and dist_now < chase_range:
		var move_dir: Vector3 = p_pos - g_pos
		move_dir.y = 0.0
		if move_dir.length_squared() > 0.01:
			var speed: float = 3.1 if QuestManager.ch2_final_log_found else 2.2
			var next_pos: Vector3 = g_pos + move_dir.normalized() * speed * delta
			next_pos.y = TerrainBuilder.height_at(next_pos.x, next_pos.z, true) + 1.35 + sin(_guardian_phase * 2.2) * 0.08
			_guardian.global_position = next_pos
			_guardian.look_at(Vector3(p_pos.x, next_pos.y, p_pos.z), Vector3.UP)
	else:
		var target_wp: Vector3 = CAVE_PATROL_WAYPOINTS[_guardian_wp_idx]
		target_wp.y = TerrainBuilder.height_at(target_wp.x, target_wp.z, true) + 1.35 + sin(_guardian_phase * 1.8) * 0.08
		var to_wp: Vector3 = target_wp - g_pos
		to_wp.y = 0.0
		if to_wp.length() < 1.2:
			_guardian_wp_idx = (_guardian_wp_idx + 1) % CAVE_PATROL_WAYPOINTS.size()
		else:
			var step_pos: Vector3 = g_pos + to_wp.normalized() * 2.1 * delta
			step_pos.y = target_wp.y
			_guardian.global_position = step_pos
			_guardian.look_at(Vector3(target_wp.x, step_pos.y, target_wp.z), Vector3.UP)


func _exit_tree() -> void:
	TerrainBuilder.clear_cache()


func _update_night_grass_jumpscare(delta: float) -> void:
	if _night_stalker == null or not is_instance_valid(_night_stalker):
		return
	_night_grass_cooldown = maxf(0.0, _night_grass_cooldown - delta)

	var p_pos: Vector3 = player.global_position
	# Animasi jumpscare aktif di depan wajah pemain (0.75 detik)
	if _night_grass_jumpscare_timer > 0.0:
		_night_grass_jumpscare_timer -= delta
		var cam_fwd: Vector3 = -player.camera.global_transform.basis.z
		cam_fwd.y = 0.0
		if cam_fwd.length_squared() < 0.001:
			cam_fwd = Vector3(0.0, 0.0, -1.0)
		cam_fwd = cam_fwd.normalized()
		var jitter: Vector3 = Vector3(sin(_menu_time * 58.0) * 0.07, cos(_menu_time * 52.0) * 0.05, 0.0)
		_night_stalker.visible = true
		_night_stalker.global_position = Vector3(p_pos.x, p_pos.y + 0.12, p_pos.z) + cam_fwd * 1.25 + jitter
		_night_stalker.look_at(Vector3(p_pos.x, _night_stalker.global_position.y, p_pos.z), Vector3.UP)
		if _night_grass_jumpscare_timer <= 0.0:
			_night_stalker.visible = false
		return

	var is_after_8pm: bool = (GameManager.hour_of_day >= 20.0 or GameManager.hour_of_day < 5.0)
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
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
		GameManager.push_notification(
			"Rerumputan Malam Berbahaya!",
			"Sudah lewat jam 20:00! Segera kembali ke jalan setapak sebelum sosok gelap menerkammu!",
			3.5
		)
	if _night_grass_timer >= 2.6:
		_night_grass_timer = 0.0
		_night_grass_warned = false
		_night_grass_cooldown = 10.0
		_night_grass_jumpscare_timer = 0.75
		GameManager.horror_tension = 1.0
		AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_stinger.wav", -1.5, 0.04)
		AudioManager.play_voice("res://assets/audio/voices/voice_ghost_call_1.ogg", -3.0)
		GameManager.apply_damage(22.0, "Sosok gelap di rerumputan malam menerkammu! Tetaplah di jalan setapak lewat jam 20:00.")
