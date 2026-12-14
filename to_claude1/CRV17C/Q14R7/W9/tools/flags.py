import json,glob,os,sys
def flags(root):
    out={}
    for f in glob.glob(root+"/data/**/*.json",recursive=True):
        try: d=json.load(open(f))
        except Exception: continue
        if isinstance(d,dict) and isinstance(d.get("flags"),dict):
            for k,v in d["flags"].items():
                if isinstance(v,bool): out[k]=(v,os.path.relpath(f,root))
    return out
a=flags(sys.argv[1]); b=flags(sys.argv[2])
newon=[(k,b[k][1],"new" if k not in a else "OFF->ON") for k in sorted(b) if b[k][0] and (k not in a or not a[k][0])]
print("flags before %d (ON %d), after %d (ON %d); turned ON or added ON: %d"%(len(a),sum(v for v,_ in a.values()),len(b),sum(v for v,_ in b.values()),len(newon)))
for r in newon: print("\t".join(r))
