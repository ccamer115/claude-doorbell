import re,sys
DICT_METHODS={'get','has','keys','values','size','is_empty','erase','duplicate','merge','clear','has_all','hash','find_key','make_read_only','is_read_only','get_or_add','assign','recursive_equal','is_same_typed','sort'}
for f in sys.argv[1:]:
    L=open(f).read().split('\n')
    dvars=set()
    for i,l in enumerate(L):
        s=l.split('#')[0]
        for m in re.finditer(r'var\s+(\w+)\s*:\s*Dictionary',s): dvars.add(m.group(1))
        for m in re.finditer(r'(\w+)\s*:\s*Dictionary\s*[,)=]',s): dvars.add(m.group(1))
    for i,l in enumerate(L):
        s=l.split('#')[0]
        ctx='\n'.join(L[max(0,i-4):i+1])
        for m in re.finditer(r'(\w+)\.get_meta\("(\w+)"\)',s):
            if f'has_meta("{m.group(2)}")' not in ctx: print(f"{f}:{i+1}: META {s.strip()[:140]}")
        if re.search(r'[^_\w]get_node\(|\$[A-Za-z"]',s): print(f"{f}:{i+1}: NODE {s.strip()[:140]}")
        for m in re.finditer(r'\b(\w+)\["(\w+)"\]',s):
            after=s[m.end():m.end()+3]
            if re.match(r'\s*=[^=]',after) : continue
            if f'has("{m.group(2)}")' in ctx: continue
            print(f"{f}:{i+1}: SUBSCR {m.group(1)}[\"{m.group(2)}\"] :: {s.strip()[:140]}")
        for m in re.finditer(r'\b(\w+)\.(\w+)\b(?!\s*\()',s):
            v,k=m.group(1),m.group(2)
            if v in dvars and k not in DICT_METHODS:
                after=s[m.end():m.end()+3]
                if re.match(r'\s*=[^=]',after): continue
                if f'has("{k}")' in ctx or f'"{k}"' in ctx: continue
                print(f"{f}:{i+1}: DOT {v}.{k} :: {s.strip()[:140]}")
