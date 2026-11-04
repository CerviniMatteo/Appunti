function [im] = tone_mapping(im)

Sfactor = 0.7; 
im = rgb2hsv(im);
im(:,:,2) = im(:,:,2) * Sfactor;
im = hsv2rgb(im);

end