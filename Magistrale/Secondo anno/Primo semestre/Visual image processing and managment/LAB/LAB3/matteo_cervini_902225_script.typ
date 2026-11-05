#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Terza consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= Raw camera pipeline
#figure(
  image("output/immagine_raw_to_srgb.jpg", width: 100%),
  caption: "Immagine ottenuta dalla pipeline di conversione da RAW a sRGB, con immagine non rumorosa"
)

#figure(
      image("output/immagine_raw_to_srgb_w_noise.jpg", width: 100%),
      caption: "Immagine ottenuta dalla pipeline di conversione da RAW a sRGB, con immagine rumorosa"
  )

#figure(
image("output/ssim_surface.png", width: 100%),
caption: "Grafico della superficie di SSIM tra l'immagine non rumorosa e quella rumorosa
Optimal parameters:
Degree of Smoothing: 0.10
Spatial Sigma: 7.00
Maximum SSIM (YCbCr 4:2:0): 0.85655"
)

