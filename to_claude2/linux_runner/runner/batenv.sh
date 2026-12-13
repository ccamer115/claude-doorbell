# source batenv.sh <PLAY.bat>: exports every set REACH_*= line except EXPORTED/NET
while IFS= read -r l; do export "$l"; done < <(grep -oiE 'set "?REACH_[A-Z0-9_]+=[^"\r]*' "$1" | sed -E 's/^set "?//I' | grep -v "^REACH_EXPORTED\|^REACH_NET")
