#import "@preview/scholia:0.1.0": *
#show: scholia.with()
#show math.equation.where(block: true): it => align(center, it)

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
    theta.alt = (s_"sx" - s_"dx") / b
  )
$

The sign of $theta.alt$ determines the direction of rotation: a positive value corresponds to a counterclockwise rotation, while a negative value corresponds to a clockwise rotation.



== Elementary Transformations

The objective is to estimate the new robot pose at time $t$, given its
previous pose at time $t-1$ and the motion measured by the wheels.

The robot reference frame is defined according to the following
configuration in @robot_pose:

#figure(
  image("robot.png"),
  caption: "Robot configuration and reference frames",
)<robot_pose>

In this configuration, the $y$-axis is aligned with the wheels' axis,
while the $x$-axis is aligned with the forward direction of the robot.
The angular displacement $theta.alt$ is defined according to the
direction of rotation shown in the figure. In particular, a positive
angular displacement corresponds to a clockwise rotation of the robot
reference frame: the $x$-axis moves towards the right, i.e. in the
direction opposite to the positive $y$-axis.

The pose of the robot at time $t-1$, represented by
$(X_(t-1), Y_(t-1), alpha_(t-1))$ with respect to the world reference
frame, is expressed as a homogeneous roto-translation matrix:

$
  bold(T)^W_(R_(t-1)) =
  mat(delim: "[",
    cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
    -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
    0, 0, 1
  )
$

The rotational component of this matrix corresponds to a rotation
of $-alpha_(t-1)$ with respect to the standard counterclockwise
rotation convention. This is consistent with the adopted reference
frame, in which positive angular values correspond to clockwise
rotations. Therefore, the rotation matrix uses the negative angle.

The angular displacement is obtained from the wheel measurements as:

$
  theta.alt = (s_"sx" - s_"dx") / b
$

where $s_"sx"$ and $s_"dx"$ represent the distances travelled by the
left and right wheels, respectively, and $b$ is the distance between
the wheels.

When the robot turns right, the left wheel travels a longer arc than
the right wheel, hence $s_"sx" > s_"dx"$ and the computed angular
displacement is positive. As illustrated in @robot_pose, this
corresponds to a clockwise rotation: the forward $x$-axis changes
its orientation towards the right, opposite to the positive
direction of the $y$-axis. Consequently, the corresponding rotation
in the homogeneous transformation matrix is represented by the
negative angle.

Conversely, when the robot turns left, the right wheel travels a
longer arc, hence $s_"dx" > s_"sx"$ and the computed angular
displacement is negative. The resulting negative angular value
automatically produces the opposite rotation when used with the
same negative-angle convention in the rotation matrix.

Therefore, the sign of the angular displacement obtained from the
wheel measurements automatically determines the correct direction
of rotation, without requiring any additional sign adjustment.
This ensures that the homogeneous transformation consistently
represents the robot orientation for both directions of rotation.


=== Translation in the Robot Reference Frame

The first step is to translate the robot's pose from the previous pose at time $t-1$ to the CIR, using a translation along the local $y$-axis.

The translation distance is:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
$ rho = d + b/2 $
  )
]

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

== Odometry pose transformations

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
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    bold(T)^(R_(t-1))_(R_t) =
    mat(delim: "[",
      cos(theta.alt), sin(theta.alt), rho sin(theta.alt);
      -sin(theta.alt), cos(theta.alt), rho(cos(theta.alt) - 1);
      0, 0, 1
    )
  $
  )
]


=== Computing the Robot Pose in the World Frame

The updated robot pose is obtained by composing the relative
transformation with the previous world pose:

$
  bold(T)^W_(R_t) =
  bold(T)^W_(R_(t-1))
  bold(T)^(R_(t-1))_(R_t)
$

==== Turning Motion

When the robot is turning, the relative transformation describes
a rotation around the instantaneous center of rotation. By
composing the previous robot pose with the relative transformation,
we obtain:

#align(center)[
  #set text(size: 1.1em)
  $
    bold(T)^W_(R_t) =
    mat(
      cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
      -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
      0, 0, 1
    )
    mat(
      cos(theta.alt), sin(theta.alt), rho sin(theta.alt);
      -sin(theta.alt), cos(theta.alt), rho(cos(theta.alt)-1);
      0, 0, 1
    )
  $
]

Expanding the matrix product, we obtain:

#align(center)[
  #set text(size: 1em)
  $
    bold(T)^W_(R_t) =
    mat(
      cos(alpha_(t-1)) cos(theta.alt) - sin(alpha_(t-1)) sin(theta.alt),
      cos(alpha_(t-1)) sin(theta.alt) + sin(alpha_(t-1)) cos(theta.alt),
      X_t;
      -sin(alpha_(t-1)) cos(theta.alt) - cos(alpha_(t-1)) sin(theta.alt),
      -sin(alpha_(t-1)) sin(theta.alt) + cos(alpha_(t-1)) cos(theta.alt),
      Y_t;
      0, 0, 1
    )
  $
]

Using the trigonometric identities for the sine and cosine of a sum we can simplify the expressions for the updated position.

For the $X$ coordinate:

$
X_t = X_(t-1) + rho (
  cos(alpha_(t-1)) sin(theta.alt)
  + sin(alpha_(t-1)) (cos(theta.alt)-1)
)
$

#align(center)[
#rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,  
$
X_t = X_(t-1) + rho (
  sin(alpha_(t-1) + theta.alt)
  - sin(alpha_(t-1))
)
$
)
]

Similarly, for the $Y$ coordinate:

$
Y_t = Y_(t-1) + rho (
  -sin(alpha_(t-1)) sin(theta.alt)
  + cos(alpha_(t-1)) (cos(theta.alt)-1)
)
$
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
$
Y_t = Y_(t-1) + rho (
  cos(alpha_(t-1) + theta.alt)
  - cos(alpha_(t-1))
)
$
)
]

The rotation components can be simplified using the same
trigonometric identities. The transformation matrix can therefore
be rewritten in a more compact form:
#align(center)[
  #set text(size: 1.1em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    bold(T)^W_(R_t) =
    mat(
      cos(alpha_(t-1) + theta.alt),
      sin(alpha_(t-1) + theta.alt),
      X_t;
      -sin(alpha_(t-1) + theta.alt),
      cos(alpha_(t-1) + theta.alt),
      Y_t;
      0, 0, 1
    )
  $
  )
]

The translation components can also be expressed in a more compact
form by applying the same trigonometric identities:

#align(center)[
  #set text(size: 1.1em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    mat(X_t; Y_t) =
    mat(
      X_(t-1) + rho (sin(alpha_(t-1) + theta.alt) - sin(alpha_(t-1)));
      Y_(t-1) + rho (cos(alpha_(t-1) + theta.alt) - cos(alpha_(t-1)))
    )
  $
  )
]

From the resulting transformation matrix, we can extract the
updated robot pose. Its orientation is given by:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    alpha_t = alpha_(t-1) + theta.alt
  $
  )
]

Therefore, the updated robot pose is:

#align(center)[
  $
    bold(x)_t =
    mat(
      X_t;
      Y_t;
      alpha_t
    )
  $
]

==== Straight Motion

When the robot moves in a straight line, both wheels travel
the same distance, so the difference between their arc lengths
is zero. Consequently, the angular displacement is:

$
theta.alt = frac(s_"sx" - s_"dx", b) = 0
$

From the geometric relationship defining the radius of
curvature:

$
d = s_"dx" frac(b, s_"sx" - s_"dx")
$

as the difference between the wheel displacements approaches
zero, the denominator approaches zero and the radius of
curvature tends to infinity. In this case, the robot follows
a straight trajectory rather than a circular arc.

Therefore, the robot follows a straight trajectory rather
than a circular arc.

The relative transformation consequently reduces to a pure
translation along the robot's forward direction:

$
  bold(T)^(R_(t-1))_(R_t) =
  mat(delim: "[",
    1, 0, s;
    0, 1, 0;
    0, 0, 1
  )
$

where $s$ is the distance travelled by the robot's center,
equal to the distance travelled by either wheel:
#align(center)[
#rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
$

  s = s_"dx" = s_"sx"
$
)
]

By composing the relative transformation with the previous world
pose, we obtain:

#align(center)[
  #set text(size: 1.1em)
  $
    bold(T)^W_(R_t) =
    mat(delim: "[",
      cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
      -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
      0, 0, 1
    )
    mat(delim: "[",
      1, 0, s;
      0, 1, 0;
      0, 0, 1
    )
  $
]

Expanding the matrix product, the updated transformation becomes:

#align(center)[
  #set text(size: 1.1em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    bold(T)^W_(R_t) =
    mat(
      cos(alpha_(t-1)), sin(alpha_(t-1)),
      X_(t-1) + s cos(alpha_(t-1));
      -sin(alpha_(t-1)), cos(alpha_(t-1)),
      Y_(t-1) - s sin(alpha_(t-1));
      0, 0, 1
    )
  $
  )
]

Since there is no rotation, the robot orientation remains unchanged:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    alpha_t = alpha_(t-1)
  $
  )
]

The updated position is given by the translation component:

#align(center)[
  #set text(size: 1.1em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
  $
    mat(delim: "[", X_t; Y_t) =
    mat(delim: "[",
      X_(t-1) + s cos(alpha_(t-1));
      Y_(t-1) - s sin(alpha_(t-1))
    )
  $
  )
]

=== Updated Robot Pose

In both cases, the updated robot pose can be extracted from the
resulting homogeneous transformation matrix. Its general form is:

#align(center)[
  #set text(size: 1.2em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(T)^W_(R_t) =
      mat(
        cos(alpha_t), sin(alpha_t), X_t;
        -sin(alpha_t), cos(alpha_t), Y_t;
        0, 0, 1
      )
    $
  )
]
#pagebreak()
= Parametric Extended Bayes Filtering

To estimate the robot's pose over time, we can use a parametric approach based on the Kalman filter.

However, the standard Kalman filter is designed for linear systems. Since the robot's motion model is generally non-linear, we need the extended version, the *Extended Kalman Filter (EKF)*.

The objective is to combine two sources of information:

- *Odometric data:* provides information about the relative motion of the robot between consecutive time instants.
- *Camera measurements:* provides information about the robot's absolute position and orientation with respect to the world reference frame.

both of them affected by uncertainty and captured at the same time instant $t$.
== System Configuration and Inputs

We assume that:

- The robot moves on a 2D plane.
- The robot is equipped with two colored blobs, which can be detected by the camera.
- The first point $P_1$ coincides with the origin of the robot reference frame.
- The second point $P_2$ is located at a known distance $d$ from $P_1$, along the robot's forward axis $x_r$.
- A fixed camera observes the robot from above. Its projection centre is located at a known height $h$ above the world origin.
- The camera optical axis is perfectly aligned with the $z_w$ axis, while its image axes are aligned with the world axes.

The system inputs consist of:

- *System configuration:*
  + Camera position with respect to the world reference frame.
  + Camera focal length $f$ and height $h$.
  + Known distance $d$ between the two robot points.
  + Initial guess of the robot pose with respect to the world reference frame.

- *Sensor measurements:*
  + Odometric data, describing the relative motion between two consecutive robot poses.
  + Image data, consisting of the image coordinates of the two detected points, $p_1=(u_1,v_1)$ and $p_2=(u_2,v_2)$, acquired at the same time as the odometric measurements.

== Robot Pose Representation

The robot configuration is represented by the state vector:

$
bold(x)_t = mat(
  X_t;
  Y_t;
  alpha_t
)
$

where $X_t$ and $Y_t$ represent the robot position in the world reference frame, while $alpha_t$ represents its orientation. All angles follow the adopted clockwise-positive convention.

The corresponding homogeneous transformation is:

$
bold(T)^(W)_(R_t) =
mat(delim:"[",
  cos alpha_t, sin alpha_t, X_t;
  -sin alpha_t, cos alpha_t, Y_t;
  0, 0, 1
)
$

At time $t=0$, we assume that the world reference frame coincides with the initial robot reference frame. Therefore:

$
bold(T)^(W)_(R_0) = I
$


== Odometry Motion Model

The odometry motion model computes the probability of reaching a hypothesized successor pose given the initial pose and the relative odometry measurements:

$
p(bold(x)_t | bold(u)_t, bold(x)_(t-1))
$

The model first extracts the relative motion parameters from the odometry measurements. It then computes the corresponding motion parameters implied by the initial and hypothesized successor poses. By comparing these two sets of parameters, it evaluates the likelihood of the hypothesized motion.

=== State Representation

The robot pose in the world reference frame is represented by the state vector:

$
bold(x)_t =
mat(
  X_t;
  Y_t;
  alpha_t
)
$

where $X_t$ and $Y_t$ represent the robot position and $alpha_t$ its orientation.

The odometric measurements provide the relative transformation between two consecutive robot poses. By composing this transformation with the previous robot pose, we can determine the updated robot pose in the world reference frame.

=== Odometric Motion

The resulting state transition equations depend on the type of motion performed by the robot.

==== Turning Motion

When the robot performs a turning motion, its trajectory is modelled as an arc of a circle. The relative motion is described by the rotation angle $theta.alt$ and the turning radius $rho$.

The updated position is given by:

#align(center)[
  #set text(size: 1.1em)
  $
    mat(delim: "[", X_t; Y_t) =
    mat(delim: "[",
      X_(t-1) + rho (
        sin(alpha_(t-1) + theta.alt)
        - sin(alpha_(t-1))
      );
      Y_(t-1) + rho (
        cos(alpha_(t-1) + theta.alt)
        - cos(alpha_(t-1))
      )
    )
  $
]

The updated orientation is:

$
alpha_t = alpha_(t-1) + theta.alt
$

Therefore, the prediction of the updated robot pose is:

 $
    overline(bold(x))_t =
    mat(
      X_t;
      Y_t;
      alpha_(t-1) + theta.alt
    )
  $

in expanded form:


#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t =
      mat(
        X_(t-1) + rho (
        sin(alpha_(t-1) + theta.alt)
        - sin(alpha_(t-1))
      );
      Y_(t-1) + rho (
        cos(alpha_(t-1) + theta.alt)
        - cos(alpha_(t-1))
      );
        alpha_(t-1) + theta.alt
      )
    $
  )
]
==== Straight Motion

When the robot moves in a straight line, the angular displacement is zero and the distance travelled by the robot's center is:

$
s = s_"dx" = s_"sx"
$

The updated position is:

#align(center)[
  #set text(size: 1.1em)
  $
    mat(delim: "[", X_t; Y_t) =
    mat(delim: "[",
      X_(t-1) + s cos(alpha_(t-1));
      Y_(t-1) - s sin(alpha_(t-1))
    )
  $
]

Since there is no rotation, the robot orientation remains unchanged:

$
alpha_t = alpha_(t-1)
$

Therefore, the prediction of the updated robot pose is:

#align(center)[
  #set text(size: 1.1em)
  $
    mat(delim: "[", X_t; Y_t) =
    mat(delim: "[",
      X_(t-1);
      Y_(t-1);
      alpha_(t-1)
    )
  $
]

In expanded form:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t =
      mat(
        X_(t-1) + s cos(alpha_(t-1));
        Y_(t-1) - s sin(alpha_(t-1));
        alpha_(t-1)
      )
    $
  )
]

=== State Transition Function

The previous robot pose is represented by:

$
bold(x)_(t-1) =
mat(
  X_(t-1);
  Y_(t-1);
  alpha_(t-1)
)
$

The control input contains the relative motion parameters obtained from the odometric measurements:

- For turning motion, the control input is represented by:

  #align(center)[
    #rect(
      inset: 12pt,
      stroke: 0.8pt,
      radius: 3pt,
      $
        bold(u)_t =
        mat(
          rho (sin(theta.alt));
          rho (cos(theta.alt) - 1);
          theta.alt
        )
      $
    )
  ]

- For straight motion, the control input is represented by:

  #align(center)[
    #rect(
      inset: 12pt,
      stroke: 0.8pt,
      radius: 3pt,
      $
        bold(u)_t =
        mat(
          s;
          0;
          0
        )
      $
    )
  ]

Since the odometric motion model is non-linear, it can be represented by a function $g$ that maps the previous robot pose and the control input to the current robot pose:


  $
    overline(bold(x))_t =
    g(
      bold(u)_t,
      bold(x)_(t-1)
    )
$

where:

- $bold(x)_(t-1)$ is the previous robot pose in the world reference frame, representing the system state at time $t-1$.
- $bold(u)_t$ contains the relative odometric motion parameters, representing the control input at time $t$.
- $g$ is the non-linear state transition function that predicts the robot pose at time $t$.
The formulation in expanded form for the different types of motion is:
- For turning motion:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t =
      g(underbrace(mat(rho (sin(theta.alt));
          rho (cos(theta.alt) - 1);
          theta.alt),
          bold(u)_t
      ),     
        underbrace(
          mat(X_(t-1);
           Y_(t-1);
           alpha_(t-1)),
           bold(x)_(t-1))
      )
    $
  )
]
- For straight motion:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t =
      g(underbrace(mat(s;0;0),
          bold(u)_t
      ),     
        underbrace(
          mat(X_(t-1);
           Y_(t-1);
           alpha_(t-1)),
           bold(x)_(t-1))
      )
    $
  )
]
== Camera Measurement Model

The camera detects two colored points belonging to the robot.

Each point is represented by 3D coordinates in the world reference
frame and by 2D image coordinates:

$
P_1^W = (x_1^W,y_1^W,z_1^W)
quad
P_2^W = (x_2^W,y_2^W,z_2^W)
$

$
p_1 = (u_1,v_1)
quad
p_2 = (u_2,v_2)
$

The first point $P_1$ coincides with the origin of the robot
reference frame, while the second point $P_2$ is located at a
known distance $l$ along the robot's forward axis:

$
P_1^R = mat(0;0;0)
quad
P_2^R = mat(l;0;0)
$

Since the robot moves on a 2D plane, both points have
$z_w=0$. Their world coordinates are obtained through the
robot-to-world transformation.

The camera projection model relates the 3D world coordinates
of the observed points to their 2D image coordinates:

$
u = f frac(x_w, h-z_w)
quad
v = -f frac(y_w, h-z_w)
$

By inverting these equations, the camera software can convert
image coordinates into metric coordinates in the world reference
frame:

$
x_w = frac(u(h-z_w),f)
quad
y_w = -frac(v(h-z_w),f)
$

Since both observed points lie on the ground plane, $z_w=0$.
Consequently, the camera measurements can be expressed directly
in metric coordinates:

$
overline(bold(z))_(i,t) =
mat(
  (h u_(i,t))/f;
  -(h v_(i,t))/f
)
=
mat(
  x_(i,t)^W;
  y_(i,t)^W
)
$

By combining the observations of the two points, we obtain the
complete measurement vector:

#align(center)[
   #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,

$
overline(bold(z))_t =
mat(
  x_(1,t)^W;
  y_(1,t)^W;
  x_(2,t)^W;
  y_(2,t)^W
)
$
)
]

These measurements provide information about the robot's
position and orientation in the world reference frame.

To compare the camera measurements with the odometric estimate,
we need to predict the world coordinates of the two observed
points from the robot pose.

The prediction of therobot state is represented by its 2D pose:

#align(center)[
   #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
$
overline(bold(x))_t =
mat(
  x_t;
  y_t;
  alpha_t
)
$
   )
]

We represent the two points in homogeneous coordinates in the
robot reference frame, starting from the robot origin:

$
P_1^R = mat(0;0;1)
quad
P_2^R = mat(l;0;1)
$

The robot-to-world transformation is defined as:

$
T_R^W =
mat(
  cos(alpha_t), sin(alpha_t), x_t;
  -sin(alpha_t), cos(alpha_t), y_t;
  0, 0, 1
)
$

Applying this transformation to the first point gives its
expected world coordinates:

$
mat(
  x_(1,t)^W;
  y_(1,t)^W;
  1
)
=
T_R^W mat(0;0;1)
=
mat(
  x_t;
  y_t;
  1
)
$

The second point moves together with the robot and therefore
its world coordinates depend on both the robot position and
orientation:

$
mat(
  x_(2,t)^W;
  y_(2,t)^W;
  1
)
=
T_R^W mat(l;0;1)
=
mat(
  x_t + l cos(alpha_t);
  y_t - l sin(alpha_t);
  1
)
$

In expanded form the measurement vector is:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(z))_t =
      mat(
        x_t;
        y_t;
        x_t + l cos(alpha_t);
        y_t - l sin(alpha_t)
      )
    $
  )
]

We can therefore define the measurement function *h* as a mapping
from the robot pose to the expected camera measurements:


#align(center)[
   #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(z))_t = h(overline(bold(x))_t)
    $
   )
]  

and in expanded form is:


#align(center)[
   #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(z))_t = h(mat(
        x_t;
        y_t;
        alpha_t
      ))
    $
   )
]  

This measurement function applies to both turning and straight
motion. During straight motion, the robot orientation remains
unchanged, while during turning motion it changes. In both cases,
the relative position of the two observed points in the robot
reference frame remains constant.

The function therefore predicts the world coordinates of the two
observed points based on the current robot pose estimate.

== Robot belief update equations

The robot belief update is performed in two main steps: prediction and correction.

The correction equations are derived from the standard Kalman filter equations, adapted to the non-linear case through linearization.

=== Prediction Step

The odometry provides the relative motion estimate $u_t$, which is used to predict the robot's new pose:
$
  overline(bold(x))_t = mat(x_t; y_t; alpha_t)
$

#align(center)[
  #rect(inset: 12pt, stroke: 0.8pt, radius: 3pt)[
    $
      bold(overline(x))_t = g(bold(u_t), bold(x_(t-1)))) + epsilon_t
    $
  ]
]

where $epsilon_t$ represents the state transition noise, assumed to be Gaussian with zero mean and covariance $R_t$:

#align(center)[
  #rect(inset: 12pt, stroke: 0.8pt, radius: 3pt)[
    $ epsilon_t approx N(0, R_t) $
  ]
]

The covariance matrix $R_t$ represents the uncertainty associated with the odometric motion. Since the differential-drive robot has two translational displacements and one angular displacement, we assume three independent motion errors. Therefore, $R_t$ is a diagonal covariance matrix:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      R_t = mat(delim:"[",
        sigma_"r1"^2, 0, 0;
        0, sigma_"r2"^2, 0;
        0, 0, sigma_"r3"^2
      )
    $
  )
]

=== Correction Step

The camera detects two points rigidly attached to the robot and provides the measurement vector $bold(z)_t$:

$
overline(bold(z))_t =
mat(
  x_"1,t"^W;
  y_"1,t"^W;
  x_"2,t"^W;
  y_"2,t"^W
)
$

The measurement equation is:

#align(center)[
  #rect(inset: 12pt, stroke: 0.8pt, radius: 3pt)[
    $ overline(bold(z))_t = h(overline(bold(x)_t)) + delta_t $
  ]
]

where $h$ is the measurement function that predicts the camera measurements from the robot pose, and $delta_t$ represents the measurement noise, assumed to be Gaussian with zero mean and covariance $Q_t$:

#align(center)[
  #rect(inset: 12pt, stroke: 0.8pt, radius: 3pt)[
    $ delta_t approx N(0, Q_t) $
  ]
]

The covariance matrix $Q_t$ accounts for both the intrinsic camera measurement noise and the uncertainty associated with the software identification of the two colored points.

Since the two colored points occupy distinct, non-overlapping image regions, their identification processes are assumed to be independent. Furthermore, assuming that the horizontal and vertical measurement errors are uncorrelated, the covariance matrix is diagonal:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      Q_t = mat(delim:"[",
        sigma_"q_u"^2, 0, 0, 0;
        0, sigma_"q_v"^2, 0, 0;
        0, 0, sigma_"q_u"^2, 0;
        0, 0, 0, sigma_"q_v"^2
      )
    $
  )
]