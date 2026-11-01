function [im] = autoexposure(im)
im = im./max(im(:));
figure, clf, imshow(im) 
end