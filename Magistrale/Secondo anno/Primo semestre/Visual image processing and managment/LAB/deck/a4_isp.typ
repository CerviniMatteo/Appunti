#import "lib.typ": *

#slide("Pipeline ISP: struttura del codice", sec: "Assignment 4")[
  #grid(
    columns: (1fr, auto, 5cm), column-gutter: 8pt, align: horizon,
    stack(
      dir: ttb, spacing: 18pt,
      flow(
        node(kind: "in")[`script.m` \ (immagine pulita)],
        node(sub: [calcola pMin/pMax e la matrice M])[`pipeline(im)`],
      ),
      flow(
        node(kind: "in")[`script.m` \ (immagine rumorosa)],
        node(kind: "key", sub: [griglia σ_r × σ_s + SSIM])[`estimte_bilateral_sigmas_pipeline`],
      ),
    ),
    arr,
    card(title: "Stadi condivisi", accent: navy)[
      `autoexposure` \
      `demosaicing` \
      `AWB_maxRGB` \
      `color_correction` \
      `tone_mapping`
    ],
  )
  #v(14pt)
  #card(title: "Stato condiviso tra le due esecuzioni", accent: orange)[
    - `ae_pMin`, `ae_pMax` (workspace base): calcolati sull'immagine pulita e riusati su quella rumorosa, così l'esposizione è identica.
    - `M` (matrice di correzione colore): in workspace e in `output/M.mat`; la calibrazione interattiva con il ColorChecker avviene una sola volta.
  ]
]

#slide("Pipeline ISP: da RAW a sRGB", sec: "Assignment 4")[
  #flow(
    node(kind: "in", sub: [`.tiff` mosaico RGGB])[RAW],
    node(sub: [stretch lineare su percentili])[Auto-exposure],
    node(sub: [interpolazione bilineare])[Demosaicing],
    node(sub: [guadagni max-RGB])[AWB],
    node(sub: [24 patch ColorChecker])[Matrice colore],
    node(sub: [saturazione × 0.9])[Tone mapping],
    node(kind: "out")[sRGB],
    gap: 2pt,
  )
  #v(14pt)
  #grid(
    columns: (1fr, 1fr), gutter: 10pt,
    card(title: "Cosa viene prodotto", accent: teal)[
      `pipeline.m` mostra una figura per stadio e salva ogni risultato in `output/pipeline/`: `01_autoexposure`, `02_demosaicing`, `03_awb`, `04_color_correction`, `05_tone_mapping`, `06_best_filtered`.
    ],
    card(title: "Ordine degli stadi", accent: blue)[
      Autoexposure e demosaicing lavorano sul RAW (lineare). AWB e matrice colore correggono la scena. L'ultimo passo è puramente estetico (saturazione).
    ],
  )
]

#slide("Auto-exposure, AWB e tone mapping", sec: "Assignment 4")[
  #grid(
    columns: (1fr, 1fr, 1fr), gutter: 10pt,
    card(title: "Auto-exposure", accent: navy)[
      #align(center)[$ I' = (I - p_(0.1)) / (p_(99.9) - p_(0.1)) $]
      #align(center)[
        #box(width: 4.4cm, height: 2.6cm, {
          place(top + left, line(start: (0pt, 2.4cm), end: (4.4cm, 2.4cm), stroke: 0.8pt + muted))
          place(top + left, plotfn(t => calc.min(1, calc.max(0, (t - 0.2) / 0.6)), 4.4cm, 2.4cm, 2pt + navy))
        })
      ]
      Stesso offset e guadagno per tutti i canali, poi clip in [0,1]. Sull'immagine rumorosa si riusano i percentili della pulita.
    ],
    card(title: "AWB · max-RGB", accent: teal)[
      #align(center)[$ g_c = M_G / M_c, quad C' = g_c dot C $]
      #align(center)[
        #box(width: 4.4cm, height: 2.6cm, {
          place(top + left, dx: 0.4cm, dy: 0.9cm, rect(width: 0.9cm, height: 1.5cm, fill: c-r, stroke: 0.8pt + luma(120)))
          place(top + left, dx: 1.7cm, dy: 0.2cm, rect(width: 0.9cm, height: 2.2cm, fill: c-g, stroke: 0.8pt + luma(120)))
          place(top + left, dx: 3.0cm, dy: 1.2cm, rect(width: 0.9cm, height: 1.2cm, fill: c-b, stroke: 0.8pt + luma(120)))
          place(top + left, line(start: (0pt, 2.4cm), end: (4.4cm, 2.4cm), stroke: 0.8pt + muted))
          place(top + left, dx: 0.55cm, dy: 2.45cm, text(size: 9pt)[M#sub[R]])
          place(top + left, dx: 1.85cm, dy: 2.45cm, text(size: 9pt)[M#sub[G]])
          place(top + left, dx: 3.15cm, dy: 2.45cm, text(size: 9pt)[M#sub[B]])
        })
      ]
      $M_c$ = massimo del canale. Il verde resta fisso (g#sub[G] = 1): R e B vengono portati al suo livello. Schema illustrativo.
    ],
    card(title: "Tone mapping", accent: orange)[
      #align(center)[`rgb2hsv` → S × 0.9 → `hsv2rgb`]
      #v(2pt)
      #grid(
        columns: (1fr,) * 3, gutter: 4pt,
        node[H \ invariato], node(kind: "key")[S \ × 0.9], node[V \ invariato],
      )
      #v(4pt)
      Riduce leggermente la saturazione (`Sfactor = 0.9`) per un aspetto meno spinto dopo la correzione colore.
    ],
  )
]

#slide("Demosaicing bilineare (pattern RGGB)", sec: "Assignment 4")[
  #grid(
    columns: (6.4cm, 1fr), gutter: 24pt, align: horizon,
    [
      #grid(
        columns: (1cm,) * 6, rows: (1cm,) * 6, gutter: 2pt,
        ..range(1, 7).map(i => range(1, 7).map(j => {
          let odd-i = calc.rem(i, 2) == 1
          let odd-j = calc.rem(j, 2) == 1
          let (f, l) = if odd-i and odd-j { (c-r, "R") } else if (not odd-i) and (not odd-j) { (c-b, "B") } else { (c-g, "G") }
          let near = calc.abs(i - 3) <= 1 and calc.abs(j - 3) <= 1
          rect(
            width: 100%, height: 100%, fill: f, radius: 2pt,
            stroke: if near { 2pt + orange } else { 0.5pt + white },
            align(center + horizon, text(size: 11pt, weight: "bold", fill: luma(60))[#l]),
          )
        })).flatten(),
      )
      #v(4pt)
      #text(size: 9pt, fill: muted)[Esempio evidenziato: pixel R in (3,3). Il ciclo parte da 2 e finisce a N−1: i bordi non sono interpolati.]
    ],
    [
      #table(
        columns: (auto, 1fr, 1fr), inset: 6pt, stroke: 0.5pt + luma(200), align: left + horizon,
        fill: (_, row) => if row == 0 { c-in } else { none },
        [*Pixel*], [*Canali da stimare*], [*Come*],
        [#text(fill: rgb("#c0392b"), weight: "bold")[R]], [G \ B], [media dei 4 vicini in croce \ media dei 4 diagonali],
        [#text(fill: rgb("#2c6fbb"), weight: "bold")[B]], [G \ R], [media dei 4 vicini in croce \ media dei 4 diagonali],
        [#text(fill: rgb("#2e8b57"), weight: "bold")[G] su riga R], [R \ B], [media sinistra/destra \ media sopra/sotto],
        [#text(fill: rgb("#2e8b57"), weight: "bold")[G] su riga B], [R \ B], [media sopra/sotto \ media sinistra/destra],
      )
      #v(6pt)
      #text(size: 11pt)[I tre canali ricostruiti vengono impilati con `cat(3, R, G, B)`.]
    ],
  )
]

#slide("Matrice di correzione colore (ColorChecker)", sec: "Assignment 4")[
  #grid(
    columns: (8cm, 1fr), gutter: 22pt, align: horizon,
    [
      #let sR = (115, 196, 93, 90, 130, 99, 220, 72, 195, 91, 160, 229, 43, 71, 176, 238, 188, 0, 245, 200, 160, 120, 83, 50)
      #let sG = (81, 149, 123, 108, 129, 191, 123, 92, 84, 59, 189, 161, 62, 149, 48, 200, 84, 136, 245, 201, 161, 121, 84, 50)
      #let sB = (67, 129, 157, 65, 176, 171, 45, 168, 98, 105, 62, 41, 147, 72, 56, 22, 150, 166, 240, 201, 161, 121, 85, 50)
      #grid(
        columns: (1.25cm,) * 6, rows: (1.05cm,) * 4, gutter: 3pt,
        ..range(24).map(i => rect(width: 100%, height: 100%, fill: rgb(sR.at(i), sG.at(i), sB.at(i)), radius: 2pt)),
      )
      #v(4pt)
      #text(size: 10pt, fill: muted)[24 patch di riferimento (sRGB, valori BabelColor medi)]
    ],
    [
      #vflow(
        node(kind: "in", sub: [`rgb2lin`])[riferimento lineare \ 24 × 3],
        node(sub: [`imcrop` + `ginput(24)`; media su finestra 7×7])[RGB misurati dall'immagine \ 24 × 3],
        node(kind: "key", sub: [minimi quadrati])[`M = pinv(RGB) * riferimento`],
        node(sub: [`M ./ sum(M,1)`: bianco in = bianco out])[normalizza le colonne],
        node(kind: "out", sub: [salvata in `output/M.mat`])[`im = reshape(im,[],3) * M`],
        gap: 2pt,
      )
    ],
  )
]

#slide("Immagine rumorosa: denoising nel dominio YCbCr", sec: "Assignment 4")[
  #flow(
    node(kind: "in", sub: [`…_w_noise.tiff`])[RAW rumoroso],
    node(sub: [stessi pMin/pMax])[Auto-exposure],
    node[Demosaicing],
    node(sub: [`rgb2ycbcr`])[Converti],
    node(kind: "key", sub: [`imbilatfilt` su Y, Cb, Cr])[Filtro bilaterale],
    gap: 3pt,
  )
  #v(2pt)
  #align(center)[#text(size: 15pt, fill: navy)[↓]]
  #flow(
    node(sub: [`ycbcr2rgb` + clip])[Ricomponi],
    node[AWB],
    node(sub: [la stessa M della pulita])[Matrice colore],
    node[Tone mapping],
    node(kind: "out", sub: [`08_best_filtered.png`])[Immagine finale],
    gap: 3pt,
  )
  #v(10pt)
  #grid(
    columns: (1fr, 1fr), gutter: 10pt,
    card(title: "Perché filtrare dopo il demosaicing", accent: blue)[
      Il rumore gaussiano è nel RAW; dopo l'interpolazione il filtro bilaterale lo attenua senza smussare i bordi. Ogni canale YCbCr usa gli stessi parametri (σ_r, σ_s).
    ],
    card(title: "Dipendenza dalla calibrazione", accent: orange)[
      Lo script verifica con `assert` che la matrice `M` esista: va calibrata prima sull'immagine pulita.
    ],
  )
]

#slide("Scelta dei parametri: ricerca esaustiva con SSIM", sec: "Assignment 4")[
  #grid(
    columns: (1fr, 8cm), gutter: 22pt, align: horizon,
    [
      #vflow(
        node(kind: "key", sub: [6 × 8 = 48 combinazioni])[per ogni σ_r ∈ {0.01, 0.05, 0.1, 0.15, 0.25, 0.5} e σ_s ∈ {1, …, 8}],
        node[filtro bilaterale → AWB → matrice colore → tone mapping],
        node(sub: [Cb e Cr sottocampionati 4:2:0])[`rgb2ycbcr` dell'uscita],
        node[SSIM di Y, Cb, Cr rispetto al riferimento],
        node(kind: "out")[si tiene la coppia con score massimo],
        gap: 2pt,
      )
    ],
    [
      #box(width: 7.6cm)[
        #grid(
          columns: (0.9cm, 1fr), row-gutter: 3pt,
          [],
          align(center, text(size: 9pt, fill: muted)[σ_s = 1 … 8 (scala spaziale)]),
          align(horizon + right, text(size: 9pt, fill: muted)[σ_r \ 0.01 \ ↓ \ 0.5]),
          grid(
            columns: (1fr,) * 8, rows: (0.62cm,) * 6, gutter: 2pt,
            ..range(48).map(_ => rect(width: 100%, height: 100%, fill: c-in, radius: 1.5pt)),
          ),
        )
        #v(3pt)
        #text(size: 10pt, fill: muted)[Ogni cella = una pipeline completa e il suo SSIM. Le celle formano la superficie `ssim_surface.png`, con il punto migliore in rosso.]
      ]
    ],
  )
]

#slide("Metrica: SSIM in YCbCr 4:2:0", sec: "Assignment 4")[
  #grid(
    columns: (1fr, auto, 1fr), column-gutter: 8pt, align: horizon,
    vflow(
      node(kind: "in", sub: [pipeline senza rumore])[Riferimento \ `imclean`],
      node[`rgb2ycbcr`],
      grid(
        columns: (1fr,) * 3, gutter: 4pt,
        node[Y#sub[ref]], node[Cb#sub[ref] \ ↓ 0.5], node[Cr#sub[ref] \ ↓ 0.5],
      ),
    ),
    [
      #grid(
        rows: (auto,) * 3, row-gutter: 24pt,
        align(center)[#text(size: 10pt, fill: muted)[`ssim(Y, Y_ref)`] \ #arr],
        align(center)[#text(size: 10pt, fill: muted)[`ssim(Cb, Cb_ref)`] \ #arr],
        align(center)[#text(size: 10pt, fill: muted)[`ssim(Cr, Cr_ref)`] \ #arr],
      )
    ],
    vflow(
      node(kind: "in", sub: [uscita denoised])[Candidato],
      node[`rgb2ycbcr`],
      grid(
        columns: (1fr,) * 3, gutter: 4pt,
        node[Y], node[Cb \ ↓ 0.5], node[Cr \ ↓ 0.5],
      ),
    ),
  )
  #v(8pt)
  #align(center)[
    #card(accent: orange, w: 17cm)[
      #align(center)[$ "score" = (S_Y + S_"Cb" + S_"Cr") / 3 $]
      #align(center)[`DynamicRange = 1`; il sottocampionamento è `imresize(…, 0.5, "bicubic")` su entrambe le immagini.]
    ]
  ]
]

#res-slide("Pipeline ISP: risultato", "Assignment 4", (
  ("a4-clean", [Senza rumore]),
  ("a4-noisy", [Con rumore, denoising ottimo]),
  ("a4-surface", [Superficie SSIM]),
), h: 4.6cm, extra: grid(
  columns: (1fr,) * 3, gutter: 8pt,
  card(accent: orange)[#text(size: 9pt, fill: muted)[σ_r ottimo] \ #text(size: 15pt, weight: "bold")[#val(isp-results.sigma-r)]],
  card(accent: orange)[#text(size: 9pt, fill: muted)[σ_s ottimo] \ #text(size: 15pt, weight: "bold")[#val(isp-results.sigma-s)]],
  card(accent: teal)[#text(size: 9pt, fill: muted)[SSIM massimo] \ #text(size: 15pt, weight: "bold")[#val(isp-results.ssim)]],
))
