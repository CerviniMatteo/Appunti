img = im2double(imread("img.png"));

img = im2gray(img);

imshow(img);

img2 = img;

F = fspecial("log", [9,9]);

filtered = myfiltering(img, F);

figure;
imshow(filtered);


cat = imfilter(img2, F, 0, "same", "conv");

figure;
imshow(cat);

figure;
imshow(filtered-cat);