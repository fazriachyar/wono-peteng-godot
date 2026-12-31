class_name PlayerController
extends CharacterBody3D

signal target_changed(target: Interactable)
signal phone_toggle_requested()
signal map_toggle_requested()
signal equipment_changed()

const WALK_SPEED: float = 3.1
const SPRINT_SPEED: float = 7.4
const SNEAK_SPEED: float = 1.35
const GRAVITY: float = 20.0
const CAMERA_HEIGHT: float = 1.63
const SNEAK_CAMERA_HEIGHT: float = 1.08

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay

var character_model: Node3D = null
var _character_root: Node3D = null
var equipment_rig: EquipmentRig = null
var _flashlight_fill: OmniLight3D = null
var _flashlight_spill: SpotLight3D = null
var _hand_soft_light: OmniLight3D = null
var _phone_screen_light: OmniLight3D = null
var _phone_open: bool = false
var _phone_emergency_light_on: bool = false
var input_locked: bool = false

var _pitch: float = 0.0
var _bob_time: float = 0.0
var _idle_time: float = 0.0
var _step_timer: float = 0.0
var _virtual_move: Vector2 = Vector2.ZERO
var _virtual_sprint: bool = false
var sprint_disabled: bool = false
var _tps_world_body_yaw: float = 0.0
var _tps_body_yaw_ready: bool = false
const AXE_ATTACK_COOLDOWN: float = 1.25
const GOLOK_ATTACK_COOLDOWN: float = 0.52
const KAYU_SAKTI_ATTACK_COOLDOWN: float = 0.85
const BELATI_KARAT_ATTACK_COOLDOWN: float = 0.48

var _stamina_exhausted: bool = false
var _melee_cooldown_timer: float = 0.0
var _melee_cooldown_max: float = 1.25
var _handgun_fire_cd: float = 0.0
var _hunger_breath_timer: float = 4.0
var _wood_creak_cooldown: float = 0.0
var _water_ripple_pos: Vector3 = Vector3(0.0, -100.0, 0.0)
var _water_ripple_age: float = 10.0
var _water_ripple_strength: float = 0.0
var _indoor_check_timer: float = 0.0
var _is_indoors: bool = false
var is_sneaking: bool = false
var _virtual_hold_breath: bool = false
var _virtual_focus_flashlight: bool = false
var _breath_gasp_cd: float = 0.0
var _hide_spot_node: Node3D = null
var _hide_return_pos: Vector3 = Vector3.ZERO
var _focus_blend: float = 0.0
var _base_camera_fov: float = 75.0
var _current_cam_height: float = CAMERA_HEIGHT
var _current_target: Interactable = null
var _shake_strength: float = 0.0
var _base_fov: float = 70.0
var _low_batt_click_cd: float = 0.0
var _prewarming: bool = false
var _step_col: KinematicCollision3D = KinematicCollision3D.new()
var _interact_check_accum: float = 0.0
var _last_flashlight_on: bool = false
var _was_on_floor: bool = true
var _gp_r2_held: bool = false
var _gp_l2_held: bool = false
var _gp_quick_slot_idx: int = 0
var _air_fall_speed: float = 0.0
var _land_dip: float = 0.0
var _fl_lag_yaw: float = 0.0
var _fl_lag_pitch: float = 0.0
var _last_fl_dim_mult: float = -1.0
var _last_fl_warm_t: float = -1.0
var _last_fl_base_energy: float = -1.0
var _fl_flicker_timer: float = 0.0
var _fl_flicker_cd: float = 1.2
var _fl_flicker_dip: float = 1.0
var _fl_horror_tint: float = 0.0
var _los_query: PhysicsRayQueryParameters3D = null
var _los_exclude: Array[RID] = []

# Third-Person Mode (Resident Evil 4 Remake over-the-shoulder)
const BIMA_TPS_GLB_PATH: String = "res://assets/models/bima_tps.glb"
const BIMA_EXTRA_ANIMS_GLB_PATH: String = "res://assets/models/bima_extra_anims.glb"
var is_climbing_ladder: bool = false
var _pending_stone_throw: bool = false
var _pending_stone_throw_phase: int = 0
var _pending_stone_throw_timer: float = 0.0
var _tps_root: Node3D = null
var _tps_model: Node3D = null
var _tps_anim: AnimationPlayer = null
var _tps_skeleton: Skeleton3D = null
var _tps_right_att: BoneAttachment3D = null
var _tps_left_att: BoneAttachment3D = null
var _tps_sockets: Dictionary = {}
var _tps_phone_holder: Node3D = null
var _tps_flashlight_muzzle: Marker3D = null
var _tps_shoulder_flashlight: Node3D = null
var _tps_shoulder_flashlight_muzzle: Marker3D = null
var _tps_blend: float = 0.0
const SHOULDER_FLASHLIGHT_PATH: String = "res://assets/models/equipment/shoulder_flashlight.glb"
var _tps_backpack: Node3D = null
var _tps_muzzle_light: OmniLight3D = null
var _tps_muzzle_timer: float = 0.0
var _fps_muzzle_flash: Node3D = null
var _tps_muzzle_flash: Node3D = null
var _fps_muzzle_base_scale: float = 1.0
var _tps_muzzle_base_scale: float = 1.0
var _muzzle_flash_timer: float = 0.0
const MUZZLE_FLASH_DURATION: float = 0.075
var _muzzle_star_mat: StandardMaterial3D = null
var _muzzle_jet_mat: StandardMaterial3D = null
var _fps_recoil_pitch: float = 0.0
var _fps_recoil_pitch_vel: float = 0.0
var _fps_recoil_roll: float = 0.0
var _fps_recoil_kick_y: float = 0.0
var _fps_recoil_kick_z: float = 0.0
var _fps_recoil_fov: float = 0.0
var _tps_current_anim: StringName = &""
var _tps_action_timer: float = 0.0
var _tps_action_cancellable_after: float = 0.0
var _tps_was_sprinting: bool = false
var _tps_was_sneaking: bool = false
var _tps_was_airborne: bool = false
var _tps_peak_fall_speed: float = 0.0
var _tps_idle_alt_timer: float = 6.0
var _tps_mesh_yaw_offset: float = 0.0
var _tps_cam_query: PhysicsRayQueryParameters3D = null
var _tps_cam_dist_cur: float = 1.28
var _tps_cam_right_cur: float = 0.44
var _tps_cam_up_cur: float = 0.02
var _tps_sway_x: float = 0.0
var _step_foot_alt: bool = false
var _bima_cloth_mats: Array[ShaderMaterial] = []
var _bima_skin_mats: Array[ShaderMaterial] = []
var _cloth_wind_cur: float = 0.60
var _cloth_speed_cur: float = 0.0
var _cloth_jolt_cur: float = 0.0
var _cloth_rain_cur: float = 0.0


func _ready() -> void:
	# Jalankan _process setelah EquipmentRig (priority 10) agar posisi SpotLight3D sinkron dengan bone tangan di frame yang sama
	process_priority = 20
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.25
	safe_margin = 0.02
	_base_fov = camera.fov
	camera.near = 0.045
	_update_camera_far()
	# Kecualikan Visual Layer 3 (mesh kepala & wajah standing_man) agar kamera FPS tidak terhalang,
	# namun bayangan tubuh/kepala tetap jatuh di tanah dan tetap terlihat oleh MenuCamera saat cutscene.
	camera.set_cull_mask_value(3, false)
	# Layer 1 (World/Dinding) + Layer 3 (Interactable) agar raycast TIDAK tembus dinding!
	interact_ray.collision_mask = 5
	call_deferred("_apply_polhut_uniform")

	# Sorotan senter natural & terfokus (hotspot tajam + spill lembut di pinggiran, tidak terlalu menyebar!)
	flashlight.visible = GameManager.flashlight_on
	flashlight.shadow_enabled = not GameManager.quality_low
	flashlight.light_color = Color(1.0, 0.97, 0.92)
	flashlight.light_energy = 11.5
	flashlight.light_specular = 0.36
	flashlight.spot_range = 46.0
	flashlight.spot_angle = 26.0
	flashlight.spot_attenuation = 0.85
	flashlight.spot_angle_attenuation = 0.28
	flashlight.distance_fade_enabled = false
	# Kecualikan Visual Layer 2 & 3 (tubuh pemain & equipment FPS) agar tangan/senter tidak silau atau memblokir cahaya!
	flashlight.light_cull_mask = 0xFFFFFFF9

	# Outer lens spill bulat lembut (mengikuti rotasi flashlight secara otomatis sebagai child)
	_flashlight_spill = SpotLight3D.new()
	_flashlight_spill.name = "FlashlightOuterSpill"
	_flashlight_spill.light_color = Color(0.99, 0.95, 0.88)
	_flashlight_spill.light_energy = 2.20
	_flashlight_spill.light_specular = 0.25
	_flashlight_spill.spot_range = 24.0
	_flashlight_spill.spot_angle = 44.0
	_flashlight_spill.spot_attenuation = 1.35
	_flashlight_spill.spot_angle_attenuation = 1.25
	_flashlight_spill.shadow_enabled = false
	_flashlight_spill.light_cull_mask = 0xFFFFFFF9
	_flashlight_spill.visible = GameManager.flashlight_on
	flashlight.add_child(_flashlight_spill)

	# Bounce light sangat tipis di jarak sangat dekat agar siluet di dekat pemain tetap natural tanpa menerangi seluruh ruangan
	_flashlight_fill = OmniLight3D.new()
	_flashlight_fill.name = "FlashlightCloseFill"
	_flashlight_fill.position = Vector3(0.0, 0.0, -1.10)
	_flashlight_fill.light_color = Color(0.96, 0.91, 0.82)
	_flashlight_fill.light_energy = 0.45
	_flashlight_fill.omni_range = 4.2
	_flashlight_fill.omni_attenuation = 1.60
	_flashlight_fill.shadow_enabled = false
	_flashlight_fill.light_cull_mask = 0xFFFFFFF9
	_flashlight_fill.visible = GameManager.flashlight_on
	camera.add_child(_flashlight_fill)

	# Cahaya lembut khusus tubuh/tangan (Layer 2 saja) agar tetap terbaca natural di gua gelap tanpa overexposure
	_hand_soft_light = OmniLight3D.new()
	_hand_soft_light.name = "HandSoftLight"
	_hand_soft_light.position = Vector3(-0.15, 0.25, -0.20)
	_hand_soft_light.light_color = Color(0.94, 0.88, 0.80)
	_hand_soft_light.light_energy = 0.22
	_hand_soft_light.omni_range = 1.8
	_hand_soft_light.shadow_enabled = false
	_hand_soft_light.light_cull_mask = 2
	camera.add_child(_hand_soft_light)

	# Cahaya layar HP jarak dekat (aktif saat HP dibuka atau sebagai penerangan darurat saat baterai senter 0%)
	_phone_screen_light = OmniLight3D.new()
	_phone_screen_light.name = "PhoneScreenLight"
	_phone_screen_light.position = Vector3(-0.22, -0.16, -0.35)
	_phone_screen_light.light_color = Color(0.74, 0.86, 1.0)
	_phone_screen_light.light_energy = 0.92
	_phone_screen_light.omni_range = 5.4
	_phone_screen_light.omni_attenuation = 1.45
	_phone_screen_light.shadow_enabled = false
	_phone_screen_light.light_cull_mask = 0xFFFFFFF9
	_phone_screen_light.visible = false
	camera.add_child(_phone_screen_light)

	_character_root = get_node_or_null("CharacterRoot") as Node3D
	character_model = get_node_or_null("CharacterRoot/CharacterModel") as Node3D
	equipment_rig = get_node_or_null("EquipmentRig") as EquipmentRig
	if equipment_rig == null:
		equipment_rig = EquipmentRig.new()
		equipment_rig.name = "EquipmentRig"
		add_child(equipment_rig)
	equipment_rig.setup_rig(character_model)
	if GameManager.flashlight_on:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.FLASHLIGHT)

	GameManager.horror_pulse.connect(_on_horror_pulse)
	GameManager.chapter_changed.connect(_on_chapter_changed)
	GameManager.graphics_settings_changed.connect(_on_graphics_settings_changed)
	GameManager.player_damaged.connect(_on_player_damaged)
	_tps_blend = 1.0 if GameManager.third_person_camera else 0.0
	_apply_flashlight_state()
	_sync_camera_perspective()
	call_deferred("_prewarm_equipment_shaders")


func _update_camera_far() -> void:
	if camera == null:
		return
	var is_mob_cam: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var base_far: float = 62.0 if GameManager.gfx_low_fx else (96.0 if GameManager.quality_low else (112.0 if is_mob_cam else 150.0))
	var in_kalirejo_vista: bool = (
		(GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and (GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA or GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS))
		or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5
	)
	camera.far = maxf(base_far, 920.0) if in_kalirejo_vista else base_far


func _on_graphics_settings_changed() -> void:
	_update_camera_far()
	_sync_camera_perspective()
	_apply_flashlight_state()


func _apply_flashlight_state() -> void:
	if _prewarming:
		return
	var on: bool = GameManager.flashlight_on
	_last_flashlight_on = on
	_last_fl_dim_mult = -1.0
	_last_fl_warm_t = -1.0
	_last_fl_base_energy = -1.0
	var single_light: bool = GameManager.gfx_low_fx
	var is_mob: bool = OS.has_feature("android") or OS.has_feature("mobile")
	flashlight.visible = on
	flashlight.shadow_enabled = GameManager.gfx_shadows_enabled and not GameManager.quality_low and not is_mob
	flashlight.spot_angle = 27.0 if single_light else 26.0
	flashlight.spot_angle_attenuation = 0.28
	flashlight.spot_attenuation = 0.85
	flashlight.spot_range = 46.0
	if _flashlight_spill != null:
		_flashlight_spill.visible = on and not single_light
	# Di Android/mobile, konsolidasi lampu senter (matikan fill omni light agar bebas thermal throttling di 8s Gen 4)
	if _flashlight_fill != null:
		_flashlight_fill.visible = on and not single_light and not is_mob
	if _hand_soft_light != null:
		_hand_soft_light.visible = not single_light
	if on:
		_phone_emergency_light_on = false
	_update_phone_screen_light()


func _prewarm_equipment_shaders() -> void:
	if not is_inside_tree():
		return
	_prewarming = true
	if equipment_rig != null:
		equipment_rig.begin_prewarm()
	# Pre-warm SpotLight3D (dan spill/fill jika bukan mode Hemat) agar GLES3 mengompilasi shader saat Main Menu
	flashlight.visible = true
	flashlight.light_energy = 0.001
	if not GameManager.gfx_low_fx:
		if _flashlight_spill != null:
			_flashlight_spill.visible = true
			_flashlight_spill.light_energy = 0.001
		if _flashlight_fill != null:
			_flashlight_fill.visible = true
			_flashlight_fill.light_energy = 0.001
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_prewarming = false
	if equipment_rig != null:
		equipment_rig.end_prewarm()
	flashlight.light_energy = 12.2 if GameManager.gfx_low_fx else 11.5
	if _flashlight_spill != null:
		_flashlight_spill.light_energy = 2.20
	if _flashlight_fill != null:
		_flashlight_fill.light_energy = 0.45
	_apply_flashlight_state()


func _on_chapter_changed(_new_chapter: GameManager.ChapterId) -> void:
	_update_camera_far()
	if GameManager.is_loading_save:
		return
	if equipment_rig != null:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.FLASHLIGHT if GameManager.flashlight_on else EquipmentRig.RightEquip.NONE)
	equipment_changed.emit()


func has_axe() -> bool:
	return QuestManager.ch1_axe_collected or int(GameManager.current_chapter) >= 2 or GameManager.current_day >= 2 or GameManager.god_mode_enabled


func is_axe_equipped() -> bool:
	return equipment_rig != null and equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.AXE


func has_golok() -> bool:
	return QuestManager.ch2_golok_collected or GameManager.god_mode_enabled


func is_golok_equipped() -> bool:
	return equipment_rig != null and equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.GOLOK


func has_kayu_sakti() -> bool:
	return QuestManager.ch2_kayu_sakti_collected or GameManager.god_mode_enabled


func is_kayu_sakti_equipped() -> bool:
	return equipment_rig != null and equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.KAYU_SAKTI


func has_belati_karat() -> bool:
	return QuestManager.ch2_belati_karat_collected or GameManager.god_mode_enabled


func is_belati_karat_equipped() -> bool:
	return equipment_rig != null and equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.BELATI_KARAT


func has_any_melee() -> bool:
	return has_axe() or has_golok() or has_kayu_sakti() or has_belati_karat()


func is_melee_equipped() -> bool:
	return is_axe_equipped() or is_golok_equipped() or is_kayu_sakti_equipped() or is_belati_karat_equipped()


func get_active_melee_weapon() -> String:
	if is_belati_karat_equipped():
		return "belati_karat"
	if is_kayu_sakti_equipped():
		return "kayu_sakti"
	if is_golok_equipped():
		return "golok"
	return "axe"


func is_melee_on_cooldown() -> bool:
	return _melee_cooldown_timer > 0.01


func get_melee_cooldown_ratio() -> float:
	if _melee_cooldown_timer <= 0.0:
		return 0.0
	return clampf(_melee_cooldown_timer / maxf(0.01, _melee_cooldown_max), 0.0, 1.0)


func start_melee_cooldown(weapon_id: String) -> void:
	if weapon_id == "belati_karat":
		_melee_cooldown_max = BELATI_KARAT_ATTACK_COOLDOWN
	elif weapon_id == "golok":
		_melee_cooldown_max = GOLOK_ATTACK_COOLDOWN
	elif weapon_id == "kayu_sakti":
		_melee_cooldown_max = KAYU_SAKTI_ATTACK_COOLDOWN
	else:
		_melee_cooldown_max = AXE_ATTACK_COOLDOWN
	_melee_cooldown_timer = _melee_cooldown_max


func try_melee_attack() -> bool:
	if input_locked or equipment_rig == null:
		return false
	if not is_melee_equipped():
		return false
	if is_melee_on_cooldown():
		return false
	var wid: String = get_active_melee_weapon()
	start_melee_cooldown(wid)
	equipment_rig.trigger_swing(true)
	_play_tps_action("melee_slash", 0.70, 2.20, 0.22)
	var pitch_var: float = 0.24 if wid == "belati_karat" else (0.16 if wid == "golok" else (-0.06 if wid == "kayu_sakti" else 0.10))
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -8.0, pitch_var)
	_trigger_haptic(14 if (wid == "kayu_sakti" or wid == "belati_karat") else (16 if wid == "golok" else 24))
	if _current_target != null and is_instance_valid(_current_target) and _current_target.can_interact():
		var aid: String = _current_target.action_id
		if aid == "ch7_seal_altar" or aid == "ch7_attack_boss" or aid.begins_with("ch7_attack_stalker_") or aid.begins_with("ch2_attack_monster_") or aid.begins_with("clear_yard_log_") or aid.begins_with("clear_patrol_log_") or aid.begins_with("clear_extra_log_"):
			_current_target.interact()
			_update_interact_target()
	return true


func has_handgun() -> bool:
	return QuestManager.is_handgun_usable_now()


func is_handgun_equipped() -> bool:
	return equipment_rig != null and equipment_rig.get_target_right_equip() == EquipmentRig.RightEquip.HANDGUN


func play_body_action(clip_name: String, duration: float = 0.85) -> void:
	if equipment_rig != null:
		equipment_rig.play_body_action(clip_name, duration)


func set_phone_open(opened: bool) -> void:
	_phone_open = opened
	if equipment_rig != null:
		equipment_rig.set_phone_open(opened)
	_update_phone_screen_light()
	if not GameManager.is_touch_mode() and not input_locked:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED)


func is_phone_open() -> bool:
	return _phone_open


func is_phone_emergency_light_on() -> bool:
	return _phone_emergency_light_on and not GameManager.flashlight_on


func _update_phone_screen_light() -> void:
	if _phone_screen_light == null or _prewarming:
		return
	var emergency_active: bool = _phone_emergency_light_on and not GameManager.flashlight_on
	_phone_screen_light.visible = _phone_open or emergency_active
	_phone_screen_light.light_energy = 0.92 if emergency_active else 0.68
	_phone_screen_light.omni_range = 5.4 if emergency_active else 4.2


func _on_horror_pulse(intensity: float) -> void:
	var scale_shake: float = clampf(GameManager.camera_shake_scale, 0.0, 1.0)
	_shake_strength = maxf(_shake_strength, clampf(intensity, 0.0, 1.0) * 0.48 * scale_shake)
	if intensity >= 0.35:
		_trigger_haptic(55 if intensity >= 0.65 else 28)
	GameManager.trigger_haptic(int(clampf(intensity * 95.0, 28.0, 110.0)), clampf(intensity * 0.85, 0.35, 0.95))


func add_camera_punch(trauma: float) -> void:
	if trauma >= 0.42 and GameManager.third_person_camera:
		_play_tps_action("dodge_back", 0.92, 1.90, 0.25)
	var scale_shake: float = clampf(GameManager.camera_shake_scale, 0.0, 1.0)
	if scale_shake <= 0.02:
		return
	_shake_strength = maxf(_shake_strength, clampf(trauma, 0.0, 0.65) * scale_shake)


func _input(event: InputEvent) -> void:
	# Proses mouse-look sebelum GUI hit-test agar tombol HUD di tengah layar (mis. macOS fullscreen/Retina) tidak pernah menelan InputEventMouseMotion
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if GameManager.state == GameManager.GameState.PLAYING and not input_locked and not _phone_open:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			rotate_look(-mm.relative.x * GameManager.look_sensitivity, -mm.relative.y * GameManager.look_sensitivity)


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or input_locked:
		return

	if event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			GameManager.notify_gamepad_activity(true, jb.device)
			if _phone_open:
				if jb.button_index == JOY_BUTTON_B or jb.button_index == JOY_BUTTON_START or jb.button_index == JOY_BUTTON_DPAD_UP:
					phone_toggle_requested.emit()
					get_viewport().set_input_as_handled()
				return
			if jb.button_index == JOY_BUTTON_DPAD_UP:
				phone_toggle_requested.emit()
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_DPAD_DOWN:
				map_toggle_requested.emit()
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_DPAD_LEFT:
				_gp_quick_slot_idx = wrapi(_gp_quick_slot_idx - 1, 0, 5)
				activate_quick_slot(_gp_quick_slot_idx)
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_DPAD_RIGHT:
				_gp_quick_slot_idx = wrapi(_gp_quick_slot_idx + 1, 0, 5)
				activate_quick_slot(_gp_quick_slot_idx)
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_B:
				toggle_sneak()
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				if is_belati_karat_equipped():
					toggle_belati_karat()
				elif is_kayu_sakti_equipped():
					toggle_kayu_sakti()
				elif is_golok_equipped():
					toggle_golok()
				elif is_handgun_equipped():
					toggle_handgun()
				else:
					toggle_axe()
				get_viewport().set_input_as_handled()
				return
			elif jb.button_index == JOY_BUTTON_RIGHT_STICK:
				toggle_flashlight()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventJoypadMotion:
		var jm_act: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(jm_act.axis_value) > 0.28:
			GameManager.notify_gamepad_activity(true, jm_act.device)

	if event is InputEventKey:
		var ek: InputEventKey = event
		if ek.pressed and not ek.echo:
			if ek.physical_keycode == KEY_P:
				phone_toggle_requested.emit()
				return
			elif ek.physical_keycode == KEY_M:
				map_toggle_requested.emit()
				return
			elif ek.physical_keycode == KEY_V:
				GameManager.toggle_third_person_camera()
				return

	if _phone_open:
		if event.is_action_pressed("pause"):
			phone_toggle_requested.emit()
		return

	if event is InputEventMouseButton and not GameManager.is_touch_mode():
		var mb: InputEventMouseButton = event
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			elif is_handgun_equipped():
				fire_handgun()
			elif is_melee_equipped():
				try_melee_attack()

	if event.is_action_pressed("flashlight"):
		toggle_flashlight()
	elif event.is_action_pressed("interact"):
		trigger_interact()
	elif event.is_action_pressed("use_item"):
		QuestManager.use_selected_consumable()
	elif event.is_action_pressed("pause"):
		GameManager.set_paused(true)
	elif event is InputEventKey:
		var ek2: InputEventKey = event
		if ek2.pressed and not ek2.echo:
			if ek2.physical_keycode == KEY_C or ek2.physical_keycode == KEY_CTRL:
				toggle_sneak()
			elif ek2.physical_keycode == KEY_Q:
				if is_belati_karat_equipped():
					toggle_belati_karat()
				elif is_kayu_sakti_equipped():
					toggle_kayu_sakti()
				elif is_golok_equipped():
					toggle_golok()
				else:
					toggle_axe()
			elif ek2.physical_keycode == KEY_R:
				if has_handgun():
					toggle_handgun()
			elif ek2.physical_keycode == KEY_G:
				throw_distraction_stone()
			elif ek2.physical_keycode >= KEY_1 and ek2.physical_keycode <= KEY_5:
				var qs_idx: int = ek2.physical_keycode - KEY_1
				activate_quick_slot(qs_idx)


func set_virtual_move(vec: Vector2) -> void:
	_virtual_move = vec.limit_length(1.0)


func set_virtual_sprint(active: bool) -> void:
	_virtual_sprint = active
	if active:
		is_sneaking = false


func is_stamina_exhausted() -> bool:
	return _stamina_exhausted


func set_sneaking(active: bool) -> void:
	is_sneaking = active
	if active:
		_virtual_sprint = false


func toggle_sneak() -> void:
	set_sneaking(not is_sneaking)


func set_virtual_hold_breath(active: bool) -> void:
	_virtual_hold_breath = active


func set_virtual_focus_flashlight(active: bool) -> void:
	_virtual_focus_flashlight = active


func throw_distraction_stone() -> bool:
	if GameManager.state != GameManager.GameState.PLAYING or input_locked or _phone_open or _pending_stone_throw:
		return false
	# Hanya boleh melempar batu saat sneak dalam kondisi diam (tidak berlari / sneak berjalan)
	if not is_sneaking or is_moving_input() or Vector2(velocity.x, velocity.z).length_squared() > 0.04:
		return false
	if GameManager.stone_throw_cooldown > 0.0:
		return false
	GameManager.stone_throw_cooldown = 4.0
	if GameManager.third_person_camera and _tps_anim != null and _tps_anim.has_animation(&"throw_object"):
		_tps_world_body_yaw = rotation.y
		_tps_body_yaw_ready = true
		# Tidak ada animasi crouch-throw: berdiri dulu dari crouch, lalu lempar batu
		if is_sneaking:
			is_sneaking = false
			_tps_was_sneaking = false
			_pending_stone_throw = true
			_pending_stone_throw_phase = 1
			_pending_stone_throw_timer = 0.28
			if _tps_anim.has_animation(&"pistol_kneel_to_stand"):
				_play_tps_action("pistol_kneel_to_stand", 0.34, 2.40, 0.0)
		else:
			_pending_stone_throw = true
			_pending_stone_throw_phase = 2
			_pending_stone_throw_timer = 0.46
			_play_tps_action("throw_object", 1.35, 2.45, 0.42)
		return true
	_release_distraction_stone_projectile()
	return true


func _release_distraction_stone_projectile() -> void:
	var cam_basis: Basis = camera.global_transform.basis
	var fwd: Vector3 = (-cam_basis.z).normalized()
	var throw_origin: Vector3 = camera.global_position + fwd * 0.55 + Vector3(0.0, -0.12, 0.0)
	if GameManager.third_person_camera:
		_tps_world_body_yaw = rotation.y
		_tps_body_yaw_ready = true
		if _tps_right_att != null and is_instance_valid(_tps_right_att):
			throw_origin = _tps_right_att.global_position + fwd * 0.28 + Vector3(0.0, 0.14, 0.0)
		else:
			throw_origin = global_position + Vector3(0.0, 1.35, 0.0) + fwd * 0.65
	var throw_vel: Vector3 = (fwd + Vector3(0.0, 0.34, 0.0)).normalized() * 14.5
	AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -15.0, 0.25)
	_trigger_haptic(14)
	GameManager.distraction_stone_thrown.emit(throw_origin, throw_vel)


func _update_pending_stone_throw(delta: float) -> void:
	if not _pending_stone_throw:
		return
	if GameManager.state != GameManager.GameState.PLAYING:
		_pending_stone_throw = false
		_pending_stone_throw_phase = 0
		return
	_pending_stone_throw_timer -= delta
	if _pending_stone_throw_timer > 0.0:
		return
	if _pending_stone_throw_phase == 1:
		_pending_stone_throw_phase = 2
		_pending_stone_throw_timer = 0.46
		_tps_world_body_yaw = rotation.y
		_tps_body_yaw_ready = true
		_play_tps_action("throw_object", 1.35, 2.45, 0.42)
	elif _pending_stone_throw_phase == 2:
		_pending_stone_throw = false
		_pending_stone_throw_phase = 0
		_release_distraction_stone_projectile()


func _on_player_damaged(amount: float, fatal: bool, _reason: String) -> void:
	if not GameManager.third_person_camera or _tps_anim == null:
		return
	if fatal:
		_pending_stone_throw = false
		_pending_stone_throw_phase = 0
		if _tps_anim.has_animation(&"dying_backwards"):
			_play_tps_action("dying_backwards", 1.85, 1.65, 0.0)
	elif amount >= 4.0 and _tps_anim.has_animation(&"hit_react"):
		_play_tps_action("hit_react", 0.92, 1.90, 0.44)


func set_climbing_ladder(active: bool) -> void:
	is_climbing_ladder = active


func play_climb_top() -> void:
	if _tps_anim != null and _tps_anim.has_animation(&"climb_top"):
		_play_tps_action("climb_top", 1.15, 2.25, 0.45)
	else:
		_play_tps_action("roll", 0.72, 1.85, 0.28)


func is_moving_input() -> bool:
	if _phone_open or input_locked:
		return false
	if _virtual_move.length_squared() > 0.008:
		return true
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back").length_squared() > 0.008


func rotate_look(yaw_delta: float, pitch_delta: float) -> void:
	if input_locked:
		return
	rotate_y(yaw_delta)
	_pitch = clampf(_pitch + pitch_delta, deg_to_rad(-78.0), deg_to_rad(78.0))
	head.rotation.x = clampf(_pitch + _fps_recoil_pitch, deg_to_rad(-78.0), deg_to_rad(84.0))
	_fl_lag_yaw = clampf(_fl_lag_yaw - yaw_delta * 0.55, -0.10, 0.10)
	_fl_lag_pitch = clampf(_fl_lag_pitch - pitch_delta * 0.45, -0.08, 0.08)
	if equipment_rig != null:
		equipment_rig.set_look_pitch(_pitch)
		equipment_rig.add_look_sway(yaw_delta, pitch_delta)


func is_shoulder_flashlight_mode() -> bool:
	return int(GameManager.current_chapter) >= int(GameManager.ChapterId.CHAPTER_2) and not GameManager.ch2_day_patrol_mode


func reset_after_cutscene() -> void:
	_virtual_move = Vector2.ZERO
	_virtual_sprint = false
	velocity = Vector3.ZERO
	_tps_action_timer = 0.0
	_tps_action_cancellable_after = 0.0
	_fps_recoil_pitch = 0.0
	_fps_recoil_pitch_vel = 0.0
	_fps_recoil_roll = 0.0
	_fps_recoil_kick_y = 0.0
	_fps_recoil_kick_z = 0.0
	_fps_recoil_fov = 0.0
	_muzzle_flash_timer = 0.0
	if _fps_muzzle_flash != null and is_instance_valid(_fps_muzzle_flash):
		_fps_muzzle_flash.visible = false
	if _tps_muzzle_flash != null and is_instance_valid(_tps_muzzle_flash):
		_tps_muzzle_flash.visible = false
	_tps_was_sprinting = false
	_tps_current_anim = &""
	if equipment_rig != null:
		equipment_rig.update_animation(0.016, false, false, _pitch, 0.0)
	if GameManager.third_person_camera and _tps_anim != null:
		var idle_clip: StringName = &"pistol_idle" if is_handgun_equipped() else (&"crouch_idle" if is_sneaking else &"idle")
		if _tps_anim.has_animation(idle_clip):
			_tps_anim.speed_scale = 1.0
			_tps_anim.play(idle_clip, 0.12)
			_tps_current_anim = idle_clip
	_sync_tps_equipment_visibility()


func toggle_flashlight() -> void:
	if not GameManager.flashlight_on and GameManager.flashlight_battery <= 1.0:
		_phone_emergency_light_on = not _phone_emergency_light_on
		_update_phone_screen_light()
		AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -11.0, 0.08)
		if _phone_emergency_light_on:
			GameManager.push_notification("Lampu Layar HP (Darurat)", "Penerangan redup jarak dekat (~5m). Cari baterai cadangan atau Getah Pinus.", 3.4)
		else:
			GameManager.push_notification("Lampu Layar HP Mati", "Baterai senter habis. Tekan lagi untuk cahaya layar HP darurat.", 2.6)
		equipment_changed.emit()
		return
	GameManager.flashlight_on = not GameManager.flashlight_on
	_apply_flashlight_state()
	if not is_shoulder_flashlight_mode() and equipment_rig != null:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.FLASHLIGHT if GameManager.flashlight_on else EquipmentRig.RightEquip.NONE)
	AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -8.0, 0.04)
	equipment_changed.emit()


func activate_quick_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= QuestManager.quick_slots.size():
		return
	var item_id: String = QuestManager.quick_slots[slot_idx]
	if item_id.is_empty():
		return
	if item_id == "flashlight":
		toggle_flashlight()
	elif item_id == "axe":
		toggle_axe()
	elif item_id == "golok":
		toggle_golok()
	elif item_id == "kayu_sakti":
		toggle_kayu_sakti()
	elif item_id == "belati_karat":
		toggle_belati_karat()
	elif item_id == "handgun":
		toggle_handgun()
	else:
		if QuestManager.use_consumable_by_id(item_id):
			play_body_action("Consume", 0.95)


func toggle_golok() -> void:
	if not has_golok():
		GameManager.push_notification("Belum Punya Golok", "Temukan Golok Pembalak di tanah sekitar Kamp Rimba Pembalak.", 3.5)
		return
	if is_golok_equipped():
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	else:
		if not is_shoulder_flashlight_mode():
			GameManager.flashlight_on = false
			_apply_flashlight_state()
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.GOLOK)
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -8.0, 0.14)
	equipment_changed.emit()


func toggle_kayu_sakti() -> void:
	if not has_kayu_sakti():
		return
	if is_kayu_sakti_equipped():
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	else:
		if not is_shoulder_flashlight_mode():
			GameManager.flashlight_on = false
			_apply_flashlight_state()
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.KAYU_SAKTI)
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -9.0, -0.08)
	equipment_changed.emit()


func toggle_belati_karat() -> void:
	if not has_belati_karat():
		return
	if is_belati_karat_equipped():
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	else:
		if not is_shoulder_flashlight_mode():
			GameManager.flashlight_on = false
			_apply_flashlight_state()
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.BELATI_KARAT)
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -7.0, 0.24)
	equipment_changed.emit()


func toggle_axe() -> void:
	if not has_axe():
		GameManager.push_notification("Belum Punya Kapak", "Ambil Kapak Dinas yang tergantung di dinding dapur Pos Sektor IV terlebih dahulu.", 3.5)
		return
	if is_axe_equipped():
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	else:
		if not is_shoulder_flashlight_mode():
			GameManager.flashlight_on = false
			_apply_flashlight_state()
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.AXE)
	AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -9.0, 0.06)
	equipment_changed.emit()


func toggle_handgun() -> void:
	if not has_handgun():
		if QuestManager.ch5_handgun_found and GameManager.current_chapter != GameManager.ChapterId.CHAPTER_7:
			GameManager.push_notification("Pistol Kosong", "Magasin 9mm belum ditemukan. Pistol Dinas hanya bisa dipakai di Bab 7.", 3.6)
		return
	if is_handgun_equipped():
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	else:
		if not is_shoulder_flashlight_mode():
			GameManager.flashlight_on = false
			_apply_flashlight_state()
		if equipment_rig != null:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.HANDGUN)
	AudioManager.play_sfx("res://assets/audio/sfx/sfx_handgun_rack.ogg", -6.0, 0.04)
	equipment_changed.emit()


func fire_handgun() -> void:
	if not has_handgun() or not is_handgun_equipped() or _handgun_fire_cd > 0.0:
		return
	if QuestManager.handgun_ammo <= 0:
		_handgun_fire_cd = 0.35
		AudioManager.play_sfx("res://assets/audio/sfx/sfx_handgun_dryfire.ogg", -5.0, 0.05)
		GameManager.push_notification("Magasin Kosong", "Seluruh 5 peluru 9mm telah habis terpakai.", 2.6)
		return
	_handgun_fire_cd = 0.58
	QuestManager.handgun_ammo -= 1
	AudioManager.play_sfx("res://assets/audio/sfx/sfx_handgun_shot.ogg", -1.5, 0.04)
	GameManager.trigger_haptic(95, 0.95)
	if equipment_rig != null:
		equipment_rig.trigger_handgun_recoil()
	if _tps_muzzle_light != null:
		_tps_muzzle_light.visible = true
		_tps_muzzle_timer = 0.06
	_trigger_handgun_muzzle_flash()
	if not GameManager.third_person_camera:
		# Sentakan recoil ke atas yang terasa tegas saat mode FPS (kamera/kepala mendongak & memantul balik)
		add_camera_punch(0.30)
		_fps_recoil_pitch = minf(_fps_recoil_pitch + deg_to_rad(5.8), deg_to_rad(14.0))
		_fps_recoil_pitch_vel = deg_to_rad(42.0)
		_fps_recoil_roll = (-1.0 if randf() < 0.5 else 1.0) * deg_to_rad(randf_range(1.6, 2.6))
		_fps_recoil_kick_y = 0.045
		_fps_recoil_kick_z = 0.055
		_fps_recoil_fov = 2.6
		rotate_look(randf_range(-0.008, 0.008), deg_to_rad(2.2))
	else:
		add_camera_punch(0.24)
		rotate_look(0.0, deg_to_rad(2.8))
	if camera != null:
		var origin: Vector3 = camera.global_position
		var forward: Vector3 = -camera.global_transform.basis.z
		QuestManager.handgun_fired.emit(origin, forward)
	QuestManager.inventory_updated.emit()
	equipment_changed.emit()


func unequip_right_item() -> void:
	if GameManager.flashlight_on and not is_shoulder_flashlight_mode():
		GameManager.flashlight_on = false
		_apply_flashlight_state()
	if equipment_rig != null:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
	equipment_changed.emit()


func force_unequip_all() -> void:
	_phone_open = false
	if GameManager.flashlight_on:
		GameManager.flashlight_on = false
		_apply_flashlight_state()
	if equipment_rig != null:
		equipment_rig.force_unequip_all()
	equipment_changed.emit()


func _exit_hide_spot(silent: bool = false) -> void:
	if not GameManager.is_hiding:
		return
	GameManager.is_hiding = false
	var spot_ref: Node3D = _hide_spot_node
	_hide_spot_node = null
	if spot_ref != null and is_instance_valid(spot_ref):
		global_position = Vector3(_hide_return_pos.x, global_position.y, _hide_return_pos.z)
	if not silent:
		AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -22.0, 0.08, "", 0.86)
		GameManager.push_notification("Keluar Persembunyian", "Kamu keluar dari tempat persembunyian.", 2.0)


func trigger_interact() -> void:
	if input_locked:
		return
	if GameManager.is_hiding:
		_exit_hide_spot(false)
		return
	if _current_target != null and is_instance_valid(_current_target) and _current_target.can_interact():
		if _current_target.action_id == "toggle_hide_spot":
			var spot_parent: Node3D = _current_target.get_parent() as Node3D
			_hide_return_pos = global_position
			_hide_spot_node = spot_parent
			if spot_parent != null:
				global_position = Vector3(spot_parent.global_position.x, global_position.y, spot_parent.global_position.z)
			GameManager.is_hiding = true
			is_sneaking = true
			GameManager.flashlight_on = false
			_apply_flashlight_state()
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -24.0, 0.08, "", 0.82)
			GameManager.push_notification("Bersembunyi", "Tahan Napas (X / NAPAS) saat sosok mendekat. Tekan Interaksi atau Lari untuk keluar.", 3.2)
			return
		var is_chop: bool = _current_target.action_id.begins_with("clear_yard_log_") or _current_target.action_id.begins_with("clear_patrol_log_") or _current_target.action_id.begins_with("clear_extra_log_")
		if (_current_target.action_id == "ch7_seal_altar" and QuestManager.is_ch7_lanterns_done()) or _current_target.action_id == "ch7_attack_boss" or _current_target.action_id.begins_with("ch7_attack_stalker_") or _current_target.action_id.begins_with("ch2_attack_monster_"):
			is_chop = true
		if is_chop and is_melee_on_cooldown():
			return
		var is_log_chop: bool = _current_target.action_id.begins_with("clear_yard_log_") or _current_target.action_id.begins_with("clear_patrol_log_") or _current_target.action_id.begins_with("clear_extra_log_")
		var can_swing_melee: bool = has_axe() if is_log_chop else has_any_melee()
		if is_chop and can_swing_melee and equipment_rig != null:
			if not is_shoulder_flashlight_mode():
				GameManager.flashlight_on = false
				_apply_flashlight_state()
			var wid_i: String = get_active_melee_weapon()
			var melee_eq: EquipmentRig.RightEquip = EquipmentRig.RightEquip.BELATI_KARAT if wid_i == "belati_karat" else (EquipmentRig.RightEquip.KAYU_SAKTI if wid_i == "kayu_sakti" else (EquipmentRig.RightEquip.GOLOK if wid_i == "golok" else EquipmentRig.RightEquip.AXE))
			equipment_rig.request_right_equip(melee_eq)
			start_melee_cooldown(wid_i)
			equipment_rig.trigger_swing(true)
			_play_tps_action("melee_slash", 0.72, 2.15, 0.22)
			AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -8.0, 0.24 if wid_i == "belati_karat" else (0.16 if wid_i == "golok" else (-0.06 if wid_i == "kayu_sakti" else 0.10)))
			equipment_changed.emit()
		elif equipment_rig != null:
			equipment_rig.trigger_swing(false)
			if GameManager.third_person_camera:
				var ctx_i: String = _current_target.get_interact_context()
				var aid_i: String = _current_target.action_id.to_lower()
				var is_door_or_gate: bool = (_current_target is DoorInteractable) or ctx_i in ["door_open", "door_close", "lock", "gate"]
				var is_npc_talk: bool = aid_i.begins_with("npc_talk_") or aid_i.contains("_talk_") or aid_i.contains("confront_")
				var is_pickup_item: bool = (not _current_target.consumable_id.is_empty()) or ctx_i in ["pickup", "fuel", "box"] or aid_i.contains("pickup") or aid_i.contains("harvest") or aid_i.contains("take") or aid_i.contains("key") or aid_i.contains("kunci") or aid_i.contains("baterai") or aid_i.contains("medkit")
				if is_npc_talk:
					pass
				elif is_door_or_gate:
					_play_tps_action("door_interact", 0.96, 1.55, 0.42)
				elif is_pickup_item:
					_land_dip = maxf(_land_dip, 0.052)
					var horiz_spd_now: float = Vector2(velocity.x, velocity.z).length()
					var moving_now: bool = horiz_spd_now > 0.75 or _virtual_move.length() > 0.22
					if moving_now:
						var run_pick_spd: float = clampf(horiz_spd_now / 3.8, 1.05, 1.45)
						_play_tps_action("pickup_run", 1.22 / run_pick_spd, run_pick_spd, 0.0)
					else:
						_play_tps_action("pickup", 1.55, 2.90, 0.62)
				else:
					_play_tps_action("door_interact", 0.85, 1.65, 0.38)
		var prev_target: Interactable = _current_target
		_current_target.interact()
		_trigger_haptic(22 if is_chop else 12)
		_update_interact_target()
		# Jika masih menatap objek yang sama (misal pintu dibuka/tutup atau tebasan 1/3->2/3), paksa refresh ikon & label HUD!
		if _current_target == prev_target and _current_target != null and is_instance_valid(_current_target):
			target_changed.emit(_current_target)
	elif is_melee_equipped():
		try_melee_attack()


func teleport_to(pos: Vector3, yaw_rad: float = 0.0) -> void:
	_update_camera_far()
	_stamina_exhausted = false
	global_position = pos
	velocity = Vector3.ZERO
	rotation.y = yaw_rad
	_tps_world_body_yaw = yaw_rad
	_tps_body_yaw_ready = true
	_pitch = 0.0
	head.rotation.x = 0.0
	if equipment_rig != null:
		equipment_rig.set_look_pitch(0.0)
		equipment_rig.reset_look_sway()


func capture_save_state() -> Dictionary:
	var right_eq: int = 0
	var bp_worn: bool = false
	if equipment_rig != null:
		right_eq = int(equipment_rig.active_right_equip)
		bp_worn = equipment_rig._backpack_worn
	return {
		"pos": SaveSystemHelper.vec3_to_dict(global_position),
		"yaw": snappedf(rotation.y, 0.0001),
		"pitch": snappedf(_pitch, 0.0001),
		"sneaking": is_sneaking,
		"right_equip": right_eq,
		"backpack_worn": bp_worn,
	}


func apply_save_state(state_dict: Dictionary, min_floor_y: float = -9999.0) -> void:
	if state_dict.is_empty():
		return
	if state_dict.has("pos") and state_dict["pos"] is Dictionary:
		var target_pos: Vector3 = SaveSystemHelper.dict_to_vec3(state_dict["pos"], global_position)
		if min_floor_y > -9000.0 and target_pos.y < min_floor_y:
			target_pos.y = min_floor_y
		global_position = target_pos
	velocity = Vector3.ZERO
	rotation.y = float(state_dict.get("yaw", rotation.y))
	_pitch = clampf(float(state_dict.get("pitch", 0.0)), deg_to_rad(-78.0), deg_to_rad(78.0))
	head.rotation.x = _pitch
	is_sneaking = bool(state_dict.get("sneaking", false))
	_virtual_sprint = false
	_virtual_move = Vector2.ZERO
	_current_cam_height = SNEAK_CAMERA_HEIGHT if is_sneaking else CAMERA_HEIGHT
	head.position.y = _current_cam_height
	if equipment_rig != null:
		equipment_rig.set_look_pitch(_pitch)
		equipment_rig.reset_look_sway()
		var right_eq_int: int = int(state_dict.get("right_equip", 0))
		if right_eq_int == int(EquipmentRig.RightEquip.AXE):
			GameManager.flashlight_on = false
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.AXE)
		elif right_eq_int == int(EquipmentRig.RightEquip.GOLOK):
			GameManager.flashlight_on = false
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.GOLOK)
		elif GameManager.flashlight_on or right_eq_int == int(EquipmentRig.RightEquip.FLASHLIGHT):
			if GameManager.flashlight_on:
				equipment_rig.request_right_equip(EquipmentRig.RightEquip.FLASHLIGHT)
			else:
				equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
		else:
			equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
		if state_dict.has("backpack_worn"):
			equipment_rig.set_backpack_worn(bool(state_dict.get("backpack_worn", false)))
	_apply_flashlight_state()
	equipment_changed.emit()


func _physics_process(delta: float) -> void:
	if _handgun_fire_cd > 0.0:
		_handgun_fire_cd = maxf(0.0, _handgun_fire_cd - delta)
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	_idle_time += delta
	if input_locked:
		_virtual_move = Vector2.ZERO
		_virtual_sprint = false
		velocity = Vector3.ZERO
		_tps_action_timer = 0.0
		_tps_action_cancellable_after = 0.0
		if equipment_rig != null:
			equipment_rig.update_animation(delta, false, false, _pitch, 0.0)
		if GameManager.third_person_camera and _tps_anim != null:
			var lock_idle: StringName = &"pistol_idle" if is_handgun_equipped() else (&"crouch_idle" if is_sneaking else &"idle")
			if (_tps_current_anim != lock_idle or not _tps_anim.is_playing()) and _tps_anim.has_animation(lock_idle):
				_tps_anim.speed_scale = 1.0
				_tps_anim.play(lock_idle, 0.16)
				_tps_current_anim = lock_idle
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		_air_fall_speed = maxf(_air_fall_speed, -velocity.y)
	else:
		if not _was_on_floor and _air_fall_speed > 2.2:
			_land_dip = maxf(_land_dip, clampf(_air_fall_speed * 0.016, 0.025, 0.11))
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -20.0, 0.08)
			_trigger_haptic(18)
		_air_fall_speed = 0.0
		velocity.y = -0.1
	_was_on_floor = is_on_floor()
	if _melee_cooldown_timer > 0.0:
		_melee_cooldown_timer = maxf(0.0, _melee_cooldown_timer - delta)
	if GameManager.stone_throw_cooldown > 0.0:
		GameManager.stone_throw_cooldown = maxf(0.0, GameManager.stone_throw_cooldown - delta)
	if _breath_gasp_cd > 0.0:
		_breath_gasp_cd = maxf(0.0, _breath_gasp_cd - delta)

	# Mekanik Tahan Napas (hanya saat Sneak; mengempis deteksi musuh, tapi habis napas memicu terengah keras)
	var wants_hold_breath: bool = is_sneaking and not _phone_open and (_virtual_hold_breath or Input.is_physical_key_pressed(KEY_X))
	if wants_hold_breath and _breath_gasp_cd <= 0.0 and GameManager.breath_ratio > 0.0:
		GameManager.is_holding_breath = true
		GameManager.breath_ratio = maxf(0.0, GameManager.breath_ratio - delta / 7.0)
		if GameManager.breath_ratio <= 0.0:
			GameManager.is_holding_breath = false
			_breath_gasp_cd = 3.6
			_virtual_hold_breath = false
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_heavy_breathing.ogg", -4.5, 0.06)
			_trigger_haptic(28)
			GameManager.noise_emitted.emit(global_position, 26.0, "breath_gasp")
			GameManager.push_notification("Napas Habis!", "Bima terengah keras. Suaramu bisa didengar sosok di sekitar!", 2.8)
	else:
		GameManager.is_holding_breath = false
		var regen_rate: float = (0.38 if GameManager.is_hiding else 0.28) if _breath_gasp_cd <= 0.0 else 0.18
		GameManager.breath_ratio = minf(1.0, GameManager.breath_ratio + delta * regen_rate)

	# Mekanik Sorot Fokus Senter (tahan tombol Z atau tombol FOKUS di layar saat senter menyala)
	var wants_focus: bool = GameManager.flashlight_on and GameManager.flashlight_battery > 1.5 and not _phone_open and (_virtual_focus_flashlight or Input.is_physical_key_pressed(KEY_Z))
	GameManager.is_flashlight_focused = wants_focus
	_focus_blend = move_toward(_focus_blend, 1.0 if wants_focus else 0.0, delta * 5.2)
	if wants_focus:
		GameManager.flashlight_battery = maxf(0.0, GameManager.flashlight_battery - delta * 1.45)
	if camera != null:
		if _base_camera_fov <= 1.0:
			_base_camera_fov = camera.fov
		var target_fov: float = _base_camera_fov - (3.5 if GameManager.is_holding_breath else 0.0) - (_focus_blend * 4.5)
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 6.5, 0.0, 1.0))

	# Right-stick Bluetooth/USB Gamepad camera look + R2 (tembak pistol / tebas melee / interaksi) + L2 (toggle pistol / senjata)
	var connected_pads: Array[int] = Input.get_connected_joypads()
	if not _phone_open and not input_locked and not connected_pads.is_empty():
		var best_rvec: Vector2 = Vector2.ZERO
		var best_pad_id: int = GameManager.get_active_joypad_id()
		var r2_max: float = 0.0
		var l2_max: float = 0.0
		for pad_id: int in connected_pads:
			var prvec: Vector2 = Vector2(Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_Y))
			if prvec.length_squared() > best_rvec.length_squared():
				best_rvec = prvec
				best_pad_id = pad_id
			var pr2: float = Input.get_joy_axis(pad_id, JOY_AXIS_TRIGGER_RIGHT)
			if pr2 > r2_max:
				r2_max = pr2
				best_pad_id = pad_id
			var pl2: float = Input.get_joy_axis(pad_id, JOY_AXIS_TRIGGER_LEFT)
			if pl2 > l2_max:
				l2_max = pl2
				best_pad_id = pad_id
		var rmag: float = best_rvec.length()
		if rmag > 0.15:
			GameManager.notify_gamepad_activity(true, best_pad_id)
			var norm_r: Vector2 = best_rvec / rmag
			var curved: float = pow(clampf((rmag - 0.15) / 0.85, 0.0, 1.0), 1.35)
			var gp_speed: float = GameManager.look_sensitivity * 780.0 * delta
			rotate_look(-norm_r.x * curved * gp_speed, -norm_r.y * curved * gp_speed)
		var r2_now: bool = r2_max > 0.45
		if r2_now and not _gp_r2_held:
			GameManager.notify_gamepad_activity(true, best_pad_id)
			if is_handgun_equipped():
				fire_handgun()
			elif is_melee_equipped():
				try_melee_attack()
			else:
				trigger_interact()
		_gp_r2_held = r2_now
		var l2_now: bool = l2_max > 0.45
		if l2_now and not _gp_l2_held:
			GameManager.notify_gamepad_activity(true, best_pad_id)
			if has_handgun():
				toggle_handgun()
			elif is_belati_karat_equipped():
				toggle_belati_karat()
			elif is_kayu_sakti_equipped():
				toggle_kayu_sakti()
			elif is_golok_equipped():
				toggle_golok()
			else:
				toggle_axe()
		_gp_l2_held = l2_now

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _virtual_move.length_squared() > 0.01:
		input_vec = _virtual_move
	if _phone_open:
		input_vec = Vector2.ZERO

	if GameManager.is_hiding:
		if _hide_spot_node == null or not is_instance_valid(_hide_spot_node):
			_exit_hide_spot(true)
		elif Input.is_action_pressed("sprint") or _virtual_sprint or Input.is_action_just_pressed("jump"):
			_exit_hide_spot(false)
		else:
			is_sneaking = true
			input_vec = Vector2.ZERO

	var wants_sprint: bool = (not sprint_disabled) and (Input.is_action_pressed("sprint") or _virtual_sprint) and input_vec.length() > 0.25
	if GameManager.stamina <= 2.0:
		_stamina_exhausted = true
	elif GameManager.stamina >= 18.0:
		_stamina_exhausted = false
	var sprinting: bool = wants_sprint and (not _stamina_exhausted) and GameManager.stamina > 2.0
	var stamina_drain_mult: float = GameManager.get_difficulty_drain_multiplier()
	var has_boots: bool = QuestManager.has_upgrade("upg_jungle_boots")
	if sprinting:
		is_sneaking = false
		var boot_drain_mult: float = 0.70 if has_boots else 1.0
		GameManager.stamina = maxf(0.0, GameManager.stamina - delta * 22.0 * stamina_drain_mult * boot_drain_mult)
	else:
		var base_regen: float = 17.0 if input_vec.length_squared() <= 0.01 else 12.5
		if GameManager.difficulty == GameManager.Difficulty.STORY:
			base_regen *= 1.20
		elif GameManager.difficulty == GameManager.Difficulty.NIGHTMARE:
			base_regen *= 0.85
		if has_boots:
			base_regen *= 1.20
		if GameManager.is_hiding:
			base_regen *= 1.60
		if GameManager.hunger < 15.0:
			base_regen *= 0.55
		elif GameManager.hunger < 30.0:
			base_regen *= 0.80
		GameManager.stamina = minf(100.0, GameManager.stamina + delta * base_regen)

	var speed: float = SPRINT_SPEED if sprinting else (SNEAK_SPEED if is_sneaking else WALK_SPEED)
	if sprinting and GameManager.hunger < 15.0:
		speed *= 0.90
	if is_kayu_sakti_equipped():
		speed *= 0.78
		if GameManager.health > 0.0 and GameManager.health < 100.0:
			GameManager.health = minf(100.0, GameManager.health + delta * 1.8)
	elif is_belati_karat_equipped():
		# Efek racun karat perlahan menggerogoti HP pemain selama belati dipegang (sisakan 1 HP agar tidak instant-kill mendadak)
		if not GameManager.god_mode_enabled and GameManager.health > 1.0:
			GameManager.health = maxf(1.0, GameManager.health - delta * 1.35)
	var water_depth: float = WorldBuilder.get_water_depth_at(global_position)
	var in_water: bool = (water_depth > 0.03)
	if in_water:
		var wade_t: float = clampf(water_depth / 0.55, 0.0, 1.0)
		speed *= lerpf(0.88, 0.62, wade_t)
	if _wood_creak_cooldown > 0.0:
		_wood_creak_cooldown = maxf(0.0, _wood_creak_cooldown - delta)
	_update_indoor_acoustic(delta)
	if GameManager.hunger < 15.0 and GameManager.state == GameManager.GameState.PLAYING:
		_hunger_breath_timer -= delta
		if _hunger_breath_timer <= 0.0:
			_hunger_breath_timer = randf_range(7.5, 10.5)
			AudioManager.play_sfx("res://assets/audio/sfx/sfx_heavy_breathing.ogg", -18.0, 0.06)
	else:
		_hunger_breath_timer = minf(_hunger_breath_timer, 3.5)
	var forward: Vector3 = -transform.basis.z
	var right: Vector3 = transform.basis.x
	var move_dir: Vector3 = (right * input_vec.x + forward * (-input_vec.y)).normalized()

	var is_moving: bool = move_dir.length_squared() > 0.001
	if is_moving:
		var accel_rate: float = 8.5 if in_water else 14.5
		var accel_t: float = 1.0 - exp(-accel_rate * delta)
		velocity.x = lerpf(velocity.x, move_dir.x * speed, accel_t)
		velocity.z = lerpf(velocity.z, move_dir.z * speed, accel_t)
		_bob_time += delta * ((11.5 if sprinting else (4.6 if is_sneaking else 7.4)) * (0.78 if in_water else 1.0))
		_step_timer -= delta
		if _step_timer <= 0.0 and is_on_floor():
			var base_step_cd: float = 0.36 if sprinting else (0.82 if is_sneaking else 0.56)
			_step_timer = base_step_cd * (1.28 if in_water else 1.0)
			var step_vol: float = -18.0 if sprinting else (-28.0 if is_sneaking else -22.0)
			var surf: String = _detect_footstep_surface(in_water)
			_step_foot_alt = not _step_foot_alt
			var foot_alt_pitch: float = 0.045 if _step_foot_alt else -0.040
			var vol_var: float = randf_range(-1.4, 1.0)
			var surf_vol: float = -2.5 if surf == "water" else (1.2 if surf == "wood" else (0.8 if surf == "asphalt" else 0.0))
			var surf_pitch: float = (0.78 if surf == "water" else (0.88 if surf == "wood" else (1.18 if surf == "asphalt" else 0.98))) + foot_alt_pitch
			var surf_jitter: float = 0.18 if surf == "water" else (0.14 if surf == "wood" else (0.12 if surf == "asphalt" else 0.17))
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", step_vol + surf_vol + vol_var, surf_jitter, "", surf_pitch)
			if surf == "soil" and not is_sneaking and randf() < 0.48:
				AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", step_vol - 10.5, 0.22, "", 1.52)
			if in_water:
				_water_ripple_pos = Vector3(global_position.x, global_position.y + water_depth, global_position.z)
				_water_ripple_age = 0.0
				_water_ripple_strength = 0.95 if sprinting else (0.45 if is_sneaking else 0.72)
			if not is_sneaking and _wood_creak_cooldown <= 0.0 and surf == "wood":
				if randf() < (0.28 if sprinting else 0.18):
					_wood_creak_cooldown = 2.4
					AudioManager.play_sfx("res://assets/audio/sfx/amb_old_wood_creak.ogg", -25.5 if not sprinting else -22.0, 0.10)
			if sprinting:
				GameManager.emit_noise(global_position, 28.0, "sprint")
			elif not is_sneaking:
				GameManager.emit_noise(global_position, 9.5, "walk")
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 9.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 9.0 * delta)

	if _water_ripple_strength > 0.01:
		_water_ripple_age += delta
		if _water_ripple_age > 2.4:
			_water_ripple_strength = 0.0
		WorldBuilder.update_player_water_ripple(_water_ripple_pos, _water_ripple_age, _water_ripple_strength)

	var pre_pos: Vector3 = global_position
	var pre_vel: Vector3 = velocity
	move_and_slide()
	# Auto step-up halus (maks 0.34m) agar jembatan kayu, papan, tangga teras, & ambang pintu rumah selalu mulus dinaiki
	if is_on_floor() and is_on_wall() and Vector2(pre_vel.x, pre_vel.z).length() > 0.2:
		var step_dir: Vector3 = Vector3(pre_vel.x, 0.0, pre_vel.z).normalized()
		var up_motion: Vector3 = Vector3(0.0, 0.34, 0.0)
		if not test_move(Transform3D(global_transform.basis, pre_pos), up_motion):
			var lifted_xf: Transform3D = Transform3D(global_transform.basis, pre_pos + up_motion)
			var fwd_step: Vector3 = step_dir * 0.28
			if not test_move(lifted_xf, fwd_step):
				var drop_xf: Transform3D = Transform3D(global_transform.basis, pre_pos + up_motion + fwd_step)
				if test_move(drop_xf, Vector3(0.0, -0.36, 0.0), _step_col):
					var step_h: float = (pre_pos.y + 0.34 + _step_col.get_travel().y) - pre_pos.y
					if step_h > 0.02 and step_h <= 0.34:
						global_position = Vector3(pre_pos.x + fwd_step.x * 0.5, pre_pos.y + step_h + 0.01, pre_pos.z + fwd_step.z * 0.5)

	var target_cam_h: float = SNEAK_CAMERA_HEIGHT if is_sneaking else CAMERA_HEIGHT
	_current_cam_height = lerpf(_current_cam_height, target_cam_h, minf(1.0, delta * 9.5))
	var is_fatigued: bool = (GameManager.stamina < 30.0) or (GameManager.hunger < 15.0)
	var fatigue_mult: float = 1.45 if is_fatigued else 1.0
	var move_bob_amp: float = ((0.024 if sprinting else (0.009 if is_sneaking else 0.016)) if GameManager.flashlight_on else (0.068 if sprinting else (0.018 if is_sneaking else 0.036))) * fatigue_mult
	var bob_y: float = sin(_bob_time) * move_bob_amp if is_moving else sin(_idle_time * (2.9 if GameManager.stamina < 30.0 else 1.8)) * (0.015 if GameManager.stamina < 30.0 else 0.008)
	var shake_x: float = 0.0
	var shake_y: float = 0.0
	var shake_roll: float = 0.0
	if _shake_strength > 0.001:
		_shake_strength = maxf(0.0, _shake_strength - delta * 0.85)
		var trauma_sq: float = _shake_strength * _shake_strength
		shake_x = randf_range(-trauma_sq, trauma_sq) * 0.55
		shake_y = randf_range(-trauma_sq, trauma_sq) * 0.55
		shake_roll = randf_range(-trauma_sq, trauma_sq) * 0.14
	var cam_feel_scale: float = clampf(GameManager.camera_shake_scale, 0.0, 1.0)
	_land_dip = lerpf(_land_dip, 0.0, 1.0 - exp(-11.0 * delta))
	if not _bima_cloth_mats.is_empty() or not _bima_skin_mats.is_empty():
		var is_rain_out: bool = (not _is_indoors) and (GameManager.debug_rain_override == 1 or (GameManager.debug_rain_override != 0 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2))
		var target_wind: float = 0.14 if _is_indoors else (1.22 if is_rain_out else 0.62)
		var target_rain: float = 0.85 if is_rain_out else 0.0
		var horiz_spd: float = clampf(Vector2(velocity.x, velocity.z).length() / SPRINT_SPEED, 0.0, 1.0)
		var stride_jolt: float = (absf(sin(_bob_time)) * 0.35 * horiz_spd) if is_moving else 0.0
		var target_jolt: float = clampf(_land_dip * 9.5 + _shake_strength * 0.9 + stride_jolt, 0.0, 1.4)
		_cloth_wind_cur = lerpf(_cloth_wind_cur, target_wind, 1.0 - exp(-3.5 * delta))
		_cloth_speed_cur = lerpf(_cloth_speed_cur, horiz_spd, 1.0 - exp(-7.0 * delta))
		_cloth_jolt_cur = lerpf(_cloth_jolt_cur, target_jolt, 1.0 - exp(-12.0 * delta))
		_cloth_rain_cur = lerpf(_cloth_rain_cur, target_rain, 1.0 - exp(-1.8 * delta))
		for c_mat: ShaderMaterial in _bima_cloth_mats:
			if is_instance_valid(c_mat):
				c_mat.set_shader_parameter("wind_strength", _cloth_wind_cur)
				c_mat.set_shader_parameter("move_speed", _cloth_speed_cur)
				c_mat.set_shader_parameter("jolt_impulse", _cloth_jolt_cur)
				c_mat.set_shader_parameter("rain_wetness", _cloth_rain_cur)
		for s_mat: ShaderMaterial in _bima_skin_mats:
			if is_instance_valid(s_mat):
				s_mat.set_shader_parameter("rain_wetness", _cloth_rain_cur)
	var bob_x: float = (cos(_bob_time * 0.5) * move_bob_amp * 0.45 * cam_feel_scale) if is_moving else 0.0
	var strafe_roll: float = -input_vec.x * deg_to_rad(1.45) * cam_feel_scale if is_moving else 0.0
	if not GameManager.third_person_camera:
		var rec_accel: float = -165.0 * _fps_recoil_pitch - 22.0 * _fps_recoil_pitch_vel
		_fps_recoil_pitch_vel += rec_accel * delta
		_fps_recoil_pitch += _fps_recoil_pitch_vel * delta
		if absf(_fps_recoil_pitch) < 0.0005 and absf(_fps_recoil_pitch_vel) < 0.005:
			_fps_recoil_pitch = 0.0
			_fps_recoil_pitch_vel = 0.0
		_fps_recoil_roll = lerpf(_fps_recoil_roll, 0.0, 1.0 - exp(-15.0 * delta))
		_fps_recoil_kick_y = lerpf(_fps_recoil_kick_y, 0.0, 1.0 - exp(-14.0 * delta))
		_fps_recoil_kick_z = lerpf(_fps_recoil_kick_z, 0.0, 1.0 - exp(-16.0 * delta))
		_fps_recoil_fov = lerpf(_fps_recoil_fov, 0.0, 1.0 - exp(-14.0 * delta))
	else:
		_fps_recoil_pitch = 0.0
		_fps_recoil_pitch_vel = 0.0
		_fps_recoil_roll = 0.0
		_fps_recoil_kick_y = 0.0
		_fps_recoil_kick_z = 0.0
		_fps_recoil_fov = 0.0
	_update_muzzle_flash(delta)
	head.position = Vector3(shake_x + bob_x, _current_cam_height + bob_y * cam_feel_scale - _land_dip * cam_feel_scale + shake_y + _fps_recoil_kick_y, 0.0)
	head.rotation.x = clampf(_pitch + _fps_recoil_pitch, deg_to_rad(-78.0), deg_to_rad(84.0))
	head.rotation.z = lerpf(head.rotation.z, shake_roll + strafe_roll + _fps_recoil_roll, 1.0 - exp(-12.0 * delta))
	_fl_lag_yaw = lerpf(_fl_lag_yaw, 0.0, 1.0 - exp(-10.5 * delta))
	_fl_lag_pitch = lerpf(_fl_lag_pitch, 0.0, 1.0 - exp(-10.5 * delta))
	if flashlight != null:
		flashlight.rotation.y = _fl_lag_yaw * cam_feel_scale
		flashlight.rotation.x = _fl_lag_pitch * cam_feel_scale
	if camera != null and not input_locked and GameManager.state == GameManager.GameState.PLAYING:
		var target_fov: float = _base_fov + (5.5 if sprinting else (-1.8 if is_sneaking else 0.0)) + _fps_recoil_fov
		if GameManager.third_person_camera:
			target_fov = (_base_fov - 10.0) if is_handgun_equipped() else (_base_fov + (4.0 if sprinting else (-2.5 if is_sneaking else 0.0)))
		camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-8.0 * delta))

	# Sinkronisasi jika baterai senter habis otomatis di GameManager
	if not GameManager.flashlight_on and equipment_rig != null and equipment_rig.active_right_equip == EquipmentRig.RightEquip.FLASHLIGHT:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
		equipment_changed.emit()

	if _character_root != null:
		# Geser tubuh Bima sedikit ke belakang saat berlari/menunduk agar torso tidak terpotong near-plane kamera
		var look_down_t: float = clampf((-_pitch - 0.30) / 0.95, 0.0, 1.0)
		var target_body_z: float = 0.08 + (0.14 if sprinting else 0.0) + look_down_t * 0.11
		_character_root.position.z = lerpf(_character_root.position.z, target_body_z, 1.0 - exp(-12.0 * delta))
	_update_camera_perspective_blend(delta, input_vec, is_moving, sprinting)
	if not GameManager.third_person_camera and equipment_rig != null:
		equipment_rig.update_animation(delta, is_moving, sprinting, _pitch, bob_y, is_sneaking, not is_on_floor())

	# Flashlight sync & burst flicker (baterai lemah <20% + interferensi entitas horor mendekat)
	if _last_flashlight_on != GameManager.flashlight_on:
		if _last_flashlight_on and not GameManager.flashlight_on and GameManager.flashlight_battery <= 0.5:
			_phone_emergency_light_on = true
			GameManager.push_notification("Baterai Senter Habis", "Lampu layar HP otomatis menyala redup untuk jarak dekat. Cari baterai cadangan atau Getah Pinus.", 4.2)
		_apply_flashlight_state()
	_low_batt_click_cd = maxf(0.0, _low_batt_click_cd - delta)
	if GameManager.flashlight_on and not _prewarming:
		var focus_energy_mult: float = lerpf(1.0, 1.75, _focus_blend)
		var base_angle: float = 27.0 if GameManager.gfx_low_fx else 26.0
		flashlight.spot_angle = lerpf(base_angle, 14.5, _focus_blend)
		flashlight.spot_range = lerpf(46.0, 70.0, _focus_blend)
		var base_energy: float = (12.2 if GameManager.gfx_low_fx else 11.5) * focus_energy_mult
		var batt: float = GameManager.flashlight_battery
		var tension: float = clampf(GameManager.horror_tension, 0.0, 1.0)
		var low_batt_sev: float = clampf((20.0 - batt) / 20.0, 0.0, 1.0)
		var horror_sev: float = clampf((tension - 0.36) / 0.54, 0.0, 1.0)
		var combined_sev: float = maxf(low_batt_sev, horror_sev)
		if _fl_flicker_timer > 0.0:
			_fl_flicker_timer = maxf(0.0, _fl_flicker_timer - delta)
			if _fl_flicker_timer <= 0.0:
				_fl_flicker_dip = 1.0
				_fl_horror_tint = 0.0
		elif combined_sev > 0.04:
			_fl_flicker_cd -= delta
			if _fl_flicker_cd <= 0.0:
				_fl_flicker_timer = randf_range(0.065, 0.165)
				_fl_flicker_dip = randf_range(0.14, 0.44) if horror_sev >= low_batt_sev else randf_range(0.20, 0.52)
				_fl_horror_tint = horror_sev * 0.45
				var min_gap: float = lerpf(2.8, 0.32, combined_sev)
				var max_gap: float = lerpf(5.4, 1.15, combined_sev)
				_fl_flicker_cd = randf_range(min_gap, max_gap)
				if _low_batt_click_cd <= 0.0:
					_low_batt_click_cd = randf_range(2.8, 5.2)
					AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -16.0, 0.14)
		else:
			_fl_flicker_dip = 1.0
			_fl_horror_tint = 0.0
			_fl_flicker_cd = minf(_fl_flicker_cd, 0.9)
		var steady_dim: float = lerpf(1.0, 0.78, low_batt_sev)
		var dim_mult: float = steady_dim * _fl_flicker_dip
		var warm_t: float = low_batt_sev
		if absf(dim_mult - _last_fl_dim_mult) > 0.005 or absf(base_energy - _last_fl_base_energy) > 0.01:
			_last_fl_dim_mult = dim_mult
			_last_fl_base_energy = base_energy
			flashlight.light_energy = base_energy * dim_mult
			if not GameManager.gfx_low_fx:
				if _flashlight_spill != null and _flashlight_spill.visible:
					_flashlight_spill.light_energy = 2.20 * dim_mult
				if _flashlight_fill != null and _flashlight_fill.visible:
					_flashlight_fill.light_energy = 0.45 * dim_mult
		var tint_key: float = warm_t - _fl_horror_tint
		if absf(tint_key - _last_fl_warm_t) > 0.01:
			_last_fl_warm_t = tint_key
			var base_col: Color = Color(1.0, 0.97, 0.92).lerp(Color(1.0, 0.80, 0.54), warm_t)
			flashlight.light_color = base_col.lerp(Color(0.84, 0.93, 1.0), _fl_horror_tint)

	_interact_check_accum += delta
	if _interact_check_accum >= 0.08:
		_interact_check_accum = 0.0
		_update_interact_target()


func _process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or not GameManager.flashlight_on:
		return
	_update_flashlight_transform(delta)


func _update_flashlight_transform(delta: float) -> void:
	var cam_basis: Basis = camera.global_transform.basis
	var cam_fwd: Vector3 = -cam_basis.z
	var cam_right: Vector3 = cam_basis.x
	var cam_up: Vector3 = cam_basis.y
	var steady_eye_y: float = global_position.y + CAMERA_HEIGHT
	var aim_origin: Vector3 = Vector3(camera.global_position.x, lerpf(steady_eye_y, camera.global_position.y, 0.25), camera.global_position.z)
	# Ayunan halus (inertia) + napas mikro agar sorot senter terasa digenggam tangan, tidak kaku menempel di kamera
	var breath_x: float = sin(_idle_time * 1.45) * 0.14
	var breath_y: float = cos(_idle_time * 2.15) * 0.10
	var lag_offset: Vector3 = cam_right * (-_fl_lag_yaw * 10.5 + breath_x) + cam_up * (_fl_lag_pitch * 9.0 + breath_y)
	var aim_point: Vector3 = aim_origin + cam_fwd * 18.0 + lag_offset
	var target_pos: Vector3 = aim_origin
	if GameManager.third_person_camera:
		if is_shoulder_flashlight_mode() and _tps_shoulder_flashlight_muzzle != null and is_instance_valid(_tps_shoulder_flashlight_muzzle):
			target_pos = _tps_shoulder_flashlight_muzzle.global_position + cam_fwd * 0.06
		else:
			target_pos = global_position + Vector3(0.0, _current_cam_height - 0.22, 0.0) + cam_right * 0.26 + cam_fwd * 0.36
		aim_point = camera.global_position + cam_fwd * 24.0 + lag_offset
	elif is_shoulder_flashlight_mode():
		target_pos = aim_origin - cam_right * 0.16 - cam_up * 0.18 + cam_fwd * 0.12
	elif not _phone_open and equipment_rig != null and equipment_rig.has_flashlight_muzzle():
		var muzzle_pos: Vector3 = equipment_rig.get_flashlight_muzzle_global_position()
		if muzzle_pos.distance_squared_to(camera.global_position) < 2.5:
			target_pos = Vector3(muzzle_pos.x, lerpf(steady_eye_y - 0.16, muzzle_pos.y, 0.25), muzzle_pos.z) + cam_fwd * 0.04
	var pos_w: float = 1.0 - exp(-18.0 * delta)
	var rot_w: float = 1.0 - exp(-9.2 * delta)
	flashlight.global_position = flashlight.global_position.lerp(target_pos, pos_w)
	var target_basis: Basis = Transform3D(Basis.IDENTITY, flashlight.global_position).looking_at(aim_point, Vector3.UP).basis
	flashlight.global_transform = Transform3D(
		flashlight.global_transform.basis.orthonormalized().slerp(target_basis, rot_w),
		flashlight.global_position
	)


func _apply_polhut_uniform() -> void:
	_apply_polhut_uniform_to(character_model)


func _is_point_inside_interactable_bounds(item: Interactable, world_pos: Vector3, margin: float = 0.24) -> bool:
	for child: Node in item.get_children():
		if child is CollisionShape3D:
			var cs: CollisionShape3D = child as CollisionShape3D
			if cs.shape == null:
				continue
			var lp: Vector3 = cs.to_local(world_pos)
			if cs.shape is BoxShape3D:
				var he: Vector3 = (cs.shape as BoxShape3D).size * 0.5 + Vector3(margin, margin, margin)
				if absf(lp.x) <= he.x and absf(lp.y) <= he.y and absf(lp.z) <= he.z:
					return true
			elif cs.shape is SphereShape3D:
				var rad: float = (cs.shape as SphereShape3D).radius + margin
				if lp.length_squared() <= rad * rad:
					return true
			elif cs.shape is CapsuleShape3D:
				var cap: CapsuleShape3D = cs.shape as CapsuleShape3D
				var rad_c: float = cap.radius + margin
				var hh_c: float = cap.height * 0.5 + margin
				if (lp.x * lp.x + lp.z * lp.z) <= rad_c * rad_c and absf(lp.y) <= hh_c:
					return true
			elif cs.shape is CylinderShape3D:
				var cyl: CylinderShape3D = cs.shape as CylinderShape3D
				var rad_y: float = cyl.radius + margin
				var hh_y: float = cyl.height * 0.5 + margin
				if (lp.x * lp.x + lp.z * lp.z) <= rad_y * rad_y and absf(lp.y) <= hh_y:
					return true
	return false


func _has_line_of_sight(item: Interactable) -> bool:
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space_state == null:
		return true
	var from_pos: Vector3 = camera.global_position
	var to_pos: Vector3 = item.global_position + Vector3(0.0, 0.35, 0.0)
	var dist_sq: float = from_pos.distance_squared_to(to_pos)
	if dist_sq < 0.0625:
		return true
	var dist: float = sqrt(dist_sq)
	if _los_query == null:
		_los_query = PhysicsRayQueryParameters3D.new()
		_los_query.collision_mask = 1 # Hanya Layer 1 (World / Dinding / Pintu Tertutup)
	_los_exclude.resize(2)
	_los_exclude[0] = get_rid()
	_los_exclude[1] = item.get_rid()
	_los_query.from = from_pos
	_los_query.to = to_pos
	_los_query.exclude = _los_exclude
	var hit: Dictionary = space_state.intersect_ray(_los_query)
	if hit.is_empty():
		return true
	var hit_pos: Vector3 = hit.get("position", to_pos)
	# Jika titik tabrak Layer 1 jatuh di dalam kotak/batas collider milik interactable itu sendiri
	# (mis. tiang lentera, altar, gong, arca dwarapala, patok, meja), itu prop miliknya sendiri, bukan dinding!
	if _is_point_inside_interactable_bounds(item, hit_pos, 0.24):
		return true
	if from_pos.distance_to(hit_pos) < dist - 0.35:
		return false
	return true


func clear_interact_target() -> void:
	_current_target = null
	target_changed.emit(null)


func _update_interact_target() -> void:
	if _current_target != null and not is_instance_valid(_current_target):
		_current_target = null
		target_changed.emit(null)
	var best: Interactable = null
	interact_ray.force_raycast_update()
	if interact_ray.is_colliding():
		var col: Object = interact_ray.get_collider()
		if col is Interactable:
			var cand: Interactable = col as Interactable
			# interact_ray sudah memakai mask Layer 1 + Layer 3, jadi direct hit menjamin tidak ada dinding penghalang
			if cand.can_interact():
				best = cand

	if best == null:
		var cam_pos: Vector3 = camera.global_position
		var cam_fwd: Vector3 = -camera.global_transform.basis.z
		var best_score: float = 999.0
		for node: Node in get_tree().get_nodes_in_group("interactables"):
			if not (node is Interactable):
				continue
			var item: Interactable = node as Interactable
			if not item.can_interact():
				continue
			var ref_pos: Vector3 = (global_position + Vector3(0.0, _current_cam_height, 0.0)) if GameManager.third_person_camera else cam_pos
			var to_item: Vector3 = item.global_position - ref_pos
			var max_r: float = 3.85 if item.action_id == "ch7_attack_boss" else minf(item.interact_radius, 3.6)
			var dist_sq: float = to_item.length_squared()
			if dist_sq > max_r * max_r:
				continue
			var dist: float = sqrt(dist_sq)
			var dot: float = cam_fwd.dot(to_item / maxf(dist, 0.0001))
			# Papan informasi di dinding tidak boleh mencuri tombol interaksi saat pemain menghadap pintu
			if item.action_id == "inspect_notice_board":
				if dot < 0.84 or dist > 1.75:
					continue
			elif dot < 0.45 and dist > 1.65:
				continue
			if not _has_line_of_sight(item):
				continue
			var score: float = dist - dot * 1.2
			if item is DoorInteractable and dot >= 0.65:
				score -= 0.35
			if score < best_score:
				best_score = score
				best = item

	if best != _current_target:
		_current_target = best
		target_changed.emit(_current_target)

func _trigger_haptic(duration_ms: int) -> void:
	if duration_ms <= 0 or GameManager.camera_shake_scale <= 0.05:
		return
	if OS.has_feature("mobile") or OS.has_feature("android"):
		Input.vibrate_handheld(duration_ms)


func _detect_footstep_surface(in_water: bool) -> String:
	if in_water:
		return "water"
	var col: KinematicCollision3D = get_last_slide_collision()
	if col != null:
		var obj: Object = col.get_collider()
		if obj != null and (obj is Node):
			var nd: Node = obj as Node
			var nm: String = nd.name.to_lower()
			if nd.get_parent() != null:
				nm += " " + nd.get_parent().name.to_lower()
			if nm.contains("wood") or nm.contains("floor") or nm.contains("porch") or nm.contains("bridge") or nm.contains("plank") or nm.contains("house") or nm.contains("pos") or nm.contains("station") or nm.contains("office") or nm.contains("stair") or nm.contains("deck") or nm.contains("boardwalk") or nm.contains("carriage") or nm.contains("depot"):
				return "wood"
			if nm.contains("road") or nm.contains("asphalt") or nm.contains("concrete") or nm.contains("tile") or nm.contains("platform") or nm.contains("peron") or nm.contains("lobby") or nm.contains("corridor") or nm.contains("stone") or nm.contains("ruin") or nm.contains("altar") or nm.contains("tunnel") or nm.contains("rail"):
				return "asphalt"
	return "soil"


func _is_standing_on_wood_surface() -> bool:
	return _detect_footstep_surface(false) == "wood"


func _exit_tree() -> void:
	if _is_indoors and AudioManager != null and AudioManager.has_method("set_indoor_acoustic"):
		AudioManager.set_indoor_acoustic(false)


func _update_indoor_acoustic(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	_indoor_check_timer -= delta
	if _indoor_check_timer > 0.0:
		return
	_indoor_check_timer = 0.32
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return
	var origin: Vector3 = global_position + Vector3(0.0, 1.55, 0.0)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + Vector3(0.0, 4.6, 0.0))
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	var now_indoors: bool = false
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV:
		if absf(global_position.x) < 4.35 and global_position.z > -5.15 and global_position.z < 3.75:
			now_indoors = true
	if not now_indoors and not hit.is_empty():
		var col_obj: Object = hit.get("collider")
		if col_obj is Node:
			var nm: String = (col_obj as Node).name.to_lower()
			var is_foliage: bool = nm.contains("tree") or nm.contains("leaf") or nm.contains("foliage") or nm.contains("bush") or nm.contains("bamboo") or nm.contains("canopy") or nm.contains("branch")
			now_indoors = not is_foliage
	if now_indoors != _is_indoors:
		_is_indoors = now_indoors
		if AudioManager != null and AudioManager.has_method("set_indoor_acoustic"):
			AudioManager.set_indoor_acoustic(_is_indoors)


# ==============================================================================
# THIRD-PERSON MODE (RESIDENT EVIL 4 REMAKE OVER-THE-SHOULDER)
# ==============================================================================

func _sync_camera_perspective() -> void:
	var is_tps: bool = GameManager.third_person_camera
	if is_tps:
		_ensure_tps_model()
		_sync_tps_equipment_visibility()
	if interact_ray != null:
		interact_ray.target_position = Vector3(0.0, 0.0, -4.6 if is_tps else -3.6)
	if not is_inside_tree():
		_tps_blend = 1.0 if is_tps else 0.0
		if _tps_root != null:
			_tps_root.visible = is_tps
		if character_model != null:
			character_model.visible = not is_tps
		if camera != null:
			camera.set_cull_mask_value(3, is_tps)
			if not is_tps:
				camera.position = Vector3(0.0, 0.0, -0.06)


func _update_camera_perspective_blend(delta: float, input_vec: Vector2, is_moving: bool, sprinting: bool) -> void:
	var target_blend: float = 1.0 if GameManager.third_person_camera else 0.0
	_tps_blend = lerpf(_tps_blend, target_blend, 1.0 - exp(-12.5 * delta))
	if absf(_tps_blend - target_blend) < 0.004:
		_tps_blend = target_blend
	var show_tps_mesh: bool = _tps_blend > 0.18
	if show_tps_mesh and _tps_root == null:
		_ensure_tps_model()
	if _tps_root != null:
		_tps_root.visible = show_tps_mesh
	if character_model != null:
		character_model.visible = not show_tps_mesh
	if camera != null:
		camera.set_cull_mask_value(3, show_tps_mesh)
	if _tps_blend > 0.001:
		_update_tps_camera_and_anim(delta, input_vec, is_moving, sprinting)
	elif camera != null:
		camera.position = Vector3(0.0, 0.0, -0.06 + _fps_recoil_kick_z)


func _ensure_tps_model() -> void:
	if _tps_root != null and is_instance_valid(_tps_root):
		return
	if not ResourceLoader.exists(BIMA_TPS_GLB_PATH):
		return
	var packed: PackedScene = ResourceLoader.load(BIMA_TPS_GLB_PATH) as PackedScene
	if packed == null:
		return
	_tps_root = Node3D.new()
	_tps_root.name = "TpsCharacterRoot"
	add_child(_tps_root)
	_tps_model = packed.instantiate() as Node3D
	if _tps_model == null:
		return
	_tps_model.name = "BimaTpsModel"
	_tps_model.rotation.y = PI
	_tps_model.scale = Vector3(1.04, 1.04, 1.04)
	_tps_root.add_child(_tps_model)

	EquipmentRig.apply_bima_skin_tone(_tps_model)
	_apply_polhut_uniform_to(_tps_model)
	var stack: Array[Node] = [_tps_model]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mi.layers = 2
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.extra_cull_margin = 2.5
		elif cur is AnimationPlayer and _tps_anim == null:
			_tps_anim = cur as AnimationPlayer
		elif cur is Skeleton3D and _tps_skeleton == null:
			_tps_skeleton = cur as Skeleton3D
		for ch: Node in cur.get_children():
			stack.append(ch)

	if _tps_anim != null:
		for an: String in _tps_anim.get_animation_list():
			var anim_res: Animation = _tps_anim.get_animation(an)
			if anim_res != null:
				var al: String = an.to_lower()
				var is_oneshot: bool = al in ["pickup", "pickup_run", "dodge_back", "melee_slash", "jump", "pistol_jump", "land", "roll", "run_to_stop", "pistol_stand_to_kneel", "pistol_kneel_to_stand", "turn_l", "turn_r"]
				anim_res.loop_mode = Animation.LOOP_NONE if is_oneshot else Animation.LOOP_LINEAR
		_attach_tps_shared_interact_anim()
		_attach_tps_shared_crouch_anims()
		_attach_tps_extra_anims()
		if _tps_anim.has_animation(&"idle"):
			_tps_anim.play(&"idle")
			_tps_current_anim = &"idle"

	_build_tps_equipment_attachments()


func _attach_tps_shared_crouch_anims() -> void:
	if _tps_anim == null or _tps_skeleton == null or _tps_model == null:
		return
	var shared_path: String = "res://assets/models/npcs/npc_shared_anims.glb"
	if not ResourceLoader.exists(shared_path):
		return
	var packed: PackedScene = ResourceLoader.load(shared_path) as PackedScene
	if packed == null:
		return
	var tmp: Node = packed.instantiate()
	if tmp == null:
		return
	var src_ap: AnimationPlayer = null
	var src_sk: Skeleton3D = null
	var st: Array[Node] = [tmp]
	while not st.is_empty():
		var c: Node = st.pop_back()
		if c is AnimationPlayer and src_ap == null:
			src_ap = c as AnimationPlayer
		elif c is Skeleton3D and src_sk == null:
			src_sk = c as Skeleton3D
		for ch: Node in c.get_children():
			st.append(ch)
	if src_ap == null or src_sk == null:
		tmp.free()
		return
	var src_hi: int = src_sk.find_bone("mixamorig_Hips")
	var dst_hi: int = _tps_skeleton.find_bone("mixamorig_Hips")
	if src_hi < 0 or dst_hi < 0:
		tmp.free()
		return
	var q_src_hips: Quaternion = src_sk.get_bone_rest(src_hi).basis.get_rotation_quaternion()
	var q_dst_hips: Quaternion = _tps_skeleton.get_bone_rest(dst_hi).basis.get_rotation_quaternion()
	var c_hips: Quaternion = (q_dst_hips.inverse() * q_src_hips).normalized()
	var c_hips_inv: Quaternion = c_hips.inverse()
	var src_hlen: float = maxf(src_sk.get_bone_rest(src_hi).origin.length(), 0.0001)
	var dst_hlen: float = maxf(_tps_skeleton.get_bone_rest(dst_hi).origin.length(), 0.0001)
	var src_ms: float = maxf(src_sk.motion_scale, 0.0001)
	var dst_ms: float = maxf(_tps_skeleton.motion_scale, 0.0001)
	var pos_scale: float = (dst_hlen / src_hlen) * (src_ms / dst_ms)
	var anim_root: Node = _tps_anim.get_parent()
	var skel_rel: String = String(anim_root.get_path_to(_tps_skeleton)) if anim_root != null else "Armature/Skeleton3D"
	var dst_lib: AnimationLibrary = _tps_anim.get_animation_library("") if _tps_anim.has_animation_library("") else AnimationLibrary.new()
	if not _tps_anim.has_animation_library(""):
		_tps_anim.add_animation_library("", dst_lib)
	var pairs: Array[Array] = [
		[PackedStringArray(["Crouch_Idle", "Crouch_Idle_Loop"]), &"crouch_idle", Animation.LOOP_LINEAR],
		[PackedStringArray(["Crouch_Fwd", "Crouch_Fwd_Loop"]), &"crouch_walk", Animation.LOOP_LINEAR],
		[PackedStringArray(["OverhandThrow"]), &"throw_stone", Animation.LOOP_NONE],
	]
	for pair: Array in pairs:
		var cands: PackedStringArray = pair[0] as PackedStringArray
		var dst_name: StringName = pair[1] as StringName
		var loop_mode: Animation.LoopMode = pair[2] as Animation.LoopMode
		var src_anim: Animation = null
		for cn: String in cands:
			if src_ap.has_animation(cn):
				src_anim = src_ap.get_animation(cn)
				break
		if src_anim == null:
			continue
		var anim: Animation = src_anim.duplicate() as Animation
		anim.loop_mode = loop_mode
		for t: int in range(anim.get_track_count()):
			var ttype: Animation.TrackType = anim.track_get_type(t)
			if ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_POSITION_3D:
				continue
			var path: NodePath = anim.track_get_path(t)
			if path.get_subname_count() < 1:
				continue
			var bname: String = String(path.get_subname(0))
			var di: int = _tps_skeleton.find_bone(bname)
			if di < 0:
				continue
			anim.track_set_path(t, NodePath(skel_rel + ":" + bname))
			var pi: int = _tps_skeleton.get_bone_parent(di)
			var is_hips: bool = (di == dst_hi)
			var is_hips_child: bool = (pi == dst_hi)
			if ttype == Animation.TYPE_ROTATION_3D:
				if is_hips:
					for k: int in range(anim.track_get_key_count(t)):
						var qv: Quaternion = anim.track_get_key_value(t, k) as Quaternion
						anim.track_set_key_value(t, k, (qv * c_hips_inv).normalized())
				elif is_hips_child:
					for k: int in range(anim.track_get_key_count(t)):
						var qv: Quaternion = anim.track_get_key_value(t, k) as Quaternion
						anim.track_set_key_value(t, k, (c_hips * qv).normalized())
			elif ttype == Animation.TYPE_POSITION_3D:
				if is_hips:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, vv * pos_scale)
				elif is_hips_child:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, (c_hips * vv) * pos_scale)
				else:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, vv * pos_scale)
		if dst_lib.has_animation(dst_name):
			dst_lib.remove_animation(dst_name)
		dst_lib.add_animation(dst_name, anim)
	tmp.free()


func _attach_tps_extra_anims() -> void:
	if _tps_anim == null or _tps_skeleton == null or _tps_model == null:
		return
	if not ResourceLoader.exists(BIMA_EXTRA_ANIMS_GLB_PATH):
		return
	var packed: PackedScene = ResourceLoader.load(BIMA_EXTRA_ANIMS_GLB_PATH) as PackedScene
	if packed == null:
		return
	var tmp: Node = packed.instantiate()
	if tmp == null:
		return
	var src_ap: AnimationPlayer = null
	var src_sk: Skeleton3D = null
	var st: Array[Node] = [tmp]
	while not st.is_empty():
		var c: Node = st.pop_back()
		if c is AnimationPlayer and src_ap == null:
			src_ap = c as AnimationPlayer
		elif c is Skeleton3D and src_sk == null:
			src_sk = c as Skeleton3D
		for ch: Node in c.get_children():
			st.append(ch)
	if src_ap == null or src_sk == null:
		tmp.free()
		return
	var src_hi: int = src_sk.find_bone("mixamorig_Hips")
	var dst_hi: int = _tps_skeleton.find_bone("mixamorig_Hips")
	if src_hi < 0 or dst_hi < 0:
		tmp.free()
		return
	var q_src_hips: Quaternion = src_sk.get_bone_rest(src_hi).basis.get_rotation_quaternion()
	var q_dst_hips: Quaternion = _tps_skeleton.get_bone_rest(dst_hi).basis.get_rotation_quaternion()
	var c_hips: Quaternion = (q_dst_hips.inverse() * q_src_hips).normalized()
	var c_hips_inv: Quaternion = c_hips.inverse()
	var src_hlen: float = maxf(src_sk.get_bone_rest(src_hi).origin.length(), 0.0001)
	var dst_hlen: float = maxf(_tps_skeleton.get_bone_rest(dst_hi).origin.length(), 0.0001)
	var src_ms: float = maxf(src_sk.motion_scale, 0.0001)
	var dst_ms: float = maxf(_tps_skeleton.motion_scale, 0.0001)
	var pos_scale: float = (dst_hlen / src_hlen) * (src_ms / dst_ms)
	var anim_root: Node = _tps_anim.get_parent()
	var skel_rel: String = String(anim_root.get_path_to(_tps_skeleton)) if anim_root != null else "Armature/Skeleton3D"
	var dst_lib: AnimationLibrary = _tps_anim.get_animation_library("") if _tps_anim.has_animation_library("") else AnimationLibrary.new()
	if not _tps_anim.has_animation_library(""):
		_tps_anim.add_animation_library("", dst_lib)
	var specs: Array[Array] = [
		["throw_object", &"throw_object", Animation.LOOP_NONE],
		["hit_react", &"hit_react", Animation.LOOP_NONE],
		["dying_backwards", &"dying_backwards", Animation.LOOP_NONE],
		["climb_top", &"climb_top", Animation.LOOP_NONE],
		["climb_ladder", &"climb_ladder", Animation.LOOP_LINEAR],
	]
	for sp: Array in specs:
		var src_name: String = str(sp[0])
		var dst_name: StringName = sp[1] as StringName
		var loop_mode: Animation.LoopMode = sp[2] as Animation.LoopMode
		if not src_ap.has_animation(src_name):
			continue
		var src_anim: Animation = src_ap.get_animation(src_name)
		if src_anim == null:
			continue
		var anim: Animation = src_anim.duplicate() as Animation
		anim.loop_mode = loop_mode
		for t: int in range(anim.get_track_count()):
			var ttype: Animation.TrackType = anim.track_get_type(t)
			if ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_POSITION_3D:
				continue
			var path: NodePath = anim.track_get_path(t)
			if path.get_subname_count() < 1:
				continue
			var bname: String = String(path.get_subname(0))
			var di: int = _tps_skeleton.find_bone(bname)
			if di < 0:
				continue
			anim.track_set_path(t, NodePath(skel_rel + ":" + bname))
			var pi: int = _tps_skeleton.get_bone_parent(di)
			var is_hips: bool = (di == dst_hi)
			var is_hips_child: bool = (pi == dst_hi)
			if ttype == Animation.TYPE_ROTATION_3D:
				if is_hips:
					for k: int in range(anim.track_get_key_count(t)):
						var qv: Quaternion = anim.track_get_key_value(t, k) as Quaternion
						anim.track_set_key_value(t, k, (qv * c_hips_inv).normalized())
				elif is_hips_child:
					for k: int in range(anim.track_get_key_count(t)):
						var qv: Quaternion = anim.track_get_key_value(t, k) as Quaternion
						anim.track_set_key_value(t, k, (c_hips * qv).normalized())
			elif ttype == Animation.TYPE_POSITION_3D:
				if is_hips:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, vv * pos_scale)
				elif is_hips_child:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, (c_hips * vv) * pos_scale)
				else:
					for k: int in range(anim.track_get_key_count(t)):
						var vv: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, vv * pos_scale)
		if dst_lib.has_animation(dst_name):
			dst_lib.remove_animation(dst_name)
		dst_lib.add_animation(dst_name, anim)
	tmp.free()


func _attach_tps_shared_interact_anim() -> void:
	if _tps_anim == null or _tps_skeleton == null or _tps_model == null:
		return
	if _tps_anim.has_animation(&"door_interact"):
		return
	var door_glb_path: String = "res://assets/models/bima_open_door.glb"
	if not ResourceLoader.exists(door_glb_path):
		return
	var packed: PackedScene = ResourceLoader.load(door_glb_path) as PackedScene
	if packed == null:
		return
	var tmp: Node = packed.instantiate()
	if tmp == null:
		return
	var src_ap: AnimationPlayer = null
	var st: Array[Node] = [tmp]
	while not st.is_empty():
		var c: Node = st.pop_back()
		if c is AnimationPlayer and src_ap == null:
			src_ap = c as AnimationPlayer
			break
		for ch: Node in c.get_children():
			st.append(ch)
	if src_ap == null:
		tmp.free()
		return
	var src_list: PackedStringArray = src_ap.get_animation_list()
	if src_list.is_empty():
		tmp.free()
		return
	var src_anim: Animation = src_ap.get_animation(src_list[0])
	if src_anim == null:
		tmp.free()
		return
	var ap_root: Node = _tps_anim.get_node_or_null(_tps_anim.root_node)
	if ap_root == null:
		tmp.free()
		return
	var dst_skel_path: NodePath = ap_root.get_path_to(_tps_skeleton)
	var anim: Animation = Animation.new()
	anim.length = src_anim.length
	anim.loop_mode = Animation.LOOP_NONE
	for t: int in range(src_anim.get_track_count()):
		if src_anim.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var tpath: NodePath = src_anim.track_get_path(t)
		if tpath.get_subname_count() < 1:
			continue
		var bn: String = String(tpath.get_subname(0))
		if _tps_skeleton.find_bone(bn) < 0:
			continue
		var nt: int = anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(nt, NodePath(String(dst_skel_path) + ":" + bn))
		anim.track_set_interpolation_type(nt, src_anim.track_get_interpolation_type(t))
		for k: int in range(src_anim.track_get_key_count(t)):
			var kt: float = src_anim.track_get_key_time(t, k)
			var q_val: Quaternion = src_anim.track_get_key_value(t, k) as Quaternion
			anim.rotation_track_insert_key(nt, kt, q_val.normalized())
	var dst_lib: AnimationLibrary = _tps_anim.get_animation_library("")
	if dst_lib != null:
		dst_lib.add_animation(&"door_interact", anim)
	tmp.free()


func _apply_polhut_uniform_to(target_root: Node3D) -> void:
	if target_root == null:
		return
	var outfit_path: String = "res://assets/textures/bima_polhut_outfit.png"
	if not ResourceLoader.exists(outfit_path):
		return
	var outfit_tex: Texture2D = ResourceLoader.load(outfit_path) as Texture2D
	if outfit_tex == null:
		return
	var nrm_path: String = "res://assets/textures/bima_polhut_outfit_normal.png"
	var outfit_nrm: Texture2D = ResourceLoader.load(nrm_path) as Texture2D if ResourceLoader.exists(nrm_path) else null
	var rgh_path: String = "res://assets/textures/bima_polhut_outfit_roughness.png"
	var outfit_rgh: Texture2D = ResourceLoader.load(rgh_path) as Texture2D if ResourceLoader.exists(rgh_path) else null
	var cloth_sh_path: String = "res://shaders/bima_outfit_cloth.gdshader"
	var cloth_sh: Shader = ResourceLoader.load(cloth_sh_path) as Shader if ResourceLoader.exists(cloth_sh_path) else null
	var skin_sh_path: String = "res://shaders/bima_skin.gdshader"
	var skin_sh: Shader = ResourceLoader.load(skin_sh_path) as Shader if ResourceLoader.exists(skin_sh_path) else null
	var stack: Array[Node] = [target_root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			var mesh: Mesh = mi.mesh
			if mesh != null:
				for s_i: int in range(mesh.get_surface_count()):
					var mat: Material = mi.get_active_material(s_i)
					if mat is BaseMaterial3D:
						var mname: String = mat.resource_name.to_lower()
						if mname.contains("outfit"):
							if cloth_sh != null and outfit_nrm != null and outfit_rgh != null:
								var smat: ShaderMaterial = ShaderMaterial.new()
								smat.shader = cloth_sh
								smat.set_shader_parameter("albedo_tex", outfit_tex)
								smat.set_shader_parameter("normal_tex", outfit_nrm)
								smat.set_shader_parameter("roughness_tex", outfit_rgh)
								smat.set_shader_parameter("normal_scale", 1.05)
								smat.set_shader_parameter("wind_strength", _cloth_wind_cur)
								smat.set_shader_parameter("move_speed", _cloth_speed_cur)
								smat.set_shader_parameter("jolt_impulse", _cloth_jolt_cur)
								smat.set_shader_parameter("rain_wetness", _cloth_rain_cur)
								mi.set_surface_override_material(s_i, smat)
								_bima_cloth_mats.append(smat)
							else:
								var dup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
								dup.albedo_texture = outfit_tex
								dup.cull_mode = BaseMaterial3D.CULL_BACK
								dup.metallic = 0.0
								dup.specular = 0.30
								if outfit_nrm != null:
									dup.normal_enabled = true
									dup.normal_texture = outfit_nrm
									dup.normal_scale = 0.90
								if outfit_rgh != null:
									dup.roughness = 1.0
									dup.roughness_texture = outfit_rgh
									dup.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
								else:
									dup.roughness = 0.88
								mi.set_surface_override_material(s_i, dup)
						elif mname.contains("body") or mname.contains("head"):
							var base_tex: Texture2D = (mat as BaseMaterial3D).albedo_texture
							if skin_sh != null and base_tex != null:
								var skin_mat: ShaderMaterial = ShaderMaterial.new()
								skin_mat.shader = skin_sh
								skin_mat.set_shader_parameter("albedo_tex", base_tex)
								skin_mat.set_shader_parameter("is_head", 1.0 if mname.contains("head") else 0.0)
								skin_mat.set_shader_parameter("rain_wetness", _cloth_rain_cur)
								mi.set_surface_override_material(s_i, skin_mat)
								_bima_skin_mats.append(skin_mat)
							else:
								var sdup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
								sdup.cull_mode = BaseMaterial3D.CULL_BACK
								sdup.roughness = 0.82
								sdup.metallic = 0.0
								sdup.specular = 0.14
								sdup.rim_enabled = false
								mi.set_surface_override_material(s_i, sdup)
						elif mname.contains("eyelash"):
							var edup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
							edup.roughness = 0.96
							edup.specular = 0.0
							mi.set_surface_override_material(s_i, edup)
		for child: Node in cur.get_children():
			stack.append(child)


func _compute_tps_skeleton_relative_scale() -> Vector3:
	if _tps_skeleton == null:
		return Vector3.ONE
	var stop_node: Node = _tps_root.get_parent() if _tps_root != null else null
	var acc_scale: Vector3 = Vector3.ONE
	var cur: Node = _tps_skeleton
	while cur != null and cur != stop_node:
		if cur is Node3D:
			var sc: Vector3 = (cur as Node3D).transform.basis.get_scale()
			acc_scale = Vector3(acc_scale.x * sc.x, acc_scale.y * sc.y, acc_scale.z * sc.z)
		cur = cur.get_parent()
	return Vector3(
		maxf(absf(acc_scale.x), 0.0001),
		maxf(absf(acc_scale.y), 0.0001),
		maxf(absf(acc_scale.z), 0.0001)
	)


func _set_tps_visual_layers(root: Node) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mi.layers = 2
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for ch: Node in cur.get_children():
			stack.append(ch)


func _build_tps_equipment_attachments() -> void:
	if _tps_skeleton == null:
		return
	var spine_name: String = ""
	var rhand_name: String = ""
	var lhand_name: String = ""
	for bi: int in range(_tps_skeleton.get_bone_count()):
		var bn: String = _tps_skeleton.get_bone_name(bi)
		var bnl: String = bn.to_lower()
		if bnl.ends_with("spine2") and spine_name.is_empty():
			spine_name = bn
		elif bnl.ends_with("righthand") and rhand_name.is_empty():
			rhand_name = bn
		elif bnl.ends_with("lefthand") and lhand_name.is_empty():
			lhand_name = bn

	# Normalisasi skala 1:1 meter agar offset & skala item tidak mengecil 100x akibat skala Armature Mixamo (0.01)
	var skel_scale: Vector3 = _compute_tps_skeleton_relative_scale()
	var inv_scale: Vector3 = Vector3(1.0 / skel_scale.x, 1.0 / skel_scale.y, 1.0 / skel_scale.z)

	# 1. Ransel Polhut di Spine2
	if not spine_name.is_empty() and ResourceLoader.exists("res://assets/models/bima_backpack.glb"):
		var bp_att: BoneAttachment3D = BoneAttachment3D.new()
		bp_att.name = "TpsBackpackAttachment"
		bp_att.bone_name = spine_name
		_tps_skeleton.add_child(bp_att)
		var bp_anchor: Node3D = Node3D.new()
		bp_anchor.name = "TpsBackpackAnchor"
		bp_anchor.scale = inv_scale
		bp_att.add_child(bp_anchor)
		var bp_ps: PackedScene = ResourceLoader.load("res://assets/models/bima_backpack.glb") as PackedScene
		if bp_ps != null:
			_tps_backpack = bp_ps.instantiate() as Node3D
			if _tps_backpack != null:
				_tps_backpack.position = equipment_rig.tps_backpack_offset_pos if equipment_rig != null else Vector3(0.0, -0.22, -0.16)
				_tps_backpack.rotation_degrees = equipment_rig.tps_backpack_offset_rot_deg if equipment_rig != null else Vector3(6.0, 0.0, 0.0)
				_tps_backpack.scale = equipment_rig.tps_backpack_offset_scale if equipment_rig != null else Vector3(0.88, 0.88, 0.88)
				bp_anchor.add_child(_tps_backpack)
				WorldBuilder._apply_backpack_texture(_tps_backpack, "res://assets/textures/bima_backpack.png")
				_set_tps_visual_layers(_tps_backpack)
		if ResourceLoader.exists(SHOULDER_FLASHLIGHT_PATH):
			var sf_ps: PackedScene = ResourceLoader.load(SHOULDER_FLASHLIGHT_PATH) as PackedScene
			if sf_ps != null:
				_tps_shoulder_flashlight = sf_ps.instantiate() as Node3D
				if _tps_shoulder_flashlight != null:
					_tps_shoulder_flashlight.name = "TpsShoulderFlashlight"
					_tps_shoulder_flashlight.position = Vector3(0.165, 0.145, 0.145)
					_tps_shoulder_flashlight.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
					_tps_shoulder_flashlight.scale = Vector3(0.85, 0.85, 0.85)
					_tps_shoulder_flashlight.visible = false
					bp_anchor.add_child(_tps_shoulder_flashlight)
					_set_tps_visual_layers(_tps_shoulder_flashlight)
					_tps_shoulder_flashlight_muzzle = Marker3D.new()
					_tps_shoulder_flashlight_muzzle.position = Vector3(0.0, 0.0, 0.075)
					_tps_shoulder_flashlight.add_child(_tps_shoulder_flashlight_muzzle)

	# 2. Handphone di Tangan Kiri
	if not lhand_name.is_empty() and ResourceLoader.exists(EquipmentRig.PHONE_PATH):
		_tps_left_att = BoneAttachment3D.new()
		_tps_left_att.name = "TpsLeftHandAttachment"
		_tps_left_att.bone_name = lhand_name
		_tps_skeleton.add_child(_tps_left_att)
		var l_anchor: Node3D = Node3D.new()
		l_anchor.name = "TpsLeftHandAnchor"
		l_anchor.scale = inv_scale
		_tps_left_att.add_child(l_anchor)
		var phone_ps: PackedScene = ResourceLoader.load(EquipmentRig.PHONE_PATH) as PackedScene
		if phone_ps != null:
			_tps_phone_holder = Node3D.new()
			_tps_phone_holder.name = "TpsPhoneHolder"
			_tps_phone_holder.position = equipment_rig.tps_phone_offset_pos if equipment_rig != null else Vector3(0.014, 0.126, 0.035)
			_tps_phone_holder.rotation_degrees = equipment_rig.tps_phone_offset_rot_deg if equipment_rig != null else Vector3(4.0, 0.0, 0.0)
			_tps_phone_holder.scale = equipment_rig.tps_phone_offset_scale if equipment_rig != null else Vector3(0.95, 0.95, 0.95)
			_tps_phone_holder.visible = false
			l_anchor.add_child(_tps_phone_holder)
			var phone_inst: Node3D = phone_ps.instantiate() as Node3D
			if phone_inst != null:
				_tps_phone_holder.add_child(phone_inst)
				_set_tps_visual_layers(phone_inst)

	# 3. Semua Peralatan & Senjata Tangan Kanan (Senter, Pistol USP, Kapak, Golok, Kayu Sakti, Belati Karat)
	if rhand_name.is_empty():
		return
	_tps_right_att = BoneAttachment3D.new()
	_tps_right_att.name = "TpsRightHandAttachment"
	_tps_right_att.bone_name = rhand_name
	_tps_skeleton.add_child(_tps_right_att)
	var r_anchor: Node3D = Node3D.new()
	r_anchor.name = "TpsRightHandAnchor"
	r_anchor.scale = inv_scale
	_tps_right_att.add_child(r_anchor)

	# Transform khusus tulang mixamorig:RightHand pada bima_tps.glb (dibaca langsung dari Inspector EquipmentRig TPS)
	var eq_defs: Array[Dictionary] = [
		{
			"key": EquipmentRig.RightEquip.FLASHLIGHT,
			"path": EquipmentRig.FLASHLIGHT_PATH,
			"pos": equipment_rig.tps_flashlight_offset_pos if equipment_rig != null else Vector3(0.008, 0.078, 0.032),
			"rot": equipment_rig.tps_flashlight_offset_rot_deg if equipment_rig != null else Vector3(-10.41, 90.0, 90.0),
			"sc": equipment_rig.tps_flashlight_offset_scale if equipment_rig != null else Vector3(0.0024, 0.0024, 0.0024),
			"model_off": equipment_rig.tps_flashlight_model_offset if equipment_rig != null else Vector3(0.0, 0.0, -8.0),
			"pivot_rot": Vector3.ZERO,
		},
		{
			"key": EquipmentRig.RightEquip.HANDGUN,
			"path": EquipmentRig.HANDGUN_PATH,
			"pos": equipment_rig.tps_handgun_offset_pos if equipment_rig != null else Vector3(0.018, 0.082, 0.028),
			"rot": equipment_rig.tps_handgun_offset_rot_deg if equipment_rig != null else Vector3(-1.59, -98.32, 97.15),
			"sc": equipment_rig.tps_handgun_offset_scale if equipment_rig != null else Vector3(0.00090, 0.00090, 0.00090),
			"model_off": equipment_rig.tps_handgun_model_offset if equipment_rig != null else Vector3(391.74, 3.57, 8.0),
			"pivot_rot": Vector3.ZERO,
		},
		{
			"key": EquipmentRig.RightEquip.AXE,
			"path": EquipmentRig.AXE_PATH,
			"pos": equipment_rig.tps_axe_offset_pos if equipment_rig != null else Vector3(0.010, 0.078, 0.032),
			"rot": equipment_rig.tps_axe_offset_rot_deg if equipment_rig != null else Vector3(-73.74, -90.0, -90.0),
			"sc": equipment_rig.tps_axe_offset_scale if equipment_rig != null else Vector3(1.05, 1.05, 1.05),
			"model_off": equipment_rig.tps_axe_model_offset if equipment_rig != null else Vector3(-0.16, -0.015, 0.035),
			"pivot_rot": Vector3.ZERO,
		},
		{
			"key": EquipmentRig.RightEquip.GOLOK,
			"path": EquipmentRig.GOLOK_PATH,
			"pos": equipment_rig.tps_golok_offset_pos if equipment_rig != null else Vector3(0.010, 0.078, 0.032),
			"rot": equipment_rig.tps_golok_offset_rot_deg if equipment_rig != null else Vector3(-44.17, -90.0, 90.0),
			"sc": equipment_rig.tps_golok_offset_scale if equipment_rig != null else Vector3(0.105, 0.105, 0.105),
			"model_off": equipment_rig.tps_golok_model_offset if equipment_rig != null else Vector3(2.05, -0.144, -0.78),
			"pivot_rot": Vector3.ZERO,
		},
		{
			"key": EquipmentRig.RightEquip.KAYU_SAKTI,
			"path": EquipmentRig.KAYU_SAKTI_PATH,
			"pos": equipment_rig.tps_kayu_sakti_offset_pos if equipment_rig != null else Vector3(0.010, 0.078, 0.032),
			"rot": equipment_rig.tps_kayu_sakti_offset_rot_deg if equipment_rig != null else Vector3(73.74, 90.0, 90.0),
			"sc": equipment_rig.tps_kayu_sakti_offset_scale if equipment_rig != null else Vector3(0.125, 0.125, 0.125),
			"model_off": equipment_rig.tps_kayu_sakti_model_offset if equipment_rig != null else Vector3(1.45, -0.01, 0.04),
			"pivot_rot": Vector3.ZERO,
		},
		{
			"key": EquipmentRig.RightEquip.BELATI_KARAT,
			"path": EquipmentRig.BELATI_KARAT_PATH,
			"pos": equipment_rig.tps_belati_karat_offset_pos if equipment_rig != null else Vector3(0.010, 0.078, 0.032),
			"rot": equipment_rig.tps_belati_karat_offset_rot_deg if equipment_rig != null else Vector3(-73.74, -90.0, -90.0),
			"sc": equipment_rig.tps_belati_karat_offset_scale if equipment_rig != null else Vector3(0.205, 0.205, 0.205),
			"model_off": equipment_rig.tps_belati_karat_model_offset if equipment_rig != null else Vector3(-0.56, 0.0, 0.0),
			"pivot_rot": Vector3.ZERO,
		},
	]
	for ed: Dictionary in eq_defs:
		var ep: String = str(ed["path"])
		if not ResourceLoader.exists(ep):
			continue
		var ps_e: PackedScene = ResourceLoader.load(ep) as PackedScene
		if ps_e == null:
			continue
		var holder: Node3D = Node3D.new()
		holder.position = ed["pos"] as Vector3
		holder.rotation_degrees = ed["rot"] as Vector3
		holder.scale = ed["sc"] as Vector3
		holder.visible = false
		r_anchor.add_child(holder)
		var inst_e: Node3D = ps_e.instantiate() as Node3D
		if inst_e != null:
			var p_rot: Vector3 = ed["pivot_rot"] as Vector3
			var m_off: Vector3 = ed["model_off"] as Vector3
			if p_rot != Vector3.ZERO:
				var piv: Node3D = Node3D.new()
				piv.rotation_degrees = p_rot
				holder.add_child(piv)
				inst_e.position = m_off
				piv.add_child(inst_e)
			else:
				inst_e.position = m_off
				holder.add_child(inst_e)
			_set_tps_visual_layers(inst_e)
		_tps_sockets[int(ed["key"])] = holder
		if int(ed["key"]) == EquipmentRig.RightEquip.FLASHLIGHT:
			_tps_flashlight_muzzle = Marker3D.new()
			_tps_flashlight_muzzle.position = Vector3(0.0, 0.0, 54.0)
			holder.add_child(_tps_flashlight_muzzle)
		elif int(ed["key"]) == EquipmentRig.RightEquip.HANDGUN:
			_tps_muzzle_light = OmniLight3D.new()
			_tps_muzzle_light.light_color = Color(1.0, 0.82, 0.42)
			_tps_muzzle_light.light_energy = 5.5
			_tps_muzzle_light.omni_range = 6.5
			_tps_muzzle_light.shadow_enabled = false
			_tps_muzzle_light.position = Vector3(187.5, -53.7, 1.3)
			_tps_muzzle_light.visible = false
			holder.add_child(_tps_muzzle_light)


func _sync_tps_equipment_visibility() -> void:
	var shoulder_mode: bool = is_shoulder_flashlight_mode()
	if not _tps_sockets.is_empty():
		var cur_eq: int = int(equipment_rig.get_target_right_equip()) if equipment_rig != null else int(EquipmentRig.RightEquip.NONE)
		if shoulder_mode and cur_eq == int(EquipmentRig.RightEquip.FLASHLIGHT):
			cur_eq = int(EquipmentRig.RightEquip.NONE)
		for k: int in _tps_sockets.keys():
			var h: Node3D = _tps_sockets[k] as Node3D
			if h != null and is_instance_valid(h):
				h.visible = (k == cur_eq)
	if _tps_phone_holder != null and is_instance_valid(_tps_phone_holder):
		_tps_phone_holder.visible = _phone_open
	var bp_vis: bool = shoulder_mode or (equipment_rig == null or equipment_rig._backpack_worn)
	if _tps_backpack != null and is_instance_valid(_tps_backpack):
		_tps_backpack.visible = bp_vis
	if _tps_shoulder_flashlight != null and is_instance_valid(_tps_shoulder_flashlight):
		_tps_shoulder_flashlight.visible = shoulder_mode and bp_vis


func _play_tps_action(clip_name: String, duration: float = 0.65, speed: float = 1.0, cancellable_after: float = 0.0) -> void:
	if not GameManager.third_person_camera or _tps_anim == null:
		return
	var sn: StringName = StringName(clip_name)
	if not _tps_anim.has_animation(sn):
		return
	_tps_action_timer = duration
	_tps_action_cancellable_after = cancellable_after
	_tps_current_anim = sn
	_tps_anim.speed_scale = speed
	_tps_anim.play(sn, 0.10)


func _update_tps_camera_and_anim(delta: float, input_vec: Vector2, is_moving: bool, sprinting: bool) -> void:
	if _tps_root == null:
		_sync_camera_perspective()
	_sync_tps_equipment_visibility()
	if _tps_muzzle_timer > 0.0:
		_tps_muzzle_timer = maxf(0.0, _tps_muzzle_timer - delta)
		if _tps_muzzle_timer <= 0.0 and _tps_muzzle_light != null:
			_tps_muzzle_light.visible = false

	# 1. Kamera Over-the-Shoulder rapat (Resident Evil 4 Remake framing + anti-clipping dinding)
	var aiming_pistol: bool = is_handgun_equipped()
	var desired_right: float = 0.46 if aiming_pistol else (0.42 if is_sneaking else 0.44)
	var desired_up: float = -0.02 if aiming_pistol else (0.06 if is_sneaking else 0.02)
	var desired_dist: float = 0.92 if aiming_pistol else (1.18 if is_sneaking else (1.48 if sprinting else 1.28))

	if camera != null and head != null:
		var smooth_k: float = 1.0 - exp(-10.0 * delta)
		_tps_cam_right_cur = lerpf(_tps_cam_right_cur, desired_right, smooth_k)
		_tps_cam_up_cur = lerpf(_tps_cam_up_cur, desired_up, smooth_k)
		var pivot_global: Vector3 = head.global_position
		var cam_basis: Basis = head.global_transform.basis
		var local_offset: Vector3 = Vector3(_tps_cam_right_cur, _tps_cam_up_cur, desired_dist)
		var desired_global: Vector3 = pivot_global + cam_basis * local_offset
		var clipped_dist: float = desired_dist
		var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		if space_state != null:
			if _tps_cam_query == null:
				_tps_cam_query = PhysicsRayQueryParameters3D.new()
				_tps_cam_query.collision_mask = 1
				_tps_cam_query.collide_with_areas = false
				_tps_cam_query.exclude = [get_rid()]
			_tps_cam_query.from = pivot_global
			_tps_cam_query.to = desired_global
			var hit: Dictionary = space_state.intersect_ray(_tps_cam_query)
			if not hit.is_empty():
				var hit_pos: Vector3 = hit["position"] as Vector3
				var total_len: float = pivot_global.distance_to(desired_global)
				var hit_len: float = pivot_global.distance_to(hit_pos)
				if total_len > 0.01:
					var frac: float = clampf((hit_len - 0.22) / total_len, 0.22, 1.0)
					clipped_dist = desired_dist * frac
		var pull_rate: float = 22.0 if clipped_dist < _tps_cam_dist_cur else 10.0
		_tps_cam_dist_cur = lerpf(_tps_cam_dist_cur, clipped_dist, 1.0 - exp(-pull_rate * delta))
		var cam_feel_tps: float = clampf(GameManager.camera_shake_scale, 0.0, 1.0)
		var target_sway_x: float = clampf(-input_vec.x * 0.052, -0.055, 0.055) * cam_feel_tps if (is_moving and not aiming_pistol) else 0.0
		_tps_sway_x = lerpf(_tps_sway_x, target_sway_x, 1.0 - exp(-6.5 * delta))
		var tps_step_y: float = (sin(_bob_time) * (0.014 if sprinting else 0.008) * cam_feel_tps) if (is_moving and not aiming_pistol) else 0.0
		var scale_ratio: float = _tps_cam_dist_cur / maxf(desired_dist, 0.01)
		var tps_target_pos: Vector3 = Vector3((_tps_cam_right_cur + _tps_sway_x) * scale_ratio, (_tps_cam_up_cur + tps_step_y) * scale_ratio, _tps_cam_dist_cur)
		var blend_ease: float = _tps_blend * _tps_blend * (3.0 - 2.0 * _tps_blend)
		camera.position = Vector3(0.0, 0.0, -0.06).lerp(tps_target_pos, blend_ease)

	# 2. Orientasi tubuh RE4 Remake:
	# - Saat membidik pistol: tubuh terkunci lurus menghadap kamera untuk 8-way strafe/backpedal.
	# - Saat eksplorasi bebas (jalan/lari/jongkok tanpa pistol): tubuh berputar halus mengikuti arah gerak
	#   agar tidak pernah moonwalk atau memakai pose pistol saat mundur/strafe!
	if _tps_model != null:
		if not _tps_body_yaw_ready:
			_tps_world_body_yaw = rotation.y
			_tps_body_yaw_ready = true
		if aiming_pistol or _tps_action_timer > 0.0:
			_tps_world_body_yaw = lerp_angle(_tps_world_body_yaw, rotation.y, 1.0 - exp(-14.0 * delta))
		elif is_moving and not is_sneaking:
			var move_yaw_off: float = atan2(-input_vec.x, -input_vec.y)
			_tps_world_body_yaw = lerp_angle(_tps_world_body_yaw, rotation.y + move_yaw_off, 1.0 - exp(-11.0 * delta))
		elif is_moving and is_sneaking:
			var sneak_yaw_off: float = clampf(-input_vec.x * deg_to_rad(24.0), -0.45, 0.45)
			_tps_world_body_yaw = lerp_angle(_tps_world_body_yaw, rotation.y + sneak_yaw_off, 1.0 - exp(-11.0 * delta))
		# Jika diam (tidak ada input WASD/analog) dan tidak membidik pistol, tubuh Bima tetap diam di orientasi dunia terakhir
		_tps_mesh_yaw_offset = wrapf(_tps_world_body_yaw - rotation.y, -PI, PI)
		_tps_model.rotation.y = PI + _tps_mesh_yaw_offset

	# 3. State Machine Animasi Full-Body (30 klip Action Adventure + Pistol + Combat, tempo sinkron kecepatan gerak)
	if _tps_anim == null:
		return

	var airborne_now: bool = not is_on_floor()
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()

	# Deteksi mendarat (hard landing / roll dari Action Adventure Pack)
	if airborne_now:
		_tps_peak_fall_speed = maxf(_tps_peak_fall_speed, -velocity.y)
	elif _tps_was_airborne:
		var fall_spd: float = _tps_peak_fall_speed
		_tps_peak_fall_speed = 0.0
		if not aiming_pistol and fall_spd > 7.8 and _tps_anim.has_animation(&"roll"):
			_play_tps_action("roll", 0.85, 1.75, 0.35)
		elif not aiming_pistol and fall_spd > 5.0 and _tps_anim.has_animation(&"land"):
			_play_tps_action("land", 0.52, 2.20, 0.20)
	_tps_was_airborne = airborne_now

	# Transisi jongkok pistol (stand <-> kneel) hanya saat memegang pistol
	if aiming_pistol and is_sneaking != _tps_was_sneaking and not airborne_now and _tps_action_timer <= 0.0:
		if is_sneaking and _tps_anim.has_animation(&"pistol_stand_to_kneel"):
			_play_tps_action("pistol_stand_to_kneel", 0.38, 1.90, 0.15)
		elif (not is_sneaking) and _tps_anim.has_animation(&"pistol_kneel_to_stand"):
			_play_tps_action("pistol_kneel_to_stand", 0.42, 2.40, 0.15)
	_tps_was_sneaking = is_sneaking

	_update_pending_stone_throw(delta)

	# One-shot action timer (izinkan cancel halus jika pemain bergerak setelah fase grab/impact selesai)
	if _tps_action_timer > 0.0:
		_tps_action_timer = maxf(0.0, _tps_action_timer - delta)
		if _tps_action_cancellable_after > 0.0 and _tps_action_timer <= _tps_action_cancellable_after and is_moving:
			_tps_action_timer = 0.0
		else:
			return

	var desired_anim: StringName = &"idle"
	var anim_speed: float = 1.0

	if is_climbing_ladder and _tps_anim.has_animation(&"climb_ladder"):
		desired_anim = &"climb_ladder"
		anim_speed = 1.15 if (absf(velocity.y) > 0.15 or is_moving) else 0.0
	elif airborne_now:
		if aiming_pistol and _tps_anim.has_animation(&"pistol_jump"):
			desired_anim = &"pistol_jump"
			anim_speed = 1.15
		else:
			desired_anim = &"jump" if velocity.y > 0.5 else &"fall"
			anim_speed = 1.0
	elif aiming_pistol:
		# === MODE PISTOL (RE4 OVER-THE-SHOULDER) ===
		if is_sneaking:
			if is_moving:
				desired_anim = &"pistol_walk_back" if input_vec.y > 0.35 else &"pistol_walk"
				anim_speed = clampf(horiz_speed / 2.2, 0.65, 1.05)
			else:
				desired_anim = &"pistol_crouch_idle"
				anim_speed = 1.0
		elif is_moving:
			var back_move: bool = input_vec.y > 0.35
			var strafe_dom: bool = absf(input_vec.x) > absf(input_vec.y) * 1.15
			if back_move:
				desired_anim = &"pistol_run_back" if sprinting else &"pistol_walk_back"
				anim_speed = clampf(horiz_speed / (3.35 if sprinting else 1.42), 0.80, 1.45)
			elif strafe_dom:
				desired_anim = &"pistol_strafe_l" if input_vec.x < 0.0 else &"pistol_strafe_r"
				anim_speed = clampf(horiz_speed / (2.44 if input_vec.x < 0.0 else 2.16), 0.80, 1.45)
			else:
				desired_anim = &"pistol_run" if sprinting else &"pistol_walk"
				anim_speed = clampf(horiz_speed / (4.80 if sprinting else 2.58), 0.80, 1.45)
		else:
			desired_anim = &"pistol_idle"
			anim_speed = 1.0
	elif is_sneaking:
		# === MODE JONGKOK BIASA (CLEAN SURVIVAL CROUCH, TANPA POSE MENEMPEL DINDING) ===
		if is_moving:
			desired_anim = &"crouch_walk" if _tps_anim.has_animation(&"crouch_walk") else (&"crouch_walk_l" if input_vec.x < -0.15 else &"crouch_walk_r")
			anim_speed = clampf(horiz_speed / 1.45, 0.80, 1.35)
		else:
			desired_anim = &"crouch_idle"
			anim_speed = 1.0
	else:
		# === MODE EKSPLORASI BEBAS (NON-PISTOL, ACTION ADVENTURE PACK) ===
		if is_moving:
			if sprinting:
				desired_anim = &"run"
				anim_speed = clampf(horiz_speed / 4.58, 0.90, 1.50)
			else:
				desired_anim = &"walk"
				anim_speed = clampf(horiz_speed / 1.73, 0.85, 1.50)
		else:
			if _tps_was_sprinting and _tps_anim.has_animation(&"run_to_stop"):
				_tps_was_sprinting = false
				_play_tps_action("run_to_stop", 0.55, 1.45, 0.25)
				return
			_tps_idle_alt_timer -= delta
			if _tps_idle_alt_timer <= 0.0:
				_tps_idle_alt_timer = randf_range(7.0, 12.0)
				if _tps_current_anim == &"idle" and _tps_anim.has_animation(&"idle_alt"):
					desired_anim = &"idle_alt"
				elif _tps_current_anim == &"idle_alt" and _tps_anim.has_animation(&"idle_3"):
					desired_anim = &"idle_3"
				else:
					desired_anim = &"idle"
			else:
				desired_anim = _tps_current_anim if (_tps_current_anim == &"idle" or _tps_current_anim == &"idle_alt" or _tps_current_anim == &"idle_3") else &"idle"
			anim_speed = 1.0

	_tps_was_sprinting = (is_moving and sprinting and not is_sneaking and not aiming_pistol)
	if (desired_anim != _tps_current_anim or not _tps_anim.is_playing()) and _tps_anim.has_animation(desired_anim):
		_tps_anim.play(desired_anim, 0.16)
		_tps_current_anim = desired_anim
	_tps_anim.speed_scale = anim_speed


func _ensure_muzzle_flash_materials() -> void:
	if _muzzle_star_mat != null and _muzzle_jet_mat != null:
		return
	var star_img: Image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y: int in range(64):
		var ny: float = (float(y) + 0.5) / 32.0 - 1.0
		for x: int in range(64):
			var nx: float = (float(x) + 0.5) / 32.0 - 1.0
			var r: float = sqrt(nx * nx + ny * ny)
			var ang: float = atan2(ny, nx)
			var spikes: float = 0.50 + 0.34 * pow(absf(cos(ang * 3.5)), 2.2) + 0.16 * pow(absf(sin(ang * 2.5 + 0.55)), 2.6)
			var nr: float = r / maxf(spikes, 0.05)
			if nr >= 1.0:
				star_img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
			else:
				var core: float = clampf(1.0 - r / 0.32, 0.0, 1.0)
				var glow: float = pow(clampf(1.0 - nr, 0.0, 1.0), 1.45)
				var col: Color = Color(0.98, 0.34, 0.04, glow).lerp(Color(1.0, 0.78, 0.22, glow), clampf(1.0 - nr * 1.15, 0.0, 1.0))
				col = col.lerp(Color(1.0, 0.99, 0.90, 1.0), core * core)
				col.a = clampf(glow * 1.15 + core * 0.5, 0.0, 1.0)
				star_img.set_pixel(x, y, col)
	var star_tex: ImageTexture = ImageTexture.create_from_image(star_img)
	_muzzle_star_mat = StandardMaterial3D.new()
	_muzzle_star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_muzzle_star_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_muzzle_star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_muzzle_star_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_muzzle_star_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_muzzle_star_mat.albedo_texture = star_tex
	_muzzle_star_mat.albedo_color = Color(1.0, 0.95, 0.82, 1.0)

	var jet_img: Image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y: int in range(64):
		var v: float = (float(y) + 0.5) / 32.0 - 1.0
		for x: int in range(64):
			var u: float = (float(x) + 0.5) / 64.0
			var env: float = pow(sin(clampf(u, 0.0, 1.0) * PI), 0.72) * (1.0 - 0.35 * u)
			env *= (0.86 + 0.14 * sin(u * 15.0 + 0.4))
			var nv: float = absf(v) / maxf(env, 0.02)
			if nv >= 1.0 or u >= 0.99:
				jet_img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
			else:
				var a: float = pow(1.0 - nv, 1.35) * (1.0 - pow(u, 2.2))
				var hot: float = clampf((1.0 - u * 1.9) * (1.0 - nv * 0.8), 0.0, 1.0)
				var mid: float = clampf(1.0 - u * 1.1, 0.0, 1.0)
				var col: Color = Color(0.95, 0.28, 0.03, a).lerp(Color(1.0, 0.68, 0.16, a), mid)
				col = col.lerp(Color(1.0, 0.98, 0.86, 1.0), hot * hot)
				col.a = clampf(a * 1.25, 0.0, 1.0)
				jet_img.set_pixel(x, y, col)
	var jet_tex: ImageTexture = ImageTexture.create_from_image(jet_img)
	_muzzle_jet_mat = StandardMaterial3D.new()
	_muzzle_jet_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_muzzle_jet_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_muzzle_jet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_muzzle_jet_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_muzzle_jet_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_muzzle_jet_mat.albedo_texture = jet_tex
	_muzzle_jet_mat.albedo_color = Color(1.0, 0.94, 0.78, 1.0)


func _create_muzzle_flash_node(forward_axis: Vector3) -> Node3D:
	_ensure_muzzle_flash_materials()
	var root: Node3D = Node3D.new()
	root.name = "MuzzleFlashVFX"
	root.visible = false
	var fwd: Vector3 = forward_axis.normalized()
	var up_ref: Vector3 = Vector3.UP if absf(fwd.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var side_a: Vector3 = fwd.cross(up_ref).normalized()
	var side_b: Vector3 = fwd.cross(side_a).normalized()

	var mesh: ArrayMesh = ArrayMesh.new()
	# Surface 0: 3 sirip api memanjang ke depan moncong senjata
	var st_jet: SurfaceTool = SurfaceTool.new()
	st_jet.begin(Mesh.PRIMITIVE_TRIANGLES)
	var jet_len: float = 0.27
	var jet_half_w: float = 0.105
	for i: int in range(3):
		var ang: float = float(i) * (PI / 3.0)
		var dir_w: Vector3 = side_a * cos(ang) + side_b * sin(ang)
		var p0: Vector3 = -dir_w * jet_half_w
		var p1: Vector3 = dir_w * jet_half_w
		var p2: Vector3 = fwd * jet_len + dir_w * jet_half_w
		var p3: Vector3 = fwd * jet_len - dir_w * jet_half_w
		st_jet.set_uv(Vector2(0.0, 0.0))
		st_jet.add_vertex(p0)
		st_jet.set_uv(Vector2(0.0, 1.0))
		st_jet.add_vertex(p1)
		st_jet.set_uv(Vector2(1.0, 1.0))
		st_jet.add_vertex(p2)
		st_jet.set_uv(Vector2(0.0, 0.0))
		st_jet.add_vertex(p0)
		st_jet.set_uv(Vector2(1.0, 1.0))
		st_jet.add_vertex(p2)
		st_jet.set_uv(Vector2(1.0, 0.0))
		st_jet.add_vertex(p3)
	st_jet.commit(mesh)
	mesh.surface_set_material(0, _muzzle_jet_mat)

	# Surface 1: kilatan bintang api terang di ujung laras (terlihat jelas dari FPS & TPS)
	var st_star: SurfaceTool = SurfaceTool.new()
	st_star.begin(Mesh.PRIMITIVE_TRIANGLES)
	var star_specs: Array[Vector3] = [
		Vector3(0.024, 0.115, 0.0),
		Vector3(0.062, 0.082, 0.52),
	]
	for spec: Vector3 in star_specs:
		var z_off: float = spec.x
		var hs: float = spec.y
		var rot_a: float = spec.z
		var ax: Vector3 = side_a * cos(rot_a) + side_b * sin(rot_a)
		var ay: Vector3 = -side_a * sin(rot_a) + side_b * cos(rot_a)
		var c: Vector3 = fwd * z_off
		var q0: Vector3 = c - ax * hs - ay * hs
		var q1: Vector3 = c + ax * hs - ay * hs
		var q2: Vector3 = c + ax * hs + ay * hs
		var q3: Vector3 = c - ax * hs + ay * hs
		st_star.set_uv(Vector2(0.0, 0.0))
		st_star.add_vertex(q0)
		st_star.set_uv(Vector2(1.0, 0.0))
		st_star.add_vertex(q1)
		st_star.set_uv(Vector2(1.0, 1.0))
		st_star.add_vertex(q2)
		st_star.set_uv(Vector2(0.0, 0.0))
		st_star.add_vertex(q0)
		st_star.set_uv(Vector2(1.0, 1.0))
		st_star.add_vertex(q2)
		st_star.set_uv(Vector2(0.0, 1.0))
		st_star.add_vertex(q3)
	st_star.commit(mesh)
	mesh.surface_set_material(1, _muzzle_star_mat)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	root.add_child(mi)
	return root


func _trigger_handgun_muzzle_flash() -> void:
	_muzzle_flash_timer = MUZZLE_FLASH_DURATION
	if not GameManager.third_person_camera:
		if (_fps_muzzle_flash == null or not is_instance_valid(_fps_muzzle_flash)) and equipment_rig != null:
			var fps_light: Node = equipment_rig.find_child("HandgunMuzzleLight", true, false)
			if fps_light is Node3D:
				_fps_muzzle_flash = _create_muzzle_flash_node(Vector3(0.0, 0.0, 1.0))
				(fps_light as Node3D).add_child(_fps_muzzle_flash)
		if _fps_muzzle_flash != null and is_instance_valid(_fps_muzzle_flash):
			var p_node: Node3D = _fps_muzzle_flash.get_parent() as Node3D
			var parent_sc: float = p_node.global_transform.basis.get_scale().x if p_node != null else 0.00105
			_fps_muzzle_base_scale = (1.0 / maxf(parent_sc, 0.0001)) * randf_range(0.90, 1.22)
			_fps_muzzle_flash.rotation = Vector3(0.0, 0.0, randf() * TAU)
			_fps_muzzle_flash.scale = Vector3.ONE * _fps_muzzle_base_scale
			_fps_muzzle_flash.visible = true
		if _tps_muzzle_flash != null and is_instance_valid(_tps_muzzle_flash):
			_tps_muzzle_flash.visible = false
	else:
		if (_tps_muzzle_flash == null or not is_instance_valid(_tps_muzzle_flash)) and _tps_muzzle_light != null and is_instance_valid(_tps_muzzle_light):
			_tps_muzzle_flash = _create_muzzle_flash_node(Vector3(1.0, 0.0, 0.0))
			_tps_muzzle_light.add_child(_tps_muzzle_flash)
		if _tps_muzzle_flash != null and is_instance_valid(_tps_muzzle_flash):
			var tps_sc: float = _tps_muzzle_light.global_transform.basis.get_scale().x if _tps_muzzle_light != null else 0.00090
			_tps_muzzle_base_scale = (1.0 / maxf(tps_sc, 0.0001)) * randf_range(0.92, 1.25)
			_tps_muzzle_flash.rotation = Vector3(randf() * TAU, 0.0, 0.0)
			_tps_muzzle_flash.scale = Vector3.ONE * _tps_muzzle_base_scale
			_tps_muzzle_flash.visible = true
		if _fps_muzzle_flash != null and is_instance_valid(_fps_muzzle_flash):
			_fps_muzzle_flash.visible = false


func _update_muzzle_flash(delta: float) -> void:
	if _muzzle_flash_timer <= 0.0:
		return
	_muzzle_flash_timer = maxf(0.0, _muzzle_flash_timer - delta)
	if _muzzle_flash_timer <= 0.0:
		if _fps_muzzle_flash != null and is_instance_valid(_fps_muzzle_flash):
			_fps_muzzle_flash.visible = false
		if _tps_muzzle_flash != null and is_instance_valid(_tps_muzzle_flash):
			_tps_muzzle_flash.visible = false
		return
	var frac: float = _muzzle_flash_timer / MUZZLE_FLASH_DURATION
	var pulse: float = 0.62 + 0.48 * sqrt(frac)
	if _fps_muzzle_flash != null and is_instance_valid(_fps_muzzle_flash) and _fps_muzzle_flash.visible:
		_fps_muzzle_flash.scale = Vector3.ONE * (_fps_muzzle_base_scale * pulse)
	if _tps_muzzle_flash != null and is_instance_valid(_tps_muzzle_flash) and _tps_muzzle_flash.visible:
		_tps_muzzle_flash.scale = Vector3.ONE * (_tps_muzzle_base_scale * pulse)
