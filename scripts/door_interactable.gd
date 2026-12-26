class_name DoorInteractable
extends Interactable

@export var pivot_node_path: NodePath
@export var open_angle_deg: float = 92.0
@export var required_unlock_action: String = ""

var is_open: bool = false
var _tween: Tween = null


func _ready() -> void:
	super._ready()
	interact_radius = 3.2
	# Layer 1 (solid wall) + Layer 3 (interactable) saat tertutup; Layer 3 saja saat terbuka agar pemain bebas lewat!
	collision_layer = 5


func _is_locked() -> bool:
	if required_unlock_action == "ch5_archive_key":
		return not QuestManager.ch5_archive_key_found
	if required_unlock_action == "ch1_day5_office":
		return GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day < 5
	return false


func _is_player_sneaking() -> bool:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		return false
	var player_node: Node = scene_root.get_node_or_null("Player")
	return player_node is PlayerController and (player_node as PlayerController).is_sneaking


func get_prompt() -> String:
	if _is_locked():
		if required_unlock_action == "ch1_day5_office":
			return "%s (Tutup — Kunjungan Resmi Hari 5)" % prompt_label
		return "%s (Terkunci — Cari Kunci di Ruang Rapat)" % prompt_label
	if _is_player_sneaking():
		return "Tutup Pelan " + prompt_label if is_open else "Buka Pelan " + prompt_label
	return "Tutup " + prompt_label if is_open else "Buka " + prompt_label


func get_interact_context() -> String:
	if _is_locked():
		return "lock"
	return "door_close" if is_open else "door_open"


func _play_locked_rattle() -> void:
	var pivot: Node3D = get_node_or_null(pivot_node_path) as Node3D
	if pivot == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var base_y: float = pivot.rotation.y
	var dir_sign: float = 1.0 if open_angle_deg >= 0.0 else -1.0
	_tween = create_tween()
	_tween.tween_property(pivot, "rotation:y", base_y + deg_to_rad(2.6 * dir_sign), 0.055).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(pivot, "rotation:y", base_y - deg_to_rad(1.6 * dir_sign), 0.06).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(pivot, "rotation:y", base_y + deg_to_rad(1.1 * dir_sign), 0.055).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(pivot, "rotation:y", base_y, 0.06).set_trans(Tween.TRANS_SINE)


func set_door_state(open: bool, instant: bool = false, stealth_mode: bool = false) -> void:
	var pivot: Node3D = get_node_or_null(pivot_node_path) as Node3D
	if pivot == null:
		return
	is_open = open
	collision_layer = 4 if is_open else 5
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var target_rad: float = deg_to_rad(open_angle_deg) if is_open else 0.0
	if instant:
		pivot.rotation.y = target_rad
	else:
		_tween = create_tween()
		if stealth_mode:
			_tween.tween_property(pivot, "rotation:y", target_rad, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		elif is_open:
			_tween.tween_property(pivot, "rotation:y", target_rad, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			_tween.tween_property(pivot, "rotation:y", target_rad, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			_tween.tween_callback(func() -> void:
				AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -12.5, 0.06)
			)


func set_door_ajar(angle_deg: float, instant: bool = true) -> void:
	var pivot: Node3D = get_node_or_null(pivot_node_path) as Node3D
	if pivot == null:
		return
	is_open = true
	collision_layer = 4
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var target_rad: float = deg_to_rad(angle_deg)
	if instant:
		pivot.rotation.y = target_rad
	else:
		_tween = create_tween()
		_tween.tween_property(pivot, "rotation:y", target_rad, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func interact() -> void:
	if _is_locked():
		_play_locked_rattle()
		GameManager.trigger_haptic(24, 0.45)
		AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -4.0, 0.03)
		if required_unlock_action == "ch1_day5_office":
			GameManager.push_notification("Kantor Dinas Sedang Tutup", "Akses Kantor Dinas Kehutanan baru dibuka pada jadwal kunjungan resmi Hari ke-5.", 4.5)
		else:
			GameManager.push_notification("Ruang Arsip Terkunci", "Cari Kunci Ruang Arsip di Ruang Rapat Lama terlebih dahulu.", 4.5)
		return
	var sneaking: bool = _is_player_sneaking()
	var creak_db: float = -13.5 if sneaking else -6.0
	var creak_jitter: float = 0.04 if sneaking else 0.08
	AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", creak_db, creak_jitter)
	GameManager.trigger_haptic(12 if sneaking else 18, 0.25 if sneaking else 0.38)
	var loudness: float = 5.0 if sneaking else 24.0
	GameManager.emit_noise(global_position, loudness, "door")
	if is_open:
		AchievementManager.record_door_closed()
	set_door_state(not is_open, false, sneaking)
	if is_open and bool(get_meta("is_office_main_entrance", false)):
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day == 5:
			if not QuestManager.ch1_day5_office_visited and not QuestManager.ch1_day5_nita_greeted:
				QuestManager.ch1_day5_nita_greeted = true
				GameManager.cutscene_requested.emit("ch1_day5_office_arrival")
