class_name WorldBuilder
extends RefCounted

# Membangun struktur & objek interaksi Chapter 1 (Pos Sektor IV) dan Chapter 2 (Hutan Larangan).
# Memanfaatkan model .glb asli dari assets/models/ dengan fallback mesh ringan yang aman di GLES3.


static func build_chapter_1(parent: Node3D) -> Dictionary:
	var result: Dictionary = {"house_lights": [] as Array[OmniLight3D], "guardian": null}

	# 1. Jalan Aspal di z = 52
	var road_mat: StandardMaterial3D = StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.14, 0.15, 0.16)
	road_mat.roughness = 0.92
	_spawn_box(parent, "AsphaltRoad", Vector3(0.0, TerrainBuilder.height_at(0.0, 52.0, false) + 0.04, 52.0), Vector3(110.0, 0.12, 7.2), road_mat, true)

	# 2. Rumah Pos Pengawasan Sektor IV di (0, 0, 0)
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var wall_mat: StandardMaterial3D = _textured_mat("res://assets/textures/weathered_wall.png", Color(0.68, 0.65, 0.58), 0.9)
	var wood_mat: StandardMaterial3D = _textured_mat("res://assets/textures/wood_teak.png", Color(0.42, 0.28, 0.18), 0.86)
	var floor_mat: StandardMaterial3D = _textured_mat("res://assets/textures/heritage_tile.png", Color(0.55, 0.52, 0.46), 0.85)
	var roof_mat: StandardMaterial3D = _textured_mat("res://assets/textures/rusted_metal.png", Color(0.32, 0.24, 0.20), 0.82)

	# Lantai & beranda depan
	_spawn_box(parent, "PostFloor", Vector3(0.0, base_y + 0.15, 0.5), Vector3(7.6, 0.3, 9.2), floor_mat, true)
	# Dinding belakang, kiri, kanan, dan depan (dengan pintu masuk lebar 1.8m di z = +3.6)
	_spawn_box(parent, "PostWallBack", Vector3(0.0, base_y + 1.8, -3.9), Vector3(7.6, 3.2, 0.28), wall_mat, true)
	_spawn_box(parent, "PostWallLeft", Vector3(-3.7, base_y + 1.8, -0.15), Vector3(0.28, 3.2, 7.6), wall_mat, true)
	_spawn_box(parent, "PostWallRight", Vector3(3.7, base_y + 1.8, -0.15), Vector3(0.28, 3.2, 7.6), wall_mat, true)
	_spawn_box(parent, "PostWallFrontL", Vector3(-2.35, base_y + 1.8, 3.6), Vector3(2.9, 3.2, 0.28), wall_mat, true)
	_spawn_box(parent, "PostWallFrontR", Vector3(2.35, base_y + 1.8, 3.6), Vector3(2.9, 3.2, 0.28), wall_mat, true)
	_spawn_box(parent, "PostWallFrontTop", Vector3(0.0, base_y + 2.95, 3.6), Vector3(2.0, 0.9, 0.28), wall_mat, true)
	# Atap
	_spawn_box(parent, "PostRoof", Vector3(0.0, base_y + 3.55, 0.4), Vector3(8.6, 0.35, 10.2), roof_mat, true)
	# Tiang beranda
	_spawn_box(parent, "PorchPostL", Vector3(-3.4, base_y + 1.8, 4.8), Vector3(0.22, 3.2, 0.22), wood_mat, true)
	_spawn_box(parent, "PorchPostR", Vector3(3.4, base_y + 1.8, 4.8), Vector3(0.22, 3.2, 0.22), wood_mat, true)

	# Kaca jendela (dipisah 0.16m dari dinding untuk anti z-fighting di GPU mobile!)
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.18, 0.26, 0.30, 1.0)
	glass_mat.roughness = 0.2
	glass_mat.metallic = 0.25
	_spawn_box(parent, "WindowLeft", Vector3(-3.88, base_y + 1.9, 0.2), Vector3(0.06, 1.1, 1.6), glass_mat, false)
	_spawn_box(parent, "WindowRight", Vector3(3.88, base_y + 1.9, 0.2), Vector3(0.06, 1.1, 1.6), glass_mat, false)

	# Meja arsip & rak buku (.glb)
	_spawn_box(parent, "Desk", Vector3(-1.4, base_y + 0.65, -2.2), Vector3(2.4, 0.85, 1.0), wood_mat, true)
	_try_spawn_glb(parent, "res://assets/models/archive_bookshelf.glb", Vector3(2.6, base_y + 0.3, -3.1), Vector3.ONE * 1.0, 0.0)

	# Lampu beranda & lampu interior (GLES3-safe: tanpa shadow, pakai distance_fade)
	var porch_light: OmniLight3D = _spawn_local_light(parent, "PorchLight", Vector3(0.0, base_y + 3.05, 4.35), Color(1.0, 0.72, 0.38), 2.4, 14.0)
	var inside_light: OmniLight3D = _spawn_local_light(parent, "InsideLight", Vector3(0.0, base_y + 3.0, -0.5), Color(1.0, 0.82, 0.56), 0.7, 11.0)
	(result["house_lights"] as Array[OmniLight3D]).append(porch_light)
	(result["house_lights"] as Array[OmniLight3D]).append(inside_light)

	# 3. Interaksi Cerita Chapter 1
	# a) Buku Log Pak Darma di meja arsip
	_spawn_interactable(
		parent, "LogbookObj", "Periksa Buku Log Pak Darma", "read_logbook",
		Vector3(-1.9, base_y + 1.18, -2.15), Vector3(0.55, 0.2, 0.42),
		Color(0.65, 0.48, 0.26), "res://assets/models/darma_logbook.glb", false, false
	)
	# b) Radio HT di meja jaga
	_spawn_interactable(
		parent, "RadioObj", "Gunakan Radio HT", "use_radio",
		Vector3(-0.7, base_y + 1.22, -2.15), Vector3(0.4, 0.45, 0.32),
		Color(0.22, 0.26, 0.24), "res://assets/models/radio_ht.glb", false, false
	)
	# c) Jeriken Bahan Bakar di gudang samping kanan pos
	var fuel_y: float = TerrainBuilder.height_at(5.8, -1.5, false)
	_spawn_interactable(
		parent, "FuelObj", "Ambil Jeriken Bahan Bakar", "pickup_fuel",
		Vector3(5.8, fuel_y + 0.42, -1.5), Vector3(0.48, 0.62, 0.36),
		Color(0.76, 0.18, 0.14), "", true, true
	)
	# d) Genset di belakang pos
	var gen_y: float = TerrainBuilder.height_at(0.0, -6.2, false)
	_spawn_interactable(
		parent, "GensetObj", "Nyalakan Genset Pos", "start_genset",
		Vector3(0.0, gen_y + 0.65, -6.2), Vector3(1.35, 1.05, 0.95),
		Color(0.55, 0.22, 0.16), "res://assets/models/genset.glb", false, false
	)
	# e) Peti Suplai Lapangan di pinggir jalan aspal (mudah terlihat & diambil di Android!)
	var sup_y: float = TerrainBuilder.height_at(4.2, 47.6, false)
	_spawn_interactable(
		parent, "RoadSupplyObj", "Ambil Peti Suplai (Parang & Baterai)", "pickup_road_supply",
		Vector3(4.2, sup_y + 0.52, 47.6), Vector3(1.15, 0.72, 0.85),
		Color(0.76, 0.56, 0.22), "res://assets/models/keris_chest.glb", true, true
	)
	_spawn_local_light(parent, "SupplyBeacon", Vector3(4.2, sup_y + 1.5, 47.6), Color(1.0, 0.68, 0.24), 1.4, 9.0)

	# f) 3 Patok Batas Hutan Sektor IV
	var patok_coords: Array[Vector2] = [
		Vector2(-15.0, 22.0),
		Vector2(16.0, 12.0),
		Vector2(-14.0, -24.0),
	]
	for idx: int in range(patok_coords.size()):
		var pt: Vector2 = patok_coords[idx]
		var py: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		_spawn_interactable(
			parent, "Patok_%d" % idx, "Periksa Patok Batas #%d" % (idx + 1), "patok_%d" % idx,
			Vector3(pt.x, py + 0.85, pt.y), Vector3(0.45, 1.7, 0.45),
			Color(0.84, 0.78, 0.66), "", true, false
		)
		_spawn_local_light(parent, "PatokLight_%d" % idx, Vector3(pt.x, py + 2.0, pt.y), Color(0.95, 0.55, 0.22), 1.1, 8.0)

	# g) Gerbang Hutan Larangan (menuju Chapter 2) di Utara (z = -44)
	var gate_y: float = TerrainBuilder.height_at(0.0, -44.0, false)
	_spawn_box(parent, "GatePillarL", Vector3(-2.6, gate_y + 2.1, -44.0), Vector3(0.55, 4.2, 0.55), wood_mat, true)
	_spawn_box(parent, "GatePillarR", Vector3(2.6, gate_y + 2.1, -44.0), Vector3(0.55, 4.2, 0.55), wood_mat, true)
	_spawn_box(parent, "GateBeam", Vector3(0.0, gate_y + 4.1, -44.0), Vector3(6.2, 0.45, 0.55), wood_mat, true)
	_spawn_interactable(
		parent, "ForbiddenGate", "Masuk Hutan Larangan (Chapter 2)", "enter_chapter_2",
		Vector3(0.0, gate_y + 1.4, -43.6), Vector3(3.4, 2.6, 0.6),
		Color(0.45, 0.24, 0.14), "", false, false
	)
	_spawn_local_light(parent, "GateLantern", Vector3(0.0, gate_y + 3.6, -43.5), Color(0.95, 0.36, 0.16), 2.2, 13.0)

	return result


static func build_chapter_2(parent: Node3D) -> Dictionary:
	var result: Dictionary = {"house_lights": [] as Array[OmniLight3D], "guardian": null}

	var wood_mat: StandardMaterial3D = _textured_mat("res://assets/textures/village_wood_aged.png", Color(0.36, 0.26, 0.18), 0.9)
	var rock_mat: StandardMaterial3D = _textured_mat("res://assets/textures/cave_limestone.png", Color(0.24, 0.26, 0.24), 0.95)
	var tent_mat: StandardMaterial3D = StandardMaterial3D.new()
	tent_mat.albedo_color = Color(0.28, 0.34, 0.24)
	tent_mat.roughness = 0.9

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
	_spawn_local_light(parent, "ExitLantern", Vector3(0.0, exit_y + 3.4, -31.5), Color(0.95, 0.68, 0.28), 1.8, 12.0)

	# 2. Kamp Pembalak Liar di (-7.0, -12.0)
	var camp_y: float = TerrainBuilder.height_at(-7.0, -12.0, true)
	_spawn_box(parent, "LoggerTent", Vector3(-8.4, camp_y + 1.0, -12.5), Vector3(2.8, 2.0, 3.2), tent_mat, true)
	_spawn_box(parent, "LoggerCrate", Vector3(-5.8, camp_y + 0.45, -11.2), Vector3(1.1, 0.9, 1.1), wood_mat, true)
	_spawn_local_light(parent, "CampFireLight", Vector3(-6.4, camp_y + 0.9, -12.6), Color(1.0, 0.46, 0.14), 2.4, 14.0)
	_spawn_interactable(
		parent, "CampNoteObj", "Baca Catatan Pembalak Liar", "ch2_camp_note",
		Vector3(-5.8, camp_y + 1.02, -11.2), Vector3(0.5, 0.16, 0.4),
		Color(0.86, 0.80, 0.64), "res://assets/models/darma_logbook.glb", true, false
	)

	# 3. Pohon Tumbang Penghalang Jalur di (0.0, 8.0) - butuh 3 tebasan
	var log_y: float = TerrainBuilder.height_at(0.0, 8.0, true)
	_spawn_interactable(
		parent, "FallenTreeObj", "Tebas Pohon Tumbang (0/3)", "ch2_chop_tree",
		Vector3(0.0, log_y + 0.85, 8.0), Vector3(6.4, 1.65, 1.25),
		Color(0.32, 0.22, 0.14), "", false, false
	)

	# 4. Lencana Pak Darma di Jalur Tebing (4.5, 22.0)
	var badge_y: float = TerrainBuilder.height_at(4.5, 22.0, true)
	_spawn_interactable(
		parent, "DarmaBadgeObj", "Ambil Lencana Polhut Pak Darma", "ch2_badge",
		Vector3(4.5, badge_y + 0.35, 22.0), Vector3(0.45, 0.25, 0.45),
		Color(0.94, 0.78, 0.22), "", true, true
	)
	_spawn_local_light(parent, "BadgeGlow", Vector3(4.5, badge_y + 0.9, 22.0), Color(1.0, 0.82, 0.3), 1.0, 7.0)

	# 5. Repeater HT Darurat dekat mulut gua (-3.5, 35.0)
	var rep_y: float = TerrainBuilder.height_at(-3.5, 35.0, true)
	_spawn_interactable(
		parent, "RepeaterObj", "Nyalakan Repeater HT Darurat", "ch2_repeater",
		Vector3(-3.5, rep_y + 0.75, 35.0), Vector3(0.75, 1.3, 0.65),
		Color(0.28, 0.34, 0.30), "res://assets/models/radio_ht.glb", true, false
	)
	_spawn_local_light(parent, "RepeaterLight", Vector3(-3.5, rep_y + 1.8, 35.0), Color(0.22, 0.85, 0.42), 1.3, 9.0)

	# 6. Gua Petilasan Batu (z = 40..52)
	var cave_y: float = TerrainBuilder.height_at(0.0, 44.0, true)
	_spawn_box(parent, "CaveWallL", Vector3(-4.6, cave_y + 2.6, 46.0), Vector3(2.4, 5.4, 14.0), rock_mat, true)
	_spawn_box(parent, "CaveWallR", Vector3(4.6, cave_y + 2.6, 46.0), Vector3(2.4, 5.4, 14.0), rock_mat, true)
	_spawn_box(parent, "CaveRoof", Vector3(0.0, cave_y + 5.2, 46.0), Vector3(11.6, 1.8, 14.0), rock_mat, true)
	_spawn_box(parent, "CaveBack", Vector3(0.0, cave_y + 2.6, 52.8), Vector3(11.6, 5.4, 1.8), rock_mat, true)
	# Batu Altar & Buku Log Terakhir Pak Darma di ujung gua (0.0, 49.5)
	_spawn_box(parent, "CaveAltar", Vector3(0.0, cave_y + 0.55, 49.6), Vector3(1.8, 1.1, 1.2), rock_mat, true)
	_spawn_interactable(
		parent, "FinalLogObj", "Ambil Buku Log Terakhir Pak Darma", "ch2_final_log",
		Vector3(0.0, cave_y + 1.22, 49.6), Vector3(0.65, 0.25, 0.5),
		Color(0.84, 0.66, 0.34), "res://assets/models/darma_logbook.glb", true, true
	)
	_spawn_local_light(parent, "AltarGlow", Vector3(0.0, cave_y + 2.1, 49.6), Color(0.85, 0.28, 0.16), 1.9, 11.0)

	# 7. Penjaga Hutan Larangan (sosok bayangan berpatroli dekat gua)
	var guardian: Node3D = Node3D.new()
	guardian.name = "Ch2Guardian"
	guardian.position = Vector3(1.5, cave_y + 1.35, 41.5)
	var g_mesh: MeshInstance3D = MeshInstance3D.new()
	var cap: CapsuleMesh = CapsuleMesh.new()
	cap.radius = 0.42
	cap.height = 2.45
	g_mesh.mesh = cap
	var g_mat: StandardMaterial3D = StandardMaterial3D.new()
	g_mat.albedo_color = Color(0.04, 0.05, 0.06)
	g_mat.emission_enabled = true
	g_mat.emission = Color(0.55, 0.08, 0.06)
	g_mat.emission_energy_multiplier = 0.6
	g_mesh.material_override = g_mat
	guardian.add_child(g_mesh)
	parent.add_child(guardian)
	result["guardian"] = guardian

	return result


static func _textured_mat(tex_path: String, tint: Color, roughness: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = ResourceLoader.load(tex_path) as Texture2D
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
	light.shadow_enabled = false # Krusial untuk batas 8-light GLES3 di Android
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
