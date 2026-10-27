#import "@preview/scholia:0.1.0": *
= Stereoscopy



#definition[Stereoscopy][
  *Stereoscopy* is a computer vision technique that estimates the three-dimensional structure of a scene by combining images captured from different viewpoints. It exploits the geometric differences between corresponding image points to recover depth information.
]

== Introduction

Stereoscopy creates the illusion of depth by presenting two images of the same scene, captured from slightly different viewpoints, to the left and right eyes. The brain combines them through *binocular vision* to perceive three-dimensional depth.

A single 2D image generally cannot uniquely determine the 3D position of a point, since multiple 3D points can project onto the same image coordinates. In particular, depth $Z$ cannot be recovered without additional information or assumptions.

Stereoscopy addresses this ambiguity using at least two cameras or viewpoints. By matching corresponding points across images and exploiting the known camera geometry, *triangulation* allows us to estimate their 3D positions.

#definition[Triangulation][
  *Triangulation* is the process of estimating the 3D position of a point by intersecting the viewing rays associated with its projections in two or more images, given the camera geometry.
]

For example, consider the white minivan:

#figure(
  image("../images/2/train.png", width: 70%),
  caption: [3D view from a train]
)

Knowing the object's dimensions and the distances between its points provides additional geometric constraints, helping us estimate its 3D configuration and position.

During image formation, we lose *absolute scale information*: different 3D scenes can produce the same image if their dimensions and distances from the camera are scaled proportionally.

#definition[Scale ambiguity][
  *Scale ambiguity* is the inability to determine the absolute dimensions of a reconstructed 3D scene from image measurements alone, without an external reference or additional constraints.
]

#figure(
  image("../images/2/car_scale.png", width: 60%),
  caption: [Scale ambiguity in 3D reconstruction]
)

Therefore, recovering the scene's absolute scale requires additional information, such as a known object dimension or a known distance. Stereo geometry can recover relative 3D structure, while calibrated camera parameters and suitable reference measurements help determine its position and scale.

However, two images alone do not directly provide a complete 3D reconstruction: a processing pipeline is needed to extract and interpret their geometric information.

Stereoscopy derives from the Greek words *stereos* (solid) and *skopein* (to look). It is also associated with *stereopsis*, *binocular vision* and *3D vision*.

#figure(
  image("../images/2/stereoscopia.png", width: 50%),
  caption: [Stereoscopy: two images captured from different viewpoints are combined by the brain to perceive depth]
)

Another computer vision technique for depth estimation is *Structure from Motion (SfM)*.

#definition[Structure from Motion (SfM)][
  *Structure from Motion (SfM)* is a technique that reconstructs the 3D structure of a scene and estimates camera poses from multiple images captured from different viewpoints, typically as the camera moves over time.
]

SfM exploits *parallax*, the apparent displacement of scene points between images caused by changes in the camera viewpoint, to reconstruct the 3D scene.

#figure(
  image("../images/2/sfm.png", width: 60%),
  caption: [Structure from Motion: camera motion creates parallax that enables 3D reconstruction]
)

Using more than two images can improve reconstruction accuracy and robustness, although it increases computational complexity. As in human binocular vision, the images must provide different viewpoints to reveal depth through parallax.

Extracting 3D information from these images requires appropriate geometric models, algorithms and reconstruction methods, which will be discussed in the following chapters.

#figure(
  image("../images/2/sfm2.png", width: 50%),
  caption: [Structure from Motion: multiple images captured from different viewpoints are combined to reconstruct the 3D scene]
)

== Stereoscopy
We start by capturing a left image, called *Primary image*, and a right image, called *Secondary image*, from two different viewpoints. The goal is to find corresponding points in both images and use their geometric relationship to estimate depth, so we can obtain the *Depth image*, or a *Point cloud*, or a *3D Reconstruction scene*.

#figure(
  image("../images/2/stereoscopy.png", width: 70%),
  caption: [Stereoscopy: the left and right images are combined to estimate depth and reconstruct the 3D scene]
)

== Geometric model

The geometric model of stereoscopy is based on the *pinhole camera model*, which describes how 3D points in the scene are projected onto the 2D image plane of each camera. The cameras are typically arranged in a parallel configuration, with their optical axes aligned and separated by a known baseline distance.

=== Base geometric model

We have:
- Optical axes: $arrow.dashed$
- Projection lines: $arrow$
- Image plane: $Pi'$
- Projection center: $C'$
- Image center $O'$ of $Pi'$
- A point $overline(P)$ in $RR^3$ (world)
- $P'$ image of $overline(P)$ on $Pi'$

#figure(
  image("../images/2/model.png", width: 30%),
  caption: [Geometric model of stereoscopy: one camera with a parallel optical axis captures an image of a 3D point, which is projected onto the image plane]
)

=== Two camera model

If we know have two image planes and two projection centers, we obtain these geometric information:
- Optical axes: $arrow.dashed$
- Projection lines: $arrow$.
- Baseline: $#line(length: 4%, stroke: (paint: red, thickness: 1pt, dash: "dashed"))
$.
- Left projection center: $C'$.
- Right projection center: $C''$.
- Left image plane: $Pi'$.
- Right image plane: $Pi''$.
- Left image center: $O'$ on $Pi'$.
- Right image center: $O''$ on $Pi''$.
- O fixation point(if any)
- 3D point: $overline(P) in RR^3$ (world coordinates).
- Left image point: $P'$, the projection of $overline(P)$ onto $Pi'$.
- Right image point: $P''$, the projection of $overline(P)$ onto $Pi''$.

#figure(
  image("../images/2/stereoscopy2.png", width: 50%),
  caption: [Geometric model of stereoscopy: two cameras with parallel optical axes capture images of a 3D point, which is projected onto the image planes]
)

=== Epipolar geometry model

We can extend the stereo camera geometric model by introducing *epipolar geometry*, which describes the geometric relationship between two images of the same scene and constrains the possible locations of corresponding points.

#definition[Epipolar geometry][
  *Epipolar geometry* describes the geometric relationship between two camera views of the same 3D scene. It constrains the position of a point corresponding to a given image point to lie on a specific line, called the *epipolar line*, in the other image.
]

Let's define the following terms:

- *Baseline:* The line connecting the two camera centers $C'$ and $C''$. It represents the relative position of the two cameras.

- *Epipolar plane:* The plane passing through the two camera centers $C'$, $C''$ and a 3D point $overline(P)$. It contains the baseline and the two projection rays associated with $overline(P)$.

  #figure(
    polygon(
      fill: rgb("#E8A0BF"),
      stroke: 0.5pt,
      (0pt, 8pt),
      (8pt, 8pt),
      (4pt, 0pt),
    ),
    caption: [Schematic representation of a plane],
  )

- *Epipolar lines:* The intersections of the epipolar plane with the two image planes. The epipolar lines are the projections of the same epipolar plane onto the two images.

- *Epipoles (epipolar points):* The points where the baseline intersects the image planes, or their extensions, denoted by $E'$ and $E''$. Equivalently, each epipole is the projection of the opposite camera center onto the corresponding image plane.

The baseline belongs to every epipolar plane. Consequently, all epipolar planes form a *pencil of planes* sharing the baseline as their common line. Each epipolar plane intersects both image planes, producing a pair of corresponding epipolar lines that pass through their respective epipoles.


#figure(
  image("../images/2/stereoscopy3.png", width: 65%),
  caption: [Epipolar geometry: the epipolar plane intersects the image planes, producing epipolar lines that constrain the possible locations of corresponding points.]
)

Given a point $bold(m')$ in the first image, its corresponding point $bold(m'')$ in the second image must lie on the epipolar line associated with $bold(m')$. This constraint arises because the 3D point corresponding to $bold(m')$ can lie anywhere along its projection ray, and the epipolar plane containing this ray and both camera centers determines the possible locations of its projections in the second image.

Therefore, epipolar geometry reduces the search for corresponding points from a two-dimensional image region to a one-dimensional line, simplifying the stereo matching process.

Fixed a world coordinate system, given two PMMs:

$ P' = [tilde(P'), bold(p')_4] $

$ P'' = [tilde(P''), bold(p'')_4] $

we know that:

$ cases(
  bold(m') tilde.eq P' bold(M),
  bold(m'') tilde.eq P'' bold(M),
) $

The epipolar line corresponding to $bold(m')$ is the projection, according to $P''$, of the optical ray associated with $bold(m')$. Assuming $tilde(P')$ is invertible, this ray has equation:

$ bold(M)(lambda) = bold(C') + lambda mat(delim: "[", tilde(P')^(-1) bold(m'); quad 0 ) $

Since the camera center $bold(C')$ belongs to the null space of $P'$, we have:

$ bold(C') = mat(delim: "[", -tilde(P')^(-1) bold(p')_4; quad 1 ) $

Therefore, its projection onto the second image is:

$ P'' bold(C') = bold(p'')_4 - tilde(P'') tilde(P')^(-1) bold(p')_4 = bold(e'') $

where $bold(e'')$ is the epipole in the second image.

Furthermore:

$ P'' mat(delim: "[", tilde(P')^(-1) bold(m'); quad 0 ) = tilde(P'') tilde(P')^(-1) bold(m') $

Thus, the projection of the optical ray onto the second image is:

$ bold(m'') tilde.eq bold(e'') + lambda tilde(P'') tilde(P')^(-1) bold(m') $

This is the parametric equation, in homogeneous coordinates, of the epipolar line passing through the epipole $bold(e'')$ and the point at infinity associated with the projected ray direction $tilde(P'') tilde(P')^(-1) bold(m')$.

When the camera center $bold(C')$ lies in the focal plane of the second camera, the epipole $bold(e'')$ lies at infinity. Consequently, the epipolar lines in the second image form a bundle of parallel lines.

#note[A special case occurs when both epipoles lie at infinity. This happens when the baseline is parallel to both image planes. In the usual normal stereo configuration, the image planes are parallel to each other and the optical axes are parallel. The epipolar lines are then parallel in both images and, with the usual aligned image coordinates, horizontal.]

=== Stereo camera model - stereo rig in standard form

In the *stereo camera model*, two cameras have known intrinsic and extrinsic parameters. Intrinsic parameters describe the internal characteristics of each camera, such as focal length and principal point, while extrinsic parameters describe their position and orientation in 3D space.

#figure(
  image("../images/2/stereoscopy4.png", width: 75%),
  caption: [Epipolar geometry: the epipolar plane intersects the image planes, producing epipolar lines that constrain the locations of corresponding points.]
)

In the *standard stereo configuration*, the two optical axes are parallel, the image planes are coplanar, and the projection centers are separated by a known baseline distance $B$. This configuration simplifies the geometric relationship between the two images.

#figure(
  image("../images/2/stereoscopy5.png", width: 65%),
  caption: [Standard stereo configuration: parallel optical axes, coplanar image planes, and a known baseline distance.]
)

The standard configuration can be obtained by *rectifying* the images acquired by a stereo rig. Rectification transforms the images so that corresponding epipolar lines are horizontal and corresponding points lie on the same image row. This reduces the correspondence search from two dimensions to one and simplifies depth estimation.

If the cameras are not initially in the standard configuration, rectification can be performed computationally by applying a homography to each image. Alternatively, the physical camera alignment can be adjusted precisely using suitable mechanical mounts. Computational rectification is generally more flexible because it does not require physically repositioning the cameras and can compensate for their original relative orientation.

Epipols might be outside the area of the image plane where we have the sensors:
#figure(
  image("../images/2/stereoscopy6.png", width: 80%),
  caption: [Standard stereo configuration: parallel optical axes, coplanar image planes, and a known baseline distance.]
)

== Main problems in stereoscopy

Given two images captured from different viewpoints, the main problems in stereoscopy are:

1. *Correspondence problem:* Identifying matching image points in the left and right images that are projections of the same 3D point.
2. *Reconstruction problem:* Recovering the 3D coordinates of the matched points using triangulation and the known camera geometry.

#figure(
  image("../images/2/stereoscopy7.png", width: 50%),
  caption: [The correspondence and reconstruction problems in stereoscopy]
)

#note[Both problems are solved for multiple points to reconstruct the 3D structure of the scene.]

=== Correspondence problem

The correspondence problem consists of identifying image points $P'$ and $P''$ that are projections of the same 3D point $P$ onto the left and right image planes, respectively.

According to *epipolar geometry*, if $P'$ and $P''$ correspond to the same 3D point, each point must lie on the epipolar line associated with the other point in the opposite image. Therefore, once a point is selected in the primary image, its corresponding point must lie on the associated epipolar line in the secondary image. This constraint reduces the search space from a 2D image region to a 1D line.

However, lying on the same epipolar line is a necessary geometric constraint, not a sufficient condition for correspondence: additional information is required to determine which candidate point is the correct match.

==== Fundamental hypothesis of stereoscopy

#definition[Fundamental hypothesis of stereoscopy][
  The *fundamental hypothesis of stereoscopy* states that corresponding image points generally have similar local appearance, meaning that their surrounding pixel neighborhoods contain similar visual information.
]

This hypothesis allows us to compare local image neighborhoods using similarity measures, such as the sum of squared differences (SSD) or normalized cross-correlation (NCC). The candidate point with the best similarity score along the epipolar line is selected as the corresponding point.

In practice, the matching process can use either local appearance or distinctive image features. Feature detection algorithms identify salient points, while feature descriptors represent their local appearance. Matching algorithms then compare these descriptors to establish correspondences between the two images.

The accuracy of this step is crucial because incorrect correspondences produce erroneous 3D reconstructions.

==== Matching salient points

An imaging algorithm can be applied to each image to extract a set of salient points, that is, image locations with distinctive visual characteristics.

We denote the sets of salient points in the two images as:

$ S' = {P'_1, P'_2, dots, P'_n} $

$ S'' = {P''_1, P''_2, dots, P''_m} $

where $n$ and $m$ are the numbers of detected points in the two images. The sets do not necessarily contain the same number of points because some features may be detected in only one image.

The correspondence problem consists of finding a mapping between these two sets, establishing which points represent the same 3D scene points.

#figure(
  image("../images/2/stereoscopy9.png", width: 55%),
  caption: [The correspondence problem between two sets of salient points]
)

#note[
  The correspondence problem can be formulated as a matching problem between $n$ points in the primary image and $m$ points in the secondary image. A naive approach would examine up to $n times m$ candidate pairs.

  The problem is generally ill-posed because multiple points may have similar appearances, some points may be visible in only one image, and occlusions or repetitive textures can make the correct correspondence ambiguous. Therefore, a one-to-one correspondence between all detected points is not guaranteed.
]

==== Primary and secondary images

We can designate one image as the *primary image* and the other as the *secondary image*. For each point in the primary image, we search for its corresponding point in the secondary image.

For example, given a primary point $P'_i$, we search for a point $P''_j$ that satisfies the epipolar constraint and provides the best appearance match.

The process can be repeated for all points in the primary image. Optionally, the matching direction can be reversed, using the secondary image as the primary image. Comparing the results in both directions provides a consistency check and can help reject incorrect matches.

#figure(
  image("../images/2/stereoscopy10.png", width: 55%),
  caption: [Establishing correspondences between the primary and secondary images]
)

Once the correspondences have been established, each matched pair $(P'_i, P''_j)$ can be associated with a common 3D scene point $P$. These pairs provide the input for the reconstruction problem.

=== Reconstruction problem

Once corresponding image points have been identified, the 3D position of the corresponding scene point $P$ can be estimated through *triangulation*, using the known geometry of the two cameras.

The reconstruction requires:

- *Camera calibration:* Knowledge of the intrinsic and extrinsic parameters of both cameras, which determine their projection geometry and relative poses.
- *Back-projection:* Mapping each image point into a 3D viewing ray passing through the corresponding camera projection center.
- *Triangulation:* Estimating the 3D point from the two viewing rays.

The viewing rays are defined by the lines $overline(C'P')$ and $overline(C''P'')$, where $C'$ and $C''$ are the projection centers of the two cameras, and $P'$ and $P''$ are the corresponding image points.

#figure(
  image("../images/2/stereoscopy8.png", width: 55%),
  caption: [The reconstruction problem in stereoscopy]
)

In an ideal noise-free configuration with correct correspondences and camera parameters, the two viewing rays intersect at the original 3D point $P$.

In practice, image noise, imperfect calibration, and errors in point localization can cause the rays to be *skew lines*, meaning that they do not intersect exactly in 3D space. Therefore, the reconstructed point must be estimated.

One approach is to find the point on each viewing ray that minimizes the distance between the two rays, and then take the midpoint of the resulting shortest segment as the reconstructed 3D point. More generally, triangulation can be formulated as a least-squares optimization problem that minimizes the reprojection error in the two images.

The reconstruction process is repeated for many corresponding point pairs to recover the 3D structure of the scene. Its accuracy depends on the quality of the correspondences, camera calibration, image resolution, and relative camera positions. In particular, a small angle between the viewing rays generally leads to greater uncertainty in the estimated depth.

=== Triangulation

Given homologous points in the two images and given the two PPMs, triangulation(also known as forward intersection) aims to reconstruct the position in object space of the respective tie points.

Consider m', the projection of point $bold(M')$ onto the camera whose PPMs is P. 

From the perspective projection equation, we derived that:

$ [bold(m')]_times P bold(M') = bold(0) $

These are three equations in the four unknowns of bold(M') (the fourth component of bold(M') is left free and figures among the unknown), but only two of them are linearly independent, being: 
$ bold([bold(m')]_times P') = 2 $

Let us now also consider $m''$, the homologous point of m in the second image, and let $P''$ be the second PPMs. Since $m''$ and $m'$ are projections of the same tie point $M'$, the equations given by both can be stacked, yielding a homogeneous linear system of six equations (of which no more than four are independent) in four unknowns:
$ underbrace(mat(delim: "[", bold([bold(m')]_times P'); bold([bold(m'')]_times P'')),A
) bold(M) = bold(0)_(4 times 1) $

The solution is the null space of the $6 times 4$ matrix A, which therefore must have rank three, otherwise, the only solution would be the trivial one:
$ bold(M = 0) $ 

In the presence of noise, however, the condition on rank is not satisfied exactly, and so a least-squares solution is obtained as the least right singular vector of A.

The above generalises to the case of m > 2 images: each image adds two
equations and we obtain a homogeneous system of 2m equations in four unknowns.

=== The role of the baseline

Lets consider the length of the baseline:
$ overline(C'C'') $
and the ones of the viewing rays:
$ overline(C'P')  quad "and"  quad overline(C''P'') $.

The smaller is $overline(C'C'')$ more similar are the images, so it's easier to find correspondences, but the 3D triangulation is less accurate. 

The larger is $overline(C'C'')$, more different are the images, so it's harder to find correspondences, the 3D triangulation is more accurate, but the image can differ more.

The larger is $overline(C'C'')/overline(C'P')$ or $overline(C'C'')/overline(C''P'')$, the more accurate is the triangulation, and then the reconstruction is more reliable, but the more difficult is to find correspondences. 

#figure(
  image("../images/2/stereoscopy11.png", width: 70%),
  caption: [The role of the baseline in stereoscopy: a larger baseline improves triangulation accuracy but makes correspondence matching more challenging]
)

=== Reconstruction error

The reconstruction error depends not only on the distance of the 3D point from the cameras, but also on the baseline length.

A larger baseline improves triangulation accuracy because the angle between the two projection rays increases, making the triangle formed by the two camera centers and the 3D point less elongated. However, a larger baseline also increases the differences between the two images, making correspondence matching more challenging.

For a fixed baseline, the depth reconstruction error increases quadratically with the distance from the cameras. Therefore, points farther away from the cameras are reconstructed with lower accuracy.

#figure(
  image("../images/2/r_error.png", width: 40%),
  caption: [Reconstruction error in stereoscopy: the depth error increases quadratically with the distance from the cameras and decreases with baseline length.]
)

All points $P_i$ within the grey region may be reconstructed as the same 3D point $P$, illustrating the uncertainty in depth estimation.

#note[
  ToF (Time-of-Flight) cameras do not rely on triangulation. Instead, they estimate depth by measuring the time taken by emitted light to travel to an object and return to the camera. Consequently, their depth estimation does not depend on the stereo baseline.

  However, ToF cameras are still affected by the distance from the object. As the distance increases, the received signal generally becomes weaker, increasing measurement noise and reducing depth accuracy.
]

The *point cloud density* (PCD) depends on several factors, including the distance from the cameras, the baseline length, the image resolution, and the correspondence-matching process. As the distance increases, the spatial density of reconstructed points generally decreases. For a fixed image resolution and a suitable stereo configuration, a larger baseline can improve depth resolution and increase the number of distinguishable depth variations, although it does not necessarily increase the number of reconstructed points.

#figure(
  image("../images/2/PDF.png", width: 50%),
  caption: [Point cloud density in stereoscopy: the spatial distribution of reconstructed points depends on distance, baseline length, image resolution, and correspondence quality.]
)

The probability distribution of the depth reconstruction error can often be approximated locally by a Gaussian distribution, assuming small measurement errors and reliable correspondences. Its mean is ideally centred on the true depth, while its standard deviation increases with distance and decreases with baseline length, under otherwise fixed imaging conditions.

In the literature, several approaches have been proposed to address these limitations, including improved stereo matching, multi-view reconstruction, and depth estimation from multiple observations. We will discuss some of these solutions when studying VSLAM (Visual Simultaneous Localization and Mapping).


=== Disparity
#definition[Disparity][
  The *disparity* is the difference between the image coordinates of two corresponding points $P_i$ and $P_j$, representing the same 3D point in the primary and secondary images, respectively.
]

In the general case, with non-rectified cameras:
- The optical axes are not parallel.
- The epipolar lines are not horizontal and do not generally have the same $v$ coordinates.

Disparity has two components: horizontal and vertical ($u$, $v$). The horizontal disparity is the difference in the $u$ coordinates, $Delta u(u, v)$, while the vertical disparity is the difference in the $v$ coordinates, $Delta v(u, v)$.

The corresponding point of $(u_A, v_A)$ is:
$ (u_B, v_B) = (u_A + Delta u(u_A, v_A), v_A + Delta v(u_A, v_A)) $

In the rectified case, the epipolar lines are horizontal, and the vertical disparity is zero. Therefore, disparity is defined as the difference in the horizontal coordinates of corresponding points:
$ (u_B, v_B) = (u_A + Delta(u_A, v_A), v_A) $

=== Stereoscopic Vision: Horopter and Depth Limits

The horopter concept defines the specific three-dimensional region where two cameras can successfully overlap images to calculate valid depth. The boundaries of this depth perception space are mathematically defined by the baseline ($b$), focal length ($f$), and disparity limits ($d$):

- *Minimum distance:* The closest boundary corresponds to the minimum measurable depth where disparity is at its maximum, calculated as $(b dot f) / d_"max"$.
- *Maximum distance:* The furthest boundary defines the maximum measurable depth where disparity is at its minimum, calculated as $(b dot f) / d_"min"$.

#figure(
  image("../images/2/disparity.png", width: 45%),
  caption: [Disparity and depth limits in stereoscopic vision: the horopter defines the region where valid depth can be calculated based on baseline, focal length, and disparity limits.]
)

=== Non-Linear Depth Resolution

Depth resolution in a stereoscopic vision system is inherently non-linear, visualized by discrete planes at varying distances from the cameras.

- *Discrete depth planes:* Each plane represents a measurable depth level based on discrete disparity pixels.
- *Non-linear spacing:* Planes are densely packed near the cameras (indicating high precision) and become progressively more spaced out as distance increases.
- *Inverse proportionality:* This uneven spacing occurs because depth is inversely proportional to disparity, causing the system's measurement accuracy to degrade rapidly at large distances.

#figure(
  image("../images/2/disparity2.png", width: 50%),
  caption: [Non-linear depth resolution in stereoscopic vision: discrete depth planes are densely packed near the cameras and become more spaced out with increasing distance, reflecting the inverse relationship between depth and disparity.]
)

=== Epipolar constraint

#definition[Epipolar constraint][
  The *epipolar constraint* states that, for a point $P' = x_L$ in the primary image, its corresponding point $P'' = x_R$ in the secondary image must lie on the epipolar line associated with $x_L$.
]

This constraint reduces the search space for correspondences from a 2D region to a 1D line, simplifying the matching process.

#figure(
  image("../images/2/epipolar_constraint.jpg", width: 100%),
  caption: [The epipolar constraint in stereoscopy: corresponding points must lie on the epipolar line.]
)

Given a point $P' = x_L$ in the primary image, its corresponding point $P'' = x_R$ in the secondary image can be located by exploiting the epipolar geometry. The 3D point $P$ must lie on the projection ray originating from the primary camera center $L$ and passing through $x_L$. This ray defines an epipolar plane together with the two camera centers $L$ and $R$. The intersection of this plane with the secondary image plane defines the epipolar line associated with $x_L$. Therefore, the corresponding point $x_R$ must lie on this line, reducing the correspondence search from two dimensions to one.

#figure(
  image("../images/2/epipolar_constraint2.png", width: 65%),
  caption: [The epipolar constraint in stereoscopy: corresponding points must lie on the epipolar line.]
)

The diagram represents two projection centers ("Left NP" and "Right NP") and their respective image planes ("Left Image" and "Right Image").

This setup defines the epipolar constraint, which simplifies the search for correspondences between the two views.

- *3D space points ($X^p$, $X^q$)*: Physical points in 3D space that are projected onto the two cameras.
- *Projections ($p^L, q^L$ and $p^R, q^R$)*: The intersections of the visual rays originating from the 3D points and passing through the projection centers (NP) with their respective image planes.
- *Epipoles*: The intersection points between the baseline (the line connecting "Left NP" and "Right NP") and the image planes. The diagram explicitly indicates the "Right Epipole".
- *Epipolar lines ($e(p^L)$, $e(q^L)$)*: Lines on the right image plane that converge towards the epipole.

== The Epipolar Constraint

Geometrically, the ray passing through "Left NP" and $p^L$ defines a plane (the epipolar plane) together with "Right NP". The intersection of this plane with the right image plane generates the epipolar line $e(p^L)$. Consequently, the corresponding point $p^R$ must lie on this line, reducing the correspondence search from two dimensions to one.
