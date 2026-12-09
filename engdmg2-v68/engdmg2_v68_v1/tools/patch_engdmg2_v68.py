#!/usr/bin/env python3
"""V68 ENGDMG v2 (engdmg2_v68) patcher. Fiction: a video game.
  python -I tools/patch_engdmg2_v68.py <source_dir> --check    # bases + anchors, writes nothing
  python -I tools/patch_engdmg2_v68.py <source_dir>            # backs up *.engdmg2_v68.bak, applies
  python -I tools/patch_engdmg2_v68.py <source_dir> --revert   # restores the .bak files, removes the new files
Replaced files must be at their base sha256 (the 9 Dec laptop master, Claude 2 handoff). engines.gd may also carry the ROTORSPOOL hook
(rotorspool_v68): then the new engines.gd gets that same one-line hook again. CRLF/LF of each file is kept."""
import hashlib, shutil, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
MARK = ".engdmg2_v68.bak"
REPLACED = {  # path -> base sha256 (LF-normalised)
    "fps/v66/enginedmg/engines.gd": "66da186f3d1b1af80903ac762e44e8eb0609f3c0b997916aaebecfcb3479f472",
    "tests/v66/enginedmg/test_enginedmg.gd": "f20acbb92f30ed21f6c8296b9992e6243c906ffc031cc1fef8b593d251a848e8",
    "data/v66/enginedmg.json": "b848ecb80316d555eedadcd2b3ef813c9f8b0877f85acb22d436b7ec74cbe0d6",
}
NEW = ["fps/v68/engdmg2/engdmg2.gd", "data/v68/engdmg2.json", "tests/v68/ri_flight/ri_flight.gd", "tests/v68/ri_flight/README.md"]
ROT_OLD = "\t\t\te.a = F.fade_a(e, dt) if F.on() else 0.0\n"
ROT_TAG = "V68 ROTORSPOOL"
ANCHORS = {
    "fps/actors/dropship/controller.gd": [
        ("\tif CrashDSV66.tick(self,dt,cmd):",
         "\tEngV66.down_tick(self,dt,cmd)   # V68 ENGDMG v2 (engdmg2_v68): going down by its engines, the repair key still works; a finished repair can give the stick back (Costa 9 Dec)\n"),
    ],
}


def sha(t: str) -> str:
    return hashlib.sha256(t.encode("utf-8")).hexdigest()


def read(p: Path):
    raw = p.read_bytes().decode("utf-8")
    return raw.replace("\r\n", "\n"), "\r\n" in raw


def write(p: Path, text: str, crlf: bool) -> None:
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_bytes((text.replace("\n", "\r\n") if crlf else text).encode("utf-8"))


def plan(src: Path):
    errs, out = [], {}
    for rel, base in REPLACED.items():
        p = src / rel
        if not p.exists():
            errs.append(f"{rel}: missing"); continue
        text, crlf = read(p)
        new, _ = read(HERE / "files" / rel)
        if sha(text) == base:
            out[rel] = (new, crlf)
        elif rel.endswith("engines.gd") and ROT_TAG in text:
            lines = [l for l in text.split("\n") if ROT_TAG in l]
            if len(lines) != 1 or new.count(ROT_OLD) != 1:
                errs.append(f"{rel}: ROTORSPOOL hook found but not exactly one line; send the file to the cloud thread"); continue
            back = text.replace(lines[0] + "\n", ROT_OLD)
            if sha(back) != base:
                errs.append(f"{rel}: not at base {base[:12]} even with the ROTORSPOOL line taken out"); continue
            out[rel] = (new.replace(ROT_OLD, lines[0] + "\n"), crlf)
            print(f"{rel}: ROTORSPOOL hook carried over")
        elif "V68 ENGDMG v2" in text:
            errs.append(f"{rel}: already patched")
        else:
            errs.append(f"{rel}: sha {sha(text)[:12]} is not the base {base[:12]}; send it to the cloud thread")
    for rel, edits in ANCHORS.items():
        p = src / rel
        if not p.exists():
            errs.append(f"{rel}: missing"); continue
        text, crlf = read(p)
        if "V68 ENGDMG v2" in text:
            errs.append(f"{rel}: already hooked"); continue
        for anchor, ins in edits:
            n = text.count(anchor)
            if n != 1:
                errs.append(f"{rel}: anchor found {n} times (want 1): {anchor!r}"); continue
            text = text.replace(anchor, ins + anchor)
        out[rel] = (text, crlf)
    for rel in NEW:
        if (src / rel).exists():
            errs.append(f"{rel}: already exists")
        out[rel] = (read(HERE / "files" / rel)[0], False)
    return errs, out


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__); return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    if mode == "--revert":
        for rel in list(REPLACED) + list(ANCHORS):
            b = src / (rel + MARK)
            if b.exists():
                shutil.move(str(b), str(src / rel)); print("restored", rel)
        for rel in NEW:
            if (src / rel).exists():
                (src / rel).unlink(); print("removed", rel)
        return 0
    errs, out = plan(src)
    if errs:
        for e in errs:
            print("ENGDMG2 PATCH FAIL:", e)
        return 1
    print(f"ENGDMG2 PATCH: all bases and anchors OK ({len(out)} files)")
    if mode == "--check":
        return 0
    for rel, (text, crlf) in out.items():
        p = src / rel
        if p.exists():
            shutil.copy2(p, src / (rel + MARK))
        write(p, text, crlf)
        print("wrote", rel)
    return 0


if __name__ == "__main__":
    sys.exit(main())
