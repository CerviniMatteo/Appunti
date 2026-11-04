function [im] = pipeline(im)

%% Create output folder
output_folder = "output/pipeline";

if ~isfolder(output_folder)
    mkdir(output_folder);
end


%% Autoexposure
im = autoexposure(im);

figure;
imshow(im);
title("Autoexposure - Intensity normalization");
subtitle("Pixel values normalized to the range [0, 1]");

imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "01_autoexposure.png"));


%% Demosaicing
im = demosaicing(im);

figure;
imshow(im);
title("Bayer Demosaicing - Bilinear Interpolation");
subtitle("RGGB pattern - Reconstruction of RGB channels");

imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "02_demosaicing.png"));


%% AWB
im = AWB_maxRGB(im);

figure;
imshow(im);
title("Automatic White Balance - Max RGB");
subtitle("Independent normalization of the RGB channels");

imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "03_awb.png"));


%% Color correction
im = color_correction(im);

figure;
imshow(min(max(im, 0), 1));
title("Color corrected image");

imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "04_color_correction.png"));


%% Tone mapping
im = tone_mapping(im);

figure;
imshow(min(max(im, 0), 1));
title("Tone Mapping - Saturation Adjustment");

imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "05_tone_mapping.png"));


%% Save final image
imwrite(min(max(im, 0), 1), ...
    fullfile(output_folder, "06_best_filtered.png"));

end