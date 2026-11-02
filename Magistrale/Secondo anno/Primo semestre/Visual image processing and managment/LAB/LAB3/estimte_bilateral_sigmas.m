function [best_filtered] = estimte_bilateral_sigmas(im, im_w_noise)

figure;
imshow(im);
title("Original image (Ground Truth)");

figure;
imshow(im_w_noise);
title("Original image with Gaussian noise");

%% Sigma ranges
sigma_range = 0.1:0.1:1;
spatial_range = 1:0.25:10;

% SSIM results matrix
ssim_results = zeros(length(sigma_range), length(spatial_range));

%% SSIM optimization

for i = 1:length(sigma_range)

    for j = 1:length(spatial_range)

        s1 = sigma_range(i);
        s2 = spatial_range(j);

        % Bilateral filtering
        out = imbilatfilt(im_w_noise, s1, s2);

        % Calculate SSIM
        score = ssim(out, im);

        % Store global SSIM
        ssim_results(i,j) = score;

        fprintf("Sigma1: %.2f | Sigma2: %.2f | SSIM: %.5f\n", ...
            s1, s2, score);

    end
end

%% 3D SSIM surface

[S1, S2] = meshgrid(spatial_range, sigma_range);

figure;
surf(S1, S2, ssim_results);

xlabel("Spatial Sigma");
ylabel("Degree of Smoothing");
zlabel("SSIM");

title("Bilateral filtering - SSIM optimization");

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
fprintf("Maximum SSIM: %.5f\n", best_ssim);

%% Save best filtered image

best_filtered = imbilatfilt(im_w_noise, best_s1, best_s2);

imwrite(im2uint8(best_filtered), ...
    "output/best_bilateral_filtered.png");

figure;
imshow(best_filtered);
title(sprintf("Optimal bilateral filtering (SSIM: %.5f)", best_ssim));

% Add parameter information
subtitle(sprintf("Degree of Smoothing: %.2f | Spatial Sigma: %.2f", ...
    best_s1, best_s2));

end