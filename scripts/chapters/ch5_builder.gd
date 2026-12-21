class_name Ch5Builder
extends RefCounted

# Builder lengkap Chapter 5 — Pos Induk Kehutanan & Gudang Arsip Lama (~140x140 m)
# - Gedung indoor tua era 80-an: Lobi & Meja Piket, Ruang Radio Pusat (Pak Hendra),
#   Ruang Rapat Lama (kunci arsip), Ruang Arsip Terkunci (Berkas 1966), Gudang Peralatan (baterai & P3K)
# - Seluruh 6 pintu ruangan menggunakan DoorInteractable dengan bukaan bersih 1.56 m
# - Hemat performa GLES3: tepat 3 OmniLight3D indoor (padam saat Blackout) + MultiMesh pagar parkir


static func build(world_root: Node3D) -> void:
	var hq_root: Node3D = Node3D.new()
	hq_root.name = "Ch5HQRoot"
	world_root.add_child(hq_root)

	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var fy: float = base_y + 0.32
	var refs: Dictionary = {
		"hq_lights": [],
	}

	# Material terkalibrasi Chapter 5 — tekstur Gemini 512x512 (albedo 0.84–0.94 agar detail hidup di cahaya malam/senter!)
	var office_wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_office_plaster_80s.jpg",
		"res://assets/textures/ch5_office_wall.png",
		Color(0.92, 0.90, 0.86), 0.88, 0.0, Vector3(0.45, 0.45, 1.0), true
	)
	var tile_floor_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_ceramic_tile_80s.jpg",
		"res://assets/textures/ch5_tile_floor.png",
		Color(0.90, 0.90, 0.86), 0.72, 0.04, Vector3(0.55, 0.55, 1.0), true
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/wood_teak.png",
		"res://assets/textures/furniture_table_wood.png",
		Color(0.88, 0.80, 0.72), 0.76, 0.0, Vector3(1.8, 1.8, 1.0), true,
		"res://assets/textures/wood_teak_normal.png",
		"res://assets/textures/furniture_table_wood_normal.png"
	)
	var door_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_door_wood.png",
		"res://assets/textures/village_door_wood.png",
		Color(0.84, 0.74, 0.64), 0.80, 0.0, Vector3.ONE
	)
	var metal_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_metal_cabinet.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.88, 0.90, 0.86), 0.66, 0.42, Vector3(1.2, 1.2, 1.0), true,
		"",
		"res://assets/textures/rusted_metal_normal.png"
	)
	var jeep_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_service_jeep_paint.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.90, 0.92, 0.88), 0.58, 0.30, Vector3(1.2, 1.2, 1.0), true
	)
	var asphalt_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/asphalt_road.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.82, 0.82, 0.80), 0.90, 0.0, Vector3(0.35, 0.35, 1.0), true,
		"res://assets/textures/asphalt_road_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.68, 0.70, 0.64), 0.94, 0.0, Vector3(2.0, 2.0, 1.0), true
	)
	var dark_trim_mat: StandardMaterial3D = StandardMaterial3D.new()
	dark_trim_mat.albedo_color = Color(0.18, 0.21, 0.19)
	dark_trim_mat.roughness = 0.78
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.18, 0.26, 0.28)
	glass_mat.roughness = 0.16
	glass_mat.metallic = 0.45
	var paper_mat: StandardMaterial3D = StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.88, 0.84, 0.72)
	paper_mat.roughness = 0.90
	var key_mat: StandardMaterial3D = StandardMaterial3D.new()
	key_mat.albedo_color = Color(0.95, 0.78, 0.26)
	key_mat.metallic = 0.75
	key_mat.roughness = 0.28
	var doc_mat: StandardMaterial3D = StandardMaterial3D.new()
	doc_mat.albedo_color = Color(0.86, 0.78, 0.60)
	doc_mat.roughness = 0.90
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
	WorldBuilder._spawn_walkable_ramp(bldg, "SouthEntranceRamp", Vector3(0.0, -0.04, 14.2), Vector3(0.0, 0.33, 12.1), 3.4)
	WorldBuilder._spawn_walkable_ramp(bldg, "NorthExitRamp", Vector3(0.0, -0.04, -14.2), Vector3(0.0, 0.33, -12.1), 3.4)

	var h_wall: float = 3.42
	var wy: float = 0.32 + h_wall * 0.5

	# Dinding Selatan (z = +12.0) — bukaan pintu utama bersih x ∈ [-0.78..+0.78] (1.56 m)
	ChapterHelpers.spawn_wall(bldg, "WallSouthL", Vector3(-6.39, wy, 12.0), 11.22, h_wall, 0.28, 0.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "WallSouthR", Vector3(6.39, wy, 12.0), 11.22, h_wall, 0.28, 0.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "WallSouthHdr", Vector3(0.0, 0.32 + 2.86, 12.0), 1.56, 1.12, 0.28, 0.0, office_wall_mat, true)

	# Dinding Utara (z = -12.0) — bukaan pintu parkir bersih x ∈ [-0.78..+0.78] (1.56 m)
	ChapterHelpers.spawn_wall(bldg, "WallNorthL", Vector3(-6.39, wy, -12.0), 11.22, h_wall, 0.28, 0.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "WallNorthR", Vector3(6.39, wy, -12.0), 11.22, h_wall, 0.28, 0.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "WallNorthHdr", Vector3(0.0, 0.32 + 2.86, -12.0), 1.56, 1.12, 0.28, 0.0, office_wall_mat, true)

	# Dinding Luar Barat & Timur (padat)
	ChapterHelpers.spawn_wall(bldg, "WallWest", Vector3(-12.0, wy, 0.0), 24.0, h_wall, 0.28, 90.0, office_wall_mat, true)
	ChapterHelpers.spawn_wall(bldg, "WallEast", Vector3(12.0, wy, 0.0), 24.0, h_wall, 0.28, 90.0, office_wall_mat, true)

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
	ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5MainEntranceDoor", "Pintu Utama Pos Induk",
		Vector3(-0.72, 0.32, 12.0), 1.44, 2.28, 0.0, -95.0, door_mat, wood_mat
	)
	ChapterHelpers.spawn_hinged_door(
		bldg, "Ch5NorthExitDoor", "Pintu Parkir Utara",
		Vector3(-0.72, 0.32, -12.0), 1.44, 2.28, 0.0, 95.0, door_mat, wood_mat
	)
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
	archive_door.required_unlock_action = "ch5_archive_key"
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
		ChapterHelpers.spawn_glb(bldg, "WinSouth_%d" % int(wx_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(wx_p, 2.02, 12.14), Vector3.ZERO, Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "WinNorth_%d" % int(wx_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(wx_p, 2.02, -12.14), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	for wz_p: float in [-6.5, 6.0]:
		ChapterHelpers.spawn_glb(bldg, "WinWest_%d" % int(wz_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(-12.14, 2.02, wz_p), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "WinEast_%d" % int(wz_p * 10), "res://assets/models/ch5/ch5_window_grate.glb", Vector3(12.14, 2.02, wz_p), Vector3(0.0, 90.0, 0.0), Vector3.ONE, furn_overrides)
	for px_c: float in [-12.0, -6.0, 6.0, 12.0]:
		ChapterHelpers.spawn_box(bldg, "PilasterS_%d" % int(px_c), Vector3(px_c, wy, 12.10), Vector3(0.38, h_wall, 0.14), dark_trim_mat, false)
		ChapterHelpers.spawn_box(bldg, "PilasterN_%d" % int(px_c), Vector3(px_c, wy, -12.10), Vector3(0.38, h_wall, 0.14), dark_trim_mat, false)
	for lp_v: Vector3 in [Vector3(0.0, 3.55, 7.5), Vector3(0.0, 3.55, -3.5), Vector3(-7.5, 3.55, 6.0), Vector3(7.6, 3.55, 5.4), Vector3(-7.5, 3.55, -6.0)]:
		ChapterHelpers.spawn_glb(bldg, "NeonFix_%d_%d" % [int(lp_v.x), int(lp_v.z)], "res://assets/models/ch5/ch5_neon_fixture.glb", lp_v, Vector3.ZERO, Vector3.ONE, furn_overrides)

	# A. Lobi & Meja Piket (Blender ch5_reception_desk.glb + kursi + papan peta)
	ChapterHelpers.spawn_glb(bldg, "LobbyDutyDeskModel", "res://assets/models/ch5/ch5_reception_desk.glb", Vector3(-1.55, 0.32, 8.6), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "LobbyDutyDeskCol", Vector3(-1.55, 0.72, 8.6), Vector3(1.85, 0.85, 0.85))
	ChapterHelpers.spawn_glb(bldg, "LobbyChairModel", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-1.55, 0.32, 7.75), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	ChapterHelpers.spawn_glb(bldg, "LobbyMapBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(2.82, 2.05, 8.8), Vector3(0.0, -90.0, 0.0), Vector3.ONE, furn_overrides)

	# B. Ruang Radio Pusat (Pak Hendra bersembunyi! Blender console & telecom rack)
	ChapterHelpers.spawn_glb(bldg, "RadioConsoleModel", "res://assets/models/ch5/ch5_radio_console.glb", Vector3(-10.2, 0.32, 6.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "RadioConsoleCol", Vector3(-10.2, 0.82, 6.2), Vector3(1.6, 1.0, 4.4))
	ChapterHelpers.spawn_glb(bldg, "RadioRackModel", "res://assets/models/ch5/ch5_radio_rack.glb", Vector3(-10.8, 0.32, 2.2), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "RadioRackCol", Vector3(-10.8, 1.40, 2.2), Vector3(1.05, 2.2, 1.75))
	ChapterHelpers.spawn_glb(bldg, "RadioMapBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(-7.4, 2.05, 0.18), Vector3.ZERO, Vector3.ONE, furn_overrides)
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

	# C. Ruang Rapat Lama (berisi Kunci Ruang Arsip! Blender table, chairs, wall board)
	ChapterHelpers.spawn_glb(bldg, "MeetingTableModel", "res://assets/models/ch5/ch5_meeting_table.glb", Vector3(7.6, 0.32, 5.4), Vector3.ZERO, Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "MeetingTableCol", Vector3(7.6, 0.72, 5.4), Vector3(4.6, 0.78, 1.8))
	ChapterHelpers.spawn_glb(bldg, "MeetingBoard", "res://assets/models/ch5/ch5_wall_board.glb", Vector3(7.6, 2.05, 0.18), Vector3.ZERO, Vector3.ONE, furn_overrides)
	for ci: int in range(3):
		ChapterHelpers.spawn_glb(bldg, "MeetChairN_%d" % ci, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(6.0 + float(ci) * 1.6, 0.32, 3.8), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
		ChapterHelpers.spawn_glb(bldg, "MeetChairS_%d" % ci, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(6.0 + float(ci) * 1.6, 0.32, 7.0), Vector3.ZERO, Vector3.ONE, furn_overrides)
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
	ChapterHelpers.spawn_interactable(
		bldg, "Ch5Archive1966Obj", "Baca Berkas Asli Perjanjian 1966", "ch5_archive_1966",
		Vector3(-8.2, 1.24, -6.5), Vector3(0.58, 0.18, 0.42), doc_mat, true, false
	)

	# E. Gudang Peralatan (Rak Arsip/Besi + Baterai Senter & Kotak P3K GLB!)
	ChapterHelpers.spawn_glb(bldg, "StorageRackAModel", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(10.2, 0.32, -4.5), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "StorageRackACol", Vector3(10.2, 1.32, -4.5), Vector3(0.75, 2.0, 2.35))
	ChapterHelpers.spawn_glb(bldg, "StorageRackBModel", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(10.2, 0.32, -8.0), Vector3(0.0, 180.0, 0.0), Vector3.ONE, furn_overrides)
	WorldBuilder._spawn_invisible_collider(bldg, "StorageRackBCol", Vector3(10.2, 1.32, -8.0), Vector3(0.75, 2.0, 2.35))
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

	# === 4. TEPAT 3 OMNI LIGHT 3D INDOOR (semua mati saat Event Blackout!) ===
	var hq_lights: Array[OmniLight3D] = []
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5LobbyLight", Vector3(0.0, 3.25, 7.5), Color(0.95, 0.88, 0.72), 1.55, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5CorridorLight", Vector3(0.0, 3.25, -3.5), Color(0.88, 0.94, 0.86), 1.35, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5RadioLight", Vector3(-7.5, 3.25, 6.0), Color(1.0, 0.74, 0.38), 1.50, 15.0))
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
	ChapterHelpers.spawn_interactable(
		gate_n, "Ch5ExitNorthGateObj", "Buka Gerbang Utara Menuju Rawa Paku Bumi (Chapter 6)", "ch5_exit_north_gate",
		Vector3(0.0, 1.4, 0.8), Vector3(3.6, 2.4, 2.4), null, false, false
	)

	# Entitas Penjaga Parkir (muncul saat Event Blackout! Hapus OmniLight3D anaknya agar tetap <= 3 lampu!)
	var entity: Node3D = WorldBuilder._build_cave_guardian(Vector3(0.0, lot_y + 1.15, -28.0))
	entity.name = "Ch5ParkingEntity"
	for extra_l: Node in entity.find_children("*", "OmniLight3D", true, false):
		extra_l.queue_free()
	entity.visible = false
	hq_root.add_child(entity)
	refs["parking_entity"] = entity

	# === 6. SEBERANG SELATAN POS INDUK (z = 26..38): JALAN RAYA, HALTE & WARUNG KALIREJO (PREP CHAPTER 6) ===
	WorldBuilder._build_asphalt_highway_at(hq_root, 24.0, 3.8, 92.0, "Ch5South")
	var ch5_hy: float = TerrainBuilder.height_at(-4.0, 29.4, false)
	ChapterHelpers.spawn_box(hq_root, "Ch5HaltePad", Vector3(-4.0, ch5_hy + 0.08, 29.4), Vector3(4.8, 0.16, 2.4), metal_mat, true)
	ChapterHelpers.spawn_box(hq_root, "Ch5HalteBack", Vector3(-4.0, ch5_hy + 1.32, 30.5), Vector3(4.4, 2.3, 0.12), metal_mat, true)
	ChapterHelpers.spawn_box(hq_root, "Ch5HalteRoof", Vector3(-4.0, ch5_hy + 2.68, 29.4), Vector3(5.0, 0.12, 2.8), metal_mat, false)
	var ch5_wy: float = TerrainBuilder.height_at(0.0, 36.5, false)
	var ch5_warung: Node3D = Node3D.new()
	ch5_warung.name = "Ch5WarungKalirejo"
	ch5_warung.position = Vector3(0.0, ch5_wy, 36.5)
	ch5_warung.rotation_degrees.y = 180.0
	hq_root.add_child(ch5_warung)
	var ch5_wall_w: StandardMaterial3D = WorldBuilder._triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.84, 0.80, 0.74), 0.90, 0.36)
	var ch5_roof_w: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_clay_roof.png", "", Color(0.86, 0.84, 0.80), 0.86, 0.05, Vector3(5.0, 3.5, 1.0))
	var ch5_banner_w: StandardMaterial3D = WorldBuilder._make_mat("res://assets/textures/kalirejo_warung_banner.png", "", Color(0.95, 0.92, 0.86), 0.72, 0.0, Vector3.ONE)
	ChapterHelpers.spawn_box(ch5_warung, "Floor", Vector3(0.0, 0.12, 0.2), Vector3(11.0, 0.24, 7.2), tile_floor_mat, true)
	ChapterHelpers.spawn_box(ch5_warung, "BackWall", Vector3(0.0, 1.8, -3.0), Vector3(10.6, 3.2, 0.22), ch5_wall_w, true)
	ChapterHelpers.spawn_box(ch5_warung, "LeftWall", Vector3(-5.2, 1.8, 0.0), Vector3(0.22, 3.2, 6.2), ch5_wall_w, true)
	ChapterHelpers.spawn_box(ch5_warung, "RightWall", Vector3(5.2, 1.8, 0.0), Vector3(0.22, 3.2, 6.2), ch5_wall_w, true)
	var cw_roof: MeshInstance3D = ChapterHelpers.spawn_box(ch5_warung, "Roof", Vector3(0.0, 3.65, 0.4), Vector3(12.2, 0.22, 8.6), ch5_roof_w, false)
	cw_roof.rotation_degrees.x = 9.0
	WorldBuilder._spawn_textured_quad(ch5_warung, "Banner", Vector3(0.0, 3.15, 3.8), Vector2(8.0, 1.38), 0.0, ch5_banner_w)
	ChapterHelpers.spawn_box(ch5_warung, "Counter", Vector3(0.0, 0.62, -0.6), Vector3(7.4, 1.0, 0.95), wood_mat, true)
	WorldBuilder._spawn_invisible_interactable(
		ch5_warung, "Ch5WarungShopObj", "Beli Supply di Warung Kalirejo (Persiapan Ch.6)", "day4_shop_warung",
		Vector3(0.0, 1.25, 0.3), Vector3(4.6, 2.2, 2.0), false, false
	)

	world_root.set_meta("ch5_refs", refs)
