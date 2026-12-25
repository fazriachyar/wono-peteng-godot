class_name LogbookReader
extends Control

signal torn_page_confirmed
signal closed

var _pages: Array[Dictionary] = []
var _current_page: int = 0
var _is_first_time: bool = false
var _torn_reached: bool = false

var _bg_dim: ColorRect = null
var _book_panel: PanelContainer = null
var _torn_bg_rect: TextureRect = null
var _header_lbl: Label = null
var _sub_lbl: Label = null
var _body_lbl: RichTextLabel = null
var _page_num_lbl: Label = null
var _prev_btn: Button = null
var _next_btn: Button = null
var _close_btn: Button = null

var _font_title: Font = null
var _font_body: Font = null
var _font_mono: Font = null


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_fonts()
	_build_pages_data()
	_build_ui()
	if GameManager.has_signal("language_changed"):
		GameManager.language_changed.connect(_on_language_changed)


func _load_fonts() -> void:
	if ResourceLoader.exists("res://assets/fonts/Cinzel-Bold.ttf"):
		_font_title = ResourceLoader.load("res://assets/fonts/Cinzel-Bold.ttf") as Font
	if ResourceLoader.exists("res://assets/fonts/IMFellEnglish-Regular.ttf"):
		_font_body = ResourceLoader.load("res://assets/fonts/IMFellEnglish-Regular.ttf") as Font
	if ResourceLoader.exists("res://assets/fonts/SpecialElite-Regular.ttf"):
		_font_mono = ResourceLoader.load("res://assets/fonts/SpecialElite-Regular.ttf") as Font


func _build_pages_data() -> void:
	_pages = [
		{
			"title": Loc.t("logbook.p1_title"),
			"subtitle": Loc.t("logbook.p1_sub"),
			"body": Loc.t("logbook.p1_body"),
			"is_torn": false,
		},
		{
			"title": Loc.t("logbook.p2_title"),
			"subtitle": Loc.t("logbook.p2_sub"),
			"body": Loc.t("logbook.p2_body"),
			"is_torn": false,
		},
		{
			"title": Loc.t("logbook.p3_title"),
			"subtitle": Loc.t("logbook.p3_sub"),
			"body": Loc.t("logbook.p3_body"),
			"is_torn": false,
		},
		{
			"title": Loc.t("logbook.p4_title"),
			"subtitle": Loc.t("logbook.p4_sub"),
			"body": Loc.t("logbook.p4_body"),
			"is_torn": false,
		},
		{
			"title": Loc.t("logbook.p5_title"),
			"subtitle": Loc.t("logbook.p5_sub"),
			"body": Loc.t("logbook.p5_body"),
			"is_torn": false,
		},
		{
			"title": "",
			"subtitle": "",
			"body": "",
			"is_torn": true,
		},
	]


func _build_ui() -> void:
	_bg_dim = ColorRect.new()
	_bg_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_dim.color = Color(0.02, 0.02, 0.03, 0.84)
	_bg_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_bg_dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book_panel = PanelContainer.new()
	_book_panel.custom_minimum_size = Vector2(720, 470)
	_book_panel.add_theme_stylebox_override("panel", _make_paper_style(false))
	center.add_child(_book_panel)

	var root_overlay: Control = Control.new()
	root_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_panel.add_child(root_overlay)

	_torn_bg_rect = TextureRect.new()
	_torn_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_torn_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_torn_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_torn_bg_rect.modulate = Color(1.0, 1.0, 1.0, 0.42)
	_torn_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_torn_bg_rect.visible = false
	if ResourceLoader.exists("res://assets/textures/ui/logbook_torn_page.png"):
		_torn_bg_rect.texture = ResourceLoader.load("res://assets/textures/ui/logbook_torn_page.png") as Texture2D
	root_overlay.add_child(_torn_bg_rect)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	_book_panel.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	# Top bar: Title + Close
	var top_hb: HBoxContainer = HBoxContainer.new()
	vb.add_child(top_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	top_hb.add_child(title_vb)

	_header_lbl = Label.new()
	_header_lbl.add_theme_font_size_override("font_size", 22)
	_header_lbl.add_theme_color_override("font_color", Color(0.16, 0.11, 0.06))
	if _font_title != null:
		_header_lbl.add_theme_font_override("font", _font_title)
	title_vb.add_child(_header_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sub_lbl.add_theme_color_override("font_color", Color(0.36, 0.26, 0.16))
	if _font_mono != null:
		_sub_lbl.add_theme_font_override("font", _font_mono)
	title_vb.add_child(_sub_lbl)

	_close_btn = Button.new()
	_close_btn.text = "Tutup"
	_close_btn.custom_minimum_size = Vector2(88, 36)
	_close_btn.focus_mode = Control.FOCUS_ALL
	_close_btn.add_theme_stylebox_override("focus", _make_btn_style(Color(0.22, 0.25, 0.30, 0.98), Color(1.0, 1.0, 1.0, 0.85)))
	_close_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.08, 0.09, 0.11, 0.92), Color(1.0, 1.0, 1.0, 0.22)))
	_close_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.16, 0.18, 0.21, 0.96), Color(1.0, 1.0, 1.0, 0.44)))
	_close_btn.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	_close_btn.pressed.connect(_on_close_pressed)
	top_hb.add_child(_close_btn)

	# Divider line
	var sep: ColorRect = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(0.38, 0.27, 0.16, 0.55)
	vb.add_child(sep)

	# Body text
	_body_lbl = RichTextLabel.new()
	_body_lbl.bbcode_enabled = true
	_body_lbl.fit_content = false
	_body_lbl.scroll_active = true
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.add_theme_font_size_override("normal_font_size", 17)
	_body_lbl.add_theme_font_size_override("bold_font_size", 17)
	_body_lbl.add_theme_font_size_override("italics_font_size", 17)
	_body_lbl.add_theme_color_override("default_color", Color(0.14, 0.10, 0.06))
	if _font_body != null:
		_body_lbl.add_theme_font_override("normal_font", _font_body)
	vb.add_child(_body_lbl)

	# Bottom navigation bar
	var nav_hb: HBoxContainer = HBoxContainer.new()
	nav_hb.add_theme_constant_override("separation", 12)
	vb.add_child(nav_hb)

	_prev_btn = Button.new()
	_prev_btn.text = "< Sebelumnya"
	_prev_btn.custom_minimum_size = Vector2(148, 42)
	_prev_btn.focus_mode = Control.FOCUS_ALL
	_prev_btn.add_theme_stylebox_override("focus", _make_btn_style(Color(0.22, 0.25, 0.30, 0.98), Color(1.0, 1.0, 1.0, 0.85)))
	_prev_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.08, 0.09, 0.11, 0.92), Color(1.0, 1.0, 1.0, 0.22)))
	_prev_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.16, 0.18, 0.21, 0.96), Color(1.0, 1.0, 1.0, 0.44)))
	_prev_btn.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	_prev_btn.pressed.connect(_on_prev_pressed)
	nav_hb.add_child(_prev_btn)

	_page_num_lbl = Label.new()
	_page_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_num_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_num_lbl.add_theme_font_size_override("font_size", 14)
	_page_num_lbl.add_theme_color_override("font_color", Color(0.28, 0.20, 0.12))
	if _font_mono != null:
		_page_num_lbl.add_theme_font_override("font", _font_mono)
	nav_hb.add_child(_page_num_lbl)

	_next_btn = Button.new()
	_next_btn.text = "Berikutnya >"
	_next_btn.custom_minimum_size = Vector2(180, 42)
	_next_btn.focus_mode = Control.FOCUS_ALL
	_next_btn.add_theme_stylebox_override("focus", _make_btn_style(Color(0.24, 0.27, 0.34, 1.0), Color(1.0, 1.0, 1.0, 0.92)))
	_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.12, 0.13, 0.16, 0.95), Color(1.0, 1.0, 1.0, 0.36)))
	_next_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.20, 0.22, 0.26, 0.98), Color(1.0, 1.0, 1.0, 0.62)))
	_next_btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	_next_btn.pressed.connect(_on_next_pressed)
	nav_hb.add_child(_next_btn)


func open_book(first_time: bool) -> void:
	_is_first_time = first_time
	_torn_reached = false
	_current_page = 0
	_build_pages_data()
	visible = true
	_render_page()
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -11.0, 0.08)
	if _next_btn != null and _next_btn.visible and not _next_btn.disabled:
		_next_btn.call_deferred("grab_focus")
	elif _close_btn != null:
		_close_btn.call_deferred("grab_focus")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var lb_jb: InputEventJoypadButton = event as InputEventJoypadButton
		GameManager.notify_gamepad_activity(true, lb_jb.device)
		if lb_jb.button_index == JOY_BUTTON_B:
			_on_close_pressed()
			get_viewport().set_input_as_handled()
		elif lb_jb.button_index == JOY_BUTTON_LEFT_SHOULDER or lb_jb.button_index == JOY_BUTTON_DPAD_LEFT:
			if _prev_btn != null and not _prev_btn.disabled:
				_on_prev_pressed()
			get_viewport().set_input_as_handled()
		elif lb_jb.button_index == JOY_BUTTON_RIGHT_SHOULDER or lb_jb.button_index == JOY_BUTTON_DPAD_RIGHT:
			if _next_btn != null and not _next_btn.disabled:
				_on_next_pressed()
			get_viewport().set_input_as_handled()


func _on_language_changed(_lang: String) -> void:
	refresh_language()


func refresh_language() -> void:
	_build_pages_data()
	if _close_btn != null:
		_close_btn.text = Loc.t("logbook.close")
	if _prev_btn != null:
		_prev_btn.text = Loc.t("logbook.prev")
	if visible:
		_render_page()


func close_book() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _render_page() -> void:
	if _pages.is_empty():
		return
	var p: Dictionary = _pages[_current_page]
	var is_torn: bool = bool(p.get("is_torn", false))
	var is_last: bool = (_current_page >= _pages.size() - 1)
	if is_torn:
		_torn_reached = true

	_book_panel.add_theme_stylebox_override("panel", _make_paper_style(is_torn))
	_torn_bg_rect.visible = is_torn
	_torn_bg_rect.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_torn else Color(1.0, 1.0, 1.0, 0.42)
	_header_lbl.visible = not is_torn
	_sub_lbl.visible = not is_torn
	_body_lbl.visible = not is_torn
	_header_lbl.text = str(p.get("title", ""))
	_header_lbl.add_theme_color_override("font_color", Color(0.16, 0.11, 0.06))
	_sub_lbl.text = str(p.get("subtitle", ""))
	_body_lbl.text = str(p.get("body", ""))
	_body_lbl.scroll_to_line(0)
	if _close_btn != null:
		_close_btn.text = Loc.t("logbook.close")
	if _prev_btn != null:
		_prev_btn.text = Loc.t("logbook.prev")
	_page_num_lbl.text = Loc.tf("logbook.page_fmt", [_current_page + 1, _pages.size()])
	_prev_btn.disabled = (_current_page <= 0)

	if is_last:
		_next_btn.text = Loc.t("logbook.inspect_torn") if _is_first_time else Loc.t("logbook.done_reading")
		_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.92, 0.94, 0.97, 0.95), Color(1.0, 1.0, 1.0, 0.65)))
		_next_btn.add_theme_color_override("font_color", Color(0.06, 0.07, 0.09))
	else:
		_next_btn.text = Loc.t("logbook.next")
		_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.12, 0.13, 0.16, 0.95), Color(1.0, 1.0, 1.0, 0.36)))
		_next_btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))


func _on_prev_pressed() -> void:
	if _current_page > 0:
		_current_page -= 1
		AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -13.0, 0.10)
		_render_page()


func _on_next_pressed() -> void:
	if _current_page < _pages.size() - 1:
		_current_page += 1
		var is_torn: bool = bool(_pages[_current_page].get("is_torn", false))
		AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -6.0 if is_torn else -12.0, 0.06)
		_render_page()
	else:
		visible = false
		if _is_first_time:
			torn_page_confirmed.emit()
		closed.emit()


func _on_close_pressed() -> void:
	var trigger_cutscene: bool = _is_first_time and _torn_reached
	visible = false
	if trigger_cutscene:
		torn_page_confirmed.emit()
	closed.emit()


func _make_paper_style(is_torn: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.88, 0.80, 0.66, 0.98) if is_torn else Color(0.91, 0.85, 0.72, 0.98)
	sb.border_color = Color(0.52, 0.16, 0.12, 0.95) if is_torn else Color(0.36, 0.24, 0.14, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 14
	return sb


func _make_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb
