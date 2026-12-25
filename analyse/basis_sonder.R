# Sonder- und Basisschäden der Vignette, Mack auf ihren Dreiecken und auf dem Dreieck aller Zahlungen
source("analyse/daten.R"); g <- lage(); ROH <- "analyse/ergebnisse"
sc <- data.frame(Claim_id = SONDER, Reserve2BE_percentage = .8, Rollout_type = "linear")
sp <- compute_special_claims(sc, g$ecd, F0, L0, ET, NULL, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl, NULL, indices_xmpl)
pools <- generate_pools(g$ecd, RC, JP, ST, ET, -Inf, Inf, pool_of_annuities_xmpl)
r <- suppressWarnings(sicr(1, g$ll, F0, L0, pools, indices_xmpl, g$h, exposure_xmpl, JP, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl, reinsurance_xmpl, progress = FALSE, summary = FALSE))
lg <- aggregate_large_claims_results(r, g$ll, g$le, g$h, reinsurance_xmpl, indices_xmpl, F0, L0)
sm <- suppressWarnings(compute_small_claims(F0, L0, indices_xmpl, all_claims_paid_xmpl, all_claims_reserved_xmpl, all_annuities_paid_xmpl, all_annuities_reserved_xmpl,
   g$ll, lg, sc, sp, active_annuities = active_annuities_xmpl, mortality = mortality_xmpl, age_shift = age_shift_xmpl, pool_of_annuities = pool_of_annuities_xmpl, reinsurance = reinsurance_xmpl))
kum <- function(x) cal_year2dev_year(inc2cum(x)); H <- 1:35
paid <- kum(sm$small_claims_payments[, H]); inc <- cal_year2dev_year(inc2cum(sm$small_claims_payments[, H]) + sm$small_claims_reserved)
stand <- sum(sm$small_claims_payments[, H]); mp <- mack(paid); mi <- mack(inc); mg <- mack(kum(all_claims_paid_xmpl))
schreibe(data.frame(verfahren = c("Basis, Zahlungen", "Basis, Aufwand", "alle Schäden, Zahlungen"),
   reserve = c(sum(mp$ultimate) - stand, sum(mi$ultimate) - stand, mg$gesamt[["reserve"]]), rbind(mp$gesamt, mi$gesamt, mg$gesamt)[, c("se", "zufall", "schaetz")]), "basis_mack.csv")
d <- cal_year2dev_year(sm$small_claims_payments[, H]); schreibe(data.frame(anfalljahr = F0:L0, d), "basis_dreieck.csv")      # Zahlungen je Jahr, für niveau.R
k <- function(m) { x <- colSums(m[, -H]); x[is.na(x)] <- 0; unname(x)[1:60] }
schreibe(data.frame(jahr = L0 + 1:60, sonder = k(sp$special_claims_payments), sonder_rente = k(sp$special_annuities_payments), basis = k(sm$small_claims_payments),
   basis_rente = k(sm$small_known_annuities_payments) + k(sm$small_future_annuities_payments)), "stroeme.csv")
so <- generate_claims_list(g$ecd[g$ecd$Claim_id %in% SONDER, ], F0, L0); vk <- sonder_vk(g$ecd, so, 5, JP, ST, ET, index_ab(L0), RENTE)
schreibe(data.frame(so[, c("Claim_id", "Origin_year", "Exit_reserve_class", "Dev_year_since_large", "Cl_reserve")], be = .8 * so$Cl_reserve, vk = vk$vk[match(so$Claim_id, vk$Claim_id)]), "sonder.csv")
# Reichen die Klassenwerte für sehr große Reserven? Alle Schäden mit Reserve über 2 Mio. (Indexjahr), Stichtage 2003, 2008, 2013, 2018:
# (Zahlungen der nächsten 5 Jahre + Reserve danach) / Reserve
e <- g$ecd; x <- do.call(rbind, lapply(c(1998, 2003, 2008, 2013, 2018), function(y) { a <- e[e$Calendar_year == y & e$Ind_cl_reserve > 2e6, ]
   if (!nrow(a)) return(NULL); z <- vapply(a$Claim_id, function(i) { q <- e[e$Claim_id == i & e$Calendar_year > y & e$Calendar_year <= y + 5, ]; c(sum(q$Ind_cl_payment_cal), q$Ind_cl_reserve[q$Calendar_year == y + 5]) }, c(0, 0))
   data.frame(stichtag = y, Claim_id = a$Claim_id, reserve = a$Ind_cl_reserve, zahlung5 = z[1, ], reserve5 = z[2, ], quote = colSums(z) / a$Ind_cl_reserve) }))
schreibe(x, "sonder_abwicklung.csv")
print(read.csv("analyse/ergebnisse/basis_mack.csv")); print(read.csv("analyse/ergebnisse/sonder.csv")); print(tapply(x$quote, x$stichtag, function(v) round(c(length(v), mean(v), sd(v)), 2)))
cat("alle", nrow(x), mean(x$quote), sd(x$quote), "\n")
