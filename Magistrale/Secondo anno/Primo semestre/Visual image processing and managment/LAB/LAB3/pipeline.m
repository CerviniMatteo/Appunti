function [im] = pipeline(im, imclean)

noise = nargin >= 2;

%% Autoexposure
im = autoexposure(im);

%% Demosaicing
im = demosaicing(im);

%% Noise reduction
if noise
    im = estimte_bilateral_sigmas(imclean, im);

    figure;
    imshow(im);
    title("Denoised image");
end

%% AWB
im = AWB_maxRGB(im);

%% Color Correction
im = color_correction(im, noise);

%% Tone mapping / image enhancement
im = tone_mapping(im);

end