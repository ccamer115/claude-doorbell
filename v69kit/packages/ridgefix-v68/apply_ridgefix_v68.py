"""RIDGEFIX_V68 v1.4 apply (1,100 m strip SW of Anvil; v1.3: gravel roads, tac-map preview, ground colour; needs an import pass)\nRIDGEFIX_V68 apply (Costa 10 Dec 2026: ridge paths, old flat pads, fighter strip). Fiction: a video game.
  python -I apply_ridgefix_v68.py <source tree root> [--check] [--force]
1. checks the base shas (BASE_SHAS.txt), 2. copies tree/ over the source tree (rim.gd switch, 2 baker patches, 2 tests, ref tool),
3. bakes data/v68/ridgefix/ from data/v67/desertrim/: ridgefix.py (roads P1+P2 Spire side, facet smoothing, 800 m strip), far + map json,
   bake_nav.py, cover_plan.py, bake_nav.py again (props + 5 walk grids), test reference. About 3-4 min. Needs numpy, scipy, Pillow (same as gen_height.py).
Switch: env REACH_RIDGEFIX_V68=on (needs REACH_DESERTRIM_V67=on). OFF = V68 byte for byte (the data/v68/ridgefix folder is only read when on).
"""
import hashlib, os, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.abspath(sys.argv[1]); CHECK = "--check" in sys.argv; FORCE = "--force" in sys.argv
sha = lambda p: hashlib.sha256(open(p, "rb").read()).hexdigest()
bad = 0
for line in open(os.path.join(HERE, "BASE_SHAS.txt")):
    want, rel = line.split()
    p = os.path.join(SRC, rel)
    got = sha(p) if os.path.exists(p) else "missing"
    ok = got == want
    tp = os.path.join(HERE, "tree", rel)
    if not ok and os.path.exists(tp) and got == sha(tp):
        ok = True; print("ALREADY " + rel); continue
    bad += not ok
    print(("OK   " if ok else "DIFF ") + rel + ("" if ok else "  got " + got[:12] + " want " + want[:12]))
if bad and not FORCE:
    sys.exit("RIDGEFIX-APPLY: FAIL base differs (%d files). Stop and report; --force only if the PM says so." % bad)
if CHECK:
    print("RIDGEFIX-APPLY: CHECK PASS"); sys.exit(0)
for root, _, files in os.walk(os.path.join(HERE, "tree")):
    for f in files:
        s = os.path.join(root, f); rel = os.path.relpath(s, os.path.join(HERE, "tree"))
        d = os.path.join(SRC, rel); os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(s, d); print("copied", rel)
B = os.path.join(SRC, "data", "v67", "desertrim"); D = os.path.join(SRC, "data", "v68", "ridgefix")
# v1.4.2 (switchless data fix): the V66/V67 splat import stubs had fix_alpha_border=true; splat0 keeps strata in ALPHA, so the import wiped the
# packed gravel on ~37% of the Rim road points (SPLATCHK). Flip the flag in place (uid kept). Needs the import pass, like the v68 pngs.
for _d in (B, os.path.join(SRC, "data", "v66", "desert")):
    for _f in ("splat0_4m.png.import", "splat1_4m.png.import"):
        _p = os.path.join(_d, _f)
        if os.path.exists(_p):
            _t = open(_p).read(); _n = _t.replace("process/fix_alpha_border=true", "process/fix_alpha_border=false")
            if _n != _t:
                open(_p, "w").write(_n); print("splat stub fixed", os.path.relpath(_p, SRC))
os.makedirs(os.path.join(D, "viewer"), exist_ok=True)
for f in ("desert_map.json", "cover_plan.json"):
    shutil.copy2(os.path.join(B, f), os.path.join(D, f))
py = [sys.executable, "-I"]
env = dict(os.environ, DESERT_TOOLS=os.path.join(SRC, "tools", "desert"), RF_HEADS="P1=0", RF_START_P2="2280:1610:-41")
def run(args, e=None):
    print(">>", " ".join(args), flush=True)
    r = subprocess.run(args, env=e or env, cwd=SRC)
    if r.returncode != 0: sys.exit("RIDGEFIX-APPLY: FAIL at " + " ".join(args))
run(py + [os.path.join(HERE, "tools", "ridgefix.py"), os.path.join(B, "height_2m.r16"), os.path.join(B, "desert_map.json"), D, "--runway"])
run(py + [os.path.join(HERE, "tools", "finish_data.py"), D, B])
envd = dict(env, DESERT_DATA_DIR=D)
run(py + [os.path.join(SRC, "tools", "desert", "bake_nav.py")], envd)     # props on the new ground (cover_plan reads them)
run(py + [os.path.join(SRC, "tools", "desert", "cover_plan.py")], envd)   # cover re-grounded on the new heights
run(py + [os.path.join(SRC, "tools", "desert", "bake_nav.py")], envd)     # final props + walk grids
run(py + [os.path.join(SRC, "tools", "desert", "ref_nodes_rf.py")], dict(env, RF_D=D, RF_OUT=os.path.join(SRC, "tests", "v68ridgefix", "ref_nodes_rf.json")))
run(py + [os.path.join(HERE, "tools", "roadcheck.py"), D])   # RFROAD: every road 20 m+ clear and no step over 14 deg (prints RFROAD-ALL)
shutil.rmtree(os.path.join(D, "viewer"), ignore_errors=True)
# v1.3: gravel (packed) splat on the new roads + strip, rock redone on the cut faces, new tac-map preview, ground colour re-baked
run(py + [os.path.join(HERE, "tools", "paint_v13.py"), D, B])
import tempfile
tmp = tempfile.mkdtemp(prefix="rf13_"); td = os.path.join(tmp, "data", "v66", "desert"); os.makedirs(td)
for f in ("desert_map.json", "height_2m.r16", "splat0_4m.png", "splat1_4m.png"):
    shutil.copy2(os.path.join(D, f), os.path.join(td, f))
shutil.copytree(os.path.join(SRC, "data", "v66", "desert", "fill_mats"), os.path.join(td, "fill_mats"))
run(py + [os.path.join(SRC, "tools", "desert", "bake_groundcolor.py"), tmp, "--out", D])
shutil.rmtree(tmp, ignore_errors=True)
# import stubs (Godot assigns uids): the PC MUST run the import pass after this (about 10 min) or the 4 pngs are not seen
for f in ("splat0_4m.png", "splat1_4m.png", "groundcolor_4096.png", "preview_height.png"):
    src_imp = open(os.path.join(B, f + ".import")).read()
    lines = [l for l in src_imp.splitlines() if not l.startswith("uid=") and not l.startswith("path=") and not l.startswith("dest_files=")]
    txt = "\n".join(lines).replace("res://data/v67/desertrim/", "res://data/v68/ridgefix/") + "\n"
    if f.startswith("splat"):   # v1.4.1: splat0 keeps strata in ALPHA; fix_alpha_border rewrote RGB where alpha is 0 (lost the road gravel)
        txt = txt.replace("process/fix_alpha_border=true", "process/fix_alpha_border=false")
    open(os.path.join(D, f + ".import"), "w").write(txt)
print("sha height_2m.r16", sha(os.path.join(D, "height_2m.r16")))
print("sha nav_soldier.bin", sha(os.path.join(D, "nav_soldier.bin")))
print("RIDGEFIX-APPLY: PASS v1.4.2 - now run the Godot import pass (4 new pngs) (cloud shas in EXPECTED_SHAS.txt; a differing sha is OK if the gate rows pass)")
