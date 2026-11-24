#import "lib.typ": *

#slide("Immagine sottoesposta: pipeline", sec: "Assignment 3")[
  #flow(
    node(kind: "in", sub: [`underexposed.jpg`])[Immagine RGB],
    node(sub: [`rgb2ycbcr`])[Converti],
    node(kind: "key", sub: [Cb e Cr restano invariati])[Canale Y],
    gap: 4pt,
  )
  #v(2pt)
  #align(center)[#text(size: 15pt, fill: navy)[↓]]
  #text(size: 11pt, weight: "bold", fill: blue)[Ramo 1 · filtro gaussiano]
  #flow(
    node(sub: [σ = 2.5])[`imgaussfilt(Y)`],
    node[`mask1 = 1 − Y_filtrato`],
    node[gamma adattivo su Y],
    node(sub: [`ycbcr2rgb` + clip])[Ricomponi],
    node(kind: "out", sub: [`enhanced_gaussian.png`])[out1],
  )
  #v(4pt)
  #text(size: 11pt, weight: "bold", fill: orange)[Ramo 2 · filtro bilaterale]
  #flow(
    node(sub: [σ_r = 0.1, σ_s = 2.5])[`imbilatfilt(Y,0.1,2.5)`],
    node[`mask2 = 1 − Y_filtrato`],
    node[gamma adattivo su Y],
    node(sub: [`ycbcr2rgb` + clip])[Ricomponi],
    node(kind: "out", sub: [`enhanced_bilateral.png`])[out2],
  )
  #v(6pt)
  #flow(
    node(kind: "in")[`|mask1 − mask2|`],
    node(kind: "in")[`|out1 − out2|`],
    node(sub: [`imshow(…, [])`])[visualizzazione delle differenze],
    gap: 6pt,
  )
]

#slide("Correzione gamma adattiva", sec: "Assignment 3")[
  #grid(
    columns: (7.6cm, 1fr), gutter: 22pt, align: horizon,
    [
      #box(width: 7.4cm, height: 7.4cm, {
        place(top + left, plotfn(t => t, 7cm, 7cm, (paint: luma(190), thickness: 0.8pt, dash: "dotted")))
        place(top + left, plotfn(t => calc.pow(t, 0.574), 7cm, 7cm, 2.2pt + orange))
        place(top + left, plotfn(t => t, 7cm, 7cm, (paint: navy, thickness: 1.8pt, dash: "dashed")))
        place(top + left, plotfn(t => calc.pow(t, 1.741), 7cm, 7cm, 2.2pt + teal))
        place(top + left, line(start: (0pt, 7cm), end: (7cm, 7cm), stroke: 0.9pt + muted))
        place(top + left, line(start: (0pt, 0pt), end: (0pt, 7cm), stroke: 0.9pt + muted))
        place(top + left, dx: 3.2cm, dy: 7.1cm, text(size: 9pt, fill: muted)[Y in ingresso])
        place(top + left, dx: 0.15cm, dy: 0.0cm, text(size: 9pt, fill: muted)[Y'])
      })
      #v(4pt)
      #text(size: 10pt)[
        #text(fill: orange, weight: "bold")[━] m = 0.9 (γ ≈ 0.57) #h(6pt)
        #text(fill: navy, weight: "bold")[╍] m = 0.5 (γ = 1) #h(6pt)
        #text(fill: teal, weight: "bold")[━] m = 0.1 (γ ≈ 1.74)
      ]
    ],
    [
      #card(accent: orange)[
        #align(center)[$ Y' = Y^gamma quad "con" quad gamma = 2^((0.5 - m) / 0.5) $]
        $m$ è la maschera di illuminazione: `1 - filtro(Y)`, valori vicini a 1 nelle zone scure.
      ]
      #v(8pt)
      #grid(
        columns: (auto, 1fr), column-gutter: 8pt, row-gutter: 7pt, align: horizon,
        text(fill: orange, weight: "bold")[m alta], [zona scura → γ < 1 → *schiarisce*],
        text(fill: navy, weight: "bold")[m = 0.5], [γ = 1 → nessuna modifica],
        text(fill: teal, weight: "bold")[m bassa], [zona chiara → γ > 1 → *scurisce leggermente*],
      )
      #v(8pt)
      #text(size: 11pt)[Il risultato è clippato in [0,1] dopo `ycbcr2rgb`. La correzione è *locale*: ogni pixel riceve un gamma diverso.]
    ],
  )
]

#slide("Gaussiano vs bilaterale per la maschera", sec: "Assignment 3")[
  #grid(
    columns: (9.2cm, 1fr), gutter: 22pt, align: horizon,
    [
      #box(width: 9cm, height: 5.6cm, {
        place(top + left, line(start: (0pt, 4.8cm), end: (9cm, 4.8cm), stroke: 0.9pt + muted))
        place(top + left, plotfn(t => if t < 0.5 { 0.2 } else { 0.8 }, 9cm, 4.8cm, (paint: luma(150), thickness: 1.4pt, dash: "dotted"), n: 400))
        place(top + left, plotfn(t => 0.2 + 0.6 / (1 + calc.exp(-(t - 0.5) / 0.07)), 9cm, 4.8cm, 2.2pt + blue, n: 200))
        place(top + left, plotfn(t => 0.2 + 0.6 / (1 + calc.exp(-(t - 0.5) / 0.008)), 9cm, 4.8cm, 2.2pt + orange, n: 400))
        place(top + left, dx: 0cm, dy: 4.95cm, text(size: 9pt, fill: muted)[profilo di luminanza attraverso un bordo (schema)])
      })
      #v(4pt)
      #text(size: 10pt)[
        #text(fill: luma(120), weight: "bold")[┈] originale #h(6pt)
        #text(fill: blue, weight: "bold")[━] gaussiano #h(6pt)
        #text(fill: orange, weight: "bold")[━] bilaterale
      ]
    ],
    [
      #card(title: "Gaussiano (σ = 2.5)", accent: blue)[
        Pesa i vicini solo per la *distanza spaziale*: il bordo viene sfumato e la maschera "sborda" nella zona opposta, con rischio di aloni.
      ]
      #v(6pt)
      #card(title: "Bilaterale (σ_r = 0.1, σ_s = 2.5)", accent: orange)[
        Aggiunge un peso sulla *differenza di intensità*: i pixel molto diversi non si mescolano, quindi i bordi restano netti e la correzione resta confinata alle zone giuste.
      ]
      #v(6pt)
      #text(size: 11pt, fill: muted)[Le mappe `|mask1 − mask2|` e `|out1 − out2|` mostrano dove i due filtri differiscono.]
    ],
  )
]

#res-slide("Immagine sottoesposta: risultato", "Assignment 3", (
  ("a3-in", [Originale]),
  ("a3-gauss", [Maschera gaussiana]),
  ("a3-bilat", [Maschera bilaterale]),
))
