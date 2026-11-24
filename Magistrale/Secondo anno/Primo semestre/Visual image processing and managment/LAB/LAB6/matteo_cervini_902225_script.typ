#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Sesta consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

#pagebreak()

= Transfer learning 

== Simplicity DB
#v(1em)
#align(center)[
  #set text(size: 14pt, fill: palettes.light.def)
  #table(
    columns: 3,
    align: center,
    stroke: none,
    table.hline(),
    [*Normalization*], [*Best layer*], [*Accuracy*],
    table.hline(),
    [Unnormalized], [fc6], [92.33%],
    [Normalized], [fc7], [92.67%],
    table.hline(),
  )
]

=== Unnormalized
#figure(
  image("output/SimplicityDB_Unnormalized.png")
)

=== Normalized
#figure(
  image("output/SimplicityDB_Normalized.png")
)

== Chest X-Ray DB
#v(1em)
#align(center)[
  #set text(size: 14pt, fill: palettes.light.def)
  #table(
    columns: 3,
    align: center,
    stroke: none,
    table.hline(),
    [*Normalization*], [*Best layer*], [*Accuracy*],
    table.hline(),
    [Unnormalized], [fc6], [82.69%],
    [Normalized], [fc6], [83.33%],
    table.hline(),
  )
]

=== Unnormalized
#figure(
  image("output/Chest_X-Ray_Unnormalized.png")
)

=== Normalized
#figure(
  image("output/Chest_X-Ray_Normalized.png")
)