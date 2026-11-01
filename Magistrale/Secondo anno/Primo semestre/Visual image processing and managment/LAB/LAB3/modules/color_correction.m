function [im] = color_correction(im)
%sRGB colortable
sR = [115 196 93 90 130 99 220 72 195 91 160 229 43 71 176, 238 188 0 ...
    245 200 160 120 83 50]; 
sG = [81 149 123 108 129 191 123 92 84 59 189 161 62 149 48 200 84 126 ...
    245 201 161 121 84 50];
sB = [67 129 157 65 176 171 45 168 98 105 62 41 147 72 56 22 150 166 240 ...
    201 161 121 85 50];

sRGB = [sR(:), sG(:), sB(:)]/255;
%% Crop color table
im_crop = imcrop(im);
im_crop = imresize(im_crop,10);
figure, imshow(im_crop);
[x,y] = ginput(24);
% save coordinate im_crop x y
%% Apply color correction 
% and color correction matrix computation
x=round(x);
y=round(y);
raggio = 1;
RGB = [];
for ii=1:24
    crop = im_crop(y(ii)-raggio:y(ii)+raggio, ...
        x(ii)-raggio:x(ii)+raggio,:);
    crop = reshape(crop,[],3);
    RGB = [RGB; mean(crop)];
end

M = pinv(RGB) * sRGB;
S = size(im);
im = reshape(im,[],3);
im = im * M;
im = reshape(im, S);
figure, imshow(im)
end