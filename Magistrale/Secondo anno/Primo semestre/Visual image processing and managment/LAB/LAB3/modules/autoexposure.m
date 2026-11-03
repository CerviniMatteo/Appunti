function [im] = autoexposure(im)

    pMin = prctile(im(:), 1);
    pMax = prctile(im(:), 99);
    
    % Contrast stretching
    im = (im - pMin) ./ (pMax - pMin);
    
    % Clip values to [0, 1]
    im = min(max(im, 0), 1);
    
    figure;
    imshow(im);
    title("Autoexposure - Intensity normalization");
    subtitle("Pixel values normalized to the range [0, 1]");

end