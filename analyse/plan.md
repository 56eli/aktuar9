# Plan, festgelegt vor der Hauptsimulation (24.12.2026)

Vorher gelaufen: ein Probelauf mit 150 Beständen je Welt, Seeds 1001 bis 1150, um Fehler im Code zu finden. Er zählt nicht zur
Auswertung. Danach geändert: Sonderschäden mit leerem Pool bekommen einen Ersatzwert (`sonder_vk`).

## Vermutungen

1. Die Streuung aus sicr ist deutlich kleiner als der tatsächliche Fehler der Gesamtreserve.
2. Mit Sonderschäden, Basisschäden, Spätschadenzahl, Schätzfehler und Inflation (quadratisch addiert, dann Lognormal mit dem
   Best Estimate als Mittelwert) wird das 95-%- und das 99-%-Quantil ungefähr so oft überschritten, wie es soll.
3. Ohne Schätzfehler oder ohne Inflation reicht es nicht.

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
