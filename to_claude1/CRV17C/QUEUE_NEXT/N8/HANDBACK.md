# N8 bodyguard_v70 — HANDBACK (Claude2 cloud thread "Clear red items", REFILL24 N8). Fiction: a video game.

Base: v7c d75ba7e0 (PC main 11273cdc + REVIEW_STACK v6v7c). Commit on /root/w/n8: 0c5cc178 (not pushed).
Diff: N8_on_v7c.diff = `git diff d75ba7e0 HEAD --binary`, sha256 74126b6b01cb27d9fdabde8625fafe4f35397c841eaacd6332f2f4ba1cc25c93.
Files (only these): data/v70/bodyguard.json, fps/v70/bodyguard/bodyguard.gd, fps/v67/net/world.gd, fps/v70/remotewatch/remotewatch.gd,
tests/v70bodyguard/{g_bodyguard.gd,run.sh}, data/v70/swreg.json (+1 entry), docs/v70_coverage.md (covmap write), docs/v70_switches.md (swdoc write).

## What
Switch bodyguard_v70, default ON (data/v70/bodyguard.json); env REACH_BODYGUARD_V70=on|off wins (SwReadV70.flag, guard: missing/corrupt data = ON).
OFF = exactly the old code: every hook is `if BodyGuardV70.on() and BodyGuardV70.gone(...)` placed before the old line, or a ternary whose off branch is the old expression.

Line refs on v7c (item said ~:561, ~:470-490, ~:1538/:1566/:1616; real lines on d75ba7e0 were :561, :471-475, :1542, :1570, :1620). After the commit:
- world.gd:20  const BodyGuardV70 preload.
- world.gd:566 `_host_tick`: freed remote body skipped BEFORE `var body: CharacterBody3D = r.body` (old :561).
- world.gd:473 `_rejoin`: freed held body -> `_add_remote(pid)` (fresh body); the hold is left for its own grace timer, which already frees the net id / sends T_DESPAWN. No recursion: `_held_for` is false for a freed body.
- world.gd:1549 `_host_hit` damage source: the claim's origin `c.o` when the body is gone (old :1542).
- world.gd:1577 `_o2_check`, :1629 `_hit_check`: no host record and no body -> refused "no body" (old :1570, :1620).
- EXTRA (found by the gauge, same bug class): world.gd:366 `_on_peer_left` `var body: Node = r.body` (old :365) -> null when freed; and
  fps/v70/remotewatch/remotewatch.gd:67,:73 `sync`: `b is Node3D` on a freed body is itself a SCRIPT ERROR ("Left operand of 'is' is a previously
  freed instance") -> skipped first. Without this, a held body freed during grace errors in the watch sync every host tick (desert, remotewatch ON),
  and the world.gd guard alone would not cover the item's "free a held body during grace" case.
- Note: on the REAL rejoin path `_add_remote` -> `_held_for` already checks is_instance_valid(held.body), so `_rejoin` only sees a freed body if called
  some other way; the _rejoin guard is defence in depth (BG4 calls `_rejoin` directly via a subclass that records `_add_remote`).

## Gauge: tests/v70bodyguard/run.sh (GODOT=<godot> tests/v70bodyguard/run.sh) -> exit 0 only if ON passes with 0 SCRIPT ERROR lines and red fails
ON (REACH_BODYGUARD_V70=on):
```
BGROW BG1    ok    peer 2's body freed, peer 3 alive: peer 3 ran 1 of 1 input this tick
BGROW BG2    ok    held body freed in grace, watch on: peer 3 ran 2 of 2 inputs, watched true
BGROW BG3    ok    peer 2 (freed body) dropped: still in remotes false, hold body null
BODYGUARD host: Alex back, but the held body was freed: a new body
BGROW BG4    ok    held body freed in grace, Alex back as peer 6: fresh body via _add_remote [6], took the freed hold false
BGROW BG5    ok    no host record, body freed: _hit_check 'no body', _o2_check 'no body'
BGROW BG6    ok    host record, body freed: claim 'applied', soldier took 20 from (0.0, 1.5, 0.0)
BODYGUARD PASS bad=0 mode=on stats={ "tick_skip": 1, "watch_skip": 1, "left_freed": 1, "rejoin_fresh": 1, "hit_nobody": 3 }
```
(0 SCRIPT ERROR lines in the ON run.)
RED (REACH_BODYGUARD_V70=off):
```
SCRIPT ERROR: Trying to assign invalid previously freed instance.   at: _host_tick (world.gd:568)
BGROW BG1    FAIL  peer 2's body freed, peer 3 alive: peer 3 ran 0 of 1 input this tick
SCRIPT ERROR: Left operand of 'is' is a previously freed instance.  at: sync (remotewatch.gd:75)
BGROW BG2    FAIL  held body freed in grace, watch on: peer 3 ran 1 of 2 inputs, watched false
SCRIPT ERROR: Trying to assign invalid previously freed instance.   at: _on_peer_left (world.gd:366)
BGROW BG3    FAIL  peer 2 (freed body) dropped: still in remotes true, hold []
SCRIPT ERROR: Trying to assign invalid previously freed instance.   at: _rejoin (world.gd:480)
BGROW BG4    FAIL  held body freed in grace, Alex back as peer 6: fresh body via _add_remote [], took the freed hold false
SCRIPT ERROR: Trying to cast a freed object.                        at: _hit_check (world.gd:1631) / _o2_check (world.gd:1579)
BGROW BG5    FAIL  no host record, body freed: _hit_check '', _o2_check ''     <- '' = "good": the old code would ACCEPT the claim
SCRIPT ERROR: Trying to cast a freed object.                        at: <anonymous lambda> (world.gd:1549)
BGROW BG6    FAIL  host record, body freed: claim 'applied', soldier took 0 from (inf, inf, inf)   <- counted applied, no damage
BODYGUARD FAIL bad=6 mode=off
BODYGUARD GAUGE GREEN
```
Neighbour gauges re-run on this tree: v70heldtoken PASS, v70headclaim PASS, v70cmdbudget PASS, v70joinhit PASS (its 176 client_world.gd:143
SCRIPT ERRORs are identical on plain v7c), v70remotewatch FAIL WALK = identical on plain v7c (pre-existing, not from N8).

## Gates (on /root/w/n8 after the commit)
swreg check GREEN; exledger check GREEN (511, 0 flagged); covmap write (added the bodyguard rows) + check GREEN (290 switches, 0 red);
gaugecov PASS 0 rows; comdrift PASS 0 rows; u5scan GREEN; growscan GREEN (0 new); warnscan gate GREEN (0 new); lint_skip TESTSKIP PASS;
swdoc write + check GREEN with --playsafe PLAY_SAFE_11273cdc_v7c_N8.bat (= N1's bat + the N8 line); hdr check GREEN (0 of 258 stale; only bodyguard.gd written);
dupkeys RED with exactly the 2 known v7c rows (values.pool_max hotalloc/longrun, values.wait_s autorejoin) — none added (bodyguard.json has no values).
Note: docs/v70_switches.md diff also flips hovercamlock_v70 MISSING -> off line, because the base bat given (N1's) already carries that line; and the
"PLAY_SAFE input" name is PLAY_SAFE_11273cdc_v7c_N8.bat. Re-run swdoc write with the final merged bat at cut time.

## PLAY_SAFE
PLAY_SAFE_N8_lines.txt: `set "REACH_BODYGUARD_V70=off"` (after REACH_AUTOREJOIN_V70).

## Owed
- PC/LAN row: a 2-machine LAN night with a joiner whose body is freed mid-game (e.g. a vehicle/teardown path) and a drop + rejoin inside grace_s on the
  desert with remotewatch ON: no SCRIPT ERROR in play_last.log, joiners keep moving, rejoin gives a body. Not run (cloud has no second machine).
- Not covered (out of item scope, noted): world.gd :547-550 death respawn path still casts r.body without a check; vehnet.release_peer already checks.
- Rig: the j4 gitignored rig files were copied into /root/w/n8 (tests/golden/_scratch outputs skipped) and imported; import also wrote untracked *.uid files (not committed).
