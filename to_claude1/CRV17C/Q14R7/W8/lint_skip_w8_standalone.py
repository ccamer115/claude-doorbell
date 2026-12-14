#!/usr/bin/env python3
"""Q14R4 T9 gate (TESTSKIP): test-harness honesty, static. Fiction: a video game. Test code only.
Usage:  python3 -I tests/v70testskip/lint_skip.py [--list] <dir> ...   -> "TESTSKIP PASS 0 rows" (exit 0) or "TESTSKIP FAIL n rows" (exit 1)
Rules (one row per hit, file:line):
  FAILEXIT0   a test can print FAIL and then exits 0: a FAIL print (literal "FAIL" in the printed text, incl. "PASS" if c else "FAIL")
              in the same block (back to the block start / previous exit) as an unconditional quit()/quit(0) (GDScript), exit 0 (sh),
              sys.exit(0) (py). Extends CRV17C G2 lint_exit (ternary + next-quit only).
  SILENTSKIP  a test leaves early with exit 0 from a guard branch (missing file/art/desert/node, null, empty, headless, no renderer,
              env) and that branch prints no SKIP (and no PASS/FAIL verdict). Required instead: print("<TAG> SKIP (<reason>)") before the exit,
              and if the file counts rows, the count of skipped rows.
  TAILEXIT    a .sh runner ends on its printed verdict (echo ... FAIL / grep of result rows) with no exit after it, so its exit status is
              the last echo/grep's (0 on a FAIL). Extends R3_2's tankfp/run.sh fix to every runner.
  SKIPUNCOUNTED  a SceneTree test prints per-row SKIP lines (a SKIP print not followed by quit) but never prints a skip count, so its
              PASS can stand on rows that were never judged. Required: print("<TAG> SKIPS %d ..." % n) before the verdict exit.
Opt-out for a deliberate exit-0 branch that is not a test verdict (e.g. a --list/--help mode): put `# TESTSKIP-OK: <why>` on the exit line
or the branch header. Every opt-out is listed with --list.
Red: tests/v70testskip/red/ holds 4 planted files (one per rule): `lint_skip.py tests/v70testskip/red` must FAIL with 4 rows (they are skipped
when a parent folder is scanned). Second red: the unfixed tree (stack fec5a422+REVIEW_STACK+rsg1+rsg2) must FAIL."""
import re, sys, glob, os
args = [a for a in sys.argv[1:] if not a.startswith("--")]
LIST = "--list" in sys.argv
GUARD = re.compile(r'exists|==\s*null|!=\s*null|\bnot\s|is_empty|missing|desert|headless|rendering|DisplayServer|get_environment|'
                   r'size\(\)\s*(==|<|<=)\s*\d|==\s*""|!\s*-[efdsx]\s|-[efdz]\s|-z\s|command -v|\bos\.path\.|\bnot\b', re.I)
rows, optouts = [], []

def ind(s):
    s = s.expandtabs(4)
    return len(s) - len(s.lstrip())

def code(s):   # strip a trailing comment (good enough: test code rarely has # in strings that matter here)
    q = None
    for k, ch in enumerate(s):
        if ch in "\"'":
            q = None if q == ch else (ch if q is None else q)
        elif ch == "#" and q is None:
            return s[:k]
    return s

def prints(txt, lang):
    pat = {"gd": r'\b(print|printerr|prints|print_rich|push_error|push_warning)\s*\(', "py": r'\bprint\s*\(', "sh": r'\b(echo|printf)\b'}[lang]
    return [l for l in txt if re.search(pat, l)]

def scan(p, lang):
    L = open(p, encoding="utf-8", errors="replace").read().split("\n")
    if lang == "gd" and not any(re.match(r'extends (SceneTree|"res://tests/)', l) for l in L[:80]):   # a SceneTree test, or a test that extends a test base
        return
    if lang == "gd":
        EXIT = re.compile(r'\bquit\(\s*0?\s*\)')
    elif lang == "py":
        EXIT = re.compile(r'\bsys\.exit\(\s*0?\s*\)|\bexit\(\s*0\s*\)')
    else:
        EXIT = re.compile(r'(^|[;&|{]\s*|\bthen\s+)exit(\s+0)?\s*($|;|\}|\bfi\b)')
    hd = set()   # sh: lines inside a here-document are generated fixture text (a fake godot), not this script's own exits
    if lang == "sh":
        term = None
        for k, l in enumerate(L):
            if term is not None:
                hd.add(k)
                if l.strip() == term:
                    term = None
                continue
            mh = re.search(r"<<-?\s*['\"]?(\w+)['\"]?", l)
            if mh:
                term = mh.group(1)
    for i, raw in enumerate(L):
        if i in hd:
            continue
        c = code(raw)
        if not c.strip() or not EXIT.search(c):
            continue
        hdr_line = None
        if re.match(r'\s*(el)?if\b', c) or (lang == "sh" and re.search(r'\bthen\b', c) and re.match(r'\s*(if|\[|test)\b', c)) or (lang == "sh" and re.match(r'\s*(\[\[?|test)\b.*(\|\||&&)', c)):
            hdr_line, blk = i, [c]      # one-line guard: `if X: print(..); quit(0)` / `[ -f x ] || exit 0`
        else:
            d = ind(raw); got = []
            for j in range(i - 1, max(-1, i - 25), -1):
                t = code(L[j])
                if not t.strip():
                    continue
                if re.match(r'\s*(static\s+)?func\b|\s*def\b', t):
                    break
                if ind(L[j]) < d:
                    hdr_line = j; break
                if ind(L[j]) == d and (EXIT.search(t) or re.match(r'\s*return\b', t)):
                    break
                got.insert(0, (ind(L[j]), t))
            # drop nested sub-blocks (header at indent d + deeper lines) that leave on their own path (return / quit / exit / continue)
            keep, k = [], 0
            while k < len(got):
                if got[k][0] == d:
                    m = k + 1
                    while m < len(got) and got[m][0] > d:
                        m += 1
                    sub = [x[1] for x in got[k:m]]
                    if m > k + 1 and any(re.search(r'\breturn\b|\bquit\(|\bexit\b|sys\.exit|\bcontinue\b|\bbreak\b', x) for x in sub[1:]):
                        k = m; continue
                    keep += sub; k = m
                else:
                    keep.append(got[k][1]); k += 1
            # also drop a print that is followed (same indent, within 2 lines) by its own non-zero exit / return: a separate path
            kept_ind = [x for x in got if x[1] in keep]
            keep2 = []
            for k, (di, t) in enumerate(kept_ind):
                nxt = [x for x in kept_ind[k + 1:k + 3] if x[0] == di]
                if any(re.search(r'\bquit\(\s*[1-9]|\breturn\b|\bexit\s+[1-9]|sys\.exit\(\s*[1-9]', x[1]) for x in nxt):
                    continue
                keep2.append(t)
            blk = ([code(L[hdr_line])] if hdr_line is not None else []) + keep2 + [c]
        tag = raw + ("\n" + L[hdr_line] if hdr_line is not None else "")
        if "TESTSKIP-OK" in tag:
            optouts.append((p, i + 1, re.search(r'TESTSKIP-OK:?\s*(.*)', tag).group(1)[:100]))
            continue
        if lang == "sh":
            blk = [re.sub(r'\bif\b.*?\bexit\s+[1-9]\d*\s*;?\s*fi\b', '', x) for x in blk[:-1]] + blk[-1:]
        if hdr_line == i:   # one-line guard: only the path that reaches this exit (after the last then/else/:, before the exit)
            mx = list(EXIT.finditer(c))[0]
            seg = c[:mx.start()]
            cut = max([m.end() for m in re.finditer(r'\bthen\b|\belse\b' if lang == "sh" else r':', seg)] or [0])
            blk = [seg[cut:]]
        pr = prints(blk, lang)
        body = blk[1:] if (hdr_line is not None and hdr_line != i) else blk
        if any(re.search(r'(?<![$\w{])FAIL(ED)?\b', l) for l in prints(body, lang)):
            rows.append(("FAILEXIT0", p, i + 1, "FAIL printed, then exit 0"))
            continue
        h = code(L[hdr_line]) if hdr_line is not None else ""
        is_guard = bool(re.match(r'\s*(el)?if\b|\s*\[|\s*test\b|\s*then\b', h)) and GUARD.search(h.split(":")[0] if lang != "sh" else h)
        if is_guard and not any(re.search(r'PASS|FAIL|passed', l) for l in pr) and not any('SKIP' in l for l in blk):
            rows.append(("SILENTSKIP", p, i + 1, h.strip()[:110]))
    if lang == "sh":   # TAILEXIT: the script ends on a printed verdict (PASS/FAIL text or grep of result rows) with no exit after it
        body = [(k, code(l)) for k, l in enumerate(L) if k not in hd and code(l).strip()]
        tail = body[-6:]
        if tail and not any(re.search(r'\bexit\b|\bexec\b|_finish\b', t) for _, t in tail[-3:]) and tail[-1][1].strip() != "}" and any(re.search(r'FAIL', t) for _, t in tail):
            k0 = tail[-1][0]
            if "TESTSKIP-OK" in L[k0]:
                optouts.append((p, k0 + 1, re.search(r'TESTSKIP-OK:?\s*(.*)', L[k0]).group(1)[:100]))
            else:
                rows.append(("TAILEXIT", p, k0 + 1, "ends on a printed PASS/FAIL verdict with no exit: exit status = the last echo/grep"))
    if lang == "gd":   # SKIPUNCOUNTED: per-row SKIP prints (not a whole-run SKIP that quits) need a printed skip count
        per_row = []
        for k, l in enumerate(L):
            c = code(l)
            if re.search(r'\bprint\w*\(', c) and re.search(r'"[^"]*\bSKIP\b', c) and "SKIPS" not in c:
                whole = bool(re.search(r'\bquit\(', c))   # a whole-run SKIP: the print's own block quits (same line, or same indent within 6 lines)
                for x in L[k + 1:k + 7]:
                    if not code(x).strip():
                        continue
                    if ind(x) < ind(l):
                        break
                    if ind(x) == ind(l) and re.search(r'\bquit\(', code(x)):
                        whole = True
                        break
                if not whole:
                    per_row.append(k)
        counted = any(re.search(r'\bprint\w*\(.*(SKIPS %d|SKIPPED %d|%d SKIP|skips?:? %d)', code(l), re.I) for l in L)
        if per_row and not counted:
            if any("TESTSKIP-OK" in L[k] for k in per_row):
                optouts.append((p, per_row[0] + 1, "per-row SKIP uncounted (opted out)"))
            else:
                rows.append(("SKIPUNCOUNTED", p, per_row[0] + 1, "%d per-row SKIP print(s), no printed skip count (want a '<TAG> SKIPS %%d' line before the verdict exit)" % len(per_row)))

scanned = 0
for root in args:
    # W8 (refill 7): a file argument used to glob root + "/**/*" = nothing, so `lint_skip.py some_test.gd` printed PASS 0
    # without reading the file (a vacuous pass). Files are now scanned as given; a missing path or a run that scans 0 files is a FAIL.
    if os.path.isfile(root):
        cands = [root]
    elif os.path.isdir(root):
        cands = sorted(glob.glob(root.rstrip("/") + "/**/*", recursive=True))
    else:
        rows.append(("NOPATH", root, 0, "path does not exist: nothing scanned"))
        continue
    for p in cands:
        if "/.godot/" in p or os.path.isdir(p) or ("/v70testskip/red/" in p and "v70testskip/red" not in root):   # the planted reds count only when scanned on their own
            continue
        ext = p.rsplit(".", 1)[-1]
        if ext in ("gd", "py", "sh"):
            scanned += 1
            scan(p, ext)
if args and scanned == 0 and not rows:
    rows.append(("NOFILES", " ".join(args), 0, "0 .gd/.py/.sh files scanned: a PASS here would judge nothing"))
for r in rows:
    print("%s\t%s:%d\t%s" % r[:1] + (r[1], r[2], r[3]) if False else "%s\t%s:%d\t%s" % r)
if LIST:
    for o in optouts:
        print("OPTOUT\t%s:%d\t%s" % o)
by = {}
for r in rows:
    by[r[0]] = by.get(r[0], 0) + 1
print("TESTSKIP %s %d rows (%s; opt-outs %d; files %d)" % ("PASS" if not rows else "FAIL", len(rows), ", ".join("%s %d" % kv for kv in sorted(by.items())) or "none", len(optouts), scanned))
sys.exit(0 if not rows else 1)
