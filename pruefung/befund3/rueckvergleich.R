# Rückvergleich: hält der Rest von 10 % ohne die zehn einflussreichsten Schäden?
source("analyse/daten.R"); eins <- structure(rep(1,250), wachstum1=1)
ganz <- as.data.frame(prepare_data(claims_data_xmpl, indices_xmpl, SCHWELLE, F0, L0, 3, RC, pool_of_annuities_xmpl))
Z <- list(); r <- NULL
for (y in 1998:2018) { d <- claims_data_xmpl[claims_data_xmpl$Calendar_year<=y,]; e <- as.data.frame(prepare_data(d, indices_xmpl, SCHWELLE, F0, y, 3, RC, pool_of_annuities_xmpl)); o <- generate_claims_list(e,F0,y)
 s <- schaetzfehler(e,o,5,max(F0,y-9):y,ST,ET,eins,horizont=5,einzeln=TRUE); a <- ganz[ganz$Claim_id%in%o$Claim_id&ganz$Calendar_year>y&ganz$Calendar_year<=y+5,]
 z <- tapply(a$Ind_cl_payment_cal,factor(a$Claim_id,o$Claim_id),sum); z[is.na(z)] <- 0
 Z[[as.character(y)]] <- data.frame(y=y,id=o$Claim_id,ist=c(z),be=s$einzel$be,var=s$einzel$var); r <- rbind(r,data.frame(y=y,vs=s$var_schaetz)) }
A <- do.call(rbind,Z); f <- function(A) { b <- rowsum(A[c("ist","be","var")],A$y); er <- b$ist-b$be; c(quote=sum(b$ist)/sum(b$be), rest=sqrt(max(0,mean(er^2)-mean(b$var+r$vs)))/mean(b$be), rms=sqrt(mean(er^2/(b$var+r$vs))), streuung_quote=sd(b$ist/b$be), min=min(b$ist/b$be), max=max(b$ist/b$be)) }
cat("alle\n"); print(f(A)); k <- tapply(A$ist-A$be,A$id,sum); k <- names(sort(-abs(k)))[1:10]; cat("ohne die zehn mit größter Abweichung über alle Stichtage\n"); print(f(A[!A$id%in%k,]))
kn <- names(sort(tapply(A$ist-A$be,A$id,sum)))[1:10]; cat("ohne die zehn am stärksten überschätzten\n"); print(f(A[!A$id%in%kn,])); kp <- names(sort(-tapply(A$ist-A$be,A$id,sum)))[1:10]; cat("ohne die zehn am stärksten unterschätzten\n"); print(f(A[!A$id%in%kp,]))
