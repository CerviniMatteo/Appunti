function [im] = autoexposure(im)

im = im ./ max(im(:));

figure;
imshow(im);
title("Autoexposure - Intensity normalization");
subtitle("Pixel values normalized to the range [0, 1]");

end