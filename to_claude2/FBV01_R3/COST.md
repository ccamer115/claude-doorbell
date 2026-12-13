# Round 3 costs

The complete game payload shrank by **172,047 bytes**. The close repeat uses space inside the field atlas. Its incremental cost is zero additional textures, material slots, surfaces, draw passes or vertices. At 20 m, the Air Pad went from 316 to 285 draws and the Depot from 302 to 272. The shadow portions fell from 56 to 26 and 148 to 118 respectively.

### Storage measured in bytes

|Building|Game|Round 2|Round 3|Change from R2|
|---|---:|---:|---:|---:|
|Command|10,119,456|10,193,440|10,174,184|-19,256|
|Air Pad|12,129,744|4,809,568|4,715,916|-93,652|
|Depot|13,397,380|14,090,676|13,997,024|-93,652|
|Three models|35,646,580|29,093,684|28,887,124|-206,560|

- The two shared engine resources together went from 615,971 to 650,183 bytes. The fourteen game files including unchanged pilot support went from 43,503,549 to 43,331,502. Review films and evidence are excluded.
- Unique embedded artwork measured 1,245,006 → 1,151,349 bytes by SHA-256. Each portable GLB still contains its own images. The original Round 1 pilot added 38.719 MB to Command alone. [Current readback](evidence/checks.txt) · [Earlier comparison](evidence/baseline/checks.txt)
- The 07 / B tile uses 512² pixels in place of 128² within the 1024² colour, normal and material maps. It takes one quarter of each atlas. The trade is less space for secondary trims and repeated distant details. The 2048 × 512 lettering sheet and 1024² apron remain shared. [Close proof](stills/cmd_noon_legend.png)
- Godot measures 1,398,128 normal bytes and 699,064 packed material bytes including mipmaps. [Compression run](evidence/maps.log) · [Earlier isolated trials](evidence/baseline/compression.txt). Assuming RGBA8 with mips on the other sheets, the active set remains an estimated 12.67 MiB on Command alone, 18 MiB on either station alone and **18 MiB combined**, against the 144 MiB pilot estimate. Active material and texture identifiers match across uses in the [native log](evidence/r3.log). Source copies, import caches, temporary allocations and shadows are excluded. This estimate cannot measure peak VRAM. [Whole-process memory](evidence/memgate.csv) includes the rest of the map. Final scene runs reached 3.1–3.2 GB and exceeded the 2 GB process guide. The [capture audit](evidence/output_check.txt) verifies the images in the new imports.

### Survival at noon

Each cell reads game today → Round 2 → Round 3. These are draw calls from the same four cameras. The isolated [desk shadow trial](evidence/shadow.md) holds the finish fixed.

|Draws|Wide|Command 20 m|Air Pad 20 m|Depot 20 m|
|---|---:|---:|---:|---:|
|Total|831 → 917 → 876|927 → 933 → 932|263 → 316 → 285|251 → 302 → 272|
|Shadows|299 → 340 → 299|426 → 426 → 426|26 → 56 → 26|118 → 148 → 118|
|Command|11 → 13 → 13|11 → 13 → 13|0 → 0 → 0|0 → 0 → 0|
|Air Pad|45 → 48 → 48|3 → 6 → 6|25 → 28 → 28|0 → 0 → 0|
|Depot|13 → 15 → 15|0 → 1 → 0|0 → 0 → 0|13 → 15 → 15|
|Wall kit|0 → 0 → 0|0 → 0 → 0|0 → 1 → 0|0 → 0 → 0|
|Corners|27 → 27 → 27|0 → 0 → 0|0 → 0 → 0|0 → 0 → 0|
|Vehicles|14 → 14 → 14|0 → 0 → 0|2 → 2 → 2|0 → 0 → 0|
|Soldiers|284 → 284 → 284|348 → 348 → 348|0 → 0 → 0|0 → 0 → 0|
|Terrain rocks|75 → 75 → 75|88 → 88 → 88|83 → 83 → 83|88 → 88 → 88|
|Effects|4 → 4 → 4|1 → 1 → 1|0 → 0 → 0|0 → 0 → 0|
|Other geometry|59 → 97 → 97|50 → 50 → 50|127 → 146 → 146|32 → 51 → 51|
|Residual|0 → 0 → 0|0 → 0 → 0|0 → 0 → 0|0 → 0 → 0|
|Restored|831 → 917 → 876|926 → 932 → 932|263 → 315 → 285|251 → 302 → 272|

Each camera settles after the effects warm-up. Shadows are disabled first, then groups are hidden cumulatively. The next count is subtracted after each step. Restored shows the total after putting the scene back. Effects, soldier visibility and rocks can change between frames. Survival has no ring parts. The large early pilot swings came from temporary warm-up viewports. [Original trace](evidence/baseline/warmup.md) · [Group assignments](evidence/groups_r3.tsv)

The wall kit row’s single Round 2 draw is drift during successive group measurements. The survival layout contains no ring parts. The Air Pad total returned to 315 on restoration. The same-scene caster test saved 30 at each 20 m pose, and all nine close or station comparisons were pixel identical. In the wide frame one pixel exceeded a three-level change. The isolated wide test recovered 31 draws. The whole-scene 41-draw difference between the wide runs is larger than the isolated saving.

**Two exceptions.** In the 130 full-scene comparisons, 126 stayed level or fell. The 300 m Air Pad view rose by 13 and the service bay by seven, each at noon and in storm. [Independent repeat with shadow toggles](evidence/counter_test.md). The distance table uses the actual still frames. The group table above uses the separate subtraction sequence.

### Distance checks

|Building|2 m entry|2 m wall|20 m|60 m|300 m|
|---|---:|---:|---:|---:|---:|
|Command · noon|123 → 125 → 125|1070 → 1092 → 1077|926 → 931 → 931|829 → 849 → 834|339 → 365 → 365|
|Command · storm|125 → 127 → 127|1072 → 1094 → 1079|928 → 933 → 933|831 → 851 → 836|341 → 367 → 367|
|Air Pad · noon|234 → 284 → 254|230 → 280 → 250|263 → 315 → 285|121 → 160 → 145|191 → 202 → 215|
|Air Pad · storm|236 → 286 → 256|232 → 282 → 252|265 → 317 → 287|123 → 162 → 147|193 → 204 → 217|
|Depot · noon|952 → 1040 → 995|987 → 1075 → 1030|251 → 302 → 272|447 → 498 → 470|180 → 203 → 203|
|Depot · storm|954 → 1042 → 997|989 → 1077 → 1032|253 → 304 → 274|449 → 500 → 472|182 → 205 → 205|

Command uses its upper housing for the first close view. Ranges describe subject framing. [All 130 views, primitive totals and full ring](evidence/frames.md) · [Game today](evidence/game.log) · [Round 2](evidence/r2.log) · [Round 3](evidence/r3.log). Godot 4.7.2 Compatibility at 1280 × 720, fixed 30 fps steps with the world held. Weather uses the native storm at 0.62 depth and 0.5 gust with random flashes suppressed. [Camera script](evidence/r3review.gd)

### Visible mesh readback

|Building|Source triangles|Material slots|LOD0|LOD1|Far|Surfaces|
|---|---:|---:|---:|---:|---:|---:|
|Command|121464 → 129304 → 129304|3 → 5 → 5|102240 → 110080 → 110080|44416 → 54264 → 54264|2904 → 3316 → 3316|11 → 13 → 13|
|Air Pad|35844 → 39204 → 39204|3 → 6 → 6|35844 → 39204 → 39204|15290 → 6004 → 6004|1482 → 1564 → 1564|45 → 48 → 48|
|Depot|40684 → 48060 → 48060|3 → 5 → 5|40684 → 48060 → 48060|20720 → 23838 → 23838|4100 → 4128 → 4128|13 → 15 → 15|

One shadows-only proxy per building, excluded above. The last available count is used when a surface lacks a level. [LOD2 and other levels](evidence/lods.md)

### Incidental load observations in milliseconds

|Building|Game beside R2|Round 2|Game beside R3|Round 3|
|---|---:|---:|---:|---:|
|Command|54.769|92.056|56.580|49.669|
|Air Pad|183.842|123.989|186.737|51.136|
|Depot|137.492|113.765|127.171|60.977|

One observation per file through instantiation during each capture launch. The original loads first in each pair with deep resource cache ignored. No dedicated timed run. Machine load and disk cache were uncontrolled. The observation excludes family binding and layout merging.

gpt-6.3-astra | Reasoning: high
