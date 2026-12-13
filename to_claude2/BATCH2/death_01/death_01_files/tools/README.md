# Cloud shader-build counter (death_01). Fiction: a video game.
Runs the real game windowed under Xvfb + Mesa llvmpipe and counts the shader programs built between game log lines. Linux cloud runner only.
- `xrun.sh <scratch> <out> <probe res path> <args>`: log with `PROGRAMS n` lines (n programs were built before the line that follows).
- `xraw.sh <scratch> <out> <start regex> <probe> <args>`: same, and keeps the raw Mesa dump after the first line matching the regex.
- `progs.py <raw>`: for each program built, the game line it came after, its light features and its material uniforms (names the shader).
- `check_death_programs.py <log>`: gate DEATH-PROGRAMS on a `probe_ship_death.gd` log. 13 Dec: main 3369a934 `cicada fatal` = 11 RED (6 first flame, 5 first wreck); with death_01 = 0 GREEN.
Rules learned: `MESA_SHADER_CACHE_DISABLE=true` or the second run shows nothing; one windowed desert run at a time (about 6 GB, 9 min); frame times under llvmpipe mean nothing.
