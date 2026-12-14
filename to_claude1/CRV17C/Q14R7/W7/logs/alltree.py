import sys, os, json, glob, collections
sys.path.insert(0, sys.argv[1] + "/tools/v70/warnscan")
import warnscan as W
game = sys.argv[1]; out = sys.argv[2]
fs = sorted(os.path.relpath(f, game) for f in glob.glob(game + "/**/*.gd", recursive=True) if "/.godot/" not in f and "/addons/" not in f)
ws, real = W.scan("godot", game, fs, 4)
json.dump({"files": len(fs), "warnings": ws, "real": real}, open(out, "w"), indent=1)
v70 = [w for w in ws if W.is_v70(w["file"])]
print("ALLTREE files %d warnings %d (in %d files; v70 %d) real parse errors %d" % (len(fs), len(ws), len({w['file'] for w in ws}), len(v70), len(real)))
for k, c in collections.Counter(w["kind"] for w in ws).most_common(): print("  ", k, c)
for r in real[:40]: print("REAL", r)
