// =====================================================================
//  config.typ — QUI SI AGGIORNANO FIGURE E RISULTATI
//
//  Figure: sostituisci `none` con il percorso del file, ad es.
//      a5-matches: "figs/matched_features.png",
//  (percorsi relativi a questa cartella). Finché resta `none`, la slide
//  mostra un riquadro tratteggiato "figura da inserire".
//
//  Risultati: sostituisci `none` con il valore (numero o stringa).
//  Finché resta `none`, nelle slide compare "—".
// =====================================================================

#let figs = (
  // Assignment 1 — trasferimento del colore
  a1-src: none,      // porto1.jpg
  a1-ref: none,      // deserto.png
  a1-out: none,      // figure(5): sorgente con i colori del riferimento
  // Assignment 2 — chroma key
  a2-mask: none,     // output/mask_final.png
  a2-seg: none,      // output/segmented_im1.png
  a2-result: none,   // output/result.png
  // Assignment 3 — sottoesposizione
  a3-in: none,       // underexposed.jpg
  a3-gauss: none,    // enhanced_gaussian.png
  a3-bilat: none,    // enhanced_bilateral.png
  // Assignment 4 — pipeline ISP
  a4-clean: none,    // output/immagine_raw_to_srgb.jpg
  a4-noisy: none,    // output/immagine_raw_to_srgb_w_noise.jpg
  a4-surface: none,  // output/ssim_surface.png
  // Assignment 5 — object detection
  a5-box-kp: none,   // output/box_keypoints.png
  a5-scene-kp: none, // output/scene_keypoints.png
  a5-matches: none,  // output/matched_features.png
  a5-inliers: none,  // output/inlier_features.png
  a5-bbox: none,     // output/automatic_bounding_box.png
  a5-contour: none,  // output/manual_contour.png
  // Assignment 6 — Bag of Words
  a6-kgrid: none,    // output/kmeans_grid_stepX_sizeY.png
  a6-test: none,     // output/final_test_performance_stepX_sizeY.png
)

// ---- Assignment 4: parametri ottimi della ricerca a griglia ----
#let isp-results = (
  sigma-r: none,   // degree of smoothing
  sigma-s: none,   // spatial sigma
  ssim: none,      // SSIM massimo (YCbCr 4:2:0)
)

// ---- Assignment 5: conteggi ----
#let obj-results = (
  kp-box: none,    // keypoint SURF sul template
  kp-scene: none,  // keypoint SURF sulla scena
  matches: none,   // coppie dopo matchFeatures
  inliers: none,   // inlier dopo estimateGeometricTransform
)

// ---- Assignment 6: una riga per configurazione completata ----
//  (featStep, imsize, K migliore, classificatore, CV acc %, test acc %, macro F1)
//  Esempio:  (4, 256, 600, "ECOC (SVM)", 71.2, 68.0, 0.67),
#let bow-configs = ((3, 256), (3, 384), (4, 256), (4, 384), (5, 256), (5, 384))
#let bow-results = (
)
