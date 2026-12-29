class_name Ch4Builder
extends RefCounted

# Builder lengkap Chapter 4 — Stasiun Loko Tua & Jalur Kayu (~180x180 m)
# - MultiMesh bantalan rel, batang rel, & semak liar (3 draw calls total, GLES3 mobile-friendly)
# - Maksimal 4 OmniLight3D aktif (shadow OFF, distance fade ON)
# - Semua pintu depo, pos jaga, dan gerbong memakai DoorInteractable
# - AI Pemburu Kabut (Ch4SoundHunter) peka suara keras, bukan senter


static func build(world_root: Node3D) -> void:
	var station: Node3D = Node3D.new()
	station.name = "Ch4StationRoot"
	world_root.add_child(station)

	var refs: Dictionary = {}

	# Material PBR industrial terkalibrasi Chapter 4 (ACES night/flashlight realistic contrast)
	var depot_wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_brick_aged.jpg",
		"res://assets/textures/ch4_depot_wall.png",
		Color(0.70, 0.67, 0.64), 0.90, 0.0, Vector3(0.55, 0.55, 1.0), true
	)
	var signal_wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_signal_wall.png",
		"res://assets/textures/ch4_depot_brick_aged.jpg",
		Color(0.72, 0.72, 0.68), 0.90, 0.0, Vector3(1.8, 1.6, 1.0), true
	)
	var depot_floor_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_floor.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.64, 0.64, 0.62), 0.82, 0.08, Vector3(2.6, 2.6, 1.0), true
	)
	var rusty_rail_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_carriage_wood.png",
		"res://assets/textures/village_wood_aged.png",
		Color(0.70, 0.66, 0.62), 0.86, 0.08, Vector3(1.8, 1.6, 1.0), true
	)
	var metal_rust_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_loco_iron_oil.jpg",
		"res://assets/textures/ch4_loco_machinery.png",
		Color(0.68, 0.67, 0.65), 0.48, 0.58, Vector3(0.75, 0.75, 1.0), true,
		"", "res://assets/textures/rusted_metal_normal.png"
	)
	var rust_accent_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/rusted_metal.png",
		"res://assets/textures/ch4_loco_machinery.png",
		Color(0.68, 0.58, 0.52), 0.70, 0.42, Vector3(1.5, 1.5, 1.0), true,
		"", "res://assets/textures/rusted_metal_normal.png"
	)
	var tunnel_stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_tunnel_stone.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.62, 0.64, 0.66), 0.92, 0.0, Vector3(2.4, 2.2, 1.0), true,
		"", "res://assets/textures/cliff_rock_dark_normal.png"
	)
	var door_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_door_wood.png",
		"res://assets/textures/village_door_wood.png",
		Color(0.68, 0.60, 0.52), 0.84, 0.0, Vector3.ONE
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.62, 0.64, 0.58), 0.93, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/mossy_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)
	var stone_mat: StandardMaterial3D = depot_floor_mat
	var roof_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/house_roof_tile.png",
		"res://assets/textures/house_roof_tile.png",
		Color(0.64, 0.58, 0.52), 0.88, 0.0, Vector3(3.2, 2.4, 1.0), true,
		"res://assets/textures/house_roof_tile_normal.png",
		"res://assets/textures/house_roof_tile_normal.png"
	)
	var car_dark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_service_jeep_paint.jpg",
		"res://assets/textures/ch4_car_body.png",
		Color(0.94, 0.96, 0.94), 0.56, 0.30, Vector3(0.85, 0.85, 1.0), true,
		"", "res://assets/textures/rusted_metal_normal.png"
	)
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.14, 0.20, 0.23)
	glass_mat.roughness = 0.16
	glass_mat.metallic = 0.45
	var ch4_overrides: Dictionary = {
		"jeep": car_dark_mat,
		"iron": metal_rust_mat,
		"rust": rust_accent_mat,
		"wood": rusty_rail_mat,
		"bark": bark_mat,
		"stone": tunnel_stone_mat,
		"glass": glass_mat,
	}

	# === 1. MULTIMESH JALUR REL LORI & SEMAK LIAR (3 DRAW CALLS TOTAL!) ===
	_build_rail_multimeshes(station, rusty_rail_mat, metal_rust_mat)

	# === 2. GERBANG MASUK SELATAN (0, 74) ===
	var gate_s: Node3D = Node3D.new()
	gate_s.name = "Ch4SouthRailGate"
	gate_s.position = Vector3(0.0, TerrainBuilder.height_at(0.0, 74.0, false), 74.0)
	station.add_child(gate_s)
	ChapterHelpers.spawn_box(gate_s, "PostL", Vector3(-3.2, 2.2, 0.0), Vector3(0.48, 4.4, 0.48), bark_mat, true)
	ChapterHelpers.spawn_box(gate_s, "PostR", Vector3(3.2, 2.2, 0.0), Vector3(0.48, 4.4, 0.48), bark_mat, true)
	ChapterHelpers.spawn_box(gate_s, "Header", Vector3(0.0, 4.2, 0.0), Vector3(7.4, 0.92, 0.46), rusty_rail_mat, false)
	if ResourceLoader.exists("res://assets/textures/ch4_station_sign.png"):
		var st_sign_mat: StandardMaterial3D = StandardMaterial3D.new()
		st_sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_station_sign.png") as Texture2D
		st_sign_mat.roughness = 0.84
		WorldBuilder._spawn_textured_quad(gate_s, "SouthStationSignFace", Vector3(0.0, 4.2, 0.25), Vector2(4.4, 1.10), 0.0, st_sign_mat)
		WorldBuilder._spawn_textured_quad(gate_s, "SouthStationSignBack", Vector3(0.0, 4.2, -0.25), Vector2(4.4, 1.10), 180.0, st_sign_mat)
	WorldBuilder._try_spawn_glb(gate_s, "res://assets/models/props_ch4/ch4_railway_signal_post.glb", Vector3(4.65, 0.0, -1.2), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(gate_s, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-2.8, 3.2, -0.35), Vector3(1.10, 1.10, 1.10), 0.0)
	WorldBuilder._try_spawn_glb(gate_s, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-4.8, 0.0, 1.4), Vector3(1.02, 1.02, 1.02), 0.35)
	WorldBuilder._try_spawn_glb(gate_s, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.6, 0.0, 1.8), Vector3(1.00, 1.00, 1.00), -0.25)

	# === 3. MOBIL DINAS PAK HENDRA TERPEROSOK (Blender ch4_sunken_jeep.glb!) + OmniLight3D #1 ===
	var car_y: float = TerrainBuilder.height_at(-16.5, 36.0, false)
	var car: Node3D = Node3D.new()
	car.name = "Ch4SunkenServiceCar"
	car.position = Vector3(-16.5, car_y + 0.02, 36.0)
	car.rotation_degrees = Vector3(4.0, 28.0, -9.5)
	station.add_child(car)
	ChapterHelpers.spawn_glb(car, "SunkenJeepMesh", "res://assets/models/ch4/ch4_sunken_jeep.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, ch4_overrides)
	WorldBuilder._spawn_invisible_collider(car, "SunkenJeepCol", Vector3(0.0, 0.95, 0.0), Vector3(2.15, 1.85, 4.55))
	ChapterHelpers.spawn_local_light(car, "CarHazardLight", Vector3(0.85, 1.05, 2.65), Color(1.0, 0.56, 0.18), 1.45, 14.0)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch4/ch4_hendra_briefcase_radio.glb", Vector3(1.62, 0.02, 0.35), Vector3(1.15, 1.15, 1.15), 0.45)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(1.85, 0.02, -0.95), Vector3(1.15, 1.15, 1.15), -0.80)
	ChapterHelpers.spawn_interactable(
		car, "Ch4CarArchiveObj", "Periksa Peta 3 Patok & Kaset Rekaman 1996", "ch4_car_archive",
		Vector3(1.35, 0.95, 0.0), Vector3(1.15, 1.25, 1.35), null, true, false
	)

	# === 4. DEPO LOKO TUA (Barat Rel: -24.0, -4.0) + 2 DoorInteractable + OmniLight3D #2 ===
	var depot_y: float = TerrainBuilder.height_at(-24.0, -4.0, false)
	var depot: Node3D = Node3D.new()
	depot.name = "Ch4OldLocoDepot"
	depot.position = Vector3(-24.0, depot_y, -4.0)
	station.add_child(depot)
	ChapterHelpers.spawn_box(depot, "DepotFloor", Vector3(0.0, 0.16, 0.0), Vector3(12.2, 0.32, 16.2), stone_mat, true)
	# Dinding timur (+X menghadap rel) dengan bukaan pintu lebar di z = 0
	ChapterHelpers.spawn_wall(depot, "DepotEastS", Vector3(5.9, 2.32, 4.4), 7.2, 4.1, 0.28, 90.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotEastN", Vector3(5.9, 2.32, -4.4), 7.2, 4.1, 0.28, 90.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotEastTop", Vector3(5.9, 3.65, 0.0), 1.6, 1.45, 0.28, 90.0, depot_wall_mat, true)
	# Dinding barat (-X), utara (-Z), & selatan (+Z dengan bukaan pintu samping)
	ChapterHelpers.spawn_wall(depot, "DepotWest", Vector3(-5.9, 2.32, 0.0), 16.0, 4.1, 0.28, 90.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotNorth", Vector3(0.0, 2.32, -7.9), 12.0, 4.1, 0.28, 0.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotSouthL", Vector3(-3.35, 2.32, 7.9), 5.3, 4.1, 0.28, 0.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotSouthR", Vector3(3.35, 2.32, 7.9), 5.3, 4.1, 0.28, 0.0, depot_wall_mat, true)
	ChapterHelpers.spawn_wall(depot, "DepotSouthTop", Vector3(0.0, 3.65, 7.9), 1.6, 1.45, 0.28, 0.0, depot_wall_mat, true)
	# Atap pelana depo berkarat
	var d_roof_l: MeshInstance3D = ChapterHelpers.spawn_box(depot, "DepotRoofL", Vector3(-3.2, 4.95, 0.0), Vector3(7.4, 0.22, 17.2), roof_mat, false)
	d_roof_l.rotation_degrees.z = 18.0
	var d_roof_r: MeshInstance3D = ChapterHelpers.spawn_box(depot, "DepotRoofR", Vector3(3.2, 4.95, 0.0), Vector3(7.4, 0.22, 17.2), roof_mat, false)
	d_roof_r.rotation_degrees.z = -18.0
	# Lokomotif uap/diesel tua berkarat di dalam depo (Blender ch4_old_locomotive.glb!)
	ChapterHelpers.spawn_glb(depot, "OldLocomotiveMesh", "res://assets/models/ch4/ch4_old_locomotive.glb", Vector3(-1.4, 0.32, -1.2), Vector3.ZERO, Vector3.ONE, ch4_overrides)
	WorldBuilder._spawn_invisible_collider(depot, "OldLocoCol", Vector3(-1.4, 1.85, -1.2), Vector3(2.8, 3.1, 8.6))
	# Jendela industri besi di sisi depo
	for dwz: float in [-4.5, 4.5]:
		ChapterHelpers.spawn_glb(depot, "DepotWinE_%d" % int(dwz), "res://assets/models/ch4/ch4_depot_window.glb", Vector3(6.05, 2.35, dwz), Vector3(0.0, 90.0, 0.0), Vector3.ONE, ch4_overrides)
		ChapterHelpers.spawn_glb(depot, "DepotWinW_%d" % int(dwz), "res://assets/models/ch4/ch4_depot_window.glb", Vector3(-6.05, 2.35, dwz), Vector3(0.0, -90.0, 0.0), Vector3.ONE, ch4_overrides)
	# Pilaster bata penguat sudut depo
	for px_d: float in [-5.95, 5.95]:
		for pz_d: float in [-7.95, 7.95]:
			ChapterHelpers.spawn_box(depot, "DepotPil_%d_%d" % [int(px_d), int(pz_d)], Vector3(px_d, 2.32, pz_d), Vector3(0.52, 4.15, 0.52), stone_mat, false)
	# 2 pintu depo yang bisa dibuka (DoorInteractable)
	ChapterHelpers.spawn_hinged_door(
		depot, "Ch4DepotFrontDoor", "Pintu Depo Loko",
		Vector3(5.9, 0.32, 0.72), 1.44, 2.55, PI * 0.5, 92.0, door_mat, bark_mat
	)
	ChapterHelpers.spawn_hinged_door(
		depot, "Ch4DepotSideDoor", "Pintu Samping Depo",
		Vector3(-0.72, 0.32, 7.9), 1.44, 2.55, 0.0, -92.0, door_mat, bark_mat
	)
	# Detail Bengkel & Industri 1966 di dalam Depo Loko Tua (Blender GLB + papan jadwal kapur)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(4.95, 0.32, -4.3), Vector3(1.05, 1.05, 1.05), -PI * 0.5)
	WorldBuilder._spawn_invisible_collider(depot, "DepotBenchCol", Vector3(4.95, 0.82, -4.3), Vector3(0.86, 1.0, 1.92))
	ChapterHelpers.spawn_interactable(
		depot, "Ch4DepotManifestObj", "Baca Manifest Penutupan Jalur 1966", "ch4_clue_depot_log",
		Vector3(4.45, 1.15, -4.3), Vector3(1.25, 1.2, 1.45), null, true, false
	)
	ChapterHelpers.spawn_survival_pickup(depot, "Ch4PickupDepotWater", Vector3(-3.2, 0.32, -3.5), "bamboo_water", "Ambil Air Bambu Depo Lori", 0.5)
	if ResourceLoader.exists("res://assets/textures/ch4_manifest_1966.png"):
		var man_mat: StandardMaterial3D = StandardMaterial3D.new()
		man_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_manifest_1966.png") as Texture2D
		man_mat.roughness = 0.86
		man_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var man_q: MeshInstance3D = WorldBuilder._spawn_textured_quad(depot, "Ch4DepotManifestSheet", Vector3(4.68, 1.24, -4.3), Vector2(0.52, 0.39), -90.0, man_mat)
		man_q.rotation_degrees.x = -90.0
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(3.85, 0.32, 4.85), Vector3(1.08, 1.08, 1.08), -0.35)
	WorldBuilder._spawn_invisible_collider(depot, "DepotCoalCol", Vector3(3.85, 0.72, 4.85), Vector3(1.52, 0.85, 1.12))
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-4.15, 0.32, 5.45), Vector3(1.05, 1.05, 1.05), 0.85)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-4.35, 0.32, -5.85), Vector3(1.05, 1.05, 1.05), 0.15)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(1.5, 3.32, 1.0), Vector3(1.22, 1.22, 1.22), 0.0)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(4.9, 0.32, -6.8), Vector3(0.98, 0.98, 0.98), -PI * 0.5)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(3.5, 0.32, -4.3), Vector3(1.00, 1.00, 1.00), 1.35)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/darma_logbook.glb", Vector3(4.7, 1.24, -3.7), Vector3(1.00, 1.00, 1.00), 0.25)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(4.75, 1.24, -4.85), Vector3(1.05, 1.05, 1.05), -0.4)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch2/ch2_chainsaw_vintage.glb", Vector3(-4.8, 0.32, 3.4), Vector3(1.05, 1.05, 1.05), 0.65)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/fuel_jerrycan.glb", Vector3(4.6, 0.32, 6.2), Vector3(1.05, 1.05, 1.05), -0.5)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(-5.7, 2.2, 2.0), Vector3(1.05, 1.05, 1.05), PI * 0.5)
	WorldBuilder._try_spawn_glb(depot, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(4.6, 0.32, 2.2), Vector3(1.02, 1.02, 1.02), -0.3)
	if ResourceLoader.exists("res://assets/textures/ch4_depot_schedule_board.png"):
		var sched_mat: StandardMaterial3D = StandardMaterial3D.new()
		sched_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_depot_schedule_board.png") as Texture2D
		sched_mat.roughness = 0.88
		WorldBuilder._spawn_textured_quad(depot, "DepotScheduleBoard", Vector3(2.85, 2.25, -7.70), Vector2(1.65, 1.24), 0.0, sched_mat)
	if ResourceLoader.exists("res://assets/textures/ch4_station_sign.png"):
		var dep_sign_mat: StandardMaterial3D = StandardMaterial3D.new()
		dep_sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_station_sign.png") as Texture2D
		dep_sign_mat.roughness = 0.84
		WorldBuilder._spawn_textured_quad(depot, "DepotEastSign", Vector3(6.08, 3.68, 0.0), Vector2(3.6, 0.90), 90.0, dep_sign_mat)

	# === 5. DUA GERBONG KAYU BERKARAT (Timur Rel) + Pintu DoorInteractable ===
	var c1_y: float = TerrainBuilder.height_at(20.0, 8.0, false)
	var car1: Node3D = _build_rusty_carriage(station, "Ch4CarriageEast1", Vector3(20.0, c1_y, 8.0), rusty_rail_mat, metal_rust_mat, door_mat, bark_mat, "Ch4Carriage1Door", "Pintu Gerbong #1")
	ChapterHelpers.spawn_interactable(
		station, "Ch4CarriageNoteObj", "Baca Catatan Masinis Terakhir (Gerbong #1)", "ch4_clue_carriage_note",
		Vector3(20.0, c1_y + 1.15, 8.0), Vector3(1.5, 1.4, 1.6), null, true, false
	)
	var c2_y: float = TerrainBuilder.height_at(20.0, -16.0, false)
	var car2: Node3D = _build_rusty_carriage(station, "Ch4CarriageEast2", Vector3(20.0, c2_y, -16.0), rusty_rail_mat, metal_rust_mat, door_mat, bark_mat, "Ch4Carriage2Door", "Pintu Gerbong #2")
	ChapterHelpers.spawn_interactable(
		station, "Ch4BrakeKeyObj", "Ambil Kunci Pelepas Rem Lori (Gerbong #2)", "ch4_clue_brake_key",
		Vector3(20.0, c2_y + 1.15, -16.0), Vector3(1.5, 1.4, 1.6), null, true, false
	)

	# === 5B. TEMPAT PERSEMBUNYIAN PENYINTAS (Sisi Timur Depo Loko Tua — Area Inti Stasiun!) ===
	var shelter_y: float = TerrainBuilder.height_at(-15.8, 2.4, false)
	var shelter: Node3D = Node3D.new()
	shelter.name = "Ch4SurvivorShelter"
	shelter.position = Vector3(-15.8, shelter_y, 2.4)
	station.add_child(shelter)
	ChapterHelpers.spawn_box(shelter, "ShelterWallBack", Vector3(-0.90, 1.05, 0.0), Vector3(0.24, 2.1, 4.4), rusty_rail_mat, true)
	ChapterHelpers.spawn_box(shelter, "ShelterWallSouth", Vector3(0.30, 0.90, 2.12), Vector3(2.4, 1.8, 0.24), rusty_rail_mat, true)
	ChapterHelpers.spawn_box(shelter, "ShelterPostN", Vector3(1.10, 1.12, -2.05), Vector3(0.18, 2.24, 0.18), bark_mat, true)
	var shelter_roof: MeshInstance3D = ChapterHelpers.spawn_box(shelter, "ShelterRoof", Vector3(0.15, 2.24, 0.0), Vector3(2.75, 0.14, 4.85), metal_rust_mat, false)
	shelter_roof.rotation_degrees.z = -8.0
	WorldBuilder._try_spawn_glb(shelter, "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(-0.15, 0.0, -1.25), Vector3(0.92, 0.92, 0.92), 0.12)
	WorldBuilder._try_spawn_glb(shelter, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-0.35, 0.02, 1.45), Vector3(1.10, 1.10, 1.10), 0.75)
	WorldBuilder._try_spawn_glb(shelter, "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(0.2, 0.02, -0.2), Vector3(1.05, 1.05, 1.05), 0.4)
	WorldBuilder._try_spawn_glb(shelter, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-0.15, 0.72, -1.25), Vector3(1.08, 1.08, 1.08), -0.5)
	WorldBuilder._try_spawn_glb(shelter, "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(-1.6, 0.0, 2.4), Vector3(1.02, 1.02, 1.02), 0.2)
	# Penahan ujung rel (buffer stop) di kedua ujung jalur gerbong timur
	var bs_n_y: float = TerrainBuilder.height_at(20.0, -23.0, false)
	WorldBuilder._try_spawn_glb(station, "res://assets/models/props_ch4/ch4_rail_buffer_stop.glb", Vector3(20.0, bs_n_y + 0.10, -23.0), Vector3.ONE, 0.0)
	var bs_s_y: float = TerrainBuilder.height_at(20.0, 16.2, false)
	WorldBuilder._try_spawn_glb(station, "res://assets/models/props_ch4/ch4_rail_buffer_stop.glb", Vector3(20.0, bs_s_y + 0.10, 16.2), Vector3.ONE, PI)

	var sari_pos: Vector3 = Vector3(-15.0, TerrainBuilder.height_at(-15.0, 1.4, false), 1.4)
	var sari_info: Dictionary = ChapterHelpers.spawn_npc(
		station, "Ch4SariNPC", "res://assets/models/npcs/npc_sari.glb",
		sari_pos, 65.0, "crouching_idle",
		"Koordinasi dengan Sari", "ch4_talk_sari", 0.98, "ch4_sari"
	)
	var jaka_pos: Vector3 = Vector3(-13.8, TerrainBuilder.height_at(-13.8, 2.6, false), 2.6)
	var jaka_info: Dictionary = ChapterHelpers.spawn_npc(
		station, "Ch4JakaNPC", "res://assets/models/npcs/npc_jaka.glb",
		jaka_pos, 35.0, "injured_idle",
		"Koordinasi dengan Jaka", "ch4_talk_jaka", 0.98, "ch4_jaka"
	)
	var darma_pos: Vector3 = Vector3(-15.2, TerrainBuilder.height_at(-15.2, 3.4, false), 3.4)
	var darma_info: Dictionary = ChapterHelpers.spawn_npc(
		station, "Ch4DarmaNPC", "res://assets/models/npcs/npc_pak_darma.glb",
		darma_pos, 55.0, "disappointed",
		"Koordinasi dengan Pak Darma", "ch4_talk_darma", 0.98, "ch4_darma"
	)
	var ch4_npc_entries: Array[Dictionary] = [
		{"info": sari_info, "action": "ch4_talk_sari"},
		{"info": jaka_info, "action": "ch4_talk_jaka"},
		{"info": darma_info, "action": "ch4_talk_darma"},
	]
	for entry: Dictionary in ch4_npc_entries:
		var info_d: Dictionary = entry["info"] as Dictionary
		var nd_s: Node3D = info_d.get("node", null) as Node3D
		var it_s: Interactable = info_d.get("interact", null) as Interactable
		var mk_s: NpcMarker = info_d.get("marker", null) as NpcMarker
		if is_instance_valid(nd_s):
			nd_s.visible = false
		if is_instance_valid(it_s):
			it_s.one_shot = false
			it_s.collision_layer = 0
		if is_instance_valid(mk_s):
			mk_s.set_available_action(str(entry["action"]))
	refs["npcs"] = {
		"sari": sari_info,
		"jaka": jaka_info,
		"darma": darma_info,
	}

	# === 6. POS JAGA REL & TUAS PEMINDAH JALUR (-11.5, -26.0) + DoorInteractable + OmniLight3D #3 ===
	var sb_y: float = TerrainBuilder.height_at(-11.5, -26.0, false)
	var sig_box: Node3D = Node3D.new()
	sig_box.name = "Ch4SignalBox"
	sig_box.position = Vector3(-11.5, sb_y, -26.0)
	station.add_child(sig_box)
	ChapterHelpers.spawn_box(sig_box, "SBFloor", Vector3(0.0, 0.16, 0.0), Vector3(4.8, 0.32, 4.6), stone_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBBack", Vector3(-2.25, 1.72, 0.0), 4.5, 2.9, 0.22, 90.0, signal_wall_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBNorth", Vector3(0.0, 1.72, -2.15), 4.6, 2.9, 0.22, 0.0, signal_wall_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBSouth", Vector3(0.0, 1.72, 2.15), 4.6, 2.9, 0.22, 0.0, signal_wall_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBFrontN", Vector3(2.25, 1.72, -1.45), 1.6, 2.9, 0.22, 90.0, signal_wall_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBFrontS", Vector3(2.25, 1.72, 1.45), 1.6, 2.9, 0.22, 90.0, signal_wall_mat, true)
	ChapterHelpers.spawn_wall(sig_box, "SBFrontTop", Vector3(2.25, 2.75, 0.0), 1.4, 0.85, 0.22, 90.0, signal_wall_mat, true)
	var sb_roof: MeshInstance3D = ChapterHelpers.spawn_box(sig_box, "SBRoof", Vector3(0.0, 3.32, 0.0), Vector3(5.6, 0.16, 5.4), metal_rust_mat, false)
	sb_roof.rotation_degrees.z = -6.0
	ChapterHelpers.spawn_hinged_door(
		sig_box, "Ch4SignalBoxDoor", "Pintu Pos Jaga Rel",
		Vector3(2.25, 0.32, 0.65), 1.30, 2.15, PI * 0.5, 92.0, door_mat, bark_mat
	)
	# Meja telegraf & telepon engkol 1966 + papan jadwal kapur + lentera gantung di Pos Jaga Rel
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/props_ch4/ch4_signal_desk_telegraph.glb", Vector3(-1.38, 0.32, 0.45), Vector3(1.02, 1.02, 1.02), PI * 0.5)
	WorldBuilder._spawn_invisible_collider(sig_box, "SignalDeskCol", Vector3(-1.38, 0.72, 0.45), Vector3(0.68, 0.80, 1.32))
	ChapterHelpers.spawn_interactable(
		sig_box, "Ch4TelegraphNoteObj", "Baca Transkrip Telegram 1966", "ch4_note_telegraph",
		Vector3(-1.15, 1.15, 0.45), Vector3(1.15, 1.1, 1.35), null, true, false
	)
	ChapterHelpers.spawn_survival_pickup(sig_box, "Ch4PickupSigHoney", Vector3(-1.25, 0.32, -0.95), "honey", "Ambil Madu Bekal Pos Sinyal", -0.4)
	ChapterHelpers.spawn_survival_pickup(station, "Ch4PickupTrackHerb", Vector3(17.5, TerrainBuilder.height_at(17.5, 8.6, false), 8.6), "herb", "Ambil Daun Herbal Tepi Rel", 0.7)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(1.2, 2.34, 0.0), Vector3(1.12, 1.12, 1.12), 0.0)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/props_ch4/ch4_railway_signal_post.glb", Vector3(5.6, 0.0, 1.8), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/ch5/ch5_office_chair.glb", Vector3(-0.35, 0.32, 0.45), Vector3(0.98, 0.98, 0.98), -1.35)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/darma_logbook.glb", Vector3(-1.32, 1.14, 0.15), Vector3(1.00, 1.00, 1.00), 0.2)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/radio_ht.glb", Vector3(-1.32, 1.14, 0.85), Vector3(1.05, 1.05, 1.05), -0.5)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-1.32, 1.14, 0.55), Vector3(1.05, 1.05, 1.05), 0.4)
	WorldBuilder._try_spawn_glb(sig_box, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-1.7, 0.32, -1.5), Vector3(1.05, 1.05, 1.05), 0.3)
	if ResourceLoader.exists("res://assets/textures/ch4_depot_schedule_board.png"):
		var sb_sched_mat: StandardMaterial3D = StandardMaterial3D.new()
		sb_sched_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch4_depot_schedule_board.png") as Texture2D
		sb_sched_mat.roughness = 0.88
		WorldBuilder._spawn_textured_quad(sig_box, "SBScheduleBoard", Vector3(-0.75, 1.92, -2.01), Vector2(1.36, 1.02), 0.0, sb_sched_mat)

	# Jendela industri pada Pos Jaga Rel
	ChapterHelpers.spawn_glb(sig_box, "SBWinN", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(0.0, 1.92, -2.28), Vector3(0.0, 180.0, 0.0), Vector3(0.85, 0.85, 0.85), ch4_overrides)
	ChapterHelpers.spawn_glb(sig_box, "SBWinS", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(0.0, 1.92, 2.28), Vector3.ZERO, Vector3(0.85, 0.85, 0.85), ch4_overrides)
	# Tuas Pemindah Jalur Rel di depan/dalam pos jaga (Blender ch4_rail_lever_base + arm!)
	ChapterHelpers.spawn_glb(sig_box, "LeverBaseMesh", "res://assets/models/ch4/ch4_rail_lever_base.glb", Vector3(0.8, 0.32, -0.9), Vector3.ZERO, Vector3.ONE, ch4_overrides)
	WorldBuilder._spawn_invisible_collider(sig_box, "LeverBaseCol", Vector3(0.8, 0.56, -0.9), Vector3(0.75, 0.50, 0.62))
	var lever_pivot: Node3D = Node3D.new()
	lever_pivot.name = "Ch4LeverPivot"
	lever_pivot.position = Vector3(0.8, 0.60, -0.9)
	lever_pivot.rotation_degrees.x = -32.0
	sig_box.add_child(lever_pivot)
	ChapterHelpers.spawn_glb(lever_pivot, "LeverArmMesh", "res://assets/models/ch4/ch4_rail_lever_arm.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, ch4_overrides)
	ChapterHelpers.spawn_interactable(
		sig_box, "Ch4LeverSwitchObj", "Tarik Tuas Pemindah Jalur Rel", "ch4_lever_switch",
		Vector3(0.8, 1.05, -0.9), Vector3(0.95, 1.35, 0.95), null, false, false
	)
	refs["lever_pivot"] = lever_pivot

	# === 7. LORI KAYU DI REL UTAMA (Ch4TimberLorry — Blender ch4_timber_lorry.glb!) — 3 Tahap Dorong ===
	var lorry_y: float = TerrainBuilder.height_at(0.0, -18.0, false)
	var lorry: Node3D = Node3D.new()
	lorry.name = "Ch4TimberLorry"
	lorry.position = Vector3(0.0, lorry_y + 0.16, -18.0)
	station.add_child(lorry)
	ChapterHelpers.spawn_glb(lorry, "TimberLorryMesh", "res://assets/models/ch4/ch4_timber_lorry.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, ch4_overrides)
	WorldBuilder._spawn_invisible_collider(lorry, "TimberLorryCol", Vector3(0.0, 0.95, 0.0), Vector3(2.25, 1.65, 4.65))
	var lorry_int: Interactable = ChapterHelpers.spawn_interactable(
		lorry, "Ch4LorryPushObj", "Dorong Lori Kayu (Tahap 1/3)", "ch4_lorry_push",
		Vector3(0.0, 1.05, 2.55), Vector3(1.9, 1.6, 1.4), null, false, false
	)
	refs["lorry"] = lorry
	refs["lorry_interact"] = lorry_int

	# === 8. TEROWONGAN BATU & GERBANG BESI TUA (z = -67..-82) + Blender arch + OmniLight3D #4 ===
	var tun_y: float = TerrainBuilder.height_at(0.0, -67.0, false)
	var tunnel: Node3D = Node3D.new()
	tunnel.name = "Ch4StoneTunnel"
	tunnel.position = Vector3(0.0, tun_y, -67.0)
	station.add_child(tunnel)
	ChapterHelpers.spawn_box(tunnel, "PortalL", Vector3(-3.8, 3.0, 0.0), Vector3(2.8, 6.0, 3.2), tunnel_stone_mat, true)
	ChapterHelpers.spawn_box(tunnel, "PortalR", Vector3(3.8, 3.0, 0.0), Vector3(2.8, 6.0, 3.2), tunnel_stone_mat, true)
	ChapterHelpers.spawn_box(tunnel, "PortalTop", Vector3(0.0, 5.1, 0.0), Vector3(10.4, 2.2, 3.4), tunnel_stone_mat, true)
	ChapterHelpers.spawn_glb(tunnel, "TunnelPortalArchMesh", "res://assets/models/ch4/ch4_tunnel_arch.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, ch4_overrides)
	ChapterHelpers.spawn_box(tunnel, "TunnelWallL", Vector3(-3.4, 2.4, -7.8), Vector3(1.4, 4.8, 15.6), tunnel_stone_mat, true)
	ChapterHelpers.spawn_box(tunnel, "TunnelWallR", Vector3(3.4, 2.4, -7.8), Vector3(1.4, 4.8, 15.6), tunnel_stone_mat, true)
	ChapterHelpers.spawn_box(tunnel, "TunnelCeiling", Vector3(0.0, 4.7, -7.8), Vector3(8.2, 1.2, 15.6), tunnel_stone_mat, true)
	ChapterHelpers.spawn_box(tunnel, "TunnelBackSeal", Vector3(0.0, 2.4, -15.4), Vector3(8.2, 4.8, 1.0), tunnel_stone_mat, true)

	# Gerbang besi tua (jebol saat lori tahap 3!)
	var t_gate: Node3D = Node3D.new()
	t_gate.name = "Ch4TunnelGate"
	t_gate.position = Vector3(0.0, 0.0, 0.5)
	tunnel.add_child(t_gate)
	var wing_l: Node3D = Node3D.new()
	wing_l.name = "GateWingL"
	wing_l.position = Vector3(-2.4, 0.0, 0.0)
	t_gate.add_child(wing_l)
	for bi: int in range(4):
		ChapterHelpers.spawn_box(wing_l, "BarL_%d" % bi, Vector3(0.35 + float(bi) * 0.58, 1.95, 0.0), Vector3(0.11, 3.9, 0.11), metal_rust_mat, false)
	ChapterHelpers.spawn_box(wing_l, "CrossL", Vector3(1.2, 1.95, 0.0), Vector3(2.4, 0.18, 0.14), metal_rust_mat, false)

	var wing_r: Node3D = Node3D.new()
	wing_r.name = "GateWingR"
	wing_r.position = Vector3(2.4, 0.0, 0.0)
	t_gate.add_child(wing_r)
	for bi: int in range(4):
		ChapterHelpers.spawn_box(wing_r, "BarR_%d" % bi, Vector3(-0.35 - float(bi) * 0.58, 1.95, 0.0), Vector3(0.11, 3.9, 0.11), metal_rust_mat, false)
	ChapterHelpers.spawn_box(wing_r, "CrossR", Vector3(-1.2, 1.95, 0.0), Vector3(2.4, 0.18, 0.14), metal_rust_mat, false)

	var gate_blocker: StaticBody3D = StaticBody3D.new()
	gate_blocker.name = "TunnelGateBlocker"
	gate_blocker.collision_layer = 1
	gate_blocker.collision_mask = 0
	var gbs: CollisionShape3D = CollisionShape3D.new()
	var gbox: BoxShape3D = BoxShape3D.new()
	gbox.size = Vector3(5.2, 4.0, 0.5)
	gbs.shape = gbox
	gbs.position = Vector3(0.0, 2.0, 0.0)
	gate_blocker.add_child(gbs)
	t_gate.add_child(gate_blocker)

	WorldBuilder._try_spawn_glb(tunnel, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(-5.5, 0.0, 2.4), Vector3(1.08, 1.08, 1.08), 0.45)
	WorldBuilder._try_spawn_glb(tunnel, "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(5.6, 0.0, 2.2), Vector3(1.05, 1.05, 1.05), -0.55)
	WorldBuilder._try_spawn_glb(t_gate, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-1.1, 2.35, 0.14), Vector3(1.18, 1.18, 1.18), 0.0)
	WorldBuilder._try_spawn_glb(t_gate, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(1.1, 2.35, 0.14), Vector3(1.18, 1.18, 1.18), 0.0)
	WorldBuilder._try_spawn_glb(t_gate, "res://assets/models/props_ch1/ch1_rusty_chain_padlock.glb", Vector3(0.0, 1.95, 0.16), Vector3(1.15, 1.15, 1.15), 0.0)
	WorldBuilder._try_spawn_glb(tunnel, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-5.2, 0.0, 4.4), Vector3(1.05, 1.05, 1.05), 0.25)
	WorldBuilder._try_spawn_glb(tunnel, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(6.6, 0.0, 4.2), Vector3(1.15, 1.15, 1.15), -0.6)

	ChapterHelpers.spawn_interactable(
		tunnel, "Ch4ExitTunnelObj", "Masuki Terowongan ke Pos Induk Kehutanan (Chapter 5)", "ch4_exit_tunnel",
		Vector3(0.0, 1.35, -9.2), Vector3(3.4, 2.4, 2.8), null, false, false
	)
	refs["tunnel_gate"] = t_gate
	refs["tunnel_blocker"] = gate_blocker

	# === 9. Monster berkeliaran ditiadakan (diganti adegan lari blockbuster QTE Temple-Run saat masuk Chapter 4!) ===
	refs["hunter"] = null

	# Optimasi DC & shadow hygiene untuk Stasiun Loko Tua & Depo Rel (termasuk 2 gerbong timur)
	ChapterHelpers.apply_prop_cull(gate_s, 54.0, 1.35, 26.0)
	ChapterHelpers.apply_prop_cull(car, 54.0, 1.30, 26.0)
	ChapterHelpers.apply_prop_cull(depot, 66.0, 1.40, 30.0)
	ChapterHelpers.apply_prop_cull(car1, 56.0, 1.30, 28.0)
	ChapterHelpers.apply_prop_cull(car2, 56.0, 1.30, 28.0)
	ChapterHelpers.apply_prop_cull(shelter, 52.0, 1.30, 24.0)
	ChapterHelpers.apply_prop_cull(sig_box, 52.0, 1.30, 24.0)
	ChapterHelpers.apply_prop_cull(lorry, 50.0, 1.25, 24.0)
	ChapterHelpers.apply_prop_cull(tunnel, 66.0, 1.35, 30.0)

	# 3 Gerbang Sub-Zona Eksplorasi Stasiun Loko Tua (bertekstur PBR penuh, terbuka setelah pelarian Bab 4 selesai)
	var mat_gate_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_carriage_wood.png", "res://assets/textures/ch4_carriage_wood.png", Color(0.76, 0.72, 0.68), 0.90, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch4_carriage_wood_normal.png", "res://assets/textures/ch4_carriage_wood_normal.png")
	var mat_gate_iron: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_loco_iron_oil.jpg", "res://assets/textures/ch4_loco_iron_oil.jpg", Color(0.54, 0.50, 0.46), 0.78, 0.42, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch4_loco_iron_oil_normal.png", "res://assets/textures/ch4_loco_iron_oil_normal.png")
	var mat_gate_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/ch4_tunnel_stone.png", "res://assets/textures/ch4_tunnel_stone.png", Color(0.70, 0.68, 0.66), 0.92, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/ch4_tunnel_stone_normal.png", "res://assets/textures/ch4_tunnel_stone_normal.png")
	var sub_gates: Array[Dictionary] = [
		{
			"name": "Ch4GateGerbong",
			"x": 30.0,
			"z": 4.0,
			"rot_y": -90.0,
			"action": "ch4_enter_gerbong",
			"prompt": "Menuju Jalur Rel Mati & Deretan Gerbong Kayu",
			"mat_post": mat_gate_iron,
		},
		{
			"name": "Ch4GateSinyal",
			"x": -32.0,
			"z": -20.0,
			"rot_y": 90.0,
			"action": "ch4_enter_sinyal",
			"prompt": "Menuju Bukit Gardu Sinyal & Rumah Wesel",
			"mat_post": mat_gate_wood,
		},
		{
			"name": "Ch4GateBengkel",
			"x": -24.0,
			"z": -48.0,
			"rot_y": 45.0,
			"action": "ch4_enter_bengkel",
			"prompt": "Menuju Bengkel Lokomotif & Gudang Batu Bara",
			"mat_post": mat_gate_stone,
		},
	]
	for sg: Dictionary in sub_gates:
		var gx: float = float(sg["x"])
		var gz: float = float(sg["z"])
		var gy: float = TerrainBuilder.height_at(gx, gz, false)
		var gate_n: Node3D = Node3D.new()
		gate_n.name = str(sg["name"])
		gate_n.position = Vector3(gx, gy, gz)
		gate_n.rotation_degrees.y = float(sg["rot_y"])
		station.add_child(gate_n)
		var mp: StandardMaterial3D = sg["mat_post"] as StandardMaterial3D
		ChapterHelpers.spawn_box(gate_n, "PillarL", Vector3(-1.85, 1.55, 0.0), Vector3(0.28, 3.1, 0.28), mp, true)
		ChapterHelpers.spawn_box(gate_n, "PillarR", Vector3(1.85, 1.55, 0.0), Vector3(0.28, 3.1, 0.28), mp, true)
		ChapterHelpers.spawn_box(gate_n, "HeaderBeam", Vector3(0.0, 3.15, 0.0), Vector3(4.2, 0.26, 0.34), mat_gate_wood, false)
		ChapterHelpers.spawn_box(gate_n, "SignPlank", Vector3(0.0, 2.72, 0.16), Vector3(2.8, 0.42, 0.08), mat_gate_iron, false)
		ChapterHelpers.spawn_box(gate_n, "BaseL", Vector3(-1.85, 0.22, 0.0), Vector3(0.55, 0.44, 0.55), mat_gate_stone, true)
		ChapterHelpers.spawn_box(gate_n, "BaseR", Vector3(1.85, 0.22, 0.0), Vector3(0.55, 0.44, 0.55), mat_gate_stone, true)
		var l_gate: OmniLight3D = OmniLight3D.new()
		l_gate.position = Vector3(0.0, 2.65, 0.45)
		l_gate.light_color = Color(1.0, 0.62, 0.28)
		l_gate.light_energy = 1.35
		l_gate.omni_range = 8.5
		l_gate.shadow_enabled = false
		gate_n.add_child(l_gate)
		ChapterHelpers.spawn_interactable(gate_n, "Int_" + str(sg["action"]), str(sg["prompt"]), str(sg["action"]), Vector3(0.0, 1.25, 0.0), Vector3(3.4, 2.6, 2.4))
		ChapterHelpers.apply_prop_cull(gate_n, 54.0, 1.30, 26.0)

	# Titik persembunyian stealth Bab 4 (sinergi Tahan Napas melawan Pemburu Kabut)
	ChapterHelpers.spawn_hide_spot(station, "Ch4HideSpotCarriage", "Bersembunyi di Celah Peti Gerbong", Vector3(14.0, TerrainBuilder.height_at(14.0, -4.0, false), -4.0), -90.0)
	ChapterHelpers.spawn_hide_spot(station, "Ch4HideSpotDepot", "Bersembunyi di Bilik Perkakas Depo", Vector3(-12.5, TerrainBuilder.height_at(-12.5, -14.0, false), -14.0), 45.0)

	world_root.set_meta("ch4_refs", refs)


static func _build_rusty_carriage(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	wood_mat: Material,
	metal_mat: Material,
	door_mat: Material,
	bark_mat: Material,
	door_name: String,
	door_label: String
) -> Node3D:
	var car: Node3D = Node3D.new()
	car.name = node_name
	car.position = pos
	parent.add_child(car)

	ChapterHelpers.spawn_box(car, "UnderFrame", Vector3(0.0, 0.34, 0.0), Vector3(4.0, 0.36, 9.6), metal_mat, true)
	ChapterHelpers.spawn_wall(car, "WallEast", Vector3(1.92, 1.88, 0.0), 9.4, 2.7, 0.18, 90.0, wood_mat, true)
	ChapterHelpers.spawn_wall(car, "WallNorth", Vector3(0.0, 1.88, -4.68), 4.0, 2.7, 0.18, 0.0, wood_mat, true)
	ChapterHelpers.spawn_wall(car, "WallSouth", Vector3(0.0, 1.88, 4.68), 4.0, 2.7, 0.18, 0.0, wood_mat, true)
	# Sisi barat (-X menghadap rel utama) punya bukaan pintu geser/engsel
	ChapterHelpers.spawn_wall(car, "WallWestS", Vector3(-1.92, 1.88, 2.75), 3.9, 2.7, 0.18, 90.0, wood_mat, true)
	ChapterHelpers.spawn_wall(car, "WallWestN", Vector3(-1.92, 1.88, -2.75), 3.9, 2.7, 0.18, 90.0, wood_mat, true)
	ChapterHelpers.spawn_wall(car, "WallWestTop", Vector3(-1.92, 2.95, 0.0), 1.6, 0.56, 0.18, 90.0, wood_mat, true)
	ChapterHelpers.spawn_box(car, "CarRoof", Vector3(0.0, 3.32, 0.0), Vector3(4.4, 0.18, 10.2), metal_mat, false)
	ChapterHelpers.spawn_glb(car, "CarriageFrameMesh", "res://assets/models/ch4/ch4_carriage_frame.glb", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, {"iron": metal_mat, "wood": wood_mat})

	ChapterHelpers.spawn_hinged_door(
		car, door_name, door_label,
		Vector3(-1.92, 0.52, -0.72), 1.44, 2.15, PI * 0.5, -95.0, door_mat, bark_mat
	)
	# Muatan interior gerbong kayu (Blender GLB) agar tidak kosong melompong saat dibuka
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(0.75, 0.52, -2.65), Vector3(1.05, 1.05, 1.05), 0.22)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(0.65, 0.52, 2.45), Vector3(0.95, 0.95, 0.95), -0.65)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-0.35, 0.54, 1.85), Vector3(1.15, 1.15, 1.15), 0.85)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-0.8, 0.52, -3.1), Vector3(1.00, 1.00, 1.00), -0.35)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/fuel_jerrycan.glb", Vector3(0.9, 0.52, -0.6), Vector3(1.05, 1.05, 1.05), 0.45)
	WorldBuilder._try_spawn_glb(car, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(0.75, 1.22, -2.65), Vector3(1.05, 1.05, 1.05), -0.2)
	return car


static func _build_rail_multimeshes(parent: Node3D, sleeper_mat: Material, rail_mat: Material) -> void:
	# 1) MultiMesh Bantalan Rel Kayu (utama z=116..-75.76 + cabang Depo + cabang Gerbong)
	var sleeper_xforms: Array[Transform3D] = []
	for i: int in range(142):
		var rz: float = 116.0 - float(i) * 1.36
		var ry: float = TerrainBuilder.height_at(0.0, rz, false)
		sleeper_xforms.append(Transform3D(Basis.IDENTITY, Vector3(0.0, ry + 0.06, rz)))
	# Cabang barat ke Depo Loko (x = -2..-18, z = -4)
	for i: int in range(14):
		var bx: float = -2.0 - float(i) * 1.25
		var by: float = TerrainBuilder.height_at(bx, -4.0, false)
		sleeper_xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(bx, by + 0.06, -4.0)))
	# Cabang timur menuju Gerbong (x = 2..20, z = 14..-22 diagonal)
	for i: int in range(28):
		var tz: float = 16.0 - float(i) * 1.36
		var ty: float = TerrainBuilder.height_at(20.0, tz, false)
		sleeper_xforms.append(Transform3D(Basis.IDENTITY, Vector3(20.0, ty + 0.06, tz)))

	var sl_mesh: BoxMesh = BoxMesh.new()
	sl_mesh.size = Vector3(2.35, 0.14, 0.24)
	var sl_mm: MultiMesh = MultiMesh.new()
	sl_mm.transform_format = MultiMesh.TRANSFORM_3D
	sl_mm.mesh = sl_mesh
	sl_mm.instance_count = sleeper_xforms.size()
	for i: int in range(sleeper_xforms.size()):
		sl_mm.set_instance_transform(i, sleeper_xforms[i])
	var sl_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	sl_mmi.name = "Ch4RailSleepersMM"
	sl_mmi.multimesh = sl_mm
	sl_mmi.material_override = sleeper_mat
	sl_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sl_mmi)

	# 2) MultiMesh Batang Rel Besi Berkarat
	var rail_xforms: Array[Transform3D] = []
	for seg_i: int in range(39):
		var sz: float = 115.0 - float(seg_i) * 5.0
		var sy: float = TerrainBuilder.height_at(0.0, sz, false)
		for side_x: float in [-0.78, 0.78]:
			rail_xforms.append(Transform3D(Basis.IDENTITY, Vector3(side_x, sy + 0.17, sz)))
	# Rel timur di jalur gerbong
	for seg_i: int in range(8):
		var ez: float = 14.0 - float(seg_i) * 5.0
		var ey: float = TerrainBuilder.height_at(20.0, ez, false)
		for side_x: float in [19.22, 20.78]:
			rail_xforms.append(Transform3D(Basis.IDENTITY, Vector3(side_x, ey + 0.17, ez)))
	# Rel cabang barat ke Depo
	for seg_i: int in range(4):
		var wx: float = -4.0 - float(seg_i) * 4.5
		var wy: float = TerrainBuilder.height_at(wx, -4.0, false)
		for side_z: float in [-4.78, -3.22]:
			rail_xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(wx, wy + 0.17, side_z)))

	var rl_mesh: BoxMesh = BoxMesh.new()
	rl_mesh.size = Vector3(0.11, 0.14, 5.10)
	var rl_mm: MultiMesh = MultiMesh.new()
	rl_mm.transform_format = MultiMesh.TRANSFORM_3D
	rl_mm.mesh = rl_mesh
	rl_mm.instance_count = rail_xforms.size()
	for i: int in range(rail_xforms.size()):
		rl_mm.set_instance_transform(i, rail_xforms[i])
	var rl_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rl_mmi.name = "Ch4RailBarsMM"
	rl_mmi.multimesh = rl_mm
	rl_mmi.material_override = rail_mat
	rl_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(rl_mmi)

	# 3) MultiMesh Semak & Ilalang Liar pinggir jalur rel (1 draw call)
	var weed_st: SurfaceTool = SurfaceTool.new()
	weed_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a_deg: float in [0.0, 60.0, 120.0]:
		var b: Basis = Basis(Vector3.UP, deg_to_rad(a_deg))
		var p0: Vector3 = b * Vector3(-0.52, 0.0, 0.0)
		var p1: Vector3 = b * Vector3(0.52, 0.0, 0.0)
		var p2: Vector3 = b * Vector3(0.42, 1.15, 0.08)
		var p3: Vector3 = b * Vector3(-0.42, 1.15, -0.08)
		weed_st.set_uv(Vector2(0, 1)); weed_st.add_vertex(p0)
		weed_st.set_uv(Vector2(1, 1)); weed_st.add_vertex(p1)
		weed_st.set_uv(Vector2(1, 0)); weed_st.add_vertex(p2)
		weed_st.set_uv(Vector2(0, 1)); weed_st.add_vertex(p0)
		weed_st.set_uv(Vector2(1, 0)); weed_st.add_vertex(p2)
		weed_st.set_uv(Vector2(0, 0)); weed_st.add_vertex(p3)
	weed_st.generate_normals()
	var weed_mesh: ArrayMesh = weed_st.commit()

	var weed_mat: StandardMaterial3D = StandardMaterial3D.new()
	weed_mat.albedo_color = Color(0.24, 0.30, 0.18)
	weed_mat.roughness = 0.94
	weed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var leaf_tex: Texture2D = ChapterHelpers.load_tex_fallback("res://assets/textures/tropical_fern_bush_alpha.png", "res://assets/textures/jungle_leaf_alpha.png")
	if leaf_tex != null:
		weed_mat.albedo_texture = leaf_tex
		weed_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		weed_mat.alpha_scissor_threshold = 0.35

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 40404
	var weed_xforms: Array[Transform3D] = []
	var tries: int = 0
	while weed_xforms.size() < 250 and tries < 1500:
		tries += 1
		var wx: float = rng.randf_range(-58.0, 58.0)
		var wz: float = rng.randf_range(-68.0, 114.0)
		if absf(wx) < 3.6:
			continue
		if absf(wx - 20.0) < 4.5 and wz > -24.0 and wz < 18.0:
			continue
		if wx > -31.0 and wx < -16.0 and wz > -14.0 and wz < 6.0:
			continue
		if Vector2(wx + 16.5, wz - 36.0).length() < 5.5:
			continue
		if Vector2(wx + 11.5, wz + 26.0).length() < 5.0:
			continue
		var wy: float = TerrainBuilder.height_at(wx, wz, false)
		var sc: float = rng.randf_range(0.65, 1.35)
		var wb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.75, 1.2), sc))
		weed_xforms.append(Transform3D(wb, Vector3(wx, wy - 0.04, wz)))

	var weed_mm: MultiMesh = MultiMesh.new()
	weed_mm.transform_format = MultiMesh.TRANSFORM_3D
	weed_mm.mesh = weed_mesh
	weed_mm.instance_count = weed_xforms.size()
	for i: int in range(weed_xforms.size()):
		weed_mm.set_instance_transform(i, weed_xforms[i])
	var weed_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	weed_mmi.name = "Ch4RailWeedsMM"
	weed_mmi.multimesh = weed_mm
	weed_mmi.material_override = weed_mat
	weed_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weed_mmi.visibility_range_end = 68.0
	parent.add_child(weed_mmi)
