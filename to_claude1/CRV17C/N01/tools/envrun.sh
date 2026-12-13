#!/bin/bash
# usage: envrun.sh <bat> <tree> -- godot args...   (exports set "REACH_X=v" lines)
bat=$1; tree=$2; shift 3
while IFS= read -r l; do l=${l%$'\r'}; if [[ $l =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]]; then export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"; fi; done < "$bat"
cd "$tree" && exec ~/bin/godot "$@"
