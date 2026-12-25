# Ein Block künstlicher Bestände: je Bestand alle Bausteine der Schätzung und die eingetretene Wahrheit (Mio.).
# Aufruf: Rscript analyse/sim_haupt.R <Welt> <erster Seed> <Anzahl>
source("analyse/daten.R"); source("analyse/welten.R")
a <- commandArgs(TRUE); s0 <- as.integer(a[2]); n <- as.integer(a[3]); ziel <- sprintf("teile/sim_%s_%d.csv", a[1], s0)
if (file.exists(file.path(ERG, ziel))) quit()
W <- welt(a[1], vorlage_beispiel(lage())); JW <- -9:0; vol <- setNames(rep(1, 35), -34:0)
T <- 100; L <- function(x) c(x, rep(0, T))[1:T]; null <- function(x) { x[is.na(x)] <- 0; x }
ein <- function(seed) {
   set.seed(seed); b <- bestand(W, RC); im <- if (sd(b$infl) > 0) index_modell(b$infl) else list(phi = 0, sigma = 0, mu = MU, se_mu = 0, letzte = MU)
   im$phi <- min(.99, max(0, im$phi)); inf <- function(x) inflation_sd(L(x), im$phi, im$sigma, im$se_mu); stand <- cumprod(1 + b$infl) / prod(1 + b$infl)
   # Sonderschäden: wahrer Betrag = Faktor * Verlauf; die Einzelschätzung trifft den wahren Erwartungswert bis auf ihren Fehler
   v <- schaetzfehler(WV, b$sonder, 5, JP, ST, ET, structure(cumprod(rep(1 + MU, 110)), wachstum1 = 1 + MU), einzeln = TRUE)$einzel$be
   sbe <- v * b$faktor * b$fehler; swahr <- sum(b$faktor * b$SZ %*% b$echt[as.character(1:50)])
   B <- null(b$B); G <- B + dreieck_gross(b); kum <- function(M) t(apply(M, 1, cumsum)); mb <- mack(kum(B)); mg <- mack(kum(G))
   zb <- { q <- diff(c(0, 1 / rev(cumprod(rev(mb$faktoren))), 1)); o <- outer(mb$ultimate, q); t <- row(o) + col(o) - 36; c(tapply(o[t > 0], t[t > 0], sum)) }
   # alle Bausteine, die am geplanten Index hängen
   mit_plan <- function(plan) {
      tf <- c(stand, cumprod(1 + plan)); names(tf) <- c(-59:0, 1:110); ix <- structure(unname(tf[as.character(1:110)]), wachstum1 = unname(tf["1"]))
      r <- schaetzfehler(b$zeilen, b$offen, 5, JW, ST, ET, ix, NULL, NULL, spaetschaeden(b$offen, b$h, vol, JW, tf, 0))
      so <- schaetzfehler(b$zeilen, b$sonder, 5, JW, ST, ET, ix, einzeln = TRUE); scv <- sonder_vk(b$zeilen, b$sonder, 5, JW, ST, ET, ix)$vk
      zs <- (if (sum(so$zahlungen) > 0) so$zahlungen / sum(so$zahlungen) else r$zahlungen / sum(r$zahlungen)) * sum(sbe)
      mi <- mack_index(B, tail(stand, 35), plan); g <- L(r$zahlungen) + L(r$zahlungen_spaet)
      list(r = r, g = g, zs = L(zs), sd_sonder = sqrt(sum((sbe * scv)^2)), mi = mi, sd_inflation = inf(g + L(zs) + L(mi$zahlungen)))
   }
   plan <- index_plan(im, 110); m <- mit_plan(plan); f <- mit_plan(rep(im$mu, 110)); r <- m$r; mgi <- mack_index(G, tail(stand, 35), plan)
   c(seed = seed, be_bekannt = r$be, be_spaet = r$be_spaet, be_sonder = sum(sbe), be_basis = mb$gesamt[["reserve"]],
     wahr_bekannt = b$wahr[["bekannt"]], wahr_spaet = b$wahr[["spaet"]], wahr_sonder = swahr, wahr_basis = b$wahr[["basis"]],
     sd_bekannt = sqrt(r$var_zufall), sd_spaet = sqrt(r$var_spaet), sd_schaetz = sqrt(r$var_schaetz), sd_schaetz_zeilen = sqrt(r$var_schaetz_zeilen),
     sd_sonder = m$sd_sonder, sd_basis = mb$gesamt[["se"]], sd_inflation = inf(m$g + m$zs + L(zb)), sd_inflation_gross = inf(m$g),
     sd_inflation_basis = inf(zb), sd_mack_gesamt = mg$gesamt[["se"]], be_mack_gesamt = mg$gesamt[["reserve"]],
     # Basisschäden indexbereinigt (das empfohlene Verfahren)
     be_basis_index = m$mi$reserve, sd_basis_index = m$mi$se, sd_inflation_index = m$sd_inflation, sd_inflation_basis_index = inf(m$mi$zahlungen),
     sd_mack_index = mgi$se, be_mack_index = mgi$reserve,
     # dasselbe mit flachem Plan
     flach_be_gross = f$r$be + f$r$be_spaet, flach_be_basis = f$mi$reserve, flach_sd_zufall = sqrt(f$r$var_zufall + f$r$var_spaet), flach_sd_schaetz = sqrt(f$r$var_schaetz),
     flach_sd_sonder = f$sd_sonder, flach_sd_basis = f$mi$se, flach_sd_inflation = f$sd_inflation, letzte = im$letzte * 1e6, mu = im$mu * 1e6, phi = im$phi * 1e6) / c(1, rep(1e6, 35))
}
WV <- lage()$ecd; for (j in 1:5) WV[[paste0("New_annuity_", j)]] <- NULL
x <- do.call(rbind, lapply(s0 + seq_len(n) - 1, ein)); schreibe(data.frame(welt = a[1], signif(x, 7)), ziel)
