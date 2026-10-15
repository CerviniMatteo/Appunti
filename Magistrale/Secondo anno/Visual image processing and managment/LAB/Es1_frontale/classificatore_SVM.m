
function classificatore_SVM(img_name, area_name)

img = im2double(imread(img_name));
lab = rgb2lab(img);

intorno = rgb2lab(im2double(imread(area_name)));

a = lab(:,:,2);
a_intorno = intorno(:,:,2);

% Negative samples: background
negative = a_intorno(:);

% Threshold from the mean background value
threshold = std(a_intorno(:));

% Positive samples: pixels below the threshold
positive = a(a < threshold);

% Balance the training set
n = min(numel(positive), numel(negative));

rng(1);
positive = positive(randperm(numel(positive), n));
negative = negative(randperm(numel(negative), n));

% Training dataset
X = [positive; negative];
Y = [ones(n,1); -ones(n,1)];

% Train SVM
model = fitcsvm(X, Y, ...
    KernelFunction="linear", ...
    Standardize=true);

% Classify image pixels
labels = predict(model, a(:));
segmented = reshape(labels == 1, size(a));

% Keep classified pixels, set the others to black
output = img;
output(repmat(~segmented, [1 1 3])) = 0;

figure;
imshow(segmented);
title("SVM - Blue pixel classification");

figure;
imshow(output);
title("Segmented image");

figure;
imshow(img-segmented);
title("Segmented image");

end
