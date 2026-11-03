function [best_filtered, best_steps] = estimte_bilateral_sigmas_pipeline(im, im_w_noise)
%% Show input images
figure;
imshow(im);
title("Original image (Ground Truth)");

figure;
imshow(im_w_noise);
title("Original image with Gaussian noise");


%% Check that the Color Correction Matrix is already available
has_M = evalin('base', 'exist("M", "var")') || isfile('output/M.mat');
assert(has_M, ...
    "Color Correction Matrix not found. Calibrate it on the clean image first.");


%% Reference image (ground truth in YCbCr)
reference_ycbcr = rgb2ycbcr(im);

Y_ref  = reference_ycbcr(:,:,1);

% Chroma subsampling (4:2:0) of the reference, computed only once
Cb_ref = imresize(reference_ycbcr(:,:,2), 0.5, "bicubic");
Cr_ref = imresize(reference_ycbcr(:,:,3), 0.5, "bicubic");

% Autoexposure
ae = autoexposure(im_w_noise);

% Demosaicing
dm = demosaicing(ae);

% Convert to YCbCr (input of the bilateral filter)
dm_ycbcr = rgb2ycbcr(dm);


%% Parameter ranges
sigma_range = [0.01 0.05 0.1 0.15 0.25 0.5];   % degree of smoothing
spatial_range = 1:1:8;                         % spatial sigma

% SSIM results matrix
ssim_results = zeros(length(sigma_range), length(spatial_range));


%% Pipeline stages (names used for the final plot)
stage_names = {
    "Autoexposure"
    "Demosaicing"
    "Bilateral filtering"
    "AWB"
    "Color correction"
    "Tone mapping"
};


%% Best result initialization
best_ssim = -Inf;
best_s1 = NaN;
best_s2 = NaN;

% Store only the intermediate images of the best pipeline
best_steps = cell(length(stage_names), 1);

% Store the final output of the best pipeline
best_output = [];


%% SSIM optimization (grid search)
for i = 1:length(sigma_range)

    for j = 1:length(spatial_range)

        s1 = sigma_range(i);
        s2 = spatial_range(j);

        fprintf("Testing Sigma1: %.2f | Sigma2: %.2f\n", s1, s2);


        %% Intermediate images of the current run
        current_steps = cell(length(stage_names), 1);

        % Stages 1 and 2 are shared by all the runs
        current_steps{1} = ae;
        current_steps{2} = dm;


        %% Bilateral filtering (applied independently to Y, Cb, Cr)
        filtered_ycbcr = zeros(size(dm_ycbcr));

        for c = 1:3
            filtered_ycbcr(:,:,c) = imbilatfilt( ...
                dm_ycbcr(:,:,c), s1, s2);
        end

        % Convert back to RGB and clip to the valid range
        current = ycbcr2rgb(filtered_ycbcr);
        current = min(max(current, 0), 1);

        current_steps{3} = current;


        %% AWB
        current = AWB_maxRGB(current);
        current_steps{4} = current;


        %% Color correction (uses the pre-calibrated matrix M)
        current = color_correction(current);
        current_steps{5} = current;


        %% Tone mapping
        current = tone_mapping(current);
        current_steps{6} = current;


        %% Convert final output to YCbCr
        current_ycbcr = rgb2ycbcr(current);

        Y  = current_ycbcr(:,:,1);
        Cb = current_ycbcr(:,:,2);
        Cr = current_ycbcr(:,:,3);

        % Chroma subsampling (4:2:0)
        Cb = imresize(Cb, 0.5, "bicubic");
        Cr = imresize(Cr, 0.5, "bicubic");


        %% Compute SSIM on each channel and average
        ssim_Y  = ssim(Y,  Y_ref,  DynamicRange=1);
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

            % Keep the intermediate images of the best run
            best_steps = current_steps;

            % Keep the final tone-mapped image
            best_output = current;

        end

    end
end


%% 3D SSIM surface
[S1, S2] = meshgrid(spatial_range, sigma_range);

figure;
surf(S1, S2, ssim_results);

xlabel("Spatial Sigma");
ylabel("Degree of Smoothing");
zlabel("SSIM (YCbCr 4:2:0)");
title("Bilateral filtering - YCbCr SSIM optimization");

colorbar;
shading interp;
grid on;

% Make sure the output folder exists before exporting
if ~isfolder("output")
    mkdir("output");
end
exportgraphics(gcf, "output/ssim_surface.png", "Resolution", 300);


%% Optimal parameters
fprintf("\nOptimal parameters:\n");
fprintf("Degree of Smoothing: %.2f\n", best_s1);
fprintf("Spatial Sigma: %.2f\n", best_s2);
fprintf("Maximum SSIM (YCbCr 4:2:0): %.5f\n", best_ssim);


%% Display the intermediate stages of the best pipeline
figure;
tiledlayout(2,3);

for k = 1:length(best_steps)

    nexttile;
    imshow(best_steps{k});
    title(stage_names{k});

end

sgtitle(sprintf("Best pipeline - SSIM: %.5f | Sigma1: %.2f | Sigma2: %.2f", ...
    best_ssim, best_s1, best_s2));


%% Return the final tone-mapped image of the best run
best_filtered = best_output;

end