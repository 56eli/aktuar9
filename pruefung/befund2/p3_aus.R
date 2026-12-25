x<-do.call(rbind,lapply(list.files(commandArgs(TRUE)[1],"^p3_",full.names=TRUE),read.csv));Q<-c(.9,.95,.99,.995);q2<-function(...)sqrt(Reduce(`+`,lapply(list(...),`^`,2)))
x$wahr<-x$w_gross+x$w_sonder+x$w_basis
qu<-function(be,s,q){v<-log(1+(s/be)^2);be*exp(qnorm(q)*sqrt(v)-v/2)}
V<-with(x,{b<-gross+sonder+basis;bf<-flach_gross+sonder+basis;br<-gross+sonder+basis_real;s<-q2(zuf,schaetz,sonder_sd,basis_se,inf)
list(formel=list(b,s),ohne_schaetz=list(b,q2(zuf,sonder_sd,basis_se,inf)),mack_infl=list(b,q2(mack_vk*b,inf)),
 mehr_kal10=list(b,q2(s,.1*gross)),flach=list(bf,q2(flach_zuf,flach_schaetz,flach_sonder_sd,basis_se,flach_inf)),basis_real=list(br,q2(zuf,schaetz,sonder_sd,basis_real_se,inf_real)))})
pin<-lapply(V,function(v)rowMeans(sapply(Q,function(q){z<-qu(v[[1]],v[[2]],q);(x$wahr-z)*(q-(x$wahr<z))})))
aus<-function(i,titel){cat("\n",titel,"n =",sum(i),"\n");for(n in names(V)){v<-V[[n]];d<-(pin[[n]]-pin$formel)[i];e<-(x$wahr-v[[1]])[i]
 cat(sprintf("%-13s BE %6.1f Fehler Mittel %5.1f RMS %5.1f vorhergesagt %5.1f | ueber 95: %5.1f  99,5: %4.1f | Mehrverlust %6.1f%% (%.1f)\n",n,mean(v[[1]][i]),mean(e),sqrt(mean(e^2)),sqrt(mean(v[[2]][i]^2)),100*mean(x$wahr[i]>qu(v[[1]],v[[2]],.95)[i]),100*mean(x$wahr[i]>qu(v[[1]],v[[2]],.995)[i]),100*mean(d)/mean(pin$formel[i]),mean(d)/sd(d)*sqrt(sum(i))))}}
for(w in unique(x$welt)){i<-x$welt==w;aus(i,w);b<-x[i,];cat(sprintf("   Basis: Verzerrung nominal %.1f real %.1f, RMS %.1f / %.1f, Mack-SE %.1f / %.1f\n",mean(b$w_basis-b$basis),mean(b$w_basis-b$basis_real),sqrt(mean((b$w_basis-b$basis)^2)),sqrt(mean((b$w_basis-b$basis_real)^2)),sqrt(mean(b$basis_se^2)),sqrt(mean(b$basis_real_se^2))))
 aus(i&x$letzte-x$mu>.02,paste(w,"und letzter Wert > 2 Punkte ueber dem Mittel"))}
