"""bigfiles.py: sha list for big files that travel by OneDrive, so the receiver knows the copy is whole.
  python -I bigfiles.py write <folder or file> <big/NAME.sha.json>
  python -I bigfiles.py verify <big/NAME.sha.json> <folder or file on this machine>
verify exits 0 only when every file is present with the right size and sha256."""
import hashlib, json, os, sys


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 22), b""):
            h.update(b)
    return h.hexdigest()


def listing(root):
    if os.path.isfile(root):
        return {os.path.basename(root): root}
    out = {}
    for d, _, names in os.walk(root):
        for n in names:
            full = os.path.join(d, n)
            out[os.path.relpath(full, root).replace(os.sep, "/")] = full
    return out


def main():
    if len(sys.argv) != 4 or sys.argv[1] not in ("write", "verify"):
        print(__doc__)
        return 2
    if sys.argv[1] == "write":
        files = listing(sys.argv[2])
        data = {"name": os.path.basename(os.path.normpath(sys.argv[2])),
                "files": {rel: {"bytes": os.path.getsize(p), "sha256": sha(p)} for rel, p in sorted(files.items())}}
        os.makedirs(os.path.dirname(os.path.abspath(sys.argv[3])), exist_ok=True)
        json.dump(data, open(sys.argv[3], "w", encoding="utf-8"), indent=1)
        print("wrote %d file(s), %.1f MB" % (len(files), sum(v["bytes"] for v in data["files"].values()) / 1e6))
        return 0
    data = json.load(open(sys.argv[2], encoding="utf-8"))
    files = listing(sys.argv[3])
    bad = []
    for rel, want in data["files"].items():
        p = files.get(rel) or (files.get(os.path.basename(rel)) if len(data["files"]) == 1 else None)
        if not p:
            bad.append("missing: " + rel)
        elif os.path.getsize(p) != want["bytes"]:
            bad.append("still copying (size %d of %d): %s" % (os.path.getsize(p), want["bytes"], rel))
        elif sha(p) != want["sha256"]:
            bad.append("sha differs: " + rel)
    print("\n".join(bad) if bad else "WHOLE: %d file(s) match" % len(data["files"]))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
