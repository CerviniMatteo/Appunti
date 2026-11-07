#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Cloud computing ", subtitle: "Course notes", author: "Cervini Matteo", date: "A.A. 26/27")

#pagebreak()

#outline(
  title: [Table of Contents],
)

#pagebreak()

#include "chapters/Introduction.typ"

#pagebreak()

#include "chapters/Properties_and_characteristics.typ"

#pagebreak()

#include "chapters/Virtualization.typ"

#pagebreak()

#include "chapters/Amazon_AWS.typ"

#pagebreak()

#include "chapters/Amazon_auto_scaling.typ"

#pagebreak()

#include "chapters/Azure_PaaS.typ"

#pagebreak()

#include "chapters/Serveless_computing.typ"

#pagebreak()

#include "chapters/Service_computing.typ"

#pagebreak()

#include "chapters/Microservices.typ"