disp('creazioe griglia');
pointsPositions = [];
featStep = 30; % <--- TBD
imsize = 500; % <--- TBD
for ii = featStep:featStep:imsize-featStep
    for jj = featStep:featStep:imsize-featStep
        pointsPositions = [pointsPositions; ii jj];
    end
end

%%
disp('estrazione feature');

Nim4training = 70; % TBD, fix nel caso di necessità del validation set
features = [];
lables = [];

tic
for class=0:9
    for nimage=0:Nim4training-1
        im = imread(['simplicityDB/image.orig/' num2str(100*class + nimage) '.jpg']);
        im = imresize(im, [imsize, imsize]); % TBD: provare crop invece che stretch
        im = rgb2gray(im);
        [imfeatures, dontcare] = extractFeatures(im, pointsPositions, 'Method', 'SURF');
        features = [features; imfeatures];
        lables = [lables; repmat(class, size(imfeatures, 1), 1) repmat(nimage, size(imfeatures, 1), 1)];
    end
end
toc

%% creazione del vocabolario
disp('kmeans')
K = 100; % TBD
tic
[IDX, C] = kmeans(features, K);
toc

%% istogrammi BOW training
disp('rappresentazione BOW training');
BOW_tr = [];
lables_tr = [];

for class = 0:9
    for nimage = 0:Nim4training-1
        u = find(lables(:,1) == class & lables(:,2) == nimage);
        imfeaturesIDX = IDX(u);
        H = hist(imfeaturesIDX, 1:K);
        H = H./sum(H);
        BOW_tr = [BOW_tr; H];
        lables_tr = [lables_tr; class];
    end
end

%% classificazione mediante SVM
% input: BOW_tr e lables_tr
% TBD

%% istrogrammi BOW test
disp('classificazioni BOW test');
BOW_te = [];
lables_te = [];

tic
for class = 0:9
    for nimage = Nim4training:99

        im = imread(['simplicityDB/image.orig/' num2str(100*class + nimage) '.jpg']);
        im = imresize(im, [imsize, imsize]); % TBD: provare crop invece che stretch
        im = rgb2gray(im);
        [imfeatures, dontcare] = extractFeatures(im, pointsPositions, 'Method', 'SURF');

        D = pdist2(imfeatures, C);
        [dontcare, words] = min(D,[],2);
        
        H = hist(words, 1:K);
        H = H./sum(H);
        BOW_te = [BOW_te; H];
        lables_te = [lables_te; class];
    end
end
toc

%% classificazione del test set
%TBD! aggiungere classificatore
disp('classificazione test set');
predicted_class = [];

tic
for ii = 1:size(BOW_te, 1)
    H = BOW_te(ii,:);
    DH = pdist2(H, BOW_tr);
    u  = find(DH == min(DH));
    u = u(1);
    predicted_class = [predicted_class; lables_tr(u)];
    end
toc

%% misurazione performance
CM = confusionmat(lables_te, predicted_class);
CM = CM./repmat(sum(CM,2),1,size(CM,2));
figure;
chart = confusionchart(lables_te, predicted_class);

chart.Normalization = 'row-normalized';
chart.Title = 'Normalized Confusion Matrix';
accuracy = mean(diag(CM))