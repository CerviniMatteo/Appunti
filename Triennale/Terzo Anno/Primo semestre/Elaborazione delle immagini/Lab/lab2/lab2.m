cat0 = im2double(imread("cat.jpg"));

F5 = fspecial("average", [5,5]);
F11 = fspecial("average", [11,11]);
F21 = fspecial("average", [21,21]);

cat5 = imfilter(cat0, F5, 0, "same", "conv");
cat11 = imfilter(cat0, F11, 0, "same", "conv");
cat21 = imfilter(cat0, F21, 0, "same", "conv");

figure;
imshow(cat0);
title("Immagine originale");

figure;
imshow(cat5);
title("Filtro 5x5");

figure;
imshow(cat11);
title("Filtro 11x11");

figure;
imshow(cat21);
title("Filtro 21x21");

figure;
imagesc(cat0 - cat5);
axis on;
colorbar;
title("Differenza cat0 - cat5");

figure;
imagesc(cat0 - cat11);
axis on;
colorbar;
title("Differenza cat0 - cat11");

figure;
imagesc(cat0 - cat21);
axis on;
colorbar;
title("Differenza cat0 - cat21");