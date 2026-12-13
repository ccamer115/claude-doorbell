# CRV17 item 12: survnet stops looking up the removed SurvBaseGuns node (survnet_noguns_v70)

Base: 8d973774 + items 1 and 2 (the switch sits in data/v70/survremote.json / survremote.gd).
- noguns_v70_on_8d973774_plus_items1_2.diff = item 12 alone on top of CRV17/1 + CRV17/2.
- items1+2+12_combined_on_8d973774.diff = all three in one (applies clean on 8d973774, ac57a0e2 and the 5 pm stack tip d245499c).
Switch flags.survnet_noguns_v70 = true; env REACH_SURVNET_NOGUNS_V70=on|off wins. Off = the old lookup.

## Diagnosis
survnet._guns() (survnet.gd:192 on 8d973774) does sv.get_node_or_null("SurvBaseGuns"). No game code makes that node any more (baseguns.gd is only the
base class of autoturret.gd / fortturret.gd; its own header says the node never exists). So _guns() is always null in play and its 8 callers
(gun seat request/ack, joiner seat tick, host aim, AUTO guns, OP_GUNS, OP_SHOT, host shot, claim) are dead. Only risk was a stray node of that name being wired in.

## Fix
_guns() returns null without the lookup while the switch is on. The 8 dead paths are left in place (each already handles null), so the behaviour
in play is unchanged and the patch stays small. Removing those paths and the matching ops is a bigger cleanup for Monday.

## Gauge: tests/v70noguns/ri_noguns.gd (gauge.txt)
A survival stand-in that still holds a node named SurvBaseGuns; the real survnet._guns() must return null, and no game script may make the node.
ON: PASS. RED REACH_SURVNET_NOGUNS_V70=off: FAIL (returns the stray node). survnet parse + parse2 still PASS; ri_aatgt still PASS.
