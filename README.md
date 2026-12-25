# aktuar9: vom Quantil der Großschadensimulation zum Reserverisiko

> Aus sicr kann ich die Quantile der Großschadensimulation ablesen. Ich brauche ein Paper dazu, wie ich von dort aus auf das gesamte Reserverisiko überleite. Wie könnte ich die Sonderschäden und die Basisschäden einfließen lassen. Und wie ist es mit den fehlenden Komponenten bei den Großschäden, z.B. stochastische Inflation und Modellfehler.
>
> Falls möglich, kann die Berechnung des Modellfehlers als zusätzliche Funktion in das Paket aufgenommen werden.

([aktuar3#83](https://github.com/56eli/aktuar3/issues/83))

**Paper:** [paper/reserverisiko.pdf](paper/reserverisiko.pdf), die erste Seite beantwortet die Frage.

## Antwort in Kürze

- **Überleiten:** nicht Quantile addieren, sondern Varianzen. Aus sicr kommt die Standardabweichung, die übrigen Bausteine kommen quadratisch dazu, am Ende steht ein Lognormalquantil um den gesamten Best Estimate. In den Beispieldaten von sicr liegt das 95-%-Quantil damit 53 Mio. über dem Best Estimate von 194 Mio.; der Zufall der Großschäden allein gäbe 14. Je nachdem, ab welchem Jahr man den Index anpasst, sind es 42 bis 60 Mio.
- **Noch nicht stabil:** Diese erste Antwort hat sich in der letzten Prüfrunde geändert. Vorher standen hier 47 Mio. um 178 Mio., gerechnet mit den flachen 3 % Inflation der Vignette statt auf dem empfohlenen Weg.
- **Sonderschäden:** Best Estimate mal Variationskoeffizient eines Großschadens gleicher Klasse und gleichen Alters. **Basisschäden:** Standardfehler nach Mack auf dem indexbereinigten Dreieck.
- **Was fehlt:** im Beispiel vor allem die Inflation (68 % der Varianz, trifft alle Teile zugleich) und der Schätzfehler der Pools (14 %, größer als der Zufall, den sicr zeigt).
- **Wie gut:** in sieben von acht künstlichen Welten zusammen wird das 95-%-Quantil zu 6,9 % überschritten (sicr allein 21 bis 39 %), das 99,5-%-Quantil zu 1,4 %, fast dreimal so oft, wie es soll. Liegt die letzte Inflation wie im Beispiel weit über dem Mittel, sind es bei 95 % 9,5 %, bei unerkannter Schadeninflation 35 %. Der Schätzfehler verbessert die Quantile nur dort um mehr als die vorab festgelegten 5 %, und ein pauschaler Aufschlag hilft ebenso. Im Rückvergleich zahlten die Großschäden über fünf Jahre nur rund 90 % des Vorhergesagten; das deckt kein Baustein.
- **Einfacher, fast so gut:** Macks Variationskoeffizient aus allen Zahlungen, indexbereinigt, dazu der Baustein Inflation. In sieben von acht Welten ist der Quantilsverlust (ein Gütemaß, kein Geldbetrag) höchstens rund 5 % größer.
- **Funktion:** `large_claims_error()` in `R/sicr_anbindung.R` berechnet den Schätzfehler ohne Simulation. Sie warnt, wenn die Indextabelle nicht zum Stichtag passt: `sicr()` rechnet dann still um Jahre verschoben. Ein falsches Modell erkennt sie nicht; dafür stehen Szenarien im Paper.

## Benutzen

sicr bleibt unverändert. Der Test führt genau diesen Code aus.

```r
library(sicr)
for (f in list.files("R", full.names = TRUE)) source(f)            # Base-R
klassen <- c(1, 200001, 400001, 700001, 1400001)
sonder <- c("Claim#3258", "Claim#3200", "Claim#3164", "Claim#2691", "Claim#1474")

# wie in der Vignette von sicr
ecd <- prepare_data(claims_data_xmpl, indices_xmpl, 400000, 1989, 2023, 3, klassen, pool_of_annuities_xmpl)
ohne <- ecd[!ecd$Claim_id %in% sonder, ]
liste <- generate_claims_list(ohne, 1989, 2023)
history <- generate_history_per_claim(ohne, "Cl_payment_cal", 1989, 2023) + generate_history_per_claim(ohne, "An_payment_cal", 1989, 2023)

# Planindex: läuft vom letzten Wert zum langfristigen Mittel zurück. Der Baustein Inflation gilt nur um diesen Plan herum
infl <- index_modell(indices_xmpl$Index_gross[indices_xmpl$Calendar_year <= 2023])
plan <- index_plan(infl, 250); zukunft <- indices_xmpl$Calendar_year > 2023
indices <- indices_xmpl; indices$Index_gross[zukunft] <- plan
indices$Transition_factor[zukunft] <- indices$Transition_factor[indices$Calendar_year == 2023] * cumprod(1 + plan)

# Anderer Stichtag L: Tabelle vorher auf L + 250 kürzen, sicr() zählt vom Tabellenende. Das Attribut index_year danach wieder setzen
# indices <- indices[indices$Calendar_year <= L + 250, ]; attr(indices, "index_year") <- attr(indices_xmpl, "index_year")

# Großschäden: Best Estimate, Zufall, Schätzfehler (unter 1 s, ohne Simulation)
g <- large_claims_error(ecd, liste, 2023, klassen, 2014:2023, 17, 50, indices, history, exposure_xmpl,
   pool_of_annuities_xmpl, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl)

# Sonderschäden: Variationskoeffizient je Schaden, gewichtet mit der Reserve
so <- generate_claims_list(ecd[ecd$Claim_id %in% sonder, ], 1989, 2023)
tf <- setNames(indices$Transition_factor, indices$Calendar_year)
ix <- structure(unname(tf[as.character(2024:2073)]), wachstum1 = tf[["2024"]] / tf[["2023"]])
vk <- sonder_vk(ecd, so, length(klassen), 2014:2023, 17, 50, ix)$vk
anteil <- so$Cl_reserve / sum(so$Cl_reserve)

# Basisschäden: Mack auf dem indexbereinigten Dreieck, hier zur Kürze aus allen Zahlungen (Basisschäden allein: analyse/niveau.R)
stand <- indices$Transition_factor[indices$Calendar_year %in% 1989:2023]
m <- mack_index(cal_year2dev_year(all_claims_paid_xmpl), stand, plan)

# Zusammenführen, Beträge in Mio. Hier die eigenen Best Estimates der Sonder- und Basisschäden mit diesem Plan einsetzen (Beispiel: analyse/niveau.R)
be <- c(gross = (g$be_bekannt + g$be_spaet) / 1e6, sonder = 25.1, basis = 40.2)
strom <- g$zahlungen / 1e6 * sum(be) / be[["gross"]]               # vereinfacht: alle Teile zahlen im Muster der Großschäden
sd <- c(zufall = sqrt(g$sd_zufall_bekannt^2 + g$sd_zufall_spaet^2) / 1e6, schaetz = g$sd_schaetz / 1e6,
        sonder = be[["sonder"]] * sqrt(sum((vk * anteil)^2)), basis = m$se / m$reserve * be[["basis"]], inflation = inflation_sd(strom, infl$phi, infl$sigma, infl$se_mu))
ergebnis <- reserverisiko_formel(sum(be), sd)                      # $quantile: Quantil und Abstand zum Best Estimate
```

Das Beispiel ist vereinfacht und kommt deshalb bei 95 % auf 56,5 statt 52,8 Mio. über dem Best Estimate von 194,1 Mio. (`analyse/niveau.R`).

**In sicr übernehmen:** `R/schaetzfehler.R` und `R/sicr_anbindung.R` nach `R/` kopieren und `large_claims_error()` exportieren. Neue Pakete sind nicht nötig, bestehende Funktionen bleiben unverändert.

## Nachrechnen

Aus dem Hauptverzeichnis, in dieser Reihenfolge. sicr 1.1.1 (`c0ad2ad`) muss installiert sein, für die Abbildungen auch ggplot2.

| Skript | Inhalt | Dauer |
|---|---|---|
| `tests/test_reserverisiko.R` | Handrechnungen, Mack-Beispiel, Vergleich mit sicr, README-Beispiel | 3 Minuten |
| `analyse/serie.R <teil>`, Teil 1 bis 40 | 2000 Läufe des unveränderten sicr | 25 Minuten |
| `analyse/bootstrap.R 1000` | Schätzfehler: Bootstrap ganzer Schäden | 7 Minuten |
| `analyse/basis_sonder.R` | Basis- und Sonderschäden im Beispiel | Sekunden |
| `analyse/beispiel.R` | Bausteine, Quantile, beide Wege | Sekunden |
| `analyse/niveau.R` | Plan nach dem Modell, Basisschäden indexbereinigt, Anpassungszeitraum des Index, Rückvergleich von Inflation und Basisschäden | Sekunden |
| `analyse/rueckvergleich.R`, `analyse/varianten.R`, `analyse/zusatz.R` | Rückvergleich, andere Einstellungen, Nebenrechnungen | Sekunden bis Minuten |
| `sh analyse/sim_alle.sh` | künstliche Bestände, 8 Welten mal 1000, nach `analyse/plan.md` | etwa 90 Minuten |
| `sh analyse/sim_weg_alle.sh`, dann `analyse/auswertung_weg.R` | Simulationsweg in sechs Welten, Stand Runde 1; die Auswertung vergleicht mit `teile/runde1_*` | etwa 4 Stunden |
| `analyse/nachpruefung.R` | Quantile aller Welten zusammen, neue Bestände (`teile_runde3`), Rückvergleich ohne einzelne Schäden | 1 Minute |
| `analyse/auswertung.R`, `analyse/abbildungen.R`, `analyse/tabellen.R` | Auswertung, Abbildungen, Tabellen | Sekunden |

`analyse/daten.R` und `analyse/welten.R` werden von den anderen Skripten geladen. Das PDF baut `.github/workflows/paper.yml`.

## Verlauf

| Runde | Was dazukam | Was falsch oder zu stark war |
|---|---|---|
| 0 | erste Fassung | – |
| Durchsicht | Tests für Schadenebene, leeren Pool und Sonderschäden; Grenze zum Inflationsmodell | Schätzfehler mit Spätschäden war bei genau einem offenen Schaden zu klein; keine Zahl im Paper betroffen |
| vor Runde 1 | Seite 1 gekürzt, gescheiterte Vermutungen benannt, Mack mit Inflation als Gegner, Simulationsweg in den künstlichen Beständen | Seite 1 verschwieg, dass der Schätzfehler die eigene Schwelle meist verfehlt; Mack ohne Inflation war ein zu schwacher Gegner; der Simulationsweg war ab 99 % empfohlen, aber nur am Beispiel geprüft. Die Empfehlung bleibt, der Gewinn ist meist klein |
| 1 | Eigener Zahlungsstrom der Spätschäden, beide Simulationen neu gerechnet; Einstellung „Ende 38“; Meldung bei zu kurzem Index und fehlendem Exposure; Tests für alle berichtigten Fehler ([Befund](pruefung/befund1.md)) | Spätschäden zahlten so früh wie bekannte: Risiko bei 95 % im Beispiel 47 statt 45 Mio. Andere Einstellungen verschieben den Best Estimate um −8 bis +17 statt −4 bis +17 Mio. Der Simulationsweg ist nur noch in einer statt in zwei Welten belegt besser. „Fiele um 20 Mio.“ bei Anpassung bis 2020 war falsch, er steigt um 11. Die Auswertung ohne die zehn einflussreichsten Bestände benachteiligte auch das richtige Quantil und entfällt. `large_claims_error()` brach ohne Spätschäden ab. Berichtigung zu Befund 6: Die +17 kommen vom Pool aus 20 Jahren, nicht von Tailende 40 (+10) |
| 2 | Plan des Index nach dem Modell (`index_plan()`), Basisschäden indexbereinigt (`mack_index()`), Welten `sprung` und `kalender`, pauschaler Aufschlag als Gegner, Rückvergleich von Inflation und Basisschäden; Hauptsimulation neu ([Befund](pruefung/befund2.md)) | Die 47 Mio. bei 95 % gelten nur, wenn 3 % Inflation der Erwartungswert sind; mit dem Plan nach dem Modell liegt das Quantil 69 Mio. über dem Best Estimate der Vignette. In `basis` lag das Versagen am nominalen Dreieck: 6,8 statt 10,5 % Überschreitung. Die Empfehlung des Simulationswegs ab 99 % entfällt, und der Nutzen des Schätzfehlers für die Quantile ist nicht belegt: Ein pauschaler Aufschlag leistet dasselbe. Spätschäden waren bei schwankendem Index falsch hochgerechnet (0,7 Mio. zu hoch) |
| 3 | Seite 1 auf dem empfohlenen Weg; Anpassungszeitraum des Index; 400 neue Bestände je Welt und Quantile aller Welten zusammen; Warnung bei unpassender Indextabelle; `sonder_vk()` im Beispiel ([Befund](pruefung/befund3.md)) | Die Hauptzahl 47 Mio. folgte nicht der eigenen Empfehlung, richtig sind 53 Mio. um einen Best Estimate von 194. „Andere Zeiträume ändern das Risiko wenig“ gilt nur bei festem Plan, sonst sind es 42 bis 60 Mio. Bei 99,5 % und in der Lage des Beispiels ist der Formelweg deutlicher zu niedrig, als Seite 1 sagte. Mack „höchstens 4 %“ schlechter hielt in neuen Beständen nicht. „Rest von 10 %“ ist vor allem eine Überschätzung in eine Richtung und hängt an wenigen Schäden |

## Offen

- Einjahressicht (Solvency II) und Netto nach Rückversicherung.
- Schadeninflation über dem Index und gemeinsame Schwankungen der Großschäden.
- Simulationsweg in den Welten `sprung` und `kalender`.
- Einfluss der Einstellungen (Klassen, Tail) auf den Rückvergleich.
- Welcher Anpassungszeitraum für den Index besser ist; in den künstlichen Beständen nicht variiert.
- Basisschäden als Mittel aus Zahlungs- und Aufwandsverfahren sowie Renten in den künstlichen Beständen.
- Die Welten teilen sich Startwerte und sind deshalb nicht unabhängig.
- Eine fachliche Prüfung durch einen Aktuar.

Text und Code stammen von Claude (KI). Die Quellen stehen im Paper.
