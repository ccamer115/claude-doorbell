## V65 HUD2 (S-2026-11-25-V65): draws Astra's FMX-02 Stage 2 r01 pieces onto the V64 unified HUD. Fiction (a video game).
## Every call returns true (or draws) only when its piece is active (loader.active(id): hud2_v65 on, unified style, the piece set to NEW); false = the V64 vector stand-in draws as before.
## The hooks in the V64 files are one marked line each (# V65 HUD2). Views: first person only (the commander's view has no unified HUD: gap row G-HUD2-1).
## A piece is drawn whole or not at all: a missing texture makes its function return false before anything is drawn (Astra: keep the entire original renderer for that piece).
## Scale: one logical px = viewport height / 720 px (Astra's 1x canvas is 1280x720); the 2x textures are picked from 1300 px high.
extends RefCounted

const L := preload("res://fps/v65/hud2/loader.gd")
const Art := preload("res://fps/v65/hud2/art_fmx02.gd")
const Hostile := preload("res://client/v64/hostile/loader.gd")

const BEARINGS := ["front", "front_right", "right", "rear_right", "rear", "rear_left", "left", "front_left"]
const GUN_ART := {"assault_rifle": "assault_rifle", "battle_rifle": "battle_rifle", "shotgun": "shotgun", "sidearm": "sidearm", "pistol": "sidearm", "magnum": "sidearm",
	"carbine": "carbine", "plasma_pistol": "plasma_pistol", "plasma_rifle": "plasma_rifle", "needle": "needle", "needler": "needle"}

## the notice queue (M6 trials): [{kind, text, t0}] drawn bottom centre; the warning has no live provider yet (gap row), the gauge and a dev call push it
static var notices: Array = []
static var _last_announce_t := -1.0
static var drawn := {}                    ## piece id -> frames it drew (gauges read this)


# ---------------------------------------------------------------- helpers
static func prep(hud: CanvasItem) -> void:
	Art.density = 2 if hud.get_viewport_rect().size.y >= 1300.0 else 1


static func u(hud: CanvasItem) -> float:
	return hud.get_viewport_rect().size.y / float(L.value("design_height_px", 720))


static func _fac(hud: Object) -> String:
	return String(hud.call("_fac")) if hud.has_method("_fac") else "unsc"


static func _mark(piece: String) -> void:
	drawn[piece] = int(drawn.get(piece, 0)) + 1


static func _font(hud: CanvasItem) -> Font:
	var f = hud.get("font")
	return f if f is Font else ThemeDB.fallback_font


## one frame of an art id with its pivot at `at`. s = screen px per logical px (default: the HUD scale), clip = a sub-rect of the canvas in logical px.
static func blit(hud: CanvasItem, id: String, at: Vector2, mod := Color.WHITE, rot := 0.0, s := -1.0, clip := Rect2()) -> bool:
	var a := Art.get_art(id)
	if a.is_empty():
		return false
	if s < 0.0:
		s = u(hud)
	var d := float(a.d)
	var tex: Texture2D = a.tex
	var src := Rect2(Vector2.ZERO, tex.get_size())
	if clip.size.x > 0.0 and clip.size.y > 0.0:
		src = Rect2(clip.position * d, clip.size * d).intersection(src)
		if src.size.x <= 0.0 or src.size.y <= 0.0:
			return true
	var dst := Rect2((src.position - (a.pivot_px as Vector2)) / d * s, src.size / d * s)
	hud.draw_set_transform(at, rot, Vector2.ONE)
	hud.draw_texture_rect_region(tex, dst, src, mod)
	hud.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Art.count(id)
	return true


## a 9-slice plate: margins [left, top, right, bottom] in logical px stay unstretched, the centre stretches
static func nine(hud: CanvasItem, id: String, dst: Rect2, mod := Color.WHITE) -> bool:
	var a := Art.get_art(id)
	if a.is_empty():
		return false
	var d := float(a.d)
	var tex: Texture2D = a.tex
	var m: Array = Art.num(id, "slice_margins_px_1x", [10, 7, 11, 7])
	var s := u(hud)
	var ml := float(m[0]) * d
	var mt := float(m[1]) * d
	var mr := float(m[2]) * d
	var mb := float(m[3]) * d
	var ts := tex.get_size()
	var sx := [0.0, ml, ts.x - mr, ts.x]
	var sy := [0.0, mt, ts.y - mb, ts.y]
	var dx := [dst.position.x, dst.position.x + ml / d * s, dst.end.x - mr / d * s, dst.end.x]
	var dy := [dst.position.y, dst.position.y + mt / d * s, dst.end.y - mb / d * s, dst.end.y]
	for j in 3:
		for i in 3:
			var sr := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			var dr := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if sr.size.x > 0.0 and sr.size.y > 0.0 and dr.size.x > 0.0 and dr.size.y > 0.0:
				hud.draw_texture_rect_region(tex, dr, sr, mod)
	Art.count(id)
	return true


static func _have(ids: Array) -> bool:
	for id in ids:
		if Art.get_art(String(id)).is_empty():
			return false
	return true


# ---------------------------------------------------------------- C1 damage edge
## directional masks: a shield hit draws the blue shield presentation, a shield-down or body hit the neutral coverage mask (no red body flash: Costa 24 Nov).
## Returns true when it owns the edge (the V64 shader glow steps aside). Called from feel_hud_art._draw_edges and _glow_tick.
static func edges(hud: CanvasItem, sz: Vector2) -> bool:
	if not L.active("edge"):
		return false
	prep(hud)
	var peak := float(L.value("edge", {}).get("peak_alpha", 0.36))
	var fade := float(L.value("edge", {}).get("fade_s", 0.5))
	var tint: Array = L.value("edge", {}).get("neutral_tint", [1.0, 0.93, 0.86])
	var t := float(hud.get("_t"))
	var drew := false
	for e in (hud.get("dmg") as Array):
		var age := t - float(e.t)
		if age > fade or age < 0.0:
			continue
		var a := clampf(1.0 - age / fade, 0.0, 1.0) * peak
		var ang: float = hud.call("_screen_dir", e.from)
		var pos := fposmod(ang / (PI * 0.25), 8.0)
		var i0 := int(floorf(pos)) % 8
		var w: float = pos - floorf(pos)
		var kind := "coverage" if bool(e.down) else "shield_blue"
		var col := Color(float(tint[0]), float(tint[1]), float(tint[2]), 1.0) if kind == "coverage" else Color.WHITE
		for pair in [[i0, 1.0 - w], [(i0 + 1) % 8, w]]:
			if float(pair[1]) <= 0.01:
				continue
			var id := "edge/%s/%s" % [kind, BEARINGS[int(pair[0])]]
			var ar := Art.get_art(id)
			if ar.is_empty():
				continue
			hud.draw_texture_rect(ar.tex, Rect2(Vector2.ZERO, sz), false, Color(col.r, col.g, col.b, a * float(pair[1])))
			Art.count(id)
			drew = true
	if drew:   # marked only when a mask was really blitted (an event is on screen)
		_mark("edge")
	return true


# ---------------------------------------------------------------- C3 shield, C4 health
static func _vit_at(hud: CanvasItem, sz: Vector2) -> Vector2:
	return Vector2(sz.x * 0.5, float(L.value("vitals", {}).get("top_px", 44.0)) * float(hud.get("k")))


static func _fill(hud: CanvasItem, id: String, at: Vector2, f: float) -> void:
	var ur := Art.used(id)
	var cs := Art.size_of(id)
	blit(hud, id, at, Color.WHITE, 0.0, -1.0, Rect2(0, 0, ur.position.x + ur.size.x * clampf(f, 0.0, 1.0), cs.y))


## the shield: faction frame accent, track, fill clipped left to right by the shield fraction, and the depleted outline blinking while empty. true = drawn.
static func shield(hud: CanvasItem, sz: Vector2) -> bool:
	if not L.active("shield"):
		return false
	prep(hud)
	var fac := _fac(hud)
	var pre := "vitals/%s/" % fac
	if not _have([pre + "shield_track", pre + "shield_fill", pre + "shield_empty", pre + "frame_accent"]):
		return false
	var dir = hud.get("dir")
	var at := _vit_at(hud, sz)
	blit(hud, pre + "frame_accent", at)
	blit(hud, pre + "shield_track", at)
	var smax := float(dir.get("p_shield_max"))
	if smax > 0.0:
		var f := clampf(float(dir.get("p_shield")) / smax, 0.0, 1.0)
		if f > 0.0:
			_fill(hud, pre + "shield_fill", at, f)
		else:
			var vv: Dictionary = L.value("vitals", {})
			var t := float(hud.get("_t"))
			if fmod(t, float(vv.get("blink_period_s", 0.5))) < float(vv.get("blink_on_s", 0.25)):
				blit(hud, pre + "shield_empty", at)
	_mark("shield")
	return true


## health: two curved parts with a permanent centre gap, each clipped left to right (0..50 % the left part, 50..100 % the right). true = drawn.
static func health(hud: CanvasItem, sz: Vector2) -> bool:
	if not L.active("health"):
		return false
	prep(hud)
	var pre := "vitals/%s/" % _fac(hud)
	if not _have([pre + "health_left_track", pre + "health_left_fill", pre + "health_right_track", pre + "health_right_fill"]):
		return false
	var dir = hud.get("dir")
	var at := _vit_at(hud, sz)
	var h := clampf(float(dir.call("health")) / 100.0, 0.0, 1.0)
	blit(hud, pre + "health_left_track", at)
	blit(hud, pre + "health_right_track", at)
	var f1 := clampf(h / 0.5, 0.0, 1.0)
	var f2 := clampf((h - 0.5) / 0.5, 0.0, 1.0)
	if f1 > 0.0:
		_fill(hud, pre + "health_left_fill", at, f1)
	if f2 > 0.0:
		_fill(hud, pre + "health_right_fill", at, f2)
	_mark("health")
	return true


# ---------------------------------------------------------------- C5 / M5 kill feed
static func _fit(font: Font, s: String, px: int, maxw: float) -> String:
	if font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= maxw:
		return s
	var t := s
	while t.length() > 1 and font.get_string_size(t + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > maxw:
		t = t.substr(0, t.length() - 1)
	return t + "…"


## the content-fit plate row: killer, arrow, victim (shortened first when the row would pass the 198 px design width), a 9 px gap, the points beside the victim. true = drawn.
static func feed(hud: CanvasItem, sz: Vector2) -> bool:
	if not L.active("feed"):
		return false
	prep(hud)
	var pid := "feed/%s/plate" % _fac(hud)
	if Art.get_art(pid).is_empty():
		return false
	var fv: Dictionary = L.value("feed", {})
	var hold := float(fv.get("hold_s", 3.0))
	var fade := float(fv.get("fade_s", 0.5))
	var s := u(hud)
	var inset := float(fv.get("inset_px", 7)) * s
	var gap := float(fv.get("gap_px", 9)) * s
	var tp: Dictionary = fv.get("type_px", {})
	var npx := int(round(float(tp.get("name", 10)) * s))
	var ppx := int(round(float(tp.get("points", 11)) * s))
	var rowmax: Array = Art.num(pid, "design_plate_wh_px_1x", [198, 25])
	var maxw := float(rowmax[0]) * s
	var h := float(rowmax[1]) * s
	var pitch := float(fv.get("row_pitch_px", 29)) * s
	var font := _font(hud)
	var t := float(hud.get("_t"))
	var y := sz.y * 0.36
	var x := 18.0 * float(hud.get("k"))
	var drew_row := false
	for row in (hud.get("feed_rows") as Array):
		var age := t - float(row.t)
		var a := 1.0 if age <= hold else clampf(1.0 - (age - hold) / fade, 0.0, 1.0)
		var ka: String = load("res://fps/v66/names/names.gd").t(String(row.a))   # J-111 names_v1 (kill feed)
		var arrow := " ▸ "
		var kb: String = load("res://fps/v66/names/names.gd").t(String(row.b))   # J-111 names_v1
		var ptxt := String(hud.call("_pts_text", row))
		var wp := font.get_string_size(ptxt, HORIZONTAL_ALIGNMENT_LEFT, -1, ppx).x if ptxt != "" else 0.0
		var wa := font.get_string_size(ka, HORIZONTAL_ALIGNMENT_LEFT, -1, npx).x
		var war := font.get_string_size(arrow, HORIZONTAL_ALIGNMENT_LEFT, -1, npx).x
		var avail := maxw - 2.0 * inset - wa - war - ((gap + wp) if ptxt != "" else 0.0)
		kb = _fit(font, kb, npx, maxf(avail, 20.0 * s))   # the victim shortens first; the event and the points stay whole
		var wb := font.get_string_size(kb, HORIZONTAL_ALIGNMENT_LEFT, -1, npx).x
		var w := inset * 2.0 + wa + war + wb + ((gap + wp) if ptxt != "" else 0.0)
		nine(hud, pid, Rect2(Vector2(x, y), Vector2(w, h)), Color(1, 1, 1, a))
		var by := y + h * 0.5 + float(npx) * 0.36
		var tx := x + inset
		hud.draw_string(font, Vector2(tx, by), ka, HORIZONTAL_ALIGNMENT_LEFT, -1, npx, Color(hud.call("_team_col", String(row.at)), a))
		tx += wa
		hud.draw_string(font, Vector2(tx, by), arrow, HORIZONTAL_ALIGNMENT_LEFT, -1, npx, Color(1, 1, 1, 0.7 * a))
		tx += war
		hud.draw_string(font, Vector2(tx, by), kb, HORIZONTAL_ALIGNMENT_LEFT, -1, npx, Color(hud.call("_team_col", String(row.bt)), a))
		tx += wb + gap
		if ptxt != "" and bool(hud.get("dir").prof.get("feed_points")):
			hud.draw_string(font, Vector2(tx, y + h * 0.5 + float(ppx) * 0.36), ptxt, HORIZONTAL_ALIGNMENT_LEFT, -1, ppx, Color(1.0, 0.86, 0.35, a))
		y += pitch
		drew_row = true
	if drew_row:   # marked only when a row was really drawn
		_mark("feed")
	return true


# ---------------------------------------------------------------- C6 medals
## the emblem pops (1.13 x, relaxing in 0.18 s), holds, fades; the localised title is drawn under it. true = this piece owns the medal (also once it has faded),
## false = the vector badge draws (piece off, or a medal id with no emblem: G-HUD2-3).
static func medal(hud: CanvasItem, c: Vector2) -> bool:
	if not L.active("medal"):
		return false
	var mid := String(hud.get("medal_id"))
	if mid == "":
		return false
	var mv: Dictionary = L.value("medal", {})
	var em := String((mv.get("map", {}) as Dictionary).get(mid, ""))
	var id := "medals/%s/%s" % [_fac(hud), em]
	prep(hud)
	if em == "" or Art.get_art(id).is_empty():
		return false
	var age := float(hud.get("_t")) - float(hud.get("medal_t"))
	var hold := float(mv.get("hold_s", 1.62))
	var fade := float(mv.get("fade_s", 0.4))
	if age < 0.0 or age > hold + fade:
		return true
	var a := 1.0 if age <= hold else clampf(1.0 - (age - hold) / fade, 0.0, 1.0)
	var pop := 1.0 + (float(mv.get("pop_peak", 1.13)) - 1.0) * clampf(1.0 - age / float(mv.get("pop_relax_s", 0.18)), 0.0, 1.0)
	var k := float(hud.get("k"))
	var at := c + Vector2(0, 150.0 * k)
	blit(hud, id, at, Color(1, 1, 1, a), 0.0, u(hud) * pop)
	var label := mid.replace("_", " ").to_upper()
	hud.call("_txt", at + Vector2(-110.0 * k, 38.0 * u(hud) + 20.0 * k), label, 15, Color(1.0, 0.92, 0.62, a), HORIZONTAL_ALIGNMENT_CENTER, 220.0 * k)
	_mark("medal")
	return true


# ---------------------------------------------------------------- C2 radar housing
## the hex face and the 15 m guide ring in place of the vector housing; walls and contacts stay the V64 radar's (G-HUD2-2). c = hex centre, circ = hex circumradius,
## fr = frame width, inr = inradius (all px). true = drawn.
static func radar_housing(hud: CanvasItem, c: Vector2, circ: float, fr: float, inr: float) -> bool:
	if not L.active("radar"):
		return false
	prep(hud)
	var hid := "radar/%s/hex_face" % _fac(hud)
	var gid := "radar/shared/guide"
	if not _have([hid, gid]):
		return false
	var ur := Art.used(hid)
	var gu := Art.used(gid)
	if ur.size.x <= 0.0 or gu.size.x <= 0.0:
		return false
	var s_h := (2.0 * (circ + fr)) / ur.size.x   # the art's hex width = the radar's frame width
	var hc := Art.get_art(hid)
	# the used rect's centre sits on the hex centre (the art is symmetric); shift by the pivot offset so the hex lands exactly on c
	var shift := ((ur.position + ur.size * 0.5) - (hc.pivot_px as Vector2) / float(hc.d)) * s_h
	blit(hud, hid, c - shift, Color.WHITE, 0.0, s_h)
	var s_g := (inr * 0.5) / (gu.size.x * 0.5)   # the guide ring is the 15 m ring: half the 30 m radius
	var ga := Art.get_art(gid)
	var gshift := ((gu.position + gu.size * 0.5) - (ga.pivot_px as Vector2) / float(ga.d)) * s_g
	blit(hud, gid, c - gshift, Color.WHITE, 0.0, s_g)
	_mark("radar")
	return true


# ---------------------------------------------------------------- M1 spot marker
## the spot chevrons in place of the vector arrows: near / far on screen (50 m split), vehicle, occluded (no clear line from the eye), offscreen (turned to point the way).
## `hud` is fps/v64/spot/hud.gd; arrows = its per-frame list. true = drawn (the vector arrows step aside). Camo (needs the target's cloak state) is G-HUD2-4.
static func spot(hud: Control, arrows: Array) -> bool:
	if not L.active("spot"):
		return false
	prep(hud)
	for id in ["spot/near", "spot/far", "spot/occluded", "spot/offscreen", "spot/vehicle"]:
		if Art.get_art(String(id)).is_empty():
			return false
	var SpotM = load("res://fps/v64/spot/spot.gd")
	var cam: Camera3D = SpotM.camera_of(hud.get("game")) if hud.get("game") != null else null
	var s := u(hud)
	for a in arrows:
		var p: Vector2 = a.pos
		if not bool(a.on_screen):
			blit(hud, "spot/offscreen", p, Color.WHITE, (a.dir as Vector2).angle(), s)
			continue
		var n = instance_from_id(int(a.target))
		var id := "spot/near"
		if n is Node3D and cam != null:
			var dist := cam.global_position.distance_to((n as Node3D).global_position)
			if load("res://fps/v58/vehdmg_v58.gd").is_vehicle(n):
				id = "spot/vehicle"
			elif dist > 50.0:
				id = "spot/far"
			if not SpotM.sees(hud.get("game"), cam.global_position, n, SpotM.aim_point(n)):
				id = "spot/occluded"
		blit(hud, id, p + Vector2(0, -14.0 * s), Color.WHITE, 0.0, s)
	_mark("spot")
	return true


# ---------------------------------------------------------------- M2 / M3 gun profile and grenade counts
## the approved FINAL gun profile above the armament plate's number, and the two grenade slots with their counts (0..4). plate_tl = the plate's top-left (px). Called from
## feel_hud_art._draw_ammo (the plate itself is FMX-01's, byte-identical here). Draws nothing when the piece is off or the gun has no profile.
static func weapon(hud: CanvasItem, plate_tl: Vector2, rifle: Node) -> void:
	if not L.active("weapon") or rifle == null:
		return
	prep(hud)
	var k := float(hud.get("k"))
	var wid := String(rifle.get("wid")) if rifle.get("wid") != null else ""
	var gid := String(GUN_ART.get(wid, ""))
	if gid != "" and blit(hud, "weapons/" + gid, plate_tl + Vector2(18.0 * k + 67.0 * k, 52.0 * k + 26.0 * k), Color(1, 1, 1, 0.92), 0.0, k * 0.7):
		_mark("weapon")
	var arms = hud.get_tree().get_first_node_in_group("arms_v58") if hud.is_inside_tree() else null
	if arms == null:
		return
	var gr: Dictionary = arms.get("grenades") if arms.get("grenades") != null else {}
	var sel := String(arms.get("gsel")) if arms.get("gsel") != null else "frag"
	var fac := _fac(hud)
	var slot := 0
	for tp in ["frag", "plasma"]:
		var n := clampi(int(gr.get(tp, 0)), 0, 4)
		var at := plate_tl + Vector2((24.0 + 62.0 * slot) * k, 108.0 * k)
		blit(hud, "armament/%s/grenade_glyph" % fac, at, Color(1, 1, 1, 1.0 if n > 0 else 0.35), 0.0, k * 0.55)
		hud.call("_txt", at + Vector2(14.0 * k, 5.0 * k), "x%d" % n, 13, Color(1, 1, 1, 0.9 if n > 0 else 0.4))
		if tp == sel:
			blit(hud, "armament/%s/selected_underline" % fac, at + Vector2(-10.0 * k, 13.0 * k), Color.WHITE, 0.0, k * 0.8)
		slot += 1
	_mark("weapon")


# ---------------------------------------------------------------- M4 reticle (trial)
## the trial reticle set, one core (neutral, or hostile on a target in range) plus hostile corners; the state comes from the real bloom (feel_hud_art._reticle_state).
## Unknown gun, scoped ADS or a missing part: false, and the V64 reticle draws. true = drawn.
static func reticle(hud: CanvasItem, c: Vector2, st: String, hostile: bool, corners: bool) -> bool:
	if not L.active("reticle"):
		return false
	var rifle = hud.get("dir").get("rifle")
	var wid := String(rifle.get("wid")) if rifle != null and rifle.get("wid") != null else "assault_rifle"
	var gid := String(GUN_ART.get(wid, ""))
	if gid == "":
		return false
	prep(hud)
	var core := "trial/reticles/%s/%s_%s" % [gid, st, "hostile" if hostile else "neutral"]
	var cor := "trial/reticles/%s/%s_corners" % [gid, st]
	if not _have([core]) or (corners and hostile and Art.get_art(cor).is_empty()):
		return false
	blit(hud, core, c)
	if corners and hostile:
		blit(hud, cor, c)
	_mark("reticle")
	return true


# ---------------------------------------------------------------- M6 notices (trials)
## t0 < -50 = stamped with the HUD clock when it first draws (the spot HUD and the feel HUD keep different clocks)
static func push(kind: String, text: String, t0 := -99.0) -> void:
	notices.append({"kind": kind, "text": text, "t0": t0})
	while notices.size() > 3:
		notices.pop_front()


static func _piece_for(kind: String) -> String:
	return {"announcement": "announce", "objective": "objective", "enemy_warning": "warning"}.get(kind, "")


## one notice plate, text centred, the plate fitted to the text. Returns the plate rect.
static func _plate(hud: CanvasItem, kind: String, text: String, centre_x: float, bottom_y: float, a: float) -> Rect2:
	var nv: Dictionary = L.value("notice", {})
	var id := "notices/%s/%s" % [_fac(hud), kind]
	var s := u(hud)
	var inset := float(nv.get("text_inset_px", 8)) * s
	var px := int(round(12.0 * s))
	var font := _font(hud)
	var wd: Array = Art.num(id, "design_plate_wh_px_1x", [356, 36])
	text = load("res://fps/v66/names/names.gd").t(text)   # J-111 names_v1 (notices)
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var w := minf(maxf(tw + 2.0 * inset, 120.0 * s), 2.0 * float(wd[0]) * s)
	var h := float(wd[1]) * s
	var r := Rect2(Vector2(centre_x - w * 0.5, bottom_y - h), Vector2(w, h))
	nine(hud, id, r, Color(1, 1, 1, a))
	var col := Color(Hostile.red(), a) if (kind == "enemy_warning" or kind == "announcement") else Color(1, 1, 1, 0.95 * a)
	hud.draw_string(font, Vector2(r.position.x + (w - tw) * 0.5, r.position.y + h * 0.5 + float(px) * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	return r


## the queue, drawn from the unified HUD's _draw. Only the active trial pieces' kinds draw.
static func notices_draw(hud: CanvasItem, sz: Vector2) -> void:
	if notices.is_empty():
		return
	var nv: Dictionary = L.value("notice", {})
	var t := float(hud.get("_t"))
	var life := float(nv.get("life_s", 4.0))
	var fl := float(nv.get("fade_last_s", 1.0))
	var s := u(hud)
	var y := sz.y - float(nv.get("bottom_inset_px", 96)) * s
	var keep: Array = []
	for n in notices:
		if float(n.t0) < -50.0:
			n.t0 = t
		var age := t - float(n.t0)
		if age > life:
			continue
		keep.append(n)
		var pc := _piece_for(String(n.kind))
		if pc == "" or not L.active(pc):
			continue
		prep(hud)
		if Art.get_art("notices/%s/%s" % [_fac(hud), String(n.kind)]).is_empty():
			continue
		var a := 1.0 if age <= life - fl else clampf((life - age) / fl, 0.0, 1.0)
		var r := _plate(hud, String(n.kind), String(n.text), sz.x * 0.5, y, a)
		y = r.position.y - 6.0 * s
		_mark(pc)
	notices = keep


## M6-A provider: the spot key's short answer (the V64 spot HUD's last_text). Pushes once per text and returns true while the announcement trial owns it (the vector text steps aside).
static func announce(text_t: float, text: String, _now: float) -> bool:
	if not L.active("announce") or text == "":
		return false
	if text_t != _last_announce_t:
		_last_announce_t = text_t
		push("announcement", text)
	return true


## M6-O: the objective plate behind the mapb strip's text (the strip's own lines are the provider). Draws under the text; returns true when it drew.
static func objective_plate(hud: CanvasItem, text: String, centre_x: float, bottom_y: float) -> bool:
	if not L.active("objective") or text == "":
		return false
	prep(hud)
	if Art.get_art("notices/%s/objective" % _fac(hud)).is_empty():
		return false
	_plate_only(hud, "objective", text, centre_x, bottom_y)
	_mark("objective")
	return true


## the plate without its text (the strip draws its own)
static func _plate_only(hud: CanvasItem, kind: String, text: String, centre_x: float, bottom_y: float) -> void:
	var id := "notices/%s/%s" % [_fac(hud), kind]
	var s := u(hud)
	var wd: Array = Art.num(id, "design_plate_wh_px_1x", [356, 36])
	var tw := _font(hud).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(12.0 * s))).x
	var w := maxf(tw + 16.0 * s, 160.0 * s)
	var h := float(wd[1]) * s
	nine(hud, id, Rect2(Vector2(centre_x - w * 0.5, bottom_y - h), Vector2(w, h)), Color.WHITE)
