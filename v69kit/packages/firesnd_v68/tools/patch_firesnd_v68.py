#!/usr/bin/env python3
"""V68 FIRESND patcher (10 Dec 2026). Fiction: a video game.
Usage: python patch_firesnd_v68.py <source_root> --check | --apply | --revert
  --check   every anchor found exactly once in the expected V68 files (or already applied); nothing written. Exit 0 = OK.
  --apply   backs up each touched file to <file>.firesnd_bak once, writes the edits, copies the new files (fps/v68/firesnd/firesnd.gd, data/v68/firesnd.json,
            tests/v68firesnd/probe_firesnd.gd). Idempotent.
  --revert  restores the backups and removes the new files.
Switch: firesnd_v68 (data/v68/firesnd.json, default ON; env REACH_FIRESND_V68=on|off beats it). PLAY bat line: set "REACH_FIRESND_V68=on"
"""
import hashlib, os, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PKG = os.path.dirname(HERE)
NEW_FILES = ["fps/v68/firesnd/firesnd.gd", "data/v68/firesnd.json", "tests/v68firesnd/probe_firesnd.gd"]
# expected sha256[:12] of the V68 originals (CRLF stripped), from Experiments\x_v68fold2_2026-12-07\source = the V68_2026-12-09_1146 cut
EXPECT = {"fps/v58/vehicle_v58.gd": ("5a86efc8e654", "6ea2eeeedb51"), "fps/v65/vfx2/host.gd": ("d317b137e3c4",)}   # vehicle_v58: V68 fold2, or V68 fold2 + BULLTRACK_V68
MARK = "V68 FIRESND"

EDITS = {
 "fps/v58/vehicle_v58.gd": [
  ('const Vfx2Glue := preload("res://fps/v65/vfx2/glue.gd")',
   'const FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FIRESND (firesnd_v68): your own cannon\'s report, the same every shot\nconst Vfx2Glue := preload("res://fps/v65/vfx2/glue.gd")'),
  ('\tvar st = load(sound if sound != "" else String(guns.get("sound", "")))\n\tif st == null:\n\t\treturn\n',
   '\tvar st = load(sound if sound != "" else String(guns.get("sound", "")))\n\tif st == null:\n\t\treturn\n'
   '\tif sound == "" and FireSndV68.report(self, st, 0.96 + float(voice_i % 4) * 0.025):   # V68 FIRESND (firesnd_v68): the player\'s own shell gun: non-positional, one level for every shot (off: false)\n'
   '\t\tvoice_i += 1\n\t\treturn\n'),
  ('\t\tgame.fx.muzzle(xf, "rifle", null)\n\t_play_shot(xf.origin)\n',
   '\t\tgame.fx.muzzle(xf, "rifle", null)\n'
   '\tFireSndV68.package_fire(self)   # V68 FIRESND (firesnd_v68): the package declined the shot (no landing found: every far desert shot), its barrel boom still plays for your own vehicle (off: false)\n'
   '\t_play_shot(xf.origin)\n'),
 ],
 "fps/v65/vfx2/host.gd": [
  ('const TankReportV66 := preload("res://fps/v66/tankreport/loader.gd")   # J-100 TANKREPORT (tankreport_v66)\n',
   'const TankReportV66 := preload("res://fps/v66/tankreport/loader.gd")   # J-100 TANKREPORT (tankreport_v66)\nconst FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FIRESND (firesnd_v68)\n'),
  ('\t\t\t\t\tif TankReportV66.on() and _role.begins_with("impact"):',
   '\t\t\t\t\tif (TankReportV66.on() or FireSndV68.on()) and _role.begins_with("impact"):   # V68 FIRESND: the impact by where it lands with firesnd on too'),
  ('\t\t\tif n.has_meta("tr_from"):',
   '\t\t\tif n.has_meta("tr_from") and not FireSndV68.impact_by_land():   # V68 FIRESND: the explosion is heard from where it lands (skips tankvol_v67\'s pin to the shooter)'),
  ('\tvar far := cam.global_position.distance_to(muzzle_xf.origin) > _bud("far_m", 160.0)\n',
   '\tinst["gain"] = FireSndV68.cue_gain(veh, float(inst["gain"]))   # V68 FIRESND (firesnd_v68): your own fire cue at full gain, never a camera-distance gain (off: unchanged)\n'
   '\tvar far := cam.global_position.distance_to(muzzle_xf.origin) > _bud("far_m", 160.0)\n'),
  ('\tif TankReportV66.on():   # J-100 TANKREPORT: the landing point for the impact cue\'s gain',
   '\tif TankReportV66.on() or FireSndV68.on():   # V68 FIRESND: the landing point is stamped with firesnd on too   # J-100 TANKREPORT: the landing point for the impact cue\'s gain'),
 ],
}


def norm(b):
    return b.replace(b"\r\n", b"\n")


def sha(path):
    return hashlib.sha256(norm(open(path, "rb").read())).hexdigest()[:12]


def plan(root):
    out, bad = {}, []
    for rel, eds in EDITS.items():
        p = os.path.join(root, rel)
        if not os.path.exists(p):
            bad.append("%s: missing" % rel); continue
        raw = open(p, "rb").read()
        crlf = b"\r\n" in raw
        txt = norm(raw).decode("utf-8")
        if MARK in txt and "FireSndV68" in txt:
            out[rel] = None; print("  %s: already applied" % rel); continue
        s = sha(p)
        if s not in EXPECT[rel]:
            print("  %s: sha %s (expected %s) - anchors decide" % (rel, s, EXPECT[rel]))
        for e in eds:
            a, b = e[0], e[1]
            n = txt.count(a)
            if n != 1:
                bad.append("%s: anchor found %d times: %r" % (rel, n, a[:70])); continue
            txt = txt.replace(a, b, 1)
        out[rel] = (txt, crlf)
    for rel in NEW_FILES:
        if not os.path.exists(os.path.join(PKG, "files", rel)):
            bad.append("package file missing: files/%s" % rel)
    return out, bad


def main():
    if len(sys.argv) < 3 or sys.argv[2] not in ("--check", "--apply", "--revert"):
        print(__doc__); sys.exit(2)
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    if not os.path.exists(os.path.join(root, "project.godot")):
        print("FIRESND FAIL: %s has no project.godot" % root); sys.exit(2)
    if mode == "--revert":
        for rel in EDITS:
            p = os.path.join(root, rel)
            if os.path.exists(p + ".firesnd_bak"):
                shutil.copy2(p + ".firesnd_bak", p); os.remove(p + ".firesnd_bak"); print("  restored %s" % rel)
        for rel in NEW_FILES:
            p = os.path.join(root, rel)
            if os.path.exists(p):
                os.remove(p); print("  removed %s" % rel)
        print("FIRESND REVERT: OK"); return
    out, bad = plan(root)
    if bad:
        for b in bad: print("  BAD " + b)
        print("FIRESND %s: FAIL" % mode[2:].upper()); sys.exit(1)
    if mode == "--check":
        print("FIRESND CHECK: OK (%d files to edit, %d new)" % (sum(1 for v in out.values() if v), len(NEW_FILES))); return
    for rel, v in out.items():
        if v is None: continue
        p = os.path.join(root, rel)
        if not os.path.exists(p + ".firesnd_bak"):
            shutil.copy2(p, p + ".firesnd_bak")
        txt, crlf = v
        data = txt.encode("utf-8")
        if crlf: data = data.replace(b"\n", b"\r\n")
        open(p, "wb").write(data); print("  edited %s -> %s" % (rel, sha(p)))
    for rel in NEW_FILES:
        d = os.path.join(root, rel); os.makedirs(os.path.dirname(d), exist_ok=True)
        shutil.copy2(os.path.join(PKG, "files", rel), d); print("  copied %s" % rel)
    print("FIRESND APPLY: OK")


main()
