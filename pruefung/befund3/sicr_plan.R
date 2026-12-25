# unverändertes sicr_series() mit dem empfohlenen Plan gegen large_claims_error(), 150 Läufe
source("analyse/daten.R")
im <- index_modell(indices_xmpl$Index_gross[indices_xmpl$Calendar_year<=2023]); plan <- index_plan(im,250); ind <- indices_xmpl; j <- ind$Calendar_year>2023; ind$Index_gross[j] <- plan[seq_len(sum(j))]; ind$Transition_factor[j] <- TFV[["2023"]]*cumprod(1+ind$Index_gross[j])
g <- lage(); f <- large_claims_error(g$ecd,g$ll,2023,RC,JP,ST,ET,ind,g$h,exposure_xmpl,pool_of_annuities_xmpl,active_annuities_xmpl,age_shift_xmpl,mortality_xmpl)
print(unlist(f[c(1:6)])/1e6)
pools <- generate_pools(g$ecd,RC,JP,ST,ET,-Inf,Inf,pool_of_annuities_xmpl)
a <- suppressWarnings(sicr_series(150,"Gross_sum",FALSE,g$ll,F0,L0,pools,ind,g$h,exposure_xmpl,JP,active_annuities_xmpl,age_shift_xmpl,mortality_xmpl,NULL,seed=4242424,progress=FALSE))
sp <- grepl("^IBNR",dimnames(a)[[1]]); s <- function(i) { x <- apply(a[i,,,drop=FALSE],length(dim(a)),sum); c(m=mean(x),se=sd(x)/sqrt(length(x)),sd=sd(x))/1e6 }
cat("sicr bekannt\n"); print(s(!sp)); cat("sicr spät\n"); print(s(sp)); print(dim(a))
