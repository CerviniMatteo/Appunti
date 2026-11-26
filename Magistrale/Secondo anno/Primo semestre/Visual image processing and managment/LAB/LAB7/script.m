net = alexnet;
sz = net.Layers(1).InputSize;

%% cut layers
layersTransfer = net.Layers(1:end-3); %TBD
layersTransfer = freezeWeights(layersTransfer);

%% replace layers
numClasses = 10;
layers = [layersTransfer
    fullyConnectedLayer(numClasses, 'WeightLearnRateFactor', 20, ...
    'BiasLearnRateFactor', 20)
    softmaxLayer
    classificationLayer];

path_db = 'simplicityDB/image.orig/';

imds = imageDatastore(path_db);
lables = [];
for ii = 1:size(imds.Files,1)
    name = imds.Files{ii,1};
    [p, n, ex] = fileparts(name);
    class = floor(str2double(n)/100);
    lables = [lables; class];
end
labels = categorical(lables);
imds = imageDatastore(path_db, 'Labels',labels);

%% split train/test
[imdsTrain, imdsTest] = splitEachLabel(imds, 0.7, 'randomized');

%% data agumentation
pixelRange = [-5,5]; 
imaeAugementer = imageDataAugmenter(...
    'RandXReflection',true,... % TBD
    'RandXTranslation', pixelRange,... % TBD
    'RandYTranslation',pixelRange); % TBD

augimdsTrain = augmentedImageDatastore(sz(1:2), imdsTrain, DataAugmentation=imaeAugementer);
augimdsTest = augmentedImageDatastore(sz(1:2), imdsTest);

%% configuring fine-tuning
options = trainingOptions('sgdm',...
    'MiniBatchSize', 10,... % TBD
    'MaxEpochs',6,... % TBD
    'InitialLearnRate', 1e-4, ... % TBD
    'Shuffle','every-epoch', ... % TBD
    'ValidationData', augimdsTest, ...
    'ValidationFrequency',3, ... % TBD
    'Verbose', false, ...
    'Plots', 'training-progress')


%% training
netTransfer = trainNetwork(augimdsTrain, layers, options);

%% test
[lab_pred_te, scores] = classify(netTransfer, augimdsTest);

%% performance evaluation
acc = numel(find(lab_pred_te==imdsTest.Labels)) / numel(lab_pred_te)
