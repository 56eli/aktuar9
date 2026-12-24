# Simulationsweg in denselben künstlichen Beständen wie sim_haupt.R: Quantile je Bestand (Mio.).
# Aufruf: Rscript analyse/sim_weg.R <Welt> <erster Seed> <Anzahl>     (nach sim_haupt.R; Auswertung: auswertung_weg.R)
source("analyse/daten.R"); source("analyse/welten.R")
LAEUFE <- 500; N_GES <- 10000; Q <- c(.9, .95, .99, .995)

# Läufe der Kette wie in sicr: je Schaden und Jahr eine Zeile aus dem Pool. klasse, alter: Stand am Stichtag, ein Eintrag je Schaden und Lauf.
# Rückgabe: Matrix Lauf x Jahr. index: geplanter Index je Jahr; versatz: je Eintrag, die Zahlung des Jahres t fällt mit dessen Index in das Jahr t + versatz
ketten <- function(zeilen, klasse, alter, lauf, index, K, jahre, st, et, versatz = NULL) {
   p <- zeilen[zeilen$Calendar_year %in% jahre & zeilen$Dev_year_since_large >= 2 & zeilen$Dev_year_since_large <= et, ]
   z <- p$Ind_cl_payment_cal / .tail_f(p$Dev_year_since_large, st, et); k2 <- p$Exit_reserve_class
   cell <- p$Entry_reserve_class * st + pmin(p$Dev_year_since_large, st); o <- order(cell); z <- z[o]; k2 <- k2[o]
   n <- tabulate(cell, K * st); ab <- cumsum(n) - n
   # tot: Pool zahlt nie und behält die Klasse, auch in allen späteren Jahren; dort ändert Ziehen nichts
   ruht <- rep(TRUE, K * st); s <- z != 0 | k2 != (cell[o] - 1) %/% st; ruht[unique(cell[o][s])] <- FALSE
   tot <- c(apply(matrix(ruht, st), 2, function(x) rev(cumprod(rev(x))) == 1))
   R <- max(lauf); m <- matrix(0, R, et - 1 + max(0, versatz)); i <- seq_along(klasse); k <- klasse
   for (t in 1:(et - 1)) {
      d <- alter[i] + t; c0 <- k * st + pmin(d, st); a <- d <= et & !tot[pmax(c0, 1)]; i <- i[a]; k <- k[a]; d <- d[a]; c0 <- c0[a]; if (!length(i)) break
      r <- ab[c0] + 1 + floor(runif(length(i)) * n[c0]); voll <- n[c0] > 0; r[!voll] <- 1
      x <- ifelse(voll, z[r], 0) * .tail_f(d, st, et) * index[if (is.null(versatz)) t else t + versatz[i]]; k <- ifelse(voll, k2[r], k)
      if (is.null(versatz)) { s <- rowsum(x, lauf[i]); m[as.integer(rownames(s)), t] <- s } else { s <- rowsum(x, (t + versatz[i] - 1) * R + lauf[i]); q <- as.integer(rownames(s)); m[q] <- m[q] + s }
   }
   m
}
# Spätschäden: feste Anzahl je Anfalljahr und Jahr des Großwerdens, Vorlage zufällig; Betrag: bisherige plus künftige Zahlungen der Vorlage, verschoben und umindiziert
spaete <- function(sp, zeilen, offen, index, K, jahre, st, et, R) {
   if (sum(sp$anzahl) == 0) return(matrix(0, R, 1))
   # Zeilen von sp$zeilen mit Gewicht `anzahl` ziehen: gleiche Mischung über alle Spätschäden, feste Gesamtzahl
   N <- round(sum(sp$anzahl)); j <- sample.int(nrow(sp$zeilen), N * R, TRUE, sp$zeilen$anzahl); v <- sp$zeilen[j, ]; o <- match(v$Claim_id, offen$Claim_id); l <- rep(seq_len(R), each = N)
   m <- ketten(zeilen, offen$Exit_reserve_class[o], offen$Dev_year_since_large[o], l, index, K, jahre, st, et, v$s)
   b <- matrix(tabulate((j - 1) * R + l, R * nrow(sp$zeilen)), R) %*% sp$verlauf; T <- max(ncol(m), ncol(b))
   cbind(m, matrix(0, R, T - ncol(m))) + cbind(b, matrix(0, R, T - ncol(b)))
}
ein <- function(seed, W, laeufe = LAEUFE, n = N_GES) {
   set.seed(seed); b <- bestand(W, RC); im <- if (sd(b$infl) > 0) index_modell(b$infl) else list(phi = 0, sigma = 0, mu = MU, se_mu = 0, letzte = MU)
   im$phi <- min(.99, max(0, im$phi)); plan <- im$mu + im$phi^(1:110) * (im$letzte - im$mu)
   tf <- c(cumprod(1 + b$infl) / prod(1 + b$infl), cumprod(1 + plan)); names(tf) <- c(-59:0, 1:110)
   ix <- structure(unname(tf[as.character(1:110)]), wachstum1 = unname(tf["1"])); JW <- -9:0; vol <- setNames(rep(1, 35), -34:0)
   sp <- spaetschaeden(b$offen, b$h, vol, JW, tf, 0); r <- schaetzfehler(b$zeilen, b$offen, 5, JW, ST, ET, ix, NULL, NULL, sp)
   so <- schaetzfehler(b$zeilen, b$sonder, 5, JW, ST, ET, ix, einzeln = TRUE)
   v <- schaetzfehler(WV, b$sonder, 5, JP, ST, ET, structure(cumprod(rep(1 + MU, 110)), wachstum1 = 1 + MU), einzeln = TRUE)$einzel$be
   sbe <- v * b$faktor * b$fehler; scv <- sonder_vk(b$zeilen, b$sonder, 5, JW, ST, ET, ix)$vk
   mb <- mack(t(apply(b$B, 1, function(x) cumsum(ifelse(is.na(x), 0, x))))); D <- mb$ultimate; q <- diff(c(0, 1 / rev(cumprod(rev(mb$faktoren))), 1))
   o <- outer(1:35, 1:35, function(i, j) D[i] * q[j]); tt <- row(o) + col(o) - 36; zb <- c(tapply(o[tt > 0], tt[tt > 0], sum)); be_b <- mb$gesamt[["reserve"]]
   zs <- if (sum(so$zahlungen) > 0) so$zahlungen / sum(so$zahlungen) else r$zahlungen / sum(r$zahlungen)
   # Läufe wie in sicr
   m <- nrow(b$offen); A <- ketten(b$zeilen, rep(b$offen$Exit_reserve_class, laeufe), rep(b$offen$Dev_year_since_large, laeufe), rep(seq_len(laeufe), each = m), ix, 6, JW, ST, ET)
   I <- spaete(sp, b$zeilen, b$offen, ix, 6, JW, ST, ET, laeufe); s <- rowSums(I)
   g <- reserverisiko(A, I, sum(sp$anzahl), sqrt(r$var_schaetz) / (r$be + r$be_spaet), outer(sbe, zs), scv, zb, mb$gesamt[["se"]] / be_b, im, 1, n)$gesamt
   B <- r$be + r$be_spaet + sum(sbe) + be_b; z <- g - mean(g) + B
   c(seed = seed, be = B, mittel_roh = mean(g), sd = sd(z), lauf_bekannt = mean(rowSums(A)), lauf_sd_bekannt = sd(rowSums(A)), be_bekannt = r$be, sd_bekannt = sqrt(r$var_zufall),
     lauf_spaet = mean(s), be_spaet = r$be_spaet, setNames(quantile(z, Q), c("q90", "q95", "q99", "q995"))) / c(1, rep(1e6, 13))
}
WV <- lage()$ecd; for (j in 1:5) WV[[paste0("New_annuity_", j)]] <- NULL
if (!interactive() && length(a <- commandArgs(TRUE)) == 3) {
   s0 <- as.integer(a[2]); ziel <- sprintf("teile/weg_%s_%d.csv", a[1], s0); if (file.exists(file.path(ERG, ziel))) quit()
   W <- welt(a[1], vorlage_beispiel(lage())); x <- do.call(rbind, lapply(s0 + seq_len(as.integer(a[3])) - 1, ein, W = W))
   schreibe(data.frame(welt = a[1], signif(x, 7)), ziel)
}
