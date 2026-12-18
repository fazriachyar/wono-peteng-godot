extends Control

# Dual-Mode HUD + Obsidian-Amber Main Menu + Working Smartphone Messenger UI + Field-Journal Quest Panel
# + 5-Slot Hotbar + Instant Multi-Touch Android Controls (Zero Blocking Containers)

signal cutscene_skip_requested()

var _player: PlayerController = null
var _cutscene_active: bool = false
var _cutscene_overlay: Control = null
var _cutscene_sub_label: Label = null
var _cutscene_chat_panel: PanelContainer = null
var _cutscene_chat_sender: Label = null
var _cutscene_chat_vbox: VBoxContainer = null
var _has_unread_intro_chat: bool = false
var _splash_overlay: Control = null
var _splash_logo: TextureRect = null
var _splash_title_lbl: Label = null
var _splash_sub_lbl: Label = null
var _splash_active: bool = false
var _splash_time: float = 0.0

# Multi-touch tracking (diproses di _unhandled_input agar TIDAK PERNAH bentrok dengan tombol HUD!)
var _joy_touch_index: int = -1
var _joy_center: Vector2 = Vector2.ZERO
var _joy_radius: float = 68.0
var _look_touch_index: int = -1
var _hud_buttons: Array[Control] = []

# UI Nodes
var _main_menu_panel: Control
var _continue_btn: Button
var _gameplay_hud: Control
var _touch_layer: Control
var _pause_panel: Control
var _ending_panel: Control
var _quest_panel: Control
var _phone_panel: Control

var _hp_bar: ProgressBar
var _stamina_bar: ProgressBar
var _hunger_bar: ProgressBar
var _clock_label: Label
var _objective_label: Label
var _quest_btn_label: Label
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _notif_panel: PanelContainer
var _notif_title: Label
var _notif_body: Label
var _notif_timer: float = 0.0

# 5-Slot Hotbar
var _hotbar_icons: Array[TextureRect] = []
var _hotbar_badges: Array[Label] = []
var _hotbar_item_ids: Array[String] = ["flashlight", "", "", "", ""]

# Quest & Phone content nodes
var _quest_list_vbox: VBoxContainer
var _journal_text: RichTextLabel
var _phone_messages_vbox: VBoxContainer
var _phone_clock_label: Label
var _phone_home_clock: Label
var _phone_home_sub: Label
var _phone_home_view: Control
var _phone_app_view: Control
var _phone_app_title: Label
var _phone_app_content: VBoxContainer
var _phone_active_app: String = "home"
var _phone_torch_status: Label
var _phone_call_status: Label

var _joy_base: Panel
var _joy_knob: Panel
var _interact_touch_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_build_gameplay_hud()
	_build_quest_panel()
	_build_phone_panel()
	_build_main_menu()
	_build_pause_panel()
	_build_ending_panel()
	_build_cutscene_overlay()
	_build_studio_splash()

	GameManager.state_changed.connect(_on_state_changed)
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.notification_pushed.connect(_on_notification)
	QuestManager.quest_updated.connect(_refresh_quest_ui)
	QuestManager.inventory_updated.connect(_refresh_inventory_ui)

	_on_state_changed(GameManager.state)
	_refresh_quest_ui()
	_refresh_inventory_ui()


func bind_player(p: PlayerController) -> void:
	_player = p
	_player.target_changed.connect(_on_target_changed)
	_player.phone_toggle_requested.connect(toggle_phone)
	_player.map_toggle_requested.connect(toggle_map_in_phone)
	_player.equipment_changed.connect(_refresh_inventory_ui)


func toggle_phone() -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	var will_open: bool = not _phone_panel.visible
	if will_open:
		_quest_panel.visible = false
		_reset_joystick()
		_joy_touch_index = -1
		_look_touch_index = -1
		if _has_unread_intro_chat:
			_has_unread_intro_chat = false
			_show_phone_screen("messages")
		else:
			_show_phone_screen("home")
		AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -14.0, 0.02)
	_phone_panel.visible = will_open
	if _player != null:
		_player.set_phone_open(will_open)


func toggle_map_in_phone() -> void:
	if GameManager.state != GameManager.GameState.PLAYING or _cutscene_active:
		return
	if _phone_panel.visible and _phone_active_app == "map":
		toggle_phone()
		return
	open_phone_to_app("map")


func open_phone_to_app(app_id: String) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or _cutscene_active:
		return
	_quest_panel.visible = false
	_reset_joystick()
	_joy_touch_index = -1
	_look_touch_index = -1
	_phone_panel.visible = true
	_show_phone_screen(app_id)
	AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -15.0, 0.02)
	if _player != null:
		_player.set_phone_open(true)


func toggle_quest_panel() -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	var will_open: bool = not _quest_panel.visible
	if will_open and _phone_panel.visible:
		_phone_panel.visible = false
		if _player != null:
			_player.set_phone_open(false)
	_quest_panel.visible = will_open
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if will_open else Input.MOUSE_MODE_CAPTURED)


func _process(delta: float) -> void:
	if _splash_active:
		_update_studio_splash(delta)
	if _notif_timer > 0.0:
		_notif_timer -= delta
		if _notif_timer <= 0.0:
			_notif_panel.visible = false
	if GameManager.state == GameManager.GameState.PLAYING and _hotbar_badges.size() > 0:
		_hotbar_badges[0].text = "ON" if GameManager.flashlight_on else "OFF"
		_hotbar_badges[0].add_theme_color_override("font_color", Color(1.0, 0.86, 0.35) if GameManager.flashlight_on else Color(0.75, 0.78, 0.80))


func _is_point_on_hud_button(pos: Vector2) -> bool:
	for btn: Control in _hud_buttons:
		if is_instance_valid(btn) and btn.is_visible_in_tree():
			if btn.get_global_rect().grow(10.0).has_point(pos):
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if _splash_active:
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventKey and (event as InputEventKey).pressed):
			_finish_studio_splash()
			get_viewport().set_input_as_handled()
		return
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	if event.is_action_pressed("toggle_quest"):
		toggle_quest_panel()
		get_viewport().set_input_as_handled()
		return

	if not GameManager.is_touch_mode() or _phone_panel.visible or _quest_panel.visible:
		return

	var view_w: float = get_viewport_rect().size.x
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			# Jangan pernah curi sentuhan yang mendarat di atas tombol HUD!
			if _is_point_on_hud_button(st.position):
				return
			var joy_rect: Rect2 = _joy_base.get_global_rect().grow(44.0)
			if _joy_touch_index == -1 and joy_rect.has_point(st.position):
				_joy_touch_index = st.index
				_joy_center = _joy_base.get_global_rect().get_center()
				_update_joystick(st.position)
				get_viewport().set_input_as_handled()
			elif _look_touch_index == -1 and st.position.x > view_w * 0.30:
				_look_touch_index = st.index
				get_viewport().set_input_as_handled()
		else:
			if st.index == _joy_touch_index:
				_joy_touch_index = -1
				_reset_joystick()
			elif st.index == _look_touch_index:
				_look_touch_index = -1
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if sd.index == _joy_touch_index:
			_update_joystick(sd.position)
			get_viewport().set_input_as_handled()
		elif sd.index == _look_touch_index and _player != null:
			_player.rotate_look(-sd.relative.x * 0.0052, -sd.relative.y * 0.0046)
			get_viewport().set_input_as_handled()


func _update_joystick(touch_pos: Vector2) -> void:
	var offset: Vector2 = (touch_pos - _joy_center).limit_length(_joy_radius)
	var knob_center: Vector2 = Vector2(_joy_base.size.x * 0.5, _joy_base.size.y * 0.5) + offset
	_joy_knob.position = knob_center - _joy_knob.size * 0.5
	if _player != null:
		var norm: Vector2 = offset / _joy_radius
		if norm.length() < 0.12:
			norm = Vector2.ZERO
		_player.set_virtual_move(norm)


func _reset_joystick() -> void:
	_joy_knob.position = (_joy_base.size - _joy_knob.size) * 0.5
	if _player != null:
		_player.set_virtual_move(Vector2.ZERO)


func _on_state_changed(new_state: GameManager.GameState) -> void:
	_main_menu_panel.visible = (new_state == GameManager.GameState.MAIN_MENU)
	_gameplay_hud.visible = (not _cutscene_active) and (new_state == GameManager.GameState.PLAYING or new_state == GameManager.GameState.PAUSED)
	_pause_panel.visible = (new_state == GameManager.GameState.PAUSED)
	_ending_panel.visible = (new_state == GameManager.GameState.ENDING)
	_touch_layer.visible = (new_state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()
	if new_state != GameManager.GameState.PLAYING:
		_quest_panel.visible = false
		_phone_panel.visible = false
		if _player != null:
			_player.set_phone_open(false)
		_reset_joystick()
		_joy_touch_index = -1
		_look_touch_index = -1
	_continue_btn.disabled = not GameManager.has_save_file()


func _on_stats_changed(hp: float, stam: float, hung: float, _batt: float) -> void:
	_hp_bar.value = hp
	_stamina_bar.value = stam
	_hunger_bar.value = hung


func _on_time_changed(_day: int, _hour: float) -> void:
	var clock_str: String = GameManager.get_formatted_clock()
	_clock_label.text = "%s  |  %s" % [clock_str, QuestManager.get_chapter_title()]
	if _phone_clock_label != null:
		var h_val: int = int(floorf(GameManager.hour_of_day)) % 24
		var m_val: int = int(floorf((GameManager.hour_of_day - floorf(GameManager.hour_of_day)) * 60.0)) % 60
		var hm: String = "%02d:%02d" % [h_val, m_val]
		_phone_clock_label.text = "%s   |   POLHUT-4G   |   BAT %d%%" % [hm, int(GameManager.flashlight_battery)]
		if _phone_home_clock != null:
			_phone_home_clock.text = hm
		if _phone_home_sub != null:
			_phone_home_sub.text = "Hari %d · %s" % [GameManager.current_day, QuestManager.get_chapter_title()]
		if _phone_panel.visible and _phone_active_app == "map":
			_populate_phone_app("map")


func _on_target_changed(target: Interactable) -> void:
	if target != null and is_instance_valid(target) and target.can_interact():
		_prompt_panel.visible = true
		var key_hint: String = "Ketuk" if GameManager.is_touch_mode() else "[E]"
		_prompt_label.text = "%s %s" % [key_hint, target.get_prompt()]
		_interact_touch_btn.modulate = Color(1.0, 0.92, 0.65, 0.98)
	else:
		_prompt_panel.visible = false
		_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.45)


func _on_notification(title: String, body: String, duration: float) -> void:
	_notif_title.text = title
	_notif_body.text = body
	_notif_panel.visible = true
	_notif_timer = duration


func _refresh_quest_ui() -> void:
	_clock_label.text = "%s  |  %s" % [GameManager.get_formatted_clock(), QuestManager.get_chapter_title()]
	_objective_label.text = "Objektif: " + QuestManager.get_active_objective()
	_quest_btn_label.text = "Quest " + QuestManager.get_completed_ratio()

	for child: Node in _quest_list_vbox.get_children():
		child.queue_free()

	for item: Dictionary in QuestManager.get_visible_quest_checklist():
		var done: bool = bool(item["done"])
		var is_active: bool = bool(item.get("active", false))
		if is_active:
			var active_box: PanelContainer = PanelContainer.new()
			active_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.12, 0.08, 0.04, 0.88), Color(0.96, 0.72, 0.28, 0.92), 8, 2))
			var active_lbl: Label = Label.new()
			active_lbl.text = "TUGAS AKTIF: " + str(item["text"])
			active_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.76))
			active_lbl.add_theme_font_size_override("font_size", 17)
			active_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			active_box.add_child(active_lbl)
			_quest_list_vbox.add_child(active_box)
		else:
			var lbl: Label = Label.new()
			lbl.text = "[v] " + str(item["text"])
			lbl.add_theme_color_override("font_color", Color(0.64, 0.92, 0.58))
			lbl.add_theme_font_size_override("font_size", 15)
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_quest_list_vbox.add_child(lbl)

	var log_lines: PackedStringArray = PackedStringArray()
	for entry: String in QuestManager.journal_entries:
		log_lines.append("- " + entry)
	_journal_text.text = "\n".join(log_lines)
	_refresh_phone_messages()


func _refresh_phone_messages() -> void:
	if _phone_messages_vbox == null or _phone_active_app != "messages":
		return
	for child: Node in _phone_messages_vbox.get_children():
		child.queue_free()

	var messages: Array[Dictionary] = [
		{"sender": "Pak Hendra (Kepala Sektor)", "text": "Bima, sudah turun dari bus di KM 14? Langsung seberangi jalan aspal dan jalan ke utara menuju Pos Sektor IV ya.", "mine": false},
		{"sender": "Pak Hendra (Kepala Sektor)", "text": "Pak Darma hilang kontak 3 hari terakhir. Masuk ke pos, cek Buku Log di meja arsip, lalu kabari saya lewat Radio HT. Hati-hati.", "mine": false},
	]
	if QuestManager.ch1_logbook_read:
		messages.append({"sender": "Bima", "text": "Sudah saya baca. Genset pos mati, saya cari bensin di gudang samping dulu.", "mine": true})
	if QuestManager.ch1_genset_running:
		messages.append({"sender": "Kantor Polhut Pusat", "text": "Bagus! Segera cek Radio HT dan ambil peti suplai logistik di pinggir jalan aspal dekat KM 14.", "mine": false})
	if QuestManager.ch1_radio_listened:
		messages.append({"sender": "Sinyal Darurat (Pak Darma)", "text": "...Bima... patok batas rusak... jangan masuk Hutan Larangan tanpa parang & baterai repeater...", "mine": false})
	if QuestManager.ch2_camp_note_read:
		messages.append({"sender": "Bima", "text": "Saya sudah di Hutan Larangan. Kamp pembalak kosong, mereka kabur ke selatan.", "mine": true})
	if QuestManager.ch2_final_log_found:
		messages.append({"sender": "PERINGATAN SISTEM", "text": "Sinyal terputus! Segera keluar menuju gerbang selatan Hutan Larangan!", "mine": false})

	for msg: Dictionary in messages:
		var bubble: PanelContainer = PanelContainer.new()
		var is_mine: bool = bool(msg["mine"])
		var bg: Color = Color(0.14, 0.32, 0.24, 0.95) if is_mine else Color(0.14, 0.16, 0.20, 0.95)
		bubble.add_theme_stylebox_override("panel", _make_box_style(bg, Color(1, 1, 1, 0.12), 12, 1))
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		bubble.add_child(vb)

		var sender_lbl: Label = Label.new()
		sender_lbl.text = str(msg["sender"])
		sender_lbl.add_theme_font_size_override("font_size", 12)
		sender_lbl.add_theme_color_override("font_color", Color(0.70, 0.92, 0.78) if is_mine else Color(0.92, 0.72, 0.36))
		vb.add_child(sender_lbl)

		var txt_lbl: Label = Label.new()
		txt_lbl.text = str(msg["text"])
		txt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		txt_lbl.add_theme_font_size_override("font_size", 14)
		txt_lbl.add_theme_color_override("font_color", Color(0.94, 0.95, 0.96))
		vb.add_child(txt_lbl)

		_phone_messages_vbox.add_child(bubble)


func _refresh_inventory_ui() -> void:
	if _hotbar_icons.size() < 5:
		return

	var icon_map: Dictionary = {
		"flashlight": "res://assets/textures/items/item_flashlight.png",
		"axe": "res://assets/textures/items/item_axe.png",
		"berry": "res://assets/textures/items/item_berry.png",
		"mushroom": "res://assets/textures/items/item_mushroom.png",
		"herb": "res://assets/textures/items/item_herb.png",
		"honey": "res://assets/textures/items/item_honey.png",
		"bamboo_water": "res://assets/textures/items/item_bamboo_water.png",
		"resin": "res://assets/textures/items/item_resin.png",
	}

	_hotbar_item_ids[0] = "flashlight"
	if ResourceLoader.exists(str(icon_map["flashlight"])):
		_hotbar_icons[0].texture = ResourceLoader.load(str(icon_map["flashlight"])) as Texture2D
	_hotbar_badges[0].text = "ON" if GameManager.flashlight_on else "OFF"

	var axe_unlocked: bool = (_player != null and _player.has_axe()) or QuestManager.ch1_supply_collected or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2
	if axe_unlocked:
		_hotbar_item_ids[1] = "axe"
		if ResourceLoader.exists(str(icon_map["axe"])):
			_hotbar_icons[1].texture = ResourceLoader.load(str(icon_map["axe"])) as Texture2D
		var axe_on: bool = (_player != null and _player.is_axe_equipped())
		_hotbar_badges[1].text = "AKTIF" if axe_on else "KAPAK"
		_hotbar_badges[1].add_theme_color_override("font_color", Color(1.0, 0.84, 0.36) if axe_on else Color(0.82, 0.84, 0.86))
	else:
		_hotbar_item_ids[1] = ""
		_hotbar_icons[1].texture = null
		_hotbar_badges[1].text = ""

	var owned: Array[String] = QuestManager.get_owned_consumable_list()
	for slot: int in range(2, 5):
		var owned_idx: int = slot - 2
		if owned_idx < owned.size():
			var item_id: String = owned[owned_idx]
			_hotbar_item_ids[slot] = item_id
			var tex_path: String = str(icon_map.get(item_id, ""))
			if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
				_hotbar_icons[slot].texture = ResourceLoader.load(tex_path) as Texture2D
			_hotbar_badges[slot].text = "x%d" % int(QuestManager.consumables.get(item_id, 0))
		else:
			_hotbar_item_ids[slot] = ""
			_hotbar_icons[slot].texture = null
			_hotbar_badges[slot].text = ""


func _on_hotbar_slot_pressed(slot_idx: int) -> void:
	if slot_idx == 0:
		if _player != null:
			_player.toggle_flashlight()
		return
	if slot_idx == 1:
		if _player != null:
			_player.toggle_axe()
		return
	var item_id: String = _hotbar_item_ids[slot_idx]
	if not item_id.is_empty():
		QuestManager.use_consumable_by_id(item_id)


# --- Builders UI ---

func _make_box_style(bg: Color, border: Color, radius: int = 10, border_w: int = 1) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _build_gameplay_hud() -> void:
	_gameplay_hud = Control.new()
	_gameplay_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gameplay_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_gameplay_hud)

	# 1. Top-Left Stats Panel (MOUSE_FILTER_IGNORE agar tidak pernah memblokir drag)
	var stats_panel: PanelContainer = PanelContainer.new()
	stats_panel.position = Vector2(18, 18)
	stats_panel.custom_minimum_size = Vector2(204, 96)
	stats_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.08, 0.62), Color(1, 1, 1, 0.22), 10))
	_gameplay_hud.add_child(stats_panel)

	var stats_vb: VBoxContainer = VBoxContainer.new()
	stats_vb.add_theme_constant_override("separation", 5)
	stats_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_panel.add_child(stats_vb)
	_hp_bar = _add_stat_bar(stats_vb, "Nyawa", Color(0.84, 0.22, 0.22))
	_stamina_bar = _add_stat_bar(stats_vb, "Napas", Color(0.24, 0.78, 0.56))
	_hunger_bar = _add_stat_bar(stats_vb, "Lapar", Color(0.90, 0.58, 0.18))

	# 2. Top-Center Clock & Objective Strip
	var top_center: VBoxContainer = VBoxContainer.new()
	top_center.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_center.offset_left = -260
	top_center.offset_right = 260
	top_center.offset_top = 16
	top_center.offset_bottom = 90
	top_center.alignment = BoxContainer.ALIGNMENT_CENTER
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(top_center)

	var clock_bg: PanelContainer = PanelContainer.new()
	clock_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_bg.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.08, 0.68), Color(0.82, 0.58, 0.28, 0.45), 14))
	top_center.add_child(clock_bg)
	_clock_label = Label.new()
	_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_clock_label.add_theme_font_size_override("font_size", 15)
	_clock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_bg.add_child(_clock_label)

	_objective_label = Label.new()
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.add_theme_font_size_override("font_size", 13)
	_objective_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_center.add_child(_objective_label)

	# 3. Top-Right White Translucent Buttons (HP + Pause di baris atas, Quest di bawah)
	var top_right: VBoxContainer = VBoxContainer.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.offset_left = -182
	top_right.offset_right = -18
	top_right.offset_top = 18
	top_right.offset_bottom = 204
	top_right.add_theme_constant_override("separation", 10)
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(top_right)

	var top_icons_row: HBoxContainer = HBoxContainer.new()
	top_icons_row.alignment = BoxContainer.ALIGNMENT_END
	top_icons_row.add_theme_constant_override("separation", 10)
	top_icons_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.add_child(top_icons_row)

	var phone_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_phone.png", Vector2(56, 56))
	phone_btn.pressed.connect(toggle_phone)
	top_icons_row.add_child(phone_btn)
	_hud_buttons.append(phone_btn)

	var pause_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_pause.png", Vector2(56, 56))
	pause_btn.pressed.connect(func() -> void: GameManager.set_paused(true))
	top_icons_row.add_child(pause_btn)
	_hud_buttons.append(pause_btn)

	var quest_btn: Button = _make_translucent_btn("res://assets/textures/ui/btn_quest.png", "Quest 0/8", Vector2(158, 44))
	quest_btn.pressed.connect(toggle_quest_panel)
	_quest_btn_label = quest_btn.get_node("HBox/BtnLabel") as Label
	top_right.add_child(quest_btn)
	_hud_buttons.append(quest_btn)

	var map_btn: Button = _make_translucent_btn("res://assets/textures/ui/btn_phone.png", "Peta GPS [M]", Vector2(158, 44))
	map_btn.pressed.connect(toggle_map_in_phone)
	top_right.add_child(map_btn)
	_hud_buttons.append(map_btn)

	# 4. Center Crosshair + Interact Prompt
	var dot: ColorRect = ColorRect.new()
	dot.color = Color(1, 1, 1, 0.78)
	dot.set_anchors_preset(Control.PRESET_CENTER)
	dot.offset_left = -3
	dot.offset_top = -3
	dot.offset_right = 3
	dot.offset_bottom = 3
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(dot)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.set_anchors_preset(Control.PRESET_CENTER)
	_prompt_panel.offset_left = -190
	_prompt_panel.offset_right = 190
	_prompt_panel.offset_top = 28
	_prompt_panel.offset_bottom = 68
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.08, 0.82), Color(0.92, 0.70, 0.32, 0.78), 10))
	_gameplay_hud.add_child(_prompt_panel)
	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 15)
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_child(_prompt_label)

	# 5. Notification Toast
	_notif_panel = PanelContainer.new()
	_notif_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_notif_panel.offset_left = -240
	_notif_panel.offset_right = 240
	_notif_panel.offset_top = 98
	_notif_panel.offset_bottom = 162
	_notif_panel.visible = false
	_notif_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notif_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.07, 0.06, 0.88), Color(0.86, 0.56, 0.22, 0.85), 10, 2))
	_gameplay_hud.add_child(_notif_panel)

	var notif_vb: VBoxContainer = VBoxContainer.new()
	notif_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notif_panel.add_child(notif_vb)
	_notif_title = Label.new()
	_notif_title.add_theme_font_size_override("font_size", 15)
	_notif_title.add_theme_color_override("font_color", Color(0.96, 0.74, 0.36))
	_notif_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notif_vb.add_child(_notif_title)
	_notif_body = Label.new()
	_notif_body.add_theme_font_size_override("font_size", 13)
	_notif_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notif_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notif_vb.add_child(_notif_body)

	# 6. Bottom-Center 5-Slot Hotbar (Container IGNORE, hanya slot Button yang menerima sentuhan!)
	var hotbar_bg: PanelContainer = PanelContainer.new()
	hotbar_bg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar_bg.offset_left = -202
	hotbar_bg.offset_right = 202
	hotbar_bg.offset_top = -88
	hotbar_bg.offset_bottom = -14
	hotbar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar_bg.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.06, 0.07, 0.72), Color(1, 1, 1, 0.28), 12, 1))
	_gameplay_hud.add_child(hotbar_bg)

	var hotbar_row: HBoxContainer = HBoxContainer.new()
	hotbar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar_row.add_theme_constant_override("separation", 8)
	hotbar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar_bg.add_child(hotbar_row)

	_hotbar_icons.clear()
	_hotbar_badges.clear()
	for slot_idx: int in range(5):
		var slot_btn: Button = Button.new()
		slot_btn.custom_minimum_size = Vector2(66, 60)
		var border_col: Color = Color(0.92, 0.72, 0.34, 0.85) if slot_idx == 0 else Color(1, 1, 1, 0.28)
		slot_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.14, 0.16, 0.18, 0.75), border_col, 8, 1))
		slot_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(0.28, 0.30, 0.32, 0.90), Color(1, 1, 1, 0.85), 8, 2))
		slot_btn.button_down.connect(_on_hotbar_slot_pressed.bind(slot_idx))
		hotbar_row.add_child(slot_btn)
		_hud_buttons.append(slot_btn)

		var num_lbl: Label = Label.new()
		num_lbl.text = str(slot_idx + 1)
		num_lbl.position = Vector2(5, 2)
		num_lbl.add_theme_font_size_override("font_size", 11)
		num_lbl.add_theme_color_override("font_color", Color(0.75, 0.78, 0.80, 0.8))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(num_lbl)

		var icon_tr: TextureRect = TextureRect.new()
		icon_tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon_tr.offset_left = 10
		icon_tr.offset_top = 8
		icon_tr.offset_right = -10
		icon_tr.offset_bottom = -14
		icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(icon_tr)
		_hotbar_icons.append(icon_tr)

		var badge_lbl: Label = Label.new()
		badge_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		badge_lbl.offset_top = -17
		badge_lbl.offset_bottom = -2
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(badge_lbl)
		_hotbar_badges.append(badge_lbl)

	# 7. Android Multi-Touch Layer (MOUSE_FILTER_IGNORE agar tidak pernah blokir tombol)
	_touch_layer = Control.new()
	_touch_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(_touch_layer)

	_joy_base = Panel.new()
	_joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_joy_base.offset_left = 34
	_joy_base.offset_top = -186
	_joy_base.offset_right = 190
	_joy_base.offset_bottom = -30
	_joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_base.add_theme_stylebox_override("panel", _make_box_style(Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.55), 78, 2))
	_touch_layer.add_child(_joy_base)

	_joy_knob = Panel.new()
	_joy_knob.size = Vector2(60, 60)
	_joy_knob.position = Vector2(48, 48)
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_knob.add_theme_stylebox_override("panel", _make_box_style(Color(1, 1, 1, 0.72), Color(1, 1, 1, 0.9), 30, 1))
	_joy_base.add_child(_joy_knob)

	var sprint_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_sprint.png", Vector2(82, 82))
	sprint_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	sprint_btn.offset_left = -104
	sprint_btn.offset_top = -108
	sprint_btn.offset_right = -22
	sprint_btn.offset_bottom = -26
	sprint_btn.button_down.connect(func() -> void:
		if _player != null:
			_player.set_virtual_sprint(true)
	)
	sprint_btn.button_up.connect(func() -> void:
		if _player != null:
			_player.set_virtual_sprint(false)
	)
	_touch_layer.add_child(sprint_btn)
	_hud_buttons.append(sprint_btn)

	_interact_touch_btn = _make_circle_icon_btn("res://assets/textures/ui/btn_interact.png", Vector2(82, 82))
	_interact_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_interact_touch_btn.offset_left = -200
	_interact_touch_btn.offset_top = -108
	_interact_touch_btn.offset_right = -118
	_interact_touch_btn.offset_bottom = -26
	_interact_touch_btn.button_down.connect(func() -> void:
		if _player != null:
			_player.trigger_interact()
	)
	_touch_layer.add_child(_interact_touch_btn)
	_hud_buttons.append(_interact_touch_btn)


func _add_stat_bar(parent: VBoxContainer, label_text: String, fill_color: Color) -> ProgressBar:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	var lbl: Label = Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(54, 0)
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lbl)

	var pb: ProgressBar = ProgressBar.new()
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.custom_minimum_size = Vector2(110, 12)
	pb.value = 100.0
	pb.show_percentage = false
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.add_theme_stylebox_override("background", _make_box_style(Color(0.12, 0.14, 0.16, 0.8), Color(1, 1, 1, 0.12), 4, 0))
	pb.add_theme_stylebox_override("fill", _make_box_style(fill_color, fill_color, 4, 0))
	row.add_child(pb)
	return pb


func _make_translucent_btn(icon_path: String, text_val: String, min_size: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = min_size
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.65), 24, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.85), 24, 1))
	btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1, 1, 1, 0.48), Color(1, 1, 1, 0.95), 24, 2))

	var hb: HBoxContainer = HBoxContainer.new()
	hb.name = "HBox"
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	if ResourceLoader.exists(icon_path):
		var tr: TextureRect = TextureRect.new()
		tr.texture = ResourceLoader.load(icon_path) as Texture2D
		tr.custom_minimum_size = Vector2(22, 22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)

	var lbl: Label = Label.new()
	lbl.name = "BtnLabel"
	lbl.text = text_val
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl)
	return btn


func _make_circle_icon_btn(icon_path: String, sz: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = sz
	var rad: int = int(sz.x * 0.5)
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.72), rad, 2))
	btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1, 1, 1, 0.48), Color(1, 1, 1, 0.95), rad, 2))
	if ResourceLoader.exists(icon_path):
		var tr: TextureRect = TextureRect.new()
		tr.texture = ResourceLoader.load(icon_path) as Texture2D
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 12
		tr.offset_top = 12
		tr.offset_right = -12
		tr.offset_bottom = -12
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tr)
	return btn


func _build_phone_panel() -> void:
	_phone_panel = Control.new()
	_phone_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_panel.visible = false
	add_child(_phone_panel)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.015, 0.02, 0.56)
	_phone_panel.add_child(dim)

	# Bezel Smartphone Android Modern
	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -190
	frame.offset_right = 190
	frame.offset_top = -275
	frame.offset_bottom = 275
	frame.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.05, 0.07, 0.98), Color(0.36, 0.42, 0.48, 0.92), 28, 3))
	_phone_panel.add_child(frame)

	# Layar dalam dengan wallpaper hutan berkabut
	var screen_clip: Control = Control.new()
	screen_clip.clip_contents = true
	screen_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(screen_clip)

	var wp: TextureRect = TextureRect.new()
	wp.set_anchors_preset(Control.PRESET_FULL_RECT)
	wp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/textures/ui/phone_wallpaper.png"):
		wp.texture = ResourceLoader.load("res://assets/textures/ui/phone_wallpaper.png") as Texture2D
	screen_clip.add_child(wp)

	var wp_tint: ColorRect = ColorRect.new()
	wp_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	wp_tint.color = Color(0.03, 0.05, 0.07, 0.28)
	wp_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_clip.add_child(wp_tint)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vb.offset_left = 10
	root_vb.offset_right = -10
	root_vb.offset_top = 8
	root_vb.offset_bottom = -8
	root_vb.add_theme_constant_override("separation", 8)
	screen_clip.add_child(root_vb)

	# 1) Status Bar Android
	var status_bar: PanelContainer = PanelContainer.new()
	status_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.08, 0.65), Color(1, 1, 1, 0.12), 10, 1))
	root_vb.add_child(status_bar)

	_phone_clock_label = Label.new()
	_phone_clock_label.text = "13:00   |   POLHUT-4G   |   BAT 100%"
	_phone_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_clock_label.add_theme_font_size_override("font_size", 11)
	_phone_clock_label.add_theme_color_override("font_color", Color(0.84, 0.90, 0.92))
	status_bar.add_child(_phone_clock_label)

	# 2) Area Utama (Switch antara Home Screen & App Screen)
	var body_holder: Control = Control.new()
	body_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(body_holder)

	# --- A. HOME SCREEN (Jam Besar + 6 App Icons di atas Wallpaper) ---
	_phone_home_view = VBoxContainer.new()
	_phone_home_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_home_view.add_theme_constant_override("separation", 12)
	body_holder.add_child(_phone_home_view)

	var clock_widget: VBoxContainer = VBoxContainer.new()
	clock_widget.add_theme_constant_override("separation", 2)
	_phone_home_view.add_child(clock_widget)

	_phone_home_clock = Label.new()
	_phone_home_clock.text = "13:00"
	_phone_home_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_home_clock.add_theme_font_size_override("font_size", 44)
	_phone_home_clock.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	clock_widget.add_child(_phone_home_clock)

	_phone_home_sub = Label.new()
	_phone_home_sub.text = "Hari 1 · Chapter 1 - Pos Sektor IV"
	_phone_home_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_home_sub.add_theme_font_size_override("font_size", 12)
	_phone_home_sub.add_theme_color_override("font_color", Color(0.76, 0.88, 0.84))
	clock_widget.add_child(_phone_home_sub)

	_phone_torch_status = Label.new()
	_phone_torch_status.text = "Senter: MATI · GPS Aktif"
	_phone_torch_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_torch_status.add_theme_font_size_override("font_size", 11)
	_phone_torch_status.add_theme_color_override("font_color", Color(0.92, 0.78, 0.42))
	clock_widget.add_child(_phone_torch_status)

	# Grid 3x2 Aplikasi Android
	var app_grid: GridContainer = GridContainer.new()
	app_grid.columns = 3
	app_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	app_grid.add_theme_constant_override("h_separation", 12)
	app_grid.add_theme_constant_override("v_separation", 14)
	_phone_home_view.add_child(app_grid)

	var apps: Array[Dictionary] = [
		{"id": "messages", "label": "Pesan", "icon": "res://assets/textures/ui/app_messages.png"},
		{"id": "map", "label": "Peta GPS", "icon": "res://assets/textures/ui/app_map.png"},
		{"id": "tasks", "label": "Tugas", "icon": "res://assets/textures/ui/app_tasks.png"},
		{"id": "contacts", "label": "Kontak", "icon": "res://assets/textures/ui/app_contacts.png"},
		{"id": "flashlight", "label": "Senter", "icon": "res://assets/textures/ui/app_flashlight.png"},
		{"id": "notes", "label": "Catatan", "icon": "res://assets/textures/ui/app_notes.png"},
	]
	for app_def: Dictionary in apps:
		var tile: VBoxContainer = VBoxContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_theme_constant_override("separation", 4)
		app_grid.add_child(tile)

		var icon_btn: Button = Button.new()
		icon_btn.custom_minimum_size = Vector2(68, 68)
		icon_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_btn.add_theme_stylebox_override("normal", _make_box_style(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.22), 18, 1))
		icon_btn.add_theme_stylebox_override("hover", _make_box_style(Color(1, 1, 1, 0.18), Color(1, 1, 1, 0.45), 18, 1))
		icon_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1, 1, 1, 0.30), Color(0.95, 0.78, 0.35, 0.9), 18, 2))
		var app_id: String = str(app_def["id"])
		icon_btn.pressed.connect(_on_phone_app_tapped.bind(app_id))
		tile.add_child(icon_btn)

		var icon_path: String = str(app_def["icon"])
		if ResourceLoader.exists(icon_path):
			var tr: TextureRect = TextureRect.new()
			tr.texture = ResourceLoader.load(icon_path) as Texture2D
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 4
			tr.offset_top = 4
			tr.offset_right = -4
			tr.offset_bottom = -4
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_btn.add_child(tr)

		var lbl: Label = Label.new()
		lbl.text = str(app_def["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 0.98))
		tile.add_child(lbl)

	# --- B. APP SCREEN (Isi Dinamis untuk Pesan / Peta / Tugas / Kontak / Catatan) ---
	_phone_app_view = PanelContainer.new()
	_phone_app_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_app_view.visible = false
	_phone_app_view.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.075, 0.095, 0.93), Color(1, 1, 1, 0.14), 16, 1))
	body_holder.add_child(_phone_app_view)

	var app_vb: VBoxContainer = VBoxContainer.new()
	app_vb.add_theme_constant_override("separation", 8)
	_phone_app_view.add_child(app_vb)

	_phone_app_title = Label.new()
	_phone_app_title.text = "APLIKASI"
	_phone_app_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_app_title.add_theme_font_size_override("font_size", 16)
	_phone_app_title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.42))
	app_vb.add_child(_phone_app_title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	app_vb.add_child(scroll)

	_phone_app_content = VBoxContainer.new()
	_phone_app_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_phone_app_content.add_theme_constant_override("separation", 8)
	scroll.add_child(_phone_app_content)

	# Pertahankan referensi _phone_messages_vbox agar _refresh_quest_ui aman
	_phone_messages_vbox = _phone_app_content

	# 3) Bottom Android Navigation Bar (< Kembali | ● Home | ✕ Tutup)
	var nav_row: HBoxContainer = HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_row.add_theme_constant_override("separation", 8)
	root_vb.add_child(nav_row)

	var back_btn: Button = Button.new()
	back_btn.text = "< Kembali"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 38)
	back_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.10, 0.13, 0.16, 0.85), Color(1, 1, 1, 0.22), 12, 1))
	back_btn.pressed.connect(func() -> void:
		if _phone_active_app != "home":
			_show_phone_screen("home")
		else:
			toggle_phone()
	)
	nav_row.add_child(back_btn)

	var home_btn: Button = Button.new()
	home_btn.text = "● Home"
	home_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_btn.custom_minimum_size = Vector2(0, 38)
	home_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.10, 0.13, 0.16, 0.85), Color(1, 1, 1, 0.22), 12, 1))
	home_btn.pressed.connect(func() -> void: _show_phone_screen("home"))
	nav_row.add_child(home_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "✕ Tutup"
	close_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_btn.custom_minimum_size = Vector2(0, 38)
	close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.45, 0.18, 0.14, 0.90), Color(0.95, 0.55, 0.40, 0.55), 12, 1))
	close_btn.pressed.connect(toggle_phone)
	nav_row.add_child(close_btn)


func _on_phone_app_tapped(app_id: String) -> void:
	if app_id == "flashlight":
		if _player != null:
			_player.toggle_flashlight()
		_update_phone_home_badges()
		return
	_show_phone_screen(app_id)


func _update_phone_home_badges() -> void:
	if _phone_torch_status != null:
		var st_txt: String = "NYALA" if GameManager.flashlight_on else "MATI"
		_phone_torch_status.text = "Senter: %s (%d%%) · GPS Aktif" % [st_txt, int(GameManager.flashlight_battery)]
	if _phone_home_clock != null:
		var h_val: int = int(floorf(GameManager.hour_of_day)) % 24
		var m_val: int = int(floorf((GameManager.hour_of_day - floorf(GameManager.hour_of_day)) * 60.0)) % 60
		_phone_home_clock.text = "%02d:%02d" % [h_val, m_val]
	if _phone_home_sub != null:
		_phone_home_sub.text = "Hari %d · %s" % [GameManager.current_day, QuestManager.get_chapter_title()]


func _show_phone_screen(screen_id: String) -> void:
	_phone_active_app = screen_id
	_update_phone_home_badges()
	var is_home: bool = (screen_id == "home")
	_phone_home_view.visible = is_home
	_phone_app_view.visible = not is_home
	if not is_home:
		_populate_phone_app(screen_id)


func _populate_phone_app(app_id: String) -> void:
	if _phone_app_content == null:
		return
	for child: Node in _phone_app_content.get_children():
		child.queue_free()

	match app_id:
		"messages":
			_phone_app_title.text = "PESAN MASUK - POLHUT"
			_refresh_phone_messages()
		"map":
			_phone_app_title.text = "PETA GPS TAKTIS - SEKTOR IV"
			var gps_canvas: GpsMapCanvas = GpsMapCanvas.new()
			gps_canvas.bind_player(_player)
			_phone_app_content.add_child(gps_canvas)

			var p_pos: Vector3 = _player.global_position if _player != null else Vector3.ZERO
			var yaw_deg: float = fposmod(rad_to_deg(_player.rotation.y) if _player != null else 0.0, 360.0)
			var heading: String = "Utara"
			if yaw_deg > 45.0 and yaw_deg <= 135.0:
				heading = "Barat"
			elif yaw_deg > 135.0 and yaw_deg <= 225.0:
				heading = "Selatan"
			elif yaw_deg > 225.0 and yaw_deg <= 315.0:
				heading = "Timur"

			var obj_info: Dictionary = GpsMapCanvas.get_active_objective_target()
			var obj_pos: Vector2 = obj_info["pos"] as Vector2
			var obj_dist: float = Vector2(p_pos.x, p_pos.z).distance_to(obj_pos)
			_add_phone_info_card(
				"◆ OBJEKTIF BERIKUTNYA: %s" % str(obj_info["name"]),
				"Jarak: %.0f m  |  Arah Hadap Bima: %s
%s" % [obj_dist, heading, QuestManager.get_active_objective()],
				Color(0.32, 0.24, 0.08, 0.94)
			)

			var landmarks: Array[Dictionary] = GpsMapCanvas.get_chapter_landmarks()
			for lm: Dictionary in landmarks:
				var lp: Vector2 = lm["pos"] as Vector2
				var dist: float = Vector2(p_pos.x, p_pos.z).distance_to(lp)
				var d_vec: Vector2 = lp - Vector2(p_pos.x, p_pos.z)
				var dir_str: String = "Utara" if d_vec.y < -4.0 else ("Selatan" if d_vec.y > 4.0 else "")
				if d_vec.x > 4.0:
					dir_str = (dir_str + " Timur").strip_edges()
				elif d_vec.x < -4.0:
					dir_str = (dir_str + " Barat").strip_edges()
				if dir_str.is_empty():
					dir_str = "Di Dekatmu"
				_add_phone_info_card(str(lm["name"]), "Jarak: %.0f m  (%s)" % [dist, dir_str], Color(0.11, 0.15, 0.19, 0.92))
		"tasks":
			_phone_app_title.text = "DAFTAR TUGAS POLHUT"
			for item: Dictionary in QuestManager.get_quest_checklist():
				var done: bool = bool(item["done"])
				var col: Color = Color(0.13, 0.26, 0.18, 0.92) if done else Color(0.15, 0.16, 0.20, 0.92)
				_add_phone_info_card("[SELESAI]" if done else "[AKTIF]", str(item["text"]), col)
		"contacts":
			_phone_app_title.text = "KONTAK DARURAT"
			_phone_call_status = Label.new()
			_phone_call_status.text = "Sinyal seluler hutan tidak stabil (1 bar)."
			_phone_call_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_phone_call_status.add_theme_font_size_override("font_size", 12)
			_phone_call_status.add_theme_color_override("font_color", Color(0.92, 0.78, 0.42))
			_phone_app_content.add_child(_phone_call_status)
			var contacts: Array[Dictionary] = [
				{"name": "Kantor Polhut Pusat", "num": "0274-551-044", "reply": "Panggilan terputus... Gunakan Radio HT di Pos Sektor IV."},
				{"name": "Pak Darma (Petugas Senior)", "num": "0812-2901-XXXX", "reply": "Nomor tidak aktif. Terakhir terlacak di Hutan Larangan."},
				{"name": "Tim SAR Kabupaten", "num": "115 (Darurat)", "reply": "Jaringan terblokir kabut. Aktifkan Repeater HT untuk sinyal SOS."},
			]
			for c_info: Dictionary in contacts:
				var card: PanelContainer = PanelContainer.new()
				card.add_theme_stylebox_override("panel", _make_box_style(Color(0.14, 0.16, 0.20, 0.94), Color(1, 1, 1, 0.14), 12, 1))
				var hb: HBoxContainer = HBoxContainer.new()
				card.add_child(hb)
				var cvb: VBoxContainer = VBoxContainer.new()
				cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_child(cvb)
				var nl: Label = Label.new()
				nl.text = str(c_info["name"])
				nl.add_theme_font_size_override("font_size", 14)
				cvb.add_child(nl)
				var pl: Label = Label.new()
				pl.text = str(c_info["num"])
				pl.add_theme_font_size_override("font_size", 11)
				pl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.80))
				cvb.add_child(pl)
				var call_btn: Button = Button.new()
				call_btn.text = "Panggil"
				call_btn.custom_minimum_size = Vector2(72, 34)
				call_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.16, 0.46, 0.28, 0.95), Color(0.5, 0.9, 0.6, 0.5), 10, 1))
				var reply_txt: String = str(c_info["reply"])
				call_btn.pressed.connect(func() -> void:
					AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -10.0, 0.05)
					if _phone_call_status != null:
						_phone_call_status.text = reply_txt
				)
				hb.add_child(call_btn)
				_phone_app_content.add_child(card)
		"notes":
			_phone_app_title.text = "CATATAN INVESTIGASI"
			for entry: String in QuestManager.journal_entries:
				_add_phone_info_card("Log Lapangan", entry, Color(0.14, 0.15, 0.22, 0.94))


func _add_phone_info_card(title_txt: String, body_txt: String, bg_col: Color) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _make_box_style(bg_col, Color(1, 1, 1, 0.12), 12, 1))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	card.add_child(vb)
	var t_lbl: Label = Label.new()
	t_lbl.text = title_txt
	t_lbl.add_theme_font_size_override("font_size", 12)
	t_lbl.add_theme_color_override("font_color", Color(0.92, 0.76, 0.40))
	vb.add_child(t_lbl)
	var b_lbl: Label = Label.new()
	b_lbl.text = body_txt
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_lbl.add_theme_font_size_override("font_size", 13)
	b_lbl.add_theme_color_override("font_color", Color(0.94, 0.95, 0.97))
	vb.add_child(b_lbl)
	_phone_app_content.add_child(card)


func _build_quest_panel() -> void:
	_quest_panel = Control.new()
	_quest_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quest_panel.visible = false
	add_child(_quest_panel)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.03, 0.65)
	_quest_panel.add_child(dim)

	var card: Control = Control.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -290
	card.offset_right = 290
	card.offset_top = -220
	card.offset_bottom = 220
	_quest_panel.add_child(card)

	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	if ResourceLoader.exists("res://assets/textures/ui/quest_paper_bg.png"):
		bg.texture = ResourceLoader.load("res://assets/textures/ui/quest_paper_bg.png") as Texture2D
	else:
		bg.modulate = Color(0.86, 0.80, 0.68)
	card.add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var scrim: ColorRect = ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.035, 0.02, 0.52)
	card.add_child(scrim)
	card.move_child(scrim, 1)

	var title: Label = Label.new()
	title.text = "BUKU CATATAN TUGAS POLHUT"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.58))
	vb.add_child(title)

	_quest_list_vbox = VBoxContainer.new()
	_quest_list_vbox.add_theme_constant_override("separation", 6)
	vb.add_child(_quest_list_vbox)

	var log_hdr: Label = Label.new()
	log_hdr.text = "Catatan Lapangan:"
	log_hdr.add_theme_font_size_override("font_size", 15)
	log_hdr.add_theme_color_override("font_color", Color(0.95, 0.78, 0.48))
	vb.add_child(log_hdr)

	_journal_text = RichTextLabel.new()
	_journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_journal_text.add_theme_color_override("default_color", Color(0.94, 0.89, 0.80))
	vb.add_child(_journal_text)

	var close_btn: Button = Button.new()
	close_btn.text = "Tutup Catatan"
	close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.24, 0.16, 0.10, 0.92), Color(0.45, 0.30, 0.16), 8))
	close_btn.pressed.connect(toggle_quest_panel)
	vb.add_child(close_btn)


func _build_main_menu() -> void:
	_main_menu_panel = Control.new()
	_main_menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_main_menu_panel)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	left_panel.offset_right = 420
	left_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.045, 0.05, 0.78), Color(0.84, 0.56, 0.24, 0.35), 0, 1))
	_main_menu_panel.add_child(left_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 32)
	left_panel.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	margin.add_child(vb)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	vb.add_child(header)

	if ResourceLoader.exists("res://icon.png"):
		var icon_rect: TextureRect = TextureRect.new()
		icon_rect.texture = ResourceLoader.load("res://icon.png") as Texture2D
		icon_rect.custom_minimum_size = Vector2(64, 64)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		header.add_child(icon_rect)

	var title_vb: VBoxContainer = VBoxContainer.new()
	header.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "WONO PETENG"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.96, 0.93, 0.86))
	title_vb.add_child(title)

	var subtitle: Label = Label.new()
	subtitle.text = "Pos Pengawasan Hutan - Sektor IV"
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color(0.86, 0.62, 0.32))
	title_vb.add_child(subtitle)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	vb.add_child(spacer)

	var start_btn: Button = _make_menu_button("Mulai Tugas Baru", true)
	start_btn.pressed.connect(func() -> void: GameManager.start_new_game())
	vb.add_child(start_btn)

	_continue_btn = _make_menu_button("Lanjutkan Save", false)
	_continue_btn.pressed.connect(func() -> void: GameManager.continue_saved_game())
	vb.add_child(_continue_btn)

	var ch2_btn: Button = _make_menu_button("Langsung Chapter 2 (Hutan Larangan)", false)
	ch2_btn.pressed.connect(func() -> void:
		GameManager.start_new_game(false)
		QuestManager.ch1_supply_collected = true
		GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_2)
	)
	vb.add_child(ch2_btn)

	var touch_toggle: Button = _make_menu_button("Mode Kontrol: %s" % ("Sentuh Android" if GameManager.is_touch_mode() else "Keyboard & Mouse"), false)
	touch_toggle.pressed.connect(func() -> void:
		GameManager.force_touch_controls = not GameManager.force_touch_controls
		touch_toggle.text = "Mode Kontrol: %s" % ("Sentuh Android" if GameManager.is_touch_mode() else "Keyboard & Mouse")
	)
	vb.add_child(touch_toggle)

	var quit_btn: Button = _make_menu_button("Keluar Game", false)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	vb.add_child(quit_btn)

	# Logo FaNa Interactive di pojok kanan bawah Main Menu (ukuran proporsional & rapi)
	if ResourceLoader.exists("res://assets/textures/ui/fana_logo.png"):
		var menu_logo: TextureRect = TextureRect.new()
		menu_logo.name = "FaNaMenuLogo"
		menu_logo.texture = ResourceLoader.load("res://assets/textures/ui/fana_logo.png") as Texture2D
		menu_logo.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		menu_logo.offset_left = -184
		menu_logo.offset_right = -24
		menu_logo.offset_top = -104
		menu_logo.offset_bottom = -18
		menu_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menu_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menu_logo.modulate = Color(1.0, 1.0, 1.0, 0.90)
		menu_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_main_menu_panel.add_child(menu_logo)


func _make_menu_button(label_text: String, primary: bool) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(0, 50)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 17)
	var bg: Color = Color(0.46, 0.25, 0.11, 0.92) if primary else Color(0.09, 0.10, 0.11, 0.82)
	var border: Color = Color(0.92, 0.64, 0.30, 0.95) if primary else Color(0.48, 0.42, 0.34, 0.55)
	btn.add_theme_stylebox_override("normal", _make_box_style(bg, border, 10, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(bg.lightened(0.14), Color(0.96, 0.72, 0.36), 10, 2))
	return btn


func _build_pause_panel() -> void:
	_pause_panel = Control.new()
	_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_panel.visible = false
	add_child(_pause_panel)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.03, 0.68)
	_pause_panel.add_child(dim)

	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -190
	card.offset_right = 190
	card.offset_top = -150
	card.offset_bottom = 150
	card.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.065, 0.075, 0.94), Color(0.86, 0.58, 0.24, 0.75), 14, 2))
	_pause_panel.add_child(card)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var title: Label = Label.new()
	title.text = "JEDA PERMAINAN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	vb.add_child(title)

	var resume_btn: Button = _make_menu_button("Lanjutkan", true)
	resume_btn.pressed.connect(func() -> void: GameManager.set_paused(false))
	vb.add_child(resume_btn)

	var save_btn: Button = _make_menu_button("Simpan Progres", false)
	save_btn.pressed.connect(func() -> void:
		GameManager.save_game()
		GameManager.set_paused(false)
		GameManager.push_notification("Progres Tersimpan", "Data Chapter %d berhasil disimpan." % int(GameManager.current_chapter), 3.0)
	)
	vb.add_child(save_btn)

	var menu_btn: Button = _make_menu_button("Kembali ke Main Menu", false)
	menu_btn.pressed.connect(func() -> void: GameManager.return_to_main_menu())
	vb.add_child(menu_btn)


func _build_ending_panel() -> void:
	_ending_panel = Control.new()
	_ending_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ending_panel.visible = false
	add_child(_ending_panel)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.025, 0.03, 0.86)
	_ending_panel.add_child(dim)

	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -260
	card.offset_right = 260
	card.offset_top = -170
	card.offset_bottom = 170
	card.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.08, 0.96), Color(0.92, 0.66, 0.28, 0.9), 14, 2))
	_ending_panel.add_child(card)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title: Label = Label.new()
	title.text = "CHAPTER 2 SELESAI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.95, 0.72, 0.32))
	vb.add_child(title)

	var body: Label = Label.new()
	body.text = "Bima berhasil keluar dari Hutan Larangan membawa Buku Log Terakhir Pak Darma. Petunjuk di dalamnya mengarah jauh ke Desa Kosong Dukuh Sela..."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(body)

	var again_btn: Button = _make_menu_button("Main Ulang dari Chapter 1", true)
	again_btn.pressed.connect(func() -> void: GameManager.start_new_game())
	vb.add_child(again_btn)

	var menu_btn: Button = _make_menu_button("Kembali ke Main Menu", false)
	menu_btn.pressed.connect(func() -> void: GameManager.return_to_main_menu())
	vb.add_child(menu_btn)


func _build_cutscene_overlay() -> void:
	_cutscene_overlay = Control.new()
	_cutscene_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cutscene_overlay.visible = false
	add_child(_cutscene_overlay)

	# Cinematic letterbox bar atas & bawah
	var bar_top: ColorRect = ColorRect.new()
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.offset_bottom = 64
	bar_top.color = Color(0.02, 0.02, 0.025, 0.92)
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(bar_top)

	var bar_bot: ColorRect = ColorRect.new()
	bar_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bot.offset_top = -96
	bar_bot.color = Color(0.02, 0.02, 0.025, 0.92)
	bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(bar_bot)

	_cutscene_sub_label = Label.new()
	_cutscene_sub_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_cutscene_sub_label.offset_left = 42
	_cutscene_sub_label.offset_right = -42
	_cutscene_sub_label.offset_top = -84
	_cutscene_sub_label.offset_bottom = -14
	_cutscene_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cutscene_sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cutscene_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cutscene_sub_label.add_theme_font_size_override("font_size", 17)
	_cutscene_sub_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	_cutscene_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(_cutscene_sub_label)

	# Kartu Chat Masuk Pak Hendra di tengah-kanan layar saat Bima mengangkat HP
	_cutscene_chat_panel = PanelContainer.new()
	_cutscene_chat_panel.set_anchors_preset(Control.PRESET_CENTER)
	_cutscene_chat_panel.offset_left = -210
	_cutscene_chat_panel.offset_right = 210
	_cutscene_chat_panel.offset_top = -135
	_cutscene_chat_panel.offset_bottom = 115
	_cutscene_chat_panel.visible = false
	_cutscene_chat_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.08, 0.10, 0.94), Color(0.25, 0.78, 0.56, 0.90), 16, 2))
	_cutscene_overlay.add_child(_cutscene_chat_panel)

	var cm: MarginContainer = MarginContainer.new()
	cm.add_theme_constant_override("margin_left", 18)
	cm.add_theme_constant_override("margin_right", 18)
	cm.add_theme_constant_override("margin_top", 14)
	cm.add_theme_constant_override("margin_bottom", 14)
	_cutscene_chat_panel.add_child(cm)

	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	cm.add_child(cvb)

	_cutscene_chat_sender = Label.new()
	_cutscene_chat_sender.text = "PESAN MASUK - PAK HENDRA"
	_cutscene_chat_sender.add_theme_font_size_override("font_size", 15)
	_cutscene_chat_sender.add_theme_color_override("font_color", Color(0.36, 0.92, 0.68))
	cvb.add_child(_cutscene_chat_sender)

	_cutscene_chat_vbox = VBoxContainer.new()
	_cutscene_chat_vbox.add_theme_constant_override("separation", 8)
	cvb.add_child(_cutscene_chat_vbox)

	var skip_btn: Button = Button.new()
	skip_btn.text = "Lewati Cutscene >>"
	skip_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip_btn.offset_left = -196
	skip_btn.offset_right = -20
	skip_btn.offset_top = 12
	skip_btn.offset_bottom = 50
	skip_btn.add_theme_font_size_override("font_size", 14)
	skip_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.18, 0.22, 0.24, 0.88), Color(0.92, 0.72, 0.34, 0.85), 8, 1))
	skip_btn.pressed.connect(func() -> void: cutscene_skip_requested.emit())
	_cutscene_overlay.add_child(skip_btn)


func set_cutscene_active(active: bool) -> void:
	_cutscene_active = active
	if _cutscene_overlay != null:
		_cutscene_overlay.visible = active
	if not active and _cutscene_chat_panel != null:
		_cutscene_chat_panel.visible = false
	if _gameplay_hud != null:
		_gameplay_hud.visible = (not active) and (GameManager.state == GameManager.GameState.PLAYING)
	if _touch_layer != null:
		_touch_layer.visible = (not active) and (GameManager.state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()


func set_cutscene_subtitle(text: String) -> void:
	if _cutscene_sub_label != null:
		_cutscene_sub_label.text = text


func show_cutscene_chat(sender: String, messages: Array) -> void:
	if _cutscene_chat_panel == null or _cutscene_chat_vbox == null:
		return
	_cutscene_chat_panel.visible = true
	_cutscene_chat_sender.text = "💬 " + sender
	for ch: Node in _cutscene_chat_vbox.get_children():
		ch.queue_free()
	for msg_item: Variant in messages:
		var bubble: PanelContainer = PanelContainer.new()
		bubble.add_theme_stylebox_override("panel", _make_box_style(Color(0.10, 0.20, 0.18, 0.95), Color(0.28, 0.62, 0.50, 0.65), 10, 1))
		var lbl: Label = Label.new()
		lbl.text = str(msg_item)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 0.96))
		bubble.add_child(lbl)
		_cutscene_chat_vbox.add_child(bubble)


func mark_intro_chat_unread() -> void:
	_has_unread_intro_chat = true


func _build_studio_splash() -> void:
	_splash_overlay = Control.new()
	_splash_overlay.name = "FaNaStudioSplash"
	_splash_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_splash_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_splash_overlay)

	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_overlay.add_child(bg)

	var center_vb: VBoxContainer = VBoxContainer.new()
	center_vb.set_anchors_preset(Control.PRESET_CENTER)
	center_vb.offset_left = -220
	center_vb.offset_right = 220
	center_vb.offset_top = -125
	center_vb.offset_bottom = 125
	center_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center_vb.add_theme_constant_override("separation", 12)
	center_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_splash_overlay.add_child(center_vb)

	_splash_logo = TextureRect.new()
	_splash_logo.custom_minimum_size = Vector2(280, 150)
	_splash_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_splash_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_splash_logo.pivot_offset = Vector2(140, 75)
	_splash_logo.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_splash_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/textures/ui/fana_logo.png"):
		_splash_logo.texture = ResourceLoader.load("res://assets/textures/ui/fana_logo.png") as Texture2D
	center_vb.add_child(_splash_logo)

	_splash_title_lbl = Label.new()
	_splash_title_lbl.text = ""
	_splash_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_splash_title_lbl.add_theme_font_size_override("font_size", 22)
	_splash_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	_splash_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_vb.add_child(_splash_title_lbl)

	_splash_sub_lbl = Label.new()
	_splash_sub_lbl.text = "MEMPERSEMBAHKAN"
	_splash_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_splash_sub_lbl.add_theme_font_size_override("font_size", 12)
	_splash_sub_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 0.0))
	_splash_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_vb.add_child(_splash_sub_lbl)

	_splash_active = true
	_splash_time = 0.0


func _update_studio_splash(delta: float) -> void:
	if _splash_overlay == null:
		_splash_active = false
		return
	_splash_time += delta
	var full_title: String = "F a N a   I n t e r a c t i v e"

	# 0.0 - 1.0s: Logo fade-in + subtle zoom-in (ukuran tetap kecil & elegan)
	var logo_a: float = clampf(_splash_time / 1.0, 0.0, 1.0)
	var logo_ease: float = logo_a * logo_a * (3.0 - 2.0 * logo_a)
	if _splash_logo != null:
		_splash_logo.modulate.a = logo_ease
		var sc: float = lerpf(0.90, 1.0, logo_ease)
		_splash_logo.scale = Vector2(sc, sc)

	# 0.8 - 2.3s: Animasi kemunculan teks "FaNa Interactive" huruf demi huruf
	if _splash_title_lbl != null and _splash_time >= 0.8:
		var tp: float = clampf((_splash_time - 0.8) / 1.5, 0.0, 1.0)
		var chars_shown: int = int(roundf(tp * float(full_title.length())))
		_splash_title_lbl.text = full_title.substr(0, chars_shown)

	# 2.1 - 2.9s: Teks "MEMPERSEMBAHKAN" fade-in halus
	if _splash_sub_lbl != null and _splash_time >= 2.1:
		var sa: float = clampf((_splash_time - 2.1) / 0.8, 0.0, 1.0)
		_splash_sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.78, 0.78, sa * 0.85))

	# 3.6 - 4.5s: Fade-out halus menuju Main Menu 3D
	if _splash_time >= 3.6:
		var out_a: float = clampf(1.0 - (_splash_time - 3.6) / 0.9, 0.0, 1.0)
		_splash_overlay.modulate.a = out_a
		if _splash_time >= 4.5:
			_finish_studio_splash()


func _finish_studio_splash() -> void:
	_splash_active = false
	if _splash_overlay != null:
		_splash_overlay.visible = false
