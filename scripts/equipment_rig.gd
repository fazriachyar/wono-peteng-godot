@tool
class_name EquipmentRig
extends Node3D

# Sistem Rigging & Equipment Full-Body berbasis standing_man.glb (Skeleton3D + BoneAttachment3D):
# - Menggunakan model karakter full-body rigged `standing_man.glb` tanpa aset tangan terpisah.
# - Otomatis mendeteksi Skeleton3D, AnimationPlayer, mesh kepala (Layer 3), dan bone tangan/lengan/kaki.
# - Item equipment (`flashlight.glb`, `axe.glb`, `handphone.glb`) dipasang ke BoneAttachment3D tangan kanan/kiri
#   melalui ScaleNormalizer agar offset di Inspector selalu bekerja dalam skala meter 1:1.

enum RightEquip {
	NONE,
	FLASHLIGHT,
	AXE,
	HANDGUN,
	GOLOK,
	KAYU_SAKTI,
	BELATI_KARAT,
}

enum SwapPhase {
	IDLE,
	LOWERING,
	RAISING,
}

enum EditorPreviewMode {
	OFF,
	FLASHLIGHT,
	AXE,
	HANDPHONE,
	HANDGUN,
	GOLOK,
	KAYU_SAKTI,
	BELATI_KARAT,
}

enum EditorPreviewPerspective {
	FPS,
	TPS,
}

enum EditorPreviewTpsAnim {
	AUTO,
	IDLE,
	WALK,
	RUN,
	CROUCH_IDLE,
	PISTOL_IDLE,
	PISTOL_WALK,
	PISTOL_CROUCH,
	MELEE_SLASH,
}

const BIMA_TPS_PATH: String = "res://assets/models/bima_tps.glb"
const BACKPACK_PATH: String = "res://assets/models/bima_backpack.glb"
const FLASHLIGHT_PATH: String = "res://assets/models/equipment/flashlight.glb"
const BIMA_SKIN_TINT: Color = Color(0.64, 0.49, 0.39, 1.0) # Warna kulit sawo matang khas Indonesia
const AXE_PATH: String = "res://assets/models/equipment/axe.glb"
const PHONE_PATH: String = "res://assets/models/equipment/handphone.glb"
const HANDGUN_PATH: String = "res://assets/models/equipment/handgun_usp.glb"
const GOLOK_PATH: String = "res://assets/models/equipment/golok.glb"
const KAYU_SAKTI_PATH: String = "res://assets/models/equipment/wood_stick.glb"
const BELATI_KARAT_PATH: String = "res://assets/models/equipment/rusty_knife.glb"

@export_group("Editor Preview (Tanpa Run Game)")
@export var editor_preview_mode: EditorPreviewMode = EditorPreviewMode.OFF:
	set(value):
		editor_preview_mode = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export var editor_preview_perspective: EditorPreviewPerspective = EditorPreviewPerspective.FPS:
	set(value):
		editor_preview_perspective = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export var editor_preview_tps_anim: EditorPreviewTpsAnim = EditorPreviewTpsAnim.AUTO:
	set(value):
		editor_preview_tps_anim = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export var editor_preview_tps_backpack: bool = true:
	set(value):
		editor_preview_tps_backpack = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export var editor_preview_tps_camera: bool = true:
	set(value):
		editor_preview_tps_camera = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export var editor_preview_tps_pause_anim: bool = false:
	set(value):
		editor_preview_tps_pause_anim = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview_state()
@export_range(0.0, 1.0, 0.01) var editor_preview_tps_anim_seek: float = 0.25:
	set(value):
		editor_preview_tps_anim_seek = value
		if Engine.is_editor_hint() and is_inside_tree():
			_play_tps_editor_preview_anim()
@export_range(-45.0, 45.0, 1.0) var editor_preview_pitch_deg: float = 0.0

@export_group("Rig References")
@export var character_model_path: NodePath = NodePath("../CharacterRoot/CharacterModel")
@export var right_hand_bone_override: String = ""
@export var left_hand_bone_override: String = ""

@export_group("Flashlight Grip Offset")
@export var flashlight_offset_pos: Vector3 = Vector3(0.032, 0.084, 0.054)
@export var flashlight_offset_rot_deg: Vector3 = Vector3(-54.6, 83.2, 0.0)
@export var flashlight_offset_scale: Vector3 = Vector3(0.00285, 0.00285, 0.00285)
@export_range(0.0, 1.5, 0.05) var flashlight_steady_compensation: float = 1.0

@export_group("Axe Grip Offset")
@export var axe_offset_pos: Vector3 = Vector3(0.015, 0.082, 0.036)
@export var axe_offset_rot_deg: Vector3 = Vector3(-90.0, 180.0, 0.0)
@export var axe_offset_scale: Vector3 = Vector3(1.12, 1.12, 1.12)
@export var axe_model_offset: Vector3 = Vector3(-0.055, -0.015, 0.035)

@export_group("Golok Grip Offset")
@export var golok_offset_pos: Vector3 = Vector3(0.015, 0.082, 0.036)
@export var golok_offset_rot_deg: Vector3 = Vector3(-90.0, 180.0, 0.0)
@export var golok_offset_scale: Vector3 = Vector3(0.086, 0.086, 0.086)
@export var golok_pivot_rot_deg: Vector3 = Vector3(180.0, -148.35, 0.0)
@export var golok_model_offset: Vector3 = Vector3(2.1292, -0.1436, -0.8275)

@export_group("Kayu Sakti Grip Offset")
@export var kayu_sakti_offset_pos: Vector3 = Vector3(0.015, 0.082, 0.036)
@export var kayu_sakti_offset_rot_deg: Vector3 = Vector3(-90.0, 180.0, 0.0)
@export var kayu_sakti_offset_scale: Vector3 = Vector3(0.105, 0.105, 0.105)
@export var kayu_sakti_model_offset: Vector3 = Vector3(-1.3627, 0.0046, 0.0363)

@export_group("Belati Karat Grip Offset")
@export var belati_karat_offset_pos: Vector3 = Vector3(0.015, 0.082, 0.036)
@export var belati_karat_offset_rot_deg: Vector3 = Vector3(-90.0, 180.0, 0.0)
@export var belati_karat_offset_scale: Vector3 = Vector3(0.22, 0.22, 0.22)
@export var belati_karat_model_offset: Vector3 = Vector3(-0.59, 0.0, 0.0)

@export_group("Handgun Grip Offset")
@export var handgun_offset_pos: Vector3 = Vector3(0.015, 0.082, 0.036)
@export var handgun_offset_rot_deg: Vector3 = Vector3(-84.8, -118.2, 35.0)
@export var handgun_offset_scale: Vector3 = Vector3(0.00105, 0.00105, 0.00105)

@export_group("Handphone Grip Offset")
@export var phone_offset_pos: Vector3 = Vector3(0.014, 0.126, 0.035)
@export var phone_offset_rot_deg: Vector3 = Vector3(4.0, 0.0, 0.0)
@export var phone_offset_scale: Vector3 = Vector3(0.95, 0.95, 0.95)

@export_group("TPS Flashlight Grip Offset")
@export var tps_flashlight_offset_pos: Vector3 = Vector3(0.008, 0.078, 0.032)
@export var tps_flashlight_offset_rot_deg: Vector3 = Vector3(-10.41, 90.0, 90.0)
@export var tps_flashlight_offset_scale: Vector3 = Vector3(0.0024, 0.0024, 0.0024)
@export var tps_flashlight_model_offset: Vector3 = Vector3(0.0, 0.0, -8.0)

@export_group("TPS Handgun Grip Offset")
@export var tps_handgun_offset_pos: Vector3 = Vector3(0.018, 0.082, 0.028)
@export var tps_handgun_offset_rot_deg: Vector3 = Vector3(-1.59, -98.32, 97.15)
@export var tps_handgun_offset_scale: Vector3 = Vector3(0.00090, 0.00090, 0.00090)
@export var tps_handgun_model_offset: Vector3 = Vector3(391.74, 3.57, 8.0)

@export_group("TPS Axe Grip Offset")
@export var tps_axe_offset_pos: Vector3 = Vector3(0.010, 0.078, 0.032)
@export var tps_axe_offset_rot_deg: Vector3 = Vector3(-73.74, -90.0, -90.0)
@export var tps_axe_offset_scale: Vector3 = Vector3(1.05, 1.05, 1.05)
@export var tps_axe_model_offset: Vector3 = Vector3(-0.16, -0.015, 0.035)

@export_group("TPS Golok Grip Offset")
@export var tps_golok_offset_pos: Vector3 = Vector3(0.010, 0.078, 0.032)
@export var tps_golok_offset_rot_deg: Vector3 = Vector3(-44.17, -90.0, 90.0)
@export var tps_golok_offset_scale: Vector3 = Vector3(0.105, 0.105, 0.105)
@export var tps_golok_model_offset: Vector3 = Vector3(2.05, -0.144, -0.78)

@export_group("TPS Kayu Sakti Grip Offset")
@export var tps_kayu_sakti_offset_pos: Vector3 = Vector3(0.010, 0.078, 0.032)
@export var tps_kayu_sakti_offset_rot_deg: Vector3 = Vector3(73.74, 90.0, 90.0)
@export var tps_kayu_sakti_offset_scale: Vector3 = Vector3(0.125, 0.125, 0.125)
@export var tps_kayu_sakti_model_offset: Vector3 = Vector3(1.45, -0.01, 0.04)

@export_group("TPS Belati Karat Grip Offset")
@export var tps_belati_karat_offset_pos: Vector3 = Vector3(0.010, 0.078, 0.032)
@export var tps_belati_karat_offset_rot_deg: Vector3 = Vector3(-73.74, -90.0, -90.0)
@export var tps_belati_karat_offset_scale: Vector3 = Vector3(0.205, 0.205, 0.205)
@export var tps_belati_karat_model_offset: Vector3 = Vector3(-0.56, 0.0, 0.0)

@export_group("TPS Handphone Grip Offset")
@export var tps_phone_offset_pos: Vector3 = Vector3(0.014, 0.126, 0.035)
@export var tps_phone_offset_rot_deg: Vector3 = Vector3(4.0, 0.0, 0.0)
@export var tps_phone_offset_scale: Vector3 = Vector3(0.95, 0.95, 0.95)

@export_group("TPS Backpack Offset")
@export var tps_backpack_offset_pos: Vector3 = Vector3(0.0, -0.22, -0.16)
@export var tps_backpack_offset_rot_deg: Vector3 = Vector3(6.0, 0.0, 0.0)
@export var tps_backpack_offset_scale: Vector3 = Vector3(0.88, 0.88, 0.88)

var active_right_equip: RightEquip = RightEquip.NONE
var detected_right_hand_bone: String = ""
var detected_left_hand_bone: String = ""

var _target_right_equip: RightEquip = RightEquip.NONE
var _swap_phase: SwapPhase = SwapPhase.IDLE
var _swap_t: float = 0.0

var _character_root: Node3D = null
var _skeleton: Skeleton3D = null
var _anim_player: AnimationPlayer = null
var _idle_anim_name: StringName = &""
var _walk_anim_name: StringName = &""
var _run_anim_name: StringName = &""
var _current_anim_name: StringName = &""
var _is_setup: bool = false
var _prewarm_active: bool = false

# Indeks bone Mixamo / humanoid yang terdeteksi otomatis
var _right_shoulder_idx: int = -1
var _right_arm_idx: int = -1
var _right_forearm_idx: int = -1
var _right_hand_idx: int = -1
var _left_shoulder_idx: int = -1
var _left_arm_idx: int = -1
var _left_forearm_idx: int = -1
var _left_hand_idx: int = -1
var _left_upleg_idx: int = -1
var _left_leg_idx: int = -1
var _right_upleg_idx: int = -1
var _right_leg_idx: int = -1
var _right_finger_idxs: Array[int] = []
var _left_finger_idxs: Array[int] = []

var _right_hand_attachment: Node3D = null
var _left_hand_attachment: Node3D = null
var _right_hand_anchor: Node3D = null
var _left_hand_anchor: Node3D = null

var _flashlight_socket: Marker3D = null
var _axe_socket: Marker3D = null
var _golok_socket: Marker3D = null
var _golok_pivot: Node3D = null
var _kayu_sakti_socket: Marker3D = null
var _belati_karat_socket: Marker3D = null
var _handgun_socket: Marker3D = null
var _phone_socket: Marker3D = null
var _flashlight_model: Node3D = null
var _axe_model: Node3D = null
var _golok_model: Node3D = null
var _kayu_sakti_model: Node3D = null
var _belati_karat_model: Node3D = null
var _handgun_model: Node3D = null
var _handgun_muzzle_light: OmniLight3D = null
var _handgun_recoil_t: float = 0.0
var _phone_model: Node3D = null
var _flashlight_muzzle: Marker3D = null
var _flashlight_led_mesh: MeshInstance3D = null
var _flashlight_led_mat: StandardMaterial3D = null
var _worn_backpack_model: Node3D = null
var _backpack_worn: bool = false

var _phone_open: bool = false
var _phone_blend: float = 0.0
var _move_blend: float = 0.0
var _sprint_blend: float = 0.0
var _look_pitch: float = 0.0
var _head_bob_y: float = 0.0
var _is_moving: bool = false
var _is_sprinting: bool = false
var _is_crouching: bool = false
var _is_airborne: bool = false
var _was_airborne: bool = false
var _crouch_idle_anim_name: StringName = &""
var _crouch_walk_anim_name: StringName = &""
var _jump_start_anim_name: StringName = &""
var _jump_loop_anim_name: StringName = &""
var _jump_land_anim_name: StringName = &""
var _action_anim_name: StringName = &""
var _action_anim_timer: float = 0.0
var _was_right_equipped: bool = false
var _was_left_equipped: bool = false

var _swing_timer: float = 0.0
var _swing_duration: float = 0.36
var _swing_is_axe: bool = false
var _bob_time: float = 0.0
var _idle_time: float = 0.0
var _walk_cycle_time: float = 0.0
var _sway_lag: Vector2 = Vector2.ZERO

# Editor-only TPS Preview Nodes (tidak disimpan ke .tscn dan tidak pernah dibuat saat runtime)
var _tps_preview_root: Node3D = null
var _tps_preview_model: Node3D = null
var _tps_preview_anim: AnimationPlayer = null
var _tps_preview_skeleton: Skeleton3D = null
var _tps_preview_sockets: Dictionary = {}
var _tps_preview_models: Dictionary = {}
var _tps_preview_phone_holder: Node3D = null
var _tps_preview_backpack: Node3D = null
var _tps_preview_last_anim: StringName = &""


func _ready() -> void:
	# Pastikan procedural pose override dijalankan tepat setelah AnimationPlayer update di frame yang sama
	process_priority = 10
	if Engine.is_editor_hint() and editor_preview_mode != EditorPreviewMode.OFF:
		call_deferred("_apply_editor_preview_state")


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		_cleanup_tps_editor_preview()
		if _character_root != null and is_instance_valid(_character_root):
			_character_root.visible = true
		if _right_hand_attachment != null and is_instance_valid(_right_hand_attachment):
			_right_hand_attachment.queue_free()
		_right_hand_attachment = null
		if _left_hand_attachment != null and is_instance_valid(_left_hand_attachment):
			_left_hand_attachment.queue_free()
		_left_hand_attachment = null
		if _skeleton != null and is_instance_valid(_skeleton):
			_skeleton.reset_bone_poses()
		_is_setup = false


func _sync_tps_editor_preview_camera(enable_tps: bool) -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	var head_node: Node3D = get_node_or_null("../Head") as Node3D
	var cam_node: Camera3D = get_node_or_null("../Head/Camera3D") as Camera3D
	if head_node == null or cam_node == null:
		return
	if not enable_tps or not editor_preview_tps_camera:
		head_node.position = Vector3(0.0, 1.63, 0.0)
		cam_node.position = Vector3(0.0, 0.0, -0.06)
		cam_node.fov = 72.0
		return
	var is_pistol: bool = (editor_preview_mode == EditorPreviewMode.HANDGUN) or (editor_preview_tps_anim in [EditorPreviewTpsAnim.PISTOL_IDLE, EditorPreviewTpsAnim.PISTOL_WALK, EditorPreviewTpsAnim.PISTOL_CROUCH])
	var is_crouch: bool = editor_preview_tps_anim in [EditorPreviewTpsAnim.CROUCH_IDLE, EditorPreviewTpsAnim.PISTOL_CROUCH]
	head_node.position = Vector3(0.0, 1.08 if is_crouch else 1.63, 0.0)
	var rx: float = 0.46 if is_pistol else (0.42 if is_crouch else 0.44)
	var ry: float = -0.02 if is_pistol else (0.06 if is_crouch else 0.02)
	var rz: float = 0.92 if is_pistol else (1.18 if is_crouch else 1.28)
	cam_node.position = Vector3(rx, ry, rz)
	cam_node.fov = 62.0 if is_pistol else (69.5 if is_crouch else 72.0)


func _cleanup_tps_editor_preview() -> void:
	_sync_tps_editor_preview_camera(false)
	if _tps_preview_root != null and is_instance_valid(_tps_preview_root):
		_tps_preview_root.queue_free()
	_tps_preview_root = null
	_tps_preview_model = null
	_tps_preview_anim = null
	_tps_preview_skeleton = null
	_tps_preview_sockets.clear()
	_tps_preview_models.clear()
	_tps_preview_phone_holder = null
	_tps_preview_backpack = null
	_tps_preview_last_anim = &""


func _ensure_tps_editor_preview() -> void:
	if not Engine.is_editor_hint():
		return
	if _tps_preview_root != null and is_instance_valid(_tps_preview_root):
		return
	if not ResourceLoader.exists(BIMA_TPS_PATH):
		return
	var packed: PackedScene = ResourceLoader.load(BIMA_TPS_PATH) as PackedScene
	if packed == null:
		return
	_tps_preview_root = Node3D.new()
	_tps_preview_root.name = "_EditorTpsPreviewRoot"
	add_child(_tps_preview_root)
	_tps_preview_model = packed.instantiate() as Node3D
	if _tps_preview_model == null:
		return
	_tps_preview_model.name = "_EditorBimaTpsModel"
	_tps_preview_model.rotation.y = PI
	_tps_preview_model.scale = Vector3(1.04, 1.04, 1.04)
	_tps_preview_root.add_child(_tps_preview_model)
	apply_bima_skin_tone(_tps_preview_model)
	var outfit_tex: Texture2D = ResourceLoader.load("res://assets/textures/bima_polhut_outfit.png") as Texture2D if ResourceLoader.exists("res://assets/textures/bima_polhut_outfit.png") else null
	var stack: Array[Node] = [_tps_preview_model]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is AnimationPlayer and _tps_preview_anim == null:
			_tps_preview_anim = cur as AnimationPlayer
		elif cur is Skeleton3D and _tps_preview_skeleton == null:
			_tps_preview_skeleton = cur as Skeleton3D
		elif cur is MeshInstance3D and outfit_tex != null:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null:
				for si: int in range(mi.mesh.get_surface_count()):
					var mat: Material = mi.get_active_material(si)
					if mat is BaseMaterial3D and mat.resource_name.to_lower().contains("outfit"):
						var dup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
						dup.albedo_texture = outfit_tex
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
						mi.set_surface_override_material(si, dup)
		for ch: Node in cur.get_children():
			stack.append(ch)
	if _tps_preview_skeleton == null:
		return
	var acc_scale: Vector3 = Vector3.ONE
	var walk: Node = _tps_preview_skeleton
	while walk != null and walk != self:
		if walk is Node3D:
			var sc: Vector3 = (walk as Node3D).transform.basis.get_scale()
			acc_scale = Vector3(acc_scale.x * sc.x, acc_scale.y * sc.y, acc_scale.z * sc.z)
		walk = walk.get_parent()
	var inv_scale: Vector3 = Vector3(
		1.0 / maxf(absf(acc_scale.x), 0.0001),
		1.0 / maxf(absf(acc_scale.y), 0.0001),
		1.0 / maxf(absf(acc_scale.z), 0.0001)
	)
	var spine_name: String = ""
	var rhand_name: String = ""
	var lhand_name: String = ""
	for bi: int in range(_tps_preview_skeleton.get_bone_count()):
		var bn: String = _tps_preview_skeleton.get_bone_name(bi)
		var bnl: String = bn.to_lower()
		if bnl.ends_with("spine2") and spine_name.is_empty():
			spine_name = bn
		elif bnl.ends_with("righthand") and rhand_name.is_empty():
			rhand_name = bn
		elif bnl.ends_with("lefthand") and lhand_name.is_empty():
			lhand_name = bn
	if not spine_name.is_empty() and ResourceLoader.exists(BACKPACK_PATH):
		var bp_att: BoneAttachment3D = BoneAttachment3D.new()
		bp_att.bone_name = spine_name
		_tps_preview_skeleton.add_child(bp_att)
		var bp_anc: Node3D = Node3D.new()
		bp_anc.scale = inv_scale
		bp_att.add_child(bp_anc)
		var bp_ps: PackedScene = ResourceLoader.load(BACKPACK_PATH) as PackedScene
		if bp_ps != null:
			_tps_preview_backpack = bp_ps.instantiate() as Node3D
			if _tps_preview_backpack != null:
				bp_anc.add_child(_tps_preview_backpack)
	if not lhand_name.is_empty() and ResourceLoader.exists(PHONE_PATH):
		var l_att: BoneAttachment3D = BoneAttachment3D.new()
		l_att.bone_name = lhand_name
		_tps_preview_skeleton.add_child(l_att)
		var l_anc: Node3D = Node3D.new()
		l_anc.scale = inv_scale
		l_att.add_child(l_anc)
		var ph_ps: PackedScene = ResourceLoader.load(PHONE_PATH) as PackedScene
		if ph_ps != null:
			_tps_preview_phone_holder = Node3D.new()
			_tps_preview_phone_holder.visible = false
			l_anc.add_child(_tps_preview_phone_holder)
			var ph_inst: Node3D = ph_ps.instantiate() as Node3D
			if ph_inst != null:
				_tps_preview_phone_holder.add_child(ph_inst)
	if not rhand_name.is_empty():
		var r_att: BoneAttachment3D = BoneAttachment3D.new()
		r_att.bone_name = rhand_name
		_tps_preview_skeleton.add_child(r_att)
		var r_anc: Node3D = Node3D.new()
		r_anc.scale = inv_scale
		r_att.add_child(r_anc)
		var eq_paths: Dictionary = {
			int(RightEquip.FLASHLIGHT): FLASHLIGHT_PATH,
			int(RightEquip.HANDGUN): HANDGUN_PATH,
			int(RightEquip.AXE): AXE_PATH,
			int(RightEquip.GOLOK): GOLOK_PATH,
			int(RightEquip.KAYU_SAKTI): KAYU_SAKTI_PATH,
			int(RightEquip.BELATI_KARAT): BELATI_KARAT_PATH,
		}
		for k: int in eq_paths.keys():
			var ep: String = str(eq_paths[k])
			if not ResourceLoader.exists(ep):
				continue
			var ps_e: PackedScene = ResourceLoader.load(ep) as PackedScene
			if ps_e == null:
				continue
			var holder: Node3D = Node3D.new()
			holder.visible = false
			r_anc.add_child(holder)
			var inst_e: Node3D = ps_e.instantiate() as Node3D
			if inst_e != null:
				holder.add_child(inst_e)
				_tps_preview_models[k] = inst_e
			_tps_preview_sockets[k] = holder
	_sync_tps_editor_preview_offsets()


func _sync_tps_editor_preview_offsets() -> void:
	if _tps_preview_root == null or not is_instance_valid(_tps_preview_root):
		return
	if _tps_preview_backpack != null and is_instance_valid(_tps_preview_backpack):
		_tps_preview_backpack.visible = editor_preview_tps_backpack
		_tps_preview_backpack.position = tps_backpack_offset_pos
		_tps_preview_backpack.rotation_degrees = tps_backpack_offset_rot_deg
		_tps_preview_backpack.scale = tps_backpack_offset_scale
	if _tps_preview_phone_holder != null and is_instance_valid(_tps_preview_phone_holder):
		_tps_preview_phone_holder.position = tps_phone_offset_pos
		_tps_preview_phone_holder.rotation_degrees = tps_phone_offset_rot_deg
		_tps_preview_phone_holder.scale = tps_phone_offset_scale
	var cfg: Dictionary = {
		int(RightEquip.FLASHLIGHT): [tps_flashlight_offset_pos, tps_flashlight_offset_rot_deg, tps_flashlight_offset_scale, tps_flashlight_model_offset],
		int(RightEquip.HANDGUN): [tps_handgun_offset_pos, tps_handgun_offset_rot_deg, tps_handgun_offset_scale, tps_handgun_model_offset],
		int(RightEquip.AXE): [tps_axe_offset_pos, tps_axe_offset_rot_deg, tps_axe_offset_scale, tps_axe_model_offset],
		int(RightEquip.GOLOK): [tps_golok_offset_pos, tps_golok_offset_rot_deg, tps_golok_offset_scale, tps_golok_model_offset],
		int(RightEquip.KAYU_SAKTI): [tps_kayu_sakti_offset_pos, tps_kayu_sakti_offset_rot_deg, tps_kayu_sakti_offset_scale, tps_kayu_sakti_model_offset],
		int(RightEquip.BELATI_KARAT): [tps_belati_karat_offset_pos, tps_belati_karat_offset_rot_deg, tps_belati_karat_offset_scale, tps_belati_karat_model_offset],
	}
	for k: int in cfg.keys():
		var arr: Array = cfg[k]
		var h: Node3D = _tps_preview_sockets.get(k, null) as Node3D
		if h != null and is_instance_valid(h):
			h.position = arr[0] as Vector3
			h.rotation_degrees = arr[1] as Vector3
			h.scale = arr[2] as Vector3
		var m: Node3D = _tps_preview_models.get(k, null) as Node3D
		if m != null and is_instance_valid(m):
			m.position = arr[3] as Vector3


func _play_tps_editor_preview_anim() -> void:
	if _tps_preview_anim == null or not is_instance_valid(_tps_preview_anim):
		return
	var target_anim: StringName = &"idle"
	match editor_preview_tps_anim:
		EditorPreviewTpsAnim.AUTO:
			target_anim = &"pistol_idle" if editor_preview_mode == EditorPreviewMode.HANDGUN else &"idle"
		EditorPreviewTpsAnim.IDLE:
			target_anim = &"idle"
		EditorPreviewTpsAnim.WALK:
			target_anim = &"walk"
		EditorPreviewTpsAnim.RUN:
			target_anim = &"run"
		EditorPreviewTpsAnim.CROUCH_IDLE:
			target_anim = &"crouch_idle"
		EditorPreviewTpsAnim.PISTOL_IDLE:
			target_anim = &"pistol_idle"
		EditorPreviewTpsAnim.PISTOL_WALK:
			target_anim = &"pistol_walk"
		EditorPreviewTpsAnim.PISTOL_CROUCH:
			target_anim = &"pistol_crouch_idle"
		EditorPreviewTpsAnim.MELEE_SLASH:
			target_anim = &"melee_slash"
	if _tps_preview_anim.has_animation(target_anim):
		var anim_res: Animation = _tps_preview_anim.get_animation(target_anim)
		if anim_res != null:
			anim_res.loop_mode = Animation.LOOP_LINEAR
		if editor_preview_tps_pause_anim:
			if _tps_preview_last_anim != target_anim:
				_tps_preview_last_anim = target_anim
				_tps_preview_anim.play(target_anim)
			_tps_preview_anim.pause()
			var dur: float = anim_res.length if anim_res != null else 1.0
			_tps_preview_anim.seek(clampf(editor_preview_tps_anim_seek, 0.0, 1.0) * dur, true)
		elif _tps_preview_last_anim != target_anim or not _tps_preview_anim.is_playing():
			_tps_preview_last_anim = target_anim
			_tps_preview_anim.play(target_anim)


func _apply_editor_preview_state() -> void:
	if not Engine.is_editor_hint():
		return
	if editor_preview_mode == EditorPreviewMode.OFF:
		_cleanup_tps_editor_preview()
		var fps_char: Node3D = _character_root if (_character_root != null and is_instance_valid(_character_root)) else (get_node_or_null(character_model_path) as Node3D if not character_model_path.is_empty() else null)
		if fps_char != null:
			fps_char.visible = true
		active_right_equip = RightEquip.NONE
		_target_right_equip = RightEquip.NONE
		_swap_phase = SwapPhase.IDLE
		_phone_open = false
		_phone_blend = 0.0
		_apply_right_socket_visibility(RightEquip.NONE)
		_apply_left_socket_visibility(false)
		if _skeleton != null and is_instance_valid(_skeleton):
			_skeleton.reset_bone_poses()
		return

	var want_right: RightEquip = RightEquip.NONE
	var want_phone: bool = false
	match editor_preview_mode:
		EditorPreviewMode.FLASHLIGHT:
			want_right = RightEquip.FLASHLIGHT
		EditorPreviewMode.AXE:
			want_right = RightEquip.AXE
		EditorPreviewMode.HANDPHONE:
			want_phone = true
		EditorPreviewMode.HANDGUN:
			want_right = RightEquip.HANDGUN
		EditorPreviewMode.GOLOK:
			want_right = RightEquip.GOLOK
		EditorPreviewMode.KAYU_SAKTI:
			want_right = RightEquip.KAYU_SAKTI
		EditorPreviewMode.BELATI_KARAT:
			want_right = RightEquip.BELATI_KARAT

	if editor_preview_perspective == EditorPreviewPerspective.TPS:
		var fps_char_t: Node3D = _character_root if (_character_root != null and is_instance_valid(_character_root)) else (get_node_or_null(character_model_path) as Node3D if not character_model_path.is_empty() else null)
		if fps_char_t != null:
			fps_char_t.visible = false
		_ensure_tps_editor_preview()
		for k: int in _tps_preview_sockets.keys():
			var h: Node3D = _tps_preview_sockets[k] as Node3D
			if h != null and is_instance_valid(h):
				h.visible = (k == int(want_right))
		if _tps_preview_phone_holder != null and is_instance_valid(_tps_preview_phone_holder):
			_tps_preview_phone_holder.visible = want_phone
		_sync_tps_editor_preview_offsets()
		_sync_tps_editor_preview_camera(true)
		_play_tps_editor_preview_anim()
		return

	# FPS Editor Preview
	_cleanup_tps_editor_preview()
	if not _is_setup:
		setup_rig(null)
	if _character_root != null and is_instance_valid(_character_root):
		_character_root.visible = true
	active_right_equip = want_right
	_target_right_equip = want_right
	_phone_open = want_phone
	_phone_blend = 1.0 if want_phone else 0.0
	_swap_phase = SwapPhase.IDLE
	_apply_right_socket_visibility(active_right_equip)
	_apply_left_socket_visibility(_phone_open)
	sync_item_offsets()


func setup_rig(character_root: Node3D = null) -> void:
	if _is_setup:
		sync_item_offsets()
		return

	_character_root = character_root
	if _character_root == null and not character_model_path.is_empty():
		_character_root = get_node_or_null(character_model_path) as Node3D

	if _character_root != null:
		_skeleton = _find_first_typed(_character_root, "Skeleton3D") as Skeleton3D
		_anim_player = _find_first_typed(_character_root, "AnimationPlayer") as AnimationPlayer
		_configure_character_meshes(_character_root)
		apply_bima_skin_tone(_character_root)
		_resolve_skeleton_bones()
		_setup_character_animations()

	_build_hand_attachments()
	sync_item_offsets()
	_apply_right_socket_visibility(RightEquip.NONE)
	_apply_left_socket_visibility(false)
	_is_setup = true


var _last_led_state: int = -1


func _update_flashlight_led() -> void:
	if _flashlight_led_mesh == null or not is_instance_valid(_flashlight_led_mesh) or _flashlight_led_mat == null:
		return
	var show_led: bool = (not Engine.is_editor_hint()) and _flashlight_socket != null and _flashlight_socket.visible and GameManager.flashlight_on
	if _flashlight_led_mesh.visible != show_led:
		_flashlight_led_mesh.visible = show_led
	if not show_led:
		_last_led_state = 0
		return
	var batt: float = GameManager.flashlight_battery
	var led_state: int = 1 if batt > 50.0 else (2 if batt > 20.0 else (3 if sin(Time.get_ticks_msec() * 0.014) > 0.0 else 4))
	if led_state == _last_led_state:
		return
	_last_led_state = led_state
	if led_state == 1:
		_flashlight_led_mat.albedo_color = Color(0.24, 0.95, 0.45)
	elif led_state == 2:
		_flashlight_led_mat.albedo_color = Color(0.98, 0.78, 0.22)
	elif led_state == 3:
		_flashlight_led_mat.albedo_color = Color(1.0, 0.20, 0.16)
	else:
		_flashlight_led_mat.albedo_color = Color(0.22, 0.04, 0.04)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if editor_preview_mode == EditorPreviewMode.OFF:
			return
		if editor_preview_perspective == EditorPreviewPerspective.TPS:
			if _tps_preview_root == null or not is_instance_valid(_tps_preview_root):
				_apply_editor_preview_state()
			_sync_tps_editor_preview_offsets()
			_play_tps_editor_preview_anim()
			return
		if not _is_setup:
			_apply_editor_preview_state()
		if not _is_setup:
			return
		if _skeleton != null and is_instance_valid(_skeleton):
			_skeleton.reset_bone_poses()
		_look_pitch = deg_to_rad(editor_preview_pitch_deg)
		_head_bob_y = 0.0
		_idle_time = 0.0
		_is_moving = false
		_is_sprinting = false
		sync_item_offsets()
		_apply_procedural_skeleton_pose(0.0)
		return
	if not _is_setup or GameManager.state != GameManager.GameState.PLAYING:
		return
	_update_flashlight_led()
	# Decay sway di render-frame agar mulus bebas jitter saat swipe kamera/tengok kanan-kiri
	_sway_lag = _sway_lag.lerp(Vector2.ZERO, 1.0 - exp(-delta * 18.0))
	_apply_procedural_skeleton_pose(delta)


func begin_prewarm() -> void:
	if Engine.is_editor_hint() or not _is_setup:
		return
	_prewarm_active = true
	if _flashlight_socket != null:
		_flashlight_socket.visible = true
		_flashlight_socket.scale = Vector3(0.0005, 0.0005, 0.0005)
	if _axe_socket != null:
		_axe_socket.visible = true
		_axe_socket.scale = Vector3(0.0005, 0.0005, 0.0005)
	if _golok_socket != null:
		_golok_socket.visible = true
		_golok_socket.scale = Vector3(0.0005, 0.0005, 0.0005)
	if _kayu_sakti_socket != null:
		_kayu_sakti_socket.visible = true
		_kayu_sakti_socket.scale = Vector3(0.0005, 0.0005, 0.0005)
	if _belati_karat_socket != null:
		_belati_karat_socket.visible = true
		_belati_karat_socket.scale = Vector3(0.0005, 0.0005, 0.0005)
	if _handgun_socket != null:
		_handgun_socket.visible = true
		_handgun_socket.scale = Vector3(0.0001, 0.0001, 0.0001)
	if _phone_socket != null:
		_phone_socket.visible = true
		_phone_socket.scale = Vector3(0.0005, 0.0005, 0.0005)


func end_prewarm() -> void:
	if not _prewarm_active:
		return
	_prewarm_active = false
	sync_item_offsets()
	_apply_right_socket_visibility(active_right_equip)
	_apply_left_socket_visibility(_phone_open)


func sync_item_offsets() -> void:
	if _prewarm_active:
		return
	if _flashlight_socket != null:
		_flashlight_socket.position = flashlight_offset_pos
		_flashlight_socket.rotation_degrees = flashlight_offset_rot_deg
		_flashlight_socket.scale = flashlight_offset_scale
	if _axe_socket != null:
		_axe_socket.position = axe_offset_pos
		_axe_socket.rotation_degrees = axe_offset_rot_deg
		_axe_socket.scale = axe_offset_scale
	if _axe_model != null:
		_axe_model.position = axe_model_offset
	if _golok_socket != null:
		_golok_socket.position = golok_offset_pos
		_golok_socket.rotation_degrees = golok_offset_rot_deg
		_golok_socket.scale = golok_offset_scale
	if _golok_pivot != null:
		_golok_pivot.rotation_degrees = golok_pivot_rot_deg
	if _golok_model != null:
		_golok_model.position = golok_model_offset
	if _kayu_sakti_socket != null:
		_kayu_sakti_socket.position = kayu_sakti_offset_pos
		_kayu_sakti_socket.rotation_degrees = kayu_sakti_offset_rot_deg
		_kayu_sakti_socket.scale = kayu_sakti_offset_scale
	if _kayu_sakti_model != null:
		_kayu_sakti_model.position = kayu_sakti_model_offset
	if _belati_karat_socket != null:
		_belati_karat_socket.position = belati_karat_offset_pos
		_belati_karat_socket.rotation_degrees = belati_karat_offset_rot_deg
		_belati_karat_socket.scale = belati_karat_offset_scale
	if _belati_karat_model != null:
		_belati_karat_model.position = belati_karat_model_offset
	if _handgun_socket != null:
		_handgun_socket.position = handgun_offset_pos
		_handgun_socket.rotation_degrees = handgun_offset_rot_deg
		_handgun_socket.scale = handgun_offset_scale
	if _phone_socket != null:
		_phone_socket.position = phone_offset_pos
		_phone_socket.rotation_degrees = phone_offset_rot_deg
		_phone_socket.scale = phone_offset_scale


func get_detected_bone_info() -> Dictionary:
	return {
		"right_hand": detected_right_hand_bone,
		"left_hand": detected_left_hand_bone,
		"has_skeleton": _skeleton != null,
		"has_animation_player": _anim_player != null,
		"idle_anim": String(_idle_anim_name),
		"walk_anim": String(_walk_anim_name),
		"run_anim": String(_run_anim_name),
	}


func has_flashlight_muzzle() -> bool:
	return _flashlight_muzzle != null and is_instance_valid(_flashlight_muzzle) and _flashlight_socket != null and _flashlight_socket.visible


func get_flashlight_muzzle_global_position() -> Vector3:
	if has_flashlight_muzzle():
		return _flashlight_muzzle.global_position
	if _flashlight_socket != null and is_instance_valid(_flashlight_socket):
		return _flashlight_socket.global_position
	return global_position


func _reset_bone_to_rest(bone_idx: int) -> void:
	if _skeleton == null or bone_idx < 0:
		return
	_skeleton.set_bone_pose_rotation(bone_idx, _skeleton.get_bone_rest(bone_idx).basis.get_rotation_quaternion())


func _reset_right_hand_bones(include_arm: bool = true) -> void:
	if _skeleton == null:
		return
	if include_arm:
		_reset_bone_to_rest(_right_shoulder_idx)
		_reset_bone_to_rest(_right_arm_idx)
		_reset_bone_to_rest(_right_forearm_idx)
		_reset_bone_to_rest(_right_hand_idx)
	for idx: int in _right_finger_idxs:
		_reset_bone_to_rest(idx)


func _reset_left_hand_bones(include_arm: bool = true) -> void:
	if _skeleton == null:
		return
	if include_arm:
		_reset_bone_to_rest(_left_shoulder_idx)
		_reset_bone_to_rest(_left_arm_idx)
		_reset_bone_to_rest(_left_forearm_idx)
		_reset_bone_to_rest(_left_hand_idx)
	for idx: int in _left_finger_idxs:
		_reset_bone_to_rest(idx)


func get_target_right_equip() -> RightEquip:
	return _target_right_equip


func force_unequip_all() -> void:
	if _prewarm_active:
		end_prewarm()
	active_right_equip = RightEquip.NONE
	_target_right_equip = RightEquip.NONE
	_swap_phase = SwapPhase.IDLE
	_swap_t = 0.0
	_swing_timer = 0.0
	_swing_is_axe = false
	_action_anim_timer = 0.0
	_action_anim_name = &""
	_phone_open = false
	_phone_blend = 0.0
	_was_right_equipped = false
	_was_left_equipped = false
	_apply_right_socket_visibility(RightEquip.NONE)
	_apply_left_socket_visibility(false)
	_reset_right_hand_bones(true)
	_reset_left_hand_bones(true)


func request_right_equip(new_equip: RightEquip) -> void:
	if _prewarm_active:
		end_prewarm()
	if new_equip == RightEquip.NONE:
		_swing_timer = 0.0
		_swing_is_axe = false
		if _action_anim_name == &"ual/TreeChopping" or _action_anim_name == &"TreeChopping":
			_action_anim_timer = 0.0
			_action_anim_name = &""
			_current_anim_name = &""
	if new_equip == _target_right_equip and (_swap_phase != SwapPhase.IDLE or active_right_equip == new_equip):
		return
	_target_right_equip = new_equip
	if active_right_equip == RightEquip.NONE and _swap_phase == SwapPhase.IDLE:
		active_right_equip = new_equip
		_apply_right_socket_visibility(active_right_equip)
		_swap_phase = SwapPhase.RAISING
		_swap_t = 0.0
	else:
		if _swap_phase == SwapPhase.RAISING:
			_swap_t = 1.0 - _swap_t
		elif _swap_phase == SwapPhase.IDLE:
			_swap_t = 0.0
		_swap_phase = SwapPhase.LOWERING


func set_phone_open(opened: bool) -> void:
	if _prewarm_active:
		end_prewarm()
	_phone_open = opened
	if opened:
		_apply_left_socket_visibility(true)


func trigger_swing(is_axe_chop: bool = false) -> void:
	var is_golok: bool = (active_right_equip == RightEquip.GOLOK)
	var is_kayu: bool = (active_right_equip == RightEquip.KAYU_SAKTI)
	var is_belati: bool = (active_right_equip == RightEquip.BELATI_KARAT)
	_swing_is_axe = is_axe_chop or (active_right_equip == RightEquip.AXE) or is_golok or is_kayu or is_belati
	_swing_duration = 0.22 if is_belati else (0.26 if is_golok else (0.32 if is_kayu else (0.36 if _swing_is_axe else 0.24)))
	_swing_timer = _swing_duration
	if _swing_is_axe:
		play_body_action("TreeChopping", 0.52)


func play_body_action(clip_name: String, duration: float = 0.85) -> void:
	if _anim_player == null or Engine.is_editor_hint():
		return
	var target: StringName = StringName("ual/" + clip_name)
	if not _anim_player.has_animation(target):
		target = StringName(clip_name)
	if not _anim_player.has_animation(target):
		return
	var anim_res: Animation = _anim_player.get_animation(target)
	if anim_res != null:
		anim_res.loop_mode = Animation.LOOP_NONE
	_action_anim_name = target
	_action_anim_timer = maxf(0.25, duration)
	_current_anim_name = target
	_anim_player.speed_scale = 1.0
	_anim_player.play(target, 0.16)


func add_look_sway(yaw_delta: float, pitch_delta: float) -> void:
	# Inersia mikro sangat kecil agar tangan tetap steady saat menoleh kanan-kiri / swipe kamera
	_sway_lag.x = clampf(_sway_lag.x + yaw_delta * 0.08, -0.012, 0.012)
	_sway_lag.y = clampf(_sway_lag.y + pitch_delta * 0.06, -0.010, 0.010)


func set_look_pitch(pitch_rad: float) -> void:
	_look_pitch = pitch_rad


func reset_look_sway() -> void:
	_sway_lag = Vector2.ZERO


func update_animation(delta: float, is_moving: bool, is_sprinting: bool, look_pitch: float = 0.0, head_bob_y: float = 0.0, is_crouching: bool = false, is_airborne: bool = false) -> void:
	_idle_time += delta
	_is_moving = is_moving
	_is_sprinting = is_sprinting
	_is_crouching = is_crouching
	var landed_now: bool = _was_airborne and not is_airborne
	_was_airborne = is_airborne
	_is_airborne = is_airborne
	if landed_now and _action_anim_timer <= 0.0 and _jump_land_anim_name != &"":
		play_body_action("Jump_Land", 0.34)
	if _action_anim_timer > 0.0:
		_action_anim_timer = maxf(0.0, _action_anim_timer - delta)
		if _action_anim_timer <= 0.0:
			_action_anim_name = &""
			_current_anim_name = &""
	_look_pitch = look_pitch
	_head_bob_y = head_bob_y if delta <= 0.0 else lerpf(_head_bob_y, head_bob_y, minf(1.0, delta * 24.0))

	if is_moving:
		_bob_time += delta * (11.5 if is_sprinting else 7.2)
		_walk_cycle_time += delta * (10.5 if is_sprinting else 6.8)
	_move_blend = move_toward(_move_blend, 1.0 if is_moving else 0.0, delta * 8.0)
	_sprint_blend = move_toward(_sprint_blend, 1.0 if (is_moving and is_sprinting) else 0.0, delta * 7.0)

	_update_locomotion_clip(is_moving, is_sprinting)


func _find_first_typed(root: Node, type_name: String) -> Node:
	if root.is_class(type_name):
		return root
	for ch: Node in root.get_children():
		var found: Node = _find_first_typed(ch, type_name)
		if found != null:
			return found
	return null


const BIMA_POLHUT_OUTFIT_TEX: String = "res://assets/textures/bima_polhut_outfit.png"

static func apply_bima_skin_tone(node: Node) -> void:
	if node == null:
		return
	var polhut_tex: Texture2D = null
	if ResourceLoader.exists(BIMA_POLHUT_OUTFIT_TEX):
		polhut_tex = ResourceLoader.load(BIMA_POLHUT_OUTFIT_TEX) as Texture2D
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var surf_count: int = mi.mesh.get_surface_count()
			var mesh_name_l: String = mi.name.to_lower()
			for si: int in range(surf_count):
				var mat: Material = mi.get_active_material(si)
				if mat == null:
					mat = mi.mesh.surface_get_material(si)
				if mat is BaseMaterial3D:
					var mname: String = mat.resource_name.to_lower()
					var is_skin: bool = mname.contains("body_map") or mname.contains("head_map") or (mname.is_empty() and (mesh_name_l.begins_with("body") or mesh_name_l.begins_with("head")))
					var is_outfit: bool = mname.contains("outfit_map") or mesh_name_l.contains("clothing") or mesh_name_l.contains("outfit")
					if is_skin:
						var dup: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
						if dup != null:
							dup.albedo_color = BIMA_SKIN_TINT
							dup.roughness = maxf(dup.roughness, 0.58)
							mi.set_surface_override_material(si, dup)
					elif is_outfit and polhut_tex != null:
						var dup_o: BaseMaterial3D = mat.duplicate() as BaseMaterial3D
						if dup_o != null:
							dup_o.albedo_texture = polhut_tex
							dup_o.albedo_color = Color.WHITE
							dup_o.roughness = maxf(dup_o.roughness, 0.72)
							mi.set_surface_override_material(si, dup_o)
	for ch: Node in node.get_children():
		apply_bima_skin_tone(ch)


func _configure_character_meshes(node: Node) -> void:
	if Engine.is_editor_hint():
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.extra_cull_margin = 2.0
		if _is_head_mesh(mi):
			# Visual Layer 3: tetap melempar bayangan & terlihat di cutscene MenuCamera, disembunyikan dari kamera FPS
			mi.layers = 4
		else:
			# Visual Layer 2: tubuh & pakaian tampak di kamera FPS, bebas silau sorot SpotLight senter
			mi.layers = 2
	for ch: Node in node.get_children():
		_configure_character_meshes(ch)


func _is_head_mesh(mi: MeshInstance3D) -> bool:
	var tokens: Array[String] = ["head", "cornea", "eye", "teeth", "lash", "hair", "brow", "mouth", "tongue", "face"]
	var candidates: Array[String] = [mi.name.to_lower()]
	if mi.mesh != null:
		candidates.append(mi.mesh.resource_name.to_lower())
		for s_idx: int in range(mi.mesh.get_surface_count()):
			var mat: Material = mi.get_active_material(s_idx)
			if mat != null:
				candidates.append(mat.resource_name.to_lower())
	for text_val: String in candidates:
		for tok: String in tokens:
			if text_val.contains(tok):
				return true
	# Fallback berbasis AABB untuk mesh kepala pada rig centimeter atau meter
	if mi.mesh != null:
		var aabb: AABB = mi.mesh.get_aabb()
		var min_y: float = aabb.position.y
		var max_x: float = aabb.size.x
		if min_y > 132.0 and max_x < 40.0:
			return true
		if min_y > 1.32 and min_y < 2.2 and max_x < 0.40:
			return true
	return false


func _normalize_bone_key(raw_name: String) -> String:
	var lower: String = raw_name.to_lower()
	lower = lower.replace(":", "")
	lower = lower.replace("_", "")
	lower = lower.replace(".", "")
	lower = lower.replace("-", "")
	lower = lower.replace(" ", "")
	return lower


func _resolve_skeleton_bones() -> void:
	if _skeleton == null:
		return

	var finger_exclude: Array[String] = ["thumb", "index", "middle", "ring", "pinky", "little", "finger", "end", "tip"]

	# Tangan Kanan (dengan dukungan manual override dari Inspector)
	if not right_hand_bone_override.is_empty():
		_right_hand_idx = _skeleton.find_bone(right_hand_bone_override)
	if _right_hand_idx == -1:
		_right_hand_idx = _find_bone_idx(
			["mixamorig:RightHand_035", "mixamorig_RightHand_035", "mixamorig:RightHand", "mixamorig_RightHand", "RightHand", "Hand.R", "hand_r", "R_Hand"],
			["right", "hand"],
			finger_exclude
		)

	# Tangan Kiri (dengan dukungan manual override dari Inspector)
	if not left_hand_bone_override.is_empty():
		_left_hand_idx = _skeleton.find_bone(left_hand_bone_override)
	if _left_hand_idx == -1:
		_left_hand_idx = _find_bone_idx(
			["mixamorig:LeftHand_011", "mixamorig_LeftHand_011", "mixamorig:LeftHand", "mixamorig_LeftHand", "LeftHand", "Hand.L", "hand_l", "L_Hand"],
			["left", "hand"],
			finger_exclude
		)

	detected_right_hand_bone = _skeleton.get_bone_name(_right_hand_idx) if _right_hand_idx != -1 else ""
	detected_left_hand_bone = _skeleton.get_bone_name(_left_hand_idx) if _left_hand_idx != -1 else ""

	# Rantai bahu -> lengan atas -> lengan bawah
	_right_shoulder_idx = _find_bone_idx(
		["mixamorig:RightShoulder_032", "mixamorig_RightShoulder_032", "RightShoulder", "Shoulder.R", "clavicle_r"],
		["right", "shoulder"],
		[]
	)
	_right_arm_idx = _find_bone_idx(
		["mixamorig:RightArm_033", "mixamorig_RightArm_033", "RightArm", "UpperArm.R", "upper_arm.R", "upperarm_r"],
		["right", "arm"],
		["forearm", "lower"]
	)
	_right_forearm_idx = _find_bone_idx(
		["mixamorig:RightForeArm_034", "mixamorig_RightForeArm_034", "RightForeArm", "ForeArm.R", "lower_arm.R", "forearm_r"],
		["right", "forearm"],
		[]
	)

	_left_shoulder_idx = _find_bone_idx(
		["mixamorig:LeftShoulder_08", "mixamorig_LeftShoulder_08", "LeftShoulder", "Shoulder.L", "clavicle_l"],
		["left", "shoulder"],
		[]
	)
	_left_arm_idx = _find_bone_idx(
		["mixamorig:LeftArm_09", "mixamorig_LeftArm_09", "LeftArm", "UpperArm.L", "upper_arm.L", "upperarm_l"],
		["left", "arm"],
		["forearm", "lower"]
	)
	_left_forearm_idx = _find_bone_idx(
		["mixamorig:LeftForeArm_010", "mixamorig_LeftForeArm_010", "LeftForeArm", "ForeArm.L", "lower_arm.L", "forearm_l"],
		["left", "forearm"],
		[]
	)

	# Rantai kaki untuk procedural walk stride jika animasi berjalan belum ada di GLB
	_left_upleg_idx = _find_bone_idx(
		["mixamorig:LeftUpLeg_055", "mixamorig_LeftUpLeg_055", "LeftUpLeg", "Thigh.L"],
		["left", "upleg"],
		[]
	)
	_left_leg_idx = _find_bone_idx(
		["mixamorig:LeftLeg_056", "mixamorig_LeftLeg_056", "LeftLeg", "Shin.L"],
		["left", "leg"],
		["upleg"]
	)
	_right_upleg_idx = _find_bone_idx(
		["mixamorig:RightUpLeg_060", "mixamorig_RightUpLeg_060", "RightUpLeg", "Thigh.R"],
		["right", "upleg"],
		[]
	)
	_right_leg_idx = _find_bone_idx(
		["mixamorig:RightLeg_061", "mixamorig_RightLeg_061", "RightLeg", "Shin.R"],
		["right", "leg"],
		["upleg"]
	)

	_collect_finger_bones("right", _right_finger_idxs)
	_collect_finger_bones("left", _left_finger_idxs)


func _find_bone_idx(candidates: Array[String], required_tokens: Array[String], excluded_tokens: Array[String]) -> int:
	if _skeleton == null:
		return -1

	for cand: String in candidates:
		var exact: int = _skeleton.find_bone(cand)
		if exact != -1:
			return exact

	var bone_count: int = _skeleton.get_bone_count()
	for cand: String in candidates:
		var cand_norm: String = _normalize_bone_key(cand)
		for idx: int in range(bone_count):
			var bname_norm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
			if bname_norm == cand_norm:
				return idx

	for idx: int in range(bone_count):
		var bname_norm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		var ok: bool = true
		for req: String in required_tokens:
			if not bname_norm.contains(req):
				ok = false
				break
		if not ok:
			continue
		for ex: String in excluded_tokens:
			if bname_norm.contains(ex):
				ok = false
				break
		if ok:
			return idx
	return -1


func _collect_finger_bones(side_token: String, out_list: Array[int]) -> void:
	out_list.clear()
	if _skeleton == null:
		return
	var finger_tokens: Array[String] = ["thumb", "index", "middle", "ring", "pinky"]
	for idx: int in range(_skeleton.get_bone_count()):
		var bnorm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		if not bnorm.contains(side_token) or not bnorm.contains("hand"):
			continue
		for ftok: String in finger_tokens:
			if bnorm.contains(ftok):
				if bnorm.contains(ftok + "4") or bnorm.contains("end") or bnorm.contains("tip"):
					break
				out_list.append(idx)
				break


func _get_rel_basis_quat(root: Node, target: Node3D) -> Quaternion:
	var b: Basis = Basis.IDENTITY
	var cur: Node = target
	while cur != null and cur != root:
		if cur is Node3D:
			b = (cur as Node3D).transform.basis.orthonormalized() * b
		cur = cur.get_parent()
	return b.get_rotation_quaternion().normalized()


func _attach_shared_ual_to_bima() -> void:
	if Engine.is_editor_hint() or _anim_player == null or _skeleton == null:
		return
	if _anim_player.has_animation_library("ual"):
		return
	var ual_path: String = "res://assets/models/npcs/npc_shared_anims.glb"
	if not ResourceLoader.exists(ual_path):
		return
	var packed: PackedScene = ResourceLoader.load(ual_path) as PackedScene
	if packed == null:
		return
	var tmp: Node = packed.instantiate()
	if tmp == null:
		return
	var src_ap: AnimationPlayer = _find_first_typed(tmp, "AnimationPlayer") as AnimationPlayer
	var src_skel: Skeleton3D = _find_first_typed(tmp, "Skeleton3D") as Skeleton3D
	if src_ap == null or src_skel == null or not src_ap.has_animation_library(""):
		tmp.free()
		return
	var ap_root: Node = _anim_player.get_node_or_null(_anim_player.root_node)
	if ap_root == null:
		tmp.free()
		return
	var dst_skel_path: NodePath = ap_root.get_path_to(_skeleton)
	var norm_to_dst: Dictionary = {}
	for i: int in range(_skeleton.get_bone_count()):
		var bn: String = _skeleton.get_bone_name(i)
		var raw_parts: PackedStringArray = bn.split("_")
		if raw_parts.size() > 1 and raw_parts[raw_parts.size() - 1].is_valid_int():
			raw_parts.remove_at(raw_parts.size() - 1)
		var clean_bn: String = "_".join(raw_parts)
		norm_to_dst[_normalize_bone_key(clean_bn)] = i

	var q_src_skel: Quaternion = _get_rel_basis_quat(tmp, src_skel)
	var q_dst_skel: Quaternion = _get_rel_basis_quat(_character_root, _skeleton)
	var q_root_adapt: Quaternion = (q_dst_skel.inverse() * q_src_skel).normalized()

	var src_to_dst: Dictionary = {}
	var c_map: Dictionary = {}
	for si: int in range(src_skel.get_bone_count()):
		var sbn: String = src_skel.get_bone_name(si)
		var nk: String = _normalize_bone_key(sbn)
		# Pengaman ganda: JANGAN pernah menyentuh tulang jari Bima agar genggaman senter/HP/kapak 100% presisi
		if nk.contains("thumb") or nk.contains("index") or nk.contains("middle") or nk.contains("ring") or nk.contains("pinky"):
			continue
		if not norm_to_dst.has(nk):
			continue
		var di: int = int(norm_to_dst[nk])
		var dbn: String = _skeleton.get_bone_name(di)
		src_to_dst[sbn] = dbn
		var q_dst_g: Quaternion = (q_dst_skel * _skeleton.get_bone_global_rest(di).basis.get_rotation_quaternion()).normalized()
		var q_src_g: Quaternion = (q_src_skel * src_skel.get_bone_global_rest(si).basis.get_rotation_quaternion()).normalized()
		c_map[dbn] = (q_dst_g.inverse() * q_src_g).normalized()

	var src_lib: AnimationLibrary = src_ap.get_animation_library("")
	var out_lib: AnimationLibrary = AnimationLibrary.new()
	const BIMA_CLIPS: PackedStringArray = [
		"Idle", "Walk", "Jog_Fwd", "Sprint", "Crouch_Idle", "Crouch_Fwd",
		"Jump_Start", "Jump", "Jump_Land", "Interact", "PickUp_Table",
		"Chest_Open", "Consume", "Fixing_Kneeling", "TreeChopping",
		"Hit_Chest", "Hit_Knockback", "Death01", "LayToIdle"
	]
	const KEEP_POS_CLIPS: PackedStringArray = [
		"Crouch_Idle", "Crouch_Fwd", "Jump_Start", "Jump", "Jump_Land",
		"Fixing_Kneeling", "Death01", "LayToIdle"
	]
	const FPS_STABLE_UPPER_CLIPS: PackedStringArray = [
		"Idle", "Walk", "Jog_Fwd", "Sprint"
	]
	const UPPER_BODY_KEYS: PackedStringArray = [
		"spine", "spine1", "spine2", "neck", "head",
		"leftshoulder", "leftarm", "leftforearm", "lefthand",
		"rightshoulder", "rightarm", "rightforearm", "righthand"
	]
	# Ambil pose atas tubuh terkalibrasi dari animasi bawaan standing_man.glb (mixamo_com) agar
	# posisi senter/kapak/HP tetap 100% pas di tengah layar & tangan tidak naik meraba saat berjalan!
	var base_upper_rot: Dictionary = {}
	var base_anim: Animation = null
	for aname: String in _anim_player.get_animation_list():
		if not aname.begins_with("ual/"):
			base_anim = _anim_player.get_animation(aname)
			break
	if base_anim != null:
		for bt: int in range(base_anim.get_track_count()):
			if base_anim.track_get_type(bt) != Animation.TYPE_ROTATION_3D:
				continue
			var btp: NodePath = base_anim.track_get_path(bt)
			if btp.get_subname_count() < 1 or base_anim.track_get_key_count(bt) < 1:
				continue
			base_upper_rot[String(btp.get_subname(0))] = base_anim.track_get_key_value(bt, 0) as Quaternion

	for cname: String in BIMA_CLIPS:
		if not src_lib.has_animation(cname):
			continue
		var src_anim: Animation = src_lib.get_animation(cname)
		var anim: Animation = Animation.new()
		anim.length = src_anim.length
		anim.loop_mode = src_anim.loop_mode
		var allow_pos: bool = KEEP_POS_CLIPS.has(cname)
		var keep_fps_upper: bool = FPS_STABLE_UPPER_CLIPS.has(cname) and not base_upper_rot.is_empty()
		for t: int in range(src_anim.get_track_count()):
			var ttype: Animation.TrackType = src_anim.track_get_type(t)
			if ttype != Animation.TYPE_ROTATION_3D and (ttype != Animation.TYPE_POSITION_3D or not allow_pos):
				continue
			var tpath: NodePath = src_anim.track_get_path(t)
			if tpath.get_subname_count() < 1:
				continue
			var sbn: String = String(tpath.get_subname(0))
			if not src_to_dst.has(sbn):
				continue
			var dbn: String = str(src_to_dst[sbn])
			var di: int = _skeleton.find_bone(dbn)
			var pi: int = _skeleton.get_bone_parent(di)
			var q_cp: Quaternion = q_root_adapt
			if pi >= 0:
				var pbn: String = _skeleton.get_bone_name(pi)
				if c_map.has(pbn):
					q_cp = c_map[pbn] as Quaternion
				else:
					var q_dst_p_w: Quaternion = (q_dst_skel * _skeleton.get_bone_global_rest(pi).basis.get_rotation_quaternion()).normalized()
					q_cp = (q_dst_p_w.inverse() * q_src_skel).normalized()
			var q_cb: Quaternion = c_map[dbn] as Quaternion
			var q_cb_inv: Quaternion = q_cb.inverse()
			var nt: int = anim.add_track(ttype)
			anim.track_set_path(nt, NodePath(String(dst_skel_path) + ":" + dbn))
			anim.track_set_interpolation_type(nt, src_anim.track_get_interpolation_type(t))
			if ttype == Animation.TYPE_ROTATION_3D:
				var is_upper_lock: bool = false
				if keep_fps_upper and base_upper_rot.has(dbn):
					var nk_u: String = _normalize_bone_key(sbn).replace("mixamorig", "")
					if UPPER_BODY_KEYS.has(nk_u):
						is_upper_lock = true
				if is_upper_lock:
					var q_base: Quaternion = base_upper_rot[dbn] as Quaternion
					anim.rotation_track_insert_key(nt, 0.0, q_base)
					anim.rotation_track_insert_key(nt, maxf(0.05, anim.length), q_base)
				else:
					for k: int in range(src_anim.track_get_key_count(t)):
						var kt: float = src_anim.track_get_key_time(t, k)
						var q_val: Quaternion = src_anim.track_get_key_value(t, k) as Quaternion
						anim.rotation_track_insert_key(nt, kt, (q_cp * q_val * q_cb_inv).normalized())
			else:
				var si_b: int = src_skel.find_bone(sbn)
				var src_r: Vector3 = src_skel.get_bone_rest(si_b).origin
				var dst_r: Vector3 = _skeleton.get_bone_rest(di).origin
				var p_scale: float = dst_r.length() / maxf(src_r.length(), 0.001)
				for k: int in range(src_anim.track_get_key_count(t)):
					var kt: float = src_anim.track_get_key_time(t, k)
					var v_val: Vector3 = src_anim.track_get_key_value(t, k) as Vector3
					anim.position_track_insert_key(nt, kt, dst_r + (q_cp * ((v_val - src_r) * p_scale)))
		out_lib.add_animation(cname, anim)
	_anim_player.add_animation_library("ual", out_lib)
	tmp.free()


func _setup_character_animations() -> void:
	if Engine.is_editor_hint() or _anim_player == null:
		return
	_attach_shared_ual_to_bima()
	var anim_list: PackedStringArray = _anim_player.get_animation_list()
	if anim_list.is_empty():
		return

	var first_valid: StringName = &""
	for raw_name: String in anim_list:
		var aname: StringName = StringName(raw_name)
		var lower: String = raw_name.to_lower()
		var anim: Animation = _anim_player.get_animation(aname)
		if anim != null and not lower.contains("reset"):
			anim.loop_mode = Animation.LOOP_LINEAR
			if first_valid == &"":
				first_valid = aname
		if lower.contains("idle") or lower.contains("stand") or lower.contains("mixamo"):
			_idle_anim_name = aname
		elif lower.contains("walk"):
			_walk_anim_name = aname
		elif lower.contains("run") or lower.contains("sprint"):
			_run_anim_name = aname

	if _anim_player.has_animation(&"mixamo_com"):
		_idle_anim_name = &"mixamo_com"
	elif _anim_player.has_animation(&"ual/Idle"):
		_idle_anim_name = &"ual/Idle"
	if _anim_player.has_animation(&"ual/Walk"):
		_walk_anim_name = &"ual/Walk"
	if _anim_player.has_animation(&"ual/Sprint"):
		_run_anim_name = &"ual/Sprint"
	if _anim_player.has_animation(&"ual/Crouch_Idle"):
		_crouch_idle_anim_name = &"ual/Crouch_Idle"
	if _anim_player.has_animation(&"ual/Crouch_Fwd"):
		_crouch_walk_anim_name = &"ual/Crouch_Fwd"
	if _anim_player.has_animation(&"ual/Jump_Start"):
		_jump_start_anim_name = &"ual/Jump_Start"
	if _anim_player.has_animation(&"ual/Jump"):
		_jump_loop_anim_name = &"ual/Jump"
	if _anim_player.has_animation(&"ual/Jump_Land"):
		_jump_land_anim_name = &"ual/Jump_Land"

	if _idle_anim_name == &"":
		_idle_anim_name = first_valid
	if _idle_anim_name != &"":
		_anim_player.play(_idle_anim_name)
		_current_anim_name = _idle_anim_name


func _update_locomotion_clip(is_moving: bool, is_sprinting: bool) -> void:
	if _anim_player == null or _action_anim_timer > 0.0:
		return
	var desired: StringName = _idle_anim_name
	var speed_scale: float = 1.0
	if _is_airborne and _jump_loop_anim_name != &"":
		desired = _jump_loop_anim_name
	elif _is_crouching:
		if is_moving and _crouch_walk_anim_name != &"":
			desired = _crouch_walk_anim_name
		elif _crouch_idle_anim_name != &"":
			desired = _crouch_idle_anim_name
	elif is_moving:
		if is_sprinting and _run_anim_name != &"":
			desired = _run_anim_name
		elif _walk_anim_name != &"":
			desired = _walk_anim_name
			speed_scale = 1.35 if is_sprinting else 1.0
		elif _run_anim_name != &"":
			desired = _run_anim_name
			speed_scale = 1.0 if is_sprinting else 0.72

	if desired != &"" and desired != _current_anim_name and _anim_player.has_animation(desired):
		_anim_player.play(desired, 0.2)
		_current_anim_name = desired
	_anim_player.speed_scale = speed_scale


func _compute_skeleton_relative_scale() -> Vector3:
	if _skeleton == null:
		return Vector3.ONE
	var stop_node: Node = _character_root.get_parent() if _character_root != null else null
	var acc_scale: Vector3 = Vector3.ONE
	var cur: Node = _skeleton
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


func _build_hand_attachments() -> void:
	var skel_scale: Vector3 = _compute_skeleton_relative_scale()
	var inv_scale: Vector3 = Vector3(1.0 / skel_scale.x, 1.0 / skel_scale.y, 1.0 / skel_scale.z)

	# 1. Attachment Tangan Kanan (Senter + Kapak)
	if _skeleton != null and not detected_right_hand_bone.is_empty():
		var r_att: BoneAttachment3D = BoneAttachment3D.new()
		r_att.name = "RightHandAttachment"
		r_att.bone_name = detected_right_hand_bone
		_skeleton.add_child(r_att)
		_right_hand_attachment = r_att

		_right_hand_anchor = Node3D.new()
		_right_hand_anchor.name = "RightHandAnchor"
		_right_hand_anchor.scale = inv_scale
		_right_hand_attachment.add_child(_right_hand_anchor)
	else:
		# Fallback aman agar game tidak error null jika skeleton tidak tersedia
		_right_hand_attachment = Node3D.new()
		_right_hand_attachment.name = "RightHandFallback"
		_right_hand_attachment.position = Vector3(0.24, 1.42, -0.42)
		add_child(_right_hand_attachment)
		_right_hand_anchor = _right_hand_attachment

	# 2. Attachment Tangan Kiri (HP)
	if _skeleton != null and not detected_left_hand_bone.is_empty():
		var l_att: BoneAttachment3D = BoneAttachment3D.new()
		l_att.name = "LeftHandAttachment"
		l_att.bone_name = detected_left_hand_bone
		_skeleton.add_child(l_att)
		_left_hand_attachment = l_att

		_left_hand_anchor = Node3D.new()
		_left_hand_anchor.name = "LeftHandAnchor"
		_left_hand_anchor.scale = inv_scale
		_left_hand_attachment.add_child(_left_hand_anchor)
	else:
		_left_hand_attachment = Node3D.new()
		_left_hand_attachment.name = "LeftHandFallback"
		_left_hand_attachment.position = Vector3(-0.24, 1.44, -0.36)
		add_child(_left_hand_attachment)
		_left_hand_anchor = _left_hand_attachment

	# 3. Socket & Model Senter
	_flashlight_socket = Marker3D.new()
	_flashlight_socket.name = "FlashlightSocket"
	_right_hand_anchor.add_child(_flashlight_socket)
	_flashlight_model = _attach_equipment_glb(
		_flashlight_socket,
		FLASHLIGHT_PATH,
		"FlashlightModel",
		Vector3(0.0, 0.0, -11.078),
		false
	)
	if _flashlight_model != null:
		_flashlight_muzzle = Marker3D.new()
		_flashlight_muzzle.name = "FlashlightMuzzle"
		_flashlight_muzzle.position = Vector3(0.0, 0.0, 62.0)
		_flashlight_model.add_child(_flashlight_muzzle)
		# Diegetic 3D battery indicator LED on flashlight housing
		_flashlight_led_mesh = MeshInstance3D.new()
		_flashlight_led_mesh.name = "FlashlightBatteryLED"
		var led_sphere: SphereMesh = SphereMesh.new()
		led_sphere.radius = 2.1
		led_sphere.height = 4.2
		led_sphere.radial_segments = 8
		led_sphere.rings = 4
		_flashlight_led_mesh.mesh = led_sphere
		_flashlight_led_mesh.position = Vector3(0.0, 7.2, -10.0)
		_flashlight_led_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_flashlight_led_mat = StandardMaterial3D.new()
		_flashlight_led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flashlight_led_mat.albedo_color = Color(0.22, 0.95, 0.42)
		_flashlight_led_mesh.material_override = _flashlight_led_mat
		_flashlight_model.add_child(_flashlight_led_mesh)

	# 4. Socket & Model Kapak
	_axe_socket = Marker3D.new()
	_axe_socket.name = "AxeSocket"
	_right_hand_anchor.add_child(_axe_socket)
	_axe_model = _attach_equipment_glb(
		_axe_socket,
		AXE_PATH,
		"AxeModel",
		axe_model_offset,
		false
	)

	# 4a. Socket & Model Golok Pembalak (rigging sejajar gagang & sisi tajam kapak)
	_golok_socket = Marker3D.new()
	_golok_socket.name = "GolokSocket"
	_right_hand_anchor.add_child(_golok_socket)
	_golok_pivot = Node3D.new()
	_golok_pivot.name = "GolokPivot"
	_golok_pivot.rotation_degrees = golok_pivot_rot_deg
	_golok_socket.add_child(_golok_pivot)
	_golok_model = _attach_equipment_glb(
		_golok_pivot,
		GOLOK_PATH,
		"GolokModel",
		golok_model_offset,
		false
	)

	# 4b. Socket & Model Kayu Sakti (rahasia ujung Jurang Akar)
	_kayu_sakti_socket = Marker3D.new()
	_kayu_sakti_socket.name = "KayuSaktiSocket"
	_right_hand_anchor.add_child(_kayu_sakti_socket)
	_kayu_sakti_model = _attach_equipment_glb(
		_kayu_sakti_socket,
		KAYU_SAKTI_PATH,
		"KayuSaktiModel",
		kayu_sakti_model_offset,
		false
	)

	# 4c. Socket & Model Belati Karat (rahasia tenggelam di ujung danau Rawa Kabut)
	_belati_karat_socket = Marker3D.new()
	_belati_karat_socket.name = "BelatiKaratSocket"
	_right_hand_anchor.add_child(_belati_karat_socket)
	_belati_karat_model = _attach_equipment_glb(
		_belati_karat_socket,
		BELATI_KARAT_PATH,
		"BelatiKaratModel",
		belati_karat_model_offset,
		false
	)

	# 4b. Socket & Model Pistol Dinas Polhut 1996 (HK USP, khusus Bab 7)
	# GLB HK USP punya Armature berskala ~85.5x dengan grip di (-185, 14, 0) & laras menghadap +X.
	# HandgunPivot memutar -90 deg Y agar laras sejajar +Z (identik dengan senter) dan grip tepat di telapak tangan.
	_handgun_socket = Marker3D.new()
	_handgun_socket.name = "HandgunSocket"
	_right_hand_anchor.add_child(_handgun_socket)
	var hg_pivot: Node3D = Node3D.new()
	hg_pivot.name = "HandgunPivot"
	hg_pivot.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	_handgun_socket.add_child(hg_pivot)
	_handgun_model = _attach_equipment_glb(
		hg_pivot,
		HANDGUN_PATH,
		"HandgunModel",
		Vector3(178.0, 4.0, 0.0),
		false
	)
	_handgun_muzzle_light = OmniLight3D.new()
	_handgun_muzzle_light.name = "HandgunMuzzleLight"
	_handgun_muzzle_light.light_color = Color(1.0, 0.78, 0.38)
	_handgun_muzzle_light.light_energy = 0.0
	_handgun_muzzle_light.omni_range = 7.5
	_handgun_muzzle_light.shadow_enabled = false
	_handgun_muzzle_light.position = Vector3(0.0, 59.0, 145.0)
	_handgun_socket.add_child(_handgun_muzzle_light)

	# 5. Socket & Model HP
	_phone_socket = Marker3D.new()
	_phone_socket.name = "PhoneSocket"
	_left_hand_anchor.add_child(_phone_socket)
	_phone_model = _attach_equipment_glb(
		_phone_socket,
		PHONE_PATH,
		"HandphoneModel",
		Vector3(-0.0001, 0.0, -0.0042),
		true
	)

	# 6. Ransel Polhut di punggung Bima (terpasang di Spine2 Layer 2, aktif sebelum ditaruh di kamar Hari 1)
	if not Engine.is_editor_hint() and _character_root != null:
		_worn_backpack_model = WorldBuilder.attach_backpack_to_character(_character_root, true)
		if _worn_backpack_model != null and is_instance_valid(_worn_backpack_model):
			_worn_backpack_model.visible = _backpack_worn


func set_backpack_worn(worn: bool) -> void:
	_backpack_worn = worn
	if _worn_backpack_model != null and is_instance_valid(_worn_backpack_model):
		_worn_backpack_model.visible = worn


func _attach_equipment_glb(
	socket: Node3D,
	glb_path: String,
	node_name: String,
	center_offset: Vector3,
	is_phone: bool
) -> Node3D:
	if not ResourceLoader.exists(glb_path):
		return null
	var ps: PackedScene = ResourceLoader.load(glb_path) as PackedScene
	if ps == null:
		return null
	var inst: Node = ps.instantiate()
	if not (inst is Node3D):
		inst.queue_free()
		return null
	var model_n: Node3D = inst as Node3D
	model_n.name = node_name
	model_n.position = center_offset
	_configure_equipment_meshes(model_n, is_phone)
	socket.add_child(model_n)
	return model_n


func _configure_equipment_meshes(node: Node, is_phone: bool) -> void:
	if node is Light3D or node is Camera3D:
		node.queue_free()
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		# Visual Layer 2: bebas overexposure sorot senter & tidak menghalangi cahaya SpotLight3D
		mi.layers = 2
		mi.extra_cull_margin = 4.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if is_phone and mi.mesh != null:
			for s_idx: int in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s_idx)
				if mat is BaseMaterial3D:
					var dup: BaseMaterial3D = (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					if dup.albedo_color.get_luminance() > 0.35:
						dup.albedo_color = Color(0.05, 0.08, 0.11, 1.0)
						dup.roughness = 0.18
						dup.metallic = 0.15
					mi.set_surface_override_material(s_idx, dup)
	for ch: Node in node.get_children():
		_configure_equipment_meshes(ch, is_phone)


func _apply_right_socket_visibility(eq: RightEquip) -> void:
	if _flashlight_socket != null:
		_flashlight_socket.visible = (eq == RightEquip.FLASHLIGHT)
	if _axe_socket != null:
		_axe_socket.visible = (eq == RightEquip.AXE)
	if _golok_socket != null:
		_golok_socket.visible = (eq == RightEquip.GOLOK)
	if _kayu_sakti_socket != null:
		_kayu_sakti_socket.visible = (eq == RightEquip.KAYU_SAKTI)
	if _belati_karat_socket != null:
		_belati_karat_socket.visible = (eq == RightEquip.BELATI_KARAT)
	if _handgun_socket != null:
		_handgun_socket.visible = (eq == RightEquip.HANDGUN)


func _apply_left_socket_visibility(visible_flag: bool) -> void:
	if _phone_socket != null:
		_phone_socket.visible = visible_flag


func trigger_handgun_recoil() -> void:
	_handgun_recoil_t = 1.0
	if _handgun_muzzle_light != null and is_instance_valid(_handgun_muzzle_light):
		_handgun_muzzle_light.light_energy = 4.6
		var tw: Tween = create_tween()
		tw.tween_property(_handgun_muzzle_light, "light_energy", 0.0, 0.085)


func _ease_out_back(t: float) -> float:
	var c1: float = 1.35
	var c3: float = c1 + 1.0
	var x: float = clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x


func _ease_in_cubic(t: float) -> float:
	var x: float = clampf(t, 0.0, 1.0)
	return x * x * x


func _apply_procedural_skeleton_pose(delta: float) -> void:
	# 1. Hitung progress raise/lower equipment tangan kanan
	var raise_factor: float = 1.0 if active_right_equip != RightEquip.NONE else 0.0
	if _swap_phase == SwapPhase.LOWERING:
		_swap_t += delta / 0.16
		raise_factor = 1.0 - _ease_in_cubic(_swap_t)
		if _swap_t >= 1.0:
			active_right_equip = _target_right_equip
			_apply_right_socket_visibility(active_right_equip)
			if active_right_equip == RightEquip.NONE:
				_swap_phase = SwapPhase.IDLE
				raise_factor = 0.0
				_was_right_equipped = false
				_reset_right_hand_bones(true)
			else:
				_swap_phase = SwapPhase.RAISING
				_swap_t = 0.0
				raise_factor = 0.0
	elif _swap_phase == SwapPhase.RAISING:
		_swap_t += delta / 0.24
		raise_factor = _ease_out_back(_swap_t)
		if _swap_t >= 1.0:
			_swap_phase = SwapPhase.IDLE
			raise_factor = 1.0

	# 2. Hitung progress angkat HP di tangan kiri
	var phone_target: float = 1.0 if _phone_open else 0.0
	_phone_blend = move_toward(_phone_blend, phone_target, delta * 5.2)
	var phone_weight: float = clampf(_ease_out_back(_phone_blend) if _phone_open else (1.0 - _ease_in_cubic(1.0 - _phone_blend)), 0.0, 1.08)
	_apply_left_socket_visibility(_phone_blend > 0.02 or _phone_open)

	# Saat membuka HP, turunkan kapak sepenuhnya atau turunkan sebagian senter agar tidak bertabrakan dengan UI HP 2D
	var phone_right_suppress: float = 0.55 if active_right_equip == RightEquip.FLASHLIGHT else 1.0
	var right_weight: float = clampf(raise_factor * (1.0 - clampf(_phone_blend, 0.0, 1.0) * phone_right_suppress), 0.0, 1.15)
	if active_right_equip == RightEquip.NONE and _swap_phase == SwapPhase.IDLE:
		right_weight = 0.0

	if _skeleton == null:
		return

	# 3. Swing kapak / interaksi
	var swing_arm_deg: Vector3 = Vector3.ZERO
	var swing_forearm_deg: Vector3 = Vector3.ZERO
	var swing_hand_deg: Vector3 = Vector3.ZERO
	if _swing_timer > 0.0:
		_swing_timer = maxf(0.0, _swing_timer - delta)
		var p: float = 1.0 - (_swing_timer / maxf(0.01, _swing_duration))
		if _swing_is_axe:
			if p < 0.28:
				var k: float = p / 0.28
				swing_arm_deg = Vector3(-16.0 * k, -10.0 * k, -18.0 * k)
				swing_forearm_deg = Vector3(-12.0 * k, 8.0 * k, -10.0 * k)
				swing_hand_deg = Vector3(8.0 * k, 0.0, -8.0 * k)
			elif p < 0.62:
				var k: float = (p - 0.28) / 0.34
				swing_arm_deg = Vector3(lerpf(-16.0, 32.0, k), lerpf(-10.0, 18.0, k), lerpf(-18.0, 22.0, k))
				swing_forearm_deg = Vector3(lerpf(-12.0, 14.0, k), lerpf(8.0, -24.0, k), lerpf(-10.0, 16.0, k))
				swing_hand_deg = Vector3(lerpf(8.0, -18.0, k), 0.0, lerpf(-8.0, 12.0, k))
			else:
				var k: float = (p - 0.62) / 0.38
				swing_arm_deg = Vector3(lerpf(32.0, 0.0, k), lerpf(18.0, 0.0, k), lerpf(22.0, 0.0, k))
				swing_forearm_deg = Vector3(lerpf(14.0, 0.0, k), lerpf(-24.0, 0.0, k), lerpf(16.0, 0.0, k))
				swing_hand_deg = Vector3(lerpf(-18.0, 0.0, k), 0.0, lerpf(12.0, 0.0, k))
		else:
			var kick: float = sin(p * PI)
			swing_arm_deg = Vector3(10.0 * kick, 0.0, -10.0 * kick)
			swing_forearm_deg = Vector3(6.0 * kick, 0.0, -8.0 * kick)

	# 4. Procedural bobbing, sway, dan kamera pitch-follow untuk tangan kanan
	var bob_x: float = cos(_bob_time * 0.5) * (2.6 if _is_sprinting else 1.4) if _is_moving else sin(_idle_time * 1.35) * 0.45
	var bob_y: float = absf(sin(_bob_time * 0.5)) * (-2.4 if _is_sprinting else -1.2) if _is_moving else cos(_idle_time * 1.85) * 0.55
	var pitch_follow_deg: float = clampf(rad_to_deg(_look_pitch) * 0.68, -48.0, 48.0)
	var sway_yaw_deg: float = clampf(rad_to_deg(_sway_lag.x) * 1.8, -1.5, 1.5)
	var sway_pitch_deg: float = clampf(rad_to_deg(_sway_lag.y) * 1.5, -1.2, 1.2)

	if right_weight > 0.005:
		_was_right_equipped = true
		var is_axe: bool = (active_right_equip == RightEquip.AXE or active_right_equip == RightEquip.GOLOK or active_right_equip == RightEquip.KAYU_SAKTI or active_right_equip == RightEquip.BELATI_KARAT)
		var is_handgun: bool = (active_right_equip == RightEquip.HANDGUN)
		var use_firm_grip: bool = is_axe or is_handgun
		var sh_deg: Vector3 = Vector3(0.0, 0.0, 1.0) if use_firm_grip else Vector3.ZERO
		var arm_deg: Vector3 = Vector3(43.0, 9.0, -44.0) if use_firm_grip else Vector3(42.0, 2.0, -58.0)
		var forearm_deg: Vector3 = Vector3(28.0, 35.0, -29.0) if use_firm_grip else Vector3(14.0, 46.0, -24.0)
		var hand_deg: Vector3 = Vector3(2.0, -1.0, 1.0) if use_firm_grip else Vector3(2.0, 4.0, 42.0)

		if is_axe:
			arm_deg += Vector3(-pitch_follow_deg * 0.65 + bob_y - sway_pitch_deg * 0.6, sway_yaw_deg * 0.6, -pitch_follow_deg * 0.45 + bob_x)
			forearm_deg += Vector3(-pitch_follow_deg * 0.25 + bob_y * 0.5, -sway_yaw_deg * 0.25, 0.0)
			if active_right_equip == RightEquip.GOLOK or active_right_equip == RightEquip.KAYU_SAKTI or active_right_equip == RightEquip.BELATI_KARAT:
				# Miringkan golok sedikit ke kiri & merunduk agar ujung bilah aman di dalam layar saat berjalan
				var walk_dip: float = 1.0 if _is_moving else 0.0
				arm_deg += Vector3(6.5 + 3.5 * walk_dip, 4.5, 5.5 + 2.0 * walk_dip)
				forearm_deg += Vector3(4.5 + 2.0 * walk_dip, -5.5, 5.5)
				hand_deg += Vector3(-6.0 - 2.5 * walk_dip, 0.0, 9.0 + 3.0 * walk_dip)
		else:
			# Senter tetap steady saat berjalan/berlari: hanya breathing mikro + kompensasi bob kamera
			var breath_x: float = sin(_idle_time * 1.45) * 0.22
			var breath_z: float = cos(_idle_time * 1.10) * 0.12
			var bob_comp_deg: float = clampf(-_head_bob_y * 420.0 * flashlight_steady_compensation, -14.0, 14.0)
			arm_deg += Vector3(-pitch_follow_deg * 0.65 + breath_x - sway_pitch_deg * 0.35 + bob_comp_deg, sway_yaw_deg * 0.35, -pitch_follow_deg * 0.45 + breath_z)
			forearm_deg += Vector3(-pitch_follow_deg * 0.25 + breath_x * 0.4, -sway_yaw_deg * 0.2, 0.0)
		if _handgun_recoil_t > 0.001:
			_handgun_recoil_t = maxf(0.0, _handgun_recoil_t - get_process_delta_time() * 5.2)
			var rk: float = sin(_handgun_recoil_t * PI * 0.5)
			# Hentakan recoil vertikal ke atas (muzzle climb murni +Y, bukan belok kiri) + kick mundur ke telapak
			arm_deg += Vector3(-9.0 * rk, 0.0, -6.0 * rk)
			forearm_deg += Vector3(-6.0 * rk, 0.0, 0.0)
			hand_deg += Vector3(0.0, 0.0, -14.0 * rk)
			if _handgun_socket != null:
				_handgun_socket.position = handgun_offset_pos + Vector3(0.0, -0.022 * rk, 0.0)
		elif _handgun_socket != null and _handgun_socket.position != handgun_offset_pos:
			_handgun_socket.position = handgun_offset_pos
		arm_deg += swing_arm_deg
		forearm_deg += swing_forearm_deg
		hand_deg += swing_hand_deg

		var w_r: float = clampf(right_weight, 0.0, 1.0)
		_blend_bone_rest_euler(_right_shoulder_idx, sh_deg, w_r)
		_blend_bone_rest_euler(_right_arm_idx, arm_deg, w_r)
		_blend_bone_rest_euler(_right_forearm_idx, forearm_deg, w_r)
		_blend_bone_rest_euler(_right_hand_idx, hand_deg, w_r)

		# Kepalan jari kanan: kapak & pistol sama-sama mengepal penuh rapat di gagang, senter di celah ibu jari & telunjuk
		if use_firm_grip:
			_apply_finger_curl(_right_finger_idxs, 58.0, w_r)
		else:
			_apply_right_flashlight_finger_pose(w_r)

	else:
		if _was_right_equipped:
			_was_right_equipped = false
			_reset_right_hand_bones(true)
		else:
			_reset_right_hand_bones(false)

	# 5. Pose lengan kiri mengangkat HP saat dibuka
	if phone_weight > 0.005:
		_was_left_equipped = true
		var w_l: float = clampf(phone_weight, 0.0, 1.0)
		var breathe_deg: float = sin(_idle_time * 1.6) * 0.55 + (sin(_bob_time * 0.5) * 0.85 if _is_moving else 0.0)
		_blend_bone_rest_euler(_left_shoulder_idx, Vector3.ZERO, w_l)
		_blend_bone_rest_euler(_left_arm_idx, Vector3(64.0 + breathe_deg - sway_pitch_deg * 0.4, -2.0 + sway_yaw_deg * 0.4, 46.0), w_l)
		_blend_bone_rest_euler(_left_forearm_idx, Vector3(48.0, -83.0, 28.0), w_l)
		_blend_bone_rest_euler(_left_hand_idx, Vector3(26.0, 0.0, 1.0), w_l)
		_apply_left_phone_finger_pose(w_l)

	else:
		if _was_left_equipped:
			_was_left_equipped = false
			_reset_left_hand_bones(true)
		else:
			_reset_left_hand_bones(false)

	# 6. Procedural walk stride ringan pada kaki jika GLB hanya punya animasi Idle (mixamo.com)
	if _walk_anim_name == &"" and _run_anim_name == &"" and _move_blend > 0.01:
		var stride_amp: float = lerpf(16.0, 26.0, _sprint_blend) * _move_blend
		var phase: float = sin(_walk_cycle_time)
		var knee_l: float = maxf(0.0, -sin(_walk_cycle_time)) * lerpf(22.0, 38.0, _sprint_blend) * _move_blend
		var knee_r: float = maxf(0.0, sin(_walk_cycle_time)) * lerpf(22.0, 38.0, _sprint_blend) * _move_blend
		_add_bone_pose_euler(_left_upleg_idx, Vector3(phase * stride_amp, 0.0, 0.0), _move_blend)
		_add_bone_pose_euler(_right_upleg_idx, Vector3(-phase * stride_amp, 0.0, 0.0), _move_blend)
		_add_bone_pose_euler(_left_leg_idx, Vector3(knee_l, 0.0, 0.0), _move_blend)
		_add_bone_pose_euler(_right_leg_idx, Vector3(knee_r, 0.0, 0.0), _move_blend)


func _blend_bone_rest_euler(bone_idx: int, delta_deg: Vector3, weight: float) -> void:
	if _skeleton == null or bone_idx < 0 or weight <= 0.001:
		return
	var rest_rot: Quaternion = _skeleton.get_bone_rest(bone_idx).basis.get_rotation_quaternion()
	var anim_rot: Quaternion = _skeleton.get_bone_pose_rotation(bone_idx)
	var delta_rad: Vector3 = Vector3(deg_to_rad(delta_deg.x), deg_to_rad(delta_deg.y), deg_to_rad(delta_deg.z))
	var target_rot: Quaternion = (rest_rot * Quaternion.from_euler(delta_rad)).normalized()
	_skeleton.set_bone_pose_rotation(bone_idx, anim_rot.slerp(target_rot, clampf(weight, 0.0, 1.0)))


func _add_bone_pose_euler(bone_idx: int, delta_deg: Vector3, weight: float) -> void:
	if _skeleton == null or bone_idx < 0 or weight <= 0.001:
		return
	var anim_rot: Quaternion = _skeleton.get_bone_pose_rotation(bone_idx)
	var delta_rad: Vector3 = Vector3(deg_to_rad(delta_deg.x), deg_to_rad(delta_deg.y), deg_to_rad(delta_deg.z))
	var target_rot: Quaternion = (anim_rot * Quaternion.from_euler(delta_rad)).normalized()
	_skeleton.set_bone_pose_rotation(bone_idx, anim_rot.slerp(target_rot, clampf(weight, 0.0, 1.0)))


func _apply_finger_curl(finger_idxs: Array[int], curl_deg: float, weight: float) -> void:
	if _skeleton == null or weight <= 0.001:
		return
	for idx: int in finger_idxs:
		var bnorm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		var amount: float = curl_deg * 0.45 if bnorm.contains("thumb") else curl_deg
		_blend_bone_rest_euler(idx, Vector3(amount, 0.0, 0.0), weight)


func _apply_right_handgun_finger_pose(weight: float) -> void:
	if _skeleton == null or weight <= 0.001:
		return
	for idx: int in _right_finger_idxs:
		var bnorm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		var rot_deg: Vector3 = Vector3.ZERO
		if bnorm.contains("thumb1"):
			rot_deg = Vector3(-8.0, -12.0, -10.0)
		elif bnorm.contains("thumb2"):
			rot_deg = Vector3(6.0, -6.0, 0.0)
		elif bnorm.contains("thumb3"):
			rot_deg = Vector3(4.0, 0.0, 0.0)
		elif bnorm.contains("index1"):
			rot_deg = Vector3(18.0, 0.0, 4.0)
		elif bnorm.contains("index2"):
			rot_deg = Vector3(26.0, 0.0, 0.0)
		elif bnorm.contains("index3"):
			rot_deg = Vector3(16.0, 0.0, 0.0)
		elif bnorm.contains("middle1"):
			rot_deg = Vector3(40.0, 0.0, 0.0)
		elif bnorm.contains("middle2"):
			rot_deg = Vector3(48.0, 0.0, 0.0)
		elif bnorm.contains("middle3"):
			rot_deg = Vector3(22.0, 0.0, 0.0)
		elif bnorm.contains("ring1"):
			rot_deg = Vector3(42.0, 0.0, 0.0)
		elif bnorm.contains("ring2"):
			rot_deg = Vector3(50.0, 0.0, 0.0)
		elif bnorm.contains("ring3"):
			rot_deg = Vector3(22.0, 0.0, 0.0)
		elif bnorm.contains("pinky1"):
			rot_deg = Vector3(44.0, 0.0, 0.0)
		elif bnorm.contains("pinky2"):
			rot_deg = Vector3(52.0, 0.0, 0.0)
		elif bnorm.contains("pinky3"):
			rot_deg = Vector3(24.0, 0.0, 0.0)
		_blend_bone_rest_euler(idx, rot_deg, weight)


func _apply_right_flashlight_finger_pose(weight: float) -> void:
	if _skeleton == null or weight <= 0.001:
		return
	for idx: int in _right_finger_idxs:
		var bnorm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		var rot_deg: Vector3 = Vector3.ZERO
		if bnorm.contains("thumb1"):
			rot_deg = Vector3(-4.0, -8.0, -8.0)
		elif bnorm.contains("thumb2"):
			rot_deg = Vector3(10.0, 0.0, -2.0)
		elif bnorm.contains("thumb3"):
			rot_deg = Vector3(12.0, 0.0, 0.0)
		elif bnorm.contains("index1"):
			rot_deg = Vector3(14.0, 0.0, 6.0)
		elif bnorm.contains("index2"):
			rot_deg = Vector3(20.0, 0.0, 0.0)
		elif bnorm.contains("index3"):
			rot_deg = Vector3(12.0, 0.0, 0.0)
		elif bnorm.contains("middle1"):
			rot_deg = Vector3(30.0, 0.0, 0.0)
		elif bnorm.contains("middle2"):
			rot_deg = Vector3(42.0, 0.0, 0.0)
		elif bnorm.contains("middle3"):
			rot_deg = Vector3(28.0, 0.0, 0.0)
		elif bnorm.contains("ring1"):
			rot_deg = Vector3(38.0, 0.0, 0.0)
		elif bnorm.contains("ring2"):
			rot_deg = Vector3(50.0, 0.0, 0.0)
		elif bnorm.contains("ring3"):
			rot_deg = Vector3(32.0, 0.0, 0.0)
		elif bnorm.contains("pinky1"):
			rot_deg = Vector3(42.0, 0.0, 0.0)
		elif bnorm.contains("pinky2"):
			rot_deg = Vector3(52.0, 0.0, 0.0)
		elif bnorm.contains("pinky3"):
			rot_deg = Vector3(34.0, 0.0, 0.0)
		_blend_bone_rest_euler(idx, rot_deg, weight)


func _apply_left_phone_finger_pose(weight: float) -> void:
	if _skeleton == null or weight <= 0.001:
		return
	for idx: int in _left_finger_idxs:
		var bnorm: String = _normalize_bone_key(_skeleton.get_bone_name(idx))
		var rot_deg: Vector3 = Vector3.ZERO
		if bnorm.contains("thumb1"):
			rot_deg = Vector3(-10.0, 0.0, -18.0)
		elif bnorm.contains("thumb2"):
			rot_deg = Vector3(2.0, 0.0, -6.0)
		elif bnorm.contains("thumb3"):
			rot_deg = Vector3(4.0, 0.0, 0.0)
		elif bnorm.contains("index1") or bnorm.contains("index2") or bnorm.contains("index3"):
			rot_deg = Vector3(2.0, 0.0, 0.0)
		elif bnorm.contains("middle1") or bnorm.contains("middle2") or bnorm.contains("middle3"):
			rot_deg = Vector3(2.0, 0.0, 0.0)
		elif bnorm.contains("ring1") or bnorm.contains("ring3"):
			rot_deg = Vector3(2.0, 0.0, 0.0)
		elif bnorm.contains("ring2"):
			rot_deg = Vector3(3.0, 0.0, 0.0)
		elif bnorm.contains("pinky1"):
			rot_deg = Vector3(3.0, 0.0, 4.0)
		elif bnorm.contains("pinky2"):
			rot_deg = Vector3(4.0, 0.0, 0.0)
		elif bnorm.contains("pinky3"):
			rot_deg = Vector3(3.0, 0.0, 0.0)
		_blend_bone_rest_euler(idx, rot_deg, weight)
