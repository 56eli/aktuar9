# Beispiel, Teil 2 (nach beispiel.R, Sekunden): Best Estimate und Risiko, wenn der Index nach dem angepassten Modell geplant ist und die Basisschäden
# indexbereinigt gerechnet sind; Mack mit Inflation als einfacher Gegner; Rückvergleich von Inflation und Basisschäden an früheren Stichtagen
source("analyse/daten.R"); g <- lage(); lies <- function(n) read.csv(file.path(ERG, paste0(n, ".csv"))); M <- 1e6; Q <- c(.9, .95, .99, .995); L <- function(z) c(z, rep(0, 100))[1:100]
be0 <- with(lies("best_estimate"), setNames(be, baustein)); b <- lies("bausteine"); sd0 <- setNames(b$sd, b$baustein)[1:6]; s <- as.data.frame(lapply(lies("stroeme"), L)) / M; so <- lies("sonder"); bm <- lies("basis_mack")
x <- with(indices_xmpl[indices_xmpl$Calendar_year <= L0, ], setNames(Index_gross, Calendar_year)); im <- index_modell(x); inf <- function(z) inflation_sd(z, im$phi, im$sigma, im$se_mu)
D <- as.matrix(lies("basis_dreieck")[-1]); A <- as.matrix(cal_year2dev_year(all_claims_paid_xmpl)); stand <- TFV[as.character(F0:L0)]
rechne <- function(plan, index_bereinigt) {
   ind <- indices_xmpl; j <- ind$Calendar_year > L0; ind$Index_gross[j] <- plan[seq_len(sum(j))]; ind$Transition_factor[j] <- TFV[[as.character(L0)]] * cumprod(1 + ind$Index_gross[j]); tf <- setNames(ind$Transition_factor, ind$Calendar_year)
   rente <- rentenwerte(suppressWarnings(generate_annuity_payments(pool_of_annuities_xmpl, L0, ind, TRUE)), .wk(pool_of_annuities_xmpl)); ix <- structure(unname(tf[as.character(L0 + 1:250)]), wachstum1 = 1 + plan[1])
   e <- schaetzfehler(g$ecd, g$ll, 5, JP, ST, ET, ix, rente, aktive(g$ll$Claim_id), spaetschaeden(g$ll, g$h, VOL, JP, tf, L0))
   v <- (tf / TFV[names(tf)])[as.character(L0 + 1:100)]                          # neuer Plan / Plan der Vignette
   zs <- s$sonder * v; m <- mack_index(D, stand, plan)
   zahl <- c(if (index_bereinigt) m$reserve else bm$reserve[1], bm$reserve[2]) / M; se <- c(if (index_bereinigt) m$se else bm$se[1], bm$se[2]) / M   # Zahlungen, Aufwand (unverändert)
   zb <- if (index_bereinigt) L(m$zahlungen) / sum(m$zahlungen) * mean(zahl) else s$basis * mean(zahl) / sum(s$basis)
   strom <- (L(e$zahlungen) + L(e$zahlungen_spaet)) / M + zs + zb
   be <- c(gross = (e$be + e$be_spaet) / M, sonder = sum(zs + s$sonder_rente), basis = sum(zb + s$basis_rente))
   sd <- c(zufall = sqrt(e$var_zufall + e$var_spaet) / M, sonder = sd0[["sonder"]] * sum(zs) / sum(s$sonder), basis = mean(se), schaetz = sqrt(e$var_schaetz) / M, inflation = inf(strom))
   list(be = be, sd = sd, r = reserverisiko_formel(sum(be), sd, Q), basis_zahlungen = zahl[1], strom = strom)
}
flach <- rep(.03, 250); modell <- index_plan(im, 250); f <- list(vignette = rechne(flach, FALSE), basis = rechne(flach, TRUE), modell = rechne(modell, TRUE)); B0 <- sum(be0)
stopifnot(abs(f$vignette$r$sd / b$sd[7] - 1) < 1e-6, abs(sum(f$vignette$be) / B0 - 1) < 1e-6)      # dieselbe Rechnung wie beispiel.R
zeile <- function(n, B, r) data.frame(rechnung = n, be = B, sd = r$sd, t(setNames(r$quantile$risiko, paste0("risiko_", c("90", "95", "99", "995")))), t(setNames(r$quantile$quantil - B0, paste0("ueber_vignette_", c("90", "95", "99", "995")))))
mv <- bm$se[3] / bm$reserve[3]; mi <- mack_index(A, stand, modell); Bm <- sum(f$modell$be); si <- f$modell$sd[["inflation"]]
n <- rbind(zeile("Plan 3 %, Basis nominal (Vignette)", B0, f$vignette$r), zeile("Plan 3 %, Basis indexbereinigt", sum(f$basis$be), f$basis$r), zeile("Plan nach Modell, Basis indexbereinigt", Bm, f$modell$r),
   zeile("Mack allein, Plan 3 %", B0, reserverisiko_formel(B0, mv * B0, Q)), zeile("Mack mit Inflation, Plan 3 %", B0, reserverisiko_formel(B0, c(mv * B0, sd0[["inflation"]]), Q)),
   zeile("Mack indexbereinigt mit Inflation, Plan nach Modell", Bm, reserverisiko_formel(Bm, c(mi$se / mi$reserve * Bm, si), Q)))
schreibe(n, "niveau.csv"); print(n, digits = 4)
t <- do.call(rbind, lapply(names(f), function(n) data.frame(rechnung = n, teil = c(paste("be", names(f[[n]]$be)), paste("sd", names(f[[n]]$sd)), "Basis, Zahlungsverfahren"), wert = c(f[[n]]$be, f[[n]]$sd, f[[n]]$basis_zahlungen)))); row.names(t) <- NULL
# Quantil der Vignette, wenn das Modell stimmt; Plan folgt dem mittleren Pfad der Raten, der Erwartungswert des Index liegt etwas höher
q <- f$vignette$r$quantile$quantil; w <- log(1 + (f$modell$r$sd / Bm)^2); st <- f$modell$strom
t <- rbind(t, data.frame(rechnung = "Modell stimmt", teil = paste("Überschreitung Vignettenquantil", Q), wert = 100 * (1 - pnorm((log(q / Bm) + w / 2) / sqrt(w)))),
   data.frame(rechnung = "Modell stimmt", teil = "Erwartungswert über Plan, Mio.", wert = sum(st * (exp(index_varianz(100, im$phi, im$sigma, se_mu = im$se_mu) / 2) - 1))),
   data.frame(rechnung = "Index", teil = "Mittel 1989 bis 2023", wert = 100 * mean(x[as.character(F0:L0)]))); t <- rbind(t, data.frame(rechnung = "modell", teil = "Zufall allein, Risiko 95 %", wert = reserverisiko_formel(f$modell$be[["gross"]], f$modell$sd[["zufall"]], .95)$quantile$risiko)); schreibe(t, "niveau_teile.csv"); print(t, digits = 4)
# Derselbe Weg, das Indexmodell aber ab einem anderen Jahr angepasst: ändert Plan und Streuung
im0 <- im; zr <- do.call(rbind, lapply(c(1960, 1970, 1980, 1985, 1989, 1995), function(von) { im <<- index_modell(x[names(x) >= von]); r <- rechne(index_plan(im, 250), TRUE); B <- sum(r$be); data.frame(ab = von, mittel = 100 * im$mu, phi = im$phi, be = B,
   risiko_95 = r$r$quantile$risiko[2], quantil_95 = r$r$quantile$quantil[2], quantil_995 = r$r$quantile$quantil[4], anteil_inflation = 100 * (r$sd[["inflation"]] / r$r$sd)^2) })); im <- im0
stopifnot(abs(zr$be[1] / Bm - 1) < 1e-9); schreibe(zr, "niveau_zeitraum.csv"); print(zr, digits = 4)
fe <- do.call(rbind, lapply(1995:2018, function(y) do.call(rbind, lapply(c(5, 10), function(H) if (y + H <= L0) do.call(rbind, lapply(c("ab 1960", "35 Jahre"), function(f) { m <- index_modell(x[as.character((if (f == "ab 1960") 1960 else y - 34):y)])
   data.frame(fenster = f, horizont = H, fehler = 100 * (mean(cumprod(1 + x[as.character(y + 1:H)])) / mean(cumprod(1 + index_plan(m, H))) - 1)) }))))))
fe <- aggregate(fehler ~ fenster + horizont, fe, function(v) c(n = length(v), mittel = mean(v), rms = sqrt(mean(v^2)))); fe <- cbind(fe[1:2], fe$fehler); schreibe(fe, "rueckvergleich_fenster.csv"); print(fe, digits = 3)
# Rückvergleich Inflation: Modell nur aus Werten bis zum Stichtag, gleichmäßiger Zahlungsstrom über H Jahre
a <- do.call(rbind, lapply(1980:2018, function(y) { m <- index_modell(x[as.character(1960:y)]); do.call(rbind, lapply(c(5, 10), function(H) if (y + H <= L0) {
   c0 <- rep(1 / H, H); ist <- sum(c0 * cumprod(1 + x[as.character(y + 1:H)])); p <- cumprod(1 + index_plan(m, H)); fl <- sum(c0 * (1 + m$mu)^(1:H)); s <- inflation_sd(c0 * p, m$phi, m$sigma, m$se_mu) / sum(c0 * p)
   data.frame(stichtag = y, horizont = H, sd = 100 * s, z_modell = (ist / sum(c0 * p) - 1) / s, z_flach = (ist / fl - 1) / s) })) }))
# Rückvergleich Basisschäden: Zahlungsverfahren real, 5 Jahre voraus. sd_mack: Mack allein auf Zahlungen; sd_mittel: Variationskoeffizient des Papers (Mittel mit dem Aufwand)
bt <- do.call(rbind, lapply(2005:(L0 - 5), function(y) { k <- y - F0 + 1; R <- D[1:k, ]; t <- row(R) + col(R) - 1; R <- R / (stand / stand[35])[pmin(t, 35)]; ist <- sum(R[t > k & t <= k + 5 & col(R) <= k]); m <- mack_index(R[, 1:k], rep(1, k), rep(0, k)); z <- sum(m$zahlungen[1:5])
   data.frame(stichtag = y, be = z / M, ist = ist / M, fehler = ist / z - 1, vk_mack = m$se / m$reserve) }))
rms <- function(v) sqrt(mean(v^2)); schreibe(a, "rueckvergleich_inflation.csv"); schreibe(bt, "rueckvergleich_basis.csv"); vk <- f$vignette$sd[["basis"]] / sum(s$basis)
k <- rbind(do.call(rbind, lapply(c(5, 10), function(H) { i <- a$horizont == H; data.frame(was = paste("Inflation", H, "Jahre"), n = sum(i), mittel_modell = mean(a$z_modell[i]), rms_modell = rms(a$z_modell[i]), rms_flach = rms(a$z_flach[i])) })),
   data.frame(was = "Basisschäden 5 Jahre, relativer Fehler in %", n = nrow(bt), mittel_modell = 100 * mean(bt$fehler), rms_modell = 100 * rms(bt$fehler), rms_flach = NA), data.frame(was = "Basisschäden, Mack auf Zahlungen, VK in %", n = nrow(bt), mittel_modell = NA, rms_modell = 100 * mean(bt$vk_mack), rms_flach = NA),
   data.frame(was = "Basisschäden, VK im Beispiel in %", n = NA, mittel_modell = NA, rms_modell = 100 * vk, rms_flach = NA)); schreibe(k, "rueckvergleich_teile.csv"); print(k, digits = 3)
