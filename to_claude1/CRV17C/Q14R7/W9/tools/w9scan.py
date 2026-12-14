import os,re,sys,subprocess,collections,json
A,B=sys.argv[1],sys.argv[2]   # before tree, after tree
rows=[l.rstrip("\n").split("\t") for l in open(sys.argv[3]) if "\t" in l]
COST=[("ray/shape query",r"intersect_(ray|shape|point)|cast_motion|PhysicsRayQueryParameters3D\.create|PhysicsShapeQueryParameters3D\.new"),
("group/tree walk",r"get_nodes_in_group|find_children|find_child\(|get_tree\(\)\.get_nodes|\.get_children\(\)"),
("load/json/file",r"\bload\(|JSON\.parse|parse_string|FileAccess\.open|ResourceLoader"),
("env read",r"OS\.get_environment"),
("alloc/new",r"\.new\(\)|\.duplicate\(|instantiate\(|add_child\("),
("sort",r"sort_custom|\.sort\(\)"),
("print/log",r"\bprint\(|push_warning|printerr"),
("string fmt",r'"[^"]*%[sdf][^"]*"\s*%')]
PF=re.compile(r"^\s*(static\s+)?func\s+(_process|_physics_process|_integrate_forces|tick\w*|step\w*|_draw|update\w*|per_tick|on_frame|_frame\w*|physics_tick|after_move|row)\s*\(")
FN=re.compile(r"^(\s*)(static\s+)?func\s+(\w+)\s*\(")
srcdirs=["fps","sim","client"]
def files_with(name):
    r=subprocess.run(["grep","-rlF",'"%s"'%name]+srcdirs,cwd=B,capture_output=True,text=True)
    fs=[f for f in r.stdout.split() if f.endswith(".gd")]
    if not fs:  # switch read by short key? try key without _vNN
        pass
    return fs
def funcs(lines):
    out=[];cur=None
    for i,l in enumerate(lines):
        m=FN.match(l)
        if m: cur=m.group(3)
        out.append(cur)
    return out
def perframe_set(lines):
    fn=funcs(lines); pf=set()
    for l in lines:
        m=FN.match(l)
        if m and PF.match(l): pf.add(m.group(3))
    # one level: functions called from per-frame funcs in same file
    names={FN.match(l).group(3) for l in lines if FN.match(l)}
    for _ in range(2):
        add=set()
        for i,l in enumerate(lines):
            if fn[i] in pf:
                for n in names:
                    if re.search(r"\b%s\("%re.escape(n),l): add.add(n)
        pf|=add
    return fn,pf
def added_lines(f):
    a=os.path.join(A,f); b=os.path.join(B,f)
    if not os.path.exists(a): return None  # new file: all lines added
    r=subprocess.run(["diff","--unchanged-line-format=","--old-line-format=","--new-line-format=%dn\n",a,b],capture_output=True,text=True)
    return {int(x)-1 for x in r.stdout.split()}
res=[]
for sw,df,how in rows:
    fs=files_with(sw)
    hits=collections.Counter(); where=collections.defaultdict(list); pfn=set(); changed=0
    for f in fs:
        lines=open(os.path.join(B,f),encoding="utf-8",errors="replace").read().split("\n")
        add=added_lines(f)
        if add is None: add=set(range(len(lines)))
        if add: changed+=1
        fn,pf=perframe_set(lines)
        for i in add:
            if fn[i] in pf:
                code=lines[i].split("#")[0]
                for k,p in COST:
                    if re.search(p,code):
                        hits[k]+=1; where[k].append("%s:%d %s"%(f,i+1,fn[i])); pfn.add(fn[i])
    score=hits["ray/shape query"]*5+hits["group/tree walk"]*4+hits["load/json/file"]*4+hits["alloc/new"]*2+hits["sort"]*2+hits["env read"]+hits["print/log"]+hits["string fmt"]
    res.append({"sw":sw,"data":df,"how":how,"files":fs,"changed_files":changed,"hits":dict(hits),"where":{k:v[:6] for k,v in where.items()},"score":score})
res.sort(key=lambda r:-r["score"])
json.dump(res,open(sys.argv[4],"w"),indent=1)
nf=sum(1 for r in res if not r["files"])
print("switches %d; no code reader found %d; with per-frame cost hits %d"%(len(res),nf,sum(1 for r in res if r["score"]>0)))
for r in res[:40]:
    print(r["score"],r["sw"],r["how"],r["hits"])
