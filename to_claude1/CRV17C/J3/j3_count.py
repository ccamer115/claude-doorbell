import re,sys,collections
def count(p):
    L=open(p,errors="replace").read().splitlines()
    c=collections.Counter()
    for i,l in enumerate(L):
        k=None
        if l.startswith("SCRIPT ERROR:"): k="SCRIPT ERROR"
        elif l.startswith("ERROR:"): k="ERROR"
        elif l.startswith("WARNING:"): k="WARNING"
        if not k: continue
        src="?"
        for j in range(i+1,min(i+4,len(L))):
            m=re.search(r"(res://[^:)]+)",L[j])
            if m: src=m.group(1); break
            m=re.search(r"at: \S+ \(([^:)]+)",L[j])
            if m: src=m.group(1); break
        msg=re.sub(r"\d+","N",re.sub(r"/root/[a-z0-9]+/","ROOT/",l.split(":",1)[1].strip()))[:110]
        if k=="ERROR" and re.search(r"Failed loading resource|Unable to open file|Can't open file at path|Can't open dynamic library|GDExtension|Error loading extension|No GDExtension|ext_resource|Parse Error",l): k="ERROR(art/env)"
        c[(k,src,msg)]+=1
    return c
a=count(sys.argv[1]); b=count(sys.argv[2])
keys=set(a)|set(b)
rows=[]
for k in keys:
    if a[k]!=b[k]: rows.append((b[k]-a[k],k,a[k],b[k]))
rows.sort(key=lambda r:-abs(r[0]))
print("J3 base total %d, stack total %d (lines by kind: base %s | stack %s)"%(sum(a.values()),sum(b.values()),dict(collections.Counter(k[0] for k in a.elements())),dict(collections.Counter(k[0] for k in b.elements()))))
new=[r for r in rows if r[2]==0]
print("J3 NEW in stack (absent in base): %d kinds"%len(new))
for d,k,x,y in new: print("  NEW %6d  %-12s %s | %s"%(y,k[0],k[1],k[2]))
gone=[r for r in rows if r[3]==0]
print("J3 GONE in stack: %d kinds"%len(gone))
for d,k,x,y in gone: print("  GONE %6d  %-12s %s | %s"%(x,k[0],k[1],k[2]))
ch=[r for r in rows if r[2] and r[3]]
print("J3 count changed (both have it): %d kinds"%len(ch))
for d,k,x,y in ch[:30]: print("  %+6d (%d->%d) %-12s %s | %s"%(d,x,y,k[0],k[1],k[2]))
