img = im2double(imread("img.png"));

img = im2gray(img);

filter = [1 1 1;
          1 1 1;
          1 1 1] / 9;

filtered = myfiltering(im2gray(img), filter);

figure;
imshow(filtered);

F = fspecial("average", [3,3]);

cat = imfilter(img, F, 0, "same", "conv");

figure;
imshow(cat);

figure;
imshow(filtered-cat);