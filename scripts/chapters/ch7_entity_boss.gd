class_name Ch7EntityBoss
extends Node3D

# Boss / Survival Climax Chapter 7 — "Wujud Asli Penunggu Wono Peteng"
# FSM: PATROL / HUNT / STUNNED / RETREAT
# Mekanik bertahan hidup (pakai kontrol yang sudah ada):
# - Arahkan senter langsung ke entitas (< 12 m) selama ~1.5 detik -> stun 4 detik (cooldown 10 detik)
# - Sneak/diam di balik pilar pendopo atau akar beringin saat senter mati -> aman dari deteksi

enum BossState {
	PATROL,
	HUNT,
	STUNNED,
	RETREAT,
	RECOVER,
	DEAD,
}

signal boss_defeated()

var current_state: BossState = BossState.PATROL
signal attack_strike_requested(damage: float, source_label: String, boss_pos: Vector3)
signal boss_dodged_attack()

var max_hp: float = 220.0
var current_hp: float = 220.0
var hit_cooldown: float = 0.0
var poison_timer: float = 0.0
var poison_dps: float = 0.0
var flash_exposure: float = 0.0
var stun_timer: float = 0.0
var stun_cooldown: float = 0.0
var patrol_speed: float = 3.25
var hunt_speed: float = 5.35

var _player: PlayerController = null
var _patrol_points: Array[Vector3] = []
var _patrol_index: int = 0
var _lose_sight_timer: float = 0.0
var _retreat_timer: float = 0.0
var _roar_cooldown: float = 4.0
var _attack_cooldown: float = 0.0
var _dodge_cooldown: float = 0.0
var _counter_window_timer: float = 0.0
var _attack_windup_timer: float = 0.0
var _phase2_triggered: bool = false
var _anim_time: float = 0.0
var _stun_notified: bool = false
var _time_since_last_hit: float = 0.0
var _hit_react_timer: float = 0.0
var _is_recovering: bool = false
var _recover_sfx_timer: float = 0.0
var _last_known_pos: Vector3 = Vector3.ZERO
var _has_last_known: bool = false
var _investigate_timer: float = 0.0
var _scan_pause: float = 0.0

var _body_pivot: Node3D = null
var _head_pivot: Node3D = null
var _eye_mat: StandardMaterial3D = null
var _monster_anim: AnimationPlayer = null
var _monster_anim_name: String = ""
var _hit_interact: Interactable = null
var _hp_bar_root: Node3D = null
var _hp_fill_pivot: Node3D = null
var _hp_fill_mat: StandardMaterial3D = null
var _los_query: PhysicsRayQueryParameters3D = null
var _last_hp_bar_state: int = -1
var _last_eye_mode: int = -1
var _last_eye_energy: float = -1.0
var _eye_blink_accum: float = 0.0


func _ready() -> void:
	_build_boss_mesh()
	if not GameManager.noise_emitted.is_connected(_on_noise_emitted):
		GameManager.noise_emitted.connect(_on_noise_emitted)
	_build_hit_interactable()
	_build_healthbar_3d()
	if QuestManager.ch7_boss_defeated:
		current_hp = 0.0
		current_state = BossState.DEAD
		if is_instance_valid(_hp_bar_root):
			_hp_bar_root.visible = false
		if is_instance_valid(_hit_interact):
			_hit_interact.visible = false
			_hit_interact.collision_layer = 0
		_play_death_once()


func bind_player(p: PlayerController) -> void:
	_player = p
	AchievementManager.unlock_bestiary("wujud_asli")


func set_patrol_points(points: Array[Vector3]) -> void:
	_patrol_points.clear()
	for pt: Vector3 in points:
		_patrol_points.append(pt)
	_patrol_index = 0


func is_stunned() -> bool:
	return current_state == BossState.STUNNED


func _set_boss_anim(anim_name: String, spd: float = 1.0) -> void:
	if _monster_anim == null or not is_instance_valid(_monster_anim):
		return
	if _monster_anim_name != anim_name:
		_monster_anim_name = anim_name
		WorldBuilder.play_npc_animation(_monster_anim, anim_name)
	_monster_anim.speed_scale = spd


func _build_boss_mesh() -> void:
	_body_pivot = Node3D.new()
	_body_pivot.name = "BossBodyPivot"
	add_child(_body_pivot)
	_head_pivot = Node3D.new()
	_head_pivot.name = "BossHeadPivot"
	_head_pivot.position = Vector3(0.0, 2.3, 0.0)
	_body_pivot.add_child(_head_pivot)

	var m_res: Dictionary = WorldBuilder.spawn_creepy_monster(_body_pivot, "Ch7BossMonsterModel", Vector3.ZERO, PI, "mutant_idle", 1.32)
	_monster_anim = m_res.get("anim", null) as AnimationPlayer
	if _monster_anim != null and is_instance_valid(_monster_anim):
		_monster_anim_name = "mutant_idle"
		return

	var cloak_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/guardian_cloak.png",
		"res://assets/textures/guardian_cloak.png",
		Color(0.08, 0.07, 0.09), 0.96, 0.0, Vector3(1.5, 1.8, 1.0), true
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch7_banyan_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.16, 0.14, 0.15), 0.96, 0.0, Vector3(1.5, 1.8, 1.0), true,
		"res://assets/textures/ch7_banyan_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)

	_eye_mat = StandardMaterial3D.new()
	_eye_mat.albedo_color = Color(1.0, 0.24, 0.18)
	_eye_mat.emission_enabled = true
	_eye_mat.emission = Color(0.95, 0.16, 0.12)
	_eye_mat.emission_energy_multiplier = 4.2

	# Tubuh menjulang ~3.3 m — ZERO OmniLight3D untuk menjaga budget GLES3 Android!
	var torso: MeshInstance3D = MeshInstance3D.new()
	var t_cyl: CylinderMesh = CylinderMesh.new()
	t_cyl.top_radius = 0.36
	t_cyl.bottom_radius = 0.92
	t_cyl.height = 2.45
	t_cyl.radial_segments = 12
	torso.mesh = t_cyl
	torso.position = Vector3(0.0, 1.25, 0.0)
	torso.material_override = cloak_mat
	_body_pivot.add_child(torso)

	var chest: MeshInstance3D = MeshInstance3D.new()
	var ch_sp: SphereMesh = SphereMesh.new()
	ch_sp.radius = 0.64
	ch_sp.height = 0.96
	ch_sp.radial_segments = 10
	ch_sp.rings = 6
	chest.mesh = ch_sp
	chest.position = Vector3(0.0, 2.22, -0.06)
	chest.scale = Vector3(1.32, 0.90, 0.88)
	chest.material_override = bark_mat
	_body_pivot.add_child(chest)

	# Lengan panjang bercakar akar
	for side_s: float in [-1.0, 1.0]:
		var arm: MeshInstance3D = MeshInstance3D.new()
		var a_cyl: CylinderMesh = CylinderMesh.new()
		a_cyl.top_radius = 0.11
		a_cyl.bottom_radius = 0.17
		a_cyl.height = 1.85
		a_cyl.radial_segments = 8
		arm.mesh = a_cyl
		arm.position = Vector3(side_s * 0.72, 1.62, -0.34)
		arm.rotation_degrees = Vector3(32.0, 0.0, side_s * 16.0)
		arm.material_override = bark_mat
		_body_pivot.add_child(arm)

		var claw: MeshInstance3D = MeshInstance3D.new()
		var c_box: BoxMesh = BoxMesh.new()
		c_box.size = Vector3(0.16, 0.42, 0.12)
		claw.mesh = c_box
		claw.position = Vector3(side_s * 0.94, 0.74, -0.78)
		claw.rotation_degrees = Vector3(46.0, 0.0, side_s * 14.0)
		claw.material_override = cloak_mat
		_body_pivot.add_child(claw)

	# Kepala + Mahkota cabang akar purba + 2 mata merah menyala
	_head_pivot = Node3D.new()
	_head_pivot.name = "BossHeadPivot"
	_head_pivot.position = Vector3(0.0, 2.74, -0.10)
	_body_pivot.add_child(_head_pivot)

	var head: MeshInstance3D = MeshInstance3D.new()
	var h_sp: SphereMesh = SphereMesh.new()
	h_sp.radius = 0.34
	h_sp.height = 0.72
	h_sp.radial_segments = 10
	h_sp.rings = 6
	head.mesh = h_sp
	head.material_override = cloak_mat
	_head_pivot.add_child(head)

	var antler_angles: Array[float] = [-46.0, -22.0, 0.0, 22.0, 46.0]
	for ai: int in range(antler_angles.size()):
		var ang_deg: float = antler_angles[ai]
		var branch: MeshInstance3D = MeshInstance3D.new()
		var br_cyl: CylinderMesh = CylinderMesh.new()
		br_cyl.top_radius = 0.03
		br_cyl.bottom_radius = 0.08
		br_cyl.height = 0.95 if ai == 2 else 0.78
		br_cyl.radial_segments = 6
		branch.mesh = br_cyl
		var rad_a: float = deg_to_rad(ang_deg)
		branch.position = Vector3(sin(rad_a) * 0.34, 0.42, -0.04)
		branch.rotation_degrees = Vector3(-12.0, 0.0, -ang_deg)
		branch.material_override = bark_mat
		_head_pivot.add_child(branch)

	for ex: float in [-0.12, 0.12]:
		var eye: MeshInstance3D = MeshInstance3D.new()
		var e_box: BoxMesh = BoxMesh.new()
		e_box.size = Vector3(0.075, 0.038, 0.04)
		eye.mesh = e_box
		eye.position = Vector3(ex, 0.04, -0.31)
		eye.material_override = _eye_mat
		_head_pivot.add_child(eye)


func _build_hit_interactable() -> void:
	_hit_interact = Interactable.new()
	_hit_interact.name = "BossHitInteract"
	_hit_interact.prompt_label = "Tebas Penunggu"
	_hit_interact.action_id = "ch7_attack_boss"
	_hit_interact.interact_context = "chop"
	_hit_interact.one_shot = false
	_hit_interact.disappear_on_use = false
	_hit_interact.interact_radius = 3.85
	_hit_interact.position = Vector3(0.0, 1.45, 0.0)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 1.05
	cap.height = 2.85
	cs.shape = cap
	_hit_interact.add_child(cs)
	add_child(_hit_interact)


func _build_healthbar_3d() -> void:
	_hp_bar_root = null
	_hp_fill_pivot = null
	_hp_fill_mat = null


func _update_healthbar_3d() -> void:
	if _hp_bar_root == null or not is_instance_valid(_hp_bar_root):
		return
	if current_state == BossState.DEAD:
		_hp_bar_root.visible = false
		return
	_hp_bar_root.visible = true
	var vp: Viewport = get_viewport()
	if vp != null:
		var cam: Camera3D = vp.get_camera_3d()
		if cam != null:
			var target: Vector3 = _hp_bar_root.global_position * 2.0 - cam.global_position
			target.y = _hp_bar_root.global_position.y
			if _hp_bar_root.global_position.distance_squared_to(target) > 0.001:
				_hp_bar_root.look_at(target, Vector3.UP)
	var ratio: float = clampf(current_hp / maxf(1.0, max_hp), 0.0, 1.0)
	if _hp_fill_pivot != null and is_instance_valid(_hp_fill_pivot):
		_hp_fill_pivot.scale.x = maxf(0.001, ratio)
		_hp_fill_pivot.scale.y = (1.0 + sin(_anim_time * 9.0) * 0.20) if _is_recovering else 1.0
	if _hp_fill_mat != null:
		var bar_state: int = 4 if _hit_react_timer > 0.32 else (5 if poison_timer > 0.0 else (3 if current_state == BossState.STUNNED else (2 if _is_recovering else (1 if _phase2_triggered else 0))))
		if bar_state == 2:
			var pulse: float = 0.5 + 0.5 * sin(_anim_time * 9.0)
			_hp_fill_mat.albedo_color = Color(0.95, 0.34, 0.12).lerp(Color(0.28, 0.96, 0.44), pulse)
			_last_hp_bar_state = 2
		elif bar_state != _last_hp_bar_state:
			_last_hp_bar_state = bar_state
			if bar_state == 4:
				_hp_fill_mat.albedo_color = Color(1.0, 0.95, 0.78)
			elif bar_state == 5:
				_hp_fill_mat.albedo_color = Color(0.32, 0.94, 0.36)
			elif bar_state == 3:
				_hp_fill_mat.albedo_color = Color(1.0, 0.84, 0.28)
			elif bar_state == 1:
				_hp_fill_mat.albedo_color = Color(0.96, 0.10, 0.32)
			else:
				_hp_fill_mat.albedo_color = Color(0.88, 0.12, 0.10)



func open_counter_window(duration: float = 2.6) -> void:
	_counter_window_timer = maxf(_counter_window_timer, duration)
	_dodge_cooldown = maxf(_dodge_cooldown, duration)
	_hit_react_timer = maxf(_hit_react_timer, 0.90)
	_attack_windup_timer = 0.0
	if _monster_anim != null and is_instance_valid(_monster_anim):
		_set_boss_anim("reaction_hit", 0.85)


func _compute_dodge_chance(weapon_id: String) -> float:
	# Boss tidak bisa mengelak saat tersilaukan senter atau sedang terbuka untuk serangan balik
	if current_state == BossState.STUNNED or _counter_window_timer > 0.0:
		return 0.0
	var base_boss: float = 0.30 if _phase2_triggered else 0.24
	var weapon_mod: float = 0.0
	match weapon_id:
		"axe":
			weapon_mod = 0.14
		"kayu_sakti":
			weapon_mod = 0.06
		"golok":
			weapon_mod = -0.08
		"belati_karat":
			weapon_mod = -0.12
		"handgun":
			weapon_mod = -0.18
		_:
			weapon_mod = 0.0
	var diff_mod: float = 0.0
	if GameManager.difficulty == GameManager.Difficulty.STORY:
		diff_mod = -0.08
	elif GameManager.difficulty == GameManager.Difficulty.NIGHTMARE:
		diff_mod = 0.10
	return clampf(base_boss + weapon_mod + diff_mod, 0.04, 0.55)


func _perform_boss_dodge(from_pos: Vector3) -> void:
	_dodge_cooldown = 3.2
	hit_cooldown = 0.28
	_time_since_last_hit = 0.0
	_is_recovering = false
	_attack_windup_timer = 0.0
	if current_state == BossState.RECOVER or current_state == BossState.PATROL:
		current_state = BossState.HUNT
	var to_boss: Vector3 = Vector3(global_position.x - from_pos.x, 0.0, global_position.z - from_pos.z)
	if to_boss.length_squared() < 0.001:
		to_boss = Vector3(0.0, 0.0, -1.0)
	to_boss = to_boss.normalized()
	var side: Vector3 = Vector3(-to_boss.z, 0.0, to_boss.x)
	if randf() < 0.5:
		side = -side
	var dash_dir: Vector3 = (side * 0.88 + to_boss * 0.42).normalized()
	var nx: float = global_position.x + dash_dir.x * 2.35
	var nz: float = global_position.z + dash_dir.z * 2.35
	var r2: float = nx * nx + nz * nz
	if r2 > 36.0 * 36.0:
		var scale_back: float = 36.0 / sqrt(r2)
		nx *= scale_back
		nz *= scale_back
	var target_pos: Vector3 = Vector3(nx, TerrainBuilder.height_at(nx, nz, false), nz)
	var tw: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "global_position", target_pos, 0.20)
	if _body_pivot != null and is_instance_valid(_body_pivot):
		_body_pivot.scale = Vector3(0.84, 1.10, 1.14)
		tw.tween_property(_body_pivot, "scale", Vector3.ONE, 0.24)
	if _monster_anim != null and is_instance_valid(_monster_anim):
		_set_boss_anim("run", 1.35)
	AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -1.5, 0.12)
	_play_roar_3d(-5.0)
	GameManager.trigger_haptic(38, 0.58)
	boss_dodged_attack.emit()


func receive_axe_hit(attacker_pos: Vector3, weapon_id: String = "axe") -> bool:
	if current_state == BossState.DEAD or hit_cooldown > 0.0:
		return false
	if _dodge_cooldown <= 0.0 and randf() < _compute_dodge_chance(weapon_id):
		_perform_boss_dodge(attacker_pos)
		return false
	var is_golok: bool = (weapon_id == "golok")
	var is_kayu: bool = (weapon_id == "kayu_sakti")
	var is_belati: bool = (weapon_id == "belati_karat")
	hit_cooldown = 0.30 if is_belati else (0.32 if is_golok else (0.50 if is_kayu else 0.45))
	var was_stunned: bool = (current_state == BossState.STUNNED)
	var was_recovering: bool = _is_recovering or (current_state == BossState.RECOVER)
	# Urutan damage dasar: Kapak (15/20) > Golok (8.5/11.5) > Belati Karat (6.5/9.0 + Racun Tinggi) > Kayu Sakti (3.5/5.0)
	var is_counter: bool = (_counter_window_timer > 0.0)
	var dmg: float = (5.0 if was_stunned else 3.5) if is_kayu else ((9.0 if was_stunned else 6.5) if is_belati else ((11.5 if was_stunned else 8.5) if is_golok else (20.0 if was_stunned else 15.0)))
	if is_counter:
		dmg *= 1.45
		_counter_window_timer = 0.0
	if is_belati:
		poison_timer = 6.0
		poison_dps = 3.5
	current_hp = maxf(0.0, current_hp - dmg)
	_time_since_last_hit = 0.0
	_is_recovering = false
	_attack_windup_timer = 0.0
	if _body_pivot != null and is_instance_valid(_body_pivot):
		_body_pivot.scale = Vector3.ONE
	if current_state == BossState.RECOVER:
		current_state = BossState.HUNT
	_hit_react_timer = 0.55

	# Knockback ringan menjauh dari tebasan pemain
	var away: Vector3 = Vector3(global_position.x - attacker_pos.x, 0.0, global_position.z - attacker_pos.z)
	if away.length_squared() < 0.001:
		away = Vector3(0.0, 0.0, -1.0)
	away = away.normalized()
	var next_x: float = global_position.x + away.x * 0.75
	var next_z: float = global_position.z + away.z * 0.75
	var r2: float = next_x * next_x + next_z * next_z
	if r2 > 36.0 * 36.0:
		var scale_back: float = 36.0 / sqrt(r2)
		next_x *= scale_back
		next_z *= scale_back
	global_position = Vector3(next_x, TerrainBuilder.height_at(next_x, next_z, false), next_z)

	AudioManager.play_sfx("res://assets/audio/sfx/sfx_axe_boss_impact.ogg", -0.5, 0.06)
	AudioManager.play_sfx("res://assets/audio/sfx/wood_chop.ogg", -2.5, 0.08)
	_play_roar_3d(-1.5)
	GameManager.trigger_haptic(70 if was_stunned else 50, 0.90)
	GameManager.horror_pulse.emit(0.78)
	_trigger_hit_stop(0.055)

	if _monster_anim != null and is_instance_valid(_monster_anim):
		_monster_anim_name = ""
		_set_boss_anim("reaction_hit", 1.15)
		_monster_anim.seek(0.0, true)

	if current_hp <= 0.0:
		_die()
	elif not _phase2_triggered and current_hp <= max_hp * 0.5:
		_phase2_triggered = true
		hunt_speed = 6.10
		patrol_speed = 3.75
		_play_roar_3d(0.0)
		GameManager.trigger_haptic(140, 1.0)
		GameManager.horror_pulse.emit(0.85)
		GameManager.push_notification(
			"FASE 2: AMARAH PENUNGGU!",
			"Entitas mengamuk dan bergerak lebih cepat! Sorot senter untuk stun sebelum menebas!",
			4.5
		)
	elif is_counter:
		GameManager.push_notification(
			Loc.t("boss_counter_title"),
			Loc.t("boss_counter_body"),
			2.2
		)
	elif was_recovering:
		GameManager.push_notification(
			"Regenerasi Digagalkan!",
			"Seranganmu memutus pemulihan Penunggu!",
			2.6
		)
	_update_healthbar_3d()
	return true


func receive_gunshot_hit(from_pos: Vector3) -> bool:
	if current_state == BossState.DEAD:
		return false
	if _dodge_cooldown <= 0.0 and randf() < _compute_dodge_chance("handgun"):
		_perform_boss_dodge(from_pos)
		return false
	var was_recovering: bool = _is_recovering or (current_state == BossState.RECOVER)
	var is_counter_gun: bool = (_counter_window_timer > 0.0)
	var dmg: float = 34.0 * (1.45 if is_counter_gun else 1.0)
	if is_counter_gun:
		_counter_window_timer = 0.0
		GameManager.push_notification(Loc.t("boss_counter_title"), Loc.t("boss_counter_body"), 2.2)
	current_hp = maxf(0.0, current_hp - dmg)
	_time_since_last_hit = 0.0
	_is_recovering = false
	_attack_windup_timer = 0.0
	_hit_react_timer = 0.62

	# Knockback mundur mulus (terbatas dalam arena radius 36m) + stagger jolt fisik
	var away: Vector3 = Vector3(global_position.x - from_pos.x, 0.0, global_position.z - from_pos.z)
	if away.length_squared() < 0.001:
		away = Vector3(0.0, 0.0, -1.0)
	away = away.normalized()
	var nx: float = global_position.x + away.x * 1.65
	var nz: float = global_position.z + away.z * 1.65
	var r2: float = nx * nx + nz * nz
	if r2 > 36.0 * 36.0:
		var scale_back: float = 36.0 / sqrt(r2)
		nx *= scale_back
		nz *= scale_back
	var target_pos: Vector3 = Vector3(nx, TerrainBuilder.height_at(nx, nz, false), nz)
	var kb_tw: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	kb_tw.tween_property(self, "global_position", target_pos, 0.18)
	if _body_pivot != null and is_instance_valid(_body_pivot):
		_body_pivot.scale = Vector3(1.07, 0.91, 1.07)
		kb_tw.tween_property(_body_pivot, "scale", Vector3.ONE, 0.22)

	AudioManager.play_sfx("res://assets/audio/sfx/sfx_axe_boss_impact.ogg", -0.5, 0.06)
	_play_roar_3d(-0.8)
	GameManager.trigger_haptic(120, 0.95)
	GameManager.horror_pulse.emit(0.68)
	_trigger_hit_stop(0.065)

	if _monster_anim != null and is_instance_valid(_monster_anim):
		_monster_anim_name = ""
		_set_boss_anim("reaction_hit", 1.1)
		_monster_anim.seek(0.0, true)

	if current_hp <= 0.0:
		_die()
		return true
	current_state = BossState.STUNNED
	stun_timer = 4.5
	stun_cooldown = 2.0
	if not _phase2_triggered and current_hp <= max_hp * 0.5:
		_phase2_triggered = true
		hunt_speed = 6.10
		patrol_speed = 3.75
		_play_roar_3d(0.0)
		GameManager.push_notification(
			"FASE 2: AMARAH PENUNGGU!",
			"Tembakan melukai keras Penunggu! Gerakannya terhenti sesaat, bersiaplah karena ia makin liar!",
			4.2
		)
	elif was_recovering:
		GameManager.push_notification("Pemulihan Digagalkan!", "Tembakan telak memutus pemulihan Penunggu!", 3.2)
	else:
		GameManager.push_notification("Tembakan Telak!", "Penunggu terpental dan terhenti sesaat!", 3.2)
	_update_healthbar_3d()
	return true


func _play_death_once() -> void:
	if _monster_anim == null or not is_instance_valid(_monster_anim):
		return
	var anim_list: PackedStringArray = _monster_anim.get_animation_list()
	var chosen: String = ""
	for a: String in anim_list:
		if a.to_lower() == "death":
			chosen = a
			break
	if chosen.is_empty():
		for a: String in anim_list:
			if a.to_lower().contains("death"):
				chosen = a
				break
	if not chosen.is_empty():
		var anim_res: Animation = _monster_anim.get_animation(chosen)
		if anim_res != null:
			anim_res.loop_mode = Animation.LOOP_NONE
		_monster_anim_name = chosen
		_monster_anim.speed_scale = 1.0
		_monster_anim.play(chosen, 0.15)


func _die() -> void:
	Engine.time_scale = 1.0
	GameManager.trigger_haptic(180, 1.0)
	current_state = BossState.DEAD
	current_hp = 0.0
	_is_recovering = false
	_hit_react_timer = 0.0
	_play_death_once()
	if is_instance_valid(_hp_bar_root):
		_hp_bar_root.visible = false
	if is_instance_valid(_hit_interact):
		_hit_interact.visible = false
		_hit_interact.collision_layer = 0
	QuestManager.ch7_boss_defeated = true
	if QuestManager.ch5_handgun_found and QuestManager.ch7_handgun_ammo_found:
		AchievementManager.unlock("warisan_1996")
	boss_defeated.emit()
	QuestManager.quest_updated.emit()
	GameManager.horror_pulse.emit(0.75)
	_play_roar_3d(-0.5)
	GameManager.push_notification(
		"Penunggu Wono Peteng Tumbang!",
		"Ancaman terhenti! Nyalakan sisa Lentera dan aktifkan Altar Segel di tengah Pendopo.",
		5.5
	)


func _has_line_of_sight(from_pos: Vector3, to_pos: Vector3) -> bool:
	var w3d: World3D = get_world_3d()
	if w3d == null:
		return true
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	if space == null:
		return true
	if _los_query == null:
		_los_query = PhysicsRayQueryParameters3D.new()
		_los_query.collision_mask = 1
		_los_query.collide_with_areas = false
		_los_query.collide_with_bodies = true
	_los_query.from = from_pos
	_los_query.to = to_pos
	if _player != null and is_instance_valid(_player):
		_los_query.exclude = [_player.get_rid()]
	else:
		_los_query.exclude = []
	var hit: Dictionary = space.intersect_ray(_los_query)
	return hit.is_empty()


func can_detect_player() -> bool:
	if _player == null or _player.input_locked:
		return false
	var p_pos: Vector3 = _player.global_position
	var dx: float = global_position.x - p_pos.x
	var dz: float = global_position.z - p_pos.z
	var dist_sq: float = dx * dx + dz * dz
	var det_mult: float = GameManager.get_difficulty_ai_detection_multiplier()
	var flash_det: float = 26.0 * det_mult
	var walk_det: float = 16.5 * det_mult
	var near_det: float = 7.5 * det_mult
	var sneak_det: float = 4.5 * det_mult
	if GameManager.is_holding_breath:
		sneak_det *= 0.45
		near_det *= 0.55
	var max_det: float = flash_det if GameManager.flashlight_on else walk_det
	if dist_sq >= max_det * max_det:
		return false
	var dist_xz: float = sqrt(dist_sq)
	if GameManager.is_hiding and not GameManager.flashlight_on and (GameManager.is_holding_breath or dist_xz > 3.2):
		return false
	var horiz_speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	if _player.is_sneaking and not GameManager.flashlight_on and horiz_speed < 0.5 and dist_xz > sneak_det:
		return false
	var boss_eye: Vector3 = global_position + Vector3(0.0, 2.2, 0.0)
	var player_target: Vector3 = p_pos + Vector3(0.0, 1.15 if _player.is_sneaking else 1.65, 0.0)
	var has_los: bool = _has_line_of_sight(boss_eye, player_target)

	if _player.is_sneaking and not GameManager.flashlight_on:
		if not has_los:
			return false
		if horiz_speed < 0.5 and dist_xz > sneak_det:
			return false
	if GameManager.flashlight_on and has_los and dist_xz < flash_det:
		return true
	if not _player.is_sneaking and ((has_los and dist_xz < walk_det) or dist_xz < near_det):
		return true
	return false


func _trigger_stun() -> void:
	current_state = BossState.STUNNED
	stun_timer = 4.0
	stun_cooldown = 10.0
	flash_exposure = 0.0
	_attack_windup_timer = 0.0
	if _body_pivot != null and is_instance_valid(_body_pivot):
		_body_pivot.scale = Vector3.ONE
	_lose_sight_timer = 0.0
	_stun_notified = true
	AudioManager.play_sfx_3d(
		"res://assets/audio/sfx/ch7_flashlight_stun.ogg",
		global_position, -1.5, 42.0,
		"res://assets/audio/sfx/flashlight_click.ogg"
	)
	GameManager.horror_pulse.emit(0.45)
	GameManager.push_notification(
		"Entitas Tersilaukan!",
		"Penunggu Wono Peteng terhenti sesaat! Manfaatkan untuk menyalakan lentera atau sembunyi.",
		4.0
	)


func step_flashlight_stun_check(delta: float) -> void:
	if current_state == BossState.STUNNED or stun_cooldown > 0.0:
		flash_exposure = maxf(0.0, flash_exposure - delta * 1.2)
		return
	if not GameManager.flashlight_on or _player == null or _player.camera == null or _player.input_locked:
		flash_exposure = maxf(0.0, flash_exposure - delta * 0.9)
		return
	var cam_pos: Vector3 = _player.camera.global_position
	var boss_chest: Vector3 = global_position + Vector3(0.0, 1.85, 0.0)
	var delta_vec: Vector3 = boss_chest - cam_pos
	var dist_3d: float = delta_vec.length()
	var focused: bool = GameManager.is_flashlight_focused
	var max_stun_dist: float = 18.0 if focused else 12.0
	var min_dot: float = 0.81 if focused else 0.84
	var exposure_rate: float = 1.85 if focused else 1.0
	if dist_3d < max_stun_dist and dist_3d > 0.01:
		var cam_fwd: Vector3 = -_player.camera.global_transform.basis.z.normalized()
		var to_boss: Vector3 = delta_vec / dist_3d
		if cam_fwd.dot(to_boss) >= min_dot and _has_line_of_sight(cam_pos, boss_chest):
			flash_exposure += delta * exposure_rate
			if flash_exposure >= 1.5:
				_trigger_stun()
			return
	flash_exposure = maxf(0.0, flash_exposure - delta * 0.9)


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
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 4.8))
	return dist


func _pick_farthest_patrol_point() -> Vector3:
	if _patrol_points.is_empty():
		return Vector3(-22.0, TerrainBuilder.height_at(-22.0, -18.0, false), -18.0)
	if _player == null:
		return _patrol_points[0]
	var best: Vector3 = _patrol_points[0]
	var best_d2: float = -1.0
	for pt: Vector3 in _patrol_points:
		var d2: float = Vector2(pt.x - _player.global_position.x, pt.z - _player.global_position.z).length_squared()
		if d2 > best_d2:
			best_d2 = d2
			best = pt
	return best


func _play_roar_3d(volume_db: float = -2.5, fallback_sfx: String = "res://assets/audio/sfx/seal_ritual_drone.ogg") -> void:
	AudioManager.play_sfx_3d(
		"res://assets/audio/sfx/ch7_boss_roar.ogg",
		global_position, volume_db, 50.0,
		fallback_sfx
	)


func _process(delta: float) -> void:
	if current_state == BossState.DEAD:
		return

	_update_healthbar_3d()

	if GameManager.state != GameManager.GameState.PLAYING or _player == null or _player.input_locked:
		return

	_anim_time += delta
	stun_cooldown = maxf(0.0, stun_cooldown - delta)
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	if poison_timer > 0.0 and current_state != BossState.DEAD:
		poison_timer = maxf(0.0, poison_timer - delta)
		_time_since_last_hit = 0.0
		_is_recovering = false
		current_hp = maxf(0.0, current_hp - poison_dps * delta)
		if current_hp <= 0.0:
			_die()
			return
	_hit_react_timer = maxf(0.0, _hit_react_timer - delta)
	_roar_cooldown = maxf(0.0, _roar_cooldown - delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_counter_window_timer = maxf(0.0, _counter_window_timer - delta)
	_recover_sfx_timer = maxf(0.0, _recover_sfx_timer - delta)

	# Regenerasi HP otomatis hanya saat keluar dari pertarungan (PATROL/RECOVER >= 7.0 detik) atau pelan saat RETREAT
	if current_hp < max_hp and current_state != BossState.STUNNED and _hit_react_timer <= 0.0:
		_time_since_last_hit += delta
		var can_regen_idle: bool = (_time_since_last_hit >= 7.0 and (current_state == BossState.PATROL or current_state == BossState.RECOVER))
		var can_regen_retreat: bool = (current_state == BossState.RETREAT and _time_since_last_hit >= 2.0)
		if can_regen_idle or can_regen_retreat:
			_is_recovering = true
			if can_regen_idle and current_state == BossState.PATROL:
				current_state = BossState.RECOVER
			var regen_rate: float = 4.6 if can_regen_idle else 2.2
			current_hp = minf(max_hp, current_hp + regen_rate * delta)
			if _recover_sfx_timer <= 0.0:
				_recover_sfx_timer = 3.8
				_play_roar_3d(-8.0, "res://assets/audio/sfx/ghost_whisper_far.ogg")
			if current_hp >= max_hp:
				_is_recovering = false
				if current_state == BossState.RECOVER:
					current_state = BossState.PATROL
		else:
			_is_recovering = false
	else:
		_is_recovering = false

	# Stagger sejenak saat terkena tebasan kapak
	if _hit_react_timer > 0.0:
		if _monster_anim != null and is_instance_valid(_monster_anim):
			_set_boss_anim("reaction_hit", 1.15)
		return

	# Efek animasi mata saat normal vs stunned
	if _eye_mat != null:
		if current_state == BossState.STUNNED:
			if _last_eye_mode != 2:
				_eye_mat.emission = Color(1.0, 0.92, 0.58)
				_last_eye_mode = 2
				_eye_blink_accum = 0.06
			_eye_blink_accum += delta
			if _eye_blink_accum >= 0.05:
				_eye_blink_accum = 0.0
				_last_eye_energy = 1.6 + (0.5 + 0.5 * sin(_anim_time * 24.0)) * 3.8
				_eye_mat.emission_energy_multiplier = _last_eye_energy
		elif _is_recovering:
			if _last_eye_mode != 1:
				_eye_mat.emission = Color(0.32, 0.95, 0.45)
				_last_eye_mode = 1
				_eye_blink_accum = 0.06
			_eye_blink_accum += delta
			if _eye_blink_accum >= 0.05:
				_eye_blink_accum = 0.0
				_last_eye_energy = 2.8 + (0.5 + 0.5 * sin(_anim_time * 10.0)) * 2.2
				_eye_mat.emission_energy_multiplier = _last_eye_energy
		else:
			var target_e: float = 3.8 + flash_exposure * 2.2
			if _last_eye_mode != 0:
				_eye_mat.emission = Color(0.95, 0.16, 0.12)
				_last_eye_mode = 0
			if absf(target_e - _last_eye_energy) > 0.02:
				_last_eye_energy = target_e
				_eye_mat.emission_energy_multiplier = target_e

	# Cek stun senter hanya saat senter menyala atau exposure masih aktif
	if GameManager.flashlight_on or flash_exposure > 0.001:
		step_flashlight_stun_check(delta)

	var p_pos: Vector3 = _player.global_position
	var dist_xz: float = Vector2(global_position.x - p_pos.x, global_position.z - p_pos.z).length()

	match current_state:
		BossState.STUNNED:
			stun_timer -= delta
			if _body_pivot != null and is_instance_valid(_body_pivot):
				_body_pivot.position.y = -0.18 + sin(_anim_time * 22.0) * 0.04
				_body_pivot.rotation.z = sin(_anim_time * 18.0) * 0.08
			if stun_timer <= 0.0:
				_stun_notified = false
				current_state = BossState.RETREAT
				_retreat_timer = 2.8
				if _body_pivot != null and is_instance_valid(_body_pivot):
					_body_pivot.rotation.z = 0.0
		BossState.RETREAT:
			_retreat_timer -= delta
			var away_pt: Vector3 = _pick_farthest_patrol_point()
			_move_toward_xz(away_pt, patrol_speed * 1.35 * GameManager.get_enemy_speed_multiplier("ch7_boss"), delta)
			if _retreat_timer <= 0.0:
				current_state = BossState.PATROL
		BossState.RECOVER:
			if dist_xz < 5.0 and can_detect_player():
				_is_recovering = false
				current_state = BossState.HUNT
			elif current_hp >= max_hp:
				_is_recovering = false
				current_state = BossState.PATROL
		BossState.HUNT:
			if can_detect_player():
				_lose_sight_timer = 0.0
			else:
				_lose_sight_timer += delta
			if _attack_windup_timer > 0.0:
				_attack_windup_timer -= delta
				_move_toward_xz(p_pos, hunt_speed * 0.25 * GameManager.get_enemy_speed_multiplier("ch7_boss"), delta)
				if _eye_mat != null and _last_eye_mode != 3:
					_last_eye_mode = 3
					_last_eye_energy = 7.5
					_eye_mat.emission = Color(1.0, 0.14, 0.08)
					_eye_mat.emission_energy_multiplier = 7.5
				if _body_pivot != null and is_instance_valid(_body_pivot):
					_body_pivot.scale = Vector3(1.04, 1.08, 1.04)
				if _attack_windup_timer <= 0.0:
					if _body_pivot != null and is_instance_valid(_body_pivot):
						_body_pivot.scale = Vector3.ONE
					if dist_xz <= 2.95:
						_attack_cooldown = 4.2 if _phase2_triggered else 4.6
						current_state = BossState.RETREAT
						_retreat_timer = 3.0 if _phase2_triggered else 3.5
						_play_roar_3d(-1.0, "res://assets/audio/sfx/jumpscare_guardian_ch2.ogg")
						if attack_strike_requested.get_connections().size() > 0:
							attack_strike_requested.emit(34.0, "Serangan Wujud Asli Penunggu Wono Peteng", global_position)
						else:
							GameManager.apply_damage(34.0, "Serangan Wujud Asli Penunggu Wono Peteng")
					else:
						_attack_cooldown = 2.4
						AudioManager.play_sfx_3d("res://assets/audio/sfx/axe_draw.ogg", global_position, -3.5, 22.0)
			else:
				_move_toward_xz(p_pos, hunt_speed * GameManager.get_enemy_speed_multiplier("ch7_boss"), delta)
				if _roar_cooldown <= 0.0:
					_roar_cooldown = randf_range(11.0, 16.0)
					_play_roar_3d(-3.0)
				if dist_xz < 2.65 and _attack_cooldown <= 0.0:
					_attack_windup_timer = 0.42
					_play_roar_3d(-3.5)
					GameManager.trigger_haptic(28, 0.55)
				elif _lose_sight_timer > 2.5:
					_last_known_pos = _player.global_position
					_has_last_known = true
					_investigate_timer = 5.5
					current_state = BossState.PATROL
		BossState.PATROL:
			if _scan_pause > 0.0:
				_scan_pause -= delta
				_set_boss_anim("mutant_idle", 0.95)
			elif _has_last_known and _investigate_timer > 0.0:
				_investigate_timer -= delta
				var d_lk: float = _move_toward_xz(_last_known_pos, patrol_speed * 1.18 * GameManager.get_enemy_speed_multiplier("ch7_boss"), delta)
				if d_lk < 2.2:
					_has_last_known = false
					_scan_pause = 1.6
			elif _patrol_points.size() > 0:
				var wp: Vector3 = _patrol_points[_patrol_index]
				var d_wp: float = _move_toward_xz(wp, patrol_speed * GameManager.get_enemy_speed_multiplier("ch7_boss"), delta)
				if d_wp < 2.2:
					# Pilih titik patroli secara dinamis (prioritaskan area dekat pemain/suara, bukan putaran kaku)
					var best_idx: int = randi() % _patrol_points.size()
					if best_idx == _patrol_index and _patrol_points.size() > 1:
						best_idx = (best_idx + 1) % _patrol_points.size()
					if _player != null and is_instance_valid(_player) and randf() < 0.55:
						var best_d_sq: float = 999999.0
						var p_pos_w: Vector3 = _player.global_position
						for wi: int in range(_patrol_points.size()):
							if wi == _patrol_index:
								continue
							var dd_sq: float = _patrol_points[wi].distance_squared_to(p_pos_w)
							if dd_sq < best_d_sq:
								best_d_sq = dd_sq
								best_idx = wi
					_patrol_index = best_idx
					_scan_pause = randf_range(0.6, 1.8)
			if can_detect_player():
				_last_known_pos = _player.global_position
				_has_last_known = true
				current_state = BossState.HUNT
				_lose_sight_timer = 0.0
				if _roar_cooldown <= 0.0:
					_roar_cooldown = randf_range(11.0, 16.0)
					_play_roar_3d(-2.2)

	if _monster_anim != null and is_instance_valid(_monster_anim):
		if current_state == BossState.STUNNED:
			_set_boss_anim("reaction_hit", 1.0)
		elif current_state == BossState.RECOVER:
			_set_boss_anim("scream", 0.72)
		elif current_state == BossState.HUNT:
			_set_boss_anim("run", 1.35)
		elif current_state == BossState.RETREAT:
			_set_boss_anim("run", 1.05)
		else:
			_set_boss_anim("run", 0.65)
	if dist_xz <= 38.0:
		if _body_pivot != null and is_instance_valid(_body_pivot) and current_state != BossState.STUNNED:
			if _monster_anim == null:
				_body_pivot.position.y = sin(_anim_time * (5.2 if current_state == BossState.HUNT else 2.4)) * 0.08
			if absf(_body_pivot.rotation.z) > 0.001:
				_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 6.0))
		if _head_pivot != null and is_instance_valid(_head_pivot):
			_head_pivot.rotation.z = sin(_anim_time * 1.9) * 0.09


func _exit_tree() -> void:
	if Engine.time_scale < 0.99:
		Engine.time_scale = 1.0
	if GameManager.noise_emitted.is_connected(_on_noise_emitted):
		GameManager.noise_emitted.disconnect(_on_noise_emitted)


func _on_noise_emitted(pos: Vector3, radius: float, source_type: String) -> void:
	if current_state == BossState.DEAD or current_state == BossState.STUNNED or current_state == BossState.RETREAT:
		return
	if GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7:
		return
	var d_xz: float = Vector2(pos.x - global_position.x, pos.z - global_position.z).length()
	var hear_r: float = maxf(radius, 30.0) if source_type == "distraction_stone" else radius
	if d_xz > hear_r:
		return
	if current_state == BossState.PATROL or current_state == BossState.RECOVER or (current_state == BossState.HUNT and source_type == "distraction_stone" and not can_detect_player()):
		_last_known_pos = pos
		_has_last_known = true
		_investigate_timer = 7.0 if source_type == "distraction_stone" else 4.5
		_scan_pause = 0.0
		_is_recovering = false
		current_state = BossState.PATROL
		if source_type == "distraction_stone":
			_play_roar_3d(-6.0)


func _trigger_hit_stop(duration_sec: float) -> void:
	if not is_inside_tree():
		return
	Engine.time_scale = 0.14
	var t: SceneTreeTimer = get_tree().create_timer(duration_sec, true, false, true)
	t.timeout.connect(func() -> void:
		Engine.time_scale = 1.0
	)
