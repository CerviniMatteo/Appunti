% lettura e conversione

im1 = im2double(imread('godzilla_chromakey/godzilla_1.jpg'));
im2 = im2double(imread('godzilla_chromakey/godzilla_2.jpg'));
S = size(im1);

% figure(1), imshow(im1)

crop = imcrop(im1); % <--- TBD! probabilmente non basta un singolo crop
modello = reshape(crop,[],3);
modello = unique(modello,'rows');

im1 = reshape(im1,[],3);

M = zeros(size(im1,1),1);

T = 0.1; % <---- TBD!

d = pdist2(im1, modello);
M(min(d,[],2) > T)=1;

M=reshape(M,S(1:2));
im1 = reshape(im1,S);

figure(1), clf
subplot(3,1,1), imshow(im1)
subplot(3,1,2), imshow(M)
subplot(3,1,3), imshow(im2)

composit = im1.*M + im2.*(1-M);
figure(2), imshow(composit)
