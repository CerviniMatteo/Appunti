#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": *

// Shared palette for all diagrams
#let col-purple      = rgb("#6B3FA0")
#let col-purple-mid  = rgb("#9B72CF")
#let col-purple-pale = rgb("#EFE9F7")
#let col-green       = rgb("#2D6A4F")
#let col-green-mid   = rgb("#52B788")
#let col-green-pale  = rgb("#E8F5EE")
#let col-dark        = rgb("#1B4332")
#let col-accent      = rgb("#D65A31")
#let col-amber       = rgb("#D97706")
#let col-slate       = rgb("#334155")
#let col-gray-light  = rgb("#F1F5F9")

= Encoder and Decoder

== Introduction

In computer science and machine learning, the terms *encoder* and *decoder* identify two components that perform complementary operations on data representations.

#definition[Encoder][
An *encoder* receives an input datum and transforms it into an internal representation, generally more compact or better suited to be processed by other components of the system. 

The result of the encoding process is often referred to as an *encoded representation* or *latent representation*.
]

#definition[Decoder][
A *decoder*, on the other hand, takes an internal representation and transforms it into an interpretable output, either reconstructing the original information or generating a new result from it.]

#definition[Latent space][
The *latent space* is the lower-dimensional mathematical space (typically $RR^d$) in which the encoder maps input data, organizing essential features so that similar inputs lie close to one another.
]

#definition[Latent representation][
A *latent representation* (or *code*) is a specific vector or tensor within the latent space that encodes the essential information of a given input datum.
]

The fundamental idea is therefore to separate two operations:

- *Encoding*: transforming data into an internal representation.
- *Decoding*: transforming the internal representation into interpretable data.

#figure(
  canvas({
    import draw: *

    // Light system background
    rect((-0.4, -0.7), (14.4, 2.3), radius: 0.25, fill: col-gray-light, stroke: (paint: rgb("#CBD5E1"), dash: "dashed"))
    content((7.0, 2.0), text(size: 8.5pt, fill: col-slate, weight: "bold")[ENCODER–DECODER PIPELINE])

    // Input
    rect((0, 0), (2.2, 1.5), radius: 0.15, fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1.2pt))
    content((1.1, 1.0), text(fill: col-purple, weight: "bold")[Input])
    content((1.1, 0.45), text(fill: col-slate)[$x in RR^n$])

    line((2.25, 0.75), (3.1, 0.75), stroke: (paint: col-slate, thickness: 1.3pt), mark: (end: ">", fill: col-slate))

    // Encoder (compressing trapezoid)
    line((3.2, -0.15), (6.0, 0.25), (6.0, 1.25), (3.2, 1.65), close: true,
      fill: col-purple, stroke: (paint: col-purple, thickness: 1.2pt))
    content((4.55, 1.0), text(fill: white, weight: "bold")[Encoder])
    content((4.55, 0.45), text(fill: white, size: 9pt)[$h = f(x)$])

    line((6.05, 0.75), (6.6, 0.75), stroke: (paint: col-slate, thickness: 1.3pt), mark: (end: ">", fill: col-slate))

    // Latent space / Code
    rect((6.7, 0.2), (7.9, 1.3), radius: 0.15, fill: col-accent, stroke: (paint: col-accent, thickness: 1.2pt))
    content((7.3, 0.92), text(fill: white, size: 8pt, weight: "bold")[Code])
    content((7.3, 0.48), text(fill: white)[$h$ / $z$])

    line((7.95, 0.75), (8.5, 0.75), stroke: (paint: col-slate, thickness: 1.3pt), mark: (end: ">", fill: col-slate))

    // Decoder (expanding trapezoid)
    line((8.6, 0.25), (11.4, -0.15), (11.4, 1.65), (8.6, 1.25), close: true,
      fill: col-green, stroke: (paint: col-dark, thickness: 1.2pt))
    content((10.05, 1.0), text(fill: white, weight: "bold")[Decoder])
    content((10.05, 0.45), text(fill: white, size: 9pt)[$hat(x) = g(h)$])

    line((11.45, 0.75), (12.0, 0.75), stroke: (paint: col-slate, thickness: 1.3pt), mark: (end: ">", fill: col-slate))

    // Output
    rect((12.05, 0), (14.0, 1.5), radius: 0.15, fill: col-green-pale, stroke: (paint: col-green, thickness: 1.2pt))
    content((13.025, 1.0), text(fill: col-dark, weight: "bold")[Output])
    content((13.025, 0.45), text(fill: col-slate)[$hat(x)$])

    // Bottom labels
    content((4.55, -0.45), text(size: 7.5pt, fill: col-purple)[Compression / Extraction])
    content((7.3, -0.45), text(size: 7.5pt, fill: col-accent)[Latent space])
    content((10.05, -0.45), text(size: 7.5pt, fill: col-dark)[Reconstruction / Generation])
  }),
  caption: [Conceptual and architectural diagram of an Encoder–Decoder system.]
)

These components are used in numerous domains, including:

- Data compression and decompression.
- Image processing.
- Neural networks and deep learning.
- Natural Language Processing (NLP).
- Transmission and communication systems.

#remark[The terms *encoding* and *embedding* are often used interchangeably, they refer to distinct concepts regarding how data is represented:
]
- *Encoding* is the general process of converting data into a different format (usually via fixed rules or compression). It does not necessarily capture meaning or relationships between items. A classic example is *one-hot encoding*, where `cat`, `dog`, and `banana` are mapped to sparse, orthogonal vectors (`[1, 0, 0]`, `[0, 1, 0]`, `[0, 0, 1]`) that are all equally distant from one another.
- *Embedding* is a specialized, *learned* representation that maps data into a dense, continuous vector space (such as the latent space $z$). Through training, the model captures *semantic relationships*, placing similar concepts close together—for example, `cat` and `dog` end up near each other, while `banana` is placed far away.

In short, when an *encoder* processes an input $x$ through $z = f(x)$, it performs *encoding*; the resulting compact vector $z$—if trained to preserve semantic structure—is an *embedding* of $x$.

#align(center,
table(
  columns: 3,
  align: (left, left, left),
  stroke: none,
  table.hline(stroke: 1pt + palettes.light.def),
  [*Feature*], [*Encoding*], [*Embedding*],
  table.hline(stroke: 1pt + palettes.light.def),
  [Goal], [Format conversion / compression], [Capture semantic meaning & relations],
  [How it is built], [Fixed rules or mathematical mapping], [Learned via neural network training],
  [Vector type], [Often sparse and high-dimensional], [Dense, continuous, and compact],
  [Similarity], [Not preserved], [Similar items lie close in space],
  [Examples], [One-hot, ASCII, UTF-8, Base64], [Word2Vec, BERT, AE latent space],
  table.hline(stroke: 1pt + palettes.light.def)
)
)

== Encoder

An *encoder* is a system that transforms input information into a different representation, called an *encoded representation* or *latent representation*.

Denoting the original datum by $x$, the encoder applies a function $f$:

$ z = f(x) $

where:

- $x$ represents the input data.
- $f$ represents the encoding function.
- $z$ represents the encoded representation.

The representation $z$ can be more compact than the original datum or have a different structure designed to simplify subsequent operations.

For example, an RGB image of size $256 times 256$ contains:

$ 256 times 256 times 3 = 196608 $

numerical values.

An encoder might transform this image into a representation composed of 512 values. In this way, the system tries to preserve the most relevant information for the task at hand.

It is important to emphasize that the encoded representation does not necessarily have to preserve all information from the input. In many cases, the goal is to extract only the useful features.

=== Encoder in Neural Networks

In deep learning, an encoder is generally composed of a sequence of layers that progressively process the input data. Each layer extracts features at a different level of abstraction.

In the case of images, for example:

- The first layers can detect edges, lines, and intensity variations.
- The intermediate layers can detect textures, shapes, and parts of objects.
- The deepest layers can represent semantic characteristics, such as objects or categories.

#figure(
  canvas({
    import draw: *

    // Helper for 3D blocks (feature map stack)
    let fstack(x, y, w, h, d, n, fill-c, stroke-c) = {
      for i in range(n) {
        let off = (n - 1 - i) * d
        rect((x + off, y + off), (x + w + off, y + h + off), fill: fill-c, stroke: (paint: stroke-c, thickness: 0.9pt))
      }
    }

    // Input RGB (3 channels)
    fstack(-2.5, 0, 1.8, 2.2, 0.14, 3, col-purple-pale, col-purple)
    content((-1.5, -0.35), text(size: 8pt, weight: "bold", fill: col-purple)[Input RGB])
    content((-1.5, -0.68), text(size: 7.2pt, fill: col-slate)[256×256×3])

    line((-0.25, 1.1), (1.3, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((0.5, 1.45), text(size: 6.5pt, fill: col-purple)[Conv + Pool])

    // Feature Map 1 (64 channels)
    fstack(1.5, 0.25, 1.4, 1.7, 0.10, 4, rgb("#DDD0F2"), col-purple)
    content((2.4, -0.35), text(size: 8pt, weight: "bold", fill: col-purple)[Layer 1])
    content((2.35, -0.68), text(size: 7.2pt, fill: col-slate)[128×128×64])

    line((3.4, 1.1), (4.8, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((4.1, 1.45), text(size: 6.5pt, fill: col-purple)[Conv + Pool])

    // Feature Map 2 (128 channels)
    fstack(5, 0.5, 1.05, 1.2, 0.08, 5, col-purple-mid, col-purple)
    content((5.7, -0.35), text(size: 8pt, weight: "bold", fill: col-purple)[Layer 2])
    content((5.7, -0.68), text(size: 7.2pt, fill: col-slate)[64×64×128])

    line((6.6, 1.1), (8, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((7.3, 1.45), text(size: 6.5pt, fill: col-purple)[Conv + Pool])

    // Feature Map 3 (512 channels)
    fstack(8.2, 0.72, 0.65, 0.76, 0.06, 6, col-purple, col-dark)
    content((8.8, -0.35), text(size: 8pt, weight: "bold", fill: col-purple)[Layer 4])
    content((8.8, -0.68), text(size: 7.2pt, fill: col-slate)[16×16×512])

    line((9.4, 1.1), (10.6, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((10, 1.45), text(size: 6.5pt, fill: col-accent)[Flatten/FC])

    // Latent vector
    rect((10.85, 0.35), (11.5, 1.85), radius: 0.1, fill: col-accent, stroke: (paint: col-accent, thickness: 1.2pt))
    for i in range(5) {
      circle((11.175, 0.55 + i * 0.27), radius: 0.07, fill: white)
    }
    content((11.175, -0.35), text(size: 8pt, weight: "bold", fill: col-accent)[Latent $z$])
    content((11.175, -0.68), text(size: 7.2pt, fill: col-slate)[$in RR^(512)$])
  }),
  caption: [Hierarchical feature extraction in the encoder: spatial resolution decreases while channel depth increases.]
)

=== Downsampling and Dimensionality

In many architectures, especially those dedicated to computer vision, the encoder progressively reduces the spatial dimensions of the representation.

For example, a CNN might transform an image through the following levels:
#align(center,
  table(
    columns: 3,
    stroke:none,
    table.hline(stroke: 1pt + palettes.light.def),
    [*Level*], [*Spatial dimensions*], [*Channels*],
    table.hline(stroke: 1pt + palettes.light.def),
    [Input], [$256 times 256$], [3],
    [Layer 1], [$128 times 128$], [64],
    [Layer 2], [$64 times 64$], [128],
    [Layer 3], [$32 times 32$], [256],
    [Layer 4], [$16 times 16$], [512],
    table.hline(stroke: 1pt + palettes.light.def)
  )
)

The spatial resolution decreases, while the number of channels increases. This process makes it possible to obtain a representation containing increasingly abstract and contextualized information.

Resolution reduction can be achieved using:

- Convolutions with stride greater than 1.
- Pooling, such as Max Pooling and Average Pooling.

== Decoder
A *decoder* is a component that takes an encoded representation and transforms it into an interpretable result.

Denoting the encoded representation by $z$, the decoder applies a function $g$:

$ hat(x) = g(z) $

where:

- $z$ is the encoded representation.
- $g$ is the decoding function.
- $hat(x)$ is the result produced by the decoder.

The result does not necessarily have to match the original datum. Depending on the application, it can be a reconstruction, a classification, a sequence of text, or a new image.

=== Decoder in Neural Networks

In neural networks, the decoder is often composed of a sequence of layers that transform a compact representation into a progressively more detailed one.

In computer vision, a decoder can progressively increase the spatial resolution of the feature maps.

#figure(
  canvas({
    import draw: *

    let fstack(x, y, w, h, d, n, fill-c, stroke-c) = {
      for i in range(n) {
        let off = (n - 1 - i) * d
        rect((x + off, y + off), (x + w + off, y + h + off), fill: fill-c, stroke: (paint: stroke-c, thickness: 0.9pt))
      }
    }

    // Latent vector
    rect((-1, 0.35), (-0.65, 1.85), radius: 0.1, fill: col-accent, stroke: (paint: col-accent, thickness: 1.2pt))
    for i in range(5) {
      circle((-0.825, 0.55 + i * 0.27), radius: 0.07, fill: white)
    }
    content((-0.825, -0.35), text(size: 8pt, weight: "bold", fill: col-accent)[Latent $z$])
    content((-0.825, -0.68), text(size: 7.2pt, fill: col-slate)[$in RR^(512)$])

    line((-0.4, 1.1), (0.6, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((0.1, 1.45), text(size: 6.5pt, fill: col-dark)[Reshape])

    // 16x16
    fstack(0.8, 0.72, 0.65, 0.76, 0.06, 6, col-dark, col-dark)
    content((1.15, -0.35), text(size: 8pt, weight: "bold", fill: col-dark)[Up 1])
    content((1.15, -0.68), text(size: 7.2pt, fill: col-slate)[16×16×512])

    line((2, 1.1), (3.4, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((2.7, 1.45), text(size: 6.5pt, fill: col-dark)[Transp. Conv])

    // 64x64
    fstack(3.6, 0.5, 1.05, 1.2, 0.08, 5, col-green, col-dark)
    content((4.2, -0.35), text(size: 8pt, weight: "bold", fill: col-dark)[Up 2])
    content((4.2, -0.68), text(size: 7.2pt, fill: col-slate)[64×64×128])

    line((5.2, 1.1), (6.6, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((5.85, 1.45), text(size: 6.5pt, fill: col-dark)[Transp. Conv])

    // 128x128
    fstack(6.75, 0.25, 1.4, 1.7, 0.10, 4, col-green-mid, col-dark)
    content((7.5, -0.35), text(size: 8pt, weight: "bold", fill: col-dark)[Up 3])
    content((7.5, -0.68), text(size: 7.2pt, fill: col-slate)[128×128×64])

    line((8.65, 1.1), (9.75, 1.1), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((9.2, 1.45), text(size: 6.5pt, fill: col-dark)[Upsample])

    // Output 256x256
    fstack(9.9, 0, 1.8, 2.2, 0.14, 3, col-green-pale, col-dark)
    content((10.55, -0.35), text(size: 8pt, weight: "bold", fill: col-dark)[Output $hat(x)$])
    content((10.55, -0.68), text(size: 7.2pt, fill: col-slate)[256×256×3])
  }),
  caption: [Progressive increase in spatial resolution in the decoder (upsampling).]
)

Various techniques can be used to increase spatial resolution:

- Transposed Convolution.
- Upsampling followed by convolutions.
- Interpolation, such as bilinear or nearest neighbor.

#definition[Transposed Convolution][
A *Transposed Convolution* (sometimes improperly called *deconvolution*) is a learnable convolutional operation used in CNN decoders to increase the spatial dimensions of feature maps through appropriate parameters.
]

Unlike a standard convolution with stride greater than 1, which reduces spatial dimensions, a transposed convolution allows expanding them. It is important to clarify that it is not the mathematical inverse of a convolution: rather, it is a learnable layer that makes it possible to generate higher-resolution feature maps.

== Encoder–Decoder Architectures

One of the most important applications consists of combining an encoder and a decoder within the same architecture.

In this case, the system:

1. Receives an input datum.
2. Processes it through the encoder.
3. Produces an intermediate representation.
4. Uses the decoder to generate the final result.

The encoder and decoder can be designed with different architectures. Their structure depends on the type of data and the desired output.

=== Autoencoders

#definition[Autoencoder][
An *Autoencoder* is a neural network trained to attempt to copy its input to its output. It consists of two parts:
- *Encoder* $f(dot)$: maps the input $x$ to a hidden representation (*the code* or *latent representation*):$ h = f(x) $
- *Decoder* $g(dot)$: maps the hidden representation $h$ to the reconstruction $ r = g(h) = g(f(x)) $
]

Its origins go back to the pioneering work of LeCun (1987), Bourlard and Kamp (1988), and Hinton and Zemel (1994). We do not really care about obtaining an exact copy of the input: the interesting case occurs when the network is *not able to copy exactly* but strives to do so, forcing the autoencoder to select which aspects to preserve and thus learn useful properties of the data.

#figure(
  canvas({
    import draw: *

    // Translucent encoder and decoder trapezoids
    line((0.5, -0.3), (4.6, 0.7), (4.6, 3.3), (0.5, 4.3), close: true,
      fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1.2pt))
    content((2.4, 4.15), text(fill: col-purple, weight: "bold", size: 9.5pt)[Encoder $f(x)$])

    line((6.4, 0.7), (10.5, -0.3), (10.5, 4.3), (6.4, 3.3), close: true,
      fill: col-green-pale, stroke: (paint: col-dark, thickness: 1.2pt))
    content((8.6, 4.15), text(fill: col-dark, weight: "bold", size: 9.5pt)[Decoder $g(h)$])

    // Neuron coordinates
    let xs = (1.1, 3.1, 5.5, 7.9, 9.9)
    let ys-in  = (0.4, 1.2, 2.0, 2.8, 3.6)
    let ys-h1  = (1.0, 2.0, 3.0)
    let ys-lat = (1.5, 2.5)
    let ys-h2  = (1.0, 2.0, 3.0)
    let ys-out = (0.4, 1.2, 2.0, 2.8, 3.6)

    // Encoder connections
    for y1 in ys-in {
      for y2 in ys-h1 {
        line((xs.at(0), y1), (xs.at(1), y2), stroke: (paint: rgb("#9B72CF"), thickness: 0.6pt))
      }
    }
    for y1 in ys-h1 {
      for y2 in ys-lat {
        line((xs.at(1), y1), (xs.at(2), y2), stroke: (paint: rgb("#9B72CF"), thickness: 0.6pt))
      }
    }
    // Decoder connections
    for y1 in ys-lat {
      for y2 in ys-h2 {
        line((xs.at(2), y1), (xs.at(3), y2), stroke: (paint: rgb("#52B788"), thickness: 0.6pt))
      }
    }
    for y1 in ys-h2 {
      for y2 in ys-out {
        line((xs.at(3), y1), (xs.at(4), y2), stroke: (paint: rgb("#52B788"), thickness: 0.6pt))
      }
    }

    // Draw nodes
    for y in ys-in  { circle((xs.at(0), y), radius: 0.22, fill: col-purple-mid, stroke: (paint: col-purple, thickness: 1pt)) }
    for y in ys-h1  { circle((xs.at(1), y), radius: 0.22, fill: col-purple, stroke: (paint: col-purple, thickness: 1pt)) }
    for y in ys-lat { circle((xs.at(2), y), radius: 0.24, fill: col-accent, stroke: (paint: col-accent, thickness: 1.2pt)) }
    for y in ys-h2  { circle((xs.at(3), y), radius: 0.22, fill: col-green, stroke: (paint: col-dark, thickness: 1pt)) }
    for y in ys-out { circle((xs.at(4), y), radius: 0.22, fill: col-green-mid, stroke: (paint: col-dark, thickness: 1pt)) }

    // Input, latent, output labels
    content((0.0, 2.0), text(weight: "bold", fill: col-purple)[$x$])
    content((1.1, -0.65), text(size: 7.5pt, fill: col-slate)[Input Data])
    content((5.5, 2.98), text(size: 8pt, weight: "bold", fill: col-accent)[$h_1, h_2$])
    content((5.5, 0.25), text(size: 8pt, weight: "bold", fill: col-accent)[Latent Space])
    content((11.0, 2.0), text(weight: "bold", fill: col-dark)[$r = hat(x)$])
    content((9.9, -0.65), text(size: 7.5pt, fill: col-slate)[Reconstruction])

    // Loss Function box and feedback loop
    rect((3.1, -1.85), (7.9, -1.05), radius: 0.15, fill: col-gray-light, stroke: (paint: col-slate, thickness: 1.1pt))
    content((5.5, -1.32), text(size: 8.5pt, weight: "bold", fill: col-slate)[Loss Function])
    content((5.5, -1.63), text(size: 7.5pt, fill: col-slate)[$L(x, g(f(x)))$ — Reconstruction Error])

    line((10.5, 1.3), (10.5, -1.45), (7.95, -1.45), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((9.3, -1.18), text(size: 7pt, fill: col-slate)[Feedback])

    line((3.05, -1.45), (0.5, -1.45), (0.5, 1.3), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((1.7, -1.18), text(size: 7pt, fill: col-slate)[Weights adjustment])
  }),
  caption: [Complete architecture of an Autoencoder with latent space (bottleneck) and reconstruction error backpropagation loop.]
)

=== Undercomplete Autoencoders and Connection to PCA

*Undercomplete Autoencoders* are the simplest form of autoencoders: they constrain the code $h$ to have a *smaller dimension* than the input $x$. 

Training minimizes a loss function:

$ L(x, g(f(x))) $

A typical example of loss is the Mean Squared Error (MSE):

$ L(x, hat(x)) = 1/N sum_(i=1)^N (x_i - hat(x)_i)^2 $

A very important special case occurs when:

- The functions $f$ and $g$ are *linear*.
- The loss function $L$ is the *Mean Squared Error (MSE)*.

#note[Under these conditions, an Undercomplete Autoencoder reduces exactly to *Principal Component Analysis (PCA)*]

*Caution on nonlinear capacity*: if the encoder and decoder are nonlinear and have too much capacity, even a one-dimensional latent space ($h in RR$) suffices for perfect reconstruction: given data $x_1, x_2, dots, x_n$, the encoder could simply map $x_i mapsto i$ and the decoder $i mapsto x_i$, learning trivial memorization instead of useful features.

==== Regularized Autoencoders

To prevent trivial copying without necessarily keeping the encoder and decoder shallow or using a small code size, *Regularized Autoencoders* are used. These add a regularization term to the loss that encourages the model to have other properties:

- *Sparsity* of the representation (*Sparse Autoencoder*).
- *Robustness to noise* or to missing inputs (*Denoising Autoencoder*).
- *Smallness of the derivative* of the representation with respect to the input.

==== Sparse Autoencoders
#definition[Sparse Autoencoder][A *Sparse Autoencoders* constrain the hidden representation $h$ to have sparsity by adding a penalty $Omega(h)$ to the loss function:

$ L_R (x, g(f(x))) + Omega(h) $
]

An autoencoder regularized to be sparse must respond to statistical features of the dataset rather than acting as an identity function. From a probabilistic view, given a probabilistic model $p(h, x)$, regularizing $h$ corresponds to:

$ log p_"MODEL" (x) = log sum_h p_"MODEL" (h, x) $

==== Denoising Autoencoders (DAE)
#definition[Denoising Autoencoder][
A *Denoising Autoencoder* (DAE) is a type of autoencoder trained to
  reconstruct the original input from a corrupted version of it. 
 
 A DAE discourage the network from simply learning $g(f(x))$ as an identity function by corrupting the input with noise before passing it to the encoder:

$ tilde(x) = x + "noise" $

The goal is to learn a representation that is robust to noise and captures the essential structure of the data, reconstructing the *original clean* datum $x$ from its corrupted version $tilde(x)$ by minimizing:

$ L(x, r) = L(x, g(f(tilde(x)))) $
]

The DAE must therefore undo this corruption rather than simply copying its input.

#figure(
  canvas({
    import draw: *

    rect((0, 0.35), (1.7, 1.55), radius: 0.12, fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1pt))
    content((0.85, 1.15), text(size: 8pt, weight: "bold", fill: col-purple)[Input $x$])
    content((0.85, 0.7), text(size: 7pt, fill: col-slate)[(clean)])

    line((1.75, 0.95), (2.4, 0.95), stroke: (paint: col-amber, thickness: 1.1pt), mark: (end: ">", fill: col-amber))
    content((2.08, 1.3), text(size: 7pt, fill: col-amber, weight: "bold")[ noise])

    rect((2.45, 0.35), (4.05, 1.55), radius: 0.12, fill: rgb("#FEF3C7"), stroke: (paint: col-amber, thickness: 1pt))
    content((3.25, 1.15), text(size: 8pt, weight: "bold", fill: col-amber)[$tilde(x)$])
    content((3.25, 0.7), text(size: 7pt, fill: col-slate)[(corrupted)])

    line((4.1, 0.95), (4.7, 0.95), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))

    rect((4.75, 0.35), (6.3, 1.55), radius: 0.12, fill: col-purple, stroke: (paint: col-purple, thickness: 1pt))
    content((5.525, 1.15), text(size: 8pt, weight: "bold", fill: white)[Encoder])
    content((5.525, 0.7), text(size: 7pt, fill: white)[$h = f(tilde(x))$])

    line((6.35, 0.95), (6.95, 0.95), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))

    rect((7.0, 0.35), (8.55, 1.55), radius: 0.12, fill: col-green, stroke: (paint: col-dark, thickness: 1pt))
    content((7.775, 1.15), text(size: 8pt, weight: "bold", fill: white)[Decoder])
    content((7.775, 0.7), text(size: 7pt, fill: white)[$r = g(h)$])

    line((8.6, 0.95), (9.2, 0.95), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))

    rect((9.25, 0.35), (10.95, 1.55), radius: 0.12, fill: col-green-pale, stroke: (paint: col-dark, thickness: 1pt))
    content((10.1, 1.15), text(size: 8pt, weight: "bold", fill: col-dark)[Output $r$])
    content((10.1, 0.7), text(size: 7pt, fill: col-slate)[(denoised)])

    // Loss comparison between clean x and denoised r
    line((0.85, 0.3), (0.85, -0.55), (4.45, -0.55), stroke: (paint: col-slate, thickness: 1pt, dash: "dashed"))
    line((10.1, 0.3), (10.1, -0.55), (6.55, -0.55), stroke: (paint: col-slate, thickness: 1pt, dash: "dashed"))
    rect((4.45, -0.9), (6.55, -0.2), radius: 0.12, fill: col-gray-light, stroke: (paint: col-slate, thickness: 1pt))
    content((5.5, -0.55), text(size: 7.5pt, weight: "bold", fill: col-slate)[$L(x, g(f(tilde(x))))$])
  }),
  caption: [Diagram of a Denoising Autoencoder: the loss is computed by comparing the reconstruction $r$ against the clean input $x$.]
)

==== Stacked Autoencoders
#definition[Stacked Autoencoder][
A *Stacked Autoencoder* is a neural network architecture composed of multiple layers of autoencoders, where the hidden representation of one autoencoder is used as the input for the next. This stacking allows the model to learn hierarchical features and representations of the input data.
]

The main difference compared to *Feed Forward Neural Networks (FFNN)* consists in which layer is given as input to the next stacked model: in a multi-layer feedforward neural network the output of each layer is given as input to the next one, while stacked autoencoders pass the *hidden layer* ($h_1$) as input.

#figure(
  canvas({
    import draw: *

    // Helper mini-AE
    let ys5 = (0.2, 0.65, 1.1, 1.55, 2.0)
    let ys3 = (0.65, 1.1, 1.55)
    let ys2 = (0.88, 1.32)

    // --- (a) Separate view ---
    content((2.6, 2.55), text(size: 8.5pt, weight: "bold", fill: col-slate)[(a) Separate view (Pre-training)])

    // AE 1
    for y1 in ys5 { for y2 in ys3 { line((0, y1), (1.2, y2), stroke: (paint: col-purple-mid, thickness: 0.5pt)) } }
    for y1 in ys3 { for y2 in ys5 { line((1.2, y1), (2.4, y2), stroke: (paint: col-green-mid, thickness: 0.5pt)) } }
    for y in ys5 { circle((0, y), radius: 0.13, fill: col-purple-pale, stroke: col-purple) }
    for y in ys3 { circle((1.2, y), radius: 0.13, fill: col-green-pale, stroke: col-dark) }
    for y in ys5 { circle((2.4, y), radius: 0.13, fill: col-purple-pale, stroke: col-purple) }
    content((0, -0.2), text(size: 7.5pt)[$x$])
    content((1.2, -0.2), text(size: 7.5pt)[$h_1$])
    content((2.4, -0.2), text(size: 7.5pt)[$hat(x)$])

    // AE 2
    for y1 in ys3 { for y2 in ys2 { line((3.3, y1), (4.4, y2), stroke: (paint: col-purple-mid, thickness: 0.5pt)) } }
    for y1 in ys2 { for y2 in ys3 { line((4.4, y1), (5.5, y2), stroke: (paint: col-green-mid, thickness: 0.5pt)) } }
    for y in ys3 { circle((3.3, y), radius: 0.13, fill: col-green-pale, stroke: col-dark) }
    for y in ys2 { circle((4.4, y), radius: 0.13, fill: col-accent, stroke: col-accent) }
    for y in ys3 { circle((5.5, y), radius: 0.13, fill: col-green-pale, stroke: col-dark) }
    content((3.3, -0.2), text(size: 7.5pt)[$h_1$])
    content((4.4, -0.2), text(size: 7.5pt)[$h_2$])
    content((5.5, -0.2), text(size: 7.5pt)[$hat(h)_1$])

    // --- (b) Joint view ---
    content((9.4, 2.55), text(size: 8.5pt, weight: "bold", fill: col-slate)[(b) Joint view])

    let jx = (7.2, 8.3, 9.4, 10.5, 11.6)
    for y1 in ys5 { for y2 in ys3 { line((jx.at(0), y1), (jx.at(1), y2), stroke: (paint: col-purple-mid, thickness: 0.5pt)) } }
    for y1 in ys3 { for y2 in ys2 { line((jx.at(1), y1), (jx.at(2), y2), stroke: (paint: col-purple-mid, thickness: 0.5pt)) } }
    for y1 in ys2 { for y2 in ys3 { line((jx.at(2), y1), (jx.at(3), y2), stroke: (paint: col-green-mid, thickness: 0.5pt)) } }
    for y1 in ys3 { for y2 in ys5 { line((jx.at(3), y1), (jx.at(4), y2), stroke: (paint: col-green-mid, thickness: 0.5pt)) } }

    for y in ys5 { circle((jx.at(0), y), radius: 0.13, fill: col-purple-pale, stroke: col-purple) }
    for y in ys3 { circle((jx.at(1), y), radius: 0.13, fill: col-green-pale, stroke: col-dark) }
    for y in ys2 { circle((jx.at(2), y), radius: 0.13, fill: col-accent, stroke: col-accent) }
    for y in ys3 { circle((jx.at(3), y), radius: 0.13, fill: col-green-pale, stroke: col-dark) }
    for y in ys5 { circle((jx.at(4), y), radius: 0.13, fill: col-purple-pale, stroke: col-purple) }

    content((jx.at(0), -0.2), text(size: 7.5pt)[$x$])
    content((jx.at(1), -0.2), text(size: 7.5pt)[$h_1$])
    content((jx.at(2), -0.2), text(size: 7.5pt)[$h_2$])
    content((jx.at(3), -0.2), text(size: 7.5pt)[$hat(h)_1$])
    content((jx.at(4), -0.2), text(size: 7.5pt)[$hat(x)$])
  }),
  caption: [Stacked Autoencoder: (a) separate training of individual layers; (b) resulting joint view.]
)

==== Variational Autoencoders (VAE)
#definition[Variational Autoencoder][
*Variational Autoencoders (VAE)* extend classical autoencoders in a probabilistic and generative direction: instead of mapping the input to a single point in the latent space, the encoder produces the parameters of a *latent distribution*:
- Mean $mu$
- Standard deviation $sigma$.

A latent vector $z$ is sampled from this distribution, and the decoder transforms it into new data $hat(x)$ having the *same distribution* as the input data.

The loss function combines two terms:

$ cal(L)_"VAE" = underbrace("Reconstruction Error", "Fidelity") + underbrace("KL Divergence", "Distribution regularization") $
]

#figure(
  canvas({
    import draw: *

    // Encoder
    line((0.5, 0.2), (3.6, 1.0), (3.6, 3.0), (0.5, 3.8), close: true,
      fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1.2pt))
    content((2.0, 3.65), text(fill: col-purple, weight: "bold", size: 9pt)[Encoder])
    content((0.0, 2.0), text(weight: "bold", fill: col-purple)[$x$])

    let e-in = (0.7, 1.35, 2.0, 2.65, 3.3)
    let e-h  = (1.3, 2.0, 2.7)
    for y1 in e-in { for y2 in e-h { line((0.95, y1), (2.9, y2), stroke: (paint: col-purple-mid, thickness: 0.55pt)) } }
    for y in e-in { circle((0.95, y), radius: 0.16, fill: col-purple-mid, stroke: col-purple) }
    for y in e-h  { circle((2.9, y), radius: 0.16, fill: col-purple, stroke: col-purple) }

    // Latent distribution (mu, sigma)
    content((5.2, 3.45), text(size: 7.5pt, weight: "bold", fill: col-slate)[Latent Distribution])
    line((3.65, 2.3), (4.5, 2.7), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))
    line((3.65, 1.7), (4.5, 1.3), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))

    rect((4.55, 2.25), (5.85, 3.1), radius: 0.12, fill: rgb("#0EA5E9"), stroke: (paint: rgb("#0369A1"), thickness: 1pt))
    content((5.2, 2.78), text(fill: white, weight: "bold", size: 10pt)[$mu$])
    content((5.2, 2.42), text(fill: white, size: 6.8pt)[mean])

    rect((4.55, 0.9), (5.85, 1.75), radius: 0.12, fill: rgb("#0EA5E9"), stroke: (paint: rgb("#0369A1"), thickness: 1pt))
    content((5.2, 1.43), text(fill: white, weight: "bold", size: 10pt)[$sigma$])
    content((5.2, 1.07), text(fill: white, size: 6.8pt)[std. dev.])

    // Sampling z
    line((5.9, 2.67), (6.6, 2.15), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))
    line((5.9, 1.32), (6.6, 1.85), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))

    rect((6.65, 1.45), (7.55, 2.55), radius: 0.12, fill: col-accent, stroke: (paint: col-accent, thickness: 1.1pt))
    content((7.1, 2.0), text(fill: white, weight: "bold", size: 11pt)[$z$])
    content((7.1, 2.95), text(size: 6.8pt, fill: col-accent, weight: "bold")[Sampled])
    content((7.1, 2.72), text(size: 6.8pt, fill: col-accent)[$z ~ cal(N)(mu, sigma^2)$])

    line((7.6, 2.0), (8.35, 2.0), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))

    // Decoder
    line((8.4, 1.0), (11.5, 0.2), (11.5, 3.8), (8.4, 3.0), close: true,
      fill: col-green-pale, stroke: (paint: col-dark, thickness: 1.2pt))
    content((10.0, 3.65), text(fill: col-dark, weight: "bold", size: 9pt)[Decoder])
    content((12.0, 2.0), text(weight: "bold", fill: col-dark)[$hat(x)$])

    for y1 in e-h { for y2 in e-in { line((9.1, y1), (11.05, y2), stroke: (paint: col-green-mid, thickness: 0.55pt)) } }
    for y in e-h  { circle((9.1, y), radius: 0.16, fill: col-green, stroke: col-dark) }
    for y in e-in { circle((11.05, y), radius: 0.16, fill: col-green-mid, stroke: col-dark) }

    // Loss Function
    rect((3.1, -1.25), (8.9, -0.35), radius: 0.15, fill: col-gray-light, stroke: (paint: col-slate, thickness: 1.1pt))
    content((6.0, -0.62), text(size: 8.5pt, weight: "bold", fill: col-slate)[Loss Function])
    content((6.0, -0.97), text(size: 7.5pt, fill: col-accent)[Reconstruction Error + KL Divergence])

    line((11.5, 1.2), (11.5, -0.8), (8.95, -0.8), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((10.2, -0.52), text(size: 7pt, fill: col-slate)[Feedback])

    line((3.05, -0.8), (0.5, -0.8), (0.5, 1.2), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))
    content((1.7, -0.52), text(size: 7pt, fill: col-slate)[Weights adjustment])
  }),
  caption: [Architecture of a Variational Autoencoder (VAE): estimation of $(mu, sigma)$ parameters, latent sampling $z$, and KL-divergence regularized loss.]
)

=== U-Net

Another very important architecture based on the Encoder–Decoder paradigm is *U-Net*, used primarily for image segmentation.

Its main characteristic is the presence of *skip connections* between the encoder layers and the corresponding decoder layers.

These connections allow transferring spatial information directly to the decoder that might otherwise be lost during downsampling.

#figure(
  canvas({
    import draw: *

    // Helper U-Net block with visual double layer
    let ublock(x, y, w, h, lbl, sub, fc, sc, tc) = {
      rect((x, y), (x + w, y + h), radius: 0.08, fill: fc, stroke: (paint: sc, thickness: 1.1pt))
      rect((x + w/2, y), (x + w/2, y + h), stroke: (paint: sc, thickness: 0.5pt))
      content((x + w/2, y + h/2 + 0.16), text(size: 7.8pt, weight: "bold", fill: tc)[#lbl])
      content((x + w/2, y + h/2 - 0.18), text(size: 6.5pt, fill: tc)[#sub])
    }

    // Contracting Path (Encoder)
    ublock(0.0, 4.0, 1.9, 1.4, [Enc 1], [64 ch], col-purple-pale, col-purple, col-purple)
    ublock(2.1, 2.7, 1.7, 1.2, [Enc 2], [128 ch], rgb("#DDD0F2"), col-purple, col-purple)
    ublock(4.1, 1.5, 1.5, 1.0, [Enc 3], [256 ch], col-purple-mid, col-purple, white)

    // Bottleneck
    ublock(6.0, 0.3, 1.9, 0.9, [Bottleneck], [512 ch], col-accent, col-accent, white)

    // Expansive Path (Decoder)
    ublock(8.3, 1.5, 1.5, 1.0, [Dec 3], [256 ch], col-green, col-dark, white)
    ublock(10.1, 2.7, 1.7, 1.2, [Dec 2], [128 ch], col-green-mid, col-dark, col-dark)
    ublock(12.0, 4.0, 1.9, 1.4, [Dec 1 / Out], [64 ch], col-green-pale, col-dark, col-dark)

    // Downsampling arrows
    line((0.95, 3.95), (2.05, 3.3), stroke: (paint: col-purple, thickness: 1.1pt), mark: (end: ">", fill: col-purple))
    content((1.15, 3.35), text(size: 6.2pt, fill: col-purple)[Pool])
    line((2.95, 2.65), (4.05, 2.0), stroke: (paint: col-purple, thickness: 1.1pt), mark: (end: ">", fill: col-purple))
    content((3.15, 2.05), text(size: 6.2pt, fill: col-purple)[Pool])
    line((4.85, 1.45), (5.95, 0.75), stroke: (paint: col-purple, thickness: 1.1pt), mark: (end: ">", fill: col-purple))
    content((5.1, 0.8), text(size: 6.2pt, fill: col-purple)[Pool])

    // Upsampling arrows
    line((7.95, 0.75), (9.05, 1.45), stroke: (paint: col-dark, thickness: 1.1pt), mark: (end: ">", fill: col-dark))
    content((8.8, 0.8), text(size: 6.2pt, fill: col-dark)[Up])
    line((9.85, 2.0), (10.95, 2.65), stroke: (paint: col-dark, thickness: 1.1pt), mark: (end: ">", fill: col-dark))
    content((10.75, 2.05), text(size: 6.2pt, fill: col-dark)[Up])
    line((11.85, 3.3), (12.95, 3.95), stroke: (paint: col-dark, thickness: 1.1pt), mark: (end: ">", fill: col-dark))
    content((12.75, 3.35), text(size: 6.2pt, fill: col-dark)[Up])

    // Skip connections with concat labels
    line((1.95, 4.7), (11.95, 4.7), stroke: (paint: col-slate, thickness: 1pt, dash: "dashed"), mark: (end: ">", fill: col-slate))
    content((6.95, 4.95), text(size: 7pt, fill: col-slate, weight: "bold")[Skip connection (copy & concat)])

    line((3.85, 3.3), (10.05, 3.3), stroke: (paint: col-slate, thickness: 1pt, dash: "dashed"), mark: (end: ">", fill: col-slate))
    content((6.95, 3.55), text(size: 6.8pt, fill: col-slate)[copy & concat])

    line((5.65, 2.0), (8.25, 2.0), stroke: (paint: col-slate, thickness: 1pt, dash: "dashed"), mark: (end: ">", fill: col-slate))
    content((6.95, 2.25), text(size: 6.8pt, fill: col-slate)[copy & concat])

    // Path labels
    content((2.6, 0.0), text(size: 8pt, weight: "bold", fill: col-purple)[Contracting Path (Encoder)])
    content((11.3, 0.0), text(size: 8pt, weight: "bold", fill: col-dark)[Expansive Path (Decoder)])
  }),
  caption: [U-Net architecture with symmetric contracting and expansive paths and skip connections (copy & concat).]
)

Its operation can be summarized in two phases:

- *Contracting path*: the encoder progressively reduces resolution and extracts increasingly abstract features.
- *Expansive path*: the decoder progressively increases resolution and combines the features received from the encoder.

and the bottleneck in the middle connects the two paths.


#definition[Bottleneck][
A *bottleneck* is a layer in a neural network that has fewer neurons than the layers before and after it. It forces the network to learn a compressed representation of the input data,
which can help in reducing overfitting and improving generalization.
]

#definition[Skip Connection][
A *skip connection* is a shortcut that allows the output of a layer to bypass one or more intermediate layers and be added to or concatenated with the output of a later layer.
]


Skip connections make it possible to combine:

- Semantic information coming from the deep layers.
- Detailed spatial information coming from the shallow layers.

This is particularly important in segmentation, where recognizing an object is not enough—determining its exact position and boundaries is also required.

== Applications

Encoders and decoders are used in numerous contexts.

=== Computer Vision

In computer vision, they are used to extract features from images and generate results from them.

Some examples:

- Image Segmentation: identifying the pixels belonging to each class.
- Image Reconstruction: reconstructing images.
- Image Denoising: removing noise.
- Depth Estimation: estimating the depth of elements in the image.

=== Natural Language Processing

In Natural Language Processing, encoders transform a sequence of words or tokens into numerical representations containing information about their meaning and context.

Decoders can use these representations to generate new sequences.

An example is machine translation: the encoder processes the sentence in the source language, while the decoder progressively generates the sentence in the target language.

#figure(
  canvas({
    import draw: *

    // Source tokens
    rect((0, 1.05), (1.45, 1.65), radius: 0.1, fill: col-purple-pale, stroke: col-purple)
    content((0.725, 1.35), text(size: 8pt)[`Hello`])
    rect((0, 0.25), (1.45, 0.85), radius: 0.1, fill: col-purple-pale, stroke: col-purple)
    content((0.725, 0.55), text(size: 8pt)[`world`])
    content((0.725, -0.15), text(size: 7pt, fill: col-slate)[Source tokens])

    line((1.5, 1.35), (2.25, 1.05), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))
    line((1.5, 0.55), (2.25, 0.85), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))

    // NLP Encoder
    rect((2.3, 0.2), (4.6, 1.7), radius: 0.15, fill: col-purple, stroke: col-purple)
    content((3.45, 1.15), text(fill: white, weight: "bold")[Encoder])
    content((3.45, 0.65), text(fill: white, size: 7.2pt)[Self-Attention / RNN])

    line((4.65, 0.95), (5.3, 0.95), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))

    // Context vector
    rect((5.35, 0.35), (6.55, 1.55), radius: 0.15, fill: col-accent, stroke: col-accent)
    content((5.95, 1.12), text(fill: white, size: 7.5pt, weight: "bold")[Context])
    content((5.95, 0.68), text(fill: white, size: 9pt)[$z$])

    line((6.6, 0.95), (7.25, 0.95), stroke: (paint: col-slate, thickness: 1.1pt), mark: (end: ">", fill: col-slate))

    // NLP Decoder
    rect((7.3, 0.2), (9.6, 1.7), radius: 0.15, fill: col-green, stroke: col-dark)
    content((8.45, 1.15), text(fill: white, weight: "bold")[Decoder])
    content((8.45, 0.65), text(fill: white, size: 7.2pt)[Autoregressive])

    line((9.65, 1.05), (10.4, 1.35), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))
    line((9.65, 0.85), (10.4, 0.55), stroke: (paint: col-slate, thickness: 1pt), mark: (end: ">", fill: col-slate))

    // Target tokens
    rect((10.45, 1.05), (11.9, 1.65), radius: 0.1, fill: col-green-pale, stroke: col-dark)
    content((11.175, 1.35), text(size: 8pt)[`Ciao`])
    rect((10.45, 0.25), (11.9, 0.85), radius: 0.1, fill: col-green-pale, stroke: col-dark)
    content((11.175, 0.55), text(size: 8pt)[`mondo`])
    content((11.175, -0.15), text(size: 7pt, fill: col-slate)[Target tokens])
  }),
  caption: [Seq2Seq diagram of machine translation using an Encoder–Decoder with context vector $z$.]
)

#note[These ideas will be expanded in detail in the next chapter on Transformers]

=== Data Compression

In the context of compression, the encoder transforms data into an encoded representation that occupies less space or can be transmitted more efficiently. The decoder receives the representation and reconstructs the data.

Audio and video codecs are a common example.


== Conclusions

Encoders and decoders are two fundamental components in numerous machine learning architectures.

The encoder is responsible for transforming original data into internal representations, extracting the most relevant features. The decoder uses these representations to reconstruct the original data or generate new results.

Their combination enables particularly effective architectures for tasks such as segmentation, image reconstruction, machine translation, and content generation.