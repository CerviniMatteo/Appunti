function [im] = pipeline(im)

%% Autoexposure
im = autoexposure(im);
figure;
imshow(im);
title("Autoexposure - Intensity normalization");
subtitle("Pixel values normalized to the range [0, 1]");
%% Demosaicing
im = demosaicing(im);
figure;
imshow(im);
title("Bayer Demosaicing - Bilinear Interpolation");
subtitle("RGGB pattern - Reconstruction of RGB channels");
%% AWB
im = AWB_maxRGB(im);
figure;
imshow(im);
title("Automatic White Balance - Max RGB");
subtitle("Independent normalization of the RGB channels");
%% Color Correction
im = color_correction(im);
figure;
imshow(im);
title("Color corrected image");

%% Tone mapping / image enhancement
im = tone_mapping(im);
figure;
imshow(im);
title("Tone Mapping - Saturation Adjustment");
end