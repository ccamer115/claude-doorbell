set -u
PK=/root/add9j; PB=$PK/put_back; BR=/root/pkg/patched/fps/merge02/brain.gd
declare -A P=([9c]=probe_fort_ADD9c_orig.gd [9d]=probe_fort_ADD9d.gd [9e]=probe_fort_ADD9e.gd [9f]=probe_fort_ADD9f.gd [9g]=probe_fort_ADD9g.gd [9h]=probe_fort_ADD9h.gd [9i]=probe_fort_ADD9i.gd)
declare -A U=([9c]=underfire_ADD9b_orig.gd [9d]=underfire_ADD9d.gd [9e]=underfire_ADD9d.gd [9f]=underfire_ADD9f.gd [9g]=underfire_ADD9g.gd [9h]=underfire_ADD9g.gd [9i]=underfire_ADD9g.gd)
declare -A C=([9f]=closein_ADD9f.gd [9g]=closein_ADD9f.gd [9h]=closein_ADD9h.gd [9i]=closein_ADD9i.gd)
declare -A J=([9f]=closein_v68_ADD9f.json [9g]=closein_v68_ADD9f.json [9h]=closein_v68_ADD9h.json [9i]=closein_v68_ADD9h.json)
mk(){ t=$1; b=$2; rm -rf $t ${t}_*; mkdir -p $t/fps/merge02 $t/tests/v68/fortturret $t/fps/v68/underfire $t/other; cp $BR $t/fps/merge02/; echo keep > $t/other/x.txt
 cp $PB/${P[$b]} $t/tests/v68/fortturret/probe_fort.gd; cp $PB/${U[$b]} $t/fps/v68/underfire/underfire.gd
 if [ -n "${C[$b]:-}" ]; then mkdir -p $t/data/v68/underfire; cp $PB/${C[$b]} $t/fps/v68/underfire/closein.gd; cp $PB/${J[$b]} $t/data/v68/underfire/closein_v68.json; fi; }
snap(){ (cd $1 && find . -type f | sort | xargs sha256sum; find . -type d | sort); }
fail=0
for b in 9c 9d 9e 9f 9g 9h 9i; do
 for how in state fresh to; do
  t=/tmp/t9j/$b$how; mk $t $b; snap $t > /tmp/t9j_before
  pk=$PK; python3 -I $pk/tools/add9j_files.py $t --apply > /tmp/t9j_log || { echo "$b $how APPLY rc"; cat /tmp/t9j_log; fail=1; continue; }
  python3 -I $pk/tools/hook_closein_v68.py $t --apply >> /tmp/t9j_log || { echo "$b $how HOOK rc"; fail=1; }
  python3 -I $pk/tools/add9j_files.py $t --remove >> /tmp/t9j_log && { echo "$b $how: remove while hooked was NOT refused"; fail=1; }
  if [ $how = fresh ]; then rm -rf /tmp/t9j_pkg; cp -r $PK /tmp/t9j_pkg; pk=/tmp/t9j_pkg; rm -rf ${t}_closein_putback; fi
  python3 -I $pk/tools/hook_closein_v68.py $t --remove >> /tmp/t9j_log || { echo "$b $how UNHOOK rc"; cat /tmp/t9j_log; fail=1; }
  extra=""; [ $how = to ] && { rm -rf ${t}_add9j_putback; extra=--to=$b; python3 -I $pk/tools/add9j_files.py $t --remove >> /tmp/t9j_log && { echo "$b no-state remove without --to not refused"; fail=1; }; }
  python3 -I $pk/tools/add9j_files.py $t --remove $extra >> /tmp/t9j_log || { echo "$b $how REMOVE rc"; cat /tmp/t9j_log; fail=1; }
  snap $t > /tmp/t9j_after
  if cmp -s /tmp/t9j_before /tmp/t9j_after && ! ls -d ${t}_* >/dev/null 2>&1; then echo "$b $how: byte-identical, no leftovers"; else echo "$b $how: DIFF"; diff /tmp/t9j_before /tmp/t9j_after; ls -d ${t}_*; fail=1; fi
 done
done
# refusals
t=/tmp/t9j/bad; mk $t 9i; echo x >> $t/tests/v68/fortturret/probe_fort.gd; snap $t > /tmp/t9j_before
python3 -I $PK/tools/add9j_files.py $t --apply | tail -1; snap $t | cmp -s - /tmp/t9j_before && echo "unknown sha: unchanged"
t=/tmp/t9j/twice; mk $t 9e; python3 -I $PK/tools/add9j_files.py $t --apply >/dev/null; python3 -I $PK/tools/add9j_files.py $t --apply | tail -1
echo FAIL=$fail
