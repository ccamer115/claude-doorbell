import json,sys
a=json.load(open(sys.argv[1])); b=json.load(open(sys.argv[2]))
out=[]
def walk(x,y,p=""):
    if isinstance(x,dict) and isinstance(y,dict):
        for k in sorted(set(x)|set(y)):
            if k=="_mutate": continue
            walk(x.get(k,"<absent>"),y.get(k,"<absent>"),p+"."+k)
    elif isinstance(x,list) and isinstance(y,list) and len(x)==len(y):
        for i,(u,v) in enumerate(zip(x,y)): walk(u,v,p+f"[{i}]")
    elif x!=y: out.append(f"{p} {json.dumps(x)[:120]} -> {json.dumps(y)[:120]}")
walk(a,b); print(len(out),"diffs"); print("\n".join(out))
