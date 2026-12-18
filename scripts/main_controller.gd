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
		AudioManager.play_music("res://assets/audio/music/music_forbidden_forest.ogg", -14.0)
		AudioManager.play_ambient("res://assets/audio/sfx/night_crickets.ogg", -15.0)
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
	body_mat.albedo_color = Color(0.14, 0.30, 0.22)
	body_mat.roughness = 0.45
	body_mat.metallic = 0.20

	var stripe_mat: StandardMaterial3D = StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(0.88, 0.78, 0.56)
	stripe_mat.roughness = 0.50

	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.06, 0.09, 0.12)
	glass_mat.roughness = 0.15
	glass_mat.metallic = 0.45

	var wheel_mat: StandardMaterial3D = StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.08, 0.08, 0.09)
	wheel_mat.roughness = 0.90

	var head_mat: StandardMaterial3D = StandardMaterial3D.new()
	head_mat.albedo_color = Color(1.0, 0.94, 0.74)
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.90, 0.62)
	head_mat.emission_energy_multiplier = 4.2

	var tail_mat: StandardMaterial3D = StandardMaterial3D.new()
	tail_mat.albedo_color = Color(0.95, 0.15, 0.10)
	tail_mat.emission_enabled = true
	tail_mat.emission = Color(1.0, 0.14, 0.08)
	tail_mat.emission_energy_multiplier = 3.5

	# Bodi utama bus (menghadap +X sepanjang jalan aspal)
	var main_box: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(8.6, 2.55, 2.45)
	main_box.mesh = bm
	main_box.position = Vector3(0.0, 1.72, 0.0)
	main_box.material_override = body_mat
	bus.add_child(main_box)

	# Garis krem samping & atap bagasi
	var stripe_mi: MeshInstance3D = MeshInstance3D.new()
	var sm: BoxMesh = BoxMesh.new()
	sm.size = Vector3(8.64, 0.36, 2.48)
	stripe_mi.mesh = sm
	stripe_mi.position = Vector3(0.0, 1.38, 0.0)
	stripe_mi.material_override = stripe_mat
	bus.add_child(stripe_mi)

	var rack_mi: MeshInstance3D = MeshInstance3D.new()
	var rm: BoxMesh = BoxMesh.new()
	rm.size = Vector3(6.2, 0.22, 1.95)
	rack_mi.mesh = rm
	rack_mi.position = Vector3(-0.4, 3.08, 0.0)
	rack_mi.material_override = wheel_mat
	bus.add_child(rack_mi)

	# Kaca depan & jendela samping
	var wind_mi: MeshInstance3D = MeshInstance3D.new()
	var wm: BoxMesh = BoxMesh.new()
	wm.size = Vector3(0.12, 1.05, 2.15)
	wind_mi.mesh = wm
	wind_mi.position = Vector3(4.28, 2.12, 0.0)
	wind_mi.material_override = glass_mat
	bus.add_child(wind_mi)

	var side_win: MeshInstance3D = MeshInstance3D.new()
	var swm: BoxMesh = BoxMesh.new()
	swm.size = Vector3(7.1, 0.90, 2.49)
	side_win.mesh = swm
	side_win.position = Vector3(-0.15, 2.15, 0.0)
	side_win.material_override = glass_mat
	bus.add_child(side_win)

	# Lampu depan (+X) & lampu rem belakang (-X)
	for lz: float in [-0.82, 0.82]:
		var hl: MeshInstance3D = MeshInstance3D.new()
		var hbm: BoxMesh = BoxMesh.new()
		hbm.size = Vector3(0.10, 0.26, 0.36)
		hl.mesh = hbm
		hl.position = Vector3(4.32, 0.98, lz)
		hl.material_override = head_mat
		bus.add_child(hl)

		var tl: MeshInstance3D = MeshInstance3D.new()
		var tbm: BoxMesh = BoxMesh.new()
		tbm.size = Vector3(0.10, 0.24, 0.34)
		tl.mesh = tbm
		tl.position = Vector3(-4.32, 1.02, lz)
		tl.material_override = tail_mat
		bus.add_child(tl)

	var head_glow: OmniLight3D = OmniLight3D.new()
	head_glow.position = Vector3(5.2, 1.15, 0.0)
	head_glow.light_color = Color(1.0, 0.90, 0.66)
	head_glow.light_energy = 2.6
	head_glow.omni_range = 16.0
	bus.add_child(head_glow)

	# 4 Roda Bus
	for wx: float in [-2.65, 2.65]:
		for wz: float in [-1.18, 1.18]:
			var wh: MeshInstance3D = MeshInstance3D.new()
			var wc: CylinderMesh = CylinderMesh.new()
			wc.top_radius = 0.52
			wc.bottom_radius = 0.52
			wc.height = 0.34
			wc.radial_segments = 12
			wh.mesh = wc
			wh.rotation_degrees.x = 90.0
			wh.position = Vector3(wx, 0.52, wz)
			wh.material_override = wheel_mat
			bus.add_child(wh)

	return bus


func _update_intro_cutscene(delta: float) -> void:
	_intro_time += delta

	# Fase 0 (0.0 - 2.4s): Bus berhenti di seberang jalan, kamera sinematik dari samping Bima melihat bus
	if _intro_time < 2.4:
		var t0: float = _intro_time / 2.4
		var cam_pos: Vector3 = Vector3(lerpf(-2.6, -1.6, t0), TerrainBuilder.height_at(-2.0, 61.2, false) + 1.85, lerpf(61.5, 60.4, t0))
		menu_camera.global_position = cam_pos
		if _intro_bus != null and is_instance_valid(_intro_bus):
			menu_camera.look_at(_intro_bus.global_position + Vector3(0.0, 1.6, 0.0), Vector3.UP)
	# Fase 1 (2.4 - 5.8s): Bus melaju pergi ke timur (+X), kamera mengikuti lalu menoleh ke jalur hutan utara
	elif _intro_time < 5.8:
		if _intro_stage < 1:
			_intro_stage = 1
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "Bus terakhir melaju meninggalkan jalur aspal.\nDi seberang jalan, sunyi hutan Wono Peteng menyambut...")
		var t1: float = (_intro_time - 2.4) / 3.4
		var eased: float = t1 * t1
		if _intro_bus != null and is_instance_valid(_intro_bus):
			var bx: float = lerpf(2.0, 82.0, eased)
			_intro_bus.position.x = bx
			_intro_bus.position.y = TerrainBuilder.height_at(bx, 52.0, false) + 0.06
		var cam_pos: Vector3 = Vector3(lerpf(-1.6, 0.0, t1), TerrainBuilder.height_at(0.0, 59.5, false) + 1.72, lerpf(60.4, 59.5, t1))
		menu_camera.global_position = cam_pos
		var look_target: Vector3 = Vector3(lerpf(18.0, 0.0, clampf(t1 * 1.15, 0.0, 1.0)), TerrainBuilder.height_at(0.0, 42.0, false) + 1.8, lerpf(52.0, 34.0, t1))
		menu_camera.look_at(look_target, Vector3.UP)
	# Fase 2 (5.8 - 11.2s): Masuk POV Bima, HP di tangan kiri naik, masuk 2 chat bertahap dari Pak Hendra!
	else:
		if _intro_stage < 2:
			_intro_stage = 2
			menu_camera.current = false
			player.camera.current = true
			if player.equipment_rig != null:
				player.equipment_rig.set_phone_open(true)
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -6.0, 0.0)
			if mobile_hud.has_method("set_cutscene_subtitle"):
				mobile_hud.call("set_cutscene_subtitle", "")
			if mobile_hud.has_method("show_cutscene_chat"):
				mobile_hud.call("show_cutscene_chat", "Pak Hendra (Kepala Sektor Polhut)", [
					"Bima, sudah turun dari bus di KM 14? Langsung seberangi jalan aspal dan jalan ke utara menuju Pos Sektor IV ya."
				])
		if _intro_time >= 8.2 and _intro_stage < 3:
			_intro_stage = 3
			AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -8.0, 0.04)
			if mobile_hud.has_method("show_cutscene_chat"):
				mobile_hud.call("show_cutscene_chat", "Pak Hendra (Kepala Sektor Polhut)", [
					"Bima, sudah turun dari bus di KM 14? Langsung seberangi jalan aspal dan jalan ke utara menuju Pos Sektor IV ya.",
					"Pak Darma hilang kontak 3 hari terakhir. Cek Buku Log di meja arsip pos, lalu lapor ke saya lewat Radio HT. Hati-hati."
				])
		if _intro_bus != null and is_instance_valid(_intro_bus):
			_intro_bus.position.x += delta * 26.0
		if _intro_time >= 11.4:
			_finish_intro_cutscene()


func _finish_intro_cutscene() -> void:
	if not _intro_active:
		return
	_cleanup_intro_cutscene()
	QuestManager.dialogue_logged.emit(
		"Pak Hendra (Chat)",
		"Bima, sudah sampai KM 14? Masuk ke Pos Sektor IV, cek Buku Log Pak Darma, lalu lapor lewat Radio HT."
	)
	GameManager.push_notification(
		"Tugas Dimulai",
		"Seberangi jalan aspal ke utara menuju Pos Pengawasan Sektor IV. Tekan Peta/M kapan saja untuk navigasi.",
		5.5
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
	var in_cave: bool = (not in_menu) and is_ch2 and player.global_position.z >= 81.5 and absf(player.global_position.x) < 17.5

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
	env.fog_light_color = Color(0.03, 0.035, 0.04) if in_cave else night_fog_col.lerp(day_fog_col, day_factor).lerp(sunset_fog_col, sunset_factor * 0.75)

	var base_fog: float = lerpf(0.022, 0.0072, day_factor)
	if in_menu:
		base_fog = 0.016
	elif in_cave:
		base_fog = 0.034 + GameManager.horror_tension * 0.010
	elif is_ch2:
		base_fog = 0.028 + GameManager.horror_tension * 0.008
	env.fog_density = base_fog + sin(_menu_time * 0.35) * 0.0006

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
			GameManager.push_notification(
				"Gua Labirin Petilasan",
				"Melangkahlah pelan di dalam gua! Berjalan terlalu cepat atau berlari akan memicu Penunggu Gua.",
				5.5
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
			AudioManager.play_sfx("res://assets/audio/sfx/voice_ghost_call_1.ogg", -4.0, 0.06)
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
