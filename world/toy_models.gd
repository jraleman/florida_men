extends RefCounted

## Original low-poly toy geometry, reused by play, setup, shop, gallery and shares.

const Detail = preload("res://scripts/miniature_detail.gd")
const BONE := Color("fff0cb")
const INK := Color("263c43")

static var _materials: Dictionary = {}


## Factory roots stand on y=0 and face -Z unless the prop is side-on.
static func create(
	kind: String, color: Color = Color("4da3ff"),
	hat: String = "fm_hat_none", character: int = 0
) -> Node3D:
	match kind:
		"crew": return crew(color, hat, character)
		"gator": return gator()
		"mower": return mower(color, hat, character)
		"rocket": return rocket(color, hat, character)
		"flamingo": return flamingo()
		"python": return python()
		"gift": return gift()
		"debris": return debris()
		"party":
			var root := Node3D.new()
			var good := gift()
			good.position.x = -0.65
			root.add_child(good)
			var bad := debris()
			bad.position.x = 0.65
			root.add_child(bad)
			label(root, "+1", Vector3(-0.65, 1.1, 0), Color("fff3d4"))
			label(root, "-1", Vector3(0.65, 1.1, 0), Color("fff3d4"))
			return root
	assert(false, "Unknown Florida Men toy model: " + kind)
	return Node3D.new()


## Materials are immutable shared palette entries, not per-frame allocations.
static func material(color: Color) -> StandardMaterial3D:
	if not _materials.has(color):
		var result := StandardMaterial3D.new()
		result.albedo_color = color
		result.roughness = 0.68
		_materials[color] = result
	return _materials[color]


static func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(parent, mesh, pos, color)


static func ball(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	var result := _mesh(parent, mesh, pos, color)
	result.scale = size
	return result


static func cylinder(
	parent: Node3D, radius: float, height: float, pos: Vector3, color: Color,
	top: float = -1.0
) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0.0 else top
	mesh.height = height
	mesh.radial_segments = 12
	return _mesh(parent, mesh, pos, color)


static func beam(
	parent: Node3D, from: Vector3, to: Vector3, radius: float, color: Color
) -> MeshInstance3D:
	var result := cylinder(parent, radius, from.distance_to(to), (from + to) * 0.5, color)
	result.quaternion = Quaternion(Vector3.UP, (to - from).normalized())
	return result


static func label(
	parent: Node3D, text: String, pos: Vector3, color: Color, font_size: int = 40
) -> Label3D:
	var result := Label3D.new()
	result.text = text
	result.position = pos
	result.modulate = color
	result.font_size = font_size
	result.outline_size = 8
	result.outline_modulate = Color("12343d")
	result.pixel_size = 0.01
	result.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(result)
	return result


static func crew(color: Color, hat: String, character: int) -> Node3D:
	var root := Node3D.new()
	root.name = "HolidayGuest"
	var skin: Color = [Color("e1ac80"), Color("a87050"), Color("edc49a"), Color("c48c64")][character % 4]
	var hair: Color = [Color("79472d"), Color("302f34"), Color("c8944f"), Color("574d47")][character % 4]
	var look := character % 4
	var detail := Detail.new()
	ball(root, Vector3(0.53, 0.62, 0.38), Vector3(0, 0.69, 0), color)
	box(root, Vector3(0.46, 0.18, 0.32), Vector3(0, 0.38, 0), Color("314c62"))
	for side in [-1.0, 1.0]:
		cylinder(root, 0.085, 0.28, Vector3(side * 0.13, 0.2, 0), skin)
		box(root, Vector3(0.18, 0.1, 0.3), Vector3(side * 0.13, 0.06, -0.04), Color("f3dfa5"))
		box(root, Vector3(0.185, 0.025, 0.31), Vector3(side * 0.13, 0.025, -0.04), Color("58666b"))
		ball(root, Vector3(0.21, 0.23, 0.30), Vector3(side * 0.25, 0.83, 0), color)
		var shoulder := Vector3(side * 0.276, 0.80, 0)
		var elbow := Vector3(side * 0.32, 0.64, 0.012)
		var hand := Vector3(side * 0.32, 0.49, -0.068)
		if (look == 1 and side < 0) or (look == 2 and side > 0):
			elbow = Vector3(side * 0.425, 0.86, -0.015)
			hand = Vector3(side * 0.47, 1.051, -0.073)
		elif look == 3 or (look == 0 and side > 0):
			elbow.x += side * 0.084
			hand = Vector3(side * 0.235, 0.64, -0.149)
		detail.rod(shoulder, elbow, 0.067, skin)
		detail.oval(elbow, Vector3.ONE * 0.137, skin)
		detail.rod(elbow, hand, 0.063, skin)
		detail.oval(hand, Vector3(0.135, 0.160, 0.125), skin)
		detail.oval(hand + Vector3(-side * 0.045, 0.015, -0.047), Vector3(0.068, 0.093, 0.063), skin)
		detail.oval(Vector3(side * 0.13, 0.29, 0), Vector3(0.19, 0.16, 0.24), INK)
		detail.rod(Vector3(side * 0.13, 0.10, 0), Vector3(side * 0.13, 0.17, 0), 0.087, BONE)
	ball(root, Vector3(0.51, 0.51, 0.47), Vector3(0, 1.16, 0), skin)
	ball(root, Vector3(0.51, 0.2, 0.47), Vector3(0, 1.35, 0.03), hair)
	for side in [-1.0, 1.0]:
		detail.oval(Vector3(side * 0.10, 1.196, -0.205), Vector3(0.132, 0.131, 0.067), BONE)
		var gaze := -0.014 if look == 3 else (0.014 if look == 1 else 0.0)
		detail.oval(Vector3(side * 0.096 + gaze, 1.191, -0.237),
			Vector3(0.077, 0.081 if look == 3 else 0.096, 0.035), INK)
		detail.oval(Vector3(side * 0.096 + gaze + 0.009, 1.214, -0.253), Vector3.ONE * 0.026, Color.WHITE)
		ball(root, Vector3(0.10, 0.14, 0.10), Vector3(side * 0.25, 1.15, 0), skin)
		var collar := box(root, Vector3(0.08, 0.09, 0.03),
			Vector3(side * 0.055, 0.92, -0.13), color.lightened(0.3))
		collar.rotation.z = side * 0.35
		var lift := 0.024 if (look == 3 and side < 0.0) or look == 2 else 0.0
		detail.oval(Vector3(side * 0.105, 1.265 + lift, -0.207), Vector3(0.136, 0.039, 0.048),
			hair, Vector3(0, 0, side * (-0.36 if look == 1 else 0.26)))
		detail.oval(Vector3(side * 0.159, 1.131, -0.182), Vector3(0.092, 0.041, 0.044),
			skin.lerp(Color("c97469"), 0.43), Vector3(0, -side * 0.72, side * 0.15))
	# Distinct hair molds still fit underneath every interchangeable hat.
	match character % 4:
		0:
			detail.oval(Vector3(0.085, 1.31, -0.16), Vector3(0.28, 0.11, 0.16),
				hair, Vector3(0, 0, -0.22))
		1:
			for curl in 5:
				var angle := curl * PI / 4
				detail.oval(Vector3(cos(angle) * 0.192, 1.315, -sin(angle) * 0.169),
					Vector3(0.16, 0.15, 0.16), hair)
		2:
			detail.oval(Vector3(0, 1.14, 0.191), Vector3(0.28, 0.30, 0.20), hair)
		3:
			for side: float in [-1.0, 1.0]:
				detail.oval(Vector3(side * 0.057, 1.082, -0.221), Vector3(0.13, 0.044, 0.045),
					hair, Vector3(0, 0, -side * 0.20))
	if look == 2:
		detail.oval(Vector3(-0.012, 1.067, -0.227), Vector3(0.093, 0.101, 0.039), Color("75444b"))
	else:
		detail.grin(Vector3(0, 1.054, -0.222), Vector3.RIGHT * (0.102 if look == 3 else 0.126),
			Vector3.UP * (0.041 if look == 3 else 0.084), Vector3.FORWARD * 0.028,
			0.33 if look == 3 else -0.12, BONE)
	# One two-tone hibiscus stamped on the pocket instead of a noisy all-over print.
	for petal in 5:
		var angle := petal * TAU / 5.0
		detail.oval(Vector3(0.126 + sin(angle) * 0.029, 0.77 + cos(angle) * 0.029, -0.161),
			Vector3(0.038, 0.056, 0.022), BONE, Vector3(0, 0, -angle))
	detail.oval(Vector3(0.126, 0.77, -0.177), Vector3(0.035, 0.035, 0.02), Color("ee9157"))
	detail.attach(root, "HairAndPocketPrint")
	ball(root, Vector3(0.08, 0.09, 0.08), Vector3(0, 1.12, -0.25), skin.lightened(0.06))
	for y in [0.72, 0.84]:
		ball(root, Vector3(0.025, 0.025, 0.018), Vector3(0, y, -0.185), Color("fff3d4"))
	_hat(root, hat, color)
	Detail.ink_figure(root)
	return root


static func gator() -> Node3D:
	var root := Node3D.new()
	root.name = "ToyGator"
	var detail := Detail.new()
	ball(root, Vector3(0.85, 0.55, 1.6), Vector3(0, 0.35, 0), Color("50aa6a"))
	detail.oval(Vector3(0, 0.22, -0.90), Vector3(0.62, 0.21, 0.91), Color("d1cc8c"))
	detail.oval(Vector3(0, 0.272, -0.92), Vector3(0.654, 0.15, 0.90), Color("573948"))
	detail.oval(Vector3(0, 0.379, -0.88), Vector3(0.70, 0.245, 0.97), Color("74c565"))
	detail.oval(Vector3(0, 0.432, -0.57), Vector3(0.72, 0.365, 0.59), Color("58ab67"))
	for side in [-1.0, 1.0]:
		ball(root, Vector3(0.27, 0.31, 0.26), Vector3(side * 0.226, 0.618, -0.627), BONE)
		detail.oval(Vector3(side * 0.245, 0.625, -0.716), Vector3(0.184, 0.211, 0.102),
			Color("bf9b47"))
		detail.oval(Vector3(side * 0.25, 0.621, -0.735), Vector3(0.122, 0.186, 0.09), INK)
		detail.oval(Vector3(side * 0.25 - 0.013, 0.661, -0.773), Vector3.ONE * 0.044, BONE)
		for z in [-0.5, 0.5]:
			detail.oval(Vector3(side * 0.36, 0.21, z), Vector3(0.35, 0.25, 0.27), Color("4a8f5c"))
			for toe in [-1, 0, 1]:
				detail.oval(Vector3(side * (0.48 + toe * 0.072), 0.11, z - 0.08),
					Vector3(0.095, 0.105, 0.29), Color("669c61"), Vector3(0, -toe * side * 0.22, 0))
		detail.oval(Vector3(side * 0.14, 0.468, -1.20), Vector3(0.095, 0.035, 0.08), Color("315649"))
		detail.oval(Vector3(side * 0.23, 0.727 + 0.024 * side, -0.638), Vector3(0.33, 0.112, 0.26),
			Color("339264"), Vector3(0.09, 0, side * 0.34))
		for scale_index in 3:
			detail.oval(Vector3(side * (0.237 + scale_index * 0.031), 0.451, -1.09 + scale_index * 0.107),
				Vector3(0.067, 0.025, 0.099), Color("528c59"))
		var widths: Array[float] = [0.31, 0.326, 0.29, 0.237]
		for tooth in widths.size():
			var fang := cylinder(root, 0.005, 0.123 if tooth % 2 == 0 else 0.085,
				Vector3(side * widths[tooth], 0.278, -0.76 - tooth * 0.135), BONE, 0.043)
			fang.rotation.z = side * 0.15
	detail.tube([Vector3(0, 0.33, 0.49), Vector3(0.015, 0.32, 0.69), Vector3(0.08, 0.28, 0.93),
		Vector3(0.21, 0.28, 1.13), Vector3(0.41, 0.33, 1.28), Vector3(0.52, 0.43, 1.33)],
		[0.27, 0.233, 0.181, 0.118, 0.064, 0.006], Color("4a9a63"))
	for z in [-0.3, 0.0, 0.3, 0.6]:
		cylinder(root, 0.11, 0.18, Vector3(0, 0.61, z), Color("3c7855"), 0.0)
		for side in [-1, 1]:
			detail.oval(Vector3(side * 0.205, 0.52 - absf(z) * 0.055, z),
				Vector3(0.14, 0.10, 0.25), Color("85b36b"))
	detail.attach(root, "SculptedJawFeetAndScutes")
	Detail.ink_figure(root)
	return root


static func mower(color: Color, hat: String, character: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ToyMower"
	box(root, Vector3(1.0, 0.22, 1.35), Vector3(0, 0.32, 0), color)
	box(root, Vector3(0.7, 0.38, 0.5), Vector3(0, 0.62, -0.4), color.lightened(0.18))
	box(root, Vector3(0.45, 0.24, 0.46), Vector3(0, 0.55, 0.32), Color("31434b"))
	for x in [-0.53, 0.53]:
		for z in [-0.43, 0.43]:
			var wheel := cylinder(root, 0.23, 0.16, Vector3(x, 0.22, z), Color("263c43"))
			wheel.rotation.z = PI * 0.5
			ball(root, Vector3(0.04, 0.2, 0.2), Vector3(x * 1.17, 0.22, z), Color("c1c6b4"))
	var driver := crew(color, hat, character)
	driver.scale = Vector3.ONE * 0.65
	driver.position = Vector3(0, 0.57, 0.14)
	root.add_child(driver)
	beam(root, Vector3(0, 0.7, -0.3), Vector3(0, 1.0, -0.1), 0.045, Color("283f46"))
	box(root, Vector3(0.45, 0.05, 0.08), Vector3(0, 1.0, -0.1), Color("283f46"))
	return root


static func rocket(color: Color, hat: String, character: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ToyRocket"
	cylinder(root, 0.26, 1.4, Vector3(0, 0.4, 0), Color("dce5d8")).rotation.z = PI * 0.5
	cylinder(root, 0.26, 0.5, Vector3(0.95, 0.4, 0), color, 0.0).rotation.z = -PI * 0.5
	for z in [-0.32, 0.32]:
		box(root, Vector3(0.65, 0.08, 0.55), Vector3(-0.48, 0.23, z), color)
	cylinder(root, 0.2, 0.6, Vector3(-1.0, 0.4, 0), Color("ef9e50"), 0.0).rotation.z = PI * 0.5
	var driver := crew(color, hat, character)
	driver.scale = Vector3.ONE * 0.56
	driver.position = Vector3(-0.1, 0.55, 0)
	root.add_child(driver)
	return root


static func flamingo() -> Node3D:
	var root := Node3D.new()
	root.name = "ToyFlamingo"
	var pink := Color("ef8fac")
	var detail := Detail.new()
	# One planted webbed foot and one folded hock, even in the parked gallery pose.
	var leg := Color("c96b86")
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.11, 0.038, 0.018) if side < 0 else Vector3(0.13, 0.62, 0.29)
		var hock := Vector3(side * 0.11, 0.56, 0.02) if side < 0 else Vector3(0.15, 0.47, -0.16)
		detail.tube([Vector3(side * 0.11, 1.00, 0), hock, foot],
			[0.037, 0.031, 0.024], leg)
		for toe in [-1, 0, 1]:
			detail.tube([foot, foot + Vector3(toe * 0.049, -0.009, -0.084),
				foot + Vector3(toe * 0.063, -0.012, -0.145)], [0.026, 0.022, 0.006], leg)
	ball(root, Vector3(0.6, 0.5, 0.85), Vector3(0, 1.1, 0.07), pink)
	detail.tube([Vector3(0, 1.11, -0.13), Vector3(0, 1.22, -0.27), Vector3(0, 1.35, -0.40),
		Vector3(0, 1.49, -0.44), Vector3(0, 1.61, -0.40), Vector3(0, 1.72, -0.28),
		Vector3(0, 1.80, -0.20), Vector3(0, 1.86, -0.23)],
		[0.142, 0.116, 0.093, 0.077, 0.071, 0.067, 0.071, 0.083], pink)
	ball(root, Vector3(0.29, 0.28, 0.32), Vector3(0, 1.86, -0.23), pink)
	detail.tube([Vector3(0, 1.835, -0.31), Vector3(0, 1.836, -0.414),
		Vector3(0, 1.80, -0.484)], [0.087, 0.092, 0.078], Color("ffe3ae"))
	detail.tube([Vector3(0, 1.805, -0.476), Vector3(0, 1.754, -0.521),
		Vector3(0, 1.67, -0.547), Vector3(0, 1.637, -0.535)], [0.079, 0.062, 0.03, 0.006], INK)
	for x in [-0.135, 0.135]:
		var side := signf(x)
		detail.oval(Vector3(x * 0.91, 1.889, -0.295), Vector3(0.085, 0.104, 0.106), BONE)
		detail.oval(Vector3(x * 1.15, 1.896, -0.305), Vector3(0.039, 0.063, 0.062), INK)
		detail.oval(Vector3(side * 0.213, 1.11, 0.13), Vector3(0.21, 0.33, 0.69), Color("dc688e"))
		detail.oval(Vector3(side * 0.301, 1.16, 0.109), Vector3(0.034, 0.064, 0.46),
			Color("ffb0c1"), Vector3(-0.18, 0, 0))
		for plume in 3:
			detail.oval(Vector3(side * (0.24 - plume * 0.037), 1.08 - plume * 0.045, 0.31 + plume * 0.056),
				Vector3(0.11, 0.095, 0.44), Color("ae526e"), Vector3(-0.13, 0, 0))
	detail.attach(root, "FeatherPlatesAndAnkles")
	Detail.ink_figure(root)
	return root


static func python() -> Node3D:
	var root := Node3D.new()
	root.name = "ToyPython"
	var detail := Detail.new()
	var spine := PackedVector3Array()
	var girth := PackedFloat32Array()
	for i in 43:
		var t := i / 42.0
		var angle := lerpf(-0.08 * TAU, 1.76 * TAU, t)
		var radius := lerpf(0.37, 0.20, t)
		var at := Vector3(cos(angle) * radius, 0.066 + 0.309 * t, sin(angle) * radius)
		var width := 0.094 * smoothstep(-0.014, 0.17, t) + 0.009
		spine.append(at)
		girth.append(width)
		if i % 4 == 2 and t > 0.1:
			detail.oval(at + Vector3.UP * (width * 0.91), Vector3(0.139, 0.034, 0.063),
				Color("447b57"), Vector3(0, -angle, 0))
	detail.tube(spine, girth, Color("76b164"))
	ball(root, Vector3(0.4, 0.28, 0.48), Vector3(0, 0.39, -0.28), Color("89bb73"))
	for x in [-0.13, 0.13]:
		ball(root, Vector3(0.08, 0.1, 0.07), Vector3(x, 0.48, -0.42), Color("fff3d4"))
		ball(root, Vector3(0.035, 0.055, 0.04), Vector3(x, 0.48, -0.455), Color("263c43"))
	detail.oval(Vector3(0, 0.343, -0.418), Vector3(0.32, 0.12, 0.23), Color("cad494"))
	detail.rod(Vector3(0, 0.347, -0.51), Vector3(0, 0.34, -0.59), 0.012, Color("d77579"))
	for side: float in [-1.0, 1.0]:
		detail.rod(Vector3(0, 0.34, -0.59), Vector3(side * 0.029, 0.35, -0.625),
			0.009, Color("d77579"))
	detail.attach(root, "CoilPrintAndForkedTongue")
	Detail.ink_figure(root)
	return root


static func gift() -> Node3D:
	var root := Node3D.new()
	root.name = "PartyGift"
	box(root, Vector3(0.55, 0.55, 0.55), Vector3(0, 0.3, 0), Color("ef8fac"))
	box(root, Vector3(0.1, 0.57, 0.57), Vector3(0, 0.3, 0), Color("fff3d4"))
	box(root, Vector3(0.57, 0.57, 0.1), Vector3(0, 0.3, 0), Color("fff3d4"))
	return root


static func debris() -> Node3D:
	var root := Node3D.new()
	root.name = "WoodenDebris"
	for index in 3:
		box(root, Vector3(0.75, 0.1, 0.18), Vector3(0, 0.1 + index * 0.1, 0),
			Color("9a7656")).rotation.y = index * 0.8
	return root


static func trap(color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "CatchCrate"
	box(root, Vector3(0.7, 0.08, 0.7), Vector3(0, 0.05, 0), Color("a48255"))
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.08, 0.25, 0.7), Vector3(side * 0.34, 0.2, 0), color)
		box(root, Vector3(0.7, 0.25, 0.08), Vector3(0, 0.2, side * 0.34), color)
	return root


static func palm(parent: Node3D, pos: Vector3, scale_value: float = 1.0) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = pos
	root.scale = Vector3.ONE * scale_value
	cylinder(root, 0.16, 2.6, Vector3(0, 1.3, 0), Color("aa7b51"), 0.09)
	for index in 6:
		var leaf := box(root, Vector3(0.32, 0.08, 1.6),
			Vector3(sin(index * TAU / 6) * 0.6, 2.55, cos(index * TAU / 6) * 0.6),
			Color("4d9d70"))
		leaf.rotation = Vector3(0.23, index * TAU / 6, 0)
	for x in [-0.16, 0.16]:
		ball(root, Vector3.ONE * 0.27, Vector3(x, 2.3, 0), Color("795c43"))
	return root


static func chair(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = pos
	box(root, Vector3(0.65, 0.1, 0.6), Vector3(0, 0.4, 0), Color("e6c095"))
	box(root, Vector3(0.65, 0.65, 0.08), Vector3(0, 0.76, 0.27), Color("e6c095"))
	var canvas := Detail.new()
	for stripe in 3:
		var x := (stripe - 1) * 0.205
		canvas.box(Vector3(x, 0.455, 0), Vector3(0.092, 0.012, 0.59), Color("518d8d"))
		for front: float in [-1, 1]:
			canvas.box(Vector3(x, 0.76, 0.27 + front * 0.043),
				Vector3(0.092, 0.64, 0.012), Color("518d8d"))
	for side: float in [-1, 1]:
		canvas.rod(Vector3(side * 0.35, 0.56, -0.22), Vector3(side * 0.35, 0.72, 0.20),
			0.035, Color("bc9874"))
	canvas.attach(root, "BeachChairCanvas")
	for x in [-0.24, 0.24]:
		for z in [-0.22, 0.22]:
			cylinder(root, 0.035, 0.4, Vector3(x, 0.2, z), Color("727f77"))
	return root


## The party board's shade tent and the beach chairs share one striped fabric.
static func lifeguard_hut(parent: Node3D, at: Vector3) -> void:
	var hut := Detail.new()
	var aqua := Color("459396")
	var coral := Color("c66b51")
	for side: float in [-1, 1]:
		for back: float in [-1, 1]:
			var foot := at + Vector3(side * 0.62, 0, back * 0.63)
			hut.rod(foot, foot + Vector3.UP * 2.73, 0.068, BONE)
	hut.box(at + Vector3.UP * 1.08, Vector3(1.85, 0.18, 1.94), BONE)
	hut.box(at + Vector3.UP * 1.53, Vector3(1.49, 0.81, 1.36), aqua)
	hut.box(at + Vector3(0, 2.15, -0.61), Vector3(1.4, 0.48, 0.11), aqua.darkened(0.2))
	hut.box(at + Vector3.UP * 2.75, Vector3(2.12, 0.18, 1.95), coral, Vector3(-0.08, 0, 0))
	var ring := at + Vector3(0, 1.65, 0.77)
	for sector in 12:
		var a := sector * TAU / 12
		var b := a + TAU / 12
		hut.rod(ring + Vector3(cos(a), sin(a), 0) * 0.34,
			ring + Vector3(cos(b), sin(b), 0) * 0.34, 0.093, BONE if sector % 3 else coral)
	for rung in 4:
		hut.box(at + Vector3(0, 0.20 + rung * 0.23, 1.18 - rung * 0.09),
			Vector3(0.69, 0.09, 0.17), BONE)
	hut.attach(parent, "LagoonLookout")


static func parasol(parent: Node3D, at: Vector3) -> void:
	var shade := Detail.new()
	shade.rod(at, at + Vector3.UP * 1.74, 0.038, Color("b48960"))
	var top := at + Vector3.UP * 1.93
	for segment in 10:
		var a := Vector3.RIGHT.rotated(Vector3.UP, segment * TAU / 10)
		var b := Vector3.RIGHT.rotated(Vector3.UP, (segment + 1) * TAU / 10)
		var middle := (a + b).normalized()
		var left := at + a * 1.12 + Vector3.UP * 1.58
		var right := at + b * 1.12 + Vector3.UP * 1.58
		var ridge := at + middle * 0.56 + Vector3.UP * 1.84
		var cloth := Color("e9986b") if segment % 2 else Color("fff1c6")
		shade.panel(top, left, ridge, Vector3.UP, cloth)
		shade.panel(top, ridge, right, Vector3.UP, cloth)
		shade.panel(left, right, ridge, Vector3.UP, cloth)
		shade.panel(left, right, at + middle * 1.06 + Vector3.UP * 1.43, middle, cloth)
	shade.attach(parent, "CitrusParasol")


static func chicken() -> Node3D:
	var root := Node3D.new()
	root.name = "ToyChicken"
	ball(root, Vector3(0.45, 0.4, 0.55), Vector3(0, 0.3, 0), Color("fff3d4"))
	ball(root, Vector3.ONE * 0.28, Vector3(0, 0.55, -0.2), Color("fff3d4"))
	cylinder(root, 0.067, 0.16, Vector3(0, 0.54, -0.362), Color("ef9e50"), 0.009).rotation.x = -PI/2
	var detail := Detail.new()
	for lobe in 3:
		detail.oval(Vector3(0, 0.681 + lobe * 0.016, -0.27 + lobe * 0.056),
			Vector3(0.076, 0.146, 0.086), Color("df6570"))
	for side: float in [-1.0, 1.0]:
		detail.oval(Vector3(side * 0.088, 0.58, -0.298), Vector3.ONE * 0.05, INK)
		detail.oval(Vector3(side * 0.20, 0.31, 0.035), Vector3(0.13, 0.23, 0.36), Color("e4bd86"))
		detail.oval(Vector3(side * 0.254, 0.325, 0.072), Vector3(0.042, 0.063, 0.224),
			BONE, Vector3(-0.23, 0, 0))
		detail.oval(Vector3(side * 0.049, 0.39, 0.22), Vector3(0.075, 0.24, 0.14),
			Color("d5b686"), Vector3(0.59, 0, 0))
		detail.oval(Vector3(side * 0.093, 0.068, -0.01), Vector3(0.105, 0.12, 0.21), Color("ef9e50"))
	detail.attach(root, "CombWingsAndFeet")
	Detail.ink_figure(root)
	return root


static func _hat(parent: Node3D, id: String, color: Color) -> void:
	var y := 1.4
	match id:
		"fm_hat_none": pass
		"fm_hat_straw":
			cylinder(parent, 0.4, 0.06, Vector3(0, y, 0), Color("e4bd76"))
			cylinder(parent, 0.25, 0.23, Vector3(0, y + 0.13, 0), Color("e4bd76"))
			cylinder(parent, 0.26, 0.065, Vector3(0, y + 0.06, 0), color)
		"fm_hat_party":
			cylinder(parent, 0.27, 0.6, Vector3(0, y + 0.27, 0), Color("ef8fac"), 0.0)
			cylinder(parent, 0.23, 0.05, Vector3(0, y + 0.1, 0), Color("fff3d4"), 0.2)
			ball(parent, Vector3.ONE * 0.15, Vector3(0, y + 0.6, 0), color)
		"fm_hat_rain":
			cylinder(parent, 0.38, 0.06, Vector3(0, y, 0), Color("f6c453"))
			cylinder(parent, 0.29, 0.24, Vector3(0, y + 0.14, 0), Color("f6c453"), 0.23)
		"fm_hat_propeller":
			ball(parent, Vector3(0.52, 0.26, 0.47), Vector3(0, y, 0), color)
			cylinder(parent, 0.035, 0.24, Vector3(0, y + 0.16, 0), Color("e4bd76"))
			box(parent, Vector3(0.85, 0.04, 0.1), Vector3(0, y + 0.29, 0), Color("ef8fac"))
			box(parent, Vector3(0.1, 0.04, 0.7), Vector3(0, y + 0.29, 0), Color("f6c453"))
		_: assert(false, "Unknown Florida Men hat: " + id)


static func _mesh(
	parent: Node3D, mesh: Mesh, pos: Vector3, color: Color
) -> MeshInstance3D:
	var result := MeshInstance3D.new()
	result.mesh = mesh
	result.material_override = material(color)
	result.position = pos
	parent.add_child(result)
	return result
