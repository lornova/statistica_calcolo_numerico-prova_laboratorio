% TEST_SIMULAZIONE  Verifica la correttezza e misura i tempi delle due
% versioni della simulazione.
%
% Ingressi: nessuno.
% Uscite:   messaggi a video; ../dati/tempi.csv con le colonne N, ciclo,
%           vettorizzata
%           (tempi in secondi, minimo su 3 ripetizioni dopo una di avvio).
%
% Va eseguito dalla cartella codice.

M = 1000;

% --- 1. Casi limite, con risultato noto a priori -------------------------
for versione = 1:2
    if versione == 1
        sim = @simula_richieste;
    else
        sim = @simula_richieste_vett;
    end

    % k = 0: nessun identificatore gia' in uso, nessuna collisione
    [t, e] = sim(M, 0, 3, 1000);
    assert(all(t == 1) && all(e == 0));

    % k = M: tutti gia' in uso, ogni richiesta fallisce dopo n tentativi
    [t, e] = sim(M, M, 3, 1000);
    assert(all(t == 3) && all(e == 1));

    % n = 1: un solo tentativo per richiesta, quindi la richiesta fallisce
    % se e solo se l'unico ID estratto e' gia' in uso. Gli esiti attesi sono
    % ricalcolati a parte: si riparte dallo stesso seme e si estraggono di
    % nuovo i 1000 ID, con lo stesso schema di chiamate a randi usato dalla
    % versione in prova (una chiamata per richiesta nel ciclo, una sola
    % chiamata nella versione vettorizzata).
    rng(0, 'twister'); [t, e] = sim(M, 300, 1, 1000);
    rng(0, 'twister');
    if versione == 1
        id = zeros(1000, 1);
        for i = 1:1000
            id(i) = randi(M);
        end
    else
        id = randi(M, 1000, 1);
    end
    assert(all(t == 1));
    assert(isequal(e, double(id <= 300)));

    % riproducibilita': stesso seme, stessi vettori
    rng(0, 'twister'); [t1, e1] = sim(M, 300, 3, 1000);
    rng(0, 'twister'); [t2, e2] = sim(M, 300, 3, 1000);
    assert(isequal(t1, t2) && isequal(e1, e2));
end
disp('Casi limite e riproducibilita'': superati per entrambe le versioni.');

% --- 2. Coerenza tra le due versioni --------------------------------------
% Non possono coincidere elemento per elemento (consumano numeri casuali
% diversi): si confrontano le frequenze dei fallimenti con q = p^n.
rng(0, 'twister');
[~, e_ciclo] = simula_richieste(M, 300, 3, 1e5);
[~, e_vett]  = simula_richieste_vett(M, 300, 3, 1e5);
q = (300 / M)^3;
fprintf('q teorica %.5f, ciclo %.5f, vettorizzata %.5f\n', ...
        q, mean(e_ciclo), mean(e_vett));

% --- 3. Tempi di esecuzione ------------------------------------------------
valori_N = [1e4 1e5 1e6];
cartella_dati = fullfile('..', 'dati');
if ~exist(cartella_dati, 'dir')
    mkdir(cartella_dati);
end
fid = fopen(fullfile(cartella_dati, 'tempi.csv'), 'w');
fprintf(fid, 'N,ciclo,vettorizzata\n');
for N = valori_N
    tc = inf; tv = inf;
    for rip = 0:3
        tic; simula_richieste(M, 300, 3, N);      s1 = toc;
        tic; simula_richieste_vett(M, 300, 3, N); s2 = toc;
        if rip > 0                 % la ripetizione 0 serve solo da avvio
            tc = min(tc, s1);
            tv = min(tv, s2);
        end
    end
    fprintf(fid, '%d,%.4f,%.4f\n', N, tc, tv);
    fprintf('N = %7d: ciclo %8.4f s, vettorizzata %8.4f s\n', N, tc, tv);
end
fclose(fid);
