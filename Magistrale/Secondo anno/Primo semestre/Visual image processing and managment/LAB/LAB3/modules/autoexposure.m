function [im] = autoexposure(im)

%% Reuse the clean image values if already in the workspace
if evalin('base', 'exist("ae_pMin", "var") && exist("ae_pMax", "var")')

    pMin = evalin('base', 'ae_pMin');
    pMax = evalin('base', 'ae_pMax');
    fprintf("Autoexposure: loaded from workspace | pMin = %.5f | pMax = %.5f\n", ...
        pMin, pMax);

else

    % First call (clean image): compute the black and white points
    pMin = prctile(im(:), 0.1);
    pMax = prctile(im(:), 99.9);

    % Store them so the noisy image can reuse the same values
    assignin('base', 'ae_pMin', pMin);
    assignin('base', 'ae_pMax', pMax);
    fprintf("Autoexposure: computed and saved | pMin = %.5f | pMax = %.5f\n", ...
        pMin, pMax);

end

%% Linear stretching (same offset and gain for all channels)
if pMax > pMin
    im = (im - pMin) / (pMax - pMin);
end

%% Clip values to [0, 1]
im = min(max(im, 0), 1);

end