extends RefCounted
## LABELFIX_V68 (playtest #118, 10 Dec 2026): on the 3D tactical map the "LAST SEEN" labels drew on top of "YOU" (and on each other) when a lost
## enemy group was last seen near you. ON: YOU and every LAST SEEN label take the first free spot (below, above, right, left, then stacked below),
## never on a last-seen diamond or another label. OFF = the old fixed offsets, byte-identical draw.
## Switch: env REACH_LABELFIX_V68=on|off, else data/v68/labelfix.json flags.labelfix_v68 (false). Fiction: a video game.
const DATA := "res://data/v68/labelfix.json"
const NAMES := "res://fps/v66/names/names.gd"
static var _flag = null
static var _data = null
static var last = null          ## gauge only: the last plan drawn {you: Rect2, ls: [Rect2], dia: [Rect2]}
static var control := ""        ## gauge red control: "nomove" = keep the old offsets inside plan()


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(DATA, FileAccess.READ)
		_data = JSON.parse_string(f.get_as_text()) if f != null else {}
		if not (_data is Dictionary):
			_data = {}
	return _data


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_LABELFIX_V68").to_lower()
		_flag = true if env in ["on", "1", "true"] else false if env in ["off", "0", "false"] else bool((data().get("flags", {}) as Dictionary).get("labelfix_v68", false))
	return bool(_flag)


static func reset() -> void:
	_flag = null
	_data = null
	last = null


static func _v(k: String, d: float) -> float:
	return float((data().get("values", {}) as Dictionary).get(k, d))


## the box a centred _label() string covers (at = centre of the baseline, as tacmap3d._label takes it)
static func box(font: Font, t: String, at: Vector2, fsize: int) -> Rect2:
	t = load(NAMES).t(t)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var pad := _v("pad_px", 2.0)
	var asc := font.get_ascent(fsize)
	var dsc := font.get_descent(fsize)
	return Rect2(Vector2(at.x - w * 0.5 - pad, at.y - asc - pad), Vector2(w + pad * 2.0, asc + dsc + pad * 2.0))


static func _hits(r: Rect2, taken: Array) -> bool:
	for o in taken:
		if r.intersects(o as Rect2):
			return true
	return false


## first free spot for a label around anchor q: default offset first, then above, right, left, then stacked further below
static func _place(font: Font, t: String, q: Vector2, fsize: int, below: float, above: float, taken: Array) -> Vector2:
	var w := box(font, t, Vector2.ZERO, fsize).size.x
	var side := w * 0.5 + _v("side_gap_px", 14.0)
	var tries: Array = [Vector2(0, below), Vector2(0, above), Vector2(side, 4), Vector2(-side, 4)]
	var step := _v("stack_step_px", 12.0)
	for k in int(_v("stack_max", 8)):
		tries.append(Vector2(0, below + step * float(k + 1)))
	if control == "nomove":
		tries = [Vector2(0, below)]
	for off in tries:
		if not _hits(box(font, t, q + off, fsize), taken):
			return q + off
	return q + (tries[tries.size() - 1] as Vector2)   # crowded beyond stack_max: last stack slot (still off YOU unless 9+ labels pile up)


## me = YOU anchor on screen (Vector2.INF when behind the camera); dq = last-seen diamond centres in contacts.last_seen() order (INF = not drawn).
## Returns {you: Vector2 (label at), ls: [Vector2 label at per dq entry]}; same offsets as tacmap3d's old code when nothing collides.
static func plan(font: Font, me: Vector2, dq: Array) -> Dictionary:
	var dh := _v("diamond_half_px", 10.0)
	var taken: Array = []
	var dia: Array = []
	for q in dq:
		if q != Vector2.INF:
			var r := Rect2(q - Vector2(dh, dh), Vector2(dh, dh) * 2.0)
			taken.append(r)
			dia.append(r)
	var you := me + Vector2(0, 26)
	var you_box := Rect2()
	if me != Vector2.INF:
		you = _place(font, "YOU", me, 11, 26.0, -16.0, taken)
		you_box = box(font, "YOU", you, 11)
		taken.append(you_box)
	var ls: Array = []
	var ls_box: Array = []
	for q in dq:
		if q == Vector2.INF:
			ls.append(Vector2.INF)
			continue
		var at := _place(font, "LAST SEEN", q, 9, 22.0, -14.0, taken)
		var b := box(font, "LAST SEEN", at, 9)
		taken.append(b)
		ls.append(at)
		ls_box.append(b)
	last = {"you": you_box, "ls": ls_box, "dia": dia, "has_you": me != Vector2.INF}
	return {"you": you, "ls": ls}


## gauge: any label box crossing YOU, another label or a diamond it does not belong to
static func overlaps(p: Dictionary) -> int:
	var n := 0
	var lab: Array = (p.ls as Array).duplicate()
	if bool(p.get("has_you", true)):
		lab.push_front(p.you)
	for i in lab.size():
		for j in range(i + 1, lab.size()):
			if (lab[i] as Rect2).intersects(lab[j]):
				n += 1
		for d in p.dia:
			if (lab[i] as Rect2).intersects(d):
				n += 1
	return n
