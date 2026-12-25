# Künstliche Bestände mit bekannter Zukunft. Stichtag = Jahr 0, Pools = Jahre -9 bis 0.
#
#   kette     Großschäden folgen genau der Kette aus den Pools der sicr-Beispieldaten; Inflation AR(1) wie der Beispielindex
#   klein     wie kette, ein Drittel der Großschäden, der Rest unverändert klein skaliert
#   ruhig     wie kette, ohne Inflationsschwankung
#   stetig    Zahlung und Reserve hängen an der stetigen Reserve statt an der Klasse: das Klassenmodell ist falsch
#   basis     wenige Großschäden, viele Basisschäden: hier sollte Mack auf dem Gesamtdreieck genügen
#   schub     wie kette, aber ab dem Stichtag steigen Schäden 1,5 % je Jahr schneller als der Index: kein Verfahren weiß das
#   sprung    wie kette, aber die Inflation springt zwischen zwei Niveaus (2 und 5,5 %) statt einem AR(1)-Modell zu folgen
#   kalender  wie kette, aber alle Großschäden schwanken real gemeinsam: Irrfahrt mit 3 % je Kalenderjahr
WELTEN <- c("kette", "klein", "ruhig", "stetig", "basis", "schub", "sprung", "kalender")
PHI <- .8; SIG <- .011; MU <- .03

welt <- function(name, vorlage) {
   W <- list(name = name, V = vorlage, je_jahr = 25, sigma = SIG, basis = 9e6, schub = 0, sonder = 5)
   if (name == "klein") { W$je_jahr <- 8; W$basis <- 3e6; W$sonder <- 2 }
   if (name == "ruhig") W$sigma <- 0
   if (name == "basis") { W$je_jahr <- 5; W$basis <- 36e6; W$sonder <- 1 }
   if (name == "schub") W$schub <- .015
   W
}
# Vorlage: Poolzeilen des Beispiels je Zelle, Startklasse, Verteilung des Jahres des Großwerdens
vorlage_beispiel <- function(g) {
   p <- g$ecd[g$ecd$Calendar_year %in% g$jp & g$ecd$Dev_year_since_large >= 2 & g$ecd$Dev_year_since_large <= g$et, ]
   dz <- pmin(p$Dev_year_since_large, g$st); z <- p$Ind_cl_payment_cal / .tail_f(p$Dev_year_since_large, g$st, g$et)
   a <- g$ecd[g$ecd$Dev_year_since_large == 1 & g$ecd$Calendar_year %in% g$jp, ]
   list(z = z, x = p$Exit_reserve_class, zelle = split(seq_along(z), factor(p$Entry_reserve_class * g$st + dz, 1:(g$st * (length(g$rc) + 1)))),
        start = a$Exit_reserve_class, z1 = a$Ind_cl_payment_cal, wachs = tabulate(a$Dev_year_of_growing_large, 12) / nrow(a), st = g$st, et = g$et, K = length(g$rc) + 1)
}
# Schadenverläufe in realen Beträgen: Matrizen Zahlung und Klasse nach Jahr (Zeile = Schaden)
verlauf_kette <- function(V, n, klasse, d0 = rep(1, n)) {
   Z <- X <- matrix(0, n, V$et); X[cbind(1:n, d0)] <- klasse; k <- klasse
   for (d in 2:V$et) {
      akt <- which(d0 < d); if (!length(akt)) next
      for (kk in unique(k[akt])) { i <- akt[k[akt] == kk]; r <- V$zelle[[kk * V$st + min(d, V$st)]]
         if (length(r)) { s <- r[sample.int(length(r), length(i), TRUE)]; Z[i, d] <- V$z[s] * .tail_f(d, V$st, V$et); X[i, d] <- V$x[s] } else X[i, d] <- kk }
      k[akt] <- X[akt, d]
   }
   list(Z = Z, X = X)
}
# stetige Welt: vereinfacht nach aktuar8 (analyse/welten.R, 228f67e), Welt A
verlauf_stetig <- function(n, et, rc) {
   Z <- X <- matrix(0, n, et); R <- rlnorm(n, log(4.7e5), .9); k <- function(r) findInterval(r, rc); X[, 1] <- k(R)
   for (d in 2:et) {
      f <- .tail_f(d, 17, et); pay <- c(.11, .10, .07, .07, .06, .06, .055, .055, rep(.041, 41))[d - 1] * f; o <- R > 0; m <- sum(o)
      Z[o, d] <- R[o] * pay * (runif(m) > .5) * 2 * rgamma(m, .7, .7); sprung <- runif(m) < .15
      R[o] <- R[o] * (if (d <= 24) .93 else .95) * ifelse(sprung, exp(rnorm(m, -.18, .6)), exp(rnorm(m, 0, .05))) * (runif(m) > .03); R[R < 1] <- 0; X[, d] <- k(R)
   }
   list(Z = Z, X = X)
}
ar_pfad <- function(n, sigma, x0 = rnorm(1, 0, sigma / sqrt(1 - PHI^2))) { x <- numeric(n); for (i in 1:n) x[i] <- x0 <- PHI * x0 + rnorm(1, 0, sigma); x + MU }

# Inflation mit zwei Niveaus; Mittel und Streuung etwa wie beim Beispielindex (3 und 1,8 %)
sprung_pfad <- function(n) {
   h <- numeric(n); z <- runif(1) < 2 / 7; for (i in 1:n) { z <- if (z) runif(1) > .1 else runif(1) < .04; h[i] <- z }
   a <- numeric(n); x <- 0; for (i in 1:n) a[i] <- x <- .5 * x + rnorm(1, 0, .008); .02 + .035 * h + a
}

bestand <- function(W, rc) {
   V <- W$V; et <- V$et; KOH <- 60; jahre <- -(KOH - 1):110
   infl <- if (W$name == "sprung") sprung_pfad(length(jahre)) else ar_pfad(length(jahre), W$sigma); echt <- cumprod(1 + infl); names(echt) <- jahre; echt <- echt / echt["0"]
   mehr <- ifelse(jahre > 0, (1 + W$schub)^pmax(jahre, 0), 1); names(mehr) <- jahre
   gem <- if (W$name == "kalender") exp(cumsum(rnorm(length(jahre), 0, .03))) else rep(1, length(jahre)); names(gem) <- jahre; gem <- gem / gem["0"]
   nk <- rpois(KOH, W$je_jahr); n <- sum(nk); aj <- rep(-(KOH - 1):0, nk); j <- sample.int(12, n, TRUE, V$wachs); gross <- aj + j - 1
   s <- sample.int(length(V$start), n, TRUE)
   S <- if (W$name == "stetig") verlauf_stetig(n, et, rc) else verlauf_kette(V, n, V$start[s]); S$Z[, 1] <- V$z1[s]
   cal <- outer(gross, 1:et - 1, "+"); nom <- S$Z * (echt * mehr * gem)[as.character(cal)]
   id <- paste0("G", seq_len(n)); da <- gross <= 0
   m <- which(cal >= -9 & cal <= 0 & col(cal) >= 2, arr.ind = TRUE)
   zeilen <- data.frame(Claim_id = id[m[, 1]], Calendar_year = cal[m], Dev_year_since_large = m[, 2], Entry_reserve_class = S$X[cbind(m[, 1], m[, 2] - 1)],
                        Exit_reserve_class = S$X[m], Ind_cl_payment_cal = S$Z[m] * gem[as.character(cal[m])])
   i <- which(da & aj >= -34); alter <- 1 - gross[i]; ok <- alter <= et; i <- i[ok]; alter <- alter[ok]
   offen <- data.frame(Claim_id = id[i], Origin_year = aj[i], Exit_reserve_class = S$X[cbind(i, alter)], Dev_year_since_large = alter,
                       Dev_year_of_growing_large = j[i], Large_since = gross[i])
   h <- matrix(0, length(i), 35, dimnames = list(id[i], -34:0)); q <- which(cal[i, ] >= -34 & cal[i, ] <= 0, arr.ind = TRUE)
   h[cbind(q[, 1], cal[i, ][q] + 35)] <- nom[i, ][q]
   wahr_bekannt <- sum((nom * (cal > 0))[i, ]); wahr_spaet <- sum(nom[!da & aj >= -34, ])
   # Basisschäden: Zuwachs = Volumen * Muster * Schwankung * Index
   a <- dgeom(0:34, .33) * .85 + .15 * dgeom(0:34, .09); a <- a / sum(a)
   B <- outer(1:35, 1:35, function(o, d) W$basis * a[d] * echt[as.character(o + d - 36)] * mehr[as.character(o + d - 36)])
   B <- B * rgamma(35^2, B / 1.2e5, B / 1.2e5); hist <- row(B) + col(B) <= 36
   # Sonderschäden: Klasse 5 im Alter 2 bis 15, Einzelschätzung unverzerrt mit 20 % Fehler
   ds <- sample(2:15, W$sonder, TRUE); sk <- rep(V$K - 1, W$sonder); P <- verlauf_kette(V, W$sonder, sk, ds)
   SZ <- vapply(1:50, function(t) { d <- ds + t; ifelse(d <= et, P$Z[cbind(1:W$sonder, pmin(d, et))], 0) }, numeric(W$sonder)); SZ <- matrix(SZ, W$sonder)
   list(infl = infl[jahre <= 0], echt = echt * mehr * gem, zeilen = zeilen, offen = offen, h = h, B = ifelse(hist, B, NA), wahr = c(bekannt = wahr_bekannt, spaet = wahr_spaet, basis = sum(B[!hist])),
        sonder = data.frame(Claim_id = paste0("S", 1:W$sonder), Exit_reserve_class = sk, Dev_year_since_large = ds), SZ = SZ, faktor = rlnorm(W$sonder, log(6), .4), fehler = exp(rnorm(W$sonder, -.02, .2)))
}
dreieck_gross <- function(b) { D <- matrix(0, 35, 35); o <- b$offen$Origin_year + 35; for (t in 1:35) { d <- t - o + 1; i <- d >= 1; x <- rowsum(b$h[i, t], (d[i] - 1) * 35 + o[i]); D[as.integer(rownames(x))] <- D[as.integer(rownames(x))] + x }; D }
