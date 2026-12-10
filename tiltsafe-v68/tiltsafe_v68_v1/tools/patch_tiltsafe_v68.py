"""TILTSAFE v68 patcher (fiction: a video game). python -I patch_tiltsafe_v68.py <source_dir> [--check|--revert]
Copies files/ into the tree and adds 2 anchored hooks (engines.gd upset disable, deadstick.gd tilt column). --revert restores both files byte for byte."""
import sys, os, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); PKG = os.path.join(HERE, "..", "files")
TAG = "# V68 TILTSAFE"
EDITS = [
 ("fps/v66/enginedmg/engines.gd",
  "\tif absf(want_r) > lim or absf(want_p) > lim:\n\t\t_go_down(game, c, s, \"rolled over\"",
  "\tif (absf(want_r) > lim or absf(want_p) > lim) and load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").upset_disables(c, \"pitch %.0f roll %.0f\" % [rad_to_deg(want_p), rad_to_deg(want_r)]):   # V68 TILTSAFE (tiltsafe_v68): ON = tilt alone never disables (Costa 10 Dec: speed, not tilt)\n\t\t_go_down(game, c, s, \"rolled over\""),
 ("fps/v66/crash/deadstick.gd",
  "\t\tvar frac := clampf((x - float(col[2])) / maxf(0.0001, float(col[3]) - float(col[2])), 0.0, 1.0)\n\t\tif lv > level",
  "\t\tlv = load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").cap(String(col[0]), lv)   # V68 TILTSAFE (tiltsafe_v68): ON = the tilt column makes it hard at most, never fatal\n\t\tvar frac := clampf((x - float(col[2])) / maxf(0.0001, float(col[3]) - float(col[2])), 0.0, 1.0)\n\t\tif lv > level"),
]
def main():
    src = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else ""
    for rel, old, new in EDITS:
        p = os.path.join(src, rel); t = open(p, encoding="utf-8").read()
        if mode == "--revert":
            if TAG in t:
                assert t.count(new) == 1, rel; open(p, "w", encoding="utf-8", newline="").write(t.replace(new, old)); print("reverted", rel)
            continue
        if TAG in t: print("already applied", rel); continue
        n = t.count(old)
        if n != 1: print("TILTSAFE PATCH: anchor count %d in %s" % (n, rel)); sys.exit(1)
        if mode != "--check": open(p, "w", encoding="utf-8", newline="").write(t.replace(old, new)); print("patched", rel)
    if mode == "--check": print("TILTSAFE PATCH: both anchors match once"); return
    if mode == "--revert": return
    for root, _, fs in os.walk(PKG):
        for f in fs:
            a = os.path.join(root, f); rel = os.path.relpath(a, PKG); d = os.path.join(src, rel)
            os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(a, d); print("copied", rel)
    print("TILTSAFE PATCH: applied")
main()
