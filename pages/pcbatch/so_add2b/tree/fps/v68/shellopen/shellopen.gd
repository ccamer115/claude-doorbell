extends RefCounted
## SHELLOPEN_V68 (Claude2, 9 Dec 2026; Claude1 6252882643: "a walk-in shell stopping direct rounds in the ramp opening would be an INVISIBLE WALL").
## Fiction: a video game.
## The Trebuchet E2's shell (the collision file's convex "parts", layer 4) wraps the open air of its ramp opening: the doorway tunnel, the space under the
## tail above the lowered ramp and the troop bay. Walkers pass it (aboard.gd's collision exception), rounds did not: a player standing in the ramp mouth
## or in the bay could not be shot from outside, and their own rounds out of the ramp stopped in the air.
## While the ramp is down this swaps those parts for pieces cut to the drawn opening (data/v68/shellopen/vulture_e2_open_v68.json, made from the
## collision file 69eb44ca and the model posed ramp-down; every cut 2-5 cm inside the drawn faces) and switches off the shut-ramp part. Ramp up: the
## original parts come back. Both ways at the ramp clip's midpoint (below). Each piece keeps its part's damage zone (dmgzone_v66). Walking is untouched (layer 4 as before).
## Switch: shellopen_v68 (data/v68/shellopen/shellopen_v68.json "on"; env REACH_SHELLOPEN_V68=on|off). Off = nothing happens (the original shell).
## Guard: each listed part must match the file (point count + bounds within 2 mm), else nothing changes (a Vulture package or another E2 collision file).
## Hook: fps/v66/craftw1/aboard.gd ramp toggle (tools/hook_shellopen_v68.py).
## ADD1 (Claude1 03:08Z 9 Dec): the data file also cuts parts 22/23 (the side pods' wraps filled open air: the slab under each engine pod and the inner
## strip the rear shooters' lines pass; 5-8 cm off the drawn faces), swapped like the others; and its "add" list gives shapes that are ON while the ramp
## is down: the lowered ramp plate (part 4 carried by the drawn ramp's rest -> open motion, faces moved in 2.5 cm; part 4's transform and damage zone,
## so it takes damage like the hull). Ramp up: part 4 is back (the plate shape off). Lab reds only: REACH_SHELLOPEN_CONTROL=nopods (parts 22/23 not
## cut) or noplate (no "add" shapes).
## ADD2 (Claude1 04:12Z + 05:04Z 9 Dec: pod trim permanent in both ramp states; trim the remaining open air: pods, strip, gear well, part 8 under the
## shut ramp, part 7 under the hinge and the cockpit stair; a red per region). The data file's "always" list cuts parts 22/23 in BOTH ramp states (the
## pods' convex pieces now follow the drawn pod, strip and gear well); "replace_up" gives parts 7/8 cut to the shut ramp's top face, ON while the ramp
## is up (part 4 still shuts the opening); part 7's ramp-down set has its stair and hinge pieces split to the drawn faces. So the state is built when
## the craft is set up (ensure(), a second hook line in aboard.gd setup()), not at the first ramp change: the always pieces and the ramp-up set are on
## from the start. Lab reds only (REACH_SHELLOPEN_CONTROL, the data file's "lab" list): nopods, add1pods (ADD1's pod pieces, ramp down only), noup
## (parts 7/8 whole with the ramp up), oldstair / oldhinge (ADD1's single stair / hinge piece), oldp7 (ADD1's 29 part 7 pieces), nosetup (no
## build at set-up).
## ADD2b (SHOTTRI_V68, Claude1 07:17Z + 07:38Z 9 Dec: split SHOT collision from MOVE collision): with shottri_v68 on, rounds meet the drawn hull
## (fps/v68/shottri/shottri.gd, a shot-only body) and every shot query skips this convex shell, so the shell only has to serve walking, driving and
## cameras: _build then takes the data file's "shottri" set (ADD2's pods, ramp-up notches, ramp plate and part 7 re-cut OFF; part 7 back to
## SHELLOPEN's 29 pieces): 88 shapes with the ramp down, the 31 parts with it up. ensure() and ramp() also drive the shot body (built at set-up,
## its ramp pose swapped at the same moment as the shell), with or without shellopen_v68.
const DATA := "res://data/v68/shellopen/shellopen_v68.json"
const SHAPES := "res://data/v68/shellopen/vulture_e2_open_v68.json"
const META := "shellopen_v68"
const SHOTTRI := preload("res://fps/v68/shottri/shottri.gd")   # ADD2b
static var stats := {"built": 0, "pieces": 0, "added": 0, "always": 0, "up": 0, "opened": 0, "shut": 0, "refused": ""}


static func on() -> bool:
	var e := OS.get_environment("REACH_SHELLOPEN_V68").to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
	return d is Dictionary and bool(d.get("on", false))


## ADD2: aboard.gd setup() (second hook line): builds the state when the craft is set up, so the always pieces (the side pods) and the ramp-up set are
## on from the start. Nothing with the switch off or for another craft.
static func ensure(craft) -> void:
	if craft != null and on() and OS.get_environment("REACH_SHELLOPEN_CONTROL").to_lower() != "nosetup":   # nosetup: lab red only (built at the first ramp change, as ADD1)
		state(craft)
	SHOTTRI.ensure(craft)   # ADD2b: the shot body (nothing with shottri_v68 off)


## aboard.gd: the ramp starts down (open = true) or up (false). anim = the craft's ramp AnimationPlayer (the hook runs just before aboard.gd plays
## the clip): the shell changes at the clip's midpoint both ways (RAMP_OPEN 1.54 s -> 0.77 s), when the drawn ramp plate is half way, so neither a
## round through the closed-looking ramp nor a stop at the half-open mouth lasts more than half the clip. A newer call cancels a pending change.
## null anim or no ramp clip (the lab stand-in): at once.
static func ramp(craft, open: bool, anim = null) -> void:
	if craft == null:
		return
	var st = state(craft) if on() else null
	SHOTTRI.ensure(craft)   # ADD2b: the shot body (nothing with shottri_v68 off)
	var tri = craft.get_meta(SHOTTRI.META) if (craft as Object).has_meta(SHOTTRI.META) else null
	if not (st is Dictionary) and not (tri is Dictionary):
		return
	var cell: Dictionary = st if st is Dictionary else tri
	cell.seq = int(cell.get("seq", 0)) + 1
	var wait := _clip_len(anim) * 0.5
	if wait <= 0.0 or not (craft as Node).is_inside_tree():
		_apply_both(craft, st, open)
		return
	var s: int = int(cell.seq)
	(craft as Node).get_tree().create_timer(wait, false, true).timeout.connect(func() -> void:
		if is_instance_valid(craft) and int(cell.seq) == s:
			_apply_both(craft, st, open))


## the convex shell (shellopen_v68) and the shot body (ADD2b) change together
static func _apply_both(craft, st, open: bool) -> void:
	if st is Dictionary:
		_apply(st, open)
	SHOTTRI.set_open(craft, open)


## the ramp clip's length in seconds (the player's assigned clip, else its first clip named *RAMP*); 0 = none
static func _clip_len(anim) -> float:
	if anim == null or not is_instance_valid(anim) or not (anim is AnimationPlayer):
		return 0.0
	var ap := anim as AnimationPlayer
	var nm := String(ap.assigned_animation)
	if nm == "" or not ap.has_animation(nm):
		nm = ""
		for n in ap.get_animation_list():
			if String(n).to_upper().contains("RAMP"):
				nm = String(n)
				break
	if nm == "":
		return 0.0
	return float(ap.get_animation(nm).length) / maxf(absf(float(ap.speed_scale)), 0.01)


## The craft's pieces, built once (a Dictionary), or null when the craft is not the E2 this file was cut for (stats.refused says why).
static func state(craft):
	if (craft as Object).has_meta(META):
		return craft.get_meta(META)
	var st = _build(craft)
	craft.set_meta(META, st)
	return st


static func is_open(craft) -> bool:
	var st = (craft as Object).get_meta(META, null) if craft != null else null
	return st is Dictionary and bool(st.open)


static func _apply(st: Dictionary, open: bool) -> void:
	if bool(st.open) == open:
		return
	_flags(st, open)
	stats[("opened" if open else "shut")] = int(stats[("opened" if open else "shut")]) + 1


## every shape's flag from scratch (ADD2): a part listed for the ramp-down set is off while open, one listed for the ramp-up set is off while shut, an
## "always" part is off; the ramp-down pieces are on while open, the ramp-up pieces while shut, the always pieces always.
static func _flags(st: Dictionary, open: bool) -> void:
	st.open = open
	for c in st.orig + st.orig_up + st.orig_always:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", (c in st.orig_always) or (open and c in st.orig) or (not open and c in st.orig_up))
	for c in st.pieces:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", not open)
	for c in st.up:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", open)
	for c in st.always:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", false)


static func _shells(craft) -> Array:
	var p = craft.get("parts")
	if p is Array and not (p as Array).is_empty():
		return p
	var out := []   # the lab stand-in (tests/v68/edgecaps/e2_fakecraft.gd): its convex children, in file order
	for c in (craft as Node).get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
			out.append(c)
	return out


static func _refuse(why: String):
	stats.refused = why
	push_warning("SHELLOPEN_V68: " + why + "; the shell stays as it is")
	return null


static func _matches(c, want: Dictionary) -> bool:
	if not (c is CollisionShape3D) or not ((c as CollisionShape3D).shape is ConvexPolygonShape3D):
		return false
	var pts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
	if pts.size() != int(want.npoints):
		return false
	var lo := pts[0]
	var hi := pts[0]
	for q in pts:
		lo = lo.min(q)
		hi = hi.max(q)
	var a: Array = want.aabb
	var wlo := Vector3(float(a[0][0]), float(a[0][1]), float(a[0][2]))
	var whi := Vector3(float(a[1][0]), float(a[1][1]), float(a[1][2]))
	var dl := (lo - wlo).abs()
	var dh := (hi - whi).abs()
	return maxf(dl.x, maxf(dl.y, dl.z)) <= 0.002 and maxf(dh.x, maxf(dh.y, dh.z)) <= 0.002


static func _piece(craft, like: CollisionShape3D, piece: Array, nm: String, off: bool) -> CollisionShape3D:
	var v := PackedVector3Array()
	for q in piece:
		v.append(Vector3(float(q[0]), float(q[1]), float(q[2])))
	var s := ConvexPolygonShape3D.new()
	s.points = v
	var c := CollisionShape3D.new()
	c.name = nm
	c.shape = s
	c.transform = like.transform
	c.disabled = off
	if like.has_meta("dmgzone_v66"):
		c.set_meta("dmgzone_v66", like.get_meta("dmgzone_v66"))
	(craft as Node).add_child(c)
	return c


static func _build(craft):
	if String(craft.get("actor_id")) != "vulture":
		return null
	if not FileAccess.file_exists(SHAPES):
		return _refuse("no " + SHAPES)
	var d = JSON.parse_string(FileAccess.get_file_as_string(SHAPES))
	if not (d is Dictionary):
		return _refuse("unreadable " + SHAPES)
	var shells := _shells(craft)
	var st := {"open": false, "seq": 0, "orig": [], "pieces": [], "orig_up": [], "up": [], "orig_always": [], "always": []}
	var ctl := OS.get_environment("REACH_SHELLOPEN_CONTROL").to_lower()   # lab reds only: noplate (ADD1) and the data file's "lab" entries (ADD2)
	var lab: Dictionary = ((d.get("lab", {}) as Dictionary).get(ctl, {}) as Dictionary) if ctl != "" else {}
	if ctl == "" and SHOTTRI.on():   # ADD2b: shots go to the shot body; the shell serves walking, driving and cameras (88 ramp down / 31 up)
		lab = d.get("shottri", {}) as Dictionary
	var rep: Array = (d.get("replace", []) as Array).duplicate(true) + (lab.get("replace_add", []) as Array)
	for sw in lab.get("replace_swap", []):   # lab: a part's ramp-down pieces with some taken out and others put in (ADD1's stair / hinge piece)
		for want in rep:
			if int(want.part) == int(sw.part):
				var keep := []
				for i in (want.pieces as Array).size():
					if not (float(i) in (sw.drop as Array)):
						keep.append(want.pieces[i])
				want.pieces = keep + (sw.add as Array)
	var alw: Array = []
	for want in d.get("always", []):
		if not (float(want.part) in (lab.get("always_off", []) as Array)):
			alw.append(want)
	var upl: Array = []
	for want in d.get("replace_up", []):
		if not (float(want.part) in (lab.get("up_off", []) as Array)):
			upl.append(want)
	for want in (d.get("shut", []) as Array) + rep + alw + upl:
		var i := int(want.part)
		if i >= shells.size() or not _matches(shells[i], want):
			return _refuse("part %d does not match the file (another collision file than %s)" % [i, String(d.get("collision_sha256", "?")).left(8)])
	for want in d.get("add", []):   # ADD1: the part an added shape copies (transform, damage zone) must be there
		if int(want.like) >= shells.size() or not (shells[int(want.like)] is CollisionShape3D):
			return _refuse("add %s: no part %d" % [String(want.get("name", "?")), int(want.like)])
	for want in d.get("shut", []):
		st.orig.append(shells[int(want.part)])
	for want in rep:
		var orig: CollisionShape3D = shells[int(want.part)]
		st.orig.append(orig)
		var k := 0
		for piece in want.pieces:
			st.pieces.append(_piece(craft, orig, piece, "ShellOpenV68_%d_%d" % [int(want.part), k], true))
			k += 1
	var n_rep: int = st.pieces.size()
	for want in ([] if (ctl == "noplate" or bool(lab.get("add_off", false))) else d.get("add", [])):   # ADD1: shapes ON while the ramp is down (the lowered ramp plate), like part `like`
		var like: CollisionShape3D = shells[int(want.like)]
		var k2 := 0
		for piece in want.pieces:
			st.pieces.append(_piece(craft, like, piece, "ShellOpenV68_add_%s_%d" % [String(want.get("name", "shape")), k2], true))
			k2 += 1
	for want in upl:   # ADD2: ON while the ramp is up (parts 7/8 cut to the shut ramp's top face)
		var ou: CollisionShape3D = shells[int(want.part)]
		st.orig_up.append(ou)
		var k3 := 0
		for piece in want.pieces:
			st.up.append(_piece(craft, ou, piece, "ShellOpenV68_up_%d_%d" % [int(want.part), k3], false))
			k3 += 1
	for want in alw:   # ADD2: ON in both ramp states (the side pods 22/23)
		var oa: CollisionShape3D = shells[int(want.part)]
		st.orig_always.append(oa)
		var k4 := 0
		for piece in want.pieces:
			st.always.append(_piece(craft, oa, piece, "ShellOpenV68_always_%d_%d" % [int(want.part), k4], false))
			k4 += 1
	_flags(st, false)   # the ramp starts up (aboard.gd ramp_open = false): the ramp-up set and the always pieces on from now
	stats.built = int(stats.built) + 1
	stats.pieces = int(stats.pieces) + n_rep
	stats.added = int(stats.added) + st.pieces.size() - n_rep
	stats.always = int(stats.always) + (st.always as Array).size()
	stats.up = int(stats.up) + (st.up as Array).size()
	return st
