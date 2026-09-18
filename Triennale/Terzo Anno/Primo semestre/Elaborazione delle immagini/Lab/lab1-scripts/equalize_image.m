function equalized = equalize_image(image)

    % La CDF è già normalizzata dalla nostra funzione
    cdf = mycumulativehist(image);

    % Creo la mappatura 0-255
    mapping = round(255 * cdf);

    % Immagine equalizzata
    equalized = zeros(size(image), 'uint8');

    % Applico la mappatura
    for i = 1:size(image,1)
        for j = 1:size(image,2)

            pixel = image(i,j);

            equalized(i,j) = mapping(double(pixel) + 1);

        end
    end

end