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

	# Material dengan fallback aman (tanpa membuat aset baru!)
	var office_wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_office_wall.png",
		"res://assets/textures/village_house_wall.png",
		Color(0.74, 0.72, 0.66), 0.92, 0.0, Vector3(2.4, 1.8, 1.0), true
	)
	var tile_floor_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch5_tile_floor.png",
		"res://assets/textures/forest_ground.png",
		Color(0.68, 0.68, 0.64), 0.78, 0.0, Vector3(4.5, 4.5, 1.0), true
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/wood_teak.png",
		"res://assets/textures/wood_teak.png",
		Color(0.56, 0.44, 0.34), 0.88, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/wood_teak_normal.png",
		"res://assets/textures/wood_teak_normal.png"
	)
	var door_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_door_wood.png",
		"res://assets/textures/village_door_wood.png",
		Color(0.52, 0.38, 0.28), 0.86, 0.0, Vector3.ONE
	)
	var metal_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/rusted_metal.png",
		"res://assets/textures/rusted_metal.png",
		Color(0.48, 0.45, 0.42), 0.82, 0.35, Vector3(2.2, 2.0, 1.0), true,
		"res://assets/textures/rusted_metal_normal.png",
		"res://assets/textures/rusted_metal_normal.png"
	)
	var asphalt_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/asphalt_road.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.58, 0.58, 0.56), 0.92, 0.0, Vector3(4.0, 4.0, 1.0), true,
		"res://assets/textures/asphalt_road_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.46, 0.48, 0.42), 0.95, 0.0, Vector3(2.0, 2.0, 1.0), true
	)
	var key_mat: StandardMaterial3D = StandardMaterial3D.new()
	key_mat.albedo_color = Color(0.95, 0.78, 0.26)
	key_mat.metallic = 0.75
	key_mat.roughness = 0.28
	var doc_mat: StandardMaterial3D = StandardMaterial3D.new()
	doc_mat.albedo_color = Color(0.84, 0.76, 0.58)
	doc_mat.roughness = 0.92
	var supply_batt_mat: StandardMaterial3D = StandardMaterial3D.new()
	supply_batt_mat.albedo_color = Color(0.22, 0.52, 0.78)
	supply_batt_mat.roughness = 0.45
	var supply_med_mat: StandardMaterial3D = StandardMaterial3D.new()
	supply_med_mat.albedo_color = Color(0.86, 0.20, 0.18)
	supply_med_mat.roughness = 0.52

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

	# === 3. PERABOTAN & OBJEK TIAP RUANGAN ===
	# A. Lobi & Meja Piket
	ChapterHelpers.spawn_box(bldg, "LobbyDutyDesk", Vector3(-1.55, 0.72, 8.6), Vector3(1.8, 0.80, 0.82), wood_mat, true)
	ChapterHelpers.spawn_info_sign(
		hq_root, "Ch5HQFrontSign",
		Vector3(4.2, base_y, 15.8),
		"POS INDUK KEHUTANAN", "Masuk lobi — temui Pak Hendra di Ruang Radio Pusat (kiri)", wood_mat
	)

	# B. Ruang Radio Pusat (Pak Hendra bersembunyi!)
	ChapterHelpers.spawn_box(bldg, "RadioConsole", Vector3(-10.2, 0.82, 6.2), Vector3(1.6, 1.0, 4.4), metal_mat, true)
	ChapterHelpers.spawn_box(bldg, "RadioRack", Vector3(-10.8, 1.45, 2.2), Vector3(1.1, 2.2, 1.8), metal_mat, true)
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

	# C. Ruang Rapat Lama (berisi Kunci Ruang Arsip!)
	ChapterHelpers.spawn_box(bldg, "MeetingTable", Vector3(7.6, 0.72, 5.4), Vector3(4.6, 0.78, 1.8), wood_mat, true)
	for ci: int in range(3):
		ChapterHelpers.spawn_box(bldg, "MeetChairN_%d" % ci, Vector3(6.0 + float(ci) * 1.6, 0.56, 3.8), Vector3(0.55, 0.52, 0.55), wood_mat, false)
		ChapterHelpers.spawn_box(bldg, "MeetChairS_%d" % ci, Vector3(6.0 + float(ci) * 1.6, 0.56, 7.0), Vector3(0.55, 0.52, 0.55), wood_mat, false)
	ChapterHelpers.spawn_interactable(
		bldg, "Ch5ArchiveKeyObj", "Ambil Kunci Ruang Arsip", "ch5_archive_key",
		Vector3(7.6, 1.24, 5.4), Vector3(0.36, 0.14, 0.24), key_mat, true, true
	)

	# D. Ruang Arsip Terkunci (berisi Berkas Asli Perjanjian 1966!)
	WorldBuilder._try_spawn_glb(bldg, "res://assets/models/archive_bookshelf.glb", Vector3(-11.2, 0.32, -6.5), Vector3.ONE, PI)
	ChapterHelpers.spawn_box(bldg, "ArchiveShelfFallback", Vector3(-11.1, 1.32, -3.2), Vector3(0.7, 2.0, 2.4), wood_mat, true)
	ChapterHelpers.spawn_box(bldg, "ArchiveMainDesk", Vector3(-8.2, 0.72, -6.5), Vector3(1.8, 0.80, 1.0), wood_mat, true)
	ChapterHelpers.spawn_interactable(
		bldg, "Ch5Archive1966Obj", "Baca Berkas Asli Perjanjian 1966", "ch5_archive_1966",
		Vector3(-8.2, 1.24, -6.5), Vector3(0.58, 0.18, 0.42), doc_mat, true, false
	)

	# E. Gudang Peralatan (Baterai Senter & Kotak P3K)
	ChapterHelpers.spawn_box(bldg, "StorageRackA", Vector3(10.2, 1.22, -4.5), Vector3(1.2, 1.8, 2.4), metal_mat, true)
	ChapterHelpers.spawn_box(bldg, "StorageRackB", Vector3(10.2, 1.22, -8.0), Vector3(1.2, 1.8, 2.4), metal_mat, true)
	ChapterHelpers.spawn_interactable(
		bldg, "Ch5BatteryObj", "Ambil Baterai Senter Cadangan", "ch5_pickup_battery",
		Vector3(8.5, 0.95, -4.5), Vector3(0.42, 0.34, 0.42), supply_batt_mat, true, true
	)
	ChapterHelpers.spawn_interactable(
		bldg, "Ch5MedkitObj", "Ambil Kotak P3K", "ch5_pickup_medkit",
		Vector3(8.5, 0.95, -7.8), Vector3(0.52, 0.36, 0.38), supply_med_mat, true, true
	)

	# === 4. TEPAT 3 OMNI LIGHT 3D INDOOR (semua mati saat Event Blackout!) ===
	var hq_lights: Array[OmniLight3D] = []
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5LobbyLight", Vector3(0.0, 3.25, 7.5), Color(0.95, 0.88, 0.72), 1.55, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5CorridorLight", Vector3(0.0, 3.25, -3.5), Color(0.88, 0.94, 0.86), 1.35, 16.0))
	hq_lights.append(ChapterHelpers.spawn_local_light(bldg, "Ch5RadioLight", Vector3(-7.5, 3.25, 6.0), Color(1.0, 0.74, 0.38), 1.50, 15.0))
	refs["hq_lights"] = hq_lights

	# === 5. HALAMAN PARKIR UTARA (z = -12..-46) + MULTIMESH PAGAR + GERBANG CH 6 ===
	var lot_y: float = TerrainBuilder.height_at(0.0, -29.0, false)
	ChapterHelpers.spawn_box(hq_root, "NorthParkingLot", Vector3(0.0, lot_y + 0.04, -29.0), Vector3(46.0, 0.08, 34.0), asphalt_mat, true)

	# 2 rangka mobil dinas tua terbengkalai di halaman parkir
	for c_idx: int in range(2):
		var cx: float = -10.5 if c_idx == 0 else 10.5
		var cz: float = -24.0 if c_idx == 0 else -32.0
		var c_node: Node3D = Node3D.new()
		c_node.name = "ParkedCar_%d" % c_idx
		c_node.position = Vector3(cx, lot_y + 0.08, cz)
		c_node.rotation_degrees.y = 14.0 if c_idx == 0 else -18.0
		hq_root.add_child(c_node)
		ChapterHelpers.spawn_box(c_node, "Body", Vector3(0.0, 0.65, 0.0), Vector3(2.1, 0.82, 4.4), metal_mat, true)
		ChapterHelpers.spawn_box(c_node, "Cabin", Vector3(0.0, 1.35, -0.3), Vector3(1.9, 0.74, 2.5), metal_mat, true)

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

	world_root.set_meta("ch5_refs", refs)
