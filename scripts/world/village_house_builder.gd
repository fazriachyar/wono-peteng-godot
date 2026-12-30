extends RefCounted

# Pembangun bangunan kampung Indonesia berstandar arsitektur Pos Sektor IV:
# - 5 tipe rumah warga (semua bisa dimasuki, bukaan jendela nyata tembus pandang, atap limasan/pelana utuh):
#   Tipe 0: Limasan 4-Ruangan (persis Pos Sektor IV: 2 kamar berpintu + ruang tamu + dapur + pintu belakang)
#   Tipe 1: Rumah Panggung Kayu Terbuka (ruang tamu luas + bale-bale + kamar belakang + dapur)
#   Tipe 2: Rumah Tembok Berteras L + Pintu Samping (kamar + ruang keluarga + dapur + pintu samping)
#   Tipe 3: Rumah Kampung Asimetris + Emperan Gudang Samping (pintu geser kanan + kamar + dapur + gudang)
#   Tipe 4: Rumah 2 Lantai + Tangga Dalam + 2 Kamar Tidur + Balkon Lantai 2 menghadap kampung & sawah!
# - Plus build_ruko() (Ruko 2 lantai pinggir jalan) & build_roadside_warung() (Warung/Bengkel pinggir jalan)
# - Mode hidup (is_abandoned = false) memakai plester cat bersih cerah khas desa Indonesia (bukan tembok lumut horor!).

static var _mat_cache: Dictionary = {}


static func _get_cached_mats() -> Dictionary:
	if not _mat_cache.is_empty():
		return _mat_cache
	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.16, 0.22, 0.24, 0.44)
	glass_mat.roughness = 0.24
	glass_mat.metallic = 0.04
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY

	var bulb_on: StandardMaterial3D = StandardMaterial3D.new()
	bulb_on.albedo_color = Color(1.0, 0.92, 0.72)
	bulb_on.emission_enabled = true
	bulb_on.emission = Color(1.0, 0.84, 0.50)
	bulb_on.emission_energy_multiplier = 1.65

	var bulb_off: StandardMaterial3D = StandardMaterial3D.new()
	bulb_off.albedo_color = Color(0.45, 0.45, 0.44)
	bulb_off.roughness = 0.25

	var shade_mat: StandardMaterial3D = StandardMaterial3D.new()
	shade_mat.albedo_color = Color(0.16, 0.28, 0.22)
	shade_mat.roughness = 0.42
	shade_mat.metallic = 0.35

	var mattress_mat: StandardMaterial3D = StandardMaterial3D.new()
	mattress_mat.albedo_color = Color(0.86, 0.82, 0.74)
	mattress_mat.roughness = 0.92

	var blanket_a: StandardMaterial3D = StandardMaterial3D.new()
	blanket_a.albedo_color = Color(0.92, 0.90, 0.86)
	blanket_a.roughness = 0.90
	if ResourceLoader.exists("res://assets/textures/batik_fabric_bed.png"):
		blanket_a.albedo_texture = ResourceLoader.load("res://assets/textures/batik_fabric_bed.png") as Texture2D
		blanket_a.uv1_triplanar = true
		blanket_a.uv1_scale = Vector3(1.15, 1.15, 1.15)

	var blanket_b: StandardMaterial3D = StandardMaterial3D.new()
	blanket_b.albedo_color = Color(0.84, 0.72, 0.64)
	blanket_b.roughness = 0.90
	if ResourceLoader.exists("res://assets/textures/batik_fabric_bed.png"):
		blanket_b.albedo_texture = ResourceLoader.load("res://assets/textures/batik_fabric_bed.png") as Texture2D
		blanket_b.uv1_triplanar = true
		blanket_b.uv1_scale = Vector3(1.15, 1.15, 1.15)

	var wall_decor_mat: StandardMaterial3D = StandardMaterial3D.new()
	wall_decor_mat.albedo_color = Color(0.95, 0.94, 0.92)
	wall_decor_mat.roughness = 0.80
	if ResourceLoader.exists("res://assets/textures/wall_decor_kalirejo.png"):
		wall_decor_mat.albedo_texture = ResourceLoader.load("res://assets/textures/wall_decor_kalirejo.png") as Texture2D

	var stove_metal: StandardMaterial3D = StandardMaterial3D.new()
	stove_metal.albedo_color = Color(0.22, 0.23, 0.25)
	stove_metal.roughness = 0.46
	stove_metal.metallic = 0.55

	var clay_pot_mat: StandardMaterial3D = StandardMaterial3D.new()
	clay_pot_mat.albedo_color = Color(0.60, 0.34, 0.22)
	clay_pot_mat.roughness = 0.86

	var pillow_mat: StandardMaterial3D = StandardMaterial3D.new()
	pillow_mat.albedo_color = Color(0.94, 0.92, 0.88)
	pillow_mat.roughness = 0.88

	var awning_red: StandardMaterial3D = StandardMaterial3D.new()
	awning_red.albedo_color = Color(0.68, 0.20, 0.16)
	awning_red.roughness = 0.78

	var awning_green: StandardMaterial3D = StandardMaterial3D.new()
	awning_green.albedo_color = Color(0.16, 0.44, 0.26)
	awning_green.roughness = 0.78

	var awning_blue: StandardMaterial3D = StandardMaterial3D.new()
	awning_blue.albedo_color = Color(0.18, 0.36, 0.58)
	awning_blue.roughness = 0.78

	var awning_yellow: StandardMaterial3D = StandardMaterial3D.new()
	awning_yellow.albedo_color = Color(0.78, 0.58, 0.16)
	awning_yellow.roughness = 0.78

	var toko_etalase: StandardMaterial3D = StandardMaterial3D.new()
	toko_etalase.albedo_color = Color(0.95, 0.94, 0.92)
	toko_etalase.roughness = 0.72
	if ResourceLoader.exists("res://assets/textures/toko_etalase_barang.png"):
		toko_etalase.albedo_texture = ResourceLoader.load("res://assets/textures/toko_etalase_barang.png") as Texture2D

	var bengkel_rack: StandardMaterial3D = StandardMaterial3D.new()
	bengkel_rack.albedo_color = Color(0.94, 0.93, 0.91)
	bengkel_rack.roughness = 0.78
	if ResourceLoader.exists("res://assets/textures/bengkel_tools_rack.png"):
		bengkel_rack.albedo_texture = ResourceLoader.load("res://assets/textures/bengkel_tools_rack.png") as Texture2D

	var warung_menu: StandardMaterial3D = StandardMaterial3D.new()
	warung_menu.albedo_color = Color(0.95, 0.94, 0.92)
	warung_menu.roughness = 0.84
	if ResourceLoader.exists("res://assets/textures/warung_kopi_menu.png"):
		warung_menu.albedo_texture = ResourceLoader.load("res://assets/textures/warung_kopi_menu.png") as Texture2D

	var sign_tex_map: Dictionary = {
		"sign_toko_kelontong": "res://assets/textures/sign_toko_kelontong.png",
		"sign_kios_tani": "res://assets/textures/sign_kios_tani.png",
		"sign_toko_sembako": "res://assets/textures/sign_toko_sembako.png",
		"sign_warung_konter": "res://assets/textures/sign_warung_konter.png",
		"sign_warung_kopi": "res://assets/textures/sign_warung_kopi.png",
		"sign_bengkel_ban": "res://assets/textures/sign_bengkel_ban.png",
	}
	var sign_mats: Dictionary = {}
	for sk: String in sign_tex_map.keys():
		var sm: StandardMaterial3D = StandardMaterial3D.new()
		sm.albedo_color = Color(0.96, 0.96, 0.95)
		sm.roughness = 0.78
		var spath: String = str(sign_tex_map[sk])
		if ResourceLoader.exists(spath):
			sm.albedo_texture = ResourceLoader.load(spath) as Texture2D
		sign_mats[sk] = sm

	var lpg_green: StandardMaterial3D = StandardMaterial3D.new()
	lpg_green.albedo_color = Color(0.46, 0.72, 0.44)
	lpg_green.roughness = 0.36
	lpg_green.metallic = 0.38

	var galon_blue: StandardMaterial3D = StandardMaterial3D.new()
	galon_blue.albedo_color = Color(0.24, 0.58, 0.78, 0.78)
	galon_blue.roughness = 0.14
	galon_blue.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var rubber_tire: StandardMaterial3D = StandardMaterial3D.new()
	rubber_tire.albedo_color = Color(0.11, 0.11, 0.12)
	rubber_tire.roughness = 0.92

	var oil_drum_red: StandardMaterial3D = StandardMaterial3D.new()
	oil_drum_red.albedo_color = Color(0.62, 0.18, 0.15)
	oil_drum_red.roughness = 0.44
	oil_drum_red.metallic = 0.42

	var burlap_sack: StandardMaterial3D = StandardMaterial3D.new()
	burlap_sack.albedo_color = Color(0.76, 0.68, 0.54)
	burlap_sack.roughness = 0.94

	var cardboard_box: StandardMaterial3D = StandardMaterial3D.new()
	cardboard_box.albedo_color = Color(0.64, 0.50, 0.34)
	cardboard_box.roughness = 0.88

	var thermos_red: StandardMaterial3D = StandardMaterial3D.new()
	thermos_red.albedo_color = Color(0.76, 0.16, 0.16)
	thermos_red.roughness = 0.28
	thermos_red.metallic = 0.18

	_mat_cache = {
		"toko_etalase": toko_etalase,
		"sign_toko_kelontong": sign_mats["sign_toko_kelontong"],
		"sign_kios_tani": sign_mats["sign_kios_tani"],
		"sign_toko_sembako": sign_mats["sign_toko_sembako"],
		"sign_warung_konter": sign_mats["sign_warung_konter"],
		"sign_warung_kopi": sign_mats["sign_warung_kopi"],
		"sign_bengkel_ban": sign_mats["sign_bengkel_ban"],
		"bengkel_rack": bengkel_rack,
		"warung_menu": warung_menu,
		"lpg_green": lpg_green,
		"galon_blue": galon_blue,
		"rubber_tire": rubber_tire,
		"oil_drum_red": oil_drum_red,
		"burlap_sack": burlap_sack,
		"cardboard_box": cardboard_box,
		"thermos_red": thermos_red,
		# Dinding plester tembok polos & bata ekspos rumah kampung Indonesia (nol garis strip kantor!)
		"wall_cream": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.90, 0.86, 0.77), 0.88, 0.42),
		"wall_sage": WorldBuilder._triplanar_mat("res://assets/textures/village_house_wall.png", Color(0.75, 0.81, 0.73), 0.88, 0.42),
		"wall_sky": WorldBuilder._triplanar_mat("res://assets/textures/ch5_office_wall.png", Color(0.77, 0.83, 0.87), 0.88, 0.42),
		"wall_peach": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.87, 0.75, 0.64), 0.88, 0.42),
		"wall_butter": WorldBuilder._triplanar_mat("res://assets/textures/ch4_depot_brick_aged.jpg", Color(0.78, 0.60, 0.50), 0.90, 0.50),
		"wall_weathered": WorldBuilder._triplanar_mat("res://assets/textures/house_wall_ext.png", Color(0.56, 0.54, 0.49), 0.94, 0.38),
		"wall_ab_cream": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.66, 0.62, 0.54), 0.92, 0.42),
		"wall_ab_sage": WorldBuilder._triplanar_mat("res://assets/textures/village_house_wall.png", Color(0.54, 0.59, 0.52), 0.92, 0.42),
		"wall_ab_sky": WorldBuilder._triplanar_mat("res://assets/textures/ch5_office_wall.png", Color(0.55, 0.60, 0.64), 0.92, 0.42),
		"wall_ab_peach": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.64, 0.54, 0.46), 0.92, 0.42),
		"wall_ab_brick": WorldBuilder._triplanar_mat("res://assets/textures/ch4_depot_brick_aged.jpg", Color(0.58, 0.44, 0.37), 0.93, 0.50),
		"wall_int": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.90, 0.88, 0.82), 0.86, 0.44),
		"wall_int_dark": WorldBuilder._triplanar_mat("res://assets/textures/weathered_wall.png", Color(0.46, 0.44, 0.41), 0.92, 0.44),
		"wood_teak": WorldBuilder._triplanar_mat("res://assets/textures/wood_furniture_jati.png", Color(0.86, 0.80, 0.74), 0.74, 0.72),
		"wood_beam": WorldBuilder._triplanar_mat("res://assets/textures/house_wood_beam.png", Color(0.54, 0.46, 0.38), 0.84, 0.45),
		"wood_aged": WorldBuilder._triplanar_mat("res://assets/textures/village_wood_aged.png", Color(0.66, 0.52, 0.38), 0.88, 0.55),
		"door_wood": WorldBuilder._triplanar_mat("res://assets/textures/village_door_wood.png", Color(0.58, 0.44, 0.32), 0.78, 0.55),
		"floor_tile": WorldBuilder._triplanar_mat("res://assets/textures/kitchen_ceramic_tile.png", Color(0.88, 0.86, 0.82), 0.56, 0.78),
		"floor_tile_dark": WorldBuilder._triplanar_mat("res://assets/textures/heritage_tile.png", Color(0.42, 0.41, 0.38), 0.72, 0.55),
		"roof_tile": WorldBuilder._triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.78, 0.54, 0.40), 0.84, 0.42),
		"roof_tile_brown": WorldBuilder._triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.56, 0.42, 0.34), 0.86, 0.42),
		"roof_tile_dark": WorldBuilder._triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.44, 0.40, 0.36), 0.90, 0.42),
		"roof_tin": WorldBuilder._triplanar_mat("res://assets/textures/rusted_metal.png", Color(0.74, 0.70, 0.66), 0.80, 0.40),
		"concrete": WorldBuilder._triplanar_mat("res://assets/textures/stone_well_mossy.png", Color(0.82, 0.81, 0.78), 0.90, 0.62),
		"table_wood": WorldBuilder._triplanar_mat("res://assets/textures/wood_furniture_jati.png", Color(0.92, 0.88, 0.84), 0.62, 0.95),
		"chair_rattan": WorldBuilder._triplanar_mat("res://assets/textures/furniture_chair_wood.png", Color(0.76, 0.71, 0.64), 0.74, 1.55),
		"kitchen_tile": WorldBuilder._triplanar_mat("res://assets/textures/kitchen_ceramic_tile.png", Color(0.94, 0.93, 0.90), 0.44, 1.25),
		"kitchen_cab": WorldBuilder._triplanar_mat("res://assets/textures/wood_furniture_jati.png", Color(0.78, 0.72, 0.66), 0.76, 0.85),
		"wall_decor": wall_decor_mat,
		"stove_metal": stove_metal,
		"clay_pot": clay_pot_mat,
		"bamboo_fence": WorldBuilder._triplanar_mat("res://assets/textures/bamboo_fence_natural.png", Color(0.92, 0.90, 0.86), 0.88, 0.85),
		"glass": glass_mat,
		"bulb_on": bulb_on,
		"bulb_off": bulb_off,
		"shade": shade_mat,
		"mattress": mattress_mat,
		"blanket_a": blanket_a,
		"blanket_b": blanket_b,
		"pillow": pillow_mat,
		"awning_red": awning_red,
		"awning_green": awning_green,
		"awning_blue": awning_blue,
		"awning_yellow": awning_yellow,
	}
	return _mat_cache


static func _pick_lively_wall(mc: Dictionary, seed_idx: int) -> Material:
	var palette: Array[String] = ["wall_cream", "wall_sage", "wall_sky", "wall_peach", "wall_butter"]
	return mc[palette[abs(seed_idx) % palette.size()]]


static func _pick_abandoned_wall(mc: Dictionary, seed_idx: int) -> Material:
	var palette: Array[String] = ["wall_ab_cream", "wall_ab_sage", "wall_ab_sky", "wall_ab_peach", "wall_ab_brick", "wall_weathered"]
	return mc[palette[abs(seed_idx) % palette.size()]]


static func build_house(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	variant: int,
	w: float,
	d: float,
	h_wall: float,
	_mats: Dictionary,
	is_abandoned: bool = false
) -> Node3D:
	var h: Node3D = Node3D.new()
	h.name = node_name
	h.position = pos
	h.rotation_degrees.y = yaw_deg
	parent.add_child(h)

	var mc: Dictionary = _get_cached_mats()
	var v: int = abs(variant) % 5 # 0..4 (Tipe 4 = Rumah 2 Lantai!)
	var color_seed: int = int(absf(pos.x * 3.0 + pos.z * 7.0)) + v

	var bw: float = clampf(w, 6.4, 9.2)
	var bd: float = clampf(d, 5.6, 8.2)
	var hw: float = clampf(h_wall, 3.05, 3.40)
	var wt: float = 0.22
	var porch_d: float = 1.65 if (v == 0 or v == 1 or v == 4) else 1.45

	var wall_ext_m: Material = (
		mc["wood_aged"] if v == 1 else _pick_abandoned_wall(mc, color_seed)
	) if is_abandoned else (
		mc["wood_aged"] if v == 1 else _pick_lively_wall(mc, color_seed)
	)
	var wall_int_m: Material = (mc["wood_aged"] if v == 1 else mc["wall_int_dark"]) if is_abandoned else (mc["wood_aged"] if v == 1 else mc["wall_int"])
	var wood_m: Material = mc["wood_teak"]
	var beam_m: Material = mc["wood_beam"]
	var door_m: Material = mc["door_wood"]
	var floor_m: Material = mc["wood_aged"] if v == 1 else (mc["floor_tile_dark"] if is_abandoned else mc["floor_tile"])
	var roof_m: Material = (
		mc["roof_tin"] if v == 3 else (mc["roof_tile_brown"] if (color_seed % 2 == 0) else mc["roof_tile_dark"])
	) if is_abandoned else (
		mc["roof_tin"] if v == 3 else (mc["roof_tile_brown"] if (color_seed % 3 == 0) else mc["roof_tile"])
	)
	var conc_m: Material = mc["concrete"]
	var glass_m: Material = mc["glass"]

	# 1. Pondasi Batu + Lantai Ubin Teraso / Papan Kayu + Tangga Beranda 3 Trap
	var found_h: float = 0.52 if v == 1 else (0.36 if v == 0 else 0.30)
	var total_d: float = bd + porch_d
	var center_z: float = porch_d * 0.5
	WorldBuilder._spawn_box(h, "Foundation", Vector3(0.0, found_h * 0.5 - 0.04, center_z), Vector3(bw + 0.36, found_h + 0.04, total_d + 0.32), conc_m, true)
	WorldBuilder._spawn_box(h, "MainFloor", Vector3(0.0, found_h - 0.03, center_z), Vector3(bw + 0.04, 0.06, total_d + 0.04), floor_m, true)
	var fy: float = found_h

	var main_door_x: float = (bw * 0.17) if v == 3 else 0.0
	var back_door_x: float = (bw * 0.18) if (v == 1 or v == 3) else 0.0
	var front_porch_z: float = bd * 0.5 + porch_d
	var back_z: float = -bd * 0.5

	WorldBuilder._spawn_box(h, "Stair1", Vector3(main_door_x, fy * 0.22, front_porch_z + 0.92), Vector3(2.35, fy * 0.44, 0.34), conc_m, false)
	WorldBuilder._spawn_box(h, "Stair2", Vector3(main_door_x, fy * 0.42, front_porch_z + 0.56), Vector3(2.33, fy * 0.84, 0.34), conc_m, false)
	WorldBuilder._spawn_box(h, "Stair3", Vector3(main_door_x, fy * 0.62, front_porch_z + 0.20), Vector3(2.30, fy * 0.76, 0.32), conc_m, false)
	WorldBuilder._spawn_walkable_ramp(h, "FrontPorchRamp", Vector3(main_door_x, -0.05, front_porch_z + 1.12), Vector3(main_door_x, fy + 0.01, front_porch_z - 0.04), 2.45)

	WorldBuilder._spawn_box(h, "BackStair1", Vector3(back_door_x, fy * 0.30, back_z - 0.62), Vector3(1.85, fy * 0.60, 0.42), conc_m, false)
	WorldBuilder._spawn_box(h, "BackStair2", Vector3(back_door_x, fy * 0.62, back_z - 0.26), Vector3(1.82, fy * 0.72, 0.36), conc_m, false)
	WorldBuilder._spawn_walkable_ramp(h, "BackPorchRamp", Vector3(back_door_x, -0.05, back_z - 0.92), Vector3(back_door_x, fy + 0.01, back_z + 0.04), 1.95)

	# 2. Dinding Luar Lantai 1 Berlubang Jendela Nyata
	var half_w: float = bw * 0.5
	var half_d: float = bd * 0.5
	var door_w: float = 1.32
	var door_h: float = 2.24
	var win_w: float = clampf((bw - door_w) * 0.24, 0.96, 1.36)
	var win_h: float = 1.14
	var win_sill_h: float = 1.06

	var front_openings: Array[Dictionary] = []
	if v == 3:
		front_openings = [
			{"cx": -half_w * 0.48, "w": minf(1.55, bw * 0.22), "sill": win_sill_h, "h": win_h, "window": true},
			{"cx": main_door_x, "w": door_w, "sill": 0.0, "h": door_h, "window": false},
		]
	else:
		var front_win_x: float = (door_w * 0.5 + half_w) * 0.5
		front_openings = [
			{"cx": -front_win_x, "w": win_w, "sill": win_sill_h, "h": win_h, "window": true},
			{"cx": 0.0, "w": door_w, "sill": 0.0, "h": door_h, "window": false},
			{"cx": front_win_x, "w": win_w, "sill": win_sill_h, "h": win_h, "window": true},
		]
	_build_wall_z_with_openings(h, "WallFront", half_d, fy, hw, wt, -half_w, half_w, front_openings, wall_ext_m, wood_m, glass_m)

	var back_win_x: float = -half_w * 0.52 if back_door_x >= 0.0 else half_w * 0.52
	var back_openings: Array[Dictionary] = [
		{"cx": back_win_x, "w": minf(win_w, 1.15), "sill": win_sill_h, "h": 1.05, "window": true},
		{"cx": back_door_x, "w": 1.22, "sill": 0.0, "h": door_h, "window": false},
	]
	back_openings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["cx"]) < float(b["cx"]))
	_build_wall_z_with_openings(h, "WallBack", -half_d, fy, hw, wt, -half_w, half_w, back_openings, wall_ext_m, wood_m, glass_m)

	_build_wall_x_with_openings(
		h, "WallLeft", -half_w, fy, hw, wt, -half_d, half_d,
		[{"cz": 0.25 if v != 1 else -0.55, "w": minf(1.32, bd * 0.24), "sill": win_sill_h, "h": win_h, "window": true}],
		wall_ext_m, wood_m, glass_m
	)

	if v == 2 and bd >= 5.8:
		_build_wall_x_with_openings(
			h, "WallRight", half_w, fy, hw, wt, -half_d, half_d,
			[{"cz": 0.20, "w": 1.16, "sill": 0.0, "h": door_h, "window": false}],
			wall_ext_m, wood_m, glass_m
		)
		var is_d6_locked_s: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and GameManager.current_day == 6)
		if is_d6_locked_s:
			WorldBuilder._spawn_box(h, "SideDoorLocked", Vector3(half_w, fy + door_h * 0.5, 0.20), Vector3(0.09, door_h - 0.02, 1.14), door_m, true)
		else:
			WorldBuilder._spawn_hinged_door(h, "SideDoor", "Pintu Samping Rumah", Vector3(half_w, fy, 0.20 - 0.56), 1.12, door_h - 0.02, -PI * 0.5, 92.0, door_m, wood_m)
		WorldBuilder._spawn_walkable_ramp(h, "SideDoorRamp", Vector3(half_w + 1.05, -0.05, 0.20), Vector3(half_w + 0.04, fy + 0.01, 0.20), 1.35)
	elif v == 4:
		WorldBuilder._spawn_box(h, "WallRightSolid", Vector3(half_w, fy + hw * 0.5, 0.0), Vector3(wt, hw, bd), wall_ext_m, true)
	else:
		_build_wall_x_with_openings(
			h, "WallRight", half_w, fy, hw, wt, -half_d, half_d,
			[{"cz": 0.25 if v != 1 else 0.55, "w": minf(1.32, bd * 0.24), "sill": win_sill_h, "h": win_h, "window": true}],
			wall_ext_m, wood_m, glass_m
		)

	var is_d6_kalirejo_locked: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch1_sub_zone == GameManager.Ch1SubZone.DESA_PENYANGGA and GameManager.current_day == 6)
	if is_d6_kalirejo_locked:
		# Hari 6: seluruh rumah warga Desa Kalirejo dikunci rapat dari dalam; ketuk pintu utama untuk memicu progres investigasi
		WorldBuilder._spawn_box(h, "MainDoorLocked", Vector3(main_door_x, fy + door_h * 0.5, half_d), Vector3(door_w - 0.02, door_h - 0.02, 0.09), door_m, true)
		WorldBuilder._spawn_box(h, "BackDoorLocked", Vector3(back_door_x, fy + door_h * 0.5, -half_d), Vector3(1.20, door_h - 0.02, 0.09), door_m, true)
		var knock_act: String = "day6_knock_house_1" if pos.z >= 105.0 else ("day6_knock_house_2" if pos.z >= 72.0 else "day6_knock_house_3")
		var knock_lbl: String = "Ketuk Pintu Rumah Warga Selatan (Terkunci)" if pos.z >= 105.0 else ("Ketuk Pintu Rumah Warga Tengah Gang (Terkunci)" if pos.z >= 72.0 else "Ketuk Pintu Rumah Warga Dekat Warung (Terkunci)")
		WorldBuilder._spawn_invisible_interactable(
			h, "Day6LockedDoorKnock", knock_lbl, knock_act,
			Vector3(main_door_x, fy + 1.15, half_d + 0.35), Vector3(1.75, 2.25, 1.15), false, false
		)
	else:
		var main_lbl: String = "Pintu Utama Rumah" if not is_abandoned else "Pintu Rumah Kosong"
		WorldBuilder._spawn_hinged_door(h, "MainDoor", main_lbl, Vector3(main_door_x - door_w * 0.5 + 0.02, fy, half_d), door_w - 0.04, door_h - 0.02, 0.0, -95.0, door_m, wood_m)
		WorldBuilder._spawn_hinged_door(h, "BackDoor", "Pintu Belakang Rumah", Vector3(back_door_x - 0.59, fy, -half_d), 1.18, door_h - 0.02, 0.0, 95.0, door_m, wood_m)

	# 3. Beranda Depan Berkolom & Berpagar
	var col_xs: Array[float] = [-half_w + 0.22, -1.35, 1.35, half_w - 0.22]
	if v == 3:
		col_xs = [-half_w + 0.22, -0.15, half_w - 0.22]
	for px: float in col_xs:
		WorldBuilder._spawn_box(h, "PorchCol_%d" % int(px * 10), Vector3(px, fy + (hw - 0.18) * 0.5, front_porch_z - 0.14), Vector3(0.20, hw - 0.18, 0.20), wood_m, true)
	if v == 0 or v == 1 or v == 4:
		var rail_w: float = maxf(0.60, (half_w - 0.22) - 1.35 - 0.18)
		var rail_cx: float = (1.35 + (half_w - 0.22)) * 0.5
		WorldBuilder._spawn_box(h, "PorchRailL", Vector3(-rail_cx, fy + 0.88, front_porch_z - 0.14), Vector3(rail_w, 0.11, 0.12), wood_m, true)
		WorldBuilder._spawn_box(h, "PorchRailR", Vector3(rail_cx, fy + 0.88, front_porch_z - 0.14), Vector3(rail_w, 0.11, 0.12), wood_m, true)
	elif v == 3:
		var rail_w3: float = maxf(0.80, (half_w - 0.22) - 0.25)
		WorldBuilder._spawn_box(h, "PorchRailL", Vector3(-half_w * 0.5 - 0.05, fy + 0.88, front_porch_z - 0.14), Vector3(rail_w3, 0.11, 0.12), wood_m, true)
	WorldBuilder._spawn_box(h, "PorchBeamFront", Vector3(0.0, fy + hw - 0.10, front_porch_z - 0.14), Vector3(bw + 0.12, 0.22, 0.22), beam_m, false)

	var interior_root: Node3D = Node3D.new()
	interior_root.name = "HouseInteriorProps"
	h.add_child(interior_root)

	var tbl_m: Material = mc["table_wood"]
	var chr_m: Material = mc["chair_rattan"]
	var kit_t: Material = mc["kitchen_tile"]
	var kit_c: Material = mc["kitchen_cab"]
	var bulb_m: Material = mc["bulb_off"] if is_abandoned else mc["bulb_on"]

	# 4. Plafon / Lantai 2 & Atap Utuh
	if v == 4:
		# === TIPE 4: RUMAH 2 LANTAI + TANGGA DALAM + 2 KAMAR TIDUR + BALKON LANTAI 2 ===
		var f2_y: float = fy + hw + 0.14
		var hw2: float = 2.95
		# Dak lantai 2 dengan lubang tangga di sisi kanan (x > half_w - 1.35, z in [-1.5, 2.2])
		var left_slab_w: float = bw - 1.45
		WorldBuilder._spawn_box(h, "Floor2SlabL", Vector3(-half_w + left_slab_w * 0.5, fy + hw + 0.06, center_z), Vector3(left_slab_w, 0.16, total_d + 0.12), floor_m, true)
		WorldBuilder._spawn_box(h, "Floor2SlabRFront", Vector3(half_w - 0.72, fy + hw + 0.06, half_d + porch_d * 0.5), Vector3(1.48, 0.16, porch_d + 0.16), floor_m, true)
		WorldBuilder._spawn_box(h, "Floor2SlabRBack", Vector3(half_w - 0.72, fy + hw + 0.06, -half_d + 0.85), Vector3(1.48, 0.16, 1.75), floor_m, true)

		# Tangga kayu arsitektural utuh (balok stringer miring + anak tangga tertutup + pegangan tangga)
		var stair_x: float = half_w - 0.68
		var st_start: Vector3 = Vector3(stair_x, fy + 0.02, half_d - 0.75)
		var st_end: Vector3 = Vector3(stair_x, f2_y + 0.02, -half_d + 1.65)
		WorldBuilder._spawn_walkable_ramp(h, "InteriorStairRamp", st_start, st_end, 1.16)
		var st_vec: Vector3 = st_end - st_start
		var st_len: float = st_vec.length()
		var st_mid: Vector3 = (st_start + st_end) * 0.5
		var st_basis: Basis = Basis.looking_at(st_vec / maxf(st_len, 0.01), Vector3.UP)
		for str_s: float in [-0.54, 0.54]:
			var str_mi: MeshInstance3D = WorldBuilder._spawn_box(interior_root, "StairStringer_%d" % int(str_s * 100), st_mid + Vector3(str_s, -0.14, 0.0), Vector3(0.09, 0.28, st_len + 0.12), wood_m, false)
			str_mi.basis = st_basis
		var rail_mi: MeshInstance3D = WorldBuilder._spawn_box(interior_root, "StairHandrail", st_mid + Vector3(-0.54, 0.88, 0.0), Vector3(0.08, 0.09, st_len + 0.10), wood_m, false)
		rail_mi.basis = st_basis
		var step_cnt: int = 12
		var step_rise: float = (f2_y - fy) / float(step_cnt)
		var step_run: float = absf(st_end.z - st_start.z) / float(step_cnt)
		for si: int in range(step_cnt):
			var st_t: float = (float(si) + 0.5) / float(step_cnt)
			var st_z: float = lerpf(st_start.z, st_end.z, st_t)
			var st_y: float = fy + step_rise * float(si + 1)
			WorldBuilder._spawn_box(interior_root, "IntStep_%d" % si, Vector3(stair_x, st_y - 0.04, st_z), Vector3(1.12, 0.08, step_run + 0.06), wood_m, false)
			WorldBuilder._spawn_box(interior_root, "IntRiser_%d" % si, Vector3(stair_x, st_y - step_rise * 0.5 - 0.02, st_z + step_run * 0.45), Vector3(1.08, step_rise + 0.02, 0.06), wall_int_m, false)
			if si % 3 == 0:
				WorldBuilder._spawn_box(interior_root, "StairPost_%d" % si, Vector3(stair_x - 0.54, st_y + 0.44, st_z), Vector3(0.07, 0.90, 0.07), wood_m, false)
		WorldBuilder._spawn_box(interior_root, "StairGuardTop", Vector3(stair_x - 0.56, f2_y + 0.45, 0.15), Vector3(0.08, 0.90, bd - 2.2), wood_m, true)

		# Dinding Lantai 2 (dengan pintu balkon di depan + jendela samping & belakang)
		_build_wall_z_with_openings(
			h, "Wall2Front", half_d, f2_y, hw2, wt, -half_w, half_w,
			[
				{"cx": -half_w * 0.52, "w": 1.15, "sill": 0.96, "h": 1.05, "window": true},
				{"cx": 0.0, "w": 1.24, "sill": 0.0, "h": 2.15, "window": false},
				{"cx": half_w * 0.52, "w": 1.15, "sill": 0.96, "h": 1.05, "window": true},
			],
			wall_ext_m, wood_m, glass_m
		)
		_build_wall_z_with_openings(
			h, "Wall2Back", -half_d, f2_y, hw2, wt, -half_w, half_w,
			[{"cx": 0.0, "w": 1.35, "sill": 0.96, "h": 1.05, "window": true}],
			wall_ext_m, wood_m, glass_m
		)
		_build_wall_x_with_openings(
			h, "Wall2Left", -half_w, f2_y, hw2, wt, -half_d, half_d,
			[{"cz": 0.0, "w": 1.25, "sill": 0.96, "h": 1.05, "window": true}],
			wall_ext_m, wood_m, glass_m
		)
		_build_wall_x_with_openings(
			h, "Wall2Right", half_w, f2_y, hw2, wt, -half_d, half_d,
			[{"cz": 0.0, "w": 1.25, "sill": 0.96, "h": 1.05, "window": true}],
			wall_ext_m, wood_m, glass_m
		)
		WorldBuilder._spawn_hinged_door(h, "BalconyDoor", "Pintu Balkon Lantai 2", Vector3(-0.60, f2_y, half_d), 1.20, 2.12, 0.0, -95.0, door_m, wood_m)

		# Pagar Balkon Lantai 2 + Tiang Balkon
		WorldBuilder._spawn_box(h, "BalconyRailFront", Vector3(0.0, f2_y + 0.92, front_porch_z - 0.14), Vector3(bw - 0.18, 0.12, 0.12), wood_m, true)
		WorldBuilder._spawn_box(h, "BalconyRailLow", Vector3(0.0, f2_y + 0.45, front_porch_z - 0.14), Vector3(bw - 0.18, 0.08, 0.08), wood_m, false)
		for bpx: float in [-half_w + 0.22, -1.35, 1.35, half_w - 0.22]:
			WorldBuilder._spawn_box(h, "BalconyCol_%d" % int(bpx * 10), Vector3(bpx, f2_y + hw2 * 0.5, front_porch_z - 0.14), Vector3(0.18, hw2, 0.18), wood_m, true)

		# Sekat Kamar Tidur Lantai 2 (x = -0.82 agar 100% bebas dari bukaan Pintu Balkon x = -0.62..+0.62!)
		var p2_x: float = -0.82
		_build_wall_x_with_openings(
			h, "Part2F", p2_x, f2_y, hw2, 0.18, -half_d, half_d,
			[{"cz": -0.45, "w": 1.16, "sill": 0.0, "h": 2.14, "window": false}],
			wall_int_m, wood_m, glass_m
		)
		WorldBuilder._spawn_hinged_door(h, "BedroomDoor2F", "Pintu Kamar Lantai 2", Vector3(p2_x, f2_y, -0.45 + 0.56), 1.12, 2.12, PI * 0.5, 92.0, door_m, wood_m)
		_spawn_bed_set(interior_root, "Bed2F", Vector3(-half_w + 0.88, f2_y, 0.45), false, tbl_m, mc["mattress"], mc["blanket_a"], mc["pillow"])
		WorldBuilder._spawn_box(interior_root, "Wardrobe2F", Vector3(-half_w + 0.48, f2_y + 0.96, -half_d + 0.72), Vector3(0.54, 1.92, 0.92), kit_c, true)

		# Lantai 1: Kamar Tidur Lantai 1 (kiri) + Ruang Tamu + Dapur Belakang
		var p1_x: float = -0.45
		var p1_back: float = -bd * 0.12
		WorldBuilder._spawn_box(h, "Part1FFront", Vector3(p1_x, fy + hw * 0.5, half_d - 0.85), Vector3(0.18, hw, 1.70), wall_int_m, true)
		WorldBuilder._spawn_box(h, "Part1FTop", Vector3(p1_x, fy + door_h + (hw - door_h) * 0.5, 0.45), Vector3(0.18, hw - door_h, 1.22), wall_int_m, true)
		WorldBuilder._spawn_box(h, "Part1FSouth", Vector3((-half_w + p1_x) * 0.5, fy + hw * 0.5, p1_back), Vector3(absf(-half_w - p1_x), hw, 0.18), wall_int_m, true)
		WorldBuilder._spawn_hinged_door(h, "BedroomDoor1F", "Pintu Kamar Lantai 1", Vector3(p1_x, fy, 1.02), 1.08, door_h - 0.02, PI * 0.5, 92.0, door_m, wood_m)
		_spawn_bed_set(interior_root, "Bed1F", Vector3(-half_w + 0.88, fy, half_d - 1.32), false, tbl_m, mc["mattress"], mc["blanket_b"], mc["pillow"])
		_spawn_four_leg_table(interior_root, "LivingTable4", Vector3(0.65, fy, 1.15), 1.10, 0.70, 0.65, tbl_m)
		WorldBuilder._spawn_wooden_chair(interior_root, "LivingChair4", Vector3(0.65, fy, 0.56), 0.0, chr_m, tbl_m)
		_spawn_kitchen_counter(interior_root, "Kit4", Vector3(-half_w + 1.35, fy, -half_d + 0.48), 1.95, kit_c, kit_t, tbl_m)

		# Plafon Lantai 2 + Atap Limasan Utuh
		WorldBuilder._spawn_box(h, "Ceiling2F", Vector3(0.0, f2_y + hw2 + 0.06, center_z), Vector3(bw + 0.16, 0.14, total_d + 0.16), beam_m, true)
		WorldBuilder._build_pitched_roof(h, Vector3(0.0, f2_y + hw2 + 0.13, center_z), bw + 1.45, total_d + 1.35, 1.85, roof_m, wood_m)
	else:
		WorldBuilder._spawn_box(h, "Ceiling", Vector3(0.0, fy + hw + 0.06, center_z), Vector3(bw + 0.16, 0.14, total_d + 0.16), beam_m, true)
		for bz_ratio: float in [-0.36, -0.10, 0.18, 0.42]:
			WorldBuilder._spawn_box(h, "CeilingBeam_%d" % int(bz_ratio * 100), Vector3(0.0, fy + hw - 0.07, bd * bz_ratio), Vector3(bw - 0.36, 0.12, 0.14), wood_m, false)
		var ridge_h: float = 2.25 if v == 1 else (2.00 if v == 0 else (1.72 if v == 2 else 1.52))
		WorldBuilder._build_pitched_roof(h, Vector3(0.0, fy + hw + 0.13, center_z), bw + 1.35, total_d + 1.30, ridge_h, roof_m, wood_m)

	# 5. DENAH & TATA RUANG BERBEDA UNTUK TIPE 0..3
	match v:
		0:
			# TIPE 0: DENAH 4 RUANGAN MIRIP POS SEKTOR IV (2 Kamar Berpintu mengapit Lorong + Dapur Belakang)
			var hall_half: float = clampf(bw * 0.17, 1.05, 1.35)
			var back_split_z: float = -bd * 0.12
			var room_door_z: float = bd * 0.16
			var rd_w: float = 1.08
			for side_s: float in [-1.0, 1.0]:
				var px_s: float = side_s * hall_half
				var tag_s: String = "L" if side_s < 0.0 else "R"
				var seg_f: float = maxf(0.35, half_d - (room_door_z + rd_w * 0.5))
				var seg_b: float = maxf(0.35, (room_door_z - rd_w * 0.5) - back_split_z)
				WorldBuilder._spawn_box(h, "Part%sFront" % tag_s, Vector3(px_s, fy + hw * 0.5, room_door_z + rd_w * 0.5 + seg_f * 0.5), Vector3(0.18, hw, seg_f), wall_int_m, true)
				WorldBuilder._spawn_box(h, "Part%sBack" % tag_s, Vector3(px_s, fy + hw * 0.5, back_split_z + seg_b * 0.5), Vector3(0.18, hw, seg_b), wall_int_m, true)
				WorldBuilder._spawn_box(h, "Part%sTop" % tag_s, Vector3(px_s, fy + door_h + (hw - door_h) * 0.5, room_door_z), Vector3(0.18, hw - door_h, rd_w + 0.08), wall_int_m, true)
				var span_w: float = absf(side_s * half_w - px_s)
				WorldBuilder._spawn_box(h, "Part%sSouth" % tag_s, Vector3((side_s * half_w + px_s) * 0.5, fy + hw * 0.5, back_split_z), Vector3(span_w, hw, 0.18), wall_int_m, true)
				var d_lbl: String = "Pintu Kamar Utama" if side_s < 0.0 else "Pintu Kamar Tamu"
				WorldBuilder._spawn_hinged_door(h, "RoomDoor_%s" % tag_s, d_lbl, Vector3(px_s, fy, room_door_z + rd_w * 0.5 - 0.02), rd_w - 0.04, door_h - 0.02, PI * 0.5, 92.0 if side_s < 0.0 else -92.0, door_m, wood_m)
			_spawn_bed_set(interior_root, "BedL", Vector3(-half_w + 0.85, fy, half_d - 1.30), false, tbl_m, mc["mattress"], mc["blanket_a"], mc["pillow"])
			WorldBuilder._spawn_box(interior_root, "WardrobeL", Vector3(-half_w + 0.46, fy + 0.96, back_split_z + 0.58), Vector3(0.54, 1.92, 0.90), kit_c, true)
			_spawn_bed_set(interior_root, "BedR", Vector3(half_w - 0.85, fy, half_d - 1.30), false, tbl_m, mc["mattress"], mc["blanket_b"], mc["pillow"])
			_spawn_kitchen_counter(interior_root, "Kit0", Vector3(-half_w + 1.35, fy, -half_d + 0.48), 1.95, kit_c, kit_t, tbl_m)
			_spawn_four_leg_table(interior_root, "Dine0", Vector3(half_w - 1.25, fy, -half_d + 1.12), 1.05, 0.72, 0.64, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "DineChair0", Vector3(half_w - 1.25, fy, -half_d + 1.66), PI, chr_m, tbl_m)

		1:
			# TIPE 1: RUMAH PANGGUNG KAYU TERBUKA (Ruang Tamu luas di depan + Kamar Belakang-Kiri + Dapur)
			var mid_z: float = -bd * 0.04
			var room_x_split: float = -0.15
			var km_w: float = absf(-half_w - room_x_split)
			var km_door_x: float = room_x_split - 0.68
			var km_left_w: float = maxf(0.45, km_w - 1.26)
			WorldBuilder._spawn_box(h, "PartBackRoomWall", Vector3(-half_w + km_left_w * 0.5, fy + hw * 0.5, mid_z), Vector3(km_left_w, hw, 0.18), wall_int_m, true)
			WorldBuilder._spawn_box(h, "PartBackRoomTop", Vector3(km_door_x, fy + door_h + (hw - door_h) * 0.5, mid_z), Vector3(1.18, hw - door_h, 0.18), wall_int_m, true)
			WorldBuilder._spawn_box(h, "PartBackRoomSide", Vector3(room_x_split, fy + hw * 0.5, (-half_d + mid_z) * 0.5), Vector3(0.18, hw, absf(mid_z - (-half_d))), wall_int_m, true)
			WorldBuilder._spawn_hinged_door(h, "BedroomDoor", "Pintu Kamar Tidur", Vector3(km_door_x - 0.54, fy, mid_z), 1.08, door_h - 0.02, 0.0, -92.0, door_m, wood_m)
			_spawn_four_leg_table(interior_root, "LivingTable1", Vector3(-half_w * 0.52, fy, bd * 0.24), 1.15, 0.68, 0.68, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "LivingChair1A", Vector3(-half_w * 0.52, fy, bd * 0.24 - 0.60), 0.0, chr_m, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "LivingChair1B", Vector3(-half_w * 0.52, fy, bd * 0.24 + 0.60), PI, chr_m, tbl_m)
			WorldBuilder._spawn_box(interior_root, "LivingBaleR", Vector3(half_w - 0.85, fy + 0.24, bd * 0.20), Vector3(1.15, 0.44, 1.85), wood_m, true)
			_spawn_bed_set(interior_root, "Bed1", Vector3(-half_w + 0.88, fy, -half_d + 1.25), false, tbl_m, mc["mattress"], mc["blanket_b"], mc["pillow"])
			_spawn_kitchen_counter(interior_root, "Kit1", Vector3(half_w - 0.50, fy, -half_d + 1.45), 0.65, kit_c, kit_t, tbl_m, true, 1.85)

		2:
			# TIPE 2: RUMAH TEMBOK BERTERAS L + PINTU SAMPING
			var part_x2: float = -bw * 0.14
			var room_back_z2: float = -bd * 0.06
			var rd_z2: float = bd * 0.18
			var seg_f2: float = maxf(0.35, half_d - (rd_z2 + 0.56))
			var seg_b2: float = maxf(0.35, (rd_z2 - 0.56) - room_back_z2)
			WorldBuilder._spawn_box(h, "Part2Front", Vector3(part_x2, fy + hw * 0.5, rd_z2 + 0.56 + seg_f2 * 0.5), Vector3(0.18, hw, seg_f2), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part2Back", Vector3(part_x2, fy + hw * 0.5, room_back_z2 + seg_b2 * 0.5), Vector3(0.18, hw, seg_b2), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part2Top", Vector3(part_x2, fy + door_h + (hw - door_h) * 0.5, rd_z2), Vector3(0.18, hw - door_h, 1.18), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part2South", Vector3((-half_w + part_x2) * 0.5, fy + hw * 0.5, room_back_z2), Vector3(absf(-half_w - part_x2), hw, 0.18), wall_int_m, true)
			WorldBuilder._spawn_hinged_door(h, "BedroomDoor", "Pintu Kamar Tidur", Vector3(part_x2, fy, rd_z2 + 0.54), 1.08, door_h - 0.02, PI * 0.5, 92.0, door_m, wood_m)
			_spawn_bed_set(interior_root, "Bed2", Vector3(-half_w + 0.88, fy, half_d - 1.30), false, tbl_m, mc["mattress"], mc["blanket_a"], mc["pillow"])
			WorldBuilder._spawn_box(interior_root, "Wardrobe2", Vector3(-half_w + 0.48, fy + 0.96, room_back_z2 + 0.55), Vector3(0.55, 1.92, 0.92), kit_c, true)
			_spawn_four_leg_table(interior_root, "FamilyTable2", Vector3(half_w * 0.42, fy, half_d - 1.15), 1.25, 0.72, 0.70, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "FamChair2A", Vector3(half_w * 0.42 - 0.80, fy, half_d - 1.15), PI * 0.5, chr_m, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "FamChair2B", Vector3(half_w * 0.42 + 0.80, fy, half_d - 1.15), -PI * 0.5, chr_m, tbl_m)
			_spawn_kitchen_counter(interior_root, "Kit2", Vector3(-half_w + 1.40, fy, -half_d + 0.48), 2.05, kit_c, kit_t, tbl_m)
			_spawn_four_leg_table(interior_root, "Dine2", Vector3(half_w - 1.30, fy, -half_d + 1.05), 1.05, 0.72, 0.62, tbl_m)

		3:
			# TIPE 3: RUMAH KAMPUNG ASIMETRIS + EMPERAN GUDANG SAMPING
			var part_x3: float = -0.10
			var room_back_z3: float = -bd * 0.08
			var rd_z3: float = bd * 0.16
			var seg_f3: float = maxf(0.35, half_d - (rd_z3 + 0.56))
			var seg_b3: float = maxf(0.35, (rd_z3 - 0.56) - room_back_z3)
			WorldBuilder._spawn_box(h, "Part3Front", Vector3(part_x3, fy + hw * 0.5, rd_z3 + 0.56 + seg_f3 * 0.5), Vector3(0.18, hw, seg_f3), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part3Back", Vector3(part_x3, fy + hw * 0.5, room_back_z3 + seg_b3 * 0.5), Vector3(0.18, hw, seg_b3), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part3Top", Vector3(part_x3, fy + door_h + (hw - door_h) * 0.5, rd_z3), Vector3(0.18, hw - door_h, 1.18), wall_int_m, true)
			WorldBuilder._spawn_box(h, "Part3South", Vector3((-half_w + part_x3) * 0.5, fy + hw * 0.5, room_back_z3), Vector3(absf(-half_w - part_x3), hw, 0.18), wall_int_m, true)
			WorldBuilder._spawn_hinged_door(h, "BedroomDoor", "Pintu Kamar Tidur", Vector3(part_x3, fy, rd_z3 + 0.54), 1.08, door_h - 0.02, PI * 0.5, 92.0, door_m, wood_m)
			_spawn_bed_set(interior_root, "Bed3", Vector3(-half_w + 0.88, fy, half_d - 1.32), false, tbl_m, mc["mattress"], mc["blanket_b"], mc["pillow"])
			WorldBuilder._spawn_box(interior_root, "Wardrobe3", Vector3(-half_w + 0.46, fy + 0.96, room_back_z3 + 0.55), Vector3(0.54, 1.92, 0.90), kit_c, true)
			_spawn_four_leg_table(interior_root, "LongTable3", Vector3(half_w - 0.82, fy, 0.15), 0.78, 0.72, 1.45, tbl_m)
			WorldBuilder._spawn_wooden_chair(interior_root, "LongChair3", Vector3(half_w - 1.48, fy, 0.15), PI * 0.5, chr_m, tbl_m)
			_spawn_kitchen_counter(interior_root, "Kit3", Vector3(-half_w + 1.35, fy, -half_d + 0.48), 1.95, kit_c, kit_t, tbl_m)
			var shed_x: float = -half_w - 0.98
			WorldBuilder._spawn_box(h, "SideShedFloor", Vector3(shed_x, fy * 0.45, -0.4), Vector3(1.85, fy * 0.90, 3.1), conc_m, true)
			WorldBuilder._spawn_box(h, "SideShedPostF", Vector3(shed_x - 0.80, fy + 1.05, 1.00), Vector3(0.14, 2.15, 0.14), wood_m, true)
			WorldBuilder._spawn_box(h, "SideShedPostB", Vector3(shed_x - 0.80, fy + 1.05, -1.80), Vector3(0.14, 2.15, 0.14), wood_m, true)
			var s_roof: MeshInstance3D = WorldBuilder._spawn_box(h, "SideShedRoof", Vector3(shed_x, fy + 2.24, -0.4), Vector3(2.15, 0.10, 3.45), mc["roof_tin"], false)
			s_roof.rotation_degrees.z = 14.0
			WorldBuilder._spawn_box(h, "SideShedBench", Vector3(shed_x - 0.22, fy + 0.36, -0.4), Vector3(0.38, 0.06, 1.48), wood_m, true)

	_spawn_house_interior_and_porch_details(h, interior_root, v, bw, bd, fy, hw, porch_d, main_door_x, mc)
	_spawn_lightweight_pendant(h, "PorchPendant", Vector3(main_door_x, fy + hw - 0.46, half_d + porch_d * 0.46), fy + hw - 0.04, mc["shade"], bulb_m)
	_spawn_lightweight_pendant(interior_root, "HallPendant", Vector3(main_door_x * 0.5, fy + hw - 0.48, bd * 0.14), fy + hw - 0.04, mc["shade"], bulb_m)

	_apply_house_cull(interior_root, 15.5, true)
	for ch_node: Node in h.get_children():
		if ch_node == interior_root:
			continue
		if ch_node is MeshInstance3D:
			var mi: MeshInstance3D = ch_node as MeshInstance3D
			var nm: String = mi.name
			if nm.begins_with("Stair") or nm.begins_with("BackStair") or nm.begins_with("CeilingBeam") or nm.begins_with("PorchRail") or nm.begins_with("BalconyRail") or nm.begins_with("SideShed"):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 26.0
				mi.visibility_range_end_margin = 3.5
			elif nm == "Foundation" or nm == "MainFloor" or nm.begins_with("Ceiling") or nm.begins_with("Part") or nm.begins_with("Floor2"):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 38.0
				mi.visibility_range_end_margin = 4.0
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 56.0
				mi.visibility_range_end_margin = 6.0
		else:
			_apply_house_cull(ch_node, 36.0, true)
	return h


static func build_ruko(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	sign_text: String,
	awning_idx: int,
	w: float,
	d: float,
	is_abandoned: bool = false
) -> Node3D:
	# Ruko 2 Lantai khas pinggir jalan raya Indonesia: lantai bawah toko terbuka + etalase + kanopi warna + papan nama,
	# tangga dalam ke lantai 2 + balkon depan!
	var r: Node3D = Node3D.new()
	r.name = node_name
	r.position = pos
	r.rotation_degrees.y = yaw_deg
	parent.add_child(r)

	var mc: Dictionary = _get_cached_mats()
	var bw: float = clampf(w, 6.2, 8.4)
	var bd: float = clampf(d, 6.0, 7.6)
	var half_w: float = bw * 0.5
	var half_d: float = bd * 0.5
	var hw1: float = 3.35
	var hw2: float = 3.05
	var wt: float = 0.22
	var fy: float = 0.30
	var porch_d: float = 1.65

	var wall_m: Material = mc["wall_weathered"] if is_abandoned else _pick_lively_wall(mc, awning_idx + 1)
	var wall_int_m: Material = mc["wall_int_dark"] if is_abandoned else mc["wall_int"]
	var awnings: Array[String] = ["awning_red", "awning_green", "awning_blue", "awning_yellow"]
	var awn_m: Material = mc[awnings[abs(awning_idx) % awnings.size()]]
	var conc_m: Material = mc["concrete"]
	var floor_m: Material = mc["floor_tile_dark"] if is_abandoned else mc["floor_tile"]
	var wood_m: Material = mc["wood_teak"]
	var door_m: Material = mc["door_wood"]
	var glass_m: Material = mc["glass"]

	# Pondasi & lantai toko + teras ruko
	WorldBuilder._spawn_box(r, "Foundation", Vector3(0.0, fy * 0.5, porch_d * 0.5), Vector3(bw + 0.20, fy, bd + porch_d + 0.20), conc_m, true)
	WorldBuilder._spawn_box(r, "ShopFloor", Vector3(0.0, fy - 0.02, porch_d * 0.5), Vector3(bw, 0.05, bd + porch_d), floor_m, true)
	WorldBuilder._spawn_walkable_ramp(r, "RukoRamp", Vector3(0.0, -0.04, half_d + porch_d + 0.85), Vector3(0.0, fy + 0.01, half_d + porch_d - 0.05), bw - 0.6)

	# Dinding Lantai 1: muka depan lebar terbuka (gaya rolling door terbuka) + dinding samping & belakang
	WorldBuilder._spawn_box(r, "Wall1L", Vector3(-half_w, fy + hw1 * 0.5, 0.0), Vector3(wt, hw1, bd), wall_m, true)
	WorldBuilder._spawn_box(r, "Wall1R", Vector3(half_w, fy + hw1 * 0.5, 0.0), Vector3(wt, hw1, bd), wall_m, true)
	_build_wall_z_with_openings(r, "Wall1Back", -half_d, fy, hw1, wt, -half_w, half_w, [{"cx": 0.0, "w": 1.22, "sill": 0.0, "h": 2.20, "window": false}], wall_m, wood_m, glass_m)
	WorldBuilder._spawn_hinged_door(r, "RukoBackDoor", "Pintu Belakang Ruko", Vector3(-0.59, fy, -half_d), 1.18, 2.18, 0.0, 95.0, door_m, wood_m)
	# Tiang depan & balok pintu gulung (terbuka lebar 3.6m di tengah!)
	var front_pier_w: float = maxf(0.85, (bw - 3.6) * 0.5)
	WorldBuilder._spawn_box(r, "FrontPierL", Vector3(-half_w + front_pier_w * 0.5, fy + hw1 * 0.5, half_d), Vector3(front_pier_w, hw1, wt), wall_m, true)
	WorldBuilder._spawn_box(r, "FrontPierR", Vector3(half_w - front_pier_w * 0.5, fy + hw1 * 0.5, half_d), Vector3(front_pier_w, hw1, wt), wall_m, true)
	WorldBuilder._spawn_box(r, "FrontHeader", Vector3(0.0, fy + 2.88, half_d), Vector3(3.8, 0.94, wt), wall_m, true)

	# Kanopi warna ruko solid menempel di bawah dak balkon + penyangga besi (anti-melayang)
	var awn: MeshInstance3D = WorldBuilder._spawn_box(r, "RukoAwning", Vector3(0.0, fy + 2.96, half_d + porch_d * 0.48), Vector3(bw + 0.12, 0.14, porch_d + 0.14), awn_m, false)
	awn.rotation_degrees.x = 9.0
	for bsx: float in [-half_w + 0.25, half_w - 0.25]:
		var brk: MeshInstance3D = WorldBuilder._spawn_box(r, "AwningBracket_%d" % int(bsx * 10), Vector3(bsx, fy + 2.72, half_d + porch_d * 0.36), Vector3(0.09, 0.09, porch_d * 0.78), mc["wood_beam"], false)
		brk.rotation_degrees.x = -24.0
	var ruko_sign_mat: Material = _pick_shop_sign_mat(mc, sign_text)
	var sb_w: float = minf(bw * 0.84, 5.2)
	var sb_h: float = 1.24
	WorldBuilder._spawn_box(r, "SignBoard", Vector3(0.0, fy + hw1 + 0.62, half_d + porch_d + 0.04), Vector3(sb_w + 0.10, sb_h + 0.10, 0.09), mc["wood_beam"], false)
	if ruko_sign_mat != null:
		_spawn_textured_panel(r, "ShopSignFace", Vector3(0.0, fy + hw1 + 0.62, half_d + porch_d + 0.095), Vector2(sb_w, sb_h), 0.0, ruko_sign_mat)
	else:
		var lbl: Label3D = Label3D.new()
		lbl.name = "ShopSignLabel"
		lbl.text = sign_text
		lbl.font_size = 36
		lbl.pixel_size = 0.0082
		lbl.modulate = Color(0.98, 0.96, 0.90)
		lbl.outline_size = 8
		lbl.position = Vector3(0.0, fy + hw1 + 0.62, half_d + porch_d + 0.11)
		r.add_child(lbl)

	# Lantai 2 Ruko + Balkon + Tangga Dalam Sisi Kanan
	var f2_y: float = fy + hw1 + 0.14
	var slab_l_w: float = bw - 1.35
	WorldBuilder._spawn_box(r, "Floor2L", Vector3(-half_w + slab_l_w * 0.5, fy + hw1 + 0.06, porch_d * 0.5), Vector3(slab_l_w, 0.16, bd + porch_d), floor_m, true)
	WorldBuilder._spawn_box(r, "Floor2RFront", Vector3(half_w - 0.68, fy + hw1 + 0.06, half_d + porch_d * 0.5), Vector3(1.38, 0.16, porch_d + 0.12), floor_m, true)
	WorldBuilder._spawn_box(r, "Floor2RBack", Vector3(half_w - 0.68, fy + hw1 + 0.06, -half_d + 0.85), Vector3(1.38, 0.16, 1.72), floor_m, true)
	WorldBuilder._spawn_walkable_ramp(r, "RukoStairRamp", Vector3(half_w - 0.65, fy + 0.02, half_d - 0.85), Vector3(half_w - 0.65, f2_y + 0.02, -half_d + 1.65), 1.12)

	_build_wall_z_with_openings(
		r, "Wall2Front", half_d, f2_y, hw2, wt, -half_w, half_w,
		[
			{"cx": -half_w * 0.48, "w": 1.15, "sill": 0.95, "h": 1.05, "window": true},
			{"cx": 0.25, "w": 1.18, "sill": 0.0, "h": 2.15, "window": false},
		],
		wall_m, wood_m, glass_m
	)
	WorldBuilder._spawn_hinged_door(r, "RukoBalconyDoor", "Pintu Balkon Ruko", Vector3(0.25 - 0.57, f2_y, half_d), 1.14, 2.12, 0.0, -95.0, door_m, wood_m)
	WorldBuilder._spawn_box(r, "Wall2L", Vector3(-half_w, f2_y + hw2 * 0.5, 0.0), Vector3(wt, hw2, bd), wall_m, true)
	WorldBuilder._spawn_box(r, "Wall2R", Vector3(half_w, f2_y + hw2 * 0.5, 0.0), Vector3(wt, hw2, bd), wall_m, true)
	_build_wall_z_with_openings(r, "Wall2Back", -half_d, f2_y, hw2, wt, -half_w, half_w, [{"cx": 0.0, "w": 1.30, "sill": 0.95, "h": 1.05, "window": true}], wall_m, wood_m, glass_m)
	# Pagar Balkon Ruko & Dak Atap + Parapet khas Ruko Indonesia
	WorldBuilder._spawn_box(r, "BalconyWall", Vector3(0.0, f2_y + 0.48, half_d + porch_d - 0.10), Vector3(bw, 0.96, 0.16), wall_m, true)
	WorldBuilder._spawn_box(r, "RukoRoofSlab", Vector3(0.0, f2_y + hw2 + 0.08, porch_d * 0.5), Vector3(bw + 0.35, 0.18, bd + porch_d + 0.35), conc_m, true)
	WorldBuilder._spawn_box(r, "RukoParapetF", Vector3(0.0, f2_y + hw2 + 0.48, half_d + porch_d - 0.06), Vector3(bw + 0.24, 0.65, 0.20), wall_m, false)

	# Interior Toko Lantai 1 (etalase kaca, rak dagangan bertekstur Gemini, meja kasir) + Kasur Lantai 2
	var interior_root: Node3D = Node3D.new()
	interior_root.name = "RukoInteriorProps"
	r.add_child(interior_root)
	WorldBuilder._spawn_box(interior_root, "ShopCounter", Vector3(-half_w * 0.32, fy + 0.48, 0.35), Vector3(bw * 0.48, 0.96, 0.72), mc["kitchen_cab"], true)
	WorldBuilder._spawn_box(interior_root, "ShopCounterTop", Vector3(-half_w * 0.32, fy + 0.98, 0.35), Vector3(bw * 0.50, 0.06, 0.78), mc["kitchen_tile"], true)
	WorldBuilder._spawn_box(interior_root, "ShopShelfL", Vector3(-half_w + 0.38, fy + 1.05, -0.35), Vector3(0.45, 2.10, bd * 0.62), wood_m, true)
	# Rak dinding belakang penuh dagangan (tekstur Gemini) agar bagian dalam toko terlihat hidup dari jalan
	WorldBuilder._spawn_box(interior_root, "BackShelfFrame", Vector3(-0.35, fy + 1.15, -half_d + 0.36), Vector3(bw * 0.62, 2.22, 0.36), wood_m, true)
	_spawn_textured_panel(interior_root, "BackShelfMerch", Vector3(-0.35, fy + 1.15, -half_d + 0.55), Vector2(bw * 0.58, 2.04), 0.0, mc["toko_etalase"])
	_spawn_bed_set(interior_root, "RukoBed2F", Vector3(-half_w + 0.92, f2_y, -0.45), false, mc["table_wood"], mc["mattress"], mc["blanket_a"], mc["pillow"])
	WorldBuilder._spawn_box(interior_root, "RukoWardrobe2F", Vector3(-half_w + 0.48, f2_y + 0.96, 1.65), Vector3(0.54, 1.92, 0.95), mc["kitchen_cab"], true)

	# Detailing Teras Depan Ruko (etalase kaca + gas LPG 3kg + galon air + karung beras/pupuk + kardus mie)
	var porch_root: Node3D = Node3D.new()
	porch_root.name = "RukoPorchDetails"
	r.add_child(porch_root)
	var sign_up: String = sign_text.to_upper()
	# Etalase depan kiri kaca + pajangan barang Gemini
	var et_x: float = -half_w + 1.38
	var et_z: float = half_d + 0.54
	WorldBuilder._spawn_box(porch_root, "FrontEtalaseBase", Vector3(et_x, fy + 0.28, et_z), Vector3(1.68, 0.56, 0.58), wood_m, true)
	WorldBuilder._spawn_box(porch_root, "FrontEtalaseGlass", Vector3(et_x, fy + 0.86, et_z), Vector3(1.64, 0.62, 0.54), glass_m, false)
	WorldBuilder._spawn_box(porch_root, "FrontEtalaseCap", Vector3(et_x, fy + 1.19, et_z), Vector3(1.70, 0.06, 0.60), wood_m, false)
	_spawn_textured_panel(porch_root, "FrontEtalaseMerch", Vector3(et_x, fy + 0.86, et_z + 0.25), Vector2(1.56, 0.56), 0.0, mc["toko_etalase"])
	if sign_up.contains("TANI") or sign_up.contains("PUPUK") or sign_up.contains("SEMBAKO"):
		# Palet kayu & tumpukan karung pupuk / beras di kanan teras
		var sx: float = half_w - 1.18
		var sz: float = half_d + 0.58
		WorldBuilder._spawn_box(porch_root, "SackPallet", Vector3(sx, fy + 0.06, sz), Vector3(1.48, 0.12, 0.86), wood_m, true)
		for si: int in range(3):
			WorldBuilder._spawn_box(porch_root, "SackRowA_%d" % si, Vector3(sx - 0.36 + float(si) * 0.36, fy + 0.24, sz), Vector3(0.32, 0.24, 0.64), mc["burlap_sack"], false)
		for si2: int in range(2):
			WorldBuilder._spawn_box(porch_root, "SackRowB_%d" % si2, Vector3(sx - 0.18 + float(si2) * 0.36, fy + 0.46, sz), Vector3(0.32, 0.22, 0.62), mc["burlap_sack"], false)
	else:
		# Tabung gas LPG 3kg (gas melon hijau) & galon air biru di kanan teras
		var gx: float = half_w - 0.68
		var gz: float = half_d + 0.56
		for gi: int in range(2):
			_spawn_lpg_cylinder(porch_root, "LPG_%d" % gi, Vector3(gx - float(gi) * 0.36, fy, gz), mc["lpg_green"], mc["wood_beam"])
		for wi_g: int in range(2):
			_spawn_water_gallon(porch_root, "Galon_%d" % wi_g, Vector3(gx - 0.78 - float(wi_g) * 0.34, fy, gz + 0.04), mc["galon_blue"], mc["awning_blue"])
	# Tumpukan kardus mie instan di samping etalase
	WorldBuilder._spawn_box(porch_root, "CardboardCrate1", Vector3(et_x + 1.15, fy + 0.19, et_z + 0.06), Vector3(0.46, 0.38, 0.36), mc["cardboard_box"], true)
	WorldBuilder._spawn_box(porch_root, "CardboardCrate2", Vector3(et_x + 1.17, fy + 0.54, et_z + 0.04), Vector3(0.44, 0.34, 0.34), mc["cardboard_box"], false)
	_apply_house_cull(porch_root, 42.0, true)

	_apply_house_cull(interior_root, 28.0, true)
	for r_ch: Node in r.get_children():
		if r_ch == interior_root:
			continue
		_apply_house_cull(r_ch, 62.0, true)
	return r


static func build_roadside_warung(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	sign_text: String,
	awning_idx: int,
	w: float,
	d: float
) -> Node3D:
	# Warung Makan / Warung Kopi / Bengkel terbuka khas pinggir jalan desa Indonesia
	var w_node: Node3D = Node3D.new()
	w_node.name = node_name
	w_node.position = pos
	w_node.rotation_degrees.y = yaw_deg
	parent.add_child(w_node)

	var mc: Dictionary = _get_cached_mats()
	var bw: float = clampf(w, 5.4, 7.6)
	var bd: float = clampf(d, 4.4, 5.6)
	var half_w: float = bw * 0.5
	var half_d: float = bd * 0.5
	var fy: float = 0.22
	var awnings: Array[String] = ["awning_green", "awning_yellow", "awning_red", "awning_blue"]
	var awn_m: Material = mc[awnings[abs(awning_idx) % awnings.size()]]

	WorldBuilder._spawn_box(w_node, "Floor", Vector3(0.0, fy * 0.5, 0.0), Vector3(bw, fy, bd), mc["concrete"], true)
	WorldBuilder._spawn_box(w_node, "BackWall", Vector3(0.0, fy + 1.55, -half_d + 0.10), Vector3(bw, 3.10, 0.20), mc["wood_aged"], true)
	WorldBuilder._spawn_box(w_node, "LeftWall", Vector3(-half_w + 0.10, fy + 1.40, -0.35), Vector3(0.20, 2.80, bd - 0.70), mc["wood_aged"], true)
	WorldBuilder._spawn_box(w_node, "RightWall", Vector3(half_w - 0.10, fy + 1.40, -0.35), Vector3(0.20, 2.80, bd - 0.70), mc["wood_aged"], true)
	for px: float in [-half_w + 0.15, 0.0, half_w - 0.15]:
		WorldBuilder._spawn_box(w_node, "Post_%d" % int(px * 10), Vector3(px, fy + 1.38, half_d - 0.15), Vector3(0.16, 2.76, 0.16), mc["wood_beam"], true)
	var roof: MeshInstance3D = WorldBuilder._spawn_box(w_node, "Roof", Vector3(0.0, fy + 3.05, 0.25), Vector3(bw + 0.85, 0.14, bd + 1.25), mc["roof_tin"], false)
	roof.rotation_degrees.x = 12.0
	# Spanduk / Papan Nama Warung bertekstur Gemini
	var warung_sign_mat: Material = _pick_shop_sign_mat(mc, sign_text)
	var wb_w: float = minf(bw * 0.76, 4.4)
	var wb_h: float = 1.08
	WorldBuilder._spawn_box(w_node, "Banner", Vector3(0.0, fy + 2.92, half_d + 0.38), Vector3(wb_w + 0.10, wb_h + 0.10, 0.08), mc["wood_beam"], false)
	if warung_sign_mat != null:
		_spawn_textured_panel(w_node, "WarungSignFace", Vector3(0.0, fy + 2.92, half_d + 0.43), Vector2(wb_w, wb_h), 0.0, warung_sign_mat)
	else:
		var lbl: Label3D = Label3D.new()
		lbl.name = "WarungSignLabel"
		lbl.text = sign_text
		lbl.font_size = 34
		lbl.pixel_size = 0.0080
		lbl.modulate = Color(0.98, 0.96, 0.90)
		lbl.outline_size = 7
		lbl.position = Vector3(0.0, fy + 2.92, half_d + 0.44)
		w_node.add_child(lbl)
	# Meja saji + bangku panjang pelanggan (berkaki agar tidak melayang!)
	WorldBuilder._spawn_box(w_node, "Counter", Vector3(0.0, fy + 0.46, -0.65), Vector3(bw * 0.68, 0.92, 0.76), mc["wood_teak"], true)
	WorldBuilder._spawn_box(w_node, "Bench", Vector3(0.0, fy + 0.44, 0.95), Vector3(bw * 0.56, 0.06, 0.38), mc["table_wood"], true)
	for blx: float in [-bw * 0.24, bw * 0.24]:
		WorldBuilder._spawn_box(w_node, "BenchLeg_%d" % int(blx * 10), Vector3(blx, fy + 0.22, 0.95), Vector3(0.08, 0.44, 0.32), mc["wood_beam"], false)

	# Detailing spesifik berdasarkan jenis warung (Bengkel vs Warung Kopi/Makan) dengan tekstur Gemini
	var w_up: String = sign_text.to_upper()
	if w_up.contains("BENGKEL") or w_up.contains("BAN"):
		# Dinding rak perkakas & botol oli (tekstur Gemini bengkel_tools_rack.png)
		_spawn_textured_panel(w_node, "BengkelToolWall", Vector3(0.0, fy + 1.52, -half_d + 0.24), Vector2(bw * 0.78, 2.02), 0.0, mc["bengkel_rack"])
		# Tumpukan 3 ban motor 3D di sisi kiri lantai bengkel
		for ti: int in range(3):
			_spawn_tire_mesh(w_node, "TireStack_%d" % ti, Vector3(-half_w + 0.92, fy + 0.11 + float(ti) * 0.18, 0.92), mc["rubber_tire"])
		# Drum oli merah 3D di sisi kanan bengkel
		_spawn_oil_drum(w_node, "BengkelOilDrum", Vector3(half_w - 0.88, fy, 0.78), mc["oil_drum_red"])
		# Botol oli kecil berjejer di meja kerja
		for oi: int in range(4):
			var o_mat: Material = mc["oil_drum_red"] if (oi % 2 == 0) else mc["awning_yellow"]
			WorldBuilder._spawn_box(w_node, "OilBottle_%d" % oi, Vector3(-1.2 + float(oi) * 0.26, fy + 1.04, -0.62), Vector3(0.10, 0.22, 0.07), o_mat, false)
	else:
		# Papan menu Warung Kopi (tekstur Gemini) + rak sachet jajanan di dinding belakang
		_spawn_textured_panel(w_node, "WarungMenuBoard", Vector3(-1.28, fy + 1.88, -half_d + 0.24), Vector2(1.52, 1.14), 0.0, mc["warung_menu"])
		_spawn_textured_panel(w_node, "WarungSnackRack", Vector3(1.18, fy + 1.65, -half_d + 0.24), Vector2(2.20, 1.48), 0.0, mc["toko_etalase"])
		# Etalase kaca gorengan, termos merah & toples kerupuk di atas meja saji
		WorldBuilder._spawn_box(w_node, "GorenganCaseBase", Vector3(-0.95, fy + 0.96, -0.60), Vector3(0.92, 0.06, 0.48), mc["wood_beam"], false)
		WorldBuilder._spawn_box(w_node, "GorenganCaseGlass", Vector3(-0.95, fy + 1.24, -0.60), Vector3(0.88, 0.50, 0.44), mc["glass"], false)
		_spawn_cylinder_prop(w_node, "TermosKopi", Vector3(0.65, fy + 0.92, -0.58), 0.09, 0.36, mc["thermos_red"])
		_spawn_cylinder_prop(w_node, "ToplesKerupuk", Vector3(1.08, fy + 0.92, -0.58), 0.13, 0.30, mc["glass"])
		_spawn_cylinder_prop(w_node, "ToplesLid", Vector3(1.08, fy + 1.22, -0.58), 0.135, 0.04, mc["awning_red"])
		# Galon air minum di pojok kanan warung
		_spawn_water_gallon(w_node, "WarungGalon", Vector3(half_w - 0.62, fy, -0.45), mc["galon_blue"], mc["awning_blue"])

	_apply_house_cull(w_node, 56.0, true)
	return w_node


static func _pick_shop_sign_mat(mc: Dictionary, sign_text: String) -> Material:
	var up: String = sign_text.to_upper()
	if up.contains("KELONTONG"):
		return mc.get("sign_toko_kelontong", null) as Material
	if up.contains("TANI") or up.contains("PUPUK"):
		return mc.get("sign_kios_tani", null) as Material
	if up.contains("SEMBAKO"):
		return mc.get("sign_toko_sembako", null) as Material
	if up.contains("KONTER"):
		return mc.get("sign_warung_konter", null) as Material
	if up.contains("BENGKEL") or up.contains("BAN"):
		return mc.get("sign_bengkel_ban", null) as Material
	if up.contains("KOPI") or up.contains("MIE"):
		return mc.get("sign_warung_kopi", null) as Material
	return null


static func _spawn_textured_panel(parent: Node3D, node_name: String, pos: Vector3, sz: Vector2, yaw_deg: float, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var qm: QuadMesh = QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees.y = yaw_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _spawn_cylinder_prop(parent: Node3D, node_name: String, base_pos: Vector3, rad: float, h: float, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = 12
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = base_pos + Vector3(0.0, h * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _spawn_lpg_cylinder(parent: Node3D, prefix: String, base_pos: Vector3, body_mat: Material, collar_mat: Material) -> void:
	_spawn_cylinder_prop(parent, prefix + "_Body", base_pos, 0.145, 0.34, body_mat)
	_spawn_cylinder_prop(parent, prefix + "_Collar", base_pos + Vector3(0.0, 0.34, 0.0), 0.085, 0.09, collar_mat)


static func _spawn_water_gallon(parent: Node3D, prefix: String, base_pos: Vector3, body_mat: Material, cap_mat: Material) -> void:
	_spawn_cylinder_prop(parent, prefix + "_Body", base_pos, 0.135, 0.38, body_mat)
	_spawn_cylinder_prop(parent, prefix + "_Neck", base_pos + Vector3(0.0, 0.38, 0.0), 0.045, 0.09, cap_mat)


static func _spawn_oil_drum(parent: Node3D, prefix: String, base_pos: Vector3, drum_mat: Material) -> void:
	_spawn_cylinder_prop(parent, prefix + "_Body", base_pos, 0.29, 0.88, drum_mat)


static func _spawn_tire_mesh(parent: Node3D, node_name: String, pos: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.20
	tm.outer_radius = 0.34
	tm.rings = 12
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_bed_set(
	parent: Node3D, prefix: String, floor_pos: Vector3, rotated_x: bool,
	frame_mat: Material, mattress_mat: Material, blanket_mat: Material, pillow_mat: Material
) -> void:
	var sz_f: Vector3 = Vector3(1.88, 0.42, 1.14) if rotated_x else Vector3(1.14, 0.42, 1.88)
	var sz_m: Vector3 = Vector3(1.78, 0.14, 1.06) if rotated_x else Vector3(1.06, 0.14, 1.78)
	WorldBuilder._spawn_box(parent, "%sFrame" % prefix, floor_pos + Vector3(0.0, 0.21, 0.0), sz_f, frame_mat, true)
	WorldBuilder._spawn_box(parent, "%sMattress" % prefix, floor_pos + Vector3(0.0, 0.47, 0.0), sz_m, mattress_mat, false)
	if not rotated_x:
		WorldBuilder._spawn_box(parent, "%sHead" % prefix, floor_pos + Vector3(0.0, 0.62, 0.90), Vector3(1.18, 0.82, 0.08), frame_mat, false)
		WorldBuilder._spawn_box(parent, "%sFoot" % prefix, floor_pos + Vector3(0.0, 0.34, -0.92), Vector3(1.16, 0.32, 0.07), frame_mat, false)
		WorldBuilder._spawn_box(parent, "%sBlanket" % prefix, floor_pos + Vector3(0.0, 0.545, -0.22), Vector3(1.08, 0.055, 1.18), blanket_mat, false)
		WorldBuilder._spawn_box(parent, "%sPillowL" % prefix, floor_pos + Vector3(-0.24, 0.585, 0.60), Vector3(0.42, 0.11, 0.32), pillow_mat, false)
		WorldBuilder._spawn_box(parent, "%sPillowR" % prefix, floor_pos + Vector3(0.24, 0.585, 0.60), Vector3(0.42, 0.11, 0.32), pillow_mat, false)
		# Meja nakas kecil di samping tempat tidur
		WorldBuilder._spawn_box(parent, "%sNakas" % prefix, floor_pos + Vector3(0.82, 0.26, 0.68), Vector3(0.42, 0.52, 0.42), frame_mat, false)


static func _spawn_kitchen_counter(
	parent: Node3D, prefix: String, floor_pos: Vector3, width_x: float,
	cab_mat: Material, tile_mat: Material, shelf_mat: Material, along_z: bool = false, length_z: float = 0.62
) -> void:
	var mc: Dictionary = _get_cached_mats()
	var sx: float = 0.62 if along_z else width_x
	var sz: float = length_z if along_z else 0.62
	WorldBuilder._spawn_box(parent, "%sCab" % prefix, floor_pos + Vector3(0.0, 0.40, 0.0), Vector3(sx, 0.80, sz), cab_mat, true)
	WorldBuilder._spawn_box(parent, "%sTop" % prefix, floor_pos + Vector3(0.0, 0.83, 0.0), Vector3(sx + 0.06, 0.07, sz + 0.06), tile_mat, true)
	if not along_z:
		WorldBuilder._spawn_box(parent, "%sShelf" % prefix, floor_pos + Vector3(0.0, 1.62, -0.20), Vector3(width_x * 0.82, 0.06, 0.24), shelf_mat, false)
		# Kompor 2 tungku + panci + termos air panas di atas meja dapur
		WorldBuilder._spawn_box(parent, "%sStove" % prefix, floor_pos + Vector3(-0.38, 0.91, 0.0), Vector3(0.62, 0.09, 0.36), mc["stove_metal"], false)
		_spawn_cylinder_prop(parent, "%sPot" % prefix, floor_pos + Vector3(-0.52, 0.955, 0.0), 0.11, 0.15, mc["stove_metal"])
		_spawn_cylinder_prop(parent, "%sTermos" % prefix, floor_pos + Vector3(0.54, 0.865, -0.06), 0.075, 0.32, mc["thermos_red"])
		_spawn_cylinder_prop(parent, "%sJar" % prefix, floor_pos + Vector3(0.24, 1.65, -0.18), 0.075, 0.18, mc["glass"])


static func _spawn_house_interior_and_porch_details(
	h: Node3D, interior_root: Node3D, v: int, bw: float, bd: float, fy: float, hw: float,
	porch_d: float, main_door_x: float, mc: Dictionary
) -> void:
	var half_w: float = bw * 0.5
	var half_d: float = bd * 0.5
	# 1. Hiasan dinding ruang tamu berbingkai rapi (posisi per varian agar NOL menimpa pintu/jendela/sekat!)
	var wd_pos: Vector3 = Vector3(half_w - 0.145, fy + 1.72, 1.05)
	var wd_yaw: float = -90.0
	var wd_sz: Vector2 = Vector2(1.14, 0.64)
	var buf_pos: Vector3 = Vector3(half_w - 0.42, fy + 0.44, -0.65)
	var buf_rot_90: bool = false
	match v:
		0:
			# Dinding kanan area makan belakang (bebas jendela cz=0.25 & sekat PartRSouth z=-bd*0.12)
			wd_pos = Vector3(half_w - 0.145, fy + 1.72, -half_d + 1.25)
			wd_yaw = -90.0
			# Bufet menempel sisi selatan sekat PartRSouth menghadap ruang makan
			buf_pos = Vector3(half_w - 1.15, fy + 0.44, -bd * 0.12 - 0.34)
			buf_rot_90 = true
		1:
			# Dinding kiri ruang tamu depan (bebas jendela kiri cz=-0.55)
			wd_pos = Vector3(-half_w + 0.145, fy + 1.72, half_d - 1.05)
			wd_yaw = 90.0
			# Bufet menempel dinding sekat kamar tidur menghadap ruang tamu
			buf_pos = Vector3(-half_w + 0.95, fy + 0.44, -bd * 0.04 + 0.34)
			buf_rot_90 = true
		2:
			# Dinding kanan bagian depan di luar bukaan SideDoor (cz=0.20, w=1.16 -> tepi di z=0.78)
			wd_pos = Vector3(half_w - 0.145, fy + 1.72, half_d - 0.95)
			wd_yaw = -90.0
			buf_pos = Vector3(half_w - 0.42, fy + 0.44, half_d - 0.95)
			buf_rot_90 = false
		3:
			# Dinding kanan bagian belakang (bebas jendela cz=0.25 & LongTable3 di z=0.15)
			wd_pos = Vector3(half_w - 0.145, fy + 1.72, -half_d + 1.25)
			wd_yaw = -90.0
			buf_pos = Vector3(half_w - 0.42, fy + 0.44, -half_d + 1.25)
			buf_rot_90 = false
		_:
			# Tipe 4 (WallRightSolid tanpa pintu/jendela)
			wd_pos = Vector3(half_w - 0.145, fy + 1.72, 1.15)
			wd_yaw = -90.0
			buf_pos = Vector3(half_w - 0.42, fy + 0.44, -0.65)
			buf_rot_90 = false
	# Bingkai kayu presisi di belakang panel agar gambar tidak pernah overflow dari frame
	var wd_frame_off: Vector3 = Vector3(0.02, 0.0, 0.0) if wd_yaw < 0.0 else Vector3(-0.02, 0.0, 0.0)
	WorldBuilder._spawn_box(interior_root, "LivingWallDecorFrame", wd_pos + wd_frame_off, Vector3(0.035, wd_sz.y + 0.08, wd_sz.x + 0.08), mc["wood_beam"], false)
	_spawn_textured_panel(interior_root, "LivingWallDecor", wd_pos, wd_sz, wd_yaw, mc["wall_decor"])
	# 2. Lemari bufet kayu jati & teko teh
	var buf_sz: Vector3 = Vector3(1.10, 0.88, 0.44) if buf_rot_90 else Vector3(0.44, 0.88, 1.10)
	var cloth_sz: Vector3 = Vector3(0.88, 0.02, 0.38) if buf_rot_90 else Vector3(0.38, 0.02, 0.88)
	WorldBuilder._spawn_box(interior_root, "LivingBufet", buf_pos, buf_sz, mc["wood_teak"], true)
	WorldBuilder._spawn_box(interior_root, "LivingBufetCloth", Vector3(buf_pos.x, fy + 0.895, buf_pos.z), cloth_sz, mc["blanket_a"], false)
	var tea_off: Vector3 = Vector3(-0.16, 0.0, 0.0) if buf_rot_90 else Vector3(0.0, 0.0, -0.16)
	var cup_a_off: Vector3 = Vector3(0.12, 0.0, 0.04) if buf_rot_90 else Vector3(0.04, 0.0, 0.12)
	var cup_b_off: Vector3 = Vector3(0.24, 0.0, -0.05) if buf_rot_90 else Vector3(-0.05, 0.0, 0.24)
	_spawn_cylinder_prop(interior_root, "LivingTeapot", Vector3(buf_pos.x, fy + 0.905, buf_pos.z) + tea_off, 0.08, 0.16, mc["clay_pot"])
	_spawn_cylinder_prop(interior_root, "LivingCupA", Vector3(buf_pos.x, fy + 0.905, buf_pos.z) + cup_a_off, 0.04, 0.09, mc["pillow"])
	_spawn_cylinder_prop(interior_root, "LivingCupB", Vector3(buf_pos.x, fy + 0.905, buf_pos.z) + cup_b_off, 0.04, 0.09, mc["pillow"])
	# 3. Detail Teras Depan (di SISI berlawanan dari pintu utama agar NOL menghalangi pintu!)
	var side_s: float = -1.0 if main_door_x >= 0.0 else 1.0
	var bench_x: float = side_s * (half_w - 1.15)
	var bench_z: float = half_d + porch_d * 0.46
	WorldBuilder._spawn_box(h, "PorchBenchTop", Vector3(bench_x, fy + 0.42, bench_z), Vector3(1.18, 0.06, 0.38), mc["table_wood"], true)
	for blx: float in [-0.46, 0.46]:
		WorldBuilder._spawn_box(h, "PorchBenchLeg_%d" % int(blx * 100), Vector3(bench_x + blx, fy + 0.21, bench_z), Vector3(0.07, 0.42, 0.32), mc["wood_beam"], false)
	# Gentong air gerabah & pot tanaman batu kali di pojok teras
	_spawn_cylinder_prop(h, "PorchGentong", Vector3(-side_s * (half_w - 0.48), fy, half_d + 0.45), 0.22, 0.54, mc["clay_pot"])
	WorldBuilder._spawn_box(h, "PorchPot", Vector3(side_s * (half_w - 0.38), fy + 0.22, half_d + porch_d - 0.32), Vector3(0.42, 0.44, 0.42), mc["concrete"], false)


static func _build_wall_z_with_openings(
	parent: Node3D, prefix: String, z_pos: float, fy: float, hw: float, wt: float,
	x_min: float, x_max: float, openings: Array[Dictionary],
	wall_mat: Material, wood_mat: Material, glass_mat: Material
) -> void:
	var cursor: float = x_min
	var idx: int = 0
	for op: Dictionary in openings:
		var cx: float = float(op["cx"])
		var ow: float = float(op["w"])
		var sill: float = float(op["sill"])
		var oh: float = float(op["h"])
		var o_left: float = cx - ow * 0.5
		var o_right: float = cx + ow * 0.5
		if o_left - cursor > 0.05:
			var seg_w: float = o_left - cursor
			WorldBuilder._spawn_box(parent, "%s_Seg%d" % [prefix, idx], Vector3(cursor + seg_w * 0.5, fy + hw * 0.5, z_pos), Vector3(seg_w, hw, wt), wall_mat, true)
		if sill > 0.05:
			WorldBuilder._spawn_box(parent, "%s_Sill%d" % [prefix, idx], Vector3(cx, fy + sill * 0.5, z_pos), Vector3(ow + 0.02, sill, wt), wall_mat, true)
		var lintel_h: float = hw - (sill + oh)
		if lintel_h > 0.05:
			WorldBuilder._spawn_box(parent, "%s_Lintel%d" % [prefix, idx], Vector3(cx, fy + sill + oh + lintel_h * 0.5, z_pos), Vector3(ow + 0.02, lintel_h, wt), wall_mat, true)
		if bool(op.get("window", false)):
			WorldBuilder._spawn_framed_window(parent, "%s_Win%d" % [prefix, idx], Vector3(cx, fy + sill + oh * 0.5, z_pos), ow + 0.06, oh + 0.06, 0.0, wood_mat, glass_mat)
		cursor = o_right
		idx += 1
	if x_max - cursor > 0.05:
		var end_w: float = x_max - cursor
		WorldBuilder._spawn_box(parent, "%s_End" % prefix, Vector3(cursor + end_w * 0.5, fy + hw * 0.5, z_pos), Vector3(end_w, hw, wt), wall_mat, true)


static func _build_wall_x_with_openings(
	parent: Node3D, prefix: String, x_pos: float, fy: float, hw: float, wt: float,
	z_min: float, z_max: float, openings: Array[Dictionary],
	wall_mat: Material, wood_mat: Material, glass_mat: Material
) -> void:
	var cursor: float = z_min
	var idx: int = 0
	for op: Dictionary in openings:
		var cz: float = float(op["cz"])
		var ow: float = float(op["w"])
		var sill: float = float(op["sill"])
		var oh: float = float(op["h"])
		var o_left: float = cz - ow * 0.5
		var o_right: float = cz + ow * 0.5
		if o_left - cursor > 0.05:
			var seg_d: float = o_left - cursor
			WorldBuilder._spawn_box(parent, "%s_Seg%d" % [prefix, idx], Vector3(x_pos, fy + hw * 0.5, cursor + seg_d * 0.5), Vector3(wt, hw, seg_d), wall_mat, true)
		if sill > 0.05:
			WorldBuilder._spawn_box(parent, "%s_Sill%d" % [prefix, idx], Vector3(x_pos, fy + sill * 0.5, cz), Vector3(wt, sill, ow + 0.02), wall_mat, true)
		var lintel_h: float = hw - (sill + oh)
		if lintel_h > 0.05:
			WorldBuilder._spawn_box(parent, "%s_Lintel%d" % [prefix, idx], Vector3(x_pos, fy + sill + oh + lintel_h * 0.5, cz), Vector3(wt, lintel_h, ow + 0.02), wall_mat, true)
		if bool(op.get("window", false)):
			WorldBuilder._spawn_framed_window(parent, "%s_Win%d" % [prefix, idx], Vector3(x_pos, fy + sill + oh * 0.5, cz), ow + 0.06, oh + 0.06, PI * 0.5, wood_mat, glass_mat)
		cursor = o_right
		idx += 1
	if z_max - cursor > 0.05:
		var end_d: float = z_max - cursor
		WorldBuilder._spawn_box(parent, "%s_End" % prefix, Vector3(x_pos, fy + hw * 0.5, cursor + end_d * 0.5), Vector3(wt, hw, end_d), wall_mat, true)


static func _spawn_four_leg_table(
	parent: Node3D, prefix: String, floor_pos: Vector3,
	w: float, h: float, d: float, mat: Material
) -> void:
	WorldBuilder._spawn_box(parent, "%sTop" % prefix, floor_pos + Vector3(0.0, h - 0.035, 0.0), Vector3(w, 0.07, d), mat, true)
	WorldBuilder._spawn_box(parent, "%sApron" % prefix, floor_pos + Vector3(0.0, h - 0.11, 0.0), Vector3(w - 0.10, 0.09, d - 0.10), mat, false)
	var lx_off: float = w * 0.5 - 0.08
	var lz_off: float = d * 0.5 - 0.08
	for sx: float in [-lx_off, lx_off]:
		for sz: float in [-lz_off, lz_off]:
			WorldBuilder._spawn_box(parent, "%sLeg_%d_%d" % [prefix, int(sx * 100), int(sz * 100)], floor_pos + Vector3(sx, (h - 0.07) * 0.5, sz), Vector3(0.06, h - 0.07, 0.06), mat, false)


static func _spawn_lightweight_pendant(
	parent: Node3D, node_name: String, pos: Vector3, ceiling_y: float,
	shade_mat: Material, bulb_mat: Material
) -> void:
	var cord_h: float = maxf(0.18, ceiling_y - pos.y)
	WorldBuilder._spawn_box(parent, "%sCord" % node_name, Vector3(pos.x, pos.y + cord_h * 0.5, pos.z), Vector3(0.025, cord_h, 0.025), shade_mat, false)
	WorldBuilder._spawn_box(parent, "%sShade" % node_name, pos + Vector3(0.0, 0.04, 0.0), Vector3(0.32, 0.08, 0.32), shade_mat, false)
	WorldBuilder._spawn_box(parent, "%sBulb" % node_name, pos - Vector3(0.0, 0.04, 0.0), Vector3(0.10, 0.11, 0.10), bulb_mat, false)


static func _apply_house_cull(node: Node, max_dist: float, disable_shadows: bool) -> void:
	if node is GeometryInstance3D:
		var gi: GeometryInstance3D = node as GeometryInstance3D
		if disable_shadows:
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = max_dist
		gi.visibility_range_end_margin = minf(4.0, max_dist * 0.15)
	for child: Node in node.get_children():
		_apply_house_cull(child, max_dist, disable_shadows)
