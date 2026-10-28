#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Seconda consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= Adaptive gamma correction

#raw(read("script.m"), lang: "matlab")

\
\
\

#note[
+ Sono stati testati diversi valori del parametro *sigma spaziale* per entrambi i filtri, considerando i valori 1.1, 2, 2.5, 5, 10 e 20. Come configurazione finale, è stato scelto un valore di sigma spaziale pari a 2.5 per entrambi i filtri, mentre per il filtro bilaterale è stato impostato un *degree of smoothing* pari a 0.1. La scelta di sigma = 2.5 per il filtro gaussiano è motivata dalla comparsa di evidenti effetti *halo* per valori più elevati. Per il filtro bilaterale, invece, tale scelta consente di limitare la perdita di dettagli nelle texture con colori simili a quelli dello sfondo, come nel caso delle tende sovrapposte visivamente al soffitto.

+ All'aumentare di sigma spaziale nel filtro gaussiano, si osserva un effetto *halo* progressivamente più evidente attorno alla *bajoure*. Inoltre, l'aumento di sigma comporta una perdita di dettagli importanti, come quelli relativi agli infissi della finestra.

+ Per entrambi i filtri, un valore di sigma pari a 2.5 permette di ottenere una maschera di buona qualità. Tuttavia, per il filtro bilaterale, valori di sigma più elevati tendono a compromettere i dettagli delle tende in prossimità del soffitto.
]

#pagebreak()

#figure(
  image("enhanced_gaussian.png", width: 100%),
  caption: "Immagine ottenuta con la correzione gamma adattiva con filtro gaussiano"
)

#figure(
      image("enhanced_bilateral.png", width: 100%),
      caption: "Immagine ottenuta con la correzione gamma adattiva con filtro bilaterale"
  )
