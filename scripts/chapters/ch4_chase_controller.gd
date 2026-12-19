class_name Ch4ChaseController
extends Node3D

# Chapter 4 Blockbuster Escape — 2 Fase:
# 1. Fase Cinematic Pembuka (5.5 dtk): Kamera depan/samping menyorot Bima, Jaka, Sari & Pak Darma mulai lari dikejar Hantu Marah.
# 2. Fase Playable Subway Surfers (Dipimpin Bima): Pemain mengendalikan Bima di 3 jalur (Kiri/Tengah/Kanan), Lompat, Merunduk/Slide
#    via Swipe layar / Tombol Runner / Keyboard (A/D/W/S/Space/Panah) + Touch QTE klimaks!

signal chase_finished(evaded_count: int, total_obstacles: int)
signal phase_changed(phase_name: String, subtitle_text: String)
signal qte_requested(prompt_text: String, norm_pos: Vector2, duration: float)
signal qte_ended(success: bool, feedback_text: String)

const LANE_POSITIONS: Array[float] = [-2.35, 0.0, 2.35]
const INTRO_DURATION: float = 5.2

var active: bool = false
var playable_phase: bool = false

var _chase_root: Node3D = null
var _runners: Array[Dictionary] = []
var _ghost_node: Node3D = null
var _chase_cam: Camera3D = null

var _track_z: float = 82.0
var _current_lane: int = 1 # 0=Kiri, 1=Tengah, 2=Kanan
var _lane_x: float = 0.0
var _jump_y: float = 0.0
var _jump_timer: float = 0.0
var _duck_timer: float = 0.0
var _ghost_dist: float = 7.2
var _ghost_target_dist: float = 7.2
var _cam_shake: float = 0.0
var _elapsed: float = 0.0

var _obstacles: Array[Dictionary] = []
var _qte_active: bool = false
var _qte_done: bool = false
var _qte_timer: float = 0.0
var _evaded_count: int = 0
var _hit_count: int = 0

var _swipe_start: Vector2 = Vector2.ZERO
var _swiping: bool = false


func start_chase(parent_world: Node3D, cam: Camera3D) -> void:
	stop_chase()
	if parent_world == null or cam == null:
		return
	_chase_cam = cam
	_chase_root = Node3D.new()
	_chase_root.name = "Ch4BlockbusterChaseRoot"
	parent_world.add_child(_chase_root)

	active = true
	playable_phase = false
	_track_z = 82.0
	_current_lane = 1
	_lane_x = 0.0
	_jump_y = 0.0
	_jump_timer = 0.0
	_duck_timer = 0.0
	_ghost_dist = 7.2
	_ghost_target_dist = 7.2
	_cam_shake = 0.0
	_elapsed = 0.0
	_qte_active = false
	_qte_done = false
	_evaded_count = 0
	_hit_count = 0

	# 7 rintangan Subway Surfers di jalur rel (z = 44 -> -34) + 1 QTE klimaks di z = -42
	_obstacles = [
		{"z": 42.0, "type": "lane_block", "blocked_lanes": [0, 1], "checked": false, "name": "Kayu Tumbang Kiri-Tengah"},
		{"z": 28.0, "type": "lane_block", "blocked_lanes": [1, 2], "checked": false, "name": "Gerbong Karat Kanan-Tengah"},
		{"z": 15.0, "type": "jump", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Palang Rel Rendah"},
		{"z": 2.0, "type": "duck", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Kabel & Dahan Berduri"},
		{"z": -10.0, "type": "lane_block", "blocked_lanes": [0, 2], "checked": false, "name": "Batu Longsor Kiri & Kanan"},
		{"z": -22.0, "type": "jump", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Batang Pohon Melintang"},
		{"z": -34.0, "type": "lane_block", "blocked_lanes": [1], "checked": false, "name": "Rongsokan Lori Tengah"},
	]

	_spawn_squad_runners()
	_spawn_angry_ghost()
	_spawn_track_obstacles()

	_chase_cam.current = true
	AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -2.5, 0.04)
	phase_changed.emit("intro", "CHAPTER 4 — PELARIAN DARI DESA SELA! Bima, Jaka, Sari & Pak Darma dikejar Hantu Marah menuju Stasiun Lori Tua!")
	_update_transforms(0.016)


func stop_chase() -> void:
	active = false
	playable_phase = false
	_qte_active = false
	_runners.clear()
	_ghost_node = null
	if _chase_root != null and is_instance_valid(_chase_root):
		_chase_root.queue_free()
	_chase_root = null


func move_lane(delta_lane: int) -> void:
	if not active or not playable_phase:
		return
	var next_lane: int = clampi(_current_lane + delta_lane, 0, 2)
	if next_lane != _current_lane:
		_current_lane = next_lane
		AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -10.0, 0.08)


func do_jump() -> void:
	if not active or not playable_phase or _jump_timer > 0.05:
		return
	_duck_timer = 0.0
	_jump_timer = 0.82
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -7.0, 0.08)


func do_duck() -> void:
	if not active or not playable_phase or _duck_timer > 0.05:
		return
	_jump_timer = 0.0
	_jump_y = 0.0
	_duck_timer = 0.90
	AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -9.0, 0.05)


func trigger_qte_tap() -> void:
	if not active or not _qte_active:
		return
	_qte_active = false
	_qte_done = true
	_evaded_count += 1
	_ghost_target_dist = 10.5
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -3.5, 0.08)
	qte_ended.emit(true, "EVADE SEMPURNA! Kalian menerobos masuk Stasiun Lori Tua!")


func _input(event: InputEvent) -> void:
	if not active or not playable_phase:
		return
	# Kontrol Keyboard (Desktop)
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_A or kc == KEY_LEFT:
			move_lane(-1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_D or kc == KEY_RIGHT:
			move_lane(1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_W or kc == KEY_UP or kc == KEY_SPACE:
			if _qte_active:
				trigger_qte_tap()
			else:
				do_jump()
			get_viewport().set_input_as_handled()
		elif kc == KEY_S or kc == KEY_DOWN or kc == KEY_CTRL:
			do_duck()
			get_viewport().set_input_as_handled()
	# Kontrol Swipe Layar (Android / Touch)
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_swipe_start = st.position
			_swiping = true
		elif _swiping:
			_swiping = false
			var delta_v: Vector2 = st.position - _swipe_start
			if delta_v.length() >= 48.0:
				if absf(delta_v.x) > absf(delta_v.y):
					move_lane(1 if delta_v.x > 0.0 else -1)
				else:
					if delta_v.y < 0.0:
						do_jump()
					else:
						do_duck()


func step(delta: float) -> void:
	if not active or _chase_root == null:
		return
	_elapsed += delta

	# Transisi dari Fase 1 (Cinematic Pembuka) -> Fase 2 (Playable Subway Surfers Dipimpin Bima!)
	if not playable_phase and _elapsed >= INTRO_DURATION:
		playable_phase = true
		AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -3.0, 0.05)
		phase_changed.emit("playable", "KENDALIKAN BIMA! Geser Kiri/Kanan, Lompat, atau Merunduk hindari rintangan di rel!")

	var speed_mult: float = 0.42 if _qte_active else (0.72 if not playable_phase else 1.0)
	var run_speed: float = 9.2 * speed_mult
	_track_z -= run_speed * delta

	# Cek tabrakan / keberhasilan melewati 7 rintangan Subway Surfers
	if playable_phase:
		for obs: Dictionary in _obstacles:
			if bool(obs["checked"]):
				continue
			var oz: float = float(obs["z"])
			if _track_z <= oz + 0.55:
				obs["checked"] = true
				var otype: String = str(obs["type"])
				var evaded: bool = false
				if otype == "lane_block":
					var bl: Array = obs["blocked_lanes"] as Array
					evaded = not bl.has(_current_lane)
				elif otype == "jump":
					evaded = (_jump_y > 0.52)
				elif otype == "duck":
					evaded = (_duck_timer > 0.05)

				if evaded:
					_evaded_count += 1
					_ghost_target_dist = clampf(_ghost_target_dist + 0.65, 3.6, 9.5)
					qte_ended.emit(true, "LOLOS: %s!" % str(obs["name"]))
				else:
					_hit_count += 1
					_ghost_target_dist = maxf(2.4, _ghost_target_dist - 1.9)
					_cam_shake = 0.62
					GameManager.apply_damage(15.0, "Menabrak %s saat dikejar Hantu Marah" % str(obs["name"]))
					AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.05)
					qte_ended.emit(false, "TERTANGKAP RINTANGAN! (%s) — Hantu makin dekat!" % str(obs["name"]))

		# Pemicu Touch QTE Klimaks di akhir lintasan (z <= -41)
		if not _qte_done and not _qte_active and _track_z <= -41.0:
			_qte_active = true
			_qte_timer = 2.9
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.0, 0.04)
			qte_requested.emit("QTE KLIMAKS! SENTUH CEPAT: DOBRAK MASUK STASIUN!", Vector2(0.50, 0.36), 2.9)

	if _qte_active:
		_qte_timer -= delta
		if _qte_timer <= 0.0:
			_qte_active = false
			_qte_done = true
			_cam_shake = 0.65
			GameManager.apply_damage(16.0, "Terjangan Akhir Hantu Marah")
			qte_ended.emit(false, "TERLAMBAT! Hantu sempat menggores — terus lari!")

	var target_x: float = LANE_POSITIONS[_current_lane]
	_lane_x = lerpf(_lane_x, target_x, clampf(delta * 9.5, 0.0, 1.0))
	_ghost_dist = lerpf(_ghost_dist, _ghost_target_dist, clampf(delta * 3.0, 0.0, 1.0))

	if _jump_timer > 0.0:
		_jump_timer = maxf(0.0, _jump_timer - delta)
		var jp: float = 1.0 - (_jump_timer / 0.82)
		_jump_y = sin(jp * PI) * 1.55
	else:
		_jump_y = 0.0

	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)

	if _cam_shake > 0.0:
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.6)

	_update_transforms(delta)

	if _track_z <= -50.0:
		var total_obs: int = _obstacles.size() + 1
		var ev_ok: int = _evaded_count
		stop_chase()
		chase_finished.emit(ev_ok, total_obs)


func _spawn_squad_runners() -> void:
	# Bima memimpin di posisi paling depan (z offset -1.2), diikuti Sari, Jaka, dan Pak Darma di belakangnya!
	var specs: Array[Dictionary] = [
		{
			"name": "ChaseBima", "path": "res://assets/models/standing_man_cutscene.glb",
			"anim": "running", "speed": 1.2, "offset": Vector3(0.0, 0.0, -1.2), "is_bima": true
		},
		{
			"name": "ChasePakDarma", "path": "res://assets/models/npcs/npc_pak_darma.glb",
			"anim": "walking", "speed": 2.15, "offset": Vector3(-1.05, 0.0, 0.55), "is_bima": false
		},
		{
			"name": "ChaseSari", "path": "res://assets/models/npcs/npc_sari.glb",
			"anim": "walking", "speed": 2.15, "offset": Vector3(1.05, 0.0, 0.45), "is_bima": false
		},
		{
			"name": "ChaseJaka", "path": "res://assets/models/npcs/npc_jaka.glb",
			"anim": "walking", "speed": 2.05, "offset": Vector3(-0.35, 0.0, 1.65), "is_bima": false
		},
	]
	for sp: Dictionary in specs:
		var mpath: String = str(sp["path"])
		if not ResourceLoader.exists(mpath):
			continue
		var packed: PackedScene = ResourceLoader.load(mpath) as PackedScene
		if packed == null:
			continue
		var actor: Node3D = packed.instantiate() as Node3D
		if actor == null:
			continue
		actor.name = str(sp["name"])
		actor.rotation.y = PI
		_chase_root.add_child(actor)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(actor)
		if ap != null:
			WorldBuilder.play_npc_animation(ap, str(sp["anim"]))
			ap.speed_scale = float(sp["speed"])
		_runners.append({
			"node": actor,
			"offset": sp["offset"] as Vector3,
			"phase": randf_range(0.0, TAU),
			"is_bima": bool(sp["is_bima"]),
			"follow_x": 0.0,
		})


func _spawn_angry_ghost() -> void:
	_ghost_node = Node3D.new()
	_ghost_node.name = "Ch4AngryGhostPursuer"
	_chase_root.add_child(_ghost_node)

	var cloak_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloak_mat.albedo_color = Color(0.05, 0.03, 0.06, 0.92)
	cloak_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloak_mat.roughness = 0.95
	cloak_mat.emission_enabled = true
	cloak_mat.emission = Color(0.28, 0.03, 0.05)
	cloak_mat.emission_energy_multiplier = 0.65

	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.albedo_color = Color(1.0, 0.12, 0.08)

	var body_mi: MeshInstance3D = MeshInstance3D.new()
	var body_m: CylinderMesh = CylinderMesh.new()
	body_m.top_radius = 0.38
	body_m.bottom_radius = 1.05
	body_m.height = 2.9
	body_m.radial_segments = 10
	body_mi.mesh = body_m
	body_mi.position = Vector3(0.0, 1.55, 0.0)
	body_mi.material_override = cloak_mat
	_ghost_node.add_child(body_mi)

	var head_mi: MeshInstance3D = MeshInstance3D.new()
	var head_m: SphereMesh = SphereMesh.new()
	head_m.radius = 0.34
	head_m.height = 0.72
	head_mi.mesh = head_m
	head_mi.position = Vector3(0.0, 3.10, -0.08)
	head_mi.material_override = cloak_mat
	_ghost_node.add_child(head_mi)

	for ex: float in [-0.12, 0.12]:
		var eye_mi: MeshInstance3D = MeshInstance3D.new()
		var eye_m: SphereMesh = SphereMesh.new()
		eye_m.radius = 0.055
		eye_m.height = 0.11
		eye_mi.mesh = eye_m
		eye_mi.position = Vector3(ex, 3.12, -0.38)
		eye_mi.material_override = eye_mat
		_ghost_node.add_child(eye_mi)

	for sx: float in [-1.0, 1.0]:
		var arm_mi: MeshInstance3D = MeshInstance3D.new()
		var arm_m: BoxMesh = BoxMesh.new()
		arm_m.size = Vector3(0.24, 0.24, 1.55)
		arm_mi.mesh = arm_m
		arm_mi.position = Vector3(sx * 0.72, 2.35, -0.68)
		arm_mi.rotation_degrees = Vector3(-12.0, sx * -14.0, 0.0)
		arm_mi.material_override = cloak_mat
		_ghost_node.add_child(arm_mi)

	var glow: OmniLight3D = OmniLight3D.new()
	glow.position = Vector3(0.0, 2.6, -0.5)
	glow.light_color = Color(1.0, 0.15, 0.10)
	glow.light_energy = 2.6
	glow.omni_range = 13.0
	glow.shadow_enabled = false
	_ghost_node.add_child(glow)


func _spawn_track_obstacles() -> void:
	var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.46, 0.36, 0.28), 0.92, 0.45)
	var rust_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_rusty_rail.png", "res://assets/textures/rusted_metal.png", Color(0.55, 0.32, 0.24), 0.84)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/weathered_wall.png", Color(0.42, 0.42, 0.40), 0.94)

	# 1. z=42: Kayu Tumbang Kiri & Tengah (jalur Kanan aman!)
	var y1: float = TerrainBuilder.height_at(-1.2, 42.0, false)
	var log1: MeshInstance3D = MeshInstance3D.new()
	var c1: CylinderMesh = CylinderMesh.new()
	c1.top_radius = 0.42
	c1.bottom_radius = 0.52
	c1.height = 4.8
	c1.radial_segments = 10
	log1.mesh = c1
	log1.position = Vector3(-1.2, y1 + 0.55, 42.0)
	log1.rotation_degrees = Vector3(0.0, 8.0, 90.0)
	log1.material_override = bark_mat
	_chase_root.add_child(log1)

	# 2. z=28: Gerbong Karat Tengah & Kanan (jalur Kiri aman!)
	var y2: float = TerrainBuilder.height_at(1.2, 28.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_CartRight", Vector3(1.25, y2 + 1.15, 28.0), Vector3(4.4, 2.3, 3.6), rust_mat, false)

	# 3. z=15: Palang Rel Rendah (LOMPAT!)
	var y3: float = TerrainBuilder.height_at(0.0, 15.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_LowBar", Vector3(0.0, y3 + 0.58, 15.0), Vector3(7.4, 0.72, 0.55), bark_mat, false)

	# 4. z=2: Kabel & Dahan Berduri Atas (MERUNDUK!)
	var y4: float = TerrainBuilder.height_at(0.0, 2.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighBeam", Vector3(0.0, y4 + 1.95, 2.0), Vector3(7.6, 0.75, 0.65), rust_mat, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighPostL", Vector3(-3.6, y4 + 1.4, 2.0), Vector3(0.35, 2.8, 0.35), bark_mat, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighPostR", Vector3(3.6, y4 + 1.4, 2.0), Vector3(0.35, 2.8, 0.35), bark_mat, false)

	# 5. z=-10: Batu Longsor Kiri & Kanan (jalur Tengah aman!)
	var y5l: float = TerrainBuilder.height_at(-2.35, -10.0, false)
	var y5r: float = TerrainBuilder.height_at(2.35, -10.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_RockL", Vector3(-2.35, y5l + 1.05, -10.0), Vector3(2.2, 2.1, 2.4), stone_mat, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_RockR", Vector3(2.35, y5r + 1.05, -10.0), Vector3(2.2, 2.1, 2.4), stone_mat, false)

	# 6. z=-22: Batang Pohon Melintang (LOMPAT!)
	var y6: float = TerrainBuilder.height_at(0.0, -22.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_LowLog2", Vector3(0.0, y6 + 0.56, -22.0), Vector3(7.4, 0.70, 0.60), bark_mat, false)

	# 7. z=-34: Rongsokan Lori Tengah (Kiri atau Kanan aman!)
	var y7: float = TerrainBuilder.height_at(0.0, -34.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_LorryMid", Vector3(0.0, y7 + 1.0, -34.0), Vector3(2.2, 2.0, 3.2), rust_mat, false)


func _update_transforms(delta: float) -> void:
	var target_x: float = LANE_POSITIONS[_current_lane]
	var duck_scale_y: float = 0.58 if _duck_timer > 0.0 else 1.0
	var lean_z: float = clampf((target_x - _lane_x) * 0.09, -0.24, 0.24)

	for r: Dictionary in _runners:
		var actor: Node3D = r["node"] as Node3D
		if actor == null or not is_instance_valid(actor):
			continue
		var off: Vector3 = r["offset"] as Vector3
		var is_bima: bool = bool(r["is_bima"])
		var rx: float = _lane_x if is_bima else lerpf(float(r["follow_x"]), _lane_x + off.x * 0.62, clampf(delta * 5.2, 0.0, 1.0))
		r["follow_x"] = rx
		var rz: float = _track_z + off.z
		var ry: float = TerrainBuilder.height_at(rx, rz, false) + _jump_y
		var bob: float = absf(sin(_elapsed * 12.0 + float(r["phase"]))) * 0.09
		actor.position = Vector3(rx, ry + bob, rz)
		actor.scale = Vector3(1.0, duck_scale_y, 1.0)
		actor.rotation.z = lean_z

	if _ghost_node != null and is_instance_valid(_ghost_node):
		var gx: float = _lane_x * 0.60 + sin(_elapsed * 4.2) * 0.55
		var gz: float = _track_z + _ghost_dist
		var gy: float = TerrainBuilder.height_at(gx, gz, false) + 0.35 + sin(_elapsed * 5.0) * 0.28
		_ghost_node.position = Vector3(gx, gy, gz)

	if _chase_cam != null and is_instance_valid(_chase_cam):
		var shake_off: Vector3 = Vector3(
			sin(_elapsed * 42.0) * 0.16 * _cam_shake,
			cos(_elapsed * 37.0) * 0.14 * _cam_shake,
			0.0
		)
		if not playable_phase:
			# Fase 1 Cinematic Pembuka: Kamera depan-samping blockbuster menyorot 4 karakter berlari + Hantu Marah di belakang!
			var t_intro: float = clampf(_elapsed / INTRO_DURATION, 0.0, 1.0)
			var cam_side_x: float = lerpf(3.8, 0.0, t_intro * t_intro)
			var cam_rel_z: float = lerpf(-6.4, 5.4, t_intro)
			var cy_i: float = TerrainBuilder.height_at(cam_side_x, _track_z + cam_rel_z, false)
			_chase_cam.global_position = Vector3(cam_side_x, cy_i + lerpf(2.1, 2.85, t_intro), _track_z + cam_rel_z) + shake_off
			var ly_i: float = TerrainBuilder.height_at(_lane_x, _track_z, false) + 1.5
			_chase_cam.look_at(Vector3(_lane_x, ly_i, _track_z + lerpf(1.5, -9.0, t_intro)), Vector3.UP)
		else:
			# Fase 2 Playable Subway Surfers: Kamera di belakang Bima menghadap rintangan di depan!
			var cy: float = TerrainBuilder.height_at(_lane_x, _track_z + 5.2, false)
			var run_bob: float = sin(_elapsed * 12.0) * 0.05
			var cam_pos: Vector3 = Vector3(_lane_x * 0.78, cy + 2.95 + run_bob + _jump_y * 0.35, _track_z + 5.2) + shake_off
			var look_y: float = TerrainBuilder.height_at(_lane_x, _track_z - 12.0, false) + 1.35
			_chase_cam.global_position = cam_pos
			_chase_cam.look_at(Vector3(_lane_x * 0.85, look_y, _track_z - 12.0), Vector3.UP)
			_chase_cam.rotation.z += lean_z * 0.30
