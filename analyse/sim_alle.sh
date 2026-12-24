#!/bin/sh
# Hauptsimulation in Blöcken zu 100 Beständen (etwa 1 bis 2 Minuten je Block, zusammen etwa 1 Stunde), 2 Prozesse
for s in $(seq 20001 100 20901); do for w in kette klein ruhig stetig basis schub sprung kalender; do echo "$w $s"; done; done |
   nice xargs -P 2 -L 1 sh -c 'timeout 600 Rscript analyse/sim_haupt.R "$0" "$1" 100'
