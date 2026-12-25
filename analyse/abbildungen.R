# Abbildungen des Papers, zuletzt starten (braucht ggplot2). Stil wie in aktuar8.
suppressMessages(library(ggplot2)); lies <- function(n) read.csv(paste0("analyse/ergebnisse/", n, ".csv"))
ink <- "#191919"; mut <- "#666666"; blau <- "#257de0"; rot <- "#f47230"; komma <- function(x) sub(".", ",", x, fixed = TRUE)
th <- theme_minimal(base_size = 9) + theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#e7e7e7", linewidth = .3), axis.text = element_text(colour = mut), axis.title = element_text(colour = mut),
   strip.text = element_text(colour = ink, face = "bold", hjust = 0), legend.position = "top", legend.justification = "left", legend.margin = margin(0, 0, 0, 0), panel.spacing = unit(12, "pt"))
sp <- function(n, p, h) ggsave(paste0("paper/abb/", n, ".pdf"), p, width = 6.3, height = h, device = cairo_pdf)
# 1 Standardabweichung je Baustein im Beispiel
b <- lies("bausteine"); nam <- c(zufall_bekannt = "Zufall, bekannte Großschäden", zufall_spaet = "Zufall, Spätschäden", sonder = "Sonderschäden", basis = "Basisschäden", schaetz = "Schätzfehler Großschäden", inflation = "Inflation, alle Teile", gesamt = "gesamt (Wurzel der Quadratsumme)")
b$n <- factor(b$baustein, rev(names(nam)), rev(nam)); b$art <- ifelse(b$baustein == "gesamt", "g", ifelse(grepl("zufall", b$baustein), "s", "n"))
sp("abb1", ggplot(b, aes(sd, n, fill = art)) + geom_col(width = .65) + geom_text(aes(label = komma(sprintf("%.1f", sd))), hjust = -.2, size = 2.8, colour = ink) + scale_fill_manual(values = c(g = ink, s = blau, n = rot), guide = "none") +
   scale_x_continuous(limits = c(0, 30)) + labs(x = "Standardabweichung in Mio.", y = NULL) + th + theme(panel.grid.major.y = element_blank()), 2.2)
# 2 Überschreitungen in den künstlichen Beständen
u <- lies("sim_haupt"); m <- c(sicr = "nur sicr", teile = "+ Sonder und Basis", teile_schaetz = "+ Schätzfehler", formel = "+ Inflation (Formelweg)", mack_inflation = "Mack + Inflation")
u <- u[u$verfahren %in% names(m), ]; u$v <- factor(u$verfahren, rev(names(m)), rev(m)); u$w <- factor(u$welt, unique(u$welt)); z <- rbind(data.frame(u[c("v", "w")], y = u$ueber_95, q = "95-%-Quantil"), data.frame(u[c("v", "w")], y = u$ueber_995, q = "99,5-%-Quantil"))
soll <- data.frame(q = c("95-%-Quantil", "99,5-%-Quantil"), s = c(5, .5))
sp("abb2", ggplot(z, aes(y, v)) + geom_vline(data = soll, aes(xintercept = s), colour = rot, linewidth = .5) + geom_point(colour = blau, size = 1.5) + facet_grid(q ~ w) + scale_x_continuous(limits = c(0, NA), breaks = c(0, 30, 60)) + labs(x = "tatsächlich überschritten in % der Bestände (Strich = Soll)", y = NULL) + th + theme(strip.text = element_text(size = 7.5), panel.spacing.x = unit(5, "pt")), 3.2)
# 3 Rückvergleich
r <- lies("rueckvergleich"); r$h <- ifelse(r$horizont == 1, "nächstes Jahr", "nächste fünf Jahre"); r$h <- factor(r$h, unique(r$h)); r$s <- sqrt(r$sd_zufall^2 + r$sd_schaetz^2)
sp("abb3", ggplot(r, aes(stichtag, fehler)) + geom_ribbon(aes(ymin = -2 * s, ymax = 2 * s), fill = "#fde3d5") + geom_ribbon(aes(ymin = -2 * sd_zufall, ymax = 2 * sd_zufall), fill = "#c9e0fb") + geom_hline(yintercept = 0, colour = mut, linewidth = .3) + geom_point(size = 1.3, colour = ink) +
   facet_wrap(~h, scales = "free_y") + labs(x = "Stichtag", y = "Ist minus Best Estimate, Mio.") + th, 2.4)
