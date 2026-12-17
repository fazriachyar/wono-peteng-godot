class_name WorldBuilder
extends RefCounted

# Membangun Pos Pengawasan Sektor IV multi-ruangan penuh detail (Beranda, Ruang Jaga, Ruang Arsip,
# Kamar Tidur, Dapur Belakang, Atap Limasan, Pintu Engsel Animasi, Jalan Aspal Berkontur + Tiang Listrik)
# serta Chapter 2 (Hutan Larangan, Kamp Pembalak, Gua Petilasan Batu, Penjaga Hutan).


static func build_chapter_1(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	# 1. Jalan Raya Aspal Berkontur (mengikuti tinggi tanah + 0.14m agar TIDAK PERNAH tenggelam!)
	_build_asphalt_highway(parent)

	# 2. Rumah Dinas Pos Pengawasan Sektor IV (Multi-Ruangan, Triplanar Crisp Textures)
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var wall_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.96, 0.95, 0.92), 0.90, 0.36)
	var wall_inner_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_int.png", Color(0.92, 0.90, 0.85), 0.88, 0.42)
	var wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/wood_teak.png", Color(0.86, 0.78, 0.68), 0.84, 0.52)
	var aged_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wood_beam.png", Color(0.92, 0.88, 0.82), 0.86, 0.45)
	var door_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_door_wood.png", Color(0.76, 0.62, 0.48), 0.82, 0.55)
	var floor_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/heritage_tile.png", Color(0.90, 0.88, 0.84), 0.76, 0.55)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.96, 0.94, 0.90), 0.86, 0.42)
	var concrete_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.76, 0.76, 0.72), 0.93, 0.48)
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

	# 3) Pintu Berengsel Animasi (Pintu Utama, Pintu Belakang, Pintu Ruang Arsip, Pintu Kamar Tidur)
	_spawn_hinged_door(parent, "MainDoor", "Pintu Utama", Vector3(-0.72, fy, 3.8), 1.44, 2.32, 0.0, -95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BackDoor", "Pintu Belakang", Vector3(-0.64, fy, -5.2), 1.28, 2.30, 0.0, 95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "ArchiveDoor", "Pintu Ruang Arsip", Vector3(-1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, 92.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BedroomDoor", "Pintu Kamar Tidur", Vector3(1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, -92.0, door_mat, wood_mat)

	# 4) Jendela Berbingkai Kayu + Kaca (offset aman anti z-fighting)
	_spawn_framed_window(parent, "WinFrontL", Vector3(-2.9, fy + 1.75, 3.96), 1.5, 1.25, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinFrontR", Vector3(2.9, fy + 1.75, 3.96), 1.5, 1.25, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinLeft1", Vector3(-4.56, fy + 1.75, 1.2), 1.6, 1.25, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinRight1", Vector3(4.56, fy + 1.75, 1.2), 1.6, 1.25, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinBackL", Vector3(-2.8, fy + 1.75, -5.36), 1.4, 1.15, 0.0, wood_mat, glass_mat)

	# 5) Beranda Depan (Tiang kayu, pagar beranda, lisplang)
	for px: float in [-4.2, -1.6, 1.6, 4.2]:
		_spawn_box(parent, "PorchCol_%d" % int(px * 10), Vector3(px, fy + 1.65, 5.45), Vector3(0.22, 3.3, 0.22), wood_mat, true)
	_spawn_box(parent, "PorchRailL", Vector3(-2.9, fy + 0.92, 5.45), Vector3(2.6, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchRailR", Vector3(2.9, fy + 0.92, 5.45), Vector3(2.6, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchBeamFront", Vector3(0.0, fy + 3.22, 5.45), Vector3(8.8, 0.26, 0.26), aged_wood_mat, false)

	# 6) Plafon Kayu Interior + Atap Pelana Limasan Bertingkat (Bukan Kotak Datar!)
	_spawn_box(parent, "Ceiling", Vector3(0.0, fy + 3.36, 0.15), Vector3(9.1, 0.16, 11.1), aged_wood_mat, true)
	_build_pitched_roof(parent, Vector3(0.0, fy + 3.44, 0.15), 10.6, 12.2, 2.35, roof_mat, wood_mat)

	# === PERABOTAN & DETAIL SETIAP RUANGAN (TATA LETAK RAPI, JALUR TENGAH 100% TERBUKA!) ===
	# 1) Lorong Tengah / Ruang Jaga (x = -1.5..+1.5):
	#    Meja Jaga dirapatkan menempel dinding kiri depan (x = -1.08, z = 2.55) agar jalur tengah lebar (2.2m)
	#    lurus tak terhalang dari Pintu Utama ke Dapur & Pintu Belakang! (Tanpa kipas berdiri.)
	_spawn_box(parent, "DutyDeskTop", Vector3(-1.08, fy + 0.76, 2.55), Vector3(0.76, 0.07, 1.48), wood_mat, true)
	for lx: float in [-1.40, -0.76]:
		for lz: float in [1.88, 3.22]:
			_spawn_box(parent, "DutyLeg_%d_%d" % [int(lx * 100), int(lz * 100)], Vector3(lx, fy + 0.38, lz), Vector3(0.07, 0.76, 0.07), aged_wood_mat, false)
	# Kursi jaga diselipkan rapi di sisi meja (tidak mengganggu lorong)
	_spawn_box(parent, "DutyChairSeat", Vector3(-0.56, fy + 0.44, 2.55), Vector3(0.44, 0.06, 0.44), wood_mat, false)
	_spawn_box(parent, "DutyChairBack", Vector3(-0.37, fy + 0.72, 2.55), Vector3(0.06, 0.52, 0.44), aged_wood_mat, false)
	# Papan jadwal piket menempel rapi di dinding kanan lorong
	_spawn_box(parent, "HallNoticeBoard", Vector3(1.46, fy + 1.75, 2.65), Vector3(0.06, 0.95, 1.35), aged_wood_mat, false)

	# 2) Ruang Arsip Kiri (x = -4.28..-1.70, z = -1.50..+3.68, pintu di x = -1.6, z = 0.85):
	#    Meja Arsip menempel dinding depan bawah jendela, Rak Buku menempel dinding kiri belakang
	_spawn_box(parent, "ArchiveDeskTop", Vector3(-3.05, fy + 0.76, 3.05), Vector3(1.55, 0.07, 0.82), wood_mat, true)
	for ax: float in [-3.76, -2.34]:
		for az: float in [2.70, 3.40]:
			_spawn_box(parent, "ArchiveLeg_%d_%d" % [int(ax * 100), int(az * 100)], Vector3(ax, fy + 0.38, az), Vector3(0.07, 0.76, 0.07), aged_wood_mat, false)
	_spawn_box(parent, "ArchiveChairSeat", Vector3(-3.05, fy + 0.44, 2.40), Vector3(0.44, 0.06, 0.44), wood_mat, false)
	_spawn_box(parent, "ArchiveChairBack", Vector3(-3.05, fy + 0.72, 2.21), Vector3(0.44, 0.52, 0.06), aged_wood_mat, false)
	_try_spawn_glb(parent, "res://assets/models/archive_bookshelf.glb", Vector3(-3.88, fy, -0.55), Vector3.ONE, PI * 0.5)
	_spawn_box(parent, "MapBoard", Vector3(-3.00, fy + 1.85, -1.46), Vector3(1.6, 1.1, 0.06), aged_wood_mat, false)

	# 3) Kamar Tidur Kanan (x = +1.70..+4.28, z = -1.50..+3.68, pintu di x = +1.6, z = 0.85):
	#    Ranjang dirapatkan ke sudut kanan-belakang, lemari menempel dinding depan, nakas di sudut kanan-depan
	var mattress_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/fabric_canvas.png", Color(0.78, 0.75, 0.68), 0.94, 0.85)
	var pillow_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/fabric_canvas.png", Color(0.92, 0.90, 0.85), 0.92, 1.10)
	_spawn_box(parent, "BedFrame", Vector3(3.45, fy + 0.24, -0.25), Vector3(1.42, 0.32, 2.15), wood_mat, true)
	_spawn_box(parent, "BedMattress", Vector3(3.45, fy + 0.48, -0.25), Vector3(1.34, 0.22, 2.05), mattress_mat, true)
	_spawn_box(parent, "BedPillow", Vector3(3.45, fy + 0.64, -1.02), Vector3(0.88, 0.14, 0.40), pillow_mat, false)
	_spawn_box(parent, "BedHeadboard", Vector3(3.45, fy + 0.68, -1.36), Vector3(1.46, 1.25, 0.12), aged_wood_mat, true)
	_spawn_box(parent, "Nightstand", Vector3(3.78, fy + 0.34, 2.98), Vector3(0.76, 0.68, 0.70), wood_mat, true)
	_spawn_box(parent, "Wardrobe", Vector3(2.55, fy + 1.02, 3.30), Vector3(1.12, 2.04, 0.56), aged_wood_mat, true)

	# 4) Dapur Belakang (x = -4.28..+4.28, z = -5.08..-1.70, jalur tengah x = -1.2..+1.2 lurus ke Pintu Belakang!):
	_spawn_box(parent, "KitchenCounterL", Vector3(-2.85, fy + 0.45, -4.60), Vector3(2.35, 0.90, 0.82), concrete_mat, true)
	_spawn_box(parent, "KitchenCounterR", Vector3(2.85, fy + 0.45, -4.60), Vector3(2.35, 0.90, 0.82), wood_mat, true)
	_spawn_box(parent, "StoveTop", Vector3(-2.55, fy + 0.95, -4.60), Vector3(0.82, 0.10, 0.52), roof_mat, false)
	# Meja makan kecil di sisi kiri dapur (jauh dari jalur Pintu Belakang)
	_spawn_box(parent, "DiningTableTop", Vector3(-3.25, fy + 0.74, -2.50), Vector3(1.18, 0.07, 0.76), wood_mat, true)
	for dx_t: float in [-3.76, -2.74]:
		for dz_t: float in [-2.82, -2.18]:
			_spawn_box(parent, "DiningLeg_%d_%d" % [int(dx_t * 100), int(dz_t * 100)], Vector3(dx_t, fy + 0.37, dz_t), Vector3(0.07, 0.74, 0.07), aged_wood_mat, false)

	# Gubuk / Gudang Samping Kanan bertekstur papan kayu tua & atap seng miring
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

	# Lampu Pos (GLES3-safe: tanpa shadow, pakai distance_fade)
	house_lights.append(_spawn_local_light(parent, "PorchLight", Vector3(0.0, fy + 2.95, 4.75), Color(1.0, 0.72, 0.36), 2.5, 16.0))
	house_lights.append(_spawn_local_light(parent, "HallLight", Vector3(0.0, fy + 2.95, 0.6), Color(1.0, 0.84, 0.58), 1.4, 12.0))
	house_lights.append(_spawn_local_light(parent, "ArchiveLight", Vector3(-3.0, fy + 2.85, 1.0), Color(0.96, 0.78, 0.48), 1.0, 9.0))
	house_lights.append(_spawn_local_light(parent, "KitchenLight", Vector3(0.0, fy + 2.85, -3.4), Color(0.92, 0.82, 0.62), 1.0, 10.0))

	# === OBJEK INTERAKSI CERITA CHAPTER 1 ===
	# a) Buku Log Pak Darma di Meja Ruang Arsip Kiri
	_spawn_interactable(
		parent, "LogbookObj", "Periksa Buku Log Pak Darma", "read_logbook",
		Vector3(-3.05, fy + 0.90, 3.05), Vector3(0.55, 0.22, 0.42),
		Color(0.65, 0.48, 0.26), "res://assets/models/darma_logbook.glb", false, false
	)
	# b) Radio HT di Meja Jaga Ruang Tengah
	_spawn_interactable(
		parent, "RadioObj", "Gunakan Radio HT", "use_radio",
		Vector3(-1.08, fy + 0.96, 2.45), Vector3(0.42, 0.45, 0.32),
		Color(0.22, 0.26, 0.24), "res://assets/models/radio_ht.glb", false, false
	)
	# c) Jeriken Bahan Bakar di Gudang Samping Kanan
	_spawn_interactable(
		parent, "FuelObj", "Ambil Jeriken Bahan Bakar", "pickup_fuel",
		Vector3(6.2, shed_y + 0.48, -1.8), Vector3(0.48, 0.64, 0.36),
		Color(0.78, 0.18, 0.14), "", true, true
	)
	# d) Genset di Halaman Belakang Pos
	var gen_y: float = TerrainBuilder.height_at(0.0, -7.8, false)
	_spawn_interactable(
		parent, "GensetObj", "Nyalakan Genset Pos", "start_genset",
		Vector3(0.0, gen_y + 0.65, -7.8), Vector3(1.35, 1.05, 0.95),
		Color(0.55, 0.22, 0.16), "res://assets/models/genset.glb", false, false
	)
	# e) Peti Suplai Logistik di Pinggir Jalan Aspal (bahu utara z = 47.4, di sebelah Patok KM 14)
	var sup_y: float = TerrainBuilder.height_at(4.4, 47.4, false)
	_spawn_interactable(
		parent, "RoadSupplyObj", "Ambil Peti Suplai (Parang & Baterai)", "pickup_road_supply",
		Vector3(4.4, sup_y + 0.52, 47.4), Vector3(1.15, 0.72, 0.85),
		Color(0.76, 0.56, 0.22), "res://assets/models/keris_chest.glb", true, true
	)
	_spawn_local_light(parent, "SupplyBeacon", Vector3(4.4, sup_y + 1.55, 47.4), Color(1.0, 0.68, 0.24), 1.6, 10.0)

	# f) 3 Patok Batas Hutan Sektor IV
	var patok_coords: Array[Vector2] = [
		Vector2(-15.0, 22.0),
		Vector2(16.0, 12.0),
		Vector2(-14.0, -24.0),
	]
	var patok_body_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.82, 0.79, 0.72), 0.92, 0.85)
	var patok_red_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.68, 0.16, 0.12), 0.88, 0.85)
	var patok_base_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.78, 0.82, 0.76), 0.94, 0.65)
	for idx: int in range(patok_coords.size()):
		var pt: Vector2 = patok_coords[idx]
		var py: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		_spawn_detailed_patok(parent, idx, Vector3(pt.x, py, pt.y), patok_base_mat, patok_body_mat, patok_red_mat, aged_wood_mat)
		_spawn_local_light(parent, "PatokLight_%d" % idx, Vector3(pt.x, py + 2.0, pt.y), Color(0.95, 0.55, 0.22), 1.2, 9.0)

	# g) Gerbang Hutan Larangan di Utara (z = -44)
	var gate_y: float = TerrainBuilder.height_at(0.0, -44.0, false)
	_spawn_box(parent, "GatePillarL", Vector3(-2.6, gate_y + 2.1, -44.0), Vector3(0.55, 4.2, 0.55), aged_wood_mat, true)
	_spawn_box(parent, "GatePillarR", Vector3(2.6, gate_y + 2.1, -44.0), Vector3(0.55, 4.2, 0.55), aged_wood_mat, true)
	_spawn_box(parent, "GateBeam", Vector3(0.0, gate_y + 4.1, -44.0), Vector3(6.2, 0.45, 0.55), aged_wood_mat, true)
	_spawn_interactable(
		parent, "ForbiddenGate", "Masuk Hutan Larangan (Chapter 2)", "enter_chapter_2",
		Vector3(0.0, gate_y + 1.4, -43.6), Vector3(3.4, 2.6, 0.6),
		Color(0.45, 0.24, 0.14), "", false, false
	)
	_spawn_local_light(parent, "GateLantern", Vector3(0.0, gate_y + 3.6, -43.5), Color(0.95, 0.36, 0.16), 2.2, 13.0)

	return result


static func _build_asphalt_highway(parent: Node3D) -> void:
	# Jalan raya aspal rata menapak tanah (+0.035m) dengan bahu miring halus (tanpa collider terpisah agar pemain bebas melintas!)
	var road_z: float = 52.0
	var road_half_w: float = 4.1
	var shoulder_w: float = 0.55
	var road_half_l: float = 60.0
	var segs: int = 40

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

		# Badan jalan utama
		var p00: Vector3 = Vector3(x0, y0, road_z - road_half_w)
		var p10: Vector3 = Vector3(x1, y1, road_z - road_half_w)
		var p11: Vector3 = Vector3(x1, y1, road_z + road_half_w)
		var p01: Vector3 = Vector3(x0, y0, road_z + road_half_w)
		# Bahu miring utara & selatan menyatu ke tanah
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

	# Marka tengah putus-putus putih pudar
	var stripe_mat: StandardMaterial3D = StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(0.84, 0.82, 0.72)
	stripe_mat.roughness = 0.85
	for sx_idx: int in range(-9, 10):
		var sx: float = float(sx_idx) * 6.0
		var sy: float = TerrainBuilder.height_at(sx, road_z, false) + 0.055
		_spawn_box(parent, "RoadDash_%d" % sx_idx, Vector3(sx, sy, road_z), Vector3(2.8, 0.025, 0.22), stripe_mat, false)

	# Tiang listrik kayu di pinggir jalan + patok KM 14 (sesuai screenshot Bevy!)
	var pole_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.28, 0.20, 0.14), 0.92, 0.6)
	var stone_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.86, 0.84, 0.78), 0.90, 0.90)
	for px: float in [-24.0, -8.0, 8.0, 24.0]:
		var py: float = TerrainBuilder.height_at(px, road_z - 4.8, false)
		_spawn_box(parent, "PowerPole_%d" % int(px), Vector3(px, py + 3.8, road_z - 4.8), Vector3(0.26, 7.6, 0.26), pole_mat, true)
		_spawn_box(parent, "PowerCross_%d" % int(px), Vector3(px, py + 6.9, road_z - 4.8), Vector3(1.8, 0.16, 0.16), pole_mat, false)
	var km_y: float = TerrainBuilder.height_at(6.2, road_z - 4.5, false)
	_spawn_box(parent, "KmStone14", Vector3(6.2, km_y + 0.55, road_z - 4.5), Vector3(0.42, 1.1, 0.24), stone_mat, true)


static func build_chapter_2(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	var wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.40, 0.29, 0.20), 0.90, 0.55)
	var rock_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.68, 0.72, 0.66), 0.94, 0.28)
	var tent_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/fabric_canvas.png", Color(0.32, 0.42, 0.28), 0.92, 0.65)

	# 1. Gerbang Keluar di Selatan (z = -32)
	var exit_y: float = TerrainBuilder.height_at(0.0, -32.0, true)
	_spawn_box(parent, "ExitPillarL", Vector3(-2.6, exit_y + 2.0, -32.0), Vector3(0.55, 4.0, 0.55), wood_mat, true)
	_spawn_box(parent, "ExitPillarR", Vector3(2.6, exit_y + 2.0, -32.0), Vector3(0.55, 4.0, 0.55), wood_mat, true)
	_spawn_box(parent, "ExitBeam", Vector3(0.0, exit_y + 3.9, -32.0), Vector3(6.0, 0.45, 0.55), wood_mat, true)
	_spawn_interactable(
		parent, "ExitGate", "Keluar dari Hutan Larangan", "ch2_exit_gate",
		Vector3(0.0, exit_y + 1.3, -31.5), Vector3(3.4, 2.4, 0.6),
		Color(0.35, 0.42, 0.28), "", false, false
	)
	_spawn_local_light(parent, "ExitLantern", Vector3(0.0, exit_y + 3.4, -31.5), Color(0.95, 0.68, 0.28), 1.9, 13.0)

	# 2. Kamp Pembalak Liar di (-7.0, -12.0) dengan tenda atap miring & tumpukan kayu
	var camp_y: float = TerrainBuilder.height_at(-7.0, -12.0, true)
	_build_pitched_roof(parent, Vector3(-8.4, camp_y + 0.1, -12.5), 3.0, 3.6, 1.9, tent_mat, wood_mat)
	_spawn_box(parent, "LoggerCrate", Vector3(-5.8, camp_y + 0.45, -11.2), Vector3(1.1, 0.9, 1.1), wood_mat, true)
	_spawn_local_light(parent, "CampFireLight", Vector3(-6.4, camp_y + 0.9, -12.6), Color(1.0, 0.46, 0.14), 2.6, 15.0)
	_spawn_interactable(
		parent, "CampNoteObj", "Baca Catatan Pembalak Liar", "ch2_camp_note",
		Vector3(-5.8, camp_y + 1.02, -11.2), Vector3(0.5, 0.16, 0.4),
		Color(0.86, 0.80, 0.64), "res://assets/models/darma_logbook.glb", true, false
	)

	# 3. Pohon Tumbang Penghalang Jalur di (0.0, 8.0) bertekstur kulit kayu asli - butuh 3 tebasan
	var log_y: float = TerrainBuilder.height_at(0.0, 8.0, true)
	var bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.86, 0.84, 0.78), 0.94, 0.45)
	var fallen_obj: Interactable = Interactable.new()
	fallen_obj.name = "FallenTreeObj"
	fallen_obj.prompt_label = "Tebas Pohon Tumbang (0/3)"
	fallen_obj.action_id = "ch2_chop_tree"
	fallen_obj.interact_radius = 4.2
	fallen_obj.position = Vector3(0.0, log_y + 0.68, 8.0)
	var log_mi: MeshInstance3D = MeshInstance3D.new()
	var log_cyl: CylinderMesh = CylinderMesh.new()
	log_cyl.top_radius = 0.52
	log_cyl.bottom_radius = 0.68
	log_cyl.height = 6.8
	log_cyl.radial_segments = 10
	log_mi.mesh = log_cyl
	log_mi.rotation_degrees = Vector3(0.0, 6.0, 90.0)
	log_mi.material_override = bark_mat
	fallen_obj.add_child(log_mi)
	var log_cs: CollisionShape3D = CollisionShape3D.new()
	var log_box: BoxShape3D = BoxShape3D.new()
	log_box.size = Vector3(6.8, 1.45, 1.3)
	log_cs.shape = log_box
	fallen_obj.add_child(log_cs)
	parent.add_child(fallen_obj)

	# 4. Lencana Pak Darma di Jalur Tebing (4.5, 22.0)
	var badge_y: float = TerrainBuilder.height_at(4.5, 22.0, true)
	_spawn_interactable(
		parent, "DarmaBadgeObj", "Ambil Lencana Polhut Pak Darma", "ch2_badge",
		Vector3(4.5, badge_y + 0.35, 22.0), Vector3(0.45, 0.25, 0.45),
		Color(0.94, 0.78, 0.22), "", true, true
	)
	_spawn_local_light(parent, "BadgeGlow", Vector3(4.5, badge_y + 0.9, 22.0), Color(1.0, 0.82, 0.3), 1.1, 8.0)

	# 5. Repeater HT Darurat dekat mulut gua (-3.5, 35.0)
	var rep_y: float = TerrainBuilder.height_at(-3.5, 35.0, true)
	_spawn_interactable(
		parent, "RepeaterObj", "Nyalakan Repeater HT Darurat", "ch2_repeater",
		Vector3(-3.5, rep_y + 0.75, 35.0), Vector3(0.75, 1.3, 0.65),
		Color(0.28, 0.34, 0.30), "res://assets/models/radio_ht.glb", true, false
	)
	_spawn_local_light(parent, "RepeaterLight", Vector3(-3.5, rep_y + 1.8, 35.0), Color(0.22, 0.85, 0.42), 1.4, 10.0)

	# 6. Gua Petilasan Batu Bertekstur Triplanar (z = 40..52)
	var cave_y: float = TerrainBuilder.height_at(0.0, 44.0, true)
	_spawn_box(parent, "CaveWallL", Vector3(-4.8, cave_y + 2.6, 46.0), Vector3(2.8, 5.6, 14.5), rock_mat, true)
	_spawn_box(parent, "CaveWallR", Vector3(4.8, cave_y + 2.6, 46.0), Vector3(2.8, 5.6, 14.5), rock_mat, true)
	_spawn_box(parent, "CaveRoof", Vector3(0.0, cave_y + 5.2, 46.0), Vector3(12.4, 2.0, 14.5), rock_mat, true)
	_spawn_box(parent, "CaveBack", Vector3(0.0, cave_y + 2.6, 53.0), Vector3(12.4, 5.6, 2.0), rock_mat, true)
	_spawn_box(parent, "CaveAltar", Vector3(0.0, cave_y + 0.55, 49.6), Vector3(1.8, 1.1, 1.2), rock_mat, true)
	_spawn_interactable(
		parent, "FinalLogObj", "Ambil Buku Log Terakhir Pak Darma", "ch2_final_log",
		Vector3(0.0, cave_y + 1.22, 49.6), Vector3(0.65, 0.25, 0.5),
		Color(0.84, 0.66, 0.34), "res://assets/models/darma_logbook.glb", true, true
	)
	_spawn_local_light(parent, "AltarGlow", Vector3(0.0, cave_y + 2.1, 49.6), Color(0.85, 0.28, 0.16), 2.0, 12.0)

	# 7. Penjaga Hutan Larangan (siluet jubah tinggi + mata merah menyala)
	var guardian: Node3D = Node3D.new()
	guardian.name = "Ch2Guardian"
	guardian.position = Vector3(1.5, cave_y + 1.35, 41.5)
	var g_mat: StandardMaterial3D = StandardMaterial3D.new()
	g_mat.albedo_color = Color(0.03, 0.04, 0.05)
	g_mat.roughness = 0.95
	var g_body: MeshInstance3D = MeshInstance3D.new()
	var cap: CapsuleMesh = CapsuleMesh.new()
	cap.radius = 0.42
	cap.height = 2.45
	g_body.mesh = cap
	g_body.material_override = g_mat
	guardian.add_child(g_body)

	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.15, 0.1)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.18, 0.1)
	eye_mat.emission_energy_multiplier = 3.0
	for ex: float in [-0.12, 0.12]:
		var eye: MeshInstance3D = MeshInstance3D.new()
		var es: SphereMesh = SphereMesh.new()
		es.radius = 0.045
		es.height = 0.09
		eye.mesh = es
		eye.position = Vector3(ex, 0.78, -0.36)
		eye.material_override = eye_mat
		guardian.add_child(eye)

	parent.add_child(guardian)
	result["guardian"] = guardian
	return result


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

	# 1. Dua bidang atap tebal 3D (kiri & kanan) - bukan lembaran tipis!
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

	# 2. Dinding segitiga gable depan & belakang SOLID (dua sisi + tebal 0.24m, tidak pernah bolong/kosong!)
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
		# Emit kedua sisi (CW & CCW) agar gable selalu tertutup rapat dilihat dari luar maupun dalam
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

	# 3. Balok bubungan puncak + lisplang samping + balok tepi gable + kisi ventilasi loteng depan
	_spawn_box(parent, "RoofRidge", base_center + Vector3(0.0, ridge_height + 0.14, 0.0), Vector3(0.30, 0.24, length + 0.32), wood_mat, false)
	_spawn_box(parent, "EavesFasciaL", base_center + Vector3(-hw - 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "EavesFasciaR", base_center + Vector3(hw + 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieFront", base_center + Vector3(0.0, -0.04, hl - 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieBack", base_center + Vector3(0.0, -0.04, -hl + 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	if width > 5.0:
		# Kisi-kisi ventilasi kayu di tengah segitiga depan rumah
		_spawn_box(parent, "AtticVentFrame", base_center + Vector3(0.0, ridge_height * 0.44, hl - 0.16), Vector3(1.15, 0.62, 0.14), wood_mat, false)


static func _spawn_walkable_ramp(
	parent: Node3D,
	node_name: String,
	bottom_pos: Vector3,
	top_pos: Vector3,
	width: float
) -> void:
	# Collider ramp landai tak terlihat di atas anak tangga agar CharacterBody3D bisa naik-turun tanpa tersangkut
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

	# Daun pintu + bingkai + gagang kuningan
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

	# Kusen kiri-kanan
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


static func _spawn_detailed_patok(
	parent: Node3D,
	idx: int,
	ground_pos: Vector3,
	base_mat: Material,
	body_mat: Material,
	red_mat: Material,
	wood_mat: Material
) -> void:
	var patok: Interactable = Interactable.new()
	patok.name = "Patok_%d" % idx
	patok.prompt_label = "Periksa Patok Batas #%d" % (idx + 1)
	patok.action_id = "patok_%d" % idx
	patok.one_shot = true
	patok.disappear_on_use = false
	patok.interact_radius = 3.5
	patok.position = ground_pos

	# Umpak beton berlumut + pilar patok + pita merah + papan kayu sektor
	_spawn_box(patok, "Plinth", Vector3(0.0, 0.16, 0.0), Vector3(0.68, 0.32, 0.68), base_mat, false)
	_spawn_box(patok, "Pillar", Vector3(0.0, 0.86, 0.0), Vector3(0.38, 1.15, 0.38), body_mat, false)
	_spawn_box(patok, "RedBand", Vector3(0.0, 1.54, 0.0), Vector3(0.41, 0.24, 0.41), red_mat, false)
	_spawn_box(patok, "Cap", Vector3(0.0, 1.70, 0.0), Vector3(0.34, 0.10, 0.34), base_mat, false)
	_spawn_box(patok, "SignBoard", Vector3(0.0, 1.18, 0.22), Vector3(0.54, 0.28, 0.06), wood_mat, false)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(0.85, 1.85, 0.85)
	cs.shape = shape
	cs.position = Vector3(0.0, 0.9, 0.0)
	patok.add_child(cs)
	parent.add_child(patok)
