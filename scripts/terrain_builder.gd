class_name TerrainBuilder
extends RefCounted

# Procedural terrain generator with anti-tiling multi-layer splat shader:
# - Forest floor (pine needles + damp loam) + muddy dirt trail + steep-slope mossy volcanic rock
# - Supports Chapter 2 P.T. looping trail variants & 3 destination biomes:
#   0 = LOOP_FOREST (Hutan Larangan P.T. + Perempatan Tanpa Tanda)
#   1 = JURANG_AKAR (Jurang Akar Keramat)
#   2 = RAWA_KABUT (Rawa Lembah Kabut)
#   3 = RIMBA_PEMBALAK (Rimba Pembalak Gundul)
# Single MeshInstance3D + single ConcavePolygonShape3D (1 draw call, GLES3 mobile-friendly).

static var ch2_variant: int = 0
static var ch2_biome: int = 0
static var is_ch3_village: bool = false
static var active_chapter: int = 1
static var ch1_sub_zone_id: int = 0
static var ch3_sub_zone_id: int = 0
static var ch4_sub_zone_id: int = 0
static var ch5_sub_zone_id: int = 0
static var ch6_sub_zone_id: int = 0
static var ch7_sub_zone_id: int = 0

static var _noise_hills: FastNoiseLite
static var _noise_micro: FastNoiseLite
static var _noise_moss: FastNoiseLite
static var _noise_damp: FastNoiseLite


static func clear_cache() -> void:
	_noise_hills = null
	_noise_micro = null
	_noise_moss = null
	_noise_damp = null


static func _ensure_noise() -> void:
	if _noise_hills != null:
		return
	_noise_hills = FastNoiseLite.new()
	_noise_hills.seed = 4107
	_noise_hills.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_hills.frequency = 0.024
	_noise_hills.fractal_octaves = 3

	_noise_micro = FastNoiseLite.new()
	_noise_micro.seed = 6151
	_noise_micro.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_micro.frequency = 0.11
	_noise_micro.fractal_octaves = 2

	_noise_moss = FastNoiseLite.new()
	_noise_moss.seed = 8821
	_noise_moss.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_moss.frequency = 0.095
	_noise_moss.fractal_octaves = 3

	_noise_damp = FastNoiseLite.new()
	_noise_damp.seed = 2319
	_noise_damp.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise_damp.frequency = 0.055
	_noise_damp.fractal_octaves = 2


static func smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func mix_f(a: float, b: float, t: float) -> float:
	return a + (b - a) * clampf(t, 0.0, 1.0)


static func _dist_seg_2d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)


static func ch2_trail_x(z: float) -> float:
	# Jalur setapak berliku panjang (~170-190m); variasi kelok-kelok berubah tiap loop P.T.
	var mask_south: float = smoothstep(-104.0, -82.0, z)
	var north_start: float = 42.0 if ch2_biome == 0 else 48.0
	var north_end: float = 57.0 if ch2_biome == 0 else 78.0
	var mask_north: float = 1.0 - smoothstep(north_start, north_end, z)
	var env_mask: float = mask_south * mask_north

	var v: int = abs(ch2_variant) % 6
	var flip: float = -1.0 if (v % 2 == 1) else 1.0
	var phase_a: float = float(v) * 1.15
	var phase_b: float = 0.8 + float(v) * 0.72
	var freq_a: float = 0.046 + float(v % 3) * 0.006
	var amp_a: float = 16.5 if ch2_biome != 2 else 9.5
	var amp_b: float = 10.0 if ch2_biome != 2 else 6.0
	var curve: float = (
		sin(z * freq_a + phase_a) * amp_a
		+ cos(z * 0.024 + phase_b) * amp_b
		+ sin(z * 0.092 - phase_a * 0.5) * 3.8
	) * flip
	return curve * env_mask


static func ch2_trail_perp_dist(x: float, z: float) -> float:
	var tx: float = ch2_trail_x(z)
	var dtx_dz: float = ch2_trail_x(z + 0.5) - ch2_trail_x(z - 0.5)
	return absf(x - tx) / sqrt(1.0 + dtx_dz * dtx_dz)


static func ch2_fork_trail_dist(x: float, z: float) -> float:
	# Perempatan tanpa tanda di ujung Hutan Larangan P.T. (z = 56..92):
	# Saat pemain menghadap +Z (Utara):
	# - Kiri (+X) -> menuju Rimba Pembalak
	# - Lurus (+Z) -> menuju Rawa Lembah Kabut
	# - Kanan (-X) -> menuju Jurang Akar Keramat
	if ch2_biome != 0 or z < 52.0 or z > 98.0:
		return 999.0
	var p: Vector2 = Vector2(x, z)
	var origin: Vector2 = Vector2(0.0, 58.0)
	var d_straight: float = _dist_seg_2d(p, origin, Vector2(0.0, 92.0))
	var d_left_1: float = _dist_seg_2d(p, origin, Vector2(14.0, 69.0))
	var d_left_2: float = _dist_seg_2d(p, Vector2(14.0, 69.0), Vector2(34.0, 80.0))
	var d_right_1: float = _dist_seg_2d(p, origin, Vector2(-14.0, 69.0))
	var d_right_2: float = _dist_seg_2d(p, Vector2(-14.0, 69.0), Vector2(-34.0, 80.0))
	return minf(d_straight, minf(minf(d_left_1, d_left_2), minf(d_right_1, d_right_2)))


static func ch2b_trail_x(z: float) -> float:
	# Jalur hutan berliku S-curve menuju jembatan gantung lurus di x=0 (z in [-20..20])
	if absf(z) <= 20.0:
		return 0.0
	if z > 20.0:
		var mask_bridge: float = smoothstep(20.0, 32.0, z)
		var mask_cave: float = 1.0 - smoothstep(82.0, 94.0, z)
		return (sin((z - 22.0) * 0.085) * 16.5 + cos((z - 22.0) * 0.042) * 7.5) * mask_bridge * mask_cave
	var mask_bridge_n: float = smoothstep(20.0, 32.0, -z)
	var mask_gate: float = 1.0 - smoothstep(66.0, 78.0, -z)
	return (sin((-z - 22.0) * 0.095) * 15.0 - cos((-z - 22.0) * 0.048) * 6.5) * mask_bridge_n * mask_gate


static func ch2b_trail_perp_dist(x: float, z: float) -> float:
	var tx: float = ch2b_trail_x(z)
	var dtx_dz: float = ch2b_trail_x(z + 0.5) - ch2b_trail_x(z - 0.5)
	return absf(x - tx) / sqrt(1.0 + dtx_dz * dtx_dz)


static func _dist_seg_sq_2d(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var abx: float = bx - ax
	var abz: float = bz - az
	var len_sq: float = abx * abx + abz * abz
	var t: float = clampf(((px - ax) * abx + (pz - az) * abz) / len_sq, 0.0, 1.0)
	var dx: float = px - (ax + abx * t)
	var dz: float = pz - (az + abz * t)
	return dx * dx + dz * dz


static func ch3_sub_trail_dist(x: float, z: float) -> float:
	# Jalur setapak utama sub-zona Dukuh Sela (3A Ladang, 3B Sendang, 3C Pos Lereng) dari z=+64 ke z=-38
	var cz: float = clampf(z, -38.0, 64.0)
	var cx: float = 0.0
	if ch3_sub_zone_id == 1:
		cx = sin(cz * 0.05) * 3.0 * smoothstep(-20.0, 10.0, cz) * (1.0 - smoothstep(48.0, 60.0, cz))
	elif ch3_sub_zone_id == 2:
		cx = sin(cz * 0.045) * 2.4 * smoothstep(-22.0, 10.0, cz) * (1.0 - smoothstep(48.0, 60.0, cz))
	else:
		cx = sin(cz * 0.035) * 1.8 * smoothstep(-20.0, 12.0, cz) * (1.0 - smoothstep(48.0, 60.0, cz))
	return Vector2(x - cx, z - cz).length()


static func ch3_road_dist(x: float, z: float) -> float:
	# Jaringan jalan tanah bercabang & gang sempit Desa Kosong Dukuh Sela (~180x180m) - versi skalar cepat (1x sqrt)
	var cz: float = clampf(z, -76.0, 74.0)
	var d2: float = x * x + (z - cz) * (z - cz)
	if d2 < 2.25:
		return sqrt(d2)
	if x < 8.0:
		if z > 6.0 and z < 36.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 0.0, 24.0, -48.0, 18.0))
		if x < -32.0 and z > -54.0 and z < 30.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, -48.0, 18.0, -52.0, -16.0))
			d2 = minf(d2, _dist_seg_sq_2d(x, z, -52.0, -16.0, -38.0, -42.0))
		if z < 2.0 and z > -46.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, -46.0, -12.0, -18.0, -30.0))
			d2 = minf(d2, _dist_seg_sq_2d(x, z, -18.0, -30.0, 0.0, -34.0))
		if z > 30.0 and z < 54.0 and x > -34.0:
			var cx_sw: float = clampf(x, -22.0, 0.0)
			var dz_sw: float = z - 42.0
			d2 = minf(d2, (x - cx_sw) * (x - cx_sw) + dz_sw * dz_sw)
	if x > -8.0:
		if z > -2.0 and z < 28.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 0.0, 16.0, 48.0, 10.0))
		if x > 32.0 and z > -60.0 and z < 24.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 48.0, 10.0, 50.0, -24.0))
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 50.0, -24.0, 42.0, -48.0))
		if z < -8.0 and z > -46.0:
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 0.0, -34.0, 20.0, -30.0))
			d2 = minf(d2, _dist_seg_sq_2d(x, z, 20.0, -30.0, 48.0, -22.0))
		if z > 26.0 and z < 50.0 and x < 34.0:
			var cx_se: float = clampf(x, 0.0, 22.0)
			var dz_se: float = z - 38.0
			d2 = minf(d2, (x - cx_se) * (x - cx_se) + dz_se * dz_se)
	return sqrt(d2)


static var kalirejo_building_pads: Array[Vector4] = []


static func is_in_kalirejo_building_or_path(x: float, z: float, margin: float = 0.45) -> bool:
	# Jalan raya aspal utama
	if z >= 18.2 and z <= 29.8:
		return true
	# Gedung Kantor Dinas, halaman depan paving, & parkiran utara
	if absf(x) <= 23.8 and z >= -48.0 and z <= 20.5:
		return true
	# Zebra cross, Halte bus & pelataran Warung Kalirejo
	if x >= -8.0 and x <= 6.8 and z >= 28.0 and z <= 45.2:
		return true
	# Jalan setapak tanah berkelok Gang Kampung Kalirejo (melebar mulus di mulut jalan sawah penghubung z=134..141.5)
	if z >= 29.0 and z <= 141.5:
		var gang_clear_w: float = lerpf(1.85, 2.25, smoothstep(134.0, 140.5, z))
		if absf(x - kalirejo_gang_x(z)) < gang_clear_w:
			return true
	# Cekungan air sawah (padi sudah punya MultiMesh sendiri; pematang tetap ditumbuhi rumput bahu!)
	if z >= 141.2 and z <= 192.5 and absf(x) <= 70.0:
		return true
	# Tapak seluruh Ruko, Warung, Pos Kamling, Gapura, Sumur, & 24 Rumah Warga
	for p: Vector4 in kalirejo_building_pads:
		if absf(x - p.x) <= p.z + margin and absf(z - p.y) <= p.w + margin:
			return true
	return false


static func kalirejo_gang_x(z: float) -> float:
	var fade: float = smoothstep(36.0, 48.0, z)
	return 10.5 + (sin((z - 40.0) * 0.062) * 4.2 + cos((z - 40.0) * 0.031) * 2.0) * fade


static func ch1_shortcut_z(x: float) -> float:
	var t: float = clampf((-x - 3.0) / 43.0, 0.0, 1.0)
	return lerpf(-44.0, -54.0, t) + sin((-x - 3.0) * 0.14) * 2.4


static func ch1_mountain_trail_x(z: float) -> float:
	return sin(z * 0.048) * 9.5 + cos(z * 0.023 + 0.6) * 4.2


static func ch1_mountain_trail_profile_y(z: float) -> float:
	# Profil elevasi jalur hutan gunung Pos Sektor IV (utara z=-90) <-> Desa Kalirejo (selatan z=+90):
	# Turun gunung (+11.5m -> +1.4m), lembah kali (z=-8, cekungan sungai +0.05m), naik punggung bukit (+9.0m), turun landai ke sawah (+3.0m)
	var base_y: float = 0.0
	if z < -72.0:
		base_y = 11.5
	elif z < -20.0:
		var t_down: float = smoothstep(-72.0, -20.0, z)
		base_y = lerpf(11.5, 1.4, t_down)
	elif z < 8.0:
		base_y = 1.4
	elif z < 52.0:
		var t_up: float = smoothstep(8.0, 52.0, z)
		base_y = lerpf(1.4, 9.0, t_up)
	else:
		var t_end: float = smoothstep(52.0, 88.0, z)
		base_y = lerpf(9.0, 3.0, t_end)
	# Cekungan alur sungai pegunungan di sekitar z = -8.0 (dilewati jembatan kayu)
	var stream_dip: float = (1.0 - smoothstep(3.2, 7.6, absf(z + 8.0))) * 1.42
	return base_y - stream_dip


static func height_at(x: float, z: float, is_ch2: bool) -> float:
	_ensure_noise()
	if is_ch2:
		var trail_dist: float = ch2_trail_perp_dist(x, z)
		if ch2_biome == 0:
			trail_dist = minf(trail_dist, ch2_fork_trail_dist(x, z))

		var has_cave: bool = (ch2_biome != 0)
		var cave_flat: float = (smoothstep(64.0, 80.0, z) * (1.0 - smoothstep(20.5, 27.5, absf(x)))) if has_cave else 0.0
		var spawn_flat: float = 1.0 - smoothstep(4.0, 11.0, Vector2(x, z + 109.0).length())
		var off_path: float = smoothstep(1.6, 5.2, trail_dist)
		var path_factor: float = mix_f(0.28, 1.0, off_path)
		var micro: float = _noise_micro.get_noise_2d(x, z) * 0.48 * off_path
		var hills: float = (_noise_hills.get_noise_2d(x * 0.95, z * 0.95) * 4.6 + micro) * path_factor
		hills *= (1.0 - spawn_flat * 0.88) * (1.0 - cave_flat * 0.96)

		var biome_offset: float = 0.0
		if ch2_biome == 1:
			# Jurang Akar Keramat: tebing jurang curam mengapit kedua sisi jalur
			var ravine_wall: float = smoothstep(22.0, 58.0, trail_dist) * 15.0
			biome_offset += ravine_wall * (1.0 - cave_flat * 0.95) * (1.0 - spawn_flat * 0.9)
		elif ch2_biome == 2:
			# Rawa Lembah Kabut: cekungan lembah rawa datar & tergenang air di z = -55..62
			var swamp_mask: float = smoothstep(-64.0, -44.0, z) * (1.0 - smoothstep(54.0, 68.0, z)) * (1.0 - smoothstep(26.0, 46.0, absf(x)))
			hills *= mix_f(1.0, 0.18, swamp_mask)
			var mud_dip: float = mix_f(-0.18, -0.78, smoothstep(1.8, 5.0, trail_dist))
			biome_offset += swamp_mask * mud_dip
		elif ch2_biome == 3:
			# Rimba Pembalak: lahan tebangan agak landai + dataran camp pembalak kosong di z = -22..18
			var clear_mask: float = smoothstep(-52.0, -34.0, z) * (1.0 - smoothstep(46.0, 62.0, z)) * (1.0 - smoothstep(24.0, 42.0, absf(x)))
			hills *= mix_f(1.0, 0.48, clear_mask)
			var camp_pad: float = 1.0 - smoothstep(5.5, 13.0, Vector2(x - (ch2_trail_x(-6.0) + 9.5), z + 6.0).length())
			hills *= (1.0 - camp_pad * 0.85)

		var side_cliff: float = smoothstep(72.0, 122.0, absf(x)) * 14.5
		var back_cliff: float = smoothstep(-115.0, -128.0, z) * 11.0
		var front_mountain: float = 0.0
		if has_cave:
			front_mountain = smoothstep(82.0, 126.0, z) * smoothstep(20.5, 36.0, absf(x)) * 15.0
		else:
			front_mountain = smoothstep(94.0, 124.0, z) * 13.0
		var far_north_cliff: float = smoothstep(124.0, 132.0, z) * 12.0
		var border_h: float = maxf(maxf(side_cliff, back_cliff), maxf(front_mountain, far_north_cliff))
		return hills + biome_offset + border_h * (1.0 - cave_flat * 0.96)
	else:
		if is_ch3_village and ch3_sub_zone_id > 0:
			# Sub-zona pinggiran Dukuh Sela (3A Ladang Tembakau, 3B Pemakaman & Sendang, 3C Jalan Lereng & Pos Ronda)
			var td_s3: float = ch3_sub_trail_dist(x, z)
			var road_flat_s3: float = smoothstep(2.2, 5.8, td_s3)
			var pad_s3: float = 1.0
			var pads_s3: Array[Vector3] = [
				Vector3(0.0, 62.0, 9.5),
				Vector3(0.0, -28.0, 13.5),
				Vector3(0.0, -35.0, 12.0),
				Vector3(-6.8, -24.0, 8.0),
			]
			for ps3: Vector3 in pads_s3:
				pad_s3 *= smoothstep(ps3.z * 0.55, ps3.z, Vector2(x - ps3.x, z - ps3.y).length())
			var base_slope: float = 0.0
			if ch3_sub_zone_id == 1:
				base_slope = clampf((20.0 - z) * 0.035, -1.2, 2.2)
			elif ch3_sub_zone_id == 2:
				base_slope = clampf((z - 10.0) * 0.032, -1.8, 1.8)
			else:
				base_slope = clampf((z - 8.0) * 0.038, -2.0, 2.0)
			var wave_s3: float = (_noise_hills.get_noise_2d(x * 0.85, z * 0.85) * 1.45 + _noise_micro.get_noise_2d(x, z) * 0.28) * pad_s3 * mix_f(0.20, 1.0, road_flat_s3)
			var rim_s3: float = (
				smoothstep(36.0, 68.0, absf(x)) * 13.5
				+ smoothstep(-52.0, -82.0, z) * 14.5
				+ smoothstep(70.0, 96.0, z) * 12.5
			)
			return base_slope + wave_s3 + rim_s3
		if is_ch3_village:
			# Chapter 3 — Desa Kosong Dukuh Sela (~220x220m, lembah desa landai dikelilingi bukit hutan)
			var village_core: float = smoothstep(66.0, 92.0, maxf(absf(x), absf(z)))
			var gentle_wave: float = _noise_hills.get_noise_2d(x * 0.72, z * 0.72) * 0.85 + _noise_micro.get_noise_2d(x, z) * 0.22
			# Datarkan alun-alun Balai Desa, Langgar, Gudang, Sumur, Gardu Ronda, Gerbang Selatan & Utara
			var flat_mul: float = 1.0
			var pads: Array[Vector3] = [
				Vector3(-2.0, 4.0, 12.0),
				Vector3(-46.0, -12.0, 9.5),
				Vector3(48.0, -22.0, 9.5),
				Vector3(0.0, -34.0, 7.5),
				Vector3(-7.5, 60.5, 7.5),
				Vector3(0.0, 70.0, 9.0),
				Vector3(0.0, -74.0, 11.0),
				Vector3(-20.0, 42.0, 7.5),
				Vector3(22.0, 38.0, 7.5),
				Vector3(-26.0, 16.0, 7.5),
				Vector3(-56.0, 26.0, 7.0),
				Vector3(26.0, 18.0, 7.5),
				Vector3(56.0, 22.0, 7.5),
				Vector3(-42.0, -40.0, 7.5),
				Vector3(-20.0, -28.0, 7.0),
				Vector3(24.0, -32.0, 7.5),
				Vector3(52.0, -48.0, 7.0),
			]
			for pad: Vector3 in pads:
				var pd: float = Vector2(x - pad.x, z - pad.y).length()
				flat_mul *= smoothstep(pad.z * 0.55, pad.z, pd)
			var road_flat_v: float = smoothstep(2.0, 5.2, ch3_road_dist(x, z))
			var valley_rim: float = (
				smoothstep(74.0, 108.0, absf(x)) * 14.5
				+ smoothstep(-82.0, -108.0, z) * 15.5
				+ smoothstep(76.0, 108.0, z) * 13.0
			)
			return gentle_wave * flat_mul * mix_f(0.25, 1.0, road_flat_v) + valley_rim * (0.45 + 0.55 * village_core)
		if active_chapter == 8:
			# Chapter 2B — Jalur Jurang Kabut (260x260m): hutan pinus berliku + jurang sangat dalam (-32m) + jembatan gantung lurus
			var base_plateau: float = 2.2
			var td2b: float = ch2b_trail_perp_dist(x, z)
			var off2b: float = smoothstep(2.0, 6.2, td2b)
			var pad2b: float = 1.0
			var pads2b: Array[Vector3] = [
				Vector3(0.0, 92.0, 8.5),   # Mulut Gua Labirin
				Vector3(-18.0, 54.0, 7.5), # Ceruk Jamur Hutan
				Vector3(0.0, 21.0, 7.5),   # Ujung Selatan Jembatan Gantung
				Vector3(0.0, -21.0, 7.5),  # Ujung Utara Jembatan Gantung
				Vector3(0.0, -78.0, 10.0), # Gapura Batu Dukuh Sela
			]
			for p2b: Vector3 in pads2b:
				pad2b *= smoothstep(p2b.z * 0.55, p2b.z, Vector2(x - p2b.x, z - p2b.y).length())
			var hills2b: float = (_noise_hills.get_noise_2d(x * 0.85, z * 0.85) * 5.2 + _noise_micro.get_noise_2d(x, z) * 0.45 * off2b) * mix_f(0.18, 1.0, off2b) * pad2b
			# Jurang kabut sangat dalam membelah barat-timur di z in [-19.2..+19.2]
			var chasm_mask: float = 1.0 - smoothstep(13.2, 18.8, absf(z))
			var chasm_floor_noise: float = _noise_micro.get_noise_2d(x * 0.5, z * 0.5) * 1.4
			var land_y: float = base_plateau + hills2b
			# Dinding bukit batas luar
			var rim2b: float = (
				smoothstep(76.0, 114.0, absf(x)) * 16.0
				+ smoothstep(94.0, 118.0, z) * 15.0
				+ smoothstep(-82.0, -110.0, z) * 15.5
			) * (1.0 - chasm_mask * 0.85)
			return mix_f(land_y + rim2b, -32.0 + chasm_floor_noise, chasm_mask)
		if active_chapter == 4 and ch4_sub_zone_id > 0:
			# Sub-zona eksplorasi Stasiun Loko Tua (4A Jalur Gerbong, 4B Bukit Gardu Sinyal, 4C Bengkel Lokomotif)
			var rail_s4: float = smoothstep(3.0, 6.8, absf(x))
			var pad_s4: float = 1.0
			var pads_s4: Array[Vector3] = [
				Vector3(0.0, 62.0, 10.5),
				Vector3(0.0, -30.0, 15.5),
				Vector3(0.0, -34.0, 14.0),
			]
			for ps4: Vector3 in pads_s4:
				pad_s4 *= smoothstep(ps4.z * 0.55, ps4.z, Vector2(x - ps4.x, z - ps4.y).length())
			var slope_s4: float = 0.0
			if ch4_sub_zone_id == 2:
				# Bukit Gardu Sinyal menanjak halus ke arah utara (z negatif)
				slope_s4 = clampf((36.0 - z) * 0.055, 0.0, 3.8)
			elif ch4_sub_zone_id == 3:
				# Teras Bengkel Lokomotif sedikit landai
				slope_s4 = clampf((16.0 - z) * 0.018, -0.5, 1.0)
			var wave_s4: float = (_noise_hills.get_noise_2d(x * 0.78, z * 0.78) * 1.35 + _noise_micro.get_noise_2d(x, z) * 0.24) * pad_s4 * mix_f(0.18, 1.0, rail_s4)
			var rim_s4: float = (
				smoothstep(44.0, 82.0, absf(x)) * 11.5
				+ smoothstep(70.0, 96.0, z) * 10.5
				+ smoothstep(-48.0, -78.0, z) * 11.5
			)
			return slope_s4 + wave_s4 + rim_s4
		if active_chapter == 4:
			# Chapter 4 — Stasiun Loko Tua & Jalur Kayu (~180x180m)
			var rail_d: float = absf(x)
			var rail_flat: float = smoothstep(3.2, 7.2, rail_d)
			var flat4: float = rail_flat
			var ch4_pads: Array[Vector3] = [
				Vector3(-24.0, -4.0, 14.5), # Depo Loko Tua
				Vector3(-16.5, 36.0, 8.5),  # Mobil Dinas terperosok
				Vector3(20.0, 8.0, 9.0),    # Gerbong Timur #1
				Vector3(20.0, -16.0, 9.0),  # Gerbong Timur #2
				Vector3(-11.5, -26.0, 7.5), # Pos Jaga Rel
				Vector3(0.0, -72.0, 14.0),  # Terowongan Utara
				Vector3(0.0, 68.0, 10.0),   # Gerbang Masuk Selatan
			]
			for p4: Vector3 in ch4_pads:
				flat4 *= smoothstep(p4.z * 0.55, p4.z, Vector2(x - p4.x, z - p4.y).length())
			var w4: float = _noise_hills.get_noise_2d(x * 0.72, z * 0.72) * 1.45 + _noise_micro.get_noise_2d(x, z) * 0.25
			var rim4: float = (
				smoothstep(62.0, 98.0, absf(x)) * 14.5
				+ smoothstep(-82.0, -104.0, z) * 15.0
				+ smoothstep(118.0, 138.0, z) * 13.0
			)
			return w4 * flat4 + rim4 * smoothstep(26.0, 76.0, maxf(absf(x), absf(z)))
		if active_chapter == 7 and ch7_sub_zone_id > 0:
			# Sub-zona eksplorasi Inti Wono Peteng (7A Lorong Akar Beringin, 7B Bale Gamelan, 7C Petilasan Sesepuh 1966)
			var path_s7: float = smoothstep(2.8, 6.2, absf(x))
			var pad_s7: float = 1.0
			var pads_s7: Array[Vector3] = [
				Vector3(0.0, 62.0, 12.0),
				Vector3(0.0, -22.0, 18.0),
			]
			for ps7: Vector3 in pads_s7:
				pad_s7 *= smoothstep(ps7.z * 0.55, ps7.z, Vector2(x - ps7.x, z - ps7.y).length())
			var slope_s7: float = 0.0
			if ch7_sub_zone_id == 3:
				slope_s7 = clampf((28.0 - z) * 0.032, 0.0, 2.2)
			var wave_s7: float = (_noise_hills.get_noise_2d(x * 0.72, z * 0.72) * 1.15 + _noise_micro.get_noise_2d(x, z) * 0.22) * pad_s7 * mix_f(0.14, 1.0, path_s7)
			var rim_s7: float = (
				smoothstep(44.0, 64.0, absf(x)) * 12.5
				+ smoothstep(-44.0, -64.0, z) * 14.0
				+ smoothstep(70.0, 86.0, z) * 11.5
			)
			return slope_s7 + wave_s7 + rim_s7
		if active_chapter == 7:
			# Chapter 7 — Jantung Wono Peteng: arena melingkar datar r~42m dikelilingi dinding kaldera hutan (~140x140m)
			var d7: float = Vector2(x, z).length()
			var flat7: float = smoothstep(34.0, 44.0, d7)
			var w7: float = _noise_hills.get_noise_2d(x * 0.8, z * 0.8) * 1.6 + _noise_micro.get_noise_2d(x, z) * 0.3
			var caldera7: float = smoothstep(46.0, 72.0, d7) * 16.0
			# Celah jalan masuk selatan tetap landai
			var south_gap: float = (1.0 - smoothstep(5.0, 11.0, absf(x))) * smoothstep(30.0, 40.0, z)
			return (w7 * flat7 + caldera7) * (1.0 - south_gap * 0.85)
		if active_chapter == 6 and ch6_sub_zone_id > 0:
			# Sub-zona eksplorasi Rawa Paku Bumi (6A Perkemahan 1996, 6B Dermaga Tenggelam, 6C Reruntuhan Sumur Tua)
			var path_s6: float = smoothstep(2.6, 6.0, absf(x))
			var pad_s6: float = 1.0
			var pads_s6: Array[Vector3] = [
				Vector3(0.0, 62.0, 10.5),
				Vector3(0.0, -30.0, 16.5),
			]
			for ps6: Vector3 in pads_s6:
				pad_s6 *= smoothstep(ps6.z * 0.55, ps6.z, Vector2(x - ps6.x, z - ps6.y).length())
			var slope_s6: float = 0.0
			if ch6_sub_zone_id == 3:
				# Teras reruntuhan candi sedikit naik di utara
				slope_s6 = clampf((28.0 - z) * 0.032, 0.0, 2.2)
			var wave_s6: float = (_noise_hills.get_noise_2d(x * 0.72, z * 0.72) * 1.05 + _noise_micro.get_noise_2d(x, z) * 0.20) * pad_s6 * mix_f(0.14, 1.0, path_s6)
			var rim_s6: float = (
				smoothstep(44.0, 82.0, absf(x)) * 11.0
				+ smoothstep(70.0, 96.0, z) * 10.0
				+ smoothstep(-48.0, -78.0, z) * 11.0
			)
			return slope_s6 + wave_s6 + rim_s6
		if active_chapter == 6:
			# Chapter 6 — Rawa Paku Bumi & Tiga Petilasan (~200x200 m): 5 pad datar + rawa landai + rim luar
			var pads6: Array[Vector3] = [
				Vector3(0.0, 56.0, 12.0),
				Vector3(-42.0, 10.0, 11.5),
				Vector3(0.0, -8.0, 11.5),
				Vector3(42.0, 10.0, 11.5),
				Vector3(0.0, -64.0, 12.5),
			]
			var flat6: float = 1.0
			for pad6: Vector3 in pads6:
				var dp6: float = Vector2(x - pad6.x, z - pad6.y).length()
				flat6 = minf(flat6, smoothstep(pad6.z * 0.65, pad6.z + 5.0, dp6))
			# Jalur jembatan tengah selatan-utara tetap datar
			if z > -66.0 and z < 58.0:
				flat6 = minf(flat6, smoothstep(3.0, 7.0, absf(x)))
			var swamp_n: float = _noise_hills.get_noise_2d(x * 0.7, z * 0.7) * 1.15 + _noise_micro.get_noise_2d(x, z) * 0.25 - 0.35
			var rim6: float = smoothstep(76.0, 104.0, maxf(absf(x), absf(z))) * 15.0
			return flat6 * swamp_n + rim6
		if active_chapter == 1 and ch1_sub_zone_id == 3:
			var tx_mt: float = ch1_mountain_trail_x(z)
			var d_mt: float = absf(x - tx_mt)
			var prof_y: float = ch1_mountain_trail_profile_y(z)
			var off_mt: float = smoothstep(2.0, 6.5, d_mt)
			var canyon_wall: float = smoothstep(3.0, 28.0, d_mt) * 11.5
			# Alur sungai pegunungan (z = -8.0) membelah menembus seluruh lebar map tanpa terhalang tebing/dinding samping
			var stream_corridor: float = 1.0 - smoothstep(4.6, 11.8, absf(z + 8.0))
			var river_open: float = 1.0 - stream_corridor
			canyon_wall *= river_open
			var hills_mt: float = (_noise_hills.get_noise_2d(x * 0.85, z * 0.85) * 4.2 + _noise_micro.get_noise_2d(x, z) * 0.55) * off_mt * river_open
			var end_wall: float = smoothstep(92.0, 118.0, absf(z)) * 12.0
			var side_outer: float = smoothstep(46.0, 108.0, absf(x)) * 10.0 * river_open
			return prof_y + canyon_wall + hills_mt + end_wall + side_outer
		if active_chapter == 5 and ch5_sub_zone_id > 0:
			# Sub-zona eksplorasi Pos Induk Kehutanan (5A Rumah Genset, 5B Menara Radio, 5C Garasi & Insinerator)
			var road_s5: float = smoothstep(2.8, 6.2, absf(x))
			var pad_s5: float = 1.0
			var pads_s5: Array[Vector3] = [
				Vector3(0.0, 62.0, 10.5),
				Vector3(0.0, -30.0, 16.5),
				Vector3(7.5, -26.0, 10.5),
				Vector3(-7.5, 12.0, 8.5),
			]
			for ps5: Vector3 in pads_s5:
				pad_s5 *= smoothstep(ps5.z * 0.55, ps5.z, Vector2(x - ps5.x, z - ps5.y).length())
			var slope_s5: float = 0.0
			if ch5_sub_zone_id == 2:
				# Bukit Menara Radio menanjak ke arah utara
				slope_s5 = clampf((38.0 - z) * 0.052, 0.0, 3.6)
			var wave_s5: float = (_noise_hills.get_noise_2d(x * 0.76, z * 0.76) * 1.25 + _noise_micro.get_noise_2d(x, z) * 0.22) * pad_s5 * mix_f(0.16, 1.0, road_s5)
			var rim_s5: float = (
				smoothstep(44.0, 82.0, absf(x)) * 11.5
				+ smoothstep(70.0, 96.0, z) * 10.5
				+ smoothstep(-48.0, -78.0, z) * 11.5
			)
			return slope_s5 + wave_s5 + rim_s5
		if (active_chapter == 1 and (ch1_sub_zone_id == 1 or ch1_sub_zone_id == 2)) or (active_chapter == 5 and ch5_sub_zone_id == 0):
			# Kompleks terpadu Kantor Dinas / Pos Induk + Jalan Raya (z=24) + Ruko & Gang Kampung Kalirejo (z=36..140) + Hamparan Sawah (z=142..194)
			var hq_road_flat: float = smoothstep(0.0, 4.5, maxf(absf(z - 24.0) - 5.5, 0.0))
			var dx_hq: float = maxf(absf(x) - 56.0, 0.0)
			var dz_hq: float = maxf(z - 140.0, maxf(-52.0 - z, 0.0))
			var hq_flat: float = smoothstep(0.0, 10.0, Vector2(dx_hq, dz_hq).length())
			# Cekungan sawah dangkal di selatan ujung gang agar tergenang air alami (-0.24 m)
			var sawah_in_x: float = 1.0 - smoothstep(68.0, 82.0, absf(x))
			var sawah_in_z: float = smoothstep(138.0, 143.0, z) * (1.0 - smoothstep(190.0, 198.0, z))
			var sawah_mask: float = sawah_in_x * sawah_in_z
			var w_hq: float = _noise_hills.get_noise_2d(x * 0.72, z * 0.72) * 2.2 + _noise_micro.get_noise_2d(x, z) * 0.25
			# Bukit tepi hanya di Barat, Timur, dan Utara agar pandangan sawah & Gunung Sela di selatan terbuka lebar
			var rim_side: float = smoothstep(84.0, 175.0, absf(x)) * 16.0
			var rim_north: float = smoothstep(-68.0, -165.0, z) * 16.0
			var rim_hq: float = maxf(rim_side, rim_north)
			var base_h: float = (w_hq + rim_hq) * hq_road_flat * hq_flat * (1.0 - sawah_mask)
			# Undulasi mikro halus di pekarangan luar bangunan & jalan tanah agar tanah tidak tampak rata buatan
			var yard_wave: float = 0.0
			if z > 45.0 and z < 137.0 and absf(x) < 58.0 and absf(x - kalirejo_gang_x(z)) > 3.0:
				var micro_y: float = _noise_micro.get_noise_2d(x * 0.65, z * 0.65) * 0.18
				yard_wave = micro_y * smoothstep(3.0, 6.5, absf(x - kalirejo_gang_x(z)))
			return base_h + yard_wave - sawah_mask * 0.24
		# Chapter 1 Masif (220x220m): Pos Sektor IV datar di (0, 0), jalan aspal di z = 52,
		# gerbang Hutan Larangan jauh di utara (z = -78), dikelilingi lembah & perbukitan luas
		var dx: float = maxf(absf(x) - 7.2, 0.0)
		var dz: float = maxf(absf(z) - 7.8, 0.0)
		var house_flat: float = smoothstep(0.0, 5.5, Vector2(dx, dz).length())
		var road_flat: float = smoothstep(0.0, 4.5, maxf(absf(z - 52.0) - 4.4, 0.0))
		var spawn_flat: float = smoothstep(0.0, 3.5, maxf(Vector2(x, z - 59.5).length() - 2.8, 0.0))
		var gate_flat: float = smoothstep(0.0, 5.0, maxf(Vector2(x, z + 78.0).length() - 3.6, 0.0))
		var off_path: float = smoothstep(2.0, 5.4, absf(x))
		var path_factor: float = mix_f(0.30, 1.0, off_path)
		var micro: float = _noise_micro.get_noise_2d(x, z) * 0.65 * off_path
		var hills: float = (_noise_hills.get_noise_2d(x * 0.85, z * 0.85) * 6.2 + micro) * path_factor
		var side_ridge: float = smoothstep(28.0, 98.0, absf(x)) * 12.0
		var north_ridge: float = smoothstep(-74.0, -104.0, z) * smoothstep(5.5, 22.0, absf(x)) * 11.5
		var shortcut_flat: float = 1.0
		if x <= -2.0 and x >= -50.0:
			shortcut_flat = smoothstep(1.8, 5.2, absf(z - ch1_shortcut_z(x)))
		var south_ridge: float = smoothstep(68.0, 102.0, z) * 9.5
		return house_flat * road_flat * spawn_flat * gate_flat * (hills * mix_f(0.26, 1.0, shortcut_flat) + side_ridge * mix_f(0.18, 1.0, shortcut_flat) + north_ridge + south_ridge)


static func build_terrain(parent: Node3D, is_ch2: bool) -> MeshInstance3D:
	_ensure_noise()
	var is_kalirejo_hq: bool = (not is_ch2) and ((active_chapter == 1 and (ch1_sub_zone_id == 1 or ch1_sub_zone_id == 2)) or (active_chapter == 5 and ch5_sub_zone_id == 0))
	var is_ch1_mtrail: bool = (not is_ch2) and active_chapter == 1 and ch1_sub_zone_id == 3
	var half_extent: float = 200.0 if is_kalirejo_hq else (140.0 if (not is_ch2 and active_chapter == 4) else (130.0 if (is_ch2 or is_ch1_mtrail or active_chapter == 8) else 110.0))
	var subdivisions: int = 128 if is_kalirejo_hq else 112
	var verts_per_side: int = subdivisions + 1
	var step: float = (half_extent * 2.0) / float(subdivisions)

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var positions: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()

	positions.resize(verts_per_side * verts_per_side)
	normals.resize(verts_per_side * verts_per_side)
	uvs.resize(verts_per_side * verts_per_side)
	colors.resize(verts_per_side * verts_per_side)

	var eps: float = 0.45
	for iz: int in range(verts_per_side):
		var z: float = -half_extent + float(iz) * step
		for ix: int in range(verts_per_side):
			var x: float = -half_extent + float(ix) * step
			var y: float = height_at(x, z, is_ch2)

			var hl: float = height_at(x - eps, z, is_ch2)
			var hr: float = height_at(x + eps, z, is_ch2)
			var hd: float = height_at(x, z - eps, is_ch2)
			var hu: float = height_at(x, z + eps, is_ch2)
			var n: Vector3 = Vector3(hl - hr, 2.0 * eps, hd - hu).normalized()

			# Splat weights untuk terrain_blend.gdshader:
			# R = jalan setapak tanah, G = lumut/kelembapan, B = bahu aspal, A = keterbukaan langit
			var trail_w: float = 0.0
			var dist_from_trail: float = absf(x)
			if is_ch2:
				dist_from_trail = ch2_trail_perp_dist(x, z)
				var fork_d: float = ch2_fork_trail_dist(x, z)
				if ch2_biome == 0:
					dist_from_trail = minf(dist_from_trail, fork_d)
					if z > -115.0 and z < 94.0:
						trail_w = (1.0 - smoothstep(1.35, 3.0, dist_from_trail)) * 0.90
				else:
					if z > -115.0 and z < 86.0:
						var cave_end_fade: float = 1.0 - smoothstep(82.0, 86.0, z)
						trail_w = (1.0 - smoothstep(1.45, 3.15, dist_from_trail)) * 0.90 * cave_end_fade
						var cave_mouth_d: float = Vector2(x, z - 80.5).length()
						trail_w = maxf(trail_w, (1.0 - smoothstep(2.6, 5.4, cave_mouth_d)) * 0.86 * cave_end_fade)
					if ch2_biome == 3:
						var camp_d: float = Vector2(x - (ch2_trail_x(-6.0) + 9.5), z + 6.0).length()
						trail_w = maxf(trail_w, (1.0 - smoothstep(5.0, 11.5, camp_d)) * 0.82)
			else:
				if is_ch3_village and ch3_sub_zone_id > 0:
					var rds3: float = ch3_sub_trail_dist(x, z)
					dist_from_trail = rds3
					trail_w = (1.0 - smoothstep(1.5, 3.4, rds3)) * 0.90
					var entry_d3: float = Vector2(x, z - 62.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.0, 8.5, entry_d3)) * 0.84)
					var focal_d3: float = Vector2(x, z + 30.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(6.5, 13.0, focal_d3)) * 0.82)
				elif is_ch3_village:
					var rd3: float = ch3_road_dist(x, z)
					dist_from_trail = rd3
					trail_w = (1.0 - smoothstep(1.3, 3.1, rd3)) * 0.90
					# Pelataran Balai Desa, Sumur Tua & Gerbang Segel Utara
					var balai_d: float = Vector2(x + 2.0, z - 4.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(5.5, 10.5, balai_d)) * 0.80)
					var well_d: float = Vector2(x, z + 34.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(3.5, 6.8, well_d)) * 0.82)
					var gate_d: float = Vector2(x, z + 74.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 9.5, gate_d)) * 0.86)
				elif active_chapter == 8:
					if absf(z) >= 18.6 and z > -82.0 and z < 95.0:
						dist_from_trail = ch2b_trail_perp_dist(x, z)
						trail_w = (1.0 - smoothstep(1.4, 3.1, dist_from_trail)) * 0.90
						var hollow_d: float = Vector2(x + 18.0, z - 54.0).length()
						trail_w = maxf(trail_w, (1.0 - smoothstep(3.5, 6.8, hollow_d)) * 0.65)
					else:
						dist_from_trail = 99.0
						trail_w = 0.0
				elif active_chapter == 5 and ch5_sub_zone_id > 0:
					var d_s5: float = absf(x) if (z > -44.0 and z < 70.0) else 99.0
					dist_from_trail = d_s5
					trail_w = (1.0 - smoothstep(2.4, 5.4, d_s5)) * 0.88
					var entry_d5: float = Vector2(x, z - 62.0).length()
					var end_d5: float = Vector2(x, z + 30.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 9.5, entry_d5)) * 0.85)
					trail_w = maxf(trail_w, (1.0 - smoothstep(8.0, 16.0, end_d5)) * 0.88)
				elif active_chapter == 4 and ch4_sub_zone_id > 0:
					var d_s4: float = absf(x) if (z > -44.0 and z < 70.0) else 99.0
					dist_from_trail = d_s4
					trail_w = (1.0 - smoothstep(2.4, 5.2, d_s4)) * 0.90
					var entry_d4: float = Vector2(x, z - 62.0).length()
					var end_d4: float = Vector2(x, z + 31.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 9.5, entry_d4)) * 0.85)
					trail_w = maxf(trail_w, (1.0 - smoothstep(7.0, 14.5, end_d4)) * 0.88)
				elif active_chapter == 4:
					var d_main: float = absf(x) if (z > -82.0 and z < 122.0) else 99.0
					var d_east: float = absf(x - 20.0) if (z > -24.0 and z < 18.0) else 99.0
					var d_west: float = _dist_seg_2d(Vector2(x, z), Vector2(0.0, -4.0), Vector2(-24.0, -4.0))
					var d_car: float = _dist_seg_2d(Vector2(x, z), Vector2(0.0, 36.0), Vector2(-16.5, 36.0))
					var d_sig: float = _dist_seg_2d(Vector2(x, z), Vector2(0.0, -26.0), Vector2(-11.5, -26.0))
					dist_from_trail = minf(minf(d_main, d_east), minf(minf(d_west, d_car), d_sig))
					trail_w = (1.0 - smoothstep(1.8, 3.8, dist_from_trail)) * 0.90
					trail_w = maxf(trail_w, (1.0 - smoothstep(6.0, 12.0, Vector2(x + 24.0, z + 4.0).length())) * 0.85)
				elif is_kalirejo_hq:
					var dx5t: float = maxf(absf(x) - 25.0, 0.0)
					var dz5t: float = maxf(z - 28.0, maxf(-48.0 - z, 0.0))
					dist_from_trail = Vector2(dx5t, dz5t).length()
					trail_w = (1.0 - smoothstep(0.0, 6.0, dist_from_trail)) * 0.85
					# Jalan tanah berkelok alami masuk Gang Kampung Kalirejo sampai ujung sawah (z=30..144)
					if z >= 30.0 and z <= 144.0:
						var gx_lane: float = kalirejo_gang_x(z)
						var d_gang: float = absf(x - gx_lane)
						trail_w = maxf(trail_w, (1.0 - smoothstep(1.5, 3.3, d_gang)) * 0.92)
				elif active_chapter == 6 and ch6_sub_zone_id > 0:
					var d_s6: float = absf(x) if (z > -44.0 and z < 70.0) else 99.0
					dist_from_trail = d_s6
					trail_w = (1.0 - smoothstep(2.2, 5.0, d_s6)) * 0.86
				elif active_chapter == 7 and ch7_sub_zone_id > 0:
					var d_s7: float = absf(x) if (z > -44.0 and z < 70.0) else 99.0
					dist_from_trail = d_s7
					trail_w = (1.0 - smoothstep(2.2, 5.2, d_s7)) * 0.88
					var entry_d6: float = Vector2(x, z - 62.0).length()
					var end_d6: float = Vector2(x, z + 30.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 9.5, entry_d6)) * 0.84)
					trail_w = maxf(trail_w, (1.0 - smoothstep(8.0, 16.0, end_d6)) * 0.86)
				elif active_chapter == 6:
					var d6_min: float = 999.0
					for pt6: Vector2 in [Vector2(0.0, 56.0), Vector2(-42.0, 10.0), Vector2(0.0, -8.0), Vector2(42.0, 10.0), Vector2(0.0, -64.0)]:
						d6_min = minf(d6_min, Vector2(x, z).distance_to(pt6))
					if z > -66.0 and z < 58.0:
						d6_min = minf(d6_min, absf(x))
					dist_from_trail = d6_min
					trail_w = (1.0 - smoothstep(3.5, 10.5, d6_min)) * 0.85
				elif active_chapter == 1 and ch1_sub_zone_id == 3:
					var d_mt_c: float = absf(x - ch1_mountain_trail_x(z))
					dist_from_trail = d_mt_c
					if z > -92.0 and z < 92.0:
						trail_w = 1.0 - smoothstep(1.35, 2.85, d_mt_c)
				else:
					if z > -80.0 and z < 63.0:
						trail_w = 1.0 - smoothstep(1.6, 3.2, absf(x))
					var yard_dist: float = Vector2(x, z - 2.0).length()
					trail_w = maxf(trail_w, (1.0 - smoothstep(4.5, 8.2, yard_dist)) * 0.72)
					if z > 55.2 and z < 61.5 and absf(x) < 4.5:
						trail_w = maxf(trail_w, 0.78)
					if x <= -2.0 and x >= -48.5:
						var sc_tw: float = (1.0 - smoothstep(0.95, 2.25, absf(z - ch1_shortcut_z(x)))) * 0.80
						trail_w = maxf(trail_w, sc_tw)

			var moss_val: float = 0.5 + 0.5 * _noise_moss.get_noise_2d(x, z)
			var damp_val: float = 0.5 + 0.5 * _noise_damp.get_noise_2d(x, z)
			var moss_w: float = clampf(smoothstep(0.36, 0.74, moss_val) * 0.78 + smoothstep(0.45, 0.80, damp_val) * 0.35, 0.0, 1.0)
			if is_ch2 and ch2_biome == 2:
				moss_w = clampf(moss_w + 0.35, 0.0, 1.0)
			elif not is_ch2 and is_ch3_village:
				moss_w = clampf(moss_w + 0.24, 0.0, 1.0)
			moss_w *= (1.0 - trail_w * 0.85)

			var road_w: float = 0.0
			if not is_ch2 and not is_ch3_village and active_chapter < 4 and not is_ch1_mtrail:
				road_w = 1.0 - smoothstep(3.4, 4.4, absf(z - 52.0))

			# Area terbuka lebih terang; kedalaman hutan & dalam gua lebih teduh alami
			var deep_forest: float = smoothstep(2.6, 10.5, dist_from_trail) * (1.0 - road_w)
			if not is_ch2 and not is_ch1_mtrail:
				var yard_open: float = 1.0 - smoothstep(6.5, 11.5, Vector2(x, z).length())
				deep_forest *= (1.0 - yard_open)
			elif ch2_biome != 0 and z >= 80.0 and absf(x) < 20.0:
				deep_forest = 1.0
			elif ch2_biome == 3 and z > -48.0 and z < 54.0 and absf(x) < 34.0:
				deep_forest *= 0.35
			var canopy_open: float = clampf(1.0 - deep_forest * (0.38 + damp_val * 0.22), 0.36, 1.0)

			var idx: int = iz * verts_per_side + ix
			positions[idx] = Vector3(x, y, z)
			normals[idx] = n
			uvs[idx] = Vector2(x * 0.24, z * 0.24)
			colors[idx] = Color(trail_w, moss_w, road_w, canopy_open)

	for iz: int in range(subdivisions):
		for ix: int in range(subdivisions):
			var i00: int = iz * verts_per_side + ix
			var i10: int = i00 + 1
			var i01: int = i00 + verts_per_side
			var i11: int = i01 + 1
			for tri_idx: int in [i00, i10, i11, i00, i11, i01]:
				st.set_normal(normals[tri_idx])
				st.set_uv(uvs[tri_idx])
				st.set_color(colors[tri_idx])
				st.add_vertex(positions[tri_idx])

	st.generate_tangents()
	var mesh: ArrayMesh = st.commit()

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TerrainMesh"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var terrain_shader_path: String = "res://shaders/terrain_blend_low.gdshader" if GameManager.gfx_low_fx else "res://shaders/terrain_blend.gdshader"
	var terrain_shader: Shader = ResourceLoader.load(terrain_shader_path) as Shader
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = terrain_shader
	mat.set_shader_parameter("low_quality", GameManager.gfx_low_fx)
	mat.set_shader_parameter("detail_scale", 0.25)
	mat.set_shader_parameter("macro_scale", 0.075)
	mat.set_shader_parameter("roughness_base", 0.72 if (is_ch2 and ch2_biome == 2) else 0.92)
	mat.set_shader_parameter("normal_strength", 0.95)
	mat.set_shader_parameter("cloud_shadow_strength", 0.0 if GameManager.gfx_low_fx else 0.42)
	mat.set_shader_parameter("cloud_shadow_scale", 0.011)
	mat.set_shader_parameter("cloud_speed", 0.0055)

	var forest_tex_path: String = "res://assets/textures/forest_ground.png"
	var forest_nrm_path: String = "res://assets/textures/forest_ground_normal.png"
	var rock_tex_path: String = "res://assets/textures/mossy_boulder.png"
	var rock_nrm_path: String = "res://assets/textures/mossy_boulder_normal.png"
	if not is_ch2 and active_chapter == 8:
		rock_tex_path = "res://assets/textures/cliff_rock_dark.png"
		rock_nrm_path = "res://assets/textures/cliff_rock_dark_normal.png"
	if is_ch2:
		if ch2_biome == 1:
			forest_tex_path = "res://assets/textures/sacred_root_bark.png"
			forest_nrm_path = "res://assets/textures/sacred_root_bark_normal.png"
			rock_tex_path = "res://assets/textures/cliff_rock_dark.png"
			rock_nrm_path = "res://assets/textures/cliff_rock_dark_normal.png"
		elif ch2_biome == 2:
			forest_tex_path = "res://assets/textures/swamp_mud_ground.png"
			forest_nrm_path = "res://assets/textures/swamp_mud_ground_normal.png"
		elif ch2_biome == 3:
			forest_tex_path = "res://assets/textures/logging_ground.png"
			forest_nrm_path = "res://assets/textures/logging_ground_normal.png"

	if ResourceLoader.exists(forest_tex_path):
		mat.set_shader_parameter("forest_tex", ResourceLoader.load(forest_tex_path))
	if ResourceLoader.exists(forest_nrm_path):
		mat.set_shader_parameter("forest_normal", ResourceLoader.load(forest_nrm_path))
	if ResourceLoader.exists("res://assets/textures/dirt_path_detail.png"):
		mat.set_shader_parameter("trail_tex", ResourceLoader.load("res://assets/textures/dirt_path_detail.png"))
	if ResourceLoader.exists("res://assets/textures/dirt_path_detail_normal.png"):
		mat.set_shader_parameter("trail_normal", ResourceLoader.load("res://assets/textures/dirt_path_detail_normal.png"))
	if ResourceLoader.exists(rock_tex_path):
		mat.set_shader_parameter("rock_tex", ResourceLoader.load(rock_tex_path))
	if ResourceLoader.exists(rock_nrm_path):
		mat.set_shader_parameter("rock_normal", ResourceLoader.load(rock_nrm_path))
	if ResourceLoader.exists("res://assets/textures/sky_clouds.png"):
		mat.set_shader_parameter("cloud_shadow_tex", ResourceLoader.load("res://assets/textures/sky_clouds.png"))
	WorldBuilder.register_terrain_shader_mat(mat)
	mi.material_override = mat
	parent.add_child(mi)

	var body: StaticBody3D = StaticBody3D.new()
	body.name = "TerrainBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var col: CollisionShape3D = CollisionShape3D.new()
	var hm: HeightMapShape3D = HeightMapShape3D.new()
	hm.map_width = verts_per_side
	hm.map_depth = verts_per_side
	var hdata: PackedFloat32Array = PackedFloat32Array()
	hdata.resize(verts_per_side * verts_per_side)
	for hi: int in range(positions.size()):
		hdata[hi] = positions[hi].y
	hm.map_data = hdata
	col.shape = hm
	col.scale = Vector3(step, 1.0, step)
	body.add_child(col)
	mi.add_child(body)

	# Dinding tak terlihat (invisible wall) berjarak 2 meter dari tepi ujung map di 4 sisi (termasuk ending map)
	var edge_walls: StaticBody3D = StaticBody3D.new()
	edge_walls.name = "MapEdgeInvisibleWalls"
	edge_walls.collision_layer = 1
	edge_walls.collision_mask = 0
	var wall_inset: float = 2.0
	var wall_limit: float = maxf(10.0, half_extent - wall_inset)
	var wall_thickness: float = 2.0
	var wall_height: float = 160.0
	var wall_span: float = wall_limit * 2.0 + wall_thickness * 2.0
	var wall_specs: Array[Dictionary] = [
		{"name": "WallNorth", "pos": Vector3(0.0, 20.0, -(wall_limit + wall_thickness * 0.5)), "size": Vector3(wall_span, wall_height, wall_thickness)},
		{"name": "WallSouth", "pos": Vector3(0.0, 20.0, wall_limit + wall_thickness * 0.5), "size": Vector3(wall_span, wall_height, wall_thickness)},
		{"name": "WallWest", "pos": Vector3(-(wall_limit + wall_thickness * 0.5), 20.0, 0.0), "size": Vector3(wall_thickness, wall_height, wall_span)},
		{"name": "WallEast", "pos": Vector3(wall_limit + wall_thickness * 0.5, 20.0, 0.0), "size": Vector3(wall_thickness, wall_height, wall_span)},
	]
	for ws: Dictionary in wall_specs:
		var wcol: CollisionShape3D = CollisionShape3D.new()
		wcol.name = str(ws["name"])
		var wbox: BoxShape3D = BoxShape3D.new()
		wbox.size = ws["size"] as Vector3
		wcol.shape = wbox
		wcol.position = ws["pos"] as Vector3
		edge_walls.add_child(wcol)
	mi.add_child(edge_walls)

	return mi


static func is_on_safe_trail_or_structure(x: float, z: float, is_ch2: bool) -> bool:
	if is_ch2:
		if ch2_biome != 0 and z >= 81.5 and absf(x) < 17.5:
			return true
		if Vector2(x, z + 111.0).length() <= 6.2:
			return true
		if ch2_biome == 0 and ch2_fork_trail_dist(x, z) <= 3.6:
			return true
		if ch2_biome == 3 and Vector2(x - (ch2_trail_x(-6.0) + 9.5), z + 6.0).length() <= 12.0:
			return true
		if z > -115.0 and z < 86.0:
			return ch2_trail_perp_dist(x, z) <= 3.4
		return false
	else:
		if is_ch3_village or active_chapter >= 4 or ch1_sub_zone_id == 1 or ch1_sub_zone_id == 2:
			return true
		if active_chapter == 1 and ch1_sub_zone_id == 3:
			return absf(x - ch1_mountain_trail_x(z)) <= 3.6
		# Aman di jalan aspal, area spawn selatan, halaman/bangunan Pos Sektor IV, gerbang utara, dan jalan setapak utama
		if absf(z - 52.0) <= 5.2:
			return true
		if z >= 55.0 and z <= 63.0 and absf(x) <= 5.0:
			return true
		if absf(x) <= 8.8 and z >= -10.5 and z <= 8.5:
			return true
		if Vector2(x, z + 78.0).length() <= 5.5:
			return true
		if z > -80.5 and z < 61.5 and absf(x) <= 3.6:
			return true
		return false
