import os,re,sys,hashlib,collections
game=sys.argv[1]; MIN=int(sys.argv[2]) if len(sys.argv)>2 else 6
FN=re.compile(r'^(static\s+)?func\s+([A-Za-z0-9_]+)')
groups=collections.defaultdict(list)
for root,_,ns in os.walk(os.path.join(game,'fps','v70')):
    for n in ns:
        if not n.endswith('.gd'): continue
        p=os.path.join(root,n); rel=os.path.relpath(p,game)
        L=open(p,encoding='utf-8',errors='replace').read().split('\n')
        i=0
        while i<len(L):
            m=FN.match(L[i])
            if not m: i+=1; continue
            j=i+1; body=[]
            while j<len(L) and (L[j].startswith('\t') or L[j].strip()=='' or L[j].startswith(' ')):
                s=L[j].split('#')[0].strip() if not L[j].strip().startswith('#') else ''
                s=re.sub(r'"[^"]*"','"S"',s)
                if s: body.append(s)
                j+=1
            if len(body)>=MIN:
                sig=re.sub(r'"[^"]*"','"S"',L[i].strip())
                h=hashlib.md5(('\n'.join(body)).encode()).hexdigest()
                groups[h].append((rel,i+1,m.group(2),len(body),j-i))
            i=j
out=[]
for h,g in groups.items():
    if len(set(x[0] for x in g))>1:
        out.append((g[0][3]*len(g),g))
for tot,g in sorted(out,reverse=True):
    print("%d lines x %d: %s"%(g[0][3],len(g),g[0][2]), "|", ", ".join("%s:%d"%(x[0].replace('fps/v70/',''),x[1]) for x in g))
