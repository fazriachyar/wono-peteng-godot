class_name Ch5Builder
extends RefCounted

# Builder lengkap Chapter 5 — Pos Induk Kehutanan & Gudang Arsip Lama (~140x140 m)
# - Gedung indoor tua era 80-an: Lobi & Meja Piket, Ruang Radio Pusat (Pak Hendra),
#   Ruang Rapat Lama (kunci arsip), Ruang Arsip Terkunci (Berkas 1966), Gudang Peralatan (baterai & P3K)
# - Seluruh 6 pintu ruangan menggunakan DoorInteractable dengan bukaan bersih 1.56 m
# - Hemat performa GLES3: tepat 3 OmniLight3D indoor (padam saat Blackout) + MultiMesh pagar parkir


static func build(world_root: Node3D) -> void:
	build_hq_complex(world_root, false)


static func build_hq_complex(world_root: Node3D, is_ch1_day_mode: bool) -> Dictionary:
	var hq_root: Node3D = Node3D.new()
	hq_root.name = "Ch5HQRoot"
	world_root.add_child(hq_root)

	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var fy: float = base_y + 0.32
	var refs: Dictionary = {
		"hq_lights": [],
	}

	# Material PBR terkalibrasi ACES (adaptif siang Desa Kalirejo/Kantor Dinas & malam Chapter 5)
	var office_wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_office_plaster_80s.jpg",
		"res://assets/textures/ch5_office_wall.png",
		Color(0.64, 0.63, 0.59) if is_ch1_day_mode else Color(0.76, 0.74, 0.70), 0.90, 0.0, Vector3(0.45, 0.45, 1.0), true
	)
	var tile_floor_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_ceramic_tile_80s.jpg",
		"res://assets/textures/ch5_tile_floor.png",
		Color(0.58, 0.58, 0.55) if is_ch1_day_mode else Color(0.72, 0.72, 0.68), 0.48, 0.06, Vector3(0.55, 0.55, 1.0), true
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/wood_teak.png",
		"res://assets/textures/furniture_table_wood.png",
		Color(0.64, 0.58, 0.52) if is_ch1_day_mode else Color(0.76, 0.68, 0.60), 0.74, 0.0, Vector3(1.8, 1.8, 1.0), true,
		"res://assets/textures/wood_teak_normal.png",
		"res://assets/textures/furniture_table_wood_normal.png"
	)
	var door_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_door_wood.png",
		"res://assets/textures/village_door_wood.png",
		Color(0.62, 0.54, 0.46) if is_ch1_day_mode else Color(0.74, 0.65, 0.56), 0.80, 0.0, Vector3.ONE
	)
	var metal_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_metal_cabinet.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.66, 0.68, 0.65) if is_ch1_day_mode else Color(0.76, 0.78, 0.74), 0.60, 0.46, Vector3(1.2, 1.2, 1.0), true,
		"",
		"res://assets/textures/rusted_metal_normal.png"
	)
	var jeep_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_service_jeep_paint.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.68, 0.70, 0.66) if is_ch1_day_mode else Color(0.78, 0.80, 0.76), 0.54, 0.34, Vector3(1.2, 1.2, 1.0), true
	)
	var asphalt_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/asphalt_road.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.32, 0.33, 0.34) if is_ch1_day_mode else Color(0.44, 0.45, 0.46), 0.88, 0.0, Vector3(0.35, 0.35, 1.0), true,
		"res://assets/textures/asphalt_road_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.68, 0.70, 0.64), 0.94, 0.0, Vector3(2.0, 2.0, 1.0), true
	)
	var dark_trim_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/pbr_props/prop_rusted_iron.png", "",
		Color(0.45, 0.48, 0.46), 0.78, 0.35, Vector3(1.6, 1.6, 1.6), true,
		"res://assets/textures/pbr_props/prop_rusted_iron_normal.png"
	)
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.16, 0.22, 0.24, 0.44)
	glass_mat.roughness = 0.24
	glass_mat.metallic = 0.04
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	var paper_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/pbr_props/prop_aged_paper_enamel.png", "",
		Color(0.92, 0.88, 0.78), 0.88, 0.0, Vector3(2.0, 2.0, 2.0), true,
		"res://assets/textures/pbr_props/prop_aged_paper_enamel_normal.png"
	)
	var key_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/pbr_props/prop_aged_bronze_brass.png", "",
		Color(0.98, 0.86, 0.52), 0.36, 0.72, Vector3(2.0, 2.0, 2.0), true,
		"res://assets/textures/pbr_props/prop_aged_bronze_brass_normal.png"
	)
	var doc_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/pbr_props/prop_aged_paper_enamel.png", "",
		Color(0.90, 0.82, 0.66), 0.88, 0.0, Vector3(2.0, 2.0, 2.0), true,
		"res://assets/textures/pbr_props/prop_aged_paper_enamel_normal.png"
	)
	var supply_batt_mat: StandardMaterial3D = StandardMaterial3D.new()
	supply_batt_mat.albedo_color = Color(0.22, 0.52, 0.78)
	supply_batt_mat.roughness = 0.45
	var supply_med_mat: StandardMaterial3D = StandardMaterial3D.new()
	supply_med_mat.albedo_color = Color(0.86, 0.20, 0.18)
	supply_med_mat.roughness = 0.52
	var neon_glow_mat: StandardMaterial3D = StandardMaterial3D.new()
	neon_glow_mat.albedo_color = Color(0.98, 0.96, 0.86)
	neon_glow_mat.emission_enabled = true
	neon_glow_mat.emission = Color(1.0, 0.94, 0.78)
	neon_glow_mat.emission_energy_multiplier = 2.0
	var furn_overrides: Dictionary = {
		"wood": wood_mat,
		"metal": metal_mat,
		"dark": dark_trim_mat,
		"glass": glass_mat,
		"paper": paper_mat,
		"jeep": jeep_mat,
		"glow": neon_glow_mat,
	}

	# === 1. STRUKTUR GEDUNG POS INDUK (x: -12..12, z: -12..12, tinggi 3.4m) ===
	var bldg: Node3D = Node3D.new()
	bldg.name = "Ch5MainBuilding"
	bldg.position = Vector3(0.0, base_y, 0.0)
	hq_root.add_child(bldg)

	# Lantai keramik tua + atap beton/seng + ramp masuk selatan & utara agar mulus tanpa nyangkut
	ChapterHelpers.spawn_box(bldg, "MainFloor", Vector3(0.0, 0.16, 0.0), Vector3(24.4, 0.32, 24.4), tile_floor_mat, true)
	ChapterHelpers.spawn_box(bldg, "MainRoof", Vector3(0.0, 3.82, 0.0), Vector3(25.8, 0.22, 25.8), metal_mat, true)
	WorldBuilder._spawn_walkable_ramp(bldg, "SouthEntranceRamp", Vector3(0.0, -0.04, 14.8), Vector3(0.0, 0.33, 12.1), 3.6)
	WorldBuilder._spawn_walkable_ramp(bldg, "NorthExitRamp", Vector3(0.0, -0.04, -14.2), Vector3(0.0, 0.33, -12.1), 3.4)

	var h_wall: float = 3.42
	var wy: float = 0.32 + h_wall * 0.5

	# Dinding Luar Selatan & Utara dengan bukaan jendela nyata (x = ±7.8, ±4.4; y ∈ [1.45..2.59]) + bukaan pintu x ∈ [-0.78..+0.78]
	_spawn_wall_with_window_openings(bldg, "WallSouthL", -12.0, -0.78, 12.0, false, [-7.8, -4.4], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)
	_spawn_wall_with_window_openings(bldg, "WallSouthR", 0.78, 12.0, 12.0, false, [4.4, 7.8], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)
	ChapterHelpers.spawn_wall(bldg, "WallSouthHdr", Vector3(0.0, 0.32 + 2.86, 12.0), 1.56, 1.12, 0.28, 0.0, office_wall_mat, true)

	_spawn_wall_with_window_openings(bldg, "WallNorthL", -12.0, -0.78, -12.0, false, [-7.8, -4.4], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)
	_spawn_wall_with_window_openings(bldg, "WallNorthR", 0.78, 12.0, -12.0, false, [4.4, 7.8], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)
	ChapterHelpers.spawn_wall(bldg, "WallNorthHdr", Vector3(0.0, 0.32 + 2.86, -12.0), 1.56, 1.12, 0.28, 0.0, office_wall_mat, true)

	# Dinding Luar Barat & Timur dengan bukaan jendela nyata (z = -6.5, +6.0)
	_spawn_wall_with_window_openings(bldg, "WallWest", -12.0, 12.0, -12.0, true, [-6.5, 6.0], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)
	_spawn_wall_with_window_openings(bldg, "WallEast", -12.0, 12.0, 12.0, true, [-6.5, 6.0], 1.36, 1.45, 2.59, 0.32, h_wall, 0.28, office_wall_mat)

	# Sekat pemisah Barat/Timur sepanjang z = 0.0 (antara Radio↔Arsip & Rapat↔Gudang)
	ChapterHelpers.spawn_wall(bldg, "MidDividerWest", Vector3(-7.5, wy, 0.0), 9.0, h_wall, 0.24, 0.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "MidDividerEast", Vector3(7.5, wy, 0.0), 9.0, h_wall, 0.24, 0.0, office_wall_mat, true)

	# Dinding Koridor Kiri (x = -3.0) & Kanan (x = +3.0) dengan bukaan bersih 1.56 m:
	# Selatan [5.00..6.56] & Utara [-6.06..-4.50]
	for side_x: float in [-3.0, 3.0]:
		var tag: String = "W" if side_x < 0.0 else "E"
		ChapterHelpers.spawn_wall(bldg, "Corr_%s_S" % tag, Vector3(side_x, wy, 9.28), 5.44, h_wall, 0.24, 90.0, office_wall_mat, true)
		ChapterHelpers.spawn_wall(bldg, "Corr_%s_M" % tag, Vector3(side_x, wy, 0.25), 9.50, h_wall, 0.24, 90.0, office_wall_mat, true)
		ChapterHelpers.spawn_wall(bldg, "Corr_%s_N" % tag, Vector3(side_x, wy, -9.03), 5.94, h_wall, 0.24, 90.0, office_wall_mat, true)
		ChapterHelpers.spawn_wall(bldg, "Corr_%s_HdrS" % tag, Vector3(side_x, 0.32 + 2.86, 5.78), 1.56, 1.12, 0.24, 90.0, office_wall_mat, true)
		ChapterHelpers.spawn_wall(bldg, "Corr_%s_HdrN" % tag, Vector3(side_x, 0.32 + 2.86, -5.28), 1.56, 1.12, 0.24, 90.0, office_wall_mat, true)

	# === 2. SELURUH 6 PINTU RUANGAN (DoorInteractable, width 1.44m di bukaan 1.56m) ===
	var main_entrance_door: DoorInteractable = ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5MainEntranceDoor", "Pintu Utama Kantor Dinas" if is_ch1_day_mode else "Pintu Utama Pos Induk",
		Vector3(-0.72, 0.32, 12.0), 1.44, 2.28, 0.0, -95.0, door_mat, wood_mat
	)
	var north_exit_door: DoorInteractable = ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5NorthExitDoor", "Pintu Parkir Utara",
		Vector3(-0.72, 0.32, -12.0), 1.44, 2.28, 0.0, 95.0, door_mat, wood_mat
	)
	if is_ch1_day_mode:
		main_entrance_door.required_unlock_action = "ch1_day5_office"
		main_entrance_door.set_meta("is_office_main_entrance", true)
		north_exit_door.required_unlock_action = "ch1_day5_office"
		if GameManager.current_day < 5:
			var closed_paper_mat: StandardMaterial3D = StandardMaterial3D.new()
			closed_paper_mat.albedo_color = Color(0.86, 0.82, 0.72)
			closed_paper_mat.roughness = 0.92
			ChapterHelpers.spawn_box(bldg, "Day4ClosedPaper", Vector3(0.0, 1.72, 12.11), Vector3(0.58, 0.34, 0.015), closed_paper_mat, false)
			var closed_lbl: Label3D = Label3D.new()
			closed_lbl.name = "Day4ClosedNotice"
			closed_lbl.text = "KANTOR DINAS TUTUP\nJADWAL KUNJUNGAN: HARI 5"
			closed_lbl.font_size = 18
			closed_lbl.pixel_size = 0.0020
			closed_lbl.modulate = Color(0.14, 0.11, 0.08)
			closed_lbl.outline_size = 0
			closed_lbl.position = Vector3(0.0, 1.72, 12.125)
			bldg.add_child(closed_lbl)
	ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5RadioRoomDoor", "Pintu Ruang Radio Pusat",
		Vector3(-3.0, 0.32, 6.44), 1.44, 2.28, PI * 0.5, 95.0, door_mat, wood_mat
	)
	ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5MeetingRoomDoor", "Pintu Ruang Rapat Lama",
		Vector3(3.0, 0.32, 6.44), 1.44, 2.28, PI * 0.5, -95.0, door_mat, wood_mat
	)
	var archive_door: DoorInteractable = ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5ArchiveRoomDoor", "Pintu Ruang Arsip",
		Vector3(-3.0, 0.32, -4.62), 1.44, 2.28, PI * 0.5, 95.0, door_mat, wood_mat
	)
	archive_door.required_unlock_action = "" if is_ch1_day_mode else "ch5_archive_key"
	ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5StorageRoomDoor", "Pintu Gudang Peralatan",
		Vector3(3.0, 0.32, -4.62), 1.44, 2.28, PI * 0.5, -95.0, door_mat, wood_mat
	)

	# === 3. PERABOTAN BLENDER (.GLB), ARSITEKTUR & OBJEK TIAP RUANGAN ===
	# Kanopi teras depan, pilaster sudut, jendela berkisi, & lampu neon gantung era 80-an
	ChapterHelpers.spawn_box(bldg, "EntranceCanopy", Vector3(0.0, 3.12, 13.55), Vector3(5.6, 0.22, 3.2), metal_mat, false)
	for cx_p: float in [-2.4, 2.4]:
		ChapterHelpers.spawn_box(bldg, "CanopyPost_%d" % int(cx_p * 10), Vector3(cx_p, 1.60, 14.8), Vector3(0.24, 3.0, 0.24), dark_trim_mat, true)
	for wx_p: float in [-7.8, -4.4, 4.4, 7.8]:
		ChapterHelpers.spawn_glb(bldg, "WinSouth_%d" % int(wx_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(wx_p, 2.02, 12.0), Vector3.ZERO, Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "WinNorth_%d" % int(wx_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(wx_p, 2.02, -12.0), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	for wz_p: float in [-6.5, 6.0]:
		ChapterHelpers.spawn_glb(bldg, "WinWest_%d" % int(wz_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(-12.0, 2.02, wz_p), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "WinEast_%d" % int(wz_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(12.0, 2.02, wz_p), Vector3(0.0, 90.0, 0.0), Vector3.ONE, furn_overrides)
	for px_c: float in [-12.0, -6.0, 6.0, 12.0]:
		ChapterHelpers.spawn_box(bldg, "PilasterS_%d" % int(px_c), Vector3(px_c, wy, 12.10), Vector3(0.38, h_wall, 0.14), dark_trim_mat, false)
		ChapterHelpers.spawn_box(bldg, "PilasterN_%d" % int(px_c), Vector3(px_c, wy, -12.10), Vector3(0.38, h_wall, 0.14), dark_trim_mat, false)
	for lp_v: Vector3 in [Vector3(0.0, 3.55, 7.5), Vector3(0.0, 3.55, -3.5), Vector3(-7.5, 3.55, 6.0), Vector3(7.6, 3.55, 5.4), Vector3(-7.5, 3.55, -6.0)]:
		ChapterHelpers.spawn_glb(bldg, "NeonFix_%d_%d" % [int(lp_v.x), int(lp_v.z)], "res://assets/models/ch5/ch5_neon_fixture.glb", lp_v, Vector3.ZERO, Vector3.ONE, furn_overrides)

	# A. Lobi & Meja Piket (Blender ch5_reception_desk.glb + kursi + papan peta)
	ChapterHelpers.spawn_glb(bldg, "LobbyDutyDeskModel", "res://assets/models/ch5/ch5_reception_desk.glb", Vector3(-1.55, 0.32, 8.6), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "LobbyDutyDeskCol", Vector3(-1.55, 0.72, 8.6), Vector3(1.85, 0.85, 0.85))
	ChapterHelpers.spawn_glb(bldg, "LobbyChairModel", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-2.35, 0.32, 7.65), Vector3(0.0, 25.0, 0.0), Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "LobbyMapBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(2.82, 2.05, 8.8), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5LobbyLedgerObj", "Baca Buku Register Mutasi 1996", "ch5_clue_lobby_ledger",
			Vector3(-1.55, 1.20, 8.6), Vector3(0.46, 0.14, 0.34), doc_mat, true, false
		)
		if ResourceLoader.exists("res://assets/textures/ch5_ledger_1996.png"):
			var led_mat: StandardMaterial3D = StandardMaterial3D.new()
			led_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch5_ledger_1996.png") as Texture2D
			led_mat.roughness = 0.85
			led_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var led_q: MeshInstance3D = WorldBuilder._spawn_textured_quad(bldg, "Ch5LobbyLedgerFace", Vector3(-1.55, 1.275, 8.6), Vector2(0.44, 0.33), 0.0, led_mat)
			led_q.rotation_degrees.x = -90.0

	# B. Ruang Radio Pusat (Pak Hendra bersembunyi! Blender console & telecom rack)
	ChapterHelpers.spawn_glb(bldg, "RadioConsoleModel", "res://assets/models/ch5/ch5_radio_console.glb", Vector3(-10.2, 0.32, 6.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "RadioConsoleCol", Vector3(-10.2, 0.82, 6.2), Vector3(1.6, 1.0, 4.4))
	ChapterHelpers.spawn_glb(bldg, "RadioRackModel", "res://assets/models/ch5/ch5_radio_rack.glb", Vector3(-10.8, 0.32, 2.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "RadioRackCol", Vector3(-10.8, 1.40, 2.2), Vector3(1.05, 2.2, 1.75))
	ChapterHelpers.spawn_glb(bldg, "RadioMapBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(-7.4, 2.05, 0.18), Vector3.ZERO, Vector3.ONE, furn_overrides)
	var ch1_sub_npcs: Dictionary = {}
	if is_ch1_day_mode:
		var hendra_day_pos: Vector3 = Vector3(1.45, fy, 7.2)
		var hendra_d: Dictionary = WorldBuilder._spawn_animated_npc(
			hq_root, "NPC_PakHendra_Office", "res://assets/models/npcs/npc_pak_hendra.glb",
			hendra_day_pos, -25.0, "idle",
			"Bicara dengan Pak Hendra (Kantor Dinas)", "day5_talk_hendra_office", 1.0, "hendra_office"
		)
		var show_h_off: bool = not QuestManager.ch1_day5_office_visited
		var h_nd: Node3D = hendra_d.get("node", null) as Node3D
		var h_in: Interactable = hendra_d.get("interact", null) as Interactable
		if h_nd != null:
			h_nd.visible = show_h_off
		if h_in != null:
			h_in.collision_layer = 4 if show_h_off else 0
		ch1_sub_npcs["hendra"] = hendra_d
	else:
		var hendra_pos: Vector3 = Vector3(-8.2, fy, 6.2)
		var hendra_info: Dictionary = ChapterHelpers.spawn_npc(
			hq_root, "Ch5PakHendra", "res://assets/models/npcs/npc_pak_hendra.glb",
			hendra_pos, 90.0, "crouching_idle",
			"Bicara dengan Pak Hendra", "ch5_talk_hendra", 1.0, "pak_hendra_ch5"
		)
		var h_int: Interactable = hendra_info.get("interact", null) as Interactable
		if h_int != null:
			h_int.one_shot = false
		refs["hendra"] = hendra_info
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5RadioLogObj", "Periksa Pita Log Transmisi Radio 2011", "ch5_clue_radio_log",
			Vector3(-9.55, 1.24, 4.35), Vector3(0.48, 0.18, 0.36), doc_mat, true, false
		)

	# C. Ruang Rapat Lama (berisi Kunci Ruang Arsip! Blender table, chairs, wall board)
	ChapterHelpers.spawn_glb(bldg, "MeetingTableModel", "res://assets/models/ch5/ch5_meeting_table.glb", Vector3(7.6, 0.32, 5.4), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "MeetingTableCol", Vector3(7.6, 0.72, 5.4), Vector3(4.6, 0.78, 1.8))
	ChapterHelpers.spawn_glb(bldg, "MeetingBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(7.6, 2.05, 0.18), Vector3.ZERO, Vector3.ONE, furn_overrides)
	for ci: int in range(3):
		ChapterHelpers.spawn_glb(bldg, "MeetChairN_%d" % ci, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(6.0 + float(ci) * 1.6, 0.32, 3.8), Vector3.ZERO, Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "MeetChairS_%d" % ci, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(6.0 + float(ci) * 1.6, 0.32, 7.0), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5ArchiveKeyObj", "Ambil Kunci Ruang Arsip", "ch5_archive_key",
			Vector3(7.6, 1.18, 5.4), Vector3(0.36, 0.14, 0.24), key_mat, true, true
		)

	# D. Ruang Arsip Terkunci (berisi Berkas Asli Perjanjian 1966!)
	WorldBuilder._try_spawn_glb(bldg, "res://assets/models/archive_bookshelf.glb", Vector3(-11.2, 0.32, -6.5), Vector3.ONE, PI)
	ChapterHelpers.spawn_glb(bldg, "ArchiveCabinetModel", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(-11.1, 0.32, -3.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "ArchiveCabinetCol", Vector3(-11.1, 1.32, -3.2), Vector3(0.7, 2.0, 2.3))
	ChapterHelpers.spawn_glb(bldg, "ArchiveMainDeskModel", "res://assets/models/ch5/ch5_reception_desk.glb", Vector3(-8.2, 0.32, -6.5), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "ArchiveMainDeskCol", Vector3(-8.2, 0.72, -6.5), Vector3(1.8, 0.80, 0.90))
	# Foto kenangan Polhut tahun 1996 (Pak Darma, Pak Hendra & regu Sektor IV) — selalu ada di meja & dinding Ruang Arsip
	var photo96_mat: StandardMaterial3D = StandardMaterial3D.new()
	photo96_mat.roughness = 0.65
	if ResourceLoader.exists("res://assets/textures/photo_1996_polhut.png"):
		photo96_mat.albedo_texture = ResourceLoader.load("res://assets/textures/photo_1996_polhut.png") as Texture2D
	else:
		photo96_mat.albedo_color = Color(0.74, 0.68, 0.56)
	WorldBuilder._spawn_box(bldg, "DarmaPhotoFrame", Vector3(-7.6, 1.28, -6.72), Vector3(0.32, 0.25, 0.035), wood_mat, false)
	WorldBuilder._spawn_textured_quad(bldg, "DarmaPhotoFace", Vector3(-7.6, 1.28, -6.698), Vector2(0.28, 0.21), 0.0, photo96_mat)
	WorldBuilder._spawn_box(bldg, "DarmaWallPhotoFrame", Vector3(-7.6, 2.08, -0.145), Vector3(0.80, 0.61, 0.04), wood_mat, false)
	WorldBuilder._spawn_textured_quad(bldg, "DarmaWallPhotoFace", Vector3(-7.6, 2.08, -0.172), Vector2(0.74, 0.555), 180.0, photo96_mat)
	if is_ch1_day_mode:
		# Meja kerja lama Pak Darma di Ruang Arsip/Kantor (Bab 1 Hari 5)
		var folder_mat: StandardMaterial3D = StandardMaterial3D.new()
		folder_mat.albedo_color = Color(0.88, 0.74, 0.34)
		folder_mat.roughness = 0.72
		WorldBuilder._spawn_box(bldg, "DarmaFolder1996", Vector3(-8.2, 1.18, -6.5), Vector3(0.42, 0.05, 0.32), folder_mat, false)
		WorldBuilder._spawn_invisible_interactable(
			bldg, "DarmaDeskInspectObj", "Periksa Figura Foto 1996 di Meja Pak Darma", "day5_check_darma_desk",
			Vector3(-8.2, 1.25, -6.5), Vector3(2.6, 2.0, 2.0), false, false
		)
	else:
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5Archive1966Obj", "Buka Brankas Berkas Perjanjian 1966", "ch5_archive_1966",
			Vector3(-8.2, 1.24, -6.5), Vector3(0.58, 0.18, 0.42), doc_mat, false, false
		)
		if not QuestManager.ch5_handgun_found:
			var lmat: StandardMaterial3D = StandardMaterial3D.new()
			lmat.albedo_color = Color(0.18, 0.21, 0.22)
			lmat.metallic = 0.65
			lmat.roughness = 0.58
			ChapterHelpers.spawn_interactable(
				bldg, "Ch5ArmoryLockerObj", "Buka Lemari Senjata Besi Regu 1996", "ch5_armory_locker",
				Vector3(-10.35, 0.88, -8.15), Vector3(0.56, 1.55, 0.46), lmat, false, false
			)
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5DarmaPhotoNoteObj", "Periksa Balik Foto Regu Polhut 1996", "ch5_note_darma_photo",
			Vector3(-7.6, 1.95, -0.36), Vector3(0.85, 0.72, 0.35), null, true, false
		)

	# E. Gudang Peralatan (Rak Arsip/Besi + Baterai Senter & Kotak P3K GLB!)
	ChapterHelpers.spawn_glb(bldg, "StorageRackAModel", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(10.2, 0.32, -4.5), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "StorageRackACol", Vector3(10.2, 1.32, -4.5), Vector3(0.75, 2.0, 2.35))
	ChapterHelpers.spawn_glb(bldg, "StorageRackBModel", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(10.2, 0.32, -8.0), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "StorageRackBCol", Vector3(10.2, 1.32, -8.0), Vector3(0.75, 2.0, 2.35))
	if not is_ch1_day_mode:
		var batt_obj: Interactable = ChapterHelpers.spawn_interactable(
			bldg, "Ch5BatteryObj", "Ambil Baterai Senter Cadangan", "ch5_pickup_battery",
			Vector3(8.5, 0.56, -4.5), Vector3(0.42, 0.34, 0.42), null, true, true
		)
		ChapterHelpers.spawn_glb(batt_obj, "BatteryMesh", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(0.0, -0.22, 0.0), Vector3.ZERO, Vector3.ONE, furn_overrides)
		var med_obj: Interactable = ChapterHelpers.spawn_interactable(
			bldg, "Ch5MedkitObj", "Ambil Kotak P3K", "ch5_pickup_medkit",
			Vector3(8.5, 0.56, -7.8), Vector3(0.52, 0.36, 0.38), null, true, true
		)
		ChapterHelpers.spawn_glb(med_obj, "MedkitMesh", "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(0.0, -0.22, 0.0), Vector3.ZERO, Vector3.ONE, furn_overrides)
	elif GameManager.current_day >= 5 and not QuestManager.ch1_secret_clue_belati:
		var belati_clue_obj: Interactable = ChapterHelpers.spawn_interactable(
			bldg, "Ch1ClueBelatiFolderObj", "Periksa Berkas Berita Acara Regu 1996", "ch1_clue_weapon_belati",
			Vector3(8.6, 0.72, -5.8), Vector3(0.62, 0.42, 0.52), null, false, false
		)
		ChapterHelpers.spawn_glb(belati_clue_obj, "BelatiClueFolderMesh", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.0, -0.14, 0.0), Vector3(0.0, 22.0, 0.0), Vector3(1.1, 1.1, 1.1), furn_overrides)
		ChapterHelpers.spawn_survival_pickup(bldg, "Ch5PickupStorageHoney", Vector3(7.4, 0.32, -6.2), "honey", "Ambil Ransum Madu Polhut", 0.3)
		ChapterHelpers.spawn_survival_pickup(bldg, "Ch5PickupLobbyWater", Vector3(1.6, 0.32, 8.2), "bamboo_water", "Ambil Air Minum Pos Induk", -0.5)
		ChapterHelpers.spawn_survival_pickup(bldg, "Ch5PickupRadioHerb", Vector3(-8.2, 0.32, 4.1), "herb", "Ambil Daun Herbal Ruang Radio", 0.6)
		# Panel Sekring Darurat Gerbang Utara di dinding selatan Gudang Peralatan
		ChapterHelpers.spawn_box(bldg, "Ch5BreakerBoxMesh", Vector3(6.8, 1.55, -0.20), Vector3(0.56, 0.72, 0.16), metal_mat, false)
		if ResourceLoader.exists("res://assets/textures/ch5_breaker_panel.png"):
			var brk_mat: StandardMaterial3D = StandardMaterial3D.new()
			brk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch5_breaker_panel.png") as Texture2D
			brk_mat.roughness = 0.78
			WorldBuilder._spawn_textured_quad(bldg, "Ch5BreakerPanelFace", Vector3(6.8, 1.55, -0.285), Vector2(0.52, 0.68), 180.0, brk_mat)
		ChapterHelpers.spawn_box(bldg, "Ch5BreakerLeverMesh", Vector3(6.8, 1.55, -0.31), Vector3(0.10, 0.24, 0.08), key_mat, false)
		ChapterHelpers.spawn_interactable(
			bldg, "Ch5BreakerSwitchObj", "Nyalakan Panel Sekring Darurat Gerbang Utara", "ch5_breaker_switch",
			Vector3(6.8, 1.55, -0.32), Vector3(0.76, 0.90, 0.45), null, true, false
		)

	# === 4. TEPAT 3 OMNI LIGHT 3D INDOOR (semua mati saat Event Blackout!) ===
	var hq_lights: Array[OmniLight3D] = []
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5LobbyLight", Vector3(0.0, 3.25, 7.5), Color(0.95, 0.88, 0.72), 1.55, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5CorridorLight", Vector3(0.0, 3.25, -3.5), Color(0.88, 0.94, 0.86), 1.35, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5RadioLight", Vector3(-7.5, 3.25, 6.0), Color(1.0, 0.74, 0.38), 1.50, 15.0))
	for hq_l: OmniLight3D in hq_lights:
		hq_l.omni_attenuation = 1.40
	refs["hq_lights"] = hq_lights

	# === 5. HALAMAN PARKIR UTARA (z = -12..-46) + MULTIMESH PAGAR + GERBANG CH 6 ===
	var lot_y: float = TerrainBuilder.height_at(0.0, -29.0, false)
	ChapterHelpers.spawn_box(hq_root, "NorthParkingLot", Vector3(0.0, lot_y + 0.04, -29.0), Vector3(46.0, 0.08, 34.0), asphalt_mat, true)

	# 2 mobil dinas Perhutani 4x4 terbengkalai di halaman parkir (Blender ch5_service_car.glb!)
	for c_idx: int in range(2):
		var cx: float = -10.5 if c_idx == 0 else 10.5
		var cz: float = -24.0 if c_idx == 0 else -32.0
		var c_node: Node3D = Node3D.new()
		c_node.name = "ParkedCar_%d" % c_idx
		c_node.position = Vector3(cx, lot_y + 0.08, cz)
		c_node.rotation_degrees.y = 14.0 if c_idx == 0 else -18.0
		hq_root.add_child(c_node)
		ChapterHelpers.spawn_glb(c_node, "ServiceCarMesh", "res://assets/models/ch5/ch5_service_car.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, furn_overrides)
		WorldBuilder._spawn_invisible_collider(c_node, "ServiceCarCol", Vector3(0.0, 0.95, 0.0), Vector3(2.15, 1.9, 4.5))

	# MultiMesh tiang pagar halaman parkir (1 draw call!)
	var fence_xforms: Array[Transform3D] = []
	for fz: int in range(-46, -11, 4):
		fence_xforms.append(Transform3D(Basis.IDENTITY, Vector3(-22.5, lot_y + 1.0, float(fz))))
		fence_xforms.append(Transform3D(Basis.IDENTITY, Vector3(22.5, lot_y + 1.0, float(fz))))
	for fx: int in range(-22, 23, 4):
		if absf(float(fx)) < 4.5:
			continue
		fence_xforms.append(Transform3D(Basis.IDENTITY, Vector3(float(fx), lot_y + 1.0, -46.0)))
	var post_mesh: BoxMesh = BoxMesh.new()
	post_mesh.size = Vector3(0.24, 2.0, 0.24)
	var post_mm: MultiMesh = MultiMesh.new()
	post_mm.transform_format = MultiMesh.TRANSFORM_3D
	post_mm.mesh = post_mesh
	post_mm.instance_count = fence_xforms.size()
	for i: int in range(fence_xforms.size()):
		post_mm.set_instance_transform(i, fence_xforms[i])
	var post_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	post_mmi.name = "Ch5ParkingFenceMM"
	post_mmi.multimesh = post_mm
	post_mmi.material_override = bark_mat
	post_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hq_root.add_child(post_mmi)

	# Gerbang Utara menuju Rawa Paku Bumi (Chapter 6)
	var gate_n: Node3D = Node3D.new()
	gate_n.name = "Ch5NorthParkingGate"
	gate_n.position = Vector3(0.0, lot_y, -46.0)
	hq_root.add_child(gate_n)
	ChapterHelpers.spawn_box(gate_n, "PillarL", Vector3(-3.4, 2.2, 0.0), Vector3(0.55, 4.4, 0.55), bark_mat, true)
	ChapterHelpers.spawn_box(gate_n, "PillarR", Vector3(3.4, 2.2, 0.0), Vector3(0.55, 4.4, 0.55), bark_mat, true)
	ChapterHelpers.spawn_box(gate_n, "CrossBeam", Vector3(0.0, 4.1, 0.0), Vector3(7.6, 0.45, 0.50), metal_mat, false)
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_interactable(
			gate_n, "Ch5ExitNorthGateObj", "Buka Gerbang Utara Menuju Rawa Paku Bumi (Chapter 6)", "ch5_exit_north_gate",
			Vector3(0.0, 1.4, 0.8), Vector3(3.6, 2.4, 2.4), null, false, false
		)

	# Entitas Penjaga Parkir memakai model monster 3D beranimasi sama persis dengan Chapter 7 (creepy_monster.glb!)
	var entity: Node3D = Node3D.new()
	entity.name = "Ch5ParkingEntity"
	entity.position = Vector3(0.0, lot_y, -28.0)
	entity.visible = false
	var ch5_m_res: Dictionary = WorldBuilder.spawn_creepy_monster(entity, "Ch5MonsterModel", Vector3.ZERO, PI, "mutant_idle", 1.18)
	for extra_l: Node in entity.find_children("*", "OmniLight3D", true, false):
		extra_l.queue_free()
	hq_root.add_child(entity)
	refs["parking_entity"] = entity
	refs["parking_anim"] = ch5_m_res.get("anim", null)

	# === 6. DEPAN KANTOR DINAS + JALAN RAYA WORLD 1 (z=24) + HALTE, WARUNG KALIREJO & 4 RUMAH WARGA ===
	var conc_mat: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/weathered_wall.png", "", Color(0.46, 0.47, 0.45), 0.92, 0.0, Vector3(3.0, 2.0, 1.0))
	var office_sign_mat: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kantor_dinas_sign.png", "", Color(0.76, 0.75, 0.72) if is_ch1_day_mode else Color(0.84, 0.83, 0.80), 0.64, 0.12, Vector3.ONE)
	var desa_sign_mat: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_sign_board.png", "", Color(0.76, 0.75, 0.72) if is_ch1_day_mode else Color(0.84, 0.83, 0.80), 0.68, 0.15, Vector3.ONE)
	var ch5_wall_w: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.64, 0.62, 0.57) if is_ch1_day_mode else Color(0.74, 0.70, 0.65), 0.92, 0.36)
	var ch5_roof_w: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_clay_roof.png", "", Color(0.68, 0.64, 0.60) if is_ch1_day_mode else Color(0.76, 0.72, 0.68), 0.86, 0.05, Vector3(5.0, 3.5, 1.0))
	var ch5_banner_w: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_warung_banner.png", "", Color(0.76, 0.74, 0.70) if is_ch1_day_mode else Color(0.84, 0.82, 0.78), 0.76, 0.0, Vector3.ONE)
	var shelves_mat: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_warung_shelves.png", "", Color(0.74, 0.72, 0.68), 0.80, 0.0, Vector3.ONE)
	var facade_mat: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_house_facade.png", "", Color(0.70, 0.68, 0.64) if is_ch1_day_mode else Color(0.78, 0.76, 0.72), 0.88, 0.0, Vector3.ONE)
	var dark_wood_mat: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/wood_teak.png", Color(0.38, 0.28, 0.20), 0.86, 0.50)
	var zebra_mat: StandardMaterial3D = StandardMaterial3D.new()
	zebra_mat.albedo_color = Color(0.60, 0.59, 0.55)
	zebra_mat.roughness = 0.86
	var flag_red: StandardMaterial3D = StandardMaterial3D.new()
	flag_red.albedo_color = Color(0.64, 0.11, 0.11)
	flag_red.roughness = 0.84
	var flag_white: StandardMaterial3D = StandardMaterial3D.new()
	flag_white.albedo_color = Color(0.74, 0.74, 0.72)
	flag_white.roughness = 0.82

	# Papan nama resmi Kantor Dinas di atas pintu selatan + tiang bendera Merah Putih di halaman depan
	WorldBuilder._spawn_box(bldg, "OfficeMainSignFrame", Vector3(0.0, 3.55, 12.16), Vector3(5.6, 1.24, 0.08), dark_trim_mat, false)
	WorldBuilder._spawn_textured_quad(bldg, "OfficeMainSignFront", Vector3(0.0, 3.55, 12.22), Vector2(5.42, 1.12), 0.0, office_sign_mat)
	WorldBuilder._spawn_box(hq_root, "OfficeFlagBase", Vector3(-6.4, base_y + 0.22, 17.2), Vector3(0.9, 0.44, 0.9), conc_mat, true)
	WorldBuilder._spawn_box(hq_root, "OfficeFlagPole", Vector3(-6.4, base_y + 3.4, 17.2), Vector3(0.08, 6.2, 0.08), conc_mat, true)
	WorldBuilder._spawn_box(hq_root, "OfficeFlagRed", Vector3(-5.72, base_y + 6.15, 17.2), Vector3(1.26, 0.36, 0.03), flag_red, false)
	WorldBuilder._spawn_box(hq_root, "OfficeFlagWhite", Vector3(-5.72, base_y + 5.79, 17.2), Vector3(1.26, 0.36, 0.03), flag_white, false)
	WorldBuilder._spawn_box(hq_root, "OfficeYardPostL", Vector3(4.6, base_y + 1.1, 17.2), Vector3(0.10, 2.2, 0.10), dark_trim_mat, true)
	WorldBuilder._spawn_box(hq_root, "OfficeYardPostR", Vector3(7.8, base_y + 1.1, 17.2), Vector3(0.10, 2.2, 0.10), dark_trim_mat, true)
	WorldBuilder._spawn_box(hq_root, "OfficeYardSignFrame", Vector3(6.2, base_y + 1.75, 17.2), Vector3(3.4, 0.88, 0.09), dark_trim_mat, false)
	WorldBuilder._spawn_textured_quad(hq_root, "OfficeYardSignFront", Vector3(6.2, base_y + 1.75, 17.26), Vector2(3.26, 0.78), 0.0, office_sign_mat)

	# Jalan raya aspal World 1 di z = 24.0 + zebra cross + jalan setapak utara-selatan
	WorldBuilder._build_asphalt_highway_at(hq_root, 24.0, 4.1, 120.0, "HqMain")
	for zi: int in range(-3, 4):
		WorldBuilder._spawn_box(hq_root, "HqZebra_%d" % zi, Vector3(float(zi) * 0.95, base_y + 0.085, 24.0), Vector3(0.48, 0.025, 6.8), zebra_mat, false)
	# Teras & anak tangga beton depan Pintu Utama Kantor Dinas agar tanah tidak tembus antara MainFloor & HqWalkwayNorth
	ChapterHelpers.spawn_box(bldg, "SouthEntrancePorch", Vector3(0.0, 0.14, 13.2), Vector3(5.8, 0.28, 2.2), conc_mat, true)
	ChapterHelpers.spawn_box(bldg, "SouthEntranceStep", Vector3(0.0, 0.08, 14.45), Vector3(5.8, 0.16, 0.9), conc_mat, true)
	WorldBuilder._spawn_box(hq_root, "HqWalkwayNorth", Vector3(0.0, base_y + 0.05, 17.0), Vector3(5.6, 0.10, 6.2), conc_mat, true)
	WorldBuilder._spawn_box(hq_root, "HqWalkwaySouth", Vector3(0.0, base_y + 0.05, 32.8), Vector3(6.4, 0.10, 9.6), conc_mat, true)

	# Halte Bus Desa Kalirejo di tepi selatan jalan raya (z = 29.8, menghadap utara ke Kantor Dinas)
	var ch5_hy: float = TerrainBuilder.height_at(-4.2, 29.8, false)
	ChapterHelpers.spawn_box(hq_root, "HqHaltePad", Vector3(-4.2, ch5_hy + 0.08, 29.8), Vector3(5.2, 0.16, 2.6), conc_mat, true)
	ChapterHelpers.spawn_box(hq_root, "HqHalteBack", Vector3(-4.2, ch5_hy + 1.50, 30.95), Vector3(4.6, 2.72, 0.12), metal_mat, true)
	ChapterHelpers.spawn_box(hq_root, "HqHalteBench", Vector3(-4.2, ch5_hy + 0.55, 30.4), Vector3(3.6, 0.10, 0.54), wood_mat, true)
	var h_roof: MeshInstance3D = ChapterHelpers.spawn_box(hq_root, "HqHalteRoof", Vector3(-4.2, ch5_hy + 2.70, 29.8), Vector3(5.4, 0.14, 3.0), metal_mat, false)
	h_roof.rotation_degrees.x = -5.5
	for px: float in [-6.3, -2.1]:
		ChapterHelpers.spawn_box(hq_root, "HqHaltePost_%d" % int(px * 10), Vector3(px, ch5_hy + 1.38, 28.75), Vector3(0.12, 2.66, 0.12), dark_trim_mat, true)
		ChapterHelpers.spawn_box(hq_root, "HqHalteRearPost_%d" % int(px * 10), Vector3(px, ch5_hy + 1.48, 30.90), Vector3(0.12, 2.84, 0.12), dark_trim_mat, true)
	WorldBuilder._spawn_box(hq_root, "HqHalteSignFrame", Vector3(-4.2, ch5_hy + 3.62, 28.72), Vector3(2.55, 1.38, 0.09), dark_trim_mat, false)
	WorldBuilder._spawn_textured_quad(hq_root, "HqHalteSignNorth", Vector3(-4.2, ch5_hy + 3.62, 28.66), Vector2(2.42, 1.28), 180.0, desa_sign_mat)
	WorldBuilder._spawn_textured_quad(hq_root, "HqHalteSignSouth", Vector3(-4.2, ch5_hy + 3.62, 28.78), Vector2(2.42, 1.28), 0.0, desa_sign_mat)
	if is_ch1_day_mode:
		WorldBuilder._spawn_invisible_interactable(
			hq_root, "DesaBusReturnObj", "Naik Bus Kembali ke Pos Sektor IV", "ch1_bus_return_post",
			Vector3(-4.2, ch5_hy + 1.2, 29.2), Vector3(4.5, 2.4, 2.8), false, false
		)

	# Warung Kopi & Kelontong Desa Kalirejo di seberang selatan (z = 40.5, menghadap utara ke Kantor Dinas)
	var ch5_wy: float = TerrainBuilder.height_at(0.0, 40.5, false)
	var ch5_warung: Node3D = Node3D.new()
	ch5_warung.name = "HqWarungKalirejo"
	ch5_warung.position = Vector3(0.0, ch5_wy, 40.5)
	ch5_warung.rotation_degrees.y = 180.0
	hq_root.add_child(ch5_warung)
	ChapterHelpers.spawn_box(ch5_warung, "Floor", Vector3(0.0, 0.12, 0.2), Vector3(11.6, 0.24, 7.6), conc_mat, true)
	ChapterHelpers.spawn_box(ch5_warung, "BackWall", Vector3(0.0, 2.24, -3.25), Vector3(11.0, 4.08, 0.22), ch5_wall_w, true)
	ChapterHelpers.spawn_box(ch5_warung, "LeftWall", Vector3(-5.4, 1.71, 0.0), Vector3(0.22, 3.02, 6.6), ch5_wall_w, true)
	ChapterHelpers.spawn_box(ch5_warung, "RightWall", Vector3(5.4, 1.71, 0.0), Vector3(0.22, 3.02, 6.6), ch5_wall_w, true)
	var lw_slope: MeshInstance3D = ChapterHelpers.spawn_box(ch5_warung, "LeftWallSlope", Vector3(-5.4, 3.22, 0.0), Vector3(0.22, 0.96, 6.6), ch5_wall_w, false)
	lw_slope.rotation_degrees.x = 9.0
	var rw_slope: MeshInstance3D = ChapterHelpers.spawn_box(ch5_warung, "RightWallSlope", Vector3(5.4, 3.22, 0.0), Vector3(0.22, 0.96, 6.6), ch5_wall_w, false)
	rw_slope.rotation_degrees.x = 9.0
	var cw_roof: MeshInstance3D = ChapterHelpers.spawn_box(ch5_warung, "Roof", Vector3(0.0, 3.72, 0.5), Vector3(12.8, 0.22, 9.2), ch5_roof_w, false)
	cw_roof.rotation_degrees.x = 9.0
	WorldBuilder._spawn_box(ch5_warung, "FasciaFront", Vector3(0.0, 3.04, 4.95), Vector3(12.6, 0.24, 0.12), dark_wood_mat, false)
	for tx: float in [-5.1, -1.7, 1.7, 5.1]:
		WorldBuilder._spawn_box(ch5_warung, "Pillar_%.1f" % tx, Vector3(tx, 1.62, 3.9), Vector3(0.18, 3.05, 0.18), dark_wood_mat, true)
	# Spanduk warung dipasang rapi di atas lisplang depan (bebas tembus atap & tiang)
	WorldBuilder._spawn_box(ch5_warung, "BannerFrame", Vector3(0.0, 3.68, 5.05), Vector3(7.6, 1.24, 0.08), dark_wood_mat, false)
	WorldBuilder._spawn_textured_quad(ch5_warung, "BannerFront", Vector3(0.0, 3.68, 5.10), Vector2(7.4, 1.16), 0.0, ch5_banner_w)
	WorldBuilder._spawn_box(ch5_warung, "ShelfBack", Vector3(0.0, 1.98, -2.85), Vector3(7.6, 2.55, 0.42), dark_wood_mat, false)
	WorldBuilder._spawn_textured_quad(ch5_warung, "ShelfDisplay", Vector3(0.0, 1.98, -2.62), Vector2(7.35, 2.40), 0.0, shelves_mat)
	ChapterHelpers.spawn_box(ch5_warung, "Counter", Vector3(0.0, 0.62, -0.7), Vector3(7.6, 1.0, 0.95), wood_mat, true)
	WorldBuilder._spawn_box(ch5_warung, "CounterTop", Vector3(0.0, 1.14, -0.7), Vector3(7.8, 0.08, 1.08), dark_wood_mat, true)
	WorldBuilder._spawn_box(ch5_warung, "BenchL", Vector3(-2.6, 0.48, 1.9), Vector3(2.5, 0.12, 0.56), wood_mat, true)
	for bl_x: float in [-3.68, -1.52]:
		for bl_z: float in [1.68, 2.12]:
			WorldBuilder._spawn_box(ch5_warung, "BenchLLeg_%.2f_%.2f" % [bl_x, bl_z], Vector3(bl_x, 0.33, bl_z), Vector3(0.08, 0.18, 0.08), dark_wood_mat, false)
	WorldBuilder._spawn_box(ch5_warung, "BenchLBrace", Vector3(-2.6, 0.30, 1.9), Vector3(2.20, 0.05, 0.06), dark_wood_mat, false)
	WorldBuilder._spawn_box(ch5_warung, "BenchR", Vector3(2.6, 0.48, 1.9), Vector3(2.5, 0.12, 0.56), wood_mat, true)
	for br_x: float in [1.52, 3.68]:
		for br_z: float in [1.68, 2.12]:
			WorldBuilder._spawn_box(ch5_warung, "BenchRLeg_%.2f_%.2f" % [br_x, br_z], Vector3(br_x, 0.33, br_z), Vector3(0.08, 0.18, 0.08), dark_wood_mat, false)
	WorldBuilder._spawn_box(ch5_warung, "BenchRBrace", Vector3(2.6, 0.30, 1.9), Vector3(2.20, 0.05, 0.06), dark_wood_mat, false)
	WorldBuilder._spawn_box(ch5_warung, "TableC", Vector3(0.0, 0.74, 1.9), Vector3(2.0, 0.10, 1.0), wood_mat, true)
	for tc_x: float in [-0.86, 0.86]:
		for tc_z: float in [1.48, 2.32]:
			WorldBuilder._spawn_box(ch5_warung, "TableCLeg_%.2f_%.2f" % [tc_x, tc_z], Vector3(tc_x, 0.465, tc_z), Vector3(0.09, 0.45, 0.09), dark_wood_mat, false)
	WorldBuilder._spawn_box(ch5_warung, "TableCBrace", Vector3(0.0, 0.38, 1.9), Vector3(1.74, 0.06, 0.06), dark_wood_mat, false)
	WorldBuilder._spawn_invisible_interactable(
		ch5_warung, "HqWarungShopObj",
		"Beli Supply di Warung Desa Kalirejo" if is_ch1_day_mode else "Ambil Supply Darurat Warung (Kotak Kejujuran)",
		"day4_shop_warung",
		Vector3(1.2, 1.25, 0.2), Vector3(4.2, 2.2, 2.0), false, false
	)
	if is_ch1_day_mode:
		WorldBuilder._spawn_local_light(ch5_warung, "WarungWarmLight", Vector3(0.0, 3.05, 1.4), Color(1.0, 0.86, 0.56), 2.4, 16.0)

	# === 6B. DERETAN RUKO & WARUNG PINGGIR JALAN + 1 GANG JALAN TANAH KAMPUNG KALIREJO + SAWAH & GUNUNG SELA ===
	var kalirejo_house_mats: Dictionary = {
		"wood": wood_mat,
		"wall": ch5_wall_w,
		"roof": ch5_roof_w,
		"rust": dark_wood_mat,
		"stone": conc_mat,
		"door": wood_mat,
		"bark": dark_wood_mat,
	}
	var vhb: GDScript = load("res://scripts/world/village_house_builder.gd") as GDScript
	TerrainBuilder.kalirejo_building_pads.clear()
	TerrainBuilder.kalirejo_building_pads.append(Vector4(0.0, 40.5, 6.2, 4.4)) # Warung Kalirejo utama
	TerrainBuilder.kalirejo_building_pads.append(Vector4(15.2, 31.8, 2.2, 2.0)) # Pos Kamling
	var placed_buildings: Array[Vector3] = [
		Vector3(0.0, 40.5, 6.8), # Warung Kalirejo utama
	]

	# A) Deretan Ruko 2 Lantai & Warung Pinggir Jalan Raya (z = 40.2..40.8, menghadap utara ke jalan aspal)
	var ruko_specs: Array[Dictionary] = [
		{"name": "RukoKelontongBarat", "x": -16.5, "z": 40.8, "yaw": 180.0, "sign": "TOKO KELONTONG MAKMUR", "awn": 0, "w": 7.6, "d": 6.6},
		{"name": "RukoTaniBarat", "x": -35.8, "z": 40.8, "yaw": 180.0, "sign": "KIOS TANI & PUPUK", "awn": 2, "w": 7.4, "d": 6.4},
		{"name": "RukoSembakoTimur", "x": 18.5, "z": 40.8, "yaw": 180.0, "sign": "TOKO SEMBAKO WIRO", "awn": 3, "w": 7.8, "d": 6.6},
		{"name": "RukoKonterTimur", "x": 37.8, "z": 40.8, "yaw": 180.0, "sign": "WARUNG & KONTER JAYA", "awn": 1, "w": 7.4, "d": 6.4},
	]
	for rk: Dictionary in ruko_specs:
		var rx: float = float(rk["x"])
		var rz: float = float(rk["z"])
		var ry: float = TerrainBuilder.height_at(rx, rz, false)
		vhb.call(
			"build_ruko", hq_root, str(rk["name"]), Vector3(rx, ry, rz),
			float(rk["yaw"]), str(rk["sign"]), int(rk["awn"]),
			float(rk["w"]), float(rk["d"]), not is_ch1_day_mode
		)
		placed_buildings.append(Vector3(rx, rz, maxf(float(rk["w"]), float(rk["d"])) * 0.62 + 1.2))
		TerrainBuilder.kalirejo_building_pads.append(Vector4(rx, rz - 0.8, float(rk["w"]) * 0.54, float(rk["d"]) * 0.55 + 1.8))

	var warung_specs: Array[Dictionary] = [
		{"name": "WarungKopiBarat", "x": -25.8, "z": 40.2, "yaw": 180.0, "sign": "WARUNG KOPI & MIE", "awn": 1, "w": 6.6, "d": 5.0},
		{"name": "WarungBengkelTimur", "x": 28.0, "z": 40.2, "yaw": 180.0, "sign": "BENGKEL & TAMBAL BAN", "awn": 0, "w": 6.8, "d": 5.0},
	]
	for ws: Dictionary in warung_specs:
		var wx: float = float(ws["x"])
		var wz: float = float(ws["z"])
		var wy_s: float = TerrainBuilder.height_at(wx, wz, false)
		vhb.call(
			"build_roadside_warung", hq_root, str(ws["name"]), Vector3(wx, wy_s, wz),
			float(ws["yaw"]), str(ws["sign"]), int(ws["awn"]),
			float(ws["w"]), float(ws["d"])
		)
		placed_buildings.append(Vector3(wx, wz, maxf(float(ws["w"]), float(ws["d"])) * 0.62 + 1.0))
		TerrainBuilder.kalirejo_building_pads.append(Vector4(wx, wz, float(ws["w"]) * 0.54, float(ws["d"]) * 0.55 + 0.6))

	# B) Gapura Masuk Gang Kampung Kalirejo (x = 10.5, z = 36.8) menuju jalan tanah berkelok ke dalam kampung
	var gap_y: float = TerrainBuilder.height_at(10.5, 36.8, false)
	var gapura: Node3D = Node3D.new()
	gapura.name = "KalirejoGangGapura"
	gapura.position = Vector3(10.5, gap_y, 36.8)
	hq_root.add_child(gapura)
	ChapterHelpers.spawn_box(gapura, "PostL", Vector3(-2.45, 1.85, 0.0), Vector3(0.32, 3.7, 0.32), conc_mat, true)
	ChapterHelpers.spawn_box(gapura, "PostR", Vector3(2.45, 1.85, 0.0), Vector3(0.32, 3.7, 0.32), conc_mat, true)
	ChapterHelpers.spawn_box(gapura, "TopBeam", Vector3(0.0, 3.55, 0.0), Vector3(5.6, 0.42, 0.36), dark_wood_mat, false)
	ChapterHelpers.spawn_box(gapura, "RoofCap", Vector3(0.0, 3.92, 0.0), Vector3(6.1, 0.18, 0.95), ch5_roof_w, false)
	var gap_lbl: Label3D = Label3D.new()
	gap_lbl.name = "GapuraSignLabel"
	gap_lbl.text = "GANG KAMPUNG KALIREJO"
	gap_lbl.font_size = 32
	gap_lbl.pixel_size = 0.0068
	gap_lbl.modulate = Color(0.98, 0.96, 0.88)
	gap_lbl.outline_size = 7
	gap_lbl.position = Vector3(0.0, 3.55, -0.22)
	gap_lbl.rotation_degrees.y = 180.0
	gapura.add_child(gap_lbl)

	# C) 24 Rumah Warga Organik di Sepanjang Gang Jalan Tanah (z = 52..133) + variasi 5 arsitektur termasuk rumah 2 lantai & multi-kamar!
	var kampung_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	kampung_rng.seed = 960412
	var variant_cycle_w: Array[int] = [0, 4, 2, 1, 3, 0, 4, 2, 3, 1, 4]
	var variant_cycle_e: Array[int] = [2, 1, 0, 4, 3, 1, 0, 4, 2, 3, 0]
	var west_door_zs: Array[float] = []
	var east_door_zs: Array[float] = []
	var house_records: Array[Dictionary] = []

	var z_cursor_w: float = 53.0
	for wi: int in range(11):
		var gx_w: float = TerrainBuilder.kalirejo_gang_x(z_cursor_w)
		var setback_w: float = 9.4 + kampung_rng.randf_range(0.0, 2.8)
		var hx_w: float = gx_w - setback_w
		var yaw_w: float = 90.0 + kampung_rng.randf_range(-6.5, 6.5)
		var var_w: int = variant_cycle_w[wi]
		var bw_w: float = kampung_rng.randf_range(7.2, 8.6) if (var_w == 0 or var_w == 4) else kampung_rng.randf_range(6.8, 8.0)
		var bd_w: float = kampung_rng.randf_range(6.0, 6.9)
		var bh_w: float = kampung_rng.randf_range(3.12, 3.35)
		var hy_w: float = TerrainBuilder.height_at(hx_w, z_cursor_w, false)
		var hname_w: String = "KalirejoGangBarat_%02d" % wi
		vhb.call(
			"build_house", hq_root, hname_w,
			Vector3(hx_w, hy_w, z_cursor_w), yaw_w, var_w,
			bw_w, bd_w, bh_w, kalirejo_house_mats, not is_ch1_day_mode
		)
		west_door_zs.append(z_cursor_w)
		house_records.append({"name": hname_w, "x": hx_w, "y": hy_w, "z": z_cursor_w, "yaw": yaw_w, "w": bw_w, "d": bd_w, "variant": var_w})
		placed_buildings.append(Vector3(hx_w, z_cursor_w, maxf(bw_w, bd_w) * 0.62 + 1.5))
		TerrainBuilder.kalirejo_building_pads.append(Vector4(hx_w + 0.6, z_cursor_w, bd_w * 0.55 + 1.8, bw_w * 0.55 + 0.6))
		z_cursor_w += kampung_rng.randf_range(10.6, 12.2) if (var_w == 4 or var_w == 0) else kampung_rng.randf_range(9.8, 11.4)
		if z_cursor_w > 132.5:
			break

	var z_cursor_e: float = 57.6
	for ei: int in range(11):
		var gx_e: float = TerrainBuilder.kalirejo_gang_x(z_cursor_e)
		var setback_e: float = 9.4 + kampung_rng.randf_range(0.0, 2.9)
		var hx_e: float = gx_e + setback_e
		var yaw_e: float = -90.0 + kampung_rng.randf_range(-6.5, 6.5)
		var var_e: int = variant_cycle_e[ei]
		var bw_e: float = kampung_rng.randf_range(7.2, 8.6) if (var_e == 0 or var_e == 4) else kampung_rng.randf_range(6.8, 8.0)
		var bd_e: float = kampung_rng.randf_range(6.0, 6.9)
		var bh_e: float = kampung_rng.randf_range(3.12, 3.35)
		var hy_e: float = TerrainBuilder.height_at(hx_e, z_cursor_e, false)
		var hname_e: String = "KalirejoGangTimur_%02d" % ei
		vhb.call(
			"build_house", hq_root, hname_e,
			Vector3(hx_e, hy_e, z_cursor_e), yaw_e, var_e,
			bw_e, bd_e, bh_e, kalirejo_house_mats, not is_ch1_day_mode
		)
		east_door_zs.append(z_cursor_e)
		house_records.append({"name": hname_e, "x": hx_e, "y": hy_e, "z": z_cursor_e, "yaw": yaw_e, "w": bw_e, "d": bd_e, "variant": var_e})
		placed_buildings.append(Vector3(hx_e, z_cursor_e, maxf(bw_e, bd_e) * 0.62 + 1.5))
		TerrainBuilder.kalirejo_building_pads.append(Vector4(hx_e - 0.6, z_cursor_e, bd_e * 0.55 + 1.8, bw_e * 0.55 + 0.6))
		z_cursor_e += kampung_rng.randf_range(10.6, 12.2) if (var_e == 4 or var_e == 0) else kampung_rng.randf_range(9.8, 11.4)
		if z_cursor_e > 133.5:
			break

	# Tambahan 2 rumah belakang di sisi barat (pekarangan dalam) agar perkampungan terasa berlapis & hidup
	var back_houses: Array[Dictionary] = [
		{"name": "KalirejoPekaranganBarat_0", "x": -18.5, "z": 62.0, "yaw": 102.0, "variant": 4, "w": 8.2, "d": 6.5, "h": 3.25},
		{"name": "KalirejoPekaranganBarat_1", "x": -17.2, "z": 78.5, "yaw": 84.0, "variant": 0, "w": 8.0, "d": 6.4, "h": 3.25},
	]
	for bh_s: Dictionary in back_houses:
		var bx_h: float = float(bh_s["x"])
		var bz_h: float = float(bh_s["z"])
		var by_h: float = TerrainBuilder.height_at(bx_h, bz_h, false)
		vhb.call(
			"build_house", hq_root, str(bh_s["name"]), Vector3(bx_h, by_h, bz_h),
			float(bh_s["yaw"]), int(bh_s["variant"]), float(bh_s["w"]), float(bh_s["d"]), float(bh_s["h"]),
			kalirejo_house_mats, not is_ch1_day_mode
		)
		house_records.append({"name": str(bh_s["name"]), "x": bx_h, "y": by_h, "z": bz_h, "yaw": float(bh_s["yaw"]), "w": float(bh_s["w"]), "d": float(bh_s["d"]), "variant": int(bh_s["variant"])})
		placed_buildings.append(Vector3(bx_h, bz_h, 6.8))
		TerrainBuilder.kalirejo_building_pads.append(Vector4(bx_h + 0.5, bz_h, 5.2, 4.8))

	# Sumur timba komunal di celah aman antar-rumah (tidak menghalangi pintu depan warga) dengan tekstur batu berlumut & kayu jati
	var well_z: float = _pick_clear_gap_z(west_door_zs, 78.0)
	var well_x: float = TerrainBuilder.kalirejo_gang_x(well_z) - 4.45
	var well_k_y: float = TerrainBuilder.height_at(well_x, well_z, false)
	_build_kalirejo_communal_well(hq_root, Vector3(well_x, well_k_y, well_z), dark_wood_mat, ch5_roof_w)
	placed_buildings.append(Vector3(well_x, well_z, 2.8))
	TerrainBuilder.kalirejo_building_pads.append(Vector4(well_x, well_z, 1.5, 1.5))

	# Hitung titik lincak warga di celah aman antar-pintu rumah (agar lincak & warga duduk tidak menghalangi pintu rumah)
	var raw_bench_targets: Array[Dictionary] = [
		{"z": 58.0, "side": -1.0},
		{"z": 63.0, "side": 1.0},
		{"z": 70.0, "side": -1.0},
		{"z": 85.0, "side": 1.0},
		{"z": 95.0, "side": -1.0},
		{"z": 108.0, "side": 1.0},
		{"z": 119.0, "side": -1.0},
		{"z": 129.0, "side": 1.0},
	]
	var lincak_spots: Array[Dictionary] = []
	for rbt: Dictionary in raw_bench_targets:
		var side_b: float = float(rbt["side"])
		var ref_doors: Array[float] = west_door_zs if side_b < 0.0 else east_door_zs
		var safe_bz: float = _pick_clear_gap_z(ref_doors, float(rbt["z"]))
		if side_b < 0.0 and absf(safe_bz - well_z) < 3.6:
			safe_bz = _pick_clear_gap_z(ref_doors, float(rbt["z"]) + 11.0)
		var safe_bx: float = TerrainBuilder.kalirejo_gang_x(safe_bz) + side_b * 3.95
		lincak_spots.append({"x": safe_bx, "z": safe_bz, "side": side_b})

	# Jalan setapak belakang, loot rumah warga, & prop gang selatan hanya dibangun di mode siang Bab 1 (hemat >4000 node & ~350 DC di Bab 5 malam)
	if is_ch1_day_mode:
		_build_kalirejo_back_footpaths(hq_root)
		_spawn_kalirejo_house_random_loot(hq_root, house_records)

	# D) Pohon Pekarangan, Pagar Bambu Halaman, Hamparan Sawah Luas (Air + Padi MultiMesh + Saung) & Gunung Sela di Kejauhan
	_build_kalirejo_living_landscape(hq_root, placed_buildings, is_ch1_day_mode, bark_mat, dark_wood_mat, wood_mat, ch5_roof_w, west_door_zs, east_door_zs, well_z)
	if is_ch1_day_mode:
		_build_kalirejo_village_life_props(hq_root, is_ch1_day_mode, dark_wood_mat, wood_mat, conc_mat, bark_mat, lincak_spots)
	if is_ch1_day_mode and GameManager.current_day != 6:
		_spawn_kalirejo_living_npcs(hq_root, ch1_sub_npcs, well_x, well_z, lincak_spots)

	if is_ch1_day_mode:
		var warung_floor_y: float = ch5_wy + 0.24
		var wiro_porch_y: float = TerrainBuilder.height_at(18.5, 40.8, false) + 0.30
		var west_porch_y: float = TerrainBuilder.height_at(-16.5, 40.8, false) + 0.30
		var halte_pad_y: float = ch5_hy + 0.16
		# Jaka & Sari bukan warga Desa Kalirejo — pada Hari 4 berada di pinggir timur warung sedang mengobrol sebelum menyaut ke Bima
		if GameManager.current_day == 4:
			var already_met_d4: bool = QuestManager.ch1_day4_desa_visited
			var jaka_pos: Vector3 = Vector3(0.35, maxf(TerrainBuilder.height_at(0.35, 36.55, false), warung_floor_y), 36.55) if already_met_d4 else Vector3(3.45, maxf(TerrainBuilder.height_at(3.45, 37.6, false), warung_floor_y), 37.6)
			var sari_pos: Vector3 = Vector3(1.35, maxf(TerrainBuilder.height_at(1.35, 36.85, false), warung_floor_y), 36.85) if already_met_d4 else Vector3(4.55, maxf(TerrainBuilder.height_at(4.55, 37.95, false), warung_floor_y), 37.95)
			var jaka_yaw_d4: float = -150.0 if already_met_d4 else 75.0
			var sari_yaw_d4: float = -135.0 if already_met_d4 else -105.0
			var jaka_d: Dictionary = WorldBuilder._spawn_animated_npc(
				hq_root, "NPC_Jaka_Desa", "res://assets/models/npcs/npc_jaka.glb",
				jaka_pos, jaka_yaw_d4, "idle" if already_met_d4 else "talking",
				"Bicara dengan Jaka & Sari (Warung Desa Kalirejo)", "day4_talk_sari_jaka", 1.0, "jaka_desa"
			)
			var sari_d: Dictionary = WorldBuilder._spawn_animated_npc(
				hq_root, "NPC_Sari_Desa", "res://assets/models/npcs/npc_sari.glb",
				sari_pos, sari_yaw_d4, "idle",
				"Bicara dengan Sari & Jaka (Warung Desa Kalirejo)", "day4_talk_sari_jaka", 1.0, "sari_desa"
			)
			if already_met_d4:
				var j_int: Interactable = jaka_d.get("interact", null) as Interactable
				if j_int != null:
					j_int.visible = false
					j_int.collision_layer = 0
				var s_int: Interactable = sari_d.get("interact", null) as Interactable
				if s_int != null:
					s_int.visible = false
					s_int.collision_layer = 0
			ch1_sub_npcs["jaka"] = jaka_d
			ch1_sub_npcs["sari"] = sari_d

		# 5 NPC Warga & Penjaga Warung Desa Kalirejo (Hari 4 & 5 saja; Hari 6 desa sunyi total & warga mengunci diri di dalam rumah)
		var kalirejo_cast: Array[Dictionary] = []
		if GameManager.current_day == 6:
			kalirejo_cast = []
		elif GameManager.current_day >= 5:
			kalirejo_cast = [
				{"name": "NPC_PakSlamet_Warung", "glb": "res://assets/models/npcs/npc_pak_slamet.glb", "pos": Vector3(2.15, warung_floor_y, 39.35), "yaw": 165.0, "anim": "Idle", "pool": PackedStringArray(["Idle", "Idle_FoldArms", "PickUp_Table", "Interact"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Pak Slamet (Penjaga Warung)", "act": "npc_talk_slamet"},
				{"name": "NPC_BuRatna_Warga", "glb": "res://assets/models/npcs/npc_bu_ratna.glb", "pos": Vector3(2.6, warung_floor_y, 38.18), "yaw": 180.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle"]), "talk": "Sitting_Talking", "prompt": "Bicara dengan Bu Ratna (Warga Kalirejo)", "act": "npc_talk_bu_ratna"},
				{"name": "NPC_MbakRini_Warga", "glb": "res://assets/models/npcs/npc_mbak_rini.glb", "pos": Vector3(-16.2, west_porch_y, 36.85), "yaw": 155.0, "anim": "breathing_idle", "pool": PackedStringArray(["breathing_idle", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Mbak Rini (Warga Kalirejo)", "act": "npc_talk_mbak_rini"},
				{"name": "NPC_MbahWiro_Sesepuh", "glb": "res://assets/models/npcs/npc_mbah_wiro.glb", "pos": Vector3(8.2, TerrainBuilder.height_at(8.2, 31.0, false), 31.0), "yaw": -145.0, "anim": "Idle_Lantern", "pool": PackedStringArray(["Idle_Lantern", "breathing_idle", "Idle_No", "Idle"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Mbah Wiro (Sesepuh Kalirejo)", "act": "npc_talk_wiro"},
				{"name": "NPC_MbakTari_HalteBus", "glb": "res://assets/models/npcs/npc_mbak_tari.glb", "pos": Vector3(-4.2, TerrainBuilder.height_at(-4.2, 34.8, false), 34.8), "yaw": 135.0, "anim": "breathing_idle", "pool": PackedStringArray(["breathing_idle", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Mbak Tari (Penumpang Bus Desa)", "act": "npc_talk_mbak_tari"},
				{"name": "NPC_KangKarman_Pembalak", "glb": "res://assets/models/npcs/npc_kang_ujang_saung.glb", "pos": Vector3(6.8, TerrainBuilder.height_at(6.8, 36.2, false), 36.2), "yaw": -145.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Idle", "breathing_idle"]), "talk": "Idle_Talking", "prompt": "Traktir Kopi Kang Karman (Eks Buruh Tebang - Rp10.000)", "act": "ch1_clue_weapon_golok"},
			]
		else:
			kalirejo_cast = [
				{"name": "NPC_PakSlamet_Warung", "glb": "res://assets/models/npcs/npc_pak_slamet.glb", "pos": Vector3(-1.9, warung_floor_y, 39.2), "yaw": 180.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Idle", "PickUp_Table", "Interact"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Pak Slamet (Penjaga Warung)", "act": "npc_talk_slamet"},
				{"name": "NPC_BuRatna_Warga", "glb": "res://assets/models/npcs/npc_bu_ratna.glb", "pos": Vector3(-2.6, warung_floor_y, 38.18), "yaw": 180.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle"]), "talk": "Sitting_Talking", "prompt": "Bicara dengan Bu Ratna (Warga Kalirejo)", "act": "npc_talk_bu_ratna"},
				{"name": "NPC_MbakRini_Warga", "glb": "res://assets/models/npcs/npc_mbak_rini.glb", "pos": Vector3(5.4, TerrainBuilder.height_at(5.4, 30.2, false), 30.2), "yaw": -150.0, "anim": "breathing_idle", "pool": PackedStringArray(["breathing_idle", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Mbak Rini (Warga Kalirejo)", "act": "npc_talk_mbak_rini"},
				{"name": "NPC_MbahWiro_Sesepuh", "glb": "res://assets/models/npcs/npc_mbah_wiro.glb", "pos": Vector3(15.8, wiro_porch_y, 36.65), "yaw": -160.0, "anim": "Idle_Lantern", "pool": PackedStringArray(["Idle_Lantern", "breathing_idle", "Idle_No", "Idle"]), "talk": "Idle_Talking", "prompt": "Bicara dengan Mbah Wiro (Sesepuh Kalirejo)", "act": "npc_talk_wiro"},
				{"name": "NPC_MbakTari_HalteBus", "glb": "res://assets/models/npcs/npc_mbak_tari.glb", "pos": Vector3(-4.2, halte_pad_y, 30.02), "yaw": 180.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle"]), "talk": "Sitting_Talking", "prompt": "Bicara dengan Mbak Tari (Penumpang Bus Desa)", "act": "npc_talk_mbak_tari"},
				{"name": "NPC_KangKarman_Pembalak", "glb": "res://assets/models/npcs/npc_kang_ujang_saung.glb", "pos": Vector3(6.8, TerrainBuilder.height_at(6.8, 36.2, false), 36.2), "yaw": -145.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Idle", "breathing_idle"]), "talk": "Idle_Talking", "prompt": "Traktir Kopi Kang Karman (Eks Buruh Tebang - Rp10.000)", "act": "ch1_clue_weapon_golok"},
			]
		for c_def: Dictionary in kalirejo_cast:
			var nd: Dictionary = ChapterHelpers.spawn_npc(
				hq_root, str(c_def["name"]), str(c_def["glb"]),
				c_def["pos"] as Vector3, float(c_def["yaw"]), str(c_def["anim"]),
				str(c_def["prompt"]), str(c_def["act"]), 1.0, ""
			)
			if str(c_def["name"]) == "NPC_PakSlamet_Warung":
				ch1_sub_npcs["slamet"] = nd
			elif str(c_def["name"]) == "NPC_KangKarman_Pembalak":
				ch1_sub_npcs["karman"] = nd
			ChapterHelpers.configure_dynamic_npc(nd, c_def["pool"] as PackedStringArray, str(c_def["talk"]))
			var inter_c: Interactable = nd.get("interact", null) as Interactable
			if inter_c != null:
				inter_c.one_shot = false

		# 2 NPC Staf Kantor Dinas (hanya aktif saat Kantor Dinas dibuka pada Hari 5+)
		if GameManager.current_day >= 5:
			var dimas_d: Dictionary = ChapterHelpers.spawn_npc(
				bldg, "NPC_MbakNita_Resepsionis", "res://assets/models/npcs/npc_resepsionis.glb",
				Vector3(-1.55, 0.32, 7.78), 0.0, "Idle",
				"Bicara dengan Mbak Nita (Resepsionis Dinas)", "npc_talk_dimas", 1.0, ""
			)
			ChapterHelpers.configure_dynamic_npc(dimas_d, PackedStringArray(["Idle", "Interact", "Yes"]), "Idle_Talking")
			ch1_sub_npcs["nita"] = dimas_d
			var inter_dimas: Interactable = dimas_d.get("interact", null) as Interactable
			if inter_dimas != null:
				inter_dimas.one_shot = false
			var agus_d: Dictionary = ChapterHelpers.spawn_npc(
				bldg, "NPC_PakAgus_StafRadio", "res://assets/models/npcs/npc_phantom_village.glb",
				Vector3(-6.8, 0.32, 6.0), 90.0, "Idle",
				"Bicara dengan Pak Agus (Staf Radio Polhut)", "npc_talk_agus", 1.0, ""
			)
			ChapterHelpers.configure_dynamic_npc(agus_d, PackedStringArray(["Idle", "Interact", "Idle_FoldArms"]), "Idle_Talking")
			var inter_agus: Interactable = agus_d.get("interact", null) as Interactable
			if inter_agus != null:
				inter_agus.one_shot = false

	# === 7. DETAILING KANTOR DINAS & DESA KALIREJO (Sayap Barat/Timur, Jalan Raya, Pos Kamling, Interior, & MultiMesh) ===
	var detail_root: Node3D = _build_kalirejo_hq_detailing(
		hq_root, bldg, base_y, lot_y, is_ch1_day_mode,
		furn_overrides, conc_mat, wood_mat, dark_wood_mat, metal_mat, dark_trim_mat,
		office_wall_mat, ch5_wall_w, ch5_roof_w, bark_mat, glass_mat, paper_mat
	)
	var is_mob_hq: bool = OS.has_feature("android") or OS.has_feature("mobile")
	_apply_hq_cull(detail_root, 36.0 if is_mob_hq else 46.0, 2.2 if is_mob_hq else 2.0, 14.0 if is_mob_hq else 18.0)

	# Optimasi DC & shadow hygiene untuk kompleks Kalirejo / Kantor Dinas / Pos Induk (lebih rapat di mobile)
	_apply_hq_cull(bldg, 48.0 if is_mob_hq else 68.0, 2.2 if is_mob_hq else 2.0, 16.0 if is_mob_hq else 20.0)
	_cull_hq_interior_props(bldg)
	_apply_hq_cull(ch5_warung, 34.0 if is_mob_hq else 46.0, 2.2 if is_mob_hq else 2.0, 14.0 if is_mob_hq else 18.0)
	_apply_hq_cull(gate_n, 40.0 if is_mob_hq else 52.0, 2.0 if is_mob_hq else 1.8, 16.0 if is_mob_hq else 20.0)
	for hq_ch: Node in hq_root.get_children():
		var nm: String = String(hq_ch.name)
		if nm.begins_with("ParkedCar_"):
			_apply_hq_cull(hq_ch, 36.0 if is_mob_hq else 46.0, 2.0 if is_mob_hq else 1.85, 14.0 if is_mob_hq else 18.0)
		elif nm.begins_with("HqVillageHouse_"):
			var h_dist: float = (34.0 if is_ch1_day_mode else 28.0) if is_mob_hq else (46.0 if is_ch1_day_mode else 38.0)
			_apply_hq_cull(hq_ch, h_dist, 2.6 if is_mob_hq else 2.4, 13.0 if is_mob_hq else 18.0)
		elif nm == "KalirejoVillageLifeProps":
			_apply_hq_cull(hq_ch, 26.0 if is_mob_hq else 34.0, 2.0 if is_mob_hq else 1.80, 12.0 if is_mob_hq else 16.0)
		elif nm == "KalirejoBackFootpaths":
			_apply_hq_cull(hq_ch, 28.0 if is_mob_hq else 36.0, 1.4 if is_mob_hq else 1.20, 16.0 if is_mob_hq else 22.0)
		elif nm == "KalirejoHouseRandomLoot":
			_apply_hq_cull(hq_ch, 18.0 if is_mob_hq else 24.0, 1.2 if is_mob_hq else 1.00, 12.0 if is_mob_hq else 16.0)
		elif nm == "KalirejoCommunalWell":
			_apply_hq_cull(hq_ch, 32.0 if is_mob_hq else 42.0, 1.6 if is_mob_hq else 1.40, 16.0 if is_mob_hq else 22.0)
		elif nm == "KalirejoGangGapura":
			_apply_hq_cull(hq_ch, 36.0 if is_mob_hq else 48.0, 1.6 if is_mob_hq else 1.40, 18.0 if is_mob_hq else 24.0)
		elif nm == "KalirejoLivingLandscape":
			for l_ch: Node in hq_ch.get_children():
				var lnm: String = String(l_ch.name)
				if lnm == "KalirejoSaungSawah" or lnm == "KalirejoSelaBorder" or lnm == "SawahScarecrow":
					_apply_hq_cull(l_ch, 42.0 if is_mob_hq else 54.0, 1.6 if is_mob_hq else 1.40, 18.0 if is_mob_hq else 24.0)

	if not is_ch1_day_mode:
		# 3 Gerbang Sub-Zona Eksplorasi Pos Induk Kehutanan (PBR penuh, khusus Bab 5)
		var mat_g5_conc: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch2b_concrete_pillar.png", "res://assets/textures/ch2b_concrete_pillar.png", Color(0.74, 0.74, 0.72), 0.90, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch2b_concrete_pillar_normal.png", "res://assets/textures/ch2b_concrete_pillar_normal.png")
		var mat_g5_brick: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_depot_brick_aged.jpg", "res://assets/textures/ch4_depot_brick_aged.jpg", Color(0.76, 0.72, 0.68), 0.92, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch4_depot_brick_aged_normal.png", "res://assets/textures/ch4_depot_brick_aged_normal.png")
		var mat_g5_iron: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_iron_oil.jpg", "res://assets/textures/ch4_loco_iron_oil.jpg", Color(0.54, 0.50, 0.46), 0.76, 0.44, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch4_loco_iron_oil_normal.png", "res://assets/textures/ch4_loco_iron_oil_normal.png")
		var ch5_gates: Array[Dictionary] = [
			{
				"name": "Ch5GateGenset",
				"x": 44.0,
				"z": -10.0,
				"rot_y": -90.0,
				"action": "ch5_enter_genset",
				"prompt": "Menuju Rumah Genset & Gardu Listrik Lama",
				"mat_post": mat_g5_conc,
			},
			{
				"name": "Ch5GateRadio",
				"x": -44.0,
				"z": -10.0,
				"rot_y": 90.0,
				"action": "ch5_enter_radio",
				"prompt": "Menuju Menara Pemancar Radio & Gudang Logistik",
				"mat_post": mat_g5_iron,
			},
			{
				"name": "Ch5GateGarasi",
				"x": 0.0,
				"z": -48.0,
				"rot_y": 0.0,
				"action": "ch5_enter_garasi",
				"prompt": "Menuju Garasi Dinas & Tempat Pembakaran Berkas",
				"mat_post": mat_g5_brick,
			},
		]
		for sg5: Dictionary in ch5_gates:
			var gx5: float = float(sg5["x"])
			var gz5: float = float(sg5["z"])
			var gy5: float = TerrainBuilder.height_at(gx5, gz5, false)
			var gnode: Node3D = Node3D.new()
			gnode.name = str(sg5["name"])
			gnode.position = Vector3(gx5, gy5, gz5)
			gnode.rotation_degrees.y = float(sg5["rot_y"])
			hq_root.add_child(gnode)
			var mp5: StandardMaterial3D = sg5["mat_post"] as StandardMaterial3D
			ChapterHelpers.spawn_box(gnode, "PillarL", Vector3(-1.95, 1.6, 0.0), Vector3(0.32, 3.2, 0.32), mp5, true)
			ChapterHelpers.spawn_box(gnode, "PillarR", Vector3(1.95, 1.6, 0.0), Vector3(0.32, 3.2, 0.32), mp5, true)
			ChapterHelpers.spawn_box(gnode, "Header", Vector3(0.0, 3.25, 0.0), Vector3(4.5, 0.28, 0.36), mat_g5_conc, false)
			ChapterHelpers.spawn_box(gnode, "SignPlank", Vector3(0.0, 2.80, 0.18), Vector3(2.9, 0.42, 0.08), mat_g5_iron, false)
			var lg5: OmniLight3D = OmniLight3D.new()
			lg5.position = Vector3(0.0, 2.72, 0.48)
			lg5.light_color = Color(1.0, 0.64, 0.30)
			lg5.light_energy = 1.4
			lg5.omni_range = 8.5
			lg5.shadow_enabled = false
			gnode.add_child(lg5)
			ChapterHelpers.spawn_interactable(gnode, "Int_" + str(sg5["action"]), str(sg5["prompt"]), str(sg5["action"]), Vector3(0.0, 1.25, 0.0), Vector3(3.6, 2.6, 2.4))
			ChapterHelpers.apply_prop_cull(gnode, 62.0, 1.2, 36.0)
		world_root.set_meta("ch5_refs", refs)
	return {"house_lights": hq_lights, "guardian": null, "ch1_sub_npcs": ch1_sub_npcs}


static func _cull_hq_interior_props(bldg: Node3D) -> void:
	if bldg == null:
		return
	for ch: Node in bldg.get_children():
		var nm: String = ch.name
		if (
			nm.begins_with("WinSouth_") or nm.begins_with("WinNorth_")
			or nm.begins_with("WinWest_") or nm.begins_with("WinEast_")
		):
			_set_tree_cull_and_shadow(ch, 26.0 if (OS.has_feature("android") or OS.has_feature("mobile")) else 34.0, true)
		elif (
			nm.begins_with("Lobby") or nm.begins_with("Radio")
			or nm.begins_with("Meeting") or nm.begins_with("MeetChair")
			or nm.begins_with("Archive") or nm.begins_with("Storage")
			or nm.begins_with("Corr") or nm.begins_with("NeonFix_") or nm.begins_with("Darma")
		):
			_set_tree_cull_and_shadow(ch, 15.0 if (OS.has_feature("android") or OS.has_feature("mobile")) else 21.0, true)


static func _set_tree_cull_and_shadow(node: Node, max_dist: float, disable_shadow: bool) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.visibility_range_end = max_dist
		mi.visibility_range_end_margin = 3.0
		if disable_shadow:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for sub: Node in node.get_children():
		_set_tree_cull_and_shadow(sub, max_dist, disable_shadow)


static func _apply_hq_cull(node: Node, max_dist: float, small_shadow_cutoff: float = 0.0, small_dist: float = 0.0) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			var sz_max: float = 99.0
			if mi.mesh != null:
				var aabb_sz: Vector3 = mi.mesh.get_aabb().size
				sz_max = maxf(aabb_sz.x, maxf(aabb_sz.y, aabb_sz.z))
			var is_small: bool = (small_shadow_cutoff > 0.0 and sz_max < small_shadow_cutoff)
			mi.visibility_range_end = small_dist if (is_small and small_dist > 0.0) else max_dist
			mi.visibility_range_end_margin = 4.0
			if is_small:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch.get_child_count() > 0:
			_apply_hq_cull(ch, max_dist, small_shadow_cutoff, small_dist)


static func _spawn_wall_with_window_openings(
	parent: Node3D,
	prefix: String,
	span_start: float,
	span_end: float,
	fixed_coord: float,
	along_z: bool,
	win_centers: Array,
	win_width: float,
	win_y_min: float,
	win_y_max: float,
	base_y: float,
	wall_h: float,
	thickness: float,
	mat: Material
) -> void:
	var sorted_c: Array = win_centers.duplicate()
	sorted_c.sort()
	var cursor: float = span_start
	var wall_top: float = base_y + wall_h
	var full_cy: float = base_y + wall_h * 0.5
	var sill_h: float = maxf(0.05, win_y_min - base_y)
	var sill_cy: float = base_y + sill_h * 0.5
	var lintel_h: float = maxf(0.05, wall_top - win_y_max)
	var lintel_cy: float = win_y_max + lintel_h * 0.5
	var rot_deg: float = 90.0 if along_z else 0.0
	var idx: int = 0
	for c_raw in sorted_c:
		var wc: float = float(c_raw)
		var w_lo: float = maxf(span_start, wc - win_width * 0.5)
		var w_hi: float = minf(span_end, wc + win_width * 0.5)
		if w_lo > cursor + 0.02:
			var seg_len: float = w_lo - cursor
			var seg_mid: float = (cursor + w_lo) * 0.5
			var pos: Vector3 = Vector3(fixed_coord, full_cy, seg_mid) if along_z else Vector3(seg_mid, full_cy, fixed_coord)
			ChapterHelpers.spawn_wall(parent, "%s_P%d" % [prefix, idx], pos, seg_len, wall_h, thickness, rot_deg, mat, true)
		var open_len: float = w_hi - w_lo
		if open_len > 0.05:
			var open_mid: float = (w_lo + w_hi) * 0.5
			var pos_s: Vector3 = Vector3(fixed_coord, sill_cy, open_mid) if along_z else Vector3(open_mid, sill_cy, fixed_coord)
			var pos_l: Vector3 = Vector3(fixed_coord, lintel_cy, open_mid) if along_z else Vector3(open_mid, lintel_cy, fixed_coord)
			ChapterHelpers.spawn_wall(parent, "%s_Sill%d" % [prefix, idx], pos_s, open_len, sill_h, thickness, rot_deg, mat, true)
			ChapterHelpers.spawn_wall(parent, "%s_Lint%d" % [prefix, idx], pos_l, open_len, lintel_h, thickness, rot_deg, mat, true)
		cursor = maxf(cursor, w_hi)
		idx += 1
	if span_end > cursor + 0.02:
		var tail_len: float = span_end - cursor
		var tail_mid: float = (cursor + span_end) * 0.5
		var pos_t: Vector3 = Vector3(fixed_coord, full_cy, tail_mid) if along_z else Vector3(tail_mid, full_cy, fixed_coord)
		ChapterHelpers.spawn_wall(parent, "%s_End" % prefix, pos_t, tail_len, wall_h, thickness, rot_deg, mat, true)


static func _build_kalirejo_hq_detailing(
	hq_root: Node3D,
	bldg: Node3D,
	base_y: float,
	lot_y: float,
	is_ch1_day_mode: bool,
	furn_overrides: Dictionary,
	conc_mat: StandardMaterial3D,
	wood_mat: StandardMaterial3D,
	dark_wood_mat: StandardMaterial3D,
	metal_mat: StandardMaterial3D,
	dark_trim_mat: StandardMaterial3D,
	office_wall_mat: StandardMaterial3D,
	house_wall_mat: StandardMaterial3D,
	clay_roof_mat: StandardMaterial3D,
	bark_mat: StandardMaterial3D,
	glass_mat: StandardMaterial3D,
	paper_mat: StandardMaterial3D
) -> Node3D:
	var det: Node3D = Node3D.new()
	det.name = "KalirejoDetailRoot"
	hq_root.add_child(det)

	var foliage_mat: StandardMaterial3D = StandardMaterial3D.new()
	foliage_mat.albedo_color = Color(0.28, 0.44, 0.22) if is_ch1_day_mode else Color(0.14, 0.24, 0.14)
	foliage_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/mossy_bark.png"):
		foliage_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D
		foliage_mat.uv1_triplanar = true
		foliage_mat.uv1_scale = Vector3(2.2, 2.2, 2.2)
	var bush_clusters: Array[Transform3D] = []
	var lamp_glow_mat: StandardMaterial3D = StandardMaterial3D.new()
	lamp_glow_mat.albedo_color = Color(0.96, 0.94, 0.84)
	lamp_glow_mat.emission_enabled = true
	lamp_glow_mat.emission = Color(1.0, 0.92, 0.72)
	lamp_glow_mat.emission_energy_multiplier = 0.65 if is_ch1_day_mode else 2.2
	var beacon_red_mat: StandardMaterial3D = StandardMaterial3D.new()
	beacon_red_mat.albedo_color = Color(0.85, 0.16, 0.14)
	beacon_red_mat.emission_enabled = true
	beacon_red_mat.emission = Color(0.95, 0.18, 0.14)
	beacon_red_mat.emission_energy_multiplier = 0.8 if is_ch1_day_mode else 2.6
	var crate_mat: StandardMaterial3D = StandardMaterial3D.new()
	crate_mat.albedo_color = Color(0.56, 0.44, 0.30)
	crate_mat.roughness = 0.88
	var wire_mat: StandardMaterial3D = StandardMaterial3D.new()
	wire_mat.albedo_color = Color(0.10, 0.11, 0.12)
	wire_mat.roughness = 0.75

	# --- A. OVERHAUL PROP INTERIOR POS INDUK / KANTOR DINAS (100% GLB PBR di 5 ruangan + koridor) ---
	# 1) Lobi & Koridor Tengah (x: -2.85..2.85, z: -11.8..11.8)
	ChapterHelpers.spawn_glb(bldg, "LobbyWaitChair_0", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(2.15, 0.32, 6.2), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "LobbyWaitChair_1", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(2.15, 0.32, 7.25), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "LobbyNoticeBoardW", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(-2.82, 1.85, 10.2), Vector3(0.0, 90.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "LobbySideCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(2.20, 0.32, 10.2), Vector3(0.0, -18.0, 0.0), Vector3(0.85, 0.85, 0.85))
	WorldBuilder._spawn_invisible_collider(bldg, "LobbySideCrateCol", Vector3(2.20, 0.62, 10.2), Vector3(0.80, 0.60, 0.80))
	ChapterHelpers.spawn_glb(bldg, "LobbySideFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(2.18, 0.84, 10.18), Vector3(0.0, 22.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "LobbyDeskCoffee", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-1.92, 1.15, 8.72), Vector3(0.0, 35.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "LobbyDeskFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-1.18, 1.15, 8.82), Vector3(0.0, -14.0, 0.0), Vector3(0.90, 0.90, 0.90))
	ChapterHelpers.spawn_glb(bldg, "LobbyDeskBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-2.35, 0.32, 9.65), Vector3(0.0, 18.0, 0.0), Vector3(0.95, 0.95, 0.95))
	WorldBuilder._try_spawn_glb(bldg, "res://assets/models/radio_ht.glb", Vector3(-1.05, 1.15, 8.55), Vector3(0.85, 0.85, 0.85), 0.4)
	# Koridor Tengah & Utara (rapi di tepi dinding, jalur tengah bebas)
	ChapterHelpers.spawn_glb(bldg, "CorrToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-2.28, 0.32, 1.8), Vector3(0.0, 12.0, 0.0), Vector3(0.82, 0.82, 0.82))
	WorldBuilder._spawn_invisible_collider(bldg, "CorrToolCrateCol", Vector3(-2.28, 0.62, 1.8), Vector3(0.76, 0.60, 0.72))
	ChapterHelpers.spawn_glb(bldg, "CorrFoldersTop", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-2.28, 0.82, 1.78), Vector3(0.0, -25.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "CorrNorthCabinet", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(2.38, 0.32, -1.8), Vector3(0.0, 180.0, 0.0), Vector3(0.95, 0.95, 0.95), furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "CorrNorthCabinetCol", Vector3(2.38, 1.25, -1.8), Vector3(0.70, 1.90, 2.15))
	ChapterHelpers.spawn_glb(bldg, "CorrNorthPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-2.25, 0.32, -9.8), Vector3(0.0, 42.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "CorrNoticeBoardE", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(2.82, 1.88, 1.6), Vector3(0.0, -90.0, 0.0), Vector3(0.95, 0.95, 0.95))

	# 2) Ruang Radio Pusat (x: -11.8..-3.2, z: 0.2..11.8)
	ChapterHelpers.spawn_glb(bldg, "RadioOpChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-8.95, 0.32, 6.2), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "RadioTelegraphUnit", "res://assets/models/props_ch4/ch4_signal_desk_telegraph.glb", Vector3(-5.2, 0.32, 10.6), Vector3(0.0, 180.0, 0.0), Vector3(0.90, 0.90, 0.90))
	WorldBuilder._spawn_invisible_collider(bldg, "RadioTelegraphCol", Vector3(-5.2, 0.72, 10.6), Vector3(1.5, 0.85, 0.85))
	ChapterHelpers.spawn_glb(bldg, "RadioSouthCabinet", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(-8.4, 0.32, 10.95), Vector3(0.0, 90.0, 0.0), Vector3(0.95, 0.95, 0.95), furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "RadioSouthCabinetCol", Vector3(-8.4, 1.25, 10.95), Vector3(2.2, 1.90, 0.72))
	ChapterHelpers.spawn_glb(bldg, "RadioConsoleCoffee", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-9.75, 1.18, 7.25), Vector3(0.0, 15.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "RadioConsoleFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-9.75, 1.18, 5.20), Vector3(0.0, 28.0, 0.0), Vector3(0.90, 0.90, 0.90))
	ChapterHelpers.spawn_glb(bldg, "RadioFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-4.6, 0.32, 1.35), Vector3(0.0, -35.0, 0.0), Vector3(1.0, 1.0, 1.0))
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_glb(bldg, "RadioHendraBriefcase", "res://assets/models/props_ch4/ch4_hendra_briefcase_radio.glb", Vector3(-9.05, 0.32, 7.75), Vector3(0.0, 52.0, 0.0), Vector3(1.0, 1.0, 1.0))
		ChapterHelpers.spawn_glb(bldg, "RadioBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-9.80, 1.18, 6.75), Vector3(0.0, -20.0, 0.0), Vector3(0.95, 0.95, 0.95))

	# 3) Ruang Rapat Lama (x: 3.2..11.8, z: 0.2..11.8)
	ChapterHelpers.spawn_glb(bldg, "MeetingShelfEast", "res://assets/models/archive_bookshelf.glb", Vector3(11.15, 0.32, 5.4), Vector3(0.0, -90.0, 0.0), Vector3.ONE)
	WorldBuilder._spawn_invisible_collider(bldg, "MeetingShelfEastCol", Vector3(11.15, 1.32, 5.4), Vector3(0.75, 2.0, 2.2))
	ChapterHelpers.spawn_glb(bldg, "MeetingNoticeSouth", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(7.6, 1.92, 11.72), Vector3(0.0, 180.0, 0.0), Vector3(1.0, 1.0, 1.0))
	ChapterHelpers.spawn_glb(bldg, "MeetingCornerCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(10.6, 0.32, 10.6), Vector3(0.0, -28.0, 0.0), Vector3(0.90, 0.90, 0.90))
	WorldBuilder._spawn_invisible_collider(bldg, "MeetingCornerCrateCol", Vector3(10.6, 0.65, 10.6), Vector3(0.85, 0.66, 0.85))
	ChapterHelpers.spawn_glb(bldg, "MeetingFoldersA", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(6.05, 1.12, 5.15), Vector3(0.0, 18.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "MeetingFoldersB", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(9.05, 1.12, 5.65), Vector3(0.0, -32.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "MeetingCoffeeA", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(6.35, 1.12, 5.72), Vector3(0.0, 40.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "MeetingCoffeeB", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(8.75, 1.12, 5.05), Vector3(0.0, -65.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "MeetingLogbook", "res://assets/models/darma_logbook.glb", Vector3(8.35, 1.13, 5.45), Vector3(0.0, 12.0, 0.0), Vector3(1.0, 1.0, 1.0))
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_glb(bldg, "MeetingSpilledFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(5.15, 0.32, 8.85), Vector3(0.0, 68.0, 0.0), Vector3(0.95, 0.95, 0.95))
		ChapterHelpers.spawn_glb(bldg, "MeetingAskewChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(4.85, 0.32, 9.85), Vector3(0.0, 128.0, 0.0), Vector3.ONE, furn_overrides)

	# 4) Ruang Arsip Terkunci (x: -11.8..-3.2, z: -11.8..-0.2)
	ChapterHelpers.spawn_glb(bldg, "ArchiveDeskChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-8.2, 0.32, -7.45), Vector3.ZERO, Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "ArchiveShelfNorthW", "res://assets/models/archive_bookshelf.glb", Vector3(-9.4, 0.32, -11.15), Vector3(0.0, 90.0, 0.0), Vector3.ONE)
	WorldBuilder._spawn_invisible_collider(bldg, "ArchiveShelfNorthWCol", Vector3(-9.4, 1.32, -11.15), Vector3(2.2, 2.0, 0.75))
	ChapterHelpers.spawn_glb(bldg, "ArchiveShelfNorthE", "res://assets/models/archive_bookshelf.glb", Vector3(-6.4, 0.32, -11.15), Vector3(0.0, 90.0, 0.0), Vector3.ONE)
	WorldBuilder._spawn_invisible_collider(bldg, "ArchiveShelfNorthECol", Vector3(-6.4, 1.32, -11.15), Vector3(2.2, 2.0, 0.75))
	ChapterHelpers.spawn_glb(bldg, "ArchiveCabinetNE", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(-4.1, 0.32, -10.85), Vector3(0.0, -90.0, 0.0), Vector3(0.95, 0.95, 0.95), furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "ArchiveCabinetNECol", Vector3(-4.1, 1.25, -10.85), Vector3(2.1, 1.90, 0.72))
	ChapterHelpers.spawn_glb(bldg, "ArchiveDeskFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-8.82, 1.14, -6.32), Vector3(0.0, -22.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "ArchiveDeskCoffee", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-7.42, 1.14, -6.28), Vector3(0.0, 30.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "ArchiveFloorFolders", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-6.35, 0.32, -8.85), Vector3(0.0, 44.0, 0.0), Vector3(1.0, 1.0, 1.0))
	ChapterHelpers.spawn_glb(bldg, "ArchiveDeskBoots", "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-7.05, 0.32, -7.55), Vector3(0.0, -15.0, 0.0), Vector3(0.95, 0.95, 0.95))
	if not is_ch1_day_mode:
		ChapterHelpers.spawn_glb(bldg, "ArchiveBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-8.92, 1.14, -6.78), Vector3(0.0, 25.0, 0.0), Vector3(0.95, 0.95, 0.95))

	# 5) Gudang Peralatan (x: 3.2..11.8, z: -11.8..-0.2)
	ChapterHelpers.spawn_glb(bldg, "StorageWorkbench", "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(6.6, 0.32, -10.55), Vector3.ZERO, Vector3(0.95, 0.95, 0.95))
	WorldBuilder._spawn_invisible_collider(bldg, "StorageWorkbenchCol", Vector3(6.6, 0.72, -10.55), Vector3(2.2, 0.85, 0.95))
	ChapterHelpers.spawn_glb(bldg, "StorageChainsaw", "res://assets/models/props_ch2/ch2_chainsaw_vintage.glb", Vector3(6.55, 1.18, -10.50), Vector3(0.0, 24.0, 0.0), Vector3(0.92, 0.92, 0.92))
	ChapterHelpers.spawn_glb(bldg, "StorageToolCrateA", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(8.85, 0.32, -10.55), Vector3(0.0, -12.0, 0.0), Vector3(0.95, 0.95, 0.95))
	WorldBuilder._spawn_invisible_collider(bldg, "StorageToolCrateACol", Vector3(8.85, 0.68, -10.55), Vector3(0.95, 0.72, 0.85))
	ChapterHelpers.spawn_glb(bldg, "StorageToolCrateB", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.35, 0.32, -10.15), Vector3(0.0, 20.0, 0.0), Vector3(0.90, 0.90, 0.90))
	WorldBuilder._spawn_invisible_collider(bldg, "StorageToolCrateBCol", Vector3(4.35, 0.65, -10.15), Vector3(0.88, 0.66, 0.82))
	ChapterHelpers.spawn_glb(bldg, "StorageMealCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(4.35, 0.32, -8.55), Vector3(0.0, 8.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "StorageOilDrums", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(10.55, 0.32, -10.45), Vector3(0.0, -35.0, 0.0), Vector3(0.90, 0.90, 0.90))
	WorldBuilder._spawn_invisible_collider(bldg, "StorageOilDrumsCol", Vector3(10.55, 0.82, -10.45), Vector3(1.25, 1.0, 1.25))
	ChapterHelpers.spawn_glb(bldg, "StorageJerrycanA", "res://assets/models/fuel_jerrycan.glb", Vector3(5.15, 0.32, -10.65), Vector3(0.0, 28.0, 0.0), Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(bldg, "StorageJerrycanB", "res://assets/models/fuel_jerrycan.glb", Vector3(5.65, 0.32, -10.45), Vector3(0.0, -16.0, 0.0), Vector3(1.05, 1.05, 1.05))
	ChapterHelpers.spawn_glb(bldg, "StorageShovel", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(4.05, 0.32, -1.15), Vector3(0.0, 38.0, 0.0), Vector3(0.95, 0.95, 0.95))
	ChapterHelpers.spawn_glb(bldg, "StorageFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(9.35, 0.32, -1.55), Vector3(0.0, -45.0, 0.0), Vector3(1.0, 1.0, 1.0))

	# --- B. HALAMAN DEPAN & PAGAR KELILING KANTOR DINAS (z = 12..20) ---
	# Pagar tembok rendah + pilar sudut + rel besi atas (bukaan gerbang utama x = -3.8..+3.8)
	ChapterHelpers.spawn_box(det, "OfficeFrontWallW", Vector3(-15.9, base_y + 0.58, 20.0), Vector3(24.2, 1.16, 0.28), conc_mat, true)
	ChapterHelpers.spawn_box(det, "OfficeFrontRailW", Vector3(-15.9, base_y + 1.32, 20.0), Vector3(24.2, 0.08, 0.08), dark_trim_mat, false)
	ChapterHelpers.spawn_box(det, "OfficeFrontWallE", Vector3(15.9, base_y + 0.58, 20.0), Vector3(24.2, 1.16, 0.28), conc_mat, true)
	ChapterHelpers.spawn_box(det, "OfficeFrontRailE", Vector3(15.9, base_y + 1.32, 20.0), Vector3(24.2, 0.08, 0.08), dark_trim_mat, false)
	for gpx: float in [-28.0, -16.0, -3.8, 3.8, 16.0, 28.0]:
		var is_gate_p: bool = absf(gpx) < 4.5
		var ph: float = 1.85 if is_gate_p else 1.48
		ChapterHelpers.spawn_box(det, "FrontPillar_%d" % int(gpx), Vector3(gpx, base_y + ph * 0.5, 20.0), Vector3(0.46, ph, 0.46), conc_mat, true)
		ChapterHelpers.spawn_box(det, "FrontPillarCap_%d" % int(gpx), Vector3(gpx, base_y + ph + 0.06, 20.0), Vector3(0.56, 0.12, 0.56), dark_trim_mat, false)
	# Paving halaman apel sekitar tiang bendera + pot tanaman & bangku tunggu teras kantor
	ChapterHelpers.spawn_box(det, "FlagPlazaPad", Vector3(-6.4, base_y + 0.04, 17.2), Vector3(4.6, 0.08, 4.2), conc_mat, true)
	ChapterHelpers.spawn_glb(bldg, "ExteriorNoticeBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(2.45, 1.92, 12.16), Vector3.ZERO, Vector3(0.75, 0.75, 0.75), furn_overrides)
	if ResourceLoader.exists("res://assets/textures/pos_sektor4_notice_board.png"):
		var ext_not_mat: StandardMaterial3D = StandardMaterial3D.new()
		ext_not_mat.albedo_texture = ResourceLoader.load("res://assets/textures/pos_sektor4_notice_board.png") as Texture2D
		ext_not_mat.roughness = 0.86
		WorldBuilder._spawn_textured_quad(bldg, "ExteriorNoticePoster", Vector3(2.12, 1.93, 12.22), Vector2(0.56, 0.42), 0.0, ext_not_mat)
	if ResourceLoader.exists("res://assets/textures/ch1_calendar_1996.png"):
		var ext_cal_mat: StandardMaterial3D = StandardMaterial3D.new()
		ext_cal_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch1_calendar_1996.png") as Texture2D
		ext_cal_mat.roughness = 0.86
		WorldBuilder._spawn_textured_quad(bldg, "ExteriorNoticeCal", Vector3(2.78, 1.91, 12.22), Vector2(0.36, 0.38), 0.0, ext_cal_mat)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 5.8
		ChapterHelpers.spawn_box(det, "PorchBenchSeat_%d" % int(side_s), Vector3(bx, base_y + 0.50, 13.05), Vector3(2.2, 0.10, 0.52), wood_mat, true)
		ChapterHelpers.spawn_box(det, "PorchBenchLegA_%d" % int(side_s), Vector3(bx - 0.85, base_y + 0.25, 13.05), Vector3(0.14, 0.50, 0.46), dark_trim_mat, false)
		ChapterHelpers.spawn_box(det, "PorchBenchLegB_%d" % int(side_s), Vector3(bx + 0.85, base_y + 0.25, 13.05), Vector3(0.14, 0.50, 0.46), dark_trim_mat, false)
		var px: float = side_s * 3.55
		ChapterHelpers.spawn_box(det, "TerracePlanter_%d" % int(side_s), Vector3(px, base_y + 0.34, 14.5), Vector3(1.15, 0.68, 1.15), conc_mat, true)
		for b_off: Array in [[Vector3(0.0, 0.88, 0.0), Vector3(1.05, 0.78, 1.05)], [Vector3(-0.26, 0.78, 0.22), Vector3(0.68, 0.58, 0.68)], [Vector3(0.26, 0.82, -0.20), Vector3(0.72, 0.62, 0.70)], [Vector3(0.18, 0.76, 0.26), Vector3(0.62, 0.52, 0.64)]]:
			var bo: Vector3 = b_off[0] as Vector3
			var bs: Vector3 = b_off[1] as Vector3
			bush_clusters.append(Transform3D(Basis.from_scale(bs), Vector3(px + bo.x, base_y + bo.y, 14.5 + bo.z)))

	# --- C. SAYAP BARAT KANTOR (Pos Jaga Satpam, Menara Antena Radio 11m, & Rumah Genset) ---
	# 1) Pos Jaga Satpam di dekat gerbang barat (x = -16.8, z = 16.0)
	var gy: float = TerrainBuilder.height_at(-16.8, 16.0, false)
	var guard_post: Node3D = Node3D.new()
	guard_post.name = "OfficeGuardPost"
	guard_post.position = Vector3(-16.8, gy, 16.0)
	det.add_child(guard_post)
	ChapterHelpers.spawn_box(guard_post, "Floor", Vector3(0.0, 0.14, 0.0), Vector3(3.4, 0.28, 3.2), conc_mat, true)
	ChapterHelpers.spawn_box(guard_post, "BackWall", Vector3(0.0, 1.48, -1.48), Vector3(3.2, 2.50, 0.20), office_wall_mat, true)
	ChapterHelpers.spawn_box(guard_post, "LeftWall", Vector3(-1.50, 1.48, 0.0), Vector3(0.20, 2.50, 2.96), office_wall_mat, true)
	ChapterHelpers.spawn_box(guard_post, "RightWallLow", Vector3(1.50, 0.78, 0.0), Vector3(0.20, 1.12, 2.96), office_wall_mat, true)
	ChapterHelpers.spawn_box(guard_post, "FrontWallLow", Vector3(0.0, 0.78, 1.48), Vector3(3.2, 1.12, 0.20), office_wall_mat, true)
	ChapterHelpers.spawn_box(guard_post, "FrontGlass", Vector3(0.0, 1.85, 1.48), Vector3(2.8, 1.02, 0.05), glass_mat, false)
	ChapterHelpers.spawn_box(guard_post, "Desk", Vector3(0.0, 0.98, 1.02), Vector3(2.6, 0.08, 0.56), wood_mat, true)
	ChapterHelpers.spawn_glb(guard_post, "GuardChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(0.0, 0.28, 0.15), Vector3.ZERO, Vector3.ONE, furn_overrides)
	var gp_roof: MeshInstance3D = ChapterHelpers.spawn_box(guard_post, "Roof", Vector3(0.0, 2.86, 0.08), Vector3(4.1, 0.20, 3.9), clay_roof_mat, false)
	gp_roof.rotation_degrees.x = 6.0
	for gcx: float in [-1.52, 1.52]:
		ChapterHelpers.spawn_box(guard_post, "CornerPost_%d" % int(gcx * 10), Vector3(gcx, 1.50, 1.48), Vector3(0.16, 2.55, 0.16), dark_trim_mat, true)

	# 2) Menara Antena Radio Pemancar (11m) di sisi barat Ruang Radio (x = -16.5, z = 5.5)
	var ty: float = TerrainBuilder.height_at(-16.5, 5.5, false)
	var tower: Node3D = Node3D.new()
	tower.name = "OfficeRadioTower"
	tower.position = Vector3(-16.5, ty, 5.5)
	det.add_child(tower)
	ChapterHelpers.spawn_box(tower, "TowerBase", Vector3(0.0, 0.22, 0.0), Vector3(2.4, 0.44, 2.4), conc_mat, true)
	for lx: float in [-0.75, 0.75]:
		for lz: float in [-0.75, 0.75]:
			ChapterHelpers.spawn_box(tower, "Leg_%d_%d" % [int(lx * 10), int(lz * 10)], Vector3(lx, 5.6, lz), Vector3(0.11, 10.6, 0.11), metal_mat, true)
	for ring_y: float in [2.2, 4.4, 6.6, 8.8, 10.6]:
		ChapterHelpers.spawn_box(tower, "BraceN_%d" % int(ring_y), Vector3(0.0, ring_y, -0.75), Vector3(1.56, 0.08, 0.08), dark_trim_mat, false)
		ChapterHelpers.spawn_box(tower, "BraceS_%d" % int(ring_y), Vector3(0.0, ring_y, 0.75), Vector3(1.56, 0.08, 0.08), dark_trim_mat, false)
		ChapterHelpers.spawn_box(tower, "BraceW_%d" % int(ring_y), Vector3(-0.75, ring_y, 0.0), Vector3(0.08, 0.08, 1.56), dark_trim_mat, false)
		ChapterHelpers.spawn_box(tower, "BraceE_%d" % int(ring_y), Vector3(0.75, ring_y, 0.0), Vector3(0.08, 0.08, 1.56), dark_trim_mat, false)
	ChapterHelpers.spawn_box(tower, "AntennaMast", Vector3(0.0, 12.1, 0.0), Vector3(0.07, 3.0, 0.07), metal_mat, false)
	ChapterHelpers.spawn_box(tower, "AntennaDishBar", Vector3(0.0, 11.4, 0.0), Vector3(2.4, 0.06, 0.06), metal_mat, false)
	ChapterHelpers.spawn_box(tower, "TowerBeacon", Vector3(0.0, 13.65, 0.0), Vector3(0.22, 0.22, 0.22), beacon_red_mat, false)

	# 3) Rumah Genset & Gudang Logistik Terbuka di barat laut kantor (x = -19.5, z = -4.5)
	var gen_y: float = TerrainBuilder.height_at(-19.5, -4.5, false)
	var gen_shed: Node3D = Node3D.new()
	gen_shed.name = "OfficeGeneratorShed"
	gen_shed.position = Vector3(-19.5, gen_y, -4.5)
	det.add_child(gen_shed)
	ChapterHelpers.spawn_box(gen_shed, "Pad", Vector3(0.0, 0.12, 0.0), Vector3(5.6, 0.24, 4.4), conc_mat, true)
	var gs_roof: MeshInstance3D = ChapterHelpers.spawn_box(gen_shed, "Roof", Vector3(0.0, 2.75, 0.0), Vector3(6.2, 0.16, 5.0), metal_mat, false)
	gs_roof.rotation_degrees.z = -7.0
	for gx_p: float in [-2.55, 2.55]:
		for gz_p: float in [-1.95, 1.95]:
			ChapterHelpers.spawn_box(gen_shed, "Post_%d_%d" % [int(gx_p * 10), int(gz_p * 10)], Vector3(gx_p, 1.42, gz_p), Vector3(0.14, 2.65, 0.14), dark_trim_mat, true)
	WorldBuilder._try_spawn_glb(gen_shed, "res://assets/models/genset.glb", Vector3(-0.85, 0.24, 0.0), Vector3(1.15, 1.15, 1.15), PI * 0.5)
	WorldBuilder._spawn_invisible_collider(gen_shed, "GensetCol", Vector3(-0.85, 0.85, 0.0), Vector3(1.6, 1.2, 1.2))
	WorldBuilder._try_spawn_glb(gen_shed, "res://assets/models/fuel_jerrycan.glb", Vector3(1.25, 0.24, 0.85), Vector3(1.1, 1.1, 1.1), 0.35)
	WorldBuilder._try_spawn_glb(gen_shed, "res://assets/models/fuel_jerrycan.glb", Vector3(1.75, 0.24, 0.55), Vector3(1.1, 1.1, 1.1), -0.5)
	ChapterHelpers.spawn_box(gen_shed, "SupplyCrate1", Vector3(1.45, 0.60, -1.05), Vector3(1.1, 0.72, 0.9), crate_mat, true)
	ChapterHelpers.spawn_box(gen_shed, "SupplyCrate2", Vector3(1.40, 1.24, -1.02), Vector3(0.75, 0.56, 0.72), crate_mat, false)

	# --- D. SAYAP TIMUR KANTOR (Carport Mobil Dinas, Tumpukan Kayu Sitaan, & Taman Timur) ---
	# 1) Carport / Kanopi Parkir Staf (x = 18.8, z = 8.5) + 1 mobil dinas Perhutani
	var cp_y: float = TerrainBuilder.height_at(18.8, 8.5, false)
	var carport: Node3D = Node3D.new()
	carport.name = "OfficeEastCarport"
	carport.position = Vector3(18.8, cp_y, 8.5)
	det.add_child(carport)
	ChapterHelpers.spawn_box(carport, "Pad", Vector3(0.0, 0.08, 0.0), Vector3(6.6, 0.16, 7.6), conc_mat, true)
	var cp_roof: MeshInstance3D = ChapterHelpers.spawn_box(carport, "Roof", Vector3(0.0, 3.05, 0.0), Vector3(7.2, 0.16, 8.2), metal_mat, false)
	cp_roof.rotation_degrees.z = 5.0
	for cpx: float in [-3.1, 3.1]:
		for cpz: float in [-3.5, 3.5]:
			ChapterHelpers.spawn_box(carport, "Post_%d_%d" % [int(cpx * 10), int(cpz * 10)], Vector3(cpx, 1.56, cpz), Vector3(0.16, 2.95, 0.16), dark_trim_mat, true)
	ChapterHelpers.spawn_glb(carport, "EastServiceCar", "res://assets/models/ch5/ch5_service_car.glb", Vector3(0.0, 0.16, 0.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(carport, "EastServiceCarCol", Vector3(0.0, 1.05, 0.2), Vector3(2.15, 1.9, 4.5))
	ChapterHelpers.spawn_box(carport, "WheelStop", Vector3(0.0, 0.24, -2.55), Vector3(2.2, 0.18, 0.24), dark_trim_mat, false)

	# 2) Tumpukan Kayu Sitaan Polhut (x = 19.2, z = -3.8) dengan MultiMesh batang kayu (1 draw call!)
	var log_y: float = TerrainBuilder.height_at(19.2, -3.8, false)
	var log_mesh: CylinderMesh = CylinderMesh.new()
	log_mesh.top_radius = 0.24
	log_mesh.bottom_radius = 0.26
	log_mesh.height = 4.6
	log_mesh.radial_segments = 8
	var log_xforms: Array[Transform3D] = []
	var log_basis: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	for row_i: int in range(3):
		var count_r: int = 5 - row_i
		for col_i: int in range(count_r):
			var lz_off: float = (float(col_i) - float(count_r - 1) * 0.5) * 0.54
			var ly_off: float = 0.26 + float(row_i) * 0.44
			log_xforms.append(Transform3D(log_basis, Vector3(19.2, log_y + ly_off, -3.8 + lz_off)))
	var log_mm: MultiMesh = MultiMesh.new()
	log_mm.transform_format = MultiMesh.TRANSFORM_3D
	log_mm.mesh = log_mesh
	log_mm.instance_count = log_xforms.size()
	for li: int in range(log_xforms.size()):
		log_mm.set_instance_transform(li, log_xforms[li])
	var log_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	log_mmi.name = "SeizedTimberStackMM"
	log_mmi.multimesh = log_mm
	log_mmi.material_override = bark_mat
	det.add_child(log_mmi)
	WorldBuilder._spawn_invisible_collider(det, "SeizedTimberCol", Vector3(19.2, log_y + 0.75, -3.8), Vector3(4.8, 1.5, 2.8))
	for sx_p: float in [17.4, 21.0]:
		for sz_p: float in [-5.35, -2.25]:
			ChapterHelpers.spawn_box(det, "TimberStake_%d_%d" % [int(sx_p), int(sz_p)], Vector3(sx_p, log_y + 0.75, sz_p), Vector3(0.12, 1.5, 0.12), dark_wood_mat, false)

	# 3) Taman Timur & Bangku Istirahat (x = 14.5, z = 16.8)
	ChapterHelpers.spawn_box(det, "EastGardenPlanter", Vector3(14.5, base_y + 0.30, 16.8), Vector3(3.6, 0.60, 1.6), conc_mat, true)
	for eg_x: float in [13.3, 14.5, 15.7]:
		for b_off: Array in [[Vector3(0.0, 0.84, 0.0), Vector3(1.02, 0.74, 0.98)], [Vector3(-0.24, 0.74, 0.24), Vector3(0.66, 0.54, 0.66)], [Vector3(0.24, 0.76, -0.22), Vector3(0.68, 0.56, 0.68)]]:
			var bo: Vector3 = b_off[0] as Vector3
			var bs: Vector3 = b_off[1] as Vector3
			bush_clusters.append(Transform3D(Basis.from_scale(bs), Vector3(eg_x + bo.x, base_y + bo.y, 16.8 + bo.z)))
	ChapterHelpers.spawn_box(det, "EastParkBench", Vector3(10.8, base_y + 0.38, 17.6), Vector3(1.65, 0.055, 0.40), wood_mat, true)
	ChapterHelpers.spawn_box(det, "EastParkBenchBack", Vector3(10.8, base_y + 0.70, 17.42), Vector3(1.65, 0.34, 0.055), wood_mat, false)
	ChapterHelpers.spawn_box(det, "EastParkBenchLegL", Vector3(10.12, base_y + 0.18, 17.6), Vector3(0.07, 0.36, 0.34), dark_wood_mat, false)
	ChapterHelpers.spawn_box(det, "EastParkBenchLegR", Vector3(11.48, base_y + 0.18, 17.6), Vector3(0.07, 0.36, 0.34), dark_wood_mat, false)

	# --- E. KORIDOR JALAN RAYA (Tiang Listrik, Lampu Jalan, Kabel Gantung, & Plang Arah) ---
	var pole_xs: Array[float] = [-42.0, -26.0, -10.0, 10.0, 26.0, 42.0]
	for p_idx: int in range(pole_xs.size()):
		var px_r: float = pole_xs[p_idx]
		var z_side: float = 20.6 if (p_idx % 2 == 0) else 27.4
		var py_r: float = TerrainBuilder.height_at(px_r, z_side, false)
		ChapterHelpers.spawn_box(det, "RoadPole_%d" % p_idx, Vector3(px_r, py_r + 3.4, z_side), Vector3(0.20, 6.8, 0.20), dark_wood_mat, true)
		ChapterHelpers.spawn_box(det, "RoadPoleCross_%d" % p_idx, Vector3(px_r, py_r + 6.45, z_side), Vector3(0.10, 0.10, 1.35), dark_trim_mat, false)
		var arm_dir: float = 1.0 if z_side < 24.0 else -1.0
		ChapterHelpers.spawn_box(det, "RoadLampArm_%d" % p_idx, Vector3(px_r, py_r + 5.85, z_side + arm_dir * 0.72), Vector3(0.08, 0.08, 1.45), metal_mat, false)
		ChapterHelpers.spawn_box(det, "RoadLampHead_%d" % p_idx, Vector3(px_r, py_r + 5.74, z_side + arm_dir * 1.35), Vector3(0.32, 0.14, 0.44), lamp_glow_mat, false)
		if p_idx < pole_xs.size() - 1:
			var nx_r: float = pole_xs[p_idx + 1]
			var nz_side: float = 20.6 if ((p_idx + 1) % 2 == 0) else 27.4
			var p_start: Vector3 = Vector3(px_r, py_r + 6.45, z_side)
			var p_end: Vector3 = Vector3(nx_r, TerrainBuilder.height_at(nx_r, nz_side, false) + 6.45, nz_side)
			var wire_mid: Vector3 = (p_start + p_end) * 0.5
			var wire_len: float = p_start.distance_to(p_end)
			var wire_mi: MeshInstance3D = ChapterHelpers.spawn_box(det, "PowerWire_%d" % p_idx, wire_mid, Vector3(0.035, 0.035, wire_len), wire_mat, false)
			if wire_len > 0.05:
				wire_mi.basis = Basis.looking_at((p_end - p_start) / wire_len, Vector3.UP)
	# Plang Penunjuk Arah Desa & Hutan Larangan di sisi selatan jalan (x = 7.6, z = 28.2)
	var sy_dir: float = TerrainBuilder.height_at(7.6, 28.2, false)
	ChapterHelpers.spawn_box(det, "DirSignPost", Vector3(7.6, sy_dir + 1.35, 28.2), Vector3(0.12, 2.7, 0.12), dark_wood_mat, true)
	ChapterHelpers.spawn_box(det, "DirSignBoardTop", Vector3(7.6, sy_dir + 2.32, 28.10), Vector3(2.15, 0.34, 0.06), dark_trim_mat, false)
	ChapterHelpers.spawn_box(det, "DirSignBoardBot", Vector3(7.6, sy_dir + 1.88, 28.10), Vector3(1.90, 0.34, 0.06), dark_trim_mat, false)
	var dir_lbl: Label3D = Label3D.new()
	dir_lbl.name = "DirSignText"
	dir_lbl.text = "< POS SEKTOR IV  |  KALIREJO >"
	dir_lbl.font_size = 18
	dir_lbl.pixel_size = 0.0040
	dir_lbl.modulate = Color(0.94, 0.96, 0.98)
	dir_lbl.outline_size = 6
	dir_lbl.position = Vector3(7.6, sy_dir + 2.32, 28.06)
	dir_lbl.rotation_degrees.y = 180.0
	det.add_child(dir_lbl)
	var dir_lbl_bot: Label3D = Label3D.new()
	dir_lbl_bot.name = "DirSignTextBot"
	dir_lbl_bot.text = "KANTOR DINAS KEHUTANAN ^"
	dir_lbl_bot.font_size = 16
	dir_lbl_bot.pixel_size = 0.0038
	dir_lbl_bot.modulate = Color(0.92, 0.90, 0.80)
	dir_lbl_bot.outline_size = 5
	dir_lbl_bot.position = Vector3(7.6, sy_dir + 1.88, 28.06)
	dir_lbl_bot.rotation_degrees.y = 180.0
	det.add_child(dir_lbl_bot)

	# --- F. DESA KALIREJO (Pos Kamling / Gardu Ronda, Detail Warung, & Halaman Rumah Warga) ---
	# Pos Kamling / Gardu Ronda di sisi timur seberang halte (x = 11.2, z = 31.8)
	var ky: float = TerrainBuilder.height_at(15.2, 31.8, false)
	var kamling: Node3D = Node3D.new()
	kamling.name = "KalirejoPosKamling"
	kamling.position = Vector3(15.2, ky, 31.8)
	det.add_child(kamling)
	ChapterHelpers.spawn_box(kamling, "Deck", Vector3(0.0, 0.42, 0.0), Vector3(3.4, 0.24, 3.0), wood_mat, true)
	ChapterHelpers.spawn_box(kamling, "BasePlinth", Vector3(0.0, 0.16, 0.0), Vector3(3.2, 0.32, 2.8), conc_mat, true)
	ChapterHelpers.spawn_box(kamling, "BackRail", Vector3(0.0, 0.98, 1.38), Vector3(3.2, 0.14, 0.10), dark_wood_mat, false)
	ChapterHelpers.spawn_box(kamling, "SideRailL", Vector3(-1.58, 0.98, 0.0), Vector3(0.10, 0.14, 2.8), dark_wood_mat, false)
	ChapterHelpers.spawn_box(kamling, "SideRailR", Vector3(1.58, 0.98, 0.0), Vector3(0.10, 0.14, 2.8), dark_wood_mat, false)
	for kx_p: float in [-1.52, 1.52]:
		for kz_p: float in [-1.32, 1.32]:
			ChapterHelpers.spawn_box(kamling, "Post_%d_%d" % [int(kx_p * 10), int(kz_p * 10)], Vector3(kx_p, 1.55, kz_p), Vector3(0.16, 2.55, 0.16), dark_wood_mat, true)
	var kr_f: MeshInstance3D = ChapterHelpers.spawn_box(kamling, "RoofFront", Vector3(0.0, 3.05, -0.82), Vector3(4.1, 0.18, 2.15), clay_roof_mat, false)
	kr_f.rotation_degrees.x = -20.0
	var kr_b: MeshInstance3D = ChapterHelpers.spawn_box(kamling, "RoofBack", Vector3(0.0, 3.05, 0.82), Vector3(4.1, 0.18, 2.15), clay_roof_mat, false)
	kr_b.rotation_degrees.x = 20.0
	ChapterHelpers.spawn_box(kamling, "Kentongan", Vector3(-1.35, 1.88, -1.25), Vector3(0.16, 0.62, 0.16), bark_mat, false)

	# Detail samping Warung Kalirejo (peti kayu GLB, drum air GLB, & pot tanaman organik)
	var w_side_y: float = TerrainBuilder.height_at(6.8, 38.6, false)
	if not WorldBuilder._try_spawn_glb(det, "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(6.8, w_side_y, 38.6), Vector3(0.95, 0.95, 0.95), 0.4):
		ChapterHelpers.spawn_box(det, "WarungDrumTrash", Vector3(6.8, w_side_y + 0.44, 38.6), Vector3(0.58, 0.88, 0.58), metal_mat, true)
	var w_crate_y: float = TerrainBuilder.height_at(-6.8, 39.2, false)
	if not WorldBuilder._try_spawn_glb(det, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-6.8, w_crate_y, 39.2), Vector3(1.05, 1.05, 1.05), 0.22):
		ChapterHelpers.spawn_box(det, "WarungCrateStack", Vector3(-6.8, w_crate_y + 0.36, 39.2), Vector3(0.95, 0.72, 0.75), crate_mat, true)
	var w_plt_y: float = TerrainBuilder.height_at(-6.8, 37.6, false)
	ChapterHelpers.spawn_box(det, "WarungPlanter", Vector3(-6.8, w_plt_y + 0.30, 37.6), Vector3(0.9, 0.60, 0.9), conc_mat, true)
	for b_off: Array in [[Vector3(0.0, 0.78, 0.0), Vector3(0.88, 0.66, 0.88)], [Vector3(-0.20, 0.70, 0.18), Vector3(0.58, 0.48, 0.58)], [Vector3(0.20, 0.72, -0.18), Vector3(0.60, 0.50, 0.60)]]:
		var bo: Vector3 = b_off[0] as Vector3
		var bs: Vector3 = b_off[1] as Vector3
		bush_clusters.append(Transform3D(Basis.from_scale(bs), Vector3(-6.8 + bo.x, w_plt_y + bo.y, 37.6 + bo.z)))

	# Detail pot tanaman organik di sisi Ruko & Warung pinggir jalan
	for hx_d: float in [-31.0, -21.2, 23.4, 33.0]:
		var hy_d: float = TerrainBuilder.height_at(hx_d, 35.6, false)
		ChapterHelpers.spawn_box(det, "HousePlanter_%d" % int(hx_d), Vector3(hx_d, hy_d + 0.28, 35.6), Vector3(0.80, 0.54, 0.80), conc_mat, true)
		for b_off: Array in [[Vector3(0.0, 0.72, 0.0), Vector3(0.78, 0.58, 0.78)], [Vector3(-0.16, 0.64, 0.14), Vector3(0.50, 0.44, 0.50)]]:
			var bo: Vector3 = b_off[0] as Vector3
			var bs: Vector3 = b_off[1] as Vector3
			bush_clusters.append(Transform3D(Basis.from_scale(bs), Vector3(hx_d + bo.x, hy_d + bo.y, 35.6 + bo.z)))
	if not bush_clusters.is_empty():
		var bush_sph: SphereMesh = SphereMesh.new()
		bush_sph.radius = 0.42
		bush_sph.height = 0.76
		bush_sph.radial_segments = 10
		bush_sph.rings = 6
		var bush_mm: MultiMesh = MultiMesh.new()
		bush_mm.transform_format = MultiMesh.TRANSFORM_3D
		bush_mm.mesh = bush_sph
		bush_mm.instance_count = bush_clusters.size()
		for bi: int in range(bush_clusters.size()):
			bush_mm.set_instance_transform(bi, bush_clusters[bi])
		var bush_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		bush_mmi.name = "KalirejoOrganicBushesMM"
		bush_mmi.multimesh = bush_mm
		bush_mmi.material_override = foliage_mat
		bush_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bush_mmi.visibility_range_end = 42.0
		det.add_child(bush_mmi)
	for cl_z: float in [64.0, 92.0, 114.0]:
		var cl_x: float = TerrainBuilder.kalirejo_gang_x(cl_z) + 4.4
		var g_y: float = TerrainBuilder.height_at(cl_x, cl_z, false)
		ChapterHelpers.spawn_box(det, "ClothesPostL_%d" % int(cl_z), Vector3(cl_x, g_y + 1.1, cl_z - 1.5), Vector3(0.10, 2.2, 0.10), dark_wood_mat, true)
		ChapterHelpers.spawn_box(det, "ClothesPostR_%d" % int(cl_z), Vector3(cl_x, g_y + 1.1, cl_z + 1.5), Vector3(0.10, 2.2, 0.10), dark_wood_mat, true)
		ChapterHelpers.spawn_box(det, "ClothesLine_%d" % int(cl_z), Vector3(cl_x, g_y + 2.05, cl_z), Vector3(0.03, 0.03, 3.0), wire_mat, false)

	# --- G. PALANG HORIZONTAL PAGAR PARKIR UTARA (MultiMesh 1 draw call!) ---
	var rail_mesh: BoxMesh = BoxMesh.new()
	rail_mesh.size = Vector3(4.0, 0.12, 0.10)
	var rail_xforms: Array[Transform3D] = []
	var rot_z_basis: Basis = Basis(Vector3.UP, PI * 0.5)
	for rfz: int in range(-44, -12, 4):
		for ry_off: float in [0.65, 1.45]:
			rail_xforms.append(Transform3D(rot_z_basis, Vector3(-22.5, lot_y + ry_off, float(rfz))))
			rail_xforms.append(Transform3D(rot_z_basis, Vector3(22.5, lot_y + ry_off, float(rfz))))
	for rfx: int in range(-20, 21, 4):
		if absf(float(rfx)) < 5.5:
			continue
		for ry_off2: float in [0.65, 1.45]:
			rail_xforms.append(Transform3D(Basis.IDENTITY, Vector3(float(rfx), lot_y + ry_off2, -46.0)))
	var rail_mm: MultiMesh = MultiMesh.new()
	rail_mm.transform_format = MultiMesh.TRANSFORM_3D
	rail_mm.mesh = rail_mesh
	rail_mm.instance_count = rail_xforms.size()
	for ri: int in range(rail_xforms.size()):
		rail_mm.set_instance_transform(ri, rail_xforms[ri])
	var rail_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rail_mmi.name = "Ch5ParkingFenceRailsMM"
	rail_mmi.multimesh = rail_mm
	rail_mmi.material_override = dark_wood_mat
	rail_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	det.add_child(rail_mmi)

	return det


static func _build_mossy_boulder_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: int = 5
	var segs: int = 8
	var pts: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	for r: int in range(rings + 1):
		var v: float = float(r) / float(rings)
		var phi: float = v * PI
		var sp: float = sin(phi)
		var cp: float = cos(phi)
		for s: int in range(segs + 1):
			var u: float = float(s) / float(segs)
			var theta: float = u * TAU
			var nx: float = sp * cos(theta)
			var ny: float = cp
			var nz: float = sp * sin(theta)
			# Deterministic volcanic rock angularity
			var disp: float = 0.84 + 0.14 * sin(theta * 2.0 + phi * 3.0) + 0.10 * cos(theta * 3.0 - phi * 2.0)
			var ry: float = ny * disp * 0.72
			if ry < -0.35:
				ry = -0.35 + (ry + 0.35) * 0.35
			pts.append(Vector3(nx * disp, ry + 0.30, nz * disp))
			uvs.append(Vector2(u * 2.0, v * 2.0))
	var stride: int = segs + 1
	for r: int in range(rings):
		for s: int in range(segs):
			var i0: int = r * stride + s
			var i1: int = i0 + 1
			var i2: int = i0 + stride
			var i3: int = i2 + 1
			st.set_uv(uvs[i0]); st.add_vertex(pts[i0])
			st.set_uv(uvs[i1]); st.add_vertex(pts[i1])
			st.set_uv(uvs[i2]); st.add_vertex(pts[i2])
			st.set_uv(uvs[i1]); st.add_vertex(pts[i1])
			st.set_uv(uvs[i3]); st.add_vertex(pts[i3])
			st.set_uv(uvs[i2]); st.add_vertex(pts[i2])
	st.generate_normals()
	return st.commit()


static func _kalirejo_foothill_height(x: float, z: float) -> float:
	# Kontur tanah kaki bukit yang menyambung rapat tepat di tepi ujung sawah (z = 190.5) hingga z = 350.0
	if z < 190.0 or z > 352.0:
		return -2.0
	var vz: float = clampf((z - 190.5) / 159.5, 0.0, 1.0)
	var ux: float = clampf((x + 340.0) / 700.0, 0.0, 1.0)
	var x_env: float = smoothstep(0.0, 0.10, ux) * (1.0 - smoothstep(0.90, 1.0, ux))
	# Transisi tanah datar di tepi sawah (z = 190.5..218) -> perbukitan landai (z = 218..340)
	var front_rise: float = smoothstep(0.0, 0.045, vz)
	var hill_rise: float = smoothstep(0.14, 0.44, vz) * (1.0 - smoothstep(0.84, 1.0, vz))
	var valley_dip: float = 1.0 - 0.50 * exp(-pow((x - 12.0) / 92.0, 2.0))
	var base_bank: float = front_rise * (0.45 + 1.8 * smoothstep(0.04, 0.20, vz))
	var h_hill: float = (
		17.5 * valley_dip
		+ sin(x * 0.022 + 0.6) * cos(z * 0.028) * 9.5
		+ sin(x * 0.051 - z * 0.036) * 4.2
		+ cos(x * 0.095 + z * 0.072) * 1.8
	) * hill_rise
	return maxf(-2.0, (base_bank + h_hill) * x_env - 0.25)


static func _gunung_sela_height(x: float, z: float) -> float:
	# Siluet Stratovolcano Jawa megah & melebar penuh cakrawala (ala Gunung Sindoro/Sumbing/Merbabu sesuai foto referensi)
	var edge_z: float = smoothstep(216.0, 236.0, z) * (1.0 - smoothstep(340.0, 358.0, z))
	if edge_z <= 0.001:
		return -1.5
	var dx: float = x - 12.0
	var dz: float = z - 294.0
	# Kerucut gunung berapi lebar dengan lereng cekung-landai alami
	var r: float = Vector2(dx / 245.0, dz / 74.0).length()
	var cone: float = pow(maxf(0.0, 1.0 - r), 1.38) * 104.0
	# Kaldera puncak agak datar/berlekuk alami (bukan puncak jarum lancip!)
	var crater_flat: float = 92.5 + sin(dx * 0.11) * 1.8 - smoothstep(0.0, 0.065, 0.065 - r) * 3.2
	var base_peak: float = minf(cone, crater_flat) if cone > 86.0 else cone
	# Smooth shoulder transition di dekat bibir kaldera
	if cone > 80.0:
		var t_cap: float = smoothstep(80.0, 96.0, cone)
		base_peak = lerpf(cone, crater_flat, t_cap)
	# Alur erosi lembah vulkanik radial yang turun memancar dari puncak
	var theta: float = atan2(dz, dx)
	var rad_m: float = maxf(Vector2(dx, dz).length(), 1.0)
	var gully: float = (
		sin(theta * 15.0 + sin(rad_m * 0.025) * 0.8) * 2.4
		+ sin(theta * 29.0 - cos(rad_m * 0.04) * 0.6) * 1.15
		+ sin(theta * 47.0 + rad_m * 0.03) * 0.45
	)
	var gully_mask: float = smoothstep(6.0, 26.0, base_peak) * (1.0 - smoothstep(84.0, 94.0, base_peak) * 0.45)
	var raw_h: float = (base_peak + gully * gully_mask) * edge_z
	return maxf(-1.5, raw_h - 1.5)


static func _build_crossed_paddy_mesh(half_w: float, height: float) -> ArrayMesh:
	# 3-plane star curved rice clump mesh (12 tris/rumpun): pangkal batang ramping keluar dari air, daun atas mekar melengkung organik
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid_y: float = height * 0.46
	var n: Vector3 = Vector3(0.0, 1.0, 0.0)
	for q: int in range(3):
		var ang: float = float(q) * (PI / 3.0) + 0.22
		var right: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var fwd: Vector3 = Vector3(-right.z, 0.0, right.x)
		var mid_flare: Vector3 = fwd * (half_w * 0.10)
		var top_flare: Vector3 = fwd * (half_w * 0.28)
		var hw_bot: float = half_w * 0.88
		var hw_mid: float = half_w * 1.02
		var hw_top: float = half_w * 1.16
		var b0: Vector3 = -right * hw_bot + Vector3(0.0, -0.06, 0.0)
		var b1: Vector3 = right * hw_bot + Vector3(0.0, -0.06, 0.0)
		var m0: Vector3 = -right * hw_mid + Vector3(0.0, mid_y, 0.0) + mid_flare
		var m1: Vector3 = right * hw_mid + Vector3(0.0, mid_y, 0.0) + mid_flare
		var t0: Vector3 = -right * hw_top + Vector3(0.0, height, 0.0) + top_flare
		var t1: Vector3 = right * hw_top + Vector3(0.0, height, 0.0) + top_flare
		# Lower segment (submerged base -> mid stems)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(b0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(b1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(m1)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(b0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(m1)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(m0)
		# Upper segment (mid stems -> arching leaves & drooping panicles)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(m0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(m1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(t1)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(m0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(t1)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(t0)
	return st.commit()


static func _build_picket_fence_mesh() -> ArrayMesh:
	# Segmen pagar bambu/kayu terbuka (2 tiang + 2 palang + 5 bilah vertikal) untuk MultiMesh 1 draw call
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var parts: Array = [
		[Vector3(0.0, 0.44, -1.25), Vector3(0.10, 0.90, 0.10)],
		[Vector3(0.0, 0.44, 1.25), Vector3(0.10, 0.90, 0.10)],
		[Vector3(0.0, 0.28, 0.0), Vector3(0.05, 0.07, 2.55)],
		[Vector3(0.0, 0.68, 0.0), Vector3(0.05, 0.07, 2.55)],
	]
	for pi: int in range(-2, 3):
		parts.append([Vector3(0.02, 0.43, float(pi) * 0.46), Vector3(0.04, 0.82, 0.09)])
	for p: Array in parts:
		var c: Vector3 = p[0] as Vector3
		var sz: Vector3 = p[1] as Vector3
		var bm: BoxMesh = BoxMesh.new()
		bm.size = sz
		var mdt: MeshDataTool = MeshDataTool.new()
		var am: ArrayMesh = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bm.get_mesh_arrays())
		mdt.create_from_surface(am, 0)
		for fi: int in range(mdt.get_face_count()):
			for vi: int in range(3):
				var vidx: int = mdt.get_face_vertex(fi, vi)
				st.set_normal(mdt.get_vertex_normal(vidx))
				st.set_uv(mdt.get_vertex_uv(vidx))
				st.add_vertex(mdt.get_vertex(vidx) + c)
	return st.commit()


static func _spawn_organic_pematang(
	parent: Node3D,
	node_name: String,
	pts: Array[Vector3],
	top_w: float,
	bot_w: float,
	dike_mat: Material,
	add_collider: bool
) -> void:
	if pts.size() < 2:
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	var cum_len: float = 0.0
	for i: int in range(pts.size()):
		var p: Vector3 = pts[i]
		var fwd: Vector3 = (pts[i + 1] - p) if i < pts.size() - 1 else (p - pts[i - 1])
		fwd.y = 0.0
		if fwd.length_squared() < 0.0001:
			fwd = Vector3(0.0, 0.0, 1.0)
		else:
			fwd = fwd.normalized()
		var right: Vector3 = Vector3(fwd.z, 0.0, -fwd.x)
		if i > 0:
			cum_len += pts[i].distance_to(pts[i - 1])
		# Variasi lebar & tinggi organik agar tampak seperti pematang tanah asli (bukan balok lurus!)
		var wob: float = sin(cum_len * 0.42 + p.x * 0.17) * 0.14
		var h_var: float = cos(cum_len * 0.55 + p.z * 0.13) * 0.045
		var tw: float = maxf(0.45, top_w + wob) * 0.5
		var bw: float = maxf(tw + 0.35, bot_w + wob) * 0.5
		var y_top: float = p.y + 0.11 + h_var
		var y_bot: float = -0.34
		rings.append([
			p - right * bw + Vector3(0.0, y_bot - p.y, 0.0),
			p - right * tw + Vector3(0.0, y_top - p.y, 0.0),
			p + right * tw + Vector3(0.0, y_top - p.y, 0.0),
			p + right * bw + Vector3(0.0, y_bot - p.y, 0.0),
			cum_len * 0.35,
		])
	for i: int in range(rings.size() - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		var v0_uv: float = float(r0[4])
		var v1_uv: float = float(r1[4])
		for k: int in range(3):
			var a0: Vector3 = r0[k] as Vector3
			var b0: Vector3 = r0[k + 1] as Vector3
			var a1: Vector3 = r1[k] as Vector3
			var b1: Vector3 = r1[k + 1] as Vector3
			var u0: float = float(k) * 0.5
			var u1: float = float(k + 1) * 0.5
			st.set_uv(Vector2(u0, v0_uv))
			st.add_vertex(a0)
			st.set_uv(Vector2(u1, v0_uv))
			st.add_vertex(b0)
			st.set_uv(Vector2(u1, v1_uv))
			st.add_vertex(b1)
			st.set_uv(Vector2(u0, v0_uv))
			st.add_vertex(a0)
			st.set_uv(Vector2(u1, v1_uv))
			st.add_vertex(b1)
			st.set_uv(Vector2(u0, v1_uv))
			st.add_vertex(a1)
	st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = dike_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if add_collider:
		var sb: StaticBody3D = StaticBody3D.new()
		sb.name = node_name + "Col"
		sb.collision_layer = 1
		sb.collision_mask = 0
		for i: int in range(pts.size() - 1):
			var pa: Vector3 = pts[i]
			var pb: Vector3 = pts[i + 1]
			var seg_v: Vector3 = pb - pa
			var seg_len: float = seg_v.length()
			if seg_len < 0.05:
				continue
			var cs: CollisionShape3D = CollisionShape3D.new()
			var bx: BoxShape3D = BoxShape3D.new()
			bx.size = Vector3(top_w + 0.32, 0.34, seg_len + 0.15)
			cs.shape = bx
			var mid: Vector3 = (pa + pb) * 0.5
			var flat_dir: Vector3 = Vector3(seg_v.x, 0.0, seg_v.z).normalized()
			cs.transform = Transform3D(Basis.looking_at(flat_dir, Vector3.UP), Vector3(mid.x, mid.y - 0.06, mid.z))
			sb.add_child(cs)
		parent.add_child(sb)


static func _build_kalirejo_living_landscape(
	hq_root: Node3D,
	placed_buildings: Array[Vector3],
	is_ch1_day_mode: bool,
	bark_mat: StandardMaterial3D,
	dark_wood_mat: StandardMaterial3D,
	wood_mat: StandardMaterial3D,
	roof_mat: StandardMaterial3D,
	west_door_zs: Array[float] = [],
	east_door_zs: Array[float] = [],
	well_z: float = 78.0
) -> void:
	var land: Node3D = Node3D.new()
	land.name = "KalirejoLivingLandscape"
	hq_root.add_child(land)

	var is_low: bool = GameManager.quality_low or GameManager.gfx_low_fx

	# --- 1. POHON PEKARANGAN & SABUK HUTAN BELAKANG SAWAH PAKAI COSMO TREE GEN ASLI (SAMA SEPERTI POS SEKTOR IV!) ---
	var cosmo_trunk_mat: StandardMaterial3D = StandardMaterial3D.new()
	cosmo_trunk_mat.albedo_color = Color(0.84, 0.82, 0.78)
	cosmo_trunk_mat.roughness = 0.94
	cosmo_trunk_mat.vertex_color_use_as_albedo = true
	if ResourceLoader.exists("res://assets/textures/mossy_bark.png"):
		cosmo_trunk_mat.albedo_texture = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D
		if ResourceLoader.exists("res://assets/textures/mossy_bark_normal.png"):
			cosmo_trunk_mat.normal_enabled = not is_low
			cosmo_trunk_mat.normal_scale = 0.80
			cosmo_trunk_mat.normal_texture = ResourceLoader.load("res://assets/textures/mossy_bark_normal.png") as Texture2D

	var leaves_sh_path: String = "res://shaders/cosmo_leaves_low.gdshader" if is_low else "res://shaders/cosmo_leaves.gdshader"
	var cosmo_sh: Shader = ResourceLoader.load(leaves_sh_path) as Shader
	var cosmo_canopy_mats: Array[ShaderMaterial] = []
	var canopy_tints: Array[Color] = [
		Color(0.36, 0.55, 0.27, 1.0),
		Color(0.42, 0.52, 0.24, 1.0),
		Color(0.32, 0.50, 0.26, 1.0),
	]
	var branch_tex: Texture2D = ResourceLoader.load("res://assets/textures/branchlet_01.png") as Texture2D if ResourceLoader.exists("res://assets/textures/branchlet_01.png") else null
	for ci_m: int in range(3):
		var cm: ShaderMaterial = ShaderMaterial.new()
		cm.shader = cosmo_sh
		cm.set_shader_parameter("low_quality", is_low)
		cm.set_shader_parameter("albedo", canopy_tints[ci_m])
		cm.set_shader_parameter("backlight", Color(0.36, 0.54, 0.22, 1.0))
		cm.set_shader_parameter("ao_light_affect", 0.36)
		cm.set_shader_parameter("wind_strength", 0.16)
		cm.set_shader_parameter("wind_speed", 1.45)
		cm.set_shader_parameter("cloud_shadow_strength", 0.0)
		if branch_tex != null:
			cm.set_shader_parameter("albedo_texture", branch_tex)
		cosmo_canopy_mats.append(cm)

	# Pakai 3 arketipe pohon tropis Cosmo Gen (arch 1, 2, 3) -> total 6 MultiMesh draw call untuk ~140 pohon photorealistic!
	var arch_ids: Array[int] = [1, 2, 3]
	var arch_xforms: Array = [[], [], []]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 44291

	# A) ~46 Pohon pekarangan di sela & belakang rumah kampung (bebas tabrak rumah & jalan tanah!)
	var yard_count: int = 0
	var attempts: int = 0
	while yard_count < 46 and attempts < 520:
		attempts += 1
		var tz: float = rng.randf_range(47.0, 136.0)
		var gx: float = TerrainBuilder.kalirejo_gang_x(tz)
		var side: float = -1.0 if (rng.randi() % 2 == 0) else 1.0
		var tx: float = gx + side * rng.randf_range(4.4, 38.0)
		if absf(tx) > 56.0 or absf(tx - gx) < 4.2:
			continue
		var blocked: bool = false
		for b: Vector3 in placed_buildings:
			if Vector2(tx - b.x, tz - b.y).length() < b.z + 2.4:
				blocked = true
				break
		if blocked:
			continue
		var ty: float = TerrainBuilder.height_at(tx, tz, false)
		var sc_t: float = rng.randf_range(0.56, 0.84)
		var tb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc_t, sc_t * rng.randf_range(0.90, 1.12), sc_t))
		(arch_xforms[yard_count % 3] as Array).append(Transform3D(tb, Vector3(tx, ty - 0.18, tz)))
		yard_count += 1

	# B) ~136 Pohon sabuk rimba tropis Cosmo Gen di seberang sawah (menancap kuat di kontur kaki bukit, NOL MELAYANG!)
	for bi: int in range(136):
		var bx: float = lerpf(-138.0, 142.0, float(bi) / 135.0) + rng.randf_range(-2.2, 2.2)
		var bz: float = rng.randf_range(193.2, 225.0)
		var by: float = _kalirejo_foothill_height(bx, bz)
		var sc_b: float = rng.randf_range(0.92, 1.48)
		var bb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc_b, sc_b * rng.randf_range(0.92, 1.18), sc_b))
		(arch_xforms[bi % 3] as Array).append(Transform3D(bb, Vector3(bx, by - 0.65, bz)))

	for ai: int in range(arch_ids.size()):
		var aid: int = arch_ids[ai]
		var xf_list: Array = arch_xforms[ai] as Array
		if xf_list.is_empty():
			continue
		var t_path: String = "res://assets/models/trees/tree_arch_%d_trunk.res" % aid
		var c_path: String = "res://assets/models/trees/tree_arch_%d_canopy.res" % aid
		if ResourceLoader.exists(t_path):
			var tm: ArrayMesh = ResourceLoader.load(t_path) as ArrayMesh
			var t_mm: MultiMesh = MultiMesh.new()
			t_mm.transform_format = MultiMesh.TRANSFORM_3D
			t_mm.mesh = tm
			t_mm.instance_count = xf_list.size()
			for i: int in range(xf_list.size()):
				t_mm.set_instance_transform(i, xf_list[i] as Transform3D)
			var t_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			t_mmi.name = "KalirejoCosmoTrunk_%d" % aid
			t_mmi.multimesh = t_mm
			t_mmi.material_override = cosmo_trunk_mat
			t_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			t_mmi.visibility_range_end = 210.0
			land.add_child(t_mmi)
		if ResourceLoader.exists(c_path):
			var cm_mesh: ArrayMesh = ResourceLoader.load(c_path) as ArrayMesh
			var c_mm: MultiMesh = MultiMesh.new()
			c_mm.transform_format = MultiMesh.TRANSFORM_3D
			c_mm.mesh = cm_mesh
			c_mm.instance_count = xf_list.size()
			for i: int in range(xf_list.size()):
				c_mm.set_instance_transform(i, xf_list[i] as Transform3D)
			var c_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			c_mmi.name = "KalirejoCosmoCanopy_%d" % aid
			c_mmi.multimesh = c_mm
			c_mmi.material_override = cosmo_canopy_mats[ai]
			c_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c_mmi.visibility_range_end = 220.0
			land.add_child(c_mmi)

	# --- 2. PAGAR BAMBU ALAMI DI TEPI HALAMAN GANG (Bertekstur Gemini, terbuka di depan pintu & variasi organik) ---
	var fence_xforms: Array[Transform3D] = []
	var fence_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	fence_rng.seed = 442917
	var fz: float = 49.0
	while fz <= 134.0:
		var gx_f: float = TerrainBuilder.kalirejo_gang_x(fz)
		var gx_next: float = TerrainBuilder.kalirejo_gang_x(fz + 2.6)
		var yaw_f: float = atan2(gx_next - gx_f, 2.6)
		for side_f: float in [-1.0, 1.0]:
			var door_list: Array[float] = west_door_zs if side_f < 0.0 else east_door_zs
			var near_door: bool = false
			for dz: float in door_list:
				if absf(fz - dz) < 2.65:
					near_door = true
					break
			if near_door:
				continue
			# Sisakan bukaan untuk sumur komunal & simpang jalan setapak pekarangan barat
			if side_f < 0.0 and (absf(fz - well_z) < 2.5 or absf(fz - 62.0) < 2.1 or absf(fz - 78.5) < 2.1):
				continue
			# Bukaan acak kecil agar pagar kampung tidak tampak terlalu kaku/seragam
			if fence_rng.randf() < 0.14:
				continue
			var fx_p: float = gx_f + side_f * fence_rng.randf_range(3.05, 3.30)
			var fy_p: float = TerrainBuilder.height_at(fx_p, fz, false)
			var f_basis: Basis = Basis(Vector3.UP, yaw_f + fence_rng.randf_range(-0.045, 0.045))
			f_basis = f_basis.scaled(Vector3(1.0, fence_rng.randf_range(0.90, 1.12), fence_rng.randf_range(0.94, 1.04)))
			fence_xforms.append(Transform3D(f_basis, Vector3(fx_p, fy_p, fz)))
		fz += 2.6
	if not fence_xforms.is_empty():
		var f_mm: MultiMesh = MultiMesh.new()
		f_mm.transform_format = MultiMesh.TRANSFORM_3D
		f_mm.mesh = _build_picket_fence_mesh()
		f_mm.instance_count = fence_xforms.size()
		for i: int in range(fence_xforms.size()):
			f_mm.set_instance_transform(i, fence_xforms[i])
		var bamboo_fence_mat: StandardMaterial3D = StandardMaterial3D.new()
		if ResourceLoader.exists("res://assets/textures/bamboo_fence_natural.png"):
			bamboo_fence_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bamboo_fence_natural.png") as Texture2D
			bamboo_fence_mat.albedo_color = Color(0.94, 0.91, 0.85)
			bamboo_fence_mat.uv1_triplanar = true
			bamboo_fence_mat.uv1_scale = Vector3(0.85, 0.85, 0.85)
		else:
			bamboo_fence_mat.albedo_color = Color(0.42, 0.34, 0.22)
		bamboo_fence_mat.roughness = 0.88
		var f_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		f_mmi.name = "KalirejoYardFencesMM"
		f_mmi.multimesh = f_mm
		f_mmi.material_override = bamboo_fence_mat
		f_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f_mmi.visibility_range_end = 60.0
		land.add_child(f_mmi)

	# --- 3. HAMPARAN SAWAH FOTOREALISTIS (AIR SHADER FRESNEL + PEMATANG TANAH ORGANIK + PADI RAPAT + PANCURAN BAMBU) ---
	var gx_end: float = TerrainBuilder.kalirejo_gang_x(140.0)
	var road_x_pardi: float = gx_end + sin((148.5 - 140.0) * 0.085) * 1.45
	var sp_x: float = road_x_pardi + 1.78
	var spout_splash: Vector3 = Vector3(sp_x + 1.38, -0.13, 148.5)

	# A) Permukaan Air Sawah dengan shader refleksi langit & riak angin + percikan pancuran bambu
	var water_mat: ShaderMaterial = ShaderMaterial.new()
	water_mat.shader = ResourceLoader.load("res://shaders/sawah_water.gdshader") as Shader
	if ResourceLoader.exists("res://assets/textures/swamp_water_normal.png"):
		water_mat.set_shader_parameter("normal_tex", ResourceLoader.load("res://assets/textures/swamp_water_normal.png"))
	water_mat.set_shader_parameter("is_daytime", 1.0 if is_ch1_day_mode else 0.0)
	water_mat.set_shader_parameter("spout_splash_pos", spout_splash)
	var water_pm: PlaneMesh = PlaneMesh.new()
	water_pm.size = Vector2(146.0, 54.0)
	water_pm.subdivide_width = 8
	water_pm.subdivide_depth = 8
	var water_mi: MeshInstance3D = MeshInstance3D.new()
	water_mi.name = "KalirejoSawahWater"
	water_mi.mesh = water_pm
	water_mi.material_override = water_mat
	water_mi.position = Vector3(0.0, -0.13, 166.0)
	water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(water_mi)

	# B) Pematang Sawah Tanah Organik (berkelok lembut, miring alami, bertekstur tanah lumpur PBR)
	var dike_mat: StandardMaterial3D = WorldBuilder._triplanar_mat(
		"res://assets/textures/dirt_path_detail.png",
		Color(0.54, 0.48, 0.36) if is_ch1_day_mode else Color(0.24, 0.21, 0.16),
		0.92, 0.55
	)
	var main_dike_pts: Array[Vector3] = []
	var dike_grass_xforms: Array[Transform3D] = []
	for di: int in range(22):
		var dz_m: float = lerpf(138.5, 194.0, float(di) / 21.0)
		var dx_m: float = gx_end + sin((dz_m - 140.0) * 0.085) * 1.45
		main_dike_pts.append(Vector3(dx_m, 0.0, dz_m))
	# Jalan tanah lebar penghubung Desa Kalirejo ke Desa Sela (top 3.8m, bahu dasar 5.4m)
	_spawn_organic_pematang(land, "SawahMainDike", main_dike_pts, 3.80, 5.40, dike_mat, true)

	# Pematang samping utara-selatan & pematang melintang pembagi petak sawah
	var side_dike_xs: Array[float] = [-52.0, -24.0, 34.0, 60.0]
	for sdi: int in range(side_dike_xs.size()):
		var sx_b: float = side_dike_xs[sdi]
		var spts: Array[Vector3] = []
		for sj: int in range(12):
			var sz_m: float = lerpf(140.5, 191.5, float(sj) / 11.0)
			var sx_m: float = sx_b + sin(sz_m * 0.07 + float(sdi)) * 0.95
			spts.append(Vector3(sx_m, 0.0, sz_m))
		_spawn_organic_pematang(land, "SawahSideDike_%d" % sdi, spts, 0.78, 1.65, dike_mat, true)

	var cross_dike_zs: Array[float] = [141.0, 157.5, 174.5, 191.2]
	for cdi: int in range(cross_dike_zs.size()):
		var cz_b: float = cross_dike_zs[cdi]
		var cpts: Array[Vector3] = []
		for cj: int in range(16):
			var cx_m: float = lerpf(-66.0, 66.0, float(cj) / 15.0)
			var cz_m: float = cz_b + sin(cx_m * 0.055 + float(cdi) * 1.3) * 0.75
			cpts.append(Vector3(cx_m, 0.0, cz_m))
		_spawn_organic_pematang(land, "SawahCrossDike_%d" % cdi, cpts, 0.85, 1.75, dike_mat, true)

	# C) Pancuran Air Bambu Tradisional (mengalirkan air ke petak sawah di tepi timur jalan tanah penghubung)
	var spout_pipe: MeshInstance3D = ChapterHelpers.spawn_box(land, "SawahBambooSpout", Vector3(sp_x + 0.45, 0.34, 148.5), Vector3(1.15, 0.11, 0.11), dark_wood_mat, false)
	spout_pipe.rotation_degrees.z = -12.0
	ChapterHelpers.spawn_box(land, "SawahBambooProp", Vector3(sp_x + 0.55, 0.14, 148.5), Vector3(0.08, 0.42, 0.08), dark_wood_mat, false)
	var stream_mat: StandardMaterial3D = StandardMaterial3D.new()
	stream_mat.albedo_color = Color(0.84, 0.92, 0.96, 0.76)
	stream_mat.roughness = 0.08
	stream_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for wi_s: int in range(5):
		var wt_s: float = float(wi_s) / 4.0
		var wx_s: float = lerpf(sp_x + 1.02, spout_splash.x, wt_s)
		var wy_s: float = lerpf(0.24, -0.14, wt_s * wt_s)
		var arc_mi: MeshInstance3D = ChapterHelpers.spawn_box(land, "WaterArc_%d" % wi_s, Vector3(wx_s, wy_s, 148.5), Vector3(0.22, 0.08, 0.09), stream_mat, false)
		arc_mi.rotation_degrees.z = -24.0 - wt_s * 48.0

	# D) Rumpun Padi Sawah Asli (Shader Khusus paddy_rice.gdshader + paddy_rice_clump_alpha.png = 1 draw call!)
	var paddy_mat: ShaderMaterial = ShaderMaterial.new()
	paddy_mat.shader = ResourceLoader.load("res://shaders/paddy_rice.gdshader") as Shader
	paddy_mat.set_shader_parameter("low_quality", is_low)
	var paddy_tex_path: String = "res://assets/textures/paddy_rice_clump_alpha.png" if ResourceLoader.exists("res://assets/textures/paddy_rice_clump_alpha.png") else "res://assets/textures/grass_tuft_alpha.png"
	if ResourceLoader.exists(paddy_tex_path):
		paddy_mat.set_shader_parameter("albedo_texture", ResourceLoader.load(paddy_tex_path))
	paddy_mat.set_shader_parameter("fresh_tint", Color(0.32, 0.39, 0.23, 1.0))
	paddy_mat.set_shader_parameter("golden_tint", Color(0.42, 0.40, 0.22, 1.0))
	paddy_mat.set_shader_parameter("saturation", 0.68)
	paddy_mat.set_shader_parameter("alpha_scissor_threshold", 0.38)
	paddy_mat.set_shader_parameter("mip_bias", 0.15)
	paddy_mat.set_shader_parameter("wind_strength", 0.15)
	paddy_mat.set_shader_parameter("wind_speed", 1.65)
	paddy_mat.set_shader_parameter("backlight_strength", 0.04)
	paddy_mat.set_shader_parameter("is_daytime", 1.0 if is_ch1_day_mode else 0.0)
	paddy_mat.set_shader_parameter("field_center", Vector3(0.0, 0.0, 166.0))
	paddy_mat.set_shader_parameter("fade_start", 115.0)
	paddy_mat.set_shader_parameter("fade_end", 155.0)

	# Pola tanam Jajar Legowo rapat (alur air tipis tiap 5 baris, rumpun saling menyentuh membentuk hamparan hijau rimbun)
	var paddy_xforms: Array[Transform3D] = []
	var prng: RandomNumberGenerator = RandomNumberGenerator.new()
	prng.seed = 77312
	var step_x: float = 0.78 if is_low else 0.62
	var step_z: float = 0.74 if is_low else 0.58
	var pz: float = 142.0
	var row_idx: int = 0
	while pz <= 190.2:
		var near_cross: bool = false
		for cdi2: int in range(cross_dike_zs.size()):
			var cz_l: float = cross_dike_zs[cdi2]
			if absf(pz - cz_l) < 1.38:
				near_cross = true
				break
		if not near_cross:
			var main_x_at_z: float = gx_end + sin((pz - 140.0) * 0.085) * 1.45
			var px: float = -64.0
			var col_idx: int = 0
			while px <= 64.0:
				var near_ns: bool = absf(px - main_x_at_z) < 2.95
				if not near_ns:
					for sdi2: int in range(side_dike_xs.size()):
						var sx_l: float = side_dike_xs[sdi2] + sin(pz * 0.07 + float(sdi2)) * 0.95
						if absf(px - sx_l) < 1.18:
							near_ns = true
							break
				if not near_ns:
					var jx: float = px + prng.randf_range(-0.11, 0.11)
					var jz: float = pz + prng.randf_range(-0.11, 0.11)
					var sc_w: float = prng.randf_range(0.92, 1.24)
					var sc_h: float = prng.randf_range(0.90, 1.22)
					var tilt_x: float = prng.randf_range(-0.07, 0.07)
					var tilt_z: float = prng.randf_range(-0.07, 0.07)
					var pb: Basis = (Basis(Vector3.UP, prng.randf_range(0.0, TAU)) * Basis(Vector3.RIGHT, tilt_x) * Basis(Vector3.FORWARD, tilt_z)).scaled(Vector3(sc_w, sc_h, sc_w))
					paddy_xforms.append(Transform3D(pb, Vector3(jx, -0.15, jz)))
				col_idx += 1
				px += step_x + (0.28 if (col_idx % 5 == 0) else 0.0)
		row_idx += 1
		pz += step_z

	if not paddy_xforms.is_empty():
		var p_mm: MultiMesh = MultiMesh.new()
		p_mm.transform_format = MultiMesh.TRANSFORM_3D
		p_mm.mesh = _build_crossed_paddy_mesh(0.40, 0.90)
		p_mm.instance_count = paddy_xforms.size()
		for i: int in range(paddy_xforms.size()):
			p_mm.set_instance_transform(i, paddy_xforms[i])
		var p_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		p_mmi.name = "KalirejoPaddyRiceMM"
		p_mmi.multimesh = p_mm
		p_mmi.material_override = paddy_mat
		p_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p_mmi.visibility_range_end = 118.0
		land.add_child(p_mmi)

	# D2) Rumput Liar Bahu Pematang Sawah (terpisah dari padi agar warna & tinggi organik menutupi tepi tanah pematang!)
	var grass_sh_path: String = "res://shaders/wind_grass_card_low.gdshader" if is_low else "res://shaders/wind_grass_card.gdshader"
	var dike_weed_mat: ShaderMaterial = ShaderMaterial.new()
	dike_weed_mat.shader = ResourceLoader.load(grass_sh_path) as Shader
	dike_weed_mat.set_shader_parameter("low_quality", is_low)
	var weed_tex_path: String = "res://assets/textures/tropical_grass_tuft_alpha.png" if ResourceLoader.exists("res://assets/textures/tropical_grass_tuft_alpha.png") else "res://assets/textures/grass_tuft_alpha.png"
	if ResourceLoader.exists(weed_tex_path):
		dike_weed_mat.set_shader_parameter("albedo_texture", ResourceLoader.load(weed_tex_path))
	dike_weed_mat.set_shader_parameter("tint_color", Color(0.26, 0.34, 0.19, 1.0) if is_ch1_day_mode else Color(0.14, 0.20, 0.11, 1.0))
	dike_weed_mat.set_shader_parameter("dry_tint_color", Color(0.36, 0.34, 0.18, 1.0) if is_ch1_day_mode else Color(0.18, 0.20, 0.11, 1.0))
	dike_weed_mat.set_shader_parameter("alpha_scissor_threshold", 0.38)
	dike_weed_mat.set_shader_parameter("mip_bias", 0.22)
	dike_weed_mat.set_shader_parameter("saturation", 0.88)
	dike_weed_mat.set_shader_parameter("wind_strength", 0.08)
	dike_weed_mat.set_shader_parameter("wind_speed", 1.75)
	dike_weed_mat.set_shader_parameter("backlight_strength", 0.05)
	dike_weed_mat.set_shader_parameter("player_pos", Vector3(0.0, 0.0, 166.0))
	dike_weed_mat.set_shader_parameter("fade_start", 95.0)
	dike_weed_mat.set_shader_parameter("fade_end", 130.0)
	dike_weed_mat.set_shader_parameter("cloud_shadow_strength", 0.0)

	for gi: int in range(180):
		var gz_d: float = lerpf(139.2, 192.5, float(gi) / 179.0)
		var gx_d: float = gx_end + sin((gz_d - 140.0) * 0.085) * 1.45
		for side_g: float in [-1.0, 1.0]:
			var off_g: float = side_g * prng.randf_range(1.98, 2.62)
			var sc_g: float = prng.randf_range(0.54, 0.86)
			var gb: Basis = Basis(Vector3.UP, prng.randf_range(0.0, TAU)).scaled(Vector3(sc_g, sc_g * prng.randf_range(0.55, 0.80), sc_g))
			dike_grass_xforms.append(Transform3D(gb, Vector3(gx_d + off_g, -0.04, gz_d + prng.randf_range(-0.18, 0.18))))
	for cdi3: int in range(cross_dike_zs.size()):
		var cz_w: float = cross_dike_zs[cdi3]
		for cj2: int in range(44):
			var cx_w: float = lerpf(-58.0, 58.0, float(cj2) / 43.0)
			var cz_cur: float = cz_w + sin(cx_w * 0.055 + float(cdi3) * 1.3) * 0.75
			var main_x_cw: float = gx_end + sin((cz_cur - 140.0) * 0.085) * 1.45
			if absf(cx_w - main_x_cw) < 2.35:
				continue
			var off_z: float = (1.0 if (cj2 % 2 == 0) else -1.0) * prng.randf_range(0.45, 0.72)
			var sc_c: float = prng.randf_range(0.52, 0.82)
			var cb: Basis = Basis(Vector3.UP, prng.randf_range(0.0, TAU)).scaled(Vector3(sc_c, sc_c * 0.62, sc_c))
			dike_grass_xforms.append(Transform3D(cb, Vector3(cx_w, -0.05, cz_cur + off_z)))

	if not dike_grass_xforms.is_empty():
		var dw_mm: MultiMesh = MultiMesh.new()
		dw_mm.transform_format = MultiMesh.TRANSFORM_3D
		dw_mm.mesh = _build_crossed_paddy_mesh(0.36, 0.56)
		dw_mm.instance_count = dike_grass_xforms.size()
		for i: int in range(dike_grass_xforms.size()):
			dw_mm.set_instance_transform(i, dike_grass_xforms[i])
		var dw_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		dw_mmi.name = "KalirejoDikeWeedsMM"
		dw_mmi.multimesh = dw_mm
		dw_mmi.material_override = dike_weed_mat
		dw_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dw_mmi.visibility_range_end = 92.0
		land.add_child(dw_mmi)

	# E) Saung Sawah bambu di tepi sawah
	var saung: Node3D = Node3D.new()
	saung.name = "KalirejoSaungSawah"
	saung.position = Vector3(gx_end + 8.5, 0.0, 141.8)
	land.add_child(saung)
	ChapterHelpers.spawn_box(saung, "SaungDeck", Vector3(0.0, 0.52, 0.0), Vector3(3.4, 0.16, 3.0), wood_mat, true)
	for spx: float in [-1.45, 1.45]:
		for spz: float in [-1.25, 1.25]:
			ChapterHelpers.spawn_box(saung, "Post_%d_%d" % [int(spx * 10), int(spz * 10)], Vector3(spx, 1.32, spz), Vector3(0.14, 2.65, 0.14), dark_wood_mat, true)
	var sr_f: MeshInstance3D = ChapterHelpers.spawn_box(saung, "RoofF", Vector3(0.0, 2.86, -0.82), Vector3(4.2, 0.16, 2.2), roof_mat, false)
	sr_f.rotation_degrees.x = -22.0
	var sr_b: MeshInstance3D = ChapterHelpers.spawn_box(saung, "RoofB", Vector3(0.0, 2.86, 0.82), Vector3(4.2, 0.16, 2.2), roof_mat, false)
	sr_b.rotation_degrees.x = 22.0

	# F) Patok Bahu Jalan Tanah Sawah (1 draw call MultiMesh) & Tugu Batas Desa Kalirejo - Dukuh Sela (z = 190.5)
	var post_xforms: Array[Transform3D] = []
	for pi_r: int in range(7):
		var pz_r: float = lerpf(143.5, 187.0, float(pi_r) / 6.0)
		var px_c: float = gx_end + sin((pz_r - 140.0) * 0.085) * 1.45
		for side_p: float in [-1.0, 1.0]:
			if side_p > 0.0 and absf(pz_r - 148.5) < 2.2:
				continue
			if side_p < 0.0 and pz_r > 184.5 and is_ch1_day_mode and GameManager.current_day == 6:
				continue
			var tilt_p: float = side_p * prng.randf_range(0.02, 0.08)
			var pb_r: Basis = Basis(Vector3.UP, prng.randf_range(0.0, TAU)) * Basis(Vector3.FORWARD, tilt_p)
			post_xforms.append(Transform3D(pb_r, Vector3(px_c + side_p * 2.06, 0.34, pz_r)))
	if not post_xforms.is_empty():
		var rp_mm: MultiMesh = MultiMesh.new()
		rp_mm.transform_format = MultiMesh.TRANSFORM_3D
		var rp_mesh: BoxMesh = BoxMesh.new()
		rp_mesh.size = Vector3(0.11, 0.76, 0.11)
		rp_mm.mesh = rp_mesh
		rp_mm.instance_count = post_xforms.size()
		for i: int in range(post_xforms.size()):
			rp_mm.set_instance_transform(i, post_xforms[i])
		var rp_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		rp_mmi.name = "SawahRoadPostsMM"
		rp_mmi.multimesh = rp_mm
		rp_mmi.material_override = dark_wood_mat
		rp_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rp_mmi.visibility_range_end = 78.0
		land.add_child(rp_mmi)

	var border_root: Node3D = Node3D.new()
	border_root.name = "KalirejoSelaBorder"
	var road_x_end: float = gx_end + sin((190.5 - 140.0) * 0.085) * 1.45
	border_root.position = Vector3(road_x_end, 0.11, 190.5)
	land.add_child(border_root)
	var stone_border_mat: StandardMaterial3D = StandardMaterial3D.new()
	stone_border_mat.albedo_color = Color(0.92, 0.91, 0.88) if is_ch1_day_mode else Color(0.42, 0.42, 0.40)
	stone_border_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/tugu_batas_stone.png"):
		stone_border_mat.albedo_texture = ResourceLoader.load("res://assets/textures/tugu_batas_stone.png") as Texture2D
		stone_border_mat.uv1_triplanar = true
		stone_border_mat.uv1_scale = Vector3(0.62, 0.62, 0.62)
	for bs_side: float in [-2.28, 2.28]:
		var bs_tag: String = "W" if bs_side < 0.0 else "E"
		ChapterHelpers.spawn_box(border_root, "BorderPillar_" + bs_tag, Vector3(bs_side, 0.72, 0.0), Vector3(0.62, 1.56, 0.62), stone_border_mat, true)
		ChapterHelpers.spawn_box(border_root, "BorderCap_" + bs_tag, Vector3(bs_side, 1.54, 0.0), Vector3(0.76, 0.18, 0.76), stone_border_mat, false)
	# Portal bambu penghalang batas peta menuju perbukitan Dukuh Sela
	var barrier_bar: MeshInstance3D = ChapterHelpers.spawn_box(border_root, "SelaRoadBarrier", Vector3(0.0, 0.96, 0.85), Vector3(4.90, 0.13, 0.13), wood_mat, false)
	barrier_bar.rotation_degrees.z = -1.8
	for bleg_x: float in [-2.18, 2.18]:
		ChapterHelpers.spawn_box(border_root, "BarrierLeg_%d" % int(bleg_x * 10), Vector3(bleg_x, 0.52, 0.85), Vector3(0.12, 1.12, 0.12), dark_wood_mat, true)
	var border_col: StaticBody3D = StaticBody3D.new()
	border_col.name = "SelaRoadStopperCol"
	border_col.collision_layer = 1
	border_col.collision_mask = 0
	var border_cs: CollisionShape3D = CollisionShape3D.new()
	var border_bx: BoxShape3D = BoxShape3D.new()
	border_bx.size = Vector3(5.6, 2.6, 0.50)
	border_cs.shape = border_bx
	border_cs.position = Vector3(0.0, 1.20, 0.95)
	border_col.add_child(border_cs)
	border_root.add_child(border_col)
	# Papan penunjuk arah pelat besi tua menghadap utara (-Z) ke arah Desa Kalirejo (tekstur Gemini)
	ChapterHelpers.spawn_box(border_root, "SelaSignPostL", Vector3(1.62, 0.98, -1.15), Vector3(0.09, 2.02, 0.09), dark_wood_mat, true)
	ChapterHelpers.spawn_box(border_root, "SelaSignPostR", Vector3(2.68, 0.98, -1.15), Vector3(0.09, 2.02, 0.09), dark_wood_mat, true)
	var sign_back_mat: StandardMaterial3D = StandardMaterial3D.new()
	sign_back_mat.albedo_color = Color(0.18, 0.21, 0.17) if is_ch1_day_mode else Color(0.09, 0.11, 0.09)
	sign_back_mat.roughness = 0.88
	sign_back_mat.metallic = 0.25
	ChapterHelpers.spawn_box(border_root, "SelaSignBoard", Vector3(2.15, 1.62, -1.18), Vector3(1.46, 0.82, 0.06), sign_back_mat, false)
	var sign_front_mi: MeshInstance3D = MeshInstance3D.new()
	sign_front_mi.name = "SelaSignFrontFace"
	var sign_quad: QuadMesh = QuadMesh.new()
	sign_quad.size = Vector2(1.42, 0.78)
	sign_front_mi.mesh = sign_quad
	var sign_face_mat: StandardMaterial3D = StandardMaterial3D.new()
	sign_face_mat.albedo_color = Color(0.95, 0.95, 0.93) if is_ch1_day_mode else Color(0.48, 0.48, 0.46)
	sign_face_mat.roughness = 0.82
	if ResourceLoader.exists("res://assets/textures/sign_dukuh_sela.png"):
		sign_face_mat.albedo_texture = ResourceLoader.load("res://assets/textures/sign_dukuh_sela.png") as Texture2D
	sign_front_mi.material_override = sign_face_mat
	sign_front_mi.position = Vector3(2.15, 1.62, -1.215)
	sign_front_mi.rotation_degrees.y = 180.0
	sign_front_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	border_root.add_child(sign_front_mi)
	var sela_sign_obj: Interactable = ChapterHelpers.spawn_interactable(
		border_root, "SelaBorderSignInteract", "Periksa Papan Arah & Portal Dukuh Sela", "kalirejo_sela_road_sign",
		Vector3(2.15, 1.32, -1.15), Vector3(1.2, 1.4, 1.0), null, false, false
	)
	sela_sign_obj.interact_radius = 2.4
	if is_ch1_day_mode and GameManager.current_day == 6:
		# Jembatan papan kayu + gerbang kayu 2 tiang Jalur Setapak Pos Sektor IV di tepi barat pematang (terpisah 4.4m dari papan Dukuh Sela, langsung terjangkau & bebas penghalang LOS!)
		ChapterHelpers.spawn_box(border_root, "TrailGateFootbridge", Vector3(-3.20, 0.06, -3.60), Vector3(3.0, 0.16, 2.6), wood_mat, true)
		ChapterHelpers.spawn_box(border_root, "TrailGateBridgeCurbN", Vector3(-3.20, 0.16, -4.82), Vector3(3.0, 0.10, 0.12), dark_wood_mat, false)
		ChapterHelpers.spawn_box(border_root, "TrailGateBridgeCurbS", Vector3(-3.20, 0.16, -2.38), Vector3(3.0, 0.10, 0.12), dark_wood_mat, false)
		for p_idx: int in range(4):
			var px_p: float = -2.35 if (p_idx % 2 == 0) else -4.35
			var pz_p: float = -4.75 if (p_idx < 2) else -2.45
			ChapterHelpers.spawn_box(border_root, "TrailGatePile_%d" % p_idx, Vector3(px_p, -0.55, pz_p), Vector3(0.16, 1.25, 0.16), dark_wood_mat, false)
		var trail_gate: Node3D = Node3D.new()
		trail_gate.name = "KalirejoMountainTrailGate"
		trail_gate.position = Vector3(-2.45, 0.0, -3.60)
		trail_gate.rotation_degrees.y = -90.0
		border_root.add_child(trail_gate)
		ChapterHelpers.spawn_box(trail_gate, "TrailGatePostL", Vector3(-1.25, 0.92, 0.0), Vector3(0.14, 1.85, 0.14), wood_mat, false)
		ChapterHelpers.spawn_box(trail_gate, "TrailGatePostR", Vector3(1.25, 0.92, 0.0), Vector3(0.14, 1.85, 0.14), wood_mat, false)
		ChapterHelpers.spawn_box(trail_gate, "TrailGateSignBoard", Vector3(-1.25, 1.48, -0.10), Vector3(0.96, 0.38, 0.06), wood_mat, false)
		var tg_lbl: Label3D = Label3D.new()
		tg_lbl.name = "TrailGateSignLabel"
		tg_lbl.text = "Pos Sektor IV\n(Jalur Setapak Gunung)"
		tg_lbl.font_size = 18
		tg_lbl.pixel_size = 0.0033
		tg_lbl.modulate = Color(0.92, 0.88, 0.76)
		tg_lbl.outline_size = 4
		tg_lbl.outline_modulate = Color(0.08, 0.08, 0.08)
		tg_lbl.position = Vector3(-1.25, 1.48, -0.14)
		tg_lbl.rotation_degrees.y = 180.0
		trail_gate.add_child(tg_lbl)
		var ret_obj: Interactable = ChapterHelpers.spawn_interactable(
			trail_gate, "Day6ShortcutReturnObj", "Kembali ke Jalur Setapak Gunung (Pos Sektor IV)", "day6_return_post_shortcut",
			Vector3(0.0, 1.10, -0.60), Vector3(2.8, 2.2, 2.6), null, false, false
		)
		ret_obj.interact_radius = 3.6

	# --- 4. PARALLAX 3D AAA: LAYER 2 PERBUKITAN KAKI GUNUNG + LAYER 3 GUNUNG SELA 3D EROSI HIDROLIK ---
	var m_shader: Shader = ResourceLoader.load("res://shaders/distant_mountain.gdshader") as Shader
	var rock_tex_res: Texture2D = ResourceLoader.load("res://assets/textures/cliff_rock_dark.png") as Texture2D if ResourceLoader.exists("res://assets/textures/cliff_rock_dark.png") else null
	var for_tex_res: Texture2D = ResourceLoader.load("res://assets/textures/mossy_bark.png") as Texture2D if ResourceLoader.exists("res://assets/textures/mossy_bark.png") else null

	# A) Layer 2: Perbukitan Midground 3D (z = 190.5..350m) menyambung rapat dari tepi sawah (NOL celah void!) & memberi parallax 3D nyata!
	var fh_st: SurfaceTool = SurfaceTool.new()
	fh_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fh_cols: int = 68
	var fh_rows: int = 24
	var fh_xmin: float = -340.0
	var fh_xmax: float = 360.0
	var fh_zmin: float = 190.5
	var fh_zmax: float = 350.0
	var fh_pts: Array[Vector3] = []
	var fh_uvs: Array[Vector2] = []
	for rz: int in range(fh_rows + 1):
		var vz: float = float(rz) / float(fh_rows)
		var zm: float = lerpf(fh_zmin, fh_zmax, vz)
		for cx: int in range(fh_cols + 1):
			var ux: float = float(cx) / float(fh_cols)
			var xm: float = lerpf(fh_xmin, fh_xmax, ux)
			var ym: float = _kalirejo_foothill_height(xm, zm)
			fh_pts.append(Vector3(xm, ym, zm))
			fh_uvs.append(Vector2(ux, vz))
	var fh_stride: int = fh_cols + 1
	for rz: int in range(fh_rows):
		for cx: int in range(fh_cols):
			var i0: int = rz * fh_stride + cx
			var i1: int = i0 + 1
			var i2: int = i0 + fh_stride
			var i3: int = i2 + 1
			fh_st.set_uv(fh_uvs[i0]); fh_st.add_vertex(fh_pts[i0])
			fh_st.set_uv(fh_uvs[i1]); fh_st.add_vertex(fh_pts[i1])
			fh_st.set_uv(fh_uvs[i2]); fh_st.add_vertex(fh_pts[i2])
			fh_st.set_uv(fh_uvs[i1]); fh_st.add_vertex(fh_pts[i1])
			fh_st.set_uv(fh_uvs[i3]); fh_st.add_vertex(fh_pts[i3])
			fh_st.set_uv(fh_uvs[i2]); fh_st.add_vertex(fh_pts[i2])
	fh_st.generate_normals()
	fh_st.generate_tangents()
	var fh_mat: ShaderMaterial = ShaderMaterial.new()
	fh_mat.shader = m_shader
	fh_mat.set_shader_parameter("use_baked_maps", false)
	var fh_floor_ok: bool = ResourceLoader.exists("res://assets/textures/foothill_jungle_floor.png")
	fh_mat.set_shader_parameter("use_world_floor_detail", fh_floor_ok)
	if fh_floor_ok:
		fh_mat.set_shader_parameter("floor_tex", ResourceLoader.load("res://assets/textures/foothill_jungle_floor.png"))
	if ResourceLoader.exists("res://assets/textures/foothill_jungle_floor_normal.png"):
		fh_mat.set_shader_parameter("floor_normal_tex", ResourceLoader.load("res://assets/textures/foothill_jungle_floor_normal.png"))
	if rock_tex_res != null:
		fh_mat.set_shader_parameter("rock_tex", rock_tex_res)
	if for_tex_res != null:
		fh_mat.set_shader_parameter("forest_tex", for_tex_res)
	fh_mat.set_shader_parameter("normal_strength", 0.95)
	fh_mat.set_shader_parameter("forest_color", Color(0.095, 0.185, 0.085))
	fh_mat.set_shader_parameter("highland_grass_color", Color(0.15, 0.22, 0.10))
	fh_mat.set_shader_parameter("rock_color", Color(0.22, 0.24, 0.26))
	fh_mat.set_shader_parameter("detail_scale", 18.0)
	var fh_mi: MeshInstance3D = MeshInstance3D.new()
	fh_mi.name = "KalirejoMidgroundFoothills3D"
	fh_mi.mesh = fh_st.commit()
	fh_mi.material_override = fh_mat
	fh_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fh_mi.visibility_range_end = 0.0
	land.add_child(fh_mi)

	# B) Layer 3: Gunung Sela 3D Raksasa dari Heightmap Erosi Hidrolik + Baked Normal & Splat Map 1024x1024 (1 Draw Call!)
	var h_img: Image = null
	if ResourceLoader.exists("res://assets/textures/gunung_sela_height.png"):
		var h_tex: Texture2D = ResourceLoader.load("res://assets/textures/gunung_sela_height.png") as Texture2D
		if h_tex != null:
			h_img = h_tex.get_image()
	var m_st: SurfaceTool = SurfaceTool.new()
	m_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var m_cols: int = 72 if is_low else 92
	var m_rows: int = 48 if is_low else 64
	var m_xmin: float = -460.0
	var m_xmax: float = 490.0
	var m_zmin: float = 330.0
	var m_zmax: float = 690.0
	var m_peak_h: float = 195.0
	var m_pts: Array[Vector3] = []
	var m_uvs: Array[Vector2] = []
	var hw_px: int = h_img.get_width() - 1 if h_img != null else 0
	var hh_px: int = h_img.get_height() - 1 if h_img != null else 0
	for rz: int in range(m_rows + 1):
		var vz: float = float(rz) / float(m_rows)
		var zm: float = lerpf(m_zmin, m_zmax, vz)
		var py_i: int = clampi(int(round(vz * float(hh_px))), 0, hh_px)
		for cx: int in range(m_cols + 1):
			var ux: float = float(cx) / float(m_cols)
			var xm: float = lerpf(m_xmin, m_xmax, ux)
			var ym: float = -2.0
			if h_img != null:
				var px_i: int = clampi(int(round(ux * float(hw_px))), 0, hw_px)
				ym = h_img.get_pixel(px_i, py_i).r * m_peak_h - 2.0
			else:
				ym = _gunung_sela_height(xm * 0.5, zm * 0.5)
			m_pts.append(Vector3(xm, ym, zm))
			m_uvs.append(Vector2(ux, vz))
	var m_stride: int = m_cols + 1
	for rz: int in range(m_rows):
		for cx: int in range(m_cols):
			var i0: int = rz * m_stride + cx
			var i1: int = i0 + 1
			var i2: int = i0 + m_stride
			var i3: int = i2 + 1
			m_st.set_uv(m_uvs[i0]); m_st.add_vertex(m_pts[i0])
			m_st.set_uv(m_uvs[i1]); m_st.add_vertex(m_pts[i1])
			m_st.set_uv(m_uvs[i2]); m_st.add_vertex(m_pts[i2])
			m_st.set_uv(m_uvs[i1]); m_st.add_vertex(m_pts[i1])
			m_st.set_uv(m_uvs[i3]); m_st.add_vertex(m_pts[i3])
			m_st.set_uv(m_uvs[i2]); m_st.add_vertex(m_pts[i2])
	m_st.generate_normals()
	m_st.generate_tangents()
	var m_mat: ShaderMaterial = ShaderMaterial.new()
	m_mat.shader = m_shader
	m_mat.set_shader_parameter("use_baked_maps", true)
	if ResourceLoader.exists("res://assets/textures/gunung_sela_normal.png"):
		m_mat.set_shader_parameter("normal_map_tex", ResourceLoader.load("res://assets/textures/gunung_sela_normal.png"))
	if ResourceLoader.exists("res://assets/textures/gunung_sela_splat.png"):
		m_mat.set_shader_parameter("splat_tex", ResourceLoader.load("res://assets/textures/gunung_sela_splat.png"))
	if rock_tex_res != null:
		m_mat.set_shader_parameter("rock_tex", rock_tex_res)
	if for_tex_res != null:
		m_mat.set_shader_parameter("forest_tex", for_tex_res)
	m_mat.set_shader_parameter("normal_strength", 1.25)
	m_mat.set_shader_parameter("forest_color", Color(0.11, 0.21, 0.10))
	m_mat.set_shader_parameter("highland_grass_color", Color(0.17, 0.24, 0.12))
	m_mat.set_shader_parameter("rock_color", Color(0.24, 0.26, 0.29))
	m_mat.set_shader_parameter("detail_scale", 24.0)
	var m_mi: MeshInstance3D = MeshInstance3D.new()
	m_mi.name = "GunungSelaDistantPeak"
	m_mi.mesh = m_st.commit()
	m_mi.material_override = m_mat
	m_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m_mi.visibility_range_end = 0.0
	land.add_child(m_mi)

	# C) Hutan Pohon 3D Cosmo Gen di atas Perbukitan Midground & Kaki Lereng Gunung Sela (hanya 2 Draw Calls via MultiMesh!)
	var hill_tree_xforms: Array[Transform3D] = []
	var h_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	h_rng.seed = 99124
	var mid_tree_count: int = 160 if is_low else 290
	for hti: int in range(mid_tree_count):
		var hx: float = h_rng.randf_range(-240.0, 250.0)
		var hz: float = h_rng.randf_range(222.0, 336.0)
		var hy: float = _kalirejo_foothill_height(hx, hz)
		if hy < 0.8:
			continue
		var hsc: float = h_rng.randf_range(1.45, 2.35)
		var hb: Basis = Basis(Vector3.UP, h_rng.randf_range(0.0, TAU)).scaled(Vector3(hsc, hsc * h_rng.randf_range(0.92, 1.16), hsc))
		hill_tree_xforms.append(Transform3D(hb, Vector3(hx, hy - 0.85, hz)))
	# Tambah pepohonan 3D di kaki lereng bawah Gunung Sela (y = 6..62m) agar kaki gunung rimbun berhutan, bukan warna flat!
	if h_img != null:
		var mtn_tree_count: int = 90 if is_low else 185
		for mti: int in range(mtn_tree_count):
			var mx: float = h_rng.randf_range(-280.0, 300.0)
			var mz: float = h_rng.randf_range(342.0, 465.0)
			var ux_t: float = clampf((mx - m_xmin) / (m_xmax - m_xmin), 0.0, 1.0)
			var vz_t: float = clampf((mz - m_zmin) / (m_zmax - m_zmin), 0.0, 1.0)
			var px_t: int = clampi(int(round(ux_t * float(hw_px))), 0, hw_px)
			var py_t: int = clampi(int(round(vz_t * float(hh_px))), 0, hh_px)
			var my: float = h_img.get_pixel(px_t, py_t).r * m_peak_h - 2.0
			if my < 5.0 or my > 64.0:
				continue
			var msc: float = h_rng.randf_range(2.35, 3.65)
			var mb: Basis = Basis(Vector3.UP, h_rng.randf_range(0.0, TAU)).scaled(Vector3(msc, msc * h_rng.randf_range(0.90, 1.15), msc))
			hill_tree_xforms.append(Transform3D(mb, Vector3(mx, my - 1.35, mz)))
	if not hill_tree_xforms.is_empty():
		var ht_path: String = "res://assets/models/trees/tree_arch_3_trunk.res"
		var hc_path: String = "res://assets/models/trees/tree_arch_3_canopy.res"
		if ResourceLoader.exists(ht_path):
			var ht_mm: MultiMesh = MultiMesh.new()
			ht_mm.transform_format = MultiMesh.TRANSFORM_3D
			ht_mm.mesh = ResourceLoader.load(ht_path) as ArrayMesh
			ht_mm.instance_count = hill_tree_xforms.size()
			for i: int in range(hill_tree_xforms.size()):
				ht_mm.set_instance_transform(i, hill_tree_xforms[i])
			var ht_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			ht_mmi.name = "KalirejoHillForestTrunkMM"
			ht_mmi.multimesh = ht_mm
			ht_mmi.material_override = cosmo_trunk_mat
			ht_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ht_mmi.visibility_range_end = 560.0
			land.add_child(ht_mmi)
		if ResourceLoader.exists(hc_path):
			var hc_mm: MultiMesh = MultiMesh.new()
			hc_mm.transform_format = MultiMesh.TRANSFORM_3D
			hc_mm.mesh = ResourceLoader.load(hc_path) as ArrayMesh
			hc_mm.instance_count = hill_tree_xforms.size()
			for i: int in range(hill_tree_xforms.size()):
				hc_mm.set_instance_transform(i, hill_tree_xforms[i])
			var hc_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			hc_mmi.name = "KalirejoHillForestCanopyMM"
			hc_mmi.multimesh = hc_mm
			hc_mmi.material_override = cosmo_canopy_mats[2]
			hc_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hc_mmi.visibility_range_end = 620.0
			land.add_child(hc_mmi)

	# D) Detailing Dasar Kaki Gunung (z = 190.4..242m): Belukar Pakis Tropis + Alang-Alang Tanggul + Batu Vulkanik Berlumut (3 Draw Calls!)
	var ug_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	ug_rng.seed = 44781
	var fern_xforms: Array[Transform3D] = []
	var fern_count: int = 280 if is_low else 560
	for ug_i: int in range(fern_count):
		var is_front_band: bool = (ug_i < int(float(fern_count) * 0.65))
		var ug_x: float = ug_rng.randf_range(-115.0, 125.0) if is_front_band else ug_rng.randf_range(-155.0, 165.0)
		var ug_z: float = ug_rng.randf_range(191.2, 216.0) if is_front_band else ug_rng.randf_range(216.0, 244.0)
		var ug_y: float = _kalirejo_foothill_height(ug_x, ug_z)
		var ug_sw: float = ug_rng.randf_range(1.15, 2.25)
		var ug_sh: float = ug_sw * ug_rng.randf_range(0.82, 1.18)
		var ug_b: Basis = Basis(Vector3.UP, ug_rng.randf_range(0.0, TAU)).scaled(Vector3(ug_sw, ug_sh, ug_sw))
		fern_xforms.append(Transform3D(ug_b, Vector3(ug_x, ug_y - 0.14, ug_z)))
	if not fern_xforms.is_empty():
		var fern_mat: ShaderMaterial = ShaderMaterial.new()
		fern_mat.shader = ResourceLoader.load(grass_sh_path) as Shader
		fern_mat.set_shader_parameter("low_quality", is_low)
		var fern_tex_path: String = "res://assets/textures/tropical_fern_bush_alpha.png" if ResourceLoader.exists("res://assets/textures/tropical_fern_bush_alpha.png") else weed_tex_path
		if ResourceLoader.exists(fern_tex_path):
			fern_mat.set_shader_parameter("albedo_texture", ResourceLoader.load(fern_tex_path))
		fern_mat.set_shader_parameter("tint_color", Color(0.58, 0.64, 0.54, 1.0) if is_ch1_day_mode else Color(0.22, 0.28, 0.20, 1.0))
		fern_mat.set_shader_parameter("dry_tint_color", Color(0.62, 0.58, 0.42, 1.0) if is_ch1_day_mode else Color(0.24, 0.26, 0.18, 1.0))
		fern_mat.set_shader_parameter("alpha_scissor_threshold", 0.36)
		fern_mat.set_shader_parameter("mip_bias", 0.15)
		fern_mat.set_shader_parameter("saturation", 0.86)
		fern_mat.set_shader_parameter("wind_strength", 0.05)
		fern_mat.set_shader_parameter("wind_speed", 1.35)
		fern_mat.set_shader_parameter("backlight_strength", 0.04)
		fern_mat.set_shader_parameter("player_pos", Vector3(0.0, 0.0, 166.0))
		fern_mat.set_shader_parameter("fade_start", 175.0)
		fern_mat.set_shader_parameter("fade_end", 245.0)
		fern_mat.set_shader_parameter("cloud_shadow_strength", 0.0)
		var f_mm: MultiMesh = MultiMesh.new()
		f_mm.transform_format = MultiMesh.TRANSFORM_3D
		f_mm.mesh = _build_crossed_paddy_mesh(1.18, 1.38)
		f_mm.instance_count = fern_xforms.size()
		for i: int in range(fern_xforms.size()):
			f_mm.set_instance_transform(i, fern_xforms[i])
		var f_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		f_mmi.name = "KalirejoFoothillUndergrowthMM"
		f_mmi.multimesh = f_mm
		f_mmi.material_override = fern_mat
		f_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f_mmi.visibility_range_end = 240.0
		land.add_child(f_mmi)

	# Alang-alang / rumput liar tinggi di bibir tanggul perbatasan sawah & kaki bukit (z = 190.4..209m)
	var bank_grass_xforms: Array[Transform3D] = []
	var bg_count: int = 200 if is_low else 420
	for bgi: int in range(bg_count):
		var bgx: float = ug_rng.randf_range(-115.0, 125.0)
		var bgz: float = ug_rng.randf_range(190.4, 209.5)
		var bgy: float = _kalirejo_foothill_height(bgx, bgz)
		var bgsc: float = ug_rng.randf_range(1.15, 2.05)
		var bgb: Basis = Basis(Vector3.UP, ug_rng.randf_range(0.0, TAU)).scaled(Vector3(bgsc, bgsc * ug_rng.randf_range(0.85, 1.25), bgsc))
		bank_grass_xforms.append(Transform3D(bgb, Vector3(bgx, bgy - 0.12, bgz)))
	if not bank_grass_xforms.is_empty():
		var bg_mat: ShaderMaterial = dike_weed_mat.duplicate() as ShaderMaterial
		bg_mat.set_shader_parameter("tint_color", Color(0.24, 0.31, 0.17, 1.0) if is_ch1_day_mode else Color(0.12, 0.18, 0.10, 1.0))
		bg_mat.set_shader_parameter("dry_tint_color", Color(0.36, 0.33, 0.18, 1.0) if is_ch1_day_mode else Color(0.16, 0.18, 0.10, 1.0))
		bg_mat.set_shader_parameter("fade_start", 155.0)
		bg_mat.set_shader_parameter("fade_end", 220.0)
		var bg_mm: MultiMesh = MultiMesh.new()
		bg_mm.transform_format = MultiMesh.TRANSFORM_3D
		bg_mm.mesh = _build_crossed_paddy_mesh(0.68, 1.05)
		bg_mm.instance_count = bank_grass_xforms.size()
		for i: int in range(bank_grass_xforms.size()):
			bg_mm.set_instance_transform(i, bank_grass_xforms[i])
		var bg_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		bg_mmi.name = "KalirejoFoothillGrassMM"
		bg_mmi.multimesh = bg_mm
		bg_mmi.material_override = bg_mat
		bg_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bg_mmi.visibility_range_end = 215.0
		land.add_child(bg_mmi)

	# Batu vulkanik berlumut 3D tersebar di tanggul & sela akar kaki bukit (1 Draw Call)
	var boulder_xforms: Array[Transform3D] = []
	var bld_count: int = 45 if is_low else 85
	for bi2: int in range(bld_count):
		var blx: float = ug_rng.randf_range(-115.0, 125.0)
		var blz: float = ug_rng.randf_range(191.0, 226.0)
		var bly: float = _kalirejo_foothill_height(blx, blz)
		var sx_b: float = ug_rng.randf_range(0.75, 2.25)
		var sy_b: float = ug_rng.randf_range(0.50, 1.35)
		var sz_b: float = ug_rng.randf_range(0.70, 2.10)
		var blb: Basis = (Basis(Vector3.UP, ug_rng.randf_range(0.0, TAU)) * Basis(Vector3.RIGHT, ug_rng.randf_range(-0.18, 0.18))).scaled(Vector3(sx_b, sy_b, sz_b))
		boulder_xforms.append(Transform3D(blb, Vector3(blx, bly - 0.18, blz)))
	if not boulder_xforms.is_empty():
		var bld_mat: StandardMaterial3D = StandardMaterial3D.new()
		if rock_tex_res != null:
			bld_mat.albedo_texture = rock_tex_res
		bld_mat.albedo_color = Color(0.38, 0.42, 0.35) if is_ch1_day_mode else Color(0.20, 0.23, 0.20)
		bld_mat.roughness = 0.94
		var bld_mm: MultiMesh = MultiMesh.new()
		bld_mm.transform_format = MultiMesh.TRANSFORM_3D
		bld_mm.mesh = _build_mossy_boulder_mesh()
		bld_mm.instance_count = boulder_xforms.size()
		for i: int in range(boulder_xforms.size()):
			bld_mm.set_instance_transform(i, boulder_xforms[i])
		var bld_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		bld_mmi.name = "KalirejoFoothillBouldersMM"
		bld_mmi.multimesh = bld_mm
		bld_mmi.material_override = bld_mat
		bld_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bld_mmi.visibility_range_end = 225.0
		land.add_child(bld_mmi)

static func _build_kalirejo_village_life_props(
	hq_root: Node3D,
	is_ch1_day_mode: bool,
	dark_wood_mat: StandardMaterial3D,
	wood_mat: StandardMaterial3D,
	conc_mat: StandardMaterial3D,
	bark_mat: StandardMaterial3D,
	lincak_spots: Array[Dictionary] = []
) -> void:
	var life: Node3D = Node3D.new()
	life.name = "KalirejoVillageLifeProps"
	hq_root.add_child(life)

	var is_low: bool = GameManager.quality_low or GameManager.gfx_low_fx
	var wire_mat: StandardMaterial3D = StandardMaterial3D.new()
	wire_mat.albedo_color = Color(0.10, 0.11, 0.12)
	wire_mat.roughness = 0.75
	var lamp_mat: StandardMaterial3D = StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(0.98, 0.94, 0.82)
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(1.0, 0.88, 0.58)
	lamp_mat.emission_energy_multiplier = (0.35 if GameManager.world_phase == GameManager.WorldPhase.SILENT else 0.70) if is_ch1_day_mode else 1.85
	var cloth_shader: Shader = ResourceLoader.load("res://shaders/cloth_sway.gdshader") as Shader if ResourceLoader.exists("res://shaders/cloth_sway.gdshader") else null
	var cloth_mats: Array[Material] = []
	for col_c: Color in [
		Color(0.50, 0.19, 0.18), Color(0.25, 0.35, 0.48),
		Color(0.68, 0.65, 0.58), Color(0.26, 0.38, 0.27),
		Color(0.56, 0.45, 0.26)
	]:
		if cloth_shader != null:
			var sm_c: ShaderMaterial = ShaderMaterial.new()
			sm_c.shader = cloth_shader
			sm_c.set_shader_parameter("cloth_color", Color(col_c.r, col_c.g, col_c.b, 1.0))
			sm_c.set_shader_parameter("wind_strength", 0.075)
			sm_c.set_shader_parameter("wind_speed", 1.65)
			cloth_mats.append(sm_c)
		else:
			var cm: StandardMaterial3D = StandardMaterial3D.new()
			cm.albedo_color = col_c
			cm.roughness = 0.94
			cm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			cloth_mats.append(cm)
	var pot_mat: StandardMaterial3D = StandardMaterial3D.new()
	pot_mat.albedo_color = Color(0.62, 0.34, 0.22)
	pot_mat.roughness = 0.86

	# --- 1. TIANG LISTRIK KAYU, KABEL GANTUNG, & LAMPU GANG KAMPUNG (z = 46..136) ---
	var pole_zs: Array[float] = [46.0, 64.0, 82.0, 100.0, 118.0, 134.0]
	var prev_top: Vector3 = Vector3.ZERO
	for pi: int in range(pole_zs.size()):
		var pz: float = pole_zs[pi]
		var side_p: float = -1.0 if (pi % 2 == 0) else 1.0
		var px: float = TerrainBuilder.kalirejo_gang_x(pz) + side_p * 3.55
		var py: float = TerrainBuilder.height_at(px, pz, false)
		ChapterHelpers.spawn_box(life, "GangPole_%d" % pi, Vector3(px, py + 3.0, pz), Vector3(0.16, 6.0, 0.16), dark_wood_mat, true)
		ChapterHelpers.spawn_box(life, "GangLampArm_%d" % pi, Vector3(px - side_p * 0.55, py + 5.25, pz), Vector3(1.10, 0.07, 0.07), dark_wood_mat, false)
		ChapterHelpers.spawn_box(life, "GangLampBulb_%d" % pi, Vector3(px - side_p * 1.02, py + 5.12, pz), Vector3(0.24, 0.16, 0.24), lamp_mat, false)
		var cur_top: Vector3 = Vector3(px, py + 5.75, pz)
		if pi > 0:
			var w_mid: Vector3 = (prev_top + cur_top) * 0.5
			var w_len: float = prev_top.distance_to(cur_top)
			var w_mi: MeshInstance3D = ChapterHelpers.spawn_box(life, "GangWire_%d" % pi, w_mid, Vector3(0.03, 0.03, w_len), wire_mat, false)
			if w_len > 0.05:
				w_mi.basis = Basis.looking_at((cur_top - prev_top) / w_len, Vector3.UP)
		prev_top = cur_top

	# --- 2. BENDERA KECIL MERAH-PUTIH MELINTANG DI ATAS GANG KAMPUNG (tiang bambu kiri-kanan + tali jelas + berkibar) ---
	var pen_mesh: PlaneMesh = PlaneMesh.new()
	pen_mesh.size = Vector2(0.24, 0.26)
	pen_mesh.subdivide_width = 3
	pen_mesh.subdivide_depth = 3
	pen_mesh.orientation = PlaneMesh.FACE_Z
	for f_idx: int in range(3):
		var fz: float = [48.5, 76.5, 108.5][f_idx]
		var gx_f: float = TerrainBuilder.kalirejo_gang_x(fz)
		var g_fy: float = TerrainBuilder.height_at(gx_f, fz, false)
		var fy: float = g_fy + 4.15
		ChapterHelpers.spawn_box(life, "PennantPostL_%d" % f_idx, Vector3(gx_f - 3.85, g_fy + 2.15, fz), Vector3(0.09, 4.30, 0.09), dark_wood_mat, false)
		ChapterHelpers.spawn_box(life, "PennantPostR_%d" % f_idx, Vector3(gx_f + 3.85, g_fy + 2.15, fz), Vector3(0.09, 4.30, 0.09), dark_wood_mat, false)
		ChapterHelpers.spawn_box(life, "PennantRope_%d" % f_idx, Vector3(gx_f, fy, fz), Vector3(7.75, 0.045, 0.045), wire_mat, false)
		for bi: int in range(-4, 5):
			var bx: float = gx_f + float(bi) * 0.78
			var f_mat: Material = cloth_mats[0] if (bi % 2 == 0) else cloth_mats[2]
			var pmi: MeshInstance3D = MeshInstance3D.new()
			pmi.name = "Pennant_%d_%d" % [f_idx, bi + 5]
			pmi.mesh = pen_mesh
			pmi.position = Vector3(bx, fy - 0.14, fz)
			pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pmi.material_override = f_mat
			life.add_child(pmi)

	# --- 3. 7 JEMURAN BAJU KUSAM BERKIBAR & 8 BANGKU LINCAK HALAMAN DI SEPANJANG GANG ---
	var cloth_plane_short: PlaneMesh = PlaneMesh.new()
	cloth_plane_short.size = Vector2(0.44, 0.60)
	cloth_plane_short.subdivide_width = 5
	cloth_plane_short.subdivide_depth = 5
	cloth_plane_short.orientation = PlaneMesh.FACE_X
	var cloth_plane_long: PlaneMesh = PlaneMesh.new()
	cloth_plane_long.size = Vector2(0.44, 0.76)
	cloth_plane_long.subdivide_width = 5
	cloth_plane_long.subdivide_depth = 5
	cloth_plane_long.orientation = PlaneMesh.FACE_X
	var laundry_zs: Array[float] = [56.0, 68.5, 81.0, 93.5, 105.0, 117.0, 127.5]
	for li: int in range(laundry_zs.size()):
		var lz: float = laundry_zs[li]
		var side_l: float = 1.0 if (li % 2 == 0) else -1.0
		var lx: float = TerrainBuilder.kalirejo_gang_x(lz) + side_l * 4.55
		var ly: float = TerrainBuilder.height_at(lx, lz, false)
		ChapterHelpers.spawn_box(life, "JemPostA_%d" % li, Vector3(lx, ly + 0.95, lz - 1.45), Vector3(0.08, 1.9, 0.08), dark_wood_mat, true)
		ChapterHelpers.spawn_box(life, "JemPostB_%d" % li, Vector3(lx, ly + 0.95, lz + 1.45), Vector3(0.08, 1.9, 0.08), dark_wood_mat, true)
		ChapterHelpers.spawn_box(life, "JemWire_%d" % li, Vector3(lx, ly + 1.78, lz), Vector3(0.03, 0.03, 2.9), wire_mat, false)
		for ci: int in range(4):
			var cz: float = lz - 0.95 + float(ci) * 0.64
			var is_short: bool = (ci % 2 == 0)
			var c_h: float = 0.60 if is_short else 0.76
			var cmi: MeshInstance3D = MeshInstance3D.new()
			cmi.name = "Cloth_%d_%d" % [li, ci]
			cmi.mesh = cloth_plane_short if is_short else cloth_plane_long
			cmi.position = Vector3(lx, ly + 1.77 - c_h * 0.5, cz)
			cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cmi.material_override = cloth_mats[(li + ci) % cloth_mats.size()]
			life.add_child(cmi)

	var lincak_top_mat: StandardMaterial3D = wood_mat
	var lincak_leg_mat: StandardMaterial3D = dark_wood_mat
	if ResourceLoader.exists("res://assets/textures/bamboo_fence_natural.png"):
		lincak_top_mat = StandardMaterial3D.new()
		lincak_top_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bamboo_fence_natural.png") as Texture2D
		lincak_top_mat.albedo_color = Color(0.95, 0.90, 0.80)
		lincak_top_mat.uv1_triplanar = true
		lincak_top_mat.uv1_scale = Vector3(1.1, 1.1, 1.1)
		lincak_top_mat.roughness = 0.84
	if ResourceLoader.exists("res://assets/textures/wood_furniture_jati.png"):
		lincak_leg_mat = StandardMaterial3D.new()
		lincak_leg_mat.albedo_texture = ResourceLoader.load("res://assets/textures/wood_furniture_jati.png") as Texture2D
		lincak_leg_mat.albedo_color = Color(0.76, 0.66, 0.56)
		lincak_leg_mat.uv1_triplanar = true
		lincak_leg_mat.roughness = 0.82
	var active_lincaks: Array[Dictionary] = lincak_spots
	if active_lincaks.is_empty():
		var fallback_zs: Array[float] = [58.0, 63.0, 70.0, 85.0, 95.0, 108.0, 119.0, 129.0]
		for fbi: int in range(fallback_zs.size()):
			var fbz: float = fallback_zs[fbi]
			var fb_side: float = -1.0 if (fbi % 2 == 0) else 1.0
			active_lincaks.append({"x": TerrainBuilder.kalirejo_gang_x(fbz) + fb_side * 3.95, "z": fbz, "side": fb_side})
	for bni: int in range(active_lincaks.size()):
		var lsp: Dictionary = active_lincaks[bni]
		var bz: float = float(lsp["z"])
		var bx: float = float(lsp["x"])
		var by: float = TerrainBuilder.height_at(bx, bz, false)
		ChapterHelpers.spawn_box(life, "LincakTop_%d" % bni, Vector3(bx, by + 0.365, bz), Vector3(0.42, 0.055, 1.44), lincak_top_mat, true)
		ChapterHelpers.spawn_box(life, "LincakFrame_%d" % bni, Vector3(bx, by + 0.315, bz), Vector3(0.32, 0.045, 1.28), lincak_leg_mat, false)
		for lxi: float in [-0.14, 0.14]:
			for lzi: float in [-0.58, 0.58]:
				ChapterHelpers.spawn_box(life, "LincakLeg_%d_%d_%d" % [bni, int(lxi * 100), int(lzi * 100)], Vector3(bx + lxi, by + 0.175, bz + lzi), Vector3(0.06, 0.35, 0.06), lincak_leg_mat, false)

	# --- 4. POT TANAMAN, BATU PIJAKAN, & SEMAK TROPIS RIMBUN DI TEPI HALAMAN (MultiMesh 1 draw call!) ---
	var shrub_xforms: Array[Transform3D] = []
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 88124
	var sz_cur: float = 44.0
	while sz_cur <= 137.0:
		var gx_s: float = TerrainBuilder.kalirejo_gang_x(sz_cur)
		for side_s: float in [-1.0, 1.0]:
			var sx: float = gx_s + side_s * rng.randf_range(2.85, 5.4)
			var sy: float = TerrainBuilder.height_at(sx, sz_cur, false)
			var sc_s: float = rng.randf_range(0.68, 1.22)
			shrub_xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc_s, sc_s, sc_s)), Vector3(sx, sy - 0.04, sz_cur)))
		if int(sz_cur) % 12 == 0:
			var pot_x: float = gx_s - 3.65
			var pot_y: float = TerrainBuilder.height_at(pot_x, sz_cur, false)
			ChapterHelpers.spawn_box(life, "YardPot_%d" % int(sz_cur), Vector3(pot_x, pot_y + 0.24, sz_cur), Vector3(0.46, 0.48, 0.46), pot_mat, false)
			shrub_xforms.append(Transform3D(Basis.from_scale(Vector3(0.55, 0.55, 0.55)), Vector3(pot_x, pot_y + 0.42, sz_cur)))
			# Tumpukan kayu bakar kecil di seberang pot
			var fw_x: float = gx_s + 4.85
			var fw_y: float = TerrainBuilder.height_at(fw_x, sz_cur + 1.5, false)
			ChapterHelpers.spawn_box(life, "Firewood_%d" % int(sz_cur), Vector3(fw_x, fw_y + 0.24, sz_cur + 1.5), Vector3(0.85, 0.46, 0.65), bark_mat, true)
		sz_cur += 2.35

	if not shrub_xforms.is_empty():
		var sh_sh_path: String = "res://shaders/wind_grass_card_low.gdshader" if is_low else "res://shaders/wind_grass_card.gdshader"
		var sh_mat: ShaderMaterial = ShaderMaterial.new()
		sh_mat.shader = ResourceLoader.load(sh_sh_path) as Shader
		sh_mat.set_shader_parameter("low_quality", is_low)
		var sh_tex_path: String = "res://assets/textures/tropical_fern_bush_alpha.png" if ResourceLoader.exists("res://assets/textures/tropical_fern_bush_alpha.png") else "res://assets/textures/grass_tuft_alpha.png"
		if ResourceLoader.exists(sh_tex_path):
			sh_mat.set_shader_parameter("albedo_texture", ResourceLoader.load(sh_tex_path))
		sh_mat.set_shader_parameter("tint_color", Color(0.36, 0.52, 0.24, 1.0) if is_ch1_day_mode else Color(0.14, 0.22, 0.12, 1.0))
		sh_mat.set_shader_parameter("dry_tint_color", Color(0.46, 0.56, 0.26, 1.0) if is_ch1_day_mode else Color(0.18, 0.24, 0.14, 1.0))
		sh_mat.set_shader_parameter("player_pos", Vector3(10.0, 0.0, 90.0))
		sh_mat.set_shader_parameter("fade_start", 85.0)
		sh_mat.set_shader_parameter("fade_end", 125.0)
		sh_mat.set_shader_parameter("cloud_shadow_strength", 0.0)
		var sh_mm: MultiMesh = MultiMesh.new()
		sh_mm.transform_format = MultiMesh.TRANSFORM_3D
		sh_mm.mesh = _build_crossed_paddy_mesh(0.55, 0.92)
		sh_mm.instance_count = shrub_xforms.size()
		for i: int in range(shrub_xforms.size()):
			sh_mm.set_instance_transform(i, shrub_xforms[i])
		var sh_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		sh_mmi.name = "KalirejoYardShrubsMM"
		sh_mmi.multimesh = sh_mm
		sh_mmi.material_override = sh_mat
		sh_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sh_mmi.visibility_range_end = 75.0
		life.add_child(sh_mmi)

	# --- 5. ORANG-ORANGAN SAWAH (SCARECROW) BERCAPING DI TENGAH PETAK SAWAH ---
	var gx_end: float = TerrainBuilder.kalirejo_gang_x(140.0)
	var sc_pos: Vector3 = Vector3(gx_end - 8.2, -0.15, 152.5)
	var scarecrow: Node3D = Node3D.new()
	scarecrow.name = "SawahScarecrow"
	scarecrow.position = sc_pos
	scarecrow.rotation_degrees.y = 18.0
	life.add_child(scarecrow)
	ChapterHelpers.spawn_box(scarecrow, "PoleV", Vector3(0.0, 1.05, 0.0), Vector3(0.08, 2.25, 0.08), dark_wood_mat, false)
	ChapterHelpers.spawn_box(scarecrow, "PoleH", Vector3(0.0, 1.55, 0.0), Vector3(1.55, 0.07, 0.07), dark_wood_mat, false)
	var burlap_mat: StandardMaterial3D = StandardMaterial3D.new()
	burlap_mat.albedo_color = Color(0.46, 0.40, 0.31)
	burlap_mat.roughness = 0.94
	ChapterHelpers.spawn_box(scarecrow, "Shirt", Vector3(0.0, 1.32, 0.0), Vector3(0.56, 0.68, 0.20), burlap_mat, false)
	ChapterHelpers.spawn_box(scarecrow, "Sleeves", Vector3(0.0, 1.52, 0.0), Vector3(1.18, 0.18, 0.16), burlap_mat, false)
	ChapterHelpers.spawn_box(scarecrow, "Head", Vector3(0.0, 1.85, 0.0), Vector3(0.28, 0.28, 0.28), conc_mat, false)
	var caping_mesh: CylinderMesh = CylinderMesh.new()
	caping_mesh.top_radius = 0.04
	caping_mesh.bottom_radius = 0.42
	caping_mesh.height = 0.24
	caping_mesh.radial_segments = 10
	var caping_mi: MeshInstance3D = MeshInstance3D.new()
	caping_mi.name = "CapingHat"
	caping_mi.mesh = caping_mesh
	caping_mi.material_override = wood_mat
	caping_mi.position = Vector3(0.0, 2.08, 0.0)
	scarecrow.add_child(caping_mi)

	# Optimasi Android Draw Calls: matikan shadow & batasi jarak render prop kecil di sepanjang gang kampung
	for lp_ch: Node in life.get_children():
		if lp_ch is MeshInstance3D:
			var lp_mi: MeshInstance3D = lp_ch as MeshInstance3D
			lp_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if lp_mi.name.begins_with("GangPole_"):
				lp_mi.visibility_range_end = 64.0
			else:
				lp_mi.visibility_range_end = 42.0
			lp_mi.visibility_range_end_margin = 4.0


static func _spawn_kalirejo_living_npcs(hq_root: Node3D, sub_npcs: Dictionary = {}, well_x: float = -4.45, well_z: float = 78.0, lincak_spots: Array[Dictionary] = []) -> void:
	# Reaksi keramaian Desa Kalirejo terhadap WorldPhase: ALIVE (16 warga), UNEASY/Hari 6 (6 warga cemas), SILENT/Hari 7+ (desa kosong senyap)
	var active_wp: int = int(GameManager.world_phase)
	if active_wp == int(GameManager.WorldPhase.SILENT):
		return
	var uneasy_keep: PackedStringArray = PackedStringArray([
		"NPC_PenjagaRukoBarat", "NPC_GangChat1A", "NPC_GangChat1B",
		"NPC_SumurIbuA", "NPC_LincakSit2", "NPC_PetaniPematang"
	])
	var gx_end: float = TerrainBuilder.kalirejo_gang_x(140.0)
	var crowd_defs: Array[Dictionary] = [
		# A) Ruko & Warung Pinggir Jalan Raya (4 warga dengan .glb & suara unik)
		{"name": "NPC_PenjagaRukoBarat", "glb": "res://assets/models/npcs/npc_pak_hendro_ruko.glb", "x": -16.5, "z": 38.6, "y_off": 0.30, "yaw": 180.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Idle", "PickUp_Table"]), "talk": "Idle_Talking", "prompt": "Sapa Pak Hendro (Pemilik Toko Kelontong)", "act": "npc_talk_pak_hendro"},
		{"name": "NPC_PembeliWarungKopi", "glb": "res://assets/models/npcs/npc_mas_agus_kopi.glb", "x": -25.4, "z": 36.8, "y_off": 0.0, "yaw": 15.0, "anim": "Idle_Talking", "pool": PackedStringArray(["Idle_Talking", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Sapa Mas Agus (Warga di Warung Kopi)", "act": "npc_talk_mas_agus"},
		{"name": "NPC_MontirBengkel", "glb": "res://assets/models/npcs/npc_bang_dedi_bengkel.glb", "x": 27.6, "z": 36.9, "y_off": 0.0, "yaw": 170.0, "anim": "Interact", "pool": PackedStringArray(["Interact", "Idle", "Idle_FoldArms"]), "talk": "Idle_Talking", "prompt": "Sapa Bang Dedi (Montir Bengkel Desa)", "act": "npc_talk_bang_dedi"},
		{"name": "NPC_PembeliSembako", "glb": "res://assets/models/npcs/npc_bu_yanti_sembako.glb", "x": 19.6, "z": 36.8, "y_off": 0.30, "yaw": -25.0, "anim": "breathing_idle", "pool": PackedStringArray(["breathing_idle", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Sapa Bu Yanti (Warga Belanja Sembako)", "act": "npc_talk_bu_yanti"},
		# B) Pasangan Warga Ngobrol di Sepanjang Gang Tanah (6 warga)
		{"name": "NPC_GangChat1A", "glb": "res://assets/models/npcs/npc_pak_budi_gang.glb", "x": TerrainBuilder.kalirejo_gang_x(58.0) - 2.2, "z": 58.0, "y_off": 0.0, "yaw": 80.0, "anim": "Idle_Talking", "pool": PackedStringArray(["Idle_Talking", "Yes", "Idle"]), "talk": "Idle_Talking", "prompt": "Sapa Pak Budi (Warga Gang Kampung)", "act": "npc_talk_pak_budi"},
		{"name": "NPC_GangChat1B", "glb": "res://assets/models/npcs/npc_mbah_suro_gang.glb", "x": TerrainBuilder.kalirejo_gang_x(58.5) - 0.8, "z": 58.6, "y_off": 0.0, "yaw": -105.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Yes", "Idle_Talking"]), "talk": "Idle_Talking", "prompt": "Sapa Mbah Suro (Sesepuh Gang)", "act": "npc_talk_mbah_suro"},
		{"name": "NPC_SumurIbuA", "glb": "res://assets/models/npcs/npc_bu_siti_sumur.glb", "x": well_x + 1.35, "z": well_z - 0.55, "y_off": 0.0, "yaw": -85.0, "anim": "Interact", "pool": PackedStringArray(["Interact", "Idle_Talking", "Yes"]), "talk": "Idle_Talking", "prompt": "Tanya Bu Siti (Ibu di Sumur Kampung)", "act": "kalirejo_quest_sumur"},
		{"name": "NPC_SumurIbuB", "glb": "res://assets/models/npcs/npc_mbak_lastri_sumur.glb", "x": well_x + 1.45, "z": well_z + 0.85, "y_off": 0.0, "yaw": -135.0, "anim": "Idle_Talking", "pool": PackedStringArray(["Idle_Talking", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Sapa Mbak Lastri (Tetangga di Sumur)", "act": "npc_talk_mbak_lastri"},
		{"name": "NPC_GangChat2A", "glb": "res://assets/models/npcs/npc_mas_dani_gang.glb", "x": TerrainBuilder.kalirejo_gang_x(102.0) + 2.3, "z": 102.0, "y_off": 0.0, "yaw": -75.0, "anim": "Idle_Talking", "pool": PackedStringArray(["Idle_Talking", "Idle", "Yes"]), "talk": "Idle_Talking", "prompt": "Sapa Mas Dani (Pemuda Kampung)", "act": "npc_talk_mas_dani"},
		{"name": "NPC_GangChat2B", "glb": "res://assets/models/npcs/npc_pak_eko_gang.glb", "x": TerrainBuilder.kalirejo_gang_x(102.8) + 1.0, "z": 102.8, "y_off": 0.0, "yaw": 105.0, "anim": "Idle_FoldArms", "pool": PackedStringArray(["Idle_FoldArms", "Yes", "Idle"]), "talk": "Idle_Talking", "prompt": "Sapa Pak Eko (Warga Ujung Gang)", "act": "npc_talk_pak_eko"},
		# C) Warga Duduk Santai di Lincak/Bangku Halaman (3 warga — diselaraskan dengan titik lincak aman antar-pintu)
		{"name": "NPC_LincakSit1", "glb": "res://assets/models/npcs/npc_bu_ningsih_lincak.glb", "x": float(lincak_spots[1]["x"]) - float(lincak_spots[1]["side"]) * 0.12 if lincak_spots.size() > 1 else TerrainBuilder.kalirejo_gang_x(63.0) + 3.85, "z": float(lincak_spots[1]["z"]) if lincak_spots.size() > 1 else 63.0, "y_off": 0.02, "yaw": -90.0 if (lincak_spots.size() <= 1 or float(lincak_spots[1]["side"]) > 0.0) else 90.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle", "Sitting_Talking"]), "talk": "Sitting_Talking", "prompt": "Sapa Bu Ningsih (Warga di Lincak)", "act": "npc_talk_bu_ningsih"},
		{"name": "NPC_LincakSit2", "glb": "res://assets/models/npcs/npc_mbah_karto_lincak.glb", "x": float(lincak_spots[3]["x"]) - float(lincak_spots[3]["side"]) * 0.12 if lincak_spots.size() > 3 else TerrainBuilder.kalirejo_gang_x(85.0) + 3.85, "z": float(lincak_spots[3]["z"]) if lincak_spots.size() > 3 else 85.0, "y_off": 0.02, "yaw": -90.0 if (lincak_spots.size() <= 3 or float(lincak_spots[3]["side"]) > 0.0) else 90.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle", "Sitting_Talking"]), "talk": "Sitting_Talking", "prompt": "Tanya Mbah Karto (Lincak Teras)", "act": "kalirejo_quest_lincak"},
		{"name": "NPC_LincakSit3", "glb": "res://assets/models/npcs/npc_bu_minah_lincak.glb", "x": float(lincak_spots[6]["x"]) - float(lincak_spots[6]["side"]) * 0.12 if lincak_spots.size() > 6 else TerrainBuilder.kalirejo_gang_x(119.0) - 3.85, "z": float(lincak_spots[6]["z"]) if lincak_spots.size() > 6 else 119.0, "y_off": 0.02, "yaw": -90.0 if (lincak_spots.size() > 6 and float(lincak_spots[6]["side"]) > 0.0) else 90.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle", "Sitting_Talking"]), "talk": "Sitting_Talking", "prompt": "Sapa Bu Minah (Lincak Dekat Sawah)", "act": "npc_talk_bu_minah"},
		# D) Petani di Sawah & Saung Sawah (3 petani!)
		{"name": "NPC_PetaniSaung1", "glb": "res://assets/models/npcs/npc_pak_tarno_saung.glb", "x": gx_end + 7.9, "z": 141.6, "y_off": 0.56, "yaw": 25.0, "anim": "Sitting_Idle", "pool": PackedStringArray(["Sitting_Idle", "Sitting_Talking"]), "talk": "Sitting_Talking", "prompt": "Sapa Pak Tarno (Petani Saung Sawah)", "act": "npc_talk_pak_tarno"},
		{"name": "NPC_PetaniSaung2", "glb": "res://assets/models/npcs/npc_kang_ujang_saung.glb", "x": gx_end + 9.1, "z": 141.8, "y_off": 0.56, "yaw": -45.0, "anim": "Idle_Talking", "pool": PackedStringArray(["Idle_Talking", "Idle_FoldArms", "Yes"]), "talk": "Idle_Talking", "prompt": "Sapa Kang Ujang (Petani Saung)", "act": "npc_talk_kang_ujang"},
		{"name": "NPC_PetaniPematang", "glb": "res://assets/models/npcs/npc_mas_pardi_sawah.glb", "x": gx_end + sin((148.5 - 140.0) * 0.085) * 1.45 + 1.05, "z": 148.5, "y_off": 0.35, "yaw": -55.0, "anim": "Interact", "pool": PackedStringArray(["Interact", "Idle", "Idle_FoldArms"]), "talk": "Idle_Talking", "prompt": "Temui Mas Pardi (Petani Pompa Air)", "act": "kalirejo_quest_sawah"},
	]
	for cd: Dictionary in crowd_defs:
		if active_wp == int(GameManager.WorldPhase.UNEASY) and not uneasy_keep.has(str(cd["name"])):
			continue
		var cx: float = float(cd["x"])
		var cz: float = float(cd["z"])
		var cy: float = TerrainBuilder.height_at(cx, cz, false) + float(cd["y_off"])
		var nd: Dictionary = ChapterHelpers.spawn_npc(
			hq_root, str(cd["name"]), str(cd["glb"]),
			Vector3(cx, cy, cz), float(cd["yaw"]), str(cd["anim"]),
			str(cd["prompt"]), str(cd["act"]), 1.0, ""
		)
		ChapterHelpers.configure_dynamic_npc(nd, cd["pool"] as PackedStringArray, str(cd["talk"]))
		if str(cd["name"]) == "NPC_PetaniPematang":
			sub_npcs["pardi"] = nd
		var inter_c: Interactable = nd.get("interact", null) as Interactable
		if inter_c != null:
			inter_c.one_shot = false


static func _pick_clear_gap_z(door_zs: Array[float], target_z: float) -> float:
	if door_zs.size() < 2:
		return target_z
	var best_z: float = (door_zs[0] + door_zs[1]) * 0.5
	var best_dist: float = absf(best_z - target_z)
	for i: int in range(door_zs.size() - 1):
		var mid_z: float = (door_zs[i] + door_zs[i + 1]) * 0.5
		var d: float = absf(mid_z - target_z)
		if d < best_dist:
			best_dist = d
			best_z = mid_z
	return best_z


static func _build_kalirejo_communal_well(parent: Node3D, pos: Vector3, dark_wood_mat: StandardMaterial3D, roof_mat: StandardMaterial3D) -> void:
	var well_root: Node3D = Node3D.new()
	well_root.name = "KalirejoCommunalWell"
	well_root.position = pos
	parent.add_child(well_root)

	var stone_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/stone_well_mossy.png"):
		stone_mat.albedo_texture = ResourceLoader.load("res://assets/textures/stone_well_mossy.png") as Texture2D
		stone_mat.albedo_color = Color(0.92, 0.92, 0.89)
		stone_mat.uv1_triplanar = true
		stone_mat.uv1_scale = Vector3(0.95, 0.95, 0.95)
	else:
		stone_mat.albedo_color = Color(0.45, 0.46, 0.43)
	stone_mat.roughness = 0.92

	var well_wood_mat: StandardMaterial3D = dark_wood_mat
	if ResourceLoader.exists("res://assets/textures/wood_furniture_jati.png"):
		well_wood_mat = StandardMaterial3D.new()
		well_wood_mat.albedo_texture = ResourceLoader.load("res://assets/textures/wood_furniture_jati.png") as Texture2D
		well_wood_mat.albedo_color = Color(0.76, 0.66, 0.56)
		well_wood_mat.uv1_triplanar = true
		well_wood_mat.roughness = 0.82

	var water_mat: StandardMaterial3D = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.05, 0.12, 0.14)
	water_mat.roughness = 0.36
	water_mat.metallic = 0.0
	water_mat.specular = 0.25

	var rope_mat: StandardMaterial3D = StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.56, 0.46, 0.30)
	rope_mat.roughness = 0.94

	# Lantai batu melingkar di sekitar sumur
	var pad_mi: MeshInstance3D = MeshInstance3D.new()
	pad_mi.name = "KalirejoWellPad"
	var pad_cyl: CylinderMesh = CylinderMesh.new()
	pad_cyl.top_radius = 1.48
	pad_cyl.bottom_radius = 1.56
	pad_cyl.height = 0.14
	pad_cyl.radial_segments = 16
	pad_mi.mesh = pad_cyl
	pad_mi.material_override = stone_mat
	pad_mi.position = Vector3(0.0, 0.07, 0.0)
	well_root.add_child(pad_mi)

	# Dinding sumur silinder batu kali berlumut + kolider
	var rim_mi: MeshInstance3D = MeshInstance3D.new()
	rim_mi.name = "KalirejoWellBase"
	var rim_cyl: CylinderMesh = CylinderMesh.new()
	rim_cyl.top_radius = 0.84
	rim_cyl.bottom_radius = 0.88
	rim_cyl.height = 0.88
	rim_cyl.radial_segments = 16
	rim_mi.mesh = rim_cyl
	rim_mi.material_override = stone_mat
	rim_mi.position = Vector3(0.0, 0.50, 0.0)
	well_root.add_child(rim_mi)
	WorldBuilder._spawn_invisible_collider(well_root, "KalirejoWellCol", Vector3(0.0, 0.50, 0.0), Vector3(1.68, 0.96, 1.68))

	# Permukaan air gelap di bagian dalam bibir sumur
	var wat_mi: MeshInstance3D = MeshInstance3D.new()
	wat_mi.name = "KalirejoWellWater"
	var wat_cyl: CylinderMesh = CylinderMesh.new()
	wat_cyl.top_radius = 0.64
	wat_cyl.bottom_radius = 0.64
	wat_cyl.height = 0.06
	wat_cyl.radial_segments = 14
	wat_mi.mesh = wat_cyl
	wat_mi.material_override = water_mat
	wat_mi.position = Vector3(0.0, 0.92, 0.0)
	well_root.add_child(wat_mi)

	# Tiang kayu jati, kerekan timba, tali & ember, serta atap miring
	WorldBuilder._spawn_box(well_root, "KalirejoWellPostL", Vector3(-0.84, 1.38, 0.0), Vector3(0.13, 2.48, 0.13), well_wood_mat, true)
	WorldBuilder._spawn_box(well_root, "KalirejoWellPostR", Vector3(0.84, 1.38, 0.0), Vector3(0.13, 2.48, 0.13), well_wood_mat, true)
	WorldBuilder._spawn_box(well_root, "KalirejoWellBeam", Vector3(0.0, 2.54, 0.0), Vector3(1.94, 0.14, 0.14), well_wood_mat, false)

	var roller_mi: MeshInstance3D = MeshInstance3D.new()
	roller_mi.name = "KalirejoWellRoller"
	var roll_cyl: CylinderMesh = CylinderMesh.new()
	roll_cyl.top_radius = 0.09
	roll_cyl.bottom_radius = 0.09
	roll_cyl.height = 1.56
	roll_cyl.radial_segments = 10
	roller_mi.mesh = roll_cyl
	roller_mi.material_override = well_wood_mat
	roller_mi.position = Vector3(0.0, 1.98, 0.0)
	roller_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	well_root.add_child(roller_mi)

	var rope_mi: MeshInstance3D = MeshInstance3D.new()
	rope_mi.name = "KalirejoWellRope"
	var rope_cyl: CylinderMesh = CylinderMesh.new()
	rope_cyl.top_radius = 0.022
	rope_cyl.bottom_radius = 0.022
	rope_cyl.height = 1.05
	rope_cyl.radial_segments = 8
	rope_mi.mesh = rope_cyl
	rope_mi.material_override = rope_mat
	rope_mi.position = Vector3(0.0, 1.46, 0.0)
	well_root.add_child(rope_mi)

	# Ember timba di bibir sumur
	var bkt_mi: MeshInstance3D = MeshInstance3D.new()
	bkt_mi.name = "KalirejoWellBucket"
	var bkt_cyl: CylinderMesh = CylinderMesh.new()
	bkt_cyl.top_radius = 0.17
	bkt_cyl.bottom_radius = 0.13
	bkt_cyl.height = 0.28
	bkt_cyl.radial_segments = 10
	bkt_mi.mesh = bkt_cyl
	bkt_mi.material_override = well_wood_mat
	bkt_mi.position = Vector3(0.42, 1.08, 0.36)
	well_root.add_child(bkt_mi)

	# Atap pelana sederhana
	var roof_l: MeshInstance3D = WorldBuilder._spawn_box(well_root, "KalirejoWellRoofL", Vector3(0.0, 2.74, -0.46), Vector3(2.22, 0.09, 1.08), roof_mat, false)
	roof_l.rotation_degrees = Vector3(-24.0, 0.0, 0.0)
	var roof_r: MeshInstance3D = WorldBuilder._spawn_box(well_root, "KalirejoWellRoofR", Vector3(0.0, 2.74, 0.46), Vector3(2.22, 0.09, 1.08), roof_mat, false)
	roof_r.rotation_degrees = Vector3(24.0, 0.0, 0.0)


static func _build_kalirejo_back_footpaths(hq_root: Node3D) -> void:
	var fp_root: Node3D = Node3D.new()
	fp_root.name = "KalirejoBackFootpaths"
	hq_root.add_child(fp_root)

	var path_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/dirt_path_detail.png"):
		path_mat.albedo_texture = ResourceLoader.load("res://assets/textures/dirt_path_detail.png") as Texture2D
		path_mat.albedo_color = Color(0.84, 0.78, 0.70)
		path_mat.uv1_triplanar = true
		path_mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
	else:
		path_mat.albedo_color = Color(0.44, 0.36, 0.27)
	path_mat.roughness = 0.94

	var step_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/stone_well_mossy.png"):
		step_mat.albedo_texture = ResourceLoader.load("res://assets/textures/stone_well_mossy.png") as Texture2D
		step_mat.albedo_color = Color(0.88, 0.88, 0.85)
		step_mat.uv1_triplanar = true
		step_mat.uv1_scale = Vector3(1.1, 1.1, 1.1)
	else:
		step_mat.albedo_color = Color(0.48, 0.49, 0.47)
	step_mat.roughness = 0.90

	# 1. Jalan setapak belakang deretan ruko & warung jalan utama (z = 47.2, menghubungkan sisi barat & timur ke gang utama)
	var bx: float = -28.0
	var seg_idx: int = 0
	while bx <= 28.0:
		var by: float = TerrainBuilder.height_at(bx, 47.2, false)
		var seg_mi: MeshInstance3D = WorldBuilder._spawn_box(fp_root, "BackRowPath_%d" % seg_idx, Vector3(bx, by + 0.03, 47.2), Vector3(2.85, 0.07, 1.75), path_mat, false)
		seg_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		seg_mi.visibility_range_end = 75.0
		if seg_idx % 2 == 0:
			var st_mi: MeshInstance3D = WorldBuilder._spawn_box(fp_root, "BackRowStep_%d" % seg_idx, Vector3(bx, by + 0.055, 47.2 + (0.18 if seg_idx % 4 == 0 else -0.18)), Vector3(0.65, 0.06, 0.48), step_mat, false)
			st_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			st_mi.visibility_range_end = 52.0
		bx += 2.6
		seg_idx += 1

	# 2. Dua cabang jalan setapak dari gang utama menuju rumah pekarangan belakang sisi barat (z = 62.0 & z = 78.5)
	var branch_specs: Array[Dictionary] = [
		{"z": 62.0, "end_x": -14.8},
		{"z": 78.5, "end_x": -13.6},
	]
	for bi: int in range(branch_specs.size()):
		var bz: float = float(branch_specs[bi]["z"])
		var start_x: float = TerrainBuilder.kalirejo_gang_x(bz) - 1.5
		var end_x: float = float(branch_specs[bi]["end_x"])
		var cur_x: float = start_x
		var step_n: int = 0
		while cur_x >= end_x:
			var sway_z: float = bz + sin(float(step_n) * 0.65) * 0.32
			var py: float = TerrainBuilder.height_at(cur_x, sway_z, false)
			var p_mi: MeshInstance3D = WorldBuilder._spawn_box(fp_root, "WestBackPath_%d_%d" % [bi, step_n], Vector3(cur_x, py + 0.03, sway_z), Vector3(2.25, 0.07, 1.55), path_mat, false)
			p_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p_mi.visibility_range_end = 42.0
			if step_n % 2 == 1:
				var s_mi: MeshInstance3D = WorldBuilder._spawn_box(fp_root, "WestBackStep_%d_%d" % [bi, step_n], Vector3(cur_x, py + 0.055, sway_z), Vector3(0.55, 0.06, 0.44), step_mat, false)
				s_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				s_mi.visibility_range_end = 26.0
			cur_x -= 1.95
			step_n += 1


static func _spawn_kalirejo_house_random_loot(hq_root: Node3D, house_records: Array[Dictionary]) -> void:
	if house_records.is_empty():
		return
	var loot_root: Node3D = Node3D.new()
	loot_root.name = "KalirejoHouseRandomLoot"
	hq_root.add_child(loot_root)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()

	var pouch_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/batik_fabric_bed.png"):
		pouch_mat.albedo_texture = ResourceLoader.load("res://assets/textures/batik_fabric_bed.png") as Texture2D
		pouch_mat.albedo_color = Color(0.95, 0.90, 0.82)
		pouch_mat.uv1_triplanar = true
	else:
		pouch_mat.albedo_color = Color(0.55, 0.34, 0.18)
	pouch_mat.roughness = 0.85

	var box_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/wood_furniture_jati.png"):
		box_mat.albedo_texture = ResourceLoader.load("res://assets/textures/wood_furniture_jati.png") as Texture2D
		box_mat.albedo_color = Color(0.88, 0.82, 0.72)
		box_mat.uv1_triplanar = true
	else:
		box_mat.albedo_color = Color(0.42, 0.28, 0.16)
	box_mat.roughness = 0.78

	var med_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/kitchen_ceramic_tile.png"):
		med_mat.albedo_texture = ResourceLoader.load("res://assets/textures/kitchen_ceramic_tile.png") as Texture2D
		med_mat.albedo_color = Color(0.94, 0.90, 0.88)
		med_mat.uv1_triplanar = true
	else:
		med_mat.albedo_color = Color(0.86, 0.84, 0.82)
	med_mat.roughness = 0.62

	var survival_pool: Array[Array] = [
		["herb", "Ambil Jamu Herbal Kering"],
		["bamboo_water", "Ambil Air Minum Kendi"],
		["honey", "Ambil Botol Madu Hutan"],
		["mushroom", "Ambil Jamur Kering Dapur"],
	]
	var custom_pool: Array[Array] = [
		["kalirejo_house_loot_rupiah", "Ambil Uang Receh Sisa Belanja", pouch_mat, Vector3(0.24, 0.10, 0.18)],
		["kalirejo_house_loot_bandage", "Ambil Perban & Minyak Gosok", med_mat, Vector3(0.28, 0.16, 0.20)],
		["kalirejo_house_loot_battery", "Ambil Baterai Senter Cadangan", box_mat, Vector3(0.22, 0.14, 0.16)],
	]

	for hi: int in range(house_records.size()):
		# ~65% rumah warga berisi 1-2 loot acak di dalam ruang tamu/dapur
		if rng.randf() > 0.68:
			continue
		var hr: Dictionary = house_records[hi]
		var hx: float = float(hr["x"])
		var hy: float = float(hr["y"])
		var hz: float = float(hr["z"])
		var hw: float = float(hr["w"])
		var hd: float = float(hr["d"])
		var yaw_rad: float = deg_to_rad(float(hr["yaw"]))
		var h_basis: Basis = Basis(Vector3.UP, yaw_rad)

		var loot_count: int = 2 if rng.randf() < 0.35 else 1
		for li: int in range(loot_count):
			var local_x: float = rng.randf_range(-hw * 0.26, hw * 0.26)
			var local_z: float = rng.randf_range(-hd * 0.22, hd * 0.18)
			var world_pos: Vector3 = Vector3(hx, hy + 0.34, hz) + (h_basis * Vector3(local_x, 0.0, local_z))
			if rng.randf() < 0.55:
				var sp: Array = survival_pool[rng.randi_range(0, survival_pool.size() - 1)]
				ChapterHelpers.spawn_survival_pickup(
					loot_root, "HouseLootSurv_%d_%d" % [hi, li], world_pos,
					str(sp[0]), str(sp[1]), rng.randf_range(-PI, PI)
				)
			else:
				var cp: Array = custom_pool[rng.randi_range(0, custom_pool.size() - 1)]
				var loot_size: Vector3 = cp[3] as Vector3
				var loot_it: Interactable = ChapterHelpers.spawn_interactable(
					loot_root, "HouseLootCustom_%d_%d" % [hi, li], str(cp[1]), str(cp[0]),
					world_pos + Vector3(0.0, loot_size.y * 0.5, 0.0), loot_size + Vector3(0.18, 0.16, 0.18),
					null, true, true
				)
				WorldBuilder._spawn_box(loot_it, "LootMesh", Vector3.ZERO, loot_size, cp[2] as StandardMaterial3D, false)
