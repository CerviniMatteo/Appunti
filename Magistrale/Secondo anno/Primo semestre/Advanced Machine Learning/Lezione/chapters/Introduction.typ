#import "@preview/scholia:0.1.0": *
#import "../images/1/network.typ": network-diagram, palettes

= Introduction to Deep Learning

Deep learning is a subfield of machine learning that focuses on learning representations of data through deep neural networks. It has achieved remarkable success in computer vision, natural language processing, and speech recognition.

#figure(image("../images/1/1.png", width: 100%))

== What Spins and Learning Networks Share

In statistical physics and neural computation, spin systems and learning networks share a common mathematical structure based on energy landscapes.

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
  [Energy $E = -1/2 sum_(i,j) J_(i j) s_i s_j$], [Same form, with weights acting as couplings],
  [Low-energy states], [Stored patterns (memories)],
  [Temperature $T$], [Randomness of the dynamics; temperature in softmax],
  [$P(s) prop exp(-E(s) / T)$], [Boltzmann machine; softmax with negative energy as score],
)

#definition[Two Different Landscapes][
  In a Hopfield network, the energy is defined over neuron states while the weights remain fixed. A corrupted input evolves toward one of the stored patterns.

  During training, instead, the loss is defined over the network parameters (the weights and biases), and learning changes these parameters to reduce the loss.

  References: Hopfield (1982); Ackley, Hinton & Sejnowski (1985); Ramsauer et al. (2020).
]

#figure(image("../images/1/2.png", width: 55%))

== Artificial Intelligence and Expert Systems

Early artificial intelligence systems successfully tackled problems that are difficult for humans but relatively straightforward to formalize and solve computationally.

=== The Classical Paradigm

The classical approach relies on explicitly supplied rules or models. The system combines this knowledge with input data to produce results.

#align(center)[
  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr),
    align: center,
    gutter: 10pt,
    [#box(inset: 8pt, radius: 5pt, fill: palettes.light.def.transparentize(84%), stroke: 1pt + palettes.light.def)[Input: rules / models]],
    [$arrow.r$],
    [#box(inset: 8pt, radius: 5pt, fill: palettes.light.def.transparentize(72%), stroke: 1pt + palettes.light.def)[Expert system]],
    [$arrow.r$],
    [#box(inset: 8pt, radius: 5pt, fill: palettes.light.def.transparentize(84%), stroke: 1pt + palettes.light.def)[Results]],
  )
]

=== The Knowledge Base Approach

Many AI projects attempted to encode knowledge about the world in formal languages, allowing computers to reason through automatic logical inference. However, manually describing the world in a sufficiently complete and precise way is extremely difficult.

#definition[The True Challenge][
  Enable artificially intelligent systems to solve tasks that are easy for people to perform but hard for people to describe formally.
]

== Moravec's Paradox

#figure(image("../images/1/3.png", width: 100%))

#definition[The Paradox][
  Tasks that are intuitive and effortless for humans can be extremely difficult for computers, while tasks that require substantial human reasoning can be relatively easy to automate.
]

#note[
  Tasks that resisted formal description have increasingly yielded not to better hand-written rules, but to representations learned from data. Robust physical interaction remains a comparatively open challenge.
]

== Why Representation Is the Central Problem

#figure(image("../images/1/4.png", width: 100%))

#definition[Representation Learning][
  The model learns not only the mapping from a representation to an output, but also the representation itself.
]

== Same Data, Different Representation

#figure(image("../images/1/5.png", width: 100%))

#note[
  A suitable representation can turn a problem that is not linearly separable in its original space into one that is linearly separable in a transformed space.
]

== The Kernel Trick

A nonlinear classification problem can sometimes be made linearly separable by mapping the original feature vectors from an $n$-dimensional space into a higher-dimensional feature space of dimension $m$.

Let the feature mapping be

$ f: RR^n -> RR^m $

and define the kernel function as the inner product in the transformed space:

$ K(x,y) = chevron.l f(x), f(y) chevron.r $

Computing the kernel directly from its definition would require first evaluating $f(x)$ and $f(y)$ and then calculating their inner product, which can be expensive when $m$ is very large. The *kernel trick* consists of finding a function that computes this inner product directly from the original inputs, without explicitly constructing the high-dimensional representations.

=== Example: The Polynomial Kernel

Consider two three-dimensional vectors:

$ x = (x_1, x_2, x_3), quad y = (y_1, y_2, y_3) $

Define the feature mapping

$ f(x) = (x_1 x_1, x_1 x_2, x_1 x_3, x_2 x_1, x_2 x_2, x_2 x_3, x_3 x_1, x_3 x_2, x_3 x_3) $

This maps a three-dimensional vector into a nine-dimensional feature space. Its kernel is

$
  K(x,y) = (chevron.l x,y chevron.r)^2
  = (x_1 y_1 + x_2 y_2 + x_3 y_3)^2
  = chevron.l f(x), f(y) chevron.r
$

For example, let

$ x = (1,2,3), quad y = (4,5,6) $

The explicit feature mappings are

$ f(x) = (1,2,3,2,4,6,3,6,9) $

$ f(y) = (16,20,24,20,25,30,24,30,36) $

Their inner product requires summing nine products:

$
  K(x,y) = chevron.l f(x),f(y) chevron.r
  = 16 + 40 + 72 + 40 + 100 + 180 + 72 + 180 + 324
  = 1024
$

Using the kernel directly, without constructing either feature vector:

$
  K(x,y) = (1 dot 4 + 2 dot 5 + 3 dot 6)^2
  = (32)^2
  = 1024
$

More generally, the polynomial kernel of degree $d$ is

$ K(x,y) = (chevron.l x,y chevron.r + c)^d $

where $c$ is a constant.

== Four Approaches to the Same Task

#figure(image("../images/1/6.png", width: 100%))

== Representation Learning: The Core of Deep Learning

Machine learning can be used not only to learn the mapping between input and output, but also to discover the representation itself. An autoencoder is a classic example.

The goal is to identify the *factors of variation* that explain the observed data: underlying properties or abstractions, not directly observable, that help explain its variability.

For example, the appearance of a car in an image depends on its position, color, viewing angle, illumination, and surroundings. The value of an individual pixel may change dramatically with lighting even though the object remains the same.

== Deep Learning and Computational Depth

*Deep learning* addresses representation learning by expressing complex representations in terms of simpler ones. A network can therefore build complex concepts by combining simpler features across successive layers.

#figure(image("../images/1/7.png", width: 90%))
#figure(network-diagram())
#figure(image("../images/1/8.png", width: 100%))
#figure(image("../images/1/9.png", width: 100%))

== Distributed Representations

#definition[Distributed Representation][
  A distributed representation is a many-to-many relationship between concepts and computational units:

  - Each concept is represented by multiple units.
  - Each unit can participate in representing multiple concepts.
]

#figure(image("../images/1/10.png", width: 100%))

This organization allows a network to represent combinations that may never have appeared in the training data. For example, if the network has learned representations of *blue* and *triangle* separately, it may be able to represent a blue triangle even if that exact combination was never observed.

== Why Distributed Codes Scale

#figure(image("../images/1/11.png", width: 100%))

== History: Four Waves and Two Winters

#figure(image("../images/1/12.png", width: 100%))
#figure(image("../images/1/13.png", width: 80%))

== Why Now? Three Compounding Drivers

#figure(image("../images/1/14.png", width: 100%))

== Representation Learning and the Bitter Lesson

#figure(image("../images/1/16.png", width: 100%))

Systems able to learn representations from data and exploit increasing computational resources often outperform systems that depend on manually engineered features.

== The Training Loop

#figure(image("../images/1/17.png", width: 100%))

== Back to the Opening: Myths Revisited

#table(
  columns: (1.5fr, 0.9fr, 2.5fr),
  inset: 6pt,
  align: left + horizon,
  stroke: (x: none, y: 0.5pt + palettes.light.def),
  fill: (_, y) => if y == 0 { palettes.light.def.transparentize(84%) } else { none },
  table.header(
    text(fill: palettes.light.def, weight: "bold")[Statement],
    text(fill: palettes.light.def, weight: "bold")[Verdict],
    text(fill: palettes.light.def, weight: "bold")[Explanation],
  ),
  [1 · Deep learning is a recent invention], [Mostly a myth], [Core ideas date back to 1943–1986; what changed is the scale of data and computation.],
  [2 · It always needs millions of labeled examples], [It depends], [Self-supervised pre-training and transfer learning reduce labeling needs; small-data settings still require careful regularization.],
  [3 · A bigger model is always better], [Myth], [Performance gains depend on scaling data and computation alongside model size. Undertrained large models can waste computational resources (Hoffmann et al., 2022).],
  [4 · Neural networks are black boxes], [Partly true], [Layers, losses, and gradients are mathematically specified, but explaining the behavior of a particular trained network remains an open research area.],
  [5 · More layers always help], [Myth], [Very deep plain networks can become difficult to optimize; residual connections and normalization help address this problem (He et al., 2016).],
  [6 · Passing expert exams implies basic visual competence], [Myth], [Capabilities can be uneven: strong aggregate performance can coexist with failures on apparently simple tasks.],
)

== How Does a Language Model Choose the Next Word?

#figure(image("../images/1/18.png", width: 100%))

== Why Does Training Sometimes Fail?

#figure(image("../images/1/19.png", width: 100%))

#note[
  A useful first sanity check is whether the model can overfit a tiny dataset, such as ten examples. If it cannot, investigate the implementation, loss, gradients, and optimization before blaming the dataset.
]

== When Can I Trust a Model's Answer?

#figure(image("../images/1/20.png", width: 100%))

#note[
  The probability assigned to a text is not the probability that the text is true. Evaluate models on the task that matters, verify important claims, and report failures.
]

#pagebreak()

= Feature Detectors and Deep Neural Networks

== Hidden Units as Self-Organized Feature Detectors

When a multi-layer neural network is trained on raw visual inputs, such as $8 times 8$ handwritten digit images flattened into a 64-element input vector, hidden units can learn to act as *feature detectors*.

A hidden unit computes a weighted combination of the input pixels. During training, its weights can become more sensitive to a particular subset of pixels or visual pattern.

For example:

- *Horizontal-line detector:* A unit with strong weights connected to pixels in the top row may respond strongly when a horizontal stroke appears near the top edge.
- *Corner or region detector:* A unit with strong weights connected to the top-left $2 times 3$ region may respond to a dark pattern in that area.

== Elementary Features Learned by Networks

When trained on handwritten digits, first-layer hidden units often learn basic geometric patterns shared by several classes:

- *Vertical lines:* Found in digits such as 1, in the stem of 4, and on the right side of 9.
- *Horizontal lines:* Found at the top of 7, at the base of 2, and along the top or bottom of 0.
- *Curves and loops:* Found in the upper loop of 9, the lower loop of 6, and the curved regions of 2.

== Position Sensitivity and Hierarchical Feature Learning

A basic feature detector may be sensitive to the spatial location at which a pattern occurs. For example, a unit trained to detect a horizontal line in the top row does not automatically detect the same line in the middle or bottom row.

Successive layers can combine these position-specific responses into more complex representations:

1. *First hidden layer:* Detects elementary strokes at particular positions, such as top, middle, or bottom horizontal lines.
2. *Second hidden layer:* Combines lower-level responses into more complex patterns, such as a horizontal line occurring at one of several positions or a loop in a particular region.
3. *Deeper and output layers:* Combine these higher-level components to recognize complete digits. For example, a loop together with a right-side vertical stroke can contribute to recognizing a 9.

Position invariance is not guaranteed merely by adding fully connected layers; convolution, weight sharing, and pooling are the usual mechanisms for it.

== Layer-Wise Pre-Training

Historically, training deep networks by adjusting all layers simultaneously was difficult: optimization often failed to find useful features in the early layers.

One influential approach was *greedy layer-wise unsupervised pre-training*:

1. *Train one layer at a time:* Starting from the first hidden layer, train each layer sequentially with an unsupervised objective, commonly an autoencoder or a restricted Boltzmann machine.
2. *Learn a compressed representation:* An autoencoder maps an input to a hidden representation (*encoding*) and then reconstructs the original input (*decoding*). A bottleneck encourages the hidden layer to retain the most informative structure rather than simply copying the input.
3. *Stack the learned layers:* The representation produced by one trained layer becomes the input to the next layer.
4. *Supervised fine-tuning:* Add the output layer and train the complete network on labeled examples.