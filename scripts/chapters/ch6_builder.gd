class_name Ch6Builder
extends RefCounted

# Stub modular Chapter 6 — Lingkar Tiga Patok Keramat


static func build(world_root: Node3D) -> void:
	var hub: Node3D = Node3D.new()
	hub.name = "Ch6ThreePatokHub"
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	hub.position = Vector3(0.0, base_y, 0.0)
	world_root.add_child(hub)

	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.50, 0.56, 0.50), 0.95, 0.0, Vector3(2.2, 2.2, 1.0), true,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var gate_wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/forbidden_gate_wood.png",
		"res://assets/textures/forbidden_gate_wood.png",
		Color(0.60, 0.48, 0.36), 0.92, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/forbidden_gate_wood_normal.png",
		"res://assets/textures/forbidden_gate_wood_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.46, 0.48, 0.42), 0.96, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/mossy_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)

	ChapterHelpers.spawn_box(hub, "RitualCenterPad", Vector3(0.0, 0.12, -3.5), Vector3(11.0, 0.24, 11.0), stone_mat, true)

	# Tiga monolit patok membentuk segitiga ritual di sekitar (0, -3.5)
	var patok_offsets: Array[Vector3] = [
		Vector3(0.0, 0.0, -7.8),
		Vector3(-4.2, 0.0, -0.8),
		Vector3(4.2, 0.0, -0.8),
	]
	for i: int in range(patok_offsets.size()):
		var po: Vector3 = patok_offsets[i]
		ChapterHelpers.spawn_box(hub, "PatokBase_%d" % i, po + Vector3(0.0, 0.45, 0.0), Vector3(1.25, 0.90, 1.25), stone_mat, true)
		ChapterHelpers.spawn_box(hub, "PatokPillar_%d" % i, po + Vector3(0.0, 1.95, 0.0), Vector3(0.56, 2.40, 0.56), gate_wood_mat, true)
		ChapterHelpers.spawn_local_light(hub, "PatokLight_%d" % i, po + Vector3(0.0, 2.65, 0.0), Color(0.96, 0.36, 0.22), 1.35, 11.0)

	var status_txt: String = "Patah: %d/3 | Diperkuat: %d/3 (stub Fase 1)" % [GameManager.ch6_patok_broken, GameManager.ch6_patok_reinforced]
	ChapterHelpers.spawn_info_sign(hub, "Ch6Sign", Vector3(0.0, 0.0, 4.2), "CHAPTER 6 — LINGKAR TIGA PATOK", status_txt, bark_mat)
