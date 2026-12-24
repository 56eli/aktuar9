source("analyse/daten.R"); g <- lage(); M <- 1e6; lies <- function(n) read.csv(file.path(ERG, n)); e <- fehler_lage(g, einzeln = TRUE)
## 1 Schaetzfehler/Zufall je Pool, varianzgewichtet: Anteile der Besuche nach Klasse, nur bezahlende Pools
p <- e$pools; p <- p[p$zeilen > 0, ]
cat("1 Besuche/Zeilen je Pool:\n"); q <- p[p$klasse > 0, ]; print(aggregate(cbind(zeilen, besuche) ~ klasse, p, sum)); 
cat(" Pools mit Besuche>Zeilen:", sum(p$besuche > p$zeilen), "von", nrow(p), "\n")
## 2 neue Renten
ohne <- schaetzfehler(g$ecd, g$ll, 5, JP, ST, ET, index_ab(L0), lapply(RENTE, `*`, 0), aktive(g$ll$Claim_id), spaetschaeden(g$ll, g$h, VOL, JP, TFV, L0))
cat("2 BE bekannt", e$be/M, "ohne neue Renten", ohne$be/M, "laufende Renten", sum(aktive(g$ll$Claim_id)$e)/M, "\n")
ix1 <- index_ab(L0); f <- 1.01^(1:250); ix2 <- structure(ix1 * f, wachstum1 = attr(ix1, "wachstum1") * 1.01)
r2 <- schaetzfehler(g$ecd, g$ll, 5, JP, ST, ET, ix2, RENTE, aktive(g$ll$Claim_id), NULL); r2o <- schaetzfehler(g$ecd, g$ll, 5, JP, ST, ET, ix2, lapply(RENTE, `*`, 0), aktive(g$ll$Claim_id), NULL)
cat("  neue Renten: Plan", (e$be-ohne$be)/M, " Index +1 %/Jahr", (r2$be-r2o$be)/M, "\n")
## 3 Indexjahr im Rueckvergleich
ganz <- as.data.frame(prepare_data(claims_data_xmpl, indices_xmpl, SCHWELLE, F0, L0, 3, RC, pool_of_annuities_xmpl))
for (y in c(1998, 2010, 2017)) { e1 <- as.data.frame(prepare_data(claims_data_xmpl[claims_data_xmpl$Calendar_year <= y, ], indices_xmpl, SCHWELLE, F0, y, 3, RC, pool_of_annuities_xmpl))
 a <- merge(e1[, c("Claim_id","Calendar_year","Ind_cl_payment_cal","Cl_payment_cal","Entry_reserve_class","Exit_reserve_class","Large_since")], ganz[, c("Claim_id","Calendar_year","Ind_cl_payment_cal","Exit_reserve_class","Large_since")], by = c("Claim_id","Calendar_year"))
 k <- a$Ind_cl_payment_cal.x != 0; cat("3 Stichtag", y, "Zeilen", nrow(a), "Verhaeltnis Ind-Zahlung", range(a$Ind_cl_payment_cal.x[k]/a$Ind_cl_payment_cal.y[k]), " Klasse gleich", mean(a$Exit_reserve_class.x == a$Exit_reserve_class.y), "Large_since gleich", mean(a$Large_since.x == a$Large_since.y), "\n") }
## 4 Tailende 40
for (et in c(38, 40, 42, 45, 50)) { h <- lage(et = et); pp <- h$ecd[h$ecd$Calendar_year %in% JP & h$ecd$Dev_year_since_large >= 2 & h$ecd$Dev_year_since_large <= et, ]; tf <- .tail_f(pp$Dev_year_since_large, ST, et); z <- pp$Ind_cl_payment_cal/tf; o <- order(-abs(z))[1:4]
 r <- fehler_lage(h); cat("4 Ende", et, "BE", (r$be+r$be_spaet)/M, "Zuf", sqrt(r$var_zufall+r$var_spaet)/M, "Sch", sqrt(r$var_schaetz)/M, "\n"); print(data.frame(id=pp$Claim_id, d=pp$Dev_year_since_large, tf=tf, roh=pp$Ind_cl_payment_cal, umger=z)[o, ]) 
 if (et == 40) { h2 <- h; w <- which(h$ecd$Claim_id == pp$Claim_id[o[1]] & h$ecd$Dev_year_since_large == pp$Dev_year_since_large[o[1]]); h2$ecd$Ind_cl_payment_cal[w] <- 0; r <- fehler_lage(h2); cat("  ohne die groesste Zeile: Zuf", sqrt(r$var_zufall+r$var_spaet)/M, "Sch", sqrt(r$var_schaetz)/M, "BE", (r$be+r$be_spaet)/M, "\n") } }
## 5 Bootstrap
b <- lies("bootstrap.csv"); s <- rowSums(b[-1, 2:3]); cat("5 Bootstrap", nrow(b)-1, sd(s)/M, sd(s)/sqrt(2*(nrow(b)-1))/M, "Mittel", mean(s)/M, "orig", sum(b[1,2:3])/M, "\n")
## 6 zehn einflussreichste weglassen: richtig gegen 4 % zu niedriges Quantil, Wahrheit bekannt
set.seed(60001); n <- 1000; pin <- function(x, z, q) (x - z) * (q - (x < z)); er <- replicate(400, { x <- 178 * exp(rnorm(n, 0, .14)); v <- t <- 0
 A <- B <- 0; for (q in c(.99, .995)) { w <- 178*exp(qnorm(q)*.14); A <- A + pin(x, w, q); B <- B + pin(x, w * .96, q) }; d <- A - B; k <- order(-abs(d))[1:10]; c(100*mean(d)/mean(B), 100*mean(d[-k])/mean(B[-k])) })
cat("6 richtiges gegen 4 % zu niedriges Quantil (99/99,5): Mehrverlust alle", mean(er[1,]), "ohne top10", mean(er[2,]), " Anteil ohne top10 schlechter", mean(er[2,] > 0), "\n")
## 7 Seite-1-Saetze: Ueberschreitung Mack mit Inflation gegen Formel
u <- lies("sim_haupt.csv"); print(reshape(u[u$verfahren %in% c("formel","mack_inflation"), c("welt","verfahren","ueber_95")], idvar="welt", timevar="verfahren", direction="wide")); print(u[u$verfahren=="mack_inflation", c("welt","mehr_als_formel","t","mehr_ohne_top10","urteil")])
