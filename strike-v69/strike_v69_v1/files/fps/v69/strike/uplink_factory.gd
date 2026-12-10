extends RefCounted
## V69 STRIKE (strike_v69): the Orbital Uplink. The requisition row's factory (listed while strike_v69 is on; the terminal's door never calls make()
## for this row: Strike.request_uplink places the dish on its fixed spot) and the dish model itself, built from primitives in MAD tan (stand-in model;
## a real Uplink model is a later art job). Fiction: a video game.

const Strike := preload("res://fps/v69/strike/strike.gd")
const TAN := Color(0.71, 0.62, 0.47)
const DARK := Color(0.28, 0.27, 0.25)


static func available(_spawn: Dictionary) -> bool:
	return Strike.on()


static func size(_spawn: Dictionary) -> Vector3:
	return Vector3(7.0, 8.0, 7.0)


static func resources(_spawn: Dictionary) -> Array:
	return []


## tools/v58/req_pictures.gd renders each row's picture through its factory.
static func make(game: Node, _spawn: Dictionary, pose: Transform3D) -> PhysicsBody3D:
	var body := StaticBody3D.new()
	body.add_child(build_dish())
	game.add_child(body)
	body.global_transform = pose
	return body


static func _mat(c: Color, rough := 0.8, metal := 0.2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func _part(root: Node3D, mesh: Mesh, at: Vector3, rot: Vector3, mat: Material, name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = at
	mi.rotation = rot
	mi.material_override = mat
	root.add_child(mi)
	return mi


## Base slab, a mast, a tilted dish with a feed arm, a cabinet; one box collider so it stands solid. About 7 m wide, 8 m tall.
static func build_dish() -> Node3D:
	var root := Node3D.new()
	var tan := _mat(TAN)
	var dark := _mat(DARK, 0.6, 0.5)
	var slab := BoxMesh.new(); slab.size = Vector3(6.5, 0.6, 6.5)
	_part(root, slab, Vector3(0, 0.3, 0), Vector3.ZERO, tan, "Slab")
	var cab := BoxMesh.new(); cab.size = Vector3(2.0, 1.8, 1.4)
	_part(root, cab, Vector3(2.0, 1.5, -1.9), Vector3(0, 0.15, 0), tan, "Cabinet")
	var mast := CylinderMesh.new(); mast.top_radius = 0.35; mast.bottom_radius = 0.55; mast.height = 4.6
	_part(root, mast, Vector3(0, 2.9, 0), Vector3.ZERO, dark, "Mast")
	var head := Node3D.new(); head.name = "Head"; head.position = Vector3(0, 5.3, 0); head.rotation = Vector3(-0.62, 0.4, 0)
	root.add_child(head)
	var dish := CylinderMesh.new(); dish.top_radius = 3.1; dish.bottom_radius = 0.7; dish.height = 1.1; dish.radial_segments = 28
	_part(head, dish, Vector3(0, 0.55, 0), Vector3.ZERO, tan, "Dish")
	var arm := CylinderMesh.new(); arm.top_radius = 0.08; arm.bottom_radius = 0.1; arm.height = 2.6
	_part(head, arm, Vector3(0, 2.2, 0), Vector3.ZERO, dark, "Feed")
	var feed := SphereMesh.new(); feed.radius = 0.28; feed.height = 0.5
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.0, 0.68, 0.18)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.68, 0.18)
	glow.emission_energy_multiplier = 4.0
	_part(head, feed, Vector3(0, 3.5, 0), Vector3.ZERO, glow, "FeedLight")
	var body := StaticBody3D.new()
	body.name = "Solid"
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new(); bx.size = Vector3(6.5, 6.0, 6.5)
	cs.shape = bx
	cs.position = Vector3(0, 3.0, 0)
	body.add_child(cs)
	root.add_child(body)
	return root


## Destroyed: the dish drops and the paint goes dark; the wreck stays.
static func wreck(root: Node3D) -> void:
	if root == null or not is_instance_valid(root):
		return
	var burnt := _mat(Color(0.12, 0.11, 0.10), 0.95, 0.1)
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = burnt
	var head = root.get_node_or_null("Head")
	if head != null:
		(head as Node3D).position = Vector3(1.8, 1.4, 1.0)
		(head as Node3D).rotation = Vector3(-1.35, 0.9, 0.5)
	var mast = root.get_node_or_null("Mast")
	if mast != null:
		(mast as Node3D).rotation = Vector3(0.0, 0.0, 0.5)
		(mast as Node3D).position = Vector3(0.9, 2.2, 0)
