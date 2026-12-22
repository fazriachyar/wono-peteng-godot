class_name Ch4ChaseController
extends Node3D

# Chapter 4 Blockbuster Survival-Horror Escape — 2 Fase:
# 1. Fase Cinematic Pembuka (12.0 dtk, full voiceline voice_ch4_chase_intro.ogg):
#    Kamera sinematik menyorot Bima, Pak Darma, Sari, dan Jaka lari dari reruntuhan Gapura Dukuh Sela
#    dikejar langsung oleh Monster Penunggu Hutan (creepy_monster.glb) dengan animasi scream -> run.
# 2. Fase Playable Runner Horor Serius (~34 dtk, dipimpin Bima):
#    Tanpa garis warna-warni arcade — murni rintangan alami hutan & rel tua (pohon tumbang berlumut,
#    gerbong lori kayu berkarat, lengkungan dahan/kayu lapuk, longsoran batu).
#    Gagal terlalu banyak (3 benturan atau gagal QTE klimaks dalam kondisi terluka) -> Cutscene Sari diserang -> Game Over!

signal chase_finished(evaded_count: int, total_obstacles: int)
signal chase_failed(reason: String)
signal phase_changed(phase_name: String, subtitle_text: String)
signal qte_requested(prompt_text: String, norm_pos: Vector2, duration: float)
signal qte_ended(success: bool, feedback_text: String)
signal runner_hud_updated(current_lane: int, progress: float, safe_lanes: Array, action_hint: String)

const LANE_POSITIONS: Array[float] = [-2.35, 0.0, 2.35]
const INTRO_DURATION: float = 11.5
const BIMA_Z_OFFSET: float = -1.25
const TRACK_START_Z: float = 108.0
const TRACK_END_Z: float = -63.0
const GHOST_MIN_DIST: float = 2.8
const GHOST_MAX_DIST: float = 5.8
const JUMP_DURATION: float = 0.80
const JUMP_HEIGHT: float = 1.65
const DUCK_DURATION: float = 0.90
const SWIPE_THRESHOLD_PX: float = 40.0
const DUST_POOL_SIZE: int = 36
const MAX_HITS_BEFORE_FAIL: int = 3

var active: bool = false
var playable_phase: bool = false

var _chase_root: Node3D = null
var _runners: Array[Dictionary] = []
var _ghost_node: Node3D = null
var _ghost_anim: AnimationPlayer = null
var _ghost_current_anim: String = ""
var _ghost_light: OmniLight3D = null
var _squad_light: OmniLight3D = null
var _bima_headlamp: SpotLight3D = null
var _ahead_track_light: OmniLight3D = null
var _chase_cam: Camera3D = null

var _track_z: float = TRACK_START_Z
var _current_lane: int = 1 # 0=Kiri, 1=Tengah, 2=Kanan
var _lane_x: float = 0.0
var _jump_y: float = 0.0
var _jump_timer: float = 0.0
var _duck_timer: float = 0.0
var _duck_blend: float = 0.0
var _buffered_jump_timer: float = 0.0
var _fast_fall: bool = false
var _was_airborne: bool = false
var _edge_bump: float = 0.0
var _fov_boost: float = 0.0
var _ghost_dist: float = 4.6
var _ghost_target_dist: float = 4.6
var _ghost_attack_timer: float = 0.0
var _cam_shake: float = 0.0
var _elapsed: float = 0.0
var _hud_emit_accum: float = 0.0
var _intro_beat: int = 0

var _obstacles: Array[Dictionary] = []

var _dust_mmi: MultiMeshInstance3D = null
var _dust_mm: MultiMesh = null
var _dust_pool: Array[Dictionary] = []
var _dust_cursor: int = 0
var _foot_dust_timer: float = 0.0
var _slide_dust_timer: float = 0.0

var _qte_active: bool = false
var _qte_stage: int = 0 # 0=belum, 1=mid-chase QTE, 2=climax QTE
var _qte_mid_done: bool = false
var _qte_done: bool = false
var _qte_timer: float = 0.0
var _evaded_count: int = 0
var _hit_count: int = 0

var _swipe_start: Vector2 = Vector2.ZERO
var _swipe_touch_index: int = -1
var _swipe_triggered: bool = false
var _mouse_swiping: bool = false


func get_total_challenges() -> int:
	return _obstacles.size() + 2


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
	_track_z = TRACK_START_Z
	_current_lane = 1
	_lane_x = LANE_POSITIONS[_current_lane]
	_jump_y = 0.0
	_jump_timer = 0.0
	_duck_timer = 0.0
	_duck_blend = 0.0
	_buffered_jump_timer = 0.0
	_fast_fall = false
	_was_airborne = false
	_edge_bump = 0.0
	_fov_boost = 0.0
	_ghost_dist = 4.6
	_ghost_target_dist = 4.6
	_ghost_attack_timer = 0.0
	_cam_shake = 0.0
	_elapsed = 0.0
	_hud_emit_accum = 0.0
	_intro_beat = 0
	_foot_dust_timer = 0.0
	_slide_dust_timer = 0.0
	_qte_active = false
	_qte_stage = 0
	_qte_mid_done = false
	_qte_done = false
	_qte_timer = 0.0
	_evaded_count = 0
	_hit_count = 0
	_swipe_touch_index = -1
	_swipe_triggered = false
	_mouse_swiping = false

	# 13 rintangan alami hutan & rel tua (z = 60 -> -49) + 2 QTE (tengah z = 8 & klimaks z = -55)
	_obstacles = [
		{"z": 60.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 1], "checked": false, "name": "Pohon Jati Tumbang"},
		{"z": 51.0, "type": "lane_block", "style": "derailed_lorry", "blocked_lanes": [1, 2], "checked": false, "name": "Lori Kayu Terguling"},
		{"z": 42.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Batang Kayu Melintang"},
		{"z": 33.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Dahan & Gapura Kayu Lapuk"},
		{"z": 24.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [0, 2], "checked": false, "name": "Longsoran Batu Lereng"},
		{"z": 15.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [1], "checked": false, "name": "Akar Beringin Tumbang"},
		{"z": 2.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Bantalan Rel Patah"},
		{"z": -7.0, "type": "lane_block", "style": "derailed_lorry", "blocked_lanes": [0, 1], "checked": false, "name": "Gerbong Kayu Lapuk"},
		{"z": -16.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Jaringan Akar Gantung"},
		{"z": -25.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [1, 2], "checked": false, "name": "Tebing Batu Runtuh"},
		{"z": -33.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Pohon Meranti Tumbang"},
		{"z": -41.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 2], "checked": false, "name": "Tumpukan Kayu Tebangan"},
		{"z": -49.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Balok Penyangga Stasiun"},
	]

	_spawn_squad_runners()
	_spawn_angry_ghost()
	_spawn_track_obstacles()
	_setup_dust_pool()

	_chase_cam.current = true
	_chase_cam.fov = 62.0
	AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.04)
	AudioManager.play_voice("res://assets/audio/voices/voice_ch4_chase_intro.ogg", 0.5)
	phase_changed.emit("intro", "Pak Darma: \"Terus lari, Bima! Jalur rel lori tua di depan satu-satunya jalan keluar dari kabut ini!\"")
	_update_transforms(0.016)
	_emit_runner_hud()


func stop_chase() -> void:
	active = false
	playable_phase = false
	_qte_active = false
	_qte_stage = 0
	_qte_mid_done = false
	_qte_done = false
	_swipe_touch_index = -1
	_swipe_triggered = false
	_mouse_swiping = false
	_buffered_jump_timer = 0.0
	_fast_fall = false
	_was_airborne = false
	_duck_blend = 0.0
	_edge_bump = 0.0
	_fov_boost = 0.0
	if _chase_cam != null and is_instance_valid(_chase_cam):
		_chase_cam.fov = 70.0
	_runners.clear()
	_dust_pool.clear()
	_obstacles.clear()
	_dust_mmi = null
	_dust_mm = null
	_ghost_node = null
	_ghost_anim = null
	_ghost_current_anim = ""
	_ghost_attack_timer = 0.0
	_ghost_light = null
	_squad_light = null
	_bima_headlamp = null
	_ahead_track_light = null
	if _chase_root != null and is_instance_valid(_chase_root):
		_chase_root.queue_free()
	_chase_root = null


func move_lane(delta_lane: int) -> void:
	if not active or not playable_phase or delta_lane == 0:
		return
	var next_lane: int = clampi(_current_lane + delta_lane, 0, 2)
	if next_lane != _current_lane:
		var old_x: float = LANE_POSITIONS[_current_lane]
		_current_lane = next_lane
		_fov_boost = maxf(_fov_boost, 1.5)
		var bima_z: float = _track_z + BIMA_Z_OFFSET
		var gy: float = TerrainBuilder.height_at(old_x, bima_z, false) + 0.08
		for i: int in range(3):
			var puff_vel: Vector3 = Vector3(float(-delta_lane) * randf_range(1.2, 2.4), randf_range(0.5, 1.2), randf_range(0.4, 1.4))
			_spawn_dust_puff(Vector3(old_x + randf_range(-0.2, 0.2), gy, bima_z + randf_range(-0.2, 0.2)), puff_vel, randf_range(0.85, 1.2), randf_range(0.32, 0.48))
		AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -9.5, 0.10)
		_emit_runner_hud()
	else:
		_edge_bump = float(delta_lane) * 0.28


func do_jump() -> void:
	if not active or not playable_phase:
		return
	if _jump_timer > 0.16:
		return
	if _jump_timer > 0.0:
		_buffered_jump_timer = 0.20
		return
	_duck_timer = 0.0
	_fast_fall = false
	_jump_timer = JUMP_DURATION
	_was_airborne = true
	_fov_boost = maxf(_fov_boost, 2.2)
	_spawn_ring_dust(_lane_x, _track_z + BIMA_Z_OFFSET, 5, 1.05)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.5, 0.08)
	_emit_runner_hud()


func do_duck() -> void:
	if not active or not playable_phase:
		return
	if _jump_timer > 0.05:
		_fast_fall = true
		return
	if _duck_timer > 0.12:
		return
	_duck_timer = DUCK_DURATION
	_fov_boost = maxf(_fov_boost, 1.8)
	_spawn_ring_dust(_lane_x, _track_z + BIMA_Z_OFFSET, 4, 1.0)
	AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -8.5, 0.06)
	_emit_runner_hud()


func trigger_qte_tap() -> void:
	if not active or not _qte_active:
		return
	_qte_active = false
	_evaded_count += 1
	_ghost_target_dist = clampf(_ghost_target_dist + 1.1, GHOST_MIN_DIST, GHOST_MAX_DIST)
	_ghost_attack_timer = 0.0
	_set_ghost_anim("run", 1.40)
	_fov_boost = maxf(_fov_boost, 3.6)
	_cam_shake = maxf(_cam_shake, 0.28)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -3.0, 0.08)
	if _qte_stage == 1:
		_qte_mid_done = true
		qte_ended.emit(true, "LOLOS! Kalian melompati jurang rel — terus lari!")
	else:
		_qte_done = true
		qte_ended.emit(true, "BERHASIL! Kalian menerobos masuk kawasan Stasiun Lori Tua!")
	_emit_runner_hud()


func _dispatch_swipe(delta_v: Vector2) -> void:
	if absf(delta_v.x) >= absf(delta_v.y):
		move_lane(1 if delta_v.x > 0.0 else -1)
	else:
		if delta_v.y < 0.0:
			if _qte_active:
				trigger_qte_tap()
			else:
				do_jump()
		else:
			do_duck()


func _input(event: InputEvent) -> void:
	if not active or not playable_phase or GameManager.state != GameManager.GameState.PLAYING:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if not ek.pressed or ek.echo:
			return
		var kc: Key = ek.keycode
		var pkc: Key = ek.physical_keycode
		if kc == KEY_A or kc == KEY_LEFT or pkc == KEY_A or pkc == KEY_LEFT:
			move_lane(-1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_D or kc == KEY_RIGHT or pkc == KEY_D or pkc == KEY_RIGHT:
			move_lane(1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_W or kc == KEY_UP or kc == KEY_SPACE or pkc == KEY_W or pkc == KEY_UP or pkc == KEY_SPACE:
			if _qte_active:
				trigger_qte_tap()
			else:
				do_jump()
			get_viewport().set_input_as_handled()
		elif kc == KEY_S or kc == KEY_DOWN or kc == KEY_CTRL or pkc == KEY_S or pkc == KEY_DOWN or pkc == KEY_CTRL:
			do_duck()
			get_viewport().set_input_as_handled()
		elif _qte_active and (kc == KEY_E or kc == KEY_ENTER or pkc == KEY_E or pkc == KEY_ENTER):
			trigger_qte_tap()
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not active or not playable_phase or GameManager.state != GameManager.GameState.PLAYING:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			if _swipe_touch_index == -1:
				_swipe_touch_index = st.index
				_swipe_start = st.position
				_swipe_triggered = false
		elif st.index == _swipe_touch_index:
			if not _swipe_triggered:
				var rel_v: Vector2 = st.position - _swipe_start
				if rel_v.length() >= 36.0:
					_dispatch_swipe(rel_v)
					get_viewport().set_input_as_handled()
			_swipe_touch_index = -1
			_swipe_triggered = false
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if sd.index == _swipe_touch_index and not _swipe_triggered:
			var drag_v: Vector2 = sd.position - _swipe_start
			if drag_v.length() >= SWIPE_THRESHOLD_PX:
				_swipe_triggered = true
				_dispatch_swipe(drag_v)
				get_viewport().set_input_as_handled()
	elif not GameManager.is_touch_mode():
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_mouse_swiping = true
					_swipe_start = mb.position
					_swipe_triggered = false
				elif _mouse_swiping:
					if not _swipe_triggered:
						var mv: Vector2 = mb.position - _swipe_start
						if mv.length() >= 36.0:
							_dispatch_swipe(mv)
							get_viewport().set_input_as_handled()
					_mouse_swiping = false
					_swipe_triggered = false
		elif event is InputEventMouseMotion and _mouse_swiping and not _swipe_triggered:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			var mdv: Vector2 = mm.position - _swipe_start
			if mdv.length() >= SWIPE_THRESHOLD_PX:
				_swipe_triggered = true
				_dispatch_swipe(mdv)
				get_viewport().set_input_as_handled()


func _set_ghost_anim(anim_name: String, speed_sc: float = 1.0) -> void:
	if _ghost_anim == null or not is_instance_valid(_ghost_anim):
		return
	if _ghost_current_anim != anim_name:
		_ghost_current_anim = anim_name
		WorldBuilder.play_npc_animation(_ghost_anim, anim_name)
	_ghost_anim.speed_scale = speed_sc


func _trigger_chase_failure(reason: String) -> void:
	GameManager.record_segment_fail("ch4_chase")
	stop_chase()
	chase_failed.emit(reason)


func step(delta: float) -> void:
	if not active or _chase_root == null:
		return
	_elapsed += delta

	# Subtitle & transisi animasi monster selama fase cinematic pembuka (11.5 dtk)
	if not playable_phase:
		if _elapsed >= 3.2 and _ghost_current_anim == "scream":
			_set_ghost_anim("run", 1.40)
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -3.0, 0.04)
		if _elapsed >= 5.2 and _intro_beat < 1:
			_intro_beat = 1
			_set_ghost_anim("run", 1.40)
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -3.0, 0.05)
			phase_changed.emit("intro", "Bima: \"Pak Darma, jaga Sari dan Jaka di belakangku! Makhluk itu terlalu cepat, dia tepat di belakang kita!\"")
		elif _elapsed >= 9.0 and _intro_beat < 2:
			_intro_beat = 2
			phase_changed.emit("intro", "Pak Darma: \"Pimpin di depan, Bima! Hindari kayu tumbang dan rongsokan rel!\"")

	# Transisi Fase 1 (Cinematic Pembuka) -> Fase 2 (Playable Runner Horor)
	if not playable_phase and _elapsed >= INTRO_DURATION:
		playable_phase = true
		_ghost_target_dist = 4.8
		_ghost_attack_timer = 0.0
		_set_ghost_anim("run", 1.40)
		AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -3.5, 0.05)
		phase_changed.emit("playable", "Pimpin pelarian! Hindari rintangan di jalur rel tua menuju Stasiun Lori!")
		_emit_runner_hud()

	var run_speed: float = 3.0 if not playable_phase else (4.8 * 0.42 if _qte_active else 4.8)
	_track_z -= run_speed * delta

	if _ghost_attack_timer > 0.0:
		_ghost_attack_timer = maxf(0.0, _ghost_attack_timer - delta)
		if _ghost_attack_timer <= 0.0 and playable_phase and not _qte_active:
			_set_ghost_anim("run", 1.40)

	var bima_z: float = _track_z + BIMA_Z_OFFSET

	# Cek 13 rintangan alami pada posisi Z aktual Bima
	if playable_phase:
		for obs: Dictionary in _obstacles:
			if bool(obs["checked"]):
				continue
			var oz: float = float(obs["z"])
			if bima_z <= oz + 0.42:
				obs["checked"] = true
				var otype: String = str(obs["type"])
				var evaded: bool = false
				if otype == "lane_block":
					var bl: Array = obs["blocked_lanes"] as Array
					evaded = not bl.has(_current_lane)
				elif otype == "jump":
					evaded = (_jump_y > 0.42 or _jump_timer > 0.08)
				elif otype == "duck":
					evaded = (_duck_timer > 0.04 or _duck_blend > 0.35)

				if evaded:
					_evaded_count += 1
					_ghost_target_dist = clampf(_ghost_target_dist + 0.35, GHOST_MIN_DIST, GHOST_MAX_DIST)
					if _ghost_attack_timer <= 0.0:
						_set_ghost_anim("run", 1.40)
					qte_ended.emit(true, "Lolos: %s" % str(obs["name"]))
				else:
					_hit_count += 1
					_ghost_target_dist = maxf(GHOST_MIN_DIST, _ghost_target_dist - 1.15)
					_cam_shake = 0.72
					_ghost_attack_timer = 0.95
					_set_ghost_anim("attack", 1.35)
					var safe_dmg: float = minf(14.0, maxf(0.0, GameManager.health - 1.0))
					if safe_dmg > 0.0:
						GameManager.apply_damage(safe_dmg, "Menabrak %s saat dikejar Sosok Penunggu" % str(obs["name"]))
					else:
						GameManager.horror_pulse.emit(0.75)
					AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.0, 0.05)
					qte_ended.emit(false, "TERTABRAK %s! Sosok itu semakin dekat (%d/%d)!" % [str(obs["name"]), _hit_count, MAX_HITS_BEFORE_FAIL])
					if _hit_count >= MAX_HITS_BEFORE_FAIL:
						_trigger_chase_failure("Sari tersusul saat kalian terpeleset rintangan di jalur rel tua.")
						return
				_emit_runner_hud()

		# QTE Pertengahan lintasan (bima_z <= 8.0)
		if not _qte_mid_done and not _qte_active and bima_z <= 8.0:
			_qte_active = true
			_qte_stage = 1
			var q1_dur: float = 2.8 + GameManager.get_qte_bonus_seconds("ch4_chase")
			_qte_timer = q1_dur
			_set_ghost_anim("scream", 1.25)
			AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -2.0, 0.04)
			qte_requested.emit("SENTUH CEPAT — LOMPATI CELA REL PATAH!", Vector2(0.50, 0.42), q1_dur)
			_emit_runner_hud()

		# QTE Klimaks gerbang Stasiun Lori (bima_z <= -55.0)
		if not _qte_done and not _qte_active and bima_z <= -55.0:
			_qte_active = true
			_qte_stage = 2
			var q2_dur: float = 2.9 + GameManager.get_qte_bonus_seconds("ch4_chase")
			_qte_timer = q2_dur
			_set_ghost_anim("attack_2", 1.30)
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.5, 0.04)
			qte_requested.emit("DOBRAK GERBANG STASIUN LORI!", Vector2(0.50, 0.40), q2_dur)
			_emit_runner_hud()

	if _qte_active:
		_qte_timer -= delta
		if _qte_timer <= 0.0:
			_qte_active = false
			_hit_count += 1
			_cam_shake = 0.78
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.5, 0.04)
			if _qte_stage == 1:
				_qte_mid_done = true
				_ghost_target_dist = maxf(GHOST_MIN_DIST, _ghost_target_dist - 1.2)
				qte_ended.emit(false, "TERLAMBAT! Sosok itu hampir mencengkeram Sari!")
				if _hit_count >= MAX_HITS_BEFORE_FAIL:
					_trigger_chase_failure("Kalian kehilangan tempo di rel patah dan Sari tertangkap.")
					return
			else:
				_qte_done = true
				# Gagal QTE klimaks di gerbang stasiun -> monster langsung menyambar Sari!
				_trigger_chase_failure("Gagal mendobrak gerbang stasiun tepat waktu — Sari tertangkap oleh Sosok Penunggu!")
				return
			_emit_runner_hud()

	var target_x: float = LANE_POSITIONS[_current_lane]
	_lane_x = lerpf(_lane_x, target_x, clampf(delta * 14.5, 0.0, 1.0))
	_ghost_dist = lerpf(_ghost_dist, _ghost_target_dist, clampf(delta * 2.8, 0.0, 1.0))
	_edge_bump = lerpf(_edge_bump, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	_fov_boost = maxf(0.0, _fov_boost - delta * 6.0)

	if _buffered_jump_timer > 0.0:
		_buffered_jump_timer = maxf(0.0, _buffered_jump_timer - delta)

	if _jump_timer > 0.0:
		var decay_rate: float = 3.4 if _fast_fall else 1.0
		_jump_timer = maxf(0.0, _jump_timer - delta * decay_rate)
		var jp: float = 1.0 - (_jump_timer / JUMP_DURATION)
		_jump_y = sin(jp * PI) * JUMP_HEIGHT
		if _jump_timer <= 0.0 and _was_airborne:
			_was_airborne = false
			_jump_y = 0.0
			_spawn_ring_dust(_lane_x, bima_z, 7 if _fast_fall else 4, 1.35 if _fast_fall else 0.95)
			if _fast_fall:
				_fast_fall = false
				_cam_shake = maxf(_cam_shake, 0.22)
				_duck_timer = DUCK_DURATION
				_fov_boost = maxf(_fov_boost, 1.8)
				AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -7.5, 0.05)
			elif _buffered_jump_timer > 0.0:
				_buffered_jump_timer = 0.0
				do_jump()
	else:
		_jump_y = 0.0

	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)
	_duck_blend = move_toward(_duck_blend, 1.0 if _duck_timer > 0.0 else 0.0, delta * 9.0)

	if _cam_shake > 0.0:
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.5)

	_update_transforms(delta)
	_update_dust(delta)

	if playable_phase:
		_hud_emit_accum += delta
		if _hud_emit_accum >= 0.08:
			_hud_emit_accum = 0.0
			_emit_runner_hud()

	if _track_z <= TRACK_END_Z:
		var total_obs: int = get_total_challenges()
		var ev_ok: int = _evaded_count
		stop_chase()
		GameManager.reset_segment_fail("ch4_chase")
		chase_finished.emit(ev_ok, total_obs)


func _get_next_obstacle() -> Dictionary:
	var bima_z: float = _track_z + BIMA_Z_OFFSET
	for obs: Dictionary in _obstacles:
		if not bool(obs["checked"]) and float(obs["z"]) < bima_z + 0.5:
			return obs
	return {}


func _emit_runner_hud() -> void:
	if not active:
		return
	var progress: float = clampf((TRACK_START_Z - _track_z) / (TRACK_START_Z - TRACK_END_Z), 0.0, 1.0)
	var safe_lanes: Array[int] = [0, 1, 2]
	var hint: String = "LARI MENUJU STASIUN LORI TUA"
	var bima_z: float = _track_z + BIMA_Z_OFFSET
	var next_obs: Dictionary = _get_next_obstacle()

	if _qte_active:
		hint = "SENTUH LAYAR / SPACE — MENGHINDAR!"
	elif not next_obs.is_empty():
		var dist: float = bima_z - float(next_obs["z"])
		var otype: String = str(next_obs["type"])
		if otype == "lane_block":
			safe_lanes.clear()
			var bl: Array = next_obs["blocked_lanes"] as Array
			for lane_i: int in range(3):
				if not bl.has(lane_i):
					safe_lanes.append(lane_i)
			if dist < 24.0:
				var names: Array[String] = []
				var labels: Array[String] = ["KIRI", "TENGAH", "KANAN"]
				for sl: int in safe_lanes:
					names.append(labels[sl])
				hint = "GESER KE %s (%dm)" % [" / ".join(names), maxi(1, int(ceilf(dist)))]
		elif otype == "jump":
			if dist < 22.0:
				hint = "LOMPATI RINTANGAN (%dm)" % maxi(1, int(ceilf(dist)))
		elif otype == "duck":
			if dist < 22.0:
				hint = "MERUNDUK / SLIDE (%dm)" % maxi(1, int(ceilf(dist)))
	elif bima_z > -55.0:
		hint = "GERBANG STASIUN DI DEPAN — BERSIAP!"

	runner_hud_updated.emit(_current_lane, progress, safe_lanes, hint)


func _spawn_squad_runners() -> void:
	var specs: Array[Dictionary] = [
		{
			"name": "ChaseBima", "path": "res://assets/models/standing_man_cutscene.glb",
			"anim": "running", "speed": 1.25, "offset": Vector3(0.0, 0.0, BIMA_Z_OFFSET), "is_bima": true
		},
		{
			"name": "ChasePakDarma", "path": "res://assets/models/npcs/npc_pak_darma.glb",
			"anim": "walking", "speed": 2.25, "offset": Vector3(-1.35, 0.0, 0.55), "is_bima": false
		},
		{
			"name": "ChaseSari", "path": "res://assets/models/npcs/npc_sari.glb",
			"anim": "walking", "speed": 2.30, "offset": Vector3(1.35, 0.0, 0.45), "is_bima": false
		},
		{
			"name": "ChaseJaka", "path": "res://assets/models/npcs/npc_jaka.glb",
			"anim": "walking", "speed": 2.15, "offset": Vector3(-0.45, 0.0, 1.55), "is_bima": false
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
		if bool(sp["is_bima"]):
			EquipmentRig.apply_bima_skin_tone(actor)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(actor)
		var anim_name: String = str(sp["anim"])
		var base_spd: float = float(sp["speed"])
		if ap != null:
			WorldBuilder.play_npc_animation(ap, anim_name)
			ap.speed_scale = base_spd
		var off: Vector3 = sp["offset"] as Vector3
		_runners.append({
			"node": actor,
			"offset": off,
			"phase": randf_range(0.0, TAU),
			"is_bima": bool(sp["is_bima"]),
			"follow_x": off.x,
			"anim_player": ap,
			"base_speed": base_spd,
			"current_anim": anim_name,
			"jump_delay_y": 0.0,
		})

	# Cahaya bulan lembut agar siluet para pelari & tanah sekitar terbaca jelas tanpa warna arcade
	_squad_light = OmniLight3D.new()
	_squad_light.name = "Ch4SquadMoonKeyLight"
	_squad_light.light_color = Color(0.78, 0.82, 0.90)
	_squad_light.light_energy = 1.55
	_squad_light.omni_range = 20.0
	_squad_light.shadow_enabled = false
	_chase_root.add_child(_squad_light)

	# Senter depan Bima (SpotLight3D menghadap lurus -Z) agar obstacle di depan terlihat jelas saat berlari
	_bima_headlamp = SpotLight3D.new()
	_bima_headlamp.name = "Ch4BimaRunnerFlashlight"
	_bima_headlamp.light_color = Color(1.0, 0.95, 0.84)
	_bima_headlamp.light_energy = 4.2
	_bima_headlamp.spot_range = 34.0
	_bima_headlamp.spot_angle = 44.0
	_bima_headlamp.spot_attenuation = 0.85
	_bima_headlamp.shadow_enabled = false
	_bima_headlamp.rotation_degrees = Vector3(-9.0, 0.0, 0.0)
	_chase_root.add_child(_bima_headlamp)

	# Cahaya bantu jalur depan (~12.5m di depan Bima) agar siluet batang kayu, gerbong, & gapura lapuk mudah terbaca
	_ahead_track_light = OmniLight3D.new()
	_ahead_track_light.name = "Ch4AheadObstacleFillLight"
	_ahead_track_light.light_color = Color(0.85, 0.88, 0.94)
	_ahead_track_light.light_energy = 1.65
	_ahead_track_light.omni_range = 24.0
	_ahead_track_light.shadow_enabled = false
	_chase_root.add_child(_ahead_track_light)


func _spawn_angry_ghost() -> void:
	var gz0: float = TRACK_START_Z + _ghost_dist
	var gy0: float = TerrainBuilder.height_at(0.0, gz0, false)
	var monster_res: Dictionary = WorldBuilder.spawn_creepy_monster(
		_chase_root,
		"Ch4CreepyMonsterPursuer",
		Vector3(0.0, gy0, gz0),
		PI,
		"scream",
		1.28
	)
	_ghost_node = monster_res.get("node", null) as Node3D
	_ghost_anim = monster_res.get("anim", null) as AnimationPlayer
	_ghost_current_anim = "scream"
	if _ghost_anim != null:
		_ghost_anim.speed_scale = 1.15

	if _ghost_node != null:
		_ghost_light = OmniLight3D.new()
		_ghost_light.position = Vector3(0.0, 2.25, -0.85)
		_ghost_light.light_color = Color(0.85, 0.24, 0.16)
		_ghost_light.light_energy = 1.85
		_ghost_light.omni_range = 10.5
		_ghost_light.shadow_enabled = false
		_ghost_node.add_child(_ghost_light)


func _spawn_fallen_tree_obstacle(center_x: float, oz: float, width_span: float, bark_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsFallenTree_%d" % int(oz)
	var gy: float = TerrainBuilder.height_at(center_x, oz, false)
	holder.position = Vector3(center_x, gy, oz)
	_chase_root.add_child(holder)

	# Batang utama tumbang alami
	var trunk: MeshInstance3D = MeshInstance3D.new()
	var c1: CylinderMesh = CylinderMesh.new()
	c1.top_radius = 0.36
	c1.bottom_radius = 0.56
	c1.height = width_span
	c1.radial_segments = 10
	trunk.mesh = c1
	trunk.position = Vector3(0.0, 0.54, 0.0)
	trunk.rotation_degrees = Vector3(0.0, 6.0, 90.0)
	trunk.material_override = bark_mat
	holder.add_child(trunk)

	# Cabang patah mencuat & bonggol akar berlumut
	var branch: MeshInstance3D = MeshInstance3D.new()
	var c2: CylinderMesh = CylinderMesh.new()
	c2.top_radius = 0.12
	c2.bottom_radius = 0.24
	c2.height = 1.9
	c2.radial_segments = 8
	branch.mesh = c2
	branch.position = Vector3(-width_span * 0.22, 1.15, -0.25)
	branch.rotation_degrees = Vector3(-22.0, 14.0, 34.0)
	branch.material_override = bark_mat
	holder.add_child(branch)

	var stump: MeshInstance3D = MeshInstance3D.new()
	var sp: SphereMesh = SphereMesh.new()
	sp.radius = 0.65
	sp.height = 1.15
	sp.radial_segments = 8
	sp.rings = 5
	stump.mesh = sp
	stump.position = Vector3(width_span * 0.36, 0.55, 0.12)
	stump.material_override = moss_mat
	holder.add_child(stump)


func _spawn_derailed_lorry_obstacle(center_x: float, oz: float, width_span: float, rust_mat: StandardMaterial3D, timber_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsDerailedLorry_%d" % int(oz)
	var gy: float = TerrainBuilder.height_at(center_x, oz, false)
	holder.position = Vector3(center_x, gy, oz)
	holder.rotation_degrees = Vector3(0.0, randf_range(-10.0, 10.0), randf_range(-14.0, 14.0))
	_chase_root.add_child(holder)

	# Lori kayu tergelincir (Blender ch4_timber_lorry.glb, fallback box bila tidak ada)
	var lorry_glb: Node3D = ChapterHelpers.spawn_glb(
		holder, "DerailedLorryMesh", "res://assets/models/ch4/ch4_timber_lorry.glb",
		Vector3.ZERO, Vector3.ZERO, Vector3(clampf(width_span / 2.6, 0.72, 1.35), 0.92, 0.72),
		{"iron": rust_mat, "wood": timber_mat, "bark": timber_mat}
	)
	if lorry_glb != null:
		return

	# Bak lori kayu miring & rangka besi karatan (fallback)
	ChapterHelpers.spawn_box(holder, "LorryBed", Vector3(0.0, 0.72, 0.0), Vector3(width_span * 0.86, 0.34, 2.9), rust_mat, false)
	ChapterHelpers.spawn_box(holder, "LorryWallL", Vector3(-width_span * 0.40, 1.32, 0.0), Vector3(0.18, 1.10, 2.85), timber_mat, false)
	ChapterHelpers.spawn_box(holder, "LorryWallR", Vector3(width_span * 0.40, 1.32, 0.0), Vector3(0.18, 1.10, 2.85), timber_mat, false)
	ChapterHelpers.spawn_box(holder, "LorryWallF", Vector3(0.0, 1.32, -1.35), Vector3(width_span * 0.84, 1.10, 0.18), timber_mat, false)
	ChapterHelpers.spawn_box(holder, "LorryWallB", Vector3(0.0, 1.32, 1.35), Vector3(width_span * 0.84, 1.10, 0.18), timber_mat, false)

	# 4 roda besi karatan
	for wx: float in [-width_span * 0.32, width_span * 0.32]:
		for wz: float in [-0.95, 0.95]:
			var wh: MeshInstance3D = MeshInstance3D.new()
			var wc: CylinderMesh = CylinderMesh.new()
			wc.top_radius = 0.36
			wc.bottom_radius = 0.36
			wc.height = 0.18
			wc.radial_segments = 10
			wh.mesh = wc
			wh.position = Vector3(wx, 0.36, wz)
			wh.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			wh.material_override = rust_mat
			holder.add_child(wh)


func _spawn_rockfall_obstacle(lane_x: float, oz: float, stone_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsRockfall_%d_%d" % [int(lane_x * 10.0), int(oz)]
	var gy: float = TerrainBuilder.height_at(lane_x, oz, false)
	holder.position = Vector3(lane_x, gy, oz)
	_chase_root.add_child(holder)

	var offsets: Array[Vector3] = [
		Vector3(0.0, 0.85, 0.0),
		Vector3(-0.62, 0.52, 0.55),
		Vector3(0.58, 0.48, -0.45),
		Vector3(0.18, 1.35, -0.12),
	]
	var radii: Array[float] = [0.95, 0.65, 0.60, 0.55]
	for i: int in range(offsets.size()):
		var rk: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = radii[i]
		sm.height = radii[i] * 1.65
		sm.radial_segments = 7
		sm.rings = 4
		rk.mesh = sm
		rk.position = offsets[i]
		rk.scale = Vector3(1.12, 0.86, 1.05)
		rk.rotation_degrees = Vector3(float(i * 19), float(i * 47), float(i * 13))
		rk.material_override = stone_mat if (i % 2 == 0) else moss_mat
		holder.add_child(rk)


func _spawn_low_log_jump(oz: float, bark_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var gy: float = TerrainBuilder.height_at(0.0, oz, false)
	var log_mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.30
	cm.bottom_radius = 0.36
	cm.height = 7.6
	cm.radial_segments = 10
	log_mi.mesh = cm
	log_mi.position = Vector3(0.0, gy + 0.42, oz)
	log_mi.rotation_degrees = Vector3(0.0, 2.0, 90.0)
	log_mi.material_override = bark_mat
	_chase_root.add_child(log_mi)

	# Bonggol ranting kecil di kiri-kanan agar mudah terbaca sebagai rintangan lompat alami
	for sx: float in [-3.4, 3.4]:
		var st: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.42
		sm.height = 0.72
		sm.radial_segments = 7
		sm.rings = 4
		st.mesh = sm
		st.position = Vector3(sx, gy + 0.38, oz)
		st.material_override = moss_mat
		_chase_root.add_child(st)


func _spawn_timber_arch_duck(oz: float, bark_mat: StandardMaterial3D, rust_mat: StandardMaterial3D) -> void:
	var gy: float = TerrainBuilder.height_at(0.0, oz, false)
	# Tiang kayu penyangga kiri-kanan
	for sx: float in [-3.65, 3.65]:
		var post: MeshInstance3D = MeshInstance3D.new()
		var pc: CylinderMesh = CylinderMesh.new()
		pc.top_radius = 0.22
		pc.bottom_radius = 0.28
		pc.height = 3.1
		pc.radial_segments = 8
		post.mesh = pc
		post.position = Vector3(sx, gy + 1.55, oz)
		post.material_override = bark_mat
		_chase_root.add_child(post)

	# Batang kayu besar melintang di atas (tinggi 1.88m — harus merunduk/slide!)
	var beam: MeshInstance3D = MeshInstance3D.new()
	var bc: CylinderMesh = CylinderMesh.new()
	bc.top_radius = 0.34
	bc.bottom_radius = 0.38
	bc.height = 7.8
	bc.radial_segments = 10
	beam.mesh = bc
	beam.position = Vector3(0.0, gy + 1.92, oz)
	beam.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	beam.material_override = bark_mat
	_chase_root.add_child(beam)

	# Ranting & sulur akar menggantung sedikit ke bawah (siluet jelas untuk merunduk)
	for vx: float in [-2.4, -0.8, 0.9, 2.5]:
		var vine: MeshInstance3D = MeshInstance3D.new()
		var vc: CylinderMesh = CylinderMesh.new()
		vc.top_radius = 0.06
		vc.bottom_radius = 0.03
		vc.height = 0.52
		vc.radial_segments = 6
		vine.mesh = vc
		vine.position = Vector3(vx, gy + 1.52, oz + 0.14)
		vine.rotation_degrees = Vector3(8.0, 0.0, randf_range(-12.0, 12.0))
		vine.material_override = rust_mat
		_chase_root.add_child(vine)


func _spawn_track_obstacles() -> void:
	var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.40, 0.32, 0.24), 0.94, 0.45)
	var moss_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.24, 0.30, 0.22), 0.96, 0.55)
	var rust_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_machinery.png", "res://assets/textures/rusted_metal.png", Color(0.86, 0.82, 0.78), 0.76, 0.38)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/weathered_wall.png", Color(0.76, 0.78, 0.78), 0.94)

	for obs: Dictionary in _obstacles:
		var oz: float = float(obs["z"])
		var otype: String = str(obs["type"])
		var style: String = str(obs.get("style", "fallen_tree"))
		if otype == "jump":
			_spawn_low_log_jump(oz, bark_mat, moss_mat)
		elif otype == "duck":
			_spawn_timber_arch_duck(oz, bark_mat, rust_mat)
		elif otype == "lane_block":
			var bl: Array = obs["blocked_lanes"] as Array
			if bl.size() == 2 and bl.has(0) and bl.has(1):
				if style == "derailed_lorry":
					_spawn_derailed_lorry_obstacle(-1.18, oz, 4.4, rust_mat, bark_mat)
				else:
					_spawn_fallen_tree_obstacle(-1.18, oz, 4.8, bark_mat, moss_mat)
			elif bl.size() == 2 and bl.has(1) and bl.has(2):
				if style == "derailed_lorry":
					_spawn_derailed_lorry_obstacle(1.18, oz, 4.4, rust_mat, bark_mat)
				elif style == "rockfall":
					_spawn_rockfall_obstacle(0.0, oz, stone_mat, moss_mat)
					_spawn_rockfall_obstacle(2.35, oz, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(1.18, oz, 4.8, bark_mat, moss_mat)
			elif bl.size() == 2 and bl.has(0) and bl.has(2):
				if style == "rockfall":
					_spawn_rockfall_obstacle(-2.35, oz, stone_mat, moss_mat)
					_spawn_rockfall_obstacle(2.35, oz, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(-2.35, oz, 2.3, bark_mat, moss_mat)
					_spawn_fallen_tree_obstacle(2.35, oz, 2.3, bark_mat, moss_mat)
			elif bl.size() == 1:
				var lx: float = LANE_POSITIONS[int(bl[0])]
				if style == "rockfall":
					_spawn_rockfall_obstacle(lx, oz, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(lx, oz, 2.35, bark_mat, moss_mat)


func _setup_dust_pool() -> void:
	_dust_pool.clear()
	_dust_cursor = 0

	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.20
	sm.height = 0.36
	sm.radial_segments = 6
	sm.rings = 4

	var dmat: StandardMaterial3D = StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.vertex_color_use_as_albedo = true
	dmat.roughness = 1.0

	_dust_mm = MultiMesh.new()
	_dust_mm.transform_format = MultiMesh.TRANSFORM_3D
	_dust_mm.use_colors = true
	_dust_mm.mesh = sm
	_dust_mm.instance_count = DUST_POOL_SIZE

	var zero_xform: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO)
	for i: int in range(DUST_POOL_SIZE):
		_dust_mm.set_instance_transform(i, zero_xform)
		_dust_mm.set_instance_color(i, Color(0.55, 0.50, 0.44, 0.0))
		_dust_pool.append({
			"alive": false,
			"pos": Vector3.ZERO,
			"vel": Vector3.ZERO,
			"age": 0.0,
			"life": 0.45,
			"scale": 1.0,
		})

	_dust_mmi = MultiMeshInstance3D.new()
	_dust_mmi.name = "Ch4FootstepDustMM"
	_dust_mmi.multimesh = _dust_mm
	_dust_mmi.material_override = dmat
	_dust_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chase_root.add_child(_dust_mmi)


func _spawn_dust_puff(pos: Vector3, vel: Vector3, start_scale: float, life: float) -> void:
	if _dust_pool.is_empty():
		return
	var idx: int = _dust_cursor
	_dust_cursor = (_dust_cursor + 1) % DUST_POOL_SIZE
	var p: Dictionary = _dust_pool[idx]
	p["alive"] = true
	p["pos"] = pos
	p["vel"] = vel
	p["age"] = 0.0
	p["life"] = maxf(0.15, life)
	p["scale"] = start_scale


func _spawn_ring_dust(cx: float, cz: float, count: int, power: float) -> void:
	var gy: float = TerrainBuilder.height_at(cx, cz, false) + 0.08
	for i: int in range(count):
		var ang: float = (TAU / float(maxi(1, count))) * float(i) + randf_range(-0.25, 0.25)
		var spd: float = randf_range(0.9, 1.9) * power
		var vel: Vector3 = Vector3(cos(ang) * spd, randf_range(0.45, 1.15) * power, sin(ang) * spd + 0.8)
		_spawn_dust_puff(Vector3(cx + cos(ang) * 0.22, gy, cz + sin(ang) * 0.22), vel, randf_range(0.8, 1.25) * power, randf_range(0.32, 0.50))


func _update_dust(delta: float) -> void:
	if _dust_mm == null or _dust_pool.is_empty():
		return

	_foot_dust_timer += delta
	var emit_interval: float = 0.14 if not playable_phase else 0.10
	if _foot_dust_timer >= emit_interval:
		_foot_dust_timer = 0.0
		for r: Dictionary in _runners:
			var actor: Node3D = r["node"] as Node3D
			if actor == null or not is_instance_valid(actor):
				continue
			var is_bima: bool = bool(r["is_bima"])
			if is_bima and _jump_y > 0.18:
				continue
			if not is_bima and float(r["jump_delay_y"]) > 0.18:
				continue
			var ap_pos: Vector3 = actor.position
			var gy: float = TerrainBuilder.height_at(ap_pos.x, ap_pos.z, false) + 0.08
			var puff_vel: Vector3 = Vector3(randf_range(-0.55, 0.55), randf_range(0.35, 0.95), randf_range(1.2, 2.5))
			_spawn_dust_puff(
				Vector3(ap_pos.x + randf_range(-0.22, 0.22), gy, ap_pos.z + 0.18),
				puff_vel,
				1.05 if is_bima else 0.78,
				randf_range(0.34, 0.52)
			)

	if playable_phase and _duck_timer > 0.0 and _jump_y <= 0.05:
		_slide_dust_timer += delta
		if _slide_dust_timer >= 0.045:
			_slide_dust_timer = 0.0
			var bz: float = _track_z + BIMA_Z_OFFSET
			var gy_s: float = TerrainBuilder.height_at(_lane_x, bz, false) + 0.08
			_spawn_dust_puff(
				Vector3(_lane_x + randf_range(-0.34, 0.34), gy_s, bz + 0.25),
				Vector3(randf_range(-0.9, 0.9), randf_range(0.4, 1.0), randf_range(1.8, 3.0)),
				randf_range(0.95, 1.35),
				0.40
			)

	var zero_xform: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO)
	for i: int in range(_dust_pool.size()):
		var p: Dictionary = _dust_pool[i]
		if not bool(p["alive"]):
			continue
		var age: float = float(p["age"]) + delta
		var life: float = float(p["life"])
		if age >= life:
			p["alive"] = false
			_dust_mm.set_instance_transform(i, zero_xform)
			_dust_mm.set_instance_color(i, Color(0.55, 0.50, 0.44, 0.0))
			continue
		p["age"] = age
		var pos: Vector3 = (p["pos"] as Vector3) + (p["vel"] as Vector3) * delta
		p["pos"] = pos
		var vel: Vector3 = (p["vel"] as Vector3) * maxf(0.0, 1.0 - delta * 2.2)
		p["vel"] = vel
		var t: float = age / life
		var sc: float = float(p["scale"]) * lerpf(0.4, 1.45, t)
		var alpha: float = lerpf(0.48, 0.0, t)
		_dust_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sc, sc * 0.72, sc)), pos))
		_dust_mm.set_instance_color(i, Color(0.58, 0.53, 0.46, alpha))


func _update_transforms(delta: float) -> void:
	var target_x: float = LANE_POSITIONS[_current_lane]
	var duck_scale_y: float = lerpf(1.0, 0.58, _duck_blend)
	var lean_z: float = clampf((target_x - _lane_x) * 0.11, -0.26, 0.26)
	var squad_y: float = TerrainBuilder.height_at(_lane_x, _track_z, false)

	for r: Dictionary in _runners:
		var actor: Node3D = r["node"] as Node3D
		if actor == null or not is_instance_valid(actor):
			continue
		var off: Vector3 = r["offset"] as Vector3
		var is_bima: bool = bool(r["is_bima"])
		var rx: float = (_lane_x + _edge_bump) if is_bima else lerpf(float(r["follow_x"]), _lane_x + off.x * 0.72, clampf(delta * 5.8, 0.0, 1.0))
		r["follow_x"] = rx
		var rz: float = _track_z + off.z
		var jy: float = _jump_y
		if not is_bima:
			jy = lerpf(float(r["jump_delay_y"]), _jump_y * 0.86, clampf(delta * 8.5, 0.0, 1.0))
			r["jump_delay_y"] = jy
		var ry: float = TerrainBuilder.height_at(rx, rz, false) + jy
		var bob: float = absf(sin(_elapsed * (9.5 if not playable_phase else 12.5) + float(r["phase"]))) * (0.03 if (_duck_timer > 0.0 and is_bima) else 0.08)
		actor.position = Vector3(rx, ry + bob, rz)
		actor.scale = Vector3(1.0, duck_scale_y if is_bima else lerpf(1.0, 0.72, _duck_blend), 1.0)
		actor.rotation.z = lean_z if is_bima else lean_z * 0.55

		if is_bima:
			var ap: AnimationPlayer = r["anim_player"] as AnimationPlayer
			if ap != null:
				var desired_anim: String = "crouching_walk" if (_duck_timer > 0.0 and playable_phase) else "running"
				if str(r["current_anim"]) != desired_anim:
					r["current_anim"] = desired_anim
					WorldBuilder.play_npc_animation(ap, desired_anim)
					ap.speed_scale = 2.0 if desired_anim == "crouching_walk" else float(r["base_speed"])

	if _squad_light != null and is_instance_valid(_squad_light):
		_squad_light.position = Vector3(_lane_x, squad_y + 3.6, _track_z - 3.2)
	if _bima_headlamp != null and is_instance_valid(_bima_headlamp):
		var bima_z_now: float = _track_z + BIMA_Z_OFFSET
		var bima_y_now: float = TerrainBuilder.height_at(_lane_x, bima_z_now, false) + _jump_y
		var duck_drop: float = 0.45 if _duck_timer > 0.0 else 0.0
		_bima_headlamp.position = Vector3(_lane_x, bima_y_now + 1.42 - duck_drop, bima_z_now - 0.35)
	if _ahead_track_light != null and is_instance_valid(_ahead_track_light):
		var ahead_z: float = _track_z - 12.5
		var ahead_y: float = TerrainBuilder.height_at(_lane_x * 0.5, ahead_z, false)
		_ahead_track_light.position = Vector3(_lane_x * 0.5, ahead_y + 3.1, ahead_z)

	if _ghost_node != null and is_instance_valid(_ghost_node):
		var gx: float = _lane_x * 0.55 + sin(_elapsed * 3.4) * 0.65
		var gz: float = _track_z + _ghost_dist
		var gy: float = TerrainBuilder.height_at(gx, gz, false)
		_ghost_node.position = Vector3(gx, gy, gz)
		_ghost_node.rotation.y = PI
		if _ghost_light != null and is_instance_valid(_ghost_light):
			_ghost_light.light_energy = 1.85 + sin(_elapsed * 8.0) * 0.35

	if _chase_cam != null and is_instance_valid(_chase_cam):
		var shake_off: Vector3 = Vector3(
			sin(_elapsed * 40.0) * 0.16 * _cam_shake,
			cos(_elapsed * 35.0) * 0.14 * _cam_shake,
			0.0
		)
		if not playable_phase:
			# Fase 1 Cinematic Pembuka 11.5 detik:
			# 0..4.5 dtk: Shot close-dramatis Monster meraung (scream) lalu berlari (run) di belakang squad.
			# 4.5..8.7 dtk: Tracking shot depan-samping (3/4) menyorot Bima, Pak Darma, Sari, Jaka + monster di belakang.
			# 8.7..11.5 dtk: Orbit mulus sisi kanan ke belakang Bima & monster memasuki gameplay!
			var t_intro: float = clampf(_elapsed / INTRO_DURATION, 0.0, 1.0)
			if t_intro < 0.39:
				var p0: float = t_intro / 0.39
				var s0: float = p0 * p0 * (3.0 - 2.0 * p0)
				var cam_x0: float = lerpf(-2.0, 2.0, s0)
				var cam_z0: float = _track_z + lerpf(-1.2, -5.2, s0)
				var cy0: float = TerrainBuilder.height_at(cam_x0, cam_z0, false)
				_chase_cam.global_position = Vector3(cam_x0, cy0 + lerpf(1.85, 2.10, s0), cam_z0) + shake_off
				_chase_cam.fov = 58.0
				var look_z0: float = _track_z + lerpf(_ghost_dist, 1.8, s0)
				var ly0: float = TerrainBuilder.height_at(0.0, look_z0, false) + 1.55
				_chase_cam.look_at(Vector3(0.0, ly0, look_z0), Vector3.UP)
			elif t_intro < 0.76:
				var p1: float = (t_intro - 0.39) / 0.37
				var s1: float = p1 * p1 * (3.0 - 2.0 * p1)
				var cam_x1: float = lerpf(2.0, 3.6, s1)
				var cam_z1: float = _track_z + lerpf(-5.2, -4.8, s1)
				var cy1: float = TerrainBuilder.height_at(cam_x1, cam_z1, false)
				_chase_cam.global_position = Vector3(cam_x1, cy1 + lerpf(2.10, 2.45, s1), cam_z1) + shake_off
				_chase_cam.fov = 62.0
				var ly1: float = TerrainBuilder.height_at(0.0, _track_z + 1.8, false) + 1.50
				_chase_cam.look_at(Vector3(0.0, ly1, _track_z + 1.8), Vector3.UP)
			else:
				var p2: float = (t_intro - 0.76) / 0.24
				var s2: float = p2 * p2 * (3.0 - 2.0 * p2)
				var start_ang: float = atan2(3.6, 4.8)
				var ang: float = lerpf(start_ang, PI, s2)
				var start_rad: float = Vector2(3.6, 4.8).length()
				var rad: float = lerpf(start_rad, 9.2, s2)
				var cam_x2: float = sin(ang) * rad
				var cam_z2: float = _track_z - cos(ang) * rad
				var cy2: float = TerrainBuilder.height_at(cam_x2, cam_z2, false)
				_chase_cam.global_position = Vector3(cam_x2, cy2 + lerpf(2.45, 3.45, s2), cam_z2) + shake_off
				_chase_cam.fov = lerpf(62.0, 68.0, s2)
				var look_z2: float = _track_z + lerpf(1.8, -10.0, s2)
				var ly2: float = TerrainBuilder.height_at(0.0, look_z2, false) + lerpf(1.50, 1.35, s2)
				_chase_cam.look_at(Vector3(0.0, ly2, look_z2), Vector3.UP)
		else:
			var cy: float = TerrainBuilder.height_at(_lane_x, _track_z + 9.2, false)
			var run_bob: float = sin(_elapsed * 12.5) * (0.02 if _duck_timer > 0.0 else 0.05)
			var cam_pos: Vector3 = Vector3(_lane_x * 0.72, cy + 3.45 + run_bob + _jump_y * 0.30 - _duck_blend * 0.22, _track_z + 9.2) + shake_off
			var look_y: float = TerrainBuilder.height_at(_lane_x, _track_z - 10.0, false) + 1.35 - _duck_blend * 0.18
			_chase_cam.global_position = cam_pos
			_chase_cam.look_at(Vector3(_lane_x * 0.85, look_y, _track_z - 10.0), Vector3.UP)
			_chase_cam.rotation.z += lean_z * 0.25
			_chase_cam.fov = lerpf(_chase_cam.fov, 68.0 + _fov_boost, clampf(delta * 8.0, 0.0, 1.0))
