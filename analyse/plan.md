# Plan, festgelegt vor der Hauptsimulation (24.12.2026)

Vorher gelaufen: ein Probelauf mit 150 Beständen je Welt, Seeds 1001 bis 1150, um Fehler im Code zu finden. Er zählt nicht zur
Auswertung. Danach geändert: Sonderschäden mit leerem Pool bekommen einen Ersatzwert (`sonder_vk`).

## Vermutungen

1. Die Streuung aus sicr ist deutlich kleiner als der tatsächliche Fehler der Gesamtreserve.
2. Mit Sonderschäden, Basisschäden, Spätschadenzahl, Schätzfehler und Inflation (quadratisch addiert, dann Lognormal mit dem
   Best Estimate als Mittelwert) wird das 95-%- und das 99-%-Quantil ungefähr so oft überschritten, wie es soll.
3. Ohne Schätzfehler oder ohne Inflation reicht es nicht.

**Ergebnis** (nach der Hauptsimulation eingetragen, Zahlen aus `sim_haupt.csv`, zu 4 aus `sim_weg.csv`):

| Vermutung | Ergebnis |
|---|---|
| 1 | eingetreten, in jeder Welt |
| 2 | nur in `kette` eingetreten (5,5 und 1,4 %); in `ruhig` und `stetig` etwas zu oft überschritten (6,5 bis 6,6 und 1,8 bis 2,0 %); in `klein` (8,3 und 2,5 %), `basis` (10,5 und 3,8 %) und `schub` (34,7 und 16,1 %) gescheitert |
| 3, Inflation | eingetreten: ohne sie 5 bis 81 % mehr Verlust in allen fünf Welten mit Inflationsschwankung |
| 3, Schätzfehler | gescheitert: die Schwelle von 5 % wird nur in `schub` erreicht (11 %), sonst −1 bis 3 % |
| `basis`: `mack` genügt | gescheitert: 54 % mehr Verlust als der Formelweg |
| `schub`: alle versagen | eingetreten |
| 4, Simulationsweg (Nachtrag unten) | nur in `schub` (−12 %) und `basis` (−6 %) eingetreten, sonst offen (−1,6 bis 0,9 %); nirgends schlechter, die Empfehlung bleibt also nach der Regel. Ohne die zehn einflussreichsten Bestände hält nur `schub` (`sim_weg.csv`) |

## Verfahren

| Kürzel | Standardabweichung der Gesamtreserve |
|---|---|
| `sicr` | nur die Großschadensimulation, Rest fest |
| `teile` | dazu Sonder- und Basisschäden, quadratisch addiert |
| `teile_schaetz` | dazu Schätzfehler |
| `formel` | dazu Inflation; das vorgeschlagene Verfahren |
| `mack` | einfachster Gegner: Variationskoeffizient nach Mack aus dem Dreieck aller Zahlungen, auf den Best Estimate angewandt |

## Hauptmaß und Urteil

Mittlerer Quantilsverlust (Pinball) über die Quantile 90, 95, 99 und 99,5 % des Fehlers der Gesamtreserve, geteilt durch den
mittleren Best Estimate. „Besser“ heißt: mindestens 5 % kleiner **und** mindestens 2 Standardfehler, gepaart auf denselben Beständen.
Daneben: Überschreitungshäufigkeit je Quantil, vorhergesagte gegen tatsächliche Standardabweichung, je Baustein.

## Läufe

Welten `kette`, `klein`, `ruhig`, `stetig`, `basis`, `schub` (`analyse/welten.R`), je 1000 Bestände, Seeds 20001 bis 21000.
In `basis` sollte `mack` genügen, in `schub` sollten alle versagen.

## Rückvergleich auf den Beispieldaten

Stichtage 1998 bis 2022, bekannte Großschäden, Zahlungen des nächsten Jahres und der nächsten fünf Jahre in Preisen des Indexjahrs,
Daten nur bis zum Stichtag. Maß: Fehler geteilt durch vorhergesagte Standardabweichung, mit und ohne Schätzfehler.

## Änderungen

**24.12.2026, 10:40 UTC, nach der Hauptsimulation, vor dem Lauf des Simulationswegs.** Grund: Das Paper empfahl den
Simulationsweg ab 99 %, geprüft war er nur am Beispiel. Er läuft jetzt in denselben Beständen (gleiche Welten und Seeds, `analyse/sim_weg.R`):
500 Läufe der Großschäden aus den geschätzten Pools wie in sicr, dann `reserverisiko()` mit 10 000 Läufen, Mittel auf den Best Estimate gesetzt.

4. Vermutung: Der Simulationsweg ist bei 99 und 99,5 % besser als der Formelweg.

Maß: Quantilsverlust, Mittel über 99 und 99,5 %, gepaart gegen den Formelweg; daneben das Hauptmaß über alle vier Quantile. Regel wie oben
(5 % und 2 Standardfehler). Empfohlen wird er nur, wenn er danach in mindestens einer Welt besser und in keiner schlechter ist.
Sonst entfällt die Empfehlung.

**24.12.2026, 10:44 UTC, nach der Hauptsimulation, nachträglich.** `mack` enthält keine Inflation und war damit ein schwacher Gegner. Dazu kommt
`mack_inflation`: derselbe Variationskoeffizient, quadratisch dazu der Baustein Inflation. Gleiche Bestände, gleiche Regel. Weil die
Ergebnisse der anderen Verfahren schon bekannt waren, ist das eine Zusatzauswertung und kein vorab geplanter Vergleich.

**24.12.2026, 17:50 UTC, Runde 1 (`pruefung/befund1.md`), vor den neuen Ergebnissen der künstlichen Bestände.** Regeln, Welten, Seeds und Maße bleiben.

- Spätschäden zahlen in Formelweg und Simulationsweg nach ihrem eigenen, späteren Zahlungsstrom statt nach dem der bekannten Schäden.
  Beide Simulationen laufen deshalb neu; die Ergebnisse oben und im Paper werden ersetzt.
- Die Auswertung ohne die zehn einflussreichsten Bestände entfällt. Sie lässt gerade die Überschreitungen weg und benachteiligt damit
  auch das richtige Quantil (`pruefung/befund1/p6.R`).
- Neue Einstellung „Ende 38“ bei den Strukturfehlern, weil „Ende 40“ an einer einzigen Zahlung hängt.
- „1960 bis 2020“ bei den Inflationsannahmen startet beim letzten bekannten Wert (2023) statt beim Wert von 2020.
