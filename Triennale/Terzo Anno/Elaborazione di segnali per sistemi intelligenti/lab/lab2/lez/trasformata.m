function [F, freqNorm] = trasformata(x, n)
% TRASFORMATA - Visualizzazione di un segnale e della sua rappresentazione
% nel dominio delle frequenze.
% 
% x: segnale
% n: istanti temporali

% close all

figure, stem(n, x), title('Sinusoide')
F = fft(x);
F = fftshift(F);
freqNorm = linspace(-1/2, 1/2, length(F));
figure, stem(freqNorm, abs(F)/numel(F))
title('Trasformata')
xlabel('Frequenza normalizzata')
ylabel('Modulo trasformata')

end

