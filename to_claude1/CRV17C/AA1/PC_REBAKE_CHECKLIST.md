# AA1 PC rebake checklist (exact expected numbers). Fiction: a video game.
Run these on the PC before any of F2, F3, F5 or ringshape goes ON. Each step gives the PC result that must match.
Bash runs anywhere Git Bash works. Set `GODOT` to Godot 4.7.2, `TREE` to the stack tree (v3 + T1_ALL.diff + AA1_navwalk_test_on_T1ALL.diff; + the RINGSHAPE diffs for step 5), and `HEIGHT` as each step says.

## 1. Same bake as the cloud (2 min)
Copy data/v67/desertrim/{desert_map.json,cover_plan.json,props.json} to a scratch dir with Rim v4 `height_2m.r16` (sha 57fd7601), then run:
`DESERT_DATA_DIR=<dir> DESERT_PROPS_IN=<dir>/props.json python -I tools/desert/bake_nav.py`

Expected: the class sha256 values in `<dir>/nav_index.json` equal data/v67/desertrim/nav_index.json:

| class | sha256 (first 16) | open cells |
|---|---|---|
| soldier | b4373324287d6ca8 | 34,860,714 |
| ghost | 9d20b433fe404026 | 7,944,894 |
| wraith | d1e59e3251f5084d | 7,516,961 |
| locust | 47a492ebc380ec68 | 7,775,806 |
| scarab | 4ea0815864f08fa5 | 5,341,381 |

Cloud result: all 5 equal (proof_bake_identical/). If they differ, stop: the PC bake tool or its numpy/scipy differ.

## 2. Make the 9 props files (5 min)
Follow the docstring in tool/make_arms.py: `t1_dump.gd` per arm, `base.json` = ridgefix props, then `make_arms.py`.

Expected props sha256 (first 16) for each file:

| arm | props sha16 |
|---|---|
| base | 1cd9962584c19d5b |
| F2 | 63ff670eb9a9f463 |
| F3 | ed8b32bf39905777 |
| F4 | 2aaa20b30ace5fbd |
| F5 | c14913bc8a1cf4de |
| ALL_noF4 (Monday) | 0ee9efc9801ca1dd |
| ALL | 823591044a2ff9fe |
| MONDAY_RS | 3c125950ecc8f005 |
| RED_wall | b3191d17169a9ba1 |

**Caveat:** if JSON float printing differs between machines, the shas can differ while the content is equal. In that case compare row counts (33,478 base; +32 F5; +728 F4; +1,650 ringshape) and continue.

## 3. nav_check on Rim v4 heights: must match the cloud EXACTLY (3 min per arm)
Run `HEIGHT=<Rim v4 57fd7601> tool/nav_check.sh base.json out/base`, then `tool/nav_check.sh <arm>.json out/<arm> out/base` for each arm.

Expected:
- Every NAVWALK and NAVCMP line equals runs/<arm>/nav_check_out.txt.
- Every value in out/<arm>/grid.json equals runs/<arm>/grid.json: ring open cells, ring_open_sha256 and closed/opened vs base.
- Every nav_<class>.bin sha equals the table below.

| arm | props sha16 | class | ring open cells | ring open sha16 | nav_<class>.bin sha16 |
|---|---|---|---|---|---|
| base | 1cd9962584c19d5b | soldier | 3,676,178 | 5dcbc2d662142156 | 4ca7f923ba37891f |
| base | 1cd9962584c19d5b | ghost | 824,072 | 8937794427a90f73 | 92f856a705a8b987 |
| base | 1cd9962584c19d5b | wraith | 799,091 | e6897521b0cbe1e8 | 600eabe302e2119d |
| base | 1cd9962584c19d5b | locust | 792,113 | fd03bbe128119f96 | 71cbec4f37d9aa30 |
| base | 1cd9962584c19d5b | scarab | 572,396 | 06237e4c08122545 | 1ff37676ce9a7455 |
| F2 | 63ff670eb9a9f463 | soldier | 3,676,478 | d3c16e602a04dc2e | 6fbd6c31c5f1d7e7 |
| F2 | 63ff670eb9a9f463 | ghost | 826,564 | 4e595e8efb45d515 | f3c8f9e8edfe7f1a |
| F2 | 63ff670eb9a9f463 | wraith | 802,254 | 719f9a913aa892ec | 906d72c35dec0f27 |
| F2 | 63ff670eb9a9f463 | locust | 795,631 | b78bc70a6ff5c02f | 348fd370c8233d2c |
| F2 | 63ff670eb9a9f463 | scarab | 574,040 | 1295279861bd2a37 | 6f0f3fc3eb86a6d3 |
| F3 | ed8b32bf39905777 | soldier | 3,674,546 | 503f6389ea862fc7 | 06cfac457d4fc466 |
| F3 | ed8b32bf39905777 | ghost | 823,237 | 561937389340e663 | 62687d69741aae0c |
| F3 | ed8b32bf39905777 | wraith | 798,160 | 99d82a9b4eb94393 | 766587d7595a60b4 |
| F3 | ed8b32bf39905777 | locust | 791,075 | e98bb034364a5b12 | e1ef2a8fac092b6b |
| F3 | ed8b32bf39905777 | scarab | 570,457 | 5d96cf87b9827dad | 500d2ee16c0bfecc |
| F4 | 2aaa20b30ace5fbd | soldier | 3,669,373 | 608c25503994ba9f | dd42361776e6385f |
| F4 | 2aaa20b30ace5fbd | ghost | 814,582 | 38b29cc614c15b38 | 47f1c4d54b002ac4 |
| F4 | 2aaa20b30ace5fbd | wraith | 787,700 | ffbf199ca0956494 | e14225684920c670 |
| F4 | 2aaa20b30ace5fbd | locust | 779,490 | 3cc417e5249d0865 | beb81715ea54f032 |
| F4 | 2aaa20b30ace5fbd | scarab | 557,209 | 6cb27b4de54b50cc | 0630b88db00be97f |
| F5 | c14913bc8a1cf4de | soldier | 3,674,249 | 49b212dc7ce4dc13 | 74aaaf22a77fcd25 |
| F5 | c14913bc8a1cf4de | ghost | 822,914 | 90630a61cd48b530 | ed8f80a8a3bcbd69 |
| F5 | c14913bc8a1cf4de | wraith | 797,764 | e2710c1967eddf87 | 799a1c311ac45e03 |
| F5 | c14913bc8a1cf4de | locust | 790,678 | 30b0595b9aed5905 | ba25ffce61ea6bcf |
| F5 | c14913bc8a1cf4de | scarab | 569,231 | 5a65a50dad136b74 | 2292dcaa68a59b22 |
| ALL_noF4 | 0ee9efc9801ca1dd | soldier | 3,672,090 | cf6fb2e6a5beb731 | 84efaad2f3a3b56d |
| ALL_noF4 | 0ee9efc9801ca1dd | ghost | 824,316 | 1fb437135874e559 | 34034a9d5c41b7f9 |
| ALL_noF4 | 0ee9efc9801ca1dd | wraith | 799,747 | 1ce4f5c2ef0d0d42 | 4e73dce2c0191b0d |
| ALL_noF4 | 0ee9efc9801ca1dd | locust | 792,873 | 1ac0bb88692bb2d8 | cc835f7d0be566a1 |
| ALL_noF4 | 0ee9efc9801ca1dd | scarab | 568,774 | fecfa73f4d4e3ba8 | 6d13b64295bb4a67 |
| ALL | 823591044a2ff9fe | soldier | 3,665,517 | 909a00fa2be3b8ee | 8a084c5fc4909498 |
| ALL | 823591044a2ff9fe | ghost | 814,893 | 03be6395ced41fc1 | 2ad52bbf7145b830 |
| ALL | 823591044a2ff9fe | wraith | 788,376 | f0b64d92246843ad | 678ab5b57d5ca3d4 |
| ALL | 823591044a2ff9fe | locust | 780,214 | 745fbac4590b074f | ba24757180e80c2c |
| ALL | 823591044a2ff9fe | scarab | 550,449 | fb9f52f90348a9cb | ccd405fe49b1461c |
| MONDAY_RS | 3c125950ecc8f005 | soldier | 3,566,765 | 53e924d00e9580c8 | 577d0c155f56f5a7 |
| MONDAY_RS | 3c125950ecc8f005 | ghost | 761,727 | 2a3fba79a37bd6c8 | 7fa4c705b80472f7 |
| MONDAY_RS | 3c125950ecc8f005 | wraith | 729,876 | 9a8795dd78582660 | 94f528acf9a14ec4 |
| MONDAY_RS | 3c125950ecc8f005 | locust | 717,263 | 6149fa29a5928979 | 7d331f8971f029f6 |
| MONDAY_RS | 3c125950ecc8f005 | scarab | 416,244 | 686a802da9a998f4 | 732c69dd4085b970 |
| RED_wall | b3191d17169a9ba1 | soldier | 3,652,353 | 77a3efe996d5595b | 95e963dafa5e4a91 |
| RED_wall | b3191d17169a9ba1 | ghost | 812,245 | ba5b672c6707fcd6 | f05eaf80afc53775 |
| RED_wall | b3191d17169a9ba1 | wraith | 786,414 | db446afbeb43dfd0 | 31f2e9071d0b1cd7 |
| RED_wall | b3191d17169a9ba1 | locust | 778,520 | bb4af7f2d4050b27 | 70575c0062314e86 |
| RED_wall | b3191d17169a9ba1 | scarab | 552,319 | 319117fc095f267e | d7132888c86849e2 |

## 4. nav_check on the ridgefix heights the game ships (5e9edd82): record, don't match
Run steps 3's commands with `HEIGHT=<data/v68/ridgefix/height_2m.r16>`; the props are the same files. The heights differ from Rim v4 by the ridgefix smooth (at most 1.5 m) and the SW runway, so cell counts will move a little.

What must still hold:
- **Foot, light vehicle, tank and Locust:** 64/64 reach in every arm, 0 stuck. With ringshape, the 90 and 112.5 deg vehicle detours stay under 2.0x.
- **NAVCMP NEW FAIL lines:** the same set as step 3, or fewer.
  - Expected set: F3, ALL_noF4 and ALL give beetle_walker 0 deg.
  - F2, ALL_noF4 and ALL give surv_titan_beetle_straight 67.5 deg.
  - MONDAY_RS gives beetle_walker on 12 bearings plus the 67.5 deg straight line.
  - RED gives 76.
- **Then copy ridgefix `height_2m.r16` to the cloud** (L0 -> /mnt/project-files/CRV17C/AA1/height_ridgefix.r16.zip) so these become exact cloud numbers too.

## 5. The shipping rebake (when a set goes ON)
No served nav folder exists yet for F2, F3, F5 or ringshape (README finding 3). For whichever ON set is approved, do this in order:
1. Write its props.json (step 2).
2. `DESERT_DATA_DIR=<served dir> DESERT_PROPS_IN=<props> python -I tools/desert/bake_nav.py` on the ridgefix heights.
3. Run `bake_nav.py --check`. Expected: `DESNAV-FRESH: PASS`.
4. Stamp the switch set and props sha (ringcover's `stamp` pattern).
5. Run nav_check (step 4 numbers).
6. Run the in-game snag row (on foot and in vehicles through the 3 worst bearings in walk.json).

For F4 the existing commands stand (`ringcover_v70.py merge` -> bake -> `stamp`). If F2 is also ON, apply F2's moves to the props before the merge; ringcover's bake does not include them (X1).

## 6. Red (must FAIL)
Run RED_wall.json through step 3. Expected: `NAVCMP RESULT FAIL: 76 new failures`, and foot, light vehicle, tank and Locust 16/16 refused each.
