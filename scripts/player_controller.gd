class_name PlayerController
extends CharacterBody3D

signal target_changed(target: Interactable)
signal phone_toggle_requested()

const WALK_SPEED: float = 4.6
const SPRINT_SPEED: float = 7.4
const GRAVITY: float = 20.0
const CAMERA_HEIGHT: float = 1.66

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay

var _hand_pivot: Node3D = null
var _hand_base_pos: Vector3 = Vector3(0.32, -0.24, -0.50)
var _hand_raise_blend: float = 0.0
var _swing_timer: float = 0.0

var _phone_pivot: Node3D = null
var _phone_base_pos: Vector3 = Vector3(-0.24, -0.22, -0.44)
var _phone_open: bool = false
var _phone_raise_blend: float = 0.0

var _pitch: float = 0.0
var _bob_time: float = 0.0
var _idle_time: float = 0.0
var _step_timer: float = 0.0
var _virtual_move: Vector2 = Vector2.ZERO
var _virtual_sprint: bool = false
var _current_target: Interactable = null
var _shake_strength: float = 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	camera.near = 0.12
	camera.far = 165.0
	flashlight.visible = GameManager.flashlight_on
	flashlight.shadow_enabled = not GameManager.quality_low
	_hand_raise_blend = 1.0 if GameManager.flashlight_on else 0.0
	_setup_first_person_hand()
	_setup_phone_hand()
	GameManager.horror_pulse.connect(_on_horror_pulse)


func _make_skin_material(double_sided: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	# Warna kulit sawo matang hangat realistis (tidak pucat/putih!) dengan tekstur detail Gemini
	mat.albedo_color = Color(0.84, 0.68, 0.54)
	mat.roughness = 0.78
	mat.metallic = 0.0
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(3.2, 3.2, 3.2)
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/hand_skin_detail.png"):
		mat.albedo_texture = ResourceLoader.load("res://assets/textures/hand_skin_detail.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/hand_skin_detail_normal.png"):
		mat.normal_enabled = true
		mat.normal_scale = 0.75
		mat.normal_texture = ResourceLoader.load("res://assets/textures/hand_skin_detail_normal.png") as Texture2D
	return mat


func _make_sleeve_material(double_sided: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.30, 0.19)
	mat.roughness = 0.90
	mat.metallic = 0.0
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(2.8, 2.8, 2.8)
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/fabric_canvas.png"):
		mat.albedo_texture = ResourceLoader.load("res://assets/textures/fabric_canvas.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/fabric_canvas_normal.png"):
		mat.normal_enabled = true
		mat.normal_scale = 0.65
		mat.normal_texture = ResourceLoader.load("res://assets/textures/fabric_canvas_normal.png") as Texture2D
	return mat


func _apply_hand_materials(root_node: Node, skin_mat: Material, sleeve_mat: Material) -> void:
	if root_node is MeshInstance3D:
		var mi: MeshInstance3D = root_node as MeshInstance3D
		if mi.mesh != null:
			for s_idx: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(s_idx)
				var mname: String = smat.resource_name.to_lower() if smat != null else ""
				if mname.contains("skin"):
					mi.set_surface_override_material(s_idx, skin_mat)
				elif mname.contains("sleeve") or mname.contains("uniform"):
					mi.set_surface_override_material(s_idx, sleeve_mat)
	for child: Node in root_node.get_children():
		_apply_hand_materials(child, skin_mat, sleeve_mat)


func _extract_hand_only_mesh(root_node: Node, skin_mat: Material, sleeve_mat: Material) -> ArrayMesh:
	# Ekstrak hanya permukaan kulit & lengan dari bima_hand_flashlight.glb (tanpa senter) untuk tangan kiri proporsional!
	var out_mesh: ArrayMesh = ArrayMesh.new()
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null:
				for s_idx: int in range(mi.mesh.get_surface_count()):
					var smat: Material = mi.mesh.surface_get_material(s_idx)
					var mname: String = smat.resource_name.to_lower() if smat != null else ""
					if not (mname.contains("skin") or mname.contains("sleeve") or mname.contains("uniform")):
						continue
					var arrays: Array = mi.mesh.surface_get_arrays(s_idx)
					var dst_idx: int = out_mesh.get_surface_count()
					out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
					out_mesh.surface_set_material(dst_idx, skin_mat if mname.contains("skin") else sleeve_mat)
		for ch: Node in cur.get_children():
			stack.append(ch)
	return out_mesh


func _setup_first_person_hand() -> void:
	_hand_pivot = Node3D.new()
	_hand_pivot.name = "FirstPersonHandPivot"
	_hand_pivot.position = _hand_base_pos
	# Sembunyikan tangan senter ketika senter sedang OFF!
	_hand_pivot.visible = GameManager.flashlight_on
	camera.add_child(_hand_pivot)

	var path: String = "res://assets/models/bima_hand_flashlight.glb"
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is PackedScene:
			var inst: Node = (res as PackedScene).instantiate()
			if inst is Node3D:
				var hand_node: Node3D = inst as Node3D
				hand_node.scale = Vector3.ONE * 0.72
				hand_node.rotation_degrees = Vector3(-88.0, 2.0, 26.0)
				_apply_hand_materials(hand_node, _make_skin_material(false), _make_sleeve_material(false))
				_hand_pivot.add_child(hand_node)
				return
			inst.queue_free()

	var fb: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.032
	cyl.bottom_radius = 0.026
	cyl.height = 0.24
	fb.mesh = cyl
	fb.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.15, 0.16)
	mat.metallic = 0.6
	mat.roughness = 0.35
	fb.material_override = mat
	_hand_pivot.add_child(fb)


func _setup_phone_hand() -> void:
	_phone_pivot = Node3D.new()
	_phone_pivot.name = "FirstPersonPhonePivot"
	_phone_pivot.position = _phone_base_pos + Vector3(-0.08, -0.38, 0.16)
	_phone_pivot.visible = false
	camera.add_child(_phone_pivot)

	# Bangun ulang tangan kiri proporsional dari bima_hand_flashlight.glb (mirror X, tanpa senter) + body HP 3D
	var path: String = "res://assets/models/bima_hand_flashlight.glb"
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is PackedScene:
			var inst: Node = (res as PackedScene).instantiate()
			var left_mesh: ArrayMesh = _extract_hand_only_mesh(inst, _make_skin_material(true), _make_sleeve_material(true))
			inst.free()
			if left_mesh.get_surface_count() > 0:
				var left_mi: MeshInstance3D = MeshInstance3D.new()
				left_mi.name = "MirroredLeftHand"
				left_mi.mesh = left_mesh
				left_mi.scale = Vector3(-0.62, 0.62, 0.62)
				left_mi.rotation_degrees = Vector3(-84.0, -6.0, -22.0)
				_phone_pivot.add_child(left_mi)

	# Body Smartphone 3D rapi di genggaman tangan kiri
	var phone_body: MeshInstance3D = MeshInstance3D.new()
	phone_body.name = "SmartphoneMesh"
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.082, 0.158, 0.011)
	phone_body.mesh = bm
	phone_body.position = Vector3(0.03, 0.05, -0.02)
	phone_body.rotation_degrees = Vector3(-12.0, 14.0, -4.0)
	var pmat: StandardMaterial3D = StandardMaterial3D.new()
	pmat.albedo_color = Color(0.07, 0.08, 0.10)
	pmat.metallic = 0.45
	pmat.roughness = 0.25
	phone_body.material_override = pmat
	_phone_pivot.add_child(phone_body)

	var screen_mi: MeshInstance3D = MeshInstance3D.new()
	screen_mi.name = "SmartphoneScreen"
	var sm: BoxMesh = BoxMesh.new()
	sm.size = Vector3(0.074, 0.144, 0.002)
	screen_mi.mesh = sm
	screen_mi.position = Vector3(0.0, 0.0, 0.006)
	var smat: StandardMaterial3D = StandardMaterial3D.new()
	smat.albedo_color = Color(0.14, 0.22, 0.26)
	smat.emission_enabled = true
	smat.emission = Color(0.18, 0.30, 0.36)
	smat.emission_energy_multiplier = 0.85
	screen_mi.material_override = smat
	phone_body.add_child(screen_mi)


func set_phone_open(opened: bool) -> void:
	_phone_open = opened
	if opened and _phone_pivot != null:
		_phone_pivot.visible = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED)


func _on_horror_pulse(intensity: float) -> void:
	_shake_strength = maxf(_shake_strength, intensity * 0.25)


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	if event is InputEventKey:
		var ek: InputEventKey = event
		if ek.pressed and not ek.echo and ek.physical_keycode == KEY_P:
			phone_toggle_requested.emit()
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
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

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
			if ek2.physical_keycode == KEY_1:
				toggle_flashlight()
			elif ek2.physical_keycode >= KEY_2 and ek2.physical_keycode <= KEY_5:
				var slot_idx: int = ek2.physical_keycode - KEY_2
				var owned: Array[String] = QuestManager.get_owned_consumable_list()
				if slot_idx < owned.size():
					QuestManager.use_consumable_by_id(owned[slot_idx])


func set_virtual_move(vec: Vector2) -> void:
	_virtual_move = vec.limit_length(1.0)


func set_virtual_sprint(active: bool) -> void:
	_virtual_sprint = active


func rotate_look(yaw_delta: float, pitch_delta: float) -> void:
	rotate_y(yaw_delta)
	_pitch = clampf(_pitch + pitch_delta, deg_to_rad(-78.0), deg_to_rad(78.0))
	head.rotation.x = _pitch


func toggle_flashlight() -> void:
	if not GameManager.flashlight_on and GameManager.flashlight_battery <= 1.0:
		GameManager.push_notification("Baterai Habis", "Gunakan Getah Pinus atau isi ulang energi.", 3.0)
		return
	GameManager.flashlight_on = not GameManager.flashlight_on
	flashlight.visible = GameManager.flashlight_on
	if GameManager.flashlight_on and _hand_pivot != null:
		_hand_pivot.visible = true
	AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -10.0, 0.05)


func trigger_interact() -> void:
	if _current_target != null and is_instance_valid(_current_target) and _current_target.can_interact():
		_swing_timer = 0.24
		_current_target.interact()
		_update_interact_target()


func teleport_to(pos: Vector3, yaw_rad: float = 0.0) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	rotation.y = yaw_rad
	_pitch = 0.0
	head.rotation.x = 0.0


func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	_idle_time += delta
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.1

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _virtual_move.length_squared() > 0.01:
		input_vec = _virtual_move
	if _phone_open:
		input_vec = Vector2.ZERO

	var wants_sprint: bool = (Input.is_action_pressed("sprint") or _virtual_sprint) and input_vec.length() > 0.25
	var sprinting: bool = wants_sprint and GameManager.stamina > 4.0
	if sprinting:
		GameManager.stamina = maxf(0.0, GameManager.stamina - delta * 22.0)
	else:
		GameManager.stamina = minf(100.0, GameManager.stamina + delta * 14.0)

	var speed: float = SPRINT_SPEED if sprinting else WALK_SPEED
	var forward: Vector3 = -transform.basis.z
	var right: Vector3 = transform.basis.x
	var move_dir: Vector3 = (right * input_vec.x + forward * (-input_vec.y)).normalized()

	var is_moving: bool = move_dir.length_squared() > 0.001
	if is_moving:
		velocity.x = move_dir.x * speed
		velocity.z = move_dir.z * speed
		_bob_time += delta * (11.5 if sprinting else 7.4)
		_step_timer -= delta
		if _step_timer <= 0.0 and is_on_floor():
			_step_timer = 0.36 if sprinting else 0.56
			AudioManager.play_sfx("res://assets/audio/sfx/footsteps_horror.ogg", -13.0, 0.12)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 9.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 9.0 * delta)

	move_and_slide()

	# Head bob + horror shake
	var bob_y: float = sin(_bob_time) * (0.068 if sprinting else 0.036) if is_moving else sin(_idle_time * 1.8) * 0.008
	var shake_x: float = 0.0
	var shake_y: float = 0.0
	if _shake_strength > 0.001:
		_shake_strength = maxf(0.0, _shake_strength - delta * 0.45)
		shake_x = randf_range(-_shake_strength, _shake_strength)
		shake_y = randf_range(-_shake_strength, _shake_strength)
	head.position = Vector3(shake_x, CAMERA_HEIGHT + bob_y + shake_y, 0.0)

	# Animasi tangan kanan (senter) — turun & HILANG sepenuhnya saat senter OFF!
	if _hand_pivot != null:
		var target_raise: float = 1.0 if GameManager.flashlight_on else 0.0
		if GameManager.flashlight_on and not _hand_pivot.visible:
			_hand_pivot.visible = true
		_hand_raise_blend = move_toward(_hand_raise_blend, target_raise, delta * 6.0)
		var sway_x: float = cos(_bob_time * 0.5) * (0.026 if sprinting else 0.014) if is_moving else sin(_idle_time * 1.3) * 0.005
		var sway_y: float = absf(sin(_bob_time * 0.5)) * (-0.024 if sprinting else -0.012) if is_moving else cos(_idle_time * 1.8) * 0.006
		var lower_offset: Vector3 = Vector3(0.10, -0.44, 0.18) * (1.0 - _hand_raise_blend)
		var swing_kick: float = 0.0
		if _swing_timer > 0.0:
			_swing_timer = maxf(0.0, _swing_timer - delta)
			swing_kick = sin((_swing_timer / 0.24) * PI) * 0.14
		_hand_pivot.position = _hand_base_pos + lower_offset + Vector3(sway_x, sway_y, -swing_kick)
		_hand_pivot.rotation = Vector3(-0.48 * (1.0 - _hand_raise_blend) - swing_kick * 1.5, sway_x * 1.4, sway_x * -1.1)
		if not GameManager.flashlight_on and _hand_raise_blend <= 0.02:
			_hand_pivot.visible = false

	# Animasi tangan kiri (HP proporsional hasil mirror dari bima_hand_flashlight.glb)
	if _phone_pivot != null:
		var target_phone: float = 1.0 if _phone_open else 0.0
		_phone_raise_blend = move_toward(_phone_raise_blend, target_phone, delta * 6.0)
		var hidden_off: Vector3 = Vector3(-0.08, -0.38, 0.16) * (1.0 - _phone_raise_blend)
		_phone_pivot.position = _phone_base_pos + hidden_off + Vector3(0.0, sin(_idle_time * 1.6) * 0.004, 0.0)
		_phone_pivot.rotation = Vector3(-0.35 * (1.0 - _phone_raise_blend), 0.12, 0.0)
		if _phone_raise_blend <= 0.01 and not _phone_open:
			_phone_pivot.visible = false

	# Flashlight sync & low-battery flicker
	flashlight.visible = GameManager.flashlight_on
	if GameManager.flashlight_on:
		var base_energy: float = 3.2
		if GameManager.flashlight_battery < 18.0 and randf() < 0.08:
			flashlight.light_energy = base_energy * 0.25
		else:
			flashlight.light_energy = base_energy

	_update_interact_target()


func _update_interact_target() -> void:
	var best: Interactable = null
	interact_ray.force_raycast_update()
	if interact_ray.is_colliding():
		var col: Object = interact_ray.get_collider()
		if col is Interactable and (col as Interactable).can_interact():
			best = col as Interactable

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
			var dist: float = to_item.length()
			if dist > item.interact_radius:
				continue
			var dot: float = cam_fwd.dot(to_item.normalized())
			if dot < 0.35 and dist > 1.8:
				continue
			var score: float = dist - dot * 1.2
			if score < best_score:
				best_score = score
				best = item

	if best != _current_target:
		_current_target = best
		target_changed.emit(_current_target)
