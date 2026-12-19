class_name Ch4ChaseController
extends Node3D

# Chapter 4 Blockbuster Cinematic Escape (Temple Run / Subway Surfers style + Touch QTE)
# Bima, Jaka, Sari, dan Pak Darma berlari bersama di jalur rel Stasiun Lori Tua
# dikejar Hantu Marah Wono Peteng sambil menghindari 6 rintangan lewat Touch QTE!

signal chase_finished(evaded_count: int, total_qtes: int)
signal qte_requested(prompt_text: String, norm_pos: Vector2, duration: float)
signal qte_ended(success: bool, feedback_text: String)

var active: bool = false

var _chase_root: Node3D = null
var _runners: Array[Dictionary] = []
var _ghost_node: Node3D = null
var _chase_cam: Camera3D = null

var _track_z: float = 76.0
var _lane_x: float = 0.0
var _target_lane_x: float = 0.0
var _jump_y: float = 0.0
var _jump_timer: float = 0.0
var _duck_timer: float = 0.0
var _ghost_dist: float = 6.8
var _ghost_target_dist: float = 6.8
var _cam_shake: float = 0.0
var _elapsed: float = 0.0

# 6 rintangan blockbuster sepanjang rel (z = 76 -> -22)
var _qte_events: Array[Dictionary] = []
var _current_qte_idx: int = -1
var _qte_active: bool = false
var _qte_timer: float = 0.0
var _qte_duration: float = 2.8
var _evaded_count: int = 0


func start_chase(parent_world: Node3D, cam: Camera3D) -> void:
	stop_chase()
	if parent_world == null or cam == null:
		return
	_chase_cam = cam
	_chase_root = Node3D.new()
	_chase_root.name = "Ch4BlockbusterChaseRoot"
	parent_world.add_child(_chase_root)

	active = true
	_track_z = 76.0
	_lane_x = 0.0
	_target_lane_x = 0.0
	_jump_y = 0.0
	_jump_timer = 0.0
	_duck_timer = 0.0
	_ghost_dist = 6.8
	_ghost_target_dist = 6.8
	_cam_shake = 0.0
	_elapsed = 0.0
	_current_qte_idx = -1
	_qte_active = false
	_evaded_count = 0

	_qte_events = [
		{
			"trigger_z": 63.0, "obs_z": 55.0, "action": "right",
			"prompt": "SENTUH: GESER KANAN!", "norm_pos": Vector2(0.80, 0.54),
			"duration": 2.9, "done": false, "title": "Kayu Tumbang Rel Kiri"
		},
		{
			"trigger_z": 46.5, "obs_z": 38.5, "action": "left",
			"prompt": "SENTUH: GESER KIRI!", "norm_pos": Vector2(0.20, 0.54),
			"duration": 2.8, "done": false, "title": "Gerbong Karat Rel Kanan"
		},
		{
			"trigger_z": 30.0, "obs_z": 22.0, "action": "jump",
			"prompt": "SENTUH: LOMPAT!", "norm_pos": Vector2(0.50, 0.27),
			"duration": 2.8, "done": false, "title": "Palang Rel Melintang"
		},
		{
			"trigger_z": 13.5, "obs_z": 5.5, "action": "duck",
			"prompt": "SENTUH: MERUNDUK!", "norm_pos": Vector2(0.50, 0.74),
			"duration": 2.8, "done": false, "title": "Kabel & Dahan Berduri"
		},
		{
			"trigger_z": -2.5, "obs_z": -10.5, "action": "right",
			"prompt": "SENTUH: HINDAR KANAN!", "norm_pos": Vector2(0.82, 0.44),
			"duration": 2.7, "done": false, "title": "Batu Longsor Kiri"
		},
		{
			"trigger_z": -16.0, "obs_z": -23.0, "action": "boost",
			"prompt": "SENTUH CEPAT: LARI MASUK STASIUN!", "norm_pos": Vector2(0.50, 0.36),
			"duration": 2.8, "done": false, "title": "Terjangan Hantu Marah"
		},
	]

	_spawn_squad_runners()
	_spawn_angry_ghost()
	_spawn_track_obstacles()

	_chase_cam.current = true
	AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -2.5, 0.04)
	_update_transforms(0.016)


func stop_chase() -> void:
	active = false
	_qte_active = false
	_runners.clear()
	_ghost_node = null
	if _chase_root != null and is_instance_valid(_chase_root):
		_chase_root.queue_free()
	_chase_root = null


func trigger_qte_tap() -> void:
	if not active or not _qte_active or _current_qte_idx < 0:
		return
	var ev: Dictionary = _qte_events[_current_qte_idx]
	ev["done"] = true
	_qte_active = false
	_evaded_count += 1

	var act: String = str(ev["action"])
	match act:
		"right":
			_target_lane_x = 2.35
		"left":
			_target_lane_x = -2.35
		"jump":
			_target_lane_x = 0.0
			_jump_timer = 0.85
		"duck":
			_target_lane_x = 0.0
			_duck_timer = 0.95
		"boost":
			_target_lane_x = 0.0
			_ghost_target_dist = 9.5

	_ghost_target_dist = clampf(_ghost_target_dist + 1.1, 4.0, 9.5)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -4.0, 0.08)
	qte_ended.emit(true, "EVADE SEMPURNA! (%s)" % str(ev["title"]))


func step(delta: float) -> void:
	if not active or _chase_root == null:
		return
	_elapsed += delta

	# Cinematic slow-mo ringan saat QTE aktif supaya responsif & dramatis di layar sentuh!
	var speed_mult: float = 0.44 if _qte_active else 1.0
	var run_speed: float = 8.4 * speed_mult
	_track_z -= run_speed * delta

	# Cek pemicu QTE berikutnya
	if not _qte_active:
		for i: int in range(_qte_events.size()):
			var ev: Dictionary = _qte_events[i]
			if not bool(ev["done"]) and _track_z <= float(ev["trigger_z"]):
				_current_qte_idx = i
				_qte_active = true
				_qte_duration = float(ev["duration"])
				_qte_timer = _qte_duration
				AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -4.5, 0.06)
				qte_requested.emit(str(ev["prompt"]), ev["norm_pos"] as Vector2, _qte_duration)
				break
	else:
		_qte_timer -= delta
		if _qte_timer <= 0.0:
			# QTE terlewat -> Hantu Marah menerjang makin dekat + guncangan kamera!
			var ev_m: Dictionary = _qte_events[_current_qte_idx]
			ev_m["done"] = true
			_qte_active = false
			_ghost_target_dist = maxf(2.4, _ghost_target_dist - 2.2)
			_cam_shake = 0.55
			GameManager.apply_damage(16.0, "Terjangan Hantu Marah")
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.05)
			qte_ended.emit(false, "TERLAMBAT! Hantu mendekat — terus lari!")

	# Kembalikan posisi jalur ke tengah setelah melewati rintangan
	if not _qte_active and _current_qte_idx >= 0 and _current_qte_idx < _qte_events.size():
		var last_obs_z: float = float(_qte_events[_current_qte_idx]["obs_z"])
		if _track_z < last_obs_z - 3.5:
			_target_lane_x = 0.0

	_lane_x = lerpf(_lane_x, _target_lane_x, clampf(delta * 6.8, 0.0, 1.0))
	_ghost_dist = lerpf(_ghost_dist, _ghost_target_dist, clampf(delta * 3.2, 0.0, 1.0))

	if _jump_timer > 0.0:
		_jump_timer = maxf(0.0, _jump_timer - delta)
		var jp: float = 1.0 - (_jump_timer / 0.85)
		_jump_y = sin(jp * PI) * 1.45
	else:
		_jump_y = 0.0

	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)

	if _cam_shake > 0.0:
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.6)

	_update_transforms(delta)

	# Selesai pelarian saat tiba di zona aman Stasiun Lori Tua!
	if _track_z <= -26.0:
		var ev_total: int = _qte_events.size()
		var ev_ok: int = _evaded_count
		stop_chase()
		chase_finished.emit(ev_ok, ev_total)


func _spawn_squad_runners() -> void:
	var specs: Array[Dictionary] = [
		{
			"name": "ChaseBima", "path": "res://assets/models/standing_man_cutscene.glb",
			"anim": "running", "speed": 1.15, "offset": Vector3(0.0, 0.0, -0.5)
		},
		{
			"name": "ChasePakDarma", "path": "res://assets/models/npcs/npc_pak_darma.glb",
			"anim": "walking", "speed": 2.15, "offset": Vector3(-1.15, 0.0, -1.55)
		},
		{
			"name": "ChaseSari", "path": "res://assets/models/npcs/npc_sari.glb",
			"anim": "walking", "speed": 2.15, "offset": Vector3(1.15, 0.0, -0.25)
		},
		{
			"name": "ChaseJaka", "path": "res://assets/models/npcs/npc_jaka.glb",
			"anim": "walking", "speed": 2.05, "offset": Vector3(-0.95, 0.0, 0.95)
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
		actor.rotation.y = PI # Menghadap utara (-Z)
		_chase_root.add_child(actor)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(actor)
		if ap != null:
			WorldBuilder.play_npc_animation(ap, str(sp["anim"]))
			ap.speed_scale = float(sp["speed"])
		_runners.append({
			"node": actor,
			"offset": sp["offset"] as Vector3,
			"phase": randf_range(0.0, TAU),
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

	# Tubuh bayangan menjulang + jubah kabut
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

	# Mata merah menyala tajam
	for ex: float in [-0.12, 0.12]:
		var eye_mi: MeshInstance3D = MeshInstance3D.new()
		var eye_m: SphereMesh = SphereMesh.new()
		eye_m.radius = 0.055
		eye_m.height = 0.11
		eye_mi.mesh = eye_m
		eye_mi.position = Vector3(ex, 3.12, -0.38)
		eye_mi.material_override = eye_mat
		_ghost_node.add_child(eye_mi)

	# Lengan bayangan terentang mengejar ke depan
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

	# 1. Kayu Tumbang Kiri (z = 55.0) -> hindar ke kanan
	var y1: float = TerrainBuilder.height_at(-1.2, 55.0, false)
	var log_mi: MeshInstance3D = MeshInstance3D.new()
	log_mi.name = "ChaseObs_LogLeft"
	var log_cyl: CylinderMesh = CylinderMesh.new()
	log_cyl.top_radius = 0.42
	log_cyl.bottom_radius = 0.52
	log_cyl.height = 4.6
	log_cyl.radial_segments = 10
	log_mi.mesh = log_cyl
	log_mi.position = Vector3(-1.35, y1 + 0.55, 55.0)
	log_mi.rotation_degrees = Vector3(0.0, 12.0, 90.0)
	log_mi.material_override = bark_mat
	_chase_root.add_child(log_mi)

	# 2. Gerbong Karat Kanan (z = 38.5) -> hindar ke kiri
	var y2: float = TerrainBuilder.height_at(1.5, 38.5, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_CartRight", Vector3(1.55, y2 + 1.15, 38.5), Vector3(3.2, 2.3, 4.2), rust_mat, false)

	# 3. Palang Rel Rendah (z = 22.0) -> lompat!
	var y3: float = TerrainBuilder.height_at(0.0, 22.0, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_LowBar", Vector3(0.0, y3 + 0.58, 22.0), Vector3(6.8, 0.72, 0.55), bark_mat, false)

	# 4. Kabel & Dahan Berduri Atas (z = 5.5) -> merunduk!
	var y4: float = TerrainBuilder.height_at(0.0, 5.5, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighBeam", Vector3(0.0, y4 + 1.95, 5.5), Vector3(7.2, 0.75, 0.65), rust_mat, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighPostL", Vector3(-3.4, y4 + 1.4, 5.5), Vector3(0.35, 2.8, 0.35), bark_mat, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_HighPostR", Vector3(3.4, y4 + 1.4, 5.5), Vector3(0.35, 2.8, 0.35), bark_mat, false)

	# 5. Batu Longsor Kiri-Tengah (z = -10.5) -> hindar kanan!
	var y5: float = TerrainBuilder.height_at(-1.2, -10.5, false)
	ChapterHelpers.spawn_box(_chase_root, "ChaseObs_RockLeft", Vector3(-1.3, y5 + 1.05, -10.5), Vector3(3.4, 2.1, 2.8), stone_mat, false)


func _update_transforms(_delta: float) -> void:
	var duck_scale_y: float = 0.62 if _duck_timer > 0.0 else 1.0
	var lean_z: float = clampf((_target_lane_x - _lane_x) * 0.08, -0.22, 0.22)

	for r: Dictionary in _runners:
		var actor: Node3D = r["node"] as Node3D
		if actor == null or not is_instance_valid(actor):
			continue
		var off: Vector3 = r["offset"] as Vector3
		var rx: float = _lane_x + off.x
		var rz: float = _track_z + off.z
		var ry: float = TerrainBuilder.height_at(rx, rz, false) + _jump_y
		var bob: float = absf(sin(_elapsed * 11.5 + float(r["phase"]))) * 0.09
		actor.position = Vector3(rx, ry + bob, rz)
		actor.scale = Vector3(1.0, duck_scale_y, 1.0)
		actor.rotation.z = lean_z

	if _ghost_node != null and is_instance_valid(_ghost_node):
		var gx: float = _lane_x * 0.65 + sin(_elapsed * 4.2) * 0.55
		var gz: float = _track_z + _ghost_dist
		var gy: float = TerrainBuilder.height_at(gx, gz, false) + 0.35 + sin(_elapsed * 5.0) * 0.28
		_ghost_node.position = Vector3(gx, gy, gz)

	if _chase_cam != null and is_instance_valid(_chase_cam):
		var cy: float = TerrainBuilder.height_at(_lane_x, _track_z + 5.6, false)
		var shake_off: Vector3 = Vector3(
			sin(_elapsed * 42.0) * 0.16 * _cam_shake,
			cos(_elapsed * 37.0) * 0.14 * _cam_shake,
			0.0
		)
		var run_bob: float = sin(_elapsed * 12.0) * 0.055
		var cam_pos: Vector3 = Vector3(_lane_x * 0.72, cy + 2.65 + run_bob + _jump_y * 0.45, _track_z + 5.6) + shake_off
		var look_y: float = TerrainBuilder.height_at(_lane_x, _track_z - 9.0, false) + 1.45
		var look_pos: Vector3 = Vector3(_lane_x * 0.85, look_y, _track_z - 9.0)
		_chase_cam.global_position = cam_pos
		_chase_cam.look_at(look_pos, Vector3.UP)
		_chase_cam.rotation.z += lean_z * 0.35
