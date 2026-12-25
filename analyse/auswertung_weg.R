# Simulationsweg gegen Formelweg in denselben künstlichen Beständen, nach dem Nachtrag in analyse/plan.md (Sekunden).
# Stand Runde 1 (Commit 6d90b1d, Blöcke `runde1_*` und `weg_*`), weil der Simulationsweg etwa 4 Stunden rechnet. Beide mit Mack auf dem nominalen Dreieck (`basis_nominal`), so wie der Simulationsweg gerechnet wurde. pauschal: Formelquantile mal
# mittlerem Verhältnis der beiden Wege, also ein Aufschlag gleicher Größe ohne Simulation (Runde 2)
E <- "analyse/ergebnisse/"; lies <- function(m) do.call(rbind, lapply(list.files(paste0(E, "teile"), m, full.names = TRUE), read.csv))
welten <- c("kette", "klein", "ruhig", "stetig", "basis", "schub"); Q <- c(.9, .95, .99, .995); s <- lies("^runde1_.*csv$"); s <- s[s$welt %in% welten, ]; w <- lies("^weg_.*csv$")
x <- merge(s, w[c("welt", "seed", "be", "q90", "q95", "q99", "q995")], by = c("welt", "seed"))
if (!interactive() && !"teil" %in% commandArgs(TRUE)) stopifnot(nrow(x) == nrow(s), nrow(w) == nrow(s))
stopifnot(!anyNA(x), abs(with(x, be_bekannt + be_spaet + be_sonder + be_basis) / x$be - 1) < 1e-4)      # derselbe Bestand
wahr <- with(x, wahr_bekannt + wahr_spaet + wahr_sonder + wahr_basis)
sd <- with(x, sqrt(sd_bekannt^2 + sd_spaet^2 + sd_sonder^2 + sd_basis^2 + sd_schaetz^2 + sd_inflation^2)); v <- log(1 + (sd / x$be)^2)
F <- sapply(Q, function(q) x$be * exp(qnorm(q) * sqrt(v) - v / 2)); S <- as.matrix(x[c("q90", "q95", "q99", "q995")])
pin <- function(z) sapply(1:4, function(j) (wahr - z[, j]) * (Q[j] - (wahr < z[, j]))); pF <- pin(F); pS <- pin(S); P <- F; for (j in 1:4) P[, j] <- F[, j] * ave(S[, j], x$welt) / ave(F[, j], x$welt); pP <- pin(P)
u <- do.call(rbind, lapply(intersect(welten, x$welt), function(k) { i <- x$welt == k
   do.call(rbind, lapply(list(`99 und 99,5` = 3:4, `alle vier` = 1:4), function(j) {
      a <- rowMeans(pF[i, j]); d <- rowMeans(pS[i, j]) - a; m <- 100 * mean(d) / mean(a); t <- mean(d) / sd(d) * sqrt(sum(i)); e <- rowMeans(pP[i, j]) - a; d2 <- d - e
      data.frame(welt = k, mass = if (length(j) == 2) "99 und 99,5" else "alle vier", n = sum(i), mehr_als_formel = m, t = t, pauschal = 100 * mean(e) / mean(a), t_gegen_pauschal = mean(d2) / sd(d2) * sqrt(sum(i)),
         urteil = if (m <= -5 && t <= -2) "Simulation besser" else if (m >= 5 && t >= 2) "Simulation schlechter" else "offen",
         formel_99 = 100 * mean(wahr[i] > F[i, 3]), weg_99 = 100 * mean(wahr[i] > S[i, 3]), formel_995 = 100 * mean(wahr[i] > F[i, 4]), weg_995 = 100 * mean(wahr[i] > S[i, 4]), q995_verhaeltnis = mean(S[i, 4]) / mean(F[i, 4])) })) }))
h <- u[u$mass == "99 und 99,5", ]; cat("Empfehlung nach dem ersten Nachtrag:", any(h$urteil == "Simulation besser") && !any(h$urteil == "Simulation schlechter"), "\n")
n <- sapply(u, is.numeric); u[n] <- lapply(u[n], signif, 5); print(u, row.names = FALSE)
if (nrow(x) == nrow(s)) write.csv(u, paste0(E, "sim_weg.csv"), row.names = FALSE)
