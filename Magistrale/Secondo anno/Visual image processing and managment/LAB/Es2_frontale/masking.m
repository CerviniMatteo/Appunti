img = im2double(imread("img.png"));

figure;
imshow(img);

layers = {};
meanLayersValue = {};

nRows = size(img, 1);
nCols = size(img, 2);
nChannels = size(img, 3);

h = fspecial('gaussian', [5 5], 0.05);
img = imfilter(img, h);

for i = 1:nRows
    for j = 1:nCols

        pixel = reshape(img(i,j,:), 1, nChannels);
        hasChanged = false;

        for s = 1:numel(layers)
            currentMean = mean(meanLayersValue{s}, 1);
            threshold = 0.2;

            if (all(abs(pixel - currentMean) <= threshold))
                layers{s}(i,j,:) = pixel;
                meanLayersValue{s}(end+1,:) = pixel;
                hasChanged = true;
                break;
            end
        end

        if (~hasChanged)
            newLayerIndex = numel(layers) + 1;

            layers{newLayerIndex} = NaN(nRows, nCols, nChannels);
            meanLayersValue{newLayerIndex} = pixel;
            layers{newLayerIndex}(i,j,:) = pixel;
        end
    end
end

for i = 1:numel(layers)
    figure;

    layerDisplay = layers{i};
    layerDisplay(isnan(layerDisplay)) = 0;

    imshow(layerDisplay);
    title(sprintf("Layer %d", i));
end