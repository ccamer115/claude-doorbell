#!/usr/bin/env python3
"""V69 HOVERWEIGHT patcher. Usage: patch_hoverweight_v69.py <game tree root> [--revert] [--check]
Insert-only, anchored, idempotent. 3 lines in fps/v66/bfflight/flight.gd (heli_tick), 1 in fps/v66/enginedmg/engines.gd (_hover_post).
Copy files/ over the tree first. --revert removes exactly the inserted lines (byte-identical to before)."""
import sys, pathlib
TAG = "# V69 HOVERWEIGHT (hoverweight_v69)"
HWL = 'load("res://fps/v69/hoverweight/hoverweight.gd")'
EDITS = {
 "fps/v66/bfflight/flight.gd": [
  ("before", "\tc.pitch_velocity = move_toward(float(c.pitch_velocity), want_pitch, pitch_rate / resp * dt)",
   "\tvar hw69_prev := Vector3(float(c.pitch_velocity), float(c.yaw_velocity), float(c.roll_velocity))   " + TAG + ": the rates before this tick's easing"),
  ("after", "\tc.yaw_velocity = FC.yaw_vel(c, s, yaw_rate, dt) if fc else ",
   "\tif fc and " + HWL + ".active(c): " + HWL + ".rates(c, s, cmd, dt, hw69_prev)   " + TAG + ": each rate builds at the craft's own slow acceleration"),
  ("before", "\tif on_gear and v.y < 0.0:",
   "\tif fc and " + HWL + ".active(c): v = " + HWL + ".velocity(c, s, c.velocity, dt, col_in, cmd)   " + TAG + ": the Crash Lab hover model replaces the lift, drag and height hold above"),
 ],
 "fps/v66/enginedmg/engines.gd": [
  ("before", "\tc.velocity = c.velocity + acc * dt",
   "\tif " + HWL + ".active(c): acc = Vector3.ZERO   " + TAG + ": the heavy hover takes the engines' share into its own lift (no second push here)"),
 ],
}
def main():
    root = pathlib.Path(sys.argv[1]); revert = "--revert" in sys.argv; check = "--check" in sys.argv
    ok = True
    for rel, edits in EDITS.items():
        p = root / rel; raw = p.read_bytes(); nl = "\r\n" if b"\r\n" in raw else "\n"
        lines = raw.decode("utf-8").split(nl)
        have = sum(1 for l in lines if TAG in l)
        if revert:
            lines = [l for l in lines if TAG not in l]
            print(f"{rel}: removed {have} line(s)")
        elif have == len(edits):
            print(f"{rel}: already patched ({have})")
            continue
        elif have:
            print(f"{rel}: PARTIAL patch ({have} of {len(edits)}): revert first"); ok = False; continue
        else:
            for mode, anchor, new in edits:
                idx = [i for i, l in enumerate(lines) if l.startswith(anchor)]
                if len(idx) != 1:
                    print(f"{rel}: anchor found {len(idx)} times (need 1): {anchor[:70]!r}"); ok = False; break
                lines.insert(idx[0] + (1 if mode == "after" else 0), new)
            else:
                print(f"{rel}: {len(edits)} line(s) inserted")
        if ok and not check:
            p.write_bytes(nl.join(lines).encode("utf-8"))
    sys.exit(0 if ok else 1)
main()
