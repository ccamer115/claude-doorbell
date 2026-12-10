#!/usr/bin/env python3
"""V69 HEXGRID (hexgrid_v69) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_hexgrid_v69.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_hexgrid_v69.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_hexgrid_v69.py <source_dir> --revert   # put back the .hexgrid_v69.bak copies, remove the copied files

Copies files/ (module, data file, gauges) into <source_dir> and adds 6 anchored edits in 3 files. Every edit is a pass-through while hexgrid_v69 is OFF
(the shader block runs only when hex_a > 0, and hex_a is set only by the switch). Anchors read from the V68 fold2 tree (Experiments/x_v68fold2_2026-12-07/source,
Linux runner cache, 10 Dec 2026). Each anchor must be found exactly once or nothing is written. Line endings are kept (LF or CRLF).
"""
import shutil
import sys
from pathlib import Path

MARK = "V69 HEXGRID"
TAG = "hexgrid_v69"
HERE = Path(__file__).resolve().parent.parent
HG = 'load("res://fps/v69/hexgrid/hexgrid.gd")'

SHADER_BLOCK = """\tif (hex_a > 0.001 && v_skirt < 0.5) {   // V69 HEXGRID (hexgrid_v69): Anvil's 36 m build hexes; hex_a is faded in by the script as the camera comes close (0 = not drawn)
\t\tvec2 hp = v_w - hex_org;
\t\tfloat qf = hp.x / (1.5 * hex_r);
\t\tfloat rf = hp.y / (1.7320508 * hex_r) - qf * 0.5;
\t\tfloat sf = -qf - rf;
\t\tfloat qr = round(qf), rr = round(rf), sr = round(sf);
\t\tfloat dq = abs(qr - qf), dr = abs(rr - rf), ds = abs(sr - sf);
\t\tif (dq > dr && dq > ds) { qr = -rr - sr; } else if (dr > ds) { rr = -qr - sr; }
\t\tvec2 hl = hp - vec2(1.5 * hex_r * qr, 1.7320508 * hex_r * (rr + qr * 0.5));
\t\tfloat hk = max(abs(hl.y), max(abs(0.8660254 * hl.x + 0.5 * hl.y), abs(0.8660254 * hl.x - 0.5 * hl.y)));
\t\tfloat hin = 0.8660254 * hex_r;
\t\tfloat hln = 1.0 - clamp((hin - hk) / max(fwidth(hk), 1e-4) - 0.25, 0.0, 1.0);
\t\tfloat hpx = 2.0 * hin / max(max(fwidth(v_w.x), fwidth(v_w.y)), 1e-4);
\t\tvec3 hc = style == 0 ? vec3(0.62, 0.93, 1.0) : vec3(0.16, 0.12, 0.08);
\t\tcol = mix(col, hc, hln * hex_a * smoothstep(14.0, 26.0, hpx));
\t}
"""

# (file, name, anchor, how, text). how: after = text goes on new line(s) after the anchor line; before = before the anchor line.
EDITS = [
    ("fps/v66/desert/tacmap3d_terrain.gdshader", "uniforms", "uniform bool places = true;", "after",
     "uniform float hex_a = 0.0;          // V69 HEXGRID (hexgrid_v69): hex line strength, 0 = off (set by fps/v69/hexgrid/hexgrid.gd from the camera distance)\n"
     "uniform vec2 hex_org = vec2(0.0);   // V69 HEXGRID: world XZ of hex (0,0) = pois.firebase_anvil\n"
     "uniform float hex_r = 18.0;         // V69 HEXGRID: hex edge (= corner radius) in metres, flat-top"),
    ("fps/v66/desert/tacmap3d_terrain.gdshader", "draw", "\tif (v_skirt > 0.5) col =", "before", SHADER_BLOCK.rstrip("\n")),
    ("fps/v66/desert/tacmap3d.gd", "const", 'const TERRAIN_SHADER := preload("res://fps/v66/desert/tacmap3d_terrain.gdshader")', "after",
     'const HexV69 := preload("res://fps/v69/hexgrid/hexgrid.gd")   # V69 HEXGRID (hexgrid_v69): build hexes on the map terrain when zoomed in (off: nothing)'),
    ("fps/v66/desert/tacmap3d.gd", "setup", "\tterrain_mi.material_override = tmat", "after",
     "\tHexV69.map_setup(self)   # V69 HEXGRID (hexgrid_v69): the hex grid's origin and size into the terrain shader (off: nothing)"),
    ("fps/v66/desert/tacmap3d.gd", "tick", "\t_place_cam()\n\t_update_units()", "between",
     "\tHexV69.map_tick(self)   # V69 HEXGRID (hexgrid_v69): hex lines fade in under map_full_m camera distance (off: nothing)"),
    ("fps/v66/desert/desert_game_node.gd", "attach", '\tvar WallLine = load("res://fps/v66/desert/walline.gd")', "before",
     "\t" + HG + ".attach(self, game)   # V69 HEXGRID (hexgrid_v69): build hexes on the ground round you while the requisition menu is open (off: nothing made)"),
]


def _read(p):
    b = p.read_bytes().decode("utf-8")
    crlf = "\r\n" in b
    return b.replace("\r\n", "\n"), crlf


def plan(src):
    errs, out = [], {}
    for rel in sorted({e[0] for e in EDITS}):
        p = src / rel
        if not p.exists():
            errs.append(f"missing {rel}")
            continue
        out[rel] = list(_read(p))
        if MARK in out[rel][0]:
            errs.append(f"{rel}: already has {MARK} hooks (applied before?)")
    if errs:
        return None, errs
    for rel, name, anchor, how, text in EDITS:
        t = out[rel][0]
        n = t.count(anchor)
        if n != 1:
            errs.append(f"{rel} [{name}]: anchor found {n} times (want 1): {anchor[:70]!r}")
            continue
        i = t.index(anchor)
        if how == "after":
            j = t.index("\n", i + len(anchor)) + 1 if "\n" in t[i + len(anchor):] else len(t)
            t = t[:j] + text + "\n" + t[j:]
        elif how == "before":
            j = t.rfind("\n", 0, i) + 1
            t = t[:j] + text + "\n" + t[j:]
        elif how == "between":   # anchor is two lines: put text between them
            a, b = anchor.split("\n", 1)
            t = t.replace(anchor, a + "\n" + text + "\n" + b, 1)
        out[rel][0] = t
    return (None, errs) if errs else (out, [])


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    files = [p for p in (HERE / "files").rglob("*") if p.is_file()]
    if mode == "--revert":
        for rel in sorted({e[0] for e in EDITS}):
            bak = src / (rel + "." + TAG + ".bak")
            if bak.exists():
                shutil.copy2(bak, src / rel)
                bak.unlink()
                print("put back", rel)
        for f in files:
            d = src / f.relative_to(HERE / "files")
            if d.exists():
                d.unlink()
                print("removed", d.relative_to(src))
        return 0
    out, errs = plan(src)
    if errs:
        print("HEXGRID PATCH: NOT APPLIED")
        for e in errs:
            print("  -", e)
        return 1
    print(f"HEXGRID PATCH: all {len(EDITS)} anchors found exactly once")
    if mode == "--check":
        return 0
    for rel, (t, crlf) in out.items():
        p = src / rel
        shutil.copy2(p, src / (rel + "." + TAG + ".bak"))
        p.write_bytes((t.replace("\n", "\r\n") if crlf else t).encode("utf-8"))
        print("hooked", rel)
    for f in files:
        d = src / f.relative_to(HERE / "files")
        d.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, d)
        print("copied", d.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
