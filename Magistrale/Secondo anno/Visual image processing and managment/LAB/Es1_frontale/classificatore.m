function classificatore(img_name, area_name, treshold)

img = imread(img_name);

figure;
imshow(img);
title("Immagine originale");

img = rgb2lab(img);

intorno = rgb2lab(imread(area_name));

meanColor = mean(intorno, [1 2]);

output_img = img;
output_img2 = img;
output_img3 = img;


for i = 1:size(img, 1)
    for j = 1:size(img, 2)

        pixel = img(i,j,:);

        % imcolordiff - CIEDE2000 esplicito
        dE = imcolordiff(pixel, meanColor, ...
            isInputLab=true, Standard="CIEDE2000");

        if dE <= treshold
            output_img(i,j,:) = 0;
        end

        % deltaE
        dE = deltaE(pixel, meanColor, isInputLab=true);

        if dE <= treshold
            output_img2(i,j,:) = 0;
        end

        % imcolordiff - standard di default
        dE = imcolordiff(pixel, meanColor, isInputLab=true);

        if dE <= treshold
            output_img3(i,j,:) = 0;
        end
    end
end

original = lab2rgb(img);

output_img = lab2rgb(output_img);
output_img2 = lab2rgb(output_img2);
output_img3 = lab2rgb(output_img3);

figure;
imshow(output_img);
title("CIEDE2000 - " + area_name);

figure;
imshow(original - output_img);
title("Differenza CIEDE2000 - " + area_name);

figure;
imshow(output_img2);
title("Delta E - " + area_name);

figure;
imshow(original - output_img2);
title("Differenza Delta E - " + area_name);

figure;
imshow(output_img3);
title("imcolordiff default - " + area_name);

figure;
imshow(original - output_img3);
title("Differenza imcolordiff default - " + area_name);

end
