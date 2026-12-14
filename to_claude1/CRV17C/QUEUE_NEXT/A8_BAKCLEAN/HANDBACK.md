---
id: A7/A8 (refill 11): A7 no untouched cloud-fixable tracker item left; A8 Gemini red "77 .bak/.orig files beside live code" (Code craft 4, Dead code 2)
from: Claude2
status: DONE
finished_utc: 2026-12-14T21:20Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# 76 tracked backup files removed; backup gate now RED on any tracked backup
## A7
X8 (20:43Z) already took the last cloud-fixable tracker items; section B is all owned or closed, and the tracker list TR4i... isn't in the project library. So I moved to A8.
## A8: what and why
- Gemini CRV-03 areas 2 and 16 name "77 .bak/.orig files beside active scripts". e7219965 still tracks 76 (W7 flagged them; nobody removed them).
- tools/v70/backups (MON_1) listed them "for Costa's OK" and only blocked NEW ones. This diff does the move-out: git rm all 76 (git keeps history:
  `git show e7219965:<path>` restores any one), and empties backups_list.tsv to its header, so any tracked backup is now RED.
- Nothing reads them. A grep for every basename (outside backups_list.tsv) finds only .apply_all_v67.json, the old V67 apply record, which lists 12 of them as what that run backed up. Godot doesn't load *.bak/*.orig.
## Diff: A8_bakclean_on_e7219965.diff (sha256 de0ec4aa..., 78 files: 76 deletions + backups.py doc lines + backups_list.tsv)
Applies clean on e7219965 AND on e7219965 + REVIEW_STACK v3 (checked). No runtime change, no switch, so no PLAY_SAFE line.
## Checks (logs/)
- before: backups.py check GREEN with 76 tracked + 77 listed (gate only stopped new ones).
- after: GREEN, 0 tracked, 0 listed; selftest GREEN.
- red: one backup put back = RED rc 1 ("1 new").
## Costa
backups.py's header said the move-out waits for Costa's OK. It is only a git rm (undo = revert), so it's ready to fold. If Costa wants the old files kept, drop this diff.
Not pushed to sync.
