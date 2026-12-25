# Nebenrechnungen zum Beispiel (nach beispiel.R und rueckvergleich.R, Sekunden): Inflation unter anderen Annahmen, falsche
# Zusammenfassungen, Einfluss einzelner Schäden auf den Schätzfehler, Rest im Rückvergleich, Einzelreserve bei Basisschäden
source("analyse/daten.R"); g <- lage(); lies <- function(n) read.csv(file.path(ERG, n)); s <- lies("stroeme.csv"); b <- lies("bausteine.csv"); sd0 <- setNames(b$sd, b$baustein); B <- sum(lies("best_estimate.csv")$be)
e <- fehler_lage(g, einzeln = TRUE); L <- function(z) c(z, rep(0, 100))[1:100]; s <- as.data.frame(lapply(s, L)); strom <- (L(e$zahlungen) + L(e$zahlungen_spaet) + s$sonder + s$basis) / 1e6
h <- indices_xmpl[indices_xmpl$Calendar_year <= L0, ]; ohne <- sqrt(sum(sd0[1:5]^2))
z <- function(name, x, se = TRUE) { m <- index_modell(x); i <- inflation_sd(strom, m$phi, m$sigma, if (se) m$se_mu else 0); r <- reserverisiko_formel(B, c(ohne, i)); x <- m$mu + m$phi^(1:100) * (tail(h$Index_gross, 1) - m$mu)   # Start: letzter bekannter Wert
   data.frame(annahme = name, phi = m$phi, sigma = m$sigma, mu = m$mu, se_mu = if (se) m$se_mu else 0, sd_inflation = i, sd_gesamt = r$sd, risiko_95 = r$quantile$risiko[2], risiko_995 = r$quantile$risiko[4], be_prognose = sum(strom * (cumprod(1 + x) / 1.03^(1:100) - 1))) }
i <- rbind(z("1960 bis 2023", h$Index_gross), z("1960 bis 2023, langfristiges Mittel bekannt", h$Index_gross, FALSE), z("1989 bis 2023", h$Index_gross[h$Calendar_year >= 1989]), z("1960 bis 2020", h$Index_gross[h$Calendar_year <= 2020]))
schreibe(i, "inflation_annahmen.csv"); print(i, digits = 3)
inf <- lies("inflation.csv"); t <- function(n, v) data.frame(groesse = n, wert = v); ein <- sort(e$einfluss^2, decreasing = TRUE); r <- lies("rueckvergleich.csv"); r5 <- r[r$horizont == 5, ]; r1 <- r[r$horizont == 1, ]
rest <- function(r) sqrt(max(0, mean(r$fehler^2) - mean(r$sd_zufall^2 + r$sd_schaetz^2))) / mean(r$be)
x <- rbind(t("Summe der Standardabweichungen", sum(sd0[1:6])), t("Wurzel der Quadratsumme", sd0[["gesamt"]]), t("Inflation, Teile fälschlich unabhängig", sqrt(sum(inf$sd_inflation[1:4]^2))), t("Inflation, gemeinsamer Index", inf$sd_inflation[5]),
   t("Schätzfehler", sqrt(e$var_schaetz) / 1e6), t("Schätzfehler ohne die zehn einflussreichsten Schäden", sqrt(sum(ein[-(1:10)])) / 1e6), t("Anteil der zehn einflussreichsten an der Schätzvarianz", sum(ein[1:10]) / sum(ein)), t("Schäden mit Einfluss", sum(ein > 0)),
   t("Schätzfehler, Zeilen fälschlich unabhängig", sqrt(e$var_schaetz_zeilen) / 1e6), t("Schätzvarianz / Zufallsvarianz", e$var_schaetz / (e$var_zufall + e$var_spaet)), t("Besuche je Poolzeile, mit Besuchen gewichtet", with(e$pools[e$pools$zeilen > 0, ], sum(besuche^2 / zeilen) / sum(besuche))),
   t("Besuche je Poolzeile, nur offene Schäden", with(e$pools[e$pools$zeilen > 0 & e$pools$klasse > 0, ], sum(besuche^2 / zeilen) / sum(besuche))), t("Anteil der Besuche geschlossener Schäden", with(e$pools, sum(besuche[klasse == 0]) / sum(besuche))),
   t("Schätzvarianz / Zufallsvarianz, Zeilen fälschlich unabhängig", e$var_schaetz_zeilen / (e$var_zufall + e$var_spaet)), t("Anteil der Besuche in leeren Pools", e$anteil_leer), t("Anteil der Besuche in Pools unter 5 Zeilen", e$anteil_duenn), t("Rückvergleich 1 Jahr: Rest als Variationskoeffizient", rest(r1)), t("Rückvergleich 5 Jahre: Rest als Variationskoeffizient", rest(r5)),
   t("Rückvergleich 5 Jahre: Ist / Best Estimate", sum(r5$ist) / sum(r5$be)), t("Rückvergleich 1 Jahr: Ist / Best Estimate", sum(r1$ist) / sum(r1$be)))
schreibe(x, "zusatz.csv"); print(x, digits = 4)
