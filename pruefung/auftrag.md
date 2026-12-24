Refuting round <N>; <N> is the number in the line the owner pasted. You did not write this paper. Your one task: prove it wrong. Recompute, do not just read.
Paper: `paper/reserverisiko.tex` (German), with base-R functions in `R/`, tests in `tests/`, scripts in `analyse/`, results in `analyse/ergebnisse/*.csv`, plan in `analyse/plan.md`.
Question, verbatim (dskowasch, aktuar3#83): "Aus sicr kann ich die Quantile der Großschadensimulation ablesen. Ich brauche ein Paper dazu, wie ich von dort aus auf das gesamte Reserverisiko überleite. Wie könnte ich die Sonderschäden und die Basisschäden einfließen lassen. Und wie ist es mit den fehlenden Komponenten bei den Großschäden, z.B. stochastische Inflation und Modellfehler. Falls möglich, kann die Berechnung des Modellfehlers als zusätzliche Funktion in das Paket aufgenommen werden."
Work in your own clone: `git clone -q -b cl1/reserverisiko /srv/cl1/aktuar9 /srv/cl1/aktuar9-quellen/tmp/runden/runde<N>`, then cd there.
Setup: `export R_LIBS=/srv/cl1/aktuar9-quellen/lib:/srv/cl1/aktuar4-Rlib` (sicr 1.1.1 is installed there, its source is in `/srv/cl1/aktuar9-quellen/sicr`). Run R under `nice`, one process at a time, no command over 8 minutes. Do not rerun the full simulations (`analyse/sim_alle.sh`, `analyse/sim_weg_alle.sh`); use small blocks with new seeds from 50001. Write output to `/tmp`, never over `analyse/ergebnisse`. Install nothing. No LaTeX here: read the `.tex` and the committed PDF.
Do not fix, commit, push, comment or start workers. Do not write into the author's clone (`/srv/cl1/aktuar9`), except your report. Do not read earlier reports in `pruefung/` or any memory about this paper before your own findings are written.

Main focus; anything else you find counts too:

Round 1, numbers and code. Every number on page 1 and in the tables against its CSV, and the CSV against its script. Measures that are not what the text calls them. Empty and thin pools, NA, silent skips. Break five key lines in `R/`, one at a time: does a test fail each time?

Round 2, method. Theorems used outside their assumptions, above all after the recommendation changed. Knowledge of the future in the back-test or the worlds. Worlds that follow the very model the method fits. The simplest alternative, missing or handicapped. An assumption that moves the result but is not named. Test with new seeds.

Round 3, page 1. Read it as the person who asked: is each part answered, can they act on it with their own data? Then, for each sentence: was exactly this recommendation simulated, does the back-test contradict it, does it survive without the ten most influential claims or portfolios, does it hide a hypothesis of the plan that failed?

Report in `/srv/cl1/aktuar9/pruefung/befund<N>.md`. Per finding: severity (WRONG, TOO STRONG, MISSING, MINOR), file:line, what the paper says, what you measured, the command and its output. Without a reproduction: UNVERIFIED. At the end: what you checked and found correct, and what you did not check. Reply in two sentences: findings per severity, and whether an answer on page 1 falls.
