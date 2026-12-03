#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": *
= ResNet

== The Degradation Problem

Increasing network depth does not necessarily improve performance. Although deeper networks have a greater representational capacity, they can become increasingly difficult to optimize.

He et al. identified the *Degradation Problem*: as network depth increases, the training error may become higher rather than lower.

For example, a 56-layer plain network could exhibit higher training error than a 20-layer network, even though the deeper architecture should theoretically be able to achieve at least the same performance.

Consider a shallow network that already learns a suitable mapping. If we increase its depth by adding more layers, the deeper network should theoretically be able to preserve the original solution by making the additional layers implement the identity mapping.

However, in a conventional network, learning an identity mapping through several nonlinear layers is not necessarily easy. The optimizer must find suitable parameters for all the additional layers, even when they are not required to perform a useful transformation.

Consequently, adding layers can make optimization more difficult instead of improving the learned representation.

This phenomenon must be distinguished from *overfitting*:

- *Overfitting:* the model achieves low training error but high validation or test error because it does not generalize well.
- *Degradation:* the deeper network achieves higher training error than a shallower one, indicating that the optimization problem itself has become more difficult.

The problem is related to the difficulty of propagating information and gradients through many successive nonlinear transformations.

*Key idea:* instead of forcing additional layers to learn an entire mapping, we can make them learn only the modifications required by that mapping.

This is the fundamental idea behind ResNet.

== Residual Learning

ResNet (*Residual Network*), introduced by He et al. in 2015, changes the way deep neural networks learn transformations.

Rather than directly learning the desired mapping, a group of layers learns a *residual function*: the difference between the desired output and the original input.

=== From direct mapping to residual mapping

Consider a group of layers that receives an input tensor $x$ and must learn a desired mapping $H(x)$.

In a conventional network, the layers directly approximate:

$ H(x) $

In a residual network, the same layers instead learn:

$ F(x) = H(x) - x $

The original input is then added to the output of these layers:

$ H(x) = F(x) + x $

Here:

- $x$ is the input of the residual block.
- $F(x)$ is the residual function learned by the intermediate layers.
- $H(x)$ is the resulting mapping after adding the input back.

The original input is therefore preserved through a direct connection, while the intermediate layers learn how it should be modified.

=== Inside a residual block

A *residual block* consists of two parallel paths:

1. *Main path:* contains the learnable layers responsible for computing the residual function $F(x)$.
2. *Shortcut path:* bypasses these layers and carries the original input directly to the addition operation.

The outputs of the two paths are combined through an element-wise addition.

#figure(
  align(center)[
    #canvas({
      import draw: *

      // Main path
      content((0, 0), text(size: 9pt, weight: "bold")[$x$])
      line((0, 0.2), (0, 0.65), mark: (end: ">"))

      rect((-1.15, 0.9), (1.15, 1.5),
        fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 1.2), text(size: 8pt)[Conv + BN])
      
      line((0, 1.5), (0, 1.85), mark: (end: ">"))
      content((0.75, 1.68), text(size: 7pt)[ReLU])

      rect((-1.15, 2.05), (1.15, 2.65),
        fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 2.35), text(size: 8pt)[Conv + BN])

      line((0, 2.65), (0, 3.15), mark: (end: ">"))

      // Shortcut
      bezier((0.12, 0.05), (0.25, 3.15), (2.3, 0.25), (2.3, 2.85),
        stroke: rgb("#2563EB") + 1.4pt)
      line((2.3, 2.85), (0.18, 3.15),
        mark: (end: ">"), stroke: rgb("#2563EB") + 1.4pt)

      // Addition
      circle((0, 3.4), radius: 0.2, fill: white, stroke: 1pt)
      line((-0.11, 3.4), (0.11, 3.4))
      line((0, 3.29), (0, 3.51))

      line((0, 3.6), (0, 4.05), mark: (end: ">"))
      content((0.55, 3.82), text(size: 8pt)[ReLU])

      content((0, 4.3), text(size: 9pt, weight: "bold")[$y = F(x) + x$])

      // Labels
      content((-1.5, 1.7), text(size: 7pt, fill: rgb("#92400E"))[Main path])
      content((3.5, 2.8), text(size: 8pt, fill: rgb("#2563EB"))[Identity shortcut])
      content((1.6, 3.4), text(size: 7pt)[Element-wise addition])
    })
  ],
  caption: [Structure of a basic residual block. The shortcut bypasses the convolutional layers and is added to their output.]
)

The main path applies a sequence of transformations to $x$ to obtain $F(x)$. The shortcut path carries $x$ directly to the addition node.

The resulting output is:

$ y = F(x) + x $

Notice that the addition is *element-wise*: each element of the residual tensor is added to the corresponding element of the input tensor.

After the addition, an activation function such as ReLU is applied.

In the original ResNet basic block, the typical sequence is:

$ "Conv" -> "BN" -> "ReLU" -> "Conv" -> "BN" -> "+" -> "ReLU" $

BN denotes Batch Normalization.

The convolutional layers learn the residual transformation, while the shortcut provides the identity component.

=== Why does learning a residual help?

The main advantage becomes apparent when the desired mapping is close to the identity function.

Suppose the input is already a good representation and the additional layers do not need to modify it significantly.

A conventional network must learn:

$ H(x) approx x $

A residual network instead needs to learn:

$ F(x) approx 0 $

This can be easier to optimize because the intermediate layers only need to learn a small correction rather than reconstructing the entire input representation.

There are two important cases:

- *No significant transformation required:* the residual function approaches zero, so the output is approximately the original input.
- *Transformation required:* the residual function learns the necessary modification, which is added to the original representation.

Therefore, the shortcut does not force the network to change the input. It allows the network to preserve it when appropriate and modify it when useful.

*Important:* the residual function is not necessarily small or close to zero. It can learn arbitrarily complex transformations. The advantage is that the identity mapping is available as a starting point.

== Forward and Backward Propagation in Residual Blocks

Understanding the forward and backward passes explains why skip connections make deep networks easier to optimize.

=== Forward propagation

Consider a residual block:

$ y = F(x, W) + x $

where $W$ represents the learnable parameters of the intermediate layers.

During forward propagation:

1. The input $x$ enters the main path.
2. The convolutional layers transform it and compute $F(x, W)$.
3. The original input $x$ travels through the shortcut without being transformed.
4. The two tensors are added element-wise.
5. The resulting representation is passed to the next layer.

The shortcut therefore allows information to travel through the network without having to pass through every intermediate transformation.

=== Backpropagation and gradient propagation

The more important advantage becomes apparent during backpropagation.

Starting from:

$ y = F(x, W) + x $

the derivative with respect to the input is:

$ (partial y)/(partial x) = (partial F(x,W))/(partial x) + 1 $

For a loss function $L$, the chain rule gives:

$ (partial L)/(partial x) =
(partial L)/(partial y) (1 + (partial F(x,W))/(partial x)) $

This equation contains two contributions:

- The gradient through the main path, represented by $partial F(x,W)/partial x$.
- The direct gradient through the identity shortcut, represented by $1$.

The second contribution is particularly important: even if the gradient through the main path becomes very small, the shortcut provides a direct route for gradient propagation.

#figure(
  align(center)[
    #canvas({
      import draw: *

      content((0, 0), text(size: 9pt, weight: "bold")[$x$])
      line((0, 0.25), (0, 0.65), mark: (end: ">"))

      rect((-1.4, 0.9), (1.4, 1.55),
        fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 1.22), text(size: 8pt)[Intermediate layers])

      line((0, 1.55), (0, 2.0), mark: (end: ">"))
      circle((0, 2.25), radius: 0.2, fill: white, stroke: 1pt)
      line((-0.11, 2.25), (0.11, 2.25))
      line((0, 2.14), (0, 2.36))

      line((0, 2.45), (0, 3.0), mark: (end: ">"))
      content((0, 3.25), text(size: 9pt, weight: "bold")[$y$])

      bezier((0.12, 0.0), (0.3, 2.25), (2.1, 0.2), (2.1, 1.95),
        stroke: rgb("#2563EB") + 1.5pt)
      line((2.1, 1.95), (0.18, 2.25),
        mark: (end: ">"), stroke: rgb("#2563EB") + 1.5pt)

      content((-1.7, 0.4), text(size: 8pt, fill: rgb("#2563EB"))[Direct gradient path])
      content((-1.4, 1.9), text(size: 7pt, fill: rgb("#92400E"))[Main path])
      content((1.6, 2.65), text(size: 7pt)[Gradient contributions])
    })
  ],
  caption: [The shortcut provides an additional route for gradients to propagate through the residual block.]
)

In a conventional chain of layers, gradients must pass through the derivatives of all successive transformations. If many derivatives are small, their product can become extremely small, producing the *vanishing gradient problem*.

Residual connections introduce an additional identity contribution, making it easier for gradients to propagate through deep networks.

For multiple residual blocks, consider:

$ x_(l+1) = x_l + F(x_l, W_l) $

Ignoring activation functions for simplicity, the gradient propagated across several blocks contains identity contributions:

$ (partial L)/(partial x_l) =
(partial L)/(partial x_L) product_(i=l)^(L-1) (I + J_i) $

where:

- $I$ is the identity matrix.
- $J_i$ is the Jacobian of the residual function in block $i$.
- $L$ identifies a deeper block.

The identity terms provide direct gradient contributions across the network.

This does not guarantee that gradients can never vanish or explode, but it substantially improves the optimization of very deep architectures.

== Types of Shortcut Connections

The element-wise addition requires the two tensors to have compatible dimensions.

In particular, the input and residual output must have the same height, width and number of channels.

=== Identity shortcut

When the input and residual output have identical dimensions, the shortcut simply passes the input unchanged:

$ y = F(x) + x $

No additional learnable parameters are required in the shortcut.

This is the standard shortcut used in a basic residual block.

=== Projection shortcut

Sometimes the dimensions of the input and residual output differ.

For example, a block may reduce the spatial resolution while increasing the number of channels.

In this case, the original input cannot be added directly to the residual output.

ResNet solves this problem by applying a projection to the shortcut, typically implemented using a $1 times 1$ convolution:

$ y = F(x) + W_s x $

where $W_s$ represents the projection parameters.

The projection adjusts the dimensions of the input so that it matches the output of the main path.

For example:

- Input: $56 times 56 times 64$
- Main path output: $28 times 28 times 128$
- Shortcut: $1 times 1$ convolution with stride 2
- Projected shortcut: $28 times 28 times 128$

Both paths now have compatible dimensions and can be added element-wise.

*Key distinction:* identity shortcuts do not introduce additional parameters, whereas projection shortcuts use learnable parameters to adapt the input dimensions.

== Residual Block Architectures

ResNet uses different residual block configurations depending on the depth of the network.

The two main configurations are the *basic block* and the *bottleneck block*.

=== Basic residual block

The basic block is used in architectures such as ResNet-18 and ResNet-34.

It consists of two $3 times 3$ convolutions:

$ 3 times 3 -> 3 times 3 $

A typical sequence is:

$ "Conv 3x3" -> "BN" -> "ReLU" -> "Conv 3x3" -> "BN" -> "+" -> "ReLU" $

The shortcut bypasses both convolutions.

This structure is relatively simple and is particularly suitable for networks with fewer layers.

#figure(
  align(center)[
    #canvas({
      import draw: *

      content((0, 0), text(size: 9pt, weight: "bold")[$x$])
      line((0, 0.2), (0, 0.55), mark: (end: ">"))

      rect((-1.15, 0.8), (1.15, 1.35), fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 1.07), text(size: 8pt)[$3 times 3$ Conv + BN])

      line((0, 1.35), (0, 1.7), mark: (end: ">"))
      content((0.75, 1.52), text(size: 7pt)[ReLU])

      rect((-1.15, 2.0), (1.15, 2.55), fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 2.27), text(size: 8pt)[$3 times 3$ Conv + BN])

      line((0, 2.55), (0, 3.05), mark: (end: ">"))
      circle((0, 3.25), radius: 0.18, stroke: 1pt)
      line((-0.1, 3.25), (0.1, 3.25))
      line((0, 3.15), (0, 3.35))

      bezier((0.12, 0.05), (0.25, 3.25), (2.0, 0.25), (2.0, 2.95),
        stroke: rgb("#2563EB") + 1.3pt)
      line((2.0, 2.95), (0.17, 3.25), mark: (end: ">"),
        stroke: rgb("#2563EB") + 1.3pt)

      line((0, 3.43), (0, 3.9), mark: (end: ">"))
      content((0.5, 3.65), text(size: 8pt)[ReLU])
      content((0, 4.2), text(size: 9pt, weight: "bold")[$y$])
    })
  ],
  caption: [Basic residual block with two $3 times 3$ convolutions and an identity shortcut.]
)

=== Bottleneck residual block

As network depth increases, computational cost becomes an important concern.

ResNet therefore introduces the *bottleneck block*, used in architectures such as ResNet-50, ResNet-101 and ResNet-152.

Instead of using two $3 times 3$ convolutions, the bottleneck block uses three convolutions:

$ 1 times 1 -> 3 times 3 -> 1 times 1 $

Each convolution has a specific purpose:

1. *First $1 times 1$ convolution — channel reduction:* reduces the number of channels, producing a lower-dimensional representation.
2. *$3 times 3$ convolution — spatial feature extraction:* performs the main spatial feature extraction on the reduced representation.
3. *Final $1 times 1$ convolution — channel expansion:* restores the number of channels to the desired output dimension, allowing the residual to be added to the shortcut.

#figure(
  align(center)[
    #canvas({
      import draw: *

      content((0, 0), text(size: 9pt, weight: "bold")[$x$])
      line((0, 0.2), (0, 0.5), mark: (end: ">"))

      rect((-1.15, 0.75), (1.15, 1.3), fill: rgb("#BFDBFE"), stroke: rgb("#2563EB") + 1pt)
      content((0, 1.02), text(size: 8pt)[$1 times 1$ Conv])
      content((2.5, 1.02), text(size: 7pt, fill: rgb("#2563EB"))[Reduce channels])

      line((0, 1.3), (0, 1.65), mark: (end: ">"))
      content((0.75, 1.48), text(size: 7pt)[ReLU])

      rect((-1.15, 1.95), (1.15, 2.5), fill: rgb("#FDE68A"), stroke: rgb("#D97706") + 1pt)
      content((0, 2.22), text(size: 8pt)[$3 times 3$ Conv])
      content((2.7, 2.22), text(size: 7pt, fill: rgb("#92400E"))[Extract features])

      line((0, 2.5), (0, 2.85), mark: (end: ">"))
      content((0.75, 2.68), text(size: 7pt)[ReLU])

      rect((-1.15, 3.15), (1.15, 3.7), fill: rgb("#BFDBFE"), stroke: rgb("#2563EB") + 1pt)
      content((0, 3.42), text(size: 8pt)[$1 times 1$ Conv])
      content((2.5, 3.42), text(size: 7pt, fill: rgb("#2563EB"))[Expand channels])

      line((0, 3.7), (0, 4.15), mark: (end: ">"))
      circle((0, 4.35), radius: 0.18, stroke: 1pt)
      line((-0.1, 4.35), (0.1, 4.35))
      line((0, 4.25), (0, 4.45))

      bezier((0.12, 0.05), (0.3, 4.35), (2.3, 0.25), (2.3, 4.05),
        stroke: rgb("#2563EB") + 1.3pt)
      line((2.3, 4.05), (0.17, 4.35), mark: (end: ">"),
        stroke: rgb("#2563EB") + 1.3pt)

      line((0, 4.53), (0, 5.0), mark: (end: ">"))
      content((0.75, 4.75), text(size: 8pt)[ReLU])
      content((0, 5.3), text(size: 9pt, weight: "bold")[$y$])
    })
  ],
  caption: [Bottleneck residual block: dimensionality reduction, spatial processing and dimensionality restoration.]
)

==== Why is it called a bottleneck?

Consider an input with 256 channels.

Without channel reduction, a $3 times 3$ convolution operating on 256 input and 256 output channels requires:

$ 3 times 3 times 256 times 256 = 589,824 $

weights per spatial kernel position set.

A bottleneck block can instead reduce the channels from 256 to 64 before applying the $3 times 3$ convolution.

The number of weights in the central convolution becomes:

$ 3 times 3 times 64 times 64 = 36,864 $

The central convolution therefore requires only a fraction of the original parameters.

The first and last $1 times 1$ convolutions introduce additional parameters, but the overall bottleneck structure remains substantially more efficient than directly applying a $3 times 3$ convolution at the full channel dimension.

*The bottleneck does not reduce the final output dimensionality:* it temporarily compresses the representation and then restores its dimensions.

== Building a Deep ResNet

A ResNet is constructed by stacking multiple residual blocks.

The network generally consists of:

1. An initial convolutional layer that extracts low-level features.
2. An initial pooling operation that reduces spatial resolution.
3. Several stages containing multiple residual blocks.
4. Global average pooling.
5. A fully connected classification layer.

As the network progresses through its stages, spatial resolution generally decreases while the number of channels increases.

For example, a typical ResNet architecture may follow this progression:

#figure(
  align(center)[
    #canvas({
      import draw: *

      let i = 2.1
      let stages = (
        (i, "Input", "224 x 224 x 3", rgb("#E5E7EB")),
        (i * 2, "Conv + Pool", "56 x 56 x 64", rgb("#DBEAFE")),
        (i * 3, "Stage 1", "56 x 56 x 256", rgb("#D1FAE5")),
        (i * 4, "Stage 2", "28 x 28 x 512", rgb("#D1FAE5")),
        (i * 5, "Stage 3", "14 x 14 x 1024", rgb("#D1FAE5")),
        (i * 6, "Stage 4", "7 x 7 x 2048", rgb("#D1FAE5")),
        (i * 7, "GAP + FC", "1000 classes", rgb("#FDE68A")),
      )

      for s in stages {
        rect((s.at(0), 0), (s.at(0) + 1.5, 1.0),
          radius: 0.06, fill: s.at(3), stroke: gray + 0.7pt)
        content((s.at(0) + 0.75, 0.65), text(size: 7pt, weight: "bold")[#s.at(1)])
        content((s.at(0) + 0.8, 0.32), text(size: 6pt)[#s.at(2)])
      }

      for i in range(0, 6) {
        line((stages.at(i).at(0) + 1.5, 0.5),
          (stages.at(i + 1).at(0), 0.5), mark: (end: ">"))
      }
    })
  ],
  caption: [Typical progression of spatial dimensions and channel depth in a bottleneck-based ResNet.]
)

Each stage contains multiple residual blocks. The first block of a stage may use a projection shortcut when the spatial resolution or channel dimensions change.

For bottleneck-based ResNets, the channel dimensions in the example above are typically 4 times the internal bottleneck width.

Different ResNet architectures are obtained by changing the number of residual blocks and their configuration.

#figure(
  align(center)[
    #canvas({
      import draw: *

      let stage_x = (2.5, 4.8, 7.1, 9.4)
      let row_y = (5.0, 3.9, 2.8, 1.7, 0.6)
      let names = ("ResNet-18", "ResNet-34", "ResNet-50", "ResNet-101", "ResNet-152")
      let blocks = (
        (2, 2, 2, 2),
        (3, 4, 6, 3),
        (3, 4, 6, 3),
        (3, 4, 23, 3),
        (3, 8, 36, 3),
      )
      let fills = (
        rgb("#FEF3C7"),
        rgb("#FEF3C7"),
        rgb("#DBEAFE"),
        rgb("#DBEAFE"),
        rgb("#DBEAFE"),
      )

      for j in range(0, 4) {
        content((stage_x.at(j) + 0.85, 6.0),
          text(size: 8pt, weight: "bold")[Stage #str(j + 1)])
      }

      for i in range(0, 5) {
        let y = row_y.at(i)
        content((0.15, y + 0.12), text(size: 8pt, weight: "bold")[#names.at(i)])
        content((0.15, y - 0.16),
          text(size: 7pt, fill: gray)[#if i < 2 { "Basic" } else { "Bottleneck" }])

        for j in range(0, 4) {
          let x = stage_x.at(j)
          rect((x, y - 0.32), (x + 1.7, y + 0.32),
            radius: 0.06, fill: fills.at(i), stroke: gray + 0.7pt)
          content((x + 0.85, y),
            text(size: 8pt)[#str(blocks.at(i).at(j)) blocks])

          if j < 3 {
            line((x + 1.78, y), (stage_x.at(j + 1) - 0.08, y),
              mark: (end: ">"), stroke: gray + 0.8pt)
          }
        }
      }
    })
  ],
  caption: [Residual blocks per stage in common ResNet architectures. ResNet-18 and ResNet-34 use basic blocks; ResNet-50, ResNet-101 and ResNet-152 use bottleneck blocks.]
)

The number of layers in these architectures refers to the learnable convolutional and fully connected layers, not to the total number of operations.

ResNet-18 and ResNet-34 use two-convolution basic blocks, while deeper variants use three-convolution bottleneck blocks.

== Summary and Main Contributions

ResNet introduced *residual learning* as a fundamental modification to deep neural network architectures.

Its main contributions can be summarized as follows:

- *Residual learning:* intermediate layers learn the difference between the desired mapping and the input, rather than learning the entire mapping directly.
- *Skip connections:* identity shortcuts provide direct paths for information and gradients.
- *Improved optimization:* residual connections mitigate the degradation problem and facilitate the training of very deep networks.
- *Bottleneck blocks:* $1 times 1$ convolutions reduce computational cost by temporarily reducing the number of channels.
- *Scalable architectures:* stacking residual blocks enables networks with dozens or even hundreds of layers.

*Type of change:* a fundamental architectural modification that changes how transformations are learned, primarily designed to overcome optimization difficulties and make very deep neural networks trainable.

*Central idea to remember:* a residual block does not need to learn everything from scratch. It can preserve the original representation through an identity shortcut and learn only the transformation required to improve it.
