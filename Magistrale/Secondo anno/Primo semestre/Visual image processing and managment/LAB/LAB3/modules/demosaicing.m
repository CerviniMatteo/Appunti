function [im] = demosaicing(im)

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

figure;
imshow(im);
title("Bayer Demosaicing - Bilinear Interpolation");
subtitle("RGGB pattern - Reconstruction of RGB channels");

end