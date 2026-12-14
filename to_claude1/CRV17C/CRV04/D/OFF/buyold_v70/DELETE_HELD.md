# buyold_v70 delete: LAND AFTER TONIGHT'S PLAY (2026-12-14T16:53Z)
Ruling: REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md item 4 (16:50Z): delete the hidden "(old)" Warthog/Mongoose buy cards after tonight's play.
- Diff: buyold_DELETE_on_fec5a422_LAND_AFTER_TONIGHTS_PLAY.diff. apply-check is OK on clean fec5a422.
  - In data/v58/req.json it removes the flags table entry buyold_v70 and the two card rows ("Warthog (old)" factory_rover, "Mongoose (old)" n07_b9), and updates _buy_v70_doc.
  - In swreg it removes the entry and updates the buynew note.
  - It adds the gauge tests/v70buyold/g_buyold.gd.
- Loader-default check: the V58 loader defaults a MISSING flag to ON, so deleting only the flags line would bring both old cards back. That is why the card rows are deleted in the same diff. Nothing reads buyold_v70 after it.
- Gauge (forces REACH_BUYOLD_V70=on):
  - After the diff: PASS, 34 cards, Coyote and Jackrabbit present, no old card.
  - Red (base tree, env on): BO-2 FAILs, because both old cards come back.
- PLAY_SAFE: drop the line REACH_BUYOLD_V70=on. Nothing reads it after this diff.
