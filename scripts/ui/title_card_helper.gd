class_name TitleCardHelper
extends CanvasLayer

# Helper Reusable Layar Hitam Transisi Chapter (Gaya Kaligrafi Yakuza + Narator Kakek)
# & Keterangan Tempat / Waktu / Tanggal (Awal Chapter & Bangun Tidur).
# - 100% berbasis Control + Tween native (ZERO generate Image/Texture saat runtime -> hemat memori & GPU Android)
# - Mengunci input pemain selama tampil dan mendukung skip halus setelah 1.6 detik.

signal sequence_finished()

const SKIP_UNLOCK_SEC: float = 1.6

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

# Fase 1: Layar Kaligrafi Chapter (gaya Yakuza)
var _chapter_panel: Control = null
var _ink_bar_top: ColorRect = null
var _ink_bar_bottom: ColorRect = null
var _ink_vertical_accent: ColorRect = null
var _chapter_num_lbl: Label = null
var _chapter_title_lbl: Label = null
var _chapter_ornament_lbl: Label = null

# Fase 2: Layar Keterangan Tempat, Tanggal & Waktu
var _location_panel: Control = null
var _loc_title_lbl: Label = null
var _loc_divider: ColorRect = null
var _loc_date_lbl: Label = null
var _loc_time_lbl: Label = null
var _loc_note_lbl: Label = null

var _skip_hint_lbl: Label = null
var _narrator_player: AudioStreamPlayer = null


func _ready() -> void:
	layer = 96
	visible = false
	_build_ui()


func is_active() -> bool:
	return _active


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
				"num_text": "CHAPTER 1",
				"title": "Pos Pengawasan Sektor IV",
				"location": "Halte Desa — Pos Pengawasan Sektor IV, Wono Peteng",
				"date": get_date_for_day(maxi(1, current_day)),
				"time": clock_str,
				"voice": "res://assets/audio/voices/voice_narrator_ch1.ogg",
			}
		GameManager.ChapterId.CHAPTER_2:
			return {
				"num_text": "CHAPTER 2",
				"title": "Hutan Larangan",
				"location": "Jalur Utara — Hutan Larangan Wono Peteng",
				"date": get_date_for_day(7),
				"time": "21:45 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch2.ogg",
			}
		GameManager.ChapterId.CHAPTER_3:
			return {
				"num_text": "CHAPTER 3",
				"title": "Desa Kosong Dukuh Sela",
				"location": "Gerbang Selatan — Dukuh Sela",
				"date": get_date_for_day(7),
				"time": "23:15 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch3.ogg",
			}
		GameManager.ChapterId.CHAPTER_4:
			return {
				"num_text": "CHAPTER 4",
				"title": "Stasiun Loko Tua",
				"location": "Jalur Rel Lori — Stasiun Loko Tua",
				"date": get_date_for_day(8),
				"time": "00:40 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch4.ogg",
			}
		GameManager.ChapterId.CHAPTER_5:
			return {
				"num_text": "CHAPTER 5",
				"title": "Pos Induk Kehutanan",
				"location": "Gedung Arsip Lama — Pos Induk Kehutanan",
				"date": get_date_for_day(8),
				"time": "02:10 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch5.ogg",
			}
		GameManager.ChapterId.CHAPTER_6:
			return {
				"num_text": "CHAPTER 6",
				"title": "Rawa Paku Bumi",
				"location": "Lingkar Tiga Patok — Rawa Paku Bumi",
				"date": get_date_for_day(8),
				"time": "03:25 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch6.ogg",
			}
		GameManager.ChapterId.CHAPTER_7:
			return {
				"num_text": "CHAPTER 7",
				"title": "Jantung Wono Peteng",
				"location": "Pendopo Altar Segel — Jantung Wono Peteng",
				"date": get_date_for_day(8),
				"time": "04:15 WIB",
				"voice": "res://assets/audio/voices/voice_narrator_ch7.ogg",
			}
	return {
		"num_text": "CHAPTER 1",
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

	# === FASE 1: YAKUZA CALLIGRAPHY CHAPTER CARD ===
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
	ch_box.add_theme_constant_override("separation", 14)
	ch_box.custom_minimum_size = Vector2(720, 220)
	ch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_center.add_child(ch_box)

	# Ornamen atas bergaya kaligrafi / cap tinta
	_chapter_ornament_lbl = Label.new()
	_chapter_ornament_lbl.text = "—  W O N O   P E T E N G  —"
	_chapter_ornament_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_ornament_lbl.add_theme_font_size_override("font_size", 15)
	_chapter_ornament_lbl.add_theme_color_override("font_color", Color(0.76, 0.16, 0.14, 0.92))
	_chapter_ornament_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_chapter_ornament_lbl)

	# Garis kuas merah darah atas (sweep horizontal ala Yakuza)
	_ink_bar_top = ColorRect.new()
	_ink_bar_top.custom_minimum_size = Vector2(460, 4)
	_ink_bar_top.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ink_bar_top.color = Color(0.78, 0.12, 0.10, 0.95)
	_ink_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_ink_bar_top)

	# Baris utama: aksen kuas vertikal + "CHAPTER X" besar & tegas
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 18)
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(title_row)

	_ink_vertical_accent = ColorRect.new()
	_ink_vertical_accent.custom_minimum_size = Vector2(7, 64)
	_ink_vertical_accent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ink_vertical_accent.color = Color(0.84, 0.14, 0.11, 1.0)
	_ink_vertical_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(_ink_vertical_accent)

	_chapter_num_lbl = Label.new()
	_chapter_num_lbl.text = "CHAPTER 1"
	_chapter_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_num_lbl.add_theme_font_size_override("font_size", 58)
	_chapter_num_lbl.add_theme_color_override("font_color", Color(0.96, 0.94, 0.89, 1.0))
	_chapter_num_lbl.add_theme_color_override("font_outline_color", Color(0.32, 0.04, 0.04, 0.95))
	_chapter_num_lbl.add_theme_constant_override("outline_size", 4)
	_chapter_num_lbl.add_theme_color_override("font_shadow_color", Color(0.65, 0.08, 0.07, 0.72))
	_chapter_num_lbl.add_theme_constant_override("shadow_offset_x", 4)
	_chapter_num_lbl.add_theme_constant_override("shadow_offset_y", 4)
	_chapter_num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(_chapter_num_lbl)

	# Nama Chapter di bawahnya (efek menulis kaligrafi via visible_ratio)
	_chapter_title_lbl = Label.new()
	_chapter_title_lbl.text = "Pos Pengawasan Sektor IV"
	_chapter_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_title_lbl.add_theme_font_size_override("font_size", 32)
	_chapter_title_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.76, 1.0))
	_chapter_title_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_chapter_title_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_chapter_title_lbl.add_theme_constant_override("shadow_offset_y", 3)
	_chapter_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_chapter_title_lbl)

	# Garis kuas bawah tipis
	_ink_bar_bottom = ColorRect.new()
	_ink_bar_bottom.custom_minimum_size = Vector2(320, 2)
	_ink_bar_bottom.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ink_bar_bottom.color = Color(0.72, 0.66, 0.56, 0.65)
	_ink_bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_box.add_child(_ink_bar_bottom)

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
	_loc_title_lbl.add_theme_font_size_override("font_size", 28)
	_loc_title_lbl.add_theme_color_override("font_color", Color(0.94, 0.92, 0.86, 1.0))
	_loc_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_title_lbl)

	_loc_divider = ColorRect.new()
	_loc_divider.custom_minimum_size = Vector2(260, 2)
	_loc_divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_loc_divider.color = Color(0.78, 0.20, 0.16, 0.85)
	_loc_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_divider)

	_loc_date_lbl = Label.new()
	_loc_date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loc_date_lbl.add_theme_font_size_override("font_size", 22)
	_loc_date_lbl.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76, 0.96))
	_loc_date_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_date_lbl)

	_loc_time_lbl = Label.new()
	_loc_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loc_time_lbl.add_theme_font_size_override("font_size", 20)
	_loc_time_lbl.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.92))
	_loc_time_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loc_box.add_child(_loc_time_lbl)

	_loc_note_lbl = Label.new()
	_loc_note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loc_note_lbl.add_theme_font_size_override("font_size", 15)
	_loc_note_lbl.add_theme_color_override("font_color", Color(0.68, 0.66, 0.62, 0.88))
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
	_skip_hint_lbl.add_theme_font_size_override("font_size", 13)
	_skip_hint_lbl.add_theme_color_override("font_color", Color(0.72, 0.72, 0.72, 0.55))
	_skip_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip_hint_lbl.visible = false
	_root.add_child(_skip_hint_lbl)

	# AudioStreamPlayer khusus narator kakek-kakek
	_narrator_player = AudioStreamPlayer.new()
	_narrator_player.name = "ChapterNarratorPlayer"
	_narrator_player.bus = "Master"
	add_child(_narrator_player)


func _process(delta: float) -> void:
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
	if want_skip:
		get_viewport().set_input_as_handled()
		_finish_immediately()


func play_chapter_intro(chapter: GameManager.ChapterId, current_day: int = 1, hour_of_day: float = 13.0, on_complete: Callable = Callable()) -> void:
	var meta: Dictionary = get_chapter_meta(chapter, current_day, hour_of_day)
	_stop_active_sequence()

	_active = true
	_elapsed = 0.0
	_on_complete = on_complete
	visible = true
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false

	# Setup teks Fase 1 (Kaligrafi Yakuza)
	_chapter_panel.visible = true
	_chapter_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_chapter_num_lbl.text = String(meta.get("num_text", "CHAPTER 1"))
	_chapter_title_lbl.text = String(meta.get("title", "Wono Peteng"))
	_chapter_num_lbl.visible_ratio = 0.0
	_chapter_title_lbl.visible_ratio = 0.0
	_chapter_ornament_lbl.modulate.a = 0.0
	_ink_bar_top.scale = Vector2(0.0, 1.0)
	_ink_bar_bottom.scale = Vector2(0.0, 1.0)
	_ink_vertical_accent.scale = Vector2(1.0, 0.0)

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
	var phase1_hold: float = clampf(voice_dur - 4.2, 3.2, 12.5) if voice_dur > 0.0 else 3.4

	# Putar SFX dramatis tipis saat cap kuas masuk
	AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -10.0, 0.02)

	# Rangkaian animasi Tween bersih (Fase 1 -> Fade -> Fase 2 -> Fade Out)
	_tween = create_tween()
	# 1. Sweep garis kuas & aksen vertikal ala Yakuza
	_tween.tween_property(_ink_bar_top, "scale:x", 1.0, 0.48).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_ink_vertical_accent, "scale:y", 1.0, 0.42).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_chapter_ornament_lbl, "modulate:a", 1.0, 0.55)
	# 2. Tulis kaligrafi "CHAPTER X"
	_tween.tween_property(_chapter_num_lbl, "visible_ratio", 1.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 3. Tulis kaligrafi nama chapter di bawahnya + garis bawah
	_tween.tween_property(_chapter_title_lbl, "visible_ratio", 1.0, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_ink_bar_bottom, "scale:x", 1.0, 0.70).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# 4. Tahan selaras dengan narasi kakek
	_tween.tween_interval(phase1_hold)
	# 5. Fade out teks Fase 1 di atas layar hitam
	_tween.tween_property(_chapter_panel, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_interval(0.25)
	# 6. Fade in Fase 2: Keterangan Tempat, Tanggal & Waktu di layar hitam berikutnya
	_tween.tween_property(_location_panel, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_loc_divider, "scale:x", 1.0, 0.60).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(2.85)
	# 7. Fade out ke gameplay / cutscene
	_tween.tween_property(_root, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_complete_sequence)


func play_location_card(location: String, date_str: String, time_str: String, note_str: String = "", on_complete: Callable = Callable()) -> void:
	_stop_active_sequence()

	_active = true
	_elapsed = 0.0
	_on_complete = on_complete
	visible = true
	_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_skip_hint_lbl.visible = false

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
	_on_complete = Callable()
	visible = false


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
	_tween = null
	if _narrator_player != null and _narrator_player.playing:
		_narrator_player.stop()
	var cb: Callable = _on_complete
	_on_complete = Callable()
	sequence_finished.emit()
	if cb.is_valid():
		cb.call()
