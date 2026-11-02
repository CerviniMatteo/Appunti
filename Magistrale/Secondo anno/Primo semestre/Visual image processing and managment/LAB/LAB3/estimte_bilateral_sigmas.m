function [best_filtered] = estimte_bilateral_sigmas(im, im_w_noise)

figure;
imshow(im);
title("Original image (Ground Truth)");

figure;
imshow(im_w_noise);
title("Original image with Gaussian noise");

%% Ensure images are in double format [0,1]
im = im2double(im);
im_w_noise = im2double(im_w_noise);

%% Convert images to YCbCr
im_ycbcr = rgb2ycbcr(im);
noise_ycbcr = rgb2ycbcr(im_w_noise);

%% Sigma ranges
sigma_range = [0.01 0.05 0.1 0.15 0.25 0.5];
spatial_range = 1:1:8;

% SSIM results matrix
ssim_results = zeros(length(sigma_range), length(spatial_range));

%% SSIM optimization
for i = 1:length(sigma_range)
    for j = 1:length(spatial_range)

        s1 = sigma_range(i);
        s2 = spatial_range(j);

        % Bilateral filtering on all YCbCr channels
        filtered_ycbcr = zeros(size(noise_ycbcr));

        for c = 1:3
            filtered_ycbcr(:,:,c) = imbilatfilt( ...
                noise_ycbcr(:,:,c), s1, s2);
        end

        % Extract filtered channels
        Y_filtered = filtered_ycbcr(:,:,1);
        Cb_filtered = filtered_ycbcr(:,:,2);
        Cr_filtered = filtered_ycbcr(:,:,3);

        % Extract reference channels
        Y_ref = im_ycbcr(:,:,1);
        Cb_ref = im_ycbcr(:,:,2);
        Cr_ref = im_ycbcr(:,:,3);

        % Chroma subsampling (4:2:0)
        Cb_filtered_sub = imresize(Cb_filtered, 0.5, "bicubic");
        Cr_filtered_sub = imresize(Cr_filtered, 0.5, "bicubic");

        Cb_ref_sub = imresize(Cb_ref, 0.5, "bicubic");
        Cr_ref_sub = imresize(Cr_ref, 0.5, "bicubic");

        % Calculate SSIM on each channel
        ssim_Y = ssim(Y_filtered, Y_ref, DynamicRange=1);
        ssim_Cb = ssim(Cb_filtered_sub, Cb_ref_sub, DynamicRange=1);
        ssim_Cr = ssim(Cr_filtered_sub, Cr_ref_sub, DynamicRange=1);

        % Average YCbCr SSIM
        score = mean([ssim_Y, ssim_Cb, ssim_Cr]);

        ssim_results(i,j) = score;

        fprintf("Sigma1: %.2f | Sigma2: %.2f | SSIM (YCbCr): %.5f\n", ...
            s1, s2, score);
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

exportgraphics(gcf, "output/ssim_surface.png", "Resolution", 300);

%% Find optimal parameters
[best_ssim, idx] = max(ssim_results(:));

[i_best, j_best] = ind2sub(size(ssim_results), idx);

best_s1 = sigma_range(i_best);
best_s2 = spatial_range(j_best);

fprintf("\nOptimal parameters:\n");
fprintf("Degree of Smoothing: %.2f\n", best_s1);
fprintf("Spatial Sigma: %.2f\n", best_s2);
fprintf("Maximum SSIM (YCbCr 4:2:0): %.5f\n", best_ssim);

%% Apply optimal bilateral filtering
best_ycbcr = zeros(size(noise_ycbcr));

for c = 1:3
    best_ycbcr(:,:,c) = imbilatfilt( ...
        noise_ycbcr(:,:,c), best_s1, best_s2);
end

%% Convert back to RGB
best_filtered = ycbcr2rgb(best_ycbcr);
best_filtered = min(max(best_filtered, 0), 1);

%% Save best filtered image
imwrite(best_filtered, "output/best_bilateral_filtered.png");

figure;
imshow(best_filtered);

title(sprintf("Optimal bilateral filtering (SSIM: %.5f)", best_ssim));

subtitle(sprintf("Degree of Smoothing: %.2f | Spatial Sigma: %.2f", ...
    best_s1, best_s2));

end