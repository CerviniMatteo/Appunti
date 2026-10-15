% Create the output folder if it does not exist
if ~exist("output", "dir")
    mkdir("output");
end

im1 = im2double(imread("godzilla_1.jpg"));
im2 = im2double(imread("godzilla_2.jpg"));

figure, imshow(im1);
figure, imshow(im2);

% Save the original image dimensions
S = size(im1);

% Convert the image into a list of RGB pixels
pixels = reshape(im1, [], 3);

% Initialize the segmentation mask
mask = ones(S(1), S(2));

% Classification threshold
T = 0.1;

for i = 1:3
    % Select the reference region
    figure;
    crop = imcrop(im1);

    % Extract unique RGB colors from the reference region
    modello = reshape(crop, [], 3);
    modello = unique(modello, "rows");

    % Compute the distance of each pixel from the reference colors
    d = pdist2(pixels, modello);

    % Classify pixels based on the minimum color distance
    M(min(d, [], 2) > T) = 1;
    M = reshape(M, S(1:2));

    imwrite(M, fullfile("output", sprintf("mask_%d.png", i)));

    mask = mask .* M;
    
    % Display results
    subplot(3, 1, 1), imshow(im1), title("Original image");
    subplot(3, 1, 2), imshow(crop), title("Reference region");
    subplot(3, 1, 3), imshow(M), title("Segmentation mask");
    
    clear M;
    clear crop;
    clear d;
end

% Save the final mask
imwrite(mask, fullfile("output", "mask_final.png"));

% Apply the final mask to both images
figure, imshow(mask);

segmented = im1 .* mask;
figure, imshow(segmented);
imwrite(segmented, fullfile("output", "segmented_im1.png"));

segmented2 = im2 .* (~mask);
figure, imshow(segmented2);
imwrite(segmented2, fullfile("output", "segmented_im2.png"));

% Combine the two segmented images
result = segmented + segmented2;

figure, imshow(result);
imwrite(result, fullfile("output", "result.png"));