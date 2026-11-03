function [im] = AWB_maxRGB(im)

%% Estimate maximum RGB values using the 99th percentile
pR = prctile(im(:,:,1), 99, "all");
pG = prctile(im(:,:,2), 99, "all");
pB = prctile(im(:,:,3), 99, "all");

maxRGB = [pR, pG, pB];

%% Calculate reference intensity
target = max(maxRGB);

%% Calculate channel gains
gains = target ./ maxRGB;

%% Apply white balance
im(:,:,1) = im(:,:,1) * gains(1);
im(:,:,2) = im(:,:,2) * gains(2);
im(:,:,3) = im(:,:,3) * gains(3);

fprintf("MaxRGB gains: R = %.3f | G = %.3f | B = %.3f\n", ...
    gains(1), gains(2), gains(3));

end
