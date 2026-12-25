# Gesamtes Reserverisiko aus den Bausteinen. Base-R.

# Formelweg: Varianzen addieren, Lognormalverteilung mit dem Best Estimate als Mittelwert.
# be: Best Estimate der gesamten Reserve; sd: benannte Standardabweichungen der (unabhängigen) Bausteine
reserverisiko_formel <- function(be, sd, q = c(.9, .95, .99, .995)) {
   s <- sqrt(sum(sd^2)); v <- log(1 + (s / be)^2); Q <- be * exp(qnorm(q) * sqrt(v) - v / 2)
   list(sd = s, vk = s / be, anteil = sd^2 / s^2, quantile = data.frame(q = q, quantil = Q, risiko = Q - be))
}

# Simulationsweg: Läufe aus sicr_series() Lauf für Lauf mit den fehlenden Bausteinen verbinden.
# bekannt, spaet  Matrizen Lauf x künftiges Kalenderjahr (Summe über die Schäden, Spalte Gross_sum)
# anzahl_spaet    Zahl der Spätschäden in sicr; macht sie Poisson-verteilt
# schaetz_vk      Schätzfehler der Großschäden als Variationskoeffizient
# sonder          Matrix Sonderschaden x Kalenderjahr (Best Estimate), sonder_vk je Zeile
# basis           Zahlungsstrom der Basisschäden, basis_vk ihr Variationskoeffizient
# index           Liste phi, sigma, se_mu; indexiert: Anteil des Zahlungsstroms der Großschäden, der am Index hängt (Rest: Renten)
# n               Zahl der Läufe; die sicr-Läufe werden dafür der Reihe nach wiederholt
reserverisiko <- function(bekannt, spaet, anzahl_spaet, schaetz_vk, sonder, sonder_vk, basis, basis_vk, index, indexiert = 1, n = nrow(bekannt)) {
   lauf <- rep_len(seq_len(nrow(bekannt)), n); T <- max(ncol(bekannt), ncol(spaet), ncol(sonder), length(basis))
   fuell <- function(m) { m <- rbind(m); cbind(m, matrix(0, nrow(m), T - ncol(m))) }
   ln <- function(vk) { s <- sqrt(log(1 + vk^2)); exp(rnorm(n, -s^2 / 2, s)) }
   G <- index_pfade(n, T, index$phi, index$sigma, index$se_mu)
   gross <- (fuell(bekannt)[lauf, ] + fuell(spaet)[lauf, ] * (if (anzahl_spaet > 0) rpois(n, anzahl_spaet) / anzahl_spaet else 0)) * ln(schaetz_vk)
   gross <- rowSums(gross * (1 + indexiert * (G - 1)))
   S <- fuell(sonder); s <- numeric(n); for (i in seq_len(nrow(S))) s <- s + ln(sonder_vk[i]) * c(G %*% S[i, ])
   b <- ln(basis_vk) * c(G %*% fuell(basis)[1, ])
   data.frame(gross = gross, sonder = s, basis = b, gesamt = gross + s + b)
}
