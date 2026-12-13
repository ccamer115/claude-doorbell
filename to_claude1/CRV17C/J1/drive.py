"""J1 driver: import the tree's run_golden.py and dump each named golden with an env file applied. Usage: python3 drive.py <tree> <tag> <envfile|-> <outdir> test..."""
import importlib.util, json, os, sys, shutil
tree, tag, envf, outd = sys.argv[1:5]
tests = sys.argv[5:]
if envf != "-":
    for l in open(envf).read().split():
        k, v = l.split("=", 1); os.environ[k] = v
os.environ["GOLDEN_DIRECT"] = "1"
spec = importlib.util.spec_from_file_location("rg", os.path.join(tree, "tests/golden/run_golden.py"))
rg = importlib.util.module_from_spec(spec); spec.loader.exec_module(rg)
os.makedirs(outd, exist_ok=True)
if envf != "-":   # run_golden._env strips REACH_*: pass the OFF lines through each test's own env dict
    offs = dict(l.split("=", 1) for l in open(envf).read().split())
    for k in rg.TESTS:
        rg.TESTS[k]["env"] = dict(rg.TESTS[k]["env"], **offs)
for t in tests:
    st, d, note = rg.run_dump(t, tag)
    print("J1DUMP %s %s %s %s" % (tag, t, st, note), flush=True)
    if d is not None:
        json.dump(d, open(os.path.join(outd, "%s_%s.json" % (t, tag)), "w"), sort_keys=True, indent=0)
