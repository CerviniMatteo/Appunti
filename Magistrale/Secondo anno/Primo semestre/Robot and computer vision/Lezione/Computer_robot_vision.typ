#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Computer and robot vision ", subtitle: "Course notes", author: "Cervini Matteo", date: "A.A. 26/27")

#pagebreak()

#outline(
  title: [Table of Contents],
)

#pagebreak()

#include "chapters/Image Formation.typ"
#pagebreak()
#include "chapters/Stereoscopy.typ"
#pagebreak()
#include "chapters/Bayesian_filtering.typ"
#pagebreak()
#include "chapters/Analysis_of_sequences.typ"
#pagebreak()
#include "chapters/Robot_vision.typ"
#pagebreak()
#include "chapters/Appendix.typ"