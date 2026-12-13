#!/bin/bash
# K1 PE check (cloud). Usage: check_pe.sh <dll_dir> <gdextension_dir> [--red]
# Checks per DLL: PE32+ x86-64, DLL flag, the .gdextension entry_symbol is exported, file name matches the
# .gdextension windows lines, and every import is a system DLL (KERNEL32/msvcrt) symbol that Wine's copy exports.
# --red: checks against a wrong entry symbol and adds one fake import; must FAIL.
D=$1; G=$2; RED=$3; WD=/usr/lib/x86_64-linux-gnu/wine/x86_64-windows; OD=x86_64-w64-mingw32-objdump; fail=0
exp(){ $OD -p $1 | sed -n '/\[Ordinal\/Name Pointer\] Table/,/^$/p' | awk '{print $NF}' | sort -u; }
exp $WD/msvcrt.dll > /tmp/_m.exp; exp $WD/kernel32.dll > /tmp/_k.exp
for lib in reach_sight reach_soldier; do
  sym=$(grep -m1 '^entry_symbol' $G/$lib.gdextension | cut -d'"' -f2); [ "$RED" = --red ] && sym=${sym}_WRONG
  for t in debug release; do
    f=$D/$lib.windows.template_$t.x86_64.dll; ok=1
    grep -q "res://bin/$(basename $f)" $G/$lib.gdextension || { echo "  not named in .gdextension"; ok=0; }
    $OD -f $f | grep -q "i386:x86-64" || ok=0; $OD -p $f | grep -q "Magic.*020b" || ok=0
    exp $f | grep -qx "$sym" || { echo "  entry $sym not exported"; ok=0; }
    $OD -p $f | awk -F'\t' '/DLL Name:/{split($2,a," ");d=a[3]} NF>=3 && $2 ~ /^[0-9a-f]+$/ {split($3,b," "); print d, b[2]}' > /tmp/_i
    [ "$RED" = --red ] && echo "msvcrt.dll NotARealImport" >> /tmp/_i
    while read d s; do case $d in msvcrt.dll) grep -qx "$s" /tmp/_m.exp || { echo "  unresolved $d:$s"; ok=0; };; KERNEL32.dll) grep -qx "$s" /tmp/_k.exp || { echo "  unresolved $d:$s"; ok=0; };; *) echo "  non-system import $d:$s"; ok=0;; esac; done < /tmp/_i
    echo "K1PE $(basename $f) imports=$(wc -l < /tmp/_i) dlls=$(awk '{print $1}' /tmp/_i | sort -u | tr '\n' ' ')-> $([ $ok = 1 ] && echo OK || echo FAIL)"; [ $ok = 1 ] || fail=1
  done
done
echo "K1PE RESULT $([ $fail = 0 ] && echo PASS || echo FAIL)"; exit $fail
