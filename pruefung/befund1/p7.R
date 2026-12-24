# reserverisiko(): Spätschäden zahlen länger als alle anderen Teile. Aufruf aus dem Repo-Verzeichnis
for (f in list.files("R", full.names = TRUE)) source(f)
f <- function(t) tryCatch({ y <- reserverisiko(matrix(10, 10, 3), matrix(2, 10, t), 100, 0, rbind(c(1, 1, 1)), 0, c(4, 2, 0), 0, list(phi = .8, sigma = 0, se_mu = 0)); round(mean(y$gesamt), 1) }, error = conditionMessage)
cat("Spätschäden 3 Jahre:", f(3), "\nSpätschäden 5 Jahre:", f(5), "\n")
