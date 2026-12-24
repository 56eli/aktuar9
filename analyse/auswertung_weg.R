# Simulationsweg gegen Formelweg in denselben künstlichen Beständen, nach dem Nachtrag in analyse/plan.md (Sekunden)
E <- "analyse/ergebnisse/"; lies <- function(m) do.call(rbind, lapply(list.files(paste0(E, "teile"), m, full.names = TRUE), read.csv))
welten <- c("kette", "klein", "ruhig", "stetig", "basis", "schub"); Q <- c(.9, .95, .99, .995); s <- lies("^sim_.*csv$"); w <- lies("^weg_.*csv$")
x <- merge(s, w[c("welt", "seed", "be", "q90", "q95", "q99", "q995")], by = c("welt", "seed"))
if (!interactive() && !"teil" %in% commandArgs(TRUE)) stopifnot(nrow(x) == nrow(s), nrow(w) == nrow(s))
stopifnot(!anyNA(x), abs(with(x, be_bekannt + be_spaet + be_sonder + be_basis) / x$be - 1) < 1e-4)      # derselbe Bestand
wahr <- with(x, wahr_bekannt + wahr_spaet + wahr_sonder + wahr_basis)
sd <- with(x, sqrt(sd_bekannt^2 + sd_spaet^2 + sd_sonder^2 + sd_basis^2 + sd_schaetz^2 + sd_inflation^2)); v <- log(1 + (sd / x$be)^2)
F <- sapply(Q, function(q) x$be * exp(qnorm(q) * sqrt(v) - v / 2)); S <- as.matrix(x[c("q90", "q95", "q99", "q995")])
pin <- function(z) sapply(1:4, function(j) (wahr - z[, j]) * (Q[j] - (wahr < z[, j]))); pF <- pin(F); pS <- pin(S)
u <- do.call(rbind, lapply(intersect(welten, x$welt), function(k) { i <- x$welt == k
   do.call(rbind, lapply(list(`99 und 99,5` = 3:4, `alle vier` = 1:4), function(j) {
      a <- rowMeans(pF[i, j]); d <- rowMeans(pS[i, j]) - a; o <- order(-abs(d))[1:10]; m <- 100 * mean(d) / mean(a); t <- mean(d) / sd(d) * sqrt(sum(i))
      data.frame(welt = k, mass = if (length(j) == 2) "99 und 99,5" else "alle vier", n = sum(i), mehr_als_formel = m, t = t, mehr_ohne_top10 = 100 * mean(d[-o]) / mean(a[-o]),
         urteil = if (m <= -5 && t <= -2) "Simulation besser" else if (m >= 5 && t >= 2) "Simulation schlechter" else "offen",
         formel_99 = 100 * mean(wahr[i] > F[i, 3]), weg_99 = 100 * mean(wahr[i] > S[i, 3]), formel_995 = 100 * mean(wahr[i] > F[i, 4]), weg_995 = 100 * mean(wahr[i] > S[i, 4]), q995_verhaeltnis = mean(S[i, 4]) / mean(F[i, 4])) })) }))
h <- u[u$mass == "99 und 99,5", ]; cat("Empfehlung nach Plan:", any(h$urteil == "Simulation besser") && !any(h$urteil == "Simulation schlechter"), "\n")
n <- sapply(u, is.numeric); u[n] <- lapply(u[n], signif, 5); print(u, row.names = FALSE)
if (nrow(x) == nrow(s)) write.csv(u, paste0(E, "sim_weg.csv"), row.names = FALSE)
