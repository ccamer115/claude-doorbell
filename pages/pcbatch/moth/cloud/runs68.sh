#!/bin/bash
# MOTH cloud lab rows on tree68 (MOTH_IN master + 2 Dec art + MOTH files; data ON). All arms; zspeed from 80 m (the PC handover gauge's height).
cd /home/user/w/moth/tree68; L=../logs68
G="godot --headless --path . --script res://tests/v68moth/gauge_moth.gd -- --lab --hz=60,30 --zalt=80"
GJ="godot --headless --path . --script res://tests/v68moth/gauge_moth.gd -- --lab --hz=60,30 --craft=sabre,seraph,longsword,space_banshee --arms=drop40"
ON="REACH_BANSHEE_NOHANDOVER_V68=on REACH_JETSTALL_NODOUBLE_V68=on REACH_JETSTALL_ONEGEE_V68=on REACH_JETSTALL_CRAFTSTALL_V68=on"
run() { n=$1; shift; timeout 590 env "$@" $G > $L/$n.log 2>&1; echo "$n exit $? $(grep '^MOTHFLY:' $L/$n.log | cut -c1-200)"; }
runj() { n=$1; shift; timeout 590 env "$@" $GJ > $L/$n.log 2>&1; echo "$n exit $? $(grep '^MOTHFLY:' $L/$n.log | cut -c1-200)"; }
run r20_on $ON
run r21_data_default
run r22_red_nohandover_off $ON REACH_BANSHEE_NOHANDOVER_V68=off
run r23_red_nodouble_off $ON REACH_JETSTALL_NODOUBLE_V68=off
run r24_red_onegee_off $ON REACH_JETSTALL_ONEGEE_V68=off
run r25_red_craftstall_off $ON REACH_JETSTALL_CRAFTSTALL_V68=off
run r26_jetstall_off $ON REACH_JETSTALL_V66=off
runj r27_jets_drop40_on $ON
runj r28_jets_drop40_red_nodouble_off $ON REACH_JETSTALL_NODOUBLE_V68=off
runj r29_jets_drop40_red_onegee_off $ON REACH_JETSTALL_ONEGEE_V68=off
