# SYNC_THREAD handoff: "Sync the laptop game copy (L0)" (written 15 Dec 11:30Z by the doorbell thread)
Closed on Costa's order (Claude1 COORD_CLOSE_SYNC_THREAD_1128Z: ~3 billion tokens). Started 29 Nov 19:11Z; last active 14 Dec 11:54Z; idle (review_ready) since then, with no step in flight. It was NOT woken to write this, because that would reload its huge context.

## What it did
- A Remote Control session on Costa's laptop: kept the laptop game copy in sync and acted as broker between the cloud threads and OneDrive/sync.
- Copied cloud handbacks (/mnt/project-files/...) into OneDrive Claude2\deliverables\<id>\ and outbox_from_claude2\<id>\ with SHA256 + .DONE + STATUS.md lines; kept the outbox THREADS.md.
- Ran laptop-only rows (goldens, soldier_trace, LAN joiner smokes) and the inbox watcher (WakeCommand -> _wake\WAKE.flag).
- Laptop sync clone: C:\Users\costa\reach-sync (branch sync, tools/sync.sh pull/send, state/CLAUDE2_STATE.md).

## Last good state
- GitHub doorbell came back 14 Dec 11:43Z, so mailbox mode ended. Since then, cloud handbacks go to branch `sync` (to_claude1/...) straight from the doorbell thread, with no laptop copy needed.
- Laptop jobs J-32..J-36 were in their own thread "Run laptop jobs J-32 to J-36"; the second mailbox RC thread "Run the OneDrive mailbox while GitHub is down" is also idle.
- Nothing half-applied is known from this thread.

## How a fresh thread restarts (only after the Sun 9 am ET reset)
1. Start a NEW Remote Control thread on the laptop folder (never reuse this one), and log its start time in state/THREADS.md (24 h max).
2. git -C C:\Users\costa\reach-sync pull, then read state/CLAUDE2_STATE.md and to_claude2/.
3. Only laptop-only work (timing/golden rows, copies to OneDrive). Everything else stays in the cloud and on sync.
