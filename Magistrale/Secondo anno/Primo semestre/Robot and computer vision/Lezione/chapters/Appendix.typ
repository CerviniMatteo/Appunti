#import "@preview/scholia:0.1.0": *

#set heading(
  numbering: "A.1",
  supplement: [Appendix],
)

#counter(heading).update(0)

= Roto-translation and Euler angles

We introduce the concepts of roto-translation and Euler angles, which are fundamental for describing the position and orientation of a rigid body in three-dimensional space. These concepts are essential in computer and robot vision, as they allow us to model the movement and orientation of cameras and robotic systems.

== Unit Vectors

The orientation of a rigid body in three-dimensional space can be described by expressing the unit vectors of its body-attached reference frame in the world reference frame.

Let $i$, $j$, and $k$ denote the unit vectors along the three axes of the body-attached reference frame, expressed in world coordinates. Since the reference frame is orthonormal, these vectors have unit length and are mutually orthogonal.

Given two orthogonal unit vectors, the third can be obtained using their *cross product*. For a right-handed coordinate system, the following relations hold:

$ i = j times k $

$ j = k times i $

$ k = i times j $

The order of the operands is important because reversing the order of a cross product reverses the direction of the resulting vector. These relations ensure that the three unit vectors form a right-handed orthonormal basis.

#figure(
image("../images/1/r_hand.png", width: 30%),
caption: [Right-handed coordinate system.]
)

== Roto-translations in 2D

Let the frame $X' O' Y'$ be translated with respect to the frame $X O Y$ by the vector $(X_0, Y_0)$ and rotated by an angle $alpha$ with respect to $X O Y$.

Given a point $(x', y')$ expressed in the frame $X' O' Y'$, its coordinates in $X O Y$ are:

$ x = X_0 + x' cos alpha - y' sin alpha $

$ y = Y_0 + x' sin alpha + y' cos alpha $

#figure(
  image("../images/1/2d_rt.png", width: 40%),
  caption: [Roto-translation in 2D.],
)

The unit vector along the $X'$-axis has positive components along both $X$ and $Y$:

$ arrow(e)_(x') = mat(delim: "[", #text(fill: orange)[$cos alpha$] ; #text(fill: purple)[$sin alpha$]) $

The unit vector along the $Y'$-axis points upward and to the left. Therefore, its component along $X$ is negative, while its component along $Y$ is positive:

$ arrow(e)_(y') = mat(delim: "[", #text(fill: orange)[$-sin alpha$] ; #text(fill: purple)[$cos alpha$]) $

By combining the translation with the contributions of the two rotated unit vectors, we obtain the coordinates of the point $(x', y')$ in the frame $X O Y$:

$ x = X_0 + x' #text(fill: orange)[$cos alpha$] - y' #text(fill: orange)[$sin alpha$] $

$ y = Y_0 + x' #text(fill: purple)[$sin alpha$] + y' #text(fill: purple)[$cos alpha$] $

We can also represent the roto-translation using homogeneous coordinates:

$ mat(delim: "[", x; y; 1) =
  mat(delim: "[",
    #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$], X_0;
    #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$], Y_0;
    0, 0, 1
  )
  mat(delim: "[", x'; y'; 1) $

The transformation can be expressed in terms of the rotation matrix $R$ and the translation vector $T$:

$ R = mat(delim: "[",
  #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$];
  #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$]
) $

$ T = mat(delim: "[", X_0; Y_0) $

The corresponding homogeneous transformation matrix $A$ is:

$ A = mat(delim: "[", R, T; bold(0)^T, 1) =
  mat(delim: "[",
    #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$], X_0;
    #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$], Y_0;
    0, 0, 1
  ) $

Therefore, given a point $P' equiv (x', y', 1)$ expressed in the $X' O' Y'$ reference frame, its coordinates $P equiv (x, y, 1)$ in the $X O Y$ reference frame are obtained by applying the transformation:

$ P = A P' $

Conversely, given a point $P equiv (x, y, 1)$ expressed in the $X O Y$ reference frame, its coordinates $P' equiv (x', y', 1)$ in the $X' O' Y'$ reference frame are obtained using the inverse transformation:

$ P' = A^(-1) P $


== Euler Angles

There are several ways to represent a rotation in three-dimensional space. One common approach is to combine three elementary rotations about the axes of a reference frame. These rotations are described by the *Euler angles*:

- *Roll* $phi$: rotation about the $x$-axis.
- *Pitch* $theta$: rotation about the $y$-axis.
- *Yaw* $psi$: rotation about the $z$-axis.

#figure(
  image("../images/1/aircraft.png", width: 40%),
  caption: [Roll, pitch, and yaw angles of an aircraft.],
)

These angles are widely used in robotics and avionics to describe the orientation, or *attitude*, of a rigid body, such as an aircraft, in three-dimensional space. In the following, we adopt the roll-pitch-yaw convention, with the rotation matrix defined as $R = R_psi R_theta R_phi$.

#figure(
  image("../images/1/eulero.png", width: 70%),
  caption: [Euler angles and successive rotations.],
)

The image above illustrates the sequence of three intrinsic rotations (rotations performed with respect to the axes of the current, moving reference frame), using the classic $Z-X'-Z''$ convention:

1. *First rotation* (left): A rotation by an angle $Phi$ about the initial axis $Z_0$. This rotation moves the axes $X_0$ and $Y_0$ to their new positions $X_1$ and $Y_1$, while the rotation axis remains unchanged. This first transformation defines the intermediate reference frame.
2. *Second rotation* (center): A rotation by an angle $Theta$ about the *new* axis $X_1$. This rotation leaves the $X$ axis unchanged and tilts the axes $Y_1$ and $Z_0$ to their new positions $Y_2$ and $Z_2$. This step introduces the tilt or nutation of the system.
3. *Third rotation* (right): A final rotation by an angle $Psi$ about the new axis $Z_2$. This rotation moves the axes $X_1$ and $Y_2$ to their final positions $X_3$ and $Y_3$, while the $Z$ axis remains fixed.

This sequence of three successive rotations allows a rigid body to be oriented in any direction in three-dimensional space, starting from an initial reference frame (shown in blue) and arriving at the final frame (shown in black).

== Elementary Rotations in 3D

Each elementary rotation affects only the two coordinates in the plane perpendicular to its rotation axis, while the coordinate along that axis remains unchanged.

#figure(
  image("../images/1/3D_axes.png", width: 40%),
  caption: [Roll, pitch, and yaw angles of an aircraft.],
)

*Yaw* $psi$ represents the rotation about the $z$-axis, affecting the $x y$-plane. Its rotation matrix is

$ R_psi = mat(
  cos psi, -sin psi, 0;
  sin psi, cos psi, 0;
  0, 0, 1
) $

The $x$ and $y$ coordinates change, while $z$ remains unchanged.

*Pitch* $theta$ represents the rotation about the $y$-axis, affecting the $x z$-plane. Its rotation matrix is

$ R_theta = mat(
  cos theta, 0, sin theta;
  0, 1, 0;
  -sin theta, 0, cos theta
) $

The $x$ and $z$ coordinates change, while $y$ remains unchanged.

*Roll* $phi$ represents the rotation about the $x$-axis, affecting the $y z$-plane. Its rotation matrix is

$ R_phi = mat(
  1, 0, 0;
  0, cos phi, -sin phi;
  0, sin phi, cos phi
) $

The $y$ and $z$ coordinates change, while $x$ remains unchanged.

== Properties and Composition of Rotation Matrices

Rotation matrices possess specific orthogonal properties. The transpose of a rotation matrix is equal to its inverse  :

$ R^T = R^(-1) $

Furthermore, applying a rotation by a negative angle $- theta.alt$ around any axis $k in {x, y, z}$ is mathematically equivalent to the transpose of the rotation matrix for the positive angle $ theta.alt$  :

$ R_k(- theta.alt) = R_k^T( theta.alt) $

When combining multiple rotations, the order of matrix multiplication is crucial because three-dimensional rotations are generally not commutative. The multiplication rule depends on the reference frame  :

- *Successive Frames:* The composition of successive rotations is obtained by postmultiplication of the rotation matrices, following the given order of rotations  . 
- *Fixed Frame:* The composition of successive rotations with respect to a fixed frame is obtained by premultiplication of the single rotation matrices in the order of the given sequence of rotations .

The notation used compactly describes how to transform the coordinates of a point across different reference frames:

#table(
  columns: (auto, auto, 1fr),
  table.hline(),
  stroke: none,
  table.header[Concept][Notation][Meaning],
  table.hline(),
  [Vectors], [$p^0, p^1, p^2$], [The superscript identifies the reference frame of the coordinates.],
  table.hline(),
  [Rotation matrices], [$R_2^1, R_1^0, R_2^0$], [The subscript is the source frame; the superscript is the destination frame.],
  table.hline(),
  [Transformation], [$p^1 = R_2^1 p^2$], [Transforms coordinates from frame 2 to frame 1.],
  table.hline(),
  [Composition], [$R_2^0 = R_1^0 R_2^1$], [Successive-frame rotations are composed by multiplying the matrices in sequence.],
  table.hline(),
)

A complete three-dimensional rotation can be represented by combining the three elementary rotations. With the chosen convention for successive frames, the resulting rotation matrix is obtained by multiplying the individual matrices in the following order:

$ R_(psi theta phi) = R_psi R_theta R_phi $

== Roto-translation in 3D

Let $X Y Z$ be the original reference frame and $X' Y' Z'$ a second frame whose origin $O'$ is translated to the point $O' equiv (X_0, Y_0, Z_0)$ and whose orientation is described by the roll, pitch, and yaw angles.

Given a point $P' equiv (x', y', z')$ expressed in the frame $X' Y' Z'$, its coordinates $P equiv (x, y, z)$ in the original frame $X Y Z$ are obtained by applying the rotation matrix and the translation vector:

$ mat(x; y; z) = R_(psi theta phi) mat(x'; y'; z') + mat(X_0; Y_0; Z_0) $

Using homogeneous coordinates, the transformation can be written as

$ mat(x; y; z; 1) =
mat(
  R_(psi theta phi, 1 1), R_(psi theta phi, 1 2), R_(psi theta phi, 1 3), X_0;
  R_(psi theta phi, 2 1), R_(psi theta phi, 2 2), R_(psi theta phi, 2 3), Y_0;
  R_(psi theta phi, 3 1), R_(psi theta phi, 3 2), R_(psi theta phi, 3 3), Z_0;
  0, 0, 0, 1
)
mat(x'; y'; z'; 1)
$

The resulting $4 times 4$ matrix combines rotation and translation into a single homogeneous transformation, allowing points to be converted between reference frames through a single matrix multiplication. 

#pagebreak()

= Basic Concepts in Probability

This section introduces the basic notation and probabilistic concepts used in probabilistic robotics. Sensor measurements, control inputs, and the states of both the robot and its environment are modeled as *random variables*. These variables can assume different values according to specific probability distributions.

== Probabilistic Inference

*Probabilistic inference* is the process of computing the probability distributions of variables derived from other random variables and observed data.

#definition[Random Variable][A random variable is a function that maps outcomes of a random process to numerical values. The set of all possible values that X can take is called the *sample space* of X, denoted as $Omega_X$. 

The probability distribution of X describes the likelihood of each possible value in $Omega_X$.]

Let X denote a *random variable* and x a specific value that X can assume.

A simple example is a coin flip, where X can take two possible values: *heads* or *tails*. If the set of all possible values of X is discrete, as in the coin-flip example, we write:
$ p(X = x) $
to denote the probability that the random variable X has value x.

For example, a fair coin is characterized by:

$ p(X = "head") = p(X = "tail") = 1/2 $

Discrete probabilities sum to one, that is:
$ sum_(x in Omega_X) p(X = x) = 1 $

Probabilities are always non-negative, that is:
$ p(X = x) ≥ 0. $

To simplify the notation, we will usually omit explicit mention of the random variable whenever possible, and instead use the common abbreviation p(x) instead of writing p(X = x).

Most techniques in this book address estimation and decision-making in *continuous spaces*.

#note[Continuous spaces are characterized by random variables that can assume a continuum of values.]

Unless explicitly stated otherwise, we assume that all continuous random variables possess a *probability density function* (PDF).

#definition[Probability Density Function][A probability density function (PDF) is a function that describes the relative likelihood of a continuous random variable taking on a specific value. The PDF is non-negative and integrates to one over the entire sample space:
$ integral_(-infinity)^(infinity) p(x) d x = 1 $]

A common example is the one-dimensional *normal distribution* (or Gaussian distribution), characterized by its mean:
$ mu $ 
and variance 
$ sigma^2 $
Its probability density function is defined by the Gaussian function:
$ p(x) = frac(1, sqrt(2 pi sigma^2)) exp(-frac(1, 2) frac((x - mu)^2, sigma^2)) $

== Multivariate normal distributions

We frequently abbreviate normal distributions as $N(x; mu, sigma^2)$, specifying the random variable, its mean and variance.

When $x$ is a multidimensional vector, the corresponding normal distribution is called a *multivariate normal distribution*. Its probability density function is:

$ p(x) = frac(1, sqrt(det(2 pi Sigma))) exp(-frac(1, 2)(x - mu)^T Sigma^(-1)(x - mu)) $

where:
- $mu$ is the *mean vector*.
- $Sigma$ is a symmetric positive semi-definite matrix called the *covariance matrix*.
- $T$ denotes the transpose of a vector.

The exponent is a quadratic function of $x$, parameterized by $mu$ and $Sigma$.

#note[The multivariate normal distribution generalizes the one-dimensional normal distribution. When $x$ is scalar and $Sigma = sigma^2$, the two definitions are equivalent.]

== Probability distributions functions

Previous equations are examples of probability density functions (PDFs). Similarly to discrete probability distributions, which sum to one, a PDF must integrate to one:

$ integral p(x) d x = 1 $

Unlike discrete probabilities, however, a PDF is not upper-bounded by one. Throughout this book, the terms *probability*, *probability density* and *probability density function* will be used interchangeably.

We assume that all continuous random variables are measurable and possess probability density functions.

== Joint and conditional distributions

The *joint distribution* of two random variables $X$ and $Y$ describes their simultaneous probability:

$ p(x, y) = p(X = x "and" Y = y) $

If $X$ and $Y$ are independent, their joint distribution factorizes:

$ p(x, y) = p(x) p(y) $

*Conditional probability* describes the probability of an event given that another event is known to have occurred:

$ p(x | y) = p(X = x | Y = y) $

For $p(y)>0$, it is defined as:

$ p(x | y) = frac(p(x, y), p(y)) $

If $X$ and $Y$ are independent, conditioning on $Y$ provides no additional information about $X$:

$ p(x | y) = frac(p(x) p(y), p(y)) = p(x) $

== Theorem of total probability

The *theorem of total probability* allows us to compute a marginal probability by considering all possible values of another random variable.

#theorem[Theorem of Total Probability][
Let $X$ and $Y$ be two random variables. The marginal probability of $X$ can be computed by summing (or integrating) over all possible values of $Y$:

For discrete random variables:

$ p(x) = sum_y p(x | y) p(y) $

For continuous random variables:

$ p(x) = integral p(x | y) p(y) d y $

If either factor is zero, their product is defined as zero, regardless of the value of the other factor.
]


== Bayes' rule

#definition[Bayes' Rule][
*Bayes' rule* relates conditional probabilities in opposite directions, allowing us to infer $X$ from observations of $Y$.

For $p(y)>0$, the discrete form of Bayes' rule is:

$ p(x | y) = frac(p(y | x) p(x), sum_(x') p(y | x') p(x')) $

Hence, since the denominator corresponds to the marginal probability $p(y)$:

$ p(x | y) = frac(p(y | x) p(x), p(y)) $

For continuous random variables, the summation is replaced by an integral over all possible values of $X$:

$ p(x | y) = frac(p(y | x) p(x), integral p(y | x') p(x') d x') $
]

Here:
- $p(x)$ is the *prior probability distribution*, representing our knowledge about $X$ before observing $Y$.
- $p(y|x)$ is the *likelihood*, describing the probability of observing $y$ given $x$.
- $p(x|y)$ is the *posterior probability distribution*, representing our updated knowledge after observing $y$.

In robotics, $p(y|x)$ is often called the *generative model*, since it describes how the robot's state $X$ gives rise to sensor measurements $Y$.

Since the denominator $p(y)$ does not depend on $x$, it can be represented by a normalization constant $eta$:

$ p(x | y) = eta p(y | x) p(x) $

The normalizer ensures that the resulting probability distribution integrates (or sums) to one. Different equations may use the same symbol $eta$, even when their actual normalization constants differ.

== Conditioning on additional variables

The probabilistic rules introduced above can also be conditioned on additional random variables, such as $Z$.

For example, Bayes' rule conditioned on $Z=z$ becomes:

$ p(x | y, z) = frac(p(y | x, z) p(x | z), p(y | z)) $

provided that $p(y|z)>0$.

Similarly, the factorization of independent variables becomes:

$ p(x, y | z) = p(x | z) p(y | z) $

This relation defines *conditional independence*: $X$ and $Y$ are conditionally independent given $Z$ if knowing $Z$ makes knowledge of either variable irrelevant to the other.

Equivalent formulations are:

$ p(x | z) = p(x | y, z) $

$ p(y | z) = p(y | x, z) $

#note[Conditional independence does not generally imply absolute independence, and absolute independence does not generally imply conditional independence.]

In particular:

$ p(x, y | z) = p(x | z) p(y | z) arrow.double.not p(x, y) = p(x) p(y) $

and conversely:

$ p(x, y) = p(x) p(y) arrow.double.not p(x, y | z) = p(x | z) p(y | z) $

In special cases, however, conditional and absolute independence may coincide.

== Expectation and covariance

Probabilistic algorithms often require computing statistical properties of probability distributions.

#definition[Expectation][
The *expectation* (or mean) of a random variable $X$ represents its average value and is defined as:

For discrete random variables:

$ E[X] = sum_x x p(x) $

For continuous random variables:

$ E[X] = integral x p(x) d x $

Not all random variables have finite expectations; however, we consider only those for which the expectation exists.
]

Expectation is a linear operator. For arbitrary numerical constants $a$ and $b$:

$ E[a X + b] = a E[X] + b $
#definition[Covariance][
The *covariance* measures how two random variables vary together with respect to their means. For two random variables $X$ and $Y$, it is defined as:

$ "Cov"[X,Y] = E[(X-E[X])(Y-E[Y])] $

A positive covariance indicates that the variables tend to increase or decrease together, while a negative covariance indicates that they tend to move in opposite directions. A zero covariance indicates no linear correlation.

The covariance of a random variable with itself is:

$ "Cov"[X,X] = E[(X-E[X])(X-E[X])] $

Expanding the expression and applying the linearity of expectation:

$ "Cov"[X,X] = "Cov"[X]= E[X^2] - (E[X])^2 $

This quantity is also called the \*variance\* of $X$.
]

#definition[Variance][
The *variance* measures the expected squared deviation of a random variable from its mean. It is defined as:

$ "Var"[X] = "Cov"[X,X] = E[(X-E[X])^2] $

An equivalent expression is:

$ "Var"[X] = E[X^2] - (E[X])^2 $
]

#definition[Covariance Matrix][
For a random vector $X$ with mean vector $\mu = E[X]$, the covariance matrix is defined as:

$ Sigma = "Cov"[X] = E[(X-mu)(X-mu)^T] $

Each entry $Sigma_(i,j)$ represents the covariance between the $i$-th and $j$-th components of the random vector.

For a multivariate normal distribution $N(x;mu,Sigma)$, $\mu$ is the mean vector and $Sigma$ is the covariance matrix.

The covariance matrix is symmetric and positive semi-definite, meaning that for any vector $v$, the quadratic form $v^T Sigma v$ is non-negative.
]
== Entropy
#definition[Entropy][
*Entropy* measures the uncertainty associated with a probability distribution. It is defined as the expected value of the information content:

$ H(X) = E[-log_2 p(X)] $

For discrete random variables:

$ H(X) = -sum_x p(x) log_2 p(x) $

For continuous random variables:

$ H(X) = -integral p(x) log_2 p(x) d x $
]

Entropy is expressed in bits when the logarithm is taken to base 2. Higher entropy generally indicates greater uncertainty in the probability distribution.

The concept of entropy originates in information theory. The information content associated with observing a particular outcome $x$ is:

$ I(x) = -log_2 p(x) $

In the discrete case, this quantity represents the number of bits required to encode $x$ using an optimal encoding, assuming that $p(x)$ is its probability of occurrence. Therefore, entropy represents the *expected information content* of a random variable.

#pagebreak()

= Mahalanobis Distance

The *Mahalanobis distance* measures the distance between a point and a distribution, taking into account the correlations and different scales of the variables.

#definition[Mahalanobis Distance][
Given a point $bold(x) in RR^n$, a mean vector $bold(mu)$ and a covariance matrix $bold(Sigma)$, the squared Mahalanobis distance is defined as:

$ d_M^2(bold(x), bold(mu)) = (bold(x)-bold(mu))^T bold(Sigma)^(-1) (bold(x)-bold(mu)) $

The distance is therefore:

$ d_M(bold(x), bold(mu)) = sqrt((bold(x)-bold(mu))^T bold(Sigma)^(-1) (bold(x)-bold(mu))) $
]

== Interpretation

Unlike the Euclidean distance, the Mahalanobis distance accounts for the covariance structure of the data:

- Variables with higher variance contribute less to the distance.
- Correlated variables are not treated as independent.
- The distance is invariant under invertible linear transformations.

If the covariance matrix is the identity matrix, the Mahalanobis distance reduces to the Euclidean distance.

== Application to Gaussian Distributions

For a multivariate Gaussian distribution:

$ bold(x) ~ cal(N)(bold(mu), bold(Sigma)) $

the squared Mahalanobis distance measures how far a point lies from the mean in terms of standard deviations, accounting for the shape of the distribution.

In particular, under the Gaussian assumption:

$ d_M^2(bold(x), bold(mu)) ~ chi^2(n) $

where $n$ is the dimensionality of the distribution.

This property makes the Mahalanobis distance useful for:

- Outlier detection.
- Data association in computer vision.
- Feature matching and tracking.
- Statistical hypothesis testing.

#definition[Chi-squared Distribution][
The *chi-squared distribution* with $n$ degrees of freedom is the distribution of a sum of the squares of $n$ independent standard normal random variables. It is denoted as $chi^2(n)$.]