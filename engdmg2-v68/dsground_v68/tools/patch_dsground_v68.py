#!/usr/bin/env python3
"""V68 DSGROUND (dsground_v68, OFF) delta on top of ENGDMG v2 v1.6. Fiction: a video game.
  python -I tools/patch_dsground_v68.py <source_dir> --check | (apply) | --revert
Replaces 3 v1.6 files (must be at their v1.6 sha) and swaps the one ds_grounded line in fps/v66/crash/deadstick.gd. CRLF/LF kept."""
import hashlib, re, shutil, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent.parent
MARK = ".dsground_v68.bak"
REPLACED = {
    "fps/v68/engdmg2/engdmg2.gd": "7ec03ad7f2fae201778dad8fa21c4338aeb0a86360e1ade3683be7e7c6b24276",
    "data/v68/engdmg2.json": "bc42e0bc3374f3a8091c6ac02753ce2e2f5a6082fceb7419cba53c590752f294",
    "tests/v66/enginedmg/test_enginedmg.gd": "051a65271f6339151400ff10295b4963f73a1c81e0248464191afe65ecf0bdf2",
}
DS = "fps/v66/crash/deadstick.gd"
DS_RE = re.compile(r"^(\t+)s\.ds_grounded = (.+?)(\s+#.*)?$", re.M)
DS_NEW = ('{ind}s.ds_grounded = load("res://fps/v68/engdmg2/engdmg2.gd").grounded_at_disable(c) if ResourceLoader.exists("res://fps/v68/engdmg2/engdmg2.gd") else ({old})'
          '   # V68 DSGROUND (dsground_v68): a HOVER craft keeps flight_state "parked" in the air; ON asks the ground')
def sha(t): return hashlib.sha256(t.encode()).hexdigest()
def read(p):
    t = p.read_bytes().decode("utf-8"); crlf = "\r\n" in t
    return t.replace("\r\n", "\n"), crlf
def write(p, t, crlf):
    p.write_bytes((t.replace("\n", "\r\n") if crlf else t).encode("utf-8"))
def plan(src):
    errs, out = [], {}
    for rel, base in REPLACED.items():
        p = src / rel
        if not p.exists(): errs.append(f"{rel}: missing (apply ENGDMG v2 v1.6 first)"); continue
        t, crlf = read(p)
        if "V68 DSGROUND" in t: errs.append(f"{rel}: already patched"); continue
        if sha(t) != base: errs.append(f"{rel}: sha {sha(t)[:12]} is not v1.6 {base[:12]}; send it to the cloud thread"); continue
        out[rel] = (read(HERE / "files" / rel)[0], crlf)
    p = src / DS
    if not p.exists(): errs.append(f"{DS}: missing")
    else:
        t, crlf = read(p)
        ms = DS_RE.findall(t)
        if "V68 DSGROUND" in t: errs.append(f"{DS}: already patched")
        elif len(ms) != 1: errs.append(f"{DS}: ds_grounded line found {len(ms)} times (want 1)")
        else:
            out[DS] = (DS_RE.sub(lambda m: DS_NEW.format(ind=m.group(1), old=m.group(2).strip()), t), crlf)
    return errs, out
def main():
    a = sys.argv[1:]
    if not a: print(__doc__); return 2
    src = Path(a[0]).resolve()
    if "--revert" in a:
        for rel in list(REPLACED) + [DS]:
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
