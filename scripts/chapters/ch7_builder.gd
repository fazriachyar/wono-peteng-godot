class_name Ch7Builder
extends RefCounted

# Stub modular Chapter 7 — Jantung Wono Peteng (Finale)


static func build(world_root: Node3D) -> void:
	var hub: Node3D = Node3D.new()
	hub.name = "Ch7HeartSanctumHub"
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	hub.position = Vector3(0.0, base_y, 0.0)
	world_root.add_child(hub)

	var cliff_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/cliff_rock_dark.png",
		"res://assets/textures/cliff_rock_dark.png",
		Color(0.46, 0.48, 0.52), 0.94, 0.0, Vector3(2.5, 2.5, 1.0), true,
		"res://assets/textures/cliff_rock_dark_normal.png",
		"res://assets/textures/cliff_rock_dark_normal.png"
	)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.48, 0.54, 0.52), 0.94, 0.0, Vector3(2.2, 2.2, 1.0), true,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.42, 0.44, 0.40), 0.96, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/mossy_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)

	# Pelataran altar & gerbang batu purba Jantung Wono Peteng
	ChapterHelpers.spawn_box(hub, "SanctumFloor", Vector3(0.0, 0.16, -4.5), Vector3(13.0, 0.32, 13.0), cliff_mat, true)
	ChapterHelpers.spawn_box(hub, "AltarPlatform", Vector3(0.0, 0.62, -6.5), Vector3(3.8, 0.60, 2.6), stone_mat, true)
	ChapterHelpers.spawn_box(hub, "ArchPillarL", Vector3(-3.6, 2.9, -8.5), Vector3(1.1, 5.8, 1.1), cliff_mat, true)
	ChapterHelpers.spawn_box(hub, "ArchPillarR", Vector3(3.6, 2.9, -8.5), Vector3(1.1, 5.8, 1.1), cliff_mat, true)
	ChapterHelpers.spawn_box(hub, "ArchCrossBeam", Vector3(0.0, 5.6, -8.5), Vector3(9.4, 0.9, 1.2), cliff_mat, false)

	ChapterHelpers.spawn_local_light(hub, "SanctumCrimsonGlow", Vector3(0.0, 2.6, -7.2), Color(0.92, 0.22, 0.18), 1.9, 18.0)
	ChapterHelpers.spawn_local_light(hub, "SanctumTealRim", Vector3(0.0, 1.9, -2.5), Color(0.28, 0.72, 0.74), 1.15, 14.0)
	ChapterHelpers.spawn_info_sign(hub, "Ch7Sign", Vector3(0.0, 0.0, 3.8), "CHAPTER 7 — JANTUNG WONO PETENG", "Klimaks Akhir & 3 Ending Utama (stub Fase 1)", bark_mat)
