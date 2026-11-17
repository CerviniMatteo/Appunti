
clc;
clearvars -except features labels featureConfig
close all;

%% PARAMETERS

featStep = 10;
imsize = 500;
K = 250;

Nim4training = 70;
Ntrain = 15;
Nval = 15;

classes = 0:9;
% Mini-batch K-means
batchSize = 2048;
kmeansEpochs = 20;

% Automatic classifier selection
maxEvaluations = 30;
cvFolds = 5;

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

    features = [];
    labels = [];

    for class = classes
        for nimage = 0:Nim4training-1

            im = imread(['simplicityDB/image.orig/' ...
                num2str(100*class+nimage) '.jpg']);

            im = imresize(im,[imsize imsize]);
            im = rgb2gray(im);

            imfeatures = extractFeatures( ...
                im,pointsPositions,'Method','SURF');

            features = [features; imfeatures];

            labels = [labels;
                repmat(class,size(imfeatures,1),1), ...
                repmat(nimage,size(imfeatures,1),1)];

        end
    end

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

%% MINI-BATCH K-MEANS

disp('Mini-batch K-means')

tic

nFeatures = size(featuresTrain,1);
nDimensions = size(featuresTrain,2);

% Random centroid initialization
initIdx = randperm(nFeatures,K);
C = featuresTrain(initIdx,:);

% Cumulative number of samples assigned to each centroid
clusterCounts = zeros(K,1);

for epoch = 1:kmeansEpochs

    % Shuffle training descriptors
    order = randperm(nFeatures);

    for startIdx = 1:batchSize:nFeatures

        batchIdx = order(startIdx:min(startIdx+batchSize-1,nFeatures));

        batch = featuresTrain(batchIdx,:);

        % Assign descriptors to nearest centroid
        D = pdist2(batch,C);
        [~,assignments] = min(D,[],2);

        % Update only centroids represented in this batch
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

    fprintf('Epoch %d/%d completed\n',epoch,kmeansEpochs);

end

toc

%% BOW TRAINING

disp('Building training BOW')

% Assign all training descriptors to final centroids
D = pdist2(featuresTrain,C);
[~,IDX] = min(D,[],2);

BOW_tr = [];
labels_tr = [];

for class = classes
    for nimage = 0:Ntrain-1

        u = find(labels(idxTrain,1)==class & ...
                 labels(idxTrain,2)==nimage);

        % Corresponding vocabulary assignments
        words = IDX(u);

        H = histcounts(words,0.5:1:K+0.5);
        H = H ./ max(sum(H),1);

        BOW_tr = [BOW_tr; H];
        labels_tr = [labels_tr; class];

    end
end

%% BOW VALIDATION

disp('Building validation BOW')

BOW_val = [];
labels_val = [];

for class = classes
    for nimage = Ntrain:Ntrain+Nval-1

        u = find(labels(idxVal,1)==class & ...
                 labels(idxVal,2)==nimage);

        % Extract descriptors belonging to this image
        imfeatures = features(idxVal,:);
        imageLabels = labels(idxVal,:);

        u = find(imageLabels(:,1)==class & ...
                 imageLabels(:,2)==nimage);

        imfeatures = imfeatures(u,:);

        % Quantization using final vocabulary
        D = pdist2(imfeatures,C);
        [~,words] = min(D,[],2);

        H = histcounts(words,0.5:1:K+0.5);
        H = H ./ max(sum(H),1);

        BOW_val = [BOW_val; H];
        labels_val = [labels_val; class];

    end
end


%% AUTOMATIC CLASSIFIER SELECTION

disp('Automatic classifier selection')

hpoOptions = struct( ...
    'MaxObjectiveEvaluations',maxEvaluations, ...
    'Verbose',1, ...
    'ShowPlots',false, ...
    'KFold',cvFolds);

tic

[bestModel,optimizationResults] = fitcauto( ...
    BOW_tr,labels_tr, ...
    'Learners','auto', ...
    'OptimizeHyperparameters','auto', ...
    'HyperparameterOptimizationOptions',hpoOptions);

toc

disp('Selected classifier:')
disp(bestModel)

disp('Optimization results:')
disp(optimizationResults)

%% VALIDATION CLASSIFICATION

disp('Classifying validation set')

predicted_val = predict(bestModel,BOW_val);

%% VALIDATION PERFORMANCE

CM = confusionmat(labels_val,predicted_val,'Order',classes);

accuracy = sum(diag(CM))/sum(CM(:));

TP = diag(CM);
FP = sum(CM,1)' - TP;
FN = sum(CM,2) - TP;

precision = TP ./ max(TP+FP,eps);
recall = TP ./ max(TP+FN,eps);

F1 = 2 .* precision .* recall ./ ...
    max(precision+recall,eps);

F1_global = mean(F1);

fprintf('\nVALIDATION RESULTS\n');
fprintf('Accuracy: %.2f%%\n',accuracy*100);
fprintf('Macro F1: %.4f\n',F1_global);

%% VALIDATION PLOTS

CM_norm = CM ./ max(sum(CM,2),1);

figure('Name','Validation Performance','Color','w', ...
    'Position',[100 100 1200 550]);

subplot(1,2,1)

imagesc(CM_norm);
colormap(gca,parula);
colorbar;
clim([0 1]);
axis square;

xlabel('Predicted class');
ylabel('True class');
title('Normalized Confusion Matrix');

xticks(1:10);
yticks(1:10);
xticklabels(classes);
yticklabels(classes);

for i = 1:10
    for j = 1:10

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

subplot(1,2,2)

bar(classes,F1,'FaceColor',[0.2 0.55 0.8]);
hold on;

yline(F1_global,'--r', ...
    sprintf('Macro F1 = %.3f',F1_global), ...
    'LineWidth',2);

ylim([0 1]);
xticks(classes);

xlabel('Class');
ylabel('F1-score');
title('F1-score per Class');
grid on;

legend('F1 per class','Macro F1');

sgtitle(sprintf('Automatic Classifier - Validation Accuracy: %.2f%%', ...
    accuracy*100));

%% FINAL TEST

disp('Extracting test BOW')

BOW_te = [];
labels_te = [];

for class = classes
    for nimage = Nim4training:99

        im = imread(['simplicityDB/image.orig/' ...
            num2str(100*class+nimage) '.jpg']);

        im = imresize(im,[imsize imsize]);
        im = rgb2gray(im);

        imfeatures = extractFeatures( ...
            im,pointsPositions,'Method','SURF');

        D = pdist2(imfeatures,C);
        [~,words] = min(D,[],2);

        H = histcounts(words,0.5:1:K+0.5);
        H = H ./ max(sum(H),1);

        BOW_te = [BOW_te; H];
        labels_te = [labels_te; class];

    end
end

% Prediction
predicted_test = predict(bestModel,BOW_te);

% Confusion matrix
CM_test = confusionmat(labels_te,predicted_test, ...
    'Order',classes);

TP = diag(CM_test);
FP = sum(CM_test,1)' - TP;
FN = sum(CM_test,2) - TP;

precision_test = TP ./ max(TP+FP,eps);
recall_test = TP ./ max(TP+FN,eps);

F1_test = 2 .* precision_test .* recall_test ./ ...
    max(precision_test+recall_test,eps);

accuracy_test = sum(TP)/sum(CM_test(:));
F1_global_test = mean(F1_test);

fprintf('\nFINAL TEST RESULTS\n');
fprintf('Accuracy: %.2f%%\n',accuracy_test*100);
fprintf('Macro F1: %.4f\n',F1_global_test);

% Save numerical results
final_results.CM = CM_test;
final_results.accuracy = accuracy_test;
final_results.F1_per_class = F1_test;
final_results.F1_global = F1_global_test;
final_results.precision = precision_test;
final_results.recall = recall_test;
final_results.predicted = predicted_test;
final_results.labels = labels_te;

save('final_test_results.mat','final_results');

% Plot confusion matrix
figure('Name','Final Test Confusion Matrix','Color','w');

chart = confusionchart(labels_te,predicted_test);
chart.Normalization = 'row-normalized';
chart.Title = sprintf('Test Accuracy: %.2f%% - Macro F1: %.4f', ...
    accuracy_test*100,F1_global_test);

saveas(gcf,'final_test_confusion_matrix.png');
savefig(gcf,'final_test_confusion_matrix.fig');

disp('Pipeline completed')
