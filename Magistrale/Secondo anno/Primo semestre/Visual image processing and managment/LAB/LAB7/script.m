
net = alexnet;
sz = net.Layers(1).InputSize;
%%

%% parallel computing
if isempty(gcp('nocreate'))
    parpool('local', feature('numcores'));
end

%% cut layers
layersTransfer = net.Layers(1:end-6); % TBD
layersTransfer = freezeWeights(layersTransfer);
%% replace layers
numClasses = 10;
layers = [layersTransfer
    fullyConnectedLayer(numClasses,'WeightLearnRateFactor',20,...
    'BiasLearnRateFactor',30); % TBD
    softmaxLayer
    classificationLayer];

%% preparazione dati
path_db = 'simplicityDB/image.orig';
imds = imageDatastore(path_db);
labels = [];
for ii=1:size(imds.Files,1)
    name = imds.Files{ii,1};
    [p,n,ex] = fileparts(name);
    class = floor(str2double(n)/100);
    labels = [labels; class];
end
labels = categorical(labels);
imds = imageDatastore(path_db,'Labels',labels);

%% divisione train-test
[imdsTrain, imdsValidation, imdsTest] = splitEachLabel(imds, 0.7, 0.15, 0.15, 'randomized');

%% data augmentation
pixelRange = [-9 9];
imageAugmenter = imageDataAugmenter( ...
    "RandXReflection",true, ... % TBD
    "RandXTranslation",pixelRange, ... % TBD
    "RandYTranslation",pixelRange); % TBD

augimdsTrain = augmentedImageDatastore(sz(1:2), imdsTrain, ...
    "DataAugmentation",imageAugmenter);

augimdsValidation = augmentedImageDatastore(sz(1:2), imdsValidation);
augimdsTest = augmentedImageDatastore(sz(1:2), imdsTest);

%% configurazione fine-tuning
options = trainingOptions('sgdm',...
    'ExecutionEnvironment','cpu',...
    'MiniBatchSize',30,... % TBD
    'MaxEpochs',10,... % TBD
    'InitialLearnRate',5e-4,... % TBD
    'Shuffle','every-epoch',... % TBD
    'ValidationData',augimdsValidation,...
    'ValidationFrequency',15,... % TBD
    'Verbose',false,...
    'Plots','training-progress');

%% training vero e proprio
netTransfer = trainNetwork(augimdsTrain, layers, options);


%% test
[lab_pred_te, scores] = classify(netTransfer, augimdsTest);

acc = mean(lab_pred_te == imdsTest.Labels);

fprintf('Test Accuracy: %.2f%%\n', acc * 100);
%% confusion matrix
figure;
cm = confusionchart(imdsTest.Labels, lab_pred_te);

cm.Title = 'Confusion Matrix - AlexNet Transfer Learning';
cm.RowSummary = 'row-normalized';
cm.ColumnSummary = 'column-normalized';
cm.Normalization = 'absolute';
cm.FontSize = 12;