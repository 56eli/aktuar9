# Beispiel der Vignette: 2000 sicr-Läufe gegen die Formeln, Bausteine, Formelweg und Simulationsweg (etwa 10 s)
source("analyse/daten.R"); g <- lage(); set.seed(9101); M <- 1e6
e <- fehler_lage(g); sp <- spaetschaeden(g$ll, g$h, VOL, JP, TFV, L0); N <- sum(sp$anzahl)
# 1. Unverändertes sicr_series() gegen die Formel
x <- do.call(rbind, lapply(list.files(file.path(ERG, "teile"), "^serie", full.names = TRUE), read.csv)); x <- x[order(x$lauf), ]
mat <- function(a) as.matrix(x[x$art == a, -(1:2)]); K <- mat("bekannt"); I <- mat("spaet"); k <- rowSums(K); i <- rowSums(I); n <- length(k)
sdse <- function(v) sd(v) * sqrt((mean((v - mean(v))^4) / var(v)^2 - 1) / 4 / n)
v <- data.frame(groesse = c("Best Estimate bekannt", "Best Estimate spät", "SD bekannt", "SD spät (feste Anzahl)", "SD zusammen (feste Anzahl)"),
   sicr = c(mean(k), mean(i), sd(k), sd(i), sd(k + i)), fehler = c(sd(k) / sqrt(n), sd(i) / sqrt(n), sdse(k), sdse(i), sdse(k + i)),
   formel = c(e$be, e$be_spaet, sqrt(e$var_zufall), NA, NA)); v$z <- (v$sicr - v$formel) / v$fehler; v[2:4] <- v[2:4] / M
schreibe(v, "vergleich_sicr.csv"); print(v, digits = 4)
# 2. Bausteine
s <- read.csv(file.path(ERG, "stroeme.csv")); so <- read.csv(file.path(ERG, "sonder.csv")); bm <- read.csv(file.path(ERG, "basis_mack.csv"))
h <- indices_xmpl[indices_xmpl$Calendar_year <= L0, ]; im <- index_modell(h$Index_gross)
schreibe(data.frame(von = min(h$Calendar_year), bis = L0, im), "index_modell.csv"); print(unlist(im))
L <- function(z) c(z, rep(0, 100))[1:100]; s <- as.data.frame(lapply(s, L))   # Spätschäden zahlen länger als 60 Jahre
gz <- L(e$zahlungen); gsp <- L(e$zahlungen_spaet)       # ohne Renten
basis_vk <- mean(bm$se[1:2]) / mean(bm$reserve[1:2])                             # Mittel zweier Schätzungen, voll abhängig: Obergrenze
be <- c(bekannt = e$be, spaet = e$be_spaet, sonder = sum(s$sonder + s$sonder_rente), basis = sum(s$basis + s$basis_rente))
stroeme <- list(bekannt = gz, spaet = gsp, sonder = s$sonder, basis = s$basis); inf <- function(z) inflation_sd(z, im$phi, im$sigma, im$se_mu)
SD <- c(zufall_bekannt = sqrt(e$var_zufall), zufall_spaet = sqrt(e$var_spaet), sonder = sqrt(sum((so$be * so$vk)^2)), basis = sum(s$basis) * basis_vk,
        schaetz = sqrt(e$var_schaetz), inflation = inf(Reduce(`+`, stroeme)))
B <- sum(be); r <- reserverisiko_formel(B, SD)
schreibe(data.frame(baustein = names(be), be = be / M), "best_estimate.csv")
schreibe(data.frame(baustein = c(names(SD), "gesamt"), sd = c(SD, r$sd) / M, vk = c(SD, r$sd) / B, anteil = c(r$anteil, 1)), "bausteine.csv")
schreibe(data.frame(strom = c(names(stroeme), "alle"), sd_inflation = c(sapply(stroeme, inf), SD[["inflation"]]) / M, summe = c(sapply(stroeme, sum), sum(unlist(stroeme))) / M), "inflation.csv")
# 3. Simulationsweg
sm <- rbind(s$sonder); n1 <- 2e5
anteil <- so$be / sum(so$be); q <- reserverisiko(K, I, N, sqrt(e$var_schaetz) / (e$be + e$be_spaet), outer(anteil, s$sonder), so$vk, s$basis, basis_vk, im, sum(gz + gsp) / (e$be + e$be_spaet), n1)
fest <- sum(s$sonder_rente + s$basis_rente) + B - (mean(k) + mean(i) + sum(s$sonder + s$sonder_rente + s$basis + s$basis_rente)); t <- q$gesamt + fest
Q <- c(.5, .75, .9, .95, .99, .995); qs <- function(z) unname(quantile(z, Q)); nur <- k + i
stufe <- function(w) reserverisiko_formel(B, SD[w], Q)$quantile$risiko / M
w <- data.frame(q = Q, sicr_abgelesen = (qs(nur) - mean(nur)) / M, formel_nur_zufall = stufe(1:2), plus_sonder_basis = stufe(1:4), plus_schaetz = stufe(1:5), formel = stufe(1:6), simulation = (qs(t) - B) / M)
schreibe(w, "quantile.csv"); cat("BE", B / M, "SD Simulation", sd(t) / M, "Mittel", mean(t) / M, "N", N, "basis_vk", basis_vk, "\n")
print(be / M); print(read.csv(file.path(ERG, "bausteine.csv")), digits = 3); print(w, digits = 4); print(read.csv(file.path(ERG, "inflation.csv")), digits = 3)
