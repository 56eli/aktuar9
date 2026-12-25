# Befund Runde 3 (Seite 1)

Geprüfter Stand: `07bf4b1`. Skripte in `pruefung/befund3/`, Aufruf aus dem Hauptordner. Neue Seeds 900101 bis 900500 (400 neue Bestände je Welt, Ausgabe in `neue_seeds.txt`). Die Funde standen fest, bevor
frühere Befunde und der Verlauf gelesen waren; vom Befund 2 waren beim Schreiben die Punkte 1 bis 6 schon in Auszügen zu sehen, sie haben hier nichts geändert.

Gelesen als der Aktuar, der gefragt hat: Alle vier Teile sind beantwortet, und mit dem README ist der Weg auf eigene Daten übertragbar. Aber die
wichtigste Zahl folgt nicht der eigenen Empfehlung, und ihre größte Abhängigkeit steht nirgends.

## Funde

**1. ZU STARK: Die fette Hauptzahl 47 folgt nicht der Empfehlung.** `paper/reserverisiko.tex:13`, README „Überleiten“. Abschnitt 3 empfiehlt den Index nach dem
Modell und Basisschäden indexbereinigt, und nur das lief in den künstlichen Beständen als Formelweg. Die 47 Mio. sind mit flach 3 % und nominalen Basisschäden gerechnet; das
steht als „schwächster Punkt“ dahinter. Empfohlen gerechnet: Best Estimate 194,1, 95-%-Quantil 246,9 Mio., also 52,8 darüber (`analyse/ergebnisse/niveau.csv`, Zeile 3).
Stimmt das Modell, wird das 95-%-Quantil der Vignettenrechnung zu 15 % überschritten (`niveau_teile.csv`).

**2. FEHLT: Das Ergebnis hängt am Anpassungszeitraum des Index.** `paper/reserverisiko.tex:13` und `:92` „Andere Zeiträume ändern das Risiko wenig“. Das gilt nur bei festem Plan
von 3 %. Auf dem empfohlenen Weg bestimmt der Zeitraum auch den Plan. `Rscript pruefung/befund3/zeitraum.R`, Mio.:

| Anpassung ab | Best Estimate | 95 % darüber | 95 % über 178 | 99,5 % über 178 | Anteil Inflation |
|---|---|---|---|---|---|
| 1960 (Paper) | 194,1 | 52,8 | 68,7 | 106,7 | 68 % |
| 1970 | 194,6 | 59,7 | 76,2 | 120,3 | 75 % |
| 1980 | 179,8 | 41,7 | 43,4 | 72,4 | 59 % |
| 1985 | 179,9 | 42,3 | 44,0 | 73,5 | 60 % |
| 1989 | 182,6 | 45,9 | 50,3 | 82,7 | 65 % |
| 1995 | 180,5 | 46,0 | 48,3 | 80,9 | 66 % |

Die 69 Mio. von Seite 1 sind also 43 bis 76. Welcher Zeitraum besser ist, sagt der echte Index nicht sicher (`fenster.R`, Stichtage 1995 bis 2018): Fehler über zehn Jahre 5,1 % mit allem
ab 1960, 4,2 % mit den letzten 35 Jahren; beide sagten zu viel voraus.

**3. ZU STARK: „Wie weit trägt das?“ nennt nur 95 %.** `paper/reserverisiko.tex:18`. Weiter außen ist der Formelweg deutlicher zu niedrig. Sieben Welten ohne `schub` zusammen, 7000 Bestände,
Standardfehler nach Startwert geclustert (`gepoolt.R analyse/ergebnisse/teile`): 95 % zu 6,9 % überschritten (±0,4), 99 % zu 2,1 % (±0,2), **99,5 % zu 1,4 % (±0,16)**, also
fast dreimal so oft wie es soll. Wer wegen Solvency II auf 99,5 % schaut, erfährt das erst in Tabelle 6. Neue Bestände (2800): 7,6 (±0,7), 2,4 (±0,4) und 1,6 % (±0,3).

**4. FEHLT: In der Lage des Beispiels ist er schlechter als „5,3 bis 7,8 %“.** `paper/reserverisiko.tex:18`. Der letzte Indexwert liegt im Beispiel 2,9 Punkte über dem Mittel. In den 819 Beständen der sieben Welten
mit mehr als 2 Punkten wird das 95-%-Quantil zu **9,5 %** (±1,3) überschritten, das 99,5-%-Quantil zu 2,3 % (±0,5); ohne `ruhig` und `sprung` 8,1 (±1,4) und 1,8 % (±0,5).
Im Best Estimate fehlen dort im Mittel 3,5 Mio. (`seite1.R`, `gepoolt.R`). Neue Bestände (315): 9,8 (±2,5) und 3,2 % (±1,3), es fehlen 6,0 Mio.

**5. FEHLT: Die Indextabelle muss genau 250 Jahre nach dem Stichtag enden.** `README.md:38` und `paper/reserverisiko.tex:70`. `sicr()` nimmt `tail(indices$Transition_factor, 250)` und zählt ab da die Jahre
(`R/sicr.R`, Abschnitt SAMPLING). `indices_xmpl` endet 2273 und passt nur zum Stichtag 2023. Mit einem anderen Stichtag rechnet sicr um Jahre verschoben, ohne Warnung.
`large_claims_error()` ordnet nach Kalenderjahr zu und ist richtig, aber beide passen dann nicht zusammen, und die Schritte in Abschnitt 3 sagen es nicht. `stichtag.R`, bekannte Schäden, 60 Läufe:

| Fall | sicr (Standardfehler) | Formel | z |
|---|---|---|---|
| Stichtag 2023, Vignette | 93,8 (0,7) | 92,8 | 1,4 |
| Stichtag 2020, Tabelle bis 2273 | 112,5 (0,7) | 102,5 | **14,2** |
| Stichtag 2020, gekürzt auf 2270 | 102,2 (0,7) | 102,5 | −0,4 |
| 2020, andere Klassen, Schwelle, Tail, Plan nach Modell; bis 2273 | 81,9 (0,7) | 76,7 | **7,9** |
| dito, gekürzt | 77,4 (0,6) | 76,7 | 1,0 |

**6. ZU STARK: „Verlust“ ist auf Seite 1 nicht erklärt.** `paper/reserverisiko.tex:20` und `:22`. „mindestens 5 % weniger Verlust“ und „höchstens 4 % mehr Verlust“ lesen sich wie Geld.
Gemeint ist der Quantilsverlust, ein Gütemaß; erklärt erst in Abschnitt 6.

**7. ZU STARK: „gemeinsame Schwankungen … Rest von rund 10 %“.** `paper/reserverisiko.tex:15`. Der Rest ist vor allem eine Verzerrung in eine Richtung (eingetreten sind 90 %), keine Schwankung; Abschnitt „Rückvergleich“ sagt das,
Seite 1 nicht. Er hängt auch an wenigen Schäden (`rueckvergleich.R`, fünf Jahre): alle 10,2 %; ohne die zehn am stärksten überschätzten 1,9 % (eingetreten 94 %); ohne die zehn am stärksten unterschätzten 15,9 % (83 %);
ohne die zehn mit der größten Abweichung nach beiden Seiten 12,1 % (86 %). Die Richtung bleibt also, die Größe nicht.

**8. FEHLT: Das Beispiel rechnet Basisschäden anders als die Simulation.** `paper/reserverisiko.tex:163` „Grenzen“. Das Beispiel mittelt wie sicr Zahlungs- und Aufwandsverfahren, die künstlichen Bestände rechnen nur `mack_index()` auf Zahlungen
(`analyse/sim_haupt.R`) und haben keine Renten. Der Baustein von 7 Mio., samt dem Abstand von 16 bis 21 Mio. auf Seite 1, ist so nicht simuliert.

**9. ZU STARK: Mack „in sieben der acht Welten höchstens 4 %“ mehr Verlust.** `paper/reserverisiko.tex:22`, README. In den alten Beständen stimmt es, in den neuen hat Mack in `sprung` 7,1 % (3,7 Standardfehler) und in `kalender` 4,7 % (2,9) mehr.
Alte und neue zusammen (1400 je Welt): −1,7 bis 4,6 %, `schub` 7,3 %. Fast so gut bleibt richtig, die Obergrenze 4 % ist kein gesicherter Wert.

**10. GERING: Zu viele Zahlen.** `paper/reserverisiko.tex:13` hat acht, `:15` drei und eine; vorgesehen sind drei je Antwort.

**11. GERING: `index_modell()` begrenzt phi nicht.** `R/komponenten.R:42`. Simulation und Rückvergleich setzen phi auf [0; 0,99], die Funktion für den Leser nicht. Bei kurzer oder steigender Historie wächst der Plan
sonst unbegrenzt. Beispiel: phi 0,82, nicht betroffen. In der Simulation griff die Grenze nur in `ruhig`, wo der Index konstant ist.

**12. GERING: README-Beispiel mit festen Zahlen.** `README.md:51` und `:54`: 25.1, 40.2 und .65 sind eingetippt, und `sonder_vk()` kommt nicht vor. Auf eigene Daten übertragbar ist das nur, wer es merkt.

**13. GERING: Die Welten sind nicht unabhängig.** Gleicher Startwert heißt in mehreren Welten gleicher Indexverlauf (`gepoolt.R`: in `kette` und `klein` zu 100 % gleich). Sieben ähnliche Raten sind weniger Bestätigung,
als „in sieben Welten“ klingt. Die Standardfehler oben berücksichtigen das.

## Geprüft und richtig

- Alle übrigen Zahlen auf Seite 1 gegen die CSV; Überschreitungen und Mehrverlust aus den Blöcken mit eigenem Code (`seite1.R`): 5,3 bis 7,8 %, `schub` 34,8 %, Schätzfehler nur in `schub` über der Schwelle, 66 statt 69.
- Ohne die zehn Bestände mit dem größten Unterschied je Welt hält beides: Mack gegen Formelweg −4,0 bis 1,4 % (`schub` 7,0), ohne Schätzfehler −3,1 bis 1,5 % (`schub` 10,0). Runde 1 strich eine ähnliche Auswertung, weil sie Überschreitungen weglässt; hier zählt der Unterschied beider Verfahren, nicht die Höhe.
- Die gescheiterten Vermutungen des Plans zu Schätzfehler und Mack stehen auf Seite 1.
- `large_claims_error()` gegen unverändertes sicr mit anderen Klassen, Schwelle, Tail und Stichtag: |z| höchstens 1,4 bei passender Tabelle.
- Empfohlener Plan, 150 unveränderte sicr-Läufe: bekannte Schäden 108,5 (±0,6) gegen 108,1, späte 20,7 (±0,3) gegen 20,7, Streuung der bekannten 6,72 gegen 6,71 (`sicr_plan.R`).

## Nicht geprüft

- Der Simulationsweg und seine Tabelle (Stand Runde 1).
- Die Beweise in Abschnitt 2, nur gelesen.
- Ob ein anderer Anpassungszeitraum in den künstlichen Beständen die Raten ändert.
- Die zitierten Quellen.
