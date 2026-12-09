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

where $X_t$ and $Y_t$ represent the robot position in the world reference frame, while $alpha_t$ represents its orientation.

The corresponding homogeneous transformation is:

$
bold(T)^(W)_(R_t) =
mat(delim:"[",
  cos alpha_t, -sin alpha_t, X_t;
  sin alpha_t, cos alpha_t, Y_t;
  0, 0, 1
)
$

At time $t=0$, we assume that the world reference frame coincides with the initial robot reference frame. Therefore:

$
bold(T)^(W)_(R_0) = I
$

== Odometric Motion Model

The odometric system provides the relative transformation between two consecutive robot poses:

$
bold(T)^(R_(t-1))_(R_t)
$

The updated robot pose in the world reference frame is obtained by composing the relative transformation with the previous pose:

$
bold(T)^(W)_(R_t) =
bold(T)^(W)_(R_(t-1))
dot
bold(T)^(R_(t-1))_(R_t)
$

This transformation provides the odometric estimate of the robot pose at the current time.

Since odometry is affected by measurement errors and integration inaccuracies, the estimated pose becomes increasingly uncertain over time. Camera measurements can therefore be used to correct the odometric estimate.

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
known distance $d$ along the robot's forward axis:

$
P_1^R = mat(0;0;0)
quad
P_2^R = mat(d;0;0)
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

By inverting these equations, the camera software can convert image coordinates into metric coordinates in the world reference frame:

$
x_w = frac(h,u)(f)
quad
y_w = -frac(h,v)(f)
$

Consequently, the camera measurements can be expressed directly in metric coordinates:

$
bold(z)_(i,t) =
mat(
  frac(h u_(i,t),f);
  -frac(h v_(i,t),f)
)
= mat(
  x_(i,t)^W;
  y_(i,t)^W
)
$

By combining the observations of the two points, we obtain the complete measurement vector:

$
bold(z)_t =
mat(delim: "[", x_(1,t)^W; y_(1,t)^W; x_(2,t)^W; y_(2,t)^W
)
$

These measurements provide information about the robot's position and orientation in the world reference frame.

== Measurement Noise Covariance

The camera measurements are affected by uncertainty, mainly due to image acquisition, pixel quantization and blob detection inaccuracies.

Assuming that the image coordinates of the two detected points are independent, their measurement noise covariance matrix is diagonal.

If the pixel measurement variances are denoted by $sigma_(u_1)^2$, $sigma_(v_1)^2$, $sigma_(u_2)^2$ and $sigma_(v_2)^2$, the covariance matrix in metric coordinates is:

$
bold(Q)_t =
mat(
  frac(h^2,sigma_(u_1)^2)(f^2), 0, 0, 0;
  0, frac(h^2,sigma_(v_1)^2)(f^2), 0, 0;
  0, 0, frac(h^2,sigma_(u_2)^2)(f^2), 0;
  0, 0, 0, frac(h^2,sigma_(v_2)^2)(f^2)
)
$

== Belief Representation

The robot state is represented probabilistically by a Gaussian belief:

$
"bel"(bold(x)_t) =
N(bold(mu)_t,bold(P)_t)
$

where:

- $bold(mu)_t$ represents the estimated mean robot state.
- $bold(P)_t$ represents the covariance matrix associated with the state uncertainty.

The EKF combines the odometric prediction with the camera measurements through two main steps:

- *Prediction:* propagates the previous state estimate and its uncertainty using the odometric motion model.
- *Correction:* incorporates the camera measurements to update the predicted state estimate and its uncertainty.

The corresponding state and measurement noise models will be introduced in the following sections.

== Robot belief update

The robot belief update is performed in two main steps: prediction and correction.

The correction equations are derived from the standard Kalman filter equations, adapted to the non-linear case through linearization.

=== Prediction step

The odometry provides the relative motion estimate $u_t$ which is used to predict the robot's new pose:

$
overline(mu)_t = g(mu_(t-1), u_t)
$

The predicted covariance is:

$
overline(Sigma)_t = G_t Sigma_(t-1) G_t^T + R_t
$

where $G_t$ is the Jacobian of the motion model with respect to the robot state, and $R_t$ represents the uncertainty introduced by the odometry.

=== Correction step

The camera detects two points rigidly attached to the robot and provides the measurement vector $z_t$. The innovation, representing the difference between the camera measurement and the predicted measurement, is:

$
s_t = z_t - h(overline(mu)_t)
$

The innovation covariance is:

$
S_t = H_t overline(Sigma)_t H_t^T + Q_t
$

The Kalman gain is:

$
K_t = overline(Sigma)_t H_t^T S_t^(-1)
$

The robot belief is then corrected using the camera measurement:

$
mu_t = overline(mu)_t + K_t s_t
$

Finally, the covariance of the corrected belief is updated as:

$
Sigma_t = (I - K_t H_t) overline(Sigma)_t
$

where \(H_t\) is the Jacobian of the measurement model and \(Q_t\) represents the uncertainty of the camera measurements.