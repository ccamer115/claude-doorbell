# counts shader compiles (Mesa MESA_GLSL=dump) between game log lines; 2 shaders (vert+frag) = 1 program
/^\( function main/ { n++; next }
/^(A19|LITKEY|WFXWARM|WARMSWEEP|DESLOAD|DESERTGAME|SURV|FIRSTSHOT|SCRIPT ERROR|ERROR|   at:|rc=|DESSTORM|FRAMEMARK|LK )/ { if (n) { printf "PROGRAMS %d\n", n/2; tot += n/2; n = 0 } print; fflush(); next }
END { if (n) printf "PROGRAMS %d\n", n/2; printf "PROGRAMS_TOTAL %d\n", tot + n/2 }
