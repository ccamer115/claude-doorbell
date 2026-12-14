#!/bin/bash
# fake six_launch.sh: writes a host log with SIX-JOIN + SIXHOLD samples. P7 fps = FAKE_P7 (default 97), P6 = 100; seatcap off caps at 6.
label=$2; n=${SIX_N:-6}; got=$n; [ "$REACH_SEATCAP_V70" = off ] && [ $n -gt 6 ] && got=6
fps=100; [ $n -eq 7 ] && fps=${FAKE_P7:-97}
mkdir -p logs; { [ $got -ge $n ] && echo "SIX-JOIN host PASS: $got of $n players in 70 s (wait 600 s)" || echo "SIX-JOIN host FAIL: $got of $n players in 240 s (wait 240 s)"
for t in $(seq 5 5 300); do echo "SIXHOLD t=$t host roster $got fps $((fps - (t % 3))) wire_out 1000 B/s shot_pkts 0 shot_bytes 0 scripted 0 soldiers 80"; done; } > logs/${label}_i0.txt
echo "six_launch $label done"
