# Nachprüfung aus Runde 3 (etwa 1 Minute): gepoolte Überschreitungen, neue Bestände (teile_runde3, erzeugt mit sim_haupt.R, Seeds 900101 bis 900401 je 100),
# Rückvergleich ohne die zehn einflussreichsten Schäden. Standardfehler nach Startwert geclustert: gleicher Startwert heißt gleicher Indexverlauf in mehreren Welten
source("analyse/daten.R"); Q <- c(.9, .95, .99, .995); q2 <- function(...) sqrt(Reduce(`+`, lapply(list(...), `^`, 2)))
liesb <- function(d) do.call(rbind, lapply(list.files(file.path(ERG, d), "^sim_.*csv$", full.names = TRUE), read.csv))
x <- rbind(cbind(stand = "Hauptsimulation", liesb("teile")), cbind(stand = "neu", liesb("teile_runde3"))); stopifnot(!anyDuplicated(x[c("welt", "seed")]))
be <- with(x, be_bekannt + be_spaet + be_sonder + be_basis_index); wahr <- with(x, wahr_bekannt + wahr_spaet + wahr_sonder + wahr_basis)
sf <- with(x, q2(sd_bekannt, sd_spaet, sd_sonder, sd_basis_index, sd_schaetz, sd_inflation_index)); sm <- with(x, q2(sd_mack_index / be_mack_index * be, sd_inflation_index))
quant <- function(s, q) { v <- log(1 + (s / be)^2); be * exp(qnorm(q) * sqrt(v) - v / 2) }
pin <- function(s) rowMeans(sapply(Q, function(q) { z <- quant(s, q); (wahr - z) * (q - (wahr < z)) })); d <- pin(sm) - pin(sf); p0 <- pin(sf)
staende <- list(Hauptsimulation = x$stand == "Hauptsimulation", neu = x$stand == "neu", zusammen = TRUE); g <- m <- NULL
for (n in names(staende)) { s <- staende[[n]]
   for (a in c("sieben Welten", "letzter Wert über 2 Punkte über dem Mittel")) { i <- s & x$welt != "schub" & (a == "sieben Welten" | x$letzte - x$mu > .02)
      for (q in Q) { u <- (wahr > quant(sf, q))[i]; r <- rowsum(u - mean(u), x$seed[i]); g <- rbind(g, data.frame(bestaende = n, auswahl = a, q = q, n = length(u), startwerte = nrow(r), ueber = 100 * mean(u), se = 100 * sqrt(sum(r^2)) / length(u), be_fehlt = mean((wahr - be)[i]))) } }
   for (w in unique(x$welt)) { i <- s & x$welt == w; m <- rbind(m, data.frame(bestaende = n, welt = w, n = sum(i), mack_mehrverlust = 100 * mean(d[i]) / mean(p0[i]), t = mean(d[i]) / sd(d[i]) * sqrt(sum(i)))) } }
schreibe(g, "sim_gepoolt.csv"); schreibe(m, "sim_mack_neu.csv"); print(g, digits = 3); print(m, digits = 2)
# Rückvergleich über fünf Jahre je Schaden, wie rueckvergleich.R
eins <- structure(rep(1, 250), wachstum1 = 1); ganz <- as.data.frame(prepare_data(claims_data_xmpl, indices_xmpl, SCHWELLE, F0, L0, 3, RC, pool_of_annuities_xmpl)); A <- NULL; vs <- NULL
for (y in 1998:2018) { e <- as.data.frame(prepare_data(claims_data_xmpl[claims_data_xmpl$Calendar_year <= y, ], indices_xmpl, SCHWELLE, F0, y, 3, RC, pool_of_annuities_xmpl)); o <- generate_claims_list(e, F0, y)
   s <- schaetzfehler(e, o, 5, max(F0, y - 9):y, ST, ET, eins, horizont = 5, einzeln = TRUE); a <- ganz[ganz$Claim_id %in% o$Claim_id & ganz$Calendar_year > y & ganz$Calendar_year <= y + 5, ]
   z <- tapply(a$Ind_cl_payment_cal, factor(a$Claim_id, o$Claim_id), sum); z[is.na(z)] <- 0; A <- rbind(A, data.frame(y = y, id = o$Claim_id, ist = c(z), be = s$einzel$be, var = s$einzel$var)); vs <- c(vs, s$var_schaetz) }
k <- tapply(A$ist - A$be, A$id, sum); weg <- list(alle = NULL, "ohne die zehn mit größter Abweichung" = order(-abs(k))[1:10], "ohne die zehn am stärksten überschätzten" = order(k)[1:10], "ohne die zehn am stärksten unterschätzten" = order(-k)[1:10])
r <- do.call(rbind, lapply(names(weg), function(n) { j <- !A$id %in% names(k)[weg[[n]]]; b <- rowsum(A[j, c("ist", "be", "var")], A$y[j])
   data.frame(schaeden = n, ist_zu_be = 100 * sum(b$ist) / sum(b$be), rest = 100 * sqrt(max(0, mean((b$ist - b$be)^2) - mean(b$var + vs))) / mean(b$be)) }))
schreibe(r, "rueckvergleich_zehn.csv"); print(r, digits = 3)
