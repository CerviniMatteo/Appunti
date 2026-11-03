function [im] = autoexposure(im)

    pMin = prctile(im(:), 1);
    pMax = prctile(im(:), 99);

    % Contrast stretching (con margine del 10% per evitare la sovraesposizione)
    im = (im - pMin) ./ (pMax - pMin) * 0.9;

    % Clip values to [0, 1]
    im = min(max(im, 0), 1);

end