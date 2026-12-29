class_name Ch4BengkelLokoBuilder
extends RefCounted

# Sub-Zona 4C (Bab 4 - Stasiun Loko Tua): Bengkel Lokomotif & Gudang Batu Bara (Utara-Barat)
# Bangunan bengkel bata tua dengan bunker batu bara, meja kerja mekanik, buku perawatan 1966, dan suplai P3K.


static func build(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ch4BengkelLokomotif"
	parent.add_child(root)

	var mat_brick: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_brick_aged.jpg",
		"res://assets/textures/ch4_depot_wall.png",
		Color(0.82, 0.76, 0.70), 0.92, 0.0, Vector3(2.4, 2.4, 2.4), true
	)
	var mat_floor: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_depot_floor.png",
		"res://assets/textures/ch4_tunnel_stone.png",
		Color(0.72, 0.70, 0.68), 0.86, 0.05, Vector3(2.8, 2.8, 2.8), true
	)
	var mat_iron: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_loco_iron_oil.jpg",
		"res://assets/textures/rusted_metal.png",
		Color(0.74, 0.70, 0.66), 0.70, 0.58, Vector3(2.0, 2.0, 2.0), true
	)
	var mat_mach: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_loco_machinery.png",
		"res://assets/textures/ch4_loco_iron_oil.jpg",
		Color(0.84, 0.82, 0.78), 0.68, 0.52, Vector3(1.5, 1.5, 1.5), true
	)
	var mat_stone: StandardMaterial3D = ChapterHelpers.make_material(
		"res://assets/textures/ch4_tunnel_stone.png",
		"res://assets/textures/mossy_boulder.png",
		Color(0.74, 0.74, 0.72), 0.94, 0.0, Vector3(2.4, 2.4, 2.4), true
	)

	# 1. GERBANG KEMBALI KE DEPO STASIUN LOKO TUA (0, 62)
	var gate_y: float = TerrainBuilder.height_at(0.0, 62.0, false)
	var gate: Node3D = Node3D.new()
	gate.name = "GerbangKembaliDepoBengkel"
	gate.position = Vector3(0.0, gate_y, 62.0)
	root.add_child(gate)
	ChapterHelpers.spawn_box(gate, "PostL", Vector3(-2.8, 1.85, 0.0), Vector3(0.45, 3.7, 0.45), mat_brick, true)
	ChapterHelpers.spawn_box(gate, "PostR", Vector3(2.8, 1.85, 0.0), Vector3(0.45, 3.7, 0.45), mat_brick, true)
	ChapterHelpers.spawn_box(gate, "Beam", Vector3(0.0, 3.55, 0.0), Vector3(6.2, 0.36, 0.44), mat_iron, false)
	_spawn_signboard(gate, "SignBackHub", Vector3(0.0, 3.55, -0.28), "JALAN KEMBALI\nDEPO STASIUN LOKO TUA", 180.0)
	ChapterHelpers.spawn_glb(gate, "GateLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(-2.4, 2.6, -0.35), Vector3.ZERO, Vector3(1.1, 1.1, 1.1))
	ChapterHelpers.spawn_local_light(gate, "GateLight", Vector3(-2.4, 2.4, -0.5), Color(1.0, 0.62, 0.28), 1.45, 14.0)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4ReturnHubFromBengkel",
		"Kembali ke Depo Stasiun Loko Tua",
		"ch4_return_hub_from_bengkel",
		Vector3(0.0, gate_y + 1.1, 61.2),
		Vector3(3.4, 2.2, 1.4),
		null,
		false,
		false
	)

	# 2. HALAMAN GUDANG BATU BARA DI DEPAN BENGKEL (GLB PBR)
	var coal_y: float = TerrainBuilder.height_at(-6.8, 18.0, false)
	ChapterHelpers.spawn_glb(root, "CoalBunkerOut", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(-6.8, coal_y, 18.0), Vector3(0.0, 28.0, 0.0), Vector3(1.2, 1.2, 1.2))
	var dr_y: float = TerrainBuilder.height_at(6.5, 10.0, false)
	ChapterHelpers.spawn_glb(root, "WorkshopDrumsOut", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(6.5, dr_y, 10.0), Vector3(0.0, -40.0, 0.0), Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(root, "WorkshopLorryOut", "res://assets/models/ch4/ch4_timber_lorry.glb", Vector3(-7.4, TerrainBuilder.height_at(-7.4, -8.0, false), -8.0), Vector3(0.0, 16.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(root, "WorkshopRainBarrel", "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(7.2, TerrainBuilder.height_at(7.2, -22.0, false), -22.0), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05)

	# 3. GEDUNG BENGKEL LOKOMOTIF (WALK-IN) di (0, -28)
	var shop_y: float = TerrainBuilder.height_at(0.0, -28.0, false)
	var shop: Node3D = Node3D.new()
	shop.name = "GedungBengkelLoko"
	shop.position = Vector3(0.0, shop_y, -28.0)
	root.add_child(shop)
	ChapterHelpers.spawn_box(shop, "ShopFloor", Vector3(0.0, 0.18, 0.0), Vector3(12.4, 0.36, 13.6), mat_floor, true)
	ChapterHelpers.spawn_box(shop, "WallL", Vector3(-6.0, 2.5, 0.0), Vector3(0.32, 4.8, 13.4), mat_brick, true)
	ChapterHelpers.spawn_box(shop, "WallR", Vector3(6.0, 2.5, 0.0), Vector3(0.32, 4.8, 13.4), mat_brick, true)
	ChapterHelpers.spawn_box(shop, "WallBack", Vector3(0.0, 2.5, -6.6), Vector3(12.2, 4.8, 0.32), mat_stone, true)
	ChapterHelpers.spawn_box(shop, "WallFrontL", Vector3(-4.0, 2.5, 6.6), Vector3(4.2, 4.8, 0.32), mat_brick, true)
	ChapterHelpers.spawn_box(shop, "WallFrontR", Vector3(4.0, 2.5, 6.6), Vector3(4.2, 4.8, 0.32), mat_brick, true)
	ChapterHelpers.spawn_box(shop, "FrontHeader", Vector3(0.0, 4.15, 6.6), Vector3(3.8, 1.5, 0.32), mat_iron, false)
	# Atap bengkel besi bergelombang + rangka boiler tua di sudut kiri
	ChapterHelpers.spawn_box(shop, "ShopRoof", Vector3(0.0, 5.05, 0.0), Vector3(13.2, 0.30, 14.4), mat_iron, false)
	ChapterHelpers.spawn_box(shop, "BoilerBlock", Vector3(-3.6, 1.45, -3.5), Vector3(2.8, 2.4, 3.6), mat_mach, true)
	_spawn_signboard(shop, "ShopSign", Vector3(0.0, 4.15, 6.84), "BENGKEL LOKOMOTIF\nDEPO WONO PETENG", 0.0)

	# Prop interior bengkel & jendela depo (GLB PBR)
	ChapterHelpers.spawn_glb(shop, "ShopWinL1", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(-6.18, 2.6, -2.0), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "ShopWinL2", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(-6.18, 2.6, 2.5), Vector3(0.0, 90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "ShopWinR1", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(6.18, 2.6, -2.0), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "ShopWinR2", "res://assets/models/ch4/ch4_depot_window.glb", Vector3(6.18, 2.6, 2.5), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "WorkbenchMain", "res://assets/models/props_ch4/ch4_depot_workbench.glb", Vector3(3.2, 0.36, -4.4), Vector3(0.0, -18.0, 0.0), Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(shop, "ShopChair", "res://assets/models/ch5/ch5_office_chair.glb", Vector3(2.4, 0.36, -2.8), Vector3(0.0, 155.0, 0.0), Vector3.ONE * 0.98)
	ChapterHelpers.spawn_glb(shop, "ShopLogbook", "res://assets/models/darma_logbook.glb", Vector3(3.65, 1.24, -4.25), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.12)
	ChapterHelpers.spawn_glb(shop, "ShopBattery", "res://assets/models/ch5/ch5_battery_pack.glb", Vector3(2.5, 1.24, -4.35), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.spawn_glb(shop, "ShopMug", "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(2.85, 1.24, -4.05), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(shop, "ShopCabinet", "res://assets/models/ch5/ch5_archive_cabinet.glb", Vector3(5.1, 0.36, -5.6), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "ShopNoticeBoard", "res://assets/models/props_ch1/ch1_notice_board_frame.glb", Vector3(5.82, 2.2, -3.5), Vector3(0.0, -90.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(shop, "ShopChainsaw", "res://assets/models/props_ch2/ch2_chainsaw_vintage.glb", Vector3(4.9, 0.36, -1.6), Vector3(0.0, -40.0, 0.0), Vector3.ONE * 1.0)
	ChapterHelpers.spawn_glb(shop, "ShopToolCrate", "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(4.8, 0.36, 4.4), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(shop, "ShopBrokenLantern", "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(-4.8, 0.36, 4.5), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 1.05)
	ChapterHelpers.spawn_glb(shop, "ShopJerrycan", "res://assets/models/fuel_jerrycan.glb", Vector3(-4.8, 0.36, 0.2), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.1)
	ChapterHelpers.spawn_glb(shop, "CoalBunkerIn", "res://assets/models/props_ch4/ch4_coal_bunker_shovel.glb", Vector3(-3.8, 0.36, 2.2), Vector3(0.0, 82.0, 0.0), Vector3(1.1, 1.1, 1.1))
	ChapterHelpers.spawn_glb(shop, "DrumsIn", "res://assets/models/props_ch4/ch4_oil_drum_cluster.glb", Vector3(4.1, 0.36, 1.8), Vector3(0.0, -55.0, 0.0), Vector3(1.08, 1.08, 1.08))
	ChapterHelpers.spawn_glb(shop, "ShopFolder", "res://assets/models/props_ch1/ch1_darma_folder_stack.glb", Vector3(3.2, 1.25, -4.4), Vector3(0.0, 12.0, 0.0), Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_glb(shop, "ShopLantern", "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 4.1, -1.8), Vector3.ZERO, Vector3(1.15, 1.15, 1.15))
	ChapterHelpers.spawn_local_light(shop, "ShopWarmLight", Vector3(0.0, 3.7, -1.8), Color(1.0, 0.58, 0.24), 1.85, 16.0)

	# 4. INTERACTABLES SUB-ZONA 4C: Buku Perawatan Lokomotif + Kotak P3K Bengkel
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4BengkelLogMekanik",
		"Baca Buku Perawatan Lokomotif & Jadwal 1966",
		"ch4_bengkel_log_mekanik",
		Vector3(3.2, shop_y + 1.35, -32.4),
		Vector3(1.8, 1.4, 1.6),
		null,
		true,
		false
	)
	ChapterHelpers.spawn_glb(shop, "MedCrate", "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-0.6, 0.36, -5.2), Vector3(0.0, 14.0, 0.0), Vector3(1.08, 1.08, 1.08))
	ChapterHelpers.spawn_glb(shop, "MedkitBox", "res://assets/models/ch5/ch5_medkit_box.glb", Vector3(-0.6, 1.06, -5.2), Vector3(0.0, -10.0, 0.0), Vector3.ONE * 1.15)
	ChapterHelpers.apply_prop_cull(shop, 60.0, 1.4, 26.0)
	ChapterHelpers.spawn_interactable(
		root,
		"Ch4BengkelMedCrate",
		"Ambil P3K & Baterai Cadangan di Bengkel",
		"ch4_bengkel_med_crate",
		Vector3(-0.6, shop_y + 1.0, -33.2),
		Vector3(1.6, 1.2, 1.6),
		null,
		true,
		false
	)

	ChapterHelpers.spawn_survival_pickup(root, "Ch4BengkelHoney", Vector3(6.8, TerrainBuilder.height_at(6.8, -14.0, false), -14.0), "honey", "Ambil Madu Hutan Tepi Bengkel", -0.4)
	ChapterHelpers.apply_prop_cull(root, 64.0, 1.2, 32.0)


static func _spawn_signboard(parent: Node3D, node_name: String, pos: Vector3, text: String, rot_y_deg: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.name = node_name
	lbl.text = text
	lbl.position = pos
	lbl.rotation_degrees.y = rot_y_deg
	lbl.font_size = 34
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.95, 0.89, 0.76)
	lbl.outline_modulate = Color(0.10, 0.08, 0.06)
	lbl.outline_size = 8
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	parent.add_child(lbl)
