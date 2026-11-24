#import "lib.typ": *

#slide("Chroma key: dal crop alla maschera", sec: "Assignment 2")[
  #text(size: 11pt, fill: muted)[1 · Modello dello sfondo]
  #flow(
    node(kind: "in", sub: [`godzilla_1.jpg`])[Immagine con sfondo verde],
    node(sub: [selezione manuale])[`imcrop` \ patch di sfondo],
    node(sub: [K colori distinti])[`reshape` + `unique(…,'rows')`],
    node(kind: "key")[modello \ K × 3],
  )
  #v(4pt)
  #text(size: 11pt, fill: muted)[2 · Classificazione dei pixel]
  #flow(
    node(sub: [N = H·W pixel])[`reshape` \ im1 in N × 3],
    node(sub: [matrice N × K])[`d = pdist2(pixel, modello)`],
    node(sub: [distanza dal colore più vicino])[`min(d,[],2)`],
    node(kind: "key", sub: [T = 0.1])[`> T` → M = 1],
    node(kind: "out")[maschera M \ (H × W)],
  )
  #v(4pt)
  #text(size: 11pt, fill: muted)[3 · Composizione]
  #flow(
    node(kind: "in")[primo piano \ im1 · M],
    node(kind: "in", sub: [`godzilla_2.jpg`])[nuovo sfondo \ im2 · (1 − M)],
    node(kind: "out")[`composit = im1.*M + im2.*(1-M)`],
  )
]

#slide("Chroma key: regola di decisione", sec: "Assignment 2")[
  #grid(
    columns: (9cm, 1fr), gutter: 20pt, align: horizon,
    box(width: 9cm, height: 7cm, fill: rgb("#fafafa"), stroke: 1pt + luma(200), radius: 6pt, {
      for (x, y) in ((2.6cm, 2.6cm), (3.3cm, 3.3cm), (4.0cm, 2.7cm), (3.0cm, 3.9cm), (4.2cm, 3.7cm), (3.7cm, 3.1cm)) {
        dotc(x, y, 1.0cm, teal.transparentize(82%))
      }
      for (x, y) in ((2.6cm, 2.6cm), (3.3cm, 3.3cm), (4.0cm, 2.7cm), (3.0cm, 3.9cm), (4.2cm, 3.7cm), (3.7cm, 3.1cm)) {
        dotc(x, y, 0.09cm, teal)
      }
      dotc(3.4cm, 2.2cm, 0.13cm, navy)
      dotc(7.0cm, 1.8cm, 0.13cm, orange)
      place(top + left, dx: 3.55cm, dy: 1.75cm, text(size: 9pt, fill: navy)[p₁])
      place(top + left, dx: 7.15cm, dy: 1.35cm, text(size: 9pt, fill: orange)[p₂])
      place(top + left, dx: 0.3cm, dy: 0.2cm, text(size: 9pt, fill: muted)[spazio RGB (proiezione 2D schematica)])
      place(top + left, dx: 1.6cm, dy: 5.2cm, text(size: 9pt, fill: teal)[colori del modello, raggio T])
    }),
    [
      #card(title: "Come si decide", accent: teal)[
        - Ogni pixel viene confrontato con *tutti* i colori del modello (distanza euclidea in RGB, valori in [0,1]).
        - Si tiene la distanza minima: `min(d,[],2)`.
        - Se la distanza minima è *> T = 0.1*, il pixel è primo piano (M = 1), altrimenti sfondo (M = 0).
      ]
      #v(6pt)
      #grid(
        columns: (1fr, 1fr), gutter: 8pt,
        card(accent: navy)[#text(fill: navy, weight: "bold")[p₁] dentro il raggio T → sfondo, M = 0],
        card(accent: orange)[#text(fill: orange, weight: "bold")[p₂] fuori da ogni raggio → primo piano, M = 1],
      )
      #v(6pt)
      #text(size: 11pt, fill: muted)[Nel primo script un solo crop non basta (commento `TBD`): l'illuminazione dello sfondo non è uniforme.]
    ],
  )
]

#slide("Chroma key: tre crop e maschere combinate", sec: "Assignment 2")[
  #grid(
    columns: (3fr, auto, 2fr), column-gutter: 10pt, align: horizon,
    stack(
      dir: ttb, spacing: 9pt,
      ..range(1, 4).map(i => flow(
        node[`imcrop` #i],
        node[modello #i],
        node(kind: "key")[M#sub[#i]],
      )),
    ),
    arr,
    vflow(
      node(kind: "key", sub: [prodotto = AND logico])[`mask = M₁ .* M₂ .* M₃`],
      grid(
        columns: (1fr, 1fr), gutter: 6pt,
        node(kind: "in")[`im1 .* mask`],
        node(kind: "in")[`im2 .* (~mask)`],
      ),
      node(kind: "out")[`result` = somma delle due parti],
    ),
  )
  #v(10pt)
  #grid(
    columns: (1fr, 1fr), gutter: 10pt,
    card(title: "Perché più crop", accent: teal)[
      Ogni crop copre una zona diversa dello sfondo (luce, ombre, bordi). Un pixel è primo piano solo se è lontano da *tutti* i modelli, quindi le maschere si moltiplicano.
    ],
    card(title: "File salvati in `output/`", accent: blue)[
      `mask_i.png`, `crop_i.png`, `cropedImg_i.png` per ogni iterazione; poi `mask_final.png`, `segmented_im1.png`, `segmented_im2.png` e `result.png`.
    ],
  )
]

#res-slide("Chroma key: risultato", "Assignment 2", (
  ("a2-mask", [Maschera finale]),
  ("a2-seg", [Primo piano segmentato]),
  ("a2-result", [Composizione]),
))
