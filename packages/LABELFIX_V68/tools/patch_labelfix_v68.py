#!/usr/bin/env python3
"""LABELFIX_V68 (#118) patcher. Usage: python3 patch_labelfix_v68.py <source_root> [--check|--revert]
Copies files/ into the tree and adds 4 hooks to fps/v66/desert/tacmap3d.gd. Keeps tacmap3d.gd.labelfix_v68.bak for a byte-exact --revert.
Fiction: a video game."""
import sys, os, shutil
HERE = os.path.dirname(os.path.abspath(__file__))
FILES = os.path.join(HERE, "..", "files")
T = "fps/v66/desert/tacmap3d.gd"
TAG = "# V68 LABELFIX (#118)"
NEW_FILES = ["fps/v68/labelfix/labelfix.gd", "data/v68/labelfix.json", "tests/v68labelfix/unit_labelfix.gd", "tests/v68labelfix/ri_labelfix.gd"]
HOOKS = [
 ("\tfor ls in contacts.last_seen(clock):\n\t\tvar q4 := _to_screen(",
  "\tvar lfx_plan = null   " + TAG + ": YOU and LAST SEEN labels take free spots (OFF = old offsets)\n"
  "\tif load(\"res://fps/v68/labelfix/labelfix.gd\").on():\n"
  "\t\tvar lfx_pl: Vector3 = game.player.global_position\n"
  "\t\tvar lfx_dq: Array = []\n"
  "\t\tfor ls0 in contacts.last_seen(clock):\n"
  "\t\t\tlfx_dq.append(_to_screen(Vector3(float(ls0[1]), _ground_h(float(ls0[1]), float(ls0[2])) * vex, float(ls0[2]))))\n"
  "\t\tlfx_plan = load(\"res://fps/v68/labelfix/labelfix.gd\").plan(font, _to_screen(Vector3(lfx_pl.x, _ground_h(lfx_pl.x, lfx_pl.z) * vex, lfx_pl.z)), lfx_dq)\n"
  "\tvar lfx_i := -1\n"
  "\tfor ls in contacts.last_seen(clock):\n\t\tlfx_i += 1\n\t\tvar q4 := _to_screen("),
 ("\t\t_label(font, \"LAST SEEN\", q4 + Vector2(0, 22), 9, c4)\n",
  "\t\t_label(font, \"LAST SEEN\", q4 + Vector2(0, 22) if lfx_plan == null else (lfx_plan.ls[lfx_i] as Vector2), 9, c4)   " + TAG + "\n"),
 ("\t\t_label(font, \"YOU\", me + Vector2(0, 26), 11, col(\"me\"))\n",
  "\t\t_label(font, \"YOU\", me + Vector2(0, 26) if lfx_plan == null else (lfx_plan.you as Vector2), 11, col(\"me\"))   " + TAG + "\n"),
]

def main():
    root = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else ""
    p = os.path.join(root, T); bak = p + ".labelfix_v68.bak"
    if mode == "--revert":
        if not os.path.exists(bak): sys.exit("no backup")
        shutil.copyfile(bak, p); os.remove(bak)
        for rel in NEW_FILES:   # fixed list: works even when files/ is not beside the patcher
            dst = os.path.join(root, *rel.split("/"))
            if os.path.exists(dst): os.remove(dst)
        for rel in ("fps/v68/labelfix", "tests/v68labelfix"):
            d = os.path.join(root, *rel.split("/"))
            if os.path.isdir(d) and not os.listdir(d): os.rmdir(d)
        print("LABELFIX reverted"); return
    s = open(p, "rb").read().decode("utf-8")
    if TAG in s: sys.exit("already patched")
    nl = "\r\n" if "\r\n" in s else "\n"   # tacmap3d.gd is CRLF on the PC tree
    hooks = [(a.replace("\n", nl), b.replace("\n", nl)) for a, b in HOOKS]
    for a, _ in hooks:
        n = s.count(a)
        if n != 1: sys.exit("anchor count %d: %r" % (n, a[:60]))
    if mode == "--check": print("LABELFIX check OK (3 anchors, 1 each)"); return
    shutil.copyfile(p, bak)
    for a, b in hooks: s = s.replace(a, b)
    open(p, "wb").write(s.encode("utf-8"))
    for d, _, fs in os.walk(FILES):
        for f in fs:
            src = os.path.join(d, f); dst = os.path.join(root, os.path.relpath(src, FILES))
            os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(src, dst)
    print("LABELFIX applied (3 hooks in %s + module, data, gauge)" % T)
main()
