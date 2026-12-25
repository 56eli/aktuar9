# sicr liest die letzten 250 Zeilen der Indextabelle: Stichtag 2020 mit und ohne gekürzte Tabelle, 60 Läufe, nur bekannte Schäden ohne Renten
suppressMessages(library(sicr)); for (q in list.files("R",full.names=TRUE)) source(q)
f <- function(L,schw,kl,st,et,jahre,modell,name,kurz=TRUE) { cd <- claims_data_xmpl[claims_data_xmpl$Calendar_year<=L,]
 ecd <- prepare_data(cd,indices_xmpl,schw,1989,L,3,kl,pool_of_annuities_xmpl); li <- generate_claims_list(ecd,1989,L); hi <- generate_history_per_claim(ecd,"Cl_payment_cal",1989,L)+generate_history_per_claim(ecd,"An_payment_cal",1989,L)
 ind <- indices_xmpl; z <- ind$Calendar_year>L; if (modell) { im <- index_modell(ind$Index_gross[!z]); ind$Index_gross[z] <- index_plan(im,sum(z)); ind$Transition_factor[z] <- ind$Transition_factor[ind$Calendar_year==L]*cumprod(1+ind$Index_gross[z]) }
 if (kurz) { ind <- ind[ind$Calendar_year<=L+250,]; attr(ind,"index_year") <- 2022 }; ex <- exposure_xmpl[exposure_xmpl$Origin_year<=L,]; P <- L-jahre+1; g <- large_claims_error(ecd,li,L,kl,P:L,st,et,ind,hi,ex); pa <- generate_pools(ecd,kl,P:L,st,et,-Inf,Inf,pool_of_annuities_xmpl)
 a <- suppressWarnings(sicr_series(60,"Claim_payments",TRUE,li,1989,L,pa,ind,hi,ex,P:L,NULL,age_shift_xmpl,mortality_xmpl,NULL,seed=7,progress=FALSE)); x <- apply(a,3,sum)
 cat(sprintf("%-34s sicr %.2f (SE %.2f) Formel %.2f z %.1f leer %.4f dünn %.3f\n",name,mean(x)/1e6,sd(x)/sqrt(60)/1e6,g$be_bekannt/1e6,(mean(x)-g$be_bekannt)/sd(x)*sqrt(60),g$anteil_leer,g$anteil_duenn)) }
K <- c(1,200001,400001,700001,1400001); k4 <- c(1,250001,600001,1500001)
f(2023,4e5,K,17,50,10,FALSE,"2023 Vignette"); f(2020,4e5,K,17,50,10,FALSE,"2020, Index bis 2273",FALSE); f(2020,4e5,K,17,50,10,FALSE,"2020, Index bis 2270")
f(2020,5e5,k4,15,45,10,TRUE,"2020, andere Einst., bis 2273",FALSE); f(2020,5e5,k4,15,45,10,TRUE,"2020, andere Einst., bis 2270")
