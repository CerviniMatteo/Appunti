
%% OBJECT DETECTION USING SURF FEATURES AND AFFINE TRANSFORMATION

clear;
close all;
clc;

%% output folder

outputFolder = 'output';

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

pointsFile = fullfile(outputFolder, 'boxPoints.mat');

%% read images

% Template: object to detect
boxImage = imread("immaginiObjectDetection/elephant.jpg");

% Scene: image containing the object
sceneImage = imread("immaginiObjectDetection/clutteredDesk.jpg");

%% keypoint detection

boxPoints = detectSURFFeatures(boxImage, ...
    'MetricThreshold', 20, ...
    'NumOctaves', 16, ...
    'NumScaleLevels', 32);

scenePoints = detectSURFFeatures(sceneImage, ...
    'MetricThreshold', 1, ...
    'NumOctaves', 16, ...
    'NumScaleLevels', 32);

% Display strongest keypoints

figure('Name', 'Template keypoints');
imshow(boxImage), hold on
plot(selectStrongest(boxPoints, 400));
hold off

exportgraphics(gcf, fullfile(outputFolder, 'box_keypoints.png'));

figure('Name', 'Scene keypoints');
imshow(sceneImage), hold on
plot(selectStrongest(scenePoints, 400));
hold off

exportgraphics(gcf, fullfile(outputFolder, 'scene_keypoints.png'));

%% feature extraction and matching

[boxFeatures, boxPoints] = extractFeatures(boxImage, boxPoints, ...
    'Method', 'SURF');

[sceneFeatures, scenePoints] = extractFeatures(sceneImage, scenePoints, ...
    'Method', 'SURF');

boxPairs = matchFeatures(boxFeatures, sceneFeatures, ...
    'MatchThreshold', 100, ...
    'MaxRatio', 0.9, ...
    'Unique', false, ...
    'Method', 'Exhaustive');

matchedBoxPoints = boxPoints(boxPairs(:,1),:);
matchedScenePoints = scenePoints(boxPairs(:,2),:);

figure('Name', 'Matched features');
showMatchedFeatures(boxImage, sceneImage, ...
    matchedBoxPoints, matchedScenePoints, 'montage');

exportgraphics(gcf, fullfile(outputFolder, 'matched_features.png'));

%% estimate geometric transformation

[tform, inlierBoxPoints, inlierScenePoints] = ...
    estimateGeometricTransform(matchedBoxPoints, matchedScenePoints, ...
    'affine', ...
    'MaxDistance', 15, ...
    'Confidence', 99, ...
    'MaxNumTrials', 2000);

figure('Name', 'Inlier features');
showMatchedFeatures(boxImage, sceneImage, ...
    inlierBoxPoints, inlierScenePoints, 'montage');

exportgraphics(gcf, fullfile(outputFolder, 'inlier_features.png'));

%% automatic bounding box detection

boxPoly = [1, 1;
    size(boxImage, 2), 1;
    size(boxImage, 2), size(boxImage, 1);
    1, size(boxImage, 1);
    1, 1];

automaticBoxPoly = transformPointsForward(tform, boxPoly);

figure('Name', 'Automatic bounding box');
imshow(sceneImage), hold on

line(automaticBoxPoly(:,1), automaticBoxPoly(:,2), ...
    'Color', 'y', 'LineWidth', 2);

hold off

exportgraphics(gcf, fullfile(outputFolder, 'automatic_bounding_box.png'));

%% manual contour selection (ginput)

if isfile(pointsFile)

    % Load previously selected points
    load(pointsFile, 'x', 'y');

    fprintf('Loaded previously selected points.\n');

else

    % Select 25 points manually on the template
    figure('Name', 'Select object contour');
    imshow(boxImage);

    [x, y] = ginput(40);

    % Close polygon
    x = [x; x(1)];
    y = [y; y(1)];

    % Save selected points
    save(pointsFile, 'x', 'y');

    fprintf('Selected points saved to %s.\n', pointsFile);

end

%% transform manual contour into scene coordinates

manualBoxPoly = transformPointsForward(tform, [x, y]);

%% display transformed manual contour

figure('Name', 'Manual object contour');
imshow(sceneImage), hold on

line(manualBoxPoly(:,1), manualBoxPoly(:,2), ...
    'Color', 'y', 'LineWidth', 2);

hold off

exportgraphics(gcf, fullfile(outputFolder, 'manual_contour.png'));

%% save numerical results

save(fullfile(outputFolder, 'results.mat'), ...
    'tform', ...
    'boxPoints', 'scenePoints', ...
    'boxFeatures', 'sceneFeatures', ...
    'boxPairs', ...
    'matchedBoxPoints', 'matchedScenePoints', ...
    'inlierBoxPoints', 'inlierScenePoints', ...
    'boxPoly', 'automaticBoxPoly', ...
    'x', 'y', 'manualBoxPoly');

fprintf('\nAll results saved in the "%s" folder.\n', outputFolder);
