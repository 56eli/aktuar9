# STATUS

Arbeitsauftrag und Gedächtnis dieses Laufs. Eine neue Sitzung liest diese Datei und `git log` und macht dann weiter.

## Frage (wörtlich)

dskowasch, 22.12.2026, [aktuar3#83](https://github.com/56eli/aktuar3/issues/83) „Überleitung zum Reserverisiko“:

> Aus sicr kann ich die Quantile der Großschadensimulation ablesen. Ich brauche ein Paper dazu, wie ich von dort aus auf das gesamte Reserverisiko überleite. Wie könnte ich die Sonderschäden und die Basisschäden einfließen lassen. Und wie ist es mit den fehlenden Komponenten bei den Großschäden, z.B. stochastische Inflation und Modellfehler.
>
> Falls möglich, kann die Berechnung des Modellfehlers als zusätzliche Funktion in das Paket aufgenommen werden.

- **F1** Wie komme ich von den Quantilen der Großschadensimulation zum gesamten Reserverisiko?
- **F2** Wie fließen Sonderschäden und Basisschäden ein?
- **F3** Was fehlt bei den Großschäden (stochastische Inflation, Modellfehler), und wie groß ist es?
- **F4** Funktion für den Modellfehler. Sie steht in `R/` dieses Repositorys, mit Hinweis zur Übernahme; sicr bleibt unverändert.

Umfang: mehrere Stunden Simulation.

## Bekannt

sicr 1.1.1 (`c0ad2ad`), aus dem Code gelesen:

- `sicr(n)` gibt den Mittelwert über n Läufe zurück. Die Verteilung kommt aus `sicr_series()`, ein `sicr(n = 1)` je Startwert.
- `sicr_series()` lässt in der Voreinstellung die Spätschäden weg (`drop_ibnr_claims = TRUE`) und gibt nur `Claim_payments` zurück, also ohne Renten.
- Die Pools sind in allen Läufen dieselben: kein Schätzfehler.
- Künftige Indizes sind fest: keine stochastische Inflation.
- Die Zahl der Spätschäden ist fest (Erwartungswert, gerundet); zufällig ist nur ihre Höhe.
- Das Todesjahr der Rentner ist zufällig, die Sterbetafel fest.
- Sonderschäden (`compute_special_claims`) und Basisschäden (`compute_small_claims`) sind Punktschätzungen.
- Zahlungen vor dem Großwerden zählen zu den Basisschäden.

Beispiel der Vignette, Brutto-Reserve in Mio. (n = 100): Großschäden 118,2 (davon Spätschäden 19,0, Renten 10,9),
Basisschäden 37,2 plus Renten 0,6. Fünf Sonderschäden mit 80 % der Einzelfallreserve.

## Entschieden

- Größe: Brutto-Reserve, undiskontiert, auf Endschadenbasis; Rückversicherung und Einjahressicht werden nur eingeordnet.
- Kein Paket außer sicr; Funktionen in Base-R.
- Quellen werden nur zitiert, wenn sie geöffnet wurden.

## Phasen

- [x] 0 Auftrag, Quellen
- [x] 1 Theorie mit Beweisen
- [x] 2 Funktionen und Tests
- [x] 3 Plan, dann Simulation in künstlichen Welten
- [x] 4 Beispieldaten und Rückvergleich
- [x] 5 Paper, README
- [x] 6 Drei Prüfrunden
- [x] 7 Draft-PR
- [ ] 8 Schlussprüfung

Befunde: `pruefung/befund1.md` (Zahlen und Code), `pruefung/befund2.md` (Methode), `pruefung/befund3.md` (Seite 1). `pruefung/auftrag.md` beschreibt einen älteren Ablauf und gilt nicht mehr.

Antwort 1 hat sich in Runde 3 geändert und ist noch nicht stabil. Nächster Schritt: Schlussprüfung starten (`cl1-review.sh --post 1`) und beantworten, dann PR auf ready.
