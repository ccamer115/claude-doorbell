"""AA1 grid diff: compare baked nav folders (nav_<class>.bin from tools/desert/bake_nav.py) inside the ring box. Fiction: a video game.
Usage: python3 -I nav_diff.py <navdir> [<base navdir>] -> prints JSON (per class: open cells in the ring disc r <= 2,200 m, cells closed / opened vs base,
main-component share of the ring's open cells, the ring crop's open-mask sha256, nodes/edges)."""
import hashlib, json, struct, sys
import numpy as np
R = 2200.0
def read(d, name):
    b = open(f"{d}/nav_{name}.bin", "rb").read()
    hl = struct.unpack("<I", b[8:12])[0]; hdr = json.loads(b[12:12 + hl]); n = hdr["n"]; o = 12 + hl
    lab = np.frombuffer(b, "<u2", n * n, o).reshape(n, n)
    return hdr, lab
def crop(hdr, lab):
    n, cell, half = hdr["n"], hdr["cell"], hdr["half"]
    i0 = int((half - R) / cell); i1 = int((half + R) / cell) + 1
    sub = lab[i0:i1, i0:i1]
    c = -half + (np.arange(i0, i1) + 0.5) * cell
    X, Z = np.meshgrid(c, c); disc = np.hypot(X, Z) <= R
    return sub, disc
out = {}
nd = sys.argv[1]; bd = sys.argv[2] if len(sys.argv) > 2 else None
for name in ("soldier", "ghost", "wraith", "locust", "scarab"):
    hdr, lab = read(nd, name); sub, disc = crop(hdr, lab)
    op = (sub != 0) & (sub != 65535) & disc
    main = (sub == 1) & disc
    r = {"cell_m": hdr["cell"], "nodes": hdr["nodes"], "edges": hdr["edges"], "ring_open_cells": int(op.sum()),
         "ring_main_share": round(float(main.sum()) / max(int(op.sum()), 1), 4),
         "ring_open_sha256": hashlib.sha256(np.packbits(op).tobytes()).hexdigest()[:16]}
    if bd:
        bh, bl = read(bd, name); bs, _ = crop(bh, bl)
        bo = (bs != 0) & (bs != 65535) & disc
        r["closed_vs_base"] = int((bo & ~op).sum()); r["opened_vs_base"] = int((~bo & op).sum())
        r["closed_vs_base_m2"] = int(r["closed_vs_base"] * hdr["cell"] ** 2); r["opened_vs_base_m2"] = int(r["opened_vs_base"] * hdr["cell"] ** 2)
    out[name] = r
print(json.dumps(out, indent=1))
