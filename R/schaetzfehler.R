# Zufalls- und Schätzfehler der Großschadenreserve aus sicr, ohne Simulation. Base-R.
#
# sicr zieht für jeden offenen Schaden Jahr für Jahr eine Zeile aus dem Pool (Entwicklungsjahr, Reserveklasse). Das ist
# eine Markov-Kette, deren Übergänge und Zahlungen die Zeilen der Pools sind. Erwartungswert und Varianz folgen daraus
# rückwärts, die erwartete Zahl der Besuche je Pool vorwärts. Aus beidem ergibt sich, wie stark der Best Estimate an
# jeder einzelnen Poolzeile hängt, und daraus der Schätzfehler (Paper, Satz 2 und 3).

.tail_f <- function(d, st, et) pmin(1, 1 - pmin(1, (d - st) / (et - st + 1)))

# schaeden   Zeilen aus sicr::prepare_data(): Claim_id, Calendar_year, Dev_year_since_large, Entry_reserve_class,
#            Exit_reserve_class, Ind_cl_payment_cal, New_annuity_1..5 (die Poolzeilen, nicht vorher gefiltert)
# offen      Schadenliste aus sicr::generate_claims_list(): Claim_id, Exit_reserve_class, Dev_year_since_large,
#            Origin_year, Dev_year_of_growing_large, Large_since
# index      Indexstand je künftigem Kalenderjahr, bezogen auf das Indexjahr (Transition_factor ab dem Folgejahr)
# rente      je Rente des Rentenpools: Erwartungswert e und Varianz v aller Zahlungen bei Beginn im Stichtagsjahr
#            (siehe rentenwerte()); ohne Renten NULL
# aktiv      laufende Renten je Schaden in `offen`: Erwartungswert e und Varianz v; ohne Renten NULL
# spaet      Spätschäden: Liste aus spaetschaeden(); NULL lässt sie weg
# horizont   nur Zahlungen der nächsten `horizont` Jahre
# Ergebnis: Liste, Beträge in der Währung der Daten; var_* sind Varianzen
schaetzfehler <- function(schaeden, offen, klassen, jahre_pool, start_of_tail, end_of_tail, index,
                          rente = NULL, aktiv = NULL, spaet = NULL, horizont = Inf, einzeln = FALSE) {
   K <- klassen + 1; st <- start_of_tail; et <- end_of_tail
   if (!is.null(spaet) && is.finite(horizont)) stop("horizont gilt nur ohne Spätschäden")
   T <- min(horizont, et - 1); D <- et + 1
   G <- index[seq_len(T)]; if (anyNA(G)) stop("index ist kürzer als die Abwicklung")
   J <- G / (index[1] / attr(index, "wachstum1"))                  # Index bezogen auf das Stichtagsjahr (für Renten)
   tf <- .tail_f(seq_len(D), st, et); tf[D] <- 0
   p <- schaeden[schaeden$Calendar_year %in% jahre_pool & schaeden$Dev_year_since_large >= 2 & schaeden$Dev_year_since_large <= et, ]
   if (nrow(p) == 0) stop("keine Poolzeilen")
   dz <- pmin(p$Dev_year_since_large, st); k <- p$Entry_reserve_class + 1; k2 <- p$Exit_reserve_class + 1
   if (max(k, k2) > K) stop("Reserveklasse größer als klassen")
   z <- p$Ind_cl_payment_cal / .tail_f(p$Dev_year_since_large, st, et)
   A <- VA <- numeric(nrow(p))
   if (!is.null(rente)) for (j in 1:5) { a <- p[[paste0("New_annuity_", j)]]; i <- a > 0; A[i] <- A[i] + rente$e[a[i]]; VA[i] <- VA[i] + rente$v[a[i]] }

   # Kennzahlen je Pool (Zeile = Entwicklungsjahr bis st, Spalte = Klasse); leerer Pool: Zahlung 0, gleiche Klasse
   S <- function(w) { m <- matrix(0, st, K); s <- rowsum(w, (k - 1) * st + dz); m[as.integer(rownames(s))] <- s; m }
   S3 <- function(w) { m <- array(0, c(st, K, K)); s <- rowsum(w, ((k2 - 1) * K + k - 1) * st + dz); m[as.integer(rownames(s))] <- s; m }
   n <- S(rep(1, nrow(p))); leer <- n == 0; n1 <- pmax(n, 1)
   Ez <- S(z) / n1; EA <- S(A) / n1; EVA <- S(VA) / n1; Ezz <- S(z^2) / n1; EzA <- S(z * A) / n1; EAA <- S(A^2) / n1
   P <- S3(rep(1, nrow(p))) / c(n1); Pz <- S3(z) / c(n1); PA <- S3(A) / c(n1)
   for (kk in 1:K) P[, kk, kk][leer[, kk]] <- 1
   zd <- pmin(seq_len(D), st)                                      # Entwicklungsjahr -> Poolzeile
   mal <- function(M, v) { r <- matrix(0, D, K); for (j in 1:K) r <- r + M[zd, , j] * v[, j]; r }

   # rückwärts: v[d, k, t] = erwartete Zahlung aus den Jahren t, t+1, ..., wenn im Jahr t aus dem Pool (d, k) gezogen wird;
   # u = Varianz davon
   v <- u <- array(0, c(D + 1, K, T + 1))
   for (t in T:1) {
      nv <- rbind(v[-1, , t + 1], 0)[1:D, , drop = FALSE]; nu <- rbind(u[-1, , t + 1], 0)[1:D, , drop = FALSE]
      a <- G[t] * tf; b <- J[t] * tf; lebt <- tf > 0
      vt <- (a * Ez[zd, ] + b * EA[zd, ] + mal(P, nv)) * lebt
      m2 <- a^2 * Ezz[zd, ] + 2 * a * b * EzA[zd, ] + b^2 * EAA[zd, ] + 2 * a * mal(Pz, nv) + 2 * b * mal(PA, nv) + mal(P, nv^2)
      ut <- (pmax(0, m2 - vt^2) + b^2 * EVA[zd, ] + mal(P, nu)) * lebt
      v[1:D, , t] <- vt; u[1:D, , t] <- ut
   }

   # Start: Schaden im Jahr a, Klasse k zieht zuerst aus dem Pool (a + 1, k)
   d0 <- pmin(offen$Dev_year_since_large + 1, D); k0 <- offen$Exit_reserve_class + 1
   # Spätschäden: Faktor f je Vorlage und Verschiebung s. Was die Vorlage im Jahr t erwarten lässt (Rente: im Jahr des Beginns),
   # wächst von Index t auf Index t + s (bei Renten eine Näherung, bei konstantem Index genau); f ist das Mittel dieser Faktoren, gewichtet mit der erwarteten Zahlung
   w <- numeric(nrow(offen)); mit_spaet <- !is.null(spaet) && nrow(spaet$zeilen) > 0
   if (mit_spaet) {
      zs <- spaet$zeilen; iz <- match(zs$Claim_id, offen$Claim_id); I <- spaet$index(1:(T + max(zs$s))); I <- I / I[1]
      real <- (Ez[zd, ] + J[1] / G[1] * EA[zd, ]) * tf; C <- matrix(0, nrow(offen), T)
      for (t in 1:T) { C[, t] <- real[cbind(d0, k0)]; real <- mal(P, rbind(real[-1, , drop = FALSE], 0)) * (tf > 0) }
      if (!is.null(aktiv)) C[, 1] <- C[, 1] + aktiv$e / G[1]
      nenner <- c(C %*% G); zs$f <- vapply(seq_len(nrow(zs)), function(r) { s <- zs$s[r]; c0 <- C[iz[r], ] * G
         if (nenner[iz[r]] > 0) sum(c0 * I[s + 1:T] / I[1:T]) / nenner[iz[r]] else I[s + 1] }, 0)
      fm <- rowsum(cbind(zs$anzahl * zs$f, zs$anzahl), factor(zs$Claim_id, spaet$Claim_id))
      w <- (spaet$anzahl_je_vorlage * fm[, 1] / fm[, 2])[match(offen$Claim_id, spaet$Claim_id)]; w[is.na(w)] <- 0
   }
   be <- v[cbind(d0, k0, 1)]; va <- u[cbind(d0, k0, 1)]
   if (!is.null(aktiv)) { be <- be + aktiv$e; va <- va + aktiv$v }

   # vorwärts: erwartete Zahl der Züge aus (d, k) im Jahr t, bekannte Schäden plus gewichtete Vorlagen der Spätschäden
   vor <- function(g) {
      o <- array(0, c(D + 1, K, T)); s <- rowsum(g, (k0 - 1) * D + d0); m <- matrix(0, D, K); m[as.integer(rownames(s))] <- s
      m <- m * (tf > 0); o[1:D, , 1] <- m
      if (T > 1) for (t in 2:T) {
         neu <- matrix(0, D, K); for (j in 1:K) neu[-1, j] <- rowSums(m * P[zd, , j])[-D]
         m <- neu * (tf > 0); o[1:D, , t] <- m
      }
      o
   }
   oB <- vor(rep(1, nrow(offen))); o <- if (any(w != 0)) oB + vor(w) else oB
   # erwartete Schadenzahlungen je Kalenderjahr (ohne Renten): bekannte Schäden
   strom <- function(o) vapply(1:T, function(t) sum(o[1:D, , t] * Ez[zd, ] * tf) * G[t], 0)
   cf <- strom(oB)
   # Spätschäden: Vergangenheit der Vorlage und ihre künftigen Zahlungen, beides um s Jahre verschoben
   cs <- numeric(0)
   if (mit_spaet) {
      cs <- numeric(max(T + max(zs$s), ncol(spaet$verlauf)))
      cs[seq_len(ncol(spaet$verlauf))] <- colSums(zs$anzahl * spaet$verlauf)
      for (s in unique(zs$s)) { j <- zs$s == s; g <- numeric(nrow(offen)); a <- rowsum(zs$anzahl[j], iz[j]); g[as.integer(rownames(a))] <- a
         cs[s + 1:T] <- cs[s + 1:T] + strom(vor(g)) * I[s + 1:T] / I[1:T] }
   }

   # Einfluss jeder Poolzeile auf den gesamten Best Estimate
   Cz <- CA <- CC <- matrix(0, st, K); Cv <- array(0, c(st, K, K))
   for (t in 1:T) {
      ot <- o[1:D, , t]; nv <- v[2:(D + 1), , t + 1]
      Cz <- Cz + rowsum(ot * tf * G[t], zd); CA <- CA + rowsum(ot * tf * J[t], zd); CC <- CC + rowsum(ot * v[1:D, , t], zd)
      for (j in 1:K) Cv[, , j] <- Cv[, , j] + rowsum(ot * nv[, j], zd)
   }
   q <- cbind(dz, k); m <- n[q]
   psi <- (z * Cz[q] + A * CA[q] + Cv[cbind(dz, k, k2)] - CC[q]) / m * sqrt(m / pmax(1, m - 1))
   var_zeilen <- sum(psi^2)
   id <- c(p$Claim_id, offen$Claim_id); W <- rep(0, nrow(offen))
   if (!is.null(spaet)) W <- spaet$anzahl_je_vorlage[match(offen$Claim_id, spaet$Claim_id)] *
      (spaet$bisher[match(offen$Claim_id, spaet$Claim_id)]) + w * be
   W[is.na(W)] <- 0
   var_schaeden <- sum(rowsum(c(psi, W), id)^2)

   besuche <- apply(o, 1:2, sum)[1:D, ]; besuche <- rowsum(besuche, zd)
   r <- list(be = sum(be), be_spaet = sum(W), zahlungen = cf, zahlungen_spaet = cs,
             var_zufall = sum(va),                                 # bekannte Schäden, Todesjahr der Renten eingeschlossen
             var_spaet = if (mit_spaet) spaet_varianz(zs, be[iz], va[iz]) else 0,
             var_schaetz = var_schaeden, var_schaetz_zeilen = var_zeilen,
             pools = data.frame(jahr = rep(1:st, K), klasse = rep(0:(K - 1), each = st), zeilen = c(n), besuche = c(besuche)))
   r$anteil_leer <- sum(besuche[-1, ][leer[-1, ]]) / sum(besuche)
   r$anteil_duenn <- sum(besuche[-1, ][n[-1, ] < 5]) / sum(besuche)
   if (einzeln) { r$einzel <- data.frame(Claim_id = offen$Claim_id, be = be, var = va); r$einfluss <- tapply(c(psi, W), id, sum) }
   r
}

# Erwartungswert und Varianz einer Rente aus Zahlungsreihe und Sterbewahrscheinlichkeiten, wie roll_out_annuity() sie zieht:
# gezahlt wird bis zum Jahr vor dem ersten Jahr s mit u <= probs[s].
rentenwerte <- function(zahlungen, probs) {
   S <- 1 - probs; e <- rowSums(zahlungen * S)
   C <- t(apply(zahlungen, 1, cumsum)); vorher <- cbind(0, C[, -ncol(C), drop = FALSE])
   list(e = e, v = pmax(0, rowSums((C^2 - vorher^2) * S) - e^2))
}

# Spätschäden wie in sicr: Anzahl je Anfalljahr und Jahr des Großwerdens aus der additiven Methode, Betrag von einem
# historischen Schaden ("Vorlage"), um s Jahre verschoben und umindiziert.
# zahlungen: Matrix Schaden x Kalenderjahr (history aus sicr, Zeilennamen = Claim_id); tf: benannter Transition_factor
# volumen: Exposure je Anfalljahr, benannt; nötig für jedes Jahr der history, andere Jahre zählen wie in sicr nicht mit
# Ergebnis: zeilen (Vorlage, Anzahl, Verschiebung s, b = Summe der bisherigen Zahlungen), index (Indexstand je künftigem Jahr), dazu
# verlauf: die bisherigen Zahlungen der Vorlage als Zahlungen des Spätschadens, je künftigem Jahr
spaetschaeden <- function(offen, zahlungen, volumen, jahre_pool, tf, stichtag, runden = TRUE) {
   cal <- as.integer(colnames(zahlungen)); aj <- min(cal):stichtag; volumen <- volumen[as.character(aj)]
   if (anyNA(volumen)) stop("exposure fehlt für Anfalljahr ", paste(aj[is.na(volumen)], collapse = ", "))
   mj <- length(aj) - 1
   L <- offen[offen$Large_since %in% jahre_pool & offen$Dev_year_of_growing_large >= 2, ]
   zeilen <- verlauf <- list(); fak <- function(j) { x <- tf[as.character(j)]; if (anyNA(x)) stop("Index fehlt für ", paste(range(j[is.na(x)]), collapse = " bis "), " (Spätschäden)"); unname(x) }
   N <- matrix(0, length(aj), mj, dimnames = list(aj, 1:mj))
   for (j in 2:mj) { e <- sum(volumen[(aj + j - 1) %in% jahre_pool]); if (e > 0) N[, j] <- volumen * sum(L$Dev_year_of_growing_large == j) / e }
   N[outer(aj, 1:mj, function(i, j) i + j - 1) <= stichtag] <- 0
   jmax <- max(which(colSums(N) > 0), 2)
   if (runden) for (i in seq_along(aj)) { rest <- 0; for (j in 2:jmax) if (N[i, j] != 0) { x <- N[i, j] + rest; N[i, j] <- round(x); rest <- x - N[i, j] } }
   for (r in seq_len(nrow(L))) {
      j <- L$Dev_year_of_growing_large[r]; m <- sum(L$Dev_year_of_growing_large == j); ii <- which(N[, j] > 0); if (!length(ii)) next
      s <- aj[ii] - L$Origin_year[r]; y <- cal[cal >= L$Large_since[r]]; h <- zahlungen[L$Claim_id[r], as.character(y)]
      v <- matrix(0, length(s), mj); for (i in seq_along(s)) v[i, y + s[i] - stichtag] <- h * fak(y + s[i]) / fak(y)
      zeilen[[length(zeilen) + 1]] <- data.frame(Claim_id = L$Claim_id[r], anzahl = N[ii, j] / m, s = s, b = rowSums(v)); verlauf[[length(zeilen)]] <- v
   }
   if (!length(zeilen)) return(list(Claim_id = character(0), anzahl_je_vorlage = numeric(0), bisher = numeric(0), anzahl = N,
      zeilen = data.frame(Claim_id = character(0), anzahl = numeric(0), s = integer(0), b = numeric(0)), verlauf = matrix(0, 0, mj)))
   z <- do.call(rbind, zeilen); row.names(z) <- NULL; id <- unique(z$Claim_id); g <- factor(z$Claim_id, id)
   anz <- tapply(z$anzahl, g, sum); index <- function(t) fak(stichtag + t)
   list(Claim_id = id, anzahl_je_vorlage = c(anz), index = index,
        bisher = c(tapply(z$anzahl * z$b, g, sum) / anz), zeilen = z, verlauf = do.call(rbind, verlauf), anzahl = N)
}

# Varianz der Spätschäden mit Poisson-verteilter Anzahl: Summe Anzahl * E[Betrag^2]. Bei schwankendem Planindex eine Näherung:
# ein Faktor f je Vorlage und Verschiebung statt eines je Zahlungsjahr
spaet_varianz <- function(zeilen, be, va) with(zeilen, sum(anzahl * ((b + f * be)^2 + f^2 * va)))

# Variationskoeffizient der künftigen Zahlungen eines Sonderschadens: der eines Schadens gleicher Klasse und gleichen
# Alters in der Kette. Ist dort nichts zu erwarten (leere oder zahlungslose Pools), gilt der Median der Klasse über die
# Alter 1 bis start_of_tail, sonst 1; Spalte `ersatz` sagt, wo das geschah.
sonder_vk <- function(schaeden, sonder, klassen, jahre_pool, start_of_tail, end_of_tail, index, ...) {
   kl <- unique(sonder$Exit_reserve_class)
   alle <- rbind(data.frame(k = sonder$Exit_reserve_class, d = sonder$Dev_year_since_large), expand.grid(k = kl, d = seq_len(start_of_tail)))
   e <- schaetzfehler(schaeden, data.frame(Claim_id = paste0(".s", seq_len(nrow(alle))), Exit_reserve_class = alle$k, Dev_year_since_large = alle$d),
                      klassen, jahre_pool, start_of_tail, end_of_tail, index, ..., einzeln = TRUE)$einzel
   vk <- ifelse(e$be > 0, sqrt(e$var) / e$be, NA); vk[!is.na(vk) & vk == 0] <- NA
   n <- nrow(sonder); med <- tapply(vk[-(1:n)], alle$k[-(1:n)], median, na.rm = TRUE)[as.character(sonder$Exit_reserve_class)]; med[is.na(med)] <- 1
   data.frame(Claim_id = sonder$Claim_id, vk = ifelse(is.na(vk[1:n]), c(med), vk[1:n]), ersatz = is.na(vk[1:n]))
}
