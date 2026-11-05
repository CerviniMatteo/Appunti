%% read images
% template
boxImage = imread("immaginiObjectDetection/elephant.jpg");
boxImage = imgaussfilt(boxImage, 1.5);
% desk
sceneImage = imread("immaginiObjectDetection/clutteredDesk.jpg");

%% keypoint detection
boxPoints = detectSURFFeatures(boxImage);
scenePoints = detectSURFFeatures(sceneImage);

% --- filtro sulla scala: tengo solo i keypoint "grandi" (raggio > soglia) ---
scaleThreshold = 3;   % da regolare: piu' alto = meno texture
boxPoints   = boxPoints(boxPoints.Scale > scaleThreshold);
scenePoints = scenePoints(scenePoints.Scale > scaleThreshold);

figure, imshow(boxImage), hold on
plot(selectStrongest(boxPoints, 400)), hold off;

figure, imshow(sceneImage), hold on
plot(selectStrongest(scenePoints, 100)), hold off;

%% feature extraction e matching
[boxFeatures, boxPoints] = extractFeatures(boxImage, boxPoints);
[sceneFeatures, scenePoints] = extractFeatures(sceneImage, scenePoints);

boxPairs = matchFeatures(boxFeatures, sceneFeatures, 'MatchThreshold', 100);
matchedBoxPoints = boxPoints(boxPairs(:,1),:);
matchedScenePoints = scenePoints(boxPairs(:,2),:);

figure
showMatchedFeatures(boxImage, sceneImage, matchedBoxPoints, ...
    matchedScenePoints, 'montage');

%% stima trasformazione geometrica
[tform, inlierBoxPoints, inlierScenePoints] = ...
    estimateGeometricTransform(matchedBoxPoints, matchedScenePoints, 'affine');

figure
showMatchedFeatures(boxImage, sceneImage, inlierBoxPoints, inlierScenePoints, 'montage');

%% bounding box dell'oggetto nella scena
boxPoly = [1, 1;
    size(boxImage, 2) 1;
    size(boxImage, 2) size(boxImage, 1);
    1 size(boxImage, 1);
    1 1];

newBoxPoly = transformPointsForward(tform, boxPoly);

figure, imshow(sceneImage), hold on
line(newBoxPoly(:, 1), newBoxPoly(:, 2), 'color', 'y')
hold off

%% contorno manuale dell'elefante (ginput)
figure, imshow(boxImage)
[x, y] = ginput(25);

x = [x; x(1)];
y = [y; y(1)];

newBoxPoly = transformPointsForward(tform, [x, y]);

figure, imshow(sceneImage), hold on
line(newBoxPoly(:, 1), newBoxPoly(:, 2), 'color', 'y')
hold off