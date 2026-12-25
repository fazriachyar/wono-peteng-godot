class_name TitleCardHelper
extends CanvasLayer

# Helper Reusable Layar Hitam Transisi Chapter (Gaya Minimalis Yakuza + Narator Kakek)
# & Keterangan Tempat / Waktu / Tanggal (Awal Chapter & Bangun Tidur).
# - 100% berbasis Control + Tween native (ZERO generate Image/Texture saat runtime)
# - Menggunakan font kustom Google Fonts OFL: Cinzel Bold, IM Fell English, & Special Elite
# - Mengunci input pemain selama tampil dan mendukung skip halus setelah 1.6 detik.

signal sequence_finished()

const SKIP_UNLOCK_SEC: float = 1.6

const FONT_CHAPTER_NUM_PATH: String = "res://assets/fonts/Cinzel-Bold.ttf"
const FONT_CHAPTER_TITLE_PATH: String = "res://assets/fonts/IMFellEnglish-Regular.ttf"
const FONT_LOCATION_PATH: String = "res://assets/fonts/SpecialElite-Regular.ttf"

const DAY_DATES: Array[String] = [
	"Rabu, 11 November 2026",   # Hari 1 (Hari pertama Bima bekerja)
	"Kamis, 12 November 2026",  # Hari 2
	"Jumat, 13 November 2026",  # Hari 3
	"Sabtu, 14 November 2026",  # Hari 4
	"Minggu, 15 November 2026", # Hari 5
	"Senin, 16 November 2026",  # Hari 6
	"Selasa, 17 November 2026", # Hari 7
	"Rabu, 18 November 2026",   # Hari 8 (Malam klimaks Ch 4-7)
]

var _active: bool = false
var _elapsed: float = 0.0
var _tween: Tween = null
var _on_complete: Callable = Callable()

var _root: Control = null
var _backdrop: ColorRect = null

# Fase 1: Layar Chapter Minimalis Gaya Yakuza (3 elemen bersih di atas hitam pekat)
var _chapter_panel: Control = null
var _chapter_num_lbl: Label = null
var _chapter_divider: ColorRect = null
var _chapter_title_lbl: Label = null

# Fase 2: Layar Keterangan Tempat, Tanggal & Waktu
var _disclaimer_panel: Control = null
var _disclaimer_lbl: Label = null
var _loading_panel: Control = null
var _loading_spinner: Control = null
var _loading_active: bool = false
var _loading_angle: float = 0.0

var _location_panel: Control = null
var _loc_title_lbl: Label = null
var _loc_divider: ColorRect = null
var _loc_date_lbl: Label = null
var _loc_time_lbl: Label = null
var _loc_note_lbl: Label = null

var _skip_hint_lbl: Label = null
var _narrator_player: AudioStreamPlayer = null

var _font_chapter_num: Font = null
var _font_chapter_title: Font = null
var _font_location: Font = null


func _ready() -> void:
	set_process(false)
	layer = 96
	visible = false
	_load_fonts()
	_build_ui()


func is_active() -> bool:
	return _active


func _load_fonts() -> void:
	if ResourceLoader.exists(FONT_CHAPTER_NUM_PATH):
		var base_num: Font = ResourceLoader.load(FONT_CHAPTER_NUM_PATH) as Font
		if base_num != null:
			var var_num: FontVariation = FontVariation.new()
			var_num.base_font = base_num
			var_num.spacing_glyph = 7
			_font_chapter_num = var_num
	if ResourceLoader.exists(FONT_CHAPTER_TITLE_PATH):
		_font_chapter_title = ResourceLoader.load(FONT_CHAPTER_TITLE_PATH) as Font
	if ResourceLoader.exists(FONT_LOCATION_PATH):
		_font_location = ResourceLoader.load(FONT_LOCATION_PATH) as Font


static func get_date_for_day(day: int) -> String:
	var idx: int = clampi(day - 1, 0, DAY_DATES.size() - 1)
	return DAY_DATES[idx]


static func get_chapter_meta(chapter: GameManager.ChapterId, current_day: int = 1, hour_of_day: float = 13.0) -> Dictionary:
	var hh: int = int(floor(hour_of_day)) % 24
	var mm: int = int(floor((hour_of_day - floor(hour_of_day)) * 60.0)) % 60
	var clock_str: String = "%02d:%02d WIB" % [hh, mm]
	match chapter:
		GameManager.ChapterId.CHAPTER_1:
			return {
				"num_text": "BAB 1",
				"title": "Pos Pengawasan Sektor IV",
				"location": "Halte Desa — Pos Pengawasan Sektor IV, Wono Peteng",
				"date": get_date_for_day(maxi(1, current_day)),
				"time": clock_str,
				"voice": "res://assets/audio/voices/voice_narrator_ch1.ogg",
			}
		GameManager.ChapterId.CHAPTER_2:
			return {
				"num_text": "BAB 2",
				"title": "Hutan Larangan",
				"location": "Jalur Utara — Hutan Larangan Wono Peteng",
				"date": get_date_for_day(7),
				"time": "21:45 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch2.ogg",
			}
		GameManager.ChapterId.CHAPTER_2B:
			return {
				"num_text": "BAB 2B",
				"title": "Jalur Jurang Kabut",
				"location": "Hutan Berliku & Jembatan Gantung — Menuju Dukuh Sela",
				"date": get_date_for_day(7),
				"time": "22:10 WIB",
				"voice": "",
			}
		GameManager.ChapterId.CHAPTER_3:
			return {
				"num_text": "BAB 3",
				"title": "Desa Kosong Dukuh Sela",
				"location": "Gerbang Selatan — Dukuh Sela",
				"date": get_date_for_day(7),
				"time": "23:15 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch3.ogg",
			}
		GameManager.ChapterId.CHAPTER_4:
			return {
				"num_text": "BAB 4",
				"title": "Stasiun Loko Tua",
				"location": "Jalur Rel Lori — Stasiun Loko Tua",
				"date": get_date_for_day(8),
				"time": "00:40 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch4.ogg",
			}
		GameManager.ChapterId.CHAPTER_5:
			return {
				"num_text": "BAB 5",
				"title": "Pos Induk Kehutanan",
				"location": "Gedung Arsip Lama — Pos Induk Kehutanan",
				"date": get_date_for_day(8),
				"time": "02:10 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch5.ogg",
			}
		GameManager.ChapterId.CHAPTER_6:
			return {
				"num_text": "BAB 6",
				"title": "Rawa Paku Bumi",
				"location": "Lingkar Tiga Patok — Rawa Paku Bumi",
				"date": get_date_for_day(8),
				"time": "03:25 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch6.ogg",
			}
		GameManager.ChapterId.CHAPTER_7:
			return {
				"num_text": "BAB 7",
				"title": "Jantung Wono Peteng",
				"location": "Pendopo Altar Segel — Jantung Wono Peteng",
				"date": get_date_for_day(8),
				"time": "04:15 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch7.ogg",
			}
	return {
		"num_text": "BAB 1",
		"title": "Wono Peteng",
		"location": "Pos Sektor IV — Wono Peteng",
		"date": get_date_for_day(1),
		"time": clock_str,
		"voice": "res://assets/audio/voices/voice_narrator_ch1.ogg",
	}


static func get_wakeup_meta(cutscene_id: String) -> Dictionary:
	match cutscene_id:
		"sleep_to_day2":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(2),
				"time": "06:30 WIB",
				"note": "Hari ke-2 Tugas Jaga",
			}
		"sleep_to_day3":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(3),
				"time": "06:45 WIB",
				"note": "Hari ke-3 Tugas Jaga — Embun Pagi Pekat",
			}
		"sleep_to_day4":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(4),
				"time": "07:15 WIB",
				"note": "Hari ke-4 Tugas Jaga — Kabut Tebal",
			}
		"sleep_to_day5":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(5),
				"time": "06:40 WIB",
				"note": "Hari ke-5 Tugas Jaga — Pasca Hujan Deras",
			}
		"sleep_to_day6":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(6),
				"time": "06:20 WIB",
				"note": "Hari ke-6 Tugas Jaga — Listrik Padam",
			}
		"sleep_to_day7":
			return {
				"location": "Kamar Tidur — Pos Pengawasan Sektor IV",
				"date": get_date_for_day(7),
				"time": "06:10 WIB",
				"note": "Hari ke-7 — Hari Terakhir di Sektor IV",
			}
	return {
		"location": "Pos Pengawasan Sektor IV — Wono Peteng",
		"date": get_date_for_day(maxi(1, GameManager.current_day)),
		"time": "06:30 WIB",
		"note": "",
	}


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "TitleCardRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_backdrop = ColorRect.new()
	_backdrop.name = "BlackBackdrop"
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_backdrop)
	# === KARTU DISCLAIMER FIKTIF ALA FILM INDONESIA (NEW GAME SEBELUM BAB 1) ===
	_disclaimer_panel = Control.new()
	_disclaimer_panel.name = "FictionDisclaimerPanel"
	_disclaimer_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_disclaimer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_disclaimer_panel.visible = false
	_root.add_child(_disclaimer_panel)

	var disc_margin: MarginContainer = MarginContainer.new()
	disc_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	disc_margin.add_theme_constant_override("margin_left", 96)
	disc_margin.add_theme_constant_override("margin_right", 96)
	disc_margin.add_theme_constant_override("margin_top", 48)
	disc_margin.add_theme_constant_override("margin_bottom", 48)
	disc_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_disclaimer_panel.add_child(disc_margin)

	_disclaimer_lbl = Label.new()
	_disclaimer_lbl.text = "Cerita ini hanya fiktif belaka.\nJika ada kesamaan nama tokoh, tempat kejadian, ataupun cerita,\nitu adalah kebetulan semata dan tidak ada unsur kesengajaan."
	_disclaimer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_disclaimer_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_disclaimer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_disclaimer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_disclaimer_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _font_chapter_title != null:
		_disclaimer_lbl.add_theme_font_override("font", _font_chapter_title)
	_disclaimer_lbl.add_theme_font_size_override("font_size", 22)
	_disclaimer_lbl.add_theme_constant_override("line_spacing", 8)
	_disclaimer_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86, 0.94))
	_disclaimer_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc_margin.add_child(_disclaimer_lbl)

	# === LAYAR LOADING MINIMALIS ("Now loading" + putaran di atas teks, font Main Menu) ===
	_loading_panel = Control.new()
	_loading_panel.name = "NowLoadingPanel"
	_loading_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_panel.visible = false
	_root.add_child(_loading_panel)

	var load_center: CenterContainer = CenterContainer.new()
	load_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	load_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_panel.add_child(load_center)

	var load_vbox: VBoxContainer = VBoxContainer.new()
	load_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	load_vbox.add_theme_constant_override("separation", 12)
	load_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_center.add_child(load_vbox)

	_loading_spinner = MinimalSpinner.new()
	_loading_spinner.custom_minimum_size = Vector2(36, 36)
	_loading_spinner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_loading_spinner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_vbox.add_child(_loading_spinner)

	var load_lbl: Label = Label.new()
	load_lbl.text = "Now loading"
	load_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_chapter_title != null:
		load_lbl.add_theme_font_override("font", _font_chapter_title)
	load_lbl.add_theme_font_size_override("font_size", 19)
	load_lbl.add_theme_color_override("font_color", Color(0.90, 0.88, 0.84, 0.92))
	load_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_vbox.add_child(load_lbl)

	# === FASE 1: LAYAR PEMBUKA CHAPTER MINIMALIS ALA YAKUZA ===
	_chapter_panel = Control.new()
	_chapter_panel.name = "YakuzaChapterPanel"
	_chapter_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chapter_panel)

	var ch_center: CenterContainer = CenterContainer.new()
	ch_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ch_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_panel.add_child(ch_center)

	var ch_box: VBoxContainer = VBoxContainer.new()
	ch_box.alignment = BoxContainer.ALIGNMENT_CENTER
	ch_box.add_theme_constant_override("separation", 18)
	ch_box.custom_minimum_size = Vector2(760, 180)
	ch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_center.add_child(ch_box)

	# Baris 1: "CHAPTER X" (Cinzel Bold, spasi lebar, simpel & tegas)
	_chapter_num_lbl = Label.new()
	_chapter_num_lbl.text = "BAB 1"
	_chapter_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_chapter_num != null:
		_chapter_num_lbl.add_theme_font_override("font", _font_chapter_num)
	_chapter_num_lbl.add_theme_font_size_override("font_size", 24)
	_chapter_num_lbl.add_theme_color_override("font_color", Color(0.78, 0.19, 0.16, 0.96))
	_chapter_num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_chapter_num_lbl)

	# Garis tipis minimalis pemisah (1 garis saja, bersih ala Yakuza)
	_chapter_divider = ColorRect.new()
	_chapter_divider.custom_minimum_size = Vector2(180, 2)
	_chapter_divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_chapter_divider.color = Color(0.72, 0.16, 0.14, 0.85)
	_chapter_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_chapter_divider)

	# Baris 2: Nama Chapter besar & kuat (IM Fell English, putih tulang kontras)
	_chapter_title_lbl = Label.new()
	_chapter_title_lbl.text = "Pos Pengawasan Sektor IV"
	_chapter_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_chapter_title != null:
		_chapter_title_lbl.add_theme_font_override("font", _font_chapter_title)
	_chapter_title_lbl.add_theme_font_size_override("font_size", 54)
	_chapter_title_lbl.add_theme_color_override("font_color", Color(0.95, 0.93, 0.89, 1.0))
	_chapter_title_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_chapter_title_lbl.add_theme_constant_override("shadow_offset_x", 0)
	_chapter_title_lbl.add_theme_constant_override("shadow_offset_y", 3)
	_chapter_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_chapter_title_lbl)

	# === FASE 2: LAYAR HITAM KETERANGAN TEMPAT, TANGGAL & WAKTU ===
	_location_panel = Control.new()
	_location_panel.name = "LocationTimePanel"
	_location_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_location_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_location_panel)

	var loc_center: CenterContainer = CenterContainer.new()
	loc_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	loc_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_location_panel.add_child(loc_center)

	var loc_box: VBoxContainer = VBoxContainer.new()
	loc_box.alignment = BoxContainer.ALIGNMENT_CENTER
	loc_box.add_theme_constant_override("separation", 10)
	loc_box.custom_minimum_size = Vector2(740, 180)
	loc_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_center.add_child(loc_box)

	_loc_title_lbl = Label.new()
	_loc_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loc_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_location != null:
		_loc_title_lbl.add_theme_font_override("font", _font_location)
	_loc_title_lbl.add_theme_font_size_override("font_size", 26)
	_loc_title_lbl.add_theme_color_override("font_color", Color(0.94, 0.92, 0.87, 1.0))
	_loc_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_title_lbl)

	_loc_divider = ColorRect.new()
	_loc_divider.custom_minimum_size = Vector2(140, 1)
	_loc_divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_loc_divider.color = Color(0.75, 0.72, 0.66, 0.55)
	_loc_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_divider)

	_loc_date_lbl = Label.new()
	_loc_date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_location != null:
		_loc_date_lbl.add_theme_font_override("font", _font_location)
	_loc_date_lbl.add_theme_font_size_override("font_size", 20)
	_loc_date_lbl.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76, 0.94))
	_loc_date_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_date_lbl)

	_loc_time_lbl = Label.new()
	_loc_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_location != null:
		_loc_time_lbl.add_theme_font_override("font", _font_location)
	_loc_time_lbl.add_theme_font_size_override("font_size", 18)
	_loc_time_lbl.add_theme_color_override("font_color", Color(0.74, 0.74, 0.74, 0.88))
	_loc_time_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_time_lbl)

	_loc_note_lbl = Label.new()
	_loc_note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_location != null:
		_loc_note_lbl.add_theme_font_override("font", _font_location)
	_loc_note_lbl.add_theme_font_size_override("font_size", 14)
	_loc_note_lbl.add_theme_color_override("font_color", Color(0.64, 0.62, 0.58, 0.85))
	_loc_note_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_note_lbl)

	# Hint skip halus di pojok kanan bawah
	_skip_hint_lbl = Label.new()
	_skip_hint_lbl.text = "Sentuh layar / Spasi untuk lanjut"
	_skip_hint_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_hint_lbl.offset_left = -310
	_skip_hint_lbl.offset_right = -24
	_skip_hint_lbl.offset_top = -42
	_skip_hint_lbl.offset_bottom = -16
	_skip_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_location != null:
		_skip_hint_lbl.add_theme_font_override("font", _font_location)
	_skip_hint_lbl.add_theme_font_size_override("font_size", 12)
	_skip_hint_lbl.add_theme_color_override("font_color", Color(0.70, 0.70, 0.70, 0.48))
	_skip_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip_hint_lbl.visible = false
	_root.add_child(_skip_hint_lbl)

	# AudioStreamPlayer khusus narator kakek-kakek
	_narrator_player = AudioStreamPlayer.new()
	_narrator_player.name = "ChapterNarratorPlayer"
	_narrator_player.bus = "Master"
	add_child(_narrator_player)


func _process(delta: float) -> void:
	if _loading_active and _loading_spinner != null:
		_loading_angle = fmod(_loading_angle + delta * 4.8, TAU)
		_loading_spinner.set("angle", _loading_angle)
		_loading_spinner.queue_redraw()
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= SKIP_UNLOCK_SEC and _skip_hint_lbl != null and not _skip_hint_lbl.visible:
		_skip_hint_lbl.visible = true


func _input(event: InputEvent) -> void:
	if not _active or _elapsed < SKIP_UNLOCK_SEC:
		return
	var want_skip: bool = false
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		want_skip = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		want_skip = true
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_SPACE or kc == KEY_ENTER or kc == KEY_ESCAPE:
			want_skip = true
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var tc_jb: InputEventJoypadButton = event as InputEventJoypadButton
		GameManager.notify_gamepad_activity(true, tc_jb.device)
		if tc_jb.button_index == JOY_BUTTON_A or tc_jb.button_index == JOY_BUTTON_B or tc_jb.button_index == JOY_BUTTON_START or tc_jb.button_index == JOY_BUTTON_X:
			want_skip = true
	if want_skip:
		get_viewport().set_input_as_handled()
		_finish_immediately()


func show_loading() -> void:
	_stop_active_sequence()
	_loading_active = true
	_loading_angle = 0.0
	visible = true
	set_process(true)
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false
	_chapter_panel.visible = false
	_location_panel.visible = false
	_disclaimer_panel.visible = false
	if _loading_panel != null:
		_loading_panel.visible = true
	if _loading_spinner != null:
		_loading_spinner.queue_redraw()


func hide_loading() -> void:
	_loading_active = false
	if _loading_panel != null:
		_loading_panel.visible = false
	if not _active:
		visible = false
		set_process(false)


func play_fiction_disclaimer(on_complete: Callable = Callable()) -> void:
	_stop_active_sequence()
	hide_loading()

	_active = true
	_elapsed = 0.0
	_on_complete = on_complete
	visible = true
	set_process(true)
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false

	_chapter_panel.visible = false
	_location_panel.visible = false
	_disclaimer_panel.visible = true
	_disclaimer_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)

	_tween = create_tween()
	_tween.tween_interval(0.35)
	_tween.tween_property(_disclaimer_panel, "modulate:a", 1.0, 0.90).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(4.20)
	_tween.tween_property(_disclaimer_panel, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_interval(0.25)
	_tween.tween_callback(_complete_sequence)


func play_chapter_intro(chapter: GameManager.ChapterId, current_day: int = 1, hour_of_day: float = 13.0, on_complete: Callable = Callable()) -> void:
	var meta: Dictionary = get_chapter_meta(chapter, current_day, hour_of_day)
	_stop_active_sequence()

	_active = true
	_elapsed = 0.0
	_on_complete = on_complete
	visible = true
	set_process(true)
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false

	if _disclaimer_panel != null:
		_disclaimer_panel.visible = false
	# Setup teks Fase 1 (Minimalis Yakuza: CHAPTER X -> garis tipis -> Nama Chapter)
	_chapter_panel.visible = true
	_chapter_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_chapter_num_lbl.text = String(meta.get("num_text", "BAB 1"))
	_chapter_title_lbl.text = String(meta.get("title", "Wono Peteng"))
	_chapter_num_lbl.modulate.a = 0.0
	_chapter_divider.scale = Vector2(0.0, 1.0)
	_chapter_title_lbl.visible_ratio = 0.0
	_chapter_title_lbl.modulate.a = 0.0

	# Setup teks Fase 2 (Tempat, Tanggal & Waktu)
	_location_panel.visible = true
	_location_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_loc_title_lbl.text = String(meta.get("location", "Pos Sektor IV — Wono Peteng"))
	_loc_date_lbl.text = String(meta.get("date", get_date_for_day(1)))
	_loc_time_lbl.text = String(meta.get("time", "13:00 WIB"))
	_loc_note_lbl.visible = false
	_loc_divider.scale = Vector2(0.0, 1.0)

	# Putar voiceline narator kakek-kakek
	var voice_path: String = String(meta.get("voice", ""))
	var voice_dur: float = _play_narrator_voice(voice_path)
	var phase1_hold: float = clampf(voice_dur - 4.0, 3.0, 12.5) if voice_dur > 0.0 else 3.2

	# Rangkaian animasi Tween bersih & simpel ala Yakuza
	_tween = create_tween()
	_tween.tween_interval(0.25)
	# 1. Munculkan "CHAPTER X" + garis tipis merah
	_tween.tween_property(_chapter_num_lbl, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_chapter_divider, "scale:x", 1.0, 0.50).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# 2. Tulis nama chapter di bawahnya secara halus
	_tween.tween_property(_chapter_title_lbl, "modulate:a", 1.0, 0.35)
	_tween.parallel().tween_property(_chapter_title_lbl, "visible_ratio", 1.0, 1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 3. Tahan selaras dengan narasi kakek
	_tween.tween_interval(phase1_hold)
	# 4. Fade out teks Fase 1 di atas layar hitam
	_tween.tween_property(_chapter_panel, "modulate:a", 0.0, 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_interval(0.25)
	# 5. Fade in Fase 2: Keterangan Tempat, Tanggal & Waktu
	_tween.tween_property(_location_panel, "modulate:a", 1.0, 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_loc_divider, "scale:x", 1.0, 0.55).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(2.75)
	# 6. Fade out ke gameplay / cutscene
	_tween.tween_property(_root, "modulate:a", 0.0, 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_complete_sequence)


func play_location_card(location: String, date_str: String, time_str: String, note_str: String = "", on_complete: Callable = Callable()) -> void:
	_stop_active_sequence()

	_active = true
	_elapsed = 0.0
	_on_complete = on_complete
	visible = true
	set_process(true)
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false

	if _disclaimer_panel != null:
		_disclaimer_panel.visible = false
	_chapter_panel.visible = false
	_location_panel.visible = true
	_location_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_loc_title_lbl.text = location
	_loc_date_lbl.text = date_str
	_loc_time_lbl.text = time_str
	_loc_note_lbl.text = note_str
	_loc_note_lbl.visible = not note_str.is_empty()
	_loc_divider.scale = Vector2(0.0, 1.0)

	_tween = create_tween()
	_tween.tween_interval(0.20)
	_tween.tween_property(_location_panel, "modulate:a", 1.0, 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_loc_divider, "scale:x", 1.0, 0.55).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(2.60)
	_tween.tween_property(_location_panel, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_property(_root, "modulate:a", 0.0, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_complete_sequence)


func cancel() -> void:
	_stop_active_sequence()
	_active = false
	_loading_active = false
	if _loading_panel != null:
		_loading_panel.visible = false
	_on_complete = Callable()
	visible = false
	set_process(false)


func _play_narrator_voice(path: String) -> float:
	if _narrator_player == null or path.is_empty() or not ResourceLoader.exists(path):
		return 0.0
	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if stream == null:
		return 0.0
	_narrator_player.stop()
	_narrator_player.stream = stream
	var voice_linear: float = clampf(GameManager.audio_voice_vol, 0.0, 1.0)
	_narrator_player.volume_db = -80.0 if voice_linear <= 0.01 else (linear_to_db(voice_linear) + 0.5)
	_narrator_player.play()
	return stream.get_length()


func _stop_active_sequence() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	if _narrator_player != null and _narrator_player.playing:
		_narrator_player.stop()


func _finish_immediately() -> void:
	_stop_active_sequence()
	_complete_sequence()


func _complete_sequence() -> void:
	if not _active:
		return
	_active = false
	visible = false
	set_process(false)
	_tween = null
	if _narrator_player != null and _narrator_player.playing:
		_narrator_player.stop()
	var cb: Callable = _on_complete
	_on_complete = Callable()
	sequence_finished.emit()
	if cb.is_valid():
		cb.call()

class MinimalSpinner extends Control:
	var angle: float = 0.0
	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.38
		draw_arc(c, r, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.14), 2.0, true)
		draw_arc(c, r, angle, angle + PI * 1.15, 28, Color(0.92, 0.90, 0.86, 0.94), 2.2, true)
