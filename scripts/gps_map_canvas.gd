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
	err_t2.add_theme_color_override("font_color", Color(0.92, 0.84, 0.72))
	err_vb.add_child(err_t2)
	add_child(_crt_overlay)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_pulse_time += delta
		_redraw_accum += delta
		if _redraw_accum >= 0.10:
			_redraw_accum = 0.0
			queue_redraw()


static func get_active_objective_target() -> Dictionary:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		if GameManager.ch2_returned_to_post:
			return {"name": "Radio HT (Keputusan Akhir)", "pos": Vector2(-1.08, 2.45)}
		if not QuestManager.ch1_arrived_post:
			return {"name": "Pos Sektor IV", "pos": Vector2(0.0, 0.0)}
		if not QuestManager.ch1_day1_unpacked:
			return {"name": "Ransel Kamar Tidur", "pos": Vector2(2.35, -0.95)}
		if not QuestManager.ch1_logbook_read:
			return {"name": "Buku Log Pak Darma", "pos": Vector2(-3.05, 3.05)}
		if QuestManager.get_yard_log_count() < 3:
			var ylogs: Array[Vector2] = [Vector2(-3.8, 12.5), Vector2(4.6, 16.0), Vector2(-6.5, -1.5)]
			for i: int in range(3):
				if not QuestManager.ch1_yard_logs_cleared[i]:
					return {"name": "Kayu Tumbang Pos #%d" % (i + 1), "pos": ylogs[i]}
		if not QuestManager.ch1_day1_coffee_done:
			return {"name": "Kompor Kopi Dapur", "pos": Vector2(-2.55, -4.56)}
		if not QuestManager.ch1_fuel_collected:
			return {"name": "Jeriken Bensin (Gudang)", "pos": Vector2(6.2, -1.8)}
		if not QuestManager.ch1_genset_running and not QuestManager.ch1_day1_slept:
			return {"name": "Genset Belakang Pos", "pos": Vector2(0.0, -7.8)}
		if not QuestManager.ch1_day1_door_locked:
			return {"name": "Pintu Depan Pos", "pos": Vector2(0.0, 4.35)}
		if not QuestManager.ch1_day1_radio_done:
			return {"name": "Radio HT Pos", "pos": Vector2(-1.08, 2.45)}
		if not QuestManager.ch1_day1_slept:
			return {"name": "Ranjang Kamar Tidur", "pos": Vector2(3.45, -0.25)}
		if not QuestManager.ch1_day2_door_inspected:
			return {"name": "Pintu Depan (Jejak Lumpur)", "pos": Vector2(0.0, 4.35)}
		if not QuestManager.ch1_day2_coffee_done:
			return {"name": "Kompor Kopi Dapur", "pos": Vector2(-2.55, -4.56)}
		if QuestManager.get_patok_count() < 3:
			var patoks: Array[Vector2] = [Vector2(-26.0, 26.0), Vector2(28.0, 12.0), Vector2(-24.0, -40.0)]
			for i: int in range(3):
				if not QuestManager.ch1_patok_checked[i]:
					return {"name": "Patok Batas #%d" % (i + 1), "pos": patoks[i]}
		if QuestManager.get_patrol_log_count() < 2:
			var plogs: Array[Vector2] = [Vector2(-15.5, 19.5), Vector2(16.5, 8.5)]
			for i: int in range(2):
				if not QuestManager.ch1_patrol_logs_cleared[i]:
					return {"name": "Kayu Jalur Patroli #%d" % (i + 1), "pos": plogs[i]}
		if not QuestManager.ch1_day2_antenna_checked:
			return {"name": "Antena Radio Pos", "pos": Vector2(4.85, 2.2)}
		if not QuestManager.ch1_supply_collected:
			return {"name": "Kardus Paket Suplai", "pos": Vector2(4.4, 47.4)}
		if not QuestManager.ch1_day2_radio_done:
			return {"name": "Radio HT Pos", "pos": Vector2(-1.08, 2.45)}
		if not QuestManager.ch1_day2_slept:
			return {"name": "Ranjang Kamar Tidur", "pos": Vector2(3.45, -0.25)}
		if not QuestManager.ch1_day3_genset_checked:
			return {"name": "Genset Belakang Pos", "pos": Vector2(0.0, -7.8)}
		if not QuestManager.ch1_road_checked:
			return {"name": "Jalan Aspal Keluar", "pos": Vector2(14.5, 52.0)}
		if not QuestManager.ch1_day3_supplies_packed:
			return {"name": "Bekal Darurat Dapur", "pos": Vector2(2.4, -4.55)}
		if not QuestManager.ch1_torn_pages_found:
			return {"name": "Laci Nakas Kamar", "pos": Vector2(3.78, 2.98)}
		if not QuestManager.ch1_day3_radio_done:
			return {"name": "Radio HT (Panggilan Darurat)", "pos": Vector2(-1.08, 2.45)}
		return {"name": "Gerbang Hutan Larangan", "pos": Vector2(0.0, -78.0)}
	else:
		if GameManager.ch2_zone == GameManager.ForestZone.RIMBA_PEMBALAK and not QuestManager.ch2_clue_pembalak:
			return {"name": "Catatan Kamp Pembalak", "pos": Vector2(TerrainBuilder.ch2_trail_x(-6.0) + 6.8, -6.0)}
		if GameManager.ch2_zone == GameManager.ForestZone.JURANG_AKAR and not QuestManager.ch2_clue_jurang:
			return {"name": "Lencana Pak Darma", "pos": Vector2(TerrainBuilder.ch2_trail_x(18.0) - 2.3, 18.0)}
		if GameManager.ch2_zone == GameManager.ForestZone.RAWA_KABUT and not QuestManager.ch2_clue_rawa:
			return {"name": "Repeater HT Pak Darma", "pos": Vector2(TerrainBuilder.ch2_trail_x(24.0) + 2.6, 24.0)}
		if GameManager.ch2_cave_biome == int(GameManager.ch2_zone) and GameManager.ch2_cave_biome != 0 and not QuestManager.ch2_final_log_found:
			return {"name": "Altar Gua Labirin", "pos": Vector2(0.0, 117.5)}
		return {"name": "Gerbang Selatan", "pos": Vector2(0.0, -114.0)}


static func get_chapter_landmarks() -> Array[Dictionary]:
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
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
		{"name": "Gerbang Keluar", "pos": Vector2(0.0, -114.0)},
		{"name": "Catatan Pembalak", "pos": Vector2(TerrainBuilder.ch2_trail_x(-52.0) + 2.1, -52.0)},
		{"name": "Pohon Tumbang", "pos": Vector2(TerrainBuilder.ch2_trail_x(-10.0), -10.0)},
		{"name": "Lencana Pak Darma", "pos": Vector2(TerrainBuilder.ch2_trail_x(28.0) - 2.3, 28.0)},
		{"name": "Repeater HT", "pos": Vector2(TerrainBuilder.ch2_trail_x(64.0) + 2.8, 64.0)},
		{"name": "Gua Labirin Petilasan", "pos": Vector2(0.0, 96.0)},
		{"name": "Altar Buku Log", "pos": Vector2(0.0, 117.5)},
	]


func _world_to_map(wx: float, wz: float, map_rect: Rect2, is_ch2: bool) -> Vector2:
	if not is_ch2:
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
	var font: Font = ThemeDB.fallback_font

	# 1. Background peta taktis gelap + border
	draw_rect(rect, Color(0.04, 0.065, 0.075, 0.96), true)
	draw_rect(map_rect, Color(0.055, 0.095, 0.095, 1.0), true)
	draw_rect(map_rect, Color(0.68, 0.24, 0.20, 0.85) if is_ch2 else Color(0.24, 0.48, 0.44, 0.72), false, 1.5)

	if _crt_overlay != null:
		_crt_overlay.visible = is_ch2

	# Khusus di Hutan Larangan (Chapter 2): GPS error total — visual TV CRT kresek-kresek kehilangan sinyal!
	if is_ch2:
		var blink: bool = fmod(_pulse_time, 1.1) < 0.72
		if font != null:
			var legend_y: float = size.y - 8.0
			var err_txt: String = "NO SIGNAL // GPS TERPUTUS DI HUTAN LARANGAN" if blink else "MENCARI SATELIT... [SINYAL ERROR]"
			draw_string(font, Vector2(pad, legend_y), err_txt, HORIZONTAL_ALIGNMENT_CENTER, size.x - pad * 2.0, 11, Color(1.0, 0.42, 0.36) if blink else Color(0.95, 0.72, 0.42))
		return

	# 2. Grid topografi taktis
	var grid_col: Color = Color(0.16, 0.30, 0.28, 0.32)
	for gx: int in range(1, 6):
		var x_pos: float = map_rect.position.x + map_rect.size.x * (float(gx) / 6.0)
		draw_line(Vector2(x_pos, map_rect.position.y), Vector2(x_pos, map_rect.end.y), grid_col, 1.0)
	for gy: int in range(1, 6):
		var y_pos: float = map_rect.position.y + map_rect.size.y * (float(gy) / 6.0)
		draw_line(Vector2(map_rect.position.x, y_pos), Vector2(map_rect.end.x, y_pos), grid_col, 1.0)

	# 3. Geografi utama (Jalan aspal / Setapak / Jalur berliku / Gua)
	if not is_ch2:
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
		draw_rect(pos_rect, Color(0.32, 0.46, 0.36, 0.85), true)
		draw_rect(pos_rect, Color(0.85, 0.78, 0.52, 0.90), false, 1.2)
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
		draw_circle(mp, 3.0, Color(0.68, 0.78, 0.74, 0.85))

	# 5. Garis rute & Pin Objektif Berikutnya (berdenyut emas)
	var target_info: Dictionary = get_active_objective_target()
	var target_world: Vector2 = target_info["pos"] as Vector2
	var target_map: Vector2 = _world_to_map(target_world.x, target_world.y, map_rect, is_ch2)

	var p_world: Vector2 = Vector2.ZERO
	var p_yaw: float = 0.0
	if _player != null:
		p_world = Vector2(_player.global_position.x, _player.global_position.z)
		p_yaw = _player.rotation.y
	var p_map: Vector2 = _world_to_map(p_world.x, p_world.y, map_rect, is_ch2)

	draw_dashed_line(p_map, target_map, Color(0.98, 0.78, 0.30, 0.72), 1.6, 5.0)

	var pulse: float = 0.5 + 0.5 * sin(_pulse_time * 4.5)
	draw_arc(target_map, 6.0 + pulse * 6.0, 0.0, TAU, 24, Color(1.0, 0.76, 0.24, 0.78 - pulse * 0.45), 1.8)
	var diamond: PackedVector2Array = PackedVector2Array([
		target_map + Vector2(0.0, -6.0),
		target_map + Vector2(5.5, 0.0),
		target_map + Vector2(0.0, 6.0),
		target_map + Vector2(-5.5, 0.0),
	])
	draw_colored_polygon(diamond, Color(1.0, 0.80, 0.26, 1.0))

	# Label objektif di dekat pin
	if font != null:
		var lbl_pos: Vector2 = target_map + Vector2(8.0, 4.0)
		if lbl_pos.x > map_rect.end.x - 95.0:
			lbl_pos.x = target_map.x - 96.0
		draw_string(font, lbl_pos, str(target_info["name"]), HORIZONTAL_ALIGNMENT_LEFT, 92.0, 10, Color(1.0, 0.88, 0.48))

	# 6. Marker Pemain (Bima) + Panah Arah Hadap Live
	draw_circle(p_map, 9.0, Color(0.18, 0.85, 0.78, 0.20))
	var fwd_world: Vector2 = Vector2(-sin(p_yaw), -cos(p_yaw))
	var map_dir: Vector2 = Vector2(fwd_world.x, -fwd_world.y if is_ch2 else fwd_world.y).normalized()
	var map_right: Vector2 = Vector2(-map_dir.y, map_dir.x)
	var arrow: PackedVector2Array = PackedVector2Array([
		p_map + map_dir * 8.5,
		p_map - map_dir * 5.5 + map_right * 5.2,
		p_map - map_dir * 2.5,
		p_map - map_dir * 5.5 - map_right * 5.2,
	])
	draw_colored_polygon(arrow, Color(0.24, 0.96, 0.86, 1.0))

	# 7. Kompas mini & Legenda bawah
	if font != null:
		draw_string(font, Vector2(map_rect.end.x - 18.0, map_rect.position.y + 14.0), "U", HORIZONTAL_ALIGNMENT_CENTER, 14.0, 11, Color(0.95, 0.80, 0.45))
		var dist_m: float = p_world.distance_to(target_world)
		var legend_y: float = size.y - 8.0
		draw_string(font, Vector2(pad, legend_y), "▲ Bima   ◆ Target: %s (%.0fm)" % [str(target_info["name"]), dist_m], HORIZONTAL_ALIGNMENT_LEFT, size.x - pad * 2.0, 11, Color(0.84, 0.92, 0.88))
