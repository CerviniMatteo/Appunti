img = im2double(imread("img.png"));

img = im2gray(img);

imshow(img);

filtered = mymaxfilter(img, 21);

figure;
imshow(filtered);

figure;
imshow(filtered-img);

figure;
imshow(img .* (filtered-img));