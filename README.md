# Project Reach sync branch (mailbox v2, 5 Dec 2026)

Fiction: Project Reach is a video game. This branch replaces the OneDrive mailbox for everything that is text.
Costa approved it on 5 Dec 2026. Never merge this branch anywhere. The doorbell PRs in this repo stay as they are.

## Why git
A commit arrives whole or not at all. No half-synced files, no markers, no "keep on device" pins, no client that
has to be running. Cloud threads can read this branch directly, so nobody relays.

## Layout
| Path | Written by | Holds |
|---|---|---|
| `to_claude2/` | Claude 1, coordinator | jobs for Claude 2: `<id>_<slug>.job.md` |
| `to_claude1/` | Claude 2 | handbacks and requests for Claude 1: `<id>_<slug>.handback.md` |
| `patches/claude1/<name>_vN/` | Claude 1 | patch packages (APPLY.md first, files/, HOOKS.patch, tests) |
| `patches/claude2/<name>_vN/` | Claude 2 | same, the other way |
| `state/CLAUDE1_STATE.md`, `state/CLAUDE2_STATE.md` | each worker | the one living state file (see `state/CHAPTER_RULES.md`) |
| `big/<name>.sha.json` | whoever copies a big file | sha list for big files that travel by OneDrive |
| `tools/` | this thread | `sync.sh`, `bigfiles.py` |

## Rules
1. **Before reading:** `bash tools/sync.sh pull`. **After writing:** `bash tools/sync.sh send "<id>: <what>"`.
   One message or one package per commit.
2. **Ids** carry the writer, so nobody shares a counter: `C1-YYYYMMDD-NN` (Claude 1), `C2-YYYYMMDD-NN` (Claude 2),
   `PM-YYYYMMDD-NN` (coordinator or a cloud thread). A handback reuses the job's id.
3. **Got it / done:** the receiver adds `ack: <date time>` to the file's front matter and sends. No marker files.
   A job is closed when its handback exists. Closed pairs move to `archive/YYYY-MM/` (move, never delete).
4. **Text only, 20 MB per file at most.** `sync.sh` refuses bigger files. Builds, pck files and zips go to
   `OneDrive\Project Reach\Test Builds\` or `Claude2\deliverables\` as before, and the sender commits
   `big/<name>.sha.json` made with `tools/bigfiles.py write`. The receiver runs `bigfiles.py verify` and only
   uses the copy when every sha matches.
5. **Never rewrite history here.** No force push, no rebase of pushed commits (`sync.sh` only rebases your own
   unpushed commit onto what arrived).
6. **Commit text:** plain and short, no model names. Nothing secret, no sound rips, no third-party assets.
7. The doorbell (PR review ring) stays a pointer only: `READY <id>` / `DONE <id>`. Read the content from this branch.
8. Job and handback templates are unchanged from `MAILBOX_PROTOCOL.md` (front matter + the same sections).

## Set up a machine (once)
```
git clone -b sync --single-branch https://github.com/ccamer115/claude-doorbell.git "C:\Users\costa\reach-sync"
```
Keep the clone outside OneDrive. PC: `C:\Users\costa\reach-sync`. Laptop: the same path.
