function [tentativi, esito] = simula_richieste(M, k, n, N)
% SIMULA_RICHIESTE  Simula N richieste di assegnazione di un identificatore.
%
% Modello: su M identificatori possibili, quelli gia' in uso sono 1, ..., k.
% Ogni tentativo estrae un identificatore uniforme in 1, ..., M:
%   - se e' gia' in uso (id <= k) si ha una COLLISIONE e si ritenta;
%   - se e' libero (id > k) la richiesta termina con successo.
% Dopo n collisioni consecutive la richiesta e' un FALLIMENTO.
%
% Ingressi:
%   M  numero di identificatori possibili
%   k  numero di identificatori gia' in uso (costante)
%   n  numero massimo di tentativi per richiesta
%   N  numero di richieste da simulare
%
% Uscite:
%   tentativi  vettore N x 1: numero di tentativi effettuati da ogni richiesta
%   esito      vettore N x 1: 1 se la richiesta e' fallita, 0 se e' riuscita
%
% Implementazione propria. Unica funzione di libreria usata: randi.

tentativi = zeros(N, 1);
esito = zeros(N, 1);

for i = 1:N
    t = 0;
    fallita = 1;
    while t < n
        t = t + 1;
        id = randi(M);
        if id > k          % identificatore libero: la richiesta riesce
            fallita = 0;
            break;
        end
    end
    tentativi(i) = t;      % numero di tentativi effettuati
    esito(i) = fallita;    % 1 = fallimento, 0 = successo
end

end
