#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Prima consegna di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= Color transfer

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,

  grid.cell(
    figure(
      image("colorTransfer/montanga_innevata.jpeg", width: 100%),
      caption: "Immagine senza color transfer"
    )
  ),
  grid.cell(
    align(horizon)[
      #figure(
        image("colorTransfer/epico-tramonto-al-di-sopra-di-un-stratificato-montagna.jpg", width: 100%),
        caption: "Immagine 2 da cui prendere i colori"
      )
    ]
  )
)
    
#figure(
  image("colorTransfer/output/result.png", width: 50%),
  caption: "Immagine risultante dopo il color transfer"
)

= Croma keying

#raw(read("godzilla_chromakey/script.m"), lang: "matlab")

#figure(
  image("godzilla_chromakey/godzilla_1.jpg", width: 80%),
  caption: "Immagine dalla quale calcolare la maschera per il croma keying"
)

#figure(
      image("godzilla_chromakey/output/crop_1.png", width: 8%),
      caption: "Prima patch dell'immagine"
  )

#figure(
  rect(
    stroke: black,
    image("godzilla_chromakey/output/mask_1.png", width: 100%)
  ),
  caption: "Prima maschera dell'immagine"
)

#figure(
      image("godzilla_chromakey/output/cropedImg_1.png", width: 100%),
      caption: "Primo crop dell'immagine"
  )

#figure(
      image("godzilla_chromakey/output/crop_2.png", width: 8%),
      caption: "Seconda patch dell'immagine"
  )

#figure(
  rect(
    stroke: black,
    image("godzilla_chromakey/output/mask_2.png", width: 100%)
  ),
  caption: "Seconda maschera dell'immagine"
)

#figure(
      image("godzilla_chromakey/output/cropedImg_2.png", width: 100%),
      caption: "Secondo crop dell'immagine"
  )


#figure(
      image("godzilla_chromakey/output/crop_3.png", width: 15%),
      caption: "Terza patch dell'immagine"
  )

#figure(
  rect(
    stroke: black,
    image("godzilla_chromakey/output/mask_3.png", width: 100%)
  ),
  caption: "Terza maschera dell'immagine"
)

#figure(
        image("godzilla_chromakey/output/cropedImg_3.png", width: 100%),
      caption: "Terzo crop dell'immagine"
  )

#figure(
  rect(
    stroke: black,
    image("godzilla_chromakey/output/mask_final.png", width: 100%)
  ),
      caption: "Maschera"
  )


#figure(
      image("godzilla_chromakey/output/segmented_im1.png", width: 100%),
    caption: "Immagine 1 segmentata"
)

#figure(
      image("godzilla_chromakey/output/segmented_im2.png", width: 100%),
    caption: "Immagine 2 segmentata"
)

#figure(
      image("godzilla_chromakey/output/result.png", width: 100%),
    caption: "Immagini segmentate sovrapposte"
)
