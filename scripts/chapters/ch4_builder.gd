class_name Ch4Builder
extends RefCounted

# Stub modular Chapter 4 — Jalur Pelarian / Jurang Sungai


static func build(world_root: Node3D) -> void:
	var hub: Node3D = Node3D.new()
	hub.name = "Ch4EscapeRouteHub"
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	hub.position = Vector3(0.0, base_y, 0.0)
	world_root.add_child(hub)

	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.56, 0.60, 0.56), 0.94, 0.0, Vector3(2.4, 2.4, 1.0), true,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_wood_aged.png",
		"res://assets/textures/village_wood_aged.png",
		Color(0.58, 0.50, 0.42), 0.92, 0.0, Vector3(2.2, 2.0, 1.0), true
	)
	var door_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_door_wood.png",
		"res://assets/textures/village_door_wood.png",
		Color(0.54, 0.42, 0.34), 0.88, 0.0, Vector3.ONE
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.48, 0.50, 0.44), 0.95, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/mossy_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)

	ChapterHelpers.spawn_box(hub, "ShelterPad", Vector3(0.0, 0.14, -4.0), Vector3(8.4, 0.28, 6.2), stone_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterBack", Vector3(0.0, 1.68, -6.9), 8.2, 2.9, 0.24, 0.0, wood_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterLeft", Vector3(-4.0, 1.68, -4.0), 6.0, 2.9, 0.24, 90.0, wood_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterRight", Vector3(4.0, 1.68, -4.0), 6.0, 2.9, 0.24, 90.0, wood_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterFrontL", Vector3(-2.35, 1.68, -1.1), 3.3, 2.9, 0.24, 0.0, wood_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterFrontR", Vector3(2.35, 1.68, -1.1), 3.3, 2.9, 0.24, 0.0, wood_mat, true)
	ChapterHelpers.spawn_wall(hub, "ShelterFrontTop", Vector3(0.0, 2.75, -1.1), 1.6, 0.78, 0.24, 0.0, wood_mat, true)
	ChapterHelpers.spawn_box(hub, "ShelterRoof", Vector3(0.0, 3.24, -4.0), Vector3(9.2, 0.18, 7.0), bark_mat, false)

	ChapterHelpers.spawn_hinged_door(
		hub, "Ch4ShelterDoor", "Pintu Pos Singgah",
		Vector3(-0.70, 0.28, -1.1), 1.40, 2.15, 0.0, -90.0, door_mat, bark_mat
	)
	ChapterHelpers.spawn_local_light(hub, "Ch4AmberLantern", Vector3(0.0, 2.65, -0.35), Color(1.0, 0.72, 0.34), 1.65, 16.0)

	var branch_desc: String = "Jalur Pelarian (stub Fase 1)"
	if GameManager.ch3_choice == "save_villagers":
		branch_desc = "Jalur: Selamatkan Sari & Jaka (stub Fase 1)"
	elif GameManager.ch3_choice == "chase_hendra":
		branch_desc = "Jalur: Kejar Pak Hendra (stub Fase 1)"
	ChapterHelpers.spawn_info_sign(hub, "Ch4Sign", Vector3(0.0, 0.0, 2.6), "CHAPTER 4 — JALUR PELARIAN", branch_desc, wood_mat)

	# Anchor penanda NPC untuk alur penyelamatan di fase berikutnya
	var ally_anchor: Node3D = Node3D.new()
	ally_anchor.name = "Ch4AllyMarkerAnchor"
	ally_anchor.position = Vector3(2.4, 0.0, 0.8)
	hub.add_child(ally_anchor)
	ChapterHelpers.attach_npc_marker(ally_anchor, "ch4_ally", 2.10)
