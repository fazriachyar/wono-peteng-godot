class_name Ch2bPassageBuilder
extends RefCounted

# Chapter 2B: Jalur Jurang Kabut — Peta penghubung luas (260x260m) antara Gua Labirin (Bab 2)
# dan Desa Kosong Dukuh Sela (Bab 3).
# - Hutan pinus berliku (S-curve), gua keluar di selatan, pohon tumbang lengkung, gubuk patroli tua,
#   ceruk jamur panen, dan patok batu kuno.
# - Jurang kabut sangat dalam (y = -32m) dengan 5 lapis kabut melayang.
# - Jembatan gantung kayu lurus (model Blender suspension_bridge.glb + tekstur Gemini bridge_wood_planks.png)
#   yang bergoyang halus mengikuti angin jurang saat diseberangi.
# - Gapura Batu Dukuh Sela di utara sebagai pintu masuk langsung ke Chapter 3.


static func build(parent: Node3D) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "Ch2bPassageWorld"
	parent.add_child(root)

	var rock_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/cliff_rock_dark.png", Color(0.56, 0.58, 0.54), 0.94, 0.34)
	var moss_rock_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_boulder.png", Color(0.62, 0.68, 0.60), 0.93, 0.40)
	var concrete_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/ch2b_concrete_pillar.png", Color(0.54, 0.56, 0.53), 0.92, 0.36)
	var ravine_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/ch2b_ravine_floor.png", Color(0.46, 0.50, 0.46), 0.94, 0.14)
	var wood_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_wood_beam.png", Color(0.56, 0.50, 0.43), 0.88, 0.45)
	var bark_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/mossy_bark.png", Color(0.58, 0.56, 0.50), 0.94, 0.46)
	var roof_mat: StandardMaterial3D = _triplanar_mat("res://assets/textures/house_roof_tile.png", Color(0.54, 0.50, 0.45), 0.90, 0.44)
	var glow_amber: StandardMaterial3D = _emissive_mat(Color(1.0, 0.72, 0.32), 2.4)
	var glow_torch: StandardMaterial3D = _emissive_mat(Color(1.0, 0.55, 0.22), 2.8)

	var house_lights: Array[OmniLight3D] = []
	var mist_layers: Array[MeshInstance3D] = []

	# 1. Mulut Gua Labirin di selatan (z = 93.0, x = 0.0) — kontinuitas keluar dari Gua Bab 2
	var cave_y: float = TerrainBuilder.height_at(0.0, 93.0, false)
	_build_cave_exit_portal(root, Vector3(0.0, cave_y, 93.5), rock_mat, glow_amber, house_lights)

	# 2. Pohon Tumbang Lengkung Raksasa melintang di atas jalur berliku selatan (z = 64)
	var arch_z: float = 64.0
	var arch_x: float = TerrainBuilder.ch2b_trail_x(arch_z)
	var arch_y: float = TerrainBuilder.height_at(arch_x, arch_z, false)
	_build_fallen_trunk_arch(root, Vector3(arch_x, arch_y, arch_z), bark_mat, moss_rock_mat)

	# 3. Gubuk Patroli Tua & Penunjuk Arah di tikungan hutan selatan (z = 46)
	var sh_z: float = 46.0
	var sh_x: float = TerrainBuilder.ch2b_trail_x(sh_z) + 6.8
	var sh_y: float = TerrainBuilder.height_at(sh_x, sh_z, false)
	_build_old_shelter(root, Vector3(sh_x, sh_y, sh_z), wood_mat, roof_mat, glow_amber)

	# 4. Ceruk Jamur Hutan (Side Clearing di x = -18, z = 54) — 8 jamur panen untuk eksplorasi!
	_build_mushroom_hollow(root, moss_rock_mat, bark_mat)

	# 5. Patok Penunjuk & Lentera Emissive sepanjang jalur berliku selatan & utara
	var south_markers: Array[float] = [80.0, 71.0, 56.0, 42.0, 31.0, 22.5]
	for mz: float in south_markers:
		var mx: float = TerrainBuilder.ch2b_trail_x(mz) + (2.4 if int(mz) % 2 == 0 else -2.4)
		var my: float = TerrainBuilder.height_at(mx, mz, false)
		_build_trail_cairn_post(root, Vector3(mx, my, mz), moss_rock_mat, wood_mat, glow_amber)

	var north_markers: Array[float] = [-23.0, -34.0, -46.0, -58.0, -68.0]
	for mz_n: float in north_markers:
		var mx_n: float = TerrainBuilder.ch2b_trail_x(mz_n) + (2.5 if int(absf(mz_n)) % 2 == 0 else -2.5)
		var my_n: float = TerrainBuilder.height_at(mx_n, mz_n, false)
		_build_stone_boundary_marker(root, Vector3(mx_n, my_n, mz_n), moss_rock_mat, glow_torch)

	# 6. Papan Peringatan Jurang Kabut di bibir selatan jembatan
	var warn_y: float = TerrainBuilder.height_at(-4.2, 21.8, false)
	_build_chasm_warning_sign(root, Vector3(-4.2, warn_y, 21.8), wood_mat)

	# 7. Batu Tebing Dramatis mengapit bibir selatan & utara jurang + detail dasar jurang berbatu (Gemini)
	_build_chasm_rim_boulders(root, rock_mat, moss_rock_mat)
	_build_chasm_ravine_detail(root, ravine_mat, rock_mat, moss_rock_mat)

	# 8. Empat Lapisan Kabut Organik Bertekstur Awan di dalam Jurang (transparan lembut, tepi berbulu)
	var mist_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/textures/ch2b_mist_wisp.png"):
		mist_tex = ResourceLoader.load("res://assets/textures/ch2b_mist_wisp.png") as Texture2D
	var mist_heights: Array[float] = [-23.5, -17.0, -11.0, -5.8]
	var mist_alphas: Array[float] = [0.42, 0.30, 0.21, 0.13]
	var mist_scales: Array[Vector2] = [Vector2(180.0, 40.0), Vector2(165.0, 36.0), Vector2(150.0, 32.0), Vector2(138.0, 28.0)]
	for i: int in range(mist_heights.size()):
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "ChasmMistLayer_%d" % i
		var pm: PlaneMesh = PlaneMesh.new()
		pm.size = mist_scales[i]
		mi.mesh = pm
		mi.position = Vector3(0.0, mist_heights[i], (-1.5 if i % 2 == 0 else 1.5))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m_mat: StandardMaterial3D = StandardMaterial3D.new()
		m_mat.albedo_color = Color(0.24, 0.31, 0.38, mist_alphas[i])
		if mist_tex != null:
			m_mat.albedo_texture = mist_tex
			m_mat.uv1_scale = Vector3(1.8 + float(i) * 0.35, 1.1 + float(i) * 0.15, 1.0)
		m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		m_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mi.material_override = m_mat
		root.add_child(mi)
		mist_layers.append(mi)

	# 9. Jembatan Gantung Kayu Lurus & Bergoyang (Blender GLB + beton penyangga Gemini + AnimatableBody3D)
	var bridge_y: float = 2.2
	_build_bridge_concrete_piers(root, Vector3(0.0, bridge_y, 0.0), concrete_mat)
	var bridge_refs: Dictionary = _build_suspension_bridge(root, Vector3(0.0, bridge_y, 0.0), concrete_mat, glow_amber, house_lights)

	# 9b. Penampakan Siluet Korban di ujung utara Jembatan Jurang Kabut (lenyap saat Bima mendekat!)
	var ph2b_y: float = TerrainBuilder.height_at(0.0, -21.8, false)
	ChapterHelpers.spawn_phantom_npc(
		root, "PhantomBridgeApparition", "res://assets/models/npcs/npc_phantom_bridge.glb",
		Vector3(0.0, ph2b_y, -21.8), 0.0, "Zombie_Idle",
		"res://assets/audio/voices/voice_npc_phantom_bridge.ogg",
		"Bisikan dari Balik Kabut Jurang",
		"\"Jangan teruskan... jembatan ini bukan untuk yang hidup...\"",
		13.5
	)

	# 9c. Belukar Pakis Tropis 3-Plane & Batu Vulkanik Berlumut sepanjang Jalur Jurang Kabut (2 Draw Calls!)
	_build_ch2b_trail_foliage(root, moss_rock_mat)

	# 10. Gapura Batu Desa Kosong Dukuh Sela di ujung utara (z = -78.0, x = 0.0)
	var gate_y: float = TerrainBuilder.height_at(0.0, -78.0, false)
	_build_dukuh_sela_gapura(root, Vector3(0.0, gate_y, -78.0), moss_rock_mat, wood_mat, glow_torch, house_lights)

	var refs: Dictionary = {
		"bridge_sway_root": bridge_refs.get("sway_root", null),
		"bridge_deck_body": bridge_refs.get("deck_body", null),
		"bridge_base_pos": Vector3(0.0, bridge_y, 0.0),
		"mist_layers": mist_layers,
	}
	parent.set_meta("ch2b_refs", refs)
	return {"house_lights": house_lights, "guardian": null}


static func _build_suspension_bridge(parent: Node3D, origin: Vector3, concrete_mat: Material, glow_mat: StandardMaterial3D, house_lights: Array[OmniLight3D]) -> Dictionary:
	var sway_root: Node3D = Node3D.new()
	sway_root.name = "BridgeSwayRoot"
	sway_root.position = origin
	parent.add_child(sway_root)

	# Muat model jembatan gantung dari Blender headless (suspension_bridge.glb)
	var glb_path: String = "res://assets/models/suspension_bridge.glb"
	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = ResourceLoader.load(glb_path) as PackedScene
		if packed != null:
			var visual: Node3D = packed.instantiate() as Node3D
			if visual != null:
				visual.name = "BridgeVisual"
				sway_root.add_child(visual)
				_override_bridge_concrete_anchors(visual, concrete_mat)

	# AnimatableBody3D agar fisika karakter ikut bergoyang mulus bersama jembatan
	var deck_body: AnimatableBody3D = AnimatableBody3D.new()
	deck_body.name = "BridgeDeckBody"
	deck_body.sync_to_physics = true
	sway_root.add_child(deck_body)

	# 12 segmen lantai mengikuti kurva catenary (sag = 0.72m, span = 36m: z = -18..+18)
	var span: float = 36.0
	var half_span: float = 18.0
	var segs: int = 12
	var seg_len: float = span / float(segs)
	for i: int in range(segs):
		var z0: float = -half_span + float(i) * seg_len
		var z1: float = z0 + seg_len
		var zm: float = 0.5 * (z0 + z1)
		var u0: float = z0 / half_span
		var u1: float = z1 / half_span
		var y0: float = -0.72 * (1.0 - u0 * u0)
		var y1: float = -0.72 * (1.0 - u1 * u1)
		var ym: float = 0.5 * (y0 + y1)
		var dz: float = z1 - z0
		var dy: float = y1 - y0
		var actual_len: float = sqrt(dz * dz + dy * dy) + 0.08
		var pitch: float = atan2(dy, dz)

		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = Vector3(3.25, 0.16, actual_len)
		cs.shape = bs
		cs.position = Vector3(0.0, ym - 0.08, zm)
		cs.rotation.x = -pitch
		deck_body.add_child(cs)

	# Ramp transisi halus di kedua ujung jembatan (z = ±18..±20.5) agar langkah pemain tidak tersangkut
	for end_sign: float in [-1.0, 1.0]:
		var cs_end: CollisionShape3D = CollisionShape3D.new()
		var bs_end: BoxShape3D = BoxShape3D.new()
		bs_end.size = Vector3(3.4, 0.18, 2.8)
		cs_end.shape = bs_end
		cs_end.position = Vector3(0.0, -0.09, end_sign * 19.2)
		deck_body.add_child(cs_end)

	# Pagar tali pengaman tak terlihat di sisi kiri & kanan jembatan (mencegah jatuh karena glitch)
	for side_x: float in [-1.66, 1.66]:
		var cs_rail: CollisionShape3D = CollisionShape3D.new()
		var bs_rail: BoxShape3D = BoxShape3D.new()
		bs_rail.size = Vector3(0.18, 1.65, 37.6)
		cs_rail.shape = bs_rail
		cs_rail.position = Vector3(side_x, 0.55, 0.0)
		deck_body.add_child(cs_rail)


	return {"sway_root": sway_root, "deck_body": deck_body}


static func _build_cave_exit_portal(parent: Node3D, pos: Vector3, rock_mat: Material, glow_mat: Material, house_lights: Array[OmniLight3D]) -> void:
	var grp: Node3D = Node3D.new()
	grp.name = "CaveExitPortal"
	grp.position = pos
	parent.add_child(grp)
	# Mulut celah gua berbatu melengkung organik (~3.2m tinggi, selaras dengan cabang kanan gua Bab 2)
	var arch_stones: Array[Dictionary] = [
		{"n": "ArchLeftBase", "p": Vector3(-2.65, 1.15, 0.9), "s": Vector3(2.3, 2.5, 4.4), "r": Vector3(4.0, 8.0, -14.0), "c": true},
		{"n": "ArchRightBase", "p": Vector3(2.65, 1.15, 0.9), "s": Vector3(2.3, 2.5, 4.4), "r": Vector3(-3.0, -9.0, 13.0), "c": true},
		{"n": "ArchLeftShoulder", "p": Vector3(-1.95, 2.55, 0.7), "s": Vector3(2.1, 1.5, 4.0), "r": Vector3(6.0, 5.0, -34.0), "c": false},
		{"n": "ArchRightShoulder", "p": Vector3(1.95, 2.55, 0.7), "s": Vector3(2.1, 1.5, 4.0), "r": Vector3(-5.0, -6.0, 32.0), "c": false},
		{"n": "ArchCrownCenter", "p": Vector3(0.0, 3.25, 0.85), "s": Vector3(3.8, 1.35, 4.2), "r": Vector3(5.0, 4.0, -3.0), "c": false},
		{"n": "ArchCrownOverhangL", "p": Vector3(-1.05, 3.45, -0.55), "s": Vector3(2.2, 1.05, 2.1), "r": Vector3(12.0, -16.0, -18.0), "c": false},
		{"n": "ArchCrownOverhangR", "p": Vector3(1.15, 3.35, -0.45), "s": Vector3(2.0, 0.95, 1.9), "r": Vector3(-8.0, 19.0, 16.0), "c": false},
		{"n": "CaveBackSeal", "p": Vector3(0.0, 1.75, 3.45), "s": Vector3(5.4, 3.6, 1.4), "r": Vector3(0.0, 0.0, 0.0), "c": true},
	]
	for st: Dictionary in arch_stones:
		var b_rock: Node3D = _add_box(grp, str(st["n"]), st["p"] as Vector3, st["s"] as Vector3, rock_mat, bool(st["c"]))
		b_rock.rotation_degrees = st["r"] as Vector3
	# Penanda kain merah pudar Pak Darma di sisi mulut gua (kontinuitas dari ujung lorong kanan gua Bab 2)
	var stake_mat: StandardMaterial3D = StandardMaterial3D.new()
	stake_mat.albedo_color = Color(0.28, 0.19, 0.12)
	stake_mat.roughness = 0.90
	var cloth_mat: StandardMaterial3D = StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.58, 0.13, 0.11)
	cloth_mat.roughness = 0.88
	_add_box(grp, "DarmaExitStake", Vector3(2.25, 0.46, -1.25), Vector3(0.09, 0.92, 0.09), stake_mat, false)
	_add_box(grp, "DarmaExitRedCloth", Vector3(2.25, 0.78, -1.25), Vector3(0.24, 0.14, 0.12), cloth_mat, false)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(-4.2, 0.0, -1.6), Vector3(1.08, 1.08, 1.08), 0.32)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(4.2, 0.0, -1.6), Vector3(1.08, 1.08, 1.08), -0.32)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-2.2, 0.02, -1.2), Vector3(1.20, 1.20, 1.20), 0.25)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(3.1, 0.0, -2.4), Vector3(1.15, 1.15, 1.15), -0.4)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(2.0, 0.02, -0.9), Vector3(1.15, 1.15, 1.15), 0.85)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-5.4, 0.0, -0.6), Vector3(1.15, 1.15, 1.15), 0.4)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(5.4, 0.0, -0.8), Vector3(1.15, 1.15, 1.15), -0.5)
	ChapterHelpers.apply_prop_cull(grp, 62.0, 1.30, 30.0)


static func _build_fallen_trunk_arch(parent: Node3D, pos: Vector3, bark_mat: Material, rock_mat: Material) -> void:
	var grp: Node3D = Node3D.new()
	grp.name = "FallenTrunkArch"
	grp.position = pos
	parent.add_child(grp)
	# Batu penyangga kiri & kanan jalur
	_add_box(grp, "SupportRockL", Vector3(-3.8, 1.0, 0.2), Vector3(2.2, 2.4, 2.4), rock_mat, true)
	_add_box(grp, "SupportRockR", Vector3(3.8, 1.4, -0.3), Vector3(2.4, 3.1, 2.6), rock_mat, true)
	# Batang kayu raksasa melintang tinggi (ruang bebas ~2.8m di tengah jalur)
	var trunk: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.62
	cyl.height = 10.2
	cyl.radial_segments = 10
	trunk.mesh = cyl
	trunk.position = Vector3(0.0, 3.15, 0.0)
	trunk.rotation_degrees = Vector3(8.0, 12.0, 82.0)
	trunk.material_override = bark_mat
	grp.add_child(trunk)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(-4.4, 0.0, 1.4), Vector3(1.12, 1.12, 1.12), 0.5)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(4.6, 0.0, -1.4), Vector3(1.12, 1.12, 1.12), -0.6)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_buttress_stump.glb", Vector3(-5.2, 0.0, -1.2), Vector3(1.15, 1.15, 1.15), 0.35)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(2.8, 0.0, 1.3), Vector3(1.12, 1.12, 1.12), -0.25)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 2.55, 0.05), Vector3(1.10, 1.10, 1.10), 0.0)
	ChapterHelpers.apply_prop_cull(grp, 60.0, 1.30, 28.0)


static func _build_old_shelter(parent: Node3D, pos: Vector3, wood_mat: Material, roof_mat: Material, glow_mat: Material) -> void:
	var grp: Node3D = Node3D.new()
	grp.name = "OldPolhutShelter"
	grp.position = pos
	grp.rotation_degrees.y = -28.0
	parent.add_child(grp)
	# 4 tiang gubuk patroli tua
	for sx: float in [-1.5, 1.5]:
		for sz: float in [-1.2, 1.2]:
			_add_box(grp, "Post", Vector3(sx, 1.25, sz), Vector3(0.16, 2.6, 0.16), wood_mat, true)
	# Atap miring & bangku kayu
	var roof: Node3D = _add_box(grp, "Roof", Vector3(0.0, 2.68, 0.0), Vector3(3.7, 0.16, 3.1), roof_mat, false)
	roof.rotation_degrees.x = 12.0
	_add_box(grp, "Bench", Vector3(0.0, 0.48, -0.65), Vector3(2.5, 0.12, 0.58), wood_mat, true)
	# Papan petunjuk arah kayu (tiang ditaruh di belakang papan agar tidak memotong teks)
	_add_box(grp, "SignPost", Vector3(-2.1, 1.05, 1.32), Vector3(0.14, 2.2, 0.14), wood_mat, true)
	_add_box(grp, "SignBoard", Vector3(-2.1, 1.85, 1.43), Vector3(1.62, 0.44, 0.08), wood_mat, false)
	var lbl: Label3D = Label3D.new()
	lbl.text = "← DUKUH SELA 800m\n   JURANG KABUT"
	lbl.font_size = 24
	lbl.pixel_size = 0.005
	lbl.modulate = Color(0.95, 0.90, 0.78)
	lbl.position = Vector3(-2.1, 1.85, 1.485)
	grp.add_child(lbl)
	# Lentera badai besi & jejak istirahat Pak Darma di gubuk patroli tua (Blender GLB)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(1.2, 1.88, 1.0), Vector3(1.15, 1.15, 1.15), 0.0)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_polhut_field_pack.glb", Vector3(-0.72, 0.54, -0.62), Vector3(1.10, 1.10, 1.10), 0.35)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_darma_coffee_mug.glb", Vector3(0.62, 0.54, -0.58), Vector3(1.18, 1.18, 1.18), -0.4)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_darma_broken_lantern.glb", Vector3(0.45, 0.02, 0.55), Vector3(1.20, 1.20, 1.20), 1.15)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_campfire_kettle.glb", Vector3(-0.35, 0.02, 0.75), Vector3(1.08, 1.08, 1.08), 0.4)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(1.05, 0.0, -0.65), Vector3(0.95, 0.95, 0.95), -0.25)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/darma_logbook.glb", Vector3(0.05, 0.54, -0.62), Vector3(1.00, 1.00, 1.00), 0.22)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_rain_barrel.glb", Vector3(2.05, 0.0, -0.95), Vector3(1.02, 1.02, 1.02), 0.3)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_logger_meal_crate.glb", Vector3(-1.05, 0.0, 0.45), Vector3(0.96, 0.96, 0.96), 0.55)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/fuel_jerrycan.glb", Vector3(1.35, 0.0, 0.65), Vector3(1.05, 1.05, 1.05), -0.5)
	ChapterHelpers.apply_prop_cull(grp, 56.0, 1.25, 26.0)


static func _build_mushroom_hollow(parent: Node3D, rock_mat: Material, bark_mat: Material) -> void:
	var hollow_center: Vector2 = Vector2(-18.0, 54.0)
	var hy: float = TerrainBuilder.height_at(hollow_center.x, hollow_center.y, false)
	# Batang kayu lapuk & batu lumut PBR di ceruk jamur
	var hollow_grp: Node3D = Node3D.new()
	hollow_grp.name = "MushroomHollowProps"
	parent.add_child(hollow_grp)
	WorldBuilder._try_spawn_glb(hollow_grp, "res://assets/models/nature/nat_rotting_fallen_log.glb", Vector3(hollow_center.x - 2.6, hy, hollow_center.y + 1.4), Vector3(1.15, 1.15, 1.15), 0.45)
	WorldBuilder._try_spawn_glb(hollow_grp, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(hollow_center.x + 3.0, hy, hollow_center.y - 1.8), Vector3(1.18, 1.18, 1.18), -0.55)
	WorldBuilder._try_spawn_glb(hollow_grp, "res://assets/models/nature/nat_buttress_stump.glb", Vector3(hollow_center.x - 3.6, hy, hollow_center.y - 2.2), Vector3(1.12, 1.12, 1.12), 0.8)
	WorldBuilder._try_spawn_glb(hollow_grp, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(hollow_center.x + 2.6, hy, hollow_center.y + 2.2), Vector3(1.10, 1.10, 1.10), -0.3)
	ChapterHelpers.apply_prop_cull(hollow_grp, 48.0, 1.20, 24.0)

	var cap_mat: StandardMaterial3D = StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.76, 0.56, 0.36)
	cap_mat.roughness = 0.72
	var stem_mat: StandardMaterial3D = StandardMaterial3D.new()
	stem_mat.albedo_color = Color(0.88, 0.84, 0.74)
	stem_mat.roughness = 0.85

	var offsets: Array[Vector2] = [
		Vector2(-1.4, -0.8), Vector2(0.4, -1.6), Vector2(1.8, 0.2), Vector2(-0.5, 1.5),
		Vector2(-2.2, 0.9), Vector2(1.2, 1.9), Vector2(-3.1, -1.2), Vector2(2.4, -0.9),
	]
	for i: int in range(offsets.size()):
		var mx: float = hollow_center.x + offsets[i].x
		var mz: float = hollow_center.y + offsets[i].y
		var my: float = TerrainBuilder.height_at(mx, mz, false)
		var m_node: Interactable = Interactable.new()
		m_node.name = "Ch2bMushroom_%d" % i
		m_node.position = Vector3(mx, my, mz)
		m_node.action_id = "forage_mushroom"
		m_node.prompt_label = "Petik Jamur Hutan"
		m_node.interact_radius = 2.6
		m_node.one_shot = true
		m_node.disappear_on_use = true
		var m_cs: CollisionShape3D = CollisionShape3D.new()
		var m_box: BoxShape3D = BoxShape3D.new()
		m_box.size = Vector3(0.65, 0.55, 0.65)
		m_cs.shape = m_box
		m_cs.position = Vector3(0.0, 0.25, 0.0)
		m_node.add_child(m_cs)
		parent.add_child(m_node)

		var stem: MeshInstance3D = MeshInstance3D.new()
		var sc: CylinderMesh = CylinderMesh.new()
		sc.top_radius = 0.04
		sc.bottom_radius = 0.055
		sc.height = 0.22
		sc.radial_segments = 6
		stem.mesh = sc
		stem.position = Vector3(0.0, 0.11, 0.0)
		stem.material_override = stem_mat
		m_node.add_child(stem)

		var cap: MeshInstance3D = MeshInstance3D.new()
		var cs: SphereMesh = SphereMesh.new()
		cs.radius = 0.15
		cs.height = 0.14
		cs.radial_segments = 8
		cs.rings = 4
		cap.mesh = cs
		cap.position = Vector3(0.0, 0.23, 0.0)
		cap.material_override = cap_mat
		m_node.add_child(cap)
		ChapterHelpers.apply_prop_cull(m_node, 34.0, 0.85, 28.0)


static func _build_trail_cairn_post(parent: Node3D, pos: Vector3, rock_mat: Material, wood_mat: Material, glow_mat: Material) -> void:
	var grp: Node3D = Node3D.new()
	grp.position = pos
	parent.add_child(grp)
	_add_box(grp, "CairnBase", Vector3(0.0, 0.22, 0.0), Vector3(0.75, 0.45, 0.75), rock_mat, false)
	_add_box(grp, "Post", Vector3(0.0, 0.95, 0.0), Vector3(0.14, 1.65, 0.14), wood_mat, true)
	if not WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.0, 1.76, 0.0), Vector3(1.05, 1.05, 1.05), 0.0):
		var bulb: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.08
		sm.height = 0.16
		bulb.mesh = sm
		bulb.position = Vector3(0.0, 1.82, 0.0)
		bulb.material_override = glow_mat
		grp.add_child(bulb)
	ChapterHelpers.apply_prop_cull(grp, 50.0, 1.25, 24.0)


static func _build_stone_boundary_marker(parent: Node3D, pos: Vector3, rock_mat: Material, glow_mat: Material) -> void:
	var grp: Node3D = Node3D.new()
	grp.position = pos
	parent.add_child(grp)
	_add_box(grp, "PatokBase", Vector3(0.0, 0.35, 0.0), Vector3(0.68, 0.72, 0.68), rock_mat, true)
	_add_box(grp, "PatokTop", Vector3(0.0, 0.98, 0.0), Vector3(0.46, 0.65, 0.46), rock_mat, false)
	var flame: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.075
	sm.height = 0.18
	flame.mesh = sm
	flame.position = Vector3(0.0, 1.40, 0.0)
	flame.material_override = glow_mat
	grp.add_child(flame)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(0.55, 0.02, 0.42), Vector3(1.05, 1.05, 1.05), 0.35)
	ChapterHelpers.apply_prop_cull(grp, 50.0, 1.25, 24.0)


static func _build_chasm_warning_sign(parent: Node3D, pos: Vector3, wood_mat: Material) -> void:
	var grp: Node3D = Node3D.new()
	grp.name = "ChasmWarningSign"
	grp.position = pos
	grp.rotation_degrees.y = 14.0
	parent.add_child(grp)
	# Dua tiang penyangga kayu tua di belakang papan agar tidak memotong permukaan teks peringatan
	_add_box(grp, "PostL", Vector3(-0.68, 1.05, -0.09), Vector3(0.13, 2.2, 0.13), wood_mat, true)
	_add_box(grp, "PostR", Vector3(0.68, 1.05, -0.09), Vector3(0.13, 2.2, 0.13), wood_mat, true)
	_add_box(grp, "BoardBacking", Vector3(0.0, 1.82, 0.02), Vector3(1.88, 0.96, 0.09), wood_mat, false)
	if ResourceLoader.exists("res://assets/textures/ch2b_chasm_warning_sign.png"):
		var sign_mat: StandardMaterial3D = StandardMaterial3D.new()
		sign_mat.albedo_texture = ResourceLoader.load("res://assets/textures/ch2b_chasm_warning_sign.png") as Texture2D
		sign_mat.roughness = 0.88
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(1.80, 0.90)
		var q_mi: MeshInstance3D = MeshInstance3D.new()
		q_mi.name = "WarningSignFace"
		q_mi.mesh = qm
		q_mi.position = Vector3(0.0, 1.82, 0.075)
		q_mi.material_override = sign_mat
		grp.add_child(q_mi)
	else:
		var lbl: Label3D = Label3D.new()
		lbl.text = "AWAS JURANG KABUT!\nJEMBATAN GANTUNG TUA\nSEBERANGI PELAN-PELAN"
		lbl.font_size = 22
		lbl.pixel_size = 0.0046
		lbl.modulate = Color(0.98, 0.84, 0.56)
		lbl.position = Vector3(0.0, 1.82, 0.08)
		grp.add_child(lbl)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_twig_totem.glb", Vector3(-1.25, 0.0, 0.35), Vector3(1.15, 1.15, 1.15), 0.4)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2b_hanging_storm_lantern.glb", Vector3(0.75, 1.72, 0.14), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_wooden_tool_crate.glb", Vector3(1.35, 0.0, -0.35), Vector3(0.95, 0.95, 0.95), -0.3)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_b.glb", Vector3(-2.1, 0.0, -0.6), Vector3(1.05, 1.05, 1.05), 0.5)
	ChapterHelpers.apply_prop_cull(grp, 50.0, 1.20, 24.0)


static func _build_chasm_rim_boulders(parent: Node3D, rock_mat: Material, moss_mat: Material) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202689
	for rim_z: float in [19.8, -19.8]:
		for i: int in range(14):
			var side: float = -1.0 if (i % 2 == 0) else 1.0
			var bx: float = side * rng.randf_range(4.2, 34.0)
			var bz: float = rim_z + rng.randf_range(-1.6, 1.6)
			var by: float = TerrainBuilder.height_at(bx, bz, false)
			var sz: Vector3 = Vector3(rng.randf_range(1.6, 3.6), rng.randf_range(1.1, 2.8), rng.randf_range(1.5, 3.2))
			var mat_use: Material = rock_mat if (i % 3 != 0) else moss_mat
			var b: Node3D = _add_box(parent, "RimBoulder", Vector3(bx, by + sz.y * 0.25, bz), sz, mat_use, true)
			b.rotation_degrees = Vector3(rng.randf_range(-12.0, 12.0), rng.randf_range(0.0, 360.0), rng.randf_range(-12.0, 12.0))
			ChapterHelpers.apply_prop_cull(b, 64.0, 1.8, 40.0)


static func _build_dukuh_sela_gapura(parent: Node3D, pos: Vector3, rock_mat: Material, wood_mat: Material, glow_mat: Material, house_lights: Array[OmniLight3D]) -> void:
	var grp: Node3D = Node3D.new()
	grp.name = "GapuraDukuhSela"
	grp.position = pos
	parent.add_child(grp)
	# Dua pilar gapura batu candi-desa berlumut
	for sx: float in [-2.6, 2.6]:
		_add_box(grp, "PillarBase", Vector3(sx, 0.85, 0.0), Vector3(1.55, 1.75, 1.55), rock_mat, true)
		_add_box(grp, "PillarMid", Vector3(sx, 2.45, 0.0), Vector3(1.18, 1.60, 1.18), rock_mat, true)
		_add_box(grp, "PillarCap", Vector3(sx, 3.55, 0.0), Vector3(1.42, 0.55, 1.42), rock_mat, false)
		var torch: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.11
		sm.height = 0.24
		torch.mesh = sm
		torch.position = Vector3(sx, 3.98, 0.0)
		torch.material_override = glow_mat
		grp.add_child(torch)
	# Palang kayu nama desa
	_add_box(grp, "NameBeam", Vector3(0.0, 3.35, 0.0), Vector3(6.4, 0.55, 0.24), wood_mat, false)
	var lbl: Label3D = Label3D.new()
	lbl.text = "DUKUH SELA"
	lbl.font_size = 44
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.95, 0.88, 0.72)
	lbl.position = Vector3(0.0, 3.35, 0.16)
	grp.add_child(lbl)


	# Interactable pintu masuk Chapter 3 (Dukuh Sela) — lengkap dengan prompt_label & CollisionShape3D
	var enter_node: Interactable = Interactable.new()
	enter_node.name = "EnterDukuhSelaGate"
	enter_node.position = Vector3(0.0, 1.5, 0.8)
	enter_node.action_id = "ch2b_enter_dukuh_sela"
	enter_node.prompt_label = "Masuk Desa Kosong Dukuh Sela"
	enter_node.interact_radius = 5.5
	enter_node.one_shot = false
	enter_node.disappear_on_use = false
	var gate_cs: CollisionShape3D = CollisionShape3D.new()
	var gate_box: BoxShape3D = BoxShape3D.new()
	gate_box.size = Vector3(5.8, 3.6, 2.8)
	gate_cs.shape = gate_box
	enter_node.add_child(gate_cs)
	grp.add_child(enter_node)
	# Pengapit keramat & sesajen di kaki Gapura Dukuh Sela (Blender GLB)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(-4.1, 0.0, 1.25), Vector3(1.10, 1.10, 1.10), 0.32)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch2/ch2_cave_stone_shrine.glb", Vector3(4.1, 0.0, 1.25), Vector3(1.10, 1.10, 1.10), -0.32)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(-2.6, 0.02, 1.35), Vector3(1.30, 1.30, 1.30), 0.25)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch1/ch1_ritual_offering.glb", Vector3(2.6, 0.02, 1.35), Vector3(1.30, 1.30, 1.30), -0.35)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-3.8, 0.0, 2.4), Vector3(1.02, 1.02, 1.02), 0.35)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(3.8, 0.0, 2.4), Vector3(1.02, 1.02, 1.02), -0.35)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(-5.4, 0.0, 0.8), Vector3(1.05, 1.05, 1.05), 0.0)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch7/ch7_ceremonial_banner_pole.glb", Vector3(5.4, 0.0, 0.8), Vector3(1.05, 1.05, 1.05), PI)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-2.6, 2.6, 0.82), Vector3(1.10, 1.10, 1.10), 0.0)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(2.6, 2.6, 0.82), Vector3(1.10, 1.10, 1.10), 0.0)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch3/ch3_wooden_kentongan.glb", Vector3(-4.8, 0.0, 2.2), Vector3(1.05, 1.05, 1.05), 0.45)
	WorldBuilder._try_spawn_glb(grp, "res://assets/models/nature/nat_mossy_boulder_a.glb", Vector3(6.2, 0.0, 2.0), Vector3(1.12, 1.12, 1.12), -0.4)
	ChapterHelpers.apply_prop_cull(grp, 66.0, 1.30, 30.0)


static func _override_bridge_concrete_anchors(node: Node, concrete_mat: Material) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.name.contains("StoneAnchor") or mi.name.contains("Anchor"):
			mi.material_override = concrete_mat
	for child: Node in node.get_children():
		_override_bridge_concrete_anchors(child, concrete_mat)


static func _build_bridge_concrete_piers(parent: Node3D, origin: Vector3, concrete_mat: Material) -> void:
	# Pondasi & pilar beton penyangga jembatan gantung berlumut (tekstur Gemini) menancap ke dinding jurang
	var grp: Node3D = Node3D.new()
	grp.name = "BridgeConcretePiers"
	grp.position = origin
	parent.add_child(grp)
	for end_sign: float in [-1.0, 1.0]:
		var z_anchor: float = end_sign * 19.3
		# Balok kepala abutment beton di bawah ujung lantai jembatan
		_add_box(grp, "AbutmentCap", Vector3(0.0, -0.75, z_anchor), Vector3(4.9, 1.4, 2.5), concrete_mat, false)
		# Dua pilar beton vertikal masif menancap ke tebing jurang (-14m)
		for sx: float in [-1.85, 1.85]:
			_add_box(grp, "ConcretePier", Vector3(sx, -7.2, z_anchor), Vector3(1.15, 12.6, 1.45), concrete_mat, false)
			# Blok penahan kabel utama di kiri & kanan pintu jembatan
			_add_box(grp, "CableAnchorBlock", Vector3(sx * 1.12, 0.55, z_anchor + end_sign * 1.15), Vector3(1.1, 1.35, 1.35), concrete_mat, true)
		# Dinding beton penahan tanah di belakang abutment + prop pengapit pintu jembatan
		_add_box(grp, "RetainingWall", Vector3(0.0, -4.4, z_anchor + end_sign * 0.7), Vector3(5.6, 8.2, 1.2), concrete_mat, false)
		var z_entry: float = z_anchor + end_sign * 1.5
		WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(-2.65, -0.10, z_entry), Vector3(0.95, 0.95, 0.95), 0.3 * end_sign)
		WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch6/ch6_swamp_brazier_stand.glb", Vector3(2.65, -0.10, z_entry), Vector3(0.95, 0.95, 0.95), -0.3 * end_sign)
		WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(-2.05, 1.25, z_anchor + end_sign * 1.15), Vector3(1.05, 1.05, 1.05), 0.0 if end_sign > 0.0 else PI)
		WorldBuilder._try_spawn_glb(grp, "res://assets/models/props_ch3/ch3_ward_talisman_bundle.glb", Vector3(2.05, 1.25, z_anchor + end_sign * 1.15), Vector3(1.05, 1.05, 1.05), 0.0 if end_sign > 0.0 else PI)
	ChapterHelpers.apply_prop_cull(grp, 74.0, 1.40, 34.0)


static func _build_chasm_ravine_detail(parent: Node3D, ravine_mat: Material, rock_mat: Material, moss_mat: Material) -> void:
	# Dasar jurang berbatu vulkanik berlumut + tebing bertingkat di bawah jembatan (tekstur Gemini)
	var grp: Node3D = Node3D.new()
	grp.name = "ChasmRavineDetail"
	parent.add_child(grp)

	# Lantai dasar jurang berbatu (sedikit di atas y=-32m agar bebas z-fighting & kaya detail saat dilihat dari jembatan)
	var floor_mi: MeshInstance3D = MeshInstance3D.new()
	floor_mi.name = "RavineFloorMesh"
	var floor_pm: PlaneMesh = PlaneMesh.new()
	floor_pm.size = Vector2(185.0, 40.0)
	floor_mi.mesh = floor_pm
	floor_mi.position = Vector3(0.0, -29.6, 0.0)
	floor_mi.material_override = ravine_mat
	grp.add_child(floor_mi)

	# Tonjolan batu dasar sungai kering & teras tebing bertingkat di dinding selatan/utara jurang
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2026100
	for i: int in range(28):
		var bx: float = rng.randf_range(-42.0, 42.0)
		var bz: float = rng.randf_range(-13.5, 13.5)
		var sz: Vector3 = Vector3(rng.randf_range(2.8, 7.2), rng.randf_range(2.2, 6.5), rng.randf_range(2.6, 6.2))
		var mat_use: Material = ravine_mat if (i % 2 == 0) else moss_mat
		var rock: Node3D = _add_box(grp, "RavineBoulder_%d" % i, Vector3(bx, -29.8 + sz.y * 0.42, bz), sz, mat_use, false)
		rock.rotation_degrees = Vector3(rng.randf_range(-14.0, 14.0), rng.randf_range(0.0, 360.0), rng.randf_range(-14.0, 14.0))
		ChapterHelpers.apply_prop_cull(rock, 78.0, 99.0, 78.0)

	# Teras dinding tebing curam di bawah bibir selatan & utara jembatan agar kedalaman jurang terasa nyata
	for wall_sign: float in [-1.0, 1.0]:
		for j: int in range(18):
			var lx: float = rng.randf_range(-38.0, 38.0)
			var ly: float = rng.randf_range(-24.0, -4.5)
			var lz: float = wall_sign * rng.randf_range(14.0, 18.8)
			var lsz: Vector3 = Vector3(rng.randf_range(3.8, 9.5), rng.randf_range(2.4, 5.8), rng.randf_range(2.6, 5.2))
			var lmat: Material = ravine_mat if (j % 3 == 0) else (rock_mat if (j % 3 == 1) else moss_mat)
			var ledge: Node3D = _add_box(grp, "CliffLedge", Vector3(lx, ly, lz), lsz, lmat, false)
			ledge.rotation_degrees = Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(-20.0, 20.0), rng.randf_range(-10.0, 10.0))
			ChapterHelpers.apply_prop_cull(ledge, 78.0, 99.0, 78.0)


static func _add_box(parent: Node3D, node_name: String, pos: Vector3, sz: Vector3, mat: Material, with_col: bool) -> Node3D:
	var holder: Node3D
	if with_col:
		var sb: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		sb.add_child(cs)
		holder = sb
	else:
		holder = Node3D.new()
	holder.name = node_name
	holder.position = pos
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	holder.add_child(mi)
	parent.add_child(holder)
	return holder


static func _triplanar_mat(tex_path: String, tint: Color, rough: float, uv_scale: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = ResourceLoader.load(tex_path) as Texture2D
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
		var nrm_path: String = tex_path.get_basename() + "_normal.png"
		if ResourceLoader.exists(nrm_path):
			mat.normal_enabled = true
			mat.normal_scale = 0.88
			mat.normal_texture = ResourceLoader.load(nrm_path) as Texture2D
		if not GameManager.gfx_low_fx:
			var orm_path: String = tex_path.get_basename() + "_orm.png"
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
		WorldBuilder.apply_macro_detail_if_broad(mat, tex_path)
		WorldBuilder.register_wettable_mat(mat, tex_path)
	return mat


static func _emissive_mat(col: Color, energy: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = energy
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

static func _build_ch2b_trail_foliage(parent: Node3D, rock_mat: StandardMaterial3D) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 22891
	var is_low: bool = GameManager.quality_low or GameManager.gfx_low_fx

	# 1) MultiMesh Pakis Tropis 3-Plane di tepi jalur selatan & utara jurang
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a_deg: float in [0.0, 60.0, 120.0]:
		var b: Basis = Basis(Vector3.UP, deg_to_rad(a_deg))
		var p0: Vector3 = b * Vector3(-0.82, 0.0, 0.0)
		var p1: Vector3 = b * Vector3(0.82, 0.0, 0.0)
		var p2: Vector3 = b * Vector3(0.72, 1.24, 0.10)
		var p3: Vector3 = b * Vector3(-0.72, 1.24, -0.10)
		st.set_uv(Vector2(0, 1)); st.add_vertex(p0)
		st.set_uv(Vector2(1, 1)); st.add_vertex(p1)
		st.set_uv(Vector2(1, 0)); st.add_vertex(p2)
		st.set_uv(Vector2(0, 1)); st.add_vertex(p0)
		st.set_uv(Vector2(1, 0)); st.add_vertex(p2)
		st.set_uv(Vector2(0, 0)); st.add_vertex(p3)
	st.generate_normals()
	var f_mat: StandardMaterial3D = StandardMaterial3D.new()
	f_mat.albedo_color = Color(0.32, 0.38, 0.28)
	f_mat.roughness = 0.94
	f_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var f_tex_path: String = "res://assets/textures/tropical_fern_bush_alpha.png" if ResourceLoader.exists("res://assets/textures/tropical_fern_bush_alpha.png") else "res://assets/textures/jungle_leaf_alpha.png"
	if ResourceLoader.exists(f_tex_path):
		f_mat.albedo_texture = ResourceLoader.load(f_tex_path) as Texture2D
		f_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		f_mat.alpha_scissor_threshold = 0.36

	var fern_xforms: Array[Transform3D] = []
	var f_target: int = 85 if is_low else 150
	for fi: int in range(f_target):
		var is_south: bool = (fi % 2 == 0)
		var fz: float = rng.randf_range(22.5, 90.0) if is_south else rng.randf_range(-75.5, -22.5)
		var side_f: float = -1.0 if (rng.randf() < 0.5) else 1.0
		var fx: float = TerrainBuilder.ch2b_trail_x(fz) + side_f * rng.randf_range(2.6, 11.5)
		var fy: float = TerrainBuilder.height_at(fx, fz, false)
		var fsc: float = rng.randf_range(0.85, 1.65)
		var fb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(fsc, fsc * rng.randf_range(0.82, 1.18), fsc))
		fern_xforms.append(Transform3D(fb, Vector3(fx, fy - 0.10, fz)))
	var f_mm: MultiMesh = MultiMesh.new()
	f_mm.transform_format = MultiMesh.TRANSFORM_3D
	f_mm.mesh = st.commit()
	f_mm.instance_count = fern_xforms.size()
	for i: int in range(fern_xforms.size()):
		f_mm.set_instance_transform(i, fern_xforms[i])
	var f_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	f_mmi.name = "Ch2BFernUndergrowthMM"
	f_mmi.multimesh = f_mm
	f_mmi.material_override = f_mat
	f_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f_mmi.visibility_range_end = 52.0
	parent.add_child(f_mmi)

	# 2) MultiMesh Batu Vulkanik Berlumut di tepi jalur jurang (1 Draw Call)
	var rst: SurfaceTool = SurfaceTool.new()
	rst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_pts: Array[Vector3] = []
	var r_uvs: Array[Vector2] = []
	for rr: int in range(6):
		var rv: float = float(rr) / 5.0
		var rphi: float = rv * PI
		for rs: int in range(9):
			var ru: float = float(rs) / 8.0
			var rth: float = ru * TAU
			var rdisp: float = 0.85 + 0.14 * sin(rth * 2.0 + rphi * 3.0) + 0.09 * cos(rth * 3.0 - rphi * 2.0)
			r_pts.append(Vector3(sin(rphi) * cos(rth) * rdisp, cos(rphi) * rdisp * 0.68 + 0.25, sin(rphi) * sin(rth) * rdisp))
			r_uvs.append(Vector2(ru * 2.0, rv * 2.0))
	for rr2: int in range(5):
		for rs2: int in range(8):
			var i0: int = rr2 * 9 + rs2
			var i1: int = i0 + 1
			var i2: int = i0 + 9
			var i3: int = i2 + 1
			rst.set_uv(r_uvs[i0]); rst.add_vertex(r_pts[i0])
			rst.set_uv(r_uvs[i1]); rst.add_vertex(r_pts[i1])
			rst.set_uv(r_uvs[i2]); rst.add_vertex(r_pts[i2])
			rst.set_uv(r_uvs[i1]); rst.add_vertex(r_pts[i1])
			rst.set_uv(r_uvs[i3]); rst.add_vertex(r_pts[i3])
			rst.set_uv(r_uvs[i2]); rst.add_vertex(r_pts[i2])
	rst.generate_normals()
	var b_xforms: Array[Transform3D] = []
	var b_target: int = 28 if is_low else 48
	for bi: int in range(b_target):
		var is_s: bool = (bi % 2 == 0)
		var bz: float = rng.randf_range(22.5, 88.0) if is_s else rng.randf_range(-74.0, -22.5)
		var side_b: float = -1.0 if (rng.randf() < 0.5) else 1.0
		var bx: float = TerrainBuilder.ch2b_trail_x(bz) + side_b * rng.randf_range(3.0, 12.0)
		var by: float = TerrainBuilder.height_at(bx, bz, false)
		var bb: Basis = Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(rng.randf_range(0.55, 1.45), rng.randf_range(0.35, 0.90), rng.randf_range(0.55, 1.35)))
		b_xforms.append(Transform3D(bb, Vector3(bx, by - 0.14, bz)))
	var b_mm: MultiMesh = MultiMesh.new()
	b_mm.transform_format = MultiMesh.TRANSFORM_3D
	b_mm.mesh = rst.commit()
	b_mm.instance_count = b_xforms.size()
	for bi2: int in range(b_xforms.size()):
		b_mm.set_instance_transform(bi2, b_xforms[bi2])
	var b_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	b_mmi.name = "Ch2BMossyBouldersMM"
	b_mmi.multimesh = b_mm
	b_mmi.material_override = rock_mat
	b_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b_mmi.visibility_range_end = 56.0
	parent.add_child(b_mmi)

