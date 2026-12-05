#!/usr/bin/env bash
# sync.sh pull            get what the other side sent
# sync.sh send "<text>"   commit everything changed here and push it (retries, never forces)
set -u
cd "$(dirname "$0")/.." || exit 2
[ "$(git rev-parse --abbrev-ref HEAD)" = "sync" ] || { echo "RED: not on the sync branch"; exit 2; }
push_retry() {
  for wait in 0 2 4 8 16; do
    sleep "$wait"
    git pull --rebase --quiet origin sync || { git rebase --abort 2>/dev/null; echo "RED: pull hit a conflict. Two sides changed the same file; fix by hand, nothing was lost."; return 1; }
    git push --quiet origin sync && { echo "SENT $(git rev-parse --short HEAD)"; return 0; }
  done
  echo "RED: push failed 5 times. Your commit is safe locally; run send again later."; return 1
}
case "${1:-}" in
  pull) git pull --rebase --quiet origin sync && echo "UP TO DATE $(git rev-parse --short HEAD)" || { git rebase --abort 2>/dev/null; echo "RED: pull failed"; exit 1; } ;;
  send)
    [ -n "${2:-}" ] || { echo "usage: sync.sh send \"<id>: <what>\""; exit 2; }
    big=$(git ls-files -om --exclude-standard -z | xargs -0 -r -I{} find {} -maxdepth 0 -type f -size +20M 2>/dev/null)
    [ -z "$big" ] || { echo "RED: over 20 MB, send by OneDrive with a sha list (tools/bigfiles.py): $big"; exit 1; }
    git add -A
    if git diff --cached --quiet; then echo "nothing new to send"; else git commit --quiet -m "$2" || exit 1; fi
    push_retry ;;
  *) echo "usage: sync.sh pull | send \"<text>\""; exit 2 ;;
esac
