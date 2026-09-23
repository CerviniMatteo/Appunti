im = im2double(imread("contrast.jpg"));

% Crop della regione (top,left)-(bottom,right)
crop = im(360:419, 1:505, :);

% Visualizza il crop
figure;
imshow(crop);

% Calcola e visualizza l'istogramma
figure;
imhist(crop);

light = im >= 0.2;
dark  = im < 0.2;

im_new = (im.^0.5).*light + (im.^07.*dark;

figure;
imshow(im_new);