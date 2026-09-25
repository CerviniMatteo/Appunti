function out_image = myresize(image, scale) 


if scale == 1
    out_image = image;
    return;
end

size_1 = size(image, 1);
size_2 = size(image, 2);

new_size_1 = size_1 * scale;

new_size_2 = size_2 * scale;

for i = 1:new_size_1
   for j = 1:new_size_2
       r = round(i/scale);
       c = round(j/scale);
       if ndims(image) == 2
            out_image(i,j) = image(r,c);
        else
            out_image(i,j,:) = image(r,c,:);
        end
   end
end

