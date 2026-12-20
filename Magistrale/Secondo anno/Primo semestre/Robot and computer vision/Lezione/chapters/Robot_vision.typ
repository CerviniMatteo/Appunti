#import "@preview/scholia:0.1.0": *
#show: scholia.with()
#import "@preview/cetz:0.5.3" as cetz
= Robot Vision

Robot vision is the field of study dedicated to designing and implementing systems that enable robots to perceive, interpret, and understand their environment through visual information.

One of the primary challenges in robot vision—a task that humans perform effortlessly—is establishing accurate point correspondences in 3D space across objects that undergo variations in pose, rotation, scale, non-rigid deformation, and illumination:

#figure(
  image("../images/5/1.png", width: 45%),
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

==== Nearest-neighbor correspondences

For each point $x_i$ in the moving curve $X$, find its closest point $y_i$ in the reference curve $Y$, according to the Euclidean distance.

==== Rotation and translation estimation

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

== Introduction to Observer localization
Observer localization is the process of determining the position and orientation of a robot or camera in a known environment. It is a fundamental problem in robotics and computer vision, as it allows the observer to understand its location relative to the surrounding world.


=== The intrinsic reference frame of a curve in 3D

A curve in three-dimensional space does not generally follow a straight path or remain confined to a single plane. As we move along it, its direction changes and, in general, the plane in which it bends also changes.

To describe this local geometric behaviour, we introduce the *intrinsic reference frame*, a coordinate system that moves along the curve and adapts to its geometry.

Unlike a fixed Cartesian reference frame, this local frame is defined directly by the curve itself. It allows us to describe its direction, bending and twisting at every point, independently of the particular coordinate system used to represent it.

#definition[Osculating Circle][
Before defining the intrinsic reference frame, we first consider how a curve behaves locally around a point.

At any point $P$ of a sufficiently smooth curve with non-zero curvature, the *osculating circle* is the circle that best approximates the curve locally.

It is characterized by three properties:

- *Position:* it passes through the point $P$.
- *Tangency:* it shares the same tangent line as the curve at $P$.
- *Curvature:* it has the same curvature as the curve at $P$.

#figure(
  cetz.canvas(length: 1.1cm, {
    import cetz.draw: *

    // 1. Curva C (apertura verso l'alto, tangente al cerchio in P(0,0))
    // Con raggio r = 1.5, il cerchio osculatore ha equazione approssimata y = x^2 / 3
    bezier(
      (-1.9, 1.7),
      (-0.35, 0),
      (-0.85, 0),
      (-1.3, 0.55),
      stroke: (paint: black, thickness: 1pt)
    )
    bezier(
      (0, 0),
      (2.2, 0.85),
      (0.7, 0),
      (1.4, 0.35),
      stroke: (paint: black, thickness: 1pt)
    )

    // 2. Cerchio osculatore (sopra la curva, centro in (0, 1.5), raggio 1.5)
    circle(
      (0, 1.5),
      radius: 1.5,
      stroke: (paint: rgb("#1D4ED8"), thickness: 1pt)
    )

    // 3. Retta tangente orizzontale in P
    line(
      (-1.4, 0),
      (1.4, 0),
      stroke: (paint: rgb("#3B82F6"), thickness: 0.9pt)
    )

    // 4. Simbolo dell'angolo retto in P
    rect(
      (0, 0),
      (0.18, 0.18),
      stroke: (paint: rgb("#DC2626"), thickness: 0.8pt)
    )

    // 5. Vettore raggio r dal punto P al centro di curvatura
    line(
      (0, 0),
      (0, 1.44),
      stroke: (paint: rgb("#DC2626"), thickness: 1.1pt),
      mark: (end: ">", fill: rgb("#DC2626"), scale: 0.8)
    )

    // 6. Punti P (nero) e centro (rosso)
    circle((0, 0), radius: 0.045, fill: black)
    circle((0, 1.5), radius: 0.045, fill: rgb("#DC2626"))

    // 7. Etichette
    content((-2.1, 1.6), [$C$])
    content((-0, -0.25), [$P$])
    content((0.28, 0.78), text(fill: rgb("#DC2626"))[$r$])
  }),
  caption: [Curve $C$ and its osculating circle at point $P$, showing the tangent line, radius of curvature $r$, and center of curvature.],
)

The centre of the osculating circle is called the *centre of curvature*, while its radius $R$ is called the *radius of curvature*.
]

#block(
  breakable: true,
  fill: palettes.light.def.transparentize(90%),
  stroke: (left: 2.5pt + palettes.light.def),
  inset: 12pt,
)[
The centre lies along the principal normal direction, at a distance $R$ from the point $P$. The osculating circle is contained in the *osculating plane*, which describes the local plane in which the curve bends.


The osculating circle therefore provides a local circular approximation of the curve. Its radius describes how sharply the curve bends: a small radius corresponds to a sharp bend, whereas a large radius corresponds to a smoother trajectory.

This geometric construction provides the basis for defining the local directions of the intrinsic reference frame.
]

Having introduced the osculating circle, we can now define a reference frame that follows the geometry of the curve.


#definition[Intrinsic Reference Frame (Frenet–Serret Frame)][
The *intrinsic reference frame*, also known as the *Frenet–Serret frame* or *TNB frame*, is a local moving orthonormal coordinate system attached to a regular curve in three-dimensional space.

Let a spatial curve be parametrized by its position vector:

$
bold(r)(t) =
mat(
  x(t);
  y(t);
  z(t)
)
$

where $t$ is a parameter that identifies each point along the curve, and $bold(r)(t)$ is the position vector of the corresponding point with respect to the chosen coordinate origin.

As the parameter $t$ varies, the position vector describes the curve in three-dimensional space. Its derivative $bold(r)'(t)$ is tangent to the curve and describes how the position vector changes with respect to $t$. Its magnitude represents the rate at which the curve is traversed.

To describe the geometry of the curve independently of the parameterization, we introduce the *arc length* $s$, which measures the distance travelled along the curve from a reference point. It is defined by:

$
s(t) = integral_0^t norm(bold(r)'(u)) dif u
$

The quantity $bold(r)'(u)$ is the derivative of the position vector with respect to the parameter $u$, while $norm(bold(r)'(u))$ represents the corresponding rate of change of position. Integrating this quantity from $0$ to $t$ gives the accumulated arc length along the curve, from the reference point $bold(r)(0)$ to the current point $bold(r)(t)$.

This change of parameter is valid because the curve is regular, meaning that its derivative never vanishes:

$
bold(r)'(t) eq.not bold(0)
$

Using arc length as parameter allows us to describe how the frame changes with respect to the actual distance travelled along the curve, rather than with respect to an arbitrary parameter.
]

At a regular point $P$ with non-zero curvature, the *intrinsic reference frame* is formed by three mutually perpendicular unit vectors.

#definition[The Three Unit Basis Vectors][
The three vectors are obtained from the local geometry of the curve and the osculating circle:

- *Unit Tangent Vector ($bold(T)$):* points along the tangent line to the curve in the direction of motion. It describes the instantaneous direction of the curve.

  $
  bold(T)(s) =
  (dif bold(r)) / (dif s)
  =
  (bold(r)'(t)) / norm(bold(r)'(t))
  $

- *Principal Unit Normal Vector ($bold(N)$):* points towards the centre of curvature of the osculating circle. It indicates the direction in which the curve is bending.

  $
  bold(N)(s) =
  frac(
    bold(T)'(s),
    norm(bold(T)'(s))
  )
  $

- *Unit Binormal Vector ($bold(B)$):* is perpendicular to both the tangent and principal normal vectors. It completes the right-handed orthonormal reference frame.

  $
  bold(B)(s) = bold(T)(s) times bold(N)(s)
  $

The three vectors form an orthonormal basis:

$
bold(T) dot bold(N) = 0
quad
bold(T) dot bold(B) = 0
quad
bold(N) dot bold(B) = 0
$

$
norm(bold(T)) = norm(bold(N)) = norm(bold(B)) = 1
$

Together, these vectors define three local coordinate directions:

- $bold(T)$ describes the direction in which we move along the curve.
- $bold(N)$ describes the direction towards which the curve bends.
- $bold(B)$ describes the direction perpendicular to the plane containing the local bend.

Consequently, any local direction can be expressed as a combination of these three basis vectors. Since the frame moves along the curve, it provides a natural way to describe the changing orientation of the curve at each point.
]

The three basis vectors also define three mutually perpendicular planes passing through the point $P$.

#definition[Local Planes Defined by the Frame][

These planes provide different geometric perspectives on the curve:

- *Osculating Plane:* spanned by $bold(T)$ and $bold(N)$. It contains the osculating circle and describes the local plane in which the curve bends.

- *Normal Plane:* spanned by $bold(N)$ and $bold(B)$. It is perpendicular to the tangent vector $bold(T)$.

- *Rectifying Plane:* spanned by $bold(T)$ and $bold(B)$. It is perpendicular to the principal normal vector $bold(N)$.

The osculating plane is particularly important because it contains the local circular approximation of the curve. As we move along a spatial curve, this plane may change its orientation, revealing how the curve twists in three-dimensional space.
]

The intrinsic reference frame is not fixed: as the point $P$ moves along the curve, its three basis vectors continuously change their orientation.

To describe this evolution, we introduce two scalar quantities: *curvature* and *torsion*. Together, they characterize the local bending and twisting behaviour of a sufficiently smooth spatial curve.

#definition[Curvature ($kappa$)][
Curvature measures how rapidly the direction of the tangent vector changes along the curve. It is defined as the magnitude of the derivative of the unit tangent vector with respect to arc length:

$
kappa(s) =
norm(
  (dif bold(T)(s)) / (dif s)
)
$

Equivalently, it represents the reciprocal of the radius of the osculating circle:

$
kappa = 1 / R
$

A high curvature corresponds to a sharp bend and a small radius of curvature, whereas a low curvature corresponds to a smoother bend and a larger radius.

For a general parametrization $bold(r)(t)$, curvature can also be computed as:

$
kappa(t) =

  norm(bold(r)'(t) times bold(r)''(t))/
  norm(bold(r)'(t))^3
$

For a straight line, the curvature is zero and the radius of curvature tends to infinity.

Geometrically, curvature describes how quickly the tangent vector rotates towards the principal normal direction as we move along the curve. It therefore determines how the curve bends within its osculating plane.
]

#definition[Torsion ($tau$)][

While curvature describes how the curve bends, it does not completely describe its three-dimensional shape. In fact, a curve can also change the orientation of its osculating plane as it progresses through space.

*Torsion* measures how rapidly the osculating plane rotates around the tangent vector as the point moves along the curve.

In other words, it describes how the curve twists out of its current osculating plane, measuring its deviation from planar behaviour.

It can be expressed through the variation of the binormal vector:

$
tau(s) =
- (dif bold(B)(s)) / (dif s) dot bold(N)(s)
$

A zero torsion indicates that the osculating plane does not rotate along the curve, meaning that the curve is planar. A non-zero torsion indicates that the curve twists in three-dimensional space.
]

Therefore, *curvature* and *torsion* describe two complementary aspects of a curve: 
- Curvature determines how much it bends, 
- While torsion determines how much it twists.

#definition[Frenet–Serret Formulas][
The previous quantities can be combined to describe the complete evolution of the intrinsic reference frame.


The *Frenet–Serret formulas* express the derivatives of the three basis vectors with respect to arc length:

$
(dif bold(T)) / (dif s) = kappa bold(N)
$
]
#block(
  breakable: true,
  fill: palettes.light.def.transparentize(90%),
  stroke: (left: 2.5pt + palettes.light.def),
  inset: 12pt,
)[
$
(dif bold(N)) / (dif s) =
-kappa bold(T) + tau bold(B)
$

$
(dif bold(B)) / (dif s) = -tau bold(N)
$

These equations describe how the intrinsic reference frame rotates as it moves along the curve:

- Curvature controls the rotation of the tangent and principal normal vectors within the osculating plane.
- Torsion controls the rotation of the osculating plane around the tangent vector.

The Frenet–Serret formulas therefore provide a complete local description of the orientation changes of the frame along a regular curve with non-zero curvature.
]

The intrinsic reference frame provides a natural way to describe the geometry of a spatial curve without relying on a fixed global coordinate system.

By expressing directions and geometric quantities relative to the moving frame, we can analyse the local orientation, bending and twisting of a curve.

This representation is particularly useful in differential geometry, computer graphics, trajectory generation and robotics. 
#example[In robotics, it can be used to describe the orientation of a robot moving along a spatial path, while curvature and torsion provide information about the geometric characteristics of that path.
]
#remark[
In summary, the *Frenet–Serret frame* allows us to describe not only where a curve is located, but also how it is oriented, how it bends and how it twists as we move along it.
]


=== Introduction to Robot Motion Models and Kinematic Configuration

Robot motion models describe how a robot's state changes as a
consequence of control actions. They represent the *state transition
probability*:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
$

This probability distribution plays a fundamental role in the
*prediction step* of the Bayes filter, as it describes the possible
states the robot may reach after executing a control action.

Unlike deterministic kinematics, probabilistic robotics accounts
for uncertainty in the outcome of motion. Such uncertainty may
arise from:
- Control noise and inaccuracies in the robot's actuators.
- Unmodeled external effects and environmental interactions.
- Imperfections in the motion model itself.

Consequently, instead of predicting a single resulting state,
the motion model describes a probability distribution over
the possible resulting states.

The models considered in this section focus on mobile robots
operating in planar environments. Although more sophisticated
models, such as robot dynamics, are possible, probabilistic
kinematics has proven particularly effective in practical
mobile robotics applications.

#note[An important observation is that accurately characterizing
every source of uncertainty is not always necessary. In practice,
overestimating uncertainty can improve robustness against
unmodeled effects and violations of the Markov assumptions.]


==== Robot Pose

Kinematics describes how control actions affect the configuration
of a robot.

A rigid body in three-dimensional space can be described by
six variables:
- Three Cartesian coordinates: $x, y, z$.
- Three orientation angles: roll, pitch and yaw.

For mobile robots operating in a planar environment, the
configuration can be simplified to three variables, collectively
called the *pose*:

$
bold(x) =
mat(
  x;
  y;
  theta
)
$

where:
- $x, y$ represent the robot's position in the global coordinate
  system.
- $theta$ represents its angular orientation.

The orientation is also referred to as *bearing* or *heading
direction*.

The heading angle is measured counterclockwise from the
positive global $x$-axis:
- $theta = 0$: the robot points along the positive $x$-axis.
- $theta = pi/2$: the robot points along the positive $y$-axis.

#figure(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    // Coordinate del robot e angolo di heading
    let rx = 2.6
    let ry = 2.1
    let r = 0.65
    let theta_ang = 120deg

    // 1. Sistema di riferimento globale (assi x e y)
    line((0, 0), (5.5, 0), stroke: 0.9pt + black, mark: (end: ">", fill: black))
    line((0, 0), (0, 3.6), stroke: 0.9pt + black, mark: (end: ">", fill: black))
    
    // Origine
    circle((0, 0), radius: 0.05, fill: black)
    content((0, -0.3), [$chevron.l 0, 0 chevron.r$])
    content((5.7, 0), [$x$])
    content((0, 3.8), [$y$])

    // 2. Proiezioni tratteggiate sugli assi x e y
    line((rx, 0), (rx, ry), stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"))
    line((0, ry), (rx, ry), stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"))
    content((rx, -0.3), [$x$])
    content((-0.3, ry), [$y$])

    // 3. Corpo del robot (cerchio spesso) e segmento interno di heading
    circle((rx, ry), radius: r, stroke: 2.5pt + rgb("#7A4E9D"), fill: rgb("#C9B6E4").transparentize(65%))
    line(
      (rx, ry),
      (rx + r * calc.cos(theta_ang), ry + r * calc.sin(theta_ang)),
      stroke: 1.8pt + rgb("#7A4E9D")
    )

    // 4. Linea di estensione fino all'asse x per mostrare l'angolo theta
    // Intersezione della retta passante per (rx, ry) con inclinazione theta sull'asse y = 0
    let ix = rx - ry / calc.tan(theta_ang)
    line((rx, ry), (ix, 0), stroke: 0.8pt + rgb("#40916C"))

    // Arco dell'angolo theta sull'asse x
    arc(
      (ix+0.75, 0),
      start: 0deg,
      stop: theta_ang,
      radius: 0.75,
      stroke: 0.9pt + rgb("#40916C")
    )
    content((ix + 0.2, 0.35), [$ theta $])

    // 5. Puntatore alla posizione (x, y) del centro del robot
    circle((rx, ry), radius: 0.05, fill: black)
    line((rx + 1.1, ry), (rx + 0.1, ry), stroke: 0.8pt + black, mark: (end: ">"))
    content((rx + 1.65, ry), [$chevron.l x, y chevron.r$])
  }),
  caption: [Robot pose in a global coordinate system. The position is described by $chevron.l x, y chevron.r$, while $theta$ determines the heading direction.]
)

==== Location

A *location* describes the position of an object without considering
its orientation.

It is therefore represented by a two-dimensional vector:

$
bold(l) =
mat(
  x;
  y
)
$

The distinction between pose and location is important when
describing the robot and its environment:
- *Pose*: position and orientation of the robot.
- *Location*: position of an object, without orientation.

The pose of the robot and the locations of objects in the
environment can jointly constitute the kinematic state
$bold(x)_t$ of the robot-environment system.

== Structure from Motion (SfM)

If we want to reconstruct a three-dimensional scene using two different cameras, simply capturing two images is not enough; we need a dedicated processing step to perceive depth and solidity—a principle known as *stereoscopy*.

Just like the human visual system, achieving 3D reconstruction requires:
- *Two simultaneous views:* Acquiring two images at the exact same instant from two distinct points of view (analogous to our two eyes).
- *Computational processing:* Combining and analyzing the visual information from both viewpoints to infer depth (analogous to how the brain processes signals through the optic chiasm).

Stereoscopy is not the only way to perceive depth. We can also reconstruct a 3D scene using a single moving camera—an approach known as *Structure from Motion* (SfM), sometimes referred to as *Structure and Motion*. Instead of relying on simultaneous views from separate sensors, SfM estimates both the 3D structure of the scene and the camera's trajectory by:
- *Capturing multiple images:* Acquiring two or more frames of the same static scene.
- *Sequential acquisition:* Taking these images at different moments in time rather than simultaneously.
- *Camera displacement:* Moving the camera so each frame is captured from a distinct position and angle.
- *Computational processing:* Matching features across the sequential frames and triangulating their 3D coordinates while simultaneously solving for the camera's motion.

#figure(
  cetz.canvas({
    import cetz.draw: *

    // 1. 3D Scene / Building wireframe (stylized classical facade)
    let b-color = luma(150)
    // Base & Steps
    rect((-1.8, 1.8), (1.8, 3.2), stroke: 0.8pt + b-color, fill: luma(248))
    line((-0.6, 1.8), (-0.6, 1.3), (0.6, 1.3), (0.6, 1.8), stroke: 0.7pt + b-color)
    line((-0.5, 1.63), (0.5, 1.63), stroke: 0.5pt + b-color)
    line((-0.55, 1.46), (0.55, 1.46), stroke: 0.5pt + b-color)
    
    // Roof / Pediment & Columns
    line((-1.95, 3.2), (0, 3.85), (1.95, 3.2), close: true, stroke: 0.8pt + b-color, fill: luma(242))
    for x in (-1.4, -0.9, -0.4, 0.4, 0.9, 1.4) {
      line((x, 1.8), (x, 3.2), stroke: 0.7pt + b-color)
    }
    // Central Archway
    rect((-0.25, 1.8), (0.25, 2.55), stroke: 0.8pt + b-color, fill: white)

    // Key 3D feature point on the structure
    let target = (0, 2.65)
    circle(target, radius: 0.06, fill: purple, stroke: none)

    // 2. Curved Motion Trajectory Arrow
    bezier(
      (-3.3, 0.35), (3.3, 0.35),
      (-1.2, -0.55), (1.2, -0.55),
      stroke: (paint: rgb("#3b66bc"), thickness: 2.5pt),
      mark: (end: ">", fill: rgb("#3b66bc"), scale: 0.8)
    )
    content((0, -0.55), text(fill: rgb("#3b66bc"), weight: "bold", size: 10pt)[motion])

    // 3. Helper function to draw a camera frustum & image plane
    let draw-camera(cx, cy, tilt, proj-offset) = {
      group({
        translate((cx, cy))
        rotate(tilt)

        // Camera optical center (apex)
        let apex = (0, -0.35)
        
        // Image plane corners
        let tl = (-0.55, 0.35)
        let tr = (0.55, 0.35)
        let br = (0.55, -0.05)
        let bl = (-0.55, -0.05)

        // Frustum pyramid lines
        line(apex, tl, stroke: 0.6pt + gray)
        line(apex, tr, stroke: 0.6pt + gray)
        line(apex, br, stroke: 0.6pt + gray)
        line(apex, bl, stroke: 0.6pt + gray)

        // Image plane rectangle
        rect(bl, tr, fill: rgb(235, 245, 255, 180), stroke: 0.8pt + rgb("#4a77b5"))

        // Epipolar / feature matching line on image plane
        line((-0.45, 0.25), (0.45, 0.05), stroke: 0.8pt + rgb("#b83b70"))

        // Projected 2D point on image plane
        let img-pt = (proj-offset, 0.15)
        circle(img-pt, radius: 0.04, fill: purple, stroke: none)
        
        // Save anchor for projection ray
        anchor("pt", img-pt)
      }, name: "cam")
    }

    // Draw 4 camera poses along the motion arc
    let poses = (
      (x: -2.6, y: 0.55, angle: -24deg, off: 0.22),
      (x: -0.9, y: 0.22, angle: -8deg,  off: 0.08),
      (x:  0.9, y: 0.22, angle:  8deg,  off: -0.08),
      (x:  2.6, y: 0.55, angle:  24deg, off: -0.22),
    )

    for (i, p) in poses.enumerate() {
      draw-camera(p.x, p.y, p.angle, p.off)
      // Projection ray from 3D feature point through the image plane
      line(target, "cam.pt", stroke: (paint: purple.lighten(30%), thickness: 0.6pt, dash: "dashed"))
    }
  }),
  caption: [3D reconstruction via Structure from Motion using a single moving camera.]
)

#figure(
  cetz.canvas({
    import cetz.draw: *
    scale(1.2)

    let c-gray = luma(90)
    let c-text = luma(45)

    // Helper function to draw a 3D camera frustum pointing toward a target
    let draw-frustum(apex, angle, s: 1.0, name: none) = {
      group(name: name, {
        translate(apex)
        rotate(angle)
        scale(s)

        // Base of the frustum (image plane corners in isometric/perspective view)
        let tl = (-0.65,  0.30)
        let tr = (-0.42,  0.14)
        let br = (-0.42, -0.34)
        let bl = (-0.65, -0.18)

        // Draw back edges first
        line((0, 0), tl, stroke: 0.9pt + c-gray)
        line((0, 0), bl, stroke: 0.9pt + c-gray)
        line(tl, bl, stroke: 0.9pt + c-gray)
        line(tl, tr, stroke: 0.9pt + c-gray)
        line(bl, br, stroke: 0.9pt + c-gray)

        // Front edge & front rays
        line(tr, br, stroke: 0.9pt + c-gray)
        line((0, 0), tr, stroke: 0.9pt + c-gray)
        line((0, 0), br, stroke: 0.9pt + c-gray)

        // Optical center dot at the apex
        circle((0, 0), radius: 0.08, fill: c-gray, stroke: none)
        anchor("apex", (0, 0))
        anchor("bottom", (-0.52, -0.35))
      })
    }

    // ==========================================
    // LEFT SIDE: Stereo Vision
    // ==========================================
    let p-stereo = (-1.3, 2.2)
    let c1-s = (-3.6, 0.75)
    let c2-s = (-2.1, 0.75)

    // 3D Target point
    circle(p-stereo, radius: 0.08, fill: c-gray, stroke: none)

    // Projection rays & physical baseline
    line(c1-s, p-stereo, stroke: 0.9pt + c-gray)
    line(c2-s, p-stereo, stroke: 0.9pt + c-gray)
    line(c1-s, c2-s, stroke: 0.9pt + c-gray)

    // Two cameras
    draw-frustum(c1-s, 32deg)
    draw-frustum(c2-s, 58deg)

    // Left Text Block
    content((-5.2, -0.4), anchor: "north-west", text(size: 10pt, weight: "light", fill: c-text)[
      #text(fill: palettes.light.def)[*Stereo Vision*]
      #v(0.3em)
      #box(width: 4.5cm)[
        Calculates depth using two simultaneous cameras separated by a known physical baseline.
      ]
    ])

    // ==========================================
    // CENTER VERTICAL DIVIDER
    // ==========================================
    line((0, 2.5), (0, -3.1), stroke: 0.9pt + c-gray)

    // ==========================================
    // RIGHT SIDE: Structure from Motion (SfM)
    // ==========================================
    let p-sfm = (4.7, 2.2)
    let c1-m = (2.1, 1.15)
    let c2-m = (3.8, 0.85)

    // 3D Target point
    circle(p-sfm, radius: 0.08, fill: c-gray, stroke: none)

    // Projection rays (no rigid physical baseline)
    line(c1-m, p-sfm, stroke: 0.9pt + c-gray)
    line(c2-m, p-sfm, stroke: 0.9pt + c-gray)

    // Two camera poses at t1 and t2
    draw-frustum(c1-m, 22deg, name: "cam1")
    draw-frustum(c2-m, 55deg, name: "cam2")

    // Labels t1 and t2
    content((1.35, 0.35), text(fill: c-gray, size: 9pt)[t1])
    content((3.45, 0.05), text(fill: c-gray, size: 9pt)[t2])

    // Dashed curved motion arrow between t1 and t2
    bezier(
      (1.75, 0.32), (3.15, 0.25),
      (2.15, -0.05), (2.75, -0.05),
      stroke: (paint: c-gray, thickness: 0.9pt, dash: "dashed"),
      mark: (end: ">", fill: c-gray, scale: 0.65)
    )

    // Right Text Block
    content((0.6, -0.4), anchor: "north-west", text(size: 10pt, weight: "light", fill: c-text)[
      #text(fill: palettes.light.def)[*Structure from Motion (SfM)*]
      #v(0.3em)
      #box(width: 4.8cm)[
        Utilizes a single moving camera capturing a sequence of images over time.
        #v(0.3em)
        The camera's translation between consecutive frames mathematically replaces the physical stereo baseline.
      ]
    ])
  }),
  caption: [Comparison between Stereo Vision and Structure from Motion (SfM).]
)


 === Structure from Motion algorithmic pipeline

  #block(
  fill: palettes.light.def.transparentize(86%),
  stroke: (left: 2.5pt + palettes.light.def),
  inset: 12pt,
)[
  #text(size: 11pt, weight: "bold", fill: palettes.light.def)[Structure from Motion Algorithm]\
  #text(size: 10pt)[The goal of *SfM* is to reconstruct the 3D scene and estimate camera poses simultaneously from a sequence of images.]
  #v(0.35em)
  - *Unknowns:* 3D coordinates of scene points and camera poses (position and orientation) for each frame.
  - *Optimization:* typically formulated as an offline, global problem.
  - *Output:* a dense 3D point cloud and detailed geometric models.
  - *Pipeline:*
    + Feature extraction 
    + Feature matching
    + Epipolar geometry
    + Triangulation and PnP
    + Bundle adjustment
] 

Let's break down the SfM pipeline into its key components:

+ *Feature extraction*: 
  - Identifies distinctive scale-invariant points within each individual image, using e.g SIFT, SURF, or ORB.
  - Extracted features must remain mathematically robust to rotation, scaling and illumination changes. 
+ *Feature matching*:
  - Establishes correspondences between features across multiple overlapping images, often using nearest-neighbor search in the descriptor space.
  - Identifies the exact same physical 3D point projected onto different 2D views.
  - Incorrect matches(outliers) lead to several global reconstruction errors, so robust outlier rejection methods (e.g., RANSAC) are applied to filter them out.
  #figure(
    cetz.canvas({
      import cetz.draw: *

      let c-line = rgb("#2b3a4a")

      // Key points
      let p3d = (0, 2.2)
      let c1  = (-3.4, -0.5)
      let c2  = (3.4, -0.5)

      // Left image plane (perspective parallelogram)
      let l-tl = (-3.15, 2.05)
      let l-tr = (-0.95, 1.05)
      let l-br = (-0.95, -0.75)
      let l-bl = (-3.15, 0.25)

      // Right image plane (perspective parallelogram)
      let r-tl = (0.95, 1.05)
      let r-tr = (3.15, 2.05)
      let r-br = (3.15, 0.25)
      let r-bl = (0.95, -0.75)

      // Projection rays
      line(c1, p3d, stroke: 1.1pt + c-line)
      line(c2, p3d, stroke: 1.1pt + c-line)

      // Image planes
      line(l-tl, l-tr, l-br, l-bl, close: true, stroke: 1.1pt + c-line)
      line(r-tl, r-tr, r-br, r-bl, close: true, stroke: 1.1pt + c-line)

      // Hollow circles at 3D point and camera centers (with white fill to mask line ends)
      circle(p3d, radius: 0.06, fill: white, stroke: 1.1pt + c-line)
      circle(c1,  radius: 0.06, fill: white, stroke: 1.1pt + c-line)
      circle(c2,  radius: 0.06, fill: white, stroke: 1.1pt + c-line)

      // Labels
      content((-3.55, -0.75), anchor: "north", text(fill: c-line, size: 11pt)[C1])
      content((3.55, -0.75),  anchor: "north", text(fill: c-line, size: 11pt)[C2])
    })
)
+ *Epipolar geometry*:
  - Geometrically constraints the search space fro matching features between two views.
  - A detected point in one image must lie along a specific line (the *epipolar line*) in the other image, reducing the correspondence search from 2D to 1D.
  - Significantly reduces the computational cost and false-positive rate of feature matching.
+ *Triangulation and PnP*:
  - Computes the actual 3D world coordinates of a matched feature. 

  - Typically solved via linear least squares using the respective camera projection matrices.

  - Mathematically, finds the intersection of projection rays extending from known camera poses.
  #figure(
    cetz.canvas({
      import cetz.draw: *

      let c-ray  = rgb("#304968")
      let c-fill = rgb("#4e78b8")
      let c-edge = rgb("#243342")

      // Key points
      let x3d = (0, 2.35)
      let p1  = (-3.3, -0.45)
      let p2  = (3.3, -0.45)

      // Left image plane (perspective parallelogram)
      let l-tl = (-3.10, 1.75)
      let l-tr = (-1.15, 0.78)
      let l-br = (-1.15, -0.82)
      let l-bl = (-3.10, 0.15)

      // Right image plane (perspective parallelogram)
      let r-tl = (1.15, 0.78)
      let r-tr = (3.10, 1.75)
      let r-br = (3.10, 0.15)
      let r-bl = (1.15, -0.82)

      // Projected 2D feature points on the image planes
      let u1 = (-2.12, 0.55)
      let u2 = (2.12, 0.55)

      // 1. Back half of rays (behind image planes, slightly lighter for occlusion feel)
      line(u1, x3d, stroke: 1.25pt + c-ray.lighten(30%))
      line(u2, x3d, stroke: 1.25pt + c-ray.lighten(30%))

      // 2. Ray extensions past X (matching the crossing lines at the top of the diagram)
      line(x3d, (-0.75, 2.98), stroke: 1.25pt + c-ray)
      line(x3d, (0.75, 2.98),  stroke: 1.25pt + c-ray)

      // 3. Image planes (semi-transparent white fill to soften the occluded ray segment)
      line(l-tl, l-tr, l-br, l-bl, close: true, fill: rgb(255, 255, 255, 190), stroke: 1.1pt + c-edge)
      line(r-tl, r-tr, r-br, r-bl, close: true, fill: rgb(255, 255, 255, 190), stroke: 1.1pt + c-edge)

      // 4. Front half of rays (from camera centers P1, P2 up to the image planes)
      line(p1, u1, stroke: 1.25pt + c-ray)
      line(p2, u2, stroke: 1.25pt + c-ray)

      // 5. Blue feature dots on image planes and 3D point X
      circle(u1,  radius: 0.075, fill: c-fill, stroke: 1.1pt + c-edge)
      circle(u2,  radius: 0.075, fill: c-fill, stroke: 1.1pt + c-edge)
      circle(x3d, radius: 0.125, fill: c-fill, stroke: 1.2pt + c-edge)

      // 6. Labels
      content((0, 2.78), text(size: 12pt)[$X$])
      content((-3.45, -0.72), text(size: 11.5pt)[$P_1$])
      content((3.45, -0.72),  text(size: 11.5pt)[$P_2$])
    })
  )
  
  #note[This is done for every point that is visible in two views.]

+ *Bundle adjustment*:
  - *The process*: A non-linear optimization process that simultaneously refines both the 3D points and camera parameters(tipically the extrinsic ones).
  #cetz.canvas({
      import cetz.draw: *

      let c-line = luma(35)
      let target = (0, 2.8)

      // 3D Point at the top
      circle(target, radius: 0.11, fill: black, stroke: none)
      content((0.28, 2.8), anchor: "west", text(weight: "bold", size: 11pt)[3D point])

      // Helper to draw each camera (image plane + frustum + lens + projection ray)
      let draw-view(pos, ang, label-text, label-offset) = {
        group({
          translate(pos)
          rotate(ang)

          // Image plane (rectangle perpendicular to optical axis)
          let pw = 0.62
          let ph = 0.34
          rect((-pw, -ph), (pw, ph), fill: white, stroke: 0.9pt + c-line)

          // Camera body / frustum (pointing up toward +y)
          let apex = (0, 0)
          let f-tl = (-0.24, -0.78)
          let f-tr = ( 0.24, -0.78)
          let f-bl = (-0.32, -1.12)
          let f-br = ( 0.32, -1.12)

          // Fill body white to cleanly mask behind-plane lines
          line(apex, f-tl, f-bl, f-br, f-tr, close: true, fill: white, stroke: none)

          // Frustum edges
          line(apex, f-tl, stroke: 0.9pt + c-line)
          line(apex, f-tr, stroke: 0.9pt + c-line)
          line(f-tl, f-tr, f-br, f-bl, close: true, stroke: 0.9pt + c-line)

          // Lens circle on front face
          circle((0, -0.95), radius: 0.09, fill: white, stroke: 0.9pt + c-line)

          // Projected 2D point on image plane
          circle(apex, radius: 0.065, fill: black, stroke: none)

          anchor("proj", apex)
        }, name: "v")

        // Ray from 3D point to projected point on image plane
        line(target, "v.proj", stroke: 1.0pt + c-line)

        // Camera label
        content(
          (pos.at(0) + label-offset.at(0), pos.at(1) + label-offset.at(1)),
          text(size: 10pt)[#label-text]
        )
      }

      // 7 Camera poses arranged in a semi-circular arc
      let views = (
        (pos: (-4.1,  0.45), ang: -54deg, lbl: "Camera 1", off: (-0.85, -1.15)),
        (pos: (-2.85, -0.25), ang: -37deg, lbl: "Camera 2", off: (-0.65, -1.25)),
        (pos: (-1.45, -0.70), ang: -19deg, lbl: "Camera 3", off: (-0.40, -1.35)),
        (pos: ( 0.0,  -0.85), ang:   0deg, lbl: "Camera 4", off: ( 0.0,  -1.42)),
        (pos: ( 1.45, -0.70), ang:  19deg, lbl: "Camera 5", off: ( 0.40, -1.35)),
        (pos: ( 2.85, -0.25), ang:  37deg, lbl: "Camera 6", off: ( 0.65, -1.25)),
        (pos: ( 4.1,  0.45), ang:  54deg, lbl: "Camera 7", off: ( 0.85, -1.15)),
      )

      for v in views {
        draw-view(v.pos, v.ang, v.lbl, v.off)
      }
    })
  -  *Objective*: Minimizes the global *reprojection error* across all images and all points.
  - *The mechanism*: Adjusts the mathematical bundle of light rays to best fit the observed 2D features:
    + *Joint non linear least squares:* simultaneously refines all camera poses $bold(P_i)$ and 3D points $bold(X_j)$ to eliminate the accumulated error.
    + *Reprojection error minimization:* minimizes the 2D pixel distance between observed features $x_"ij"$ and projected 3D points $pi(P_i, X_j)$

  $ bold("min"_{P_i. X_j} sum_i sum_j v_"ij" dot rho (|| x_"ij" - pi(P_i, X_j) ||^2)) $
       
      Where $v_"ij"$ is a visibility indicator (1 if point $j$ is visible in camera $i$, 0 otherwise) and $rho$ is a robust loss function (e.g., Huber or Cauchy loss) to reduce the influence of outliers. 

      Moreover $x_"ij"$ represents the observed 2D coordinates of point $j$ in camera $i$ and $pi(P_i, X_j)$ is the projection of the 3D point $X_j$ into camera $P_i$.

        #figure(
          cetz.canvas({
            import cetz.draw: *

            let c-navy = rgb("#16324f")
            let c-red  = rgb("#b82927")
            let c-plane-fill = luma(242)
            let c-plane-edge = luma(110)

            // Key 3D and Camera points
            let x3d = (0, 2.3)
            let c1  = (-4.6, -0.3)
            let c2  = (4.6, -0.3)

            // Left image plane (skewed parallelogram)
            let l-tl = (-3.65, 1.35)
            let l-tr = (-2.35, 1.35)
            let l-br = (-2.65, -0.15)
            let l-bl = (-3.95, -0.15)

            // Right image plane (skewed parallelogram)
            let r-tl = (2.35, 1.35)
            let r-tr = (3.65, 1.35)
            let r-br = (3.95, -0.15)
            let r-bl = (2.65, -0.15)

            // Projected points on the rays
            let proj1 = (-3.15, 0.52)
            let proj2 = (3.15, 0.52)

            // Observed / measured 2D points (with noise/error)
            let obs1 = (-2.75, 0.72)
            let obs2 = (2.75, 0.72)

            // 1. Image planes
            line(l-tl, l-tr, l-br, l-bl, close: true, fill: c-plane-fill, stroke: 0.9pt + c-plane-edge)
            line(r-tl, r-tr, r-br, r-bl, close: true, fill: c-plane-fill, stroke: 0.9pt + c-plane-edge)

            // 2. Projection rays from Camera centers to 3D Point
            line(c1, x3d, stroke: 1.1pt + c-navy)
            line(c2, x3d, stroke: 1.1pt + c-navy)

            // 3. Camera center hollow circles
            circle(c1, radius: 0.11, fill: white, stroke: 1.2pt + black)
            circle(c2, radius: 0.11, fill: white, stroke: 1.2pt + black)

            // 4. Projected points (navy) and Observed points (red)
            circle(proj1, radius: 0.085, fill: c-navy, stroke: none)
            circle(proj2, radius: 0.085, fill: c-navy, stroke: none)
            circle(obs1,  radius: 0.085, fill: c-red,  stroke: none)
            circle(obs2,  radius: 0.085, fill: c-red,  stroke: none)

            // 5. Reprojection error double-headed arrows
            line(
              (-3.04, 0.57), (-2.85, 0.67),
              stroke: 1.0pt + c-red,
              mark: (start: ">", end: ">", fill: c-red, scale: 0.45)
            )
            line(
              (3.04, 0.57), (2.85, 0.67),
              stroke: 1.0pt + c-red,
              mark: (start: ">", end: ">", fill: c-red, scale: 0.45)
            )

            // 6. 3D Point X_j at the top
            circle(x3d, radius: 0.17, fill: c-navy, stroke: 1.1pt + black)

            // 7. Labels
            content((0.35, 2.3), anchor: "west", text(weight: "bold", size: 11pt)[3D Point $X_j$])

            content((-3.7, -0.7), anchor: "east", text(weight: "bold", size: 10.5pt)[Camera $P_1$])
            content((3.8, -0.7),  anchor: "west", text(weight: "bold", size: 10.5pt)[Camera $P_2$])

            content((-2.95, 0.98), text(weight: "bold", size: 9.5pt)[$bold(x_(1j))$])
            content((2.95, 0.98),  text(weight: "bold", size: 9.5pt)[$bold(x_(2j))$])

            content((-2.45, 0.48), anchor: "west", text(fill: c-red, weight: "bold", size: 9.5pt)[Error $e_(1j)$])
            content((2.45, 0.48),  anchor: "east", text(fill: c-red, weight: "bold", size: 9.5pt)[Error $e_(2j)$])
          })
        )
    + *Structure & optimization*:
    #note[
        *1. Non-Linearity & Solvers* \
        Projection $pi(dot)$ is non-linear; solved iteratively via Gauss-Newton or Levenberg-Marquardt.
        *2. Exploiting Sparsity* \
        Each 2D observation depends on only one camera $P_i$ and one 3D point $X_j$ $arrow$ sparse Jacobian.
        *3. Schur Complement Trick* \
        Eliminates 3D points algebraically first, solving a much smaller system for camera poses.
      ]

  #align(center)[
    #cetz.canvas({
      import cetz.draw: *

      let c-navy   = rgb("#16324f")
      let c-blue   = rgb("#2b5b84")
      let c-green  = rgb("#2e6f40")
      let c-border = luma(120)
      let c-cam-bg = rgb("#edf4fa")
      let c-pts-bg = rgb("#eef7f1")

      // Coordinate principali della matrice (quadrata, suddivisa asimmetricamente)
      let x0 = -2.4
      let x1 = -0.8   // Separatore tra Camere e Punti 3D
      let x2 =  2.4

      let y0 =  2.0
      let y1 =  0.4   // Separatore orizzontale (y0 - y1 == x1 - x0 = 1.6 -> blocco U quadrato!)
      let y2 = -2.8   // (y1 - y2 == x2 - x1 = 3.2 -> blocco V quadrato!)

      // Titolo
      content((0.0, 2.55), text(weight: "bold", size: 10.5pt, fill: c-navy)[
        Sparse Hessian Matrix ($H = J^T J$)
      ])

      // 1. Blocco Top-Left: U - Cameras (Block Diagonal)
      rect((x0, y1), (x1, y0), fill: c-cam-bg, stroke: 0.9pt + c-border)
      content(((x0 + x1)/2, y1 + 0.8), align(center, text(weight: "bold", size: 8pt, fill: c-navy)[
        Cameras $U$
      ]))

      // 2. Blocco Top-Right: W (Sparse)
      rect((x1, y1), (x2, y0), fill: white, stroke: 0.9pt + c-border)
      content(((x1 + x2)/2, (y0 + y1)/2), text(fill: luma(70), size: 9.5pt)[
        $W$ (Sparse)
      ])

      // 3. Blocco Bottom-Left: W^T (Sparse)
      rect((x0, y2), (x1, y1), fill: white, stroke: 0.9pt + c-border)
      content(((x0 + x1)/2, (y1 + y2)/2), align(center, text(fill: luma(70), size: 9.5pt)[
        $W^T$ \ (Sparse)
      ]))


      let step-p = (x2 - x1) / 8
  

      // 4. Blocco Bottom-Right: V - 3D Points (Strictly Block-Diagonal)
      rect((x1, y2), (x2, y1), fill: c-pts-bg, stroke: 1.0pt + c-navy)
      // Mini-blocchi 3x3 lungo la diagonale di V

      content((x1 + 1.55, y2 + 1.55), align(center, text(weight: "bold", size: 9.5pt, fill: c-navy)[
        3D Points $V$ \ (Block-Diagonal)
      ]))

      // Annotazioni dimensionali laterali (N_cam << N_pts)
      line((x0 - 0.22, y0), (x0 - 0.22, y1), stroke: 0.7pt + luma(100), mark: (symbol: "|"))
      content((x0 - 0.35, (y0 + y1)/2), anchor: "east", text(size: 8pt, fill: luma(80))[$N_"cam"$])

      line((x0 - 0.22, y1), (x0 - 0.22, y2), stroke: 0.7pt + luma(100), mark: (symbol: "|"))
      content((x0 - 0.35, (y1 + y2)/2), anchor: "east", text(size: 8pt, fill: luma(80))[$N_"pts"$])

      // Bordo esterno nitido della matrice H
      rect((x0, y2), (x2, y0), stroke: 1.1pt + c-navy)

      // Didascalia finale sulla complessità
      content((0.0, y2 - 0.45), text(weight: "bold", size: 9.5pt, fill: c-navy)[
        $O((N_"cam" + N_"pts")^3) approx O(N^3) arrow O(N_"cam"^3)$ complexity reduction
      ])
    })
  ]

    In *Bundle Adjustment*, each step of Gauss-Newton or Levenberg-Marquardt solves the linear system $H Delta x = -b$, where $H = J^T J$ is a single global symmetric matrix of size $(6 N_"cam" + 3 N_"pts") times (6 N_"cam" + 3 N_"pts")$. 
    
    Because each 2D reprojection error $e_(i j)$ depends only on one camera $P_i$ and one 3D point $X_j$, $H$ exhibits a sparse *arrow-head block structure* partitioned into four submatrices:

    - *Camera Submatrix ($U$):* Located in the top-left corner, with total size $(6 N_"cam") times (6 N_"cam")$. It is block-diagonal with $N_"cam"$ independent $6 times 6$ blocks along the diagonal—each containing the extrinsic parameters of a single camera (3 for rotation and 3 for translation)—while all off-diagonal entries are zero (assuming intrinsics are fixed).
    - *3D Points Submatrix ($V$):* Located in the bottom-right corner, with total size $(3 N_"pts") times (3 N_"pts")$. It is strictly block-diagonal with $N_"pts"$ independent $3 times 3$ blocks along the diagonal—each corresponding to the $(X, Y, Z)$ coordinates of a single 3D point—while all off-diagonal entries are zero because 3D points do not directly interact with one another.
    - *Cross-Coupling Submatrices ($W$ and $W^T$):* Located in the top-right ($(6 N_"cam") times (3 N_"pts")$) and bottom-left ($(3 N_"pts") times (6 N_"cam")$) corners. These sparse off-diagonal blocks encode the visibility graph: a $6 times 3$ (or $3 times 6$) sub-block at position $(i, j)$ is non-zero only if 3D point $X_j$ is observed by camera $P_i$.
    Because each reprojection error $e_(i j)$ depends on only one camera $P_i$ and one 3D point $X_j$.
    
    
    $H = J^T J$ forms a sparse *arrow-head matrix*:
      - *$U$ (Cameras):* Block-diagonal ($6 times 6$ blocks).
      - *$V$ (3D Points):* Strictly block-diagonal ($3 times 3$ blocks), since points do not interact directly.
      - *$W, W^T$:* Sparse off-diagonal blocks encoding point-camera visibility.

      Because $V$ is block-diagonal, inverting it is fast ($O(N_"pts")$). Using the *Schur Complement*, we eliminate the 3D points first and solve a smaller system only for the cameras, reducing complexity from $O(N^3)$ to $O(N_"cam"^3)$.

      Since usually the number of camera is less than 100, the number of points is larger than the number of cameras, and the Schur complement trick is a key optimization in bundle adjustment.

=== Scale Ambiguity in Monocular SfM
The SfM pipeline can reconstruct the 3D scene geometry and camera poses from a sequence of images, but it cannot determine the absolute scale of the scene. 

This is because:
- A single moving camera provides bearing information, not absolute distance.
- The resulting 3D reconstruction is geometrically accurate up to an unknown global scaling factor.
- Determining absolute metric scale requires external sensors (e.g., IMU, GPS) or objects of known physical dimensions in the scene.

#figure(
  cetz.canvas({
    import cetz.draw: *

    let c-blue = rgb("#4a77b5")
    let c-gray = luma(140)
    let c-dark = luma(50)

    // Camera optical center C
    let c = (-3.5, -1.2)

    // Optical axis (dashed)
    line(c, (4.8, 2.3), stroke: (paint: c-gray, thickness: 0.9pt, dash: "dashed"))

    // Image plane (skewed parallelogram)
    let ip-bl = (-3.2, -1.75)
    let ip-tl = (-3.2, -0.35)
    let ip-tr = (-2.1, -0.95)
    let ip-br = (-2.1, -2.35)
    line(ip-bl, ip-tl, ip-tr, ip-br, close: true, fill: rgb(255, 255, 255, 200), stroke: 0.8pt + c-blue.lighten(30%))

    // Projected 2D square on image plane
    let p-bl = (-2.85, -1.35)
    let p-tl = (-2.85, -0.75)
    let p-tr = (-2.40, -1.00)
    let p-br = (-2.40, -1.60)

    // Small Object (closer)
    let s-bl = (-0.8, -0.45)
    let s-tl = (-0.8,  0.45)
    let s-tr = (-0.15, 0.10)
    let s-br = (-0.15, -0.80)

    // Large Object, Unknown Scale (farther)
    let l-bl = (2.6,  0.75)
    let l-tl = (2.6,  2.55)
    let l-tr = (3.85, 1.85)
    let l-br = (3.85, 0.05)

    // Projection rays from C through the small object to the large object
    line(c, l-tl, stroke: 0.85pt + c-blue.lighten(25%), mark: (end: ">", fill: c-blue.lighten(25%), scale: 0.5))
    line(c, l-br, stroke: 0.85pt + c-blue.lighten(25%), mark: (end: ">", fill: c-blue.lighten(25%), scale: 0.5))
    line(c, l-tr, stroke: 0.7pt + c-blue.lighten(45%))
    line(c, l-bl, stroke: 0.7pt + c-blue.lighten(45%))

    // Draw rectangles (Image projection, Small Object, Large Object)
    line(p-bl, p-tl, p-tr, p-br, close: true, stroke: 1.0pt + c-blue)
    line(s-bl, s-tl, s-tr, s-br, close: true, fill: rgb(255, 255, 255, 160), stroke: 1.1pt + c-blue)
    line(l-bl, l-tl, l-tr, l-br, close: true, fill: rgb(255, 255, 255, 160), stroke: 1.2pt + c-blue)

    // Camera center circle & label
    circle(c, radius: 0.09, fill: c-blue.lighten(40%), stroke: 1.0pt + c-blue)
    content((-3.55, -1.55), text(weight: "bold", size: 10pt, fill: c-dark)[C])

    // Distance arrows with "?"
    line(
      (-1.95, -1.75), (-0.15, -0.95),
      stroke: 0.9pt + c-gray,
      mark: (start: ">", end: ">", fill: c-gray, scale: 0.5)
    )
    content((-0.95, -1.62), text(size: 10pt, fill: c-dark)[?])

    line(
      (-1.85, -2.15), (3.80, -0.10),
      stroke: 0.9pt + c-gray,
      mark: (start: ">", end: ">", fill: c-gray, scale: 0.5)
    )
    content((1.35, -1.35), text(size: 10pt, fill: c-dark)[?])

    // Object labels
    content((-0.48, 0.82), align(center, text(size: 9pt, fill: c-dark)[
      Small \ Object
    ]))
    content((3.22, 2.95), align(center, text(size: 9.5pt, fill: c-dark)[
      Large Object, \ Unknown Scale
    ]))
  }),
  caption: [Scale ambiguity in monocular reconstruction: a small nearby object and a large distant object produce the exact same 2D image projection.]
)
== Introduction to Robot Motion Models
  This section introduces the fundamental concepts and approaches to modeling robot motion.
=== Probabilistic Kinematics

The probabilistic kinematic model, also called the *motion model*,
describes the uncertainty associated with the robot's movement.

It is represented by the conditional probability distribution:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
$

where:
- $bold(x)_(t-1)$ is the previous robot pose.
- $bold(u)_t$ is the control action.
- $bold(x)_t$ is the resulting robot pose.

The model describes the probability of reaching a particular
pose after executing a control action from a known initial pose.

Unlike a deterministic motion model, which predicts a single
resulting pose, a probabilistic model accounts for the fact that
the actual movement may differ from the expected one.

#figure(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    // Initial pose
    circle((0, 0), radius: 0.12,
      fill: rgb("#7A4E9D"),
      stroke: 0.8pt + rgb("#7A4E9D")
    )
    line((0, 0), (0.9, 0),
      stroke: 1.2pt + rgb("#7A4E9D"),
      mark: (end: ">")
    )
    content((-0.1, -0.45), [$bold(x)_(t-1)$])

    // Expected trajectory
    line((0.9, 0), (4.0, 0),
      stroke: 1.2pt + rgb("#40916C"),
      dash: "dashed",
      mark: (end: ">")
    )
    content((2.3, 0.3), [$bold(u)_t$])

    // Possible resulting positions
    for p in (
      (3.5, 0.15),
      (3.8, 0.55),
      (4.1, 0.2),
      (3.9, -0.4),
      (4.35, -0.1),
      (3.55, -0.55),
      (4.5, 0.55),
      (4.7, -0.35),
      (3.3, 0.45),
    ) {
      circle(p, radius: 0.055,
        fill: rgb("#C9B6E4"),
        stroke: none
      )
    }

    // Most likely resulting pose
    circle((4.0, 0), radius: 0.13,
      fill: rgb("#7A4E9D"),
      stroke: 0.8pt + rgb("#7A4E9D")
    )
    line((4.0, 0), (4.8, 0.15),
      stroke: 1.2pt + rgb("#7A4E9D"),
      mark: (end: ">")
    )
    content((4.5, -0.65), [$bold(x)_t$])

    // Uncertainty indication
    circle((4.0, 0), radius: 0.85,
      stroke: 0.8pt + rgb("#7A4E9D").transparentize(25%),
      fill: none,
      dash: "dashed"
    )
  }),
  caption: [Illustration of a probabilistic motion model. A control
  action produces a distribution of possible resulting poses
  rather than a single deterministic outcome.]
)

The probability distribution is influenced by the type of motion
and the uncertainty associated with the control action.

For example, when a robot moves forward, uncertainty may affect
both:
- *Translation*: the actual distance travelled may differ from
  the expected distance.
- *Rotation*: the robot may experience an unintended change
  in its heading direction.

More complicated movements generally produce more uncertainty
in the resulting pose.

=== Motion Model Approaches

This chapter introduces two complementary probabilistic motion
models, depending on the available motion information.

#table(
  columns: (auto, auto, auto),
  align: left,
  stroke: none,
  table.hline(stroke: 1.5pt + palettes.light.def),
  table.header(
    [*Model*],
    [*Velocity Motion Model*],
    [*Odometry Motion Model*],
  ),
   table.hline(stroke: 1.5pt + palettes.light.def),
  [Input information],
  [Velocity commands sent to the motors.],
  [Measured displacement and rotation.],
  [Motion information],
  [Translational and rotational velocities.],
  [Distance travelled and angle turned.],
  [Typical application],
  [Probabilistic motion planning.],
  [Robot state estimation.],
   table.hline(stroke: 1.5pt + palettes.light.def)
)

Velocity models describe the effects of commands sent to the
robot's actuators. They are useful for predicting motion before
it takes place, for example during collision avoidance.

Odometry models use measurements obtained from the robot's
movement, typically through wheel encoders. They are generally
more accurate because they rely on measured wheel motion rather
than assuming that the robot perfectly executes velocity commands.

However, odometry measurements are only available after the
motion has been executed.

Therefore:
- *Velocity models* are primarily used for motion prediction
  and probabilistic planning.
- *Odometry models* are primarily used for state estimation.

Both approaches incorporate uncertainty into the motion
description, allowing probabilistic filtering algorithms to
account for deviations between expected and actual robot motion.

== Velocity Motion Model

The velocity motion model assumes that we can control a robot through two velocities, a rotational and a translational velocity. 
#note[Many commercial robots offer control interfaces where the programmer specifies velocities. Drive trains commonly controlled in this way include differential drives, Acker
man drives, and synchro-drives.] 

Drive systems not covered by our model are those without non-holonomic constraints, such as robots equipped with Mecanum wheels or legged robots.

#definition[Non-Holonomic Constraint][
A *non-holonomic constraint* is a restriction on the motion of a system that cannot be expressed solely in terms of the system's configuration variables. In other words, it is a constraint that depends on the system's velocities and cannot be integrated into a constraint on the configuration space.
]

We will denote the translational velocity at time t by $v_t$, and the rotational velocity by $omega_t$.

 Hence, we have:
 $  
   u_t = mat(v_t; omega_t)
 $

=== Closed-Form Calculation

The *velocity motion model* computes the probability of reaching
a hypothesized successor pose after executing a velocity command
for a fixed time interval $Delta t$.

The conditional probability is:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
$

The model takes as input:
- Initial robot pose:
  $
  bold(x)_(t-1) = mat(x; y; theta)
  $
- Velocity control:
  $
  bold(u)_t = mat(v; omega)
  $
- Hypothesized successor pose:
  $
  bold(x)_t = mat(x'; y'; theta')
  $
- Control duration: $Delta t$.

Its output is the probability of reaching the hypothesized
successor pose after executing the specified control.

==== Motion Error Parameters

The model first computes the motion that would result from
an ideal, error-free execution of the velocity command.
The corresponding ideal translational and rotational velocities
are denoted by:

$
hat(v), quad hat(omega)
$

The actual motion may differ from this ideal prediction due
to translational and rotational errors.

These errors are characterized by six robot-specific parameters:

$
alpha_1, alpha_2, ..., alpha_6
$

The parameters determine the amount of uncertainty associated
with the motion components and are used to calculate the
variances of the corresponding error variables.

==== Error Probability Function

The function $ "prob"(x,beta^2) $ evaluates the probability
of an error value $x$ under a zero-centered random variable
with variance $beta^2$.

Two possible probability distributions can be used to model
the motion errors:
- *Normal distribution*: errors follow a Gaussian distribution.
- *Triangular distribution*: errors follow a symmetric
  triangular distribution centered at zero.

Both distributions model errors with zero mean, while their
variance determines the magnitude of the uncertainty.

==== Effect of Motion Uncertainty

The resulting probability distribution depends on the relative
amount of translational and rotational uncertainty.

For the same velocity command, different combinations of
motion error parameters produce different successor pose
distributions.

#figure(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    // Three distributions, same nominal motion
    for (i, params) in (
      (0, (0.65, 0.65)),
      (1, (1.0, 0.3)),
      (2, (0.3, 1.0)),
    ) {
      let ox = i * 4.1

      // Nominal trajectory
      line((ox, 0), (ox + 2.5, 0),
        stroke: 1pt + rgb("#40916C"),
        dash: "dashed",
        mark: (end: ">")
      )

      // Initial pose
      circle((ox, 0), radius: 0.09,
        fill: rgb("#7A4E9D"),
        stroke: none
      )

      // Uncertainty envelope
      if i == 0 {
        circle((ox + 2.5, 0), radius: 0.8,
          stroke: 0.9pt + rgb("#7A4E9D"),
          fill: rgb("#C9B6E4").transparentize(45%)
        )
      } else if i == 1 {
        circle((ox + 2.5, 0), radius: 0.95,
          stroke: 0.9pt + rgb("#7A4E9D"),
          fill: rgb("#C9B6E4").transparentize(45%)
        )
      } else {
        circle((ox + 2.5, 0), radius: 0.8,
          stroke: 0.9pt + rgb("#7A4E9D"),
          fill: rgb("#C9B6E4").transparentize(45%)
        )
      }

      circle((ox + 2.5, 0), radius: 0.07,
        fill: rgb("#7A4E9D"),
        stroke: none
      )
    }

    content((1.25, -1.05), [Moderate errors])
    content((5.35, -1.05), [Higher translation error])
    content((9.45, -1.05), [Higher rotation error])
  }),
  caption: [Qualitative illustration of the effect of different
  translational and rotational uncertainty levels on the
  resulting pose distribution. The nominal motion is the same.]
)


- *Moderate uncertainty*: both translational and rotational
  errors produce a spread in the resulting pose.
- *Higher translational uncertainty*: the distribution becomes
  more spread along the direction of motion.
- *Higher rotational uncertainty*: the uncertainty in heading
  produces a larger lateral spread in the resulting position.

Thus, the parameters $alpha_1,...,alpha_6$ control the shape
of the resulting probability distribution and allow the model
to account for the motion inaccuracies of a specific robot.


=== Sampling from the Velocity Motion Model

In Particle Filters, it is sufficient to *sample* from the motion
model rather than explicitly calculate the probability of an
arbitrary successor pose.

The two operations are different:

- *Density calculation*: given $bold(u)_t$, $bold(x)_(t-1)$
  and a hypothesized successor pose $bold(x)_t$, compute
  $p(bold(x)_t | bold(u)_t, bold(x)_(t-1))$.
- *Sampling*: given $bold(u)_t$ and $bold(x)_(t-1)$,
  generate a random successor pose $bold(x)_t$ according
  to the motion model.

Sampling is particularly convenient because it only requires
a forward simulation of the robot's motion. Conversely,
calculating the probability of a hypothesized pose requires
reasoning backwards about the errors that could have produced it.

==== Sampling Algorithm

The sampling procedure perturbs the commanded translational
and rotational velocities by adding random noise.

The resulting noisy velocities are then used to simulate
the robot's motion over the time interval $Delta t$.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Sampling from the velocity motion model.],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm sample_motion_model_velocity*($bold(u)_t, bold(x)_(t-1)$):
      + $quad hat(v) & = v + "sample"(alpha_1 v^2 + alpha_2 omega^2)$
      + $quad hat(omega) & = omega + "sample"(alpha_3 v^2 + alpha_4 omega^2)$
      + $quad hat(gamma) & = "sample"(alpha_5 v^2 + alpha_6 omega^2)$
      + $quad x' & = x - frac(hat(v),hat(omega)) sin(theta) + frac(hat(v),hat(omega)) sin(theta + hat(omega) Delta t)$
      + $quad y' & = y + frac(hat(v),hat(omega)) cos(theta) - frac(hat(v),hat(omega)) cos(theta + hat(omega) Delta t)$
      + $quad theta' & = theta + hat(omega) Delta t + hat(gamma) Delta t$
      + *return* $bold(x)_t = (x', y', theta')^T$
    ]
  ]
]

The algorithm introduces three random perturbations:

- $hat(v)$: noisy translational velocity.
- $hat(omega)$: noisy rotational velocity.
- $hat(gamma)$: additional rotational error affecting the final
  heading direction.

The motion noise is characterized by a diagonal covariance
matrix:

$
bold(Sigma) =
mat(
  sigma_v^2, 0, 0;
  0, sigma_omega^2, 0;
  0, 0, sigma_gamma^2
)
$

where:

$
sigma_v^2 = alpha_1 v^2 + alpha_2 omega^2
$

$
sigma_omega^2 = alpha_3 v^2 + alpha_4 omega^2
$

$
sigma_gamma^2 = alpha_5 v^2 + alpha_6 omega^2
$

The function $"sample"(sigma^2)$ generates a random sample
from a zero-mean distribution with variance $sigma^2$.


==== Sampling Distributions

The random noise can be generated using different probability
distributions. Two possible choices are:

- *Normal distribution*: generates Gaussian noise with zero
  mean and the specified variance.
- *Triangular distribution*: generates noise with zero mean
  and the specified variance, using a symmetric triangular
  probability distribution.
#figure(
  image("../images/5/29.png", width: 90%),
  caption: [Sampling from the velocity motion model, using different parameters. Each diagram shows 500 samples.]
)

The choice of distribution determines how random perturbations
are generated, while the variance controls their magnitude.



==== Resulting Pose Distribution

Repeatedly executing the sampling algorithm with the same
initial pose and control produces different successor poses.

The collection of generated poses approximates the probability
distribution of the motion model.

This is the principle used by Particle Filters: each particle
is propagated independently through the motion model, producing
a new set of particles that represents the predicted robot
state distribution.

#figure(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    // Initial pose
    circle((0, 0), radius: 0.1,
      fill: rgb("#7A4E9D"),
      stroke: none
    )
    line((0, 0), (0.8, 0),
      stroke: 1pt + rgb("#7A4E9D"),
      mark: (end: ">")
    )

    // Nominal trajectory
    line((0.8, 0), (4.2, 0),
      stroke: 1pt + rgb("#40916C"),
      dash: "dashed"
    )

    // Sampled successor poses
    for p in (
      (3.8, 0.2), (4.1, 0.4), (4.4, 0.1),
      (3.7, -0.3), (4.3, -0.4), (4.6, 0.5),
      (3.5, 0.5), (4.0, -0.1), (4.7, -0.2),
      (3.9, 0.65), (4.5, -0.55), (3.4, -0.1),
      (4.2, 0.7), (4.8, 0.15), (3.6, -0.6),
      (4.1, -0.65), (4.6, 0.75), (3.3, 0.25),
      (4.4, -0.15), (3.8, -0.45), (4.9, 0.4),
    ) {
      circle(p, radius: 0.045,
        fill: rgb("#C9B6E4"),
        stroke: none
      )
    }

    // Nominal successor
    circle((4.1, 0), radius: 0.11,
      fill: rgb("#7A4E9D"),
      stroke: none
    )

    content((0, -0.55), [$bold(x)_(t-1)$])
    content((4.2, -1.0), [Sampled successor poses])
    content((2.3, 0.25), [Nominal trajectory])
  }),
  caption: [Illustration of sampled successor poses. Each sample
  represents a possible outcome of the same motion command.]
)


== Odometry Motion Model

The velocity motion model uses the commanded translational
and rotational velocities to predict the robot's motion.

Alternatively, the robot's motion can be estimated using
*odometry measurements*, commonly obtained by integrating
wheel encoder information.

Most commercial robots periodically provide odometry estimates
(e.g., every 0.1 seconds), describing the displacement and
rotation measured over consecutive time intervals.

#note[
  Odometry measurements are obtained from the robot's actual
  wheel motion rather than directly from the commanded
  velocities.
]

=== Odometry-Based Motion Estimation

The odometry motion model uses odometry measurements instead
of velocity commands to describe the robot's movement.

Although odometry is affected by measurement errors, drift
and wheel slippage, it is generally more accurate than the
velocity motion model.

This is because velocity-based predictions additionally
suffer from discrepancies between the commanded velocities
and the actual behavior of the robot's motion controllers,
which are only approximated by the mathematical model.

=== Limitations and Applications

A fundamental limitation of odometry is that measurements
are only available *after the robot has moved*.

Consequently, the two motion models have different applications:

- *Odometry motion model*: primarily used for robot state
  estimation, localization and mapping, since it provides
  information about the motion that has already occurred.
- *Velocity motion model*: primarily used for motion planning
  and control, since it predicts the effects of commands
  before their execution.

Therefore, although odometry generally provides more accurate
motion estimates, it cannot directly replace velocity-based
predictions in applications requiring prior knowledge of
the effects of a planned motion.

#figure(
  image("../images/5/30.png", width: 50%),
  caption: [Odometry model: The robot motion in the time interval (t − 1,t\] is approximated by a rotation $delta_"rot"_1$, followed by a translation $delta_"trans"$ and a second rotation $delta_"rot"_2$. The turns and translations are noisy.]
)


=== Closed-Form Calculation

Technically, odometry measurements are sensor measurements
rather than control commands. Modeling them as measurements
would require including the actual robot velocity among the
state variables, increasing the dimensionality of the state
space.

To keep the state representation compact, odometry measurements
are commonly treated as control inputs.

Unlike the velocity motion model, which uses commanded
translational and rotational velocities, the odometry motion
model uses the relative displacement estimated by the robot's
internal odometry system.

Let the actual robot poses at two consecutive time instants
be represented by:

$
bold(x)_(t-1) = mat(x; y; theta)
quad
bold(x)_t = mat(x'; y'; theta')
$

The robot's internal odometry provides estimates of these
poses in its own coordinate system:

$
overline(bold(x))_(t-1) = mat(overline(x); overline(y); overline(theta))
$

$
overline(bold(x))_t = mat(overline(x)'; overline(y)'; overline(theta)')
$

The overline indicates that these measurements belong to the
robot's internal odometry reference frame, whose transformation
with respect to the global world frame is unknown.

The key idea is that, although the absolute odometry poses
cannot directly determine the robot's global position, their
relative difference provides an estimate of the actual
robot displacement.

Therefore, the odometry information is represented by the
pair of consecutive measurements:

$
bold(u)_t =
(overline(bold(x))_(t-1), overline(bold(x))_t)
$

==== Relative Motion Decomposition

The relative odometric displacement can be decomposed into
three consecutive motion components:

1. Initial rotation: $delta_("rot"1)$.
2. Translation: $delta_("trans")$.
3. Final rotation: $delta_("rot"2)$.

These three parameters are sufficient to reconstruct the
relative motion between the two odometry measurements.

#figure(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    // Initial pose
    circle((0, 0), radius: 0.08,
      fill: rgb("#7A4E9D"), stroke: none)
    line((0, 0), (1.1, 0),
      stroke: 1pt + rgb("#7A4E9D"),
      mark: (end: ">"))
    content((-0.15, -0.35), [$overline(bold(x))_(t-1)$])

    // First rotation
    arc((0, 0), start: 0deg, stop: 35deg,
      radius: 0.65,
      stroke: 1.2pt + rgb("#40916C"))
    content((0.85, 0.5), [$delta_("rot"1)$])

    // Translation
    line((0, 0), (3.0, 2.1),
      stroke: 1.5pt + rgb("#40916C"),
      mark: (end: ">"))
    content((1.5, 1.35), [$delta_("trans")$])

    // Final pose
    circle((3.0, 2.1), radius: 0.08,
      fill: rgb("#7A4E9D"), stroke: none)
    line((3.0, 2.1), (4.0, 3.1),
      stroke: 1pt + rgb("#7A4E9D"),
      mark: (end: ">"))
    content((3.1, 2.55), [$delta_("rot"2)$])
    content((3.2, 1.7), [$overline(bold(x))_t$])

    // Final orientation
    arc((3.0, 2.1), start: 35deg, stop: 45deg,
      radius: 0.55,
      stroke: 1.2pt + rgb("#40916C"))
  }),
  caption: [Decomposition of relative odometric motion into an
  initial rotation, a translation and a final rotation.]
)

The three motion components are obtained directly from the
odometry readings:

$
delta_("rot"1) =
tan^(-1)(overline(y)' - overline(y), overline(x)' - overline(x))
- overline(theta)
$

$
delta_("trans") =
sqrt(
  (overline(x)' - overline(x))^2 +
  (overline(y)' - overline(y))^2
)
$

$
delta_("rot"2) =
overline(theta)' - overline(theta) - delta_("rot"1)
$

All angular differences must be normalized to the interval
$[-pi, pi]$.

==== Odometry Motion Model

The odometry motion model computes the probability of reaching
a hypothesized successor pose given the initial pose and
the relative odometry measurements:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
$

The algorithm first extracts the three relative motion
parameters from the odometry measurements. It then computes
the corresponding motion parameters implied by the initial
and hypothesized successor poses.

The latter are denoted by:

$
hat(delta)_("rot1"), quad
hat(delta)_("trans"), quad
hat(delta)_("rot2")
$

The algorithm is therefore:

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Closed-form calculation of the odometry motion model.],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm motion_model_odometry*($bold(x)_t, bold(u)_t, bold(x)_(t-1)$):
      + $quad delta_("rot"_1) & = tan^(-1)(overline(y)' - overline(y), overline(x)' - overline(x)) - overline(theta)$
      + $quad delta_("trans") & = sqrt((overline(x)' - overline(x))^2 + (overline(y)' - overline(y))^2)$
      + $quad delta_("rot"_2) & = overline(theta)' - overline(theta) - delta_("rot"1)$
      + $quad hat(delta)_("rot"_1) & = tan^(-1)(y' - y, x' - x) - theta$
      + $quad hat(delta)_("trans") & = sqrt((x' - x)^2 + (y' - y)^2)$
      + $quad hat(delta)_("rot"_2) & = theta' - theta - hat(delta)_("rot1")$
      + $quad p_1 & = "prob"(delta_("rot"_1) - hat(delta)_("rot"_1), sigma_("rot"1)^2)$
      + $quad p_2 & = "prob"(delta_("trans") - hat(delta)_("trans"), sigma_("trans")^2)$
      + $quad p_3 & = "prob"(delta_("rot"_2) - hat(delta)_("rot"_2), sigma_("rot"2)^2)$
      + *return* $p_1 p_2 p_3$
    ]
  ]
]

The variances of the three motion errors are determined by
four robot-specific parameters:

$
sigma_("rot"_1)^2 =
alpha_1 hat(delta)_("rot"_1)^2 +
alpha_2 hat(delta)_("trans")^2
$

$
sigma_("trans")^2 =
alpha_3 hat(delta)_("trans")^2 +
alpha_4 hat(delta)_("rot"_1)^2 +
alpha_4 hat(delta)_("rot"_2)^2
$

$
sigma_("rot"_2)^2 =
alpha_1 hat(delta)_("rot"_2)^2 +
alpha_2 hat(delta)_("trans")^2
$

The three variances can be collected into a diagonal covariance
matrix, assuming that the motion errors are independent:

$
Sigma =
mat(
  sigma_("rot"_1)^2, 0, 0;
  0, sigma_("trans")^2, 0;
  0, 0, sigma_("rot"_2)^2
)
$

The diagonal elements represent the variances of the
rotational and translational errors, while the off-diagonal
elements are zero because the errors are assumed to be
uncorrelated.

The function $"prob"(a,beta^2)$ evaluates the probability
of an error $a$ under a zero-mean distribution with variance
$beta^2$.

The final probability is obtained by multiplying the three
individual probabilities:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
= p_1 p_2 p_3
$

This multiplication assumes that the three motion error
sources are independent.

==== Sampling from the Odometry Motion Model

As with the velocity motion model, Particle Filters can
generate successor poses by sampling from the odometry
motion model instead of explicitly calculating its density.

The three relative motion parameters are independently
perturbed by random noise, and the resulting noisy motion
is applied to the initial robot pose.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Sampling from the odometry motion model.],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm sample_motion_model_odometry*($bold(u)_t, bold(x)_(t-1)$):
      + $quad delta_("rot"_1) & = tan^(-1)(overline(y)' - overline(y), overline(x)' - overline(x)) - overline(theta)$
      + $quad delta_("trans") & = sqrt((overline(x)' - overline(x))^2 + (overline(y)' - overline(y))^2)$
      + $quad delta_("rot"_2) & = overline(theta)' - overline(theta) - delta_("rot"_1)$
      + $quad hat(delta)_("rot"_1) & = delta_("rot"_1) - "sample"(sigma_("rot"_1)^2)$
      + $quad hat(delta)_("trans") & = delta_("trans") - "sample"(sigma_("trans")^2)$
      + $quad hat(delta)_("rot"_2) & = delta_("rot"_2) - "sample" (sigma_("rot"_2)^2)$
      + $quad x' & = x + hat(delta)_("trans") cos(theta + hat(delta)_("rot"_1))$
      + $quad y' & = y + hat(delta)_("trans") sin(theta + hat(delta)_("rot"_1))$
      + $quad theta' & = theta + hat(delta)_("rot"_1) + hat(delta)_("rot"_2)$
      + *return* $bold(x)_t = (x',y',theta')^T$
    ]
  ]
]

The sampling procedure follows the same three-step motion
decomposition:
- The initial rotation changes the robot's heading.
- The translation moves the robot along its new heading.
- The final rotation determines its resulting orientation.

The noise parameters $alpha_1,...,alpha_4$ determine
the uncertainty associated with the three motion components.

#figure(
  image("../images/5/31.png", width: 50%),
  caption: [ Sampling from the odometry motion model, using different parameters. Each diagram shows 500 samples]
)

==== Comparison of Motion Models

The odometry motion model is generally more accurate than
the velocity motion model. However, the difference between
the two becomes less significant when consecutive odometry
measurements are taken at short time intervals.

#example[When the robot updates its belief every
$0.1$ seconds, the accumulated displacement and rotation
between consecutive measurements are relatively small,
making the two motion models more similar.
]

== Introduction to Robot Perception

Environment measurement models describe how sensor measurements are generated from the physical environment. They represent the second domain-specific model in probabilistic robotics, alongside motion models.

The measurement model depends on the type of sensor:
- Imaging sensors, such as cameras, are modeled using projective geometry.
- Range sensors, such as sonar and laser, are modeled by describing signal propagation and reflection from surfaces.
Unlike deterministic models, probabilistic measurement models explicitly account for sensor uncertainty. They are defined by the conditional probability distribution:

$
p(bold(z)_t | bold(x)_t, m)
$

where:
- $bold(x)_t$ is the robot pose at time $t$;
- $bold(z)_t$ is the sensor measurement at time $t$;
- $m$ is the map of the environment.
=== Sensor Noise and Measurement Uncertainty

Sensor measurements are affected by different types of errors, depending on the sensor characteristics and the physical properties of the environment.

Sonar sensors emit ultrasound waves and measure the distance based on their echoes. When sound waves hit smooth surfaces, such as walls, they are usually reflected specularly. If the surface is hit at an angle, the echo may travel in a direction different from the sensor, resulting in measurements larger than the actual distance to the nearest object.

Other sources of errors include:
- Cross-talk between sensors, caused by one sensor receiving the signal emitted by another.
- Unexpected objects near the robot, such as people, which may produce short readings.
Laser range finders operate similarly to sonar sensors, but use light beams instead of ultrasound waves. Their beams are much more focused, allowing more accurate range measurements. A typical 2-D laser scanner performs measurements at regular angular intervals.

#figure(
  image("../images/5/32.png", width: 90%),
  caption: [(a) Typical ultrasound scan of a robot in its environment. (b) A misreading in ultrasonic sensing. This effect occurs when firing a sonar signal towards a reflective surface at an angle α that exceeds half the opening angle of the sensor.]
)

In general, a more accurate sensor model leads to better estimation results. However, accurately modeling all physical phenomena is often impractical because sensor responses depend on many variables, such as surface material and orientation.

Probabilistic robotics addresses this limitation by modeling the measurement process as a conditional probability distribution:

$
p(bold(z)_t | bold(x)_t, m)
$

rather than as a deterministic function:

$
bold(z)_t = f(bold(x)_t)
$

This allows uncertainty and inaccuracies in the sensor model to be incorporated into the probabilistic formulation, making it possible to use relatively simple models while accounting for their limitations.

=== Multiple Measurements

Many sensors generate multiple measurement values in a single observation. 

#example[Cameras produce arrays of pixel values (brightness, saturation and color), while range finders generate entire scans containing multiple distance measurements.

If a measurement contains $K$ individual values, it can be represented as:

$
bold(z)_t = {z_t^1, dots, z_t^K}
$

where $z_t^k$ denotes the $k$-th individual measurement (e.g., one range value).

Assuming independence between the noise affecting individual measurements, the overall measurement likelihood can be expressed as the product of the individual measurement likelihoods:

$
p(bold(z)_t | bold(x)_t, m)
=
product_(k=1)^K
p(z_t^k | bold(x)_t, m)
$

This formulation introduces an independence assumption between individual sensor measurements. In practice, this assumption is not always valid, since dependencies may arise from:
- People or objects affecting multiple adjacent sensor measurements.
- Errors in the environment map $m$.
- Approximations in the posterior probability distribution.
]

For simplicity, the independence assumption is adopted.

=== Maps

To model the generation of sensor measurements, it is necessary to describe the environment in which they are generated. 

#definition[Map][A map represents the environment as a collection of objects and their properties, including their locations.

Formally, a map $m$ is defined as a set of $N$ objects:

$
m = {m_1, m_2, dots, m_N}
$

where $N$ is the total number of objects in the environment, and each $m_n$ describes the properties of an object.
]

Maps are generally classified into two representations:

- Feature-based maps: each index $n$ identifies a specific feature in the environment. The corresponding $m_n$ contains the properties and Cartesian coordinates of that feature. These maps describe the environment only at the locations where objects or features are present. They are particularly useful in robotic mapping because the position of individual features can be easily updated as new sensor measurements become available.

- Location-based maps: each index $n$ identifies a specific location in the environment, and $m_n$ describes the properties of that location. In planar maps, elements are commonly denoted by $m_(x,y)$, explicitly identifying the corresponding world coordinates.

Unlike feature-based maps, location-based maps provide information about the entire environment, including both occupied and unoccupied regions (free space). For this reason, they are also referred to as volumetric maps.

A classical location-based representation is the occupancy grid map. 

#definition[Occupancy Grid Map][An occupancy grid map is a location-based representation that assigns a binary occupancy value to each $(x,y)$ coordinate, indicating whether the corresponding location is occupied by an object or free.]

Occupancy grid maps are particularly useful for mobile robot navigation because they allow the robot to identify unoccupied regions and plan collision-free paths.

Throughout probabilistic robotics, the distinction between the physical environment and its map is often omitted. Although sensor measurements are physically generated by objects in the environment, sensor models are conventionally conditioned on the map $m$. Therefore, measurements are represented as depending on the map rather than directly on the physical objects.

== Beam Models of Range Finders
Range finders are among the most popular sensors in robotics. Our first measurement model in this section is therefore an approximative physical model of range finders.

Range finders measure the range to nearby objects. Range may be measured along a beam—which is a good model of the workings of laser range finders—or within a cone—which is the preferable model of
ultrasonic sensors.

#definition[Beam][A *beam* is a straight line along which a range measurement is taken. The beam originates at the sensor and extends in the direction of the sensor's orientation.]

#definition[Range Finder][A *range finder* is a sensor that measures the distance to nearby objects along a beam or within a cone. Range finders are commonly used in robotics for obstacle detection, mapping, and navigation.]

=== The Basic Measurement Algorithm
Our model incorporates four types of measurement errors, all of which are
essential to making this model work: 
+ Small measurement noise
+ Errors due to unexpected objects
+ Errors due to failures to detect objects
+ Random unexplained noise. 

The desired model:
$ p(z_t | x_t,m) $

is therefore a mixture of
four densities, each of which corresponds to a particular type of error:

==== Correct Range with Local Measurement Noise

In an ideal environment, a range finder would always measure the correct distance to the nearest object within its measurement field.

Let $z_t^(k*)$ denote the true range corresponding to the actual measurement $z_t^k$. This value depends on the robot pose $bold(x)_t$ and the environment map $m$.

The true range is determined differently depending on the map representation:
- Location-based maps: using ray casting, which simulates a ray emitted from the sensor until it intersects an occupied location.
- Feature-based maps: searching for the closest feature within the sensor measurement cone.

Even when the sensor correctly identifies the nearest object, the measured range is affected by local measurement noise, caused by factors such as limited sensor resolution and atmospheric effects on the measurement signal.

This noise is modeled using a narrow Gaussian distribution $p_"hit"$, with mean equal to the true range $z_t^(k*)$ and standard deviation $sigma_"hit"$:
$
  p_"hit"(z_t^k | bold(x)_t, m) = cases(
    eta cal(N)(z_t^k; z_t^(k*), sigma_"hit"^2) & "if" 0 <= z_t^k <= z_"max",
    0 & "otherwise"
  )
$

where $cal(N)$ denotes the univariate normal distribution:
$
  cal(N)(z_t^k; z_t^(k*), sigma_"hit"^2) = 1 / sqrt(2 pi sigma_"hit"^2) exp(-(z_t^k - z_t^(k*))^2 / (2 sigma_"hit"^2))
$

The parameter $sigma_"hit"$ represents the standard deviation of the measurement noise and is intrinsic to the sensor model.

Since range measurements are limited to the interval $[0, z_"max"]$, the Gaussian must be normalized over this interval. The normalization factor is:
$
  eta = (integral_0^(z_"max") cal(N)(z_t^k; z_t^(k*), sigma_"hit"^2) dif z_t^k)^(-1)
$

As shown in @6.3a, the Gaussian distribution is centered at the true range $z_t^(k*)$,
#figure(
  image("../images/5/6.3a.png", width: 40%),
  caption: [Gaussian distribution $p_"hit"$ centered at $z_t^(k*)$.],
) <6.3a>
expressing that measurements close to the expected distance are more likely.

==== Unexpected Objects

In real environments, the map $m$ is generally static, whereas the environment itself may be dynamic. Consequently, objects not represented in the map can enter the sensor measurement field and produce unexpectedly short range measurements.

A typical example is a person moving near the robot. Such objects can either be explicitly included in the state vector and their positions estimated, or treated as an additional source of sensor noise.

When treated as sensor noise, unexpected objects can only produce measurements shorter than the expected true range $z_t^(k*)$, not longer.

Furthermore, the probability of detecting an unexpected object decreases with its distance from the sensor. Consider two independently appearing objects at distances $r_1$ and $r_2$, with $r_1 < r_2$. A measurement corresponding to $r_1$ only requires the first object to be present. To measure $r_2$, however, the second object must be present while the first one must be absent. Therefore, shorter measurements are more likely.

This behavior is modeled using an exponential distribution:
$
  p_"short"(z_t^k | bold(x)_t, m) = cases(
    eta lambda_"short" exp(-lambda_"short" z_t^k) & "if" 0 <= z_t^k <= z_t^(k*),
    0 & "otherwise"
  )
$

where $lambda_"short"$ is an intrinsic parameter of the measurement model controlling how quickly the probability decreases with distance.

Since the distribution is restricted to the interval $[0, z_t^(k*)]$, it requires a normalization factor $eta$.

Starting from the normalization condition:
$
  integral_0^(z_t^(k*)) lambda_"short" exp(-lambda_"short" z_t^k) dif z_t^k = 1 - exp(-lambda_"short" z_t^(k*))
$

we obtain:
$
  eta = 1 / (1 - exp(-lambda_"short" z_t^(k*)))
$


@6.3b illustrates the exponential distribution, which decreases as the measured range increases:

#figure(
  image("../images/5/6.3b.png", width: 40%),
  caption: [Exponential distribution $p_"short"$, which decreases as the measured range increases.],
)<6.3b>


==== Sensor Failures

Range finders may sometimes fail to detect objects altogether. This occurs frequently with sonar sensors because of specular reflections, but also with laser range finders when detecting black, light-absorbing objects or when operating under bright sunlight.

A typical consequence of sensor failure is a maximum-range measurement, in which the sensor returns its maximum allowable value $z_"max"$.

This behavior is modeled using a point-mass distribution concentrated at $z_"max"$:
$
  p_"max"(z_t^k | bold(x)_t, m) = I(z_t^k = z_"max") = cases(
    1 & "if" z_t^k = z_"max",
    0 & "otherwise"
  )
$
where $I$ is the indicator function, which returns 1 when its argument is true and 0 otherwise.

Unlike the previous distributions, $p_"max"$ is a discrete distribution and does not possess a probability density function. Nevertheless, it can still be used to evaluate the probability of a measurement.

For visualization purposes, @6.3c represents this point mass as a very narrow uniform distribution centered at $z_"max"$.

#figure(
  image("../images/5/6.3c.png", width: 40%),
  caption: [Point-mass distribution $p_"max"$, which is concentrated at the maximum range $z_"max"$],
)<6.3c>
==== Random Measurements

Finally, range finders may occasionally produce entirely unexplained measurements, for example due to phantom readings caused by sonar reflections or cross-talk between different sensors.

These measurements are modeled using a uniform distribution over the entire sensor measurement range $[0, z_"max"]$:
$
  p_"rand"(z_t^k | bold(x)_t, m) = cases(
    1 / z_"max" & "if" 0 <= z_t^k < z_"max",
    0 & "otherwise"
  )
$
This distribution assigns equal probability to every possible measurement within the sensor range, independently of the expected true distance.

@6.3d 

#figure(
  image("../images/5/6.3d.png", width: 40%),
  caption: [Uniform distribution $p_"rand"$, which assigns equal probability to all measurements within the sensor range.],
)<6.3d>

illustrates the uniform distribution.

==== Mixture of the Four Models

The four distributions describe different sources of measurement uncertainty. To obtain a complete range finder measurement model, they are combined through a weighted average:
$
  p(z_t^k | bold(x)_t, m) = \
  z_"hit" p_"hit"(z_t^k | bold(x)_t, m) +
  z_"short" p_"short"(z_t^k | bold(x)_t, m) +
  z_"max" p_"max"(z_t^k | bold(x)_t, m) +
  z_"rand" p_"rand"(z_t^k | bold(x)_t, m)
$

The four parameters represent the weights associated with each measurement model:
- $z_"hit"$: probability weight of correct measurements with local noise.
- $z_"short"$: probability weight of measurements caused by unexpected objects.
- $z_"max"$: probability weight of sensor failures.
- $z_"rand"$: probability weight of random measurements.

These weights must satisfy:
$
  z_"hit" + z_"short" + z_"max" + z_"rand" = 1
$

The resulting probability distribution combines the characteristics of all four models, allowing the measurement model to account for different types of sensor uncertainty.

A typical density resulting from this linear combination of the individual
densities: 
$
  p(z_t^k | bold(x)_t, m) =
  mat(
    z_"hit";
    z_"short";
    z_"max";
    z_"rand"
  )^T
  dot
  mat(
    p_"hit"(z_t^k | bold(x)_t, m);
    p_"short"(z_t^k | bold(x)_t, m);
    p_"max"(z_t^k | bold(x)_t, m);
    p_"rand"(z_t^k | bold(x)_t, m)
  )
$

 is shown in @6.4

#figure(
  image("../images/5/6.4.png", width: 50%),
  caption: [“Pseudo-density” of a typical mixture distribution $p(z_t^k | x_t,m)$.],
)<6.4>

 illustrates an example of the resulting combined probability distribution.

=== Beam Range Finder Algorithm

The `beam_range_finder_model` algorithm computes the likelihood of an entire range scan $bold(z)_t$, given the robot pose $bold(x)_t$ and the environment map $m$.

It relies on the conditional independence assumption between individual measurements, multiplying their likelihoods to obtain the probability of the complete scan.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Computing the likelihood of a range scan.],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
  #align(left)[
    + *Algorithm beam_range_finder_model*($bold(z)_t, bold(x)_t, m$):
    + $quad q & = 1$
    + $quad$ *for* each measurement $z_t^k$ *do*
    
    +  $quad quad$  Compute expected true range $z_t^(k*)$ using ray casting.

    + $quad quad$  Evaluate the four individual probability distributions.

    + $quad quad$ Combine them using their respective weights to obtain the measurement likelihood.

    + $quad quad $  $q & = q times p(z_t^k | bold(x)_t, m)$
    + $quad$ *return* $q$
  ]
]
]

Formally, the algorithm computes:
$
  q = product_(k=1)^K p(z_t^k | bold(x)_t, m)
$

where each individual likelihood is given by the mixture model defined above.

Thus, the algorithm combines ray casting, the four probabilistic measurement models and the independence assumption to evaluate how likely an observed range scan is for a given robot pose and map.

=== Adjusting the Intrinsic Model Parameters

The intrinsic parameters of the beam-based sensor model determine the shape of the measurement probability distributions. They include:

- *Mixing parameters*: $z_"hit"$, $z_"short"$, $z_"max"$, and $z_"rand"$.
- *Noise parameters*: $sigma_"hit"$ and $lambda_"short"$.

The complete set of intrinsic parameters is denoted by $Theta$.

These parameters can be determined manually, by adjusting the probability distributions until they match the observed sensor behavior, or learned automatically from actual measurement data.

==== Learning Parameters from Sensor Data

One way to determine the intrinsic parameters is to rely on actual sensor measurements.

@6.5 depicts two series of 10,000 measurements obtained with a mobile robot traveling through a typical office environment. Both plots show only range measurements for which the expected range was approximately 3 meters (between 2.9 m and 3.1 m). The left plot depicts the data for sonar sensors, while the right plot shows the corresponding data for laser sensors. The x-axis represents the reading number, while the y-axis represents the measured range.

#figure(
  image("../images/5/6.5.png", width: 100%),
  caption: [Range measurements collected by sonar (left) and laser (right) sensors.],
) <6.5>

The two sensors exhibit substantially different characteristics:

- *Sonar sensors* suffer from greater measurement noise and detection errors. They frequently fail to detect obstacles and instead report the maximum sensor range.
- *Laser sensors* are considerably more accurate, although they occasionally produce false measurements.

These differences motivate learning the intrinsic parameters directly from sensor data.

==== Maximum Likelihood Estimation (MLE)

Given a reference dataset $Z = {z_i}$, the corresponding robot poses $X = {x_i}$, and the map $m$, each measurement $z_i$ is associated with the robot pose $x_i$ at which it was acquired.

The likelihood of the complete dataset is:

$
p(Z | X, m, Theta)
$

The objective is to determine the intrinsic parameters $Theta$ that maximize this likelihood:

$
hat(Theta) = arg max_(Theta) p(Z | X, m, Theta)
$

An estimator that determines parameters by maximizing the likelihood of observed data is called a *Maximum Likelihood (ML) Estimator*.

==== Expectation-Maximization (EM)

The algorithm `learn_intrinsic_parameters` estimates the maximum likelihood parameters using the *Expectation-Maximization (EM)* algorithm.

It requires an initial estimate of $sigma_"hit"$ and $lambda_"short"$ and iteratively performs two steps.

*1. Expectation step (E-step)*

For each measurement $z_i$, the algorithm evaluates the four individual components of the sensor model and computes their normalized probabilities:

$
eta_i = (
  p_"hit"(z_i | x_i,m) +
  p_"short"(z_i | x_i,m) +
  p_"max"(z_i | x_i,m) +
  p_"rand"(z_i | x_i,m)
)^(-1)
$

The probability that the measurement was generated by each component is then estimated:

$
e_(i,"hit") = eta_i p_"hit"(z_i | x_i,m)
$

$
e_(i,"short") = eta_i p_"short"(z_i | x_i,m)
$

$
e_(i,"max") = eta_i p_"max"(z_i | x_i,m)
$

$
e_(i,"rand") = eta_i p_"rand"(z_i | x_i,m)
$

These auxiliary variables, called *responsibilities*, represent the estimated contribution of each component to the observed measurement.

*2. Maximization step (M-step)*

The mixing parameters are updated by averaging the corresponding responsibilities over the entire dataset:

$
z_"hit" = |Z|^(-1) sum_i e_(i,"hit")
$

$
z_"short" = |Z|^(-1) sum_i e_(i,"short")
$

$
z_"max" = |Z|^(-1) sum_i e_(i,"max")
$

$
z_"rand" = |Z|^(-1) sum_i e_(i,"rand")
$

The noise parameters are updated using the weighted measurements:

$
sigma_"hit" =
sqrt(
  (sum_i e_(i,"hit") (z_i-z_i^*)^2) /
  (sum_i e_(i,"hit"))
)
$

$
lambda_"short" =
(sum_i e_(i,"short")) /
(sum_i e_(i,"short") z_i)
$

where $z_i^*$ is the expected measurement obtained from the robot pose and map.

The E-step and M-step are repeated until a convergence criterion is satisfied. Since updating the intrinsic parameters changes the responsibilities, the algorithm must iterate. In practice, approximately twelve iterations are usually sufficient to obtain good estimates.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Learning the intrinsic parameters of the beam-based sensor model from data.],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm learn_intrinsic_parameters*($Z, X, m$):
      + $quad$ *repeat until convergence*
      + $quad quad $ *for* each measurement $z_i$ *do*
      + $quad quad quad$ Compute $eta_i$, the normalization factor.
      + $quad quad quad$ Compute the four responsibilities $e_(i,"xxx")$.
      + $quad quad$ *end for*
      
      $ quad quad quad$ Update the mixing parameters:
      
      + $quad quad quad z_"hit", z_"short", z_"max", z_"rand"$
      +$quad quad quad$ Update the noise parameters:
      + $quad quad  quad sigma_"hit", lambda_"short"$
      + $quad$*end repeat*
      + $quad$ *return* $Theta = {z_"hit",z_"short",z_"max",z_"rand",sigma_"hit",lambda_"short"}$
    ]
  ]
]

==== Analysis of the Learned Sensor Models

The learned probability distributions can be compared for different expected ranges and sensor types.

#figure(
  image("../images/5/6.6.png", width: 70%),
  caption: [pproximation of the beam model based on (a) sonar data and (b) laser
range data. The sensor models depicted on the left were obtained by a maximum
likelihood approximation to the data sets depicted in @6.5.],
)<6.6>
The results highlight several characteristics:

- *Measurement accuracy depends on range:* for both sensor types, shorter expected ranges produce narrower Gaussian distributions, indicating more accurate measurements.
- *Laser sensors are more accurate:* their Gaussian distributions are narrower and they produce fewer maximum-range measurements than sonar sensors.
- *Short and random measurements remain significant:* both sensor types exhibit a relatively high likelihood of these error components.

A high probability assigned to short and random measurements has both a disadvantage and an advantage:

- *Disadvantage:* it reduces the information provided by each measurement, since the likelihood difference between a correct hit and a random measurement becomes smaller.
- *Advantage:* it makes the sensor model more robust to unmodeled systematic disturbances, such as people obstructing the robot's path for extended periods.
==== Application to Robot Localization

The learned sensor model can also be used to evaluate the likelihood of a complete range scan at different robot poses.

#figure(
  image("../images/5/6.7a.png", width: 40%),
  caption: [Likelihood for different positions],
)<6.7a>

The robot is placed in a previously acquired occupancy grid map at its true pose. The likelihood of the observed scan is then evaluated over the map, maximizing over the robot orientation $theta$ to obtain a likelihood distribution in the $x-y$ plane.

#figure(
  image("../images/5/6.7b.png", width: 80%),
  caption: [Likelihood distribution of the range scan projected into the $x-y$ plane.],
)<6.7b>

Darker regions indicate higher likelihood. The regions with the highest likelihood are located along the corridor, since the observed scan is geometrically more consistent with corridor locations than with positions inside the surrounding rooms.

However, the likelihood is spread across a large portion of the corridor, indicating that a single scan is insufficient to determine the robot's exact pose.

This ambiguity is mainly caused by the corridor's geometric symmetry. Furthermore, the likelihood distribution forms two narrow horizontal bands because the robot orientation is unknown: each band corresponds to one of the two possible heading directions consistent with the observed scan.

=== Practical Considerations

Computing the likelihood of all sensor measurements can be computationally expensive, especially for laser range scanners, which produce hundreds of measurements per scan at several scans per second.

Since each beam requires a ray casting operation for every robot pose being evaluated, processing the entire scan may prevent real-time localization.

Several approaches can reduce this computational burden and improve estimation reliability.

- *Measurement subsampling:* instead of processing every beam, only a subset of measurements is considered (e.g., 8 equally spaced measurements instead of 360). This reduces computational cost and also limits the effects of correlated noise, since adjacent measurements are often not independent.

- *Reducing measurement confidence:* when adjacent measurements are strongly correlated, treating them as independent can make the robot overconfident and produce suboptimal estimates. A possible solution is to replace the measurement likelihood with a weaker version:

  $
  p(z_t^k | x_t,m)^alpha
  quad "with" quad alpha < 1
  $

  This reduces the information extracted from each measurement, since its log-likelihood is scaled by $alpha$:

  $
  log p(z_t^k | x_t,m)^alpha =
  alpha log p(z_t^k | x_t,m)
  $

- *Application-specific parameter learning:* instead of learning the intrinsic parameters using a single time step ML estimator, they can be optimized for the final localization task over multiple time steps, for example through gradient descent. This approach can yield better localization results (Thrun, 1998a).

- *Pre-computing ray casting:* since ray casting is the main computational bottleneck, expected ranges $z_t^(k*)$ can be pre-computed for discrete robot poses and stored in lookup tables. This replaces expensive online ray casting with faster table lookups.

  For indoor mobile robot localization, a grid resolution of approximately 15 cm and 2 degrees has been found to provide a good trade-off between memory requirements and computational speed. This approach can achieve speed-ups of an order of magnitude compared with online ray casting, although it requires substantial memory.

=== Limitations of the Beam Model

Despite being closely related to the geometry and physics of range finders, the beam-based sensor model has two major limitations: *lack of smoothness* and *high computational cost*.

==== Lack of smoothness

In cluttered environments containing many small obstacles, such as chairs and tables, even small changes in the robot pose can significantly affect the expected range of a sensor beam.

Consequently, the measurement likelihood $p(z_t^k | x_t,m)$ can vary abruptly with the robot pose $x_t$, making the model highly discontinuous. The heading direction $theta_t$ is particularly sensitive, since small angular changes can produce large displacements in the $x-y$ plane at greater distances.

This lack of smoothness has two important consequences:

- *Approximate belief representations:* nearby robot poses can have significantly different likelihoods. Therefore, an approximate belief representation may fail to capture the correct state, introducing errors in the posterior distribution.
- *Hill climbing methods:* the large number of local maxima makes optimization prone to getting trapped in local minima, preventing the identification of the most likely robot pose.

==== High computational cost

Evaluating the likelihood of each sensor measurement requires ray casting, which is computationally expensive when repeated for many measurements and candidate robot poses.

Pre-computing expected ranges over a discrete three-dimensional pose grid can reduce the runtime cost, but introduces two drawbacks:

- The initial pre-computation is computationally expensive.
- The resulting lookup tables require substantial memory because they cover a large three-dimensional state space.

Thus, pre-computation improves runtime performance at the expense of increased memory requirements and an expensive offline initialization phase.


== Likelihood Fields for Range Finders

The *likelihood field model* is an alternative to the beam-based range finder model that overcomes some of its limitations. The resulting posterior distributions are much smoother, even in cluttered environments, and the computation is more efficient.

Unlike the beam-based model, the likelihood field does not have a plausible physical interpretation. It is an *ad hoc* algorithm that does not necessarily compute a conditional probability derived from a meaningful generative model of sensor physics. Nevertheless, it works well in practice.

=== Mapping Measurements into Global Coordinates

The key idea is to project the endpoints of the sensor measurements into the global coordinate system of the map.

To perform this transformation, we need to know the robot pose, the sensor position relative to the robot, and the orientation of the sensor beam.

Let the robot pose at time $t$ be:

$
bold(x)_t =
mat(
  x;
  y;
  theta
)
$

The sensor position relative to the robot's local coordinate frame is described by:

$
bold(x)_(k,"sens") =
mat(
  x_(k,"sens");
  y_(k,"sens")
)
$

The angular orientation of the sensor beam relative to the robot heading is denoted by $theta_(k,"sens")$. Both the sensor position and its angular orientation are sensor-specific parameters.

The endpoint of the measurement $z_t^k$ is transformed into global coordinates as follows:

$
bold(x)_(z_t^k) =
mat(
  x_(z_t^k);
  y_(z_t^k)
)
=
mat(
  x;
  y
)
+
mat(
  cos theta & -sin theta;
  sin theta & cos theta
)
mat(
  x_(k,"sens");
  y_(k,"sens")
)
+
z_t^k
mat(
  cos(theta + theta_(k,"sens"));
  sin(theta + theta_(k,"sens"))
)
$

This transformation accounts for:
- The robot position in the global frame.
- The sensor displacement relative to the robot.
- The direction and range of the measured sensor beam.

#note[
The endpoint coordinates are meaningful only when the sensor detects an obstacle. If the range sensor returns its maximum value $z_t^k = z_max$, the resulting coordinates have no physical meaning, even though the measurement still carries information.
]

Therefore, the likelihood field model simply discards maximum-range measurements.

=== Measurement Probability Model

Similar to the beam-based range finder model, the likelihood field model considers three sources of noise and uncertainty:

==== Measurement Noise

Measurement noise is modeled using a zero-centered Gaussian distribution.

Given the endpoint coordinates $bold(x)_(z_t^k)$, let $"dist"$ denote the Euclidean distance between the measured endpoint and the nearest occupied location in the map $m$:

$
"dist" =
min_((x',y') \in m)
sqrt(
  (x_(z_t^k)-x')^2 +
  (y_(z_t^k)-y')^2
)
$

The probability of a sensor measurement is then given by:

$
p_"hit" (z_t^k | bold(x)_t,m)
=
epsilon_(sigma_"hit")("dist")
$per

where $epsilon_(sigma_"hit")$ is a zero-centered Gaussian distribution with standard deviation $sigma_"hit"$.

The probability is highest when the measured endpoint lies directly on an obstacle and decreases as its distance from the nearest obstacle increases.

#figure(
  image("../images/5/6.8.png", width: 80%),
  caption: [
    (a) Example environment with three obstacles (gray). The robot is located towards the bottom of the figure and takes a measurement $z_t^k$ as indicated by the dashed line.

    (b) Likelihood field for this obstacle configuration. The darker a location, the less likely it is to perceive an obstacle there. The probability $p(z_t^k | bold(x)_t,m)$ for the specific sensor beam is shown in @6.9.
  ]
) <6.8>

The likelihood field represents the probability of detecting an obstacle as a function of its global $(x,y)$ coordinates.

The density $p_"hit"$ can also be obtained by intersecting the likelihood field with the sensor axis, indicated by the dashed line in @6.8. The resulting one-dimensional probability distribution is shown in @6.9(a).

==== Sensor Failures

As in the beam-based model, maximum-range readings are assigned a distinct likelihood. This is modeled using a point-mass distribution:

$
p_"max" (z_t^k | bold(x)_t,m)
$

#definition[Point-Mass Distribution][
A point-mass distribution is a probability distribution that assigns all its probability to a single point.
]

==== Unexplained Random Measurements

Finally, a uniform distribution is used to model random measurements caused by unexplained perception errors:

$
p_"rand" (z_t^k | bold(x)_t,m)
$

==== Combined Measurement Model

The desired measurement probability combines all three distributions using the mixing parameters $z_"hit"$, $z_"rand"$, and $z_"max"$:

$
p(z_t^k | bold(x)_t,m)
=
z_"hit" p_"hit" (z_t^k | bold(x)_t,m)
+
z_"rand" p_"rand" (z_t^k | bold(x)_t,m)
+
z_"max" p_"max" (z_t^k | bold(x)_t,m)
$

#figure(
  image("../images/5/6.9.png", width: 80%),
  caption: [
    (a) Probability $p_"hit" (z_t^k)$ as a function of the measurement $z_t^k$, for the situation depicted in @6.8. Here the sensor beam passes by three obstacles, with respective nearest points $o_1$, $o_2$, and $o_3$.

    (b) Sensor probability $p(z_t^k | bold(x)_t,m)$, obtained for the situation depicted in @6.8, by adding the two uniform distributions.
  ]
) <6.9>

The resulting distribution combines the Gaussian likelihood $p_"hit"$ with the maximum-range and random measurement distributions, as illustrated in @6.9(b).

As for the beam-based sensor model, the mixing parameters can be adjusted manually or learned using the maximum likelihood (ML) estimator.

#definition[Likelihood Field][
A representation of the likelihood of detecting an obstacle as a function of its global $(x,y)$ coordinates is called a *likelihood field*.
]

=== Likelihood Field Range Finder Algorithm

The algorithm computes the probability of an entire sensor scan by multiplying the individual measurement probabilities, assuming independence between the noise affecting different sensor beams.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Likelihood field range finder model]
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
     +  *Algorithm* Likelihood_field_range_finder_model($z_t, bold(x)_t, m$)

    + $quad quad$ Initialize the accumulated measurement probability:
        $q = 1$

    + $quad quad$ For each sensor measurement $z_t^k$:

    + $quad quad quad$ If $z_t^k != z_max$:

     $quad quad quad quad $Transform the measurement endpoint into global coordinates:

    + $quad quad quad quad x_(z_t^k) =
            x +
            x_(k,"sens") cos theta -
            y_(k,"sens") sin theta +
            z_t^k cos(theta + theta_(k,"sens"))
            $
    + $quad quad quad quad y_(z_t^k) =
            y_(z_t^k) =
            y +
            y_(k,"sens") cos theta +
            x_(k,"sens") sin theta +
            z_t^k sin(theta + theta_(k,"sens"))
            $

      $quad quad quad quad$ Compute the Euclidean distance to the nearest occupied location in the map:

    + $quad quad quad quad "dist" =
            min_((x',y') in m)
            sqrt(
              (x_(z_t^k)-x')^2 +
              (y_(z_t^k)-y')^2
            )
            $

      $quad quad quad quad $ Update the accumulated probability:

    + $quad quad quad quad q = q * (
              z_"hit" * "prob"("dist",sigma_"hit")
              + z_"rand" / z_max
            )
            $

    + $quad$  *Return:* $q$
    ]
  ]
]

The algorithm follows the same outer-loop structure as the beam-based model. The accumulated probability $q$ is initialized to one and updated for every valid measurement.

The condition checks whether the sensor reading corresponds to the maximum range. If so, the measurement is ignored.

For all other measurements, the algorithm:
- Computes the endpoint coordinates in the global reference frame.
- Finds the nearest occupied location in the map and calculates its Euclidean distance.
- Evaluates the Gaussian probability using $"prob"("dist",sigma_"hit")$.
- Combines the Gaussian likelihood with the uniform random measurement component.
- Multiplies the resulting probability by the accumulated likelihood.

The function $"prob"("dist",sigma_"hit")$ computes the probability density of $"dist"$ under a zero-centered Gaussian distribution with standard deviation $sigma_"hit"$.

=== Computational Efficiency

The search for the nearest occupied location in the map is the most computationally expensive operation in the likelihood field algorithm.

To speed up this search, it is advantageous to *pre-compute the likelihood field*. In this way, calculating the probability of a measurement requires only a coordinate transformation followed by a table lookup.

#note[
When a discrete grid is used, the lookup provides only an approximation because it might return coordinates that do not correspond exactly to the nearest obstacle.

However, the resulting approximation typically has only a small effect on the measurement probability $p(z_t^k | bold(x)_t,m)$, even when moderately coarse grids are used.
]

#example[
Consider a sensor endpoint projected into the global coordinate system. Instead of tracing the entire sensor beam and evaluating its possible intersections with obstacles, the likelihood field directly retrieves the probability associated with the endpoint location.

If the endpoint lies close to an occupied cell, the Gaussian likelihood is high. If it lies far from any obstacle, the likelihood is low.
]


=== Extensions

A key advantage of the likelihood field model over the beam-based model is its *smoothness*. Due to the smoothness of the Euclidean distance function, small changes in the robot pose $bold(x)_t$ only produce small changes in the resulting measurement probability distribution $p(z_t^k | bold(x)_t,m)$.

Another advantage is that the pre-computation takes place in 2-D rather than 3-D, reducing the amount of information that needs to be stored.

However, the likelihood field model has three main disadvantages:

+ *Dynamic obstacles:* The model does not explicitly account for people and other dynamic objects that might cause unexpected short-range measurements.

+ *Visibility constraints:* The model treats sensors as if they could see through walls. This is because ray casting is replaced by a nearest neighbor search, which cannot determine whether the path between the sensor and a measured endpoint is intercepted by an obstacle.

+ *Map uncertainty:* The model does not account for uncertainty in the map. In particular, it cannot properly handle unexplored areas, where the map is highly uncertain or unspecified.

The basic algorithm `likelihood_field_range_finder_model` can be extended to reduce the impact of these limitations.

One possible extension consists in classifying map occupancy values into three categories instead of only two:

- *Occupied:* Locations containing obstacles.
- *Free:* Locations known to be free of obstacles.
- *Unknown:* Unexplored locations for which occupancy information is unavailable.

When a sensor measurement endpoint $bold(x)_(z_t^k)$ falls into the *unknown* region, its probability is assumed to be constant:

$
p(z_t^k | bold(x)_t,m) = 1 / z_max
$

This is a crude probabilistic model, since it assumes that every sensor measurement is equally likely in unexplored space.

#figure(
  image("../images/5/6.10.png", width: 80%),
  caption: [(a) Occupancy grid map of the San Jose Tech Museum, (b) pre-processed
likelihood field.]
) <6.10>

As illustrated in @6.10, the distance to the nearest obstacle is used only inside the map, corresponding to the explored terrain. Outside the explored region, the measurement probability $p(z_t^k | bold(x)_t,m)$ is constant.

For computational efficiency, it is advantageous to pre-compute the nearest neighbor for a fine-grained 2-D grid.

#figure(
  image("../images/5/6.11.png", width: 80%),
  caption: [(a) Sensor scan, from a bird’s eye perspective. The robot is placed at the
bottom of this figure, generating a proximity scan that consists of the 180 dots in front
of the robot. (b) Likelihood function generated from this sensor scan. The darker a
region, the smaller the likelihood for sensing an object there. Notice that occluded
regions are white, hence infer no penalty.]
) <6.11>

Likelihood fields can also be defined over the visible space covered by the most recent scan, which effectively defines a *local map*.

As shown in @6.11, this representation plays an important role in techniques that align individual sensor scans.


== Feature-Based Measurement Models

Feature-based  measurement models are based on the idea of extracting relevant features from sensor data to improve the accuracy and efficiency of the robot's perception.

=== Feature Extraction

The sensor models discussed so far are all based on *raw sensor measurements*. An alternative approach consists in extracting *features* from the measurements.

If we denote the feature extractor as a function $f$, the features extracted from a range measurement are given by:

$
f(z_t)
$

Most feature extractors extract a small number of features from high-dimensional sensor measurements.

A key advantage of this approach is the substantial reduction in computational complexity. While inference in the high-dimensional measurement space can be computationally expensive, inference in the corresponding low-dimensional feature space can be orders of magnitude more efficient.

The discussion of specific algorithms for feature extraction is beyond the scope of this course. The literature provides a wide range of feature extraction techniques for different types of sensors.

For range sensors, common features include:

- *Lines*, which typically correspond to walls.
- *Corners*, which correspond to corners in the environment.
- *Local minima* in range scans, which may correspond to objects such as tree trunks.

When cameras are used for navigation, image processing falls into the domain of *computer vision*. Computer vision provides numerous techniques for extracting features from camera images.

Popular visual features include edges, corners, distinctive patterns, and objects with distinctive appearances.

In robotics, it is also common to define entire places as features, such as hallways and intersections.

=== Landmark Measurements

In many robotics applications, features correspond to distinct objects in the physical world. For example, in indoor environments, features may correspond to doorposts or windowsills, whereas outdoors they may correspond to tree trunks or corners of buildings.

#definition[Landmarks][
Physical objects that are used as features for robot navigation are called *landmarks*.
]

The most common model for processing landmarks assumes that the sensor can measure the *range* and *bearing* of a landmark relative to the robot's local coordinate frame.

Sensors providing these measurements are called *range and bearing sensors*.

The existence of a range-and-bearing sensor is a reasonable assumption. Any local feature extracted from range scans comes with range and bearing information. Similarly, visual features detected using stereo vision also provide range and bearing information.

In addition to range and bearing, the feature extractor may generate a *signature*.

#definition[Landmark Signature][
A *signature* is a numerical value that characterizes a landmark. For example, it may represent the average color of the observed landmark.

Alternatively, it may be an integer identifying the type of landmark or a multidimensional vector describing several properties, such as its height and color.
]

Let $r$ denote the range, $phi$ the bearing, and $s$ the signature of an observed landmark.

The feature vector is represented as a collection of triplets:

$
f(z_t) =
product_i f_t^i
=
{
mat(r_t^1;phi_t^1;s_t^1),
mat(r_t^2;phi_t^2;s_t^2),
dots
}
$ <6.38>

The number of features identified at each time step is variable.

Many probabilistic robotics algorithms assume *conditional independence* between the features. Under this assumption, the probability of the complete feature vector can be expressed as the product of the individual feature probabilities:

$
p(f(z_t) | bold(x)_t,m)
=
product_i
p(r_t^i,phi_t^i,s_t^i | bold(x)_t,m)
$ <6.39>

Conditional independence holds when the noise affecting each individual measurement $(r_t^i,phi_t^i,s_t^i)^T$ is independent of the noise affecting every other measurement $(r_t^j,phi_t^j,s_t^j)^T$, for $i != j$.

Under this assumption, features can be processed one at a time, just as in the range measurement models discussed previously. This considerably simplifies the development of algorithms implementing probabilistic measurement models.

Let us now define a sensor model for features.

At the beginning of this chapter, two types of maps were distinguished: *feature-based maps* and *location-based maps*. Landmark measurement models are usually defined only for feature-based maps.

A feature-based map consists of a list of features:

$
m = {m^1,m^2,dots,m^n}
$

Each feature may possess a signature and a location coordinate.

The location of a feature $m^j$, denoted by $m_x^j$ and $m_y^j$, corresponds to its coordinates in the global reference frame of the map.

The measurement vector for a noise-free landmark sensor can be easily specified using standard geometric relationships.

Noise in landmark perception is modeled using independent Gaussian noise affecting the range, bearing, and signature.

The resulting measurement model considers the case in which the $i$-th observed feature at time $t$ corresponds to the $j$-th landmark in the map.

As usual, the robot pose is represented by:

$
bold(x)_t =
mat(
  x;
  y;
  theta
)
$

The measurement model is:

$
mat(
  r_t^i;
  phi_t^i;
  s_t^i
)
=
mat(
  sqrt((m_x^j-x)^2+(m_y^j-y)^2);
  tan^(-1)(m_y^j-y,m_x^j-x)-theta;
  s^j
)
+
mat(
  epsilon_(sigma_r);
  epsilon_(sigma_phi);
  epsilon_(sigma_s)
)
$ <6.40>

Here, $epsilon_(sigma_r)$, $epsilon_(sigma_phi)$, and $epsilon_(sigma_s)$ are zero-mean Gaussian error variables with standard deviations $sigma_r$, $sigma_phi$, and $sigma_s$, respectively.

The three noise components are assumed to be independent.

=== Sensor Model with Known Correspondence

A key problem associated with range-and-bearing sensors is known as the *data association problem*.

#definition[Data Association Problem][
The *data association problem* arises when observed landmarks cannot be uniquely identified, so that uncertainty remains regarding the identity of an observed feature and its correspondence to a landmark in the map.
]

To develop a range-and-bearing sensor model, it is useful to introduce a *correspondence variable* between an observed feature $f_t^i$ and a landmark $m^j$ in the map.

This variable is denoted by $c_t^i$ and takes values in:

$
c_t^i in {1,dots,N+1}
$

where $N$ is the number of landmarks in the map $m$.

If $c_t^i=j <= N$, the $i$-th feature observed at time $t$ corresponds to the $j$-th landmark in the map.

In other words, $c_t^i$ represents the true identity of the observed feature.

The only exception is the case:

$
c_t^i = N+1
$

In this case, the observed feature does not correspond to any feature in the map.

This possibility is important for handling *spurious landmarks*, but it is also relevant to robotic mapping, where the robot may encounter landmarks that have not previously been observed or included in the map.

The following algorithm computes the probability of a feature measurement $f_t^i$ when its correspondence $c_t^i$ is known and satisfies $c_t^i <= N$.

The algorithm first retrieves the corresponding landmark from the map. It then calculates the true range and bearing to that landmark and evaluates the probability of the observed range, bearing, and signature.

The individual probabilities are multiplied under the assumption that the measurement noise affecting these three quantities is independent.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Landmark model with known correspondence]
)[
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #set text(size: 9pt)
    #align(left)[
    + *Algorithm* `landmark_model_known_correspondence`($f_t^t, c_t^i, x_t, m)$
   
      $quad$ Retrieve the corresponding landmark index:

    + $quad j = c_t^i$

      $quad$ Calculate the true range to the landmark:

    + $quad hat(r) = sqrt((m_x^j-x)^2+(m_y^j-y)^2)$

      $quad$ Calculate the true bearing to the landmark:

    + $quad hat(phi) = tan^(-1)(m_y^j-y,m_x^j-x)-theta$

      $quad$ Calculate the measurement probability:

    + $quad q = "prob"(r_t^i-hat(r),sigma_r) dot "prob"(phi_t^i-hat(phi),sigma_phi) dot "prob"(s_t^i-s^j,sigma_s)$

      $quad$ Return the measurement probability:

    + $quad$ *Return:* $q$.
    ]
  ]
]

The algorithm's  output is the numerical probability of the observed feature given its known correspondence, the map, and the robot pose:

$
p(f_t^i | c_t^i,m,bold(x)_t)
$

=== Sampling Poses

Sometimes it is desirable to sample robot poses $bold(x)_t$ that correspond to a measurement $f_t^i$ with known feature identity $c_t^i$.

Sampling algorithms of this kind have already been encountered in the previous chapter, where robot motion models were discussed. Similar sampling models are also useful for sensor models.

For example, when performing global robot localization, it is useful to generate pose samples that incorporate sensor measurements. These samples can provide initial guesses for the robot pose.

In the general case, sampling robot poses $bold(x)_t$ corresponding to a sensor measurement $z_t$ is difficult. However, for the landmark measurement model, an efficient sampling algorithm can be derived.

Such sampling is possible only under additional assumptions. In particular, we need to know the prior distribution:

$
p(bold(x)_t | c_t^i,m)
$

For simplicity, let us assume that this prior is uniform, although this is generally not the case.

Using Bayes' rule, we obtain:

$
p(bold(x)_t | f_t^i,c_t^i,m)
=
eta
p(f_t^i | c_t^i,bold(x)_t,m)
p(bold(x)_t | c_t^i,m)
$

Under the uniform prior assumption, the prior can be absorbed into the normalization constant $eta$, giving:

$
p(bold(x)_t | f_t^i,c_t^i,m)
=
eta
p(f_t^i | c_t^i,bold(x)_t,m)
$ <6.41>

Therefore, sampling from $p(bold(x)_t | f_t^i,c_t^i,m)$ can be achieved by using the inverse of the sensor model $p(f_t^i | c_t^i,bold(x)_t,m)$.

The following algorithm samples robot poses from a landmark measurement with known correspondence.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Sampling poses from a landmark measurement with known correspondence]
)[
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #set text(size: 9pt)
#align(left)[
    + *Algorithm* `sample_landmark_model_known_correspondence`(f_t^i, c_t^i, m)
    
      $quad$ Retrieve the corresponding landmark index:

    + $quad j = c_t^i$

      $quad$ Sample a random angle:

    + $quad hat(gamma) = "rand"(0, 2 pi)$

     $quad$ Sample a perturbed range:

    + $quad hat(r) = r_t^i + "sample"(sigma_r)$

     $quad$ Sample a perturbed bearing:

    + $quad hat(phi) = phi_t^i + "sample"(sigma_phi)$

      $quad$ Calculate the robot position:

    + $quad x = m_x^j + hat(r) cos(hat(gamma))
    $
    + $quad y = m_y^j + hat(r) sin(hat(gamma))
      $

      $quad$Calculate the robot orientation:

    + $quad theta = hat(gamma)-pi-hat(phi)
      $

      $quad$ Return the sampled pose:

    + $quad bold(x)_t = mat(x;y;theta)
      $

    + $quad$ *Return:* Sampled robot pose $bold(x)_t$.
    ]
  ]
]

The algorithm is not immediately intuitive.

Even in the noise-free case, observing a landmark does not uniquely determine the robot's position. Instead, the robot may be located anywhere on a circle around the landmark, whose radius corresponds to the measured range.

This ambiguity also follows from the fact that range and bearing provide only two constraints in the three-dimensional space of robot poses $(x,y,theta)$.

To implement the pose sampler, it is therefore necessary to sample the remaining free parameter, which determines the robot's position along the circle around the landmark.

This parameter is denoted by $hat(gamma)$ and is randomly selected in the third step of the alorithm.
The next two steps perturb the measured range and bearing. This exploits the fact that, for Gaussian distributions, the mean and the measurement are treated symmetrically.

Finally, the robot position and orientation are recovered using the sampled values $hat(gamma)$, $hat(r)$, and $hat(phi)$.

#figure(
  image("../images/5/6.13.png", width: 85%),
  caption: [
    Landmark detection model:

    (a) Posterior distribution of the robot pose given that it detected a landmark at a distance of 5 m and a relative bearing of 30 degrees, projected onto the 2-D plane.

    (b) Sample robot poses generated from such a detection. The lines indicate the orientation of the poses.
  ]
) <6.13>

Figure @6.13 illustrates the posterior distribution $p(bold(x)_t | f_t^i,c_t^i,m)$ on the left and a sample generated using the algorithm `sample_landmark_model_known_correspondence` on the right.

The posterior distribution is projected into the $(x,y)$ space, where it forms a ring around the landmark with radius corresponding to the measured range $r_t^i$.

In the three-dimensional pose space, this distribution forms a spiral that unfolds the ring according to the robot orientation $theta$.

=== Further Considerations

Both algorithms for landmark-based measurements presented above assume that the correspondence between observed features and map landmarks is known.

The case of unknown correspondence will be discussed in detail in later sections, when addressing algorithms for localization and mapping under unknown correspondence.

A further consideration concerns the use of landmark signatures.

Most published algorithms do not explicitly incorporate appearance features. When signatures are not provided, all landmarks are treated as identical, making the data association problem of estimating the correspondence variables more difficult.

The signature has been included in the measurement model because it provides a valuable source of information that can often be easily extracted from sensor measurements.

As discussed earlier, the main motivation for using features instead of the full measurement vector is computational. Managing a few hundred features is much easier than processing billions of raw range measurements.

However, reducing measurements to features comes at a price.

In the robotics literature, features are often mistakenly treated as *sufficient statistics* of the measurement vector $z_t$.

#definition[Sufficient Statistics][
Let $X$ be a variable of interest, such as a map or a robot pose, and let $Y$ represent additional information that may be available, such as past sensor measurements.

The feature extractor $f$ produces sufficient statistics of the measurement vector $z_t$ if:

$
p(X | z_t,Y)
=
p(X | f(z_t),Y)
$

In other words, the extracted features retain all the information contained in the original measurement vector that is relevant to estimating $X$, given the additional information $Y$.
]

In practice, however, a considerable amount of information is sacrificed when using features instead of the full measurement vector.

This loss of information makes certain problems more difficult, such as the data association problem of determining whether the robot has revisited a previously explored location.

#example[
The effects of feature extraction can be understood through a simple example.

When opening your eyes, the visual image of the surrounding environment is probably sufficient to determine unambiguously where you are, even if your global position was uncertain beforehand.

If, on the other hand, you only perceive a few features, such as the relative positions of doorposts and windowsills, you would probably be much less certain about your location. The available information might even be insufficient for global localization.
]

With the advent of faster computers, features have gradually lost importance in robotics.

In particular, when using range sensors, most state-of-the-art algorithms rely on dense measurement vectors and dense location-based maps to represent the environment.

Nevertheless, features remain useful for educational purposes. They allow us to introduce the basic concepts of probabilistic robotics and, with appropriate treatment of problems such as the correspondence problem, they can also be applied when maps consist of dense sets of scan points.

For this reason, several algorithms in this notes are first introduced using feature-based representations and subsequently extended to work with raw sensor measurements.


== Practical Considerations in Robot Perception

The choice of a measurement model requires a trade-off between *physical realism* and its suitability for the algorithm using it. A physically realistic model may exhibit undesirable properties, such as probabilities that are not smooth with respect to the robot pose, potentially causing problems for algorithms such as particle filters.

In general, more accurate models that extract more information from sensor measurements are preferable. Feature-based models, however, reduce the available information by projecting high-dimensional measurements into a lower-dimensional feature space. This may lead to inferior results, although it provides computational advantages.

Another important issue is *overconfidence*. To make probabilistic algorithms computationally tractable, dependencies between measurements and latent variables present in the physical world are often ignored. Consequently, algorithms that integrate multiple observations may accumulate excessive confidence, eventually leading to incorrect conclusions.

To mitigate this problem, it is useful to artificially reduce the information conveyed by sensor measurements.
#remark[ One possibility is to project measurements into a lower-dimensional feature space, although this introduces information loss. A better alternative is to uniformly reduce the information by raising the measurement model to a power $alpha$. This reduces the confidence of the model without introducing additional variance into the outcome of the probabilistic algorithm.
]

== Mobile Robot Localization
This section introduces a number of concrete algorithms for mobile robot
localization.

=== Introduction to mobile robot localization

#definition[Mobile robot localization][Mobile robot localization is the problem of determining the pose of a robot relative to a given map of the environment. It is often called *position estimation*. Mobile robot localization is an instance of the general localization problem, which is the most basic perceptual problem in robotics.]

Nearly all robotics tasks require knowledge of the location of objects that are being manipulated.

The techniques described in this and subsequent sections are equally applicable for object localization tasks.

@7.1 

#figure(
  image("../images/5/7.1.png", width: 70%),
  caption:[Graphical model of mobile robot localization. The value of shaded nodes are known: the map m, the measurements z, and the controls u. The goal of localization is to infer the robot pose variables x.]
)<7.1>
depicts a graphical model for the mobile robot localization problem. The robot is given a map of its environment and its goal is to determine its position relative to this map given the perceptions of the environment and its movements.

#note[Mobile robot localization can be seen as a problem of coordinate transformation. Maps are described in a global coordinate system, which is independent of a robot’s pose.]

#definition[Localization][Localization is the process of establishing correspondence between the map coordinate system and the robot’s local coordinate system.]

Knowing the coordinate transformation allows the robot to express the location of objects of interest in its own coordinate frame, which is essential for navigation. 

Given the robot pose $ x_t = (x, y, theta)^T $ this transformation can be determined, assuming the pose is expressed in the same coordinate frame as the map.

#note[However, the robot pose cannot usually be measured directly, since robots do not possess noise-free sensors for measuring it. Instead, it must be inferred from sensor data. A single measurement is generally insufficient to determine the robot's pose, so information must be integrated over time. ]

#example[In a building with similar-looking corridors, a single range scan may not be sufficient to identify the robot's location.]

Localization techniques support different map representations, including feature-based maps, metric maps, topological maps, occupancy grids, and image mosaics. Localization assumes that an accurate map is already available.

This section presents probabilistic algorithms for mobile robot localization, all based on variants of the Bayes filter. It discusses their advantages, limitations, and extensions for different localization problems.

=== A Taxonomy of Localization Problems

Localization problems differ in difficulty depending on the initial knowledge available to the robot, the environment, and the way localization is performed. We distinguish four main dimensions.

#definition[Local vs. Global Localization][
  Localization problems can be classified according to the robot's initial knowledge of its pose:

  - *Position Tracking*: assumes that the initial robot pose is known. The robot only needs to account for motion uncertainty, which is generally small. Pose uncertainty is therefore often represented by a unimodal distribution, such as a Gaussian.

  - *Global Localization*: assumes that the initial robot pose is unknown. The robot must determine its position without assuming that the pose error is bounded. Multiple hypotheses may be necessary, making this problem more difficult than position tracking.

  - *Kidnapped Robot Problem*: extends global localization by considering situations in which the robot is unexpectedly moved to another location during operation. The robot may incorrectly believe it knows its pose, so it must be able to detect localization failures and recover.
]

#note[
  The kidnapped robot problem is important even when physical kidnapping is unlikely, since localization algorithms cannot be guaranteed never to fail. Their ability to recover from failures is essential for autonomous operation.
]

#definition[Static vs. Dynamic Environments][
  Another important dimension concerns changes in the environment:

  - *Static Environment*: only the robot moves, while all other objects remain fixed. This assumption simplifies probabilistic localization.

  - *Dynamic Environment*: other objects may change their position or configuration over time. Examples include people, movable furniture, doors, and changing daylight conditions for camera-equipped robots.
]

Dynamic environments can be handled in two main ways:
- Include moving entities in the state vector, increasing the computational and modeling complexity.
- Filter sensor measurements to reduce the effects of unmodeled dynamic objects.

#definition[Passive vs. Active Localization][
  Localization can also be classified according to whether the localization algorithm controls the robot's motion:

  - *Passive Localization*: the algorithm only observes the robot's movements, which are determined by other tasks or controllers.

  - *Active Localization*: the algorithm controls the robot's movements to reduce localization uncertainty or avoid risks caused by an uncertain pose.
]

#example[Localization in a Symmetric Corridor][
  Consider a robot navigating a symmetric corridor. Its belief may contain two possible symmetric poses, making it impossible to determine which pose is correct using measurements collected inside the corridor.

  By actively moving into a room, the robot can exploit additional environmental information to resolve this ambiguity.

#figure(
  image("../images/5/7.3.png", width: 40%),
  caption: [Active localization in a symmetric corridor. The robot must move into a room to resolve the ambiguity between two possible poses.]
)
]

Active localization generally provides better localization results, but requires control over the robot. In practice, passive localization is also necessary because robots must remain capable of localizing themselves while performing other tasks.

#definition[Single-Robot vs. Multi-Robot Localization][
  The final dimension concerns the number of robots involved:

  - *Single-Robot Localization*: considers one robot, with all measurements collected by its own sensors.

  - *Multi-Robot Localization*: considers teams of robots. If robots can detect each other and estimate their relative positions, one robot's localization belief can help improve another's.
]

Multi-robot localization introduces additional challenges concerning belief representation and communication between robots.

#note[
  These four dimensions describe the main characteristics affecting localization difficulty. Other relevant factors include the amount of information provided by sensor measurements, information lost through motion, and environmental symmetry. Symmetric environments are generally more difficult because they introduce additional localization ambiguities.
]

=== Markov Localization

Markov Localization is the direct application of the Bayes Filter to mobile robot localization. It estimates the robot's pose by combining motion information and sensor measurements, given a map $m$.

#definition[Markov Localization][
  Markov Localization updates the robot's belief at each time step through two operations:

  - *Prediction*: uses the motion model to estimate the new pose belief.
  - *Correction*: uses the measurement model and the map to update the predicted belief.

  The resulting belief is:

  $
  "bel"(x_t) = eta p(z_t | x_t, m)
  integral p(x_t | u_t, x_(t-1), m)
  "bel"(x_(t-1)) dif x_(t-1)
  $

  where $u_t$ is the motion input, $z_t$ is the sensor measurement, $m$ is the map, and $eta$ is a normalization factor.
]

The map is used by the measurement model and may also be incorporated into the motion model. Markov Localization can address position tracking, global localization, and the kidnapped robot problem in static environments.

The initial belief $"bel"(x_0)$ depends on the localization problem:

- *Position Tracking*: when the initial pose is known, the belief is initialized as a point-mass distribution centered at the known pose $bar(x)_0$. If the initial pose is only approximately known, a narrow Gaussian distribution can be used instead:

  $
  "bel"(x_0) = delta(x_0 - bar(x)_0)
  $

  $
  "bel"(x_0) = N(x_0; bar(x)_0, Sigma)
  $

  where $Sigma$ represents the initial pose uncertainty.

- *Global Localization*: when the initial pose is completely unknown, the belief is initialized uniformly over all valid poses in the map:

  $
  "bel"(x_0) = 1 / (|X|)
  $

  where $|X|$ is the volume of the valid pose space.

- *Partial Knowledge*: when some information about the initial position is available, the belief can be restricted accordingly. For example, if the robot is known to start inside a specific corridor, the initial belief can be uniform within that corridor and zero elsewhere.

#example[Markov Localization in a One-Dimensional Hallway][
  Consider a hallway with three identical doors. Initially, the robot knows its heading direction but not its position. Its initial belief is therefore uniform over all possible locations.


  As the robot observes a door, the measurement model assigns higher probability to positions consistent with that observation. 


  Multiplying the measurement probability by the prior belief produces a multi-modal posterior, since multiple doors are indistinguishable.

  As the robot moves, the motion model propagates the belief through the possible outcomes of the movement. Motion uncertainty spreads and flattens the distribution.
]

#block(
fill: palettes.light.eg.transparentize(86%),
stroke: (left: 2.5pt + palettes.light.eg),
inset: 12pt,
)[

  A subsequent observation updates the belief again, concentrating probability around the most likely robot position. Repeated movements and measurements progressively improve localization.


#figure(
  image("../images/5/7.5.png", width: 55%),
  caption: [Markov Localization in a one-dimensional hallway with three indistinguishable doors. The belief is progressively updated through sensor measurements and robot motion.]
)
]

Markov Localization is independent of the underlying representation of the state space. It can therefore be implemented using different probabilistic representations, including:

- *Kalman Filters*: represent the belief through its first and second moments.
- *Grid-Based Filters*: represent the belief using discrete distributions over the state space.
- *Particle Filters*: represent the belief using a set of weighted samples.

These representations provide the basis for the localization algorithms discussed in the following sections.

=== EKF Localization

The *Extended Kalman Filter Localization* (EKF Localization) algorithm is a
special case of Markov Localization. Unlike the general Markov approach,
which can represent arbitrary probability distributions, EKF Localization
approximates the robot belief using a Gaussian distribution, described by
its first two moments:

$
"bel"(bold(x)_t) approx
N(bold(mu)_t, bold(Sigma)_t)
$

where $bold(mu)_t$ is the estimated robot pose and
$bold(Sigma)_t$ is its covariance matrix.

The algorithm assumes a *feature-based map*, represented by a collection
of point landmarks. At each time step, the robot observes nearby features
through measurements of their range and bearing:

$
bold(z)_t = {bold(z)_t^1, bold(z)_t^2, dots, bold(z)_t^n}
$

Each observation must be associated with the corresponding landmark in
the map. This association is represented by a *correspondence variable*
$c_t^i$, which identifies the landmark observed by the $i$-th measurement.

Initially, we assume that all correspondences are known. A more general
approach allows ambiguous associations and estimates the correspondence
using a maximum likelihood estimator, treating the resulting estimate as
if it were the true correspondence.

#example[
Consider again the one-dimensional corridor with three doors in figure @7.6.

To use an EKF in this environment, two assumptions are required:

- *Known correspondences:* each door has a unique identity, so the robot
  can determine which landmark it is observing.
- *Known initial pose:* the initial robot position is approximately
  known and can therefore be represented by a Gaussian distribution.

Initially, the belief is a Gaussian centered near Door 1. As the robot moves
along the corridor, motion uncertainty increases the variance of the
distribution, making the belief wider.

When the robot observes Door 2, the corresponding measurement provides
additional information about its position. The measurement update combines
this information with the predicted belief, producing a posterior with
smaller variance.

After further movement, uncertainty increases again because of motion
noise. This alternation between motion and measurement updates is the
fundamental mechanism of EKF Localization.

#figure(
  image("../images/5/7.6.png", width: 60%),
  caption: [EKF Localization in a one-dimensional corridor. The belief is
  represented by a unimodal Gaussian throughout the process.]
)<7.6>
]

The concrete EKF Localization algorithm uses:

- A feature-based map containing point landmarks.
- The *velocity motion model* to predict the robot's movement.
- A range-and-bearing measurement model to observe landmarks.

Its inputs are the previous pose estimate and covariance,
$(bold(mu)_(t-1), bold(Sigma)_(t-1))$, the control $bold(u)_t$,
the map $m$, the observations $bold(z)_t$, and their correspondences
$bold(c)_t$.

The algorithm performs two main steps.

*1. Motion update (prediction)*

The robot motion model predicts the new pose and propagates its uncertainty:

$
overline(bold(mu))_t= g(bold(mu)_(t-1), bold(u)_t)
$

$
overline(bold(Sigma))_t =
bold(G)_t bold(Sigma)_(t-1) bold(G)_t^T
+
bold(V)_t bold(M)_t bold(V)_t^T
$

Here, $bold(G)_t$ and $bold(V)_t$ are Jacobians of the motion model,
while $bold(M)_t$ represents the control noise covariance.

*2. Measurement update (correction)*

For each observed feature, the algorithm:

- Uses its correspondence variable to identify the associated landmark.
- Computes the predicted measurement $hat(bold(z))_t^i$.
- Computes the measurement Jacobian $bold(H)_t^i$.
- Calculates the innovation covariance and Kalman gain.
- Corrects the pose estimate and reduces its uncertainty.

The main equations are:

$
bold(S)_t^i =
overline(bold(Sigma))_t (bold(H)_t^i)^T + bold(Q)_t
$

$
bold(K)_t^i =
overline(bold(Sigma))_t (bold(H)_t^i)^T
(bold(S)_t^i)^(-1)
$

$
bold(mu)_t =
overline(bold(mu))_t +
bold(K)_t^i
(bold(z)_t^i - hat(bold(z))_t^i)
$

$
bold(Sigma)_t =
(bold(I) - bold(K)_t^i bold(H)_t^i)
overline(bold(Sigma))_t
$

The correction is repeated for every observed feature, updating the
estimate after each measurement.

#note[
The measurement residual involves the difference between two angles.
This difference must be normalized to the interval $(-pi, pi]$ to avoid
incorrect results caused by the angular periodicity.
]

The algorithm also computes the likelihood of the observations,
$p(bold(z)_t)$, which measures how well the observed features agree with
the predicted measurements.

#note[
The formulation shown here does not handle the special case of straight
motion, where the angular velocity is $omega_t = 0$. This case requires
a separate treatment of the motion equations.
]

=== Practical Considerations

EKF and MHT localization are widely used for position tracking. Their
implementations can be improved through several techniques that increase
computational efficiency and robustness.

==== Improving Data Association

- *Efficient search:* comparing every observation with every landmark in
  the map can be computationally expensive. Instead, simple spatial tests
  can eliminate implausible candidates, considerably reducing the number
  of comparisons.

- *Mutual exclusion principle:* different observed features should
  generally correspond to different landmarks. In other words, two
  distinct observations must not be assigned to the same landmark:

  $
  i != j => hat(c)_t^i != hat(c)_t^j
  $

  This constraint reduces the number of possible correspondence
  assignments. An implementation can first estimate correspondences
  independently and then resolve any violations.

- *Outlier rejection:* some observations may not correspond to any
  landmark in the map. These measurements are classified as outliers and
  must not contribute to the robot pose update.

==== Limitations of Gaussian Localization

EKF and UKF localization are mainly suitable for *position tracking*,
where uncertainty is relatively small. Their limitations arise from
representing the robot belief with a single Gaussian:

- A unimodal Gaussian cannot adequately represent multiple possible
  robot locations, as required by global localization.
- It cannot properly represent hard spatial constraints, such as the
  impossibility of the robot being inside a wall.
- Large uncertainty increases the probability of incorrect data
  associations. A single wrong correspondence can cause subsequent
  localization errors.
- Linearization is reliable only near the current estimate. Large
  orientation uncertainty can therefore cause the EKF and UKF to fail;
  as a rule of thumb, standard deviations above approximately
  $20 degree$ may already be problematic.

==== Advantages of MHT Localization

The *Multiple Hypothesis Tracking* (MHT) algorithm addresses several
of these limitations by maintaining multiple Gaussian hypotheses,
rather than a single Gaussian:

- It can handle global localization by maintaining multiple possible
  robot poses.
- It can address the kidnapped robot problem by introducing new
  hypotheses.
- Multiple Gaussians can approximate spatial constraints more effectively.
- It is more robust to incorrect correspondence assignments, provided
  the correct correspondence is represented among the hypotheses.

However, MHT has a higher computational cost and still suffers from
linearization errors when implemented with EKF updates. Alternatively,
each hypothesis can use a UKF.

==== Feature Selection and Negative Information

Feature selection involves balancing two competing objectives:

- A sufficiently large number of landmarks helps keep pose uncertainty
  small.
- Landmarks must be distinctive and reliably detected to avoid incorrect
  correspondences and spurious observations.

MHT is generally more tolerant of data association errors. Dense
landmark environments can also benefit EKF and UKF, provided that
mutual exclusion is enforced.

#definition[Negative Information][
*Negative information* is information obtained from the absence of an
expected observation. For example, failing to detect the Eiffel Tower
makes it less likely that the robot is located near it.
]

EKF and UKF localization generally ignore negative information because
the absence of a feature can produce non-Gaussian beliefs, which cannot
be represented adequately using only a mean and covariance. Standard
MHT also tends to ignore it, although the absence of an expected
landmark can be incorporated by reducing the weights of hypotheses
that predicted its observation.

#note[
Despite these limitations, Gaussian localization techniques can be
surprisingly robust. In practice, successful *data association* is
often more important than strictly satisfying the assumptions of the
linearized Gaussian models.
]

== Monte Carlo Localization in Mobile Robot Localization 

Monte Carlo Localization (MCL) is a probabilistic technique used in mobile robot localization. It represents the robot's belief about its position using a set of random samples, called particles. Each particle represents a possible robot pose.

This section introduces Monte Carlo localization algorithms capable of solving *global localization* problems, overcoming some limitations of Gaussian techniques such as EKF Localization.

The main characteristics are:

- *Raw sensor measurements:* they can directly process sensor readings,
  without requiring feature extraction. This also allows them to exploit
  negative information, such as the absence of an expected observation.
- *Non-parametric representations:* they are not restricted to a single
  Gaussian distribution and can represent multimodal beliefs.
- *Global localization:* they can estimate the robot pose even when its
  initial position is unknown. Some variants can also address the
  kidnapped robot problem.

The chapter presents two approaches:

*Monte Carlo Localization (MCL)* is a non-parametric approach and is arguably one of the most widely used localization algorithms.

It represents the robot belief through a set of weighted particles, each corresponding to a possible robot pose.

It therefore uses a *particle filter* to approximate the posterior distribution.

=== Monte Carlo Localization

*Monte Carlo Localization (MCL)* is a probabilistic localization algorithm
that represents the robot belief using a set of weighted particles.
Like Grid Localization, it can solve both position tracking and global
localization problems.

MCL is based on particle filters and is particularly popular because it
is relatively simple to implement and performs well across a broad range
of localization problems.

#example[Consider again the one-dimensional hallway with three doors.

During global localization, the initial particle set is generated by
sampling robot poses uniformly over the entire pose space. Each particle
represents a possible robot pose.

When the robot observes a door, the measurement model assigns an
*importance weight* to each particle according to how likely the
observation is at that pose. The measurement update changes only the
particle weights, not their positions.

During resampling, particles are selected with probability proportional
to their importance weights. Consequently, particles with higher weights
are more likely to be selected, while unlikely hypotheses tend to
disappear. The selected particles receive uniform weights.

The motion model is then applied to generate new particle positions.
Motion uncertainty spreads the particles around their previous poses.
]

#block(
fill: palettes.light.eg.transparentize(86%),
stroke: (left: 2.5pt + palettes.light.eg),
inset: 12pt,
)[
By repeatedly alternating measurement updates, resampling, and motion
updates, the particle distribution progressively concentrates around
the most likely robot pose.

#figure(
  image("../images/5/8.11.png"),
  caption: [Monte Carlo Localization in a one-dimensional hallway.
  Measurements assign importance weights, while resampling and motion
  generate new particle sets.]
)
]


MCL represents the belief at time $t$ through a set of $M$ particles:

$
X_t = {
  bold(x)_t^[1],
  bold(x)_t^[2],
  dots,
  bold(x)_t^[M]
}
$

Each particle represents a possible robot pose. The algorithm performs
three main operations:

1. *Prediction:* sample a new pose for each particle using the motion
   model.
2. *Weighting:* evaluate the likelihood of the sensor measurement at
   each predicted pose.
3. *Resampling:* generate a new particle set by selecting particles
   proportionally to their importance weights.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Monte Carlo Localization (MCL).],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *Algorithm* `MCL`: (Particle set $X_(t-1)$, control $bold(u)_t$, measurement $bold(z)_t$)
      + $quad$ Initialize the predicted set: $bar(X)_t = emptyset$
      + $quad$ *For each particle* $m = 1, dots, M$:
        
        $quad quad$Sample a new pose using the motion model:

      + $quad quad$   $bold(x)_t^[m] =
          "sample_motion_model"(
            bold(u)_t, bold(x)_(t-1)^[m]
          )$

         $quad quad$ Compute its importance weight:
      +  $quad quad$ $w_t^[m] =
          "measurement_model"(
            bold(z)_t, bold(x)_t^[m], m
          )$

       $quad quad$ Add the weighted particle to $bar(X)_t$:
          
      + $quad quad$ $bar(X)_t = bar(X)_t union {
            chevron.l bold(x)_t^[m], w_t^[m] chevron.r
          }
          $
      + $quad quad$ Resample $M$ particles from $bar(X)_t$ proportionally to their
        importance weights to obtain $X_t$.
      + $quad$ *Return:* particle set $X_t$.
    ]
  ]
]

The initial particle set is generated by sampling from the prior
distribution $p(bold(x)_0)$. Initially, all particles have the same
importance weight, equal to $1/M$.

The motion and measurement models can be implemented using different
probabilistic models, such as the velocity motion model and the
range-and-bearing measurement model.

=== Properties of MCL

MCL is *non-parametric*: unlike EKF Localization, it is not restricted
to a Gaussian distribution and can approximate complex, multimodal
beliefs.

The number of particles $M$ determines the quality of the approximation:

- Increasing $M$ generally improves accuracy but requires more
  computational resources.
- Decreasing $M$ reduces computational cost but increases the risk of
  losing important hypotheses.

A practical strategy is to use the available computation time to
generate as many particles as possible before the next sensor
measurement arrives. However, the number of particles must remain
sufficiently large to avoid filter divergence.

=== Recovery from Localization Failures

Standard MCL can solve global localization, but it cannot reliably
recover from the *kidnapped robot problem*.

During localization, resampling progressively removes particles
associated with unlikely poses. Once the belief has concentrated around
a single location, particles representing the correct pose may have
disappeared entirely. If the robot is subsequently moved, the filter
may be unable to recover because it no longer considers the new location.

This problem can also occur accidentally during resampling, especially
when the number of particles is small or the initial uncertainty is
large.

*Random particle injection* addresses this limitation by periodically
adding particles sampled from the pose space. These particles introduce
new localization hypotheses independently of the previous belief.

A more adaptive approach estimates the quality of localization by
monitoring the average measurement likelihood:

$
"w_avg" approx
p(bold(z)_t | bold(z)_(1:t-1),
  bold(u)_(1:t), m)
$

The algorithm maintains two exponentially smoothed estimates:

- $w_"slow"$: long-term average of the measurement likelihood.
- $w_"fast"$: short-term average of the measurement likelihood.

When the short-term likelihood decreases relative to the long-term
likelihood, the algorithm interprets this as a possible localization
failure and increases random particle injection.

The probability of generating a random particle is:

$
p_"random" =
max(0, 1 - w_"fast" / w_"slow")
$

Thus, when the current measurements become significantly less
consistent with the existing particle set, the probability of injecting
random particles increases.

#figure(
  image("../images/5/8.13.png", width: 80%),
  caption: [Augmented MCL with random particle injection. The algorithm
  first performs global localization and subsequently recovers after
  the robot is moved unexpectedly.]
)

=== Modifying the Proposal Distribution

In standard MCL, the *motion model* is used as the proposal distribution for generating new particles. However, the desired posterior depends on both the motion model and the measurement likelihood.

If the proposal distribution differs significantly from the target distribution, many particles may be required to obtain a good
approximation.

This can lead to a counterintuitive failure: even a highly accurate sensor can make standard MCL ineffective. 

A nearly noise-free measurement may constrain the valid poses to a very small region of the state space. Sampling exclusively from the motion model makes it unlikely that particles will fall inside this region:
- One possible solution is to artificially increase the assumed sensornoise. This makes the measurement likelihood less concentrated and increases the probability that sampled particles receive meaningful weights.
- A more principled solution is *Mixture MCL*, which combines two proposal mechanisms:

  - The standard motion-based proposal, which generates particles using
    the motion model and preserves information from previous states.
  - A measurement-based proposal, which generates particles directly
    from the current observation likelihood.

For particles generated using the measurement model, the importance
weight must account for the motion model and the previous belief:

$
w_t^"[m]" prop
integral
p(bold(x)_t^[m] | bold(u)_t, bold(x)_(t-1))
"bel"(bold(x)_(t-1))
d bold(x)_(t-1)
$

The two particle sets are then combined. In practice, only a small fraction of particles (for example, 5%) needs to be generated using the measurement-based proposal.


Mixture MCL can provide better localization performance than standard
MCL and can also recover from kidnapping, since new particles are
continuously generated according to the current sensor observations,
independently of the previous localization belief.

#note[
Mixture MCL is theoretically more robust, but it is more difficult
to implement. Sampling directly from the measurement model and
computing the corresponding importance weights may require additional
approximations.
]

  == Localization in Dynamic Environments

  Localization algorithms discussed so far generally rely on the *static world assumption*: the environment is assumed not to change over time. However, real environments often contain dynamic objects, such as people, whose positions and movements are not represented in the robot's state.

  Probabilistic localization can tolerate some unmodeled effects by accounting for sensor noise. However, this noise is generally assumed to be independent across time steps. Dynamic objects instead produce correlated effects: the same person may influence several consecutive sensor measurements.

  Consider a tour-guide robot navigating through a crowded museum. If people line up in front of the robot, their presence may produce range measurements resembling those generated by a wall. The localization algorithm may repeatedly interpret these measurements as evidence that the robot is near a wall. Since each measurement is treated as independent, the algorithm can progressively increase its belief in an incorrect pose.

  Two fundamental approaches can address this problem:

  - *State augmentation*: explicitly include dynamic objects in the state estimated by the filter.
  - *Outlier rejection*: identify and discard measurements that are likely to have been generated by unmodeled dynamic objects.

    #figure(
      image("../images/5/8.20.png"),
      caption: [Localization in a crowded environment. Dynamic objects can produce persistent sensor measurements that are inconsistent with the static map.]
    )

The figure illustrates how people can obstruct the robot's range finder. Since their presence is not represented in the map, the resulting measurements may be incorrectly interpreted as evidence of nearby static obstacles.
  === State Augmentation

  State augmentation extends the robot state to include additional variables describing the dynamic environment.

  Instead of estimating only the robot pose, the filter can also estimate variables such as:

  - People's positions.
  - People's velocities.
  - Other properties describing their movement.

  This is the more general mathematical approach because it explicitly models the hidden state responsible for the observed measurements.

  However, it introduces significant computational complexity. The filter must estimate a much larger number of variables, and this number can change over time as people enter or leave the environment.

  === Outlier Rejection

  Outlier rejection takes a different approach: rather than estimating dynamic objects, it identifies measurements that are likely to have been affected by them and removes those measurements before localization.

  This approach is particularly useful for range finders, where people can produce measurements shorter than the expected distances to mapped obstacles. A similar principle can also be applied to camera measurements.

  The central idea is to determine the probable cause of each measurement. If a measurement is likely to have been generated by an unexpected object, it is discarded instead of being incorporated into the localization update.

  === Identifying Measurements Caused by Unexpected Objects

  The beam-based range finder model represents each measurement as a mixture of four possible causes:

  - `hit`: the measurement corresponds to a mapped obstacle.
  - `short`: the measurement is shorter than expected, typically because of an unexpected obstacle such as a person.
  - `max`: the sensor returns its maximum range.
  - `rand`: the measurement is generated by random noise.

  To identify measurements caused by unexpected obstacles, a correspondence variable is introduced:

  $
  bar(c)_t^k in {
    "hit", "short", "max", "rand"
  }
  $

  It indicates which component of the sensor model generated the measurement. The objective is to estimate the probability that the observed measurement belongs to the `short` component, given the measurement itself and the available localization information.

  Using Bayes' rule, this posterior probability is:

  $
  p(bar(c)_t^k = "short" | z_t^k, z_(1:t-1), u_(1:t), m)
  =
  (
    p(z_t^k | bar(c)_t^k = "short", z_(1:t-1), u_(1:t), m)
    p(bar(c)_t^k = "short")
  )/(
    sum_c
    p(z_t^k | bar(c)_t^k = c, z_(1:t-1), u_(1:t), m)
    p(bar(c)_t^k = c)
  )
  $

  The numerator represents the likelihood of observing the measurement under the hypothesis that it was caused by an unexpected obstacle, weighted by the prior probability of that cause.

  The denominator considers all four possible causes and normalizes the result into a posterior probability. Their prior probabilities are given by the mixture coefficients:

  $
  p(bar(c)_t^k = c) = z_c
  $

  The resulting probability estimates how likely the measurement is to have been generated by an unexpected obstacle. It can then be compared against a threshold `chi` to decide whether the measurement should be rejected.

  === Range Measurement Rejection Algorithm

  In a particle filter, the integrals can be approximated by evaluating the measurement model at each particle.

  For a particle set $overline(X)_t$:

  - `p` accumulates the probability contribution of the `short` component.
  - `q` accumulates the total probability contribution of all four components.

  The ratio `p/q` therefore estimates the probability that the measurement was generated by an unexpected obstacle.

  #figure(
    kind: "algorithm",
    supplement: [Algorithm],
    caption: [Test range measurement for unexpected-obstacle detection.],
  )[
    #set text(font: "New Computer Modern", size: 9pt)
    #block(
      inset: 10pt,
      stroke: 0.5pt,
      radius: 3pt,
      breakable: true,
    )[
      #align(left)[
        + *Algorithm test_range_measurement*($z_t^k, bar(X)_t, m, chi$):
        + $quad$ Initialize $p = 0$ and $q = 0$
        + $quad$ *for each particle* $x_t^[i]$ *do*
        + $quad quad$ Accumulate the unexpected-obstacle contribution:
        + $quad quad quad$ $p = p + z_("short") p_("short")(z_t^k | x_t^[i], m)$
        + $quad quad$ Accumulate the total contribution:
        + $quad quad quad$ $q = q + \ z_("hit") p_("hit")(z_t^k | x_t^[i], m) + \ z_("short") p_("short")(z_t^k | x_t^[i], m) + \ z_("max") p_("max")(z_t^k | x_t^[i], m) + \ z_("rand") p_("rand")(z_t^k | x_t^[i], m)$
        + $quad$ *end for*
        + $quad$ Compute the probability estimate: $p_("unexpected") approx p/q$
        + $quad$ *if* $p/q > chi$ *then reject* the measurement; *otherwise accept* it.
        + $quad$ *return* the decision.
      ]
    ]
  ]

  This test is performed before the measurement integration step in MCL. Measurements classified as outliers are excluded from the localization update.

  An important property of this method is that it preferentially rejects measurements that are *shorter than expected*, while retaining measurements that are unexpectedly long.

  This asymmetry reflects the physical characteristics of the problem: people can obstruct a range sensor and produce shorter-than-expected measurements, but they generally cannot produce measurements longer than the actual distance to a mapped obstacle.

  Retaining unexpectedly long measurements is particularly important because they can provide useful information when the robot has lost its localization.

  The method therefore removes many measurements caused by people without preventing the robot from recovering from global localization failures.
  #figure(
  image("../images/5/8.22.png"),
  caption: [Range measurements before and after outlier rejection.]
)

The rejected measurements are shown with lighter shading. The filter preferentially removes measurements that are unexpectedly short, while retaining unexpectedly long ones. This preserves useful information for localization recovery.

#figure(
  image("../images/5/8.23.png"),
  caption: [Comparison between standard MCL and MCL with outlier rejection.]
)

The comparison shows the effect of removing measurements likely caused by unexpected obstacles. Standard MCL incorporates misleading measurements and produces an inaccurate final pose, whereas outlier rejection allows the robot to obtain a much more accurate localization estimate.

=== Practical Considerations

@table-localization-comparison summarizes the main localization techniques discussed in this and the previous chapter. Choosing an appropriate technique requires balancing several requirements.

#figure(
  {
    table(
    columns: (auto, auto, auto, auto),
    align: center,
    inset: 5pt,
    stroke: none,
    table.hline(stroke: 0.5pt + palettes.light.def),
    table.header(
      [*Property*],
      [*EKF*],
      [*MHT*],
      [*MCL*],
    ),
    table.hline(stroke: 0.5pt + palettes.light.def),
    [Measurements],
    [Landmarks],
    [Landmarks],
    [Measurement noise],
    [Gaussian],
    [Gaussian],
    [Gaussian],
    [Any],
    [Posterior],
    [Gaussian],
    [Gaussian mixture],
    [Particles],
    [Memory efficiency],
    [High],
    [Low],
    [High],
    [Time efficiency],
    [High],
    [Low],
    [High],
    [Resolution],
    [High],
    [High],
    [Variable],
    [Robustness],
    [Low],
    [High],
    [High],
    [Global localization],
    [No],
    [Yes],
    [Yes],
    table.hline(stroke: 0.5pt + palettes.light.def),
    )
  },
  caption: [Comparison of the main implementations of Markov localization.],
) <table-localization-comparison>

A first consideration is whether to extract features from sensor measurements or use raw measurements directly. Feature extraction can reduce computational costs, but it may also reduce accuracy and robustness.

The main characteristics of the different approaches can be summarized as follows:

- *EKF*: represents the posterior as a single Gaussian and relies on landmark measurements. It is computationally efficient but cannot represent multimodal beliefs or perform global localization.
- *MHT*: represents the posterior as a mixture of Gaussians, allowing multiple localization hypotheses and global localization, at the cost of greater computational complexity.
- *Grid localization*: represents the posterior using a histogram. It supports global localization and arbitrary distributions, but its efficiency depends strongly on grid resolution.
- *Monte Carlo Localization (MCL)*: represents the posterior using particles. It supports arbitrary distributions and global localization, while allowing computational costs to be controlled through the number of particles.


When selecting a localization technique, several trade-offs must be considered:

- *Feature extraction*: extracting features can improve computational efficiency, but may reduce the accuracy and robustness of the measurements.
- *Representation*: Gaussian distributions are efficient but restrictive, whereas histograms and particles can represent more general distributions.
- *Resolution*: grid-based approaches trade accuracy for computational efficiency through grid coarseness.
- *Computational resources*: grid resolution and particle-set size determine much of the computational cost.

The techniques introduced for handling dynamic environments in MCL can also be applied to other localization algorithms. More generally, the approaches discussed throughout these chapters are representative of a broader range of possible techniques.

Regardless of the chosen algorithm, parameter tuning is essential. 
#example[Conditional probabilities are often inflated when integrating nearby measurements to account for unmodeled dependencies between observations.
]

A useful strategy is to collect reference datasets and adjust the algorithm's parameters until its overall performance is satisfactory. Even sophisticated probabilistic models cannot capture every dependency or source of systematic noise present in real robotic environments.

The main probabilistic localization approaches discussed can be summarized as follows:
- *Monte Carlo Localization (MCL)* represents the posterior using particles. Its accuracy-computational cost trade-off is controlled by the number of particles. Supports global localization, unlike unimodal Gaussian approaches such as the EKF.

- *Random particle injection* extends MCL to address the kidnapped robot problem by introducing particles that can represent poses far from the current estimate.

- *Mixture MCL* generates a fraction of particles using the measurement model rather than the motion model. This improves performance particularly when sensors have low measurement noise, although it makes the implementation more complex.

- *Outlier rejection* handles unmodeled environmental dynamics by filtering measurements that are likely to have been generated by unexpected objects. With range sensors, this typically means rejecting measurements that are unexpectedly short.

Overall, MCL is particularly popular because it combines a relatively simple implementation with considerable representational flexibility: it can approximate almost any probability distribution through a sufficiently large set of particles.

== Introduction to SLAM 

SLAM stands for *Simultaneous Localization and Mapping*, it creates a map of an unknown environment while simultaneously tracking the camera's position within that map. 

It is a real-time, online process that incrementally builds the 3D scene and estimates camera poses as new images are captured.

#note[From a mathematical point of view, SLAM is an inverse problem: given a collection of measurment, the goal is to determine a model of the world(the map) and a set of robot pose(trajectory) that could habe produce those measurements.]

#let draw-robot(pos, s: 1.0, body-fill: black, detail-fill: white) = {
  import cetz.draw: *
  group({
    translate(pos)
    scale(s)

    // Antenna
    line((0, 0.42), (0, 0.56), stroke: 1.6pt + body-fill)
    circle((0, 0.60), radius: 0.055, fill: body-fill, stroke: none)

    // Head
    rect((-0.24, 0.14), (0.24, 0.42), radius: 0.06, fill: body-fill, stroke: none)
    // Eyes
    circle((-0.10, 0.28), radius: 0.045, fill: detail-fill, stroke: none)
    circle(( 0.10, 0.28), radius: 0.045, fill: detail-fill, stroke: none)

    // Torso
    rect((-0.28, -0.32), (0.28, 0.08), radius: 0.05, fill: body-fill, stroke: none)
    // Pulse line inside torso
    line(
      (-0.18, -0.12), (-0.09, -0.12), (-0.04, -0.02),
      (0.03, -0.22), (0.09, -0.07), (0.14, -0.12), (0.19, -0.12),
      stroke: 1.1pt + detail-fill
    )

    // Left arm (raised)
    line((-0.28, -0.05), (-0.48, -0.05), (-0.48, 0.14), stroke: 2.0pt + body-fill)
    arc((-0.56, 0.22), start: 180deg, delta: 180deg, radius: 0.08, stroke: 1.6pt + body-fill)

    // Right arm (lowered)
    line((0.28, -0.05), (0.48, -0.05), (0.48, -0.22), stroke: 2.0pt + body-fill)
    arc((0.56, -0.30), start: 0deg, delta: 180deg, radius: 0.08, stroke: 1.6pt + body-fill)

    // Tracked base / wheels
    rect((-0.42, -0.56), (0.42, -0.36), radius: 0.10, fill: body-fill, stroke: none)
    circle((-0.22, -0.46), radius: 0.045, fill: detail-fill, stroke: none)
    circle(( 0.00, -0.46), radius: 0.045, fill: detail-fill, stroke: none)
    circle(( 0.22, -0.46), radius: 0.045, fill: detail-fill, stroke: none)
  })
}

In an unknown environment without external positioning systems, a mobile robot must simultaneously build a map of its surroundings and estimate its own trajectory within that map. Because both odometry and sensor measurements are noisy, uncertainty grows over time and must be jointly minimized across robot poses and observed landmarks.

#figure(
  cetz.canvas({
    import cetz.draw: *

    let wall-stroke = 2.5pt + black

    // Left stepped wall
    line((-3.2, 1.3), (-3.2, 0.0), (-2.3, 0.0), (-2.3, -1.6), stroke: wall-stroke)

    // Top-right stepped wall + circular landmark
    line((1.1, 1.85), (3.9, 1.85), (3.9, 1.15), (4.7, 1.15), stroke: wall-stroke)
    circle((3.1, 1.45), radius: (0.58, 0.34), stroke: 1.8pt + black)

    // Bottom-right stepped wall + circular landmark
    line((1.0, -1.75), (1.75, -1.75), (1.75, -1.05), (4.5, -1.05), stroke: wall-stroke)
    circle((1.05, -1.25), radius: (0.48, 0.34), stroke: 1.8pt + black)

    // Robot
    draw-robot((-0.7, 0.65), s: 0.95)
  }),
  caption: [Mobile robot navigating an unknown environment containing walls and landmarks.]
)

From an high level perspective, SLAM can be seen as a combination of two subproblems:
- *Localization*: given a map of the environment, given sensor measurment estimate the robot position(trajectory) within that mapù

#figure(
  cetz.canvas({
    import cetz.draw: *

    content((0.0, 2.85), text(size: 13pt)[Localization])

    let wall-stroke = 2.4pt + black
    let c-ell = luma(165)
    let c-rob = luma(95)

    // Stepped walls (environment features)
    line((-3.9, 1.7), (-3.9, 1.1), (-3.3, 1.1), (-3.3, 0.4), stroke: wall-stroke)
    line((1.2, 1.85), (2.5, 1.85), (2.5, 1.65), (4.0, 1.65), stroke: wall-stroke)
    line((2.5, -1.25), (3.6, -1.25), (3.6, -0.65), (4.7, -0.65), stroke: wall-stroke)

    // Pose 1 (left, tilted uncertainty ellipse)
    group({
      translate((-1.5, 0.15))
      rotate(24deg)
      circle((0, 0), radius: (0.68, 1.05), fill: c-ell, stroke: none)
    })
    draw-robot((-1.5, 0.15), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Pose 2 (center, vertical uncertainty ellipse)
    circle((0.35, 0.65), radius: (0.68, 1.05), fill: c-ell, stroke: none)
    draw-robot((0.35, 0.65), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Pose 3 (right, slightly tilted uncertainty ellipse)
    group({
      translate((2.35, 0.0))
      rotate(12deg)
      circle((0, 0), radius: (0.72, 1.08), fill: c-ell, stroke: none)
    })
    draw-robot((2.35, 0.0), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Odometry links between consecutive poses
    line((-1.25, 0.25), (0.15, 0.70), stroke: 1.8pt + c-rob)
    line((0.65, 0.60), (2.15, -0.05), stroke: 1.8pt + c-rob)

    // Dashed observation rays to wall corners
    line((-1.5, 0.65), (-3.85, 1.45), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((0.45, 0.85), (2.45, 1.80), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((2.55, 0.35), (3.55, -1.20), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))

    // Uncertainty question marks
    content((-1.5, 1.65), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((0.40, -0.95), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((3.45, 0.75), text(fill: luma(145), weight: "bold", size: 28pt)[?])
  })
)
- *Mapping*: given a set of sensor measurment and the robot position(trajectory), build a map of the environment (landmarks, walls, etc.) that is consistent with those measurments.
#figure(
  cetz.canvas({
    import cetz.draw: *

    content((0.0, 2.85), text(size: 13pt)[Mapping])

    let c-ell  = luma(168)
    let c-wall = luma(105)

    // 1. Uncertainty ellipses around the landmarks / map features
    // Left landmark ellipse
    group({
      translate((-3.6, 0.85))
      rotate(22deg)
      circle((0, 0), radius: (0.58, 1.15), fill: c-ell, stroke: none)
    })

    // Top-right landmark ellipse
    group({
      translate((2.5, 1.75))
      rotate(-8deg)
      circle((0, 0), radius: (1.75, 0.65), fill: c-ell, stroke: none)
    })

    // Bottom-right landmark ellipse
    group({
      translate((3.55, -0.95))
      rotate(6deg)
      circle((0, 0), radius: (1.45, 0.65), fill: c-ell, stroke: none)
    })

    // 2. Stepped walls (uncertain landmarks inside the ellipses)
    let wall-stroke = 2.4pt + c-wall
    line((-3.9, 1.65), (-3.9, 1.00), (-3.35, 1.00), (-3.35, 0.25), stroke: wall-stroke)
    line((1.2, 1.85), (2.5, 1.85), (2.5, 1.68), (3.85, 1.68), stroke: wall-stroke)
    line((2.5, -1.22), (3.6, -1.22), (3.6, -0.68), (4.65, -0.68), stroke: wall-stroke)

    // 3. Known robot poses along the trajectory (solid black)
    draw-robot((-1.5, 0.15), s: 0.85, body-fill: black, detail-fill: white)
    draw-robot((0.35, 0.65), s: 0.85, body-fill: black, detail-fill: white)
    draw-robot((2.35, 0.0),  s: 0.85, body-fill: black, detail-fill: white)

    // Odometry links between consecutive poses
    line((-1.25, 0.25), (0.15, 0.70), stroke: 1.8pt + black)
    line((0.65, 0.60), (2.15, -0.05), stroke: 1.8pt + black)

    // 4. Dashed observation rays to uncertain landmarks
    line((-1.5, 0.65), (-3.85, 1.38), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((0.45, 0.85), (2.45, 1.80), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((2.55, 0.35), (3.55, -1.18), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))

    // 5. Question marks next to the uncertain map features
    content((-3.9, 2.55), text(fill: luma(145), weight: "bold", size: 30pt)[?])
    content((4.55, 1.85), text(fill: luma(145), weight: "bold", size: 30pt)[?])
    content((4.75, -1.75), text(fill: luma(145), weight: "bold", size: 30pt)[?])
  })
)

We can discribe SLAM using one single image that has both the robot path and map unknown, and the robot must estimate both simultaneously, robot path erros correlates errors in the map, and vice versa.

#figure(
  cetz.canvas({
    import cetz.draw: *

    let c-ell  = luma(168)
    let c-wall = luma(105)
    let c-rob  = luma(95)

    // Title
    content((0.0, 2.85), text(size: 13pt)[Robot path and map are both unknown])

    // 1. Uncertainty ellipses around the landmarks / map features
    // Left landmark ellipse
    group({
      translate((-3.6, 0.85))
      rotate(22deg)
      circle((0, 0), radius: (0.58, 1.15), fill: c-ell, stroke: none)
    })

    // Top-right landmark ellipse
    group({
      translate((2.5, 1.75))
      rotate(-8deg)
      circle((0, 0), radius: (1.75, 0.65), fill: c-ell, stroke: none)
    })

    // Bottom-right landmark ellipse
    group({
      translate((3.55, -0.95))
      rotate(6deg)
      circle((0, 0), radius: (1.45, 0.65), fill: c-ell, stroke: none)
    })

    // 2. Stepped walls (uncertain landmarks inside the ellipses)
    let wall-stroke = 2.4pt + c-wall
    line((-3.9, 1.65), (-3.9, 1.00), (-3.35, 1.00), (-3.35, 0.25), stroke: wall-stroke)
    line((1.2, 1.85), (2.5, 1.85), (2.5, 1.68), (3.85, 1.68), stroke: wall-stroke)
    line((2.5, -1.22), (3.6, -1.22), (3.6, -0.68), (4.65, -0.68), stroke: wall-stroke)

    // 3. Uncertain robot poses along the trajectory (gray covariance ellipses + gray robots)
    // Pose 1 (left)
    group({
      translate((-1.5, 0.15))
      rotate(24deg)
      circle((0, 0), radius: (0.68, 1.05), fill: c-ell, stroke: none)
    })
    draw-robot((-1.5, 0.15), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Pose 2 (center)
    circle((0.35, 0.65), radius: (0.68, 1.05), fill: c-ell, stroke: none)
    draw-robot((0.35, 0.65), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Pose 3 (right)
    group({
      translate((2.35, 0.0))
      rotate(12deg)
      circle((0, 0), radius: (0.72, 1.08), fill: c-ell, stroke: none)
    })
    draw-robot((2.35, 0.0), s: 0.85, body-fill: c-rob, detail-fill: c-ell)

    // Odometry links between consecutive poses
    line((-1.25, 0.25), (0.15, 0.70), stroke: 1.8pt + c-rob)
    line((0.65, 0.60), (2.15, -0.05), stroke: 1.8pt + c-rob)

    // 4. Dashed observation rays to uncertain landmarks
    line((-1.5, 0.65), (-3.85, 1.38), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((0.45, 0.85), (2.45, 1.80), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))
    line((2.55, 0.35), (3.55, -1.18), stroke: (paint: black, thickness: 1.1pt, dash: "dashed"))

    // 5. Question marks next to both uncertain map features and uncertain robot poses
    content((-3.9, 2.45), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((-1.5, 1.65), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((0.40, -0.95), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((3.45, 0.75), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((4.55, 1.85), text(fill: luma(145), weight: "bold", size: 28pt)[?])
    content((5.15, -1.15), text(fill: luma(145), weight: "bold", size: 28pt)[?])
  })
)

 #note[
  - We have a *chicken-and-egg problem*: the robot needs a map to localize itself, but it also needs to know its own position to build a map.
  
  - In order to have accurately localize, we need good maps, but to have good maps, we ned to acurately localize
  ]

  === Localization problem
  The *task* is to estimate a robot's pose within a known reference frame.

  #figure(
  cetz.canvas({
    import cetz.draw: *

    let c-axis = palettes.light.def.transparentize(60%)
    let c-dash = palettes.light.def.transparentize(30%)
    let c-navy = palettes.light.def
    let c-fill = palettes.light.def.transparentize(90%)
    // Coordinate Axes (X and Y)
    line((-0.3, 0), (3.4, 0), stroke: 1.2pt + c-axis, mark: (end: ">", fill: c-axis, scale: 0.65))
    line((0, -0.3), (0, 3.0), stroke: 1.2pt + c-axis, mark: (end: ">", fill: c-axis, scale: 0.65))

    content((3.15, -0.35), text(size: 11pt)[X])
    content((-0.35, 2.75), text(size: 11pt)[Y])

    // Dashed curved trajectory
    let pose = (2.5, 2.15)
    bezier(
      (0.3, 0.45), (2.38, 2.02),
      (0.95, 1.55), (1.75, 0.95),
      stroke: (paint: c-dash, thickness: 1.4pt, dash: "dashed"),
      mark: (end: ">", fill: c-dash, scale: 0.65)
    )

    // Robot pose circle (x, y)
    circle(pose, radius: 0.14, fill: c-fill, stroke: 1.4pt + c-navy)

    // Heading arrow (theta)
    line(
      pose, (3.25, 2.6),
      stroke: 1.4pt + c-navy,
      mark: (end: ">", fill: c-navy, scale: 0.65)
    )

    // Pose label (x, y, theta)
    content((2.45, 2.72), text(size: 11pt)[$(x, y, theta)$])
  })
  )

  #note[
    - Which is a fundamental preequisite for many robotics applications, including autonomous navigation, path planning, and obstacle avoidance:
  
    - Requires continously tracking a state vector over discrete time steps.
  ]
=== Mapping with Known Poses

The objective of robotic mapping is to infer the spatial structure of the surrounding environment from noisy sensor observations.

Assuming the robot's trajectory $x_(1:t)$ is known at every time step, the mapping problem reduces to estimating the posterior probability distribution over the map $m$ given all past poses and sensor measurements $z_(1:t)$:
  $ p(m | x_(1:t), z_(1:t)) $

Key challenges in robotic mapping include:
  - *Sensor noise:* Measurements are inherently uncertain and corrupted by noise.
  - *High dimensionality:* Environments contain a vast number of spatial variables or grid cells to estimate.
  - *Data association:* Determining whether a newly observed feature corresponds to a previously mapped landmark or a brand-new one.

We can identify two main approaches to represent the environment:
#grid(
  columns: 2,
  gutter: 1em,
  [- *Feature based method:* it uses spars 2D/3D landmarks to represent the environment, which is more memory efficient than dense grid maps.],
  [#figure(image("../images/5/26.png", width: 80%))],
  [- *Grid-based method:* it discretizes the environment into a grid of cells, each representing occupancy probability, which is more suitable for complex environments with irregular structures.],
  [#figure(image("../images/5/27.png", width: 80%))],
)

=== SLAM solutions
  #note[SLAM doesn't refer to a singular techinque or method, but a family of them]

  There exist many different SLAM algorithms, each with its own strengths and weaknesses. Some of the most popular approaches include:
  - *Extended Kalman Filter (EKF) SLAM:* A probabilistic approach that linearizes the nonlinear motion and observation models around the current estimate, maintaining a Gaussian belief over the robot's pose and map.
  - *Particle Filter (PF) SLAM:* A non-parametric approach that represents the belief distribution using a set of weighted particles, allowing for multi-modal distributions and better handling of non-linearities.
  - *FastSLAM:* A hybrid approach that combines particle filters for robot pose estimation with Kalman filters for landmark estimation, improving computational efficiency.
  - *Graph-Based SLAM:* A global optimization approach that formulates the SLAM problem as a factor graph, where nodes represent robot poses and landmarks, and edges represent constraints from odometry and observations. The entire graph is optimized to find the most likely configuration of poses and landmarks.

  === SLAM Taxonomy

SLAM algorithms can be classified along four independent design dimensions:

#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  // 1. Temporal Axis
  block(
    width: 100%,
    fill: rgb("#f3f5f7"),
    stroke: 0.8pt + luma(140),
    inset: 12pt,
  )[
    *1. Temporal Axis*
    #v(0.4em)
    #align(center)[
      Online SLAM \
      *vs.* \
      Full (Offline) SLAM
    ]
  ],
  // 2. Mathematical Engine
  block(
    width: 100%,
    fill: rgb("#dfeed8"),
    stroke: 0.8pt + luma(140),
    inset: 12pt,
  )[
    *2. Mathematical Engine*
    #v(0.4em)
    #align(center)[
      Recursive filters (EKF, PF) \
      *vs.* \
      Graph optimization
    ]
  ],
  // 3. Map Representation
  block(
    width: 100%,
    fill: rgb("#f6ba9e"),
    stroke: 0.8pt + luma(140),
    inset: 12pt,
  )[
    *3. Map Representation*
    #v(0.4em)
    #align(center)[
      Sparse landmarks \
      *vs.* \
      Occupancy grid
    ]
  ],
  // 4. Sensor Modality
  block(
    width: 100%,
    fill: rgb("#fdf1cb"),
    stroke: 0.8pt + luma(140),
    inset: 12pt,
  )[
    *4. Sensor Modality*
    #v(0.4em)
    #align(center)[
      Visual SLAM (Cameras) \
      *vs.* \
      Non-Visual (LiDAR, RGB-D, ...)
    ]
  ],
)

- *Temporal Axis:*
  - *Online SLAM:* Estimates only the current robot pose $x_t$ and the map $m$ incrementally via the posterior $p(x_t, m | z_(1:t), u_(1:t))$. 
  
    It marginalizes out past poses $x_(1:t-1)$ step-by-step and performs local incremental updates upon loop closure using the latest observations and controls ($z_t, u_t$).
  - *Full (Offline) SLAM:* Estimates the entire trajectory $x_(1:t)$ and the map $m$ simultaneously via the full posterior $p(x_(1:t), m | z_(1:t), u_(1:t))$. It keeps all historical poses explicit, allowing loop closures to retroactively relax and correct the entire past path.
- *Mathematical Engine:* *Recursive filters* (such as Extended Kalman Filters or Particle Filters) marginalize out past poses step-by-step, while *Graph optimization* formulates SLAM as a sparse nonlinear least-squares problem over a pose-landmark graph.
- *Map Representation:* *Sparse landmarks* model the environment as a discrete set of salient geometric features, whereas *Occupancy grids* discretize space into regular cells storing obstacle probabilities.
- *Sensor Modality:* *Visual SLAM* relies primarily on cameras (monocular, stereo), while *Non-Visual SLAM* uses active depth or range sensors such as LiDAR, RGB-D cameras, or sonar.

#text(size: 0.8em)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    inset: 8pt,
    align: left + horizon,
    stroke: none,
    fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { white },
    table.hline(stroke: 1pt + palettes.light.def),
    [*Paradigm*], [*Horizon*], [*Engine*], [*Map*], [*Sensors(typical)*],
    table.hline(stroke: 1pt+ palettes.light.def),
    [*EKF-SLAM*],     [Online],        [Gaussian Filter],     [Landmarks],        [LiDAR / Visual],
    [*FastSLAM*],     [Online / Full], [RBPF + EKF],          [Landmarks],        [LiDAR / Visual],
    [*Grid SLAM*],    [Online / Full], [RBPF + Scan Match],   [Occupancy Grid],   [LiDAR],
    [*Graph SLAM*],   [Full],          [Graph Optimization],  [Grid / Landmarks], [Visual / LiDAR],
    table.hline(stroke: 1pt+ palettes.light.def)
  )
]
=== Probabilistic Formulation of SLAM

Rather than computing a single deterministic guess, modern SLAM formulates localization and mapping strictly as a joint posterior probability distribution over both the robot's path and the surrounding environment. Specifically, the goal is to estimate the true trajectory $x_(1:t)$ alongside the map $m$ by conditioning on the entire history of noisy sensor observations $z_(1:t)$ and control inputs $u_(1:t)$, expressed as $p(x_(1:t), m | z_(1:t), u_(1:t))$. 

By operating directly on probability distributions, this framework explicitly models and propagates the inherent uncertainty arising from both imperfect robot actuation and noisy sensor measurements.

#figure(
  cetz.canvas({
    import cetz.draw: *

    let r = 0.42
    let dx = 1.65
    let dy = 1.35
    let c-obs = luma(215)
    let st = 1.1pt + black

    // Control inputs u (top row, unshaded)
    for (i, lbl) in ($u_(t-1)$, $u_t$, $u_(t+1)$).enumerate() {
      let x = (i - 1) * dx
      circle((x, dy), radius: r, fill: white, stroke: st, name: "u" + str(i))
      content((x, dy), lbl)
    }

    // Robot poses x (middle row, unshaded)
    for (i, lbl) in ($x_(t-1)$, $x_t$, $x_(t+1)$).enumerate() {
      let x = (i - 1) * dx
      circle((x, 0), radius: r, fill: white, stroke: st, name: "x" + str(i))
      content((x, 0), lbl)
    }

    // Sensor observations z (bottom row, shaded gray)
    for (i, lbl) in ($z_(t-1)$, $z_t$, $z_(t+1)$).enumerate() {
      let x = (i - 1) * dx
      circle((x, -dy), radius: r, fill: c-obs, stroke: st, name: "z" + str(i))
      content((x, -dy), lbl)
    }

    // Map node m (bottom center, unshaded)
    circle((0, -2 * dy), radius: r, fill: white, stroke: st, name: "m")
    content((0, -2 * dy), $m$)

    // Arrows: u -> x, x -> z, m -> z
    for i in range(3) {
      line("u" + str(i), "x" + str(i), stroke: st, mark: (end: ">", fill: black, scale: 0.55))
      line("x" + str(i), "z" + str(i), stroke: st, mark: (end: ">", fill: black, scale: 0.55))
      line("m", "z" + str(i), stroke: st, mark: (end: ">", fill: black, scale: 0.55))
    }

    // Horizontal motion model arrows: x_{t-1} -> x_t -> x_{t+1}
    line("x0", "x1", stroke: st, mark: (end: ">", fill: black, scale: 0.55))
    line("x1", "x2", stroke: st, mark: (end: ">", fill: black, scale: 0.55))
  }),
  caption: [Dynamic Bayesian Network (DBN) representation of the SLAM problem, illustrating the conditional dependencies between control inputs ($u$), hidden robot poses ($x$), observed sensor measurements ($z$, shaded), and the static map ($m$).]
)

=== Filter-based SLAM

Traditionally, online SLAM is solved using recursive Bayesian filters—most notably the *Extended Kalman Filter (EKF)*. 

In EKF-SLAM, the current robot pose and the entire set of map landmarks are stacked together and modeled jointly as a single, high-dimensional Gaussian random variable (characterized by a mean vector $mu_t$ and a full covariance matrix $Sigma_t$).

Estimation proceeds recursively in a two-step cycle:

#figure(
  cetz.canvas({
    import cetz.draw: *

    let box-stroke = 1.2pt + palettes.light.def
    let arrow-color =  palettes.light.def

    // Left box: Prediction Step
    rect(
      (-5, -1), (-0.7, 0.75),
      stroke: box-stroke,
      fill: white,
      name: "pred"
    )
    content("pred", align(center)[
      *Prediction Step* \
      (using motion models \
      Odometry - IMU)
    ])

    // Right box: Correction Step
    rect(
      (0.8, -1), (5.5, 0.75),
      stroke: box-stroke,
      fill: white,
      name: "corr"
    )
    content("corr", align(center)[
      *Correction Step* \
      (using observation models \
      Cameras - LiDAR)
    ])

    // Top curved arrow: Prediction -> Correction
    bezier(
      (-2.65, 0.90), (2.65, 0.90),
      (-1.2, 1.95), (1.2, 1.95),
      stroke: 2.2pt + arrow-color,
      mark: (end: ">", fill: arrow-color, scale: 0.75)
    )

    // Bottom curved arrow: Correction -> Prediction
    bezier(
      (2.65, -1.15), (-2.65, -1.15),
      (1.2, -1.95), (-1.2, -1.95),
      stroke: 2.2pt + arrow-color,
      mark: (end: ">", fill: arrow-color, scale: 0.75)
    )

    // Time step label on bottom arrow
    content((0, -2.1), text(size: 11pt)[$t -> t + 1$])
  }),
  caption: [Recursive Prediction–Correction loop in EKF-SLAM.]
)

- *Prediction Step:* Propagates the robot's pose and increases uncertainty using kinematic motion models driven by proprioceptive sensors (such as wheel odometry or an IMU).
- *Correction Step:* Updates both the robot pose and landmark estimates while shrinking covariance using exteroceptive sensor observations (such as cameras or LiDAR) via linearized measurement models.

=== Introduction to Graph SLAM

Unlike recursive Bayesian filters that marginalize out past states step-by-step, *Graph SLAM* formulates localization and mapping entirely as a global nonlinear optimization problem. It models the robot's complete trajectory history alongside observed environment landmarks as a single unified spatial graph, effectively overcoming the cubic spatial scaling and irreversible linearization errors inherent to filter-based methods.

#figure(
  cetz.canvas({
    import cetz.draw: *

    let r = 0.34
    let node-stroke = 1.6pt + black
    let edge-stroke = 1.6pt + black

    let nodes = (
      (-3.2,  0.15),
      (-1.6, -0.25),
      ( 0.0, -0.15),
      ( 1.6,  0.30),
      ( 3.2,  0.10),
    )

    for (i, pos) in nodes.enumerate() {
      circle(pos, radius: r, fill: white, stroke: node-stroke, name: "n" + str(i))
    }

    for i in range(nodes.len() - 1) {
      line("n" + str(i), "n" + str(i + 1), stroke: edge-stroke)
    }
  }),
  caption: [Pose-graph representation in Graph SLAM, where nodes encode historical robot poses (or landmarks) and edges represent spatial constraints derived from odometry and sensor observations.]
)

- *Global Optimization:* Instead of updating a single current state estimate recursively, Graph SLAM constructs a sparse nonlinear least-squares objective over all historical variables and solves for the globally consistent maximum-likelihood configuration.
- *Unified Spatial Graph:* Robot poses $x_(1:t)$ and map features $m$ are explicitly retained as nodes in a factor/pose graph, while relative motion measurements and sensor observations form edges (spatial constraints) connecting them.
- *Overcoming Filter Limitations:* By exploiting the natural sparsity of the resulting information matrix and allowing repeated re-linearization around updated state estimates, Graph SLAM avoids both the $O(N^2)$ covariance-update bottleneck of EKF-SLAM and the accumulation of permanent linearization errors.

=== Grid-Based SLAM

Grid based slam is a method that represents the environment as a discrete grid of cells, each storing the probability of occupancy. This approach is particularly useful for mapping complex environments with irregular structures, as it does not rely on explicit feature extraction or landmark detection.

#grid(
  columns: (1.2fr, 1fr),
  gutter: 15pt,
  align: horizon,
  [ + *Dense Volumetric Representation* \
      Replaces discrete landmark points with a continuous spatial lattice of fixed-resolution grid cells.
    + *Probabilistic Occupancy* \
      Each individual cell $m_i$ stores a binary random variable representing the statistical probability $p(m_i | x_(1:t), z_(1:t))$ of that region being occupied by an obstacle or free space.
    + *Sensor & Environment Suitability* \
      Eliminates the need for explicit feature extraction, making it ideal for unstructured environments and naturally compatible with dense range-finding sensors such as LiDAR.
  ],
  figure(image("../images/5/28.png", width: 100%))
)

=== Visual SLAM (vSLAM)

*Visual SLAM* uses cameras as the primary exteroceptive sensor to simultaneously estimate camera motion and reconstruct the 3D scene. Because cameras are lightweight, inexpensive, and capture rich appearance information, visual approaches are widely adopted across robotics and augmented reality.

- *Optical Sensors:* Relies on monocular, stereo, RGB-D, or Visual-Inertial (VI-SLAM) camera setups.
- *Semantic Richness:* Rich texture and visual appearance enable reliable place recognition and loop closure detection.
- *Core Challenges:* Suffers from monocular scale ambiguity, poor illumination, and featureless or textureless surfaces.

#note[
  Depending on how image information is processed, vSLAM splits into two main paradigms:
  - *Feature-Based Methods:* Extract and track sparse salient keypoints across frames, estimating poses and 3D structure by minimizing *keypoint reprojection error* (e.g., *ORB-SLAM*).
  - *Direct (Dense) Methods:* Operate directly on raw pixel intensities without feature extraction, optimizing geometry and motion by minimizing *photometric error* across image gradients (e.g., *LSD-SLAM*).
]

=== Non-Visual SLAM (LiDAR, RGB-D, Radar, Sonar)

*Non-Visual SLAM* relies on active range-finding and depth sensors—such as LiDAR, RGB-D cameras, Radar, and Sonar—to directly perceive 3D environmental geometry. By emitting signals rather than depending on ambient light and visual texture, these approaches overcome several fundamental limitations of passive cameras, though they introduce distinct hardware and geometric trade-offs.

#note[
  Active depth sensors provide *direct metric depth* (accurate 3D ranges without monocular scale ambiguity) and *lighting independence*, ensuring robust operation in complete darkness or textureless environments. However, these advantages come with *system trade-offs*, including higher sensor cost, increased power consumption, and geometric aliasing in repetitive or symmetric environments (such as long featureless corridors).
]

=== Mathematical Engines in SLAM: Summary & Trade-Offs

Different SLAM mathematical backends balance computational scalability, non-linearity handling, and global map consistency in distinct ways:

- *EKF-SLAM:* Suited for *small* maps; strictly bound by *linear* Gaussian assumptions, which limits scalability and introduces linearization errors in large or highly non-linear environments.
- *FastSLAM (PF):* Handles larger maps and *non-linearities* well by factorizing trajectory and landmark estimation via a Rao-Blackwellized Particle Filter, but risks *particle depletion* over time (especially during large loop closures).
- *Graph SLAM:* Built even for large-scale environments, *targets geometric coherence* via *global optimization* over a sparse pose-landmark graph; represents the current state-of-the-art. It is significantly more accurate and robust than EKF-SLAM and FastSLAM, though retaining the full pose graph requires higher memory and computational resources as the environment scales.

=== SfM vs. Visual SLAM

Although *Structure from Motion (SfM)* and *Visual SLAM* share identical geometric and mathematical foundations—most notably Bundle Adjustment—they are designed around different operational constraints and end goals:

#note[    *Structure from Motion (SfM)*

    - Offline, batch processing over unordered image collections.
    - Prioritizes high-precision, dense 3D scene reconstruction.
  ]
  #note[
    *Visual SLAM*

    - Real-time, incremental processing over sequential video streams.
    - Prioritizes continuous pose tracking, navigation, and sparse mapping.
  ]
=== Conclusions

Modern autonomous navigation builds directly upon the convergence of geometric vision and probabilistic estimation:

- *Structure from Motion* provides the foundational projective geometry for extracting static 3D structure from observer motion.
- *SLAM* adapts and evolves these geometric principles into real-time probabilistic or optimization-based frameworks tailored for continuous navigation.
- *Modern autonomous systems* rely on *Graph SLAM* as their core backend to guarantee long-term global consistency across large, complex environments.
#note[
  SLAM is fundamentally tailored for active navigation: while online SLAM formulations enable step-by-step real-time tracking and local reconstruction, the majority of modern autonomous systems rely on *Graph SLAM* to ensure long-term global consistency. In practice, hybrid architectures often combine a fast *online* front-end for immediate pose estimation and initial tracking with an *offline* (or background) global optimization backend to refine the entire trajectory and eliminate accumulated drift.
]

== SLAM

*Simultaneous Localization and Mapping (SLAM)* extends visual navigation to autonomous robotics by jointly estimating the robot's pose and building a map of an initially unknown environment.

#note[
  The probabilistic foundations of SLAM emerged in 1986, when researchers such as Smith, Cheeseman and Durrant-Whyte studied the application of estimation theory to mapping and localization.

  A key discovery was that landmark estimates are correlated due to the shared uncertainty in the robot pose. Therefore, consistent mapping requires jointly estimating the robot pose and all landmark positions.

  Initially, these correlations were considered problematic. However, the conceptual breakthrough came with the realization that they are essential to the convergence of the joint estimation problem. The acronym *SLAM* was introduced in 1995.

  Subsequent research focused on computational efficiency, *data association* and *loop closure*. By 2006, SLAM had been successfully implemented in indoor, outdoor and underwater environments, although practical challenges remained.
]

#remark[Localization and mapping are interdependent and must be solved jointly, accounting for the correlations between landmark estimates.]

#definition[Simultaneous Localization and Mapping (SLAM)][SLAM is a process by which a mobile
robot can build a map of an environment and at the same time use this map to deduce its location. In SLAM, both the trajectory of the platform and the location of all landmarks are estimated online without the need for any a priori knowledge of location.]

Consider a mobile robot moving through
an environment taking relative observations of a number of unknown landmarks using a sensor located on the robot as
shown in @part1.1.

At a time instant k, the following quantities are defined:
- $bold(x_k)$ : the state vector describing the location and orientation of the vehicle
- $bold(u_k)$ : the control vector, applied at time $k$−1 to drive the vehicle to a state $x_k$ at time $k$
- $bold(m_i)$: a vector describing the location of the $i$-th landmark, whose true location is assumed to be time invariant
- $bold(z_"ik")$: an observation of the location of the $i$-th landmark, taken from the vehicle at time $k$. When there are multiple landmark observations at one time, or when the specific landmark is not relevant to the discussion, the observation is written simply as $bold(z_k)$.

In addition, the following sets are also defined:
- $bold(X)_(0:k) = lr((bold(x)_0, bold(x)_1, dots, bold(x)_k)) = lr((bold(X)_(0:k-1), bold(x)_k))$: the history of vehicle locations
- $bold(U)_(0:k) = lr((bold(u)_1, bold(u)_2, dots, bold(u)_k)) = lr((bold(U)_(0:k-1), bold(u)_k))$: the history of control inputs
- $bold(m) = lr((bold(m)_1, bold(m)_2, dots, bold(m)_n))$: the set of all landmarks
- $bold(Z)_(0:k) = lr((bold(z)_1, bold(z)_2, dots, bold(z)_k)) = lr((bold(Z)_(0:k-1), bold(z)_k))$: the set of all landmark observations

#figure(
  image("../images/5/part1.1.png", width: 50%),
  caption: [The essential SLAM problem. A simultaneous estimate of both robot and
landmark locations is required. The true locations are never known or measured
directly. Observations are made between true robot and landmark locations]
)<part1.1>

=== Probabilistic SLAM

In its probabilistic formulation, the Simultaneous Localization and Mapping (SLAM) problem consists of computing the joint posterior probability distribution
$
P(x_k, m | Z_(0:k), U_(0:k), x_0)
$

at every time step $k$. This distribution describes the joint uncertainty over the vehicle state $x_k$ and the map $m$, given all observations $Z_(0:k)$, all control inputs $U_(0:k)$, and the initial vehicle state $x_0$.

A recursive solution is desirable. Starting from the posterior distribution estimated at time $k$-1, the algorithm incorporates a new control input $u_k$ and a new observation $z_k$, using Bayes' theorem. This requires two probabilistic models: a motion model and an observation model.

#definition[Observation model][
The observation model describes the probability of obtaining a measurement $z_k$ when the vehicle position and the map are known:
$
P(z_k | x_k, m).
$

It expresses how the expected sensor measurements depend on the current vehicle state and the positions of the landmarks.
]

It is reasonable to assume that, once the vehicle state and the map are known, observations are conditionally independent of one another.

#definition[Motion model][
The motion model describes the probability of a state transition given the previous vehicle state and the applied control input:
$
P(x_k | x_(k-1), u_k).
$

The transition is modelled as a Markov process: the next state $x_k$ depends only on the previous state $x_(k-1)$ and the control input $u_k$, and is independent of the map and previous observations.
]

Using these two models, probabilistic SLAM can be implemented through a recursive two-step procedure: a prediction (or time-update) followed by a correction (or measurement-update).

==== Time update

The prediction step propagates the previous posterior distribution through the motion model:
$

&P(x_k,m | Z_(0:k-1),U_(0:k),x_0) = integral P(x_k | x_(k-1),u_k) times P(x_(k-1),m | Z_(0:k-1),U_(0:k-1),x_0)
  d x_(k-1).

$

This step predicts the new vehicle state while retaining the uncertainty associated with the map.

==== Measurement update

When a new observation $z_k$ becomes available, the predicted distribution is corrected using the observation model:
$

&P(x_k,m | Z_(0:k),U_(0:k),x_0) = frac(
P(z_k | x_k,m)
P(x_k,m | Z_(0:k-1),U_(0:k),x_0)
, 
P(z_k | Z_(0:k-1),U_(0:k))
)

$

The observation modifies the predicted distribution according to the likelihood of obtaining the measurement from the current vehicle state and map.

#v(2em)

#note[
The prediction step incorporates information from the vehicle motion, whereas the measurement update incorporates information from the sensor observations. Together, they provide a recursive estimate of the joint vehicle state and map.
]

Equations above define a recursive procedure for computing the joint posterior distribution of the vehicle state and the map at time $k$. The result depends on the motion model $P(x_k | x_(k-1),u_k)$ and the observation model $P(z_k | x_k,m)$.

It is useful to distinguish SLAM from its two related problems:

- *Map building*: the objective is to compute the map distribution
  $
  P(m | X_(0:k),Z_(0:k),U_(0:k)),
  $

    assuming that the vehicle trajectory is known, or at least deterministic, with respect to the initial vehicle position. The map is constructed by combining observations acquired from different vehicle positions.

- *Localization*: the objective is to compute the vehicle state distribution
  $
  P(x_k | Z_(0:k),U_(0:k),m),
  $

    assuming that the landmark positions are known with certainty. The goal is to estimate the vehicle position relative to these landmarks.

=== Structure of Probabilistic SLAM

To simplify the notation, the dependence on the complete observation and control histories can be omitted when it is clear from the context. The joint posterior distribution can therefore be written more compactly as
$
P(x_k,m | z_k)
$

or simply
$
P(x_k,m).
$

The observation model $P(z_k | x_k,m)$ explicitly describes the dependence of measurements on both the vehicle position and the landmark positions. Consequently, the joint posterior cannot be separated into two independent distributions:
$
P(x_k,m | z_k)
!=
P(x_k | z_k)P(m | z_k).
$

Such a decomposition would neglect the dependence between the vehicle estimate and the map estimate, leading to inconsistent results.

The structure of SLAM is more informative than this expression initially suggests. As illustrated in @part1.1, a significant part of the error affecting estimated landmark positions is shared among different landmarks. This common error originates from uncertainty in the vehicle position at the moment when the observations are acquired.

As a consequence, landmark position estimates are highly correlated. 

In practical terms, the relative position between two landmarks, ($m_i,m_j$), can be known accurately even when the absolute position of either landmark is uncertain.

In probabilistic terms, the joint distribution
$
P(m_i,m_j)
$

can be sharply concentrated, even when the individual marginal distributions
$
P(m_i), quad quad  P(m_j)
$

are widely spread.

The most important insight behind SLAM is that the correlations between landmark estimates increase monotonically as additional observations are collected. This result has been formally demonstrated for the linear Gaussian case, while a general proof for arbitrary probabilistic models remains an open problem in the paper.

The practical consequence is that the relative positions of landmarks become progressively more accurate and do not diverge as the vehicle moves. In probabilistic terms, the joint distribution over the map:
$
P(m)
$

becomes increasingly concentrated as observations are added.

==== Landmark correlations

This convergence occurs because observations acquired by the robot can be interpreted as nearly independent measurements of the relative positions between landmarks.

Consider a vehicle at position $x_k$, observing two landmarks $m_i$ and $m_j$. Their relative position does not depend on the coordinate frame of the vehicle. Therefore, repeated observations from the same position provide additional measurements of the relationship between the two landmarks.

Now suppose that the vehicle moves to a new position $x_(k+1)$ and observes landmark $m_j$ again. This observation updates the estimated vehicle position and the position of $m_j$ relative to the previous vehicle position $x_k$.

Because $m_i$ and $m_j$ are correlated through previous measurements, the update also affects the estimated position of $m_i$, even though the vehicle does not observe it from the new position.

Furthermore, the use of the same measurement information to update both landmarks increases their correlation.

The measurements are described as nearly independent because their observation errors are not completely independent: successive observations are connected through the uncertainty in the vehicle motion.

At position $x_(k+1)$, the vehicle may also observe two previously unseen landmarks relative to $m_j$. These landmarks immediately become correlated with the existing map. Subsequent observations can propagate corrections through the entire network, updating $m_j$, $m_i$, and the other connected landmarks.

Therefore, the map can be interpreted as a network of landmarks linked by relative-position constraints. Every new observation contributes information to this network and increases the precision of the relationships between its elements.

==== Spring network analogy

The correlation structure can be visualized as a network of springs connecting all landmarks, or equivalently as a rubber sheet in which the landmarks are embedded, as in @part1.2:
#figure(
  image("../images/5/part1.2.png", width: 40%),
  caption: [ Spring network analogy. The landmarks are connected
by springs describing correlations between landmarks. As the
vehicle moves back and forth through the environment, spring
stiffness or correlations increase (red links become thicker). As
landmarks are observed and estimated locations are corrected,
these changes are propagated through the spring network.
Note, the robot itself is correlated to the map]
)<part1.2>

An observation in a local region acts like a displacement applied to the spring network. Its effect is strongest near the observed landmarks and propagates towards more distant landmarks according to the local stiffness of the network, which represents the strength of the correlations.

As the vehicle moves through the environment and observes additional landmarks, the springs become progressively stiffer. In the limit, the network approaches a rigid configuration, providing an accurate representation of the relative geometry of the environment.

As the map is built, the accuracy of the vehicle position relative to the map is limited by the quality of the map itself and by the accuracy of the relative measurements provided by the sensors.

In the theoretical limit, the accuracy of the vehicle's relative position approaches the localization accuracy that could be achieved if the map were already available.

#example[
Suppose a robot observes two landmarks and estimates their relative distance accurately, but its absolute position in the world is uncertain.

When the robot moves and observes one of these landmarks again, the new observation can improve the estimated position of the second landmark as well. This is possible because the two landmarks are correlated through their previously estimated relative position.

Thus, information about one landmark can improve the estimate of another landmark even when the latter is not directly observed.
]

=== Solutions to the SLAM Problem

Solving probabilistic SLAM requires suitable representations of the observation model and the motion model. These representations must allow the prior and posterior distributions to be computed efficiently and consistently.

The most common approach represents the system using a state-space model with additive Gaussian noise. This leads to the use of the Extended Kalman Filter (EKF) to solve SLAM.

An important alternative represents the vehicle motion using samples drawn from a more general, potentially non-Gaussian probability distribution. This approach leads to the Rao-Blackwellized Particle Filter, commonly known as FastSLAM.

*EKF-SLAM* and *FastSLAM* are two of the most important approaches discussed in the literature. Other alternatives, such as the information-state formulation, have also been proposed and offer further possibilities. 

=== EKF-SLAM

The *EKF-SLAM* method represents the vehicle motion model as
$
P(x_k | x_(k-1),u_k)
quad  arrow.l.r.double quad 
x_k=f(x_(k-1),u_k)+epsilon_k,
$

where $f(dot)$ describes the vehicle kinematics and $epsilon_k$ is an additive, zero-mean Gaussian motion disturbance with covariance $Q_k$.

The observation model is represented as
$
P(z_k | x_k,m)
quad  arrow.l.r.double quad 
z_k=h(x_k,m)+delta_k,
$

where $h(dot)$ describes the observation geometry and $delta_k$ is an additive, zero-mean Gaussian observation error with covariance $R_k$.

Both noise terms are assumed to be uncorrelated Gaussian disturbances.

Using these models, the standard Extended Kalman Filter can be applied to estimate the mean of the joint posterior distribution:
$
mat(delim: "[", hat(x)_(k|k); hat(m)_k)
=
bb(E)
[
mat(delim: "[", x_k; m)
| Z_(0:k)
].
$

The associated covariance matrix is
$
P_(k|k)
=
mat(delim: "[", P_"xx" ,  P_"xm"; P_"xm"^(T) ,  P_"mm")_(k|k)
$
which can be written as:
$
  P_(k|k) = E mat(delim: "[", (x_k - hat(x)_(k|k)); (m - hat(m)_k)) mat(delim: "[", (x_k - hat(x)_(k|k)); (m - hat(m)_k))^(T) | Z_(0:k)
$
It describes the uncertainty in the vehicle state, the map, and their mutual correlations.

==== Time update

The predicted vehicle state is obtained by applying the motion model to the previous estimate:
$
hat(x)_(k|k-1)
=
f(hat(x)_(k-1|k-1),u_k).
$

The predicted vehicle covariance is
$
P_"xx",k|k-1  
$

which is based on the Jacobian $nabla f$m of the motion model, evaluated at the previous state estimate, and the covariance matrix $Q_t$ of the motion model noise.

#note[
In general, stationary landmarks do not require a time-update step. A prediction step is necessary, however, when landmarks are allowed to move.
]

==== Observation update

When a new observation is received, the joint state estimate is corrected:
$
mat(delim: "[", hat(x)_(k|k); hat(m)_k)
=
mat(delim: "[", hat(x)_(k|k-1); hat(m)_(k-1))
+
W_k
[
z_k-h(hat(x)_(k|k-1),hat(m)_(k-1))
].
$

The covariance is updated according to
$
P_(k|k)
=
P_(k|k-1)-W_k S_k W_k^T,
$

where
$
S_k

$

is the innovation covariance, and
$
W_k
$

is the Kalman gain.

Here, instead is used the Jacobian $nabla h$ of the observation model, evaluated at the predicted vehicle and map estimates.

#note[
The EKF-SLAM algorithm maintains a joint covariance matrix for the vehicle and all landmarks. This matrix is essential because it represents the correlations between landmark estimates and between the map and the vehicle.
]

The EKF-SLAM solution is well established and shares many advantages and limitations with conventional EKF methods used in navigation and tracking. Four important aspects are discussed below.

==== Convergence

In EKF-SLAM, map convergence is reflected in the *monotonic reduction* of the determinant of the map covariance matrix $P_("mm",k)$, as well as the covariance submatrices associated with pairs of landmarks.

#definition[Convergence of SLAM][The convergence of SLAM refers to the process by which the uncertainty in the estimated positions of landmarks decreases over time as more observations are collected. This is typically measured by the reduction in the determinant of the covariance matrix associated with the landmark estimates.]
#definition[Monotonic reduction][A monotonic reduction is a process in which a quantity decreases continuously over time without increasing at any point. In the context of SLAM, it refers to the continuous decrease in uncertainty of landmark positions as more observations are made.]

The individual landmark variances converge towards lower bounds determined by the initial uncertainty in the vehicle position and by the observation uncertainty.

@part1.3 illustrates the typical convergence behaviour of landmark position uncertainty. When a landmark is first observed, its uncertainty depends on both the uncertainty in the vehicle position and the measurement uncertainty. As the robot collects further observations, the standard deviations decrease monotonically towards a lower bound. New landmarks can also be added to the map as the vehicle moves.

#figure(
  image("../images/5/part1.3.png", width: 50%),
  caption: [The convergence in landmark uncertainty. The
plot shows a time history of standard deviations of a set of
landmark locations. A landmark is initially observed with
uncertainty inherited from the robot location and observation.
Over time, the standard deviations reduce monotonically to a
lower bound. New landmarks are acquired during motion]
)<part1.3>

==== Computational effort

The observation update requires updating all landmarks and the joint covariance matrix whenever a new observation is processed.

#note[In a straightforward implementation, the computational cost therefore grows more than quadratically($O(n^(2.4))$) with the number of landmarks.]

A substantial amount of research has focused on developing more efficient variants of EKF-SLAM. Real-time implementations involving thousands of landmarks have been demonstrated. These improvements are discussed in Part II of the tutorial.

==== Data association

The standard EKF-SLAM formulation is particularly sensitive to incorrect associations between observations and landmarks.

The loop-closure problem is especially challenging: when the robot returns to a previously visited region after travelling a considerable distance, it must correctly recognize landmarks that have already been observed.

The problem becomes even more difficult in environments where landmarks are not simple point features and may appear different depending on the observation viewpoint.

==== Nonlinearity

EKF-SLAM uses linearized approximations of nonlinear motion and observation models. It therefore inherits the limitations associated with linearization.

Nonlinearity can significantly affect the quality of the estimates and may lead to inconsistency, sometimes with substantial errors.

Convergence and consistency can only be guaranteed in the linear case.

=== Rao-Blackwellized Filter

The FastSLAM algorithm, introduced by Montemerlo et al., represented a fundamental change in the design of recursive probabilistic SLAM algorithms.

Earlier approaches mainly focused on improving EKF-SLAM while retaining its essential linear Gaussian assumptions. FastSLAM instead uses recursive Monte Carlo sampling, or particle filtering, to represent nonlinear vehicle motion and non-Gaussian vehicle pose distributions directly.

The observation model is still linearized in FastSLAM. However, this is generally considered a reasonable approximation for range-bearing measurements when the vehicle pose is known.

This approach was influenced by earlier probabilistic mapping experiments by Murphy and Thrun.


#definition[Rao-Blackwellized Particle Filter][The Rao-Blackwellized Particle Filter is a method for estimating the posterior distribution of a system by decomposing it into two parts: one part is estimated using a particle filter, while the other part is estimated analytically using a conditional distribution. In the context of SLAM, FastSLAM uses particles to represent the vehicle trajectory and an EKF to estimate the map conditioned on each particle.]

==== Rao-Blackwellization

The high dimensionality of the SLAM state space makes a direct application of particle filters computationally infeasible.

However, the number of variables that must be sampled can be reduced using *Rao-Blackwellization*.

The joint distribution can be factorized using the product rule:
$
P(x_1,x_2)=P(x_2 | x_1)P(x_1).
$

If the conditional distribution $P(x_2 | x_1)$ can be represented analytically, only $P(x_1)$ needs to be sampled:
$
x_1^((i)) tilde P(x_1).
$

The joint distribution is then represented by a set of samples and their corresponding conditional distributions:
$
\{
x_1^((i)),P(x_2 | x_1^((i)))
\}_(i=1)^(N).
$

The marginal distribution of $x_2$ can be approximated as
$
P(x_2)
approx
frac(1, N)
sum_(i=1)^(N)
P(x_2 | x_1^((i))).
$

This representation can provide a more accurate estimate of the marginal distribution than directly sampling the entire joint state space.

==== Factorization of the SLAM state

In SLAM, the joint state can be divided into two components: the vehicle trajectory and the conditional map.

The corresponding factorization is
$
P(bold(X)_(0:k),bold(m) | bold(Z)_(0:k),bold(U)_(0:k),bold(x)_0
=
P(bold(m) | bold(X)_(0:k),bold(Z)_(0:k))
P(bold(X)_(0:k) | bold(Z)_(0:k),bold(U)_(0:k),bold(x)_0).
$

The distribution is expressed in terms of the complete vehicle trajectory $bold(X)_(0:k)$, rather than only the current pose $bold(x)_k$.

#remark[This distinction is fundamental. When the complete vehicle trajectory is known, the map landmarks become conditionally independent, as illustrated in @part1.4.]

#figure(
  image("../images/5/part1.4.png", width: 60%),
  caption: [A graphical model of the SLAM algorithm. If the history of pose states are known exactly then, since the observations are conditionally independent, the map states are also conditionally independent. For FastSLAM, each particle defines a different
vehicle trajectory hypothesis]
)<part1.4>

This conditional independence is the key property that makes FastSLAM computationally efficient. Instead of maintaining a joint covariance matrix for the entire map, the algorithm represents the landmarks using independent Gaussian distributions.

Consequently, the map representation has linear complexity with respect to the number of landmarks, rather than the quadratic complexity associated with the joint EKF-SLAM covariance matrix.

The essential structure of FastSLAM is therefore a Rao-Blackwellized state representation:
- The vehicle trajectory is represented by weighted particles.
- The map is computed analytically, conditioned on each particle trajectory.
At time $k$, the joint distribution is represented by
$
\{
w_k^((i)),
bold(X)_(0:k)^((i)),
P(bold(m) | bold(X)_(0:k)^((i)),bold(Z)_(0:k))
\}_(i=1)^(N),
$

where each particle contains a vehicle trajectory hypothesis, its importance weight, and an associated map.

For each particle, the map is composed of independent Gaussian landmark distributions:
$
P(m | X_(0:k)^((i)),Z_(0:k))
=
product_(j=1)^(M)
P(m_j | X_(0:k)^((i)),Z_(0:k)).
$

Recursive estimation is therefore performed through two complementary procedures:
- Particle filtering estimates the vehicle trajectory.
- The EKF estimates the individual landmark positions.
==== Map update

Updating the map associated with a given trajectory particle is straightforward.

Each observed landmark is processed individually using an EKF measurement update, assuming that the vehicle pose represented by the particle is known.

Landmarks that are not observed remain unchanged.

@part1.5 illustrates a single realization of the vehicle trajectory in FastSLAM. At each update step, a proposal distribution is used to sample a new vehicle pose. Assuming that this sampled pose is correct, the observed landmarks are then updated.

The resulting map is therefore conditioned on the accuracy of the particle trajectory. By maintaining multiple trajectories, FastSLAM obtains a probabilistic representation of the vehicle position.

#figure(
  image("../images/5/part1.5.png", width: 50%),
  caption: [A single realization of robot trajectory in the FastSLAM algorithm. The ellipsoids show the proposal distribution for each update stage, from which a robot pose is sampled, and, assuming this pose is perfect, the observed landmarks are updated. Thus, the map for a single particle is governed by the accuracy of the trajectory. Many such trajectories provide a probabilistic model of robot location.]
)<part1.5>

==== Particle propagation

The propagation of vehicle pose particles is more complex than the map update.

The theoretical basis of particle filtering comes from *Sequential Importance Sampling (SIS)*, a recursive sampling method. 

#definition[Sequential Importance Sampling (SIS)][SIS represents a joint distribution over a sequence of states and uses the product rule to express it recursively:
$
P(bold(x)_0,bold(x)_1,dots,bold(x)_T | bold(Z)_(0:T))
= P(bold(x)_0 | Z_(0:T))
  dot P(bold(x)_1 | bold(x)_0,Z_(0:T))
  dot dots
  dot P(bold(x)_T | bold(X)_(0:T-1),bold(Z)_(0:T)).
$

At each time step $k$, particles are drawn from a proposal distribution
$
pi(bold(x)_k | bold(X)_(0:k-1),bold(Z)_(0:k)),
$

which approximates the desired posterior distribution.

Importance weights are then assigned to compensate for the difference between the proposal distribution and the target distribution.

As time progresses, the approximation error tends to increase. This produces greater variation in the particle weights and reduces statistical accuracy.

A resampling step can restore approximately uniform weights, but it also removes some of the historical information carried by the particles.
]

#note[*This leads to an important limitation:* SIS with resampling produces reliable statistics mainly for systems that exponentially forget their past. In other words, the process noise must cause the current state to become increasingly independent of earlier states.]

==== General Rao-Blackwellized particle filter

The general structure of a Rao-Blackwellized particle filter for SLAM can be described through four steps.

Assume that, at time $k-1$, the joint state is represented by
$
\{
w_(k-1)^((i)),
X_(0:k-1)^((i)),
P(m | X_(0:k-1)^((i)),Z_(0:k-1))
\}_(i=1)^(N).
$

+ *Sampling the new pose*

  For each particle, a proposal distribution is computed using its specific trajectory history. A new pose is then sampled:
  $
  x_k^((i))
  tilde
  pi(x_k | X_(0:k-1)^((i)),Z_(0:k),u_k).
  $

  The new pose is appended to the particle trajectory:
  $
  X_(0:k)^((i)) = {X_(0:k-1)^((i)),x_k^((i))\}.
  $

+ *Importance weighting*

  Each particle receives an importance weight:
  $
  w_k^((i))
  =
  w_(k-1)^((i))
  frac(
  P(z_k | X_(0:k)^((i)),Z_(0:k-1))
  P(x_k^((i)) | x_(k-1)^((i)),u_k)
  , 
  pi(x_k^((i)) | X_(0:k-1)^((i)),Z_(0:k),u_k)
  ).
  $

  The numerator contains the observation model and the motion model.

  The observation term differs from the original observation model because Rao-Blackwellization requires the map to be marginalized out:
  $
  P(z_k | X_(0:k),Z_(0:k-1)) = 
  integral
  P(z_k | x_k,m)
  P(m | X_(0:k-1),Z_(0:k-1))
 d m.

  $

+ *Resampling*

  If necessary, particles are resampled from the current particle set.

  The decision of when to resample is an open implementation problem. Different approaches resample at every time step, after a fixed number of steps, or when the variance of the particle weights exceeds a specified threshold.

  Resampling selects particles with replacement, with a probability proportional to their importance weights. Each selected particle retains its associated map and receives a uniform weight:
  $
  w_k^((i))=frac(1, N).
  $

+ *Map update:*

  For each particle, an EKF update is performed on the observed landmarks.

  This is a mapping operation in which the vehicle pose is assumed to be known, since it is provided by the particle trajectory.

#note[
The particle filter estimates possible vehicle trajectories, while the EKF updates the map associated with each trajectory. The two processes together provide the Rao-Blackwellized representation used by FastSLAM.
]

==== FastSLAM 1.0 and FastSLAM 2.0

The two versions of FastSLAM described in the literature, FastSLAM 1.0 and FastSLAM 2.0, differ in the proposal distribution used during particle sampling and, consequently, in the importance-weight calculation.

FastSLAM 2.0 is generally the more efficient of the two approaches.

===== FastSLAM 1.0

In *FastSLAM 1.0*, the proposal distribution is simply the motion model:
$
x_k^((i))
tilde
P(x_k | x_(k-1)^((i)),u_k).
$

As a result, the importance weights are calculated using the marginalized observation model:
$
w_k^((i))
=
w_(k-1)^((i))
P(z_k | X_(0:k)^((i)),Z_(0:k-1)).
$

The new pose is sampled using the motion information alone, and the observation is used afterwards to determine the particle weight.

===== FastSLAM 2.0

*FastSLAM 2.0* incorporates the current observation directly into the proposal distribution:
$
x_k^((i))
tilde
P(x_k | X_(0:k-1)^((i)),Z_(0:k),u_k).
$

The proposal distribution is given by
$

P(x_k | X_(0:k-1)^((i)),Z_(0:k),u_k) =
frac(1, C) " "
P(z_k | x_k,X_(0:k-1)^((i)),Z_(0:k-1))
P(x_k | x_(k-1)^((i)),u_k),

$

where $C$ is a normalizing constant.

The corresponding importance weight becomes
$
w_k^((i))=w_(k-1)^((i))C.
$

The advantage of FastSLAM 2.0 is that its proposal distribution is locally optimal. For each particle, it produces the smallest possible variance in the importance weight, conditioned on the available information $X_(0:k-1)^((i))$, $Z_(0:k)$, and $U_(0:k)$.

==== Statistical limitations

Both FastSLAM 1.0 and FastSLAM 2.0 suffer from particle degeneration because they cannot completely forget the past.

Marginalizing the map introduces a dependence on the history of vehicle poses and measurements. When resampling removes part of this history, statistical accuracy can be lost.

Nevertheless, experimental results obtained with FastSLAM 2.0 in real outdoor environments demonstrate that the algorithm can generate accurate maps in practice.

=== Implementation of SLAM

Practical implementations of probabilistic SLAM have become increasingly impressive over the years, covering larger areas and operating in more challenging environments.

Two representative implementations are discussed below, followed by examples of other applications.

==== Explore and return experiment

The explore and return experiment by Newman et al. was a medium-scale indoor implementation designed to validate the non-divergence properties of EKF-SLAM, as shown in @part1.6.

The experiment involved a robot returning autonomously to a precisely marked starting position.

An important aspect of the experiment is that the return journey was performed entirely autonomously. During the exploration phase, the robot was driven manually, but the operator did not have direct visual contact with it. Instead, the operator relied exclusively on a real-time rendering of the map generated by the robot.

Once the exploration phase was completed, the robot planned a path and returned to its starting position without human intervention.

#figure(
  image("../images/5/part1.6.png", width: 70%),
  caption: [The indoor explore-and-return experiment by Newman et al. The robot explores the environment and subsequently plans and executes an autonomous return to its starting position.]
)<part1.6>

==== Large-scale outdoor SLAM

Guivant and Nebot pioneered the application of SLAM in very large outdoor environments, see @part1.7.

#figure(
  image("../images/5/part1.7.png", width: 56%),
  caption: [Large-scale outdoor SLAM implementation by Guivant and Nebot.]
)<part1.7>

Their work addressed several challenges associated with real-time operation, including high-speed vehicle motion, non-flat terrain, and dynamic objects in the environment.

Their results are particularly significant because they were compared with accurate RTK-GPS ground-truth measurements. This provided an independent assessment of the algorithm's practical accuracy, including its ability to close several large loops.

The logged data collected during the Victoria Park experiments is publicly available and has become a widely used benchmark within the SLAM research community.

==== SLAM application domains

SLAM has been applied in a wide variety of environments and domains, including:
- Indoor environments.
- Outdoor environments.
- Aerial applications.
- Subsea applications.
Different sensing modalities have also been investigated, including bearing-only and range-only measurements.

Another notable approach is Consistent Pose Estimation (CPE). Unlike conventional SLAM approaches, CPE is based on topological mapping and data alignment. It is particularly noteworthy because of its results in large indoor environments.

==== Software and datasets

Several researchers in the SLAM community have developed software implementations of SLAM algorithms. These implementations are available in programming environments such as MATLAB, C++, and Java, and are listed in the table below.

#block[
#set text(size: 8pt)
#table(
    columns: (auto, auto, auto),
    align: left,
    stroke: (x, y) => {
      if y == 0 {
        (
          top: (paint: palettes.light.def, thickness: 0.8pt),
          bottom: (paint: palettes.light.def, thickness: 0.8pt),
          left: (paint: palettes.light.def, thickness: 0.8pt),
          right: (paint: palettes.light.def, thickness: 0.8pt),
        )
      } else {
        (
          left: (paint: palettes.light.def, thickness: if x == 0 { 0.8pt } else { 0pt }),
          right: (paint: palettes.light.def, thickness: if x == 2 { 0.8pt } else { 0pt }),
          bottom: (paint: palettes.light.def, thickness: if y == 8 { 0.8pt } else { 0pt }),
        )
      }
    },
    table.header(
      table.cell(
        colspan: 3,
        fill: palettes.light.def,
        align: center
      )[#text(fill: white, weight: "bold")[ Open-source SLAM software.]],
      table.hline(stroke: 0.8pt + palettes.light.def),
      [*Author*], [*Description*], [*Link*],
    ),
    table.hline(stroke: 0.8pt + palettes.light.def),
    [Kai Arras],
    [The _CAS Robot Navigation Toolbox_, a MATLAB simulation toolbox for robot localization and mapping],
    link("http://www.cas.kth.se/toolbox/index.html"),

    [Tim Bailey],
    [MATLAB simulators for EKF-SLAM, UKF-SLAM, and FastSLAM 1.0 and 2.0.],
    link("http://www.acfr.usyd.edu.au/homepages/academic/tbailey/software/index.html"),

    [Mark Paskin],
    [Java library with several SLAM variants, including Kalman filter, information filter, and thin junction tree forms. Includes a MATLAB interface.],
    link("http://www.stanford.edu/~paskin/slam/"),

    [Andrew Davison],
    [_Scene_, a C++ library for map-building and localization. Facilitates real-time single camera SLAM.],
    link("http://www.doc.ic.ac.uk/~ajd/Scene/index.html"),

    [José Neira],
    [MATLAB EKF-SLAM simulator that demonstrates joint compatibility branch-and-bound data association.],
    link("http://webdiis.unizar.es/~neira/software/slam/slamsim.htm"),

    [Dirk Hähnel],
    [C language grid-based version of FastSLAM.],
    link("http://www.informatik.uni-freiburg.de/~haehnel/old/download.html"),

    [Various],
    [MATLAB code from the 2002 SLAM summer school.],
    link("http://www.cas.kth.se/slam/toc.html"),
  )]<table1.1>

#note[
Real-world datasets are essential for evaluating SLAM methods because they allow algorithms to be tested against sensor measurements acquired in actual environments, rather than only against simulated observations.
]

=== Computational Complexity

The state-based SLAM formulation estimates a joint state containing the robot pose and the locations of stationary landmarks. Its structure is special:

- The motion model directly changes only the robot pose.
- The observation model relates the robot pose to the particular landmark being observed.
- Correlations between robot and landmark estimates must nevertheless be maintained to obtain consistent estimates.

Algorithms for reducing computational complexity exploit these properties.

Computationally efficient SLAM algorithms can be divided into two broad classes.

#definition[Optimal algorithm][An optimal computationally efficient algorithm reduces the amount of computation while producing the same state estimate and covariance as the corresponding full-form SLAM algorithm.]

#definition[Conservative algorithm][A conservative algorithm produces an estimate whose uncertainty is larger than, or equal to, that of the optimal solution. It may sacrifice some accuracy to reduce computational cost.]

An estimate whose covariance is smaller than the covariance of the optimal solution is *inconsistent*: it is overconfident and does not correctly represent the uncertainty of the estimator. Such a result is not a valid solution to the estimation problem.

The main strategies are:

- *State augmentation:* exploit the fact that the motion model affects only the robot pose.
- *Partitioned updates:* perform frequent updates on a local subset of the map and less frequent updates on the global map.
- *Sparsification:* exploit sparse structure in the information representation.
- *Submapping:* divide the environment into local maps connected through reference transformations.

=== State Augmentation

At time step $k$, the joint SLAM state is composed of the vehicle pose and the map landmarks:

$ x_k = (x_(v,k), m) $

where $x_(v,k)$ is the robot pose and $m$ contains the landmark locations. The motion model propagates the robot pose using the control input $u_k$, while the map remains unchanged:

$ x_k = f(x_(k-1), u_k) = mat(f_v (x_(v,k-1), u_k); m) $ 

The notation above expresses the fact that only the vehicle component is propagated by the motion model.

==== Efficient covariance prediction

In a standard EKF-SLAM implementation, covariance prediction requires expensive matrix operations, resulting in cubic complexity with respect to the number of landmarks. However, the motion model affects only the vehicle pose, while the map landmarks remain unchanged.

By exploiting this structure, the covariance matrix can be partitioned into vehicle, vehicle-map, and map blocks. The prediction then needs to update only the vehicle covariance and the vehicle-map correlations, leaving the map covariance unchanged.

This reduces the computational cost of covariance prediction from cubic to linear complexity in the number of landmarks, without sacrificing optimality.

==== Adding a new landmark

A new landmark is initialized from the current vehicle pose and its observation:

$ m_"new" = b(x_(v,k), z_k) $

The augmented state is therefore

$ x_k^+ = mat(x_(v,k); m; b(x_(v,k), z_k)) $

More generally, suppose a new state component is a function only of a subset $x_2$ of the existing state and of a noisy input $q$:

$ x^+ = mat(x_1; x_2; f(x_2,q)) $

The covariance augmentation then requires operations involving only the covariance blocks associated with $x_2$ and the new state. It does not require recomputing every relationship in the complete state vector.

#note[The ordinary SLAM prediction step can be interpreted as a special case of state augmentation: the new vehicle pose is added to the state, while the previous vehicle pose is removed by marginalization. The same structural idea also makes the initialization of new landmarks efficient.]

#example[Suppose a map contains hundreds of landmarks, but the robot motion model changes only the three-dimensional robot pose. A full covariance multiplication would unnecessarily process the entire map block. By propagating only the vehicle block and updating the vehicle-map cross-covariance, the prediction cost grows linearly with the number of landmarks.]

=== Partitioned Updates and Submap Methods

A conventional EKF-SLAM observation update modifies the robot pose and the complete map whenever a new measurement arrives. Its computational cost grows quadratically with the number of landmarks. Partitioned update methods reduce this cost by restricting high-frequency updates to a small local region and updating the global map less frequently.

There are two main approaches to partitioned updates:

- *Global-coordinate partitioning:* updates are performed in a local region, but coordinates remain globally referenced. This approach is used by the Compressed EKF (CEKF) and the postponement algorithm.
- *Local-submap partitioning:* a short-term submap is created with its own local coordinate frame. Frequent observations are processed within this frame. Examples include the Constrained Local Submap Filter (CLSF) and the local map sequencing algorithm.

The local-submap approach is particularly useful because frequent operations take place in a local coordinate frame. This avoids very large global covariances, improves numerical stability, and reduces the effects of linearization errors.

==== Global and relative submaps

Submap methods provide another way to address the more than quadratic computational cost of measurement updates. 

They divide the environment into smaller regions, each represented by a submap with its own local coordinate frame. Nearby landmarks are estimated relative to that frame, using the standard optimal SLAM algorithm and only the landmarks belonging to the corresponding submap.

The resulting submaps are organized hierarchically. This structure improves computational efficiency, although the resulting global estimate is generally no longer optimal. There are two fundamental types of submap organization: *globally referenced submaps* and *relatively referenced submaps*, illustrated in @part2.3.

#figure(
  image("../images/5/part2.3.png", width: 100%),
  caption: [Comparison between globally referenced and relatively referenced submaps.]
) <part2.3>

===== Global submaps

Global submap methods estimate the location of every submap coordinate frame relative to a common global reference frame. Each submap therefore maintains its own local representation of nearby landmarks, while its position is also known in the global coordinate system.

This approach is adopted by several methods:

- Relative Landmark Representation (RLR).
- Hierarchical SLAM.
- Constant Time SLAM (CTS).

By maintaining a conservative estimate of the global map, these methods reduce computational complexity from quadratic dependence on the number of landmarks to linear or even constant-time dependence.

However, because all submap frames are ultimately referenced to a common global coordinate frame, global submaps do not eliminate linearization problems caused by large pose uncertainties.

===== Relative submaps

Relative submap methods differ from global submaps because they do not maintain a common global coordinate frame. Instead, the location of each submap is represented only relative to its neighboring submaps.

The submaps are connected in a graphical network, where each connection describes the relative relationship between neighboring coordinate frames. A global estimate can still be recovered by composing the relative transformations along a path through this network.

By avoiding global-level data fusion, relative submaps address both computational complexity and nonlinear estimation issues. In particular, they avoid the need to maintain a single global estimate whose uncertainty can become very large.

The original concept of relative submaps was introduced by Chong and Kleeman and was subsequently developed by Williams through the Constrained Relative Submap Filter (CRSF).

==== Constrained local submap representation

A specific implementation of local-submap partitioning is the Constrained Local Submap Filter (CLSF). It maintains two complementary SLAM estimates, illustrated in @part2.1:

- *Global map:* contains globally referenced landmarks and the global pose of the local submap reference frame.
- *Local submap:* contains the robot pose and nearby landmarks, all expressed relative to the submap's local coordinate frame.

#figure(
  image("../images/5/part2.1.png", width: 50%),
  caption: [The constrained local submap filter. The local map is updated as observations arrive and is periodically registered against the global map.]
) <part2.1>

When new observations arrive, conventional SLAM updates are performed entirely within the local submap and involve only its landmarks. This makes the computational cost of frequent measurement updates independent of the total number of landmarks in the global map.

The global robot pose can be recovered by composing the robot pose expressed in the local frame with the global pose of the submap reference frame.

Periodically, the local submap is registered against the global map. Features shared by the two maps provide constraints that are used to update the global estimate. After registration, a new local submap is initialized and the process continues.

This approach offers several advantages:

- *Reduced computational cost:* frequent measurement updates involve only landmarks in the local submap, rather than the complete map.
- *Lower global update frequency:* global map updates and propagation of local estimates can be performed as background operations.
- *Improved numerical stability:* local coordinate frames generally have lower uncertainty, reducing errors introduced by linearization.
- *More robust data association:* submap registration can exploit batch-validation methods to improve the reliability of landmark correspondences.

Overall, partitioned updates reduce the computational burden of SLAM by separating frequent local estimation from less frequent global map updates. Submap organization provides different ways of maintaining the relationships between local regions: global submaps use a common reference frame, whereas relative submaps preserve only relationships between neighboring regions.

#note[Future challenges will center on methods enabling large-scale implementations in increasingly unstructured environments and especially in situations where
GPS-like solutions are unavailable or unreliabl]

=== Sparsification

The EKF represents a Gaussian state estimate through its mean and covariance:

$ hat(mu)_k, quad Sigma_k $

An equivalent representation is the canonical, or information, form, described by an information vector $hat(y)_k$ and an information matrix $Y_k$:

$ Omega_k = Sigma_k^(-1) $

$ hat(xi)_k = Sigma_k^(-1) hat(mu)_k $

The information matrix describes how state variables constrain one another. In large-scale SLAM problems, many off-diagonal entries of a normalized information matrix are close to zero. This motivates sparsification: setting selected small entries to zero to obtain a sparse matrix and more efficient computations.

Early sparsification methods demonstrated substantial computational savings, but some were later shown to be inconsistent. Subsequent work developed consistent sparse formulations, including methods that are both exactly sparse and optimal.

==== Why state augmentation creates sparsity

The key observation is that state augmentation is sparse in information form. Consider a state split into $x_1$ and $x_2$, where a new component is generated from $x_2$ and process noise:

$ x^+ = mat(x_1; x_2; f(x_2) + q) $

with zero-mean noise $q$ and covariance $Q$. The information-form augmentation introduces new constraints involving the variables used to generate the new state. It does not directly create links to unrelated state variables.

If $x_1$ contains most of the map, the resulting information matrix can be updated with constant-time complexity with respect to the dimension of $x_1$, under the assumed sparse structure. This contrasts with the corresponding covariance-form augmentation, whose cost grows linearly with the dimension of $x_1$.

The sparsity patterns and the effect of marginalization are illustrated in @part2.2:

#figure(image("../images/5/part2.2.png", width: 60%), caption: [Sparsity patterns in the information matrix. Direct measurement constraints produce a sparse structure; marginalization can introduce additional links and increase matrix density.]) <part2.2> An exactly sparse information-form SLAM solution can therefore be obtained by augmenting the state with a new robot pose at each time step and retaining the previous poses:

$ x_k = (x_(v,k)^T, x_(v,k-1)^T, dots, x_(v,1)^T, m^T)^T $

In this representation, information-matrix entries are nonzero only between poses and landmarks directly connected by measurement information. Observation updates preserve this sparse structure because each observation links the robot pose to the observed landmark.


==== The effect of marginalization

Retaining every past robot pose preserves sparsity, but it also causes the state vector to grow indefinitely. Removing old poses through marginalization is therefore desirable. However, marginalization introduces links between all variables that were connected to the eliminated states.

If all past poses are marginalized, the resulting information matrix can become dense. A compromise is to retain selected *anchoring poses*. These poses separate different regions of the trajectory and allow many other poses to be marginalized without introducing excessive density. The resulting matrix remains reasonably sparse while avoiding the need to store the complete pose history.

==== Practical limitations

Despite its attractive sparse structure, information-form SLAM has practical limitations. In particular, the state mean and covariance are often needed during operation:

- The mean is required to linearize the motion and observation models.
- The mean and covariance are required to compute validation gates for data association.
- Recovering the complete covariance can be expensive and may require cubic complexity in the number of landmarks.

The mean can often be recovered efficiently using iterative methods such as *conjugate gradients*.

#definition[Conjugate gradient method][The conjugate gradient method is an iterative algorithm for solving systems of linear equations, particularly those with large, sparse, symmetric positive-definite matrices. It is often used to recover the mean state in information-form SLAM without explicitly computing the full covariance matrix.

Respect to well-kown methods like Gauss-Seidel, this method is generally more efficient for large-scale problems.]

Efficient methods also exist for simple data-association gating. However, robust batch-validation methods may require access to the full covariance, reducing the computational advantage of the sparse representation.

#note[Sparsity of the information matrix does not automatically make every SLAM operation cheap. The cost of recovering the mean and covariance, especially for robust data association, must also be considered.]

=== Data Association

Data association is a critical problem in SLAM. Before incorporating a new observation into the map, the algorithm must determine whether it corresponds to an existing landmark or to a previously unseen one.

Incorrect associations can introduce significant errors into the map estimate and cause the localization algorithm to diverge. Since associations are generally difficult to revise after measurements have been fused, reliable data association is essential for robust SLAM.

==== Batch Validation

Traditional SLAM implementations use statistical validation gating to evaluate each observation independently. An observation is accepted when its measured position is sufficiently close to the predicted position of a landmark.

However, individual gating becomes unreliable when the robot pose is highly uncertain or the environment contains many similar landmarks.

Batch validation improves reliability by evaluating multiple associations simultaneously. Instead of considering each correspondence independently, it exploits the geometric relationships between landmarks to determine whether a group of associations is mutually compatible.

Two important methods are:

- *Joint Compatibility Branch and Bound (JCBB):* uses a tree-search strategy to find mutually compatible associations.
- *Combined Constraint Data Association (CCDA):* uses a graph-search strategy, where possible associations are represented as nodes and compatibility relationships as edges.

#figure(
  image("../images/5/part2.4.png", width: 45%),
  caption: [Combined Constraint Data Association. Nodes represent possible individual associations, while edges indicate mutual compatibility. A clique identifies a set of associations that can coexist.]
) <part2.4>

Batch validation can provide reliable data association even when the robot pose is poorly known. However, in large and complex environments, additional techniques such as multihypothesis tracking may still be necessary.

==== Appearance Signatures

Geometric information is not the only way to establish landmark correspondences. Sensors such as cameras provide additional information about shape, colour, and texture, which can be used to recognize previously observed places.

Appearance signatures are particularly useful for loop closure, helping the robot recognize that it has returned to a previously visited location.

Some approaches compare sequences of images rather than individual frames. This provides more distinctive similarity measures and reduces false matches by identifying correspondences that are uncommon in the environment.

Appearance information can therefore complement geometric validation and improve the reliability of data association.

==== Multihypothesis Data Association

When an observation can correspond to several landmarks, selecting a single association immediately can be dangerous. 

*Multihypothesis tracking (MHT)* addresses this ambiguity by maintaining multiple possible association hypotheses.

Each hypothesis produces a separate estimate, and the algorithm progressively eliminates hypotheses with low likelihood. This creates a branching structure of possible interpretations of the observations.

In SLAM, this approach is particularly relevant to loop closure. A robot can maintain several possible loop-closure hypotheses, including the possibility that no loop has actually occurred.

The main limitation is computational complexity, since maintaining multiple hypotheses requires additional map estimates. Sparsification and submap methods can help make this approach more tractable.

#note[FastSLAM also has an inherent multihypothesis structure: each particle represents a different trajectory hypothesis and maintains its own map estimate. This allows data association to be performed independently for each particle.]

=== Environment Representation

Traditional SLAM represents the environment using discrete geometric landmarks, such as points, lines, and circles. This representation works well in structured environments but becomes less suitable in complex or unstructured environments, where identifiable geometric features may be difficult to extract.

Several approaches have therefore been developed to represent environments using incomplete observations, arbitrary-shaped landmarks, three-dimensional data, and complete robot trajectories.

==== Partial Observability and Delayed Mapping

The information provided by a sensor depends on its sensing modality. For example:

- *Sonar sensors* provide range measurements but often have poor angular resolution because of their wide beams and side lobes.
- *Monocular cameras* provide bearing information but generally cannot determine the distance to a landmark from a single observation.

Consequently, a single measurement may be insufficient to determine a landmark position. The robot must observe the same feature from multiple viewpoints before obtaining a sufficiently accurate estimate.

#figure(
  image("../images/5/part2.5.png", width: 55%),
  caption: [Partial observability: multiple observations from different viewpoints are required to constrain a landmark location.]
) <part2.5>

One solution is *delayed mapping*. Instead of immediately initializing a landmark, the algorithm stores the measurements and the corresponding robot poses. Once enough observations have been collected, the landmark is initialized through a batch update.

Delayed fusion is useful beyond partial observability. Accumulating measurements before making an estimation decision allows more accurate batch processing, reduces linearization errors, and improves data association through batch validation.

Methods such as bundle adjustment and iterative smoothing can exploit the accumulated information to obtain improved estimates.

==== Nongeometric Landmarks

SLAM is not restricted to simple geometric landmarks. Arbitrary-shaped objects can also be represented by attaching a coordinate frame to a model of the object.

The shape model describes the object's geometry independently of the SLAM estimation process. When the robot observes the object, the model is aligned with the sensor measurements. The resulting estimate of the model coordinate frame, expressed relative to the robot, can then be used as an observation in an EKF-SLAM update.

#figure(
  image("../images/5/part2.6.png", width: 50%),
  caption: [SLAM with arbitrary-shaped landmarks: a shape model is aligned with sensor measurements, producing an observation of its reference frame.]
) <part2.6>

This approach separates the estimation of landmark position from the representation of its shape, allowing SLAM to work with more complex objects and richer environmental descriptions.

==== 3-D SLAM

Three-dimensional SLAM extends the mapping and localization problem beyond planar environments. Although the underlying principles are similar to those of 2-D SLAM, the problem becomes more complex because of the additional degrees of freedom in robot motion and the increased difficulty of sensor and feature modeling.

Three main approaches can be distinguished:

- *2-D SLAM with additional 3-D mapping:* the robot estimates its motion in a plane while additional sensors reconstruct vertical structures. This is suitable when the robot is constrained to planar motion.
- *Full 3-D landmark-based SLAM:* the robot pose and three-dimensional landmarks are jointly estimated, allowing full six-degree-of-freedom motion.
- *Scan-based 3-D SLAM:* the algorithm estimates a history of robot poses and aligns the corresponding three-dimensional scans to reconstruct the environment.

These approaches differ mainly in how they represent the environment and how much freedom is allowed in the robot motion model.

==== Trajectory-Oriented SLAM

Traditional SLAM estimates the robot pose together with the positions of landmarks. An alternative is to estimate the entire robot trajectory instead.

In trajectory-oriented SLAM, the state contains the current and previous robot poses. Each pose is associated with sensor measurements, such as laser scans or images, which can be aligned to reconstruct a global representation of the environment.

#figure(
  image("../images/5/part2.7.png", width: 50%),
  caption: [Trajectory-based SLAM: sensor scans acquired at different robot poses are aligned to construct a global map.]
) <part2.7>

This formulation is particularly useful when discrete geometric landmarks are difficult to identify but direct alignment of sensor measurements is reliable.

The map is no longer explicitly represented as a set of landmarks in the estimated state. Instead, it is reconstructed from the measurements associated with the estimated poses.

Several approaches follow this idea:

- *FastSLAM:* each particle represents a different trajectory hypothesis and maintains its own map.
- *Pose-aligned scan or grid methods:* sensor measurements are aligned using the estimated robot poses.
- *Consistent Pose Estimation (CPE):* poses are connected through a graphical network rather than maintained in a single joint state vector.
- *Sparse information-form SLAM:* exploits sparse estimation techniques to represent the trajectory efficiently.

Despite its advantages, trajectory-oriented SLAM has an important limitation: the state and the amount of stored measurement data grow over time. For long-term applications, it is therefore necessary to compress or combine accumulated data into a more compact map representation.

==== Embedded Auxiliary Information

Trajectory-based SLAM also makes it possible to associate additional spatial information with each robot pose.

Besides sensor measurements used for mapping, the system can store environmental properties such as temperature, humidity, soil salinity, or terrain characteristics. This information can support mapping, data association, path planning, and other robotic tasks.

DenseSLAM extends this idea to traditional landmark-based SLAM. Auxiliary information is stored in a dense representation, such as an occupancy grid, whose spatial relationship with the environment is maintained using the landmarks in the SLAM map.

As the landmark estimates evolve, the associated grid regions are adjusted accordingly. This allows dense environmental information to remain spatially consistent with the estimated map.

==== Dynamic Environments

Real environments are not completely static. People, vehicles, and movable objects can change position, while temporary structures may disappear or be relocated.

A SLAM algorithm must distinguish between stationary landmarks and dynamic objects. Treating a moving object as a permanent landmark can introduce errors into the map and compromise localization.

Two main strategies are used:

- *Detection and removal:* dynamic objects are identified and excluded from sensor measurements before they are incorporated into the SLAM map. Obsolete landmarks can also be removed to maintain an up-to-date representation of the environment.
- *Explicit tracking:* moving objects are included in an additional state representation and tracked using motion models.

Explicitly estimating both stationary and moving objects increases computational complexity. A practical alternative is to perform the stationary SLAM update first and then track dynamic objects separately.

#note[The past decade, in particular, has seen substantial progress in our understanding of the SLAM
problem and in the development of efficient, consistent, and robust SLAM algorithms. ]

=== Conclusions and Future Directions

SLAM has made substantial progress in computational efficiency, estimation consistency, data association, and environment representation. Its standard state-space formulation is now well understood, while alternative approaches based on information form, delayed fusion, appearance signatures, and trajectory estimation continue to expand its capabilities.

The main computational improvements exploit the particular structure of the SLAM problem. Motion directly affects the robot pose, whereas each observation involves only a robot-landmark pair. By exploiting this structure, state augmentation reduces the computational cost of EKF covariance prediction from cubic to linear growth in the number of landmarks. Partitioned updates further reduce the cost of measurement processing by restricting frequent observations to local regions or submaps, while global corrections are performed less frequently.

Information-form SLAM provides another way to improve computational efficiency by exploiting sparse constraints between poses and landmarks. However, marginalization can introduce additional connections between states, making the information matrix dense. Anchoring poses helps preserve sparsity, although recovering the mean and covariance remains an important computational challenge.

Beyond computational efficiency, robust SLAM also depends on reliable data association and suitable environment representations. Batch validation, appearance signatures, and multihypothesis methods improve the ability to recognize previously observed landmarks and close loops. Delayed mapping addresses partial observability by accumulating measurements before initializing landmarks, while trajectory-based and nongeometric approaches extend SLAM to environments where conventional geometric features are insufficient. Additional challenges arise in three-dimensional and dynamic environments, where the system must represent complex structures and distinguish stationary landmarks from moving objects.

Despite this progress, several directions remain particularly important:

- *Large-scale mapping:* developing algorithms capable of handling extensive and increasingly unstructured environments.
- *Improved estimation:* combining delayed data fusion, batch association, and iterative smoothing to increase accuracy and robustness.
- *Alternative representations:* exploiting appearance-based and trajectory-oriented methods when reliable geometric landmarks are unavailable.
- *Distributed mapping:* extending information-form SLAM to multiple robots and sensor networks.
- *Dynamic environments:* improving the representation and tracking of both stationary and moving objects.

The ultimate challenge is to demonstrate reliable autonomous mapping and localization in large real-world environments where GPS is unavailable or unreliable, including forests, underwater environments, entire cities, and planetary surfaces.

#note[
SLAM is now a well-established theoretical framework, but achieving robust, efficient, and scalable implementations in complex real-world environments remains an open challenge.
]

== Graph-Based SLAM

SLAM enables autonomous robots to operate in unknown environments without relying on external positioning systems, such as GNSS.

SLAM algorithms can be classified into two main categories: *filtering* and *smoothing* approaches.

*Filtering* approaches formulate SLAM as an incremental state estimation problem. The system state consists of the current robot pose and the map, which are continuously updated as new sensor measurements become available.

Common techniques include:
- Kalman Filters (KF) and Extended Kalman Filters (EKF).
- Particle Filters.
- Information Filters.

These methods are referred to as *online SLAM* because they incrementally estimate the current state without explicitly optimizing the entire robot trajectory.

*Smoothing(full SLAM)* approaches estimate the complete robot trajectory using the full set of available measurements.

Unlike filtering methods, they can revise previous pose estimates when new information becomes available. The problem is typically formulated as a nonlinear least-squares optimization.

These methods are referred to as *full SLAM* because they consider the entire robot trajectory rather than only its current state.

@part3.1 shows four types of robots using SLAM technology: autonomous cars, industrial mobile manipulation robots, agricultural robots, and exploration robots. Image (a) shows an instrumented car that uses maps to localize itself in traffic. Image (b) depicts a mobile manipulation robot that uses accurate position estimates and does not require induction lines on factory floors. The robot in image (c) uses SLAM technology to accurately estimate the positions of the plants on the field in a precision agriculture setting. Image (d) shows a robot that uses SLAM technology to

#figure(
  image("../images/5/part3.1.png", width: 100%)
) <part3.1>

=== Introduction

*Graph-Based SLAM* represents the SLAM problem using a graph whose structure encodes the robot poses and the constraints provided by sensor measurements.

The graph consists of two fundamental elements:

- *Nodes:* represent robot poses or landmarks.
- *Edges:* represent sensor measurements that constrain the relative configuration of connected nodes.

Since sensor measurements are affected by noise, the constraints encoded by different edges may be inconsistent with one another.

The objective is to find the configuration of all nodes that is maximally consistent with the available measurements. This is achieved by solving an optimization problem, typically formulated as a nonlinear least-squares minimization.

#note[
  The graph-based formulation transforms SLAM into an optimization problem in which the robot poses are the variables to estimate and sensor measurements provide the constraints.
]

Graph-Based SLAM has become a widely adopted approach thanks to advances in optimization algorithms and sparse linear algebra, which allow large optimization problems to be solved efficiently.

Its main advantages include:
- High estimation accuracy through joint trajectory optimization.
- The possibility of incorporating new constraints and revising previous estimates.
- Efficient handling of large-scale environments by exploiting sparse matrix structures.

SLAM is employed in several robotic applications, including:
- Autonomous vehicles.
- Industrial and logistics robots.
- Agricultural robots.
- Autonomous exploration robots.

Its main purpose is to enable accurate navigation and mapping in environments where external positioning systems are unavailable or unreliable.

#table(
  columns: (1fr, 2fr),
  stroke:none,
  table.hline(stroke: 1pt + palettes.light.def),
  [*Concept*], [*Description*],
  table.hline(stroke: 1pt + palettes.light.def),
  [SLAM], [Simultaneous estimation of robot pose and environment map.],
  [Filtering], [Incremental estimation of the current state.],
  [Smoothing], [Joint estimation of the complete robot trajectory.],
  [Graph-Based SLAM], [Graph representation of poses and sensor constraints.],
  [Nodes], [Robot poses or landmarks.],
  [Edges], [Relative measurements and constraints.],
  [Optimization], [Search for the most consistent graph configuration.],
  [Sparse linear algebra], [Efficient solution of large-scale optimization problems.],
  table.hline(stroke: 1pt + palettes.light.def)

)

@part3.2 illustrates 2D and 3D maps estimated by the SLAM algorithm
#figure(
  image("../images/5/part3.2.png", width: 100%),
  caption: [ (a) A 3D map of the Stanford parking garage acquired with an instrumented car (bottom), and the corresponding satellite view (top). This map has been subsequently used to realize an autonomous parking behavior. (b) Point cloud map acquired at the university of Freiburg (courtesy of Kai. M. Wurm) and relative satellite image. (c) Occupancy grid map acquired at the hospital of Freiburg. Top: a bird’s eye view of the area, bottom: the occupancy grid representation. The gray areas represent unobserved regions, the white part represents traversable space while the black points indicate occupied regions.]
) <part3.2>


=== Probabilistic Formulation of SLAM 
Solving the SLAM problem consists of estimating the robot trajectory and the map of the environment as the robot moves in it. 

#note[Due to the inherent noise in the sensor measurements, a SLAM problem is usually described by means of probabilistic tools.]

The robot is assumed to move in an unknown environment, along a trajectory described by the sequence of random variables:
$ bold(x)_(1:T) = { bold(x)_1,dots,bold(x)_T }. $

While moving, it acquires a sequence of odometry measurements:
$ bold(u)_(1:T) = { bold(u)_1,dots,bold(u)_T } $
and perceptions of the environment:
$ bold(z)_(1:T) = { bold(z)_1,dots,bold(z)_T } $

Solving the full SLAM problem consists of estimating the posterior probability of the robot’s trajectory 
$bold(x)_(1:T)$ and the map $bold(m)$ of the environment given all the measurements plus an initial 
position $bold(x)_0$:
$
p(bold(x)_(1:T), bold(m) | bold(z)_(1:T), bold(u)_(1:T), bold(x)_0) 
$

The initial position $bold(x)_0$ defines the position of the map and can be chosen arbitrarily. 
For the convenience of notation, in the remainder of this document, we will omit 
$bold(x)_0$. 

The poses $bold(x)_(1:T)$ and the odometry $bold(u)_(1:T)$ are usually represented as 2D or 3D 
transformations in SO(2) or in SO(3), while the map can be represented in different 
ways. 

Maps can be parametrized as a set of spatially located landmarks, by dense representations like occupancy grids, by surface maps, or by raw sensor measurements. The choice of a particular map representation depends on the sensors used, the characteristics of the environment, and the estimation algorithm:
- Landmark maps are often preferred for environments where locally distinguishable features can be identified and when (monocular) cameras are used.

- In contrast, dense representations are usually used in conjunction with range sensors. 

@part3.2 illustrates three typical dense map representations for 3D and 2D: 
- Multilevel surface maps
- Point clouds
- Occupancy grids. 

@part3.3 shows a typical 2D landmark-based map:

#figure(
  image("../images/5/part3.3.png", width: 100%),
  caption: [Landmark based maps acquired at the German Aerospace Center. In this setup the 
landmarks consist in white circles painted on the ground that are detected by the robot through vision, as shown in the left image. The right image illustrates the trajectory of the robot and the estimated positions of the landmarks. These images are courtesy of Udo Frese and Christoph Hertzberg]
) <part3.3>

Estimating the posterior given involves operating in high-dimensional state spaces. This high dimensionality would result in intractable solutions if the SLAM problem did not have a well-defined structure. This structure arises from certain and commonly done assumptions, namely the *static world assumption* and the *Markov assumption*. 

A convenient way to describe this structure is via the *dynamic Bayesian network (DBN)* depicted in @part3.4. 

#definition[Bayesian Network][A Bayesian network is a graphical model that describes a stochastic process as a directed graph. The graph has one node for each random variable in the process, and a directed edge (or arrow) between two nodes models a conditional dependence between them.]
#definition[Dynamic Bayesian Network][A dynamic Bayesian network (DBN) is a Bayesian network that describes a stochastic process evolving over time. It consists of a sequence of random variables, each representing the state of the system at a specific time step. The DBN captures the temporal dependencies between these variables, allowing for probabilistic reasoning about the evolution of the system over time.]
#figure(
  image("../images/5/part3.4.png", width: 60%),
  caption: [ Dynamic Bayesian Network of the SLAM process]
) <part3.4>
In  @part3.4 one can distinguish blue/gray nodes indicating the observed variables (here $bold(z)_{1:T}$ and $bold(u)_{1:T}$ ) and white nodes which are the hidden variables. 

The hidden variables $bold(x)_{1:T}$ and $bold(m)$ model the robot’s trajectory and the map of the environment. 

The connectivity of the DBN follows a recurrent pattern characterized by the state-transition model and the observation model.

The transition model
$ p(bold(x)_t | bold(x)_(t-1), bold(u)_t) $
is represented by the two incoming edges to $bold(x)_t$. It gives the probability that the robot is in state $bold(x)_t$ at time $t$, given that it was in state $bold(x)_(t-1)$ at time $t$-1 and acquired the odometry measurement $bold(u)_t$.

The observation model
$ p(bold(z)_t | bold(x)_t, bold(m)) $
represents the likelihood of obtaining observation $bold(z)_t$ when the robot is at pose $bold(x)_t$ in the static map $bold(m)$.

#note[The exteroceptive observation $bold(z)_t$ therefore depends only on the current robot pose and the map.]

Expressing SLAM as a DBN _highlights its temporal structure_, making this formalism particularly suitable for filtering methods used to solve the SLAM problem.

An alternative representation is the so-called *graph-based* or *network-based* formulation, which _highlights the underlying spatial structure_. 

In graph-based SLAM, the nodes in the graph represent the poses of the robot. Spatial constraints between poses, obtained from odometry measurements $bold(u)_t$ or observations $bold(z)_t$, are encoded in the edges between the nodes.

A pose graph can be regarded as a special case of a factor graph. 

#definition[Factor Graph][A factor graph is a bipartite graph that represents the factorization of a function. It consists of variable nodes, which represent the variables of the function, and factor nodes, which represent the factors or constraints that relate the variables. Edges connect variable nodes to factor nodes, indicating which variables are involved in each factor.
The variables are the nodes of the graph, while the factors encode the likelihood of a relative measurement associated with an edge. ]

Graph-based SLAM algorithms construct this graph from the raw sensor measurements:
- Each node represents a robot pose and a measurement acquired at that pose. 
- Each edge represents a spatial constraint relating two robot poses.
- Each edge is associated with a constraint, which is a probability distribution over the relative transformation between the poses. 
- The relative transformation is either obtained from odometry measurements between consecutive robot poses or by aligning observations acquired at two distinct locations.

Once the graph has been constructed, the objective is to find the configuration of the nodes that best satisfies all constraints. Thus, graph-based SLAM is divided into two tasks:
- Constructing the graph from the raw measurements, known as the _front-end_;
- Finding the most likely node configuration given the graph edges, known as the _back-end_ or graph optimization.

The front-end is strongly dependent on the sensors used. The back-end instead operates on an abstract representation of the data in the form of the SLAM graph and is therefore sensor-agnostic. 

#note[In this section, we describe an easy-to-implement but efficient back-end for graph-based SLAM. 

@part3.5 depicts an uncorrected pose graph and the corresponding corrected one:

#figure(
  image("../images/5/part3.5.png", width: 80%),
  caption: [ Pose-graph corresponding to a data-set recorded at MIT Killian Court (courtesy of Mike Bosse and John Leonard) (left) and after (right) optimization. The maps are obtained by rendering the laser scans according to the robot positions in the graph
]
) <part3.5>]

===  Graph-Based SLAM

A graph-based SLAM approach constructs a more abstract estimation problem by abstracting the raw sensor measurements. These raw measurements are replaced by the edges in the graph, which can then be seen as “virtual measurements”. 

More specifically, each arc between two nodes represents a probability distribution over the relative positions of the two configurations, conditioned on their mutual measurements.

In general, the observation model $p(z_t | x_t,m_t)$ is multi-modal and therefore the Gaussian assumption does not hold. This means that a single observation $z_t$
might result in multiple potential edges connecting different poses in the graph.
Thus, the graph connectivity itself might need to be described as a probability distribution. 

Directly dealing with this multi-modality in the estimation process leads to a combinatorial explosion of the complexity. As a result, most practical approaches restrict the estimate to the most likely topology. 

Thus, one needs to determine the most likely constraint resulting from an observation. This decision depends on the probability distribution over the robot poses. 

#remark[This problem is known as data association and is usually addressed by the SLAM front-end.]

To compute the correct data-association, a front-end usually requires a consistent estimate of the conditional prior over the robot trajectory $ p(x_(1:T) | z_(1:T), u_(1:T)) $

This requires interleaving the execution of the front-end and of the back-end while the robot explores the environment. Therefore, the accuracy and the efficiency of the back-end is crucial when designing a solid SLAM system.

#note[We will not describe sophisticated approaches to the data association problem. 

Such methods tackle association by means of spectral clustering, joint compatibility branch and bound  or backtracking. We rather assume that the given front-end provides consistent estimates.]

#definition[Spectral clustering][Spectral clustering is a technique that uses the eigenvalues and eigenvectors of a similarity matrix to partition data points into clusters. It is particularly effective for identifying complex cluster structures in high-dimensional spaces.]

If the observations are affected by Gaussian noise and the data association is known, a graph-based mapping algorithm aims to compute a Gaussian approximation of the posterior over the robot trajectory. 

This involves computing the mean of this Gaussian as this node configuration maximizes the likelihood of the observations.

#note[Once the mean is known, the information matrix of the Gaussian can be obtained. In the following, we will characterize the task of finding
this maximum as a constraint optimization problem.

@part3.6 illustrates some of the notation that will be used in the following.
#figure(
  image("../images/5/part3.6.png", width: 55%),
  caption: [A pose-graph representation of a SLAM process. Every node in the graph corresponds to a robot pose. Nearby poses are connected by edges that model spatial constraints between robot poses arising from measurements. Edges $bold(e)_(t−1" "t)$ between consecutive poses model odometry measurements, while the other edges represent spatial constraints arising from multiple observations of the same part of the environment]
) <part3.6>
]


Let $ x = (x_1, ..., x_T)^T $ be a vector of parameters, where $x_i$ describes the pose of node $i$. 

Let $ z_(i j) $ and $ Omega_(i j) $ be, respectively, the mean and the
information matrix of a virtual measurement between node $i$ and node $j$. 

This virtual measurement is a transformation that makes the observations acquired at node $i$ maximally overlap with the observations acquired at node $j$. 

Let $ hat(z)_(i j)(x_i, x_j) $ be the prediction of a virtual measurement given the poses $x_i$ and $x_j$. Usually, this prediction is the relative transformation between the two nodes. The log-likelihood $l_(i j)$ of a measurement $z_(i j)$ is
therefore

$ l_(i j) prop
  (z_(i j) - hat(z)_(i j)(x_i, x_j))^T
  Omega_(i j)
  (z_(i j) - hat(z)_(i j)(x_i, x_j)).
$

Let $ bold(e)(x_i, x_j, z_(i j)) $ be a function that computes the difference between the predicted observation $hat(z)_(i j)$ and the real observation $z_(i j)$ acquired by the robot. For simplicity, the indices of the measurement are included in the name of the error function:

$ e_(i j)(x_i, x_j) = z_(i j) - hat(z)_(i j)(x_i, x_j). $

@part3.7 illustrates the functions and the quantities that play a role in defining an edge of the graph:

#figure(
  image("../images/5/part3.7.png", width: 70%),
  caption: [Aspects of an edge connecting vertex $x_i$ and vertex $x_j$. This edge originates from the measurement $z_(i j)$. From the relative position of the two nodes, it is possible to compute the expected measurement $hat(z)_(i j)$, which represents $x_j$ seen in the frame of $x_i$. The error $e_(i j)(x_i, x_j)$ depends on the displacement between the expected and the real measurement. An edge is fully characterized by its error function $e_(i j)(x_i, x_j)$ and by the information matrix $Omega_(i j)$ of the measurement, which accounts for its uncertainty.]
) <part3.7>
Let $C$ be the set of pairs of indices for which a constraint
(observation) $z$ exists. The goal of a maximum likelihood approach is to find the configuration of the nodes $x^*$ that minimize the negative log likelihood
$F(x)$ over all the observations

$ F(x) =
  sum_(<i,j> in C)
  e_"ij"^T Omega_"ij" e_"ij".
$

thus, it seeks to solve the following equation:

$ x^* = arg min_x F(x). $

#note[We will describe an approach to solve $bold(x)^*$ and to compute a Gaussian approximation of the posterior over the robot trajectory.
Whereas the proposed approach utilizes standard optimization methods, like the Gauss-Newton or the Levenberg-Marquardt algorithms, it is efficient because it effectively exploits the structure of the problem.
 We first describe a direct implementation of traditional non-linear least-squares optimization. 
 
 Subsequently, we introduce a workaround that allows dealing with the singularities in the representation of the robot poses elegantly.]

==== Error Minimization via Iterative Local Linearizations

If a good initial guess $hat(x)$ of the robot's poses is known, the optimization problem can be solved using iterative methods such as *Gauss-Newton* or *Levenberg-Marquardt*.

The main idea is to approximate the nonlinear error function through a first-order Taylor expansion around the current estimate:

$ e_"ij" (hat(x) + Delta x) approx e_"ij" + J_"ij" Delta x $

where:
- $e_"ij"$ is the error evaluated at the current estimate.
- $J_"ij"$ is the Jacobian of the error function.
- $Delta x$ represents the increments applied to the robot poses.

This approximation transforms the original nonlinear optimization problem into a quadratic one:

$ F(hat(x) + Delta x) approx c + 2b^T Delta x + Delta x^T Omega Delta x $

The minimum is obtained by solving the linear system:

$ Omega Delta x^* = -b $

Here, $Omega$ is the *information matrix* (also known as the approximated Hessian), while $b$ is the coefficient vector.

The solution is used to update the current estimate:

$ x^* = hat(x) + Delta x^* $

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Gauss-Newton algorithm for graph-based SLAM.],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *Algorithm:* Gauss-Newton (Current estimate $hat(bold(x))$)
      + $quad$ *Repeat until convergence:*
      + $quad$ Linearize the error functions around the current estimate:
          $ e_(i j)(hat(bold(x)) + Delta bold(x)) approx e_(i j) + J_(i j) Delta bold(x) $
      + $quad$ Solve the resulting linear system:
          $ Omega Delta bold(x)^* = -bold(b) $
      + $quad$ Update the robot poses:
          $ bold(x)^* = hat(bold(x)) + Delta bold(x)^* $
      + $quad$ *Return:* optimized robot poses $bold(x)^*$.
    ]
  ]
]

#note[A limitation of this approach is that it assumes the parameter space is Euclidean. 

However, robot poses include rotations, which belong to non-Euclidean spaces. Directly updating these parameters can therefore produce invalid or suboptimal solutions.]

==== Considerations About the Structure of the Linearized System

The linear system has a particular structure that comes from the connectivity of the pose graph.

Each constraint connects only two nodes, $i$ and $j$. Consequently, its Jacobian and its contribution to the information matrix involve only the variables associated with those two poses.

This produces a *sparse information matrix*: most of its elements are zero.

This sparsity is extremely important because it allows SLAM algorithms to solve large optimization problems efficiently without processing unnecessary zero elements.

Some important considerations are:

- The information matrix is symmetric and positive semi-definite.
- Each edge contributes only to the blocks associated with its two connected nodes.
- The matrix can be pre-allocated and updated by iterating over the graph edges.
- Since the matrix is symmetric, it is sufficient to store its upper triangular part.

An additional issue is that the entire pose graph can be translated and rotated without changing the relative measurements between nodes. Therefore, the optimization problem has no unique global reference frame.

To remove this ambiguity, one node is conventionally fixed (usually the first node), defining the reference frame of the map.

#remark[This operation means fixing the pose of that node, so it is not changed by the optimizer. For example, if the first node is set to $(0, 0, 0)$ in 2D, the estimated poses of all the other nodes are expressed relative to it.

There are two related reasons for using a fixed node:

- *Gauge freedom*: without an anchor, infinitely many solutions exist because the same map can be rigidly translated and/or rotated into any other location.
- *Rank deficiency*: the information matrix may therefore be singular, since there is no information that distinguishes the global translation and rotation of the entire graph.

Fixing one node anchors the coordinate frame and removes the gauge freedom, allowing the linear system to be solved uniquely (up to numerical precision). It is important that the anchor pose is not considered variable; otherwise, the ambiguity would remain. The usual choice is the first node, but any node with sufficiently reliable measurements can be used.]

*Solving the linear system*

The main computational cost of batch graph-based SLAM comes from solving:

$ Omega Delta x = -b $

Two main families of methods are used:

- *Iterative methods*: progressively approximate the solution, often using preconditioned conjugate gradients (PCG).
- *Direct methods*: compute the solution using matrix factorizations, such as Cholesky or QR decomposition.

#definition[Preconditioner.][A preconditioner is a matrix that is used to improve the numerical properties of a linear system, making it easier to solve.]

#definition[Conjugate Gradient (CG) method][The Conjugate Gradient (CG) method is an iterative algorithm for solving systems of linear equations with a symmetric positive-definite matrix. It is particularly effective for large, sparse systems, as it converges to the solution in a finite number of steps equal to the size of the matrix. The method generates a sequence of search directions that are conjugate to each other, allowing for efficient minimization of the quadratic form associated with the system.]

#definition[Preconditioned Conjugate Gradient (PCG)][The Preconditioned Conjugate Gradient (PCG) method is an iterative algorithm for solving large, sparse linear systems of equations. It improves the convergence rate of the standard conjugate gradient method by applying a preconditioner that transforms the original system into a more favorable form. The preconditioner is chosen to approximate the inverse of the coefficient matrix, reducing the condition number and accelerating convergence.]

#note[For sparse direct solvers, the ordering of variables is important because it affects the number of additional non-zero elements introduced during factorization (*fill-in*). A good ordering reduces memory requirements and computational cost.]

#note[Since the graph connectivity does not change during the optimization iterations, the variable ordering can generally be computed only once.]


==== Least Squares on a Manifold

The previous optimization approach assumes that all parameters belong to a Euclidean space. However, robot poses contain both translations and rotations:

- Translations belong to a Euclidean space.
- Rotations belong to non-Euclidean spaces, such as $"SO"(2)$ and $"SO"(3)$.

This creates a problem when optimizing rotations.

#example[Rotations are often represented using rotation matrices or quaternions. These representations are over-parametrized, meaning that their components must satisfy additional constraints. Directly applying the standard additive update can violate these constraints and produce invalid rotations.]

One solution is to use minimal rotation representations, but these can introduce singularities.

An alternative is to perform optimization locally on a manifold.

A manifold is a mathematical space that can be approximated as Euclidean in a sufficiently small neighborhood, even if its global structure is non-Euclidean.

The key idea is to introduce the operator $plus.square$, which maps a small Euclidean increment into the original pose representation:

$ x = hat(x) plus.square Delta x $

Instead of directly adding increments to the pose parameters, the optimization computes them in a local Euclidean approximation and then maps them back onto the manifold.

The corresponding update rule becomes:

$ x^* = hat(x) plus.square Delta x^* $

The error functions are linearized using these local increments, and the resulting optimization problem still has the same sparse structure as the standard Gauss-Newton formulation.

#note[*Take away:* 

Manifold-based optimization allows SLAM to optimize translations and rotations correctly while respecting the mathematical constraints of rotation representations. It preserves the efficiency of sparse least-squares optimization while avoiding invalid pose updates.]

=== Dealing with Outliers

The pose-graph optimization described in the previous sections assumes that all edges represent correct measurements, although they may be affected by noise. In real-world scenarios, however, this assumption does not always hold because incorrect data associations can introduce wrong constraints, commonly referred to as *outliers*. Conversely, correct measurements are called *inliers*.

A common assumption behind outlier rejection techniques is that inliers tend to agree towards a common solution, whereas outliers do not. This principle is exploited by consensus-based methods such as RANSAC.

In pose-graph optimization, the standard quadratic error function can be problematic because it gives a disproportionately large weight to measurements with large errors. Consequently, even a small number of outliers can significantly affect the final solution.

However, large errors do not necessarily indicate outliers. They can also occur when the initial estimate is far from the optimal solution.

==== Robust cost functions

A common solution is to replace the standard quadratic cost function with a *robust cost function*, which grows more slowly than a quadratic function as the error increases.

Instead of minimizing the sum of squared errors, we minimize a transformed error:

$ F(x) = sum_(<i,j> in C) rho(u_"ij"(x)) $

where $rho(·)$ is the robust cost function and $u_"ij"(x)$ represents the magnitude of the measurement error.

The main purpose of this function is to reduce the influence of measurements with large errors, making the optimization less sensitive to outliers.

==== Iteratively Reweighted Least Squares (IRLS)

An important technique for implementing robust cost functions is *Iteratively Reweighted Least Squares (IRLS)*.

The idea is to associate each measurement with a scaling factor that depends on its current error. This factor modifies the corresponding information matrix, effectively changing the weight assigned to that measurement.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Iteratively Reweighted Least Squares (IRLS) algorithm.],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *Algorithm:* Iteratively Reweighted Least Squares (IRLS)
      + $quad$ *Repeat until convergence:*
      + $quad$ Evaluate the error of each constraint.
      + $quad$ Compute a scaling factor from the robust cost function.
      + $quad$ Reweight the information matrices using the computed scaling factors.
      + $quad$ Perform standard least-squares optimization with the modified weights.
      + $quad$ *Return:* the optimized solution less affected by outliers.
    ]
  ]
]

#remark[As the optimization progresses, the weights stabilize, allowing the algorithm to converge towards a solution that is less affected by outliers.]

@part3.9 illustrates some of the most common cost function used in robotics and computer vision.

#figure(
  image("../images/5/part3.9.png", width: 50%),
  caption: [Commonly used robust kernel functions. The  kernel threshold is set to 1 in all cases]
) <part3.9>

==== Recovering the solution uncertainty

Robust cost functions also affect the information matrix $Omega$, potentially biasing the estimated uncertainty of the solution.

To obtain a more reliable uncertainty estimate, after convergence the information matrix should be recomputed considering only inliers and disabling the robust cost function.

#note[*Key takeaway:* 

Robust cost functions make graph-based SLAM more resistant to incorrect measurements by reducing the influence of outliers. 

IRLS achieves this by iteratively reweighting constraints while retaining the standard least-squares optimization framework.]


=== Practical Applications

We will se practical applications of graph-based SLAM, first in 2D mapping and then in 3D, highlighting the advantages of manifold representations.

==== 2D Mapping

The proposed algorithm is evaluated using data recorded by a mobile robot equipped with a laser range finder at the Intel Research Laboratory in Seattle. 

The dataset contains:
- Odometry measurements describing the relative transformations between consecutive robot poses.
- 2D laser range measurements describing the surrounding environment.
The pose graph is constructed according to the following procedure:
*Algorithm overview*
#set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 15pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
  + *Algorithm:* Pose graph construction
  + $quad$ *Node creation:* A new vertex is added whenever the robot moves more than 0.5 m or rotates more than 0.5°. Each node stores the corresponding laser observation.

  + $quad$ *Odometry constraints:* The current laser scan is matched with the previously acquired scan using a scan-matching algorithm. The resulting relative transformation improves the odometry estimate and is added as an edge to the graph.

  + $quad$ *Loop closure detection:* When the robot revisits a previously explored area, the current scan is matched against past observations. If a match is successful, a new edge is added, representing the relative transformation that best aligns the two scans.

    Matching against every previous scan would be inefficient and error-prone. Instead, the algorithm uses the current estimate of the robot pose and its uncertainty to select candidate nodes. In particular, it considers past poses whose $3 sigma$ marginal covariance regions contain the current robot pose.

  + $quad$ *Graph optimization:* Whenever a loop closure is detected, the entire pose graph is optimized to obtain a globally consistent trajectory and map.]

*Experimental results*

At the end of the experiment, the graph contains 1802 nodes and 3546 edges. Despite its size, the optimization takes approximately 100 ms on a standard laptop equipped with an Intel Core2 processor at 2.4 GHz.

Since the robot moves at approximately 1 m/s, optimization is sufficiently fast to be performed after every new node rather than only when a loop closure is detected.

The optimization significantly improves the consistency of the trajectory and the resulting map. The uncertainty of the robot poses can also be represented through covariance ellipses: smaller ellipses indicate more accurately localized poses.

@part3.10 shows the effect of the optimization process on the trajectory, while @part3.11 illustrates the uncertainty 
ellipses.

#figure(
  image("../images/5/part3.10.png", width: 75%),
  caption: [ Intel research lab. Left: unoptimized pose graph overlayed on top of the resulting map. Right: the optimized pose graph and the resulting consistent map]
) <part3.10>

#figure(
  image("../images/5/part3.11.png", width: 45%),
  caption: [Pose uncertainty estimate for a real-world data set]
) <part3.11>


In this 2D case, poses belong to $"SO"(2)$ and do not require an over-parametrized representation. Therefore, manifold optimization does not provide a particular advantage over the standard formulation.

==== Extension to 3D

Extending the same SLAM approach to 3D is relatively straightforward. The main changes concern the sensor processing and the representation of the poses.

Instead of matching 2D laser scans, the algorithm operates on 3D point clouds:
- *Scan matching:* The ICP (Iterative Closest Point) algorithm is used to align consecutive point clouds.
- *Loop closure detection:* The approach proposed by Steder et al. is used to identify previously visited areas.
- *Pose representation:* Each node and constraint belongs to $"SO"(3)$.

A 3D pose requires six parameters: three for translation and three for rotation.

A minimal representation can use a translation vector and three Euler angles. However, this representation is subject to singularities. To avoid them, rotations can instead be represented using an over-parametrized representation, such as quaternions.

This leads to the use of the robustified manifold version of the Gauss-Newton algorithm

#block(
  width: 100%,
  inset: 10pt,
  stroke: 0.5pt,
  radius: 3pt,
)[
  #align(left)[
    + *Algorithm:* Robustified manifold optimization
      
      The algorithm combines the two ideas introduced previously:
      - *Manifold optimization*, which ensures that pose updates respect the constraints of the rotation representation.
      - *Robust optimization*, which reduces the influence of incorrect measurements through iterative reweighting.
    + $quad$ *Repeat until convergence:*
    + $quad quad$ Compute the local Jacobians associated with the manifold representation.
    + $quad quad$ Evaluate the error of each constraint and compute its robust scaling factor.
    + $quad quad$ Build the sparse linear system using the reweighted constraints and the manifold Jacobians.
    + $quad quad$ Fix the first node and solve the linear system.
    + $quad quad$ Update every pose using the manifold operator.
  ]
]

#note[Although Robustified Manifold Optimization has the same computational complexity as Pose Graph Optimization, it provides substantially better convergence properties, particularly in 3D environments.]

=== Further Reading

SLAM has been an important research topic in robotics for more than two decades, leading to the development of numerous approaches. This subsection reviews the main developments in graph-based SLAM, focusing on optimization methods, graph construction, and complete SLAM systems.

==== Development of Graph-Based SLAM

Lu and Milios were among the first to introduce global map refinement through the optimization of a system of constraints. Their approach used nonlinear least-squares optimization to find a configuration of poses that minimizes the overall error in the graph.

However, their original formulation used a Euclidean representation of poses and did not explicitly address the efficient solution of sparse linear systems. Consequently, implementations based on dense solvers suffered from significant computational costs.

Their system relied on ICP for constructing the graph but had difficulties detecting large loop closures.

Later, Gutmann and Konolige proposed an improved graph construction method based on correlative search for loop closure detection. Their approach also reduced the computational cost of the back-end by triggering optimization only when a significant loop closure was detected.

==== Main Pose-Graph Optimization Approaches

Over time, several techniques have been developed to minimize the error in pose graphs. They can be broadly classified according to how they update the robot poses.

*1. Nonlinear relaxation*

Relaxation methods iteratively move individual nodes towards positions that better satisfy the constraints with their neighboring nodes.

They are relatively simple to implement and robust, but generally suffer from slow convergence.

An important improvement was introduced by Frese et al. through *Multi-Level Relaxation (MLR)*. This method performs optimization at different resolutions, improving convergence speed by first solving a coarser version of the problem and then refining the solution.

*2. Gradient descent methods*

Gradient-based approaches compute an update for all poses at each iteration, moving the system in a direction that reduces the overall error.

A variation is *Stochastic Gradient Descent*, which optimizes only a subset of constraints, or even a single constraint, at each iteration.

Olson et al. proposed an efficient sequential parametrization of the poses that allows updates to be performed in logarithmic time.

Grisetti et al. subsequently extended this approach using a tree parametrization of the graph. By exploiting a spanning tree, each constraint update can affect a larger portion of the trajectory, improving convergence speed.

*3. Nonlinear Least Squares (NLS)*

Nonlinear least-squares approaches are among the most widely used techniques in modern graph-based SLAM because they generally provide faster convergence than other iterative methods.

They are based on the Gauss-Newton formulation introduced earlier and mainly differ in:
- The parametrization of the pose graph.
- The method used to solve the sparse linear system.

An important development was introduced by Dellaert and Kaess, who exploited sparse matrix factorizations to solve the linearized optimization problem efficiently.

Subsequently, several systems extended these ideas to support online optimization and more general least-squares problems.

==== Sparse Optimization Frameworks

Several frameworks have been developed to make graph optimization more efficient and flexible.

- *iSAM:* Proposed by Kaess et al., it extends sparse optimization to online SLAM. It exploits partial variable reorderings to efficiently update the sparse factorization as new measurements are added.

- *iSAM 2.0:* An evolution of iSAM that introduces a dedicated strategy for incrementally solving the linear system, improving the efficiency of online optimization.

- *g2o:* Developed by Kuemmerle et al., it is a general C++ framework for optimizing sparse least-squares problems, including pose graphs. An important characteristic is the separation between graph representation, optimization algorithms and the computation of initial estimates.

- *Ceres Solver:* Google's optimization framework supports nonlinear least-squares problems and automatic differentiation, allowing Jacobian matrices to be computed automatically.

These frameworks provide the computational foundations used by many modern SLAM systems.

==== Hierarchical Optimization

For very large environments, solving the entire pose graph simultaneously can become computationally expensive.

Hierarchical approaches address this problem using a divide-and-conquer strategy:
1. The original problem is divided into smaller subproblems.
2. Each subproblem is independently optimized to produce a local map.
3. The relationships between local maps are used to construct a smaller global optimization problem.
4. The global solution aligns the local maps into a consistent representation of the environment.

Ni et al. and Grisetti et al. proposed different hierarchical approaches.

Their methods differ in how they represent the relationships between subproblems and how they solve the resulting global optimization. Some approaches are specifically designed for pose graphs, while others support more general optimization problems.

==== SLAM Front-Ends and Back-Ends

An important distinction in graph-based SLAM is between the front-end and the back-end.

- *Front-end:* Processes sensor measurements and extracts the constraints used to construct the pose graph. It is responsible for data association and loop closure detection.
- *Back-end:* Uses the resulting constraints to optimize the robot poses and obtain a globally consistent map.

#example[Olson proposed a front-end that uses spectral clustering for outlier rejection. Statistical methods such as the $chi^2$ test and joint compatibility tests are also commonly used to determine whether measurements represent valid data associations.]

Other approaches focus on integrating the two components into complete 3D SLAM systems. 

#example[Nüchter et al., for instance, developed an integrated system for 3D mapping, with particular attention to the front-end and constraint extraction.]

More recent methods also exploit *surfels* (surface elements) to represent and register large 3D scenes efficiently.

#definition[Surface element][A  surface element is a small disk that represents a local surface patch in 3D space. It is defined by its position, normal vector, and radius. Surfels are used in computer graphics and computer vision for efficient rendering and surface reconstruction, particularly in real-time applications.]

#definition[Surface reconstruction][Surface reconstruction is the process of creating a continuous surface representation from discrete data points, such as point clouds or depth maps. It involves estimating the underlying geometry of an object or scene and generating a mesh or surface model that accurately represents its shape.]

#definition[Mash][A mash is a 3D mapping system that uses surface elements (surfels) to represent the environment. It allows for efficient registration of large-scale 3D scenes by leveraging the geometric properties of surfels, enabling real-time mapping and localization in complex environments.]

#definition[Surfels-based SLAM][Surfels-based SLAM is a simultaneous localization and mapping approach that uses surfels to represent the environment. It allows for efficient registration of large 3D scenes by leveraging the geometric properties of surfels, enabling real-time mapping and localization in complex environments.]
Machine learning has further influenced SLAM, particularly in:
- Constructing semantic maps.
- Detecting and removing dynamic objects.
- Improving the robustness of loop closure detection.

==== Complete Graph-Based SLAM Systems

The optimization methods described above constitute the foundation of the back-end, but a complete SLAM system must also integrate sensor processing, tracking, data association and loop closure detection.

Several systems have been developed by combining these components.

*Visual SLAM systems*

- *FrameSLAM:* One of the early online large-scale stereo visual SLAM systems. It uses feature-based tracking, bundle adjustment and IMU information integrated into visual odometry. It also exploits CenSure features.

- *Klein and Murray's Parallel Tracking and Mapping:* A compact monocular visual SLAM approach designed to operate on limited hardware. It achieves high frame rates by separating tracking and mapping into two different threads.

- *S-PTAM:* A stereo visual SLAM system that uses BRIEF binary features for camera tracking. It separates tracking and bundle adjustment into two parallel threads, using g2o for optimization. Unlike systems with explicit relocalization, it relies on bundle adjustment to maintain map consistency, resulting in computational costs that grow with the environment size.

- *ORB-SLAM and ORB-SLAM2:* Visual SLAM systems supporting monocular and stereo cameras. They achieve robust tracking and relocalization using ORB features. Loop closures are detected using a Bag of Words approach, allowing previously visited areas to be recognized efficiently. ORB-SLAM2 uses g2o for local bundle adjustment and employs three parallel threads for tracking, relocalization and optimization.

- *LSD-SLAM:* A direct, featureless SLAM approach that operates at the pixel level rather than relying on explicit feature extraction. It exploits image intensity changes and supports relocalization and loop closure detection. When a loop closure is detected, the back-end optimizes the entire map.

- *ProSLAM:* An educational stereo SLAM pipeline that uses binary features and g2o as its optimization back-end. It emphasizes a straightforward yet efficient architecture.

*RGB-D and dense mapping systems*

The introduction of depth cameras around 2010 encouraged the development of dense 3D mapping approaches.

- *KinectFusion (KinFu):* One of the first systems to exploit GPU computation to incrementally construct dense volumetric maps from depth images. It uses a Truncated Signed Distance Function (TSDF) to represent the environment and a variant of point-to-plane ICP to align consecutive measurements. Its original formulation was mainly suitable for small environments because it did not enforce global map consistency.

- *Continuous:* Extends KinectFusion-based tracking to large-scale SLAM. It incrementally constructs a pose graph by combining local maps obtained from sequences of depth measurements. Visual information is used to detect loop closures, while iSAM provides the optimization back-end.

- *ATLAS:* Introduces a two-level hierarchical graph representation. A Kalman filter is used to construct the lower-level representation, while global optimization aligns the local maps at the higher level.

- *Hierarchical SLAM:* Similar to ATLAS, it uses independent local maps that are subsequently combined into a global representation.

- *Karto SLAM and Google Cartographer:* Graph-based SLAM systems designed for 2D laser data. They combine scan registration in the front-end with graph optimization in the back-end to produce occupancy maps suitable for robot navigation.

- *Map merging approaches:* Other methods reduce graph complexity by merging nearby local maps. This limits the number of nodes, improves computational performance and can increase robustness to changes in the environment.

==== Towards Unified SLAM Systems

A recent trend in the SLAM community is the integration of front-ends, back-ends and other components into unified frameworks.

*MATLAB:* Provides an environment for organizing and combining different SLAM components. It standardizes data structures and interfaces, allowing researchers to test and compare different algorithms through a command-line interface.

*RTAB-Map (Real-Time Appearance-Based Mapping):* Proposed by Labbé and Michaud, it provides a generalized pipeline for depth-camera and laser-based systems. It supports multiple front-ends capable of processing heterogeneous sensor data, facilitating the integration of different mapping approaches.

==== Recent Developments and Research Directions

More recent research explores the use of deep learning to improve the capabilities of SLAM systems.

One of its most promising applications is the front-end, particularly improving the robustness of loop closure detection.

Deep learning is also used for:
- Change detection in previously mapped environments.
- Identification and removal of dynamic objects.
- Construction of semantic maps, enriching geometric representations with information about the environment.

These capabilities are particularly important for *life-long SLAM*, where a robot must continuously update its map as the environment changes over time.

Finally, most optimization approaches discussed in this chapter are iterative and depend on the initial estimate. An alternative was proposed by Carlone et al., who introduced a linear formulation for 2D pose-graph optimization that converges in a single iteration and does not depend on the initial guess. However, this approach is restricted to particular covariance matrix structures.

=== Conclusion

Modern graph-based SLAM systems combine a front-end that extracts reliable constraints with a back-end that efficiently optimizes the pose graph. Advances in sparse optimization, hierarchical mapping, robust data association and deep learning have progressively improved their scalability, accuracy and ability to operate in complex and changing environments.

This section presented a tutorial on graph-based SLAM and provided the essential 
ingredients needed to build a SLAM system. 

Many state-of-the-art approaches to SLAM utilize these ideas to realize highly efficient implementations that can solve fairly large SLAM problems.

== VSLAM with inverse depth

VSLAM (Visual Simultaneous Localization and Mapping) is a technique that uses visual information to simultaneously estimate the motion of a camera and reconstruct the 3D structure of the environment.

One of the main challenges in VSLAM is landmark depth estimation, especially for points located far from the camera. When the depth is poorly constrained, the uncertainty associated with a landmark may become highly non-Gaussian, making conventional Gaussian-based filtering unreliable.

=== Landmark estimation

The main problem is correctly estimating the depth of landmarks in the scene.

Traditional Cartesian parameterization represents a landmark using its 3D coordinates:

$
  p = (X, Y, Z)
$

However, when a feature is far from the camera, its depth is poorly constrained by the observations. This typically occurs when the camera undergoes a small translation, producing *low parallax*.

In these conditions, the uncertainty distribution becomes highly asymmetric and may extend over a large range of possible depths.

Consequently, a Gaussian approximation becomes unreliable:

- *Mean:* the Gaussian mean may no longer be close to the nominal solution.
- *Covariance:* the covariance does not adequately represent the actual uncertainty distribution.

This makes the EKF linearization and subsequent landmark estimation potentially inaccurate.

#figure(
  image("../images/5/34.png", width: 100%),
  caption: [
    *The not-so-happy case (low parallax):* Even when viewing rays intersect, the resulting uncertainty region (shown across $1 sigma$, $2 sigma$, and $3 sigma$ bounds) is elongated and skewed. A standard Gaussian approximation poorly captures this distribution, requiring a Gaussianity test before EKF initialization.
  ],
)



#figure(
  image("../images/5/35.png", width: 100%),
  caption: [
    *The unhappy case (zero/negligible parallax):* When the camera undergoes little to no lateral translation, the viewing rays are nearly parallel and the depth uncertainty extends indefinitely along the ray, leaving no usable intersection to estimate depth.
  ],
)


=== Unified inverse depth

The objective is to find a landmark parameterization that allows Gaussian initialization of features regardless of their distance from the camera, without delaying their exploitation.

The motivation can be summarized as follows:

1. *Non-Gaussian Cartesian uncertainty:* Features observed with low parallax have highly non-Gaussian uncertainty distributions in Cartesian coordinates, creating difficulties for data association.

2. *Importance of low-parallax features:* Even if distant features provide little information about camera translation, they remain useful for estimating the observer's orientation.

3. *Avoid delaying feature exploitation:* Waiting until a feature has sufficient parallax before initializing it means discarding potentially valuable information during the initial observations.

4. *Nearby features are less problematic:* Features with high parallax are generally better constrained and have uncertainty distributions that are closer to Gaussian.

5. *A unified parameterization:* We seek a representation that allows immediate Gaussian initialization of both distant and nearby features:
   - Distant features contribute primarily to orientation estimation.
   - Nearby features provide information about translation.

   This makes it possible to exploit well-established Kalman filtering techniques without waiting for sufficient parallax.

*Inverse depth representation:* By representing depth through its inverse, the uncertainty distribution becomes approximately Gaussian, even for features located very far from the camera.

The key idea is therefore to represent landmark depth using *inverse depth rather than Cartesian depth*, allowing the EKF to handle both distant and nearby features more consistently.


#definition[Inverse Depth Representation][Instead of storing a 3D point directly in Cartesian coordinates $(X, Y, Z)$, we explicitly parameterize the *inverse depth* of a feature along a semi-infinite ray anchored at the optical center of the camera from which it was *first observed*.
]

This representation provides three major advantages:
1. A Gaussian distribution over inverse depth spans a depth range from nearby *all the way to infinity* ($rho = 0$), allowing seamless transition to finite depths for features that initially appeared at infinity.
2. No special delayed initialization process is required: features are tracked immediately from the first frame, contribute to camera orientation estimates, and have their correlations with the rest of the map modeled properly.
3. Because of the projective geometry of a pinhole camera, the image measurement function is *nearly linear* in the inverse depth coordinate.

=== Inverse Depth Parameterization

A landmark $i$ is represented by a 6-dimensional vector $y_i$ in the world frame $W$:

$
  y_i = vec(x_i, y_i, z_i, theta_i, phi_i, rho_i) = (x_i, y_i, z_i, theta_i, phi_i, rho_i)^top
$

where:
- $(x_i, y_i, z_i)^top$: optical center of the camera (in world coordinates) when feature $i$ was first observed.
- $theta_i, phi_i$: *azimuth* and *elevation* angles (coded in the world frame) defining the unit directional vector $m(theta_i, phi_i)$ of the viewing ray.
- $rho_i = 1 / d_i$: *inverse depth* along the ray, where $d_i$ is the Euclidean distance from $(x_i, y_i, z_i)^top$ to the 3D point.

The unit directional vector $m(theta_i, phi_i)$ is given by:

$
  m(theta_i, phi_i) = vec(
    cos phi_i sin theta_i,
    -sin phi_i,
    cos phi_i cos theta_i
  )
$

Consequently, the 3D Cartesian coordinates of the landmark can always be recovered from its inverse depth state as:

$
  vec(X_i, Y_i, Z_i) = vec(x_i, y_i, z_i) + frac(1, rho_i) m(theta_i, phi_i)
$

#figure(
  cetz.canvas({
    import cetz.draw: *

    // World frame W
    line((0, 0), (1.2, 0), mark: (end: ">"), stroke: 1.2pt)
    content((1.4, 0), [$X_W$])
    line((0, 0), (0, 1.2), mark: (end: ">"), stroke: 1.2pt)
    content((0, 1.4), [$Y_W$])
    line((0, 0), (-0.7, -0.6), mark: (end: ">"), stroke: 1.2pt)
    content((-0.9, -0.7), [$Z_W$])
    content((-0.35, 0.25), [*W*])

    // First camera optical center (x_i, y_i, z_i)
    let c0 = (2.0, 2.2)
    circle(c0, radius: 0.08, fill: black)
    content((1.3, 2.55), [$(x_i, y_i, z_i)^top$])

    // Current camera pose r^WC
    let cw = (2.8, 0.6)
    circle(cw, radius: 0.08, fill: blue)
    content((3.1, 0.3), [$r^(W C), q^(W C)$])

    // Vector r^WC from world to current camera
    line((0, 0), cw, mark: (end: ">"), stroke: (paint: blue, thickness: 1pt, dash: "dashed"))

    // 3D Landmark P
    let p = (6.8, 2.8)
    circle(p, radius: 0.09, fill: red, stroke: red)
    content((7.2, 3.15), [$P = (X_i, Y_i, Z_i)^top$])

    // Ray from first camera to P
    line(c0, p, stroke: (paint: black, thickness: 1.2pt))
    // Unit vector m
    line(c0, (3.4, 2.375), mark: (end: ">"), stroke: (paint: green.darken(20%), thickness: 1.8pt))
    content((3.2, 2.68), text(fill: green.darken(20%))[$m(theta_i, phi_i)$])
    content((5.0, 3), [$d_i = 1 / rho_i$])

    // Projection ray from current camera to P (h^C_rho)
    line(cw, p, mark: (end: ">"), stroke: (paint: orange.darken(10%), thickness: 1.1pt, dash: "dotted"))
    content((5.2, 1.4), text(fill: orange.darken(10%))[$h_rho^C$])
  }),
  caption: [
    *Unified Inverse Depth geometry:* A landmark $P$ is anchored at the optical center $(x_i, y_i, z_i)^top$ where it was first observed, along the unit ray $m(theta_i, phi_i)$ at distance $d_i = 1/rho_i$. From a new camera pose $(r^(W C), q^(W C))$, the observation ray is computed as $h_rho^C$.
  ],
)
#figure(
  image("../images/5/36.png", width: 80%),
)
#figure(
  image("../images/5/37.png", width: 60%),
)
=== Joint State Vector & Motion Model

As in standard EKF-SLAM, we maintain a single joint state vector $x$ containing the camera state $x_v$ and all map features $y_1, dots, y_n$, assuming the camera moves in a static scene:

$
  x = (x_v^top, y_1^top, y_2^top, dots, y_n^top)^top
$

The camera state $x_v$ follows a *constant linear and angular velocity* motion model $f_v$:

$
  f_v = vec(
    r_(k+1)^(W C),
    q_(k+1)^(W C),
    v_(k+1)^W,
    omega_(k+1)^C
  ) = vec(
    r_k^(W C) + (v_k^W + V^W) Delta t,
    q_k^(W C) times q((omega_k^C + Omega^C) Delta t),
    v_k^W + V^W,
    omega_k^C + Omega^C
  )
$

where:
- $r^(W C) in RR^3$ is the camera position in the world frame.
- $q^(W C)$ is the unit quaternion describing camera orientation.
- $v^W, omega^C$ are linear and angular velocities.
- $V^W = a^W Delta t$ and $Omega^C = alpha^C Delta t$ are zero-mean Gaussian impulses modeling unknown linear and angular accelerations over step $Delta t$.

#note[In global optimization approaches such as Bundle Adjustment, the equivalent batch structure produces the sparse arrow-head Hessian $H = J^top J$ partitioned into camera block $U$, landmark block-diagonal $V$, and cross-terms $W, W^top$ already seen in the previous section. In EKF-SLAM, instead of batch-solving $H Delta x = -b$, correlations are propagated sequentially via the joint covariance matrix $P$.)]

=== Measurement Model & Distortion
Let's now consider the measurement model for a single landmark $i$ observed from the camera.  
==== Pinhole Projection

In the camera reference frame $C$, the 3D ray toward feature $i$ is:

- *For Cartesian (XYZ) points:*
$
  h^C = h_(X Y Z)^C = R^(C W) (vec(X_i, Y_i, Z_i) - r^(W C))
$

- *For Inverse Depth points:*
$
  h^C = h_rho^C = R^(C W) (rho_i (vec(x_i, y_i, z_i) - r^(W C)) + m(theta_i, phi_i))
$

*Mathematical insight:* Notice that in $h_rho^C$, we multiplied the standard Cartesian projection by $rho_i$. Because the pinhole camera projection only depends on the *ratio* $h_x / h_z$ and $h_y / h_z$, any positive scalar factor cancels out. Crucially, when $rho_i = 0$ (landmark at infinity), the translation term vanishes completely and $h_rho^C = R^(C W) m(theta_i, phi_i)$ remains completely well-defined and finite—avoiding division by zero or infinite state coordinates.

The undistorted pixel coordinates $(u_u, v_u)$ are obtained via the pinhole model:

$
  h = vec(u, v) = vec(
    u_0 - frac(f, d_x) frac(h_x, h_z),
    v_0 - frac(f, d_y) frac(h_y, h_z)
  )
$

where $(u_0, v_0)$ is the principal point, $f$ is the focal length, and $(d_x, d_y)$ are the pixel dimensions.

==== Radial Distortion & Undistortion

To account for lens radial distortion (parameters $kappa_1, kappa_2$), we map between distorted coordinates $(u_d, v_d)$ and undistorted coordinates $(u_u, v_u)$:

$
  vec(u_u, v_u) = h_u(u_d, v_d) = vec(
    u_0 + (u_d - u_0)(1 + kappa_1 r_d^2 + kappa_2 r_d^4),
    v_0 + (v_d - v_0)(1 + kappa_1 r_d^2 + kappa_2 r_d^4)
  )
$

with distorted radius:
$
  r_d = sqrt((d_x (u_d - u_0))^2 + (d_y (v_d - v_0))^2)
$

The inverse (distortion) mapping is:
$
  vec(u_d, v_d) = h_d(u_u, v_u) = vec(
    u_0 + frac(u_u - u_0, 1 + kappa_1 r_d^2 + kappa_2 r_d^4),
    v_0 + frac(v_u - v_0, 1 + kappa_1 r_d^2 + kappa_2 r_d^4)
  )
$
where $r_u = r_d (1 + kappa_1 r_d^2 + kappa_2 r_d^4)$ and $r_u = sqrt((d_x (u_u - u_0))^2 + (d_y (v_u - v_0))^2)$.

==== Analytical Jacobians for Distortion

To propagate covariance through the measurement function inside the EKF, we need the analytical Jacobian of the undistortion mapping $frac(partial h_u, partial (u_d, v_d))$:

$
  frac(partial h_u, partial (u_d, v_d)) = mat(
    (1 + kappa_1 r_d^2 + kappa_2 r_d^4) + 2((u_d - u_0) d_x)^2 (kappa_1 + 2 kappa_2 r_d^2),
    2 d_y^2 (u_d - u_0)(v_d - v_0)(kappa_1 + 2 kappa_2 r_d^2);
    2 d_x^2 (v_d - v_0)(u_d - u_0)(kappa_1 + 2 kappa_2 r_d^2),
    (1 + kappa_1 r_d^2 + kappa_2 r_d^4) + 2((v_d - v_0) d_y)^2 (kappa_1 + 2 kappa_2 r_d^2)
  )
$

By the inverse function theorem, the Jacobian of the distortion mapping is obtained by inverting this $2 times 2$ matrix:

$
  frac(partial h_d, partial (u_u, v_u)) |_(u_u, v_u) = (frac(partial h_u, partial (u_d, v_d)) |_(h_d(u_u, v_u)))^(-1)
$

=== Linearity Analysis

#yourturn[Why does inverse depth yield a much better Gaussian approximation than Cartesian depth $Z$?]
We measure how strongly a nonlinear function $f(x)$ bends across the $95%$ confidence interval: $ [mu_x - 2 sigma_x, mu_x + 2 sigma_x] $.

#figure(
  cetz.canvas({
    import cetz.draw: *

    // Axes
    line((0, 0), (6.0, 0), mark: (end: ">"), stroke: 1pt)
    line((0, 0), (0, 4.2), mark: (end: ">"), stroke: 1pt)

    // Nonlinear curve f(x)
    bezier((0.2, 0.8), (4.6, 3.9), (2.8, 0.9), (4.0, 1.5), stroke: 1.8pt)
    content((4.1, 3.8), [$f(x)$])

    // mu_x and +-2sigma
    let x0 = 3.2
    let y0 = 1.68
    let x_m = 2.0
    let x_p = 4.2
    line((x0, 0), (x0, y0), stroke: (dash: "dashed", paint: black))
    line((0, y0), (x0, y0), stroke: (dash: "dashed", paint: black))
    content((x0, -0.35), [$mu_x$])
    content((-0.55, y0), [$f(mu_x)$])

    line((x_m, 0), (x_m, 1.02), stroke: 0.8pt)
    content((x_m, -0.35), [$mu_x - 2 sigma_x$])
    line((x_p, 0), (x_p, 3.1), stroke: 0.8pt)
    content((x_p, -0.35), [$mu_x + 2 sigma_x$])

    // Tangent lines
    line((1.5, 0), (4.5, 2.65), stroke: (paint: blue, thickness: 0.8pt))
    content((5.5, 2.55), text(fill: blue)[tangent at $mu_x$])
    line((1.0, 0.65), (3.4, 1.55), stroke: (paint: green.darken(20%), thickness: 0.8pt))
    content((3.5, 0.7), text(fill: green.darken(20%))[tangent at $mu_x - 2 sigma_x$])
    line((3.5, 1.2), (4.85, 4.15), stroke: (paint: red, thickness: 0.8pt))
    content((6.2, 3.65), text(fill: red)[tangent at $mu_x + 2 sigma_x$])
  }),
  caption: [
    *Departure from linearity:* The variation of the first derivative (slope of the tangents) over $[mu_x - 2 sigma_x, mu_x + 2 sigma_x]$ quantifies how non-Gaussian the propagated distribution becomes.
  ],
)

Expanding the first derivative in a Taylor series around $mu_x$:

$
  frac(partial f, partial x)(mu_x + Delta x) approx frac(partial f, partial x) |_(mu_x) + frac(partial^2 f, partial x^2) |_(mu_x) Delta x
$

The relative slope variation across the $4 sigma_x$ interval defines the dimensionless *linearity index* $L$:

$
  L = abs(frac(frac(partial f, partial x)(mu_x - 2 sigma_x) - frac(partial f, partial x)(mu_x + 2 sigma_x), frac(partial f, partial x)(mu_x))) approx abs(frac(frac(partial^2 f, partial x^2) |_(mu_x) 2 sigma_x, frac(partial f, partial x) |_(mu_x)))
$

A small value $L << 1$ means the function is nearly linear over the uncertainty interval, so EKF linearization is accurate and Gaussianity is preserved.

Evaluating $L$ for the projective observation ratio $x/y$ under a parallax angle $alpha$ between the first and second camera views (with $d_0 = 1/rho_0$ the estimated depth from camera 1, and $d_1$ the depth along the viewing axis of camera 2) yields:

- *Cartesian XYZ parameterization:*
$
  L_(X Y Z) = frac(4 sigma_d, d_1) abs(cos alpha)
$
- *Unified Inverse Depth parameterization:*
$
  L_rho = frac(4 sigma_rho, rho_0) abs(1 - frac(d_0, d_1) cos alpha)
$
#figure(
  image("../images/5/38.png", width: 75%),
  caption: [
    *Linearity index comparison:* The linearity index $L_(X Y Z)$ for Cartesian XYZ coordinates grows unbounded as depth uncertainty $sigma_d$ increases, while the inverse depth linearity index $L_rho$ remains close to zero even for large $sigma_rho$.
  ],
)

#note[*Key takeaway*:

For distant features ($d_1 >> 0$, low parallax $alpha approx 0$), $L_(X Y Z)$ can grow very large when depth uncertainty $sigma_d$ is huge. In contrast, for inverse depth, $1 - frac(d_0, d_1) cos alpha approx 0$ when $d_0 approx d_1$ and $alpha$ is small, keeping $L_rho$ *very close to zero* regardless of how far the feature is.]

=== Feature Initialization

When a new feature $i$ is detected for the first time at undistorted pixel $(u, v)$ (normalized coordinates), its initial 6D state vector $hat(y)_i$ is computed directly from the current camera pose estimate $(hat(r)^(W C), hat(q)^(W C))$:

$
  hat(y)_i = (hat(x)_i, hat(y)_i, hat(z)_i, hat(theta)_i, hat(phi)_i, hat(rho)_i)^top
$

where:
1. *Anchor position:*
$
  vec(hat(x)_i, hat(y)_i, hat(z)_i) = hat(r)^(W C)
$
2. *Ray direction in world frame:*
$
  h^W = R_(W C)(hat(q)^(W C)) vec(u, v, 1)
$
3. *Azimuth and elevation angles:*
$
  vec(hat(theta)_i, hat(phi)_i) = vec(
    arctan(h_x^W, h_z^W),
    arctan(-h_y^W, sqrt((h_x^W)^2 + (h_z^W)^2))
  )
$
4. *Initial inverse depth:*
$
  hat(rho)_i = rho_0
$

*Covariance initialization:* The covariance of $(hat(x)_i, hat(y)_i, hat(z)_i, hat(theta)_i, hat(phi)_i)$ is propagated analytically from the image measurement error covariance $R_i$ and the current EKF state covariance $hat(R)_(k|k)$.

For the inverse depth prior, $rho_0$ and $sigma_rho$ are chosen empirically so that the $95%$ confidence interval ($[rho_0 - 2 sigma_rho, rho_0 + 2 sigma_rho]$) spans from close to the camera all the way *past infinity* ($rho = 0$). 

#note[In the original paper's experiments:
- $hat(rho)_0 = 0.1 "m"^(-1)$
- $sigma_rho = 0.5 "m"^(-1)$
- Resulting $95%$ confidence interval: $[1.1, -0.9]$ (which clearly contains $rho = 0$, i.e., infinity).]

=== Practical Improvements

Because each inverse depth feature requires *6 state variables* instead of *3* (doubling the landmark state dimension and quadrupling the cost of EKF covariance updates per feature), two main optimizations are used in practice:

1. *Conversion from Inverse Depth to XYZ:* Once a feature accumulates enough parallax and its linearity index $L_(X Y Z)$ drops below a safe threshold, it is converted back to the compact 3-parameter Cartesian representation $(X_i, Y_i, Z_i)^top$.
2. *Anchored / Shared Camera Pose:* All features first observed simultaneously from the same frame share the same anchor camera pose $(x_i, y_i, z_i)^top$, eliminating redundant copies of the camera position in the state vector (e.g., *T. Pietzsch, BMVC 2008*; *Imre et al., ICRA 2009*).

=== Inverse Scaling Parametrization 

The *Inverse Scaling Parametrization* is a compact, alternative parameterization for monocular SLAM that improves upon the 6-parameter Unified Inverse Depth representation by requiring only *4 parameters* per landmark while preserving low non-linearity and undelayed initialization.

#definition[Inverse Scaling Representation][Instead of storing a 3D point directly in Cartesian coordinates $(X, Y, Z)$, we explicitly parameterize the *inverse scaling factor* $omega = 1 / alpha$ of a feature along a semi-infinite ray anchored at the optical center of the camera from which it was *first observed*.]

==== Homogeneous Coordinates & Scaling

Consider a 3D landmark $X = (X, Y, Z, 1)^top$ expressed in homogeneous coordinates relative to the camera optical center $C$. Any 3D point $X_i$ lying along the same viewing ray through pixel $x = (u, v)$ is simply a scaled version of $X$ by a positive factor $alpha_i$:

$
  X = vec(X, Y, Z, 1), quad X_i = vec(alpha_i X, alpha_i Y, alpha_i Z, 1)
$

Because homogeneous coordinates are invariant to multiplication by a non-zero scalar, we can divide $X_i$ by $alpha_i$:

$
  X_i equiv frac(1, alpha_i) X_i = vec(X, Y, Z, 1 / alpha_i)
$

Fixing the reference point on the normalized image plane at distance $f$ (the focal length), the 3D landmark is encoded directly using its image coordinates $(u, v)$, the focal length $f$, and the *inverse scaling factor* $omega = 1 / alpha$:

$
  X = vec(X, Y, Z, 1) equiv vec(u, v, f, 1 / alpha) equiv vec(u, v, f, omega)
$

where:
- $(u, v)$ are the observed coordinates of the feature on the image plane.
- $f$ is the known focal length (constant).
- $omega = 1 / alpha$ encodes the inverse distance along the viewing ray: as $omega -> 0$, the landmark moves toward infinity; as $omega$ increases, the landmark moves closer to the camera.

#figure(
  image("../images/5/part4.1.png", width: 100%),
  caption: [All 3D points $X_1, X, X_2$ along the same viewing ray from camera center $C$ project onto the same pixel $x = (u, v)$ on the image plane at distance $f$. Dividing their homogeneous coordinates by the scale factor $alpha_i$ yields the compact representation $(u, v, f, omega)^top$ with $omega = 1 / alpha$.
  ],
)

=== Uncertainty Modeling & Gaussian Approximation

When a feature is observed from two camera views $C_k$ and $C_(k+1)$, measurement noise in the image plane (assumed Gaussian around each observed pixel) propagates into 3D space along the intersecting viewing rays.

Using *Monte Carlo simulations*, one can compare the true propagated point cloud (ground truth) against the Gaussian approximation produced by the EKF under different parameterizations:
- Under standard Cartesian coordinates, the resulting cloud is elongated and skewed (non-Gaussian), especially at low parallax.
- Under the *Inverse Scaling representation*, the uncertainty distribution in the parameter space remains much closer to a symmetric Gaussian, making the EKF's first-order covariance propagation far more accurate.

#figure(
  image("../images/5/part4.2.png", width: 75%),
  caption: [ Gaussian measurement errors at two camera poses $C_k$ and $C_(k+1)$ intersect to produce an asymmetric 3D uncertainty cloud (red dots) around the true landmark position.
  ],
)

=== EKF State Vector & Feature Initialization

In a monocular SLAM pipeline using the Extended Kalman Filter (EKF), the joint state vector $x_k$ combines the camera pose (relative to the world frame $W$) and the landmark parameters.

When a new feature is initialized from the image:
- The inverse scaling parameter is initialized empirically using the minimum expected depth $min_d$ in the scene, for instance:
$
  hat(omega) = f / (2 dot min_d)
$
- This ensures the confidence interval covers depths from close to the camera up to infinity ($omega = 0$) from the very first frame (undelayed initialization), while requiring fewer state variables (4 instead of 6) than Unified Inverse Depth.

=== Linearity Analysis vs. Unified Inverse Depth

To compare the non-linearity of the measurement model between *Inverse Scaling* and *Unified Inverse Depth*, we again evaluate the dimensionless *linearity index* $L$ over the uncertainty interval around the mean $mu_x = 0$:

$
  L = abs(frac(frac(partial^2 f, partial x^2)|_(mu_x = 0) 2 sigma_x, frac(partial f, partial x)|_(mu_x = 0)))
$

Consider a landmark $P$ (with true estimate $tilde(P)$) observed by *Camera 0* at angle $theta_0$ (pixel $u_0$, focal length $f = 1$, distance $d_0 = 1 / rho_0$) and by *Camera 1* at angle $theta_1$ (pixel $u_1$, distance $d_1$), separated by a parallax angle $alpha$.

#figure(
  image("../images/5/part4.3.png", width: 75%),
  caption: [ Left: geometric setup comparing the viewing rays of Camera 0 and Camera 1 with parallax angle $alpha$, depths $d_0, d_1$, and off-axis angles $theta_0, theta_1$. Right: plot of the linearity index $L$ as a function of $theta_0$ [rad] for increasing values of the parallax angle $alpha$. Inverse Scaling consistently achieves a lower $L$ (more linear behavior) than Unified Inverse Depth.
  ],
)

=== Uncertainty Comparison: Inverse Scaling vs. Inverse Depth vs. Ground Truth

The PDF compares the probability density functions (PDFs) estimated by *Inverse Scaling* (blue), *Unified Inverse Depth* (brown/gold), and the true *Ground Truth* distribution (red) for landmarks at different distances (e.g., nearby at $2.5 "m"$ and distant at $15 "m"$) along both the $X$ and $Y$ coordinates.

Across the test cases:
- For the *distant feature ($15 "m"$)*, both Inverse Scaling and Inverse Depth closely track the skewed Ground Truth density, successfully capturing the long tail of depth uncertainty.
- Along both the *$X$ and $Y$ axes*, the *Inverse Scaling* curve hugs the Ground Truth peak and tails noticeably more tightly than *Unified Inverse Depth*, which tends to overestimate the variance (wider, flatter bell curve).

#figure(
  image("../images/5/part4.4.png", width: 100%),
  caption: [ Probability density of the depth estimate comparing Inverse Scaling (blue), Inverse Depth (brown), and Ground Truth (red). Both parameterizations accurately match the Ground Truth skewness.
  ],
)

#figure(
  image("../images/5/part4.5.png", width: 100%),
  caption: [ Inverse Scaling (blue) reproduces the peak height and spread of the Ground Truth distribution (red) more accurately than Inverse Depth (brown), which exhibits a wider, flatter curve.
  ],
)

#figure(
  image("../images/5/part4.6.png", width: 100%),
  caption: [Inverse Scaling (blue) again stays closer to the Ground Truth distribution (red) compared to Inverse Depth (brown) both at the mode and in the tails.
  ],
)

=== Changing Reference Frame: Robocentric vs. Non-Robocentric Initialization

When mapping a scene, landmarks can be initialized in two ways relative to the camera motion:
- *Robocentric Initialization:* features are expressed directly in the local frame of the camera that observes them.
- *Non-Robocentric Initialization:* features are transformed into a fixed global world frame $W$ using the current camera pose estimate.

When the camera pose is assumed perfectly known (no uncertainty in the rototranslation), both frames produce a tightly aligned, elongated point cloud along the viewing ray. However, when *uncertainty in the rototranslation* (rotation and translation error of the camera) is included, the point cloud spreads laterally in both approaches, illustrating how camera pose uncertainty couples with landmark uncertainty during frame transformations.

#figure(
  image("../images/5/part4.7.png", width: 100%),
  caption: [Landmark uncertainty cloud transformed into the global frame $(X, Y)$ from a camera frame (red axes) located at $(50, 50)$ without pose uncertainty.
  ],
)

#figure(
  image("../images/5/part4.8.png", width: 100%),
  caption: [Adding uncertainty to the camera's rotation and translation (dashed purple axes) noticeably widens both uncertainty clouds laterally.
  ],
)

=== Experimental Results & Conclusions

The method was evaluated on both:
- *Simulated datasets:* indoor-to-outdoor (*movimento dall'interno*) and outdoor-to-indoor (*movimento dall'esterno*) camera trajectories.
- *Real datasets:* desktop and wall scenes (*desk and wall scene*, *desks, floor, wall, etc. scene*).

In summary, the *Inverse Scaling Parametrization* achieves:
1. *Proper uncertainty modeling* for both low-parallax (distant) and high-parallax (nearby) features.
2. *Higher linearity* than Unified Inverse Depth.
3. *Lower dimensionality:* only *4 parameters* per landmark instead of 6.
4. *Undelayed initialization:* features are usable immediately from the first observation.

Ongoing research directions noted in the slides include:
- MonoSLAM with Bearing-Only Tracking.
- Integration on Large Maps.
- Online Self-Calibration.