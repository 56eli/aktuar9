#!/bin/sh
# Simulationsweg in Blöcken zu 100 Beständen (2 bis 4 Minuten je Block), 2 Prozesse
for s in $(seq 20001 100 20901); do for w in kette klein ruhig stetig basis schub; do echo "$w $s"; done; done |
   nice xargs -P 2 -L 1 sh -c 'timeout 900 Rscript analyse/sim_weg.R "$0" "$1" 100'
