function [im] = AWB_whitePatch(im)

%% Convert image to intensity
intensity = max(im, [], 3);

%% Select brightest pixels (top 1%)
threshold = prctile(intensity, 99, "all");
mask = intensity >= threshold;

%% Estimate white patch RGB values
whiteRGB = zeros(1, 3);

for c = 1:3
    channel = im(:,:,c);
    whiteRGB(c) = mean(channel(mask));
end

%% Reference intensity: green channel
target = whiteRGB(2);

%% Calculate channel gains
gains = target ./ whiteRGB;

%% Apply white balance
for c = 1:3
    im(:,:,c) = im(:,:,c) * gains(c);
end

%% Clip values to [0, 1]
im = min(max(im, 0), 1);

fprintf("White Patch gains: R = %.3f | G = %.3f | B = %.3f\n", ...
    gains(1), gains(2), gains(3));

end