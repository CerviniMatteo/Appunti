#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Seconda consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= Adaptive gamma correction
#figure(
  image("enhanced_gaussian.png", width: 100%),
  caption: "Immagine ottenuta con la correzione gamma adattiva con filtro gaussiano"
)

#figure(
      image("enhanced_bilateral.png", width: 100%),
      caption: "Immagine ottenuta con la correzione gamma adattiva con filtro bilaterale"
  )

#figure(
image("mask_gaussian.png", width: 100%),
caption: "Illumination mask ottenuta con il filtro gaussiano"
)

#figure(
    image("mask_bilateral.png", width: 100%),
    caption: "Illumination mask ottenuta con il filtro bilaterale"
)
