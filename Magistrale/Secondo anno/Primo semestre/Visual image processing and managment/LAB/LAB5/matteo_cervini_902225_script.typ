
#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Quinta consegna 
di laboratorio ", subtitle: "Corso di Visual Image Processing e Management", author: "Cervini Matteo", date: "A.A. 26/27")

= BOW detection

#figure(
  image("output/final_test_performance_step3_size384.png", width: 100%),
  caption: "Miglior configurazione di BOW per la rilevazione di oggetti:
  ° RUN CONFIGURATION
    Feature step: 3
    Image size: 384
  * BEST CONFIGURATION
    K: 600
    Classifier: CompactClassificationECOC
    Model details: CompactClassificationECOC
    CV Accuracy: 86.14%
  * FINAL TEST RESULTS
    Accuracy: 84.00%
    Macro F1: 0.8392"
)