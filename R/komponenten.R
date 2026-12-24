# Bausteine für Basisschäden, Sonderschäden und Inflation. Base-R.

# Standardfehler des Chain-Ladder-Verfahrens nach Mack (1993), alle Volumina, ohne Tail.
# dreieck: kumuliert, Zeile = Anfalljahr, Spalte = Abwicklungsjahr, künftige Felder NA oder beliebig (werden ignoriert)
mack <- function(dreieck) {
   C <- unname(as.matrix(dreieck)); I <- nrow(C); if (ncol(C) != I) stop("Dreieck muss quadratisch sein")
   C[row(C) + col(C) > I + 1] <- NA; f <- s2 <- numeric(I - 1)
   for (k in 1:(I - 1)) {
      i <- 1:(I - k); a <- C[i, k]; f[k] <- sum(C[i, k + 1]) / sum(a)
      s2[k] <- if (k < I - 1) sum((C[i, k + 1] - a * f[k])^2 / a) / (I - k - 1) else if (I > 3) min(s2[k - 1]^2 / s2[k - 2], s2[k - 2], s2[k - 1]) else s2[k - 1]
      if (!is.finite(s2[k])) s2[k] <- 0
   }
   F <- C; for (k in 1:(I - 1)) { j <- is.na(F[, k + 1]); F[j, k + 1] <- F[j, k] * f[k] }
   proz <- schaetz <- numeric(I); U <- F[, I]
   for (i in 2:I) for (k in (I + 1 - i):(I - 1)) {
      proz[i] <- proz[i] + U[i]^2 * s2[k] / f[k]^2 / F[i, k]; schaetz[i] <- schaetz[i] + U[i]^2 * s2[k] / f[k]^2 / sum(C[1:(I - k), k]) }
   # Kovarianz der Anfalljahre: dieselben Faktoren
   kov <- 0
   for (i in 2:(I - 1)) for (k in (I + 1 - i):(I - 1)) kov <- kov + 2 * U[i] * sum(U[(i + 1):I]) * s2[k] / f[k]^2 / sum(C[1:(I - k), k])
   stand <- C[cbind(1:I, I:1)]
   list(reserve = U - stand, ultimate = U, faktoren = f, sigma2 = s2, se = sqrt(proz + schaetz),
        gesamt = c(reserve = sum(U - stand), se = sqrt(sum(proz + schaetz) + kov), zufall = sqrt(sum(proz)), schaetz = sqrt(sum(schaetz) + kov)))
}

# AR(1) für die Indexveränderung: x_t = mu + phi (x_{t-1} - mu) + eps
index_modell <- function(x) {
   n <- length(x); m <- lm(x[-1] ~ x[-n]); phi <- unname(coef(m)[2])
   list(phi = phi, sigma = sqrt(sum(resid(m)^2) / (n - 3)), mu = unname(coef(m)[1] / (1 - phi)), n = n,
        se_mu = sqrt(sum(resid(m)^2) / (n - 3) / n) / (1 - phi), letzte = x[n])
}
# n Pfade des Faktors "wahrer Index / geplanter Index" für T Jahre; der Plan gilt als Erwartungswert
index_pfade <- function(n, T, phi, sigma, se_mu = 0) {
   e <- matrix(rnorm(n * T, 0, sigma), n, T); if (T > 1) for (t in 2:T) e[, t] <- e[, t] + phi * e[, t - 1]
   L <- t(apply(e, 1, cumsum)); if (T == 1) L <- t(L)
   sweep(exp(L + rnorm(n, 0, se_mu) %o% (1:T)), 2, exp(index_varianz(T, phi, sigma, se_mu = se_mu) / 2), "/")
}
# Kovarianzmatrix (voll = TRUE) oder Varianz des Logarithmus dieses Faktors
# se_mu: Standardfehler der langfristigen Inflation, wenn sie aus der Historie geschätzt ist
index_varianz <- function(T, phi, sigma, voll = FALSE, se_mu = 0) {
   M <- outer(1:T, 1:T, function(t, s) ifelse(s <= t, if (phi == 1) t - s + 1 else (1 - phi^(t - s + 1)) / (1 - phi), 0)); V <- sigma^2 * tcrossprod(M) + se_mu^2 * outer(1:T, 1:T)
   if (voll) V else diag(V)
}
# Standardabweichung aus der Inflation für einen erwarteten Zahlungsstrom (Satz 4, genau für lognormale Indexfaktoren)
inflation_sd <- function(strom, phi, sigma, se_mu = 0) { V <- index_varianz(length(strom), phi, sigma, TRUE, se_mu); sqrt(sum(outer(strom, strom) * (exp(V) - 1))) }
