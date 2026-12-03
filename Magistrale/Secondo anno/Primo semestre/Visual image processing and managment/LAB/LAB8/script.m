CLIP = clipNetwork("resnet50", ModelName='trainedClip');
%% parallel computing
if isempty(gcp('nocreate'))
    parpool('local', feature('numcores'));
end
%% ex 1
I = imread("kobi.png");
imshow(I);
classNames = ["birds","bee", "cat", "dog"];
[predClass, scores] = classify(CLIP, I, classNames);

%% ex 1
I = imread("peppers.png");
imshow(I);
classNames = ["birdsa", "a table with peppe", "cat", "dog"];
[predClass, scores] = classify(CLIP, I, classNames);

%% estrazione embedding immagini tr
indir = 'simplicityDB/image.orig/';

feat_te = [];
labeles_tr = [];
Nim4tr = 70;
tic
for class = 0:9
    for nimage = 0:9
        disp([num2str(class) '-' num2str(nimage)]);
        im = imread([indir num2str(100*class+nimage) '.jpg']);
        feat_tmp = extractImageEmbeddings(CLIP, im);
        feat_te = [feat_te; feat_tmp'];
        labeles_tr = [labeles_tr;class];
    end
end
toc

%% estrazione embedding immagini te
indir = 'simplicityDB/image.orig/';

feat_te = [];
labeles_te = [];
Nim4tr = 70;
tic
for class = 0:9
    for nimage = 0:9
        disp([num2str(class) '-' num2str(nimage)]);
        im = imread([indir num2str(100*class+nimage) '.jpg']);
        feat_tmp = extractImageEmbeddings(CLIP, im);
        feat_te = [feat_te; feat_tmp'];
        labeles_te = [labeles_te;class];
    end
end
toc

%% classes definition
classNames = ["bird", "cat", "dog", "horse", "sheep", "cow", "bear", ...
    "giraffe", "zebra", "elephant"]; % <--- TBD

%% extract class text embeddings

cls_emb = extractTextEmbedding(CLIP, classNames);

%% zero-shot classificpation of the text set
pred_class = [];
for ii = 1:size(feat_te,1)
    %% TBD: normalizzazione emb?
    D = []; % <--- TBD
    u = find(D == min(D));
    pred_class = [pred_class; u(1)-1];
end

acc = numel(find(pred_class == labeles_te / numel(labeles_te)))

figure;
cm = confusionchart(labels_te, pred_class);

cm.Title = 'Confusion Matrix - AlexNet Transfer Learning';
cm.RowSummary = 'row-normalized';
cm.ColumnSummary = 'column-normalized';
cm.Normalization = 'absolute';
cm.FontSize = 12;