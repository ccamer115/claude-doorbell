#!/usr/bin/env python3
"""Mammoth GB3 + GB3b + GB3c fold onto a V68 game tree (CS1 ADD8b, Claude1 04:00Z: PC blocker, no tree has the Mammoth).

Stdlib only. Byte-exact: files are read and written as bytes, each file keeps its own line ends (CRLF or LF).

  python mammoth_fold.py --check  --tree <game source> --gb3 <MAMMOTH_GB3 dir> --gb3b <MAMMOTH_GB3b dir> --gb3c <MAMMOTH_GB3c dir>
  python mammoth_fold.py --apply  --tree ... (same package dirs)          # refuses unless --check would pass
  python mammoth_fold.py --remove --tree ...                              # byte-exact put-back from the state folder, then the put-back row
  python mammoth_fold.py --selftest --tree ... (package dirs)             # apply + remove + red on a scratch copy of the touched files only

State folder (backups + manifest): --state, default <tree>_mammoth_fold (a sibling of the tree, never inside it).

What it does (the packages' own APPLY.md files, GB3 -> GB3b -> GB3c, the later package wins):
- copies 13 game files + 6 model files + an empty .gdignore (new files; a file already there is refused unless it is byte-identical);
- 17 hook lines in 6 game files, each placed by text anchors (never line numbers), each marked "MAMMOTH FLOOR":
    fps/v66/desert/nav_desert.gd (1 preload + 6 hooks), fps/v66/desert/deswalk.gd (1 preload + 4 hooks),
    fps/v58/squad_v58.gd (2), fps/v61/squad/commit.gd (1), fps/v59/squadmind/mind.gd (1) (GB3c's squadslot_y_v68 lines),
    data/v61/squad.json ("squadslot_y_v68": false after "squaddeck_v61").
- every package file is checked against the sha256 it shipped with (table below) before anything is written.
Switches after the fold: mammoth_greybox_v68 false (data), squadslot_y_v68 false (data): the game plays as before.
"""
import argparse, hashlib, json, os, shutil, sys, tempfile
from pathlib import Path

# ---- package files: destination -> (package, path in package, sha256) ----------------------------------------------------------------------------
# GB3c's versions where GB3c has one, else GB3b's, else GB3's (the later package wins; shas from each package's SHA256.txt, MEASURED here).
FILES = {
    "data/v68/mammoth_greybox.json": ("gb3c", "game/data/v68/mammoth_greybox.json"),
    "fps/v68/mammoth/mammoth_floor.gd": ("gb3c", "game/fps/v68/mammoth/mammoth_floor.gd"),
    "fps/v68/mammoth/mammoth_greybox.gd": ("gb3c", "game/fps/v68/mammoth/mammoth_greybox.gd"),
    "tests/v68/mammoth/bake_floor.gd": ("gb3c", "game/tests/v68/mammoth/bake_floor.gd"),
    "tests/v68/mammoth/bench_squadslot.gd": ("gb3c", "game/tests/v68/mammoth/bench_squadslot.gd"),
    "tests/v68/mammoth/probe_floor.gd": ("gb3c", "game/tests/v68/mammoth/probe_floor.gd"),
    "tests/v68/mammoth/probe_gb3c.gd": ("gb3c", "game/tests/v68/mammoth/probe_gb3c.gd"),
    "tests/v68/mammoth/probe_parts.gd": ("gb3c", "game/tests/v68/mammoth/probe_parts.gd"),
    "tests/v68/mammoth/clip_floor.gd": ("gb3b", "game/tests/v68/mammoth/clip_floor.gd"),
    "tests/v68/mammoth/clip.gd": ("gb3", "game/tests/v68/mammoth/clip.gd"),
    "tests/v68/mammoth/gb_world.gd": ("gb3", "game/tests/v68/mammoth/gb_world.gd"),
    "tests/v68/mammoth/lightslots2.gd": ("gb3", "game/tests/v68/mammoth/lightslots2.gd"),
    "tests/v68/mammoth/probe_gb2.gd": ("gb3", "game/tests/v68/mammoth/probe_gb2.gd"),
    "tests/v68/mammoth/probe_gb3.gd": ("gb3", "game/tests/v68/mammoth/probe_gb3.gd"),
    "tests/v68/mammoth/probe_walk.gd": ("gb3", "game/tests/v68/mammoth/probe_walk.gd"),
    "tests/v68/mammoth/shots.gd": ("gb3", "game/tests/v68/mammoth/shots.gd"),
    "assets/v68/mammoth_greybox/Mammoth_GB.glb": ("gb3", "models/Mammoth_GB.glb"),
    "assets/v68/mammoth_greybox/Mammoth_GB_COLLISION.glb": ("gb3", "models/Mammoth_GB_COLLISION.glb"),
    "assets/v68/mammoth_greybox/Mammoth_GB_WALK.glb": ("gb3", "models/Mammoth_GB_WALK.glb"),
    "assets/v68/mammoth_greybox/mammoth_greybox_meta.json": ("gb3", "models/mammoth_greybox_meta.json"),
    "assets/v68/mammoth_greybox/Mammoth_GB_FLOOR.bin": ("gb3c", "models/Mammoth_GB_FLOOR.bin"),
}
EMPTY = ["assets/v68/mammoth_greybox/.gdignore"]
# Later versions of a file this fold adds, which --remove may still delete (CS1 ADD8 and ADD8b mammoth_floor.gd: GB3c + link_dy / body_slack / planned_only, + the width check).
LATER_OK = {"fps/v68/mammoth/mammoth_floor.gd": ["a1b3104f", "50fad665"]}

M = "MAMMOTH FLOOR"
# ---- hooks: file -> list of (func line prefix or None, target line prefix or None, "after"|"before", lines, prev line prefix or None) ----------------
# func None + target: a top-level line. target None: right after the func line. Prefixes are matched on the line with its line end removed.
HOOKS = {
    "fps/v66/desert/nav_desert.gd": [
        (None, 'const Cpp := preload("res://fps/v66/cpp/cpp.gd")', "after",
         ['const MFl = preload("res://fps/v68/mammoth/mammoth_floor.gd")   # MAMMOTH FLOOR (mammoth_greybox_v68)'], None),
        ("func is_free_pos(p: Vector3) -> bool:", None, "after",
         ["\tvar mf = MFl.free_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68): on a Mammoth its floor answers", "\tif mf != null: return mf"], None),
        ("func nearest_free_cls(p: Vector3, name: String, max_r := 24) -> Vector3:", None, "after",
         ['\tvar mr = MFl.nearest_or_null(self, p) if name == "soldier" else null   # MAMMOTH FLOOR (mammoth_greybox_v68)', "\tif mr != null: return mr"], None),
        ("func line_free_cls(a: Vector3, b: Vector3, name: String) -> bool:", None, "after",
         ['\tvar ml = MFl.line_or_null(self, a, b) if name == "soldier" else null   # MAMMOTH FLOOR (mammoth_greybox_v68)', "\tif ml != null: return ml"], None),
        ("func reach_from_v60(from: Vector3, p: Vector3) -> Vector3:", None, "after",
         ["\tvar mr = MFl.nearest_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68)", "\tif mr != null: return mr"], None),
        ("func floor_at(p: Vector3) -> float:", None, "after",
         ["\tvar mh = MFl.floor_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68): on a deck, the deck's height", "\tif mh != null: return mh"], None),
        ("func find_path_cls(a: Vector3, b: Vector3, name: String) -> PackedVector3Array:", None, "after",
         ['\tvar mp = MFl.path_or_null(self, a, b) if name == "soldier" else null   # MAMMOTH FLOOR (mammoth_greybox_v68)', "\tif mp != null: return mp"], None),
    ],
    "fps/v66/desert/deswalk.gd": [
        (None, 'const Cpp := preload("res://fps/v66/cpp/cpp.gd")', "after",
         ['const MF = preload("res://fps/v68/mammoth/mammoth_floor.gd")   # MAMMOTH FLOOR (mammoth_greybox_v68)'], None),
        ("static func enter(s, st, nav, FWMAP: int) -> bool:", "\t\treturn false", "after",
         ["\tif MF.enter(s, st, nav, FWMAP):   # MAMMOTH FLOOR (mammoth_greybox_v68): on a Mammoth its floor takes him", "\t\tst.mode = FWMAP", "\t\treturn true"],
         "\tif not on():"),
        ("static func step(s, st, nav, dt: float, scale: float) -> bool:", "\tstats.map_steps += 1", "after",
         ["\tif MF.walk(s, st, nav, dt, scale): return true   # MAMMOTH FLOOR (mammoth_greybox_v68): on a Mammoth its floor walks him"], None),
        ("static func after_slide(s, st, nav, dt: float, FWMAP: int) -> void:", None, "after",
         ["\tif MF.after_slide(s, st, nav, dt, FWMAP): return   # MAMMOTH FLOOR (mammoth_greybox_v68)"], None),
        ("static func snap_spawn(nav, pos: Vector3) -> Vector3:", None, "after",
         ["\tvar ms = MF.snap_or_null(nav, pos)   # MAMMOTH FLOOR (mammoth_greybox_v68)", "\tif ms != null: return ms"], None),
    ],
    "fps/v58/squad_v58.gd": [
        ("func follow_slot(s) -> Vector3:", "\treturn Vector3(slot.x, 0.0, slot.z)", "before",
         ['\tif MammothFloor.keeps_height(slot) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68"): return Vector3(slot.x, float(d.nav.floor_at(slot)), slot.z)   # MAMMOTH FLOOR (squadslot_y_v68)'], None),
        ("func _deck_y61(p: Vector3) -> float:", "\treturn 0.0", "before",
         ['\tif MammothFloor.keeps_height(p) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68"): return float(d.nav.floor_at(p))   # MAMMOTH FLOOR (squadslot_y_v68)'], None),
    ],
    "fps/v61/squad/commit.gd": [
        ("static func _deck(b, p: Vector3) -> Vector3:", "\treturn _flat(p)", "before",
         ['\tif MammothFloor.keeps_height(p) and L.flag("squadslot_y_v68"): return Vector3(p.x, float(b.d.nav.floor_at(p)), p.z)   # MAMMOTH FLOOR (squadslot_y_v68)'], None),
    ],
    "fps/v59/squadmind/mind.gd": [
        ("func _area_c(s, q: Dictionary) -> Vector3:", "\t\t\treturn _flat((g.player as Node3D).global_position)", "before",
         ['\t\t\tif MammothFloor.keeps_height((g.player as Node3D).global_position) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68"): return (g.player as Node3D).global_position   # MAMMOTH FLOOR (squadslot_y_v68)'], None),
    ],
}
JSON_FILE = "data/v61/squad.json"
JSON_KEY_AFTER = '"squaddeck_v61": true'
JSON_NEW = '"squadslot_y_v68": false'
# Known base shas (sha256, first 16 hex) of the hooked files. Not required: the anchors decide; an unknown sha is reported, not refused.
KNOWN_BASE = {
    "fps/v66/desert/nav_desert.gd": {"a8a04ef380b66259": "28 Nov main 4a44dd4", "d629cead1eb23960": "laptop copy 7 Dec (DESERTRIM)"},
    "fps/v66/desert/deswalk.gd": {"45e0072a9da16a70": "28 Nov main 4a44dd4", "bb7dca375b3e62a0": "laptop copy 7 Dec (DESERTRIM)"},
    "fps/v58/squad_v58.gd": {"6aee7be52e0786ff": "28 Nov main 4a44dd4"},
    "fps/v61/squad/commit.gd": {"104658dbc69534b5": "28 Nov main 4a44dd4"},
    "fps/v59/squadmind/mind.gd": {"2217d393c231055c": "28 Nov main 4a44dd4"},
    "data/v61/squad.json": {"cd984e4321c177f9": "28 Nov main 4a44dd4"},
}
PKG_SHA = {}   # filled from each package's SHA256.txt and checked against the table in PKG_SHA_WANT
PKG_SHA_WANT = {   # sha256 first 16 hex of each package file used (MEASURED from the delivered packages)
    ("gb3c", "game/data/v68/mammoth_greybox.json"): "d9fac0a9542e331f",
    ("gb3c", "game/fps/v68/mammoth/mammoth_floor.gd"): "6dc8134b385322e2",
    ("gb3c", "game/fps/v68/mammoth/mammoth_greybox.gd"): "4a2190fa0c351904",
    ("gb3c", "game/tests/v68/mammoth/bake_floor.gd"): "92ce558142d02731",
    ("gb3c", "game/tests/v68/mammoth/bench_squadslot.gd"): "558c08dbb4e55798",
    ("gb3c", "game/tests/v68/mammoth/probe_floor.gd"): "d63421cc22c5d4b5",
    ("gb3c", "game/tests/v68/mammoth/probe_gb3c.gd"): "146a6beb511064e3",
    ("gb3c", "game/tests/v68/mammoth/probe_parts.gd"): "f1d8a1d1d7089116",
    ("gb3b", "game/tests/v68/mammoth/clip_floor.gd"): "a9ee19dfb7b90805",
    ("gb3", "game/tests/v68/mammoth/clip.gd"): "27dbc99acecb2530",
    ("gb3", "game/tests/v68/mammoth/gb_world.gd"): "7371e3d17cbb352b",
    ("gb3", "game/tests/v68/mammoth/lightslots2.gd"): "1e43c1dc51c89572",
    ("gb3", "game/tests/v68/mammoth/probe_gb2.gd"): "7f957c43fcd44331",
    ("gb3", "game/tests/v68/mammoth/probe_gb3.gd"): "a9a2da9c1532664e",
    ("gb3", "game/tests/v68/mammoth/probe_walk.gd"): "23f5aaa2d8f74c8f",
    ("gb3", "game/tests/v68/mammoth/shots.gd"): "a36e81642f3099c7",
    ("gb3", "models/Mammoth_GB.glb"): "026f8b0c42a74d9b",
    ("gb3", "models/Mammoth_GB_COLLISION.glb"): "8387385b62572dac",
    ("gb3", "models/Mammoth_GB_WALK.glb"): "bb161a0621dfb9b9",
    ("gb3", "models/mammoth_greybox_meta.json"): "fc21c674d4bd8d02",
    ("gb3c", "models/Mammoth_GB_FLOOR.bin"): "16e1459f3b2a6c57",
}


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def eol_of(b: bytes) -> bytes:
    return b"\r\n" if b"\r\n" in b else b"\n"


def split_lines(b: bytes):
    """lines without their ends, the end used, and whether the file ends with one"""
    e = eol_of(b)
    t = b.decode("utf-8")
    ends = t.endswith(e.decode())
    ls = t.split(e.decode())
    if ends:
        ls = ls[:-1]
    return ls, e.decode(), ends


def join_lines(ls, e, ends) -> bytes:
    return (e.join(ls) + (e if ends else "")).encode("utf-8")


def plan_hooks(rel: str, b: bytes):
    """returns (new bytes, notes) or raises ValueError with the reason"""
    ls, e, ends = split_lines(b)
    if any(M in l for l in ls):
        raise ValueError("already has MAMMOTH FLOOR lines (folded before?)")
    inserts = []   # (index to insert at, lines)
    for fn, target, where, lines, prev in HOOKS[rel]:
        if fn is None:
            hits = [i for i, l in enumerate(ls) if l.startswith(target)]
            if len(hits) != 1:
                raise ValueError("anchor %r found %d times (want 1)" % (target, len(hits)))
            at = hits[0] + 1 if where == "after" else hits[0]
        else:
            fh = [i for i, l in enumerate(ls) if l.rstrip() == fn]
            if len(fh) != 1:
                raise ValueError("func %r found %d times (want 1)" % (fn, len(fh)))
            i0 = fh[0]
            i1 = next((j for j in range(i0 + 1, len(ls)) if ls[j].startswith("func ") or ls[j].startswith("static func ")), len(ls))
            if target is None:
                at = i0 + 1
            else:
                hits = [j for j in range(i0 + 1, i1) if ls[j].rstrip() == target or (ls[j].startswith(target) and ls[j][len(target):].lstrip().startswith("#"))]
                if prev is not None:
                    hits = [j for j in hits if ls[j - 1].rstrip() == prev]
                    hits = hits[:1]   # the first `return false` after `if not on():`
                if len(hits) != 1:
                    raise ValueError("in %r: anchor %r found %d times (want 1)" % (fn, target, len(hits)))
                at = hits[0] + 1 if where == "after" else hits[0]
        inserts.append((at, lines))
    for at, lines in sorted(inserts, key=lambda x: -x[0]):
        ls[at:at] = lines
    return join_lines(ls, e, ends), "%d hooks" % len(inserts)


def plan_json(b: bytes):
    ls, e, ends = split_lines(b)
    if any("squadslot_y_v68" in l for l in ls):
        raise ValueError("already has squadslot_y_v68")
    hits = [i for i, l in enumerate(ls) if l.strip().rstrip(",") == JSON_KEY_AFTER]
    if len(hits) != 1:
        raise ValueError("%s found %d times (want 1)" % (JSON_KEY_AFTER, len(hits)))
    i = hits[0]
    ind = ls[i][: len(ls[i]) - len(ls[i].lstrip())]
    if ls[i].rstrip().endswith(","):
        ls.insert(i + 1, ind + JSON_NEW + ",")
    else:
        ls[i] = ls[i].rstrip() + ","
        ls.insert(i + 1, ind + JSON_NEW)
    out = join_lines(ls, e, ends)
    doc = json.loads(out.decode("utf-8"))
    if doc.get("flags", {}).get("squadslot_y_v68") is not False:
        raise ValueError("squadslot_y_v68 not under flags after the edit")
    return out, "1 key"


def pkg_dirs(a):
    d = {"gb3": a.gb3, "gb3b": a.gb3b, "gb3c": a.gb3c}
    for k, v in d.items():
        if v is None:
            raise SystemExit("MAMMOTH-FOLD: FAIL (--%s not given)" % k)
    return {k: Path(v) for k, v in d.items()}


def check(a, quiet=False):
    """returns (ok, rows, plan) where plan = {rel: new bytes or ('copy', src)}"""
    tree = Path(a.tree)
    rows, ok, plan = [], True, {}
    pk = pkg_dirs(a)
    for rel, (p, src) in FILES.items():
        f = pk[p] / src
        if not f.is_file():
            ok = False
            rows.append("MISSING package file %s/%s" % (p, src))
            continue
        h = sha(f.read_bytes())
        want = PKG_SHA_WANT[(p, src)]
        if not h.startswith(want):
            ok = False
            rows.append("BAD sha %s/%s %s (want %s)" % (p, src, h[:16], want))
            continue
        dst = tree / rel
        if dst.exists():
            if sha(dst.read_bytes()) == h:
                rows.append("same %s (already there, byte-identical: left)" % rel)
                continue
            ok = False
            rows.append("CLASH %s exists and differs (%s)" % (rel, sha(dst.read_bytes())[:16]))
            continue
        plan[rel] = ("copy", f, h)
    for rel in EMPTY:
        if not (tree / rel).exists():
            plan[rel] = ("empty", None, sha(b""))
    for rel in list(HOOKS) + [JSON_FILE]:
        f = tree / rel
        if not f.is_file():
            ok = False
            rows.append("MISSING tree file %s" % rel)
            continue
        b = f.read_bytes()
        h = sha(b)
        known = KNOWN_BASE.get(rel, {}).get(h[:16])
        try:
            nb, note = plan_json(b) if rel == JSON_FILE else plan_hooks(rel, b)
            plan[rel] = ("edit", b, nb)
            rows.append("ok %s base %s (%s): %s, after %s" % (rel, h[:16], known or "sha not in the known list; anchors found", note, sha(nb)[:16]))
        except ValueError as ex:
            ok = False
            rows.append("REFUSED %s base %s: %s" % (rel, h[:16], ex))
    if not quiet:
        for r in rows:
            print("  " + r)
        print("MAMMOTH-FOLD CHECK: %s (%d files to copy, %d to hook; tree %s)" % ("PASS" if ok else "FAIL", sum(1 for v in plan.values() if v[0] in ("copy", "empty")),
              sum(1 for v in plan.values() if v[0] == "edit"), tree))
    return ok, rows, plan


def state_dir(a) -> Path:
    return Path(a.state) if a.state else Path(str(Path(a.tree).resolve()) + "_mammoth_fold")


def apply(a):
    ok, rows, plan = check(a)
    if not ok:
        print("MAMMOTH-FOLD APPLY: FAIL (check refused; nothing written)")
        return 1
    st = state_dir(a)
    if (st / "manifest.json").exists():
        print("MAMMOTH-FOLD APPLY: FAIL (a fold is already recorded in %s; --remove first)" % st)
        return 1
    tree = Path(a.tree)
    (st / "orig").mkdir(parents=True, exist_ok=True)
    man = {"tree": str(tree.resolve()), "new": {}, "edited": {}, "new_dirs": []}
    for rel, v in plan.items():   # backups first, then writes
        if v[0] == "edit":
            bk = st / "orig" / rel
            bk.parent.mkdir(parents=True, exist_ok=True)
            bk.write_bytes(v[1])
            if sha(bk.read_bytes()) != sha(v[1]):
                print("MAMMOTH-FOLD APPLY: FAIL (backup of %s did not read back)" % rel)
                return 1
    for rel, v in plan.items():
        dst = tree / rel
        d = dst.parent
        made = []
        while not d.exists():
            made.append(str(d.relative_to(tree)).replace("\\", "/"))
            d = d.parent
        for m in reversed(made):
            if m not in man["new_dirs"]:
                man["new_dirs"].append(m)
        dst.parent.mkdir(parents=True, exist_ok=True)
        if v[0] == "copy":
            shutil.copyfile(v[1], dst)
            man["new"][rel] = v[2]
        elif v[0] == "empty":
            dst.write_bytes(b"")
            man["new"][rel] = v[2]
        else:
            dst.write_bytes(v[2])
            man["edited"][rel] = {"before": sha(v[1]), "after": sha(v[2])}
    (st / "manifest.json").write_text(json.dumps(man, indent=1))
    bad = [r for r, h in man["new"].items() if sha((tree / r).read_bytes()) != h] + [r for r, x in man["edited"].items() if sha((tree / r).read_bytes()) != x["after"]]
    print("MAMMOTH-FOLD APPLY: %s (%d files added, %d hooked, %d new folders; state %s%s)" % ("PASS" if not bad else "FAIL", len(man["new"]), len(man["edited"]),
          len(man["new_dirs"]), st, "; read-back bad: " + ", ".join(bad) if bad else ""))
    print("  switches unchanged: mammoth_greybox_v68 false (data/v68/mammoth_greybox.json), squadslot_y_v68 false (data/v61/squad.json)")
    return 0 if not bad else 1


def remove(a, red=False):
    st = state_dir(a)
    mf = st / "manifest.json"
    if not mf.exists():
        print("MAMMOTH-FOLD-PUTBACK: FAIL (no fold recorded in %s)" % st)
        return 1
    man = json.loads(mf.read_text())
    tree = Path(a.tree)
    refused = []
    for rel, x in man["edited"].items():   # refuse before writing anything if a hooked file changed since the fold
        cur = sha((tree / rel).read_bytes()) if (tree / rel).exists() else "gone"
        if cur != x["after"] and not a.force:
            refused.append("%s changed since the fold (%s, folded %s)" % (rel, cur[:16], x["after"][:16]))
    for rel, h in man["new"].items():
        f = tree / rel
        if f.exists():
            cur = sha(f.read_bytes())
            if cur != h and not any(cur.startswith(s) for s in LATER_OK.get(rel, [])) and not a.force:
                refused.append("%s changed since the fold (%s; not a known later version)" % (rel, cur[:16]))
    if refused:
        print("MAMMOTH-FOLD-PUTBACK: FAIL (refused, nothing changed: %s; --force to put back anyway)" % "; ".join(refused))
        return 1
    skip = "fps/v66/desert/nav_desert.gd" if red else None   # the red: one hooked file left folded
    for rel in man["edited"]:
        if rel == skip:
            continue
        (tree / rel).write_bytes((st / "orig" / rel).read_bytes())
    for rel in man["new"]:
        f = tree / rel
        if f.exists():
            f.unlink()
        for side in (".import", ".uid"):   # the editor's side files of a file the fold added (model import, script uid)
            imp = Path(str(f) + side)
            if imp.exists():
                imp.unlink()
    left_dirs = []
    for d in sorted(man["new_dirs"], key=lambda s: -s.count("/")):
        p = tree / d
        if p.exists():
            try:
                p.rmdir()
            except OSError:
                left_dirs.append(d)
    # the put-back row (OLDMODEL): every hooked file byte-identical to its backup and its recorded base sha, every added file gone
    bad = []
    for rel, x in man["edited"].items():
        cur = sha((tree / rel).read_bytes())
        if cur != x["before"]:
            bad.append("%s %s != base %s" % (rel, cur[:16], x["before"][:16]))
    for rel in man["new"]:
        if (tree / rel).exists():
            bad.append("%s still there" % rel)
    marks = []
    for rel in man["edited"]:
        b = (tree / rel).read_bytes().decode("utf-8")
        if M in b or "squadslot_y_v68" in b:
            marks.append(rel)
    ok = not bad and not marks
    print("MAMMOTH-FOLD-PUTBACK: %s (%d hooked files back to their base sha, %d added files removed, MAMMOTH FLOOR / squadslot_y_v68 left in %d files%s%s%s)" % (
        "PASS" if ok else "FAIL", len(man["edited"]) - len([b for b in bad if "!=" in b]), len(man["new"]) - len([b for b in bad if "still" in b]), len(marks),
        "; " + "; ".join(bad) if bad else "", "; folders left (not empty): " + ", ".join(left_dirs) if left_dirs else "", "; RED: nav_desert.gd left folded" if red else ""))
    if ok:
        shutil.rmtree(st)
    return 0 if ok else 1


def selftest(a):
    """apply + remove + red on a scratch copy holding only the 6 files the fold edits (the real tree is not touched)"""
    tmp = Path(tempfile.mkdtemp(prefix="mammoth_fold_selftest_"))
    try:
        t = tmp / "tree"
        for rel in list(HOOKS) + [JSON_FILE]:
            (t / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(Path(a.tree) / rel, t / rel)
        before = {rel: sha((t / rel).read_bytes()) for rel in list(HOOKS) + [JSON_FILE]}
        b = argparse.Namespace(**vars(a))
        b.tree, b.state, b.force = str(t), str(tmp / "state"), False
        r1 = apply(b)
        r2 = remove(b)
        same = all(sha((t / rel).read_bytes()) == h for rel, h in before.items())
        extra = [str(p.relative_to(t)) for p in t.rglob("*") if p.is_file() and str(p.relative_to(t)).replace("\\", "/") not in before]
        print("MAMMOTH-FOLD SELFTEST: %s (apply %s, put-back %s, 6 files byte-identical to before %s, stray files %d)" % (
            "PASS" if r1 == 0 and r2 == 0 and same and not extra else "FAIL", r1 == 0, r2 == 0, same, len(extra)))
        r3 = apply(b)
        r4 = remove(b, red=True)
        print("MAMMOTH-FOLD SELFTEST RED: %s (one hooked file left folded: the put-back row %s)" % ("PASS" if r3 == 0 and r4 != 0 else "FAIL",
              "FAILED as it must" if r4 != 0 else "PASSED (the red did not bite)"))
        b.force = True   # tidy: the red left nav_desert.gd folded; --force puts it back
        rem = remove(b)
        return 0 if (r1 == 0 and r2 == 0 and same and not extra and r3 == 0 and r4 != 0) else 1
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--check", action="store_true")
    g.add_argument("--apply", action="store_true")
    g.add_argument("--remove", action="store_true")
    g.add_argument("--selftest", action="store_true")
    ap.add_argument("--tree", required=True)
    ap.add_argument("--gb3")
    ap.add_argument("--gb3b")
    ap.add_argument("--gb3c")
    ap.add_argument("--state")
    ap.add_argument("--force", action="store_true", help="--remove: put back even if a file changed since the fold")
    ap.add_argument("--red", action="store_true", help="--remove: leave nav_desert.gd folded (the put-back row must FAIL)")
    a = ap.parse_args()
    if a.check:
        return 0 if check(a)[0] else 1
    if a.apply:
        return apply(a)
    if a.remove:
        return remove(a, red=a.red)
    return selftest(a)


if __name__ == "__main__":
    sys.exit(main())
