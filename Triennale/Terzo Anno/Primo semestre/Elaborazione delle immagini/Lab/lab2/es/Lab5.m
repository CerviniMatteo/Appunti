im1 = im2double(imread("lawrence1.png"));
im2 = im2double(imread("lawrence2.png"));

figure;

subplot(1,2,1);
imshow(im1);
title("Original 1");

subplot(1,2,2);
imshow(im2);
title("Original 2");


% Gaussian filter
G1 = fspecial("gaussian", [3,3], 1.5);

G2 = fspecial("average", [5,5]);

im1_filtrata = imfilter(im1, G1, 0, "same", "conv");
im2_filtrata = imfilter(im1, G2, 0, "same", "conv");

% Median filters
im3 = medfilt2(im2, [3 3]);


% Display results
figure;

subplot(1,3,1);
imshow(im1_filtrata);
title("Gaussian 3x3");

subplot(1,3,2);
imshow(im2_filtrata);
title("Average 3x3");

subplot(1,3,3);
imshow(im3);
title("Median 3x3");
