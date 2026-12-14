import re,sys,collections,os
def arm(tag):
    d=f'/home/user/w/soak/{tag}'; out={}
    H=open(f'{d}/host.txt',errors='replace').read().splitlines()
    leak=[]
    for l in H:
        if l.startswith('PSH LEAK'):
            t=re.search(r' t (\d+)',l); m=re.search(r'mem_mb (\d+)',l); n=re.search(r' nodes (\d+)',l); o=re.search(r' objs (\d+)',l)
            s=re.search(r' seats (\d+)',l); sg=re.search(r'seats_gone (\d+)',l); b=re.search(r' book (\d+)',l); bg=re.search(r'book_gone (\d+)',l)
            leak.append((int(t.group(1)),int(m.group(1)),int(n.group(1)),int(o.group(1)),s.group(1),sg.group(1),b.group(1),bg.group(1)))
    deep=[l for l in H if l.startswith('PSH DEEP')]
    orph=[re.search(r'orphans (\d+)',l).group(1) for l in deep]
    fr=[(re.search(r'PSH t (\d+)',l).group(1),re.search(r'win_mean ([\d.]+)',l),re.search(r'proc_mean ([\d.]+)',l)) for l in H if l.startswith('PSH t ') and 'win_mean' in l]
    errs=collections.Counter()
    for f in ['host','A','B']:
        p=f'{d}/{f}.txt'
        if not os.path.exists(p): continue
        for l in open(p,errors='replace'):
            if l.startswith('SCRIPT ERROR') or l.startswith('ERROR'):
                errs[(f,re.sub(r'\d+','#',l.strip())[:150])]+=1
    ck=[l for l in H if l.startswith('PSH CK')]
    summ=[l for f in ['host','A','B'] if os.path.exists(f'{d}/{f}.txt') for l in open(f'{d}/{f}.txt',errors='replace') if ' SUM ' in l]
    return leak,orph,fr,errs,ck,summ,deep
for tag in sys.argv[1:]:
    leak,orph,fr,errs,ck,summ,deep=arm(tag)
    print(f'## {tag}')
    if leak:
        print('mem first/last/max', leak[0][:2], leak[-1][:2], max(x[1] for x in leak), 'nodes', leak[0][2], leak[-1][2], 'objs', leak[0][3], leak[-1][3])
        print('seats/seats_gone/book/book_gone last', leak[-1][4:])
        for x in leak[::15]: print('  t',x[0],'mem',x[1],'nodes',x[2])
    print('orphans', orph)
    w=[float(x[1].group(1)) for x in fr if x[1]]; p=[float(x[2].group(1)) for x in fr if x[2]]
    if w:
        n=len(w); q=n//3
        print('frame win_mean first third %.1f mid %.1f last third %.1f ms ; proc %.1f/%.1f/%.1f'%(sum(w[:q])/max(1,q),sum(w[q:2*q])/max(1,q),sum(w[2*q:])/max(1,n-2*q),sum(p[:q])/max(1,q),sum(p[q:2*q])/max(1,q),sum(p[2*q:])/max(1,n-2*q)))
    print('error groups', len(errs), 'lines', sum(errs.values()))
    for (f,k),c in errs.most_common(12): print(f'  {f} {c}x {k}')
    print('CK last', ck[-1][:300] if ck else None)
    for s in summ: print('SUM', s.strip()[:400])
    if deep: print('DEEP last', deep[-1][:900])
