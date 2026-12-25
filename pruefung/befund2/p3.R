# Bestände mit neuen Seeds: Plan wie im Paper-Beispiel flach statt nach dem AR(1)-Modell; Basisschäden mit indexbereinigtem Mack;
# neue Welten sprung (Inflationsregime) und kalender (gemeinsame reale Schwankung aller Großschäden, sichtbar in der Vergangenheit)
# Aufruf aus dem Repo: Rscript p3.R <Welt> <Seed> <Anzahl> <Zielordner>
source("analyse/daten.R"); t<-readLines("analyse/welten.R")
er<-function(alt,neu){i<-grep(alt,t,fixed=TRUE);stopifnot(length(i)==1);t[i]<<-sub(alt,neu,t[i],fixed=TRUE)}
er("infl <- ar_pfad(length(jahre), W$sigma); echt","infl <- if (W$name=='sprung') regime(length(jahre)) else ar_pfad(length(jahre), W$sigma); echt")
er("names(mehr) <- jahre","names(mehr) <- jahre; gem <- rep(1,length(jahre)); if (W$name=='kalender') gem <- exp(cumsum(rnorm(length(jahre),0,.03))); names(gem) <- jahre; gem <- gem/gem['0']")
er("nom <- S$Z * (echt * mehr)[as.character(cal)]","nom <- S$Z * (echt * mehr * gem)[as.character(cal)]")
er("Ind_cl_payment_cal = S$Z[m])","Ind_cl_payment_cal = S$Z[m] * gem[as.character(cal[m])])")
er("echt = echt * mehr, zeilen","echt = echt * mehr * gem, zeilen")
regime<-function(n){h<-numeric(n);z<-runif(1)<2/7;for(i in 1:n){z<-if(z)runif(1)>.1 else runif(1)<.04;h[i]<-z};a<-numeric(n);x<-0;for(i in 1:n)a[i]<-x<-.5*x+rnorm(1,0,.008);.02+.035*h+a}
eval(parse(text=t),globalenv())
a<-commandArgs(TRUE);s0<-as.integer(a[2]);W<-welt(if(a[1]%in%WELTEN)a[1] else "kette",vorlage_beispiel(lage()));W$name<-a[1]
JW<- -9:0;vol<-setNames(rep(1,35),-34:0);WV<-lage()$ecd;for(j in 1:5)WV[[paste0("New_annuity_",j)]]<-NULL
kum<-function(M)t(apply(M,1,cumsum));T<-100;L<-function(x)c(x,rep(0,T))[1:T]
strom<-function(m){D<-m$ultimate;k<-c(1/rev(cumprod(rev(m$faktoren))),1);q<-diff(c(0,k));o<-outer(1:35,1:35,function(i,j)D[i]*q[j]);t<-row(o)+col(o)-36;L(c(tapply(o[t>0],t[t>0],sum)))}
ein<-function(seed){set.seed(seed);b<-bestand(W,RC);im<-if(sd(b$infl)>0)index_modell(b$infl) else list(phi=0,sigma=0,mu=MU,se_mu=0,letzte=MU);im$phi<-min(.99,max(0,im$phi))
 v<-schaetzfehler(WV,b$sonder,5,JP,ST,ET,structure(cumprod(rep(1+MU,110)),wachstum1=1+MU),einzeln=TRUE)$einzel$be;sbe<-v*b$faktor*b$fehler;swahr<-sum(b$faktor*b$SZ%*%b$echt[as.character(1:50)])
 B0<-ifelse(is.na(b$B),0,b$B);mb<-mack(kum(B0));mg<-mack(kum(B0+dreieck_gross(b)));zb<-strom(mb)
 hi<-cumprod(1+b$infl)/prod(1+b$infl);hi<-tail(hi,35);cal<-pmin(row(B0)+col(B0)-1,35);mr<-mack(kum(B0/hi[cal]));zr<-strom(mr)
 f<-function(plan){tf<-c(cumprod(1+b$infl)/prod(1+b$infl),cumprod(1+plan));names(tf)<-c(-59:0,1:110);ix<-structure(unname(tf[as.character(1:110)]),wachstum1=unname(tf["1"]))
  sp<-spaetschaeden(b$offen,b$h,vol,JW,tf,0);r<-schaetzfehler(b$zeilen,b$offen,5,JW,ST,ET,ix,NULL,NULL,sp);so<-schaetzfehler(b$zeilen,b$sonder,5,JW,ST,ET,ix,einzeln=TRUE);scv<-sonder_vk(b$zeilen,b$sonder,5,JW,ST,ET,ix)$vk
  g<-L(r$zahlungen)+L(r$zahlungen_spaet);zs<-(if(sum(so$zahlungen)>0)so$zahlungen/sum(so$zahlungen) else r$zahlungen/sum(r$zahlungen))*sum(sbe);inf<-function(x)inflation_sd(x,im$phi,im$sigma,im$se_mu)
  zi<-zr*cumprod(1+plan)[1:T];c(gross=r$be+r$be_spaet,zuf=sqrt(r$var_zufall+r$var_spaet),schaetz=sqrt(r$var_schaetz),sonder_sd=sqrt(sum((sbe*scv)^2)),inf=inf(g+L(zs)+zb),basis_real=sum(zi),basis_real_se=mr$gesamt[["se"]]/mr$gesamt[["reserve"]]*sum(zi),inf_real=inf(g+L(zs)+zi))}
 m<-f(im$mu+im$phi^(1:110)*(im$letzte-im$mu));e<-f(rep(im$mu,110));names(e)<-paste0("flach_",names(e))
 c(seed=seed,c(m,e,sonder=sum(sbe),basis=mb$gesamt[["reserve"]],basis_se=mb$gesamt[["se"]],mack_vk=1e6*mg$gesamt[["se"]]/mg$gesamt[["reserve"]],w_gross=b$wahr[["bekannt"]]+b$wahr[["spaet"]],w_sonder=swahr,w_basis=b$wahr[["basis"]])/1e6,letzte=im$letzte,mu=im$mu,phi=im$phi)}
x<-do.call(rbind,lapply(s0+seq_len(as.integer(a[3]))-1,ein));write.csv(data.frame(welt=a[1],signif(x,7)),file.path(a[4],sprintf("p3_%s_%d.csv",a[1],s0)),row.names=FALSE)
