extends StaticBody3D
## EDGECAPS_V68 Elephant probe stand-in (Claude2, 8 Dec 2026). Fiction: a video game. Test code only.
## The Elephant's hull colliders built exactly as fps/v58/vehicle_v58.gd _build_colliders builds them for a package row (the "COLLISION_" meshes
## of the row's collider glb, each a convex shape create_convex_shape(true, false), placed by astra.transform * chain(mesh, glb root), named
## Col<n>), on the vehicle's layer 4, mask 1|4|512. The model node is turned PI about +Y as vehicle_v58 setup() turns it; the probe turns this
## stand-in PI as well, so the model's own (glTF) frame is the world frame and the cloud lab's poses apply as they are.
## The probe then calls the REAL fps/v66/elephantfix/toewedge.gd build(self) and the REAL edgecaps.gd vehicle_caps(self), in the order of the
## two lines in _build_colliders (toewedge_v66's line, then the EDGECAPS_V68 hook line).

var actor_id := "elephant"
var astra: Node3D = null
var model: Node3D = null


## vehicle_v58.chain: a node's transform in `stop`'s local frame (stop's own transform excluded).
static func chain(n: Node, stop: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != stop:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


## The hull colliders (vehicle_v58._build_colliders, the collider-glb branch). Returns how many Col shapes were added.
func build_cols(col_path: String) -> int:
	collision_layer = 4
	collision_mask = 1 | 4 | 512
	model = Node3D.new()
	model.name = "Model"
	add_child(model)
	astra = Node3D.new()
	astra.name = "AstraStandIn"
	astra.rotation.y = PI
	model.add_child(astra)
	var ps = load(col_path)
	if not (ps is PackedScene):
		return -1
	var cs: Node = (ps as PackedScene).instantiate()
	var n := 0
	var stack: Array = [cs]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		if c is MeshInstance3D and String(c.name).begins_with("COLLISION_") and (c as MeshInstance3D).mesh != null:
			var mxf: Transform3D = astra.transform * chain(c, cs)
			var cshape := CollisionShape3D.new()
			cshape.shape = ((c as MeshInstance3D).mesh as Mesh).create_convex_shape(true, false)
			cshape.transform = mxf
			cshape.name = "Col" + str(n)
			add_child(cshape)
			n += 1
	cs.free()
	return n
