#import "@preview/scholia:0.1.0": *
#show: scholia.with()

#cover("Computer and robot vision", subtitle: "First assignment", author: "Cervini Matteo", date: "A.A. 26/27")

= Odometry

We know, at a generic time $t$, the two arcs of motion traveled by the left and right wheels:

$
  s_"sx" quad "and" quad s_"dx"
$

We also know the distance between the two wheels, called the *baseline*, stored in the variable $b$.

Using this information, we can compute the distance traveled by the robot's center $d$ and its angular displacement $theta.alt$:

$
  cases(
    d = s_"dx" (b/(s_"sx" - s_"dx")),
    theta.alt = (s_"dx" - s_"sx") / b
  )
$

The sign of $theta.alt$ determines the direction of rotation: a positive value corresponds to a counterclockwise rotation, while a negative value corresponds to a clockwise rotation.

== Primitive Transformations

The objective is to estimate the new robot pose at time $t$, given its previous pose at time $t-1$ and the motion measured by the wheels.

The pose of the robot $(X_(t-1), Y_(t-1), alpha_(t-1))$ at time t−1, is described in form of a roto-translation matrix in homogeneous coordinates in the plane, with respect to the world reference frame.:

$
  bold(T)^W_R_(t-1) =
  mat(delim: "[", cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1); 
                  - sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
                  0, 0, 1)
$

=== Translation in the Robot Reference Frame

The first step is to translate the robot's pose from the previous pose at time $t-1$ to the CIR, using a translation along the local $y$-axis.

The translation distance is:
$ rho = d + b/2 $

However, we are traveling against the y-axis direction, therefore, the corresponding homogeneous transformation is:

$
  bold(T)_("CIR"_(t-1))^(R_(t-1)) =
  mat(delim: "[",
    1, quad 0, quad 0;
    0, quad 1, quad -rho;
    0, quad 0, quad 1
  )
$

=== Rotation

Once we reached the CIR, we can rotate the robot around the CIR by the angular displacement $theta.alt$.

The corresponding transformation is:

$ 
  bold(T)_("CIR"_t)^("CIR"_(t-1)) = 
     mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1)
$
This rotation updates the robot's orientation without introducing any additional translation.

=== Final Translation

Finally, we translate the robot back along the local $y$-axis, using the inverse of the initial translation.

The corresponding transformation is:

$
  bold(T)_(R_t)^("CIR"_ t) =
  
  mat(delim: "[",
    1, 0, 0;
    0, 1, rho;
    0, 0, 1
  )
$

== Elementary Transformations

The robot's motion can be described by combining three elementary transformations: a translation to the instantaneous center of rotation (CIR), a rotation around the CIR, and a translation back to the robot's reference frame.

The complete odometry update is therefore:

$
  bold(R)_t =
  bold(R)_(t-1)
  bold(T)_("CIR"_(t-1))^(R_(t-1))
  bold(T)_("CIR"_t)^("CIR"_(t-1))
  bold(T)_(R_t)^("CIR"_t)
$

By combining these transformations, we obtain a single homogeneous transformation describing the robot's motion between consecutive time steps.

=== Deriving the Relative Transformation

The three elementary transformations can be expressed as:

$
  bold(T)^(R_(t-1))_(R_t) =
  mat(delim: "[",
    1, 0, 0;
    0, 1, -rho;
    0, 0, 1
  )
  mat(delim: "[",
    cos(theta.alt), sin(theta.alt), 0;
    -sin(theta.alt), cos(theta.alt), 0;
    0, 0, 1
  )
  mat(delim: "[",
    1, 0, 0;
    0, 1, rho;
    0, 0, 1
  )
$

Multiplying the rotation matrix by the final translation gives:

$
  mat(delim: "[",
    cos(theta.alt), sin(theta.alt), 0;
    -sin(theta.alt), cos(theta.alt), -rho;
    0, 0, 1
  )
  mat(delim: "[",
    1, 0, 0;
    0, 1, rho;
    0, 0, 1
  )
$

Thus, the resulting relative transformation is:

#align(center)[
  #set text(size: 1.2em)
  $
    bold(T)^(R_(t-1))_(R_t) =
    mat(delim: "[",
      cos(theta.alt), sin(theta.alt), rho sin(theta.alt);
      -sin(theta.alt), cos(theta.alt), rho(cos(theta.alt) - 1);
      0, 0, 1
    )
  $
]

=== Computing the Robot Pose in the World Frame

The updated robot pose is obtained by composing the relative transformation with the previous world pose:

$
  bold(T)^W_(R_t) =
  bold(T)^W_(R_(t-1))
  bold(T)^(R_(t-1))_(R_t)
$

By substituting the corresponding transformations for rotational and straight motion, we obtain:

#align(center)[
  #set text(size: 1.1em)
  $
    bold(T)^W_(R_t) = cases(
      mat(delim: "[",
        cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
        -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
        0, 0, 1
      )
      mat(delim: "[",
        cos(theta.alt), sin(theta.alt), rho sin(theta.alt);
        -sin(theta.alt), cos(theta.alt), rho(cos(theta.alt)-1);
        0, 0, 1
      ) & "if" theta.alt != 0,

      mat(delim: "[",
        cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
        -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
        0, 0, 1
      )
      mat(delim: "[",
        1, 0, s;
        0, 1, 0;
        0, 0, 1
      ) & "if" theta.alt = 0
    )
  $
]

where, in the case of straight motion, the distance traveled by the robot's center is $s = s_"dx" = s_"sx"$.

Expanding the matrix products, we obtain the updated transformation matrix:

#align(center)[
  #set text(size: 1.1em)
  $
    bold(T)^W_(R_t) = cases(
      mat(
        cos(alpha_(t-1) + theta.alt),
        sin(alpha_(t-1) + theta.alt),
        X_t;
        -sin(alpha_(t-1) + theta.alt),
        cos(alpha_(t-1) + theta.alt),
        Y_t;
        0, 0, 1
      ) & "if" theta.alt != 0,

      mat(
        cos(alpha_(t-1)), sin(alpha_(t-1)), X_t;
        -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_t;
        0, 0, 1
      ) & "if" theta.alt = 0
    )
  $
]

The robot's pose can now be extracted from the rotation and translation components of the resulting matrix.

The orientation is given by:

#align(center)[
  $
    alpha_t = cases(
      alpha_(t-1) + theta.alt & "if" theta.alt != 0,
      alpha_(t-1) & "if" theta.alt = 0
    )
  $
]

The position corresponds to the translation component, given by the last column:

#align(center)[
  #set text(size: 1.1em)
  $
    mat(delim: "[", X_t; Y_t) = cases(
      mat(delim: "[",
        X_(t-1) + rho (
          cos(alpha_(t-1)) sin(theta.alt)
          + sin(alpha_(t-1)) (cos(theta.alt) - 1)
        );
        Y_(t-1) + rho (
          -sin(alpha_(t-1)) sin(theta.alt)
          + cos(alpha_(t-1)) (cos(theta.alt) - 1)
        )
      ) & "if" theta.alt != 0,

      mat(delim: "[",
        X_(t-1) + s cos(alpha_(t-1));
        Y_(t-1) - s sin(alpha_(t-1))
      ) & "if" theta.alt = 0
    )
  $
]

Finally, the complete robot pose is represented by the homogeneous transformation:

#align(center)[
  #set text(size: 1.2em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(T)^W_(R_t) = mat(
        cos(alpha_t), sin(alpha_t), X_t;
        -sin(alpha_t), cos(alpha_t), Y_t;
        0, 0, 1
      )
    $
  )
]
= Parametric Extended Bayes Filtering
For modelling the robot's motion, we can use a parametric approach based on the Kalman filter.

But the Kalman filter is not suitable for non-linear systems, so we need to use an extended version of it, called the Extended Kalman Filter (EKF).

We have two informatio coming from the odometry model:
- The robot's pose at time $t-1$, represented by the homogeneous transformation $bold(T)^W_(R_(t-1))$.
- The relative transformation $bold(T)^(R_(t-1))_(R_t)$

