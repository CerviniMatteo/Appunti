#import "@preview/scholia:0.1.0": *

= Advanced Optimization

== Challenges in Deep Learning Optimization

Training deep neural networks is considerably more challenging than optimizing shallow models. The objective function is generally non-convex, high-dimensional, and characterized by complex interactions between parameters across multiple layers.

=== Non-Convex Optimization Landscape

Unlike convex optimization problems, deep neural networks typically have objective functions containing many local minima, saddle points, and flat regions.

#figure(
  image("../images/3/1.png", width: 50%),
  caption: [A non-convex optimization landscape with local minima, saddle points, and flat regions.]
)

#definition[Non-Convex Optimization][
  An optimization problem is non-convex when its objective function does not satisfy the mathematical conditions of convexity. Consequently, gradient-based optimization is not guaranteed to find a global minimum.
]

Several characteristics make optimization difficult:

- *Local minima:* points where the objective is lower than in their immediate neighborhood, but not necessarily globally optimal.
- *Saddle points:* stationary points where the gradient is zero, but the curvature is positive in some directions and negative in others.
- *Plateaus:* regions where the gradient is very small, causing optimization to progress slowly.
- *Ill-conditioning:* situations where different directions exhibit substantially different curvature, resulting in inefficient gradient-based updates.

In high-dimensional neural networks, saddle points and flat regions can be particularly problematic because they may cause optimization to slow down considerably.

=== Vanishing and Exploding Gradients

During backpropagation, gradients are propagated from the output layer toward earlier layers through repeated applications of the chain rule.

For a network with multiple layers, the gradient with respect to an early-layer parameter involves products of derivatives:

$
  frac(partial J, partial bold(h)^(l))
  =
  frac(partial J, partial bold(h)^(L))
  product_(k=l)^(L-1)
  frac(partial bold(h)^(k+1), partial bold(h)^(k))
$

Repeated multiplication can cause gradients to shrink or grow exponentially with network depth.

#definition[Vanishing Gradient Problem][
  The vanishing gradient problem occurs when gradients become extremely small as they propagate toward earlier layers. Consequently, these layers receive negligible updates and learn very slowly.
]

#definition[Exploding Gradient Problem][
  The exploding gradient problem occurs when gradients become excessively large during backpropagation, producing unstable parameter updates and potentially causing numerical overflow.
]

These problems are particularly relevant in deep networks and recurrent neural networks.

Common strategies to mitigate them include:

- Appropriate weight initialization, such as Xavier and He initialization.
- Activation functions such as ReLU, which reduce saturation-related gradient problems.
- Normalization techniques, such as Batch Normalization.
- Gradient clipping, which limits the magnitude of excessively large gradients.

#note[
  Vanishing and exploding gradients concern the propagation of derivatives through the network, whereas poor conditioning concerns differences in curvature across optimization directions. Although related, they are distinct optimization challenges.
]

== Gradient-Based Optimization

Gradient-based optimization algorithms iteratively update model parameters to minimize an objective function.

Given a differentiable objective function $J(bold(theta))$, the basic gradient descent update is:

$
  bold(theta)_(t+1) =
  bold(theta)_t -
  eta nabla_theta J(bold(theta)_t)
$

where:

- $bold(theta)$ represents the model parameters.
- $nabla_theta J$ is the gradient of the objective function.
- $eta$ is the learning rate.
- $t$ denotes the optimization iteration.

The learning rate determines the magnitude of each parameter update. Choosing it appropriately is essential for stable and efficient convergence.

=== Learning Rate Selection

The learning rate controls how aggressively the optimizer moves in the direction opposite to the gradient.

- *Too large:* updates may overshoot minima, oscillate, or diverge.
- *Too small:* convergence becomes excessively slow and may require many iterations.
- *Appropriate:* updates make consistent progress toward a minimum.

#figure(
  image("../images/3/2.png", width: 70%),
  caption: [Different learning rates and their effects on optimization.]
)

In practice, the learning rate is often adjusted throughout training using a learning rate schedule.

Common strategies include:

- *Step decay:* reduces the learning rate at predefined intervals.
- *Exponential decay:* progressively decreases the learning rate according to an exponential function.
- *Cosine annealing:* gradually reduces the learning rate following a cosine curve.
- *Warm-up:* starts with a small learning rate and gradually increases it during the initial training iterations.

== Momentum-Based Optimization

Standard gradient descent uses only the gradient computed at the current iteration. This can lead to oscillations, particularly in narrow valleys of the optimization landscape.

Momentum addresses this limitation by incorporating information from previous gradients.

=== Momentum

#definition[Momentum][
  Momentum is an optimization technique that maintains an exponentially weighted accumulation of past gradients, allowing updates to build velocity in directions where gradients are consistently aligned.
]

The momentum algorithm maintains a velocity vector:

$
  bold(v)_t =
  beta bold(v)_(t-1) +
  nabla_theta J(bold(theta)_t)
$

The parameters are then updated according to:

$
  bold(theta)_(t+1) =
  bold(theta)_t - eta bold(v)_t
$

where:

- $bold(v)_t$ is the accumulated gradient direction.
- $beta$ is the momentum coefficient, typically close to 0.9.
- $eta$ is the learning rate.

Momentum smooths parameter updates by reducing oscillations and accelerating movement in directions with persistent gradients.

#figure(
  image("../images/3/3.png", width: 100%),
  caption: [Momentum reduces oscillations and accelerates movement toward a minimum.]
)

=== Nesterov Accelerated Gradient

Nesterov Accelerated Gradient (NAG) improves classical momentum by evaluating the gradient at an anticipated future position rather than at the current parameters.

The update equations are:

$
  bold(v)_t =
  beta bold(v)_(t-1) +
  nabla_theta J(
    bold(theta)_t - eta beta bold(v)_(t-1)
  )
$

$
  bold(theta)_(t+1) =
  bold(theta)_t - eta bold(v)_t
$

The look-ahead position allows the optimizer to anticipate the direction of movement and adjust its update accordingly.

#note[
  Classical momentum computes the gradient at the current position, whereas Nesterov momentum computes it at an approximate future position.
]

== Adaptive Learning Rate Methods

Momentum improves the direction of parameter updates, but it does not independently adapt the learning rate for individual parameters.

Adaptive optimization methods address this limitation by maintaining additional statistics about past gradients.

=== AdaGrad

AdaGrad adapts the learning rate independently for each parameter by accumulating the squared gradients over time.

The accumulated squared-gradient vector is:

$
  bold(r)_t =
  bold(r)_(t-1) +
  nabla_theta J(bold(theta)_t) dot.c
  nabla_theta J(bold(theta)_t)
$

The parameter update becomes:

$
  bold(theta)_(t+1) =
  bold(theta)_t -
  frac(eta, sqrt(bold(r)_t) + epsilon)
  dot.c nabla_theta J(bold(theta)_t)
$

where $dot.c$ denotes element-wise multiplication and $epsilon$ prevents division by zero.

Parameters that receive large or frequent gradients experience progressively smaller updates, while parameters with infrequent gradients retain relatively larger learning rates.

*Limitation:* because squared gradients accumulate indefinitely, the effective learning rate may become excessively small during prolonged training.

=== RMSProp

RMSProp addresses AdaGrad's diminishing learning rate by replacing the cumulative sum of squared gradients with an exponentially weighted moving average.

$
  bold(r)_t =
  rho bold(r)_(t-1) +
  (1-rho)
  nabla_theta J(bold(theta)_t) dot.c
  nabla_theta J(bold(theta)_t)
$

The update rule is:

$
  bold(theta)_(t+1) =
  bold(theta)_t -
  frac(eta, sqrt(bold(r)_t) + epsilon)
  dot.c nabla_theta J(bold(theta)_t)
$

where $rho$ controls how much importance is assigned to previous squared gradients.

By giving greater importance to recent gradients, RMSProp prevents the learning rate from continuously decreasing throughout training.

=== Adam: Adaptive Moment Estimation

Adam combines the advantages of momentum and RMSProp by maintaining estimates of both the first and second moments of the gradients.

The first moment estimates the mean gradient:

$
  bold(s)_t =
  beta_1 bold(s)_(t-1) +
  (1-beta_1) nabla_theta J(bold(theta)_t)
$

The second moment estimates the uncentered variance:

$
  bold(r)_t =
  beta_2 bold(r)_(t-1) +
  (1-beta_2)
  nabla_theta J(bold(theta)_t) dot.c
  nabla_theta J(bold(theta)_t)
$

Since both estimates are initialized to zero, they are biased toward zero during the initial iterations. Adam corrects this bias using:

$
  hat(bold(s))_t =
  frac(bold(s)_t, 1-beta_1^t)
$

$
  hat(bold(r))_t =
  frac(bold(r)_t, 1-beta_2^t)
$

The final parameter update is:

$
  bold(theta)_(t+1) =
  bold(theta)_t -
  frac(eta, sqrt(hat(bold(r))_t) + epsilon)
  dot.c hat(bold(s))_t
$

Typical default hyperparameters are:

- $beta_1 = 0.9$: first-moment decay rate.
- $beta_2 = 0.999$: second-moment decay rate.
- $epsilon = 10^(-8)$: numerical stability constant.

#figure(
  image("../images/3/4.png", width: 100%),
  caption: [Adam combines momentum and adaptive per-parameter learning rates.]
)

Adam is widely used in deep learning because it generally provides efficient and relatively robust optimization across different architectures and datasets.

== Comparison of Optimization Algorithms

The main optimization algorithms differ in how they use historical gradient information and adjust parameter updates.

#table(
  columns: (auto, auto, auto),
  align: left,
  stroke: none,
  table.hline(stroke: 0.5pt + palettes.light.def),
  [*Algorithm*], [*Maintained information*], [*Main characteristic*],
  table.hline(stroke: 0.5pt + palettes.light.def),
  [SGD], [Current gradient], [Simple gradient-based updates],
  [Momentum], [Accumulated gradient], [Accelerates consistent directions],
  [Nesterov], [Look-ahead gradient], [Anticipates future updates],
  [AdaGrad], [Cumulative squared gradients], [Adapts learning rates per parameter],
  [RMSProp], [Moving average of squared gradients], [Avoids excessive learning-rate decay],
  [Adam], [First and second moments], [Combines momentum and adaptive learning rates],
  table.hline(stroke: 0.5pt + palettes.light.def)
)

#note[
  Adam is often a good default choice for deep learning optimization. However, the best optimizer depends on the architecture, dataset, objective function, and generalization requirements. SGD with momentum can still perform very well, particularly when carefully tuned.
]

== Practical Considerations

Beyond the choice of update rule, practical optimization depends on techniques that stabilize training and improve generalization.

=== Gradient Clipping

Gradient clipping is a technique used to prevent excessively large gradients from producing unstable parameter updates.

For global norm clipping, if the gradient norm exceeds a predefined threshold $tau$, the gradient is rescaled:

$
  bold(g)_"clipped" =
  bold(g) dot
  min(1, frac(tau, norm(bold(g))_2))
$

This preserves the gradient direction while limiting its magnitude.

Gradient clipping is particularly useful in recurrent neural networks and other models susceptible to exploding gradients.

=== Weight Decay

Weight decay discourages excessively large parameter values by adding a penalty to the optimization objective or directly shrinking parameters during updates.

For standard L2 regularization:

$
  J_"reg"(bold(theta)) =
  J(bold(theta)) +
  frac(lambda, 2) norm(bold(theta))_2^2
$

The corresponding gradient becomes:

$
  nabla_theta J_"reg" =
  nabla_theta J + lambda bold(theta)
$

This encourages smaller weights and can improve generalization.

In adaptive optimizers, decoupled weight decay (AdamW) separates parameter shrinkage from the gradient-based update.

=== Choosing an Optimizer

The choice of optimizer should consider both training efficiency and generalization.

- *SGD with momentum:* useful when carefully tuned and when generalization performance is a priority.
- *Adam:* a strong general-purpose starting point, especially when gradients have different scales.
- *AdamW:* commonly preferred for Transformer architectures and other models where decoupled weight decay is beneficial.
- *RMSProp:* useful in settings where adaptive learning rates and recent gradient statistics are important.

Ultimately, optimizer selection should be evaluated experimentally using validation performance rather than training loss alone.