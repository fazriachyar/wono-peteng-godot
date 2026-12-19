class_name Ch5Builder
extends RefCounted

# Stub modular Chapter 5 — Pos Lama & Arsip 1966


static func build(world_root: Node3D) -> void:
	var hub: Node3D = Node3D.new()
	hub.name = "Ch5OldPostHub"
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	hub.position = Vector3(0.0, base_y, 0.0)
	world_root.add_child(hub)

	var wall_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/weathered_wall.png",
		"res://assets/textures/weathered_wall.png",
		Color(0.68, 0.66, 0.60), 0.94, 0.0, Vector3(2.2, 1.8, 1.0), true,
		"res://assets/textures/weathered_wall_normal.png",
		"res://assets/textures/weathered_wall_normal.png"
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
		Color(0.50, 0.38, 0.30), 0.88, 0.0, Vector3.ONE
	)
	var roof_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/rusted_metal.png",
		"res://assets/textures/rusted_metal.png",
		Color(0.52, 0.44, 0.38), 0.86, 0.32, Vector3(2.5, 2.5, 1.0), true
	)

	ChapterHelpers.spawn_box(hub, "ArchivePad", Vector3(0.0, 0.16, -4.4), Vector3(9.6, 0.32, 7.2), wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveBack", Vector3(0.0, 1.82, -7.8), 9.4, 3.1, 0.26, 0.0, wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveLeft", Vector3(-4.6, 1.82, -4.4), 7.0, 3.1, 0.26, 90.0, wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveRight", Vector3(4.6, 1.82, -4.4), 7.0, 3.1, 0.26, 90.0, wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveFrontL", Vector3(-2.65, 1.82, -1.0), 3.9, 3.1, 0.26, 0.0, wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveFrontR", Vector3(2.65, 1.82, -1.0), 3.9, 3.1, 0.26, 0.0, wall_mat, true)
	ChapterHelpers.spawn_wall(hub, "ArchiveFrontTop", Vector3(0.0, 2.95, -1.0), 1.6, 0.84, 0.26, 0.0, wall_mat, true)
	ChapterHelpers.spawn_box(hub, "ArchiveRoof", Vector3(0.0, 3.45, -4.4), Vector3(10.6, 0.20, 8.2), roof_mat, false)
	ChapterHelpers.spawn_box(hub, "ArchiveDesk", Vector3(-1.8, 0.72, -5.0), Vector3(2.2, 0.80, 0.90), wood_mat, true)

	ChapterHelpers.spawn_hinged_door(
		hub, "Ch5ArchiveDoor", "Pintu Ruang Arsip 1966",
		Vector3(-0.70, 0.32, -1.0), 1.40, 2.22, 0.0, -90.0, door_mat, wood_mat
	)
	ChapterHelpers.spawn_local_light(hub, "Ch5WarmLamp", Vector3(0.0, 2.85, -3.2), Color(0.95, 0.76, 0.44), 1.55, 16.0)
	ChapterHelpers.spawn_info_sign(hub, "Ch5Sign", Vector3(0.0, 0.0, 2.8), "CHAPTER 5 — POS LAMA 1966", "Arsip Lama & Nasib Pak Hendra (stub Fase 1)", wood_mat)
