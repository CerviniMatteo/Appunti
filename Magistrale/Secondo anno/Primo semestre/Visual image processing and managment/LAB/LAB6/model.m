
function [results, best_layer, best_acc] = model(net, layers, ...
    imds_tr, labels_tr, imds_te, labels_te, normalize)

tic

sz = net.Layers(1).InputSize;

best_acc = 0;
best_layer = '';

results = zeros(length(layers), 1);

%% IMAGE PREPROCESSING

preprocess = @(im) preprocessImage(im, sz);

imds_tr.ReadFcn = preprocess;
imds_te.ReadFcn = preprocess;

for i = 1:length(layers)

    layer = layers{i};

    fprintf('\nExtracting features from layer %s\n', layer);

    %% TRAINING FEATURE EXTRACTION

    tic

    feat_tr = activations(net, imds_tr, layer, ...
        'OutputAs', 'rows', 'MiniBatchSize', 32);

    fprintf('Training extraction time: %.2f seconds\n', toc);

    %% TEST FEATURE EXTRACTION

    tic

    feat_te = activations(net, imds_te, layer, ...
        'OutputAs', 'rows', 'MiniBatchSize', 32);

    fprintf('Test extraction time: %.2f seconds\n', toc);

    %% L2 NORMALIZATION
    if normalize
        disp("Run made with normilized feature");
        norm_tr = vecnorm(feat_tr, 2, 2);
        norm_te = vecnorm(feat_te, 2, 2);
    
        feat_tr = feat_tr ./ max(norm_tr, eps);
        feat_te = feat_te ./ max(norm_te, eps);
    else
        disp("Run made with unnormilized feature");
    end

    %% 1-NN CLASSIFICATION

    D = pdist2(feat_te, feat_tr);

    [~, idx_pred_te] = min(D, [], 2);

    lab_pred_te = labels_tr(idx_pred_te);

    %% ACCURACY

    acc = mean(lab_pred_te == labels_te);

    results(i) = acc;

    fprintf('\nAccuracy using %s: %.4f (%.2f%%)\n', ...
        layer, acc, acc*100);

    %% BEST LAYER

    if acc > best_acc

        best_acc = acc;
        best_layer = layer;

    end

end

%% FINAL RESULTS

fprintf('\n====================================\n');
fprintf('FINAL RESULTS\n');
fprintf('====================================\n');

for i = 1:length(layers)
    fprintf('%s: %.2f%%\n', layers{i}, results(i)*100);
end

fprintf('\nBest layer: %s\n', best_layer);
fprintf('Best accuracy: %.2f%%\n', best_acc*100);

fprintf('\nTotal execution time: %.2f seconds\n', toc);

%% ACCURACY COMPARISON

figure;
bar(results*100);

set(gca, 'XTickLabel', layers);
xlabel('AlexNet layer');
ylabel('Accuracy (%)');
title('1-NN Classification using AlexNet Features');
grid on;

end


%% IMAGE PREPROCESSING FUNCTION

function im = preprocessImage(filename, sz)

% Read image
im = imread(filename);

% Convert grayscale to RGB
if size(im, 3) == 1
    im = repmat(im, [1 1 3]);
end

% Resize to AlexNet input size
im = imresize(im, sz(1:2));

end
