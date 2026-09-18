function  [x, n] = impulso(a, b, x0)
% IMPULSO Segnale elementare impulso rispetto ad un intervallo di valori e
% specificando la posizione dell'impulso
%   
% a: istante di inizio
% b: istante di fine
% x0: istante su cui è centrato l'impulso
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

% Posizionare l'impulso rispetto a x0.
u = n == x0;
x(u) = 1;

% Possiamo anche inserire un controllo rispetto alla presenza o meno di x0.
% Come possiamo fare?

end

