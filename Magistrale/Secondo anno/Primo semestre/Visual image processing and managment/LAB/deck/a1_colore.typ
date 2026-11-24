#import "lib.typ": *

#slide("Trasferimento del colore: pipeline", sec: "Assignment 1")[
  #text(size: 11pt, fill: muted)[Immagine sorgente]
  #flow(
    node(kind: "in", sub: [`porto1.jpg`])[Immagine sorgente],
    node[`im2double` \ `rgb2ycbcr`],
    node[Separa i canali \ Y · Cb · Cr],
    node(kind: "key", sub: [μ e σ presi da img2])[Rimappa Cb e Cr],
    node[`ycbcr2rgb` \ `im2uint8`],
    node(kind: "out")[Sorgente con i colori di img2],
  )
  #v(6pt)
  #align(center)[#text(size: 15pt, fill: orange)[↑ statistiche di riferimento]]
  #v(2pt)
  #text(size: 11pt, fill: muted)[Immagine di riferimento]
  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr, 1.2fr), column-gutter: 3pt, align: center + horizon,
    node(kind: "in", sub: [`deserto.png`])[Riferimento], arr,
    node[`im2double` \ `rgb2ycbcr`], arr,
    node(kind: "key")[μ₂ e σ₂ \ di Cb e Cr], [],
  )
  #v(10pt)
  #grid(
    columns: (1fr, 1fr), gutter: 10pt,
    card(title: "Perché YCbCr", accent: blue)[
      Luminanza (Y) e crominanza (Cb, Cr) sono separate: si può cambiare l'atmosfera cromatica senza alterare i dettagli e il contrasto dell'immagine.
    ],
    card(title: "Controllo", accent: teal)[
      Anche `img2` viene riconvertita in RGB, passando per YCbCr. Serve come verifica della conversione (andata e ritorno).
    ],
  )
]

#slide("Trasferimento del colore: rimappatura statistica", sec: "Assignment 1")[
  #grid(
    columns: (1.1fr, 1fr), gutter: 16pt,
    [
      #text(weight: "bold", fill: navy)[Per ciascun canale di crominanza]
      #v(2pt)
      #card(accent: orange)[
        #align(center)[$ C'_1 = (C_1 - mu_1) / sigma_1 dot sigma_2 + mu_2 $]
        #text(size: 10pt, fill: muted)[
          $C_1$: canale di `img1` · $mu_1, sigma_1$: media e dev. standard (`mean`, `std` su `[1,2]`) · $mu_2, sigma_2$: stesse statistiche in `img2`
        ]
      ]
      #v(8pt)
      #grid(
        columns: (auto, 1fr), column-gutter: 8pt, row-gutter: 6pt, align: horizon,
        rect(width: 1.5cm, height: 0.7cm, fill: luma(150), radius: 3pt)[#align(center + horizon)[#text(fill: white, size: 10pt)[Y]]],
        [invariato],
        rect(width: 1.5cm, height: 0.7cm, fill: blue, radius: 3pt)[#align(center + horizon)[#text(fill: white, size: 10pt)[Cb]]],
        [normalizzato con $mu_1, sigma_1$ e riportato a $mu_2, sigma_2$ (canale 2)],
        rect(width: 1.5cm, height: 0.7cm, fill: orange, radius: 3pt)[#align(center + horizon)[#text(fill: white, size: 10pt)[Cr]]],
        [stesso procedimento (canale 3)],
      )
      #v(8pt)
      #text(size: 11pt)[Il risultato sostituisce i canali 2 e 3 di `img1_ycbcr`; poi `ycbcr2rgb` riporta in RGB.]
    ],
    [
      #text(weight: "bold", fill: navy)[Effetto sulla distribuzione di Cb (schema)]
      #v(6pt)
      #align(center)[
        #box(width: 9.5cm, height: 5.2cm, {
          place(top + left, line(start: (0pt, 4.4cm), end: (9.5cm, 4.4cm), stroke: 0.9pt + muted))
          place(top + left, plotfn(t => calc.exp(-calc.pow((t - 0.30) / 0.07, 2) / 2), 9.5cm, 4.4cm, 2pt + blue))
          place(top + left, plotfn(t => 0.75 * calc.exp(-calc.pow((t - 0.68) / 0.12, 2) / 2), 9.5cm, 4.4cm, 2pt + orange))
          place(top + left, dx: 0.6cm, dy: 0.1cm, text(size: 10pt, fill: blue)[img1: μ₁, σ₁])
          place(top + left, dx: 5.8cm, dy: 0.9cm, text(size: 10pt, fill: orange)[dopo: μ₂, σ₂])
          place(top + left, dx: 0cm, dy: 4.55cm, text(size: 9pt, fill: muted)[valori di Cb])
        })
      ]
    ],
  )
]

#res-slide("Trasferimento del colore: risultato", "Assignment 1", (
  ("a1-src", [Sorgente]),
  ("a1-ref", [Riferimento]),
  ("a1-out", [Sorgente con i colori del riferimento]),
))
