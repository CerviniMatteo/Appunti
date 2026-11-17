clc;
clearvars -except features labels featureConfig
close all;

%% PARAMETERS

featStep = 5;
imsize = 256;

% Split per classe (immagini numerate 0-99)
%   train      : 0-70   (71 immagini)
%   validation : 71-85  (15 immagini)
%   test       : 86-99  (14 immagini)
Ntrain = 70;
Nval = 15;
Nim4training = Ntrain + Nval;   

classes = 0:9;
imgFolder = 'simplicityDB/image.orig/';

% K-means grid search
K_values = [10 50 75 100 150 200 250 300 350 400 500 600 700 800 900 1000];

batchSize = 2048;
kmeansEpochs = 30;

% Automatic classifier selection
maxEvaluations = 10;
cvFolds = 3;

rng(1);

%% FEATURE GRID

disp('Creating feature grid')

[x,y] = meshgrid(featStep:featStep:imsize-featStep);
pointsPositions = [x(:), y(:)];

%% FEATURE EXTRACTION / CACHE

disp('Checking features')

currentConfig = struct( ...
    'featStep',featStep, ...
    'imsize',imsize, ...
    'Nim4training',Nim4training, ...
    'method','SURF');

cacheFile = sprintf('features_SURF_step%d_size%d_N%d.mat', ...
    featStep,imsize,Nim4training);

featuresInMemory = exist('features','var') && ...
    exist('labels','var') && ...
    exist('featureConfig','var') && ...
    ~isempty(features) && ...
    isequal(featureConfig,currentConfig);

if featuresInMemory

    disp('Features recovered from memory')

elseif isfile(cacheFile)

    S = load(cacheFile);

    if isfield(S,'featureConfig') && ...
            isequal(S.featureConfig,currentConfig)

        features = S.features;
        labels = S.labels;
        featureConfig = S.featureConfig;

        disp('Features loaded from cache')

    else
        features = [];
        labels = [];
    end

else
    features = [];
    labels = [];
end

if isempty(features)

    disp('Extracting SURF features')

    tic

    % Celle + concatenazione finale (evita di ridimensionare le matrici
    % a ogni iterazione)
    featCell = cell(numel(classes)*Nim4training,1);
    labCell = cell(numel(classes)*Nim4training,1);
    n = 0;

    for class = classes

        for nimage = 0:Nim4training-1

            imfeatures = extractImageFeatures( ...
                imgFolder,class,nimage,imsize,pointsPositions);

            n = n+1;
            featCell{n} = imfeatures;
            labCell{n} = [ ...
                repmat(class,size(imfeatures,1),1), ...
                repmat(nimage,size(imfeatures,1),1)];

        end
    end

    features = vertcat(featCell{:});
    labels = vertcat(labCell{:});

    toc

    featureConfig = currentConfig;

    save(cacheFile,'features','labels','featureConfig');

end

%% TRAIN / VALIDATION SPLIT

disp('Splitting training and validation')

idxTrain = labels(:,2) < Ntrain;

idxVal = labels(:,2) >= Ntrain & ...
         labels(:,2) < Ntrain+Nval;

featuresTrain = features(idxTrain,:);
labelsTrainDesc = labels(idxTrain,:);

featuresVal = features(idxVal,:);
labelsValDesc = labels(idxVal,:);

%% GRID SEARCH INITIALIZATION

bestF1 = -inf;
bestK = NaN;
bestC = [];
bestModel = [];
bestOptimizationResults = [];

bestValidationCM = [];
bestValidationF1 = [];
bestValidationAccuracy = NaN;

gridResults = zeros(numel(K_values),5);
modelNames = strings(numel(K_values),1);
bestModelName = "";

%% K-MEANS GRID SEARCH

for iK = 1:numel(K_values)

    K = K_values(iK);

    fprintf('\n========================================\n');
    fprintf('TESTING K = %d\n',K);
    fprintf('========================================\n');

    %% MINI-BATCH K-MEANS

    disp('Mini-batch K-means')

    tic

    nFeatures = size(featuresTrain,1);

    % Reproducible initialization
    rng(1);

    initIdx = randperm(nFeatures,K);
    C = featuresTrain(initIdx,:);

    clusterCounts = zeros(K,1);

    for epoch = 1:kmeansEpochs

        order = randperm(nFeatures);

        for startIdx = 1:batchSize:nFeatures

            batchIdx = order(startIdx:min( ...
                startIdx+batchSize-1,nFeatures));

            batch = featuresTrain(batchIdx,:);

            % Assign descriptors to nearest centroid
            D = pdist2(batch,C,'squaredeuclidean');

            [~,assignments] = min(D,[],2);

            % Update active centroids
            activeClusters = unique(assignments);

            for k = activeClusters'

                clusterPoints = batch(assignments==k,:);
                nBatch = size(clusterPoints,1);

                newCount = clusterCounts(k)+nBatch;

                C(k,:) = ( ...
                    clusterCounts(k)*C(k,:) + ...
                    sum(clusterPoints,1)) / newCount;

                clusterCounts(k) = newCount;

            end

        end

        fprintf('K=%d | Epoch %d/%d\n', ...
            K,epoch,kmeansEpochs);

    end

    kmeansTime = toc;

    %% BUILD TRAINING / VALIDATION BOW

    disp('Building training BOW')

    [BOW_tr,labels_tr] = buildBOW( ...
        featuresTrain,labelsTrainDesc, ...
        classes,0:Ntrain-1,C,K);

    disp('Building validation BOW')

    [BOW_val,labels_val] = buildBOW( ...
        featuresVal,labelsValDesc, ...
        classes,Ntrain:Ntrain+Nval-1,C,K);

    %% AUTOMATIC CLASSIFIER SELECTION

    disp('Automatic classifier selection')

    % Nota: fitcauto ottimizza gli iperparametri da solo, quindi non
    % si passa 'OptimizeHyperparameters' (non e' un suo argomento).
    hpoOptions = struct( ...
        'MaxObjectiveEvaluations',maxEvaluations, ...
        'Verbose',0, ...
        'ShowPlots',false, ...
        'KFold',cvFolds);

    tic

    [model,optimizationResults] = fitcauto( ...
        BOW_tr,labels_tr, ...
        'Learners','auto', ...
        'HyperparameterOptimizationOptions',hpoOptions);

    classifierTime = toc;

    modelName = getLearnerName(model);

    %% VALIDATION PERFORMANCE

    disp('Classifying validation set')

    predicted_val = predict(model,BOW_val);

    [CM,F1,accuracy,F1_global] = computeMetrics( ...
        labels_val,predicted_val,classes);

    fprintf('\nRESULTS FOR K = %d\n',K);
    fprintf('Accuracy: %.2f%%\n',accuracy*100);
    fprintf('Macro F1: %.4f\n',F1_global);
    fprintf('K-means time: %.2f s\n',kmeansTime);
    fprintf('Classifier time: %.2f s\n',classifierTime);
    fprintf('Selected classifier: %s\n',modelName);

    %% SAVE GRID SEARCH RESULTS

    gridResults(iK,:) = [K,accuracy,F1_global,kmeansTime,classifierTime];
    modelNames(iK) = modelName;

    %% UPDATE BEST CONFIGURATION

    if F1_global > bestF1

        bestF1 = F1_global;
        bestK = K;

        bestC = C;
        bestModel = model;
        bestModelName = modelName;
        bestOptimizationResults = optimizationResults;

        bestValidationCM = CM;
        bestValidationF1 = F1;
        bestValidationAccuracy = accuracy;

        disp('New best configuration found')

    end

    fprintf('\nBEST SO FAR: K=%d | Macro F1=%.4f | Classifier: %s\n', ...
        bestK,bestF1,bestModelName);

end

%% GRID SEARCH SUMMARY

gridResultsTable = array2table(gridResults, ...
    'VariableNames',{ ...
    'K','Accuracy','MacroF1','KmeansTime','ClassifierTime'});
gridResultsTable.Classifier = modelNames;

disp(' ')
disp('========================================')
disp('GRID SEARCH RESULTS')
disp('========================================')

disp(gridResultsTable)

fprintf('\nBEST CONFIGURATION\n');
fprintf('K: %d\n',bestK);
fprintf('Classifier: %s\n',bestModelName);
fprintf('Validation Accuracy: %.2f%%\n', ...
    bestValidationAccuracy*100);
fprintf('Validation Macro F1: %.4f\n',bestF1);

save('grid_search_results.mat', ...
    'gridResultsTable', ...
    'bestK','bestC','bestModel','bestModelName', ...
    'bestOptimizationResults','bestF1');

%% GRID SEARCH PLOT

figure('Name','K-means Grid Search', ...
    'Color','w','Position',[100 100 1100 450]);

subplot(1,2,1)

plot(K_values,gridResults(:,2)*100, ...
    '-o','LineWidth',2,'MarkerSize',7);
hold on;
xline(bestK,'--r',sprintf('Best K = %d',bestK));

xlabel('Vocabulary size (K)');
ylabel('Accuracy (%)');
title('Validation Accuracy');
grid on;

subplot(1,2,2)

plot(K_values,gridResults(:,3), ...
    '-o','LineWidth',2,'MarkerSize',7);
hold on;
xline(bestK,'--r',sprintf('Best K = %d',bestK));

xlabel('Vocabulary size (K)');
ylabel('Macro F1');
title('Validation Macro F1');
ylim([0 1]);
grid on;

sgtitle('K-means Grid Search');

%% BEST VALIDATION PERFORMANCE (confusion matrix + F1)

figVal = plotPerformance(bestValidationCM,bestValidationF1,bestF1,classes, ...
    'Best Validation Performance', ...
    sprintf('Validation - K=%d - Accuracy: %.2f%%', ...
    bestK,bestValidationAccuracy*100));

%% FINAL TEST

disp(' ')
disp('========================================')
disp('FINAL TEST')
disp('========================================')

disp('Extracting test BOW')

% Test: immagini Nim4training..99 (86-99)
% Solo vocabolario e classificatore migliori
K = bestK;
C = bestC;

testImages = Nim4training:99;

BOW_te = zeros(numel(classes)*numel(testImages),K);
labels_te = zeros(numel(classes)*numel(testImages),1);

row = 0;

for class = classes

    for nimage = testImages

        row = row+1;

        imfeatures = extractImageFeatures( ...
            imgFolder,class,nimage,imsize,pointsPositions);

        if ~isempty(imfeatures)

            D = pdist2(imfeatures,C,'squaredeuclidean');

            [~,words] = min(D,[],2);

            H = accumarray(words,1,[K 1])';

            BOW_te(row,:) = H ./ sum(H);

        end

        labels_te(row) = class;

    end
end

%% TEST CLASSIFICATION

disp('Classifying test set')

predicted_test = predict(bestModel,BOW_te);

%% TEST PERFORMANCE

[CM_test,F1_test,accuracy_test,F1_global_test] = computeMetrics( ...
    labels_te,predicted_test,classes);

TP = diag(CM_test);
FP = sum(CM_test,1)' - TP;
FN = sum(CM_test,2) - TP;

precision_test = TP ./ max(TP+FP,eps);
recall_test = TP ./ max(TP+FN,eps);

fprintf('\nFINAL TEST RESULTS\n');
fprintf('Best K: %d\n',bestK);
fprintf('Classifier: %s\n',bestModelName);
fprintf('Accuracy: %.2f%%\n',accuracy_test*100);
fprintf('Macro F1: %.4f\n',F1_global_test);

%% SAVE NUMERICAL RESULTS

final_results.K = bestK;
final_results.classifier = bestModelName;
final_results.C = bestC;
final_results.CM = CM_test;
final_results.accuracy = accuracy_test;
final_results.F1_per_class = F1_test;
final_results.F1_global = F1_global_test;
final_results.precision = precision_test;
final_results.recall = recall_test;
final_results.predicted = predicted_test;
final_results.labels = labels_te;
final_results.validationMacroF1 = bestF1;
final_results.validationAccuracy = bestValidationAccuracy;
final_results.gridResults = gridResultsTable;

save('final_test_results.mat','final_results');

%% FINAL TEST: CONFUSION MATRIX + F1 HISTOGRAM (stessa figura)

figTest = plotPerformance(CM_test,F1_test,F1_global_test,classes, ...
    'Final Test Performance', ...
    sprintf('Test - K=%d - Accuracy: %.2f%% - Macro F1: %.4f', ...
    bestK,accuracy_test*100,F1_global_test));

exportgraphics(figTest,'final_test_performance.png','Resolution',300);
savefig(figTest,'final_test_performance.fig');

disp(' ')
disp('Pipeline completed successfully')

%% LOCAL FUNCTIONS

function imfeatures = extractImageFeatures( ...
    imgFolder,class,nimage,imsize,pointsPositions)

    im = imread([imgFolder num2str(100*class+nimage) '.jpg']);

    im = imresize(im,[imsize imsize]);

    if size(im,3) == 3
        im = rgb2gray(im);
    end

    imfeatures = extractFeatures(im,pointsPositions,'Method','SURF');

end

function [BOW,imageLabels] = buildBOW( ...
    features,descriptorLabels,classes,imageNumbers,C,K)

    nImages = numel(classes)*numel(imageNumbers);

    BOW = zeros(nImages,K);
    imageLabels = zeros(nImages,1);

    row = 0;

    for class = classes

        for nimage = imageNumbers

            row = row+1;

            idx = descriptorLabels(:,1)==class & ...
                  descriptorLabels(:,2)==nimage;

            imfeatures = features(idx,:);

            if ~isempty(imfeatures)

                D = pdist2( ...
                    imfeatures,C,'squaredeuclidean');

                [~,words] = min(D,[],2);

                H = accumarray(words,1,[K 1])';

                BOW(row,:) = H ./ sum(H);

            end

            imageLabels(row) = class;

        end
    end
end

function name = getLearnerName(model)

    name = class(model);

    % Per problemi multiclasse fitcauto puo' restituire un ECOC:
    % in quel caso mostro anche il learner binario usato
    if isa(model,'ClassificationECOC') && ~isempty(model.BinaryLearners)
        binaryName = regexprep(class(model.BinaryLearners{1}),'^.*\.','');
        name = sprintf('%s (%s)',name,binaryName);
    end

end

function [CM,F1,accuracy,F1_global] = computeMetrics(trueLabels,predicted,classes)

    CM = confusionmat(trueLabels,predicted,'Order',classes);

    TP = diag(CM);
    FP = sum(CM,1)' - TP;
    FN = sum(CM,2) - TP;

    precision = TP ./ max(TP+FP,eps);
    recall = TP ./ max(TP+FN,eps);

    F1 = 2 .* precision .* recall ./ max(precision+recall,eps);

    accuracy = sum(TP)/sum(CM(:));
    F1_global = mean(F1);

end

function fig = plotPerformance(CM,F1,F1_global,classes,figName,figTitle)

    nC = numel(classes);

    CM_norm = CM ./ max(sum(CM,2),1);

    fig = figure('Name',figName,'Color','w', ...
        'Position',[100 100 1200 550]);

    % Confusion matrix (row-normalized)
    subplot(1,2,1)

    imagesc(CM_norm);
    colormap(gca,parula);
    colorbar;
    clim([0 1]);
    axis square;

    xlabel('Predicted class');
    ylabel('True class');
    title('Normalized Confusion Matrix');

    xticks(1:nC);
    yticks(1:nC);
    xticklabels(classes);
    yticklabels(classes);

    for i = 1:nC
        for j = 1:nC

            if CM_norm(i,j) > 0.5
                txtColor = 'k';
            else
                txtColor = 'w';
            end

            text(j,i,sprintf('%.2f',CM_norm(i,j)), ...
                'HorizontalAlignment','center', ...
                'Color',txtColor,'FontWeight','bold');

        end
    end

    % F1 per class
    subplot(1,2,2)

    bar(classes,F1,'FaceColor',[0.2 0.55 0.8]);
    hold on;
    yline(F1_global,'--r', ...
        sprintf('Macro F1 = %.3f',F1_global),'LineWidth',2);

    ylim([0 1]);
    xticks(classes);

    xlabel('Class');
    ylabel('F1-score');
    title('F1-score per Class');
    grid on;

    legend('F1 per class','Macro F1');

    sgtitle(figTitle);

end