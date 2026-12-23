class_name WorldDetailProps
extends Node3D

## Grounded PBR World Detailing Component (Godot 4.8)
## Hanya menempatkan vignette model GLB PBR asli dan serasah daun organik alpha-cutout
## tanpa primitif 3D kaku (Sphere/Cylinder/Prism/Box) ataupun partikel fantasi.


static func populate_chapter(chapter: GameManager.ChapterId, parent: Node3D) -> void:
	if parent == null:
		return
	var detail_node: WorldDetailProps = WorldDetailProps.new()
	detail_node.name = "WorldDetailPropsRoot"
	parent.add_child(detail_node)
	detail_node._build_for_chapter(chapter)


func _build_for_chapter(chapter: GameManager.ChapterId) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 481920 + int(chapter) * 9137

	match chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV:
				_spawn_leaf_litter_clusters(rng, false, -34.0, 50.0, 40)
				_spawn_ch1_porch_vignettes()
				_spawn_ch1_nature_pbr_assets()
		GameManager.ChapterId.CHAPTER_2:
			_spawn_leaf_litter_clusters(rng, true, -94.0, 16.0, 48)
			_spawn_ch2_trail_vignettes()
			_spawn_ch2_nature_pbr_assets()
		GameManager.ChapterId.CHAPTER_3:
			_spawn_leaf_litter_clusters(rng, false, -56.0, 40.0, 36)
			_spawn_ch3_crossroad_vignettes()
			_spawn_ch3_nature_pbr_assets()
		GameManager.ChapterId.CHAPTER_6:
			_spawn_leaf_litter_clusters(rng, true, -66.0, 22.0, 38)
			_spawn_ch6_nature_pbr_assets()
	# ReflectionProbe UPDATE_ONCE dinonaktifkan: di GLES3 mobile sering menangkap frame gelap awal & bikin bayangan hitam pekat.


func _build_leaf_cluster_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var specs: Array[Array] = [
		[0.0, 0.022, 0.0, 0.0, 0.12],
		[0.14, 0.028, -0.09, 2.08, 0.16],
		[-0.12, 0.025, 0.11, 4.18, 0.14],
	]
	for sp: Array in specs:
		var ox: float = float(sp[0])
		var oy: float = float(sp[1])
		var oz: float = float(sp[2])
		var yaw: float = float(sp[3])
		var pitch: float = float(sp[4])
		var b: Basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))
		var hw: float = 0.22
		var hl: float = 0.28
		var v0: Vector3 = Vector3(ox, oy, oz) + b * Vector3(-hw, 0.0, -hl)
		var v1: Vector3 = Vector3(ox, oy, oz) + b * Vector3(hw, 0.0, -hl)
		var v2: Vector3 = Vector3(ox, oy, oz) + b * Vector3(hw, 0.0, hl)
		var v3: Vector3 = Vector3(ox, oy, oz) + b * Vector3(-hw, 0.0, hl)
		var n: Vector3 = (b * Vector3.UP).normalized()
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(v1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(v3)
	return st.commit()


func _spawn_leaf_litter_clusters(rng: RandomNumberGenerator, is_ch2: bool, z_min: float, z_max: float, count: int) -> void:
	if not ResourceLoader.exists("res://assets/textures/jungle_leaf_alpha.png"):
		return
	var leaf_mesh: ArrayMesh = _build_leaf_cluster_mesh()
	var leaf_mat: StandardMaterial3D = StandardMaterial3D.new()
	leaf_mat.albedo_texture = ResourceLoader.load("res://assets/textures/jungle_leaf_alpha.png") as Texture2D
	leaf_mat.albedo_color = Color(0.42, 0.34, 0.22)
	leaf_mat.roughness = 0.94
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	leaf_mat.alpha_scissor_threshold = 0.42

	var xforms: Array[Transform3D] = []
	for _i: int in range(count * 2):
		if xforms.size() >= count:
			break
		var z: float = rng.randf_range(z_min, z_max)
		if not is_ch2 and z > -6.0 and z < 6.5:
			continue
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		var x: float = side * rng.randf_range(1.8, 11.0)
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) + 0.010
		var sc: float = rng.randf_range(0.70, 1.35)
		var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.0, TAU), rng.randf_range(-0.08, 0.08))).scaled(Vector3(sc, sc, sc))
		xforms.append(Transform3D(b, Vector3(x, y, z)))

	if xforms.is_empty():
		return
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = leaf_mesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "TeakLeafLitterMM"
	mmi.multimesh = mm
	mmi.material_override = leaf_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 36.0
	add_child(mmi)


func _spawn_ch1_porch_vignettes() -> void:
	var pack_y: float = TerrainBuilder.height_at(-4.35, 4.95, false)
	_try_spawn_glb_prop("Ch1PolhutFieldPack", "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-4.35, pack_y, 4.95), Vector3(0.95, 0.95, 0.95), 0.52)

	var off_y: float = TerrainBuilder.height_at(5.85, -18.4, false)
	_try_spawn_glb_prop("Ch1EdgeOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(5.85, off_y, -18.4), Vector3(0.95, 0.95, 0.95), -0.4)

	var tot_y: float = TerrainBuilder.height_at(-6.2, -26.5, false)
	_try_spawn_glb_prop("Ch1BoundaryTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-6.2, tot_y, -26.5), Vector3(1.05, 1.05, 1.05), 0.35)


func _spawn_ch2_trail_vignettes() -> void:
	var items: Array[Array] = [
		["Ch2TrailBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", -2.8, -14.5, 1.0, 0.4],
		["Ch2TrailTwigTotemA", "res://assets/models/props_ch1/ch1_twig_totem.glb", 4.6, -29.0, 1.15, -0.6],
		["Ch2TrailToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", -4.4, -47.5, 0.95, 0.25],
		["Ch2TrailRitualOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", 3.5, -66.0, 1.0, 1.1],
		["Ch2TrailTwigTotemB", "res://assets/models/props_ch1/ch1_twig_totem.glb", -4.8, -81.0, 1.2, 0.85],
	]
	for it: Array in items:
		var x: float = float(it[2])
		var z: float = float(it[3])
		var sc: float = float(it[4])
		var y: float = TerrainBuilder.height_at(x, z, true)
		_try_spawn_glb_prop(String(it[0]), String(it[1]), Vector3(x, y, z), Vector3(sc, sc, sc), float(it[5]))


func _spawn_ch3_crossroad_vignettes() -> void:
	var items: Array[Array] = [
		["Ch3CrossroadOffering", "res://assets/models/props_ch1/ch1_ritual_offering.glb", 3.6, 12.5, 1.0, 0.3],
		["Ch3CrossroadTotem", "res://assets/models/props_ch1/ch1_twig_totem.glb", -5.2, -14.0, 1.1, -0.45],
		["Ch3AbandonedLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", 4.1, -31.5, 1.0, 0.7],
	]
	for it: Array in items:
		var x: float = float(it[2])
		var z: float = float(it[3])
		var sc: float = float(it[4])
		var y: float = TerrainBuilder.height_at(x, z, false)
		_try_spawn_glb_prop(String(it[0]), String(it[1]), Vector3(x, y, z), Vector3(sc, sc, sc), float(it[5]))


func _try_spawn_glb_prop(node_name: String, path: String, pos: Vector3, sc: Vector3, yaw_rad: float, max_dist: float = 46.0, register_wet: bool = false) -> void:
	if not ResourceLoader.exists(path):
		return
	var packed: Resource = ResourceLoader.load(path)
	if packed is PackedScene:
		var inst: Node = (packed as PackedScene).instantiate()
		if inst is Node3D:
			var n3: Node3D = inst as Node3D
			n3.name = node_name
			n3.position = pos
			n3.scale = sc
			n3.rotation.y = yaw_rad
			add_child(n3)
			_apply_cull_recursive(n3, max_dist, register_wet, path)


func _spawn_nature_batch(items: Array[Array], is_ch2: bool) -> void:
	for it: Array in items:
		var node_name: String = String(it[0])
		var path: String = String(it[1])
		var x: float = float(it[2])
		var z: float = float(it[3])
		var sc: float = float(it[4])
		var yaw: float = float(it[5])
		var sink: float = float(it[6])
		var y: float = TerrainBuilder.height_at(x, z, is_ch2) - sink
		_try_spawn_glb_prop(node_name, path, Vector3(x, y, z), Vector3(sc, sc, sc), yaw, 52.0, true)


func _spawn_ch1_nature_pbr_assets() -> void:
	var items: Array[Array] = [
		["Ch1NatBoulderA1", "res://assets/models/nature/nat_mossy_boulder_a.glb", -11.5, -14.0, 1.15, 0.42, 0.06],
		["Ch1NatBoulderB1", "res://assets/models/nature/nat_mossy_boulder_b.glb", 10.2, -22.5, 1.05, -1.10, 0.05],
		["Ch1NatFallenLog1", "res://assets/models/nature/nat_rotting_fallen_log.glb", -10.8, -32.0, 1.05, 0.65, 0.04],
		["Ch1NatStump1", "res://assets/models/nature/nat_buttress_stump.glb", 11.4, -38.5, 1.10, 1.85, 0.05],
		["Ch1NatBoulderA2", "res://assets/models/nature/nat_mossy_boulder_a.glb", -9.6, 26.0, 0.95, 2.20, 0.06],
		["Ch1NatBoulderB2", "res://assets/models/nature/nat_mossy_boulder_b.glb", 12.2, 18.5, 1.10, -0.55, 0.05],
	]
	_spawn_nature_batch(items, false)


func _spawn_ch2_nature_pbr_assets() -> void:
	var items: Array[Array] = [
		["Ch2NatBoulderB1", "res://assets/models/nature/nat_mossy_boulder_b.glb", -5.6, -8.5, 1.15, 0.35, 0.06],
		["Ch2NatFallenLog1", "res://assets/models/nature/nat_rotting_fallen_log.glb", 6.2, -16.0, 1.08, -0.45, 0.04],
		["Ch2NatStump1", "res://assets/models/nature/nat_buttress_stump.glb", -6.4, -24.5, 1.15, 1.20, 0.06],
		["Ch2NatBoulderA1", "res://assets/models/nature/nat_mossy_boulder_a.glb", 5.2, -33.0, 1.25, 2.40, 0.06],
		["Ch2NatFallenLog2", "res://assets/models/nature/nat_rotting_fallen_log.glb", -6.8, -42.0, 1.12, 0.92, 0.04],
		["Ch2NatBoulderB2", "res://assets/models/nature/nat_mossy_boulder_b.glb", 6.5, -51.5, 1.10, -1.65, 0.06],
		["Ch2NatStump2", "res://assets/models/nature/nat_buttress_stump.glb", -5.8, -60.0, 1.05, 0.55, 0.06],
		["Ch2NatBoulderA2", "res://assets/models/nature/nat_mossy_boulder_a.glb", 5.8, -69.5, 1.18, -0.82, 0.06],
		["Ch2NatFallenLog3", "res://assets/models/nature/nat_rotting_fallen_log.glb", -7.2, -77.5, 1.00, 1.75, 0.04],
		["Ch2NatStump3", "res://assets/models/nature/nat_buttress_stump.glb", 6.4, -85.0, 1.20, 2.85, 0.06],
		["Ch2NatBoulderB3", "res://assets/models/nature/nat_mossy_boulder_b.glb", -5.4, 6.0, 1.05, -0.40, 0.06],
		["Ch2NatBoulderA3", "res://assets/models/nature/nat_mossy_boulder_a.glb", 6.2, 11.5, 0.98, 1.45, 0.06],
	]
	_spawn_nature_batch(items, true)


func _spawn_ch3_nature_pbr_assets() -> void:
	var items: Array[Array] = [
		["Ch3NatBoulderA1", "res://assets/models/nature/nat_mossy_boulder_a.glb", -9.5, 18.0, 1.10, 0.85, 0.06],
		["Ch3NatFallenLog1", "res://assets/models/nature/nat_rotting_fallen_log.glb", 10.4, -8.5, 1.02, -0.58, 0.04],
		["Ch3NatStump1", "res://assets/models/nature/nat_buttress_stump.glb", -10.8, -24.0, 1.12, 2.15, 0.06],
		["Ch3NatBoulderB1", "res://assets/models/nature/nat_mossy_boulder_b.glb", 9.8, -38.0, 1.08, 1.35, 0.06],
	]
	_spawn_nature_batch(items, false)


func _spawn_ch6_nature_pbr_assets() -> void:
	var items: Array[Array] = [
		["Ch6NatStump1", "res://assets/models/nature/nat_buttress_stump.glb", -12.5, 14.0, 1.22, 0.45, 0.08],
		["Ch6NatBoulderB1", "res://assets/models/nature/nat_mossy_boulder_b.glb", 13.0, 8.5, 1.18, -1.25, 0.08],
		["Ch6NatFallenLog1", "res://assets/models/nature/nat_rotting_fallen_log.glb", -14.2, -16.5, 1.15, 0.72, 0.06],
		["Ch6NatStump2", "res://assets/models/nature/nat_buttress_stump.glb", 12.8, -28.0, 1.18, 2.35, 0.08],
		["Ch6NatBoulderA1", "res://assets/models/nature/nat_mossy_boulder_a.glb", -11.4, -44.0, 1.25, -0.60, 0.08],
		["Ch6NatBoulderB2", "res://assets/models/nature/nat_mossy_boulder_b.glb", 14.0, -52.0, 1.12, 1.90, 0.08],
	]
	_spawn_nature_batch(items, true)


func _apply_cull_recursive(root: Node, max_dist: float, register_wet: bool = false, wet_hint: String = "") -> void:
	if root is GeometryInstance3D:
		var gi: GeometryInstance3D = root as GeometryInstance3D
		gi.visibility_range_end = max_dist
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if register_wet and root is MeshInstance3D:
			var mi: MeshInstance3D = root as MeshInstance3D
			if mi.mesh != null:
				for s_idx: int in range(mi.mesh.get_surface_count()):
					var mat: Material = mi.get_active_material(s_idx)
					if mat is StandardMaterial3D:
						WorldBuilder.register_wettable_mat(mat as StandardMaterial3D, wet_hint, 0.95)
	for ch: Node in root.get_children():
		_apply_cull_recursive(ch, max_dist, register_wet, wet_hint)


func _spawn_reflection_probe(
	probe_name: String,
	pos: Vector3,
	box_size: Vector3,
	is_interior: bool,
	intensity_val: float
) -> void:
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = probe_name
	probe.position = pos
	probe.size = box_size
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.enable_shadows = false
	probe.interior = is_interior
	probe.box_projection = is_interior
	probe.intensity = intensity_val
	probe.blend_distance = 4.0
	probe.max_distance = 38.0
	if is_interior:
		probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	else:
		probe.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT
	add_child(probe)


func _spawn_chapter_reflection_probes(chapter: GameManager.ChapterId) -> void:
	if GameManager.gfx_low_fx:
		return
	match chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV:
				var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
				_spawn_reflection_probe("ProbePosInterior", Vector3(0.0, base_y + 1.85, 0.2), Vector3(11.0, 4.4, 13.0), true, 0.72)
				var road_y: float = TerrainBuilder.height_at(0.0, 52.0, false)
				_spawn_reflection_probe("ProbeAsphaltHighway", Vector3(0.0, road_y + 2.2, 52.0), Vector3(92.0, 12.0, 22.0), false, 0.78)
		GameManager.ChapterId.CHAPTER_2:
			var fy2: float = TerrainBuilder.height_at(0.0, -36.0, true)
			_spawn_reflection_probe("ProbeForestCenter", Vector3(0.0, fy2 + 2.8, -36.0), Vector3(96.0, 22.0, 110.0), false, 0.68)
		GameManager.ChapterId.CHAPTER_3:
			var fy3: float = TerrainBuilder.height_at(0.0, -10.0, false)
			_spawn_reflection_probe("ProbeVillageSquare", Vector3(0.0, fy3 + 2.6, -10.0), Vector3(88.0, 18.0, 96.0), false, 0.70)
		GameManager.ChapterId.CHAPTER_4:
			var depot_y: float = TerrainBuilder.height_at(-24.0, -4.0, false)
			_spawn_reflection_probe("ProbeLocoDepotInterior", Vector3(-24.0, depot_y + 2.4, -4.0), Vector3(14.0, 6.0, 18.0), true, 0.80)
			var yard_y: float = TerrainBuilder.height_at(4.0, -4.0, false)
			_spawn_reflection_probe("ProbeRailYard", Vector3(4.0, yard_y + 2.5, -4.0), Vector3(58.0, 16.0, 74.0), false, 0.78)
		GameManager.ChapterId.CHAPTER_5:
			var off_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
			_spawn_reflection_probe("ProbeOfficeInterior", Vector3(0.0, off_y + 2.1, 0.0), Vector3(26.0, 6.0, 26.0), true, 0.76)
		GameManager.ChapterId.CHAPTER_6:
			_spawn_reflection_probe("ProbeSwampWater", Vector3(0.0, 2.2, 0.0), Vector3(140.0, 18.0, 140.0), false, 0.82)
		GameManager.ChapterId.CHAPTER_7:
			var hub_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
			_spawn_reflection_probe("ProbeSanctumHub", Vector3(0.0, hub_y + 2.8, 0.0), Vector3(72.0, 18.0, 72.0), false, 0.74)
