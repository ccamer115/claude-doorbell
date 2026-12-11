#!/usr/bin/env python3
"""SPREADPAIRS (spreadpairs_v68) patcher: 3 anchors in fps/merge02/spread_v571.gd (the only game file touched), plus the package's new files.
  python -I tools/patch_spreadpairs_v68.py <source_dir> --check | --apply | --revert
Switch off (env REACH_SPREADPAIRS_V68 unset) = the original loops run, re-indented one level under an else (same statements, same order).
Fiction: a video game."""
import hashlib
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PKG = os.path.dirname(HERE)
TARGET = "fps/merge02/spread_v571.gd"
TAG = "# SPREADPAIRS (spreadpairs_v68)"
NEW_FILES = ["tests/v68spreadpairs/sp_probe.gd", "tests/v68cppnov/nov_probe.gd", "bin/reach_ai.gdextension", "bin/reach_ai.windows.template_debug.x86_64.dll", "bin/reach_ai.windows.template_release.x86_64.dll",
             "fps/v68/spreadpairs/spreadpairs.gd", "tests/v68spreadpairs/unit_pairs.gd", "tests/v68spreadpairs/stub_soldier.gd"]

A1_OLD = 'const PATH := "res://data/merge021/slice_soldiers_v571.json"\n'
A1_NEW = A1_OLD + 'const SpreadPairsV68 := preload("res://fps/v68/spreadpairs/spreadpairs.gd")   ' + TAG + ': close pairs in C++ (switch OFF = the loops below)\n'

SETTLE_HEAD = "\tfor i in live.size():\n\t\tvar a: Node = live[i]\n\t\tfor j in range(i + 1, live.size()):\n\t\t\tvar b: Node = live[j]\n"
SETTLE_END = "\tfor k in ovl_t.keys():\n"
BUNCH_HEAD = "\tfor i in n:\n\t\tvar pa: Vector3 = live[i].global_position\n"
BUNCH_END = "\t\t\t\t(nb[j] as Array).append(i)\n"


EXT = "res://bin/reach_ai.gdextension"


def ext_list(src, add):
    """Godot loads only the extensions named in .godot/extension_list.cfg, which is written by an import pass.
    A new .gdextension copied into a tree that is never re-imported is silently skipped (PC run 1, 9 Dec 16:50Z).
    --apply adds the line, --revert takes it out; `godot --headless --import --path <tree>` does the same."""
    p = os.path.join(src, ".godot", "extension_list.cfg")
    lines = []
    if os.path.isfile(p):
        lines = [l.strip() for l in open(p, encoding="utf-8").read().splitlines() if l.strip()]
    if add and EXT not in lines:
        lines.append(EXT)
    if not add:
        lines = [l for l in lines if l != EXT]
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w", encoding="utf-8", newline="\n").write("".join(l + "\n" for l in lines))
    return lines


def indent(block):
    return "".join(("\t" + l) if l.strip() else l for l in block.splitlines(True))


def settle_pair_func(body):
    # the loop body (3 tabs deep, after `var b`) as a method on one pair: 2 tabs fewer; a `continue` of the pair loop (now 2 tabs) -> return;
    # the inner `for c in [b, a]` loop keeps its own continue (3 tabs)
    out = []
    for l in body.splitlines(True):
        assert not l.strip() or l.startswith("\t\t\t"), "body depth: " + l
        l = l[2:] if l.strip() else l
        if l == "\t\tcontinue\n":
            l = "\t\treturn\n"
        out.append(l)
    return ("\n\n## " + TAG[2:] + ": one pair of _settle's loop body, unchanged (the pair loop's continue -> return); used only with the switch on\n"
            "func _settle_pair_v68(d: Node, a: Node, b: Node, step: float, now: float, seen: Dictionary, r2: float) -> void:\n" + "".join(out))


def transform(src):
    assert src.count(A1_OLD) == 1, "anchor A1"
    assert src.count(SETTLE_HEAD) == 1 and src.count(SETTLE_END) == 1, "anchor A2"
    assert src.count(BUNCH_HEAD) == 1 and src.count(BUNCH_END) == 1, "anchor A3"
    s = src.replace(A1_OLD, A1_NEW)
    i0 = s.index(SETTLE_HEAD)
    i1 = s.index(SETTLE_END, i0)
    loop = s[i0:i1]
    body = loop[len(SETTLE_HEAD):]
    new_settle = ("\tif SpreadPairsV68.shadow():   " + TAG + ": measurement only, the loop below still decides\n"
                  "\t\tSpreadPairsV68.shadow_check(live, r2, 0)\n"
                  "\tif SpreadPairsV68.on():   " + TAG + ": the close pairs from C++ in this loop's own order, the same body per pair\n"
                  "\t\tvar pr_v68: PackedInt32Array = SpreadPairsV68.pairs(live, r2, 0)\n"
                  "\t\tfor q_v68 in range(0, pr_v68.size(), 2):\n"
                  "\t\t\t_settle_pair_v68(d, live[pr_v68[q_v68]], live[pr_v68[q_v68 + 1]], step, now, seen, r2)\n"
                  "\telse:\n" + indent(loop))
    s = s[:i0] + new_settle + s[i1:]
    j0 = s.index(BUNCH_HEAD)
    j1 = s.index(BUNCH_END, j0) + len(BUNCH_END)
    bl = s[j0:j1]
    new_bunch = ("\tif SpreadPairsV68.shadow():   " + TAG + "\n"
                 "\t\tSpreadPairsV68.shadow_check(live, r2, 1)\n"
                 "\tif SpreadPairsV68.on():   " + TAG + ": the same-team pairs from C++, appended in this loop's own order\n"
                 "\t\tvar pb_v68: PackedInt32Array = SpreadPairsV68.pairs(live, r2, 1)\n"
                 "\t\tfor q_v68 in range(0, pb_v68.size(), 2):\n"
                 "\t\t\t(nb[pb_v68[q_v68]] as Array).append(pb_v68[q_v68 + 1])\n"
                 "\t\t\t(nb[pb_v68[q_v68 + 1]] as Array).append(pb_v68[q_v68])\n"
                 "\telse:\n" + indent(bl))
    s = s[:j0] + new_bunch + s[j1:]
    s = s.rstrip("\n") + "\n" + settle_pair_func(body)
    return s


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--revert"):
        print(__doc__)
        return 2
    src, mode = sys.argv[1], sys.argv[2]
    tp = os.path.join(src, TARGET)
    bak = tp + ".spreadpairs_v68.bak"
    txt = open(tp, encoding="utf-8", newline="").read()
    if mode == "--revert":
        if not os.path.isfile(bak):
            print("SPREADPAIRS revert: no backup")
            return 1
        shutil.copyfile(bak, tp)
        os.remove(bak)
        for f in NEW_FILES:
            p = os.path.join(src, f)
            if os.path.isfile(p):
                os.remove(p)
        ext_list(src, False)
        print("SPREADPAIRS revert: done (reach_ai taken out of .godot/extension_list.cfg)")
        return 0
    if TAG in txt:
        if mode == "--apply":
            ext_list(src, True)
            print("SPREADPAIRS: already applied; .godot/extension_list.cfg now lists reach_ai")
            return 0
        print("SPREADPAIRS: already applied")
        return 0
    crlf = "\r\n" in txt
    t = txt.replace("\r\n", "\n")
    try:
        out = transform(t)
    except AssertionError as e:
        print("SPREADPAIRS %s: FAIL (%s); sha256 %s" % (mode, e, hashlib.sha256(txt.encode()).hexdigest()))
        return 1
    if mode == "--check":
        print("SPREADPAIRS check: PASS (3 anchors found once each)")
        return 0
    shutil.copyfile(tp, bak)
    if crlf:
        out = out.replace("\n", "\r\n")
    open(tp, "w", encoding="utf-8", newline="").write(out)
    for f in NEW_FILES:
        s = os.path.join(PKG, "files", f)
        d = os.path.join(src, f)
        os.makedirs(os.path.dirname(d), exist_ok=True)
        shutil.copyfile(s, d)
    lines = ext_list(src, True)
    print("SPREADPAIRS apply: PASS (spread_v571.gd patched, %d files added, extension_list.cfg: %s)" % (len(NEW_FILES), ", ".join(lines)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
