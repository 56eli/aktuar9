# Tabellen des Papers aus den CSV (nach auswertung.R, Sekunden)
lies <- function(n) read.csv(paste0("analyse/ergebnisse/", n, ".csv")); z <- function(x, n = 1) sub("-", "$-$", formatC(x, digits = n, format = "f", decimal.mark = ","), fixed = TRUE)
tab <- function(name, spalten, kopf, zeilen) writeLines(c(paste0("\\begin{tabular}{", spalten, "}\\toprule"), paste(kopf, "\\\\\\midrule"), paste(zeilen, "\\\\"), "\\bottomrule\\end{tabular}"), paste0("paper/tab_", name, ".tex"))
q <- lies("quantile"); q <- q[q$q >= .9, ]
nam <- c(sicr_abgelesen = "aus sicr abgelesen, feste Spätschadenzahl", formel_nur_zufall = "Formel, nur Zufall", plus_sonder_basis = "dazu Sonder- und Basisschäden", plus_schaetz = "dazu Schätzfehler", formel = "dazu Inflation = \\textbf{Formelweg}", simulation = "Simulationsweg, alle Bausteine")
tab("quantile", "lrrrr", "Quantil & 90\\,\\% & 95\\,\\% & 99\\,\\% & 99,5\\,\\%", sapply(names(nam), function(n) paste(c(nam[[n]], z(q[[n]])), collapse = " & ")))
i <- lies("inflation_annahmen"); tab("inflation", "lrrrrr", "Anpassung & Inflation & gesamt & 95\\,\\% & 99,5\\,\\% & Niveau", with(i, paste(annahme, z(sd_inflation), z(sd_gesamt), z(risiko_95), z(risiko_995), z(be_prognose), sep = " & ")))
v <- lies("varianten"); tab("varianten", "lrrrr", "Einstellung & Best Estimate & Änderung & Zufall & Schätzfehler", with(v, paste(variante, z(be), z(gegen_vignette), z(sd_zufall), z(sd_schaetz), sep = " & ")))
r <- lies("rueckvergleich_kurz"); tab("rueckvergleich", "lrrrr", "Horizont & Stichtage & Ist / Best Estimate & RMS nur Zufall & RMS mit Schätzfehler", with(r, paste(c("nächstes Jahr", "nächste fünf Jahre"), stichtage, paste0(z(100 * ist / be, 0), "\\,\\%"), z(rms_zufall, 2), z(rms_beide, 2), sep = " & ")))
u <- lies("sim_haupt"); f <- u[u$verfahren == "formel", ]; g <- function(m) { x <- u[u$verfahren == m, ]; ifelse(is.na(x$t) | is.nan(x$t), "0", paste0(z(x$mehr_als_formel, 0), " (", z(x$t), ")", ifelse(x$urteil == "offen", "", "*"))) }
tab("sim", "lrrrrrrrr", "& \\multicolumn{2}{c}{Standardabw.} & \\multicolumn{2}{c}{Überschreitung} & \\multicolumn{4}{c}{Mehrverlust ohne \\dots}\\\\ Welt & Formel & Fehler & 95 & 99,5 & alles (sicr) & Schätzf. & Inflation & Mack",
   paste(f$welt, z(f$sd_mittel), z(f$fehler_rms), z(f$ueber_95), z(f$ueber_995), g("sicr"), g("teile_inflation"), g("teile_schaetz"), g("mack"), sep = " & "))
