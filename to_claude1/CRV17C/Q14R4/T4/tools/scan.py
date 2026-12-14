import os,re,sys,json
root=sys.argv[1]
PAT={
 'get_node':re.compile(r'\bget_node(_or_null)?\s*\('),
 'dollar':re.compile(r'(?<![\w"\'])\$[A-Za-z_"]'),
 'find_child':re.compile(r'\bfind_child(ren)?\s*\('),
 'group':re.compile(r'\bget_nodes_in_group\s*\(|\bget_first_node_in_group\s*\('),
 'load':re.compile(r'(?<![\w.])load\s*\('),
 'new':re.compile(r'\.new\s*\('),
 'file':re.compile(r'\bFileAccess\.|\bJSON\.parse|JSON\.new|\bDirAccess\.'),
 'strfmt':re.compile(r'"\s*%\s*[\[\w(]|\bstr\(.*\)\s*\+\s*"|"\s*\+\s*str\('),
 'env':re.compile(r'OS\.get_environment\s*\('),
 'meta_str':re.compile(r'\.get_children\s*\(\s*\)'),
}
FUNC=re.compile(r'^(static\s+)?func\s+(\w+)\s*\(')
CALL=re.compile(r'(?<![\w.])(\w+)\s*\(')
HOT={'_process','_physics_process'}
out=[]
for dp,dn,fn in os.walk(root):
  for f in fn:
    if not f.endswith('.gd'): continue
    p=os.path.join(dp,f); rel=os.path.relpath(p,root)
    if not (rel.startswith('fps/') or rel.startswith('sim/') or rel.startswith('client/')): continue
    lines=open(p,encoding='utf-8',errors='replace').read().split('\n')
    funcs={};cur=None
    for i,l in enumerate(lines):
      m=FUNC.match(l)
      if m: cur=m.group(2); funcs.setdefault(cur,[]); continue
      if cur and l and not l[0].isspace() and not l.startswith('#'): cur=None
      if cur: funcs[cur].append((i+1,l))
    hot=[h for h in HOT if h in funcs]
    if not hot: continue
    seen=set(hot); stack=list(hot); depth={h:0 for h in hot}
    while stack:
      fnm=stack.pop()
      for ln,l in funcs[fnm]:
        code=l.split('#',1)[0]
        for c in CALL.findall(code):
          if c in funcs and c not in seen: seen.add(c); depth[c]=depth[fnm]+1; stack.append(c)
    for fnm in seen:
      for ln,l in funcs[fnm]:
        code=l.split('#',1)[0]
        if code.strip().startswith('const ') : continue
        for k,r in PAT.items():
          if r.search(code): out.append((rel,ln,fnm,depth[fnm],k,code.strip()[:140]))
json.dump(out,open(sys.argv[2],'w'))
from collections import Counter
print(len(out)); print(Counter(o[4] for o in out))
