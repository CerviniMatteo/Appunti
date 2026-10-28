clc;
clear;
close all;


img = im2double(imread("underexposed.jpg"));

% Convert RGB to YCbCr and extract luminance
ycbcr = rgb2ycbcr(img);
canaleY = ycbcr(:,:,1);

mask1 = imcomplement(imgaussfilt(canaleY, 2.5));

figure;
imshow(img);
title("Original underexposed image");

figure;
imshow(mask1);
title("Illumination mask - Gaussian filtering");

% Adaptive gamma correction
nuovoCanaleY1 = canaleY .^ (2 .^ ((0.5 - mask1) / 0.5));

ycbcr1 = ycbcr;
ycbcr1(:,:,1) = nuovoCanaleY1;

out1 = ycbcr2rgb(ycbcr1);
out1 = min(max(out1, 0), 1);

imwrite(out1, "enhanced_gaussian.png");
imwrite(mask1, "mask_gaussian.png");

figure;
imshow(out1);
title("Enhanced image - Gaussian filtering");

mask2 = imcomplement(imbilatfilt(canaleY, 0.1, 2.5));

figure;
imshow(mask2);
title("Illumination mask - Bilateral filtering");

% Adaptive gamma correction
nuovoCanaleY2 = canaleY .^ (2 .^ ((0.5 - mask2) / 0.5));

ycbcr2 = ycbcr;
ycbcr2(:,:,1) = nuovoCanaleY2;

out2 = ycbcr2rgb(ycbcr2);
out2 = min(max(out2, 0), 1);

imwrite(out2, "enhanced_bilateral.png");
imwrite(mask2, "mask_bilateral.png");

figure;
imshow(out2);
title("Enhanced image - Bilateral filtering");

diffMask = abs(mask1 - mask2);
diffImage = abs(out1 - out2);

figure;
imshow(diffMask, []);
title("Absolute difference between the 2 masks");

figure;
imshow(diffImage, []);
title("Absolute difference between the 2 filtered images");