
net = alexnet;
sz = net.Layers(1).InputSize;

%% output logging
logFile = 'output.txt';
logID = fopen(logFile, 'a');

if logID == -1
    error('Unable to open output.txt');
end

cleanupLog = onCleanup(@() fclose(logID));

fprintf(logID, '\n\n');
fprintf(logID, '==================================================\n');
fprintf(logID, 'EXECUTION DATE: %s\n', ...
    char(datetime('now', 'Format', 'dd-MM-yyyy HH:mm:ss')));
fprintf(logID, '==================================================\n');

fprintf(logID, 'Network: AlexNet\n');
fprintf(logID, 'Input Size: %s\n', mat2str(sz));

%% parallel computing
p = parcluster('local');
p.NumWorkers = 6;
saveProfile(p);

if isempty(gcp('nocreate'))
    parpool('local', 6);
end

%% taglia layer
layersTransfer = net.Layers(1:end-3);%TBD
layersTransfer = freezeWeights(layersTransfer);

%% rimpiazza layers
numClasses = 10;

layers = [layersTransfer
    fullyConnectedLayer(numClasses, ...
        'WeightLearnRateFactor', 30, ...
        'BiasLearnRateFactor', 30); %TBD
    softmaxLayer
    classificationLayer];

fprintf(logID, 'Number of Classes: %d\n', numClasses);
fprintf(logID, 'Frozen Layers: 1:end-3\n');

%% preparazione dati
path_db = 'simplicityDB/image.orig';

imds = imageDatastore(path_db);

labels = [];

for ii = 1:size(imds.Files, 1)
    name = imds.Files{ii, 1};
    [p, n, ex] = fileparts(name);

    class = floor(str2double(n) / 100);
    labels = [labels; class];
end

labels = categorical(labels);
imds = imageDatastore(path_db, 'Labels', labels);

%% divisione train-validation-test
[imdsTrain, imdsValidation, imdsTest] = ...
    splitEachLabel(imds, 0.6, 0.1, 0.3, 'randomized');

%% data augmentation
pixelRange = [-7 7];

imageAugmenter = imageDataAugmenter( ...
    "RandXReflection", false, ...%TBD
    "RandXTranslation", pixelRange, ...%TBD
    "RandYTranslation", pixelRange); %TBD

augimdsTrain = augmentedImageDatastore(sz(1:2), imdsTrain, ...
    "DataAugmentation", imageAugmenter);

augimdsValidation = augmentedImageDatastore(sz(1:2), imdsValidation);

augimdsTest = augmentedImageDatastore(sz(1:2), imdsTest);

%% configurazione fine-tuning
miniBatchSize = 30; %TBD
maxEpochs = 10; %TBD
initialLearnRate = 5e-4; %TBD
validationFrequency = 15; %TBD

options = trainingOptions('sgdm', ...
    'ExecutionEnvironment', 'cpu', ...
    'MiniBatchSize', miniBatchSize, ...
    'MaxEpochs', maxEpochs, ...
    'InitialLearnRate', initialLearnRate, ...
    'Shuffle', 'every-epoch', ...
    'ValidationData', augimdsValidation, ...
    'ValidationFrequency', validationFrequency, ...
    'Verbose', false, ...
    'Plots', 'training-progress');

%% salva configurazione 
fprintf(logID, '\n--- TRAINING CONFIGURATION ---\n');
fprintf(logID, 'Execution Environment: CPU\n');
fprintf(logID, 'Optimizer: SGDM\n');
fprintf(logID, 'MiniBatchSize: %d\n', miniBatchSize);
fprintf(logID, 'MaxEpochs: %d\n', maxEpochs);
fprintf(logID, 'InitialLearnRate: %.6f\n', initialLearnRate);
fprintf(logID, 'Shuffle: every-epoch\n');
fprintf(logID, 'ValidationFrequency: %d\n', validationFrequency);
fprintf(logID, 'RandXReflection: false\n');
fprintf(logID, 'RandXTranslation: [%d %d]\n', pixelRange);
fprintf(logID, 'RandYTranslation: [%d %d]\n', pixelRange);

%% training vero e proprio
fprintf('\nStarting AlexNet training...\n');

trainingStart = tic;

netTransfer = trainNetwork(augimdsTrain, layers, options);

trainingTime = toc(trainingStart);

fprintf('Training completed in %.2f seconds.\n', trainingTime);

%% test
[lab_pred_te, scores] = classify(netTransfer, augimdsTest);

acc = mean(lab_pred_te == imdsTest.Labels);

fprintf('\nTest Accuracy: %.2f%%\n', acc * 100);

%% confusion matrix
figure;

cm = confusionchart(imdsTest.Labels, lab_pred_te);

cm.Title = 'Confusion Matrix - AlexNet Transfer Learning';
cm.RowSummary = 'row-normalized';
cm.ColumnSummary = 'column-normalized';
cm.Normalization = 'absolute';
cm.FontSize = 12;

%% salva risultati
fprintf(logID, '\n--- TEST RESULTS ---\n');
fprintf(logID, 'Training Time: %.2f seconds\n', trainingTime);
fprintf(logID, 'Test Accuracy: %.2f%%\n', acc * 100);

fprintf(logID, '==================================================\n');

fprintf('\nResults saved to %s\n', logFile);
