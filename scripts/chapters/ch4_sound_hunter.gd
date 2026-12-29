class_name Ch4SoundHunter
extends Node3D

# AI "Pemburu Kabut" (Chapter 4 — Stasiun Loko Tua)
# Menggunakan FSM sederhana (PATROL / INVESTIGATE / SEARCH / RETREAT)
# Mekanik unik: PEKA SUARA KERAS (lari, pintu dibuka keras, dorong lori),
# BUKAN senter! Jika pemain berjongkok (Sneak) dan diam, entitas kehilangan jejak.

enum HunterState {
	PATROL,
	INVESTIGATE,
	SEARCH,
	RETREAT,
}

var current_state: HunterState = HunterState.PATROL

var _player: PlayerController = null
var _patrol_points: Array[Vector3] = []
var _patrol_index: int = 0
var _target_noise_pos: Vector3 = Vector3.ZERO
var _chase_speed: float = 5.6
var _search_timer: float = 0.0
var _retreat_timer: float = 0.0
var _growl_cooldown: float = 0.0
var _attack_cooldown: float = 0.0
var _attack_windup_timer: float = 0.0
var _anim_time: float = 0.0

var _body_pivot: Node3D = null
var _head_pivot: Node3D = null
var _eye_mat: StandardMaterial3D = null


func _ready() -> void:
	_build_silhouette_mesh()
	if not GameManager.noise_emitted.is_connected(notify_noise):
		GameManager.noise_emitted.connect(notify_noise)


func _exit_tree() -> void:
	if GameManager.noise_emitted.is_connected(notify_noise):
		GameManager.noise_emitted.disconnect(notify_noise)


func bind_player(p: PlayerController) -> void:
	_player = p


func set_patrol_points(points: Array[Vector3]) -> void:
	_patrol_points.clear()
	for pt: Vector3 in points:
		_patrol_points.append(pt)
	_patrol_index = 0


func _build_silhouette_mesh() -> void:
	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	add_child(_body_pivot)

	var cloak_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/guardian_cloak.png",
		"res://assets/textures/guardian_cloak.png",
		Color(0.14, 0.14, 0.16), 0.96, 0.0, Vector3(1.2, 1.4, 1.0), true
	)
	var void_mat: StandardMaterial3D = StandardMaterial3D.new()
	void_mat.albedo_color = Color(0.02, 0.02, 0.025)
	void_mat.roughness = 0.98

	_eye_mat = StandardMaterial3D.new()
	_eye_mat.albedo_color = Color(0.86, 0.92, 0.88)
	_eye_mat.emission_enabled = true
	_eye_mat.emission = Color(0.72, 0.88, 0.82)
	_eye_mat.emission_energy_multiplier = 2.6

	# Jubah tinggi ramping melayang bungkuk (~2.35 m) — tanpa OmniLight3D demi performa Android GLES3!
	var torso: MeshInstance3D = MeshInstance3D.new()
	var t_cyl: CylinderMesh = CylinderMesh.new()
	t_cyl.top_radius = 0.24
	t_cyl.bottom_radius = 0.58
	t_cyl.height = 1.88
	t_cyl.radial_segments = 10
	torso.mesh = t_cyl
	torso.position = Vector3(0.0, 0.98, 0.0)
	torso.material_override = cloak_mat
	_body_pivot.add_child(torso)

	var shoulders: MeshInstance3D = MeshInstance3D.new()
	var sh_sp: SphereMesh = SphereMesh.new()
	sh_sp.radius = 0.44
	sh_sp.height = 0.56
	sh_sp.radial_segments = 8
	sh_sp.rings = 5
	shoulders.mesh = sh_sp
	shoulders.position = Vector3(0.0, 1.78, -0.08)
	shoulders.scale = Vector3(1.24, 0.82, 0.85)
	shoulders.material_override = cloak_mat
	_body_pivot.add_child(shoulders)

	# Lengan panjang menggapai ke depan
	for side_s: float in [-1.0, 1.0]:
		var arm: MeshInstance3D = MeshInstance3D.new()
		var a_cyl: CylinderMesh = CylinderMesh.new()
		a_cyl.top_radius = 0.09
		a_cyl.bottom_radius = 0.13
		a_cyl.height = 1.28
		a_cyl.radial_segments = 8
		arm.mesh = a_cyl
		arm.position = Vector3(side_s * 0.46, 1.32, -0.28)
		arm.rotation_degrees = Vector3(38.0, 0.0, side_s * 12.0)
		arm.material_override = cloak_mat
		_body_pivot.add_child(arm)

	# Kepala miring seakan mendengarkan suara + 2 celah mata pucat tipis
	_head_pivot = Node3D.new()
	_head_pivot.name = "HeadPivot"
	_head_pivot.position = Vector3(0.0, 2.08, -0.10)
	_body_pivot.add_child(_head_pivot)

	var head: MeshInstance3D = MeshInstance3D.new()
	var h_sp: SphereMesh = SphereMesh.new()
	h_sp.radius = 0.24
	h_sp.height = 0.50
	h_sp.radial_segments = 8
	h_sp.rings = 5
	head.mesh = h_sp
	head.material_override = void_mat
	_head_pivot.add_child(head)

	for ex: float in [-0.08, 0.08]:
		var slit: MeshInstance3D = MeshInstance3D.new()
		var sl_box: BoxMesh = BoxMesh.new()
		sl_box.size = Vector3(0.05, 0.025, 0.03)
		slit.mesh = sl_box
		slit.position = Vector3(ex, 0.03, -0.22)
		slit.material_override = _eye_mat
		_head_pivot.add_child(slit)


func notify_noise(noise_pos: Vector3, loudness: float, source_id: String = "") -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	if current_state == HunterState.RETREAT or loudness <= 0.0:
		return
	var dist: float = Vector2(global_position.x - noise_pos.x, global_position.z - noise_pos.z).length()
	var det_mult: float = GameManager.get_difficulty_ai_detection_multiplier()
	var hear_radius: float = 78.0 if source_id == "lorry" else (maxf(loudness, 12.0) * det_mult)
	if dist <= hear_radius:
		_target_noise_pos = noise_pos
		_chase_speed = 6.0 if loudness >= 24.0 else 4.6
		current_state = HunterState.INVESTIGATE
		if _growl_cooldown <= 0.0:
			_growl_cooldown = 4.0
			# SFX hantu berkeliaran dihapus agar eksplorasi Chapter 4 tetap atmosferik tanpa spam suara
			GameManager.horror_pulse.emit(0.35)


func _move_toward_xz(target: Vector3, speed: float, delta: float) -> float:
	var dx: float = target.x - global_position.x
	var dz: float = target.z - global_position.z
	var dist: float = sqrt(dx * dx + dz * dz)
	if dist > 0.05:
		var step: float = minf(dist, speed * delta)
		global_position.x += (dx / dist) * step
		global_position.z += (dz / dist) * step
		global_position.y = TerrainBuilder.height_at(global_position.x, global_position.z, false)
		var target_yaw: float = atan2(-dx, -dz)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 5.2))
	return dist


func _pick_farthest_patrol_point() -> Vector3:
	if _patrol_points.is_empty():
		return Vector3(-22.0, TerrainBuilder.height_at(-22.0, -4.0, false), -4.0)
	if _player == null or not is_instance_valid(_player):
		return _patrol_points[0]
	var best: Vector3 = _patrol_points[0]
	var best_d2: float = -1.0
	for pt: Vector3 in _patrol_points:
		var d2: float = Vector2(pt.x - _player.global_position.x, pt.z - _player.global_position.z).length_squared()
		if d2 > best_d2:
			best_d2 = d2
			best = pt
	return best


func _process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or GameManager.current_chapter != GameManager.ChapterId.CHAPTER_4 or _player == null or not is_instance_valid(_player) or _player.input_locked:
		return

	_anim_time += delta
	_growl_cooldown = maxf(0.0, _growl_cooldown - delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

	# Catatan: Pemburu Kabut sengaja TIDAK memeriksa GameManager.flashlight_on!
	var p_pos: Vector3 = _player.global_position
	var p_dist: float = Vector2(global_position.x - p_pos.x, global_position.z - p_pos.z).length()
	var p_speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()

	# Tension horor berdasarkan kedekatan Pemburu Kabut saat tidak retreat
	if current_state != HunterState.RETREAT and p_dist < 22.0:
		var t_val: float = clampf(1.0 - (p_dist / 22.0), 0.18, 0.92)
		GameManager.horror_tension = maxf(GameManager.horror_tension, t_val)

	# Windup telegraph serangan (0.32s) agar pemain punya celah reaksi yang adil
	if _attack_windup_timer > 0.0:
		_attack_windup_timer -= delta
		_move_toward_xz(p_pos, 1.35, delta)
		if _body_pivot != null:
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.36, minf(1.0, delta * 12.0))
		if _eye_mat != null:
			_eye_mat.emission_energy_multiplier = 6.5
		if _attack_windup_timer <= 0.0:
			var hit_dist: float = (1.10 if GameManager.is_holding_breath else 1.55) if _player.is_sneaking else 2.35
			var hidden_safe: bool = GameManager.is_hiding and (GameManager.is_holding_breath or p_dist > 2.4)
			if p_dist <= hit_dist and not hidden_safe:
				_attack_cooldown = 4.5
				_retreat_timer = 6.5
				current_state = HunterState.RETREAT
				# SFX screech hantu berkeliaran dihilangkan sesuai arahan desain Chapter 4
				GameManager.record_segment_fail("ch4_hunter")
				GameManager.trigger_haptic(55)
				GameManager.apply_damage(25.0, "Pemburu Kabut menerkam ke arah suaramu! Jongkok (Sneak) & diam saat ia mendekat.")
			else:
				_attack_cooldown = 1.8
				current_state = HunterState.SEARCH
				_search_timer = 2.6
		return

	# Mulai telegraph terkaman (hanya jika tidak sedang retreat)
	if current_state != HunterState.RETREAT and _attack_cooldown <= 0.0:
		var strike_dist: float = (0.85 if GameManager.is_holding_breath else 1.15) if _player.is_sneaking else 1.95
		var hide_masked: bool = GameManager.is_hiding and (GameManager.is_holding_breath or p_dist > 2.4)
		if p_dist <= strike_dist and not hide_masked:
			_attack_windup_timer = 0.32
			GameManager.trigger_haptic(25)
			GameManager.horror_pulse.emit(0.55)
			return

	var near_visual_ch4: bool = (p_dist <= 36.0)
	if _eye_mat != null and near_visual_ch4:
		var target_eye: float = 2.2
		if current_state == HunterState.INVESTIGATE:
			target_eye = 4.2
		elif current_state == HunterState.SEARCH:
			target_eye = 3.2
		elif current_state == HunterState.RETREAT:
			target_eye = 1.2
		if absf(_eye_mat.emission_energy_multiplier - target_eye) > 0.02:
			_eye_mat.emission_energy_multiplier = lerpf(_eye_mat.emission_energy_multiplier, target_eye, minf(1.0, delta * 6.0))

	match current_state:
		HunterState.PATROL:
			if not _patrol_points.is_empty():
				var wp: Vector3 = _patrol_points[_patrol_index]
				if _move_toward_xz(wp, 2.6, delta) <= 1.5:
					_patrol_index = (_patrol_index + 1) % _patrol_points.size()
			if near_visual_ch4:
				if _body_pivot != null:
					_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.06, minf(1.0, delta * 3.0))
					_body_pivot.position.y = sin(_anim_time * 3.4) * 0.08
				if _head_pivot != null:
					_head_pivot.rotation.y = sin(_anim_time * 1.4) * 0.25

		HunterState.INVESTIGATE:
			var remain: float = _move_toward_xz(_target_noise_pos, _chase_speed * GameManager.get_enemy_speed_multiplier("ch4_hunter"), delta)
			if near_visual_ch4:
				if _body_pivot != null:
					_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.24, minf(1.0, delta * 5.0))
					_body_pivot.position.y = sin(_anim_time * 9.5) * 0.10
				if _head_pivot != null:
					_head_pivot.rotation.y = sin(_anim_time * 4.5) * 0.12
			if remain <= 2.0:
				current_state = HunterState.SEARCH
				_search_timer = 3.8

		HunterState.SEARCH:
			_search_timer -= delta * ((1.8 if GameManager.is_holding_breath else 1.25) if GameManager.is_hiding else 1.0)
			if _body_pivot != null:
				_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.14, minf(1.0, delta * 4.0))
				_body_pivot.position.y = sin(_anim_time * 2.4) * 0.05
			if _head_pivot != null:
				_head_pivot.rotation.y = sin(_anim_time * 2.9) * 0.78
			# Jika pemain tidak sneak dan masih bergerak dekat -> kejar lagi!
			var close_det: float = 7.5 * GameManager.get_difficulty_ai_detection_multiplier()
			if GameManager.is_holding_breath:
				close_det *= 0.45
			if (not GameManager.is_hiding) and p_dist <= close_det and (not _player.is_sneaking) and p_speed > 0.5:
				_target_noise_pos = p_pos
				_chase_speed = 5.6
				current_state = HunterState.INVESTIGATE
			elif _search_timer <= 0.0:
				current_state = HunterState.PATROL
				if p_dist <= 16.0 and _player.is_sneaking and p_speed < 0.35:
					GameManager.push_notification(
						"Pemburu Kabut Menjauh",
						"Napasmu tertahan... sosok itu kehilangan jejak suaramu dan kembali ke kabut.",
						4.5
					)

		HunterState.RETREAT:
			_retreat_timer -= delta
			var away_pt: Vector3 = _pick_farthest_patrol_point()
			_move_toward_xz(away_pt, 5.2, delta)
			if _body_pivot != null:
				_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.10, minf(1.0, delta * 3.0))
			if _retreat_timer <= 0.0:
				current_state = HunterState.PATROL
