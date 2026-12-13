#!/usr/bin/env bash
# CRV17C CC2: bash wrapper for bisect.py (Git Bash on the PC, or Linux). Same commands: start / gone / still / lookup / status / undo / list / check.
exec python3 -I "$(dirname "$0")/bisect.py" "$@" 2>/dev/null || exec python -I "$(dirname "$0")/bisect.py" "$@"
