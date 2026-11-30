# ANALISI.R  Analisi statistica dei risultati della simulazione MATLAB.
#
# Va eseguito dalla cartella codice.
#
# Ingressi (file prodotti da main_simulazione.m, nella cartella ../dati):
#   riepilogo.csv          totali di tentativi, collisioni e fallimenti
#                          per ogni coppia (k, n)
#   richieste_k300_n3.csv  tentativi ed esito di ogni singola richiesta
#                          per la configurazione k = 300, n = 3
#
# Uscite:
#   a video: le tabelle riportate nella relazione
#   nella cartella della relazione (..):
#   fig_geometrica.pdf   distribuzione empirica di T e geometrica teorica
#   fig_regressione.pdf  regressione di log(q) su log(k)

# ---------------------------------------------------------------------------
# Implementazioni proprie (a fini didattici)
# ---------------------------------------------------------------------------

# Retta di regressione y = alfa + beta x: e' la soluzione del problema di
# minimizzazione non vincolata della somma dei quadrati degli scarti,
#   f(alfa, beta) = sum((y - alfa - beta x)^2),
# ottenuta annullando le due derivate parziali.
# Ingressi: vettori x, y della stessa lunghezza. Uscita: c(alfa, beta).
retta_regressione <- function(x, y) {
  xm <- mean(x)
  ym <- mean(y)
  beta <- sum((x - xm) * (y - ym)) / sum((x - xm)^2)
  alfa <- ym - beta * xm
  c(alfa, beta)
}

# Coefficiente di determinazione R^2 della retta y = alfa + beta x:
# quota della variabilita' di y spiegata dalla retta.
# Ingressi: vettori x, y e i coefficienti c(alfa, beta). Uscita: R^2.
coefficiente_determinazione <- function(x, y, coeff) {
  residui <- y - (coeff[1] + coeff[2] * x)
  1 - sum(residui^2) / sum((y - mean(y))^2)
}

# Funzione di probabilita' geometrica: P(T = t) = (1 - q)^(t - 1) q.
pmf_geometrica <- function(t, q) (1 - q)^(t - 1) * q

# Mediana della geometrica: il piu' piccolo t con P(T <= t) >= 1/2.
# La formula logaritmica vale per 0 < q < 1. I casi limite sono trattati a
# parte: con q = 0 il fallimento non arriva mai (Inf), con q = 1 si ha T = 1.
# log1p(-q) calcola log(1 - q) senza perdere precisione quando q e' molto
# piccolo, dove la sottrazione 1 - q verrebbe arrotondata a 1.
mediana_geometrica <- function(q) {
  if (q <= 0) return(Inf)
  if (q >= 1) return(1)
  ceiling(log(2) / (-log1p(-q)))
}

# ---------------------------------------------------------------------------
# Esperimento 1: frequenze di collisioni e fallimenti
# ---------------------------------------------------------------------------
cartella_dati <- file.path("..", "dati")   # file CSV della simulazione
cartella_figure <- ".."                    # cartella di Relazione.tex

r <- read.csv(file.path(cartella_dati, "riepilogo.csv"))
r$p <- r$k / r$M                          # probabilita' di collisione
r$q <- r$p^r$n                            # probabilita' di fallimento
r$freq_coll <- r$collisioni / r$tentativi # collisioni su tentativi
r$freq_fall <- r$fallimenti / r$N         # fallimenti su richieste
r$err_rel <- abs(r$freq_fall - r$q) / r$q # errore relativo sulla stima di q
r$err_atteso <- sqrt((1 - r$q) / (r$N * r$q))  # scarto relativo atteso

cat("\n== Esperimento 1 ==\n")
print(r[, c("n", "k", "p", "freq_coll", "q", "freq_fall",
            "fallimenti", "err_rel", "err_atteso")], digits = 4)

# ---------------------------------------------------------------------------
# Esperimento 2: numero T di richieste fino al primo fallimento
# ---------------------------------------------------------------------------
d <- read.csv(file.path(cartella_dati, "richieste_k300_n3.csv"))
q2 <- (300 / 1000)^3

posizioni <- which(d$esito == 1)          # indici delle richieste fallite
# Osservazioni di T: attesa del primo fallimento (dall'inizio) e differenze
# tra fallimenti consecutivi. Le richieste dopo l'ultimo fallimento formano un
# intervallo incompleto e restano escluse.
tempi <- diff(c(0, posizioni))

cat("\n== Esperimento 2 ==\n")
cat("campioni di T:   ", length(tempi), "\n")
cat("media empirica:  ", mean(tempi), "  teorica 1/q:", 1 / q2, "\n")
cat("mediana empirica:", median(tempi), "  teorica:", mediana_geometrica(q2),
    "  approssimazione ln(2)/q:", log(2) / q2, "\n")

tmax <- 150
freq_emp <- tabulate(tempi, nbins = tmax) / length(tempi)
cat("massimo scarto tra frequenze e probabilita' (t <= 150):",
    max(abs(freq_emp - pmf_geometrica(1:tmax, q2))), "\n")

pdf(file.path(cartella_figure, "fig_geometrica.pdf"), width = 6.2, height = 3.1, pointsize = 9)
par(mar = c(4, 5, 0.5, 0.5), las = 1)
plot(1:tmax, freq_emp, type = "h", col = "grey60", lwd = 1.5,
     xlab = "t (richieste fino al primo fallimento)", ylab = "")
title(ylab = "frequenza relativa", line = 3.8)
lines(1:tmax, pmf_geometrica(1:tmax, q2), lwd = 1.8)
abline(v = mean(tempi), lty = 2)
abline(v = median(tempi), lty = 3)
legend("topright", bty = "n",
       legend = c("frequenze osservate", "geometrica teorica",
                  "media empirica", "mediana empirica"),
       col = c("grey60", "black", "black", "black"),
       lty = c(1, 1, 2, 3), lwd = c(1.5, 1.8, 1, 1))
dev.off()

# ---------------------------------------------------------------------------
# Esperimento 3: regressione lineare di log(q) su log(k)
# ---------------------------------------------------------------------------
soglia <- 100    # fallimenti minimi perche' un punto sia ritenuto affidabile

cat("\n== Esperimento 3 ==\n")
pdf(file.path(cartella_figure, "fig_regressione.pdf"), width = 6.2, height = 3.3, pointsize = 9)
par(mar = c(4, 5, 0.5, 0.5), las = 1)
plot(NA, xlim = range(log(r$k)), ylim = c(-16.5, 0),
     xlab = "log k", ylab = "")
title(ylab = "log della frequenza dei fallimenti", line = 3.2)

for (n in sort(unique(r$n))) {
  s <- r[r$n == n & r$fallimenti > 0, ]   # log(0) non e' definito
  x <- log(s$k)
  y <- log(s$freq_fall)
  affidabile <- s$fallimenti >= soglia

  stima <- retta_regressione(x[affidabile], y[affidabile])
  stima_tutti <- retta_regressione(x, y)
  modello <- lm(y[affidabile] ~ x[affidabile])   # solo come riferimento
  libreria <- coef(modello)
  r2 <- coefficiente_determinazione(x[affidabile], y[affidabile], stima)
  r2_tutti <- coefficiente_determinazione(x, y, stima_tutti)

  cat("n =", n, "\n")
  cat("  punti affidabili:", sum(affidabile), "su", nrow(s), "\n")
  cat("  pendenza:   ", stima[2], " (teorica", n, ")\n")
  cat("  intercetta: ", stima[1], " (teorica", -n * log(1000), ")\n")
  cat("  con tutti i punti: pendenza", stima_tutti[2],
      " intercetta", stima_tutti[1], "\n")
  cat("  R^2:", format(r2, digits = 6), " con tutti i punti:",
      format(r2_tutti, digits = 6), "\n")
  cat("  differenza di R^2 rispetto a lm():",
      abs(r2 - summary(modello)$r.squared), "\n")
  cat("  differenza massima rispetto a lm():",
      max(abs(stima - libreria)), "\n")

  # barre di errore: circa due scarti, 2 / sqrt(numero di fallimenti)
  semi <- 2 / sqrt(s$fallimenti)
  segments(x, y - semi, x, y + semi, col = "grey50")
  points(x, y, pch = ifelse(affidabile, 19, 1))
  abline(a = stima[1], b = stima[2], lwd = 1.5)
  abline(a = -n * log(1000), b = n, lty = 2, col = "grey40")
  text(log(60), stima[1] + stima[2] * log(60) + 1.2, paste("n =", n))
}
legend("bottomright", bty = "n",
       legend = c("punto affidabile (almeno 100 fallimenti)",
                  "punto non affidabile", "retta di regressione",
                  "retta teorica"),
       pch = c(19, 1, NA, NA), lty = c(NA, NA, 1, 2),
       col = c("black", "black", "black", "grey40"), lwd = c(NA, NA, 1.5, 1))
dev.off()
