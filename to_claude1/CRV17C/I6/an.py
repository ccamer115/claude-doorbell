import os,re,glob,collections,json,sys
L=os.path.expanduser("~/i6/logs")
runs=collections.defaultdict(dict)
for f in glob.glob(L+"/*.log"):
    b=os.path.basename(f); g,k=b[:-6],int(b[-5])
    out=open(f,errors="replace").read()
    lines=[l.strip() for l in out.splitlines() if re.search(r"\b(PASS|FAIL|RESULT|VERDICT)\b",l) and "LoadLedger" not in l]
    runs[g][k]=lines
rows=[]
for g in sorted(runs):
    r=runs[g]
    strip=lambda ls:"\n".join(re.sub(r"-?\d+(\.\d+)?","#",l) for l in ls)
    verd=lambda ls:"FAIL" if any(re.search(r"\bFAIL\b",l) for l in ls) else ("PASS" if any(re.search(r"\bPASS\b",l) for l in ls) else "NONE")
    vs=[verd(r.get(k,[])) for k in range(3)]
    shapes=set(strip(r.get(k,[])) for k in range(3))
    nums=set("\n".join(r.get(k,[])) for k in range(3))
    rows.append((g,vs,len(shapes)>1,len(nums)>1,len(r)))
for g,vs,sh,nu,n in rows: print(f"{g:55s} {' '.join(vs)} shape_diff={sh} num_diff={nu} n={n}")
