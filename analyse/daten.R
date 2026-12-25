# Beispieldaten von sicr 1.1.1 wie in der Vignette, dazu alles, was schaetzfehler() braucht. Aufruf aus dem Hauptordner.
suppressWarnings(suppressMessages(library(sicr)))
for (d in list.files("R", full.names = TRUE)) source(d)
ERG <- "analyse/ergebnisse"
schreibe <- function(x, name) { f <- file.path(ERG, name); write.csv(x, paste0(f, ".tmp"), row.names = FALSE); invisible(file.rename(paste0(f, ".tmp"), f)) }
F0 <- 1989; L0 <- 2023; RC <- c(1, 200001, 400001, 700001, 1400001); JP <- 2014:2023; ST <- 17; ET <- 50; SCHWELLE <- 4e5
SONDER <- c("Claim#3258", "Claim#3200", "Claim#3164", "Claim#2691", "Claim#1474")      # Auswahl der Vignette
TFV <- setNames(indices_xmpl$Transition_factor, indices_xmpl$Calendar_year)

lage <- function(schwelle = SCHWELLE, rc = RC, jp = JP, st = ST, et = ET) {
   ecd <- as.data.frame(prepare_data(claims_data_xmpl, indices_xmpl, schwelle, F0, L0, 3, rc, pool_of_annuities_xmpl))
   le <- ecd[!ecd$Claim_id %in% SONDER, ]
   ll <- generate_claims_list(le, F0, L0)
   h <- generate_history_per_claim(le, "Cl_payment_cal", F0, L0) + generate_history_per_claim(le, "An_payment_cal", F0, L0)
   list(ecd = ecd, le = le, ll = ll, h = h, rc = rc, jp = jp, st = st, et = et)
}
index_ab <- function(stichtag) structure(unname(TFV[as.character(stichtag + 1:250)]), wachstum1 = unname(TFV[as.character(stichtag + 1)] / TFV[as.character(stichtag)]))
.wk <- function(a) suppressWarnings(generate_annuity_probabilities(a, age_shift = age_shift_xmpl, mortality = mortality_xmpl))
RENTE <- rentenwerte(suppressWarnings(generate_annuity_payments(pool_of_annuities_xmpl, L0, indices_xmpl, TRUE)), .wk(pool_of_annuities_xmpl))
aktive <- function(ids) {
   a <- active_annuities_xmpl[active_annuities_xmpl$Claim_id %in% ids, ]
   r <- rentenwerte(generate_annuity_payments(a, L0), .wk(a)); s <- function(x) { y <- tapply(x, factor(a$Claim_id, ids), sum); y[is.na(y)] <- 0; c(y) }
   list(e = s(r$e), v = s(r$v))
}
VOL <- setNames(exposure_xmpl$Exposure, exposure_xmpl$Origin_year)
fehler_lage <- function(g, ...) schaetzfehler(g$ecd, g$ll, length(g$rc), g$jp, g$st, g$et, index_ab(L0), RENTE, aktive(g$ll$Claim_id),
                                              spaetschaeden(g$ll, g$h, VOL, g$jp, TFV, L0), ...)
