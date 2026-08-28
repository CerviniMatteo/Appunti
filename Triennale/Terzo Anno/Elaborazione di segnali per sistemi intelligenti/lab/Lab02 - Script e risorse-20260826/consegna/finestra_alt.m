function [x,n] = finestra_alt(a,b, x0, xn)

% Creazione del vettore di istanti temporali (n) in base all'intervallo
% definito dall'utente.
n = a:b;

% Inizializzazione del segnale come vettore di tutti 0. 
% NB: il vettore deve avere le stesse dimensioni di quello degli istanti 
% temporali.

x0_signal = zeros(size(n));
xn_signal = zeros(size(n));

% Il segnale assume valori uguali a 1 dall'istante x0 all'istante x1
u0 = (n >= x0);
x0_signal(u0) = 1;
un = (n <= xn);
xn_signal(un) = 1;
x = x0_signal .* xn_signal
end

