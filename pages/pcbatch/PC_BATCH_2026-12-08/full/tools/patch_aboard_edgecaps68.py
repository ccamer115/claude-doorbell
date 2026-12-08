"""EDGECAPS_V68 E2: 2 marked lines in fps/v66/craftw1/aboard.gd setup() (each after one anchor line), so a walk-in craft's walk floor goes through
fps/v68/edgecaps/edgecaps.gd: walk_fix(<actor id>_v68, col) before the walk floor is built (pieces replaced / added: the Trebuchet E2's cockpit door
cap plates split, the slot beside the console filled), and walk_caps(walk_body, <actor id>_v68, col) after it is added (true cylinders on sharp
edges: the stair wedge's side edges, the console's corners, the door jambs). Data: data/v68/edgecaps/<actor id>_v68.json (vulture_v68.json).
Behind edgecaps_v68 (off = walk_fix returns col unchanged and walk_caps adds nothing, so the walk floor is built exactly as before). A craft with no
<id>_v68.json is not changed. Keeps the file's own line endings (CRLF or LF). Fiction (a video game).
   python patch_aboard_edgecaps68.py <game root> --check | --apply | --remove"""
import sys, os, shutil
TAG = "# EDGECAPS_V68 e2"
EDITS = [  # (anchor line, line to add after it)
    ("\t\tvar col: Dictionary = L.collision(id)",
     "\t\tcol = load(\"res://fps/v68/edgecaps/edgecaps.gd\").walk_fix(id + \"_v68\", col)   " + TAG + " (edgecaps_v68: walk pieces replaced/added; off = unchanged)"),
    ("\t\tc.add_child(walk_body)",
     "\t\tload(\"res://fps/v68/edgecaps/edgecaps.gd\").walk_caps(walk_body, id + \"_v68\", col)   " + TAG + " (edgecaps_v68: cylinders on sharp walk edges; off = none)"),
]
def main():
    root, mode = sys.argv[1], sys.argv[2]
    p = os.path.join(root, "fps", "v66", "craftw1", "aboard.gd")
    raw = open(p, "rb").read().decode("utf-8")
    nl = "\r\n" if "\r\n" in raw else "\n"
    lines = raw.split(nl)
    have = [l for l in lines if TAG in l]
    if mode == "--remove":
        if not have: print("nothing to remove"); return 0
        open(p, "wb").write(nl.join(l for l in lines if TAG not in l).encode("utf-8")); print("removed", len(have), "lines"); return 0
    if have: print("already patched:", len(have), "tagged lines"); return 0 if mode == "--check" else 1
    miss = []
    for anchor, _ in EDITS:
        n = sum(1 for l in lines if l == anchor)
        if n != 1: miss.append((anchor.strip(), n))
    if miss:
        for a, n in miss: print("ANCHOR", "missing" if n == 0 else "found %d times" % n, ":", a)
        return 2
    if mode == "--check": print("OK: 2 anchors found once each; line endings", "CRLF" if nl == "\r\n" else "LF"); return 0
    shutil.copyfile(p, p + ".pre_edgecaps68")
    out = []
    for l in lines:
        out.append(l)
        for anchor, add in EDITS:
            if l == anchor: out.append(add)
    open(p, "wb").write(nl.join(out).encode("utf-8"))
    print("applied 2 edits (2 lines); backup", p + ".pre_edgecaps68"); return 0
sys.exit(main())
