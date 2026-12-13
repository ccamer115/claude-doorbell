# CRV17C E9: save files have no migration or hash; a version mismatch is rejected

**Verdict, part by part:**
1. **"No hash" is real for the main save blob, and it is fixed behind saveblobsha_v70 (ON in data).** Only the V59 on-foot section carried a sha. The blob itself carried none. I measured it with the switch off: of 60 one-character changes spread over a save's blob, **34 loaded as a good save** (some with SCRIPT ERRORs on the way), and the rest failed only by luck in decoding.
2. **"No backup" is refuted.** save_file.gd already writes atomically (tmp then rename) and rolls the previous saves (`save.1.json` ... `save.3.json`, data rolling_copies_proposed 3). The X16 ATOMIC gauge covers this, and I re-ran it: 4/4 passed. safe_cfg.gd is atomic too, and on any failure it keeps the last good file.
3. **"A version mismatch is rejected, add migration" goes against a locked rule.** save_file.gd says "REPO-01 L5: no migration, ever", and the refusal message is the one T02 asked for ("campaigns don't carry between builds"). The V60 compat list is the agreed exception. The on-foot section (payload.gd:96) is still at version 1, the only version that exists, so there is nothing to migrate yet. I did not build migration. Changing that rule is Costa's or Claude1's call.

## Fix (switch saveblobsha_v70)
- New `fps/v70/saveblobsha/saveblobsha.gd`: sha256 of the stored blob (after compression, if any), and `check(header, blob)`.
- `sim/save/save_file.gd`:
  - write() adds `blob_sha` after `blob_b64`, so the LOAD list's 16 KB meta prefix reader is unchanged (gauged).
  - load_root() refuses a mismatching blob before it is decoded, with this message: "This save is damaged (its check sum does not match); the previous save (save.1.json) is kept beside it".
  - A save with no `blob_sha` (every save before this) loads as before.
- Off: no key is written and none is checked, so the bytes are as before.
- `data/v70/saveblobsha.json` flags.saveblobsha_v70 = true. PLAY_SAFE line: `set REACH_SAVEBLOBSHA_V70=off`.

## Gauge: tests/v70saveblobsha/saveblobsha.gd (measured, headless; real write/load_root in user://gauge_saveblobsha_v70, removed after the run)
- ON PASS:
  - GOOD: a fresh save loads, and the meta prefix still reads.
  - DAMAGE: a one-character change is refused with the plain message.
  - SILENT: 0 of 60 damaged saves load.
  - OLD: a save with no sha loads.
- RED `--control=off` FAIL:
  - DAMAGE: the change gets through to decoding.
  - SILENT: **34 of 60** damaged saves load as good.
- Existing X16 gauges re-run on this tree: STAMP 3/3 and ATOMIC 4/4 passed. SAVERESUME was not re-run (it needs the 3-process main fixture). The blob bytes and the state hash are unchanged, because only a sibling key is added.

## Files
E9_saveblobsha_v70.patch (APPLY CHECK OK on 8d973774 + the CRV17/17B/17C stack in this tree), README.md, gauge_on_lines.txt, red_off_lines.txt, SHA256.txt.
