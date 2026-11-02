function [im] = tone_mapping(im)

Sfactor = 0.9;

im = rgb2hsv(im);
im(:,:,2) = im(:,:,2) * Sfactor;
im = hsv2rgb(im);

figure;
imshow(im);
title("Tone Mapping - Saturation Adjustment");
subtitle(sprintf("HSV saturation scaled by a factor of %.2f", Sfactor));

end