
function out_filtered = myfiltering(image, filter)

    filter = rot90(filter, 2);
    
    for i = 1:size(image,1)
        for j = 1:size(image,2)
    
            contribute = 0;
    
            half = floor(size(filter,1)/2);
      
            for h = 1:size(filter,1)     
                l = i - half + h - 1;            
                for k = 1:size(filter,2)            
                    s = j - half + k - 1;
                    if(l >= 1 && s >= 1 && l <= size(image, 1) && s <= size(image, 2))
                        contribute = contribute + image(l,s) * filter(h,k);
                    end
                 end
            end
    
            out_filtered(i,j) = contribute;
    
        end
    end
end

