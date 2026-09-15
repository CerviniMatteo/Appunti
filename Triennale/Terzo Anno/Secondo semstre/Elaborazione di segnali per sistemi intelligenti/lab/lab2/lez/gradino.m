function  [x, n] = gradino(a, b, x0)
% GRADINO Segnale elementare gradino rispetto ad un intervallo di valori e
% specificando la posizione di partenza del gradino.
%   
% a: istante di inizio
% b: istante di fine
% x0: istante da cui parte il gradino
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

% Il segnale assume valori uguali a 1 all'istante x0
u = n >= x0;
x(u) = 1;

end

