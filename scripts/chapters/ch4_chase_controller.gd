class_name Ch4ChaseController
extends Node3D

# Chapter 4 Blockbuster Survival-Horror Forest Escape — Map Hutan Berkelok Tersendiri:
# 1. Fase Cinematic Pembuka (11.5 dtk, full voiceline voice_ch4_chase_intro.ogg):
#    Rombongan (Bima, Pak Darma, Sari, Jaka) lari menembus koridor hutan berkabut gelap
#    dikejar Monster Penunggu Hutan (creepy_monster.glb).
# 2. Fase Playable Forest Runner Panjang & Berkelok (~460m di dalam hutan, ~24 rintangan alami):
#    Lari sepenuhnya di hutan gelap berkelok-kelok (bukan di area stasiun), dipenuhi 5 QTE
#    dramatis yang masing-masing langsung diikuti Mini-Cutscene sinematik.
# 3. Ujung Jalur: Keluar dari rimba berkabut lalu menyelinap bersembunyi di balik dinding
#    pinggiran Depo Stasiun Loko Tua -> menyambung ke cutscene ch4_chase_victory & Bab 4.

signal chase_finished(evaded_count: int, total_obstacles: int)
signal chase_failed(reason: String)
signal phase_changed(phase_name: String, subtitle_text: String)
signal qte_requested(prompt_text: String, norm_pos: Vector2, duration: float)
signal qte_ended(success: bool, feedback_text: String)
signal runner_hud_updated(current_lane: int, progress: float, safe_lanes: Array, action_hint: String)

const MAP_ORIGIN: Vector3 = Vector3(1600.0, 12.0, 0.0)
const LANE_POSITIONS: Array[float] = [-2.35, 0.0, 2.35]
const INTRO_DURATION: float = 11.5
const BIMA_S_OFFSET: float = 1.25
const TRACK_START_S: float = 0.0
const TRACK_END_S: float = 448.0
const GHOST_MIN_DIST: float = 2.8
const GHOST_MAX_DIST: float = 6.2
const JUMP_DURATION: float = 0.80
const JUMP_HEIGHT: float = 1.65
const DUCK_DURATION: float = 0.90
const SWIPE_THRESHOLD_PX: float = 40.0
const DUST_POOL_SIZE: int = 36
const MAX_HITS_BEFORE_FAIL: int = 4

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
var _bima_flashlight_anchor: Node3D = null
var _bima_beam_mesh: MeshInstance3D = null
var _ahead_track_light: OmniLight3D = null
var _chase_cam: Camera3D = null

var _track_s: float = TRACK_START_S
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
var _ghost_dist: float = 4.8
var _ghost_target_dist: float = 4.8
var _ghost_attack_timer: float = 0.0
var _cam_shake: float = 0.0
var _elapsed: float = 0.0
var _hud_emit_accum: float = 0.0
var _intro_beat: int = 0

var _obstacles: Array[Dictionary] = []
var _qte_events: Array[Dictionary] = []
var _active_qte_idx: int = -1
var _qte_active: bool = false
var _qte_timer: float = 0.0

var _qte_cs_active: bool = false
var _qte_cs_idx: int = -1
var _qte_cs_timer: float = 0.0
var _qte_cs_duration: float = 2.4
var _qte_cs_success: bool = true

var _dust_mmi: MultiMeshInstance3D = null
var _dust_mm: MultiMesh = null
var _dust_pool: Array[Dictionary] = []
var _dust_cursor: int = 0
var _foot_dust_timer: float = 0.0
var _slide_dust_timer: float = 0.0

var _evaded_count: int = 0
var _hit_count: int = 0

var _swipe_start: Vector2 = Vector2.ZERO
var _swipe_touch_index: int = -1
var _swipe_triggered: bool = false
var _mouse_swiping: bool = false
var _gp_stick_x_armed: bool = true
var _gp_stick_y_armed: bool = true
var _gp_r2_armed: bool = true


func get_total_challenges() -> int:
	return _obstacles.size() + _qte_events.size()


func _curve_center_x(s: float) -> float:
	return sin(s * 0.022) * 22.0 + sin(s * 0.053 + 1.1) * 10.5 + cos(s * 0.011) * 8.0 - 8.0


func _curve_dx_ds(s: float) -> float:
	return cos(s * 0.022) * (22.0 * 0.022) + cos(s * 0.053 + 1.1) * (10.5 * 0.053) - sin(s * 0.011) * (8.0 * 0.011)


func _ground_y(s: float) -> float:
	return MAP_ORIGIN.y + sin(s * 0.035) * 0.55 + cos(s * 0.017) * 0.35


func _track_forward(s: float) -> Vector3:
	return Vector3(_curve_dx_ds(s), 0.0, -1.0).normalized()


func _track_right(s: float) -> Vector3:
	return Vector3(1.0, 0.0, _curve_dx_ds(s)).normalized()


func _track_yaw_actor(s: float) -> float:
	var fwd: Vector3 = _track_forward(s)
	return atan2(fwd.x, fwd.z)


func _track_yaw_light(s: float) -> float:
	var fwd: Vector3 = _track_forward(s)
	return atan2(-fwd.x, -fwd.z)


func _track_to_world(s: float, lateral_x: float, y_offset: float = 0.0) -> Vector3:
	var cx: float = MAP_ORIGIN.x + _curve_center_x(s)
	var cz: float = MAP_ORIGIN.z - s
	var right: Vector3 = _track_right(s)
	return Vector3(cx, _ground_y(s) + y_offset, cz) + right * lateral_x


func start_chase(parent_world: Node3D, cam: Camera3D) -> void:
	stop_chase()
	if parent_world == null or cam == null:
		return
	_chase_cam = cam
	_chase_root = Node3D.new()
	_chase_root.name = "Ch4ForestEscapeChaseRoot"
	parent_world.add_child(_chase_root)

	active = true
	playable_phase = false
	_track_s = TRACK_START_S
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
	_ghost_dist = 4.8
	_ghost_target_dist = 4.8
	_ghost_attack_timer = 0.0
	_cam_shake = 0.0
	_elapsed = 0.0
	_hud_emit_accum = 0.0
	_intro_beat = 0
	_foot_dust_timer = 0.0
	_slide_dust_timer = 0.0
	_active_qte_idx = -1
	_qte_active = false
	_qte_timer = 0.0
	_qte_cs_active = false
	_qte_cs_idx = -1
	_qte_cs_timer = 0.0
	_qte_cs_duration = 2.4
	_qte_cs_success = true
	_evaded_count = 0
	_hit_count = 0
	_swipe_touch_index = -1
	_swipe_triggered = false
	_mouse_swiping = false

	# 24 rintangan murni hutan gelap berkelok (s = 48 -> 418) + 5 QTE ber-cutscene
	_obstacles = [
		# Sektor 1: Pintu Rimba (s = 48..70)
		{"s": 48.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 1], "checked": false, "name": "Pohon Jati Tumbang"},
		{"s": 59.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Akar Melintang"},
		{"s": 70.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [1, 2], "checked": false, "name": "Batu Tebing Runtuh"},
		# [QTE 1 di s = 82.0 + Cutscene Lompat Akar Raksasa]
		# Sektor 2: Tikungan Kabut Utara (s = 104..152)
		{"s": 104.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Dahan Beringin Rendah"},
		{"s": 116.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 2], "checked": false, "name": "Batang Lapuk Kiri-Kanan"},
		{"s": 128.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Tunggul Kayu Besar"},
		{"s": 140.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [0, 1], "checked": false, "name": "Longsoran Lereng Gelap"},
		{"s": 152.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [1], "checked": false, "name": "Pohon Meranti Tumbang"},
		# [QTE 2 di s = 166.0 + Cutscene Luncur Bawah Batang Tumbang]
		# Sektor 3: Lembah Akar Berliku (s = 190..238)
		{"s": 190.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [1, 2], "checked": false, "name": "Tumpukan Batang Hutan"},
		{"s": 202.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Jaringan Sulur Gantung"},
		{"s": 214.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [0, 2], "checked": false, "name": "Batu Lumut Tebing"},
		{"s": 226.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Akar Pohon Tua"},
		{"s": 238.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 1], "checked": false, "name": "Kayu Hutan Terkulai"},
		# [QTE 3 di s = 252.0 + Cutscene Tarik Sari Melewati Tikungan Licin]
		# Sektor 4: Jurang Pohon Mati (s = 276..324)
		{"s": 276.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Ranting Patah Melintang"},
		{"s": 288.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [1, 2], "checked": false, "name": "Longsoran Batu Basah"},
		{"s": 300.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Batang Mahoni Tumbang"},
		{"s": 312.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 2], "checked": false, "name": "Bonggol Akar Kembar"},
		{"s": 324.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Lengkungan Dahan Gelap"},
		# [QTE 4 di s = 338.0 + Cutscene Dobrak Pagar Kayu Hutan]
		# Sektor 5: Pinggiran Hutan Menuju Stasiun Loko (s = 362..418)
		{"s": 362.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 1], "checked": false, "name": "Pohon Tumbang Pinggir Rimba"},
		{"s": 374.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Kayu Penahan Lereng"},
		{"s": 386.0, "type": "lane_block", "style": "rockfall", "blocked_lanes": [1, 2], "checked": false, "name": "Runtuhan Batu Jalan"},
		{"s": 398.0, "type": "duck", "style": "timber_arch", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Dahan Terakhir Rimba"},
		{"s": 408.0, "type": "lane_block", "style": "fallen_tree", "blocked_lanes": [0, 2], "checked": false, "name": "Tumpukan Kayu Lapuk"},
		{"s": 418.0, "type": "jump", "style": "low_log", "blocked_lanes": [0, 1, 2], "checked": false, "name": "Akar Tepi Pagar Stasiun"},
		# [QTE 5 Klimaks di s = 434.0 + Cutscene Menyelinap Sembunyi di Dekat Stasiun Loko Tua]
	]

	_qte_events = [
		{
			"s": 82.0,
			"done": false,
			"prompt": "TAP CEPAT — LOMPATI AKAR RAKSASA!",
			"pos": Vector2(0.50, 0.42),
			"duration": 2.7,
			"cs_dur": 2.4,
			"cam_style": "side_leap",
			"ok_feedback": "LOLOS! Kalian melompati jalinan akar raksasa!",
			"ok_sub": "Bima: \"Awas akarnya! Terus ikut jalanku ke tikungan kiri!\"",
			"fail_feedback": "TERTANGKAP RANTING! Sosok itu menyambar dari belakang!",
			"fail_sub": "Pak Darma: \"Cepat bangkit, Bima! Dia tepat di belakang kita!\"",
			"fatal_on_fail": false,
		},
		{
			"s": 166.0,
			"done": false,
			"prompt": "TAP CEPAT — LUNCUR DI BAWAH BATANG TUMBANG!",
			"pos": Vector2(0.46, 0.46),
			"duration": 2.6,
			"cs_dur": 2.4,
			"cam_style": "low_slide",
			"ok_feedback": "BERHASIL! Kalian meluncur lolos dari cakaran di atas kepala!",
			"ok_sub": "Sari: \"Hampir saja! Cakarnya menyambar tepat di atas kepalaku!\"",
			"fail_feedback": "TERBENTUR DAHAN! Kalian kehilangan jarak aman!",
			"fail_sub": "Jaka: \"Aduh! Terus lari, jangan menoleh ke belakang!\"",
			"fatal_on_fail": false,
		},
		{
			"s": 252.0,
			"done": false,
			"prompt": "TAP CEPAT — TARIK SARI DI TIKUNGAN LICIN!",
			"pos": Vector2(0.54, 0.40),
			"duration": 2.6,
			"cs_dur": 2.5,
			"cam_style": "front_pull",
			"ok_feedback": "SARI SELAMAT! Kalian kembali melesat menembus kabut!",
			"ok_sub": "Bima: \"Pegang tanganku, Sari! Jangan sampai lepas!\"",
			"fail_feedback": "TERLAMBAT! Sari terpeleset, monster makin mendekat!",
			"fail_sub": "Sari: \"Kakiku licin! Cepat tarik aku, Bima!\"",
			"fatal_on_fail": false,
		},
		{
			"s": 338.0,
			"done": false,
			"prompt": "TAP CEPAT — DOBRAK PAGAR KAYU HUTAN!",
			"pos": Vector2(0.50, 0.42),
			"duration": 2.6,
			"cs_dur": 2.5,
			"cam_style": "breach_push",
			"ok_feedback": "JEBOL! Cahaya kuning Stasiun Loko mulai tampak di ujung hutan!",
			"ok_sub": "Pak Darma: \"Pagarnya jebol! Aku lihat lampu Depo Stasiun Loko di depan!\"",
			"fail_feedback": "TERTAHAN PAGAR! Sosok itu menghantam dari belakang!",
			"fail_sub": "Pak Darma: \"Dorong lagi! Stasiun Loko sudah di ujung jalan ini!\"",
			"fatal_on_fail": false,
		},
		{
			"s": 434.0,
			"done": false,
			"prompt": "TAP CEPAT — SEMBUNYI DI BALIK DINDING DEPO LOKO!",
			"pos": Vector2(0.50, 0.38),
			"duration": 2.8,
			"cs_dur": 3.0,
			"cam_style": "hide_station",
			"ok_feedback": "BERHASIL! Kalian menyelinap bersembunyi di dekat Stasiun Loko Tua!",
			"ok_sub": "Pak Darma: \"Sst... diam di balik dinding depo! Tahan napas sampai makhluk itu lewat!\"",
			"fail_feedback": "TERLAMBAT! Sosok Penunggu menyambar sebelum kalian sempat bersembunyi!",
			"fail_sub": "Sari: \"TIDAAK!\"",
			"fatal_on_fail": true,
		},
	]

	_build_winding_forest_map()
	_spawn_squad_runners()
	_spawn_angry_ghost()
	_spawn_track_obstacles()
	_setup_dust_pool()

	_chase_cam.current = true
	_chase_cam.fov = 62.0
	AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.5, 0.04)
	AudioManager.play_voice("res://assets/audio/voices/voice_ch4_chase_intro.ogg", 0.5)
	phase_changed.emit("intro", "Pak Darma: \"Lari, Bima! Terus ikutin rel lori di depan, jangan berhenti!\"")
	_update_transforms(0.016)
	_emit_runner_hud()


func stop_chase() -> void:
	active = false
	playable_phase = false
	_qte_active = false
	_active_qte_idx = -1
	_qte_cs_active = false
	_qte_cs_idx = -1
	_qte_cs_timer = 0.0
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
	_qte_events.clear()
	_dust_mmi = null
	_dust_mm = null
	_ghost_node = null
	_ghost_anim = null
	_ghost_current_anim = ""
	_ghost_attack_timer = 0.0
	_ghost_light = null
	_squad_light = null
	_bima_headlamp = null
	_bima_flashlight_anchor = null
	_bima_beam_mesh = null
	_ahead_track_light = null
	if _chase_root != null and is_instance_valid(_chase_root):
		_chase_root.queue_free()
	_chase_root = null


func move_lane(delta_lane: int) -> void:
	if not active or not playable_phase or _qte_cs_active or delta_lane == 0:
		return
	var next_lane: int = clampi(_current_lane + delta_lane, 0, 2)
	if next_lane != _current_lane:
		var old_lat: float = LANE_POSITIONS[_current_lane]
		_current_lane = next_lane
		_fov_boost = maxf(_fov_boost, 1.5)
		var bima_s: float = _track_s + BIMA_S_OFFSET
		var p_world: Vector3 = _track_to_world(bima_s, old_lat, 0.08)
		var right: Vector3 = _track_right(bima_s)
		var fwd: Vector3 = _track_forward(bima_s)
		for i: int in range(3):
			var puff_vel: Vector3 = right * (float(-delta_lane) * randf_range(1.2, 2.4)) + Vector3(0.0, randf_range(0.5, 1.2), 0.0) - fwd * randf_range(0.4, 1.4)
			_spawn_dust_puff(p_world + right * randf_range(-0.2, 0.2), puff_vel, randf_range(0.85, 1.2), randf_range(0.32, 0.48))
		AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -14.0, 0.10)
		_emit_runner_hud()
	else:
		_edge_bump = float(delta_lane) * 0.28


func do_jump() -> void:
	if not active or not playable_phase or _qte_cs_active:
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
	_spawn_ring_dust(_track_s + BIMA_S_OFFSET, _lane_x, 5, 1.05)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.5, 0.08)
	_emit_runner_hud()


func do_duck() -> void:
	if not active or not playable_phase or _qte_cs_active:
		return
	if _jump_timer > 0.05:
		_fast_fall = true
		return
	if _duck_timer > 0.12:
		return
	_duck_timer = DUCK_DURATION
	_fov_boost = maxf(_fov_boost, 1.8)
	_spawn_ring_dust(_track_s + BIMA_S_OFFSET, _lane_x, 4, 1.0)
	AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -13.0, 0.06)
	_emit_runner_hud()


func trigger_qte_tap() -> void:
	if not active or not _qte_active or _active_qte_idx < 0 or _active_qte_idx >= _qte_events.size():
		return
	var ev: Dictionary = _qte_events[_active_qte_idx]
	ev["done"] = true
	_qte_active = false
	_evaded_count += 1
	_ghost_target_dist = clampf(_ghost_target_dist + 1.15, GHOST_MIN_DIST, GHOST_MAX_DIST)
	_ghost_attack_timer = 0.0
	_set_ghost_anim("run", 1.40)
	_fov_boost = maxf(_fov_boost, 3.8)
	_cam_shake = maxf(_cam_shake, 0.32)
	GameManager.trigger_haptic(35)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -2.5, 0.08)
	qte_ended.emit(true, str(ev["ok_feedback"]))
	_start_qte_cutscene(_active_qte_idx, true)
	_active_qte_idx = -1


func _start_qte_cutscene(qte_idx: int, success: bool) -> void:
	if qte_idx < 0 or qte_idx >= _qte_events.size():
		return
	var ev: Dictionary = _qte_events[qte_idx]
	_qte_cs_active = true
	_qte_cs_idx = qte_idx
	_qte_cs_success = success
	_qte_cs_duration = float(ev.get("cs_dur", 2.4))
	_qte_cs_timer = _qte_cs_duration
	var style: String = str(ev.get("cam_style", "side_leap"))
	if success:
		if style == "side_leap":
			_jump_timer = JUMP_DURATION
			_duck_timer = 0.0
		elif style == "low_slide" or style == "hide_station":
			_duck_timer = _qte_cs_duration
			_jump_timer = 0.0
		elif style == "breach_push":
			_cam_shake = 0.55
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -3.0, 0.06)
	else:
		_cam_shake = 0.65
		_set_ghost_anim("attack", 1.35)
	var sub_txt: String = str(ev["ok_sub"]) if success else str(ev["fail_sub"])
	phase_changed.emit("qte_cutscene", sub_txt)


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
	if not active or GameManager.state != GameManager.GameState.PLAYING:
		return
	if event is InputEventJoypadButton:
		var jb_ch4: InputEventJoypadButton = event as InputEventJoypadButton
		if not jb_ch4.pressed:
			return
		GameManager.notify_gamepad_activity(true, jb_ch4.device)
		if jb_ch4.button_index == JOY_BUTTON_START:
			GameManager.set_paused(true)
			get_viewport().set_input_as_handled()
			return
		if not playable_phase or _qte_cs_active:
			return
		if jb_ch4.button_index == JOY_BUTTON_DPAD_LEFT or jb_ch4.button_index == JOY_BUTTON_LEFT_SHOULDER:
			move_lane(-1)
			get_viewport().set_input_as_handled()
		elif jb_ch4.button_index == JOY_BUTTON_DPAD_RIGHT or jb_ch4.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			move_lane(1)
			get_viewport().set_input_as_handled()
		elif jb_ch4.button_index == JOY_BUTTON_A or jb_ch4.button_index == JOY_BUTTON_DPAD_UP:
			if _qte_active:
				trigger_qte_tap()
			else:
				do_jump()
			get_viewport().set_input_as_handled()
		elif jb_ch4.button_index == JOY_BUTTON_B or jb_ch4.button_index == JOY_BUTTON_DPAD_DOWN:
			do_duck()
			get_viewport().set_input_as_handled()
		elif _qte_active and (jb_ch4.button_index == JOY_BUTTON_X or jb_ch4.button_index == JOY_BUTTON_Y):
			trigger_qte_tap()
			get_viewport().set_input_as_handled()
		return
	elif event is InputEventJoypadMotion:
		if not playable_phase or _qte_cs_active:
			return
		var jm_ch4: InputEventJoypadMotion = event as InputEventJoypadMotion
		var aval: float = jm_ch4.axis_value
		if jm_ch4.axis == JOY_AXIS_LEFT_X:
			if absf(aval) > 0.52 and _gp_stick_x_armed:
				GameManager.notify_gamepad_activity(true, jm_ch4.device)
				_gp_stick_x_armed = false
				move_lane(-1 if aval < 0.0 else 1)
				get_viewport().set_input_as_handled()
			elif absf(aval) < 0.24:
				_gp_stick_x_armed = true
		elif jm_ch4.axis == JOY_AXIS_LEFT_Y:
			if aval < -0.58 and _gp_stick_y_armed:
				GameManager.notify_gamepad_activity(true, jm_ch4.device)
				_gp_stick_y_armed = false
				if _qte_active:
					trigger_qte_tap()
				else:
					do_jump()
				get_viewport().set_input_as_handled()
			elif aval > 0.58 and _gp_stick_y_armed:
				GameManager.notify_gamepad_activity(true, jm_ch4.device)
				_gp_stick_y_armed = false
				do_duck()
				get_viewport().set_input_as_handled()
			elif absf(aval) < 0.24:
				_gp_stick_y_armed = true
		elif jm_ch4.axis == JOY_AXIS_TRIGGER_RIGHT:
			if aval > 0.55 and _gp_r2_armed:
				_gp_r2_armed = false
				if _qte_active:
					GameManager.notify_gamepad_activity(true, jm_ch4.device)
					trigger_qte_tap()
					get_viewport().set_input_as_handled()
			elif aval < 0.25:
				_gp_r2_armed = true
		return
	if not playable_phase or _qte_cs_active:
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
	if not active or not playable_phase or _qte_cs_active or GameManager.state != GameManager.GameState.PLAYING:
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
			phase_changed.emit("intro", "Pak Darma: \"Pimpin di depan, Bima! Ikuti jalur hutan ini sampai dekat Stasiun Loko!\"")

	# Transisi Fase 1 (Cinematic Pembuka) -> Fase 2 (Playable Forest Runner)
	if not playable_phase and _elapsed >= INTRO_DURATION:
		playable_phase = true
		_ghost_target_dist = 4.9
		_ghost_attack_timer = 0.0
		_set_ghost_anim("run", 1.40)
		AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -3.5, 0.05)
		phase_changed.emit("playable", "Pimpin pelarian menembus hutan berkelok! Hindari rintangan & bersiap QTE!")
		_emit_runner_hud()

	# Progres Mini-Cutscene pasca-QTE
	if _qte_cs_active:
		_qte_cs_timer -= delta
		if _qte_cs_timer <= 0.0:
			var finished_idx: int = _qte_cs_idx
			_qte_cs_active = false
			_qte_cs_idx = -1
			_set_ghost_anim("run", 1.40)
			# Jika ini QTE klimaks terakhir (bersembunyi di dekat Stasiun Loko) -> langsung tamatkan chase!
			if finished_idx == _qte_events.size() - 1 and _qte_cs_success:
				var total_obs_end: int = get_total_challenges()
				var ev_ok_end: int = _evaded_count
				stop_chase()
				GameManager.reset_segment_fail("ch4_chase")
				chase_finished.emit(ev_ok_end, total_obs_end)
				return
			phase_changed.emit("playable", "Terus lari! Ikuti kelokan hutan menuju Stasiun Loko Tua!")
			_emit_runner_hud()

	var base_spd: float = 5.1 * GameManager.get_enemy_speed_multiplier("ch4_chase")
	var run_speed: float = 3.1
	if playable_phase:
		if _qte_cs_active:
			var is_hide_cs: bool = (_qte_cs_idx == _qte_events.size() - 1 and _qte_cs_success)
			run_speed = 2.6 if is_hide_cs else 4.2
		elif _qte_active:
			run_speed = base_spd * 0.20
		else:
			run_speed = base_spd
	_track_s += run_speed * delta

	if _ghost_attack_timer > 0.0:
		_ghost_attack_timer = maxf(0.0, _ghost_attack_timer - delta)
		if _ghost_attack_timer <= 0.0 and playable_phase and not _qte_active and not _qte_cs_active:
			_set_ghost_anim("run", 1.40)

	var bima_s: float = _track_s + BIMA_S_OFFSET

	# Cek 24 rintangan alami hutan pada posisi s aktual Bima
	if playable_phase and not _qte_cs_active:
		for obs: Dictionary in _obstacles:
			if bool(obs["checked"]):
				continue
			var os: float = float(obs["s"])
			if bima_s >= os - 0.42:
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
					_ghost_target_dist = clampf(_ghost_target_dist + 0.32, GHOST_MIN_DIST, GHOST_MAX_DIST)
					if _ghost_attack_timer <= 0.0:
						_set_ghost_anim("run", 1.40)
					qte_ended.emit(true, "Lolos: %s" % str(obs["name"]))
				else:
					_hit_count += 1
					_ghost_target_dist = maxf(GHOST_MIN_DIST, _ghost_target_dist - 1.05)
					_cam_shake = 0.72
					_ghost_attack_timer = 0.95
					_set_ghost_anim("attack", 1.35)
					var dmg_mult: float = maxf(1.0, GameManager.get_difficulty_damage_multiplier())
					var safe_dmg: float = minf(12.0, maxf(0.0, (GameManager.health - 1.0) / dmg_mult))
					if safe_dmg >= 1.0:
						GameManager.apply_damage(safe_dmg, "Menabrak %s di hutan berkabut" % str(obs["name"]))
					else:
						GameManager.horror_pulse.emit(0.75)
					AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.0, 0.05)
					qte_ended.emit(false, "TERTABRAK %s! Sosok itu makin dekat (%d/%d)!" % [str(obs["name"]), _hit_count, MAX_HITS_BEFORE_FAIL])
					if _hit_count >= MAX_HITS_BEFORE_FAIL:
						_trigger_chase_failure("Sari tersusul saat kalian terpeleset rintangan di dalam hutan berkabut.")
						return
				_emit_runner_hud()

		# Cek pemicu 5 QTE sepanjang hutan
		if not _qte_active:
			for qi: int in range(_qte_events.size()):
				var ev: Dictionary = _qte_events[qi]
				if bool(ev["done"]):
					continue
				if bima_s >= float(ev["s"]):
					_qte_active = true
					_active_qte_idx = qi
					var q_dur: float = maxf(1.6, float(ev["duration"]) + GameManager.get_qte_bonus_seconds("ch4_chase"))
					_qte_timer = q_dur
					_set_ghost_anim("attack_2" if qi == _qte_events.size() - 1 else "scream", 1.28)
					AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -1.8, 0.04)
					GameManager.trigger_haptic(28)
					qte_requested.emit(str(ev["prompt"]), ev["pos"] as Vector2, q_dur)
					_emit_runner_hud()
					break

	if _qte_active and _active_qte_idx >= 0 and _active_qte_idx < _qte_events.size():
		_qte_timer -= delta
		if _qte_timer <= 0.0:
			var failed_idx: int = _active_qte_idx
			var ev_f: Dictionary = _qte_events[failed_idx]
			ev_f["done"] = true
			_qte_active = false
			_active_qte_idx = -1
			_hit_count += 1
			_cam_shake = 0.80
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -1.5, 0.04)
			qte_ended.emit(false, str(ev_f["fail_feedback"]))
			if bool(ev_f.get("fatal_on_fail", false)) or _hit_count >= MAX_HITS_BEFORE_FAIL:
				_trigger_chase_failure("Gagal menyelesaikan QTE tepat waktu — Sari tertangkap oleh Sosok Penunggu di hutan!")
				return
			_ghost_target_dist = maxf(GHOST_MIN_DIST, _ghost_target_dist - 1.15)
			_start_qte_cutscene(failed_idx, false)
			_emit_runner_hud()

	var is_hide_cs_now: bool = (_qte_cs_active and _qte_cs_idx == _qte_events.size() - 1 and _qte_cs_success)
	var target_x: float = -3.0 if is_hide_cs_now else LANE_POSITIONS[_current_lane]
	_lane_x = lerpf(_lane_x, target_x, clampf(delta * (5.2 if is_hide_cs_now else 14.5), 0.0, 1.0))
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
			_spawn_ring_dust(bima_s, _lane_x, 7 if _fast_fall else 4, 1.35 if _fast_fall else 0.95)
			if _fast_fall:
				_fast_fall = false
				_cam_shake = maxf(_cam_shake, 0.22)
				_duck_timer = DUCK_DURATION
				_fov_boost = maxf(_fov_boost, 1.8)
				AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -12.0, 0.05)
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

	if playable_phase and not _qte_cs_active:
		_hud_emit_accum += delta
		if _hud_emit_accum >= 0.08:
			_hud_emit_accum = 0.0
			_emit_runner_hud()

	if _track_s >= TRACK_END_S:
		var total_obs: int = get_total_challenges()
		var ev_ok: int = _evaded_count
		stop_chase()
		GameManager.reset_segment_fail("ch4_chase")
		chase_finished.emit(ev_ok, total_obs)


func _get_next_obstacle() -> Dictionary:
	var bima_s: float = _track_s + BIMA_S_OFFSET
	for obs: Dictionary in _obstacles:
		if not bool(obs["checked"]) and float(obs["s"]) > bima_s - 0.5:
			return obs
	return {}


func _emit_runner_hud() -> void:
	if not active:
		return
	var progress: float = clampf((_track_s - TRACK_START_S) / (TRACK_END_S - TRACK_START_S), 0.0, 1.0)
	var safe_lanes: Array[int] = [0, 1, 2]
	var hint: String = "LARI MENEMBUS HUTAN MENUJU STASIUN LOKO"
	var bima_s: float = _track_s + BIMA_S_OFFSET
	var next_obs: Dictionary = _get_next_obstacle()

	if _qte_active:
		hint = "TAP TOMBOL QTE / SPACE SEKARANG!"
	elif not next_obs.is_empty():
		var dist: float = float(next_obs["s"]) - bima_s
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
	elif bima_s < 436.0:
		hint = "PINGGIRAN STASIUN LOKO DI DEPAN — BERSIAP SEMBUNYI!"

	runner_hud_updated.emit(_current_lane, progress, safe_lanes, hint)


func _build_winding_forest_map() -> void:
	# 1. Pita tanah hutan berkelok-kelok (1 ArrayMesh = 1 draw call untuk 510m!)
	var ground_mat: StandardMaterial3D = WorldBuilder._triplanar_mat(
		"res://assets/textures/forest_ground.png", Color(0.24, 0.22, 0.18), 0.98, 0.25
	)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_w: float = 11.5
	var step_s: float = 4.0
	var s_min: float = -20.0
	var s_max: float = 492.0
	var steps: int = int((s_max - s_min) / step_s)
	for i: int in range(steps):
		var s0: float = s_min + float(i) * step_s
		var s1: float = s0 + step_s
		var p0l: Vector3 = _track_to_world(s0, -half_w, 0.0)
		var p0r: Vector3 = _track_to_world(s0, half_w, 0.0)
		var p1l: Vector3 = _track_to_world(s1, -half_w, 0.0)
		var p1r: Vector3 = _track_to_world(s1, half_w, 0.0)

		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.0, s0 * 0.15))
		st.add_vertex(p0l)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(2.0, s0 * 0.15))
		st.add_vertex(p0r)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(2.0, s1 * 0.15))
		st.add_vertex(p1r)

		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.0, s0 * 0.15))
		st.add_vertex(p0l)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(2.0, s1 * 0.15))
		st.add_vertex(p1r)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.0, s1 * 0.15))
		st.add_vertex(p1l)

	var ground_mesh: ArrayMesh = st.commit()
	var ground_mi: MeshInstance3D = MeshInstance3D.new()
	ground_mi.name = "ChaseForestGround"
	ground_mi.mesh = ground_mesh
	ground_mi.material_override = ground_mat
	ground_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chase_root.add_child(ground_mi)

	# 2. Koridor Pohon Hutan Kiri-Kanan memakai arketipe pohon realistis CosmoTreeGen Chapter 1 (hemat draw call Android!)
	var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat(
		"res://assets/textures/tree_bark.png", Color(0.24, 0.20, 0.16), 0.96, 0.45
	)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 404123

	var tree_bundle: Dictionary = {}
	var fs_node: Node = get_parent().get_node_or_null("ForestSpawner") if get_parent() != null else null
	if fs_node != null and fs_node.has_method("get_tree_archetype_bundle"):
		tree_bundle = fs_node.call("get_tree_archetype_bundle") as Dictionary

	var b_trunks: Array = tree_bundle.get("trunk_meshes", []) as Array
	var b_canopies: Array = tree_bundle.get("canopy_meshes", []) as Array
	var b_trunk_mat: Material = tree_bundle.get("trunk_mat", bark_mat) as Material
	var b_canopy_mats: Array = tree_bundle.get("canopy_mats", []) as Array

	if b_trunks.size() >= 5 and b_canopies.size() >= 5:
		var arch_count: int = mini(b_trunks.size(), b_canopies.size())
		# Bagi koridor 464m menjadi 5 segmen MultiMesh tanpa visibility_range_end agar seluruh pohon
		# sudah tergenerate penuh dari awal dan frustum culling GPU bekerja mulus tanpa pop-in!
		var chunk_count: int = 5
		var tree_s_min: float = -16.0
		var tree_s_max: float = 456.0
		var chunk_span: float = (tree_s_max - tree_s_min) / float(chunk_count)
		var chunk_arch_xforms: Array = []
		for _ci: int in range(chunk_count):
			var per_arch: Array = []
			for _ai: int in range(arch_count):
				per_arch.append([])
			chunk_arch_xforms.append(per_arch)
		var ts: float = tree_s_min
		while ts <= tree_s_max:
			var c_idx: int = clampi(int((ts - tree_s_min) / chunk_span), 0, chunk_count - 1)
			var c_bucket: Array = chunk_arch_xforms[c_idx] as Array
			for side: float in [-1.0, 1.0]:
				# Baris tepi dekat & baris lapisan dalam agar koridor rimba terasa lebat seperti Chapter 1
				for layer: int in range(2):
					var lat: float = side * (rng.randf_range(5.6, 8.2) if layer == 0 else rng.randf_range(9.2, 15.0))
					var s_jit: float = ts + rng.randf_range(-1.8, 1.8)
					var sc_u: float = rng.randf_range(0.84, 1.22)
					var base_p: Vector3 = _track_to_world(s_jit, lat, -0.18)
					var tilt_x: float = rng.randf_range(-0.04, 0.04)
					var tilt_z: float = rng.randf_range(-0.04, 0.04)
					var t_basis: Basis = Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).rotated(Vector3.RIGHT, tilt_x).rotated(Vector3.FORWARD, tilt_z).scaled(Vector3(sc_u, sc_u * rng.randf_range(0.92, 1.12), sc_u))
					var pick_r: float = rng.randf()
					var a_pick: int = 0
					if pick_r < 0.24:
						a_pick = 0
					elif pick_r < 0.50:
						a_pick = 1
					elif pick_r < 0.70:
						a_pick = 2
					elif pick_r < 0.84:
						a_pick = 3
					elif pick_r < 0.95:
						a_pick = 4
					else:
						a_pick = mini(5, arch_count - 1)
					(c_bucket[a_pick] as Array).append(Transform3D(t_basis, base_p))
			ts += 6.8
		for ci: int in range(chunk_count):
			var per_a: Array = chunk_arch_xforms[ci] as Array
			for a_idx: int in range(arch_count):
				var xlist: Array = per_a[a_idx] as Array
				if xlist.is_empty():
					continue
				if b_trunks[a_idx] != null:
					var t_mm: MultiMesh = MultiMesh.new()
					t_mm.transform_format = MultiMesh.TRANSFORM_3D
					t_mm.mesh = b_trunks[a_idx] as Mesh
					t_mm.instance_count = xlist.size()
					for xi: int in range(xlist.size()):
						t_mm.set_instance_transform(xi, xlist[xi] as Transform3D)
					var t_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
					t_mmi.name = "ChaseCosmoTrunks_c%d_a%d" % [ci, a_idx]
					t_mmi.multimesh = t_mm
					t_mmi.material_override = b_trunk_mat
					t_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					_chase_root.add_child(t_mmi)
				if b_canopies[a_idx] != null and a_idx < b_canopy_mats.size() and b_canopy_mats[a_idx] != null:
					var c_mm: MultiMesh = MultiMesh.new()
					c_mm.transform_format = MultiMesh.TRANSFORM_3D
					c_mm.mesh = b_canopies[a_idx] as Mesh
					c_mm.instance_count = xlist.size()
					for xi: int in range(xlist.size()):
						c_mm.set_instance_transform(xi, xlist[xi] as Transform3D)
					var c_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
					c_mmi.name = "ChaseCosmoCanopy_c%d_a%d" % [ci, a_idx]
					c_mmi.multimesh = c_mm
					c_mmi.material_override = b_canopy_mats[a_idx] as Material
					c_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					_chase_root.add_child(c_mmi)
	else:
		var canopy_mat: StandardMaterial3D = StandardMaterial3D.new()
		canopy_mat.albedo_color = Color(0.11, 0.17, 0.12)
		canopy_mat.roughness = 0.96
		var tree_transforms: Array[Transform3D] = []
		var canopy_transforms: Array[Transform3D] = []
		var ts_fb: float = -12.0
		while ts_fb <= 448.0:
			for side: float in [-1.0, 1.0]:
				for layer: int in range(2):
					var lat: float = side * (rng.randf_range(5.4, 7.6) if layer == 0 else rng.randf_range(8.5, 13.5))
					var s_jit: float = ts_fb + rng.randf_range(-1.6, 1.6)
					var h: float = rng.randf_range(7.5, 13.0)
					var r_sc: float = rng.randf_range(0.85, 1.45)
					var base_p: Vector3 = _track_to_world(s_jit, lat, 0.0)
					var t_basis: Basis = Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(r_sc, h / 10.0, r_sc))
					tree_transforms.append(Transform3D(t_basis, base_p + Vector3(0.0, h * 0.5, 0.0)))
					var c_sc: float = rng.randf_range(2.2, 3.6)
					canopy_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(c_sc, c_sc * 0.72, c_sc)), base_p + Vector3(0.0, h * 0.88, 0.0)))
			ts_fb += 7.2
		var trunk_cyl: CylinderMesh = CylinderMesh.new()
		trunk_cyl.top_radius = 0.24
		trunk_cyl.bottom_radius = 0.46
		trunk_cyl.height = 10.0
		trunk_cyl.radial_segments = 6
		var trunk_mm: MultiMesh = MultiMesh.new()
		trunk_mm.transform_format = MultiMesh.TRANSFORM_3D
		trunk_mm.mesh = trunk_cyl
		trunk_mm.instance_count = tree_transforms.size()
		for idx: int in range(tree_transforms.size()):
			trunk_mm.set_instance_transform(idx, tree_transforms[idx])
		var trunk_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		trunk_mmi.name = "ChaseForestTrunksMM"
		trunk_mmi.multimesh = trunk_mm
		trunk_mmi.material_override = bark_mat
		trunk_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_chase_root.add_child(trunk_mmi)
		var can_sp: SphereMesh = SphereMesh.new()
		can_sp.radius = 1.0
		can_sp.height = 1.8
		can_sp.radial_segments = 6
		can_sp.rings = 4
		var can_mm: MultiMesh = MultiMesh.new()
		can_mm.transform_format = MultiMesh.TRANSFORM_3D
		can_mm.mesh = can_sp
		can_mm.instance_count = canopy_transforms.size()
		for idx: int in range(canopy_transforms.size()):
			can_mm.set_instance_transform(idx, canopy_transforms[idx])
		var can_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		can_mmi.name = "ChaseForestCanopyMM"
		can_mmi.multimesh = can_mm
		can_mmi.material_override = canopy_mat
		can_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_chase_root.add_child(can_mmi)

	# 3. Landmark Ujung Jalur: Pagar Kayu & Dinding Persembunyian Depo Stasiun Loko Tua (s = 444..472)
	var wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/weathered_wall.png", Color(0.54, 0.50, 0.44), 0.94
	)
	var end_holder: Node3D = Node3D.new()
	end_holder.name = "ChaseStationHideoutLandmark"
	end_holder.position = _track_to_world(442.0, 0.0, 0.0)
	end_holder.rotation.y = _track_yaw_light(442.0)
	_chase_root.add_child(end_holder)

	# Dinding samping Depo Loko Tua (tempat rombongan menyelinap sembunyi di akhir)
	ChapterHelpers.spawn_box(end_holder, "DepotHideWall", Vector3(-6.2, 2.4, -2.0), Vector3(4.5, 4.8, 12.0), wall_mat, false)
	ChapterHelpers.spawn_box(end_holder, "DepotRoofTrim", Vector3(-6.2, 4.95, -2.0), Vector3(5.2, 0.35, 12.8), bark_mat, false)
	ChapterHelpers.spawn_box(end_holder, "StationFenceRight", Vector3(5.6, 1.1, -1.0), Vector3(0.35, 2.2, 11.0), bark_mat, false)
	if not WorldBuilder._try_spawn_glb(end_holder, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-3.3, 0.0, 1.5), Vector3(1.45, 1.45, 1.45), 0.22):
		ChapterHelpers.spawn_box(end_holder, "HideoutCoverCrate", Vector3(-3.3, 0.75, 1.5), Vector3(1.5, 1.5, 2.2), bark_mat, false)
	WorldBuilder._try_spawn_glb(end_holder, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-3.2, 0.0, -0.6), Vector3(1.10, 1.10, 1.10), 0.65)
	WorldBuilder._try_spawn_glb(end_holder, "res://assets/models/props_ch4/ch4_railway_signal_post.glb", Vector3(4.5, 0.0, 2.2), Vector3(1.05, 1.05, 1.05), -0.35)
	WorldBuilder._try_spawn_glb(end_holder, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-3.6, 3.82, 2.5), Vector3(1.30, 1.30, 1.30), 0.0)
	if ResourceLoader.exists("res://assets/textures/ch4_station_sign.png"):
		var cs_mat: StandardMaterial3D = StandardMaterial3D.new()
		cs_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_station_sign.png") as Texture2D
		cs_mat.roughness = 0.84
		WorldBuilder._spawn_textured_quad(end_holder, "ChaseDepotSignFace", Vector3(-3.92, 3.55, -1.5), Vector2(4.2, 1.05), 90.0, cs_mat)

	# 4. Detailing Koridor Pelarian (tiang telegraf rel 1966 via MultiMesh + penanda suasana di tepi jalur)
	var pole_xforms: Array[Transform3D] = []
	var ps: float = 8.0
	while ps <= 430.0:
		var side_p: float = -1.0 if (int(ps / 22.0) % 2 == 0) else 1.0
		var pp: Vector3 = _track_to_world(ps, side_p * 5.05, 0.0)
		var pyaw: float = _track_yaw_light(ps)
		pole_xforms.append(Transform3D(Basis(Vector3.UP, pyaw), pp + Vector3(0.0, 2.1, 0.0)))
		ps += 24.0
	var pole_cyl: CylinderMesh = CylinderMesh.new()
	pole_cyl.top_radius = 0.075
	pole_cyl.bottom_radius = 0.115
	pole_cyl.height = 4.2
	pole_cyl.radial_segments = 6
	var pole_mm: MultiMesh = MultiMesh.new()
	pole_mm.transform_format = MultiMesh.TRANSFORM_3D
	pole_mm.mesh = pole_cyl
	pole_mm.instance_count = pole_xforms.size()
	for pi: int in range(pole_xforms.size()):
		pole_mm.set_instance_transform(pi, pole_xforms[pi])
	var pole_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	pole_mmi.name = "ChaseTelegraphPolesMM"
	pole_mmi.multimesh = pole_mm
	pole_mmi.material_override = bark_mat
	pole_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chase_root.add_child(pole_mmi)

	# Prop naratif bergantian di bahu koridor pelarian (transisi Dukuh Sela -> Rel Loko 1966)
	var prop_s_list: Array[float] = [34.0, 86.0, 140.0, 196.0, 254.0, 312.0, 368.0, 412.0]
	for idx_p: int in range(prop_s_list.size()):
		var sp_val: float = prop_s_list[idx_p]
		var s_side: float = -1.0 if (idx_p % 2 == 0) else 1.0
		var wp: Vector3 = _track_to_world(sp_val, s_side * 4.55, 0.0)
		var wyaw: float = _track_yaw_light(sp_val) + s_side * 0.45
		if idx_p < 2:
			WorldBuilder._try_spawn_glb(_chase_root, "res://assets/models/props_ch1/ch1_twig_totem.glb", wp, Vector3(1.25, 1.25, 1.25), wyaw)
		elif idx_p < 4:
			WorldBuilder._try_spawn_glb(_chase_root, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", wp, Vector3(1.12, 1.12, 1.12), wyaw)
		elif idx_p < 6:
			WorldBuilder._try_spawn_glb(_chase_root, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", wp, Vector3(1.08, 1.08, 1.08), wyaw)
		else:
			WorldBuilder._try_spawn_glb(_chase_root, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", wp, Vector3(1.08, 1.08, 1.08), wyaw)

	var station_lamp: OmniLight3D = OmniLight3D.new()
	station_lamp.name = "ChaseStationBeaconLight"
	station_lamp.position = Vector3(-3.6, 4.1, 2.5)
	station_lamp.light_color = Color(1.0, 0.78, 0.42)
	station_lamp.light_energy = 2.6
	station_lamp.omni_range = 28.0
	station_lamp.shadow_enabled = false
	end_holder.add_child(station_lamp)


func _spawn_squad_runners() -> void:
	var specs: Array[Dictionary] = [
		{
			"name": "ChaseBima", "path": "res://assets/models/standing_man_cutscene.glb",
			"anim": "running", "speed": 1.25, "lat": 0.0, "ds": BIMA_S_OFFSET, "is_bima": true
		},
		{
			"name": "ChasePakDarma", "path": "res://assets/models/npcs/npc_pak_darma.glb",
			"anim": "walking", "speed": 2.25, "lat": -1.35, "ds": -0.55, "is_bima": false
		},
		{
			"name": "ChaseSari", "path": "res://assets/models/npcs/npc_sari.glb",
			"anim": "walking", "speed": 2.30, "lat": 1.35, "ds": -0.45, "is_bima": false
		},
		{
			"name": "ChaseJaka", "path": "res://assets/models/npcs/npc_jaka.glb",
			"anim": "walking", "speed": 2.15, "lat": -0.45, "ds": -1.55, "is_bima": false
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
		_chase_root.add_child(actor)
		if bool(sp["is_bima"]):
			EquipmentRig.apply_bima_skin_tone(actor)
			_attach_chase_flashlight_to_bima(actor)
		var ap: AnimationPlayer = WorldBuilder._find_animation_player(actor)
		var anim_name: String = str(sp["anim"])
		var base_spd: float = float(sp["speed"])
		if ap != null:
			WorldBuilder.play_npc_animation(ap, anim_name)
			ap.speed_scale = base_spd
		_runners.append({
			"node": actor,
			"lat": float(sp["lat"]),
			"ds": float(sp["ds"]),
			"phase": randf_range(0.0, TAU),
			"is_bima": bool(sp["is_bima"]),
			"follow_lat": float(sp["lat"]),
			"anim_player": ap,
			"base_speed": base_spd,
			"current_anim": anim_name,
			"jump_delay_y": 0.0,
		})

	_squad_light = OmniLight3D.new()
	_squad_light.name = "Ch4SquadMoonKeyLight"
	_squad_light.light_color = Color(0.82, 0.88, 0.96)
	_squad_light.light_energy = 2.45
	_squad_light.omni_range = 28.0
	_squad_light.shadow_enabled = false
	_chase_root.add_child(_squad_light)

	_bima_headlamp = SpotLight3D.new()
	_bima_headlamp.name = "Ch4BimaRunnerFlashlight"
	_bima_headlamp.light_color = Color(1.0, 0.97, 0.88)
	_bima_headlamp.light_energy = 9.5
	_bima_headlamp.spot_range = 62.0
	_bima_headlamp.spot_angle = 48.0
	_bima_headlamp.spot_attenuation = 0.65
	_bima_headlamp.shadow_enabled = false
	_chase_root.add_child(_bima_headlamp)

	var beam_cone: CylinderMesh = CylinderMesh.new()
	beam_cone.top_radius = 0.04
	beam_cone.bottom_radius = 1.65
	beam_cone.height = 7.5
	beam_cone.radial_segments = 10
	beam_cone.cap_top = false
	beam_cone.cap_bottom = false
	var beam_mat: StandardMaterial3D = StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.albedo_color = Color(1.0, 0.96, 0.85, 0.055)
	beam_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_bima_beam_mesh = MeshInstance3D.new()
	_bima_beam_mesh.name = "Ch4BimaFlashlightBeamCone"
	_bima_beam_mesh.mesh = beam_cone
	_bima_beam_mesh.material_override = beam_mat
	_bima_beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bima_beam_mesh.position = Vector3(0.0, 0.0, -3.75)
	_bima_beam_mesh.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_bima_headlamp.add_child(_bima_beam_mesh)

	_ahead_track_light = OmniLight3D.new()
	_ahead_track_light.name = "Ch4AheadObstacleFillLight"
	_ahead_track_light.light_color = Color(0.88, 0.92, 0.98)
	_ahead_track_light.light_energy = 3.25
	_ahead_track_light.omni_range = 36.0
	_ahead_track_light.shadow_enabled = false
	_chase_root.add_child(_ahead_track_light)


func _find_first_skeleton(root_node: Node) -> Skeleton3D:
	if root_node is Skeleton3D:
		return root_node as Skeleton3D
	for ch: Node in root_node.get_children():
		var found: Skeleton3D = _find_first_skeleton(ch)
		if found != null:
			return found
	return null


func _attach_chase_flashlight_to_bima(actor: Node3D) -> void:
	var skel: Skeleton3D = _find_first_skeleton(actor)
	var holder: Node3D = null
	if skel != null:
		var hand_idx: int = -1
		var exact_names: Array[String] = [
			"mixamorig:RightHand_035", "mixamorig_RightHand_035",
			"mixamorig:RightHand", "mixamorig_RightHand",
			"RightHand", "Hand.R", "hand_r", "R_Hand"
		]
		for cand: String in exact_names:
			var bi: int = skel.find_bone(cand)
			if bi >= 0:
				hand_idx = bi
				break
		if hand_idx < 0:
			for bi2: int in range(skel.get_bone_count()):
				var bn: String = skel.get_bone_name(bi2).to_lower()
				if "righthand" in bn or "hand_r" in bn or "hand.r" in bn:
					hand_idx = bi2
					break
		if hand_idx >= 0:
			var ba: BoneAttachment3D = BoneAttachment3D.new()
			ba.name = "ChaseBimaRightHandAttachment"
			ba.bone_idx = hand_idx
			skel.add_child(ba)
			holder = ba
	if holder == null:
		holder = Node3D.new()
		holder.name = "ChaseBimaHandFallback"
		holder.position = Vector3(0.30, 1.15, 0.25)
		actor.add_child(holder)

	var socket: Node3D = Node3D.new()
	socket.name = "ChaseBimaFlashlightSocket"
	if holder is BoneAttachment3D:
		socket.position = Vector3(0.032, 0.084, 0.054)
		socket.rotation_degrees = Vector3(-54.6, 83.2, 0.0)
		socket.scale = Vector3(0.00285, 0.00285, 0.00285)
	holder.add_child(socket)
	_bima_flashlight_anchor = socket

	var fl_path: String = "res://assets/models/equipment/flashlight.glb"
	if ResourceLoader.exists(fl_path):
		var fl_packed: PackedScene = ResourceLoader.load(fl_path) as PackedScene
		if fl_packed != null:
			var fl_inst: Node3D = fl_packed.instantiate() as Node3D
			if fl_inst != null:
				fl_inst.name = "ChaseFlashlightModel"
				socket.add_child(fl_inst)

	var lens_mi: MeshInstance3D = MeshInstance3D.new()
	lens_mi.name = "ChaseFlashlightLensGlow"
	var lens_cyl: CylinderMesh = CylinderMesh.new()
	lens_cyl.top_radius = 0.024
	lens_cyl.bottom_radius = 0.024
	lens_cyl.height = 0.006
	lens_cyl.radial_segments = 10
	lens_mi.mesh = lens_cyl
	var lens_mat: StandardMaterial3D = StandardMaterial3D.new()
	lens_mat.albedo_color = Color(1.0, 0.97, 0.86)
	lens_mat.emission_enabled = true
	lens_mat.emission = Color(1.0, 0.95, 0.82)
	lens_mat.emission_energy_multiplier = 3.2
	lens_mi.material_override = lens_mat
	lens_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if holder is BoneAttachment3D:
		lens_mi.position = Vector3(0.032, 0.14, 0.12)
		lens_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		holder.add_child(lens_mi)
	else:
		lens_mi.position = Vector3(0.0, 0.0, 0.14)
		lens_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		socket.add_child(lens_mi)


func _spawn_angry_ghost() -> void:
	var gs0: float = TRACK_START_S - _ghost_dist
	var pos0: Vector3 = _track_to_world(gs0, 0.0, 0.0)
	var monster_res: Dictionary = WorldBuilder.spawn_creepy_monster(
		_chase_root,
		"Ch4CreepyMonsterPursuer",
		pos0,
		_track_yaw_actor(gs0),
		"scream",
		1.28
	)
	_ghost_node = monster_res.get("node", null) as Node3D
	_ghost_anim = monster_res.get("anim", null) as AnimationPlayer
	_ghost_current_anim = "scream"
	if _ghost_anim != null and is_instance_valid(_ghost_anim):
		_ghost_anim.speed_scale = 1.15

	if _ghost_node != null:
		_ghost_light = OmniLight3D.new()
		_ghost_light.position = Vector3(0.0, 2.25, -0.85)
		_ghost_light.light_color = Color(0.85, 0.24, 0.16)
		_ghost_light.light_energy = 1.90
		_ghost_light.omni_range = 11.0
		_ghost_light.shadow_enabled = false
		_ghost_node.add_child(_ghost_light)


func _spawn_fallen_tree_obstacle(os: float, center_lat: float, width_span: float, bark_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsFallenTree_%d" % int(os)
	holder.position = _track_to_world(os, center_lat, 0.0)
	holder.rotation.y = _track_yaw_light(os)
	_chase_root.add_child(holder)

	var trunk: MeshInstance3D = MeshInstance3D.new()
	var c1: CylinderMesh = CylinderMesh.new()
	c1.top_radius = 0.36
	c1.bottom_radius = 0.56
	c1.height = width_span
	c1.radial_segments = 8
	trunk.mesh = c1
	trunk.position = Vector3(0.0, 0.54, 0.0)
	trunk.rotation_degrees = Vector3(0.0, 6.0, 90.0)
	trunk.material_override = bark_mat
	holder.add_child(trunk)

	var stump: MeshInstance3D = MeshInstance3D.new()
	var sp: SphereMesh = SphereMesh.new()
	sp.radius = 0.62
	sp.height = 1.10
	sp.radial_segments = 7
	sp.rings = 4
	stump.mesh = sp
	stump.position = Vector3(width_span * 0.34, 0.55, 0.10)
	stump.material_override = moss_mat
	holder.add_child(stump)


func _spawn_rockfall_obstacle(os: float, lane_lat: float, stone_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsRockfall_%d_%d" % [int(lane_lat * 10.0), int(os)]
	holder.position = _track_to_world(os, lane_lat, 0.0)
	holder.rotation.y = _track_yaw_light(os)
	_chase_root.add_child(holder)

	var offsets: Array[Vector3] = [
		Vector3(0.0, 0.85, 0.0),
		Vector3(-0.58, 0.50, 0.45),
		Vector3(0.55, 0.46, -0.40),
	]
	var radii: Array[float] = [0.92, 0.62, 0.58]
	for i: int in range(offsets.size()):
		var rk: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = radii[i]
		sm.height = radii[i] * 1.65
		sm.radial_segments = 6
		sm.rings = 4
		rk.mesh = sm
		rk.position = offsets[i]
		rk.scale = Vector3(1.12, 0.86, 1.05)
		rk.material_override = stone_mat if (i % 2 == 0) else moss_mat
		holder.add_child(rk)


func _spawn_low_log_jump(os: float, bark_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsLowLog_%d" % int(os)
	holder.position = _track_to_world(os, 0.0, 0.0)
	holder.rotation.y = _track_yaw_light(os)
	_chase_root.add_child(holder)

	var log_mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.30
	cm.bottom_radius = 0.36
	cm.height = 7.6
	cm.radial_segments = 8
	log_mi.mesh = cm
	log_mi.position = Vector3(0.0, 0.42, 0.0)
	log_mi.rotation_degrees = Vector3(0.0, 2.0, 90.0)
	log_mi.material_override = bark_mat
	holder.add_child(log_mi)

	for sx: float in [-3.4, 3.4]:
		var st: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.42
		sm.height = 0.72
		sm.radial_segments = 6
		sm.rings = 4
		st.mesh = sm
		st.position = Vector3(sx, 0.38, 0.0)
		st.material_override = moss_mat
		holder.add_child(st)


func _spawn_timber_arch_duck(os: float, bark_mat: StandardMaterial3D, moss_mat: StandardMaterial3D) -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "ObsBranchArch_%d" % int(os)
	holder.position = _track_to_world(os, 0.0, 0.0)
	holder.rotation.y = _track_yaw_light(os)
	_chase_root.add_child(holder)

	for sx: float in [-3.65, 3.65]:
		var post: MeshInstance3D = MeshInstance3D.new()
		var pc: CylinderMesh = CylinderMesh.new()
		pc.top_radius = 0.22
		pc.bottom_radius = 0.28
		pc.height = 3.1
		pc.radial_segments = 7
		post.mesh = pc
		post.position = Vector3(sx, 1.55, 0.0)
		post.material_override = bark_mat
		holder.add_child(post)

	var beam: MeshInstance3D = MeshInstance3D.new()
	var bc: CylinderMesh = CylinderMesh.new()
	bc.top_radius = 0.34
	bc.bottom_radius = 0.38
	bc.height = 7.8
	bc.radial_segments = 8
	beam.mesh = bc
	beam.position = Vector3(0.0, 1.92, 0.0)
	beam.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	beam.material_override = bark_mat
	holder.add_child(beam)

	for vx: float in [-2.2, 0.0, 2.2]:
		var vine: MeshInstance3D = MeshInstance3D.new()
		var vc: CylinderMesh = CylinderMesh.new()
		vc.top_radius = 0.06
		vc.bottom_radius = 0.03
		vc.height = 0.52
		vc.radial_segments = 5
		vine.mesh = vc
		vine.position = Vector3(vx, 1.52, 0.14)
		vine.material_override = moss_mat
		holder.add_child(vine)


func _spawn_track_obstacles() -> void:
	var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.40, 0.32, 0.24), 0.94, 0.45)
	var moss_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.24, 0.30, 0.22), 0.96, 0.55)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/weathered_wall.png", Color(0.76, 0.78, 0.78), 0.94)

	for obs: Dictionary in _obstacles:
		var os: float = float(obs["s"])
		var otype: String = str(obs["type"])
		var style: String = str(obs.get("style", "fallen_tree"))
		if otype == "jump":
			_spawn_low_log_jump(os, bark_mat, moss_mat)
		elif otype == "duck":
			_spawn_timber_arch_duck(os, bark_mat, moss_mat)
		elif otype == "lane_block":
			var bl: Array = obs["blocked_lanes"] as Array
			if bl.size() == 2 and bl.has(0) and bl.has(1):
				if style == "rockfall":
					_spawn_rockfall_obstacle(os, -2.35, stone_mat, moss_mat)
					_spawn_rockfall_obstacle(os, 0.0, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(os, -1.18, 4.8, bark_mat, moss_mat)
			elif bl.size() == 2 and bl.has(1) and bl.has(2):
				if style == "rockfall":
					_spawn_rockfall_obstacle(os, 0.0, stone_mat, moss_mat)
					_spawn_rockfall_obstacle(os, 2.35, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(os, 1.18, 4.8, bark_mat, moss_mat)
			elif bl.size() == 2 and bl.has(0) and bl.has(2):
				if style == "rockfall":
					_spawn_rockfall_obstacle(os, -2.35, stone_mat, moss_mat)
					_spawn_rockfall_obstacle(os, 2.35, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(os, -2.35, 2.3, bark_mat, moss_mat)
					_spawn_fallen_tree_obstacle(os, 2.35, 2.3, bark_mat, moss_mat)
			elif bl.size() == 1:
				var lx: float = LANE_POSITIONS[int(bl[0])]
				if style == "rockfall":
					_spawn_rockfall_obstacle(os, lx, stone_mat, moss_mat)
				else:
					_spawn_fallen_tree_obstacle(os, lx, 2.35, bark_mat, moss_mat)

	# Penanda visual di 4 titik QTE hutan (akar raksasa, batang rendah, pagar kayu tua)
	_spawn_low_log_jump(86.2, bark_mat, moss_mat)
	_spawn_timber_arch_duck(170.2, bark_mat, moss_mat)
	_spawn_fallen_tree_obstacle(342.2, 0.0, 6.8, bark_mat, moss_mat)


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


func _spawn_ring_dust(cs: float, clat: float, count: int, power: float) -> void:
	var base_p: Vector3 = _track_to_world(cs, clat, 0.08)
	var fwd: Vector3 = _track_forward(cs)
	var right: Vector3 = _track_right(cs)
	for i: int in range(count):
		var ang: float = (TAU / float(maxi(1, count))) * float(i) + randf_range(-0.25, 0.25)
		var spd: float = randf_range(0.9, 1.9) * power
		var vel: Vector3 = right * (cos(ang) * spd) + Vector3(0.0, randf_range(0.45, 1.15) * power, 0.0) - fwd * (sin(ang) * spd + 0.8)
		_spawn_dust_puff(base_p + right * (cos(ang) * 0.22), vel, randf_range(0.8, 1.25) * power, randf_range(0.32, 0.50))


func _update_dust(delta: float) -> void:
	if _dust_mm == null or _dust_pool.is_empty():
		return

	_foot_dust_timer += delta
	var emit_interval: float = 0.14 if not playable_phase else 0.10
	if _foot_dust_timer >= emit_interval:
		_foot_dust_timer = 0.0
		var fwd: Vector3 = _track_forward(_track_s)
		var right: Vector3 = _track_right(_track_s)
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
			var puff_vel: Vector3 = right * randf_range(-0.55, 0.55) + Vector3(0.0, randf_range(0.35, 0.95), 0.0) - fwd * randf_range(1.2, 2.5)
			_spawn_dust_puff(
				ap_pos + Vector3(0.0, 0.08, 0.0) + right * randf_range(-0.22, 0.22),
				puff_vel,
				1.05 if is_bima else 0.78,
				randf_range(0.34, 0.52)
			)

	if playable_phase and _duck_timer > 0.0 and _jump_y <= 0.05:
		_slide_dust_timer += delta
		if _slide_dust_timer >= 0.045:
			_slide_dust_timer = 0.0
			var bs: float = _track_s + BIMA_S_OFFSET
			var base_s: Vector3 = _track_to_world(bs, _lane_x, 0.08)
			var fwd_s: Vector3 = _track_forward(bs)
			var right_s: Vector3 = _track_right(bs)
			_spawn_dust_puff(
				base_s + right_s * randf_range(-0.34, 0.34),
				right_s * randf_range(-0.9, 0.9) + Vector3(0.0, randf_range(0.4, 1.0), 0.0) - fwd_s * randf_range(1.8, 3.0),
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

	for r: Dictionary in _runners:
		var actor: Node3D = r["node"] as Node3D
		if actor == null or not is_instance_valid(actor):
			continue
		var is_bima: bool = bool(r["is_bima"])
		var base_lat: float = float(r["lat"])
		var rlat: float = (_lane_x + _edge_bump) if is_bima else lerpf(float(r["follow_lat"]), _lane_x + base_lat * 0.72, clampf(delta * 5.8, 0.0, 1.0))
		r["follow_lat"] = rlat
		var rs: float = _track_s + float(r["ds"])
		var jy: float = _jump_y
		if not is_bima:
			jy = lerpf(float(r["jump_delay_y"]), _jump_y * 0.86, clampf(delta * 8.5, 0.0, 1.0))
			r["jump_delay_y"] = jy
		var bob: float = absf(sin(_elapsed * (9.5 if not playable_phase else 12.5) + float(r["phase"]))) * (0.03 if (_duck_timer > 0.0 and is_bima) else 0.08)
		actor.position = _track_to_world(rs, rlat, jy + bob)
		actor.rotation.y = _track_yaw_actor(rs)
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
		_squad_light.position = _track_to_world(_track_s + 3.2, _lane_x, 3.6)
	if _bima_headlamp != null and is_instance_valid(_bima_headlamp):
		var bima_s_now: float = _track_s + BIMA_S_OFFSET
		var duck_drop: float = 0.42 if _duck_timer > 0.0 else 0.0
		var hand_pos: Vector3 = _track_to_world(bima_s_now + 0.42, _lane_x + 0.32, _jump_y + 1.18 - duck_drop)
		if _bima_flashlight_anchor != null and is_instance_valid(_bima_flashlight_anchor):
			var gpos: Vector3 = _bima_flashlight_anchor.global_position
			hand_pos = hand_pos.lerp(gpos, 0.35)
		_bima_headlamp.position = hand_pos
		_bima_headlamp.rotation = Vector3(deg_to_rad(-6.5), _track_yaw_light(bima_s_now + 6.0), 0.0)
	if _ahead_track_light != null and is_instance_valid(_ahead_track_light):
		_ahead_track_light.position = _track_to_world(_track_s + 16.0, _lane_x * 0.45, 2.8)

	if _ghost_node != null and is_instance_valid(_ghost_node):
		var is_hide_pass: bool = (_qte_cs_active and _qte_cs_idx == _qte_events.size() - 1 and _qte_cs_success)
		var gs: float = _track_s - _ghost_dist
		var glat: float = _lane_x * 0.55 + sin(_elapsed * 3.4) * 0.65
		if is_hide_pass:
			var p_hide: float = clampf(1.0 - (_qte_cs_timer / maxf(0.1, _qte_cs_duration)), 0.0, 1.0)
			gs = _track_s + lerpf(-_ghost_dist, 6.5, p_hide)
			glat = 2.1
		_ghost_node.position = _track_to_world(gs, glat, 0.0)
		_ghost_node.rotation.y = _track_yaw_actor(gs)
		if _ghost_light != null and is_instance_valid(_ghost_light):
			_ghost_light.light_energy = 1.90 + sin(_elapsed * 8.0) * 0.35

	if _chase_cam != null and is_instance_valid(_chase_cam):
		var shake_off: Vector3 = Vector3(
			sin(_elapsed * 40.0) * 0.16 * _cam_shake,
			cos(_elapsed * 35.0) * 0.14 * _cam_shake,
			0.0
		)
		if not playable_phase:
			var t_intro: float = clampf(_elapsed / INTRO_DURATION, 0.0, 1.0)
			if t_intro < 0.39:
				var p0: float = t_intro / 0.39
				var s0: float = p0 * p0 * (3.0 - 2.0 * p0)
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(1.2, 5.2, s0), lerpf(-2.0, 2.0, s0), lerpf(1.85, 2.10, s0)) + shake_off
				_chase_cam.fov = 58.0
				_chase_cam.look_at(_track_to_world(_track_s - lerpf(_ghost_dist, 1.8, s0), 0.0, 1.55), Vector3.UP)
			elif t_intro < 0.76:
				var p1: float = (t_intro - 0.39) / 0.37
				var s1: float = p1 * p1 * (3.0 - 2.0 * p1)
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(5.2, 4.8, s1), lerpf(2.0, 3.6, s1), lerpf(2.10, 2.45, s1)) + shake_off
				_chase_cam.fov = 62.0
				_chase_cam.look_at(_track_to_world(_track_s - 1.8, 0.0, 1.50), Vector3.UP)
			else:
				var p2: float = (t_intro - 0.76) / 0.24
				var s2: float = p2 * p2 * (3.0 - 2.0 * p2)
				var cam_s2: float = _track_s + lerpf(4.8, -9.2, s2)
				var cam_lat2: float = lerpf(3.6, 0.0, s2)
				_chase_cam.global_position = _track_to_world(cam_s2, cam_lat2, lerpf(2.45, 3.45, s2)) + shake_off
				_chase_cam.fov = lerpf(62.0, 68.0, s2)
				_chase_cam.look_at(_track_to_world(_track_s + lerpf(-1.8, 10.5, s2), 0.0, lerpf(1.50, 1.35, s2)), Vector3.UP)
		elif _qte_cs_active and _qte_cs_idx >= 0 and _qte_cs_idx < _qte_events.size():
			# Mini-Cutscene sinematik khusus setelah setiap QTE
			var ev_cs: Dictionary = _qte_events[_qte_cs_idx]
			var style: String = str(ev_cs.get("cam_style", "side_leap"))
			var p_cs: float = clampf(1.0 - (_qte_cs_timer / maxf(0.1, _qte_cs_duration)), 0.0, 1.0)
			var sm_cs: float = p_cs * p_cs * (3.0 - 2.0 * p_cs)
			if style == "side_leap":
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(3.2, -2.5, sm_cs), lerpf(4.2, 3.4, sm_cs), lerpf(1.6, 2.3, sm_cs)) + shake_off
				_chase_cam.look_at(_track_to_world(_track_s + 1.0, _lane_x, 1.2 + _jump_y * 0.5), Vector3.UP)
				_chase_cam.fov = lerpf(56.0, 66.0, sm_cs)
			elif style == "low_slide":
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(4.8, 1.6, sm_cs), lerpf(-2.4, -1.2, sm_cs), 0.95) + shake_off
				_chase_cam.look_at(_track_to_world(_track_s - 1.2, _lane_x, 1.15), Vector3.UP)
				_chase_cam.fov = lerpf(58.0, 68.0, sm_cs)
			elif style == "front_pull":
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(5.6, 4.0, sm_cs), lerpf(2.2, -1.8, sm_cs), 1.95) + shake_off
				_chase_cam.look_at(_track_to_world(_track_s - 0.8, _lane_x, 1.35), Vector3.UP)
				_chase_cam.fov = 56.0
			elif style == "breach_push":
				_chase_cam.global_position = _track_to_world(_track_s - lerpf(5.5, 8.2, sm_cs), lerpf(-1.8, 1.4, sm_cs), lerpf(2.0, 3.1, sm_cs)) + shake_off
				_chase_cam.look_at(_track_to_world(_track_s + 14.0, 0.0, 1.5), Vector3.UP)
				_chase_cam.fov = lerpf(64.0, 74.0, sm_cs)
			else:
				# hide_station: sorot rombongan menyelinap ke balik dinding Depo Stasiun Loko
				_chase_cam.global_position = _track_to_world(_track_s + lerpf(6.0, 2.0, sm_cs), lerpf(-3.8, -1.6, sm_cs), lerpf(2.4, 1.45, sm_cs)) + shake_off
				_chase_cam.look_at(_track_to_world(_track_s - 1.5, -1.2, 1.25), Vector3.UP)
				_chase_cam.fov = lerpf(62.0, 54.0, sm_cs)
		else:
			var run_bob: float = sin(_elapsed * 12.5) * (0.02 if _duck_timer > 0.0 else 0.05)
			var cam_pos: Vector3 = _track_to_world(_track_s - 9.0, _lane_x * 0.70, 3.45 + run_bob + _jump_y * 0.30 - _duck_blend * 0.22) + shake_off
			var look_target: Vector3 = _track_to_world(_track_s + 11.0, _lane_x * 0.78, 1.35 - _duck_blend * 0.18)
			_chase_cam.global_position = cam_pos
			_chase_cam.look_at(look_target, Vector3.UP)
			_chase_cam.rotation.z += lean_z * 0.25
			_chase_cam.fov = lerpf(_chase_cam.fov, 68.0 + _fov_boost, clampf(delta * 8.0, 0.0, 1.0))
