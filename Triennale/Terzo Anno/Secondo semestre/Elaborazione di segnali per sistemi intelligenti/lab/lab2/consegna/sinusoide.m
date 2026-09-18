function  [x, n] = sinusoide(A, f0, phi, a, b)
% SINUSOIDE Segnale elementare sinusoide rispetto ad un intervallo di
% valori.
% Ampiezza, frequenza normalizzata e fase vengono specificate.
%  
% A: ampiezza
% f0: frequenza normalizzata 
% phi: fase
% a: istante di inizio
% b: istante di fine
% 
% x: ampiezza
% n: vettore di istanti temporali


% Creazione del vettore di istanti temporali (n) in base all'intervallo
% definito dall'utente.
n = a:b;

% Qual è la formula per ottenere la funzione?
x = A * sin(2* pi * f0 * n + phi);

end

