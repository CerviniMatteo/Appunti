function out_filtered = mymaxfilter(image,neighborhood) 
        
    if mod(neighborhood, 1) ~= 0
        error('neighborhood deve essere un numero intero');
    end
  
    for i = 1:size(image,1)
        for j = 1:size(image,2)
    
            half = floor(neighborhood/2);
      
            max = -1;
            for h = 1:neighborhood     
                l = i - half + h - 1;            
                for k = 1:neighborhood            
                    s = j - half + k - 1;
                    if(l >= 1 && s >= 1 && l <= size(image, 1) && s <= size(image,2))
                        if(image(l,s) > max)
                            max = image(l,s);
                        end
                    end
                 end
            end
    
            out_filtered(i,j) = max;
    
        end
    end
end

