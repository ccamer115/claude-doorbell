import os,re,sys,hashlib,collections
game=sys.argv[1]; W=int(sys.argv[2]) if len(sys.argv)>2 else 15
files=[]
for root,_,ns in os.walk(os.path.join(game,'fps','v70')):
    for n in ns:
        if n.endswith('.gd'): files.append(os.path.join(root,n))
norm={}
for f in files:
    out=[]
    for i,l in enumerate(open(f,encoding='utf-8',errors='replace')):
        s=l.split('#')[0].strip() if not l.strip().startswith('##') else ''
        s=re.sub(r'"[^"]*"','"S"',s)
        if s and s not in ('return','pass','else:','continue','break'):
            out.append((i+1,s))
    norm[os.path.relpath(f,game)]=out
idx=collections.defaultdict(list)
for f,ls in norm.items():
    for k in range(len(ls)-W+1):
        h=hashlib.md5('\n'.join(x[1] for x in ls[k:k+W]).encode()).hexdigest()
        idx[h].append((f,k))
pairs=collections.defaultdict(set)
for h,locs in idx.items():
    if len(locs)>1:
        for a in locs:
            for b in locs:
                if a<b: pairs[(a[0],b[0])].add((a[1],b[1]))
for (fa,fb),ks in sorted(pairs.items()):
    ks=sorted(ks); blocks=[]; 
    for ka,kb in ks:
        if blocks and ka==blocks[-1][1]+1 and kb==blocks[-1][3]+1: blocks[-1][1]=ka; blocks[-1][3]=kb
        else: blocks.append([ka,ka,kb,kb])
    for a0,a1,b0,b1 in blocks:
        la=norm[fa]; lb=norm[fb]; n=a1-a0+W
        print("%d\t%s:%d-%d\t%s:%d-%d\t%s"%(n,fa,la[a0][0],la[a1+W-1][0],fb,lb[b0][0],lb[b1+W-1][0],la[a0][1][:60]))
