class_name Ch6DarmaStalker
extends Node3D

# Entitas Chapter 6 — Pak Darma yang setengah dirasuki kabut Rawa Paku Bumi.
# - Saat 0..2 patok selesai: berpatroli di sekitar rawa; kecepatan meningkat tiap patok dipatahkan.
# - Saat 3/3 patok selesai: masuk mode PURSUIT klimaks mengejar Bima menuju Gerbang Pendopo Inti (Utara).

const PATROL_POINTS: Array[Vector3] = [
	Vector3(-28.0, 0.0, 26.0),
	Vector3(-36.0, 0.0, -14.0),
	Vector3(0.0, 0.0, -34.0),
	Vector3(36.0, 0.0, -14.0),
	Vector3(28.0, 0.0, 26.0),
	Vector3(0.0, 0.0, 22.0),
]

var _player: Node3D = null
var _patrol_idx: int = 0
var _pursuit_mode: bool = false
var _alert_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _attack_windup_timer: float = 0.0
var _pulse_time: float = 0.0
var _voice_timer: float = 10.0
var _anim_player: AnimationPlayer = null
var _eye_light: OmniLight3D = null
var _model_root: Node3D = null
var _last_eye_state: int = -1
var _eye_pulse_accum: float = 0.0
var _terrain_y_tick: int = 0
var _current_anim: String = ""


var _noise_investigate_pos: Vector3 = Vector3.ZERO
var _noise_investigate_timer: float = 0.0
var _flash_dazzle_timer: float = 0.0
var _flash_dazzle_cd: float = 0.0


func _ready() -> void:
	name = "Ch6DarmaStalker"
	_build_visual()
	if not GameManager.noise_emitted.is_connected(_on_noise_emitted):
		GameManager.noise_emitted.connect(_on_noise_emitted)


func _exit_tree() -> void:
	if GameManager.noise_emitted.is_connected(_on_noise_emitted):
		GameManager.noise_emitted.disconnect(_on_noise_emitted)


func _on_noise_emitted(origin: Vector3, radius: float, _tag: String) -> void:
	if _pursuit_mode or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
		return
	var d: float = Vector2(origin.x - global_position.x, origin.z - global_position.z).length()
	if d <= radius * 1.15:
		_noise_investigate_pos = origin
		_noise_investigate_timer = 7.5


func bind_player(p: Node3D) -> void:
	_player = p


func trigger_final_pursuit(near_pos: Vector3) -> void:
	_pursuit_mode = true
	_alert_timer = 999.0
	# Pindahkan cukup dekat ke belakang/samping pemain agar pengejaran terasa menegangkan tapi masih bisa lari
	var offset: Vector3 = Vector3(14.0, 0.0, 12.0)
	var spawn_x: float = clampf(near_pos.x + offset.x, -68.0, 68.0)
	var spawn_z: float = clampf(near_pos.z + offset.z, -50.0, 60.0)
	var sy: float = TerrainBuilder.height_at(spawn_x, spawn_z, false)
	global_position = Vector3(spawn_x, sy, spawn_z)
	if is_instance_valid(_eye_light):
		_eye_light.light_energy = 1.65
		_eye_light.omni_range = 10.5
	AudioManager.play_sfx_3d(
		"res://assets/audio/sfx/sfx_ch6_darma_growl.ogg",
		global_position + Vector3(0.0, 1.5, 0.0),
		-3.0, 42.0
	)
	_set_darma_anim("yelling")


func _build_visual() -> void:
	_model_root = Node3D.new()
	_model_root.name = "DarmaPossessedModel"
	add_child(_model_root)

	var glb_path: String = "res://assets/models/npcs/npc_pak_darma.glb"
	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = load(glb_path) as PackedScene
		if packed != null:
			var inst: Node = packed.instantiate()
			if inst is Node3D:
				_model_root.add_child(inst)
				_anim_player = _find_anim_player(inst)
				_set_darma_anim("idle")
	else:
		# Fallback siluet gelap bila GLB tidak tersedia
		var body: MeshInstance3D = MeshInstance3D.new()
		var cap: CapsuleMesh = CapsuleMesh.new()
		cap.radius = 0.34
		cap.height = 1.68
		body.mesh = cap
		body.position = Vector3(0.0, 0.95, 0.0)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color(0.10, 0.08, 0.09)
		mat.roughness = 0.95
		body.material_override = mat
		_model_root.add_child(body)

	# Mata merah redup menandakan Pak Darma setengah dikuasai kabut
	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.14, 0.10)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.16, 0.10)
	eye_mat.emission_energy_multiplier = 4.2
	for ex: float in [-0.07, 0.07]:
		var eye: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.028
		sm.height = 0.056
		eye.mesh = sm
		eye.position = Vector3(ex, 1.56, 0.18)
		eye.material_override = eye_mat
		_model_root.add_child(eye)

	_eye_light = OmniLight3D.new()
	_eye_light.position = Vector3(0.0, 1.65, 0.25)
	_eye_light.light_color = Color(0.95, 0.18, 0.14)
	_eye_light.light_energy = 0.75
	_eye_light.omni_range = 7.5
	_eye_light.shadow_enabled = false
	add_child(_eye_light)


func _set_darma_anim(anim_name: String) -> void:
	if _anim_player == null or not is_instance_valid(_anim_player):
		return
	if _current_anim == anim_name:
		return
	_current_anim = anim_name
	WorldBuilder.play_npc_animation(_anim_player, anim_name)


func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var found: AnimationPlayer = _find_anim_player(c)
		if found != null:
			return found
	return null


func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_6:
		return
	if _player == null or not is_instance_valid(_player) or _player.input_locked:
		return

	_pulse_time += delta
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_flash_dazzle_timer = maxf(0.0, _flash_dazzle_timer - delta)
	_flash_dazzle_cd = maxf(0.0, _flash_dazzle_cd - delta)
	_voice_timer -= delta

	var broken_boost: float = float(GameManager.ch6_patok_broken) * 0.65
	var reinforce_calm: float = float(GameManager.ch6_patok_reinforced) * 0.25
	var to_player: Vector3 = _player.global_position - global_position
	var flat_dist: float = Vector2(to_player.x, to_player.z).length()

	var player_sneaking: bool = _player.is_sneaking
	var flashlight_on: bool = GameManager.flashlight_on

	var detect_range: float = (16.0 + float(GameManager.ch6_patok_broken) * 4.0) * GameManager.get_difficulty_ai_detection_multiplier()
	if player_sneaking and not flashlight_on:
		detect_range *= 0.52
	elif flashlight_on:
		detect_range += 4.5
	if GameManager.is_holding_breath and player_sneaking:
		detect_range *= 0.45
	if GameManager.is_hiding and not _pursuit_mode:
		detect_range = 0.0 if (GameManager.is_holding_breath and not flashlight_on) else detect_range * 0.25

	if _pursuit_mode or flat_dist < detect_range:
		_alert_timer = 5.5 if not _pursuit_mode else 999.0
	else:
		var alert_drain: float = (2.5 if GameManager.is_holding_breath else 1.6) if GameManager.is_hiding else 1.0
		_alert_timer = maxf(0.0, _alert_timer - delta * alert_drain)

	# Tension atmosfer berdasarkan jarak
	if flat_dist < 26.0:
		var t_val: float = clampf(1.0 - (flat_dist / 26.0), 0.15, 0.95)
		GameManager.horror_tension = maxf(GameManager.horror_tension, t_val)

	# Indikator visual cahaya mata Pak Darma sesuai status aggro
	if is_instance_valid(_eye_light):
		var eye_state: int = 3 if _attack_windup_timer > 0.0 else (2 if _pursuit_mode else (1 if _alert_timer > 0.0 else 0))
		if eye_state == 2:
			_eye_pulse_accum += delta
			if _eye_pulse_accum >= 0.05:
				_eye_pulse_accum = 0.0
				_eye_light.light_energy = 1.65 + sin(_pulse_time * 9.0) * 0.45
			if _last_eye_state != 2:
				_eye_light.light_color = Color(1.0, 0.12, 0.10)
				_eye_light.omni_range = 10.5
				_last_eye_state = 2
		elif eye_state != _last_eye_state:
			_last_eye_state = eye_state
			if eye_state == 3:
				_eye_light.light_energy = 2.45
				_eye_light.light_color = Color(1.0, 0.08, 0.06)
				_eye_light.omni_range = 11.5
			elif eye_state == 1:
				_eye_light.light_energy = 1.25
				_eye_light.light_color = Color(0.98, 0.18, 0.12)
				_eye_light.omni_range = 8.8
			else:
				_eye_light.light_energy = 0.48
				_eye_light.light_color = Color(0.85, 0.34, 0.18)
				_eye_light.omni_range = 6.5

	var adapt_mult: float = GameManager.get_enemy_speed_multiplier("ch6_darma")
	var move_target: Vector3
	var speed: float
	if _pursuit_mode:
		move_target = _player.global_position
		speed = clampf(4.25 + broken_boost * 0.45 - reinforce_calm * 0.2, 3.8, 5.1) * adapt_mult
	elif _alert_timer > 0.0:
		move_target = _player.global_position
		speed = clampf(3.1 + broken_boost - reinforce_calm, 2.5, 4.6) * adapt_mult
	elif _noise_investigate_timer > 0.0:
		_noise_investigate_timer = maxf(0.0, _noise_investigate_timer - delta)
		move_target = Vector3(_noise_investigate_pos.x, global_position.y, _noise_investigate_pos.z)
		speed = clampf(2.65 + broken_boost * 0.45, 2.2, 3.6) * adapt_mult
		if Vector2(move_target.x - global_position.x, move_target.z - global_position.z).length() < 1.8:
			_noise_investigate_timer = minf(_noise_investigate_timer, 1.4)
	else:
		var pt: Vector3 = PATROL_POINTS[_patrol_idx]
		move_target = Vector3(pt.x, global_position.y, pt.z)
		speed = clampf(2.0 + broken_boost * 0.4, 1.8, 3.2) * adapt_mult
		if Vector2(move_target.x - global_position.x, move_target.z - global_position.z).length() < 2.4:
			_patrol_idx = (_patrol_idx + 1) % PATROL_POINTS.size()

	# Efek silau singkat dari Sorot Fokus Senter (v407/v410) pada Pengintai Rawa
	if flashlight_on and GameManager.is_flashlight_focused and _flash_dazzle_cd <= 0.0 and flat_dist < 14.0 and _player.camera != null:
		var cam_fwd: Vector3 = -_player.camera.global_transform.basis.z.normalized()
		var to_stalker: Vector3 = ((global_position + Vector3(0.0, 1.5, 0.0)) - _player.camera.global_position).normalized()
		if cam_fwd.dot(to_stalker) >= 0.84:
			_flash_dazzle_timer = 2.4
			_flash_dazzle_cd = 9.0
			GameManager.trigger_haptic(20)
			GameManager.push_notification("Sosok Silau!", "Sorot fokus senter memperlambat Pengintai Rawa sesaat!", 2.2)
	if _flash_dazzle_timer > 0.0:
		speed *= 0.35
		if is_instance_valid(_eye_light):
			_eye_light.light_color = Color(1.0, 0.90, 0.65)
			_eye_light.light_energy = 1.9 + sin(_pulse_time * 22.0) * 0.55
			_last_eye_state = -1

	if _attack_windup_timer > 0.0:
		move_target = _player.global_position
		speed *= 0.30

	var dir: Vector3 = move_target - global_position
	dir.y = 0.0
	if dir.length() > 0.15:
		dir = dir.normalized()
		global_position.x += dir.x * speed * delta
		global_position.z += dir.z * speed * delta
		_terrain_y_tick = (_terrain_y_tick + 1) & 1
		if _terrain_y_tick == 0 or flat_dist < 18.0:
			global_position.y = TerrainBuilder.height_at(global_position.x, global_position.z, false)
		var target_yaw: float = atan2(dir.x, dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 5.0, 0.0, 1.0))
		if _attack_windup_timer <= 0.0:
			_set_darma_anim("run" if (_pursuit_mode or _alert_timer > 0.0) else "walk")

	if _voice_timer <= 0.0 and flat_dist < 32.0:
		_voice_timer = 13.0 if not _pursuit_mode else 7.5
		AudioManager.play_sfx_3d(
			"res://assets/audio/sfx/ghost_whisper_far.ogg",
			global_position + Vector3(0.0, 1.5, 0.0),
			-5.5, 34.0
		)

	# Windup telegraph serangan Pak Darma (0.36s) agar bisa dihindari pemain
	if _attack_windup_timer > 0.0:
		_attack_windup_timer -= delta
		if _attack_windup_timer <= 0.0:
			if flat_dist <= 2.55:
				_attack_cooldown = 2.6
				GameManager.record_segment_fail("ch6_darma")
				GameManager.trigger_haptic(55)
				GameManager.apply_damage(24.0, "Serangan Pak Darma yang dirasuki kabut")
			else:
				_attack_cooldown = 1.8
	elif flat_dist < 2.1 and _attack_cooldown <= 0.0:
		_attack_windup_timer = 0.36
		GameManager.trigger_haptic(26)
		GameManager.horror_pulse.emit(0.55)
		AudioManager.play_sfx_3d(
			"res://assets/audio/sfx/sfx_ch6_darma_growl.ogg",
			global_position + Vector3(0.0, 1.4, 0.0),
			-2.5, 25.0
		)
		_set_darma_anim("yelling")
