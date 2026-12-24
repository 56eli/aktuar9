# Ein Block künstlicher Bestände: je Bestand alle Bausteine der Schätzung und die eingetretene Wahrheit (Mio.).
# Aufruf: Rscript analyse/sim_haupt.R <Welt> <erster Seed> <Anzahl>
source("analyse/daten.R"); source("analyse/welten.R")
a <- commandArgs(TRUE); s0 <- as.integer(a[2]); n <- as.integer(a[3]); ziel <- sprintf("teile/sim_%s_%d.csv", a[1], s0)
if (file.exists(file.path(ERG, ziel))) quit()
W <- welt(a[1], vorlage_beispiel(lage())); JW <- -9:0; vol <- setNames(rep(1, 35), -34:0)
ein <- function(seed) {
   set.seed(seed); b <- bestand(W, RC); im <- if (sd(b$infl) > 0) index_modell(b$infl) else list(phi = 0, sigma = 0, mu = MU, se_mu = 0, letzte = MU)
   im$phi <- min(.99, max(0, im$phi)); plan <- im$mu + im$phi^(1:110) * (im$letzte - im$mu)
   tf <- c(cumprod(1 + b$infl) / prod(1 + b$infl), cumprod(1 + plan)); names(tf) <- c(-59:0, 1:110)
   ix <- structure(unname(tf[as.character(1:110)]), wachstum1 = unname(tf["1"]))
   sp <- spaetschaeden(b$offen, b$h, vol, JW, tf, 0)
   r <- schaetzfehler(b$zeilen, b$offen, 5, JW, ST, ET, ix, NULL, NULL, sp)
   so <- schaetzfehler(b$zeilen, b$sonder, 5, JW, ST, ET, ix, einzeln = TRUE)
   # Sonderschäden: wahrer Betrag = Faktor * Verlauf; die Einzelschätzung trifft den wahren Erwartungswert bis auf ihren Fehler
   v <- schaetzfehler(WV, b$sonder, 5, JP, ST, ET, structure(cumprod(rep(1 + MU, 110)), wachstum1 = 1 + MU), einzeln = TRUE)$einzel$be
   sbe <- v * b$faktor * b$fehler; swahr <- sum(b$faktor * b$SZ %*% b$echt[as.character(1:50)])
   scv <- sonder_vk(b$zeilen, b$sonder, 5, JW, ST, ET, ix)$vk
   mb <- mack(t(apply(b$B, 1, function(x) cumsum(ifelse(is.na(x), 0, x))))); G <- ifelse(is.na(b$B), 0, b$B) + dreieck_gross(b); mg <- mack(t(apply(G, 1, cumsum)))
   strom <- function(m) { D <- mb$ultimate; k <- c(1 / rev(cumprod(rev(mb$faktoren))), 1); q <- diff(c(0, k)); o <- outer(1:35, 1:35, function(i, j) D[i] * q[j]); t <- row(o) + col(o) - 36; c(tapply(o[t > 0], t[t > 0], sum)) }
   zb <- strom(); zs <- (if (sum(so$zahlungen) > 0) so$zahlungen / sum(so$zahlungen) else r$zahlungen / sum(r$zahlungen)) * sum(sbe); zg <- r$zahlungen; zsp <- zg / sum(zg) * r$be_spaet
   T <- 60; L <- function(x) c(x, rep(0, T))[1:T]; inf <- function(x) inflation_sd(L(x), im$phi, im$sigma, im$se_mu)
   alle <- L(zg) + L(zsp) + L(zs) + L(zb)
   c(seed = seed, be_bekannt = r$be, be_spaet = r$be_spaet, be_sonder = sum(sbe), be_basis = mb$gesamt[["reserve"]],
     wahr_bekannt = b$wahr[["bekannt"]], wahr_spaet = b$wahr[["spaet"]], wahr_sonder = swahr, wahr_basis = b$wahr[["basis"]],
     sd_bekannt = sqrt(r$var_zufall), sd_spaet = sqrt(r$var_spaet), sd_schaetz = sqrt(r$var_schaetz), sd_schaetz_zeilen = sqrt(r$var_schaetz_zeilen),
     sd_sonder = sqrt(sum((sbe * scv)^2)), sd_basis = mb$gesamt[["se"]], sd_inflation = inf(alle), sd_inflation_gross = inf(L(zg) + L(zsp)),
     sd_inflation_basis = inf(zb), sd_mack_gesamt = mg$gesamt[["se"]], be_mack_gesamt = mg$gesamt[["reserve"]]) / c(1, rep(1e6, 19))
}
WV <- lage()$ecd; for (j in 1:5) WV[[paste0("New_annuity_", j)]] <- NULL
x <- do.call(rbind, lapply(s0 + seq_len(n) - 1, ein)); schreibe(data.frame(welt = a[1], signif(x, 7)), ziel)
