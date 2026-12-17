extends SceneTree

# Bakes all 6 CosmoTreeGen archetypes into standalone binary ArrayMesh (.res) files
# under res://assets/models/trees/ so Android APK builds never need runtime addon scripts
# and boot 10x faster on mobile CPUs.

const CosmoTreeBuilder = preload("res://addons/cosmo_tree_gen/core/tree_builder.gd")


func _init() -> void:
	call_deferred("_run")


func _make_conical_curve() -> Curve:
	var c: Curve = Curve.new()
	c.add_point(Vector2(0.0, 1.0))
	c.add_point(Vector2(0.55, 0.72))
	c.add_point(Vector2(1.0, 0.22))
	return c


func _make_roots_level() -> CosmoBranchLevel:
	var roots: CosmoBranchLevel = CosmoBranchLevel.new()
	roots.count = 4
	roots.start = 0.02
	roots.end = 0.10
	roots.angle = 72.0
	roots.length = 0.16
	roots.radius = 0.45
	roots.segments = 2
	roots.gnarl = 0.35
	roots.up_force = -1.6
	return roots


func _bake_pair(
	idx: int,
	seed_val: int,
	trunk_p: CosmoTrunkParams,
	levels: Array[CosmoBranchLevel],
	foliage_p: CosmoFoliageParams
) -> void:
	var gen: CosmoTreeGen = CosmoTreeGen.new()
	gen.noise_seed = seed_val
	gen.combine_trunk_and_foliage = false
	gen.generate_lod = false
	gen.collision_type = CosmoTreeGen.CollisionType.NONE
	gen.foliage_collision_type = CosmoTreeGen.FoliageCollisionType.NONE
	gen.trunk_params = trunk_p
	gen.branch_levels = levels
	gen.foliage_params = foliage_p
	gen.create_trunk = true
	gen.create_foliage = (foliage_p != null and foliage_p.type != CosmoFoliageParams.Type.NONE)

	var res = CosmoTreeBuilder.build(gen)
	if not res.lods.is_empty():
		var lod0 = res.lods[0]
		var trunk_m: ArrayMesh = lod0.meshes.get(CosmoTreeBuilder.Part.TRUNK, null)
		var foliage_m: ArrayMesh = lod0.meshes.get(CosmoTreeBuilder.Part.FOLIAGE, null)
		if trunk_m != null:
			var err_t: Error = ResourceSaver.save(trunk_m, "res://assets/models/trees/tree_arch_%d_trunk.res" % idx)
			print("Saved arch %d trunk (%d surfs) err=%d" % [idx, trunk_m.get_surface_count(), err_t])
		if foliage_m != null:
			var err_f: Error = ResourceSaver.save(foliage_m, "res://assets/models/trees/tree_arch_%d_canopy.res" % idx)
			print("Saved arch %d canopy (%d surfs) err=%d" % [idx, foliage_m.get_surface_count(), err_f])
	gen.free()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/models/trees"))

	# --- 0: Tall Highland Pine ---
	var t0: CosmoTrunkParams = CosmoTrunkParams.new()
	t0.quality = 1
	t0.height = 11.8
	t0.radius_bottom = 0.42
	t0.radius_top = 0.04
	t0.lean = 0.48
	t0.wobble = 0.14
	t0.flare = 0.65
	t0.sink_depth = 0.35
	t0.roots = _make_roots_level()

	var b0_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b0_l1.count = 13
	b0_l1.start = 0.28
	b0_l1.end = 0.94
	b0_l1.angle = 68.0
	b0_l1.length = 0.34
	b0_l1.length_curve = _make_conical_curve()
	b0_l1.radius = 0.36
	b0_l1.segments = 2
	b0_l1.gnarl = 0.22
	b0_l1.up_force = -0.38
	b0_l1.broken_chance = 0.14

	var f0: CosmoFoliageParams = CosmoFoliageParams.new()
	f0.type = CosmoFoliageParams.Type.LEAVES
	f0.leaf_count = 7
	f0.leaf_tip = true
	f0.leaf_size = 1.52
	f0.leaf_start = 0.15
	f0.leaf_angle = 46.0
	f0.leaf_gravity = 0.18
	f0.leaf_double = true
	f0.leaf_canopy_normals = 0.78
	f0.leaf_inner_ao = 0.36
	_bake_pair(0, 1017, t0, [b0_l1], f0)

	# --- 1: Broad-Canopy Tropical Rainforest / Ash ---
	var t1: CosmoTrunkParams = CosmoTrunkParams.new()
	t1.quality = 1
	t1.height = 9.2
	t1.radius_bottom = 0.50
	t1.radius_top = 0.14
	t1.lean = 0.68
	t1.wobble = 0.24
	t1.flare = 1.15
	t1.flare_lobes = 0.75
	t1.sink_depth = 0.35
	t1.roots = _make_roots_level()

	var b1_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b1_l1.count = 5
	b1_l1.start = 0.42
	b1_l1.end = 0.96
	b1_l1.angle = 46.0
	b1_l1.length = 0.56
	b1_l1.radius = 0.54
	b1_l1.segments = 3
	b1_l1.gnarl = 0.42
	b1_l1.up_force = 0.62

	var b1_l2: CosmoBranchLevel = CosmoBranchLevel.new()
	b1_l2.count = 3
	b1_l2.start = 0.35
	b1_l2.end = 0.95
	b1_l2.angle = 44.0
	b1_l2.length = 0.48
	b1_l2.radius = 0.48
	b1_l2.segments = 2
	b1_l2.gnarl = 0.35
	b1_l2.up_force = 0.25

	var f1: CosmoFoliageParams = CosmoFoliageParams.new()
	f1.type = CosmoFoliageParams.Type.LEAVES
	f1.leaf_count = 6
	f1.leaf_tip = true
	f1.leaf_size = 1.42
	f1.leaf_start = 0.22
	f1.leaf_angle = 42.0
	f1.leaf_double = true
	f1.leaf_canopy_normals = 0.85
	f1.leaf_inner_ao = 0.32
	_bake_pair(1, 2029, t1, [b1_l1, b1_l2], f1)

	# --- 2: Gnarled Ancient Multi-Trunk Mountain Tree ---
	var t2: CosmoTrunkParams = CosmoTrunkParams.new()
	t2.quality = 1
	t2.height = 8.4
	t2.radius_bottom = 0.54
	t2.radius_top = 0.16
	t2.lean = 0.95
	t2.wobble = 0.36
	t2.flare = 1.25
	t2.flare_lobes = 0.85
	t2.sink_depth = 0.35
	t2.roots = _make_roots_level()

	var b2_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b2_l1.count = 5
	b2_l1.start = 0.34
	b2_l1.end = 0.92
	b2_l1.angle = 52.0
	b2_l1.length = 0.58
	b2_l1.radius = 0.58
	b2_l1.segments = 3
	b2_l1.gnarl = 0.56
	b2_l1.up_force = 0.45

	var f2: CosmoFoliageParams = CosmoFoliageParams.new()
	f2.type = CosmoFoliageParams.Type.LEAVES
	f2.leaf_count = 6
	f2.leaf_tip = true
	f2.leaf_size = 1.45
	f2.leaf_start = 0.25
	f2.leaf_angle = 45.0
	f2.leaf_double = true
	f2.leaf_canopy_normals = 0.82
	f2.leaf_inner_ao = 0.34
	_bake_pair(2, 3041, t2, [b2_l1], f2)

	# --- 3: Tall Emergent Rainforest Tree ---
	var t3: CosmoTrunkParams = CosmoTrunkParams.new()
	t3.quality = 1
	t3.height = 13.8
	t3.radius_bottom = 0.56
	t3.radius_top = 0.15
	t3.lean = 0.42
	t3.wobble = 0.18
	t3.flare = 1.35
	t3.flare_lobes = 0.90
	t3.sink_depth = 0.40
	t3.roots = _make_roots_level()

	var b3_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b3_l1.count = 6
	b3_l1.start = 0.56
	b3_l1.end = 0.96
	b3_l1.angle = 48.0
	b3_l1.length = 0.48
	b3_l1.radius = 0.50
	b3_l1.segments = 3
	b3_l1.gnarl = 0.34
	b3_l1.up_force = 0.58

	var f3: CosmoFoliageParams = CosmoFoliageParams.new()
	f3.type = CosmoFoliageParams.Type.LEAVES
	f3.leaf_count = 7
	f3.leaf_tip = true
	f3.leaf_size = 1.62
	f3.leaf_start = 0.22
	f3.leaf_angle = 40.0
	f3.leaf_double = true
	f3.leaf_canopy_normals = 0.86
	f3.leaf_inner_ao = 0.30
	_bake_pair(3, 4057, t3, [b3_l1], f3)

	# --- 4: Slender Young Pine ---
	var t4: CosmoTrunkParams = CosmoTrunkParams.new()
	t4.quality = 1
	t4.height = 8.0
	t4.radius_bottom = 0.24
	t4.radius_top = 0.03
	t4.lean = 0.35
	t4.wobble = 0.14
	t4.flare = 0.45
	t4.sink_depth = 0.28

	var b4_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b4_l1.count = 10
	b4_l1.start = 0.30
	b4_l1.end = 0.94
	b4_l1.angle = 62.0
	b4_l1.length = 0.30
	b4_l1.length_curve = _make_conical_curve()
	b4_l1.radius = 0.32
	b4_l1.segments = 2
	b4_l1.gnarl = 0.18
	b4_l1.up_force = -0.25

	var f4: CosmoFoliageParams = CosmoFoliageParams.new()
	f4.type = CosmoFoliageParams.Type.LEAVES
	f4.leaf_count = 5
	f4.leaf_tip = true
	f4.leaf_size = 1.24
	f4.leaf_start = 0.18
	f4.leaf_angle = 44.0
	f4.leaf_double = true
	f4.leaf_canopy_normals = 0.78
	f4.leaf_inner_ao = 0.35
	_bake_pair(4, 5077, t4, [b4_l1], f4)

	# --- 5: Dead Crooked Snag ---
	var t5: CosmoTrunkParams = CosmoTrunkParams.new()
	t5.quality = 1
	t5.height = 7.4
	t5.radius_bottom = 0.36
	t5.radius_top = 0.08
	t5.lean = 0.92
	t5.wobble = 0.38
	t5.flare = 0.78
	t5.sink_depth = 0.35
	t5.roots = _make_roots_level()

	var b5_l1: CosmoBranchLevel = CosmoBranchLevel.new()
	b5_l1.count = 5
	b5_l1.start = 0.38
	b5_l1.end = 0.92
	b5_l1.angle = 54.0
	b5_l1.length = 0.42
	b5_l1.radius = 0.46
	b5_l1.segments = 2
	b5_l1.gnarl = 0.62
	b5_l1.broken_chance = 0.65

	_bake_pair(5, 6089, t5, [b5_l1], null)

	print("BAKED_ALL_6_COSMO_TREES_SUCCESSFULLY")
	quit(0)
