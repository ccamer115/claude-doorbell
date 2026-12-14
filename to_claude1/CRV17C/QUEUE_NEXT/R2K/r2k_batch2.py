# R2K fold batch 2 prep: pick 60 LOW switches (not batch 1, not perf-named) whose OWN test passes on the tree in the cloud,
# and list every place a fold must touch. Run from the repo root: python3 -I r2k_batch2.py <fold table tsv> <baseline dir> <out dir>
import csv,re,subprocess,os,sys,json
T='/mnt/project-files/CRV17C/QUEUE_NEXT/Q16/'
GEN={'tests/operational/test_old_model.gd','tests/architecture/test_architecture.gd','tests/test_sw2d_fold.gd'}
table,base,out=sys.argv[1:4]
b1=set(r['switch'] for r in csv.DictReader(open(T+'FOLD_BATCH1_33.tsv'),delimiter='\t'))
nf=set(r['switch'] for r in csv.DictReader(open('/mnt/project-files/CRV17C/CRV04/D/lists/NOT_FOLDED_why.tsv'),delimiter='\t'))
rows=list(csv.DictReader(open(table),delimiter='\t'))
sw_reg=json.load(open('data/v70/swreg.json'))['switches']
def status(t):
    f=os.path.join(base,t.replace('/','_')+'.txt')
    if not os.path.exists(f): return 'not run'
    l=open(f,errors='replace').read().strip().splitlines()
    rc=l[-1] if l else ''
    return {'rc=0':'PASS','rc=1':'FAIL','rc=124':'TIMEOUT(120s)'}.get(rc,'?'+rc)
def grep(sw,paths):
    r=subprocess.run(['git','grep','-n','-E',r'\b%s\b|REACH_%s\b'%(sw,sw.upper()),'--']+paths,capture_output=True,text=True).stdout.splitlines()
    return r
pick=[];stale=[]
for r in rows:
    sw=r['switch']
    if r['risk']!='LOW' or sw in b1 or sw in nf or r['code files']=='0': continue
    tl=grep(sw,['tests/'])
    own=sorted(set(x.split(':')[0] for x in tl if x.split(':')[0].endswith('.gd') and x.split(':')[0] not in GEN))
    if not own: continue
    st={t:status(t) for t in own}
    passing=[t for t in own if st[t]=='PASS' and not t.startswith('tests/golden') and not re.search(r'clip|still|perf_|hitch|bake_|pattern_',t)]   # a whole-game clip or golden is not this switch's own proof
    rec=dict(switch=sw,born=r['born'],data=r['data file'],files=r['files'],lines=r['lines removed (est)'],own=own,st=st,passing=passing)
    if passing and len(pick)<120: pick.append(rec)   # 1-60 = R2K batch 2, 61-120 = R3_16 batch 2 part 2
    elif any(v=='FAIL' for v in st.values()) and not passing: stale.append(rec)
os.makedirs(out,exist_ok=True)
def wrappers(sw):
    # reader functions that only hand the switch on (return flag(CONST) / L.flag("sw")): their callers are fold sites too
    consts=[m.split(':')[0]+'|'+re.search(r'const\s+(\w+)',m).group(1) for m in grep(sw,['client/','fps/','sim/']) if re.search(r'const\s+\w+\s*:?=\s*"%s"'%sw,m)]
    names=set()
    for f in set(x.split(':')[0] for x in grep(sw,['client/','fps/','sim/'])):
        ls=open(f,errors='replace').read().splitlines()
        keys=['"%s"'%sw]+[c.split('|')[1] for c in consts if c.split('|')[0]==f]
        for i,l in enumerate(ls):
            m=re.match(r'\s*static func (\w+)\(\)\s*->\s*bool',l)
            if m and i+1<len(ls) and ls[i+1].strip().startswith('return') and any(re.search(r'flag\w*\(\s*%s\s*\)'%re.escape(k),ls[i+1]) for k in keys):
                names.add(m.group(1))
    calls=[]
    for n in sorted(names):
        r=subprocess.run(['git','grep','-n','-E',r'\.%s\('%n,'--','client/','fps/','sim/'],capture_output=True,text=True).stdout.splitlines()
        calls+=[n+'() '+x.split(':')[0]+':'+x.split(':')[1] for x in r]
    return calls
for part,(name,sl) in enumerate([('FOLD_BATCH2_60.tsv',pick[:60]),('FOLD_BATCH2_PART2_60.tsv',pick[60:120])]):
  with open(out+'/'+name,'w') as f:
    w=csv.writer(f,delimiter='\t')
    w.writerow(['#','switch','born','data file','code files','lines removed (est)','own test passing on fec5a422 (cloud)','gate sites (code, non-comment)','callers of its on() reader','test_old_model put-back entry','swreg entry'])
    for i,p in enumerate(sl,1+60*part):
        code=[x for x in grep(p['switch'],['client/','fps/','sim/','tools/']) if not re.match(r'^[^:]+:\d+:\s*#',x)]
        tom=[x.split(':')[1] for x in grep(p['switch'],['tests/operational/test_old_model.gd'])]
        w.writerow([i,p['switch'],p['born'],p['data'],p['files'],p['lines'],' '.join(p['passing']),' ; '.join(c.split(':')[0]+':'+c.split(':')[1] for c in code),' ; '.join(wrappers(p['switch'])) or 'none',('line '+','.join(tom)) if tom else 'none','yes' if p['switch'] in sw_reg else 'NO'])
with open(out+'/OWN_TEST_RED_ON_MAIN.tsv','w') as f:
    w=csv.writer(f,delimiter='\t'); w.writerow(['switch','own tests and cloud result on fec5a422'])
    for p in stale: w.writerow([p['switch'],' '.join('%s=%s'%(t,p['st'][t]) for t in p['own'])])
print('picked',len(pick),'own test red/timeout and none passing',len(stale))
