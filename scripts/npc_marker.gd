class_name NpcMarker
extends Node3D

@export var npc_id: String = ""
@export var base_height: float = 2.18
# Opsional: tampilkan '?' selama aksi dialog NPC ini masih tersedia di QuestManager (NPC sampingan/opsional)
@export var available_action_id: String = ""

var _label: Label3D
var _anim_time: float = 0.0


func _ready() -> void:
	_label = Label3D.new()
	_label.name = "QuestionMark"
	_label.text = "?"
	_label.font_size = 96
	_label.pixel_size = 0.0085
	_label.modulate = Color(1.0, 0.78, 0.22, 1.0)
	_label.outline_size = 22
	_label.outline_modulate = Color(0.05, 0.04, 0.02, 0.98)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = false
	_label.shaded = false
	_label.position = Vector3(0.0, base_height, 0.0)
	add_child(_label)

	if not QuestManager.quest_updated.is_connected(_sync_visibility):
		QuestManager.quest_updated.connect(_sync_visibility)
	_sync_visibility()


func _exit_tree() -> void:
	if QuestManager.quest_updated.is_connected(_sync_visibility):
		QuestManager.quest_updated.disconnect(_sync_visibility)


func set_available_action(action_id: String) -> void:
	available_action_id = action_id
	_sync_visibility()


func _sync_visibility() -> void:
	var obj: Dictionary = QuestManager.get_active_objective_data()
	var target_npc: String = str(obj.get("target_npc", ""))
	var is_target: bool = (not npc_id.is_empty() and target_npc == npc_id)
	var is_optional_talk: bool = (not available_action_id.is_empty() and QuestManager.is_action_available(available_action_id))
	visible = is_target or is_optional_talk
	set_process(visible)


func _process(delta: float) -> void:
	if not visible or _label == null:
		return
	_anim_time += delta
	_label.position.y = base_height + sin(_anim_time * 2.8) * 0.09
	var s: float = 1.0 + sin(_anim_time * 3.4) * 0.06
	_label.scale = Vector3.ONE * s
