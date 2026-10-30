clear, clc;
%% lettura immagine
im = imread('IMG_1295ss.tiff');
figure(1), imshow(im)

%% conversione in double nel range [0 1]
im = im2double(im);

%% autoexposure (finto)
im = im./max(im(:));
figure(2), clf, imshow(im)

%% demosaicing
% configurazione del sensore
% R G R G
% G B G B
% R G R G
% G B G B
% ---->> TODO: implementare interpolazione
R = zeros(size(im,1), size(im,2));
G = zeros(size(im,1), size(im,2));
B = zeros(size(im,1), size(im,2));

for i = 2:size(im,1)-1
    for j = 2:size(im,2)-1
        if mod(i,2) == 1 && mod(j,2) == 1
            % Pixel rosso
            R(i,j) = im(i,j);
            G(i,j) = (im(i-1,j) + im(i+1,j) + ...
                im(i,j-1) + im(i,j+1))/4;
            B(i,j) = (im(i-1,j-1) + im(i-1,j+1) + ...
                im(i+1,j-1) + im(i+1,j+1))/4;

        elseif mod(i,2) == 0 && mod(j,2) == 0
            % Pixel blu
            B(i,j) = im(i,j);
            G(i,j) = (im(i-1,j) + im(i+1,j) + ...
                im(i,j-1) + im(i,j+1))/4;
            R(i,j) = (im(i-1,j-1) + im(i-1,j+1) + ...
                im(i+1,j-1) + im(i+1,j+1))/4;

        else
            % Pixel verde
            G(i,j) = im(i,j);

            if mod(i,2) == 1
                % Verde sulla riga R
                R(i,j) = (im(i,j-1) + im(i,j+1))/2;
                B(i,j) = (im(i-1,j) + im(i+1,j))/2;
            else
                % Verde sulla riga B
                R(i,j) = (im(i-1,j) + im(i+1,j))/2;
                B(i,j) = (im(i,j-1) + im(i,j+1))/2;
            end
        end
    end
end

im = cat(3, R, G, B);
figure(3),
imshow(im);

%% AWB
% ----->> TODO: implementare WhitePatch o WhitePoint o MaxRGB
maxRGB = [max(im(:,:,1), [], "all"), ...
    max(im(:,:,2), [], "all"), ...
    max(im(:,:,3), [], "all")]
im(:,:,1) = im(:,:,1) / maxRGB(1);
im(:,:,2) = im(:,:,2) / maxRGB(2);
im(:,:,3) = im(:,:,3) / maxRGB(3);

figure(4), imshow(im);

%% Color Correction
% ----> TODO: matrice 24x3 da prendere da articolo dei vari valori della 
% colorchecker e dividerli per 255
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
%%
x=round(x);
y=round(y);
raggio = 2.5; % ----> TBD: settare il valore dell'intorno su cui fare la media
RGB = [];
for ii=1:24
    crop = im_crop(y(ii)-raggio:y(ii)+raggio, ...
        x(ii)-raggio:x(ii)+raggio,:);
    crop = reshape(crop,[],3);
    RGB = [RGB; mean(crop)];
end
% ------> TBD: calcolare la matrice M
M = pinv(RGB) * sRGB;
S = size(im);
im = reshape(im,[],3);
im = im * M;
im = reshape(im, S);
figure, imshow(im)

%% tone mapping / image enhancement
Sfactor = 0.9; % ----> TODO: modificare il fattore per aumento saturazione
im = rgb2hsv(im);
im(:,:,2) = im(:,:,2) * Sfactor;
im = hsv2rgb(im);
figure, imshow(im);

%% compressione jpeg e salvataggio
imwrite(im2uint8(im),'immagine_raw_to_srgb.jpg');