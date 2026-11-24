%% ALEXNET

net = alexnet;

layers = {'conv2', 'conv5', 'fc7'};


%% SIMPLICITYDB

indir = 'simplicityDB/image.orig/';
Nim4tr = 70;

files = {};
labels = [];

for class = 0:9
    for nimage = 0:99

        files{end+1,1} = fullfile(indir, ...
            [num2str(100*class+nimage) '.jpg']);

        labels(end+1,1) = class;

    end
end

imds = imageDatastore(files);

% Training / Test split
idx_tr = false(length(files),1);

for class = 0:9
    idx = find(labels == class);
    idx_tr(idx(1:Nim4tr)) = true;
end

imds_tr = subset(imds, find(idx_tr));
imds_te = subset(imds, find(~idx_tr));

labels_tr = labels(idx_tr);
labels_te = labels(~idx_tr);

fprintf('\n========== SIMPLICITYDB ==========\n');

% Unnormalized features
[results_sim, best_layer_sim, best_acc_sim] = model( ...
    net, layers, imds_tr, labels_tr, imds_te, labels_te, ...
    false, 'SimplicityDB');

% Normalized features
[results_sim_norm, best_layer_sim_norm, best_acc_sim_norm] = model( ...
    net, layers, imds_tr, labels_tr, imds_te, labels_te, ...
    true, 'SimplicityDB');


%% CHEST X-RAY

indir = 'archive/chest_xray/';

% Training dataset
imds_tr = imageDatastore(fullfile(indir, 'train'), ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

% Test dataset
imds_te = imageDatastore(fullfile(indir, 'test'), ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

labels_tr = imds_tr.Labels;
labels_te = imds_te.Labels;

fprintf('\n========== CHEST X-RAY ==========\n');

% Unnormalized features
[results_xray, best_layer_xray, best_acc_xray] = model( ...
    net, layers, imds_tr, labels_tr, imds_te, labels_te, ...
    false, 'Chest X-Ray');

% Normalized features
[results_xray_norm, best_layer_xray_norm, best_acc_xray_norm] = model( ...
    net, layers, imds_tr, labels_tr, imds_te, labels_te, ...
    true, 'Chest X-Ray');


%% FINAL COMPARISON

fprintf('\n========== FINAL COMPARISON ==========\n');

fprintf('\n--- SIMPLICITYDB ---\n');

fprintf('Unnormalized: %s - %.2f%%\n', ...
    best_layer_sim, best_acc_sim*100);

fprintf('Normalized:   %s - %.2f%%\n', ...
    best_layer_sim_norm, best_acc_sim_norm*100);


fprintf('\n--- CHEST X-RAY ---\n');

fprintf('Unnormalized: %s - %.2f%%\n', ...
    best_layer_xray, best_acc_xray*100);

fprintf('Normalized:   %s - %.2f%%\n', ...
    best_layer_xray_norm, best_acc_xray_norm*100);