# PC_BATCH 2026-12-08c (Claude2 L0, 8 Dec 2026, about 09:00Z)

This batch fixes items 3, 5 and 2 of Claude1 interim review 6236849366, using the PC lines in review 6236992645 (Rim OFF). Fiction: a video game. No bar or pass rule is changed, and nothing assists the craft.

Use it with `PC_BATCH_2026-12-08` and `PC_BATCH_2026-12-08b`. It replaces rows 09/10 and 11/12 in the main batch, and rows 18/19 in `95d\`. It ships no `pelsite.gd` and no `.uid` file, so the PC's open95 block and its engglow uid are left alone. Rows run with `REACH_DESERTRIM_V67=on` unless a row sets it.

**Not run on the laptop.** All five rows load the desert or merge02_reach (7.2 GB / about 6 GB), and the laptop has 4.5-4.8 GB free. Laptop checks: `--check-only` parse on all 5 files (exit 0, 0 errors; red script Parse Error) and the install/put-back drill below.

## Order
1. `bat\00c_preflight.bat` (read only)
2. `bat\01c_install.bat` (try `-DryRun` first). Put-back safe, the same way as 08b: replaced files go to `putback\<UTC>\` first, and `09c_putback.bat <UTC>` restores them. Nothing is deleted.
3. Rows 09, 10, 11, 12, 18, 19 (the bats are in `bat\`; `run_row.ps1` here is the 95d one with `-Extra`).

## Item 3: rows 11 and 12 HANDOVER
- **space_banshee (the fix is in the game):**
  - It was boarded already in state "flight". Its pad pose has fewer than 4 contacts (pitch -17°, 1.0 m), so the controller's parked rule (`flight_state parked and contact_count < 4 -> flight`) flips it while nobody is aboard. The takeoff, and with it `nohandover.after_takeoff`, never runs. It then stalled into the sand at 0.4 m/s.
  - New `nohandover.on_board(c)` is called from `dropmode.pre_tick` on the boarding tick only, and only for a jet of this lane (`nh_v68`). A pilot who boards a jet in state "flight" that is standing still (under 2 m/s) gets HOVER, the same as at the end of a takeoff (Z for FLIGHT). A jet boarded while flying at 2 m/s or more keeps FLIGHT. With the switch off, nothing changes (dropmode is not attached for these jets).
  - Files: `fps/v68/nohandover/nohandover.gd` (+ on_board, + `boardings` counter) and `fps/v65/dropmode/dropmode.gd` (+2 lines).
- **banshee (the row's Z timing was wrong, not the bar):**
  - The gauge pressed Z with the nose still 28° down from its W step (89 m up, 25.5 m/s). FLIGHT then dived into the ground (88 m lost) before it could pull up.
  - Claude1's ruling stands: losing height after Z below stall is right, and nothing helps after Z.
  - The gauge's pilot now brings the nose back level in HOVER (S, holding the height with Space, up to 4 s) before pressing Z, and prints `HANDOVER <id> levelled in HOVER before Z: ...`. The bars are unchanged (over stall within 6 s, height lost < 60 m, climbing at the end).
- Green 11: `HANDOVER: PASS`. The summary line also prints `boarded into HOVER n` (expect 1 for space_banshee). Red 12: `HANDOVER: FAIL` (switch off).

## Item 5: rows 18 and 19 UNSTICKRESCUE (VOID)
- On the PC the HUNT-A1 spots start 3 mm and 0 mm deep, under TOUCH (5 mm), so nothing pins.
- `rescue_r7.gd` v2 sets the player `SINK` = 25 mm below each recorded spot (Claude1: at least 20 mm). The PINNED rule, the arms, the DEEP cases and the verdict are unchanged.
- Green 18: `UNSTICKRESCUE: PASS (r7 pinned n>=1, rescued by v68 n ...)`. Red 19: `FAIL`.
- If the start depth now reads 0.025-0.03 m but the "none" arm still frees it (the floor lets go by itself), the row stays VOID honestly. Send me those lines.

## Item 2: rows 09 and 10 JSDIVE
- **Not frame rate: a carry-over from the pad.** The PC's failing numbers are all in the first set after each craft's takeoff, and that set is always the 60 Hz one:
  - seraph: speed went to 0 in the level window, which is the crawl state from the pad (brake to 0; crawl clears only after free_s 1.2 s).
  - sabre: the level reference lost 3.09 m/s, against 4.0-4.4 in every later level window. That is the bfflight jerk limiter (`bf66.acc`) still easing from the takeoff's push.
  - Every 30 Hz arm (run second) passed for all three jets.
- `gauge_dive.gd` v3, before each window:
  - prints what was carried (`JSDIVE   setup ... carried in crash_state '...', stuck_t, bf66.acc ...`);
  - clears crawl/stuck;
  - runs an unjudged half-second pre-roll at the same pitch and speed;
  - then sets pose, speed and sink again and measures as before.
- The default rates are now 60, 30, 60, and the bats pass `--hz=60,30,60`: 60 Hz is measured first and again after 30 Hz, so a real frame-rate term would show in both 60 Hz sets.
- Green 09: `JSDIVE: PASS`. Red 10: `FAIL`, because the old double count is untouched (dive +30 m/s per s at 30 Hz on the PC).

## Checked on the laptop before sending
- Parse check `--check-only`, fold copy, Rim ON: gauge_dive.gd, gauge_handover.gd, dropmode.gd, nohandover.gd and rescue_r7.gd all exit 0 with 0 errors. The red (a broken script) gives `Parse Error` (exit 1).
- `install_c.ps1 -DryRun` against the fold copy: `0 new, 0 replaced, 5 same`. Red: a folder with no project.godot gives `REFUSED`.
- Put-back drill on a throwaway tree holding the batch's dropmode.gd (aa9700c7): the install gave `4 new, 1 replaced`, and put-back restored aa9700c7.
- rescue_r7.gd keeps its CRLF line ends. The other files are LF, as before.

## Contents
- `tree\`: 5 files (FILES_c.md)
- `bat\`: 00c_preflight, 01c_install, 09c_putback, rows 09/10/11/12/18/19, run_row.ps1 (95d, with -Extra), preflight.ps1, install_c.ps1, putback_c.ps1
- `SHA256.txt`, then `READY.txt` written last
