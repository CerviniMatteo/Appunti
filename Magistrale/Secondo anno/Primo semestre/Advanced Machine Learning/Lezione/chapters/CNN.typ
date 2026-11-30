#import "@preview/scholia:0.1.0": *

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

== Convolutional Neural Networks (CNNs)