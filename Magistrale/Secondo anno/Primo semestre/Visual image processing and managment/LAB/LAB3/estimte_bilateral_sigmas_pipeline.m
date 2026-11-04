function [best_filtered, best_steps] = estimte_bilateral_sigmas_pipeline(im, im_w_noise)

%% Show input images
figure;
imshow(im);
title("Original image (Ground Truth)");

figure;
imshow(im_w_noise);
title("Original image with Gaussian noise");


%% Check that the Color Correction Matrix is available
has_M = evalin('base', 'exist("M", "var")') || isfile('output/M.mat');

assert(has_M, ...
    "Color Correction Matrix not found. Calibrate it on the clean image first.");


%% Reference image (ground truth in YCbCr)
reference_ycbcr = rgb2ycbcr(im);

Y_ref = reference_ycbcr(:,:,1);

% Chroma subsampling (4:2:0)
Cb_ref = imresize(reference_ycbcr(:,:,2), 0.5, "bicubic");
Cr_ref = imresize(reference_ycbcr(:,:,3), 0.5, "bicubic");


%% Autoexposure
ae = autoexposure(im_w_noise);


%% Demosaicing
dm_demosaiced = demosaicing(ae);


%% RGB chroma subsampling (4:2:0)

R = dm_demosaiced(:,:,1);
G = dm_demosaiced(:,:,2);
B = dm_demosaiced(:,:,3);

% Keep green at full resolution
G_sub = G;

% Subsample red and blue
R_sub = imresize(R, 0.5, "bicubic");
B_sub = imresize(B, 0.5, "bicubic");

% Reconstruct original resolution
R_sub = imresize(R_sub, size(R), "bicubic");
B_sub = imresize(B_sub, size(B), "bicubic");

dm = cat(3, R_sub, G_sub, B_sub);


%% Convert to YCbCr
dm_ycbcr = rgb2ycbcr(dm);


%% Parameter ranges
sigma_range = [0.01 0.05 0.1 0.15 0.25 0.5];
spatial_range = 1:8;

ssim_results = zeros(length(sigma_range), length(spatial_range));


%% Pipeline stages
stage_names = {
    "Autoexposure"
    "Demosaicing"
    "RGB 4:2:0 subsampling"
    "Bilateral filtering"
    "AWB"
    "Color correction"
    "Tone mapping"
};


%% Best result initialization
best_ssim = -Inf;
best_s1 = NaN;
best_s2 = NaN;

best_steps = cell(length(stage_names), 1);
best_output = [];


%% SSIM optimization (grid search)
for i = 1:length(sigma_range)

    for j = 1:length(spatial_range)

        s1 = sigma_range(i);
        s2 = spatial_range(j);

        fprintf("Testing Sigma1: %.2f | Sigma2: %.2f\n", s1, s2);


        %% Intermediate images of the current run
        current_steps = cell(length(stage_names), 1);

        current_steps{1} = ae;
        current_steps{2} = dm_demosaiced;
        current_steps{3} = dm;


        %% Bilateral filtering
        filtered_ycbcr = zeros(size(dm_ycbcr));

        for c = 1:3
            filtered_ycbcr(:,:,c) = imbilatfilt( ...
                dm_ycbcr(:,:,c), s1, s2);
        end

        current = ycbcr2rgb(filtered_ycbcr);
        current = min(max(current, 0), 1);

        current_steps{4} = current;


        %% AWB
        current = AWB_maxRGB(current);
        current_steps{5} = current;


        %% Color correction
        current = color_correction(current);
        current_steps{6} = current;


        %% Tone mapping
        current = tone_mapping(current);
        current_steps{7} = current;


        %% Convert final output to YCbCr
        current_ycbcr = rgb2ycbcr(current);

        Y = current_ycbcr(:,:,1);
        Cb = current_ycbcr(:,:,2);
        Cr = current_ycbcr(:,:,3);

        % Chroma subsampling (4:2:0)
        Cb = imresize(Cb, 0.5, "bicubic");
        Cr = imresize(Cr, 0.5, "bicubic");


        %% Compute SSIM
        ssim_Y  = ssim(Y, Y_ref, DynamicRange=1);
        ssim_Cb = ssim(Cb, Cb_ref, DynamicRange=1);
        ssim_Cr = ssim(Cr, Cr_ref, DynamicRange=1);

        score = mean([ssim_Y, ssim_Cb, ssim_Cr]);

        ssim_results(i,j) = score;

        fprintf("SSIM (YCbCr): %.5f\n\n", score);


        %% Update best result
        if score > best_ssim

            best_ssim = score;
            best_s1 = s1;
            best_s2 = s2;

            best_steps = current_steps;
            best_output = current;

        end

    end
end


%% Save the best pipeline images
output_folder = "output/best_pipeline";

if ~isfolder(output_folder)
    mkdir(output_folder);
end

step_names = {
    "01_autoexposure.png"
    "02_demosaicing.png"
    "03_rgb_420_subsampling.png"
    "04_bilateral_filtering.png"
    "05_awb.png"
    "06_color_correction.png"
    "07_tone_mapping.png"
};

for k = 1:length(best_steps)

    step_image = min(max(best_steps{k}, 0), 1);

    imwrite(step_image, ...
        fullfile(output_folder, step_names{k}));

end


%% Save final output
best_filtered = min(max(best_output, 0), 1);

imwrite(best_filtered, ...
    fullfile(output_folder, "08_best_filtered.png"));


%% 3D SSIM surface
[S1, S2] = meshgrid(spatial_range, sigma_range);

figure;
surf(S1, S2, ssim_results);

hold on;

plot3(best_s2, best_s1, best_ssim, ...
    'ro', ...
    'MarkerSize', 10, ...
    'MarkerFaceColor', 'r');

hold off;

xlabel("Spatial Sigma");
ylabel("Degree of Smoothing");
zlabel("SSIM (YCbCr 4:2:0)");
title("Bilateral filtering - YCbCr SSIM optimization");

colorbar;
shading interp;
grid on;

exportgraphics(gcf, ...
    "output/ssim_surface.png", ...
    "Resolution", 300);


%% Optimal parameters
fprintf("\nOptimal parameters:\n");
fprintf("Degree of Smoothing: %.2f\n", best_s1);
fprintf("Spatial Sigma: %.2f\n", best_s2);
fprintf("Maximum SSIM (YCbCr 4:2:0): %.5f\n", best_ssim);


%% Display the intermediate stages of the best pipeline (one figure each)
for k = 1:length(best_steps)

    figure("Name", stage_names{k}, "NumberTitle", "off");
    imshow(best_steps{k});
    title(sprintf("%s | SSIM: %.5f | Sigma1: %.2f | Sigma2: %.2f", ...
        stage_names{k}, best_ssim, best_s1, best_s2));

end

%% Final output
figure("Name", "Best filtered", "NumberTitle", "off");
imshow(best_filtered);
title(sprintf("Best filtered | SSIM: %.5f", best_ssim));

sgtitle(sprintf( ...
    "Best pipeline - SSIM: %.5f | Sigma1: %.2f | Sigma2: %.2f", ...
    best_ssim, best_s1, best_s2));

end