# Schätz- und Zufallsfehler der Großschäden direkt aus den Objekten der sicr-Vignette. Braucht sicr 1.1.1 für die Rentenreihen.
# So sähe die Funktion im Paket aus; zusammen mit R/schaetzfehler.R übernehmbar, Base-R.
#
# extended_claims_data      aus prepare_data(); large_claims_list aus generate_claims_list(); history: Schaden- plus Rentenzahlungen
#                           aus generate_history_per_claim(); alles andere wie in sicr()
# Rückgabe in Währungseinheiten: be_bekannt, be_spaet, sd_zufall_bekannt, sd_zufall_spaet (Poisson-Anzahl), sd_schaetz,
#                           zahlungen (erwarteter Zahlungsstrom der Großschäden ohne Renten je Jahr), pools (Besetzung), anteil_leer, anteil_duenn
.plus <- function(a, b) { n <- max(length(a), length(b)); c(a, numeric(n - length(a))) + c(b, numeric(n - length(b))) }
large_claims_error <- function(extended_claims_data, large_claims_list, last_orig_year, reserve_classes, years_for_pools, start_of_tail, end_of_tail,
                               indices, history, exposure, pool_of_annuities = NULL, active_annuities = NULL, age_shift = NULL, mortality = NULL) {
   ecd <- as.data.frame(extended_claims_data); ll <- as.data.frame(large_claims_list); L <- last_orig_year
   if (max(indices$Calendar_year) != L + 250) warning("Die Indextabelle endet ", max(indices$Calendar_year), " statt ", L + 250, ": sicr() liest immer die letzten 250 Zeilen und rechnet mit dieser Tabelle um Jahre verschoben. Hier zählt das Kalenderjahr")
   tf <- setNames(indices$Transition_factor, indices$Calendar_year); w <- function(j) unname(tf[as.character(j)])
   ix <- structure(w(L + seq_len(end_of_tail)), wachstum1 = w(L + 1) / w(L))
   wk <- function(a) suppressWarnings(sicr::generate_annuity_probabilities(a, mortality = mortality, age_shift = age_shift))
   rente <- if (!is.null(pool_of_annuities)) rentenwerte(suppressWarnings(sicr::generate_annuity_payments(pool_of_annuities, L, indices, TRUE)), wk(pool_of_annuities))
   a <- active_annuities[active_annuities$Claim_id %in% ll$Claim_id, ]; aktiv <- NULL
   if (!is.null(a) && nrow(a)) { r <- rentenwerte(sicr::generate_annuity_payments(a, L), wk(a))
      s <- function(x) { y <- tapply(x, factor(a$Claim_id, ll$Claim_id), sum); y[is.na(y)] <- 0; c(y) }; aktiv <- list(e = s(r$e), v = s(r$v)) }
   sp <- spaetschaeden(ll, history, setNames(exposure$Exposure, exposure$Origin_year), years_for_pools, tf, L)
   e <- schaetzfehler(ecd, ll, length(reserve_classes), years_for_pools, start_of_tail, end_of_tail, ix, rente, aktiv, sp)
   list(be_bekannt = e$be, be_spaet = e$be_spaet, anzahl_spaet = sum(sp$anzahl), sd_zufall_bekannt = sqrt(e$var_zufall), sd_zufall_spaet = sqrt(e$var_spaet), sd_schaetz = sqrt(e$var_schaetz),
        zahlungen = .plus(e$zahlungen, e$zahlungen_spaet), pools = e$pools, anteil_leer = e$anteil_leer, anteil_duenn = e$anteil_duenn)
}
