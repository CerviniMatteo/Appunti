clear, clc;

if ~exist("output", "dir")
    mkdir("output");
end

%% Pipeline without noise

"Clean pipeline"

im = im2double(imread('IMG_1295ss.tiff'));

figure;
imshow(im);
title("Original RAW image (without noise)");

imclean = pipeline(im);

figure;
imshow(imclean);
title("Processed image (without noise)");

imwrite(im2uint8(imclean), ...
    'output/immagine_raw_to_srgb.jpg');


%% Pipeline with noise

"noisy pipeline"

im2 = im2double(imread('IMG_1295ss_w_noise.tiff'));

figure;
imshow(im2);
title("Original RAW image (with noise)");

imnoise = estimte_bilateral_sigmas_pipeline(imclean, im2);

figure;
imshow(imnoise);
title("Processed image (with noise)");

imwrite(im2uint8(imnoise), ...
    'output/immagine_raw_to_srgb_w_noise.jpg');
