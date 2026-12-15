#!/usr/bin/env bash
# CT3 gauge-logic red: pretends to be the Windows console exe (code=0xc0000005 files). CT3_SAY=1 prints the guard line.
row=""; for a in "$@"; do case $a in --row=*) row=${a#--row=};; esac; done
if [ "$row" = unit ]; then echo "CRASHTRAIL: PASS (stub)"; exit 0; fi
d=/tmp/ct3/stub/out; mkdir -p $d; stem=$d/native_crash_$row
mt=$([ $row = faultw ] && echo no || echo yes)
printf 'CRASHTRAIL native crash\ncode=0xc0000005\nmodule=C:\\g\\bin\\reach_soldier.windows.template_release.x86_64.dll\nmain_thread=%s\n' $mt > $stem.txt
printf 'MDMPxxxx' > $stem.dmp
echo "CRASHTRAIL-STEM $stem"
[ $row = faultm ] && echo "CrashHandlerException: Program crashed"
[ $row = faultw ] && [ "${CT3_SAY:-0}" = 1 ] && echo "CRASHTRAIL native crash (worker thread; Godot's handler covers the main thread only on Windows): $stem.txt"
exit 3
