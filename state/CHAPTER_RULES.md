# Chapters and the state file (Costa approved 5 Dec 2026)

## What a chapter is
- One chapter = one build cut (about a day of Claude 1 work). The thread is named after it, e.g. "Build V68 S1".
- New jobs inside a chapter go into the QUEUE section of the state file. They do not get a new thread.
- Retire the thread only when: the build is cut and handed to Costa, or the conversation has been summarized twice,
  or Costa says so. Not per job.
- Keep the long thread cheap: file sweeps, log reading and probe reruns go to Sonnet/Haiku subagents; the main
  thread keeps conclusions only.

## The state file
- One file per worker: `state/CLAUDE1_STATE.md`, `state/CLAUDE2_STATE.md`.
- Overwritten in place after every finished job and before every retire. Never chained ("before this: ..."). Git keeps history.
- 60 lines at most. Detail lives in the package's APPLY.md or a lane file, linked by path.
- A fresh thread reads the state file and nothing else to start.

## Retire checklist
1. State file updated and under 60 lines. 2. Every "built" item says checked or not checked. 3. Running jobs listed
with the exact command and log path. 4. Tracker rows named for the coordinator. 5. Thread resolved.
