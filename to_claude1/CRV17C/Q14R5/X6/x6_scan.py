import re, os, sys, json
files=[l.strip() for l in open('/tmp/x6_files.txt') if l.strip()]
def path(f):
    for t in ('/root/w/cdd','/root/w/t1'):
        if os.path.exists(os.path.join(t,f)): return os.path.join(t,f)
rows=[]
for f in files:
    p=path(f)
    if not p: continue
    s=open(p,errors='replace').read()
    issues=[]
    if f.endswith('.sh'):
        pipes=[l for l in s.splitlines() if re.search(r'godot|\$G\b|\$GODOT|\$\{?G\}?\s',l, re.I) and '|' in l and not l.strip().startswith('#')]
        if pipes and 'pipefail' not in s:
            issues.append('SH-PIPE: godot piped (grep/tee) without pipefail -> exit 0 on FAIL')
        last=[l for l in s.splitlines() if l.strip() and not l.strip().startswith('#')][-1:] 
        if re.search(r'godot|\$G\b|\$\{?G\}?|GODOT',s) and not re.search(r'\bexit\b',s) and last and re.match(r'\s*(grep|echo|done|tail|cat|python3)',last[0]):
            issues.append('SH-NOVERDICT: no exit; script ends on '+last[0].strip()[:40]+' -> exit code is not the verdict')
        if re.search(r'\|\|\s*true',s): issues.append('SH-ORTRUE: "|| true" swallows a failure')
        if 'exit 0' in s and not re.search(r'exit 1|exit \$|exit "\$|set -e',s): issues.append('SH-EXIT0: only exit 0, no failing exit')
    if f.endswith('.gd') and re.search(r'extends\s+SceneTree',s):
        fails = bool(re.search(r'\bFAIL\b',s))
        q=re.findall(r'quit\(([^)]*)\)',s)
        nonzero=[x for x in q if x.strip() not in ('','0')]
        if fails and not nonzero:
            issues.append('GD-QUIT0: prints FAIL but every quit() is 0 -> runner sees success')
        if re.search(r'\bSKIP',s):
            # skip lines that look like a pass
            for m in re.finditer(r'[^\n]*\bSKIP[^\n]*',s):
                ln=m.group(0)
                if 'gauge_skips' in s: break
                if re.search(r'PASS|_chk\([^,]+,\s*true',ln): issues.append('GD-SKIPPASS: '+ln.strip()[:140]); break
            else:
                pass
        # watchdog / setup failure that ends with pass
        for m in re.finditer(r'_end\("([^"]+)"\)',s):
            pass
    if f.endswith('.py'):
        if re.search(r'\bFAIL\b',s) and not re.search(r'sys\.exit\(\s*(1|[a-z_]+|0 if|rc)',s) and 'exit(1)' not in s:
            issues.append('PY-EXIT: prints FAIL, no failing exit code')
    if issues: rows.append((f,issues))
for f,i in rows:
    for x in i: print(f'{f}\t{x}')
print('scanned',len(files),'flagged',len(rows),file=sys.stderr)
