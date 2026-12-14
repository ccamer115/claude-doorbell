# ffx02_bombard_fx_v66 -> ON. 14:19Z 14 Dec (date -u), cloud, main fec5a422
Why ON: it is the missing half of boostfx_v70, which is ON. boostfx_v70 lets the Bombard's boost reach its FFX-02 engine FX through the row's "boost_v70" (Costa: "boost weak, no FX"). But with this row OFF, the Bombard never had FFX-02 FX, so that part of boostfx did nothing on main. These FX are the approved FFX-02 propulsion driver (shaders + propulsion.gd, all in the tree).
- Diff (sha256 2254123a, 3 files): the data flag goes true in data/v66/ffx02/ffx02.json; new gauge tests/v70bombardfx/ (g_bombardfx.gd + stub_craft.gd).
- Gauge: the real bind.gd on a stand-in Bombard with FX_THRUST_L/R. BF-1 row, BF-2 FX built under the sockets (4 nodes), BF-3 boost passes [0.775, true, true]: PASS 3/3. Red REACH_FFX02_BOMBARD_FX_V66=off: FAIL 3/3.
- Fail-safe: if the live Longsword model lacks FX_THRUST_L/R, build() returns false, nothing is built and the generic plume stays (owns() false). Evidence that the sockets exist: assets/v66/craftw1/longsword-collision.json names FX_THRUST_L and FX_THRUST_R. The glb is not in the cloud.
- PLAY_SAFE: set "REACH_FFX02_BOMBARD_FX_V66=off" (please add).
- PC owed: a look clip from behind the Bombard (boost on/off; the projectile/FX rule) and a frame row ON vs off with a Bombard in view (shader FX).
- PC row date: Bombard look clip + frame row, Tue 15 Dec by 14:00Z.
