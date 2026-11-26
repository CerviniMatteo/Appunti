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

== Robot Motion Estimation | Computing the Primitive Transformations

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
$ d + b/2 $

However, we are traveling against the y-axis direction, therefore, the corresponding homogeneous transformation is:

$
  bold(T)_("CIR"_(t-1))^(R_(t-1)) =
  mat(delim: "[",
    1, quad 0, quad 0;
    0, quad 1, quad -(d + b/2);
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
    0, 1, (d + b/2);
    0, 0, 1
  )
$

== Computing the Elementary Transformations

Combining the three transformations, we obtain the complete odometry update:

$
  bold(R)_t =
  bold(R)_(t-1)
  bold(T)_(R_t)^("CIR"_ t)
  bold(T)_(R_t)^("CIR"_(t-1))
  bold(T)_("CIR"_(t-1))^(R_(t-1))
$

This sequence first translates the robot to the rotation center, then applies the angular displacement, and finally translates back to obtain the updated robot pose.

The elementary matrix in explicit form is:
$
  bold(T)^(R_(t-1))_R_t =
    mat(delim: "[",
      1, 0, 0;
      0, 1, (d + b/2);
      0, 0, 1
    )
    mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 

    mat(delim: "[",
      1, 0, 0;
      0, 1, -(d + b/2);
      0, 0, 1
    )
$



The resulting transformation can be expressed as a single homogeneous transformation matrix, here we compute the steps one by one, 
first we multiply the second and third matrices:
$
  bold(T)^(R_(t-1))_R_t =
    mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), 0;
        -sin(theta.alt), cos(theta.alt), (d + b/2);
        0, 0, 1
    )
    mat(delim: "[",
      1, 0, 0;
      0, 1, -(d + b/2);
      0, 0, 1
    )
$

then we multiply the resulting matrix with the last one:
$
  bold(T)^(R_(t-1))_R_t =  mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), -(d + b/2)sin(theta.alt);
        -sin(theta.alt), cos(theta.alt), (d + b/2)(1 - cos(theta.alt));
        0, 0, 1
      ) 
$

The final transformation matrix encoded the new pose of the robot modelled as a roto-translation starting from the initial pose at time t=0.

The complete transformation $bold(T)^W_R_t$ is obtained by:

$
  bold(T)^W_R_t = bold(T)^W_R_(t-1) bold(T)^(R_(t-1))_R_t
$

By dividing the two different cases of the angular displacement, we can express the final transformation as:

#align(center)[
  #rect(
    inset: 8pt,
    stroke: 0.8pt,
    radius: 3pt,
$
  bold(T)^W_R_t =
    cases(
        mat(delim: "[", cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1); 
                  - sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
                  0, 0, 1)
     mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), (d + b/2)sin(theta.alt);
        -sin(theta.alt), cos(theta.alt), (d + b/2)(1 - cos(theta.alt));
        0, 0, 1
      ) quad quad "if" theta.alt != 0,
        mat(delim: "[", cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1); 
                  - sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
                  0, 0, 1)
     mat(delim: "[",
        1, 0 , s;
        0, 1, 0;
        0, 0, 1
      ) quad quad quad quad quad quad quad quad quad quad "   if" theta.alt = 0
    )
$)
]

where in case of a straight motion, the distance traveled by the robot's center is $s = s_"dx" = s_"sx"$. 

If we compute the  prodct of the two matrices, we can obtain the final pose of the robot in explicit form:
$ T_(R_t)^W = cases(
  mat(
    cos(alpha_(t-1) + theta.alt), -sin(alpha_(t-1) + theta.alt), X_(t-1) + (d + b/2) [sin(alpha_(t-1) + theta.alt) - sin(alpha_(t-1))];
    sin(alpha_(t-1) + theta.alt),  cos(alpha_(t-1) + theta.alt), Y_(t-1) - (d + b/2) [cos(alpha_(t-1) + theta.alt) - cos(alpha_(t-1))];
    0,                         0,                        1
  ) &"if" theta.alt != 0,
  mat(
    cos(alpha_(t-1)), -sin(alpha_(t-1)), X_(t-1) + s cos(alpha_(t-1));
    sin(alpha_(t-1)),  cos(alpha_(t-1)), Y_(t-1) + s sin(alpha_(t-1));
    0,                 0,                1
  ) &"if" theta.alt = 0
) $

== Extracting the Robot Pose from the Transformation Matrix

Computed the transformation matrix $bold(T)^W_R_t$, we can extract the robot's pose at time $t$ by reading the translation and rotation components from the matrix:

#align(center)[
  #rect(
    inset: 8pt,
    stroke: 0.8pt,
    radius: 3pt,
$ alpha_t = alpha_(t-1) + theta.alt  \
 
mat(delim: "[", X_t; Y_t) = cases(
    
    mat(delim: "[",
      X_t = X_(t-1) + (d + b/2) [sin(alpha_(t-1) + theta.alt) - sin(alpha_(t-1))];
    Y_t = Y_(t-1) - (d + b/2) [cos(alpha_(t-1) + theta.alt) - cos(alpha_(t-1))];
  ) &"if" theta.alt != 0,
    mat(delim: "[",
      X_t = X_(t-1) + s cos(alpha_(t-1));
    Y_t = Y_(t-1) + s sin(alpha_(t-1));
  ) &"if" theta.alt = 0
)
$
)]

= Parametric Bayes Filtering