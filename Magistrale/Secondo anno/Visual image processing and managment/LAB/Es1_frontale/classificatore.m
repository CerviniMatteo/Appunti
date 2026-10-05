function classificatore(img_name, area_name)

img = imread(img_name);

figure;
imshow(img);
title("Immagine originale");

img = rgb2lab(img);

intorno = rgb2lab(imread(area_name));

meanColor = mean(intorno, [1 2]);

output_img = img;
for i = 1:size(img, 1)
    for j = 1:size(img, 2)

        pixel = img(i,j,:);

        dE = imcolordiff(pixel, meanColor, isInputLab=true);

        if dE <= 10
            output_img(i,j,:) = 0;
        end
    end
end

output_img = lab2rgb(output_img);

figure;
imshow(output_img);
title("Immagine con sfondo blu estratto");

img = lab2rgb(img);

figure;
imshow(img-output_img);
title("Differenza rispetto all'immagine originale");
