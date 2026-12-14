import re,glob,sys,os
rows=[]
for p in sorted(glob.glob("tests/**/*",recursive=True)):
    if os.path.isdir(p) or "/v70testskip/" in p or not p.endswith((".gd",".sh",".py")): continue
    L=open(p,encoding='utf-8',errors='replace').read().split("\n")
    txt="\n".join(L)
    counted = bool(re.search(r'print\w*\(.*(SKIPS %d|SKIPPED %d|%d SKIP|skips?:? %d)', txt, re.I))
    for k,l in enumerate(L):
        s=l.strip()
        if s.startswith("#") or s.startswith("##"): continue
        if not re.search(r'\b(print\w*|echo|_tape\.dump)\b', l) or not re.search(r'\bSKIP\b', l) or "SKIPS %d" in l: continue
        nxt=" ".join(L[k:k+2])
        whole = bool(re.search(r'\bquit\(|\bexit\b', nxt))
        m=re.search(r'SKIP\W{0,3}(.*)',l)
        reason=re.sub(r'\s+',' ',m.group(1))[:110].replace("|","/") if m else ""
        rows.append((p,k+1,"whole run" if whole else "per row","yes" if (whole or counted) else "NO",reason))
print("| file:line | kind | counted | reason (printed text after SKIP) |")
print("|---|---|---|---|")
for r in rows: print("| %s:%d | %s | %s | %s |"%r)
print("\nSKIPTABLE %d SKIP sites in %d files; uncounted per-row sites %d" % (len(rows), len(set(r[0] for r in rows)), sum(1 for r in rows if r[3]=="NO")))
