function  [x, n] = rampa(a, b, x0)
% RAMPA Segnale elementare rampa rispetto ad un intervallo di valori e
% specificando la posizione di partenza della rampa.
%   
% a: istante di inizio
% b: istante di fine
% x0: istante di inizio della rampa
% 
% x: ampiezza
% n: vettore di istanti temporali


% Creazione del vettore di istanti temporali (n) in base all'intervallo
% definito dall'utente.
n = a:b;

% Inizializzazione del segnale come vettore di tutti 0. 
% NB: il vettore deve avere le stesse dimensioni di quello degli istanti 
% temporali.
x = zeros(size(n));

% Il segnale assume valore uguala a 1 all'istante x0 e cresce di 1 fino a b
u = find(n == x0);
% Parto da questo valore ed incremento
c = 1;

for i = u:b-1
    x(i) = c;
    c = c + 1;
end

% Come potreste ottenere lo stesso risultato senza ciclo for?

end

