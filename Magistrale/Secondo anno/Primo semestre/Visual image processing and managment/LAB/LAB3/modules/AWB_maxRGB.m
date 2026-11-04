function [im] = AWB_maxRGB(im)

%% Calculate maximum RGB values
maxRGB = [max(im(:,:,1), [], "all"), ...
    max(im(:,:,2), [], "all"), ...
    max(im(:,:,3), [], "all")];

%% Calculate channel gains
gains = maxRGB(2) ./ maxRGB;

%% Apply white balance
for c = 1:3
    im(:,:,c) = im(:,:,c) * gains(c);
end

%% Clip values to [0, 1]
im = min(max(im, 0), 1);

fprintf("MaxRGB gains: R = %.3f | G = %.3f | B = %.3f\n", ...
    gains(1), gains(2), gains(3));

end