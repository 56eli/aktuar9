# duenne Pools in den Welten; Zahlungsmuster der Spaetschaeden: wahr gegen angesetzt
source("analyse/daten.R"); source("analyse/welten.R"); JW <- -9:0; vol <- setNames(rep(1, 35), -34:0); V <- vorlage_beispiel(lage())
for (w in WELTEN) { W <- welt(w, V); r <- t(sapply(52001:52030, function(s) { set.seed(s); b <- bestand(W, RC); tf <- c(cumprod(1 + b$infl)/prod(1 + b$infl), 1.03^(1:110)); names(tf) <- c(-59:0, 1:110)
  ix <- structure(unname(tf[as.character(1:110)]), wachstum1 = 1.03); sp <- spaetschaeden(b$offen, b$h, vol, JW, tf, 0); e <- schaetzfehler(b$zeilen, b$offen, 5, JW, ST, ET, ix, NULL, NULL, sp); p <- e$pools; p <- p[p$jahr > 1 & p$klasse > 0, ]
  p1 <- p$zeilen == 1; c(leer = sum(p$besuche[p$zeilen == 0]), eins = sum(p$besuche[p1]), offen = sum(p$besuche), n1 = sum(p1 & p$besuche > .01), duenn = e$anteil_duenn, be_spaet_anteil = e$be_spaet/(e$be+e$be_spaet)) }))
  m <- colMeans(r); cat(sprintf("%-7s Besuche Klasse>0: %.0f, davon leere Pools %.2f %%, Ein-Zeilen-Pools %.2f %% (%.1f Pools); anteil_duenn %.2f %%; Anteil Spaetschaeden am BE %.0f %%\n", w, m[3], 100*m[1]/m[3], 100*m[2]/m[3], m[4], 100*m[5], 100*m[6])) }
