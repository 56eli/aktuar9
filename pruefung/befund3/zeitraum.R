# Empfohlener Weg (Plan nach Modell) mit anderen Anpassungszeiträumen; niveau.R bis zur Funktion rechne() unverändert geladen
z <- readLines("analyse/niveau.R"); n <- grep("^flach <- rep", z)-1; eval(parse(text=z[1:n])); B0 <- sum(be0)
h <- x
for (von in c(1960,1970,1980,1985,1989,1995)) for (bis in 2023) { v <- h[names(h)>=von]; im <- index_modell(v); im$phi <- min(.99,max(0,im$phi)); r <- rechne(index_plan(im,250),TRUE); B <- sum(r$be)
 cat(von, sprintf("phi %.2f sigma %.4f mu %.4f se_mu %.4f | BE %.1f sd %.1f | 95: %.1f, über 178: %.1f | 99,5: %.1f, über 178 %.1f | Inflation %.1f%%, Schätz %.1f%%, sd_schaetz %.1f\n", im$phi,im$sigma,im$mu,im$se_mu,B,r$r$sd,r$r$quantile$risiko[2],r$r$quantile$quantil[2]-B0,r$r$quantile$risiko[4],r$r$quantile$quantil[4]-B0,100*r$r$anteil["inflation"],100*r$r$anteil["schaetz"],r$sd[["schaetz"]])) }
print(tail(h,12)); print(indices_xmpl[indices_xmpl$Calendar_year%in%2022:2030,])
