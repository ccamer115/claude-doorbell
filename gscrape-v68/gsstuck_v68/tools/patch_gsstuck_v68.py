#!/usr/bin/env python3
"""V68 GSSTUCK (gsstuck_v68, OFF) delta on top of gscrape_v68 v1. Fiction: a video game.
  python -I tools/patch_gsstuck_v68.py <source_dir> --check | (apply) | --revert
Replaces 3 gscrape v1 files (must be at their v1 sha, LF-normalised) and adds one condition to the V58 stuck rule in controller.gd. CRLF/LF kept."""
import hashlib, shutil, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent.parent
MARK = ".gsstuck_v68.bak"
REPLACED = {
    "fps/v68/gscrape/gscrape.gd": "de7570a257b70a1931436866f51d7f83b283479b86619b5c0bdd196579ccf544",
    "data/v68/gscrape.json": "59230ab2b76d3882015f1ab20cd314c8da66c047c9dd039d2a586c9b82992ac9",
    "tests/v68gscrape/gscrape.gd": "b1007c98ce722eef504bc945ac5f19950fb91be4506c4e076ab57bca3d6fe8b1",
}
CTRL = "fps/actors/dropship/controller.gd"
OLD = '\tif occupied and flight_state=="flight" and crash_state=="" and (rotation_blocked or (wanted>2.0 and real_speed<0.5)):'
NEW = ('\tif occupied and flight_state=="flight" and crash_state=="" and (rotation_blocked or (wanted>2.0 and real_speed<0.5)) and not GScrapeV68.holds_slide(self):'
       '   # V68 GSSTUCK (gsstuck_v68): a kiss / scrape sliding on is not stuck (Costa 4 Dec bands; off: the V58 rule as it was)')
def sha(t): return hashlib.sha256(t.encode()).hexdigest()
def read(p):
    t = p.read_bytes().decode("utf-8"); crlf = "\r\n" in t
    return t.replace("\r\n", "\n"), crlf
def write(p, t, crlf): p.write_bytes((t.replace("\n", "\r\n") if crlf else t).encode("utf-8"))
def plan(src):
    errs, out = [], {}
    for rel, base in REPLACED.items():
        p = src / rel
        if not p.exists(): errs.append(f"{rel}: missing (apply gscrape_v68 v1 first)"); continue
        t, crlf = read(p)
        if "GSSTUCK" in t: errs.append(f"{rel}: already patched"); continue
        if sha(t) != base: errs.append(f"{rel}: sha {sha(t)[:12]} is not gscrape v1 {base[:12]}; send it to the cloud thread"); continue
        out[rel] = (read(HERE / "files" / rel)[0], crlf)
    p = src / CTRL
    t, crlf = read(p)
    if "GSSTUCK" in t: errs.append(f"{CTRL}: already patched")
    elif "GScrapeV68" not in t: errs.append(f"{CTRL}: no gscrape_v68 hooks (apply gscrape v1 first)")
    elif t.count(OLD) != 1: errs.append(f"{CTRL}: stuck-rule line found {t.count(OLD)} times (want 1)")
    else: out[CTRL] = (t.replace(OLD, NEW), crlf)
    return errs, out
def main():
    a = sys.argv[1:]
    if not a: print(__doc__); return 2
    src = Path(a[0]).resolve()
    if "--revert" in a:
        for rel in list(REPLACED) + [CTRL]:
            b = src / (rel + MARK)
            if b.exists(): shutil.copy2(b, src / rel); b.unlink(); print("restored", rel)
        return 0
    errs, out = plan(src)
    for e in errs: print("ERR", e)
    if errs: return 1
    if "--check" in a:
        for rel in out: print("OK", rel)
        return 0
    for rel, (t, crlf) in out.items():
        shutil.copy2(src / rel, src / (rel + MARK)); write(src / rel, t, crlf); print("patched", rel)
    return 0
if __name__ == "__main__": sys.exit(main())
