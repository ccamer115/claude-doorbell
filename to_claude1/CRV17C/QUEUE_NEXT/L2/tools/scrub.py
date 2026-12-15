# Comment-only scrub of a review upload copy (L2 option b). Never run on the game tree.
# usage: scrub.py <copy dir> <file list>   -> edits files in the copy, prints stats; writes <copy>/../scrub_report.tsv
import re,sys,os,json
root,lst=sys.argv[1],sys.argv[2]
REV=re.compile(r"(Gemini|Astra(?=[ -]*(review|CRV|#|item|area|line|risk|finding|says|said|flag|called|\d))|CRV-?0[345]|RESCORE\w*|R123_review(\.md)?|RB-G\d+|blind review)",re.I)
QUOTE=re.compile(r'"[^"]{12,}"')
def scrub_text(t):
    if not REV.search(t): return t
    t=QUOTE.sub('"..."',t)
    t=re.sub(r"\b(?:Gemini|Astra)\s*(?:and|,|/|\+)\s*(?:Gemini|Astra)\b","review",t,flags=re.I)
    t=re.sub(r"\b(?:Gemini|Astra)(?:\s+CRV-?0[345])?(?:\s*(?:item|area|line|risk|#)\s*[\d/., -]*\d)?",'review',t,flags=re.I)
    t=re.sub(r"\bCRV-?0[345]\b(?:\s+(?:Gemini|Astra))?(?:\s*(?:item|area|line|risk|#|R)\s*[\d/., -]*\d)?",'review',t,flags=re.I)
    t=re.sub(r"\bRESCORE\w*|\bR123_review(\.md)?|\bRB-G\d+",'review',t)
    t=re.sub(r"(?i)blind review",'review',t)
    t=re.sub(r"\breview(\s+review)+\b",'review',t)
    return t
import io,tokenize
def py_docstrings(src):
    # (start,end) offsets of statement-level string tokens (docstrings)
    lines=src.split('\n'); offs=[0]
    for L in lines: offs.append(offs[-1]+len(L)+1)
    res=[]; prev=tokenize.NEWLINE
    for t in tokenize.generate_tokens(io.StringIO(src).readline):
        if t.type==tokenize.STRING and prev in (tokenize.NEWLINE,tokenize.INDENT,tokenize.DEDENT,None):
            a=offs[t.start[0]-1]+t.start[1]; b=offs[t.end[0]-1]+t.end[1]; res.append((a,b))
        if t.type not in (tokenize.NL,tokenize.COMMENT): prev=t.type
    return res
def in_str_open(prefix):
    q=None;i=0
    while i<len(prefix):
        c=prefix[i]
        if q:
            if c=='\\': i+=2; continue
            if c==q: q=None
        elif c in '"\'': q=c
        i+=1
    return q is not None
def split_comment(line,marks):
    # index where a comment starts outside strings, or -1
    for i in range(len(line)):
        for m in marks:
            if line.startswith(m,i) and not in_str_open(line[:i]): return i
    return -1
rep=[];changed=0
for rel in open(lst).read().split():
    p=os.path.join(root,rel)
    if not os.path.isfile(p): continue
    ext=os.path.splitext(rel)[1].lower()
    try: src=open(p,encoding='utf-8').read()
    except Exception: continue
    if not REV.search(src): continue
    out=[]
    if ext in ('.gd','.py','.sh','.gdshader','.cfg','.tscn','.import') or ext=='':
        marks=['#'] if ext!='.gdshader' else ['//']
    elif ext in ('.cpp','.h','.c','.hpp'): marks=['//']
    elif ext=='.bat': marks=None
    else: marks='TEXT'
    if ext=='.json':
        d=json.loads(src)
        def walk(o):
            if isinstance(o,dict):
                return {k:(scrub_text(v) if isinstance(v,str) and (k.startswith('_') or k in('why','note','owner','red','reason')) else walk(v)) for k,v in o.items()}
            if isinstance(o,list): return [walk(x) for x in o]
            return o
        nd=walk(d)
        if nd!=d:
            indent=1 if '\n "' in src[:200] else (2 if '\n  "' in src[:200] else None)
            new=json.dumps(nd,indent=indent if indent else 1,ensure_ascii=False)+('\n' if src.endswith('\n') else '')
            open(p,'w',encoding='utf-8').write(new); changed+=1; rep.append((rel,'json',0))
        continue
    if ext=='.py':
        for a,b in reversed(py_docstrings(src)):
            seg=src[a:b]; ns=scrub_text(seg)
            if ns!=seg: src=src[:a]+ns+src[b:]
    lines=src.split('\n'); n=0
    for L in lines:
        if marks=='TEXT': nl=scrub_text(L)
        elif marks is None:
            s=L.lstrip().lower()
            nl=scrub_text(L) if (s.startswith('rem') or s.startswith('::')) else L
        else:
            i=split_comment(L,marks)
            nl=L if i<0 else L[:i]+scrub_text(L[i:])
        if nl!=L: n+=1
        out.append(nl)
    if ext=='.py' and '\n'.join(out)!=open(p,encoding='utf-8').read(): n=max(n,1)
    if n:
        open(p,'w',encoding='utf-8').write('\n'.join(out)); changed+=1; rep.append((rel,ext or 'noext',n))
with open(os.path.join(root,'..','scrub_report.tsv'),'w') as f:
    for r in rep: f.write('%s\t%s\t%s\n'%r)
print('SCRUB files changed',changed,'lines',sum(r[2] for r in rep))
