# Slide: Elaborazione di immagini in MATLAB

Compilare:  `typst compile main.typ`  (o `typst watch main.typ`)

## Struttura
- `main.typ`   – indice: una riga `#include` per assignment
- `lib.typ`    – palette, layout pagina e componenti (`slide`, `node`, `flow`, `card`, `fig`, `res-slide`)
- `config.typ` – **figure e risultati**: l'unico file da toccare per aggiornare i dati
- `a1_…` … `a6_…` – un file per assignment; `a0_intro` e `a9_riepilogo` per apertura e chiusura
- `figs/`      – cartella per le immagini esportate da MATLAB

## Aggiornare le slide
1. Copia le immagini di `output/` in `figs/`.
2. In `config.typ` sostituisci `none` con il percorso (es. `a5-matches: "figs/matched_features.png"`).
   Lo stesso per i numeri (`isp-results`, `obj-results`) e per le righe di `bow-results`.
3. Ricompila. Dove resta `none` compare un riquadro "figura da inserire" o un "—".

## Aggiungere un assignment
Crea `a7_nome.typ` con `#import "lib.typ": *` e le slide (`#slide("Titolo", sec: "Assignment 7")[ … ]`),
poi aggiungi `#include "a7_nome.typ"` in `main.typ` prima del riepilogo.
Diagramma di flusso: `#flow(node[…], node(kind: "key")[…], node(kind: "out")[…])`.
