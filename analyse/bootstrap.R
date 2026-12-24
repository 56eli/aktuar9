# Gegenprobe zum Schätzfehler: ganze Schäden mit Zurücklegen ziehen, Pools und Spätschadenmodell neu bilden, Best Estimate
# für den unveränderten Bestand rechnen. Aufruf: Rscript analyse/bootstrap.R <Anzahl>  (etwa 0,4 s je Stichprobe)
source("analyse/daten.R"); g <- lage(); set.seed(8101)
B <- as.integer(commandArgs(TRUE)[1]); ix <- index_ab(L0); ak <- aktive(g$ll$Claim_id)
sp0 <- spaetschaeden(g$ll, g$h, VOL, JP, TFV, L0, runden = FALSE)
f <- function(ecd, sp) { r <- schaetzfehler(ecd, g$ll, 5, JP, ST, ET, ix, RENTE, ak, sp); c(r$be, r$be_spaet, sqrt(r$var_schaetz)) }
p <- g$ecd[g$ecd$Calendar_year %in% JP, ]; ids <- unique(c(p$Claim_id, g$ll$Claim_id)); zeilen <- split(seq_len(nrow(p)), factor(p$Claim_id, ids))
orig <- f(g$ecd, sp0)
x <- t(vapply(1:B, function(b) {
   m <- tabulate(sample.int(length(ids), replace = TRUE), length(ids)); names(m) <- ids
   i <- unlist(zeilen[rep(seq_along(ids), m)], use.names = FALSE)
   # die Anzahl der Spätschäden ist linear in den Vielfachheiten der Vorlagen
   sp <- sp0; k <- m[as.character(sp$Claim_id)]; sp$anzahl_je_vorlage <- c(sp$anzahl_je_vorlage * k); sp$gewicht <- c(sp$gewicht * k)
   f(p[i, ], sp) }, numeric(3)))
schreibe(data.frame(stichprobe = 0:B, rbind(orig, x)) |> setNames(c("stichprobe", "bekannt", "spaet", "schaetzfehler")), "bootstrap.csv")
g0 <- rowSums(x[, 1:2]); cat("Bootstrap", sd(g0) / 1e6, "+-", sd(g0) / sqrt(2 * B) / 1e6, " analytisch", orig[3] / 1e6, " Mittel", mean(g0) / 1e6, "statt", sum(orig[1:2]) / 1e6, "\n")
print(c(bekannt = sd(x[, 1]), spaet = sd(x[, 2])) / 1e6)
