# Tabellen des Papers aus den CSV (nach auswertung.R, Sekunden)
lies <- function(n) read.csv(paste0("analyse/ergebnisse/", n, ".csv")); z <- function(x, n = 1) sub("-", "$-$", formatC(round(x, n) + 0, digits = n, format = "f", decimal.mark = ","), fixed = TRUE)
tab <- function(name, spalten, kopf, zeilen) writeLines(c(paste0("\\begin{tabular}{", spalten, "}\\toprule"), paste(kopf, "\\\\\\midrule"), paste(zeilen, "\\\\"), "\\bottomrule\\end{tabular}"), paste0("paper/tab_", name, ".tex"))
q <- lies("quantile"); q <- q[q$q >= .9, ]
nam <- c(sicr_abgelesen = "aus sicr abgelesen, feste Spätschadenzahl", formel_nur_zufall = "Formel, nur Zufall", plus_sonder_basis = "dazu Sonder- und Basisschäden", plus_schaetz = "dazu Schätzfehler", formel = "dazu Inflation = \\textbf{Formelweg}", simulation = "Simulationsweg, alle Bausteine")
tab("quantile", "lrrrr", "Quantil & 90\\,\\% & 95\\,\\% & 99\\,\\% & 99,5\\,\\%", sapply(names(nam), function(n) paste(c(nam[[n]], z(q[[n]])), collapse = " & ")))
i <- lies("inflation_annahmen"); tab("inflation", "lrrrrr", "Anpassung & Inflation & gesamt & 95\\,\\% & 99,5\\,\\% & Niveau", with(i, paste(annahme, z(sd_inflation), z(sd_gesamt), z(risiko_95), z(risiko_995), z(be_prognose), sep = " & ")))
v <- lies("varianten"); tab("varianten", "lrrrr", "Einstellung & Best Estimate & Änderung & Zufall & Schätzfehler", with(v, paste(variante, z(be), z(gegen_vignette), z(sd_zufall), z(sd_schaetz), sep = " & ")))
r <- lies("rueckvergleich_kurz"); tab("rueckvergleich", "lrrrr", "Horizont & Stichtage & Ist / Best Estimate & RMS nur Zufall & RMS mit Schätzfehler", with(r, paste(c("nächstes Jahr", "nächste fünf Jahre"), stichtage, paste0(z(100 * ist / be, 0), "\\,\\%"), z(rms_zufall, 2), z(rms_beide, 2), sep = " & ")))
n <- lies("niveau"); n <- n[c(1:3, 5:6), ]; nam <- c("flach 3\\,\\%, Basis nominal (Vignette)", "flach 3\\,\\%, Basis bereinigt", "nach Modell, Basis bereinigt", "flach 3\\,\\%, Mack mit Inflation", "nach Modell, Mack bereinigt mit Inflation")
tab("niveau", "lrrrrr", "& & \\multicolumn{2}{c}{über eigenem BE} & \\multicolumn{2}{c}{über 178,2}\\\\ Plan und Rechnung & BE & 95\\,\\% & 99,5\\,\\% & 95\\,\\% & 99,5\\,\\%",
   with(n, paste(nam, z(be), z(risiko_95), z(risiko_995), z(ueber_vignette_95), z(ueber_vignette_995), sep = " & ")))
r <- lies("niveau_zeitraum"); tab("zeitraum", "lrrrrr", "Anpassung ab & Mittel in \\% & Best Estimate & 95 \\% darüber & 95-\\%-Quantil & 99,5-\\%-Quantil", with(r, paste(ab, z(mittel), z(be), z(risiko_95), z(quantil_95), z(quantil_995), sep = " & ")))
r <- lies("sim_gepoolt"); r <- r[r$bestaende != "zusammen", ]; r$zelle <- paste0(z(r$ueber), " (", z(r$se), ")"); e <- r[r$q == .9, ]
tab("gepoolt", "lrrrrr", "Bestände & Anzahl & 90\\,\\% & 95\\,\\% & 99\\,\\% & 99,5\\,\\%", paste(paste0(ifelse(e$bestaende == "neu", "neu", "Hauptsimulation"), ifelse(e$auswahl == "sieben Welten", ", alle", ", letzter Wert weit über dem Mittel")),
   e$n, sapply(seq_len(nrow(e)), function(i) paste(r$zelle[r$bestaende == e$bestaende[i] & r$auswahl == e$auswahl[i]], collapse = " & ")), sep = " & "))
u <- lies("sim_haupt"); f <- u[u$verfahren == "formel", ]; stern <- function(m, t) ifelse(is.na(t), "0", paste0(z(m, 0), " (", z(t), ")", ifelse(abs(m) >= 5 & abs(t) >= 2 & m * t > 0, "*", "")))
g <- function(m) { x <- u[u$verfahren == m, ]; stern(x$mehr_als_formel, x$t) }
tab("sim", "lrrrrrrrr", "& \\multicolumn{2}{c}{Standardabw.} & \\multicolumn{3}{c}{Überschreitung} & \\multicolumn{3}{c}{Mehrverlust}\\\\ Welt & Formel & Fehler & 95 & 99 & 99,5 & nur sicr & ohne Schätzf. & ohne Inflation",
   paste(f$welt, z(f$sd_mittel), z(f$fehler_rms), z(f$ueber_95), z(f$ueber_99), z(f$ueber_995), g("sicr"), g("teile_inflation"), g("teile_schaetz"), sep = " & "))
tab("gegner", "lrrrrr", "& & & \\multicolumn{3}{c}{Mack auf alle Zahlungen}\\\\ Welt & Basis nominal & Plan flach & allein & mit Inflation & bereinigt, mit Inflation",
   paste(f$welt, g("basis_nominal"), g("flach"), g("mack"), g("mack_inflation"), g("mack_index_inflation"), sep = " & "))
p <- lies("sim_pauschal"); s <- p[p$baustein == "Schätzfehler", ]; k <- p[p$baustein != "Schätzfehler", ]
tab("pauschal", "lrrrrrr", "& \\multicolumn{3}{c}{Schätzfehler} & \\multicolumn{3}{c}{gemeinsame Schwankung 10\\,\\%}\\\\ Welt & Baustein & pauschal & Unterschied & Baustein & pauschal & Unterschied",
   paste(s$welt, stern(s$mit_baustein, s$t_baustein), stern(s$mit_pauschal, s$t_pauschal), stern(s$gegen_pauschal, s$t), stern(k$mit_baustein, k$t_baustein), stern(k$mit_pauschal, k$t_pauschal), stern(k$gegen_pauschal, k$t), sep = " & "))
