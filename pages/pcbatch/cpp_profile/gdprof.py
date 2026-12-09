#!/usr/bin/env python3
"""GDPROF (Claude2 cloud, 1 Dec 2026): Godot 4's own script profiler without the editor. Fiction: a video game. Test tool only.

It stands in for the editor's debugger. It listens on 127.0.0.1:<port>; the game is started with
  --remote-debug tcp://127.0.0.1:<port>
After --start-s seconds it switches on the engine's "servers" and "scripts" profilers for --secs seconds. Then it prints every GDScript function's
self and total time per frame, worst first: the same numbers the editor's Profiler tab shows, but from the command line and as text.

  python tools/gdprof.py --port 6007 --start-s 60 --secs 20 --out gdprof_T1.txt  &   (start this first)
  godot --path . --remote-debug tcp://127.0.0.1:6007 --script res://tests/v66draw/probe_draws.gd   (or any row/probe)

Output lines:
  GDPROF-FRAMES n, mean frame / process / physics / script ms
  GDPROF-FN self_ms_per_frame total_ms_per_frame calls_per_frame  file:line:function
Only the profiler is driven: no breakpoints, and nothing is written to the game. Python 3 standard library only.
"""
import argparse
import socket
import struct
import sys
import time


# ---- Godot 4 Variant encoding (core/io/marshalls.cpp), the subset the debugger speaks -------------------------------------------------------------
NIL, BOOL, INT, FLOAT, STRING = 0, 1, 2, 3, 4
VECTOR2, VECTOR2I, RECT2, RECT2I, VECTOR3, VECTOR3I = 5, 6, 7, 8, 9, 10
STRING_NAME, NODE_PATH, RID, OBJECT, CALLABLE, SIGNAL, DICTIONARY, ARRAY = 21, 22, 23, 24, 25, 26, 27, 28
PBYTE, PINT32, PINT64, PF32, PF64, PSTR, PV2, PV3, PCOL, PV4 = 29, 30, 31, 32, 33, 34, 35, 36, 37, 38
FLAG_64 = 1 << 16
PROFILERS = ('servers',)


class R:
    def __init__(self, b):
        self.b = b
        self.i = 0

    def u32(self):
        v = struct.unpack_from('<I', self.b, self.i)[0]
        self.i += 4
        return v

    def i32(self):
        v = struct.unpack_from('<i', self.b, self.i)[0]
        self.i += 4
        return v

    def take(self, n):
        v = self.b[self.i:self.i + n]
        self.i += n
        return v

    def string(self):
        n = self.u32()
        s = self.take(n).decode('utf-8', 'replace')
        self.i += (4 - n % 4) % 4
        return s


def _container_type(r, flags, shift):
    kind = (flags >> shift) & 3
    if kind == 1:
        r.u32()
    elif kind in (2, 3):
        r.string()


def dec(r):
    h = r.u32()
    t = h & 0xFF
    f64 = bool(h & FLAG_64)
    if t == NIL:
        return None
    if t == BOOL:
        return r.u32() != 0
    if t == INT:
        return struct.unpack('<q', r.take(8))[0] if f64 else r.i32()
    if t == FLOAT:
        return struct.unpack('<d', r.take(8))[0] if f64 else struct.unpack('<f', r.take(4))[0]
    if t in (STRING, STRING_NAME, NODE_PATH):
        if t == NODE_PATH:   # new format: name count with the high bit set
            n = r.u32()
            if n & 0x80000000:
                names = n & 0x7FFFFFFF
                subs = r.u32()
                r.u32()
                return '/'.join(r.string() for _ in range(names + subs))
            r.i -= 4
        return r.string()
    if t in (VECTOR2, VECTOR2I, RECT2, RECT2I, VECTOR3, VECTOR3I):
        n = {VECTOR2: 2, VECTOR2I: 2, RECT2: 4, RECT2I: 4, VECTOR3: 3, VECTOR3I: 3}[t]
        w = 8 if (f64 and t in (VECTOR2, RECT2, VECTOR3)) else 4
        r.take(n * w)
        return ('vec', t)
    if t in range(11, 21):   # transforms, colors, quats, planes, aabbs, bases, projections, vector4s: skipped by size
        sizes = {11: 6, 12: 4, 13: 4, 14: 4, 15: 4, 16: 6, 17: 9, 18: 12, 19: 4, 20: 16}
        n = sizes.get(t, 4)
        r.take(n * (8 if f64 and t != 20 else 4))
        return ('val', t)
    if t == RID:
        r.take(8)
        return ('rid',)
    if t == OBJECT:
        if f64:
            r.take(8)
            return ('obj',)
        cls = r.string()
        if cls:
            n = r.u32()
            for _ in range(n):
                r.string()
                dec(r)
        return ('obj', cls)
    if t == DICTIONARY:
        _container_type(r, h, 16)
        _container_type(r, h, 18)
        n = r.u32() & 0x7FFFFFFF
        d = {}
        for _ in range(n):
            k = dec(r)
            d[k if not isinstance(k, list) else str(k)] = dec(r)
        return d
    if t == ARRAY:
        _container_type(r, h, 16)
        n = r.u32() & 0x7FFFFFFF
        return [dec(r) for _ in range(n)]
    if t == PBYTE:
        n = r.u32()
        v = r.take(n)
        r.i += (4 - n % 4) % 4
        return v
    if t in (PINT32, PINT64, PF32, PF64):
        n = r.u32()
        fmt = {PINT32: 'i', PINT64: 'q', PF32: 'f', PF64: 'd'}[t]
        w = struct.calcsize(fmt)
        return list(struct.unpack('<%d%s' % (n, fmt), r.take(n * w)))
    if t == PSTR:
        n = r.u32()
        return [r.string() for _ in range(n)]
    if t in (PV2, PV3, PCOL, PV4):
        n = r.u32()
        k = {PV2: 2, PV3: 3, PCOL: 4, PV4: 4}[t]
        r.take(n * k * (8 if f64 and t != PCOL else 4))
        return ('packed', t, n)
    raise ValueError('variant type %d not handled' % t)


def enc(v):
    if v is None:
        return struct.pack('<I', NIL)
    if isinstance(v, bool):
        return struct.pack('<II', BOOL, 1 if v else 0)
    if isinstance(v, int):
        return struct.pack('<Iq', INT | FLAG_64, v)
    if isinstance(v, float):
        return struct.pack('<Id', FLOAT | FLAG_64, v)
    if isinstance(v, str):
        b = v.encode('utf-8')
        return struct.pack('<II', STRING, len(b)) + b + b'\0' * ((4 - len(b) % 4) % 4)
    if isinstance(v, list):
        return struct.pack('<II', ARRAY, len(v)) + b''.join(enc(x) for x in v)
    raise ValueError(type(v))


def send(c, msg, data):
    p = enc([msg, 1, data])
    c.sendall(struct.pack('<I', len(p)) + p)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', type=int, default=6007)
    ap.add_argument('--start-s', type=float, default=60.0, help='seconds after the game connects before profiling starts')
    ap.add_argument('--secs', type=float, default=20.0, help='seconds profiled')
    ap.add_argument('--top', type=int, default=60)
    ap.add_argument('--out', default='')
    ap.add_argument('--wait-s', type=float, default=600.0, help='how long to wait for the game to connect')
    a = ap.parse_args()
    out = open(a.out, 'w') if a.out else sys.stdout

    def say(s):
        print(s, file=out, flush=True)
        if a.out:
            print(s, flush=True)

    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(('127.0.0.1', a.port))
    srv.listen(1)
    srv.settimeout(a.wait_s)
    say('GDPROF listening on 127.0.0.1:%d (start the game with --remote-debug tcp://127.0.0.1:%d)' % (a.port, a.port))
    c, _ = srv.accept()
    c.settimeout(0.2)
    t_conn = time.time()
    say('GDPROF game connected; profiling from +%.0f s for %.0f s' % (a.start_s, a.secs))
    buf = b''
    sigs = {}
    fn = {}            # sig id -> [calls, self, total]
    frames = []        # (frame, process, physics, script) ms
    state = 'wait'
    t_on = 0.0
    other = {}
    while True:
        now = time.time()
        if state == 'wait' and now - t_conn >= a.start_s:
            for name in PROFILERS:
                send(c, 'profiler:' + name, [True, []])
            state = 'on'
            t_on = now
            say('GDPROF profiling on')
        if state == 'on' and now - t_on >= a.secs:
            for name in PROFILERS:
                send(c, 'profiler:' + name, [False, []])
            state = 'done'
            t_done = now
        if state == 'done' and now - t_done > 1.0:
            break
        try:
            d = c.recv(1 << 20)
            if not d:
                break
            buf += d
        except socket.timeout:
            continue
        except OSError:
            break
        while len(buf) >= 4:
            n = struct.unpack_from('<I', buf)[0]
            if len(buf) < 4 + n:
                break
            pkt = buf[4:4 + n]
            buf = buf[4 + n:]
            try:
                m = dec(R(pkt))
            except Exception as e:
                other['decode-error'] = other.get('decode-error', 0) + 1
                continue
            if not isinstance(m, list) or len(m) < 3:
                continue
            msg, data = m[0], m[2]
            other[msg] = other.get(msg, 0) + 1
            if msg == 'debug_enter':   # a script error stopped the game in the debugger (the editor would wait for a click): go on
                send(c, 'continue', [])
                continue
            if msg == 'servers:function_signature':
                sig = data[0] if len(data) == 1 and isinstance(data[0], list) else data
                for i in range(0, len(sig) - 1, 2):
                    sigs[sig[i + 1]] = sig[i]
            elif msg in ('servers:profile_frame', 'servers:profile_total') and state != 'wait':
                if msg == 'servers:profile_total':
                    continue   # the session total repeats the frames already summed
                try:
                    i = 0
                    i += 1   # frame number
                    ft, pt, ph, pft, st = data[1], data[2], data[3], data[4], data[5]
                    i = 6
                    nserv = data[i]
                    i += 1
                    for _ in range(nserv):
                        i += 1
                        nf = data[i]
                        i += 1 + nf   # nf counts the items (name, time, name, time, ...)
                    i += 1   # (a count that is not the entry count in 4.7: the entries are what follows, 5 values each)
                    while i + 4 < len(data):
                        sid, calls, selft, tot = data[i], data[i + 1], data[i + 2], data[i + 3]
                        e = fn.setdefault(sid, [0, 0.0, 0.0])
                        e[0] += calls
                        e[1] += selft
                        e[2] += tot
                        i += 5
                    frames.append((ft * 1000.0, pt * 1000.0, ph * 1000.0, st * 1000.0))
                except Exception as e:
                    other['frame-parse-error'] = other.get('frame-parse-error', 0) + 1
                    if 'frame-payload' not in other:
                        other['frame-payload'] = repr(data)[:3000]
    c.close()
    nfr = max(1, len(frames))
    if frames:
        m = [sum(x[k] for x in frames) / nfr for k in range(4)]
        say('GDPROF-FRAMES %d frames: mean frame %.2f ms, process %.2f ms, physics %.2f ms, script %.2f ms' % (len(frames), m[0], m[1], m[2], m[3]))
    else:
        say('GDPROF-FRAMES 0 frames (messages seen: %s)' % other)
    rows = sorted(fn.items(), key=lambda kv: -kv[1][1])
    say('GDPROF-FN   self ms/frame  total ms/frame  calls/frame  function   (worst self time first; %d functions)' % len(rows))
    for sid, (calls, selft, tot) in rows[:a.top]:
        say('GDPROF-FN %10.3f %14.3f %12.1f  %s' % (selft * 1000.0 / nfr, tot * 1000.0 / nfr, calls / nfr, sigs.get(sid, '#%s' % sid)))
    rows2 = sorted(fn.items(), key=lambda kv: -kv[1][2])
    say('GDPROF-TOTAL (worst total time first, callees included)')
    for sid, (calls, selft, tot) in rows2[:a.top]:
        say('GDPROF-TOTAL %10.3f ms/frame  %s' % (tot * 1000.0 / nfr, sigs.get(sid, '#%s' % sid)))
    say('GDPROF messages: %s' % {k: v for k, v in other.items() if not k.startswith('output')})


if __name__ == '__main__':
    main()
