# Rückvergleich des Inflationsbausteins am echten Index: nur Werte bis zum Stichtag, Zahlungsstrom des Beispiels
suppressMessages(library(sicr)); source("R/komponenten.R"); h <- indices_xmpl[indices_xmpl$Calendar_year<=2023,]; x<-setNames(h$Index_gross,h$Calendar_year)
s <- read.csv("analyse/ergebnisse/stroeme.csv"); 
a <- do.call(rbind, lapply(1980:2018, function(y) { im<-index_modell(x[as.character(1960:y)]); phi<-min(.99,max(0,im$phi)); H<-min(10,2023-y)
  do.call(rbind,lapply(intersect(c(5,10),1:H),function(T){ c0<-rep(1/T,T); wahr<-cumprod(1+x[as.character(y+1:T)]); pm<-cumprod(1+im$mu+phi^(1:T)*(im$letzte-im$mu)); pf<-cumprod(rep(1+im$mu,T))
  sd<-inflation_sd(c0*pm,phi,im$sigma,im$se_mu)/sum(c0*pm); data.frame(y,T,phi=im$phi,mu=im$mu,letzte=im$letzte,sd,z_modell=(sum(c0*wahr)/sum(c0*pm)-1)/sd,z_flach=(sum(c0*wahr)/sum(c0*pf)-1)/sd)}))}))
print(aggregate(cbind(z_modell,z_flach)~T,a,function(z)c(n=length(z),mittel=mean(z),rms=sqrt(mean(z^2)),max=max(z),min=min(z))),digits=3)
print(a[a$y%%5==0,],digits=2,row.names=FALSE)
