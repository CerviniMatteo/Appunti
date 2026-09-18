close all;
clear all;

load("optical.jpg");
im1 = im2double(imread('optical.jpg'));

im2 = 1 - im1;
figure;
subplot(1,2,1),imshow(im1),title('originale');
subplot(1,2,2),imshow(im2),title('negata');
im3 = im1+im2;
figure, imshow(im3),title('originale + negata');

load("moon.jpg");
moon = im2double(imread("moon.jpg"));
load="clouds.jpg";
clouds = im2double(imread("clouds.JPG"));

clouds = imresize(clouds, [730, 1095] );

figure;

im1 = moon + clouds;
imshow(im1);

figure;

im2 = moon - clouds;
imshow(im2);

alpha = 0.2;

out = alpha * clouds + (1-alpha) * moon

figure;
imshow(out);

T = 0.1;

mask_clouds = (clouds>T); 
moon_not_cloud = moon .* (1-mask_clouds);
out = moon_not_cloud + clouds;
figure,imshow(out);

family = imread('family.jpg');
horse = imread('horse.jpg');
nrg = imread('nrg.jpg');

horse_hist = imhist(horse);
nrg_hist = imhist(nrg);
family_hist = imhist(family);

% Figura Horse
figure;

subplot(1,2,1);
imshow(horse);
title("Horse");

subplot(1,2,2);
stem(horse_hist);
title("Istogramma Horse");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

% Figura NRG
figure;

subplot(1,2,1);
imshow(nrg);
title("NRG");

subplot(1,2,2);
stem(nrg_hist);
title("Istogramma NRG");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

% Figura Family
figure;

subplot(1,2,1);
imshow(family);
title("Family");

subplot(1,2,2);
stem(family_hist);
title("Istogramma Family");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

% Immagine unequalized
unequalized = imread("unequalized.jpg");

figure;

subplot(1,2,1);
imshow(unequalized);
title("Uneq");

% Calcolo istogramma
hist_uneq = imhist(unequalized);

subplot(1,2,2);
stem(hist_uneq);
title("Istogramma Uneq");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

figure;

eq = histeq(unequalized);

subplot(1,2,1);
imshow(eq);
title("Eq");

% Calcolo istogramma
hist_eq = imhist(eq);

subplot(1,2,2);
stem(hist_eq);
title("Istogramma Eq");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

figure;

eq_horse = histeq(horse);

subplot(1,2,1);
imshow(eq_horse);
title("Eq");

% Calcolo istogramma
hist_eq_horse = imhist(eq_horse);

subplot(1,2,2);
stem(hist_eq_horse);
title("Istogramma Eq");
xlabel("Livello di grigio");
ylabel("Numero di pixel");

nrg = im2double(imread("nrg.jpg"));
contrast = im2double(imread("contrast.jpg"));
unequalized = im2double(imread("unequalized.jpg"));

gamma_values = [1, 0.2 0.5 1 2 5];

for g = gamma_values

    nrg_out = nrg.^g;
    contrast_out = contrast.^g;
    unequalized_out = unequalized.^g;

    figure;

    % NRG
    subplot(2,3,1);
    imshow(nrg_out);
    title("NRG, gamma = " + g);

    subplot(2,3,4);
    stem(imhist(nrg_out));
    title("Istogramma NRG");
    xlabel("Livello di grigio");
    ylabel("Pixel");

    % CONTRAST
    subplot(2,3,2);
    imshow(contrast_out);
    title("Contrast, gamma = " + g);

    subplot(2,3,5);
    stem(imhist(contrast_out));
    title("Istogramma Contrast");
    xlabel("Livello di grigio");
    ylabel("Pixel");

    % UNEQUALIZED
    subplot(2,3,3);
    imshow(unequalized_out);
    title("Unequalized, gamma = " + g);

    subplot(2,3,6);
    stem(imhist(unequalized_out));
    title("Istogramma Unequalized");
    xlabel("Livello di grigio");
    ylabel("Pixel");

end