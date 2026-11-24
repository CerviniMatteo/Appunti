#import "lib.typ": *

#slide("Object detection con SURF: pipeline", sec: "Assignment 5")[
  #text(size: 11pt, fill: muted)[1 · Keypoint e descrittori (template e scena)]
  #grid(
    columns: (1fr, 1fr), gutter: 14pt,
    flow(
      node(kind: "in", sub: [`elephant.jpg`])[Template],
      node(sub: [soglia 20])[`detectSURFFeatures`],
      node(sub: [64 valori per punto])[`extractFeatures` SURF],
      gap: 2pt,
    ),
    flow(
      node(kind: "in", sub: [`clutteredDesk.jpg`])[Scena],
      node(sub: [soglia 1: più punti])[`detectSURFFeatures`],
      node(sub: [64 valori per punto])[`extractFeatures` SURF],
      gap: 2pt,
    ),
  )
  #v(4pt)
  #align(center)[#text(size: 15pt, fill: navy)[↓]]
  #text(size: 11pt, fill: muted)[2 · Corrispondenze e geometria]
  #flow(
    node(sub: [esaustivo, MaxRatio 0.9])[`matchFeatures`],
    node(sub: [coppie template ↔ scena])[punti corrispondenti],
    node(kind: "key", sub: [RANSAC, MaxDistance 15])[`estimateGeometricTransform` (affine)],
    node(sub: [matrice `tform` + inlier])[trasformazione],
  )
  #v(4pt)
  #align(center)[#text(size: 15pt, fill: navy)[↓]]
  #text(size: 11pt, fill: muted)[3 · Localizzazione]
  #flow(
    node(sub: [4 angoli del template, 5 punti])[`boxPoly`],
    node[`transformPointsForward(tform, …)`],
    node(kind: "out")[riquadro giallo sulla scena],
  )
]

#slide("Object detection: parametri e trasformazione affine", sec: "Assignment 5")[
  #grid(
    columns: (1.15fr, 1fr), gutter: 16pt,
    [
      #table(
        columns: (auto, 1fr), inset: 6pt, stroke: 0.5pt + luma(200), align: left + horizon,
        fill: (_, row) => if row == 0 { c-in } else { none },
        [*Fase*], [*Parametri scelti*],
        [Detection], [`MetricThreshold` 20 (template) e 1 (scena); `NumOctaves` 16; `NumScaleLevels` 32],
        [Matching], [`MatchThreshold` 100; `MaxRatio` 0.9; `Unique` false; metodo `Exhaustive`],
        [Trasformazione], [`'affine'`; `MaxDistance` 15 px; `Confidence` 99; `MaxNumTrials` 2000],
      )
      #v(8pt)
      #grid(
        columns: (1fr, 1fr, 1fr, 1fr), gutter: 6pt,
        card(accent: blue)[#text(size: 9pt, fill: muted)[keypoint template] \ #text(size: 16pt, weight: "bold")[#val(obj-results.kp-box)]],
        card(accent: blue)[#text(size: 9pt, fill: muted)[keypoint scena] \ #text(size: 16pt, weight: "bold")[#val(obj-results.kp-scene)]],
        card(accent: orange)[#text(size: 9pt, fill: muted)[coppie] \ #text(size: 16pt, weight: "bold")[#val(obj-results.matches)]],
        card(accent: teal)[#text(size: 9pt, fill: muted)[inlier] \ #text(size: 16pt, weight: "bold")[#val(obj-results.inliers)]],
      )
    ],
    [
      #align(center)[
        #box(width: 9cm, height: 5.4cm, {
          place(top + left, dx: 0.2cm, dy: 1.4cm, rect(width: 2.2cm, height: 1.6cm, fill: c-in, stroke: 1.2pt + blue, radius: 2pt))
          place(top + left, dx: 0.45cm, dy: 3.1cm, text(size: 9pt, fill: blue)[template])
          place(top + left, dx: 2.55cm, dy: 1.7cm, text(size: 15pt, fill: navy)[→])
          place(top + left, dx: 3.2cm, dy: 0.1cm, rect(width: 5.7cm, height: 4.9cm, fill: rgb("#fafafa"), stroke: 1pt + luma(190), radius: 4pt))
          place(top + left, dx: 3.2cm, dy: 0.1cm, polygon(
            fill: c-key, stroke: 1.6pt + orange,
            (1.0cm, 1.2cm), (3.9cm, 0.7cm), (4.5cm, 3.0cm), (1.5cm, 3.7cm),
          ))
          place(top + left, dx: 4.6cm, dy: 4.2cm, text(size: 9pt, fill: orange)[affine nella scena])
        })
      ]
      #v(4pt)
      #card(accent: navy)[
        L'affine (6 gradi di libertà: traslazione, rotazione, scala, taglio) porta ogni punto del template nella scena. RANSAC scarta le corrispondenze errate: restano gli *inlier* entro 15 px.
      ]
    ],
  )
]

#slide("Object detection: contorno manuale", sec: "Assignment 5")[
  #flow(
    node(kind: "in", sub: [`ginput(40)` sul template])[Clic sul contorno dell'oggetto],
    node(sub: [x(1), y(1) riaggiunto in coda])[chiudi il poligono],
    node(sub: [`output/boxPoints.mat`])[salva i punti],
    node(kind: "key", sub: [`transformPointsForward`])[applica `tform`],
    node(kind: "out")[contorno nella scena],
  )
  #v(10pt)
  #grid(
    columns: (1fr, 1fr), gutter: 12pt,
    card(title: "Riquadro automatico vs contorno manuale", accent: orange)[
      Il riquadro giallo usa solo i 4 angoli del template: racchiude l'oggetto in un rettangolo. Il contorno manuale usa 40 punti sul profilo reale e viene trasformato con la *stessa* `tform`.
    ],
    card(title: "Riuso dei punti", accent: teal)[
      Se `boxPoints.mat` esiste, i punti vengono ricaricati e non servono nuovi clic. Tutti i risultati (`tform`, punti, coppie, inlier, contorni) sono salvati in `results.mat`.
    ],
  )
  #v(8pt)
  #text(size: 11pt, fill: muted)[Figure esportate in `output/`: `box_keypoints`, `scene_keypoints`, `matched_features`, `inlier_features`, `automatic_bounding_box`, `manual_contour`.]
]

#res-slide("Object detection: corrispondenze e risultato", "Assignment 5", (
  ("a5-matches", [Corrispondenze iniziali]),
  ("a5-inliers", [Inlier dopo RANSAC]),
), h: 3.2cm, extra: figrow((
  ("a5-bbox", [Riquadro automatico]),
  ("a5-contour", [Contorno manuale]),
), h: 3.2cm))
