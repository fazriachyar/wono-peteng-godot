class_name Interactable
extends StaticBody3D

@export var prompt_label: String = "Periksa"
@export var action_id: String = ""
@export var consumable_id: String = ""
@export var consumable_label: String = ""
@export var one_shot: bool = false
@export var disappear_on_use: bool = false
@export var interact_radius: float = 3.2

var used: bool = false


func _ready() -> void:
	# Layer 3 (bit 4) khusus untuk RayCast3D interaksi & proximity mobile
	collision_layer = 4
	collision_mask = 0
	add_to_group("interactables")


func can_interact() -> bool:
	if one_shot and used:
		return false
	return visible


func get_prompt() -> String:
	if action_id == "ch2_chop_tree":
		return "Tebas Pohon Tumbang (%d/3)" % QuestManager.ch2_tree_chops
	return prompt_label


func interact() -> void:
	if not can_interact():
		return

	if not consumable_id.is_empty():
		QuestManager.add_consumable(consumable_id, 1)
		AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -6.0)
		GameManager.push_notification("Item Hutan Diambil", "%s masuk ke tas." % consumable_label, 2.8)
		used = true
		if disappear_on_use:
			visible = false
			collision_layer = 0
			queue_free()
		return

	if not action_id.is_empty():
		var success: bool = QuestManager.handle_story_action(action_id)
		if success:
			if action_id == "ch2_chop_tree":
				if QuestManager.ch2_tree_chops >= 3:
					used = true
					visible = false
					collision_layer = 0
					queue_free()
				return
			if one_shot:
				used = true
			if disappear_on_use:
				visible = false
				collision_layer = 0
				queue_free()
