---
id: ENGOFFCLEAR (Costa 15 Dec 02:04Z, CRV17C/QUEUE_NEXT/in/COSTA_ENGINEOFF_PROMPT_0204Z.md)
from: Claude2 (cloud)
status: DONE
base: 11273cdc + v6 + REVIEW_STACK v7a (REVIEW_STACK_v7a_on_11273cdc_v6.diff); engoff files are unchanged since v6, so it applies on v6 too
---
# engoffclear_v70 ON: the "ENGINES OFF · SPACE to restart" note clears on exit, Z, seat or vehicle switch, death or a destroyed craft

## Diagnosis
- Who sets it: fps/v70/engoff/engoff.gd tick() draws the ring and note (one static CanvasLayer, engoff_ring.gd) on every engine-off tick, and also
  writes the same text into the craft's flight_message (the HUD details line, hud.gd:270).
- Who clears it: ONLY tick(), on the Space restart (or a tick with no Ctrl hold). tick() runs only from flight_model.gd while
  FlightHover.flies(c) (seated pilot, hover craft, not plane mode). So every way out stops the ticks with the note still drawn:
  get out (E), Z into FLIGHT while seated, a seat or vehicle switch (the pilot seat empties), death/respawn, and a destroyed or crashed craft
  (the crash manager drives it, so flight_model stops). The note then stays on screen for good.
- The engine-off state itself dropped correctly (5 physics frames with no tick), but flight_message kept the off text, so a re-boarded craft with
  running engines still showed ENGINES OFF in the HUD line.
- Costa's case (likely; not reproduced on his machine): landing the Drawbridge means holding Ctrl (lower) on the ground. After hold_s (2 s in data)
  the engines shut off with the note, and getting out (or Z) left it stuck.
- Landing and staying seated: the note stays while the engines are off (correct: Space restarts them). Gauge row EC7.

## Fix (switch engoffclear_v70, data/v70/engoffclear.json, reader fps/v70/engoffclear/engoffclear.gd, ON)
- engoff._show feeds the ring with the craft every tick. The ring's own _process clears itself when no tick has fed it for grace_s (0.25 s of
  render time), or when its craft is freed, queued for deletion, out of the tree, or unmanned. It also swaps the off text in flight_message for
  "Space · take off". When the engine-off state drops, _st does the same flight_message fix.
- Pause: the ring pauses with the game, so a pause does not clear a seated pilot's note through the ring.
- PLAY_SAFE: `set "REACH_ENGOFFCLEAR_V70=off"` (PLAY_SAFE_11273cdc_v7_eoc.bat = the v7 bat + this line).

## Checks
- Gauge tests/v70engoffclear/run.sh drives the real engoff.tick() on a stand-in craft. ON: 10/10 rows (EC0 shut off, EC1 Space, EC2 exit,
  EC3 Z, EC4 seat/vehicle switch, EC5 destroyed, EC6 death/respawn, EC7 landed+seated keeps it, EC8 pause, EC9 re-board message).
  Red (-- red): EC2-EC6 and EC9 FAIL (the note stays stuck).
- Gates on v7a + this: swreg, hdr (212), swdoc, readers, gaugecov 226, u5scan, growscan, deadcode GREEN; covmap GREEN 246, playsafe GREEN 239 (engoffclear OK).
- NOT run: the full-game real-input probe tests/v70engoff/ri_engoff.gd. On the cloud rig the stand-in Pelican has 0 gear feet and never
  seats. A PC row is owed: ri_engoff PASS with engoffclear on, plus a manual Drawbridge land, Ctrl-off, E-out check.

## Interplay
- enginehold_v67 (s4fix lift_held -> load_value on the pad): no prompt and no engoff state. engoff _off_tick sets load 0; unchanged.
- crashbake_v66 / crash mgr: a crashed craft leaves flight_model, so the ticks stop and the note clears (EC5-type). deadstick/airdmg write their
  own flight_message, and the fix only replaces the exact off text.
- gearlow_v70: legs only (auto-retract floor), no prompt. engoff's grounded() reads gear rays/contacts, not the leg pose, so there is no interplay.

## Finding, not fixed
- Pausing (Esc) with the engines off turns them back on. engoff drops its state after > 5 physics frames without a tick, and physics frames
  still count while paused (gauge EC8 shows engines off=false after a 60-frame pause, with or without this switch). The note matches, so nothing
  sticks. If Costa wants engines to stay off across a pause, that is a small engoff change (a pause-aware tick count): proposed as a follow-up.

## Where it is (CRV17C/QUEUE_NEXT/ENGOFFCLEAR/)
- ENGOFFCLEAR_on_11273cdc_v7a.diff (git apply --check clean on 11273cdc+v6+v7a; swreg/docs hunks are on v7a's register), PLAY_SAFE_line.txt,
  PLAY_SAFE_11273cdc_v7_eoc.bat (= v7 bat + the line), logs/, SHA256.txt.
