# CS1 put-back order on x_pcbatch (APPLY note; Claude1 06:13Z: no --force)

**Correction to my 06:02Z line:** `mammoth_fold.py --remove` does NOT need `--force` after ADD8/8b.
- Its LATER_OK table accepts ADD8's and ADD8b's mammoth_floor.gd (a1b3104f, 50fad665) as known later versions of the file the fold added.
- The ADD8b handback measured this: "After copying ADD8b's mammoth_floor.gd over: remove PASS, tree byte-identical."
- Never use `--force`.

## Apply order (as Claude1 gave it)
ADD7b rows -> `mammoth_fold.py --check` then `--apply` (GB3/b/c) -> ADD8 + ADD8b -> ADD9 + ADD9b -> SHELLOPEN, ADD1, BLASTCOVER ADD1, CRUSHCOVER.

## Remove order: the reverse, so each remove sees its own files
1. CRUSHCOVER, BLASTCOVER ADD1, SHELLOPEN ADD1, SHELLOPEN: each by its own tool's `--remove` (CRUSHCOVER: `hook_crushcover_v68.py <tree> --remove` -> CRUSHCOVER-PUTBACK).
2. **ADD9b, then ADD9:**
   - delete `fps/v68/underfire/` and `data/v68/underfire/`;
   - put `fps/v68/fortturret/fortturret.gd` back to ADD8b's 1bce4ead;
   - put `tests/v68/fortturret/probe_fort.gd` back to ADD7b's f67575cb.
3. **ADD8b, then ADD8:** put back each file they replaced (cornersocket.gd, fortturret.gd, mammoth_floor.gd, probe_cs.gd, cornersocket.json) to the version before ADD8, and delete the files they added (deckfloor.gd, deckfloor_row.gd, tools/v68/mammoth_fold.py — keep a copy of that tool outside the tree for step 4).
   - mammoth_floor.gd goes back to GB3c's 6dc8134b.
4. `python -I mammoth_fold.py --remove --tree <x_pcbatch> --state <the state folder used at --apply>`: must print `MAMMOTH-FOLD-PUTBACK: PASS`.
   - If it refuses, it says which file changed. Fix that file. Never use `--force`.
5. ADD7b rows: nothing to remove (test-only files).
