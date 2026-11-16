#import "@preview/scholia:0.1.0": *
#import "../images/1/network.typ": network-diagram, palettes

= Introduction to Deep Learning
Deep learning is a subfield of machine learning that focuses on learning representations of data through deep neural networks. It has achieved remarkable success in various domains, including computer vision, natural language processing, and speech recognition.


#figure(
  image("../images/1/1.png", width: 100%)
)
== What Spins and Learning Networks Share

In statistical physics and neural computation, spin systems and learning networks share a common mathematical structure based on energy landscapes.

#block[
  #table(
    columns: (1fr, 1.3fr),
    inset: 8pt,
    stroke: 0.5pt + gray,
    fill: (_, y) => if y == 0 { palettes.light.def.transparentize(84%) },
    table.header(
      text(fill: palettes.light.def)[*System of spins*],
      text(fill: palettes.light.def)[*Network*],
    ),
    [Spin $s_i = plus.minus 1$], [Neuron state $s_i = plus.minus 1$],
    [Coupling $J_(i j)$], [Weight $W_(i j)$],
    [Energy $E = -1/2 sum_(i,j) J_(i j) s_i s_j$], [Same form, weights as couplings],
    [Low-energy states], [Stored patterns (memories)],
    [Temperature $T$], [Randomness of the dynamics; temperature of the softmax], [$P(s) prop exp(-E(s) / T)$], [Boltzmann machine; softmax with negative energy as score)],
  )
]

#definition[Two Different Landscapes][In a Hopfield network, the energy is defined over the neuron states, with fixed weights (a corrupted input relaxes toward stored patterns A, B, or C).

In training, the loss is defined over the weights.

References: Hopfield (1982); Ackley, Hinton & Sejnowski (1985); Ramsauer et al. (2020).
]

#figure(
  image("../images/1/2.png", width: 55%)
)

== Artificial Intelligence & Expert Systems

In the early days of Artificial Intelligence, the field rapidly tackled and solved problems that are complex for human beings but relatively straightforward for computers.

=== The Classical Paradigm

#align(center)[
  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr),
    rows: (auto, auto, auto),
    gutter: 10pt,
    align: center,
    [], [], [#box(
      width: 110%,
      inset: 10pt,
      radius: 5pt,
      fill: palettes.light.def.transparentize(84%),
      stroke: 1pt + palettes.light.def,
    )[ #text(fill: palettes.light.def)[*Input*:  Rules / Models] ]], [], [],
    [], [], [#text(size: 18pt, fill: palettes.light.def)[$arrow.b$]], [], [],
    [#box(
      width: 100%,
      inset: 10pt,
      radius: 5pt,
      fill: palettes.light.def.transparentize(84%),
      stroke: 1pt + palettes.light.def,
    )[ #text(fill: palettes.light.def)[*Input*:] Data]],
    [#text(size: 18pt, fill: palettes.light.def)[$arrow.r$]],
    [#box(
      width: 100%,
      inset: 10pt,
      radius: 5pt,
      fill: palettes.light.def.transparentize(72%),
      stroke: 1pt + palettes.light.def,
    )[ #text(fill: palettes.light.def)[Expert System] ]],
    [#text(size: 18pt, fill: palettes.light.def)[$arrow.r$]],
    [#box(
      width: 100%,
      inset: 10pt,
      radius: 5pt,
      fill: palettes.light.def.transparentize(82%),
      stroke: 1pt + palettes.light.def,
    )[ #text(fill: palettes.light.def)[Results] ]],
  )
]
=== The Knowledge Base Approach
Many projects have tried to hard-code knowledge about the world in formal languages so that a computer can reason using automatic logic inference. However, hard-coding knowledge about the world is a massive challenge.

#definition[The True Challenge][
Enable artificially intelligent systems to solve tasks that are easy for people to perform but hard for people to describe formally.
]

== Moravec's Paradox

#figure(
  image("../images/1/3.png", width: 100%)
)

#definition[The Paradox][Whatever is very simple for a human is very hard for a computer, and whatever is very hard for a human is simple for a computer.]
#note[Tasks that resisted formal description have yielded not to better rules but to learned representations. Robust physical interaction remains a comparatively open challenge.]
== Why Representation Is the Central Problem

#figure(
  image("../images/1/4.png", width: 100%)
)

#definition[Representation learning][The model discovers the representation itself, not only the mapping from representation to output]

== Same Data, Different Representation
#figure(
  image("../images/1/5.png", width: 100%)
)
#note[The right representation turns an impossible linear problem into a trivial one. Learning the representation is what deep networks add.]

== Four Approaches to the Same Task

#figure(
  image("../images/1/6.png", width: 100%)
)

== Representation Learning: The Core of Deep Learning

One solution is to use machine learning not only to find the mapping between input and output but also to find the representation itself.
This approach is called representation learning.
#note[The quintessential example of a representation learning algorithm is the autoencoder.]

#block[
  #set text(size: 0.9em, fill: palettes.dark.hairline.transparentize(0.84%))
  #table(
    columns: (auto),
    inset: 8pt,
    stroke: 0.5pt + gray,
    fill: (_, y) => if calc.rem(y, 2) == 0 { palettes.light.def.transparentize(84%) } else { none },
    [*The goal is to identify the factors of variation that explain the observed data (they might not be directly observable!).*],
    [*They might be seen as concepts or abstractions that help us make sense of the rich variability in the data.*],
    [*The individual pixel in an image of a red car may be very close to black at night!*],
    [*Many factors of variation influence every single piece of data we are able to observe.*],
    [*A factor of variation to identify a car in a photograph could be its position, color, angle, or the brightness of the sun.*],
    [*To identify the factors of variation means to extract high-level, abstract features from raw data.*],
    [*Not easy!*],
  )
]

== Deep Learning & Computational Depth
*Deep learning* solves this central problem in representation learning by introducing representations that are expressed in therms of other, simpler representations.

It enables the computer to build complex concepts starting from simple concepts.

#figure(
  image("../images/1/7.png", width: 90%)
)

#figure(
  network-diagram(),
)


#figure(
  image("../images/1/8.png", width: 100%)
)

#figure(
  image("../images/1/9.png", width: 100%)
)

== Distributed Representations

#definition[Definition][A distributed representation means a many-to-many relationship between two types of representation (such as concepts and neurons):

Each concept is represented by many neurons.

Each neuron participates in the representation of many concepts.
]

== Distributed	Representations

#figure(
  image("../images/1/10.png", width: 100%)
)

#definition[Many-to-many][Each concept is represented by many units, each unit participates in many concepts. A never-observed combination, such as a blue triangle, is already representable. Word embeddings apply this principle to language.]

== Why	Distributed	Codes	Scale

#figure(
  image("../images/1/11.png", width: 100%)
)

== History: Four Waves, Two Winters

#figure(
  image("../images/1/12.png", width: 100%)
)

#figure(
  image("../images/1/13.png", width: 80%)
)

== Why Now? Three Compounding Drivers 

#figure(
  image("../images/1/14.png", width: 100%)
)

== Four	Waves,	Two	Winters

#figure(
  image("../images/1/15.png", width: 100%)
)

== Representation	Learning	Is	the	Bitter	Lesson	Applied	to	Features

#figure(
  image("../images/1/16.png", width: 100%)
)

== The	Training	Loop:	One	Picture	of	the	Course

#figure(
  image("../images/1/17.png", width: 100%)
)

== Back	to	the	Opening:	Myths	Revisited
#block[
#set text(size: 0.9em)
#table(
  columns: (1.5fr, 0.9fr, 2.5fr),
  inset: 6pt,
  align: left + horizon,
  stroke: (x: none, y: 0.5pt + palettes.light.def),
  fill: (_, y) => if y == 0 { palettes.light.def.transparentize(84%) } else { none },

  // Intestazione
  table.header(
    text(fill: palettes.light.def, weight: "bold")[Statement],
    text(fill: palettes.light.def, weight: "bold")[Verdict],
    text(fill: palettes.light.def, weight: "bold")[Explanation],
  ),

    [1 · Deep learning is a recent invention],
    [Mostly a myth],
    [The core ideas date from 1943–1986; what changed is the scale of data and compute.],
    [2 · It always needs millions of labeled examples],
    [It depends],
    [Self-supervised pre-training and transfer reduce labeling needs; small-data settings rely on regularization (Modules 5–7).],
    [3 · A bigger model is always better],
    [Myth],
    [Gains require data and compute to scale together; undertrained large models waste compute (Hoffmann et al., 2022).],
    [4 · Neural networks are black boxes],
    [Partly true],
    [Layers, losses and gradients are fully specified; explaining a specific trained network is an open research area.],
    [5 · More layers always help],
    [Myth],
    [Very deep plain networks degrade; residual connections and normalization address it (He et al., 2016).],
    [6 · A system that passes expert exams can also read an analog clock],
    [Myth],
    [Capability is jagged: strong aggregate results coexist with simple failures (Stanford HAI, 2026).],
  )
  ]
== How	Does	a	Language	Model	Choose	the	Next	Word?

#figure(
  image("../images/1/18.png", width: 100%)
)

== Why	Does	Training	Sometimes	Fail?
#figure(
  image("../images/1/19.png", width: 100%)
)

#note[First sanity check: can the model overfit ten examples? If not, the problem is in the code or the optimization, not in the data.]

== When	Can	I	Trust	a	Model's	Answer?
#figure(
  image("../images/1/20.png", width: 100%)
)

#note[The probability of a text is not the probability that it is true: evaluate on your task, verify what matters, report failures.]