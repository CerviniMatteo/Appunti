clear, clc, close all
load("esercizio2.mat")

[x_alt,n_alt] = finestra_alt(0,23,5,15);

[x,n] = finestra(0,23,5,15);

figure

stem(n_alt,x_alt)
hold on
stem(n,x)

title('Confronto tra le due finestre')
xlabel('n')
ylabel('Ampiezza')

legend('finestra\_alt','finestra')

hold off

saveas(gcf, 'confronto_finestre.png')

figure
hold on
stem(freqNorm, abs(F)/numel(F))

title('Trasformata fourtier')
xlabel('f')
ylabel('Ampiezza')

hold off

n = 0:numel(F)-1;
s1 = 3 * cos(2* pi * 0 * n + 0);
s2 = 5 * cos(2* pi * 0.125 * n + 0);
s3 = 2 * 1.25 * cos(2* pi * 0.25 * n + 0);

figure

stem(n,s1)
hold on
stem(n,s2)
stem(n,s3)

title('Sinusoidi ricostruite')
xlabel('Tempo')
ylabel('Ampiezza')

legend('sinusoide 1','sinusoide 2','sinusoide 3')

hold off

s = s1 + s2 + s3;
sfft = fftshift(fft(s));

s = s1 + s2 + s3;

% Porto il segnale ricostruito alla stessa lunghezza di F
N = numel(F);
s_pad = [s zeros(1,N-numel(s))];

sfft = fftshift(fft(s_pad));

% Asse delle frequenze della trasformata ricostruita
freqNormS = linspace(-1/2,1/2,N);

figure

stem(freqNorm,abs(F)/numel(F))
hold on
stem(freqNormS,abs(sfft)/numel(sfft),'m')

title('Confronto tra le trasformate di Fourier')
xlabel('Frequenza normalizzata')
ylabel('Ampiezza')
legend('Trasformata originale','Trasformata ricostruita')

hold off


[y, Fs] = audioread('audio2.wav');
sound(y, Fs);

figure
plot(y)
title('Segnale')

basse = [697 770 852 941];
alte = [1209 1336 1477 1633];

tasti = ['1' '2' '3' 'A';
         '4' '5' '6' 'B';
         '7' '8' '9' 'C';
         '*' '0' '#' 'D'];

sequenza = '';
oldTasto = '';
occorenza = 0;

for i = 1:1600:length(y)-799

    x = y(i:i+799);

    % FFT
    F = fftshift(fft(x));

    N = numel(F);
    freq = Fs * linspace(-1/2, 1/2, N);

    % Modulo della FFT
    spettro = abs(F) / N;

    % Cerca i picchi
    [picchi, indici] = findpeaks(spettro);

    % Frequenze dei picchi
    freqPicchi = freq(indici);

    % Solo frequenze positive
    ind = freqPicchi > 0;
    freqPicchi = freqPicchi(ind);
    picchi = picchi(ind);

    % Ordina i picchi per ampiezza
    [picchi, ordine] = sort(picchi, 'descend');
    freqPicchi = freqPicchi(ordine);

    % Due frequenze principali
    f_bassa = min(freqPicchi(1:2));
    f_alta = max(freqPicchi(1:2));

    % Frequenze DTMF più vicine
    [~, riga] = min(abs(basse - f_bassa));
    [~, colonna] = min(abs(alte - f_alta));

    % Tasto
    tasto = tasti(riga, colonna);

    fprintf('Tasto riconosciuto: %c\n', tasto);

    if isempty(oldTasto) && occorenza == 0
        oldTasto = tasto;
        occorenza = 1;
    elseif (tasto == oldTasto)
        occorenza = occorenza + 1;
    else
        lettera = getLettera(oldTasto,occorenza)
        sequenza = sequenza + lettera;
        occorenza = 1;
        oldTasto = tasto
    end
end

fprintf('Sequenza finale: %s\n', sequenza);

function lettera = getLettera(ultimoTasto, occorrenza)

    switch ultimoTasto

        case '2'
            lettere = 'ABC';

        case '3'
            lettere = 'DEF';

        case '4'
            lettere = 'GHI';

        case '5'
            lettere = 'JKL';

        case '6'
            lettere = 'MNO';

        case '7'
            lettere = 'PQRS';

        case '8'
            lettere = 'TUV';

        case '9'
            lettere = 'WXYZ';

        otherwise
            lettera = '';
            return;
    end

    lettera = lettere(occorrenza);
end