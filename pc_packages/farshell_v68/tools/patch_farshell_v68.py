#!/usr/bin/env python3
"""V68 FARSHELL patcher (10 Dec 2026, follow-up to FIRESND_V68). Fiction: a video game.
Usage: python patch_farshell_v68.py <source_root> --check | --apply | --revert
  Needs FIRESND_V68 applied first (vehicle_v58.gd carries FireSndV68). It REPLACES fps/v68/firesnd/firesnd.gd, data/v68/firesnd.json and
  tests/v68firesnd/probe_firesnd.gd with v2 (a superset: firesnd_v68 behaves exactly as before; the new switch farshell_v68 is OFF in data),
  and edits fps/v65/vfx2/glue.gd (landing prediction, cov fire gain) and fps/v65/vfx2/host.gd (cov_shot/_cues take an optional fire gain).
  --check   anchors found exactly once (or already applied); nothing written. Exit 0 = OK.
  --apply   backs up each touched file to <file>.farshell_bak once, writes. Idempotent.
  --revert  restores every .farshell_bak (firesnd v1 files included).
Switch: farshell_v68 (data/v68/firesnd.json, default OFF; env REACH_FARSHELL_V68=on|off beats it). PLAY bat line to turn it on: set "REACH_FARSHELL_V68=on"
"""
import hashlib, os, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PKG = os.path.dirname(HERE)
REPLACE = ["fps/v68/firesnd/firesnd.gd", "data/v68/firesnd.json", "tests/v68firesnd/probe_firesnd.gd"]

MARK = "V68 FARSHELL"
BAK = ".farshell_bak"

EDITS = {
 "fps/v65/vfx2/glue.gd": [
  ('const BoltSpeed := preload("res://fps/v65/vfx2/boltspeed.gd")',
   'const FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FARSHELL (farshell_v68): far shells land in the package too\nconst BoltSpeed := preload("res://fps/v65/vfx2/boltspeed.gd")'),
  ('\tvar pr: Dictionary = Host.predict_arc(Callable(veh, "_ray"), xf.origin, dir * speed, float(cfg.get("gravity", 9.8)), float(cfg.get("life", 9.0)))\n',
   '\tvar pr: Dictionary = FireSndV68.predict(veh, xf.origin, dir * speed, float(cfg.get("gravity", 9.8)), float(cfg.get("life", 9.0)))   # V68 FARSHELL: off = Host.predict_arc on veh._ray exactly; on = it also finds the desert ground past the streamed collision\n'),
  (', (pr.normal as Vector3).y > 0.7)   # CLAUDE1 #62 (wraithfx_v66)',
   ', (pr.normal as Vector3).y > 0.7, false, FireSndV68.cov_fire_gain(veh))   # V68 FARSHELL: your own Wraith/Revenant boom at full gain (off: -1 = the host\'s own gain)   # CLAUDE1 #62 (wraithfx_v66)'),
 ],
 "fps/v65/vfx2/host.gd": [
  ('func _cues(id: String, which: String, at: Vector3) -> int:',
   'func _cues(id: String, which: String, at: Vector3, gain := -1.0) -> int:   # V68 FARSHELL: gain >= 0 replaces the camera-distance gain'),
  ('\tvar tl := _timeline(id)\n\tvar g := _listener_gain(at)\n',
   '\tvar tl := _timeline(id)\n\tvar g := _listener_gain(at) if gain < 0.0 else gain   # V68 FARSHELL\n'),
  ('ground: bool, landed_now := false) -> Dictionary:',
   'ground: bool, landed_now := false, fire_gain := -1.0) -> Dictionary:   # V68 FARSHELL: fire_gain (-1 = the camera-distance gain)'),
  ('\th["cues"] = _cues(id, "fire", origin)\n',
   '\th["cues"] = _cues(id, "fire", origin, fire_gain)   # V68 FARSHELL\n'),
 ],
}


def norm(b):
    return b.replace(b"\r\n", b"\n")


def sha(path):
    return hashlib.sha256(norm(open(path, "rb").read())).hexdigest()[:12]


def plan(root):
    out, bad = {}, []
    vp = os.path.join(root, "fps/v58/vehicle_v58.gd")
    if not os.path.exists(vp) or "FireSndV68" not in open(vp, encoding="utf-8", errors="replace").read():
        bad.append("FIRESND_V68 is not applied (fps/v58/vehicle_v58.gd has no FireSndV68): apply firesnd_v68 first")
    for rel, eds in EDITS.items():
        p = os.path.join(root, rel)
        if not os.path.exists(p):
            bad.append("%s: missing" % rel); continue
        raw = open(p, "rb").read()
        crlf = b"\r\n" in raw
        txt = norm(raw).decode("utf-8")
        if MARK in txt:
            out[rel] = None; print("  %s: already applied" % rel); continue
        print("  %s: sha %s" % (rel, sha(p)))
        for a, b in eds:
            n = txt.count(a)
            if n != 1:
                bad.append("%s: anchor found %d times: %r" % (rel, n, a[:70])); continue
            txt = txt.replace(a, b, 1)
        out[rel] = (txt, crlf)
    for rel in REPLACE:
        if not os.path.exists(os.path.join(PKG, "files", rel)):
            bad.append("package file missing: files/%s" % rel)
    return out, bad


def main():
    if len(sys.argv) < 3 or sys.argv[2] not in ("--check", "--apply", "--revert"):
        print(__doc__); sys.exit(2)
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    if not os.path.exists(os.path.join(root, "project.godot")):
        print("FARSHELL FAIL: %s has no project.godot" % root); sys.exit(2)
    if mode == "--revert":
        for rel in list(EDITS) + REPLACE:
            p = os.path.join(root, rel)
            if os.path.exists(p + BAK):
                shutil.copy2(p + BAK, p); os.remove(p + BAK); print("  restored %s" % rel)
        print("FARSHELL REVERT: OK"); return
    out, bad = plan(root)
    if bad:
        for b in bad: print("  BAD " + b)
        print("FARSHELL %s: FAIL" % mode[2:].upper()); sys.exit(1)
    if mode == "--check":
        print("FARSHELL CHECK: OK (%d files to edit, %d to replace)" % (sum(1 for v in out.values() if v), len(REPLACE))); return
    for rel, v in out.items():
        if v is None: continue
        p = os.path.join(root, rel)
        if not os.path.exists(p + BAK):
            shutil.copy2(p, p + BAK)
        txt, crlf = v
        data = txt.encode("utf-8")
        if crlf: data = data.replace(b"\n", b"\r\n")
        open(p, "wb").write(data); print("  edited %s -> %s" % (rel, sha(p)))
    for rel in REPLACE:
        d = os.path.join(root, rel)
        if os.path.exists(d) and not os.path.exists(d + BAK):
            shutil.copy2(d, d + BAK)
        os.makedirs(os.path.dirname(d), exist_ok=True)
        shutil.copy2(os.path.join(PKG, "files", rel), d); print("  copied %s" % rel)
    print("FARSHELL APPLY: OK")


main()
