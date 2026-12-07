CLIP = clipNetwork("resnet50", ModelName='trainedClip');
%% parallel computing
if isempty(gcp('nocreate'))
    parpool('local', feature('numcores'));
end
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
classNames = [
    "a photo of aboriginal people"
    "a photo of a beach"
    "a photo of buildings"
    "a photo of a bus"
    "a photo of dinosaurs"
    "a photo of elephants"
    "a photo of roses"
    "a photo of horses"
    "a photo of mountains"
    "a photo of food"
]; % <--- TBD

%% extract class text embeddings

cls_emb = extractTextEmbeddings(CLIP, classNames);

%% zero-shot classificpation of the text set
pred_class = []; 
feat_te = normalize(feat_te, 2, 'norm');
cls_emb = normalize(cls_emb, 1, 'norm');
for ii = 1:size(feat_te,1)
    %% TBD: normalizzazione emb?
    D = pdist2(feat_te(ii,:), cls_emb', 'euclidean'); % <--- TBD
    u = find(D == min(D));
    pred_class = [pred_class; u(1)-1];
end

acc = sum(pred_class == labeles_te) / numel(labeles_te) * 100

figure;
cm = confusionchart(labeles_te, pred_class);

cm.Title = 'Confusion Matrix - AlexNet Transfer Learning';
cm.RowSummary = 'row-normalized';
cm.ColumnSummary = 'column-normalized';
cm.Normalization = 'absolute';
cm.FontSize = 12;

%%
delete(gcp('nocreate'));