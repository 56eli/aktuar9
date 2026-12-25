# Gepoolte Überschreitung des Formelwegs, Standardfehler nach Startwert geclustert (gleicher Startwert = gleicher Indexverlauf in mehreren Welten)
x <- do.call(rbind, lapply(list.files(commandArgs(TRUE)[1], "^sim_.*csv$", full.names=TRUE), read.csv)); x <- x[x$welt!="schub",]; x <- x[!duplicated(x[c("welt","seed")]),]
x$be <- with(x,be_bekannt+be_spaet+be_sonder+be_basis_index); x$w <- with(x,wahr_bekannt+wahr_spaet+wahr_sonder+wahr_basis); s <- with(x,sqrt(sd_bekannt^2+sd_spaet^2+sd_sonder^2+sd_basis_index^2+sd_schaetz^2+sd_inflation_index^2)); v <- log(1+(s/x$be)^2)
f <- function(i,p) { u <- (x$w>x$be*exp(qnorm(p)*sqrt(v)-v/2))[i]; g <- rowsum(cbind(u-mean(u)),x$seed[i]); c(p=p,n=length(u),startwerte=nrow(g),prozent=100*mean(u),se=100*sqrt(sum(g^2))/length(u)) }
cat("sieben Welten\n"); print(round(t(sapply(c(.9,.95,.99,.995),f,i=rep(TRUE,nrow(x)))),3))
for (w in list("alle","ohne ruhig, sprung")) { j <- x$letzte-x$mu>.02 & (w=="alle" | !x$welt%in%c("ruhig","sprung")); cat("letzter Wert > 2 Punkte über dem Mittel:",w,"\n"); print(round(t(sapply(c(.9,.95,.99,.995),f,i=j)),3)) }
k <- x[x$welt %in% c("kette","klein"),]; k <- merge(k[k$welt=="kette",c("seed","letzte","mu")],k[k$welt=="klein",c("seed","letzte","mu")],by="seed"); cat("gleicher letzter Indexwert in kette und klein:",mean(k$letzte.x==k$letzte.y),"\n")
