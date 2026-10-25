clc;
clear;

img = im2double(imread("underexposed.jpg"));

ycbcr = rgb2ycbcr(img);

canaleY=ycbcr(:,:,1);

h = fspecial('gaussian', [25,25], 25);
mask = imfilter(canaleY, h, "symmetric", "same", "conv");

mask = imcomplement(mask);

figure;
imshow(img);

figure;
imshow(mask);

nuovoCanaleY = canaleY.^(2.^((0.5-mask)/0.5));

ycbcr(:,:,1) = nuovoCanaleY;

out1 = ycbcr2rgb(ycbcr);

figure;
imshow(out1);

mask = imbilatfilt(canaleY, 20, 20);

mask = imcomplement(mask);

figure;
imshow(mask);

nuovoCanaleY = canaleY.^(2.^((0.5-mask)/0.5));

ycbcr(:,:,1) = nuovoCanaleY;

out2 = ycbcr2rgb(ycbcr);

figure;
imshow(out2);

figure;
imshow(out1-out2);


%%
img2 = im2double(imread("MaroonBells.jpg"));
contatore = 1;
for ii=[0.01, 0.05, 0.1, 0.2, 0.5]
    for jj = [1 ,2 ,3 ,4 ,5]
       tic
       imc = imbilatfilt(img2, ii, jj);
       toc
       figure, imshow(imc); 
    end
end
%%
