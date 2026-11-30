#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3"


= Convolutional Neural Networks

Computer Vision (CV) aims to give machines the ability to visually perceive and understand the world. It focuses on automatically extracting, analysing, and interpreting useful information from single images or sequences of images through theoretical and algorithmic methods.

== Introduction to Computer Vision and Imaging

#definition[Image][
An image is represented as a two-dimensional array of pixels arranged in a rectangular grid.

- It has a definite *width* and *height*, both measured in pixels.
- Each pixel represents a small square element of the image, with a fixed physical size on a given display, called *pixel size*.
- *Grayscale images* are represented by a single matrix, where each element stores the intensity (brightness) of the corresponding pixel.
- *Color images* are typically represented using three matrices, corresponding to the Red, Green, and Blue (RGB) channels. Each matrix stores the intensity of one color component for every pixel.

Thus, each pixel in an RGB image can be represented as a three-dimensional vector:

$ "pixel" = (R, G, B) $
]

#figure(
  image("../images/4/1.png")
)

The goal of CV is to enable machines to recognize patterns, objects, and scenes within images.

#note[
  *Supervised learning* aims to discover patterns in data that relate input attributes to a target variable (class or category). These patterns are then used to predict target values for new, unseen instances, for example in classification tasks.
]

=== Correspondence Between Images

One of the main challenges in Computer Vision is establishing *correspondences* between images. This is particularly important in stereoscopic vision, where two images xof the same scene are captured from different viewpoints.

Finding corresponding points or regions is challenging because the same objects may appear differently across images due to:

- *Occlusions*: parts of an object may be hidden or visible in only one image.
- *Lighting variations*: changes in illumination can alter the appearance of objects.
- *Noise*: image degradation can affect the reliability of visual information.

=== Challenges in Object Recognition

Object recognition introduces additional challenges, since the same object or object category can exhibit significant visual variations across images.

Convolutional Neural Networks (CNNs) address these challenges by learning meaningful visual features and representations directly from image data. However, reliable recognition remains difficult due to:

- *Occlusions*: objects may be partially hidden.
- *Pose variations*: objects may appear with different orientations or viewpoints.
- *Multiple instances*: several objects, potentially belonging to the same class, may appear in a single image.
- *Intra-class variations*: objects belonging to the same class may have significantly different appearances.
- *Inter-class similarities*: objects belonging to different classes may share similar visual characteristics.

=== Objective of Computer Vision Models

The objective is to design and train model architectures capable of learning robust visual representations from individual objects or entire scenes.

Depending on the task, these models should be able to:

- *Recognize*: identify the same object across different images and viewpoints.
- *Classify*: assign objects to the correct semantic category.
- *Localize*: determine the position and spatial extent of objects within an image.

These capabilities should remain reliable even in the presence of the visual variations and challenges described above.

=== Hand crafted Features vs. Learned Features

Before deep learning, computer vision systems commonly relied on hand-crafted features: experts designed algorithms to extract useful image properties, such as edges, corners, or textures. A separate classifier then used these features to make predictions. CNNs take a different approach, learning task-specific features directly from training images, as shown in @5.4.

=== Feature Hierarchy

Convolutional Neural Networks learn a *hierarchy of feature representations*, where each successive layer extracts increasingly complex and abstract features from the input image.

- Each stage applies a trainable, non-linear transformation to the representations produced by the previous stage.
- Early layers typically learn low-level features, such as edges, corners, and textures, while deeper layers capture higher-level structures, object parts, and semantic concepts.
- Lower-level representations can be shared across multiple tasks, reducing redundant feature extraction and allowing different tasks to build upon the same learned features.

#figure(
  image("../images/4/2.png", width: 80%),
  caption: "Hand crafted features vs deep learning"
)<5.4>


#figure(
  image("../images/4/3.png"),
  caption: "Feature hierarchy in CNNs"
)

#figure(
  image("../images/4/4.png")
)

#figure(
  image("../images/4/5.png"),
  caption: "Feature composition "
)

== Deep Learning for Computer Vision

Deep Learning has revolutionized Computer Vision by enabling the automatic learning of *hierarchical feature representations* from large-scale image datasets, reducing the need for manually designed features.

To achieve this, different deep learning architectures have been developed, each designed to learn specific patterns and relationships within data.

#figure(
  image("../images/4/6.png")
)

*Feedforward Neural Networks (FFNs)* are among the fundamental deep learning architectures. They process information through successive layers, transforming input data into increasingly complex representations. Information flows in a single direction, from input to output, without cycles or feedback connections.

*Feedback Neural Networks:* Unlike feedforward networks, they contain feedback connections that allow information to flow back to previous layers or neurons, creating cycles within the network. This enables the network to retain and reuse information from previous computations, potentially maintaining an internal state. Recurrent Neural Networks (RNNs) are a common example of feedback architectures and are particularly useful for processing sequential data.

*Recurrent Neural Networks (RNNs):* Introduce recurrent connections that allow information from previous time steps to influence the current computation. They maintain a hidden state that acts as a memory of previously processed inputs, making them suitable for sequential data such as time series, text, and video.

*Bidirectional Neural Networks:* Process sequential data in both forward and backward directions. By combining information from past and future elements, they build representations using the entire sequence context. Bidirectional RNNs are a common example.

*Convolutional Neural Networks (CNNs):* Designed specifically for grid-like data, such as images. They exploit spatial relationships between neighboring pixels through convolutional operations, learning increasingly complex visual features while preserving spatial information.

Regardless of the architecture, neural networks generally rely on *Backpropagation* as a fundamental training mechanism.

#figure(
  image("../images/4/7.png", width: 80%),
)
#figure(
  image("../images/4/8.png", width: 80%),
)

==  Image filtering and Convolution


== Convolutional Neural Networks (CNNs)

Convolutional Neural Networks (CNNs) are deep learning architectures inspired by the biological visual system. They are specifically designed to process grid-like data, such as images, by exploiting the spatial relationships between neighboring pixels.

CNNs are among the most widely used architectures in Computer Vision because they can automatically learn relevant visual features directly from image data.

Their architecture consists of multiple stacked stages of feature extractors. Each stage applies trainable transformations to the representations produced by the previous one, progressively learning more complex features.

- *Lower stages* detect local, low-level features such as edges, corners, and textures.
- *Intermediate stages* combine these features into more complex patterns, such as shapes and object parts.
- *Higher stages* capture more global and abstract representations, becoming increasingly invariant to local variations in appearance, position, and other visual transformations.

This hierarchical feature extraction allows CNNs to recognize objects and patterns even when their visual appearance changes across different images.
#figure(
  image("../images/4/9.jpeg", width: 100%),
)



=== Local Connectivity and Weight Sharing

#let typst-rotate = rotate

// Helper per disegnare un parallelepipedo isometrico/assonometrico
#let draw-box(origin, w, h, d, fill-color, stroke-color: black) = {
  import cetz.draw: *
  let (x, y) = origin
  let dx = d * 0.6
  let dy = d * 0.5
  
  // Faccia frontale
  rect((x, y), (x + w, y + h), fill: fill-color, stroke: stroke-color)
  // Faccia superiore
  line((x, y + h), (x + dx, y + h + dy), (x + w + dx, y + h + dy), (x + w, y + h), close: true, fill: fill-color.lighten(20%), stroke: stroke-color)
  // Faccia laterale destra
  line((x + w, y), (x + w + dx, y + dy), (x + w + dx, y + h + dy), (x + w, y + h), close: true, fill: fill-color.darken(15%), stroke: stroke-color)
}


Unlike fully connected neural networks, where each neuron is connected to every input element, CNNs exploit two fundamental properties: *local connectivity* and *weight sharing*. These properties allow the network to reduce the number of trainable parameters while preserving the spatial structure of images.

==== Local Connectivity

In a CNN, each neuron is connected only to a small local region of the input, called its *receptive field*. Instead of processing the entire image at once, each neuron focuses on a limited neighborhood of pixels.

#example[Consider an RGB input image of size $32 times 32 times 3$. A neuron with a receptive field of size $5 times 5 times 3$ receives information from only 75 input values, rather than all 3072 values of the image.
]

#block(
  fill: palettes.light.eg.transparentize(84%),
  stroke: (left: 2.5pt + palettes.light.eg),
  inset: 10pt
)[
The connections between the input region and the neuron are associated with 75 weights, plus an optional bias. The neuron combines these values to produce a single activation.

#figure(
  cetz.canvas({
    import cetz.draw: *
    
    // Volume di input 32x32x3
    draw-box((0, 0), 0.4, 3.2, 1.8, rgb("#e8d5d5"))
    content((0.2, -0.3), [3])
    content((1.4, 0.3), [32])
    content((1.7, 2.5), [32])

    // Patch 5x5x3
    draw-box((0.1, 1.3), 0.3, 0.7, 0.5, rgb("#cfa8a8"))

    // Neurone target
    let neuron-pos = (3.2, 1.8)
    
    // Connessioni dalla patch al neurone
    line((0.4, 1.3), neuron-pos, stroke: 0.7pt)
    line((0.4, 2.0), neuron-pos, stroke: 0.7pt)
    line((0.7, 1.55), neuron-pos, stroke: 0.7pt)
    line((0.7, 2.25), neuron-pos, stroke: 0.7pt)

    circle(neuron-pos, radius: 0.18, fill: rgb("#c9daf8"), stroke: black)
    content((3.2, 2.4), align(center, text(fill: blue, size: 8pt)[a hidden neuron in\ next layer]))
  }),
  caption: [Local connectivity: a $5 times 5 times 3$ patch connects to a single neuron (75 weights).]
)

Each neuron therefore processes only a portion of the input, learning to detect local patterns such as edges, corners, and textures.

This differs from a fully connected architecture, where every neuron in a layer receives information from all the units in the previous layer. Local connectivity limits the number of connections and allows the network to exploit the spatial organization of images.

#figure(
  cetz.canvas({
    import cetz.draw: *

    // --- BEFORE ---
    // Piano immagine inclinato
    line((0, 0), (1.8, 1.2), (1.8, 3.2), (0, 2.0), close: true, fill: luma(220), stroke: black)
    content((0.9, 1.6), typst-rotate(-30deg)[Input Image])
    content((0.9, -0.5), [*Before*])

    let n1 = (3.2, 2.4)
    // Connessioni dense da tutta l'immagine al primo neurone
    for i in range(6) {
      for j in range(5) {
        let px = 0.2 + i * 0.28
        let py = 0.3 + i * 0.18 + j * 0.35
        line((px, py), n1, stroke: 0.3pt + black.transparentize(30%))
      }
    }
    circle(n1, radius: 0.15, fill: white, stroke: black)
    circle((3.2, 1.9), radius: 0.15, fill: white, stroke: black)
    circle((3.2, 1.4), radius: 0.15, fill: white, stroke: black)
    content((3.2, 0.9), [$dots.v$])

    // --- NOW ---
    let ox = 5.0
    line((ox, 0), (ox + 1.8, 1.2), (ox + 1.8, 3.2), (ox, 2.0), close: true, fill: luma(220), stroke: black)
    content((ox + 0.9, -0.5), [*Now*])

    let colors = (black, red, green.darken(20%), blue)
    for idx in range(4) {
      let c = colors.at(idx)
      let ny = 2.6 - idx * 0.7
      let nx = ox + 3.2 - idx * 0.2
      let n-pos = (nx, ny)
      
      // Patch locale diversa per ogni neurone
      let base-x = ox + 1.2 - idx * 0.35
      let base-y = 2.2 - idx * 0.45
      for r in range(3) {
        for col in range(3) {
          line((base-x + col * 0.15, base-y + r * 0.15), n-pos, stroke: 0.5pt + c)
        }
      }
      circle(n-pos, radius: 0.15, fill: white, stroke: 1.2pt + c)
    }
  }),
  caption: [Comparison between dense connectivity (Before) and spatial local connectivity (Now).]
)]

==== Depth Dimension and Feature Maps

At a given spatial position, multiple neurons can be connected to the same local input region while learning different filters. Although they receive information from the same receptive field, each neuron has its own weights and can therefore detect a different visual pattern.

For example, one filter may respond to vertical edges, another to horizontal edges, and another to particular textures.

The outputs of these neurons are stacked along the *depth dimension*. Thus, instead of producing a single activation for each spatial position, the network can produce multiple activation values, one for each filter.

#figure(
  cetz.canvas({
    import cetz.draw: *

    // Input volume
    draw-box((0, 0), 0.4, 3.2, 1.8, rgb("#e8d5d5"))
    content((0.2, -0.3), [3])
    content((1.4, 0.3), [32])
    content((1.7, 2.5), [32])

    // Patch
    draw-box((0.1, 1.3), 0.3, 0.7, 0.5, rgb("#cfa8a8"))

    // Tubo di neuroni lungo la profondità
    let bx = 2.8
    let by = 1.4
    draw-box((bx, by), 2.6, 0.6, 0.4, rgb("#eef2f8"), stroke-color: gray)

    // Raggi dalla patch al primo neurone della colonna
    let first-n = (bx + 0.3, by + 0.3)
    line((0.4, 1.3), (bx, by + 0.3), stroke: 0.7pt)
    line((0.4, 2.0), (bx, by + 0.3), stroke: 0.7pt)
    line((0.7, 1.55), (bx, by + 0.3), stroke: 0.7pt)
    line((0.7, 2.25), (bx, by + 0.3), stroke: 0.7pt)

    // 5 neuroni impilati
    for i in range(5) {
      circle((bx + 0.3 + i * 0.5, by + 0.3), radius: 0.18, fill: rgb("#c9daf8"), stroke: black)
    }

    // Freccia depth dimension
    line((bx + 0.2, by + 1.1), (bx + 2.5, by + 1.1), mark: (end: ">"), stroke: 1pt + blue)
    content((bx + 1.35, by + 1.35), text(fill: blue, size: 9pt)[depth dimension])
  }),
  caption: [Multiple neurons examine the same local region and are stacked along the depth dimension.]
)


As a filter slides across the input image, it computes an activation at each spatial position. The resulting two-dimensional array of activations is called a *feature map*.

Each filter produces one feature map. When multiple filters are applied to the input, their feature maps are stacked along the depth dimension, forming the output volume of the convolutional layer.

#figure(
  cetz.canvas({
    import cetz.draw: *

    // Input volume
    draw-box((0, 0), 0.4, 3.2, 1.8, rgb("#e8d5d5"))
    content((0.2, -0.3), [3])
    content((1.4, 0.3), [32])
    content((1.7, 2.5), [32])

    // Patch
    draw-box((0.1, 1.3), 0.3, 0.7, 0.5, rgb("#cfa8a8"))

    // Grande volume di output (Feature Map Volume)
    let vx = 2.4
    let vy = 0.2
    draw-box((vx, vy), 2.5, 2.6, 1.2, rgb("#dce4f0").transparentize(20%), stroke-color: black)

    // Depth column interna
    let bx = vx + 0.4
    let by = vy + 1.2
    draw-box((bx, by), 2.2, 0.5, 0.3, rgb("#eef2f8"), stroke-color: gray)

    // Raggi dalla patch alla depth column
    line((0.4, 1.3), (bx, by + 0.25), stroke: 0.7pt)
    line((0.4, 2.0), (bx, by + 0.25), stroke: 0.7pt)
    line((0.7, 1.55), (bx, by + 0.25), stroke: 0.7pt)
    line((0.7, 2.25), (bx, by + 0.25), stroke: 0.7pt)

    for i in range(5) {
      circle((bx + 0.25 + i * 0.42, by + 0.25), radius: 0.15, fill: rgb("#c9daf8"), stroke: black)
    }
  }),
  caption: [A single depth column $[1 times 1 times text("depth")]$ within the output feature-map volume.]
)

#example[Consider an input volume of size $32 times 32 times 3$ and five filters of size $5 times 5 times 3$. 

With stride 1 and no padding, each filter produces a feature map of size $28 times 28$. Stacking the five feature maps produces an output volume of size:

$28 times 28 times 5$

The output depth therefore corresponds to the number of filters applied to the input.
]
==== Weight Sharing

A second fundamental property of CNNs is *weight sharing*: the same filter parameters are reused across all spatial positions of the input.

Rather than learning a different set of weights for every location, a filter slides across the image and applies the same weights to each local region. Consequently, the same visual feature can be detected regardless of its position in the image.

#example[Filter trained to detect a vertical edge can recognize that edge in different regions of the image without requiring separate parameters for each position.]

#block(
  fill: palettes.light.eg.transparentize(84%),
  stroke: (left: 2.5pt + palettes.light.eg),
  inset: 10pt
)[
#figure(
  cetz.canvas({
    import cetz.draw: *

    // Piano immagine
    line((0, 0), (2.2, 1.4), (2.2, 3.6), (0, 2.2), close: true, fill: luma(220), stroke: black)

    // Serie superiore di patch scorrevoli (sliding window)
    for i in range(3) {
      let px = 0.9 + i * 0.35
      let py = 2.3 + i * 0.22
      rect((px, py), (px + 0.35, py + 0.35), stroke: 1pt + black)
      
      let nx = 3.6 + i * 0.35
      let ny = 2.0 + i * 0.22
      line((px + 0.35, py + 0.35), (nx - 0.15, ny), stroke: 0.7pt)
      line((px + 0.35, py), (nx - 0.15, ny), stroke: 0.7pt)
      circle((nx, ny), radius: 0.16, fill: white, stroke: 1.2pt + black)
    }

    // Puntini di continuità
    content((0.6, 2.2), typst-rotate(32deg)[$dots$])

    // Serie inferiore di patch scorrevoli (stessi pesi condivisi)
    for i in range(3) {
      let px = 0.2 + i * 0.35
      let py = 0.4 + i * 0.22
      rect((px, py), (px + 0.35, py + 0.35), stroke: 1pt + black)
      
      let nx = 2.9 + i * 0.35
      let ny = 0.1 + i * 0.22
      line((px + 0.35, py + 0.35), (nx - 0.15, ny), stroke: 0.7pt)
      line((px + 0.35, py), (nx - 0.15, ny), stroke: 0.7pt)
      circle((nx, ny), radius: 0.16, fill: white, stroke: 1.2pt + black)
    }
  }),
  caption: [Weight sharing: the same filter is applied at every spatial position in the image.]
)

For a filter of size $5 times 5 times 3$, the number of weights is always 75, regardless of the input image's spatial dimensions. An optional bias adds one further parameter. These parameters are reused at every spatial position where the filter is applied.
]

Weight sharing provides two main advantages:

- *Parameter reduction:* the network requires significantly fewer trainable parameters than an architecture that learns independent weights for every spatial position.
- *Translation equivariance:* if a feature shifts in the input image, its activation in the corresponding feature map shifts accordingly, assuming the same convolutional operation and ignoring boundary effects.

It is important to distinguish *translation equivariance* from *translation invariance*. Convolutional layers are equivariant: they preserve the correspondence between spatial changes in the input and changes in the feature maps. They do not, by themselves, guarantee that the output remains unchanged when an object moves. Invariance can instead be encouraged through additional mechanisms such as pooling and data augmentation.

Together, local connectivity and weight sharing allow CNNs to efficiently extract spatial features while preserving the spatial organization of visual information.

== Overall CNN architecture