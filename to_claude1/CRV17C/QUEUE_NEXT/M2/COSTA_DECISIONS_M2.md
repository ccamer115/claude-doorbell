# Decisions for Costa (15 Dec): 9 items, tap Approve or Deny
Nothing below has been applied. Each item is ready as a diff or a list and lands only on your OK (rule 14).
★ = our recommendation.

---
## 1. Drawbridge C12 model (drbc12_v69): make it the live Drawbridge?
★ **Approve, after your PC host check looks right.**
- Why: it's Astra's C12, and your 5 notes on it (cockpit view, one pane, gear bounce, rear turret, aft bay) are already built in. Only the main switch is off.
- If Approved: the C12 replaces the D77 in every game. PLAY_SAFE gets `REACH_DRBC12_V69=off` (which brings back the D77). The ON diff is ready and lands as soon as your host check passes.
- If Denied: it stays off, and the D77 stays the Drawbridge.
- Known gap: Marines don't take the rear gunner seat yet.

## 2. Crossbow model swap (ffx02_crossbow_merge_v66 + ffx02_crossbow_fx_v66): swap to the new Crossbow?
★ **Approve, if the PC look + boarding row passes** (spawn, orbit clip, 3 seat enters and exits, walk around the hull).
- Why: it's the same craft as one merged model, about 12 draw calls instead of 51, plus the engine effects row.
- If Approved: both switches go ON together, with PLAY_SAFE off lines. The diff is ready (`W6 ..._ON_on_cdd5b0f4_HELD.diff`).
- If Denied: both flags and the old model rows are removed on Wed 16 Dec. The live Falcon-based Crossbow stays.

## 3. Remove the Squad Return code (squadreturn_v70, I7)
★ **Approve.**
- Why: you said no to it on 14 Dec; Squad Hold replaced it. It has been off since PC main 11273cdc, and its tick is still called (and does nothing) on every squad update.
- If Approved: 10 files, -249 lines, and the PLAY_SAFE line goes. A guard stops the flag coming back. Gates are unchanged. Diff: `QUEUE_NEXT/I7_SQUADRETURN_DELETE/`.
- If Denied: it stays off and is marked "REMOVE by Mon 28 Dec".

## 4. Expired switches (J5 EXPIRED list, 758 entries)
★ **Approve the plan**:
- extend 79 to 9 Jan with a reason;
- fold 621 into always-on code over the coming batches;
- remove 58 dead test arms.
- Why: the code review counts expired switches against us. The register gate now catches any new expiry.
- If Approved: we work through it batch by batch, and each batch gets its own diff, gates and goldens.
- If Denied: the gate keeps all 758 on a baseline, and the review score stays where it is.

## 5. Fold the always-ON switches (J5 fold plan, 980 switches in 21 batches)
★ **Approve in stages:**
- B01 now: 17 switches that are already hard-coded ON, so their data key is dead text.
- B02–B13 this week: 402 switches off the demo path or one step from it.
- B14–B21 and the 256 "HOLD" switches after 26 Dec. HOLD switches stay switchable on demo night because PLAY_SAFE turns them off.
- Why: fewer switches means simpler code and a better review score. A fold changes no behaviour, because these switches are already ON everywhere, and the goldens must show zero moves.
- If Denied: nothing folds. All 1,027 switches stay.

## 6. Test "sabotage" switches inside game code (J5 CONTROL arms, 127 reads)
★ **Approve:**
- Move 96 behind a dev-only check, so a shipped build ignores them unless REACH_DEV_CONTROLS=on.
- Put 31 that no test uses on the removal list.
- Why: today a player's environment could switch on a planted test defect. Reviewers flag this.
- If Approved: tests still use them; players can't.
- If Denied: they stay as they are.

## 7. Demo build clean-up (J7 lists)
★ **Approve all three:**
- (a) Strip the Windows user-profile path out of 957 lines in 102 shipped data files. These are mostly "where this art came from" notes. They become a placeholder.
- (b) Move 24 leftover files from the repo root (old logs, a 3 MB stats file, job notes, V65 launchers) into an archive folder. `maps/` stays.
- (c) Change the game's version id from "58.0.0+V68" to V70. It shows in the heartbeat and in the LAN version check.
- Why: the code review sees all of these, and (a) ships your username to players.
- If Approved: three small diffs with no gameplay change. Note that (c) means the PC and laptop must run the same build to join.
- If Denied: lists only. The new V70 demo export preset is already in J7 either way.

## 8. Two lab tests for features that never landed (K2)
★ **Approve retiring them**, unless you want shellopen/gscrape (the E2 walk-in shell cut and dropship ground scrape) brought over from the laptop.
- Why: both features exist only on the laptop. Their two lab tests now say NOTRUN instead of crashing. Note that crash cover inside an E2 needs shellopen, and that switch is off anyway.
- If Approved: the 2 labs and 4 test rows go on the removal list.
- If Denied: we port shellopen + gscrape from the laptop instead, which is a bigger job.

## 9. Fold batch 1 now (K5 B01: 17 flight switches) + clean 9 dead PLAY_SAFE lines
★ **Approve.**
- What: 17 flight switches (Bonfire heli/jet/speed, jet stall, flight control, freefall, boost, roll takeoff/land, stall flight, and similar) have been hard-coded ON since the 12 Dec fold. Their data keys and off switches are dead text.
- Proof that nothing changes: a new test finds every one of the 17 still ON even with its off switch set (17/17), and its red control fails 17/17. boot_world, flight_tape, soldier_trace and wave_schedule are byte-identical, and all gates are green.
- Finding: 9 of PLAY_SAFE's "=off" flight lines have done nothing since the 12 Dec fold, so PLAY_SAFE can no longer turn those flight features off. A cleaned bat that drops all 17 dead lines is proposed beside the diff (`QUEUE_NEXT/K5/PLAY_SAFE_11273cdc_v7c_minus_B01.bat`).
- If Approved: 17 switches fewer, and PLAY_SAFE stops pretending. No gameplay change. Diff: `QUEUE_NEXT/K5/` (not applied).
- If Denied: the keys stay as dead text, and the 9 bat lines stay in (still doing nothing).
