function [im] = color_correction(im)
%% sRGB ColorChecker reference values (BabelColor Avg., 8 bit)
sR = [115 196 93 90 130 99 220 72 195 91 160 229 43 71 176 ...
    238 188 0 245 200 160 120 83 50];
sG = [81 149 123 108 129 191 123 92 84 59 189 161 62 149 48 ...
    200 84 136 245 201 161 121 84 50];
sB = [67 129 157 65 176 171 45 168 98 105 62 41 147 72 56 ...
    22 150 166 240 201 161 121 85 50];
sRGB = [sR(:), sG(:), sB(:)] / 255;

%% Convert reference sRGB to linear RGB
referenceLinear = rgb2lin(sRGB);

%% Check if Color Correction Matrix already exists
matrix_path = 'output/M.mat';
if evalin('base', 'exist("M", "var")')
    M = evalin('base', 'M');
    disp("Loaded Color Correction Matrix from workspace.");
elseif isfile(matrix_path)
    data = load(matrix_path, 'M');
    M = data.M;
    assignin('base', 'M', M);
    disp("Loaded Color Correction Matrix from file.");
else
    %% Crop ColorChecker
    [im_crop, rect] = imcrop(im);
    figure;
    imshow(im_crop);
    title("Select the 24 ColorChecker patches");
    [x, y] = ginput(24);
    x = round(x);
    y = round(y);

    %% Compute RGB values of the 24 patches
    radius = 3;
    [h, w, ~] = size(im_crop);
    RGB = zeros(24, 3);
    for ii = 1:24
        y0 = max(y(ii) - radius, 1);
        y1 = min(y(ii) + radius, h);
        x0 = max(x(ii) - radius, 1);
        x1 = min(x(ii) + radius, w);
        crop = im_crop(y0:y1, x0:x1, :);
        crop = reshape(crop, [], 3);
        RGB(ii, :) = mean(crop, 1);
    end

    %% Compute Color Correction Matrix (all 24 patches)
    M = pinv(RGB) * referenceLinear;
    M = M ./ sum(M, 1);   % white in = white out
    disp("Color Correction Matrix:");
    disp(M);

    %% Save CCM
    if ~isfolder('output')
        mkdir('output');
    end
    save(matrix_path, 'M', 'x', 'y', 'rect');
    assignin('base', 'M', M);
end

%% Apply Color Correction Matrix (linear output, no gamma, no upper clipping)
S = size(im);
im = reshape(im, [], 3) * M;
im = reshape(im, S(1), S(2), 3);
im = min(max(im, 0),1);
end