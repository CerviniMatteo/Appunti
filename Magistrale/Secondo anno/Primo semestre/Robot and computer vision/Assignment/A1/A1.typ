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

== Robot Motion Estimation | Computing the Primitive Transformations

The objective is to estimate the new robot pose at time $t$, given its previous pose at time $t-1$ and the motion measured by the wheels.

The pose of the robot (X, Y, $alpha$) at time t−1, is described in form of a roto-translation matrix in homogeneous coordinates in the plane, with respect to the world reference frame.:

$
  bold(R)_(t-1) =
  mat(delim: "[", cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                  - sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                  0, 0, 1)
$

where $x_R_(t-1)$ and $y_R_(t-1)$ represent the position in the global reference frame.

=== Translation in the Robot Reference Frame

The first step is to translate the robot's position from the previous pose at time $t-1$ to an intermediate position, using a translation along the local $y$-axis.

The translation distance is $d + b/2$. Therefore, the corresponding homogeneous transformation is:

$
  bold(T)_("CIR"_(t-1))^(R_(t-1)) =
  mat(delim: "[",
    1, quad 0, quad 0;
    0, quad 1, quad d + b/2;
    0, quad 0, quad 1
  )
$

We can compute the intermediate position $bold("CIR")_(t-1)$ as follows:

$
  bold("CIR")_(t-1) =
    bold(R)_(t-1) bold(T)_("CIR"_(t-1))^(R_(t-1)) 
$

In explicit form:

$   "CIR"_(t-1) =
  mat(delim: "[", cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                  - sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                  0, 0, 1)
  mat(delim: "[",
    1, 0, 0;
    0, 1, d + b/2;
    0, 0, 1
  )
$

Doing the matrix multiplication, we obtain the intermediate position in explicit form:
$
 bold("CIR")_(t-1) =
  mat(delim: "[", cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1) + (d + b/2) Y_(t-1); 
                  - sin(alpha)_(t-1), cos(alpha)_(t-1), (d + b/2) cos(alpha)_(t-1) + Y_(t-1);
                  0, 0, 1)
$
=== Rotation

Once the intermediate position has been obtained, we can compute the new orientation by applying the angular displacement $theta.alt$ through a rotation matrix.

The corresponding transformation is:

$ 
  bold(T)_("CIR"_t)^("CIR"_(t-1)) = 
     mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1)
$
This rotation updates the robot's orientation without introducing any additional translation.

We can therefore obtain the intermediate rotated position:

$
  bold("CIR")_t =
   bold("CIR")_(t-1) bold(T)_("CIR"_t)^("CIR"_(t-1))
$

in explicit form:

$
  bold("CIR")_t =
  mat(delim: "[", cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1) + (d + b/2) Y_(t-1); 
                  - sin(alpha)_(t-1), cos(alpha)_(t-1), (d + b/2) cos(alpha)_(t-1) + Y_(t-1);
                  0, 0, 1)
    mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 
$

Doing the matrix multiplication, we obtain the intermediate position in explicit form:

#align(center,
  block[
    #set text(size: 0.7em)
  $
    bold("CIR")_t =
    mat(delim: "[", cos(alpha)_(t-1) cos(theta.alt) - sin(alpha)_(t-1) sin(theta.alt), cos(alpha)_(t-1) sin(theta.alt) + sin(alpha)_(t-1) cos(theta.alt), X_(t-1) + (d + b/2) Y_(t-1);  -sin(alpha)_(t-1) cos(theta.alt) - cos(alpha)_(t-1) sin(theta.alt), -sin(alpha)_(t-1) sin(theta.alt) + cos(alpha)_(t-1) cos(theta.alt), (d + b/2) cos(alpha)_(t-1) + Y_(t-1);
                    0, 0, 1)
  $
])

=== Final Translation

Finally, we translate the robot back along the local $y$-axis, using the inverse of the initial translation.

The corresponding transformation is:

$
  bold(T)_(R_t)^("CIR"_ t) =
  
  mat(delim: "[",
    1, 0, 0;
    0, 1, -(d + b/2);
    0, 0, 1
  )
$

The final robot position is therefore obtained by applying this transformation:

$
  bold(R)_t =
  bold(T)_(R_t)^("CIR"_ t) bold("CIR")_t
$

In explicit form:
#align(center,
  block[
    #set text(size: 0.7em)
  $
    bold(R)_t = 
    mat(delim: "[", cos(alpha)_(t-1) cos(theta.alt) - sin(alpha)_(t-1) sin(theta.alt), cos(alpha)_(t-1) sin(theta.alt) + sin(alpha)_(t-1) cos(theta.alt), X_(t-1) + (d + b/2) Y_(t-1);  -sin(alpha)_(t-1) cos(theta.alt) - cos(alpha)_(t-1) sin(theta.alt), -sin(alpha)_(t-1) sin(theta.alt) + cos(alpha)_(t-1) cos(theta.alt), (d + b/2) cos(alpha)_(t-1) + Y_(t-1);
                    0, 0, 1)
    mat(delim: "[",
      1, 0, 0;
      0, 1, -(d + b/2);
      0, 0, 1
    )
  $
  ]
)

Doing the matrix multiplication, we obtain the intermediate position in explicit form:
#align(center,
  block[
    #set text(size: 0.5em)
    
  $
    bold(R)_t =
    mat(delim: "[",
      cos(alpha)_(t-1) cos(theta.alt) - sin(alpha)_(t-1) sin(theta.alt),
      cos(alpha)_(t-1) sin(theta.alt) + sin(alpha)_(t-1) cos(theta.alt),
      X_(t-1) + (d + b/2) Y_(t-1) - (d + b/2)(cos(alpha)_(t-1) sin(theta.alt) + sin(alpha)_(t-1) cos(theta.alt));
      -sin(alpha)_(t-1) cos(theta.alt) - cos(alpha)_(t-1) sin(theta.alt),
      -sin(alpha)_(t-1) sin(theta.alt) + cos(alpha)_(t-1) cos(theta.alt),
      (d + b/2) cos(alpha)_(t-1) + Y_(t-1) - (d + b/2)(-sin(alpha)_(t-1) sin(theta.alt) + cos(alpha)_(t-1) cos(theta.alt));
      0, 0, 1
    ) $
  ]
)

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

The product in explicit form is:
$
  bold(R)_t =
  mat(delim: "[",cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                    - sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                    0, 0, 1)
    mat(delim: "[",
      1, 0, 0;
      0, 1, -(d + b/2);
      0, 0, 1
    )
    mat(delim:"[", cos(theta.alt), sin(theta.alt), 0; - sin(theta.alt), cos(theta.alt), 0; 0, 0, 1) 

    mat(delim: "[",
      1, 0, 0;
      0, 1, (d + b/2);
      0, 0, 1
    )
$


The resulting transformation can be expressed as a single homogeneous transformation matrix, here we compute the steps one by one, 
first we multiply the second and third matrices:
$
  bold(R)_t =
  mat(delim: "[",cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                    - sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                    0, 0, 1)
    mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), 0;
        -sin(theta.alt), cos(theta.alt), -(d + b/2);
        0, 0, 1
    )
    mat(delim: "[",
      1, 0, 0;
      0, 1, (d + b/2);
      0, 0, 1
    )
$

then we multiply the resulting matrix with the last one:
#align(center)[
  #rect(
    inset: 8pt,
    stroke: 0.8pt,
    radius: 3pt,
$
  bold(R)_t =
    cases(
      mat(delim: "[",cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                    sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                    0, 0, 1)
     mat(delim: "[",
        cos(theta.alt) , sin(theta.alt), (d + b/2)sin(theta.alt);
        -sin(theta.alt), cos(theta.alt), (d + b/2)(cos(theta.alt)-1);
        0, 0, 1
      ) quad quad "if" theta.alt != 0,
      mat(delim: "[",cos(alpha)_(t-1), sin(alpha)_(t-1), X_(t-1); 
                    sin(alpha)_(t-1), cos(alpha)_(t-1), Y_(t-1);
                    0, 0, 1)
     mat(delim: "[",
        1, 0 , (d + b/2);
        0, 1, (d + b/2);
        0, 0, 1
      ) quad quad quad quad quad quad quad quad quad " if" theta.alt = 0
    )
$)
]
= Parametric Bayer Filtering