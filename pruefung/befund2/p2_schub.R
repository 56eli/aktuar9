# Gewinnt in schub jeder Aufschlag? Formelweg mit Streuung mal c, und Quantil 99/99,5 mal Aufschlag des Simulationswegs
E<-"analyse/ergebnisse/";l<-function(m)do.call(rbind,lapply(list.files(paste0(E,"teile"),m,full.names=TRUE),read.csv)); x<-merge(l("^sim_"),l("^weg_")[c("welt","seed","q90","q95","q99","q995")],by=c("welt","seed"))
be<-with(x,be_bekannt+be_spaet+be_sonder+be_basis);w<-with(x,wahr_bekannt+wahr_spaet+wahr_sonder+wahr_basis)
s0<-with(x,sqrt(sd_bekannt^2+sd_spaet^2+sd_sonder^2+sd_basis^2+sd_inflation^2));s<-sqrt(s0^2+x$sd_schaetz^2);Q<-c(.9,.95,.99,.995)
qu<-function(s,q){v<-log(1+(s/be)^2);be*exp(qnorm(q)*sqrt(v)-v/2)};pin<-function(z,q)(w-z)*(q-(w<z));V<-function(s,j=1:4)rowMeans(sapply(Q[j],function(q)pin(qu(s,q),q)))
for(k in c("kette","klein","ruhig","stetig","basis","schub")){i<-x$welt==k;m<-function(a,b)100*(mean(a[i])/mean(b[i])-1)
 c0<-seq(.6,3,.05);g<-sapply(c0,function(c)m(V(s*c),V(s)));up<-c(mean(x$q99[i])/mean(qu(s,.99)[i]),mean(x$q995[i])/mean(qu(s,.995)[i]))
 a<-rowMeans(cbind(pin(qu(s,.99)*up[1],.99),pin(qu(s,.995)*up[2],.995)));b<-rowMeans(cbind(pin(x$q99,.99),pin(x$q995,.995)));f<-mean((s/s0)[i])
 cat(sprintf("%-7s Schätzfehler: Formel ohne ihn, Streuung pauschal mal %.3f: %5.1f%% ggü. Formelweg (ohne ihn %5.1f) | beste Skalierung c=%.2f: %.1f%% | 99/99,5: Weg %.1f%%, Formel mal %.3f/%.3f %.1f%%\n",k,f,m(V(s0*f),V(s)),m(V(s0),V(s)),c0[which.min(g)],min(g),m(b,V(s,3:4)),up[1],up[2],m(a,V(s,3:4))))}
