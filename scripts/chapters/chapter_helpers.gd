class_name ChapterHelpers
extends RefCounted

# Helper bersama untuk builder modular Chapter 4-7:
# - Loader tekstur aman dengan fallback agar tidak error sebelum aset baru tersedia
# - Builder geometri dasar (box, dinding, pintu engsel, lampu lokal, interactable, papan info)
# - Helper pemasangan NpcMarker 3D ('?') di atas NPC


static func load_tex_fallback(preferred: String, fallback: String = "") -> Texture2D:
	if not preferred.is_empty() and ResourceLoader.exists(preferred):
		return ResourceLoader.load(preferred) as Texture2D
	if not fallback.is_empty() and ResourceLoader.exists(fallback):
		return ResourceLoader.load(fallback) as Texture2D
	return null


static func make_material(
	albedo_preferred: String,
	albedo_fallback: String,
	tint: Color = Color.WHITE,
	roughness: float = 0.88,
	metallic: float = 0.0,
	uv_scale: Vector3 = Vector3.ONE,
	triplanar: bool = false,
	normal_preferred: String = "",
	normal_fallback: String = ""
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.metallic = metallic
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar = triplanar
	var resolved_albedo: String = ""
	if not albedo_preferred.is_empty() and ResourceLoader.exists(albedo_preferred):
		resolved_albedo = albedo_preferred
	elif not albedo_fallback.is_empty() and ResourceLoader.exists(albedo_fallback):
		resolved_albedo = albedo_fallback
	var tex: Texture2D = load_tex_fallback(albedo_preferred, albedo_fallback)
	if tex != null:
		mat.albedo_texture = tex
	var auto_nrm_path: String = (resolved_albedo.get_basename() + "_normal.png") if not resolved_albedo.is_empty() else ""
	var nrm: Texture2D = null
	if not auto_nrm_path.is_empty() and ResourceLoader.exists(auto_nrm_path):
		nrm = ResourceLoader.load(auto_nrm_path) as Texture2D
	else:
		nrm = load_tex_fallback(normal_preferred, normal_fallback)
	if nrm != null:
		mat.normal_enabled = true
		mat.normal_scale = 0.85
		mat.normal_texture = nrm
	if not resolved_albedo.is_empty() and not GameManager.gfx_low_fx:
		var orm_path: String = resolved_albedo.get_basename() + "_orm.png"
		if ResourceLoader.exists(orm_path):
			var orm_tex: Texture2D = ResourceLoader.load(orm_path) as Texture2D
			if orm_tex != null:
				mat.ao_enabled = true
				mat.ao_texture = orm_tex
				mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				mat.ao_light_affect = 0.16
				mat.roughness = 1.0
				mat.roughness_texture = orm_tex
				mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				if metallic > 0.05:
					mat.metallic = 1.0
					mat.metallic_texture = orm_tex
					mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	if not resolved_albedo.is_empty():
		WorldBuilder.apply_macro_detail_if_broad(mat, resolved_albedo)
		WorldBuilder.register_wettable_mat(mat, resolved_albedo)
	return mat


static func spawn_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	mat: Material,
	with_collision: bool = true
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


static func spawn_wall(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	width: float,
	height: float,
	thickness: float,
	yaw_deg: float,
	mat: Material,
	with_collision: bool = true
) -> MeshInstance3D:
	var wall: MeshInstance3D = spawn_box(parent, node_name, pos, Vector3(width, height, thickness), mat, with_collision)
	wall.rotation_degrees.y = yaw_deg
	return wall


static func spawn_hinged_door(
	parent: Node3D,
	node_name: String,
	label: String,
	hinge_pos: Vector3,
	width: float,
	height: float,
	base_yaw: float,
	open_deg: float,
	door_mat: Material,
	frame_mat: Material
) -> DoorInteractable:
	var frame_root: Node3D = Node3D.new()
	frame_root.name = node_name + "_Frame"
	frame_root.position = hinge_pos
	frame_root.rotation.y = base_yaw
	parent.add_child(frame_root)

	var pivot: Node3D = Node3D.new()
	pivot.name = "Pivot"
	frame_root.add_child(pivot)

	var door: DoorInteractable = DoorInteractable.new()
	door.name = node_name
	door.prompt_label = label
	door.open_angle_deg = open_deg
	door.position = Vector3(width * 0.5, height * 0.5 - 0.002, 0.0)
	pivot.add_child(door)
	door.pivot_node_path = door.get_path_to(pivot)

	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(width - 0.01, height - 0.01, 0.08)
	mi.mesh = bm
	mi.material_override = door_mat
	door.add_child(mi)

	var knob_mat: StandardMaterial3D = StandardMaterial3D.new()
	knob_mat.albedo_color = Color(0.84, 0.68, 0.28)
	knob_mat.metallic = 0.7
	knob_mat.roughness = 0.3
	var knob: MeshInstance3D = MeshInstance3D.new()
	var ks: SphereMesh = SphereMesh.new()
	ks.radius = 0.05
	ks.height = 0.1
	knob.mesh = ks
	knob.position = Vector3(width * 0.38, -0.05, 0.06)
	knob.material_override = knob_mat
	door.add_child(knob)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(width, height, 0.22)
	cs.shape = shape
	door.add_child(cs)

	var frame_depth: float = 0.32
	var jamb_w: float = 0.12
	var header_h: float = 0.12
	spawn_box(frame_root, "JambL", Vector3(-jamb_w * 0.5, (height + header_h) * 0.5, 0.0), Vector3(jamb_w, height + header_h, frame_depth), frame_mat, false)
	spawn_box(frame_root, "JambR", Vector3(width + jamb_w * 0.5, (height + header_h) * 0.5, 0.0), Vector3(jamb_w, height + header_h, frame_depth), frame_mat, false)
	spawn_box(frame_root, "HeaderTop", Vector3(width * 0.5, height + header_h * 0.5, 0.0), Vector3(width + jamb_w * 2.0, header_h, frame_depth + 0.004), frame_mat, false)

	var stop_z: float = 0.056 if open_deg > 0.0 else -0.056
	spawn_box(frame_root, "StopL", Vector3(0.012, height * 0.5, stop_z), Vector3(0.024, height, 0.024), frame_mat, false)
	spawn_box(frame_root, "StopR", Vector3(width - 0.012, height * 0.5, stop_z), Vector3(0.024, height, 0.024), frame_mat, false)
	spawn_box(frame_root, "StopTop", Vector3(width * 0.5, height - 0.012, stop_z), Vector3(maxf(0.1, width - 0.048), 0.024, 0.024), frame_mat, false)
	return door


static func spawn_local_light(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	color: Color,
	energy: float = 1.4,
	omni_range: float = 14.0
) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.name = node_name
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = omni_range
	light.omni_attenuation = 1.40
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 12.0
	parent.add_child(light)
	return light


static func spawn_interactable(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action_id: String,
	pos: Vector3,
	box_size: Vector3,
	mat: Material = null,
	one_shot: bool = false,
	disappear: bool = false
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action_id
	obj.one_shot = one_shot
	obj.disappear_on_use = disappear
	obj.interact_radius = maxf(3.4, box_size.length() * 0.85)
	obj.position = pos

	if mat != null:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = box_size
		mi.mesh = bm
		mi.material_override = mat
		obj.add_child(mi)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size * 1.25
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func attach_npc_marker(npc_holder: Node3D, npc_id: String, height: float = 2.18) -> NpcMarker:
	var marker: NpcMarker = NpcMarker.new()
	marker.name = "QuestMarker"
	marker.npc_id = npc_id
	marker.base_height = height
	npc_holder.add_child(marker)
	return marker


static func spawn_npc(
	parent: Node3D,
	node_name: String,
	glb_path: String,
	pos: Vector3,
	yaw_deg: float,
	default_anim: String,
	prompt_text: String,
	action_id: String,
	scale_factor: float = 1.0,
	marker_npc_id: String = ""
) -> Dictionary:
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation_degrees.y = yaw_deg
	parent.add_child(holder)

	var anim_player: AnimationPlayer = null
	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
		if packed != null:
			var model: Node3D = packed.instantiate() as Node3D
			if model != null:
				model.name = "Model"
				model.scale = Vector3.ONE * scale_factor
				holder.add_child(model)
				anim_player = WorldBuilder._find_animation_player(model)
				if anim_player != null:
					WorldBuilder.play_npc_animation(anim_player, default_anim)

	var interactable: Interactable = Interactable.new()
	interactable.name = node_name + "_Interact"
	interactable.prompt_label = prompt_text
	interactable.action_id = action_id
	interactable.one_shot = true
	interactable.disappear_on_use = false
	interactable.interact_radius = 3.8
	holder.add_child(interactable)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.85
	cs.shape = cap
	cs.position = Vector3(0.0, 0.95, 0.0)
	interactable.add_child(cs)

	var marker: NpcMarker = null
	if not marker_npc_id.is_empty():
		marker = attach_npc_marker(holder, marker_npc_id, 2.16 * scale_factor)

	var res: Dictionary = {
		"node": holder,
		"anim": anim_player,
		"interact": interactable,
		"marker": marker,
	}
	if anim_player != null:
		configure_dynamic_npc(res, PackedStringArray([default_anim, "Idle", "Idle_FoldArms", "breathing_idle"]), "Idle_Talking")
	return res


static func configure_dynamic_npc(
	npc_dict: Dictionary,
	anim_pool: PackedStringArray,
	talk_anim: String = "Idle_Talking"
) -> void:
	var holder: Node3D = npc_dict.get("node", null) as Node3D
	if holder == null:
		return
	if not holder.is_in_group("dynamic_npc"):
		holder.add_to_group("dynamic_npc")
	holder.set_meta("anim_pool", anim_pool)
	holder.set_meta("talk_anim", talk_anim)
	holder.set_meta("base_yaw", holder.rotation.y)
	holder.set_meta("target_yaw", holder.rotation.y)
	holder.set_meta("pose_index", 0)
	holder.set_meta("pose_timer", randf_range(5.5, 11.5))
	holder.set_meta("talk_timer", 0.0)
	holder.set_meta("oneshot_return_timer", 0.0)


static func spawn_glb(
	parent: Node3D,
	node_name: String,
	glb_path: String,
	pos: Vector3,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_vec: Vector3 = Vector3.ONE,
	mat_overrides: Dictionary = {}
) -> Node3D:
	if not ResourceLoader.exists(glb_path):
		return null
	var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
	if packed == null:
		return null
	var inst: Node = packed.instantiate()
	if not (inst is Node3D):
		inst.queue_free()
		return null
	var root_n: Node3D = inst as Node3D
	root_n.name = node_name
	root_n.position = pos
	root_n.rotation_degrees = rot_deg
	root_n.scale = scale_vec
	parent.add_child(root_n)

	if not mat_overrides.is_empty():
		var stack: Array[Node] = [root_n]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D:
				var mi: MeshInstance3D = cur as MeshInstance3D
				if mi.mesh != null:
					for s_i: int in range(mi.mesh.get_surface_count()):
						var mat: Material = mi.get_active_material(s_i)
						var mname: String = mat.resource_name.to_lower() if mat != null else ""
						var applied: bool = false
						for k: Variant in mat_overrides.keys():
							var key_str: String = str(k).to_lower()
							if mname == key_str:
								mi.set_surface_override_material(s_i, mat_overrides[k] as Material)
								applied = true
								break
						if not applied:
							for k: Variant in mat_overrides.keys():
								var key_str: String = str(k).to_lower()
								if not key_str.is_empty() and mname.contains(key_str):
									mi.set_surface_override_material(s_i, mat_overrides[k] as Material)
									break
			for ch: Node in cur.get_children():
				stack.append(ch)
	WorldBuilder._apply_pbr_detail_to_glb(root_n)
	return root_n


static func spawn_phantom_npc(
	parent: Node3D,
	node_name: String,
	glb_path: String,
	pos: Vector3,
	yaw_deg: float,
	default_anim: String,
	voice_path: String,
	whisper_title: String,
	whisper_text: String,
	trigger_dist: float = 12.5
) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation_degrees.y = yaw_deg
	holder.add_to_group("phantom_apparition")
	holder.set_meta("voice_path", voice_path)
	holder.set_meta("whisper_title", whisper_title)
	holder.set_meta("whisper_text", whisper_text)
	holder.set_meta("trigger_dist", trigger_dist)
	holder.set_meta("triggered", false)
	holder.set_meta("pre_react_done", false)
	parent.add_child(holder)

	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
		if packed != null:
			var model: Node3D = packed.instantiate() as Node3D
			if model != null:
				model.name = "Model"
				holder.add_child(model)
				var ap: AnimationPlayer = WorldBuilder._find_animation_player(model)
				if ap != null:
					WorldBuilder.play_npc_animation(ap, default_anim)
	return holder


static func apply_prop_cull(node: Node, max_dist: float, small_shadow_cutoff: float = 0.0, small_dist: float = 0.0) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			var sz_max: float = 99.0
			if mi.mesh != null:
				var aabb_sz: Vector3 = mi.mesh.get_aabb().size
				sz_max = maxf(aabb_sz.x, maxf(aabb_sz.y, aabb_sz.z))
			var is_small: bool = (small_shadow_cutoff > 0.0 and sz_max < small_shadow_cutoff)
			mi.visibility_range_end = small_dist if (is_small and small_dist > 0.0) else max_dist
			mi.visibility_range_end_margin = 4.0
			if is_small:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch.get_child_count() > 0:
			apply_prop_cull(ch, max_dist, small_shadow_cutoff, small_dist)


static func spawn_survival_pickup(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	consumable_id: String,
	prompt_label: String,
	rot_y: float = 0.0
) -> Interactable:
	var item_labels: Dictionary = {
		"berry": "Buah Berry Hutan",
		"mushroom": "Jamur Hutan",
		"herb": "Daun Herbal",
		"honey": "Sarang Madu Liar",
		"bamboo_water": "Air Bambu",
		"resin": "Getah Pinus",
	}
	var item_glbs: Dictionary = {
		"berry": "res://assets/models/items/item_berry_cluster.glb",
		"mushroom": "res://assets/models/items/item_mushroom_cluster.glb",
		"herb": "res://assets/models/items/item_herb_bundle.glb",
		"honey": "res://assets/models/items/item_honeycomb.glb",
		"bamboo_water": "res://assets/models/items/item_bamboo_canteen.glb",
		"resin": "res://assets/models/items/item_pine_resin.glb",
	}
	var it: Interactable = Interactable.new()
	it.name = node_name
	it.prompt_label = prompt_label
	it.consumable_id = consumable_id
	it.consumable_label = str(item_labels.get(consumable_id, "Logistik"))
	it.one_shot = true
	it.disappear_on_use = true
	it.interact_radius = 2.8
	it.position = pos
	it.rotation.y = rot_y
	it.collision_layer = 4
	it.collision_mask = 0
	var col: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = Vector3(0.75, 0.75, 0.75)
	col.shape = sh
	col.position = Vector3(0.0, 0.30, 0.0)
	it.add_child(col)
	var glb_path: String = str(item_glbs.get(consumable_id, ""))
	if not glb_path.is_empty() and ResourceLoader.exists(glb_path):
		var sc: float = 1.25 if consumable_id == "bamboo_water" else 1.15
		var inst: Node3D = spawn_glb(it, "PickupVisual", glb_path, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3(sc, sc, sc))
		if inst != null:
			apply_prop_cull(inst, 28.0, 0.5, 22.0)
	parent.add_child(it)
	return it


static func spawn_hide_spot(
	parent: Node3D,
	node_name: String,
	prompt: String,
	pos: Vector3,
	yaw_deg: float = 0.0
) -> Interactable:
	var spot: Node3D = Node3D.new()
	spot.name = node_name
	spot.position = pos
	spot.rotation.y = deg_to_rad(yaw_deg)
	parent.add_child(spot)

	var wood_mat: StandardMaterial3D = make_material(
		"res://assets/textures/ch4_carriage_wood.png",
		"res://assets/textures/bridge_wood_planks.png",
		Color(0.36, 0.30, 0.24),
		0.90,
		0.02,
		Vector3(1.4, 1.4, 1.4)
	)
	var dark_mat: StandardMaterial3D = make_material(
		"res://assets/textures/ch7_banyan_bark.png",
		"res://assets/textures/ch4_carriage_wood.png",
		Color(0.24, 0.22, 0.19),
		0.94,
		0.0,
		Vector3(1.2, 1.2, 1.2)
	)
	# 3-sided weathered timber cover alcove (open front on +Z so player can peek out)
	spawn_box(spot, "BackPanel", Vector3(0.0, 0.95, -0.78), Vector3(1.75, 1.90, 0.16), wood_mat, true)
	spawn_box(spot, "LeftPanel", Vector3(-0.82, 0.95, -0.05), Vector3(0.16, 1.90, 1.50), wood_mat, true)
	spawn_box(spot, "RightPanel", Vector3(0.82, 0.95, -0.05), Vector3(0.16, 1.90, 1.50), wood_mat, true)
	spawn_box(spot, "TopCover", Vector3(0.0, 1.94, -0.05), Vector3(1.88, 0.14, 1.62), dark_mat, false)
	apply_prop_cull(spot, 56.0, 1.0, 34.0)

	var it: Interactable = spawn_interactable(
		spot,
		"Int_" + node_name,
		prompt,
		"toggle_hide_spot",
		Vector3(0.0, 1.0, 0.15),
		Vector3(1.8, 2.0, 1.9),
		null,
		false,
		false
	)
	it.interact_radius = 3.0
	return it
