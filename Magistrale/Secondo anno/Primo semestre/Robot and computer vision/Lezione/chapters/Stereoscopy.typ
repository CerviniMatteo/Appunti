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

#note[Stereoscopy derives from the Greek words *stereos* (solid) and *skopein* (to look). It is also associated with *stereopsis*, *binocular vision* and *3D vision*.]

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
  image("../images/2/stereoscopy2.png", width: 40%),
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
  image("../images/2/stereoscopy3.png", width: 50%),
  caption: [Epipolar geometry: the epipolar plane intersects the image planes, producing epipolar lines that constrain the possible locations of corresponding points.]
)

Given a point $bold(m')$ in the first image, its corresponding point $bold(m'')$ in the second image must lie on the epipolar line associated with $bold(m')$. This constraint arises because the 3D point corresponding to $bold(m')$ can lie anywhere along its projection ray, and the epipolar plane containing this ray and both camera centers determines the possible locations of its projections in the second image.

Therefore, epipolar geometry reduces the search for corresponding points from a two-dimensional image region to a one-dimensional line, simplifying the stereo matching process.

Consider two cameras with projection matrices:

$
P' = [tilde(P'), bold(p')_4], quad
P'' = [tilde(P''), bold(p'')_4]
$

The optical ray associated with $bold(m')$ is:

$
bold(M)(lambda) =
bold(C') + lambda
mat(delim: "[", tilde(P')^(-1) bold(m'); 0)
$

where the first camera center is obtained from $P' bold(C') = bold(0)$:

$
bold(C') =
mat(delim: "[", -tilde(P')^(-1) bold(p')_4; 1)
$

Projecting this ray onto the second image gives:

$
bold(m'') tilde.eq P'' bold(C') +
lambda P'' mat(delim: "[", tilde(P')^(-1) bold(m'); 0)
$

Hence:

$
bold(m'') tilde.eq
bold(e'') + lambda
tilde(P'') tilde(P')^(-1) bold(m')
$

where:

$
bold(e'') =
bold(p'')_4 -
tilde(P'') tilde(P')^(-1) bold(p')_4
$

is the *second epipole*. Therefore, the epipolar line passes through the epipole and the projected ray direction.

==== Special Cases

- *Epipole at infinity:* If the baseline is parallel to the image plane, the epipole lies at infinity and the epipolar lines are parallel.

- *Rectified stereo:* When the image planes are parallel and the baseline is parallel to both, the epipolar lines are horizontal and parallel in both images.
=== Stereo camera model - stereo rig in standard form

In the *stereo camera model*, two cameras have known intrinsic and extrinsic parameters. Intrinsic parameters describe the internal characteristics of each camera, such as focal length and principal point, while extrinsic parameters describe their position and orientation in 3D space.

#figure(
  image("../images/2/stereoscopy4.png", width: 65%),
  caption: [Epipolar geometry: the epipolar plane intersects the image planes, producing epipolar lines that constrain the locations of corresponding points.]
)

In the *standard stereo configuration*, the two optical axes are parallel, the image planes are coplanar, and the projection centers are separated by a known baseline distance $B$. This configuration simplifies the geometric relationship between the two images.

#figure(
  image("../images/2/stereoscopy5.png", width: 50%),
  caption: [Standard stereo configuration: parallel optical axes, coplanar image planes, and a known baseline distance.]
)

The standard configuration can be obtained by *rectifying* the images acquired by a stereo rig. Rectification transforms the images so that corresponding epipolar lines are horizontal and corresponding points lie on the same image row. This reduces the correspondence search from two dimensions to one and simplifies depth estimation.

If the cameras are not initially in the standard configuration, rectification can be performed computationally by applying a homography to each image. Alternatively, the physical camera alignment can be adjusted precisely using suitable mechanical mounts. Computational rectification is generally more flexible because it does not require physically repositioning the cameras and can compensate for their original relative orientation.

Epipols might be outside the area of the image plane where we have the sensors:
#figure(
  image("../images/2/stereoscopy6.png", width: 65%),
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

Given homologous points in two images and the corresponding PPMs, triangulation (also known as *forward intersection*) aims to reconstruct the position in object space of the corresponding tie point.

Consider $m'$, the projection of the point $bold(M)$ onto the first camera, whose PPM is $P'$.

From the perspective projection equation, we obtain:

$
[bold(m')]_times P' bold(M) = bold(0)
$

This gives three equations in the four unknowns of $bold(M)$ (the fourth homogeneous coordinate is also unknown), but only two of them are linearly independent, since the cross-product matrix $[bold(m')]_times$ has rank two.

Let us now also consider $bold(m'')$, the homologous point of $bold(m')$ in the second image, whose PPM is $P''$.

Since $bold(m)'$ and $bold(m'')$ are projections of the same tie point $bold(M)$, the equations obtained from both images can be stacked, yielding a homogeneous linear system of six equations (of which no more than four are independent) in four unknowns:

$
A bold(M) = bold(0)
$

where:

$
A = mat(delim: "[", [bold(m')]_times P'; [bold(m'')]_times P'')
$

The solution belongs to the null space of the $6 times 4$ matrix $A$. For a unique solution in homogeneous coordinates, $A$ must have rank three, so that its null space has dimension one.

In the absence of noise, the system admits an exact non-trivial solution.

In the presence of noise, however, the equations are generally inconsistent, and the rank condition is no longer exactly satisfied. Therefore, a least-squares solution is obtained as the right singular vector associated with the smallest singular value of $A$.

The above formulation generalises to the case of $m > 2$ images: each additional image contributes three equations, of which only two are linearly independent, resulting in a homogeneous system of $3m$ equations in four unknowns.

=== The role of the baseline

Lets consider the length of the baseline:
$ overline(C'C'') $
and the ones of the viewing rays:
$ overline(C'P')  quad "and"  quad overline(C''P'') $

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
  image("../images/2/PDF.png", width: 40%),
  caption: [Point cloud density in stereoscopy: the spatial distribution of reconstructed points depends on distance, baseline length, image resolution, and correspondence quality.]
)

The probability distribution of the depth reconstruction error can often be approximated locally by a Gaussian distribution, assuming small measurement errors and reliable correspondences. Its mean is ideally centred on the true depth, while its standard deviation increases with distance and decreases with baseline length, under otherwise fixed imaging conditions.

In the literature, several approaches have been proposed to address these limitations, including improved stereo matching, multi-view reconstruction, and depth estimation from multiple observations. We will discuss some of these solutions when studying VSLAM (Visual Simultaneous Localization and Mapping).


=== Disparity and Depth

#definition[Disparity][
  The *disparity* is the difference between the image coordinates of two corresponding points in the primary and secondary images, representing the same 3D point.
]

In the general case, with non-rectified cameras:
- The optical axes are not parallel.
- The epipolar lines are not horizontal and do not generally have the same $v$ coordinates.

Therefore, disparity has two components: horizontal and vertical ($u$, $v$). The horizontal disparity is the difference in the $u$ coordinates, $Delta u(u,v)$, while the vertical disparity is the difference in the $v$ coordinates, $Delta v(u,v)$.

The corresponding point of $(u_A,v_A)$ is:

$
(u_B,v_B) = (u_A+Delta u(u_A,v_A), v_A+Delta v(u_A,v_A))
$

In the rectified case, the epipolar lines are horizontal, and the vertical disparity is zero. Therefore, disparity is reduced to a scalar representing the difference between the horizontal coordinates of corresponding points:

$
(u_B,v_B) = (u_A+Delta(u_A,v_A),v_A)
$

==== Disparity and depth relationship

Given a stereo rig in standard form, the cameras are rectified and their optical axes are parallel. The disparity $d$ is defined as the difference between the horizontal coordinates of corresponding points in the left and right images:

$
d = x_L-x_R
$

By considering the geometry of the stereo rig, the relationship between disparity and depth $Z$ can be derived using similar triangles.

#figure(
  image("../images/2/stereo_rig.png", width: 50%),
  caption: [Stereo camera rig in standard form.]
)

Let $f$ be the focal length of the cameras and $b$ the baseline distance between the two camera centers. From the projection geometry:

$
x_L = (f X)/Z
quad quad
x_R = (f(X-b))/Z
$

Subtracting the two expressions gives:

$
d = x_L-x_R = (f b)/Z
$

Therefore, the depth can be computed as:

$
Z = (f dot b)/(d)
$

This relationship shows that depth is inversely proportional to disparity: closer points produce larger disparities, while farther points produce smaller disparities.

==== Disparity maps

The disparity of each pixel can be represented as a grayscale intensity value, producing a *disparity map*. Typically, closer points have larger disparity values, while farther points have smaller disparity values. The grayscale representation depends on the adopted intensity mapping.

#figure(
  image("../images/2/d_map2.png", width: 80%),
)

#figure(
  image("../images/2/d_map.png", width: 100%),
  caption: [Disparity map: disparity values are encoded using grayscale intensities.]
)

The disparity map obtained above is in fact computed thanks to the current(2011) state of the art in stereo matching algorithms, the traditional one instead compared below w.r.t the current one, is  way difficult to observer, use and understand, but it is still a good example to understand the concept of disparity map.

#figure(
  image("../images/2/d_map_alg.png", width: 100%),
  caption: [Disparity map computed using a traditional stereo matching algorithm. The current state-of-the-art algorithms produce more accurate and visually interpretable disparity maps.]
)


The 2011 algorithm isn't state of the art anymore, but is still the base of current optimized and well working algorithms, and is still used in many applications, especially in robotics, where the speed of the algorithm is more important than the quality of the disparity map.

=== Stereoscopic Vision: Horopter and Depth Limits

The horopter concept defines the specific three-dimensional region where two cameras can successfully overlap images to calculate valid depth. The boundaries of this depth perception space are mathematically defined by the baseline ($b$), focal length ($f$), and disparity limits ($d$):

- *Minimum distance:* The closest boundary corresponds to the minimum measurable depth where disparity is at its maximum, calculated as $ (b dot f) / d_"max" $
- *Maximum distance:* The furthest boundary defines the maximum measurable depth where disparity is at its minimum, calculated as $ (b dot f) / d_"min" $.

#figure(
  image("../images/2/disparity.png", width: 45%),
  caption: [Disparity and depth limits in stereoscopic vision: the horopter defines the region where valid depth can be calculated based on baseline, focal length, and disparity limits.]
)

=== Non-Linear Depth Resolution

Depth resolution in a stereoscopic vision system is inherently non-linear, visualized by discrete planes at varying distances from the cameras.

- *Discrete depth planes:* Each plane represents a measurable depth level based on discrete disparity pixels.
- *Non-linear spacing:* Planes are densely packed near the cameras (indicating high precision) and become progressively more spaced out as distance increases.
- *Inverse proportionality:* This uneven spacing occurs because depth is inversely proportional to disparity, causing the system's measurement accuracy to degrade rapidly at large distances.

Point are reconstructed only at one distance based on the depth plane that has been selected. The depth resolution is higher for points closer to the cameras, while it decreases for points farther away. You should try to be able to get as subpixel as you can.

#figure(
  image("../images/2/disparity2.png", width: 60%),
  caption: [Non-linear depth resolution in stereoscopic vision: discrete depth planes are densely packed near the cameras and become more spaced out with increasing distance, reflecting the inverse relationship between depth and disparity.]
)

=== Epipolar Constraint

#definition[Epipolar constraint][
  The *epipolar constraint* states that, given a point $x_L$ in the primary (left) image, its corresponding point $x_R$ in the secondary (right) image must lie on the epipolar line associated with $x_L$.
]

This constraint reduces the correspondence search space from a two-dimensional image region to a one-dimensional line, significantly simplifying the matching process.

#figure(
  image("../images/2/epipolar_constraint.jpg", width: 90%),
  caption: [The epipolar constraint in stereoscopy: corresponding points must lie on the corresponding epipolar line.]
)

Given a point $x_L$ in the primary image, its corresponding point $x_R$ in the secondary image can be constrained using epipolar geometry.

The 3D point $P$ must lie on the projection ray originating from the primary camera center $L$ and passing through $x_L$. This ray, together with the two camera centers $L$ and $R$, defines an *epipolar plane*. The intersection of this plane with the secondary image plane generates the corresponding *epipolar line*. Therefore, $x_R$ must lie on this line.

#figure(
  image("../images/2/epipolar_constraint2.png", width: 55%),
  caption: [Epipolar geometry showing the epipoles, epipolar lines and corresponding projections in the two image planes.]
)

The diagram illustrates the epipolar geometry of a stereo camera system, consisting of two projection centers (Left NP and Right NP) and their respective image planes (Left Image and Right Image).

The main geometric elements are:

- *3D space points ($X^p$, $X^q$)*: Physical points in 3D space that are observed by both cameras.
- *Projections ($p^L, q^L$ and $p^R, q^R$)*: Image points obtained from the projection of the corresponding 3D points onto the left and right image planes.
- *Epipoles*: Points where the baseline, connecting the two projection centers, intersects the image planes. The diagram explicitly indicates the Right Epipole.
- *Epipolar lines ($e(p^L)$, $e(q^L)$)*: Lines on the right image plane along which the corresponding points must lie. All epipolar lines converge at the right epipole.

== Overview of the stereoscopic vision pipeline
The stereo vision pipeline consists of several processing stages that transform a stereo pair into a 3D representation of the observed scene.

#figure(
  image("../images/2/pipeline_overiew.png", width: 100%),
  caption: [Overview of the stereoscopic vision pipeline.]
)


- *Camera calibration (offline)*: estimates the intrinsic parameters (focal lengths, principal point and distortion coefficients) and extrinsic parameters (rotation and translation) of the cameras. These parameters describe the camera geometry and their relative position.

- *Rectification*: applies geometric transformations to the stereo images so that corresponding epipolar lines become horizontal. Consequently, corresponding points share the same vertical coordinate, simplifying the correspondence search.

  #figure(
    image("../images/2/rectification.png", width: 100%),
    caption: [Rectification step of the stereoscopic vision pipeline.]
  )

  Rectification transforms the original stereo images into an equivalent configuration in which the epipolar lines are parallel and horizontal, allowing correspondence searches to be performed along the same image rows.

  The transformation requires determining which pixels in the original images contribute to each pixel in the rectified images. This is generally achieved through *inverse mapping*: for each pixel in the rectified image, the corresponding location in the original image is computed using the inverse geometric transformation.

  Since the resulting coordinates do not necessarily correspond to integer pixel positions, interpolation is required to estimate their intensity values from neighboring pixels. The number of contributing pixels depends on the interpolation method (e.g., bilinear or bicubic interpolation).

  The rectification process therefore involves resampling the original images, potentially introducing interpolation artifacts and invalid regions where no original image data is available. The resulting rectified images can then be used for the subsequent stereo correspondence and depth reconstruction stages.

  Two important distinctions:
  - Rectification does not necessarily correct lens distortion. Lens distortion correction is a separate calibration-based operation, although both transformations are often combined in the same remapping process.
  - Inverse mapping is preferred because it ensures that every output pixel is assigned a source location, avoiding holes that could arise from forward mapping.

- *Stereo correspondence*: identifies matching points in the left and right images that represent the same 3D scene points.

- *Disparity map*: computes the horizontal displacement between corresponding pixels. Larger disparities generally correspond to closer objects.

- *Triangulation*: uses the corresponding image points and calibrated camera parameters to reconstruct their 3D positions.

The resulting *depth map* represents the estimated distance of each observed point from the camera, providing a 3D representation of the scene.

Camera calibration is generally performed offline, while rectification, correspondence and triangulation can be executed repeatedly for each acquired stereo pair. These processing stages can be implemented on a PC or FPGA for real-time applications.

 #figure(
    image("../images/2/cameras.png", width: 80%),
    caption: [Example of a stereo camera rig used in stereoscopic vision applications.]
  )

== Correspondence and reconstruction problems

The pipeline can stuck in some steps, due to well known problems, some of them are reported in the images below.
 #figure(
    image("../images/2/pipeline_p1.png", width: 80%),
    caption:[Photometric distortion, noise and specular surfaces.] 
  )
   #figure(
    image("../images/2/pipeline_p2.png", width: 80%),
    caption: [Foreshortening]
  )
   #figure(
    image("../images/2/pipeline_p3.png", width: 80%),
    caption: [Perspective distortion and uniform/ambiguous regions]
  )
    #figure(
    image("../images/2/pipeline_p4.png", width: 80%),
    caption: [Repetitive patterns]
  )

    #figure(
    image("../images/2/pipeline_p5.png", width: 80%),
    caption: [Transparent surfaces]
  )

    #figure(
    image("../images/2/pipeline_p6.png", width: 80%),
    caption: [Occlusions]
  )

Most stereo algorithms perform these steps:
0. Pre-processing (e.g., filtering, normalization, etc.)
+ Matching cost computation
+ Cost aggregation
+ Disparity computation / optimization
+ Disparity refinement

Where pixel-based or local algorithms compute these steps:
$ 1 arrow.double 2 arrow.double 3("with a simple Winner Takes All(WTA) strategy)" $

while global algorithms compute these steps:
$ 1 arrow.double 2 arrow.double 3 arrow.double ("with global or semi-global reasoning)") $

Sometimes is deployed a  pre-processing (0.) stage mainly to compensate for photometric distortions, as well as noise reduction. Typical operation include:
- Laplacian of Gaussian (LoG) filtering
- Subtraction of mean values computed in nearby pixels
- Bilateral filtering
- Census transform

=== The simplest local approach (naive and unused)

#figure(
  image("../images/2/s_local.png", width: 80%),
  caption: [The simplest local approach to stereo matching: for each pixel in the reference image, search for the corresponding pixel along the epipolar line in the target image within a limited disparity range.]
)

This approach considers one pixel in the reference image (with discrete coordinates) and searches for its corresponding pixel in the target image along the epipolar line. The possible positions are constrained by a maximum disparity value, meaning that the search is performed within a limited range around the reference pixel's horizontal coordinate.

Stereo matching can be performed at different levels:

- *Single-pixel matching*: the simplest and most naive approach. It compares individual pixel intensities, making it extremely sensitive to noise and photometric distortions.
- *Local matching*: instead of considering a single pixel, it compares a window (or neighborhood) around each pixel. This provides more robust matching by exploiting local spatial information.
- *Global matching*: considers the entire image simultaneously, introducing global constraints to enforce consistency between neighboring disparity estimates. It is generally more computationally expensive.

For the computation of the similarity between corresponding pixels or neighborhoods, different *matching costs* can be used:

- *Absolute Difference (AD)*: computes the absolute difference between the intensity values of two corresponding pixels. It is computationally inexpensive but very sensitive to noise and photometric distortions. When applied to individual pixels, it provides a particularly weak matching criterion.

Once the matching costs have been computed for the different candidate disparities, the disparity can be estimated using the *Winner-Takes-All (WTA)* strategy. WTA selects, independently for each pixel, the disparity associated with the minimum matching cost.

In simple words, we select the green rectangle in the diagram below:

#figure(
  image("../images/2/DC.png", width: 80%),
  caption: [Disparity computation using the WTA strategy.]
)

#note[
More robust approaches exist, both local and global. They build upon the same fundamental idea of evaluating matching costs for different candidate disparities, but introduce more sophisticated cost functions, aggregation strategies and consistency constraints to improve robustness against noise, ambiguous matches and photometric distortions. Some local approaches still rely on WTA to select the final disparity.
]

=== Local algorithms

These algorithms use the WTA disparity selection strategy, but reduce matching ambiguity (increasing the SNR) by aggregating matching costs over a local neighborhood, also called a *support window*, *kernel* or *correlation window*.

Instead of evaluating the matching cost using only individual pixels, the algorithm considers the similarity between two local neighborhoods. This makes the matching process more robust to noise and reduces the ambiguity of individual pixel correspondences.

Remembering the stereo pipeline steps listed before, this approach uses:

$ 1 arrow.double 2 ("+ WTA") $

#figure(
  image("../images/2/LA.png", width: 100%),
  caption: [Local algorithms.]
)

=== Global (and semi-global) algorithms

These algorithms search for disparity assignments that minimize an energy function ($E$) over the whole stereo pair, using pixel-based matching costs (sometimes the matching costs are also aggregated over a local support window).

The energy function is defined as:

$ E(d) = E_"data" (d) + E_"smooth" (d) $

The *data term* $E_"data" (d)$ measures how well the disparity assignment $d$ fits the observed image data, while the *smoothness term* $E_"smooth" (d)$ encourages neighboring pixels to have similar disparities, promoting piecewise smoothness in the disparity map.

In simple words, minimizing only the data term could produce a disparity map that fits the observed image intensities well, but contains noisy estimates and abrupt disparity variations between neighboring pixels.

By introducing the smoothness term, the algorithm penalizes unnecessary disparity variations, reducing noise and improving the overall consistency of the disparity map.

This approach uses:

$ 1 arrow.double 3 $

#note[
Both local and global approaches rely on the assumption that the scene is piecewise smooth, meaning that neighboring pixels generally belong to surfaces with similar depths and therefore similar disparities.

However, this assumption is treated differently:

- *Local approaches*: the assumption is implicitly introduced through the aggregation of matching costs over a support window.
- *Global approaches*: the assumption is explicitly modelled through the smoothness term in the energy function.

This assumption can be violated at depth discontinuities, object boundaries, and occlusion regions, where neighboring pixels can have significantly different disparities.
]

=== Matching cost computation
There are different ways to compute the matching cost between corresponding pixels or local neighborhoods in the stereo images. The choice of matching cost function can significantly affect the accuracy and robustness of the stereo matching process:
- Pixel-based matching cost:
  #figure(
  image("../images/2/PB.png", width: 40%),
  caption: [Pixel-based matching costs.]
)
  - Absolute Difference (AD)
  $ e(x,y,d) = |I_R(x,y) - I_T(x+d,y)| $
  - Squared Difference (SD)
  $ e(x,y,d) = (I_R(x,y) - I_T(x+d,y))^2 $
  - There are robust matching measures(M-estimators) that are less sensitive to outliers, one example is the Truncated Absolute Difference (TSD):
  $ e(x,y,d) = min{(|I_R(x,y) - I_T(x+d,y)|, t)} $

- Area-based matching costs:
  #figure(
  image("../images/2/AB.png", width: 50%),
  caption: [Area-based matching costs.]
) 
  - Sum of Absolute Differences (SAD)
  $ e(x,y,d) = sum_{x in S} |I_R(x,y) - I_T(x+d,y)| $
  - Sum of Squared Differences (SSD)
  $ e(x,y,d) = sum_{x in S} (I_R(x,y) - I_T(x+d,y))^2 $
  - Sum of truncated Absolute Differences (STAD)
  $ e(x,y,d) = sum_{x in S} min{(|I_R(x,y) - I_T(x+d,y)|, t)} $
  - Normalized Cross-Correlation (NCC)
  $ e(x,y,d) = 1/(n sigma_"f" sigma_"t") sum_{x, y} f(x,y) g(x,y) $

      #figure(
    image("../images/2/NCC.png", width: 100%),
    caption: [Area-based matching costs using normalized cross-correlation (NCC).]
  ) 

  #note[Where the missing values at the start and and the end of the graph are due to the fact that the NCC is computed only for the pixels where the support window is fully contained in the image, so they correspond to half of the support window size at the start and end of the image.]

  - Zero mean normalized cross-correlation (ZNCC)
  $ e(x,y,d) = 1/(n sigma_"f" sigma_"t") sum_{x, y} (f(x,y) - mu_"f")(g(x,y) - mu_"t") $
  - Gradient-based matching costs
  - Non parametric matching costs (e.g., Census Transform, Rank Transform)
  - Mutual information-based matching costs

=== Issues of cost aggregation using a fixed window approach

Computing matching costs independently for each pixel can lead to ambiguous or noisy disparity estimates, especially in low-texture regions or repetitive patterns.

To improve robustness, *cost aggregation* combines the matching costs of neighboring pixels within a local region, called a *support window*. The simplest strategy is the *Fixed Window (FW) approach*, which aggregates the costs within a fixed-size window centered on each pixel, for every disparity candidate. The resulting costs are then used by the Winner-Takes-All (WTA) strategy to select the disparity with the minimum aggregated cost.

  #figure(
    image("../images/2/FW.png", width: 80%),
    caption: [Fixed window cost aggregation.]
  ) 

  However, this approach can be sensitive to depth discontinuities and occlusions, as the fixed window may include pixels from different depth planes, leading to incorrect disparity estimates.

  In fact is fails in most points for the following reasons:
    #figure(
    image("../images/2/FW2.png", width: 80%),
    caption: [Fixed window cost aggregation.]
  ) 
  - Implicitly assumes frontal-parallel surfaces
    #figure(
    image("../images/2/FW3.png", width: 80%),
    caption: [Fixed window cost aggregation: implicit assumption of frontal-parallel surfaces.]
  ) 
  - Ignores depth discontinuities
      #figure(
    image("../images/2/FW4.png", width: 80%)
  ) 
   - Ignores depth discontinuities
      #figure(
    image("../images/2/FW5.png", width: 80%),
    caption: [Fixed window cost aggregation: ignores depth discontinuities.]
  ) 
  - Does not deal explicitly with unique or ambiguous areas
  - Does not deal explicitly with repetitive patterns 

   - Ignores depth discontinuities
      #figure(
    image("../images/2/FW6.png", width: 80%),
    caption: [Fixed window cost aggregation: does not deal explicitly with unique or ambiguous areas and repetitive patterns.]
  ) 

== Multiresolution approach

In stereo matching, *multiresolution* uses an image pyramid to progressively estimate correspondences from coarse to fine scales. Each level is obtained by applying a *low-pass filter* to reduce high-frequency details and avoid aliasing, followed by downsampling.

 #figure(
    image("../images/2/multirisoluzione.png", width: 80%),
    caption: [Multiresolution approach in stereo matching.]
  )

Matching starts at the coarsest level, where images have lower resolution and fewer details, reducing the search space and matching ambiguities. The estimated correspondences are then projected onto the next finer level and used as constraints to refine the disparity estimates. This process is repeated until the original resolution is reached, progressively recovering spatial details while reducing computational complexity.


== Epipolar geometry

Instead of searching for the corresponding point across the entire secondary image, we can exploit the *epipolar constraint* to reduce the search space to a one-dimensional line, called the *epipolar line*, following the stereo camera model:

#figure(
  image("../images/2/epipolar.png", width: 80%),
  caption: [Epipolar geometry model.]
)

=== Computing the epipolar line from a reference point in one of the cameras

Knowing the relative pose (rotation and translation) between the two cameras, we can establish a geometric relationship between their image planes.

Given a point in the left image, its back-projection defines a ray originating from the left camera center. Together with the baseline connecting the two camera centers, this ray defines an *epipolar plane*.

The intersection of this plane with the two image planes defines the corresponding epipolar lines. Therefore, the matching point in the right image must lie along the epipolar line associated with the selected point in the left image, reducing the correspondence search from two dimensions to one.

The reference frames of the left and right cameras are related by a rigid transformation, which can be described by a rotation matrix $R$ and a translation vector $T$, where $T$ is defined as:

$ bold(T) = (O_r-O_l) $

Given a point $P$ in space, the relation between $bold(P)_l$ and $bold(P)_r$ is given by:

$ bold(P)_r = R(bold(P)_l - T) $

So we are fixing the left camera, and we are moving the right camera, and we are taking a point on the left image, projecting it in space, and then projecting it on the right image.

The epipolar plane passing through the 3D point $P$ can be expressed through the coplanarity condition of the three vectors $T$, $P_l$ and $P_l - T$:

$ (P_l - T)^T (T times P_l) = 0 $

The cross product $T times P_l$ produces a vector perpendicular to the plane spanned by $T$ and $P_l$. The dot product with $P_l - T$ must therefore be zero if the three vectors are coplanar.

Using the relationship between the coordinates of the 3D point in the two camera reference frames:

$ P_r = R (P_l - T) $

Since $R$ is a rotation matrix, it is orthogonal, meaning that its inverse coincides with its transpose:

$ R^(-1) = R^T $

Multiplying both sides by $R^T$, we obtain:

$ R^T P_r = R^T R (P_l - T) $

Since $R^T R = I$, we can simplify the expression:

$ P_l - T = R^T P_r $

Substituting this expression into the original coplanarity condition, we obtain:

$ (R^T P_r)^T (T times P_l) = 0 $

We have therefore expressed the same coplanarity condition using the coordinates of the 3D point in the right camera reference frame, instead of explicitly using $P_l - T$.

Recalling that a vector product can be written as a multiplication by a rank-deficient matrix, we can write:

$ bold(T) times bold(P)_l = S bold(P)_l $

where $S$ is the skew-symmetric matrix associated with the vector $T$, defined as:

$ S = mat(delim:"[", 0, -T_z, T_y; T_z, 0, -T_x; -T_y, T_x, 0) $

Given:

$ E = R S $

we can finally express the coplanarity condition in terms of the coordinates of the 3D point in the right camera reference frame:

$ bold(P)_r^T E bold(P)_l = 0 $

In this equation we have two free variables, the coordinates of the 3D point in the right camera reference frame, and we can write it in terms of the image coordinates of the projections of the 3D point on the two image planes.

#definition[Essential Matrix][An essential matrix is a $3 times 3$ matrix that encodes the relative pose between two cameras. It establishes the geometric relationship between the epipolar constraints and the extrinsic parameters of the cameras.

By construction, the matrix $E$ is rank-deficient and has rank 2, since it is the product of a rotation matrix (which is full rank) and a skew-symmetric matrix (which is rank 2).]

Dividing by the third coordinates $Z_l$ and $Z_r$ of the homogeneous coordinates, we can express the coplanarity condition in terms of the 2D homogeneous image coordinates $p_l$ and $p_r$, obtaining:

$ p_r^T E p_l = 0 $

Since $p_l$ and $p_r$ belong to the left and right image planes, respectively, they can be regarded as points in the projective planes $P^2$ defined by the two image planes.

We can interpret the product $E p_l$ as the homogeneous representation of an *epipolar line* $u_r$ in the right image plane:

$ u_r = E p_l $

This line passes through the right epipole $e_r$ and the corresponding point $p_r$. Therefore, the epipolar constraint can also be written as:

$ p_r^T u_r = 0 $

which expresses the incidence condition between a point and a line in projective geometry.

We know that the mapping between points and epipolar lines can be obtained from corresponding points only if we don't have prior information on the stereo system.

Let $K_l$ and $K_r$ be the matrices of the intrinsic parameters of the left and right cameras, respectively. If $tilde(bold(p))_l$ and $tilde(bold(p))_r$ are the points in pixel coordinates corresponding to the homogeneous coordinates $bold(p)_l$ and $bold(p)_r$, we can express the epipolar constraint in terms of pixel coordinates as:

$ bold(p)_l = K_l^(-1) tilde(bold(p))_l $

and

$ bold(p)_r = K_r^(-1) tilde(bold(p))_r $

Given a new matrix $F$ called the *fundamental matrix* defined as:

$ F = K_r^(-T) E K_l^(-1) $

we can express the epipolar constraint in terms of pixel coordinates as:

$ tilde(bold(p))_r^T F tilde(bold(p))_l = 0 $

As before, we can write the epipolar constraint in terms of the epipolar line $tilde(bold(u))_r$ in the right image plane:

$ tilde(bold(u))_r = F tilde(bold(p))_l $

#definition[Fundamental Matrix][A fundamental matrix is a $3 times 3$ matrix that encodes the epipolar geometry between two cameras. It establishes the geometric relationship between the epipolar constraints and the pixel coordinates of the two images.

By construction, the matrix $F$ is rank-deficient and has rank 2.]

#note[The difference between the essential matrix and the fundamental matrix is that the essential matrix is defined in normalized camera coordinates, while the fundamental matrix is defined in pixel coordinates. The fundamental matrix can be computed from corresponding points in pixel coordinates, while the essential matrix requires knowledge of the intrinsic parameters of the cameras.]

The fundamental matrix provides the practical relationship we were looking for: given a point in one image, we can directly compute its corresponding epipolar line in the other image, without explicitly reconstructing the 3D point or applying an additional rigid transformation.

Given a point in the left image, its corresponding epipolar line in the right image is:

$ tilde(bold(u))_r = F tilde(bold(p))_l $

Conversely, given a point in the right image, we can compute the corresponding epipolar line in the left image using the transpose of the fundamental matrix:

$ tilde(bold(u))_l = F^T tilde(bold(p))_r $

This allows us to constrain the correspondence search to a one-dimensional line rather than the entire image plane.

=== The eight-point algorithm: computing the E and F matrices

The *eight-point algorithm* is a simple method for estimating the fundamental matrix from point correspondences between two images.

Each correspondence provides one linear equation involving the nine unknown elements of the fundamental matrix. Given at least eight correspondences ($n >= 8$), we can construct a homogeneous linear system:

$ A f = 0 $

where $f$ is the vector containing the nine elements of $F$.

With exactly eight correspondences, the system admits a non-trivial solution, which is unique up to scale, provided that the points are in a non-degenerate configuration.

When more than eight correspondences are available, the system becomes overdetermined. In this case, we use *Singular Value Decomposition (SVD)* to find the least-squares solution, corresponding to the right singular vector associated with the smallest singular value of $A$.

The resulting matrix must then be constrained to have rank 2, since a valid fundamental matrix is rank-deficient. This is achieved by setting its smallest singular value to zero.

==== Eight-point algorithm (overdetermined case)

The input consists of $n$ point correspondences, with $n > 8$.

+ Construct the system from the $n$ correspondences. Let $A$ be the $n times 9$ matrix of coefficients and compute its SVD:

  $ A = U Sigma V^T $

+ The entries of $F$, up to an unknown signed scale factor, are the components of the column of $V$ corresponding to the smallest singular value of $A$.

+ To enforce the singularity constraint, compute the SVD of $F$:

  $ F = U Sigma V^T $

+ Set the smallest singular value on the diagonal of $Sigma$ equal to zero, obtaining the corrected diagonal matrix $Sigma'$.

+ The corrected estimate of the fundamental matrix is:

  $ F' = U Sigma' V^T $

The output is the estimate of the fundamental matrix, $F'$.

==== Essential matrix estimation

The *essential matrix* $E$ can be obtained in two different ways, depending on the available information.

- *From the fundamental matrix:* if the intrinsic camera matrices $K_l$ and $K_r$ are known, we can recover the essential matrix from the fundamental matrix:

  $ E = K_r^T F K_l $

  This converts the pixel-coordinate representation into normalized camera coordinates.

- *From the relative camera pose:* if the relative rotation $R$ and translation $T$ between the cameras are known, we can directly compute:

  $ E = R S $

The essential matrix must satisfy two additional constraints: it must have rank 2, and its two non-zero singular values must be equal.

Therefore, its Singular Value Decomposition has the form:

$ E = U Sigma V^T $

where:

$ Sigma = mat(sigma, 0, 0; 0, sigma, 0; 0, 0, 0) $

These constraints ensure that the estimated matrix represents a physically valid epipolar geometry.

=== Epipoles localization

We can establish a direct relationship between the epipoles and the fundamental matrix $F$.

Recall that, given a point $p_l$ in the left image, its corresponding epipolar line in the right image is:

$ u_r = F p_l $

All epipolar lines in the right image pass through the right epipole $e_r$. Therefore, the incidence constraint must hold:

$ e_r^T u_r = 0 $

Substituting the expression of the epipolar line:

$ e_r^T F p_l = 0 $

Since this relation must hold for every point $p_l$, and $F$ is not identically zero, we obtain:

$ F^T e_r = 0 $

Similarly, considering a point $p_r$ in the right image, its corresponding epipolar line in the left image is:

$ u_l = F^T p_r $

All epipolar lines in the left image pass through the left epipole $e_l$. Therefore:

$ e_l^T u_l = 0 $

Substituting:

$ e_l^T F^T p_r = 0 $

which gives:

$ F e_l = 0 $

Consequently, the epipoles correspond to the nullspaces of the fundamental matrix and its transpose:

$ F e_l = 0 \
  F^T e_r = 0 $

Since the fundamental matrix has rank 2, both nullspaces have dimension one. Therefore, each epipole is uniquely determined up to an arbitrary scale factor.

The same reasoning applies to the essential matrix $E$, since it also has rank 2. In this case, the epipoles can be obtained from the nullspaces of $E$ and $E^T$, respectively.

==== Epipoles localization using SVD

We can exploit the previous result to determine the epipoles directly from the Singular Value Decomposition (SVD) of the fundamental matrix.

Recall that the SVD decomposition of $F$ is:

$ F = U Sigma V^T $

where $U$ and $V$ are orthogonal matrices and $Sigma$ is a diagonal matrix containing the singular values, conventionally ordered from largest to smallest:

$ Sigma = mat(sigma_1, 0, 0; 0, sigma_2, 0; 0, 0, sigma_3) $

Since $F$ has rank 2, its smallest singular value is zero:

$ sigma_3 = 0 $

Therefore:

$ Sigma = mat(sigma_1, 0, 0; 0, sigma_2, 0; 0, 0, 0) $

Starting from the SVD decomposition, we can determine the nullspace of $F$:

$ F e_l = 0 $

Substituting the SVD:

$ U Sigma V^T e_l = 0 $

Since $U$ is orthogonal and therefore invertible, its inverse coincides with its transpose:

$ U^(-1) = U^T $

Multiplying both sides by $U^T$, we obtain:

$ Sigma V^T e_l = 0 $

The only direction mapped to zero by $Sigma$ is its third coordinate. Therefore, $V^T e_l$ must be proportional to the third canonical basis vector:

$ V^T e_l = k (0, 0, 1)^T $

where $k$ is an arbitrary scale factor.

Multiplying both sides by $V$, we obtain:

$ e_l = k V (0, 0, 1)^T $

Therefore, the left epipole is given by the third column of $V$, corresponding to the smallest singular value:

$ e_l = V[:,3] $

Similarly, for the right epipole, we consider the nullspace of $F^T$:

$ F^T e_r = 0 $

Using the SVD decomposition:

$ V D U^T e_r = 0 $

Since $V$ is orthogonal, multiplying both sides by $V^T$ gives:

$ D U^T e_r = 0 $

Following the same reasoning:

$ U^T e_r = k (0, 0, 1)^T $

and consequently:

$ e_r = k U (0, 0, 1)^T $

Thus, the right epipole is given by the third column of $U$:

$ e_r = U[:,3] $

*Why do we use the last column of U and V?*

The singular values are conventionally ordered in descending order:

$ sigma_1 >= sigma_2 >= sigma_3 $

Since $F$ has rank 2, the smallest singular value is zero. Each column of $V$ is a right singular vector, while each column of $U$ is a left singular vector.

The singular vectors associated with the zero singular value describe the nullspaces of $F$ and $F^T$.

Therefore:

- The third column of $V$ belongs to the nullspace of $F$, giving the left epipole $e_l$.
- The third column of $U$ belongs to the nullspace of $F^T$, giving the right epipole $e_r$.

Notice that if we work directly with $V^T$ instead of $V$, the left epipole corresponds to the third row of $V^T$, transposed into a column vector. This is because $V^T$ is the transpose of $V$.

In practice, numerical computations may produce a very small singular value instead of exactly zero. We therefore select the singular vector associated with the smallest singular value.

==== Algorithm: Epipoles localization using SVD

The input is the fundamental matrix $F$.

+ Compute the SVD of the fundamental matrix:

  $ F = U Sigma V^T $

+ Extract the left epipole from the right singular vector associated with the smallest singular value:

  $ e_l = V[:,3] $

+ Extract the right epipole from the left singular vector associated with the smallest singular value:

  $ e_r = U[:,3] $

The output consists of the two epipoles, $e_l$ and $e_r$.

#note[We can safely assume that there is exactly one zero singular value because the eight-point algorithm explicitly enforces the rank-2 constraint by setting the smallest singular value of the estimated fundamental matrix to zero. In numerical computations, this value may be very close to zero rather than exactly zero.]

Accurate epipole localization is useful for refining the position of corresponding epipolar lines, checking the geometric consistency of the entire construction, simplifying stereo geometry, and recovering 3D structure in the case of uncalibrated stereo.

The same algorithm can also be applied to the essential matrix, since it shares the same rank-2 property.


== Feature-based methods

Feature-based methods rely on independent processing pipelines to extract a set of features from each image of the stereo rig. Each feature is represented by a descriptor consisting of $n$ values, which characterize its properties, such as:
- The coordinates of the segment barycentre
- Its orientation
- The average gradient across the segment and
- The average image intensity on its darker side.
- $dots$

Each feature is also associated with its position in the image, which allows the epipolar constraint to be checked and helps discard geometrically inconsistent correspondences.

Matching is then performed by comparing feature descriptors in the $n$-dimensional descriptor space. Corresponding features are identified as pairs with the minimum descriptor distance, which can also be weighted to account for the relative importance of each descriptor component. 

For example, a similarity score can be defined as:

$ S = 1 / (w_0 (l_l - l_r)^2 + w_1 (theta_l - theta_r)^2 + w_2 (m_l - m_r)^2 + w_3 (c_l - c_r)^2) $

where $l$, $theta$, $m$ and $c$ represent the descriptor components, while $w_i$ are weighting coefficients. A higher similarity score indicates a better match.