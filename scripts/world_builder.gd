class_name WorldBuilder
extends RefCounted

# Membangun Pos Pengawasan Sektor IV multi-ruangan penuh detail (Beranda, Ruang Jaga, Ruang Arsip,
# Kamar Tidur, Dapur Belakang, Atap Limasan, Pintu Engsel Animasi, Jalan Aspal Berkontur + Tiang Listrik,
# Gerbang Hutan Larangan berpalang kayu) serta Chapter 2 (Hutan Larangan masif berliku tanpa camp awal,
# Gua Petilasan Labirin batu organik, dan Penunggu Gua berjubah gelap bermata merah).


static var _wettable_mats: Array[Dictionary] = []
static var _terrain_shader_mats: Array[WeakRef] = []
static var _current_rain_wetness: float = 0.0
static var _wetness_needs_resync: bool = true
static var _macro_var_tex: Texture2D = null


static var _water_zones: Array[Dictionary] = []


static func register_water_zone(center: Vector3, size_xz: Vector2, shader_mat: ShaderMaterial = null) -> void:
	_water_zones.append({
		"center": center,
		"half_x": size_xz.x * 0.5,
		"half_z": size_xz.y * 0.5,
		"mat": weakref(shader_mat) if shader_mat != null else null,
	})


static func get_water_depth_at(world_pos: Vector3) -> float:
	var best_depth: float = 0.0
	for z: Dictionary in _water_zones:
		var c: Vector3 = z["center"] as Vector3
		if absf(world_pos.x - c.x) <= float(z["half_x"]) and absf(world_pos.z - c.z) <= float(z["half_z"]):
			var depth: float = c.y - world_pos.y
			if depth > best_depth:
				best_depth = depth
	return best_depth


static func update_player_water_ripple(pos: Vector3, ripple_age: float, ripple_strength: float) -> void:
	if _water_zones.is_empty():
		return
	for z: Dictionary in _water_zones:
		var wr: WeakRef = z["mat"] as WeakRef
		if wr == null:
			continue
		var sm: ShaderMaterial = wr.get_ref() as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("player_pos", pos)
			sm.set_shader_parameter("ripple_age", ripple_age)
			sm.set_shader_parameter("ripple_strength", ripple_strength)


static func make_swamp_water_material(tint: Color, uv_scale: float, normal_depth: float, flow_speed: float = 0.018) -> Material:
	if not GameManager.gfx_low_fx and ResourceLoader.exists("res://shaders/swamp_water.gdshader"):
		var sh: Shader = ResourceLoader.load("res://shaders/swamp_water.gdshader") as Shader
		if sh != null:
			var sm: ShaderMaterial = ShaderMaterial.new()
			sm.shader = sh
			sm.set_shader_parameter("water_tint", tint)
			sm.set_shader_parameter("uv_scale", uv_scale)
			sm.set_shader_parameter("normal_depth", normal_depth)
			sm.set_shader_parameter("flow_speed", flow_speed)
			if ResourceLoader.exists("res://assets/textures/swamp_water.png"):
				sm.set_shader_parameter("albedo_tex", ResourceLoader.load("res://assets/textures/swamp_water.png"))
			if ResourceLoader.exists("res://assets/textures/swamp_water_normal.png"):
				sm.set_shader_parameter("normal_tex", ResourceLoader.load("res://assets/textures/swamp_water_normal.png"))
			return sm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.38
	mat.metallic = 0.0
	mat.specular = 0.25
	mat.uv1_scale = Vector3(uv_scale, uv_scale, 1.0)
	if ResourceLoader.exists("res://assets/textures/swamp_water.png"):
		mat.albedo_texture = ResourceLoader.load("res://assets/textures/swamp_water.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/swamp_water_normal.png"):
		mat.normal_enabled = true
		mat.normal_scale = normal_depth
		mat.normal_texture = ResourceLoader.load("res://assets/textures/swamp_water_normal.png") as Texture2D
	return mat


static func reset_wetness_registry() -> void:
	_wettable_mats.clear()
	_terrain_shader_mats.clear()
	_water_zones.clear()
	_wetness_needs_resync = true


static func needs_wetness_resync() -> bool:
	return _wetness_needs_resync


static func register_terrain_shader_mat(mat: ShaderMaterial) -> void:
	if mat == null:
		return
	_terrain_shader_mats.append(weakref(mat))
	mat.set_shader_parameter("rain_wetness", _current_rain_wetness)


static func _is_indoor_texture(tex_path: String) -> bool:
	if tex_path.is_empty():
		return false
	var low: String = tex_path.to_lower()
	for kw: String in ["bedroom", "kitchen", "house_wall_int", "furniture", "ch5_office", "ch5_ceramic", "ch5_tile", "ch5_metal", "cardboard", "rug", "note", "calendar", "notice", "plaque", "ledger", "journal", "photo", "breaker", "sign", "banner", "shelves"]:
		if low.find(kw) != -1:
			return true
	return false


static func _is_broad_macro_texture(tex_path: String) -> bool:
	if tex_path.is_empty() or _is_indoor_texture(tex_path):
		return false
	var low: String = tex_path.to_lower()
	for kw: String in ["asphalt", "ground", "mud", "ravine", "rock", "stone", "boulder", "brick", "concrete", "depot_floor", "depot_wall", "wall_ext", "weathered_wall", "village_house_wall", "roof", "planks", "wood_aged", "bark"]:
		if low.find(kw) != -1:
			return true
	return false


static func apply_macro_detail_if_broad(mat: StandardMaterial3D, tex_path: String) -> void:
	if mat == null or GameManager.gfx_low_fx or not _is_broad_macro_texture(tex_path):
		return
	if _macro_var_tex == null and ResourceLoader.exists("res://assets/textures/pbr_macro_variation.png"):
		_macro_var_tex = ResourceLoader.load("res://assets/textures/pbr_macro_variation.png") as Texture2D
	if _macro_var_tex == null:
		return
	mat.detail_enabled = true
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	mat.detail_albedo = _macro_var_tex
	mat.uv2_triplanar = true
	mat.uv2_world_triplanar = true
	mat.uv2_scale = Vector3(0.055, 0.055, 0.055)


static func register_wettable_mat(mat: StandardMaterial3D, tex_path: String = "", wet_strength: float = 1.0) -> void:
	if mat == null or _is_indoor_texture(tex_path):
		return
	var eff_strength: float = wet_strength
	var low: String = tex_path.to_lower()
	if low.find("asphalt") != -1 or low.find("mud") != -1 or low.find("wet") != -1:
		eff_strength = maxf(eff_strength, 1.15)
	elif low.find("bark") != -1 or low.find("wood") != -1:
		eff_strength = minf(eff_strength, 0.82)
	var entry: Dictionary = {
		"ref": weakref(mat),
		"base_rough": mat.roughness,
		"base_albedo": mat.albedo_color,
		"has_orm": mat.roughness_texture != null,
		"strength": eff_strength,
	}
	_wettable_mats.append(entry)
	if _current_rain_wetness > 0.005:
		_apply_wetness_to_entry(entry, _current_rain_wetness)


static func _apply_wetness_to_entry(entry: Dictionary, wetness: float) -> void:
	var wr: WeakRef = entry["ref"] as WeakRef
	if wr == null:
		return
	var mat: StandardMaterial3D = wr.get_ref() as StandardMaterial3D
	if mat == null:
		return
	var w: float = clampf(wetness * float(entry["strength"]), 0.0, 1.0)
	var base_col: Color = entry["base_albedo"] as Color
	var dark_mult: float = lerpf(1.0, 0.89, w)
	mat.albedo_color = Color(base_col.r * dark_mult, base_col.g * dark_mult, base_col.b * dark_mult, base_col.a)
	var base_rough: float = float(entry["base_rough"])
	if bool(entry["has_orm"]):
		mat.roughness = lerpf(1.0, 0.78, w)
	else:
		mat.roughness = lerpf(base_rough, maxf(0.58, base_rough * 0.78), w)
	mat.metallic_specular = lerpf(0.42, 0.50, w)


static func set_rain_wetness(wetness: float, force: bool = false) -> void:
	var clamped: float = clampf(wetness, 0.0, 1.0)
	if not force and not _wetness_needs_resync and absf(clamped - _current_rain_wetness) < 0.15:
		return
	_current_rain_wetness = clamped
	_wetness_needs_resync = false
	var live_terrains: Array[WeakRef] = []
	for wr: WeakRef in _terrain_shader_mats:
		var sm: ShaderMaterial = wr.get_ref() as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("rain_wetness", clamped)
			live_terrains.append(wr)
	_terrain_shader_mats = live_terrains
	var live_mats: Array[Dictionary] = []
	for entry: Dictionary in _wettable_mats:
		var wr: WeakRef = entry["ref"] as WeakRef
		if wr != null and wr.get_ref() != null:
			_apply_wetness_to_entry(entry, clamped)
			live_mats.append(entry)
	_wettable_mats = live_mats


static func build_chapter(chapter: GameManager.ChapterId, parent: Node3D) -> Dictionary:
	reset_wetness_registry()
	var res: Dictionary = {"house_lights": [], "guardian": null}
	match chapter:
		GameManager.ChapterId.CHAPTER_1:
			if GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA:
				res = build_ch1_desa_penyangga(parent)
			elif GameManager.ch1_sub_zone == GameManager.Ch1SubZone.KANTOR_DINAS:
				res = build_ch1_kantor_dinas(parent)
			elif GameManager.ch1_sub_zone == GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO:
				res = build_ch1_kalirejo_trail(parent)
			else:
				res = build_chapter_1(parent)
		GameManager.ChapterId.CHAPTER_2:
			res = build_chapter_2(parent)
		GameManager.ChapterId.CHAPTER_2B:
			res = Ch2bPassageBuilder.build(parent)
		GameManager.ChapterId.CHAPTER_3:
			match GameManager.ch3_sub_zone:
				GameManager.Ch3SubZone.LADANG_TEMBAKAU:
					res = Ch3LadangBuilder.build(parent)
				GameManager.Ch3SubZone.PEMAKAMAN_SENDANG:
					res = Ch3SendangBuilder.build(parent)
				GameManager.Ch3SubZone.POS_LERENG_SELATAN:
					res = Ch3PosLerengBuilder.build(parent)
				_:
					res = build_chapter_3(parent)
		GameManager.ChapterId.CHAPTER_4:
			match GameManager.ch4_sub_zone:
				GameManager.Ch4SubZone.JALUR_GERBONG:
					Ch4GerbongBuilder.build(parent)
				GameManager.Ch4SubZone.MENARA_SINYAL:
					Ch4MenaraSinyalBuilder.build(parent)
				GameManager.Ch4SubZone.BENGKEL_LOKO:
					Ch4BengkelLokoBuilder.build(parent)
				_:
					Ch4Builder.build(parent)
		GameManager.ChapterId.CHAPTER_5:
			match GameManager.ch5_sub_zone:
				GameManager.Ch5SubZone.RUMAH_GENSET:
					Ch5GensetBuilder.build(parent)
				GameManager.Ch5SubZone.MENARA_RADIO:
					Ch5MenaraRadioBuilder.build(parent)
				GameManager.Ch5SubZone.GARASI_INSINERATOR:
					Ch5GarasiBuilder.build(parent)
				_:
					Ch5Builder.build(parent)
		GameManager.ChapterId.CHAPTER_6:
			match GameManager.ch6_sub_zone:
				GameManager.Ch6SubZone.PERKEMAHAN_1996:
					Ch6PerkemahanBuilder.build(parent)
				GameManager.Ch6SubZone.DERMAGA_TENGGELAM:
					Ch6DermagaBuilder.build(parent)
				GameManager.Ch6SubZone.SUMUR_TUA:
					Ch6SumurBuilder.build(parent)
				_:
					Ch6Builder.build(parent)
		GameManager.ChapterId.CHAPTER_7:
			match GameManager.ch7_sub_zone:
				GameManager.Ch7SubZone.AKAR_BERINGIN:
					Ch7AkarBeringinBuilder.build(parent)
				GameManager.Ch7SubZone.BALE_GAMELAN:
					Ch7GamelanBuilder.build(parent)
				GameManager.Ch7SubZone.PETILASAN_SESEPUH:
					Ch7PetilasanSesepuhBuilder.build(parent)
				_:
					Ch7Builder.build(parent)
		_:
			res = build_chapter_1(parent)
	WorldDetailProps.populate_chapter(chapter, parent)
	_optimize_world_meshes(parent, chapter)
	return res


static func _optimize_world_meshes(root: Node, chapter: GameManager.ChapterId) -> void:
	if root == null:
		return
	var is_mob_os: bool = OS.has_feature("android") or OS.has_feature("mobile")
	var is_ch1_pos: bool = (chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.POS_SEKTOR_IV)
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch: Node in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D):
			continue
		var mi: MeshInstance3D = cur as MeshInstance3D
		if mi.mesh == null:
			continue
		var nlow: String = mi.name.to_lower()
		if nlow == "terrainmesh" or nlow.contains("asphalthighway") or nlow.contains("sky") or nlow.contains("water"):
			continue
		var aabb: AABB = mi.get_aabb()
		var sz: Vector3 = aabb.size * mi.scale.abs()
		var max_dim: float = maxf(sz.x, maxf(sz.y, sz.z))
		# Hitung posisi lokal relatif terhadap root untuk deteksi interior Pos Sektor IV
		var rel_pos: Vector3 = mi.position
		var p_walk: Node = mi.get_parent()
		while p_walk != null and p_walk != root:
			if p_walk is Node3D:
				rel_pos += (p_walk as Node3D).position
			p_walk = p_walk.get_parent()
		if nlow.contains("doorleaf") or (mi.get_parent() is DoorInteractable):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 90.0
				mi.visibility_range_end_margin = 8.0
			continue
		var is_arch_structure: bool = (
			nlow.contains("wall") or nlow.contains("door") or nlow.contains("win") or nlow.contains("porch")
			or nlow.contains("pillar") or nlow.contains("column") or nlow.contains("post") or nlow.contains("roof")
			or nlow.contains("ceiling") or nlow.contains("floor") or nlow.contains("foundation") or nlow.contains("stair")
			or nlow.contains("beam") or nlow.contains("gate") or nlow.contains("shed") or nlow.contains("facade")
			or nlow.contains("sign") or nlow.contains("halte") or nlow.contains("warung") or nlow.contains("house")
			or nlow.contains("balai") or nlow.contains("gardu") or nlow.contains("langgar") or nlow.contains("bridge")
			or nlow.contains("part") or nlow.contains("rail") or nlow.contains("frame") or nlow.contains("glass")
		)
		if nlow.contains("glass"):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if is_arch_structure:
			if is_mob_os and (max_dim < 0.72 or nlow.contains("baseboard")):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if mi.visibility_range_end <= 0.0:
					mi.visibility_range_end = 45.0
					mi.visibility_range_end_margin = 5.0
			elif mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 84.0 if is_mob_os else 125.0
				mi.visibility_range_end_margin = 8.0 if is_mob_os else 10.0
			continue
		var in_pos_interior: bool = is_ch1_pos and absf(rel_pos.x) < 4.30 and rel_pos.z > -5.10 and rel_pos.z < 3.65
		if in_pos_interior and max_dim < 0.85:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 16.0
				mi.visibility_range_end_margin = 2.5
		elif max_dim < 1.55:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 20.0 if in_pos_interior else 34.0
				mi.visibility_range_end_margin = 3.0 if in_pos_interior else 4.0
		elif in_pos_interior and max_dim < 3.8:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 22.0
				mi.visibility_range_end_margin = 3.0
		elif max_dim < 4.8:
			if is_mob_os and max_dim < 2.6:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 50.0 if is_mob_os else 64.0
				mi.visibility_range_end_margin = 5.0 if is_mob_os else 6.0
		elif max_dim < 42.0:
			if mi.visibility_range_end <= 0.0:
				mi.visibility_range_end = 82.0 if is_mob_os else 115.0
				mi.visibility_range_end_margin = 7.0 if is_mob_os else 8.0


static func build_chapter_1(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	# 1. Jalan Raya Aspal Berkontur (mengikuti tinggi tanah + 0.065m membentang penuh 208m!)
	_build_asphalt_highway(parent)

	# 2. Rumah Dinas Pos Pengawasan Sektor IV (Multi-Ruangan, Triplanar Crisp Textures)
	var base_y: float = TerrainBuilder.height_at(0.0, 0.0, false)
	var wall_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.66, 0.65, 0.61), 0.92, 0.36)
	var wall_inner_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wall_int.png", Color(0.60, 0.58, 0.54), 0.88, 0.42)
	var wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/wood_teak.png", Color(0.60, 0.52, 0.44), 0.82, 0.52)
	var aged_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wood_beam.png", Color(0.56, 0.52, 0.46), 0.86, 0.45)
	var forest_bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.68, 0.66, 0.62), 0.94, 0.48)
	var door_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_door_wood.png", Color(0.58, 0.46, 0.36), 0.80, 0.55)
	var floor_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/heritage_tile.png", Color(0.56, 0.54, 0.51), 0.56, 0.55)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.64, 0.58, 0.52), 0.86, 0.42)
	var concrete_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.46, 0.46, 0.43), 0.93, 0.48)
	var gate_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/forbidden_gate_wood.png", Color(0.94, 0.91, 0.86), 0.90, 0.48)
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.16, 0.22, 0.24, 0.44)
	glass_mat.roughness = 0.24
	glass_mat.metallic = 0.04
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY

	# Fondasi batu & lantai ubin teraso (bebas overlap/Z-fighting di Android GLES3)
	_spawn_box(parent, "Foundation", Vector3(0.0, base_y + 0.10, 0.2), Vector3(9.4, 0.30, 11.4), concrete_mat, true)
	_spawn_box(parent, "MainFloor", Vector3(0.0, base_y + 0.29, 0.2), Vector3(9.0, 0.08, 11.0), floor_mat, true)
	# Tangga Beranda Depan & Belakang (tiap anak tangga terpisah bersih tanpa irisan Z-fighting!)
	_spawn_box(parent, "Stair1", Vector3(0.0, base_y + 0.055, 6.82), Vector3(3.00, 0.11, 0.36), concrete_mat, false)
	_spawn_box(parent, "Stair2", Vector3(0.0, base_y + 0.105, 6.44), Vector3(2.98, 0.21, 0.35), concrete_mat, false)
	_spawn_box(parent, "Stair3", Vector3(0.0, base_y + 0.155, 6.08), Vector3(2.96, 0.31, 0.33), concrete_mat, false)
	_spawn_walkable_ramp(parent, "FrontPorchRamp", Vector3(0.0, base_y - 0.04, 6.90), Vector3(0.0, base_y + 0.33, 5.55), 3.1)
	_spawn_box(parent, "BackStair1", Vector3(0.0, base_y + 0.10, -5.95), Vector3(2.4, 0.20, 0.50), concrete_mat, false)
	_spawn_box(parent, "BackStair2", Vector3(0.0, base_y + 0.22, -5.58), Vector3(2.4, 0.20, 0.42), concrete_mat, false)
	_spawn_walkable_ramp(parent, "BackPorchRamp", Vector3(0.0, base_y - 0.04, -6.55), Vector3(0.0, base_y + 0.33, -5.25), 2.5)

	var fy: float = base_y + 0.33 # Permukaan lantai interior

	# Dinding Luar (tinggi 3.3m) — DENGAN BUKAAN JENDELA NYATA agar kaca transparan terlihat dari dalam & luar!
	# Belakang (z = -5.2): bukaan Pintu Belakang x=0 + bukaan jendela WinBackL di x=-2.8
	_spawn_box(parent, "WallBackL_Outer", Vector3(-3.975, fy + 1.65, -5.2), Vector3(1.05, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackL_Inner", Vector3(-1.425, fy + 1.65, -5.2), Vector3(1.45, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackL_Sill", Vector3(-2.80, fy + 0.605, -5.2), Vector3(1.30, 1.21, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackL_Lintel", Vector3(-2.80, fy + 2.795, -5.2), Vector3(1.30, 1.01, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackR", Vector3(2.6, fy + 1.65, -5.2), Vector3(3.8, 3.3, 0.24), wall_mat, true)
	_spawn_box(parent, "WallBackTop", Vector3(0.0, fy + 2.85, -5.2), Vector3(1.4, 0.9, 0.24), wall_mat, true)

	# Kiri (x = -4.4) & Kanan (x = +4.4) dengan bukaan jendela WinLeft1 / WinRight1 di z = 1.2
	for side_tag: String in ["Left", "Right"]:
		var sx_w: float = -4.4 if side_tag == "Left" else 4.4
		_spawn_box(parent, "Wall%s_N" % side_tag, Vector3(sx_w, fy + 1.65, -2.425), Vector3(0.24, 3.3, 5.75), wall_mat, true)
		_spawn_box(parent, "Wall%s_S" % side_tag, Vector3(sx_w, fy + 1.65, 2.925), Vector3(0.24, 3.3, 1.95), wall_mat, true)
		_spawn_box(parent, "Wall%s_Sill" % side_tag, Vector3(sx_w, fy + 0.58, 1.20), Vector3(0.24, 1.16, 1.50), wall_mat, true)
		_spawn_box(parent, "Wall%s_Lintel" % side_tag, Vector3(sx_w, fy + 2.82, 1.20), Vector3(0.24, 0.96, 1.50), wall_mat, true)

	# Depan (z = +3.8): bukaan Pintu Utama x=0 + bukaan jendela WinFrontL (x=-2.9) & WinFrontR (x=+2.9)
	_spawn_box(parent, "WallFrontL_Outer", Vector3(-3.935, fy + 1.65, 3.8), Vector3(0.67, 3.28, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontL_Inner", Vector3(-1.505, fy + 1.65, 3.8), Vector3(1.39, 3.28, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontL_Sill", Vector3(-2.90, fy + 0.58, 3.8), Vector3(1.40, 1.16, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontL_Lintel", Vector3(-2.90, fy + 2.815, 3.8), Vector3(1.40, 0.95, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontR_Inner", Vector3(1.505, fy + 1.65, 3.8), Vector3(1.39, 3.28, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontR_Outer", Vector3(3.935, fy + 1.65, 3.8), Vector3(0.67, 3.28, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontR_Sill", Vector3(2.90, fy + 0.58, 3.8), Vector3(1.40, 1.16, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontR_Lintel", Vector3(2.90, fy + 2.815, 3.8), Vector3(1.40, 0.95, 0.24), wall_mat, true)
	_spawn_box(parent, "WallFrontTop", Vector3(0.0, fy + 2.85, 3.8), Vector3(1.6, 0.9, 0.24), wall_mat, true)

	# === SEKAT MULTI-RUANGAN (4 RUANGAN UTAMA!) ===
	# 1) Ruang Arsip Kiri (x = -4.4..-1.6, z = -1.6..+3.8) dengan pintu masuk di z = +0.8
	_spawn_box(parent, "PartArsipFront", Vector3(-1.6, fy + 1.65, 2.65), Vector3(0.20, 3.3, 2.3), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipBack", Vector3(-1.6, fy + 1.65, -0.65), Vector3(0.20, 3.3, 1.7), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipTop", Vector3(-1.6, fy + 2.85, 0.85), Vector3(0.20, 0.9, 1.35), wall_inner_mat, true)
	_spawn_box(parent, "PartArsipSouth", Vector3(-3.0, fy + 1.65, -1.6), Vector3(2.8, 3.3, 0.20), wall_inner_mat, true)

	# 2) Kamar Tidur Kanan (x = +1.6..+4.4, z = -1.6..+3.8) dengan pintu masuk di z = +0.8
	_spawn_box(parent, "PartBedFront", Vector3(1.6, fy + 1.65, 2.65), Vector3(0.20, 3.3, 2.3), wall_inner_mat, true)
	_spawn_box(parent, "PartBedBack", Vector3(1.6, fy + 1.65, -0.65), Vector3(0.20, 3.3, 1.7), wall_inner_mat, true)
	_spawn_box(parent, "PartBedTop", Vector3(1.6, fy + 2.85, 0.85), Vector3(0.20, 0.9, 1.35), wall_inner_mat, true)
	_spawn_box(parent, "PartBedSouth", Vector3(3.0, fy + 1.65, -1.6), Vector3(2.8, 3.3, 0.20), wall_inner_mat, true)

	# 3) Pintu Berengsel Animasi
	_spawn_hinged_door(parent, "MainDoor", "Pintu Utama", Vector3(-0.72, fy, 3.8), 1.44, 2.32, 0.0, -95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BackDoor", "Pintu Belakang", Vector3(-0.64, fy, -5.2), 1.28, 2.30, 0.0, 95.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "ArchiveDoor", "Pintu Ruang Arsip", Vector3(-1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, 92.0, door_mat, wood_mat)
	_spawn_hinged_door(parent, "BedroomDoor", "Pintu Kamar Tidur", Vector3(1.6, fy, 1.48), 1.24, 2.30, PI * 0.5, -92.0, door_mat, wood_mat)

	# 4) Jendela Berbingkai Kayu + Kaca Transparan 2 Sisi (dipasang tepat di tengah bukaan dinding)
	_spawn_framed_window(parent, "WinFrontL", Vector3(-2.9, fy + 1.75, 3.8), 1.48, 1.24, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinFrontR", Vector3(2.9, fy + 1.75, 3.8), 1.48, 1.24, 0.0, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinLeft1", Vector3(-4.4, fy + 1.75, 1.2), 1.58, 1.24, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinRight1", Vector3(4.4, fy + 1.75, 1.2), 1.58, 1.24, PI * 0.5, wood_mat, glass_mat)
	_spawn_framed_window(parent, "WinBackL", Vector3(-2.8, fy + 1.75, -5.2), 1.38, 1.14, 0.0, wood_mat, glass_mat)

	# 5) Beranda Depan (tiang & pagar menempel bersih tanpa irisan coplanar ke balok/kolom)
	for px: float in [-4.2, -1.6, 1.6, 4.2]:
		_spawn_box(parent, "PorchCol_%d" % int(px * 10), Vector3(px, fy + 1.545, 5.45), Vector3(0.22, 3.09, 0.22), wood_mat, true)
	_spawn_box(parent, "PorchRailL", Vector3(-2.9, fy + 0.92, 5.45), Vector3(2.36, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchRailR", Vector3(2.9, fy + 0.92, 5.45), Vector3(2.36, 0.12, 0.14), wood_mat, true)
	_spawn_box(parent, "PorchBeamFront", Vector3(0.0, fy + 3.22, 5.45), Vector3(8.8, 0.26, 0.26), aged_wood_mat, false)

	# 6) Plafon Kayu Interior + Balok Rangka Langit-Langit & List Plint Lantai + Atap Pelana Limasan
	_spawn_box(parent, "Ceiling", Vector3(0.0, fy + 3.36, 0.15), Vector3(9.1, 0.16, 11.1), aged_wood_mat, true)
	for bz: float in [-3.4, -1.6, 0.8, 3.2]:
		_spawn_box(parent, "CeilingBeam_%d" % int(bz * 10), Vector3(0.0, fy + 3.22, bz), Vector3(8.55, 0.14, 0.16), wood_mat, false)
	_spawn_box(parent, "BaseboardHallL", Vector3(-1.49, fy + 0.06, 2.65), Vector3(0.03, 0.12, 2.26), wood_mat, false)
	_spawn_box(parent, "BaseboardHallR", Vector3(1.49, fy + 0.06, 2.65), Vector3(0.03, 0.12, 2.26), wood_mat, false)
	_spawn_box(parent, "BaseboardBackL", Vector3(-1.49, fy + 0.06, -0.65), Vector3(0.03, 0.12, 1.66), wood_mat, false)
	_spawn_box(parent, "BaseboardBackR", Vector3(1.49, fy + 0.06, -0.65), Vector3(0.03, 0.12, 1.66), wood_mat, false)
	_build_pitched_roof(parent, Vector3(0.0, fy + 3.44, 0.15), 10.6, 12.2, 2.35, roof_mat, wood_mat)

	# === MATERIAL KHUSUS PERABOTAN & DAPUR (TEKSTUR GEMINI IMAGE + NORMAL MAP) ===
	var table_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/furniture_table_wood.png", Color(0.72, 0.68, 0.63), 0.68, 0.85)
	var chair_rattan_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/furniture_chair_wood.png", Color(0.74, 0.71, 0.66), 0.76, 1.55)
	var kitchen_tile_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/kitchen_counter_tile.png", Color(0.52, 0.51, 0.47), 0.62, 1.30)
	var kitchen_cab_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/kitchen_cabinet_wood.png", Color(0.68, 0.65, 0.60), 0.82, 0.90)

	# === PERABOTAN & DETAIL SETIAP RUANGAN (TATA LETAK RAPI, JALUR TENGAH 100% TERBUKA!) ===
	# 1) Meja & Kursi Jaga (dengan 4 kaki utuh + tekstur kayu jati & rotan Gemini)
	_spawn_box(parent, "DutyDeskTop", Vector3(-1.08, fy + 0.76, 2.55), Vector3(0.76, 0.07, 1.48), table_wood_mat, true)
	_spawn_box(parent, "DutyDeskApron", Vector3(-1.08, fy + 0.67, 2.55), Vector3(0.68, 0.11, 1.38), table_wood_mat, false)
	for lx: float in [-1.40, -0.76]:
		for lz: float in [1.88, 3.22]:
			_spawn_box(parent, "DutyLeg_%d_%d" % [int(lx * 100), int(lz * 100)], Vector3(lx, fy + 0.38, lz), Vector3(0.065, 0.76, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "DutyChair", Vector3(-0.52, fy, 2.55), -PI * 0.5, chair_rattan_mat, table_wood_mat)
	_spawn_contact_shadow(parent, "DutyDeskShadow", Vector3(-1.08, fy + 0.015, 2.55), Vector2(1.05, 1.75), 0.40)
	# Papan Informasi & Peta Patroli Pos Sektor IV 1996 (bingkai kayu jati 3D Blender + tekstur revisi cerita + hitbox presisi anti-nabrak pintu)
	if not _try_spawn_glb(parent, "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(1.485, fy + 1.75, 2.65), Vector3.ONE, -PI * 0.5):
		_spawn_box(parent, "HallNoticeBoardFrame", Vector3(1.48, fy + 1.75, 2.65), Vector3(0.04, 0.98, 1.32), aged_wood_mat, false)
	var notice_mat: StandardMaterial3D = StandardMaterial3D.new()
	notice_mat.roughness = 0.84
	if ResourceLoader.exists("res://assets/textures/pos_sektor4_notice_board.png"):
		notice_mat.albedo_texture = ResourceLoader.load("res://assets/textures/pos_sektor4_notice_board.png") as Texture2D
	else:
		notice_mat.albedo_color = Color(0.76, 0.66, 0.50)
	_spawn_textured_quad(parent, "HallNoticeBoardFace", Vector3(1.462, fy + 1.75, 2.65), Vector2(1.28, 0.94), -90.0, notice_mat)
	var notice_obj: Interactable = _spawn_invisible_interactable(
		parent, "HallNoticeBoardObj", "Periksa Papan Informasi Pos Sektor IV", "inspect_notice_board",
		Vector3(1.44, fy + 1.75, 2.65), Vector3(0.14, 0.96, 1.28), false, false
	)
	notice_obj.interact_radius = 1.68
	_spawn_forest_mushrooms(parent)

	# 2) Ruang Arsip: Meja Arsip, Kursi Berkaki 4, & Lemari Arsip Rapi Menempel Dinding Kiri (tanpa papan board & tanpa tembus tembok!)
	_spawn_box(parent, "ArchiveDeskTop", Vector3(-3.05, fy + 0.76, 3.05), Vector3(1.55, 0.07, 0.82), table_wood_mat, true)
	_spawn_box(parent, "ArchiveDeskApron", Vector3(-3.05, fy + 0.67, 3.05), Vector3(1.44, 0.11, 0.72), table_wood_mat, false)
	for ax: float in [-3.76, -2.34]:
		for az: float in [2.70, 3.40]:
			_spawn_box(parent, "ArchiveLeg_%d_%d" % [int(ax * 100), int(az * 100)], Vector3(ax, fy + 0.38, az), Vector3(0.065, 0.76, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "ArchiveChair", Vector3(-3.05, fy, 2.38), 0.0, chair_rattan_mat, table_wood_mat)
	# Lemari arsip: dimensi lokal 0.376m (X) x 2.05m (Y) x 1.10m (Z), muka buku di -X -> rot_y = PI menghadap +X ke dalam ruang arsip!
	# WallLeft inner face di x = -4.28; pusat di x = -4.04 -> sisi belakang di -4.228 (aman 5.2cm dari tembok, nol clipping!)
	_try_spawn_glb(parent, "res://assets/models/archive_bookshelf.glb", Vector3(-4.04, fy, -0.75), Vector3.ONE, PI)
	_spawn_contact_shadow(parent, "ArchiveDeskShadow", Vector3(-3.05, fy + 0.015, 3.05), Vector2(1.80, 1.10), 0.40)
	_spawn_contact_shadow(parent, "ArchiveShelfShadow", Vector3(-4.00, fy + 0.015, -0.75), Vector2(0.75, 1.35), 0.44)
	_spawn_invisible_collider(parent, "ArchiveBookshelfCollider", Vector3(-4.04, fy + 1.025, -0.75), Vector3(0.38, 2.05, 1.10))

	# 3) Kamar Tidur Kanan Penuh Detail (Tekstur Gemini: Kasur Kapuk, Selimut Kotak, Bantal & Guling, Lemari Jati, Nakas & Lampu Meja, Tikar Pandan)
	_build_detailed_bedroom(parent, fy, table_wood_mat, kitchen_cab_mat, house_lights)

	# 4) Dapur Belakang Penuh Detail (Keramik Meja, Kompor Gas 2 Tungku Gemini, Tabung Gas, Wastafel, Rak Dinding & Meja Makan)
	_build_detailed_kitchen(parent, fy, kitchen_tile_mat, kitchen_cab_mat, table_wood_mat, chair_rattan_mat)

	# Gubuk / Gudang Samping Kanan
	var shed_y: float = TerrainBuilder.height_at(6.2, -1.8, false)
	var shed_wall_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.62, 0.50, 0.38), 0.90, 0.55)
	var shed_roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/rusted_metal.png", Color(0.84, 0.78, 0.74), 0.82, 0.40)
	_spawn_box(parent, "ShedFloor", Vector3(6.2, shed_y + 0.10, -1.8), Vector3(2.8, 0.20, 3.0), concrete_mat, true)
	_spawn_box(parent, "ShedWallBack", Vector3(6.2, shed_y + 1.22, -3.22), Vector3(2.65, 2.15, 0.16), shed_wall_mat, true)
	_spawn_box(parent, "ShedWallRight", Vector3(7.48, shed_y + 1.22, -1.8), Vector3(0.16, 2.15, 2.85), shed_wall_mat, true)
	_spawn_box(parent, "ShedWallLeft", Vector3(4.92, shed_y + 1.22, -2.45), Vector3(0.16, 2.15, 1.55), shed_wall_mat, true)
	_spawn_box(parent, "ShedHeaderFront", Vector3(6.2, shed_y + 2.18, -0.38), Vector3(2.65, 0.24, 0.16), wood_mat, false)
	for sx: float in [4.95, 7.45]:
		for sz: float in [-3.20, -0.40]:
			_spawn_box(parent, "ShedPost_%d_%d" % [int(sx * 10), int(sz * 10)], Vector3(sx, shed_y + 1.24, sz), Vector3(0.18, 2.28, 0.18), wood_mat, true)
	# Naikkan & lebarkan ShedRoof agar dinding/tiang kanan tidak menembus celah atap saat miring -10 derajat
	var shed_roof: MeshInstance3D = _spawn_box(parent, "ShedRoof", Vector3(6.22, shed_y + 2.66, -1.8), Vector3(3.48, 0.14, 3.55), shed_roof_mat, false)
	shed_roof.rotation_degrees.z = -10.0

	# Lampu Gantung Enamel Pos Sektor IV (kabel plafon + kap besi vintage + kontras indoor hangat lebih atmosferik)
	house_lights.append(_spawn_pendant_lamp(parent, "PorchLight", Vector3(0.0, fy + 2.88, 4.75), fy + 3.28, Color(1.0, 0.70, 0.34), 2.35, 9.5))
	house_lights.append(_spawn_pendant_lamp(parent, "HallLight", Vector3(0.0, fy + 2.86, 0.6), fy + 3.28, Color(1.0, 0.82, 0.56), 1.18, 6.4))
	house_lights.append(_spawn_pendant_lamp(parent, "ArchiveLight", Vector3(-3.0, fy + 2.80, 1.0), fy + 3.28, Color(0.98, 0.74, 0.42), 0.92, 4.8))
	house_lights.append(_spawn_pendant_lamp(parent, "KitchenLight", Vector3(0.0, fy + 2.82, -3.4), fy + 3.28, Color(0.96, 0.82, 0.60), 0.90, 5.0))

	# === OBJEK INTERAKSI CERITA CHAPTER 1 ===
	_spawn_interactable(
		parent, "LogbookObj", "Periksa Buku Log Pak Darma", "read_logbook",
		Vector3(-3.05, fy + 0.90, 3.05), Vector3(0.55, 0.22, 0.42),
		Color(0.65, 0.48, 0.26), "res://assets/models/darma_logbook.glb", false, false
	)
	_spawn_interactable(
		parent, "RadioObj", "Gunakan Radio HT", "use_radio",
		Vector3(-1.08, fy + 0.96, 2.45), Vector3(0.42, 0.45, 0.32),
		Color(0.22, 0.26, 0.24), "res://assets/models/radio_ht.glb", false, false
	)
	var shed_floor_top_y: float = shed_y + 0.20
	var fuel_box_size: Vector3 = Vector3(0.42, 0.52, 0.24)
	var fuel_node: Interactable = _spawn_interactable(
		parent, "FuelObj", "Ambil Jeriken Bahan Bakar", "pickup_fuel",
		Vector3(6.2, shed_floor_top_y + fuel_box_size.y * 0.45, -1.8), fuel_box_size,
		Color(0.78, 0.18, 0.14), "res://assets/models/fuel_jerrycan.glb", false, false
	)
	result["fuel_obj"] = fuel_node
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and not QuestManager.ch1_secret_clue_kayu:
		_spawn_interactable(
			parent, "Ch1ClueKayuNoteObj", "Baca Catatan Terlipat Pak Darma", "ch1_clue_weapon_kayu",
			Vector3(7.05, shed_floor_top_y + 0.14, -2.75), Vector3(0.55, 0.28, 0.45),
			Color(0.84, 0.78, 0.62), "res://assets/models/darma_logbook.glb", false, false
		)
	var gen_y: float = TerrainBuilder.height_at(0.0, -7.8, false)
	var genset_node: Interactable = _spawn_interactable(
		parent, "GensetObj", "Nyalakan Genset Pos", "start_genset",
		Vector3(0.0, gen_y + 0.47, -7.8), Vector3(1.35, 1.05, 0.95),
		Color(0.55, 0.22, 0.16), "res://assets/models/genset.glb", false, false
	)
	genset_node.rotation_degrees.y = 180.0
	_spawn_contact_shadow(parent, "GensetContactShadow", Vector3(0.0, gen_y + 0.018, -7.8), Vector2(1.85, 1.45), 0.46)
	# Sedikit kusamkan cat merah genset agar menyatu dengan tanah & lumut Pos Sektor IV
	var g_stack: Array[Node] = [genset_node]
	while not g_stack.is_empty():
		var gn: Node = g_stack.pop_back()
		if gn is MeshInstance3D:
			var gmi: MeshInstance3D = gn as MeshInstance3D
			var gmesh: Mesh = gmi.mesh
			if gmesh != null:
				for si: int in range(gmesh.get_surface_count()):
					var smat: Material = gmi.get_active_material(si)
					if smat is StandardMaterial3D:
						var dup_m: StandardMaterial3D = smat.duplicate() as StandardMaterial3D
						dup_m.albedo_color = dup_m.albedo_color.lerp(Color(0.24, 0.21, 0.17), 0.26)
						dup_m.roughness = maxf(dup_m.roughness, 0.72)
						gmi.set_surface_override_material(si, dup_m)
		for gch: Node in gn.get_children():
			g_stack.append(gch)
	var sab_node: Node = genset_node.find_child("SabotageDetails", true, false)
	if sab_node is Node3D:
		(sab_node as Node3D).visible = QuestManager.is_genset_sabotaged()
	result["genset_obj"] = genset_node

	# Encounter awal Pak Hendra di depan Pos Polhut (menunggu Bima setelah turun dari bus)
	var hendra_ch1_pos: Vector3 = Vector3(1.55, TerrainBuilder.height_at(1.55, 7.6, false), 7.6)
	var ch1_hendra: Dictionary = _spawn_animated_npc(
		parent, "NPC_PakHendra_Ch1", "res://assets/models/npcs/npc_pak_hendra.glb",
		hendra_ch1_pos, -14.0, "idle",
		"Bicara dengan Pak Hendra (Briefing Pos)", "ch1_talk_hendra", 1.0, "pak_hendra_ch1"
	)
	var ch1_h_node: Node3D = ch1_hendra.get("node", null) as Node3D
	var ch1_h_int: Interactable = ch1_hendra.get("interact", null) as Interactable
	var show_h: bool = (GameManager.state != GameManager.GameState.MAIN_MENU and GameManager.current_day == 1 and not QuestManager.ch1_hendra_briefed)
	if ch1_h_node != null:
		ch1_h_node.visible = show_h
	if ch1_h_int != null:
		ch1_h_int.collision_layer = 4 if show_h else 0
	result["ch1_hendra"] = ch1_hendra

	# Kursi teras depan & 2 titik interaksi aktif "Beristirahat / Menunggu / Berjaga" (progres waktu realistis)
	_spawn_wooden_chair(parent, "PorchWaitChair", Vector3(-2.60, fy, 4.72), 0.25, chair_rattan_mat, table_wood_mat)
	_spawn_invisible_interactable(
		parent, "WaitPorchObj", "Berjaga / Menunggu di Kursi Teras", "wait_time",
		Vector3(-2.60, fy + 0.65, 4.72), Vector3(1.15, 1.10, 1.15), false, false
	)
	_spawn_invisible_interactable(
		parent, "WaitDeskObj", "Beristirahat / Menunggu di Meja Pos", "wait_time",
		Vector3(-0.52, fy + 0.72, 2.55), Vector3(1.05, 1.05, 1.05), false, false
	)
	var sup_y: float = TerrainBuilder.height_at(4.4, 47.4, false)
	_spawn_cardboard_parcel(
		parent, "RoadSupplyObj", "Ambil Kardus Paket Suplai (Logistik & Nota Kurir)", "pickup_road_supply",
		Vector3(4.4, sup_y, 47.4)
	)

	# Interaksi Ranjang Kamar Tidur (Tidur ganti hari) & Sobekan Kertas di atas Nakas Kamar (Hari 3)
	_spawn_invisible_interactable(
		parent, "BedSleepObj", "Tidur / Istirahat di Ranjang", "sleep_bed",
		Vector3(3.45, fy + 0.72, -0.25), Vector3(1.5, 0.9, 2.1), false, false
	)
	_spawn_invisible_interactable(
		parent, "TornPagesObj", "Geledah Nakas Kamar", "read_torn_pages",
		Vector3(3.66, fy + 0.80, 2.90), Vector3(1.05, 0.95, 1.05), false, false
	)

	# Blokade jalan aspal keluar di DUA SISI (Timur & Barat, beberapa kayu tumbang bertumpuk — aktif mulai Hari 6!)
	var day3_road_group: Node3D = Node3D.new()
	day3_road_group.name = "Day3RoadBlock"
	day3_road_group.visible = (GameManager.current_day >= 6)
	parent.add_child(day3_road_group)
	result["day3_road_group"] = day3_road_group
	var rb_sides: Array[Dictionary] = [
		{
			"prefix": "East", "base_x": 14.8, "inter_x": 13.4, "inter_name": "RoadBlockedObj",
			"logs": [
				[Vector3(14.8, 0.50, 52.0), Vector3(90.0, 12.0, 0.0), 0.44, 0.58, 8.6],
				[Vector3(16.1, 0.42, 50.8), Vector3(90.0, -16.0, 0.0), 0.34, 0.46, 7.6],
				[Vector3(15.5, 1.05, 52.6), Vector3(84.0, 22.0, 8.0), 0.30, 0.40, 7.2],
				[Vector3(17.2, 0.38, 53.5), Vector3(90.0, -28.0, 0.0), 0.28, 0.38, 6.4],
			]
		},
		{
			"prefix": "West", "base_x": -14.8, "inter_x": -13.4, "inter_name": "RoadBlockedWestObj",
			"logs": [
				[Vector3(-14.8, 0.50, 52.0), Vector3(90.0, -14.0, 0.0), 0.44, 0.58, 8.6],
				[Vector3(-16.2, 0.42, 53.1), Vector3(90.0, 18.0, 0.0), 0.34, 0.46, 7.6],
				[Vector3(-15.6, 1.06, 51.4), Vector3(84.0, -24.0, -8.0), 0.30, 0.40, 7.2],
				[Vector3(-17.3, 0.38, 50.4), Vector3(90.0, 26.0, 0.0), 0.28, 0.38, 6.4],
			]
		},
	]
	for rbs: Dictionary in rb_sides:
		var bx_s: float = float(rbs["base_x"])
		var by_s: float = TerrainBuilder.height_at(bx_s, 52.0, false)
		var l_arr: Array = rbs["logs"] as Array
		for li_r: int in range(l_arr.size()):
			var ld: Array = l_arr[li_r] as Array
			var lpos: Vector3 = ld[0] as Vector3
			var lrot: Vector3 = ld[1] as Vector3
			var lmi: MeshInstance3D = MeshInstance3D.new()
			lmi.name = "RoadBlock%sLog_%d" % [str(rbs["prefix"]), li_r]
			var lcyl: CylinderMesh = CylinderMesh.new()
			lcyl.top_radius = float(ld[2])
			lcyl.bottom_radius = float(ld[3])
			lcyl.height = float(ld[4])
			lcyl.radial_segments = 10
			lmi.mesh = lcyl
			lmi.position = Vector3(lpos.x, by_s + lpos.y, lpos.z)
			lmi.rotation_degrees = lrot
			lmi.material_override = forest_bark_mat
			day3_road_group.add_child(lmi)
		# Kolisi penghalang padat agar kendaraan/pemain tidak bisa melewati blokade kayu di sisi timur maupun barat
		var wall_sb: StaticBody3D = StaticBody3D.new()
		wall_sb.name = "RoadBlock%sCol" % str(rbs["prefix"])
		wall_sb.position = Vector3(bx_s, by_s + 1.25, 52.0)
		wall_sb.collision_layer = 1 if GameManager.current_day >= 6 else 0
		var wall_cs: CollisionShape3D = CollisionShape3D.new()
		var wall_sh: BoxShape3D = BoxShape3D.new()
		wall_sh.size = Vector3(2.8, 2.5, 8.8)
		wall_cs.shape = wall_sh
		wall_sb.add_child(wall_cs)
		day3_road_group.add_child(wall_sb)
		var rb_inter: Interactable = _spawn_invisible_interactable(
			day3_road_group, str(rbs["inter_name"]), "Cek Akses Jalan Keluar & Sinyal HP", "check_road_blocked",
			Vector3(float(rbs["inter_x"]), by_s + 1.0, 52.0), Vector3(2.8, 2.2, 7.2), false, false
		)
		rb_inter.visible = (GameManager.current_day >= 6)
		rb_inter.collision_layer = 4 if GameManager.current_day >= 6 else 0

	# e1b) Hari 6: Jalur Setapak Pintas Hutan di sebelah kiri belakang Pos Sektor IV (x = -3..-46, z ~ -44..-54), tanda kecil saja!
	var d6_sc_group: Node3D = Node3D.new()
	d6_sc_group.name = "Day6ForestShortcutGroup"
	d6_sc_group.visible = (GameManager.current_day >= 6)
	parent.add_child(d6_sc_group)
	var sc_wood_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/house_wood_beam.png",
		"res://assets/textures/house_wood_beam_normal.png",
		Color(0.86, 0.80, 0.72), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)
	var sc_start_z: float = TerrainBuilder.ch1_shortcut_z(-3.6)
	var sc_start_y: float = TerrainBuilder.height_at(-3.6, sc_start_z, false)
	_spawn_box(d6_sc_group, "ShortcutSmallPost", Vector3(-3.6, sc_start_y + 0.46, sc_start_z + 1.15), Vector3(0.08, 0.94, 0.08), sc_wood_mat, true)
	_spawn_box(d6_sc_group, "ShortcutSmallSign", Vector3(-3.55, sc_start_y + 0.80, sc_start_z + 1.15), Vector3(0.04, 0.24, 0.52), sc_wood_mat, false)
	var sc_lbl: Label3D = Label3D.new()
	sc_lbl.name = "ShortcutSmallLabel"
	sc_lbl.text = "Pintas\nKalirejo"
	sc_lbl.font_size = 16
	sc_lbl.pixel_size = 0.0032
	sc_lbl.modulate = Color(0.86, 0.83, 0.74)
	sc_lbl.outline_size = 4
	sc_lbl.outline_modulate = Color(0.08, 0.08, 0.08)
	sc_lbl.position = Vector3(-3.52, sc_start_y + 0.80, sc_start_z + 1.15)
	sc_lbl.rotation_degrees.y = 90.0
	d6_sc_group.add_child(sc_lbl)
	for sci: int in range(6):
		var scx: float = lerpf(-9.5, -41.0, float(sci) / 5.0)
		var scz: float = TerrainBuilder.ch1_shortcut_z(scx) + (1.25 if (sci % 2 == 0) else -1.25)
		var scy: float = TerrainBuilder.height_at(scx, scz, false)
		_spawn_box(d6_sc_group, "ShortcutStake_%d" % sci, Vector3(scx, scy + 0.28, scz), Vector3(0.07, 0.58, 0.07), sc_wood_mat, false)
	var sc_end_z: float = TerrainBuilder.ch1_shortcut_z(-46.0)
	var sc_end_y: float = TerrainBuilder.height_at(-46.0, sc_end_z, false)
	# Selaraskan gerbang kayu 2 tiang (1.85m) + papan kayu dengan gerbang utara map Jalur Setapak Kalirejo
	_spawn_box(d6_sc_group, "ShortcutEndPostL", Vector3(-46.0, sc_end_y + 0.90, sc_end_z - 1.55), Vector3(0.14, 1.85, 0.14), sc_wood_mat, true)
	_spawn_box(d6_sc_group, "ShortcutEndPostR", Vector3(-46.0, sc_end_y + 0.90, sc_end_z + 1.55), Vector3(0.14, 1.85, 0.14), sc_wood_mat, true)
	_spawn_box(d6_sc_group, "ShortcutEndSignBoard", Vector3(-45.88, sc_end_y + 1.48, sc_end_z + 1.55), Vector3(0.06, 0.34, 0.84), sc_wood_mat, false)
	var sc_end_lbl: Label3D = Label3D.new()
	sc_end_lbl.name = "ShortcutEndSignLabel"
	sc_end_lbl.text = "Jalur Setapak\nDesa Kalirejo"
	sc_end_lbl.font_size = 18
	sc_end_lbl.pixel_size = 0.0034
	sc_end_lbl.modulate = Color(0.92, 0.88, 0.76)
	sc_end_lbl.outline_size = 4
	sc_end_lbl.outline_modulate = Color(0.08, 0.08, 0.08)
	sc_end_lbl.position = Vector3(-45.82, sc_end_y + 1.48, sc_end_z + 1.55)
	sc_end_lbl.rotation_degrees.y = 90.0
	d6_sc_group.add_child(sc_end_lbl)
	var sc_inter: Interactable = _spawn_invisible_interactable(
		d6_sc_group, "Day6ShortcutToKalirejoObj", "Terobos Jalan Setapak Tembus Sawah Kalirejo", "day6_walk_to_kalirejo",
		Vector3(-46.0, sc_end_y + 1.1, sc_end_z), Vector3(2.8, 2.4, 3.4), false, false
	)
	sc_inter.visible = (GameManager.current_day >= 6)
	sc_inter.collision_layer = 4 if GameManager.current_day >= 6 else 0

	# e2) Aktivitas Harian Pos Sektor IV (Hari 1 - Hari 3):
	# 1. Ransel Polhut di kamar tidur (model Blender bima_backpack.glb; tersembunyi di awal hingga ditaruh di Hari 1)
	var bag_vis: Node3D = Node3D.new()
	bag_vis.name = "BimaBackpackVisual"
	bag_vis.visible = (GameManager.current_day >= 2 or QuestManager.ch1_day1_unpacked)
	parent.add_child(bag_vis)
	var loaded_bag: bool = _try_spawn_glb(bag_vis, "res://assets/models/bima_backpack.glb", Vector3(2.35, fy + 0.01, -0.95), Vector3.ONE, 162.0)
	if loaded_bag:
		_apply_backpack_texture(bag_vis, "res://assets/textures/bima_backpack.png")
	if not loaded_bag:
		var pack_mat: StandardMaterial3D = StandardMaterial3D.new()
		pack_mat.albedo_color = Color(0.20, 0.27, 0.18)
		pack_mat.roughness = 0.88
		_spawn_box(bag_vis, "PolhutBackpackBody", Vector3(2.35, fy + 0.26, -0.95), Vector3(0.35, 0.46, 0.20), pack_mat, false)
	_spawn_invisible_interactable(
		parent, "UnpackBackpackObj", "Taruh Ransel & Cek Perlengkapan di Kamar", "day1_unpack",
		Vector3(2.35, fy + 0.40, -0.95), Vector3(0.95, 0.95, 0.95), true, false
	)

	# 2. Dapur: Masak air & seduh kopi di kompor gas + Kemas logistik darurat Hari 3
	_spawn_invisible_interactable(
		parent, "KitchenCoffeeObj", "Masak Air & Seduh Kopi Hangat", "brew_coffee",
		Vector3(-2.55, fy + 1.05, -4.56), Vector3(1.05, 0.90, 0.90), false, false
	)
	var ration_mat: StandardMaterial3D = StandardMaterial3D.new()
	ration_mat.albedo_color = Color(0.58, 0.44, 0.24)
	ration_mat.roughness = 0.85
	_spawn_box(parent, "EmergencyRationBox", Vector3(3.52, fy + 1.01, -4.55), Vector3(0.36, 0.22, 0.28), ration_mat, false)
	_spawn_invisible_interactable(
		parent, "KitchenEmergencyObj", "Kemas Logistik Darurat (Baterai & Air)", "pack_emergency_supplies",
		Vector3(3.52, fy + 1.04, -4.55), Vector3(1.05, 0.90, 0.90), true, false
	)
	# 2b. Kapak Dinas tergantung di dinding bata dapur kanan pintu belakang (x=1.18, bebas dari daun pintu & wastafel)
	var kitchen_axe_vis: Node3D = Node3D.new()
	kitchen_axe_vis.name = "KitchenAxeVisual"
	kitchen_axe_vis.visible = (not QuestManager.ch1_axe_collected and GameManager.current_day == 1)
	parent.add_child(kitchen_axe_vis)
	var peg_mat: StandardMaterial3D = StandardMaterial3D.new()
	peg_mat.albedo_color = Color(0.22, 0.23, 0.25)
	peg_mat.metallic = 0.72
	peg_mat.roughness = 0.42
	_spawn_box(kitchen_axe_vis, "KitchenAxePegL", Vector3(1.12, fy + 1.56, -5.05), Vector3(0.03, 0.03, 0.10), peg_mat, false)
	_spawn_box(kitchen_axe_vis, "KitchenAxePegR", Vector3(1.24, fy + 1.56, -5.05), Vector3(0.03, 0.03, 0.10), peg_mat, false)
	if ResourceLoader.exists("res://assets/models/equipment/axe.glb"):
		var axe_packed: PackedScene = ResourceLoader.load("res://assets/models/equipment/axe.glb") as PackedScene
		if axe_packed != null:
			var axe_inst: Node3D = axe_packed.instantiate() as Node3D
			if axe_inst != null:
				axe_inst.name = "KitchenAxeMesh"
				axe_inst.position = Vector3(1.18, fy + 1.48, -5.01)
				axe_inst.rotation_degrees = Vector3(0.0, 0.0, -82.0)
				axe_inst.scale = Vector3(0.95, 0.95, 0.95)
				kitchen_axe_vis.add_child(axe_inst)
	_spawn_invisible_interactable(
		parent, "KitchenAxeObj", "Ambil Kapak Dinas (Dapur)", "pickup_kitchen_axe",
		Vector3(1.18, fy + 1.48, -4.88), Vector3(1.00, 1.00, 0.95), true, false
	)

	# 3. Pintu Depan Pos (Kunci malam Hari 1 & cek jejak lumpur pagi Hari 2)
	_spawn_invisible_interactable(
		parent, "FrontDoorLockObj", "Periksa / Kunci Pintu Depan Pos", "front_door_check",
		Vector3(0.0, fy + 1.15, 3.80), Vector3(1.55, 1.85, 1.10), false, false
	)
	var mud_mat: StandardMaterial3D = StandardMaterial3D.new()
	mud_mat.albedo_color = Color(0.14, 0.10, 0.07)
	mud_mat.roughness = 0.96
	var mud_steps: Array[Vector3] = [
		Vector3(-0.18, fy + 0.022, 4.65),
		Vector3(0.16, fy + 0.022, 4.95),
		Vector3(-0.12, fy + 0.022, 5.25),
		Vector3(0.14, fy + 0.022, 3.85),
	]
	var day2_mud_group: Node3D = Node3D.new()
	day2_mud_group.name = "Day2MudPrints"
	day2_mud_group.visible = (GameManager.current_day >= 2)
	parent.add_child(day2_mud_group)
	result["day2_mud_group"] = day2_mud_group
	for m_i: int in range(mud_steps.size()):
		_spawn_box(day2_mud_group, "PorchMudPrint_%d" % m_i, mud_steps[m_i], Vector3(0.16, 0.012, 0.30), mud_mat, false)

	# 4. Antena & Kotak Kabel Radio di luar sisi kanan pos (Hari 2)
	var ant_y: float = TerrainBuilder.height_at(4.85, 2.2, false)
	var metal_ant_mat: StandardMaterial3D = StandardMaterial3D.new()
	metal_ant_mat.albedo_color = Color(0.46, 0.49, 0.52)
	metal_ant_mat.metallic = 0.72
	metal_ant_mat.roughness = 0.38
	var ant_pole: MeshInstance3D = MeshInstance3D.new()
	ant_pole.name = "RadioAntennaMast"
	var ant_cyl: CylinderMesh = CylinderMesh.new()
	ant_cyl.top_radius = 0.032
	ant_cyl.bottom_radius = 0.048
	ant_cyl.height = 5.6
	ant_cyl.radial_segments = 8
	ant_pole.mesh = ant_cyl
	ant_pole.position = Vector3(4.85, ant_y + 2.8, 2.2)
	ant_pole.material_override = metal_ant_mat
	parent.add_child(ant_pole)
	for cross_i: int in range(3):
		_spawn_box(
			parent, "RadioAntennaCross_%d" % cross_i,
			Vector3(4.85, ant_y + 4.45 + float(cross_i) * 0.42, 2.2),
			Vector3(1.15 - float(cross_i) * 0.22, 0.032, 0.032),
			metal_ant_mat, false
		)
	_spawn_box(parent, "RadioAntennaJunctionBox", Vector3(4.78, ant_y + 1.35, 2.2), Vector3(0.26, 0.34, 0.22), metal_ant_mat, true)
	_spawn_local_light(parent, "AntennaLedLight", Vector3(4.95, ant_y + 1.42, 2.2), Color(0.95, 0.22, 0.14), 0.7, 3.2)
	_spawn_invisible_interactable(
		parent, "RadioAntennaObj", "Periksa Antena & Kabel Radio Luar", "check_antenna",
		Vector3(4.85, ant_y + 1.30, 2.2), Vector3(1.25, 2.2, 1.25), false, false
	)

	# 5. Kayu Tumbang Halaman Pos (6 batang tersedia, quest butuh 5 — anti-stuck!)
	var yard_logs: Array[Vector2] = [
		Vector2(-3.8, 12.5),
		Vector2(4.6, 16.0),
		Vector2(-6.5, -1.5),
		Vector2(6.8, 7.2),
		Vector2(-4.4, -10.5),
		Vector2(3.8, -11.5),
	]
	var yard_angles: Array[float] = [24.0, -32.0, 68.0, -48.0, 15.0, -26.0]
	for yl_i: int in range(yard_logs.size()):
		var lp: Vector2 = yard_logs[yl_i]
		var ly: float = TerrainBuilder.height_at(lp.x, lp.y, false)
		_spawn_fallen_chop_log(
			parent, "YardLog_%d" % yl_i,
			"Potong Kayu Tumbang Halaman #%d (Kapak)" % (yl_i + 1),
			"clear_yard_log_%d" % yl_i,
			Vector3(lp.x, ly, lp.y), yard_angles[yl_i], forest_bark_mat
		)

	# 6. Kayu Tumbang Jalur Patroli Patok (5 batang tersedia, quest butuh 4 — anti-stuck!)
	var patrol_logs: Array[Vector2] = [
		Vector2(-15.5, 19.5),
		Vector2(16.5, 8.5),
		Vector2(-18.0, -24.0),
		Vector2(14.0, -14.5),
		Vector2(-12.5, 4.5),
	]
	var patrol_angles: Array[float] = [-18.0, 42.0, 56.0, -28.0, 31.0]
	var day2_plog_group: Node3D = Node3D.new()
	day2_plog_group.name = "Day2PatrolLogs"
	day2_plog_group.visible = (GameManager.current_day >= 2)
	parent.add_child(day2_plog_group)
	result["day2_plog_group"] = day2_plog_group
	for pl_i: int in range(patrol_logs.size()):
		var pp: Vector2 = patrol_logs[pl_i]
		var ply: float = TerrainBuilder.height_at(pp.x, pp.y, false)
		var pl_node: Interactable = _spawn_fallen_chop_log(
			day2_plog_group, "PatrolLog_%d" % pl_i,
			"Potong Kayu Tumbang Jalur Patroli #%d (Kapak)" % (pl_i + 1),
			"clear_patrol_log_%d" % pl_i,
			Vector3(pp.x, ply, pp.y), patrol_angles[pl_i], forest_bark_mat
		)
		pl_node.collision_layer = 4 if GameManager.current_day >= 2 else 0

	# 6b. Kayu Tumbang Susulan Hari 3 & Hari 4 (6 batang tersedia: 3 Hari 3 & 3 Hari 4, quest butuh 2 tiap hari — anti-stuck!)
	var extra_logs: Array[Vector2] = [
		Vector2(-5.2, 22.0),
		Vector2(5.8, 25.5),
		Vector2(-2.2, 27.0),
		Vector2(-9.5, -18.0),
		Vector2(9.2, -21.0),
		Vector2(0.5, -24.5),
	]
	var extra_angles: Array[float] = [34.0, -40.0, 12.0, 22.0, -52.0, -16.0]
	var extra_log_group: Node3D = Node3D.new()
	extra_log_group.name = "Ch1ExtraStormLogs"
	extra_log_group.visible = (GameManager.current_day >= 3)
	parent.add_child(extra_log_group)
	result["ch1_extra_log_group"] = extra_log_group
	for el_i: int in range(extra_logs.size()):
		var ep: Vector2 = extra_logs[el_i]
		var ely: float = TerrainBuilder.height_at(ep.x, ep.y, false)
		var el_node: Interactable = _spawn_fallen_chop_log(
			extra_log_group, "ExtraLog_%d" % el_i,
			"Potong Kayu Tumbang Susulan #%d (Kapak)" % (el_i + 1),
			"clear_extra_log_%d" % el_i,
			Vector3(ep.x, ely, ep.y), extra_angles[el_i], forest_bark_mat
		)
		el_node.collision_layer = 4 if GameManager.current_day >= 3 else 0

	# 6c. Titik Looting Hutan Chapter 1 (Hari 3 & Hari 5): Buah Berry, Madu Liar, & Getah Pinus (Resin Senter)
	var forage_group: Node3D = Node3D.new()
	forage_group.name = "Ch1ForageGroup"
	forage_group.visible = (GameManager.current_day >= 3)
	parent.add_child(forage_group)
	result["ch1_forage_group"] = forage_group
	var berry_mat: StandardMaterial3D = StandardMaterial3D.new()
	berry_mat.albedo_color = Color(0.84, 0.14, 0.24)
	var honey_mat: StandardMaterial3D = StandardMaterial3D.new()
	honey_mat.albedo_color = Color(0.95, 0.68, 0.12)
	honey_mat.roughness = 0.25
	var resin_mat: StandardMaterial3D = StandardMaterial3D.new()
	resin_mat.albedo_color = Color(0.96, 0.52, 0.08)
	resin_mat.roughness = 0.22
	var forage_specs: Array[Dictionary] = [
		{"id": "ch1_loot_berry_0", "label": "Ambil Buah Berry Hutan (Makanan)", "pos": Vector2(-11.5, 11.0), "kind": "berry"},
		{"id": "ch1_loot_berry_1", "label": "Ambil Buah Berry Hutan (Makanan)", "pos": Vector2(12.0, 15.5), "kind": "berry"},
		{"id": "ch1_loot_honey_0", "label": "Ambil Sarang Madu Liar (Stamina & Makan)", "pos": Vector2(-14.0, -7.5), "kind": "honey"},
		{"id": "ch1_loot_honey_1", "label": "Ambil Sarang Madu Liar (Stamina & Makan)", "pos": Vector2(13.5, -6.0), "kind": "honey"},
		{"id": "ch1_loot_resin_0", "label": "Ambil Getah Pinus / Resin (Charge Senter)", "pos": Vector2(-11.0, -24.5), "kind": "resin"},
		{"id": "ch1_loot_resin_1", "label": "Ambil Getah Pinus / Resin (Charge Senter)", "pos": Vector2(11.5, -26.5), "kind": "resin"},
	]
	for f_i: int in range(forage_specs.size()):
		var fs: Dictionary = forage_specs[f_i]
		var fp: Vector2 = fs["pos"] as Vector2
		var fy_l: float = TerrainBuilder.height_at(fp.x, fp.y, false)
		var kind: String = str(fs["kind"])
		var f_it: Interactable = Interactable.new()
		f_it.name = "Ch1Forage_%d" % f_i
		f_it.prompt_label = str(fs["label"])
		f_it.action_id = str(fs["id"])
		f_it.one_shot = true
		f_it.position = Vector3(fp.x, fy_l, fp.y)
		f_it.collision_layer = 4 if GameManager.current_day >= 3 else 0
		forage_group.add_child(f_it)
		var f_col: CollisionShape3D = CollisionShape3D.new()
		var f_box: BoxShape3D = BoxShape3D.new()
		f_box.size = Vector3(1.25, 1.35, 1.25)
		f_col.shape = f_box
		f_col.position = Vector3(0.0, 0.65, 0.0)
		f_it.add_child(f_col)
		# Visual tunggul kayu + model 3D .glb bertekstur PBR organik (bukan bola polos)
		_spawn_box(f_it, "ForageBase", Vector3(0.0, 0.24, 0.0), Vector3(0.46, 0.48, 0.46), forest_bark_mat, false)
		var glb_path: String = "res://assets/models/items/item_berry_cluster.glb" if kind == "berry" else ("res://assets/models/items/item_honeycomb.glb" if kind == "honey" else "res://assets/models/items/item_pine_resin.glb")
		var spawned_glb: bool = false
		if ResourceLoader.exists(glb_path):
			var packed_item: PackedScene = ResourceLoader.load(glb_path) as PackedScene
			if packed_item != null:
				var item_node: Node3D = packed_item.instantiate() as Node3D
				if item_node != null:
					item_node.name = "ForageItemGLB"
					item_node.position = Vector3(0.0, 0.48, 0.0)
					item_node.scale = Vector3.ONE * 1.45
					f_it.add_child(item_node)
					spawned_glb = true
		if not spawned_glb:
			var item_mi: MeshInstance3D = MeshInstance3D.new()
			var item_sp: SphereMesh = SphereMesh.new()
			item_sp.radius = 0.20 if kind != "berry" else 0.15
			item_sp.height = 0.40 if kind != "berry" else 0.30
			item_mi.mesh = item_sp
			item_mi.position = Vector3(0.0, 0.68, 0.0)
			item_mi.material_override = berry_mat if kind == "berry" else (honey_mat if kind == "honey" else resin_mat)
			f_it.add_child(item_mi)

	# f) 3 Patok Batas Hutan Sektor IV (tersebar lebih luas sesuai map World 1 masif)
	var patok_coords: Array[Vector2] = [
		Vector2(-26.0, 26.0),
		Vector2(28.0, 12.0),
		Vector2(-24.0, -40.0),
	]
	var patok_body_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.62, 0.60, 0.54), 0.96, 0.85)
	var patok_red_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.46, 0.14, 0.11), 0.94, 0.85)
	var patok_base_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.64, 0.68, 0.62), 0.96, 0.65)
	var patok_claw_groups: Array[Node3D] = []
	for idx: int in range(patok_coords.size()):
		var pt: Vector2 = patok_coords[idx]
		var py: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		var claw_grp: Node3D = _spawn_detailed_patok(parent, idx, Vector3(pt.x, py, pt.y), patok_base_mat, patok_body_mat, patok_red_mat, aged_wood_mat)
		_spawn_contact_shadow(parent, "PatokContactShadow_%d" % idx, Vector3(pt.x, py + 0.018, pt.y), Vector2(1.15, 1.15), 0.40)
		if claw_grp != null:
			patok_claw_groups.append(claw_grp)
	result["patok_claw_groups"] = patok_claw_groups

	# g) Gerbang Hutan Larangan di Utara (z = -78) dengan PALANG MELINTANG KAYU bertekstur Gemini!
	var gate_y: float = TerrainBuilder.height_at(0.0, -78.0, false)
	_build_forbidden_gate(parent, Vector3(0.0, gate_y, -78.0), gate_wood_mat, roof_mat, concrete_mat, true)
	var north_gate_label: String = "Masuk Hutan Larangan (Patroli Polhut)" if GameManager.is_peaceful_daytime() else "Masuk Hutan Larangan"
	_spawn_invisible_interactable(
		parent, "ForbiddenGate", north_gate_label, "enter_chapter_2",
		Vector3(0.0, gate_y + 1.4, -77.1), Vector3(4.6, 2.8, 1.2), false, false
	)
	_spawn_local_light(parent, "GateLantern", Vector3(0.0, gate_y + 3.85, -77.3), Color(0.96, 0.34, 0.14), 2.5, 14.0)

	_build_bus_stop_shelter(parent)

	# Interaksi Halte Sektor IV KM 14 (Naik Bus Hari 4 & 5, Catatan Jaka Hari 6, Cek Kabut Hari 7)
	var halte_y: float = TerrainBuilder.height_at(-2.2, 58.0, false)
	_spawn_invisible_interactable(
		parent, "BusToDesaObj", "Tunggu Bus Antar-Desa (Ke Desa Kalirejo)", "ch1_bus_to_desa",
		Vector3(-2.2, halte_y + 1.15, 57.6), Vector3(4.2, 2.2, 2.6), false, false
	)
	_spawn_invisible_interactable(
		parent, "BusToOfficeObj", "Tunggu Bus Antar-Desa (Ke Kantor Dinas Kehutanan)", "ch1_bus_to_office",
		Vector3(-2.2, halte_y + 1.15, 57.6), Vector3(4.2, 2.2, 2.6), false, false
	)
	_spawn_invisible_interactable(
		parent, "Day6HalteNoteObj", "Periksa Tas & Catatan Jaka di Bangku Halte", "day6_check_halte_note",
		Vector3(-2.2, halte_y + 0.95, 58.9), Vector3(3.4, 1.8, 1.8), false, false
	)
	_spawn_invisible_interactable(
		parent, "Day7HalteFogObj", "Periksa Halte Sektor IV yang Berkabut", "day7_check_halte_fog",
		Vector3(-2.2, halte_y + 1.15, 57.6), Vector3(4.2, 2.2, 2.6), false, false
	)
	# Cek Gembok & Cakaran Gerbang Utara di Hari 7 siang
	_spawn_invisible_interactable(
		parent, "Day7NorthGateCheckObj", "Periksa Gembok & Cakaran Gerbang Utara", "day7_check_north_gate",
		Vector3(0.0, gate_y + 1.4, -76.2), Vector3(4.8, 2.8, 1.8), false, false
	)

	# h) Detailing Naratif & Progresif Bab 1 (Jejak Pak Darma, Eskalasi Hari 3-7, & Jalur Patroli)
	_build_ch1_narrative_detailing(
		parent, base_y, fy, gate_y, halte_y, patok_coords,
		wood_mat, aged_wood_mat, table_wood_mat, concrete_mat
	)
	# i) Optimasi culling klaster Bab 1 (Halte, Gerbang Hutan Larangan, & prop outdoor tanpa menyentuh interior Pos)
	for ch1_n: Node in parent.get_children():
		var nm1: String = String(ch1_n.name)
		if nm1 == "HalteDesaBusStop":
			ChapterHelpers.apply_prop_cull(ch1_n, 56.0, 1.35, 26.0)
		elif nm1.contains("ForbiddenGate") or nm1.contains("NorthGate"):
			ChapterHelpers.apply_prop_cull(ch1_n, 64.0, 1.35, 28.0)
		elif nm1.begins_with("Patok") or nm1.begins_with("ForestMushroom") or nm1.begins_with("Ch1Outdoor"):
			ChapterHelpers.apply_prop_cull(ch1_n, 48.0, 1.25, 24.0)
	return result


static func _build_forbidden_gate(
	parent: Node3D,
	center: Vector3,
	gate_wood_mat: Material,
	roof_mat: Material,
	stone_mat: Material,
	with_crossbars: bool
) -> void:
	# Overhaul Gerbang Hutan Larangan (Sektor IV) dengan tekstur PBR Gemini (batu vulkanik berlumut, kayu jati tua, papan Hutan Larangan)
	var volcanic_stone_mat: Material = stone_mat
	if ResourceLoader.exists("res://assets/textures/gate_volcanic_stone.jpg"):
		volcanic_stone_mat = _triplanar_mat("res://assets/textures/gate_volcanic_stone.jpg", Color(0.84, 0.90, 0.86), 0.86, 0.65)
	var teak_mat: Material = gate_wood_mat
	if ResourceLoader.exists("res://assets/textures/gate_aged_teak.jpg"):
		teak_mat = _triplanar_mat("res://assets/textures/gate_aged_teak.jpg", Color(0.88, 0.72, 0.56), 0.76, 0.70)
	var crossbar_mat: Material = teak_mat
	if ResourceLoader.exists("res://assets/textures/gate_aged_teak.jpg"):
		crossbar_mat = _triplanar_mat("res://assets/textures/gate_aged_teak.jpg", Color(0.74, 0.54, 0.36), 0.72, 0.85)

	var iron_mat: StandardMaterial3D = StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.08, 0.085, 0.092)
	iron_mat.roughness = 0.42
	iron_mat.metallic = 0.74

	var sign_mat: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/gate_hutan_larangan_sign.jpg"):
		sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/gate_hutan_larangan_sign.jpg") as Texture2D
		sign_mat.albedo_color = Color(0.96, 0.94, 0.90)
	else:
		sign_mat.albedo_color = Color(0.18, 0.14, 0.10)
	sign_mat.roughness = 0.76

	# 1. Pilar batu vulkanik berlumut bertingkat + tembok sayap rendah yang menyatu dengan tanah hutan
	for side: float in [-1.0, 1.0]:
		var s_tag: String = "L" if side < 0.0 else "R"
		var px: float = side * 3.05
		# Umpak bertingkat
		_spawn_box(parent, "GateStonePlinthA_%s" % s_tag, center + Vector3(px, 0.34, 0.0), Vector3(1.52, 0.68, 1.52), volcanic_stone_mat, true)
		_spawn_box(parent, "GateStonePlinthB_%s" % s_tag, center + Vector3(px, 0.80, 0.0), Vector3(1.26, 0.28, 1.26), volcanic_stone_mat, true)
		# Badan pilar batu andesit
		_spawn_box(parent, "GateStonePier_%s" % s_tag, center + Vector3(px, 1.98, 0.0), Vector3(1.02, 2.12, 1.02), volcanic_stone_mat, true)
		# Mahkota pilar batu (corbel)
		_spawn_box(parent, "GateStoneCap_%s" % s_tag, center + Vector3(px, 3.16, 0.0), Vector3(1.28, 0.26, 1.28), volcanic_stone_mat, true)
		# Tembok sayap batu rendah mengapit gerbang ke arah hutan
		_spawn_box(parent, "GateWingWall_%s" % s_tag, center + Vector3(px + side * 2.15, 0.68, 0.18), Vector3(3.30, 1.36, 0.64), volcanic_stone_mat, true)
		_spawn_box(parent, "GateWingCap_%s" % s_tag, center + Vector3(px + side * 2.15, 1.42, 0.18), Vector3(3.44, 0.16, 0.78), volcanic_stone_mat, false)
		# Tiang kayu jati utama berdiri di atas pilar batu hingga atap
		_spawn_box(parent, "GatePillar_%s" % s_tag, center + Vector3(px, 4.18, 0.0), Vector3(0.44, 2.02, 0.44), teak_mat, true)
		# Pelat besi pengikat pangkal tiang kayu
		_spawn_box(parent, "GateIronCollar_%s" % s_tag, center + Vector3(px, 3.36, 0.0), Vector3(0.50, 0.16, 0.50), iron_mat, false)

	# 2. Balok lintang ganda kayu jati tua + siku penyangga diagonal berat
	_spawn_box(parent, "GateTopBeam", center + Vector3(0.0, 5.06, 0.0), Vector3(7.65, 0.44, 0.56), teak_mat, true)
	_spawn_box(parent, "GateSubBeam", center + Vector3(0.0, 4.38, 0.0), Vector3(6.20, 0.28, 0.38), teak_mat, false)
	var brace_l: MeshInstance3D = _spawn_box(parent, "GateBraceL", center + Vector3(-2.32, 4.02, 0.0), Vector3(1.38, 0.24, 0.28), teak_mat, false)
	brace_l.rotation_degrees.z = 44.0
	var brace_r: MeshInstance3D = _spawn_box(parent, "GateBraceR", center + Vector3(2.32, 4.02, 0.0), Vector3(1.38, 0.24, 0.28), teak_mat, false)
	brace_r.rotation_degrees.z = -44.0

	# 3. Atap kanopi kayu limasan bertingkat dramatis dengan kaso overhanging
	var cap_f: MeshInstance3D = _spawn_box(parent, "GateCanopyF", center + Vector3(0.0, 5.62, 0.74), Vector3(8.55, 0.16, 1.92), roof_mat, false)
	cap_f.rotation_degrees.x = 24.0
	var cap_b: MeshInstance3D = _spawn_box(parent, "GateCanopyB", center + Vector3(0.0, 5.62, -0.74), Vector3(8.55, 0.16, 1.92), roof_mat, false)
	cap_b.rotation_degrees.x = -24.0
	_spawn_box(parent, "GateRidge", center + Vector3(0.0, 6.02, 0.0), Vector3(8.75, 0.24, 0.30), teak_mat, false)
	# Ujung bubungan khas gerbang hutan Jawa
	_spawn_box(parent, "GateFinialL", center + Vector3(-4.28, 6.18, 0.0), Vector3(0.24, 0.32, 0.34), teak_mat, false)
	_spawn_box(parent, "GateFinialR", center + Vector3(4.28, 6.18, 0.0), Vector3(0.24, 0.32, 0.34), teak_mat, false)

	# 4. Papan kayu besar bertekstur Gemini: "HUTAN LARANGAN — SEKTOR IV"
	_spawn_box(parent, "GateSignBack", center + Vector3(0.0, 3.82, 0.22), Vector3(2.96, 1.18, 0.12), teak_mat, false)
	var sign_face: MeshInstance3D = MeshInstance3D.new()
	sign_face.name = "GateSignPlaqueFace"
	var sign_quad: QuadMesh = QuadMesh.new()
	sign_quad.size = Vector2(2.86, 1.10)
	sign_face.mesh = sign_quad
	sign_face.material_override = sign_mat
	sign_face.position = center + Vector3(0.0, 3.82, 0.29)
	parent.add_child(sign_face)

	# 5. Lentera minyak gantung di pilar kiri (berayun & menyala hangat saat malam/hujan)
	_spawn_box(parent, "GateLanternBracket", center + Vector3(-2.12, 3.45, 0.56), Vector3(0.95, 0.07, 0.07), iron_mat, false)
	var lantern_pivot: Node3D = Node3D.new()
	lantern_pivot.name = "GateHangingLanternPivot"
	lantern_pivot.position = center + Vector3(-1.72, 3.42, 0.56)
	parent.add_child(lantern_pivot)

	_spawn_box(lantern_pivot, "LanternChain", Vector3(0.0, -0.22, 0.0), Vector3(0.035, 0.44, 0.035), iron_mat, false)
	_spawn_box(lantern_pivot, "LanternTop", Vector3(0.0, -0.46, 0.0), Vector3(0.28, 0.07, 0.28), iron_mat, false)
	_spawn_box(lantern_pivot, "LanternBot", Vector3(0.0, -0.88, 0.0), Vector3(0.25, 0.07, 0.25), iron_mat, false)

	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(1.0, 0.80, 0.44)
	glass_mat.emission_enabled = true
	glass_mat.emission = Color(1.0, 0.60, 0.20)
	glass_mat.emission_energy_multiplier = 4.6
	_spawn_box(lantern_pivot, "LanternCore", Vector3(0.0, -0.67, 0.0), Vector3(0.17, 0.34, 0.17), glass_mat, false)

	var l_omni: OmniLight3D = OmniLight3D.new()
	l_omni.name = "GateHangingLanternLight"
	l_omni.position = Vector3(0.0, -0.67, 0.15)
	l_omni.light_color = Color(1.0, 0.64, 0.26)
	l_omni.light_energy = 3.8
	l_omni.omni_range = 19.0
	l_omni.omni_attenuation = 1.4
	l_omni.shadow_enabled = false
	lantern_pivot.add_child(l_omni)

	if with_crossbars:
		# Palang melintang kayu jati tua + rantai besi berkarat (memblokir jalan masuk Hutan Larangan)
		var bar_hi: MeshInstance3D = _spawn_box(parent, "GateCrossBarHi", center + Vector3(0.0, 1.92, 0.16), Vector3(5.65, 0.24, 0.16), crossbar_mat, true)
		bar_hi.rotation_degrees.z = -2.2
		var bar_lo: MeshInstance3D = _spawn_box(parent, "GateCrossBarLo", center + Vector3(0.0, 1.02, -0.14), Vector3(5.65, 0.24, 0.16), crossbar_mat, true)
		bar_lo.rotation_degrees.z = 1.8
		var diag_a: MeshInstance3D = _spawn_box(parent, "GateCrossDiagA", center + Vector3(0.0, 1.48, 0.02), Vector3(5.85, 0.20, 0.14), crossbar_mat, false)
		diag_a.rotation_degrees.z = 16.0
		var diag_b: MeshInstance3D = _spawn_box(parent, "GateCrossDiagB", center + Vector3(0.0, 1.48, -0.02), Vector3(5.85, 0.20, 0.14), crossbar_mat, false)
		diag_b.rotation_degrees.z = -16.0
		# Gembok & plat besi berkarat realistis di persilangan tengah palang (tidak berupa kubus hitam besar)
		var padlock_rust_mat: StandardMaterial3D = StandardMaterial3D.new()
		padlock_rust_mat.albedo_color = Color(0.34, 0.28, 0.24)
		padlock_rust_mat.roughness = 0.68
		padlock_rust_mat.metallic = 0.48
		_spawn_box(parent, "GatePadlockPlate", center + Vector3(0.0, 1.48, 0.095), Vector3(0.16, 0.20, 0.035), padlock_rust_mat, false)
		_spawn_box(parent, "GatePadlockBody", center + Vector3(0.0, 1.43, 0.135), Vector3(0.10, 0.12, 0.05), padlock_rust_mat, false)


static func _build_asphalt_highway(parent: Node3D) -> void:
	_build_asphalt_highway_at(parent, 52.0, 4.1, 104.0, "")


static func _build_asphalt_highway_at(parent: Node3D, road_z: float, road_half_w: float = 4.1, road_half_l: float = 104.0, name_prefix: String = "") -> void:
	# Jalan raya aspal World 1 mengikuti kontur tanah (SurfaceTool + bahu jalan + marka putus-putus + tiang listrik)
	var shoulder_w: float = 0.55
	var segs: int = 64

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_x: float = (road_half_l * 2.0) / float(segs)
	for i: int in range(segs):
		var x0: float = -road_half_l + float(i) * step_x
		var x1: float = x0 + step_x
		var y0: float = maxf(TerrainBuilder.height_at(x0, road_z - road_half_w, false), TerrainBuilder.height_at(x0, road_z + road_half_w, false)) + 0.065
		var y1: float = maxf(TerrainBuilder.height_at(x1, road_z - road_half_w, false), TerrainBuilder.height_at(x1, road_z + road_half_w, false)) + 0.065
		var yn0: float = TerrainBuilder.height_at(x0, road_z - road_half_w - shoulder_w, false) - 0.03
		var yn1: float = TerrainBuilder.height_at(x1, road_z - road_half_w - shoulder_w, false) - 0.03
		var ys0: float = TerrainBuilder.height_at(x0, road_z + road_half_w + shoulder_w, false) - 0.03
		var ys1: float = TerrainBuilder.height_at(x1, road_z + road_half_w + shoulder_w, false) - 0.03

		var p00: Vector3 = Vector3(x0, y0, road_z - road_half_w)
		var p10: Vector3 = Vector3(x1, y1, road_z - road_half_w)
		var p11: Vector3 = Vector3(x1, y1, road_z + road_half_w)
		var p01: Vector3 = Vector3(x0, y0, road_z + road_half_w)
		var n0: Vector3 = Vector3(x0, yn0, road_z - road_half_w - shoulder_w)
		var n1: Vector3 = Vector3(x1, yn1, road_z - road_half_w - shoulder_w)
		var s0: Vector3 = Vector3(x0, ys0, road_z + road_half_w + shoulder_w)
		var s1: Vector3 = Vector3(x1, ys1, road_z + road_half_w + shoulder_w)

		for tri: Array in [[p00, p10, p11], [p00, p11, p01], [n0, n1, p10], [n0, p10, p00], [p01, p11, s1], [p01, s1, s0]]:
			for v: Vector3 in tri:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x * 0.22, (v.z - road_z) * 0.22))
				st.add_vertex(v)

	var road_mesh: ArrayMesh = st.commit()
	var road_mi: MeshInstance3D = MeshInstance3D.new()
	road_mi.name = "%sAsphaltHighway" % name_prefix
	road_mi.mesh = road_mesh
	road_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Aspal kusam berdebu agar tidak tampak hitam licin seperti jalan tol baru
	var road_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/asphalt_road.png", Color(0.36, 0.36, 0.34), 0.92, 0.28)
	road_mi.material_override = road_mat
	parent.add_child(road_mi)

	var stripe_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.56, 0.55, 0.49), 0.96, 0.75)
	var dash_range: int = int(road_half_l / 6.0)
	var dash_xs: Array[float] = []
	for sx_idx: int in range(-dash_range, dash_range + 1):
		var sx_cand: float = float(sx_idx) * 6.0
		# Lewati marka putus-putus di area zebra cross Desa Kalirejo (x = -4.5..4.5) agar tidak bertumpuk
		if name_prefix == "HqMain" and absf(sx_cand) < 4.5:
			continue
		dash_xs.append(sx_cand)
	var dash_mm: MultiMesh = MultiMesh.new()
	dash_mm.transform_format = MultiMesh.TRANSFORM_3D
	var dash_mesh: BoxMesh = BoxMesh.new()
	dash_mesh.size = Vector3(2.8, 0.025, 0.22)
	dash_mm.mesh = dash_mesh
	dash_mm.instance_count = dash_xs.size()
	for d_i: int in range(dash_xs.size()):
		var sx: float = dash_xs[d_i]
		var sy: float = maxf(TerrainBuilder.height_at(sx, road_z - road_half_w, false), TerrainBuilder.height_at(sx, road_z + road_half_w, false)) + 0.08
		dash_mm.set_instance_transform(d_i, Transform3D(Basis.IDENTITY, Vector3(sx, sy, road_z)))
	var dash_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	dash_mmi.name = "%sRoadDashesMMI" % name_prefix
	dash_mmi.multimesh = dash_mm
	dash_mmi.material_override = stripe_mat
	dash_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dash_mmi.visibility_range_end = 78.0
	dash_mmi.visibility_range_end_margin = 6.0
	parent.add_child(dash_mmi)

	var pole_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.28, 0.20, 0.14), 0.92, 0.6)
	var stone_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.86, 0.84, 0.78), 0.90, 0.90)
	if not name_prefix.is_empty():
		# Kanstin/bahu beton tipis di kedua sisi jalan sub-zona agar tepi aspal terlihat rapi
		var curb_y: float = TerrainBuilder.height_at(0.0, road_z, false) + 0.07
		_spawn_box(parent, "%sCurbN" % name_prefix, Vector3(0.0, curb_y, road_z - road_half_w - 0.14), Vector3(52.0, 0.14, 0.26), stone_mat, true)
		_spawn_box(parent, "%sCurbS" % name_prefix, Vector3(0.0, curb_y, road_z + road_half_w + 0.14), Vector3(52.0, 0.14, 0.26), stone_mat, true)
	for px: float in [-72.0, -56.0, -40.0, -24.0, -8.0, 8.0, 24.0, 40.0, 56.0, 72.0]:
		if absf(px) > road_half_l - 8.0:
			continue
		var pole_z: float = road_z - (road_half_w + 0.85)
		var py: float = TerrainBuilder.height_at(px, pole_z, false)
		_spawn_box(parent, "%sPowerPole_%d" % [name_prefix, int(px)], Vector3(px, py + 3.8, pole_z), Vector3(0.26, 7.6, 0.26), pole_mat, true)
		_spawn_box(parent, "%sPowerCross_%d" % [name_prefix, int(px)], Vector3(px, py + 6.9, pole_z), Vector3(1.8, 0.16, 0.16), pole_mat, false)
	if name_prefix.is_empty():
		var km_y: float = TerrainBuilder.height_at(6.2, road_z - 4.5, false)
		_spawn_box(parent, "KmStone14", Vector3(6.2, km_y + 0.55, road_z - 4.5), Vector3(0.42, 1.1, 0.24), stone_mat, true)


static func build_chapter_2(parent: Node3D) -> Dictionary:
	var house_lights: Array[OmniLight3D] = []
	var result: Dictionary = {"house_lights": house_lights, "guardian": null}

	var gate_wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/forbidden_gate_wood.png", Color(0.88, 0.84, 0.78), 0.90, 0.48)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.76, 0.74, 0.70), 0.88, 0.42)
	var rock_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.68, 0.72, 0.66), 0.94, 0.28)
	var cave_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/cave_rock_wet.png", Color(0.82, 0.84, 0.82), 0.84, 0.26)
	var bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.86, 0.84, 0.78), 0.94, 0.45)

	GameManager.sync_ch2_biome_progression()
	var zone: GameManager.ForestZone = GameManager.ch2_zone
	var loop_idx: int = GameManager.ch2_loop_count
	var is_loop_forest: bool = (zone == GameManager.ForestZone.LOOP_FOREST)

	# 1. Gerbang Batas Selatan (loop 0 atau gerbang kembali/pulang di zona bioma; HILANG di loop P.T. >= 1)
	var exit_y: float = TerrainBuilder.height_at(0.0, -114.0, true)
	if (is_loop_forest and loop_idx == 0) or (not is_loop_forest):
		_build_forbidden_gate(parent, Vector3(0.0, exit_y, -114.0), gate_wood_mat, roof_mat, rock_mat, false)
		var is_cave_biome_here: bool = (not is_loop_forest) and (GameManager.ch2_cave_biome == int(zone) and GameManager.ch2_cave_biome != 0)
		var exit_label: String = "Kembali ke Pos Sektor IV (Selesai Patroli)" if (GameManager.ch2_day_patrol_mode and is_loop_forest) else ("Keluar Menuju Jalur Jurang Kabut (Dukuh Sela)" if QuestManager.ch2_final_log_found else ("Gerbang Selatan (Cari Buku Log di Gua Dulu)" if (is_cave_biome_here and not GameManager.ch2_day_patrol_mode) else ("Kembali ke Persimpangan Hutan Larangan" if not is_loop_forest else "Gerbang Batas Hutan Larangan")))
		_spawn_invisible_interactable(
			parent, "ExitGate", exit_label, "ch2_exit_gate",
			Vector3(0.0, exit_y + 1.3, -113.4), Vector3(4.4, 2.6, 1.2), false, false
		)
	else:
		for bi: int in range(5):
			var bx: float = -4.8 + float(bi) * 2.4
			var by: float = TerrainBuilder.height_at(bx, -115.0, true)
			_spawn_rock_formation(
				parent, "LoopBackBlock_%d" % bi,
				Vector3(bx, by + 1.1, -115.0 - float(bi % 2) * 0.9),
				Vector3(2.8, 2.4 + float(bi % 2) * 0.7, 2.6),
				Vector3(0.0, float(bi) * 0.6, 0.0),
				rock_mat, true
			)

	# 2. Cabang sesuai zona aktif
	if is_loop_forest:
		_build_pt_loop_forest_props(parent, loop_idx, rock_mat, bark_mat)
		return result

	if zone == GameManager.ForestZone.JURANG_AKAR:
		_build_jurang_akar_props(parent)
		if GameManager.ch2_day_patrol_mode:
			_spawn_day3_biome_patok(parent, "Day3PatokJurang", "Periksa Patok Batas Sektor IV-A (Jurang Akar)", "day3_patok_jurang", "SEKTOR IV-A\nJURANG AKAR", Vector3(TerrainBuilder.ch2_trail_x(26.0) + 2.4, TerrainBuilder.height_at(TerrainBuilder.ch2_trail_x(26.0) + 2.4, 26.0, true), 26.0), gate_wood_mat, rock_mat)
		if not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_armory_key_found:
			var key_z: float = 64.0
			var key_x: float = TerrainBuilder.ch2_trail_x(key_z) - 4.2
			var key_y: float = TerrainBuilder.height_at(key_x, key_z, true)
			var kbmat: StandardMaterial3D = StandardMaterial3D.new()
			kbmat.albedo_color = Color(0.24, 0.22, 0.20)
			kbmat.metallic = 0.72
			kbmat.roughness = 0.68
			ChapterHelpers.spawn_interactable(
				parent, "Ch2ArmoryKeyObj", "Ambil Kunci Lemari Senjata Regu 1996", "ch2_armory_key",
				Vector3(key_x, key_y + 0.12, key_z), Vector3(0.36, 0.18, 0.26), kbmat, true, true
			)
		# Petunjuk Bioma Jurang Akar: Lencana & Catatan Peringatan Pak Darma di pangkal akar raksasa
		# Rahasia eksplorasi: Kayu Sakti di Jurang Akar (hanya spawn jika clue catatan Pak Darma sudah ditemukan di Bab 1)
		if not GameManager.ch2_day_patrol_mode and QuestManager.ch1_secret_clue_kayu and not QuestManager.ch2_kayu_sakti_collected:
			var ks_z: float = 72.0
			var ks_x: float = TerrainBuilder.ch2_trail_x(ks_z) + 6.2
			var ks_y: float = TerrainBuilder.height_at(ks_x, ks_z, true)
			var ks_rock: MeshInstance3D = MeshInstance3D.new()
			ks_rock.name = "KayuSaktiMarkerRock"
			var ks_rock_mesh: SphereMesh = SphereMesh.new()
			ks_rock_mesh.radius = 0.68
			ks_rock_mesh.height = 1.05
			ks_rock_mesh.radial_segments = 10
			ks_rock_mesh.rings = 6
			ks_rock.mesh = ks_rock_mesh
			ks_rock.position = Vector3(ks_x + 0.45, ks_y + 0.42, ks_z + 0.35)
			ks_rock.scale = Vector3(1.15, 0.85, 0.95)
			ks_rock.material_override = rock_mat
			parent.add_child(ks_rock)
			var ks_cloth: MeshInstance3D = MeshInstance3D.new()
			ks_cloth.name = "KayuSaktiWhiteCloth"
			var ks_cloth_box: BoxMesh = BoxMesh.new()
			ks_cloth_box.size = Vector3(0.42, 0.06, 0.36)
			ks_cloth.mesh = ks_cloth_box
			var ks_cloth_mat: StandardMaterial3D = StandardMaterial3D.new()
			ks_cloth_mat.albedo_color = Color(0.76, 0.74, 0.68)
			ks_cloth_mat.roughness = 0.96
			ks_cloth.material_override = ks_cloth_mat
			ks_cloth.position = Vector3(ks_x + 0.40, ks_y + 0.88, ks_z + 0.30)
			ks_cloth.rotation_degrees = Vector3(8.0, 24.0, -10.0)
			parent.add_child(ks_cloth)
			var ks_int: Interactable = _spawn_invisible_interactable(
				parent, "JurangKayuSaktiObj", "Ambil Kayu Sakti", "pickup_jurang_kayu_sakti",
				Vector3(ks_x, ks_y + 0.38, ks_z), Vector3(1.05, 0.75, 1.05),
				true, true
			)
			if ResourceLoader.exists("res://assets/models/equipment/wood_stick.glb"):
				var ks_ps: PackedScene = ResourceLoader.load("res://assets/models/equipment/wood_stick.glb") as PackedScene
				if ks_ps != null:
					var ks_m: Node3D = ks_ps.instantiate() as Node3D
					if ks_m != null:
						var ks_wrap: Node3D = Node3D.new()
						ks_wrap.name = "KayuSaktiGroundModel"
						ks_wrap.scale = Vector3(0.24, 0.24, 0.24)
						ks_wrap.rotation_degrees = Vector3(24.0, 38.0, -18.0)
						ks_wrap.position = Vector3(0.0, -0.14, 0.0)
						ks_wrap.add_child(ks_m)
						ks_int.add_child(ks_wrap)
		if not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_clue_jurang:
			var badge_x: float = TerrainBuilder.ch2_trail_x(18.0) - 2.3
			var badge_y: float = TerrainBuilder.height_at(badge_x, 18.0, true)
			_spawn_interactable(
				parent, "DarmaBadgeObj", "Ambil Lencana & Catatan Peringatan Pak Darma", "ch2_clue_jurang",
				Vector3(badge_x, badge_y + 0.35, 18.0), Vector3(0.55, 0.30, 0.55),
				Color(0.94, 0.78, 0.22), "res://assets/models/darma_logbook.glb", true, true
			)
	elif zone == GameManager.ForestZone.RAWA_KABUT:
		_build_rawa_kabut_props(parent, gate_wood_mat, bark_mat)
		if GameManager.ch2_day_patrol_mode:
			_spawn_day3_biome_patok(parent, "Day3PatokRawa", "Periksa Patok Batas Sektor IV-B (Rawa Kabut)", "day3_patok_rawa", "SEKTOR IV-B\nRAWA KABUT", Vector3(TerrainBuilder.ch2_trail_x(28.0) - 2.4, TerrainBuilder.height_at(TerrainBuilder.ch2_trail_x(28.0) - 2.4, 28.0, true), 28.0), gate_wood_mat, rock_mat)
		# Petunjuk Bioma Rawa Kabut: Tas Lapangan & Repeater HT Pak Darma
		# Rahasia eksplorasi: Belati Karat di tepian lumpur Rawa Kabut (hanya spawn jika clue Berita Acara 1996 ditemukan di Bab 1)
		if not GameManager.ch2_day_patrol_mode and QuestManager.ch1_secret_clue_belati and not QuestManager.ch2_belati_karat_collected:
			var bk_z: float = 52.0
			var bk_x: float = TerrainBuilder.ch2_trail_x(bk_z) - 6.2
			var bk_y: float = maxf(TerrainBuilder.height_at(bk_x, bk_z, true), -0.18)
			var bk_stake: MeshInstance3D = MeshInstance3D.new()
			bk_stake.name = "BelatiMarkerStake"
			var bk_cyl: CylinderMesh = CylinderMesh.new()
			bk_cyl.top_radius = 0.055
			bk_cyl.bottom_radius = 0.075
			bk_cyl.height = 1.25
			bk_cyl.radial_segments = 8
			bk_stake.mesh = bk_cyl
			bk_stake.position = Vector3(bk_x - 0.55, bk_y + 0.52, bk_z + 0.25)
			bk_stake.rotation_degrees = Vector3(14.0, 22.0, -18.0)
			bk_stake.material_override = gate_wood_mat
			parent.add_child(bk_stake)
			var bk_int: Interactable = _spawn_invisible_interactable(
				parent, "RawaBelatiKaratObj", "Ambil Belati Karat", "pickup_rawa_belati_karat",
				Vector3(bk_x, bk_y + 0.22, bk_z), Vector3(1.05, 0.75, 1.05),
				true, true
			)
			if ResourceLoader.exists("res://assets/models/equipment/rusty_knife.glb"):
				var bk_ps: PackedScene = ResourceLoader.load("res://assets/models/equipment/rusty_knife.glb") as PackedScene
				if bk_ps != null:
					var bk_m: Node3D = bk_ps.instantiate() as Node3D
					if bk_m != null:
						var bk_wrap: Node3D = Node3D.new()
						bk_wrap.name = "BelatiKaratSubmergedModel"
						bk_wrap.scale = Vector3(0.58, 0.58, 0.58)
						bk_wrap.rotation_degrees = Vector3(10.0, 26.0, 74.0)
						bk_wrap.position = Vector3(0.0, -0.06, 0.0)
						bk_wrap.add_child(bk_m)
						bk_int.add_child(bk_wrap)
		if not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_clue_rawa:
			var rep_x: float = TerrainBuilder.ch2_trail_x(24.0) + 2.6
			var rep_y: float = TerrainBuilder.height_at(rep_x, 24.0, true)
			_spawn_interactable(
				parent, "RepeaterObj", "Periksa Tas Lapangan & Repeater HT Pak Darma", "ch2_clue_rawa",
				Vector3(rep_x, rep_y + 0.65, 24.0), Vector3(0.75, 1.1, 0.65),
				Color(0.28, 0.34, 0.30), "res://assets/models/radio_ht.glb", true, false
			)
	elif zone == GameManager.ForestZone.RIMBA_PEMBALAK:
		_build_rimba_pembalak_props(parent, bark_mat, gate_wood_mat)
		if GameManager.ch2_day_patrol_mode:
			_spawn_day3_biome_patok(parent, "Day3PatokRimba", "Periksa Patok Batas Sektor IV-C (Rimba Pembalak)", "day3_patok_rimba", "SEKTOR IV-C\nRIMBA PEMBALAK", Vector3(TerrainBuilder.ch2_trail_x(18.0) + 2.6, TerrainBuilder.height_at(TerrainBuilder.ch2_trail_x(18.0) + 2.6, 18.0, true), 18.0), gate_wood_mat, rock_mat)
		# Petunjuk Bioma Rimba Pembalak (Hutan Gundul): Catatan & Rekaman Kamp Pembalak
		if not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_clue_pembalak:
			var note_z: float = -6.0
			var note_x: float = TerrainBuilder.ch2_trail_x(note_z) + 6.8
			var note_y: float = TerrainBuilder.height_at(note_x, note_z, true)
			var stump_mi: MeshInstance3D = MeshInstance3D.new()
			stump_mi.name = "MossyNoteStump"
			var stump_cyl: CylinderMesh = CylinderMesh.new()
			stump_cyl.top_radius = 0.48
			stump_cyl.bottom_radius = 0.64
			stump_cyl.height = 0.85
			stump_cyl.radial_segments = 10
			stump_mi.mesh = stump_cyl
			stump_mi.position = Vector3(note_x, note_y + 0.40, note_z)
			stump_mi.material_override = bark_mat
			parent.add_child(stump_mi)
			_spawn_interactable(
				parent, "CampNoteObj", "Baca Catatan & Rekaman Kamp Pembalak", "ch2_clue_pembalak",
				Vector3(note_x, note_y + 0.92, note_z), Vector3(0.55, 0.22, 0.45),
				Color(0.86, 0.80, 0.64), "res://assets/models/darma_logbook.glb", true, false
			)
		# Senjata Looting Kamp Pembalak: Golok tertancap di tunggul berlumut (hanya spawn jika clue Kang Karman ditemukan di Bab 1)
		if not GameManager.ch2_day_patrol_mode and QuestManager.ch1_secret_clue_golok and not QuestManager.ch2_golok_collected:
			var gz: float = -4.5
			var gx: float = TerrainBuilder.ch2_trail_x(gz) + 5.6
			var gy: float = TerrainBuilder.height_at(gx, gz, true)
			var g_stump: MeshInstance3D = MeshInstance3D.new()
			g_stump.name = "GolokMarkerStump"
			var g_cyl: CylinderMesh = CylinderMesh.new()
			g_cyl.top_radius = 0.34
			g_cyl.bottom_radius = 0.46
			g_cyl.height = 0.72
			g_cyl.radial_segments = 10
			g_stump.mesh = g_cyl
			g_stump.position = Vector3(gx, gy + 0.34, gz)
			g_stump.material_override = bark_mat
			parent.add_child(g_stump)
			var golok_int: Interactable = _spawn_interactable(
				parent, "PembalakGolokObj", "Ambil Golok Pembalak", "pickup_pembalak_golok",
				Vector3(gx, gy + 0.78, gz), Vector3(0.95, 0.65, 0.95),
				Color(0.55, 0.58, 0.62), "", false, true
			)
			if ResourceLoader.exists("res://assets/models/equipment/golok.glb"):
				var g_ps: PackedScene = ResourceLoader.load("res://assets/models/equipment/golok.glb") as PackedScene
				if g_ps != null:
					var g_inst: Node = g_ps.instantiate()
					if g_inst is Node3D:
						var g_wrap: Node3D = Node3D.new()
						g_wrap.name = "PembalakGolokVisual"
						g_wrap.position = Vector3(0.0, -0.05, 0.0)
						g_wrap.rotation_degrees = Vector3(18.0, 26.0, -24.0)
						g_wrap.scale = Vector3(0.135, 0.135, 0.135)
						var g_n3: Node3D = g_inst as Node3D
						g_n3.position = Vector3(0.476, -0.14, 0.032)
						# Bersihkan node Sun/Light3D bawaan dari GLB Sketchfab agar tidak merusak pencahayaan hutan
						var q_nodes: Array[Node] = [g_n3]
						while not q_nodes.is_empty():
							var cur_n: Node = q_nodes.pop_back()
							for ch_n: Node in cur_n.get_children():
								if ch_n is Light3D or ch_n is Camera3D:
									ch_n.queue_free()
								else:
									q_nodes.append(ch_n)
						g_wrap.add_child(g_n3)
						golok_int.add_child(g_wrap)

	# 2b. Suplai darurat kontekstual per bioma Bab 2 (baterai, getah pinus, bekal, obat) + pity-spawn jika kritis
	_spawn_ch2_biome_supplies(parent, zone)

	# 3. Gua Labirin Petilasan DINAMIS — HANYA muncul di bioma KE-3 (terakhir yang dikunjungi)!
	#    TANPA hantu patroli berkeliaran; jumpscare dipicu murni jika bergerak tanpa Sneak di dalam gua!
	var has_cave_here: bool = (not GameManager.ch2_day_patrol_mode) and (GameManager.ch2_cave_biome == int(zone) and GameManager.ch2_cave_biome != 0)
	if has_cave_here:
		var cave_y: float = TerrainBuilder.height_at(0.0, 96.0, true)
		_build_cave_labyrinth(parent, cave_y, cave_mat)
	else:
		# Bioma ke-1 & ke-2: ujung utara ditutup tebing batu alami + penanda kembali ke persimpangan
		for ci: int in range(7):
			var cx: float = -12.0 + float(ci) * 4.0
			var cy: float = TerrainBuilder.height_at(cx, 82.0, true)
			_spawn_rock_formation(
				parent, "NorthDeadEndCliff_%d" % ci,
				Vector3(cx, cy + 3.2, 82.0 + float(ci % 2) * 1.4),
				Vector3(5.2, 7.6 + float(ci % 3) * 1.4, 4.4),
				Vector3(0.0, float(ci) * 0.45, 0.0),
				rock_mat, true
			)
			var dead_n: Node = parent.get_node_or_null("NorthDeadEndCliff_%d" % ci)
			if dead_n != null:
				ChapterHelpers.apply_prop_cull(dead_n, 64.0, 1.50, 32.0)
	return result


static func _spawn_ch2_biome_supplies(parent: Node3D, zone: GameManager.ForestZone) -> void:
	var spots: Array[Dictionary] = []
	if zone == GameManager.ForestZone.RIMBA_PEMBALAK:
		spots = [
			{"key": "rimba_batt_1", "kind": "battery_pack", "z": -2.5, "dx": 4.4, "dy": 0.22, "prompt": "Ambil Baterai Senter Pembalak (+65%)", "model": "res://assets/models/ch5/ch5_battery_pack.glb", "size": Vector3(0.42, 0.28, 0.36), "col": Color(0.86, 0.72, 0.24), "glow": true},
			{"key": "rimba_resin_1", "kind": "resin", "z": 26.0, "dx": -3.2, "dy": 0.24, "prompt": "Ambil Getah Pinus Bekas Tebangan (+2)", "model": "res://assets/models/items/item_pine_resin.glb", "size": Vector3(0.42, 0.34, 0.42), "col": Color(0.78, 0.56, 0.22), "glow": false},
			{"key": "rimba_ration_1", "kind": "ration", "z": 48.0, "dx": 3.0, "dy": 0.26, "prompt": "Ambil Sisa Bekal Pembalak", "model": "res://assets/models/items/item_bamboo_canteen.glb", "size": Vector3(0.40, 0.46, 0.40), "col": Color(0.56, 0.62, 0.34), "glow": false},
		]
	elif zone == GameManager.ForestZone.RAWA_KABUT:
		spots = [
			{"key": "rawa_batt_1", "kind": "battery_pack", "z": 20.5, "dx": 2.4, "dy": 0.22, "prompt": "Ambil Baterai Cadangan Pak Darma (+65%)", "model": "res://assets/models/ch5/ch5_battery_pack.glb", "size": Vector3(0.42, 0.28, 0.36), "col": Color(0.86, 0.72, 0.24), "glow": true},
			{"key": "rawa_herb_1", "kind": "herb", "z": 8.0, "dx": -2.8, "dy": 0.22, "prompt": "Petik Daun Obat Rawa (+1)", "model": "res://assets/models/items/item_herb_bundle.glb", "size": Vector3(0.44, 0.30, 0.44), "col": Color(0.32, 0.64, 0.34), "glow": false},
			{"key": "rawa_resin_1", "kind": "resin", "z": 46.0, "dx": -2.6, "dy": 0.24, "prompt": "Ambil Getah Pinus Tepi Rawa (+2)", "model": "res://assets/models/items/item_pine_resin.glb", "size": Vector3(0.42, 0.34, 0.42), "col": Color(0.78, 0.56, 0.22), "glow": false},
		]
	elif zone == GameManager.ForestZone.JURANG_AKAR:
		spots = [
			{"key": "jurang_resin_1", "kind": "resin", "z": 12.0, "dx": 2.8, "dy": 0.24, "prompt": "Ambil Getah Pinus di Pangkal Akar (+2)", "model": "res://assets/models/items/item_pine_resin.glb", "size": Vector3(0.42, 0.34, 0.42), "col": Color(0.78, 0.56, 0.22), "glow": false},
			{"key": "jurang_batt_1", "kind": "battery_pack", "z": 36.0, "dx": -2.4, "dy": 0.22, "prompt": "Ambil Baterai Senter Terjatuh (+65%)", "model": "res://assets/models/ch5/ch5_battery_pack.glb", "size": Vector3(0.42, 0.28, 0.36), "col": Color(0.86, 0.72, 0.24), "glow": true},
			{"key": "jurang_ration_1", "kind": "ration", "z": 54.0, "dx": 2.5, "dy": 0.24, "prompt": "Ambil Buah Hutan & Air Bambu", "model": "res://assets/models/items/item_berry_cluster.glb", "size": Vector3(0.44, 0.34, 0.44), "col": Color(0.58, 0.24, 0.36), "glow": false},
		]

	# Pity-spawn darurat di dekat pintu masuk bioma jika pemain masuk dengan baterai/lapar kritis
	if GameManager.flashlight_battery < 18.0:
		spots.append({
			"key": "pity_batt_%d" % int(zone), "kind": "battery_pack", "z": -28.0, "dx": 2.2, "dy": 0.22,
			"prompt": "Ambil Baterai Darurat di Pinggir Jalur (+65%)", "model": "res://assets/models/ch5/ch5_battery_pack.glb",
			"size": Vector3(0.42, 0.28, 0.36), "col": Color(0.86, 0.72, 0.24), "glow": true
		})
	if GameManager.hunger < 25.0:
		spots.append({
			"key": "pity_ration_%d" % int(zone), "kind": "ration", "z": -24.0, "dx": -2.3, "dy": 0.24,
			"prompt": "Ambil Buah & Air Darurat di Semak", "model": "res://assets/models/items/item_berry_cluster.glb",
			"size": Vector3(0.44, 0.34, 0.44), "col": Color(0.58, 0.24, 0.36), "glow": false
		})

	for sp: Dictionary in spots:
		var sp_key: String = str(sp["key"])
		if QuestManager.is_ch2_supply_taken(sp_key):
			continue
		var sp_z: float = float(sp["z"])
		var sp_x: float = TerrainBuilder.ch2_trail_x(sp_z) + float(sp["dx"])
		var sp_y: float = TerrainBuilder.height_at(sp_x, sp_z, true)
		var pos: Vector3 = Vector3(sp_x, sp_y + float(sp["dy"]), sp_z)
		var act_id: String = "ch2_supply:%s:%s" % [sp_key, str(sp["kind"])]
		_spawn_interactable(
			parent, "Ch2Supply_%s" % sp_key, str(sp["prompt"]), act_id,
			pos, sp["size"] as Vector3, sp["col"] as Color, str(sp["model"]), true, true
		)


static func _build_pt_loop_forest_props(parent: Node3D, loop_idx: int, rock_mat: Material, bark_mat: Material) -> void:
	# Perempatan tanpa tanda di z = 58: batu berlumut alami memisahkan 3 jalur (Kiri +X, Lurus +Z, Kanan -X)
	var fork_root: Node3D = Node3D.new()
	fork_root.name = "UnmarkedCrossroads"
	parent.add_child(fork_root)

	var island_positions: Array[Vector3] = [
		Vector3(5.6, 0.0, 66.5),
		Vector3(-5.6, 0.0, 66.5),
		Vector3(9.2, 0.0, 58.2),
		Vector3(-9.2, 0.0, 58.2),
	]
	for idx: int in range(island_positions.size()):
		var p: Vector3 = island_positions[idx]
		var py: float = TerrainBuilder.height_at(p.x, p.z, true)
		_spawn_rock_formation(
			fork_root, "ForkBoulder_%d" % idx,
			Vector3(p.x, py + 0.55, p.z),
			Vector3(2.2 + float(idx % 2) * 0.6, 1.35, 2.0),
			Vector3(0.0, float(idx) * 0.85 + float(loop_idx) * 0.4, 0.0),
			rock_mat, true
		)


	if GameManager.ch2_day_patrol_mode:
		# Ditaruh di tanah agak kiri (+X) sebelum pertigaan agar tidak menutup jalan lurus ke Rawa Kabut
		var sign_x: float = 3.6
		var sign_z: float = 56.2
		var sign_y: float = TerrainBuilder.height_at(sign_x, sign_z, true)
		var sign_grp: Node3D = Node3D.new()
		sign_grp.name = "Day3ForkSignGroup"
		sign_grp.position = Vector3(sign_x, sign_y, sign_z)
		sign_grp.rotation_degrees = Vector3(0.0, -20.0, 0.0)
		fork_root.add_child(sign_grp)
		var sign_mat: StandardMaterial3D = StandardMaterial3D.new()
		if ResourceLoader.exists("res://assets/textures/wood_furniture_jati.png"):
			sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/wood_furniture_jati.png") as Texture2D
			sign_mat.albedo_color = Color(0.86, 0.78, 0.66)
			sign_mat.uv1_triplanar = true
		else:
			sign_mat.albedo_color = Color(0.36, 0.25, 0.16)
		sign_mat.roughness = 0.85
		_spawn_box(sign_grp, "Day3ForkSignPost", Vector3(0.0, 1.05, 0.0), Vector3(0.14, 2.15, 0.14), sign_mat, true)
		_spawn_box(sign_grp, "Day3ForkSignBoard", Vector3(0.0, 1.88, -0.08), Vector3(1.92, 0.76, 0.08), sign_mat, false)
		var lbl_f: Label3D = Label3D.new()
		lbl_f.name = "Day3ForkSignLabel"
		lbl_f.text = "JALUR PATROLI SEKTOR IV\nKIRI: RIMBA PEMBALAK\nLURUS: RAWA KABUT\nKANAN: JURANG AKAR"
		lbl_f.font_size = 24
		lbl_f.pixel_size = 0.0042
		lbl_f.modulate = Color(0.98, 0.94, 0.82)
		lbl_f.outline_size = 6
		lbl_f.outline_modulate = Color(0.10, 0.07, 0.04)
		lbl_f.position = Vector3(0.0, 1.88, -0.14)
		lbl_f.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		sign_grp.add_child(lbl_f)
		return

	# Anomali psikologis ala P.T. yang berubah setiap loop (tumpukan batu keramat, lentera mati/merah, batang tumbang di tepi)
	if loop_idx >= 1:
		var anom_z: float = -36.0 + float((loop_idx * 23) % 62)
		var side: float = 1.0 if (loop_idx % 2 == 1) else -1.0
		var ax: float = TerrainBuilder.ch2_trail_x(anom_z) + side * 3.1
		var ay: float = TerrainBuilder.height_at(ax, anom_z, true)
		# Tumpukan batu sesajen (cairn) ganjil di tepi jalur
		for ci: int in range(3):
			var r_size: float = 0.65 - float(ci) * 0.16
			_spawn_rock_formation(
				fork_root, "PTCairn_%d" % ci,
				Vector3(ax, ay + 0.25 + float(ci) * 0.34, anom_z),
				Vector3(r_size, 0.32, r_size),
				Vector3(0.0, float(ci) * 1.1, 0.0),
				rock_mat, false
			)
		_try_spawn_glb(fork_root, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(ax + side * 0.85, ay, anom_z - 0.5), Vector3(1.15, 1.15, 1.15), float(loop_idx) * 1.3)
		_try_spawn_glb(fork_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(ax - side * 0.72, ay + 0.02, anom_z + 0.35), Vector3(1.25, 1.25, 1.25), 0.5)

	if loop_idx >= 2:
		# Tunggul tua dengan tanda cakaran di dekat persimpangan
		var tz: float = 34.0
		var tx: float = TerrainBuilder.ch2_trail_x(tz) - 2.9
		var ty: float = TerrainBuilder.height_at(tx, tz, true)
		var st_mi: MeshInstance3D = MeshInstance3D.new()
		var st_cyl: CylinderMesh = CylinderMesh.new()
		st_cyl.top_radius = 0.42
		st_cyl.bottom_radius = 0.58
		st_cyl.height = 1.25
		st_cyl.radial_segments = 9
		st_mi.mesh = st_cyl
		st_mi.position = Vector3(tx, ty + 0.58, tz)
		st_mi.material_override = bark_mat
		fork_root.add_child(st_mi)
		_try_spawn_glb(fork_root, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(tx + 0.65, ty + 0.02, tz - 0.45), Vector3(1.25, 1.25, 1.25), 0.85)


static func _spawn_connected_root_tube(
	parent: Node3D,
	prefix: String,
	points: Array[Vector3],
	radius_base: float,
	radius_mid: float,
	mat: Material
) -> void:
	var count: int = points.size()
	if count < 2:
		return
	for i: int in range(count - 1):
		var p0: Vector3 = points[i]
		var p1: Vector3 = points[i + 1]
		var diff: Vector3 = p1 - p0
		var seg_len: float = diff.length()
		if seg_len < 0.05:
			continue
		var t0: float = float(i) / float(count - 1)
		var t1: float = float(i + 1) / float(count - 1)
		var r0: float = lerpf(radius_base, radius_mid, sin(t0 * PI))
		var r1: float = lerpf(radius_base, radius_mid, sin(t1 * PI))
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "%s_%d" % [prefix, i]
		var cyl: CylinderMesh = CylinderMesh.new()
		cyl.bottom_radius = r0
		cyl.top_radius = r1
		# Tambah overlap 18% agar sambungan antar segmen akar benar-benar menyatu mulus tanpa celah!
		cyl.height = seg_len * 1.18
		cyl.radial_segments = 9
		mi.mesh = cyl
		mi.material_override = mat
		var mid: Vector3 = (p0 + p1) * 0.5
		var dir: Vector3 = diff / seg_len
		var up_ref: Vector3 = Vector3.FORWARD if absf(dir.dot(Vector3.UP)) > 0.96 else Vector3.UP
		var side_x: Vector3 = up_ref.cross(dir).normalized()
		var side_z: Vector3 = dir.cross(side_x).normalized()
		mi.transform = Transform3D(Basis(side_x, dir, side_z), mid)
		parent.add_child(mi)


static func _build_jurang_akar_props(parent: Node3D) -> void:
	# Bioma Jurang Akar Keramat — tebing batu gelap + jaringan akar raksasa MENANCAP DI TANAH & MENJALAR MENYAMBUNG!
	var root_node: Node3D = Node3D.new()
	root_node.name = "JurangAkarKeramat"
	parent.add_child(root_node)

	var cliff_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/cliff_rock_dark.png", Color(0.76, 0.78, 0.76), 0.92, 0.22)
	var sacred_root_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/sacred_root_bark.png", Color(0.84, 0.78, 0.70), 0.90, 0.38)

	# 1) Dinding tebing jurang tinggi di kiri & kanan jalur
	for i: int in range(14):
		var cz: float = -88.0 + float(i) * 12.2
		var tx: float = TerrainBuilder.ch2_trail_x(cz)
		for side: float in [-1.0, 1.0]:
			var wx: float = tx + side * (14.5 + float((i * 3) % 5))
			var wy: float = TerrainBuilder.height_at(wx, cz, true)
			_spawn_rock_formation(
				root_node, "RavineCliff_%d_%s" % [i, "L" if side > 0.0 else "R"],
				Vector3(wx, wy + 5.5, cz),
				Vector3(7.5, 13.5 + float(i % 3) * 2.5, 9.5),
				Vector3(0.0, float(i) * 0.42, side * 0.12),
				cliff_mat, true
			)

	# 2) Lengkungan akar raksasa yang menancap dalam di kedua sisi tebing & menyambung penuh melengkung di atas jalur
	for a_idx: int in range(8):
		var az: float = -74.0 + float(a_idx) * 18.5
		var tx: float = TerrainBuilder.ch2_trail_x(az)
		var span_x: float = 9.8 + float(a_idx % 3) * 1.4
		var arch_h: float = 5.4 + float(a_idx % 2) * 1.1
		var skew_z: float = float((a_idx % 3) - 1) * 2.2
		var arch_pts: Array[Vector3] = []
		for step: int in range(11):
			var frac: float = float(step) / 10.0
			var px: float = lerpf(tx - span_x, tx + span_x, frac)
			var pz: float = az + lerpf(-skew_z, skew_z, frac) + sin(frac * TAU) * 0.75
			var gy: float = TerrainBuilder.height_at(px, pz, true)
			# Pangkal kiri & kanan menancap -1.4m ke dalam tanah, tengah melengkung tinggi di atas jalur!
			var lift: float = sin(frac * PI) * arch_h - (1.0 - sin(frac * PI)) * 1.4
			arch_pts.append(Vector3(px, gy + lift, pz))
		_spawn_connected_root_tube(root_node, "ConnectedRootArch_%d" % a_idx, arch_pts, 0.92, 0.44, sacred_root_mat)

		# Akar cabang penguat menancap dari bahu lengkungan ke tanah di sisi kiri & kanan
		for side_s: float in [-1.0, 1.0]:
			var shoulder_idx: int = 2 if side_s < 0.0 else 8
			var sh_p: Vector3 = arch_pts[shoulder_idx]
			var foot_x: float = sh_p.x + side_s * 2.8
			var foot_z: float = sh_p.z + 2.4 * side_s
			var foot_y: float = TerrainBuilder.height_at(foot_x, foot_z, true) - 1.1
			var mid_p: Vector3 = (sh_p + Vector3(foot_x, foot_y, foot_z)) * 0.5 + Vector3(side_s * 0.6, 0.7, 0.4)
			_spawn_connected_root_tube(root_node, "RootButtress_%d_%s" % [a_idx, "R" if side_s > 0.0 else "L"], [sh_p, mid_p, Vector3(foot_x, foot_y, foot_z)], 0.54, 0.36, sacred_root_mat)


	# 3) Jaringan akar raksasa MENJALAR DI PERMUKAAN TANAH menyambung sepanjang pinggir jurang kiri & kanan
	for side_g: float in [-1.0, 1.0]:
		var creep_pts: Array[Vector3] = []
		for step_g: int in range(18):
			var gz: float = -86.0 + float(step_g) * 9.5
			var gx: float = TerrainBuilder.ch2_trail_x(gz) + side_g * (4.6 + sin(float(step_g) * 0.9) * 1.8)
			var gy: float = TerrainBuilder.height_at(gx, gz, true) + 0.12 + sin(float(step_g) * 1.4) * 0.22
			creep_pts.append(Vector3(gx, gy, gz))
		_spawn_connected_root_tube(root_node, "GroundCreepRoot_%s" % ("R" if side_g > 0.0 else "L"), creep_pts, 0.52, 0.42, sacred_root_mat)

	# 4) Jejak Pelarian Pak Darma & Penanda Keramat (Blender GLB) di Jurang Akar
	var d_pack_x: float = TerrainBuilder.ch2_trail_x(18.0) - 2.95
	var d_pack_y: float = TerrainBuilder.height_at(d_pack_x, 18.0, true)
	_try_spawn_glb(root_node, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(d_pack_x, d_pack_y + 0.02, 17.55), Vector3(1.20, 1.20, 1.20), 0.72)
	_try_spawn_glb(root_node, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(d_pack_x + 0.78, d_pack_y + 0.02, 18.65), Vector3(1.25, 1.25, 1.25), -1.15)
	for wz_j: float in [-38.0, -4.0, 34.0]:
		var wx_j: float = TerrainBuilder.ch2_trail_x(wz_j) + (2.8 if wz_j < 0.0 else -2.8)
		var wy_j: float = TerrainBuilder.height_at(wx_j, wz_j, true)
		_try_spawn_glb(root_node, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(wx_j, wy_j, wz_j), Vector3(1.25, 1.25, 1.25), wz_j * 0.1)
	var off_jx: float = TerrainBuilder.ch2_trail_x(-18.0) - 3.4
	var off_jy: float = TerrainBuilder.height_at(off_jx, -18.0, true)
	_try_spawn_glb(root_node, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(off_jx, off_jy + 0.02, -18.0), Vector3(1.30, 1.30, 1.30), 0.45)
	ChapterHelpers.apply_prop_cull(root_node, 56.0, 1.35, 26.0)


static func _build_rawa_kabut_props(parent: Node3D, wood_mat: Material, bark_mat: Material) -> void:
	# Bioma 2 (Lurus): Rawa Lembah Kabut — hamparan air rawa keruh, jembatan papan lapuk, dan lentera kabut
	var swamp_root: Node3D = Node3D.new()
	swamp_root.name = "RawaLembahKabut"
	parent.add_child(swamp_root)

	var water_mat: Material = make_swamp_water_material(Color(0.50, 0.62, 0.54, 0.88), 26.0, 0.58, 0.016)

	# Permukaan air rawa luas di lembah cekungan (z = -56..64)
	var water_mi: MeshInstance3D = MeshInstance3D.new()
	water_mi.name = "SwampWaterPlane"
	var water_pm: PlaneMesh = PlaneMesh.new()
	water_pm.size = Vector2(94.0, 122.0)
	water_mi.mesh = water_pm
	water_mi.position = Vector3(0.0, -0.34, 4.0)
	register_water_zone(water_mi.position, water_pm.size, water_mat as ShaderMaterial)
	water_mi.material_override = water_mat
	water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	swamp_root.add_child(water_mi)

	# Jembatan papan kayu lapuk menyusuri jalur rawa (z = -46..54) dengan tanjakan landai mulus di kedua ujung
	var step_z: float = 3.2
	var deck_thickness: float = 0.12
	var z_start: float = -46.0
	var z_end: float = 54.0
	var ramp_len: float = 4.2
	var bridge_pts: Array[Vector3] = []

	# Titik awal ramp masuk (tertanam lembut ke tanah agar Bima 100% mulus melangkah naik)
	var start_ramp_x: float = TerrainBuilder.ch2_trail_x(z_start - ramp_len)
	var start_ramp_y: float = TerrainBuilder.height_at(start_ramp_x, z_start - ramp_len, true) - 0.14
	bridge_pts.append(Vector3(start_ramp_x, start_ramp_y, z_start - ramp_len))

	var z_cur: float = z_start
	while z_cur < z_end:
		var cx: float = TerrainBuilder.ch2_trail_x(z_cur)
		var gy: float = TerrainBuilder.height_at(cx, z_cur, true)
		var top_y: float = maxf(gy + 0.04, -0.18)
		bridge_pts.append(Vector3(cx, top_y, z_cur))
		z_cur += step_z
	# Pastikan titik tepat di z_end selalu masuk agar tidak ada celah sebelum ramp turun
	var cx_end: float = TerrainBuilder.ch2_trail_x(z_end)
	bridge_pts.append(Vector3(cx_end, maxf(TerrainBuilder.height_at(cx_end, z_end, true) + 0.04, -0.18), z_end))

	# Titik akhir ramp turun (tertanam lembut kembali ke tanah)
	var end_ramp_x: float = TerrainBuilder.ch2_trail_x(z_end + ramp_len)
	var end_ramp_y: float = TerrainBuilder.height_at(end_ramp_x, z_end + ramp_len, true) - 0.14
	bridge_pts.append(Vector3(end_ramp_x, end_ramp_y, z_end + ramp_len))

	for idx: int in range(bridge_pts.size() - 1):
		var p0: Vector3 = bridge_pts[idx]
		var p1: Vector3 = bridge_pts[idx + 1]
		var mid: Vector3 = (p0 + p1) * 0.5
		var diff: Vector3 = p1 - p0
		var horiz_len: float = Vector2(diff.x, diff.z).length()
		var seg_len: float = diff.length()
		var yaw: float = atan2(diff.x, diff.z)
		# Pitch tepat mengikuti kemiringan segmen (negatif di +Z lokal menaikkan ujung depan)
		var pitch: float = -atan2(diff.y, maxf(horiz_len, 0.01))

		var plank_holder: Node3D = Node3D.new()
		plank_holder.name = "SwampBridge_%d" % idx
		plank_holder.position = mid + Vector3(0.0, -deck_thickness * 0.5, 0.0)
		plank_holder.rotation_order = EULER_ORDER_YXZ
		plank_holder.rotation = Vector3(pitch, yaw, 0.0)
		swamp_root.add_child(plank_holder)

		# Lebar 2.75m dan overlap 0.35m agar tidak ada celah atau sudut tajam penghalang langkah
		_spawn_box(plank_holder, "Deck", Vector3.ZERO, Vector3(2.75, deck_thickness, seg_len + 0.35), wood_mat, true)

		# Tiang pancang bawah + pagar samping hanya di bagian tengah (bukan di ramp masuk/keluar)
		if idx > 0 and idx < bridge_pts.size() - 2 and idx % 3 == 0:
			for sx: float in [-1.25, 1.25]:
				_spawn_box(plank_holder, "Post_%s" % ("L" if sx < 0.0 else "R"), Vector3(sx, 0.05, 0.0), Vector3(0.15, 1.65, 0.15), bark_mat, false)

	# Pohon-pohon mati (snag) mencuat dari air rawa di kiri & kanan jembatan
	for s_i: int in range(18):
		var sz: float = -44.0 + float(s_i) * 5.6
		var side: float = 1.0 if (s_i % 2 == 0) else -1.0
		var sx: float = TerrainBuilder.ch2_trail_x(sz) + side * (5.5 + float((s_i * 7) % 11))
		var snag_mi: MeshInstance3D = MeshInstance3D.new()
		var sc: CylinderMesh = CylinderMesh.new()
		sc.top_radius = 0.10
		sc.bottom_radius = 0.34
		sc.height = 4.2 + float(s_i % 4) * 1.4
		sc.radial_segments = 7
		snag_mi.mesh = sc
		snag_mi.position = Vector3(sx, sc.height * 0.42 - 0.55, sz)
		snag_mi.rotation = Vector3(float(s_i % 3 - 1) * 0.12, float(s_i) * 0.9, side * 0.10)
		snag_mi.material_override = bark_mat
		swamp_root.add_child(snag_mi)

	# Perahu kayu tua karam setengah tenggelam di rawa + jejak tas/lentera Pak Darma dekat Repeater HT
	var boat1_x: float = TerrainBuilder.ch2_trail_x(-14.0) - 5.2
	_try_spawn_glb(swamp_root, "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", Vector3(boat1_x, -0.46, -14.0), Vector3(1.05, 1.05, 1.05), 0.58)
	var boat2_x: float = TerrainBuilder.ch2_trail_x(34.0) + 5.8
	_try_spawn_glb(swamp_root, "res://assets/models/props_ch2/ch2_old_wooden_boat.glb", Vector3(boat2_x, -0.48, 34.0), Vector3(0.95, 0.95, 0.95), -0.92)
	var r_pack_x: float = TerrainBuilder.ch2_trail_x(24.0) + 3.25
	var r_pack_y: float = TerrainBuilder.height_at(r_pack_x, 24.0, true)
	_try_spawn_glb(swamp_root, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(r_pack_x, r_pack_y + 0.02, 23.4), Vector3(1.20, 1.20, 1.20), -0.45)
	_try_spawn_glb(swamp_root, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(r_pack_x - 0.85, r_pack_y + 0.02, 24.55), Vector3(1.25, 1.25, 1.25), 1.1)
	for sn_sw: Node in swamp_root.get_children():
		if sn_sw.name != "SwampWaterPlane":
			ChapterHelpers.apply_prop_cull(sn_sw, 54.0, 1.35, 26.0)


static func _build_rimba_pembalak_props(parent: Node3D, bark_mat: Material, wood_mat: Material) -> void:
	# Bioma 3 (Kiri): Rimba Pembalak — hutan gundul penuh tunggul tebangan, tumpukan kayu, & camp pembalak kosong
	var log_root: Node3D = Node3D.new()
	log_root.name = "RimbaPembalakGundul"
	parent.add_child(log_root)

	var cut_wood_mat: StandardMaterial3D = StandardMaterial3D.new()
	cut_wood_mat.albedo_color = Color(0.76, 0.62, 0.44)
	cut_wood_mat.roughness = 0.88

	var tarp_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/camp_tarp.png", Color(0.78, 0.82, 0.80), 0.86, 0.55)
	tarp_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# 1. Hamparan 42 tunggul pohon bekas tebangan liar + gelondongan kayu tumbang
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 99417
	for st_i: int in range(42):
		var wz: float = rng.randf_range(-44.0, 50.0)
		var tx: float = TerrainBuilder.ch2_trail_x(wz)
		var side: float = -1.0 if (st_i % 2 == 0) else 1.0
		var wx: float = tx + side * rng.randf_range(3.6, 26.0)
		if Vector2(wx - (TerrainBuilder.ch2_trail_x(-6.0) + 9.5), wz + 6.0).length() < 9.5:
			continue
		var wy: float = TerrainBuilder.height_at(wx, wz, true)
		var rad: float = rng.randf_range(0.32, 0.68)
		var h: float = rng.randf_range(0.45, 0.95)
		var stump: MeshInstance3D = MeshInstance3D.new()
		var sc: CylinderMesh = CylinderMesh.new()
		sc.top_radius = rad * 0.92
		sc.bottom_radius = rad * 1.16
		sc.height = h
		sc.radial_segments = 9
		stump.mesh = sc
		stump.position = Vector3(wx, wy + h * 0.42, wz)
		stump.material_override = bark_mat
		log_root.add_child(stump)

		var cap: MeshInstance3D = MeshInstance3D.new()
		var cc: CylinderMesh = CylinderMesh.new()
		cc.top_radius = rad * 0.88
		cc.bottom_radius = rad * 0.88
		cc.height = 0.04
		cc.radial_segments = 9
		cap.mesh = cc
		cap.position = Vector3(wx, wy + h * 0.92, wz)
		cap.material_override = cut_wood_mat
		log_root.add_child(cap)

		if st_i % 3 == 0:
			var felled: MeshInstance3D = MeshInstance3D.new()
			var fc: CylinderMesh = CylinderMesh.new()
			fc.top_radius = rad * 0.72
			fc.bottom_radius = rad * 0.88
			fc.height = rng.randf_range(3.6, 6.2)
			fc.radial_segments = 8
			felled.mesh = fc
			felled.position = Vector3(wx + side * 2.2, wy + rad * 0.72, wz + 1.2)
			felled.rotation = Vector3(0.0, rng.randf_range(0.0, TAU), PI * 0.5)
			felled.material_override = bark_mat
			log_root.add_child(felled)

	# 2. Camp Pembalak yang Sudah Dikosongkan di samping jalur (z = -6.0)
	var camp_x: float = TerrainBuilder.ch2_trail_x(-6.0) + 9.5
	var camp_z: float = -6.0
	var camp_y: float = TerrainBuilder.height_at(camp_x, camp_z, true)
	var camp: Node3D = Node3D.new()
	camp.name = "AbandonedLoggerCamp"
	camp.position = Vector3(camp_x, camp_y, camp_z)
	log_root.add_child(camp)

	# 2 Tenda terpal pembalak lapuk (A-frame dengan tekstur Gemini camp_tarp.png)
	var tent_offsets: Array = [
		[Vector3(-2.6, 0.0, -3.2), 0.25],
		[Vector3(3.0, 0.0, 2.8), -0.45],
	]
	for t_idx: int in range(tent_offsets.size()):
		var t_pos: Vector3 = tent_offsets[t_idx][0] as Vector3
		var t_rot: float = float(tent_offsets[t_idx][1])
		var tent: Node3D = Node3D.new()
		tent.name = "LoggerTent_%d" % t_idx
		tent.position = t_pos
		tent.rotation.y = t_rot
		camp.add_child(tent)

		# Tiang penyangga & balok bubungan
		_spawn_box(tent, "PoleF", Vector3(0.0, 1.15, 1.85), Vector3(0.12, 2.3, 0.12), wood_mat, true)
		_spawn_box(tent, "PoleB", Vector3(0.0, 1.15, -1.85), Vector3(0.12, 2.3, 0.12), wood_mat, true)
		_spawn_box(tent, "Ridge", Vector3(0.0, 2.25, 0.0), Vector3(0.12, 0.12, 3.9), wood_mat, false)

		# Dua sisi atap terpal miring
		var left_tarp: MeshInstance3D = _spawn_box(tent, "TarpL", Vector3(-1.05, 1.25, 0.0), Vector3(2.55, 0.06, 3.95), tarp_mat, true)
		left_tarp.rotation.z = 0.72
		var right_tarp: MeshInstance3D = _spawn_box(tent, "TarpR", Vector3(1.05, 1.25, 0.0), Vector3(2.55, 0.06, 3.95), tarp_mat, true)
		right_tarp.rotation.z = -0.72

	# Tumpukan gelondongan kayu hasil tebangan siap angkut
	for row: int in range(2):
		for col: int in range(4 - row):
			var stack_mi: MeshInstance3D = MeshInstance3D.new()
			var sc: CylinderMesh = CylinderMesh.new()
			sc.top_radius = 0.28
			sc.bottom_radius = 0.30
			sc.height = 4.6
			sc.radial_segments = 8
			stack_mi.mesh = sc
			stack_mi.position = Vector3(-4.2 + float(col) * 0.62 + float(row) * 0.31, 0.30 + float(row) * 0.52, 3.6)
			stack_mi.rotation.x = PI * 0.5
			stack_mi.material_override = bark_mat
			camp.add_child(stack_mi)

	# Detail Camp Pembalak Ditinggal Kabur (model 3D Blender: api unggun + teko jelaga, peti alat & tali, meja makan terbalik, gergaji mesin, jeriken)
	if not _try_spawn_glb(camp, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(2.2, 0.0, -2.5), Vector3(1.05, 1.05, 1.05), 0.28):
		_spawn_box(camp, "SupplyCrate1", Vector3(2.2, 0.42, -2.5), Vector3(1.05, 0.84, 0.85), wood_mat, true)
	_spawn_invisible_collider(camp, "ToolCrateCol", Vector3(2.2, 0.38, -2.5), Vector3(1.0, 0.76, 0.74))
	if not _try_spawn_glb(camp, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(1.65, 0.0, 0.85), Vector3(1.10, 1.10, 1.10), -0.52):
		_spawn_box(camp, "SupplyCrate2", Vector3(1.65, 0.35, 0.85), Vector3(0.75, 0.70, 0.75), wood_mat, true)
	_spawn_invisible_collider(camp, "MealCrateCol", Vector3(1.65, 0.28, 0.85), Vector3(0.84, 0.56, 0.62))
	_try_spawn_glb(camp, "res://assets/models/props_ch2/ch2_chainsaw_vintage.glb", Vector3(-1.95, 0.02, 2.05), Vector3(1.18, 1.18, 1.18), 0.92)
	_try_spawn_glb(camp, "res://assets/models/fuel_jerrycan.glb", Vector3(3.15, 0.0, -1.75), Vector3(1.05, 1.05, 1.05), -0.75)
	_try_spawn_glb(camp, "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(-1.85, 0.0, -1.55), Vector3(1.12, 1.12, 1.12), 1.45)

	if not _try_spawn_glb(camp, "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(0.0, 0.0, 0.0), Vector3(1.08, 1.08, 1.08), 0.35):
		var ash_mat: StandardMaterial3D = StandardMaterial3D.new()
		ash_mat.albedo_color = Color(0.10, 0.09, 0.09)
		ash_mat.roughness = 0.96
		var fire_pit: MeshInstance3D = MeshInstance3D.new()
		var fp_c: CylinderMesh = CylinderMesh.new()
		fp_c.top_radius = 0.85
		fp_c.bottom_radius = 0.95
		fp_c.height = 0.16
		fp_c.radial_segments = 10
		fire_pit.mesh = fp_c
		fire_pit.position = Vector3(0.0, 0.08, 0.0)
		fire_pit.material_override = ash_mat
		camp.add_child(fire_pit)
	ChapterHelpers.apply_prop_cull(log_root, 54.0, 1.35, 26.0)



static func _cave_rock_noise(wx: float, wz: float, theta: float) -> float:
	return (
		sin(wx * 0.68 + wz * 0.54 + theta * 2.1) * 0.24
		+ cos(wx * 1.35 - wz * 1.12 + theta * 3.7) * 0.14
		+ sin(wx * 2.15 + wz * 1.95 - theta * 5.0) * 0.07
	)


static func _append_cave_tube_segment(
	st: SurfaceTool,
	pts: Array[Vector2],
	cave_y: float,
	half_w: float,
	ceil_h: float,
	seal_end: bool
) -> void:
	# Subdivide polyline agar kelokan lorong gua terasa organik dan melengkung mulus
	var dense: Array[Vector2] = []
	for pi: int in range(pts.size() - 1):
		var a: Vector2 = pts[pi]
		var b: Vector2 = pts[pi + 1]
		var seg_d: float = a.distance_to(b)
		var sub: int = maxi(2, int(ceil(seg_d / 1.55)))
		for si: int in range(sub):
			dense.append(a.lerp(b, float(si) / float(sub)))
	dense.append(pts[pts.size() - 1])

	var ring_segs: int = 14
	var rings: Array = []
	var n_pts: int = dense.size()
	for i: int in range(n_pts):
		var c: Vector2 = dense[i]
		var fwd: Vector2
		if i == 0:
			fwd = (dense[1] - dense[0]).normalized()
		elif i == n_pts - 1:
			fwd = (dense[n_pts - 1] - dense[n_pts - 2]).normalized()
		else:
			fwd = (dense[i + 1] - dense[i - 1]).normalized()
		var right: Vector2 = Vector2(-fwd.y, fwd.x)
		var ring: Array[Vector3] = []
		for k: int in range(ring_segs + 1):
			var t_ang: float = float(k) / float(ring_segs)
			var theta: float = t_ang * PI
			var s_th: float = sin(theta)
			var c_th: float = cos(theta)
			var base_x: float = c.x + right.x * (c_th * half_w)
			var base_z: float = c.y + right.y * (c_th * half_w)
			var rn: float = _cave_rock_noise(base_x, base_z, theta) * s_th
			# Lengkungan tidak bulat sempurna: bahu batu agak melebar, puncak langit-langit rendah bergelombang
			var local_w: float = half_w + rn * 0.85 + sin(theta * 2.0) * 0.14
			var local_h: float = ceil_h + rn * 0.72
			var wx: float = c.x + right.x * (c_th * local_w)
			var wz: float = c.y + right.y * (c_th * local_w)
			var wy: float = (cave_y - 0.22) if (k == 0 or k == ring_segs) else (cave_y + maxf(0.15, s_th * local_h))
			ring.append(Vector3(wx, wy, wz))
		rings.append(ring)

	for i: int in range(n_pts - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for k: int in range(ring_segs):
			var v00: Vector3 = r0[k]
			var v01: Vector3 = r0[k + 1]
			var v10: Vector3 = r1[k]
			var v11: Vector3 = r1[k + 1]
			st.add_vertex(v00)
			st.add_vertex(v01)
			st.add_vertex(v11)
			st.add_vertex(v00)
			st.add_vertex(v11)
			st.add_vertex(v10)

	if seal_end:
		var last_ring: Array = rings[n_pts - 1]
		var end_c: Vector2 = dense[n_pts - 1]
		var end_fwd: Vector2 = (dense[n_pts - 1] - dense[n_pts - 2]).normalized()
		var cap_center: Vector3 = Vector3(end_c.x + end_fwd.x * 0.65, cave_y + ceil_h * 0.42, end_c.y + end_fwd.y * 0.65)
		for k: int in range(ring_segs):
			var va: Vector3 = last_ring[k]
			var vb: Vector3 = last_ring[k + 1]
			st.add_vertex(va)
			st.add_vertex(vb)
			st.add_vertex(cap_center)


static func _append_cave_dome_shell(
	st: SurfaceTool,
	center: Vector2,
	cave_y: float,
	radius: float,
	dome_h: float
) -> void:
	# Kubah ruang persimpangan gua organik dengan 4 bukaan lorong (Selatan -Z, Kiri +X, Tengah +Z, Kanan -X)
	var az_segs: int = 32
	var el_segs: int = 8
	var grid: Array = []
	for ei: int in range(el_segs + 1):
		var el_t: float = float(ei) / float(el_segs)
		var elev: float = el_t * (PI * 0.5)
		var c_el: float = cos(elev)
		var s_el: float = sin(elev)
		var row: Array[Vector3] = []
		for ai: int in range(az_segs + 1):
			var phi: float = (float(ai) / float(az_segs)) * TAU
			var bx: float = center.x + cos(phi) * radius * c_el
			var bz: float = center.y + sin(phi) * radius * c_el
			var rn: float = _cave_rock_noise(bx, bz, phi * 0.5 + elev) * (0.35 + 0.65 * s_el)
			var rr: float = (radius + rn * 0.90) * c_el
			var wx: float = center.x + cos(phi) * rr
			var wz: float = center.y + sin(phi) * rr
			var wy: float = (cave_y - 0.22) if ei == 0 else (cave_y + s_el * (dome_h + rn * 0.75))
			row.append(Vector3(wx, wy, wz))
		grid.append(row)

	# Sudut 4 mulut lorong (atan2(dz, dx)): Kiri +X (0), Tengah +Z (PI/2), Kanan -X (PI), Masuk -Z (3*PI/2)
	var mouth_angles: Array[float] = [0.0, PI * 0.5, PI, PI * 1.5]
	var mouth_half_ang: Array[float] = [0.48, 0.46, 0.48, 0.54]
	for ei: int in range(el_segs):
		var r0: Array = grid[ei]
		var r1: Array = grid[ei + 1]
		var mid_el_frac: float = (float(ei) + 0.5) / float(el_segs)
		for ai: int in range(az_segs):
			var mid_phi: float = ((float(ai) + 0.5) / float(az_segs)) * TAU
			var skip_mouth: bool = false
			if mid_el_frac < 0.62:
				for mi: int in range(4):
					var d_ang: float = absf(wrapf(mid_phi - mouth_angles[mi], -PI, PI))
					if d_ang < mouth_half_ang[mi]:
						skip_mouth = true
						break
			if skip_mouth:
				continue
			var v00: Vector3 = r0[ai]
			var v01: Vector3 = r0[ai + 1]
			var v10: Vector3 = r1[ai]
			var v11: Vector3 = r1[ai + 1]
			st.add_vertex(v00)
			st.add_vertex(v11)
			st.add_vertex(v01)
			st.add_vertex(v00)
			st.add_vertex(v10)
			st.add_vertex(v11)


static func _build_cave_labyrinth(parent: Node3D, cave_y: float, cave_mat: Material) -> void:
	var cave_root: Node3D = Node3D.new()
	cave_root.name = "CaveLabyrinth"
	parent.add_child(cave_root)

	# Material dinding/langit-langit gua organik (double-sided agar luar-dalam solid tanpa celah)
	var shell_mat: Material = cave_mat
	if cave_mat is StandardMaterial3D:
		var sm: StandardMaterial3D = (cave_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		shell_mat = sm

	# 1. Mulut Gua Kapur Alami di z = 81.2 (lengkungan batu rendah & tidak rata, bukan kotak)
	for seg_i: int in range(7):
		var t: float = float(seg_i) / 6.0
		var ang: float = t * PI
		var px: float = cos(ang) * 3.35
		var py: float = cave_y + sin(ang) * 3.25 + 0.35
		_spawn_rock_formation(
			cave_root, "PortalArch_%d" % seg_i,
			Vector3(px, py, 81.4 + sin(float(seg_i) * 1.4) * 0.35),
			Vector3(1.85 + float(seg_i % 2) * 0.35, 1.45, 2.25),
			Vector3(0.12 * float(seg_i % 3 - 1), float(seg_i) * 0.25, ang - PI * 0.5),
			cave_mat, false
		)
	# Tebing batu penutup sisi kiri-kanan mulut gua agar transisi lereng luar ke lorong gua rapat
	_spawn_rock_formation(cave_root, "PortalFlankL", Vector3(6.4, cave_y + 2.2, 82.6), Vector3(5.6, 5.2, 4.2), Vector3(0.0, 0.25, 0.0), cave_mat, true)
	_spawn_rock_formation(cave_root, "PortalFlankR", Vector3(-6.4, cave_y + 2.2, 82.6), Vector3(5.6, 5.2, 4.2), Vector3(0.0, -0.25, 0.0), cave_mat, true)

	# 2. Lantai Batu Gua Solid (menutup seluruh area lorong masuk + persimpangan + 3 cabang)
	_spawn_box(cave_root, "CaveFloor", Vector3(0.0, cave_y - 0.14, 102.0), Vector3(42.0, 0.32, 44.0), cave_mat, true)

	# 3. Cangkang Gua Organik Melengkung (1 ArrayMesh + 1 ConcavePolygonShape3D solid, ceiling rendah 3.05..3.75m!)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# a) Lorong Masuk Berkelok: z = 81.2 -> Ruang Persimpangan (0, 97.6)
	var entry_pts: Array[Vector2] = [
		Vector2(0.0, 81.0),
		Vector2(-0.95, 86.2),
		Vector2(0.65, 91.8),
		Vector2(0.0, 97.8),
	]
	_append_cave_tube_segment(st, entry_pts, cave_y, 2.65, 3.35, false)

	# b) Ruang Persimpangan Gua (Kubah Organik di pusat (0.0, 102.5), tinggi 3.75m)
	_append_cave_dome_shell(st, Vector2(0.0, 102.5), cave_y, 5.35, 3.75)

	# c) Cabang KIRI (+X, Lorong Sesajen / Buntu): (4.7, 102.5) -> (16.4, 106.2)
	var left_pts: Array[Vector2] = [
		Vector2(4.6, 102.5),
		Vector2(9.6, 103.6),
		Vector2(16.4, 106.2),
	]
	_append_cave_tube_segment(st, left_pts, cave_y, 2.20, 3.05, true)

	# d) Cabang TENGAH (+Z, Lorong Rembesan Air / Buntu): (0.0, 107.2) -> (-0.6, 119.2)
	var mid_pts: Array[Vector2] = [
		Vector2(0.0, 107.1),
		Vector2(0.85, 113.0),
		Vector2(-0.6, 119.2),
	]
	_append_cave_tube_segment(st, mid_pts, cave_y, 2.20, 3.00, true)

	# e) Cabang KANAN (-X, Lorong Angin -> Celah Keluar Dukuh Sela!): (-4.7, 102.5) -> (-16.6, 109.0)
	var right_pts: Array[Vector2] = [
		Vector2(-4.6, 102.5),
		Vector2(-10.2, 104.8),
		Vector2(-16.6, 109.0),
	]
	_append_cave_tube_segment(st, right_pts, cave_y, 2.25, 3.15, true)

	st.generate_normals()
	var cave_mesh: ArrayMesh = st.commit()
	var shell_body: StaticBody3D = StaticBody3D.new()
	shell_body.name = "OrganicCaveShell"
	shell_body.collision_layer = 1
	shell_body.collision_mask = 0
	var shell_mi: MeshInstance3D = MeshInstance3D.new()
	shell_mi.name = "OrganicCaveMesh"
	shell_mi.mesh = cave_mesh
	shell_mi.material_override = shell_mat
	shell_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell_body.add_child(shell_mi)
	var shell_cs: CollisionShape3D = CollisionShape3D.new()
	shell_cs.shape = cave_mesh.create_trimesh_shape()
	shell_body.add_child(shell_cs)
	cave_root.add_child(shell_body)

	# 4. Batuan Random di Langit-Langit & Tonjolan Dinding Atas agar lengkungan tidak pernah terlihat mulus/buatan
	var overhead_rocks: Array = [
		[Vector3(-0.6, cave_y + 3.05, 84.5), Vector3(1.85, 0.78, 1.55), Vector3(0.18, 0.4, -0.22)],
		[Vector3(0.8, cave_y + 2.98, 88.8), Vector3(1.65, 0.72, 1.75), Vector3(-0.14, 1.1, 0.20)],
		[Vector3(-0.9, cave_y + 3.02, 93.8), Vector3(1.90, 0.76, 1.60), Vector3(0.22, 0.7, -0.15)],
		[Vector3(1.8, cave_y + 3.35, 100.5), Vector3(2.20, 0.85, 1.80), Vector3(-0.16, 0.5, 0.24)],
		[Vector3(-2.1, cave_y + 3.30, 104.2), Vector3(2.10, 0.82, 1.95), Vector3(0.15, 1.3, -0.18)],
		[Vector3(0.2, cave_y + 3.45, 102.5), Vector3(1.95, 0.72, 1.85), Vector3(-0.12, 2.1, 0.14)],
		[Vector3(7.4, cave_y + 2.85, 103.1), Vector3(1.55, 0.68, 1.45), Vector3(0.20, 0.6, 0.18)],
		[Vector3(12.6, cave_y + 2.80, 104.8), Vector3(1.70, 0.72, 1.55), Vector3(-0.18, 1.4, -0.16)],
		[Vector3(0.4, cave_y + 2.82, 110.2), Vector3(1.60, 0.68, 1.50), Vector3(0.16, 0.9, -0.22)],
		[Vector3(-0.3, cave_y + 2.78, 115.6), Vector3(1.75, 0.74, 1.55), Vector3(-0.20, 1.8, 0.16)],
		[Vector3(-7.6, cave_y + 2.92, 103.6), Vector3(1.65, 0.70, 1.50), Vector3(0.15, 0.8, 0.20)],
		[Vector3(-12.8, cave_y + 2.88, 106.8), Vector3(1.75, 0.74, 1.60), Vector3(-0.18, 1.5, -0.18)],
	]
	for ri: int in range(overhead_rocks.size()):
		var rd: Array = overhead_rocks[ri]
		_spawn_rock_formation(cave_root, "CeilingRock_%d" % ri, rd[0] as Vector3, rd[1] as Vector3, rd[2] as Vector3, cave_mat, false)

	# Stalaktit & stalagmit organik di tepi lorong (aman dari jalur tengah agar pemain tidak tersangkut)
	var stal_spots: Array[Vector3] = [
		Vector3(-2.1, cave_y, 85.0),
		Vector3(2.0, cave_y, 90.0),
		Vector3(-2.0, cave_y, 95.5),
		Vector3(3.6, cave_y, 99.6),
		Vector3(-3.6, cave_y, 99.8),
		Vector3(3.4, cave_y, 105.6),
		Vector3(-3.4, cave_y, 105.6),
		Vector3(11.4, cave_y, 102.3),
		Vector3(1.7, cave_y, 111.2),
		Vector3(-1.5, cave_y, 116.0),
		Vector3(-8.8, cave_y, 106.0),
		Vector3(-13.4, cave_y, 105.6),
	]
	for si: int in range(stal_spots.size()):
		var sp: Vector3 = stal_spots[si]
		var st_mi: MeshInstance3D = MeshInstance3D.new()
		st_mi.name = "Stalagmite_%d" % si
		var cone: CylinderMesh = CylinderMesh.new()
		cone.top_radius = 0.05
		cone.bottom_radius = 0.28 + float(si % 3) * 0.09
		cone.height = 0.95 + float(si % 3) * 0.35
		cone.radial_segments = 7
		st_mi.mesh = cone
		st_mi.position = sp + Vector3(0.0, cone.height * 0.44, 0.0)
		st_mi.material_override = cave_mat
		cave_root.add_child(st_mi)

		var top_mi: MeshInstance3D = MeshInstance3D.new()
		top_mi.name = "Stalactite_%d" % si
		var tcone: CylinderMesh = CylinderMesh.new()
		tcone.top_radius = 0.24
		tcone.bottom_radius = 0.04
		tcone.height = 0.75 + float((si + 1) % 3) * 0.28
		tcone.radial_segments = 7
		top_mi.mesh = tcone
		top_mi.position = sp + Vector3(0.12, 2.95 - tcone.height * 0.45, -0.12)
		top_mi.material_override = cave_mat
		cave_root.add_child(top_mi)

	# 5. Pusat Persimpangan Gua (0.0, 102.5): Batu Petilasan Rendah + Buku Log & Petunjuk Terakhir Pak Darma
	_spawn_rock_formation(cave_root, "CaveAltar", Vector3(0.0, cave_y + 0.42, 102.5), Vector3(1.85, 0.88, 1.35), Vector3(0.0, 0.08, 0.0), cave_mat, true)
	var final_log_it: Interactable = _spawn_interactable(
		parent, "FinalLogObj", "Ambil Buku Log Terakhir Pak Darma", "ch2_final_log",
		Vector3(0.0, cave_y + 0.98, 102.5), Vector3(0.65, 0.25, 0.5),
		Color(0.84, 0.66, 0.34), "res://assets/models/darma_logbook.glb", true, true
	)
	final_log_it.interact_radius = 4.2
	_try_spawn_glb(cave_root, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(1.35, cave_y + 0.02, 101.9), Vector3(1.12, 1.12, 1.12), -0.65)

	# 6. Penanda Visual 3 Cabang Gua sesuai Petunjuk Pak Darma:
	# a) Cabang KIRI (+X) = Lorong Sesajen (BUNTU runtuhan batu)
	_try_spawn_glb(cave_root, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(5.3, cave_y, 101.4), Vector3(0.95, 0.95, 0.95), -0.45)
	_try_spawn_glb(cave_root, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(5.6, cave_y + 0.02, 102.8), Vector3(1.20, 1.20, 1.20), 0.3)
	_spawn_rock_formation(cave_root, "CaveDeadEndLeft", Vector3(16.0, cave_y + 1.15, 106.1), Vector3(2.8, 2.7, 3.6), Vector3(0.1, 0.3, -0.15), cave_mat, true)

	# b) Cabang TENGAH (+Z) = Lorong Rembesan Air (BUNTU dinding kapur)
	var puddle_mi: MeshInstance3D = MeshInstance3D.new()
	puddle_mi.name = "CaveCenterSeepagePuddle"
	var puddle_cm: CylinderMesh = CylinderMesh.new()
	puddle_cm.top_radius = 1.65
	puddle_cm.bottom_radius = 1.65
	puddle_cm.height = 0.04
	puddle_cm.radial_segments = 14
	puddle_mi.mesh = puddle_cm
	puddle_mi.position = Vector3(0.2, cave_y + 0.03, 109.6)
	var puddle_mat: StandardMaterial3D = StandardMaterial3D.new()
	puddle_mat.albedo_color = Color(0.06, 0.09, 0.10, 0.92)
	puddle_mat.roughness = 0.28
	puddle_mat.metallic = 0.0
	puddle_mat.specular = 0.32
	puddle_mi.material_override = puddle_mat
	cave_root.add_child(puddle_mi)
	_spawn_rock_formation(cave_root, "CaveDeadEndCenter", Vector3(-0.6, cave_y + 1.15, 118.8), Vector3(3.8, 2.7, 2.4), Vector3(-0.1, 0.2, 0.12), cave_mat, true)

	# c) Cabang KANAN (-X) = Lorong Angin bertanda lentera pecah & kain merah Pak Darma -> Celah Keluar Dukuh Sela!
	_try_spawn_glb(cave_root, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-4.9, cave_y + 0.02, 101.6), Vector3(1.22, 1.22, 1.22), 0.75)
	var stake_mat: StandardMaterial3D = StandardMaterial3D.new()
	stake_mat.albedo_color = Color(0.28, 0.19, 0.12)
	stake_mat.roughness = 0.90
	var cloth_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.58, 0.13, 0.11)
	cloth_mat.roughness = 0.88
	_spawn_box(cave_root, "DarmaBranchStake", Vector3(-5.25, cave_y + 0.48, 103.55), Vector3(0.09, 0.96, 0.09), stake_mat, false)
	_spawn_box(cave_root, "DarmaRedClothMarker", Vector3(-5.25, cave_y + 0.80, 103.55), Vector3(0.24, 0.14, 0.12), cloth_mat, false)
	# Celah tebing sempit dengan rembesan cahaya bulan/kabut luar yang tipis di ujung cabang kanan
	var sela_light: OmniLight3D = OmniLight3D.new()
	sela_light.name = "CaveExitSelaLight"
	sela_light.position = Vector3(-15.2, cave_y + 1.55, 108.6)
	sela_light.light_color = Color(0.58, 0.65, 0.72)
	sela_light.light_energy = 0.72
	sela_light.omni_range = 6.5
	sela_light.shadow_enabled = false
	cave_root.add_child(sela_light)
	var sela_exit_it: Interactable = _spawn_invisible_interactable(
		parent, "CaveExitToSela", "Keluar Celah Gua Menuju Dukuh Sela", "ch2_cave_exit_sela",
		Vector3(-15.4, cave_y + 1.15, 108.7), Vector3(2.8, 2.4, 2.8), false, false
	)
	sela_exit_it.interact_radius = 4.0

	ChapterHelpers.apply_prop_cull(cave_root, 52.0, 1.30, 26.0)

static func _spawn_cave_wall(
	parent: Node3D,
	node_name: String,
	center: Vector3,
	size: Vector3,
	mat: Material,
	along_z: bool
) -> void:
	# 1) Inti dinding + StaticBody3D UNSCALED 1:1 -> 100% solid & tidak pernah bisa ditembus!
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)

	var core_mi: MeshInstance3D = MeshInstance3D.new()
	var core_bm: BoxMesh = BoxMesh.new()
	core_bm.size = size
	core_mi.mesh = core_bm
	core_mi.material_override = mat
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(core_mi)

	# 2) Tonjolan batu organik di sepanjang permukaan dinding agar terasa seperti gua alami (bukan tembok kotak rata)
	var span: float = size.z if along_z else size.x
	var bulge_count: int = clampi(int(span / 4.2), 2, 7)
	for bi: int in range(bulge_count):
		var frac: float = (float(bi) + 0.5) / float(bulge_count) - 0.5
		var offset_along: float = frac * (span * 0.86)
		var side_sign: float = 1.0 if (bi % 2 == 0) else -1.0
		var bulge_mi: MeshInstance3D = MeshInstance3D.new()
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = 0.52
		sp.height = 1.04
		sp.radial_segments = 8
		sp.rings = 5
		bulge_mi.mesh = sp
		if along_z:
			bulge_mi.position = Vector3(side_sign * (size.x * 0.36), -0.4 + float(bi % 3) * 0.45, offset_along)
			bulge_mi.scale = Vector3(size.x * 0.82, size.y * 0.92, 3.4)
		else:
			bulge_mi.position = Vector3(offset_along, -0.4 + float(bi % 3) * 0.45, side_sign * (size.z * 0.36))
			bulge_mi.scale = Vector3(3.4, size.y * 0.92, size.z * 0.82)
		bulge_mi.material_override = mat
		bulge_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(bulge_mi)

	parent.add_child(body)


static func _spawn_rock_formation(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	rot_rad: Vector3,
	mat: Material,
	with_collision: bool
) -> Node3D:
	# Wrapper unscaled agar StaticBody3D tidak pernah mewarisi non-uniform scale dari MeshInstance3D!
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation = rot_rad

	var mi: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.58
	sphere.height = 1.16
	sphere.radial_segments = 10
	sphere.rings = 6
	mi.mesh = sphere
	mi.scale = size
	mi.material_override = mat
	holder.add_child(mi)

	if with_collision:
		var body: StaticBody3D = StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs: CollisionShape3D = CollisionShape3D.new()
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = Vector3(size.x * 0.88, size.y * 0.94, size.z * 0.88)
		cs.shape = shape
		body.add_child(cs)
		holder.add_child(body)

	parent.add_child(holder)
	return holder


# Semua Mini Boss 3 Bioma Bab 2 memakai model realistis awal (creepy_monster.glb) dengan skin berbeda per bioma
const CH2_MINIBOSS_MODEL_PATHS: Dictionary = {
	1: "",
	2: "",
	3: "",
}
const CH2_MINIBOSS_GORE_TEXTURES: Dictionary = {
	1: "res://assets/textures/monsters/miniboss_jurang_akar_gore.jpg",
	2: "res://assets/textures/monsters/miniboss_rawa_kabut_gore.jpg",
	3: "res://assets/textures/monsters/miniboss_rimba_pembalak_gore.jpg",
}
const CH2_MINIBOSS_SKIN_TINTS: Dictionary = {
	"res://assets/textures/monsters/miniboss_jurang_akar_gore.jpg": Color(0.92, 0.80, 0.74),
	"res://assets/textures/monsters/miniboss_rawa_kabut_gore.jpg": Color(0.76, 0.86, 0.78),
	"res://assets/textures/monsters/miniboss_rimba_pembalak_gore.jpg": Color(0.78, 0.70, 0.66),
}
static var _monster_scene_cache: Dictionary = {}
static var _monster_gore_mat_cache: Dictionary = {}


static func prewarm_ch2_monster_assets(zone_i: int = 0) -> void:
	var base_glb: String = "res://assets/models/creepy_monster.glb"
	if not _monster_scene_cache.has(base_glb) and ResourceLoader.exists(base_glb):
		var ps: PackedScene = ResourceLoader.load(base_glb) as PackedScene
		if ps != null:
			_monster_scene_cache[base_glb] = ps
	var custom_glb: String = str(CH2_MINIBOSS_MODEL_PATHS.get(zone_i, ""))
	if not custom_glb.is_empty() and not _monster_scene_cache.has(custom_glb) and ResourceLoader.exists(custom_glb):
		var ps2: PackedScene = ResourceLoader.load(custom_glb) as PackedScene
		if ps2 != null:
			_monster_scene_cache[custom_glb] = ps2
	var gore_path: String = str(CH2_MINIBOSS_GORE_TEXTURES.get(zone_i, ""))
	if not gore_path.is_empty() and ResourceLoader.exists(gore_path):
		ResourceLoader.load(gore_path)


static func spawn_creepy_monster(parent: Node3D, node_name: String, pos: Vector3, rot_y_rad: float = 0.0, anim_name: String = "idle", scale_mult: float = 1.05, custom_glb_path: String = "", albedo_tex_override: String = "") -> Dictionary:
	var holder: Node3D = Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation.y = rot_y_rad
	if parent != null:
		parent.add_child(holder)
	var glb_path: String = custom_glb_path if (not custom_glb_path.is_empty() and (_monster_scene_cache.has(custom_glb_path) or ResourceLoader.exists(custom_glb_path))) else "res://assets/models/creepy_monster.glb"
	var override_tex: Texture2D = null
	if not albedo_tex_override.is_empty() and ResourceLoader.exists(albedo_tex_override):
		override_tex = ResourceLoader.load(albedo_tex_override) as Texture2D
	var ap: AnimationPlayer = null
	var packed: PackedScene = _monster_scene_cache.get(glb_path, null) as PackedScene
	if packed == null and ResourceLoader.exists(glb_path):
		packed = ResourceLoader.load(glb_path) as PackedScene
		if packed != null:
			_monster_scene_cache[glb_path] = packed
	if packed != null:
		if true:
			var inst: Node3D = packed.instantiate() as Node3D
			if inst != null:
				inst.name = "CreepyMonsterModel"
				inst.scale = Vector3(scale_mult, scale_mult, scale_mult)
				holder.add_child(inst)
				var stack: Array[Node] = [inst]
				while not stack.is_empty():
					var cur: Node = stack.pop_back()
					if cur is MeshInstance3D:
						var mi: MeshInstance3D = cur as MeshInstance3D
						mi.extra_cull_margin = 6.0
						mi.ignore_occlusion_culling = true
						if override_tex != null and mi.mesh != null:
							var sc: int = mi.mesh.get_surface_count()
							for si: int in range(sc):
								var cache_k: String = "%s|%d" % [albedo_tex_override, si]
								var gore_m: StandardMaterial3D = _monster_gore_mat_cache.get(cache_k, null) as StandardMaterial3D
								if gore_m == null:
									var base_m: Material = mi.get_active_material(si)
									if base_m is StandardMaterial3D:
										gore_m = (base_m as StandardMaterial3D).duplicate() as StandardMaterial3D
									else:
										gore_m = StandardMaterial3D.new()
									gore_m.albedo_texture = override_tex
									gore_m.albedo_color = CH2_MINIBOSS_SKIN_TINTS.get(albedo_tex_override, Color.WHITE) as Color
									gore_m.roughness = 0.74
									_monster_gore_mat_cache[cache_k] = gore_m
								mi.set_surface_override_material(si, gore_m)
					for ch: Node in cur.get_children():
						stack.append(ch)
				ap = _find_animation_player(inst)
				if ap != null:
					play_npc_animation(ap, anim_name)
	return {"node": holder, "anim": ap}


static func create_night_stalker() -> Node3D:
	var m_res: Dictionary = spawn_creepy_monster(null, "NightGrassStalker", Vector3(0.0, -50.0, 0.0), 0.0, "scream", 1.12)
	var stalker: Node3D = m_res.get("node", null) as Node3D
	if stalker == null or stalker.get_child_count() == 0:
		stalker = _build_cave_guardian(Vector3(0.0, -50.0, 0.0))
		stalker.name = "NightGrassStalker"
	var face_light: OmniLight3D = OmniLight3D.new()
	face_light.name = "JumpscareFaceLight"
	face_light.position = Vector3(0.0, 1.68, 0.78)
	face_light.light_color = Color(0.95, 0.25, 0.18)
	face_light.light_energy = 2.6
	face_light.omni_range = 4.5
	face_light.shadow_enabled = false
	face_light.visible = false
	stalker.add_child(face_light)
	# Hentikan animasi skeleton saat tersembunyi agar tidak membebani CPU tiap frame di semua bab
	var st_ap: AnimationPlayer = m_res.get("anim", null) as AnimationPlayer
	if st_ap != null and is_instance_valid(st_ap):
		st_ap.stop()
	stalker.visible = false
	return stalker


static func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for c: Node in root.get_children():
		var found: Skeleton3D = _find_skeleton(c)
		if found != null:
			return found
	return null


static func _apply_backpack_texture(root: Node, tex_path: String) -> void:
	if root == null or not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
	if tex == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi: MeshInstance3D = n as MeshInstance3D
			var sc: int = mi.get_surface_override_material_count()
			for si: int in range(sc):
				var base_m: Material = mi.get_active_material(si)
				var sm: StandardMaterial3D = null
				if base_m is StandardMaterial3D:
					sm = (base_m as StandardMaterial3D).duplicate() as StandardMaterial3D
				else:
					sm = StandardMaterial3D.new()
				sm.albedo_texture = tex
				sm.albedo_color = Color.WHITE
				sm.roughness = 0.86
				mi.set_surface_override_material(si, sm)
		for ch: Node in n.get_children():
			stack.append(ch)


static func attach_backpack_to_character(character_root: Node3D, fps_body_layer: bool = false, tex_path: String = "res://assets/textures/bima_backpack.png") -> Node3D:
	if character_root == null or not is_instance_valid(character_root):
		_apply_backpack_texture(null, tex_path)
		return null
	var glb_path: String = "res://assets/models/bima_backpack.glb"
	if not ResourceLoader.exists(glb_path):
		return null
	var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
	if packed == null:
		return null
	var skel: Skeleton3D = _find_skeleton(character_root)
	if skel == null:
		return null

	var spine_name: String = ""
	for preferred: String in ["spine2", "spine1", "spine"]:
		for bi: int in range(skel.get_bone_count()):
			var bname: String = skel.get_bone_name(bi)
			if bname.to_lower().contains(preferred):
				spine_name = bname
				break
		if not spine_name.is_empty():
			break
	if spine_name.is_empty():
		return null

	var acc_scale: Vector3 = Vector3.ONE
	var walk: Node = skel
	while walk != null and walk != character_root:
		if walk is Node3D:
			var n3: Node3D = walk as Node3D
			acc_scale *= n3.scale
		walk = walk.get_parent()
	var inv_scale: Vector3 = Vector3(
		1.0 / maxf(absf(acc_scale.x), 0.0001),
		1.0 / maxf(absf(acc_scale.y), 0.0001),
		1.0 / maxf(absf(acc_scale.z), 0.0001)
	)

	var old_att: Node = skel.get_node_or_null("BackpackBoneAttachment")
	if old_att != null:
		old_att.queue_free()

	var att: BoneAttachment3D = BoneAttachment3D.new()
	att.name = "BackpackBoneAttachment"
	att.bone_name = spine_name
	skel.add_child(att)

	var norm_node: Node3D = Node3D.new()
	norm_node.name = "BackpackScaleNormalizer"
	norm_node.scale = inv_scale
	att.add_child(norm_node)

	var bag_inst: Node3D = packed.instantiate() as Node3D
	if bag_inst == null:
		return null
	bag_inst.name = "WornBackpackModel"
	bag_inst.position = Vector3(0.0, -0.22, -0.16)
	bag_inst.rotation_degrees = Vector3(6.0, 0.0, 0.0)
	bag_inst.scale = Vector3(0.92, 0.92, 0.92)
	norm_node.add_child(bag_inst)

	if fps_body_layer:
		var stack: Array[Node] = [bag_inst]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D:
				(cur as MeshInstance3D).layers = 2
			for ch: Node in cur.get_children():
				stack.append(ch)
	return bag_inst


static func _build_cave_guardian(start_pos: Vector3) -> Node3D:
	# Penunggu Gua bermata merah berjubah gelap compang-camping bertekstur Gemini (guardian_cloak.png)
	var guardian: Node3D = Node3D.new()
	guardian.name = "Ch2Guardian"
	guardian.position = start_pos

	var cloak_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/guardian_cloak.png", Color(0.45, 0.44, 0.46), 0.94, 0.95)
	var void_mat: StandardMaterial3D = StandardMaterial3D.new()
	void_mat.albedo_color = Color(0.015, 0.015, 0.02)
	void_mat.roughness = 0.98

	# Jubah utama mengerucut ke bawah + lapisan mantel bahu
	var robe: MeshInstance3D = MeshInstance3D.new()
	robe.name = "CloakBody"
	var robe_cyl: CylinderMesh = CylinderMesh.new()
	robe_cyl.top_radius = 0.28
	robe_cyl.bottom_radius = 0.62
	robe_cyl.height = 1.95
	robe_cyl.radial_segments = 12
	robe.mesh = robe_cyl
	robe.position = Vector3(0.0, -0.25, 0.0)
	robe.material_override = cloak_mat
	guardian.add_child(robe)

	var mantle: MeshInstance3D = MeshInstance3D.new()
	mantle.name = "CloakMantle"
	var m_sp: SphereMesh = SphereMesh.new()
	m_sp.radius = 0.48
	m_sp.height = 0.68
	m_sp.radial_segments = 10
	m_sp.rings = 6
	mantle.mesh = m_sp
	mantle.position = Vector3(0.0, 0.56, 0.02)
	mantle.scale = Vector3(1.18, 0.82, 0.88)
	mantle.material_override = cloak_mat
	guardian.add_child(mantle)

	# Tudung kepala lancip + wajah gelap kosong di dalamnya
	var hood: MeshInstance3D = MeshInstance3D.new()
	hood.name = "Hood"
	var h_cyl: CylinderMesh = CylinderMesh.new()
	h_cyl.top_radius = 0.05
	h_cyl.bottom_radius = 0.34
	h_cyl.height = 0.64
	h_cyl.radial_segments = 10
	hood.mesh = h_cyl
	hood.position = Vector3(0.0, 1.02, 0.03)
	hood.rotation_degrees.x = -12.0
	hood.material_override = cloak_mat
	guardian.add_child(hood)

	var face_void: MeshInstance3D = MeshInstance3D.new()
	face_void.name = "FaceVoid"
	var f_sp: SphereMesh = SphereMesh.new()
	f_sp.radius = 0.21
	f_sp.height = 0.44
	face_void.mesh = f_sp
	face_void.position = Vector3(0.0, 0.88, -0.10)
	face_void.material_override = void_mat
	guardian.add_child(face_void)

	# Lengan jubah menjuntai agak maju menggapai
	for side_s: float in [-1.0, 1.0]:
		var arm: MeshInstance3D = MeshInstance3D.new()
		arm.name = "Arm_%s" % ("L" if side_s < 0.0 else "R")
		var a_cyl: CylinderMesh = CylinderMesh.new()
		a_cyl.top_radius = 0.11
		a_cyl.bottom_radius = 0.16
		a_cyl.height = 0.92
		a_cyl.radial_segments = 8
		arm.mesh = a_cyl
		arm.position = Vector3(side_s * 0.46, 0.26, -0.22)
		arm.rotation_degrees = Vector3(32.0, 0.0, side_s * 14.0)
		arm.material_override = cloak_mat
		guardian.add_child(arm)

	# Sepasang mata merah menyala tajam + cahaya aura merah
	var eye_mat: StandardMaterial3D = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.08, 0.05)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.06, 0.03)
	eye_mat.emission_energy_multiplier = 6.0
	for ex: float in [-0.085, 0.085]:
		var eye: MeshInstance3D = MeshInstance3D.new()
		var es: SphereMesh = SphereMesh.new()
		es.radius = 0.036
		es.height = 0.052
		eye.mesh = es
		eye.position = Vector3(ex, 0.90, -0.30)
		eye.material_override = eye_mat
		guardian.add_child(eye)

	var eye_light: OmniLight3D = OmniLight3D.new()
	eye_light.name = "GuardianRedAura"
	eye_light.position = Vector3(0.0, 0.90, -0.45)
	eye_light.light_color = Color(1.0, 0.10, 0.06)
	eye_light.light_energy = 1.65
	eye_light.omni_range = 8.0
	eye_light.shadow_enabled = false
	guardian.add_child(eye_light)

	return guardian


static func _build_pitched_roof(
	parent: Node3D,
	base_center: Vector3,
	width: float,
	length: float,
	ridge_height: float,
	roof_mat: Material,
	wood_mat: Material
) -> void:
	# Atap pelana 3D SOLID tebal (genteng tanah liat + papan segitiga gable tertutup penuh + lisplang + bubungan + ventilasi)
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var slope_len: float = sqrt(hw * hw + ridge_height * ridge_height) + 0.35
	var slope_ang: float = atan2(ridge_height, hw)
	var slab_thick: float = 0.20

	var left_slab: MeshInstance3D = _spawn_box(
		parent, "RoofSlabLeft",
		base_center + Vector3(-hw * 0.5, ridge_height * 0.5 + 0.04, 0.0),
		Vector3(slope_len, slab_thick, length + 0.24),
		roof_mat, false
	)
	left_slab.rotation.z = slope_ang

	var right_slab: MeshInstance3D = _spawn_box(
		parent, "RoofSlabRight",
		base_center + Vector3(hw * 0.5, ridge_height * 0.5 + 0.04, 0.0),
		Vector3(slope_len, slab_thick, length + 0.24),
		roof_mat, false
	)
	right_slab.rotation.z = -slope_ang

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g_hw: float = hw - 0.18
	var g_h: float = ridge_height - 0.06
	var g_thick: float = 0.24
	for z_sign: float in [1.0, -1.0]:
		var z_out: float = z_sign * (hl - 0.28)
		var z_in: float = z_out - z_sign * g_thick
		var a_out: Vector3 = Vector3(-g_hw, -0.05, z_out)
		var b_out: Vector3 = Vector3(g_hw, -0.05, z_out)
		var c_out: Vector3 = Vector3(0.0, g_h, z_out)
		var a_in: Vector3 = Vector3(-g_hw, -0.05, z_in)
		var b_in: Vector3 = Vector3(g_hw, -0.05, z_in)
		var c_in: Vector3 = Vector3(0.0, g_h, z_in)
		var tris: Array = [
			[a_out, c_out, b_out, Vector3(0, 0, z_sign)],
			[a_out, b_out, c_out, Vector3(0, 0, -z_sign)],
			[a_in, b_in, c_in, Vector3(0, 0, -z_sign)],
			[a_in, c_in, b_in, Vector3(0, 0, z_sign)],
		]
		for t: Array in tris:
			var n: Vector3 = t[3] as Vector3
			for idx_v: int in range(3):
				var v: Vector3 = t[idx_v] as Vector3
				st.set_normal(n)
				st.set_uv(Vector2(v.x * 0.32, v.y * 0.32))
				st.add_vertex(v)
	st.generate_tangents()
	var gable_mi: MeshInstance3D = MeshInstance3D.new()
	gable_mi.name = "RoofGables"
	gable_mi.position = base_center
	gable_mi.mesh = st.commit()
	gable_mi.material_override = wood_mat
	parent.add_child(gable_mi)

	_spawn_box(parent, "RoofRidge", base_center + Vector3(0.0, ridge_height + 0.14, 0.0), Vector3(0.30, 0.24, length + 0.32), wood_mat, false)
	_spawn_box(parent, "EavesFasciaL", base_center + Vector3(-hw - 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "EavesFasciaR", base_center + Vector3(hw + 0.10, -0.04, 0.0), Vector3(0.10, 0.24, length + 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieFront", base_center + Vector3(0.0, -0.04, hl - 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	_spawn_box(parent, "GableTieBack", base_center + Vector3(0.0, -0.04, -hl + 0.24), Vector3(width + 0.10, 0.22, 0.26), wood_mat, false)
	if width > 5.0:
		_spawn_box(parent, "AtticVentFrame", base_center + Vector3(0.0, ridge_height * 0.44, hl - 0.16), Vector3(1.15, 0.62, 0.14), wood_mat, false)


static func _spawn_walkable_ramp(
	parent: Node3D,
	node_name: String,
	bottom_pos: Vector3,
	top_pos: Vector3,
	width: float
) -> void:
	var hw: float = width * 0.5
	var pts: PackedVector3Array = PackedVector3Array([
		Vector3(bottom_pos.x - hw, bottom_pos.y, bottom_pos.z),
		Vector3(bottom_pos.x + hw, bottom_pos.y, bottom_pos.z),
		Vector3(top_pos.x - hw, top_pos.y, top_pos.z),
		Vector3(top_pos.x + hw, top_pos.y, top_pos.z),
		Vector3(top_pos.x - hw, bottom_pos.y, top_pos.z),
		Vector3(top_pos.x + hw, bottom_pos.y, top_pos.z),
	])
	var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	shape.points = pts
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	parent.add_child(body)


static func _spawn_hinged_door(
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
) -> void:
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
	mi.name = node_name + "_DoorLeaf"
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(width + 0.02, height + 0.01, 0.11)
	mi.mesh = bm
	mi.material_override = door_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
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
	_spawn_box(frame_root, "JambL", Vector3(-jamb_w * 0.5, (height + header_h) * 0.5, 0.0), Vector3(jamb_w, height + header_h, frame_depth), frame_mat, false)
	_spawn_box(frame_root, "JambR", Vector3(width + jamb_w * 0.5, (height + header_h) * 0.5, 0.0), Vector3(jamb_w, height + header_h, frame_depth), frame_mat, false)
	_spawn_box(frame_root, "HeaderTop", Vector3(width * 0.5, height + header_h * 0.5, 0.0), Vector3(width + jamb_w * 2.0, header_h, frame_depth + 0.004), frame_mat, false)

	# Lip / door-stop tipis di sisi berlawanan ayunan pintu untuk menutup penuh celah cahaya
	var stop_z: float = 0.056 if open_deg > 0.0 else -0.056
	_spawn_box(frame_root, "StopL", Vector3(0.012, height * 0.5, stop_z), Vector3(0.024, height, 0.024), frame_mat, false)
	_spawn_box(frame_root, "StopR", Vector3(width - 0.012, height * 0.5, stop_z), Vector3(0.024, height, 0.024), frame_mat, false)
	_spawn_box(frame_root, "StopTop", Vector3(width * 0.5, height - 0.012, stop_z), Vector3(maxf(0.1, width - 0.048), 0.024, 0.024), frame_mat, false)


static func _spawn_framed_window(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	width: float,
	height: float,
	yaw_rad: float,
	wood_mat: Material,
	glass_mat: Material
) -> void:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation.y = yaw_rad
	parent.add_child(root)

	var glass_mi: MeshInstance3D = _spawn_box(root, "Glass", Vector3(0.0, 0.0, 0.0), Vector3(width - 0.12, height - 0.12, 0.025), glass_mat, false)
	glass_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spawn_box(root, "FrameT", Vector3(0.0, height * 0.5, 0.0), Vector3(width, 0.10, 0.28), wood_mat, false)
	_spawn_box(root, "FrameB", Vector3(0.0, -height * 0.5, 0.0), Vector3(width + 0.10, 0.12, 0.32), wood_mat, false)
	_spawn_box(root, "FrameL", Vector3(-width * 0.5, 0.0, 0.0), Vector3(0.10, height, 0.28), wood_mat, false)
	_spawn_box(root, "FrameR", Vector3(width * 0.5, 0.0, 0.0), Vector3(0.10, height, 0.28), wood_mat, false)
	_spawn_box(root, "MullionV", Vector3(0.0, 0.0, 0.0), Vector3(0.055, height - 0.10, 0.08), wood_mat, false)


static func _apply_orm_if_exists(mat: StandardMaterial3D, albedo_path: String, use_metallic_channel: bool = false) -> void:
	if albedo_path.is_empty() or GameManager.gfx_low_fx:
		return
	var orm_path: String = albedo_path.get_basename() + "_orm.png"
	if not ResourceLoader.exists(orm_path):
		return
	var orm_tex: Texture2D = ResourceLoader.load(orm_path) as Texture2D
	if orm_tex == null:
		return
	mat.ao_enabled = true
	mat.ao_texture = orm_tex
	mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	mat.ao_light_affect = 0.16
	mat.roughness = 1.0
	mat.roughness_texture = orm_tex
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	if use_metallic_channel:
		mat.metallic = 1.0
		mat.metallic_texture = orm_tex
		mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE


static func _triplanar_mat(tex_path: String, tint: Color, roughness: float, uv_scale: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = ResourceLoader.load(tex_path) as Texture2D
	var normal_path: String = tex_path.get_basename() + "_normal.png"
	if ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_scale = 0.88
		mat.normal_texture = ResourceLoader.load(normal_path) as Texture2D
	_apply_orm_if_exists(mat, tex_path, false)
	apply_macro_detail_if_broad(mat, tex_path)
	register_wettable_mat(mat, tex_path)
	return mat


static func _spawn_invisible_collider(parent: Node3D, node_name: String, pos: Vector3, size: Vector3) -> void:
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


static func _spawn_wooden_chair(
	parent: Node3D,
	prefix: String,
	floor_pos: Vector3,
	yaw_rad: float,
	seat_mat: Material,
	frame_mat: Material
) -> Node3D:
	# Kursi kayu jati + anyaman rotan dengan 4 kaki menapak lantai, palang penguat, dudukan, dan sandaran utuh
	var root: Node3D = Node3D.new()
	root.name = prefix
	root.position = floor_pos
	root.rotation.y = yaw_rad
	parent.add_child(root)

	# 4 Kaki kursi menyentuh lantai (y = 0.0..0.44)
	for lx: float in [-0.185, 0.185]:
		for lz: float in [-0.185, 0.185]:
			_spawn_box(root, "%s_Leg_%d_%d" % [prefix, int(lx * 100), int(lz * 100)], Vector3(lx, 0.22, lz), Vector3(0.048, 0.44, 0.048), frame_mat, false)

	# Palang penguat bawah (stretchers) & rangka dudukan (apron)
	_spawn_box(root, prefix + "_StretcherL", Vector3(-0.185, 0.14, 0.0), Vector3(0.032, 0.035, 0.34), frame_mat, false)
	_spawn_box(root, prefix + "_StretcherR", Vector3(0.185, 0.14, 0.0), Vector3(0.032, 0.035, 0.34), frame_mat, false)
	_spawn_box(root, prefix + "_StretcherB", Vector3(0.0, 0.14, -0.185), Vector3(0.34, 0.035, 0.032), frame_mat, false)
	_spawn_box(root, prefix + "_Apron", Vector3(0.0, 0.40, 0.0), Vector3(0.38, 0.055, 0.38), frame_mat, false)

	# Dudukan kursi (kayu + anyaman rotan)
	_spawn_box(root, prefix + "_Seat", Vector3(0.0, 0.45, 0.0), Vector3(0.45, 0.046, 0.45), seat_mat, true)

	# Tiang sandaran belakang (di sisi -Z agar kursi menghadap +Z)
	_spawn_box(root, prefix + "_BackPostL", Vector3(-0.185, 0.72, -0.195), Vector3(0.046, 0.54, 0.046), frame_mat, false)
	_spawn_box(root, prefix + "_BackPostR", Vector3(0.185, 0.72, -0.195), Vector3(0.046, 0.54, 0.046), frame_mat, false)
	_spawn_box(root, prefix + "_BackTopRail", Vector3(0.0, 0.96, -0.195), Vector3(0.42, 0.065, 0.048), frame_mat, false)
	_spawn_box(root, prefix + "_BackPanel", Vector3(0.0, 0.74, -0.195), Vector3(0.34, 0.34, 0.032), seat_mat, false)
	return root


static func _build_detailed_bedroom(
	parent: Node3D,
	fy: float,
	table_wood_mat: Material,
	kitchen_cab_mat: Material,
	house_lights: Array[OmniLight3D]
) -> void:
	var mattress_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_mattress.png", Color(0.96, 0.94, 0.90), 0.92, 0.72)
	var blanket_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_blanket.png", Color(0.96, 0.94, 0.90), 0.90, 0.85)
	var pillow_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/bedroom_pillow.png", Color(0.97, 0.95, 0.92), 0.90, 1.05)

	var wardrobe_front_mat: StandardMaterial3D = StandardMaterial3D.new()
	wardrobe_front_mat.albedo_color = Color(0.96, 0.94, 0.90)
	wardrobe_front_mat.roughness = 0.74
	if ResourceLoader.exists("res://assets/textures/bedroom_wardrobe_front.png"):
		wardrobe_front_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_wardrobe_front.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_wardrobe_front_normal.png"):
		wardrobe_front_mat.normal_enabled = true
		wardrobe_front_mat.normal_scale = 0.95
		wardrobe_front_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_wardrobe_front_normal.png") as Texture2D

	var nightstand_front_mat: StandardMaterial3D = StandardMaterial3D.new()
	nightstand_front_mat.albedo_color = Color(0.96, 0.94, 0.90)
	nightstand_front_mat.roughness = 0.74
	if ResourceLoader.exists("res://assets/textures/bedroom_nightstand_front.png"):
		nightstand_front_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_nightstand_front.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_nightstand_front_normal.png"):
		nightstand_front_mat.normal_enabled = true
		nightstand_front_mat.normal_scale = 0.95
		nightstand_front_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_nightstand_front_normal.png") as Texture2D

	var rug_mat: StandardMaterial3D = StandardMaterial3D.new()
	rug_mat.albedo_color = Color(0.96, 0.94, 0.90)
	rug_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/bedroom_rug.png"):
		rug_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bedroom_rug.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/bedroom_rug_normal.png"):
		rug_mat.normal_enabled = true
		rug_mat.normal_scale = 0.90
		rug_mat.normal_texture = ResourceLoader.load("res://assets/textures/bedroom_rug_normal.png") as Texture2D

	var lamp_shade_mat: StandardMaterial3D = StandardMaterial3D.new()
	lamp_shade_mat.albedo_color = Color(0.95, 0.86, 0.68)
	lamp_shade_mat.roughness = 0.85
	lamp_shade_mat.emission_enabled = true
	lamp_shade_mat.emission = Color(0.96, 0.72, 0.36)
	lamp_shade_mat.emission_energy_multiplier = 0.55

	var brass_mat: StandardMaterial3D = StandardMaterial3D.new()
	brass_mat.albedo_color = Color(0.58, 0.45, 0.24)
	brass_mat.metallic = 0.65
	brass_mat.roughness = 0.42

	# 1) Ranjang Kayu Jati + 4 Kaki + Headboard Berpanel + Kasur Kapuk + Selimut Kotak + Bantal & Guling
	for bx: float in [2.80, 4.10]:
		for bz: float in [-1.28, 0.78]:
			_spawn_box(parent, "BedLeg_%d_%d" % [int(bx * 100), int(bz * 100)], Vector3(bx, fy + 0.14, bz), Vector3(0.08, 0.28, 0.08), table_wood_mat, false)
	_spawn_box(parent, "BedFrame", Vector3(3.45, fy + 0.30, -0.25), Vector3(1.44, 0.16, 2.16), table_wood_mat, true)
	_spawn_box(parent, "BedFootboard", Vector3(3.45, fy + 0.38, 0.82), Vector3(1.46, 0.52, 0.08), table_wood_mat, false)
	_spawn_box(parent, "BedHeadboard", Vector3(3.45, fy + 0.68, -1.36), Vector3(1.46, 1.24, 0.10), table_wood_mat, true)
	_spawn_box(parent, "BedHeadboardCap", Vector3(3.45, fy + 1.32, -1.36), Vector3(1.54, 0.07, 0.14), table_wood_mat, false)
	_spawn_box(parent, "BedMattress", Vector3(3.45, fy + 0.49, -0.25), Vector3(1.34, 0.22, 2.04), mattress_mat, true)

	# Selimut tenun kotak-kotak terlipat rapi menutup separuh bawah kasur
	_spawn_box(parent, "BedBlanketTop", Vector3(3.45, fy + 0.618, 0.19), Vector3(1.38, 0.042, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketSideL", Vector3(2.76, fy + 0.51, 0.19), Vector3(0.035, 0.21, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketSideR", Vector3(4.14, fy + 0.51, 0.19), Vector3(0.035, 0.21, 1.16), blanket_mat, false)
	_spawn_box(parent, "BedBlanketFold", Vector3(3.45, fy + 0.642, -0.35), Vector3(1.38, 0.035, 0.14), blanket_mat, false)

	# Bantal kepala & guling khas kamar Indonesia
	_spawn_box(parent, "BedPillow", Vector3(3.38, fy + 0.66, -1.00), Vector3(0.76, 0.14, 0.40), pillow_mat, false)
	var bolster: MeshInstance3D = MeshInstance3D.new()
	bolster.name = "BedBolster"
	bolster.position = Vector3(3.84, fy + 0.69, -0.24)
	bolster.rotation_degrees.x = 90.0
	var bm: CylinderMesh = CylinderMesh.new()
	bm.top_radius = 0.105
	bm.bottom_radius = 0.105
	bm.height = 0.86
	bm.radial_segments = 14
	bolster.mesh = bm
	bolster.material_override = pillow_mat
	parent.add_child(bolster)

	# 2) Lemari Pakaian Kayu Jati 2 Pintu (menghadap -Z ke dalam kamar)
	_spawn_box(parent, "Wardrobe", Vector3(2.55, fy + 1.00, 3.30), Vector3(1.12, 1.96, 0.56), kitchen_cab_mat, true)
	_spawn_box(parent, "WardrobePlinth", Vector3(2.55, fy + 0.05, 3.30), Vector3(1.16, 0.10, 0.60), table_wood_mat, false)
	_spawn_box(parent, "WardrobeCrown", Vector3(2.55, fy + 2.02, 3.30), Vector3(1.20, 0.08, 0.62), table_wood_mat, false)
	var w_front: MeshInstance3D = MeshInstance3D.new()
	w_front.name = "WardrobeFrontPanel"
	w_front.position = Vector3(2.55, fy + 1.02, 3.016)
	w_front.rotation_degrees.y = 180.0
	var wq: QuadMesh = QuadMesh.new()
	wq.size = Vector2(1.06, 1.84)
	w_front.mesh = wq
	w_front.material_override = wardrobe_front_mat
	parent.add_child(w_front)

	# 3) Nakas 2 Laci + Lampu Meja Kamar Hangat (menghadap -Z ke dalam kamar)
	_spawn_box(parent, "Nightstand", Vector3(3.78, fy + 0.32, 2.98), Vector3(0.76, 0.64, 0.66), table_wood_mat, true)
	_spawn_box(parent, "NightstandTop", Vector3(3.78, fy + 0.665, 2.98), Vector3(0.82, 0.05, 0.72), table_wood_mat, false)
	var n_front: MeshInstance3D = MeshInstance3D.new()
	n_front.name = "NightstandFrontPanel"
	n_front.position = Vector3(3.78, fy + 0.32, 2.646)
	n_front.rotation_degrees.y = 180.0
	var nq: QuadMesh = QuadMesh.new()
	nq.size = Vector2(0.70, 0.56)
	n_front.mesh = nq
	n_front.material_override = nightstand_front_mat
	parent.add_child(n_front)

	# Lampu meja antik di atas nakas (digeser sedikit agar sobekan kertas di depan-kiri terlihat jelas!)
	var lamp_base: MeshInstance3D = MeshInstance3D.new()
	lamp_base.name = "BedroomLampBase"
	lamp_base.position = Vector3(3.96, fy + 0.715, 3.12)
	var lbm: CylinderMesh = CylinderMesh.new()
	lbm.top_radius = 0.065
	lbm.bottom_radius = 0.085
	lbm.height = 0.05
	lbm.radial_segments = 14
	lamp_base.mesh = lbm
	lamp_base.material_override = table_wood_mat
	parent.add_child(lamp_base)

	var lamp_stem: MeshInstance3D = MeshInstance3D.new()
	lamp_stem.name = "BedroomLampStem"
	lamp_stem.position = Vector3(3.96, fy + 0.82, 3.12)
	var lsm: CylinderMesh = CylinderMesh.new()
	lsm.top_radius = 0.014
	lsm.bottom_radius = 0.018
	lsm.height = 0.18
	lsm.radial_segments = 10
	lamp_stem.mesh = lsm
	lamp_stem.material_override = brass_mat
	parent.add_child(lamp_stem)

	var lamp_shade: MeshInstance3D = MeshInstance3D.new()
	lamp_shade.name = "BedroomLampShade"
	lamp_shade.position = Vector3(3.96, fy + 0.96, 3.12)
	var lshm: CylinderMesh = CylinderMesh.new()
	lshm.top_radius = 0.085
	lshm.bottom_radius = 0.155
	lshm.height = 0.19
	lshm.radial_segments = 16
	lamp_shade.mesh = lshm
	lamp_shade.material_override = lamp_shade_mat
	parent.add_child(lamp_shade)

	# Sobekan kertas catatan di atas permukaan nakas (y = fy + 0.695, menapak rapi, tekstur RGBA alpha-scissor)
	var note_mesh: MeshInstance3D = MeshInstance3D.new()
	note_mesh.name = "TornNoteMesh"
	var note_plane: PlaneMesh = PlaneMesh.new()
	note_plane.size = Vector2(0.30, 0.36)
	note_mesh.mesh = note_plane
	note_mesh.position = Vector3(3.62, fy + 0.695, 2.86)
	note_mesh.rotation_degrees = Vector3(0.0, 158.0, 0.0)
	var note_mat: StandardMaterial3D = StandardMaterial3D.new()
	note_mat.roughness = 0.92
	note_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/torn_note_nakas.png"):
		note_mat.albedo_texture = ResourceLoader.load("res://assets/textures/torn_note_nakas.png") as Texture2D
		note_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		note_mat.alpha_scissor_threshold = 0.35
	else:
		note_mat.albedo_color = Color(0.86, 0.78, 0.58)
	note_mesh.material_override = note_mat
	note_mesh.visible = QuestManager.ch1_torn_pages_found
	parent.add_child(note_mesh)

	house_lights.append(_spawn_local_light(parent, "BedroomLampLight", Vector3(3.86, fy + 1.15, 2.95), Color(1.0, 0.78, 0.46), 1.35, 4.6))

	# 4) Tikar Pandan Anyaman di Lantai Samping Ranjang (muat rapi di dalam kamar x=1.76..2.68, tidak tembus dinding x=1.6)
	var rug: MeshInstance3D = MeshInstance3D.new()
	rug.name = "BedroomRug"
	rug.position = Vector3(2.22, fy + 0.014, 0.25)
	var rpm: PlaneMesh = PlaneMesh.new()
	rpm.size = Vector2(0.92, 1.92)
	rug.mesh = rpm
	rug.material_override = rug_mat
	parent.add_child(rug)


static func _build_detailed_kitchen(
	parent: Node3D,
	fy: float,
	kitchen_tile_mat: Material,
	kitchen_cab_mat: Material,
	table_wood_mat: Material,
	chair_rattan_mat: Material
) -> void:
	# Material logam dapur: bodi kompor, stainless wastafel/teko, besi tungku, dan tabung gas melon 3kg
	var stove_chassis_mat: StandardMaterial3D = StandardMaterial3D.new()
	stove_chassis_mat.albedo_color = Color(0.24, 0.26, 0.28)
	stove_chassis_mat.metallic = 0.55
	stove_chassis_mat.roughness = 0.42

	var stove_top_mat: StandardMaterial3D = StandardMaterial3D.new()
	stove_top_mat.albedo_color = Color(1.0, 1.0, 1.0)
	stove_top_mat.metallic = 0.42
	stove_top_mat.roughness = 0.36
	if ResourceLoader.exists("res://assets/textures/kitchen_stove_top.png"):
		stove_top_mat.albedo_texture = ResourceLoader.load("res://assets/textures/kitchen_stove_top.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/kitchen_stove_top_normal.png"):
		stove_top_mat.normal_enabled = true
		stove_top_mat.normal_scale = 0.95
		stove_top_mat.normal_texture = ResourceLoader.load("res://assets/textures/kitchen_stove_top_normal.png") as Texture2D

	var cast_iron_mat: StandardMaterial3D = StandardMaterial3D.new()
	cast_iron_mat.albedo_color = Color(0.11, 0.11, 0.12)
	cast_iron_mat.metallic = 0.65
	cast_iron_mat.roughness = 0.62

	var steel_mat: StandardMaterial3D = StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.76, 0.79, 0.81)
	steel_mat.metallic = 0.78
	steel_mat.roughness = 0.26

	var lpg_green_mat: StandardMaterial3D = StandardMaterial3D.new()
	lpg_green_mat.albedo_color = Color(0.42, 0.66, 0.38)
	lpg_green_mat.metallic = 0.26
	lpg_green_mat.roughness = 0.46

	var ceramic_mat: StandardMaterial3D = StandardMaterial3D.new()
	ceramic_mat.albedo_color = Color(0.88, 0.85, 0.78)
	ceramic_mat.roughness = 0.34

	# 1) Meja Dapur Kiri (Kabinet kayu + Top meja keramik Gemini + Backsplash keramik)
	_spawn_box(parent, "KitchenCounterLBase", Vector3(-2.85, fy + 0.42, -4.60), Vector3(2.32, 0.84, 0.78), kitchen_cab_mat, true)
	_spawn_box(parent, "KitchenCounterLTop", Vector3(-2.85, fy + 0.87, -4.58), Vector3(2.40, 0.06, 0.86), kitchen_tile_mat, true)
	_spawn_box(parent, "KitchenBacksplashL", Vector3(-2.85, fy + 1.24, -5.04), Vector3(2.38, 0.68, 0.05), kitchen_tile_mat, false)

	# 2) Kompor Gas 2 Tungku Detail (Tekstur Gemini 1-to-1 + 3D Tungku, Knob Putar & Teko Aluminium)
	var stove_pos: Vector3 = Vector3(-2.55, fy + 0.90, -4.56)
	_spawn_box(parent, "StoveChassis", stove_pos + Vector3(0.0, 0.055, 0.0), Vector3(0.84, 0.11, 0.48), stove_chassis_mat, false)
	var stove_plate: MeshInstance3D = MeshInstance3D.new()
	stove_plate.name = "StoveBurnerPlate"
	stove_plate.position = stove_pos + Vector3(0.0, 0.112, 0.0)
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(0.82, 0.46)
	stove_plate.mesh = pm
	stove_plate.material_override = stove_top_mat
	parent.add_child(stove_plate)

	# 3D Cincin tungku & knob depan kompor
	for bx: float in [-0.21, 0.21]:
		var grate: MeshInstance3D = MeshInstance3D.new()
		grate.name = "StoveBurnerRing_%d" % int(bx * 100)
		grate.position = stove_pos + Vector3(bx, 0.122, -0.01)
		var cy: CylinderMesh = CylinderMesh.new()
		cy.top_radius = 0.095
		cy.bottom_radius = 0.105
		cy.height = 0.022
		cy.radial_segments = 16
		grate.mesh = cy
		grate.material_override = cast_iron_mat
		parent.add_child(grate)

		var knob: MeshInstance3D = MeshInstance3D.new()
		knob.name = "StoveKnob_%d" % int(bx * 100)
		knob.position = stove_pos + Vector3(bx, 0.055, 0.248)
		knob.rotation_degrees.x = 90.0
		var km: CylinderMesh = CylinderMesh.new()
		km.top_radius = 0.024
		km.bottom_radius = 0.028
		km.height = 0.026
		km.radial_segments = 12
		knob.mesh = km
		knob.material_override = cast_iron_mat
		parent.add_child(knob)

	# Teko / Panci aluminium di atas tungku kiri
	var kettle: MeshInstance3D = MeshInstance3D.new()
	kettle.name = "KitchenKettle"
	kettle.position = stove_pos + Vector3(-0.21, 0.21, -0.01)
	var ket_m: CylinderMesh = CylinderMesh.new()
	ket_m.top_radius = 0.088
	ket_m.bottom_radius = 0.105
	ket_m.height = 0.16
	ket_m.radial_segments = 16
	kettle.mesh = ket_m
	kettle.material_override = steel_mat
	parent.add_child(kettle)
	_spawn_box(parent, "KitchenKettleHandle", stove_pos + Vector3(-0.21, 0.305, -0.01), Vector3(0.14, 0.022, 0.024), cast_iron_mat, false)

	# Tabung Gas LPG 3kg hijau khas Indonesia di samping kiri kompor
	var lpg: MeshInstance3D = MeshInstance3D.new()
	lpg.name = "LpgCylinder"
	lpg.position = Vector3(-1.42, fy + 0.22, -4.65)
	var lpg_m: CylinderMesh = CylinderMesh.new()
	lpg_m.top_radius = 0.135
	lpg_m.bottom_radius = 0.135
	lpg_m.height = 0.42
	lpg_m.radial_segments = 16
	lpg.mesh = lpg_m
	lpg.material_override = lpg_green_mat
	parent.add_child(lpg)
	var lpg_collar: MeshInstance3D = MeshInstance3D.new()
	lpg_collar.name = "LpgCollar"
	lpg_collar.position = Vector3(-1.42, fy + 0.45, -4.65)
	var col_m: CylinderMesh = CylinderMesh.new()
	col_m.top_radius = 0.085
	col_m.bottom_radius = 0.095
	col_m.height = 0.07
	col_m.radial_segments = 14
	lpg_collar.mesh = col_m
	lpg_collar.material_override = lpg_green_mat
	parent.add_child(lpg_collar)
	_spawn_contact_shadow(parent, "LpgContactShadow", Vector3(-1.42, fy + 0.015, -4.65), Vector2(0.52, 0.52), 0.46)

	# 3) Meja Dapur Kanan + Wastafel Stainless + Keran Air + Backsplash
	_spawn_box(parent, "KitchenCounterRBase", Vector3(2.85, fy + 0.42, -4.60), Vector3(2.32, 0.84, 0.78), kitchen_cab_mat, true)
	_spawn_box(parent, "KitchenCounterRTop", Vector3(2.85, fy + 0.87, -4.58), Vector3(2.40, 0.06, 0.86), kitchen_tile_mat, true)
	_spawn_box(parent, "KitchenBacksplashR", Vector3(2.85, fy + 1.24, -5.04), Vector3(2.38, 0.68, 0.05), kitchen_tile_mat, false)
	_spawn_box(parent, "KitchenSinkRim", Vector3(2.65, fy + 0.905, -4.58), Vector3(0.70, 0.025, 0.50), steel_mat, false)
	_spawn_box(parent, "KitchenSinkBasin", Vector3(2.65, fy + 0.908, -4.58), Vector3(0.58, 0.028, 0.38), cast_iron_mat, false)
	_spawn_box(parent, "KitchenFaucetStem", Vector3(2.65, fy + 1.04, -4.84), Vector3(0.032, 0.24, 0.032), steel_mat, false)
	_spawn_box(parent, "KitchenFaucetSpout", Vector3(2.65, fy + 1.15, -4.74), Vector3(0.032, 0.032, 0.20), steel_mat, false)

	# 4) Rak Dinding Dapur dengan Gelas, Piring & Stoples Bumbu
	_spawn_box(parent, "KitchenShelfL", Vector3(-2.85, fy + 1.66, -4.90), Vector3(1.85, 0.055, 0.28), table_wood_mat, false)
	_spawn_box(parent, "KitchenShelfR", Vector3(2.85, fy + 1.66, -4.90), Vector3(1.85, 0.055, 0.28), table_wood_mat, false)
	for sx: float in [-3.45, -3.18, -2.90, 2.35, 2.68]:
		var jar: MeshInstance3D = MeshInstance3D.new()
		jar.name = "KitchenJar_%d" % int(sx * 100)
		jar.position = Vector3(sx, fy + 1.76, -4.88)
		var jm: CylinderMesh = CylinderMesh.new()
		jm.top_radius = 0.055
		jm.bottom_radius = 0.055
		jm.height = 0.14
		jm.radial_segments = 12
		jar.mesh = jm
		jar.material_override = ceramic_mat
		parent.add_child(jar)
	# Tumpukan piring di rak kanan
	for p_i: int in range(3):
		var plate: MeshInstance3D = MeshInstance3D.new()
		plate.name = "KitchenPlate_%d" % p_i
		plate.position = Vector3(3.25, fy + 1.70 + float(p_i) * 0.022, -4.88)
		var plm: CylinderMesh = CylinderMesh.new()
		plm.top_radius = 0.12
		plm.bottom_radius = 0.09
		plm.height = 0.018
		plm.radial_segments = 14
		plate.mesh = plm
		plate.material_override = ceramic_mat
		parent.add_child(plate)

	# 5) Meja Makan Dapur + 2 Kursi Kayu Berkaki 4 (Tekstur Gemini)
	_spawn_contact_shadow(parent, "DiningTableShadow", Vector3(-3.25, fy + 0.015, -2.50), Vector2(1.48, 1.05), 0.42)
	_spawn_box(parent, "DiningTableTop", Vector3(-3.25, fy + 0.74, -2.50), Vector3(1.18, 0.07, 0.76), table_wood_mat, true)
	_spawn_box(parent, "DiningTableApron", Vector3(-3.25, fy + 0.65, -2.50), Vector3(1.08, 0.10, 0.66), table_wood_mat, false)
	for dx_t: float in [-3.76, -2.74]:
		for dz_t: float in [-2.82, -2.18]:
			_spawn_box(parent, "DiningLeg_%d_%d" % [int(dx_t * 100), int(dz_t * 100)], Vector3(dx_t, fy + 0.37, dz_t), Vector3(0.065, 0.74, 0.065), table_wood_mat, false)
	_spawn_wooden_chair(parent, "DiningChair1", Vector3(-3.25, fy, -3.12), 0.0, chair_rattan_mat, table_wood_mat)
	_spawn_wooden_chair(parent, "DiningChair2", Vector3(-2.32, fy, -2.50), -PI * 0.5, chair_rattan_mat, table_wood_mat)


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
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 12.0
	parent.add_child(light)
	return light


static func _spawn_pendant_lamp(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	ceiling_y: float,
	color: Color,
	energy: float,
	omni_range: float
) -> OmniLight3D:
	var cord_len: float = maxf(0.10, ceiling_y - (pos.y + 0.08))
	var metal_mat: StandardMaterial3D = StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.14, 0.17, 0.15)
	metal_mat.roughness = 0.55
	metal_mat.metallic = 0.45
	var cord_mi: MeshInstance3D = MeshInstance3D.new()
	cord_mi.name = node_name + "_Cord"
	var cord_mesh: CylinderMesh = CylinderMesh.new()
	cord_mesh.top_radius = 0.008
	cord_mesh.bottom_radius = 0.008
	cord_mesh.height = cord_len
	cord_mesh.radial_segments = 6
	cord_mi.mesh = cord_mesh
	cord_mi.material_override = metal_mat
	cord_mi.position = Vector3(pos.x, pos.y + 0.08 + cord_len * 0.5, pos.z)
	cord_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(cord_mi)
	var shade_mi: MeshInstance3D = MeshInstance3D.new()
	shade_mi.name = node_name + "_Shade"
	var shade_mesh: CylinderMesh = CylinderMesh.new()
	shade_mesh.top_radius = 0.045
	shade_mesh.bottom_radius = 0.19
	shade_mesh.height = 0.11
	shade_mesh.radial_segments = 12
	shade_mi.mesh = shade_mesh
	shade_mi.material_override = metal_mat
	shade_mi.position = Vector3(pos.x, pos.y + 0.06, pos.z)
	shade_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(shade_mi)
	var light: OmniLight3D = _spawn_local_light(parent, node_name, pos, color, energy, omni_range)
	light.omni_attenuation = 1.45
	var bulb_mi: MeshInstance3D = MeshInstance3D.new()
	bulb_mi.name = "BulbGlow"
	var bulb_mesh: SphereMesh = SphereMesh.new()
	bulb_mesh.radius = 0.045
	bulb_mesh.height = 0.09
	bulb_mesh.radial_segments = 10
	bulb_mesh.rings = 6
	bulb_mi.mesh = bulb_mesh
	var bulb_mat: StandardMaterial3D = StandardMaterial3D.new()
	bulb_mat.albedo_color = color.lightened(0.35)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = color
	bulb_mat.emission_energy_multiplier = 2.4
	bulb_mat.roughness = 0.2
	bulb_mi.material_override = bulb_mat
	bulb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.add_child(bulb_mi)
	return light


static var _pbr_prop_tex_cache: Dictionary = {}
static var _pbr_prop_mat_cache: Dictionary = {}


static func _get_pbr_prop_tex(base_name: String, is_normal: bool = false) -> Texture2D:
	var key: String = base_name + ("_normal" if is_normal else "")
	if _pbr_prop_tex_cache.has(key):
		return _pbr_prop_tex_cache[key] as Texture2D
	var path: String = "res://assets/textures/pbr_props/%s.png" % key
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	_pbr_prop_tex_cache[key] = tex
	return tex


static func _classify_pbr_prop_material(mat_name: String) -> Dictionary:
	var n: String = mat_name.to_lower()
	if n.contains("stone") or n.contains("andesite") or n.contains("candi") or n.contains("guardian") or n.contains("umpak") or n.contains("plinth") or n.contains("shrine") or n.contains("well") and not n.contains("iron") and not n.contains("rope"):
		return {"tex": "prop_mossy_andesite", "uv": Vector3(1.4, 1.4, 1.4), "norm": 0.85, "lift": 0.55, "rough_min": 0.84, "metal_min": 0.0}
	if n.contains("bronze") or n.contains("brass") or n.contains("gong") or n.contains("gold") or n.contains("gild") or n.contains("cauldron") and not n.contains("ember"):
		return {"tex": "prop_aged_bronze_brass", "uv": Vector3(1.8, 1.8, 1.8), "norm": 0.78, "lift": 0.52, "rough_min": 0.36, "metal_min": 0.52}
	if n.contains("iron") or n.contains("steel") or n.contains("rust") or n.contains("chrome") or n.contains("drum") or n.contains("shovel") or n.contains("vise") or n.contains("signal") or n.contains("buffer") or n.contains("metal") or n.contains("bakelite") or n.contains("rubber") or n.contains("tire") or n.contains("wheel") or n.contains("onthel") or n.contains("spear"):
		return {"tex": "prop_rusted_iron", "uv": Vector3(1.8, 1.8, 1.8), "norm": 0.82, "lift": 0.50, "rough_min": 0.48, "metal_min": 0.42}
	if n.contains("leather") or n.contains("canvas") or n.contains("hide") or n.contains("saddle") or n.contains("burlap") or n.contains("rope") or n.contains("cord") or n.contains("twine") or n.contains("rattan") or n.contains("cane") or n.contains("pack"):
		return {"tex": "prop_worn_leather_canvas", "uv": Vector3(2.2, 2.2, 2.2), "norm": 0.75, "lift": 0.42, "rough_min": 0.84, "metal_min": 0.0}
	if n.contains("cloth") or n.contains("banner") or n.contains("mori") or n.contains("talisman") or n.contains("poleng") or n.contains("janur") or n.contains("tie") or n.contains("tape") or n.contains("petal"):
		return {"tex": "prop_ritual_cloth", "uv": Vector3(2.4, 2.4, 2.4), "norm": 0.65, "lift": 0.16, "rough_min": 0.88, "metal_min": 0.0}
	if n.contains("bark") or n.contains("char") or n.contains("clay") or n.contains("terracotta") or n.contains("ash") or n.contains("soil") or n.contains("mud") or n.contains("coal") or n.contains("canopy") or n.contains("leaf") or n.contains("root") or n.contains("moss") or n.contains("blood") or n.contains("incense"):
		return {"tex": "prop_charred_terracotta_bark", "uv": Vector3(1.8, 1.8, 1.8), "norm": 0.85, "lift": 0.48, "rough_min": 0.90, "metal_min": 0.0}
	if n.contains("wood") or n.contains("teak") or n.contains("bamboo") or n.contains("plank") or n.contains("crate") or n.contains("boat") or n.contains("timber") or n.contains("bedug") or n.contains("gayor") or n.contains("bench") or n.contains("desk") or n.contains("handle") or n.contains("peg") or n.contains("pole") or n.contains("cart") or n.contains("bucket") or n.contains("oar") or n.contains("batten") or n.contains("tripod"):
		return {"tex": "prop_weathered_teak", "uv": Vector3(1.6, 1.6, 1.6), "norm": 0.78, "lift": 0.54, "rough_min": 0.82, "metal_min": 0.0}
	return {"tex": "prop_aged_paper_enamel", "uv": Vector3(2.0, 2.0, 2.0), "norm": 0.48, "lift": 0.18, "rough_min": 0.70, "metal_min": 0.0}


static func _apply_pbr_detail_to_glb(root: Node) -> void:
	if root == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch: Node in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D):
			continue
		var mi: MeshInstance3D = cur as MeshInstance3D
		if mi.mesh == null:
			continue
		var surf_cnt: int = mi.mesh.get_surface_count()
		for s_idx: int in range(surf_cnt):
			var orig_mat: Material = mi.get_active_material(s_idx)
			if not (orig_mat is BaseMaterial3D):
				continue
			var bm: BaseMaterial3D = orig_mat as BaseMaterial3D
			if bm.albedo_texture != null:
				continue
			if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if bm.emission_enabled and bm.emission_energy_multiplier > 0.75:
				continue
			var mat_name: String = bm.resource_name if not bm.resource_name.is_empty() else mi.name
			var spec: Dictionary = _classify_pbr_prop_material(mat_name)
			var tex_key: String = str(spec["tex"])
			var alb_tex: Texture2D = _get_pbr_prop_tex(tex_key, false)
			if alb_tex == null:
				continue
			var cache_key: String = "%s|%s|%s" % [tex_key, bm.albedo_color.to_html(false), str(snappedf(bm.metallic, 0.1))]
			var upgraded: StandardMaterial3D = _pbr_prop_mat_cache.get(cache_key, null) as StandardMaterial3D
			if upgraded == null:
				upgraded = StandardMaterial3D.new()
				upgraded.albedo_texture = alb_tex
				upgraded.albedo_color = bm.albedo_color.lerp(Color.WHITE, float(spec["lift"]))
				upgraded.roughness = maxf(bm.roughness, float(spec["rough_min"]))
				upgraded.metallic = maxf(bm.metallic, float(spec["metal_min"]))
				upgraded.uv1_triplanar = true
				upgraded.uv1_world_triplanar = false
				upgraded.uv1_scale = spec["uv"] as Vector3
				var is_mob_pbr: bool = OS.has_feature("android") or OS.has_feature("mobile")
				if not is_mob_pbr:
					var norm_tex: Texture2D = _get_pbr_prop_tex(tex_key, true)
					if norm_tex != null:
						upgraded.normal_enabled = true
						upgraded.normal_texture = norm_tex
						upgraded.normal_scale = float(spec["norm"])
				if bm.emission_enabled:
					upgraded.emission_enabled = true
					upgraded.emission = bm.emission
					upgraded.emission_energy_multiplier = bm.emission_energy_multiplier
				_pbr_prop_mat_cache[cache_key] = upgraded
			mi.set_surface_override_material(s_idx, upgraded)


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
			_apply_pbr_detail_to_glb(n3d)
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


static func _spawn_invisible_interactable(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	pos: Vector3,
	box_size: Vector3,
	one_shot: bool,
	disappear: bool
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = one_shot
	obj.disappear_on_use = disappear
	obj.interact_radius = maxf(3.8, box_size.length() * 0.85)
	obj.position = pos

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func _spawn_fallen_chop_log(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	pos: Vector3,
	rot_y_deg: float,
	bark_mat: Material
) -> Interactable:
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = true
	obj.disappear_on_use = true
	obj.interact_radius = 4.2
	var yaw_rad: float = deg_to_rad(rot_y_deg)
	var axis_x: float = cos(yaw_rad)
	var axis_z: float = -sin(yaw_rad)
	var h_a: float = TerrainBuilder.height_at(pos.x - axis_x * 1.35, pos.z - axis_z * 1.35, false)
	var h_b: float = TerrainBuilder.height_at(pos.x + axis_x * 1.35, pos.z + axis_z * 1.35, false)
	var slope_y: float = minf(pos.y, (h_a + h_b) * 0.5) + 0.16
	obj.position = Vector3(pos.x, slope_y, pos.z)
	obj.rotation = Vector3(0.0, yaw_rad, atan2(h_b - h_a, 2.7))

	var trunk: MeshInstance3D = MeshInstance3D.new()
	trunk.name = "LogTrunk"
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.29
	cyl.height = 3.1
	cyl.radial_segments = 10
	trunk.mesh = cyl
	trunk.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	trunk.material_override = bark_mat
	obj.add_child(trunk)

	var branch: MeshInstance3D = MeshInstance3D.new()
	branch.name = "LogBranchStub"
	var bcyl: CylinderMesh = CylinderMesh.new()
	bcyl.top_radius = 0.07
	bcyl.bottom_radius = 0.12
	bcyl.height = 0.95
	bcyl.radial_segments = 7
	branch.mesh = bcyl
	branch.position = Vector3(0.45, 0.22, 0.25)
	branch.rotation_degrees = Vector3(36.0, 22.0, -30.0)
	branch.material_override = bark_mat
	obj.add_child(branch)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(3.15, 0.65, 0.72)
	cs.shape = shape
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


static func _spawn_detailed_patok(
	parent: Node3D,
	idx: int,
	ground_pos: Vector3,
	base_mat: Material,
	body_mat: Material,
	red_mat: Material,
	wood_mat: Material
) -> Node3D:
	var patok: Interactable = Interactable.new()
	patok.name = "Patok_%d" % idx
	patok.prompt_label = "Periksa Patok Batas #%d" % (idx + 1)
	patok.action_id = "patok_%d" % idx
	patok.one_shot = true
	patok.disappear_on_use = false
	patok.interact_radius = 3.5
	patok.position = ground_pos

	_spawn_box(patok, "Plinth", Vector3(0.0, 0.16, 0.0), Vector3(0.68, 0.32, 0.68), base_mat, false)
	_spawn_box(patok, "Pillar", Vector3(0.0, 0.86, 0.0), Vector3(0.38, 1.15, 0.38), body_mat, false)
	_spawn_box(patok, "RedBand", Vector3(0.0, 1.54, 0.0), Vector3(0.41, 0.24, 0.41), red_mat, false)
	_spawn_box(patok, "Cap", Vector3(0.0, 1.70, 0.0), Vector3(0.34, 0.10, 0.34), base_mat, false)
	_spawn_box(patok, "SignBoard", Vector3(0.0, 1.18, 0.22), Vector3(0.54, 0.28, 0.06), wood_mat, false)

	# Detail cakaran dalam (EVENT-GATED: tersembunyi di Hari 1, baru muncul saat event Hari 2 aktif!)
	var claw_group: Node3D = Node3D.new()
	claw_group.name = "ClawMarksGroup"
	claw_group.visible = QuestManager.is_patok_claw_event_active()
	patok.add_child(claw_group)

	var claw_mat: StandardMaterial3D = StandardMaterial3D.new()
	claw_mat.roughness = 0.88
	claw_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/patok_claw_marks.png"):
		claw_mat.albedo_texture = ResourceLoader.load("res://assets/textures/patok_claw_marks.png") as Texture2D
		claw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		claw_mat.alpha_scissor_threshold = 0.25
	else:
		claw_mat.albedo_color = Color(0.10, 0.06, 0.04)

	# Decal cakaran pada papan kayu depan & tiang bawah + sisi samping
	var sign_claw: MeshInstance3D = MeshInstance3D.new()
	var sq: QuadMesh = QuadMesh.new()
	sq.size = Vector2(0.50, 0.30)
	sign_claw.mesh = sq
	sign_claw.position = Vector3(0.0, 1.18, 0.258)
	sign_claw.material_override = claw_mat
	claw_group.add_child(sign_claw)

	var pillar_claw: MeshInstance3D = MeshInstance3D.new()
	var pq: QuadMesh = QuadMesh.new()
	pq.size = Vector2(0.36, 0.52)
	pillar_claw.mesh = pq
	pillar_claw.position = Vector3(0.0, 0.72, 0.198)
	pillar_claw.material_override = claw_mat
	claw_group.add_child(pillar_claw)

	var side_claw: MeshInstance3D = MeshInstance3D.new()
	var side_q: QuadMesh = QuadMesh.new()
	side_q.size = Vector2(0.34, 0.44)
	side_claw.mesh = side_q
	side_claw.position = Vector3(0.198, 0.80, 0.0)
	side_claw.rotation_degrees.y = 90.0
	side_claw.material_override = claw_mat
	claw_group.add_child(side_claw)

	# Serpihan kayu terkelupas tipis + sobekan kain seragam Polhut di dasar patok
	for si: int in range(3):
		var sp: MeshInstance3D = _spawn_box(
			claw_group, "ClawSplinter_%d" % si,
			Vector3(-0.09 + float(si) * 0.09, 0.80 - float(si) * 0.04, 0.200),
			Vector3(0.016, 0.09, 0.014), wood_mat, false
		)
		sp.rotation_degrees = Vector3(-8.0, 0.0, 32.0)
	var cloth_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.14, 0.25, 0.14)
	cloth_mat.roughness = 0.94
	var cloth: MeshInstance3D = _spawn_box(claw_group, "UniformShred", Vector3(0.16, 0.34, 0.22), Vector3(0.14, 0.03, 0.16), cloth_mat, false)
	cloth.rotation_degrees = Vector3(8.0, 22.0, -14.0)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(0.85, 1.85, 0.85)
	cs.shape = shape
	cs.position = Vector3(0.0, 0.9, 0.0)
	patok.add_child(cs)
	parent.add_child(patok)
	return claw_group


static var _contact_shadow_tex_cache: GradientTexture2D = null

static func _spawn_contact_shadow(parent: Node3D, node_name: String, pos: Vector3, size_xz: Vector2, alpha: float = 0.42) -> void:
	if _contact_shadow_tex_cache == null:
		var g: Gradient = Gradient.new()
		g.set_color(0, Color(0.0, 0.0, 0.0, 1.0))
		g.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
		var gt: GradientTexture2D = GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		gt.width = 64
		gt.height = 64
		_contact_shadow_tex_cache = gt
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var qm: QuadMesh = QuadMesh.new()
	qm.size = size_xz
	qm.orientation = PlaneMesh.FACE_Y
	mi.mesh = qm
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = _contact_shadow_tex_cache
	mat.albedo_color = Color(0.02, 0.03, 0.02, clampf(alpha, 0.10, 0.65))
	mi.material_override = mat
	parent.add_child(mi)


static func _spawn_cardboard_parcel(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action: String,
	ground_pos: Vector3
) -> Interactable:
	# Kardus paket logistik 3D realistis bertekstur Gemini (menggantikan kotak keris)
	var obj: Interactable = Interactable.new()
	obj.name = node_name
	obj.prompt_label = prompt
	obj.action_id = action
	obj.one_shot = true
	obj.disappear_on_use = true
	obj.interact_radius = 3.6
	obj.position = ground_pos

	var box_mat: StandardMaterial3D = StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.96, 0.94, 0.90)
	box_mat.roughness = 0.92
	if ResourceLoader.exists("res://assets/textures/supply_cardboard.png"):
		box_mat.albedo_texture = ResourceLoader.load("res://assets/textures/supply_cardboard.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/supply_cardboard_normal.png"):
		box_mat.normal_enabled = true
		box_mat.normal_scale = 0.85
		box_mat.normal_texture = ResourceLoader.load("res://assets/textures/supply_cardboard_normal.png") as Texture2D

	var tape_mat: StandardMaterial3D = StandardMaterial3D.new()
	tape_mat.albedo_color = Color(0.76, 0.61, 0.36)
	tape_mat.roughness = 0.42

	var label_mat: StandardMaterial3D = StandardMaterial3D.new()
	label_mat.albedo_color = Color(0.92, 0.90, 0.84)
	label_mat.roughness = 0.85

	# Badan kardus utama menapak rata di tanah (tanpa melayang)
	_spawn_box(obj, "ParcelBody", Vector3(0.0, 0.30, 0.0), Vector3(0.84, 0.60, 0.62), box_mat, false)
	# Lipatan tutup atas kardus + lakban cokelat melintang + stiker resi pengiriman
	_spawn_box(obj, "ParcelFlapL", Vector3(0.0, 0.61, -0.155), Vector3(0.85, 0.025, 0.30), box_mat, false)
	_spawn_box(obj, "ParcelFlapR", Vector3(0.0, 0.61, 0.155), Vector3(0.85, 0.025, 0.30), box_mat, false)
	_spawn_box(obj, "ParcelTapeTop", Vector3(0.0, 0.628, 0.0), Vector3(0.86, 0.012, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelTapeSideL", Vector3(-0.425, 0.50, 0.0), Vector3(0.012, 0.24, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelTapeSideR", Vector3(0.425, 0.50, 0.0), Vector3(0.012, 0.24, 0.095), tape_mat, false)
	_spawn_box(obj, "ParcelShippingLabel", Vector3(0.20, 0.626, 0.17), Vector3(0.24, 0.008, 0.16), label_mat, false)
	# Kardus kecil kedua miring di sebelahnya agar tampak seperti drop logistik asli
	var sub_box: MeshInstance3D = _spawn_box(obj, "ParcelSubBox", Vector3(-0.62, 0.19, 0.22), Vector3(0.44, 0.38, 0.38), box_mat, false)
	sub_box.rotation_degrees.y = 18.0

	var cs: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.5, 0.85, 1.0)
	cs.shape = shape
	cs.position = Vector3(-0.15, 0.42, 0.05)
	obj.add_child(cs)
	parent.add_child(obj)
	return obj


# ==============================================================================
# CHAPTER 3: DESA KOSONG DUKUH SELA (4 NPC RIGGED MIXAMO GLB)
# ==============================================================================


static func _make_mat(albedo_path: String, normal_path: String, tint: Color, rough: float, metal: float, uv_scale: Vector3) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	mat.metallic = metal
	mat.uv1_scale = uv_scale
	if not albedo_path.is_empty() and ResourceLoader.exists(albedo_path):
		mat.albedo_texture = ResourceLoader.load(albedo_path) as Texture2D
	var resolved_normal: String = normal_path
	if resolved_normal.is_empty() and not albedo_path.is_empty():
		var auto_nrm: String = albedo_path.get_basename() + "_normal.png"
		if ResourceLoader.exists(auto_nrm):
			resolved_normal = auto_nrm
	if not resolved_normal.is_empty() and ResourceLoader.exists(resolved_normal):
		mat.normal_enabled = true
		mat.normal_scale = 0.75
		mat.normal_texture = ResourceLoader.load(resolved_normal) as Texture2D
	_apply_orm_if_exists(mat, albedo_path, metal > 0.05)
	apply_macro_detail_if_broad(mat, albedo_path)
	register_wettable_mat(mat, albedo_path)
	return mat


static func _attach_npc_marker(npc_holder: Node3D, npc_id: String, height: float = 2.18) -> NpcMarker:
	var marker: NpcMarker = NpcMarker.new()
	marker.name = "QuestMarker"
	marker.npc_id = npc_id
	marker.base_height = height
	npc_holder.add_child(marker)
	return marker


static func _spawn_animated_npc(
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
				anim_player = _find_animation_player(model)
				if anim_player != null:
					play_npc_animation(anim_player, default_anim)

	var interactable: Interactable = Interactable.new()
	interactable.name = node_name + "_Interact"
	interactable.prompt_label = prompt_text
	interactable.action_id = action_id
	interactable.one_shot = (action_id != "ch3_confront_hendra")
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
		marker = _attach_npc_marker(holder, marker_npc_id, 2.16 * scale_factor)

	return {
		"node": holder,
		"anim": anim_player,
		"interact": interactable,
		"marker": marker,
	}


static func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c: Node in root.get_children():
		var found: AnimationPlayer = _find_animation_player(c)
		if found != null:
			return found
	return null


static var _shared_ual_loaded: bool = false
static var _shared_ual_lib: AnimationLibrary = null
static var _shared_ual_lib_legacy: AnimationLibrary = null
static var _shared_ual_lib_cache: Dictionary = {}
static var _shared_ual_src_rests: Dictionary = {}
static var _shared_ual_hips_rest: Quaternion = Quaternion.IDENTITY
static var _shared_ual_hips_len: float = 1.0
static var _shared_ual_motion_scale: float = 1.0


static func _adapt_ual_library_for_skeleton(src_lib: AnimationLibrary, dst_skel: Skeleton3D, pos_scale: float) -> AnimationLibrary:
	# Retargeting absolut berbasis Hips + skala posisi Hips (cm vs meter) agar kaki NPC
	# menapak lantai pas dan lengan tetap sejajar dengan pose dunia npc_shared_anims.glb.
	var out_lib: AnimationLibrary = AnimationLibrary.new()
	var hips_i: int = dst_skel.find_bone("mixamorig_Hips")
	if hips_i < 0:
		return src_lib
	var q_dst_hips: Quaternion = dst_skel.get_bone_rest(hips_i).basis.get_rotation_quaternion()
	var c_hips: Quaternion = (q_dst_hips.inverse() * _shared_ual_hips_rest).normalized()
	var c_hips_inv: Quaternion = c_hips.inverse()
	var rot_same: bool = q_dst_hips.is_equal_approx(_shared_ual_hips_rest) or q_dst_hips.is_equal_approx(-_shared_ual_hips_rest)
	var scale_same: bool = is_equal_approx(pos_scale, 1.0)
	for aname: StringName in src_lib.get_animation_list():
		var src_anim: Animation = src_lib.get_animation(aname)
		var anim: Animation = src_anim.duplicate() as Animation
		for t: int in range(anim.get_track_count()):
			var ttype: Animation.TrackType = anim.track_get_type(t)
			if ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_POSITION_3D:
				continue
			var path: NodePath = anim.track_get_path(t)
			if path.get_subname_count() < 1:
				continue
			var bname: String = String(path.get_subname(0))
			var di: int = dst_skel.find_bone(bname)
			if di < 0:
				continue
			var pi: int = dst_skel.get_bone_parent(di)
			var is_hips: bool = (di == hips_i)
			var is_hips_child: bool = (pi == hips_i)
			if ttype == Animation.TYPE_ROTATION_3D:
				if rot_same or (not is_hips and not is_hips_child):
					continue
				for k: int in range(anim.track_get_key_count(t)):
					var q_val: Quaternion = anim.track_get_key_value(t, k) as Quaternion
					if is_hips:
						anim.track_set_key_value(t, k, (q_val * c_hips_inv).normalized())
					else:
						anim.track_set_key_value(t, k, (c_hips * q_val).normalized())
			elif ttype == Animation.TYPE_POSITION_3D:
				if is_hips:
					if scale_same:
						continue
					for k: int in range(anim.track_get_key_count(t)):
						var v_val: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, v_val * pos_scale)
				elif is_hips_child:
					for k: int in range(anim.track_get_key_count(t)):
						var v_val: Vector3 = anim.track_get_key_value(t, k) as Vector3
						var v_out: Vector3 = (v_val if rot_same else (c_hips * v_val)) * pos_scale
						anim.track_set_key_value(t, k, v_out)
				elif not scale_same:
					for k: int in range(anim.track_get_key_count(t)):
						var v_val: Vector3 = anim.track_get_key_value(t, k) as Vector3
						anim.track_set_key_value(t, k, v_val * pos_scale)
		out_lib.add_animation(aname, anim)
	return out_lib


static func ensure_shared_npc_animations(anim_player: AnimationPlayer) -> void:
	if anim_player == null or anim_player.has_animation_library("ual"):
		return
	# Model monster rig baru sudah membawa animasi lengkap sendiri
	if anim_player.has_animation("mutant_idle"):
		return
	var replace_broken_embedded: bool = anim_player.has_animation("Idle_Talking")
	if not _shared_ual_loaded:
		_shared_ual_loaded = true
		var path: String = "res://assets/models/npcs/npc_shared_anims.glb"
		if ResourceLoader.exists(path):
			var ps: PackedScene = ResourceLoader.load(path) as PackedScene
			if ps != null:
				var tmp: Node = ps.instantiate()
				if tmp != null:
					var ap_s: AnimationPlayer = _find_animation_player(tmp)
					var sk_s: Skeleton3D = _find_skeleton(tmp)
					if ap_s != null and ap_s.has_animation_library(""):
						_shared_ual_lib = ap_s.get_animation_library("")
					if sk_s != null:
						_shared_ual_motion_scale = maxf(sk_s.motion_scale, 0.0001)
						for i: int in range(sk_s.get_bone_count()):
							_shared_ual_src_rests[sk_s.get_bone_name(i)] = sk_s.get_bone_global_rest(i).basis.get_rotation_quaternion()
						var hi: int = sk_s.find_bone("mixamorig_Hips")
						if hi >= 0:
							_shared_ual_hips_rest = sk_s.get_bone_rest(hi).basis.get_rotation_quaternion()
							_shared_ual_hips_len = maxf(sk_s.get_bone_rest(hi).origin.length(), 0.0001)
					tmp.free()
	if _shared_ual_lib == null:
		return
	var owner_root: Node = anim_player.get_parent()
	var sk_dst: Skeleton3D = _find_skeleton(owner_root) if owner_root != null else null
	if sk_dst == null:
		return
	var hips_i: int = sk_dst.find_bone("mixamorig_Hips")
	if hips_i < 0:
		return
	if replace_broken_embedded and anim_player.has_animation_library(""):
		anim_player.remove_animation_library("")
	var dst_hips_q: Quaternion = sk_dst.get_bone_rest(hips_i).basis.get_rotation_quaternion()
	var dst_hips_len: float = maxf(sk_dst.get_bone_rest(hips_i).origin.length(), 0.0001)
	var dst_ms: float = maxf(sk_dst.motion_scale, 0.0001)
	var pos_scale: float = (dst_hips_len / _shared_ual_hips_len) * (_shared_ual_motion_scale / dst_ms)
	var rot_same: bool = dst_hips_q.is_equal_approx(_shared_ual_hips_rest) or dst_hips_q.is_equal_approx(-_shared_ual_hips_rest)
	if rot_same and absf(pos_scale - 1.0) < 0.02:
		anim_player.add_animation_library("ual", _shared_ual_lib)
	else:
		var cache_key: String = "%s_%d" % ["same" if rot_same else "leg", int(round(pos_scale * 10.0))]
		if not _shared_ual_lib_cache.has(cache_key):
			_shared_ual_lib_cache[cache_key] = _adapt_ual_library_for_skeleton(_shared_ual_lib, sk_dst, pos_scale)
		anim_player.add_animation_library("ual", _shared_ual_lib_cache[cache_key] as AnimationLibrary)


static func play_npc_animation(anim_player: AnimationPlayer, preferred: String, loop_anim: bool = true) -> void:
	if anim_player == null:
		return
	ensure_shared_npc_animations(anim_player)
	var anim_list: PackedStringArray = anim_player.get_animation_list()
	if anim_list.is_empty():
		return
	var pref_low: String = preferred.to_lower()
	var chosen: String = ""
	if pref_low == "talking" or pref_low == "talking_2":
		for a: String in anim_list:
			var alow: String = a.to_lower()
			if alow == pref_low or alow == "ual/idle_talking" or alow == "ual/idle_talking_loop" or alow == "idle_talking":
				chosen = a
				break
	for a: String in anim_list:
		var alow: String = a.to_lower()
		if alow == pref_low or alow == "ual/" + pref_low or alow == "ual/" + pref_low + "_loop":
			chosen = a
			break
	if chosen.is_empty() and pref_low == "breathing_idle":
		for a: String in anim_list:
			var alow: String = a.to_lower()
			if alow == "ual/idle" or alow == "ual/idle_loop" or alow == "idle" or alow == "idle_loop":
				chosen = a
				break
	if chosen.is_empty():
		for a: String in anim_list:
			if a.to_lower().contains(pref_low):
				chosen = a
				break
	if chosen.is_empty():
		for a: String in anim_list:
			var alow: String = a.to_lower()
			if alow == "ual/idle" or alow == "ual/idle_loop" or alow == "idle" or alow == "idle_loop":
				chosen = a
				break
	if chosen.is_empty():
		for a: String in anim_list:
			var alow: String = a.to_lower()
			if alow.contains("idle") and not alow.contains("crouch") and not alow.contains("sit") and not alow.contains("swim") and not alow.contains("zombie") and not alow.contains("ninja"):
				chosen = a
				break
	if chosen.is_empty():
		chosen = anim_list[0]
	var anim_res: Animation = anim_player.get_animation(chosen)
	if anim_res != null:
		anim_res.loop_mode = Animation.LOOP_LINEAR if loop_anim else Animation.LOOP_NONE
	if anim_player.current_animation != chosen or not anim_player.is_playing() or not loop_anim:
		anim_player.play(chosen, 0.30)


static func _build_abandoned_village_house(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	variant: int,
	w: float,
	d: float,
	h_wall: float,
	mats: Dictionary
) -> Node3D:
	var is_abandoned_mode: bool = (GameManager.world_phase != GameManager.WorldPhase.ALIVE or GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3)
	var vhb: GDScript = load("res://scripts/world/village_house_builder.gd") as GDScript
	var h: Node3D = vhb.call(
		"build_house", parent, node_name, pos, yaw_deg, variant, w, d, h_wall, mats, is_abandoned_mode
	) as Node3D
	if is_abandoned_mode:
		var talisman_root: Node3D = Node3D.new()
		talisman_root.name = "HouseTalismanProps"
		h.add_child(talisman_root)
		var v: int = abs(variant) % 5
		var bw_c: float = clampf(w, 6.4, 9.2)
		var bd_c: float = clampf(d, 5.6, 8.2)
		var found_h: float = 0.52 if v == 1 else (0.36 if v == 0 else 0.30)
		var main_door_x: float = (bw_c * 0.17) if v == 3 else 0.0
		_try_spawn_glb(talisman_root, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(main_door_x, found_h + 2.30, bd_c * 0.5 + 0.12), Vector3(1.10, 1.10, 1.10), 0.0)
		_apply_ch3_cull(talisman_root, 26.0, true)
	return h


static func _spawn_ch3_abandoned_multimeshes(parent: Node3D, mats: Dictionary) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 30133

	# 1) MultiMesh Semak Pakis & Ilalang Liar 3-Plane Star (1 draw call, standar visual v347!)
	var weed_st: SurfaceTool = SurfaceTool.new()
	weed_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a_deg: float in [0.0, 60.0, 120.0]:
		var b: Basis = Basis(Vector3.UP, deg_to_rad(a_deg))
		var p0: Vector3 = b * Vector3(-0.78, 0.0, 0.0)
		var p1: Vector3 = b * Vector3(0.78, 0.0, 0.0)
		var p2: Vector3 = b * Vector3(0.68, 1.18, 0.10)
		var p3: Vector3 = b * Vector3(-0.68, 1.18, -0.10)
		weed_st.set_uv(Vector2(0, 1)); weed_st.add_vertex(p0)
		weed_st.set_uv(Vector2(1, 1)); weed_st.add_vertex(p1)
		weed_st.set_uv(Vector2(1, 0)); weed_st.add_vertex(p2)
		weed_st.set_uv(Vector2(0, 1)); weed_st.add_vertex(p0)
		weed_st.set_uv(Vector2(1, 0)); weed_st.add_vertex(p2)
		weed_st.set_uv(Vector2(0, 0)); weed_st.add_vertex(p3)
	weed_st.generate_normals()
	var weed_mesh: ArrayMesh = weed_st.commit()

	var weed_mat: StandardMaterial3D = StandardMaterial3D.new()
	weed_mat.albedo_color = Color(0.36, 0.42, 0.30)
	weed_mat.roughness = 0.94
	weed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ch3_weed_tex: String = "res://assets/textures/tropical_fern_bush_alpha.png" if ResourceLoader.exists("res://assets/textures/tropical_fern_bush_alpha.png") else "res://assets/textures/jungle_leaf_alpha.png"
	if ResourceLoader.exists(ch3_weed_tex):
		weed_mat.albedo_texture = ResourceLoader.load(ch3_weed_tex) as Texture2D
		weed_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		weed_mat.alpha_scissor_threshold = 0.36

	var weed_xforms: Array[Transform3D] = []
	var tries: int = 0
	while weed_xforms.size() < 240 and tries < 1400:
		tries += 1
		var wx: float = rng.randf_range(-68.0, 68.0)
		var wz: float = rng.randf_range(-74.0, 68.0)
		if TerrainBuilder.ch3_road_dist(wx, wz) < 2.2:
			continue
		if Vector2(wx + 2.0, wz - 4.0).length() < 8.0 or Vector2(wx + 46.0, wz + 12.0).length() < 7.5 or Vector2(wx - 48.0, wz + 22.0).length() < 7.5 or Vector2(wx, wz + 34.0).length() < 5.0:
			continue
		var in_house_pad: bool = false
		for hp_w: Vector2 in [
			Vector2(-20.0, 42.0), Vector2(-20.5, 31.2), Vector2(-33.5, 39.5), Vector2(-34.0, 29.0),
			Vector2(22.0, 38.0), Vector2(21.5, 27.2), Vector2(34.5, 36.5), Vector2(34.8, 25.8),
			Vector2(-21.5, 16.5), Vector2(-34.5, 14.5), Vector2(21.8, 15.8), Vector2(35.0, 13.5),
			Vector2(-20.0, -28.0), Vector2(-20.8, -39.0), Vector2(21.5, -26.5), Vector2(22.0, -37.8),
		]:
			if Vector2(wx - hp_w.x, wz - hp_w.y).length() < 6.8:
				in_house_pad = true
				break
		if in_house_pad:
			continue
		var wy: float = TerrainBuilder.height_at(wx, wz, false)
		var sc: float = rng.randf_range(0.65, 1.38)
		var wb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.75, 1.25), sc))
		weed_xforms.append(Transform3D(wb, Vector3(wx, wy - 0.05, wz)))

	var weed_mm: MultiMesh = MultiMesh.new()
	weed_mm.transform_format = MultiMesh.TRANSFORM_3D
	weed_mm.mesh = weed_mesh
	weed_mm.instance_count = weed_xforms.size()
	for i: int in range(weed_xforms.size()):
		weed_mm.set_instance_transform(i, weed_xforms[i])
	var weed_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	weed_mmi.name = "Ch3TallWeedsMM"
	weed_mmi.multimesh = weed_mm
	weed_mmi.material_override = weed_mat
	weed_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weed_mmi.visibility_range_end = 34.0
	parent.add_child(weed_mmi)

	# 2) MultiMesh Papan Kayu & Tiang Pagar Roboh Berserakan (1 draw call!)
	var plank_mesh: BoxMesh = BoxMesh.new()
	plank_mesh.size = Vector3(1.15, 0.05, 0.20)
	var plank_mm: MultiMesh = MultiMesh.new()
	plank_mm.transform_format = MultiMesh.TRANSFORM_3D
	plank_mm.mesh = plank_mesh
	var plank_count: int = 120
	plank_mm.instance_count = plank_count
	for i: int in range(plank_count):
		var px: float = rng.randf_range(-62.0, 62.0)
		var pz: float = rng.randf_range(-68.0, 64.0)
		var py: float = TerrainBuilder.height_at(px, pz, false)
		var pb: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.0, TAU), rng.randf_range(-0.08, 0.08))).scaled(Vector3(rng.randf_range(0.65, 1.45), 1.0, rng.randf_range(0.75, 1.35)))
		plank_mm.set_instance_transform(i, Transform3D(pb, Vector3(px, py + 0.03, pz)))
	var plank_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	plank_mmi.name = "Ch3DebrisPlanksMM"
	plank_mmi.multimesh = plank_mm
	plank_mmi.material_override = mats["wood"]
	plank_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plank_mmi.visibility_range_end = 38.0
	parent.add_child(plank_mmi)

	# 3) MultiMesh Tumpukan Daun Kering & Puing (1 draw call!)
	var leaf_mesh: CylinderMesh = CylinderMesh.new()
	leaf_mesh.top_radius = 0.24
	leaf_mesh.bottom_radius = 0.56
	leaf_mesh.height = 0.14
	leaf_mesh.radial_segments = 7
	var leaf_mat: StandardMaterial3D = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.26, 0.19, 0.11)
	leaf_mat.roughness = 0.96
	var leaf_mm: MultiMesh = MultiMesh.new()
	leaf_mm.transform_format = MultiMesh.TRANSFORM_3D
	leaf_mm.mesh = leaf_mesh
	var leaf_count: int = 90
	leaf_mm.instance_count = leaf_count
	for i: int in range(leaf_count):
		var lx: float = rng.randf_range(-60.0, 60.0)
		var lz: float = rng.randf_range(-70.0, 66.0)
		var ly: float = TerrainBuilder.height_at(lx, lz, false)
		var lb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(rng.randf_range(0.7, 1.5), rng.randf_range(0.6, 1.2), rng.randf_range(0.7, 1.5)))
		leaf_mm.set_instance_transform(i, Transform3D(lb, Vector3(lx, ly + 0.05, lz)))
	var leaf_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	leaf_mmi.name = "Ch3DryLeavesMM"
	leaf_mmi.multimesh = leaf_mm
	leaf_mmi.material_override = leaf_mat
	leaf_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf_mmi.visibility_range_end = 34.0
	parent.add_child(leaf_mmi)

	# 4) MultiMesh Batu Vulkanik Berlumut di Bahu Jalan & Tepi Halaman Dukuh Sela (1 draw call!)
	var rock_st: SurfaceTool = SurfaceTool.new()
	rock_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_rings: int = 5
	var r_segs: int = 8
	var r_pts: Array[Vector3] = []
	var r_uvs: Array[Vector2] = []
	for rr: int in range(r_rings + 1):
		var rv: float = float(rr) / float(r_rings)
		var rphi: float = rv * PI
		for rs: int in range(r_segs + 1):
			var ru: float = float(rs) / float(r_segs)
			var rth: float = ru * TAU
			var rdisp: float = 0.85 + 0.14 * sin(rth * 2.0 + rphi * 3.0) + 0.09 * cos(rth * 3.0 - rphi * 2.0)
			r_pts.append(Vector3(sin(rphi) * cos(rth) * rdisp, cos(rphi) * rdisp * 0.68 + 0.25, sin(rphi) * sin(rth) * rdisp))
			r_uvs.append(Vector2(ru * 2.0, rv * 2.0))
	var r_str: int = r_segs + 1
	for rr2: int in range(r_rings):
		for rs2: int in range(r_segs):
			var ri0: int = rr2 * r_str + rs2
			var ri1: int = ri0 + 1
			var ri2: int = ri0 + r_str
			var ri3: int = ri2 + 1
			rock_st.set_uv(r_uvs[ri0]); rock_st.add_vertex(r_pts[ri0])
			rock_st.set_uv(r_uvs[ri1]); rock_st.add_vertex(r_pts[ri1])
			rock_st.set_uv(r_uvs[ri2]); rock_st.add_vertex(r_pts[ri2])
			rock_st.set_uv(r_uvs[ri1]); rock_st.add_vertex(r_pts[ri1])
			rock_st.set_uv(r_uvs[ri3]); rock_st.add_vertex(r_pts[ri3])
			rock_st.set_uv(r_uvs[ri2]); rock_st.add_vertex(r_pts[ri2])
	rock_st.generate_normals()
	var rock_mat_ch3: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/cliff_rock_dark.png"):
		rock_mat_ch3.albedo_texture = ResourceLoader.load("res://assets/textures/cliff_rock_dark.png") as Texture2D
	rock_mat_ch3.albedo_color = Color(0.28, 0.31, 0.27)
	rock_mat_ch3.roughness = 0.95
	var rock_xforms: Array[Transform3D] = []
	var r_tries: int = 0
	while rock_xforms.size() < 55 and r_tries < 500:
		r_tries += 1
		var rkx: float = rng.randf_range(-62.0, 62.0)
		var rkz: float = rng.randf_range(-68.0, 64.0)
		if TerrainBuilder.ch3_road_dist(rkx, rkz) < 2.6:
			continue
		var rky: float = TerrainBuilder.height_at(rkx, rkz, false)
		var rkb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(rng.randf_range(0.45, 1.35), rng.randf_range(0.32, 0.85), rng.randf_range(0.45, 1.25)))
		rock_xforms.append(Transform3D(rkb, Vector3(rkx, rky - 0.12, rkz)))
	var rock_mm: MultiMesh = MultiMesh.new()
	rock_mm.transform_format = MultiMesh.TRANSFORM_3D
	rock_mm.mesh = rock_st.commit()
	rock_mm.instance_count = rock_xforms.size()
	for rki: int in range(rock_xforms.size()):
		rock_mm.set_instance_transform(rki, rock_xforms[rki])
	var rock_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rock_mmi.name = "Ch3MossyBouldersMM"
	rock_mmi.multimesh = rock_mm
	rock_mmi.material_override = rock_mat_ch3
	rock_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock_mmi.visibility_range_end = 42.0
	parent.add_child(rock_mmi)

	return {"weeds": weed_mmi, "planks": plank_mmi, "leaves": leaf_mmi, "boulders": rock_mmi}


static func _apply_ch3_cull(node: Node, max_dist: float, disable_small_shadow: bool = true) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			mi.visibility_range_end = max_dist
			mi.visibility_range_end_margin = 4.0
			if disable_small_shadow:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch.get_child_count() > 0:
			_apply_ch3_cull(ch, max_dist, disable_small_shadow)


static func build_chapter_3(parent: Node3D) -> Dictionary:
	var village_lanterns: Array[OmniLight3D] = []
	var result: Dictionary = {
		"house_lights": [],
		"village_lanterns": village_lanterns,
		"npcs": {},
		"buildings_count": 0,
	}

	var dark_mat: StandardMaterial3D = StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.04, 0.035, 0.035)
	dark_mat.roughness = 0.95

	var cloth_white: StandardMaterial3D = StandardMaterial3D.new()
	cloth_white.albedo_color = Color(0.68, 0.65, 0.56)
	cloth_white.roughness = 0.92

	var ritual_red: StandardMaterial3D = StandardMaterial3D.new()
	ritual_red.albedo_color = Color(0.46, 0.09, 0.07)
	ritual_red.roughness = 0.90

	var mats: Dictionary = {
		"wood": _make_mat("res://assets/textures/village_wood_aged.png", "", Color(0.56, 0.52, 0.46), 0.93, 0.0, Vector3(2.8, 2.2, 1.0)),
		"wall": _make_mat("res://assets/textures/village_house_wall.png", "", Color(0.62, 0.63, 0.56), 0.94, 0.0, Vector3(2.8, 2.0, 1.0)),
		"roof": _make_mat("res://assets/textures/house_roof_tile.png", "res://assets/textures/house_roof_tile_normal.png", Color(0.48, 0.44, 0.40), 0.91, 0.0, Vector3(4.0, 3.0, 1.0)),
		"door": _make_mat("res://assets/textures/village_door_wood.png", "", Color(0.50, 0.42, 0.36), 0.90, 0.0, Vector3(1.0, 1.0, 1.0)),
		"bark": _make_mat("res://assets/textures/mossy_bark.png", "res://assets/textures/mossy_bark_normal.png", Color(0.54, 0.56, 0.48), 0.95, 0.0, Vector3(2.0, 2.0, 1.0)),
		"stone": _make_mat("res://assets/textures/mossy_boulder.png", "res://assets/textures/mossy_boulder_normal.png", Color(0.56, 0.60, 0.54), 0.95, 0.0, Vector3(2.2, 2.0, 1.0)),
		"rust": _make_mat("res://assets/textures/rusted_metal.png", "res://assets/textures/rusted_metal_normal.png", Color(0.58, 0.50, 0.44), 0.88, 0.35, Vector3(3.0, 2.0, 1.0)),
		"tarp": _make_mat("res://assets/textures/camp_tarp.png", "", Color(0.46, 0.52, 0.48), 0.90, 0.0, Vector3(2.0, 2.0, 1.0)),
		"dark": dark_mat,
	}

	var buildings_root: Node3D = Node3D.new()
	buildings_root.name = "DukuhSelaBuildings"
	parent.add_child(buildings_root)
	var b_count: int = 0

	# === #1 GARDU RONDA MIRING (dekat Gerbang Masuk Selatan) + Kentongan Interaktif + Lentera Redup #1 ===
	var gardu: Node3D = Node3D.new()
	gardu.name = "GarduRondaMiring"
	gardu.position = Vector3(-7.5, TerrainBuilder.height_at(-7.5, 60.5, false), 60.5)
	gardu.rotation_degrees = Vector3(0.0, 22.0, -2.5)
	buildings_root.add_child(gardu)
	_spawn_box(gardu, "Floor", Vector3(0.0, 0.35, 0.0), Vector3(3.6, 0.18, 3.2), mats["wood"], true)
	for gx: float in [-1.55, 1.55]:
		for gz: float in [-1.35, 1.35]:
			_spawn_box(gardu, "Post_%d_%d" % [int(gx * 10), int(gz * 10)], Vector3(gx, 1.45, gz), Vector3(0.18, 2.4, 0.18), mats["bark"], true)
	var g_roof: MeshInstance3D = _spawn_box(gardu, "Roof", Vector3(0.0, 2.75, 0.0), Vector3(4.3, 0.12, 3.9), mats["rust"], false)
	g_roof.rotation_degrees = Vector3(12.0, 0.0, -4.0)
	_spawn_box(gardu, "Bench", Vector3(0.0, 0.65, -1.05), Vector3(2.8, 0.12, 0.52), mats["wood"], true)
	if not _try_spawn_glb(gardu, "res://assets/models/props_ch3/ch3_wooden_kentongan.glb", Vector3(1.52, 1.56, 1.32), Vector3(1.12, 1.12, 1.12), -0.35):
		var kent_mesh: MeshInstance3D = _spawn_box(gardu, "KentonganMesh", Vector3(1.52, 1.55, 1.32), Vector3(0.24, 0.92, 0.24), mats["bark"], false)
		kent_mesh.rotation_degrees = Vector3(4.0, 0.0, -6.0)
	_try_spawn_glb(gardu, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(1.2, 2.08, 1.1), Vector3(1.12, 1.12, 1.12), 0.0)
	_try_spawn_glb(gardu, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-0.65, 0.72, -1.02), Vector3(1.15, 1.15, 1.15), 0.42)
	_spawn_invisible_interactable(
		gardu, "KentonganObj", "Pukul Kentongan Tua", "ch3_kentongan",
		Vector3(1.52, 1.50, 1.32), Vector3(1.0, 1.4, 1.0), false, false
	)
	ChapterHelpers.spawn_survival_pickup(gardu, "Ch3PickupGarduWater", Vector3(0.85, 0.72, -1.02), "bamboo_water", "Ambil Air Bambu Pos Ronda", 0.35)
	var l1: OmniLight3D = _spawn_local_light(gardu, "GarduLantern", Vector3(1.2, 2.25, 1.1), Color(1.0, 0.68, 0.30), 1.45, 15.0)
	_apply_ch3_cull(gardu, 46.0, true)
	village_lanterns.append(l1)
	b_count += 1

	# === #2 BALAI DESA TUA (Atap sebagian bolong, kursi berantakan, papan nama pudar, Petunjuk #1) + Lentera Redup #2 ===
	var balai: Node3D = Node3D.new()
	balai.name = "BalaiDesaTua"
	balai.position = Vector3(-2.0, TerrainBuilder.height_at(-2.0, 4.0, false), 4.0)
	buildings_root.add_child(balai)
	_spawn_box(balai, "Floor", Vector3(0.0, 0.18, 0.0), Vector3(11.2, 0.38, 8.2), mats["stone"], true)
	for px: float in [-4.9, 0.0, 4.9]:
		for pz: float in [-3.5, 3.5]:
			var p: MeshInstance3D = _spawn_box(balai, "Pillar_%d_%d" % [int(px * 10), int(pz * 10)], Vector3(px, 2.05, pz), Vector3(0.32, 3.6, 0.32), mats["bark"], true)
			if px > 3.0 and pz > 2.0:
				p.rotation_degrees.z = 5.5
	var b_roof_l: MeshInstance3D = _spawn_box(balai, "BalaiRoofL", Vector3(0.0, 4.35, -2.1), Vector3(12.2, 0.22, 5.4), mats["roof"], false)
	b_roof_l.rotation_degrees.x = -24.0
	var b_roof_r: MeshInstance3D = _spawn_box(balai, "BalaiRoofRPart", Vector3(-2.1, 4.35, 2.1), Vector3(8.0, 0.22, 5.4), mats["roof"], false)
	b_roof_r.rotation_degrees.x = 24.0
	for ri: int in range(3):
		var raf: MeshInstance3D = _spawn_box(balai, "BalaiRafter_%d" % ri, Vector3(2.4 + float(ri) * 1.15, 4.25, 2.0), Vector3(0.14, 0.16, 4.8), mats["bark"], false)
		raf.rotation_degrees = Vector3(24.0, 0.0, float(ri - 1) * 5.0)
	# Kursi rotan kayu jati berantakan (Blender GLB) & meja arsip tua
	var balai_props: Node3D = Node3D.new()
	balai_props.name = "BalaiSmallProps"
	balai.add_child(balai_props)
	for ci: int in range(4):
		var cx_b: float = -3.2 + float(ci) * 1.85
		var cz_b: float = 0.8 - float(ci % 2) * 1.6
		if not _try_spawn_glb(balai_props, "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(cx_b, 0.37, cz_b), Vector3(1.08, 1.08, 1.08), deg_to_rad(18.0 + float(ci) * 37.0)):
			var ch: MeshInstance3D = _spawn_box(balai_props, "BalaiChair_%d" % ci, Vector3(cx_b, 0.56, cz_b), Vector3(0.56, 0.52, 0.56), mats["wood"], false)
			ch.rotation_degrees = Vector3(0.0, 18.0 + float(ci) * 37.0, 0.0)
	_spawn_box(balai, "BalaiDesk", Vector3(-1.4, 0.78, -1.5), Vector3(1.85, 0.84, 0.88), mats["wood"], true)
	_try_spawn_glb(balai_props, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-2.02, 1.20, -1.46), Vector3(1.15, 1.15, 1.15), 0.35)
	_try_spawn_glb(balai_props, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-0.78, 1.20, -1.32), Vector3(1.12, 1.12, 1.12), -0.5)
	# Papan nama pudar miring bertekstur cat kelupas kustom (diturunkan ke y=2.76 di bawah lis atap agar tidak terpotong atap)
	var sign_board: MeshInstance3D = _spawn_box(balai, "BalaiSignBoard", Vector3(0.0, 2.76, 3.92), Vector3(4.6, 0.96, 0.10), mats["wood"], false)
	sign_board.rotation_degrees.z = -3.5
	if ResourceLoader.exists("res://assets/textures/ch3_balai_desa_sign.png"):
		var bs_mat: StandardMaterial3D = StandardMaterial3D.new()
		bs_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch3_balai_desa_sign.png") as Texture2D
		bs_mat.roughness = 0.88
		var bs_quad: MeshInstance3D = _spawn_textured_quad(balai, "BalaiSignFace", Vector3(0.0, 2.76, 3.98), Vector2(4.48, 0.90), 0.0, bs_mat)
		bs_quad.rotation_degrees.z = -3.5
	else:
		var sign_lbl: Label3D = Label3D.new()
		sign_lbl.text = "BALAI DESA DUKUH SELA"
		sign_lbl.font_size = 42
		sign_lbl.pixel_size = 0.0082
		sign_lbl.modulate = Color(0.80, 0.74, 0.58)
		sign_lbl.outline_size = 8
		sign_lbl.position = Vector3(0.0, 2.76, 3.99)
		sign_lbl.rotation_degrees.z = -3.5
		balai.add_child(sign_lbl)
	# Petunjuk #1: Buku Daftar Warga Hilang
	_spawn_interactable(
		balai, "ClueDaftarWarga", "Periksa Buku Daftar Warga Hilang", "ch3_clue_daftar",
		Vector3(-1.4, 1.32, -1.5), Vector3(0.65, 0.25, 0.48),
		Color(0.55, 0.38, 0.20), "res://assets/models/darma_logbook.glb", true, false
	)
	# Puzzle #2: Peti Besi Arsip Kades Dukuh Sela (Gembok 4 Digit 1815)
	_try_spawn_glb(balai_props, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(1.85, 0.37, -1.65), Vector3(1.05, 1.05, 1.05), -0.18)
	_try_spawn_glb(balai_props, "res://assets/models/props_ch1/ch1_rusty_chain_padlock.glb", Vector3(1.85, 0.78, -1.22), Vector3(0.95, 0.95, 0.95), 0.0)
	_spawn_invisible_interactable(
		balai, "Ch3KadesLockbox", "Buka Peti Arsip Kades (Gembok 4 Digit)", "ch3_kades_lockbox",
		Vector3(1.85, 0.78, -1.55), Vector3(1.35, 1.25, 1.35), false, false
	)
	_try_spawn_glb(balai_props, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-4.2, 2.75, 2.8), Vector3(1.15, 1.15, 1.15), 0.0)
	var l2: OmniLight3D = _spawn_local_light(balai, "BalaiLantern", Vector3(-4.2, 2.95, 2.8), Color(1.0, 0.66, 0.28), 1.35, 16.0)
	_apply_ch3_cull(balai, 54.0, false)
	_apply_ch3_cull(balai_props, 28.0, true)
	village_lanterns.append(l2)
	b_count += 1

	# === #3 LANGGAR / MUSHOLA TUA TERBENGKALAI (Barat — tempat Sari bersembunyi, gelap total) ===
	var langgar: Node3D = Node3D.new()
	langgar.name = "LanggarTuaBarat"
	langgar.position = Vector3(-46.0, TerrainBuilder.height_at(-46.0, -12.0, false), -12.0)
	langgar.rotation_degrees.y = 90.0
	buildings_root.add_child(langgar)
	_spawn_box(langgar, "Floor", Vector3(0.0, 0.36, 0.0), Vector3(7.6, 0.72, 7.0), mats["stone"], true)
	_spawn_box(langgar, "Room", Vector3(0.0, 2.25, -0.7), Vector3(7.0, 3.1, 5.2), mats["wall"], true)
	_spawn_box(langgar, "DoorVoid", Vector3(0.0, 1.65, 1.92), Vector3(1.4, 2.1, 0.12), mats["dark"], false)
	for sx: float in [-3.1, 3.1]:
		_spawn_box(langgar, "PorchCol_%d" % int(sx * 10), Vector3(sx, 2.2, 3.15), Vector3(0.22, 3.0, 0.22), mats["bark"], true)
	var lr_l: MeshInstance3D = _spawn_box(langgar, "RoofLowL", Vector3(0.0, 4.15, -1.9), Vector3(8.6, 0.20, 4.8), mats["roof"], false)
	lr_l.rotation_degrees.x = -24.0
	var lr_r: MeshInstance3D = _spawn_box(langgar, "RoofLowR", Vector3(0.0, 4.15, 1.9), Vector3(8.6, 0.20, 4.8), mats["roof"], false)
	lr_r.rotation_degrees.x = 24.0
	_spawn_box(langgar, "RoofCap", Vector3(0.0, 5.25, -0.2), Vector3(3.8, 0.95, 3.4), mats["roof"], false)
	# Bedug kayu jati tua di atas penyangga X (Blender GLB) + lentera padam di serambi
	if not _try_spawn_glb(langgar, "res://assets/models/props_ch3/ch3_langgar_bedug.glb", Vector3(-2.05, 0.72, 2.45), Vector3(1.05, 1.05, 1.05), 0.28):
		var bedug: MeshInstance3D = _spawn_box(langgar, "BedugTua", Vector3(-2.1, 1.35, 2.45), Vector3(0.95, 0.85, 1.35), mats["bark"], true)
		bedug.rotation_degrees = Vector3(0.0, 16.0, -5.0)
	_spawn_invisible_collider(langgar, "BedugCol", Vector3(-2.05, 1.38, 2.45), Vector3(1.0, 1.30, 1.38))
	_try_spawn_glb(langgar, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(1.85, 0.72, 2.55), Vector3(1.18, 1.18, 1.18), -0.7)
	_apply_ch3_cull(langgar, 50.0, true)
	b_count += 1

	# === #4 WARUNG / GUDANG KAYU TUA (Timur — tempat Jaka terluka, gelap total) ===
	var gudang: Node3D = Node3D.new()
	gudang.name = "WarungGudangTimur"
	gudang.position = Vector3(48.0, TerrainBuilder.height_at(48.0, -22.0, false), -22.0)
	gudang.rotation_degrees.y = -90.0
	buildings_root.add_child(gudang)
	_spawn_box(gudang, "Floor", Vector3(0.0, 0.16, 0.0), Vector3(8.4, 0.32, 6.0), mats["stone"], true)
	_spawn_box(gudang, "Body", Vector3(0.0, 1.75, -0.4), Vector3(8.0, 2.9, 4.8), mats["wood"], true)
	var gd_roof: MeshInstance3D = _spawn_box(gudang, "Roof", Vector3(0.0, 3.45, 0.1), Vector3(9.0, 0.14, 6.8), mats["rust"], false)
	gd_roof.rotation_degrees = Vector3(13.0, 0.0, 2.5)
	var gd_tarp: MeshInstance3D = _spawn_box(gudang, "TarpOverhang", Vector3(1.2, 2.25, 2.75), Vector3(5.2, 0.05, 2.1), mats["tarp"], false)
	gd_tarp.rotation_degrees = Vector3(24.0, -4.0, -6.0)
	for li: int in range(3):
		var lg: MeshInstance3D = _spawn_box(gudang, "TimberLog_%d" % li, Vector3(-2.6, 0.35 + float(li) * 0.28, 3.4 + float(li) * 0.30), Vector3(2.8, 0.34, 0.34), mats["bark"], true)
		lg.rotation_degrees.y = 12.0 + float(li) * 6.0
	# Gerobak kayu ditinggal + peti logistik & meja makan warung terbengkalai (Blender GLB)
	_try_spawn_glb(gudang, "res://assets/models/props_ch3/ch3_village_handcart.glb", Vector3(3.15, 0.0, 3.65), Vector3(1.05, 1.05, 1.05), -0.45)
	_try_spawn_glb(gudang, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(2.15, 0.32, 2.35), Vector3(1.0, 1.0, 1.0), 0.18)
	_try_spawn_glb(gudang, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(0.55, 0.32, 2.45), Vector3(1.05, 1.05, 1.05), -0.25)
	_apply_ch3_cull(gudang, 50.0, true)
	b_count += 1

	# === #5..#22: OVERHAUL 16 RUMAH WARGA DUKUH SELA (Arsitektur 5 Tipe Desa Kalirejo termasuk Rumah 2 Lantai + 2 Warung Pinggir Jalan) ===
	var house_specs: Array[Dictionary] = [
		# Klaster Selatan Barat (mengapit jalan utama & Gang Barat)
		{"name": "RumahSelatanBarat", "pos": Vector2(-20.0, 42.0), "yaw": 82.0, "var": 0, "w": 7.8, "d": 6.4, "h": 3.22},
		{"name": "RumahGangSelatanBaratA", "pos": Vector2(-20.5, 30.8), "yaw": 90.0, "var": 4, "w": 8.0, "d": 6.5, "h": 3.25},
		{"name": "RumahGangSelatanBaratB", "pos": Vector2(-34.2, 39.8), "yaw": 88.0, "var": 3, "w": 7.2, "d": 6.0, "h": 3.16},
		{"name": "RumahGangSelatanBaratC", "pos": Vector2(-34.5, 28.8), "yaw": 94.0, "var": 2, "w": 7.6, "d": 6.2, "h": 3.20},
		# Klaster Selatan Timur (mengapit jalan utama & Gang Timur)
		{"name": "RumahSelatanTimur", "pos": Vector2(22.0, 38.2), "yaw": -90.0, "var": 4, "w": 8.2, "d": 6.6, "h": 3.28},
		{"name": "RumahGangSelatanTimurA", "pos": Vector2(21.5, 26.8), "yaw": -86.0, "var": 0, "w": 7.6, "d": 6.2, "h": 3.20},
		{"name": "RumahGangSelatanTimurB", "pos": Vector2(35.0, 36.8), "yaw": -92.0, "var": 1, "w": 7.4, "d": 6.1, "h": 3.18},
		{"name": "RumahGangSelatanTimurC", "pos": Vector2(35.2, 25.4), "yaw": -88.0, "var": 3, "w": 7.2, "d": 6.0, "h": 3.16},
		# Klaster Tengah (mengapit Balai Desa menuju Langgar Barat & Warung Timur)
		{"name": "RumahTengahBaratA", "pos": Vector2(-21.8, 16.5), "yaw": 86.0, "var": 2, "w": 7.6, "d": 6.4, "h": 3.22},
		{"name": "RumahTengahBaratB", "pos": Vector2(-35.2, 14.5), "yaw": 92.0, "var": 1, "w": 7.4, "d": 6.2, "h": 3.18},
		{"name": "RumahTengahTimurA", "pos": Vector2(22.0, 15.8), "yaw": -94.0, "var": 1, "w": 7.6, "d": 6.2, "h": 3.20},
		{"name": "RumahTengahTimurB", "pos": Vector2(35.5, 13.5), "yaw": -86.0, "var": 4, "w": 8.0, "d": 6.4, "h": 3.26},
		# Klaster Utara (mengapit Sumur Tua & jalan utara)
		{"name": "RumahUtaraBarat", "pos": Vector2(-20.5, -27.5), "yaw": 92.0, "var": 3, "w": 7.2, "d": 6.0, "h": 3.16},
		{"name": "RumahUtaraBaratB", "pos": Vector2(-21.2, -39.2), "yaw": 84.0, "var": 4, "w": 8.0, "d": 6.5, "h": 3.26},
		{"name": "RumahUtaraTimur", "pos": Vector2(21.8, -26.2), "yaw": -88.0, "var": 0, "w": 7.8, "d": 6.4, "h": 3.22},
		{"name": "RumahUtaraTimurB", "pos": Vector2(22.2, -38.0), "yaw": -94.0, "var": 2, "w": 7.6, "d": 6.2, "h": 3.20},
	]
	for spec: Dictionary in house_specs:
		var hp: Vector2 = spec["pos"]
		var hy: float = TerrainBuilder.height_at(hp.x, hp.y, false)
		_build_abandoned_village_house(
			buildings_root, str(spec["name"]), Vector3(hp.x, hy, hp.y),
			float(spec["yaw"]), int(spec["var"]), float(spec["w"]), float(spec["d"]), float(spec["h"]), mats
		)
		b_count += 1
	# Tambahan 2 Warung / Kios Pinggir Jalan bergaya Desa Kalirejo di poros utama Dukuh Sela
	var vhb_ch3: GDScript = load("res://scripts/world/village_house_builder.gd") as GDScript
	var ch3_warungs: Array[Dictionary] = [
		{"name": "WarungKopiDukuhSela", "x": 16.5, "z": 50.5, "yaw": -90.0, "sign": "WARUNG KOPI & MIE", "awn": 1, "w": 6.4, "d": 4.8},
		{"name": "KiosKelontongDukuhSela", "x": -18.5, "z": -14.0, "yaw": 90.0, "sign": "TOKO SEMBAKO WIRO", "awn": 3, "w": 6.4, "d": 4.8},
	]
	for cw: Dictionary in ch3_warungs:
		var cwx: float = float(cw["x"])
		var cwz: float = float(cw["z"])
		var cwy: float = TerrainBuilder.height_at(cwx, cwz, false)
		vhb_ch3.call(
			"build_roadside_warung", buildings_root, str(cw["name"]), Vector3(cwx, cwy, cwz),
			float(cw["yaw"]), str(cw["sign"]), int(cw["awn"]), float(cw["w"]), float(cw["d"])
		)
		b_count += 1
	result["buildings_count"] = b_count

	# Petunjuk #2: Pesan & Foto Terakhir Warga di teras Rumah Selatan-Barat
	var p2y: float = TerrainBuilder.height_at(-14.2, 42.6, false)
	var note_prop: MeshInstance3D = MeshInstance3D.new()
	note_prop.name = "Ch3PesanWargaMesh"
	var np: PlaneMesh = PlaneMesh.new()
	np.size = Vector2(0.45, 0.52)
	note_prop.mesh = np
	note_prop.position = Vector3(-14.2, p2y + 0.08, 42.6)
	note_prop.rotation_degrees.y = 28.0
	var np_mat: StandardMaterial3D = StandardMaterial3D.new()
	np_mat.roughness = 0.92
	np_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists("res://assets/textures/torn_note_nakas.png"):
		np_mat.albedo_texture = ResourceLoader.load("res://assets/textures/torn_note_nakas.png") as Texture2D
		np_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		np_mat.alpha_scissor_threshold = 0.35
	else:
		np_mat.albedo_color = Color(0.84, 0.76, 0.56)
	note_prop.material_override = np_mat
	parent.add_child(note_prop)
	_spawn_invisible_interactable(
		parent, "CluePesanWarga", "Baca Pesan & Foto Terakhir Warga", "ch3_clue_pesan",
		Vector3(-14.2, p2y + 0.55, 42.6), Vector3(1.5, 1.4, 1.5), true, false
	)
	# Catatan Lore Tambahan #1: Catatan Bidan Desa di teras Rumah Selatan-Timur (foreshadowing Ch4)
	var nk_y: float = TerrainBuilder.height_at(15.8, 38.2, false)
	var nk_mesh: MeshInstance3D = MeshInstance3D.new()
	nk_mesh.name = "Ch3NoteKlinikMesh"
	nk_mesh.mesh = np
	nk_mesh.position = Vector3(15.8, nk_y + 0.08, 38.2)
	nk_mesh.rotation_degrees.y = -32.0
	nk_mesh.material_override = np_mat
	parent.add_child(nk_mesh)
	_spawn_invisible_interactable(
		parent, "Ch3NoteKlinikObj", "Baca Catatan Bidan Desa", "ch3_note_klinik",
		Vector3(15.8, nk_y + 0.55, 38.2), Vector3(1.5, 1.4, 1.5), true, false
	)
	# Catatan Lore Tambahan #2: Surat Robek Pak Kades di teras Rumah Utara-Barat (foreshadowing Ch5-Ch6)
	var nd_y: float = TerrainBuilder.height_at(-15.0, -27.2, false)
	var nd_mesh: MeshInstance3D = MeshInstance3D.new()
	nd_mesh.name = "Ch3NoteKadesMesh"
	nd_mesh.mesh = np
	nd_mesh.position = Vector3(-15.0, nd_y + 0.08, -27.2)
	nd_mesh.rotation_degrees.y = 64.0
	nd_mesh.material_override = np_mat
	parent.add_child(nd_mesh)
	_spawn_invisible_interactable(
		parent, "Ch3NoteKadesObj", "Baca Surat Robek Pak Kades", "ch3_note_kades",
		Vector3(-15.0, nd_y + 0.55, -27.2), Vector3(1.5, 1.4, 1.5), true, false
	)

	# === SUMUR TUA BERLUMUT (0, -34) + Petunjuk #3: Jejak Sesajen Tua ===
	var well: Node3D = Node3D.new()
	well.name = "SumurTuaBerlumut"
	var wy: float = TerrainBuilder.height_at(0.0, -34.0, false)
	well.position = Vector3(0.0, wy, -34.0)
	parent.add_child(well)
	var well_ring: MeshInstance3D = MeshInstance3D.new()
	var w_cyl: CylinderMesh = CylinderMesh.new()
	w_cyl.top_radius = 1.15
	w_cyl.bottom_radius = 1.25
	w_cyl.height = 0.95
	w_cyl.radial_segments = 14
	well_ring.mesh = w_cyl
	well_ring.position = Vector3(0.0, 0.46, 0.0)
	well_ring.material_override = mats["stone"]
	well.add_child(well_ring)
	var well_hole: MeshInstance3D = MeshInstance3D.new()
	var wh_cyl: CylinderMesh = CylinderMesh.new()
	wh_cyl.top_radius = 0.86
	wh_cyl.bottom_radius = 0.86
	wh_cyl.height = 0.06
	wh_cyl.radial_segments = 14
	well_hole.mesh = wh_cyl
	well_hole.position = Vector3(0.0, 0.93, 0.0)
	well_hole.material_override = mats["dark"]
	well.add_child(well_hole)
	_spawn_box(well, "WellPostL", Vector3(-1.12, 1.35, 0.0), Vector3(0.16, 2.7, 0.16), mats["bark"], true)
	var wp_r: MeshInstance3D = _spawn_box(well, "WellPostR", Vector3(1.12, 1.35, 0.0), Vector3(0.16, 2.7, 0.16), mats["bark"], true)
	wp_r.rotation_degrees.z = 5.0
	var w_beam: MeshInstance3D = _spawn_box(well, "WellBeam", Vector3(0.0, 2.65, 0.0), Vector3(2.8, 0.18, 0.18), mats["wood"], false)
	w_beam.rotation_degrees.z = -3.0
	_try_spawn_glb(well, "res://assets/models/props_ch3/ch3_well_pulley_bucket.glb", Vector3.ZERO, Vector3.ONE, 0.0)
	_apply_ch3_cull(well, 42.0, true)
	_spawn_interactable(
		parent, "ClueSesajenSumur", "Periksa Jejak Sesajen Tua di Tepi Sumur", "ch3_clue_sesajen",
		Vector3(0.0, wy + 0.02, -32.2), Vector3(0.78, 0.32, 0.78),
		Color(0.46, 0.22, 0.12), "res://assets/models/props_ch1/ch1_ritual_offering.glb", true, false
	)
	ChapterHelpers.spawn_survival_pickup(parent, "Ch3PickupWellBerry", Vector3(2.2, TerrainBuilder.height_at(2.2, -31.8, false), -31.8), "berry", "Ambil Buah Berry Tepi Sumur", 0.4)
	ChapterHelpers.spawn_survival_pickup(parent, "Ch3PickupClinicHerb", Vector3(17.4, TerrainBuilder.height_at(17.4, 38.2, false), 38.2), "herb", "Ambil Daun Herbal Bekas Klinik", -0.5)
	ChapterHelpers.spawn_survival_pickup(parent, "Ch3PickupVillageHoney", Vector3(-15.8, TerrainBuilder.height_at(-15.8, 39.8, false), 39.8), "honey", "Ambil Sarang Madu Liar", 0.8)

	# === GERBANG SEGEL UTARA (0, -74) — Nuansa Ritual Kuno + Lentera Minyak Redup #3 ===
	var gate_n: Node3D = Node3D.new()
	gate_n.name = "GerbangSegelUtara"
	gate_n.position = Vector3(0.0, TerrainBuilder.height_at(0.0, -74.0, false), -74.0)
	parent.add_child(gate_n)
	_spawn_box(gate_n, "PillarL", Vector3(-3.0, 2.5, 0.0), Vector3(0.72, 5.0, 0.72), mats["stone"], true)
	_spawn_box(gate_n, "PillarR", Vector3(3.0, 2.5, 0.0), Vector3(0.72, 5.0, 0.72), mats["stone"], true)
	_spawn_box(gate_n, "CrossBeam", Vector3(0.0, 4.75, 0.0), Vector3(7.4, 0.56, 0.68), mats["bark"], false)
	_spawn_box(gate_n, "SealPlaque", Vector3(0.0, 4.75, 0.36), Vector3(1.76, 0.90, 0.08), ritual_red, false)
	if ResourceLoader.exists("res://assets/textures/ch3_seal_plaque.png"):
		var sp_mat: StandardMaterial3D = StandardMaterial3D.new()
		sp_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch3_seal_plaque.png") as Texture2D
		sp_mat.roughness = 0.86
		_spawn_textured_quad(gate_n, "SealPlaqueFace", Vector3(0.0, 4.75, 0.41), Vector2(1.68, 0.84), 0.0, sp_mat)
	# Kain putih sesajen pudar menggantung + jimat penolak bala & lingga pengapit (Blender GLB)
	for kx: float in [-1.8, -0.6, 0.6, 1.8]:
		var cloth: MeshInstance3D = _spawn_box(gate_n, "RitualCloth_%d" % int(kx * 10), Vector3(kx, 3.85, 0.28), Vector3(0.28, 1.25, 0.03), cloth_white, false)
		cloth.rotation_degrees = Vector3(5.0, 0.0, kx * 3.0)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-1.2, 4.48, 0.34), Vector3(1.25, 1.25, 1.25), 0.0)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(1.2, 4.48, 0.34), Vector3(1.25, 1.25, 1.25), 0.0)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 3.22, 0.42), Vector3(1.18, 1.18, 1.18), 0.0)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(-4.15, 0.0, 1.1), Vector3(1.12, 1.12, 1.12), 0.28)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(4.15, 0.0, 1.1), Vector3(1.12, 1.12, 1.12), -0.28)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-2.85, 0.02, 1.25), Vector3(1.28, 1.28, 1.28), 0.2)
	_try_spawn_glb(gate_n, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(2.85, 0.02, 1.25), Vector3(1.28, 1.28, 1.28), -0.3)
	var l3: OmniLight3D = _spawn_local_light(gate_n, "SealLantern", Vector3(0.0, 3.4, 0.8), Color(0.95, 0.28, 0.20), 1.4, 15.0)
	_apply_ch3_cull(gate_n, 52.0, true)
	village_lanterns.append(l3)

	# === JEJAK KEPANIKAN WARGA DUKUH SELA (Gerobak ditinggal, sepeda onthel, bale-bale teras) ===
	var panic_root: Node3D = Node3D.new()
	panic_root.name = "DukuhSelaPanicProps"
	parent.add_child(panic_root)
	var hc_y: float = TerrainBuilder.height_at(6.8, 24.0, false)
	_try_spawn_glb(panic_root, "res://assets/models/props_ch3/ch3_village_handcart.glb", Vector3(6.8, hc_y, 24.0), Vector3(1.06, 1.06, 1.06), 0.72)
	_spawn_invisible_collider(panic_root, "LaneHandcartCol", Vector3(6.8, hc_y + 0.55, 24.0), Vector3(1.3, 1.1, 1.9))
	var bk1_y: float = TerrainBuilder.height_at(-8.4, 32.5, false)
	_try_spawn_glb(panic_root, "res://assets/models/props_ch3/ch3_abandoned_bicycle.glb", Vector3(-8.4, bk1_y, 32.5), Vector3(1.05, 1.05, 1.05), 0.85)
	var bk2_y: float = TerrainBuilder.height_at(11.2, -10.8, false)
	_try_spawn_glb(panic_root, "res://assets/models/props_ch3/ch3_abandoned_bicycle.glb", Vector3(11.2, bk2_y, -10.8), Vector3(1.05, 1.05, 1.05), -1.15)
	var bl1_y: float = TerrainBuilder.height_at(-13.8, 16.5, false)
	_try_spawn_glb(panic_root, "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(-13.8, bl1_y, 16.5), Vector3(1.08, 1.08, 1.08), 1.45)
	var bl2_y: float = TerrainBuilder.height_at(15.2, -26.5, false)
	_try_spawn_glb(panic_root, "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(15.2, bl2_y, -26.5), Vector3(1.08, 1.08, 1.08), -1.30)
	_apply_ch3_cull(panic_root, 30.0, true)

	# === GERBANG SELATAN DESA (0, 72) — Titik Masuk Bima & Kedatangan Pak Hendra ===
	var gate_s: Node3D = Node3D.new()
	gate_s.name = "GerbangSelatanDesa"
	gate_s.position = Vector3(0.0, TerrainBuilder.height_at(0.0, 72.0, false), 72.0)
	parent.add_child(gate_s)
	_spawn_box(gate_s, "PillarL", Vector3(-3.0, 2.2, 0.0), Vector3(0.54, 4.4, 0.54), mats["bark"], true)
	_spawn_box(gate_s, "PillarR", Vector3(3.0, 2.2, 0.0), Vector3(0.54, 4.4, 0.54), mats["bark"], true)
	_spawn_box(gate_s, "CrossBeam", Vector3(0.0, 4.15, 0.0), Vector3(7.0, 0.44, 0.52), mats["wood"], false)
	_apply_ch3_cull(gate_s, 48.0, true)

	# === 3 GERBANG SUB-ZONA PINGGIRAN DUKUH SELA (Eksplorasi Bolak-Balik Ala RE4) ===
	var sub_gates_cfg: Array[Dictionary] = [
		{
			"name": "GerbangLadangBarat",
			"pos": Vector3(-52.0, 0.0, 17.5),
			"rot_y": 90.0,
			"sign": "LADANG TEMBAKAU\n& GUDANG PENGERINGAN",
			"prompt": "Menuju Ladang Tembakau & Gudang Pengeringan",
			"action": "ch3_enter_ladang",
		},
		{
			"name": "GerbangSendangTimur",
			"pos": Vector3(50.0, 0.0, 10.0),
			"rot_y": -90.0,
			"sign": "PEMAKAMAN TUA\n& SENDANG KERAMAT",
			"prompt": "Menuju Pemakaman Tua & Sendang Keramat",
			"action": "ch3_enter_sendang",
		},
		{
			"name": "GerbangPosLerengSelatan",
			"pos": Vector3(22.0, 0.0, 54.0),
			"rot_y": 0.0,
			"sign": "JALAN LERENG\n& POS RONDA SELATAN",
			"prompt": "Menuju Jalan Lereng & Pos Ronda Selatan",
			"action": "ch3_enter_lereng",
		},
	]
	for sg_cfg: Dictionary in sub_gates_cfg:
		var sg_p: Vector3 = sg_cfg["pos"] as Vector3
		var sg_y: float = TerrainBuilder.height_at(sg_p.x, sg_p.z, false)
		var sg_node: Node3D = Node3D.new()
		sg_node.name = str(sg_cfg["name"])
		sg_node.position = Vector3(sg_p.x, sg_y, sg_p.z)
		sg_node.rotation_degrees.y = float(sg_cfg["rot_y"])
		parent.add_child(sg_node)
		_spawn_box(sg_node, "PostL", Vector3(-2.1, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mats["bark"], true)
		_spawn_box(sg_node, "PostR", Vector3(2.1, 1.65, 0.0), Vector3(0.32, 3.3, 0.32), mats["bark"], true)
		_spawn_box(sg_node, "TopBeam", Vector3(0.0, 3.18, 0.0), Vector3(4.9, 0.28, 0.34), mats["wood"], false)
		var sg_lbl: Label3D = Label3D.new()
		sg_lbl.text = str(sg_cfg["sign"])
		sg_lbl.position = Vector3(0.0, 3.18, 0.22)
		sg_lbl.font_size = 32
		sg_lbl.pixel_size = 0.008
		sg_lbl.modulate = Color(0.95, 0.89, 0.76)
		sg_lbl.outline_modulate = Color(0.10, 0.08, 0.06)
		sg_lbl.outline_size = 8
		sg_node.add_child(sg_lbl)
		_try_spawn_glb(sg_node, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-1.85, 2.38, 0.32), Vector3(1.0, 1.0, 1.0), 0.0)
		var sg_light: OmniLight3D = _spawn_local_light(sg_node, "SubGateLight", Vector3(-1.85, 2.25, 0.45), Color(1.0, 0.60, 0.26), 1.25, 12.0)
		village_lanterns.append(sg_light)
		_apply_ch3_cull(sg_node, 52.0, true)
		_spawn_invisible_interactable(
			parent,
			str(sg_cfg["name"]) + "Obj",
			str(sg_cfg["prompt"]),
			str(sg_cfg["action"]),
			Vector3(sg_p.x, sg_y + 1.1, sg_p.z),
			Vector3(3.2, 2.2, 3.2),
			false,
			false
		)

	# === Prop MultiMesh Terbengkalai (3 draw call saja!) ===
	var mms: Dictionary = _spawn_ch3_abandoned_multimeshes(parent, mats)
	result["multimeshes"] = mms

	# === 4 NPC Terpisah Jauh & Tersembunyi di Awal (Alur 5 Babak Investigasi!) ===
	var npcs: Dictionary = {}

	var sari_pos: Vector3 = Vector3(-50.8, TerrainBuilder.height_at(-50.8, -14.2, false), -14.2)
	npcs["sari"] = _spawn_animated_npc(
		parent, "NPC_Sari", "res://assets/models/npcs/npc_sari.glb",
		sari_pos, 55.0,
		"idle" if QuestManager.ch3_talked_sari else "crouching_idle",
		"Bicara dengan Sari", "ch3_talk_sari", 0.96, "sari"
	)

	var jaka_pos: Vector3 = Vector3(52.8, TerrainBuilder.height_at(52.8, -26.5, false), -26.5)
	npcs["jaka"] = _spawn_animated_npc(
		parent, "NPC_Jaka", "res://assets/models/npcs/npc_jaka.glb",
		jaka_pos, -135.0,
		"standing_arguing" if QuestManager.ch3_talked_jaka else "injured_idle",
		"Bicara dengan Jaka", "ch3_talk_jaka", 0.98, "jaka"
	)

	var darma_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, -70.5, false), -70.5)
	npcs["darma"] = _spawn_animated_npc(
		parent, "NPC_PakDarma", "res://assets/models/npcs/npc_pak_darma.glb",
		darma_pos, 0.0,
		"disappointed" if QuestManager.ch3_confronted_darma else "idle",
		"Hadapi Pak Darma", "ch3_confront_darma", 1.0, "pak_darma"
	)

	var hendra_pos: Vector3 = Vector3(0.0, TerrainBuilder.height_at(0.0, 64.0, false), 64.0)
	npcs["hendra"] = _spawn_animated_npc(
		parent, "NPC_PakHendra", "res://assets/models/npcs/npc_pak_hendra.glb",
		hendra_pos, 180.0,
		"pointing",
		"Hadapi Pak Hendra", "ch3_confront_hendra", 1.0, "pak_hendra_ch3"
	)

	# Awal desa kosong: sembunyikan semua NPC yang belum masuk babaknya
	for k: String in npcs.keys():
		var nd: Node3D = npcs[k].get("node", null) as Node3D
		var it: Interactable = npcs[k].get("interact", null) as Interactable
		var vis: bool = false
		match k:
			"sari":
				vis = QuestManager.is_ch3_clues_done() and QuestManager.ch3_kentongan_signal_done
			"jaka":
				vis = QuestManager.ch3_talked_sari
			"darma":
				vis = QuestManager.ch3_talked_jaka and QuestManager.ch3_kades_box_opened
			"hendra":
				vis = QuestManager.ch3_confronted_darma
		if nd != null:
			nd.visible = vis
		if it != null:
			it.collision_layer = 4 if vis else 0

	# Penampakan Siluet Warga Dukuh Sela di gang barat berkabut (lenyap saat Bima mendekat!)
	var ph3_y: float = TerrainBuilder.height_at(-23.5, 14.0, false)
	ChapterHelpers.spawn_phantom_npc(
		parent, "PhantomVillageApparition", "res://assets/models/npcs/npc_phantom_village.glb",
		Vector3(-23.5, ph3_y, 14.0), 90.0, "Zombie_Idle",
		"res://assets/audio/voices/voice_npc_phantom_village.ogg",
		"Bisikan Warga Dukuh Sela",
		"\"Kami tidak pernah mengungsi... kami diambil satu per satu saat malam turun...\"",
		12.5
	)
	# Optimasi DC & shadow hygiene Dukuh Sela Bab 3 (termasuk gerbang sub-zona, nol ubah visual di kabut malam)
	for ch3_n: Node in parent.get_children():
		var nm3: String = String(ch3_n.name)
		if nm3 == "TerrainMesh" or nm3.begins_with("Water") or nm3.begins_with("Phantom"):
			continue
		if nm3.begins_with("Ch3SubGate"):
			ChapterHelpers.apply_prop_cull(ch3_n, 58.0, 1.35, 28.0)
		else:
			ChapterHelpers.apply_prop_cull(ch3_n, 48.0, 1.65, 22.0)
	result["npcs"] = npcs
	return result


static func _build_bus_stop_shelter(parent: Node3D) -> void:
	# Halte Desa / Bus Stop di seberang selatan jalan aspal (z = 58.6), menghadap utara ke jalan & pos
	var shelter: Node3D = Node3D.new()
	shelter.name = "HalteDesaBusStop"
	var hx: float = -2.2
	var hz: float = 58.6
	shelter.position = Vector3(hx, TerrainBuilder.height_at(hx, hz, false), hz)
	parent.add_child(shelter)

	var metal_mat: StandardMaterial3D = _make_mat("res://assets/textures/rusted_metal.png", "res://assets/textures/rusted_metal_normal.png", Color(0.24, 0.34, 0.28), 0.72, 0.45, Vector3(2.0, 2.0, 1.0))
	var wood_mat: StandardMaterial3D = _make_mat("res://assets/textures/village_wood_aged.png", "", Color(0.68, 0.56, 0.44), 0.88, 0.0, Vector3(2.0, 1.5, 1.0))
	var conc_mat: StandardMaterial3D = _make_mat("res://assets/textures/weathered_wall.png", "res://assets/textures/weathered_wall_normal.png", Color(0.28, 0.29, 0.27), 0.92, 0.0, Vector3(2.5, 1.0, 1.0))
	var sign_mat: StandardMaterial3D = StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.95, 0.95, 0.92)
	sign_mat.roughness = 0.65
	if ResourceLoader.exists("res://assets/textures/bus_stop_sign.png"):
		sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/bus_stop_sign.png") as Texture2D

	# Lantai beton halte
	_spawn_box(shelter, "BasePad", Vector3(0.0, 0.08, 0.0), Vector3(4.6, 0.16, 2.4), conc_mat, true)
	# 4 tiang besi hijau tua
	for px: float in [-2.05, 2.05]:
		for pz: float in [-0.95, 0.95]:
			_spawn_box(shelter, "Post_%.1f_%.1f" % [px, pz], Vector3(px, 1.38, pz), Vector3(0.12, 2.6, 0.12), metal_mat, true)
	# Dinding belakang halte
	_spawn_box(shelter, "BackWall", Vector3(0.0, 1.30, 0.95), Vector3(4.1, 2.25, 0.10), metal_mat, true)
	# Bangku kayu tunggu penumpang
	_spawn_box(shelter, "BenchSeat", Vector3(0.0, 0.56, 0.48), Vector3(3.4, 0.09, 0.52), wood_mat, true)
	_spawn_box(shelter, "BenchLegL", Vector3(-1.35, 0.34, 0.48), Vector3(0.12, 0.40, 0.42), metal_mat, false)
	_spawn_box(shelter, "BenchLegR", Vector3(1.35, 0.34, 0.48), Vector3(0.12, 0.40, 0.42), metal_mat, false)
	# Atap seng miring
	var roof: MeshInstance3D = _spawn_box(shelter, "Roof", Vector3(0.0, 2.74, -0.05), Vector3(4.9, 0.12, 2.85), metal_mat, false)
	roof.rotation_degrees.x = -7.0
	# Papan nama HALTE DESA SEKTOR IV - WONO PETENG (pakai QuadMesh agar UV 0..1 utuh tanpa terpotong!)
	_spawn_box(shelter, "SignBoardFrame", Vector3(0.0, 3.24, -1.32), Vector3(3.15, 1.72, 0.10), metal_mat, false)
	for side_idx: int in range(2):
		var q_mi: MeshInstance3D = MeshInstance3D.new()
		q_mi.name = "SignFront_%d" % side_idx
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(2.96, 1.62)
		q_mi.mesh = qm
		q_mi.position = Vector3(0.0, 3.24, -1.38 if side_idx == 0 else -1.26)
		q_mi.rotation_degrees.y = 180.0 if side_idx == 0 else 0.0
		q_mi.material_override = sign_mat
		shelter.add_child(q_mi)
	# Tiang rambu bis kecil digeser bersih ke kanan atap halte & berhenti tepat di bawah bingkai rambu
	_spawn_box(shelter, "BusPole", Vector3(3.35, 1.18, -0.75), Vector3(0.09, 2.36, 0.09), metal_mat, true)
	_spawn_box(shelter, "PoleSignFrame", Vector3(3.35, 2.68, -0.75), Vector3(1.16, 0.68, 0.06), metal_mat, false)
	for p_side: int in range(2):
		var pq_mi: MeshInstance3D = MeshInstance3D.new()
		pq_mi.name = "PoleSignFront_%d" % p_side
		var pqm: QuadMesh = QuadMesh.new()
		pqm.size = Vector2(1.08, 0.60)
		pq_mi.mesh = pqm
		pq_mi.position = Vector3(3.35, 2.68, -0.79 if p_side == 0 else -0.71)
		pq_mi.rotation_degrees.y = 180.0 if p_side == 0 else 0.0
		pq_mi.material_override = sign_mat
		shelter.add_child(pq_mi)
	# Lampu halte redup hangat
	_spawn_local_light(shelter, "HalteLight", Vector3(0.0, 2.48, -0.15), Color(1.0, 0.80, 0.48), 1.35, 10.5)


static func _spawn_textured_quad(parent: Node3D, node_name: String, pos: Vector3, size: Vector2, rot_y_deg: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var qm: QuadMesh = QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	mi.position = pos
	mi.rotation_degrees.y = rot_y_deg
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func build_ch1_desa_penyangga(parent: Node3D) -> Dictionary:
	return build_ch1_kalirejo_hub(parent)


static func build_ch1_kantor_dinas(parent: Node3D) -> Dictionary:
	return build_ch1_kalirejo_hub(parent)


static func build_ch1_kalirejo_hub(parent: Node3D) -> Dictionary:
	# Gunakan 100% gedung, 5 ruangan, 6 pintu, parkiran belakang, jalan raya World 1, Halte, Warung & 4 rumah warga yang sama persis dengan Chapter 5
	return Ch5Builder.build_hq_complex(parent, true)


static func _spawn_forest_mushrooms(parent: Node3D) -> void:
	var mush_root: Node3D = Node3D.new()
	mush_root.name = "ForestMushrooms"
	parent.add_child(mush_root)
	var cap_mat: StandardMaterial3D = StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.76, 0.56, 0.34)
	cap_mat.roughness = 0.72
	var stem_mat: StandardMaterial3D = StandardMaterial3D.new()
	stem_mat.albedo_color = Color(0.86, 0.82, 0.72)
	stem_mat.roughness = 0.85
	var spots: Array[Vector2] = [
		Vector2(-9.5, 6.2), Vector2(-12.2, 2.4), Vector2(-11.0, -4.5), Vector2(-14.5, -9.0),
		Vector2(-8.2, -13.5), Vector2(-16.5, 8.5), Vector2(-18.0, -2.0), Vector2(-14.0, 14.5),
		Vector2(9.8, 5.5), Vector2(12.6, 1.2), Vector2(11.4, -5.8), Vector2(15.2, -10.5),
		Vector2(8.5, -14.2), Vector2(16.8, 9.2), Vector2(18.5, -1.5), Vector2(13.5, 15.2),
		Vector2(-6.5, 18.0), Vector2(6.8, 19.5), Vector2(-11.5, 24.0), Vector2(11.2, 25.0),
		Vector2(-15.0, 31.0), Vector2(14.5, 32.5), Vector2(-9.0, 38.0), Vector2(9.2, 39.0),
	]
	for i: int in range(spots.size()):
		var spot_key: String = "posko_d%d_m%d" % [GameManager.current_day, i]
		if QuestManager.is_mushroom_harvested(spot_key):
			continue
		var sp: Vector2 = spots[i]
		var sy: float = TerrainBuilder.height_at(sp.x, sp.y, false)
		var inter: Interactable = _spawn_invisible_interactable(
			mush_root, "MushroomPick_%d" % i, "Ambil Jamur Hutan", "harvest_mushroom:" + spot_key,
			Vector3(sp.x, sy, sp.y), Vector3(0.85, 0.70, 0.85), true, true
		)
		inter.interact_radius = 2.8
		for k: int in range(3):
			var ox: float = (float(k) - 1.0) * 0.16
			var oz: float = 0.11 if (k % 2 == 0) else -0.10
			var sc: float = 0.85 + float(k) * 0.18
			var stem: MeshInstance3D = MeshInstance3D.new()
			var scyl: CylinderMesh = CylinderMesh.new()
			scyl.top_radius = 0.03 * sc
			scyl.bottom_radius = 0.045 * sc
			scyl.height = 0.14 * sc
			stem.mesh = scyl
			stem.position = Vector3(ox, 0.07 * sc, oz)
			stem.material_override = stem_mat
			inter.add_child(stem)
			var cap: MeshInstance3D = MeshInstance3D.new()
			var csph: SphereMesh = SphereMesh.new()
			csph.radius = 0.11 * sc
			csph.height = 0.10 * sc
			cap.mesh = csph
			cap.position = Vector3(ox, 0.15 * sc, oz)
			cap.material_override = cap_mat
			inter.add_child(cap)


static func _build_ch1_narrative_detailing(
	parent: Node3D,
	base_y: float,
	fy: float,
	gate_y: float,
	halte_y: float,
	patok_coords: Array[Vector2],
	wood_mat: StandardMaterial3D,
	aged_wood_mat: StandardMaterial3D,
	table_wood_mat: StandardMaterial3D,
	concrete_mat: StandardMaterial3D
) -> void:
	var det: Node3D = Node3D.new()
	det.name = "Ch1NarrativeDetailRoot"
	parent.add_child(det)

	var paper_mat: StandardMaterial3D = StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.84, 0.80, 0.70)
	paper_mat.roughness = 0.90
	var iron_mat: StandardMaterial3D = _make_mat("res://assets/textures/rusted_metal.png", "", Color(0.42, 0.40, 0.38), 0.76, 0.45, Vector3.ONE)
	var bark_mat: StandardMaterial3D = _make_mat("res://assets/textures/mossy_bark.png", "", Color(0.56, 0.54, 0.48), 0.94, 0.0, Vector3(1.5, 1.5, 1.0))
	var ribbon_mat: StandardMaterial3D = StandardMaterial3D.new()
	ribbon_mat.albedo_color = Color(0.40, 0.14, 0.12)
	ribbon_mat.roughness = 0.85
	var leaf_mat: StandardMaterial3D = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.22, 0.30, 0.15)
	leaf_mat.roughness = 0.88
	var claw_mat: StandardMaterial3D = StandardMaterial3D.new()
	claw_mat.albedo_color = Color(0.08, 0.06, 0.05)
	claw_mat.roughness = 0.95

	# --- 1. JEJAK KEHIDUPAN LAMA PAK DARMA DI DALAM POS SEKTOR IV (Blender GLB + Tekstur Kalender 1996) ---
	# Kalender dinding 1996 bertekstur asli Departemen Kehutanan RI (Juli 1996, tgl 17 dilingkari merah)
	var cal_mat: StandardMaterial3D = StandardMaterial3D.new()
	cal_mat.roughness = 0.82
	if ResourceLoader.exists("res://assets/textures/ch1_calendar_1996.png"):
		cal_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch1_calendar_1996.png") as Texture2D
	else:
		cal_mat.albedo_color = Color(0.84, 0.80, 0.70)
	_spawn_box(det, "DarmaCalendarDowel", Vector3(-1.49, fy + 2.10, 2.55), Vector3(0.025, 0.025, 0.48), aged_wood_mat, false)
	_spawn_textured_quad(det, "DarmaCalendarFace", Vector3(-1.475, fy + 1.86, 2.55), Vector2(0.44, 0.44), 90.0, cal_mat)

	# Cangkir kopi enamel & tumpukan berkas patroli Pak Darma (Blender GLB) di Meja Piket & Meja Arsip
	# Naik +0.008 m di atas permukaan meja (fy + 0.795) agar alas tatakan cangkir bebas Z-fighting di GLES3 mobile
	_try_spawn_glb(det, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(-1.16, fy + 0.803, 2.98), Vector3.ONE, 0.45)
	_try_spawn_glb(det, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-1.05, fy + 0.798, 2.25), Vector3.ONE, 0.18)
	_try_spawn_glb(det, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-3.48, fy + 0.798, 3.04), Vector3(1.05, 1.0, 1.05), -0.62)
	# Sepasang sepatu bot patroli kulit tua (Blender GLB) dekat pintu utama sisi dalam
	_try_spawn_glb(det, "res://assets/models/props_ch1/ch1_darma_patrol_boots.glb", Vector3(1.18, fy, 3.35), Vector3.ONE, PI * 0.92)
	# Papan gantungan kunci di dinding depan dekat pintu utama
	_spawn_box(det, "KeyHookBoard", Vector3(-1.35, fy + 1.52, 3.66), Vector3(0.36, 0.18, 0.03), aged_wood_mat, false)

	# --- 2. DETAIL HALAMAN POS SEKTOR IV (Drum air hujan GLB, kayu bakar, jemuran belakang, pot teras) ---
	# Digeser ke x=5.22, z=3.15 (jarak ~0.39 m dari sisi luar WallRight x=4.52) agar drum tidak menembus dinding rumah
	var drum_y: float = TerrainBuilder.height_at(5.22, 3.15, false)
	_try_spawn_glb(det, "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(5.22, drum_y, 3.15), Vector3.ONE, 0.35)
	_spawn_contact_shadow(det, "RainBarrelContactShadow", Vector3(5.22, drum_y + 0.018, 3.15), Vector2(1.10, 1.10), 0.42)
	_spawn_invisible_collider(det, "RainWaterDrumCol", Vector3(5.22, drum_y + 0.45, 3.15), Vector3(0.62, 0.90, 0.62))

	# Tumpukan kayu bakar kering di samping kanan gudang genset
	var fw_y: float = TerrainBuilder.height_at(8.05, -1.8, false)
	_spawn_box(det, "ShedFirewoodStack", Vector3(8.05, fw_y + 0.34, -1.8), Vector3(0.85, 0.68, 1.55), bark_mat, true)
	# Jemuran sederhana di belakang pos (x=-3.5, z=-6.8)
	var cl_y: float = TerrainBuilder.height_at(-3.5, -6.8, false)
	_spawn_box(det, "BackClothPostL", Vector3(-4.8, cl_y + 1.05, -6.8), Vector3(0.10, 2.1, 0.10), aged_wood_mat, true)
	_spawn_box(det, "BackClothPostR", Vector3(-2.2, cl_y + 1.05, -6.8), Vector3(0.10, 2.1, 0.10), aged_wood_mat, true)
	_spawn_box(det, "BackClothWire", Vector3(-3.5, cl_y + 1.98, -6.8), Vector3(2.6, 0.025, 0.025), iron_mat, false)
	var towel_mi: MeshInstance3D = MeshInstance3D.new()
	towel_mi.name = "BackClothTowel"
	var towel_mesh: PlaneMesh = PlaneMesh.new()
	towel_mesh.size = Vector2(0.58, 0.66)
	towel_mesh.subdivide_width = 6
	towel_mesh.subdivide_depth = 6
	towel_mesh.orientation = PlaneMesh.FACE_Z
	towel_mi.mesh = towel_mesh
	towel_mi.position = Vector3(-3.7, cl_y + 1.65, -6.8)
	towel_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ResourceLoader.exists("res://shaders/cloth_sway.gdshader"):
		var cloth_sm: ShaderMaterial = ShaderMaterial.new()
		cloth_sm.shader = ResourceLoader.load("res://shaders/cloth_sway.gdshader") as Shader
		cloth_sm.set_shader_parameter("cloth_color", Color(0.72, 0.70, 0.64, 1.0))
		cloth_sm.set_shader_parameter("wind_strength", 0.08)
		cloth_sm.set_shader_parameter("wind_speed", 1.70)
		towel_mi.material_override = cloth_sm
	else:
		towel_mi.material_override = paper_mat
	det.add_child(towel_mi)
	# Peti kayu perkakas patroli Polhut di sudut kanan teras depan (menggantikan pot tanaman flat)
	if not _try_spawn_glb(det, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(3.62, fy, 4.88), Vector3(0.95, 0.95, 0.95), -0.22):
		_spawn_box(det, "PorchToolCrateFallback", Vector3(3.62, fy + 0.28, 4.88), Vector3(0.76, 0.56, 0.52), aged_wood_mat, true)
	_spawn_invisible_collider(det, "PorchToolCrateCol", Vector3(3.62, fy + 0.30, 4.88), Vector3(0.84, 0.60, 0.58))

	# --- 3. PENOMORAN PATOK BATAS & PITA PENANDA JALUR PATROLI (MultiMesh 2 draw call) ---
	for p_i: int in range(patok_coords.size()):
		var pt: Vector2 = patok_coords[p_i]
		var py: float = TerrainBuilder.height_at(pt.x, pt.y, false)
		var plbl: Label3D = Label3D.new()
		plbl.name = "PatokNumLabel_%d" % p_i
		plbl.text = "PTK-0%d\nSEKTOR IV" % (p_i + 1)
		plbl.font_size = 20
		plbl.pixel_size = 0.0036
		plbl.modulate = Color(0.92, 0.90, 0.84)
		plbl.outline_size = 6
		plbl.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		plbl.position = Vector3(pt.x, py + 1.52, pt.y)
		det.add_child(plbl)

	var trail_stakes: Array[Vector2] = [
		Vector2(-2.8, -24.0), Vector2(2.7, -56.0),
	]
	var stake_mesh: BoxMesh = BoxMesh.new()
	stake_mesh.size = Vector3(0.09, 1.15, 0.09)
	var rib_mesh: BoxMesh = BoxMesh.new()
	rib_mesh.size = Vector3(0.14, 0.06, 0.016)
	var stake_mm: MultiMesh = MultiMesh.new()
	stake_mm.transform_format = MultiMesh.TRANSFORM_3D
	stake_mm.mesh = stake_mesh
	stake_mm.instance_count = trail_stakes.size()
	var rib_mm: MultiMesh = MultiMesh.new()
	rib_mm.transform_format = MultiMesh.TRANSFORM_3D
	rib_mm.mesh = rib_mesh
	rib_mm.instance_count = trail_stakes.size()
	for si: int in range(trail_stakes.size()):
		var sp: Vector2 = trail_stakes[si]
		var sy: float = TerrainBuilder.height_at(sp.x, sp.y, false)
		stake_mm.set_instance_transform(si, Transform3D(Basis.IDENTITY, Vector3(sp.x, sy + 0.56, sp.y)))
		rib_mm.set_instance_transform(si, Transform3D(Basis(Vector3.UP, 0.35 if (si % 2 == 0) else -0.35), Vector3(sp.x + 0.10, sy + 0.96, sp.y)))
	var stake_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	stake_mmi.name = "PatrolTrailStakesMM"
	stake_mmi.multimesh = stake_mm
	stake_mmi.material_override = aged_wood_mat
	stake_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	det.add_child(stake_mmi)
	var rib_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rib_mmi.name = "PatrolTrailRibbonsMM"
	rib_mmi.multimesh = rib_mm
	rib_mmi.material_override = ribbon_mat
	rib_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	det.add_child(rib_mmi)

	# --- 4. ESKALASI VISUAL PROGRESIF ANTAR-HARI (Blender GLB organik, sinkron di _sync_ch1_day_props) ---
	# a) Hari 3+: Totem ranting pengikat tanda batas gaib (Blender GLB) di depan halaman & jalur utara
	var day3_twigs: Node3D = Node3D.new()
	day3_twigs.name = "Ch1Day3TwigSign"
	day3_twigs.visible = (GameManager.current_day >= 3)
	parent.add_child(day3_twigs)
	var twig_spots: Array[Array] = [
		[Vector2(-4.2, 8.4), 0.38, 1.05],
		[Vector2(3.6, -10.5), -0.92, 0.95],
	]
	for tw_def: Array in twig_spots:
		var tw_pt: Vector2 = tw_def[0] as Vector2
		var tw_y: float = TerrainBuilder.height_at(tw_pt.x, tw_pt.y, false)
		var tw_sc: float = float(tw_def[2])
		_try_spawn_glb(day3_twigs, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(tw_pt.x, tw_y, tw_pt.y), Vector3(tw_sc, tw_sc, tw_sc), float(tw_def[1]))

	# b) Hari 4+: Sesajen pedupaan tanah liat, daun pisang, dupa, & kembang setaman (Blender GLB)
	var day4_offerings: Node3D = Node3D.new()
	day4_offerings.name = "Ch1Day4Offerings"
	day4_offerings.visible = (GameManager.current_day >= 4)
	parent.add_child(day4_offerings)
	var off_spots: Array[Array] = [
		[Vector2(-3.2, -76.5), 0.25],
		[Vector2(-24.8, 25.4), 1.45],
		[Vector2(-22.8, -39.4), -1.10],
	]
	for off_def: Array in off_spots:
		var off_pt: Vector2 = off_def[0] as Vector2
		var oy: float = TerrainBuilder.height_at(off_pt.x, off_pt.y, false)
		_try_spawn_glb(day4_offerings, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(off_pt.x, oy, off_pt.y), Vector3(1.12, 1.12, 1.12), float(off_def[1]))

	# c) Hari 6+: Tas & catatan Jaka/Sari tertinggal di bangku Halte Sektor IV KM 14
	var day6_halte: Node3D = Node3D.new()
	day6_halte.name = "Ch1Day6HalteProp"
	day6_halte.visible = (GameManager.current_day >= 6)
	parent.add_child(day6_halte)
	var jaka_bag_holder: Node3D = Node3D.new()
	jaka_bag_holder.name = "JakaBackpackHalte"
	day6_halte.add_child(jaka_bag_holder)
	if _try_spawn_glb(jaka_bag_holder, "res://assets/models/bima_backpack.glb", Vector3(-1.65, halte_y + 0.56, 58.95), Vector3(0.72, 0.72, 0.72), 0.55):
		_apply_backpack_texture(jaka_bag_holder, "res://assets/textures/jaka_backpack.png")
	_try_spawn_glb(day6_halte, "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(-2.35, halte_y + 0.58, 58.92), Vector3(0.85, 0.85, 0.85), 0.28)

	# d) Hari 7+: Bekas cakaran dalam & rantai gembok besi putus (Blender GLB) di Gerbang Hutan Larangan
	var day7_gate: Node3D = Node3D.new()
	day7_gate.name = "Ch1Day7GateScratch"
	day7_gate.visible = (GameManager.current_day >= 7 and QuestManager.ch1_day3_radio_done)
	parent.add_child(day7_gate)
	for ci: int in range(3):
		var sc_m: MeshInstance3D = _spawn_box(day7_gate, "GateClawMark_%d" % ci, Vector3(-0.28 + float(ci) * 0.13, gate_y + 1.92, -77.752), Vector3(0.022, 0.21, 0.012), claw_mat, false)
		sc_m.rotation_degrees.z = -22.0
	_try_spawn_glb(day7_gate, "res://assets/models/props_ch1/ch1_rusty_chain_padlock.glb", Vector3(0.05, gate_y, -77.30), Vector3(1.25, 1.25, 1.25), 0.22)

	# Distance culling & shadow hygiene untuk seluruh detail Bab 1 (hemat GLES3 mobile)
	_apply_ch1_detail_cull(det, 56.0)
	_apply_ch1_detail_cull(day3_twigs, 44.0)
	_apply_ch1_detail_cull(day4_offerings, 44.0)
	_apply_ch1_detail_cull(day6_halte, 48.0)
	_apply_ch1_detail_cull(day7_gate, 48.0)


static func _apply_ch1_detail_cull(node: Node, max_dist: float) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			mi.visibility_range_end = max_dist
			mi.visibility_range_end_margin = 4.0
			if mi.mesh != null:
				var sz: Vector3 = mi.mesh.get_aabb().size
				if maxf(sz.x, maxf(sz.y, sz.z)) < 1.25:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch.get_child_count() > 0:
			_apply_ch1_detail_cull(ch, max_dist)


static func _spawn_day3_biome_patok(
	parent: Node3D,
	node_name: String,
	prompt: String,
	action_id: String,
	code_text: String,
	pos: Vector3,
	wood_mat: Material,
	rock_mat: Material
) -> void:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	parent.add_child(root)

	var stone_m: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/stone_well_mossy.png"):
		stone_m.albedo_texture = ResourceLoader.load("res://assets/textures/stone_well_mossy.png") as Texture2D
		stone_m.albedo_color = Color(0.90, 0.90, 0.86)
		stone_m.uv1_triplanar = true
	else:
		stone_m.albedo_color = Color(0.50, 0.52, 0.48)
	stone_m.roughness = 0.90

	var post_m: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/wood_furniture_jati.png"):
		post_m.albedo_texture = ResourceLoader.load("res://assets/textures/wood_furniture_jati.png") as Texture2D
		post_m.albedo_color = Color(0.88, 0.82, 0.72)
		post_m.uv1_triplanar = true
	else:
		post_m.albedo_color = Color(0.45, 0.32, 0.20)
	post_m.roughness = 0.82

	var cap_m: StandardMaterial3D = StandardMaterial3D.new()
	cap_m.albedo_color = Color(0.82, 0.24, 0.14)
	cap_m.roughness = 0.72

	# Fondasi batu berlumut + tugu patok batas sektor + cat puncak merah-oranye Polhut
	_spawn_box(root, "PatokBase", Vector3(0.0, 0.14, 0.0), Vector3(0.68, 0.28, 0.68), stone_m, true)
	_spawn_box(root, "PatokPillar", Vector3(0.0, 0.78, 0.0), Vector3(0.28, 1.18, 0.28), stone_m, true)
	_spawn_box(root, "PatokCap", Vector3(0.0, 1.40, 0.0), Vector3(0.32, 0.14, 0.32), cap_m, false)
	_spawn_box(root, "PatokPlaque", Vector3(0.0, 1.05, -0.155), Vector3(0.48, 0.30, 0.04), post_m, false)

	var lbl: Label3D = Label3D.new()
	lbl.name = "PatokLabel"
	lbl.text = code_text
	lbl.font_size = 20
	lbl.pixel_size = 0.0036
	lbl.modulate = Color(0.98, 0.96, 0.88)
	lbl.outline_size = 5
	lbl.outline_modulate = Color(0.08, 0.06, 0.04)
	lbl.position = Vector3(0.0, 1.05, -0.185)
	lbl.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	root.add_child(lbl)

	_spawn_invisible_interactable(
		root, "PatokInteract", prompt, action_id,
		Vector3(0.0, 0.95, 0.0), Vector3(1.15, 1.85, 1.15), true, false
	)


static func build_ch1_kalirejo_trail(parent: Node3D) -> Dictionary:
	# Sub-zona Jalur Setapak Hutan Gunung (Hari 6): Pos Sektor IV (utara z=-88) <-> Desa Kalirejo (selatan z=+88)
	# Nuansa hutan gunung mirip Hutan Larangan (turun gunung -> lembah kali & jembatan kayu -> naik punggung bukit -> turun landai ke sawah), tanpa monster/jumpscare.
	var root: Node3D = Node3D.new()
	root.name = "Ch1KalirejoTrailRoot"
	parent.add_child(root)

	var wood_beam_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/house_wood_beam.png",
		"res://assets/textures/house_wood_beam_normal.png",
		Color(0.84, 0.78, 0.70), 0.88, 0.0, Vector3(1.0, 1.0, 1.0)
	)
	var bridge_plank_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/bridge_wood_planks.png",
		"res://assets/textures/bridge_wood_planks_normal.png",
		Color(0.86, 0.80, 0.72), 0.86, 0.0, Vector3(2.0, 4.0, 1.0)
	)
	var bark_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/mossy_bark.png",
		"res://assets/textures/mossy_bark_normal.png",
		Color(0.84, 0.86, 0.78), 0.92, 0.0, Vector3(1.5, 1.5, 1.0)
	)
	var boulder_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/mossy_boulder.png",
		"res://assets/textures/mossy_boulder_normal.png",
		Color(0.86, 0.88, 0.84), 0.90, 0.0, Vector3(1.4, 1.4, 1.0)
	)
	var ribbon_mat: StandardMaterial3D = _make_mat(
		"res://assets/textures/fabric_canvas.png",
		"res://assets/textures/fabric_canvas_normal.png",
		Color(0.86, 0.42, 0.14), 0.84, 0.0, Vector3(1.0, 1.0, 1.0)
	)

	# 1) Aliran sungai pegunungan menembus seluruh lebar map (260m) mengalir nyata kiri -> kanan + Jembatan Kayu sejajar alur jalan
	var bridge_zn: float = -15.5
	var bridge_zs: float = -0.5
	var bx_n: float = TerrainBuilder.ch1_mountain_trail_x(bridge_zn)
	var bx_s: float = TerrainBuilder.ch1_mountain_trail_x(bridge_zs)
	var bx_center: float = (bx_n + bx_s) * 0.5
	var bridge_vec: Vector2 = Vector2(bx_s - bx_n, bridge_zs - bridge_zn)
	var bridge_span: float = bridge_vec.length()
	var bridge_yaw: float = atan2(bridge_vec.x, bridge_vec.y)

	var stream_mi: MeshInstance3D = MeshInstance3D.new()
	stream_mi.name = "MountainStreamWater"
	var stream_mesh: PlaneMesh = PlaneMesh.new()
	stream_mesh.size = Vector2(260.0, 16.5)
	stream_mesh.subdivide_width = 64
	stream_mesh.subdivide_depth = 8
	stream_mi.mesh = stream_mesh
	var river_sh: Shader = ResourceLoader.load("res://shaders/mountain_river.gdshader") as Shader if ResourceLoader.exists("res://shaders/mountain_river.gdshader") else null
	var water_tex: Texture2D = load("res://assets/textures/river_water.png") as Texture2D
	var water_nrm: Texture2D = load("res://assets/textures/swamp_water_normal.png") as Texture2D
	if river_sh != null:
		var stream_smat: ShaderMaterial = ShaderMaterial.new()
		stream_smat.shader = river_sh
		if water_tex != null:
			stream_smat.set_shader_parameter("water_tex", water_tex)
		if water_nrm != null:
			stream_smat.set_shader_parameter("normal_tex", water_nrm)
		stream_smat.set_shader_parameter("flow_speed", 2.45)
		stream_smat.set_shader_parameter("river_center_z", -8.0)
		stream_smat.set_shader_parameter("river_half_width", 6.4)
		stream_mi.material_override = stream_smat
	else:
		var stream_mat: StandardMaterial3D = StandardMaterial3D.new()
		if water_tex != null:
			stream_mat.albedo_texture = water_tex
		stream_mat.albedo_color = Color(0.14, 0.22, 0.20, 0.88)
		stream_mat.roughness = 0.38
		stream_mat.metallic = 0.0
		stream_mat.specular = 0.20
		stream_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stream_mat.uv1_scale = Vector3(42.0, 3.5, 1.0)
		stream_mi.material_override = stream_mat
	stream_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stream_mi.position = Vector3(0.0, 0.44, -8.0)
	root.add_child(stream_mi)
	# Batu kali berlumut di kedua tepian sungai kiri-kanan jembatan agar transisi tebing tanah ke air natural
	var bank_xs: Array[float] = [-38.0, -29.0, -21.0, -13.5, -7.2, 8.2, 15.0, 23.0, 32.0, 41.0]
	for bi: int in range(bank_xs.size()):
		var brx: float = bank_xs[bi]
		for bside_i: int in range(2):
			var brz: float = (-13.0 if bside_i == 0 else -3.0) + sin(float(bi * 3 + bside_i) * 1.7) * 0.85
			var bry: float = TerrainBuilder.height_at(brx, brz, false)
			var brsc: float = 0.85 + float((bi + bside_i) % 3) * 0.35
			var br_glb: String = "res://assets/models/nature/nat_mossy_boulder_a.glb" if ((bi + bside_i) % 2 == 0) else "res://assets/models/nature/nat_mossy_boulder_b.glb"
			if not _try_spawn_glb(root, br_glb, Vector3(brx, bry - 0.18, brz), Vector3.ONE * brsc, float(((bi * 47 + bside_i * 113) % 360))):
				_spawn_box(root, "RiverBankRock_%d_%d" % [bi, bside_i], Vector3(brx, bry + 0.25, brz), Vector3(1.4, 0.8, 1.2), boulder_mat, true)

	# Jembatan kayu diputar mengikuti tangent alur jalan setapak (+20.5 deg) sehingga kedua pangkal tepat di tengah jalur!
	var bridge_root: Node3D = Node3D.new()
	bridge_root.name = "TrailBridgeRoot"
	bridge_root.position = Vector3(bx_center, 0.0, -8.0)
	bridge_root.rotation.y = bridge_yaw
	root.add_child(bridge_root)
	var bridge_y: float = 1.46
	var bridge_len: float = bridge_span - 1.2
	var half_bl: float = bridge_len * 0.5
	var bridge_w: float = 2.75
	_spawn_box(bridge_root, "TrailBridgeDeck", Vector3(0.0, bridge_y, 0.0), Vector3(bridge_w, 0.20, bridge_len), bridge_plank_mat, true)
	# Fondasi pangkal batu-kayu di kedua ujung jembatan menancap solid ke tebing
	_spawn_box(bridge_root, "TrailBridgeAbutmentN", Vector3(0.0, 0.72, -(half_bl + 0.35)), Vector3(bridge_w + 0.60, 1.65, 2.0), boulder_mat, true)
	_spawn_box(bridge_root, "TrailBridgeAbutmentS", Vector3(0.0, 0.72, (half_bl + 0.35)), Vector3(bridge_w + 0.60, 1.65, 2.0), boulder_mat, true)
	# Ramp pendek di kedua ujung jembatan menyambung mulus dengan alur tanah
	var ramp_n: MeshInstance3D = _spawn_box(bridge_root, "TrailBridgeRampN", Vector3(0.0, bridge_y - 0.12, -(half_bl + 0.85)), Vector3(bridge_w, 0.18, 2.2), bridge_plank_mat, true)
	ramp_n.rotation_degrees.x = -8.5
	var ramp_s: MeshInstance3D = _spawn_box(bridge_root, "TrailBridgeRampS", Vector3(0.0, bridge_y - 0.12, (half_bl + 0.85)), Vector3(bridge_w, 0.18, 2.2), bridge_plank_mat, true)
	ramp_s.rotation_degrees.x = 8.5
	# Balok penyangga bawah & pagar kayu kiri-kanan jembatan (tiang menancap penuh ke dasar kali)
	for side_s: float in [-1.0, 1.0]:
		var rx_b: float = side_s * (bridge_w * 0.48)
		_spawn_box(bridge_root, "TrailBridgeBeam_%d" % int(side_s + 2.0), Vector3(rx_b, bridge_y - 0.22, 0.0), Vector3(0.22, 0.26, bridge_len + 1.2), wood_beam_mat, false)
		_spawn_box(bridge_root, "TrailBridgeRailTop_%d" % int(side_s + 2.0), Vector3(rx_b, bridge_y + 0.95, 0.0), Vector3(0.10, 0.10, bridge_len), wood_beam_mat, true)
		_spawn_box(bridge_root, "TrailBridgeRailMid_%d" % int(side_s + 2.0), Vector3(rx_b, bridge_y + 0.50, 0.0), Vector3(0.08, 0.08, bridge_len), wood_beam_mat, false)
		for pi: int in range(5):
			var pz_b: float = lerpf(-(half_bl - 0.55), (half_bl - 0.55), float(pi) / 4.0)
			_spawn_box(bridge_root, "TrailBridgePost_%d_%d" % [int(side_s + 2.0), pi], Vector3(rx_b, bridge_y - 0.45, pz_b), Vector3(0.16, 2.95, 0.16), wood_beam_mat, true)

	# 2) Balok anak tangga tanah-kayu tertanam rata di turunan curam (utara) dan tanjakan punggung bukit (selatan)
	var step_zs: Array[float] = [-64.0, -58.0, -52.0, -46.0, -40.0, -34.0, -28.0, 16.0, 22.0, 28.0, 34.0, 40.0, 46.0, 62.0, 68.0, 74.0]
	for si: int in range(step_zs.size()):
		var sz_st: float = step_zs[si]
		var sx_st: float = TerrainBuilder.ch1_mountain_trail_x(sz_st)
		var sy_st: float = TerrainBuilder.height_at(sx_st, sz_st, false)
		var dx_st: float = TerrainBuilder.ch1_mountain_trail_x(sz_st + 1.5) - TerrainBuilder.ch1_mountain_trail_x(sz_st - 1.5)
		var yaw_st: float = atan2(dx_st, 3.0)
		var step_mi: MeshInstance3D = _spawn_box(root, "TrailLogStep_%d" % si, Vector3(sx_st, sy_st - 0.03, sz_st), Vector3(2.15, 0.18, 0.26), bark_mat, false)
		step_mi.rotation.y = yaw_st

	# 3) Patok kayu penunjuk jalur + pita kain oranye penanda setiap ~14m di tepi jalan setapak
	for ki: int in range(12):
		var kz: float = lerpf(-78.0, 78.0, float(ki) / 11.0)
		if absf(kz + 8.0) < 8.0:
			continue
		var side_k: float = 1.65 if (ki % 2 == 0) else -1.65
		var kx: float = TerrainBuilder.ch1_mountain_trail_x(kz) + side_k
		var ky: float = TerrainBuilder.height_at(kx, kz, false)
		_spawn_box(root, "TrailGuideStake_%d" % ki, Vector3(kx, ky + 0.42, kz), Vector3(0.09, 0.88, 0.09), wood_beam_mat, false)
		_spawn_box(root, "TrailGuideRibbon_%d" % ki, Vector3(kx, ky + 0.72, kz), Vector3(0.11, 0.14, 0.11), ribbon_mat, false)

	# 4) Batu besar berlumut, batang tumbang & tunggul akar 3D organik (.glb) di tepi koridor hutan
	var rock_zs: Array[float] = [-72.0, -55.0, -37.0, -19.0, -10.5, -5.5, 4.0, 24.0, 44.0, 60.0, 76.0]
	for ri: int in range(rock_zs.size()):
		var rz: float = rock_zs[ri]
		var rside: float = -3.4 if (ri % 2 == 0) else 3.5
		var rx: float = TerrainBuilder.ch1_mountain_trail_x(rz) + rside
		var ry: float = TerrainBuilder.height_at(rx, rz, false)
		var rsc: float = 0.95 + float(ri % 3) * 0.32
		var rock_glb: String = "res://assets/models/nature/nat_mossy_boulder_a.glb" if (ri % 2 == 0) else "res://assets/models/nature/nat_mossy_boulder_b.glb"
		if not _try_spawn_glb(root, rock_glb, Vector3(rx, ry - 0.12, rz), Vector3.ONE * rsc, float((ri * 37) % 360)):
			_spawn_box(root, "TrailMossBoulder_%d" % ri, Vector3(rx, ry + 0.45, rz), Vector3(1.3, 0.9, 1.1), boulder_mat, true)

	var log_zs: Array[float] = [-62.0, -30.0, 14.0, 38.0, 66.0]
	for li: int in range(log_zs.size()):
		var lz: float = log_zs[li]
		var lside: float = 4.2 if (li % 2 == 0) else -4.2
		var lx: float = TerrainBuilder.ch1_mountain_trail_x(lz) + lside
		var ly: float = TerrainBuilder.height_at(lx, lz, false)
		_try_spawn_glb(root, "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(lx, ly - 0.08, lz), Vector3.ONE * (0.95 + float(li % 2) * 0.25), float((li * 53 + 25) % 360))

	var stump_zs: Array[float] = [-48.0, -2.0, 30.0, 56.0]
	for sti: int in range(stump_zs.size()):
		var stz: float = stump_zs[sti]
		var stside: float = -4.6 if (sti % 2 == 0) else 4.6
		var stx: float = TerrainBuilder.ch1_mountain_trail_x(stz) + stside
		var sty: float = TerrainBuilder.height_at(stx, stz, false)
		_try_spawn_glb(root, "res://assets/models/nature/nat_buttress_stump.glb", Vector3(stx, sty - 0.10, stz), Vector3.ONE * 1.05, float((sti * 71) % 360))

	# 5) Gerbang Patok Utara (Kembali ke Pos Sektor IV, z = -87.5)
	var nx_gate: float = TerrainBuilder.ch1_mountain_trail_x(-87.5)
	var ny_gate: float = TerrainBuilder.height_at(nx_gate, -87.5, false)
	_spawn_box(root, "TrailNorthPostL", Vector3(nx_gate - 1.55, ny_gate + 0.90, -87.5), Vector3(0.14, 1.85, 0.14), wood_beam_mat, true)
	_spawn_box(root, "TrailNorthPostR", Vector3(nx_gate + 1.55, ny_gate + 0.90, -87.5), Vector3(0.14, 1.85, 0.14), wood_beam_mat, true)
	_spawn_box(root, "TrailNorthSignBoard", Vector3(nx_gate + 1.55, ny_gate + 1.48, -87.38), Vector3(0.76, 0.34, 0.06), wood_beam_mat, false)
	var lbl_n: Label3D = Label3D.new()
	lbl_n.name = "TrailNorthSignLabel"
	lbl_n.text = "Pos Sektor IV
(Naik ke Atas)"
	lbl_n.font_size = 18
	lbl_n.pixel_size = 0.0034
	lbl_n.modulate = Color(0.92, 0.88, 0.76)
	lbl_n.outline_size = 4
	lbl_n.outline_modulate = Color(0.08, 0.08, 0.08)
	lbl_n.position = Vector3(nx_gate + 1.55, ny_gate + 1.48, -87.32)
	root.add_child(lbl_n)
	_spawn_invisible_interactable(
		root, "Day6TrailReturnPostObj", "Kembali ke Pos Sektor IV", "day6_trail_return_post",
		Vector3(nx_gate, ny_gate + 1.15, -87.5), Vector3(3.4, 2.5, 2.8), false, false
	)

	# 6) Gerbang Patok Selatan (Turun ke Pematang Sawah Desa Kalirejo, z = +87.5)
	var sx_gate: float = TerrainBuilder.ch1_mountain_trail_x(87.5)
	var sy_gate: float = TerrainBuilder.height_at(sx_gate, 87.5, false)
	_spawn_box(root, "TrailSouthPostL", Vector3(sx_gate - 1.55, sy_gate + 0.90, 87.5), Vector3(0.14, 1.85, 0.14), wood_beam_mat, true)
	_spawn_box(root, "TrailSouthPostR", Vector3(sx_gate + 1.55, sy_gate + 0.90, 87.5), Vector3(0.14, 1.85, 0.14), wood_beam_mat, true)
	_spawn_box(root, "TrailSouthSignBoard", Vector3(sx_gate - 1.55, sy_gate + 1.48, 87.38), Vector3(0.84, 0.34, 0.06), wood_beam_mat, false)
	var lbl_s: Label3D = Label3D.new()
	lbl_s.name = "TrailSouthSignLabel"
	lbl_s.text = "Desa Kalirejo
(Pematang Sawah)"
	lbl_s.font_size = 18
	lbl_s.pixel_size = 0.0034
	lbl_s.modulate = Color(0.92, 0.88, 0.76)
	lbl_s.outline_size = 4
	lbl_s.outline_modulate = Color(0.08, 0.08, 0.08)
	lbl_s.position = Vector3(sx_gate - 1.55, sy_gate + 1.48, 87.32)
	lbl_s.rotation_degrees.y = 180.0
	root.add_child(lbl_s)
	_spawn_invisible_interactable(
		root, "Day6TrailEnterKalirejoObj", "Turun ke Pematang Sawah Desa Kalirejo", "day6_trail_enter_kalirejo",
		Vector3(sx_gate, sy_gate + 1.15, 87.5), Vector3(3.4, 2.5, 2.8), false, false
	)

	return {"house_lights": [], "guardian": null}


static func attach_auto_occluders(root: Node3D, max_occluders: int = 140) -> int:
	# Pasang BoxOccluder3D otomatis pada dinding solid besar (rumah, kantor, pos, tembok)
	# sehingga semua objek di balik tembok langsung gugur (blank) tanpa memotong pemandangan depan!
	if root == null:
		return 0
	var skip_tokens: PackedStringArray = PackedStringArray([
		"door", "window", "glass", "frame", "gate", "fence", "rail",
		"water", "river", "swamp", "puddle", "roof", "floor", "ceiling",
		"road", "path", "sign", "poster", "board", "curtain", "cloth",
		"bridge", "ramp", "stair", "step", "beam", "post", "pillar",
		"tree", "leaf", "grass", "interact", "trigger", "occluder"
	])
	var candidates: Array[Dictionary] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.visible and mi.mesh is BoxMesh:
				var lname: String = mi.name.to_lower()
				var skip_it: bool = false
				for tok: String in skip_tokens:
					if lname.contains(tok):
						skip_it = true
						break
				if not skip_it:
					var mat: Material = mi.get_active_material(0)
					if mat is ShaderMaterial:
						skip_it = true
					elif mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
						skip_it = true
				if not skip_it:
					var bm: BoxMesh = mi.mesh as BoxMesh
					var sc: Vector3 = mi.global_transform.basis.get_scale().abs()
					var sz: Vector3 = Vector3(bm.size.x * sc.x, bm.size.y * sc.y, bm.size.z * sc.z)
					var horiz_max: float = maxf(sz.x, sz.z)
					var horiz_min: float = minf(sz.x, sz.z)
					if sz.y >= 2.1 and horiz_max >= 2.8 and horiz_min <= 1.6:
						candidates.append({"mi": mi, "bm": bm, "area": sz.y * horiz_max})
		for ch: Node in cur.get_children():
			stack.append(ch)
	if candidates.is_empty():
		return 0
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["area"]) > float(b["area"]))
	var count: int = mini(candidates.size(), max_occluders)
	for i: int in range(count):
		var mi: MeshInstance3D = candidates[i]["mi"] as MeshInstance3D
		var bm: BoxMesh = candidates[i]["bm"] as BoxMesh
		var occ: OccluderInstance3D = OccluderInstance3D.new()
		occ.name = "AutoWallOccluder"
		var box_occ: BoxOccluder3D = BoxOccluder3D.new()
		# Inset 8% agar tidak pernah menutup kusen pintu, jendela, atau sudut ruangan
		box_occ.size = bm.size * Vector3(0.92, 0.92, 0.92)
		occ.occluder = box_occ
		mi.add_child(occ)
	return count
