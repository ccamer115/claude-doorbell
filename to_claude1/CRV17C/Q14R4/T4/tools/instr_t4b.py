#!/usr/bin/env python3
"""T4 scratch: count every executed OS.get_environment / FileAccess.open / get_file_as_string / JSON.parse_string / bare load() per source line. Scratch copies only."""
import os,re,sys
if len(sys.argv)<3 or sys.argv[2]!="--scratch": sys.exit("usage")
game=sys.argv[1]
R=[(re.compile(r'\bOS\.get_environment\('),'CallCountT4.env("%s", '),
   (re.compile(r'\bFileAccess\.open\('),'CallCountT4.fopen("%s", '),
   (re.compile(r'\bFileAccess\.get_file_as_string\('),'CallCountT4.fstr("%s", '),
   (re.compile(r'\bJSON\.parse_string\('),'CallCountT4.jparse("%s", '),
   (re.compile(r'(?<![\w.])load\('),'CallCountT4.ld("%s", ')]
n=0
for root,_,names in os.walk(game):
  rel0=os.path.relpath(root,game)
  if not rel0.startswith(('fps','sim')): continue
  for nm in names:
    if not nm.endswith('.gd'): continue
    p=os.path.join(root,nm); rel=os.path.relpath(p,game)
    L=open(p,encoding='utf-8',errors='replace').read().split('\n'); ch=False
    for i,l in enumerate(L):
      s=l.lstrip()
      if s.startswith(('#','const ','static var ','var ')) and not l.startswith(('\t',' ')): continue
      if s.startswith('#'): continue
      code,sep,cm=l.partition('#') if '"#' not in l and "'#" not in l else (l,'','')
      new=code
      for r,rep in R:
        new=r.sub(lambda m: rep%('%s:%d'%(rel,i+1)),new)
      if new!=code: L[i]=new+sep+cm; ch=True; n+=1
    if ch: open(p,'w',encoding='utf-8').write('\n'.join(L))
print('lines',n)
