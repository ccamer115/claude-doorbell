## FFX02 skinned merge, runtime half (tools/ffx02/merge_static.gd --mode=skin): the craft's meshes are drawn by one skinned mesh per material; every
## moving part keeps its own node (the clips and the scripts still move those nodes, sockets still hang under their pivots), and this copies each part
## node's pose in the model onto its bone before the frame is drawn. Fiction: a video game.
extends Skeleton3D

@export var rig_paths: Array[NodePath] = []   # bone i follows the node at rig_paths[i] (relative to the model root, this node's parent)
## --bones=part (G-HULL-1): bones rig_paths.size().. follow one merged part each (part_paths[j]), as children of their rig's bone (part_rig[j]):
## posed from the rig to the part, and collapsed while the part's node is hidden (a detached engine). Re-posed only when the part says it changed.
@export var part_paths: Array[NodePath] = []
@export var part_rig := PackedInt32Array()
var rigs: Array[Node3D] = []
var last: Array[Transform3D] = []
var parts: Array[Node3D] = []
var dirty_parts := {}
## FFXGAPS V68 (Claude1 10 Dec; Claude2's Cicada merge stills), each behind its own switch (data/v66/ffx02/ffx02.json, OFF):
##   ffx02_childfollow_v68  a part whose node hangs under ANOTHER part's node (a chin gun under the belly) is re-posed when that part moves, crumples or
##                          hides (dirty() also marks the parts under it), and is collapsed while any part above it is hidden.
##   ffx02_shearpose_v68    a bone pose keeps only position, rotation and scale, so hulldmg's squash (squeezed along the blow + a skew) came out as another
##                          shape. The squashed basis M is split as U * S * Vt (S = scale on the axes): the bone takes U * S and the part's bind pose in
##                          THIS craft's own copy of the Skin takes Vt, so the drawn part is exactly its node's shape again.
const GL := preload("res://fps/v66/ffx02/loader.gd")
var rig_fix := {}             # rig index -> Basis: the squash a rig bone cannot hold (its node is itself a crumpled part), given to its parts
var rig_parts: Array = []      # per rig: its part indices
var kids: Array = []           # per part: the part indices whose node is under this part's node (any depth)
var drawn_mi: MeshInstance3D = null
var bind0: Array[Transform3D] = []   # per part: its bind pose as built (bind_i: its index in the skin)
var bind_i := PackedInt32Array()
var bind_mod := {}             # part index -> true while its bind pose carries a Vt
var own_skin := false
static var control_no_cascade := false   ## gauge controls only (FFXGAPS reds)
static var control_no_shear := false


func _ready() -> void:
	var model := get_parent()
	rigs.clear()
	for p in rig_paths:
		rigs.append(model.get_node_or_null(p) as Node3D)
	last.resize(rigs.size())
	parts.clear()
	for j in part_paths.size():
		var pn := model.get_node_or_null(part_paths[j]) as Node3D
		parts.append(pn)
		if pn != null and "skel" in pn:
			pn.set("skel", self)
	_kids()
	follow(true)


func _kids() -> void:
	kids.clear()
	var idx := {}
	for j in parts.size():
		kids.append([])
		if parts[j] != null:
			idx[parts[j]] = j
	var model := get_parent()
	for j in parts.size():
		var k: Node = parts[j].get_parent() if parts[j] != null else null
		while k != null and k != model:
			if idx.has(k):
				(kids[idx[k]] as Array).append(j)
			k = k.get_parent()


## FFXGAPS: the skinned drawing and each part's bind pose as built (hull.gd's detached piece and the darken table read these)
func _binds() -> void:
	if drawn_mi != null:
		return
	for ch in get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).skin != null:
			drawn_mi = ch
	if drawn_mi == null:
		return
	var by_bone := {}
	var sk := drawn_mi.skin
	for i in sk.get_bind_count():
		by_bone[sk.get_bind_bone(i)] = i
	bind0.resize(parts.size())
	bind_i.resize(parts.size())
	for j in parts.size():
		var bi: int = by_bone.get(rigs.size() + j, -1)
		bind_i[j] = bi
		bind0[j] = sk.get_bind_pose(bi) if bi >= 0 else Transform3D.IDENTITY


## the bind pose of bone b as the merge built it (this craft's Skin may carry a squash's Vt on it)
func bind_rest(b: int) -> Transform3D:
	_binds()
	var j := b - rigs.size()
	if j >= 0 and j < bind0.size() and bind_i[j] >= 0:
		return bind0[j]
	if drawn_mi != null:
		for i in drawn_mi.skin.get_bind_count():
			if drawn_mi.skin.get_bind_bone(i) == b:
				return drawn_mi.skin.get_bind_pose(i)
	return Transform3D.IDENTITY


## part_bone.gd: this bone's part moved or was hidden / shown
func dirty(b: int) -> void:
	dirty_parts[b] = true
	if not control_no_cascade and GL.flag("ffx02_childfollow_v68"):   # FFXGAPS: the parts under this part ride it
		var j := b - rigs.size()
		if j >= 0 and j < kids.size():
			for c in kids[j]:
				dirty_parts[rigs.size() + c] = true


func _process(_dt: float) -> void:
	if is_visible_in_tree():
		follow(false)


func follow(force: bool) -> void:
	var model := get_parent()
	for i in rigs.size():
		var n := rigs[i]
		if n == null:
			continue
		var t := Transform3D.IDENTITY
		var k: Node = n
		while k != null and k != model:
			if k is Node3D:
				t = (k as Node3D).transform * t
			k = k.get_parent()
		if force or not t.is_equal_approx(last[i]):
			last[i] = t
			if not control_no_shear and GL.flag("ffx02_shearpose_v68"):
				t = _rig_exact(i, t)
			set_bone_pose(i, t)
	if parts.is_empty():
		return
	if force:
		for j in parts.size():
			_pose_part(j)
	elif not dirty_parts.is_empty():
		var r0 := rigs.size()
		for b in dirty_parts:
			if int(b) >= r0 and int(b) - r0 < parts.size():
				_pose_part(int(b) - r0)
		dirty_parts.clear()


func _pose_part(j: int) -> void:
	var pn := parts[j]
	if pn == null:
		return
	var rig: Node = rigs[part_rig[j]] if part_rig[j] < rigs.size() and rigs[part_rig[j]] != null else get_parent()
	var t := Transform3D.IDENTITY
	var k: Node = pn
	while k != null and k != rig and k != get_parent():
		if k is Node3D:
			t = (k as Node3D).transform * t
		k = k.get_parent()
	var hidden := not pn.visible
	if not hidden and not control_no_cascade and GL.flag("ffx02_childfollow_v68"):   # FFXGAPS: hidden with a part above it
		var a: Node = pn.get_parent()
		while a != null and a != rig and a != get_parent():
			if a is Node3D and not (a as Node3D).visible:
				hidden = true
				break
			a = a.get_parent()
	if rig_fix.has(part_rig[j]):   # FFXGAPS: the squash of the part's rig node rides on the part
		t = Transform3D(rig_fix[part_rig[j]], Vector3.ZERO) * t
	if hidden:
		t.basis = t.basis.scaled(Vector3(0.0001, 0.0001, 0.0001))   # hidden (a detached engine): the part's triangles collapse to a point
	elif not control_no_shear and GL.flag("ffx02_shearpose_v68"):
		t = _exact(j, t)
	set_bone_pose(rigs.size() + j, t)


static func _plain(m: Basis) -> bool:
	var sx := m.x.length(); var sy := m.y.length(); var sz := m.z.length()
	return sx < 0.000001 or sy < 0.000001 or sz < 0.000001 or (absf(m.x.dot(m.y)) < 0.00001 * sx * sy and absf(m.y.dot(m.z)) < 0.00001 * sy * sz and absf(m.x.dot(m.z)) < 0.00001 * sx * sz)


## the axes V (a rotation) along which m only scales: m * V has its columns at right angles
static func _axes(m: Basis) -> Basis:
	# M^T M = V S^2 V^T (cyclic Jacobi on the symmetric 3x3)
	var a := [[m.x.dot(m.x), m.x.dot(m.y), m.x.dot(m.z)], [m.x.dot(m.y), m.y.dot(m.y), m.y.dot(m.z)], [m.x.dot(m.z), m.y.dot(m.z), m.z.dot(m.z)]]
	var v := [[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]]
	for sweep in 12:
		var off: float = absf(a[0][1]) + absf(a[0][2]) + absf(a[1][2])
		if off < 1e-12 * (a[0][0] + a[1][1] + a[2][2]):
			break
		for pq in [[0, 1], [0, 2], [1, 2]]:
			var p: int = pq[0]; var q: int = pq[1]
			if absf(a[p][q]) < 1e-18:
				continue
			var th: float = (a[q][q] - a[p][p]) / (2.0 * a[p][q])
			var tt: float = signf(th) / (absf(th) + sqrt(th * th + 1.0)) if th != 0.0 else 1.0
			var c: float = 1.0 / sqrt(tt * tt + 1.0)
			var sn: float = tt * c
			for k in 3:   # A <- A * J
				var akp: float = a[k][p]; var akq: float = a[k][q]
				a[k][p] = c * akp - sn * akq
				a[k][q] = sn * akp + c * akq
			for k in 3:   # A <- J^T * A
				var apk: float = a[p][k]; var aqk: float = a[q][k]
				a[p][k] = c * apk - sn * aqk
				a[q][k] = sn * apk + c * aqk
			for k in 3:   # V <- V * J
				var vkp: float = v[k][p]; var vkq: float = v[k][q]
				v[k][p] = c * vkp - sn * vkq
				v[k][q] = sn * vkp + c * vkq
	var vb := Basis(Vector3(v[0][0], v[1][0], v[2][0]), Vector3(v[0][1], v[1][1], v[2][1]), Vector3(v[0][2], v[1][2], v[2][2]))   # columns = the axes
	if vb.determinant() < 0.0:
		vb.z = -vb.z
	return vb


## FFXGAPS (ffx02_shearpose_v68): a rig bone whose node chain is squashed (the rig node is itself a crumpled part, or hangs under one). The bone takes
## the rigid part (Q of M = Q * P); the stretch P goes to every part on this rig (they are re-posed).
func _rig_exact(i: int, t: Transform3D) -> Transform3D:
	var m := t.basis
	if _plain(m):
		if rig_fix.has(i):
			rig_fix.erase(i)
			_rig_dirty(i)
		return t
	var vb := _axes(m)
	var us := m * vb
	var pb := vb * Basis.from_scale(Vector3(us.x.length(), us.y.length(), us.z.length())) * vb.transposed()   # P = V S Vt
	rig_fix[i] = pb
	_rig_dirty(i)
	return Transform3D(m * pb.inverse(), t.origin)


func _rig_dirty(i: int) -> void:
	if rig_parts.is_empty():
		for r in rigs.size():
			rig_parts.append([])
		for j in parts.size():
			if part_rig[j] < rigs.size():
				(rig_parts[part_rig[j]] as Array).append(j)
	for j in rig_parts[i]:
		dirty_parts[rigs.size() + j] = true


## FFXGAPS (ffx02_shearpose_v68): a squashed / skewed part. Returns the pose the bone can hold (rotation * axis scale) and puts the rest (a rotation)
## on the part's bind pose in this craft's own Skin; a part back at a plain pose gets its built bind pose back.
func _exact(j: int, t: Transform3D) -> Transform3D:
	var m := t.basis
	var plain := _plain(m)
	if plain:
		if bind_mod.has(j):
			bind_mod.erase(j)
			drawn_mi.skin.set_bind_pose(bind_i[j], bind0[j])
		return t
	_binds()
	if drawn_mi == null or bind_i[j] < 0:
		return t
	var vb := _axes(m)
	var us := m * vb   # = U * S: its columns are at right angles, their lengths the scales
	if not own_skin:   # this craft's own Skin from here on (the built one is shared by every craft of the model)
		own_skin = true
		drawn_mi.skin = drawn_mi.skin.duplicate()
	bind_mod[j] = true
	drawn_mi.skin.set_bind_pose(bind_i[j], Transform3D(vb.transposed(), Vector3.ZERO) * bind0[j])
	return Transform3D(us, t.origin)
