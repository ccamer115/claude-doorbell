import os,re,json,subprocess,collections,sys
B=sys.argv[1]; r=json.load(open('/tmp/w9_scan.json'))
FN=re.compile(r"^(\s*)(static\s+)?func\s+(\w+)\s*\(")
PERSOL=re.compile(r"merge02/soldier|merge02/director|brains|squad|aim_v58|sight|crew_v58|soldier|floorwalk|desert_game_node|surv\.gd|foefire")
PFN=re.compile(r"^(_process|_physics_process|tick\w*|step\w*|_step\w*|_tick\w*|_draw|update\w*|per_tick|think\w*|decide\w*|_host_tick|_join_tick|after_move|move\w*|_brain\w*|see\w*|vis)$")
COST=re.compile(r"intersect_(ray|shape|point)|cast_motion|get_nodes_in_group|find_children|find_child\(|get_children\(\)|JSON\.parse|parse_string|FileAccess\.open|sort_custom|\.duplicate\(|instantiate\(")
def enclosing(lines,i):
    for j in range(i,-1,-1):
        m=FN.match(lines[j])
        if m: return m.group(3)
    return None
out=[]
for x in r:
    mods=sorted({os.path.dirname(f) for f in x['files'] if '/v70/' in f or '/v69/' in f})
    sites=[]
    for m in mods:
        g=subprocess.run(["grep","-rnF","res://%s/"%m,"fps","sim","client"],cwd=B,capture_output=True,text=True).stdout.splitlines()
        for l in g:
            f,ln,code=l.split(":",2)
            if f.startswith(m+"/") or "preload(" in code and FN.match(code) is None and code.strip().startswith("const"):
                # const preload: find uses of the const name instead
                if code.strip().startswith("const") and not f.startswith(m+"/"):
                    name=code.split("const",1)[1].split(":")[0].split("=")[0].strip()
                    lines=open(os.path.join(B,f),errors="replace").read().split("\n")
                    for i,L in enumerate(lines):
                        if re.search(r"\b%s\."%re.escape(name),L):
                            sites.append((f,i+1,enclosing(lines,i)))
                continue
            lines=open(os.path.join(B,f),errors="replace").read().split("\n")
            sites.append((f,int(ln),enclosing(lines,int(ln)-1)))
    # cost ops inside the module itself
    cost=collections.Counter()
    for m in mods:
        for root,_,ns in os.walk(os.path.join(B,m)):
            for n in ns:
                if n.endswith(".gd"):
                    for L in open(os.path.join(root,n),errors="replace"):
                        c=L.split("#")[0]
                        for mm in COST.finditer(c): cost[mm.group(0).split("(")[0]]+=1
    pf=[s for s in sites if s[2] and PFN.match(s[2])]
    ps=[s for s in pf if PERSOL.search(s[0])]
    out.append({"sw":x['sw'],"mods":mods,"sites":len(sites),"perframe_sites":["%s:%d %s"%s for s in pf][:8],"persoldier_sites":["%s:%d %s"%s for s in ps][:8],"modcost":dict(cost)})
json.dump(out,open('/tmp/w9_hooks.json','w'),indent=1)
for o in sorted(out,key=lambda o:(-len(o['persoldier_sites']),-sum(o['modcost'].values()))):
    if o['persoldier_sites'] or (o['perframe_sites'] and o['modcost']):
        print(o['sw'],"| ps",len(o['persoldier_sites']),"pf",len(o['perframe_sites']),"|",o['modcost'],"|",o['persoldier_sites'][:3] or o['perframe_sites'][:3])
