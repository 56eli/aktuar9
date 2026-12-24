# Befund Runde 1: Zahlen und Code

Geprüft wurde `200d828`. Zeilenangaben gelten für diesen Stand. Skripte: `pruefung/befund1/`, Aufruf aus dem Repo-Verzeichnis
dieses Stands, zum Beispiel `Rscript pruefung/befund1/p1.R`; sie ändern nichts. Beträge in Mio.

| Nr. | Schwere | Befund |
|---|---|---|
| 1 | WRONG | Spätschäden bekommen das Zahlungsmuster der bekannten Schäden; Inflation und Gesamtrisiko sind zu niedrig |
| 2 | WRONG | „mit einer Anpassung bis 2020 fiele er um 20 Mio.“: mit dem heutigen Startwert steigt er um 11 |
| 3 | WRONG | Weglassen der zehn einflussreichsten Bestände bestraft auch das richtige Quantil |
| 4 | WRONG | `large_claims_error()`: Absturz ohne Spätschäden, stille Fehler bei kurzem Index und falschem Exposure; `reserverisiko()`: Absturz bei langen Spätschäden |
| 5 | TOO STRONG | „jede Poolzeile 5,2-mal gezogen“ erklärt die Schätzvarianz nicht |
| 6 | MISSING | Tailende 40 hängt an einer einzigen Zahlung |
| 7 | MISSING | Bekannte und späte Schäden sind in sicr korreliert (0,15) |
| 8 | MINOR | Neue Renten hängen im Modell doch am Index |
| 9 | MINOR | Pools mit einer Zeile tragen ohne Hinweis nichts zum Fehler bei |
| 10 | MISSING | Zwei Zeilen in `R/` lassen sich verändern, ohne dass ein Test scheitert |

## 1. WRONG: Zahlungsmuster der Spätschäden

`R/sicr_anbindung.R:21`, `analyse/beispiel.R:17`, `analyse/zusatz.R:4`, `analyse/sim_haupt.R:21`, `analyse/sim_weg.R:47`.
Der Strom der Spätschäden ist der Strom der bekannten Schäden, auf ihren Best Estimate skaliert. Spätschäden entstehen
aber erst und zahlen später. Mittlerer Zahlungszeitpunkt: bekannte Schäden 11,5 Jahre, Spätschäden in sicr 17,0 Jahre. Der
Inflationsbaustein ist deshalb zu klein.

| | Paper | mit dem Muster aus sicr |
|---|---|---|
| Inflation, Spätschäden allein (SD) | 2,39 | 3,36 |
| Inflation, alles (SD) | 20,60 | 21,50 |
| gesamt (SD) | 25,70 | 26,43 |
| Risiko 95 % | 45,1 | 46,5 |
| Risiko 99,5 % | 77,0 | 79,5 |

Gegenprobe: Der Simulationsweg im Beispiel verwendet die echten Ströme aus sicr und hat eine Standardabweichung von 26,45. Das passt
zum berichtigten Formelweg, nicht zum Paper. Betroffen sind auch die künstlichen Bestände (Formelweg und Simulationsweg).

`Rscript pruefung/befund1/p1.R`, Block B:

```
B Schwerpunkt Jahre: bekannt (Formel) 11.45016  bekannt sicr mit Renten 11.08189  spaet sicr 16.95138
  Inflation SD Paper 20.60024  spaet mit eigenem Muster 21.50478  spaet allein 2.394982 -> 3.36168
  gesamt 25.69757  95/99.5 45.11782 77.02952
  gesamt 26.42822  95/99.5 46.4732 79.5452
```

## 2. WRONG: „mit einer Anpassung bis 2020 fiele er um 20 Mio.“

`paper/reserverisiko.tex:89`, `paper/tab_inflation.tex` letzte Zeile, `analyse/zusatz.R:6`. Die Prognose startet dort beim
Wert von 2020 (0,14 %), gilt aber für die Jahre ab 2024. Der letzte bekannte Wert ist 5,9 % (2023). Mit demselben Modell
und diesem Startwert **steigt** der Best Estimate um 10,9, statt um 19,7 zu fallen. Mit Anpassung bis 2023: +15,0. Die Aussage
„das Niveau ändert sich stark“ verliert damit ihren stärksten Beleg.

`p1.R`, Block C:

```
C bis 2020, Start 2020: -19.71482  Start 2023: 10.94759  bis 2023: 15.04938
```

## 3. WRONG: Robustheit ohne die zehn einflussreichsten Bestände

`paper/reserverisiko.tex:127` („wäre der Simulationsweg 5 bis 9 % schlechter“, „verschwindet der Vorteil in basis“) und `:128`.
Der Quantilsverlust weit außen besteht aus den wenigen Überschreitungen. Die Bestände mit dem größten Unterschied sind
genau diese, und wer sie weglässt, belohnt das niedrigere Quantil. Probe mit bekannter Wahrheit (lognormal, 1000 Bestände, 400
Wiederholungen): Mehrverlust eines *zu niedrigen* Quantils gegenüber dem *richtigen*, in %.

| Maß | Streuung zu niedrig um | alle | ohne die zehn | richtiges sieht schlechter aus |
|---|---|---|---|---|
| 99 und 99,5 % | 10 % | 3,4 | -8,2 | 99 % der Wiederholungen |
| 99 und 99,5 % | 20 % | 17,2 | -6,5 | 80 % |
| alle vier | 10 % | 1,3 | -1,1 | 88 % |
| alle vier | 20 % | 5,9 | 1,2 | 29 % |
| alle vier | 40 % | 30,2 | 22,7 | 0 % |

Die „5 bis 9 % schlechter“ sind also die Größe, die auch ein richtiges Quantil bekäme. Bei `:128` (alle vier Quantile) ist die
Verzerrung kleiner, aber von der Größe der berichteten Reste (1 bis 5 %). Was stimmt: Der Vorteil hängt an wenigen Beständen; das
folgt aber schon aus der Zahl der Überschreitungen.

`Rscript pruefung/befund1/p6.R` (Seed 60001):

```
2 Quantile, falsche Streuung x 0.9 : 3.36 -8.16 0.99
2 Quantile, falsche Streuung x 0.8 : 17.15 -6.47 0.8
4 Quantile, falsche Streuung x 0.9 : 1.3 -1.09 0.88
4 Quantile, falsche Streuung x 0.8 : 5.9 1.23 0.29
4 Quantile, falsche Streuung x 0.6 : 30.15 22.69 0
```

## 4. WRONG: Funktionen in Randfällen

- **Ohne Spätschäden** (kein Schaden wurde nach dem ersten Jahr groß) bricht die Funktion ab: `first argument must be a vector`
  (`R/schaetzfehler.R:135`). `p1.R`, Block H.
- **Zu kurzer Index, still.** Index bis 2045, Tailende 20: Best Estimate der Spätschäden 12,88 statt 14,53, `sd_schaetz` 4,66
  statt 4,80, `sd_zufall_spaet` ist NA, keine Meldung. Ursache: NA wird 0 in `R/schaetzfehler.R:61` und `:92`. Bei den bekannten
  Schäden bricht derselbe Fehler mit Meldung ab (`:25`). `p1.R`, Block G.
- **Zusätzliche Zeile in `exposure`, still.** Mit einer Zeile 2024 steigt der Best Estimate der Spätschäden von 18,65 auf 21,82 (48
  statt 42 Schäden). sicr begrenzt auf die Anfalljahre bis zum Stichtag. Fehlt 2005, kommen still 19,12 und 43 Schäden heraus.
  `p3.R`.
- **`reserverisiko()`** bricht ab, wenn die Spätschäden länger zahlen als alle anderen Teile: `invalid 'ncol' value (< 0)`
  (`R/reserverisiko.R:19`, `ncol(spaet)` fehlt im Maximum). `p7.R`.
- **UNVERIFIED (nur gelesen):** sicrs eigener Zeitraum für die Spätschadenpools (`years_for_ibnr_pools`) und die Ausreißergrenzen
  (`lower_outlier_limit`, `upper_outlier_limit`) haben keine Entsprechung. Wer sie nutzt, bekommt einen Schätzfehler zu anderen
  Einstellungen.

## 5. TOO STRONG: „jede Poolzeile im Mittel 5,2-mal gezogen“

`paper/reserverisiko.tex:53`, `analyse/zusatz.R:14`. 56 % der gezählten Züge gehen in Klasse 0, also in Schäden, die schon
geschlossen sind. Ohne sie sind es 3,3 Züge je Zeile, und nur 27 von 95 Pools haben mehr Züge als Zeilen. Zählt man die
Zeilen einzeln, ist die Schätzvarianz 1,27-mal die Zufallsvarianz; auf 1,85 kommt sie erst, weil Zeilen desselben Schadens
zusammenhängen. Die Faustregel N/n erklärt die 1,9 also nicht allein.

```
D Besuche gewichtet alle: 5.153943  nur Klasse > 0: 3.250415  Anteil Besuche Klasse 0: 0.555818  offene Schaeden: 517 von 783
  Schaetzvarianz je Zeile / Zufall 1.271135  je Schaden 1.852883
```

## 6. MISSING: Tailende 40 hängt an einer Zahlung

`paper/reserverisiko.tex:100`, `paper/tab_varianten.tex`, Seite 1 („$-4$ bis $+17$ Mio.“). `Claim#37` zahlt im Entwicklungsjahr
40 rund 280 Tsd.; geteilt durch den Tailfaktor 0,042 werden daraus 6,7 Mio. in jedem Lauf, der diese Zeile zieht. Die +17
auf Seite 1 kommen nur daher.

| Tailende | Best Estimate | Zufall | Schätzfehler |
|---|---|---|---|
| 38 | 110,1 | 7,0 | 9,9 |
| 40 | 127,7 | 13,4 | 20,4 |
| 40, ohne diese Zahlung | 109,4 | 6,9 | 9,8 |
| 42 | 117,5 | 8,1 | 11,3 |
| 45 | 115,2 | 7,3 | 9,8 |
| 50 (Paper) | 117,7 | 7,2 | 9,8 |

Tailende 38 liegt mit -7,5 außerhalb der Spanne von Seite 1. `p2.R`, Block 4.

## 7. MISSING: Bekannte und späte Schäden sind in sicr korreliert

Korrelation 0,151 über 2000 Läufe (95-%-Intervall 0,107 bis 0,193). Ursache: `sicr.R:518` gibt die simulierten bekannten Schäden an
`sample_ibnr()` weiter, das ihre Ergebnisse als Vorlagen verwendet (`sicr.R:204-210`). Standardabweichung der Summe 7,26, unkorreliert
wären es 6,84. Der Formelweg kommt mit zufälliger Anzahl auf 7,24, trifft also fast denselben Wert aus einem anderen Grund.
`analyse/ergebnisse/vergleich_sicr.csv` lässt Formel und z in diesen Zeilen leer, das Paper sagt nichts dazu. `p1.R`, Block A.

## 8. MINOR: „Rentenzahlungen hängen im Modell nicht am Index“

`paper/reserverisiko.tex:145`. Das gilt für laufende Renten (7,64). Neue Renten (3,50) wachsen mit dem Index bis zu ihrem Beginn
(`R/schaetzfehler.R:51`, `J[t]`): Mit einem Index, der jährlich 1 % stärker steigt, sind es 3,76. `p2.R`, Block 2.

## 9. MINOR: Pools mit einer Zeile

Ein Pool mit genau einer Zeile hat Streuung 0 und Einfluss 0, sein Schätzfehler ist aber nicht 0, sondern unbekannt. Im Beispiel
ist es ein Pool (Jahr 16, Klasse 5) mit 7,0 Zügen, in der Welt *basis* 1,1 % der Züge offener Schäden, sonst höchstens 0,3 %.
`anteil_duenn` zählt sie mit, das Paper nennt sie nicht. `p1.R`, Block E, und `p4.R`.

## 10. MISSING: Zeilen ohne Test

18 Zeilen in `R/` einzeln verändert, je ein Testlauf: 16 fallen auf, zwei nicht.

- `R/schaetzfehler.R:112`: Varianz der Rentenlaufzeit auf 0 gesetzt.
- `R/reserverisiko.R:24`: `indexiert` ignoriert, Renten wachsen im Simulationsweg also mit der Inflation.

Fünf weitere fallen nur auf, weil sich das README-Beispiel verändert; wer die Zahl dort mit anpasst, hat keinen Test mehr.

`python3 pruefung/befund1/m.py <Repo>` (etwa 20 Minuten, schreibt neben das Skript):

```
unveraendert: rc=0 
tail_f ohne +1: rc=1 Error: FEHLER: von Hand: Best Estimate 37
psi ohne m/(m-1): rc=1 Error: FEHLER: von Hand: Schätzvarianz 181
W ohne kuenftigen Teil: rc=1 Error: FEHLER: von Hand: ein offener Schaden mit Spätschaden 332
W ohne bisher: rc=1 Error: FEHLER: sicr: Best Estimate Spätschäden
Mack kov halbiert: rc=1 Error: FEHLER: Mack: Taylor/Ashe
index_modell se_mu ohne 1/(1-phi): rc=1 Error: FEHLER: README-Beispiel: 95 %-Risiko wie im README
index_modell n-3 -> n-1: rc=1 Error: FEHLER: README-Beispiel: 95 %-Risiko wie im README
rentenwerte Varianz 0: rc=0 
rentenwerte Mittel S verschoben: rc=1 Error: FEHLER: README-Beispiel: 95 %-Risiko wie im README
Poisson -> feste Zahl: rc=1 Error: FEHLER: README-Beispiel: 95 %-Risiko wie im README
indexiert ignoriert: rc=0 
Schaetzfehler im Simulationsweg weg: rc=1 Error: FEHLER: Simulationsweg = Formelweg
spaet runden: rc=1 Error: FEHLER: sicr: Best Estimate Spätschäden
bisher ohne Umindizierung: rc=1 Error: FEHLER: sicr: Best Estimate Spätschäden
f = 1: rc=1 Error: FEHLER: sicr: Best Estimate Spätschäden
Zahlungsstrom ohne Index: rc=1 Error: FEHLER: Zahlungsstrom summiert zum Best Estimate
Rente ohne Index J: rc=1 Error: FEHLER: sicr: Best Estimate bekannte Schäden
Rentenanteil Zahlungsstrom: rc=1 Error: FEHLER: README-Beispiel: 95 %-Risiko wie im README
fertig
```

## Geprüft und richtig

- Neu gerechnet und bitgleich: `basis_sonder`, `beispiel`, `varianten`, `rueckvergleich`, `zusatz`, `auswertung`, `auswertung_weg`,
  `tabellen` sowie die Blöcke `serie_07` und `sim_klein_20301`. Seite 1 und Tabellen stimmen bis auf die Befunde mit den CSV überein.
- **Neue Seeds** (50001 bis 50200 je Welt): Überschreitungen des Formelwegs bei 95 % 7,0 / 6,5 / 7,5 / 5,5 / 12,5 / 39,0 % in *kette, klein,
  ruhig, stetig, basis, schub* gegen 5,5 / 8,3 / 6,6 / 6,5 / 10,5 / 34,7 % im Paper, alle innerhalb von 2 Standardfehlern, auch bei
  99 und 99,5 %. Die Reihenfolge der Verfahren bleibt.
- „sicr allein 21 bis 31 %“ (README): 21,2 bis 30,5 % in `sim_haupt.csv`.
- Rückvergleich: gleiche Indexjahre und Klassen auf beiden Seiten (Stichtage 1998, 2010, 2017, Verhältnis 1). `p2.R`, Block 3.
- Bootstrap 10,00 ± 0,22 gegen 10,0 aus der Formel.
- Voreinstellungen von `sicr_series()` wie im Paper beschrieben (`plots.R:1025-1027`).
- Mack mit Inflation überschreitet das 95-%-Quantil in jeder Welt öfter als der Formelweg.
- Leere Pools werden wie in sicr behandelt. Umgekehrt sortiertes Exposure und `data.table` als Eingabe ändern nichts.

## Nicht geprüft

- Beweise, Annahmen, Bauart der Welten und Gegner (Runde 2), Seite 1 aus Sicht des Fragenden (Runde 3).
- Der Simulationsweg mit neuen Seeds nur an je 20 Beständen in *kette*, *basis*, *schub*: zu wenig für ein Urteil.
- Literaturangaben. Daten außerhalb des Beispiels von sicr.
