# N48: large text blobs + proposed LFS rules (LIST ONLY; Costa decides; no history rewrite)

Measured in the cloud tree (v7c, /root/w/o5). Caveat: this cloud git history is rebuilt from applied diffs, so it holds only the blobs of our
trees, not the PC repo's full history. A full-history list is a PC row: `git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | awk '$1=="blob" && $3>10000000'`.

## Text blobs over 10 MB (tracked at HEAD, and the only ones in this history)
| Size | File | Read by |
|--:|:--|:--|
| 29.7 MB | data/v62/kerel_floor/floor_kerel.json | fps/v62/kerel_floor/loader.gd, nav_kerel.gd |
| 12.1 MB | assets/v68/pelmerge/pelican77_skin.tscn | Pelican merged skin scene (tests/v68pelmerge/chk_load.gd) |

Next tier (5-10 MB, watch): data/v67/desertrim/props.json 5.2 MB, data/v68/ridgefix/props.json 5.1 MB.
No .gitattributes exists today.

## Proposed .gitattributes (for NEW commits only; existing history untouched)
```
# generated / baked data over ~5 MB
data/v62/kerel_floor/*.json filter=lfs diff=lfs merge=lfs -text
data/*/ridgefix/props.json filter=lfs diff=lfs merge=lfs -text
data/*/desertrim/props.json filter=lfs diff=lfs merge=lfs -text
# merged skin scenes (text .tscn with embedded arrays)
assets/v68/pelmerge/*_skin.tscn filter=lfs diff=lfs merge=lfs -text
```
Risks to weigh before saying yes: every clone then needs git-lfs; the PC build loop and the laptop mailbox copy files by path (LFS pointers would ship if a machine lacks git-lfs); GitHub LFS storage/bandwidth quota. A no-LFS alternative: keep these baked files out of git and fetch them with the build (like the r16 heightmaps today).

## Gate
None (report only, as the item says).
