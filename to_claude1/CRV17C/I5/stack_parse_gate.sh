#!/bin/bash
# CRV17C I5 stack parse gate (Claude2, 13 Dec 2026). Fiction: a video game.
# Usage: GODOT=<godot> bash stack_parse_gate.sh <tree at 8d973774 + the stack, committed> <base commit, e.g. 393f73b8 or 8d973774> [jobs]
# --import once (class_name cache), then --check-only every .gd the stack changed; prints OK/BAD per file and STACKPARSE PASS|FAIL (n bad).
# Red control: add a file with `var x := {}.get("a")` (Variant inference, warning-as-error): it must come out BAD.
T=$1; BASE=$2; J=${3:-3}; G=${GODOT:-godot}
cd "$T" || exit 2
"$G" --headless --path . --import >/dev/null 2>&1
git diff --name-only "$BASE" HEAD -- '*.gd' | xargs -P "$J" -I{} bash -c '
  out=$(timeout 120 "'"$G"'" --headless --path . --check-only --script "res://{}" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|Failed to load script|Compile Error" | head -3 | tr "\n" " ")
  [ -n "$out" ] && echo "BAD {} :: $out" || echo "OK {}"' | sort > /tmp/stackparse.txt
cat /tmp/stackparse.txt
n=$(grep -c "^BAD" /tmp/stackparse.txt)
echo "STACKPARSE $([ "$n" = 0 ] && echo PASS || echo FAIL) ($n bad of $(wc -l < /tmp/stackparse.txt))"
[ "$n" = 0 ]
