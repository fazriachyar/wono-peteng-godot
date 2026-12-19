class_name WorldBuilder
extends RefCounted

# Membangun Pos Pengawasan Sektor IV multi-ruangan penuh detail (Beranda, Ruang Jaga, Ruang Arsip,
# Kamar Tidur, Dapur Belakang, Atap Limasan, Pintu Engsel Animasi, Jalan Aspal Berkontur + Tiang Listrik,
# Gerbang Hutan Larangan berpalang kayu) serta Chapter 2 (Hutan Larangan masif berliku tanpa camp awal,
# Gua Petilasan Labirin batu organik, dan Penunggu Gua berjubah gelap bermata merah).


static func build_chapter_1(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	# 1. Jalan Raya Aspal Berkontur (mengikuti tinggi tanah + 0.035m membentang penuh 208m!)
	_build_asphalt_highway(parent)

	# 2. Rumah Dinas Pos Pengawasan Sektor IV (Multi-Ruangan, Triplanar Crisp Textures)
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var wall_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.96, 0.95, 0.92), 0.90, 0.36)
	var wall_inner_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_int.png", Color(0.92, 0.90, 0.85), 0.88, 0.42)
	var wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/wood_teak.png", Color(0.86, 0.78, 0.68), 0.84, 0.52)
	var aged_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wood_beam.png", Color(0.92, 0.88, 0.82), 0.86, 0.45)
	var forest_bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.86, 0.84, 0.80), 0.94, 0.48)
	var door_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_door_wood.png", Color(0.76, 0.62, 0.48), 0.82, 0.55)
	var floor_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/heritage_tile.png", Color(0.90, 0.88, 0.84), 0.76, 0.55)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.96, 0.94, 0.90), 0.86, 0.42)
	var concrete_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.76, 0.76, 0.72), 0.93, 0.48)
	var gate_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/forbidden_gate_wood.png", Color(0.94, 0.91, 0.86), 0.90, 0.48)
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.16, 0.25, 0.29)
	glass_mat.roughness = 0.16
	glass_mat.metallic = 0.32

	# Fondasi batu & lantai ubin teraso (ukuran 9.2m x 10.6m + teras depan)
	_spawn_box(parent, "Foundation", Vector3(0.0, base_y + 0.12, 0.2), Vector3(9.4, 0.32, 11.4), concrete_mat, true)
	_spawn_box(parent, "MainFloor", Vector3(0.0, base_y + 0.29, 0.2), Vector3(9.0, 0.08, 11.0), floor_mat, true)
	# Tangga Beranda Depan & Belakang (visual bertingkat + collider ramp landai agar CharacterBody3D mulus melangkah masuk!)
	_spawn_box(parent, "Stair1", Vector3(0.0, base_y + 0.07, 6.45), Vector3(3.0, 0.14, 0.48), concrete_mat, false)
	_spawn_box(parent, "Stair2", Vector3(0.0, base_y + 0.16, 6.05), Vector3(3.0, 0.18, 0.46), concrete_mat, false)
	_spawn_box(parent, "Stair3", Vector3(0.0, base_y + 0.24, 5.72), Vector3(3.0, 0.18, 0.38), concrete_mat, false)
	_spawn_walkable_ramp(parent, "FrontPorchRamp", Vector3(0.0, base_y - 0.04, 6.90), Vector3(0.0, base_y + 0.33, 5.55), 3.1)
	_spawn_box(parent, "BackStair1", Vector3(0.0, base_y + 0.10, -5.95), Vector3(2.4, 0.20, 0.50), concrete_mat, false)
	_spawn_box(parent, "BackStair2", Vector3(0.0, base_y + 0.22, -5.58), Vector3(2.4, 0.20, 0.42), concrete_mat, false)
	_spawn_walkable_ramp(parent, "BackPorchRamp", Vector3(0.0, base_y - 0.04, -6.55), Vector3(0.0, base_y + 0.33, -5.25), 2.5)

	var fy: float = base_y + 0.33 # Permukaan lantai interior

	# Dinding Luar (tinggi 3.3m)
	# Belakang (z = -5.2) dengan bukaan Pintu Belakang lebar 1.3m di x = 0
	_spawn_box(parent, "WallBackL", Vector3(-2.6, fy + 1.65, -5.2), Vector3(3.8, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackR", Vector3(2.6, fy + 1.65, -5.2), Vector3(3.8, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackTop", Vector3(0.0, fy + 2.85, -5.2), Vector3(1.4, 0.9, 0.24), wall_mat, true)

	# Kiri (x = -4.4) & Kanan (x = +4.4)
	_spawn_box(parent, "WallLeft", Vector3(-4.4, fy + 1.65, -0.7), Vector3(0.24, 3.3, 9.2), wall_mat, true)
	_spawn_box(parent, "WallRight", Vector3(4.4, fy + 1.65, -0.7), Vector3(0.24, 3.3, 9.2), wall_mat, true)

	# Depan (z = +3.8) dengan bukaan Pintu Utama lebar 1.5m di x = 0
	_spawn_box(parent, "WallFrontL", Vector3(-2.6, fy + 1.65, 3.8), Vector3(3.6, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontR", Vector3(2.6, fy + 1.65, 3.8), Vector3(3.6, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontTop", Vector3(0.0, fy + 2.85, 3.8), Vector3(1.6, 0.9, 0.24), wall_mat, true)

	# === SEKAT MULTI-RUANGAN (4 RUANGAN UTAMA!) ===
	# 1) Ruang Arsip Kiri (x = -4.4..-1.6, z = -1.6..+3.8) dengan pintu masuk di z = +0.8
	_spawn_box(parent, "PartArsipFront", Vector3(-1.6, fy + 1.65, 2.65), Vector3(0.20, 3.3, 2.3), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipBack", Vector3(-1.6, fy + 1.65, -0.65), Vector3(0.20, 3.3, 1.7), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipTop", Vector3(-1.6, fy + 2.85, 0.85), Vector3(0.20, 0.9, 1.35), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipSouth", Vector3(-3.0, fy + 1.65, -1.6), Vector3(2.8, 3.3, 0.20), wall_inner_mat, true)

	# 2) Kamar Tidur Kanan (x = +1.6..+4.4, z = -1.6..+3.8) dengan pintu masuk di z = +0.8
	_spawn_box(parent, "PartBedFront", Vector3(1.6, fy + 1.65, 2.65), Vector3(0.20, 3.3, 2.3), wall_inner_mat, true)
	_spawn_box(parent, "PartBedBack", Vector3(1.6, fy + 1.65, -0.65), Vector3(0.20, 3.3, 1.7), wall_inner_mat, true)
	_spawn_box(parent, "PartBedTop", Vector3(1.6, fy + 2.85, 0.85), Vector3(0.20, 0.9, 1.35), wall_inner_mat, true)
	_spawn_box(parent, "PartBedSouth", Vector3(3.0, fy + 1.65, -1.6), Vector3(2.8, 3.3, 0.20), wall_inner_mat, true)

	# 3) Pintu Berengsel Animasi
	_spawn_hinged_door(parent, "MainDoor", "Pintu Utama", Vector3(-0.72, fy, 3.8), 1.44, 2.32, 0.0, -95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BackDoor", "Pintu Belakang", Vector3(-0.64, fy, -5.2), 1.28, 2.30, 0.0, 95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "ArchiveDoor", "Pintu Ruang Arsip", Vector3(-1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, 92.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BedroomDoor", "Pintu Kamar Tidur", Vector3(1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, -92.0, door_mat, wood_mat)

	# 4) Jendela Berbingkai Kayu + Kaca
	_spawn_framed_window(parent, "WinFrontL", Vector3(-2.9, fy + 1.75, 3.96), 1.5, 1.25, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinFrontR", Vector3(2.9, fy + 1.75, 3.96), 1.5, 1.25, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinLeft1", Vector3(-4.56, fy + 1.75, 1.2), 1.6, 1.25, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinRight1", Vector3(4.56, fy + 1.75, 1.2), 1.6, 1.25, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinBackL", Vector3(-2.8, fy + 1.75, -5.36), 1.4, 1.15, 0.0, wood_mat, glass_mat)

	# 5) Beranda Depan
	for px: float in [-4.2, -1.6, 1.6, 4.2]:
		_spawn_box(parent, "PorchCol_%d" % int(px * 10), Vector3(px, fy + 1.65, 5.45), Vector3(0.22, 3.3, 0.22), wood_mat, true)
	_spawn_box(parent, "PorchRailL", Vector3(-2.9, fy + 0.92, 5.45), Vector3(2.6, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchRailR", Vector3(2.9, fy + 0.92, 5.45), Vector3(2.6, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchBeamFront", Vector3(0.0, fy + 3.22, 5.45), Vector3(8.8, 0.26, 0.26), aged_wood_mat, false)

	# 6) Plafon Kayu Interior + Atap Pelana Limasan Bertingkat
	_spawn_box(parent, "Ceiling", Vector3(0.0, fy + 3.36, 0.15), Vector3(9.1, 0.16, 11.1), aged_wood_mat, true)
	_build_pitched_roof(parent, Vector3(0.0, fy + 3.44, 0.15), 10.6, 12.2, 2.35, roof_mat, wood_mat)

	# === MATERIAL KHUSUS PERABOTAN & DAPUR (TEKSTUR GEMINI IMAGE + NORMAL MAP) ===
	var table_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/furniture_table_wood.png", Color(0.96, 0.93, 0.89), 0.72, 0.85)
	var chair_rattan_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/furniture_chair_wood.png", Color(0.96, 0.94, 0.90), 0.78, 1.55)
	var kitchen_tile_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/kitchen_counter_tile.png", Color(0.95, 0.93, 0.89), 0.56, 1.30)
	var kitchen_cab_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/kitchen_cabinet_wood.png", Color(0.94, 0.92, 0.88), 0.84, 0.90)

	# === PERABOTAN & DETAIL SETIAP RUANGAN (TATA LETAK RAPI, JALUR TENGAH 100% TERBUKA!) ===
	# 1) Meja & Kursi Jaga (dengan 4 kaki utuh + tekstur kayu jati & rotan Gemini)
	_spawn_box(parent, "DutyDeskTop", Vector3(-1.08, fy + 0.76, 2.55), Vector3(0.76, 0.07, 1.48), table_wood_mat, true)
	_spawn_box(parent, "DutyDeskApron", Vector3(-1.08, fy + 0.67, 2.55), Vector3(0.68, 0.11, 1.38), table_wood_mat, false)
	for lx: float in [-1.40, -0.76]:
		for lz: float in [1.88, 3.22]:
			_spawn_box(parent, "DutyLeg_%d_%d" % [int(lx * 100), int(lz * 100)], Vector3(lx, fy + 0.38, lz), Vector3(0.065, 0.76, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "DutyChair", Vector3(-0.52, fy, 2.55), -PI * 0.5, chair_rattan_mat, table_wood_mat)
	_spawn_box(parent, "HallNoticeBoard", Vector3(1.46, fy + 1.75, 2.65), Vector3(0.06, 0.95, 1.35), aged_wood_mat, false)

	# 2) Ruang Arsip: Meja Arsip, Kursi Berkaki 4, & Lemari Arsip Rapi Menempel Dinding Kiri (tanpa papan board & tanpa tembus tembok!)
	_spawn_box(parent, "ArchiveDeskTop", Vector3(-3.05, fy + 0.76, 3.05), Vector3(1.55, 0.07, 0.82), table_wood_mat, true)
	_spawn_box(parent, "ArchiveDeskApron", Vector3(-3.05, fy + 0.67, 3.05), Vector3(1.44, 0.11, 0.72), table_wood_mat, false)
	for ax: float in [-3.76, -2.34]:
		for az: float in [2.70, 3.40]:
			_spawn_box(parent, "ArchiveLeg_%d_%d" % [int(ax * 100), int(az * 100)], Vector3(ax, fy + 0.38, az), Vector3(0.065, 0.76, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "ArchiveChair", Vector3(-3.05, fy, 2.38), 0.0, chair_rattan_mat, table_wood_mat)
	# Lemari arsip: dimensi lokal 0.376m (X) x 2.05m (Y) x 1.10m (Z), muka buku di -X -> rot_y = PI menghadap +X ke dalam ruang arsip!
	# WallLeft inner face di x = -4.28; pusat di x = -4.04 -> sisi belakang di -4.228 (aman 5.2cm dari tembok, nol clipping!)
	_try_spawn_glb(parent, "res://assets/models/archive_bookshelf.glb", Vector3(-4.04, fy, -0.75), Vector3.ONE, PI)
	_spawn_invisible_collider(parent, "ArchiveBookshelfCollider", Vector3(-4.04, fy + 1.025, -0.75), Vector3(0.38, 2.05, 1.10))

	# 3) Kamar Tidur Kanan Penuh Detail (Tekstur Gemini: Kasur Kapuk, Selimut Kotak, Bantal & Guling, Lemari Jati, Nakas & Lampu Meja, Tikar Pandan)
	_build_detailed_bedroom(parent, fy, table_wood_mat, kitchen_cab_mat, house_lights)

	# 4) Dapur Belakang Penuh Detail (Keramik Meja, Kompor Gas 2 Tungku Gemini, Tabung Gas, Wastafel, Rak Dinding & Meja Makan)
	_build_detailed_kitchen(parent, fy, kitchen_tile_mat, kitchen_cab_mat, table_wood_mat, chair_rattan_mat)

	# Gubuk / Gudang Samping Kanan
	var shed_y: float = TerrainBuilder.height_at(6.2, -1.8, false)
	var shed_wall_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.62, 0.50, 0.38), 0.90, 0.55)
	var shed_roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/rusted_metal.png", Color(0.84, 0.78, 0.74), 0.82, 0.40)
	_spawn_box(parent, "ShedFloor", Vector3(6.2, shed_y + 0.10, -1.8), Vector3(2.8, 0.20, 3.0), concrete_mat, true)
	_spawn_box(parent, "ShedWallBack", Vector3(6.2, shed_y + 1.22, -3.22), Vector3(2.65, 2.15, 0.16), shed_wall_mat, true)
	_spawn_box(parent, "ShedWallRight", Vector3(7.48, shed_y + 1.22, -1.8), Vector3(0.16, 2.15, 2.85), shed_wall_mat, true)
	_spawn_box(parent, "ShedWallLeft", Vector3(4.92, shed_y + 1.22, -2.45), Vector3(0.16, 2.15, 1.55), shed_wall_mat, true)
	_spawn_box(parent, "ShedHeaderFront", Vector3(6.2, shed_y + 2.18, -0.38), Vector3(2.65, 0.24, 0.16), wood_mat, false)
	for sx: float in [4.95, 7.45]:
		for sz: float in [-3.20, -0.40]:
			_spawn_box(parent, "ShedPost_%d_%d" % [int(sx * 10), int(sz * 10)], Vector3(sx, shed_y + 1.24, sz), Vector3(0.18, 2.28, 0.18), wood_mat, true)
	var shed_roof: MeshInstance3D = _spawn_box(parent, "ShedRoof", Vector3(6.2, shed_y + 2.48, -1.8), Vector3(3.15, 0.12, 3.35), shed_roof_mat, false)
	shed_roof.rotation_degrees.z = -10.0

	# Lampu Pos
	house_lights.append(_spawn_local_light(parent, "PorchLight", Vector3(0.0, fy + 2.95, 4.75), Color(1.0, 0.72, 0.36), 2.5, 16.0))
	house_lights.append(_spawn_local_light(parent, "HallLight", Vector3(0.0, fy + 2.95, 0.6), Color(1.0, 0.84, 0.58), 1.4, 12.0))
	house_lights.append(_spawn_local_light(parent, "ArchiveLight", Vector3(-3.0, fy + 2.85, 1.0), Color(0.96, 0.78, 0.48), 1.0, 9.0))
	house_lights.append(_spawn_local_light(parent, "KitchenLight", Vector3(0.0, fy + 2.85, -3.4), Color(0.92, 0.82, 0.62), 1.0, 10.0))

	# === OBJEK INTERAKSI CERITA CHAPTER 1 ===
	_spawn_interactable(
		parent, "LogbookObj", "Periksa Buku Log Pak Darma", "read_logbook",
		Vector3(-3.05, fy + 0.90, 3.05), Vector3(0.55, 0.22, 0.42),
		Color(0.65, 0.48, 0.26), "res://assets/models/darma_logbook.glb", false, false
	)
	_spawn_interactable(
		parent, "RadioObj", "Gunakan Radio HT", "use_radio",
		Vector3(-1.08, fy + 0.96, 2.45), Vector3(0.42, 0.45, 0.32),
		Color(0.22, 0.26, 0.24), "res://assets/models/radio_ht.glb", false, false
	)
	_spawn_interactable(
		parent, "FuelObj", "Ambil Jeriken Bahan Bakar", "pickup_fuel",
		Vector3(6.2, shed_y + 0.48, -1.8), Vector3(0.48, 0.64, 0.36),
		Color(0.78, 0.18, 0.14), "", true, true
	)
	var gen_y: float = TerrainBuilder.height_at(0.0, -7.8, false)
	var genset_node: Interactable = _spawn_interactable(
		parent, "GensetObj", "Nyalakan Genset Pos", "start_genset",
		Vector3(0.0, gen_y + 0.47, -7.8), Vector3(1.35, 1.05, 0.95),
		Color(0.55, 0.22, 0.16), "res://assets/models/genset.glb", false, false
	)
	genset_node.rotation_degrees.y = 180.0
	var sab_node: Node = genset_node.find_child("SabotageDetails", true, false)
	if sab_node is Node3D:
		(sab_node as Node3D).visible = QuestManager.is_genset_sabotaged()
	result["genset_obj"] = genset_node

	# Encounter awal Pak Hendra di depan Pos Polhut (menunggu Bima setelah turun dari bus)
	var hendra_ch1_pos: Vector3 = Vector3(1.55, TerrainBuilder.height_at(1.55, 7.6, false), 7.6)
	var ch1_hendra: Dictionary = _spawn_animated_npc(
		parent, "NPC_PakHendra_Ch1", "res://assets/models/npcs/npc_pak_hendra.glb",
		hendra_ch1_pos, -14.0, "idle",
		"Bicara dengan Pak Hendra (Briefing Pos)", "ch1_talk_hendra", 1.0, "pak_hendra_ch1"
	)
	var ch1_h_node: Node3D = ch1_hendra.get("node", null) as Node3D
	var ch1_h_int: Interactable = ch1_hendra.get("interact", null) as Interactable
	var show_h: bool = (GameManager.current_day == 1 and not QuestManager.ch1_hendra_briefed)
	if ch1_h_node != null:
		ch1_h_node.visible = show_h
	if ch1_h_int != null:
		ch1_h_int.collision_layer = 4 if show_h else 0
	result["ch1_hendra"] = ch1_hendra

	# Kursi teras depan & 2 titik interaksi aktif "Beristirahat / Menunggu / Berjaga" (progres waktu realistis)
	_spawn_wooden_chair(parent, "PorchWaitChair", Vector3(-2.60, fy, 4.72), 0.25, chair_rattan_mat, table_wood_mat)
	_spawn_invisible_interactable(
		parent, "WaitPorchObj", "Berjaga / Menunggu di Kursi Teras", "wait_time",
		Vector3(-2.60, fy + 0.65, 4.72), Vector3(1.15, 1.10, 1.15), false, false
	)
	_spawn_invisible_interactable(
		parent, "WaitDeskObj", "Beristirahat / Menunggu di Meja Pos", "wait_time",
		Vector3(-0.52, fy + 0.72, 2.55), Vector3(1.05, 1.05, 1.05), false, false
	)
	var sup_y: float = TerrainBuilder.height_at(4.4, 47.4, false)
	_spawn_cardboard_parcel(
		parent, "RoadSupplyObj", "Ambil Kardus Paket Suplai (Parang & Baterai)", "pickup_road_supply",
		Vector3(4.4, sup_y, 47.4)
	)
	_spawn_local_light(parent, "SupplyBeacon", Vector3(4.4, sup_y + 1.35, 47.4), Color(1.0, 0.68, 0.24), 1.6, 10.0)

	# Interaksi Ranjang Kamar Tidur (Tidur ganti hari) & Sobekan Kertas di atas Nakas Kamar (Hari 3)
	_spawn_invisible_interactable(
		parent, "BedSleepObj", "Tidur / Istirahat di Ranjang", "sleep_bed",
		Vector3(3.45, fy + 0.72, -0.25), Vector3(1.5, 0.9, 2.1), false, false
	)
	_spawn_invisible_interactable(
		parent, "TornPagesObj", "Periksa Sobekan Kertas di Atas Nakas", "read_torn_pages",
		Vector3(3.66, fy + 0.80, 2.90), Vector3(1.05, 0.95, 1.05), false, false
	)

	# Blokade jalan aspal keluar (KHUSUS HARI 3 — tersembunyi di Hari 1 & 2 agar bus tidak menembus pohon tumbang!)
	var day3_road_group: Node3D = Node3D.new()
	day3_road_group.name = "Day3RoadBlock"
	day3_road_group.visible = (GameManager.current_day >= 3)
	parent.add_child(day3_road_group)
	result["day3_road_group"] = day3_road_group
	var blk_y: float = TerrainBuilder.height_at(14.5, 52.0, false)
	var blk_log: MeshInstance3D = MeshInstance3D.new()
	blk_log.name = "RoadBlockFallenTree"
	var blk_cyl: CylinderMesh = CylinderMesh.new()
	blk_cyl.top_radius = 0.42
	blk_cyl.bottom_radius = 0.58
	blk_cyl.height = 7.2
	blk_cyl.radial_segments = 10
	blk_log.mesh = blk_cyl
	blk_log.position = Vector3(14.5, blk_y + 0.50, 52.0)
	blk_log.rotation_degrees = Vector3(90.0, 12.0, 0.0)
	blk_log.material_override = forest_bark_mat
	day3_road_group.add_child(blk_log)
	var rb_inter: Interactable = _spawn_invisible_interactable(
		day3_road_group, "RoadBlockedObj", "Cek Akses Jalan Keluar & Sinyal HP", "check_road_blocked",
		Vector3(13.8, blk_y + 1.0, 52.0), Vector3(2.8, 2.2, 6.5), false, false
	)
	rb_inter.visible = (GameManager.current_day >= 3)
	rb_inter.collision_layer = 4 if GameManager.current_day >= 3 else 0

	# e2) Aktivitas Harian Pos Sektor IV (Hari 1 - Hari 3):
	# 1. Ransel Polhut di kamar tidur (taruh & cek perlengkapan Hari 1)
	var pack_mat: StandardMaterial3D = StandardMaterial3D.new()
	pack_mat.albedo_color = Color(0.20, 0.27, 0.18)
	pack_mat.roughness = 0.88
	var strap_mat: StandardMaterial3D = StandardMaterial3D.new()
	strap_mat.albedo_color = Color(0.14, 0.12, 0.10)
	strap_mat.roughness = 0.82
	_spawn_box(parent, "PolhutBackpackBody", Vector3(2.35, fy + 0.28, -0.95), Vector3(0.42, 0.52, 0.26), pack_mat, false)
	_spawn_box(parent, "PolhutBackpackPocket", Vector3(2.35, fy + 0.22, -0.79), Vector3(0.32, 0.24, 0.08), strap_mat, false)
	_spawn_invisible_interactable(
		parent, "UnpackBackpackObj", "Taruh Ransel & Cek Perlengkapan di Kamar", "day1_unpack",
		Vector3(2.35, fy + 0.40, -0.95), Vector3(0.95, 0.95, 0.95), true, false
	)

	# 2. Dapur: Masak air & seduh kopi di kompor gas + Kemas logistik darurat Hari 3
	_spawn_invisible_interactable(
		parent, "KitchenCoffeeObj", "Masak Air & Seduh Kopi Hangat", "brew_coffee",
		Vector3(-2.55, fy + 1.05, -4.56), Vector3(1.05, 0.90, 0.90), false, false
	)
	var ration_mat: StandardMaterial3D = StandardMaterial3D.new()
	ration_mat.albedo_color = Color(0.58, 0.44, 0.24)
	ration_mat.roughness = 0.85
	_spawn_box(parent, "EmergencyRationBox", Vector3(2.40, fy + 1.02, -4.55), Vector3(0.36, 0.22, 0.28), ration_mat, false)
	_spawn_invisible_interactable(
		parent, "KitchenEmergencyObj", "Kemas Logistik Darurat (Baterai & Air)", "pack_emergency_supplies",
		Vector3(2.40, fy + 1.04, -4.55), Vector3(1.05, 0.90, 0.90), true, false
	)

	# 3. Pintu Depan Pos (Kunci malam Hari 1 & cek jejak lumpur pagi Hari 2)
	_spawn_invisible_interactable(
		parent, "FrontDoorLockObj", "Periksa / Kunci Pintu Depan Pos", "front_door_check",
		Vector3(0.0, fy + 1.15, 3.80), Vector3(1.55, 1.85, 1.10), false, false
	)
	var mud_mat: StandardMaterial3D = StandardMaterial3D.new()
	mud_mat.albedo_color = Color(0.14, 0.10, 0.07)
	mud_mat.roughness = 0.96
	var mud_steps: Array[Vector3] = [
		Vector3(-0.18, fy + 0.015, 4.65),
		Vector3(0.16, fy + 0.015, 4.95),
		Vector3(-0.12, fy + 0.015, 5.25),
		Vector3(0.14, fy + 0.015, 3.85),
	]
	var day2_mud_group: Node3D = Node3D.new()
	day2_mud_group.name = "Day2MudPrints"
	day2_mud_group.visible = (GameManager.current_day >= 2)
	parent.add_child(day2_mud_group)
	result["day2_mud_group"] = day2_mud_group
	for m_i: int in range(mud_steps.size()):
		_spawn_box(day2_mud_group, "PorchMudPrint_%d" % m_i, mud_steps[m_i], Vector3(0.16, 0.012, 0.30), mud_mat, false)

	# 4. Antena & Kotak Kabel Radio di luar sisi kanan pos (Hari 2)
	var ant_y: float = TerrainBuilder.height_at(4.85, 2.2, false)
	var metal_ant_mat: StandardMaterial3D = StandardMaterial3D.new()
	metal_ant_mat.albedo_color = Color(0.46, 0.49, 0.52)
	metal_ant_mat.metallic = 0.72
	metal_ant_mat.roughness = 0.38
	var ant_pole: MeshInstance3D = MeshInstance3D.new()
	ant_pole.name = "RadioAntennaMast"
	var ant_cyl: CylinderMesh = CylinderMesh.new()
	ant_cyl.top_radius = 0.032
	ant_cyl.bottom_radius = 0.048
	ant_cyl.height = 5.6
	ant_cyl.radial_segments = 8
	ant_pole.mesh = ant_cyl
	ant_pole.position = Vector3(4.85, ant_y + 2.8, 2.2)
	ant_pole.material_override = metal_ant_mat
	parent.add_child(ant_pole)
	for cross_i: int in range(3):
		_spawn_box(
			parent, "RadioAntennaCross_%d" % cross_i,
			Vector3(4.85, ant_y + 4.45 + float(cross_i) * 0.42, 2.2),
			Vector3(1.15 - float(cross_i) * 0.22, 0.032, 0.032),
			metal_ant_mat, false
		)
	_spawn_box(parent, "RadioAntennaJunctionBox", Vector3(4.78, ant_y + 1.35, 2.2), Vector3(0.26, 0.34, 0.22), metal_ant_mat, true)
	_spawn_local_light(parent, "AntennaLedLight", Vector3(4.95, ant_y + 1.42, 2.2), Color(0.95, 0.22, 0.14), 0.7, 3.2)
	_spawn_invisible_interactable(
		parent, "RadioAntennaObj", "Periksa Antena & Kabel Radio Luar", "check_antenna",
		Vector3(4.85, ant_y + 1.30, 2.2), Vector3(1.25, 2.2, 1.25), false, false
	)

	# 5. Kayu Tumbang Halaman Pos (3 batang — Hari 1 dibersihkan pakai kapak)
	var yard_logs: Array[Vector2] = [
		Vector2(-3.8, 12.5),
		Vector2(4.6, 16.0),
		Vector2(-6.5, -1.5),
	]
	var yard_angles: Array[float] = [24.0, -32.0, 68.0]
	for yl_i: int in range(yard_logs.size()):
		var lp: Vector2 = yard_logs[yl_i]
		var ly: float = TerrainBuilder.height_at(lp.x, lp.y, false)
		_spawn_fallen_chop_log(
			parent, "YardLog_%d" % yl_i,
			"Potong Kayu Tumbang Halaman #%d (Kapak)" % (yl_i + 1),
			"clear_yard_log_%d" % yl_i,
			Vector3(lp.x, ly, lp.y), yard_angles[yl_i], forest_bark_mat
		)

	# 6. Kayu Tumbang Jalur Patroli Patok (2 batang — Hari 2 dibersihkan pakai kapak)
	var patrol_logs: Array[Vector2] = [
		Vector2(-15.5, 19.5),
		Vector2(16.5, 8.5),
	]
	var patrol_angles: Array[float] = [-18.0, 42.0]
	var day2_plog_group: Node3D = Node3D.new()
	day2_plog_group.name = "Day2PatrolLogs"
	day2_plog_group.visible = (GameManager.current_day >= 2)
	parent.add_child(day2_plog_group)
	result["day2_plog_group"] = day2_plog_group
	for pl_i: int in range(patrol_logs.size()):
		var pp: Vector2 = patrol_logs[pl_i]
		var ply: float = TerrainBuilder.height_at(pp.x, pp.y, false)
		var pl_node: Interactable = _spawn_fallen_chop_log(
			day2_plog_group, "PatrolLog_%d" % pl_i,
			"Potong Kayu Tumbang Jalur Patroli #%d (Kapak)" % (pl_i + 1),
			"clear_patrol_log_%d" % pl_i,
			Vector3(pp.x, ply, pp.y), patrol_angles[pl_i], forest_bark_mat
		)
		pl_node.collision_layer = 4 if GameManager.current_day >= 2 else 0

	# f) 3 Patok Batas Hutan Sektor IV (tersebar lebih luas sesuai map World 1 masif)
	var patok_coords: Array[Vector2] = [
		Vector2(-26.0, 26.0),
		Vector2(28.0, 12.0),
		Vector2(-24.0, -40.0),
	]
	var patok_body_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.82, 0.79, 0.72), 0.92, 0.85)
	var patok_red_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.68, 0.16, 0.12), 0.88, 0.85)
	var patok_base_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.78, 0.82, 0.76), 0.94, 0.65)
	var patok_claw_groups: Array[Node3D] = []
	for idx: int in range(patok_coords.size()):
		var pt: Vector2 = patok_coords[idx]
		var py: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		var claw_grp: Node3D = _spawn_detailed_patok(parent, idx, Vector3(pt.x, py, pt.y), patok_base_mat, patok_body_mat, patok_red_mat, aged_wood_mat)
		if claw_grp != null:
			patok_claw_groups.append(claw_grp)
		_spawn_local_light(parent, "PatokLight_%d" % idx, Vector3(pt.x, py + 2.0, pt.y), Color(0.95, 0.55, 0.22), 1.2, 9.0)
	result["patok_claw_groups"] = patok_claw_groups

	# g) Gerbang Hutan Larangan di Utara (z = -78) dengan PALANG MELINTANG KAYU bertekstur Gemini!
	var gate_y: float = TerrainBuilder.height_at(0.0, -78.0, false)
	_build_forbidden_gate(parent, Vector3(0.0, gate_y, -78.0), gate_wood_mat, roof_mat, concrete_mat, true)
	_spawn_invisible_interactable(
		parent, "ForbiddenGate", "Masuk Hutan Larangan (Chapter 2)", "enter_chapter_2",
		Vector3(0.0, gate_y + 1.4, -77.1), Vector3(4.6, 2.8, 1.2), false, false
	)
	_spawn_local_light(parent, "GateLantern", Vector3(0.0, gate_y + 3.85, -77.3), Color(0.96, 0.34, 0.14), 2.5, 14.0)

	_build_bus_stop_shelter(parent)
	return result


static func _build_forbidden_gate(
	parent: Node3D,
	center: Vector3,
	gate_wood_mat: Material,
	roof_mat: Material,
	stone_mat: Material,
	with_crossbars: bool
) -> void:
	# Umpak batu + 2 tiang kayu utama tua + penyangga miring + atap kanopi kayu
	_spawn_box(parent, "GateBaseL", center + Vector3(-2.7, 0.24, 0.0), Vector3(0.92, 0.48, 0.92), stone_mat, true)
	_spawn_box(parent, "GateBaseR", center + Vector3(2.7, 0.24, 0.0), Vector3(0.92, 0.48, 0.92), stone_mat, true)
	_spawn_box(parent, "GatePillarL", center + Vector3(-2.7, 2.35, 0.0), Vector3(0.46, 4.3, 0.46), gate_wood_mat, true)
	_spawn_box(parent, "GatePillarR", center + Vector3(2.7, 2.35, 0.0), Vector3(0.46, 4.3, 0.46), gate_wood_mat, true)
	_spawn_box(parent, "GateTopBeam", center + Vector3(0.0, 4.35, 0.0), Vector3(6.6, 0.42, 0.50), gate_wood_mat, true)
	_spawn_box(parent, "GateSubBeam", center + Vector3(0.0, 3.85, 0.0), Vector3(5.4, 0.24, 0.34), gate_wood_mat, false)

	# Siku penyangga diagonal di kiri dan kanan atas
	var brace_l: MeshInstance3D = _spawn_box(parent, "GateBraceL", center + Vector3(-2.05, 3.72, 0.0), Vector3(1.15, 0.20, 0.24), gate_wood_mat, false)
	brace_l.rotation_degrees.z = 42.0
	var brace_r: MeshInstance3D = _spawn_box(parent, "GateBraceR", center + Vector3(2.05, 3.72, 0.0), Vector3(1.15, 0.20, 0.24), gate_wood_mat, false)
	brace_r.rotation_degrees.z = -42.0

	# Kanopi kecil di atas gerbang
	var cap_f: MeshInstance3D = _spawn_box(parent, "GateCanopyF", center + Vector3(0.0, 4.78, 0.42), Vector3(6.9, 0.14, 1.15), roof_mat, false)
	cap_f.rotation_degrees.x = 24.0
	var cap_b: MeshInstance3D = _spawn_box(parent, "GateCanopyB", center + Vector3(0.0, 4.78, -0.42), Vector3(6.9, 0.14, 1.15), roof_mat, false)
	cap_b.rotation_degrees.x = -24.0
	_spawn_box(parent, "GateRidge", center + Vector3(0.0, 5.02, 0.0), Vector3(7.0, 0.18, 0.22), gate_wood_mat, false)

	# Papan peringatan "HUTAN LARANGAN"
	_spawn_box(parent, "GateSignPlaque", center + Vector3(0.0, 3.35, 0.24), Vector3(2.5, 0.62, 0.10), gate_wood_mat, false)

	if with_crossbars:
		# Palang melintang kayu horizontal & silang X (memblokir jalan masuk Hutan Larangan)
		var bar_hi: MeshInstance3D = _spawn_box(parent, "GateCrossBarHi", center + Vector3(0.0, 1.85, 0.16), Vector3(5.55, 0.26, 0.16), gate_wood_mat, true)
		bar_hi.rotation_degrees.z = -2.5
		var bar_lo: MeshInstance3D = _spawn_box(parent, "GateCrossBarLo", center + Vector3(0.0, 0.96, -0.14), Vector3(5.55, 0.26, 0.16), gate_wood_mat, true)
		bar_lo.rotation_degrees.z = 2.0
		var diag_a: MeshInstance3D = _spawn_box(parent, "GateCrossDiagA", center + Vector3(0.0, 1.42, 0.02), Vector3(5.75, 0.22, 0.14), gate_wood_mat, false)
		diag_a.rotation_degrees.z = 16.5
		var diag_b: MeshInstance3D = _spawn_box(parent, "GateCrossDiagB", center + Vector3(0.0, 1.42, -0.02), Vector3(5.75, 0.22, 0.14), gate_wood_mat, false)
		diag_b.rotation_degrees.z = -16.5


static func _build_asphalt_highway(parent: Node3D) -> void:
	# Jalan raya aspal rata menapak tanah (+0.035m) membentang penuh 208m di World 1 masif
	var road_z: float = 52.0
	var road_half_w: float = 4.1
	var shoulder_w: float = 0.55
	var road_half_l: float = 104.0
	var segs: int = 64

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_x: float = (road_half_l * 2.0) / float(segs)
	for i: int in range(segs):
		var x0: float = -road_half_l + float(i) * step_x
		var x1: float = x0 + step_x
		var y0: float = maxf(TerrainBuilder.height_at(x0, road_z - road_half_w, false), TerrainBuilder.height_at(x0, road_z + road_half_w, false)) + 0.035
		var y1: float = maxf(TerrainBuilder.height_at(x1, road_z - road_half_w, false), TerrainBuilder.height_at(x1, road_z + road_half_w, false)) + 0.035
		var yn0: float = TerrainBuilder.height_at(x0, road_z - road_half_w - shoulder_w, false) - 0.03
		var yn1: float = TerrainBuilder.height_at(x1, road_z - road_half_w - shoulder_w, false) - 0.03
		var ys0: float = TerrainBuilder.height_at(x0, road_z + road_half_w + shoulder_w, false) - 0.03
		var ys1: float = TerrainBuilder.height_at(x1, road_z + road_half_w + shoulder_w, false) - 0.03

		var p00: Vector3 = Vector3(x0, y0, road_z - road_half_w)
		var p10: Vector3 = Vector3(x1, y1, road_z - road_half_w)
		var p11: Vector3 = Vector3(x1, y1, road_z + road_half_w)
		var p01: Vector3 = Vector3(x0, y0, road_z + road_half_w)
		var n0: Vector3 = Vector3(x0, yn0, road_z - road_half_w - shoulder_w)
		var n1: Vector3 = Vector3(x1, yn1, road_z - road_half_w - shoulder_w)
		var s0: Vector3 = Vector3(x0, ys0, road_z + road_half_w + shoulder_w)
		var s1: Vector3 = Vector3(x1, ys1, road_z + road_half_w + shoulder_w)

		for tri: Array in [[p00, p10, p11], [p00, p11, p01], [n0, n1, p10], [n0, p10, p00], [p01, p11, s1], [p01, s1, s0]]:
			for v: Vector3 in tri:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x * 0.22, (v.z - road_z) * 0.22))
				st.add_vertex(v)

	var road_mesh: ArrayMesh = st.commit()
	var road_mi: MeshInstance3D = MeshInstance3D.new()
	road_mi.name = "AsphaltHighway"
	road_mi.mesh = road_mesh
	road_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var road_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/asphalt_road.png", Color(0.86, 0.87, 0.89), 0.90, 0.28)
	road_mi.material_override = road_mat
	parent.add_child(road_mi)

	var stripe_mat: StandardMaterial3D = StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(0.84, 0.82, 0.72)
	stripe_mat.roughness = 0.85
	for sx_idx: int in range(-16, 17):
		var sx: float = float(sx_idx) * 6.0
		var sy: float = TerrainBuilder.height_at(sx, road_z, false) + 0.055
		_spawn_box(parent, "RoadDash_%d" % sx_idx, Vector3(sx, sy, road_z), Vector3(2.8, 0.025, 0.22), stripe_mat, false)

	var pole_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.28, 0.20, 0.14), 0.92, 0.6)
	var stone_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.86, 0.84, 0.78), 0.90, 0.90)
	for px: float in [-72.0, -56.0, -40.0, -24.0, -8.0, 8.0, 24.0, 40.0, 56.0, 72.0]:
		var py: float = TerrainBuilder.height_at(px, road_z - 4.8, false)
		_spawn_box(parent, "PowerPole_%d" % int(px), Vector3(px, py + 3.8, road_z - 4.8), Vector3(0.26, 7.6, 0.26), pole_mat, true)
		_spawn_box(parent, "PowerCross_%d" % int(px), Vector3(px, py + 6.9, road_z - 4.8), Vector3(1.8, 0.16, 0.16), pole_mat, false)
	var km_y: float = TerrainBuilder.height_at(6.2, road_z - 4.5, false)
	_spawn_box(parent, "KmStone14", Vector3(6.2, km_y + 0.55, road_z - 4.5), Vector3(0.42, 1.1, 0.24), stone_mat, true)


static func build_chapter_2(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	var gate_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/forbidden_gate_wood.png", Color(0.88, 0.84, 0.78), 0.90, 0.48)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.76, 0.74, 0.70), 0.88, 0.42)
	var rock_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.68, 0.72, 0.66), 0.94, 0.28)
	var cave_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/cave_rock_wet.png", Color(0.82, 0.84, 0.82), 0.84, 0.26)
	var bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.86, 0.84, 0.78), 0.94, 0.45)

	var zone: GameManager.ForestZone = GameManager.ch2_zone
	var loop_idx: int = GameManager.ch2_loop_count
	var is_loop_forest: bool = (zone == GameManager.ForestZone.LOOP_FOREST)

	# 1. Gerbang Batas Selatan (loop 0 atau gerbang kembali/pulang di zona bioma; HILANG di loop P.T. >= 1)
	var exit_y: float = TerrainBuilder.height_at(0.0, -114.0, true)
	if (is_loop_forest and loop_idx == 0) or (not is_loop_forest):
		_build_forbidden_gate(parent, Vector3(0.0, exit_y, -114.0), gate_wood_mat, roof_mat, rock_mat, false)
		var exit_label: String = "Pulang ke Pos Sektor IV (Camp Polhut)" if QuestManager.ch2_final_log_found else ("Kembali ke Persimpangan Hutan Larangan" if not is_loop_forest else "Gerbang Batas Hutan Larangan")
		_spawn_invisible_interactable(
			parent, "ExitGate", exit_label, "ch2_exit_gate",
			Vector3(0.0, exit_y + 1.3, -113.4), Vector3(4.4, 2.6, 1.2), false, false
		)
		_spawn_local_light(parent, "ExitLantern", Vector3(0.0, exit_y + 3.6, -113.4), Color(0.95, 0.68, 0.28), 1.9, 13.0)
	else:
		for bi: int in range(5):
			var bx: float = -4.8 + float(bi) * 2.4
			var by: float = TerrainBuilder.height_at(bx, -115.0, true)
			_spawn_rock_formation(
				parent, "LoopBackBlock_%d" % bi,
				Vector3(bx, by + 1.1, -115.0 - float(bi % 2) * 0.9),
				Vector3(2.8, 2.4 + float(bi % 2) * 0.7, 2.6),
				Vector3(0.0, float(bi) * 0.6, 0.0),
				rock_mat, true
			)

	# 2. Cabang sesuai zona aktif
	if is_loop_forest:
		_build_pt_loop_forest_props(parent, loop_idx, rock_mat, bark_mat)
		return result

	if zone == GameManager.ForestZone.JURANG_AKAR:
		_build_jurang_akar_props(parent)
		# Petunjuk Bioma Jurang Akar: Lencana & Catatan Peringatan Pak Darma di pangkal akar raksasa
		if not QuestManager.ch2_clue_jurang:
			var badge_x: float = TerrainBuilder.ch2_trail_x(18.0) - 2.3
			var badge_y: float = TerrainBuilder.height_at(badge_x, 18.0, true)
			_spawn_interactable(
				parent, "DarmaBadgeObj", "Ambil Lencana & Catatan Peringatan Pak Darma", "ch2_clue_jurang",
				Vector3(badge_x, badge_y + 0.35, 18.0), Vector3(0.55, 0.30, 0.55),
				Color(0.94, 0.78, 0.22), "res://assets/models/darma_logbook.glb", true, true
			)
			_spawn_local_light(parent, "BadgeGlow", Vector3(badge_x, badge_y + 1.1, 18.0), Color(1.0, 0.82, 0.30), 1.35, 9.0)
	elif zone == GameManager.ForestZone.RAWA_KABUT:
		_build_rawa_kabut_props(parent, gate_wood_mat, bark_mat)
		# Petunjuk Bioma Rawa Kabut: Tas Lapangan & Repeater HT Pak Darma
		if not QuestManager.ch2_clue_rawa:
			var rep_x: float = TerrainBuilder.ch2_trail_x(24.0) + 2.6
			var rep_y: float = TerrainBuilder.height_at(rep_x, 24.0, true)
			_spawn_interactable(
				parent, "RepeaterObj", "Periksa Tas Lapangan & Repeater HT Pak Darma", "ch2_clue_rawa",
				Vector3(rep_x, rep_y + 0.65, 24.0), Vector3(0.75, 1.1, 0.65),
				Color(0.28, 0.34, 0.30), "res://assets/models/radio_ht.glb", true, false
			)
			_spawn_local_light(parent, "RepeaterLight", Vector3(rep_x, rep_y + 1.7, 24.0), Color(0.22, 0.85, 0.42), 1.45, 10.0)
	elif zone == GameManager.ForestZone.RIMBA_PEMBALAK:
		_build_rimba_pembalak_props(parent, bark_mat, gate_wood_mat)
		# Petunjuk Bioma Rimba Pembalak (Hutan Gundul): Catatan & Rekaman Kamp Pembalak
		if not QuestManager.ch2_clue_pembalak:
			var note_z: float = -6.0
			var note_x: float = TerrainBuilder.ch2_trail_x(note_z) + 6.8
			var note_y: float = TerrainBuilder.height_at(note_x, note_z, true)
			var stump_mi: MeshInstance3D = MeshInstance3D.new()
			stump_mi.name = "MossyNoteStump"
			var stump_cyl: CylinderMesh = CylinderMesh.new()
			stump_cyl.top_radius = 0.48
			stump_cyl.bottom_radius = 0.64
			stump_cyl.height = 0.85
			stump_cyl.radial_segments = 10
			stump_mi.mesh = stump_cyl
			stump_mi.position = Vector3(note_x, note_y + 0.40, note_z)
			stump_mi.material_override = bark_mat
			parent.add_child(stump_mi)
			_spawn_interactable(
				parent, "CampNoteObj", "Baca Catatan & Rekaman Kamp Pembalak", "ch2_clue_pembalak",
				Vector3(note_x, note_y + 0.92, note_z), Vector3(0.55, 0.22, 0.45),
				Color(0.86, 0.80, 0.64), "res://assets/models/darma_logbook.glb", true, false
			)
			_spawn_local_light(parent, "NoteFaintGlow", Vector3(note_x, note_y + 1.6, note_z), Color(0.95, 0.62, 0.25), 1.25, 8.5)

	# 3. Gua Labirin Petilasan DINAMIS — HANYA muncul di bioma KE-3 (terakhir yang dikunjungi)!
	#    TANPA hantu patroli berkeliaran; jumpscare dipicu murni jika bergerak tanpa Sneak di dalam gua!
	var has_cave_here: bool = (GameManager.ch2_cave_biome == int(zone) and GameManager.ch2_cave_biome != 0)
	if has_cave_here:
		var cave_y: float = TerrainBuilder.height_at(0.0, 96.0, true)
		_build_cave_labyrinth(parent, cave_y, cave_mat)
	else:
		# Bioma ke-1 & ke-2: ujung utara ditutup tebing batu alami + penanda kembali ke persimpangan
		for ci: int in range(7):
			var cx: float = -12.0 + float(ci) * 4.0
			var cy: float = TerrainBuilder.height_at(cx, 82.0, true)
			_spawn_rock_formation(
				parent, "NorthDeadEndCliff_%d" % ci,
				Vector3(cx, cy + 3.2, 82.0 + float(ci % 2) * 1.4),
				Vector3(5.2, 7.6 + float(ci % 3) * 1.4, 4.4),
				Vector3(0.0, float(ci) * 0.45, 0.0),
				rock_mat, true
			)
	return result


static func _build_pt_loop_forest_props(parent: Node3D, loop_idx: int, rock_mat: Material, bark_mat: Material) -> void:
	# Perempatan tanpa tanda di z = 58: batu berlumut alami memisahkan 3 jalur (Kiri +X, Lurus +Z, Kanan -X)
	var fork_root: Node3D = Node3D.new()
	fork_root.name = "UnmarkedCrossroads"
	parent.add_child(fork_root)

	var island_positions: Array[Vector3] = [
		Vector3(5.6, 0.0, 66.5),
		Vector3(-5.6, 0.0, 66.5),
		Vector3(9.2, 0.0, 58.2),
		Vector3(-9.2, 0.0, 58.2),
	]
	for idx: int in range(island_positions.size()):
		var p: Vector3 = island_positions[idx]
		var py: float = TerrainBuilder.height_at(p.x, p.z, true)
		_spawn_rock_formation(
			fork_root, "ForkBoulder_%d" % idx,
			Vector3(p.x, py + 0.55, p.z),
			Vector3(2.2 + float(idx % 2) * 0.6, 1.35, 2.0),
			Vector3(0.0, float(idx) * 0.85 + float(loop_idx) * 0.4, 0.0),
			rock_mat, true
		)

	# Cahaya kabut amat redup di tengah persimpangan agar 3 jalur tanah tetap terbaca saat malam tanpa papan petunjuk
	var center_y: float = TerrainBuilder.height_at(0.0, 60.0, true)
	_spawn_local_light(fork_root, "ForkMoonMist", Vector3(0.0, center_y + 2.6, 60.0), Color(0.55, 0.68, 0.82), 0.72, 16.0)

	# Anomali psikologis ala P.T. yang berubah setiap loop (tumpukan batu keramat, lentera mati/merah, batang tumbang di tepi)
	if loop_idx >= 1:
		var anom_z: float = -36.0 + float((loop_idx * 23) % 62)
		var side: float = 1.0 if (loop_idx % 2 == 1) else -1.0
		var ax: float = TerrainBuilder.ch2_trail_x(anom_z) + side * 3.1
		var ay: float = TerrainBuilder.height_at(ax, anom_z, true)
		# Tumpukan batu sesajen (cairn) ganjil di tepi jalur
		for ci: int in range(3):
			var r_size: float = 0.65 - float(ci) * 0.16
			_spawn_rock_formation(
				fork_root, "PTCairn_%d" % ci,
				Vector3(ax, ay + 0.25 + float(ci) * 0.34, anom_z),
				Vector3(r_size, 0.32, r_size),
				Vector3(0.0, float(ci) * 1.1, 0.0),
				rock_mat, false
			)
		var glow_col: Color = Color(0.95, 0.22, 0.14) if loop_idx >= 2 else Color(0.95, 0.64, 0.24)
		_spawn_local_light(fork_root, "PTAnomalyGlow", Vector3(ax, ay + 1.1, anom_z), glow_col, 1.05, 9.5)

	if loop_idx >= 2:
		# Tunggul tua dengan tanda cakaran di dekat persimpangan
		var tz: float = 34.0
		var tx: float = TerrainBuilder.ch2_trail_x(tz) - 2.9
		var ty: float = TerrainBuilder.height_at(tx, tz, true)
		var st_mi: MeshInstance3D = MeshInstance3D.new()
		var st_cyl: CylinderMesh = CylinderMesh.new()
		st_cyl.top_radius = 0.42
		st_cyl.bottom_radius = 0.58
		st_cyl.height = 1.25
		st_cyl.radial_segments = 9
		st_mi.mesh = st_cyl
		st_mi.position = Vector3(tx, ty + 0.58, tz)
		st_mi.material_override = bark_mat
		fork_root.add_child(st_mi)


static func _spawn_connected_root_tube(
	parent: Node3D,
	prefix: String,
	points: Array[Vector3],
	radius_base: float,
	radius_mid: float,
	mat: Material
) -> void:
	var count: int = points.size()
	if count < 2:
		return
	for i: int in range(count - 1):
		var p0: Vector3 = points[i]
		var p1: Vector3 = points[i + 1]
		var diff: Vector3 = p1 - p0
		var seg_len: float = diff.length()
		if seg_len < 0.05:
			continue
		var t0: float = float(i) / float(count - 1)
		var t1: float = float(i + 1) / float(count - 1)
		var r0: float = lerpf(radius_base, radius_mid, sin(t0 * PI))
		var r1: float = lerpf(radius_base, radius_mid, sin(t1 * PI))
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "%s_%d" % [prefix, i]
		var cyl: CylinderMesh = CylinderMesh.new()
		cyl.bottom_radius = r0
		cyl.top_radius = r1
		# Tambah overlap 18% agar sambungan antar segmen akar benar-benar menyatu mulus tanpa celah!
		cyl.height = seg_len * 1.18
		cyl.radial_segments = 9
		mi.mesh = cyl
		mi.material_override = mat
		var mid: Vector3 = (p0 + p1) * 0.5
		var dir: Vector3 = diff / seg_len
		var up_ref: Vector3 = Vector3.FORWARD if absf(dir.dot(Vector3.UP)) > 0.96 else Vector3.UP
		var side_x: Vector3 = up_ref.cross(dir).normalized()
		var side_z: Vector3 = dir.cross(side_x).normalized()
		mi.transform = Transform3D(Basis(side_x, dir, side_z), mid)
		parent.add_child(mi)


static func _build_jurang_akar_props(parent: Node3D) -> void:
	# Bioma Jurang Akar Keramat — tebing batu gelap + jaringan akar raksasa MENANCAP DI TANAH & MENJALAR MENYAMBUNG!
	var root_node: Node3D = Node3D.new()
	root_node.name = "JurangAkarKeramat"
	parent.add_child(root_node)

	var cliff_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/cliff_rock_dark.png", Color(0.76, 0.78, 0.76), 0.92, 0.22)
	var sacred_root_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/sacred_root_bark.png", Color(0.84, 0.78, 0.70), 0.90, 0.38)

	# 1) Dinding tebing jurang tinggi di kiri & kanan jalur
	for i: int in range(14):
		var cz: float = -88.0 + float(i) * 12.2
		var tx: float = TerrainBuilder.ch2_trail_x(cz)
		for side: float in [-1.0, 1.0]:
			var wx: float = tx + side * (14.5 + float((i * 3) % 5))
			var wy: float = TerrainBuilder.height_at(wx, cz, true)
			_spawn_rock_formation(
				root_node, "RavineCliff_%d_%s" % [i, "L" if side > 0.0 else "R"],
				Vector3(wx, wy + 5.5, cz),
				Vector3(7.5, 13.5 + float(i % 3) * 2.5, 9.5),
				Vector3(0.0, float(i) * 0.42, side * 0.12),
				cliff_mat, true
			)

	# 2) Lengkungan akar raksasa yang menancap dalam di kedua sisi tebing & menyambung penuh melengkung di atas jalur
	for a_idx: int in range(8):
		var az: float = -74.0 + float(a_idx) * 18.5
		var tx: float = TerrainBuilder.ch2_trail_x(az)
		var span_x: float = 9.8 + float(a_idx % 3) * 1.4
		var arch_h: float = 5.4 + float(a_idx % 2) * 1.1
		var skew_z: float = float((a_idx % 3) - 1) * 2.2
		var arch_pts: Array[Vector3] = []
		for step: int in range(11):
			var frac: float = float(step) / 10.0
			var px: float = lerpf(tx - span_x, tx + span_x, frac)
			var pz: float = az + lerpf(-skew_z, skew_z, frac) + sin(frac * TAU) * 0.75
			var gy: float = TerrainBuilder.height_at(px, pz, true)
			# Pangkal kiri & kanan menancap -1.4m ke dalam tanah, tengah melengkung tinggi di atas jalur!
			var lift: float = sin(frac * PI) * arch_h - (1.0 - sin(frac * PI)) * 1.4
			arch_pts.append(Vector3(px, gy + lift, pz))
		_spawn_connected_root_tube(root_node, "ConnectedRootArch_%d" % a_idx, arch_pts, 0.92, 0.44, sacred_root_mat)

		# Akar cabang penguat menancap dari bahu lengkungan ke tanah di sisi kiri & kanan
		for side_s: float in [-1.0, 1.0]:
			var shoulder_idx: int = 2 if side_s < 0.0 else 8
			var sh_p: Vector3 = arch_pts[shoulder_idx]
			var foot_x: float = sh_p.x + side_s * 2.8
			var foot_z: float = sh_p.z + 2.4 * side_s
			var foot_y: float = TerrainBuilder.height_at(foot_x, foot_z, true) - 1.1
			var mid_p: Vector3 = (sh_p + Vector3(foot_x, foot_y, foot_z)) * 0.5 + Vector3(side_s * 0.6, 0.7, 0.4)
			_spawn_connected_root_tube(root_node, "RootButtress_%d_%s" % [a_idx, "R" if side_s > 0.0 else "L"], [sh_p, mid_p, Vector3(foot_x, foot_y, foot_z)], 0.54, 0.36, sacred_root_mat)

		if a_idx % 2 == 0:
			var ty: float = TerrainBuilder.height_at(tx, az, true)
			_spawn_local_light(root_node, "RootMistGlow_%d" % a_idx, Vector3(tx, ty + 2.8, az), Color(0.55, 0.82, 0.62), 0.75, 13.0)

	# 3) Jaringan akar raksasa MENJALAR DI PERMUKAAN TANAH menyambung sepanjang pinggir jurang kiri & kanan
	for side_g: float in [-1.0, 1.0]:
		var creep_pts: Array[Vector3] = []
		for step_g: int in range(18):
			var gz: float = -86.0 + float(step_g) * 9.5
			var gx: float = TerrainBuilder.ch2_trail_x(gz) + side_g * (4.6 + sin(float(step_g) * 0.9) * 1.8)
			var gy: float = TerrainBuilder.height_at(gx, gz, true) + 0.12 + sin(float(step_g) * 1.4) * 0.22
			creep_pts.append(Vector3(gx, gy, gz))
		_spawn_connected_root_tube(root_node, "GroundCreepRoot_%s" % ("R" if side_g > 0.0 else "L"), creep_pts, 0.52, 0.42, sacred_root_mat)


static func _build_rawa_kabut_props(parent: Node3D, wood_mat: Material, bark_mat: Material) -> void:
	# Bioma 2 (Lurus): Rawa Lembah Kabut — hamparan air rawa keruh, jembatan papan lapuk, dan lentera kabut
	var swamp_root: Node3D = Node3D.new()
	swamp_root.name = "RawaLembahKabut"
	parent.add_child(swamp_root)

	var water_mat: StandardMaterial3D = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.54, 0.66, 0.58, 0.90)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.roughness = 0.16
	water_mat.metallic = 0.12
	water_mat.uv1_scale = Vector3(26.0, 26.0, 1.0)
	if ResourceLoader.exists("res://assets/textures/swamp_water.png"):
		water_mat.albedo_texture = ResourceLoader.load("res://assets/textures/swamp_water.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/swamp_water_normal.png"):
		water_mat.normal_enabled = true
		water_mat.normal_scale = 0.65
		water_mat.normal_texture = ResourceLoader.load("res://assets/textures/swamp_water_normal.png") as Texture2D

	# Permukaan air rawa luas di lembah cekungan (z = -56..64)
	var water_mi: MeshInstance3D = MeshInstance3D.new()
	water_mi.name = "SwampWaterPlane"
	var water_pm: PlaneMesh = PlaneMesh.new()
	water_pm.size = Vector2(94.0, 122.0)
	water_mi.mesh = water_pm
	water_mi.position = Vector3(0.0, -0.34, 4.0)
	water_mi.material_override = water_mat
	water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	swamp_root.add_child(water_mi)

	# Jembatan papan kayu lapuk menyusuri jalur rawa (z = -46..54) dengan tanjakan landai mulus di kedua ujung
	var step_z: float = 3.2
	var deck_thickness: float = 0.12
	var z_start: float = -46.0
	var z_end: float = 54.0
	var ramp_len: float = 4.2
	var bridge_pts: Array[Vector3] = []

	# Titik awal ramp masuk (menempel rata di tanah agar Bima tidak tersangkut bibir jembatan)
	var start_ramp_x: float = TerrainBuilder.ch2_trail_x(z_start - ramp_len)
	var start_ramp_y: float = TerrainBuilder.height_at(start_ramp_x, z_start - ramp_len, true) - 0.10
	bridge_pts.append(Vector3(start_ramp_x, start_ramp_y, z_start - ramp_len))

	var z_cur: float = z_start
	while z_cur <= z_end:
		var cx: float = TerrainBuilder.ch2_trail_x(z_cur)
		var gy: float = TerrainBuilder.height_at(cx, z_cur, true)
		# Posisi permukaan atas papan rata-rata 0.04m di atas tanah atau minimal -0.18m (tetap di atas air rawa -0.34m)
		var top_y: float = maxf(gy + 0.04, -0.18)
		bridge_pts.append(Vector3(cx, top_y, z_cur))
		z_cur += step_z

	# Titik akhir ramp turun (kembali rata ke tanah)
	var end_ramp_x: float = TerrainBuilder.ch2_trail_x(z_end + ramp_len)
	var end_ramp_y: float = TerrainBuilder.height_at(end_ramp_x, z_end + ramp_len, true) - 0.10
	bridge_pts.append(Vector3(end_ramp_x, end_ramp_y, z_end + ramp_len))

	for idx: int in range(bridge_pts.size() - 1):
		var p0: Vector3 = bridge_pts[idx]
		var p1: Vector3 = bridge_pts[idx + 1]
		var mid: Vector3 = (p0 + p1) * 0.5
		var diff: Vector3 = p1 - p0
		var horiz_len: float = Vector2(diff.x, diff.z).length()
		var seg_len: float = diff.length()
		var yaw: float = atan2(diff.x, diff.z)
		# Pitch tepat mengikuti kemiringan segmen (negatif di +Z lokal menaikkan ujung depan)
		var pitch: float = -atan2(diff.y, maxf(horiz_len, 0.01))

		var plank_holder: Node3D = Node3D.new()
		plank_holder.name = "SwampBridge_%d" % idx
		plank_holder.position = mid + Vector3(0.0, -deck_thickness * 0.5, 0.0)
		plank_holder.rotation = Vector3(pitch, yaw, 0.0)
		swamp_root.add_child(plank_holder)

		# Lebar 2.75m dan overlap 0.35m agar tidak ada celah atau sudut tajam penghalang langkah
		_spawn_box(plank_holder, "Deck", Vector3.ZERO, Vector3(2.75, deck_thickness, seg_len + 0.35), wood_mat, true)

		# Tiang pancang bawah + pagar samping hanya di bagian tengah (bukan di ramp masuk/keluar)
		if idx > 0 and idx < bridge_pts.size() - 2 and idx % 3 == 0:
			for sx: float in [-1.25, 1.25]:
				_spawn_box(plank_holder, "Post_%s" % ("L" if sx < 0.0 else "R"), Vector3(sx, 0.05, 0.0), Vector3(0.15, 1.65, 0.15), bark_mat, false)
		if idx > 0 and idx < bridge_pts.size() - 2 and idx % 6 == 2:
			_spawn_local_light(plank_holder, "SwampLantern", Vector3(1.25, 1.10, 0.0), Color(0.45, 0.86, 0.68), 0.95, 11.5)

	# Pohon-pohon mati (snag) mencuat dari air rawa di kiri & kanan jembatan
	for s_i: int in range(18):
		var sz: float = -44.0 + float(s_i) * 5.6
		var side: float = 1.0 if (s_i % 2 == 0) else -1.0
		var sx: float = TerrainBuilder.ch2_trail_x(sz) + side * (5.5 + float((s_i * 7) % 11))
		var snag_mi: MeshInstance3D = MeshInstance3D.new()
		var sc: CylinderMesh = CylinderMesh.new()
		sc.top_radius = 0.10
		sc.bottom_radius = 0.34
		sc.height = 4.2 + float(s_i % 4) * 1.4
		sc.radial_segments = 7
		snag_mi.mesh = sc
		snag_mi.position = Vector3(sx, sc.height * 0.42 - 0.55, sz)
		snag_mi.rotation = Vector3(float(s_i % 3 - 1) * 0.12, float(s_i) * 0.9, side * 0.10)
		snag_mi.material_override = bark_mat
		swamp_root.add_child(snag_mi)


static func _build_rimba_pembalak_props(parent: Node3D, bark_mat: Material, wood_mat: Material) -> void:
	# Bioma 3 (Kiri): Rimba Pembalak — hutan gundul penuh tunggul tebangan, tumpukan kayu, & camp pembalak kosong
	var log_root: Node3D = Node3D.new()
	log_root.name = "RimbaPembalakGundul"
	parent.add_child(log_root)

	var cut_wood_mat: StandardMaterial3D = StandardMaterial3D.new()
	cut_wood_mat.albedo_color = Color(0.76, 0.62, 0.44)
	cut_wood_mat.roughness = 0.88

	var tarp_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/camp_tarp.png", Color(0.78, 0.82, 0.80), 0.86, 0.55)
	tarp_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# 1. Hamparan 42 tunggul pohon bekas tebangan liar + gelondongan kayu tumbang
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 99417
	for st_i: int in range(42):
		var wz: float = rng.randf_range(-44.0, 50.0)
		var tx: float = TerrainBuilder.ch2_trail_x(wz)
		var side: float = -1.0 if (st_i % 2 == 0) else 1.0
		var wx: float = tx + side * rng.randf_range(3.6, 26.0)
		if Vector2(wx - (TerrainBuilder.ch2_trail_x(-6.0) + 9.5), wz + 6.0).length() < 9.5:
			continue
		var wy: float = TerrainBuilder.height_at(wx, wz, true)
		var rad: float = rng.randf_range(0.32, 0.68)
		var h: float = rng.randf_range(0.45, 0.95)
		var stump: MeshInstance3D = MeshInstance3D.new()
		var sc: CylinderMesh = CylinderMesh.new()
		sc.top_radius = rad * 0.92
		sc.bottom_radius = rad * 1.16
		sc.height = h
		sc.radial_segments = 9
		stump.mesh = sc
		stump.position = Vector3(wx, wy + h * 0.42, wz)
		stump.material_override = bark_mat
		log_root.add_child(stump)

		var cap: MeshInstance3D = MeshInstance3D.new()
		var cc: CylinderMesh = CylinderMesh.new()
		cc.top_radius = rad * 0.88
		cc.bottom_radius = rad * 0.88
		cc.height = 0.04
		cc.radial_segments = 9
		cap.mesh = cc
		cap.position = Vector3(wx, wy + h * 0.92, wz)
		cap.material_override = cut_wood_mat
		log_root.add_child(cap)

		if st_i % 3 == 0:
			var felled: MeshInstance3D = MeshInstance3D.new()
			var fc: CylinderMesh = CylinderMesh.new()
			fc.top_radius = rad * 0.72
			fc.bottom_radius = rad * 0.88
			fc.height = rng.randf_range(3.6, 6.2)
			fc.radial_segments = 8
			felled.mesh = fc
			felled.position = Vector3(wx + side * 2.2, wy + rad * 0.72, wz + 1.2)
			felled.rotation = Vector3(0.0, rng.randf_range(0.0, TAU), PI * 0.5)
			felled.material_override = bark_mat
			log_root.add_child(felled)

	# 2. Camp Pembalak yang Sudah Dikosongkan di samping jalur (z = -6.0)
	var camp_x: float = TerrainBuilder.ch2_trail_x(-6.0) + 9.5
	var camp_z: float = -6.0
	var camp_y: float = TerrainBuilder.height_at(camp_x, camp_z, true)
	var camp: Node3D = Node3D.new()
	camp.name = "AbandonedLoggerCamp"
	camp.position = Vector3(camp_x, camp_y, camp_z)
	log_root.add_child(camp)

	# 2 Tenda terpal pembalak lapuk (A-frame dengan tekstur Gemini camp_tarp.png)
	var tent_offsets: Array = [
		[Vector3(-2.6, 0.0, -3.2), 0.25],
		[Vector3(3.0, 0.0, 2.8), -0.45],
	]
	for t_idx: int in range(tent_offsets.size()):
		var t_pos: Vector3 = tent_offsets[t_idx][0] as Vector3
		var t_rot: float = float(tent_offsets[t_idx][1])
		var tent: Node3D = Node3D.new()
		tent.name = "LoggerTent_%d" % t_idx
		tent.position = t_pos
		tent.rotation.y = t_rot
		camp.add_child(tent)

		# Tiang penyangga & balok bubungan
		_spawn_box(tent, "PoleF", Vector3(0.0, 1.15, 1.85), Vector3(0.12, 2.3, 0.12), wood_mat, true)
		_spawn_box(tent, "PoleB", Vector3(0.0, 1.15, -1.85), Vector3(0.12, 2.3, 0.12), wood_mat, true)
		_spawn_box(tent, "Ridge", Vector3(0.0, 2.25, 0.0), Vector3(0.12, 0.12, 3.9), wood_mat, false)

		# Dua sisi atap terpal miring
		var left_tarp: MeshInstance3D = _spawn_box(tent, "TarpL", Vector3(-1.05, 1.25, 0.0), Vector3(2.55, 0.06, 3.95), tarp_mat, true)
		left_tarp.rotation.z = 0.72
		var right_tarp: MeshInstance3D = _spawn_box(tent, "TarpR", Vector3(1.05, 1.25, 0.0), Vector3(2.55, 0.06, 3.95), tarp_mat, true)
		right_tarp.rotation.z = -0.72

	# Tumpukan gelondongan kayu hasil tebangan siap angkut
	for row: int in range(2):
		for col: int in range(4 - row):
			var stack_mi: MeshInstance3D = MeshInstance3D.new()
			var sc: CylinderMesh = CylinderMesh.new()
			sc.top_radius = 0.28
			sc.bottom_radius = 0.30
			sc.height = 4.6
			sc.radial_segments = 8
			stack_mi.mesh = sc
			stack_mi.position = Vector3(-4.2 + float(col) * 0.62 + float(row) * 0.31, 0.30 + float(row) * 0.52, 3.6)
			stack_mi.rotation.x = PI * 0.5
			stack_mi.material_override = bark_mat
			camp.add_child(stack_mi)

	# Peti kayu kosong & bekas api unggun padam di tengah camp
	_spawn_box(camp, "SupplyCrate1", Vector3(2.2, 0.42, -2.5), Vector3(1.05, 0.84, 0.85), wood_mat, true)
	_spawn_box(camp, "SupplyCrate2", Vector3(3.3, 0.35, -1.9), Vector3(0.75, 0.70, 0.75), wood_mat, true)

	var ash_mat: StandardMaterial3D = StandardMaterial3D.new()
	ash_mat.albedo_color = Color(0.10, 0.09, 0.09)
	ash_mat.roughness = 0.96
	var fire_pit: MeshInstance3D = MeshInstance3D.new()
	var fp_c: CylinderMesh = CylinderMesh.new()
	fp_c.top_radius = 0.85
	fp_c.bottom_radius = 0.95
	fp_c.height = 0.16
	fp_c.radial_segments = 10
	fire_pit.mesh = fp_c
	fire_pit.position = Vector3(0.0, 0.08, 0.0)
	fire_pit.material_override = ash_mat
	camp.add_child(fire_pit)

	# Lentera camp yang masih menyala redup di atas tiang kayu
	_spawn_box(camp, "CampLanternPost", Vector3(-0.6, 1.35, -1.6), Vector3(0.14, 2.7, 0.14), wood_mat, true)
	_spawn_local_light(camp, "CampAbandonLight", Vector3(-0.6, 2.55, -1.6), Color(0.95, 0.62, 0.24), 1.65, 16.0)


static func _build_cave_labyrinth(parent: Node3D, cave_y: float, cave_mat: Material) -> void:
	var cave_root: Node3D = Node3D.new()
	cave_root.name = "CaveLabyrinth"
	parent.add_child(cave_root)

	# Fokus penuh ke interior gua yang berkelok-kelok & 100% solid (tanpa batu luar berlebihan & tanpa tembus!)
	# 1. Portal Mulut Gua Sederhana & Gelap (z = 81.2..83.2, bukaan lebar 7m di x = -3.5..+3.5)
	for seg_i: int in range(7):
		var t: float = float(seg_i) / 6.0
		var ang: float = t * PI
		var px: float = cos(ang) * 4.2
		var py: float = cave_y + sin(ang) * 4.1 + 0.6
		_spawn_rock_formation(
			cave_root, "PortalArch_%d" % seg_i,
			Vector3(px, py, 81.8),
			Vector3(2.1, 1.8, 2.4),
			Vector3(0.0, float(seg_i) * 0.2, ang - PI * 0.5),
			cave_mat, false
		)

	# 2. Lantai & Langit-Langit Penutup Interior Gua (z = 82..122, x = -16.5..+16.5)
	_spawn_box(cave_root, "CaveFloor", Vector3(0.0, cave_y - 0.12, 102.0), Vector3(34.0, 0.30, 41.0), cave_mat, false)
	_spawn_box(cave_root, "CaveCeilingMaster", Vector3(0.0, cave_y + 5.75, 102.0), Vector3(34.5, 1.8, 41.5), cave_mat, true)

	# 3. Dinding Keliling Gua 100% SOLID (StaticBody3D unscaled 1:1 + kontur batu interior)
	_spawn_cave_wall(cave_root, "CaveOuterL", Vector3(-16.5, cave_y + 2.9, 102.0), Vector3(2.2, 6.0, 41.0), cave_mat, true)
	_spawn_cave_wall(cave_root, "CaveOuterR", Vector3(16.5, cave_y + 2.9, 102.0), Vector3(2.2, 6.0, 41.0), cave_mat, true)
	_spawn_cave_wall(cave_root, "CaveOuterBack", Vector3(0.0, cave_y + 2.9, 122.0), Vector3(34.0, 6.0, 2.2), cave_mat, false)
	_spawn_cave_wall(cave_root, "CaveFrontL", Vector3(-10.0, cave_y + 2.9, 82.0), Vector3(13.0, 6.0, 2.2), cave_mat, false)
	_spawn_cave_wall(cave_root, "CaveFrontR", Vector3(10.0, cave_y + 2.9, 82.0), Vector3(13.0, 6.0, 2.2), cave_mat, false)

	# 4. Sekat Labirin Berkelok-Kelok Membingungkan (5+ belokan + 2 lorong buntu + ruang altar tersembunyi!)
	# Wall 1 (z = 88.0, x = -6..+15.5): memblokir jalan lurus & kanan -> memaksa belok KIRI ke barat!
	_spawn_cave_wall(cave_root, "MazeW1_EntryBlock", Vector3(4.75, cave_y + 2.9, 88.0), Vector3(21.5, 6.0, 2.0), cave_mat, false)
	# Wall 2 (z = 95.0, x = -15.5..-3.0): memblokir utara di barat -> memaksa belok KANAN menyusuri lorong tengah!
	_spawn_cave_wall(cave_root, "MazeW2_WestBlock", Vector3(-9.25, cave_y + 2.9, 95.0), Vector3(12.5, 6.0, 2.0), cave_mat, false)
	# Wall 3 (x = +3.5, z = 95.0..103.0): menciptakan simpang T (cabang kiri buntu, cabang timur jalan utama)
	_spawn_cave_wall(cave_root, "MazeW3_CenterSplit", Vector3(3.5, cave_y + 2.9, 99.0), Vector3(2.0, 6.0, 8.0), cave_mat, true)
	# Wall 4 (z = 102.5, x = -15.5..+4.5): menutup cabang kiri menjadi Lorong Buntu #1 di (-11.5, 99.0)
	_spawn_cave_wall(cave_root, "MazeW4_DeadEnd1", Vector3(-5.5, cave_y + 2.9, 102.5), Vector3(20.0, 6.0, 2.0), cave_mat, false)
	# Pilar Batu di Lorong Timur (x = +10.2, z = 98.5) agar lorong terasa sempit berliku
	_spawn_cave_wall(cave_root, "MazeEastPillar", Vector3(10.2, cave_y + 2.9, 98.5), Vector3(2.6, 6.0, 2.6), cave_mat, false)
	# Wall 5 (z = 110.0, x = +2.0..+15.5): memblokir utara di timur -> memaksa belok BARAT di z = 106.5!
	_spawn_cave_wall(cave_root, "MazeW5_EastBlock", Vector3(8.75, cave_y + 2.9, 110.0), Vector3(13.5, 6.0, 2.0), cave_mat, false)
	# Wall 6 (x = -4.5, z = 110.0..121.0): menciptakan simpang T kedua (barat = Buntu #2, utara x=-3.5..+2.0 = Ruang Altar!)
	_spawn_cave_wall(cave_root, "MazeW6_SanctumSplit", Vector3(-4.5, cave_y + 2.9, 115.5), Vector3(2.0, 6.0, 11.0), cave_mat, true)

	# 5. Rusuk Langit-Langit Batu & Detail Interior (Stalagmit + Stalaktit + Lengkung Lorong)
	for rib_i: int in range(6):
		var rz: float = 85.5 + float(rib_i) * 6.4
		_spawn_rock_formation(cave_root, "CeilingRib_%d" % rib_i, Vector3(0.0, cave_y + 4.85, rz), Vector3(31.0, 1.35, 2.0), Vector3(0.06, 0.03 * float(rib_i), 0.0), cave_mat, false)

	var interior_formations: Array = [
		Vector3(-3.8, cave_y, 84.8),
		Vector3(3.8, cave_y, 84.8),
		Vector3(-14.2, cave_y, 86.0),
		Vector3(-14.2, cave_y, 92.0),
		Vector3(0.0, cave_y, 90.2),
		Vector3(14.2, cave_y, 91.5),
		Vector3(14.2, cave_y, 105.5),
		Vector3(-13.8, cave_y, 99.0),
		Vector3(0.5, cave_y, 105.0),
		Vector3(-13.8, cave_y, 107.0),
		Vector3(-13.5, cave_y, 117.5),
		Vector3(6.2, cave_y, 114.0),
		Vector3(12.5, cave_y, 118.5),
		Vector3(-2.5, cave_y, 119.0),
	]
	for s_idx: int in range(interior_formations.size()):
		var sp: Vector3 = interior_formations[s_idx] as Vector3
		var st_mi: MeshInstance3D = MeshInstance3D.new()
		st_mi.name = "Stalagmite_%d" % s_idx
		var cone: CylinderMesh = CylinderMesh.new()
		cone.top_radius = 0.07
		cone.bottom_radius = 0.42 + float(s_idx % 3) * 0.14
		cone.height = 1.45 + float(s_idx % 3) * 0.65
		cone.radial_segments = 7
		st_mi.mesh = cone
		st_mi.position = sp + Vector3(0.0, cone.height * 0.45, 0.0)
		st_mi.material_override = cave_mat
		cave_root.add_child(st_mi)

		var top_mi: MeshInstance3D = MeshInstance3D.new()
		top_mi.name = "Stalactite_%d" % s_idx
		var tcone: CylinderMesh = CylinderMesh.new()
		tcone.top_radius = 0.34
		tcone.bottom_radius = 0.05
		tcone.height = 1.35 + float((s_idx + 1) % 3) * 0.55
		tcone.radial_segments = 7
		top_mi.mesh = tcone
		top_mi.position = sp + Vector3(0.18, 4.9 - tcone.height * 0.45, -0.18)
		top_mi.material_override = cave_mat
		cave_root.add_child(top_mi)

	# 6. Ruang Petilasan Dalam (z = 117.5) + Altar Batu Solid + Buku Log Terakhir Pak Darma
	_spawn_rock_formation(cave_root, "CaveAltar", Vector3(0.0, cave_y + 0.58, 117.5), Vector3(2.3, 1.20, 1.5), Vector3(0.0, 0.05, 0.0), cave_mat, true)
	_spawn_interactable(
		parent, "FinalLogObj", "Ambil Buku Log Terakhir Pak Darma", "ch2_final_log",
		Vector3(0.0, cave_y + 1.32, 117.5), Vector3(0.65, 0.25, 0.5),
		Color(0.84, 0.66, 0.34), "res://assets/models/darma_logbook.glb", true, true
	)
	_spawn_local_light(cave_root, "AltarGlow", Vector3(0.0, cave_y + 2.4, 117.0), Color(0.92, 0.26, 0.14), 2.8, 15.0)
	# Cahaya merah samar di kedua ujung buntu sebagai pengecoh atmosferik
	_spawn_local_light(cave_root, "DeadEndGlow1", Vector3(-11.5, cave_y + 1.9, 99.0), Color(0.80, 0.18, 0.12), 1.4, 10.0)
	_spawn_local_light(cave_root, "DeadEndGlow2", Vector3(-10.5, cave_y + 1.9, 117.0), Color(0.76, 0.20, 0.14), 1.3, 9.5)
	# Cahaya remang di simpang utama agar relief dinding batu gua terbaca
	_spawn_local_light(cave_root, "JunctionGlow1", Vector3(-10.5, cave_y + 2.8, 91.5), Color(0.32, 0.42, 0.48), 0.9, 11.0)
	_spawn_local_light(cave_root, "JunctionGlow2", Vector3(10.5, cave_y + 2.8, 106.5), Color(0.32, 0.42, 0.48), 0.9, 11.0)


static func _spawn_cave_wall(
	parent: Node3D,
	node_name: String,
	center: Vector3,
	size: Vector3,
	mat: Material,
	along_z: bool
) -> void:
	# 1) Inti dinding + StaticBody3D UNSCALED 1:1 -> 100% solid & tidak pernah bisa ditembus!
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)

	var core_mi: MeshInstance3D = MeshInstance3D.new()
	var core_bm: BoxMesh = BoxMesh.new()
	core_bm.size = size
	core_mi.mesh = core_bm
	core_mi.material_override = mat
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(core_mi)

	# 2) Tonjolan batu organik di sepanjang permukaan dinding agar terasa seperti gua alami (bukan tembok kotak rata)
	var span: float = size.z if along_z else size.x
	var bulge_count: int = clampi(int(span / 4.2), 2, 7)
	for bi: int in range(bulge_count):
		var frac: float = (float(bi) + 0.5) / float(bulge_count) - 0.5
		var offset_along: float = frac * (span * 0.86)
		var side_sign: float = 1.0 if (bi % 2 == 0) else -1.0
		var bulge_mi: MeshInstance3D = MeshInstance3D.new()
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = 0.52
		sp.height = 1.04
		sp.radial_segments = 8
		sp.rings = 5
		bulge_mi.mesh = sp
		if along_z:
			bulge_mi.position = Vector3(side_sign * (size.x * 0.36), -0.4 + float(bi % 3) * 0.45, offset_along)
			bulge_mi.scale = Vector3(size.x * 0.82, size.y * 0.92, 3.4)
		else:
			bulge_mi.position = Vector3(offset_along, -0.4 + float(bi % 3) * 0.45, side_sign * (size.z * 0.36))
			bulge_mi.scale = Vector3(3.4, size.y * 0.92, size.z * 0.82)
		bulge_mi.material_override = mat
		bulge_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(bulge_mi)

	parent.add_child(body)


static func _spawn_rock_formation(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	rot_rad: Vector3,
	mat: Material,
	with_collision: bool
) -> Node3D:
	# Wrapper unscaled agar StaticBody3D tidak pernah mewarisi non-uniform scale dari MeshInstance3D!
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation = rot_rad

	var mi: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.58
	sphere.height = 1.16
	sphere.radial_segments = 10
	sphere.rings = 6
	mi.mesh = sphere
	mi.scale = size
	mi.material_override = mat
	holder.add_child(mi)

	if with_collision:
		var body: StaticBody3D = StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs: CollisionShape3D = CollisionShape3D.new()
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = Vector3(size.x * 0.88, size.y * 0.94, size.z * 0.88)
		cs.shape = shape
		body.add_child(cs)
		holder.add_child(body)

	parent.add_child(holder)
	return holder


static func create_night_stalker() -> Node3D:
	var stalker: Node3D = _build_cave_guardian(Vector3(0.0, -50.0, 0.0))
	stalker.name = "NightGrassStalker"
	stalker.visible = false
	return stalker


static func _build_cave_guardian(start_pos: Vector3) -> Node3D:
	# Penunggu Gua bermata merah berjubah gelap compang-camping bertekstur Gemini (guardian_cloak.png)
	var guardian: Node3D = Node3D.new()
	guardian.name = "Ch2Guardian"
	guardian.position = start_pos

	var cloak_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/guardian_cloak.png", Color(0.45, 0.44, 0.46), 0.94, 0.95)
	var void_mat: StandardMaterial3D = StandardMaterial3D.new()
	void_mat.albedo_color = Color(0.015, 0.015, 0.02)
	void_mat.roughness = 0.98

	# Jubah utama mengerucut ke bawah + lapisan mantel bahu
	var robe: MeshInstance3D = MeshInstance3D.new()
	robe.name = "CloakBody"
	var robe_cyl: CylinderMesh = CylinderMesh.new()
	robe_cyl.top_radius = 0.28
	robe_cyl.bottom_radius = 0.62
	robe_cyl.height = 1.95
	robe_cyl.radial_segments = 12
	robe.mesh = robe_cyl
	robe.position = Vector3(0.0, -0.25, 0.0)
	robe.material_override = cloak_mat
	guardian.add_child(robe)

	var mantle: MeshInstance3D = MeshInstance3D.new()
	mantle.name = "CloakMantle"
	var m_sp: SphereMesh = SphereMesh.new()
	m_sp.radius = 0.48
	m_sp.height = 0.68
	m_sp.radial_segments = 10
	m_sp.rings = 6
	mantle.mesh = m_sp
	mantle.position = Vector3(0.0, 0.56, 0.02)
	mantle.scale = Vector3(1.18, 0.82, 0.88)
	mantle.material_override = cloak_mat
	guardian.add_child(mantle)

	# Tudung kepala lancip + wajah gelap kosong di dalamnya
	var hood: MeshInstance3D = MeshInstance3D.new()
	hood.name = "Hood"
	var h_cyl: CylinderMesh = CylinderMesh.new()
	h_cyl.top_radius = 0.05
	h_cyl.bottom_radius = 0.34
	h_cyl.height = 0.64
	h_cyl.radial_segments = 10
	hood.mesh = h_cyl
	hood.position = Vector3(0.0, 1.02, 0.03)
	hood.rotation_degrees.x = -12.0
	hood.material_override = cloak_mat
	guardian.add_child(hood)

	var face_void: MeshInstance3D = MeshInstance3D.new()
	face_void.name = "FaceVoid"
	var f_sp: SphereMesh = SphereMesh.new()
	f_sp.radius = 0.21
	f_sp.height = 0.44
	face_void.mesh = f_sp
	face_void.position = Vector3(0.0, 0.88, -0.10)
	face_void.material_override = void_mat
	guardian.add_child(face_void)

	# Lengan jubah menjuntai agak maju menggapai
	for side_s: float in [-1.0, 1.0]:
		var arm: MeshInstance3D = MeshInstance3D.new()
		arm.name = "Arm_%s" % ("L" if side_s < 0.0 else "R")
		var a_cyl: CylinderMesh = CylinderMesh.new()
		a_cyl.top_radius = 0.11
		a_cyl.bottom_radius = 0.16
		a_cyl.height = 0.92
		a_cyl.radial_segments = 8
		arm.mesh = a_cyl
		arm.position = Vector3(side_s * 0.46, 0.26, -0.22)
		arm.rotation_degrees = Vector3(32.0, 0.0, side_s * 14.0)
		arm.material_override = cloak_mat
		guardian.add_child(arm)

	# Sepasang mata merah menyala tajam + cahaya aura merah
	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.08, 0.05)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.06, 0.03)
	eye_mat.emission_energy_multiplier = 6.0
	for ex: float in [-0.085, 0.085]:
		var eye: MeshInstance3D = MeshInstance3D.new()
		var es: SphereMesh = SphereMesh.new()
		es.radius = 0.036
		es.height = 0.052
		eye.mesh = es
		eye.position = Vector3(ex, 0.90, -0.30)
		eye.material_override = eye_mat
		guardian.add_child(eye)

	var eye_light: OmniLight3D = OmniLight3D.new()
	eye_light.name = "GuardianRedAura"
	eye_light.position = Vector3(0.0, 0.90, -0.45)
	eye_light.light_color = Color(1.0, 0.10, 0.06)
	eye_light.light_energy = 1.65
	eye_light.omni_range = 8.0
	eye_light.shadow_enabled = false
	guardian.add_child(eye_light)

	return guardian


static func _build_pitched_roof(
	parent: Node3D,
	base_center: Vector3,
	width: float,
	length: float,
	ridge_height: float,
	roof_mat: Material,
	wood_mat: Material
) -> void:
	# Atap pelana 3D SOLID tebal (genteng tanah liat + papan segitiga gable tertutup penuh + lisplang + bubungan + ventilasi)
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var slope_len: float = sqrt(hw * hw + ridge_height * ridge_height) + 0.35
	var slope_ang: float = atan2(ridge_height, hw)
	var slab_thick: float = 0.20

	var left_slab: MeshInstance3D = _spawn_box(
		parent, "RoofSlabLeft",
		base_center + Vector3(-hw * 0.5, ridge_height * 0.5 + 0.04, 0.0),
		Vector3(slope_len, slab_thick, length + 0.24),
		roof_mat, false
	)
	left_slab.rotation.z = slope_ang

	var right_slab: MeshInstance3D = _spawn_box(
		parent, "RoofSlabRight",
		base_center + Vector3(hw * 0.5, ridge_height * 0.5 + 0.04, 0.0),
		Vector3(slope_len, slab_thick, length + 0.24),
		roof_mat, false
	)
	right_slab.rotation.z = -slope_ang

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g_hw: float = hw - 0.18
	var g_h: float = ridge_height - 0.06
	var g_thick: float = 0.24
	for z_sign: float in [1.0, -1.0]:
		var z_out: float = z_sign * (hl - 0.28)
		var z_in: float = z_out - z_sign * g_thick
		var a_out: Vector3 = Vector3(-g_hw, -0.05, z_out)
		var b_out: Vector3 = Vector3(g_hw, -0.05, z_out)
		var c_out: Vector3 = Vector3(0.0, g_h, z_out)
		var a_in: Vector3 = Vector3(-g_hw, -0.05, z_in)
		var b_in: Vector3 = Vector3(g_hw, -0.05, z_in)
		var c_in: Vector3 = Vector3(0.0, g_h, z_in)
		var tris: Array = [
			[a_out, c_out, b_out, Vector3(0, 0, z_sign)],
			[a_out, b_out, c_out, Vector3(0, 0, -z_sign)],
			[a_in, b_in, c_in, Vector3(0, 0, -z_sign)],
			[a_in, c_in, b_in, Vector3(0, 0, z_sign)],
		]
		for t: Array in tris:
			var n: Vector3 = t[3] as Vector3
			for idx_v: int in range(3):
				var v: Vector3 = t[idx_v] as Vector3
				st.set_normal(n)
				st.set_uv(Vector2(v.x * 0.32, v.y * 0.32))
				st.add_vertex(v)
	st.generate_tangents()
	var gable_mi: MeshInstance3D = MeshInstance3D.new()
	gable_mi.name = "RoofGables"
	gable_mi.position = base_center
	gable_mi.mesh = st.commit()
	gable_mi.material_override = wood_mat
	parent.add_child(gable_mi)

	_spawn_box(parent, "RoofRidge", base_center + Vector3(0.0, ridge_height + 0.14, 0.0), Vector3(0.30, 0.24, length + 0.32), wood_mat, false)
	_spawn_box(parent, "EavesFasciaL", base_center + Vector3(-hw - 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "EavesFasciaR", base_center + Vector3(hw + 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieFront", base_center + Vector3(0.0, -0.04, hl - 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieBack", base_center + Vector3(0.0, -0.04, -hl + 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	if width > 5.0:
		_spawn_box(parent, "AtticVentFrame", base_center + Vector3(0.0, ridge_height * 0.44, hl - 0.16), Vector3(1.15, 0.62, 0.14), wood_mat, false)


static func _spawn_walkable_ramp(
	parent: Node3D,
	node_name: String,
	bottom_pos: Vector3,
	top_pos: Vector3,
	width: float
) -> void:
	var hw: float = width * 0.5
	var pts: PackedVector3Array = PackedVector3Array([
		Vector3(bottom_pos.x - hw, bottom_pos.y, bottom_pos.z),
		Vector3(bottom_pos.x + hw, bottom_pos.y, bottom_pos.z),
		Vector3(top_pos.x - hw, top_pos.y, top_pos.z),
		Vector3(top_pos.x + hw, top_pos.y, top_pos.z),
		Vector3(top_pos.x - hw, bottom_pos.y, top_pos.z),
		Vector3(top_pos.x + hw, bottom_pos.y, top_pos.z),
	])
	var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	shape.points = pts
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	parent.add_child(body)


static func _spawn_hinged_door(
	parent: Node3D,
	node_name: String,
	label: String,
	hinge_pos: Vector3,
	width: float,
	height: float,
	base_yaw: float,
	open_deg: float,
	door_mat: Material,
	frame_mat: Material
) -> void:
	var frame_root: Node3D = Node3D.new()
	frame_root.name = node_name + "_Frame"
	frame_root.position = hinge_pos
	frame_root.rotation.y = base_yaw
	parent.add_child(frame_root)

	var pivot: Node3D = Node3D.new()
	pivot.name = "Pivot"
	frame_root.add_child(pivot)

	var door: DoorInteractable = DoorInteractable.new()
	door.name = node_name
	door.prompt_label = label
	door.open_angle_deg = open_deg
	door.position = Vector3(width * 0.5, height * 0.5, 0.0)
	pivot.add_child(door)
	door.pivot_node_path = door.get_path_to(pivot)

	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(width - 0.06, height - 0.04, 0.08)
	mi.mesh = bm
	mi.material_override = door_mat
	door.add_child(mi)

	var knob_mat: StandardMaterial3D = StandardMaterial3D.new()
	knob_mat.albedo_color = Color(0.84, 0.68, 0.28)
	knob_mat.metallic = 0.7
	knob_mat.roughness = 0.3
	var knob: MeshInstance3D = MeshInstance3D.new()
	var ks: SphereMesh = SphereMesh.new()
	ks.radius = 0.05
	ks.height = 0.1
	knob.mesh = ks
	knob.position = Vector3(width * 0.38, -0.05, 0.06)
	knob.material_override = knob_mat
	door.add_child(knob)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(width, height, 0.22)
	cs.shape = shape
	door.add_child(cs)

	_spawn_box(frame_root, "JambL", Vector3(-0.04, height * 0.5, 0.0), Vector3(0.08, height, 0.28), frame_mat, false)
	_spawn_box(frame_root, "JambR", Vector3(width + 0.04, height * 0.5, 0.0), Vector3(0.08, height, 0.28), frame_mat, false)


static func _spawn_framed_window(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	width: float,
	height: float,
	yaw_rad: float,
	wood_mat: Material,
	glass_mat: Material
) -> void:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation.y = yaw_rad
	parent.add_child(root)

	_spawn_box(root, "Glass", Vector3(0.0, 0.0, 0.0), Vector3(width - 0.14, height - 0.14, 0.04), glass_mat, false)
	_spawn_box(root, "FrameT", Vector3(0.0, height * 0.5, 0.0), Vector3(width, 0.10, 0.12), wood_mat, false)
	_spawn_box(root, "FrameB", Vector3(0.0, -height * 0.5, 0.0), Vector3(width + 0.12, 0.12, 0.18), wood_mat, false)
	_spawn_box(root, "FrameL", Vector3(-width * 0.5, 0.0, 0.0), Vector3(0.10, height, 0.12), wood_mat, false)
	_spawn_box(root, "FrameR", Vector3(width * 0.5, 0.0, 0.0), Vector3(0.10, height, 0.12), wood_mat, false)
	_spawn_box(root, "MullionV", Vector3(0.0, 0.0, 0.02), Vector3(0.06, height - 0.1, 0.06), wood_mat, false)


static func _triplanar_mat(tex_path: String, tint: Color, roughness: float, uv_scale: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = ResourceLoader.load(tex_path) as Texture2D
	var normal_path: String = tex_path.get_basename() + "_normal.png"
	if ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_scale = 0.88
		mat.normal_texture = ResourceLoader.load(normal_path) as Texture2D
	return mat


static func _spawn_invisible_collider(parent: Node3D, node_name: String, pos: Vector3, size: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	parent.add_child(body)


static func _spawn_wooden_chair(
	parent: Node3D,
	prefix: String,
	floor_pos: Vector3,
	yaw_rad: float,
	seat_mat: Material,
	frame_mat: Material
) -> Node3D:
	# Kursi kayu jati + anyaman rotan dengan 4 kaki menapak lantai, palang penguat, dudukan, dan sandaran utuh
	var root: Node3D = Node3D.new()
	root.name = prefix
	root.position = floor_pos
	root.rotation.y = yaw_rad
	parent.add_child(root)

	# 4 Kaki kursi menyentuh lantai (y = 0.0..0.44)
	for lx: float in [-0.185, 0.185]:
		for lz: float in [-0.185, 0.185]:
			_spawn_box(root, "%s_Leg_%d_%d" % [prefix, int(lx * 100), int(lz * 100)], Vector3(lx, 0.22, lz), Vector3(0.048, 0.44, 0.048), frame_mat, false)

	# Palang penguat bawah (stretchers) & rangka dudukan (apron)
	_spawn_box(root, prefix + "_StretcherL", Vector3(-0.185, 0.14, 0.0), Vector3(0.032, 0.035, 0.34), frame_mat, false)
	_spawn_box(root, prefix + "_StretcherR", Vector3(0.185, 0.14, 0.0), Vector3(0.032, 0.035, 0.34), frame_mat, false)
	_spawn_box(root, prefix + "_StretcherB", Vector3(0.0, 0.14, -0.185), Vector3(0.34, 0.035, 0.032), frame_mat, false)
	_spawn_box(root, prefix + "_Apron", Vector3(0.0, 0.40, 0.0), Vector3(0.38, 0.055, 0.38), frame_mat, false)

	# Dudukan kursi (kayu + anyaman rotan)
	_spawn_box(root, prefix + "_Seat", Vector3(0.0, 0.45, 0.0), Vector3(0.45, 0.046, 0.45), seat_mat, true)

	# Tiang sandaran belakang (di sisi -Z agar kursi menghadap +Z)
	_spawn_box(root, prefix + "_BackPostL", Vector3(-0.185, 0.72, -0.195), Vector3(0.046, 0.54, 0.046), frame_mat, false)
	_spawn_box(root, prefix + "_BackPostR", Vector3(0.185, 0.72, -0.195), Vector3(0.046, 0.54, 0.046), frame_mat, false)
	_spawn_box(root, prefix + "_BackTopRail", Vector3(0.0, 0.96, -0.195), Vector3(0.42, 0.065, 0.048), frame_mat, false)
	_spawn_box(root, prefix + "_BackPanel", Vector3(0.0, 0.74, -0.195), Vector3(0.34, 0.34, 0.032), seat_mat, false)
	return root


static func _build_detailed_bedroom(
	parent: Node3D,
	fy: float,
	table_wood_mat: Material,
	kitchen_cab_mat: Material,
	house_lights: Array[OmniLight3D]
) -> void:
	var mattress_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_mattress.png", Color(0.96, 0.94, 0.90), 0.92, 0.72)
	var blanket_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_blanket.png", Color(0.96, 0.94, 0.90), 0.90, 0.85)
	var pillow_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_pillow.png", Color(0.97, 0.95, 0.92), 0.90, 1.05)

	var wardrobe_front_mat: StandardMaterial3D = StandardMaterial3D.new()
	wardrobe_front_mat.albedo_color = Color(0.96, 0.94, 0.90)
	wardrobe_front_mat.roughness = 0.74
	if ResourceLoader.exists("res://assets/textures/bedroom_wardrobe_front.png"):
		wardrobe_front_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_wardrobe_front.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_wardrobe_front_normal.png"):
		wardrobe_front_mat.normal_enabled = true
		wardrobe_front_mat.normal_scale = 0.95
		wardrobe_front_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_wardrobe_front_normal.png") as Texture2D

	var nightstand_front_mat: StandardMaterial3D = StandardMaterial3D.new()
	nightstand_front_mat.albedo_color = Color(0.96, 0.94, 0.90)
	nightstand_front_mat.roughness = 0.74
	if ResourceLoader.exists("res://assets/textures/bedroom_nightstand_front.png"):
		nightstand_front_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_nightstand_front.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_nightstand_front_normal.png"):
		nightstand_front_mat.normal_enabled = true
		nightstand_front_mat.normal_scale = 0.95
		nightstand_front_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_nightstand_front_normal.png") as Texture2D

	var rug_mat: StandardMaterial3D = StandardMaterial3D.new()
	rug_mat.albedo_color = Color(0.96, 0.94, 0.90)
	rug_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/bedroom_rug.png"):
		rug_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_rug.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_rug_normal.png"):
		rug_mat.normal_enabled = true
		rug_mat.normal_scale = 0.90
		rug_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_rug_normal.png") as Texture2D

	var lamp_shade_mat: StandardMaterial3D = StandardMaterial3D.new()
	lamp_shade_mat.albedo_color = Color(0.95, 0.86, 0.68)
	lamp_shade_mat.roughness = 0.85
	lamp_shade_mat.emission_enabled = true
	lamp_shade_mat.emission = Color(0.96, 0.72, 0.36)
	lamp_shade_mat.emission_energy_multiplier = 0.55

	var brass_mat: StandardMaterial3D = StandardMaterial3D.new()
	brass_mat.albedo_color = Color(0.58, 0.45, 0.24)
	brass_mat.metallic = 0.65
	brass_mat.roughness = 0.42

	# 1) Ranjang Kayu Jati + 4 Kaki + Headboard Berpanel + Kasur Kapuk + Selimut Kotak + Bantal & Guling
	for bx: float in [2.80, 4.10]:
		for bz: float in [-1.28, 0.78]:
			_spawn_box(parent, "BedLeg_%d_%d" % [int(bx * 100), int(bz * 100)], Vector3(bx, fy + 0.14, bz), Vector3(0.08, 0.28, 0.08), table_wood_mat, false)
	_spawn_box(parent, "BedFrame", Vector3(3.45, fy + 0.30, -0.25), Vector3(1.44, 0.16, 2.16), table_wood_mat, true)
	_spawn_box(parent, "BedFootboard", Vector3(3.45, fy + 0.38, 0.82), Vector3(1.46, 0.52, 0.08), table_wood_mat, false)
	_spawn_box(parent, "BedHeadboard", Vector3(3.45, fy + 0.68, -1.36), Vector3(1.46, 1.24, 0.10), table_wood_mat, true)
	_spawn_box(parent, "BedHeadboardCap", Vector3(3.45, fy + 1.32, -1.36), Vector3(1.54, 0.07, 0.14), table_wood_mat, false)
	_spawn_box(parent, "BedMattress", Vector3(3.45, fy + 0.49, -0.25), Vector3(1.34, 0.22, 2.04), mattress_mat, true)

	# Selimut tenun kotak-kotak terlipat rapi menutup separuh bawah kasur
	_spawn_box(parent, "BedBlanketTop", Vector3(3.45, fy + 0.618, 0.19), Vector3(1.38, 0.042, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketSideL", Vector3(2.76, fy + 0.51, 0.19), Vector3(0.035, 0.21, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketSideR", Vector3(4.14, fy + 0.51, 0.19), Vector3(0.035, 0.21, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketFold", Vector3(3.45, fy + 0.642, -0.35), Vector3(1.38, 0.035, 0.14), blanket_mat, false)

	# Bantal kepala & guling khas kamar Indonesia
	_spawn_box(parent, "BedPillow", Vector3(3.38, fy + 0.66, -1.00), Vector3(0.76, 0.14, 0.40), pillow_mat, false)
	var bolster: MeshInstance3D = MeshInstance3D.new()
	bolster.name = "BedBolster"
	bolster.position = Vector3(3.84, fy + 0.69, -0.24)
	bolster.rotation_degrees.x = 90.0
	var bm: CylinderMesh = CylinderMesh.new()
	bm.top_radius = 0.105
	bm.bottom_radius = 0.105
	bm.height = 0.86
	bm.radial_segments = 14
	bolster.mesh = bm
	bolster.material_override = pillow_mat
	parent.add_child(bolster)

	# 2) Lemari Pakaian Kayu Jati 2 Pintu (menghadap -Z ke dalam kamar)
	_spawn_box(parent, "Wardrobe", Vector3(2.55, fy + 1.00, 3.30), Vector3(1.12, 1.96, 0.56), kitchen_cab_mat, true)
	_spawn_box(parent, "WardrobePlinth", Vector3(2.55, fy + 0.05, 3.30), Vector3(1.16, 0.10, 0.60), table_wood_mat, false)
	_spawn_box(parent, "WardrobeCrown", Vector3(2.55, fy + 2.02, 3.30), Vector3(1.20, 0.08, 0.62), table_wood_mat, false)
	var w_front: MeshInstance3D = MeshInstance3D.new()
	w_front.name = "WardrobeFrontPanel"
	w_front.position = Vector3(2.55, fy + 1.02, 3.016)
	w_front.rotation_degrees.y = 180.0
	var wq: QuadMesh = QuadMesh.new()
	wq.size = Vector2(1.06, 1.84)
	w_front.mesh = wq
	w_front.material_override = wardrobe_front_mat
	parent.add_child(w_front)

	# 3) Nakas 2 Laci + Lampu Meja Kamar Hangat (menghadap -Z ke dalam kamar)
	_spawn_box(parent, "Nightstand", Vector3(3.78, fy + 0.32, 2.98), Vector3(0.76, 0.64, 0.66), table_wood_mat, true)
	_spawn_box(parent, "NightstandTop", Vector3(3.78, fy + 0.665, 2.98), Vector3(0.82, 0.05, 0.72), table_wood_mat, false)
	var n_front: MeshInstance3D = MeshInstance3D.new()
	n_front.name = "NightstandFrontPanel"
	n_front.position = Vector3(3.78, fy + 0.32, 2.646)
	n_front.rotation_degrees.y = 180.0
	var nq: QuadMesh = QuadMesh.new()
	nq.size = Vector2(0.70, 0.56)
	n_front.mesh = nq
	n_front.material_override = nightstand_front_mat
	parent.add_child(n_front)

	# Lampu meja antik di atas nakas (digeser sedikit agar sobekan kertas di depan-kiri terlihat jelas!)
	var lamp_base: MeshInstance3D = MeshInstance3D.new()
	lamp_base.name = "BedroomLampBase"
	lamp_base.position = Vector3(3.96, fy + 0.715, 3.12)
	var lbm: CylinderMesh = CylinderMesh.new()
	lbm.top_radius = 0.065
	lbm.bottom_radius = 0.085
	lbm.height = 0.05
	lbm.radial_segments = 14
	lamp_base.mesh = lbm
	lamp_base.material_override = table_wood_mat
	parent.add_child(lamp_base)

	var lamp_stem: MeshInstance3D = MeshInstance3D.new()
	lamp_stem.name = "BedroomLampStem"
	lamp_stem.position = Vector3(3.96, fy + 0.82, 3.12)
	var lsm: CylinderMesh = CylinderMesh.new()
	lsm.top_radius = 0.014
	lsm.bottom_radius = 0.018
	lsm.height = 0.18
	lsm.radial_segments = 10
	lamp_stem.mesh = lsm
	lamp_stem.material_override = brass_mat
	parent.add_child(lamp_stem)

	var lamp_shade: MeshInstance3D = MeshInstance3D.new()
	lamp_shade.name = "BedroomLampShade"
	lamp_shade.position = Vector3(3.96, fy + 0.96, 3.12)
	var lshm: CylinderMesh = CylinderMesh.new()
	lshm.top_radius = 0.085
	lshm.bottom_radius = 0.155
	lshm.height = 0.19
	lshm.radial_segments = 16
	lamp_shade.mesh = lshm
	lamp_shade.material_override = lamp_shade_mat
	parent.add_child(lamp_shade)

	# Sobekan kertas catatan di atas permukaan nakas (y = fy + 0.695, menapak rapi, tekstur RGBA alpha-scissor)
	var note_mesh: MeshInstance3D = MeshInstance3D.new()
	note_mesh.name = "TornNoteMesh"
	var note_plane: PlaneMesh = PlaneMesh.new()
	note_plane.size = Vector2(0.30, 0.36)
	note_mesh.mesh = note_plane
	note_mesh.position = Vector3(3.62, fy + 0.695, 2.86)
	note_mesh.rotation_degrees = Vector3(0.0, 158.0, 0.0)
	var note_mat: StandardMaterial3D = StandardMaterial3D.new()
	note_mat.roughness = 0.92
	note_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/torn_note_nakas.png"):
		note_mat.albedo_texture = ResourceLoader.load("res://assets/textures/torn_note_nakas.png") as Texture2D
		note_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		note_mat.alpha_scissor_threshold = 0.35
	else:
		note_mat.albedo_color = Color(0.86, 0.78, 0.58)
	note_mesh.material_override = note_mat
	parent.add_child(note_mesh)

	house_lights.append(_spawn_local_light(parent, "BedroomLampLight", Vector3(3.86, fy + 1.15, 2.95), Color(1.0, 0.78, 0.46), 1.35, 8.0))

	# 4) Tikar Pandan Anyaman di Lantai Samping Ranjang
	var rug: MeshInstance3D = MeshInstance3D.new()
	rug.name = "BedroomRug"
	rug.position = Vector3(2.12, fy + 0.014, 0.25)
	var rpm: PlaneMesh = PlaneMesh.new()
	rpm.size = Vector2(1.45, 2.10)
	rug.mesh = rpm
	rug.material_override = rug_mat
	parent.add_child(rug)


static func _build_detailed_kitchen(
	parent: Node3D,
	fy: float,
	kitchen_tile_mat: Material,
	kitchen_cab_mat: Material,
	table_wood_mat: Material,
	chair_rattan_mat: Material
) -> void:
	# Material logam dapur: bodi kompor, stainless wastafel/teko, besi tungku, dan tabung gas melon 3kg
	var stove_chassis_mat: StandardMaterial3D = StandardMaterial3D.new()
	stove_chassis_mat.albedo_color = Color(0.24, 0.26, 0.28)
	stove_chassis_mat.metallic = 0.55
	stove_chassis_mat.roughness = 0.42

	var stove_top_mat: StandardMaterial3D = StandardMaterial3D.new()
	stove_top_mat.albedo_color = Color(1.0, 1.0, 1.0)
	stove_top_mat.metallic = 0.42
	stove_top_mat.roughness = 0.36
	if ResourceLoader.exists("res://assets/textures/kitchen_stove_top.png"):
		stove_top_mat.albedo_texture = ResourceLoader.load("res://assets/textures/kitchen_stove_top.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/kitchen_stove_top_normal.png"):
		stove_top_mat.normal_enabled = true
		stove_top_mat.normal_scale = 0.95
		stove_top_mat.normal_texture = ResourceLoader.load("res://assets/textures/kitchen_stove_top_normal.png") as Texture2D

	var cast_iron_mat: StandardMaterial3D = StandardMaterial3D.new()
	cast_iron_mat.albedo_color = Color(0.11, 0.11, 0.12)
	cast_iron_mat.metallic = 0.65
	cast_iron_mat.roughness = 0.62

	var steel_mat: StandardMaterial3D = StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.76, 0.79, 0.81)
	steel_mat.metallic = 0.78
	steel_mat.roughness = 0.26

	var lpg_green_mat: StandardMaterial3D = StandardMaterial3D.new()
	lpg_green_mat.albedo_color = Color(0.42, 0.66, 0.38)
	lpg_green_mat.metallic = 0.26
	lpg_green_mat.roughness = 0.46

	var ceramic_mat: StandardMaterial3D = StandardMaterial3D.new()
	ceramic_mat.albedo_color = Color(0.88, 0.85, 0.78)
	ceramic_mat.roughness = 0.34

	# 1) Meja Dapur Kiri (Kabinet kayu + Top meja keramik Gemini + Backsplash keramik)
	_spawn_box(parent, "KitchenCounterLBase", Vector3(-2.85, fy + 0.42, -4.60), Vector3(2.32, 0.84, 0.78), kitchen_cab_mat, true)
	_spawn_box(parent, "KitchenCounterLTop", Vector3(-2.85, fy + 0.87, -4.58), Vector3(2.40, 0.06, 0.86), kitchen_tile_mat, true)
	_spawn_box(parent, "KitchenBacksplashL", Vector3(-2.85, fy + 1.24, -5.04), Vector3(2.38, 0.68, 0.05), kitchen_tile_mat, false)

	# 2) Kompor Gas 2 Tungku Detail (Tekstur Gemini 1-to-1 + 3D Tungku, Knob Putar & Teko Aluminium)
	var stove_pos: Vector3 = Vector3(-2.55, fy + 0.90, -4.56)
	_spawn_box(parent, "StoveChassis", stove_pos + Vector3(0.0, 0.055, 0.0), Vector3(0.84, 0.11, 0.48), stove_chassis_mat, false)
	var stove_plate: MeshInstance3D = MeshInstance3D.new()
	stove_plate.name = "StoveBurnerPlate"
	stove_plate.position = stove_pos + Vector3(0.0, 0.112, 0.0)
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(0.82, 0.46)
	stove_plate.mesh = pm
	stove_plate.material_override = stove_top_mat
	parent.add_child(stove_plate)

	# 3D Cincin tungku & knob depan kompor
	for bx: float in [-0.21, 0.21]:
		var grate: MeshInstance3D = MeshInstance3D.new()
		grate.name = "StoveBurnerRing_%d" % int(bx * 100)
		grate.position = stove_pos + Vector3(bx, 0.122, -0.01)
		var cy: CylinderMesh = CylinderMesh.new()
		cy.top_radius = 0.095
		cy.bottom_radius = 0.105
		cy.height = 0.022
		cy.radial_segments = 16
		grate.mesh = cy
		grate.material_override = cast_iron_mat
		parent.add_child(grate)

		var knob: MeshInstance3D = MeshInstance3D.new()
		knob.name = "StoveKnob_%d" % int(bx * 100)
		knob.position = stove_pos + Vector3(bx, 0.055, 0.248)
		knob.rotation_degrees.x = 90.0
		var km: CylinderMesh = CylinderMesh.new()
		km.top_radius = 0.024
		km.bottom_radius = 0.028
		km.height = 0.026
		km.radial_segments = 12
		knob.mesh = km
		knob.material_override = cast_iron_mat
		parent.add_child(knob)

	# Teko / Panci aluminium di atas tungku kiri
	var kettle: MeshInstance3D = MeshInstance3D.new()
	kettle.name = "KitchenKettle"
	kettle.position = stove_pos + Vector3(-0.21, 0.21, -0.01)
	var ket_m: CylinderMesh = CylinderMesh.new()
	ket_m.top_radius = 0.088
	ket_m.bottom_radius = 0.105
	ket_m.height = 0.16
	ket_m.radial_segments = 16
	kettle.mesh = ket_m
	kettle.material_override = steel_mat
	parent.add_child(kettle)
	_spawn_box(parent, "KitchenKettleHandle", stove_pos + Vector3(-0.21, 0.305, -0.01), Vector3(0.14, 0.022, 0.024), cast_iron_mat, false)

	# Tabung Gas LPG 3kg hijau khas Indonesia di samping kiri kompor
	var lpg: MeshInstance3D = MeshInstance3D.new()
	lpg.name = "LpgCylinder"
	lpg.position = Vector3(-1.42, fy + 0.22, -4.65)
	var lpg_m: CylinderMesh = CylinderMesh.new()
	lpg_m.top_radius = 0.135
	lpg_m.bottom_radius = 0.135
	lpg_m.height = 0.42
	lpg_m.radial_segments = 16
	lpg.mesh = lpg_m
	lpg.material_override = lpg_green_mat
	parent.add_child(lpg)
	var lpg_collar: MeshInstance3D = MeshInstance3D.new()
	lpg_collar.name = "LpgCollar"
	lpg_collar.position = Vector3(-1.42, fy + 0.45, -4.65)
	var col_m: CylinderMesh = CylinderMesh.new()
	col_m.top_radius = 0.085
	col_m.bottom_radius = 0.095
	col_m.height = 0.07
	col_m.radial_segments = 14
	lpg_collar.mesh = col_m
	lpg_collar.material_override = lpg_green_mat
	parent.add_child(lpg_collar)

	# 3) Meja Dapur Kanan + Wastafel Stainless + Keran Air + Backsplash
	_spawn_box(parent, "KitchenCounterRBase", Vector3(2.85, fy + 0.42, -4.60), Vector3(2.32, 0.84, 0.78), kitchen_cab_mat, true)
	_spawn_box(parent, "KitchenCounterRTop", Vector3(2.85, fy + 0.87, -4.58), Vector3(2.40, 0.06, 0.86), kitchen_tile_mat, true)
	_spawn_box(parent, "KitchenBacksplashR", Vector3(2.85, fy + 1.24, -5.04), Vector3(2.38, 0.68, 0.05), kitchen_tile_mat, false)
	_spawn_box(parent, "KitchenSinkRim", Vector3(2.65, fy + 0.905, -4.58), Vector3(0.70, 0.025, 0.50), steel_mat, false)
	_spawn_box(parent, "KitchenSinkBasin", Vector3(2.65, fy + 0.908, -4.58), Vector3(0.58, 0.028, 0.38), cast_iron_mat, false)
	_spawn_box(parent, "KitchenFaucetStem", Vector3(2.65, fy + 1.04, -4.84), Vector3(0.032, 0.24, 0.032), steel_mat, false)
	_spawn_box(parent, "KitchenFaucetSpout", Vector3(2.65, fy + 1.15, -4.74), Vector3(0.032, 0.032, 0.20), steel_mat, false)

	# 4) Rak Dinding Dapur dengan Gelas, Piring & Stoples Bumbu
	_spawn_box(parent, "KitchenShelfL", Vector3(-2.85, fy + 1.66, -4.90), Vector3(1.85, 0.055, 0.28), table_wood_mat, false)
	_spawn_box(parent, "KitchenShelfR", Vector3(2.85, fy + 1.66, -4.90), Vector3(1.85, 0.055, 0.28), table_wood_mat, false)
	for sx: float in [-3.45, -3.18, -2.90, 2.35, 2.68]:
		var jar: MeshInstance3D = MeshInstance3D.new()
		jar.name = "KitchenJar_%d" % int(sx * 100)
		jar.position = Vector3(sx, fy + 1.76, -4.88)
		var jm: CylinderMesh = CylinderMesh.new()
		jm.top_radius = 0.055
		jm.bottom_radius = 0.055
		jm.height = 0.14
		jm.radial_segments = 12
		jar.mesh = jm
		jar.material_override = ceramic_mat
		parent.add_child(jar)
	# Tumpukan piring di rak kanan
	for p_i: int in range(3):
		var plate: MeshInstance3D = MeshInstance3D.new()
		plate.name = "KitchenPlate_%d" % p_i
		plate.position = Vector3(3.25, fy + 1.70 + float(p_i) * 0.022, -4.88)
		var plm: CylinderMesh = CylinderMesh.new()
		plm.top_radius = 0.12
		plm.bottom_radius = 0.09
		plm.height = 0.018
		plm.radial_segments = 14
		plate.mesh = plm
		plate.material_override = ceramic_mat
		parent.add_child(plate)

	# 5) Meja Makan Dapur + 2 Kursi Kayu Berkaki 4 (Tekstur Gemini)
	_spawn_box(parent, "DiningTableTop", Vector3(-3.25, fy + 0.74, -2.50), Vector3(1.18, 0.07, 0.76), table_wood_mat, true)
	_spawn_box(parent, "DiningTableApron", Vector3(-3.25, fy + 0.65, -2.50), Vector3(1.08, 0.10, 0.66), table_wood_mat, false)
	for dx_t: float in [-3.76, -2.74]:
		for dz_t: float in [-2.82, -2.18]:
			_spawn_box(parent, "DiningLeg_%d_%d" % [int(dx_t * 100), int(dz_t * 100)], Vector3(dx_t, fy + 0.37, dz_t), Vector3(0.065, 0.74, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "DiningChair1", Vector3(-3.25, fy, -3.12), 0.0, chair_rattan_mat, table_wood_mat)
	_spawn_wooden_chair(parent, "DiningChair2", Vector3(-2.32, fy, -2.50), -PI * 0.5, chair_rattan_mat, table_wood_mat)


static func _spawn_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	mat: Material,
	with_collision: bool
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	parent.add_child(mi)

	if with_collision:
		var body: StaticBody3D = StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs: CollisionShape3D = CollisionShape3D.new()
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		mi.add_child(body)
	return mi


static func _spawn_local_light(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	color: Color,
	energy: float,
	omni_range: float
) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.name = node_name
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = omni_range
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 12.0
	parent.add_child(light)
	return light


static func _try_spawn_glb(parent: Node3D, path: String, pos: Vector3, scale_vec: Vector3, yaw_rad: float) -> bool:
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	var res: Resource = ResourceLoader.load(path)
	if res is PackedScene:
		var inst: Node = (res as PackedScene).instantiate()
		if inst is Node3D:
			var n3d: Node3D = inst as Node3D
			n3d.position = pos
			n3d.scale = scale_vec
			n3d.rotation.y = yaw_rad
			parent.add_child(n3d)
			return true
		inst.queue_free()
	return false


static func _spawn_interactable(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	pos: Vector3,
	box_size: Vector3,
	fallback_color: Color,
	glb_path: String,
	one_shot: bool,
	disappear: bool
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = one_shot
	obj.disappear_on_use = disappear
	obj.interact_radius = maxf(3.4, box_size.length() * 0.85)
	obj.position = pos

	var loaded_glb: bool = _try_spawn_glb(obj, glb_path, Vector3(0.0, -box_size.y * 0.45, 0.0), Vector3.ONE, 0.0)
	if not loaded_glb:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = box_size
		mi.mesh = bm
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = fallback_color
		mat.roughness = 0.72
		mi.material_override = mat
		obj.add_child(mi)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size * 1.25
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func _spawn_invisible_interactable(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	pos: Vector3,
	box_size: Vector3,
	one_shot: bool,
	disappear: bool
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = one_shot
	obj.disappear_on_use = disappear
	obj.interact_radius = maxf(3.8, box_size.length() * 0.85)
	obj.position = pos

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func _spawn_fallen_chop_log(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	pos: Vector3,
	rot_y_deg: float,
	bark_mat: Material
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = true
	obj.disappear_on_use = true
	obj.interact_radius = 4.2
	obj.position = pos + Vector3(0.0, 0.28, 0.0)
	obj.rotation_degrees = Vector3(0.0, rot_y_deg, 0.0)

	var trunk: MeshInstance3D = MeshInstance3D.new()
	trunk.name = "LogTrunk"
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.29
	cyl.height = 3.1
	cyl.radial_segments = 10
	trunk.mesh = cyl
	trunk.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	trunk.material_override = bark_mat
	obj.add_child(trunk)

	var branch: MeshInstance3D = MeshInstance3D.new()
	branch.name = "LogBranchStub"
	var bcyl: CylinderMesh = CylinderMesh.new()
	bcyl.top_radius = 0.07
	bcyl.bottom_radius = 0.12
	bcyl.height = 0.95
	bcyl.radial_segments = 7
	branch.mesh = bcyl
	branch.position = Vector3(0.45, 0.22, 0.25)
	branch.rotation_degrees = Vector3(36.0, 22.0, -30.0)
	branch.material_override = bark_mat
	obj.add_child(branch)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(3.15, 0.65, 0.72)
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func _spawn_detailed_patok(
	parent: Node3D,
	idx: int,
	ground_pos: Vector3,
	base_mat: Material,
	body_mat: Material,
	red_mat: Material,
	wood_mat: Material
) -> Node3D:
	var patok: Interactable = Interactable.new()
	patok.name = "Patok_%d" % idx
	patok.prompt_label = "Periksa Patok Batas #%d" % (idx + 1)
	patok.action_id = "patok_%d" % idx
	patok.one_shot = true
	patok.disappear_on_use = false
	patok.interact_radius = 3.5
	patok.position = ground_pos

	_spawn_box(patok, "Plinth", Vector3(0.0, 0.16, 0.0), Vector3(0.68, 0.32, 0.68), base_mat, false)
	_spawn_box(patok, "Pillar", Vector3(0.0, 0.86, 0.0), Vector3(0.38, 1.15, 0.38), body_mat, false)
	_spawn_box(patok, "RedBand", Vector3(0.0, 1.54, 0.0), Vector3(0.41, 0.24, 0.41), red_mat, false)
	_spawn_box(patok, "Cap", Vector3(0.0, 1.70, 0.0), Vector3(0.34, 0.10, 0.34), base_mat, false)
	_spawn_box(patok, "SignBoard", Vector3(0.0, 1.18, 0.22), Vector3(0.54, 0.28, 0.06), wood_mat, false)

	# Detail cakaran dalam (EVENT-GATED: tersembunyi di Hari 1, baru muncul saat event Hari 2 aktif!)
	var claw_group: Node3D = Node3D.new()
	claw_group.name = "ClawMarksGroup"
	claw_group.visible = QuestManager.is_patok_claw_event_active()
	patok.add_child(claw_group)

	var claw_mat: StandardMaterial3D = StandardMaterial3D.new()
	claw_mat.roughness = 0.88
	claw_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/patok_claw_marks.png"):
		claw_mat.albedo_texture = ResourceLoader.load("res://assets/textures/patok_claw_marks.png") as Texture2D
		claw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		claw_mat.alpha_scissor_threshold = 0.25
	else:
		claw_mat.albedo_color = Color(0.10, 0.06, 0.04)

	# Decal cakaran pada papan kayu depan & tiang bawah + sisi samping
	var sign_claw: MeshInstance3D = MeshInstance3D.new()
	var sq: QuadMesh = QuadMesh.new()
	sq.size = Vector2(0.50, 0.30)
	sign_claw.mesh = sq
	sign_claw.position = Vector3(0.0, 1.18, 0.258)
	sign_claw.material_override = claw_mat
	claw_group.add_child(sign_claw)

	var pillar_claw: MeshInstance3D = MeshInstance3D.new()
	var pq: QuadMesh = QuadMesh.new()
	pq.size = Vector2(0.36, 0.52)
	pillar_claw.mesh = pq
	pillar_claw.position = Vector3(0.0, 0.72, 0.198)
	pillar_claw.material_override = claw_mat
	claw_group.add_child(pillar_claw)

	var side_claw: MeshInstance3D = MeshInstance3D.new()
	var side_q: QuadMesh = QuadMesh.new()
	side_q.size = Vector2(0.34, 0.44)
	side_claw.mesh = side_q
	side_claw.position = Vector3(0.198, 0.80, 0.0)
	side_claw.rotation_degrees.y = 90.0
	side_claw.material_override = claw_mat
	claw_group.add_child(side_claw)

	# Serpihan kayu terkelupas tipis + sobekan kain seragam Polhut di dasar patok
	for si: int in range(3):
		var sp: MeshInstance3D = _spawn_box(
			claw_group, "ClawSplinter_%d" % si,
			Vector3(-0.09 + float(si) * 0.09, 0.80 - float(si) * 0.04, 0.200),
			Vector3(0.016, 0.09, 0.014), wood_mat, false
		)
		sp.rotation_degrees = Vector3(-8.0, 0.0, 32.0)
	var cloth_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.14, 0.25, 0.14)
	cloth_mat.roughness = 0.94
	var cloth: MeshInstance3D = _spawn_box(claw_group, "UniformShred", Vector3(0.16, 0.34, 0.22), Vector3(0.14, 0.03, 0.16), cloth_mat, false)
	cloth.rotation_degrees = Vector3(8.0, 22.0, -14.0)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(0.85, 1.85, 0.85)
	cs.shape = shape
	cs.position = Vector3(0.0, 0.9, 0.0)
	patok.add_child(cs)
	parent.add_child(patok)
	return claw_group


static func _spawn_cardboard_parcel(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	ground_pos: Vector3
) -> Interactable:
	# Kardus paket logistik 3D realistis bertekstur Gemini (menggantikan kotak keris)
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = true
	obj.disappear_on_use = true
	obj.interact_radius = 3.6
	obj.position = ground_pos

	var box_mat: StandardMaterial3D = StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.96, 0.94, 0.90)
	box_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/supply_cardboard.png"):
		box_mat.albedo_texture = ResourceLoader.load("res://assets/textures/supply_cardboard.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/supply_cardboard_normal.png"):
		box_mat.normal_enabled = true
		box_mat.normal_scale = 0.85
		box_mat.normal_texture = ResourceLoader.load("res://assets/textures/supply_cardboard_normal.png") as Texture2D

	var tape_mat: StandardMaterial3D = StandardMaterial3D.new()
	tape_mat.albedo_color = Color(0.76, 0.61, 0.36)
	tape_mat.roughness = 0.42

	var label_mat: StandardMaterial3D = StandardMaterial3D.new()
	label_mat.albedo_color = Color(0.92, 0.90, 0.84)
	label_mat.roughness = 0.85

	# Badan kardus utama menapak rata di tanah (tanpa melayang)
	_spawn_box(obj, "ParcelBody", Vector3(0.0, 0.30, 0.0), Vector3(0.84, 0.60, 0.62), box_mat, false)
	# Lipatan tutup atas kardus + lakban cokelat melintang + stiker resi pengiriman
	_spawn_box(obj, "ParcelFlapL", Vector3(0.0, 0.61, -0.155), Vector3(0.85, 0.025, 0.30), box_mat, false)
	_spawn_box(obj, "ParcelFlapR", Vector3(0.0, 0.61, 0.155), Vector3(0.85, 0.025, 0.30), box_mat, false)
	_spawn_box(obj, "ParcelTapeTop", Vector3(0.0, 0.628, 0.0), Vector3(0.86, 0.012, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelTapeSideL", Vector3(-0.425, 0.50, 0.0), Vector3(0.012, 0.24, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelTapeSideR", Vector3(0.425, 0.50, 0.0), Vector3(0.012, 0.24, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelShippingLabel", Vector3(0.20, 0.626, 0.17), Vector3(0.24, 0.008, 0.16), label_mat, false)
	# Kardus kecil kedua miring di sebelahnya agar tampak seperti drop logistik asli
	var sub_box: MeshInstance3D = _spawn_box(obj, "ParcelSubBox", Vector3(-0.62, 0.19, 0.22), Vector3(0.44, 0.38, 0.38), box_mat, false)
	sub_box.rotation_degrees.y = 18.0

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.5, 0.85, 1.0)
	cs.shape = shape
	cs.position = Vector3(-0.15, 0.42, 0.05)
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


# ==============================================================================
# CHAPTER 3: DESA KOSONG DUKUH SELA (4 NPC RIGGED MIXAMO GLB)
# ==============================================================================


static func _make_mat(albedo_path: String, normal_path: String, tint: Color, rough: float, metal: float, uv_scale: Vector3) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	mat.metallic = metal
	mat.uv1_scale = uv_scale
	if not albedo_path.is_empty() and ResourceLoader.exists(albedo_path):
		mat.albedo_texture = ResourceLoader.load(albedo_path) as Texture2D
	if not normal_path.is_empty() and ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_scale = 0.75
		mat.normal_texture = ResourceLoader.load(normal_path) as Texture2D
	return mat


static func _attach_npc_marker(npc_holder: Node3D, npc_id: String, height: float = 2.18) -> NpcMarker:
	var marker: NpcMarker = NpcMarker.new()
	marker.name = "QuestMarker"
	marker.npc_id = npc_id
	marker.base_height = height
	npc_holder.add_child(marker)
	return marker


static func _spawn_animated_npc(
	parent: Node3D,
	node_name: String,
	glb_path: String,
	pos: Vector3,
	yaw_deg: float,
	default_anim: String,
	prompt_text: String,
	action_id: String,
	scale_factor: float = 1.0,
	marker_npc_id: String = ""
) -> Dictionary:
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation_degrees.y = yaw_deg
	parent.add_child(holder)

	var anim_player: AnimationPlayer = null
	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
		if packed != null:
			var model: Node3D = packed.instantiate() as Node3D
			if model != null:
				model.name = "Model"
				model.scale = Vector3.ONE * scale_factor
				holder.add_child(model)
				anim_player = _find_animation_player(model)
				if anim_player != null:
					play_npc_animation(anim_player, default_anim)

	var interactable: Interactable = Interactable.new()
	interactable.name = node_name + "_Interact"
	interactable.prompt_label = prompt_text
	interactable.action_id = action_id
	interactable.one_shot = (action_id != "ch3_confront_hendra")
	interactable.disappear_on_use = false
	interactable.interact_radius = 3.8
	holder.add_child(interactable)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.85
	cs.shape = cap
	cs.position = Vector3(0.0, 0.95, 0.0)
	interactable.add_child(cs)

	var marker: NpcMarker = null
	if not marker_npc_id.is_empty():
		marker = _attach_npc_marker(holder, marker_npc_id, 2.16 * scale_factor)

	return {
		"node": holder,
		"anim": anim_player,
		"interact": interactable,
		"marker": marker,
	}


static func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c: Node in root.get_children():
		var found: AnimationPlayer = _find_animation_player(c)
		if found != null:
			return found
	return null


static func play_npc_animation(anim_player: AnimationPlayer, preferred: String) -> void:
	if anim_player == null:
		return
	var anim_list: PackedStringArray = anim_player.get_animation_list()
	if anim_list.is_empty():
		return
	var chosen: String = ""
	for a: String in anim_list:
		if a.to_lower() == preferred.to_lower():
			chosen = a
			break
	if chosen.is_empty():
		for a: String in anim_list:
			if a.to_lower().contains(preferred.to_lower()):
				chosen = a
				break
	if chosen.is_empty():
		chosen = anim_list[0]
	var anim_res: Animation = anim_player.get_animation(chosen)
	if anim_res != null:
		anim_res.loop_mode = Animation.LOOP_LINEAR
	if anim_player.current_animation != chosen:
		anim_player.play(chosen, 0.25)


static func _build_village_house(parent: Node3D, node_name: String, pos: Vector3, yaw_deg: float, wood_mat: Material, plaster_mat: Material, roof_mat: Material) -> void:
	var h: Node3D = Node3D.new()
	h.name = node_name
	h.position = pos
	h.rotation_degrees.y = yaw_deg
	parent.add_child(h)

	# Pondasi & lantai kayu
	_spawn_box(h, "Foundation", Vector3(0.0, 0.25, 0.0), Vector3(6.6, 0.5, 5.4), plaster_mat, true)
	# Dinding sederhana solid
	_spawn_box(h, "Walls", Vector3(0.0, 1.9, 0.0), Vector3(6.2, 2.8, 5.0), wood_mat, true)
	# Pintu kayu gelap & bingkai jendela
	var dark_mat: StandardMaterial3D = StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.10, 0.08, 0.07)
	dark_mat.roughness = 0.90
	_spawn_box(h, "DoorFrame", Vector3(0.0, 1.45, 2.52), Vector3(1.15, 2.1, 0.12), dark_mat, false)
	_spawn_box(h, "WindowL", Vector3(-1.85, 1.75, 2.52), Vector3(0.95, 0.95, 0.10), dark_mat, false)
	_spawn_box(h, "WindowR", Vector3(1.85, 1.75, 2.52), Vector3(0.95, 0.95, 0.10), dark_mat, false)
	# Atap limas miring
	var roof_l: MeshInstance3D = _spawn_box(h, "RoofL", Vector3(0.0, 3.95, -1.5), Vector3(7.2, 0.22, 3.9), roof_mat, false)
	roof_l.rotation_degrees.x = -26.0
	var roof_r: MeshInstance3D = _spawn_box(h, "RoofR", Vector3(0.0, 3.95, 1.5), Vector3(7.2, 0.22, 3.9), roof_mat, false)
	roof_r.rotation_degrees.x = 26.0
	# Lentera redup di teras rumah
	_spawn_local_light(h, "HouseLantern", Vector3(0.0, 2.5, 3.1), Color(1.0, 0.72, 0.36), 1.35, 11.0)


static func build_chapter_3(parent: Node3D) -> Dictionary:
	var result: Dictionary = {
		"house_lights": [],
		"npcs": {},
	}

	var wood_mat: StandardMaterial3D = _make_mat("res://assets/textures/village_wood_aged.png", "", Color(0.76, 0.70, 0.62), 0.90, 0.0, Vector3(2.5, 2.0, 1.0))
	var bark_mat: StandardMaterial3D = _make_mat("res://assets/textures/mossy_bark.png", "res://assets/textures/mossy_bark_normal.png", Color(0.62, 0.56, 0.48), 0.94, 0.0, Vector3(2.0, 2.0, 1.0))
	var plaster_mat: StandardMaterial3D = _make_mat("res://assets/textures/village_house_wall.png", "", Color(0.78, 0.76, 0.72), 0.92, 0.0, Vector3(2.5, 1.8, 1.0))
	var roof_mat: StandardMaterial3D = _make_mat("res://assets/textures/house_roof_tile.png", "res://assets/textures/house_roof_tile_normal.png", Color(0.72, 0.42, 0.34), 0.88, 0.0, Vector3(4.0, 3.0, 1.0))

	# 1) Balai Desa Kosong Dukuh Sela (pendopo terbuka dengan 4 tiang & lampu minyak)
	var balai: Node3D = Node3D.new()
	balai.name = "BalaiDesaDukuhSela"
	balai.position = Vector3(0.0, TerrainBuilder.height_at(0.0, 2.0, false), 2.0)
	parent.add_child(balai)
	_spawn_box(balai, "Floor", Vector3(0.0, 0.12, 0.0), Vector3(8.5, 0.28, 7.5), plaster_mat, true)
	for px: float in [-3.7, 3.7]:
		for pz: float in [-3.2, 3.2]:
			_spawn_box(balai, "Pillar_%.0f_%.0f" % [px, pz], Vector3(px, 1.9, pz), Vector3(0.32, 3.4, 0.32), bark_mat, true)
	var broof_l: MeshInstance3D = _spawn_box(balai, "BalaiRoofL", Vector3(0.0, 4.1, -2.0), Vector3(9.6, 0.24, 5.2), roof_mat, false)
	broof_l.rotation_degrees.x = -24.0
	var broof_r: MeshInstance3D = _spawn_box(balai, "BalaiRoofR", Vector3(0.0, 4.1, 2.0), Vector3(9.6, 0.24, 5.2), roof_mat, false)
	broof_r.rotation_degrees.x = 24.0
	var balai_light: OmniLight3D = _spawn_local_light(balai, "BalaiLantern", Vector3(0.0, 3.0, 0.0), Color(1.0, 0.78, 0.42), 2.4, 18.0)
	result["house_lights"].append(balai_light)

	# 2) Tiga rumah kayu warga Dukuh Sela mengelilingi pelataran
	_build_village_house(parent, "RumahWargaBarat", Vector3(-11.5, TerrainBuilder.height_at(-11.5, 0.0, false), 0.0), 90.0, wood_mat, plaster_mat, roof_mat)
	_build_village_house(parent, "RumahWargaTimur", Vector3(11.5, TerrainBuilder.height_at(11.5, 3.0, false), 3.0), -90.0, wood_mat, plaster_mat, roof_mat)
	_build_village_house(parent, "RumahWargaUtaraBarat", Vector3(-9.5, TerrainBuilder.height_at(-9.5, -13.0, false), -13.0), 25.0, wood_mat, plaster_mat, roof_mat)

	# Tumpukan kayu pembalakan di timur (lokasi Jaka)
	var log_pile: Node3D = Node3D.new()
	log_pile.name = "TumpukanKayuJaka"
	log_pile.position = Vector3(8.2, TerrainBuilder.height_at(8.2, 8.5, false), 8.5)
	parent.add_child(log_pile)
	for li: int in range(3):
		var l_cyl: MeshInstance3D = _spawn_box(log_pile, "Log_%d" % li, Vector3(0.0, 0.22 + float(li) * 0.22, float(li) * 0.35), Vector3(2.8, 0.38, 0.38), bark_mat, true)
		l_cyl.rotation_degrees.y = 14.0 + float(li) * 5.0

	# 3) Gerbang Segel Utara (lokasi Pak Darma)
	var gate_n: Node3D = Node3D.new()
	gate_n.name = "GerbangSegelUtara"
	gate_n.position = Vector3(0.0, TerrainBuilder.height_at(0.0, -18.5, false), -18.5)
	parent.add_child(gate_n)
	_spawn_box(gate_n, "PillarL", Vector3(-2.6, 2.2, 0.0), Vector3(0.55, 4.4, 0.55), bark_mat, true)
	_spawn_box(gate_n, "PillarR", Vector3(2.6, 2.2, 0.0), Vector3(0.55, 4.4, 0.55), bark_mat, true)
	_spawn_box(gate_n, "CrossBeam", Vector3(0.0, 4.15, 0.0), Vector3(6.2, 0.48, 0.60), wood_mat, false)
	_spawn_local_light(gate_n, "SealLantern", Vector3(0.0, 3.6, 0.4), Color(0.95, 0.34, 0.26), 1.9, 15.0)

	# 4) Gerbang Selatan Desa (lokasi masuk Bima & kedatangan Pak Hendra)
	var gate_s: Node3D = Node3D.new()
	gate_s.name = "GerbangSelatanDesa"
	gate_s.position = Vector3(0.0, TerrainBuilder.height_at(0.0, 19.5, false), 19.5)
	parent.add_child(gate_s)
	_spawn_box(gate_s, "PillarL", Vector3(-2.8, 2.0, 0.0), Vector3(0.48, 4.0, 0.48), bark_mat, true)
	_spawn_box(gate_s, "PillarR", Vector3(2.8, 2.0, 0.0), Vector3(0.48, 4.0, 0.48), bark_mat, true)
	_spawn_box(gate_s, "CrossBeam", Vector3(0.0, 3.85, 0.0), Vector3(6.4, 0.42, 0.52), wood_mat, false)
	_spawn_local_light(gate_s, "SouthLantern", Vector3(0.0, 3.3, -0.4), Color(1.0, 0.72, 0.35), 1.5, 14.0)

	# 5) Spawn Keempat NPC Rigged Mixamo (GLB) dengan animasi masing-masing!
	var npcs: Dictionary = {}

	var sari_pos: Vector3 = Vector3(-2.8, TerrainBuilder.height_at(-2.8, 3.6, false), 3.6)
	npcs["sari"] = _spawn_animated_npc(
		parent, "NPC_Sari", "res://assets/models/npcs/npc_sari.glb",
		sari_pos, 35.0,
		"talking" if QuestManager.ch3_talked_sari else "nervously_look_around",
		"Bicara dengan Sari", "ch3_talk_sari", 0.96, "sari"
	)

	var jaka_pos: Vector3 = Vector3(6.0, TerrainBuilder.height_at(6.0, 7.2, false), 7.2)
	npcs["jaka"] = _spawn_animated_npc(
		parent, "NPC_Jaka", "res://assets/models/npcs/npc_jaka.glb",
		jaka_pos, -125.0,
		"standing_arguing" if QuestManager.ch3_talked_jaka else "injured_idle",
		"Bicara dengan Jaka", "ch3_talk_jaka", 0.98, "jaka"
	)

	var darma_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, -15.5, false), -15.5)
	npcs["darma"] = _spawn_animated_npc(
		parent, "NPC_PakDarma", "res://assets/models/npcs/npc_pak_darma.glb",
		darma_pos, 0.0,
		"yelling" if QuestManager.ch3_confronted_darma else "idle",
		"Hadapi Pak Darma", "ch3_confront_darma", 1.0, "pak_darma"
	)

	var hendra_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, 15.8, false), 15.8)
	npcs["hendra"] = _spawn_animated_npc(
		parent, "NPC_PakHendra", "res://assets/models/npcs/npc_pak_hendra.glb",
		hendra_pos, 180.0,
		"pointing",
		"Hadapi Pak Hendra (Keputusan Akhir)", "ch3_confront_hendra", 1.0, "pak_hendra_ch3"
	)
	var hendra_node: Node3D = npcs["hendra"].get("node", null) as Node3D
	if hendra_node != null:
		hendra_node.visible = QuestManager.ch3_confronted_darma

	result["npcs"] = npcs
	return result


static func _build_bus_stop_shelter(parent: Node3D) -> void:
	# Halte Desa / Bus Stop di seberang selatan jalan aspal (z = 58.6), menghadap utara ke jalan & pos
	var shelter: Node3D = Node3D.new()
	shelter.name = "HalteDesaBusStop"
	var hx: float = -2.2
	var hz: float = 58.6
	shelter.position = Vector3(hx, TerrainBuilder.height_at(hx, hz, false), hz)
	parent.add_child(shelter)

	var metal_mat: StandardMaterial3D = _make_mat("res://assets/textures/rusted_metal.png", "res://assets/textures/rusted_metal_normal.png", Color(0.24, 0.34, 0.28), 0.72, 0.45, Vector3(2.0, 2.0, 1.0))
	var wood_mat: StandardMaterial3D = _make_mat("res://assets/textures/village_wood_aged.png", "", Color(0.68, 0.56, 0.44), 0.88, 0.0, Vector3(2.0, 1.5, 1.0))
	var conc_mat: StandardMaterial3D = _make_mat("res://assets/textures/weathered_wall.png", "res://assets/textures/weathered_wall_normal.png", Color(0.62, 0.62, 0.58), 0.94, 0.0, Vector3(2.5, 1.0, 1.0))
	var sign_mat: StandardMaterial3D = StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.95, 0.95, 0.92)
	sign_mat.roughness = 0.65
	if ResourceLoader.exists("res://assets/textures/bus_stop_sign.png"):
		sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bus_stop_sign.png") as Texture2D

	# Lantai beton halte
	_spawn_box(shelter, "BasePad", Vector3(0.0, 0.08, 0.0), Vector3(4.6, 0.16, 2.4), conc_mat, true)
	# 4 tiang besi hijau tua
	for px: float in [-2.05, 2.05]:
		for pz: float in [-0.95, 0.95]:
			_spawn_box(shelter, "Post_%.1f_%.1f" % [px, pz], Vector3(px, 1.38, pz), Vector3(0.12, 2.6, 0.12), metal_mat, true)
	# Dinding belakang halte
	_spawn_box(shelter, "BackWall", Vector3(0.0, 1.30, 0.95), Vector3(4.1, 2.25, 0.10), metal_mat, true)
	# Bangku kayu tunggu penumpang
	_spawn_box(shelter, "BenchSeat", Vector3(0.0, 0.56, 0.48), Vector3(3.4, 0.09, 0.52), wood_mat, true)
	_spawn_box(shelter, "BenchLegL", Vector3(-1.35, 0.34, 0.48), Vector3(0.12, 0.40, 0.42), metal_mat, false)
	_spawn_box(shelter, "BenchLegR", Vector3(1.35, 0.34, 0.48), Vector3(0.12, 0.40, 0.42), metal_mat, false)
	# Atap seng miring
	var roof: MeshInstance3D = _spawn_box(shelter, "Roof", Vector3(0.0, 2.74, -0.05), Vector3(4.9, 0.12, 2.85), metal_mat, false)
	roof.rotation_degrees.x = -7.0
	# Papan nama HALTE DESA SEKTOR IV - WONO PETENG (pakai QuadMesh agar UV 0..1 utuh tanpa terpotong!)
	_spawn_box(shelter, "SignBoardFrame", Vector3(0.0, 3.24, -1.32), Vector3(3.15, 1.72, 0.10), metal_mat, false)
	for side_idx: int in range(2):
		var q_mi: MeshInstance3D = MeshInstance3D.new()
		q_mi.name = "SignFront_%d" % side_idx
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(2.96, 1.62)
		q_mi.mesh = qm
		q_mi.position = Vector3(0.0, 3.24, -1.38 if side_idx == 0 else -1.26)
		q_mi.rotation_degrees.y = 180.0 if side_idx == 0 else 0.0
		q_mi.material_override = sign_mat
		shelter.add_child(q_mi)
	# Tiang rambu bis kecil di samping kanan halte
	_spawn_box(shelter, "BusPole", Vector3(2.75, 1.45, -0.75), Vector3(0.09, 2.9, 0.09), metal_mat, true)
	_spawn_box(shelter, "PoleSignFrame", Vector3(2.75, 2.68, -0.75), Vector3(1.16, 0.68, 0.06), metal_mat, false)
	for p_side: int in range(2):
		var pq_mi: MeshInstance3D = MeshInstance3D.new()
		pq_mi.name = "PoleSignFront_%d" % p_side
		var pqm: QuadMesh = QuadMesh.new()
		pqm.size = Vector2(1.08, 0.60)
		pq_mi.mesh = pqm
		pq_mi.position = Vector3(2.75, 2.68, -0.79 if p_side == 0 else -0.71)
		pq_mi.rotation_degrees.y = 180.0 if p_side == 0 else 0.0
		pq_mi.material_override = sign_mat
		shelter.add_child(pq_mi)
	# Lampu halte redup hangat
	_spawn_local_light(shelter, "HalteLight", Vector3(0.0, 2.48, -0.15), Color(1.0, 0.80, 0.48), 1.35, 10.5)
