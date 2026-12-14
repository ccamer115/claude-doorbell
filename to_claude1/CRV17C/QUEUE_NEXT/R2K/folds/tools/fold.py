# Mechanical part of one switch fold (R2K batch 2). Run from the repo root: python3 -I fold.py <switch>
# Folds the switch ON: data flag lines gone, swreg entry gone, test_old_model key gone, env lines gone from play_env/bats,
# direct reads flag("sw") -> true (with "true and"/"and true"/"not true or" tidied). Prints what is left for a hand edit.
import sys,re,json,subprocess
sw=sys.argv[1]; SW='REACH_'+sw.upper()
def files(pat,paths): return [x for x in subprocess.run(['git','grep','-l','-E',pat,'--']+paths,capture_output=True,text=True).stdout.split() if not re.search(r'\.(bak|orig)$|\.bak\.|\.uid$',x)]
log=[]
# 1 data
for f in files(r'"%s"\s*:'%sw,['data/']):
    if f=='data/v70/swreg.json': continue
    s=open(f).read(); lines=s.split('\n'); out=[]
    for l in lines:
        if re.match(r'^\s*"%s"\s*:\s*(true|false)\s*,?\s*$'%sw,l): continue
        out.append(l)
    t='\n'.join(out)
    t=re.sub(r',\s*"%s"\s*:\s*(true|false)'%sw,'',t); t=re.sub(r'"%s"\s*:\s*(true|false)\s*,\s*'%sw,'',t)
    t=re.sub(r'"%s"\s*:\s*(true|false)(?=\s*\})'%sw,'',t)
    t=re.sub(r',(\s*[}\]])',r'\1',t)
    try: json.loads(t)
    except Exception as e: log.append('DATA BROKEN %s %s'%(f,e)); continue
    if t!=s: open(f,'w').write(t); log.append('data '+f)
# 2 swreg
p='data/v70/swreg.json'; d=json.loads(open(p).read())
if sw in d['switches']: del d['switches'][sw]; open(p,'w').write(json.dumps(d,indent=1,ensure_ascii=False)+'\n'); log.append('swreg')
# 3 test_old_model and switch-list tests
for f in ['tests/operational/test_old_model.gd']:
    s=open(f).read(); t=re.sub(r'"%s",\s*'%sw,'',s); t=re.sub(r',\s*"%s"(?=\s*\])'%sw,'',t)
    L=t.split('\n'); i=0; out=[]
    while i<len(L):
        if L[i].strip()=='{"keys": ["%s"],'%sw and i+1<len(L) and L[i+1].startswith('\t\t"why"') and L[i+1].rstrip().endswith('},'):
            if out and out[-1].startswith('\t#'): out.pop()
            i+=2; log.append('test_old_model row'); continue
        out.append(L[i]); i+=1
    t='\n'.join(out)
    if '"%s"'%sw in t: log.append('HAND test_old_model still names it')
    if t!=s: open(f,'w').write(t); log.append('test_old_model')
# 3b tests/test_sw2d_fold.gd: the switch's name in its list and its _check line
f='tests/test_sw2d_fold.gd'; s0=open(f).read()
t=re.sub(r'(?m)^\s*_check\("%s",.*\n'%sw,'',s0); t=re.sub(r'"%s",\s*'%sw,'',t); t=re.sub(r',\s*"%s"(?=\s*[\]\n])'%sw,'',t)
if t!=s0: open(f,'w').write(t); log.append('sw2d_fold')
# 4 env lines
p='tools/v70/batenv/play_env.json'
s=open(p).read(); d=json.loads(s); n=0
def strip(x):
    global n
    if isinstance(x,list):
        r=[]
        for y in x:
            if isinstance(y,list) and y and y[0]==SW: n+=1; continue
            r.append(strip(y))
        return r
    if isinstance(x,dict): return {k:strip(v) for k,v in x.items()}
    return x
d=strip(d)
if n: open(p,'w').write(json.dumps(d,indent=1,ensure_ascii=False)+('\n' if s.endswith('\n') else '')); log.append('play_env x%d'%n)
for f in files(SW+'=',['tools/','*.bat']):
    if not f.endswith('.bat'): continue
    s=open(f,newline='').read(); t=''.join(l for l in s.splitlines(True) if SW+'=' not in l)
    if t!=s: open(f,'w',newline='').write(t); log.append('bat '+f)
# 4b env presets and frozen lists (json): lines naming the switch or its env as a key
for f in files(r'"(%s|%s)"\s*:'%(sw,SW),['data/ui/','tests/operational/']):
    if not f.endswith('.json'): continue
    s0=open(f,newline='').read(); L=s0.splitlines(True)
    t=''.join(l for l in L if not re.match(r'^\s*"(%s|%s)"\s*:\s*("[^"]*"|true|false|-?[0-9.]+)\s*,?\s*$'%(sw,SW),l))
    t=re.sub(r',(\s*[}\]])',r'\1',t)
    try: json.loads(t)
    except Exception as e: log.append('JSON BROKEN %s'%f); continue
    if t!=s0: open(f,'w',newline='').write(t); log.append('json '+f)
# 4c test env presets (gd dicts and sh exports) that switch it on
for f in files(SW,['tests/']):
    if not (f.endswith('.gd') or f.endswith('.sh')): continue
    s0=open(f).read(); t=re.sub(r'"%s":\s*"on",\s*'%SW,'',s0); t=re.sub(r',\s*"%s":\s*"on"'%SW,'',t)
    t=re.sub(r'(?m)^export %s=on\n'%SW,'',t)
    t=re.sub(r'(?m)^\s*OS\.set_environment\("%s",\s*"(on|off|)"\)\n'%SW,'',t)
    t=re.sub(r'\["%s",\s*"on"\],\s*'%SW,'',t); t=re.sub(r',\s*\["%s",\s*"on"\]'%SW,'',t)
    t='\n'.join(l if 'set_environment(' in l else re.sub(r',\s*"%s"(?=\s*\])'%SW,'',re.sub(r'"%s",\s*'%SW,'',l)) for l in t.split('\n'))
    t=re.sub(r' %s=on\b'%SW,'',t)
    if t!=s0: open(f,'w').write(t); log.append('test env '+f)
# 5 code reads
for f in files(r'\b%s\b'%sw,['client/','fps/','sim/']):
    s=open(f).read()
    t=re.sub(r'(?<![\w"])(?:[A-Za-z_][\w]*\.)?(?:flag|flag_on|on|v2|flag_v50)\(\s*"%s"\s*\)'%sw,'true',s)
    t=re.sub(r'load\("[^"]+"\)\.(?:flag|on)\(\s*"%s"\s*\)'%sw,'true',t)
    for a,b in [(r'\btrue and ',''),(r' and true\b',''),(r'\bnot true or ',''),(r'\bnot \(true\)',"false")]:
        t=re.sub(a,b,t)
    if t!=s: open(f,'w').write(t); log.append('code '+f)
# 6 left
left=subprocess.run(['git','grep','-n','-E',r'\b%s\b|%s'%(sw,SW),'--','client/','fps/','sim/','data/','tools/','tests/'],capture_output=True,text=True).stdout.splitlines()
left=[l for l in left if not re.search(r'\.(bak|orig)[:]|\.bak\.',l)]
print(sw,'|',', '.join(log))
for l in left: print('  LEFT',l[:230])
