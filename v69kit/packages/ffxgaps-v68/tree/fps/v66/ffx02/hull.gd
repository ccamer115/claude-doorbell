## FFX02 HULL (G-HULL-1; coordinator 2 Dec 07:14Z: "Costa wants drama scaled by size"). Switch ffx02_hullparts_v66. Fiction: a video game.
## hulldmg_v66 crumples and detaches a craft by its separate mesh parts. A skinned merge draws every part in one mesh per material, so without this
## a merged Drawbridge R4b / Trebuchet T1 / Crossbow fell to hulldmg's one-mesh rule (smoke only). The merges are built with a bone per part
## (merge_static.gd --bones=part): each part keeps its own mesh-less node (part_bone.gd), and these five hooks in fps/v66/crash/hulldmg.gd let hulldmg
## use those nodes as its parts. Squashing or hiding a part node moves or collapses only that part's bone (skin_follow.gd), so areas crumple and
## engines tear off as on the D77. A detached engine piece is rebuilt from the skinned mesh's triangles on that part's bone.
## Engine rows for the swapped models (data/v66/ffx02/ffx02.json "hull"): the R4b's rear engine assemblies (PIVOT_ENGINE_REAR_*: the D77 row names
## parts the R4b does not have), the Crossbow's nacelles (GUESS: the default row names no engine on it). The T1 keeps the Vulture row (DRUM_L/R).
## The engine rows follow the model swap itself (merged or full model); the part hooks need ffx02_hullparts_v66. Everything OFF = hulldmg as before.
extends RefCounted

const L := preload("res://fps/v66/ffx02/loader.gd")

static var control_off := false   ## gauge control only (FFX-HULL red): the hooks do nothing
static var _copies := {}           ## [skinned mesh id, bone] -> ArrayMesh of that part (built on first detach)
static var control_no_dark := false   ## gauge control only (FFXGAPS CRUMPLE-DARKEN red)
static var _dark_shader: Shader = null
## FFXGAPS V68 (Claude1 10 Dec), switch ffx02_crumpledark_v68: a crumpled MERGED part darkens. The part has no material of its own (its triangles are in
## the one skinned mesh), so the craft's skinned drawing gets ONE overlay pass (material_overlay) that multiplies the picture by the part's darken
## factor. The pass reads a small per-craft table (one texel per bone, 1.0 = untouched) by each vertex's bone and throws away every other part's
## triangles in the vertex stage: the craft stays merged (one more draw per material of the skinned mesh, only while something is crumpled).
const DARK_CODE := """shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D ffx02_dark : filter_nearest, repeat_disable;
varying float ffx02_k;
void vertex() {
	ffx02_k = texelFetch(ffx02_dark, ivec2(int(BONE_INDICES.x), 0), 0).r;
	if (ffx02_k > 0.998) {
		VERTEX = vec3(0.0);
	}
}
void fragment() {
	if (ffx02_k > 0.998) {
		discard;
	}
	ALBEDO = vec3(ffx02_k);
}
"""


static func dark_on() -> bool:
	return on() and not control_no_dark and L.flag("ffx02_crumpledark_v68")


static func _drawn_of(m) -> MeshInstance3D:
	var sk = m.get("skel") if m != null and "skel" in m else null
	if sk == null or not is_instance_valid(sk):
		return null
	for ch in (sk as Node).get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).skin != null:
			return ch
	return null


## the craft's darken table: {img, tex, mat, n (darkened parts)} kept on its skinned drawing
static func _table(drawn: MeshInstance3D, make: bool) -> Dictionary:
	if drawn.has_meta("ffx02_dark"):
		return drawn.get_meta("ffx02_dark")
	if not make:
		return {}
	var w := maxi(1, drawn.skin.get_bind_count())
	var img := Image.create(w, 1, false, Image.FORMAT_R8)
	img.fill(Color(1, 1, 1))
	if _dark_shader == null:
		_dark_shader = Shader.new()
		_dark_shader.code = DARK_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _dark_shader
	mat.set_meta("ffx02_dark", true)
	var tex := ImageTexture.create_from_image(img)
	mat.set_shader_parameter("ffx02_dark", tex)
	var t := {"img": img, "tex": tex, "mat": mat, "n": 0}
	drawn.set_meta("ffx02_dark", t)
	return t


static func _bind_index(drawn: MeshInstance3D, b: int) -> int:
	if b >= 0 and b < drawn.skin.get_bind_count() and drawn.skin.get_bind_bone(b) == b:
		return b   # the merge writes bind i for bone i
	for i in drawn.skin.get_bind_count():
		if drawn.skin.get_bind_bone(i) == b:
			return i
	return -1


static func _dark_set(drawn: MeshInstance3D, bi: int, kx: float) -> void:
	var t := _table(drawn, true)
	var was: float = (t.img as Image).get_pixel(bi, 0).r
	(t.img as Image).set_pixel(bi, 0, Color(kx, kx, kx))
	t.n = int(t.n) + (1 if was > 0.998 and kx <= 0.998 else 0) - (1 if was <= 0.998 and kx > 0.998 else 0)
	(t.tex as ImageTexture).update(t.img)
	_dark_show(drawn, t)


static func _dark_show(drawn: MeshInstance3D, t: Dictionary) -> void:
	if int(t.n) > 0:
		if drawn.material_overlay != t.mat:
			drawn.material_overlay = t.mat
	elif drawn.material_overlay == t.mat:
		drawn.material_overlay = null


## hulldmg _darken(): a merged part darkens through the table (true = done here). kx as hulldmg's own (0.45 = to 45% of its colour).
static func darken(m: MeshInstance3D, saved: Dictionary, kx: float) -> bool:
	if not (dark_on() and _part(m)):
		return false
	var drawn := _drawn_of(m)
	if drawn == null:
		return false
	var bi := _bind_index(drawn, int(m.get("bone")))
	if bi < 0:
		return false
	_dark_set(drawn, bi, clampf(kx, 0.0, 0.99))
	saved["ffx02_dark"] = true
	return true


## hulldmg reset(): the part's own colour back
static func undarken(m: MeshInstance3D, saved: Dictionary) -> void:
	if not saved.has("ffx02_dark") or not _part(m):
		return
	var drawn := _drawn_of(m)
	if drawn == null or not drawn.has_meta("ffx02_dark"):
		return
	var bi := _bind_index(drawn, int(m.get("bone")))
	if bi >= 0:
		_dark_set(drawn, bi, 1.0)


## hulldmg apply_to_model(): the wreck's fresh model gets the craft's darkened parts (same merge: same bones)
static func copy_dark(src_model: Node, dst_model: Node) -> void:
	if not dark_on() or src_model == null or dst_model == null:
		return
	var a := src_model.find_child("FFX02_SKINNED", true, false) as MeshInstance3D
	var b := dst_model.find_child("FFX02_SKINNED", true, false) as MeshInstance3D
	if a == null or b == null or a == b or not a.has_meta("ffx02_dark") or a.skin == null or b.skin == null or a.skin.get_bind_count() != b.skin.get_bind_count():
		return
	var ta: Dictionary = a.get_meta("ffx02_dark")
	var tb := _table(b, true)
	(tb.img as Image).copy_from(ta.img)
	tb.n = int(ta.n)
	(tb.tex as ImageTexture).update(tb.img)
	_dark_show(b, tb)


## gauges: the part's darken factor now (1.0 = untouched)
static func dark_of(m: MeshInstance3D) -> float:
	var drawn := _drawn_of(m)
	if drawn == null or not drawn.has_meta("ffx02_dark"):
		return 1.0
	var bi := _bind_index(drawn, int(m.get("bone")))
	return float(((drawn.get_meta("ffx02_dark") as Dictionary).img as Image).get_pixel(bi, 0).r) if bi >= 0 else 1.0


static func on() -> bool:
	return not control_off and (L.flag("ffx02_hullparts_v66") or load("res://fps/v68/perf68/perf68.gd").flag("pelmerge_v68"))   # V68 B1: the merged Drawbridge keeps its crumple / detach


static func _part(m) -> bool:
	return m != null and "part_aabb" in m and (m as MeshInstance3D).mesh == null


## hulldmg _parts(): leave this MeshInstance3D out of the part list? (the original rule: no mesh)
static func skip(m: MeshInstance3D) -> bool:
	if on():
		if m.skin != null and String(m.name) == "FFX02_SKINNED":
			return true    # the merge's drawing of all the parts: never one part itself
		if _part(m):
			return false
	return m.mesh == null


## hulldmg's box of a part (a merged part's own mesh box; the original get_aabb() otherwise)
static func aabb(m: MeshInstance3D) -> AABB:
	if on() and _part(m):
		return m.get("part_aabb")
	return m.get_aabb()


## hulldmg _detach(): the copy that tumbles away (a merged part: its triangles taken back out of the skinned mesh, in the part's own frame)
static func copy(mm: MeshInstance3D) -> MeshInstance3D:
	if not (on() and _part(mm)):
		return mm.duplicate() as MeshInstance3D
	var out := MeshInstance3D.new()
	out.name = String(mm.name) + "_piece"
	var sk = mm.get("skel")
	if sk == null:
		return out
	var drawn: MeshInstance3D = null
	for ch in (sk as Node).get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).skin != null:
			drawn = ch
	if drawn == null:
		return out
	var b := int(mm.get("bone"))
	var key := "%d|%d" % [drawn.mesh.get_instance_id(), b]
	if not _copies.has(key):
		_copies[key] = _extract(drawn, b)
	out.mesh = _copies[key]
	return out


static func _extract(drawn: MeshInstance3D, b: int) -> ArrayMesh:
	var am := ArrayMesh.new()
	var bind_xf: Transform3D = Transform3D.IDENTITY
	var sk: Skin = drawn.skin
	for i in sk.get_bind_count():
		if sk.get_bind_bone(i) == b:
			bind_xf = sk.get_bind_pose(i)
	if drawn.get_parent() != null and drawn.get_parent().has_method("bind_rest"):   # FFXGAPS V68: the bind pose as built (a squashed part's own carries a rotation)
		bind_xf = drawn.get_parent().call("bind_rest", b)
	var mesh := drawn.mesh
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var NN = a[Mesh.ARRAY_NORMAL]
		var UV = a[Mesh.ARRAY_TEX_UV]
		var CC = a[Mesh.ARRAY_COLOR]
		var BI: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var stride := BI.size() / maxi(1, V.size())
		var nb := bind_xf.basis.inverse().transposed()
		var any := false
		for j in range(0, I.size(), 3):
			if BI[I[j] * stride] != b:
				continue
			any = true
			for k in 3:
				var vi := I[j + k]
				if NN != null:
					st.set_normal((nb * (NN as PackedVector3Array)[vi]).normalized())
				if UV != null:
					st.set_uv((UV as PackedVector2Array)[vi])
				if CC != null and (CC as PackedColorArray).size() > vi:
					st.set_color((CC as PackedColorArray)[vi])
				st.add_vertex(bind_xf * V[vi])
		if any:
			st.set_material(mesh.surface_get_material(s))
			st.commit(am)
	return am


## hulldmg hull_row(): the swapped model's engine rows
static func hull_row(c, r: Dictionary) -> Dictionary:   # follows the model swap, merged or not (the R4b's engine names are the R4b's either way)
	var engfx: bool = c != null and String(c.get("actor_id")) == "pelican" and load("res://fps/v68/engfx/engfx.gd").on()   # ENGFX V68: the live D77 R4 has the R4b's engine names (PIVOT_ENGINE_REAR_L/R), not ForwardEngine/ThrustNozzle/EngineIntake
	if c == null or not L.flag("ffx02_hullparts_v66") and not _swapped(c) and not engfx:
		return r
	var id := String(c.get("actor_id")) if c.get("actor_id") != null else ""
	if not _swapped(c) and not engfx:
		return r
	var o: Dictionary = (L.value("hull_e2" if id == "vulture" and L.e2() else "hull", {}) as Dictionary).get(id, {})   # TRB-E2 (Claude2 7 Dec)
	for k in o:
		if not String(k).begins_with("_"):
			r[k] = o[k]
	return r


static func _swapped(c) -> bool:
	var t = c.get("tuning")
	return t is Dictionary and bool((t as Dictionary).get("ffx02_model_v66", false))
