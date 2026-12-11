"""TANKFOLLOW_V68 hooks into fps/v58/crew_v58.gd (3 hooks + 1 const). Fiction: a video game.
usage: python -I patch_tankfollow_v68.py <source> [--check|--apply|--revert]
--check: report each hook (present / anchor found / BAD). --apply: copy tree/ is done by the caller (APPLY.md); this adds the hooks, idempotent.
--revert: takes the hooks out again (byte-exact V68 file)."""
import sys, os, hashlib

REL = "fps/v58/crew_v58.gd"
TAG = "# V68 TANKFOLLOW"
HOOKS = [
    ("const",
     'const MoveNoise := preload("res://fps/v67/movenoise/movenoise.gd")   # V67S4b NOISE (movenoise_v67)\n',
     None,
     'const TankFollow := preload("res://fps/v68/tankfollow/tankfollow.gd")   # V68 TANKFOLLOW (tankfollow_v68): AI hulls follow their orders without stalling (off: every call hands back what it got)\n'),
    ("settle",
     "func _think(c: Dictionary) -> void:\n",
     None,
     "\tTankFollow.settle(self, c)   # V68 TANKFOLLOW: an order whose point is closed on the grid counts as reached at the path's end (off: nothing)\n"),
    ("watch",
     "\tc.path_i = i\n\tvar wp: Vector3 = path[i]\n",
     "before",
     "\ti = TankFollow.watch(c, path, i, v, dt)   # V68 TANKFOLLOW: a waypoint not closed on in orbit_s is passed (off: i)\n"),
    ("pivot",
     '\tcmd = {"move": Vector2(steer, -thr), "rise": false}\n\t# stuck: throttle up and hardly moving\n\tif speed < 0.8:\n',
     "replace",
     '\tvar tf_piv: bool = TankFollow.pivot(self, c, v, ang2, dist, speed, dt)   # V68 TANKFOLLOW: waypoint inside the turning circle: brake and turn on the spot (off: false)\n'
     '\tif tf_piv:   # V68 TANKFOLLOW\n'
     '\t\tthr = 0.0   # V68 TANKFOLLOW\n'
     '\t\tsteer = signf(ang2)   # V68 TANKFOLLOW: full lock toward the waypoint\n'
     '\tcmd = {"move": Vector2(steer, -thr), "rise": tf_piv}   # V68 TANKFOLLOW: rise = the hover brake while pivoting (off: false)\n'
     '\t# stuck: throttle up and hardly moving\n'
     '\tif speed < 0.8 and not tf_piv:   # V68 TANKFOLLOW: no reverse-out while pivoting (off: tf_piv false)\n'),
]


def main():
    src = sys.argv[1]
    mode = (sys.argv[2] if len(sys.argv) > 2 else "--check")
    p = os.path.join(src, REL)
    t = open(p, encoding="utf-8", newline="").read()
    bad = 0
    if mode == "--revert":
        for name, anchor, how, text in HOOKS:
            if how == "replace":
                if text in t:
                    t = t.replace(text, anchor, 1)
            elif text in t:
                t = t.replace(text, "", 1)
        open(p, "w", encoding="utf-8", newline="").write(t)
        print("TANKFOLLOW-REVERT: done, tags left %d, sha %s" % (t.count(TAG), hashlib.sha256(t.encode()).hexdigest()[:16]))
        return 0
    for name, anchor, how, text in HOOKS:
        if text in t:
            print("OK   %-7s present" % name)
            continue
        n = t.count(anchor)
        if n != 1:
            print("BAD  %-7s anchor found %d times" % (name, n)); bad += 1
            continue
        if mode != "--apply":
            print("OK   %-7s anchor found (not applied)" % name)
            continue
        if how == "replace":
            t = t.replace(anchor, text, 1)
        elif how == "before":
            t = t.replace(anchor, text + anchor, 1)
        else:
            t = t.replace(anchor, anchor + text, 1)
        print("OK   %-7s applied" % name)
    if mode == "--apply" and bad == 0:
        open(p, "w", encoding="utf-8", newline="").write(t)
    print("TANKFOLLOW-%s: %s (%d of %d hooks, %d BAD) sha %s" % ("APPLY" if mode == "--apply" else "CHECK", "PASS" if bad == 0 else "FAIL",
          len(HOOKS) - bad, len(HOOKS), bad, hashlib.sha256(t.encode()).hexdigest()[:16]))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
