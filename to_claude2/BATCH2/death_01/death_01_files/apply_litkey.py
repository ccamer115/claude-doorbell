#!/usr/bin/env python3
"""death_01: apply the LITKEY patch (ship-death hitch fix) to a lane source tree. Fiction: a video game.
Usage: python apply_litkey.py <lane source dir>          (prints LITKEY PATCH OK, exit 0)
       python apply_litkey.py <lane source dir> --check  (no writes)
Edits 3 game files by unified diff (git apply; context lines must match, so a moved main is fine as long as the hunks still fit) and adds 2 new files.
No switch, no data change. Refuses if already applied."""
import hashlib, os, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
PRE = {  # sha256 of the pre-images at main snapshot 3369a934 (a different sha is only reported: the diff's context is the real guard)
    "fps/v66/ffx02/hull.gd": "a28ff6f4124e1ead6e3ecabc56476bdcfd0e0d4b360cebba10f32fe9ab6018e7",
    "fps/v66/wfxwarm/warm.gd": "7316452b56dcc2d889b2a1b957b38bdaa1a8260f5d60f119742150122e972171",
    "fps/v68/vehsmoke/vehsmoke.gd": "bf1c8d3812c7887268a96ce6d87cd8dc404cd34b116a57bf42af8a2ed087f945",
}
NEW = ["fps/v69/litkey/litkey.gd", "tests/v69litkey/probe_litkey.gd"]
MARK = {"fps/v66/ffx02/hull.gd": "static func dark_shader()",
        "fps/v66/wfxwarm/warm.gd": ".warm_death(game, at, ", "fps/v68/vehsmoke/vehsmoke.gd": "fire_warm_left"}
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()
def main():
    if len(sys.argv) < 2: sys.exit(__doc__)
    src = os.path.abspath(sys.argv[1]); check = "--check" in sys.argv
    if not os.path.isfile(os.path.join(src, "project.godot")): sys.exit("LITKEY PATCH FAIL: not a source tree: " + src)
    for f, m in MARK.items():
        if m in open(os.path.join(src, f), encoding="utf-8", newline="").read(): sys.exit("LITKEY PATCH FAIL: already applied (%s)" % f)
    for f, want in PRE.items():
        got = sha(os.path.join(src, f))
        print("pre-image %s %s %s" % (f, got[:16], "= snapshot 3369a934" if got == want else "DIFFERS from snapshot 3369a934 (%s): main moved, relying on diff context" % want[:16]))
    env = dict(os.environ, GIT_CEILING_DIRECTORIES=os.path.dirname(src))
    diff = os.path.join(HERE, "litkey.diff")
    for args in (["--check"], [] if not check else None):
        if args is None: break
        r = subprocess.run(["git", "apply", "--no-index", "--verbose"] + args + [diff], cwd=src, env=env, capture_output=True, text=True)
        if r.returncode != 0: sys.exit("LITKEY PATCH FAIL: git apply %s\n%s%s" % (" ".join(args), r.stdout, r.stderr))
    if check: print("LITKEY PATCH CHECK OK (nothing written)"); return
    for f in NEW:
        dst = os.path.join(src, f); os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(os.path.join(HERE, "files", f), dst)
    for f, m in MARK.items():
        if m not in open(os.path.join(src, f), encoding="utf-8", newline="").read(): sys.exit("LITKEY PATCH FAIL: marker missing after apply (%s)" % f)
    for f in list(MARK) + NEW: print("post-image %s %s" % (f, sha(os.path.join(src, f))[:16]))
    print("LITKEY PATCH OK")
main()
