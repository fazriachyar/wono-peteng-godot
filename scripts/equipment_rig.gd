class_name EquipmentRig
extends Node3D

# Sistem Rigging & Animasi First-Person Equipment untuk Wono Peteng:
# - Tangan Kanan: menggunakan model right_hand.glb (tangan kanan unggahan user) dengan 2 socket presisi:
#     1) FlashlightSocket -> flashlight.glb (Lampu Senter)
#     2) AxeSocket        -> axe.glb (Parang / Kapak)
# - Tangan Kiri: menggunakan right_hand.glb yang di-invert (mirror X + double-sided material) dengan 1 socket:
#     3) PhoneSocket      -> handphone.glb (Smartphone)
# - State Machine Transisi Equipment 2-Fase (LOWER -> SWAP -> RAISE) + Cubic Ease + Wrist Overshoot + Chop Swing!

enum RightEquip {
	NONE,
	FLASHLIGHT,
	AXE,
}

enum SwapPhase {
	IDLE,
	LOWERING,
	RAISING,
}

const RIGHT_HAND_PATH: String = "res://assets/models/equipment/right_hand.glb"
const FLASHLIGHT_PATH: String = "res://assets/models/equipment/flashlight.glb"
const AXE_PATH: String = "res://assets/models/equipment/axe.glb"
const PHONE_PATH: String = "res://assets/models/equipment/handphone.glb"

var active_right_equip: RightEquip = RightEquip.NONE
var _target_right_equip: RightEquip = RightEquip.NONE
var _swap_phase: SwapPhase = SwapPhase.IDLE
var _swap_t: float = 0.0

var _right_pivot: Node3D = null
var _right_hand_mesh_root: Node3D = null
var _flashlight_socket: Marker3D = null
var _axe_socket: Marker3D = null

var _left_pivot: Node3D = null
var _left_hand_mesh_root: Node3D = null
var _phone_socket: Marker3D = null

var _phone_open: bool = false
var _phone_blend: float = 0.0

var _swing_timer: float = 0.0
var _swing_duration: float = 0.36
var _swing_is_axe: bool = false
var _bob_time: float = 0.0
var _idle_time: float = 0.0
var _sway_lag: Vector2 = Vector2.ZERO

# Pose basis per equipment (sudah dikalibrasi dari AABB aktual di Godot 4.8)
const FLASHLIGHT_POSE_POS: Vector3 = Vector3(0.28, -0.23, -0.46)
const FLASHLIGHT_POSE_ROT: Vector3 = Vector3(0.06, -0.05, -0.04)
const AXE_POSE_POS: Vector3 = Vector3(0.34, -0.27, -0.50)
const AXE_POSE_ROT: Vector3 = Vector3(0.14, -0.18, -0.08)
const HIDDEN_RIGHT_OFFSET: Vector3 = Vector3(0.10, -0.46, 0.16)
const HIDDEN_RIGHT_ROT: Vector3 = Vector3(-0.68, 0.15, -0.25)

const PHONE_POSE_POS: Vector3 = Vector3(-0.22, -0.19, -0.38)
const PHONE_POSE_ROT: Vector3 = Vector3(0.04, 0.18, 0.04)
const HIDDEN_LEFT_OFFSET: Vector3 = Vector3(-0.10, -0.42, 0.16)
const HIDDEN_LEFT_ROT: Vector3 = Vector3(-0.55, -0.12, 0.20)


func setup_rig() -> void:
	_build_right_hand_rig()
	_build_left_hand_rig()
	_apply_right_socket_visibility(RightEquip.NONE)
	_right_pivot.visible = false
	_left_pivot.visible = false


func _build_right_hand_rig() -> void:
	_right_pivot = Node3D.new()
	_right_pivot.name = "RightHandRig"
	_right_pivot.position = FLASHLIGHT_POSE_POS + HIDDEN_RIGHT_OFFSET
	add_child(_right_pivot)

	# 1. Model tangan kanan unggahan user (tangan kanan.glb -> right_hand.glb)
	# AABB aktual: size=(0.884, 1.823, 0.950), center=(0.140, 0.151, -3.073)
	_right_hand_mesh_root = _instantiate_hand_model(false)
	_right_hand_mesh_root.name = "RightHandMesh"
	_right_hand_mesh_root.rotation_degrees = Vector3(-72.0, 12.0, 8.0)
	_right_pivot.add_child(_right_hand_mesh_root)

	# 2. Socket Senter (flashlight.glb: size=(25.15, 25.15, 100.0), center=(0, 0, 11.078), lensa di -Z)
	_flashlight_socket = Marker3D.new()
	_flashlight_socket.name = "FlashlightSocket"
	_flashlight_socket.position = Vector3(-0.015, 0.035, -0.055)
	_flashlight_socket.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
	_right_pivot.add_child(_flashlight_socket)
	_attach_normalized_prop(_flashlight_socket, FLASHLIGHT_PATH, "FlashlightModel", Vector3(0.0, 0.0, -11.078), Vector3.ONE * 0.0022, Vector3.ZERO)

	# 3. Socket Parang / Kapak (axe.glb: size=(0.580, 0.036, 0.160), gagang sepanjang X, mata kapak ke Z)
	_axe_socket = Marker3D.new()
	_axe_socket.name = "AxeSocket"
	_axe_socket.position = Vector3(-0.02, 0.16, -0.04)
	_axe_socket.rotation_degrees = Vector3(8.0, 90.0, 84.0)
	_right_pivot.add_child(_axe_socket)
	_attach_normalized_prop(_axe_socket, AXE_PATH, "AxeModel", Vector3(0.0, -0.015, 0.0), Vector3.ONE * 0.92, Vector3.ZERO)


func _build_left_hand_rig() -> void:
	_left_pivot = Node3D.new()
	_left_pivot.name = "LeftHandRig"
	_left_pivot.position = PHONE_POSE_POS + HIDDEN_LEFT_OFFSET
	add_child(_left_pivot)

	# 1. Model tangan kiri = INVERT / MIRROR X dari right_hand.glb dengan material double-sided
	_left_hand_mesh_root = _instantiate_hand_model(true)
	_left_hand_mesh_root.name = "LeftHandMesh"
	_left_hand_mesh_root.rotation_degrees = Vector3(-62.0, -16.0, -12.0)
	_left_pivot.add_child(_left_hand_mesh_root)

	# 2. Socket HP (handphone.glb: size=(0.074, 0.160, 0.010), sudah dalam meter asli!)
	_phone_socket = Marker3D.new()
	_phone_socket.name = "PhoneSocket"
	_phone_socket.position = Vector3(0.025, 0.075, -0.02)
	_phone_socket.rotation_degrees = Vector3(-12.0, 12.0, -4.0)
	_left_pivot.add_child(_phone_socket)
	_attach_normalized_prop(_phone_socket, PHONE_PATH, "HandphoneModel", Vector3(-0.0001, 0.0, -0.0042), Vector3.ONE * 1.12, Vector3.ZERO)


func _instantiate_hand_model(mirrored_left: bool) -> Node3D:
	var holder: Node3D = Node3D.new()
	if ResourceLoader.exists(RIGHT_HAND_PATH):
		var ps: PackedScene = ResourceLoader.load(RIGHT_HAND_PATH) as PackedScene
		if ps != null:
			var inst: Node = ps.instantiate()
			if inst is Node3D:
				var hand_n: Node3D = inst as Node3D
				# Pusatkan tangan dari offset Sketchfab center=(0.140, 0.151, -3.073)
				hand_n.position = Vector3(-0.140, -0.151, 3.073)
				if mirrored_left:
					_make_materials_double_sided(hand_n)
				var scaler: Node3D = Node3D.new()
				scaler.name = "HandScale"
				# Skala ke ukuran tangan manusia realistis (~0.24m), mirror X untuk tangan kiri
				scaler.scale = Vector3(-0.135 if mirrored_left else 0.135, 0.135, 0.135)
				scaler.add_child(hand_n)
				holder.add_child(scaler)
				return holder
			inst.queue_free()
	return holder


func _make_materials_double_sided(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for s_idx: int in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s_idx)
				if mat is BaseMaterial3D:
					var dup: BaseMaterial3D = (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					dup.cull_mode = BaseMaterial3D.CULL_DISABLED
					mi.set_surface_override_material(s_idx, dup)
	for ch: Node in node.get_children():
		_make_materials_double_sided(ch)


func _attach_normalized_prop(
	socket: Node3D,
	glb_path: String,
	node_name: String,
	center_offset: Vector3,
	prop_scale: Vector3,
	rot_deg: Vector3
) -> void:
	if not ResourceLoader.exists(glb_path):
		return
	var ps: PackedScene = ResourceLoader.load(glb_path) as PackedScene
	if ps == null:
		return
	var inst: Node = ps.instantiate()
	if not (inst is Node3D):
		inst.queue_free()
		return
	var wrap: Node3D = Node3D.new()
	wrap.name = node_name
	wrap.scale = prop_scale
	wrap.rotation_degrees = rot_deg
	var model_n: Node3D = inst as Node3D
	model_n.position = center_offset
	wrap.add_child(model_n)
	socket.add_child(wrap)


func request_right_equip(new_equip: RightEquip) -> void:
	if new_equip == _target_right_equip and (_swap_phase != SwapPhase.IDLE or active_right_equip == new_equip):
		return
	_target_right_equip = new_equip
	if active_right_equip == RightEquip.NONE and _swap_phase == SwapPhase.IDLE:
		# Langsung angkat dari bawah layar
		active_right_equip = new_equip
		_apply_right_socket_visibility(active_right_equip)
		if _right_pivot != null:
			_right_pivot.visible = (active_right_equip != RightEquip.NONE)
		_swap_phase = SwapPhase.RAISING
		_swap_t = 0.0
	else:
		# Turunkan equipment lama dulu, baru tukar & angkat equipment baru (zero pop!)
		if _swap_phase == SwapPhase.RAISING:
			_swap_t = 1.0 - _swap_t
		elif _swap_phase == SwapPhase.IDLE:
			_swap_t = 0.0
		_swap_phase = SwapPhase.LOWERING


func set_phone_open(opened: bool) -> void:
	_phone_open = opened
	if opened and _left_pivot != null:
		_left_pivot.visible = true


func trigger_swing(is_axe_chop: bool = false) -> void:
	_swing_is_axe = is_axe_chop or (active_right_equip == RightEquip.AXE)
	_swing_duration = 0.36 if _swing_is_axe else 0.24
	_swing_timer = _swing_duration


func add_look_sway(yaw_delta: float, pitch_delta: float) -> void:
	_sway_lag.x = clampf(_sway_lag.x + yaw_delta * 0.45, -0.038, 0.038)
	_sway_lag.y = clampf(_sway_lag.y + pitch_delta * 0.35, -0.028, 0.028)


func update_animation(delta: float, is_moving: bool, is_sprinting: bool) -> void:
	_idle_time += delta
	if is_moving:
		_bob_time += delta * (11.5 if is_sprinting else 7.2)
	_sway_lag = _sway_lag.lerp(Vector2.ZERO, minf(1.0, delta * 9.5))

	_update_right_hand(delta, is_moving, is_sprinting)
	_update_left_hand(delta, is_moving)


func _ease_out_back(t: float) -> float:
	var c1: float = 1.35
	var c3: float = c1 + 1.0
	var x: float = clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x


func _ease_in_cubic(t: float) -> float:
	var x: float = clampf(t, 0.0, 1.0)
	return x * x * x


func _apply_right_socket_visibility(eq: RightEquip) -> void:
	if _flashlight_socket != null:
		_flashlight_socket.visible = (eq == RightEquip.FLASHLIGHT)
	if _axe_socket != null:
		_axe_socket.visible = (eq == RightEquip.AXE)


func _update_right_hand(delta: float, is_moving: bool, is_sprinting: bool) -> void:
	if _right_pivot == null:
		return

	var raise_factor: float = 1.0 if active_right_equip != RightEquip.NONE else 0.0
	if _swap_phase == SwapPhase.LOWERING:
		_swap_t += delta / 0.16
		raise_factor = 1.0 - _ease_in_cubic(_swap_t)
		if _swap_t >= 1.0:
			active_right_equip = _target_right_equip
			_apply_right_socket_visibility(active_right_equip)
			if active_right_equip == RightEquip.NONE:
				_swap_phase = SwapPhase.IDLE
				_right_pivot.visible = false
				return
			else:
				_right_pivot.visible = true
				_swap_phase = SwapPhase.RAISING
				_swap_t = 0.0
				raise_factor = 0.0
	elif _swap_phase == SwapPhase.RAISING:
		_swap_t += delta / 0.24
		raise_factor = _ease_out_back(_swap_t)
		if _swap_t >= 1.0:
			_swap_phase = SwapPhase.IDLE
			raise_factor = 1.0

	if active_right_equip == RightEquip.NONE:
		_right_pivot.visible = false
		return

	var base_pos: Vector3 = AXE_POSE_POS if active_right_equip == RightEquip.AXE else FLASHLIGHT_POSE_POS
	var base_rot: Vector3 = AXE_POSE_ROT if active_right_equip == RightEquip.AXE else FLASHLIGHT_POSE_ROT

	# Walk/sprint bobbing + organic breathing
	var bob_x: float = cos(_bob_time * 0.5) * (0.024 if is_sprinting else 0.013) if is_moving else sin(_idle_time * 1.35) * 0.004
	var bob_y: float = absf(sin(_bob_time * 0.5)) * (-0.022 if is_sprinting else -0.011) if is_moving else cos(_idle_time * 1.85) * 0.005

	# Animasi ayunan kapak diagonal atau interaksi ringan
	var swing_pos: Vector3 = Vector3.ZERO
	var swing_rot: Vector3 = Vector3.ZERO
	if _swing_timer > 0.0:
		_swing_timer = maxf(0.0, _swing_timer - delta)
		var p: float = 1.0 - (_swing_timer / maxf(0.01, _swing_duration))
		if _swing_is_axe:
			# Wind-up cepat (0..0.28) -> tebasan kuat ke bawah-kiri (0.28..0.62) -> recovery halus (0.62..1.0)
			if p < 0.28:
				var k: float = p / 0.28
				swing_pos = Vector3(0.05 * k, 0.09 * k, 0.04 * k)
				swing_rot = Vector3(0.42 * k, -0.18 * k, -0.22 * k)
			elif p < 0.62:
				var k: float = (p - 0.28) / 0.34
				swing_pos = Vector3(lerpf(0.05, -0.16, k), lerpf(0.09, -0.11, k), lerpf(0.04, -0.18, k))
				swing_rot = Vector3(lerpf(0.42, -1.05, k), lerpf(-0.18, 0.42, k), lerpf(-0.22, 0.58, k))
			else:
				var k: float = (p - 0.62) / 0.38
				swing_pos = Vector3(lerpf(-0.16, 0.0, k), lerpf(-0.11, 0.0, k), lerpf(-0.18, 0.0, k))
				swing_rot = Vector3(lerpf(-1.05, 0.0, k), lerpf(0.42, 0.0, k), lerpf(0.58, 0.0, k))
		else:
			var kick: float = sin(p * PI)
			swing_pos = Vector3(0.0, -0.02 * kick, -0.10 * kick)
			swing_rot = Vector3(-0.25 * kick, 0.0, 0.0)

	var hide_factor: float = 1.0 - raise_factor
	_right_pivot.position = base_pos + HIDDEN_RIGHT_OFFSET * hide_factor + Vector3(bob_x - _sway_lag.x, bob_y - _sway_lag.y, 0.0) + swing_pos
	_right_pivot.rotation = base_rot + HIDDEN_RIGHT_ROT * hide_factor + Vector3(-_sway_lag.y * 2.2, -_sway_lag.x * 2.6, bob_x * -1.2) + swing_rot


func _update_left_hand(delta: float, is_moving: bool) -> void:
	if _left_pivot == null:
		return
	var target: float = 1.0 if _phone_open else 0.0
	_phone_blend = move_toward(_phone_blend, target, delta * 5.2)
	if not _phone_open and _phone_blend <= 0.01:
		_left_pivot.visible = false
		return

	var eased: float = _ease_out_back(_phone_blend) if _phone_open else (1.0 - _ease_in_cubic(1.0 - _phone_blend))
	var hide_f: float = 1.0 - eased
	var breathe_y: float = sin(_idle_time * 1.6) * 0.004 + (sin(_bob_time * 0.5) * 0.006 if is_moving else 0.0)
	_left_pivot.position = PHONE_POSE_POS + HIDDEN_LEFT_OFFSET * hide_f + Vector3(-_sway_lag.x * 0.5, breathe_y - _sway_lag.y * 0.4, 0.0)
	_left_pivot.rotation = PHONE_POSE_ROT + HIDDEN_LEFT_ROT * hide_f
