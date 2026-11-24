#import "lib.typ": *

#slide("Classificazione Bag of Words: pipeline", sec: "Assignment 6")[
  #text(size: 11pt, fill: muted)[Addestramento]
  #flow(
    node(kind: "in", sub: [10 classi · 70 img per classe])[`simplicityDB`],
    node(sub: [`imresize`, `rgb2gray`])[immagine imsize × imsize],
    node(sub: [passo featStep])[griglia densa di punti],
    node(sub: [SURF sui punti])[descrittori N × 64],
  )
  #v(2pt)
  #flow(
    node(kind: "key", sub: [K parole, 20 epoche])[mini-batch K-means],
    node(sub: [istogramma normalizzato])[BoW per immagine],
    node(sub: [3-fold CV, 10 valutazioni])[`fitcauto`],
    node(kind: "out")[modello + vocabolario C],
  )
  #v(2pt)
  #align(center)[#text(size: 15pt, fill: navy)[↓]]
  #text(size: 11pt, fill: muted)[Test (30 immagini per classe, indici 70–99)]
  #flow(
    node(kind: "in")[stessi descrittori su griglia],
    node(sub: [parola = centroide più vicino])[BoW con C fisso],
    node[`predict`],
    node(kind: "out", sub: [accuracy, macro F1])[matrice di confusione],
  )
]

#slide("Griglia densa e descrittori SURF", sec: "Assignment 6")[
  #grid(
    columns: (6cm, 1fr), gutter: 24pt, align: horizon,
    [
      #align(center)[
        #box(width: 5.2cm, height: 5.2cm, fill: rgb("#fafafa"), stroke: 1pt + luma(190), radius: 4pt, {
          for i in range(1, 10) {
            for j in range(1, 10) {
              dotc(i * 0.52cm, j * 0.52cm, 0.05cm, teal)
            }
          }
        })
        #v(2pt)
        #text(size: 9pt, fill: muted)[schema: un punto ogni `featStep` pixel]
      ]
    ],
    [
      #card(accent: teal)[
        `[x,y] = meshgrid(featStep:featStep:imsize-featStep)` genera le posizioni. I punti non vengono *rilevati*: i descrittori SURF sono calcolati direttamente su questi punti.
      ]
      #v(8pt)
      #grid(
        columns: (1fr, 1fr), gutter: 8pt,
        card(title: "featStep", accent: blue)[passo della griglia ∈ {3, 4, 5}: più piccolo = più descrittori, più costo.],
        card(title: "imsize", accent: orange)[lato dell'immagine ridimensionata ∈ {256, 384}.],
      )
      #v(8pt)
      #text(size: 11pt)[Per ogni immagine si ottiene una matrice di descrittori. Le etichette (classe, indice immagine) restano associate a ogni riga, per ricostruire poi le immagini.]
    ],
  )
]

#slide("Vocabolario visuale con mini-batch K-means", sec: "Assignment 6")[
  #flow(
    node(sub: [`randperm`, `rng(1)`])[K descrittori scelti come centroidi],
    node(sub: [20 epoche])[permuta i descrittori],
    node(sub: [2048 descrittori])[prendi un mini-batch],
    node(sub: [`pdist2 … 'squaredeuclidean'`])[assegna al centroide più vicino],
    node(kind: "key")[aggiorna i centroidi attivi],
    gap: 2pt,
  )
  #v(10pt)
  #grid(
    columns: (1.2fr, 1fr), gutter: 14pt,
    card(title: "Aggiornamento incrementale", accent: orange)[
      #align(center)[$ C_k <- (n_k C_k + sum x) / (n_k + m) , quad n_k <- n_k + m $]
      $m$ è il numero di descrittori del batch assegnati al cluster $k$; $n_k$ conta quanti ne ha già visti.
    ],
    card(title: "Perché mini-batch", accent: teal)[
      Il numero di descrittori è molto alto: aggiornare i centroidi a blocchi evita di tenere in memoria la matrice di distanze completa e riduce i tempi, con $K$ fino a 800.
    ],
  )
  #v(6pt)
  #text(size: 11pt, fill: muted)[Si prova K ∈ {300, 400, 500, 600, 700, 800}; per ciascun K si misurano anche i tempi di K-means e del classificatore.]
]

#slide("Bag of Words e selezione automatica del classificatore", sec: "Assignment 6")[
  #grid(
    columns: (1fr, 1fr), gutter: 16pt,
    [
      #text(weight: "bold", fill: navy)[Istogramma di parole]
      #v(4pt)
      #vflow(
        node(sub: [N_i × 64])[descrittori dell'immagine i],
        node(sub: [`pdist2` + `min(D,[],2)`])[parola più vicina per ciascuno],
        node(sub: [`accumarray(words,1,[K 1])`])[conta le occorrenze],
        node(kind: "out", sub: [somma = 1])[`H ./ sum(H)` → vettore di K valori],
        gap: 2pt,
      )
    ],
    [
      #text(weight: "bold", fill: navy)[`fitcauto`]
      #v(4pt)
      #card(accent: orange)[
        `Learners = 'auto'`: ricerca bayesiana su famiglie di classificatori e iperparametri.
        - `MaxObjectiveEvaluations` = 10
        - `KFold` = 3
        - nessun grafico, output ridotto
      ]
      #v(6pt)
      #card(accent: teal)[
        $ "CV accuracy" = 1 - "loss minima" $
        È il criterio per scegliere K. `getLearnerName` descrive il modello selezionato (ECOC, ensemble, …).
      ]
    ],
  )
]

#slide("Ricerca a griglia su due livelli", sec: "Assignment 6")[
  #grid(
    columns: (auto, 1fr), gutter: 22pt, align: horizon,
    [
      #text(size: 11pt, weight: "bold", fill: navy)[Livello esterno: 3 × 2 configurazioni]
      #v(4pt)
      #grid(
        columns: (1.9cm,) * 3, rows: (1.1cm,) * 2, gutter: 4pt,
        ..((256, 384).map(sz => (3, 4, 5).map(st => rect(
          width: 100%, height: 100%, fill: c-in, stroke: 1pt + blue, radius: 3pt,
          align(center + horizon, text(size: 9pt)[step #st \ #sz px]),
        )))).flatten(),
      )
      #v(4pt)
      #text(size: 9pt, fill: muted)[`runConfiguration` in `try/catch`: se una fallisce, si passa alla successiva.]
    ],
    [
      #text(size: 11pt, weight: "bold", fill: navy)[Livello interno: per ogni configurazione]
      #v(4pt)
      #vflow(
        node(sub: [`rng(1)`])[estrai i descrittori di training],
        node(kind: "key", sub: [K ∈ {300 … 800}])[K-means → BoW → `fitcauto` → CV accuracy],
        node[si tiene il K con CV accuracy migliore],
        node(kind: "out")[test finale con modello e vocabolario scelti],
        gap: 2pt,
      )
    ],
  )
  #v(6pt)
  #text(size: 10.5pt, fill: muted)[Salvati in `output/`: log di ogni run (`diary`), `grid_search_*.mat`, `kmeans_grid_*.png/.fig`, `final_test_results_*.mat`, `all_configurations_results.mat`.]
]

#slide("Valutazione sul test set", sec: "Assignment 6")[
  #grid(
    columns: (1fr, 1fr), gutter: 16pt,
    [
      #vflow(
        node(sub: [`confusionmat(…, 'Order', classes)`])[matrice di confusione 10 × 10],
        node(sub: [TP, FP, FN dalla diagonale])[precision e recall per classe],
        node[`F1 = 2·P·R / (P + R)`],
        node(kind: "out", sub: [accuracy = TP totali / immagini])[macro F1 = media dei F1],
        gap: 2pt,
      )
    ],
    [
      #card(accent: blue)[
        Il grafico finale ha due pannelli: matrice di confusione normalizzata per riga e istogramma degli F1 per classe, con la linea del macro F1.
      ]
      #v(6pt)
      #fig("a6-test", h: 5.6cm, caption: [Prestazioni sul test set])
    ],
  )
]

#slide("Confronto tra le configurazioni", sec: "Assignment 6")[
  #table(
    columns: (1fr,) * 7, inset: 6pt, stroke: 0.5pt + luma(200), align: center + horizon,
    fill: (_, row) => if row == 0 { c-in } else { none },
    [*featStep*], [*imsize*], [*K migliore*], [*Classificatore*], [*CV acc.*], [*Test acc.*], [*Macro F1*],
    ..bow-configs.map(c => {
      let r = bow-results.find(x => x.at(0) == c.at(0) and x.at(1) == c.at(1))
      (
        [#c.at(0)], [#c.at(1)],
        [#val(if r == none { none } else { r.at(2) })],
        [#val(if r == none { none } else { r.at(3) })],
        [#val(if r == none { none } else { r.at(4) }, suffix: if r == none { "" } else { "%" })],
        [#val(if r == none { none } else { r.at(5) }, suffix: if r == none { "" } else { "%" })],
        [#val(if r == none { none } else { r.at(6) })],
      )
    }).flatten(),
  )
  #v(8pt)
  #fig("a6-kgrid", h: 4.2cm, caption: [CV accuracy al variare di K (una configurazione)])
]
