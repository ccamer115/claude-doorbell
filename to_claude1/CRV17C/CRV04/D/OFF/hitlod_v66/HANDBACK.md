# OFF row hitlod_v66: QUESTION for Costa, stays OFF until he rules (2026-12-14T15:55:18Z, cloud, base fec5a422)
Data (data/v66/brains.json) says: "a design call: OFF until Costa rules". No flip, no diff.

## What it does
Soldiers with no enemy (player included) within hitlod_near_m = 250 m pose their hit-box limbs only every hitlod_every = 10 ticks (1/6 s) instead of every tick. Bodies still move every tick; only arm/leg/head angles of the hit boxes can be up to 1/6 s old. Needs brainthreads_v66.

## Why it is a design call
- Far shots (snipers, Ballista/Trebuchet gunners at 250 m+) would hit limb angles up to 1/6 s stale: a running leg or a raised arm can take or miss a round it should not.
- farhitnow_v70 (CRV17C F4, ON since 13 Dec) went the other way on purpose: far hit boxes on the CURRENT pose so far shots land true.
- The cost it saves is already cut by two ON rows: poseskip_v70 (skips poses when the sim state did not change) and hitcache_v66 (ON today: 32.6 -> 18.1 us per pose, stand-in).

## Question (tap)
A. Remove the hitlod arm: far hit boxes stay exact, matching farhitnow. (recommended)
B. Turn it ON: cheaper far soldiers, far limbs can lag 1/6 s.
C. Keep OFF until the PC AIBUDGET-DESERT row (tonight) shows whether the pose cost still matters after poseskip + hitcache.

Deciding row if C: AIBUDGET-DESERT tonight (14 Dec evening PC slot), hit-rig pose ms with hitcache ON vs ON+hitlod.
