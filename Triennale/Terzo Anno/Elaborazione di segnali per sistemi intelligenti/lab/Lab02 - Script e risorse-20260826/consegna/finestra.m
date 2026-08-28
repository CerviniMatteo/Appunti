function  [x, n] = finestra(a, b, x0, x1)
% FINESTRA Segnale elementare finestra rispetto ad un intervallo di valori 
% e specificando la posizione di inizio e fine della finestra.
%   
% a: istante di inizio
% b: istante di fine
% x0: istante da cui parte la finestra
% x1: istante in cui finisce la finestra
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

% Il segnale assume valori uguali a 1 dall'istante x0 all'istante x1
u = (n >= x0 & n <= x1);
x(u) = 1;

% Come possiamo creare la stessa funzione seguendo la teoria che utilizza
% due segnali di gradino unitario?

end

