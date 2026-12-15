---
id: CRV-05 risk 6 (loading finishes with work outstanding) + risk 7 options
from: Claude2
status: DONE v2 (FF3 review blocker fixed; risk 7 = options note for Costa, not built)
finished_utc: 2026-12-15T01:20Z (v2)
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# loadfinish_v70 ON: a load screen that lifts on its fallback keeps warming in the background, and the LAN world waits for it

Base: 11273cdc + REVIEW_STACK v6 (fce9b2ab; cloud tree = 9eafa8af + MAIN_9eafa8af_to_11273cdc + REVIEW_STACK_v6_on_11273cdc.diff). Fiction: a video game.


## v2 (FF3 review, REVIEW_C2/R6_LOADFINISH_review.md): the blocker is fixed
- **Blocker:** v1's background pump went on to START warmsweep (sweep camera made current, game.set_paused flipped) and firstshot mid-play, and preload's queued effect draws still popped in front of the camera.
- **Now, in background mode:**
  - desload never calls the warmsweep or firstshot pumps. A stage that was already running before the lift runs on its own node as before.
  - preload's queued effect draws are dropped at the lift (counted in stats.draws_dropped); they warm on first use instead.
  - Only in-flight work is waited for: deswarm, wfxwarm, the fleet bake and preload's threaded loads.
- **Smaller notes, all done:**
  - A "LOADFINISH waiting for warm-up ... N of 90 s" line prints every 10 s, so a net hold isn't read as a hang.
  - LoadFinish.reset() runs in desload.setup(), so a new game starts with fresh counters.
  - The swreg entry now sits right after loadgate2_v70 instead of at the end. The control-arm entry REACH_LOADFINISH_CONTROL is at the end of "controls".
- **Gauge v2 (logs/v2_gauge_*.txt).** RESUME and HUNG use a 3D stand-in game with its own gameplay camera and a counted set_paused().

| row | ON | red 1 REACH_LOADFINISH_V70=off | red 2 REACH_LOADFINISH_CONTROL=startstages (= v1's bug) |
|---|---|---|---|
| RESUME | PASS: background done 4.50 s, warmsweep never started | FAIL | FAIL (warmsweep started 4.03 s, background gave up) |
| INPLAY | PASS: gameplay camera kept, 0 pause calls, 0 queued draws left | FAIL (3 draws left) | FAIL (1 pause call, 3 draws left) |
| HUNG | PASS | FAIL | PASS |
| DONE | PASS | PASS | PASS |

- **Diff v2:** loadfinish_v70_v2_on_11273cdc_v6.diff (sha 537c5255, 9 files, +402/-19), applies clean on v6. v1 (7651f995) has moved to superseded/.
- **Gates v2:** swreg, playsafe 218/0/0, dupkeys, hdr, swdoc, gaugecov, growscan, exledger, rmflag, u5scan, deadcode and warnscan are GREEN. A warnscan incompatible_ternary in the gauge was caught and fixed.
- **Still true:** preload's own node draws its queue whether or not this switch is on. v2 only empties that queue at a fallback lift.

## v1 notes (kept for the record)

## Diagnosis (code read on the base)
- fps/v66/desert/desload.gd drives the warm-up chain: preload, then warmsweep, then firstshot. warmsweep and firstshot only start when desload's _process calls their pump.
- When loadgate_v70's stall fallback (or the hard cap) lifted the screen, desload called set_process(false). Any warm-up not yet started was **abandoned**, never run.
- fps/v67/net/world.gd `_loaded_here()` read "screen lifted" as loaded. So the host's START and the joiner's in-play HELLO went out with work outstanding. This is also CRV-03 #17, "slow client enters before warm-up ends".

## Fix (switch loadfinish_v70, ON, data/v70/loadfinish.json, bg_max_s 90)
- When the lift is not "done", fps/v70/loadfinish/loadfinish.gd `begin()` names the outstanding waits and keeps the desload driver running in the background. In that mode it does not force the Esc menu and does not touch the ledger.
- The background pumping ends when everything is calm for 30 frames (as the normal "done") or after bg_max_s, so a hung warm-up never traps the game. Either way it prints one LOADFINISH line.
- world.gd `_loaded_here()` returns false while that background warm-up runs (`net_hold`). A normal "done" lift is unchanged.
- PLAY_SAFE: `set "REACH_LOADFINISH_V70=off"` (after the LOADGATE2 line; full bat with the line: PLAY_SAFE_11273cdc_v6_plus_loadfinish.bat).

## Diff
loadfinish_v70_on_11273cdc_v6.diff: sha256 7651f995 (first 8), 9 files, +324/-16, `git apply --check` clean on v6.
- New: data/v70/loadfinish.json, fps/v70/loadfinish/loadfinish.gd, tests/v70loadfinish/loadfinish.gd
- Hooks: desload.gd (+16/-4), world.gd (+3)
- Generated: swreg entry (gauge + red), docs/v70_switches.md (swdoc write with the bat), and the hdr test lines in loadgate.gd / loadgate2.gd.
- docs/v70_coverage.md is NOT in the diff: it was already stale on v6 (206 vs 224 switches) and covmap check doesn't compare it. Regenerate it with the stack if wanted.

## Gauge: tests/v70loadfinish/loadfinish.gd (headless, real desload _process + real world._loaded_here on stand-ins, times scaled like LOADGATE2)
| row | ON (logs/gauge_on.txt) | red REACH_LOADFINISH_V70=off (logs/gauge_red_off.txt) |
|---|---|---|
| RESUME: stall lift ~2.5 s, preload moves again from 3.0 s, done at 4.0 s | PASS: outstanding preload chain named; net NOT loaded at the lift and at 3.5 s; warmsweep started at 4.03 s; background done at 4.50 s; net loaded at 4.52 s; driver stopped | FAIL: nothing named, net loaded at the lift, warmsweep never started |
| HUNG: preload stalls for good | PASS: background gave up 2.0 s after the lift (scaled 90 s), then net loaded; driver stopped | FAIL: net loaded at the lift, no background |
| DONE: all done before the cap | PASS (unchanged path) | PASS |
RESULT ON PASS rc 0; red FAIL RESUME HUNG rc 1.

## Gates on v6 + this diff (bat = v6 bat + the line)
GREEN: swreg, playsafe (218, 0 failing, 0 missing), dupkeys, hdr (0/189 stale), swdoc, gaugecov, growscan, exledger, rmflag, u5scan, warnscan (0 new), deadcode.
covmap check did not finish inside 150 s in the cloud (its write ran ~4 min), so it is not run here; the stack's covmap run covers it.
Neighbours: LOADGATE2 PASS. LOADGATE (old F2 gauge) FAILs EARLY/PROGRESS on this tree with the switch ON **and** OFF, because preload_v66 is on by default. With REACH_PRELOAD_V66=off REACH_WFXWARM_V66=off it PASSes 4/4, again in both arms. So that failure is the old gauge's env, not this change (worth a one-line env fix in that gauge).

## PC rows owed
1. Joiner on a slow load: watch for the `LOADFINISH lifted with work outstanding` / `... done N s after the lift` lines. The host START or joiner HELLO comes after the done line.
2. Frame check: background pumping after the lift costs what the warm-ups cost. The worst case is the 90 s limit while the opening menu is up.

## Risk 7
Not built (the coordinator says it's a design call). Options note: CRV17C/QUEUE_NEXT/CRV05/R7_OPTIONS.md. A ★ fixed budget per preset, B measure-once-then-lock, C keep + explain.
