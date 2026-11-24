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
    d = (s_"sx" + s_"dx") / 2,
    theta.alt = (s_"dx" - s_"sx") / b
  )
$

The sign of $theta.alt$ determines the direction of rotation: a positive value corresponds to a counterclockwise rotation, while a negative value corresponds to a clockwise rotation.

=== Robot Motion Estimation | Computing the Primitive Transformations

The objective is to estimate the new robot pose at time $t$, given its previous pose at time $t-1$ and the motion measured by the wheels.

The robot pose consists of its position in homogeneous coordinates:

$
  bold(R)_(t-1) =
  mat(delim: "[", x_R_(t-1); y_R_(t-1); 1)
$

where $x_R_(t-1)$ and $y_R_(t-1)$ represent the position in the global reference frame.

==== Translation in the Robot Reference Frame

The first step is to translate the robot's position from the previous pose at time $t-1$ to an intermediate position, using a translation along the local $x$-axis.

The translation distance is $d + b/2$. Therefore, the corresponding homogeneous transformation is:

$
  T_("CIR"_(t-1))^(R_(t-1)) =
  mat(delim: "[",
    1, quad 0, quad d + b/2;
    0, quad 1, quad 0;
    0, quad 0, quad 1
  )
$

We can compute the intermediate position $bold("CIR")_(t-1)$ as follows:

$
  bold("CIR")_(t-1) =
  T_("CIR"_(t-1))^(R_(t-1)) bold(R)_(t-1)
$

In explicit form:

$ mat(delim: "[", x_"CIR"_(t-1); y_"CIR"_(t-1); 1) =
  mat(delim: "[",
    1, 0, d + b/2;
    0, 1, 0;
    0, 0, 1
  ) mat(delim: "[", x_R_(t-1); y_R_(t-1); 1) 
$

==== Rotation

Once the intermediate position has been obtained, we can compute the new orientation by applying the angular displacement $theta.alt$ through a rotation matrix.

The corresponding transformation is:

$ 
  T_("CIR"_t)^("CIR"_(t-1)) = cases(
    mat(delim:"[", cos(theta.alt), -sin(theta.alt), 0; sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) quad quad "if" quad theta.alt > 0 ,
     mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) quad quad "if" quad theta.alt < 0
  )
$
This rotation updates the robot's orientation without introducing any additional translation.

We can therefore obtain the intermediate rotated position:

$
  bold("CIR")_t =
  T_(R_t)^("CIR"_(t-1)) bold("CIR")_(t-1)
$

in explicit form:

$
  mat(delim: "[", x_"CIR"_t; y_"CIR"_t; 1) =
  cases(
    mat(delim:"[", cos(theta.alt), -sin(theta.alt), 0; sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 
  mat(delim: "[", x_"CIR"_(t-1); y_"CIR"_(t-1); 1) quad quad "if" quad theta.alt > 0 ,
     mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 
  mat(delim: "[", x_"CIR"_(t-1); y_"CIR"_(t-1); 1) quad quad "if" quad theta.alt < 0
  )
$

==== Final Translation

Finally, we translate the robot back along the local $x$-axis, using the inverse of the initial translation.

The corresponding transformation is:

$
  T_(R_t)^("CIR"_ t) =
  mat(delim: "[",
    1, 0, -(d + b/2);
    0, 1, 0;
    0, 0, 1
  )
$

The final robot position is therefore obtained by applying this transformation:

$
  bold(R)_t =
  T_(R_t)^("CIR"_ t) bold("CIR")_t
$

In explicit form:

$
  mat(delim: "[", x_R_t; y_R_t; 1) =
  mat(delim: "[",
    1, 0, -(d + b/2);
    0, 1, 0;
    0, 0, 1
  )
  mat(delim: "[", x_"CIR"_t; y_"CIR"_t; 1)
$

=== Computing the Elementary Transformations

Combining the three transformations, we obtain the complete odometry update:

$
  bold(R)_t =
  T_(R_t)^("CIR"_ t)
  T_(R_t)^("CIR"_(t-1))
  T_("CIR"_(t-1))^(R_(t-1))
  bold(R)_(t-1)
$

This sequence first translates the robot to the rotation center, then applies the angular displacement, and finally translates back to obtain the updated robot pose.

The product in explicit form is:
$
  mat(delim: "[", x_R_t; y_R_t; 1) =
    cases(
      mat(delim: "[",
        1, 0, -(d + b/2);
        0, 1, 0;
        0, 0, 1
    )
    mat(delim:"[", cos(theta.alt), -sin(theta.alt), 0; sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 
    mat(delim: "[",
      1, 0, (d + b/2);
      0, 1, 0;
      0, 0, 1
    )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1) quad quad "if" quad theta.alt > 0
    ,
    mat(delim: "[",
      1, 0, -(d + b/2);
      0, 1, 0;
      0, 0, 1
    )
    mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 

    mat(delim: "[",
      1, 0, (d + b/2);
      0, 1, 0;
      0, 0, 1
    )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1) quad quad "if" quad theta.alt < 0
    )
$


The resulting transformation can be expressed as a single homogeneous transformation matrix, here we compute the steps one by one, 
first we multiply the first two matrices:
$
  mat(delim: "[", x_R_t; y_R_t; 1) =
    cases(
      mat(delim: "[",
        cos(theta.alt) , -sin(theta.alt), -(d + b/2);
        sin(theta.alt), cos(theta.alt), 0;
        0, 0, 1
    ) 
      mat(delim: "[",
      1, 0, (d + b/2);
      0, 1, 0;
      0, 0, 1
    )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1)quad quad "if" quad theta.alt > 0
    ,
    mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), -(d + b/2);
        -sin(theta.alt), cos(theta.alt), 0;
        0, 0, 1
    )
    mat(delim: "[",
      1, 0, (d + b/2);
      0, 1, 0;
      0, 0, 1
    )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1) quad quad "if" quad theta.alt < 0
    )
$

then we multiply the resulting matrix with the last one:
#align(center)[
  #rect(
    inset: 8pt,
    stroke: 0.8pt,
    radius: 3pt,
$
  mat(delim: "[", x_R_t; y_R_t; 1) =
    cases(
      mat(delim: "[",
        cos(theta.alt) , -sin(theta.alt), (d + b/2)(cos(theta.alt) - 1);
        sin(theta.alt), cos(theta.alt), (d + b/2)sin(theta.alt);
        0, 0, 1
      )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1)quad quad "if" quad theta.alt > 0
    ,
    mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), (d + b/2)(cos(theta.alt) - 1);
        -sin(theta.alt), cos(theta.alt), - (d + b/2)sin(theta.alt);
        0, 0, 1
      )
    mat(delim: "[", x_R_(t-1); y_R_(t-1); 1) quad quad "if" quad theta.alt < 0
    )
$)
]
= Parametric Bayer Filtering