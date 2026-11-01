clear, clc;

if ~exist("output", "dir")
    mkdir("output");
end

%% Clean image
im = im2double(imread('IMG_1295ss.tiff'));

figure;
imshow(im);
title("Original RAW image (without noise)");

%% Pipeline without noise
imclean = pipeline(im);

figure;
imshow(imclean);
title("Processed image (without noise)");

imwrite(im2uint8(imclean), ...
    'output/immagine_raw_to_srgb.jpg');

%% Noisy image
im2 = im2double(imread('IMG_1295ss_w_noise.tiff'));

figure;
imshow(im2);
title("Original RAW image (with noise)");

%% Pipeline with noise
imnoise = pipeline(im2, imclean);

figure;
imshow(imnoise);
title("Processed image (with noise)");

%% Save result
imwrite(im2uint8(imnoise), ...
    'output/immagine_raw_to_srgb_w_noise.jpg');