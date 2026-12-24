# Beispiel: (a) Plan flach 3 % gegen Modell, (b) Mack mit Inflation, (c) Basisschäden indexbereinigt, (d) Basis-Rückvergleich
source("analyse/daten.R"); l<-function(n)read.csv(file.path(ERG,n)); b<-l("bausteine.csv");sd0<-setNames(b$sd,b$baustein);be<-l("best_estimate.csv");B<-sum(be$be);i<-l("inflation_annahmen.csv");bm<-l("basis_mack.csv")
R<-function(B,s)reserverisiko_formel(B,s)$quantile$risiko
sh<-i$be_prognose[1]; cat("Risiko 95/99,5 Formelweg",R(B,sd0[1:6])[c(2,4)],"| Modellniveau, Abstand zum Best Estimate mit flachem Plan",(R(B+sh,sd0[1:6]*c(1,1,1,1,1,(B+sh)/B))+sh)[c(2,4)],"\n")
Q<-reserverisiko_formel(B,sd0[1:6])$quantile$quantil[2];s1<-sqrt(sum(sd0[1:6]^2))*(B+sh)/B;v<-log(1+(s1/(B+sh))^2);cat("P(ueber Q95), wenn das Modell stimmt:",1-pnorm((log(Q/(B+sh))+v/2)/sqrt(v)),"\n")
mv<-bm$se[3]/bm$reserve[3];cat("Mack-VK alle Zahlungen",mv,"SD",mv*B,"mit Inflation",sqrt((mv*B)^2+sd0[["inflation"]]^2),"Risiko 95/99,5",R(B,c(mv*B,sd0[["inflation"]]))[c(2,4)],"\n")
# (c) braucht die Dreiecke aus basis_sonder.R
z<-readLines("analyse/basis_sonder.R");eval(parse(text=z[2:11]),globalenv())
P<-as.matrix(sm$small_claims_payments[,H]);tf<-TFV[as.character(F0:L0)]/TFV[as.character(L0)];Pr<-sweep(P,2,tf,"/");Kr<-kum(Pr);mr<-mack(Kr);m0<-mack(kum(P))
D<-mr$ultimate;k<-c(1/rev(cumprod(rev(mr$faktoren))),1);q<-diff(c(0,k));o<-outer(1:35,1:35,function(i,j)D[i]*q[j]);t<-row(o)+col(o)-36;st<-c(tapply(o[t>0],t[t>0],sum))
cat("Basis Zahlungen nominal",m0$gesamt/1e6,"\n real",mr$gesamt/1e6," mit 3 % Plan",sum(st*1.03^seq_along(st))/1e6,"\n")
x<-l("index_modell.csv");cat("Indexmittel 1989-2023",mean(indices_xmpl$Index_gross[indices_xmpl$Calendar_year%in%1989:2023]),"\n")
# (d) Mack auf alle Zahlungen und Basiszahlungen an frueheren Stichtagen, 5 Kalenderjahre voraus, nominal/real
A<-as.matrix(all_claims_paid_xmpl)
bt<-function(M,h=5)do.call(rbind,lapply(2005:(2023-h),function(y){n<-y-1988;Mr<-sweep(M,2,TFV[as.character(1989:2023)]/TFV["2023"],"/");d<-Mr[1:n,1:n];T<-matrix(0,n,n);for(i in 1:n)T[i,1:(n-i+1)]<-d[i,i:n];K<-t(apply(T,1,cumsum));m<-mack(K);D<-m$ultimate;k<-c(1/rev(cumprod(rev(m$faktoren))),1);q<-diff(c(0,k));o<-outer(1:n,1:n,function(i,j)D[i]*q[j]);t<-row(o)+col(o)-n-1
 p<-sum(o[t>0&t<=h]);w<-sum(Mr[1:n,n+1:h]);data.frame(y,p=p/1e6,w=w/1e6,vk=m$gesamt[["se"]]/m$gesamt[["reserve"]])}))
for(nm in c("alle","basis")){a<-bt(if(nm=="alle")A else P);cat(nm,"Ist/Schätzung",sum(a$w)/sum(a$p),"rel. Fehler RMS",sqrt(mean((a$w/a$p-1)^2)),"Mack-VK mittel",mean(a$vk),"z rms",sqrt(mean(((a$w/a$p-1)/a$vk)^2)),"\n");print(a,digits=3,row.names=FALSE)}
