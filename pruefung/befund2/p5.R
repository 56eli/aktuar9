# Satz 4 (Inflation) und Satz 2 (Kette) gegen Simulation, neue Seeds
source("R/komponenten.R"); set.seed(77); c0<-c(9,8,7,6,5,4,3,2,1,1); G<-index_pfade(4e5,10,.82,.0112,.0076)
cat("E G",range(colMeans(G)),"SD Formel",inflation_sd(c0,.82,.0112,.0076),"Simulation",sd(G%*%c0),"\n")
X<-matrix(rgamma(4e6,4,4),4e5)*rep(c0,each=4e5);V<-index_varianz(10,.82,.0112,TRUE,.0076)
cat("mit Zufall: Satz",sqrt(sum(outer(c0,c0)*(exp(V)-1))+sum(c0^2/4*exp(diag(V)))),"quadratisch",sqrt(inflation_sd(c0,.82,.0112,.0076)^2+sum(c0^2/4)),"Simulation",sd(rowSums(X*G)),"\n")
