#import "lib.typ": *

#align(center + horizon)[
  #text(size: 34pt, weight: "bold", fill: navy)[Elaborazione di immagini in MATLAB]
  #v(6pt)
  #text(size: 16pt, fill: muted)[Colore · Chroma key · Esposizione · Pipeline ISP · Object detection · Bag of Words]
  #v(22pt)
  #flow(
    node(kind: "in")[YCbCr],
    node[`pdist2` + soglia],
    node[Gamma adattivo],
    node(kind: "out")[RAW → sRGB],
    node(kind: "in")[SURF + affine],
    node[BoW + `fitcauto`],
    gap: 6pt,
  )
]

#slide("Panoramica degli assignment")[
  #grid(
    columns: (1fr,) * 3, gutter: 10pt, row-gutter: 10pt,
    card(accent: blue)[
      #text(size: 20pt, weight: "bold", fill: blue)[1] #h(4pt) *Trasferimento del colore* \
      #text(size: 9.5pt, fill: muted)[`porto1.jpg` → `deserto.png`] \
      In YCbCr, Cb e Cr dell'immagine sorgente vengono portati alle statistiche del riferimento; la luminanza non cambia.
    ],
    card(accent: teal)[
      #text(size: 20pt, weight: "bold", fill: teal)[2] #h(4pt) *Chroma key* \
      #text(size: 9.5pt, fill: muted)[`godzilla_1.jpg` su `godzilla_2.jpg`] \
      Un modello di colori dello sfondo verde e una soglia di distanza separano il primo piano, che viene composto sul nuovo sfondo.
    ],
    card(accent: orange)[
      #text(size: 20pt, weight: "bold", fill: orange)[3] #h(4pt) *Immagine sottoesposta* \
      #text(size: 9.5pt, fill: muted)[`underexposed.jpg`] \
      Maschera di illuminazione da Y filtrato e gamma adattivo; confronto tra filtro gaussiano e bilaterale.
    ],
    card(accent: navy)[
      #text(size: 20pt, weight: "bold", fill: navy)[4] #h(4pt) *Pipeline ISP* \
      #text(size: 9.5pt, fill: muted)[RAW Bayer → sRGB] \
      Autoexposure, demosaicing, AWB, matrice colore, tone mapping; con rumore, denoising bilaterale scelto via SSIM.
    ],
    card(accent: rgb("#8b5cf6"))[
      #text(size: 20pt, weight: "bold", fill: rgb("#8b5cf6"))[5] #h(4pt) *Object detection* \
      #text(size: 9.5pt, fill: muted)[`elephant.jpg` in `clutteredDesk.jpg`] \
      Keypoint SURF, matching e trasformazione affine con RANSAC per localizzare l'oggetto nella scena.
    ],
    card(accent: rgb("#c2410c"))[
      #text(size: 20pt, weight: "bold", fill: rgb("#c2410c"))[6] #h(4pt) *Bag of Words* \
      #text(size: 9.5pt, fill: muted)[`simplicityDB`, 10 classi] \
      SURF su griglia densa, vocabolario con mini-batch K-means, classificatore scelto da `fitcauto`, ricerca a griglia.
    ],
  )
]
