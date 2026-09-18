horse = imread("horse.jpg");

% Istogramma con imhist
horse_hist_imhist = imhist(horse);

% Istogramma con la nostra funzione
horse_hist_my = myhistogram(horse);

% Istogramma cumulativo
horse_hist_my_cum = mycumulativehist(horse);

% Equalizzazione
horse_eq = equalize_image(horse);

% Istogramma dell'immagine equalizzata
horse_hist_eq = myhistogram(horse_eq);


%% FIGURA 1 - Le due immagini

figure;

subplot(1,2,1);
imshow(horse);
title("Immagine originale");

subplot(1,2,2);
imshow(horse_eq);
title("Immagine equalizzata");


%% FIGURA 2 - I quattro istogrammi

figure;

subplot(2,2,1);
stem(0:255, horse_hist_imhist);
title("Istogramma con imhist");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

subplot(2,2,2);
stem(0:255, horse_hist_my);
title("Istogramma con myhistogram");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

subplot(2,2,3);
stem(0:255, horse_hist_my_cum);
title("Istogramma cumulativo");
xlabel("Livello di grigio");
ylabel("Frequenza cumulativa");

subplot(2,2,4);
stem(0:255, horse_hist_eq);
title("Istogramma equalizzato");
xlabel("Livello di grigio");
ylabel("Numero di pixel");