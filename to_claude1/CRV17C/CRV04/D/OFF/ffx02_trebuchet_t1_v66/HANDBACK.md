# ffx02_trebuchet_t1_v66: removal candidate, dead while E2 is ON (14:45Z 14 Dec, date -u, cloud)
- Read through the models/vulture row's "flag" field and craft/vulture's "needs". loader.model('vulture') picks vulture_e2 whenever e2() is on (loader.gd:68), and craft('vulture') skips 'needs' when e2() (loader.gd:52). ffx02_trebuchet_e2_v66 is ON (E2 approved by Costa 7 Dec), so T1 is never used.
- Goes with the ffx02_trebuchet_merge_v66 removal (dc6bd071). A follow-up diff removes the flag, the models/vulture T1 row and the craft/vulture 'needs' key, on Claude1's OK.
- Date: remove Wed 16 Dec with dc6bd071 if Claude1 lands it; T1 art files stay as archive.
