# 2000 Läufe von unverändertem sicr_series() auf den Beispieldaten, mit Spätschäden und Renten.
# Aufruf: Rscript analyse/serie.R <teil>   (Teil 1 bis 40 mit je 50 Läufen, etwa 35 s je Teil)
source("analyse/daten.R"); g <- lage()
dir.create(file.path(ERG, "teile"), FALSE)
pools <- generate_pools(g$ecd, RC, JP, ST, ET, -Inf, Inf, pool_of_annuities_xmpl)
for (teil in as.integer(commandArgs(TRUE))) {
   ziel <- sprintf("teile/serie_%02d.csv", teil); if (file.exists(file.path(ERG, ziel))) next
   a <- suppressWarnings(sicr_series(50, c("Gross_sum"), FALSE, g$ll, F0, L0, pools, indices_xmpl, g$h, exposure_xmpl, JP, active_annuities_xmpl,
                                     age_shift_xmpl, mortality_xmpl, NULL, seed = 700000 + 50 * teil, progress = FALSE))
   sp <- grepl("^IBNR", dimnames(a)[[1]])
   j <- function(x) { x <- apply(x, 2:3, sum); x <- rbind(x, matrix(0, 130, 50))[1:130, ]; t(round(x)) }
   schreibe(data.frame(lauf = 50 * (teil - 1) + 1:50, art = rep(c("bekannt", "spaet"), each = 50), rbind(j(a[!sp, , ]), j(a[sp, , ]))), ziel)
}
