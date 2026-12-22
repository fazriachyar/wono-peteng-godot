class_name MenuDioramaBuilder
extends RefCounted


static func build_lightning_bolt() -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = "MenuLightningBolt"
	var mat_bolt: StandardMaterial3D = StandardMaterial3D.new()
	mat_bolt.albedo_color = Color(0.92, 0.96, 1.0)
	mat_bolt.emission_enabled = true
	mat_bolt.emission = Color(0.78, 0.90, 1.0)
	mat_bolt.emission_energy_multiplier = 9.0
	mat_bolt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var segs: Array[Array] = [
		[Vector3(0.0, 14.0, 0.0), Vector3(-1.5, 9.2, 0.0), 0.24],
		[Vector3(-1.5, 9.2, 0.0), Vector3(0.9, 4.8, 0.0), 0.20],
		[Vector3(0.9, 4.8, 0.0), Vector3(-0.8, 0.4, 0.0), 0.16],
		[Vector3(-0.8, 0.4, 0.0), Vector3(0.5, -3.6, 0.0), 0.12],
		[Vector3(-1.5, 9.2, 0.0), Vector3(-4.0, 5.6, 0.0), 0.12],
		[Vector3(-4.0, 5.6, 0.0), Vector3(-5.2, 3.0, 0.0), 0.08],
		[Vector3(0.9, 4.8, 0.0), Vector3(3.3, 1.8, 0.0), 0.11],
	]
	for seg: Array in segs:
		var a: Vector3 = seg[0] as Vector3
		var b: Vector3 = seg[1] as Vector3
		var w: float = float(seg[2])
		var mid: Vector3 = (a + b) * 0.5
		var diff: Vector3 = b - a
		var length: float = diff.length()
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(w, length, w)
		mi.mesh = bm
		mi.material_override = mat_bolt
		mi.position = mid
		mi.rotation.z = -atan2(diff.x, diff.y)
		holder.add_child(mi)
	return holder
