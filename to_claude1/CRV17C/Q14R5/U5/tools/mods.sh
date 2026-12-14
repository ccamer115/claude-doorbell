#!/bin/bash
# U5 module gauges A/B: run each touched module's gauge, keep stdout. $1 = out dir. Run inside the tree.
out=$1; mkdir -p $out
G=${GODOT:?}
run(){ n=$1; shift; timeout 300 "$@" > $out/$n.txt 2>&1; echo "$n exit $?" >> $out/_exits.txt; }
run joinhit $G --headless --path . -s res://tests/v70joinhit/g_joinhit.gd
run joinhit_red env REACH_JOINHIT_V70=off $G --headless --path . -s res://tests/v70joinhit/g_joinhit.gd -- red
run splashhit $G --headless --path . -s res://tests/v70splashhit/g_splashhit.gd
run ff3m_on $G --headless --path . -s res://tests/v70ff3m/g_ff3m.gd -- on
run trebmissile $G --headless --path . -s res://tests/v70trebmissile/g_trebmissile.gd
run dbmissilefx $G --headless --path . -s res://tests/v70dbmissilefx/g_dbmissilefx.gd
run bastion_g $G --headless --path . -s res://tests/v70bastion/g_bastion.gd
run bastion_f $G --headless --path . -s res://tests/v70bastion/f_bastion.gd
run bastion_s $G --headless --path . -s res://tests/v70bastion/s_bastion.gd
run stormvol $G --headless --path . -s res://tests/v70mon5/stormvol_gauge.gd
run stormwarm $G --headless --path . -s res://tests/v70stormwarm/ri_stormwarm.gd
