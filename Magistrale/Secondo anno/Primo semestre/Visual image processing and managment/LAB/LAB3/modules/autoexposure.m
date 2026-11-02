function [im] = autoexposure(im)
im = im ./ max(im(:));
end