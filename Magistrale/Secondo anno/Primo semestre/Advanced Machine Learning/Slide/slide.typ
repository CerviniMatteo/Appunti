#import "@local/slides-viola:0.1.0": *

#show: deck.with(
  title: "Titolo della presentazione",
  author: "Nome Cognome",
)

#title-slide(
  title: [Titolo della presentazione],
  subtitle: [Un sottotitolo che spiega meglio],
  author: [Nome Cognome],
  date: [1 dicembre 2026],
)

// L'indice si compila da solo con i titoli dei section-slide che seguono
#agenda-slide(bg: "green")

// ---------------------------------------------------------------------
#section-slide([Introduzione], subtitle: [Perché è importante], icon: image("ic-book.svg"))

#slide(title: [Punti chiave])[
  - Primo punto con *parola evidenziata*
  - Secondo punto con un elenco annidato
    - dettaglio uno
    - dettaglio due
  - Terzo punto, con un #link("https://typst.app")[link]

  #v(1fr)
  #callout(title: [Nota])[Un riquadro per mettere in risalto un messaggio.]
]

// ---------------------------------------------------------------------
#section-slide([Metodo], subtitle: [Come abbiamo lavorato], icon: image("ic-gear.svg"))

#slide(title: [Due colonne])[
  #two-col(
    [
      Testo a sinistra, con una formula:
      $ E = m c^2 $
      $ integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2 $
    ],
    [
      #rect(width: 100%, height: 6cm, fill: palette.purple-soft)[
        #align(center + horizon)[#muted[qui va un'immagine \ `#image("foto.png")`]]
      ]
    ],
  )
]

#slide(title: [Codice])[
  ```python
  def fib(n):
      a, b = 0, 1
      for _ in range(n):
          a, b = b, a + b
      return a
  ```
  #callout(title: [Nota])[Un riquadro minimale.]
]

// ---------------------------------------------------------------------
#section-slide([Risultati], icon: image("ic-chart.svg"))

#slide(title: [Numeri e tabelle])[
  #grid(
    columns: (1fr,) * 3,
    stat("92%", "accuratezza"),
    stat("3.4×", "più veloce"),
    stat("1.2M", "campioni"),
  )
  #v(1em)
  #table(
    columns: (2fr, 1fr, 1fr),
    [Modello], [Acc.], [Tempo],
    [Baseline], [81%], [12 s],
    [Proposto], [92%], [3.5 s],
  )
]

// ---------------------------------------------------------------------
#section-slide([Conclusioni], icon: image("ic-check.svg"))
#slide(title: [Riassunto])[
  - Cosa abbiamo fatto
  - Cosa abbiamo scoperto
  - Prossimi passi

  #v(1fr)
  #align(center, muted[Grazie! Domande?])
]