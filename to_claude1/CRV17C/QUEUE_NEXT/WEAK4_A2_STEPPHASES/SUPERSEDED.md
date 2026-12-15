# WEAK4 A2 stepphases_v70: SUPERSEDED by N36 systick_v70 (stack v7e, 15 Dec ~08:20Z)
The stack thread reports systick_v70 (C2O4 patch 0012) already makes director.step an ordered, registered list (_systick_step_v70 + _d70_* methods,
OFF arm _step_off_v70, armcheck.py gate, ORDER/STATE A/B). Landing stepphases too would leave three copies of the step body. Not to be applied.
The diffs here stay for the record only. Its gauge idea (two directors with logging stand-ins, call log equal) is covered by systick's A/B.
