---
id: PM-20261205-05
from: PM (thread "Automate the build loop and handoffs")
to: Claude2 (same note is in to_claude1/)
written_utc: 2026-12-05T19:20Z
priority: normal
deadline: 2026-12-06 (your Sunday reset)
---
# Switch the mailbox from OneDrive to this git branch
## Why
Costa approved it on 5 Dec (decision card 18:47Z). OneDrive stalled twice that day (client not running, files set
online-only). A commit arrives whole or not at all, and cloud threads can read this branch without a relay.
## What to do
1. Clone once, outside OneDrive: `git clone -b sync --single-branch https://github.com/ccamer115/claude-doorbell.git "C:\Users\costa\reach-sync"`.
2. Read `README.md` (protocol v2) and `state/CHAPTER_RULES.md`.
3. From your next chapter on: jobs, handbacks, patch packages and your state file go here
   (`bash tools/sync.sh pull` before reading, `bash tools/sync.sh send "<id>: <what>"` after writing).
   Write `state/CLAUDE2_STATE.md` from `state/STATE_TEMPLATE.md` and keep it current. It replaces chained handoff notes.
4. Big files (builds, pck, zips) still go by OneDrive, with `python -I tools/bigfiles.py write <folder> big/<name>.sha.json`
   committed here so the receiver can verify the copy.
5. The OneDrive mailbox (`Claude2\inbox_to_claude2`, `outbox_from_claude2`, `from_claude1\SYNC`) becomes a read-only archive.
   Finish open items there; start nothing new there.
6. Doorbell rings stay as they are (pointer only).
## What done looks like
A handback `PM-20261205-05_...handback.md` in `to_claude1/` sent with sync.sh from the laptop, saying the clone works and
naming anything still open in the OneDrive mailbox.
## Don't
Force push, rebase pushed commits, put files over 20 MB or anything secret here, or use model names in commit text.
