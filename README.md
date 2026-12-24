# aktuar9: vom Quantil der Großschadensimulation zum Reserverisiko

> Aus sicr kann ich die Quantile der Großschadensimulation ablesen. Ich brauche ein Paper dazu, wie ich von dort aus auf das gesamte Reserverisiko überleite. Wie könnte ich die Sonderschäden und die Basisschäden einfließen lassen. Und wie ist es mit den fehlenden Komponenten bei den Großschäden, z.B. stochastische Inflation und Modellfehler.
>
> Falls möglich, kann die Berechnung des Modellfehlers als zusätzliche Funktion in das Paket aufgenommen werden.

([aktuar3#83](https://github.com/56eli/aktuar3/issues/83))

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

# Großschäden: Best Estimate, Zufall, Schätzfehler (unter 1 s, ohne Simulation)
g <- large_claims_error(ecd, liste, 2023, klassen, 2014:2023, 17, 50, indices_xmpl, history, exposure_xmpl,
   pool_of_annuities_xmpl, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl)

# Basisschäden: Variationskoeffizient nach Mack, hier zur Kürze aus dem Dreieck aller Zahlungen (Basisschäden allein: analyse/basis_sonder.R)
m <- mack(cal_year2dev_year(inc2cum(all_claims_paid_xmpl)))
vk_basis <- m$gesamt[["se"]] / m$gesamt[["reserve"]]

# Zusammenführen, Beträge in Mio.; 22,8 und 37,8 sind die Best Estimates der Sonder- und Basisschäden aus der Vignette
be <- c(gross = (g$be_bekannt + g$be_spaet) / 1e6, sonder = 22.8, basis = 37.8)
infl <- index_modell(indices_xmpl$Index_gross[indices_xmpl$Calendar_year <= 2023])
strom <- g$zahlungen / 1e6 * sum(be) / be[["gross"]]               # vereinfacht: alle Teile zahlen im Muster der Großschäden
sd <- c(zufall = sqrt(g$sd_zufall_bekannt^2 + g$sd_zufall_spaet^2) / 1e6, schaetz = g$sd_schaetz / 1e6,
        sonder = .65 * 22.8 / sqrt(5), basis = vk_basis * 37.8, inflation = inflation_sd(strom, infl$phi, infl$sigma, infl$se_mu))
ergebnis <- reserverisiko_formel(sum(be), sd)                      # $quantile: Quantil und Abstand zum Best Estimate
```
