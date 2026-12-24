# Auswertung der Hauptsimulation nach analyse/plan.md (Sekunden). Mit "teil" auch, wenn noch Blöcke fehlen; dann ohne CSV
E <- "analyse/ergebnisse/"; f <- list.files(paste0(E, "teile"), "^sim_.*csv$", full.names = TRUE); x <- do.call(rbind, lapply(f, read.csv)); teil <- "teil" %in% commandArgs(TRUE)
Q <- c(.9, .95, .99, .995); welten <- c("kette", "klein", "ruhig", "stetig", "basis", "schub", "sprung", "kalender"); x <- x[order(match(x$welt, welten), x$seed), ]
stopifnot(teil || all(table(factor(x$welt, welten)) == 1000), !anyDuplicated(x[c("welt", "seed")]), !anyNA(x))
q2 <- function(...) sqrt(Reduce(`+`, lapply(list(...), `^`, 2))); wahr <- with(x, wahr_bekannt + wahr_spaet + wahr_sonder + wahr_basis)
# je Verfahren Best Estimate und Standardabweichung; `formel` ist das empfohlene
gross <- with(x, be_bekannt + be_spaet); be <- with(x, gross + be_sonder + be_basis_index); be0 <- with(x, gross + be_sonder + be_basis); bef <- with(x, flach_be_gross + be_sonder + flach_be_basis)
V <- with(x, { z <- q2(sd_bekannt, sd_spaet); t <- q2(z, sd_sonder, sd_basis_index); mv <- sd_mack_gesamt / be_mack_gesamt * be; list(
   sicr = list(be, z), teile = list(be, t), teile_schaetz = list(be, q2(t, sd_schaetz)), teile_inflation = list(be, q2(t, sd_inflation_index)), formel = list(be, q2(t, sd_schaetz, sd_inflation_index)),
   mack = list(be, mv), mack_inflation = list(be, q2(mv, sd_inflation_index)), mack_index_inflation = list(be, q2(sd_mack_index / be_mack_index * be, sd_inflation_index)),
   basis_nominal = list(be0, q2(z, sd_sonder, sd_basis, sd_schaetz, sd_inflation)), flach = list(bef, q2(flach_sd_zufall, flach_sd_schaetz, flach_sd_sonder, flach_sd_basis, flach_sd_inflation)),
   gemeinsam10 = list(be, q2(t, sd_schaetz, sd_inflation_index, .1 * gross))) })
# pauschaler Aufschlag gleicher mittlerer Größe, je Welt
mal <- function(ohne, mit) { f <- V[[mit]][[2]] / V[[ohne]][[2]]; list(V[[ohne]][[1]], V[[ohne]][[2]] * ave(f, x$welt)) }
V$pauschal_schaetz <- mal("teile_inflation", "formel"); V$pauschal_gemeinsam <- mal("formel", "gemeinsam10")
quant <- function(v, q) { s <- log(1 + (v[[2]] / v[[1]])^2); v[[1]] * exp(qnorm(q) * sqrt(s) - s / 2) }
pin <- lapply(V, function(v) rowMeans(sapply(Q, function(q) { z <- quant(v, q); (wahr - z) * (q - (wahr < z)) })))
ueber <- function(m, q, i) 100 * mean(wahr[i] > quant(V[[m]], q)[i])
# Verlust von a gegenüber b in % von b, mit gepaarten Standardfehlern
gegen <- function(a, b, i) { d <- pin[[a]][i] - pin[[b]][i]; c(100 * mean(d) / mean(pin[[b]][i]), if (sd(d) > 0) mean(d) / sd(d) * sqrt(sum(i)) else NA) }
u <- v <- p <- fl <- NULL
for (w in intersect(welten, x$welt)) { i <- x$welt == w; n <- sum(i)
   for (m in names(V)) { g <- gegen(m, "formel", i); fe <- (wahr - V[[m]][[1]])[i]
      u <- rbind(u, data.frame(welt = w, verfahren = m, n = n, sd_mittel = sqrt(mean(V[[m]][[2]][i]^2)), verzerrung = mean(fe), fehler_rms = sqrt(mean(fe^2)), verlust = 100 * mean(pin[[m]][i]) / mean(be[i]), mehr_als_formel = g[1], t = g[2],
         t(setNames(sapply(Q, function(q) ueber(m, q, i)), paste0("ueber_", c("90", "95", "99", "995")))))) }
   y <- x[i, ]; zeile <- function(name, e, s) data.frame(welt = w, baustein = name, verzerrung = mean(e), fehler_sd = sd(e), fehler_rms = sqrt(mean(e^2)), vorhergesagt = sqrt(mean(s^2)))
   v <- rbind(v, with(y, { eg <- wahr_bekannt + wahr_spaet - be_bekannt - be_spaet; rbind(zeile("Großschäden, nur Zufall", eg, q2(sd_bekannt, sd_spaet)), zeile("Großschäden, mit Schätzfehler", eg, q2(sd_bekannt, sd_spaet, sd_schaetz)),
      zeile("Großschäden, mit Schätzfehler und Inflation", eg, q2(sd_bekannt, sd_spaet, sd_schaetz, sd_inflation_gross)), zeile("Sonderschäden", wahr_sonder - be_sonder, sd_sonder),
      zeile("Basisschäden nominal, mit Inflation", wahr_basis - be_basis, q2(sd_basis, sd_inflation_basis)), zeile("Basisschäden indexbereinigt, mit Inflation", wahr_basis - be_basis_index, q2(sd_basis_index, sd_inflation_basis_index)),
      zeile("gesamt", (wahr - be)[i], V$formel[[2]][i])) }))
   # Baustein gegen pauschalen Aufschlag, jeweils gegenüber dem Verfahren ohne ihn; gegen_pauschal: Baustein gegenüber Aufschlag
   for (b in list(c("Schätzfehler", "teile_inflation", "formel", "pauschal_schaetz"), c("gemeinsam 10 %", "formel", "gemeinsam10", "pauschal_gemeinsam"))) { a <- gegen(b[3], b[2], i); c <- gegen(b[4], b[2], i); d <- gegen(b[3], b[4], i)
      p <- rbind(p, data.frame(welt = w, baustein = b[1], faktor = mean((V[[b[4]]][[2]] / V[[b[2]]][[2]])[i]), mit_baustein = a[1], t_baustein = a[2], mit_pauschal = c[1], t_pauschal = c[2], gegen_pauschal = d[1], t = d[2])) }
   for (l in c("alle", "letzter Wert über 2 Punkte über dem Mittel")) { j <- i & (l == "alle" | x$letzte - x$mu > .02); if (sum(j) < 2) next; g <- gegen("flach", "formel", j)
      fl <- rbind(fl, data.frame(welt = w, auswahl = l, n = sum(j), abstand = 100 * mean((x$letzte - x$mu)[j]), be_fehlt_flach = mean((wahr - bef)[j]), be_fehlt_modell = mean((wahr - be)[j]), ueber_95_flach = ueber("flach", .95, j), ueber_95_modell = ueber("formel", .95, j), mehrverlust_flach = g[1], t = g[2])) }
}
urteil <- function(m, t) ifelse(is.na(t), "", ifelse(m >= 5 & t >= 2, "Formel besser", ifelse(m <= -5 & t <= -2, "Formel schlechter", "offen"))); u$urteil <- urteil(u$mehr_als_formel, u$t)
r <- function(d) { i <- sapply(d, is.numeric); d[i] <- lapply(d[i], signif, 5); row.names(d) <- NULL; d }; aus <- list(sim_haupt = u, sim_bausteine = v, sim_pauschal = p, sim_flach = fl)
for (n in names(aus)) { a <- r(aus[[n]]); if (!teil) write.csv(a, paste0(E, n, ".csv"), row.names = FALSE); k <- sapply(a, is.numeric); a[k] <- lapply(a[k], round, 2); cat("\n", n, "\n"); print(a, row.names = FALSE) }
