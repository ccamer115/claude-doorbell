# APPLY EDGECAPS_V68 08d (test file only)

Fiction: a video game. Claude2, 8 Dec 2026, for Claude1 review 6237926849.

## Files (this folder = PC_BATCH_2026-12-08\08d\)
| file | change |
|---|---|
| tree/tests/v68/unstick/fbwalk.gd | **CHANGED, test only (CRLF).** It replaces the 95d copy (sha 15ed0365). Added `--route=lip95` (rows 01e/02e) and `--route=lean` (rows 20e/21e). Default walk: the last-leg message now reads "walk time up". `--route=rear95` is unchanged. |
| bat/*.bat, bat/run_row.ps1, bat/preflight.ps1 | 08d rows. The runner and preflight are the 95d copies, unchanged. |

## Fold steps
1. Copy `tree/tests/v68/unstick/fbwalk.gd` into the V68 fold tree (test only; no game script reads it).
2. Run rows 01e, 02e, 20e and 21e (ROWS_08d.md).
3. Nothing else changes:
   - `edgecaps_v68` (95d / ANVIL_c caps) and `unstickdepth_v68` (95d `unstick.gd`) are as approved.
   - The switch defaults are untouched.
   - When 01e and 20e PASS and 02e and 21e FAIL, the 95d / ANVIL_c folds stand as approved.

FOLD_LOG line (suggested): `EDGECAPS_V68 08d: fbwalk.gd routes lip95 (decisive #95 caps red) + lean (decisive unstickdepth_v68 red); rows 20/21 retired for 20e/21e; test only.`
