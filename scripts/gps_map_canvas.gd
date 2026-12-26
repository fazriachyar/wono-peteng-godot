class_name GpsMapCanvas
extends Control

# Peta GPS Taktis 2D Detail untuk Smartphone Bima:
# Menampilkan jalan raya/jalur hutan, landmark, posisi & arah hadap Bima secara live,
# serta pin berdenyut + garis rute putus-putus menuju objektif aktif berikutnya.

var _player: PlayerController = null
var _pulse_time: float = 0.0
var _redraw_accum: float = 0.0
var _crt_overlay: ColorRect = null


func bind_player(p: PlayerController) -> void:
	_player = p


func _ready() -> void:
	custom_minimum_size = Vector2(260.0, 250.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crt_overlay = ColorRect.new()
	_crt_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crt_overlay.offset_left = 10.0
	_crt_overlay.offset_top = 10.0
	_crt_overlay.offset_right = -10.0
	_crt_overlay.offset_bottom = -34.0
	_crt_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crt_overlay.visible = false
	if ResourceLoader.exists("res://shaders/crt_static.gdshader"):
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = ResourceLoader.load("res://shaders/crt_static.gdshader") as Shader
		mat.set_shader_parameter("glitch_intensity", 0.90)
		_crt_overlay.material = mat
	else:
		_crt_overlay.color = Color(0.15, 0.16, 0.16, 0.96)
	var err_box: CenterContainer = CenterContainer.new()
	err_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	err_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crt_overlay.add_child(err_box)
	var err_panel: PanelContainer = PanelContainer.new()
	err_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var esb: StyleBoxFlat = StyleBoxFlat.new()
	esb.bg_color = Color(0.04, 0.03, 0.04, 0.84)
	esb.border_color = Color(0.95, 0.28, 0.24, 0.90)
	esb.set_border_width_all(1)
	esb.set_corner_radius_all(6)
	esb.content_margin_left = 12
	esb.content_margin_right = 12
	esb.content_margin_top = 8
	esb.content_margin_bottom = 8
	err_panel.add_theme_stylebox_override("panel", esb)
	err_box.add_child(err_panel)
	var err_vb: VBoxContainer = VBoxContainer.new()
	err_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	err_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	err_panel.add_child(err_vb)
	var err_t1: Label = Label.new()
	err_t1.text = "NO SIGNAL"
	err_t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	err_t1.add_theme_font_size_override("font_size", 18)
	err_t1.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28))
	err_vb.add_child(err_t1)
	var err_t2: Label = Label.new()
	err_t2.text = "GPS ERROR — HUTAN LARANGAN"
	err_t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	err_t2.add_theme_font_size_override("font_size", 11)
	err_t2.add_theme_color_override("font_color", Color(0.84, 0.87, 0.92))
	err_vb.add_child(err_t2)
	add_child(_crt_overlay)
	visibility_changed.connect(_on_visibility_changed)
	set_process(is_visible_in_tree())


func _on_visibility_changed() -> void:
	var vis: bool = is_visible_in_tree()
	set_process(vis)
	if vis:
		_redraw_accum = 0.10
		queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		set_process(false)
		return
	_pulse_time += delta
	_redraw_accum += delta
	if _redraw_accum >= 0.10:
		_redraw_accum = 0.0
		queue_redraw()


static func get_active_objective_target() -> Dictionary:
	var obj: Dictionary = QuestManager.get_active_objective_data()
	return {
		"name": str(obj.get("title", "Pos Sektor IV")),
		"pos": obj.get("target_pos", Vector2.ZERO) as Vector2,
	}


static func get_chapter_landmarks() -> Array[Dictionary]:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		return [
			{"name": "Gerbang Rel Selatan", "pos": Vector2(0.0, 68.0)},
			{"name": "Persembunyian Penyintas (Depo)", "pos": Vector2(-14.5, 2.2)},
			{"name": "Mobil Dinas Terperosok", "pos": Vector2(-16.5, 36.0)},
			{"name": "Depo Loko Tua", "pos": Vector2(-24.0, -4.0)},
			{"name": "Gerbong #1", "pos": Vector2(20.0, 8.0)},
			{"name": "Gerbong #2", "pos": Vector2(20.0, -16.0)},
			{"name": "Pos Jaga Rel & Tuas", "pos": Vector2(-11.5, -26.0)},
			{"name": "Terowongan Utara", "pos": Vector2(0.0, -74.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		return [
			{"name": "Lobi Pos Induk", "pos": Vector2(0.0, 8.6)},
			{"name": "Ruang Radio Pusat", "pos": Vector2(-8.2, 6.2)},
			{"name": "Ruang Rapat Lama", "pos": Vector2(7.6, 5.4)},
			{"name": "Ruang Arsip", "pos": Vector2(-8.2, -6.5)},
			{"name": "Gudang Peralatan", "pos": Vector2(8.5, -6.0)},
			{"name": "Gerbang Parkir Utara", "pos": Vector2(0.0, -46.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		return [
			{"name": "Gerbang Selatan", "pos": Vector2(0.0, 36.0)},
			{"name": "Pendopo & Altar Segel", "pos": Vector2(0.0, -1.8)},
			{"name": "Lentera Barat Daya", "pos": Vector2(-22.0, 13.0)},
			{"name": "Lentera Tenggara", "pos": Vector2(22.0, 13.0)},
			{"name": "Lentera Utara", "pos": Vector2(0.0, -25.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
		return [
			{"name": "Gerbang Selatan", "pos": Vector2(0.0, 56.0)},
			{"name": "Petilasan Barat (Beringin)", "pos": Vector2(-42.0, 10.0)},
			{"name": "Petilasan Tengah (Sumur)", "pos": Vector2(0.0, -8.0)},
			{"name": "Petilasan Timur (Altar)", "pos": Vector2(42.0, 10.0)},
			{"name": "Gerbang Pendopo Inti", "pos": Vector2(0.0, -64.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		return [
			{"name": "Gerbang Selatan & Gardu", "pos": Vector2(0.0, 68.0)},
			{"name": "Balai Desa Tua", "pos": Vector2(-2.0, 4.0)},
			{"name": "Langgar Tua (Barat)", "pos": Vector2(-46.0, -12.0)},
			{"name": "Warung/Gudang (Timur)", "pos": Vector2(48.0, -22.0)},
			{"name": "Sumur Tua Berlumut", "pos": Vector2(0.0, -34.0)},
			{"name": "Gerbang Segel Utara", "pos": Vector2(0.0, -74.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		return [
			{"name": "Mulut Gua Labirin", "pos": Vector2(0.0, 93.5)},
			{"name": "Pohon Tumbang Lengkung", "pos": Vector2(TerrainBuilder.ch2b_trail_x(64.0), 64.0)},
			{"name": "Ceruk Jamur Hutan", "pos": Vector2(-18.0, 54.0)},
			{"name": "Gubuk Patroli Tua", "pos": Vector2(TerrainBuilder.ch2b_trail_x(46.0) + 6.8, 46.0)},
			{"name": "Jembatan Gantung Jurang", "pos": Vector2(0.0, 0.0)},
			{"name": "Gapura Dukuh Sela", "pos": Vector2(0.0, -78.0)},
		]
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
			return [
				{"name": "Jalan Raya Kalirejo", "pos": Vector2(0.0, 22.0)},
				{"name": "Halte Bus Desa Kalirejo", "pos": Vector2(-4.2, 29.2)},
				{"name": "Warung Desa Kalirejo", "pos": Vector2(0.0, 36.2)},
			]
		if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
			return [
				{"name": "Kantor Dinas Kehutanan", "pos": Vector2(0.0, 0.0)},
				{"name": "Halaman & Bus Dinas", "pos": Vector2(0.0, 14.0)},
			]
		if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			return [
				{"name": "Jalur Naik ke Pos Sektor IV", "pos": Vector2(TerrainBuilder.ch1_mountain_trail_x(-87.0), -87.0)},
				{"name": "Jembatan Lembah Kali", "pos": Vector2(TerrainBuilder.ch1_mountain_trail_x(-8.0), -8.0)},
				{"name": "Punggung Bukit Selatan", "pos": Vector2(TerrainBuilder.ch1_mountain_trail_x(50.0), 50.0)},
				{"name": "Pintu Pematang Sawah Kalirejo", "pos": Vector2(TerrainBuilder.ch1_mountain_trail_x(87.0), 87.0)},
			]
		return [
			{"name": "Pos Sektor IV", "pos": Vector2(0.0, 0.0)},
			{"name": "Jalan Aspal KM 14", "pos": Vector2(0.0, 52.0)},
			{"name": "Kardus Paket Suplai", "pos": Vector2(4.4, 47.4)},
			{"name": "Patok Batas #1", "pos": Vector2(-26.0, 26.0)},
			{"name": "Patok Batas #2", "pos": Vector2(28.0, 12.0)},
			{"name": "Patok Batas #3", "pos": Vector2(-24.0, -40.0)},
			{"name": "Gerbang Hutan Larangan", "pos": Vector2(0.0, -78.0)},
		]
	return [
		{"name": "Gerbang Selatan (Jalan Keluar)", "pos": Vector2(0.0, -114.0)},
		{"name": "Catatan Pembalak", "pos": Vector2(TerrainBuilder.ch2_trail_x(-52.0) + 2.1, -52.0)},
		{"name": "Pohon Tumbang", "pos": Vector2(TerrainBuilder.ch2_trail_x(-10.0), -10.0)},
		{"name": "Lencana Pak Darma", "pos": Vector2(TerrainBuilder.ch2_trail_x(28.0) - 2.3, 28.0)},
		{"name": "Repeater HT", "pos": Vector2(TerrainBuilder.ch2_trail_x(64.0) + 2.8, 64.0)},
		{"name": "Gua Labirin Petilasan", "pos": Vector2(0.0, 96.0)},
		{"name": "Altar Buku Log", "pos": Vector2(0.0, 117.5)},
	]


func _world_to_map(wx: float, wz: float, map_rect: Rect2, is_ch2: bool) -> Vector2:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		var nx4s: float = clampf((wx + 90.0) / 180.0, 0.03, 0.97)
		var nz4s: float = clampf((wz + 90.0) / 175.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx4s * map_rect.size.x, map_rect.position.y + nz4s * map_rect.size.y)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		var nx5: float = clampf((wx + 72.0) / 144.0, 0.03, 0.97)
		var nz5: float = clampf((wz + 72.0) / 140.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx5 * map_rect.size.x, map_rect.position.y + nz5 * map_rect.size.y)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		var nx7: float = clampf((wx + 72.0) / 144.0, 0.03, 0.97)
		var nz7: float = clampf((wz + 72.0) / 144.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx7 * map_rect.size.x, map_rect.position.y + nz7 * map_rect.size.y)
	if int(GameManager.current_chapter) >= 6 and GameManager.current_chapter != GameManager.ChapterId.CHAPTER_2B:
		var nx4: float = clampf((wx + 65.0) / 130.0, 0.03, 0.97)
		var nz4: float = clampf((wz + 65.0) / 130.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx4 * map_rect.size.x, map_rect.position.y + nz4 * map_rect.size.y)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		# Chapter 2B Jalur Jurang Kabut: x in [-55..+55], z in [-90..+104] (Gapura Utara = -Z di atas)
		var nx2b: float = clampf((wx + 55.0) / 110.0, 0.03, 0.97)
		var nz2b: float = clampf((wz + 90.0) / 194.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx2b * map_rect.size.x, map_rect.position.y + nz2b * map_rect.size.y)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
		# Chapter 3 Dukuh Sela: x in [-92..+92], z in [-92..+84] (Utara = -Z di atas peta)
		var nx3: float = clampf((wx + 92.0) / 184.0, 0.03, 0.97)
		var nz3: float = clampf((wz + 92.0) / 176.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx3 * map_rect.size.x, map_rect.position.y + nz3 * map_rect.size.y)
	if not is_ch2:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
			var nxd: float = clampf((wx + 45.0) / 90.0, 0.03, 0.97)
			var nzd: float = clampf((wz - 4.0) / 52.0, 0.03, 0.97)
			return Vector2(map_rect.position.x + nxd * map_rect.size.x, map_rect.position.y + nzd * map_rect.size.y)
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
			var nxk: float = clampf((wx + 35.0) / 70.0, 0.03, 0.97)
			var nzk: float = clampf((wz + 35.0) / 70.0, 0.03, 0.97)
			return Vector2(map_rect.position.x + nxk * map_rect.size.x, map_rect.position.y + nzk * map_rect.size.y)
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			var nxm: float = clampf((wx + 55.0) / 110.0, 0.03, 0.97)
			var nzm: float = clampf((wz + 96.0) / 192.0, 0.03, 0.97)
			return Vector2(map_rect.position.x + nxm * map_rect.size.x, map_rect.position.y + nzm * map_rect.size.y)
		# Chapter 1: x in [-65..+65], z in [-92..+72] (Utara = -Z di atas peta)
		var nx: float = clampf((wx + 65.0) / 130.0, 0.03, 0.97)
		var nz: float = clampf((wz + 92.0) / 164.0, 0.03, 0.97)
		return Vector2(map_rect.position.x + nx * map_rect.size.x, map_rect.position.y + nz * map_rect.size.y)
	else:
		# Chapter 2: x in [-70..+70], z in [-124..+130] (Gua +Z di atas peta, Gerbang -Z di bawah)
		var nx: float = clampf((wx + 70.0) / 140.0, 0.03, 0.97)
		var nz: float = clampf(1.0 - ((wz + 124.0) / 254.0), 0.03, 0.97)
		return Vector2(map_rect.position.x + nx * map_rect.size.x, map_rect.position.y + nz * map_rect.size.y)


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	var pad: float = 10.0
	var map_rect: Rect2 = Rect2(pad, pad, maxf(10.0, size.x - pad * 2.0), maxf(10.0, size.y - 34.0))
	var is_ch2: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2)
	var ch2_map_blocked: bool = is_ch2 and not QuestManager.ch2_final_log_found
	var font: Font = ThemeDB.fallback_font

	# 1. Background peta taktis gelap monokrom + border tipis bersih
	draw_rect(rect, Color(0.04, 0.045, 0.055, 0.96), true)
	draw_rect(map_rect, Color(0.055, 0.062, 0.074, 1.0), true)
	draw_rect(map_rect, Color(0.82, 0.28, 0.24, 0.85) if ch2_map_blocked else Color(1.0, 1.0, 1.0, 0.20), false, 1.2)

	if _crt_overlay != null:
		_crt_overlay.visible = ch2_map_blocked

	# Khusus di Hutan Larangan (Chapter 2): GPS error total hingga Peta & Buku Log Terakhir ditemukan!
	if ch2_map_blocked:
		var blink: bool = fmod(_pulse_time, 1.1) < 0.72
		if font != null:
			var legend_y: float = size.y - 8.0
			var err_txt: String = "NO SIGNAL // GPS TERPUTUS DI HUTAN LARANGAN" if blink else "MENCARI SATELIT... [SINYAL ERROR]"
			draw_string(font, Vector2(pad, legend_y), err_txt, HORIZONTAL_ALIGNMENT_CENTER, size.x - pad * 2.0, 11, Color(0.96, 0.40, 0.36) if blink else Color(0.80, 0.83, 0.88))
		return

	# 2. Grid topografi taktis
	var grid_col: Color = Color(1.0, 1.0, 1.0, 0.08)
	for gx: int in range(1, 6):
		var x_pos: float = map_rect.position.x + map_rect.size.x * (float(gx) / 6.0)
		draw_line(Vector2(x_pos, map_rect.position.y), Vector2(x_pos, map_rect.end.y), grid_col, 1.0)
	for gy: int in range(1, 6):
		var y_pos: float = map_rect.position.y + map_rect.size.y * (float(gy) / 6.0)
		draw_line(Vector2(map_rect.position.x, y_pos), Vector2(map_rect.end.x, y_pos), grid_col, 1.0)

	# 3. Geografi utama (Jalan aspal / Jaringan desa / Jalur berliku / Gua)
	var is_ch3: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3)
	if is_ch3:
		var r_col: Color = Color(0.56, 0.46, 0.32, 0.85)
		var segs: Array = [
			[Vector2(0.0, 74.0), Vector2(0.0, -76.0)],
			[Vector2(0.0, 24.0), Vector2(-48.0, 18.0)],
			[Vector2(-48.0, 18.0), Vector2(-52.0, -16.0)],
			[Vector2(-52.0, -16.0), Vector2(-38.0, -42.0)],
			[Vector2(0.0, 16.0), Vector2(48.0, 10.0)],
			[Vector2(48.0, 10.0), Vector2(50.0, -24.0)],
			[Vector2(50.0, -24.0), Vector2(42.0, -48.0)],
			[Vector2(-46.0, -12.0), Vector2(-18.0, -30.0)],
			[Vector2(-18.0, -30.0), Vector2(0.0, -34.0)],
			[Vector2(0.0, -34.0), Vector2(20.0, -30.0)],
			[Vector2(20.0, -30.0), Vector2(48.0, -22.0)],
			[Vector2(0.0, 42.0), Vector2(-22.0, 42.0)],
			[Vector2(0.0, 38.0), Vector2(22.0, 38.0)],
		]
		for sg: Array in segs:
			draw_line(_world_to_map(sg[0].x, sg[0].y, map_rect, false), _world_to_map(sg[1].x, sg[1].y, map_rect, false), r_col, 2.6)
		var b_pos: Vector2 = _world_to_map(-2.0, 4.0, map_rect, false)
		draw_rect(Rect2(b_pos - Vector2(8.0, 6.0), Vector2(16.0, 12.0)), Color(0.46, 0.36, 0.24, 0.90), true)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_4:
		var rail_col: Color = Color(0.66, 0.56, 0.42, 0.92)
		draw_line(_world_to_map(0.0, 74.0, map_rect, false), _world_to_map(0.0, -78.0, map_rect, false), rail_col, 3.0)
		draw_line(_world_to_map(0.0, -4.0, map_rect, false), _world_to_map(-24.0, -4.0, map_rect, false), rail_col, 2.4)
		draw_line(_world_to_map(20.0, 16.0, map_rect, false), _world_to_map(20.0, -24.0, map_rect, false), rail_col, 2.4)
		var dp: Vector2 = _world_to_map(-24.0, -4.0, map_rect, false)
		draw_rect(Rect2(dp - Vector2(9.0, 12.0), Vector2(18.0, 24.0)), Color(0.36, 0.34, 0.30, 0.92), true)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
		var b_tl: Vector2 = _world_to_map(-12.0, -12.0, map_rect, false)
		var b_br: Vector2 = _world_to_map(12.0, 12.0, map_rect, false)
		draw_rect(Rect2(b_tl, b_br - b_tl), Color(0.30, 0.36, 0.38, 0.92), true)
		var p_tl: Vector2 = _world_to_map(-23.0, -46.0, map_rect, false)
		var p_br: Vector2 = _world_to_map(23.0, -12.0, map_rect, false)
		draw_rect(Rect2(p_tl, p_br - p_tl), Color(0.20, 0.24, 0.26, 0.72), true)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
		var c7: Vector2 = _world_to_map(0.0, 0.0, map_rect, false)
		var r7: float = (_world_to_map(42.0, 0.0, map_rect, false) - c7).x
		draw_circle(c7, r7, Color(0.20, 0.14, 0.14, 0.55))
		draw_arc(c7, r7, 0.0, TAU, 40, Color(0.86, 0.40, 0.30, 0.85), 1.4)
		var pd_tl: Vector2 = _world_to_map(-8.0, -8.0, map_rect, false)
		var pd_br: Vector2 = _world_to_map(8.0, 8.0, map_rect, false)
		draw_rect(Rect2(pd_tl, pd_br - pd_tl), Color(0.42, 0.32, 0.24, 0.92), true)
		draw_circle(_world_to_map(0.0, -7.2, map_rect, false), maxf(3.0, r7 * 0.07), Color(0.24, 0.32, 0.20, 0.95))
		var lit_col: Color = Color(1.0, 0.80, 0.32, 0.95)
		var unlit_col: Color = Color(0.48, 0.30, 0.20, 0.90)
		var l_pts: Array[Vector2] = [Vector2(-22.0, 13.0), Vector2(22.0, 13.0), Vector2(0.0, -25.0)]
		for lp_i: int in range(l_pts.size()):
			var lit: bool = QuestManager.ch7_lanterns_lit[lp_i]
			draw_circle(_world_to_map(l_pts[lp_i].x, l_pts[lp_i].y, map_rect, false), 4.5, lit_col if lit else unlit_col)
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
		var p6_s: Vector2 = _world_to_map(0.0, 56.0, map_rect, false)
		var p6_j: Vector2 = _world_to_map(0.0, 24.0, map_rect, false)
		var p6_c: Vector2 = _world_to_map(0.0, -8.0, map_rect, false)
		var p6_w: Vector2 = _world_to_map(-42.0, 10.0, map_rect, false)
		var p6_e: Vector2 = _world_to_map(42.0, 10.0, map_rect, false)
		var p6_n: Vector2 = _world_to_map(0.0, -64.0, map_rect, false)
		var bw_col: Color = Color(0.56, 0.44, 0.30, 0.90)
		draw_line(p6_s, p6_n, bw_col, 2.4)
		draw_line(p6_j, p6_w, bw_col, 2.0)
		draw_line(p6_j, p6_e, bw_col, 2.0)
		var patok_map_pts: Array[Vector2] = [p6_w, p6_c, p6_e]
		for pi6: int in range(3):
			var st6: String = QuestManager.ch6_patok_states[pi6]
			var col6: Color = Color(0.95, 0.52, 0.24, 0.92)
			if st6 == "broken":
				col6 = Color(0.96, 0.24, 0.22, 0.95)
			elif st6 == "reinforced":
				col6 = Color(0.42, 0.92, 0.58, 0.95)
			draw_circle(patok_map_pts[pi6], 5.0, col6)
		draw_circle(p6_n, 5.5, Color(0.98, 0.80, 0.34, 0.95) if QuestManager.is_ch6_patoks_done() else Color(0.50, 0.28, 0.26, 0.88))
	elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2B:
		# Jurang Kabut (z = -18..+18)
		var ch_tl: Vector2 = _world_to_map(-55.0, -18.0, map_rect, false)
		var ch_br: Vector2 = _world_to_map(55.0, 18.0, map_rect, false)
		draw_rect(Rect2(ch_tl, ch_br - ch_tl), Color(0.10, 0.16, 0.22, 0.80), true)
		draw_dashed_line(ch_tl, Vector2(ch_br.x, ch_tl.y), Color(0.50, 0.64, 0.76, 0.65), 1.4, 5.0)
		draw_dashed_line(Vector2(ch_tl.x, ch_br.y), ch_br, Color(0.50, 0.64, 0.76, 0.65), 1.4, 5.0)
		# Jalur setapak berliku selatan (z = 93.5..20.0) & utara (z = -20.0..-78.0)
		var s_pts: PackedVector2Array = PackedVector2Array()
		for si: int in range(20):
			var sz: float = lerpf(93.5, 20.0, float(si) / 19.0)
			s_pts.append(_world_to_map(TerrainBuilder.ch2b_trail_x(sz), sz, map_rect, false))
		draw_polyline(s_pts, Color(0.56, 0.46, 0.30, 0.90), 2.8, true)
		var n_pts: PackedVector2Array = PackedVector2Array()
		for ni: int in range(18):
			var nz: float = lerpf(-20.0, -78.0, float(ni) / 17.0)
			n_pts.append(_world_to_map(TerrainBuilder.ch2b_trail_x(nz), nz, map_rect, false))
		draw_polyline(n_pts, Color(0.56, 0.46, 0.30, 0.90), 2.8, true)
		# Jembatan Gantung Kayu (z = +19.5..-19.5)
		draw_line(_world_to_map(0.0, 19.5, map_rect, false), _world_to_map(0.0, -19.5, map_rect, false), Color(0.92, 0.68, 0.32, 0.98), 4.2)
		# Gapura Dukuh Sela di utara
		draw_circle(_world_to_map(0.0, -78.0, map_rect, false), 5.0, Color(0.96, 0.56, 0.24, 0.92))
	elif not is_ch2 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
		# Jalan Raya Desa Kalirejo (z = 22)
		var dr_l: Vector2 = _world_to_map(-44.0, 22.0, map_rect, false)
		var dr_r: Vector2 = _world_to_map(44.0, 22.0, map_rect, false)
		draw_line(dr_l, dr_r, Color(0.32, 0.35, 0.38, 0.95), 7.0)
		draw_dashed_line(dr_l, dr_r, Color(0.86, 0.80, 0.56, 0.75), 1.5, 6.0)
		# Halte & Warung Desa Kalirejo
		var halte_p: Vector2 = _world_to_map(-4.2, 29.2, map_rect, false)
		draw_rect(Rect2(halte_p - Vector2(6.0, 4.0), Vector2(12.0, 8.0)), Color(0.28, 0.44, 0.52, 0.90), true)
		var wrg_p: Vector2 = _world_to_map(0.0, 38.0, map_rect, false)
		draw_rect(Rect2(wrg_p - Vector2(12.0, 8.0), Vector2(24.0, 16.0)), Color(0.46, 0.36, 0.24, 0.92), true)
		draw_rect(Rect2(wrg_p - Vector2(12.0, 8.0), Vector2(24.0, 16.0)), Color(0.92, 0.78, 0.48, 0.90), false, 1.2)
	elif not is_ch2 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
		var kd_p: Vector2 = _world_to_map(0.0, 0.0, map_rect, false)
		draw_rect(Rect2(kd_p - Vector2(16.0, 11.0), Vector2(32.0, 22.0)), Color(0.30, 0.42, 0.38, 0.92), true)
		draw_rect(Rect2(kd_p - Vector2(16.0, 11.0), Vector2(32.0, 22.0)), Color(0.85, 0.78, 0.52, 0.90), false, 1.2)
		draw_line(_world_to_map(-30.0, 18.0, map_rect, false), _world_to_map(30.0, 18.0, map_rect, false), Color(0.32, 0.35, 0.38, 0.95), 6.0)
	elif not is_ch2 and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
		# Aliran kali pegunungan melintang di z = -8
		draw_line(_world_to_map(-50.0, -8.0, map_rect, false), _world_to_map(50.0, -8.0, map_rect, false), Color(0.22, 0.48, 0.62, 0.78), 5.0)
		# Jalan setapak berliku utara (-87) -> selatan (+87)
		var mt_pts: PackedVector2Array = PackedVector2Array()
		for mti: int in range(36):
			var mtz: float = lerpf(-87.0, 87.0, float(mti) / 35.0)
			mt_pts.append(_world_to_map(TerrainBuilder.ch1_mountain_trail_x(mtz), mtz, map_rect, false))
		draw_polyline(mt_pts, Color(0.62, 0.49, 0.32, 0.92), 3.0, true)
		# Jembatan kayu di lembah kali
		var bx_mt: float = TerrainBuilder.ch1_mountain_trail_x(-8.0)
		draw_line(_world_to_map(bx_mt, -14.5, map_rect, false), _world_to_map(bx_mt, -1.5, map_rect, false), Color(0.92, 0.70, 0.34, 0.98), 4.5)
	elif not is_ch2:
		# Jalan Raya Aspal KM 14 (z = 52)
		var r_left: Vector2 = _world_to_map(-62.0, 52.0, map_rect, false)
		var r_right: Vector2 = _world_to_map(62.0, 52.0, map_rect, false)
		draw_line(r_left, r_right, Color(0.32, 0.35, 0.38, 0.95), 7.0)
		draw_dashed_line(r_left, r_right, Color(0.86, 0.80, 0.56, 0.75), 1.5, 6.0)

		# Jalan setapak selatan ke Pos -> Utara ke Gerbang
		var p_south: Vector2 = _world_to_map(0.0, 59.5, map_rect, false)
		var p_pos: Vector2 = _world_to_map(0.0, 0.0, map_rect, false)
		var p_gate: Vector2 = _world_to_map(0.0, -78.0, map_rect, false)
		draw_line(p_south, p_pos, Color(0.56, 0.45, 0.30, 0.85), 3.0)
		draw_line(p_pos, p_gate, Color(0.46, 0.38, 0.25, 0.78), 2.5)

		# Footprint bangunan Pos Sektor IV
		var pos_rect: Rect2 = Rect2(p_pos - Vector2(9.0, 10.0), Vector2(18.0, 20.0))
		draw_rect(pos_rect, Color(0.24, 0.27, 0.32, 0.88), true)
		draw_rect(pos_rect, Color(1.0, 1.0, 1.0, 0.48), false, 1.2)
	else:
		# Jalur hutan berliku Chapter 2 (z = -114..82)
		var trail_pts: PackedVector2Array = PackedVector2Array()
		for step_i: int in range(40):
			var tz: float = lerpf(-114.0, 82.0, float(step_i) / 39.0)
			var tx: float = TerrainBuilder.ch2_trail_x(tz)
			trail_pts.append(_world_to_map(tx, tz, map_rect, true))
		draw_polyline(trail_pts, Color(0.52, 0.44, 0.30, 0.88), 3.0, true)

		# Footprint Gua Labirin Petilasan (x = -16..+16, z = 82..122)
		var c_tl: Vector2 = _world_to_map(-16.0, 122.0, map_rect, true)
		var c_br: Vector2 = _world_to_map(16.0, 82.0, map_rect, true)
		var cave_r: Rect2 = Rect2(c_tl, c_br - c_tl)
		draw_rect(cave_r, Color(0.24, 0.14, 0.16, 0.82), true)
		draw_rect(cave_r, Color(0.84, 0.36, 0.26, 0.85), false, 1.4)

	# 4. Titik Landmark
	var landmarks: Array[Dictionary] = get_chapter_landmarks()
	for lm: Dictionary in landmarks:
		var lp: Vector2 = lm["pos"] as Vector2
		var mp: Vector2 = _world_to_map(lp.x, lp.y, map_rect, is_ch2)
		draw_circle(mp, 2.8, Color(0.74, 0.78, 0.84, 0.82))

	# 5. Garis rute & Pin Objektif Berikutnya (clean monochrome pulse)
	var target_info: Dictionary = get_active_objective_target()
	var target_world: Vector2 = target_info["pos"] as Vector2
	var target_map: Vector2 = _world_to_map(target_world.x, target_world.y, map_rect, is_ch2)

	var p_world: Vector2 = Vector2.ZERO
	var p_yaw: float = 0.0
	if _player != null:
		p_world = Vector2(_player.global_position.x, _player.global_position.z)
		p_yaw = _player.rotation.y
	var p_map: Vector2 = _world_to_map(p_world.x, p_world.y, map_rect, is_ch2)

	draw_dashed_line(p_map, target_map, Color(0.92, 0.95, 0.99, 0.56), 1.5, 5.0)

	var pulse: float = 0.5 + 0.5 * sin(_pulse_time * 4.5)
	draw_arc(target_map, 6.0 + pulse * 6.5, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.72 - pulse * 0.45), 1.6)
	var diamond: PackedVector2Array = PackedVector2Array([
		target_map + Vector2(0.0, -6.0),
		target_map + Vector2(5.5, 0.0),
		target_map + Vector2(0.0, 6.0),
		target_map + Vector2(-5.5, 0.0),
	])
	draw_colored_polygon(diamond, Color(0.96, 0.98, 1.0, 1.0))

	# Label objektif di dekat pin
	if font != null:
		var lbl_pos: Vector2 = target_map + Vector2(8.0, 4.0)
		if lbl_pos.x > map_rect.end.x - 95.0:
			lbl_pos.x = target_map.x - 96.0
		draw_string(font, lbl_pos, str(target_info["name"]), HORIZONTAL_ALIGNMENT_LEFT, 92.0, 10, Color(0.95, 0.97, 1.0))

	# 6. Marker Pemain (Bima) + Kerucut Arah Pandang (FOV Cone) + Panah Live
	var fwd_world: Vector2 = Vector2(-sin(p_yaw), -cos(p_yaw))
	var map_dir: Vector2 = Vector2(fwd_world.x, -fwd_world.y if is_ch2 else fwd_world.y).normalized()
	var map_right: Vector2 = Vector2(-map_dir.y, map_dir.x)
	var cone_len: float = 26.0
	var cone_half_w: float = 12.5
	var fov_cone: PackedVector2Array = PackedVector2Array([
		p_map,
		p_map + map_dir * cone_len + map_right * cone_half_w,
		p_map + map_dir * (cone_len * 1.06),
		p_map + map_dir * cone_len - map_right * cone_half_w,
	])
	draw_colored_polygon(fov_cone, Color(0.86, 0.93, 1.0, 0.14))
	draw_circle(p_map, 8.5, Color(0.86, 0.93, 1.0, 0.16))
	var arrow: PackedVector2Array = PackedVector2Array([
		p_map + map_dir * 8.5,
		p_map - map_dir * 5.5 + map_right * 5.2,
		p_map - map_dir * 2.5,
		p_map - map_dir * 5.5 - map_right * 5.2,
	])
	draw_colored_polygon(arrow, Color(0.92, 0.96, 1.0, 1.0))

	# 7. Header zona, Kompas mini & Legenda bawah
	if font != null:
		var zone_lbl: String = _get_active_zone_title()
		draw_string(font, Vector2(map_rect.position.x + 6.0, map_rect.position.y + 13.0), zone_lbl, HORIZONTAL_ALIGNMENT_LEFT, map_rect.size.x - 32.0, 10, Color(0.82, 0.86, 0.91, 0.90))
		var compass_c: Vector2 = Vector2(map_rect.end.x - 13.0, map_rect.position.y + 14.0)
		draw_circle(compass_c, 8.5, Color(1.0, 1.0, 1.0, 0.10))
		draw_arc(compass_c, 8.5, 0.0, TAU, 18, Color(1.0, 1.0, 1.0, 0.28), 1.0)
		draw_string(font, Vector2(map_rect.end.x - 20.0, map_rect.position.y + 18.0), "U", HORIZONTAL_ALIGNMENT_CENTER, 14.0, 10, Color(0.96, 0.97, 0.99))
		var dist_m: float = p_world.distance_to(target_world)
		var legend_y: float = size.y - 8.0
		draw_string(font, Vector2(pad, legend_y), "▲ Bima   ◆ Target: %s (%.0fm)" % [str(target_info["name"]), dist_m], HORIZONTAL_ALIGNMENT_LEFT, size.x - pad * 2.0, 11, Color(0.86, 0.89, 0.93))


func _get_active_zone_title() -> String:
	match GameManager.current_chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
				return "DESA KALIREJO (BAB 1)"
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
				return "KANTOR DINAS KEHUTANAN (BAB 1)"
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				return "JALUR SETAPAK KALIREJO (BAB 1)"
			return "POS SEKTOR IV (BAB 1)"
		GameManager.ChapterId.CHAPTER_2B:
			return "JALUR JURANG KABUT (BAB 2B)"
		GameManager.ChapterId.CHAPTER_3:
			return "DUKUH SELA (BAB 3)"
		GameManager.ChapterId.CHAPTER_4:
			return "REL & DEPO TUA (BAB 4)"
		GameManager.ChapterId.CHAPTER_5:
			return "POS INDUK KEHUTANAN (BAB 5)"
		GameManager.ChapterId.CHAPTER_6:
			return "RAWA PAKU BUMI (BAB 6)"
		GameManager.ChapterId.CHAPTER_7:
			return "JANTUNG WONO PETENG (BAB 7)"
		_:
			return "WONO PETENG"
