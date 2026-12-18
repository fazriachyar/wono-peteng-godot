class_name DoorInteractable
extends Interactable

@export var pivot_node_path: NodePath
@export var open_angle_deg: float = 92.0

var is_open: bool = false
var _tween: Tween = null


func _ready() -> void:
	super._ready()
	interact_radius = 3.5
	# Layer 1 (solid wall) + Layer 3 (interactable) saat tertutup; Layer 3 saja saat terbuka agar pemain bebas lewat!
	collision_layer = 5


func get_prompt() -> String:
	return "Tutup " + prompt_label if is_open else "Buka " + prompt_label


func get_interact_context() -> String:
	return "door_close" if is_open else "door_open"


func interact() -> void:
	var pivot: Node3D = get_node_or_null(pivot_node_path) as Node3D
	if pivot == null:
		return
	is_open = not is_open
	collision_layer = 4 if is_open else 5
	AudioManager.play_sfx("res://assets/audio/sfx/door_creak.ogg", -6.0, 0.08)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	var target_rad: float = deg_to_rad(open_angle_deg) if is_open else 0.0
	_tween.tween_property(pivot, "rotation:y", target_rad, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
