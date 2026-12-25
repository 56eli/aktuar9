# Rückvergleich: Stichtage 1998 bis 2022, bekannte Großschäden, Zahlungen (ohne Renten) in Preisen des Indexjahrs 2022,
# Schätzung nur aus Daten bis zum Stichtag. Sonderschäden bleiben im Bestand (ihre Auswahl kam erst 2023). Etwa 1 Minute.
source("analyse/daten.R"); eins <- structure(rep(1, 250), wachstum1 = 1)
ganz <- as.data.frame(prepare_data(claims_data_xmpl, indices_xmpl, SCHWELLE, F0, L0, 3, RC, pool_of_annuities_xmpl))
stichtag <- function(y) {
   d <- claims_data_xmpl[claims_data_xmpl$Calendar_year <= y, ]
   e <- as.data.frame(prepare_data(d, indices_xmpl, SCHWELLE, F0, y, 3, RC, pool_of_annuities_xmpl)); o <- generate_claims_list(e, F0, y)
   jp <- max(F0, y - 9):y; r <- NULL
   for (h in c(1, 5)) if (y + h <= L0) {
      s <- schaetzfehler(e, o, 5, jp, ST, ET, eins, horizont = h, einzeln = TRUE); a <- ganz[ganz$Claim_id %in% o$Claim_id & ganz$Calendar_year > y & ganz$Calendar_year <= y + h, ]
      z <- tapply(a$Ind_cl_payment_cal, factor(a$Claim_id, o$Claim_id), sum); z[is.na(z)] <- 0; top <- sort(abs(z - s$einzel$be), decreasing = TRUE)
      r <- rbind(r, data.frame(stichtag = y, horizont = h, schaeden = nrow(o), be = s$be / 1e6, ist = sum(z) / 1e6, sd_zufall = sqrt(s$var_zufall) / 1e6, sd_schaetz = sqrt(s$var_schaetz) / 1e6, groesste_abweichung = top[[1]] / 1e6, anteil_leer = s$anteil_leer))
   }
   r
}
x <- do.call(rbind, lapply(1998:2022, stichtag)); x$fehler <- x$ist - x$be
x$z_zufall <- x$fehler / x$sd_zufall; x$z_beide <- x$fehler / sqrt(x$sd_zufall^2 + x$sd_schaetz^2); schreibe(x, "rueckvergleich.csv")
a <- do.call(rbind, lapply(c(1, 5), function(h) { y <- x[x$horizont == h, ]; data.frame(horizont = h, stichtage = nrow(y), be = sum(y$be), ist = sum(y$ist), rms_zufall = sqrt(mean(y$z_zufall^2)), rms_beide = sqrt(mean(y$z_beide^2)),
   mittel_beide = mean(y$z_beide), ueber_95_zufall = mean(y$z_zufall > qnorm(.95)), ueber_95_beide = mean(y$z_beide > qnorm(.95)), autokorrelation = cor(y$fehler[-1], y$fehler[-nrow(y)])) }))
schreibe(a, "rueckvergleich_kurz.csv"); print(x[, c(1:7, 8, 11:12)], digits = 3); print(a, digits = 3)
