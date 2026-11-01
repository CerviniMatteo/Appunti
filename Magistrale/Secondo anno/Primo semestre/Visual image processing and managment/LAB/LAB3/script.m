clear, clc;
mkdir("output");
%% lettura immagine
im = imread('IMG_1295ss.tiff');
figure, imshow(im)

%% conversione in double nel range [0 1]
im = im2double(im);

%% pipeline immagine senza rumore
im = pipeline(im);

%% compressione jpeg e salvataggio
imwrite(im2uint8(im),'output/immagine_raw_to_srgb.jpg');

%% pipieline immagine con rumore

im2 = imread('IMG_1295ss_w_noise.tiff');
figure, imshow(im2)

%% conversione in double nel range [0 1]
im2 = im2double(im2);

im2 = pipeline(im2);

%% compressione jpeg e salvataggio
imwrite(im2uint8(im2),'output/immagine_raw_to_srgb_w_noise.jpg');

%% Calcolo tramtie SIMM delle sigma ottimali
imclean = imread('output/immagine_raw_to_srgb.jpg');
imnoise = imread('output/immagine_raw_to_srgb_w_noise.jpg');

estimte_bilateral_sigmas(imclean, imnoise);