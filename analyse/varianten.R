# Strukturfehler der Großschäden: andere vertretbare Einstellungen, sonst alles gleich. Best Estimate und Bausteine je Variante (etwa 1 Minute)
source("analyse/daten.R")
f <- function(name, ...) { g <- lage(...); e <- fehler_lage(g); data.frame(variante = name, schaeden = nrow(g$ll), be_bekannt = e$be / 1e6, be_spaet = e$be_spaet / 1e6, sd_zufall = sqrt(e$var_zufall + e$var_spaet) / 1e6, sd_schaetz = sqrt(e$var_schaetz) / 1e6) }
x <- rbind(f("Vignette"), f("Tail ab 13", st = 13), f("Tail ab 21", st = 21), f("Ende 38", et = 38), f("Ende 40", et = 40), f("Ende 60", et = 60), f("Pool 5 Jahre", jp = 2019:2023), f("Pool 15 Jahre", jp = 2009:2023), f("Pool 20 Jahre", jp = 2004:2023),
   f("3 Klassen", rc = c(1, 400001, 1400001)), f("4 Klassen", rc = c(1, 200001, 500001, 1000001)), f("7 Klassen", rc = c(1, 150001, 300001, 500001, 800001, 1200001, 2000001)))
x$be <- x$be_bekannt + x$be_spaet; x$gegen_vignette <- x$be - x$be[1]; schreibe(x, "varianten.csv"); print(x, digits = 4)
v <- x$gegen_vignette[-1]; cat("Spanne", range(v), "RMS", sqrt(mean(v^2)), "\n")
