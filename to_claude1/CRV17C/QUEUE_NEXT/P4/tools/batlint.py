#!/usr/bin/env python3
"""P4 batlint: static lint of Windows .bat/.cmd files we hand to the PC (fiction: a video game). Cloud only, nothing is run.

  python3 -I batlint.py [--tree <game tree>] <file.bat> ...

One line per finding: <LEVEL> <file>:<line> <rule> <text>. LEVEL = ERROR (cmd will misbehave), WARN (likely wrong), NOTE (style/safety).
Rules:
  EOL       mixed or LF-only line endings (cmd mis-parses labels/goto and long lines in LF files)
  PAREN     unbalanced ( ) blocks outside quotes (cmd fails the whole block)
  LABEL     goto/call :label with no such label
  ERRLVL    %ERRORLEVEL% / %var% set inside the same ( ) block it is read in, without delayed expansion (reads the value from before the block)
  DELAYED   !var! used without setlocal EnableDelayedExpansion
  EXIT      'exit' without /b in a file that is CALLed or run from another bat/console (closes the caller's window)
  QUOTE     odd number of double quotes on a line
  SPACEPATH an unquoted path argument with a space (C:\\Users\\costa\\Project Reach ...)
  REF       a tests/ tools/ fps/ path named in the file that does not exist in --tree
  NONASCII  a non-ASCII byte (the console code page may mangle it)
  SETSPACE  'set X = Y' (cmd keeps the spaces in the name and value)
  BASHISM   bash syntax in a .bat ($(...), [[ ]], 'export ', '&&' after 'fi')
"""
import os, re, sys

def lint(path, tree):
    out = []
    raw = open(path, 'rb').read()
    name = path
    crlf = raw.count(b'\r\n'); lf = raw.count(b'\n') - crlf
    if lf and crlf:
        first = [i + 1 for i, l in enumerate(raw.split(b'\n')) if not l.endswith(b'\r')][:3]
        out.append(('ERROR', 0, 'EOL', '%d LF-only lines among %d CRLF (first at lines %s)' % (lf, crlf, first)))
    elif lf and not crlf:
        out.append(('ERROR', 0, 'EOL', 'whole file is LF-only (%d lines): convert to CRLF' % lf))
    if any(b > 127 for b in raw):
        n = [i + 1 for i, l in enumerate(raw.split(b'\n')) if any(b > 127 for b in l)][:5]
        out.append(('WARN', n[0], 'NONASCII', 'non-ASCII bytes on lines %s' % n))
    text = raw.decode('utf-8', 'replace').replace('\r\n', '\n')
    lines = text.split('\n')
    labels = {l.strip()[1:].split()[0].lower() for l in lines if l.strip().startswith(':') and not l.strip().startswith('::') and len(l.strip()) > 1}
    labels.add('eof')
    delayed = re.search(r'setlocal\s+[^\n]*enabledelayedexpansion', text, re.I) is not None
    depth = 0
    block_sets = []   # stack of sets of vars set in open blocks
    for i, l in enumerate(lines, 1):
        s = l.strip()
        low = s.lower()
        if not s or low.startswith('rem ') or low == 'rem' or s.startswith('::'):
            continue
        # quotes
        if s.count('"') % 2:
            out.append(('WARN', i, 'QUOTE', 'odd number of " : %s' % s[:100]))
        # parens outside quotes and outside %..% / echo text after ^
        q = False; opened = closed = 0
        prev = ''
        for ch in s:
            if ch == '"':
                q = not q
            elif not q and prev != '^':
                if ch == '(':
                    opened += 1
                elif ch == ')':
                    closed += 1
            prev = ch
        # echo lines: cmd still counts ) inside an open block as the block end
        if low.startswith('echo') and depth == 0:
            opened = closed = 0
        for _ in range(opened):
            depth += 1; block_sets.append(set())
        # vars set on this line inside a block
        m = re.match(r'(?i)set\s+(?:/a\s+|/p\s+)?"?([A-Za-z_][A-Za-z0-9_]*)\s*=', s)
        if m and block_sets:
            block_sets[-1].add(m.group(1).lower())
        if block_sets and not delayed:
            used = {v.lower() for v in re.findall(r'%([A-Za-z_][A-Za-z0-9_]*)%', s)}
            hit = used & set().union(*block_sets)
            if 'errorlevel' in used and depth > 0 and re.search(r'%errorlevel%', s, re.I):
                # only a problem when a command earlier in the same block set it
                out.append(('WARN', i, 'ERRLVL', '%%ERRORLEVEL%% read inside a ( ) block: it is expanded when the block is parsed (use "if errorlevel 1" or delayed expansion)'))
            for v in sorted(hit - {'errorlevel'}):
                out.append(('ERROR', i, 'ERRLVL', '%%%s%% is set earlier in the same ( ) block and read here without delayed expansion (stale value)' % v))
        for _ in range(closed):
            if depth > 0:
                depth -= 1; block_sets.pop()
            else:
                out.append(('ERROR', i, 'PAREN', 'closing ) with no open block: %s' % s[:100]))
        if re.search(r'![A-Za-z_][A-Za-z0-9_]*!', s) and not delayed:
            out.append(('ERROR', i, 'DELAYED', '!var! without setlocal EnableDelayedExpansion'))
        for g in re.findall(r'(?i)\b(?:goto|call)\s+:?([A-Za-z_][A-Za-z0-9_\-]*)', s):
            if re.search(r'(?i)\bcall\s+' + re.escape(g) + r'\b', s) and not re.search(r'(?i)\bcall\s+:', s):
                continue   # call of a program/bat, not a label
            if g.lower() not in labels:
                out.append(('ERROR', i, 'LABEL', 'no label :%s' % g))
        if re.match(r'(?i)exit(\s+\d+)?\s*$', s) or re.match(r'(?i)exit\s+[^/]', s):
            out.append(('WARN', i, 'EXIT', '"%s" closes the caller window when this file is CALLed: use exit /b' % s[:60]))
        if re.match(r'(?i)set\s+[A-Za-z_][A-Za-z0-9_]*\s+=', s):
            out.append(('ERROR', i, 'SETSPACE', s[:100]))
        if re.search(r'\$\(|\[\[|^\s*export\s|\bfi\b\s*$', l) and 'powershell' not in low and 'pwsh' not in low:
            out.append(('WARN', i, 'BASHISM', s[:100]))
        # unquoted windows path with a space
        for m in re.finditer(r'(?<!")([A-Za-z]:\\[^"\s]*\s[^"\s]+)', s):
            pass
        if re.search(r'(?i)(?<!")C:\\Users\\[^"]*Project Reach', s) and not re.search(r'"[^"]*C:\\Users\\[^"]*Project Reach[^"]*"', s) and not low.startswith('echo'):
            out.append(('ERROR', i, 'SPACEPATH', 'unquoted path with a space: %s' % s[:120]))
        if tree:
            for ref in re.findall(r'(?<![A-Za-z0-9_])((?:tests|tools|fps|data|ci)[/\\][A-Za-z0-9_./\\\-]+\.(?:gd|py|sh|ps1|bat|json|tscn))', s):
                rp = ref.replace('\\', '/')
                if not os.path.exists(os.path.join(tree, rp)):
                    out.append(('WARN', i, 'REF', 'missing in tree: %s' % rp))
    if depth:
        out.append(('ERROR', len(lines), 'PAREN', '%d ( block(s) never closed' % depth))
    return [(lv, name, ln, r, t) for lv, ln, r, t in out]

def main(a):
    tree = None
    if a[:1] == ['--tree']:
        tree = a[1]; a = a[2:]
    allf = []
    for p in a:
        allf += lint(p, tree)
    for lv, n, ln, r, t in allf:
        print('%-5s %s:%d %s %s' % (lv, n, ln, r, t))
    e = sum(1 for x in allf if x[0] == 'ERROR'); w = sum(1 for x in allf if x[0] == 'WARN')
    print('BATLINT %s: %d files, %d ERROR, %d WARN' % ('RED' if e else 'GREEN', len(a), e, w))
    return 1 if e else 0

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
