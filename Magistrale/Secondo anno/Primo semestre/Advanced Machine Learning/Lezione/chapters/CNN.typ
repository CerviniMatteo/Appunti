#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.4.2"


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


== Image Filtering and Convolution

Image filtering is a fundamental operation in image processing. It modifies an image by combining information from neighboring pixels. Depending on the filter, this operation can reduce noise, smooth variations, preserve edges or extract relevant visual structures.

Convolution applies a small matrix, called a *kernel* or *filter*, to local image regions. The kernel slides across the image, multiplying each coefficient by the corresponding pixel value and summing the products to obtain the output pixel.

$
I_"out"(x,y) =
sum_(i=-a)^a sum_(j=-b)^b
K(i,j) I(x-i,y-j)
$

=== How Convolution Works

The following example illustrates a 3 × 3 kernel applied to an image region.

#let pixel(v) = box(
  width: 18pt,
  height: 18pt,
  fill: rgb(v,v,v),
  stroke: 0.5pt + white
)

#let matrix(values) = table(
  columns: 3,
  align: center,
  inset: 7pt,
  stroke: 0.5pt + gray,
  ..values.map(v => [#v])
)

#let image-pixels = (
  35, 50, 80, 110, 150,
  45, 70, 120, 160, 190,
  60, 90, 140, 180, 210,
  75, 110, 160, 200, 230,
  90, 130, 180, 220, 245
)

#figure(
  grid(
    columns: 5,
    gutter: 2pt,
    ..image-pixels.map(v => pixel(v))
  ),
  caption: [A grayscale image represented as a grid of pixels.]
)


The kernel is applied to a local 3 × 3 neighborhood centered on the pixel (x,y) reached at the current iteration. At each position, the corresponding image values are multiplied by the kernel coefficients and summed to compute the output value for that pixel:

#align(center)[
  #grid(
    columns: (1fr, auto, 1fr),
    gutter: 18pt,
    align: center,
    [
      *Image region*
      #matrix((50, 80, 110, 70, 120, 160, 90, 140, 180))
    ],
    $\ \ \ \ \ \ times$,
    [
      *Kernel*
      #matrix((1, 0, -1, 1, 0, -1, 1, 0, -1))
    ]
  )
]

Each pair of corresponding values is multiplied. The products are then summed to produce one output value:

$
  (50 dot 1) + (80 dot 0) + (110 dot -1) + \
  (70 dot 1) + (120 dot 0) + (160 dot -1) + \
  (90 dot 1) + (140 dot 0) + (180 dot -1) \ 
  = \ -240
$

The output pixel value is then assigned to the corresponding position in the output image.

The kernel moves to the next position and the process is repeated until the entire image has been processed.

=== Smoothing Filters

Smoothing filters reduce rapid variations in intensity, which are often caused by noise. They are commonly used as a preprocessing step before feature extraction, segmentation and edge detection.

==== Mean Filter

The mean filter replaces each pixel with the arithmetic average of the values in its local neighborhood.

$
K_"mean" = 1/9 mat(delim: "[",
  1, 1, 1;
  1, 1, 1;
  1, 1, 1
)
$

All pixels contribute equally to the result. This reduces random noise but also blurs edges and fine details.

#figure(
  image("../images/4/10.png", width: 80%)
)

==== Median Filter

The median filter is a nonlinear operation that replaces the central pixel with the median of the neighboring intensity values.

For example, consider the following neighborhood:

$
mat(delim: "[",
  10, 12, 11;
  13, 255, 14;
  12, 15, 11
)
$

After sorting the values, the median is 12. Therefore, the central value 255 is replaced by 12.

This makes the median filter particularly effective against *salt-and-pepper noise*, in which white and black pixels appear randomly throughout the image, those values are sorted at the start and at the end of the median vector, and thus do not affect the median value. This allows the median filter to preserve edges better than the mean filter.

#figure(
  image("../images/4/11.png", width: 60%)
)

==== Gaussian Filter

The Gaussian filter computes a weighted average in which pixels closer to the center have greater influence.

A common 3 × 3 approximation is:

$
K_"Gaussian" = 1/16 mat(delim: "[",
  1, 2, 1;
  2, 4, 2;
  1, 2, 1
)
$

#figure(
  image("../images/4/12.png", width: 50%)
)

The Gaussian distribution produces a smooth blur and reduces high-frequency noise. It is also frequently applied before edge detection to avoid detecting noise as edges.

==== Bilateral Filter

The bilateral filter is a nonlinear smoothing technique that considers both spatial distance and intensity similarity.

Unlike the Gaussian filter, it does not simply average all nearby pixels. Pixels that are spatially close and have similar intensities receive higher weights.

$
w(i,j) =
exp(-((i^2+j^2)/(2 sigma_s^2)))
exp(-((I(i,j)-I(0,0))^2)/(2 sigma_r^2))
$

The spatial parameter controls neighborhood influence, while the range parameter controls sensitivity to intensity differences.

#figure(
  image("../images/4/13.png", width: 100%)
)


This allows the bilateral filter to reduce noise while preserving important edges, although it is computationally more expensive.

=== Edge Detection: Prewitt and Sobel

Edge detection identifies locations where image intensity changes significantly. These changes often correspond to object boundaries, contours and structural details.

The image gradient can be estimated using horizontal and vertical derivative filters:

$
G = sqrt(G_x^2 + G_y^2)
$

So, we are able to reppresent derivatives in form of matrices, and thus in form of filters.

==== Prewitt Filter

The Prewitt operator estimates intensity derivatives using two directional kernels.

$
K_x = mat(delim: "[",
  -1, 0, 1;
  -1, 0, 1;
  -1, 0, 1
)
quad
K_y = mat(delim: "[",
  1, 1, 1;
  0, 0, 0;
  -1, -1, -1
)
$

The horizontal and vertical responses highlight edges in different orientations. Combining them produces an edge magnitude image.

==== Sobel Filter

The Sobel operator also estimates image gradients, but assigns greater weight to the central row or column.

$
K_x = mat(delim: "[",
  -1, 0, 1;
  -2, 0, 2;
  -1, 0, 1
)
quad
K_y = mat(delim: "[",
  1, 2, 1;
  0, 0, 0;
  -1, -2, -1
)
$

#figure(
  image("../images/4/14.png", width: 80%)
)


This weighting introduces a small amount of smoothing and makes Sobel more robust to noise than the basic Prewitt operator in many situations.

=== Gabor Filters

Gabor filters are used to detect oriented structures and textures. They combine a sinusoidal wave with a Gaussian envelope.

$
G(x,y) =
exp(-((x'^2 + gamma^2 y'^2)/(2 sigma^2)))
cos(2 pi x'/lambda + phi)
$

Unlike Prewitt and Sobel, Gabor filters are selective for both orientation and spatial frequency. They are useful for texture analysis, pattern recognition and visual feature extraction.

=== Comparison of Filtering Operations

#table(
  columns: (1fr, 2fr, 2fr),
  align: left,
  inset: 6pt,
  stroke: none,
  table.hline(stroke: 0.5pt + palettes.light.def),
  table.header(
    [*Filter*],
    [*Main purpose*],
    [*Typical result*]
  ),
  table.hline(stroke: 0.5pt + palettes.light.def),
  [Mean], [Noise reduction], [Smoothing with edge blurring],
  [Median], [Impulse noise removal], [Cleaner image with preserved edges],
  [Gaussian], [Noise reduction], [Smooth and blurred image],
  [Bilateral], [Edge-preserving smoothing], [Noise reduction with sharp boundaries],
  [Prewitt], [Gradient estimation], [Directional edge maps],
  [Sobel], [Gradient estimation], [Stronger directional edge responses],
  [Gabor], [Texture analysis], [Orientation-selective responses],
  table.hline(stroke: 0.5pt + palettes.light.def)
)


=== Step-by-Step Convolution

Consider a 5 × 5 grayscale image and a 3 × 3 Sobel kernel. The kernel moves across the image from left to right and from top to bottom.

At each position, the corresponding image values are multiplied by the kernel coefficients and summed to produce one output pixel.

// ============================================================
// INPUT IMAGE
// ============================================================

#let pixels = (
  10, 20, 40, 80, 100,
  20, 50, 80, 90, 130,
  30, 60, 100, 140, 180,
  50, 70, 110, 170, 220,
  60, 90, 150, 200, 255,
)

#let width = 5

// ============================================================
// FILTER DEFINITIONS
// ============================================================

#let filters = (
  (
    name: "Sobel X",
    label: <sobel-x>,
    kernel: (
      -1, 0, 1,
      -2, 0, 2,
      -1, 0, 1,
    ),
  ),
  (
    name: "Sobel Y",
    label: <sobel-y>,
    kernel: (
      -1, -2, -1,
       0,  0,  0,
       1,  2,  1,
    ),
  ),
  (
    name: "Prewitt",
    label: <prewitt>,
    kernel: (
      -1, 0, 1,
      -1, 0, 1,
      -1, 0, 1,
    ),
  ),
  (
    name: "Laplacian",
    label: <laplacian>,
    kernel: (
       0,  1,  0,
       1, -4,  1,
       0,  1,  0,
    ),
  ),
)

// ============================================================
// CONVOLUTION FUNCTION
// ============================================================

#let convolution-demo(
  pixels,
  kernel,
  width: 5,
  max-value: 255,
) = {
  let height = calc.floor(pixels.len() / width)
  let kh = calc.floor(calc.sqrt(kernel.len()))
  let kw = kh

  assert(pixels.len() == width * height)
  assert(kernel.len() == kh * kw)

  let oh = height - kh + 1
  let ow = width - kw + 1

  assert(oh > 0 and ow > 0)

  // Clone original image
  let pixels-new = array(pixels)

  // Pixel access
  let pixel = (r, c) => pixels.at(r * width + c)

  // Calculate convolution
  let results = range(oh * ow).map(index => {
    let r = calc.floor(index / ow)
    let c = index - r * ow

    let sum = 0

    for i in range(kh) {
      for j in range(kw) {
        sum += pixel(r + i, c + j) * kernel.at(i * kw + j)
      }
    }

    sum
  })

  // Clip values
  let output = results.map(v =>
    calc.min(max-value, calc.max(0, v))
  )

  // Update central pixels, preserve border
  let row-offset = calc.floor(kh / 2)
  let col-offset = calc.floor(kw / 2)

  for index in range(output.len()) {
    let r = calc.floor(index / ow)
    let c = index - r * ow

    let target = (
      (r + row-offset) * width +
      (c + col-offset)
    )

    pixels-new.at(target) = output.at(index)
  }

  // ----------------------------------------------------------
  // Image renderer
  // ----------------------------------------------------------



  let image-grid = (matrix, r: none, c: none) => grid(
    columns: width,
    gutter: 1.15pt,
    align: center + horizon,
    ..range(matrix.len()).map(i => {
      let y = calc.floor(i / width)
      let x = i - y * width
      let v = matrix.at(i)

      let highlighted = if r == none {
        false
      } else {
        y >= r and y < r + kh and x >= c and x < c + kw
      }

      box(
        width: 17pt,
        height: 17pt,
        fill: rgb(v, v, v),
        stroke: 1pt + if highlighted {
          red
        } else {
          gray
        },

        text(
          weight: "bold",
          size: 8pt,
          fill: if v < 150 { white } else { black },
        )[#v]
      )
    })
  )

  // ----------------------------------------------------------
  // Kernel renderer
  // ----------------------------------------------------------

  let kernel-grid = grid(
    columns: kw,
    gutter: 1pt,
    align: center + horizon,

    ..kernel.map(v => box(
      width: 17pt,
      height: 17pt,
      fill: rgb(235, 225, 250),
      stroke: 0.5pt + purple,
      text(weight: "bold", size: 8pt)[#v]
    ))
  )

  // ----------------------------------------------------------
  // Progressive output renderer
  // ----------------------------------------------------------

  let output-grid = (n) => grid(
    columns: ow,
    gutter: 1pt,
    align: center + horizon,

    ..range(output.len()).map(i => {
      let v = output.at(i)

      box(
        width: 17pt,
        height: 17pt,

        fill: if i < n {
          rgb(190, 220, 255)
        } else {
          rgb(245, 245, 245)
        },

        stroke: 0.5pt + gray,

        if i < n {
          text(size: 7pt, weight: "bold")[#v]
        } else {
          text(size: 7pt, fill: gray)[·]
        }
      )
    })
  )

  // ----------------------------------------------------------
  // Individual convolution step
  // ----------------------------------------------------------

  let stage = (n) => {
    let r = calc.floor((n - 1) / ow)
    let c = (n - 1) - r * ow

    block(
      stroke: 0.7pt + rgb(190, 175, 220),
      radius: 4pt,
      inset: 7pt,
      breakable: false,
    )[
      #align(center)[
        #text(
          weight: "bold",
          fill: rgb(90, 55, 140),
        )[Convolution — Step #n]
      ]

      #v(5pt)

      #align(center)[
        #grid(
          columns: 3,
          gutter: 5pt,
          align: center,

          [
            #text(size: 7pt, weight: "bold")[Image]
            #v(3pt)
            #image-grid(pixels, r: r, c: c)
          ],

          [
            #text(size: 7pt, weight: "bold")[Kernel]
            #v(3pt)
            #align(horizon)[
              #kernel-grid
            ]
          ],

          [
            #text(size: 7pt, weight: "bold")[Output]
            #v(3pt)
            #align(horizon)[
              #output-grid(n)
            ]
          ],
        )
      ]

      #v(5pt)

      #text(size: 7pt, fill: gray)[
        Window position: row #(r + 1),
        column #(c + 1).

        #n of #output.len() output pixels computed.
      ]

      #v(3pt)

      #text(size: 7pt)[
        Output value: #output.at(n - 1)
      ]
    ]
  }

  // ----------------------------------------------------------
  // Final result
  // ----------------------------------------------------------

  let final-result = block(
    stroke: 0.7pt + rgb(190, 175, 220),
    radius: 4pt,
    inset: 7pt,
    breakable: false,
  )[
    #align(center)[
      #text(
        weight: "bold",
        fill: rgb(90, 55, 140),
      )[Final result]
    ]

    #v(5pt)

    #align(center)[
      #grid(
        columns: 3,
        gutter: 12pt,
        align: center + horizon,

        [
          *Input image*
          #v(4pt)
          #image-grid(pixels)
        ],

        align(center)[
          #text(size: 20pt, weight: "bold")[→]
        ],

        [
          *Output image*
          #v(4pt)
          #image-grid(pixels-new)
        ],
      )
    ]

    #v(5pt)

    #align(center)[
      #text(size: 7pt, fill: gray, style: "italic")[
        Original image → Convolution output
      ]
    ]
  ]

  // ----------------------------------------------------------
  // Return visualization
  // ----------------------------------------------------------

  (
    steps: range(1, output.len() + 1).map(stage),
    result: final-result,
    kernel: kernel-grid,
    output: output,
    image: pixels-new,
  )
}
The following example compares different spatial filters
applied to the same grayscale image.

#align(center)[
#block(
  stroke: 0.7pt + rgb(190, 175, 220),
  radius: 4pt,
  inset: 10pt,
)[
  #text(
    weight: "bold",
    fill: rgb(90, 55, 140),
    size: 12pt,
  )[Select a filter to see its convolution process]
  #grid(
    columns: 2,
    gutter: 8pt,
    align: center + horizon,
    ..filters.map(f => box(
      fill: rgb(245, 240, 250),
      radius: 3pt,
      inset: 8pt,
      align(center)[
        #link(f.label)[
          #text(
            weight: "bold",
            fill: rgb(90, 55, 140),
          )[ #f.name ]
        ]
      ]
    ))
  )
]
]

#align(center)[
  #text(
    weight: "bold",
    fill: rgb(90, 55, 140),
    size: 12pt,
  )[Original image]
  #grid(
    columns: width,
    gutter: 1.15pt,
    align: center + horizon,
    ..pixels.map(v => box(
      width: 17pt,
      height: 17pt,
      fill: rgb(v, v, v),
      stroke: 0.5pt + gray,
      text(
        weight: "bold",
        size: 8pt,
        fill: if v < 150 { white } else { black },
      )[#v]
    ))
  )
]

// ============================================================
// FILTER VARIANTS
// ============================================================
#for f in filters [

  #align(center)[
        #text(
          weight: "bold",
          fill: rgb(90, 55, 140),
          size: 
          14pt
        )[#f.name kernel]
      ]
  #f.label

  #let demo = convolution-demo(
    pixels,
    f.kernel,
    width: width,
  )


  #align(center)[
    #demo.kernel
  ]


  #grid(
    columns: 2,
    gutter: 6pt,
    ..demo.steps,
    demo.result
  )


  #v(8pt)

  #align(center)[
    #link(<filter-selection>)[
      #text(size: 8pt, fill: rgb(90, 55, 140))[
        Back to filter selection
      ]
    ]
  ]
]

#label("filter-selection")

#align(center)[
  #text(size: 8pt, style: "italic", fill: gray)[
    The highlighted 3 × 3 window moves across the input image,
    progressively constructing the output feature map.
  ]
]
#yourturn[Nell'esempio sopra è stato usato un filtro di Sobel per rilevare i bordi verticali. Prova a sostituire il kernel con un filtro di Prewitt o un filtro di Sobel per rilevare i bordi orizzontali e osserva come cambia l'output.]

#note[
  For a color image, convolution is applied independently to each color channel (R, G, and B), producing three separate output feature maps.
]
#note[
  Values lower than 0 or higher than 255 are clipped to the range [0, 255] to ensure valid pixel intensities.
]

#note[
  We only considered pixel that actually had a real 3 × 3 neighborhood. The pixels on the border of the image do not have a complete neighborhood, so they are not processed in this example. 
  
  In practice, various padding techniques can be used to handle border pixels:
  - Zero padding: Add a border of zeros around the image, allowing the kernel to be applied to edge pixels.
  - Replication padding: Extend the edge pixel values outward, replicating the border pixels.
  - Reflection padding: Mirror the pixel values at the edges, creating a reflected border.
]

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


=== Local Connectivity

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

=== Depth Dimension and Feature Maps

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
=== Weight Sharing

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

== CNN Architecture

A Convolutional Neural Network (CNN) is organized as a sequence of *feed-forward feature extraction stages*. Each stage transforms the feature maps produced by the previous one into a new representation, progressively extracting more complex visual information.

A typical CNN consists of the following fundamental building blocks:

- *Convolutional layers:* apply learnable 3D linear filters to extract local patterns and generate feature maps.
- *Activation functions:* introduce element-wise non-linearity (gating functions), allowing the network to learn complex relationships between input features.
- *Spatial pooling layers:* subsample and reduce the spatial dimensions of feature maps while retaining the most relevant information.
- *Normalization layers:* regulate activation values (such as contrast normalization) to improve the stability, invariance, and behavior of the network during training.
- *Fully connected layers:* combine the extracted features to perform the final classification (though modern architectures often replace them with global pooling).

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + black)

    let draw-slab(x, y, w: 1.2, h: 0.2, d: 0.4, label: "") = {
      // Top face
      line((x, y + h), (x + d, y + h + d), (x + w + d, y + h + d), (x + w, y + h), close: true, fill: rgb("#f0f4f8"))
      // Front face
      rect((x, y), (x + w, y + h), fill: white)
      // Right face
      line((x + w, y), (x + w + d, y + d), (x + w + d, y + h + d), (x + w, y + h), close: true, fill: rgb("#dce6f1"))
      if label != "" {
        content((x + w/2 + d/2, y + h + d + 0.3), text(size: 9pt)[#label])
      }
    }

    // 1. Linear Convolution
    group(name: "conv", {
      content((2.3, 4.3), text(weight: "bold", size: 9pt)[Linear convolution])
      draw-slab(0, 2.8, label: $x$)
      line((1.7, 3.2), (2.3, 3.2), mark: (end: ">"))
      rect((2.3, 2.7), (3.5, 3.7), fill: rgb("#eef5fc"), stroke: rgb("#2b579a"))
      content((2.9, 3.2), text(size: 8.5pt)[$(F, b)$])
      line((3.5, 3.2), (4.1, 3.2), mark: (end: ">"))
      content((4.9, 3.55), text(size: 8.5pt)[$y = F * x + b$])
      draw-slab(4.2, 2.8)
    })

    // 2. Spatial Pooling
    group(name: "pool", {
      content((9.1, 4.3), text(weight: "bold", size: 9pt)[Spatial pooling])
      draw-slab(7.0, 2.8, label: $x$)
      line((8.7, 3.2), (9.3, 3.2), mark: (end: ">"))
      rect((9.3, 2.7), (10.5, 3.7), fill: rgb("#eef5fc"), stroke: rgb("#2b579a"))
      // Down arrow inside box
      line((9.9, 3.45), (9.9, 2.95), stroke: (paint: rgb("#2b579a"), thickness: 2pt), mark: (end: ">"))
      line((10.5, 3.2), (11.1, 3.2), mark: (end: ">"))
      draw-slab(11.2, 2.85, w: 0.7, h: 0.15, d: 0.25, label: $y$)
    })

    // 3. Normalization
    group(name: "norm", {
      content((2.3, 1.8), text(weight: "bold", size: 9pt)[Normalization])
      draw-slab(0, 0.3, label: $x$)
      // Channel pillar on x
      rect((0.6, 0.55), (0.72, 0.8), fill: rgb("#2b579a"))
      line((1.7, 0.7), (2.3, 0.7), mark: (end: ">"))
      rect((2.3, 0.2), (3.5, 1.2), fill: rgb("#eef5fc"), stroke: rgb("#2b579a"))
      content((2.9, 0.7), text(size: 8.5pt)[LRN / BN])
      line((3.5, 0.7), (4.1, 0.7), mark: (end: ">"))
      draw-slab(4.2, 0.3, label: $y$)
      // Channel pillar on y
      rect((4.8, 0.55), (4.92, 0.8), fill: rgb("#2b579a"))
      
      // Bar charts below
      line((0.66, 0.5), (1.3, -0.2), stroke: (paint: red, thickness: 0.6pt), mark: (end: ">"))
      for (i, w) in (0.3, 0.7, 0.4, 0.55, 0.25).enumerate() {
        rect((1.3, -0.15 - i*0.14), (1.3 + w, -0.23 - i*0.14), fill: rgb("#2b579a"), stroke: none)
      }
      for (i, w) in (0.25, 0.5, 0.32, 0.42, 0.2).enumerate() {
        rect((3.3, -0.15 - i*0.14), (3.3 + w, -0.23 - i*0.14), fill: rgb("#2b579a"), stroke: none)
      }
      line((3.9, -0.4), (4.8, 0.5), stroke: (paint: red, thickness: 0.6pt), mark: (end: ">"))
    })

    // 4. Activation Functions
    group(name: "act", {
      content((9.5, 1.8), text(weight: "bold", size: 9pt)[Activation functions])
      content((7.8, 0.7), text(size: 9pt)[$x$])
      line((8.1, 0.7), (8.9, 0.7), mark: (end: ">"))
      rect((8.9, 0.2), (10.1, 1.2), fill: rgb("#eef5fc"), stroke: rgb("#2b579a"))
      // ReLU plot inside box
      line((9.1, 0.55), (9.9, 0.55), stroke: (paint: rgb("#2b579a"), thickness: 0.6pt), mark: (end: ">"))
      line((9.5, 0.35), (9.5, 1.05), stroke: (paint: rgb("#2b579a"), thickness: 0.6pt), mark: (end: ">"))
      line((9.15, 0.55), (9.5, 0.55), (9.85, 0.95), stroke: (paint: black, thickness: 1.3pt))
      line((10.1, 0.7), (10.9, 0.7), mark: (end: ">"))
      content((11.1, 0.7), text(size: 9pt)[$y$])
    })
  }),
  caption: [Core computational operations in a Convolutional Neural Network.]
)

The resulting architecture follows a hierarchical organization: early layers detect simple visual patterns, intermediate layers combine them into more complex structures, and deeper layers learn high-level representations useful for recognizing objects and semantic categories.

=== Feed-Forward Feature Extraction

CNNs follow a *feed-forward processing scheme*: information flows from the input image towards the output, passing through successive layers without recurrent connections.

At each stage, the input representation is transformed into a new set of feature maps. These representations become increasingly abstract as the network gets deeper.

For example, in an image classification task:

- *Early convolutional layers* learn low-level features such as edges, orientations, color transitions, and simple textures.
- *Intermediate layers* combine these elementary patterns into more complex structures, such as corners, contours, and object parts.
- *Deeper layers* detect high-level semantic patterns, such as faces, wheels, animals, or other object-specific structures.

#figure(
  image("../images/4/15.png", width: 100%),
  caption: [Hierarchical feature extraction in a CNN. Early layers detect low-level features, while deeper layers capture high-level semantic patterns.]
)

This process is known as *hierarchical feature extraction*. The network does not need predefined feature detectors: it learns the filters and their combinations directly from training data.

==== Linear Convolution: Mathematical Formulation

A linear convolutional layer processes a 3D input volume using a bank of learnable 3D filters. Its key properties are:

- *Linearity:* computes a weighted sum of local input activations plus a bias term.
- *Locality:* each output neuron only connects to a small spatial neighborhood (receptive field) across all input channels.
- *Translation equivariance / invariance:* the same filter weights are shared across all spatial positions.
- *Filter bank:* multiple filters are applied in parallel to form a richer multi-channel representation of the data.

Given an input tensor $x in RR^(H times W times K)$ and a filter bank $F in RR^(H' times W' times K times Q)$ with bias vector $b in RR^Q$, the output feature map $y in RR^((H - H' + 1) times (W - W' + 1) times Q)$ (assuming stride 1 and no padding) is computed as

$
y_(i,j,q) = b_q + sum_(u=0)^(H'-1) sum_(v=0)^(W'-1) sum_(k=1)^(K) x_(u+i, v+j, k) F_(u,v,k,q)
$

where $q in {1, dots, Q}$ indexes the output feature channel.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + black)

    let img-data = (
      (1, 1, 1, 0, 0),
      (0, 1, 1, 1, 0),
      (0, 0, 1, 1, 1),
      (0, 0, 1, 1, 0),
      (0, 1, 1, 0, 0)
    )
    let ker-data = (
      (1, 0, 1),
      (0, 1, 0),
      (1, 0, 1)
    )

    let cell = 0.65
    // Draw 5x5 Image
    for r in range(5) {
      for c in range(5) {
        let is-win = (r < 3 and c < 3)
        let fill-col = if is-win { rgb("#ffcc00").lighten(30%) } else { rgb("#92d050").lighten(20%) }
        rect((c * cell, (4 - r) * cell), ((c + 1) * cell, (5 - r) * cell), fill: fill-col)
        content(((c + 0.5) * cell, (4.5 - r) * cell), text(size: 9pt)[#img-data.at(r).at(c)])
        if is-win {
          content(((c + 0.78) * cell, (4.22 - r) * cell), text(size: 6pt, fill: red.darken(20%))[#($times$)#ker-data.at(r).at(c)])
        }
      }
    }
    content((2.5 * cell, -0.4), text(weight: "bold", size: 9pt)[Input Image ($5 times 5$)])

    // Arrow
    line((5.3 * cell, 2.5 * cell), (6.7 * cell, 2.5 * cell), mark: (end: ">"))
    content((6.0 * cell, 2.9 * cell), text(size: 8pt)[$3 times 3$ filter])

    // Draw 3x3 Output
    let ox = 7.0 * cell
    let oy = 1.0 * cell
    for r in range(3) {
      for c in range(3) {
        let fill-col = if (r == 0 and c == 0) { rgb("#f4cccc") } else { white }
        rect((ox + c * cell, oy + (2 - r) * cell), (ox + (c + 1) * cell, oy + (3 - r) * cell), fill: fill-col)
        if (r == 0 and c == 0) {
          content((ox + 0.5 * cell, oy + 2.5 * cell), text(weight: "bold", size: 9.5pt)[4])
        }
      }
    }
    content((ox + 1.5 * cell, -0.4), text(weight: "bold", size: 9pt)[Convolved Feature ($3 times 3$)])
  }),
  caption: [Discrete 2D convolution example: a $3 times 3$ kernel slides over a $5 times 5$ input image, computing the dot product $1(1)+1(0)+1(1)+0(0)+1(1)+1(0)+0(1)+0(0)+1(1) = 4$.]
)

==== Convolution and Gating as a Neural Network

From a neural network perspective, a convolutional layer followed by an activation function mirrors the structure of a standard artificial neuron:

- *Weighted sum ($Sigma$):* Instead of connecting to the entire input layer, each unit connects to a local 3D lattice patch across all input channels. Applying a bank of $Q$ distinct filters ($F^1, F^2, dots, F^Q$) produces $Q$ separate 2D output feature maps.
- *Non-linear gating ($S$):* Immediately after the linear summation, a non-linear operator (such as ReLU, sigmoid, or tanh) acts as a gating function on each activation before passing the volume to the next stage.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + black)

    let draw-vol(x, y, w: 0.35, h: 2.6, d: 0.6, c1: white, c2: white) = {
      // Back slice
      line((x + w, y + h), (x + w + d, y + h + d), (x + 2*w + d, y + h + d), (x + 2*w, y + h), close: true, fill: c2)
      rect((x + w, y), (x + 2*w, y + h), fill: c2)
      line((x + 2*w, y), (x + 2*w + d, y + d), (x + 2*w + d, y + h + d), (x + 2*w, y + h), close: true, fill: c2)
      // Front slice
      line((x, y + h), (x + d, y + h + d), (x + w + d, y + h + d), (x + w, y + h), close: true, fill: c1)
      rect((x, y), (x + w, y + h), fill: c1)
    }

    // Input Volume
    draw-vol(0, 0)
    content((0.5, -0.4), text(size: 8.5pt)[Input $x$])

    // Filter 1 (Blue)
    for dy in (1.7, 2.0, 2.3) {
      for dx in (0.15, 0.35) {
        circle((dx, dy), radius: 0.05, stroke: rgb("#2b579a"), fill: white)
        line((dx + 0.05, dy), (1.8, 2.0), stroke: (paint: rgb("#2b579a"), thickness: 0.5pt))
      }
    }
    rect((1.8, 1.65), (2.5, 2.35), radius: 0.1, fill: white, stroke: rgb("#2b579a"))
    content((2.15, 2.0), text(fill: rgb("#2b579a"), weight: "bold")[$Sigma$])
    line((2.5, 2.0), (3.4, 2.0), stroke: rgb("#2b579a"), mark: (end: ">"))

    // Filter 2 (Red)
    for dy in (0.4, 0.7, 1.0) {
      for dx in (0.15, 0.35) {
        circle((dx, dy), radius: 0.05, stroke: rgb("#c00000"), fill: white)
        line((dx + 0.05, dy), (1.8, 0.7), stroke: (paint: rgb("#c00000"), thickness: 0.5pt))
      }
    }
    rect((1.8, 0.35), (2.5, 1.05), radius: 0.1, fill: white, stroke: rgb("#c00000"))
    content((2.15, 0.7), text(fill: rgb("#c00000"), weight: "bold")[$Sigma$])
    line((2.5, 0.7), (3.25, 0.7), stroke: rgb("#c00000"), mark: (end: ">"))

    // Intermediate Feature Maps
    draw-vol(3.1, 0, c1: rgb("#fde9e9"), c2: rgb("#eef5fc"))
    circle((3.6, 2.0), radius: 0.06, stroke: rgb("#2b579a"), fill: white)
    circle((3.3, 0.7), radius: 0.06, stroke: rgb("#c00000"), fill: white)
    content((2.15, 3.3), text(weight: "bold", size: 8.5pt)[Convolution ($F^1, F^2$)])

    // Gating S
    line((3.66, 2.0), (4.8, 2.0), stroke: rgb("#2b579a"), mark: (end: ">"))
    rect((4.8, 1.65), (5.5, 2.35), radius: 0.1, fill: white, stroke: rgb("#2b579a"))
    content((5.15, 2.0), text(fill: rgb("#2b579a"), weight: "bold")[$S$])
    line((5.5, 2.0), (6.5, 2.0), stroke: rgb("#2b579a"), mark: (end: ">"))

    line((3.36, 0.7), (4.8, 0.7), stroke: rgb("#c00000"), mark: (end: ">"))
    rect((4.8, 0.35), (5.5, 1.05), radius: 0.1, fill: white, stroke: rgb("#c00000"))
    content((5.15, 0.7), text(fill: rgb("#c00000"), weight: "bold")[$S$])
    line((5.5, 0.7), (6.3, 0.7), stroke: rgb("#c00000"), mark: (end: ">"))
    content((5.15, 3.3), text(weight: "bold", size: 8.5pt)[Non-linear Gating])

    // Output Volume
    draw-vol(6.1, 0)
    circle((6.6, 2.0), radius: 0.06, stroke: rgb("#e69f00"), fill: white)
    circle((6.35, 0.7), radius: 0.06, stroke: rgb("#e69f00"), fill: white)
    content((6.6, -0.4), text(size: 8.5pt)[Output $y$])
  }),
  caption: [Neural network view of a filter bank followed by non-linear gating operators ($S$). Each filter produces one output feature channel.]
)

==== Supervised Learning of Convolutional Filters

Unlike traditional image-processing filters, whose coefficients are manually specified, CNN filters are *trainable parameters*.

Their values are learned through supervised training, using a collection of input images and their corresponding ground-truth labels.

The learning process can be described as follows:

1. *Forward propagation:* an input image passes through the network. Convolutional filters generate feature maps, which are progressively transformed until the network produces a prediction.
2. *Loss computation:* the predicted output is compared with the ground-truth label using a loss function, such as categorical cross-entropy.
3. *Backpropagation:* the classification error is propagated backwards through the network using the chain rule. Gradients are computed with respect to the parameters of every trainable layer, including the convolutional filters.
4. *Parameter update:* an optimization algorithm, such as Stochastic Gradient Descent (SGD) or Adam, updates the filter weights and biases to reduce the loss.

Consequently, convolutional filters are not explicitly programmed to detect specific patterns. Instead, their coefficients are progressively adjusted so that the resulting feature maps become useful for the final classification task.

The same filter is shared across all spatial positions, but its parameters are optimized jointly with the rest of the network. Thus, every occurrence of a filter contributes to the gradient used to update its shared weights.

==== Specialized Layers in CNNs

Compared with traditional fully connected neural networks, CNNs introduce specialized layers that exploit the spatial structure of feature maps.

In particular, two important mechanisms are:

- *Spatial pooling*, which reduces the spatial resolution of feature maps.
- *Local Response Normalization (LRN)*, which normalizes neuronal activations across neighboring feature channels.

These operations address different aspects of feature extraction and help make CNN architectures computationally more efficient and robust.

=== Spatial Pooling

Spatial pooling reduces the spatial dimensions (height and width) of feature maps by summarizing information within local neighborhoods, and is applied independently *channel-by-channel*.

Unlike convolutional layers, pooling layers generally have no trainable weights. 

Instead, they apply a fixed aggregation operation over a local window.

The two most common pooling operations are:

- *Max pooling:* selects the maximum activation within each local neighborhood.
- *Average pooling:* computes the average activation within each local neighborhood.

For a feature map $X$ at channel $k$, max pooling over a local window $cal(R)(i,j)$ is defined as:

$
Y(i,j,k)_"max" = max_( (u,v) in cal(R)(i,j) ) X(u,v,k)
$

Similarly, average pooling computes:

$
Y(i,j,k)_"avg" =
1/abs(cal(R))
 sum_( (u,v) in cal(R)(i,j) ) X(u,v,k)
$

Max pooling preserves the strongest activation in each region, making it particularly useful when the presence of a feature is more important than its exact position. Average pooling instead preserves the average response, producing a smoother representation of the local activation distribution.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + black)

    let grid-vals = (
      (12, 20, 30, 0),
      (8, 12, 2, 0),
      (34, 70, 37, 4),
      (112, 100, 25, 12)
    )
    let quad-colors = (
      rgb("#f4cccc"), rgb("#fff2cc"),
      rgb("#cfe2f3"), rgb("#d9ead3")
    )

    let s = 0.65
    // Draw 4x4 input
    for r in range(4) {
      for c in range(4) {
        let q-idx = int(r / 2) * 2 + int(c / 2)
        rect((c * s, (3 - r) * s), ((c + 1) * s, (4 - r) * s), fill: quad-colors.at(q-idx))
        content(((c + 0.5) * s, (3.5 - r) * s), text(size: 8.5pt)[#grid-vals.at(r).at(c)])
      }
    }
    // Thick quadrant dividers
    line((2 * s, 0), (2 * s, 4 * s), stroke: 1.5pt)
    line((0, 2 * s), (4 * s, 2 * s), stroke: 1.5pt)
    content((2 * s, -0.4), text(size: 8.5pt)[Input feature map ($4 times 4$)])

    // Arrows
    line((4.2 * s, 2.5 * s), (6.0 * s, 3.2 * s), mark: (end: ">"))
    line((4.2 * s, 1.5 * s), (6.0 * s, 0.8 * s), mark: (end: ">"))

    // Max Pooling 2x2
    let mx = 6.2 * s
    let my = 2.5 * s
    let max-vals = ((20, 30), (112, 37))
    content((mx + s, my + 2.3 * s), text(weight: "bold", size: 8.5pt)[Max pooling])
    for r in range(2) {
      for c in range(2) {
        let q-idx = r * 2 + c
        rect((mx + c * s, my + (1 - r) * s), (mx + (c + 1) * s, my + (2 - r) * s), fill: quad-colors.at(q-idx))
        content((mx + (c + 0.5) * s, my + (1.5 - r) * s), text(size: 8.5pt)[#max-vals.at(r).at(c)])
      }
    }

    // Avg Pooling 2x2
    let ay = -0.3 * s
    let avg-vals = ((13, 8), (79, 20))
    content((mx + s, ay + 2.3 * s), text(weight: "bold", size: 8.5pt)[Average pooling])
    for r in range(2) {
      for c in range(2) {
        let q-idx = r * 2 + c
        rect((mx + c * s, ay + (1 - r) * s), (mx + (c + 1) * s, ay + (2 - r) * s), fill: quad-colors.at(q-idx))
        content((mx + (c + 0.5) * s, ay + (1.5 - r) * s), text(size: 8.5pt)[#avg-vals.at(r).at(c)])
      }
    }
  }),
  caption: [Comparison of $2 times 2$ Max Pooling and Average Pooling with stride 2 on a single feature channel.]
)

*Pooling parameters*

A pooling operation is characterized by:

- *Window size:* the dimensions of the local region used for aggregation.
- *Stride:* the number of pixels by which the pooling window moves at each step.
- *Padding:* optional additional values around the feature map boundaries.

For example, a $2 times 2$ max pooling operation with stride 2 divides the feature map into non-overlapping regions and retains one value from each region. An input feature map of size $32 times 32$ therefore produces an output of size $16 times 16$.

*Effects of spatial pooling*

Spatial pooling provides several advantages:

- *Dimensionality reduction (subsampling):* decreases the spatial resolution of feature maps, reducing the computational cost and memory requirements of subsequent layers.
- *Increased robustness to small translations:* nearby spatial variations produce the same pooled activation, encoding *local translation invariance* and making the representation less sensitive to the exact spatial location of a feature.
- *Larger effective receptive fields:* subsequent layers operate on progressively coarser representations, allowing them to capture information from larger regions of the original image.
- *Reduced sensitivity to local variations:* small changes in the position or appearance of features are suppressed by the aggregation operation.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + palettes.light.def)

    // Top: Stride 1 Max Pooling (Translation Invariance)
    content((0, 3.2), text(weight: "bold", size: 8.5pt, fill: black)[1. Aggregation (stride 1): local translation invariance], anchor: "west")
    let bot-vals = ("0.1", "1.0", "0.2", "0.1")
    let top-vals = ("1.0", "1.0", "1.0", "0.2")
    
    for i in range(4) {
      let x = 1.0 + i * 1.3
      circle((x, 1.6), radius: 0.3, fill: white)
      content((x, 1.6), text(size: 8pt, fill: black)[#bot-vals.at(i)])
      circle((x, 2.6), radius: 0.3, fill: white)
      content((x, 2.6), text(size: 8pt, fill: black)[#top-vals.at(i)])
      line((x, 1.9), (x, 2.3))
      if i > 0 {
        line((x - 1.3, 1.9), (x, 2.3))
        line((x, 1.9), (x - 1.3, 2.3))
      }
    }
    content((6.0, 2.6), text(size: 8pt, fill: black)[Layer $n+1$], anchor: "west")
    content((6.0, 1.6), text(size: 8pt, fill: black)[Layer $n$], anchor: "west")

    // Bottom: Stride 2 Subsampling
    content((0, 0.8), text(weight: "bold", size: 8.5pt, fill: black)[2. Subsampling (stride 2): reduces spatial scale & computation], anchor: "west")
    let sub-bot = ("0.1", "1.0", "0.2", "0.1", "0.0", "0.1")
    let sub-top = ((1, "1.0"), (3, "0.2"), (5, "0.1"))

    for i in range(6) {
      let x = 0.5 + i * 1.1
      circle((x, -0.8), radius: 0.3, fill: white)
      content((x, -0.8), text(size: 8pt, fill: black)[#sub-bot.at(i)])
    }
    for (idx, val) in sub-top {
      let tx = 0.5 + idx * 1.1
      circle((tx, 0.2), radius: 0.3, fill: white)
      content((tx, 0.2), text(size: 8pt, fill: black)[#val])
      line((tx, -0.5), (tx, -0.1))
      line((tx - 1.1, -0.5), (tx, -0.1))
      if idx < 5 {
        line((tx + 1.1, -0.5), (tx, -0.1))
      }
    }
    content((6.8, 0.2), text(size: 8pt, fill: black)[Layer $n+1$], anchor: "west")
    content((6.8, -0.8), text(size: 8pt, fill: black)[Layer $n$], anchor: "west")
  }),
  caption: [Mechanism of Max Pooling: overlapping windows demonstrate local translation invariance (top), while strided pooling subsamples the spatial resolution (bottom).]
)

However, pooling also introduces information loss. In particular, max pooling discards all activations except the strongest one within each window. Excessive downsampling can therefore remove important spatial details, and pooling only provides *local* translation invariance rather than complete invariance to arbitrary geometric transformations.

=== Local Response Normalization (LRN)

Local Response Normalization (LRN) is a *contrast normalization* operation introduced in early CNN architectures, notably AlexNet.

Its purpose is to normalize the activation of a neuron by considering the responses of neighboring feature channels at the same spatial location. The underlying idea is inspired by *lateral inhibition* in biological neural systems: strongly activated neurons suppress the responses of neighboring neurons, encouraging competition between feature detectors.

Unlike spatial pooling, which aggregates information across spatial positions, LRN operates across the *depth dimension* of the feature-map volume.

*Mathematical formulation*

Let $a^i_(x,y)$ denote the activation of the neuron at spatial position $(x,y)$ in feature channel $i$. The normalized activation is computed as:

$
b^i_(x,y) =
(a^i_(x,y)) /
( k + alpha sum_(j=max(0,i-n/2))^(min(N-1,i+n/2)) (a^j_(x,y))^2 )^beta
$

where:

- $a^i_(x,y)$ is the original activation.
- $b^i_(x,y)$ is the normalized activation.
- $N$ is the total number of feature channels.
- $n$ determines the number of neighboring channels considered.
- $k$ is a constant added for numerical stability.
- $alpha$ controls the strength of the normalization.
- $beta$ controls the influence of the normalization factor.

#figure(
  cetz.canvas({
    import cetz.draw: *
    set-style(stroke: 0.8pt + black)

    let draw-bars(x, y, heights) = {
      for (i, h) in heights.enumerate() {
        rect((x + i * 0.22, y), (x + i * 0.2 + 0.16, y + h), fill: palettes.light.def, stroke: none)
      }
      line((x - 0.05, y), (x + heights.len() * 0.22, y), stroke: 0.6pt)
    }

    // Input #1 (High contrast)
    rect((-0.5, 1.2), (2, 2.5), fill: rgb("#d9d9d9"))
    content((0.75, 1.85), text(weight: "bold", size: 10pt)[High Contrast])
    content((0.75, 0.1), text(weight: "bold", size: 8.5pt)[Input \#1])
    draw-bars(0.1, 0.4, (0.2, 0.55, 0.3, 0.7, 0.35, 0.15))

    // Arrow to LRN 1
    line((2.1, 1.85), (2.7, 1.85), mark: (end: ">"))
    rect((2.9, 1.4), (5, 2.3), fill: palettes.light.def)
    content((3.9, 1.85), text(fill: white, weight: "bold", size: 10pt)[LRN Layer])
    line((5.1, 1.85), (5.7, 1.85), mark: (end: ">"))

    // LRN Output
    rect((5.8, 1.2), (8, 2.5), fill: palettes.light.def)
    content((6.9, 1.85), text(fill:white, weight:"bold",size: 10pt)[Normalized])
    content((6.9, 0.1), text(fill:black, weight: "bold", size: 10pt)[LRN Output])
    draw-bars(6.3, 0.4, (0.18, 0.48, 0.28, 0.6, 0.32, 0.16))

    // Arrow from LRN 2
    line((8.1, 1.85), (8.7, 1.85), mark: (start: ">"))
    rect((8.9, 1.4), (10.9, 2.3), fill: palettes.light.def)
    content((9.9, 1.85), text(fill: white, weight: "bold", size: 10pt)[LRN Layer])
    line((11.1, 1.85), (11.7, 1.85), mark: (start: ">"))

    // Input #2 (Low contrast)
    rect((12, 1.2), (14.5, 2.5), fill: rgb("#f2f2f2"))
    content((13.2, 1.85), text(weight: "bold", size: 10pt)[Low Contrast])
    content((13.3, 0.1), text(weight: "bold", size: 8.5pt)[Input \#2])
    draw-bars(12.6, 0.4, (0.3, 0.5, 0.4, 0.25, 0.42, 0.15))

    content((5.05, -0.4), text(fill: rgb("#c00000"), weight: "bold", size: 9pt)[Invariant response under illumination / contrast shifts])
  }),
  caption: [Effect of Local Response Normalization (LRN) as contrast normalization across channels.]
)

*Interpretation and effects*

LRN provides a form of local competition between feature channels:

- *Improves invariance:* normalizes channel responses so inputs with varying global illumination or contrast yield consistent activation profiles.
- *Improves sparsity:* strongly activated channels suppress weaker neighboring channels, making representations more selective and less dominated by disproportionately large values.
- *Improves optimization:* regulates activation scales across feature maps during gradient-based training.

LRN should not be confused with Batch Normalization (BN). Batch normalization normalizes activations using statistics computed over a mini-batch and introduces learnable scaling and shifting parameters. LRN instead uses neighboring channel activations at the same spatial location without trainable parameters. Although LRN was used in early CNN architectures, it is rarely employed in modern networks because Batch Normalization and Layer Normalization provide stronger optimization benefits.

=== Overall Benefits of Specialized CNN Layers

Spatial pooling and normalization contribute to CNN architectures in different ways:

- *Reduce computational burden:* pooling decreases the spatial dimensions of intermediate feature maps, reducing the number of operations and the memory required by subsequent layers.
- *Increase robustness and invariance:* pooling makes feature representations less sensitive to small spatial displacements, while normalization regulates the relative strength of activations.
- *Facilitate optimization:* normalization improves the distribution, sparsity, and scale of activations, while dimensionality reduction through pooling and residual skip connections make deeper processing tractable.

These operations complement convolutional feature extraction.Convolutional layers learn which patterns are relevant, activation functions introduce non-linearity, pooling controls spatial resolution, and normalization regulates activations. Together, they form the basis of the hierarchical feature extraction process used by CNNs.


=== Generic CNN architecture

A Convolutional Neural Network (CNN) typically consists of two main stages: *feature extraction* and *classification*. The first stage learns hierarchical visual representations from the input image, while the second uses these representations to predict the corresponding class.

A generic CNN architecture can be represented as a sequence of convolutional and pooling operations, followed by fully connected layers:

#let CNN(x, y) = figure(
  caption: [Generic CNN architecture for image classification, inspired by LeNet-5. The network contains two convolutional blocks with max pooling, followed by a fully connected hidden layer and a Softmax output layer.],
)[
  #align(center)[
    #scale(x: 76%, y: 76%, reflow: true)[
      #cetz.canvas(length: 1cm, {
        import cetz.draw: *

        // --- COLOR PALETTE ---
        let c-conv-fill = rgb("#E0F2F1")
        let c-conv-stroke = rgb("#00796B")
        let c-pool-fill = rgb("#E3F2FD")
        let c-pool-stroke = rgb("#1976D2")
        let c-flat-fill = rgb("#FFF3E0")
        let c-flat-stroke = rgb("#F57C00")
        let c-fc-fill = rgb("#ECEFF1")
        let c-fc-stroke = rgb("#455A64")
        let c-out-fill = rgb("#FFEBEE")
        let c-out-stroke = rgb("#D32F2F")
        let c-kern = rgb("#FFC107")

        // Draw a stack of feature maps
        let draw-stack(x, y, w, h, count, dx, dy, fill-col, stroke-col) = {
          for i in range(count) {
            let idx = count - 1 - i
            rect(
              (x + idx * dx, y + idx * dy),
              (x + idx * dx + w, y + idx * dy + h),
              fill: fill-col,
              stroke: 0.8pt + stroke-col,
              radius: 1pt
            )
          }
        }

        // --- 1. INPUT ---
        rect(
          (-0.9, -0.9), (0.9, 0.9),
          fill: rgb("#F5F5F5"),
          stroke: 1pt + rgb("#000000")
        )

        content(
          (0, 0),
          text(size: 26pt, weight: "bold", fill: rgb("#212121"))[
            #image("../images/4/18.png", width: 1.78cm, height: 1.77cm)
          ]
        )
        grid(
          (-0.9, -0.9), (0.9, 0.9),
          step: 0.3,
          stroke: 0.5pt + rgb("#000000")
        )

        // Kernel visualization
        rect(
          (-0.25, 0.05), (0.25, 0.55),
          fill: c-kern.transparentize(60%),
          stroke: 1pt + rgb("#E65100")
        )
        content(
          (-0.45, -1.45),
          text(size: 7pt, weight: "bold", fill: rgb("#E65100"))[Kernel 5×5]
        )
        line(
          (-0.3, -1.28), (-0.05, 0.03),
          stroke: 0.7pt + rgb("#E65100"),
          mark: (end: ">", size: 0.12)
        )

        content((0, 2), align(center)[*INPUT*])
        content(
          (0, -2.05),
          align(center)[#text(size: 10pt, weight: "bold")[Image $28 times 28 times 1$]]
        )

        // --- 2. CONVOLUTION 1 + ReLU ---
        draw-stack(2.1, -0.75, 1.4, 1.4, 6, 0.11, 0.11, c-conv-fill, c-conv-stroke)

        rect(
          (2.65, 0.15), (2.85, 0.35),
          fill: c-kern.transparentize(40%),
          stroke: 0.8pt + rgb("#E65100")
        )
        line(
          (0.25, 0.55), (2.65, 0.35),
          stroke: (dash: "dashed", paint: rgb("#E65100"), thickness: 0.6pt)
        )
        line(
          (0.25, 0.05), (2.65, 0.15),
          stroke: (dash: "dashed", paint: rgb("#E65100"), thickness: 0.6pt)
        )

        content(
          (3.05, 1.8),
          align(center)[*Conv_1 +  ReLU \ * #text(size: 7pt)[(5×5, valid padding)]]
        )
        content(
          (3.05, -1.5),
          align(center)[#text(size: 10pt, weight: "bold")[Feature maps \ $24 times 24 times n_1$]]
        )

        // --- 3. MAX POOLING 1 ---
        draw-stack(5.0, -0.55, 1.05, 1.05, 6, 0.10, 0.10, c-pool-fill, c-pool-stroke)

        rect((3.1, -0.35), (3.35, -0.1), stroke: 0.7pt + c-pool-stroke)
        line(
          (3.35, -0.1), (5.3, -0.05),
          stroke: (dash: "dashed", paint: c-pool-stroke, thickness: 0.6pt)
        )
        line(
          (3.35, -0.35), (5.3, -0.2),
          stroke: (dash: "dashed", paint: c-pool-stroke, thickness: 0.6pt)
        )

        content(
          (5.75, 1.5),
          align(center)[*Max Pooling* \ #text(size: 7pt)[(2×2, stride 2)]]
        )
        content(
          (5.75, -1.5),
          align(center)[#text(size: 9pt, weight: "bold")[Downsampled \ maps \ $12 times 12 times n_1$]]
        )

        // --- 4. CONVOLUTION 2 + ReLU ---
        draw-stack(7.3, -0.45, 0.85, 0.85, 8, 0.09, 0.09, c-conv-fill, c-conv-stroke)

        content(
          (8.0, 1.9),
          align(center)[*Conv_2 +  ReLU \ * #text(size: 7pt)[(5×5, valid padding)]]
        )
        content(
          (8.0, -1.3),
          align(center)[#text(size: 9pt, weight: "bold")[Feature maps \ $8 times 8 times n_2$]]
        )

        // --- 5. MAX POOLING 2 ---
        draw-stack(9.6, -0.32, 0.6, 0.6, 8, 0.08, 0.08, c-pool-fill, c-pool-stroke)

        content(
          (10.15, 1.3),
          align(center)[*Max Pooling* \ #text(size: 7pt)[(2×2, stride 2)]]
        )
        content(
          (10.15, -1),
          align(center)[#text(size: 9pt, weight: "bold")[Feature maps \ $4 times 4 times n_2$]]
        )

        // --- 6. FLATTEN ---
        let flat-x = 11.7

        rect(
          (flat-x, -1.2), (flat-x + 0.35, 1.2),
          fill: c-flat-fill,
          stroke: 0.9pt + c-flat-stroke
        )

        for y in (-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9) {
          line((flat-x, y), (flat-x + 0.35, y), stroke: 0.6pt + c-flat-stroke)
        }

        line(
          (10.2, 0.28), (flat-x, 1.2),
          stroke: (dash: "dashed", paint: gray, thickness: 0.6pt)
        )
        line(
          (10.2, -0.32), (flat-x, -1.2),
          stroke: (dash: "dashed", paint: gray, thickness: 0.6pt)
        )

        content(
          (11.88, 2.5),
          align(center)[*Flatten* \ #text(size: 7pt)[(1D vector)]]
        )
        content(
          (11.88, -1.85),
          align(center)[#text(size: 9pt, weight: "bold")[Vector of \ $16 dot n_2$ \ elements]]
        )

        // --- 7. FULLY CONNECTED LAYER (FC3) ---
        let fc-x = 13.6
        let fc-ys = (1.0, 0.5, 0.0, -0.5, -1.0)
        let flat-ys = (-1.0, -0.6, -0.2, 0.2, 0.6, 1.0)

        for fy in flat-ys {
          for y in fc-ys {
            line(
              (flat-x + 0.35, fy), (fc-x - 0.16, y),
              stroke: 0.35pt + rgb("#B0BEC5")
            )
          }
        }

        for y in fc-ys {
          circle(
            (fc-x, y),
            radius: 0.16,
            fill: c-fc-fill,
            stroke: 0.9pt + c-fc-stroke
          )
        }

        content(
          (fc-x, 1.65),
          align(center)[*Fully Connected($"FC"_3$)* \ #text(size: 7pt)[(FC₃ + ReLU + Dropout)]]
        )
        content(
          (fc-x, -1.85),
          align(center)[#text(size: 9pt, weight: "bold")[Vector of \ $n_3$ elements]]
        )

        // --- 8. OUTPUT + SOFTMAX (FC4) ---
        let out-x = 15.4

        let classes = (
          (1.0, "0", "0.01", false),
          (0.5, "1", "0.02", false),
          (0.0, "2", "0.94", true),
          (-0.5, "...", "...", false),
          (-1.0, "9", "0.01", false),
        )

        for y1 in fc-ys {
          for (y2, _, _, _) in classes {
            line(
              (fc-x + 0.16, y1), (out-x - 0.16, y2),
              stroke: 0.35pt + rgb("#B0BEC5")
            )
          }
        }

        for (y, lbl, prob, active) in classes {
          if active {
            circle(
              (out-x, y),
              radius: 0.18,
              fill: c-out-stroke,
              stroke: 1pt + c-out-stroke
            )
            content(
              (out-x + 0.85, y),
              text(weight: "bold", fill: c-out-stroke)[#lbl (#prob)]
            )
          } else {
            circle(
              (out-x, y),
              radius: 0.16,
              fill: c-out-fill,
              stroke: 0.9pt + c-out-stroke
            )
            content(
              (out-x + 0.85, y),
              text(fill: rgb("#424242"))[#lbl (#prob)]
            )
          }
        }

        content(
          (out-x + 0.6, 2.5),
          align(center)[*Output (FC₄)* \ #text(size: 7pt)[(Softmax)]]
        )
        content(
          (out-x + 0.7, -1.5),
          align(center)[#text(size: 9pt, weight: "bold")[Class probabilities]]
        )

        // --- MACRO-STAGE BRACES ---
        cetz.decorations.brace(
          (-1.4, -3), (10.9, -3),
          flip: true,
          stroke: 1pt + c-conv-stroke,
          name: "b1"
        )
        content(
          "b1.spike",
          anchor: "north",
          padding: 4pt,
          text(weight: "bold", fill: c-conv-stroke)[
            \ 1. FEATURE EXTRACTION
          ]
        )

        cetz.decorations.brace(
          (11.2, -3), (14.4, -3),
          flip: true,
          stroke: 1pt + c-fc-stroke,
          name: "b2"
        )
        content(
          "b2.spike",
          anchor: "north",
          padding: 4pt,
          text(weight: "bold", fill: c-fc-stroke)[
            \ 2. CLASSIFICATION
          ]
        )

        cetz.decorations.brace(
          (14.7, -3), (17.4, -3),
          flip: true,
          stroke: 1pt + c-out-stroke,
          name: "b3"
        )
        content(
          "b3.spike",
          anchor: "north",
          padding: 4pt,
          text(weight: "bold", fill: c-out-stroke)[
            \ 3. OUTPUT
          ]
        )
      })
    ]
  ]
]

#CNN(70, 70)

#note[
  The parameters $n_1$, $n_2$ and $n_3$ represent the
  number of filters in the first and second convolutional
  layers, and the number of neurons in the hidden fully
  connected layer, respectively.

  They are architectural hyperparameters selected before
  training. 
  
  Increasing their values increases the model's
  representational capacity, but also its computational
  requirements and potentially its risk of overfitting.
]

==== Convolutional feature extraction

The first part of the network is responsible for automatically learning visual features from the input image. It consists of alternating convolutional and pooling operations.

*Convolutional layers* apply multiple learnable filters to the input feature maps. Each filter detects particular local patterns, producing a corresponding feature map. The filters are shared across spatial locations, allowing the network to detect the same pattern independently of its position in the image.

The first convolutional layer generally learns low-level features, such as edges, gradients, corners and simple textures. Subsequent convolutional layers combine these elementary patterns into increasingly complex representations, such as shapes, object parts and more discriminative visual structures.

After each convolution, a non-linear activation function such as ReLU is typically applied:

$
  "ReLU"(x) = max(0, x)
$

This introduces non-linearity into the network, allowing it to learn complex relationships that cannot be represented by a sequence of purely linear transformations.

*Pooling layers* progressively reduce the spatial dimensions of the feature maps. Max pooling divides each feature map into local neighborhoods and retains the maximum activation within each region.

For example, a $2 times 2$ max pooling operation with stride 2 reduces both spatial dimensions by a factor of two. This decreases computational requirements, reduces the number of activations passed to subsequent layers and provides a degree of tolerance to small spatial translations.

Unlike convolutional layers, standard pooling operations do not have learnable weights.

==== Classification

Once the convolutional blocks have extracted the relevant visual features, the resulting feature maps are transformed into a one-dimensional representation through the *Flatten* operation.

Flatten does not perform feature extraction or dimensionality reduction: it simply rearranges the multidimensional tensor into a vector. 

#example[A tensor of dimensions $4 times 4 times n_2$ becomes a vector containing $16 dot n_2$ elements.]

This vector is passed to one or more *fully connected (FC) layers*, in which each neuron receives information from all neurons in the preceding layer. These layers combine the extracted features to learn representations useful for distinguishing between the target classes.

A ReLU activation can be applied to the hidden fully connected layer. 

Dropout may also be introduced as a regularization technique: during training, a randomly selected subset of activations is temporarily set to zero, reducing the risk of overfitting. Dropout is disabled during inference.

Finally, the output layer produces one score, or logit, for each target class. 

The Softmax function converts these scores into a probability distribution:

$
  p(y = i | bold(x)) =
  frac(exp(z_i), sum_(j=1)^K exp(z_j))
$

where $z_i$ is the logit associated with class $i$, and $K$ is the total number of classes.

The predicted class is the one with the highest probability:

$
  hat(y) = arg max_i p(y = i | bold(x))
$

#remark[

In CNN architectures, layer indices commonly identify the sequence of *learnable layers*, rather than every individual operation in the computational pipeline.

In the illustrated architecture:

- $"Conv"_1$: first convolutional layer.
- $"Conv"_2$: second convolutional layer.
- $"FC"_3$: third learnable layer, corresponding to the hidden fully connected layer.
- $"FC"_4$: fourth learnable layer, corresponding to the output classifier.

Pooling, Flatten and Dropout are not included in this numbering because they do not introduce learnable weights. ReLU and Softmax are activation functions associated with their respective layers, rather than independently numbered learnable layers.

This convention explains why the first fully connected layer is labelled $"FC"_3$, rather than $"FC"_1$: it follows the two preceding convolutional layers.

The numbering is a useful architectural convention, but it is not universal.

Different CNN architectures may use different naming schemes, particularly when they include additional convolutional blocks, residual connections or multiple classification heads.

]

=== Invert feature extraction
Convolutional neural networks progressively transform an input image into increasingly abstract feature representations. 

Feature inversion studies this process in reverse: starting from a representation produced by a layer, it seeks an image that reproduces that representation. 

This provides a way to visualize the information encoded by different layers and understand which image structures are preserved by the network.

#example[
  Take into account an *Alex-Net* model:
  #figure(
    image("../images/4/alex_net.png", width: 120%),
  )  
  then we can see, for a single image, how the feature maps evolve through the convolutional layers:
]
#block(
  fill: palettes.light.eg.transparentize(84%),
  stroke: (left: 2.5pt + palettes.light.eg),
  inset: 10pt
)[
  #figure(
    image("../images/4/17.png", width: 70%),
    caption: [Feature maps of a single image at different convolutional layers of AlexNet. The first layer captures low-level features, while deeper layers encode more complex patterns.]
  )
]


=== Training CNNs

Training a Convolutional Neural Network consists of finding the optimal network parameters (weights and biases) that minimize the prediction error on the training data.

The training process involves three main components: a *score function*, a *loss function* and an *optimization algorithm*. These components work together through forward propagation and backpropagation to progressively improve the network's predictions.

#figure[
    #align(center)[
      #block(fill: rgb("#ECEFF1"), stroke: 1pt + rgb("#455A64"), inset: 10pt)[
        #align(center)[*Input image* \ Training sample and label]
      ]
      #align(center)[↓]
      #block(fill: rgb("#E0F2F1"), stroke: 1pt + rgb("#00796B"), inset: 10pt)[
        #align(center)[*Forward propagation* \ CNN computes class scores]
      ]
      #align(center)[↓]
      #block(fill: rgb("#E3F2FD"), stroke: 1pt + rgb("#1976D2"), inset: 10pt)[
        #align(center)[*Loss computation* \ Compare prediction with ground truth]
      ]
      #align(center)[↓]
      #block(fill: rgb("#F3E5F5"), stroke: 1pt + rgb("#7B1FA2"), inset: 10pt)[
        #align(center)[*Backpropagation* \ Compute gradients of the loss]
      ]
      #align(center)[↓]
      #block(fill: rgb("#FFF3E0"), stroke: 1pt + rgb("#F57C00"), inset: 10pt)[
        #align(center)[*SGD optimization* \ Update weights and biases]
      ]
      #block(fill: rgb("#FFFFFF"), stroke: 1pt + rgb("#000000"), inset: 10pt)[
        #align(center)[*↻ Repeat over mini-batches and epochs*]
      ]
    ]
]

== Well known CNN traning problems
While traning CNNs, several challenges can arise, including:
- *Data pre-processing:* Images may need to be resized, normalized:
  - *Local mean subtraction:* subtracting the mean pixel value from each image to center the data
  $ X = X - mu$
  - *Normalization:* scaling pixel values to a standard range, such as [0, 1] or [-1, 1], to ensure consistent input distributions
  $ X = (x - mu ) / sigma $
#figure(
  image("../images/4/19.png", width: 65%)
)
- *Overfitting:* The model may perform well on the training data but poorly on unseen data. Techniques to mitigate overfitting include:
  - *Weight decay:* adding a penalty term to the loss function that discourages large weights, effectively constraining the model's capacity.
  - *Data augmentation:* artificially increasing the size of the training dataset by applying transformations such as rotation, flipping, scaling, and cropping.
  #figure(
  image("../images/4/20.png", width: 60%)
)
  - *Regularization:* adding penalties to the loss function to discourage complex models, such as L1 or L2 regularization.
  - *Dropout:* randomly dropping units during training to prevent co-adaptation of neurons.
  #align(center)[
    #cetz.canvas({
    import cetz.draw: *

    // Stili comuni
    let box-style = (fill: rgb("#f8fafc"), stroke: 1.2pt + rgb("#2563eb"), radius: 4pt)
    let arrow-style = (mark: (end: "stealth", fill: rgb("#1e293b")), stroke: 1.1pt + rgb("#1e293b"))
    let node-active = (fill: white, stroke: 0.9pt + black)
    let node-dropped = (fill: rgb("#fee2e2"), stroke: 0.9pt + rgb("#dc2626"))

    // ==========================================
    // 1. FASE DI TRAINING (In alto)
    // ==========================================
    content((0, 0), [$x_(i j k)$], name: "x_train")
    
    rect((1.3, -0.55), (3.3, 0.55), ..box-style, name: "drop_train")
    content("drop_train", text(weight: "bold", fill: rgb("#1e3a8a"))[Dropout])
    
    line("x_train.east", "drop_train.west", ..arrow-style, padding: 4pt)

    content((7.1, 0), [
      $ y_(i j k) = 1 / (1 - p) cases(
        x_(i j k) & "with prob. " 1 - p,
        0 & "otherwise"
      ) $
    ], name: "eq_train")

    line("drop_train.east", "eq_train.west", ..arrow-style, padding: 6pt)

    // ==========================================
    // 2. RETI NEURALI A CONFRONTO (Al centro)
    // ==========================================
    let layers = (5, 5, 5, 1) // Numero di neuroni per livello
    let dx = 0.65
    let dy = 0.85

    // --- (a) Standard Neural Net ---
    let ox1 = 1.2
    let oy1 = -4.2

    // Disegno archi (tutti connessi)
    for l in range(layers.len() - 1) {
      let n1 = layers.at(l)
      let n2 = layers.at(l + 1)
      for i in range(n1) {
        for j in range(n2) {
          let p1 = (ox1 + (i - (n1 - 1) / 2) * dx, oy1 + l * dy)
          let p2 = (ox1 + (j - (n2 - 1) / 2) * dx, oy1 + (l + 1) * dy)
          line(p1, p2, stroke: 0.45pt + luma(110), mark: (end: "stealth", scale: 0.45, fill: luma(110)))
        }
      }
    }

    // Disegno nodi
    for l in range(layers.len()) {
      let n = layers.at(l)
      for i in range(n) {
        let pos = (ox1 + (i - (n - 1) / 2) * dx, oy1 + l * dy)
        circle(pos, radius: 0.16, ..node-active)
      }
    }
    content((ox1, oy1 - 0.55), text(size: 9.5pt)[(a) Standard Neural Net])

    // --- (b) After applying dropout ---
    let ox2 = 5.4
    let oy2 = -4.2
    // Maschera dei neuroni attivi (1 = attivo, 0 = spento)
    let mask = (
      (1, 0, 0, 1, 1),
      (0, 1, 0, 0, 1),
      (1, 0, 1, 0, 1),
      (1,)
    )

    // Disegno archi (solo tra nodi attivi)
    for l in range(layers.len() - 1) {
      let n1 = layers.at(l)
      let n2 = layers.at(l + 1)
      for i in range(n1) {
        for j in range(n2) {
          if mask.at(l).at(i) == 1 and mask.at(l + 1).at(j) == 1 {
            let p1 = (ox2 + (i - (n1 - 1) / 2) * dx, oy2 + l * dy)
            let p2 = (ox2 + (j - (n2 - 1) / 2) * dx, oy2 + (l + 1) * dy)
            line(p1, p2, stroke: 0.55pt + rgb("#1e293b"), mark: (end: "stealth", scale: 0.5, fill: rgb("#1e293b")))
          }
        }
      }
    }

    // Disegno nodi (attivi e spenti con X)
    for l in range(layers.len()) {
      let n = layers.at(l)
      for i in range(n) {
        let pos = (ox2 + (i - (n - 1) / 2) * dx, oy2 + l * dy)
        if mask.at(l).at(i) == 1 {
          circle(pos, radius: 0.16, ..node-active)
        } else {
          circle(pos, radius: 0.16, ..node-dropped)
          // Disegno della X interna
          let r = 0.11
          line((pos.at(0) - r, pos.at(1) - r), (pos.at(0) + r, pos.at(1) + r), stroke: 0.8pt + rgb("#dc2626"))
          line((pos.at(0) - r, pos.at(1) + r), (pos.at(0) + r, pos.at(1) - r), stroke: 0.8pt + rgb("#dc2626"))
        }
      }
    }
    content((ox2, oy2 - 0.55), text(size: 9.5pt)[(b) After applying dropout])

    // ==========================================
    // 3. FASE DI TEST (In basso)
    // ==========================================
    let y_test = -6.5
    content((0.5, -5.5), anchor: "west", text(size: 12pt, weight: "semibold", fill: rgb("#334155"))[
      At test time, replaced by identity
    ])

    content((1.2, y_test), [$x_(i j k)$], name: "x_test")
    
    rect((2.5, y_test - 0.55), (4.5, y_test + 0.55), ..box-style, name: "drop_test")
    content("drop_test", align(center, text(weight: "bold", fill: rgb("#1e3a8a"))[Dropout \ (test)]))
    
    line("x_test.east", "drop_test.west", ..arrow-style, padding: 4pt)

    content((6.3, y_test), [$y_(i j k) = x_(i j k)$], name: "eq_test")
    line("drop_test.east", "eq_test.west", ..arrow-style, padding: 4pt)
  })
  ]
  - Diagnose training
  #figure(
  image("../images/4/21.png", width: 80%)
)
== Famous CNN Architectures
We will now briefly overview some of the most influential CNN architectures that have shaped the field of deep learning for computer vision.

ImageNet Large Scale Visual Recognition Challenge (ILSVRC) is an annual competition that has driven the development of CNN architectures. 
 #figure(
  image("../images/4/image_net.png", width: 50%)
)

The challenge involves classifying images into 1,000 categories among 14.197.122 images and 21,841 synsets and localizing objects within them.

=== ImageNet & ILSVRC

Before discussing the evolution of modern CNN architectures, it is important to understand the difficulties that made image recognition such a challenging task.

Image recognition is considerably more complex than classifying simple numerical or symbolic data. Natural images exhibit several sources of variability:

- *High dimensionality:* even a relatively small RGB image contains thousands of pixel values. For example, a $224 times 224$ RGB image contains 150,528 input values.
- *Intra-class variability:* objects belonging to the same category can have very different appearances, shapes, textures, and colors.
- *Illumination variations:* changes in lighting conditions can significantly modify the pixel values of an image.
- *Geometric transformations:* rotation, translation, scale, and viewpoint changes can alter the appearance of an object.
- *Occlusions and background clutter:* objects can be partially hidden or confused with complex backgrounds.

Traditional computer vision approaches generally relied on two separate stages:

1. *Hand-crafted feature extraction:* algorithms such as SIFT and HOG extracted manually designed features, including edges, gradients, corners, and textures.
2. *Classification:* the extracted features were passed to a classifier, such as an SVM.

The main limitation was that the feature extraction process depended on manually designed descriptors. These descriptors could capture useful visual patterns, but they were not necessarily able to represent increasingly complex semantic concepts.

Furthermore, feature extraction and classification were largely independent processes: the classifier could not directly modify the feature extraction procedure to improve the final recognition task.

=== LeNet-5 (1998): Why Were Early CNNs Not Sufficient?

CNNs already existed before AlexNet. An important example is LeNet-5 (1998), designed for handwritten digit recognition.


#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    // Draw a stack of feature maps using slightly offset rectangles.
    let stack(x, y, w, h, n, fill-col, stroke-col) = {
      for i in range(n - 1, -1, step: -1) {
        let d = i * 0.11
        rect(
          (x + d, y + d),
          (x + w + d, y + h + d),
          fill: fill-col,
          stroke: stroke-col + 0.9pt
        )
      }
    }

    // Labels and dimensions.
    let caption(x, name, detail) = {
      content(
        (x, 4.0),
        text(size: 10pt, weight: "bold")[#name]
      )
      content(
        (x, 3.65),
        text(size: 8pt)[#detail]
      )
    }

    // Input image.
    stack(
      1, 1.55, 1.0, 1.0, 1,
      rgb("#e5e7eb"), rgb("#6b7280")
    )
    caption(1.3, "Input", "32 × 32")

    // C1: 6 convolutional feature maps.
    stack(
      3, 1.65, 0.9, 0.9, 4,
      rgb("#dbeafe"), rgb("#2563eb")
    )
    caption(3.5, "C1", "6 × 28 × 28")

    // S2: trainable subsampling.
    stack(
      5.3, 1.8, 0.7, 0.7, 4,
      rgb("#dcfce7"), rgb("#16a34a")
    )
    caption(5.9, "S2", "6 × 14 × 14")

    // C3: 16 convolutional feature maps.
    stack(
      7.23, 1.85, 0.65, 0.65, 4,
      rgb("#dbeafe"), rgb("#2563eb")
    )
    caption(7.8, "C3", "16 × 10 × 10")

    // S4: trainable subsampling.
    stack(
      9.4, 1.95, 0.48, 0.48, 4,
      rgb("#dcfce7"), rgb("#16a34a")
    )
    caption(9.8, "S4", "16 × 5 × 5")

    // C5: 120 units, obtained by convolution over the 5 × 5 maps.
    stack(
      11.3, 1.65, 0.28, 1.05, 4,
      rgb("#fef3c7"), rgb("#d97706")
    )
    caption(11.6, "F5", "120 units")

    // F6: 84 fully connected units.
    stack(
      13, 1.75, 0.22, 0.85, 4,
      rgb("#fef3c7"), rgb("#d97706")
    )
    caption(13.3, "F6", "84 units")

    // Output: 10 Gaussian RBF units.
    stack(
      14.7, 1.8, 0.18, 0.75, 4,
      rgb("#fee2e2"), rgb("#dc2626")
    )
    caption(14.95, "Output", "10 classes")

    // Connections between stages.
    let arrows = (
      (2.2, 2.9),
      (4.4, 5.2),
      (6.5, 7.1),
      (8.4, 9.2),
      (10.4, 11.2),
      (12.1, 12.9),
      (13.7, 14.5),
    )

    for (x1, x2) in arrows {
      line(
        (x1, 2.05),
        (x2, 2.05),
        mark: (end: ">"),
        stroke: rgb("#374151") + 1.2pt
      )
    }

    // Legend.
    rect(
      (4.0, 0.45), (4.3, 0.7),
      fill: rgb("#dbeafe"),
      stroke: rgb("#2563eb") + 0.8pt
    )
    content((5.25, 0.58), text(size: 7pt)[Convolution])

    rect(
      (7.0, 0.45), (7.3, 0.7),
      fill: rgb("#dcfce7"),
      stroke: rgb("#16a34a") + 0.8pt
    )
    content((8.25, 0.58), text(size: 7pt)[Subsampling])

    rect(
      (9.7, 0.45), (10, 0.7),
      fill: rgb("#fef3c7"),
      stroke: rgb("#d97706") + 0.8pt
    )
    content((11.2, 0.58), text(size: 7pt)[Fully connected])
  })
]


LeNet demonstrated that convolutional layers could automatically learn useful visual features from data.

However, recognizing handwritten digits is considerably simpler than recognizing thousands of categories of natural objects.

Several limitations prevented early CNNs from scaling effectively to large-scale image recognition:

- *Limited training datasets:* deep neural networks require large amounts of labeled data to learn sufficiently general representations.
- *Computational limitations:* training deep networks on high-resolution images was computationally expensive. Available hardware made large-scale experiments difficult.
- *Optimization difficulties:* increasing network depth made training more challenging because gradients could become very small when propagated through multiple layers.
- *Overfitting:* networks with many parameters could memorize training examples instead of learning representations that generalize to unseen images.

The problem was therefore not the absence of CNNs, but the difficulty of training sufficiently deep and expressive architectures on large collections of natural images.

=== AlexNet (2012): The Turning Point

AlexNet did not introduce CNNs, but demonstrated that a sufficiently deep CNN, trained on a large dataset and supported by GPU acceleration, could outperform traditional computer vision approaches.

Its success was made possible by several important contributions:

- *GPU training:* GPUs made it possible to train much larger networks in reasonable amounts of time.
- *ReLU activation:* replaced traditional sigmoid and tanh activations. ReLU accelerates training and helps mitigate vanishing gradient problems.
- *Dropout:* randomly disables neurons during training, reducing co-adaptation and overfitting.
- *Data augmentation:* generates modified versions of training images, improving generalization.
- *Max pooling:* reduces spatial dimensions while preserving the strongest activations.
- *Local Response Normalization (LRN):* introduces local competition between feature maps by normalizing neuron responses.

AlexNet contains 8 learnable layers: 5 convolutional layers and 3 fully connected layers.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let layers = (
      ("Input", "227 x 227 x 3", rgb("#e5e7eb"), gray),
      ("Conv1", "11 x 11, 96 filters", rgb("#fde68a"), rgb("#d97706")),
      ("Max Pool", "3 x 3", rgb("#dbeafe"), rgb("#2563eb")),
      ("Conv2", "5 x 5, 256 filters", rgb("#fde68a"), rgb("#d97706")),
      ("Max Pool", "3 x 3", rgb("#dbeafe"), rgb("#2563eb")),
      ("Conv3", "3 x 3, 384 filters", rgb("#fde68a"), rgb("#d97706")),
      ("Conv4", "3 x 3, 384 filters", rgb("#fde68a"), rgb("#d97706")),
      ("Conv5", "3 x 3, 256 filters", rgb("#fde68a"), rgb("#d97706")),
      ("Max Pool", "3 x 3", rgb("#dbeafe"), rgb("#2563eb")),
      ("FC6", "4096 neurons", rgb("#dcfce7"), rgb("#16a34a")),
      ("FC7", "4096 neurons", rgb("#dcfce7"), rgb("#16a34a")),
      ("FC8", "1000 classes", rgb("#fee2e2"), rgb("#dc2626")),
    )

    for (i, (name, detail, fc, sc)) in layers.enumerate() {
      let y = i * 1.5
      rect((-2.0, y), (2.0, y + 0.8), fill: fc, stroke: sc + 0.8pt, radius: 2pt)
      content((0, y + 0.5), text(size: 8pt, weight: "bold")[#name])
      content((0, y + 0.2), text(size: 7pt)[#detail])
      if i < layers.len() - 1 {
        line((0, y + 0.8), (0, y + 1.5), mark: (end: ">"), stroke: gray + 0.8pt)
      }
    }
  })
]

AlexNet achieved a Top-5 error rate of 16.4% in ILSVRC 2012, compared with 25.8% in 2011. This result established deep CNNs as the dominant approach for large-scale image classification.

=== ZFNet (2013): Evolution of CNN Architectures

The evolution of CNNs after AlexNet was not simply a matter of continuously adding more layers. Different architectures addressed different limitations of previous networks.

Some focused on improving feature extraction, others on reducing computational complexity, while others introduced new mechanisms to make deeper networks trainable.



*Main objective: improve feature extraction by correcting limitations in the early convolutional layers.*

ZFNet maintains essentially the same architecture as AlexNet, but modifies some convolutional parameters.

In particular:

- Reduces the first convolutional kernel from $11 times 11$ to $7 times 7$.
- Reduces the initial stride from 4 to 2.
- Adjusts other convolutional parameters.

*Why were these changes introduced?*

AlexNet's first convolutional layer used a relatively large kernel and stride. This caused substantial spatial information loss at the beginning of the network.

Using smaller filters and a lower stride preserves more spatial details and allows the network to extract more informative features.

ZFNet also introduced a visualization approach based on deconvolutional networks, making it possible to inspect what individual layers were learning.

This helped researchers understand why certain architectural choices worked and identify limitations in the learned representations.

*Type of change:* optimization of the existing architecture, mainly to improve feature extraction and classification performance.

=== VGG (2014): Increase network depth

*Main objective: increase network depth through a simpler and more uniform architecture.*

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let blocks = (
      ("Input", "224 x 224", rgb("#e5e7eb"), gray),
      ("Block 1", "2 x Conv 3x3", rgb("#fde68a"), rgb("#d97706")),
      ("Max Pool", "2x2", rgb("#dbeafe"), rgb("#2563eb")),
      ("Block 2", "2 x Conv 3x3", rgb("#fde68a"), rgb("#d97706")),
      ("Max Pool", "2x2", rgb("#dbeafe"), rgb("#2563eb")),
      ("Block 3", "3 x Conv 3x3", rgb("#fde68a"), rgb("#d97706")),
      ("Block 4", "3 x Conv 3x3", rgb("#fde68a"), rgb("#d97706")),
      ("Block 5", "3 x Conv 3x3", rgb("#fde68a"), rgb("#d97706")),
      ("FC layers", "4096, 4096, 1000", rgb("#dcfce7"), rgb("#16a34a")),
    )

    for (i, (name, detail, fc, sc)) in blocks.enumerate() {
      let y = i * 1.35
      rect((-2.1, y), (2.1, y + 0.8), fill: fc, stroke: sc + 0.8pt, radius: 2pt)
      content((0, y + 0.55), text(size: 8pt, weight: "bold")[#name])
      content((0, y + 0.25), text(size: 7pt)[#detail])
      if i < blocks.len() - 1 {
        line((0, y + 0.8), (0, y + 1.3), mark: (end: ">"), stroke: gray + 0.8pt)
      }
    }
  })
]

VGG introduces a systematic use of small $3 times 3$ convolutional filters instead of the larger filters employed by previous architectures.

For example, three consecutive $3 times 3$ convolutions have an effective receptive field of $7 times 7$, assuming stride 1 and no intermediate downsampling.

*Why use smaller filters?*

1. *More non-linearities:* each convolution is followed by a ReLU activation. Stacking three convolutions therefore introduces more non-linear transformations than a single large convolution.
2. *Fewer parameters:* three $3 times 3$ filters require fewer parameters than a single $7 times 7$ filter, assuming the same number of input and output channels.
3. *Greater depth:* small filters make it easier to construct deeper networks using a regular and repeatable architecture.

VGG16 and VGG19 demonstrate that increasing depth through repeated small convolutions can improve the discriminative power of the network.

However, this approach also increases computational requirements. In particular, the fully connected layers account for a large proportion of the network parameters.

*Type of change:* systematic deepening of the architecture to improve representational capacity and classification performance.

=== GoogLeNet / Inception (2014): Improve computational efficiency 

*Main objective: improve computational efficiency while preserving the ability to extract features at multiple spatial scales.*

Unlike VGG, GoogLeNet does not simply increase the number of sequential layers. It introduces the Inception Module, which processes the same input through multiple parallel operations.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let box(pos, label, fill-col, stroke-col, w: 1.65) = {
      let (x, y) = pos
      rect((x - w/2, y - 0.3), (x + w/2, y + 0.3), fill: fill-col, stroke: stroke-col + 0.8pt, radius: 2pt)
      content((x, y), text(size: 7.5pt, weight: "bold")[#align(center)[#label]])
    }

    box((0, 0), "Previous layer", rgb("#e5e7eb"), gray, w: 2.0)

    let xs = (-3.0, -1.0, 1.0, 3.0)
    let labels = ("1x1 conv", "1x1 -> 3x3", "1x1 -> 5x5", "3x3 pooling")
    let fills = (rgb("#fde68a"), rgb("#fde68a"), rgb("#fde68a"), rgb("#dbeafe"))
    let strokes = (rgb("#d97706"), rgb("#d97706"), rgb("#d97706"), rgb("#2563eb"))

    for (i, x) in xs.enumerate() {
      line((0, 0.3), (x, 1.15), mark: (end: ">"), stroke: gray + 0.8pt)
      box((x, 1.45), labels.at(i), fills.at(i), strokes.at(i), w: 1.8)
      line((x, 1.75), (0, 2.7), mark: (end: ">"), stroke: gray + 0.8pt)
    }

    box((0, 3.0), "Concatenation", rgb("#dcfce7"), rgb("#16a34a"), w: 2.0)
    content((0, 3.65), text(size: 8pt, weight: "bold")[Inception output])
  })
]

The module performs different operations in parallel:

- $1 times 1$ convolution.
- $3 times 3$ convolution.
- $5 times 5$ convolution.
- $3 times 3$ max pooling.

The outputs are concatenated along the channel dimension.

*Why use parallel operations?*

Objects and their visual features can appear at different spatial scales.

For example, a small convolution can capture local details, while larger convolutions can detect broader spatial structures.

Instead of selecting a single filter size, the network learns to combine information extracted at different scales.

==== Bottleneck Layers

Large convolutions become computationally expensive when the number of channels is high.

GoogLeNet therefore introduces $1 times 1$ convolutions before more expensive $3 times 3$ and $5 times 5$ convolutions.

These operations reduce the number of channels, decreasing the computational cost of subsequent convolutions.

Other important architectural modifications include:

- *Auxiliary classifiers:* intermediate classifiers provide additional gradient signals during training, helping optimization in the deeper parts of the network.
- *Global Average Pooling:* replaces the large fully connected layers with spatial averaging of feature maps, significantly reducing the number of parameters.

GoogLeNet consists of an initial stem network followed by stacked Inception modules, auxiliary classifiers, and a final classification stage.

*Type of change:* a substantial redesign of the architecture, motivated by computational efficiency and multi-scale feature extraction rather than simply increasing depth.

=== ResNet (2015): Solve the optimization difficulties

*Main objective: solve the optimization difficulties that arise when training extremely deep neural networks.*

Increasing network depth does not necessarily improve performance.

He et al. identified the *Degradation Problem*: deeper plain networks could exhibit higher training error than shallower networks.

For example, a 56-layer network could perform worse than a 20-layer network, even on the training set.

This is different from overfitting: the deeper network is not necessarily memorizing the training data. Instead, it is struggling to optimize the desired mapping.

The problem is related to the difficulty of training very deep networks, including gradient propagation and the increasing complexity of optimization.

==== Residual Learning

ResNet introduces *skip connections*, which allow the input of a block to bypass its intermediate layers and reach its output directly.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    content((0, 0), text(size: 9pt, weight: "bold")[$x$])
    line((0, 0.2), (0, 0.8), mark: (end: ">"), stroke: 1pt)

    rect((-1.0, 0.8), (1.0, 1.35), fill: rgb("#fde68a"), stroke: rgb("#d97706") + 1pt)
    content((0, 1.08), text(size: 8pt)[Conv + ReLU])

    line((0, 1.35), (0, 1.75), mark: (end: ">"), stroke: 1pt)

    rect((-1.0, 1.75), (1.0, 2.3), fill: rgb("#fde68a"), stroke: rgb("#d97706") + 1pt)
    content((0, 2.02), text(size: 8pt)[Conv])

    line((0, 2.3), (0, 2.85), mark: (end: ">"), stroke: 1pt)

    circle((0, 3.05), radius: 0.18, stroke: 1pt)
    line((-0.1, 3.05), (0.1, 3.05), stroke: 1pt)
    line((0, 2.95), (0, 3.15), stroke: 1pt)

    line((0, 3.23), (0, 3.75), mark: (end: ">"), stroke: 1pt)
    content((0.55, 3.48), text(size: 8pt)[ReLU])
    content((0, 4.0), text(size: 9pt, weight: "bold")[$F(x) + x$])

    bezier((0.12, 0.0), (0.25, 3.05), (2.2, 0.25), (2.2, 2.7), stroke: rgb("#2563eb") + 1.2pt)
    line((2.2, 2.7), (0.18, 3.05), mark: (end: ">"), stroke: rgb("#2563eb") + 1.2pt)
    content((2.35, 1.55), text(size: 8pt, fill: rgb("#2563eb"))[Identity shortcut])
  })
]

Instead of directly learning the desired mapping $H(x)$, a residual block learns a residual function:

$
F(x) = H(x) - x
$

The final output becomes:

$
H(x) = F(x) + x
$

*Why does this help?*

- If the additional layers are not required to modify the input, they can learn a residual function close to zero.
- The identity shortcut provides a direct path for information and gradients.
- Optimization becomes easier because the network learns the difference between the desired transformation and the original input.

ResNet also introduces bottleneck blocks in deeper architectures, typically using the sequence:

$
1 times 1 -> 3 times 3 -> 1 times 1
$

The first convolution reduces the number of channels, the second extracts spatial features, and the final convolution restores the desired channel dimension.

This reduces computational cost while allowing the network to become much deeper.

*Type of change:* a fundamental modification of the learning mechanism, introduced primarily to overcome optimization difficulties and enable very deep networks.

=== Comparison of Architectural Evolution

#figure(
  table(
    columns: (1.1fr, 1.5fr, 2fr),
    inset: 7pt,
    stroke: none,
    align: left,
    fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { none },
    table.hline(stroke: 0.1em + palettes.light.def),
    [*Architecture*], [*Main modification*], [*Motivation*],
    table.hline(stroke: 0.1em + palettes.light.def),
    [AlexNet], [Deep CNN, ReLU, GPU training], [Overcome previous limitations in large-scale recognition],
    [ZFNet], [Smaller initial filters and stride], [Preserve spatial information],
    [VGG], [Repeated $3 times 3$ convolutions], [Increase depth and representational capacity],
    [GoogLeNet], [Parallel Inception modules], [Multi-scale processing and computational efficiency],
    [ResNet], [Residual connections], [Solve optimization difficulties in deep networks],
    table.hline(stroke: 0.1em + palettes.light.def),
  ),
  caption: [Main architectural changes and the problems they were designed to address.]
)

The evolution of CNNs was therefore driven by different objectives:

- ZFNet and VGG primarily improve feature extraction and representational capacity.
- GoogLeNet changes the organization of computations to improve efficiency and capture features at multiple scales.
- ResNet introduces a new learning mechanism to make extremely deep networks easier to optimize.

== Transfer Learning

Training modern deep CNNs from scratch requires large labeled datasets and significant computational resources. In many practical applications, collecting enough labeled images is difficult.

*Transfer Learning* addresses this problem by reusing knowledge acquired by a model on a previous task to solve a different but potentially related task.

=== Why Can Knowledge Be Transferred?

A CNN does not learn only to classify images. During training, it also learns a hierarchy of visual representations.

- *Early layers:* learn general visual features, such as edges, orientations, gradients, and color patterns.
- *Intermediate layers:* combine these simple features to represent textures, shapes, and more complex visual structures.
- *Deeper layers:* learn increasingly abstract and semantic representations, which become more specific to the original classification task.
- *Final classifier:* maps the learned representations to the original dataset categories.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let stages = (
      ("Early layers", "Edges, gradients,\norientations", rgb("#dbeafe"), rgb("#2563eb")),
      ("Intermediate layers", "Textures, patterns,\nshapes", rgb("#dcfce7"), rgb("#16a34a")),
      ("Deeper layers", "Object parts and\nsemantic features", rgb("#fef3c7"), rgb("#d97706")),
      ("Classifier", "Original task\ncategories", rgb("#fee2e2"), rgb("#dc2626")),
    )

    for (i, (name, detail, fc, sc)) in stages.enumerate() {
      let y = i * 2
      rect((-2.3, y), (2.3, y + 1.3), fill: fc, stroke: sc + 1pt, radius: 2pt)
      content((0, y + 1), text(size: 8pt, weight: "bold")[#name])
      content((0, y + 0.45), text(size: 7pt)[#detail])
      if i < stages.len() - 1 {
        line((0, y + 1.3), (0, y + 2), mark: (end: ">"), stroke: gray + 0.8pt)
      }
    }
  })
]

The first layers are generally useful across many computer vision tasks because edges, textures, and shapes occur in different types of images.

The deeper layers are more specialized, but can still provide useful representations for related classification problems.

=== Pretraining on ImageNet

A common strategy is to use a CNN pretrained on ImageNet, which contains approximately 1.2 million training images distributed across 1000 categories.

The network has already learned a large set of visual features during this training process.

Instead of learning all these features again, a new task can reuse the pretrained network and adapt only the necessary components.

For example, AlexNet originally produces predictions for 1000 ImageNet categories. If the target problem contains completely different categories, its original classifier is no longer appropriate.

However, the feature extraction layers can still be useful.

=== CNN as a Fixed Feature Extractor

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let box(pos, label, fill-col, stroke-col, w: 2.0) = {
      let (x, y) = pos
      rect((x - w/2, y - 0.32), (x+w/2, y+0.32), fill: fill-col, stroke: stroke-col + 0.9pt, radius: 2pt)
      content((x, y), text(size: 7.5pt, weight: "bold")[#align(center)[#label]])
    }

    box((0, 0), "Target image", rgb("#e5e7eb"), gray)
    line((0, 0.32), (0, 0.8), mark: (end: ">"), stroke: 1pt)

    box((0, 1.15), "Pretrained CNN", rgb("#dbeafe"), rgb("#2563eb"), w: 2.4)
    content((2.2, 1.15), text(size: 8pt, fill: rgb("#2563eb"))[Frozen weights])
    line((0, 1.47), (0, 1.95), mark: (end: ">"), stroke: 1pt)

    box((0, 2.3), "Feature vector", rgb("#dcfce7"), rgb("#16a34a"))
    line((0, 2.62), (0, 3.1), mark: (end: ">"), stroke: 1pt)

    box((0, 3.45), "New classifier", rgb("#fef3c7"), rgb("#d97706"))
    line((0, 3.77), (0, 4.2), mark: (end: ">"), stroke: 1pt)

    box((0, 4.55), "Target classes", rgb("#fee2e2"), rgb("#dc2626"))
  })
]

In this strategy, the pretrained CNN is used only to extract features. Its weights are frozen and are not updated during training.

The procedure is:

1. Load a pretrained CNN.
2. Remove or ignore its original classification layer.
3. Pass the new images through the network.
4. Extract feature vectors from an intermediate layer.
5. Train a new classifier using these feature vectors and the labels of the target dataset.

For example, AlexNet's FC7 layer produces a feature vector containing 4096 values for each image.

These values represent the image in a feature space learned from ImageNet.

A classifier such as a Linear SVM, Softmax, or k-Nearest Neighbors can then use these representations to distinguish the new categories.

The advantage is that the CNN does not need to be retrained. Only the new classifier must be trained.

=== CNN Fine-Tuning

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    rect((-2.0, 0), (2.0, 0.7), fill: rgb("#e5e7eb"), stroke: gray + 1pt)
    content((0, 0.45), text(size: 8pt, weight: "bold")[Target image])

    line((0, 0.7), (0, 1.15), mark: (end: ">"), stroke: 1pt)

    rect((-2.0, 1.15), (2.0, 2.05), fill: rgb("#dbeafe"), stroke: rgb("#2563eb") + 1pt)
    content((0, 1.75), text(size: 8pt, weight: "bold")[Pretrained CNN])
    content((0, 1.4), text(size: 7pt)[Selected layers unfrozen])

    line((0, 2.05), (0, 2.5), mark: (end: ">"), stroke: 1pt)

    rect((-2.0, 2.5), (2.0, 3.2), fill: rgb("#fef3c7"), stroke: rgb("#d97706") + 1pt)
    content((0, 2.95), text(size: 8pt, weight: "bold")[New classifier])

    line((0, 3.2), (0, 3.65), mark: (end: ">"), stroke: 1pt)

    rect((-2.0, 3.65), (2.0, 4.35), fill: rgb("#fee2e2"), stroke: rgb("#dc2626") + 1pt)
    content((0, 4.1), text(size: 8pt, weight: "bold")[Target classes])

    content((3.8, 1.55), text(size: 8pt, fill: rgb("#2563eb"))[Backpropagation])
    line((2.7, 1.6), (2.1, 1.6), mark: (end: ">"), stroke: rgb("#2563eb") + 1.2pt)
  })
]

Fine-Tuning goes one step further: the pretrained CNN is adapted to the new task by updating some of its weights.

The procedure is:

1. Load a pretrained CNN.
2. Replace the original classification layer with a new classifier for the target categories.
3. Train the new classifier using the target dataset.
4. Unfreeze some or all of the pretrained layers.
5. Continue training through backpropagation, usually using a smaller learning rate.

A smaller learning rate is important because the pretrained network already contains useful representations. Large updates could destroy previously learned features.

Fine-Tuning is particularly useful when the target dataset contains enough examples to adapt the pretrained representations without severe overfitting.

=== Example: Transfer Learning with AlexNet

In the practical assignment, AlexNet is used as a pretrained feature extractor.

The network was originally trained on ImageNet, but its learned representations can be reused to process images belonging to a different dataset.

The important idea is that the original ImageNet classifier is not needed: the assignment uses intermediate activations as feature vectors for the new task.

For example, the MATLAB function `activations` extracts the output of a selected layer:

```matlab
features = activations(net, imds, 'fc7', ...
    'OutputAs', 'rows');
```

Here:

- `net` is the pretrained AlexNet model.
- `imds` contains the target images.
- `'fc7'` specifies the layer from which features are extracted.
- `'OutputAs', 'rows'` represents each image as a row vector.

Each image is therefore transformed into a 4096-dimensional feature vector.

The extracted features can then be associated with the labels of the new dataset and used to train a separate classifier.

The crucial point is that AlexNet's weights remain unchanged: the network is only performing feature extraction.

This is an example of *Fixed Feature Extraction*, not Fine-Tuning.

=== Choosing a Transfer Learning Strategy

The most appropriate strategy depends mainly on two factors:

- The size of the target dataset.
- The similarity between the original and target domains.

#figure(
  table(
    columns: (1fr, 1.5fr, 2.5fr),
    inset: 7pt,
    stroke: none,
    align: left,
      fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { none },
    table.hline(stroke: 0.1em + palettes.light.def),
    [*Dataset size*], [*Domain similarity*], [*Recommended strategy*],
    table.hline(stroke: 0.1em + palettes.light.def),
    [Small], [Similar], [Fixed feature extractor using higher-level features.],
    [Large], [Similar], [Fine-tuning the pretrained CNN.],
    [Small], [Very different], [Feature extraction from earlier layers, which are more general.],
    [Large], [Very different], [Fine-tuning the entire network or training from scratch.],
    table.hline(stroke: 0.1em + palettes.light.def),
  ),
  caption: [Transfer learning strategies according to target dataset size and domain similarity.]
)

A small target dataset generally favors fixed feature extraction because updating too many parameters can lead to overfitting.

A large target dataset makes Fine-Tuning more practical because the network can learn to adapt its representations to the new domain.

When the target domain is very different from ImageNet, earlier layers may provide more transferable features than the final layers, which are strongly specialized in the original classification task.

#note[*The fundamental idea of Transfer Learning* is that a CNN learns reusable visual representations, not just a final classification function. These representations can be transferred to new tasks, reducing the amount of data and computation required to build a new model.]
