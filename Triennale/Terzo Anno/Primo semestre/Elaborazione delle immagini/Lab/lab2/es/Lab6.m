% Lettura dell'immagine
img = imread('running.png');

% Definizione del filtro F1
F1 = [0 0 0 0 0;
      0 0 0 0 0;
      0 0 1 0 0;
      0 0 0 0 0;
      0 0 0 0 0];

% Definizione del filtro F2
F2 = [0 0 0 0 0;
      0 0 0 0 0;
      0 0 0 0 0;
      0 0 0 0 0;
      0 0 1 0 0];

% Definizione del filtro F3
F3 = [0.5 0 0 0 0;
      0   0 0 0 0;
      0   0 0 0 0;
      0   0 0 0 0;
      0   0 0 0 0.5];

% Applicazione dei filtri
out_F1 = imfilter(img, F1);
out_F2 = imfilter(img, F2);
out_F3 = imfilter(img, F3);

% Visualizzazione dei risultati
figure;
subplot(2, 2, 1); imshow(img); title('Originale');
subplot(2, 2, 2); imshow(out_F1); title('Filtro F1');
subplot(2, 2, 3); imshow(out_F2); title('Filtro F2');
subplot(2, 2, 4); imshow(out_F3); title('Filtro F3');