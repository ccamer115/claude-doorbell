# verify.py <orig dir> <scrubbed dir> <file list>: prove code is byte-identical; only comments / doc text / JSON note fields differ
import sys,os,json,io,tokenize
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
    for i in range(len(line)):
        for m in marks:
            if line.startswith(m,i) and not in_str_open(line[:i]): return i
    return -1
A,B,lst=sys.argv[1:4]; bad=0; kinds={}
NOTE=lambda k: k.startswith('_') or k in('why','note','owner','red','reason')
def strip(o):
    if isinstance(o,dict): return {k:strip(v) for k,v in o.items() if not NOTE(k)}
    if isinstance(o,list): return [strip(x) for x in o]
    return o
for rel in open(lst).read().split():
    pa,pb=os.path.join(A,rel),os.path.join(B,rel)
    if not os.path.isfile(pa): continue
    a=open(pa,'rb').read(); b=open(pb,'rb').read()
    if a==b: continue
    ext=os.path.splitext(rel)[1].lower(); ok=True; why=''
    sa,sb=a.decode('utf-8'),b.decode('utf-8')
    if ext=='.py':
        def toks(x):
            r=[];prev=None
            for t in tokenize.generate_tokens(io.StringIO(x).readline):
                if t.type in (tokenize.COMMENT,tokenize.NL): continue
                doc=t.type==tokenize.STRING and prev in (tokenize.NEWLINE,tokenize.INDENT,tokenize.DEDENT,None)
                r.append((t.type,'<doc>' if doc else t.string)); prev=t.type
            return r
        ok=toks(sa)==toks(sb); why='py tokens (docstrings as comments)'
    elif ext=='.json':
        ok=strip(json.loads(sa))==strip(json.loads(sb)); why='json minus note fields'
    elif ext in ('.md','.txt','.tsv','.html','.csv'):
        why='doc text'
    else:
        la,lb=sa.split('\n'),sb.split('\n')
        if len(la)!=len(lb): ok=False; why='line count'
        else:
            for x,y in zip(la,lb):
                if x==y: continue
                if ext=='.bat':
                    if not x.lstrip().lower().startswith(('rem','::')): ok=False; why='bat non-rem'; break
                    continue
                marks=['//'] if ext in ('.cpp','.h','.c','.hpp','.gdshader') else ['#']
                i=split_comment(x,marks)
                if i<0 or y[:i]!=x[:i]: ok=False; why='code part changed: '+x[:80]; break
            why=why or 'comment segments only'
    kinds[why if ok else 'BAD']=kinds.get(why if ok else 'BAD',0)+1
    if not ok: bad+=1; print('BAD',rel,why)
print('VERIFY',kinds,'bad',bad); sys.exit(1 if bad else 0)
