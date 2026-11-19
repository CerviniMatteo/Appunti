net = alexnet;
analyzeNetwork(net);

%%
sz = net.Layers(1).InputSize;
layer = 'conv2';

%%
im = imread('peppers.png');
figure,imshow(im);

im = double(imresize(im,sz(1:2)));
feat = activations(net, im,layer);

figure,clf
for ii=1:25
    subplot(5,5,ii)
    imagesc(feat(:,:,ii)), colormap gray, drawnow;
end

%%
endlayer = 'fc7';
indir = 'simplicityDB/image.orig/';
feat_tr = [];
labels_tr = [];
Nim4tr = 70;
tic
for class = 0:9
    for nimage = 0:Nim4tr-1
        disp([num2str(class) '-' num2str(nimage)])
        im = double(imread([indir num2str(100*class+nimage) '.jpg']));
        im = imresize(im, sz(1:2));
        feat_tmp = activations(net, im, layer, 'OutputAs', 'rows');
        feat_tr = [feat_tr; feat_tmp];
        labels_tr = [labels_tr; class];
    end
end
toc

    %% FEATURE EXTRACTION - TEST

    feat_te = [];
    labels_te = [];

    tic
    for class = 0:9
        for nimage = Nim4tr:99

            disp([num2str(class) '-' num2str(nimage)])

            im = double(imread([indir num2str(100*class+nimage) '.jpg']));
            im = imresize(im, sz(1:2));

            feat_tmp = activations(net, im, layer, 'OutputAs', 'rows');

            feat_te = [feat_te; feat_tmp];
            labels_te = [labels_te; class];

        end
    end
    toc

    %% L2 NORMALIZATION

    feat_tr = feat_tr ./ vecnorm(feat_tr, 2, 2);
    feat_te = feat_te ./ vecnorm(feat_te, 2, 2);

    %% 1-NN CLASSIFICATION

    D = pdist2(feat_te, feat_tr, 'euclidean');

    [~, idx_pred_te] = min(D, [], 2);

    lab_pred_te = labels_tr(idx_pred_te);

    %% ACCURACY

    accuracy = mean(lab_pred_te == labels_te);

    fprintf('Test Accuracy: %.2f%%\n', accuracy * 100);