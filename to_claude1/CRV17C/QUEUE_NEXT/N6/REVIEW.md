# N6: review of the v7c cut (REVIEW_STACK/v7, cut 05:24Z 15 Dec) - cloud, 05:45Z

Verdict: the cut is sound to hand on, with ONE red gate (dupkeys) and two paperwork gaps. Fix diff for the red is here.

## 1. Apply order - PASS
- Plain 11273cdc (e988c803) + combined v6v7c a9510084: git apply rc 0 (602 files).
- Plain 11273cdc + v6 fce9b2ab + v7a + v7b + v7c f7195b1b (309 files): rc 0 at every step.
- The two trees are identical (diff -rq: 0 files differ).
- Bastion (STACK_ORDER item 15, my 11abf20a) in v7c vs my bastseat HEAD: only the item-21 mechanical PerfLoadV70.ld edits in seat.gd/helm.gd and regenerated swreg/docs. OK.

## 2. SHA256.txt - PASS
- `sha256sum -c SHA256.txt`: 14/14 OK. Not covered (fine, but say so): v7c_logs/ and STATUS.md.

## 3. PLAY_SAFE_11273cdc_v7c.bat vs the switch manual (M1 v70_switch_manual_WITH_OFF_STATUS.tsv) - 1 GAP
- Bat: 532 REACH_ set lines, no duplicate keys (case-folded too).
- Manual rows whose line is in the manual but not in the bat: 0. Value mismatches: 0.
- Manual rows with no bat line: brainsafe (exempt), buyold_v70 + n18_v70 (OFF in data), hitfill (data-only), drbc12pit_v70 (no off line on purpose, bat comments lines 283/539).
- **GAP: hovercamlock_v70 has no PLAY_SAFE line and no written reason.** It is ON in data/v67/flightctl.json, read by fps/v67/flightctl/flightctl.gd flag() which honours REACH_HOVERCAMLOCK_V70, and swreg names its red as REACH_HOVERCAMLOCK_V70=off. playsafe_gate misses it because it only scans the v70 reader pattern. Fix: add `set "REACH_HOVERCAMLOCK_V70=off"` in the next bat (new bat per cut; do not edit the v7c bat in place).
- **Manual is behind:** all 29 switches new in v7c have bat off lines, but none of them are in the manual (it was built on v7b). Manual needs a v7c refresh (owner M1).
- Reminder from K5: 17 bat lines for already-folded flight switches are dead (FOLDED table wins before env), 9 of them "=off". Removed in K5's PLAY_SAFE_11273cdc_v7c_minus_B01.bat (waits Costa's fold OK).

## 4. Gates re-run on the cut tree - dupkeys RED (GATES_v7c.md says GREEN)
- swreg GREEN, rmflag PASS, swdoc GREEN, hdr GREEN (0 of 257 stale).
- **dupkeys RED, 2 reds, on both the combined and the chained tree:**
  - values.pool_max NEW duplicate: data/v70/hotalloc.json and data/v70/longrun.json (both new in v7c).
  - values.wait_s file list changed: + data/v70/autorejoin.json (new in v7c).
  - Both are real "meaning" splits (different settings with the same name), so the fix is declare-only.
- Fix: 01_dupkeys_declare_on_v7c.diff (sha256 547c1e2b..., 10+/1-, data/v70/dupkeys.json only, text edit verified by JSON parse). After it: DUPKEYS GREEN; SELFTEST GREEN; applies on the combined tree. Red = the cut as shipped.

## 5. Golden - explained, nothing unexplained
Cloud rig (no .so, so dumps compared directly; base = plain 11273cdc + v6, same rig). damage/hit/soldier/wave/flight claimed SAME by the stacker; I re-ran boot_world only.
- boot_world nodes 20115 -> 20150 (+35), meshes +1, surfaces +1, VehicleBody3D +7, Node +10, Node3D +8, MultiMesh +3, Audio +3. Turning off wavemix, stormfeel, lancewarm, flyinfog, perfmon in data brings every count back to base exactly. Matches GATES_v7c (+21/+7/+5/+1/+1).
- **Not in GATES_v7c: the Drawbridge flyin Pelican start moves y 6,876 m -> 4,027 m** (and x/z by ~1.6 m). Bisected: v7a = base; v7b moves it. Cause of y = flyinalt (STACK_ORDER_v7b item 11, data only: data/v69/flyin.json start_alt_mode agl, start_agl_m 4105, Costa 15 Dec 01:58Z "bump it down by another 40%"): reverting only that file gives y 6,876.6 m. The x/z shift = stallreview_v70 (off: x/z back to base). Both intended.
- Suggest GATES_v7c list the aircraft position move too, so a later reader does not think "SAME except +35" covers positions.

## Files
- REVIEW.md (this), 01_dupkeys_declare_on_v7c.diff, STATUS.md.
- Trees (cloud, this container): /root/w/n6c (11273cdc + combined), /root/w/n6s (v7b chain + v7c), /root/w/v7b (plain v6, rig). Scripts /tmp/n6gold.sh, /tmp/n6one.sh, /tmp/n6bis.sh.
