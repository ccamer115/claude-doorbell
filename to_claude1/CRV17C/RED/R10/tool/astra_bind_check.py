#!/usr/bin/env python3
"""ASTRA BIND CHECK (RED R10, Claude2, 14 Dec 2026). Fiction: a video game.
Checks one unpacked Astra model drop against the project's bind rules before anyone binds it:
  - LOD0, LOD1, LOD2 .glb present (names *_LOD1.glb / *_LOD2.glb, LOD0 = the base .glb), triangles fall LOD0 > LOD1 > LOD2
  - one *_COLLISION.glb with 1-20 mesh hulls (5-20 for vehicles/craft; 1 box is fine for small props: --prop)
  - a manifest (CURRENT.json or MANIFEST.json) whose sha256 per file matches the files
  - PROVENANCE (file or folder) that states the design is original ("original" word) and names no copied source
  - every .glb under 50 MB; no .blend/.fbx left in the drop
Usage: python3 -I astra_bind_check.py <drop folder> [--prop]   -> prints BINDCHECK: PASS|FAIL and one line per rule.
"""
import hashlib, json, os, struct, sys

def glb_json(path):
    with open(path, "rb") as f:
        head = f.read(12)
        if len(head) < 12 or head[:4] != b"glTF":
            return None
        ln, typ = struct.unpack("<I4s", f.read(8))
        if typ != b"JSON":
            return None
        return json.loads(f.read(ln).decode("utf-8"))

def tris(js):
    n = 0
    for m in js.get("meshes", []):
        for p in m.get("primitives", []):
            if p.get("mode", 4) != 4:
                continue
            if "indices" in p:
                n += js["accessors"][p["indices"]]["count"] // 3
            else:
                n += js["accessors"][p["attributes"]["POSITION"]]["count"] // 3
    return n

def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    prop = "--prop" in sys.argv
    if not args:
        print(__doc__); return 2
    root = args[0]
    files = []
    for d, _, fs in os.walk(root):
        for f in fs:
            files.append(os.path.relpath(os.path.join(d, f), root).replace(os.sep, "/"))
    res = []
    glbs = [f for f in files if f.lower().endswith(".glb")]
    col = [f for f in glbs if "_collision" in f.lower()]
    l1 = [f for f in glbs if f.lower().endswith("_lod1.glb")]
    l2 = [f for f in glbs if f.lower().endswith("_lod2.glb")]
    l0 = [f for f in glbs if f not in col + l1 + l2]
    ok_lod = len(l0) >= 1 and len(l1) >= 1 and len(l2) >= 1
    t = []
    if ok_lod:
        t = [tris(glb_json(os.path.join(root, x)) or {}) for x in (l0[0], l1[0], l2[0])]
        ok_lod = t[0] > t[1] > t[2] > 0
    res.append(("LOD0-2 present, triangles falling", ok_lod, "LOD0 %s LOD1 %s LOD2 %s tris %s" % (l0[:1], l1[:1], l2[:1], t)))
    hulls = -1
    if len(col) == 1:
        js = glb_json(os.path.join(root, col[0])) or {}
        hulls = len(js.get("meshes", []))
    lo = 1 if prop else 5
    res.append(("collision hulls %d-20 (one *_COLLISION.glb)" % lo, lo <= hulls <= 20, "%d file(s), %d hulls" % (len(col), hulls)))
    man = [f for f in files if os.path.basename(f) in ("CURRENT.json", "MANIFEST.json")]
    bad = []
    if man:
        m = json.load(open(os.path.join(root, man[0]), encoding="utf-8"))
        listed = m.get("files", {})
        for rel, v in listed.items():
            p = os.path.join(root, rel)
            want = v.get("sha256") if isinstance(v, dict) else v
            if not os.path.isfile(p) or hashlib.sha256(open(p, "rb").read()).hexdigest() != want:
                bad.append(rel)
        missing = [g for g in glbs if g not in listed]
        bad += ["unlisted:" + g for g in missing]
    res.append(("manifest sha256 matches every file, every .glb listed", bool(man) and not bad, "%s; bad %s" % (man[:1], bad[:5])))
    prov = [f for f in files if "provenance" in f.lower()]
    txt = ""
    for p in prov:
        try:
            txt += open(os.path.join(root, p), encoding="utf-8", errors="ignore").read().lower()
        except OSError:
            pass
    copied = any(w in txt for w in ("ripped", "extracted from", "copied from", "recreation of"))
    res.append(("PROVENANCE says original, names no copied source", bool(prov) and "original" in txt and not copied, "%d file(s)" % len(prov)))
    big = [g for g in glbs if os.path.getsize(os.path.join(root, g)) > 50 * 1024 * 1024]
    src = [f for f in files if f.lower().endswith((".blend", ".blend1", ".fbx", ".max"))]
    res.append(("no .glb over 50 MB, no source scenes left", not big and not src, "big %s src %s" % (big, src)))
    ok = all(r[1] for r in res)
    for name, good, info in res:
        print("  %s  %s  (%s)" % ("OK  " if good else "FAIL", name, info))
    print("BINDCHECK: %s (%s)" % ("PASS" if ok else "FAIL", root))
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
