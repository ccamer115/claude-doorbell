# CRV17C F9: force_off() of the folded flight switches was ignored (Claude2, cloud, 13 Dec 2026)
Fiction: a video game.

## Finding: confirmed, wider than reported
`boost.gd` flag() returns `FOLDED[name]` (the Step 6d fold, always true) before it looks at `_flags`. `force_off()` (the OLDMODEL put-back) writes `_flags["boost_v69"] = false`, so it never took effect. The same pattern is in **stallflight.gd** and **rolltakeoff.gd** (rolltakeoff + rollland). Other folded modules (s4fix, flightctl, bfflight loader, freefall) already use `FOLDED.has(name) and not _flags.has(name)`.

Measured, red run (fix off): force_off() then flag() = **true** for all 4 switches; boost.on() and rolltakeoff.on() stay true after stallflight.force_off().

Note: nothing in this tree (base 8d973774 + flyhitch + CRV17/CRV17B commits) calls these three force_off() functions yet, so in today's game the fix changes nothing you can see. It matters as soon as an OLDMODEL put-back (or a gauge) calls them.

## Fix (switch foldforce_v70, default ON in data/v70/crv17b_c2.json)
In each of the 3 flag() functions, the fold now applies only when `_flags` has no entry for the name **or** foldforce_v70 is off. `_flags` gets an entry only from force_off(), because folded names skip the env/data read. So the normal path does not read the switch, and no extra work runs each frame. reset() clears `_flags`, which brings the fold back.

## Checks
- Gauge `tests/v70foldforce/g_foldforce.gd` (headless --script): **PASS 0 bad** (gauge_on.log). It checks that force_off() turns each of the 4 switches off, that reset() turns them back on, and that stallflight.force_off() also turns off boost.on() and rolltakeoff.on().
- Red `REACH_FOLDFORCE_V70=off`: **FAIL 5 bad**, rc 1 (gauge_red_off.log).
- Parse: 0 script errors in either run.

## Apply
`git apply foldforce_v70.diff` on d6463108 (= 8d973774 + flyhitch + CRV17 13/14/15 + CRV17B 00/11/14/15). The diff touches only the 3 flag() functions, one line of the flags json and the new test. It doesn't touch net.json, world.gd or the bats (F1-F4).
