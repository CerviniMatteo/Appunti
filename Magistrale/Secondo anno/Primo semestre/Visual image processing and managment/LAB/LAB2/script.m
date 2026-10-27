clc;
clear;

img = im2double(imread("underexposed.jpg"));

ycbcr = rgb2ycbcr(img);
canaleY = ycbcr(:,:,1);

mask = imcomplement(imgaussfilt(canaleY, 20));

figure;
imshow(img);
title("Original underexposed image");

figure;
imshow(mask);
title("Illumination mask - Gaussian filtering");

nuovoCanaleY = canaleY.^(2.^((0.5-mask)/0.5));

ycbcr(:,:,1) = nuovoCanaleY;
out1 = ycbcr2rgb(ycbcr);
imwrite(out1, "enhanced_gaussian.png");

figure;
imshow(out1);
title("Enhanced image - Gaussian filtering");

mask = imbilatfilt(canaleY, 20, 20);
mask = imcomplement(mask);

figure;
imshow(mask);
title("Illumination mask - Bilateral filtering");

nuovoCanaleY = canaleY.^(2.^((0.5-mask)/0.5));

ycbcr(:,:,1) = nuovoCanaleY;
out2 = ycbcr2rgb(ycbcr);
imwrite(out2, "enhanced_bilateral.png");

figure;
imshow(out2);
title("Enhanced image - Bilateral filtering");