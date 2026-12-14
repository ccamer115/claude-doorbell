import subprocess,sys,re
# screen.py sw... : count test lines that turn the switch OFF, split by whether a 'control' guard sits within 2 lines above
root='/root/w/fec'
for sw in sys.argv[1:]:
    out=subprocess.run(['git','grep','-n','-e',sw,'-e','REACH_'+sw.upper(),'--','tests','tools'],cwd=root,capture_output=True,text=True).stdout
    guarded=unguarded=0; ex=[]
    for l in out.splitlines():
        f,n,txt=l.split(':',2)
        if f.endswith('.bak') or 'test_old_model' in f or 'sw2d_fold' in f or 'switch_walk' in f: continue
        t=txt.strip()
        if t.startswith('#'): continue
        if re.search(r'false\)|"off"|=off|, false', t):
            src=open(root+'/'+f).read().splitlines()
            ctx=' '.join(src[max(0,int(n)-3):int(n)-1])
            if 'control' in ctx or 'control' in t: guarded+=1
            else: unguarded+=1; ex.append(f+':'+n)
    print(f"{sw}\tguarded={guarded}\tunguarded={unguarded}\t{' '.join(ex[:3])}")
