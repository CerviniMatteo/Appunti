function [im] = autoexposure(im)

im = im./max(im(:));
figure(1), clf, imshow(im)

%% Clip di sicurezza
im = min(max(im, 0), 1);

end