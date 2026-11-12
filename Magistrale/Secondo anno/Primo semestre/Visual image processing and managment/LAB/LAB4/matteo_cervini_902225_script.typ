
#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Quarta consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= Object detection

#figure(
  image("output/manual_contour.png", width: 100%),
  caption: "Contorno manuale dell'elefante, trasformato nella scena mediante la trasformazione affine stimata."
)

#figure(
  image("output/automatic_bounding_box.png", width: 100%),
  caption: "Bounding box automatico ottenuto trasformando i vertici dell'immagine template nella scena."
)

#figure(
  image("output/box_keypoints.png", width: 100%),
  caption: "Keypoints SURF rilevati nell'immagine template."
)

#figure(
  image("output/scene_keypoints.png", width: 100%),
  caption: "Keypoints SURF rilevati nell'immagine della scena."
)

#figure(
  image("output/matched_features.png", width: 100%),
  caption: "Corrispondenze tra i descrittori SURF estratti dalle due immagini."
)

#figure(
  image("output/inlier_features.png", width: 100%),
  caption: "Corrispondenze classificate come inlier dopo la stima robusta della trasformazione affine mediante RANSAC."
)