# Collisioni nell'assegnazione casuale di identificatori con un numero limitato di tentativi

Prova di laboratorio per l'insegnamento [Fondamenti di statistica e calcolo numerico](https://www.uniroma5.it/insegnamenti/0092512MAT09XMAT08) (12 CFU) del corso di laurea in Ingegneria Biomedica (L-9), Università Telematica San Raffaele Roma.

- Docente: Prof.ssa Isabella Furci
- Studente: Lorenzo Novara
- Appello previsto: 8 gennaio 2027

La relazione è in [`Elaborato/Relazione.pdf`](Elaborato/Relazione.pdf).

## Argomento

Un sistema assegna a ogni richiesta un identificatore (ID) estratto a caso tra $M$ possibili, di cui $k$ sono già in uso. Se l'ID estratto è già in uso si ha una collisione e si ritenta, fino a un massimo di $n$ tentativi: dopo $n$ collisioni consecutive la richiesta fallisce.

L'elaborato ricava i risultati teorici del modello e li verifica con una simulazione:

- la probabilità di collisione in un tentativo è $p = k/M$ e la probabilità che una richiesta fallisca è $q = p^n$;
- il numero $T$ di richieste fino al primo fallimento ha distribuzione geometrica di parametro $q$;
- la relazione $\ln q = n \ln k - n \ln M$ è lineare in $\ln k$ con pendenza $n$, e viene verificata con una regressione lineare.

La simulazione è scritta in MATLAB, l'analisi statistica in R.

## Contenuto del repository

| Percorso | Contenuto |
| --- | --- |
| `Elaborato/Relazione.pdf` | Relazione |
| `Elaborato/Relazione.tex` | Sorgente LaTeX della relazione |
| `Elaborato/codice/simula_richieste.m` | Funzione MATLAB che simula le richieste con un ciclo: è la versione usata per i risultati |
| `Elaborato/codice/simula_richieste_vett.m` | Versione vettorizzata, usata solo nei test e nel confronto dei tempi |
| `Elaborato/codice/main_simulazione.m` | Esegue le simulazioni e scrive i due file CSV dei risultati |
| `Elaborato/codice/test_simulazione.m` | Test di correttezza e misura dei tempi di esecuzione |
| `Elaborato/codice/analisi.R` | Analisi statistica, regressione lineare e figure |
| `Elaborato/dati/` | File CSV prodotti dagli script MATLAB, descritti nella sezione seguente |
| `Elaborato/fig_geometrica.pdf`, `Elaborato/fig_regressione.pdf` | Figure della relazione, prodotte da `analisi.R` |
| `Elaborato/Screenshots/` | Schermate dell'esecuzione degli script in MATLAB, R e RStudio |
| `Elaborato/Elaborato.Rproj` | Progetto RStudio |

Ingressi e uscite di ogni script sono descritti nei commenti iniziali dei file e nella tabella 1 della relazione.

## File dei risultati

Tutte le simulazioni usano $M = 1000$ identificatori e $N = 10^6$ richieste per configurazione.

**`riepilogo.csv`** contiene una riga per ognuna delle 16 configurazioni, con $k$ = 10, 20, 50, 100, 200, 300, 400, 500 e $n$ = 2, 3.

| Colonna | Significato |
| --- | --- |
| `M` | numero di ID possibili |
| `k` | numero di ID già in uso |
| `n` | numero massimo di tentativi per richiesta |
| `N` | numero di richieste simulate |
| `tentativi` | totale dei tentativi effettuati dalle `N` richieste |
| `collisioni` | totale delle collisioni |
| `fallimenti` | numero di richieste fallite |

**`richieste_k300_n3.csv`** contiene una riga per ogni richiesta della configurazione $k = 300$, $n = 3$, nell'ordine in cui le richieste sono state simulate (un milione di righe, circa 4 MB). Serve a studiare la distribuzione di $T$.

| Colonna | Significato |
| --- | --- |
| `tentativi` | numero di tentativi effettuati dalla richiesta |
| `esito` | 1 se la richiesta è fallita, 0 se è riuscita |

**`tempi.csv`** contiene i tempi di esecuzione delle due versioni della simulazione, in secondi, per $N = 10^4$, $10^5$ e $10^6$ richieste con $k = 300$ e $n = 3$. Ogni tempo è il minimo su tre ripetizioni.

| Colonna | Significato |
| --- | --- |
| `N` | numero di richieste simulate |
| `ciclo` | tempo di `simula_richieste.m` |
| `vettorizzata` | tempo di `simula_richieste_vett.m` |

## Come riprodurre i risultati

I risultati sono stati ottenuti con MATLAB R2026b e R 4.6.2 su un AMD Ryzen 5 5600X. Gli script non richiedono toolbox di MATLAB né pacchetti aggiuntivi di R. Gli script MATLAB e lo script R vanno eseguiti dalla cartella `Elaborato/codice`, perché usano percorsi relativi.

1. **Simulazione.** In MATLAB:

   ```matlab
   main_simulazione
   ```

   Riscrive `riepilogo.csv` e `richieste_k300_n3.csv` in `Elaborato/dati`. Il seme è fissato con `rng(0, 'twister')`: con MATLAB R2026b i due file rigenerati sono identici a quelli del repository.

2. **Test e tempi.** In MATLAB:

   ```matlab
   test_simulazione
   ```

   Verifica i casi limite e la riproducibilità, confronta le due versioni della simulazione e riscrive `tempi.csv`. I tempi dipendono dal calcolatore, quindi questo file cambia a ogni esecuzione.

3. **Analisi.** Da riga di comando:

   ```
   Rscript analisi.R
   ```

   Legge i due file CSV della simulazione, stampa a video le tabelle riportate nella relazione e rigenera le due figure in `Elaborato`.

4. **Relazione.** Dalla cartella `Elaborato`:

   ```
   latexmk -pdf Relazione.tex
   ```

## Uso di strumenti di intelligenza artificiale

L'uso di strumenti di intelligenza artificiale è dichiarato nell'ultima sezione della relazione.
