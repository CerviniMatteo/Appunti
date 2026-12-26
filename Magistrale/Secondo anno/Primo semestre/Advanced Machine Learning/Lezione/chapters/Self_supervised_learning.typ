#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": canvas, draw

= Self Supervised Learning

Due to their powerful ability to learn different levels of general visual features, Deep Neural Networks (DNNs) have become the foundational structure for many CV applications (e.g., image classification, object detection, semantic segmentation, image captioning).

== Introduction

Models trained on large-scale image datasets like *ImageNet* are widely used as pre-trained models and fine-tuned for other tasks for two main reasons:
+ *Faster Convergence:* Parameters learned from large-scale, diverse datasets provide a strong starting point, allowing networks to converge faster on new tasks.
+ *Reduced Over-fitting:* Networks trained on large-scale datasets have already learned a hierarchy of visual features, which helps reduce over-fitting when target datasets are small or training labels are scarce.

The performance of deep CNNs (ConvNets) depends heavily on both network capacity (e.g., AlexNet, VGG, GoogLeNet, ResNet) and the amount of training data. 
However, collecting and annotating large-scale datasets is time-consuming and expensive:

- *Image Datasets:* ImageNet contains roughly *1.3 million* labeled images across *1,000 classes*, each manually labeled by human workers.
- *Video Datasets:* Even more expensive due to the temporal dimension. The *Kinetics* dataset (used for human action recognition) consists of *500,000 videos* across *600 categories*, each lasting around 10 seconds.

To avoid manual data annotation, *self-supervised methods* learn visual features from large-scale unlabeled images or videos by training networks to solve predefined *pretext tasks* (e.g., colorizing grayscale images, image inpainting, jigsaw puzzles).

All pretext tasks share two common properties:
+ Visual features of images or videos must be captured by CNNs to solve the task.
+ The supervisory signal (*pseudo-labels*) is generated automatically from the data itself by leveraging its inherent attributes.

During pretext training, shallower CNN blocks focus on *low-level general features* (corners, edges, textures), while deeper blocks focus on *high-level task-specific features* (objects, scenes, object parts). Once finished, the learned features are transferred—typically from the first several layers—to supervised downstream tasks.

#align(center)[
  #canvas(length: 0.9cm, {
    import draw: *

    // --- Top Phase: Self-Supervised Pretext Task Training ---
    rect(
      (0, 4.2), (13.5, 7.6),
      stroke: (paint: red.darken(20%), dash: "dashed", thickness: 1.2pt),
      radius: 4pt,
      fill: red.lighten(96%),
    )
    content((6.75, 7.25), text(weight: "bold", fill: red.darken(30%))[Self-supervised Pretext Task Training])

    // Unlabeled Dataset label & mini images
    content((1.6, 6.7), text(size: 9pt)[Unlabeled Dataset])
    rect((1.0, 5.75), (2.2, 6.45), fill: blue.lighten(85%), stroke: gray)
    content((1.6, 6.1), text(size: 8pt)[Image 1])
    rect((1.0, 4.95), (2.2, 5.65), fill: green.lighten(85%), stroke: gray)
    content((1.6, 5.3), text(size: 8pt)[Image 2])
    content((1.6, 4.65), text(size: 10pt)[$dots.v$])

    // Arrow to ConvNet
    line((2.35, 5.75), (3.4, 5.75), mark: (end: ">"), stroke: 1pt)

    // ConvNet trapezoid (Purple)
    line(
      (3.5, 6.65), (5.8, 6.2), (5.8, 5.3), (3.5, 4.85),
      close: true,
      fill: purple.lighten(60%),
      stroke: purple.darken(30%),
    )
    content((4.65, 5.75), text(size: 9pt, weight: "bold", fill: white)[ConvNet])

    // Feature block (Blue)
    rect(
      (6.1, 5.3), (7.1, 6.2),
      fill: blue.lighten(55%),
      stroke: blue.darken(30%),
    )
    content((6.6, 5.75), text(size: 7.5pt)[Features])

    // Arrow to Pretext Task
    line((7.2, 5.75), (8.2, 5.75), mark: (end: ">"), stroke: 1pt)

    // Pretext Task box (Red)
    rect(
      (8.3, 5.2), (10.8, 6.3),
      radius: 4pt,
      fill: red.lighten(65%),
      stroke: red.darken(30%),
    )
    content((9.55, 5.75), align(center, text(size: 9pt, weight: "bold")[Pretext\ Task]))

    // Note on pseudo-labels
    content((12.2, 5.75), align(center, text(size: 8pt, fill: gray.darken(30%))[Auto-generated\ Pseudo-labels]))
    line((11.2, 5.75), (10.9, 5.75), mark: (end: ">"), stroke: (paint: gray.darken(20%), thickness: 0.8pt))

    // --- Knowledge Transfer Arrow ---
    line(
      (4.65, 4.7), (4.65, 2.75),
      mark: (end: ">"),
      stroke: (paint: blue.darken(20%), thickness: 2.5pt),
    )
    content((6.85, 3.7), text(size: 9.5pt, weight: "bold", fill: blue.darken(30%))[Knowledge Transfer (First several layers)])

    // --- Bottom Phase: Supervised Downstream Task Training ---
    rect(
      (0, 0), (13.5, 3.2),
      stroke: (paint: orange.darken(15%), dash: "dashed", thickness: 1.2pt),
      radius: 4pt,
      fill: orange.lighten(95%),
    )
    content((6.75, 2.85), text(weight: "bold", fill: orange.darken(30%))[Supervised Downstream Task Training])

    // Labeled Dataset
    content((1.6, 2.3), text(size: 9pt)[Labeled Dataset])
    rect((1.0, 1.35), (2.2, 2.05), fill: yellow.lighten(80%), stroke: gray)
    content((1.6, 1.7), text(size: 8pt)[Image A])
    rect((1.0, 0.55), (2.2, 1.25), fill: teal.lighten(85%), stroke: gray)
    content((1.6, 0.9), text(size: 8pt)[Image B])
    content((1.6, 0.28), text(size: 10pt)[$dots.v$])

    // Arrow to ConvNet
    line((2.35, 1.4), (3.4, 1.4), mark: (end: ">"), stroke: 1pt)

    // ConvNet trapezoid (Purple)
    line(
      (3.5, 2.3), (5.8, 1.85), (5.8, 0.95), (3.5, 0.5),
      close: true,
      fill: purple.lighten(60%),
      stroke: purple.darken(30%),
    )
    content((4.65, 1.4), text(size: 9pt, weight: "bold", fill: white)[ConvNet])

    // Feature block (Teal/Gray)
    rect(
      (6.1, 0.95), (7.1, 1.85),
      fill: gray.lighten(55%),
      stroke: gray.darken(30%),
    )
    content((6.6, 1.4), text(size: 7.5pt)[Features])

    // Arrow to Downstream Task
    line((7.2, 1.4), (8.2, 1.4), mark: (end: ">"), stroke: 1pt)

    // Downstream Task box (Orange/Amber)
    rect(
      (8.3, 0.85), (10.8, 1.95),
      radius: 4pt,
      fill: orange.lighten(65%),
      stroke: orange.darken(30%),
    )
    content((9.55, 1.4), align(center, text(size: 9pt, weight: "bold")[Downstream\ Task]))

    // Note on labels
    content((12.2, 1.4), align(center, text(size: 8pt, fill: gray.darken(30%))[Human-annotated\ Labels]))
    line((11.2, 1.4), (10.9, 1.4), mark: (end: ">"), stroke: (paint: gray.darken(20%), thickness: 0.8pt))
  })
]

== Learning Visual Features from Pretext Tasks

To relieve the burden of large-scale dataset annotation, a pretext task is designed for networks to solve while *pseudo labels* are automatically generated based on data attributes. 

#definition[Pretext Task][ A pretext task is a supervised learning task designed to learn visual features from unlabeled data. The supervisory signal (*pseudo labels*) is automatically generated based on the inherent attributes of the data.
]
Common pretext tasks include:
- Foreground object segmentation,
- Image inpainting,
- Clustering,
- Image colorization,
- Temporal order verification,
- Visual-audio correspondence verification, etc.

Effective pretext tasks ensure that *semantic features* are learned through the process of accomplishing the task.

#example[
*Image colorization* is the task of colorizing gray-scale images into colorful images. To generate realistic colors, networks must learn the structure and context information of images.

- The input data $X_i$ is the gray-scale image (generated by a linear transformation of the RGB image).
- The pseudo label $P_i$ is the original RGB color image itself.
- The training pair $(X_i, P_i)$ can be generated in real time with negligible cost.

#align(center)[
  #canvas(length: 0.6cm, {
    import draw: *

    // Original image box
    rect((0, 1.3), (2.8, 3.1), fill: green.lighten(82%), stroke: green.darken(30%), radius: 3pt)
    content((1.4, 2.2), align(center, text(size: 8.5pt, weight: "bold")[RGB Image\ (Original)]))
    content((1.4, 0.95), text(size: 8pt, fill: gray.darken(25%))[Original image])

    // Top curved arrow to X_i
    bezier((2.85, 2.2), (5.35, 3.45), (3.9, 2.2), (4.2, 3.45), mark: (end: ">"), stroke: 1.1pt)
    rect((5.45, 2.55), (8.45, 4.35), fill: gray.lighten(80%), stroke: gray.darken(30%), radius: 3pt)
    content((6.95, 3.45), align(center, text(size: 8.5pt, weight: "bold")[Gray-scale\ Image]))
    content((6.95, 2.2), text(size: 8pt)[$X_i$: gray-scale image])

    // Bottom curved arrow to P_i
    bezier((2.85, 2.2), (5.35, 0.95), (3.9, 2.2), (4.2, 0.95), mark: (end: ">"), stroke: 1.1pt)
    rect((5.45, 0.05), (8.45, 1.85), fill: orange.lighten(80%), stroke: orange.darken(30%), radius: 3pt)
    content((6.95, 0.95), align(center, text(size: 8.5pt, weight: "bold")[Color Image\ (Target)]))
    content((6.95, -0.3), text(size: 8pt)[$P_i$: color image (original itself)])
  })
]
]

== Commonly Used Pretext Tasks

Pretext tasks can be summarized into four categories according to the data attributes used:

#align(center)[
  #canvas(length: 0.89cm, {
    import draw: *

    // Helper for small task boxes
    let task(x, y, w, h, label, col) = {
      rect((x, y), (x + w, y + h), radius: 3pt, fill: white, stroke: (paint: col, thickness: 0.8pt))
      content((x + w / 2, y + h / 2), align(center, text(size: 6.8pt)[#label]))
    }

    // --- 1. Generation-Based Methods (Top Left, Blue) ---
    content((3.4, 8.75), text(size: 9pt, weight: "bold")[Generation-Based Methods])
    rect((0, 4.7), (6.8, 8.45), radius: 6pt, stroke: (paint: blue.darken(15%), dash: "dotted", thickness: 1.1pt))
    // Sub-panels
    rect((0.25, 4.95), (3.25, 8.0), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((1.75, 8.2), text(size: 7pt, weight: "bold")[Image Generation])
    task(0.45, 7.2, 2.6, 0.65, [Image Generation\ with GAN], blue.darken(15%))
    task(0.45, 6.45, 2.6, 0.6, [Super-Resolution], blue.darken(15%))
    task(0.45, 5.7, 2.6, 0.6, [Image Inpainting], blue.darken(15%))
    task(0.45, 5.0, 2.6, 0.55, [Image Colorization], blue.darken(15%))

    rect((3.55, 4.95), (6.55, 8.0), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((5.05, 8.2), text(size: 7pt, weight: "bold")[Video Generation])
    task(3.75, 7.2, 2.6, 0.65, [Video Generation\ with GAN], blue.darken(15%))
    task(3.75, 6.45, 2.6, 0.6, [Video Colorization], blue.darken(15%))
    task(3.75, 5.7, 2.6, 0.6, [Video Future\ Prediction], blue.darken(15%))

    // --- 2. Context-Based Methods (Top Right, Red) ---
    content((10.8, 8.75), text(size: 9pt, weight: "bold")[Context-Based Methods])
    rect((7.4, 4.7), (14.2, 8.45), radius: 6pt, stroke: (paint: red.darken(15%), dash: "dotted", thickness: 1.1pt))
    // Spatial & Temporal
    rect((7.65, 6.45), (10.65, 8.0), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((9.15, 8.2), text(size: 6.5pt, weight: "bold")[Spatial Context Structure])
    task(7.85, 7.25, 2.6, 0.6, [Image Jigsaw Puzzle], red.darken(15%))
    task(7.85, 6.55, 2.6, 0.6, [Geometric\ Transformation], red.darken(15%))

    rect((10.95, 6.45), (13.95, 8.0), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((12.45, 8.2), text(size: 6.5pt, weight: "bold")[Temporal Context Structure])
    task(11.15, 7.25, 2.6, 0.6, [Frame Order\ Verification], red.darken(15%))
    task(11.15, 6.55, 2.6, 0.6, [Frame Order\ Recognition], red.darken(15%))

    // Context Similarity
    rect((7.65, 4.95), (13.95, 5.85), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((10.8, 6.1), text(size: 7pt, weight: "bold")[Context Similarity])
    task(7.95, 5.1, 2.5, 0.6, [Clustering], red.darken(15%))
    task(11.15, 5.1, 2.5, 0.6, [Contrasting], red.darken(15%))

    // --- 3. Free Semantic Label-Based Methods (Bottom Left, Green) ---
    content((3.4, 4.15), text(size: 9pt, weight: "bold")[Free Semantic Label-Based Methods])
    rect((0, 0.5), (6.8, 3.85), radius: 6pt, stroke: (paint: green.darken(25%), dash: "dotted", thickness: 1.1pt))
    content((3.4, 3.6), text(size: 7pt, weight: "bold")[Semantic Label])
    rect((0.25, 0.75), (6.55, 3.4), fill: gray.lighten(90%), stroke: none, radius: 3pt)

    task(0.55, 2.55, 2.65, 0.65, [Moving Object\ Segmentation], green.darken(25%))
    task(0.55, 1.75, 2.65, 0.65, [Relative Depth\ Prediction], green.darken(25%))
    task(0.55, 0.95, 2.65, 0.65, [Surface Normal\ Prediction], green.darken(25%))

    task(3.6, 2.55, 2.65, 0.65, [Contour Detection], green.darken(25%))
    task(3.6, 1.75, 2.65, 0.65, [Depth Estimation], green.darken(25%))
    task(3.6, 0.95, 2.65, 0.65, [Semantic\ Segmentation], green.darken(25%))

    // --- 4. Cross Modal-Based Methods (Bottom Right, Purple) ---
    content((10.8, 4.15), text(size: 9pt, weight: "bold")[Cross Modal-Based Methods])
    rect((7.4, 0.5), (14.2, 3.85), radius: 6pt, stroke: (paint: purple.darken(15%), dash: "dotted", thickness: 1.1pt))

    rect((7.65, 0.75), (10.65, 3.4), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((9.15, 3.6), text(size: 6.2pt, weight: "bold")[Flow-RGB Correspondence])
    task(7.85, 2.35, 2.6, 0.8, [Optical Flow\ Estimation], purple.darken(15%))
    task(7.85, 1.15, 2.6, 0.8, [Flow-RGB\ Correspondence\ Verification], purple.darken(15%))

    rect((10.95, 2.25), (13.95, 3.4), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((12.45, 3.6), text(size: 6.0pt, weight: "bold")[Visual-Audio Correspondence])
    task(11.15, 2.45, 2.6, 0.75, [Audio Visual\ Correspondence], purple.darken(15%))

    rect((10.95, 0.75), (13.95, 1.75), fill: gray.lighten(90%), stroke: none, radius: 3pt)
    content((12.45, 1.97), text(size: 7pt, weight: "bold")[Ego-motion])
    task(11.15, 0.95, 2.6, 0.6, [Ego-motion], purple.darken(15%))
  })
]

=== Generation-Based Pretext Tasks

These methods learn visual features by solving pretext tasks that involve image or video generation:
- *Image Generation:* Includes image colorization, image super-resolution, image inpainting, and image generation with Generative Adversarial Networks (GANs).
- *Video Generation:* Includes video generation with GANs and video prediction.

=== Context-Based Pretext Tasks

Context-based pretext tasks employ context features of images or videos such as context similarity, spatial structure, and temporal structure:
- *Context Similarity:* Designed based on the context similarity between image patches, including image clustering-based methods and graph constraint-based methods.
- *Spatial Context Structure:* Based on the spatial relations among image patches, including image jigsaw puzzle, context prediction, and geometric transformation recognition.
- *Temporal Context Structure:* Uses the temporal order from videos as a supervision signal; the CNN is trained to verify whether an input frame sequence is in the correct order or to recognize the order of the sequence.

=== Free Semantic Label-Based Pretext Tasks

This type of pretext task trains networks with automatically generated semantic labels:
- The labels are generated by *traditional hard-coded algorithms* or by *game engines*.
- Since no human annotations are involved in designing hard-coded algorithms, those detectors can be used to generate labels for self-supervised training.
- *Note:* Strictly speaking, methods based on data generated by game engines do/should not belong to self-supervised learning since human intervention is needed during the data generation process. However, some recent work treats them as self-supervised learning methods.
- Examples include *moving object segmentation*, *contour detection*, *relative depth prediction*, *depth estimation*, *surface normal prediction*, and *semantic segmentation*.

=== Cross Modal-Based Pretext Tasks

This type of pretext task trains CNNs to verify whether two different channels of input data correspond to each other. Common examples include:
- *Visual-Audio Correspondence Verification* (matching visual content with its corresponding audio),
- *RGB-Flow Correspondence Verification* & *Optical Flow Estimation*,
- *Contrasting* (maximizing agreement between differently augmented views of the same data example),
- *Ego-motion*.

== Commonly Used Downstream Tasks for Evaluation

To evaluate the quality of image or video features learned by self-supervised methods, the learned SSL parameters are used as *pre-trained models* and fine-tuned on downstream tasks:

- *Image features:* Evaluated on *image classification*, *semantic segmentation*, and *object detection*.
- *Video features:* Evaluated on *human action recognition*.

#definition[Downstream Task][ A downstream task is a supervised learning task used to evaluate the quality of features learned by self-supervised methods. The learned parameters from pretext tasks are used as pre-trained models and fine-tuned on downstream tasks.
]

The transfer learning performance on these high-level vision tasks demonstrates the *generalizability* of the learned features—if SSL-trained CNNs learn general features, they serve as a strong starting point for other vision tasks requiring similar features.

In addition to quantitative evaluations on downstream tasks, three qualitative visualization methods are often used to evaluate SSL feature quality:

+ *Kernel Visualization:* Qualitatively visualize the kernels of the first convolutional layer learned via pretext tasks and compare them to kernels from supervised models. The similarity indicates the effectiveness of the self-supervised method.
+ *Feature Map Visualization:* Visualize feature maps to show network attention—larger activations indicate regions the network pays more attention to—and compare them qualitatively against supervised models.
+ *Nearest Neighbor Retrieval:* Images with similar appearance are typically closer in feature space. The nearest neighbor method is used to retrieve the top-$K$ nearest neighbors from the feature space learned by the self-supervised model.

== Generation-Based Image Feature Learning

Generation-based self-supervised methods learn image features through the process of generating images:
- *Image generation with GAN* (generating fake images),
- *Super-resolution* (generating high-resolution images),
- *Image inpainting* (predicting missing image regions), and
- *Image colorization* (colorizing gray-scale images into colorful images).

For these tasks, the pseudo training labels $P$ are usually the images themselves, so no human-annotated labels are needed during training.

- *Autoencoder (AE):* The pioneer work for image generation-based methods. It learns to compress an image into a lower-dimensional vector containing the main information of the original image, and then uncompresses it back into an image close to the original.
- *Variational Autoencoder (VAE):* An improved version of the Autoencoder that estimates the *Probability Density Function (PDF)* of the training data. Modern generation-based methods follow a similar idea with different pipelines.

=== Image Generation with GAN

*Generative Adversarial Network (GAN)* is a deep generative model proposed by Goodfellow et al.. It generally consists of two competing networks:

+ *Generator:* Generates images from latent vectors (random noise) sampled from latent space.
+ *Discriminator:* Distinguishes whether an input image is real (from the real data distribution) or fake (generated by the generator).

#align(center)[
  #canvas(length: 0.95cm, {
    import draw: *

    // Real World Images
    rect((2.3, 3.0), (4.6, 4.3), fill: green.lighten(85%), stroke: green.darken(30%), radius: 2pt)
    content((3.45, 3.65), align(center, text(size: 7.5pt, weight: "bold")[Real World\ Images]))

    // Random Noise -> Generator
    content((0.7, 1.35), align(center, text(size: 7.5pt)[Random\ Noise]))
    line((1.4, 1.35), (2.2, 1.35), mark: (end: ">"), stroke: 0.9pt)

    rect((2.05, 0.35), (4.85, 2.35), stroke: (paint: blue.darken(20%), dash: "dashed", thickness: 1pt), radius: 3pt, fill: blue.lighten(95%))
    content((3.45, 0.6), text(size: 7.5pt, weight: "bold", fill: blue.darken(30%))[Generator])
    rect((2.3, 1.15), (2.7, 1.55), fill: blue.lighten(45%), stroke: blue.darken(30%))
    rect((2.9, 1.0), (3.4, 1.7), fill: blue.lighten(45%), stroke: blue.darken(30%))
    rect((3.6, 0.85), (4.3, 1.85), fill: blue.lighten(45%), stroke: blue.darken(30%))

    // Fake image label
    rect((5.1, 0.85), (6.3, 1.85), fill: yellow.lighten(82%), stroke: gray, radius: 2pt)
    content((5.7, 1.35), align(center, text(size: 6.8pt)[Fake\ Image]))
    line((4.3, 1.35), (5.05, 1.35), mark: (end: ">"), stroke: 0.9pt)

    // Arrows to Discriminator
    line((4.65, 3.65), (6.8, 3.65), (6.8, 2.75), (7.55, 2.75), mark: (end: ">"), stroke: (paint: purple.darken(20%), thickness: 0.9pt))
    line((6.35, 1.35), (6.8, 1.35), (6.8, 2.25), (7.55, 2.25), mark: (end: ">"), stroke: (paint: purple.darken(20%), thickness: 0.9pt))

    // Discriminator
    rect((7.65, 1.35), (10.35, 3.65), stroke: (paint: orange.darken(20%), dash: "dashed", thickness: 1pt), radius: 3pt, fill: orange.lighten(95%))
    content((9.0, 1.6), text(size: 7.5pt, weight: "bold", fill: orange.darken(30%))[Discriminator])
    rect((7.95, 1.95), (8.45, 3.25), fill: orange.lighten(55%), stroke: orange.darken(30%))
    rect((8.65, 2.15), (9.15, 3.05), fill: orange.lighten(55%), stroke: orange.darken(30%))
    rect((9.35, 2.4), (9.85, 2.8), fill: orange.lighten(55%), stroke: orange.darken(30%))

    // Output
    line((9.9, 2.6), (10.65, 2.6), mark: (end: ">"), stroke: 0.9pt)
    content((11.45, 2.8), text(size: 7.8pt, weight: "bold", fill: green.darken(30%))[Real])
    content((11.45, 2.35), text(size: 7.8pt, weight: "bold", fill: red.darken(30%))[Fake])
  })
]

By playing this two-player *adversarial* game, the discriminator forces the generator to produce realistic images, while the generator forces the discriminator to improve its differentiation ability. Because the discriminator must capture semantic features from images to tell real from fake, its parameters can serve as a *pre-trained model* for other computer vision tasks.

=== Image Generation with Inpainting

*Image inpainting* is the task of predicting arbitrary missing regions based on the rest of an image. To infer the missing regions accurately, networks must learn common visual knowledge including the *color and structure* of objects.

Usually, two networks are used:
+ *Generator network:* Generates the missing region using a *pixel-wise reconstruction loss*.
+ *Discriminator network:* Distinguishes whether the input image is real using an *adversarial loss*.

With the adversarial loss, the network generates sharper, more realistic hypotheses for the missing region. Both networks learn semantic features that can be transferred to other computer vision tasks.

=== Image Generation with Colorization

*Image colorization* predicts a plausible color version of a photograph given a gray-scale photograph as input. To colorize each pixel correctly, networks must recognize objects and group pixels belonging to the same part together—learning visual features in the process.

A straightforward architecture employs a *fully convolutional neural network* consisting of an *encoder* for feature extraction and a *decoder* for color hallucination, optimized with *L2 loss* between the predicted color and its original color.

#align(center)[
  #canvas(length: 0.95cm, {
    import draw: *

    // Input Lightness L
    rect((0, 0.7), (1.3, 2.3), fill: gray.lighten(75%), stroke: gray.darken(30%))
    content((0.65, 1.5), align(center, text(size: 7pt, weight: "bold")[L\ (256)]))
    content((0.65, 2.6), text(size: 7pt)[Lightness $L$])

    line((1.35, 1.5), (1.85, 1.5), mark: (end: ">"), stroke: 0.9pt)

    // Conv blocks
    let conv(x, y, w, h, label, ch) = {
      rect((x, y), (x + w, y + h), fill: gray.lighten(88%), stroke: gray.darken(25%))
      content((x + w / 2, y + h / 2), text(size: 6.2pt, weight: "bold")[#ch])
      content((x + w / 2, y + h + 0.25), text(size: 6pt)[#label])
    }
    conv(1.9, 1.0, 0.85, 1.0, "conv1", "64")
    conv(2.85, 1.15, 0.8, 0.7, "conv2", "128")
    conv(3.75, 1.25, 0.8, 0.5, "conv3", "256")
    conv(4.65, 1.25, 0.8, 0.5, "conv4", "512")
    conv(5.55, 1.25, 0.8, 0.5, "conv5", "512")
    conv(6.45, 1.25, 0.8, 0.5, "conv6", "512")
    conv(7.35, 1.25, 0.8, 0.5, "conv7", "512")
    conv(8.25, 1.1, 0.85, 0.8, "conv8", "256")

    // (a,b) probability distribution
    line((8.67, 1.08), (8.67, 0.75), mark: (end: ">"), stroke: 0.8pt)
    rect((8.1, 0.15), (9.25, 0.7), fill: blue.lighten(60%), stroke: blue.darken(30%))
    content((8.67, 0.42), align(center, text(size: 6pt)[$a,b$ prob.\ (313)]))

    // Output Color ab
    line((9.3, 0.42), (9.85, 0.9), mark: (end: ">"), stroke: 0.8pt)
    rect((9.9, 0.7), (11.1, 2.3), fill: orange.lighten(78%), stroke: orange.darken(30%))
    content((10.5, 1.5), align(center, text(size: 7pt, weight: "bold")[ab\ (224)]))
    content((10.5, 2.6), text(size: 7pt)[Color $a b$])

    // + L -> Lab Image
    line((11.15, 1.5), (11.95, 1.5), mark: (end: ">"), stroke: 0.9pt)
    content((11.55, 1.8), text(size: 6.5pt)[$+ L$])

    rect((12.0, 0.7), (13.3, 2.3), fill: green.lighten(78%), stroke: green.darken(30%))
    content((12.65, 1.5), align(center, text(size: 7pt, weight: "bold")[Lab\ Image]))
    content((12.65, 2.6), text(size: 7pt)[Lab Image])
  })
]

== Context-Based Image Feature Learning

Context-based pretext tasks mainly employ context features of images—including *context similarity*, *spatial structure*, and *temporal structure*—as the supervision signal. CNNs learn visual features by solving pretext tasks designed from these contextual attributes.

=== Learning with Context Similarity

There are two ways to utilize context similarity as supervision signals for self-supervised learning: formulating it as a *predictive task* or a *contrastive task*. For both methods, data are first clustered into different groups under the assumption that data from the same group have high context similarity, while data from different groups have low context similarity.

- *Predictive tasks:* Train networks to predict the group ID of the data, usually with a *cross-entropy loss*.
- *Contrastive tasks:* Train networks to directly minimize feature distances from the same group and maximize feature distances from different groups, usually with a *triplet loss* or a *contrastive loss*.

=== Learning with Spatial Context Structure

Images contain rich spatial context information—such as the relative positions among different patches—that can be used to design SSL pretext tasks:
- Predicting the relative positions of two patches from the same image,
- Recognizing the order of a shuffled sequence of patches from the same image, or
- Recognizing the rotating angles of full images.

To accomplish these tasks, CNNs must learn spatial context information such as the *shape of objects* and the *relative positions of different parts of an object*.

#example[
*Image jigsaw puzzle* is a pretext task that trains CNNs to recognize the correct spatial order of shuffled image patches. 

Shuffled image patches are fed to the network, which is trained to recognize their correct spatial locations by learning object color, structure, and high-level semantic information. It is first divided into $N$ patches, which are then shuffled and fed to the network. The network is trained to recognize the correct spatial order of the shuffled patches.


#align(center)[
  #canvas(length: 0.9cm, {
    import draw: *

    let grid(ox, oy, labels, border_col, fill_col) = {
      for r in range(3) {
        for c in range(3) {
          let x = ox + c * 0.9
          let y = oy + (2 - r) * 0.9
          let idx = r * 3 + c
          rect((x, y), (x + 0.85, y + 0.85), fill: fill_col, stroke: (paint: border_col, thickness: 0.8pt), radius: 1.5pt)
          content((x + 0.425, y + 0.425), text(size: 8pt, weight: "bold")[#labels.at(idx)])
        }
      }
    }

    // (a) Original patches
    grid(0, 0.5, ("1","2","3","4","5","6","7","8","9"), green.darken(25%), green.lighten(88%))
    content((1.35, 0.1), text(size: 7.5pt)[(a) Original 3#sym.times 3 patches])

    line((2.9, 1.85), (3.55, 1.85), mark: (end: ">"), stroke: 1pt)

    // (b) Shuffled patches
    grid(3.75, 0.5, ("7","2","9","4","1","6","3","8","5"), red.darken(20%), red.lighten(90%))
    content((5.1, 0.1), text(size: 7.5pt)[(b) Shuffled input])

    line((6.65, 1.85), (7.3, 1.85), mark: (end: ">"), stroke: 1pt)

    // (c) Predicted order
    grid(7.5, 0.5, ("1","2","3","4","5","6","7","8","9"), blue.darken(25%), blue.lighten(88%))
    content((8.85, 0.1), text(size: 7.5pt)[(c) Recognized order])
  })
]

- Given *9 image patches*, there are $9! = 362.880$ possible permutations—making it very unlikely for a network to recognize all of them due to task ambiguity.
- To limit the number of permutations, *Hamming distance* is employed to select only a subset of permutations with a relatively large Hamming distance.
- Only the selected permutations are used to train the CNN to recognize the permutation of shuffled image patches.]
#note[*Design principle:* Find a suitable task that is neither too difficult nor too easy—if too difficult, the network may not converge due to ambiguity; if too easy, it can easily learn trivial solutions.
]

== Free Semantic Label-Based Image Feature Learning

A *free semantic label* refers to labels with semantic meanings obtained without any human annotations. 

Generally, free semantic labels—such as segmentation masks, depth images, optical flows, and surface normal images—can be rendered by *game engines* or generated by *hard-coded programs*.

=== Labels Generated from Game Engines

Given models of various objects and environment layouts, game engines (e.g., *AirSim*, *Carla*) can render realistic synthetic images and provide accurate pixel-level labels—including depth, contours, surface normals, instance/semantic segmentation masks, and optical flow—at negligible cost.

- *Challenge (Domain Gap):* Due to the domain gap between synthetic and real-world images, CNNs purely trained on synthetic images cannot be directly applied to real-world images.
- To utilize synthetic datasets for self-supervised feature learning, the *domain gap must be explicitly bridged* so the CNN can be effectively applied to real-world images.

=== Labels Generated by Hard-Coded Programs

Applying hard-coded programs is another way to automatically generate semantic labels such as salience, foreground masks, contours, and depth for large-scale image and video datasets. This approach generally involves two steps:
+ *Label generation:* Employ hard-coded programs (e.g., foreground object segmentation, edge detection, relative depth prediction) on images or videos to obtain labels.
+ *CNN training:* Train CNNs with the generated labels.

The general idea is to *distill knowledge from the hard-coded detector* (edge detector, salience detector, relative depth detector, etc.). Unlike other SSL methods, the supervision signals are semantic labels that directly drive the CNN to learn semantic features. However, a key *drawback* is that semantic labels generated by hard-coded detectors are usually very noisy and need to be specifically coped with.

== Cross Modal-Based Learning

Cross modal-based learning methods usually learn features from the correspondence of multiple data streams, including *RGB frame sequences*, *optical flow sequences*, *audio data*, and *camera pose*.

- In addition to rich temporal and spatial information in videos, optical flow sequences can be generated to specifically indicate motion, and frame differences can be computed with negligible time and space-time complexity to indicate the boundary of moving objects.
- Similarly, audio data also provide a useful hint about the content of videos.

Based on the type of data used, these methods fall into three groups:
- Methods that learn features using *RGB and optical flow correspondence*,
- Methods that learn features utilizing *video and audio correspondence*, and
- *Ego-motion* methods that learn by utilizing the correspondence between egocentric video and ego-motor sensor signals.

Usually, the network is trained to recognize whether the two kinds of input data correspond to each other, or to learn the transformation between different modalities.

#align(center)[
  #canvas(length: 0.95cm, {
    import draw: *

    // Title
    content((4.65, 4.15), text(size: 8.5pt, weight: "bold")[Visual Audio Correspondence Network])

    // Dashed container
    rect(
      (1.85, 0.35), (7.65, 3.75),
      stroke: (paint: gray.darken(25%), dash: "dotted", thickness: 1pt),
      radius: 3pt,
    )

    // Visual Data input
    content((0.95, 2.85), align(center, text(size: 8pt)[Visual\ Data]))
    rect((2.15, 2.25), (6.15, 3.45), fill: yellow.lighten(45%), stroke: orange.darken(30%), radius: 2pt)
    content((4.15, 2.85), text(size: 8pt, weight: "bold")[Visual Stream ConvNet])

    // Visual feature bars
    rect((6.5, 2.2), (6.68, 3.5), fill: yellow.lighten(45%), stroke: orange.darken(30%))
    line((6.2, 2.85), (6.48, 2.85), mark: (end: ">"), stroke: (paint: orange.darken(20%), thickness: 0.9pt))
    rect((6.85, 2.05), (7.03, 3.35), fill: yellow.lighten(45%), stroke: orange.darken(30%))

    // Audio Data input
    content((0.95, 1.25), align(center, text(size: 8pt)[Audio\ Data]))
    rect((2.15, 0.65), (6.15, 1.85), fill: red.lighten(35%), stroke: red.darken(40%), radius: 2pt)
    content((4.15, 1.25), text(size: 8pt, weight: "bold")[Audio Stream ConvNet])

    // Audio feature bars
    rect((6.5, 0.6), (6.68, 1.9), fill: red.lighten(35%), stroke: red.darken(40%))
    line((6.2, 1.25), (6.48, 1.25), mark: (end: ">"), stroke: (paint: red.darken(30%), thickness: 0.9pt))
    rect((6.85, 0.75), (7.03, 2.05), fill: red.lighten(35%), stroke: red.darken(40%))

    // Combined feature vector
    rect((7.2, 1.25), (7.38, 2.85), fill: orange.lighten(60%), stroke: orange.darken(35%))

    // Output box
    line((7.75, 2.05), (8.2, 2.05), mark: (end: ">"), stroke: 1.1pt)
    rect((8.3, 1.7), (10.4, 2.4), fill: white, stroke: black, radius: 2pt)
    content((9.35, 2.05), text(size: 8.2pt, weight: "bold")[Correspond?])
  })
]