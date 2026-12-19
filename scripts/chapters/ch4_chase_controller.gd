class_name Ch4ChaseController
extends Node3D

# Chapter 4 Blockbuster Escape — 2 Fase:
# 1. Fase Cinematic Pembuka (5.0 dtk): Kamera depan-samping blockbuster menyorot Bima (standing_man_cutscene.glb),
#    Pak Darma (npc_pak_darma.glb), Sari (npc_sari.glb), dan Jaka (npc_jaka.glb) berlari bersama dikejar Hantu Marah bermata merah.
# 2. Fase Playable Subway Surfers (Dipimpin Bima): Pemain mengendalikan Bima di 3 jalur ([-2.35, 0.0, 2.35]),
#    Lompat, & Slide via swipe layar / tombol sentuh / keyboard (WASD/Panah/Space), efek debu kaki MultiMesh,
#    indikator jalur aman 3D, + Touch QTE klimaks!

signal chase_finished(evaded_count: int, total_obstacles: int)
signal phase_changed(phase_name: String, subtitle_text: String)
signal qte_requested(prompt_text: String, norm_pos: Vector2, duration: float)
signal qte_ended(success: bool, feedback_text: String)
signal runner_hud_updated(current_lane: int, progress: float, safe_lanes: Array, action_hint: String)

const LANE_POSITIONS: Array[float] = [-2.35, 0.0, 2.35]
const INTRO_DURATION: float = 5.0
const BIMA_Z_OFFSET: float = -1.25
const TRACK_START_Z: float = 84.0
const TRACK_END_Z: float = -50.0
const JUMP_DURATION: float = 0.78
const JUMP_HEIGHT: float = 1.65
const DUCK_DURATION: float = 0.88
const SWIPE_THRESHOLD_PX: float = 40.0
const DUST_POOL_SIZE: int = 36

var active: bool = false
var playable_phase: bool = false

var _chase_root: Node3D = null
var _runners: Array[Dictionary] = []
var _ghost_node: Node3D = null
var _ghost_arm_l: Node3D = null
var _ghost_arm_r: Node3D = null
var _ghost_light: OmniLight3D = null
var _squad_light: OmniLight3D = null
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
var _ghost_dist: float = 5.8
var _ghost_target_dist: float = 5.8
var _cam_shake: float = 0.0
var _elapsed: float = 0.0
var _hud_emit_accum: float = 0.0

var _obstacles: Array[Dictionary] = []
var _safe_indicators: Array[Dictionary] = []
var _lane_guide_mesh: MeshInstance3D = null
var _lane_guide_mat: StandardMaterial3D = null

var _dust_mmi: MultiMeshInstance3D = null
var _dust_mm: MultiMesh = null
var _dust_pool: Array[Dictionary] = []
var _dust_cursor: int = 0
var _foot_dust_timer: float = 0.0
var _slide_dust_timer: float = 0.0

var _qte_active: bool = false
var _qte_done: bool = false
var _qte_timer: float = 0.0
var _evaded_count: int = 0
var _hit_count: int = 0

var _swipe_start: Vector2 = Vector2.ZERO
var _swipe_touch_index: int = -1
var _swipe_triggered: bool = false
var _mouse_swiping: bool = false


func get_total_challenges() -> int:
	return _obstacles.size() + 1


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
	_ghost_dist = 5.8
	_ghost_target_dist = 5.8
	_cam_shake = 0.0
	_elapsed = 0.0
	_hud_emit_accum = 0.0
	_foot_dust_timer = 0.0
	_slide_dust_timer = 0.0
	_qte_active = false
	_qte_done = false
	_qte_timer = 0.0
	_evaded_count = 0
	_hit_count = 0
	_swipe_touch_index = -1
	_swipe_triggered = false
	_mouse_swiping = false

	# 7 rintangan Subway Surfers di jalur rel (z = 42 -> -34) + 1 QTE klimaks di z = -41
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
	_setup_dust_pool()

	_chase_cam.current = true
	_chase_cam.fov = 64.0
	AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -2.5, 0.04)
	phase_changed.emit("intro", "CHAPTER 4 — PELARIAN DARI DESA SELA! Bima, Pak Darma, Sari & Jaka dikejar Hantu Marah menuju Stasiun Lori Tua!")
	_update_transforms(0.016)
	_emit_runner_hud()


func stop_chase() -> void:
	active = false
	playable_phase = false
	_qte_active = false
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
	_safe_indicators.clear()
	_obstacles.clear()
	_dust_mmi = null
	_dust_mm = null
	_lane_guide_mesh = null
	_lane_guide_mat = null
	_ghost_node = null
	_ghost_arm_l = null
	_ghost_arm_r = null
	_ghost_light = null
	_squad_light = null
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
		_fov_boost = maxf(_fov_boost, 1.6)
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
	_fov_boost = maxf(_fov_boost, 2.4)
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
	_fov_boost = maxf(_fov_boost, 2.0)
	_spawn_ring_dust(_lane_x, _track_z + BIMA_Z_OFFSET, 4, 1.0)
	AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -8.5, 0.06)
	_emit_runner_hud()


func trigger_qte_tap() -> void:
	if not active or not _qte_active:
		return
	_qte_active = false
	_qte_done = true
	_evaded_count += 1
	_ghost_target_dist = 10.8
	_fov_boost = maxf(_fov_boost, 4.0)
	_cam_shake = maxf(_cam_shake, 0.28)
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -3.0, 0.08)
	qte_ended.emit(true, "EVADE SEMPURNA! Kalian menerobos masuk Stasiun Lori Tua!")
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
	# Swipe Layar Android / Touch (diproses di _unhandled_input agar tombol runner HUD punya prioritas)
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
	# Dukungan drag mouse di desktop untuk menguji swipe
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


func step(delta: float) -> void:
	if not active or _chase_root == null:
		return
	_elapsed += delta

	# Transisi Fase 1 (Cinematic Pembuka 5.0 dtk) -> Fase 2 (Playable Subway Surfers Dipimpin Bima)
	if not playable_phase and _elapsed >= INTRO_DURATION:
		playable_phase = true
		_ghost_target_dist = 7.4
		AudioManager.play_sfx("res://assets/audio/sfx/ch4_hunter_growl.ogg", -3.0, 0.05)
		phase_changed.emit("playable", "KENDALIKAN BIMA! Swipe layar, tekan tombol, atau WASD/Panah/Space!")
		_emit_runner_hud()

	var run_speed: float = 6.0 if not playable_phase else (9.2 * 0.42 if _qte_active else 9.2)
	_track_z -= run_speed * delta

	var bima_z: float = _track_z + BIMA_Z_OFFSET

	# Cek tabrakan / keberhasilan melewati 7 rintangan Subway Surfers pada posisi Z aktual Bima
	if playable_phase:
		for obs: Dictionary in _obstacles:
			if bool(obs["checked"]):
				continue
			var oz: float = float(obs["z"])
			if bima_z <= oz + 0.38:
				obs["checked"] = true
				var otype: String = str(obs["type"])
				var evaded: bool = false
				if otype == "lane_block":
					var bl: Array = obs["blocked_lanes"] as Array
					evaded = not bl.has(_current_lane)
				elif otype == "jump":
					evaded = (_jump_y > 0.45 or _jump_timer > 0.08)
				elif otype == "duck":
					evaded = (_duck_timer > 0.04 or _duck_blend > 0.35)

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
				_emit_runner_hud()

		# Pemicu Touch QTE Klimaks di akhir lintasan (bima_z <= -41)
		if not _qte_done and not _qte_active and bima_z <= -41.0:
			_qte_active = true
			_qte_timer = 2.9
			AudioManager.play_sfx("res://assets/audio/sfx/ch7_boss_roar.ogg", -2.0, 0.04)
			qte_requested.emit("QTE KLIMAKS! SENTUH CEPAT: DOBRAK MASUK STASIUN!", Vector2(0.50, 0.40), 2.9)
			_emit_runner_hud()

	if _qte_active:
		_qte_timer -= delta
		if _qte_timer <= 0.0:
			_qte_active = false
			_qte_done = true
			_cam_shake = 0.65
			GameManager.apply_damage(16.0, "Terjangan Akhir Hantu Marah")
			qte_ended.emit(false, "TERLAMBAT! Hantu sempat menggores — terus lari!")
			_emit_runner_hud()

	var target_x: float = LANE_POSITIONS[_current_lane]
	_lane_x = lerpf(_lane_x, target_x, clampf(delta * 14.5, 0.0, 1.0))
	_ghost_dist = lerpf(_ghost_dist, _ghost_target_dist, clampf(delta * 3.0, 0.0, 1.0))
	_edge_bump = lerpf(_edge_bump, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	_fov_boost = maxf(0.0, _fov_boost - delta * 6.5)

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
				_fov_boost = maxf(_fov_boost, 2.0)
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
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.6)

	_update_transforms(delta)
	_update_dust(delta)

	if playable_phase:
		_hud_emit_accum += delta
		if _hud_emit_accum >= 0.075:
			_hud_emit_accum = 0.0
			_emit_runner_hud()

	if _track_z <= TRACK_END_Z:
		var total_obs: int = get_total_challenges()
		var ev_ok: int = _evaded_count
		stop_chase()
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
	var hint: String = "TETAP LARI KE STASIUN LORI!"
	var bima_z: float = _track_z + BIMA_Z_OFFSET
	var next_obs: Dictionary = _get_next_obstacle()

	if _qte_active:
		hint = "SENTUH CEPAT / SPACE — DOBRAK MASUK!"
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
				hint = "JALUR AMAN: %s (%dm)" % [" / ".join(names), maxi(1, int(ceilf(dist)))]
		elif otype == "jump":
			if dist < 22.0:
				hint = "▲ LOMPAT! (%dm)" % maxi(1, int(ceilf(dist)))
		elif otype == "duck":
			if dist < 22.0:
				hint = "▼ SLIDE / MERUNDUK! (%dm)" % maxi(1, int(ceilf(dist)))
	elif bima_z > -41.0:
		hint = "BERSIAP QTE KLIMAKS DI DEPAN!"

	runner_hud_updated.emit(_current_lane, progress, safe_lanes, hint)


func _spawn_squad_runners() -> void:
	# Bima memimpin di depan, diikuti Pak Darma, Sari, dan Jaka dalam formasi berlian yang jelas terbaca
	var specs: Array[Dictionary] = [
		{
			"name": "ChaseBima", "path": "res://assets/models/standing_man_cutscene.glb",
			"anim": "running", "speed": 1.28, "offset": Vector3(0.0, 0.0, BIMA_Z_OFFSET), "is_bima": true
		},
		{
			"name": "ChasePakDarma", "path": "res://assets/models/npcs/npc_pak_darma.glb",
			"anim": "walking", "speed": 2.30, "offset": Vector3(-1.35, 0.0, 0.55), "is_bima": false
		},
		{
			"name": "ChaseSari", "path": "res://assets/models/npcs/npc_sari.glb",
			"anim": "walking", "speed": 2.35, "offset": Vector3(1.35, 0.0, 0.45), "is_bima": false
		},
		{
			"name": "ChaseJaka", "path": "res://assets/models/npcs/npc_jaka.glb",
			"anim": "walking", "speed": 2.20, "offset": Vector3(-0.45, 0.0, 1.55), "is_bima": false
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

	# Key light lembut tanpa bayangan agar Bima, Pak Darma, Sari & Jaka selalu terbaca jelas di kabut malam
	_squad_light = OmniLight3D.new()
	_squad_light.name = "Ch4SquadKeyLight"
	_squad_light.light_color = Color(0.88, 0.90, 0.96)
	_squad_light.light_energy = 1.2
	_squad_light.omni_range = 13.0
	_squad_light.shadow_enabled = false
	_chase_root.add_child(_squad_light)


func _spawn_angry_ghost() -> void:
	_ghost_node = Node3D.new()
	_ghost_node.name = "Ch4AngryGhostPursuer"
	_chase_root.add_child(_ghost_node)

	var cloak_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloak_mat.albedo_color = Color(0.04, 0.025, 0.05, 0.94)
	cloak_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloak_mat.roughness = 0.95
	cloak_mat.emission_enabled = true
	cloak_mat.emission = Color(0.32, 0.03, 0.05)
	cloak_mat.emission_energy_multiplier = 0.72

	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.albedo_color = Color(1.0, 0.10, 0.06)

	var halo_mat: StandardMaterial3D = StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.albedo_color = Color(1.0, 0.14, 0.08, 0.48)

	var body_mi: MeshInstance3D = MeshInstance3D.new()
	var body_m: CylinderMesh = CylinderMesh.new()
	body_m.top_radius = 0.36
	body_m.bottom_radius = 1.12
	body_m.height = 3.05
	body_m.radial_segments = 10
	body_mi.mesh = body_m
	body_mi.position = Vector3(0.0, 1.55, 0.0)
	body_mi.material_override = cloak_mat
	_ghost_node.add_child(body_mi)

	# Jubah bahu compang-camping agar siluet lebih mengintimidasi di GL Compatibility
	var mantle_mi: MeshInstance3D = MeshInstance3D.new()
	var mantle_m: BoxMesh = BoxMesh.new()
	mantle_m.size = Vector3(1.48, 0.52, 0.82)
	mantle_mi.mesh = mantle_m
	mantle_mi.position = Vector3(0.0, 2.72, 0.02)
	mantle_mi.rotation_degrees = Vector3(8.0, 0.0, 0.0)
	mantle_mi.material_override = cloak_mat
	_ghost_node.add_child(mantle_mi)

	var head_mi: MeshInstance3D = MeshInstance3D.new()
	var head_m: SphereMesh = SphereMesh.new()
	head_m.radius = 0.36
	head_m.height = 0.76
	head_m.radial_segments = 10
	head_m.rings = 6
	head_mi.mesh = head_m
	head_mi.position = Vector3(0.0, 3.16, -0.08)
	head_mi.material_override = cloak_mat
	_ghost_node.add_child(head_mi)

	for ex: float in [-0.13, 0.13]:
		var eye_mi: MeshInstance3D = MeshInstance3D.new()
		var eye_m: SphereMesh = SphereMesh.new()
		eye_m.radius = 0.065
		eye_m.height = 0.13
		eye_m.radial_segments = 8
		eye_m.rings = 5
		eye_mi.mesh = eye_m
		eye_mi.position = Vector3(ex, 3.18, -0.40)
		eye_mi.material_override = eye_mat
		_ghost_node.add_child(eye_mi)

		var halo_mi: MeshInstance3D = MeshInstance3D.new()
		var halo_m: SphereMesh = SphereMesh.new()
		halo_m.radius = 0.14
		halo_m.height = 0.24
		halo_m.radial_segments = 8
		halo_m.rings = 4
		halo_mi.mesh = halo_m
		halo_mi.position = Vector3(ex, 3.18, -0.42)
		halo_mi.material_override = halo_mat
		_ghost_node.add_child(halo_mi)

	var arm_l_pivot: Node3D = Node3D.new()
	arm_l_pivot.name = "GhostArmL"
	arm_l_pivot.position = Vector3(-0.74, 2.52, -0.05)
	_ghost_node.add_child(arm_l_pivot)
	var arm_l_mi: MeshInstance3D = MeshInstance3D.new()
	var arm_m: BoxMesh = BoxMesh.new()
	arm_m.size = Vector3(0.24, 0.24, 1.68)
	arm_l_mi.mesh = arm_m
	arm_l_mi.position = Vector3(0.0, -0.10, -0.78)
	arm_l_mi.material_override = cloak_mat
	arm_l_pivot.add_child(arm_l_mi)
	_ghost_arm_l = arm_l_pivot

	var arm_r_pivot: Node3D = Node3D.new()
	arm_r_pivot.name = "GhostArmR"
	arm_r_pivot.position = Vector3(0.74, 2.52, -0.05)
	_ghost_node.add_child(arm_r_pivot)
	var arm_r_mi: MeshInstance3D = MeshInstance3D.new()
	arm_r_mi.mesh = arm_m
	arm_r_mi.position = Vector3(0.0, -0.10, -0.78)
	arm_r_mi.material_override = cloak_mat
	arm_r_pivot.add_child(arm_r_mi)
	_ghost_arm_r = arm_r_pivot

	_ghost_light = OmniLight3D.new()
	_ghost_light.position = Vector3(0.0, 2.75, -0.58)
	_ghost_light.light_color = Color(1.0, 0.14, 0.08)
	_ghost_light.light_energy = 2.8
	_ghost_light.omni_range = 14.0
	_ghost_light.shadow_enabled = false
	_ghost_node.add_child(_ghost_light)


func _make_indicator_mat(col: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = col
	mat.roughness = 1.0
	return mat


func _spawn_ground_strip(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: StandardMaterial3D, yaw_deg: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees.y = yaw_deg
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _spawn_safe_indicator_for_obstacle(obs: Dictionary, safe_mat: StandardMaterial3D, warn_mat: StandardMaterial3D, jump_mat: StandardMaterial3D, duck_mat: StandardMaterial3D) -> void:
	var oz: float = float(obs["z"])
	var otype: String = str(obs["type"])
	var holder: Node3D = Node3D.new()
	holder.name = "SafeIndicator_%d" % int(oz)
	_chase_root.add_child(holder)

	if otype == "lane_block":
		var bl: Array = obs["blocked_lanes"] as Array
		for lane_i: int in range(3):
			var lx: float = LANE_POSITIONS[lane_i]
			var ly: float = TerrainBuilder.height_at(lx, oz + 2.6, false) + 0.14
			if not bl.has(lane_i):
				_spawn_ground_strip(holder, "SafeStrip_%d" % lane_i, Vector3(lx, ly, oz + 2.6), Vector3(1.35, 0.05, 5.2), safe_mat)
				# Panah chevron '^' menghadap arah lari (-Z)
				_spawn_ground_strip(holder, "ChevL_%d" % lane_i, Vector3(lx - 0.30, ly + 0.02, oz + 3.2), Vector3(0.22, 0.05, 0.85), safe_mat, -35.0)
				_spawn_ground_strip(holder, "ChevR_%d" % lane_i, Vector3(lx + 0.30, ly + 0.02, oz + 3.2), Vector3(0.22, 0.05, 0.85), safe_mat, 35.0)
			else:
				_spawn_ground_strip(holder, "WarnBar_%d" % lane_i, Vector3(lx, ly, oz + 2.4), Vector3(1.75, 0.05, 0.55), warn_mat)
	elif otype == "jump":
		var jy: float = TerrainBuilder.height_at(0.0, oz + 3.0, false) + 0.14
		_spawn_ground_strip(holder, "JumpStrip", Vector3(0.0, jy, oz + 3.0), Vector3(6.6, 0.05, 0.95), jump_mat)
		_spawn_ground_strip(holder, "JumpTopGlow", Vector3(0.0, TerrainBuilder.height_at(0.0, oz, false) + 0.98, oz + 0.02), Vector3(7.4, 0.09, 0.62), jump_mat)
	elif otype == "duck":
		var dy: float = TerrainBuilder.height_at(0.0, oz + 1.4, false) + 0.14
		_spawn_ground_strip(holder, "DuckStrip", Vector3(0.0, dy, oz + 1.4), Vector3(6.6, 0.05, 3.6), duck_mat)
		_spawn_ground_strip(holder, "DuckUnderGlow", Vector3(0.0, TerrainBuilder.height_at(0.0, oz, false) + 1.56, oz + 0.02), Vector3(7.6, 0.09, 0.68), duck_mat)

	_safe_indicators.append({"node": holder, "z": oz, "type": otype})


func _spawn_track_obstacles() -> void:
	var bark_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/tree_bark.png", Color(0.46, 0.36, 0.28), 0.92, 0.45)
	var rust_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_rusty_rail.png", "res://assets/textures/rusted_metal.png", Color(0.55, 0.32, 0.24), 0.84)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/weathered_wall.png", Color(0.42, 0.42, 0.40), 0.94)

	var safe_mat: StandardMaterial3D = _make_indicator_mat(Color(0.28, 0.96, 0.56, 0.62))
	var warn_mat: StandardMaterial3D = _make_indicator_mat(Color(0.95, 0.22, 0.18, 0.52))
	var jump_mat: StandardMaterial3D = _make_indicator_mat(Color(0.32, 0.88, 1.0, 0.62))
	var duck_mat: StandardMaterial3D = _make_indicator_mat(Color(1.0, 0.78, 0.24, 0.60))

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

	for obs: Dictionary in _obstacles:
		_spawn_safe_indicator_for_obstacle(obs, safe_mat, warn_mat, jump_mat, duck_mat)

	# Strip indikator jalur aktif tepat di depan Bima (dinamis berubah warna sesuai status jalur aman/bahaya)
	_lane_guide_mat = _make_indicator_mat(Color(0.28, 0.96, 0.56, 0.42))
	_lane_guide_mesh = _spawn_ground_strip(_chase_root, "Ch4ActiveLaneGuide", Vector3(0.0, 0.16, _track_z - 3.6), Vector3(1.15, 0.04, 4.6), _lane_guide_mat)
	_lane_guide_mesh.visible = false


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
		_dust_mm.set_instance_color(i, Color(0.68, 0.62, 0.52, 0.0))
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

	# Emisi debu kaki berkala untuk keempat pelari saat menapak tanah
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
				1.10 if is_bima else 0.82,
				randf_range(0.34, 0.52)
			)

	# Jejak debu kontinu saat Bima melakukan slide / merunduk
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
			_dust_mm.set_instance_color(i, Color(0.68, 0.62, 0.52, 0.0))
			continue
		p["age"] = age
		var pos: Vector3 = (p["pos"] as Vector3) + (p["vel"] as Vector3) * delta
		p["pos"] = pos
		var vel: Vector3 = (p["vel"] as Vector3) * maxf(0.0, 1.0 - delta * 2.2)
		p["vel"] = vel
		var t: float = age / life
		var sc: float = float(p["scale"]) * lerpf(0.4, 1.45, t)
		var alpha: float = lerpf(0.55, 0.0, t)
		_dust_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sc, sc * 0.72, sc)), pos))
		_dust_mm.set_instance_color(i, Color(0.70, 0.64, 0.54, alpha))


func _update_transforms(delta: float) -> void:
	var target_x: float = LANE_POSITIONS[_current_lane]
	var duck_scale_y: float = lerpf(1.0, 0.58, _duck_blend)
	var lean_z: float = clampf((target_x - _lane_x) * 0.11, -0.26, 0.26)
	var bima_z: float = _track_z + BIMA_Z_OFFSET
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
		var bob: float = absf(sin(_elapsed * (10.5 if not playable_phase else 13.0) + float(r["phase"]))) * (0.04 if (_duck_timer > 0.0 and is_bima) else 0.09)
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
		_squad_light.position = Vector3(_lane_x, squad_y + 3.4, _track_z - 2.6)

	if _ghost_node != null and is_instance_valid(_ghost_node):
		var gx: float = _lane_x * 0.58 + sin(_elapsed * 4.2) * 0.55
		var gz: float = _track_z + _ghost_dist
		var gy: float = TerrainBuilder.height_at(gx, gz, false) + 0.35 + sin(_elapsed * 5.0) * 0.28
		_ghost_node.position = Vector3(gx, gy, gz)
		_ghost_node.rotation.z = sin(_elapsed * 3.6) * 0.07
		if _ghost_arm_l != null and is_instance_valid(_ghost_arm_l):
			_ghost_arm_l.rotation_degrees = Vector3(-16.0 + sin(_elapsed * 8.2) * 18.0, 14.0, 0.0)
		if _ghost_arm_r != null and is_instance_valid(_ghost_arm_r):
			_ghost_arm_r.rotation_degrees = Vector3(-16.0 + cos(_elapsed * 8.2) * 18.0, -14.0, 0.0)
		if _ghost_light != null and is_instance_valid(_ghost_light):
			_ghost_light.light_energy = 2.6 + sin(_elapsed * 9.0) * 0.55

	# Perbarui visibilitas indikator jalur aman & strip jalur aktif Bima
	var pulse: float = 0.85 + 0.15 * sin(_elapsed * 7.5)
	for ind: Dictionary in _safe_indicators:
		var holder: Node3D = ind["node"] as Node3D
		if holder == null or not is_instance_valid(holder):
			continue
		var oz: float = float(ind["z"])
		holder.visible = (oz <= bima_z + 2.5)
	if _lane_guide_mesh != null and is_instance_valid(_lane_guide_mesh) and _lane_guide_mat != null:
		_lane_guide_mesh.visible = playable_phase
		if playable_phase:
			var guide_z: float = bima_z - 2.6
			var guide_y: float = TerrainBuilder.height_at(_lane_x, guide_z, false) + 0.15
			_lane_guide_mesh.position = Vector3(_lane_x, guide_y, guide_z)
			var next_obs: Dictionary = _get_next_obstacle()
			var guide_col: Color = Color(0.28, 0.96, 0.56, 0.42 * pulse)
			if not next_obs.is_empty():
				var dist: float = bima_z - float(next_obs["z"])
				var otype: String = str(next_obs["type"])
				if otype == "lane_block" and dist < 24.0:
					var bl: Array = next_obs["blocked_lanes"] as Array
					if bl.has(_current_lane):
						guide_col = Color(0.95, 0.22, 0.18, 0.54 * pulse)
				elif otype == "jump" and dist < 16.0:
					guide_col = Color(0.32, 0.88, 1.0, 0.52 * pulse)
				elif otype == "duck" and dist < 16.0:
					guide_col = Color(1.0, 0.78, 0.24, 0.52 * pulse)
			_lane_guide_mat.albedo_color = guide_col

	if _chase_cam != null and is_instance_valid(_chase_cam):
		var shake_off: Vector3 = Vector3(
			sin(_elapsed * 42.0) * 0.16 * _cam_shake,
			cos(_elapsed * 37.0) * 0.14 * _cam_shake,
			0.0
		)
		if not playable_phase:
			# Fase 1 Cinematic Pembuka 5.0 detik:
			# 0..3.4 dtk: Tracking shot depan-samping (3/4) menyorot Bima, Pak Darma, Sari, Jaka + Hantu Marah bermata merah di belakang.
			# 3.4..5.0 dtk: Orbit mulus sisi luar-kanan menuju kamera gameplay di belakang Bima tanpa clipping!
			var t_intro: float = clampf(_elapsed / INTRO_DURATION, 0.0, 1.0)
			if t_intro < 0.68:
				var p1: float = t_intro / 0.68
				var s1: float = p1 * p1 * (3.0 - 2.0 * p1)
				var cam_x1: float = lerpf(2.2, 3.5, s1)
				var cam_z1: float = _track_z + lerpf(-6.6, -5.4, s1)
				var cy1: float = TerrainBuilder.height_at(cam_x1, cam_z1, false)
				_chase_cam.global_position = Vector3(cam_x1, cy1 + lerpf(1.90, 2.15, s1), cam_z1) + shake_off
				_chase_cam.fov = 64.0
				var ly1: float = TerrainBuilder.height_at(0.0, _track_z + 0.85, false) + 1.52
				_chase_cam.look_at(Vector3(0.0, ly1, _track_z + 0.85), Vector3.UP)
			else:
				var p2: float = (t_intro - 0.68) / 0.32
				var s2: float = p2 * p2 * (3.0 - 2.0 * p2)
				var start_ang: float = atan2(3.5, 5.4)
				var ang: float = lerpf(start_ang, PI, s2)
				var start_rad: float = Vector2(3.5, 5.4).length()
				var rad: float = lerpf(start_rad, 5.2, s2)
				var cam_x2: float = sin(ang) * rad
				var cam_z2: float = _track_z - cos(ang) * rad
				var cy2: float = TerrainBuilder.height_at(cam_x2, cam_z2, false)
				_chase_cam.global_position = Vector3(cam_x2, cy2 + lerpf(2.15, 2.95, s2), cam_z2) + shake_off
				_chase_cam.fov = lerpf(64.0, 68.0, s2)
				var look_z2: float = _track_z + lerpf(0.85, -12.0, s2)
				var ly2: float = TerrainBuilder.height_at(0.0, look_z2, false) + lerpf(1.52, 1.35, s2)
				_chase_cam.look_at(Vector3(0.0, ly2, look_z2), Vector3.UP)
		else:
			# Fase 2 Playable Subway Surfers: Kamera di belakang Bima menghadap rintangan di depan!
			var cy: float = TerrainBuilder.height_at(_lane_x, _track_z + 5.2, false)
			var run_bob: float = sin(_elapsed * 13.0) * (0.02 if _duck_timer > 0.0 else 0.05)
			var cam_pos: Vector3 = Vector3(_lane_x * 0.78, cy + 2.95 + run_bob + _jump_y * 0.35 - _duck_blend * 0.25, _track_z + 5.2) + shake_off
			var look_y: float = TerrainBuilder.height_at(_lane_x, _track_z - 12.0, false) + 1.35 - _duck_blend * 0.18
			_chase_cam.global_position = cam_pos
			_chase_cam.look_at(Vector3(_lane_x * 0.85, look_y, _track_z - 12.0), Vector3.UP)
			_chase_cam.rotation.z += lean_z * 0.28
			_chase_cam.fov = lerpf(_chase_cam.fov, 68.0 + _fov_boost, clampf(delta * 8.0, 0.0, 1.0))
