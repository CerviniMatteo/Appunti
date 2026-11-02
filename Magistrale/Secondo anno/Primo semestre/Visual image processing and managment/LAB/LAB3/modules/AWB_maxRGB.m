function [im] = AWB_maxRGB(im)

maxRGB = [max(im(:,:,1), [], "all"), ...
    max(im(:,:,2), [], "all"), ...
    max(im(:,:,3), [], "all")];

im(:,:,1) = im(:,:,1) / maxRGB(1);
im(:,:,2) = im(:,:,2) / maxRGB(2);
im(:,:,3) = im(:,:,3) / maxRGB(3);

figure;
imshow(im);
title("Automatic White Balance - Max RGB");
subtitle("Independent normalization of the RGB channels");

end