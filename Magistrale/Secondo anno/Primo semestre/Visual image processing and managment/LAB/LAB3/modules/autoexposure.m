function [im] = autoexposure(im)

%% Gain unico: il 99.9° percentile diventa il bianco
pMax = prctile(im(:), 99.9);
im = im / pMax;

%% Clip di sicurezza
im = min(max(im, 0), 1);

end