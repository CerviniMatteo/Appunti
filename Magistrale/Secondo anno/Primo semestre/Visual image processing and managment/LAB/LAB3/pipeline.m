function [im] = pipeline(im)
%% autoexposure (finto)
im = autoexposure(im);

%% demosaicing
% configurazione del sensore
% R G R G
% G B G B
% R G R G
% G B G B
% ---->> TODO: implementare interpolazione
im = demosaicing(im);
%% AWB
% ----->> TODO: implementare WhitePatch o WhitePoint o MaxRGB
im =  AWB_maxRGB(im);

%% Color Correction
% ----> TODO: 
% 1. matrice 24x3 da prendere da articolo dei vari valori della 
% 2. colorchecker e dividerli per 255
% 3. cropping della color table
% 4. calcolo della CCM
% 5. applicazione all'immagin della CCM
im = color_correction(im);

%% tone mapping / image enhancement
% ----> TODO: modificare il fattore per aumento saturazione
im =  tone_mapping(im);