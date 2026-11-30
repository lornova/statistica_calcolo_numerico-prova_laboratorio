% MAIN_SIMULAZIONE  Esegue le simulazioni e salva i risultati in formato CSV.
%
% Ingressi: nessuno (i parametri sono fissati qui sotto).
%
% Va eseguito dalla cartella codice.
%
% Uscite (file nella cartella ../dati):
%   riepilogo.csv          una riga per ogni coppia (k, n) con le colonne
%                          M, k, n, N, tentativi, collisioni, fallimenti
%                          (totali sulle N richieste)
%   richieste_k300_n3.csv  una riga per ogni richiesta della configurazione
%                          k = 300, n = 3, con le colonne tentativi, esito
%                          (esito = 1 se la richiesta e' fallita, 0 altrimenti)

rng(0, 'twister');                 % seme fissato: risultati riproducibili

M = 1000;                          % identificatori possibili
N = 1e6;                           % richieste per ogni configurazione
valori_k = [10 20 50 100 200 300 400 500];
valori_n = [3 2];

cartella_dati = fullfile('..', 'dati');   % dove salvare i file CSV
if ~exist(cartella_dati, 'dir')
    mkdir(cartella_dati);
end

fid = fopen(fullfile(cartella_dati, 'riepilogo.csv'), 'w');
fprintf(fid, 'M,k,n,N,tentativi,collisioni,fallimenti\n');

for n = valori_n
    for k = valori_k
        [tentativi, esito] = simula_richieste(M, k, n, N);

        tot_tentativi = sum(tentativi);
        fallimenti = sum(esito);
        % ogni richiesta riuscita contiene esattamente un tentativo senza
        % collisione; tutti gli altri tentativi sono collisioni
        collisioni = tot_tentativi - (N - fallimenti);

        fprintf(fid, '%d,%d,%d,%d,%d,%d,%d\n', ...
                M, k, n, N, tot_tentativi, collisioni, fallimenti);
        fprintf('n = %d, k = %3d: %7d collisioni, %6d fallimenti\n', ...
                n, k, collisioni, fallimenti);

        if k == 300 && n == 3
            fid2 = fopen(fullfile(cartella_dati, 'richieste_k300_n3.csv'), 'w');
            fprintf(fid2, 'tentativi,esito\n');
            fprintf(fid2, '%d,%d\n', [tentativi esito]');
            fclose(fid2);
        end
    end
end

fclose(fid);
