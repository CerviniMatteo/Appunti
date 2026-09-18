function histogram = myhistogram(image)

    if isa(image, 'double')
        image = im2uint8(image);
    elseif isa(image, 'uint16')
        image = im2uint8(image);
    elseif ~isa(image, 'uint8')
        error("Tipo di immagine non supportato");
    end

    image = im2gray(image);

    histogram = zeros(1, 256);

    for i = 1:size(image, 1)
        for j = 1:size(image, 2)

            pixel = image(i,j);

            histogram(double(pixel) + 1) = histogram(double(pixel) + 1) + 1;
        end
    end
end