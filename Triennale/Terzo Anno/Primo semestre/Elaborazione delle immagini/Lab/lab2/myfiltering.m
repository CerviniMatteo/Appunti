function out_filtered = myfiltering(image,filter) 

out_filtered = ones(size(image)); 

filter = rot90(filter, 2); 

for i = 1:size(image, 1) 
    for j = 1:size(image, 2) 
        contribute = 0; 
        for k = 1:size(filter, 1) 
            for l = 1:size(filter, 2) 
                if ((i-k) >= 1 && (j-l) >= 1) && ... 
                        ((i+k) <= size(image,1) && (j+l) <= size(image,2))
                    contribute = contribute + (image((i-k),(j-l)) * filter(k,l)); 
                end 
            end 
        end 
        out_filtered(i,j) = contribute; 
    end 
end 
end