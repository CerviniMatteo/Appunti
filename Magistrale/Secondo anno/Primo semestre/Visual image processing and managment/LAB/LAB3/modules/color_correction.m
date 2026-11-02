function [im] = color_correction(im, noise)

%% sRGB ColorChecker reference values
sR = [115 196 93 90 130 99 220 72 195 91 160 229 43 71 176 ...
    238 188 0 245 200 160 120 83 50];

sG = [81 149 123 108 129 191 123 92 84 59 189 161 62 149 48 ...
    200 84 126 245 201 161 121 84 50];

sB = [67 129 157 65 176 171 45 168 98 105 62 41 147 72 56 22 ...
    150 166 240 201 161 121 85 50];

sRGB = [sR(:), sG(:), sB(:)] / 255;

%% Crop ColorChecker
if noise
    load('output/colorchecker_coordinates.mat', 'x', 'y', 'rect');
    im_crop = imcrop(im, rect);
else
    [im_crop, rect] = imcrop(im);

    figure;
    imshow(im_crop);
    title("Select the 24 ColorChecker patches");

    [x, y] = ginput(24);

    x = round(x);
    y = round(y);

    save('output/colorchecker_coordinates.mat', 'x', 'y', 'rect');
end

%% Compute RGB values of the 24 patches
raggio = 5;
RGB = zeros(24, 3);

for ii = 1:24

    crop = im_crop(y(ii)-raggio:y(ii)+raggio, ...
        x(ii)-raggio:x(ii)+raggio, :);

    crop = reshape(crop, [], 3);

    RGB(ii,:) = mean(crop, 1);

end

%% Compute Color Correction Matrix
M = pinv(RGB) * sRGB;

disp("Color Correction Matrix:");
disp(M);

%% Apply Color Correction Matrix
S = size(im);

im = reshape(im, [], 3);
im = im * M;
im = reshape(im, S);
im= rescale(im, 0, 1);

figure;
imshow(im);
title("Color corrected image");

end