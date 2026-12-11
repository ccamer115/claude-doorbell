#!/usr/bin/env python3
"""V68 BEETLESLOW patch: hooks fps/v67/beetleguns/beetleguns.gd to fps/v68/beetleslow (switch beetleslow_v68).
Usage: python patch_beetleslow_v68.py <source tree root> [--check]
Idempotent (marker 'V68 BEETLESLOW'). Refuses if an anchor is missing. Prints sha256 before/after."""
import hashlib, sys, pathlib

REL = "fps/v67/beetleguns/beetleguns.gd"
MARK = "V68 BEETLESLOW"
PRE_SHA = "70995ef44f8c15ed"  # V68 fold2 (x_v68fold2_2026-12-07/source), first 16 hex of sha256

EDITS = [
 ("const VehFix := preload(\"res://fps/v58/vehfix_v58.gd\")\n",
  "const VehFix := preload(\"res://fps/v58/vehfix_v58.gd\")\n"
  "const Slow := preload(\"res://fps/v68/beetleslow/beetleslow.gd\")   # V68 BEETLESLOW (beetleslow_v68): slower, softer guns; real stepped bolts (off: nothing)\n"),
 ("static func val(key: String) -> Dictionary:\n\treturn ((doc().get(\"values\", {}) as Dictionary).get(key, {})) as Dictionary\n",
  "static func val(key: String) -> Dictionary:\n\tvar row := ((doc().get(\"values\", {}) as Dictionary).get(key, {})) as Dictionary\n"
  "\tif Slow.on():   # V68 BEETLESLOW: bolt speed, beam front + sweep, damage scaled (data/v68/beetleslow.json)\n\t\treturn Slow.scaled(key, row)\n\treturn row\n"),
 ("static func _bolt(v, mn: Node3D, gc: Dictionary, kind: String) -> void:\n",
  "static func _bolt(v, mn: Node3D, gc: Dictionary, kind: String) -> void:\n"
  "\tif Slow.on() and Slow.control() != \"nostep\":   # V68 BEETLESLOW: a real bolt that flies the line and hits what is on it when it gets there\n\t\t_bolt_slow(v, mn, gc, kind)\n\t\treturn\n"),
]

TAIL = '''

# ---- V68 BEETLESLOW: stepped bolts --------------------------------------------------------------------------------------------------------------------------

## The bolt leaves along the bore (onto the cross inside the cone, as _bolt) and flies at bolt_mps; every step_s it rays the stretch it covered (the vehicle's own
## in-flight list, vg66_pending) and lands on the first thing there. A body that has moved off the line is missed; one that steps into it is hit.
static func _bolt_slow(v, mn: Node3D, gc: Dictionary, kind: String) -> void:
	var xf: Transform3D = mn.global_transform
	var o := xf.origin
	var fwd: Vector3 = xf.basis.z.normalized()
	var aim: Vector3 = v.get("aim_point")
	if aim != Vector3.ZERO:
		var to := (aim - o).normalized()
		if fwd.dot(to) > cos(float(gc.get("cone", 0.12))):
			fwd = to
	var rng := float(gc.get("range", 600.0))
	var mps := maxf(float(gc.get("bolt_mps", 240.0)), 1.0)
	stats[kind + "_shots"] = int(stats[kind + "_shots"]) + 1
	var hd: Dictionary = {}
	var id := String(gc.get("effect", ""))
	if id != "" and Host.on() and Host.package_scene(id) != "":
		hd = Host.host(v).cov_shot(id, o, fwd, o + fwd * rng, Vector3.UP, rng / mps, false, false, false)   # drawn to full range; land() pulls it in at the real hit
	var b := {"o": o, "fwd": fwd, "d": 0.0, "t": 0.0, "rng": rng, "mps": mps, "gc": gc, "kind": kind, "hd": hd, "drawn": not hd.is_empty()}
	if not bool(b.drawn):
		var g = v.get("game")
		if g != null and g.get("fx") != null:
			g.fx.muzzle(xf, "rifle", mn)
	v._play_shot(o, String(gc.get("sound", "")))
	if kind != "main":
		v.set("sound_plays", int(v.get("sound_plays")) - 1)
	_slow_queue(v, b)


static func _slow_queue(v, b: Dictionary) -> void:
	var step := Slow.step_s()
	(v.get("vg66_pending") as Array).append({"t": step, "f": func() -> void: _slow_step(v, b, step)})


static func _slow_step(v, b: Dictionary, step: float) -> void:
	if not is_instance_valid(v):
		return
	var d0 := float(b.d)
	var d1 := minf(d0 + float(b.mps) * step, float(b.rng))
	b.d = d1
	b.t = float(b.t) + step
	var fwd: Vector3 = b.fwd
	var a: Vector3 = (b.o as Vector3) + fwd * d0
	var e: Vector3 = (b.o as Vector3) + fwd * d1
	Slow.stats.steps = int(Slow.stats.steps) + 1
	var h: Dictionary = _ray(v, a, e)
	if not bool(b.drawn):
		v._bolt(a, e, String((b.gc as Dictionary).get("color", "b36bff")))   # no package: a short streak per step, so the bolt is seen to travel
	if not h.is_empty():
		var gc: Dictionary = b.gc
		var hd: Dictionary = b.hd
		var flight := float(b.t) - step * (1.0 - clampf(a.distance_to(h.position) / maxf(d1 - d0, 0.001), 0.0, 1.0))
		if not hd.is_empty():
			Host.host(v).land(hd, h.position, h.normal, (h.normal as Vector3).y > 0.7)
		Slow.note_contact(String(b.kind), flight)
		_impact(v, h.position, h.collider, float(gc.get("dmg_vehicle", 0.0)), String(gc.get("cls", "small")), float(gc.get("dmg_soldier", 0.0)), float(gc.get("dmg_player", 0.0)), float(gc.get("splash_r_m", 0.0)), String(b.kind))
		return
	if d1 >= float(b.rng):
		Slow.stats.expired = int(Slow.stats.expired) + 1
		return
	_slow_queue(v, b)
'''

def main():
    root = pathlib.Path(sys.argv[1])
    check = "--check" in sys.argv
    p = root / REL
    src = p.read_bytes().decode("utf-8")
    sha0 = hashlib.sha256(src.encode()).hexdigest()
    print(f"{REL} before sha256 {sha0[:16]} (expected {PRE_SHA})")
    if MARK in src:
        print("already patched: nothing to do"); return 0
    if not sha0.startswith(PRE_SHA):
        print("WARNING: not the V68 fold2 file; trying anchors anyway")
    crlf = "\r\n" in src
    s = src.replace("\r\n", "\n")
    for old, new in EDITS:
        if s.count(old) != 1:
            print("ANCHOR MISSING/AMBIGUOUS:", old.splitlines()[0]); return 2
        s = s.replace(old, new)
    s = s.rstrip("\n") + "\n" + TAIL
    if crlf:
        s = s.replace("\n", "\r\n")
    sha1 = hashlib.sha256(s.encode()).hexdigest()
    if check:
        print(f"check ok: would write sha256 {sha1[:16]}"); return 0
    p.write_bytes(s.encode("utf-8"))
    print(f"{REL} after sha256 {sha1[:16]}")
    return 0

sys.exit(main())
