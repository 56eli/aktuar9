# Seite 1 aus den Blöcken selbst nachgerechnet; Argument: Ordner der Blöcke
d <- commandArgs(TRUE)[1]; x <- do.call(rbind, lapply(list.files(d, "^sim_.*csv$", full.names = TRUE), read.csv))
W <- c("kette","klein","ruhig","stetig","basis","schub","sprung","kalender"); Q <- c(.9,.95,.99,.995)
wahr <- with(x, wahr_bekannt+wahr_spaet+wahr_sonder+wahr_basis); g <- with(x, be_bekannt+be_spaet); be <- with(x, g+be_sonder+be_basis_index)
q2 <- function(...) sqrt(Reduce(`+`, lapply(list(...), `^`, 2)))
s <- with(x, list(formel=q2(sd_bekannt,sd_spaet,sd_sonder,sd_basis_index,sd_schaetz,sd_inflation_index), mack=q2(sd_mack_index/be_mack_index*be, sd_inflation_index), ohne_schaetz=q2(sd_bekannt,sd_spaet,sd_sonder,sd_basis_index,sd_inflation_index), sicr=q2(sd_bekannt,sd_spaet)))
qu <- function(s, p) { v <- log(1+(s/be)^2); be*exp(qnorm(p)*sqrt(v)-v/2) }
pin <- lapply(s, function(s) rowMeans(sapply(Q, function(p) { z <- qu(s,p); (wahr-z)*(p-(wahr<z)) })))
cat("Überschreitung % (Formelweg | Mack), je 90 95 99 99.5\n")
t <- t(sapply(W, function(w) { i <- x$welt==w; c(n=sum(i), F=sapply(Q, function(p) 100*mean(wahr[i]>qu(s$formel,p)[i])), M=sapply(Q, function(p) 100*mean(wahr[i]>qu(s$mack,p)[i]))) })); print(round(t,1))
i <- x$welt!="schub"; cat("sieben Welten zusammen\n"); print(round(100*sapply(Q,function(p) c(F=mean((wahr>qu(s$formel,p))[i]), M=mean((wahr>qu(s$mack,p))[i]))),2))
cat("letzter Wert >2 Punkte über Mittel, ohne schub\n"); j <- i & x$letzte-x$mu>.02; print(sum(j)); print(round(100*sapply(Q,function(p) mean((wahr>qu(s$formel,p))[j])),1)); print(mean((wahr-be)[j]))
j2 <- i & x$letzte-x$mu>.02 & !x$welt%in%"sprung"; cat("dito ohne sprung", sum(j2), round(100*sapply(Q,function(p) mean((wahr>qu(s$formel,p))[j2])),1),"\n")
cat("Mehrverlust Mack gegen Formel, alle | ohne die 10 Bestände mit größtem |Unterschied|; dann ohne Schätzfehler\n")
print(round(t(sapply(W, function(w) { i <- x$welt==w; o <- function(m) { d <- pin[[m]][i]-pin$formel[i]; b <- pin$formel[i]; k <- order(-abs(d))[1:10]; c(alle=100*mean(d)/mean(b), ohne10=100*mean(d[-k])/mean(b[-k])) }; c(mack=o("mack"), os=o("ohne_schaetz")) })),1))
cat("phi an der Grenze:", tapply(x$phi>=.99|x$phi<=0, x$welt, mean), "\n"); print(tapply(x$phi,x$welt,function(v) round(quantile(v,c(.05,.5,.95)),2)))
# welcher Faktor auf die SD macht 99,5 passend (sieben Welten)?
for (w in c("alle7", W)) { i <- if (w=="alle7") x$welt!="schub" else x$welt==w; v <- log(1+(s$formel/be)^2); z <- ((log(wahr/be)+v/2)/sqrt(v))[i]; cat(w, "empirische z bei 95/99/99.5:", round(quantile(z,Q[2:4]),2), "\n") }
cat("Soll", round(qnorm(Q[2:4]),2), "\n")
cat("Mack gegen Formel: Mehrverlust in %, Vielfaches des Standardfehlers\n"); print(t(sapply(W, function(w) { i <- x$welt==w; d <- pin$mack[i]-pin$formel[i]; round(c(mehr=100*mean(d)/mean(pin$formel[i]), t=mean(d)/sd(d)*sqrt(sum(i))),1) })))
