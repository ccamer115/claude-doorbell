#!/usr/bin/env python3
"""V68 ELEVUP patcher (fiction: a video game). Usage: patch_elevup_v68.py <source_root> [--check | --revert]
Five one-line hooks (byte-exact, LF or CRLF kept). Refuses if an anchor is missing or not unique. Idempotent. --revert puts every line back.
Copies the package files (fps/v68/elevup/elevup.gd, data/v68/elevup.json, tests/v68elevup/*) from the package's files/ folder when present."""
import os, sys, shutil

L = 'load("res://fps/v68/elevup/elevup.gd")'
HOOKS = [
    # (file, old, new)
    ("fps/v58/vehicle_v58.gd",
     '\tif turret_node != null and v2("veh2_secondary_v58"):   # V58 VEH2: the coax gun on TURRET_SECONDARY',
     '\tguns = ' + L + '.guns(self, guns)   # V68 ELEVUP (elevup_v68): the MAD tank gun\'s top goes up by the row\'s degrees (off: guns unchanged)\n'
     '\tif turret_node != null and v2("veh2_secondary_v58"):   # V58 VEH2: the coax gun on TURRET_SECONDARY'),
    ("fps/systems/demo.gd",
     'director.pitch = clampf(director.pitch+dy,-0.65,0.3)',
     'director.pitch = clampf(director.pitch+dy,-0.65,' + L + '.cam_top(director,0.3))   # V68 ELEVUP: a MAD tank\'s look-up cap follows its gun (off: 0.3)'),
    ("fps/v67/tankcam/tankcam.gd",
     'd.pitch = clampf(float(d.pitch), maxf(-0.65, tilt + pmin), minf(0.3, tilt + pmax))',
     'd.pitch = clampf(float(d.pitch), maxf(-0.65, tilt + pmin), minf(' + L + '.cam_top(d, 0.3), tilt + pmax))   # V68 ELEVUP (off: 0.3)'),
    ("fps/v58/aim_v58.gd",
     'basis = Basis.from_euler(Vector3(clampf(d.pitch + deg_to_rad(float(L.value("aim", "angled_pitch_deg", 12.0))), -0.65, 0.3), sample.basis.get_euler().y + d.orbit, 0.0))',
     'basis = Basis.from_euler(Vector3(clampf(d.pitch + deg_to_rad(float(L.value("aim", "angled_pitch_deg", 12.0))), -0.65, ' + L + '.cam_top(d, 0.3)), sample.basis.get_euler().y + d.orbit, 0.0))   # V68 ELEVUP (off: 0.3)'),
    ("fps/v66/bfflight/cam.gd",
     'var pitch := clampf(float(d.pitch) + deg_to_rad(float(r.get("fp_pitch_deg", 12.0))), -0.65, 0.5)',
     'var pitch := clampf(float(d.pitch) + deg_to_rad(float(r.get("fp_pitch_deg", 12.0))), -0.65, ' + L + '.cam_top(d, 0.5))   # V68 ELEVUP (off: 0.5)'),
]
HOOKS += [
    ("fps/systems/camera_director.gd",
     '\tif TankCamV67.barrel(self,dt):   # V67S4b TANKCAM: V in the Bull = the gunner view on the barrel',
     '\t' + L + '.arm_reset(self)   # V68 ELEVUP: last frame\'s keep-height lift off before any view sets the camera (off: nothing)\n'
     '\tif TankCamV67.barrel(self,dt):   # V67S4b TANKCAM: V in the Bull = the gunner view on the barrel'),
    ("fps/systems/camera_director.gd",
     '\t\tBFCamV66.shoulder(self,dt)   # V66 BFFLIGHT (bfcam_v66, #12): a turret seat looks over the turret\'s shoulder',
     '\t\tBFCamV66.shoulder(self,dt)   # V66 BFFLIGHT (bfcam_v66, #12): a turret seat looks over the turret\'s shoulder\n'
     '\t' + L + '.keep_height(self)   # V68 ELEVUP: looking up past 17 deg the arm keeps its height instead of swinging into the sand (off: nothing)'),
]
FILES = ["fps/v68/elevup/elevup.gd", "data/v68/elevup.json", "tests/v68elevup/elevup_gauge.gd", "tests/v68elevup/elevup_clip.gd", "tests/v68elevup/elevup_shots.gd"]

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    root = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else "--apply"
    plan = []
    files = []
    for rel, _o, _n in HOOKS:
        if rel not in files: files.append(rel)
    for rel in files:
        p = os.path.join(root, rel)
        raw = open(p, "rb").read().decode("utf-8")
        crlf = "\r\n" in raw
        txt = raw.replace("\r\n", "\n")
        changed = []
        for r2, old, new in HOOKS:
            if r2 != rel: continue
            n_old, n_new = txt.count(old), txt.count(new)
            if mode == "--revert":
                if n_new == 1: txt = txt.replace(new, old); changed.append("revert")
                elif n_new == 0 and n_old == 1: print(rel + ": already clean")
                else: print("REFUSE " + rel + ": hook found %d times" % n_new); return 1
            else:
                if n_new == 1: print(rel + ": hook already in"); continue
                if n_old != 1: print("REFUSE " + rel + ": anchor found %d times" % n_old); return 1
                txt = txt.replace(old, new); changed.append("hook")
        if changed:
            plan.append((p, txt, crlf, rel + ": " + "+".join(changed)))
    for p, txt, crlf, msg in plan:
        print(("CHECK ok " if mode == "--check" else "") + msg)
        if mode != "--check":
            open(p, "wb").write((txt.replace("\n", "\r\n") if crlf else txt).encode("utf-8"))
    src = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "files")
    if mode == "--apply" and os.path.isdir(src):
        for rel in FILES:
            s = os.path.join(src, rel)
            if os.path.exists(s):
                os.makedirs(os.path.dirname(os.path.join(root, rel)), exist_ok=True)
                shutil.copyfile(s, os.path.join(root, rel)); print("copied " + rel)
    print("ELEVUP patch %s done" % mode)
    return 0

if __name__ == "__main__":
    sys.exit(main())
