class_name Ch6Builder
extends RefCounted

# Chapter 6 — Rawa Paku Bumi & Tiga Petilasan (~200x200 m, kabut merah-kelabu pekat)
# - Spawn Selatan: (0, 56) Gerbang Masuk dari Pos Induk
# - 3 Petilasan Kuno:
#   1) Barat  (-42, 10): Pohon Beringin Tua (ch6_patok_1)
#   2) Tengah (  0, -8): Sumur Darah Kering (ch6_patok_2)
#   3) Timur  ( 42, 10): Batu Altar Timur   (ch6_patok_3)
# - Gerbang Utara Pendopo Inti: (0, -64) (ch6_exit_pendopo — terbuka setelah 3/3 patok selesai)
# - Maks 4 OmniLight3D lokal (3 obor petilasan + 1 cahaya gerbang utara) + MultiMesh akar/batu rawa

const PATOK_POSITIONS: Array[Vector2] = [
	Vector2(-42.0, 10.0),
	Vector2(0.0, -8.0),
	Vector2(42.0, 10.0),
]

const PATOK_NAMES: Array[String] = [
	"Petilasan Barat — Pohon Beringin Tua",
	"Petilasan Tengah — Sumur Darah Kering",
	"Petilasan Timur — Batu Altar Timur",
]


static func build(world_root: Node3D) -> void:
	var root6: Node3D = Node3D.new()
	root6.name = "Ch6RawaPakuBumi"
	world_root.add_child(root6)

	var mud_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_swamp_mud.png",
		"res://assets/textures/forest_ground.png",
		Color(0.24, 0.23, 0.21), 0.62, 0.04, Vector3(4.0, 4.0, 1.0), true,
		"res://assets/textures/forest_ground_normal.png",
		"res://assets/textures/forest_ground_normal.png"
	)
	var stone_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_petilasan_stone.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.36, 0.37, 0.34), 0.76, 0.02, Vector3(2.2, 2.2, 1.0), true,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var wood_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/village_wood_aged.png",
		"res://assets/textures/forbidden_gate_wood.png",
		Color(0.36, 0.30, 0.25), 0.80, 0.0, Vector3(2.0, 2.0, 1.0), true,
		"res://assets/textures/forbidden_gate_wood_normal.png",
		"res://assets/textures/forbidden_gate_wood_normal.png"
	)
	var bark_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark.png",
		Color(0.28, 0.27, 0.25), 0.84, 0.0, Vector3(2.4, 2.4, 1.0), true,
		"res://assets/textures/mossy_bark_normal.png",
		"res://assets/textures/mossy_bark_normal.png"
	)

	# 1. Genangan rawa dangkal (visual lapisan air keruh tipis)
	var swamp_water: MeshInstance3D = MeshInstance3D.new()
	swamp_water.name = "Ch6SwampWaterPlane"
	var water_mesh: PlaneMesh = PlaneMesh.new()
	water_mesh.size = Vector2(165.0, 155.0)
	swamp_water.mesh = water_mesh
	swamp_water.position = Vector3(0.0, -0.32, 0.0)
	var water_mat: StandardMaterial3D = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.035, 0.048, 0.045, 0.86)
	water_mat.roughness = 0.14
	water_mat.metallic = 0.22
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.uv1_scale = Vector3(18.0, 18.0, 1.0)
	var water_nrm: Texture2D = ChapterHelpers.load_tex_fallback("res://assets/textures/forest_ground_normal.png")
	if water_nrm != null:
		water_mat.normal_enabled = true
		water_mat.normal_texture = water_nrm
		water_mat.normal_scale = 0.18
	swamp_water.material_override = water_mat
	root6.add_child(swamp_water)

	# 2. Gerbang Masuk Selatan (0, 58)
	var south_y: float = TerrainBuilder.height_at(0.0, 58.0, false)
	ChapterHelpers.spawn_box(root6, "Ch6SouthGatePostL", Vector3(-3.2, south_y + 1.9, 59.0), Vector3(0.55, 3.8, 0.55), wood_mat, true)
	ChapterHelpers.spawn_box(root6, "Ch6SouthGatePostR", Vector3(3.2, south_y + 1.9, 59.0), Vector3(0.55, 3.8, 0.55), wood_mat, true)
	ChapterHelpers.spawn_box(root6, "Ch6SouthGateBeam", Vector3(0.0, south_y + 3.65, 59.0), Vector3(7.4, 0.45, 0.65), wood_mat, true)

	# 3. Jembatan papan kayu rawa menghubungkan Spawn -> Tengah, Barat, Timur, dan Utara
	_build_boardwalk(root6, Vector2(0.0, 54.0), Vector2(0.0, -2.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, 24.0), Vector2(-36.0, 12.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, 24.0), Vector2(36.0, 12.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, -14.0), Vector2(0.0, -58.0), wood_mat)

	# 4. Bangun 3 Petilasan Kuno
	var patok_pillars: Array = []
	var patok_lights: Array = []
	var patok_flame_mats: Array = []

	for i: int in range(3):
		var pos2: Vector2 = PATOK_POSITIONS[i]
		var py: float = TerrainBuilder.height_at(pos2.x, pos2.y, false)
		var p_root: Node3D = Node3D.new()
		p_root.name = "Ch6Petilasan_%d" % (i + 1)
		p_root.position = Vector3(pos2.x, py, pos2.y)
		root6.add_child(p_root)

		# Pelataran batu petilasan
		ChapterHelpers.spawn_box(p_root, "StonePad", Vector3(0.0, 0.14, 0.0), Vector3(9.5, 0.28, 9.5), stone_mat, true)
		ChapterHelpers.spawn_box(p_root, "MudBorder", Vector3(0.0, 0.04, 0.0), Vector3(11.2, 0.08, 11.2), mud_mat, false)

		# Landmark unik per petilasan
		if i == 0:
			# Pohon Beringin Tua
			ChapterHelpers.spawn_box(p_root, "BanyanTrunk", Vector3(-2.8, 3.2, -2.6), Vector3(2.2, 6.4, 2.2), bark_mat, true)
			ChapterHelpers.spawn_box(p_root, "BanyanRoot1", Vector3(-1.4, 0.7, -1.6), Vector3(1.6, 1.4, 0.7), bark_mat, true)
			ChapterHelpers.spawn_box(p_root, "BanyanCanopy", Vector3(-2.6, 6.6, -2.4), Vector3(6.8, 2.0, 6.8), bark_mat, false)
		elif i == 1:
			# Sumur Darah Kering
			ChapterHelpers.spawn_box(p_root, "WellWallN", Vector3(0.0, 0.65, -2.9), Vector3(2.4, 1.1, 0.35), stone_mat, true)
			ChapterHelpers.spawn_box(p_root, "WellWallS", Vector3(0.0, 0.65, -0.9), Vector3(2.4, 1.1, 0.35), stone_mat, true)
			ChapterHelpers.spawn_box(p_root, "WellWallW", Vector3(-1.05, 0.65, -1.9), Vector3(0.35, 1.1, 2.0), stone_mat, true)
			ChapterHelpers.spawn_box(p_root, "WellWallE", Vector3(1.05, 0.65, -1.9), Vector3(0.35, 1.1, 2.0), stone_mat, true)
		else:
			# Batu Altar Timur
			ChapterHelpers.spawn_box(p_root, "AltarSlab", Vector3(2.6, 0.75, -2.4), Vector3(3.2, 1.2, 2.2), stone_mat, true)
			ChapterHelpers.spawn_box(p_root, "AltarBackStone", Vector3(2.8, 2.1, -3.5), Vector3(2.6, 3.6, 0.65), stone_mat, true)

		# Monolit Patok Paku Bumi (diubah rotasi/posisinya oleh _sync_ch6_props saat dipatahkan)
		ChapterHelpers.spawn_box(p_root, "PatokPedestal", Vector3(0.0, 0.50, 0.0), Vector3(1.35, 0.75, 1.35), stone_mat, true)
		var pillar_holder: Node3D = Node3D.new()
		pillar_holder.name = "PatokPillarHolder"
		pillar_holder.position = Vector3(0.0, 0.88, 0.0)
		p_root.add_child(pillar_holder)
		ChapterHelpers.spawn_box(pillar_holder, "PatokShaft", Vector3(0.0, 1.15, 0.0), Vector3(0.48, 2.30, 0.48), wood_mat, true)
		patok_pillars.append(pillar_holder)

		# Obor / lentera penanda petilasan agar terlihat menembus kabut
		var flame_mat: StandardMaterial3D = StandardMaterial3D.new()
		flame_mat.albedo_color = Color(1.0, 0.56, 0.24)
		flame_mat.emission_enabled = true
		flame_mat.emission = Color(1.0, 0.48, 0.18)
		flame_mat.emission_energy_multiplier = 2.8
		var flame_orb: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		flame_orb.mesh = sm
		flame_orb.position = Vector3(0.0, 2.55, 0.0)
		flame_orb.material_override = flame_mat
		pillar_holder.add_child(flame_orb)
		patok_flame_mats.append(flame_mat)

		var pl: OmniLight3D = ChapterHelpers.spawn_local_light(
			p_root, "PetilasanLight_%d" % (i + 1), Vector3(0.0, 3.1, 0.0),
			Color(1.0, 0.52, 0.24), 1.45, 18.0
		)
		patok_lights.append(pl)

		# Interactable Patok
		ChapterHelpers.spawn_interactable(
			p_root, "Ch6PatokInteract_%d" % (i + 1),
			"Periksa %s" % PATOK_NAMES[i],
			"ch6_patok_%d" % (i + 1),
			Vector3(0.0, 1.35, 0.0), Vector3(2.4, 2.8, 2.4)
		)

	# 5. Gerbang Utara Menuju Pendopo Inti (0, -64)
	var north_y: float = TerrainBuilder.height_at(0.0, -64.0, false)
	var gate_root: Node3D = Node3D.new()
	gate_root.name = "Ch6NorthPendopoGate"
	gate_root.position = Vector3(0.0, north_y, -64.0)
	root6.add_child(gate_root)

	ChapterHelpers.spawn_box(gate_root, "NorthGatePad", Vector3(0.0, 0.14, 0.0), Vector3(11.0, 0.28, 8.0), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGatePostL", Vector3(-3.6, 2.5, 0.0), Vector3(0.85, 5.0, 0.85), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGatePostR", Vector3(3.6, 2.5, 0.0), Vector3(0.85, 5.0, 0.85), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGateBeam", Vector3(0.0, 4.85, 0.0), Vector3(8.6, 0.70, 1.05), stone_mat, true)

	var gate_seal: MeshInstance3D = ChapterHelpers.spawn_box(
		gate_root, "NorthGateSealBarrier", Vector3(0.0, 2.25, 0.0), Vector3(6.4, 4.2, 0.35), wood_mat, true
	)
	var gate_light: OmniLight3D = ChapterHelpers.spawn_local_light(
		gate_root, "NorthGateLight", Vector3(0.0, 4.1, 1.2),
		Color(0.92, 0.24, 0.18), 0.75, 18.0
	)
	ChapterHelpers.spawn_interactable(
		gate_root, "Ch6ExitPendopoInteract",
		"Masuk Gerbang Pendopo Inti (Chapter 7)",
		"ch6_exit_pendopo",
		Vector3(0.0, 1.8, 1.4), Vector3(4.6, 3.2, 2.4)
	)

	# 6. Dekorasi MultiMesh akar & batu rawa (1 draw call masing-masing — hemat Android GLES3)
	_build_swamp_multimesh(root6, bark_mat, stone_mat)

	# 7. Entitas Pak Darma yang dirasuki kabut (Ch6DarmaStalker)
	var stalker: Ch6DarmaStalker = Ch6DarmaStalker.new()
	var st_y: float = TerrainBuilder.height_at(-28.0, 26.0, false)
	stalker.position = Vector3(-28.0, st_y, 26.0)
	root6.add_child(stalker)

	# Penampakan Siluet Regu Polhut 1996 di tepi Rawa Paku Bumi (lenyap saat Bima mendekat!)
	var ph6_y: float = TerrainBuilder.height_at(11.5, 18.0, false)
	ChapterHelpers.spawn_phantom_npc(
		root6, "PhantomSwampApparition", "res://assets/models/npcs/npc_phantom_swamp.glb",
		Vector3(11.5, ph6_y, 18.0), -90.0, "Zombie_Walk_Fwd",
		"res://assets/audio/voices/voice_npc_phantom_swamp.ogg",
		"Bisikan Regu Polhut 1996",
		"\"Regu sembilan enam... patok batasnya sudah retak... lari...\"",
		13.0
	)

	# Optimasi DC & shadow hygiene untuk boardwalk, petilasan, dan gerbang Rawa Paku Bumi (air rawa tetap utuh)
	for ch6_n: Node in root6.get_children():
		var c6_nm: String = String(ch6_n.name)
		if c6_nm.begins_with("Boardwalk_"):
			ChapterHelpers.apply_prop_cull(ch6_n, 58.0, 1.25, 36.0)
		elif c6_nm.begins_with("Ch6Petilasan_"):
			ChapterHelpers.apply_prop_cull(ch6_n, 64.0, 1.20, 36.0)
	ChapterHelpers.apply_prop_cull(gate_root, 68.0, 1.25, 38.0)

	world_root.set_meta("ch6_refs", {
		"patok_pillars": patok_pillars,
		"patok_lights": patok_lights,
		"patok_flame_mats": patok_flame_mats,
		"gate_seal": gate_seal,
		"gate_light": gate_light,
		"stalker": stalker,
	})


static func _build_boardwalk(parent: Node3D, p_from: Vector2, p_to: Vector2, mat: StandardMaterial3D) -> void:
	var dist: float = p_from.distance_to(p_to)
	var seg_step: float = 3.2
	var steps: int = maxi(2, int(ceilf(dist / seg_step)))
	var dir: Vector2 = (p_to - p_from).normalized()
	var ramp_ext: float = 2.6
	var pts: Array[Vector3] = []
	# Ramp masuk tertancap halus ke tanah
	var p_start_ext: Vector2 = p_from - dir * ramp_ext
	pts.append(Vector3(p_start_ext.x, TerrainBuilder.height_at(p_start_ext.x, p_start_ext.y, false) - 0.12, p_start_ext.y))
	for s: int in range(steps + 1):
		var t: float = float(s) / float(steps)
		var pt: Vector2 = p_from.lerp(p_to, t)
		var gy: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		pts.append(Vector3(pt.x, maxf(gy + 0.05, -0.14), pt.y))
	# Ramp keluar tertancap halus ke tanah
	var p_end_ext: Vector2 = p_to + dir * ramp_ext
	pts.append(Vector3(p_end_ext.x, TerrainBuilder.height_at(p_end_ext.x, p_end_ext.y, false) - 0.12, p_end_ext.y))

	var deck_h: float = 0.14
	for i: int in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var mid: Vector3 = (a + b) * 0.5
		var diff: Vector3 = b - a
		var horiz: float = Vector2(diff.x, diff.z).length()
		var slen: float = diff.length()
		var yaw: float = atan2(diff.x, diff.z)
		var pitch: float = -atan2(diff.y, maxf(horiz, 0.01))
		var holder: Node3D = Node3D.new()
		holder.name = "Boardwalk_%d_%d" % [int(p_to.x), i]
		holder.position = mid + Vector3(0.0, -deck_h * 0.5, 0.0)
		holder.rotation_order = EULER_ORDER_YXZ
		holder.rotation = Vector3(pitch, yaw, 0.0)
		parent.add_child(holder)
		ChapterHelpers.spawn_box(holder, "Deck", Vector3.ZERO, Vector3(2.45, deck_h, slen + 0.30), mat, true)
		if i % 2 == 1 and i < pts.size() - 2:
			ChapterHelpers.spawn_box(holder, "StiltL", Vector3(-1.12, -0.42, 0.0), Vector3(0.18, 0.96, 0.18), mat, false)
			ChapterHelpers.spawn_box(holder, "StiltR", Vector3(1.12, -0.42, 0.0), Vector3(0.18, 0.96, 0.18), mat, false)

static func _build_swamp_multimesh(parent: Node3D, bark_mat: StandardMaterial3D, stone_mat: StandardMaterial3D) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 6061966

	var root_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	root_mmi.name = "Ch6SwampRootsMM"
	var root_mm: MultiMesh = MultiMesh.new()
	root_mm.transform_format = MultiMesh.TRANSFORM_3D
	var root_box: BoxMesh = BoxMesh.new()
	root_box.size = Vector3(0.45, 2.2, 0.45)
	root_box.material = bark_mat
	root_mm.mesh = root_box
	root_mm.instance_count = 64
	var placed: int = 0
	for _attempt: int in range(200):
		if placed >= 64:
			break
		var rx: float = rng.randf_range(-72.0, 72.0)
		var rz: float = rng.randf_range(-62.0, 56.0)
		if _near_ch6_landmark(rx, rz, 10.5):
			continue
		var ry: float = TerrainBuilder.height_at(rx, rz, false)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.0, TAU), rng.randf_range(-0.35, 0.35)))
		b = b.scaled(Vector3(rng.randf_range(0.8, 1.8), rng.randf_range(0.7, 1.6), rng.randf_range(0.8, 1.8)))
		root_mm.set_instance_transform(placed, Transform3D(b, Vector3(rx, ry + 0.65, rz)))
		placed += 1
	root_mm.visible_instance_count = placed
	root_mmi.multimesh = root_mm
	parent.add_child(root_mmi)

	var stone_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	stone_mmi.name = "Ch6SwampStonesMM"
	var stone_mm: MultiMesh = MultiMesh.new()
	stone_mm.transform_format = MultiMesh.TRANSFORM_3D
	var stone_box: BoxMesh = BoxMesh.new()
	stone_box.size = Vector3(1.2, 0.85, 1.1)
	stone_box.material = stone_mat
	stone_mm.mesh = stone_box
	stone_mm.instance_count = 48
	var s_placed: int = 0
	for _attempt2: int in range(180):
		if s_placed >= 48:
			break
		var sx: float = rng.randf_range(-74.0, 74.0)
		var sz: float = rng.randf_range(-64.0, 58.0)
		if _near_ch6_landmark(sx, sz, 9.5):
			continue
		var sy: float = TerrainBuilder.height_at(sx, sz, false)
		var sb: Basis = Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0))
		sb = sb.scaled(Vector3(rng.randf_range(0.7, 1.7), rng.randf_range(0.6, 1.5), rng.randf_range(0.7, 1.7)))
		stone_mm.set_instance_transform(s_placed, Transform3D(sb, Vector3(sx, sy + 0.28, sz)))
		s_placed += 1
	stone_mm.visible_instance_count = s_placed
	stone_mmi.multimesh = stone_mm
	parent.add_child(stone_mmi)


static func _near_ch6_landmark(x: float, z: float, min_dist: float) -> bool:
	var pts: Array[Vector2] = [
		Vector2(0.0, 56.0),
		Vector2(-42.0, 10.0),
		Vector2(0.0, -8.0),
		Vector2(42.0, 10.0),
		Vector2(0.0, -64.0),
	]
	for p: Vector2 in pts:
		if Vector2(x, z).distance_to(p) < min_dist:
			return true
	if absf(x) < 4.5 and z > -64.0 and z < 56.0:
		return true
	return false
