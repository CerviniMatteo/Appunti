#import "lib.typ": *

#slide("Riepilogo")[
  #table(
    columns: (auto, 1.1fr, 1.7fr, 1.4fr), inset: 7pt, stroke: 0.5pt + luma(200), align: left + horizon,
    fill: (_, row) => if row == 0 { c-in } else { none },
    [*\#*], [*Compito*], [*Idea chiave*], [*Funzioni MATLAB*],
    [1], [Trasferimento del colore], [Rimappa media e dev. standard di Cb e Cr; Y invariata], [`rgb2ycbcr`, `mean`, `std`],
    [2], [Chroma key], [Distanza minima dai colori del modello > T → primo piano; 3 maschere in AND], [`imcrop`, `unique`, `pdist2`],
    [3], [Sottoesposizione], [Maschera da Y filtrato + gamma adattivo; gaussiano vs bilaterale], [`imgaussfilt`, `imbilatfilt`],
    [4], [Pipeline ISP], [RAW → sRGB; denoising con parametri scelti via SSIM YCbCr 4:2:0], [`pinv`, `rgb2hsv`, `ssim`],
    [5], [Object detection], [SURF + matching + affine/RANSAC; riquadro e contorno manuale trasformati], [`detectSURFFeatures`, `matchFeatures`, `estimateGeometricTransform`],
    [6], [Bag of Words], [Griglia densa SURF, mini-batch K-means, `fitcauto`, griglia su featStep, imsize, K], [`extractFeatures`, `pdist2`, `fitcauto`, `confusionmat`],
  )
]
