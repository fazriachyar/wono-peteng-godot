class_name VillageHouseBuilder
extends RefCounted

# Pembangun rumah kampung Indonesia yang beragam (4 tipe arsitektur), seluruhnya bisa dibuka pintunya & dimasuki
# seperti Posko Sektor IV, lengkap dengan sekat ruangan, jendela berbingkai kaca nyata, plafon, dan perabot interior.
# Mendukung mode hidup (is_abandoned = false, Desa Kalirejo / Dukuh Sela siang) dan mode kosong/terbengkalai (is_abandoned = true).


static func build_house(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	variant: int,
	w: float,
	d: float,
	h_wall: float,
	mats: Dictionary,
	is_abandoned: bool = false
) -> Node3D:
	var h: Node3D = Node3D.new()
	h.name = node_name
	h.position = pos
	h.rotation_degrees.y = yaw_deg
	parent.add_child(h)

	var v: int = abs(variant) % 4
	var wood_m: Material = mats.get("wood", null)
	var wall_base_m: Material = mats.get("wall", wood_m)
	var roof_m: Material = mats.get("roof", wood_m)
	var rust_m: Material = mats.get("rust", roof_m)
	var stone_m: Material = mats.get("stone", wall_base_m)
	var door_m: Material = mats.get("door", wood_m)
	var bark_m: Material = mats.get("bark", wood_m)
	var glass_m: Material = mats.get("glass", _make_window_glass_mat(is_abandoned))

	# Variasi warna cat dinding per tipe rumah agar tidak terlihat seragam/copy-paste
	var wall_m: Material = _pick_house_wall_mat(wall_base_m, v, is_abandoned)
	var upper_m: Material = wood_m if (v == 0 or v == 1 or v == 3) else wall_m
	var floor_m: Material = wood_m if (v == 1) else stone_m

	# 1. Pondasi & Lantai Dalam (Tipe 1 adalah rumah panggung kayu lebih tinggi)
	var found_h: float = 0.56 if v == 1 else (0.36 if v == 0 else 0.30)
	WorldBuilder._spawn_box(h, "Foundation", Vector3(0.0, found_h * 0.5, 0.0), Vector3(w + 0.36, found_h, d + 0.36), floor_m, true)

	# 2. Dinding Luar Berongga 4 Sisi dengan Bukaan Pintu Depan (+Z) dan (khusus Tipe 2) Pintu Samping (+X)
	var wt: float = 0.18
	var door_w: float = 1.24
	var door_h: float = minf(2.14, h_wall - 0.32)
	var side_w: float = maxf(0.45, (w - door_w) * 0.5)
	var split_h: float = h_wall * 0.45

	# Dinding Belakang (-Z)
	_spawn_two_tone_wall(h, "WallBack", Vector3(0.0, found_h, -d * 0.5 + wt * 0.5), Vector3(w, h_wall, wt), split_h, wall_m, upper_m, v == 0 or v == 3)
	# Dinding Kiri (-X)
	_spawn_two_tone_wall(h, "WallLeft", Vector3(-w * 0.5 + wt * 0.5, found_h, 0.0), Vector3(wt, h_wall, d), split_h, wall_m, upper_m, v == 0 or v == 3)
	# Dinding Kanan (+X): Tipe 2 punya pintu samping kedua yang bisa dibuka!
	if v == 2 and d >= 5.6:
		var side_door_w: float = 1.12
		var side_seg_d: float = maxf(0.45, (d - side_door_w) * 0.5)
		WorldBuilder._spawn_box(h, "WallRightA", Vector3(w * 0.5 - wt * 0.5, found_h + h_wall * 0.5, -(side_door_w * 0.5 + side_seg_d * 0.5)), Vector3(wt, h_wall, side_seg_d), wall_m, true)
		WorldBuilder._spawn_box(h, "WallRightB", Vector3(w * 0.5 - wt * 0.5, found_h + h_wall * 0.5, side_door_w * 0.5 + side_seg_d * 0.5), Vector3(wt, h_wall, side_seg_d), wall_m, true)
		var r_top_h: float = maxf(0.24, h_wall - door_h)
		WorldBuilder._spawn_box(h, "WallRightTop", Vector3(w * 0.5 - wt * 0.5, found_h + door_h + r_top_h * 0.5, 0.0), Vector3(wt, r_top_h, side_door_w + 0.08), wall_m, true)
		WorldBuilder._spawn_hinged_door(
			h, "VillageHouseSideDoor", "Buka / Tutup Pintu Samping",
			Vector3(w * 0.5 - wt * 0.5, found_h, -side_door_w * 0.5 + 0.04),
			side_door_w - 0.08, door_h - 0.04, -PI * 0.5, 96.0, door_m, bark_m
		)
		WorldBuilder._spawn_walkable_ramp(h, "SideEntryRamp", Vector3(w * 0.5 + 1.15, -0.06, 0.0), Vector3(w * 0.5 + 0.04, found_h + 0.02, 0.0), 1.40)
	else:
		_spawn_two_tone_wall(h, "WallRight", Vector3(w * 0.5 - wt * 0.5, found_h, 0.0), Vector3(wt, h_wall, d), split_h, wall_m, upper_m, v == 0 or v == 3)

	# Dinding Depan (+Z) dengan bukaan pintu utama
	var front_x_l: float = -(door_w * 0.5 + side_w * 0.5)
	var front_x_r: float = door_w * 0.5 + side_w * 0.5
	_spawn_two_tone_wall(h, "WallFrontL", Vector3(front_x_l, found_h, d * 0.5 - wt * 0.5), Vector3(side_w, h_wall, wt), split_h, wall_m, upper_m, v == 0 or v == 3)
	_spawn_two_tone_wall(h, "WallFrontR", Vector3(front_x_r, found_h, d * 0.5 - wt * 0.5), Vector3(side_w, h_wall, wt), split_h, wall_m, upper_m, v == 0 or v == 3)
	var top_h: float = maxf(0.24, h_wall - door_h)
	WorldBuilder._spawn_box(h, "WallFrontTop", Vector3(0.0, found_h + door_h + top_h * 0.5, d * 0.5 - wt * 0.5), Vector3(door_w + 0.10, top_h, wt), upper_m, true)

	# Plafon dalam agar interior terasa seperti rumah sungguhan (tidak bolong melihat atap)
	WorldBuilder._spawn_box(h, "CeilingSlab", Vector3(0.0, found_h + h_wall - 0.05, 0.0), Vector3(w - 0.20, 0.09, d - 0.20), wood_m, false)

	# 3. Pintu Utama Engsel Interaktif (sama seperti Posko Sektor IV)
	var door_label: String = "Buka / Tutup Pintu Rumah" if not is_abandoned else "Buka / Tutup Pintu Rumah Kosong"
	WorldBuilder._spawn_hinged_door(
		h, "VillageHouseDoor", door_label,
		Vector3(-door_w * 0.5 + 0.04, found_h, d * 0.5 - wt * 0.5),
		door_w - 0.08, door_h - 0.04, 0.0, -96.0, door_m, bark_m
	)

	# 4. Kolom Kayu Sudut & Jendela Berbingkai Kaca Nyata (depan + samping)
	for sx: float in [-w * 0.5, w * 0.5]:
		for sz: float in [-d * 0.5, d * 0.5]:
			WorldBuilder._spawn_box(h, "CornerPost_%d_%d" % [int(sx * 10), int(sz * 10)], Vector3(sx, found_h + h_wall * 0.5, sz), Vector3(0.16, h_wall + 0.06, 0.16), bark_m, false)

	var win_y: float = found_h + minf(1.48, h_wall * 0.54)
	if side_w >= 1.25:
		WorldBuilder._spawn_framed_window(h, "WinFrontL", Vector3(front_x_l, win_y, d * 0.5 + 0.02), minf(1.10, side_w - 0.40), 1.02, 0.0, bark_m, glass_m)
		WorldBuilder._spawn_framed_window(h, "WinFrontR", Vector3(front_x_r, win_y, d * 0.5 + 0.02), minf(1.10, side_w - 0.40), 1.02, 0.0, bark_m, glass_m)
	WorldBuilder._spawn_framed_window(h, "WinSideL", Vector3(-w * 0.5 - 0.02, win_y, 0.0), minf(1.25, d * 0.28), 0.96, PI * 0.5, bark_m, glass_m)
	if v != 2:
		WorldBuilder._spawn_framed_window(h, "WinSideR", Vector3(w * 0.5 + 0.02, win_y, 0.0), minf(1.25, d * 0.28), 0.96, -PI * 0.5, bark_m, glass_m)

	# 5. Teras, Tangga/Ramp Landai, dan Atap Beragam per Tipe (v = 0..3)
	var roof_y: float = found_h + h_wall
	var porch_depth: float = 1.95 if (v == 1 or v == 2) else 1.55
	WorldBuilder._spawn_box(h, "PorchDeck", Vector3(0.0, found_h - 0.08, d * 0.5 + porch_depth * 0.5), Vector3(w + 0.28, 0.16, porch_depth), floor_m, true)
	WorldBuilder._spawn_walkable_ramp(
		h, "HouseEntryRamp",
		Vector3(0.0, -0.06, d * 0.5 + porch_depth + 1.05),
		Vector3(0.0, found_h + 0.02, d * 0.5 + porch_depth - 0.04),
		1.85
	)

	match v:
		0:
			# TIPE 0: Rumah Limasan Jawa (atap pelana tinggi + lisplang + kanopi teras depan + 4 tiang teras)
			var rl: MeshInstance3D = WorldBuilder._spawn_box(h, "RoofBack", Vector3(0.0, roof_y + 0.95, -d * 0.26), Vector3(w + 1.15, 0.20, d * 0.72), roof_m, false)
			rl.rotation_degrees.x = -26.0
			var rf: MeshInstance3D = WorldBuilder._spawn_box(h, "RoofFront", Vector3(0.0, roof_y + 0.95, d * 0.26), Vector3(w + 1.15, 0.20, d * 0.72), roof_m, false)
			rf.rotation_degrees.x = 26.0
			WorldBuilder._spawn_box(h, "RoofRidge", Vector3(0.0, roof_y + 1.72, 0.0), Vector3(w + 1.25, 0.22, 0.28), bark_m, false)
			var porch_roof: MeshInstance3D = WorldBuilder._spawn_box(h, "PorchCanopy", Vector3(0.0, roof_y + 0.12, d * 0.5 + porch_depth * 0.52), Vector3(w + 0.85, 0.14, porch_depth + 0.45), roof_m, false)
			porch_roof.rotation_degrees.x = 13.0
			for px: float in [-w * 0.46, -w * 0.16, w * 0.16, w * 0.46]:
				WorldBuilder._spawn_box(h, "PorchPost_%d" % int(px * 10), Vector3(px, found_h + h_wall * 0.48, d * 0.5 + porch_depth - 0.16), Vector3(0.14, h_wall * 0.96, 0.14), bark_m, true)
		1:
			# TIPE 1: Rumah Panggung Kayu Beranda + Pagar Kayu Kiri-Kanan + Atap Pelana Curam
			var rp_b: MeshInstance3D = WorldBuilder._spawn_box(h, "PanggungRoofB", Vector3(0.0, roof_y + 1.05, -d * 0.24), Vector3(w + 1.20, 0.20, d * 0.74), roof_m, false)
			rp_b.rotation_degrees.x = -28.0
			var rp_f: MeshInstance3D = WorldBuilder._spawn_box(h, "PanggungRoofF", Vector3(0.0, roof_y + 0.88, d * 0.38), Vector3(w + 1.20, 0.20, d * 0.98), roof_m, false)
			rp_f.rotation_degrees.x = 22.0
			WorldBuilder._spawn_box(h, "RoofRidge", Vector3(0.0, roof_y + 1.82, -0.08), Vector3(w + 1.28, 0.22, 0.28), bark_m, false)
			for px: float in [-w * 0.45, w * 0.45]:
				WorldBuilder._spawn_box(h, "StagePost_%d" % int(px * 10), Vector3(px, found_h + h_wall * 0.46, d * 0.5 + porch_depth - 0.14), Vector3(0.16, h_wall * 0.92, 0.16), bark_m, true)
			# Pagar beranda kiri & kanan (tengah terbuka untuk tangga masuk)
			var rail_w: float = maxf(0.8, (w - 2.1) * 0.5)
			WorldBuilder._spawn_box(h, "PorchRailL", Vector3(-(1.05 + rail_w * 0.5), found_h + 0.68, d * 0.5 + porch_depth - 0.14), Vector3(rail_w, 0.10, 0.10), wood_m, true)
			WorldBuilder._spawn_box(h, "PorchRailR", Vector3(1.05 + rail_w * 0.5, found_h + 0.68, d * 0.5 + porch_depth - 0.14), Vector3(rail_w, 0.10, 0.10), wood_m, true)
		2:
			# TIPE 2: Rumah Tembok Plester Berteras L + Atap Pelana Ganda (dengan pintu samping)
			var r2_b: MeshInstance3D = WorldBuilder._spawn_box(h, "WallHouseRoofB", Vector3(0.0, roof_y + 0.88, -d * 0.26), Vector3(w + 1.05, 0.22, d * 0.70), roof_m, false)
			r2_b.rotation_degrees.x = -23.0
			var r2_f: MeshInstance3D = WorldBuilder._spawn_box(h, "WallHouseRoofF", Vector3(0.0, roof_y + 0.82, d * 0.34), Vector3(w + 1.05, 0.22, d * 0.92), roof_m, false)
			r2_f.rotation_degrees.x = 20.0
			WorldBuilder._spawn_box(h, "RoofRidge", Vector3(0.0, roof_y + 1.58, 0.0), Vector3(w + 1.12, 0.24, 0.30), bark_m, false)
			# Kanopi kecil di atas pintu samping (+X)
			var side_canopy: MeshInstance3D = WorldBuilder._spawn_box(h, "SideDoorCanopy", Vector3(w * 0.5 + 0.52, found_h + door_h + 0.22, 0.0), Vector3(1.12, 0.10, 1.85), rust_m, false)
			side_canopy.rotation_degrees.z = -14.0
			for px: float in [-w * 0.44, -1.25, 1.25, w * 0.44]:
				WorldBuilder._spawn_box(h, "PorchCol_%d" % int(px * 10), Vector3(px, found_h + h_wall * 0.47, d * 0.5 + porch_depth - 0.16), Vector3(0.18, h_wall * 0.94, 0.18), wall_m, true)
		_:
			# TIPE 3: Rumah Kampung Atap Seng/Genteng Miring + Emperan Gudang/Bangku Samping
			var r3_b: MeshInstance3D = WorldBuilder._spawn_box(h, "KampungRoofB", Vector3(0.0, roof_y + 0.78, -d * 0.24), Vector3(w + 1.0, 0.15, d * 0.68), rust_m if is_abandoned else roof_m, false)
			r3_b.rotation_degrees.x = -21.0
			var r3_f: MeshInstance3D = WorldBuilder._spawn_box(h, "KampungRoofF", Vector3(0.0, roof_y + 0.70, d * 0.34), Vector3(w + 1.0, 0.15, d * 0.88), rust_m if is_abandoned else roof_m, false)
			r3_f.rotation_degrees.x = 18.0
			WorldBuilder._spawn_box(h, "RoofRidge", Vector3(0.0, roof_y + 1.44, 0.0), Vector3(w + 1.08, 0.18, 0.24), bark_m, false)
			# Emperan samping kiri dengan bangku kayu
			var eave_l: MeshInstance3D = WorldBuilder._spawn_box(h, "SideEaveL", Vector3(-w * 0.5 - 0.78, found_h + h_wall * 0.78, 0.0), Vector3(1.65, 0.12, d * 0.72), rust_m, false)
			eave_l.rotation_degrees.z = 16.0
			WorldBuilder._spawn_box(h, "SideBenchL", Vector3(-w * 0.5 - 0.56, found_h + 0.24, 0.0), Vector3(0.55, 0.44, minf(2.4, d * 0.45)), wood_m, true)
			for px: float in [-w * 0.44, w * 0.44]:
				WorldBuilder._spawn_box(h, "PorchPost_%d" % int(px * 10), Vector3(px, found_h + h_wall * 0.46, d * 0.5 + porch_depth - 0.16), Vector3(0.14, h_wall * 0.92, 0.14), bark_m, true)

	# 6. Interior Lengkap & Bersekat Ruangan (mirip Posko Sektor IV: Ruang Tamu + Sekat Kamar/Dapur)
	var interior_root: Node3D = Node3D.new()
	interior_root.name = "HouseInteriorProps"
	h.add_child(interior_root)

	# Dinding sekat dalam dengan bukaan lebar 1.25m menuju kamar belakang
	if d >= 5.2 and w >= 5.4:
		var part_z: float = -d * 0.08
		var part_w: float = maxf(1.2, w * 0.56)
		WorldBuilder._spawn_box(interior_root, "InnerPartitionWall", Vector3(-w * 0.5 + part_w * 0.5 + wt, found_h + h_wall * 0.5, part_z), Vector3(part_w, h_wall - 0.08, 0.12), wood_m, true)

	# Perabot Ruang Tamu & Kamar Belakang (menggunakan GLB + kotak kayu rapi)
	var bed_x: float = -w * 0.26
	var bed_z: float = -d * 0.28
	if not WorldBuilder._try_spawn_glb(interior_root, "res://assets/models/props_ch3/ch3_bamboo_bale_table.glb", Vector3(bed_x, found_h, bed_z), Vector3(1.04, 1.04, 1.04), 0.08 if v % 2 == 0 else -0.10):
		WorldBuilder._spawn_box(interior_root, "InnerDipan", Vector3(bed_x, found_h + 0.24, bed_z), Vector3(minf(1.70, w * 0.34), 0.44, minf(1.10, d * 0.28)), wood_m, true)
	WorldBuilder._spawn_invisible_collider(h, "InnerBedCol", Vector3(bed_x, found_h + 0.26, bed_z), Vector3(1.52, 0.52, 0.70))

	# Lemari kayu di sudut kanan belakang
	WorldBuilder._spawn_box(interior_root, "InnerWardrobe", Vector3(w * 0.34, found_h + 0.95, -d * 0.34), Vector3(1.10, 1.90, 0.55), bark_m, true)

	# Meja tamu & kursi rotan di area depan/tengah
	var table_x: float = w * 0.24 if v % 2 == 0 else -w * 0.24
	var table_z: float = d * 0.16
	WorldBuilder._spawn_box(interior_root, "InnerGuestTable", Vector3(table_x, found_h + 0.36, table_z), Vector3(0.95, 0.72, 0.65), wood_m, true)
	WorldBuilder._try_spawn_glb(interior_root, "res://assets/models/props_ch3/ch3_javanese_chair_rattan.glb", Vector3(table_x - (0.72 if table_x > 0.0 else -0.72), found_h, table_z), Vector3(1.02, 1.02, 1.02), -PI * 0.45 if table_x > 0.0 else PI * 0.45)

	# Bangku teras depan (agar rumah terasa hidup & manusiawi)
	WorldBuilder._spawn_box(interior_root, "PorchBench", Vector3(-w * 0.28, found_h + 0.24, d * 0.5 + porch_depth * 0.52), Vector3(minf(1.65, side_w - 0.15), 0.42, 0.46), wood_m, true)

	# Peti logistik / keranjang rumah tangga
	if v % 2 == 0:
		WorldBuilder._try_spawn_glb(interior_root, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(w * 0.30, found_h, -d * 0.04), Vector3(0.90, 0.90, 0.90), 0.25)
	else:
		WorldBuilder._try_spawn_glb(interior_root, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(-w * 0.32, found_h, d * 0.16), Vector3(0.84, 0.84, 0.84), -0.22)

	# Lampu teras & lampu plafon (menyala hangat jika rumah hidup, mati jika kosong/terbengkalai)
	var bulb_mat: StandardMaterial3D = StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(0.98, 0.90, 0.70) if not is_abandoned else Color(0.45, 0.44, 0.42)
	if not is_abandoned:
		bulb_mat.emission_enabled = true
		bulb_mat.emission = Color(1.0, 0.82, 0.50)
		bulb_mat.emission_energy_multiplier = 1.65
	WorldBuilder._spawn_box(interior_root, "PorchBulb", Vector3(0.0, found_h + door_h + 0.24, d * 0.5 + 0.22), Vector3(0.16, 0.16, 0.16), bulb_mat, false)
	WorldBuilder._spawn_box(interior_root, "InnerCeilingLamp", Vector3(0.0, found_h + h_wall - 0.16, 0.0), Vector3(0.24, 0.12, 0.24), bulb_mat, false)

	# 7. Culling & shadow hygiene ramah Android GLES3
	var cull_shell: float = 54.0 if is_abandoned else 72.0
	var cull_inner: float = 18.0 if is_abandoned else 24.0
	_apply_house_cull(interior_root, cull_inner, true)
	for ch_node: Node in h.get_children():
		if ch_node == interior_root:
			continue
		if ch_node.name.begins_with("VillageHouseDoor") or ch_node.name.begins_with("VillageHouseSideDoor"):
			_apply_house_cull(ch_node, 42.0, true)
			continue
		if ch_node is MeshInstance3D:
			var mi: MeshInstance3D = ch_node as MeshInstance3D
			var nm: String = mi.name
			if nm == "CeilingSlab" or nm == "Foundation" or nm == "PorchDeck" or nm.contains("Roof") or nm.begins_with("CornerPost"):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = cull_shell
			mi.visibility_range_end_margin = 5.0

	return h


static func _spawn_two_tone_wall(
	parent: Node3D,
	base_name: String,
	origin: Vector3,
	size: Vector3,
	split_h: float,
	lower_mat: Material,
	upper_mat: Material,
	two_tone: bool
) -> void:
	if not two_tone or lower_mat == upper_mat:
		WorldBuilder._spawn_box(parent, base_name, origin + Vector3(0.0, size.y * 0.5, 0.0), size, lower_mat, true)
		return
	var lh: float = clampf(split_h, 0.4, size.y - 0.4)
	var uh: float = size.y - lh
	WorldBuilder._spawn_box(parent, base_name + "_Lo", origin + Vector3(0.0, lh * 0.5, 0.0), Vector3(size.x, lh, size.z), lower_mat, true)
	WorldBuilder._spawn_box(parent, base_name + "_Hi", origin + Vector3(0.0, lh + uh * 0.5, 0.0), Vector3(size.x, uh, size.z), upper_mat, true)


static func _pick_house_wall_mat(base_mat: Material, variant: int, is_abandoned: bool) -> Material:
	var tints: Array[Color] = [
		Color(0.88, 0.85, 0.76), # Krem hangat
		Color(0.74, 0.60, 0.44), # Kayu jati terang
		Color(0.76, 0.83, 0.78), # Hijau pupus pedesaan
		Color(0.84, 0.77, 0.68), # Plester pasir hangat
	]
	var abandoned_tints: Array[Color] = [
		Color(0.62, 0.60, 0.54),
		Color(0.50, 0.42, 0.34),
		Color(0.54, 0.58, 0.55),
		Color(0.58, 0.54, 0.48),
	]
	var c: Color = abandoned_tints[variant] if is_abandoned else tints[variant]
	if base_mat is StandardMaterial3D:
		var dup: StandardMaterial3D = (base_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
		dup.albedo_color = c
		return dup
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = c
	sm.roughness = 0.88
	return sm


static func _make_window_glass_mat(is_abandoned: bool) -> StandardMaterial3D:
	var gm: StandardMaterial3D = StandardMaterial3D.new()
	gm.albedo_color = Color(0.18, 0.24, 0.28, 0.62) if is_abandoned else Color(0.52, 0.68, 0.78, 0.48)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.roughness = 0.16
	gm.metallic = 0.12
	return gm


static func _apply_house_cull(node: Node, max_dist: float, disable_shadow: bool) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.visibility_range_end = max_dist
		mi.visibility_range_end_margin = 3.0
		if disable_shadow:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_apply_house_cull(ch, max_dist, disable_shadow)
