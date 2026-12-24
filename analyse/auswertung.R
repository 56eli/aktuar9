# Auswertung der Hauptsimulation nach analyse/plan.md (Sekunden)
E <- "analyse/ergebnisse/"; f <- list.files(paste0(E, "teile"), "^sim_.*csv$", full.names = TRUE); x <- do.call(rbind, lapply(f, read.csv))
Q <- c(.9, .95, .99, .995); welten <- c("kette", "klein", "ruhig", "stetig", "basis", "schub"); x <- x[order(match(x$welt, welten), x$seed), ]
x$be <- with(x, be_bekannt + be_spaet + be_sonder + be_basis); x$wahr <- with(x, wahr_bekannt + wahr_spaet + wahr_sonder + wahr_basis); x$fehler <- x$wahr - x$be
q2 <- function(...) sqrt(Reduce(`+`, lapply(list(...), `^`, 2)))
S <- with(x, list(sicr = q2(sd_bekannt, sd_spaet), teile = q2(sd_bekannt, sd_spaet, sd_sonder, sd_basis), teile_schaetz = q2(sd_bekannt, sd_spaet, sd_sonder, sd_basis, sd_schaetz),
   teile_inflation = q2(sd_bekannt, sd_spaet, sd_sonder, sd_basis, sd_inflation), formel = q2(sd_bekannt, sd_spaet, sd_sonder, sd_basis, sd_schaetz, sd_inflation), mack = sd_mack_gesamt / be_mack_gesamt * be,
   mack_inflation = q2(sd_mack_gesamt / be_mack_gesamt * be, sd_inflation)))   # nachträglich, siehe plan.md
stopifnot(!anyNA(unlist(S)))
quant <- function(s, q) { v <- log(1 + (s / x$be)^2); x$be * exp(qnorm(q) * sqrt(v) - v / 2) }
pin <- lapply(S, function(s) rowMeans(sapply(Q, function(q) { z <- quant(s, q); (x$wahr - z) * (q - (x$wahr < z)) })))
u <- v <- p <- NULL
for (w in welten) { i <- x$welt == w; n <- sum(i); if (!n) next
   for (m in names(S)) { d <- pin[[m]][i] - pin$formel[i]
      u <- rbind(u, data.frame(welt = w, verfahren = m, n = n, sd_mittel = sqrt(mean(S[[m]][i]^2)), fehler_rms = sqrt(mean(x$fehler[i]^2)), verlust = 100 * mean(pin[[m]][i]) / mean(x$be[i]), mehr_als_formel = 100 * mean(d) / mean(pin$formel[i]), t = if (m == "formel") NA else mean(d) / sd(d) * sqrt(n),
         mehr_ohne_top10 = { k <- order(-abs(d))[1:10]; 100 * mean(d[-k]) / mean(pin$formel[i][-k]) }, t(setNames(sapply(Q, function(q) 100 * mean(x$wahr[i] > quant(S[[m]], q)[i])), paste0("ueber_", c("90", "95", "99", "995")))))) }
   y <- x[i, ]; teil <- function(name, e, s) data.frame(welt = w, baustein = name, be = NA, verzerrung = mean(e), fehler_sd = sd(e), fehler_rms = sqrt(mean(e^2)), vorhergesagt = sqrt(mean(s^2)))
   v <- rbind(v, with(y, rbind(teil("Großschäden, nur Zufall", wahr_bekannt + wahr_spaet - be_bekannt - be_spaet, q2(sd_bekannt, sd_spaet)), teil("Großschäden, mit Schätzfehler und Inflation", wahr_bekannt + wahr_spaet - be_bekannt - be_spaet, q2(sd_bekannt, sd_spaet, sd_schaetz, sd_inflation_gross)),
      teil("Sonderschäden", wahr_sonder - be_sonder, sd_sonder), teil("Basisschäden, Mack", wahr_basis - be_basis, sd_basis), teil("Basisschäden, mit Inflation", wahr_basis - be_basis, q2(sd_basis, sd_inflation_basis)), teil("gesamt", fehler, S$formel[i]))))
}
u$urteil <- ifelse(u$verfahren == "formel", "", ifelse(u$mehr_als_formel >= 5 & u$t >= 2, "Formel besser", ifelse(u$mehr_als_formel <= -5 & u$t <= -2, "Formel schlechter", "offen")))
v$be <- NULL; r <- function(d) { i <- sapply(d, is.numeric); d[i] <- lapply(d[i], signif, 5); d }
write.csv(r(u), paste0(E, "sim_haupt.csv"), row.names = FALSE); write.csv(r(v), paste0(E, "sim_bausteine.csv"), row.names = FALSE)
print(cbind(u[1:3], round(u[4:12], 2), u["ueber_995"], u["urteil"]), row.names = FALSE); print(cbind(v[1:2], round(v[-(1:2)], 2)), row.names = FALSE)
