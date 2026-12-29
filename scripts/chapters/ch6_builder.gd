class_name Ch6Builder
extends RefCounted

# Chapter 6 — Rawa Paku Bumi & Tiga Petilasan (~200x200 m, kabut merah-kelabu pekat)
# - Spawn Selatan: (0, 56) Gerbang Masuk dari Pos Induk
# - 3 Petilasan Kuno:
#   1) Barat  (-42, 10): Pohon Beringin Tua (ch6_patok_1)
#   2) Tengah (  0, -8): Sumur Darah Kering (ch6_patok_2)
#   3) Timur  ( 42, 10): Batu Altar Timur   (ch6_patok_3)
# - Gerbang Utara Pendopo Inti: (0, -64) (ch6_exit_pendopo — terbuka setelah 3/3 patok selesai)
# - Maks 4 OmniLight3D lokal (3 obor petilasan + 1 cahaya gerbang utara) + MultiMesh akar/batu/ilalang rawa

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


static func _spawn_static_box_collider(parent: Node3D, node_name: String, pos: Vector3, size: Vector3) -> void:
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


static func _spawn_textured_board(
	parent: Node3D,
	node_name: String,
	tex_path: String,
	pos: Vector3,
	size: Vector2,
	yaw_rad: float
) -> void:
	var tex: Texture2D = ChapterHelpers.load_tex_fallback(tex_path, "")
	if tex == null:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	mi.rotation.y = yaw_rad
	var qm: QuadMesh = QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.86
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	parent.add_child(mi)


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
	var water_mat: Material = WorldBuilder.make_swamp_water_material(Color(0.28, 0.34, 0.32, 0.86), 22.0, 0.46, 0.015)
	WorldBuilder.register_water_zone(swamp_water.position, water_mesh.size, water_mat as ShaderMaterial)
	swamp_water.material_override = water_mat
	root6.add_child(swamp_water)

	# 2. Gerbang Masuk Selatan (0, 58) + Papan Peringatan Regu Polhut 1996
	var south_y: float = TerrainBuilder.height_at(0.0, 58.0, false)
	var south_gate: Node3D = Node3D.new()
	south_gate.name = "Ch6SouthGate"
	south_gate.position = Vector3(0.0, south_y, 59.0)
	root6.add_child(south_gate)

	ChapterHelpers.spawn_box(south_gate, "Ch6SouthGateBaseL", Vector3(-3.2, 0.22, 0.0), Vector3(0.95, 0.44, 0.95), stone_mat, true)
	ChapterHelpers.spawn_box(south_gate, "Ch6SouthGateBaseR", Vector3(3.2, 0.22, 0.0), Vector3(0.95, 0.44, 0.95), stone_mat, true)
	ChapterHelpers.spawn_box(south_gate, "Ch6SouthGatePostL", Vector3(-3.2, 1.9, 0.0), Vector3(0.55, 3.8, 0.55), wood_mat, true)
	ChapterHelpers.spawn_box(south_gate, "Ch6SouthGatePostR", Vector3(3.2, 1.9, 0.0), Vector3(0.55, 3.8, 0.55), wood_mat, true)
	ChapterHelpers.spawn_box(south_gate, "Ch6SouthGateBeam", Vector3(0.0, 3.65, 0.0), Vector3(7.4, 0.45, 0.65), wood_mat, true)
	# Papan peringatan 1996 menghadap utara (ke arah rawa) dan selatan (ke arah pemain)
	ChapterHelpers.spawn_box(south_gate, "SouthSignBacking", Vector3(2.35, 1.88, -0.45), Vector3(1.88, 1.42, 0.08), wood_mat, false)
	_spawn_textured_board(
		south_gate, "SouthSwampWarningFront",
		"res://assets/textures/ch6_swamp_warning_sign.png",
		Vector3(2.35, 1.88, -0.50), Vector2(1.80, 1.35), PI
	)
	_spawn_textured_board(
		south_gate, "SouthSwampWarningBack",
		"res://assets/textures/ch6_swamp_warning_sign.png",
		Vector3(2.35, 1.88, -0.40), Vector2(1.80, 1.35), 0.0
	)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 2.82, -0.25), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-3.2, 2.35, -0.32), Vector3(1.1, 1.1, 1.1), PI)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(3.2, 2.35, -0.32), Vector3(1.1, 1.1, 1.1), PI)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-4.2, 0.0, -1.6), Vector3(1.0, 1.0, 1.0), 0.4)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(4.2, 0.0, -1.6), Vector3(1.0, 1.0, 1.0), -0.5)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-2.15, 0.02, -1.1), Vector3(1.1, 1.1, 1.1), 0.75)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-4.8, 0.0, -3.2), Vector3(1.12, 1.12, 1.12), 0.35)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(4.8, 0.0, -3.2), Vector3(1.12, 1.12, 1.12), -0.35)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-2.6, 0.0, -2.2), Vector3(1.00, 1.00, 1.00), 0.22)
	WorldBuilder._try_spawn_glb(south_gate, "res://assets/models/nature/nat_buttress_stump.glb", Vector3(5.8, 0.0, -2.8), Vector3(1.15, 1.15, 1.15), -0.5)

	# 3. Jembatan papan kayu rawa menghubungkan Spawn -> Tengah, Barat, Timur, dan Utara
	_build_boardwalk(root6, Vector2(0.0, 54.0), Vector2(0.0, -2.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, 24.0), Vector2(-36.0, 12.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, 24.0), Vector2(36.0, 12.0), wood_mat)
	_build_boardwalk(root6, Vector2(0.0, -14.0), Vector2(0.0, -58.0), wood_mat)

	# 3B. Jejak Regu Polhut 1996 & Obor Penunjuk Arah Persimpangan Boardwalk (0 extra OmniLight3D)
	var swamp_props: Node3D = Node3D.new()
	swamp_props.name = "Ch6SwampStoryProps"
	root6.add_child(swamp_props)

	# Persimpangan utama boardwalk (0, 24): obor penanda + tripod survei Polhut 1996 terbengkalai
	for jpt: Vector3 in [
		Vector3(-2.35, 0.0, 22.6),
		Vector3(2.35, 0.0, 22.6),
		Vector3(-2.35, 0.0, -30.0),
		Vector3(2.35, 0.0, -30.0),
		Vector3(-2.35, 0.0, -48.0),
		Vector3(2.35, 0.0, -48.0),
	]:
		var jy: float = maxf(TerrainBuilder.height_at(jpt.x, jpt.z, false), -0.26)
		WorldBuilder._try_spawn_glb(
			swamp_props, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb",
			Vector3(jpt.x, jy, jpt.z), Vector3(0.98, 0.98, 0.98), jpt.x * 0.4 + jpt.z * 0.1
		)

	var junc_w_y: float = maxf(TerrainBuilder.height_at(-3.1, 25.4, false), -0.24)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch6/ch6_polhut_survey_wreck.glb", Vector3(-3.1, junc_w_y, 25.4), Vector3(1.05, 1.05, 1.05), 0.65)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-1.95, junc_w_y + 0.04, 26.2), Vector3(1.08, 1.08, 1.08), -0.8)
	ChapterHelpers.spawn_interactable(
		swamp_props, "Ch6Camp1996ClueObj", "Periksa Tas Lapangan Regu Polhut 1996 (Catatan Bagus)", "ch6_clue_camp_1996",
		Vector3(-1.95, junc_w_y + 0.75, 26.2), Vector3(1.6, 1.4, 1.6), null, true, false
	)
	ChapterHelpers.spawn_survival_pickup(swamp_props, "Ch6PickupCampWater", Vector3(-1.05, junc_w_y + 0.02, 25.8), "bamboo_water", "Ambil Air Bambu Regu 1996", 0.4)

	# Lokasi penampakan Regu Polhut 1996 (11.5, 18.0): perahu kayu tua karam + bekas survei + lentera pecah
	var boat_y: float = TerrainBuilder.height_at(13.8, 16.4, false)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", Vector3(13.8, maxf(boat_y - 0.14, -0.34), 16.4), Vector3(1.08, 1.08, 1.08), -0.55)
	var ph_wreck_y: float = maxf(TerrainBuilder.height_at(9.6, 19.2, false), -0.26)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch6/ch6_polhut_survey_wreck.glb", Vector3(9.6, ph_wreck_y, 19.2), Vector3(1.02, 1.02, 1.02), -1.2)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(10.6, ph_wreck_y + 0.02, 17.6), Vector3(1.12, 1.12, 1.12), 1.4)
	ChapterHelpers.spawn_interactable(
		swamp_props, "Ch6Boat1996ClueObj", "Periksa Jurnal Terakhir Suyono & Tarto (Perahu 1996)", "ch6_clue_boat_1996",
		Vector3(9.9, ph_wreck_y + 0.85, 18.6), Vector3(1.8, 1.5, 1.8), null, true, false
	)
	ChapterHelpers.spawn_survival_pickup(swamp_props, "Ch6PickupBoatHoney", Vector3(8.8, ph_wreck_y + 0.02, 18.4), "honey", "Ambil Madu Bekal Perahu", -0.6)
	if ResourceLoader.exists("res://assets/textures/ch6_polhut_journal_1996.png"):
		var jrn_mat: StandardMaterial3D = StandardMaterial3D.new()
		jrn_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch6_polhut_journal_1996.png") as Texture2D
		jrn_mat.roughness = 0.88
		jrn_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var jrn1: MeshInstance3D = WorldBuilder._spawn_textured_quad(swamp_props, "Ch6CampJournalSheet", Vector3(-1.62, junc_w_y + 0.14, 26.35), Vector2(0.46, 0.35), 22.0, jrn_mat)
		jrn1.rotation_degrees.x = -86.0
		var jrn2: MeshInstance3D = WorldBuilder._spawn_textured_quad(swamp_props, "Ch6BoatJournalSheet", Vector3(10.15, ph_wreck_y + 0.14, 18.35), Vector2(0.46, 0.35), -35.0, jrn_mat)
		jrn2.rotation_degrees.x = -86.0
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/darma_logbook.glb", Vector3(-1.62, junc_w_y + 0.05, 26.35), Vector3(1.00, 1.00, 1.00), 0.38)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/darma_logbook.glb", Vector3(10.15, ph_wreck_y + 0.05, 18.35), Vector3(1.00, 1.00, 1.00), -0.62)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/radio_ht.glb", Vector3(-2.4, junc_w_y + 0.04, 25.8), Vector3(1.08, 1.08, 1.08), -0.45)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-3.6, junc_w_y, 26.8), Vector3(1.02, 1.02, 1.02), 0.25)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/fuel_jerrycan.glb", Vector3(11.4, ph_wreck_y, 18.8), Vector3(1.05, 1.05, 1.05), 0.72)
	var tw1_y: float = maxf(TerrainBuilder.height_at(-3.2, -32.0, false), -0.24)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-3.2, tw1_y, -32.0), Vector3(1.12, 1.12, 1.12), 0.4)
	var tw2_y: float = maxf(TerrainBuilder.height_at(3.2, -46.0, false), -0.24)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(3.2, tw2_y, -46.0), Vector3(1.12, 1.12, 1.12), -0.5)
	var log1_y: float = maxf(TerrainBuilder.height_at(-14.0, 22.0, false), -0.28)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(-14.0, log1_y, 22.0), Vector3(1.15, 1.15, 1.15), 0.85)
	var log2_y: float = maxf(TerrainBuilder.height_at(16.0, -22.0, false), -0.28)
	WorldBuilder._try_spawn_glb(swamp_props, "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(16.0, log2_y, -22.0), Vector3(1.15, 1.15, 1.15), -1.1)

	# 4. Bangun 3 Petilasan Kuno
	var patok_pillars: Array = []
	var patok_lights: Array = []
	var patok_flame_mats: Array = []
	var brazier_flames: Array = []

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

		# Landmark unik per petilasan (model GLB pahatan + collider bersih)
		if i == 0:
			# Pohon Beringin Tua
			WorldBuilder._try_spawn_glb(
				p_root, "res://assets/models/props_ch6/ch6_sacred_banyan_tree.glb",
				Vector3(-2.7, 0.24, -2.5), Vector3(1.08, 1.08, 1.08), 0.45
			)
			_spawn_static_box_collider(p_root, "BanyanTrunkCol", Vector3(-2.7, 2.2, -2.5), Vector3(1.9, 4.2, 1.9))
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-1.25, 0.28, -1.35), Vector3(1.15, 1.15, 1.15), 0.35)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-3.8, 0.28, 2.8), Vector3(1.15, 1.15, 1.15), 0.9)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(3.6, 0.28, 3.4), Vector3(1.0, 1.0, 1.0), -0.5)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(2.2, 0.28, -2.0), Vector3(0.95, 0.95, 0.95), -0.4)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(4.0, 0.28, -3.2), Vector3(1.00, 1.00, 1.00), -0.6)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-4.6, 0.08, -4.4), Vector3(1.10, 1.10, 1.10), 0.5)
		elif i == 1:
			# Sumur Darah Kering
			WorldBuilder._try_spawn_glb(
				p_root, "res://assets/models/props_ch6/ch6_ancient_blood_well.glb",
				Vector3(0.0, 0.26, -2.25), Vector3(1.05, 1.05, 1.05), 0.0
			)
			_spawn_static_box_collider(p_root, "BloodWellCol", Vector3(0.0, 0.85, -2.25), Vector3(2.35, 1.2, 2.35))
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(1.55, 0.28, -1.65), Vector3(1.12, 1.12, 1.12), -0.6)
			ChapterHelpers.spawn_interactable(
				p_root, "Ch6BagusDogtagObj", "Ambil Lencana Polhut Berlumur Lumpur (Sumur Darah)", "ch6_note_bagus_dogtag",
				Vector3(1.55, 0.88, -1.65), Vector3(1.35, 1.2, 1.35), null, true, false
			)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-1.55, 0.28, -2.1), Vector3(1.1, 1.1, 1.1), 0.4)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-3.6, 0.28, 3.2), Vector3(1.0, 1.0, 1.0), 0.3)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(3.6, 0.28, 3.2), Vector3(1.0, 1.0, 1.0), -0.3)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3(-1.8, 0.28, -1.2), Vector3(1.02, 1.02, 1.02), 0.45)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch7/ch7_lantern_shrine_pillar.glb", Vector3(4.0, 0.28, -3.4), Vector3(1.00, 1.00, 1.00), -0.5)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(-4.6, 0.08, -4.2), Vector3(1.08, 1.08, 1.08), -0.3)
		else:
			# Batu Altar Timur
			WorldBuilder._try_spawn_glb(
				p_root, "res://assets/models/props_ch6/ch6_east_stone_altar.glb",
				Vector3(2.35, 0.26, -2.35), Vector3(1.05, 1.05, 1.05), -0.38
			)
			_spawn_static_box_collider(p_root, "EastAltarCol", Vector3(2.35, 0.95, -2.35), Vector3(3.1, 1.4, 2.2))
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.55, 0.28, -1.35), Vector3(1.15, 1.15, 1.15), 0.7)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-3.5, 0.28, -3.1), Vector3(1.15, 1.15, 1.15), -0.8)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-3.6, 0.28, 3.4), Vector3(1.0, 1.0, 1.0), 0.6)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-2.2, 0.28, -2.0), Vector3(0.95, 0.95, 0.95), 0.4)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-4.4, 0.28, -4.0), Vector3(0.92, 0.92, 0.92), 0.65)
			WorldBuilder._try_spawn_glb(p_root, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(4.6, 0.08, 4.2), Vector3(1.08, 1.08, 1.08), 0.7)

		# Monolit Patok Paku Bumi (diubah rotasi/posisinya oleh _sync_ch6_props saat dipatahkan)
		ChapterHelpers.spawn_box(p_root, "PatokPedestalBase", Vector3(0.0, 0.36, 0.0), Vector3(1.55, 0.28, 1.55), stone_mat, true)
		ChapterHelpers.spawn_box(p_root, "PatokPedestal", Vector3(0.0, 0.64, 0.0), Vector3(1.22, 0.48, 1.22), stone_mat, true)
		var pillar_holder: Node3D = Node3D.new()
		pillar_holder.name = "PatokPillarHolder"
		pillar_holder.position = Vector3(0.0, 0.88, 0.0)
		p_root.add_child(pillar_holder)
		WorldBuilder._try_spawn_glb(
			pillar_holder, "res://assets/models/props_ch6/ch6_paku_bumi_stake.glb",
			Vector3.ZERO, Vector3(1.02, 1.02, 1.02), float(i) * 0.8
		)
		_spawn_static_box_collider(pillar_holder, "PatokShaftCol", Vector3(0.0, 1.15, 0.0), Vector3(0.50, 2.30, 0.50))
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

		# Angklo Bara Ritual 3D interaktif per petilasan (harus dinyalakan untuk menyibak selubung kabut Patok!)
		var braz_pos: Vector3 = Vector3(3.6, 0.28, 3.4) if i == 0 else (Vector3(-3.6, 0.28, 3.2) if i == 1 else Vector3(-3.6, 0.28, 3.4))
		var b_flame_mat: StandardMaterial3D = StandardMaterial3D.new()
		b_flame_mat.albedo_color = Color(1.0, 0.62, 0.22)
		b_flame_mat.emission_enabled = true
		b_flame_mat.emission = Color(1.0, 0.50, 0.16)
		b_flame_mat.emission_energy_multiplier = 3.2
		var b_flame: MeshInstance3D = MeshInstance3D.new()
		var bsm: SphereMesh = SphereMesh.new()
		bsm.radius = 0.24
		bsm.height = 0.48
		b_flame.mesh = bsm
		b_flame.position = braz_pos + Vector3(0.0, 1.18, 0.0)
		b_flame.material_override = b_flame_mat
		b_flame.visible = false
		p_root.add_child(b_flame)
		brazier_flames.append(b_flame)
		ChapterHelpers.spawn_interactable(
			p_root, "Ch6BrazierInteract_%d" % (i + 1),
			"Nyalakan Angklo Bara Petilasan (%d/3)" % (i + 1),
			"ch6_brazier_%d" % (i + 1),
			braz_pos + Vector3(0.0, 0.95, 0.0), Vector3(1.8, 2.0, 1.8), null, true, false
		)

		# Interactable Patok
		ChapterHelpers.spawn_interactable(
			p_root, "Ch6PatokInteract_%d" % (i + 1),
			"Periksa %s" % PATOK_NAMES[i],
			"ch6_patok_%d" % (i + 1),
			Vector3(0.0, 1.35, 0.0), Vector3(2.4, 2.8, 2.4)
		)

	# 5. Gerbang Utara Menuju Pendopo Inti (0, -64) + Relief Segel Kala & Arca Dwarapala
	var north_y: float = TerrainBuilder.height_at(0.0, -64.0, false)
	var gate_root: Node3D = Node3D.new()
	gate_root.name = "Ch6NorthPendopoGate"
	gate_root.position = Vector3(0.0, north_y, -64.0)
	root6.add_child(gate_root)

	ChapterHelpers.spawn_box(gate_root, "NorthGatePad", Vector3(0.0, 0.14, 0.0), Vector3(12.4, 0.28, 9.0), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGatePostL", Vector3(-3.6, 2.5, 0.0), Vector3(0.85, 5.0, 0.85), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGatePostR", Vector3(3.6, 2.5, 0.0), Vector3(0.85, 5.0, 0.85), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGateBeam", Vector3(0.0, 4.85, 0.0), Vector3(8.6, 0.70, 1.05), stone_mat, true)
	ChapterHelpers.spawn_box(gate_root, "NorthGateCrown", Vector3(0.0, 5.45, 0.0), Vector3(5.8, 0.55, 0.90), stone_mat, false)

	var seal_mat: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch6_pendopo_seal_relief.png",
		"res://assets/textures/forbidden_gate_wood.png",
		Color(0.82, 0.78, 0.74), 0.78, 0.05, Vector3.ONE, false,
		"res://assets/textures/mossy_boulder_normal.png",
		"res://assets/textures/mossy_boulder_normal.png"
	)
	var gate_seal: MeshInstance3D = ChapterHelpers.spawn_box(
		gate_root, "NorthGateSealBarrier", Vector3(0.0, 2.25, 0.0), Vector3(6.4, 4.2, 0.35), seal_mat, true
	)
	# Jimat penolak bala yang ikut menghilang saat segel NorthGateSealBarrier terbuka
	WorldBuilder._try_spawn_glb(gate_seal, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-2.35, 0.75, 0.24), Vector3(1.25, 1.25, 1.25), 0.0)
	WorldBuilder._try_spawn_glb(gate_seal, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(2.35, 0.75, 0.24), Vector3(1.25, 1.25, 1.25), 0.0)

	# Sepasang arca Dwarapala batu penjaga gerbang Pendopo Inti (bisa diputar saling berhadapan untuk membuka segel!)
	var guardian_left_pivot: Node3D = Node3D.new()
	guardian_left_pivot.name = "NorthGuardianLeftPivot"
	guardian_left_pivot.position = Vector3(-5.1, 0.26, 1.65)
	guardian_left_pivot.rotation.y = PI + 0.18
	gate_root.add_child(guardian_left_pivot)
	WorldBuilder._try_spawn_glb(guardian_left_pivot, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3.ZERO, Vector3(1.08, 1.08, 1.08), 0.0)
	_spawn_static_box_collider(gate_root, "NorthGuardianColL", Vector3(-5.1, 1.4, 1.65), Vector3(1.15, 2.4, 1.15))
	ChapterHelpers.spawn_interactable(
		gate_root, "Ch6GuardianLeftInteract", "Putar Arca Dwarapala Kiri Menghadap Gerbang", "ch6_guardian_left",
		Vector3(-5.1, 1.45, 2.35), Vector3(2.4, 2.8, 2.4), null, true, false
	)
	var guardian_right_pivot: Node3D = Node3D.new()
	guardian_right_pivot.name = "NorthGuardianRightPivot"
	guardian_right_pivot.position = Vector3(5.1, 0.26, 1.65)
	guardian_right_pivot.rotation.y = PI - 0.18
	gate_root.add_child(guardian_right_pivot)
	WorldBuilder._try_spawn_glb(guardian_right_pivot, "res://assets/models/props_ch6/ch6_candi_gate_guardian.glb", Vector3.ZERO, Vector3(1.08, 1.08, 1.08), 0.0)
	_spawn_static_box_collider(gate_root, "NorthGuardianColR", Vector3(5.1, 1.4, 1.65), Vector3(1.15, 2.4, 1.15))
	ChapterHelpers.spawn_interactable(
		gate_root, "Ch6GuardianRightInteract", "Putar Arca Dwarapala Kanan Menghadap Gerbang", "ch6_guardian_right",
		Vector3(5.1, 1.45, 2.35), Vector3(2.4, 2.8, 2.4), null, true, false
	)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-4.2, 0.28, 3.6), Vector3(1.05, 1.05, 1.05), 0.3)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(4.2, 0.28, 3.6), Vector3(1.05, 1.05, 1.05), -0.3)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(-7.2, 0.0, -1.2), Vector3(1.05, 1.05, 1.05), 0.35)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_broken_candi_ruin.glb", Vector3(7.2, 0.0, -1.2), Vector3(1.05, 1.05, 1.05), -0.35)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-5.8, 0.28, 3.8), Vector3(1.02, 1.02, 1.02), 0.0)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(5.8, 0.28, 3.8), Vector3(1.02, 1.02, 1.02), PI)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(-2.6, 0.28, 3.4), Vector3(0.95, 0.95, 0.95), 0.2)
	WorldBuilder._try_spawn_glb(gate_root, "res://assets/models/props_ch7/ch7_ancient_incense_cauldron.glb", Vector3(2.6, 0.28, 3.4), Vector3(0.95, 0.95, 0.95), -0.2)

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
	ChapterHelpers.spawn_survival_pickup(gate_root, "Ch6PickupGateHerb", Vector3(-3.0, 0.28, 3.2), "herb", "Ambil Daun Herbal Gerbang Rawa", 0.5)

	# 6. Dekorasi MultiMesh akar, batu, & ilalang rawa (1 draw call masing-masing — hemat Android GLES3)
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

	# Optimasi DC & shadow hygiene untuk boardwalk, petilasan, prop cerita, dan gerbang Rawa Paku Bumi
	for ch6_n: Node in root6.get_children():
		var c6_nm: String = String(ch6_n.name)
		if c6_nm.begins_with("Boardwalk_"):
			ChapterHelpers.apply_prop_cull(ch6_n, 52.0, 1.30, 26.0)
		elif c6_nm.begins_with("Ch6Petilasan_"):
			ChapterHelpers.apply_prop_cull(ch6_n, 58.0, 1.30, 28.0)
	ChapterHelpers.apply_prop_cull(south_gate, 56.0, 1.35, 28.0)
	ChapterHelpers.apply_prop_cull(swamp_props, 54.0, 1.30, 26.0)
	ChapterHelpers.apply_prop_cull(gate_root, 62.0, 1.35, 30.0)

	# 3 Gerbang Sub-Zona Eksplorasi Rawa Paku Bumi (bertekstur PBR penuh)
	var mat_g6_wood: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/forbidden_gate_wood.png", "res://assets/textures/forbidden_gate_wood.png", Color(0.64, 0.58, 0.52), 0.90, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/forbidden_gate_wood_normal.png", "res://assets/textures/forbidden_gate_wood_normal.png")
	var mat_g6_stone: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/gate_volcanic_stone.jpg", "res://assets/textures/gate_volcanic_stone.jpg", Color(0.68, 0.66, 0.64), 0.92, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/gate_volcanic_stone_normal.png", "res://assets/textures/gate_volcanic_stone_normal.png")
	var mat_g6_bark: StandardMaterial3D = ChapterHelpers.make_material("res://assets/textures/mossy_bark.png", "res://assets/textures/mossy_bark.png", Color(0.66, 0.66, 0.60), 0.94, 0.0, Vector3(1.5, 1.5, 1.5), false, "res://assets/textures/mossy_bark_normal.png", "res://assets/textures/mossy_bark_normal.png")
	var ch6_gates: Array[Dictionary] = [
		{
			"name": "Ch6GateCamp",
			"x": 56.0,
			"z": 22.0,
			"rot_y": -90.0,
			"action": "ch6_enter_camp",
			"prompt": "Menuju Perkemahan Survei Polhut 1996",
			"mat_post": mat_g6_wood,
		},
		{
			"name": "Ch6GateDermaga",
			"x": -56.0,
			"z": 22.0,
			"rot_y": 90.0,
			"action": "ch6_enter_dermaga",
			"prompt": "Menuju Dermaga Perahu Tenggelam & Rawa Bakau",
			"mat_post": mat_g6_bark,
		},
		{
			"name": "Ch6GateSumur",
			"x": 38.0,
			"z": -38.0,
			"rot_y": -45.0,
			"action": "ch6_enter_sumur",
			"prompt": "Menuju Reruntuhan Candi & Sumur Darah Tua",
			"mat_post": mat_g6_stone,
		},
	]
	for sg6: Dictionary in ch6_gates:
		var gx6: float = float(sg6["x"])
		var gz6: float = float(sg6["z"])
		var gy6: float = TerrainBuilder.height_at(gx6, gz6, false)
		var gn6: Node3D = Node3D.new()
		gn6.name = str(sg6["name"])
		gn6.position = Vector3(gx6, gy6, gz6)
		gn6.rotation_degrees.y = float(sg6["rot_y"])
		root6.add_child(gn6)
		var mp6: StandardMaterial3D = sg6["mat_post"] as StandardMaterial3D
		ChapterHelpers.spawn_box(gn6, "PostL", Vector3(-1.95, 1.65, 0.0), Vector3(0.36, 3.3, 0.36), mp6, true)
		ChapterHelpers.spawn_box(gn6, "PostR", Vector3(1.95, 1.65, 0.0), Vector3(0.36, 3.3, 0.36), mp6, true)
		ChapterHelpers.spawn_box(gn6, "Beam", Vector3(0.0, 3.25, 0.0), Vector3(4.5, 0.30, 0.36), mat_g6_wood, false)
		var lg6: OmniLight3D = OmniLight3D.new()
		lg6.position = Vector3(0.0, 2.7, 0.48)
		lg6.light_color = Color(1.0, 0.54, 0.22)
		lg6.light_energy = 1.45
		lg6.omni_range = 8.5
		lg6.shadow_enabled = false
		gn6.add_child(lg6)
		ChapterHelpers.spawn_interactable(gn6, "Int_" + str(sg6["action"]), str(sg6["prompt"]), str(sg6["action"]), Vector3(0.0, 1.25, 0.0), Vector3(3.6, 2.6, 2.4))
		ChapterHelpers.apply_prop_cull(gn6, 56.0, 1.30, 28.0)

	# Titik persembunyian stealth Bab 6 (sinergi Tahan Napas melawan Pengintai Rawa)
	ChapterHelpers.spawn_hide_spot(world_root, "Ch6HideSpotWest", "Bersembunyi di Gubuk Paku Bumi Barat", Vector3(-18.0, maxf(TerrainBuilder.height_at(-18.0, 12.0, false), -0.18), 12.0), 60.0)
	ChapterHelpers.spawn_hide_spot(world_root, "Ch6HideSpotEast", "Bersembunyi di Gubuk Paku Bumi Timur", Vector3(18.0, maxf(TerrainBuilder.height_at(18.0, -14.0, false), -0.18), -14.0), -120.0)

	world_root.set_meta("ch6_refs", {
		"patok_pillars": patok_pillars,
		"patok_lights": patok_lights,
		"patok_flame_mats": patok_flame_mats,
		"brazier_flames": brazier_flames,
		"guardian_nodes": [guardian_left_pivot, guardian_right_pivot],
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

	# 1. Tunggul / akar mati meruncing organik (tapered CylinderMesh)
	var root_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	root_mmi.name = "Ch6SwampRootsMM"
	var root_mm: MultiMesh = MultiMesh.new()
	root_mm.transform_format = MultiMesh.TRANSFORM_3D
	var root_cyl: CylinderMesh = CylinderMesh.new()
	root_cyl.top_radius = 0.08
	root_cyl.bottom_radius = 0.28
	root_cyl.height = 2.4
	root_cyl.radial_segments = 6
	root_cyl.rings = 1
	root_cyl.material = bark_mat
	root_mm.mesh = root_cyl
	root_mm.instance_count = 72
	var placed: int = 0
	for _attempt: int in range(240):
		if placed >= 72:
			break
		var rx: float = rng.randf_range(-72.0, 72.0)
		var rz: float = rng.randf_range(-62.0, 56.0)
		if _near_ch6_landmark(rx, rz, 10.5):
			continue
		var ry: float = TerrainBuilder.height_at(rx, rz, false)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.38, 0.38), rng.randf_range(0.0, TAU), rng.randf_range(-0.38, 0.38)))
		b = b.scaled(Vector3(rng.randf_range(0.85, 1.75), rng.randf_range(0.75, 1.65), rng.randf_range(0.85, 1.75)))
		root_mm.set_instance_transform(placed, Transform3D(b, Vector3(rx, ry + 0.62, rz)))
		placed += 1
	root_mm.visible_instance_count = placed
	root_mmi.multimesh = root_mm
	root_mmi.visibility_range_end = 74.0
	parent.add_child(root_mmi)

	# 2. Bongkahan batu rawa berlumut organik (low-poly SphereMesh)
	var stone_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	stone_mmi.name = "Ch6SwampStonesMM"
	var stone_mm: MultiMesh = MultiMesh.new()
	stone_mm.transform_format = MultiMesh.TRANSFORM_3D
	var stone_sph: SphereMesh = SphereMesh.new()
	stone_sph.radius = 0.72
	stone_sph.height = 1.05
	stone_sph.radial_segments = 7
	stone_sph.rings = 4
	stone_sph.material = stone_mat
	stone_mm.mesh = stone_sph
	stone_mm.instance_count = 54
	var s_placed: int = 0
	for _attempt2: int in range(200):
		if s_placed >= 54:
			break
		var sx: float = rng.randf_range(-74.0, 74.0)
		var sz: float = rng.randf_range(-64.0, 58.0)
		if _near_ch6_landmark(sx, sz, 9.5):
			continue
		var sy: float = TerrainBuilder.height_at(sx, sz, false)
		var sb: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(0.0, TAU), rng.randf_range(-0.15, 0.15)))
		sb = sb.scaled(Vector3(rng.randf_range(0.8, 1.75), rng.randf_range(0.55, 1.25), rng.randf_range(0.8, 1.75)))
		stone_mm.set_instance_transform(s_placed, Transform3D(sb, Vector3(sx, sy + 0.18, sz)))
		s_placed += 1
	stone_mm.visible_instance_count = s_placed
	stone_mmi.multimesh = stone_mm
	stone_mmi.visibility_range_end = 74.0
	parent.add_child(stone_mmi)

	# 3. Ilalang / alang-alang rawa (1 draw call alpha-scissor MultiMesh)
	var reed_st: SurfaceTool = SurfaceTool.new()
	reed_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a_deg: float in [0.0, 60.0, 120.0]:
		var rb: Basis = Basis(Vector3.UP, deg_to_rad(a_deg))
		var p0: Vector3 = rb * Vector3(-0.55, 0.0, 0.0)
		var p1: Vector3 = rb * Vector3(0.55, 0.0, 0.0)
		var p2: Vector3 = rb * Vector3(0.45, 1.38, 0.08)
		var p3: Vector3 = rb * Vector3(-0.45, 1.38, -0.08)
		reed_st.set_uv(Vector2(0, 1)); reed_st.add_vertex(p0)
		reed_st.set_uv(Vector2(1, 1)); reed_st.add_vertex(p1)
		reed_st.set_uv(Vector2(1, 0)); reed_st.add_vertex(p2)
		reed_st.set_uv(Vector2(0, 1)); reed_st.add_vertex(p0)
		reed_st.set_uv(Vector2(1, 0)); reed_st.add_vertex(p2)
		reed_st.set_uv(Vector2(0, 0)); reed_st.add_vertex(p3)
	reed_st.generate_normals()
	var reed_mesh: ArrayMesh = reed_st.commit()

	var reed_mat: StandardMaterial3D = StandardMaterial3D.new()
	reed_mat.albedo_color = Color(0.20, 0.25, 0.16)
	reed_mat.roughness = 0.94
	reed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var leaf_tex: Texture2D = ChapterHelpers.load_tex_fallback("res://assets/textures/tropical_fern_bush_alpha.png", "res://assets/textures/jungle_leaf_alpha.png")
	if leaf_tex != null:
		reed_mat.albedo_texture = leaf_tex
		reed_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		reed_mat.alpha_scissor_threshold = 0.35

	var reed_xforms: Array[Transform3D] = []
	for _attempt3: int in range(900):
		if reed_xforms.size() >= 220:
			break
		var gx: float = rng.randf_range(-68.0, 68.0)
		var gz: float = rng.randf_range(-60.0, 56.0)
		if _near_ch6_landmark(gx, gz, 6.2):
			continue
		var gy: float = maxf(TerrainBuilder.height_at(gx, gz, false), -0.34)
		var sc: float = rng.randf_range(0.75, 1.45)
		var gb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.3), sc))
		reed_xforms.append(Transform3D(gb, Vector3(gx, gy - 0.04, gz)))

	var reed_mm: MultiMesh = MultiMesh.new()
	reed_mm.transform_format = MultiMesh.TRANSFORM_3D
	reed_mm.mesh = reed_mesh
	reed_mm.instance_count = reed_xforms.size()
	for ri: int in range(reed_xforms.size()):
		reed_mm.set_instance_transform(ri, reed_xforms[ri])
	var reed_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	reed_mmi.name = "Ch6SwampReedsMM"
	reed_mmi.multimesh = reed_mm
	reed_mmi.material_override = reed_mat
	reed_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	reed_mmi.visibility_range_end = 64.0
	parent.add_child(reed_mmi)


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
