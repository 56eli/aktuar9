# Aufruf aus dem Repo-Verzeichnis: Rscript tests/test_reserverisiko.R (etwa 1 min). Mit SICR_TEST=pflicht ist ein fehlendes sicr ein Fehler.
for (f in list.files("R", full.names = TRUE)) source(f)
ok <- function(x, text) { if (!isTRUE(x)) stop("FEHLER: ", text, call. = FALSE); cat("ok:", text, "\n") }
nah <- function(a, b, tol = 1e-9) abs(a / b - 1) < tol

# 1. Mack: Beispiel von Taylor und Ashe in Mack (1993): Reserve 18 681, Standardfehler 2 447 (Tsd.)
TA<-matrix(c(357848,766940,610542,482940,527326,574398,146342,139950,227229,67948,352118,884021,933894,1183289,445745,320996,527804,266172,425046,NA,290507,1001799,926219,1016654,750816,146923,495992,280405,NA,NA,310608,1108250,776189,1562400,272482,352053,206286,NA,NA,NA,443160,693190,991983,769488,504851,470639,NA,NA,NA,NA,396132,937085,847498,805037,705960,NA,NA,NA,NA,NA,440832,847631,1131398,1063269,NA,NA,NA,NA,NA,NA,359480,1061648,1443370,NA,NA,NA,NA,NA,NA,NA,376686,986608,NA,NA,NA,NA,NA,NA,NA,NA,344014,NA,NA,NA,NA,NA,NA,NA,NA,NA),10,byrow=TRUE)
m <- mack(t(apply(TA, 1, cumsum)))$gesamt
ok(round(m[["reserve"]] / 1e3) == 18681 && round(m[["se"]] / 1e3) == 2447, "Mack: Taylor/Ashe")

# 1b. Mack mit Planindex. Dreieck ohne Schwankung: real zahlt jedes Anfalljahr im 1. bis 3. Jahr 100, 50, 25; vergangene Inflation 10 %, Plan 2 und 4 %
# künftige reale Zahlungen: Jahr 1: 25 + 50, Jahr 2: 25, also 75 * 1,02 + 25 * 1,02 * 1,04
real <- matrix(rep(c(100, 50, 25), each = 3), 3); ix3 <- 1.1^(0:2); Z <- real * ix3[pmin(row(real) + col(real) - 1, 3)] / ix3[3]; Z[row(Z) + col(Z) > 4] <- NA
m <- mack_index(Z, ix3, c(.02, .04)); ok(nah(m$reserve, 75 * 1.02 + 25 * 1.02 * 1.04) && isTRUE(all.equal(m$zahlungen, c(75 * 1.02, 25 * 1.02 * 1.04))) && m$se < 1e-6, "von Hand: Mack mit Planindex 103,02")
ok(mack(t(apply(ifelse(is.na(Z), 0, Z), 1, cumsum)))$gesamt[["reserve"]] > 110, "Mack auf dem nominalen Dreieck schreibt die 10 % fort")
m0 <- mack(t(apply(TA, 1, cumsum)))$gesamt; m <- mack_index(TA, rep(1, 10), rep(0, 9)); ok(nah(m$reserve, m0[["reserve"]]) && nah(m$se, m0[["se"]]), "Mack mit Planindex: ohne Inflation wie Mack")

# 2. Großschäden von Hand: ein Pool je Jahr, Jahr 2 zahlt 0 oder 10, Jahr 3 (Tail, Faktor 1/2) zahlt 4 oder 8, also umgerechnet 8 oder 16
z <- data.frame(Claim_id = paste0("a", 1:4), Calendar_year = 0, Dev_year_since_large = c(2, 2, 3, 3), Entry_reserve_class = 1, Exit_reserve_class = 1, Ind_cl_payment_cal = c(0, 10, 4, 8))
o <- data.frame(Claim_id = c("x", "y", "u"), Exit_reserve_class = 1, Dev_year_since_large = c(1, 1, 2)); eins <- structure(rep(1, 9), wachstum1 = 1)
# Tail ab Jahr 3 bis 4: Faktoren 1 und 1/2. x, y: Jahr 2 (0/10), Jahr 3 (4/8), Jahr 4 (2/4); u: Jahr 3, 4
e <- schaetzfehler(z, o, 1, 0, 3, 4, eins)
ok(nah(e$be, 2 * (5 + 6 + 3) + 9), "von Hand: Best Estimate 37"); ok(nah(e$var_zufall, 2 * 25 + 3 * (4 + 1)), "von Hand: Zufallsvarianz 65")
# Jahr 2: zwei Züge, Mittel aus 2 Zeilen mit Stichprobenvarianz 50; Jahr 3 und 4: 3 * 1,5 Züge aus Zeilen mit Stichprobenvarianz 8
ok(nah(e$var_schaetz, 2^2 * 50 / 2 + 4.5^2 * 8 / 2), "von Hand: Schätzvarianz 181")
# dieselben Zeilen, aber zwei Schäden mit je zwei Zeilen: die Einflüsse eines Schadens addieren sich vor dem Quadrieren, (10 + 9)^2
z2 <- z; z2$Claim_id <- c("a", "b", "a", "b"); e <- schaetzfehler(z2, o, 1, 0, 3, 4, eins)
ok(nah(e$var_schaetz, 361) && nah(e$var_schaetz_zeilen, 181), "von Hand: Schätzvarianz je Schaden 361, je Zeile 181")
# Jahr 2 ohne Poolzeilen: keine Zahlung, gleiche Klasse, danach Jahr 3 und 4 wie oben
ok(nah(schaetzfehler(z[3:4, ], o[1, ], 1, 0, 3, 4, eins)$be, 6 + 3), "von Hand: leerer Pool zahlt nichts und behält die Klasse")
# ein einziger offener Schaden, zugleich Vorlage eines Spätschadens (Betrag 14): 2^2 * 50 / 2 + 3^2 * 8 / 2 + 14^2
sp <- list(Claim_id = "x", anzahl_je_vorlage = 1, bisher = 0, index = function(t) rep(1, length(t)), zeilen = data.frame(Claim_id = "x", anzahl = 1, s = 0, b = 0), verlauf = matrix(0, 1, 1))
e <- schaetzfehler(z, o[1, ], 1, 0, 3, 4, eins, spaet = sp); ok(nah(e$var_schaetz, 332) && nah(e$be_spaet, 14), "von Hand: ein offener Schaden mit Spätschaden 332")
# derselbe Spätschaden zwei Jahre verschoben, seine Vorlage hat bisher 3 gezahlt (im Jahr 2): 0, 3, dann 5, 6, 3
sp$bisher <- 3; sp$zeilen$s <- 2; sp$zeilen$b <- 3; sp$verlauf <- matrix(c(0, 3), 1); e <- schaetzfehler(z, o[1, ], 1, 0, 3, 4, eins, spaet = sp)
ok(isTRUE(all.equal(e$zahlungen_spaet, c(0, 3, 5, 6, 3))) && nah(e$be_spaet, 17), "von Hand: Zahlungsstrom des Spätschadens")
ok(nah(e$var_spaet, 17^2 + 30), "von Hand: Varianz eines Spätschadens mit Poisson-Anzahl 319")
# schwankender Index: Stände 1, 1, 1, 2, 4. Die Vorlage zahlt 5, 6, 3 in den Jahren 1 bis 3, der Spätschaden zwei Jahre später 5 * 1, 6 * 2, 3 * 4
sp$index <- function(t) c(1, 1, 1, 2, 4)[t]; e <- schaetzfehler(z, o[1, ], 1, 0, 3, 4, eins, spaet = sp)
ok(isTRUE(all.equal(e$zahlungen_spaet, c(0, 3, 5, 12, 12))) && nah(e$be_spaet, 32), "von Hand: Spätschaden bei schwankendem Index 32")
# Vorlage aus 2001, groß seit 2002, zahlt 10, 20, 30; ein Spätschaden aus 2004, also drei Jahre später und mit 1,1^3 umindiziert
v <- spaetschaeden(data.frame(Claim_id = "v", Origin_year = 2001, Dev_year_of_growing_large = 2, Large_since = 2002), matrix(c(0, 10, 20, 30), 1, dimnames = list("v", 2001:2004)),
   c(`2001` = 1, `2002` = 1, `2003` = 1, `2004` = 3), 2001:2004, setNames(1.1^(0:9), 2001:2010), 2004)
ok(sum(v$anzahl) == 1 && v$zeilen$s == 3 && nah(v$index(4) / v$index(1), 1.1^3) && nah(v$zeilen$b, 60 * 1.1^3) && isTRUE(all.equal(c(v$verlauf), c(10, 20, 30) * 1.1^3)), "von Hand: Spätschaden aus einer Vorlage")
# Rente 10, 20, 30, Tod vor Jahr 1, 2, 3 mit Wahrscheinlichkeit 1/4, 1/4, 1/2: Summe 0, 10 oder 30
r <- rentenwerte(rbind(c(10, 20, 30)), rbind(c(.25, .5, 1))); ok(nah(r$e, 17.5) && nah(r$v, 25 + 450 - 17.5^2), "von Hand: Rente, Mittel 17,5 und Varianz 168,75")
# neue Rente im Jahr 2, wächst mit dem Index seit dem Stichtagsjahr (1,1), nicht seit dem Indexjahr (2,2)
za <- data.frame(Claim_id = "r", Calendar_year = 0, Dev_year_since_large = 2, Entry_reserve_class = 1, Exit_reserve_class = 0, Ind_cl_payment_cal = 0, New_annuity_1 = 1, New_annuity_2 = 0, New_annuity_3 = 0, New_annuity_4 = 0, New_annuity_5 = 0)
ok(nah(schaetzfehler(za, o[1, ], 1, 0, 3, 4, structure(2 * 1.1^(1:9), wachstum1 = 1.1), rente = list(e = 100, v = 0))$be, 110), "von Hand: neue Rente 110")
# Sonderschäden: eigener Wert, Median der Klasse (Alter 4 zahlt nichts mehr; Alter 1 bis 3: sqrt(30)/14, sqrt(5)/9, 1/3), Klasse ohne Pool: 1
s <- sonder_vk(z, data.frame(Claim_id = c("p", "q", "r"), Exit_reserve_class = c(1, 1, 0), Dev_year_since_large = c(1, 4, 1)), 1, 0, 3, 4, eins)
ok(all(nah(s$vk, c(sqrt(30) / 14, 1 / 3, 1))) && identical(s$ersatz, c(FALSE, TRUE, TRUE)), "von Hand: Variationskoeffizient der Sonderschäden")

# 3. Kette mit Übergängen gegen eigene Simulation und Bootstrap ganzer Schäden
set.seed(3); n <- 1500; zl <- do.call(rbind, lapply(1:n, function(i) { k <- sample(1:2, 1); r <- NULL
   for (d in 2:6) { k2 <- sample(0:2, 1, prob = list(c(1, 0, 0), c(.3, .5, .2), c(.1, .3, .6))[[k + 1]]); r <- rbind(r, data.frame(Claim_id = paste0("c", i), Calendar_year = 0, Dev_year_since_large = d,
      Entry_reserve_class = k, Exit_reserve_class = k2, Ind_cl_payment_cal = k * rexp(1) * 10 * (1 + (k2 < k)) * .tail_f(d, 4, 6))); k <- k2 }; r }))
of <- data.frame(Claim_id = paste0("o", 1:40), Exit_reserve_class = rep(1:2, 20), Dev_year_since_large = rep(1:4, each = 10)); ix <- structure(1.05^(1:9), wachstum1 = 1.05)
e <- schaetzfehler(zl, of, 2, 0, 4, 6, ix); pool <- split(seq_len(nrow(zl)), list(pmin(zl$Dev_year_since_large, 4), zl$Entry_reserve_class)); tz <- zl$Ind_cl_payment_cal / .tail_f(zl$Dev_year_since_large, 4, 6)
sim <- replicate(4000, { k <- of$Exit_reserve_class; s <- 0; for (t in 1:5) { d <- of$Dev_year_since_large + t; for (i in which(d <= 6)) { r <- pool[[paste0(min(d[i], 4), ".", k[i])]]; r <- r[sample.int(length(r), 1)]; s <- s + tz[r] * .tail_f(d[i], 4, 6) * 1.05^t; k[i] <- zl$Exit_reserve_class[r] } }; s })
ok(abs(mean(sim) - e$be) < 3 * sd(sim) / sqrt(4000), "Kette: Best Estimate = Simulation"); ok(abs(sd(sim) / sqrt(e$var_zufall) - 1) < 3 / sqrt(2 * 4000), "Kette: Zufallsfehler = Simulation")
zs <- split(seq_len(nrow(zl)), zl$Claim_id); bs <- replicate(600, schaetzfehler(zl[unlist(zs[sample.int(n, n, TRUE)]), ], of, 2, 0, 4, 6, ix)$be)
ok(abs(sd(bs) / sqrt(e$var_schaetz) - 1) < 3 / sqrt(2 * 600), sprintf("Kette: Schätzfehler = Bootstrap (%.1f und %.1f)", sqrt(e$var_schaetz), sd(bs)))
l <- schaetzfehler(zl[!(zl$Entry_reserve_class == 2 & zl$Dev_year_since_large == 3), ], of, 2, 0, 4, 6, ix); ok(l$anteil_leer > 0 && is.finite(l$be) && e$anteil_leer == 0, "leerer Pool wird gemeldet")
ok(nah(sum(e$zahlungen), e$be), "Zahlungsstrom summiert zum Best Estimate")

# 4. Inflation: Formel gegen Simulation, Plan ist Erwartungswert
s <- c(10, 8, 6, 5, 4, 3, 2, 1); G <- index_pfade(2e5, 8, .8, .02, .01); x <- c(G %*% s)
ok(abs(mean(x) - sum(s)) < 4 * sd(x) / sqrt(2e5), "Inflation: Mittel = Plan"); ok(abs(sd(x) / inflation_sd(s, .8, .02, .01) - 1) < .01, "Inflation: Formel = Simulation")

# Reihe 0, 0, 1, 1: Gerade 0,5 + 0,5 x, Restquadrate 0,5 bei einem Freiheitsgrad, langfristiges Mittel 1
m <- index_modell(c(0, 0, 1, 1)); ok(all(nah(c(m$phi, m$mu, m$sigma, m$se_mu), c(.5, 1, sqrt(.5), sqrt(.5 / 4) / .5))), "von Hand: Indexmodell")
# Steigt die Reihe jedes Jahr um die Hälfte, ist die Steigung 1,5; pendelt sie, ist sie negativ. Beides darf der Plan nicht fortschreiben
warnt <- function(x, text) { m <- ""; withCallingHandlers(try(x, silent = TRUE), warning = function(w) { m <<- paste(m, conditionMessage(w)); invokeRestart("muffleWarning") }); grepl(text, m, fixed = TRUE) }
x <- .01 * 1.5^(0:7) + c(0, 1, 0, -1, 0, 1, 0, 0) * 1e-5; ok(warnt(m <- index_modell(x), "phi über 0,99") && m$phi == .99 && m$se_mu > 0, "Indexmodell: phi höchstens 0,99, mit Warnung")
ok(index_modell(c(1, 0, 1, 0, 1, .1))$phi == 0, "Indexmodell: phi mindestens 0")
ok(isTRUE(all.equal(index_plan(list(mu = .03, phi = .5, letzte = .07), 3), c(.05, .04, .035))), "von Hand: Planindex läuft zum Mittel zurück")

# 5. Zusammenführen: Lognormalquantile, Simulationsweg gegen Formelweg bei kleinen Schwankungen
r <- reserverisiko_formel(100, c(a = 3, b = 4)); q <- qlnorm(r$quantile$q, log(100) - log(1.0025) / 2, sqrt(log(1.0025))); ok(nah(r$sd, 5) && max(abs(r$quantile$quantil - q)) < 1e-9, "Formelweg")
A <- matrix(rnorm(3e5, 10, .2), 1e5, 3); I <- matrix(2, 1e5, 3); y <- reserverisiko(A, I, 100, .02, rbind(c(1, 1, 1)), .1, c(4, 2, 0), .05, list(phi = .8, sigma = .003, se_mu = 0))
soll <- sqrt(3 * .04 + 36 / 100 + (36 * .02)^2 + .3^2 + .3^2 + inflation_sd(c(17, 15, 13), .8, .003)^2)
ok(abs(mean(y$gesamt) / 45 - 1) < .001 && abs(sd(y$gesamt) / soll - 1) < .02, "Simulationsweg = Formelweg")
y <- reserverisiko(A[1:10, ], matrix(2, 10, 5), 100, 0, rbind(c(1, 1, 1)), 0, c(4, 2, 0), 0, list(phi = .8, sigma = 0, se_mu = 0)); ok(all(is.finite(y$gesamt)), "Simulationsweg: Spätschäden zahlen am längsten")
y <- reserverisiko(matrix(10, 10, 3), matrix(0, 10, 3), 0, 0, rbind(c(1, 1, 1)), 0, c(4, 2, 0), 0, list(phi = .8, sigma = .02, se_mu = .01), indexiert = 0); ok(sd(y$gross) < 1e-9 && sd(y$basis) > 0, "Simulationsweg: Renten hängen nicht am Index")

# 6. sicr: README-Beispiel, unveränderte Läufe
if (!requireNamespace("sicr", quietly = TRUE)) { if (Sys.getenv("SICR_TEST") == "pflicht") stop("sicr fehlt"); cat("übersprungen: sicr ist nicht installiert\n"); quit() }
L <- readLines("README.md"); i <- which(L == "```r")[1]; j <- which(L == "```"); j <- j[j > i][1]; suppressWarnings(eval(parse(text = L[(i + 1):(j - 1)]), globalenv()))
pools <- generate_pools(ecd, klassen, 2014:2023, 17, 50, -Inf, Inf, pool_of_annuities_xmpl)
# 200 Läufe in Blöcken zu 25, davon nur Summen behalten: alle auf einmal brauchen 1,7 GB
laeufe <- lapply(1:8, function(s) { a <- suppressWarnings(sicr_series(25, "Gross_sum", FALSE, liste, 1989, 2023, pools, indices, history, exposure_xmpl, 2014:2023, active_annuities_xmpl, age_shift_xmpl, mortality_xmpl, NULL, seed = 25 * s - 24, progress = FALSE))
   sp <- grepl("^IBNR", dimnames(a)[[1]]); r <- list(b = apply(a[!sp, , ], 3, sum), w = apply(a[sp, , ], 3, sum), strom = apply(a[sp, , ], 2, sum), anzahl = sum(sp)); rm(a); gc(); r })
b <- unlist(lapply(laeufe, `[[`, "b")); w <- unlist(lapply(laeufe, `[[`, "w"))
ok(abs(mean(b) - g$be_bekannt) < 3 * sd(b) / sqrt(200), "sicr: Best Estimate bekannte Schäden"); ok(abs(mean(w) - g$be_spaet) < 3 * sd(w) / sqrt(200), "sicr: Best Estimate Spätschäden")
ok(abs(sd(b) / g$sd_zufall_bekannt - 1) < 3 / sqrt(400) * 1.3, "sicr: Streuung bekannte Schäden"); ok(g$anzahl_spaet == laeufe[[1]]$anzahl, "sicr: Zahl der Spätschäden")
ok(abs(ergebnis$quantile$risiko[2] - 56.5) < .1 && abs(sum(be) - 194.1) < .1, "README-Beispiel: 95 %-Risiko wie im README")
cat(sprintf("README-Beispiel: BE %.1f, 95 %%: +%.1f\n", sum(be), ergebnis$quantile$risiko[2]))
# Spätschäden zahlen später als bekannte Schäden; der Strom ohne Renten summiert zum Best Estimate
lce <- function(ll = liste, ind = indices, ex = exposure_xmpl, ende = 50) large_claims_error(ecd, ll, 2023, klassen, 2014:2023, 17, ende, ind, history, ex)
r <- lce(); ok(nah(sum(r$zahlungen), r$be_bekannt + r$be_spaet), "Zahlungsstrom mit Spätschäden summiert zum Best Estimate")
tf <- setNames(indices$Transition_factor, indices$Calendar_year); vol <- setNames(exposure_xmpl$Exposure, exposure_xmpl$Origin_year); ix <- structure(unname(tf[as.character(2024:2073)]), wachstum1 = tf[["2024"]] / tf[["2023"]])
zeit <- function(x) sum(x * seq_along(x)) / sum(x); e <- schaetzfehler(ecd, liste, 5, 2014:2023, 17, 50, ix, spaet = spaetschaeden(liste, history, vol, 2014:2023, tf, 2023)); w <- zeit(Reduce(`+`, lapply(laeufe, `[[`, "strom")))
ok(abs(zeit(e$zahlungen_spaet) - w) < 1.5 && w - zeit(e$zahlungen) > 3, sprintf("sicr: mittlerer Zahlungszeitpunkt der Spätschäden (%.1f, sicr %.1f, bekannte %.1f)", zeit(e$zahlungen_spaet), w, zeit(e$zahlungen)))
# Randfälle: ohne Spätschäden, zu kurzer Index, Exposure mit einem Jahr zu viel oder zu wenig
stoppt <- function(x, text) { m <- tryCatch({ x; "" }, error = conditionMessage); grepl(text, m, fixed = TRUE) }
o1 <- lce(liste[liste$Dev_year_of_growing_large < 2, ]); ok(o1$be_spaet == 0 && o1$anzahl_spaet == 0 && o1$be_bekannt > 0, "ohne Spätschäden")
ok(stoppt(lce(ind = indices[indices$Calendar_year <= 2045, ], ende = 20), "Index fehlt"), "zu kurzer Index für Spätschäden bricht ab")
ok(warnt(lce(ind = indices[indices$Calendar_year <= 2270, ]), "endet 2270 statt 2273") && !warnt(lce(), "Indextabelle"), "Indextabelle, die nicht zum Stichtag passt, wird gemeldet")
x <- exposure_xmpl[1, ]; x$Origin_year <- 2024; ok(identical(lce(ex = rbind(exposure_xmpl, x))$be_spaet, r$be_spaet), "Exposure nach dem Stichtag zählt nicht")
ok(stoppt(lce(ex = exposure_xmpl[exposure_xmpl$Origin_year != 2005, ]), "exposure fehlt für Anfalljahr 2005"), "fehlendes Exposure bricht ab")
