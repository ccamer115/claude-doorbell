"""pckstale.py: find and drop files that were DELETED in git but are still inside a patched Godot .pck (CRV17C G3; CRV-02 review: the cut
binary-patches the 4.12 GB base pck, so a file deleted since the base was exported stays in every later build: 12 such paths at G16).
Fiction: a video game. Tooling only; the game is not touched.

  python -I pckstale.py list  <pck>                                   every path in the pack (format 2, 3 or 4)
  python -I pckstale.py check <pck> (--deleted FILE | --git REPO --since COMMIT [--until REF])
                                                                      exit 1 and list them when a deleted path is still in the pack
  python -I pckstale.py drop  <pck> (--deleted FILE | --git ...) [--out OUT]
                                                                      rewrite the pack's DIRECTORY without them (format 3/4: the
                                                                      directory is at the end, so this is in place and fast; the bytes
                                                                      stay as dead space). --out copies first. Format 2: refused.
A deleted source path also takes its export companions: x.gd -> x.gdc, x.gd.remap; x.tscn -> x.tscn.remap (+ the .scn it names);
x.png -> x.png.import; any path -> path.uid. Paths under .godot/ other than those named by a dropped .remap / .import are never touched.
"""
import hashlib, os, shutil, struct, subprocess, sys

MAGIC = b"GDPC"


def read_pck(path):
    with open(path, "rb") as f:
        head = f.read(40)
        if head[:4] != MAGIC:
            raise SystemExit("not a Godot pck (no GDPC at the start): %s" % path)
        ver, = struct.unpack_from("<I", head, 4)
        flags, = struct.unpack_from("<I", head, 20)
        if ver >= 3:
            file_base, dir_off = struct.unpack_from("<QQ", head, 24)
        else:
            file_base, = struct.unpack_from("<Q", head, 24)
            dir_off = 32 + 16 * 4
        if flags & 1:
            raise SystemExit("encrypted pck directory: not supported")
        f.seek(dir_off)
        n, = struct.unpack("<I", f.read(4))
        ents = []
        for _ in range(n):
            sl, = struct.unpack("<I", f.read(4))
            raw = f.read(sl)
            rest = f.read(8 + 8 + 16 + 4)
            p = raw.rstrip(b"\0").decode("utf-8")
            ents.append({"path": p, "raw": raw, "rest": rest})
        return {"ver": ver, "flags": flags, "dir_off": dir_off, "ents": ents, "size": os.path.getsize(path)}


def norm(p):
    p = p.replace("\\", "/")
    return p[6:] if p.startswith("res://") else p


def companions(paths, pck_paths):
    """deleted source paths -> every pck path to drop"""
    have = {norm(p): p for p in pck_paths}
    drop = set()
    for d in paths:
        d = norm(d)
        for c in (d, d + ".remap", d + ".import", d + ".uid", d[:-3] + ".gdc" if d.endswith(".gd") else None):
            if c and c in have:
                drop.add(have[c])
    return drop


def deleted_list(args):
    if "--deleted" in args:
        fn = args[args.index("--deleted") + 1]
        return [l.strip() for l in open(fn, encoding="utf-8") if l.strip() and not l.startswith("#")]
    if "--git" in args:
        repo = args[args.index("--git") + 1]
        since = args[args.index("--since") + 1]
        until = args[args.index("--until") + 1] if "--until" in args else "HEAD"
        out = subprocess.run(["git", "-C", repo, "diff", "--name-only", "--diff-filter=D", since, until], capture_output=True, text=True)
        if out.returncode != 0:
            raise SystemExit("git diff failed: " + out.stderr.strip())
        return [l.strip() for l in out.stdout.splitlines() if l.strip()]
    raise SystemExit("give --deleted FILE or --git REPO --since COMMIT")


def stale(pck, dels):
    info = read_pck(pck)
    return info, sorted(companions(dels, [e["path"] for e in info["ents"]]))


def drop(pck, dels, out=None):
    if out and out != pck:
        shutil.copyfile(pck, out)
        pck = out
    info, gone = stale(pck, dels)
    if not gone:
        return info, []
    if info["ver"] < 3:
        raise SystemExit("format %d pck: its directory is not at the end; re-export instead of dropping" % info["ver"])
    if info["dir_off"] + 4 > info["size"]:
        raise SystemExit("directory offset past the end of the pck")
    keep = [e for e in info["ents"] if e["path"] not in set(gone)]
    with open(pck, "r+b") as f:
        f.seek(info["dir_off"])
        f.write(struct.pack("<I", len(keep)))
        for e in keep:
            f.write(struct.pack("<I", len(e["raw"])))
            f.write(e["raw"])
            f.write(e["rest"])
        f.truncate()
    return info, gone


def write_pck(path, files):
    """a small format-4 pck like Godot 4.7's PCKPacker writes (tests only): {res path: bytes}"""
    data = b""
    ents = []
    for p, body in files.items():
        while len(data) % 32:
            data += b"\0"
        ents.append((norm(p), len(data), len(body), hashlib.md5(body).digest()))
        data += body
    file_base = 128
    dir_off = file_base + len(data)
    while dir_off % 32:
        data += b"\0"
        dir_off += 1
    with open(path, "wb") as f:
        f.write(MAGIC + struct.pack("<5I", 4, 4, 7, 2, 2) + struct.pack("<QQ", file_base, dir_off) + b"\0" * 64)
        f.write(b"\0" * (file_base - f.tell()))
        f.write(data)
        f.write(struct.pack("<I", len(ents)))
        for p, ofs, size, md5 in ents:
            raw = p.encode("utf-8")
            raw += b"\0" * ((4 - len(raw) % 4) % 4)
            f.write(struct.pack("<I", len(raw)) + raw + struct.pack("<QQ", ofs, size) + md5 + struct.pack("<I", 0))


def main(a):
    if len(a) < 2 or a[0] not in ("list", "check", "drop"):
        print(__doc__)
        return 2
    if a[0] == "list":
        info = read_pck(a[1])
        for e in info["ents"]:
            print(e["path"])
        print("# %d files, pck format %d" % (len(info["ents"]), info["ver"]))
        return 0
    dels = deleted_list(a)
    if a[0] == "check":
        info, gone = stale(a[1], dels)
        for g in gone:
            print("STALE", g)
        print("PCKSTALE %s: %d deleted path(s) asked, %d stale pack entr%s (pck format %d, %d files)" % (
            "RED" if gone else "GREEN", len(dels), len(gone), "y" if len(gone) == 1 else "ies", info["ver"], len(info["ents"])))
        return 1 if gone else 0
    out = a[a.index("--out") + 1] if "--out" in a else None
    info, gone = drop(a[1], dels, out)
    for g in gone:
        print("DROPPED", g)
    print("PCKSTALE drop: %d entr%s dropped from %s" % (len(gone), "y" if len(gone) == 1 else "ies", out or a[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
