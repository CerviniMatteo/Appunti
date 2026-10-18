img1 = im2double(imread("montanga_innevata.jpeg"));
img2 = im2double(imread("epico-tramonto-al-di-sopra-di-un-stratificato-montagna.jpg"));


figure(1);
imshow(img1);

figure(2);
imshow(img2);

img1_ycbcr = rgb2ycbcr(img1);
img2_ycbcr = rgb2ycbcr(img2);

figure(3);
imshow(img1_ycbcr);

figure(4);
imshow(img2_ycbcr);

% Extract the Cb channel
cr1 = img1_ycbcr(:,:,2);
cr2 = img2_ycbcr(:,:,2);

% Compute mean and standard deviation
mean1 = mean(cr1, [1,2]);
mean2 = mean(cr2, [1,2]);

std1 = std(cr1, 0, [1,2]);
std2 = std(cr2, 0, [1,2]);

% Match the mean and standard deviation of Cb
cr1 = ((cr1 - mean1) / std1) * std1 + mean2;

% Extract the Cb channel
cr11 = img1_ycbcr(:,:,3);
cr22 = img2_ycbcr(:,:,3);

% Compute mean and standard deviation
mean11 = mean(cr11, [1,2]);
mean22 = mean(cr22, [1,2]);

std11 = std(cr11, 0, [1,2]);
std22 = std(cr22, 0, [1,2]);

% Match the mean and standard deviation of C3
cr11 = ((cr11 - mean11) / std11) * std11 + mean22;

% Replace the Cr channel
img1_ycbcr(:,:,2) = cr1;
img1_ycbcr(:,:,3) = cr11;

img1_ycbcr = reshape(img1_ycbcr, size(img1));
img2_ycbcr = reshape(img2_ycbcr, size(img2));

img1_rgb = ycbcr2rgb(img1_ycbcr);
img1_rgb = im2uint8(img1_rgb);

img2_rgb = ycbcr2rgb(img2_ycbcr);
img2_rgb = im2uint8(img2_rgb);

figure(5);
imshow(img1_rgb);
figure(6);
imshow(img2_rgb);
