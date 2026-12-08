# APPLY 95e

1. 00g_preflight: expect DIFF on 2 files:
   - `data/v68/edgecaps/pelsite95.json` (95d, sha256 07ad3eaa...). Keep it (e.g. as pelsite95_95d.json OUTSIDE data/, so the game never reads it), then copy
     `tree/data/v68/edgecaps/pelsite95.json` (95e, sha256 744225e1...) over it. It is read only when edgecaps_v68 is on.
   - `tests/v68/unstick/fbwalk.gd` (08e, sha256 ed344b0c...). Copy `tree/tests/v68/unstick/fbwalk.gd` (08f, sha256 29f433fc...) over it (test file only).
2. Run rows 01g and 02g (ROWS_95e.md).
3. Fold: if 01g passes, the 95e json replaces 95d's in the V68 fold (no code change; switch edgecaps_v68 as before). If 01g fails, put the 95d json back
   and send the logs; 95d stays as approved.
4. To go back: copy the kept 95d json back over data/v68/edgecaps/pelsite95.json.
