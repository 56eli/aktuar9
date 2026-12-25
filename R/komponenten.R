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

# Mack auf dem indexbereinigten Dreieck, danach mit dem geplanten Index hochgerechnet. Auf dem nominalen Dreieck schreibt Mack die
# vergangene Inflation fort; der Baustein Inflation misst aber die Abweichung vom Plan.
# zuwachs: Zahlungen je Jahr, Zeile = Anfalljahr, Spalte = Abwicklungsjahr (künftige Felder werden ignoriert)
# index:   Indexstand je vergangenem Kalenderjahr, ältestes zuerst, letzter Wert = Stichtag; plan: künftige Veränderungsraten
# zahlungen: erwarteter Zahlungsstrom je künftigem Jahr; se: Variationskoeffizient der realen Reserve mal geplanter Reserve
mack_index <- function(zuwachs, index, plan) {
   Z <- unname(as.matrix(zuwachs)); I <- nrow(Z); if (ncol(Z) != I) stop("Dreieck muss quadratisch sein")
   if (length(index) != I || anyNA(index)) stop("index braucht einen Wert je Kalenderjahr des Dreiecks")
   if (length(plan) < I - 1 || anyNA(plan[seq_len(I - 1)])) stop("plan ist kürzer als die Abwicklung")
   t <- row(Z) + col(Z) - 1 - I; Z[t > 0] <- 0; if (anyNA(Z)) stop("Dreieck hat Lücken in der Vergangenheit")
   Z <- Z / (index / index[I])[pmin(t, 0) + I]; m <- mack(t(apply(Z, 1, cumsum)))
   anteil <- diff(c(0, 1 / rev(cumprod(rev(m$faktoren))), 1)); real <- c(tapply(outer(m$ultimate, anteil)[t > 0], t[t > 0], sum))
   z <- unname(real) * cumprod(1 + plan[seq_len(I - 1)])
   list(reserve = sum(z), se = m$gesamt[["se"]] / m$gesamt[["reserve"]] * sum(z), zahlungen = z, reserve_real = m$gesamt[["reserve"]])
}

# AR(1) für die Indexveränderung: x_t = mu + phi (x_{t-1} - mu) + eps. phi wird auf [0; 0,99] begrenzt, sonst läuft der Plan davon
index_modell <- function(x) {
   n <- length(x); m <- lm(x[-1] ~ x[-n]); phi <- unname(coef(m)[2])
   if (!is.finite(phi)) stop("Index ohne Schwankung: phi ist nicht schätzbar")
   if (phi > .99) warning("phi über 0,99: Diese Reihe hat kein verlässliches langfristiges Mittel, den Index von Hand planen")
   list(phi = min(.99, max(0, phi)), sigma = sqrt(sum(resid(m)^2) / (n - 3)), mu = unname(coef(m)[1] / (1 - phi)), n = n,
        se_mu = sqrt(sum(resid(m)^2) / (n - 3) / n) / abs(1 - phi), letzte = x[n])
}
# Geplante Veränderungsraten der nächsten T Jahre nach diesem Modell. Der Baustein Inflation gilt nur, wenn der Best Estimate so plant
index_plan <- function(m, T) m$mu + m$phi^seq_len(T) * (m$letzte - m$mu)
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
