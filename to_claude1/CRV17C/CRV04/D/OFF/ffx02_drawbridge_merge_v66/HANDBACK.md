# ffx02_drawbridge_merge_v66: STAYS OFF, tied to ffx02_drawbridge_r4b_v66 (backlog row 52) (14:19Z 14 Dec, date -u, cloud)
- It is the merge_flag of the Drawbridge R4b model swap row (models/pelican). loader.model() only reads it when ffx02_drawbridge_r4b_v66 is ON, and that flag is OFF.
- The decision belongs to row 52: if the R4b swap goes ON, this goes ON with it (the merged R4b, 383 -> 14 draws). If R4b is retired (the live Drawbridge is D77 R4 + drbc12/pelmerge), both flags and the models/pelican row are removed together.
