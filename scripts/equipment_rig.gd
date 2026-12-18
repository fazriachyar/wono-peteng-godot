class_name EquipmentRig
extends Node3D

# Sistem Rigging & Animasi First-Person Equipment untuk Wono Peteng (v20):
# - Tangan Kanan: right_hand_grip.glb (jari melengkung menggenggam erat laras senter & gagang kapak)
#     1) Orientasi anatomis terverifikasi proyeksi kamera FPS: lengan masuk natural dari pojok kanan-bawah
#     2) Lensa senter (-X/ibu jari) mengarah lurus ke depan (-Z); bilah kapak mengarah ke depan & kepala ke atas
#     3) Semua mesh equipment di Visual Layer 2 agar TIDAK kena overexposure SpotLight/Fill senter
# - Tangan Kiri: right_hand.glb mirror-X (-0.24) menopang HP tepat di tengah telapak, layar 3D gelap natural,
#   serta tangan kanan otomatis turun saat HP dibuka agar tidak mengganggu tampilan UI HP 2D.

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

const RIGHT_HAND_GRIP_PATH: String = "res://assets/models/equipment/right_hand_grip.glb"
const RIGHT_HAND_OPEN_PATH: String = "res://assets/models/equipment/right_hand.glb"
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

# Pose basis per equipment (terverifikasi proyeksi kamera FPS 75 deg 16:9)
const FLASHLIGHT_POSE_POS: Vector3 = Vector3(0.30, -0.23, -0.44)
const FLASHLIGHT_POSE_ROT: Vector3 = Vector3(0.052, -0.070, 0.0)
const AXE_POSE_POS: Vector3 = Vector3(0.34, -0.28, -0.48)
const AXE_POSE_ROT: Vector3 = Vector3(0.070, -0.105, 0.0)
const HIDDEN_RIGHT_OFFSET: Vector3 = Vector3(0.10, -0.52, 0.18)
const HIDDEN_RIGHT_ROT: Vector3 = Vector3(-0.68, 0.15, -0.25)

const PHONE_POSE_POS: Vector3 = Vector3(-0.34, -0.20, -0.42)
const PHONE_POSE_ROT: Vector3 = Vector3(0.105, 0.244, 0.0)
const HIDDEN_LEFT_OFFSET: Vector3 = Vector3(-0.10, -0.46, 0.18)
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

	# 1. Tangan kanan versi jari melengkung menggenggam (right_hand_grip.glb, skala pria dewasa 0.24)
	var grip_path: String = RIGHT_HAND_GRIP_PATH if ResourceLoader.exists(RIGHT_HAND_GRIP_PATH) else RIGHT_HAND_OPEN_PATH
	_right_hand_mesh_root = _instantiate_hand_model(grip_path, false)
	_right_hand_mesh_root.name = "RightHandMesh"
	_right_hand_mesh_root.rotation_degrees = Vector3(-10.0, -74.0, 12.0)
	_right_pivot.add_child(_right_hand_mesh_root)

	# 2. Socket Senter tepat di rongga genggaman jari (-0.030, 0.102, 0.072)
	# Lensa (+Z flashlight.glb) diputar (0, -90, 0) ke sumbu -X tangan (sisi ibu jari) -> menghadap DEPAN (-Z)!
	_flashlight_socket = Marker3D.new()
	_flashlight_socket.name = "FlashlightSocket"
	_flashlight_socket.position = Vector3(-0.030, 0.102, 0.072)
	_right_hand_mesh_root.add_child(_flashlight_socket)
	_attach_normalized_prop(
		_flashlight_socket,
		FLASHLIGHT_PATH,
		"FlashlightModel",
		Vector3(0.0, 0.0, -11.078),
		Vector3.ONE * 0.0020,
		Vector3(0.0, -90.0, 0.0),
		false
	)

	# 3. Socket Parang / Kapak di rongga genggaman jari yang sama
	# Kepala kapak (-X) mengarah ke sisi ibu jari -> ATAS (+Y), bilah tajam menghadap DEPAN (-Z)!
	_axe_socket = Marker3D.new()
	_axe_socket.name = "AxeSocket"
	_axe_socket.position = Vector3(-0.030, 0.102, 0.072)
	_right_hand_mesh_root.add_child(_axe_socket)
	_attach_normalized_prop(
		_axe_socket,
		AXE_PATH,
		"AxeModel",
		Vector3(-0.16, -0.015, 0.0),
		Vector3.ONE * 1.05,
		Vector3(90.0, 0.0, 0.0),
		false
	)


func _build_left_hand_rig() -> void:
	_left_pivot = Node3D.new()
	_left_pivot.name = "LeftHandRig"
	_left_pivot.position = PHONE_POSE_POS + HIDDEN_LEFT_OFFSET
	add_child(_left_pivot)

	# 1. Tangan kiri = mirror X dari right_hand.glb, masuk natural dari pojok kiri-bawah
	_left_hand_mesh_root = _instantiate_hand_model(RIGHT_HAND_OPEN_PATH, true)
	_left_hand_mesh_root.name = "LeftHandMesh"
	_left_hand_mesh_root.rotation_degrees = Vector3(-28.0, 24.0, -14.0)
	_left_pivot.add_child(_left_hand_mesh_root)

	# 2. Socket HP dipasang sebagai child tangan kiri agar tepat menempel di tengah telapak & jari menopang belakang HP
	_phone_socket = Marker3D.new()
	_phone_socket.name = "PhoneSocket"
	_phone_socket.position = Vector3(0.028, 0.112, 0.088)
	_phone_socket.rotation_degrees = Vector3(26.0, -14.0, 10.0)
	_left_hand_mesh_root.add_child(_phone_socket)
	_attach_normalized_prop(
		_phone_socket,
		PHONE_PATH,
		"HandphoneModel",
		Vector3(-0.0001, 0.0, -0.0042),
		Vector3.ONE * 1.08,
		Vector3.ZERO,
		true
	)


func _instantiate_hand_model(glb_path: String, mirrored_left: bool) -> Node3D:
	var holder: Node3D = Node3D.new()
	if ResourceLoader.exists(glb_path):
		var ps: PackedScene = ResourceLoader.load(glb_path) as PackedScene
		if ps != null:
			var inst: Node = ps.instantiate()
			if inst is Node3D:
				var hand_n: Node3D = inst as Node3D
				hand_n.position = Vector3(-0.140, -0.151, 3.073)
				_configure_viewmodel_meshes(hand_n, true, mirrored_left, false)
				var scaler: Node3D = Node3D.new()
				scaler.name = "HandScale"
				scaler.scale = Vector3(-0.24 if mirrored_left else 0.24, 0.24, 0.24)
				scaler.add_child(hand_n)
				holder.add_child(scaler)
				return holder
			inst.queue_free()
	return holder


func _configure_viewmodel_meshes(node: Node, is_skin: bool, double_sided: bool, is_phone: bool) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		# Visual Layer 2 khusus FPS viewmodel -> tidak pernah silau oleh sorot SpotLight/Fill senter!
		mi.layers = 2
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.mesh != null:
			for s_idx: int in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s_idx)
				if mat is BaseMaterial3D:
					var dup: BaseMaterial3D = (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					if double_sided:
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
					if is_skin:
						# Redam warna kulit sedikit lebih hangat & matte agar tidak terlihat terlalu terang/pucat
						dup.albedo_color = dup.albedo_color * Color(0.74, 0.69, 0.65)
						dup.roughness = maxf(dup.roughness, 0.82)
						dup.metallic = 0.0
						dup.metallic_specular = 0.18
					elif is_phone:
						# Gelapkan permukaan layar abu-abu pucat menjadi kaca gelap smartphone yang realistis
						if dup.albedo_color.get_luminance() > 0.35:
							dup.albedo_color = Color(0.05, 0.08, 0.11, 1.0)
							dup.roughness = 0.18
							dup.metallic = 0.15
					mi.set_surface_override_material(s_idx, dup)
	for ch: Node in node.get_children():
		_configure_viewmodel_meshes(ch, is_skin, double_sided, is_phone)


func _attach_normalized_prop(
	socket: Node3D,
	glb_path: String,
	node_name: String,
	center_offset: Vector3,
	prop_scale: Vector3,
	rot_deg: Vector3,
	is_phone: bool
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
	_configure_viewmodel_meshes(model_n, false, false, is_phone)
	wrap.add_child(model_n)
	socket.add_child(wrap)


func request_right_equip(new_equip: RightEquip) -> void:
	if new_equip == _target_right_equip and (_swap_phase != SwapPhase.IDLE or active_right_equip == new_equip):
		return
	_target_right_equip = new_equip
	if active_right_equip == RightEquip.NONE and _swap_phase == SwapPhase.IDLE:
		active_right_equip = new_equip
		_apply_right_socket_visibility(active_right_equip)
		if _right_pivot != null:
			_right_pivot.visible = (active_right_equip != RightEquip.NONE)
		_swap_phase = SwapPhase.RAISING
		_swap_t = 0.0
	else:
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

	_update_left_hand(delta, is_moving)
	_update_right_hand(delta, is_moving, is_sprinting)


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
	if _right_hand_mesh_root != null:
		if eq == RightEquip.AXE:
			# Lengan masuk dari pojok kanan-bawah, kepala kapak ke ATAS (+Y), bilah tajam ke DEPAN (-Z)
			_right_hand_mesh_root.rotation_degrees = Vector3(-13.0, 113.0, -82.0)
		else:
			# Lengan masuk dari pojok kanan-bawah, lensa senter (-X) lurus ke DEPAN (-Z), jari menggenggam rapat
			_right_hand_mesh_root.rotation_degrees = Vector3(-10.0, -74.0, 12.0)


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

	var bob_x: float = cos(_bob_time * 0.5) * (0.024 if is_sprinting else 0.013) if is_moving else sin(_idle_time * 1.35) * 0.004
	var bob_y: float = absf(sin(_bob_time * 0.5)) * (-0.022 if is_sprinting else -0.011) if is_moving else cos(_idle_time * 1.85) * 0.005

	var swing_pos: Vector3 = Vector3.ZERO
	var swing_rot: Vector3 = Vector3.ZERO
	if _swing_timer > 0.0:
		_swing_timer = maxf(0.0, _swing_timer - delta)
		var p: float = 1.0 - (_swing_timer / maxf(0.01, _swing_duration))
		if _swing_is_axe:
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

	# Turunkan tangan kanan secara halus saat HP terbuka agar tidak mengganggu layar UI HP 2D
	var hide_factor: float = clampf(maxf(1.0 - raise_factor, _phone_blend), 0.0, 1.0)
	_right_pivot.visible = (hide_factor < 0.98)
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
