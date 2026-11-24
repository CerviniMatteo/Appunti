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
    columns: 4,
    align: center,
    stroke: none,
    table.hline(),
    [*Normalization*], [*conv2*], [*conv5*], [*fc7*],
    table.hline(),
    [Unnormalized], [58.00\%], [67.67\%], [*90.67\%*],
    [Normalized], [68.00\%], [76.00\%], [*92.67\%*],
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
    columns: 4,
    align: center,
    stroke: none,
    table.hline(),
    [*Normalization*], [*conv2*], [*conv5*], [*fc7*],
    table.hline(),
    [Unnormalized], [81.57\%], [*83.97\%*], [81.73\%],
    [Normalized], [83.01\%], [*84.62\%*], [83.17\%],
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