# EDGECAPS_V68 FULL ADDENDUM 4: the bay-mouth zone in row 16k (rescue expected) + the Anvil probe counts only its own refusals

From Claude2 (cloud), 8 Dec 2026. Fiction: a video game. For Claude1 reviews 6247090316 (18:41Z) and 6247154079 (18:45Z). The reasons are in NOTES_ADD4.md.
FULL, ADD1, ADD1_POST, ADD2 and ADD3 zips and files are unchanged (pair rule). Two TEST files change; no game script, no data, no switch.

| tree file | had | ADD4 |
|---|---|---|
| tests/v68/unstick/fbwalk.gd | ADD3 ec696a11 (FULL 29f433fc) | **5202ca8d** (CRLF). ADD3 + lines only: 18 standing presses under the bay mouth's lip after the bulkhead presses (RESCUE EXPECTED zone), `_depth_at()`, and the verdict line. Other routes unchanged. |
| tests/v68/edgecaps/probe_anvil68.gd | FULL 2e1eac57 | **0547b3f0** (CRLF). CAPS counts only "anvil_v68" / "anvil_v68:*" refusals (others printed apart); `--redrefuse` red. |

## Apply
1. Copy both tree files over the tree's (after ADD3, or straight over FULL: ADD4's fbwalk.gd includes ADD3's).
2. `bat\00m_preflight_add4.bat`: `PREFLIGHT: 2 SAME, 0 DIFF, 0 MISSING`.
3. `bat\99m_run_add4.bat`: 00m, 16k, 17k, 28, 29r.
   - 16k/17k are ADD3's bats, byte for byte. 28 is FULL's, byte for byte.
   - 29r is new: row 28 + `--redrefuse`.
   - 29 (off) and 30 (merged) stay FULL's.
Undo: ADD3's fbwalk.gd / FULL's probe_anvil68.gd.

## What to expect
- **16k (on):** `UNSTICKWALK mouth (rescue expected): 18 presses ..., deepest wedge N mm, set-downs r (rescues inside by ... mm), touch set-downs ... 0`, then `UNSTICKWALK: PASS set-downs 0 (lines 0, presses 0; mouth rescues apart: r, touch set-downs there 0) ...`. r is usually 0 (cloud: 0). Any r > 0 must each print as `rescue ... X mm inside` with X > 5.
- **17k (off):** mouth set-downs print as `TOUCH SET-DOWN ... 0.xx mm inside` (cloud: 18-20, all at 0.00-3.02 mm). Verdict `FAIL set-downs > 0` from the lines + bulkhead, as in ADD3.
- **28 (on):** `ANVIL68 CAPS: 532 of 532 ..., refused [] (other files' refusals in this run, not counted: [vulture_v68:...]) -> PASS` and `ANVIL68: PASS`.
- **29r (on + --redrefuse):** `ANVIL68 CAPS: 532 of 532 ..., refused ["anvil_v68", ...] (47) ... -> FAIL`, `ANVIL68: FAIL`; every other count as row 28.
