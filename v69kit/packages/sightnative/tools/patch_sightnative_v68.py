#!/usr/bin/env python3
"""V68 SIGHTNATIVE (sightnative_v68 + hearnative_v68) installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_sightnative_v68.py <source_dir> --check    # every anchor must match exactly once; writes nothing
  python -I tools/patch_sightnative_v68.py <source_dir>            # backs up brain.gd as *.sightnative_v68.bak, hooks, copies files/
  python -I tools/patch_sightnative_v68.py <source_dir> --revert   # puts brain.gd back, removes the copied files and the extension_list line

Copies files/ (module, data, probe, bin/reach_sight.gdextension + 2 DLLs) and makes 5 anchored edits in fps/merge02/brain.gd.
Adds res://bin/reach_sight.gdextension to .godot/extension_list.cfg (creating the file if needed): without that line Godot never loads the library.
Every hook is a no-op while both switches are OFF (the data default). Anchors read from Experiments/x_v68fold2_2026-12-07/source (9 Dec 2026).
"""
import shutil
import sys
from pathlib import Path

MARK = "SIGHTNATIVE"
HERE = Path(__file__).resolve().parent.parent
BRAIN = "fps/merge02/brain.gd"
EXT_LINE = "res://bin/reach_sight.gdextension"

# (anchor, replacement) on brain.gd; each anchor must occur exactly once
EDITS = [
    ('const Cpp := preload("res://fps/v66/cpp/cpp.gd")   # CPPSOLDIER\n',
     'const Cpp := preload("res://fps/v66/cpp/cpp.gd")   # CPPSOLDIER\n'
     'const SightN := preload("res://fps/v68/sightnative/sightnative.gd")   # V68 SIGHTNATIVE (sightnative_v68 / hearnative_v68; off: unchanged)\n'),
    ("\tfor item in near:\n",
     "\tvar sn_v68 = SightN.begin(self, near)   # V68 SIGHTNATIVE (sightnative_v68): the sight checks below in one C++ call (null off)\n"
     "\tfor item in near:\n"),
    ("\t\t\tvis = _can_see(e)\n",
     "\t\t\tvis = SightN.vis(self, sn_v68, checked - 1, e) if sn_v68 != null else _can_see(e)   # V68 SIGHTNATIVE: plain soldiers in C++, the rest through _can_see\n"),
    ("\tif sq_on:   # the squad brain",
     "\tif sn_v68 != null:   # V68 SIGHTNATIVE\n\t\tSightN.end(self, sn_v68)\n"
     "\tif sq_on:   # the squad brain"),
    ("\t\tfor e in enemies:\n\t\t\tif e.global_position.distance_to(s.global_position) < float(hr.feet_m)",
     "\t\tfor e in SightN.feet(self, enemies, float(hr.feet_m)):   # V68 SIGHTNATIVE (hearnative_v68): only those C++ finds within feet_m (off: enemies)\n"
     "\t\t\tif e.global_position.distance_to(s.global_position) < float(hr.feet_m)"),
]


def files_list():
    root = HERE / "files"
    return [p for p in root.rglob("*") if p.is_file()]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    flags = [a for a in sys.argv[1:] if a.startswith("--")]
    if len(args) != 1:
        print(__doc__)
        return 2
    src = Path(args[0]).resolve()
    brain = src / BRAIN
    bak = brain.with_name(brain.name + ".sightnative_v68.bak")
    ext = src / ".godot" / "extension_list.cfg"
    if "--revert" in flags:
        if bak.exists():
            shutil.copy2(bak, brain)
            bak.unlink()
            print("SIGHTNATIVE: brain.gd put back")
        for p in files_list():
            t = src / p.relative_to(HERE / "files")
            if t.exists():
                t.unlink()
        if ext.exists():
            lines = [l for l in ext.read_text(encoding="utf-8").splitlines() if l.strip() != EXT_LINE]
            ext.write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")
        print("SIGHTNATIVE: REVERTED")
        return 0
    raw = brain.read_bytes().decode("utf-8")
    crlf = "\r\n" in raw
    s = raw.replace("\r\n", "\n")
    if MARK in s:
        print("SIGHTNATIVE: already applied (brain.gd has the hooks); nothing to do")
        return 0
    bad = 0
    for old, _new in EDITS:
        n = s.count(old)
        print("  anchor x%d  %s" % (n, old.strip().splitlines()[0][:90]))
        if n != 1:
            bad += 1
    if bad:
        print("SIGHTNATIVE: CHECK FAIL (%d anchors do not match exactly once); nothing written" % bad)
        return 1
    if "--check" in flags:
        print("SIGHTNATIVE: CHECK PASS (5 anchors, %d files to copy)" % len(files_list()))
        return 0
    for old, new in EDITS:
        s = s.replace(old, new, 1)
    shutil.copy2(brain, bak)
    brain.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))
    for p in files_list():
        t = src / p.relative_to(HERE / "files")
        t.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, t)
    cur = ext.read_text(encoding="utf-8") if ext.exists() else ""
    if EXT_LINE not in cur:   # a new .gdextension loads ONLY if listed here; otherwise Godot quietly runs the GDScript fallback (SPREADPAIRS, 9 Dec)
        ext.parent.mkdir(parents=True, exist_ok=True)
        ext.write_text(cur + ("" if cur.endswith("\n") or cur == "" else "\n") + EXT_LINE + "\n", encoding="utf-8")
        print("SIGHTNATIVE: added %s to .godot/extension_list.cfg%s" % (EXT_LINE, "" if cur else " (file created)"))
    if EXT_LINE not in ext.read_text(encoding="utf-8"):
        print("SIGHTNATIVE: APPLY FAIL: %s is not in .godot/extension_list.cfg" % EXT_LINE)
        return 1
    print("SIGHTNATIVE: APPLIED (brain.gd backed up as %s)" % bak.name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
