"""hourly_rules.py: rule check 5 for the coordinator's hourly check (12 Dec 2026). Fiction: a video game.

Rules: no open thread older than 24 h (rule 2); no memory document or standing note over 16 KB (rule 10).

  python3 -I hourly_rules.py --threads <file> [--threads <file2>] --notes <file> [--files <path> ...] [--now <ISO time>]
      --threads  list_threads output saved to a file (raw text is fine: the JSON is found inside it; one file per page)
      --notes    memory_list output saved to a file (lines "path  (N bytes, updated ...)")
      --files    standing notes on disk (state files, handoffs, CLAUDE.md), size-checked too
  python3 -I hourly_rules.py selftest

Prints RULE-RED lines (with what to do) and one summary line; exit 0 green, 1 red.
"""
import datetime, json, os, re, sys, tempfile

MAX_AGE_H = 24
MAX_NOTE = 16 * 1024
OPEN = {"working", "blocked", "review_ready", "stopped"}


def parse_time(s):
    return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))


def threads_from(text):
    out = []
    dec = json.JSONDecoder()
    i = text.find("{")
    while i != -1:
        try:
            obj, end = dec.raw_decode(text, i)
        except ValueError:
            i = text.find("{", i + 1)
            continue
        if isinstance(obj, dict) and "sessions" in obj:
            out += obj["sessions"]
        i = text.find("{", end)
    return out


def notes_from(text):
    return [(m.group(1), int(m.group(2))) for m in re.finditer(r"^(\S+)\s+\((\d+) bytes", text, re.M)]


def check(thread_files, notes_file, files=(), now=None):
    now = now or datetime.datetime.now(datetime.timezone.utc)
    red, n_open = [], 0
    seen = set()
    for tf in thread_files:
        for t in threads_from(open(tf, encoding="utf-8", errors="replace").read()):
            key = t.get("thread_id") or t.get("session_id")
            if key in seen:
                continue
            seen.add(key)
            state = t.get("state") or t.get("status_bucket")
            if state not in OPEN or t.get("resolved"):
                continue
            n_open += 1
            age = (now - parse_time(t["created_at"])).total_seconds() / 3600
            if age > MAX_AGE_H:
                red.append("thread %r (%s) is %.0f h old: write its handoff note, resolve it, start fresh from the note"
                           % (t.get("title", "?"), key, age))
    notes = notes_from(open(notes_file, encoding="utf-8", errors="replace").read()) if notes_file else []
    for p in files:
        if os.path.isfile(p):
            notes.append((p, os.path.getsize(p)))
        else:
            red.append("standing note %s is missing" % p)
    for p, n in notes:
        if n > MAX_NOTE:
            red.append("note %s is %.1f KB (cap 16 KB): move detail to a linked file, keep a pointer" % (p, n / 1024))
    for r in red:
        print("RULE-RED hourly:", r)
    print("HOURLY-RULES %s: %d open thread(s), %d note(s) checked, %d red" % ("RED" if red else "GREEN", n_open, len(notes), len(red)))
    return not red


def selftest():
    t = tempfile.mkdtemp(prefix="hourly_")
    now = parse_time("2026-12-12T12:00:00Z")
    th = os.path.join(t, "threads.txt")
    nt = os.path.join(t, "notes.txt")
    ok_threads = {"sessions": [{"created_at": "2026-12-12T03:00:00Z", "state": "working", "thread_id": "a", "title": "young"},
                               {"created_at": "2026-12-01T03:00:00Z", "state": "done", "thread_id": "b", "title": "old but resolved"}]}
    open(th, "w").write("Untrusted content follows.\n<x nonce=1>\n" + json.dumps(ok_threads) + "\n</x>")
    open(nt, "w").write("/channel_private/MEMORY.md  (9000 bytes, updated 2026-12-12T04:15:29Z)\n  Project Reach\n")
    fails = []

    def expect(name, ok, want):
        good = ok == (want == "GREEN")
        fails.extend([] if good else [name])
        print("selftest %-36s %s%s" % (name, "GREEN" if ok else "RED", "  (as meant)" if good else "  <-- WRONG"))

    expect("young thread, small notes", check([th], nt, now=now), "GREEN")
    ok_threads["sessions"].append({"created_at": "2026-12-11T06:00:00Z", "state": "blocked", "thread_id": "c", "title": "PC queue"})
    open(th, "w").write(json.dumps(ok_threads))
    expect("open thread 30 h old", check([th], nt, now=now), "RED")
    ok_threads["sessions"].pop()
    open(th, "w").write(json.dumps(ok_threads))
    open(nt, "w").write("/channel_private/MEMORY.md  (28429 bytes, updated 2026-12-12T04:15:29Z)\n")
    expect("28 KB memory index", check([th], nt, now=now), "RED")
    big = os.path.join(t, "STATE.md")
    open(big, "w").write("x" * 20000)
    open(nt, "w").write("")
    expect("20 KB state file on disk", check([th], nt, files=[big], now=now), "RED")
    print("SELFTEST", "FAIL: " + ", ".join(fails) if fails else "GREEN")
    return not fails


def main(argv):
    if argv[:1] == ["selftest"]:
        return 0 if selftest() else 1
    threads, notes, files, now, i = [], None, [], None, 0
    while i < len(argv):
        a = argv[i]
        if a == "--threads":
            threads.append(argv[i + 1]); i += 2
        elif a == "--notes":
            notes = argv[i + 1]; i += 2
        elif a == "--now":
            now = parse_time(argv[i + 1]); i += 2
        elif a == "--files":
            i += 1
            while i < len(argv) and not argv[i].startswith("--"):
                files.append(argv[i]); i += 1
        else:
            print(__doc__); return 2
    if not threads and not notes and not files:
        print(__doc__); return 2
    return 0 if check(threads, notes, files, now) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
