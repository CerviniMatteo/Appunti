function [im] = tone_mapping(im)

Sfactor = 1.15;

im = rgb2hsv(im);
im(:,:,2) = min(im(:,:,2) * Sfactor, 1);
im = hsv2rgb(im);

end