#!/usr/bin/env python3
# V70 ENGOFF (engoff_v70) patcher. Fiction: a video game. Usage: python apply_engoff.py <lane source dir> [--check]
# Copies files/ (3 new game/data files + 1 test) and applies engoff_hooks.diff (5 one-hook edits) with `git apply`. Prints pre-image sha256s.
import hashlib, os, shutil, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
src = os.path.abspath(sys.argv[1]); check = "--check" in sys.argv
PRE = {
 "fps/vehicles/flight_model.gd": "cb1f5a50c7fe09f51b8e910106af7e46c9dec71713ea3d2ca37a700d61131ee7",
 "fps/v66/l2feel/settle.gd": "29006892c3e6b04a014cb9363b1ab5a5f19705dbeeb4bf8183b51b9900421dd8",
 "fps/v66/vulghost/vulengines.gd": "fdf3aaee5fcde9336efbf247cf1848fd33eaf2ed1b1788de215089636a635d7b",
 "fps/v66/lance/engines.gd": "0a3136c27282b11a9b1b761490735e16022a60d5e514749f5ed8dcea497979f9",
 "fps/systems/audio.gd": "d6cce37bcc50538b3e4c5f4da849090f9b80077906e27ee3973d4d0db156c411",
}
for p, want in PRE.items():
    h = hashlib.sha256(open(os.path.join(src, p), "rb").read()).hexdigest()
    print("pre", p, "OK" if h == want else "DIFFERS (" + h[:12] + ")")
r = subprocess.run(["git", "apply", "--check", os.path.join(here, "engoff_hooks.diff")], cwd=src)
if r.returncode != 0:
    print("ENGOFF PATCH FAIL: engoff_hooks.diff does not apply"); sys.exit(1)
if check:
    print("ENGOFF CHECK OK"); sys.exit(0)
subprocess.run(["git", "apply", os.path.join(here, "engoff_hooks.diff")], cwd=src, check=True)
for root, _, files in os.walk(os.path.join(here, "files")):
    for f in files:
        a = os.path.join(root, f); rel = os.path.relpath(a, os.path.join(here, "files"))
        os.makedirs(os.path.dirname(os.path.join(src, rel)), exist_ok=True); shutil.copyfile(a, os.path.join(src, rel)); print("new", rel.replace(os.sep, "/"))
print("ENGOFF PATCH OK")
