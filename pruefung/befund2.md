# Befund Runde 2 (Methode)

Geprüfter Stand: `6d90b1d`. Skripte in `pruefung/befund2/`, Aufruf aus dem Hauptordner. Neue Seeds 500001 bis 500500, je Welt 500
Bestände. Frühere Befunde, Verlaufstabelle und PR-Kommentare vorher nicht gelesen.

## Funde

**1. FALSCH: Streuung aus dem Inflationsmodell, Niveau nicht.** `paper/reserverisiko.tex:15`, Schritt 4 in Abschnitt 3, Tabelle 2;
`analyse/beispiel.R:20-23`. Der Baustein Inflation setzt voraus, dass der Plan der Erwartungswert ist (Satz 4, E G = 1). Die Vignette plant flach 3 %,
das angepasste Modell läuft von 5,9 % zurück und verlangt 15 Mio. mehr. Das Paper nennt die 15 Mio. erst in Abschnitt 4 und erklärt
sie zu „kein Baustein des Risikos“; Seite 1 schweigt. Die künstlichen Bestände planen immer nach dem Modell (`sim_haupt.R:9`), die Empfehlung, wie sie das
Beispiel benutzt, wurde also nie simuliert.

- `Rscript pruefung/befund2/p4.R`: das 95-%-Quantil des eigenen Modells liegt **64,8 statt 46,8 Mio.** über dem Best Estimate der
  Vignette (99,5 %: 99,9 statt 80,2). Das 95-%-Quantil des Papers würde zu **13,9 %** überschritten.
- `p3.R`, `p3_aus.R`: flacher Plan zum geschätzten Mittel statt Modellplan. Liegt der letzte Wert mehr als 2 Punkte über dem Mittel
  (im Beispiel 2,9), fehlen im Best Estimate 8 bis 26 Mio.; Überschreitung bei 95 % in `kette` 15,7 statt 8,6 %, in `sprung` 23,3 statt 15,1 %
  (nur 70 und 73 Bestände).
- Am echten Index (`p1_index.R`, Stichtage 1980 bis 2018) passt der Modellplan ebenfalls besser: RMS 0,81 und 0,87 (5 und 10 Jahre), flach 1,12 und 1,07.

**2. FALSCH: Ursache des Versagens in `basis`.** Zeile „In klein und basis“, Seite 1 „Schwächster Punkt“ von Antwort 1. Nicht die Basisschäden an sich
sind schuld, sondern Mack auf dem *nominalen* Dreieck: Es schreibt die durchschnittliche vergangene Inflation fort, der Baustein Inflation misst aber die Abweichung
vom Plan. Mack auf dem indexbereinigten Dreieck, danach mit dem Plan hochgerechnet (`p3_aus.txt`, `basis_real`):
Überschreitung in `basis` 6,2 statt 10,4 %, Fehler 18,0 statt 20,9 Mio., Verlust **20,7 % kleiner** (4,3 Standardfehler). In den anderen
Welten −2,6 bis 0,8 %. sicr rechnet Basisschäden ebenfalls nominal (`compute_small_claims`, Schritt 2). Im Beispiel: Zahlungsverfahren 29,5 statt 26,5 Mio.

**3. ZU STARK: Simulationsweg ab 99 % empfohlen.** Schritt 5 und „Der Simulationsweg hilft“. Der einzige Beleg ist `schub`. Dort ist jedes Verfahren zu niedrig,
also gewinnt jeder Aufschlag. `p2_schub.R`: Formelquantile pauschal mal 1,019 und 1,026 (gleich hoch wie der Simulationsweg im Mittel) gewinnen dort
**19,6 %**, der Simulationsweg 13,8 %. Der pauschale Aufschlag ist in allen sechs Welten besser als der Simulationsweg.

**4. ZU STARK: Schätzfehler „in einer von sechs Welten“ belegt.** Seite 1 und „Der Schätzfehler allein“. Auch das ist `schub`. Formel ohne Schätzfehler,
Streuung pauschal mal 1,067: 0,4 % Unterschied zum Formelweg. Der Gewinn von 10 % ist der Aufschlag, nicht die Kenntnis des Schätzfehlers. In `basis`, `ruhig`,
`stetig` ist der pauschale Zuschlag gleich gut oder besser (0,0, −1,7 und −2,2 %).

**5. ZU STARK: „in vier Welten 5,3 bis 8,2 %“.** Seite 1. Alle Welten mit Schwankung haben Inflation nach dem AR(1)-Modell, das angepasst wird, und unabhängige
Schäden. Steht nur unter Grenzen, nicht auf Seite 1. Zwei neue Welten (`p3.R`): `sprung` (Inflation springt zwischen zwei Niveaus, Mittel und Streuung wie der Beispielindex)
**10,0 %**, `kalender` (alle Großschäden schwanken real gemeinsam, 3 % je Jahr, etwa so stark wie der Rest im Rückvergleich) **10,4 %**; bei 99,5 % 2,2 und 2,4 %.

**6. FEHLT: gemeinsame Schwankung der Großschäden.** Der Rückvergleich findet einen Rest von 10 % der Zahlungen, den kein Baustein abdeckt; Seite 1 nennt ihn nicht.
Ein Zusatz von 10 % des Best Estimate der Großschäden senkt den Verlust in `kalender` um 5,2 % (3,1) und in `sprung` um 4,8 % (2,8), kostet in `kette`
1,2 % (1,0). Die 10 % stammen aus vier unabhängigen Beobachtungen.

**7. FEHLT: Rückvergleich des größten Bausteins.** Die Inflation ist 67 % der Varianz, im Rückvergleich aber ausgeblendet. Nachgeholt
(`p1_index.R`): RMS 0,81 (5 Jahre) und 0,87 (10 Jahre), Mittel −0,44 und −0,64. Der Baustein ist am echten Index eher zu groß als zu klein. Stark überlappende Fenster.

**8. FEHLT: der einfache Gegner im Beispiel.** Mack auf alle Zahlungen (7,1 %) mit Inflation ergibt bei 95 % 44,0 gegen 46,8 Mio. (`p4.R`). Das gehört neben „einfacher geht es fast so gut“.

**9. GERING.** Der Best Estimate der Sonderschäden ist in den Welten der wahre Erwartungswert mit 20 % Fehler (`sim_haupt.R:16-17`), also Wissen aus der Welt; im Paper steht nur
die günstige Herkunft des Variationskoeffizienten. „Mittel der Standardfehler ist Obergrenze“ steht ohne Begründung (Minkowski-Ungleichung).

## Geprüft und richtig

- Satz 1, 2, 3, 5: Beweise gelesen. Satz 4 gegen Simulation (`p5.R`): 2,432 gegen 2,437; mit Zufall 8,81 gegen 8,83, quadratisch 8,80.
- Hauptergebnis `kette`, `klein`, `basis` mit neuen Seeds: 4,6, 7,8 und 10,4 % (Paper 5,3, 8,2, 10,5).
- Mack mit Inflation bleibt mit neuen Seeds nah am Formelweg (0,5 bis 4,3 % Mehrverlust), auch in den neuen Welten.
- Basisschäden an früheren Stichtagen des Beispiels (`p4.R`, 5 Jahre voraus, real): Fehler 10,6 %, Mack allein auf Zahlungen sagt 5,8 %. Die 17,5 % des Papers (Mittel mit Aufwand) decken das.
- Rückvergleich der Großschäden: kein Wissen aus der Zukunft in Pools und Beständen. Der Index 2022 wirkt nur als Maßeinheit.
- Tests grün mit sicr.

## Nicht geprüft

Literaturstellen, Zahlen gegen CSV (Runde 1), Rentenbausteine, Simulationsweg in den neuen Welten, `stetig`, `ruhig` und `schub` mit neuen Seeds.
Die Einstellungen im Rückvergleich (Klassen, Tail) stammen aus der Vignette von 2023; ihr Einfluss ist UNGEPRÜFT.
