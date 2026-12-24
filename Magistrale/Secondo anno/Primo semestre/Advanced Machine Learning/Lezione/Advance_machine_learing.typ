#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Advanced Machine Learning ", subtitle: "Course notes", author: "Cervini Matteo", date: "A.A. 26/27")

#pagebreak()

#outline(
  title: [Table of Contents],
)


#pagebreak()
#include "chapters/Introduction.typ"
#pagebreak()
#include "chapters/FFN.typ"
#pagebreak()
#include "chapters/Optimization.typ"
#pagebreak()
#include "chapters/CNN.typ"
#pagebreak()
#include "chapters/ResNet.typ"
#pagebreak()
#include "chapters/Model_compression.typ"
#pagebreak()
#include "chapters/RNN.typ"
#pagebreak()
#include "chapters/Encoders_Decoders.typ"
#pagebreak()
#include "chapters/Transformers.typ"
#pagebreak()
#include "chapters/Federeted_learning.typ"
#pagebreak()
#include "chapters/Self_supervised_learning.typ"