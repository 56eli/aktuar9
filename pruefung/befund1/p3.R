source("analyse/daten.R"); g <- lage(); M <- 1e6; f <- function(...) { r <- tryCatch(withCallingHandlers(large_claims_error(...), warning = function(w) {cat("WARNUNG", conditionMessage(w), "\n"); invokeRestart("muffleWarning")}), error = function(e) paste("FEHLER", conditionMessage(e))); if (is.character(r)) print(r) else print(unlist(r[1:6])/c(M,M,1,M,M,M)) }
R0 <- list(pool_of_annuities_xmpl, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl)
a <- function(ind = indices_xmpl, ex = exposure_xmpl, ll = g$ll, ecd = g$ecd, h = g$h) do.call(f, c(list(ecd, ll, L0, RC, JP, ST, ET, ind, h, ex), R0))
cat("normal\n"); a(); cat("Exposure mit zusaetzlichem Jahr 1988\n"); e0 <- exposure_xmpl; x <- e0[1,]; x$Origin_year <- 1988; a(ex = rbind(x, e0)); cat("Exposure mit 2024\n"); x$Origin_year <- 2024; a(ex = rbind(e0, x))
cat("Exposure ohne 2005\n"); a(ex = e0[e0$Origin_year != 2005, ])
for (j in c(2060, 2072, 2073, 2080, 2100)) { cat("Index bis", j, "\n"); a(ind = indices_xmpl[indices_xmpl$Calendar_year <= j, ]) }
cat("Index bis", max(indices_xmpl$Calendar_year), "ab", min(indices_xmpl$Calendar_year), "\n"); print(names(indices_xmpl))
cat("tibble/data.table Eingabe\n"); a(ll = data.table::as.data.table(g$ll), ecd = data.table::as.data.table(g$ecd))
