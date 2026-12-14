<#
PC_ROWS_TUE.ps1 - Tue 15 Dec 2026 PC rows (Y9, from X7 PC_ROWS_TUE_2026-12-15.md). Fiction: a video game. Claude2 cloud, 14 Dec.
Run from the game tree root (PC main e7219965 + tonight's stack). One Godot at a time: rows run one after another.

  powershell -ExecutionPolicy Bypass -File PC_ROWS_TUE.ps1 -Block A -Godot C:\path\Godot_v4.7.2-stable_win64_console.exe
  ... -Preflight -Block ALL   (which rows will SKIP: files missing, and the diff to apply)
  ... -Block B            (or C, D, E, ALL)      ... -Only A1,B5      ... -List (print rows, run nothing)      ... -NoReds (on-arms only)

Per row: SKIP when a file it needs is not in the tree (the message names the diff to apply); MANUAL rows print what to do and are
not judged; RECORD rows run and keep the log (a number to read, no verdict beyond the exit code).
A judged row PASSES when its ON arm exits 0 (and prints its pass text, if the row has one) AND every red arm FAILS.
A red that passes = "RED-NO-BITE" = FAIL. A timeout = TIMEOUT = FAIL (look at the log).
Exit code: 0 = no FAIL/TIMEOUT in the rows run; 1 = at least one; 2 = bad arguments.
Logs + results.tsv: logs_pcrows\<stamp>\ under the tree root.
#>
param(
  [string]$Block = "A",
  [string[]]$Only = @(),
  [string]$Godot = $env:GODOT,
  [string]$Python = "python",
  [string]$Bash = "C:\Program Files\Git\bin\bash.exe",
  [string]$PlaySafeBat = "PLAY_SAFE.bat",
  [switch]$List,
  [switch]$NoReds,
  [switch]$Preflight
)
$ErrorActionPreference = "Stop"
$Only = @($Only | ForEach-Object { $_ -split "[, ]+" } | Where-Object { $_ })
$Root = (Get-Location).Path
if (-not $List -and -not $Preflight -and [string]::IsNullOrEmpty($Godot)) { Write-Host "Give -Godot <Godot_v4.7.2 console exe> (or set GODOT)."; exit 2 }

function GA([string]$script, [string[]]$a = @(), [hashtable]$e = @{}, [string[]]$pre = @("--headless")) {
  return @{ Exe = "godot"; Args = ($pre + @("--path", ".", "--script", "res://$script") + $(if ($a.Count) { @("--") + $a } else { @() })); Env = $e } }
function PA([string[]]$a, [hashtable]$e = @{}) { return @{ Exe = "python"; Args = (@("-I") + $a); Env = $e } }
function SA([string[]]$a, [hashtable]$e = @{}) { return @{ Exe = "bash"; Args = $a; Env = $e } }
function Row($id, $blk, $title, $on, $reds = @(), $want = "", $needs = @(), $diff = "", $min = 15, $kind = "judge", $note = "") {
  return [pscustomobject]@{ Id = $id; Block = $blk; Title = $title; On = $on; Reds = $reds; Want = $want; Needs = $needs; Diff = $diff; Min = $min; Kind = $kind; Note = $note } }
function Man($id, $blk, $title, $note) { return (Row $id $blk $title $null @() "" @() "" 0 "manual" $note) }
$RIM = @{ REACH_DESERTRIM_V67 = "on" }

$ROWS = @(
 # ---- A. gates and goldens first ----
 (Row A1 A "Golden 6/6 on the stack" (PA @("tests/golden/run_golden.py","check")) @() "" @("tests/golden/run_golden.py") "" 30 judge "boot_world may move only for re-records named in the stack")
 (Row A2a A "swreg check" (PA @("tools/v70/swreg/swreg.py","check",".")) @() "" @("tools/v70/swreg/swreg.py") "" 5)
 (Row A2b A "dupkeys check" (PA @("tools/v70/dupkeys/dupkeys.py","check",".")) @() "" @("tools/v70/dupkeys/dupkeys.py") "" 5)
 (Row A2c A "PLAY_SAFE gate vs your bat" (PA @("tools/v70/cut/playsafe_gate.py",".",$PlaySafeBat)) @() "" @("tools/v70/cut/playsafe_gate.py",$PlaySafeBat) "" 10)
 (Row A2d A "warnscan gate (v70 warnings 0)" (PA @("tools/v70/warnscan/warnscan.py","gate",$Godot,".")) @() "" @("tools/v70/warnscan/warnscan.py") "W7 V8 warnsweep3 diff" 10)
 (Row A2e A "approved sounds only" (PA @("tools/rules/v70_sound_approved.py")) @() "" @("tools/rules/v70_sound_approved.py") "Q28 n60 redo diff" 5)
 (Row A2f A "lint (expect only the 2 stale tools, fixed by W7)" (SA @("tests/v70lint/lint.sh")) @() "" @("tests/v70lint/lint.sh") "CRV17C/QUEUE_NEXT/Q25/q25_lint_on_main_3b73c817.diff (git apply -3)" 10)
 (Row A3a A "poseguard gauge (needs CRV17B DLL pair in bin\)" (GA "tests/v70poseguard/poseguard.gd") @((GA "tests/v70poseguard/poseguard.gd" @() @{REACH_POSEGUARD_V70="off"})) "" @("tests/v70poseguard/poseguard.gd") "" 10)
 (Row A3b A "sightcast gauge (DLL 1.1+)" (GA "tests/v70sightcast/sightcast_gauge.gd") @((GA "tests/v70sightcast/sightcast_gauge.gd" @() @{REACH_SIGHTCAST_V70="off"}), (GA "tests/v70sightcast/sightcast_gauge.gd" @() @{REACH_SIGHTCAST_CONTROL="fakeerr"})) "" @("tests/v70sightcast/sightcast_gauge.gd") "" 10)
 (Row A3c A "native stamp check" (PA @("tools/v70/nativestamp/native_stamp.py","check",".")) @() "" @("tools/v70/nativestamp/native_stamp.py") "CRV17C/QUEUE_NEXT/X8/X8_nativestamp_v70_on_e7219965.diff" 5)
 (Row A4 A "replay determinism (brainfixlag)" (PA @("tests/v70replay/replay_gauge.py","--secs=60") @{GODOT=$Godot}) @((PA @("tests/v70replay/replay_gauge.py","--secs=60","--control=off") @{GODOT=$Godot})) "" @("tests/v70replay/replay_gauge.py") "U9 diff" 30)
 (Man A5 A "R2K cloud-only reds batch" "Run each test in CRV17C/QUEUE_NEXT/R2K/triage_redthread/README.md table with -- --scenario=merge02_reach. Any still red = real, back to that table.")
 (Row A6 A "error sweep with real art (10-min play log)" (GA "tests/v70approvedsnd/g_playlog.gd" @("--secs=600") @{} @("--audio-driver","Dummy","--fixed-fps","60")) @() "" @("tests/v70approvedsnd/g_playlog.gd") "" 25 record "grep the log for SCRIPT ERROR / ERROR: expect 0 new (rifle.gd / vehicle_v58 cloud lines gone). Doubles as B18's ON arm.")
 (Man A7 A "Hangar twice" "VERIFY_SECTIONS_ONLY='^HANGTWICE' bash ci/verify.sh after R2N tier 1+2+2b: 3 rows green.")
 # ---- B. logic rows ----
 (Row B1a B "AAR close probe (aarexit)" (GA "tests/v68aaridge/probe_aaridge.gd" @() @{REACH_AAR_RIDE_ROWS="on"}) @((GA "tests/v68aaridge/probe_aaridge.gd" @() @{REACH_AAR_RIDE_ROWS="on"; AAR_CLOSE_RED="trapped"})) "AAR-CLOSE.*PASS" @("tests/v68aaridge/probe_aaridge.gd") "" 20 judge "send back the 'AAR ride ... fates' and 'lost its driver' lines")
 (Row B1b B "aarexit gauge" (GA "tests/v70aarexit/g_aarexit.gd") @((GA "tests/v70aarexit/g_aarexit.gd" @("off"))) "" @("tests/v70aarexit/g_aarexit.gd") "PC2 aarexit diff" 10)
 (Row B2d B "Bastion on Rim: drive" (GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="drive"} + $RIM)) @((GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="drive"; REACH_BASTIONDRIVE_V70="off"} + $RIM))) "" @("tests/v70bastion/g_bastion.gd") "PC5 diff" 15 judge "D8 rider was flaky in the cloud: rerun once before calling it red")
 (Row B2n B "Bastion on Rim: nav" (GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="nav"} + $RIM)) @((GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="nav"; REACH_BASTIONNAV_V70="off"} + $RIM))) "" @("tests/v70bastion/g_bastion.gd") "PC5 diff" 15)
 (Row B2a B "Bastion on Rim: aa" (GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="aa"} + $RIM)) @((GA "tests/v70bastion/g_bastion.gd" @() (@{BASTION_PART="aa"; REACH_BASTIONAA_V70="off"} + $RIM))) "" @("tests/v70bastion/g_bastion.gd") "PC5 diff" 15)
 (Row B3 B "respawnauth pair (CHEAT/REALFALL/HOSTKILL)" (SA @("tests/v70respawnauth/run_pair.sh") @{GODOT=$Godot}) @() "" @("tests/v70respawnauth/run_pair.sh") "" 20 judge "REALFALL failing with the switch off too = rig, not respawnauth")
 (Man B4 B "Fly-in crash-land Marines" "Fly the fly-in into the sand fast, climb out mid-slide: 4 Marines appear after the hull stops, alive.")
 (Row B5 B "Seraph landing (bfland)" (GA "tests/v66bfflight/probe_seraph.gd" @("--craft=seraph") @{} @("--headless","--fixed-fps","60")) @((GA "tests/v66bfflight/probe_seraph.gd" @("--craft=seraph") @{REACH_BFLAND_V70="off"} @("--headless","--fixed-fps","60"))) "landing_solution ok" @("tests/v66bfflight/probe_seraph.gd") "bfland diff" 10 judge "then one hand landing + one dune slope < 25 deg")
 (Row B6 B "Pelican i93/i94 (PEL93)" (GA "tests/v67pel93/probe_pel93.gd") @((GA "tests/v67pel93/probe_pel93.gd" @() @{REACH_PELSITEPAINT_V66="off"})) "PEL93: PASS" @("tests/v67pel93/probe_pel93.gd") "" 10 judge "also: certutil -hashfile assets\official\UNSC\craft\pelican_d77\air01_r4\D77_Pelican_AIR01_R4.glb SHA256 = 7fdb73af...")
 (Row B7 B "Moth gauge (lightcap + zkeepsink)" (GA "tests/v68moth/gauge_moth.gd" @("--craft=banshee","--hz=60,30") $RIM) @((GA "tests/v68moth/gauge_moth.gd" @("--craft=banshee","--hz=60,30") (@{REACH_LIGHTCAP_V70="off"} + $RIM)), (GA "tests/v68moth/gauge_moth.gd" @("--craft=banshee","--hz=60,30") (@{REACH_ZKEEPSINK_V70="off"} + $RIM))) "" @("tests/v68moth/gauge_moth.gd") "R8 lightcap/zkeepsink diff" 15)
 (Row B8 B "Stallpair flown: sf_fly" (GA "tests/v69stallflight/ri_stallflight.gd" @("--row=sf_fly") $RIM @("--audio-driver","Dummy")) @((GA "tests/v69stallflight/ri_stallflight.gd" @("--row=sf_fly","--control=off") $RIM @("--audio-driver","Dummy"))) "" @("tests/v69stallflight/ri_stallflight.gd") "Q20 stallpair diff" 20 judge "also by hand: Treb cap 150, Ballista Shift 235, Ballista hover->flight with Shift, Treb heavy push to 32 m/s; flight_tape re-record")
 (Row B9a B "geardmg gear_core (with geardmg ON HELD diff)" (GA "tests/v67gear/gear_core.gd") @((GA "tests/v67gear/gear_core.gd" @() @{GEAR_CORE_CONTROL="nozone"}), (GA "tests/v67gear/gear_core.gd" @() @{GEAR_CORE_CONTROL="nodrive"})) "" @("tests/v67gear/gear_core.gd") "W6 geardmg_v67_ON_on_cdd5b0f4_HELD.diff" 15 judge "PASS -> geardmg ON in the 15 Dec cut")
 (Row B9b B "geardmg gear_pair" (GA "tests/v67gear/gear_pair.gd") @() "" @("tests/v67gear/gear_pair.gd") "W6 geardmg HELD diff" 15)
 (Man B10 B "Gear low (gearlow_v70)" "Trebuchet low fast pass under 10 m: gear does not auto-retract; a crash is hull contact only.")
 (Row B11 B "FFX02 movers (ON HELD diff)" (GA "tests/v66ffx02/unit_ffx02_movers.gd") @((GA "tests/v66ffx02/unit_ffx02_movers.gd" @("--red=off"))) "" @("tests/v66ffx02/unit_ffx02_movers.gd") "W6 ffx02_movers_v66 HELD diff" 10 judge "PASS -> ON in the 15 Dec cut")
 (Man B12 B "Fallguard Rim basin" "Drive a vehicle into a Rim basin below -45 m: no teleport.")
 (Man B13 B "Strike range ring (LAN pair)" "Joiner calls a strike just inside the ring (fires) and just past it (refused line, no points spent).")
 (Man B14 B "Storm queue stand-down" "Survival to 20:00 with troops alive: 'ENDLESS stand-down: D ...'; REACH_STORMQ_V70=off: no STORM WAIT line.")
 (Row B15 B "Save round trip ONESAVE59" (GA "tests/v59/test_onesave.gd" @("--scenario=merge02_reach","--arm=round")) @((GA "tests/v59/test_onesave.gd" @("--scenario=merge02_reach","--arm=round","--control=off"))) "ONESAVE59: PASS" @("tests/v59/test_onesave.gd") "" 15)
 (Row B15b B "sessfresh gauge" (GA "tests/v70sessfresh/g_sessfresh.gd") @((GA "tests/v70sessfresh/g_sessfresh.gd" @() @{REACH_SESSFRESH_V70="off"}), (GA "tests/v70sessfresh/g_sessfresh.gd" @() @{REACH_BFINVERT_V66="off"})) "" @("tests/v70sessfresh/g_sessfresh.gd") "U8 diff" 5)
 (Row B16a B "airbrake (g19fix --arm=brake)" (GA "tests/v70g19fix/test_g19fix.gd" @("--arm=brake")) @((GA "tests/v70g19fix/test_g19fix.gd" @("--arm=brake") @{REACH_AIRBRAKE_V70="off"})) "" @("tests/v70g19fix/test_g19fix.gd") "" 10)
 (Row B16b B "dbstall50 (stallflight slowlevel)" (GA "tests/v69stallflight/stallflight.gd" @("--arm=slowlevel")) @((GA "tests/v69stallflight/stallflight.gd" @("--arm=slowlevel","--control=stall50"))) "" @("tests/v69stallflight/stallflight.gd") "" 10)
 (Row B16c B "hitfill (test_covkit)" (GA "tests/v58/test_covkit.gd") @((GA "tests/v58/test_covkit.gd" @() @{REACH_HITFILL_V70="off"})) "" @("tests/v58/test_covkit.gd") "" 15)
 (Row B16d B "remotewatch" (GA "tests/v70remotewatch/ri_remotewatch.gd") @((GA "tests/v70remotewatch/ri_remotewatch.gd" @() @{REACH_REMOTEWATCH_V70="off"})) "" @("tests/v70remotewatch/ri_remotewatch.gd") "" 15)
 (Row B16e B "vstate (ri_vsync)" (GA "tests/v70vsync/ri_vsync.gd") @((GA "tests/v70vsync/ri_vsync.gd" @() @{REACH_VSTATE_V70="off"})) "" @("tests/v70vsync/ri_vsync.gd") "" 15)
 (Man B17 B "NOSPIRIT log red" "Play log with REACH_DESERT_NOSPIRIT_V70=off prints the R22 line; ON does not.")
 (Row B18 B "approved sounds playlog (10 min)" (GA "tests/v70approvedsnd/g_playlog.gd" @("--secs=600") @{} @("--audio-driver","Dummy","--fixed-fps","60")) @((GA "tests/v70approvedsnd/g_playlog.gd" @("--secs=600") @{REACH_APPROVEDSND_V70="off"} @("--audio-driver","Dummy","--fixed-fps","60"))) "" @("tests/v70approvedsnd/g_playlog.gd") "" 25)
 (Man B19 B "Crash roll split" "g19fix_02 F windowed with REACH_CRASHPROF=on, Cicada 0 / 1 death: return the CRASH-ROLL-SPLIT timings.")
 (Row B20 B "fuzz host + join" (SA @("-c","tests/v70fuzz/fz_host.sh pcrow && tests/v70fuzz/fz_join.sh pcrow") @{GODOT=$Godot}) @() "" @("tests/v70fuzz/fz_host.sh") "CRV17C/QUEUE_NEXT/R2E/R2E_fuzz_tests_on_main_3b73c817.diff (tests only)" 30)
 (Row B21 B "netpair suite" (SA @("tests/v70netpair/run_all.sh") @{GODOT=$Godot}) @() "NETPAIR GREEN" @("tests/v70netpair/run_all.sh") "CRV17C/Q14R7/W3W4/W3W4_combined_on_cdd5b0f4.diff (git apply -3)" 40)
 (Man B22 B "T9-fixed tests with art" "Run rim_drives, deslight, shadowlook once each: a FAIL must exit 1.")
 # ---- C. timing / memory (quiet PC; RECORD = numbers to read) ----
 (Row C1on C "AIBUDGET arm=on 100+200" (SA @("tests/v63/aibudget/run.sh","--arm=on","--ns=100 200") @{GODOT=$Godot}) @() "AIBUDGET:" @("tests/v63/aibudget/run.sh") "" 40 record "quiet PC; 3 runs each is the X7 ask: rerun this row 3 times")
 (Row C1sq C "AIBUDGET squad brain off" (SA @("tests/v63/aibudget/run.sh","--arm=on","--ns=100") @{GODOT=$Godot; REACH_SQUADBRAIN_V66="off"; REACH_SQUADDECIDE_V66="off"}) @() "AIBUDGET:" @("tests/v63/aibudget/run.sh") "" 20 record "W9 suspect 1")
 (Row C1gr C "AIBUDGET aigren off" (SA @("tests/v63/aibudget/run.sh","--arm=on","--ns=100") @{GODOT=$Godot; REACH_AIGREN_V70="off"}) @() "AIBUDGET:" @("tests/v63/aibudget/run.sh") "" 20 record "W9 suspect 2")
 (Row C1fm C "AIBUDGET aifiremove off" (SA @("tests/v63/aibudget/run.sh","--arm=on","--ns=100") @{GODOT=$Godot; REACH_AIFIREMOVE_V70="off"}) @() "AIBUDGET:" @("tests/v63/aibudget/run.sh") "" 20 record "W9 suspect 3")
 (Row C1hf C "AIBUDGET hitfill+nearmiss+friendreact off" (SA @("tests/v63/aibudget/run.sh","--arm=on","--ns=100") @{GODOT=$Godot; REACH_HITFILL_V70="off"; REACH_NEARMISS_V70="off"; REACH_FRIENDREACT_V70="off"}) @() "AIBUDGET:" @("tests/v63/aibudget/run.sh") "" 20 record "W9 suspects 4-5")
 (Man C2 C "Survadmit host to 15:30" "Survival host ON vs REACH_SURVADMIT_V70=off: fps p50/p99 + peak live. Decides survadmit ON 15 Dec.")
 (Man C3 C "AI-01 Q13 + J-23 frame rows" "CRV17C/QUEUE_NEXT/Q13/FRAME_COST_ROWS.md and J-23 rows 1-3 (set env explicitly). Each ON arm within 0.5 ms.")
 (Row C4 C "Terrain S1/S2 timing" @{ Exe = "cmd"; Args = @("/c","tests\v70rockrange\TIMING_TERRAIN_S1S2.bat"); Env = @{GODOT=$Godot} } @() "" @("tests/v70rockrange/TIMING_TERRAIN_S1S2.bat") "" 40 record "then J-42 rockfar arm D vs C, rockpal 4-arm, FTK walk (X7 C4)")
 (Man C5 C "Draw-merge 4" "citylod, vehcard, vehlot, vehparts each vs off on the pck walk: ON those that save draws without frame loss; rest removed 16 Dec.")
 (Man C6 C "DESTICK30" "30 Hz soldier tick vs 60: ON only if the frame wins and GAIT holds.")
 (Man C7 C "perf_v61 spikes" "SPIKES61 3-min --land windowed + GAIT/GAITR7, ON vs REACH_PERF_V61=off.")
 (Man C8 C "brainfixlag worst wait" "Frame row with brainfixlag ON: no frame over the 16 ms cap from the wait.")
 (Man C9 C "R2L call counts real" "python -I tools/v70/tickcost/instr.py <scratch copy> --scratch; R2L_TREE=<copy> tools/v70/tickcost/arm.sh on / off with 100 soldiers; gdprof the top 10.")
 (Row C10 C "ENDLESS memory drift (Titan Beetles) TOP PRIORITY" (GA "tests/v70drift/ri_drift.gd" @() @{} @()) @() "" @("tests/v70drift/ri_drift.gd") "CRV17C/QUEUE_NEXT/R2H/R2H_drift_probe_tests_only.diff" 40 record "then once with endless beetles max 0; flat without beetles = walker / terrain_collide")
 (Row C11 C "Memory why (headless half)" (GA "tests/v70memwhy/mem_why.gd" @() @{REACH_NOGRAB="1"}) @() "" @("tests/v70memwhy/mem_why.gd") "CRV17C/QUEUE_NEXT/R3_17_HOSTMEM/caps/memwhy/mem_why_probe_on_fec5a422.diff" 20 record "also run windowed (no --headless) and return both logs; never MW_TEXREAD")
 (Man C12 C "LAN memory A/B" "30-min host + joiner: sharecap on/off, growcap on/off (PS_GROWCAP=1), smlogcap Kerel soak tests/v70memsoak/ri_kerelsoak.gd -- --mins=30.")
 (Row C13 C "Leaks with troops" (SA @("tests/v70leaks/lk.sh","pcrow") @{GODOT=$Godot; LK_S="1500"; LK_EVERY="100"}) @((SA @("tests/v70leaks/lk.sh","pcred") @{GODOT=$Godot; LK_S="1500"; LK_EVERY="100"; LK_RED="plant"})) "" @("tests/v70leaks/lk.sh") "" 40)
 (Man C14 C "Tilecap frame" "Terrain cap A/B on the real heights; rebuild cost per tile within noise.")
 (Man C15 C "NOSPIRIT G200 + cold load" "G200 walk off vs on; load ledger cold + warm. ON <= OFF.")
 (Man C16 C "Rest of Q27 timing" "Q27 B5, B10-B13, B15 (snapchunk, i132 rows.sh, tacmap shader, joiner-hit, bastion frame, packsign boot).")
 # ---- D. LAN pairs ----
 (Man D1 D "PLAY_SAFE A/B + mixed build" "Q27 C1, C3.")
 (Man D2 D "Seat swap / confirm / claims" "Q27 C2, C8; seatconfirm race.")
 (Man D3 D "Respawn / cmdbudget / lanbind" "Q27 C4-C6.")
 (Man D4 D "45+ vehicles" "Joiner sees all move; REACH_VSNAPCHUNK_V70=off freezes past row 41.")
 (Man D5 D "Marines buy/follow, holdwalk" "Q27 C9-C12.")
 (Man D6 D "Bastion LAN rider" "Joiner on deck while it drives: carried.")
 (Man D7 D "Real-model rejoin crew" "Rejoin with a Millipede/Scorpion crew: Marines carried.")
 (Man D8 D "Far joiner cost" "Joiner 400 m away; host p95 with desfarall/rockall within 0.5 ms.")
 # ---- E. looks + laptop ----
 (Man E1 E "CROSSBOW_SWAP_LOOK" "W6 crossbow_merge + crossbow_fx HELD diffs; board it. Lands on pass by 14:00Z.")
 (Man E2 E "DRAWBRIDGE_R4B_LOOK" "W6 drawbridge_merge + r4b HELD diffs. FAIL -> both removed 16 Dec.")
 (Man E3 E "TREB_FX look" "W6 ffx02_trebuchet_fx HELD diff.")
 (Man E4 E "ELEPHANTDROP look" "New wall line on the demo map.")
 (Man E5 E "units_skin look + 100-soldier row" "skinfold ON.")
 (Man E6 E "tacmapreal splat" "OFF_REASON.md R1-R4 windowed.")
 (Man E7 E "Gun binds" "GUNLOOK-BINDS: 11 binds; recoil/rotary/salvo bind list.")
 (Man E8 E "Listen rows" "Base guns, craft guns 3D at the muzzle, TREBMISSILE-FILM.")
 (Man E9 E "Ghost/Moth/Dragonfly bolts" "boltspeed / firerate / lightbolt look.")
 (Man E10 E "Drawbridge fire + hudcentre" "RMB pairs cockpit + chase; borecache + hudc windowed + perf walk.")
 (Man E11 E "BALLISTA_FX" "Only after a FAN_TILT_L/R socket remap; else removed 16 Dec.")
 (Man E12 E "Pelsite LIP95 + crashbake" "LIP95 01g + frame; pattern_desert + clip.")
 (Man E13 E "Q27 looks D1-D10" "As Q27.")
 (Man L1 E "n18 storm ABAB (laptop)" "Laptop storm spike count: PASS -> ON, FAIL -> removed 16 Dec.")
 (Man L2 E "poolwarm Vulkan compiles (laptop)" "Laptop pipeline-compile count.")
 (Man L3 E "PACKSIGN-CUT" "First reach_build cut that ships raw_bundle.pck.sha256, then land packsign ON diff.")
)

$sel = $ROWS | Where-Object { ($Only.Count -gt 0 -and ($Only -contains $_.Id)) -or ($Only.Count -eq 0 -and ($Block -eq "ALL" -or $_.Block -eq $Block)) }
if ($List) { $sel | ForEach-Object { "{0,-5} {1} {2,-7} {3}" -f $_.Id, $_.Block, $_.Kind, $_.Title }; exit 0 }
if ($Preflight) {
  foreach ($row in $sel) { if ($row.Kind -eq "manual") { continue }
    $miss = @($row.Needs | Where-Object { -not (Test-Path (Join-Path $Root $_)) })
    if ($miss.Count) { "{0,-5} WILL SKIP: missing {1}{2}" -f $row.Id, ($miss -join ', '), $(if ($row.Diff) { " -> apply $($row.Diff)" } else { "" }) } else { "{0,-5} ready" -f $row.Id } }
  exit 0 }
if (-not $sel) { Write-Host "No rows for -Block $Block -Only $($Only -join ',')"; exit 2 }

$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$LogDir = Join-Path $Root (Join-Path "logs_pcrows" $stamp)
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$tsv = Join-Path $LogDir "results.tsv"
"id`tverdict`ttitle`tdetail`tlogs" | Set-Content -Path $tsv -Encoding utf8

function Run-Arm($arm, [int]$min, [string]$log) {
  $exe = switch ($arm.Exe) { "godot" { $Godot } "python" { $Python } "bash" { $Bash } default { $arm.Exe } }
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $exe; $psi.WorkingDirectory = $Root
  if ($PSVersionTable.PSVersion.Major -ge 7) { foreach ($a in $arm.Args) { [void]$psi.ArgumentList.Add([string]$a) } }
  else { $psi.Arguments = (($arm.Args | ForEach-Object { $x = [string]$_; if ($x -eq "" -or $x -match '[\s"]') { '"' + ($x -replace '"', '\"') + '"' } else { $x } }) -join " ") }   # Windows PowerShell 5.1
  $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.UseShellExecute = $false
  foreach ($k in $arm.Env.Keys) { $psi.Environment[$k] = [string]$arm.Env[$k] }
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
  $done = $p.WaitForExit([Math]::Max(1, $min) * 60000)
  if (-not $done) { try { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & taskkill /T /F /PID $p.Id | Out-Null } } catch {} ; $p.WaitForExit() }
  $text = "$($o.Result)`n$($e.Result)"
  ("# " + $exe + " " + ($arm.Args -join " ") + "`n# env " + (($arm.Env.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join " ") + "`n" + $text) | Set-Content -Path $log -Encoding utf8
  return @{ Timeout = (-not $done); Code = $(if ($done) { $p.ExitCode } else { -1 }); Text = $text }
}
function Ok($r, [string]$want) { return (-not $r.Timeout) -and $r.Code -eq 0 -and ([string]::IsNullOrEmpty($want) -or $r.Text -match $want) }

$bad = 0; $n = @{}
foreach ($row in $sel) {
  if ($row.Kind -eq "manual") {
    Write-Host ("[MANUAL]  {0} {1}: {2}" -f $row.Id, $row.Title, $row.Note)
    "$($row.Id)`tMANUAL`t$($row.Title)`t$($row.Note)`t" | Add-Content $tsv; $n["MANUAL"]++; continue }
  $miss = @($row.Needs | Where-Object { -not (Test-Path (Join-Path $Root $_)) })
  if ($miss.Count) {
    $why = "missing $($miss -join ', ')" + $(if ($row.Diff) { " -> apply $($row.Diff)" } else { "" })
    Write-Host ("[SKIP]    {0} {1}: {2}" -f $row.Id, $row.Title, $why)
    "$($row.Id)`tSKIP`t$($row.Title)`t$why`t" | Add-Content $tsv; $n["SKIP"]++; continue }
  Write-Host ("[RUN]     {0} {1} (watchdog {2} min) ..." -f $row.Id, $row.Title, $row.Min)
  $logs = @(); $l = Join-Path $LogDir "$($row.Id)_on.txt"; $logs += $l
  $r = Run-Arm $row.On $row.Min $l
  $verdict = ""; $detail = "on exit $($r.Code)"
  if ($r.Timeout) { $verdict = "TIMEOUT"; $detail = "on arm passed the watchdog" }
  elseif ($row.Kind -eq "record") { $verdict = $(if ($r.Code -eq 0) { "RECORD" } else { "FAIL" }); if ($row.Want) { $m = [regex]::Matches($r.Text, "(?m)^.*$($row.Want).*$") | ForEach-Object { $_.Value.Trim() }; $detail += "; " + ($m -join " | ") } }
  elseif (-not (Ok $r $row.Want)) { $verdict = "FAIL"; if ($row.Want -and $r.Code -eq 0) { $detail += "; pass text '$($row.Want)' not printed" } }
  else {
    $verdict = "PASS"; $i = 0
    if (-not $NoReds) { foreach ($red in $row.Reds) {
      $i++; $rl = Join-Path $LogDir "$($row.Id)_red$i.txt"; $logs += $rl
      $rr = Run-Arm $red $row.Min $rl
      $envs = ($red.Env.GetEnumerator() | Where-Object { $_.Key -like "REACH_*OFF*" -or $_.Value -eq "off" -or $_.Key -like "*CONTROL*" -or $_.Key -like "*RED*" } | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join " "
      if ($rr.Timeout) { $verdict = "TIMEOUT"; $detail += "; red$i timed out ($envs)" }
      elseif (Ok $rr $row.Want) { $verdict = "FAIL"; $detail += "; RED-NO-BITE red$i ($envs $($red.Args -join ' ')) passed" }
      else { $detail += "; red$i FAILS as it must (exit $($rr.Code))" } } }
  }
  if ($verdict -in @("FAIL","TIMEOUT")) { $bad++ }
  $n[$verdict]++
  if ($row.Note) { $detail += "; note: $($row.Note)" }
  Write-Host ("[{0}] {1} {2}: {3}" -f $verdict.PadRight(7), $row.Id, $row.Title, $detail)
  "$($row.Id)`t$verdict`t$($row.Title)`t$detail`t$($logs -join ';')" | Add-Content $tsv
}
Write-Host ""
$sumtxt = ($n.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name) $($_.Value)" }) -join ", "
$label = $(if ($Only.Count) { $Only -join ',' } else { $Block })
Write-Host "SUMMARY $label : $sumtxt"
"# SUMMARY $label : $sumtxt" | Add-Content $tsv
Write-Host "results: $tsv"
exit $(if ($bad -gt 0) { 1 } else { 0 })
