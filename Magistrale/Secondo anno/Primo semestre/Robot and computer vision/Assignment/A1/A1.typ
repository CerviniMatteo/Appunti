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

Using this information, we can compute the distance $d$ from the right wheel to the Instantaneous Center of Rotation (CIR) and the robot's angular displacement $theta.alt$:

$
  cases(
    d = s_"dx" (b/(s_"sx" - s_"dx")),
    theta.alt = (s_"sx" - s_"dx") / b
  )
$

The sign of $theta.alt$ determines the direction of rotation: with the adopted reference frame ($x$ forward, $y$ leftward), a positive value ($s_"sx" > s_"dx"$) corresponds to a clockwise rotation (turning right), while a negative value ($s_"dx" > s_"sx"$) corresponds to a counterclockwise rotation (turning left).

== Elementary Transformations

The objective is to estimate the new robot pose at time $t$, given its previous pose at time $t-1$ and the motion measured by the wheels.

The robot reference frame is defined according to the following configuration in @robot_pose:

#figure(
  image("robot.png", width: 80%),
  caption: "Robot configuration and reference frames",
)<robot_pose>

In this configuration, the $y$-axis is aligned with the wheels' axis (pointing leftward), while the $x$-axis is aligned with the forward direction of the robot. The angular displacement $theta.alt$ is defined according to the direction of rotation shown in the figure. In particular, a positive angular displacement corresponds to a clockwise rotation of the robot reference frame: the $x$-axis moves towards the right, i.e. in the direction opposite to the positive $y$-axis.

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
bold(T)^(W)_(R_0) = bold(I)
$

The pose of the robot at time $t-1$, represented by $(X_(t-1), Y_(t-1), alpha_(t-1))$ with respect to the world reference frame, is expressed as a homogeneous roto-translation matrix:

$
  bold(T)^W_(R_(t-1)) =
  mat(delim: "[",
    cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
    -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
    0, 0, 1
  )
$

The rotational component of this matrix corresponds to a rotation of $-alpha_(t-1)$ with respect to the standard counterclockwise rotation convention. This is consistent with the adopted reference frame, in which positive angular values correspond to clockwise rotations. Therefore, the rotation matrix uses the negative angle.

The angular displacement is obtained from the wheel measurements as:

$
  theta.alt = (s_"sx" - s_"dx") / b
$

where $s_"sx"$ and $s_"dx"$ represent the distances travelled by the left and right wheels, respectively, and $b$ is the distance between the wheels.

When the robot turns right, the left wheel travels a longer arc than the right wheel, hence $s_"sx" > s_"dx"$ and the computed angular displacement is positive. As illustrated in @robot_pose, this corresponds to a clockwise rotation: the forward $x$-axis changes its orientation towards the right, opposite to the positive direction of the $y$-axis. Consequently, the corresponding rotation in the homogeneous transformation matrix is represented by the negative angle.

Conversely, when the robot turns left, the right wheel travels a longer arc, hence $s_"dx" > s_"sx"$ and the computed angular displacement is negative. The resulting negative angular value automatically produces the opposite rotation when used with the same negative-angle convention in the rotation matrix.

Therefore, the sign of the angular displacement obtained from the wheel measurements automatically determines the correct direction of rotation, without requiring any additional sign adjustment. This ensures that the homogeneous transformation consistently represents the robot orientation for both directions of rotation.

=== Translation in the Robot Reference Frame

The first step is to translate the robot's pose from the previous pose at time $t-1$ to the CIR, using a translation along the local $y$-axis.

The turning radius (distance from the robot center to the CIR) is:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $ rho = d + b/2 = s_"dx" (b / (s_"sx" - s_"dx")) + b/2 = (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) $
  )
]

However, for a clockwise turn ($theta.alt > 0$), the CIR lies along the negative local $y$-axis direction; therefore, the corresponding homogeneous transformation is:

$
  bold(T)_("CIR"_(t-1))^(R_(t-1)) =
  mat(delim: "[",
    1, 0, 0;
    0, 1, -rho;
    0, 0, 1
  )
$

=== Rotation

Once we reached the CIR, we rotate the robot around the CIR by the angular displacement $theta.alt$.

The corresponding transformation is:

$ 
  bold(T)_("CIR"_t)^("CIR"_(t-1)) = 
  mat(delim:"[",
    cos(theta.alt), sin(theta.alt), 0;
    -sin(theta.alt), cos(theta.alt), 0;
    0, 0, 1
  )
$

This rotation updates the robot's orientation without introducing any additional translation.

=== Final Translation

Finally, we translate the robot back along the local $y$-axis, using the inverse of the initial translation.

The corresponding transformation is:

$
  bold(T)_(R_t)^("CIR"_t) =
  mat(delim: "[",
    1, 0, 0;
    0, 1, rho;
    0, 0, 1
  )
$

== Odometry Pose Transformations

The robot's motion can be described by combining three elementary transformations: a translation to the instantaneous center of rotation (CIR), a rotation around the CIR, and a translation back to the robot's reference frame.

The complete odometry update is therefore:

$
  bold(T)^W_(R_t) =
  bold(T)^W_(R_(t-1))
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

Multiplying the first translation by the rotation matrix gives:

$
  bold(T)^(R_(t-1))_(R_t) =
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
  #set text(size: 1.15em)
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

The updated robot pose is obtained by composing the relative transformation with the previous world pose:

$
  bold(T)^W_(R_t) =
  bold(T)^W_(R_(t-1))
  bold(T)^(R_(t-1))_(R_t)
$

==== Turning Motion

When the robot is turning ($s_"sx" != s_"dx"$), the relative transformation describes a rotation around the instantaneous center of rotation. By composing the previous robot pose with the relative transformation, we obtain:

#align(center)[
  #set text(size: 1.05em)
  $
    bold(T)^W_(R_t) =
    mat(delim: "[",
      cos(alpha_(t-1)), sin(alpha_(t-1)), X_(t-1);
      -sin(alpha_(t-1)), cos(alpha_(t-1)), Y_(t-1);
      0, 0, 1
    )
    mat(delim: "[",
      cos(theta.alt), sin(theta.alt), rho sin(theta.alt);
      -sin(theta.alt), cos(theta.alt), rho(cos(theta.alt)-1);
      0, 0, 1
    )
  $
]

Expanding the matrix product, we obtain:

#align(center)[
  #set text(size: 0.95em)
  $
    bold(T)^W_(R_t) =
    mat(delim: "[",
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

The rotation components can be simplified using the same trigonometric identities. The transformation matrix can therefore be rewritten in a more compact form:

#align(center)[
  #set text(size: 1.05em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(T)^W_(R_t) =
      mat(delim: "[",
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

From the resulting transformation matrix, we extract the updated robot pose. Its orientation is given by:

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

Substituting the expressions for $rho$ and $theta.alt$ in terms of the control inputs $s_"sx"$ and $s_"dx"$, each component of the next state vector is written explicitly as:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(x)_t =
      mat(
        X_t;
        Y_t;
        alpha_t
      )
      =
      mat(
        X_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (sin(alpha_(t-1) + (s_"sx" - s_"dx") / b) - sin(alpha_(t-1)));
        Y_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (cos(alpha_(t-1) + (s_"sx" - s_"dx") / b) - cos(alpha_(t-1)));
        alpha_(t-1) + (s_"sx" - s_"dx") / b
      )
    $
  )
]

==== Straight Motion

When the robot moves in a straight line ($s_"sx" = s_"dx"$), both wheels travel the same distance, so the difference between their arc lengths is zero. Consequently, the angular displacement is:

$
theta.alt = frac(s_"sx" - s_"dx", b) = 0
$

From the geometric relationship defining the radius of curvature $d = s_"dx" frac(b, s_"sx" - s_"dx")$, as the difference between the wheel displacements approaches zero, the denominator approaches zero and the radius of curvature tends to infinity. In this case, the robot follows a straight trajectory rather than a circular arc.

The relative transformation consequently reduces to a pure translation along the robot's forward direction:

$
  bold(T)^(R_(t-1))_(R_t) =
  mat(delim: "[",
    1, 0, s;
    0, 1, 0;
    0, 0, 1
  )
$

where $s$ is the distance travelled by the robot's center, equal to the distance travelled by either wheel:
#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      s = s_"dx" = s_"sx" = (s_"sx" + s_"dx") / 2
    $
  )
]

By composing the relative transformation with the previous world pose, we obtain:

#align(center)[
  #set text(size: 1.05em)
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
  #set text(size: 1.05em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(T)^W_(R_t) =
      mat(delim: "[",
        cos(alpha_(t-1)), sin(alpha_(t-1)),
        X_(t-1) + s cos(alpha_(t-1));
        -sin(alpha_(t-1)), cos(alpha_(t-1)),
        Y_(t-1) - s sin(alpha_(t-1));
        0, 0, 1
      )
    $
  )
]

Therefore, in the rectilinear case, the updated state vector in terms of the wheel arcs is:

#align(center)[
  #set text(size: 1.05em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(x)_t =
      mat(
        X_t;
        Y_t;
        alpha_t
      )
      =
      mat(
        X_(t-1) + (s_"sx" + s_"dx") / 2 cos(alpha_(t-1));
        Y_(t-1) - (s_"sx" + s_"dx") / 2 sin(alpha_(t-1));
        alpha_(t-1)
      )
    $
  )
]

=== Updated Robot Pose

In both cases, the updated robot pose can be extracted from the resulting homogeneous transformation matrix. Its general form is:

#align(center)[
  #set text(size: 1.15em)
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(T)^W_(R_t) =
      mat(delim: "[",
        cos(alpha_t), sin(alpha_t), X_t;
        -sin(alpha_t), cos(alpha_t), Y_t;
        0, 0, 1
      )
    $
  )
]

#pagebreak()
= System Equations for Pose Estimation

To estimate the robot's pose over time within a Bayesian filtering framework (such as the Extended Kalman Filter, EKF), we formalize the non-linear *state transition model* and *measurement model*.

The objective is to combine two sources of information affected by uncertainty:
- *Odometric data:* provides information about the relative motion of the robot between consecutive time instants via the wheel arcs $s_"sx"$ and $s_"dx"$.
- *Camera measurements:* provides information about the robot's absolute position and orientation with respect to the world reference frame via image coordinates.

== System Configuration and Inputs

We assume that:
- The robot moves on a 2D horizontal plane ($z_w = 0$).
- The robot is equipped with two colored blobs, which can be detected by the camera.
- The first point $P_1$ coincides with the origin of the robot reference frame.
- The second point $P_2$ is located at a known distance $l$ from $P_1$, along the robot's forward axis $x_r$.
- A fixed downward-looking camera observes the robot from above. Its projection centre is located at a known height $h$ above the world origin.
- The camera optical axis is perfectly aligned with the $z_w$ axis, while its image axes $(u, v)$ are aligned with $(x_w, -y_w)$.

The system parameters and inputs consist of:
- *System parameters:*
  + Camera focal length $f$ and height $h$.
  + Robot wheel baseline $b$.
  + Known distance $l$ between the two robot points $P_1$ and $P_2$.
  + Initial guess of the robot pose with respect to the world reference frame.
- *System control and sensor measurements:*
  + Control input vector $bold(u)_t = mat(s_"sx"; s_"dx")$, consisting of the odometric arcs traveled by the left and right wheels from $t-1$ to $t$.
  + Measurement vector $bold(z)_t = mat(u_(1,t); v_(1,t); u_(2,t); v_(2,t))$, consisting of the 2D image coordinates (in pixels) of the two detected points $p_1=(u_1,v_1)$ and $p_2=(u_2,v_2)$.

== State Transition Equation (Odometry Model)

The previous robot pose is represented by the state vector:

$
bold(x)_(t-1) =
mat(
  X_(t-1);
  Y_(t-1);
  alpha_(t-1)
)
$

and the control input vector at time $t$ is given by the wheel displacements:

$
bold(u)_t =
mat(
  s_"sx";
  s_"dx"
)
$

Since the odometric motion model is non-linear, the deterministic state transition is represented by the function $ bold(g)(bold(u)_t, bold(x)_(t-1)) $ that maps the previous robot pose and the control input to the predicted current robot pose $overline(bold(x))_t$:

$
  overline(bold(x))_t = bold(g)(bold(u)_t, bold(x)_(t-1))
$

Expanding the state and control vectors explicitly, the transition function takes the form:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t =
      bold(g)(
        underbrace(
          mat(s_"sx"; s_"dx"),
          bold(u)_t
        ),
         underbrace(
          mat(X_(t-1); Y_(t-1); alpha_(t-1)),
          bold(x)_(t-1)
        )
      )
    $
  )
]

In expanded component form, for the generic rototranslation case ($s_"sx" != s_"dx"$), each component of the predicted next state is given by:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      mat(
        overline(X)_t;
        overline(Y)_t;
        overline(alpha)_t
      )
      =
      mat(
        X_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (sin(alpha_(t-1) + (s_"sx" - s_"dx") / b) - sin(alpha_(t-1)));
        Y_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (cos(alpha_(t-1) + (s_"sx" - s_"dx") / b) - cos(alpha_(t-1)));
        alpha_(t-1) + (s_"sx" - s_"dx") / b
      )
    $
  )
]

In the particular case of rectilinear motion ($s_"sx" = s_"dx"$), the state transition reduces to:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      mat(
        overline(X)_t;
        overline(Y)_t;
        overline(alpha)_t
      )
      =
      mat(
        X_(t-1) + (s_"sx" + s_"dx") / 2 cos(alpha_(t-1));
        Y_(t-1) - (s_"sx" + s_"dx") / 2 sin(alpha_(t-1));
        alpha_(t-1)
      )
    $
  )
]
In expanded component form, for the generic rototranslation case ($s_"sx" != s_"dx"$):

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      mat(
        overline(X)_t;
        overline(Y)_t;
        overline(alpha)_t
      )
      =
      mat(
        X_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (sin(alpha_(t-1) + (s_"sx" - s_"dx") / b) - sin(alpha_(t-1)));
        Y_(t-1) + (b (s_"sx" + s_"dx")) / (2 (s_"sx" - s_"dx")) (cos(alpha_(t-1) + (s_"sx" - s_"dx") / b) - cos(alpha_(t-1)));
        alpha_(t-1) + (s_"sx" - s_"dx") / b
      )
    $
  )
]

In the particular case of rectilinear motion ($s_"sx" = s_"dx"$), the state transition reduces to:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      mat(
        overline(X)_t;
        overline(Y)_t;
        overline(alpha)_t
      )
      =
      mat(
        X_(t-1) + (s_"sx" + s_"dx") / 2 cos(alpha_(t-1));
        Y_(t-1) - (s_"sx" + s_"dx") / 2 sin(alpha_(t-1));
        alpha_(t-1)
      )
    $
  )
]

To account for the uncertainties affecting the odometric actuators the state transition is extended with additive noise terms.

Including the state transition noise $bold(epsilon)_t$, the state transition equation becomes:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(x))_t = bold(g)(bold(u)_t, bold(x)_(t-1)) + bold(epsilon)_t
    $
  )
]

where $bold(epsilon)_t$ represents the process noise affecting the state prediction, modeled as a zero-mean multivariate Gaussian random vector with covariance matrix $bold(R)_t$:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(epsilon)_t tilde cal(N)(bold(0), bold(R)_t)
    $
  )
]

Assuming that the uncertainties along the three state degrees of freedom ($X_t, Y_t, alpha_t$) are mutually uncorrelated, $bold(R)_t$ is modeled as a $3 times 3$ diagonal covariance matrix:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(R)_t = mat(delim: "[",
        sigma_(x)^2, 0, 0;
        0, sigma_(y)^2, 0;
        0, 0, sigma_(alpha)^2
      )
    $
  )
]



== Measurement Equation (Camera Model)

The camera detects two colored points rigidly attached to the robot body. In homogeneous coordinates with respect to the robot reference frame, the two points are:

$
P_1^R = mat(0; 0; 1)
quad
P_2^R = mat(l; 0; 1)
$

Given the current robot state $bold(x)_t = mat(X_t; Y_t; alpha_t)$, the robot-to-world homogeneous transformation is:

$
bold(T)_(R_t)^W =
mat(delim: "[",
  cos(alpha_t), sin(alpha_t), X_t;
  -sin(alpha_t), cos(alpha_t), Y_t;
  0, 0, 1
)
$

Applying this transformation to $P_1^R$ and $P_2^R$ yields their planar coordinates in the world reference frame ($z_w = 0$):

$
mat(
  x_(1,t)^W;
  y_(1,t)^W;
  1
)
=
bold(T)_(R_t)^W mat(0; 0; 1)
=
mat(
  X_t;
  Y_t;
  1
)
$

$
mat(
  x_(2,t)^W;
  y_(2,t)^W;
  1
)
=
bold(T)_(R_t)^W mat(l; 0; 1)
=
mat(
  X_t + l cos(alpha_t);
  Y_t - l sin(alpha_t);
  1
)
$

The pinhole camera projection model relates the 3D world coordinates $(x_w, y_w, z_w)$ of an observed point to its 2D image coordinates $(u, v)$ in pixels:

$
u = f frac(x_w, h - z_w)
quad
v = -f frac(y_w, h - z_w)
$

Since both points lie on the motion plane $z_w = 0$, the projection equations simplify to:

$
u_(i,t) = frac(f, h) x_(i,t)^W
quad
v_(i,t) = -frac(f, h) y_(i,t)^W
quad "for" i in {1, 2}
$

Substituting the world coordinates of $P_1$ and $P_2$ into the camera projection equations, we obtain the expected measurement vector $overline(bold(z))_t = bold(h)(bold(x)_t)$ directly in image coordinates (pixels) as an analytical function of the current state components:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(z))_t = bold(h)(overline(bold(x))_t) =
      mat(
        u_(1,t);
        v_(1,t);
        u_(2,t);
        v_(2,t)
      )
      =
      mat(
        frac(f, h) X_t;
        -frac(f, h) Y_t;
        frac(f, h) (X_t + l cos(alpha_t));
        -frac(f, h) (Y_t - l sin(alpha_t))
      )
    $
  )
]

This measurement equation holds identically for both turning and straight motion, as the rigid geometry of the two points in the robot frame is invariant.

To account for the uncertainties affecting the sensor measurements, the measurement models is extended with additive noise terms.

Including the measurement noise $bold(delta)_t$, the actual sensor measurement vector $bold(z)_t = mat(u_(1,t); v_(1,t); u_(2,t); v_(2,t))$ is related to the current robot state by:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      overline(bold(z))_t = bold(h)(overline(bold(x))_t) + bold(delta)_t
    $
  )
]

where $bold(h)(bold(x)_t)$ is the measurement function predicting the image coordinates (in pixels), and $bold(delta)_t$ is the measurement noise vector, assumed to be zero-mean Gaussian with covariance matrix $bold(Q)_t$:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(delta)_t tilde cal(N)(bold(0), bold(Q)_t)
    $
  )
]

The matrix $bold(Q)_t$ accounts for both the intrinsic camera noise and the image-processing uncertainty in localizing the two colored points. Since the two points occupy distinct regions of the image plane and the horizontal ($u$) and vertical ($v$) pixel errors are assumed uncorrelated, $bold(Q)_t$ is a $4 times 4$ diagonal matrix:

#align(center)[
  #rect(
    inset: 12pt,
    stroke: 0.8pt,
    radius: 3pt,
    $
      bold(Q)_t = mat(delim: "[",
        sigma_u^2, 0, 0, 0;
        0, sigma_v^2, 0, 0;
        0, 0, sigma_u^2, 0;
        0, 0, 0, sigma_v^2
      )
    $
  )
]