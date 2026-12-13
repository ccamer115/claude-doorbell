# MAPSTUDY-4 job spec: rebuild Geonosis and Kashyyyk from pictures (13 Dec 2026)

Costa, 13 Dec 19:21Z, on the two Battlefront II (2017) reports: "which I really care for the most, it really doesn't feel like you know much about the maps. Or did proper research to look into dozens of photos and try and rebuild it from scratch." He is right: MAPSTUDY-2 and -3 used written descriptions only and no pictures. These two maps matter most to him. Redo both from visual evidence.

Maps: Geonosis (Galactic Assault, Trippa Hive / Pipeline Junction West) and Kashyyyk (Galactic Assault, Kachirho Beach). Also look at the same locations in other modes (Supremacy, Co-Op, Blast, Heroes vs Villains, Arcade), because they show areas and heights the assault mode walks past.

## Method (best method first: evidence before words)
1. **Collect at least 40 distinct views per map** before writing anything: gameplay videos (full-match walkthroughs, free-camera and no-HUD flythroughs, spectator footage, speedruns or "map tour" videos), official EA screenshots and trailers, fan wiki galleries, the in-game spawn and overview maps, concept art, and any developer talks or level-artist portfolios (DICE / Criterion artists on ArtStation often post overhead and breakdown shots). Use a real browser to open pages and step through videos; save the frame grabs you rely on.
2. **Evidence log** `EVIDENCE_<map>.csv`: one row per view: id, source link, time code, where the camera is and which way it looks, what it shows.
3. **Rebuild the layout from scratch** as your own overhead drawing, by cross-referencing views: place each feature only when at least two views agree. Mark each feature with its evidence ids. Then draw 3 to 5 side-on section sketches through the key places (beach to sea wall to huts; trench line; canyon; a tunnel; a wreck).
4. **Scale from things in the picture**: trooper height about 1.8 m, door heights, AT-TE about 13 m long and 5.7 m tall, MTT about 31 m long, LAAT about 17 m, AT-RT, and sprint timings from video (count seconds between two features at known sprint speed). Say which anchor each number came from.
5. **Then write the report**, same 9 sections as MAPSTUDY-3, but every row in the tables carries evidence ids, and each feature gets: size, how you get up or through, what it blocks, who fits.
6. **Start from Costa's first-hand description and check it**: Kashyyyk has huts you can go up, many broken vehicles you go under or around that make natural obstacles. Geonosis has trenches built in, rock features you must go around and cannot climb, natural barriers, canyons and cliffs that carve different pathways. Find these in the pictures, say where they are and how big. If a picture contradicts the earlier report, the picture wins; list every correction to MAPSTUDY-2 and -3.
7. **Embed the key frames** in the report (10 to 20 per map, each with its source link and a caption of what to look at). This is a private reference study; frames are references, never assets, and nothing is copied into the game.
8. End with "What to take for the 2 km ring round Firebase Anvil", 8 to 12 specific ideas with metres, each tied to a frame.

## Honesty rules
- Mark every number MEASURED (from an anchor in a frame, say which) or ESTIMATED.
- If a place cannot be found in any picture, say "not found", never fill it in.
- If the browser cannot load video sites from the cloud, say so at once in the broker thread so the job can move to a machine that can; do not fall back to text sources.

## Output
`/mnt/project-files/terrain-feel/study4/`: `MAPSTUDY4_geonosis.md`, `MAPSTUDY4_kashyyyk.md`, the two evidence logs, `frames/<map>/*.jpg` (under 300 KB each), overhead and section sketches as PNG, and `CORRECTIONS.md`. Models: Fable or Opus for the rebuild and judgement, Sonnet/Haiku helpers for collecting and logging views. Report to thread "Plan the desert terrain feel redo".
