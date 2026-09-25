cat0 = im2double(imread("cat.jpg"));

F3 = fspecial("gaussian", [3,3], 0.5)
F5 = fspecial("gaussian", [5,5], 0.5)
F7 = fspecial("gaussian", [7,7], 0.5)
F9 = fspecial("gaussian", [9,9], 0.5)

blurredCat = imfilter(cat0, F3, "replicate");
imshow(blurredCat);

F5 = fspecial("gaussian", [5,5], 0.5)
F5 = fspecial("gaussian", [5,5], 1)
F5 = fspecial("gaussian", [5,5], 2)
F5 = fspecial("gaussian", [5,5], 3)
F5 = fspecial("gaussian", [5,5], 10)

cat5 = imfilter(cat0, F5, 0, "same", "conv");

figure;
imshow(cat5);
