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

- *ImageNet Database:* 14,197,122 images across 21,841 synsets (J. Deng et al., CVPR 2009).
- *ImageNet Large Scale Visual Recognition Challenge (ILSVRC):*
  - Image Classification Challenge subset: 1,000 object classes, 1,431,167 images.
  - Evaluated via Top-5 error rate (prediction is correct if the ground truth label is among the top 5 predicted classes).

*Historical Classification Error Progression:*
- *ILSVRC'10 (Shallow):* 28.2% error
- *ILSVRC'11 (Shallow):* 25.8% error
- *ILSVRC'12 (AlexNet, 8 layers):* 16.4% error — *First CNN-based winner*
- *ILSVRC'13 (ZFNet, 8 layers):* 11.7% error
- *ILSVRC'14 (VGG, 19 layers):* 7.3% error
- *ILSVRC'14 (GoogLeNet, 22 layers):* 6.7% error
- *ILSVRC'15 (ResNet, 152 layers):* 3.57% error

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let bars = (
      ("ILSVRC'15\nResNet", 3.57, rgb("#ed7d31"), "152 layers"),
      ("ILSVRC'14\nGoogLeNet", 6.7, rgb("#5b9bd5"), "22 layers"),
      ("ILSVRC'14\nVGG", 7.3, rgb("#5b9bd5"), "19 layers"),
      ("ILSVRC'13", 11.7, rgb("#5b9bd5"), "8 layers"),
      ("ILSVRC'12\nAlexNet", 16.4, rgb("#5b9bd5"), "8 layers"),
      ("ILSVRC'11", 25.8, rgb("#5b9bd5"), "shallow"),
      ("ILSVRC'10", 28.2, rgb("#5b9bd5"), "shallow"),
    )

    line((-0.5, 0), (11.5, 0), stroke: gray + 0.8pt)

    for (i, (label, err, col, depth)) in bars.enumerate() {
      let x = i * 1.6 + 0.5
      let h = err * 0.13
      rect((x - 0.35, 0), (x + 0.35, h), fill: col, stroke: none)
      content((x, h + 0.25), text(size: 8pt, weight: "bold")[#err])
      content((x, -0.5), text(size: 7.5pt)[#align(center)[#label]])
    }

    // Highlight AlexNet
    rect((4 * 1.6 + 0.5 - 0.65, -1.0), (4 * 1.6 + 0.5 + 0.65, 2.7), stroke: rgb("#c00000") + 1.2pt)
    content((4 * 1.6 - 1.2, 3.2), text(fill: rgb("#c00000"), size: 8.5pt, weight: "bold")[First CNN-based winner])
    line((4 * 1.6 - 0.5, 3.0), (4 * 1.6 + 0.2, 2.75), mark: (end: ">"), stroke: rgb("#c00000") + 1pt)
  })
]

=== LeNet-5 (LeCun et al., 1998)
Classic architecture designed for handwritten digit/document recognition:
#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let stages = (
      ("Input", "32 × 32", rgb("#e5e7eb"), rgb("#6b7280")),
      ("C1 · Convolution", "6 feature maps · 28 × 28", rgb("#dbeafe"), rgb("#2563eb")),
      ("S2 · Subsampling", "6 feature maps · 14 × 14", rgb("#dcfce7"), rgb("#16a34a")),
      ("C3 · Convolution", "16 feature maps · 10 × 10", rgb("#dbeafe"), rgb("#2563eb")),
      ("S4 · Subsampling", "16 feature maps · 5 × 5", rgb("#dcfce7"), rgb("#16a34a")),
      ("C5 · Conv / FC", "120 units", rgb("#fef3c7"), rgb("#d97706")),
      ("F6 · Fully connected", "84 units", rgb("#fef3c7"), rgb("#d97706")),
      ("Output", "10 classes · Gaussian connections", rgb("#fee2e2"), rgb("#dc2626")),
    )

    for (i, (name, detail, fill-col, stroke-col)) in stages.enumerate() {
      let y = i * 1.5
      rect((0, y), (4.8, y + 0.68), fill: fill-col, stroke: stroke-col + 1pt)
      content((2.4, y + 0.45), text(size: 8pt, weight: "bold")[#name])
      content((2.4, y + 0.2), text(size: 7pt)[#detail])
      if i < stages.len() - 1 {
        line((2.4, y + 0.68), (2.4, y + 1.42), mark: (end: ">"), stroke: rgb("#374151") + 1.6pt)
      }
    }
  })
]

=== AlexNet (Krizhevsky et al., 2012)
8-layer CNN architecture (5 convolutional layers + 3 fully connected layers) utilizing ReLU activations, Max Pooling, and Local Response Normalization (LRN).

#align(center,)[
  #cetz.canvas({
    import cetz.draw: *

    let layers = (
      ("FC 4096", rgb("#dcfce7"), rgb("#16a34a")),
      ("FC 4096", rgb("#dcfce7"), rgb("#16a34a")),
      ("FC 1000", rgb("#dcfce7"), rgb("#16a34a")),
      ("Softmax", rgb("#fee2e2"), rgb("#dc2626")),
    )

    for (i, (name, fill-col, stroke-col)) in layers.enumerate() {
      let y = i * 1.5
      rect((0, y), (3.2, y + 0.68), fill: fill-col, stroke: stroke-col + 1pt)
      content((1.6, y + 0.3), text(size: 8pt, weight: "bold")[#name])
       if i < layers.len() - 1 {
        line((1.6, y + 0.68), (1.6, y + 1.42), mark: (end: ">"), stroke: rgb("#374151") + 1.6pt)
      }
    }
  })
]

#align(center,)[
  #cetz.canvas({
    import cetz.draw: *

    let layers = (
      ("Input", gray.lighten(60%), gray),
      ("11x11 conv, 96", rgb("#fde68a"), rgb("#d97706")),
      ("Pool", rgb("#dbeafe"), rgb("#2563eb")),
      ("5x5 conv, 256", rgb("#fde68a"), rgb("#d97706")),
      ("Pool", rgb("#dbeafe"), rgb("#2563eb")),
      ("3x3 conv, 384", rgb("#fde68a"), rgb("#d97706")),
      ("3x3 conv, 384", rgb("#fde68a"), rgb("#d97706")),
      ("3x3 conv, 256", rgb("#fde68a"), rgb("#d97706")),
      ("Pool", rgb("#dbeafe"), rgb("#2563eb")),
    )

    for (i, (name, fill-col, stroke-col)) in layers.enumerate() {
      let y = i * 1.5
      rect((0, y), (3.2, y + 0.68), fill: fill-col, stroke: stroke-col + 1pt)
      content((1.6, y + 0.3), text(size: 8pt, weight: "bold")[#name])
       if i < layers.len() {
        line((1.6, y + 0.68), (1.6, y + 1.42), mark: (end: ">"), stroke: rgb("#374151") + 1.6pt)
      }
    }
  })
]

=== VGG (Simonyan & Zisserman, 2014)
- *Core design:* Replaces large convolutional filters (such as $11 times 11$ or $5 times 5$ in AlexNet) with stacks of uniform, small $3 times 3$ convolutional filters (e.g., VGG16 and VGG19).
- *Why use smaller filters?*
  - A stack of three $3 times 3$ conv filters has the exact same effective receptive field as a single $7 times 7$ filter.
  - Makes the network deeper with more non-linearities (ReLUs), increasing discriminative power.
  - Requires significantly fewer parameters ($3 times (3^2 C^2) = 27C^2$ vs. $7^2 C^2 = 49C^2$).

=== GoogLeNet / Inception (Szegedy et al., 2015)
- *Inception Module:* Designs a local network topology ("network within a network") combining multi-scale convolutions ($1 times 1$, $3 times 3$, $5 times 5$) and $3 times 3$ max pooling in parallel, concatenating their outputs.
- *Bottleneck Layers:* Uses $1 times 1$ convolutions before expensive $3 times 3$ and $5 times 5$ convolutions to reduce feature channel depth and computational cost.
- *Overall Architecture:*
  - 1 stem network
  - 9 Inception modules stacked sequentially
  - 2 auxiliary classifiers attached to intermediate layers to inject additional gradients during training
  - 1 final classifier output using global average pooling (removing expensive FC layers)

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let box(pos, label, fill-col, stroke-col) = {
      let (x, y) = pos
      rect((x - 1.1, y - 0.35), (x + 1.1, y + 0.35), fill: fill-col, stroke: stroke-col + 0.9pt)
      content((x, y), text(size: 7.5pt, weight: "bold")[#align(center)[#label]])
    }

    // Bottom & Top
    box((3.75, 0), "Previous Layer", rgb("#e0f2fe"), rgb("#0284c7"))
    box((3.75, 3.6), "Filter\nconcatenation", rgb("#e0f2fe"), rgb("#0284c7"))

    // Middle row 1
    box((2.5, 1.2), "1x1\nconvolution", rgb("#fee2e2"), rgb("#dc2626"))
    box((5.0, 1.2), "1x1\nconvolution", rgb("#fee2e2"), rgb("#dc2626"))
    box((7.5, 1.2), "3x3 max\npooling", rgb("#dbeafe"), rgb("#2563eb"))

    // Middle row 2
    box((0.0, 2.4), "1x1\nconvolution", rgb("#fef3c7"), rgb("#d97706"))
    box((2.5, 2.4), "3x3\nconvolution", rgb("#fef3c7"), rgb("#d97706"))
    box((5.0, 2.4), "5x5\nconvolution", rgb("#fef3c7"), rgb("#d97706"))
    box((7.5, 2.4), "1x1\nconvolution", rgb("#fee2e2"), rgb("#dc2626"))

    // Arrows from Previous Layer
    line((3.75, 0.35), (0.0, 2.05), mark: (end: ">"), stroke: 0.8pt)
    line((3.75, 0.35), (2.5, 0.85), mark: (end: ">"), stroke: 0.8pt)
    line((3.75, 0.35), (5.0, 0.85), mark: (end: ">"), stroke: 0.8pt)
    line((3.75, 0.35), (7.5, 0.85), mark: (end: ">"), stroke: 0.8pt)

    // Vertical connections
    line((2.5, 1.55), (2.5, 2.05), mark: (end: ">"), stroke: 0.8pt)
    line((5.0, 1.55), (5.0, 2.05), mark: (end: ">"), stroke: 0.8pt)
    line((7.5, 1.55), (7.5, 2.05), mark: (end: ">"), stroke: 0.8pt)

    // Arrows to Concatenation
    line((0.0, 2.75), (3.4, 3.25), mark: (end: ">"), stroke: 0.8pt)
    line((2.5, 2.75), (3.6, 3.25), mark: (end: ">"), stroke: 0.8pt)
    line((5.0, 2.75), (3.9, 3.25), mark: (end: ">"), stroke: 0.8pt)
    line((7.5, 2.75), (4.1, 3.25), mark: (end: ">"), stroke: 0.8pt)
  })
]

=== ResNet (He et al., 2016)
- *The Degradation Problem:* Simply stacking more layers (e.g., 56-layer vs. 20-layer plain networks) leads to *higher* training error as well as higher test error.
  - *Hypothesis:* This is an optimization problem—deeper models are harder to optimize (e.g., vanishing gradients).
  - *Solution:* Introduce residual connections that allow the gradient to flow directly through the network, mitigating the vanishing gradient problem.
  - *Residual Learning Solution:* Instead of directly fitting a desired underlying mapping $H(x)$, stack layers to fit a residual mapping $F(x) = H(x) - x$, so the original mapping becomes $H(x) = F(x) + x$ via identity skip connections.
- *Architecture Details:*
  - Stacks residual blocks (each standard block contains two $3 times 3$ conv layers).
  - For deeper networks (e.g., ResNet-50+), uses *bottleneck* blocks ($1 times 1 arrow 3 times 3 arrow 1 times 1$ conv) to improve efficiency.
  - Periodically doubles the number of filters and downsamples spatially using stride-2 convolutions (no pooling layers between blocks).
  - Uses an initial conv layer at the beginning and global average pooling - a single FC layer at the end.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    // Residual Block
    content((0, -0.3), text(size: 9pt)[$X$])
    circle((0, 0.1), radius: 0.08, stroke: 1pt)
    line((0, 0.18), (0, 0.7), mark: (end: ">"), stroke: 0.9pt)

    rect((-0.9, 0.7), (0.9, 1.3), fill: rgb("#fef3c7"), stroke: rgb("#d97706") + 0.9pt)
    content((0, 1.0), text(size: 8pt)[conv])
    line((0, 1.3), (0, 1.9), mark: (end: ">"), stroke: 0.9pt)
    content((0.45, 1.6), text(size: 8pt)[relu])

    rect((-0.9, 1.9), (0.9, 2.5), fill: rgb("#fef3c7"), stroke: rgb("#d97706") + 0.9pt)
    content((0, 2.2), text(size: 8pt)[conv])
    line((0, 2.5), (0, 3.0), mark: (end: ">"), stroke: 0.9pt)

    content((-1.3, 1.6), text(size: 8.5pt)[$F(x)$])

    // Addition node
    circle((0, 3.18), radius: 0.16, stroke: 1pt)
    line((-0.1, 3.18), (0.1, 3.18), stroke: 1pt)
    line((0, 3.08), (0, 3.28), stroke: 1pt)

    // Skip connection
    bezier((0.08, 0.1), (0.18, 3.18), (2.0, 0.4), (2.0, 2.8), mark: (end: ">"), stroke: 1pt)
    content((2.1, 1.6), text(size: 8pt)[$X$\ identity])

    // Output
    line((0, 3.34), (0, 4.0), mark: (end: ">"), stroke: 0.9pt)
    content((0.45, 3.65), text(size: 8pt)[relu])
    content((-0.8, 3.25), text(size: 8.5pt)[$F(x) + x$])
  })
]

== Transfer Learning

- Training modern deep CNNs with millions of parameters from scratch requires massive datasets that are rarely available in practice.
- *Standard Practice:* Pretrain a CNN on a very large dataset (e.g., ImageNet: 1.2M images, 1000 classes) and adapt it to a target task.
- *Why it works:*
  - *Earlier layers* learn generic visual features (e.g., edge detectors, Gabor-like filters, color blobs) useful across many tasks.
  - *Later layers* become progressively more specific to the semantic classes of the original dataset.

1. *CNN as a Fixed Feature Extractor:*
    - Remove the final classification layer (e.g., `FC8` in AlexNet).
    - Pass new images through the frozen pretrained network to extract feature vectors (e.g., a 4096-d vector from `FC7`).
    - Train a linear classifier (e.g., Linear SVM or Softmax) on these extracted features for the new task.
2. *CNN Fine-Tuning:*
    - Replace and retrain the classifier head on top of the network for the new classes.
    - Optionally unfreeze and continue backpropagation through some or all earlier layers (typically using a smaller learning rate) to adapt weights to the new domain.

#figure(
  table(
  columns: (auto, auto, auto),
  inset: 8pt,
  stroke: none,
  align: horizon,
gutter: 0.1pt,
  fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { white },
  table.hline(stroke: 0.05em + palettes.light.def),
  [*Dataset \ Size*], [*Similarity to the \ Original Dataset*], [*Recommended Strategy*],
  table.hline(stroke: 0.05em + palettes.light.def),
  [Small], [Similar], [Train a linear classifier on CNN features extracted from *higher* layers (fixed feature extractor).],
  [Large], [Similar], [*Fine-tune* the pretrained CNN (higher layers or full network).],
  [Small], [Very different], [Train a linear classifier on CNN features extracted from *lower* layers (since higher layers are too task-specific).],
  [Large], [Very different], [*Train CNN from scratch* or *fine-tune* the entire network (pretrained weights still provide good initialization).],
  table.hline(stroke: 0.05em + palettes.light.def)
  ),
  caption: [Recommended transfer-learning strategies by dataset size and similarity to the original dataset.]
)