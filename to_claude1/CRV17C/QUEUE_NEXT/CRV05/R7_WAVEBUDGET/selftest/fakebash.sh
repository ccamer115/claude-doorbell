#!/bin/bash
# fake play_lock run: prints cycle lines + SURV-PEAK per arm; FAKE_P95, FAKE_DIFF, FAKE_NOTAG knobs
arm=$REACH_WAVEBUDGET_V70
tag=""; [ "$arm" = on ] && [ -z "$FAKE_NOTAG" ] && tag=", budget 20/26 (wavebudget_v70)"
for c in 0 1 2; do
  if [ "$arm" = on ]; then b=10; e=10; [ -n "$FAKE_DIFF" ] && [ $c = 2 ] && [ -f /tmp/wbt/seen ] && e=9; h=""; else b=8; e=7; h=" GOVERNOR HOLD"; fi
  echo "SURVIVAL 2$c:00 ENDLESS cycle $c: +0 Spirits queued, +$b Dragonflies (0 up, want $b), +$e Titan Beetles (0 out, want $e), frame 1$c.5 ms, draws 800$h$tag"
done
[ "$arm" = on ] && touch /tmp/wbt/seen
p95=${FAKE_P95:-14.10}; r=PASS; [ "${p95%%.*}" -ge 17 ] && r=FAIL
echo "SURV-PEAK: $r (9000 frames over 150 s past 20:00; frame ms p50 11.00 p95 $p95 p99 18.00 worst 40.00; fps at p50 91; draw calls p50 700 p95 850 max 900; peak alive 120, Spirits up 2, Dragonflies up 10, Titan Beetles out 10; governor holds 0; renderer forward_plus)"
