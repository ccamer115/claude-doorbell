#!/usr/bin/env python3
"""V68 ROTORSPOOL (rotorspool_v68) hook installer. Fiction: a video game.
Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_rotorspool_v68.py <source_dir> [--apply]  # check every anchor, then apply, then verify every copied file by sha256
  python -I tools/patch_rotorspool_v68.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_rotorspool_v68.py <source_dir> --revert   # put back the .rotorspool_v68.bak copies, remove the copied files
Copies files/ into <source_dir> and applies the anchored edits below. Every hook is a no-op while rotorspool_v68 is OFF (the data default).
Each anchor must match exactly once or nothing is written. Line endings of each file are kept (CRLF or LF).
"""
import hashlib
import shutil
import sys
from pathlib import Path

MARK = "V68 ROTORSPOOL"
SW = "rotorspool_v68"
HERE = Path(__file__).resolve().parent.parent

EDITS = {
    "fps/v66/enginedmg/engines.gd": [
        ("\t\t\te.a = F.fade_a(e, dt) if F.on() else 0.0\n",
         "\t\t\te.a = (load(\"res://fps/v68/rotorspool/rotorspool.gd\").spool_a(e, dt) if load(\"res://fps/v68/rotorspool/rotorspool.gd\").wants(c) else F.fade_a(e, dt)) if F.on() else 0.0   # V68 ROTORSPOOL (rotorspool_v68): a hover craft's hit rotor winds down to a share (off: F1 fade as before)\n",
         None,
         "replace"),
    ],
}


def plan(src: Path):
    out, errs = {}, []
    for rel, edits in EDITS.items():
        p = src / rel
        if not p.exists():
            errs.append(f"missing {rel}")
            continue
        raw = p.read_bytes().decode("utf-8")
        crlf = "\r\n" in raw
        text = raw.replace("\r\n", "\n")
        if MARK in text:
            errs.append(f"{rel}: already has {MARK} hooks (applied before?)")
            continue
        for anchor, repl, ins, how in edits:
            n = text.count(anchor)
            if n != 1:
                errs.append(f"{rel}: anchor found {n} times (want 1): {anchor[:80]!r}")
                continue
            if how == "replace":
                text = text.replace(anchor, repl)
            elif how == "before":
                text = text.replace(anchor, ins + anchor)
            elif how == "after":
                text = text.replace(anchor, anchor + ins)
            elif how == "after_line":
                i = text.index(anchor)
                j = text.index("\n", i)
                text = text[:j] + ins + text[j:]
        out[rel] = text.replace("\n", "\r\n") if crlf else text
    return out, errs


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else "--apply"
    if mode not in ("--apply", "--check", "--revert"):
        print(f"unknown option {mode!r} (use --apply, --check or --revert)")
        return 2
    new_files = [f for f in sorted((HERE / "files").rglob("*")) if f.is_file()]
    if mode == "--check":
        print(f"{MARK} files to copy: {len(new_files)}: " + ", ".join(str(f.relative_to(HERE / 'files')).replace(chr(92), '/') for f in new_files))
    if mode == "--revert":
        for rel in EDITS:
            b = src / (rel + "." + SW + ".bak")
            if b.exists():
                shutil.copy2(b, src / rel)
                b.unlink()
                print("reverted", rel)
        for f in (HERE / "files").rglob("*"):
            if f.is_file():
                t = src / f.relative_to(HERE / "files")
                if t.exists():
                    t.unlink()
                    print("removed", t.relative_to(src))
        print(f"{MARK} PUTBACK: done")
        return 0
    out, errs = plan(src)
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print(f"{MARK} PATCH: nothing written")
        return 1
    print(f"{MARK} PATCH: all {sum(len(v) for v in EDITS.values())} anchors match once")
    if mode == "--check":
        return 0
    for rel, text in out.items():
        p = src / rel
        shutil.copy2(p, src / (rel + "." + SW + ".bak"))
        p.write_bytes(text.encode("utf-8"))
        print("hooked", rel)
    bad = []
    for f in new_files:
        t = src / f.relative_to(HERE / "files")
        t.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, t)
        ok = t.exists() and hashlib.sha256(t.read_bytes()).hexdigest() == hashlib.sha256(f.read_bytes()).hexdigest()
        print("copied" if ok else "COPY FAIL", t.relative_to(src))
        if not ok:
            bad.append(str(t.relative_to(src)))
    print(f"{MARK} COPY-VERIFY: " + ("PASS %d files" % len(new_files) if not bad else "FAIL " + ", ".join(bad)))
    if bad:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
