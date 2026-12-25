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
	var is_mob_cam_r: bool = OS.has_feature("android") or OS.has_feature("mobile")
	camera.far = 62.0 if GameManager.gfx_low_fx else (96.0 if GameManager.quality_low else (112.0 if is_mob_cam_r else 150.0))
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
	_apply_flashlight_state()
	call_deferred("_prewarm_equipment_shaders")


func _on_graphics_settings_changed() -> void:
	if camera != null:
		var is_mob_cam_u: bool = OS.has_feature("android") or OS.has_feature("mobile")
		camera.far = 62.0 if GameManager.gfx_low_fx else (96.0 if GameManager.quality_low else (112.0 if is_mob_cam_u else 150.0))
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
	var scale_shake: float = clampf(GameManager.camera_shake_scale, 0.0, 1.0)
	if scale_shake <= 0.02:
		return
	_shake_strength = maxf(_shake_strength, clampf(trauma, 0.0, 0.65) * scale_shake)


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

	if _phone_open:
		if event.is_action_pressed("pause"):
			phone_toggle_requested.emit()
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var mm: InputEventMouseMotion = event
		rotate_look(-mm.relative.x * GameManager.look_sensitivity, -mm.relative.y * GameManager.look_sensitivity)
	elif event is InputEventMouseButton and not GameManager.is_touch_mode():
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
	head.rotation.x = _pitch
	_fl_lag_yaw = clampf(_fl_lag_yaw - yaw_delta * 0.55, -0.10, 0.10)
	_fl_lag_pitch = clampf(_fl_lag_pitch - pitch_delta * 0.45, -0.08, 0.08)
	if equipment_rig != null:
		equipment_rig.set_look_pitch(_pitch)
		equipment_rig.add_look_sway(yaw_delta, pitch_delta)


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
	if equipment_rig != null:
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
	add_camera_punch(0.24)
	rotate_look(0.0, deg_to_rad(2.8))
	if camera != null:
		var origin: Vector3 = camera.global_position
		var forward: Vector3 = -camera.global_transform.basis.z
		QuestManager.handgun_fired.emit(origin, forward)
	QuestManager.inventory_updated.emit()
	equipment_changed.emit()


func unequip_right_item() -> void:
	if GameManager.flashlight_on:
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


func trigger_interact() -> void:
	if input_locked:
		return
	if _current_target != null and is_instance_valid(_current_target) and _current_target.can_interact():
		var is_chop: bool = _current_target.action_id.begins_with("clear_yard_log_") or _current_target.action_id.begins_with("clear_patrol_log_") or _current_target.action_id.begins_with("clear_extra_log_")
		if (_current_target.action_id == "ch7_seal_altar" and QuestManager.is_ch7_lanterns_done()) or _current_target.action_id == "ch7_attack_boss" or _current_target.action_id.begins_with("ch7_attack_stalker_") or _current_target.action_id.begins_with("ch2_attack_monster_"):
			is_chop = true
		if is_chop and is_melee_on_cooldown():
			return
		var is_log_chop: bool = _current_target.action_id.begins_with("clear_yard_log_") or _current_target.action_id.begins_with("clear_patrol_log_") or _current_target.action_id.begins_with("clear_extra_log_")
		var can_swing_melee: bool = has_axe() if is_log_chop else has_any_melee()
		if is_chop and can_swing_melee and equipment_rig != null:
			GameManager.flashlight_on = false
			_apply_flashlight_state()
			var wid_i: String = get_active_melee_weapon()
			var melee_eq: EquipmentRig.RightEquip = EquipmentRig.RightEquip.BELATI_KARAT if wid_i == "belati_karat" else (EquipmentRig.RightEquip.KAYU_SAKTI if wid_i == "kayu_sakti" else (EquipmentRig.RightEquip.GOLOK if wid_i == "golok" else EquipmentRig.RightEquip.AXE))
			equipment_rig.request_right_equip(melee_eq)
			start_melee_cooldown(wid_i)
			equipment_rig.trigger_swing(true)
			AudioManager.play_sfx("res://assets/audio/sfx/axe_draw.ogg", -8.0, 0.24 if wid_i == "belati_karat" else (0.16 if wid_i == "golok" else (-0.06 if wid_i == "kayu_sakti" else 0.10)))
			equipment_changed.emit()
		elif equipment_rig != null:
			equipment_rig.trigger_swing(false)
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
	_stamina_exhausted = false
	global_position = pos
	velocity = Vector3.ZERO
	rotation.y = yaw_rad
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
		velocity = Vector3.ZERO
		if equipment_rig != null:
			equipment_rig.update_animation(delta, false, false, _pitch, 0.0)
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		_air_fall_speed = maxf(_air_fall_speed, -velocity.y)
	else:
		if not _was_on_floor and _air_fall_speed > 2.2:
			_land_dip = maxf(_land_dip, clampf(_air_fall_speed * 0.016, 0.025, 0.11))
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -13.0, 0.08)
			_trigger_haptic(18)
		_air_fall_speed = 0.0
		velocity.y = -0.1
	_was_on_floor = is_on_floor()
	if _melee_cooldown_timer > 0.0:
		_melee_cooldown_timer = maxf(0.0, _melee_cooldown_timer - delta)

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

	var wants_sprint: bool = (Input.is_action_pressed("sprint") or _virtual_sprint) and input_vec.length() > 0.25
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
			var step_vol: float = -14.0 if sprinting else (-24.0 if is_sneaking else -18.0)
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", step_vol + (-2.5 if in_water else 0.0), 0.16 if in_water else 0.14)
			if in_water:
				_water_ripple_pos = Vector3(global_position.x, global_position.y + water_depth, global_position.z)
				_water_ripple_age = 0.0
				_water_ripple_strength = 0.95 if sprinting else (0.45 if is_sneaking else 0.72)
			if not is_sneaking and _wood_creak_cooldown <= 0.0 and _is_standing_on_wood_surface():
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
	var bob_x: float = (cos(_bob_time * 0.5) * move_bob_amp * 0.45 * cam_feel_scale) if is_moving else 0.0
	var strafe_roll: float = -input_vec.x * deg_to_rad(1.45) * cam_feel_scale if is_moving else 0.0
	head.position = Vector3(shake_x + bob_x, _current_cam_height + bob_y * cam_feel_scale - _land_dip * cam_feel_scale + shake_y, 0.0)
	head.rotation.z = lerpf(head.rotation.z, shake_roll + strafe_roll, 1.0 - exp(-12.0 * delta))
	_fl_lag_yaw = lerpf(_fl_lag_yaw, 0.0, 1.0 - exp(-10.5 * delta))
	_fl_lag_pitch = lerpf(_fl_lag_pitch, 0.0, 1.0 - exp(-10.5 * delta))
	if flashlight != null:
		flashlight.rotation.y = _fl_lag_yaw * cam_feel_scale
		flashlight.rotation.x = _fl_lag_pitch * cam_feel_scale
	if camera != null and not input_locked and GameManager.state == GameManager.GameState.PLAYING:
		var target_fov: float = _base_fov + (5.5 if sprinting else (-1.8 if is_sneaking else 0.0))
		camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-7.5 * delta))

	# Sinkronisasi jika baterai senter habis otomatis di GameManager
	if not GameManager.flashlight_on and equipment_rig != null and equipment_rig.active_right_equip == EquipmentRig.RightEquip.FLASHLIGHT:
		equipment_rig.request_right_equip(EquipmentRig.RightEquip.NONE)
		equipment_changed.emit()

	if _character_root != null:
		# Geser tubuh Bima sedikit ke belakang saat berlari/menunduk agar torso tidak terpotong near-plane kamera
		var look_down_t: float = clampf((-_pitch - 0.30) / 0.95, 0.0, 1.0)
		var target_body_z: float = 0.08 + (0.14 if sprinting else 0.0) + look_down_t * 0.11
		_character_root.position.z = lerpf(_character_root.position.z, target_body_z, 1.0 - exp(-12.0 * delta))
	if equipment_rig != null:
		equipment_rig.update_animation(delta, is_moving, sprinting, _pitch, bob_y, is_sneaking, not is_on_floor())

	# Flashlight sync & burst flicker (baterai lemah <20% + interferensi entitas horor mendekat)
	if _last_flashlight_on != GameManager.flashlight_on:
		if _last_flashlight_on and not GameManager.flashlight_on and GameManager.flashlight_battery <= 0.5:
			_phone_emergency_light_on = true
			GameManager.push_notification("Baterai Senter Habis", "Lampu layar HP otomatis menyala redup untuk jarak dekat. Cari baterai cadangan atau Getah Pinus.", 4.2)
		_apply_flashlight_state()
	_low_batt_click_cd = maxf(0.0, _low_batt_click_cd - delta)
	if GameManager.flashlight_on and not _prewarming:
		var base_energy: float = 12.2 if GameManager.gfx_low_fx else 11.5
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
	if not _phone_open and equipment_rig != null and equipment_rig.has_flashlight_muzzle():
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
	if character_model == null:
		return
	var outfit_path: String = "res://assets/textures/bima_polhut_outfit.png"
	if not ResourceLoader.exists(outfit_path):
		return
	var outfit_tex: Texture2D = ResourceLoader.load(outfit_path) as Texture2D
	if outfit_tex == null:
		return
	var stack: Array[Node] = [character_model]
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
							var dup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
							dup.albedo_texture = outfit_tex
							dup.cull_mode = BaseMaterial3D.CULL_DISABLED
							mi.set_surface_override_material(s_i, dup)
		for child: Node in cur.get_children():
			stack.append(child)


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
	# Jika mengenai dinding/penghalang sebelum mencapai objek (toleransi 0.35m untuk meja/rak), tolak interaksi!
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
			if cand.can_interact() and _has_line_of_sight(cand):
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
			var to_item: Vector3 = item.global_position - cam_pos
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


func _is_standing_on_wood_surface() -> bool:
	var col: KinematicCollision3D = get_last_slide_collision()
	if col == null:
		return false
	var obj: Object = col.get_collider()
	if obj == null or not (obj is Node):
		return false
	var nm: String = (obj as Node).name.to_lower()
	return nm.contains("wood") or nm.contains("floor") or nm.contains("porch") or nm.contains("bridge") or nm.contains("plank") or nm.contains("house") or nm.contains("pos") or nm.contains("station") or nm.contains("office") or nm.contains("stair") or nm.contains("deck")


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
	if not hit.is_empty():
		var col_obj: Object = hit.get("collider")
		if col_obj is Node:
			var nm: String = (col_obj as Node).name.to_lower()
			var is_foliage: bool = nm.contains("tree") or nm.contains("leaf") or nm.contains("foliage") or nm.contains("bush") or nm.contains("bamboo") or nm.contains("canopy") or nm.contains("branch")
			now_indoors = not is_foliage
	if now_indoors != _is_indoors:
		_is_indoors = now_indoors
		if AudioManager != null and AudioManager.has_method("set_indoor_acoustic"):
			AudioManager.set_indoor_acoustic(_is_indoors)
