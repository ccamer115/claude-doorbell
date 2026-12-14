import csv,subprocess,re,os,sys,collections
L='/mnt/project-files/CRV17C/CRV04/D/lists/'
cands=[r for r in csv.DictReader(open(L+'FOLD_CANDIDATES_with_code_refs.tsv'),delimiter='\t')]
perf=set(r['switch'] for r in csv.DictReader(open(L+'NOT_FOLDED_why.tsv'),delimiter='\t'))
arms=[r for r in csv.DictReader(open(L+'CONTROL_ARMS.tsv'),delimiter='\t')]
armsw=set()
for a in arms:
    if a['retire candidate (switch ON + expired)']=='yes':
        for s in a['its switch'].split(','): armsw.add(s.strip())
# code index
files=[x for x in subprocess.run(['git','ls-files','-z','*.gd'],capture_output=True,text=True).stdout.split('\0') if x and os.path.exists(x)]
src={f:open(f,encoding='utf-8',errors='replace').read().splitlines() for f in files if not f.startswith('tests/')}
tests={f:open(f,encoding='utf-8',errors='replace').read() for f in files if f.startswith('tests/')}
tests.update({f:open(f,errors='replace').read() for f in subprocess.run(['git','ls-files','tests/*.sh','tests/*.py'],capture_output=True,text=True).stdout.split()})
NETSAVE=re.compile(r'fps/v67/net/|vehnet|survnet|/save|saves|physics|session')
def indent(s): return len(s)-len(s.lstrip('\t '))
def offblock(lines,i):
    # if gate is an `if` line: count lines in its else/elif-off branch at same indent
    l=lines[i]; ind=indent(l)
    if not re.match(r'\s*(if|elif)\b',l): return 0
    j=i+1
    while j<len(lines) and (lines[j].strip()=='' or indent(lines[j])>ind): j+=1
    if j<len(lines) and indent(lines[j])==ind and re.match(r'\s*else\s*:',lines[j]):
        k=j+1; n=0
        while k<len(lines) and (lines[k].strip()=='' or indent(lines[k])>ind): n+=1; k+=1
        return n
    return 0
rows=[]; excl_perf=excl_arm=0
for c in cands:
    sw=c['switch']
    if sw in perf: excl_perf+=1; continue
    if sw in armsw: excl_arm+=1; continue
    base=re.sub(r'_v\d+$','',sw)
    pat=re.compile(r'\b'+re.escape(sw)+r'\b|REACH_'+re.escape(sw.upper())+r'\b')
    hits=[(f,i) for f,ls in src.items() for i,l in enumerate(ls) if pat.search(l)]
    fset=sorted(set(f for f,_ in hits))
    gate=len(hits); off=sum(offblock(src[f],i) for f,i in hits)
    dyn=0
    if not hits:
        dyn=sum(1 for f,ls in src.items() for l in ls if re.search(r'["\']'+re.escape(base)+r'["\']',l))
    t=sorted(f for f,txt in tests.items() if sw in txt or 'REACH_'+sw.upper() in txt)
    if not hits and dyn==0: risk='LOW: data flag with no reader found (fold = delete the data line only)'
    elif not hits: risk='CHECK: read by a short name (%d lines name "%s"); confirm the reader first'%(dyn,base)
    elif any(NETSAVE.search(f) for f in fset): risk='HIGH: net / save / physics path'
    elif len(fset)>3 or off>40: risk='MED: %d files, %d off-branch lines'%(len(fset),off)
    else: risk='LOW'
    proof=(', '.join(t[:3])+(' +%d'%(len(t)-3) if len(t)>3 else '')) if t else 'golden 6/6 ON==ON (PC); no own gauge'
    rows.append([sw,c['born'],c['data file'],len(fset),gate,off,gate+off,risk,proof,' '.join(fset[:4])+(' +%d'%(len(fset)-4) if len(fset)>4 else '')])
order={'LOW':0,'CHECK':1,'MED':2,'HIGH':3}
rows.sort(key=lambda r:(order[r[7].split(':')[0]],r[6]))
os.makedirs(sys.argv[1],exist_ok=True)
with open(sys.argv[1]+'/FOLD_TABLE_3b73c817.tsv','w') as f:
    w=csv.writer(f,delimiter='\t'); w.writerow(['switch','born','data file','code files','gate lines','off-branch lines','lines removed (est)','risk','test that proves safe','files'])
    w.writerows(rows)
cnt=collections.Counter(r[7].split(':')[0] for r in rows)
print('candidates',len(cands),'excluded perf',excl_perf,'excluded arm-switches',excl_arm,'table',len(rows),dict(cnt),'lines removed est',sum(r[6] for r in rows),'with own test',sum(1 for r in rows if not r[8].startswith('golden')))
