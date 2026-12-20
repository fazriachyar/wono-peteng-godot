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
			"title": "BUKU LOG POS PENGAWASAN SEKTOR IV",
			"subtitle": "DINAS KEHUTANAN — PANDUAN TUGAS POLISI HUTAN (POLHUT)",
			"body": "Pemegang Tugas Sebelumnya: Darma Wijaya (NIP. 19640812-04)\nLokasi: Pos Sektor IV — Pinggir Hutan Wono Peteng\n\nBuku ini wajib dibaca setiap petugas baru sebelum memulai dinas malam. Seluruh prosedur jaga, perawatan alat pos, serta catatan anomali lapangan dicatat secara berurutan di halaman berikut.\n\n[i]\"Hutan ini bukan sekadar pepohonan dan kabut. Patuhi aturan pos bila ingin pulang dengan selamat.\"[/i] — Darma",
			"is_torn": false,
		},
		{
			"title": "SOP HARIAN POLISI HUTAN (1/2)",
			"subtitle": "PERAWATAN POS & LOGISTIK HARIAN",
			"body": "1. [b]GENSET & PENERANGAN:[/b] Periksa bahan bakar jerigen di gudang belakang. Nyalakan Genset sebelum pukul 18.00 WIB agar lampu pos dan pemancar Radio HT berfungsi normal.\n\n2. [b]PEMBERSIHAN JALUR POS:[/b] Gunakan Kapak Dinas untuk membersihkan dahan atau kayu tumbang di halaman pos agar akses evakuasi tetap terbuka.\n\n3. [b]KETAHANAN FISIK:[/b] Kelola stamina, kebutuhan makan (kopi dapur, buah berry, madu liar), serta cadangan baterai senter (getah pinus/resin) selama bertugas.",
			"is_torn": false,
		},
		{
			"title": "SOP HARIAN POLISI HUTAN (2/2)",
			"subtitle": "PROTOKOL RADIO HT & PATROLI BATAS",
			"body": "4. [b]PATROLI PATOK BATAS:[/b] Lakukan pengecekan rutin pada patok batas hutan di sisi barat, utara, dan timur sebelum senja turun.\n\n5. [b]LAPORAN MALAM RADIO HT:[/b] Hubungi Kepala Sektor (Pak Hendra) setiap malam lewat Radio HT di meja jaga untuk melaporkan kondisi pos dan gangguan cuaca.\n\n6. [b]LARANGAN KERAS:[/b] Jangan pernah membuka Gerbang Utara atau melangkah masuk ke kawasan Hutan Larangan setelah gelap, apapun suara yang terdengar dari balik kabut.",
			"is_torn": false,
		},
		{
			"title": "CATATAN LAPANGAN PAK DARMA",
			"subtitle": "ENTRI TERAKHIR — HARI KE-14 DINAS",
			"body": "Pukul 21.40 WIB — Kabut turun terlalu cepat dari arah utara. Lampu beranda sempat berkedip tiga kali padahal voltase genset stabil.\n\nPukul 22.15 WIB — Terdengar bunyi kentongan kayu dari balik Gerbang Utara. Tidak ada warga yang tinggal di dalam hutan sejak Dukuh Sela dikosongkan. Saat saya periksa beranda pagi harinya, ada jejak lumpur basah mengarah tepat ke depan pintu utama.",
			"is_torn": false,
		},
		{
			"title": "CATATAN LAPANGAN PAK DARMA",
			"subtitle": "ENTRI TERAKHIR — HARI KE-17 DINAS",
			"body": "Frekuensi Radio HT tidak lagi bersih. Setiap kali saya memanggil kantor pusat, sinyal terputus oleh suara kresek-kresek panjang — lalu ada suara yang menirukan panggilan saya sendiri dari arah pepohonan.\n\nSaya melaporkan temuan aneh dekat batas Dukuh Sela ke Pak Hendra, tetapi beliau menyuruh saya diam dan menyebut itu cuma halusinasi kelelahan. Ada sesuatu yang sengaja ditutupi dari arsip Sektor IV...",
			"is_torn": false,
		},
		{
			"title": "HALAMAN 19 — 21 SOBEK PAKSA!",
			"subtitle": "TIGA HALAMAN TERAKHIR HILANG — ROBEKAN KASAR",
			"body": "[color=#6a1b12][b](Tiga lembar terakhir buku log ini tampak direnggut paksa dengan tergesa-gesa. Hanya tersisa potongan pinggir kertas bergerigi dan sisa tinta terpotong...)[/b][/color]\n\n\"...JANGAN PERCAYA LAPORAN KAN—\"\n\"...SEGEL DUKUH SELA MULAI MELE—\"\n\"...KALAU KENTONGAN BERBUNYI TIGA KALI, JANGAN BUKA PIN—\"\n\n[i]Sisa sobekan kertas ini sepertinya disembunyikan Pak Darma di suatu tempat di dalam pos...[/i]",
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
	_close_btn.focus_mode = Control.FOCUS_NONE
	_close_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.24, 0.17, 0.11, 0.92), Color(0.55, 0.40, 0.24)))
	_close_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.32, 0.22, 0.14, 0.96), Color(0.75, 0.56, 0.34)))
	_close_btn.add_theme_color_override("font_color", Color(0.96, 0.90, 0.78))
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
	_prev_btn.focus_mode = Control.FOCUS_NONE
	_prev_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.24, 0.18, 0.12, 0.92), Color(0.55, 0.40, 0.24)))
	_prev_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.34, 0.24, 0.16, 0.96), Color(0.78, 0.58, 0.34)))
	_prev_btn.add_theme_color_override("font_color", Color(0.96, 0.90, 0.78))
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
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.46, 0.24, 0.10, 0.96), Color(0.86, 0.62, 0.30)))
	_next_btn.add_theme_stylebox_override("hover", _make_btn_style(Color(0.58, 0.30, 0.12, 1.0), Color(0.96, 0.76, 0.42)))
	_next_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.86))
	_next_btn.pressed.connect(_on_next_pressed)
	nav_hb.add_child(_next_btn)


func open_book(first_time: bool) -> void:
	_is_first_time = first_time
	_torn_reached = false
	_current_page = 0
	visible = true
	_render_page()
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -11.0, 0.08)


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
	_header_lbl.text = str(p.get("title", ""))
	_header_lbl.add_theme_color_override("font_color", Color(0.48, 0.08, 0.06) if is_torn else Color(0.16, 0.11, 0.06))
	_sub_lbl.text = str(p.get("subtitle", ""))
	_body_lbl.text = str(p.get("body", ""))
	_body_lbl.scroll_to_line(0)
	_page_num_lbl.text = "Halaman %d / %d" % [_current_page + 1, _pages.size()]
	_prev_btn.disabled = (_current_page <= 0)

	if is_last:
		_next_btn.text = "Periksa Sobekan" if _is_first_time else "Selesai Baca"
		_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.56, 0.14, 0.10, 0.96), Color(0.95, 0.56, 0.42)))
	else:
		_next_btn.text = "Berikutnya >"
		_next_btn.add_theme_stylebox_override("normal", _make_btn_style(Color(0.46, 0.24, 0.10, 0.96), Color(0.86, 0.62, 0.30)))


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
