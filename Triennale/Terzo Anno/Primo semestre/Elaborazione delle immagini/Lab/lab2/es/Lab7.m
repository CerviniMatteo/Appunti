glamor = im2double(imread("glamor.jpg"));
figure;
imshow(glamor);

G = fspecial("gaussian", [3, 3], 4);
filtered = imfilter(glamor, G, 0, "same", "conv");
out = filtered.*0.7 + glamor.*0.3;

% 1. Dichiariamo il filtro Identità I 3x3
I = [0 0 0; 
     0 1 0; 
     0 0 0];

% 2. Creiamo il singolo kernel combinato
G2 = (0.7 * G) + (0.3 * I);

% 3. Applichiamo il filtro G2 all'immagine tramite convoluzione
out2 = imfilter(glamor, G2, 0, "same", "conv");

figure;
subplot(1, 2, 1);
imshow(out); title('Somma Immagini (out)');
subplot(1, 2, 2);
imshow(out2); title('Filtro Singolo (out2)');