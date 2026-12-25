source("analyse/daten.R"); g <- lage(); M <- 1e6; lies <- function(n) read.csv(file.path(ERG, n))
x <- do.call(rbind, lapply(list.files(file.path(ERG, "teile"), "^serie", full.names = TRUE), read.csv)); x <- x[order(x$lauf), ]
K <- as.matrix(x[x$art == "bekannt", -(1:2)]); I <- as.matrix(x[x$art == "spaet", -(1:2)]); k <- rowSums(K); i <- rowSums(I)
cat("A Korrelation bekannt/spaet in sicr:", cor(k, i), "SE", 1/sqrt(length(k)), "\n")
print(cor.test(k, i)$conf.int)
cat("  sd k,i,k+i", sd(k)/M, sd(i)/M, sd(k+i)/M, "unkorreliert:", sqrt(var(k)+var(i))/M, "\n")
e <- fehler_lage(g, einzeln = TRUE); sp <- spaetschaeden(g$ll, g$h, VOL, JP, TFV, L0); N <- sum(sp$anzahl)
cat("  Formel Zufall gesamt (Poisson)", sqrt(e$var_zufall + e$var_spaet)/M, "N", N, "\n")
# feste Zahl, unabhaengige Betraege je Zelle (Mischung der Vorlagen)
b <- lies("bausteine.csv"); sd0 <- setNames(b$sd, b$baustein); im <- lies("index_modell.csv"); s <- lies("stroeme.csv")
L <- function(z) c(z, rep(0, 60))[1:60]; inf <- function(z) inflation_sd(L(z), im$phi, im$sigma, im$se_mu)
gz <- L(e$zahlungen); gsp <- gz / sum(gz) * e$be_spaet * sum(gz) / e$be; Im <- colMeans(I); Km <- colMeans(K)
cat("B Schwerpunkt Jahre: bekannt (Formel)", sum(gz*1:60)/sum(gz), " bekannt sicr mit Renten", sum(Km*seq_along(Km))/sum(Km), " spaet sicr", sum(Im*seq_along(Im))/sum(Im), "\n")
rest <- s$sonder + s$basis; f <- sum(gz)/e$be
i0 <- inf(gz + gsp + rest); i1 <- inf(gz + L(Im)*f + rest)
cat("  Inflation SD Paper", i0/M, " spaet mit eigenem Muster", i1/M, " spaet allein", inf(gsp)/M, "->", inf(L(Im)*f)/M, "\n")
B <- sum(lies("best_estimate.csv")$be); ohne <- sqrt(sum(sd0[1:5]^2))
for (z in c(i0, i1)) {r <- reserverisiko_formel(B, c(ohne, z/M)); cat("  gesamt", r$sd, " 95/99.5", r$quantile$risiko[c(2,4)], "\n")}
# C Anpassung bis 2020: mit letztem Wert 2020 (Paper) oder 2023
h <- indices_xmpl[indices_xmpl$Calendar_year <= L0, ]; strom <- (gz + gsp + rest)/M
niv <- function(m, l) { y <- m$mu + m$phi^(1:60)*(l - m$mu); sum(strom*(cumprod(1+y)/1.03^(1:60)-1)) }
print(tail(h[, c("Calendar_year","Index_gross")], 5)); m20 <- index_modell(h$Index_gross[h$Calendar_year <= 2020]); m23 <- index_modell(h$Index_gross)
cat("C bis 2020, Start 2020:", niv(m20, m20$letzte), " Start 2023:", niv(m20, m23$letzte), " bis 2023:", niv(m23, m23$letzte), " arithm. Mittel", mean(h$Index_gross), "\n")
# D Zuege je Poolzeile
p <- e$pools; p <- p[p$zeilen > 0, ]; cat("D Besuche gewichtet alle:", sum(p$besuche^2/p$zeilen)/sum(p$besuche)); q <- p[p$klasse > 0, ]; cat("  nur Klasse > 0:", sum(q$besuche^2/q$zeilen)/sum(q$besuche), " Anteil Besuche Klasse 0:", sum(p$besuche[p$klasse==0])/sum(p$besuche), " offene Schaeden:", sum(g$ll$Exit_reserve_class > 0), "von", nrow(g$ll), "\n")
cat("  Schaetzvarianz je Zeile / Zufall", e$var_schaetz_zeilen/(e$var_zufall+e$var_spaet), " je Schaden", e$var_schaetz/(e$var_zufall+e$var_spaet), "\n")
# E Pools mit genau einer Zeile
z1 <- p[p$zeilen == 1 & p$jahr > 1, ]; cat("E Ein-Zeilen-Pools:", nrow(z1), " Besuche", sum(z1$besuche), "\n"); print(z1[z1$besuche > .1, ])
print(p[p$zeilen < 8 & p$jahr > 1 & p$besuche > .5,])
# F Fruehere Renten: abhaengig vom Index?
cat("F BE Renten Anteil bekannt", (e$be - sum(gz))/M, "\n")
# G stille NA: kurzer Index
ix2 <- indices_xmpl[indices_xmpl$Calendar_year <= 2024 + 21, ]
f <- function(ind, et) { r <- tryCatch(large_claims_error(g$ecd, g$ll, L0, RC, JP, ST, et, ind, g$h, exposure_xmpl, pool_of_annuities_xmpl, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl), error = function(e) conditionMessage(e)); if (is.character(r)) r else unlist(r[1:6])/M }
print(f(indices_xmpl, 20)); print(f(ix2, 20))
# H Randfaelle
r <- tryCatch(large_claims_error(g$ecd, g$ll, L0, RC, JP, ST, ET, indices_xmpl, g$h, exposure_xmpl), error = function(e) conditionMessage(e)); print(if (is.list(r)) unlist(r[1:6])/M else r)
l2 <- g$ll[g$ll$Dev_year_of_growing_large < 2, ]
r <- tryCatch(large_claims_error(g$ecd, l2, L0, RC, JP, ST, ET, indices_xmpl, g$h, exposure_xmpl), error = function(e) conditionMessage(e)); print(if (is.list(r)) unlist(r[1:6])/M else r)
exp2 <- exposure_xmpl[rev(seq_len(nrow(exposure_xmpl))), ]
r <- tryCatch(large_claims_error(g$ecd, g$ll, L0, RC, JP, ST, ET, indices_xmpl, g$h, exp2), error = function(e) conditionMessage(e)); print(if (is.list(r)) unlist(r[1:6])/M else r)
