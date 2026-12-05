#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3" as cetz
= Robot Vision

Robot vision is the field of study dedicated to designing and implementing systems that enable robots to perceive, interpret, and understand their environment through visual information.

One of the primary challenges in robot vision—a task that humans perform effortlessly—is establishing accurate point correspondences in 3D space across objects that undergo variations in pose, rotation, scale, non-rigid deformation, and illumination:

#figure(
  image("../images/5/1.png", width: 50%),
  caption: [3D point correspondences across deformable shapes],
)

Importantly, this correspondence problem is not limited to non-rigid deformations. Even for strictly *rigid* objects, matching different views introduces significant difficulties due to partial visibility, self-occlusions, sensor noise, and missing geometry:

#figure(
  image("../images/5/2.png", width: 50%),
  caption: [Partial views and self-occlusion on a rigid object (Stanford Bunny)],
)

Solving 3D correspondence under both rigid and non-rigid transformations is a fundamental requirement in computer vision and robotics, enabling reliable object recognition, 3D reconstruction, pose estimation, and physical interaction with the environment.

Furthermore, beyond shape and pose variations, the visual *appearance* of objects can change significantly due to lighting conditions, shadows, reflections, and *material properties*:

#figure(
  image("../images/5/3.png", width: 20%), 
  caption: [Appearance variations due to lighting and material properties],
)

This makes the task of establishing reliable correspondences even more challenging. 

However, multiple partial views of the same scene captured from different viewpoints—despite variations in visual appearance and missing depth data—can be registered and fused into a single unified 3D representation (a process analogous to how human perception integrates multi-view information). Even when individual scans are sparse, incomplete, or degraded by lighting and texture variations, combining them—such as after texture-invariant segmentation or feature extraction—fills in occluded regions and yields a more comprehensive, coherent understanding of the environment:

#figure(
  image("../images/5/4.png", width: 50%), 
  caption: [Multi-view 3D registration: merging two partial RGB-D scans (top) into a single, more complete scene representation (bottom)],
)
To address these correspondence and multi-view fusion challenges in robot vision, two primary paradigms are commonly employed:

- *Geometry-based methods:* Rely on the underlying spatial structure of the scene and the geometric relationships between points in 3D space (such as surface normals, distances, and iterative surface alignment algorithms like ICP) to align views without requiring rich visual texture. 

- *Feature-based methods:* Leverage distinctive visual features (e.g., SIFT, SURF, ORB) extracted from images to establish correspondences across views, even in the presence of appearance variations. These methods often incorporate robust matching techniques and outlier rejection to handle noise and occlusions.

== Iterative Closest Point (ICP) algorithm

We will explore ICP (Iterative Closest Point) as a representative geometry-based method for registering 3D point clouds of rigid objects.

#definition[Iterative Closest Point (ICP) algorithm][
The ICP algorithm is an iterative method used to align two point clouds by minimizing the distance between corresponding points.]

We will work with two 1D curves, $X$ and $Y$, in $RR^2$, where $X$ is the moving curve and $Y$ is the reference curve.

#figure(
  image("../images/5/5.png", width: 50%),
  caption: [ICP algorithm: aligning a moving curve $X$ to a reference curve $Y$ in $RR^2$],
)

=== ICP algorithm

The ICP algorithm aims to find the rigid transformation, consisting of a rotation and a translation, that best aligns the moving curve $X$ with the reference curve $Y$.

At each iteration, the algorithm performs two main operations:

==== 1. Nearest-neighbor correspondences

For each point $x_i$ in the moving curve $X$, find its closest point $y_i$ in the reference curve $Y$, according to the Euclidean distance.

==== 2. Rotation and translation estimation

Once the correspondences have been established, estimate the optimal rotation $R$ and translation $t$ that minimize the sum of squared distances between corresponding points.

The estimated transformation is then applied to all points in $X$, updating its position and orientation.

These two operations are repeated until convergence, i.e. until the registration error or the estimated transformation changes by less than a predefined threshold.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [ICP algorithm for registering two 1D curves in $RR^2$.],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *ICP:* (Moving curve $X$ and reference curve $Y$ in $RR^2$)
      + $quad$ *Repeat until convergence:*
        + Find nearest-neighbor correspondences:
          $
          y_i = arg min_(y in Y) ||x_i-y||_2
          $
        + Estimate the optimal rotation $R$ and translation $t$:
          $
          (R,t) = arg min_(R,t)
          sum_(i=1)^N ||R x_i+t-y_i||_2^2
          $
      + $quad$ *Return:* aligned curve $X$ and final transformation $T$.
    ]
  ]
]

=== ICP optimizations

The basic ICP algorithm can be computationally expensive, especially when dealing with large point sets. Its two main operations can therefore be improved using more efficient geometric and numerical techniques.

==== Nearest-neighbor search: Voronoi diagrams

A brute-force search compares every point in $X$ with every point in $Y$, resulting in a time complexity of $O(M N)$, where $M$ and $N$ are the numbers of points in $X$ and $Y$, respectively.

To accelerate this operation, we can use a *Voronoi diagram*, which partitions the plane into regions, each associated with a point in $Y$. Each region contains all points that are closer to its associated point than to any other point.

The Voronoi cell associated with $y in Y$ is defined as:

$
V(y) = {z in RR^2 :
||z-y||_2 <= ||z-y'||_2,
quad forall y' in Y, y' != y}
$

Therefore, finding the nearest neighbor reduces to identifying the Voronoi cell containing $x_i$. This avoids explicitly comparing each query point with every point in $Y$.

The Voronoi diagram is constructed only once because the reference curve $Y$ remains fixed. At each iteration, only the query points from $X$ change.

==== Rotation and translation estimation: SVD

The second computational step consists of finding the optimal rigid transformation. Instead of solving the minimization problem directly, we can obtain its solution using *Singular Value Decomposition (SVD)*.

The objective is to minimize:

$
min_(R,t) sum_(i=1)^N ||R x_i+t-y_i||_2^2
$

subject to:

$
R^T R=I, quad det(R)=1
$

Given two sets of corresponding points $\{x_i\} in X$ and $\{y_i\} in Y$ for $i in {1, ..., N}$, the closed-form solution is computed in four steps:

1. *Compute centroids:*
   $
   mu_y = 1/N sum_(i=1)^N y_i, quad mu_x = 1/N sum_(i=1)^N x_i
   $
   Minimizing the total point-to-point squared error requires aligning the centers of mass of both point sets. By computing the centroids first, we decouple translation from rotation and reduce the problem to aligning the centered point distributions around the origin.

2. *Construct the cross-covariance matrix:*
   $
   C = sum_(i=1)^N (y_i - mu_y)(x_i - mu_x)^T
   $
   Using the centered coordinates, $C$ captures the spatial correlation between corresponding points across the two sets, encoding their relative rotational orientation.

3. *Compute the SVD of $C$ ($C = U S V^T$):*
   $
   R = cases(
     U V^T & "if" det(U V^T) = 1,
     U tilde(S) V^T & "otherwise, where" tilde(S) = "diag"(1, 1, ..., -1)
   )
   $
3. *Compute the SVD of $C$ ($C = U S V^T$):*
   $
   R = cases(
     U V^T & "if" det(U V^T) = 1,
     U tilde(S) V^T & "otherwise, where" tilde(S) = "diag"(1, 1, ..., -1)
   )
   $
   Decomposing $C$ extracts the principal axes of alignment between the two point sets, while the sign correction via $tilde(S)$ enforces $det(R) = 1$ to guarantee a proper rotation rather than a reflection _(in $RR^2$, $tilde(S) = "diag"(1, -1)$)_. 
   
   Because $C$ has dimensions $d times d$—which depends only on the ambient space dimension $d$ rather than the number of points $N$—this decomposition is fast and independent of point-cloud size. In $RR^2$, the SVD of a $2 times 2$ matrix even admits a direct closed-form solution, avoiding iterative numerical solvers altogether while naturally generalizing to higher dimensions such as $RR^3$.
4. *Compute the translation vector:*
   $
   t = mu_y - R mu_x
   $
   Once the optimal rotation $R$ is applied to $X$, $t$ shifts the rotated centroid of $X$ directly onto the centroid of $Y$, completing the rigid transformation.

The optimized algorithm is:
#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [ICP algorithm for registering two 1D curves in $RR^2$.],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *ICP:* (Moving curve $X$ and reference curve $Y$ in $RR^2$)
      + *Precompute:* Voronoi diagram of reference curve $Y$
      + *Repeat until convergence:*
        + Find nearest-neighbor correspondences using the Voronoi diagram:
          $
          y_i = arg min_(y in Y) ||x_i-y||_2
          $
        + Estimate the optimal rotation $R$ and translation $t$ via SVD:
          - Compute centroids $mu_x, mu_y$ and cross-covariance $C$
          - Decompose $C = U S V^T$ and set $R = U "diag"(1, det(U V^T)) V^T$
          - Set $t = mu_y - R mu_x$
        + Apply transformation to $X$: $x_i <- R x_i + t$
      + *Return:* aligned curve $X$ and final transformation $T$.
    ]
  ]
]
==== Stopping criteria

ICP is an iterative algorithm, and it is important to define appropriate stopping criteria to ensure convergence and avoid unnecessary computations. 

The ICP loop terminates as soon as one of the following three conditions is satisfied:

1. *Cumulative distance below a fixed threshold:* The total alignment error $ sum_(i=1)^N ||R x_i + t - y_i||_2^2 $ falls below a chosen tolerance $epsilon > 0$, meaning the moving curve $X$ is sufficiently close to the reference curve $Y$.

2. *A fixed point has been reached:* Neither the nearest-neighbor correspondences nor the estimated transformation $(R, t)$ change between consecutive iterations (or their change is negligible), indicating that the algorithm has converged to a local minimum.

3. *Maximum number of iterations:* The iteration counter reaches a predefined limit $K_"max"$, guaranteeing termination and bounding computation time when noise or poor initialization prevents smooth convergence.
*Even if the thresholds are not met, the algorithm will stop after $K_"max"$ iterations to avoid infinite loops.*

#note[*ICP:*
  - Always converges to a local minimum
  - Depends on initialization

  Hence:
  - Good initial guess = global minimum
  - Bad initial guess = vary bad matching but still a local minimum
]

=== ICP algorithm Variations

Standard point-to-point ICP assumes full overlap, uniform noise, and well-behaved error landscapes. To improve convergence speed, accuracy, and robustness in practical settings, several extensions modify individual stages of the pipeline:

- *Bi-directional correspondences:* Requiring mutual nearest-neighbor matches (from $X$ to $Y$ and $Y$ to $X$) prevents many-to-one collapses, reduces the impact of boundary mismatches, and improves alignment stability.
- *Correspondence weighting:* Assigning continuous weights $w_i in [0, 1]$ based on Euclidean distance, normal compatibility, or feature similarity allows the SVD step to prioritize reliable matches while down-weighting noisy pairs.
- *Outlier rejection:* Discarding pairs whose distance exceeds a dynamic threshold (e.g., based on median absolute deviation or trimming a fixed percentage of the worst matches) increases resilience to sensor noise and partial occlusions.
- *Alternative error metrics:* Replacing standard point-to-point distance with *point-to-plane* distance (minimizing error along surface normals) or *symmetric* metrics accelerates convergence along flat or gently curved regions.
- *Non-linear optimization solvers:* Minimizing robust loss functions (such as Huber or Cauchy losses) via Gauss–Newton, Levenberg–Marquardt, or gradient descent handles complex error surfaces where closed-form SVD no longer applies.

=== ICP Problems and Point-to-Plane Solution

The standard *ICP* algorithm, used for point cloud registration, suffers from a structural limitation tied to the discrete sampling of surfaces.

Because the two curves are discretely sampled and not yet aligned, multiple points on the upper curve (such as $x_1$ and its neighbor) end up mapped to the same target point $y_1$ (the same occurs in the valley on the right). 

This results in *multi-matching* (many-to-one) and a lack of a bijective correspondence (_No Bijection_). 

Pulling multiple points toward a single target introduces bias that slows down convergence, preventing the surfaces from sliding smoothly over one another.


#figure(
  cetz.canvas(length: 1cm, {
  import cetz.draw: *

  // Define styles for the two point clouds
  let style-x = (fill: rgb("#ed7d31"), stroke: rgb("#2f528f") + 0.8pt)
  let style-y = (fill: rgb("#4472c4"), stroke: rgb("#2f528f") + 0.8pt)
  let r = 0.09

  // Curve functions for source (X) and target (Y)
  let fx(x) = 1.2 * calc.sin(x * 1.1) + 1.4 - 0.12 * x
  let fy(x) = 1.3 * calc.sin(x * 1.1 + 0.2) + 0.4 - 0.18 * x

  // Generate point coordinates
  let pts-x = range(0, 21).map(i => {
    let x = i * 0.28
    (x, fx(x))
  })
  
  let pts-y = range(0, 19).map(i => {
    let x = i * 0.30 - 0.1
    (x, fy(x))
  })

  // --- Nearest Neighbor Correspondences (Multi-matching) ---
  // Left peak: two orange points mapping to one blue point
  line(pts-x.at(4), pts-y.at(4), stroke: rgb("#333f50") + 1.5pt)
  line(pts-x.at(5), pts-y.at(4), stroke: rgb("#333f50") + 1.5pt)

  // Right valley: two orange points mapping to one blue point
  line(pts-x.at(16), pts-y.at(16), stroke: rgb("#333f50") + 1.5pt)
  line(pts-x.at(18), pts-y.at(16), stroke: rgb("#333f50") + 1.5pt)

  // --- Draw Points ---
  for p in pts-x {
    circle(p, radius: r, ..style-x)
  }
  for p in pts-y {
    circle(p, radius: r, ..style-y)
  }

  // --- Labels ---
  content((pts-x.at(4).at(0), pts-x.at(4).at(1) + 0.45), [$x_1$], anchor: "south")
  content((pts-y.at(4).at(0), pts-y.at(4).at(1) - 0.45), [$y_1$], anchor: "north")
  
  content((3.2, 2.3), align(left)[
    Problem: multi-matching \
    No Bijection
  ], anchor: "west")
}))

To overcome the discrete sampling limitation, the *Point-to-Plane ICP* variant replaces the point-to-point distance with the distance between $x_i$ and the *tangent plane* $P(y_i)$ passing through $y_i$. Mathematically, the distance vector is projected along the surface normal $n_(y_i)$ at point $y_i$:
$ sum_(i=1)^N d(R x_i + t, P(y_i)) = sum_(i=1)^N ( (R x_i + t - y_i)^T n_(y_i) )^2 $

At $y_1$, the tangent plane is drawn (dark red line) and the points of $cal(X)$ are orthogonally projected onto it (green segments). This allows the source points to "slide" freely along the target surface across iterations, eliminating the negative impact of multi-matching and ensuring faster convergence.

#figure(cetz.canvas(length: 1cm, {
  import cetz.draw: *

  let style-x = (fill: rgb("#ed7d31"), stroke: rgb("#2f528f") + 0.8pt)
  let style-y = (fill: rgb("#4472c4"), stroke: rgb("#2f528f") + 0.8pt)
  let r = 0.09

  let fx(x) = 1.2 * calc.sin(x * 1.1) + 1.4 - 0.12 * x
  let fy(x) = 1.3 * calc.sin(x * 1.1 + 0.2) + 0.4 - 0.18 * x

  let pts-x = range(0, 21).map(i => {
    let x = i * 0.28
    (x, fx(x))
  })
  
  let pts-y = range(0, 19).map(i => {
    let x = i * 0.30 - 0.1
    (x, fy(x))
  })

  // --- Nearest Neighbor Correspondences ---
  line(pts-x.at(4), pts-y.at(4), stroke: rgb("#333f50") + 1.5pt)
  line(pts-x.at(5), pts-y.at(4), stroke: rgb("#333f50") + 1.5pt)
  line(pts-x.at(16), pts-y.at(16), stroke: rgb("#333f50") + 1.5pt)
  line(pts-x.at(18), pts-y.at(16), stroke: rgb("#333f50") + 1.5pt)

  // --- Tangent Plane at y_1 ---
  // Calculate tangent vector around pts-y.at(4)
  let y1 = pts-y.at(4)
  let dx = pts-y.at(5).at(0) - pts-y.at(3).at(0)
  let dy = pts-y.at(5).at(1) - pts-y.at(3).at(1)
  let len = calc.sqrt(dx * dx + dy * dy)
  let tx = dx / len
  let ty = dy / len

  // Draw the tangent line segment
  let t-half = 0.65
  line(
    (y1.at(0) - tx * t-half, y1.at(1) - ty * t-half),
    (y1.at(0) + tx * t-half, y1.at(1) + ty * t-half),
    stroke: rgb("#7f2222") + 2pt
  )

  // --- Orthogonal Projections onto Tangent Plane ---
  for idx in (4, 5) {
    let p = pts-x.at(idx)
    let vx = p.at(0) - y1.at(0)
    let vy = p.at(1) - y1.at(1)
    let dot = vx * tx + vy * ty
    let proj = (y1.at(0) + dot * tx, y1.at(1) + dot * ty)
    
    // Green projection lines
    line(p, proj, stroke: rgb("#70ad47") + 1.5pt)
  }

  // --- Draw Points ---
  for p in pts-x {
    circle(p, radius: r, ..style-x)
  }
  for p in pts-y {
    circle(p, radius: r, ..style-y)
  }

  // --- Labels ---
  content((pts-x.at(4).at(0), pts-x.at(4).at(1) + 0.45), [$x_1$], anchor: "south")
  content((y1.at(0), y1.at(1) - 0.45), [$y_1$], anchor: "north")

  content((3.8, 1.5), align(left)[
    Solution: minimize \
    #text(fill: rgb("#70ad47"))[distance to the] \
    #text(fill: rgb("#7f2222"))[tangent plane]
  ], anchor: "west")
}))
== Feature-based methods

Feature-based methods establish correspondences across multiple views by extracting distinctive visual features from images, maintaining robustness even under significant appearance variations.

- *Rigid objects:* Employed when appearance changes (e.g., lighting or viewpoint shifts) complicate direct matching.
- *Non-rigid objects:* Often the *only* viable option, as purely geometric methods fail to capture complex deformations.

#figure(
  image("../images/5/6.png", width: 60%),
  caption: [Feature-based methods for establishing correspondences across multiple views of rigid and non-rigid objects],
)

=== Point-wise signature descriptors

The first step in feature-based methods is to extract *point-wise signature descriptors* from images. These descriptors encode local visual information around keypoints and are designed to be invariant to transformations such as rotation, scale, and illumination changes.

Formally, given a point in an image, we extract a feature vector—also referred to as an *embedding*—that characterizes its local neighborhood:

#figure(
  image("../images/5/7.png", width: 60%),
  caption: [Feature-based methods for establishing correspondences across multiple views of rigid and non-rigid objects.],
)

*Example of descriptor composition:*
For a given point, a descriptor vector can combine multiple cues, such as:
- *Color information:* The first 3 components representing the RGB values of the point.
- *Gradient & texture:* Subsequent components encoding a local Histogram of Oriented Gradients (HOG) computed in a small neighborhood.
- *Geometric cues:* Additional values representing the magnitude of the surface normal vector at that point, or other local image features.

Our objective is to map points—which typically lie in the $RR^2$ plane of each independent image—into a *common feature space* $RR^Q$ (where $Q$ is the descriptor dimension). In this shared space, points with similar descriptors are mapped to identical or closely located coordinates, such that:

#figure(
  image("../images/5/8.png", width: 100%),
  caption: [Mapping of points from image spaces ($RR^2$) into a common feature space ($RR^Q$).],
)<fig-5.1>

- *Corresponding points* (originating from the same physical location in 3D space) lie *close together*.
- *Non-corresponding points* (originating from different 3D locations) are pushed *far apart*.

As shown in @fig-5.1, we apply the same function—referred to as a *feature extractor*—to points sampled from different images. This function maps each point from its original image space ($RR^2$) into the common feature space ($RR^Q$), ensuring that corresponding points lie close together while non-corresponding points are pushed far apart.

By comparing the original views with the shared feature space in @fig-5.1, we can observe how the extractor captures semantic correspondences across non-rigid deformations:
- *Corresponding points:* The two points located on the tiger's front right leg (blue on the left, dark green on the right) represent the same physical part and are mapped to nearly identical locations in $RR^Q$.
- *Unrelated points:* The remaining sampled points (e.g., the back leg in red and the torso in blue) correspond to different body parts and are therefore mapped far apart in $RR^Q$.

Next, we search for the closest point in the feature space for each descriptor to establish correspondences. This is typically performed by computing the Euclidean distance between descriptors from different images and finding the *nearest neighbor* in $RR^Q$:

#figure(
  image("../images/5/9.png", width: 70%),
  caption: [Nearest-neighbor matching in the feature space via Euclidean distance.],
)

#note[
  A good descriptor should be:
  - *Effective* (discriminative enough to distinguish different features)
  - *Concise* (compact in dimensionality $Q$ for fast computation and matching)
  - *Repeatable* (consistent across different viewpoints, lighting, and deformations)

  The *properties of the descriptors* should be evaluated w.r.t. the kind of deformations that would be matched.
]

=== SHOT (Signature of Histograms of OrienTations)

SHOT is a 3D local descriptor designed to combine *signature* (spatial layout) and *histogram* (statistical distribution) information. Given a 3D keypoint $bold(p)$ on a surface:

#figure(
  image("../images/5/10.png", width: 50%)
)

+ *Local Support Region (Neighborhood):*
   First, we define a spherical neighborhood around $bold(p)$ of radius $R$
   
   #grid(
     columns: (1fr, 1fr),
     gutter: 10pt,
     figure(
       image("../images/5/11.png", width: 90%)
     ),
     figure(
       image("../images/5/12.png", width: 90%)
     ),
   )
   collecting all neighboring points $bold(p)_i$ whose Euclidean distance satisfies:
   $ d_i = norm(bold(p) - bold(p)_i) < R $

  
   #figure(
     image("../images/5/13.png", width: 50%)
   )

+ *Covariance Matrix & Local Reference Frame (LRF):*
   
  - Using the points $bold(p)_i$ within this neighborhood, we compute a distance-weighted *Covariance Matrix*:
   
   $ M = 1/(sum_(i:d_i < R)(R - d_i)) sum _(i:d_i < R)(R - d_i)(bold(p)_i - bold(p))(bold(p)_i - bold(p))^T $
   
  - From its *eigenvalues and eigenvectors* (with sign disambiguation), we define a repeatable *Local Reference Frame (LRF)* centered at $bold(p)$, which provides invariance to 3D rotations.

     #figure(
     image("../images/5/14.png", width: 50%),
   )


  #definition[Local Reference Frame (LRF)][
  A Local Reference Frame (LRF) is a local coordinate system defined around a keypoint in 3D space, typically established using the eigenvectors of the covariance matrix of neighboring points. It provides a consistent orientation for describing local geometric features, enabling rotation-invariant feature extraction and matching.]
+ *Spatial Subdivision (Bins):*
  Why do we need the LRF first? Imagine describing a 3D object using a spherical grid divided into slices. If the object rotates in 3D space while the grid stays fixed to the global scene axes $(X, Y, Z)$, the surface points would fall into different slices after every rotation. By computing the *Local Reference Frame (LRF)* first, we anchor a local triad of orthogonal axes $(bold(x), bold(y), bold(z))$ directly to the geometry around the keypoint $bold(p)$: whenever the object rotates, the LRF—and thus the grid—rotates rigidly along with it.

  #figure(
    image("../images/5/15.png", width: 30%),
  )

  Once the LRF axes are established and the support radius $R$ is fixed, we partition the spherical neighborhood into a coherent 3D grid of *spatial bins* using three spherical coordinates aligned with the LRF (radial, elevation, and azimuth).

  In the standard SHOT formulation, the 3D space around $bold(p)$ is subdivided into $32$ distinct spatial regions—yielding $8 times 2 times 2 = 32$ spatial bins—each contributing its own local histogram to the final descriptor of the point:

  #figure(
    image("../images/5/16.png", width: 100%),
  )

  The value of each bin is a weighted sum of $cos(theta_i)$ where $theta_i$ is the angle between the surface normal $bold(n)_i$ of each point $bold(p)_i$ and the radial direction of the bin. This captures the distribution of surface orientations within each spatial region, providing a rich geometric signature for the keypoint.

  #note[Because this grid is anchored to a repeatable LRF, neighboring points consistently fall into the exact same bins regardless of the object's 3D pose.]
+ *Local Orientation Histograms:*
   Finally, within each spatial bin, we compute a local histogram accumulating the orientations of the surface *normals* $bold(n)_i$ relative to the LRF axes:
#note[
  *Key Properties of SHOT:*
  - *Extrinsic nature:* SHOT is an extrinsic descriptor, meaning it depends on how the shape is embedded in 3D space.
  - *Local neighborhood analysis:* The descriptor characterizes a point $bold(p)$ by analyzing how the surface geometry behaves within its surrounding neighborhood.
  - *Need for the LRF:* To produce coherent descriptors for corresponding points and achieve invariance to rigid transformations, a repeatable Local Reference Frame (LRF) is essential.

  *Limitations & Role in Non-Rigid Settings:*
  - *Rigid transformations:* SHOT is invariant to 3D rotations and translations (thanks to the repeatable LRF) and robust to noise and clutter.
  - *Non-rigid deformations:* It is *not* invariant to non-rigid deformations, as bending or stretching alters both the local surface geometry and the distribution of surface normals within the support region.
  - *Practical role:* Despite this limitation, SHOT serves as a reliable building block for more complex descriptors or learning-based pipelines designed to handle non-rigid cases.
]

=== Laplace-Beltrami Operator and Isometries

#definition[Isometry][
  Given two metric spaces $(X, d_X)$ and $(Y, d_Y)$, an *isometry* is a bijective map $f: X -> Y$ that preserves geodesic distances between every pair of points:
  $ d_X(x, x') = d_Y(f(x), f(x')), quad forall x, x' in X $
]

#figure(
  image("../images/5/17.png", width: 40%),
  caption: [An isometric deformation preserves intrinsic geodesic distances along the surface despite changes in 3D pose.],
)

==== Introduction to intrinsic descriptors

If two shapes are isometric—meaning the transformation between them is an isometry (such as a human body or an animal bending without stretching or tearing)—their *intrinsic geometry* remains identical even though their extrinsic 3D embedding changes dramatically.

While extrinsic descriptors like SHOT fail under such non-rigid deformations, *intrinsic descriptors* derived from the *Laplace-Beltrami Operator (LBO)* rely solely on the surface's internal metric (geodesic distances and local curvature), making them naturally *invariant to isometric deformations*.

#definition[Laplace-Beltrami Operator (LBO)][
  The Laplace-Beltrami Operator (LBO) is a generalization of the Laplacian to functions defined on Riemannian manifolds. It captures the intrinsic geometry of a surface by measuring how functions diffuse over the manifold, and its eigenfunctions and eigenvalues encode fundamental geometric properties that are invariant under isometric transformations.]

  #definition[Reinmannian manifold][
  A Riemannian manifold is a smooth manifold equipped with a Riemannian metric, which allows for the measurement of lengths, angles, and areas on the manifold. This metric defines how distances are computed intrinsically, independent of the manifold's embedding in higher-dimensional space.]

  #definition[Manifold][
  A manifold is a topological space that locally resembles Euclidean space. Each point on a manifold has a neighborhood that is homeomorphic to an open subset of $RR^n$, allowing for the application of calculus and differential geometry.]

  #definition[Riemannian metric][
  A Riemannian metric is a smoothly varying inner product defined on the tangent space of a Riemannian manifold. It allows for the measurement of lengths, angles, and areas on the manifold, enabling the definition of geodesic distances and curvature.]

  Any quantity derived from LBO is invariant to isometry.

  ==== Heat diffusion 
  #definition[Reimannian surface][
  A Riemannian surface is a smooth manifold equipped with a Riemannian metric, which allows for the measurement of lengths, angles, and areas on the surface. This metric defines how distances are computed intrinsically, independent of the surface's embedding in 3D space.]


  Let $cal(X)$ be a Riemannian surface, and let $u(x, t)$ denote the amount of heat at a point $x in cal(X)$ at time $t in RR$.

  #figure(
  image("../images/5/18.png", width: 30%)
  )

  Given an initial distribution $u_0$ of heat on $cal(X)$ at time $t = 0$:
  $ u_0(x) = u(x, 0) $

*Heat diffusion equation:*
From physics, we know that heat diffuses over time according to the *heat equation*:
$ underbrace(laplace_cal(X) u(x,t), "derivative in space") = - underbrace((partial u(x,t)) / (partial t), "derivative in time") $
where:
- $u(x, t)$ is the scalar field representing the amount of heat (temperature) at point $x in cal(X)$ at time $t$.
- $laplace_cal(X)$ is the *Laplace-Beltrami operator* defined on the Riemannian surface $cal(X)$.
- $(partial u(x,t)) / (partial t)$ is the rate of change of heat over time.

There exists a fundamental solution called the *heat kernel*, $ k_t: cal(X) times cal(X) -> RR $ where for a unit heat source placed at point $ y in cal(X) "at " t = 0, k_t(x, y) $ represents the amount of heat transferred to point $x$ at time $t$.

Using this kernel, the *heat diffusion operator* $H_t$ applied to any initial heat distribution $ f: cal(X) -> RR $ (with $f = u_0$) gives the temperature at point $x$ at time $t$:
$ H_t f(x) = integral_cal(X) k_t(x, y) f(y) dif mu(y) $
where $dif mu(y)$ denotes the surface area measure on $cal(X)$.

#figure(
  image("../images/5/19.png", width: 50%)
)

*Heat Diffusion Solution:*
For an initial Dirac delta distribution of heat $delta_x$ concentrated at a point $x in cal(X)$ at $t = 0$, the heat kernel admits the explicit spectral expansion:
$ k_t(x, y) = sum_(l=0)^(infinity) e^(-t lambda_l) phi_l(x) phi_l(y) $
where $lambda_l$ and $phi_l$ are the $l$-th eigenvalue and eigenfunction of the Laplace-Beltrami operator $laplace_cal(X)$, respectively.

*Intuition behind the formula (Spectral Interpretation):*
This decomposition can be understood as a Fourier-like expansion on the curved surface $cal(X)$, where each component has a clear geometric and physical meaning:
- *Eigenvalues $lambda_l$ (Spatial frequencies):* Ordered as $0 = lambda_0 < lambda_1 <= lambda_2 <= dots$, they act as generalized frequencies on the manifold—small $lambda_l$ correspond to smooth, global variations, while large $lambda_l$ capture fine, high-frequency local details.
- *Eigenfunctions $phi_l(x) phi_l(y)$ (Harmonic basis):* The eigenfunctions form an orthonormal basis of intrinsic standing waves on $cal(X)$; the product $phi_l(x)phi_l(y)$ measures how strongly points $x$ and $y$ are coupled at frequency $lambda_l$.
- *Exponential decay $e^(-t lambda_l)$ (Low-pass time filter):* The time parameter $t$ controls the scale of analysis by damping high-frequency modes:
  - *Small $t$ (local scale):* High-frequency terms ($lambda_l$ large) still contribute significantly, keeping heat concentrated near $x$ and capturing fine local geometry.
  - *Large $t$ (global scale):* High-frequency terms decay rapidly to zero, leaving only low-frequency modes and yielding a smooth, global heat distribution across the entire surface.

#figure(
  image("../images/5/20.png", width: 100%),
  caption: [Heat diffusion from a point source at increasing time scales $t$: small $t$ captures local geometry, while large $t$ yields a smooth global distribution.],
)

Increasing the time parameter $t$ therefore acts as a multi-scale smoothing mechanism as heat diffuses further across the surface. Crucially, because both $lambda_l$ and $phi_l$ depend solely on the intrinsic Laplace-Beltrami operator $laplace_cal(X)$, the heat kernel $k_t(x, y)$ is *completely invariant under isometric deformations*.

==== HKS: Heat Kernel Signature

While the full heat kernel $k_t(x, y)$ depends on pairs of points, we can define a compact *point-wise descriptor* by evaluating the kernel at the same point ($y = x$).

For an initial Dirac delta distribution of heat $delta_x$ concentrated at $x in cal(X)$, the *diagonal heat kernel* is given by:
$ k_t(x, x) = sum_(l=0)^(infinity) e^(-t lambda_l) phi_l(x) phi_l(x) = sum_(l=0)^(infinity) e^(-t lambda_l) phi_l^2(x) $

*Physical meaning:* $k_t(x, x)$ measures the *amount of heat remaining at point $x$* after time $t in RR$. Intuitively, how fast heat dissipates away from $x$ depends directly on the local curvature around $x$ (for instance, heat stays trapped longer at sharp tips or high-curvature regions than on flat areas).

By sampling $k_t(x, x)$ across an ordered sequence of $Q$ time scales $t_1 < t_2 < dots < t_Q in RR$, we construct the *Heat Kernel Signature (HKS)* at point $x in cal(X)$:
$ "HKS"(x) = [k_(t_1)(x, x), k_(t_2)(x, x), dots, k_(t_Q)(x, x)] in RR^Q $

#note[
  *Why HKS works as an intrinsic point descriptor:*
  - *Multi-scale geometry:* Small time values ($t_1$) capture fine local curvature around $x$, while larger time values ($t_Q$) capture broader, global neighborhood structure.
  - *Isometric invariance:* Since $k_t(x, x)$ is built purely from the eigenvalues $lambda_l$ and squared eigenfunctions $phi_l^2(x)$ of $laplace_cal(X)$, $"HKS"(x)$ is *strictly invariant under isometric deformations* and naturally avoids any sign ambiguity of the eigenfunctions ($phi_l^2(x) = (-phi_l(x))^2$).
  - *Conciseness:* Instead of storing a pairwise matrix over all points, each point $x$ is mapped directly to a compact $Q$-dimensional embedding vector in $RR^Q$.
]

*Example of Isometric Correspondence via HKS:*
To find the correspondence for a query point $p$ selected on a source mesh (@fig-5.2, left), we compute the Euclidean distance between its descriptor $"HKS"(p)$ and the descriptors $"HKS"(x)$ of all points $x$ on a deformed target pose (@fig-5.2, right):

$ d_"HKS"(p, x) = norm("HKS"(p) - "HKS"(x))_2 $

#figure(
  image("../images/5/21.png", width: 70%),
  caption: [HKS descriptor distance from query point $p$ across an isometric deformation.],
)<fig-5.2>

As shown by the color-coded distance levels, the lowest descriptor distance concentrates sharply around the true corresponding anatomical location on the chest ($< 0.02$), while increasing smoothly along the torso and limbs ($> 0.5$ at the extremities). This confirms that HKS remains consistent across non-rigid isometric deformations.

==== Evaluation: Cumulative Error Curve

To quantitatively evaluate the accuracy of predicted correspondences between two shapes $cal(X)$ and $cal(Y)$, we use the *Cumulative Error Curve* (standard in shape matching benchmarks).

Given a ground-truth map $f^*: cal(X) -> cal(Y)$ and a predicted correspondence $f: cal(X) -> cal(Y)$, the normalized *geodesic error* for each point $x in cal(X)$ is defined as:
$ epsilon(x) = (d_cal(Y)(f(x), f^*(x))) / ("diam"(cal(Y))) $
where $d_cal(Y)$ is the geodesic distance along the target surface and $"diam"(cal(Y))$ is the geodesic diameter of the shape (used to make the error scale-invariant).

#figure(
  image("../images/5/22.png", width: 70%),
  caption: [Cumulative error curve plotting the percentage of matched points against the normalized geodesic error threshold.],
)

*How to read the curve:*
- *Horizontal axis (Geodesic error):* Represents a normalized distance threshold $tau$ (as a fraction of the shape's diameter).
- *Vertical axis (% Correspondences):* Indicates the cumulative percentage of points whose geodesic error falls below that threshold ($epsilon(x) <= tau$).
- *Example point $p = (0.25, 85)$:* Means that *85% of the points* are matched with a geodesic error smaller than *0.25 (25%) of the shape's diameter*.

#note[
  *Interpretation:* The steeper the curve rises near the origin ($epsilon = 0$) and the higher it stays overall, the more accurate the matching method is. Ideally, a perfect correspondence method would be a horizontal line at $100\%$ starting right at $epsilon = 0$.
]

== Other data-driven methods
The data-driven approaches seem well-suited to solve the point-to-point matching problem.

In the last years family of approaches based on *deep learning* have been proposed to learn a mapping from the input data to a feature space where the correspondences can be established.
=== Geometric deep learning
This approach is based on the idea of learning a mapping from the input data to a feature space where the correspondences can be established. The main idea is to use a neural network to learn a function that maps points from the input space to a feature space where the correspondences can be established.

#figure(
  image("../images/5/23.png", width: 80%)
)
#figure(
  image("../images/5/24.png", width: 100%)
)

=== Convolutional methods
Convolutional methods are based on the idea of using convolutional neural networks (CNNs) to learn a mapping from the input data to a feature space where the correspondences can be established. The main idea is to use a CNN to learn a function that maps points from the input space to a feature space where the correspondences can be established.
#figure(
  image("../images/5/25.png", width: 80%)
)

== Image Coordinates of Corresponding Points: Disparity

In stereo vision, *disparity* measures the displacement in image coordinates between two corresponding points across the left and right image planes.

*1. General Case ("Non-Rectified Cameras"):*
When the cameras are not rectified:
- Optical axes are *not* parallel.
- Epipolar lines are *not* horizontal (corresponding points do not share the same vertical $v/y$ coordinate).

In this setting, disparity is a *2D vector function* with *two components* depending on $(u, v)$:
$ bold(d)(u, v) = (Delta u(u, v), Delta v(u, v)) $
Given a point $(u_A, v_A)$ in the first image, its corresponding point $(u_B, v_B)$ in the second image has coordinates:
$ cases(
  u_B = u_A + Delta u(u_A, v_A),
  v_B = v_A + Delta v(u_A, v_A)
) $

*2. Rectified Case ("Rectified Cameras"):*
When the stereo pair is rectified (optical axes are parallel and image planes are coplanar, so epipolar lines are horizontal and share the same $v/y$ coordinate), disparity reduces to a *scalar function* with *one component*:
$ d(u, v) = Delta(u, v) $
Given a point $(u_A, v_A)$, its corresponding point $(u_B, v_B)$ lies on the exact same scanline ($v_B = v_A$):
$ cases(
  u_B = u_A + Delta(u_A, v_A),
  v_B = v_A
) $