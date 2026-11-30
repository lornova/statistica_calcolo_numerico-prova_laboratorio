function [tentativi, esito] = simula_richieste_vett(M, k, n, N)
% SIMULA_RICHIESTE_VETT  Versione vettorizzata di simula_richieste.
%
% Stessi ingressi e stesse uscite di simula_richieste.
%
% Differenza: estrae subito tutti gli n tentativi di ogni richiesta, anche
% quelli che la versione con ciclo non effettuerebbe. I due metodi sono
% statisticamente equivalenti ma, a parita' di seme, consumano una quantita'
% diversa di numeri casuali e quindi NON producono gli stessi vettori.
%
% Implementazione propria. Unica funzione di libreria casuale usata: randi.

collisione = randi(M, N, n) <= k;          % matrice N x n di valori logici

esito = double(all(collisione, 2));        % fallita se tutte le n collidono

% indice del primo tentativo libero in ogni riga
[trovato, primo] = max(~collisione, [], 2);
tentativi = primo;
tentativi(trovato == 0) = n;               % richieste fallite: n tentativi

end
