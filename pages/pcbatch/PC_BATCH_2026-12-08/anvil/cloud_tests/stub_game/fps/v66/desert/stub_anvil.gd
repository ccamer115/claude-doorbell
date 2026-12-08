extends "res://fps/v66/desert/anvil_layout.gd"
## STUB (cloud smoke only): the real anvil_layout.gd (patched) with every GLB scene replaced by a scene holding one 1 cm box mesh (the cloud has
## no art; the bake needs a surface); collision comes from the art json exactly as in the game.
static var _empty: PackedScene
func _scene(_glb: String) -> PackedScene:
	if _empty == null:
		var n := Node3D.new()
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.01, 0.01, 0.01)
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bm.get_mesh_arrays())
		mi.mesh = am
		n.add_child(mi)
		mi.owner = n
		_empty = PackedScene.new()
		_empty.pack(n)
	return _empty
