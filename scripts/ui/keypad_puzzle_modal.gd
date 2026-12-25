class_name KeypadPuzzleModal
extends CanvasLayer

# Modal Gembok / Keypad 4-Digit Reusable (Clean Monochrome Glass)
# Digunakan untuk puzzle deduksi kode di Chapter 3-7

signal puzzle_solved(puzzle_id: String, entered_code: String)
signal puzzle_closed(puzzle_id: String)

var _puzzle_id: String = ""
var _expected_code: String = ""
var _entered: String = ""

var _backdrop: ColorRect = null
var _title_lbl: Label = null
var _clue_lbl: Label = null
var _code_lbl: Label = null
var _status_lbl: Label = null
var _first_key_btn: Button = null


func _ready() -> void:
	layer = 46
	visible = false
	_build_ui()


func _make_style(bg: Color, border: Color, radius: int = 8, bw: int = 1) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	return sb


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.02, 0.024, 0.032, 0.78)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(390, 0)
	card.add_theme_stylebox_override("panel", _make_style(Color(0.04, 0.045, 0.055, 0.95), Color(1.0, 1.0, 1.0, 0.24), 12, 1))
	center.add_child(card)

	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 22)
	pad.add_theme_constant_override("margin_right", 22)
	pad.add_theme_constant_override("margin_top", 18)
	pad.add_theme_constant_override("margin_bottom", 18)
	card.add_child(pad)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	pad.add_child(vbox)

	# Header
	var header: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.text = "GEMBOK ARSIP"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 18)
	_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.98))
	header.add_child(_title_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(36, 32)
	close_btn.add_theme_stylebox_override("normal", _make_style(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.22), 6, 1))
	close_btn.add_theme_stylebox_override("hover", _make_style(Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.40), 6, 1))
	close_btn.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96))
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# Clue box
	var clue_panel: PanelContainer = PanelContainer.new()
	clue_panel.add_theme_stylebox_override("panel", _make_style(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.14), 8, 1))
	vbox.add_child(clue_panel)

	var clue_pad: MarginContainer = MarginContainer.new()
	clue_pad.add_theme_constant_override("margin_left", 12)
	clue_pad.add_theme_constant_override("margin_right", 12)
	clue_pad.add_theme_constant_override("margin_top", 8)
	clue_pad.add_theme_constant_override("margin_bottom", 8)
	clue_panel.add_child(clue_pad)

	_clue_lbl = Label.new()
	_clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_clue_lbl.add_theme_font_size_override("font_size", 13)
	_clue_lbl.add_theme_color_override("font_color", Color(0.78, 0.81, 0.85))
	clue_pad.add_child(_clue_lbl)

	# Code display
	var disp_panel: PanelContainer = PanelContainer.new()
	disp_panel.add_theme_stylebox_override("panel", _make_style(Color(0.015, 0.018, 0.022, 0.95), Color(1, 1, 1, 0.26), 8, 1))
	vbox.add_child(disp_panel)

	_code_lbl = Label.new()
	_code_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code_lbl.custom_minimum_size = Vector2(0, 48)
	_code_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_code_lbl.add_theme_font_size_override("font_size", 28)
	_code_lbl.add_theme_color_override("font_color", Color(0.97, 0.98, 1.0))
	disp_panel.add_child(_code_lbl)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.78))
	vbox.add_child(_status_lbl)

	# 3x4 Touch Keypad
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(grid)

	var keys: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "HAPUS", "0", "BUKA"]
	for k: String in keys:
		var btn: Button = Button.new()
		btn.text = k
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 48)
		btn.add_theme_font_size_override("font_size", 16 if k.length() == 1 else 13)
		var is_action: bool = (k == "BUKA")
		var bg_norm: Color = Color(1.0, 1.0, 1.0, 0.16) if is_action else Color(1.0, 1.0, 1.0, 0.07)
		var bd_norm: Color = Color(1.0, 1.0, 1.0, 0.42) if is_action else Color(1.0, 1.0, 1.0, 0.18)
		btn.add_theme_stylebox_override("normal", _make_style(bg_norm, bd_norm, 8, 1))
		btn.add_theme_stylebox_override("hover", _make_style(Color(1.0, 1.0, 1.0, 0.24), Color(1.0, 1.0, 1.0, 0.50), 8, 1))
		btn.add_theme_stylebox_override("pressed", _make_style(Color(1.0, 1.0, 1.0, 0.32), Color(1.0, 1.0, 1.0, 0.65), 8, 1))
		btn.add_theme_stylebox_override("focus", _make_style(Color(1.0, 1.0, 1.0, 0.28), Color(1.0, 1.0, 1.0, 0.88), 8, 2))
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
		btn.pressed.connect(_on_key_pressed.bind(k))
		grid.add_child(btn)
		if _first_key_btn == null:
			_first_key_btn = btn


func open_keypad(puzzle_id: String, title: String, clue_text: String, expected_code: String) -> void:
	_puzzle_id = puzzle_id
	_expected_code = expected_code.strip_edges()
	_entered = ""
	if _title_lbl != null:
		_title_lbl.text = title
	if _clue_lbl != null:
		_clue_lbl.text = clue_text
	if _status_lbl != null:
		_status_lbl.text = "Masukkan %d digit kode kombinasi." % _expected_code.length()
		_status_lbl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.78))
	_refresh_display()
	visible = true
	if _first_key_btn != null:
		_first_key_btn.call_deferred("grab_focus")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var kp_jb: InputEventJoypadButton = event as InputEventJoypadButton
		GameManager.notify_gamepad_activity(true, kp_jb.device)
		if kp_jb.button_index == JOY_BUTTON_B:
			close_modal()
			get_viewport().set_input_as_handled()
		elif kp_jb.button_index == JOY_BUTTON_X:
			_on_key_pressed("HAPUS")
			get_viewport().set_input_as_handled()
		elif kp_jb.button_index == JOY_BUTTON_START:
			_on_key_pressed("BUKA")
			get_viewport().set_input_as_handled()


func close_modal() -> void:
	if not visible:
		return
	var pid: String = _puzzle_id
	visible = false
	puzzle_closed.emit(pid)


func _refresh_display() -> void:
	if _code_lbl == null:
		return
	var target_len: int = maxi(4, _expected_code.length())
	var parts: PackedStringArray = PackedStringArray()
	for i: int in range(target_len):
		if i < _entered.length():
			parts.append(_entered.substr(i, 1))
		else:
			parts.append("_")
	_code_lbl.text = "  ".join(parts)


func _on_key_pressed(k: String) -> void:
	if k == "HAPUS":
		if _entered.length() > 0:
			_entered = _entered.substr(0, _entered.length() - 1)
		AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -8.0, 0.04)
		_refresh_display()
		return
	if k == "BUKA":
		_submit_code()
		return
	if _entered.length() < _expected_code.length():
		_entered += k
		AudioManager.play_sfx("res://assets/audio/sfx/flashlight_click.ogg", -6.0, 0.05)
		_refresh_display()
		if _entered.length() == _expected_code.length():
			_submit_code()


func _submit_code() -> void:
	if _entered == _expected_code:
		AudioManager.play_sfx("res://assets/audio/sfx/door_wood_creak.ogg", -4.0, 0.02)
		if _status_lbl != null:
			_status_lbl.text = "GEMBOK TERBUKA!"
			_status_lbl.add_theme_color_override("font_color", Color(0.86, 0.96, 0.88))
		var pid: String = _puzzle_id
		var code: String = _entered
		visible = false
		puzzle_solved.emit(pid, code)
	else:
		AudioManager.play_sfx("res://assets/audio/sfx/door_lock.ogg", -5.0, 0.05)
		if _status_lbl != null:
			_status_lbl.text = "Kode salah. Periksa lagi angka dari petunjuk di Buku Log."
			_status_lbl.add_theme_color_override("font_color", Color(0.95, 0.48, 0.45))
		_entered = ""
		_refresh_display()
