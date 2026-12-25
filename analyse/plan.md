# Plan, festgelegt vor der Hauptsimulation (24.12.2026)

Vorher gelaufen: ein Probelauf mit 150 Beständen je Welt, Seeds 1001 bis 1150, um Fehler im Code zu finden. Er zählt nicht zur
Auswertung. Danach geändert: Sonderschäden mit leerem Pool bekommen einen Ersatzwert (`sonder_vk`).

## Vermutungen

1. Die Streuung aus sicr ist deutlich kleiner als der tatsächliche Fehler der Gesamtreserve.
2. Mit Sonderschäden, Basisschäden, Spätschadenzahl, Schätzfehler und Inflation (quadratisch addiert, dann Lognormal mit dem
   Best Estimate als Mittelwert) wird das 95-%- und das 99-%-Quantil ungefähr so oft überschritten, wie es soll.
3. Ohne Schätzfehler oder ohne Inflation reicht es nicht.

**Ergebnis** (Stand Runde 1; der aktuelle Stand steht am Ende dieser Datei. Zahlen aus `sim_haupt.csv`, zu 4 aus `sim_weg.csv`):

| Vermutung | Ergebnis |
|---|---|
| 1 | eingetreten, in jeder Welt |
| 2 | nur in `kette` eingetreten (5,3 und 1,4 %); in `ruhig` und `stetig` etwas zu oft überschritten (6,5 bis 6,6 und 1,8 bis 2,0 %); in `klein` (8,2 und 2,5 %), `basis` (10,5 und 3,8 %) und `schub` (34,4 und 15,8 %) gescheitert |
| 3, Inflation | eingetreten: ohne sie 5 bis 83 % mehr Verlust in allen fünf Welten mit Inflationsschwankung |
| 3, Schätzfehler | gescheitert: die Schwelle von 5 % wird nur in `schub` erreicht (10 %), sonst −1 bis 3 % |
| `basis`: `mack` genügt | gescheitert: 54 % mehr Verlust als der Formelweg |
| `schub`: alle versagen | eingetreten |
| 4, Simulationsweg (Nachtrag unten) | nur in `schub` (−14 %) eingetreten; in `basis` −5 % bei 1,95 Standardfehlern, also offen; sonst offen (−1,9 bis 0,9 %). Nirgends schlechter, die Empfehlung bleibt also nach der Regel |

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

**24.12.2026, 22:43 UTC, Runde 2 (`pruefung/befund2.md`), vor den neuen Ergebnissen.** Maße, Schwelle (5 % und 2 Standardfehler) und Seeds bleiben. Die
Vermutungen 5 bis 7 stammen aus der Prüfung an 500 anderen Beständen je Welt (Seeds ab 500001); hier werden sie an den Seeds 20001 bis 21000 bestätigt oder nicht.

- Der Formelweg (`formel`) rechnet Basisschäden mit `mack_index()`: Mack auf dem indexbereinigten Dreieck, danach mit dem geplanten Index hochgerechnet. Das bisherige
  Verfahren heißt jetzt `basis_nominal`. Grund: Mack auf dem nominalen Dreieck schreibt die vergangene Inflation fort, der Baustein Inflation misst aber die Abweichung vom Plan.
- Neue Welten `sprung` (Inflation springt zwischen zwei Niveaus) und `kalender` (alle Großschäden schwanken real gemeinsam, 3 % je Jahr). Grund: Alle bisherigen
  Welten folgen dem Inflationsmodell, das wir anpassen, und haben unabhängige Schäden.
- Neues Verfahren `flach`: wie `formel`, aber der Index ist flach mit dem geschätzten Mittel geplant, wie im Beispiel der Vignette. Es war empfohlen, aber nie simuliert. Ausgewertet
  über alle Bestände und über die, in denen der letzte Wert mehr als 2 Punkte über dem Mittel liegt.
- `gemeinsam10`: `formel` mit einem Zusatz von 10 % des Best Estimate der Großschäden, der Rest aus dem Rückvergleich.
- `mack_index_inflation`: der einfache Gegner ebenfalls mit indexbereinigtem Dreieck.
- Ein Aufschlag gewinnt überall dort, wo das Verfahren zu niedrig ist. Ein Baustein gilt deshalb nur als belegt, wenn er auch einen **pauschalen Aufschlag gleicher
  mittlerer Größe** schlägt (`pauschal_schaetz`, `pauschal_gemeinsam`; beim Simulationsweg Formelquantil mal mittlerem Verhältnis).
- Der Simulationsweg wird nicht neu gerechnet und bleibt mit `basis_nominal` verglichen. Seine Regel im ersten Nachtrag hatte keinen solchen Gegner.

5. Vermutung: `formel` ist in `basis` besser als `basis_nominal` und in keiner Welt schlechter.
6. Vermutung: `flach` ist schlechter, wenn der letzte Wert deutlich über dem Mittel liegt.
7. Vermutung: `gemeinsam10` ist in `kalender` besser, schlägt aber den pauschalen Aufschlag nicht.

**24.12.2026, 23:33 UTC, Runde 2, vor den neuen Ergebnissen.** Beim Umbau gefunden: Spätschäden waren mit einem einzigen Faktor umindiziert, der nur bei gleichbleibender
Inflation stimmt. Mit dem Plan nach dem Modell war ihr Best Estimate im Beispiel dadurch 0,7 Mio. zu hoch. Jetzt zählt der Index jedes Zahlungsjahrs. Ein begonnener Lauf
mit dem alten Stand (4 von 80 Blöcken) wurde abgebrochen und gelöscht, ohne ihn auszuwerten. Der Vergleich mit dem Simulationsweg bleibt auf dem Stand von Runde 1 (`teile/runde1_*`).

**25.12.2026, Ergebnis der Runde 2** (Zahlen aus `sim_haupt.csv`, `sim_flach.csv`, `sim_pauschal.csv`, `sim_weg.csv`)

| Vermutung | Ergebnis |
|---|---|
| 1 | eingetreten, in jeder Welt |
| 2 | gut nur in `kette` (95 %: 5,3 %); in sechs Welten etwas zu oft überschritten (6,2 bis 7,8 %), in `schub` gescheitert (34,8 %) |
| 3, Inflation | eingetreten in sechs von sieben Welten mit Schwankung (6 bis 83 % mehr Verlust ohne sie), in `klein` knapp unter der Schwelle (4,9 %) |
| 3, Schätzfehler | gescheitert: nur in `schub` über der Schwelle (10 %), dort nicht besser als der pauschale Aufschlag |
| `basis`: `mack` genügt | gescheitert: 33 % mehr Verlust; mit Inflation und Indexbereinigung 1 % |
| 4, Simulationsweg | nur in `schub`, dort schlechter als der pauschale Aufschlag (14 gegen 20 %). Die Empfehlung entfällt |
| 5 | eingetreten: `basis_nominal` hat in `basis` 23 % mehr Verlust, sonst 0 bis 2,5 % mehr |
| 6 | teilweise: nach der Regel in `klein`, `schub` und `sprung`, in `kette`, `stetig`, `basis` und `kalender` nicht belegt (je 133 Bestände) |
| 7 | erster Teil gescheitert (nur 2,9 % besser, Schwelle 5 %), zweiter eingetreten (1,6 % Vorsprung vor dem pauschalen Aufschlag, unter der Schwelle) |

**25.12.2026, 02:20 UTC, Nachtrag Runde 3, nach Kenntnis aller Ergebnisse.** Die Prüfung von Seite 1 (`pruefung/befund3.md`) fragte, ob die Aussagen neue Bestände überstehen und
wie es weiter außen und in der Lage des Beispiels aussieht. Dafür liefen je Welt 400 Bestände mit neuen Startwerten (900101 bis 900500, `teile_runde3/`), mit unverändertem Code.
`nachpruefung.R` fasst die sieben Welten ohne `schub` zusammen. Diese Auswertung war nicht vorab geplant; keine Regel und keine Tabelle der Hauptsimulation wurde geändert.
