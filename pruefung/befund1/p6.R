# Zehn einflussreichste weglassen: bestraft das auch das RICHTIGE Quantil? Wahrheit lognormal, VK 15 %, richtig = wahres Quantil
Q<-c(.9,.95,.99,.995); s<-sqrt(log(1+.15^2)); set.seed(60001)
pin<-function(y,z,j) rowMeans(sapply(j,function(k)(y-z[k])*(Q[k]-(y<z[k]))))
lauf<-function(f,j){ zr<-exp(qnorm(Q)*s-s^2/2); zf<-exp(qnorm(Q)*s*f-(s*f)^2/2)      # f: Faktor auf die Streuung des falschen Verfahrens
  r<-replicate(400,{y<-exp(rnorm(1000)*s-s^2/2); a<-pin(y,zr,j); d<-pin(y,zf,j)-a; o<-order(-abs(d))[1:10]; c(100*mean(d)/mean(a),100*mean(d[-o])/mean(a[-o]))})
  c(voll=mean(r[1,]),ohne10=mean(r[2,]),anteil_vorzeichen_falsch=mean(r[2,]<0)) }
for(j in list(3:4,1:4)) for(f in c(.9,.8,.6,.45)) cat(length(j),"Quantile, falsche Streuung x",f,":",round(lauf(f,j),2),"\n")
