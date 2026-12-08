"""EDGECAPS_V68 Anvil: 5 marked lines (after 4 anchor lines) in fps/v66/desert/anvil_layout.gd so the Anvil's caps (data/v68/edgecaps/anvil_v68.json) go on through
fps/v68/edgecaps/edgecaps.gd when anvilcoll_v66 builds the Anvil's collision. Behind edgecaps_v68 (off = the loader adds nothing). Keeps the
file's own line endings (CRLF or LF). Fiction (a video game).
   python patch_anvil_edgecaps68.py <game root> --check | --apply | --remove"""
import sys, os, shutil
TAG = "# EDGECAPS_V68 anvil"
EDITS = [  # (anchor line, line to add after it)
    ("var _shape_cache := {}          ## \"glb#i\" -> Shape3D (shared by every copy of a kit piece)", "var _ec68_places := {}   " + TAG + ": piece GLB -> its places (buildings: the B_ node; kit: each piece's transform)"),
    ("\t\tinst.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(b[\"godot_rotation_y_deg\"]))), Vector3(float(p[\"x\"]), gy, float(p[\"z\"])))",
     "\t\t_ec68_places[String(b[\"source_glb\"]).get_file()] = _ec68_places.get(String(b[\"source_glb\"]).get_file(), []) + [inst]   " + TAG),
    ("\t\tparts += rows.size()", "\t\t_ec68_places[key] = xfs   " + TAG),
    ("\t\t_build_chunks()", "\tif use_coll:   " + TAG + " (edgecaps_v68: stair ramps on the walk-only layer 512 + rounded box edges)\n\t\tload(\"res://fps/v68/edgecaps/edgecaps.gd\").apply(self, \"anvil_v68\", _ec68_places)   " + TAG),
]
def main():
    root, mode = sys.argv[1], sys.argv[2]
    p = os.path.join(root, "fps", "v66", "desert", "anvil_layout.gd")
    raw = open(p, "rb").read().decode("utf-8")
    nl = "\r\n" if "\r\n" in raw else "\n"
    lines = raw.split(nl)
    have = [l for l in lines if TAG in l]
    if mode == "--remove":
        if not have: print("nothing to remove"); return 0
        out = [l for l in lines if TAG not in l]
        # the two-line block: drop the 'if use_coll:' line added with the tag and its body line (both carry the tag)
        open(p, "wb").write(nl.join(out).encode("utf-8")); print("removed", len(have), "lines"); return 0
    miss = []
    for anchor, _ in EDITS:
        n = sum(1 for l in lines if l == anchor)
        if n != 1: miss.append((anchor.strip()[:70], n))
    if have: print("already patched:", len(have), "tagged lines"); return 0 if mode == "--check" else 1
    if miss:
        for a, n in miss: print("ANCHOR", "missing" if n == 0 else "found %d times" % n, ":", a)
        return 2
    if mode == "--check": print("OK: 4 anchors found once each; line endings", "CRLF" if nl == "\r\n" else "LF"); return 0
    shutil.copyfile(p, p + ".pre_edgecaps68")
    out = []
    for l in lines:
        out.append(l)
        for anchor, add in EDITS:
            if l == anchor: out.extend(add.split("\n"))
    open(p, "wb").write(nl.join(out).encode("utf-8"))
    print("applied 4 edits (5 lines); backup", p + ".pre_edgecaps68"); return 0
sys.exit(main())
