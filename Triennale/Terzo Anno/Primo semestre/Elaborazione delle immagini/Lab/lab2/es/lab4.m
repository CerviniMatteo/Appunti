glamor = im2double(imread("glamor.jpg"));

figure;
imshow(glamor);

G = fspecial("gaussian", [21, 21], 4);

filtered = imfilter(glamor, G, 0, "same", "conv");

figure;
imshow(filtered);

out = filtered.*0.7 + glamor.*0.3;

figure;
imshow(out);
