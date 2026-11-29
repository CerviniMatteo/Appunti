#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.3.4"
#import "@preview/cetz:0.3.4": canvas

= Feed-Forward Neural Networks

#let flow-box(title, formula, fill-color, text-color: white) = box(
  width: auto,
  inset: 9pt,
  radius: 5pt,
  fill: fill-color,
  [
    #text(size: 10pt, weight: "bold", fill: text-color)[#title]
    #v(0.35em)
    #set text(size: 8pt, weight: "bold", fill: text-color)
    #formula
  ],
)

#let flow-arrow = align(center + horizon)[
  #text(size: 10pt, weight: "bold", fill: palettes.light.def)[$arrow$]
]


#figure(
  block(width: 100%)[
    #grid(
      columns: (auto, auto, auto, auto, auto, auto, auto),
      gutter: 0.35em,
      align: (center + horizon),
      flow-box("Input", [$bold(x)$], palettes.light.hairline, text-color: rgb("#000000")),
      flow-arrow,
      flow-box("Hidden layer", [$bold(h)^((1)) = g(bold(W)^((1)top) bold(x) + bold(b)^((1)))$], palettes.light.def),
      flow-arrow,
      flow-box("Output layer", [$hat(bold(y)) = o(bold(W)^((L)top) bold(h) + bold(b)^((L)))$], palettes.light.def),
      flow-arrow,
      flow-box("Cost", [$J(bold(theta)) = -log p(bold(y) | bold(x); bold(theta))$], palettes.light.eg, text-color: rgb("#FFFFFF")),
    )
    #v(0.7em)
    #box(
      width: 100%,
      inset: 9pt,
      radius: 5pt,
      stroke: (paint: palettes.light.def, thickness: 0.9pt, dash: "dashed"),
      [
        *Back-propagation* — compute $nabla_bold(theta) J$ by applying the chain rule from the output layer back to the input
      ],
    )
    #v(0.35em)
    #align(center)[#text(size: 16pt, fill: palettes.light.def)[↓]]
    #box(
      width: 100%,
      inset: 9pt,
      radius: 5pt,
      stroke: (paint: palettes.light.def, thickness: 0.9pt, dash: "dashed"),
      [
        *Parameter update* — $bold(theta) arrow.l bold(theta) - eta nabla_bold(theta) J$
      ],
    )
    #v(0.45em)
    #align(center)[
      #set text(size: 8pt, fill: luma(90))
      $g$: hidden-layer activation function \
      $o$: task-specific output function \
      $bold(theta)$: all weights and biases \
      $eta$: learning rate
    ]
  ]
)

The diagram summarizes one training iteration. The first two operations compute the prediction and measure its error; the last two compute how each parameter contributed to that error and use this information to improve the network.

== Notation

#let notation-table(title, ..rows) = {
  block(breakable: true)[
    #table(
      columns: (auto, 1fr, 1.3fr),
      stroke: (x, y) => (
        top: if y == 1 { none } else { 1pt + palettes.light.def },
        bottom: 0pt + palettes.light.def,
      ),
      fill: (x, y) => if y <= 1 { palettes.light.def.transparentize(84%) } else { none },
      table.cell(colspan: 3, align: center)[#text(fill: palettes.light.def)[*#title*]],
      [#text(fill: palettes.light.def)[*Symbol*]],
      [#text(fill: palettes.light.def)[*Definition*]],
      [#text(fill: palettes.light.def)[*Explanation*]],
      ..rows,
      table.hline(stroke: 1pt + palettes.light.def)
    )
  ]
}

// 1. DATA
#notation-table(
  "DATA",
  [$bold(x) in RR^d$], [one input, with $d$ features], [A single sample represented as a column vector of $d$ numerical attributes (e.g., pixels of an image).],
  [$y$ (or $bold(y)$)], [its target: a number, a class, or a vector], [The ground-truth label we want the model to predict (scalar for regression, integer/one-hot for classification).],
  [$f^*$], [the unknown true function, $y = f^*(bold(x))$], [The ideal underlying mapping between inputs and targets that the neural network tries to approximate.],
  [$n$], [number of training examples], [Total size of the dataset available for training the model.],
  [$(bold(x)^((i)), y^((i)))$], [the $i$-th training example], [A single input-target pair indexed by $i in {1, dots, n}$.],
  [$bold(X) in RR^(n times d)$], [all inputs, one example per row], [The design matrix stacking all $n$ training samples as rows, allowing vectorized computations.],
  [$m$], [minibatch size (examples per update)], [Number of samples processed together before updating weights; balances gradient accuracy and memory/speed.],
  [$k$], [number of classes], [Total distinct categories in a classification task (determines the output layer size).]
)

// 4. FUNCTIONS AND SYMBOLS
#notation-table(
  "FUNCTIONS AND SYMBOLS",
  [$sigma(z) = frac(1, 1 + e^(-z))$], [logistic sigmoid, values in $(0, 1)$], [Squashes any real number into $(0, 1)$, making it ideal for binary probabilities or gating mechanisms.],
  [$zeta(a) = log(1 + e^a)$], [softplus: a smooth version of $max{0, a}$], [A differentiable approximation of the ReLU function, avoiding a sharp corner at zero.],
  [$bold(e)_y in {0, 1}^k$], [one-hot vector: $1$ in position $y$, $0$ elsewhere], [Encodes a categorical class index $y$ as a sparse binary vector for loss calculation.],
  [$bb(1)["cond"]$], [indicator: $1$ if cond is true, else $0$], [Converts a logical condition into a numerical $1$ or $0$ inside mathematical formulas.],
  [$bold(1)$], [vector of ones], [A column vector where every entry is $1$, often used to express sums or broadcasts in matrix form.],
  [$dot.o.big$], [element-wise product], [Hadamard product: multiplies two matrices or vectors of the same shape entry by entry.]
)

// 2. NETWORK
#notation-table(
  "NETWORK",
  [$L$], [number of layers (the depth)], [Counts all hidden layers plus the output layer (the input layer $0$ is excluded).],
  [$d_l$], [number of units in layer $l$ (its width); $d_0 = d$], [Number of neurons in layer $l$; layer $0$ matches the input feature dimension $d$.],
  [$bold(W)^((l)), bold(b)^((l))$], [weight matrix ($d_(l-1) times d_l$) and bias vector of layer $l$], [Learnable parameters of layer $l$: $bold(W)^((l))$ scales incoming signals, while $bold(b)^((l))$ shifts the activation threshold.],
  [$bold(z)^((l))$], [pre-activation: $bold(W)^((l) top) bold(h)^((l-1)) + bold(b)^((l))$], [The raw linear combination computed by layer $l$ before applying any non-linearity.],
  [$bold(h)^((l)) = g(bold(z)^((l)))$], [activation of layer $l$; $bold(h)^((0)) = bold(x)$], [The output vector of layer $l$ after passing $bold(z)^((l))$ through the activation function $g$.],
  [$g$], [activation function of hidden units], [A non-linear function (e.g., ReLU, tanh) applied element-wise so the network can learn complex patterns.],
  [$o$], [output function (identity, sigmoid or softmax)], [Transforms final pre-activations into valid predictions (e.g., probabilities via softmax for classification).],
  [$bold(theta)$], [all weights and biases together], [A single flattened vector or collection grouping every learnable parameter $bold(W)^((l)), bold(b)^((l))$ across all layers.]
)

// 3. LEARNING
#notation-table(
  "LEARNING",
  [$hat(y) = f(bold(x); bold(theta))$], [prediction of the network], [The output produced by the model parameterized by $bold(theta)$ when fed input $bold(x)$.],
  [$ell(hat(y), y)$], [loss on one example], [Measures the discrepancy (error) between the network's prediction $hat(y)$ and the true target $y$ for a single sample.],
  [$J(bold(theta))$], [cost: average loss on the training set], [The overall objective function $frac(1, n) sum_(i=1)^n ell(hat(y)^((i)), y^((i)))$ that training seeks to minimize.],
  [$nabla_bold(theta) J$], [gradient: vector of all $partial J \/ partial theta_j$], [Indicates the direction of steepest ascent of the cost; moving in $-nabla_bold(theta) J$ reduces the error.],
  [$eta$], [learning rate (step size)], [Hyperparameter controlling how big of a step we take opposite to the gradient during each parameter update.],
  [logit $z$], [the score before the sigmoid or softmax], [Unnormalized log-odds produced by the final linear layer before squashing them into probabilities.]
)


== Forward pass: computing the prediction

The *forward pass* is the process through which a neural network transforms an input into a prediction. Information flows sequentially, from the input layer to the output layer.

At each layer, the network computes a weighted combination of the previous activations, adds a bias, and applies an activation function.

=== General formulation

Let $h^((l-1))$ denote the output of the previous layer. The computation performed by layer $l$ consists of two steps:

#align(center)[
  #set text(size: 1.15em)
  $
    z^((l)) = (W^((l)))^top h^((l-1)) + b^((l))
  $
  #v(5pt)
  $
    h^((l)) = g^((l))(z^((l)))
  $
]

where:

- $W^((l))$ is the weight matrix connecting the previous layer to the current one.
- $b^((l))$ is the bias vector.
- $z^((l))$ contains the *pre-activations*, namely the values obtained before applying the activation function.
- $g^((l))$ is the activation function, applied element-wise.
- $h^((l))$ is the output, or *activation*, of the current layer.

The initial activation is simply the network input:

$
  h^((0)) = x
$

These operations are repeated for each layer, from $l=1$ to $l=L$.

=== From input to prediction

The forward pass can be understood as a sequence of transformations:

#align(center)[
  #set text(size: 10pt)
  #grid(
    columns: (1fr, auto, 1.4fr, auto, 1fr),
    column-gutter: 8pt,
    align: center + horizon,
    [
      #box(
        width: 100%,
        fill: palettes.light.thm.lighten(93%),
        stroke: 0.8pt + palettes.light.def.lighten(55%),
        radius: 5pt,
        inset: 10pt,
      )[
        *Input*
        #v(3pt)
        $h^((0)) = x$
      ]
    ],
    text(fill: palettes.light.def, size: 15pt)[$arrow.r$],
    [
      #box(
        width: 100%,
        fill: palettes.light.def.lighten(93%),
        stroke: 0.8pt + palettes.light.def.lighten(55%),
        radius: 5pt,
        inset: 10pt,
      )[
        *Hidden layers*
        #v(3pt)
        $z^((l)) = (W^((l)))^top h^((l-1)) + b^((l))$
        #v(2pt)
        $h^((l)) = g^((l))(z^((l)))$
      ]
    ],
    text(fill: palettes.light.def, size: 15pt)[$arrow.r$],
    [
      #box(
        width: 100%,
        fill: palettes.light.eg.lighten(93%),
        stroke: 0.8pt + palettes.light.eg.lighten(55%),
        radius: 5pt,
        inset: 10pt,
      )[
        *Output layer*
        #v(3pt)
        $hat(y) = o(z^((L)))$
      ]
    ],
  )
]

Each layer receives the activations produced by the previous one and generates new activations for the next layer. Consequently, the original input is progressively transformed into a representation suitable for the final prediction.

=== Output and activation functions

The activation function determines how each neuron responds to its input. Without non-linear activations, stacking multiple layers would be equivalent to a single affine transformation, limiting the expressive power of the network.

A common choice for hidden layers is the *Rectified Linear Unit (ReLU)*:

$
  g(z) = max(0, z)
$

It preserves positive values and sets negative values to zero.

At the output layer, the activation function depends on the task:

#table(
  columns: (auto, auto, auto),
  inset: 7pt,
  stroke: none,
  table.hline(stroke: 0.05em + palettes.light.def),
  fill: (x, y) => if y == 0 { palettes.light.def.lighten(92%) } else { none },
  [*Task*], [*Activation*], [*Purpose*],
  table.hline(stroke: 0.05em + palettes.light.def),
  [Regression], [Linear], [Predict continuous values],
  [Binary classification], [Sigmoid], [Predict a probability],
  [Multi-class classification], [Softmax], [Predict class probabilities],
  table.hline(stroke: 0.05em + palettes.light.def),
)

For a $k$-class classification problem, softmax is defined as:

$
  hat(y)_j =
  frac(e^(z_j^((L))), sum_(r=1)^k e^(z_r^((L))))
$

It converts the output logits into a probability distribution, where each probability lies between zero and one and:

$
  sum_(j=1)^k hat(y)_j = 1
$

The predicted class is the one associated with the highest probability.


#example[Computing a single neuron][
  Consider a neuron receiving two inputs:

  $
    x = mat(delim: "[", 2, -1), quad
    w = mat(delim: "[", 0.5, 1), quad b = 0.5
  $

  Its pre-activation is:

  $
    z = 0.5 dot 2 + 1 dot (-1) + 0.5 = 0.5
  $

  Applying ReLU:

  $
    h = max(0, 0.5) = 0.5
  $

  The neuron therefore outputs $0.5$.
]

#example[Forward pass through a small network][
  Consider a network with two inputs, one hidden layer containing two neurons, and one output neuron.

  Let:

  $
    x = mat(delim: "[", 1, 2)
  $

  The hidden layer parameters are:

  $
    W^((1)) = mat(delim: "[", 1, 0; 0, 1),
    quad b^((1)) = mat(delim: "[", 0, -1)
  $

  The first layer computes:

  $
    z^((1))
    = (W^((1)))^top x + b^((1))
    = mat(delim: "[", 1, 0; 0, 1)^top mat(delim: "[", 1, 2)^top
      + mat(delim: "[", 0, -1)^top
  $

  Performing the matrix multiplication for each neuron gives:

  $
    z_1^((1)) = 1 dot 1 + 0 dot 2 + 0 = 1,
    quad
    z_2^((1)) = 0 dot 1 + 1 dot 2 - 1 = 1
  $

  Therefore:

  $
    z^((1)) = mat(delim: "[", 1, 1)
  $

  Applying ReLU component-wise,
  $h_j^((1)) = max(0, z_j^((1)))$:

  $
    h^((1))
    = mat(delim: "[", max(0, 1), max(0, 1))
    = mat(delim: "[", 1, 1)
  $

  Now consider the output layer:

  $
    W^((2)) = mat(delim: "[", 2, -1),
    quad b^((2)) = 0
  $

  Its pre-activation is the weighted sum of the two hidden activations:

  $
    z^((2))
    = (W^((2))) h^((1))^top + b^((2))
    = mat(delim: "[", 2, -1) mat(delim: "[", 1, 1)^top + 0
    = 2 dot 1 + (-1) dot 1
    = 1
  $

  Using a sigmoid output activation:

  $
    sigma(z) = frac(1, 1 + e^(-z))
  $

  $
    hat(y)
    = sigma(1)
    = frac(1, 1 + e^(-1))
    approx 0.731
  $

  The network therefore predicts a probability of approximately $73.1%$ for the positive class.
]

=== Important observations

#note[
  *Intermediate activations are important.*

  During the forward pass, the network computes and retains the intermediate values $z^((l))$ and $h^((l))$. These values are subsequently used during back-propagation to calculate the gradients needed to update the weights and biases.
]

#note[
  *Forward pass does not mean learning.*

  The forward pass only computes the prediction using the current parameters. Learning occurs during training, when the prediction is compared with the target through a loss function and the parameters are subsequently updated using optimization algorithms.
]

=== Check your understanding

#yourturn[*Question:*
  Why are non-linear activation functions necessary between neural network layers?
  #line(length: 400pt)
  *Answer:*
  Because, without them, composing multiple affine transformations would still produce a single affine transformation. Non-linear activations allow the network to learn more complex functions.
]

#yourturn[*Question:*
  What is the difference between pre-activation and activation?
  #line(length: 400pt)
  *Answer:*
  The pre-activation $z^((l))$ is the weighted sum plus bias, while the activation $h^((l))$ is the result after applying the activation function.
]

#yourturn[*Question:*
  What information is passed from one layer to the next?
  #line(length: 400pt)
  *Answer:*
  The activation vector $h^((l))$, which becomes the input of the following layer.
]


== Loss evaluation: measuring the prediction error

Once the forward pass produces a prediction, the network needs a way to evaluate how close that prediction is to the desired target.

This is the purpose of a *loss function*: it measures the discrepancy between the predicted output and the ground-truth target.

The loss provides a numerical signal that indicates how well the network is performing and guides the learning process.

=== Loss function vs. cost function

Although often used interchangeably, *loss* and *cost* refer to two different quantities:

- *Loss function:* measures the prediction error for a single training example.
- *Cost function:* aggregates the losses over a dataset, producing a single scalar value that summarizes the network performance.

For a dataset containing $n$ examples, the average cost is:

#align(center)[
  $
    J(theta) = frac(1,n) sum_(i=1)^n
    ell(hat(y)^((i)), y^((i)))
  $
]

where:

- $theta$ represents all trainable parameters of the network, including weights and biases;
- $y^((i))$ is the ground-truth target for example $i$;
- $hat(y)^((i))$ is the prediction produced by the network for that example;
- $ell(hat(y)^((i)), y^((i)))$ is the individual loss measuring their discrepancy;
- the sum computes the total loss over all $n$ examples;
- the factor $frac(1,n)$ converts the total into an average, making the cost independent of the dataset size.

The cost is therefore a function of $theta$: changing the network parameters changes the predictions $hat(y)^((i))$, and consequently changes the average loss. Training aims to find the value of $theta$ that minimizes $J(theta)$.

In practice, computing the cost over the entire dataset at every iteration can be expensive. Therefore, training commonly uses *mini-batches*, computing the average loss over a smaller subset of $m$ examples:

$
  J_"batch"(theta) =
  frac(1,m) sum_(i=1)^m
  ell(hat(y)^((i)), y^((i)))
$

The objective of training is to find the parameters $theta$ that minimize this cost.

#note[
  *What should we remember?*

  - The cost function summarizes network performance using a single scalar.
  - Generally, lower cost indicates better performance.
  - A cost of zero corresponds to perfect predictions on the evaluated dataset when the loss is non-negative.
  - The cost function must reflect the actual purpose of the network.

  Minimizing the cost is the objective behind optimization algorithms such as gradient descent.
]

=== Choosing a loss function

The appropriate loss function depends on the task performed by the network.

Two main categories are commonly considered:

#table(
  columns: (auto, auto, auto),
  inset: 8pt,
  stroke: none,
  fill: (x, y) => if y == 0 { palettes.light.def.lighten(92%) } else { none },
  table.hline(stroke: 0.05em + palettes.light.def),
  [*Task*], [*Loss functions*], [*Objective*],
  table.hline(stroke: 0.05em + palettes.light.def),
  [Classification], [Cross-Entropy, Negative Log-Likelihood], [Predict class probabilities],
  [Regression], [MSE, MAE, Huber Loss], [Predict continuous values],
  table.hline(stroke: 0.05em + palettes.light.def)
)

==== Classification losses

In classification, the network usually produces a probability distribution over the possible classes.

Let $y$ represent the true target distribution and $hat(y)$ the predicted distribution, where:

$
  hat(y)_j = P(y=j | x, theta)
$

The most common approach is based on *maximum likelihood estimation*: the network should assign high probability to the correct class.

Equivalently, we minimize the *negative log-likelihood (NLL)*:

$
  ell(hat(y), y) = -log P(y | x, theta)
$

For a categorical distribution with $k$ classes, this becomes the *categorical cross-entropy*:

$
  ell(hat(y), y) =
  -sum_(j=1)^k y_j log(hat(y)_j)
$

When the target is represented as a one-hot vector, only the component corresponding to the correct class $c$ is equal to one. Therefore:

$
  ell(hat(y), y) = -log(hat(y)_c)
$

The loss depends only on the probability assigned to the correct class: higher probability produces lower loss, while lower probability produces higher loss.

#example[
  *Categorical cross-entropy*

  Consider a three-class classification problem where the correct class is class 2:

  $
    y = (0, 1, 0)
  $

  Suppose the network predicts:

  $
    hat(y) = (0.2, 0.7, 0.1)
  $

  The loss is:

  $
    ell = -log(0.7) approx 0.357
  $

  If the network instead assigns only $0.1$ probability to the correct class:

  $
    hat(y) = (0.6, 0.1, 0.3)
  $

  $
    ell = -log(0.1) approx 2.303
  $

  The second prediction receives a much larger penalty because the network is less confident about the correct class.
]

==== Binary Cross-Entropy

For binary classification, the output represents the probability of belonging to the positive class.

The *Binary Cross-Entropy (BCE)* loss is:

$
  ell(y, hat(y)) =
  -[y log(hat(y)) +
  (1-y) log(1-hat(y))]
$

where $y in {0,1}$ and $hat(y) in [0,1]$.

The expression handles both possible targets:

- If $y=1$, the loss penalizes low predicted probabilities.
- If $y=0$, the loss penalizes high predicted probabilities.

Binary cross-entropy can also be applied independently to multiple binary labels, as in *multi-label classification*.

==== Cross-Entropy: Binary, Categorical and Sparse Categorical
The main cross-entropy variants address different classification settings:

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 9pt,
    align: (left, left, left, left),
    stroke: none,
    fill: (x, y) => if y == 0 { palettes.light.def.lighten(88%) }
      else if calc.even(y) { palettes.light.def.lighten(97%) }
      else { none },

    table.hline(stroke: 0.8pt + palettes.light.def),
    [*Loss function*], [*Task*], [*Target*], [*Output*],
    table.hline(stroke: 0.6pt + palettes.light.def),

    [*Binary Cross-Entropy (BCE)*],
    [Binary classification],
    [Single binary label (0 or 1)],
    [One sigmoid output],

    [*Categorical Cross-Entropy (CCE)*],
    [Multi-class classification],
    [One-hot encoded vector],
    [Softmax probability distribution],

    [*Sparse Categorical Cross-Entropy*],
    [Multi-class classification],
    [Integer class index],
    [Softmax probability distribution],

    [*Binary Cross-Entropy per label*],
    [Multi-label classification],
    [Multiple independent binary labels],
    [One sigmoid output per label],

    table.hline(stroke: 0.8pt + palettes.light.def),
  )
]

#note[
  *A useful distinction*

  *Binary cross-entropy* treats each output as a separate binary prediction. Multiple labels can therefore be positive simultaneously.

  *Categorical cross-entropy* and *sparse categorical cross-entropy* represent the same multi-class objective. The former expects a one-hot target, while the latter expects the integer index of the target class.
]

==== Regression losses

In regression, the network predicts continuous values rather than class probabilities.

The loss measures the numerical difference between the prediction $f(x; theta)$ and the target $y$.

Three common choices are Mean Squared Error, Mean Absolute Error and Huber Loss.

#definition[Mean Squared Error (MSE)][
  Also known as *L2 loss*, it computes the squared difference between prediction and target:

  $
    ell(y, hat(y)) = (y-hat(y))^2
  $

  For a dataset of $n$ examples:

  $
    J(theta) = frac(1,n) sum_(i=1)^n
    (y^((i))-f(x^((i));theta))^2
  $

  Squaring the error penalizes large deviations more heavily than small ones.

  Under a Gaussian observation model with fixed variance, minimizing the negative log-likelihood is equivalent to minimizing the squared error (up to a positive constant and additive terms).
]

#definition[Mean Absolute Error (MAE)][
  Also known as *L1 loss*, it computes the absolute difference between prediction and target:

  $
    ell(y, hat(y)) = |y-hat(y)|
  $

  Unlike MSE, the error grows linearly rather than quadratically. Therefore, large errors have less influence compared with MSE.

  MSE is associated with predicting the conditional mean, whereas MAE is associated with predicting the conditional median.
]

#definition[Huber Loss][
  Huber Loss combines the properties of MSE and MAE.

  It behaves quadratically for small errors and linearly for large errors:

  $
    ell_delta(e) = cases(
      1/2 e^2 quad quad quad quad & |e| <= delta,
      delta(|e|-1/2 delta) & "otherwise",
    )
  $

  where $e=y-hat(y)$ and $delta>0$ determines the transition between the two regions.

  This makes Huber Loss less sensitive to large errors (outliers) than MSE, while retaining a smooth quadratic region around zero.
]

#example[
  *Comparing regression losses*

  Consider a prediction error of $e=2$.

  The three losses, using $delta=1$ for Huber, are:

  $
    "MSE" = 2^2 = 4
  $

  $
    "MAE" = |2| = 2
  $

  $
    "Huber" = 1(2-1/2) = 1.5
  $

  For this relatively large error, Huber grows linearly, avoiding the quadratic penalty of MSE.
]

=== Why does the choice of loss matter?

The loss function does more than measure prediction accuracy: its derivative determines the error signal used to update the network parameters.

During training, the gradient of the cost function should provide a sufficiently strong and useful direction for the optimization algorithm.

A problem occurs when the loss and output activation produce *very small gradients*, a phenomenon associated with saturation.

For example, when an output unit saturates, combining it with MSE can produce very small gradients, slowing down learning.

Negative log-likelihood helps avoid this problem in many models. In particular, the logarithm can counteract the saturation caused by exponential output functions, providing more useful gradients.

This is one reason why cross-entropy is widely preferred for classification tasks.

#note[
  *Why not always use MSE?*

  MSE is perfectly suitable for many regression problems. However, for classification with probabilistic outputs, cross-entropy generally provides a more suitable learning signal.

  The choice of loss should therefore depend on both the prediction task and the behavior of the output layer.
]

=== Additional observations

#note[
  *The loss is not the same as accuracy.*

  Accuracy measures the fraction of correctly classified examples, while cross-entropy also considers the confidence of the predictions.

  A network can classify every example correctly but still have a relatively high loss if its predicted probabilities are poorly calibrated.
]

#note[
  *A loss function can represent different statistical objectives.*

  In regression, minimizing MSE estimates the conditional mean, whereas minimizing MAE estimates the conditional median.

  The choice of loss therefore influences not only the optimization process but also the quantity the network is learning to predict.
]

=== Check your understanding

#example[
  *Questions to consider*

  - What is the difference between a loss function and a cost function?

  - Why does categorical cross-entropy penalize confident but incorrect predictions?

  - When should Binary Cross-Entropy be preferred over Categorical Cross-Entropy?

  - Why is MSE particularly sensitive to outliers?

  - What advantage does Huber Loss provide compared with MSE?

  - Why can a loss function producing very small gradients slow down learning?
]

== Back-propagation: computing the gradients

The *Back-propagation* algorithm computes how the loss changes with respect to every weight and bias in a neural network. It allows the information from the cost function to flow backward through the network, applying the *chain rule* to efficiently calculate the gradients.

Although analytical expressions for these derivatives can be derived directly, evaluating them independently for every parameter would be computationally expensive.

Back-propagation avoids this by reusing intermediate derivatives throughout the network.

It is important to distinguish *back-propagation* from the complete learning algorithm: back-propagation computes the gradients, while an optimization algorithm such as *Gradient Descent* uses them to update the network parameters.

=== Computational graph and the chain rule

A neural network can be represented as a *computational graph*, where each node performs a mathematical operation and passes its result to the next node.

During the forward pass, each node computes its output and stores the intermediate values required for differentiation. During the backward pass, gradients flow in the opposite direction, from the final loss towards the inputs.

For a generic computational node:

$
z = f(x,y)
$

the local derivatives are:

$
frac(partial z, partial x) quad
frac(partial z, partial y)
$

If the node receives an upstream gradient from the loss $J$, the chain rule gives:

$
frac(partial J, partial x) =
frac(partial J, partial z)
frac(partial z, partial x)
$

$
frac(partial J, partial y) =
frac(partial J, partial z)
frac(partial z, partial y)
$

Thus, each node combines the gradient received from the next operation with its own local derivatives.

When inputs and outputs are vectors or tensors, these derivatives generalize to *Jacobian matrices*.

#example[*Aplying the chain rule:*

Consider the function:

$
f(x,y,z) = (x+y)z
$

evaluated at $x=-2$, $y=5$ and $z=-4$.

We decompose it into two intermediate operations:

$
q=x+y
quad f=q z
$

*1. Forward pass.*

$
q=-2+5=3
$

$
f=3 dot (-4)=-12
$

*2. Local gradients.*

$
frac(partial q, partial x)=1
quad
frac(partial q, partial y)=1
$

$
frac(partial f, partial q)=z=-4
quad
frac(partial f, partial z)=q=3
$

*3. Backward pass.*

Starting from the output, the gradient is:

$
frac(partial f, partial f)=1
$

Applying the chain rule:

$
frac(partial f, partial z)=3
$

$
frac(partial f, partial x)=
frac(partial f, partial q)
frac(partial q, partial x)
=-4 dot 1=-4
$

$
frac(partial f, partial y)=
frac(partial f, partial q)
frac(partial q, partial y)
=-4 dot 1=-4
$

This example illustrates the central principle of back-propagation: gradients are computed by traversing the computational graph in reverse order and multiplying the local derivatives along each path.
]

=== Back-propagation in a neural network

Consider a network composed of an input layer, one or more hidden layers and an output layer. Each neuron performs two operations:

1. *Linear transformation:* computes a weighted sum of its inputs, possibly including a bias.
2. *Activation function:* applies a nonlinear transformation to the resulting pre-activation.

For a neuron with inputs $x_1,x_2$, weights $w_1,w_2$ and activation function $g$, the computation is:

$
z=w_1x_1+w_2x_2+b
$

$
y=g(z)
$

The same operations are repeated across the network. For a generic layer $l$:

$
z^((l))=(W^((l)))^top h^((l-1))+b^((l))
$

$
h^((l))=g^((l))(z^((l)))
$

where $h^((0))=x$ is the network input.

Back-propagation calculates the derivatives of the loss with respect to all network parameters:

$
nabla_theta J =
(
frac(partial J,partial W^((1))),
frac(partial J,partial b^((1))),
dots,
frac(partial J,partial W^((L))),
frac(partial J,partial b^((L)))
)
$

The key idea is to start from the output error and propagate gradient information towards the first hidden layer.

=== Start at the output layer

The first step is to calculate the gradient of the loss with respect to the output layer's pre-activation.

For *softmax combined with categorical cross-entropy*, the derivative has a particularly simple form:

$
delta^((L)) =
frac(partial ell,partial z^((L)))
= hat(y)-y
$

where:
- $hat(y)$ is the predicted probability vector.
- $y$ is the target vector, usually represented using one-hot encoding.
- $delta^((L))$ is the output *error signal* (or output delta).

The error signal measures the difference between the predicted probabilities and the target values. For the correct class, its component is negative when the predicted probability is below one; for incorrect classes, the components are positive.

A similar simplification occurs when combining a *sigmoid* output with *binary cross-entropy*:

$
delta^((L))=hat(y)-y
$

These simplifications are one reason why sigmoid and binary cross-entropy, or softmax and categorical cross-entropy, are commonly used together.

#note[
  The expression $hat(y)-y$ is the gradient with respect to the output *pre-activation*, not simply the difference between the target and prediction used in every possible network configuration. It depends on the chosen output activation and loss function.
]

=== Propagate the error to the hidden layers

Hidden neurons do not have target labels of their own. Their error signals are calculated from the error signals of the next layer using the chain rule.

For each hidden layer $l=L-1,dots,1$:

$
delta^((l)) =
(W^((l+1)) delta^((l+1)))
dot.c g'^((l))(z^((l)))
$

The expression consists of two operations:

- $W^((l+1)) delta^((l+1))$ propagates the downstream error through the weights connecting layer $l$ to layer $l+1$.
- $g'^((l))(z^((l)))$ accounts for the derivative of the activation function, determining how sensitive each neuron's output is to a change in its pre-activation.

For the ReLU activation function:

$
g(z)=max(0,z)
$

its derivative is:

$
g'(z)=cases(
  1 & "if " z>0,
  0 & "if " z<0
)
$

Therefore, a ReLU neuron with a positive pre-activation passes the gradient backwards, while a neuron with a negative pre-activation blocks it. At exactly zero, a subgradient must be chosen; zero is a common convention.

The same calculation is repeated layer by layer until the error signals of the first hidden layer have been obtained.

#example[*Error propagation in a small network*

Consider a network with three neurons in its first layer, two neurons in its hidden layer and one output neuron.

The output error signal is denoted by $delta$. The error signals of the two hidden neurons are obtained by propagating it through their connecting weights:

$
delta_4 = w_(46) delta
quad
delta_5 = w_(56) delta
$

The error signals of the first three neurons are then:

$
delta_1 = w_(14)delta_4+w_(15)delta_5
$

$
delta_2 = w_(24)delta_4+w_(25)delta_5
$

$
delta_3 = w_(34)delta_4+w_(35)delta_5
$

These expressions show how each neuron receives contributions from all the neurons in the following layer to which it is connected.

For a complete calculation, each propagated error must also be multiplied by the derivative of the corresponding neuron's activation function, as in the general layer equation above.
]

=== Compute the gradients of weights and biases

Once the error signal $delta^((l))$ of a layer is known, the derivatives with respect to its parameters follow directly from the affine transformation:

$
z^((l))=(W^((l)))^top h^((l-1))+b^((l))
$

For an individual training example:

$
frac(partial ell,partial W^((l))) =
h^((l-1))(delta^((l)))^top
$

$
frac(partial ell,partial b^((l))) =
delta^((l))
$

The weight gradient is an *outer product* between the activation entering the layer and its error signal. Each weight therefore receives a gradient proportional to the input it receives and to the error attributed to the neuron it connects to.

The bias gradient is simply the error signal because the derivative of a pre-activation with respect to its bias is one.

For an individual connection between neuron $m$ and neuron $n$, the weight update gradient can also be expressed as:

$
frac(partial ell,partial w_(m n)) =
h_m delta_n
$

This is the scalar form of the matrix expression above.

=== Mini-batch gradients

When training with a mini-batch of $m$ examples, the gradients are averaged across the examples:

$
frac(partial J,partial W^((l))) =
frac(1,m) sum_(i=1)^m
h^((l-1),(i))(delta^((l),(i)))^top
$

$
frac(partial J,partial b^((l))) =
frac(1,m) sum_(i=1)^m delta^((l),(i))
$

Averaging the gradients produces an update based on the collective behavior of the examples in the mini-batch rather than on a single training sample.

Thus, back-propagation does not update the parameters immediately: it first calculates all the gradients, one layer at a time, from the output towards the input.

#example[
Consider a network with one input, one ReLU hidden unit and one sigmoid output unit.

Let the input be $x=2$, the target be $y=1$ and the initial parameters be:

$
w_1=0.5, quad b_1=0, quad
w_2=1, quad b_2=0
$

*1. Forward pass.*

The hidden neuron computes:

$
z_1=w_1x+b_1=0.5 dot 2+0=1
$

$
h=g(z_1)=max(0,1)=1
$

The output neuron computes:

$
z_2=w_2h+b_2=1 dot 1+0=1
$

$
hat(y)=sigma(z_2)=
frac(1,1+e^(-1)) approx 0.7311
$

*2. Loss evaluation.*

For binary cross-entropy:

$
ell=-y log(hat(y))-(1-y)log(1-hat(y))
$

Substituting the values:

$
ell=-log(0.7311) approx 0.3133
$

*3. Output error signal.*

For sigmoid combined with binary cross-entropy:

$
delta_2=hat(y)-y=0.7311-1=-0.2689
$

The output-layer gradients are:

$
frac(partial ell,partial w_2)=h delta_2=-0.2689
$

$
frac(partial ell,partial b_2)=delta_2=-0.2689
$

*4. Hidden error signal.*

The error is propagated through the output weight and the derivative of ReLU. Since $z_1=1>0$, its derivative is one:
]
#block[
  #rect(
    stroke: (left: 2.5pt + palettes.light.eg),
      fill: palettes.light.eg.transparentize(84%),
      
  )[
      $
      delta_1=w_2 delta_2 g'(z_1)
      $

      $
      delta_1=1 dot (-0.2689) dot 1=-0.2689
      $

      The hidden-layer gradients are therefore:

      $
      frac(partial ell,partial w_1)=x delta_1
      =2 dot (-0.2689)=-0.5378
      $

      $
      frac(partial ell,partial b_1)=delta_1=-0.2689
      $

*Interpretation.*

The negative gradients indicate that increasing these parameters locally decreases the loss. The first weight has a gradient with twice the magnitude of the hidden bias because its gradient is also multiplied by the input $x=2$.
]]
=== Parameter update: gradient descent

After all gradients have been computed, the parameters are updated in the direction opposite to the gradient:

$
theta_"new"=theta_"old"-eta nabla_theta J
$

For each layer, this means:

$
W^((l)) <- W^((l))-eta frac(partial J,partial W^((l)))
$

$
b^((l)) <- b^((l))-eta frac(partial J,partial b^((l)))
$

The *learning rate* $eta$ controls the step size:
- If it is too large, optimization can become unstable or fail to converge.
- If it is too small, convergence can become very slow.

#example[*Using $eta=0.1$*:

$
w_1=0.5-0.1(-0.5378)=0.55378
$

$
b_1=0-0.1(-0.2689)=0.02689
$

$
w_2=1-0.1(-0.2689)=1.02689
$

$
b_2=0-0.1(-0.2689)=0.02689
$
]

The new parameters define a slightly different network. The next training iteration performs another forward pass, evaluates the new loss, computes new gradients and updates the parameters again.

#note[
  *Why is back-propagation efficient?* A direct approach would compute the effect of changing each parameter separately. Back-propagation instead reuses intermediate derivatives through the chain rule. Each layer's error signal is computed once and then used to obtain the gradients of all its weights and biases.
]

#block[#rect([*Algorithm: one complete training iteration:*
  1. Compute and store the activations of each layer during the forward pass.
  2. Evaluate the loss.
  3. Calculate the output error signal.
  4. Propagate the error signals backwards through the hidden layers.
  5. Compute the gradients of all weights and biases.
  6. Update the network parameters using an optimization algorithm.
  ])
]


#yourturn[
+ Why does back-propagation traverse the network in reverse order?
+ Why must the activation values computed during the forward pass be stored?
+ What is the difference between an error signal $delta^((l))$ and a parameter gradient?
+ Why does a ReLU neuron with a negative pre-activation block the gradient?
 Why are the gradients averaged when using mini-batches?
+ Does back-propagation update the weights directly, or does it only calculate the gradients?
]

*Remember:* The forward pass computes the prediction, the loss function measures its error, back-propagation computes the gradients, and gradient descent uses those gradients to update the parameters.

== Warm-up: Three Questions from Machine Learning

#yourturn()[
  *Questions:*
  + *A logistic regression on two features: what shape is its decision boundary?*

  + *Write $partial ell \/ partial bold(w)$ for $ell = -y log sigma(bold(w)^top bold(x) + b) - (1 - y) log(1 - sigma(bold(w)^top bold(x) + b))$.*

  + *Can any choice of $bold(w), b$ separate the XOR points? Argue in two lines.*
  #line(length: 400pt, stroke: (paint: palettes.light.eg, thickness: 1pt))
  *_Solutions:_*

  + *_A straight line (linear decision boundary)._*
    Logistic regression computes a linear combination of the input features. The decision boundary is obtained when the predicted probability equals $0.5$:
    $
    hat(y) = sigma(bold(w)^top bold(x) + b) = 0.5
    $
    Since $sigma(0) = 0.5$, this is equivalent to:
    $
    bold(w)^top bold(x) + b = 0
    $
    In two dimensions, this equation represents a straight line.

  + *_Gradient with respect to the weights._*
    Let $z = bold(w)^top bold(x) + b$ and $hat(y) = sigma(z)$.
    Applying the chain rule, we obtain:
    $
    frac(partial ell, partial bold(w))
    = frac(partial ell, partial z)
    frac(partial z, partial bold(w))
    $
    Using the derivative of the sigmoid function,
    $sigma'(z) = sigma(z)(1-sigma(z))$,
    the derivative of the loss with respect to $z$ simplifies to:
    $
    frac(partial ell, partial z) = sigma(z) - y
    $
    Since $frac(partial z, partial bold(w)) = bold(x)$, the final gradient is:
    $
    frac(partial ell, partial bold(w)) = (hat(y)-y) bold(x)
    $

  + *_No, XOR is not linearly separable._*
    Logistic regression produces a linear decision boundary, which divides the feature space into two half-planes. In the XOR problem, positive and negative samples occupy opposite diagonals of the unit square. Therefore, no single straight line can separate the two classes correctly, regardless of the choice of $bold(w)$ and $b$.
]


== Models with a Linear Score

#block(breakable: true)[
  #set text(size: 0.85em)
  
  // Tabella principale
  #table(
    columns: (auto, auto, auto, auto, 1fr),
    stroke: (x, y) => (
      top: if y == 0 { 1pt + palettes.light.def } else if y == 1 { 0.75pt + palettes.light.def } else { none },
      bottom: if y == 4 { 1pt + palettes.light.def } else { none },
    ),
    fill: (x, y) => if y == 0 { palettes.light.def.transparentize(84%) } else { none },
    inset: 6pt,
    [#text(fill: palettes.light.def)[*Task*]],
    [#text(fill: palettes.light.def)[*Score*]],
    [#text(fill: palettes.light.def)[*Output function*]],
    [#text(fill: palettes.light.def)[*Output range*]],
    [#text(fill: palettes.light.def)[*Loss*]],

    [Regression],
    [$z = bold(w)^top bold(x) + b$],
    [identity: $hat(y) = z$],
    [$RR$],
    [$(hat(y) - y)^2$],

    [Binary (hinge)],
    [$z = bold(w)^top bold(x) + b$],
    [$hat(y) = "sign"(z)$],
    [${-1, +1}$],
    [$max(0, 1 - y z)$],

    [Binary (logistic)],
    [$z = bold(w)^top bold(x) + b$],
    [$hat(y) = sigma(z)$],
    [$(0, 1)$],
    [$-y log hat(y) - (1 - y) log(1 - hat(y))$],

    [Multi-class],
    [$bold(z) = bold(W)^top bold(x) + bold(b)$],
    [$hat(bold(y)) = "softmax"(bold(z))$],
    [probability vectors],
    [$-log hat(y)_y$],
  )

  // Nota esplicativa sotto la tabella
  #v(-4pt)
  #text(size: 0.92em)[
    Only regression has a linear output in $bold(x)$. The others apply a fixed non-linear output function to a *linear score* (generalized linear models), so their decision boundary is still a hyperplane: ${z = 0}$, or ${z_i = z_j}$ for softmax. Softmax, $"softmax"(bold(z))_i = e^(z_i) \/ sum_j e^(z_j)$, turns $k$ scores into $k$ positive numbers that sum to $1$.
  ]

  #v(6pt)

  // Riquadri Pros / Cons / The fix
  #let card(title, body, light-header: false) = box(
    width: 100%,
    radius: 4pt,
    stroke: 0.75pt + palettes.light.def.transparentize(60%),
    clip: true,
    [
      #block(
        width: 100%,
        fill: if light-header { palettes.light.def.transparentize(84%) } else { palettes.light.def },
        inset: (x: 8pt, y: 5pt),
        text(
          fill: if light-header { palettes.light.def } else { white },
          weight: "bold",
          title
        )
      )
      #block(
        width: 100%,
        inset: 8pt,
        body
      )
    ]
  )

  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 8pt,
    card("Pros")[
      Convex losses: fitted efficiently and reliably.
    ],
    card("Cons")[
      The score is linear in $bold(x)$: no interactions between inputs, only hyperplane boundaries.
    ],
    card("The fix", light-header: true)[
      Compute the score on new features $phi(bold(x))$ instead of $bold(x)$. \
      Today: *learn* $phi$.
    ]
  )
]

#figure(
  image("../images/2/2.png", width: 100%)
)

== Loss functions
Loss functions measure the discrepancy between the predicted output and the true target. They guide the optimization process during training by providing a scalar value that reflects how well the model is performing.

#figure(
  image("../images/2/3.png", width: 100%)
)

#figure(
  image("../images/2/4.png", width: 100%)
)

#figure(
  image("../images/2/5.png", width: 100%)
)

#figure(
  image("../images/2/6.png", width: 100%)
)

== The XOR Problem: A Two-Line Impossibility Proof
#v(0.5em)

#grid(
  columns: (36%, 1fr),
  gutter: 1.4em,
  align: (center + horizon, left + horizon),
  
  // --- COLONNA SINISTRA: Grafico e Tabella della verità ---
  [
    #figure(
      image("../images/2/XOR.png", width:100%),
    )
    #v(0.2em)
    #text(size: 8.5pt, fill: luma(80))[
      *XOR ($f^*$):* $y = 1$ iff $x_1 != x_2$.
    ]
    #v(0.4em)
    #set text(size: 12pt)
    #table(
      columns: (auto, auto, auto),
      inset: (x: 0.6em, y: 0.3em),
      stroke: 0.5pt + luma(200),
      align: center,
      [*$x_1$*], [*$x_2$*], [*$y$*],
      [0], [0], [0],
      [0], [1], [*1*],
      [1], [0], [*1*],
      [1], [1], [0],
    )
  ],

  // --- COLONNA DESTRA: Dimostrazione e Callout ---
  [
    Suppose a linear classifier $hat(y) = 1 <==> bold(w)^top bold(x) + b >= 0$ existed. Evaluating it at the four corners yields:

    #v(0.2em)
    #align(center)[
      #box(
        inset: (x: 0.8em, y: 0.5em),
        radius: 4pt,
        stroke: 0.5pt + luma(210),
        [
          $
            (0, 0): & quad b < 0, & #h(1.5em) (0, 1): & quad w_2 + b >= 0, \
            (1, 0): & quad w_1 + b >= 0, & #h(1.5em) (1, 1): & quad w_1 + w_2 + b < 0.
          $
        ]
      )
    ]

    *Contradiction:* Summing the two middle inequalities gives $w_1 + w_2 + 2b >= 0$. Since $b < 0$ (so $-b > 0$), we get:
    $ w_1 + w_2 + b >= -b > 0, $
    which directly contradicts $(1,1)$. *No linear separator $(bold(w), b)$ exists.*
    )
  ]
)
  #note[
  #text(size: 10pt, weight: "bold", fill: palettes.light.def)[What about Least Squares regression?]
  #v(0.2em)
  #set text(size: 9.5pt)
  Fitting $f(bold(x)) = bold(w)^top bold(x) + b$ by minimizing the MSE
  $J = 1/4 sum_bold(x) (f^*(bold(x)) - f(bold(x)))^2$ yields $bold(w) = bold(0)$ and $b = 1/2$:
  the model outputs a constant $0.5$ everywhere (due to symmetry).
  ]

== Ways to Choose the Representation $Phi(bold(x))$

#definition[Representation][
  A representation (feature map) $Phi: bb(R)^d arrow bb(R)^D$ turns the $d$ raw inputs into $D$ new features. The model is then linear in those features:
  $ f(bold(x); bold(theta), bold(w), b) = Phi(bold(x); bold(theta))^top bold(w) + b $
]

#v(0.3em)

#let feature-card(num, title, body, caveat: none) = {
  block(
    width: 100%,
    height: 9.6em,
    radius: 5pt,
    clip: true,
    stroke: 0.75pt + palettes.light.def,
    fill: palettes.light.bg,
    [
      // Header uniforme con palettes.light.def
      #block(
        width: 100%,
        fill: palettes.light.def,
        inset: (x: 0.75em, y: 0.4em),
        text(size: 10pt, weight: "bold", fill: white)[
          #num #h(0.25em) $dot.c$ #h(0.25em) #title
        ]
      )
      // Corpo della card
      #block(
        width: 100%,
        inset: (x: 0.75em, y: 0.5em),
        [
          #set text(size: 8.8pt)
          #body
          #if caveat != none [
            #v(0.25em)
            #text(style: "italic", fill: palettes.light.def, weight: "semibold")[#caveat]
          ]
        ]
      )
    ]
  )
}

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 0.85em,

  // --- CARD 1 ---
  feature-card(
    "1",
    [Generic $Phi$],
    [A fixed, very rich map, as in kernel methods (e.g., an SVM with Gaussian kernel).
    ],
    caveat: [Fits the training set; generalizes poorly on hard problems.],
  ),

  // --- CARD 2 ---
  feature-card(
    "2",
    [Hand-designed $Phi$],
    [
      Experts craft task features: 
      - Edge/gradient descriptors for images
      - Spectral features for audio
      - Word counts for text.
    ],
    caveat: [Expensive and demanding],
  ),

  // --- CARD 3 ---
  feature-card(
    "3",
    [Learned $Phi(bold(x); bold(theta))$],
    [
      $Phi$ has its own parameters $bold(theta)$, learned jointly with $bold(w)$ by gradient descent.
    ],
    caveat: [The hidden layers are $Phi$.],
  )
)

#v(0.45em)

#note[
  #text(fill: palettes.light.def)[*Example of Option 1 (Polynomial Expansion):*] All products of inputs up to degree $k$ (e.g., $x_1^2, x_1 x_2$) yield $binom(d + k, k)$ features.
  #v(0.2em)
  #grid(
    columns: (auto, 1fr),
    gutter: 0.6em,
    [$bullet$ *$d = 2, k = 2$:*],
    [$binom(4, 2) = 6$ features ($1, x_1, x_2, x_1^2, x_2^2, x_1 x_2$) — sufficient to solve XOR linearly using $x_1 x_2$.],
    [$bullet$ *$d = 100, k = 3$:*],
    [$binom(103, 3) = 176\,851$ features — combinatorial explosion makes generic maps impractical.]
  )
]

== A Feedforward Network Is a Composition of Functions

A feedforward neural network transforms an input through a sequence of layers. Each layer combines the representations produced by the previous one, progressively building more useful features for the final task.

Given an input $bold(h)^((0)) = bold(x) in RR^(d_0)$, each layer computes:

#align(center)[
  $
    bold(z)^((l)) = bold(W)^((l)top) bold(h)^((l-1)) + bold(b)^((l))
    \
    bold(h)^((l)) = g^((l))(bold(z)^((l)))
  $
]

Here, $bold(W)^((l))$ and $bold(b)^((l))$ are the trainable weights and biases, while $g^((l))$ is an activation function applied element-wise. The output of one layer becomes the input of the next.

The complete network is therefore a composition of functions:

#align(center)[
  $
    f(bold(x); bold(theta)) =
    (f^((L)) compose dots compose f^((2)) compose f^((1)))(bold(x))
  $
]

#align(center)[
  #image("../images/2/7.png", width: 85%)
]

The intermediate representations $bold(h)^((1)), dots, bold(h)^((L-1))$ are called *hidden representations*: they are not directly specified by the training targets, but are learned automatically to extract useful information from the input.

The number of layers determines the *depth* of the network, while the dimensionality $d_l$ of each representation determines its *width*. Since information flows only from one layer to the next, without forming cycles, the network is called *feedforward*.

#note[
  A neural network does not simply learn a direct mapping from input to output. It learns a sequence of transformations, where each layer builds a representation that the following layers can use to solve the task.
]
== Anatomy of a Unit and of a Layer

#grid(
  columns: (auto, auto),
  align: (center + top, left + top),
  [
    #figure(
      image("../images/2/8.png", width: 90%)
    )
  ],
  [
    *One layer of $m$ units* (all read the same $bold(x)$):
  $ bold(h) = g(bold(W)^top bold(x) + bold(b)) $
  where:
  $ bold(x) in bb(R)^d, quad bold(W) in bb(R)^(d times m), quad bold(b) in bb(R)^m $
  Column $j$ of $bold(W)$ holds the weights of unit $j$; $g$ is applied element-wise.
  ]
)

#definition[Pre-activation and Activation][
- The $z$ function:
  $ z = bold(W)^top bold(x) + b $
  is the *pre-activation*: a weighted sum plus bias.
- $h = g(z)$ is the *activation*; $g$ is a fixed non-linear function, e.g.:
  - The ReLU $g(z) = max{0, z}$
  - The PReLU $g(z) = max{alpha z, z}$
  - The Sigmoid $g(z) = 1/(1 + e^(-z))$
]

#note[
  #text(fill: palettes.light.def, weight: "bold")[Batch processing ($n$ examples at once):] \
  $bold(H) = g(bold(X) bold(W) + bold(1) bold(b)^top)$, where $bold(X) in bb(R)^(n times d)$ and row $i$ of $bold(H) in bb(R)^(n times m)$ is the layer output for example $i$.
]

#pagebreak()

#block(
      width: 100%,
      radius: 4pt,
      clip: true,
      fill: palettes.light.bg,
      stroke: 0.75pt + palettes.light.def,
      [
        #block(
          width: 100%,
          fill: palettes.light.def,
          inset: (x: 0.75em, y: 0.55em),
          text(size: 9.5pt, weight: "bold", fill: white)[
            Worked example: $d = 3$ inputs, $m = 2$ ReLU units
          ]
        )
        #block(
          width: 100%,
          inset: (x: 0.75em, y: 0.55em),
          [
            $
              bold(x) = (1, 0, 2), #h(1.2em)
              bold(W) = mat(1, -1; 0, 2; 1, 1), #h(1.2em)
              bold(b) = (0, -1)
            $
            #align(left)[
              $ bold(W)^top bold(x) = (1 + 0 + 2, -1 + 0 + 2) = (3, 1) $ \
              $ bold(z) = bold(W)^top bold(x) + bold(b) = (3,1) + (0, -1) = (3, 0) $ \
              $ bold(h) &= max{0, bold(z)} = (3, 0) $
            ]
          ]
        )
      ]
    )

#block(
  width: 100%,
  radius: 4pt,
  clip: true,
  fill: palettes.light.bg,
  stroke: 0.75pt + palettes.light.def,
  [
    #block(
      width: 100%,
      fill: palettes.light.def,
      inset: (x: 0.75em, y: 0.55em),
      text(size: 9.5pt, weight: "bold", fill: white)[
        Worked example: The Forward Pass of One Unit (Sigmoid $g = sigma$)
      ]
    )
    #block(
      width: 100%,
      inset: (x: 0.75em, y: 0.65em),
      [
        #set text(size: 10pt)
        *Example 1 (Active regime):* \
        $bold(x) = (1, 0.5), #h(1em) bold(w) = (0.25, -1.5), #h(1em) b = 0, #h(1em) g = sigma$
        $
          z &= 1 dot 0.25 + 0.5 dot (-1.5) = -0.5 \
          sigma(-0.5) &= 1 / (1 + e^(0.5)) = 0.3775
        $

        #v(0.4em)
        *Example 2 (Saturated regime):* \
        $bold(x) = (-0.06, -2.5, 1.4), #h(1em) bold(w) = (2.7, -8.6, 0.002)$
        $
          z &= -0.162 + 21.5 + 0.0028 = 21.34 \
          sigma(21.34) &= 1 - 5.4 times 10^(-10) approx 1
        $
      ]
    )
    #figure(
      image("../images/2/9.png", width: 50%)
    )
  ]
)

#definition[Saturation][
  A unit is *saturated* when its pre-activation $z$ is so large
  (positive or negative) that the activation function becomes
  nearly flat: its derivative $g'(z)$ approaches zero.

  As a result, even significant changes in the weights produce
  almost no variation in the unit's output. During
  backpropagation, this also causes the gradient to become
  extremely small, leading to negligible weight updates.

  In *Example 2* above, $sigma'(21.34) approx 5.4 times 10^(-10)$,
  indicating strong positive saturation. The unit therefore
  learns very slowly because gradient descent can barely
  update its weights.

  *To reduce saturation:* standardize input features and use
  suitable weight initialization (e.g. Xavier), keeping
  pre-activation values away from the flat regions of the
  activation function.
]

#remark[ReLU, Dead Neurons and Leaky ReLU][
  The ReLU activation function is defined as:
  $ f(z) = max(0, z) $

  Unlike sigmoid and tanh, ReLU does not saturate for large
  positive inputs, since its derivative remains constant:
  $ f'(z) = cases(
    0 & "if" z < 0,
    1 & "if" z > 0
  ) $

  However, for negative inputs, the output is always zero
  and the derivative is also zero. Consequently, a neuron
  that consistently receives negative pre-activation values
  cannot propagate gradients through its activation and may
  become a *dead ReLU neuron*. Its weights may stop receiving
  updates, preventing the neuron from recovering.

  *Leaky ReLU* addresses this limitation by introducing a
  small non-zero slope for negative inputs:
  $ f(z) = cases(
    z & "if" z >= 0,
    alpha z & "if" z < 0
  ) $
  where $alpha$ is a small positive constant (e.g. $0.01$).

  This allows gradients to flow even when the input is
  negative, reducing the risk of dead neurons.

  *Parametric ReLU (PReLU)* extends this idea by making
  $alpha$ a learnable parameter, optimized during training
  rather than fixed in advance.

  *Key distinction:* ReLU avoids positive-side saturation
  but has zero gradients for negative inputs. Leaky ReLU
  and PReLU preserve a non-zero gradient in that region,
  helping neurons continue learning.
]


== The Multilayer Network in Matrix Form

To efficiently compute a neural network on modern hardware, especially GPUs, neurons are grouped into vectors and their connections into matrices. This allows the forward pass to be expressed through matrix operations.

#note[
  *Forward propagation in matrix form*

  Given an input vector $bold(h)^(0) = bold(x)$, each layer computes an affine transformation followed by an activation function:

  #align(center)[
    $
      bold(z)^(l) &= bold(W)^(l)^top bold(h)^(l-1) + bold(b)^(l) \
      bold(h)^(l) &= g(bold(z)^(l)), quad l = 1, dots, L-1 \
      hat(bold(y)) &= o(bold(z)^(L))
    $
  ]
]

=== Understanding the computation

The network computation consists of three stages:

- *Input layer ($l=0$):* the initial feature vector $bold(x)$ represents the input to the network.
- *Hidden layers ($1$ to $L-1$):* each layer multiplies the previous activation by its weight matrix, adds a bias vector and applies a non-linear activation function $g(dot)$.
- *Output layer ($l=L$):* the final affine transformation is followed by an output function $o(dot)$, producing the prediction $hat(bold(y))$.

The last pre-activation is defined as:

#align(center)[
  $
    bold(z)^(L) =
    bold(W)^(L)^top bold(h)^(L-1) + bold(b)^(L)
  $
]

This vector is called the *logit vector*: its components are raw, unnormalized scores. The output function transforms these scores according to the task:

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 8pt,
  [
    #block(fill: palettes.light.def, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Identity*

      #align(center)[$o(z)=z$]

      #text(size: 9pt)[Regression: continuous predictions.]
    ]
  ],
  [
    #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Sigmoid*

      #align(center)[$o(z)=1/(1+e^(-z))$]

      #text(size: 9pt)[Binary classification: probability in $[0,1]$.]
    ]
  ],
  [
    #block(fill: palettes.light.def, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Softmax*

      #align(center)[$o(z)_i=e^(z_i)/sum_j e^(z_j)$]

      #text(size: 9pt)[Multi-class classification: probabilities summing to $1$.]
    ]
  ]
)

=== Number of parameters

#note[
  A layer connecting $d_(l-1)$ input units to $d_l$ output units requires:

  - $d_(l-1) dot d_l$ weights;
  - $d_l$ bias parameters.

  Therefore, the total number of trainable parameters is:

  #align(center)[
    $
      |bold(theta)| =
      sum_(l=1)^L (d_(l-1)+1)d_l
    $
  ]
]

#example[
  *MNIST digit classification*

  Consider a fully connected neural network with architecture:

  #align(center)[
    $784 quad -> quad 256 quad -> quad 128 quad -> quad 10$
  ]

  The input consists of $28 times 28 = 784$ flattened pixel values, while the output contains $10$ classes corresponding to the digits from $0$ to $9$.

  #figure(
    table(
      columns: (auto, 1fr, auto, auto),
      align: (left, center, right, right),
      stroke: none,
      table.hline(stroke: 0.8pt),
      [*Layer*], [*Weight matrix*], [*Biases*], [*Parameters*],
      table.hline(stroke: 0.5pt),
      [1], [$784 times 256$], [256], [200,960],
      [2], [$256 times 128$], [128], [32,896],
      [3 (output)], [$128 times 10$], [10], [1,290],
      table.hline(stroke: 0.8pt),
      [*Total*], [], [], [*235,146*],
      table.hline(stroke: 0.8pt),
    ),
    caption: [Trainable parameters in the MNIST network.]
  )

  #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
    #set text(fill: white)
    *Key observation*

    Approximately $85.5%$ of all parameters belong to the first layer. This is because every input pixel is densely connected to all $256$ neurons in the first hidden layer.
  ]
]

== Without a Non-linearity, Depth Adds Nothing

Stacking multiple layers does not necessarily increase the representational power of a neural network. If all activation functions are linear, i.e. $g(z)=z$, the entire network is equivalent to a single affine transformation.

=== Composition of linear layers

Consider two consecutive layers:

#align(center)[
  $
    bold(h) &= bold(W)_1^top bold(x) + bold(b)_1 
    bold(y) &= bold(W)_2^top bold(h) + bold(b)_2
  $
]

Substituting the first equation into the second:

$
  bold(y)
  &= bold(W)_2^top (
      bold(W)_1^top bold(x) + bold(b)_1
    ) + bold(b)_2 
  &= (bold(W)_1 bold(W)_2)^top bold(x)
     + bold(W)_2^top bold(b)_1 + bold(b)_2
$

Defining the equivalent parameters:

$
  bold(W)' &= bold(W)_1 bold(W)_2 
  bold(b)' &= bold(W)_2^top bold(b)_1 + bold(b)_2
$

we obtain a single affine transformation:


  $
    bold(y) = bold(W)'^top bold(x) + bold(b)'
  $


Thus, any composition of affine transformations can be reduced to a single affine map, regardless of the number of layers.

#example[
  *Scalar example*

  Suppose two consecutive layers compute $h=3x+1$ and $y=2h-5$. Substituting:

  #align(center)[
    $
      y = 2(3x+1)-5 = 6x-3
    $
  ]

  The result is still a straight line: a single layer with weight $6$ and bias $-3$ performs exactly the same mapping.
]

=== Why non-linearity matters

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  [
    #block(fill: palettes.light.def, radius: 4pt, inset: 8pt, )[
      #set text(fill: white)
      *Without non-linearity*

      Any stack of linear layers collapses into a single affine transformation. Increasing depth does not increase expressive power, and non-linearly separable problems such as XOR remain unsolvable.
    ]
  ],
  [
    #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *With non-linearity*

      Introducing an activation function $g$ between layers prevents this collapse. Functions such as ReLU, GELU and Tanh enable non-linear decision boundaries and more complex mappings.
    ]
  ]
)

A single hidden layer with non-linear activation functions is already sufficient to solve XOR, which cannot be solved by a linear classifier.

#grid(
  columns: (0.85fr, 1.15fr),
  gutter: 1.2em,
  align: horizon,
  [
    #align(center)[
      #text(size: 9pt, weight: "bold", fill: palettes.light.def)[NETWORK ARCHITECTURE]
      #v(0.5em)

      #box(width: 155pt, height: 190pt)[
        // Connections
        #place(top + left, dx: 30pt, dy: 145pt,
          line(start: (0pt, 0pt), end: (0pt, -65pt), stroke: 0.9pt + gray))
        #place(top + left, dx: 30pt, dy: 145pt,
          line(start: (0pt, 0pt), end: (75pt, -65pt), stroke: 0.9pt + gray))
        #place(top + left, dx: 105pt, dy: 145pt,
          line(start: (0pt, 0pt), end: (-75pt, -65pt), stroke: 0.9pt + gray))
        #place(top + left, dx: 105pt, dy: 145pt,
          line(start: (0pt, 0pt), end: (0pt, -65pt), stroke: 0.9pt + gray))
        #place(top + left, dx: 30pt, dy: 80pt,
          line(start: (0pt, 0pt), end: (37.5pt, -55pt), stroke: 0.9pt + gray))
        #place(top + left, dx: 105pt, dy: 80pt,
          line(start: (0pt, 0pt), end: (-37.5pt, -55pt), stroke: 0.9pt + gray))

        // Output node
        #place(top + left, dx: 52.5pt, dy: 10pt,
          circle(radius: 15pt, fill: palettes.light.eg, stroke: 1pt + palettes.light.eg,
            align(center + horizon,
              text(fill: white, size: 9pt)[$hat(y)$])))
        // Hidden nodes
        #place(top + left, dx: 15pt, dy: 65pt,
          circle(radius: 15pt, fill: palettes.light.def, stroke: 1pt + palettes.light.def,
            align(center + horizon, text(fill: white, size: 9pt)[$h_1$])))
        #place(top + left, dx: 90pt, dy: 65pt,
          circle(radius: 15pt, fill: palettes.light.def, stroke: 1pt + palettes.light.def,
            align(center + horizon, text(fill: white, size: 9pt)[$h_2$])))
        // Input nodes
        #place(top + left, dx: 15pt, dy: 130pt,
          circle(radius: 15pt, fill: rgb("#e6f0ea"), stroke: 1pt + palettes.light.def,
            align(center + horizon, text(fill: palettes.light.def, size: 9pt)[$x_1$])))
        #place(top + left, dx: 90pt, dy: 130pt,
          circle(radius: 15pt, fill: rgb("#e6f0ea"), stroke: 1pt + palettes.light.def,
            align(center + horizon, text(fill: palettes.light.def, size: 9pt)[$x_2$])))
      ]
      #text(size: 8.5pt, fill: gray)[Input → Hidden → Output]
    ]
  ],
  [
    *Network computation*

    The hidden layer applies ReLU, while the output layer is linear:

    #block(fill: palettes.light.def, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      $
        hat(y) =
        bold(w)^(2)^top
        max(0, bold(W)^(1)^top bold(x)
        + bold(b)^(1)) + b^(2)
      $
    ]

    *Parameters*

    $
      bold(W)^(1) &= mat(1, 1; 1, 1) \
      bold(b)^(1) &= vec(0, -1) \
      bold(w)^(2) &= vec(1, -2) \
      b^(2) &= 0
    $

    #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Model capacity*

      2 inputs, 2 hidden units and 1 output:

      $
        4 + 2 + 2 + 1 = 9
      $

      Only 9 trainable parameters.
    ]
  ]
)

#note[
  *Main takeaway*

  Depth alone does not increase expressive power when all layers are linear. Non-linear activation functions are essential because they allow networks to learn representations and decision boundaries that cannot be expressed by a single affine transformation.
]

== XOR Step by Step: The Whole Batch in Five Matrices

Instead of processing each input independently, the four XOR examples can be processed simultaneously as a single batch.

  *The complete forward pass*

    $
      underbrace(
        mat(0, 0; 0, 1; 1, 0; 1, 1),
        bold(X)
      )
      
      arrow.r
      underbrace(
        mat(0, 0; 1, 1; 1, 1; 2, 2),
        bold(X) bold(W)^(1)
      )
      
      arrow.r
      underbrace(
        mat(0, -1; 1, 0; 1, 0; 2, 1),
        "Add " bold(b)^(1) " to each row"
      )
      
      arrow.r
      underbrace(
        mat(0, 0; 1, 0; 1, 0; 2, 1),
        "ReLU"
      )
      
      arrow.r
      underbrace(
        vec(0, 1, 1, 0),
        bold(X) "OR output"
      )
    
  $

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    #block(fill: palettes.light.def, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Reading the rows*

      Each row represents one input example.

      The inputs $(0,1)$ and $(1,0)$ are mapped to the same hidden representation $(1,0)$.

      ReLU sets the negative activation $-1$ to zero, introducing the non-linearity needed to separate the classes.
    ]
  ],
  [
    #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
      #set text(fill: white)
      *Interpretation*

      The hidden units compute:

      $
        h_1 &= x_1+x_2 \
        h_2 &= max(0, x_1+x_2-1)
      $

      The first unit counts active inputs; the second detects the AND condition.

      The output is:

      $
        hat(y) = h_1 - 2h_2
      $

      This produces exactly the XOR truth table.
    ]
  ]
)

#v(0.5em)

#align(center)[
  #table(
    columns: (1fr, 1fr, 1fr),
    align: center,
    stroke: none,
    table.hline(stroke: 0.8pt),
    [*$x_1$*], [*$x_2$*], [*$hat(y)$*],
    table.hline(stroke: 0.5pt),
    [0], [0], [0],
    [0], [1], [1],
    [1], [0], [1],
    [1], [1], [0],
    table.hline(stroke: 0.8pt),
  )
]

== The Hidden Layer Learned a Representation

The hidden layer transforms the input space into a new representation in which the classes become linearly separable.

#grid(
  columns: (auto, auto),
  gutter: 1em,
  // LEFT COLUMN: GEOMETRIC TRANSFORMATION
  align(center)[
    #box(width: 280pt, height: 135pt)[

      // INPUT SPACE
      #place(top + left, dx: 15pt, dy: 15pt,
        rect(width: 65pt, height: 65pt, stroke: 0.8pt + gray))

      // (0,0): negative
      #place(top + left, dx: 11pt, dy: 76pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + palettes.light.eg, fill: white))

      // (0,1): positive
      #place(top + left, dx: 11pt, dy: 11pt,
        circle(radius: 4pt, fill: palettes.light.def))

      // (1,0): positive
      #place(top + left, dx: 76pt, dy: 76pt,
        circle(radius: 4pt, fill: palettes.light.def))

      // (1,1): negative
      #place(top + left, dx: 76pt, dy: 11pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + palettes.light.eg, fill: white))

      #place(top + left, dx: 8pt, dy: 95pt,
        text(fill: palettes.light.def, size: 8.5pt)[
          Input space $(x_1,x_2)$
        ])

      // TRANSFORMATION ARROW
      #place(top + left, dx: 95pt, dy: 34pt,
        text(size: 7.5pt)[ReLU layer])

      #place(top + left, dx: 95pt, dy: 46pt,
        line(start: (0pt, 0pt), end: (35pt, 0pt),
          stroke: 1pt + gray))

      #place(top + left, dx: 126pt, dy: 43pt,
        polygon(fill: gray,
          (0pt, 0pt), (5pt, 3pt), (0pt, 6pt)))

      // HIDDEN SPACE
      #place(top + left, dx: 145pt, dy: 15pt,
        rect(width: 120pt, height: 65pt,
          stroke: 0.8pt + gray))

      // (0,0) -> (0,0)
      #place(top + left, dx: 141pt, dy: 76pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + palettes.light.eg, fill: white))

      // (0,1),(1,0) -> (1,0)
      #place(top + left, dx: 201pt, dy: 76pt,
        circle(radius: 4pt, fill: palettes.light.def))

      #place(top + left, dx: 185pt, dy: 85pt,
        text(fill: palettes.light.def, size: 7.5pt)[$(0,1),(1,0)$])

      // (1,1) -> (2,1)
      #place(top + left, dx: 261pt, dy: 11pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + palettes.light.eg, fill: white))

      // Decision boundary
      #place(top + left, dx: 175pt, dy: 15pt,
        line(
          start: (0pt, 65pt),
          end: (110pt, 5pt),
          stroke: (
            paint: palettes.light.def,
            thickness: 1pt,
            dash: "dashed"
          )
        )
      )

      #place(top + left, dx: 278pt, dy: 35pt,
        text(fill: palettes.light.def, size: 7pt)[
          $h_1-2h_2=1/2$
        ])

      #place(top + left, dx: 162pt, dy: 105pt,
        text(fill: palettes.light.def, size: 8.5pt)[
          Hidden space $(h_1,h_2)$
        ])
    ]

    #v(0.4em)

    #text(size: 8pt, fill: gray)[
      Circles: positive class · Squares: negative class
    ]
  ]
)
  // RIGHT COLUMN: EXPLANATION
  
    *Input space*

    In the original $bold(x)$-space, no straight line can separate the two XOR classes.


    *Hidden representation*

    After applying the ReLU transformation:

    - The two positive points coincide at $(1,0)$.
    - The negative points are mapped to $(0,0)$ and $(2,1)$.


      *Linear separation*

      The decision boundary:

      $
        h_1 - 2h_2 = 1/2
      $

      separates the positive and negative points.


  *Key takeaway*

  The output layer still computes a linear score, but it operates on the learned representation $bold(h)=phi(bold(x))$ rather than directly on the original input.

  A feedforward network can therefore be understood as:

  #align(center)[
    *Learned representation + Linear score*
  ]

== Learning XOR by Gradient Descent: Width Helps Optimization

Theoretically, two hidden ReLU units are sufficient to represent XOR. However, finding the correct parameters through gradient descent is not always easy.

#grid(
  columns: (1.05fr, 0.95fr),
  gutter: 1em,
  align: top,

  // LEFT COLUMN: EXPERIMENT
  [
    #text(fill: palettes.light.def, weight: "bold", size: 10pt)[
      THE EXPERIMENT
    ]

    - *Data:* the four XOR input points.
    - *Architecture:* 2 inputs, one hidden layer of ReLU units and a linear output.
    - *Initialization:* small random weights.
    - *Optimization:* minimize squared error using gradient descent.
    - *Training:* 5000 steps with learning rate $eta=0.1$.
    - *Success criterion:* all four outputs must be within $0.1$ of their target values.
    - *Repetitions:* 200 independent random initializations for each hidden-layer width.
  ],

  // RIGHT COLUMN: BAR CHART
  align(center)[
    #text(fill: palettes.light.def, weight: "bold", size: 10pt)[
      SUCCESSFUL TRAINING RUNS
    ]

    #v(0.3em)

    #box(width: 210pt, height: 155pt)[

      // Y-axis label
      #place(top + left, dx: -15pt, dy: 55pt,
        rotate(-90deg,
          text(size: 8pt)[Successful runs (%)])
      )

      // Axes
      #place(top + left, dx: 35pt, dy: 10pt,
        line(start: (0pt, 0pt), end: (0pt, 105pt),
          stroke: 0.8pt + black))

      #place(top + left, dx: 35pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (165pt, 0pt),
          stroke: 0.8pt + black))

      // Y-axis ticks
      #place(top + left, dx: 35pt, dy: 20pt,
        line(start: (0pt, 0pt), end: (4pt, 0pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 12pt, dy: 16pt,
        text(size: 8pt)[100])

      #place(top + left, dx: 35pt, dy: 67.5pt,
        line(start: (0pt, 0pt), end: (4pt, 0pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 17pt, dy: 63.5pt,
        text(size: 8pt)[50])

      #place(top + left, dx: 25pt, dy: 111pt,
        text(size: 8pt)[0])

      // Bar 1: 2 units -> 23%
      #place(top + left, dx: 48pt, dy: 93.15pt,
        rect(width: 22pt, height: 21.85pt, fill: palettes.light.rule))
      #place(top + left, dx: 53pt, dy: 82pt,
        text(fill: palettes.light.rule, size: 8pt)[23])
      #place(top + left, dx: 59pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 56pt, dy: 121pt,
        text(size: 8pt)[2])

      // Bar 2: 4 units -> 71%
      #place(top + left, dx: 85pt, dy: 47.55pt,
        rect(width: 22pt, height: 67.45pt, fill: palettes.light.rule))
      #place(top + left, dx: 90pt, dy: 36pt,
        text(fill: palettes.light.rule, size: 8pt)[71])
      #place(top + left, dx: 96pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 93pt, dy: 121pt,
        text(size: 8pt)[4])

      // Bar 3: 8 units -> 98%
      #place(top + left, dx: 122pt, dy: 21.9pt,
        rect(width: 22pt, height: 93.1pt, fill: palettes.light.rule))
      #place(top + left, dx: 127pt, dy: 10pt,
        text(fill: palettes.light.rule, size: 8pt)[98])
      #place(top + left, dx: 133pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 130pt, dy: 121pt,
        text(size: 8pt)[8])

      // Bar 4: 16 units -> 100%
      #place(top + left, dx: 159pt, dy: 20pt,
        rect(width: 22pt, height: 95pt, fill: palettes.light.rule))
      #place(top + left, dx: 162pt, dy: 9pt,
        text(fill: palettes.light.rule, size: 8pt)[100])
      #place(top + left, dx: 170pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 165pt, dy: 121pt,
        text(size: 8pt)[16])

      // X-axis label
      #place(top + left, dx: 92pt, dy: 137pt,
        text(size: 8pt)[Hidden units])
    ]
  ]
)

  *Why does width help?*

  With exactly the minimum capacity required (2 hidden units), training often gets stuck because one of the neurons can become a *dead ReLU neuron*.

  This happens when its pre-activation is negative for all four training examples. Since ReLU outputs zero and its gradient is also zero in this region, the neuron receives no gradient and cannot recover through ordinary gradient descent.

  Increasing the number of hidden units makes it easier to find a suitable configuration of weights and biases.


  *Experimental conclusion*

  The success rate increases substantially with hidden-layer width:

  #align(center)[
    $23% quad -> quad 71% quad -> quad 98% quad -> quad 100%$
  ]

  A wider network provides additional optimization flexibility, even when a narrower network is already theoretically expressive enough to represent the target function.


== How a Hidden Neuron Works (Template Matching)


In a dense (fully-connected) neural network, the pre-activation value $z$ of a single neuron is computed via the dot product between the weight vector $bold(w)$ and the input vector $bold(x)$, plus a bias term $b$:

$ z = bold(w)^top bold(x) + b = ||bold(w)|| ||bold(x)|| cos(theta) + b $

Where $theta$ is the angle between the two vectors $bold(w)$ and $bold(x)$:
 - For inputs of similar length (norm), the value $z$ is *largest* when $cos(theta) = 1$ (i.e., $theta = 0^degree$), meaning when the input $bold(x)$ closely resembles the weight vector $bold(w)$.
- The role of weights and bias:* Each hidden unit acts as a *learned template acquired during training. The bias $b$ acts as a threshold, setting how close the match must be for the neuron to activate.

Suppose we have a black-and-white image of size $8 times 8$ pixels. 

To feed it into a dense layer, the image is *flattened* into a single one-dimensional vector of $64$ inputs:
#figure(
  image("../images/2/flattender_image.jpeg", width: 100%)
)

When trained on handwritten digits, first-layer neurons become specialized detectors of basic strokes: vertical lines, horizontal lines, or small loop.


#block(
  fill: rgb("#f0fdf4"),
  stroke: (left: 2.5pt + palettes.light.def),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  *The Fixed-Position Problem:* 
  A unit of this kind is strictly tied to fixed pixel coordinates[. If the exact same dark stroke (e.g., a vertical line) appears shifted to the bottom-right instead of the top-left, this neuron *will not activate*: the network must train another separate unit from scratch to detect it in the new location.
  
  *The Solution (Convolutional Neural Networks - CNNs):* 
  To avoid this redundancy, convolutional networks reuse a single detector (filter/kernel) across *every position* of the image (*weight sharing*).
  ]
]

== Familiar Algorithm that uses dGradient Descent
Training a neural network relies on the exact same optimization recipe used for linear models: we define a model architecture, select a cost function $J(bold(theta))$ to measure errors, and iteratively adjust the parameters in the opposite direction of the gradient:

$ bold(theta) arrow.l bold(theta) - eta nabla_(bold(theta)) J $

However, introducing non-linear activation functions fundamentally changes the shape of the error surface, transforming $J(bold(theta))$ into a *non-convex landscape*:
- *Linear Models (Convex):* The loss surface resembles a smooth bowl with a single global minimum Regardless of where optimization begins, gradient descent is guaranteed to reach the optimal solution.
- *Neural Networks (Non-Convex):* The loss surface contains multiple valleys (local minima). Gradient descent can easily get stuck in a suboptimal valley, meaning the quality of the final trained model depends heavily on the initial parameter values $bold(theta)$.

#figure(
  image("../images/2/10.png", width: 100%),
  caption: [While convex functions guarantee convergence to a single optimal point, non-convex functions present multiple traps where gradient descent can stall.]
)

Because the starting point dictates the optimization path, initializing weights properly is critical. Two rules must be followed:

#block(
  fill: palettes.light.def.transparentize(86%),
  stroke: (left: 2pt + palettes.light.def),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  *1. Keep initial values small:* 
  Large initial weights push activation functions into their flat, saturated tails where gradients are near zero (halting learning). Small weights keep neurons inside their active, *non-saturated operating region*, ensuring strong gradients flow from the very first step.

  *2. Assign values randomly (Symmetry Breaking):* 
  If every neuron in a layer starts with the exact same weight (for instance, all zeros), every unit will produce identical outputs and receive identical gradient updates during backpropagation. As a result, the neurons remain permanently redundant and fail to learn distinct features. Random initialization *breaks this symmetry*, forcing each neuron to specialize.
]

== Mini-Batch Stochastic Gradient Descent (SGD)

Instead of computing the exact gradient across the entire dataset—which is computationally expensive for large datasets—neural networks are typically trained using small random subsets of data called *mini-batches*. 

#block(
  fill: palettes.light.def.transparentize(86%),
  stroke: (left: 2pt + palettes.light.def),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  #align(center)[
    #text(weight: "bold", fill: palettes.light.def)[Algorithm 1 — Mini-Batch Stochastic Gradient Descent]
  ]
  #v(0.5em)
  *Input:* training set, mini-batch size $m$, learning rate $eta$, and parameters $bold(theta)$

  *Repeat until validation error stops improving:*
    + *Sample a mini-batch:* Randomly select $m$ training examples to form a mini-batch $cal(B)$.

    + *Estimate the gradient:* Compute the average gradient of the loss function:
      $ hat(bold(g)) = 1 / m sum_(i in cal(B)) nabla_(bold(theta)) ell(f(bold(x)^((i)); bold(theta)), y^((i))) $


    + *Update parameters:* Take a step in the opposite direction of the estimated gradient:
    $ bold(theta) arrow.l bold(theta) - eta hat(bold(g)) $
]

Problems of minibatch:  
- *Unbiased Estimation:* Although $hat(bold(g))$ is a noisy approximation of the true full-dataset gradient $nabla_(bold(theta)) J$, it is *unbiased*—meaning that, on average, it points in the exact right direction.
- *Epochs and Backpropagation:* A complete pass over all $n$ training examples is called an *epoch*. In practice, the individual gradients $nabla_(bold(theta)) ell$ are efficiently computed using the *backpropagation* algorithm.

Selecting the size $m$ involves a trade-off between computational efficiency and gradient accuracy. Statistically, the noise (standard deviation) of the average of $m$ independent samples decreases proportionally to $1 / sqrt(m)$:

  - *Diminishing Returns:* Because of the square-root relationship, increasing the mini-batch size by $100 times$ reduces the gradient noise by only $10 times$.
  - *Typical Values:* In practice, choosing $m$ between *$32$ and $512$* provides a good balance between fast convergence, hardware parallelization, and regularizing noise.

#figure(
  image("../images/2/11.png", width: 70%),
  caption: [The gradient estimation noise drops rapidly at first (from $m=1$ to $m=32$), then exhibits diminishing returns for larger mini-batch sizes.]
)

== Probabilistic Interpretation of Neural Networks
Rather than outputting a single isolated number, a neural network defines a conditional *probability distribution*:
 $ p_"model"  (y | bold(x); bold(theta)) $
 over all possible target outcomes $y$ given an input $bold(x)$.

To train the network, we apply the *Maximum Likelihood* principle: we aim to find the parameters $bold(theta)$ that assign the highest possible probability to the true, observed targets in the training set. 

#definition[*Maximum Likelihood Principle:*][Choose the parameters $bold(theta)$ that maximize the likelihood of the observed training data:
  $ hat(bold(theta)) = max_(bold(theta)) product_(i=1)^n p_"model"  (y^((i)) | bold(x)^((i)); bold(theta)) $
]

Because multiplying probabilities is numerically unstable and turning products into sums makes differentiation easier, we equivalently minimize the *average negative log-probability* (also known as *cross-entropy*):

$ J(bold(theta)) = - 1 / n sum_(i=1)^n log p_"model"  (y^((i)) | bold(x)^((i)); bold(theta)) $

In expectation notation, this is written as:
$ J(bold(theta)) = - EE_(bold(x), y tilde hat(p)_"data") log p_"model"  (y | bold(x)) $
where $hat(p)_"data"$ represents the empirical distribution that assigns an equal probability of $1/n$ to each training pair.

#example[ 
  Suppose an image classifier evaluates three training images and assigns the following probabilities to their respective true classes: *$0.9$*, *$0.6$*, and *$0.2$*. 

  Using the negative log-likelihood cost function (with natural logarithms):
  $ J &= - 1 / 3 (log 0.9 + log 0.6 + log 0.2) \
      &approx 1 / 3 (0.11 + 0.51 + 1.61) = 0.74 $

  *Key Takeaway:* Notice how the cost behaves non-linearly. The poorly predicted image (assigned only a $0.2$ probability) contributes *$1.61$* to the sum—far more than the other two combined—forcing the optimizer to focus heavily on correcting bad predictions.
]

The probabilistic interpretation of neural networks offers several advantages:
- *Automatic Cost Design:* You only need to choose an appropriate output probability distribution $p_"model"  (y | bold(x))$ for your task (e.g., Gaussian for regression, Categorical/Softmax for multi-class classification), and the exact cost function follows automatically.
- *Modular Regularization:* If you need to prevent overfitting, you can seamlessly append a regularization penalty term $lambda Omega(bold(theta))$ directly to this objective function.

=== Derivation: How a Gaussian Output Yields Squared Error
To understand how standard loss functions emerge from Maximum Likelihood, consider a regression problem where we assume the true target $y$ equals the network's prediction $f(bold(x); bold(theta))$ corrupted by Gaussian noise with fixed variance $s^2$:

$ p_"model" (y | bold(x)) = cal(N)(y; f(bold(x); bold(theta)), s^2) = 1 / sqrt(2 pi s^2) exp(- (y - f(bold(x); bold(theta)))^2 / (2 s^2)) $

Taking the negative logarithm gives the sample loss:
$ - log p_"model" (y | bold(x)) = 1 / (2 s^2) (y - f(bold(x); bold(theta)))^2 + 1 / 2 log(2 pi s^2) $

When averaging over all $n$ training examples to form the total cost function $J(bold(theta))$, the trailing logarithmic term does not depend on the network parameters $bold(theta)$ and acts merely as an additive constant:

$ J(bold(theta)) = 1 / (2 s^2) dot 1 / n sum_(i=1)^n (y^((i)) - f(bold(x)^((i)); bold(theta)))^2 + "const" $

*Key Conclusion:* Maximizing likelihood under a Gaussian assumption is mathematically equivalent to minimizing the *Mean Squared Error (MSE)*. The further an observed value $y$ falls from the prediction, the lower its probability, causing the penalty to grow quadratically with the residual.

#note[If the dataset contains many outliers, the Gaussian assumption breaks down; assuming a Laplace distribution instead yields the more robust Mean Absolute Error, $|y - f(bold(x))|$.]

#figure(
  image("../images/2/12.png", width: 40%),
  caption: [Under a Gaussian model, the probability drops rapidly as the residual increases, translating into a quadratic penalty.]
)

=== How the Network Parameterizes $p_"model" (y | bold(x))$
A neural network does not directly output a probability density curve; instead, it outputs the *parameters* $bold(omega) = f(bold(x); bold(theta))$ of a chosen probability distribution family $D(y; bold(omega))$:

#figure(
  image("../images/2/13.png", width: 100%)
)

#figure(
  image("../images/2/14.png", width: 70%),
  caption: [Training shifts the predicted distribution centers ($hat(y)$) toward the observed ground-truth values ($y_A, y_B$).]
)

#example[
  Suppose house prices follow a Gaussian distribution with fixed standard deviation $s = 20$ thousand EUR. For each house, the network predicts only the mean $hat(y) = f(bold(x); bold(theta))$ of its bell curve:
  
  - For House A, the network predicts $hat(y) = 300$, while the actual observed price is $y_A = 310$.
  - For House B, the network predicts $hat(y) = 420$, while the actual observed price is $y_B = 400$.
  ]
  
#note[During training, gradient descent adjusts $bold(theta)$ to shift each bell curve horizontally so that its peak sits directly over the true observed price $y$, thereby maximizing the likelihood of the data.
]

===  Summary: Four Standard Distributions and Their Losses
Depending on the nature of the target variable $y$, choosing a specific output distribution automatically dictates both the final layer's activation function and the corresponding loss function ($-log p_"model" $):

#{show table.cell: set text(size: 9pt)
  table(
  columns: (auto, auto, auto, auto),
  inset: 8pt,
  align: left + horizon,
  stroke: (x: none, y: 0.5pt + luma(180)),
  table.header(
    [*Problem Type*], [*Network Output*], [*Distribution \ $p_"model" (y | bold(x))$*], [*Resulting Loss ($-log p_"model" $)*]
  ),
  [Regression], [Mean $hat(y)$], [$1 / sqrt(2 pi s^2) exp(- (y - hat(y))^2 / (2 s^2))$], [$(y - hat(y))^2$ *(MSE, up to constants)*],
  [Binary ($y in {0, 1}$)], [$hat(y) = sigma(z)$], [$hat(y)^y (1 - hat(y))^(1 - y)$], [$-y log hat(y) - (1 - y) log(1 - hat(y))$ *(BCE)*],
  [Multi-class ($k$ classes)], [$hat(bold(y)) = "softmax"(bold(z))$], [$p(y = i | bold(x)) = hat(y)_i$], [$-log hat(y)_y$ *(Cross-Entropy)*],
  [Robust Regression], [Center $hat(y)$], [$1 / (2 gamma) exp(- (|y - hat(y)|) / gamma)$], [$|y - hat(y)|$ *(MAE, up to constants)*]
)
}

#note[Spread parameters like $s^2$ or $gamma$ are typically treated as fixed constants, though a network can also be designed to predict its own uncertainty $s^2$, or output weights for a Mixture of Gaussians in Mixture Density Networks.]


== Optimal Predictors and Output Layer Design

Assuming a neural network has unlimited capacity (i.e., it could approximate *any* arbitrary function), the choice of loss function directly dictates the statistical property of $y$ given $bold(x)$ that the network converges to:
- *Squared Error $(y - f(bold(x)))^2$:* Minimizing the squared error trains the network to predict the conditional *mean* of $y$ given $bold(x)$.
- *Absolute Error $|y - f(bold(x))|$:* Minimizing the absolute error trains the network to predict the conditional *median* of $y$ given $bold(x)$.

#example[ *Worked Example — Delivery Times on a Single Route*
  #figure(
    image("../images/2/15.png", width: 70%)
  )
  Suppose observed delivery times (in days) for a specific route are: *$1, 1, 2, 2, 14$*:
  - A model trained with *squared error* outputs the mean: *$4$ days*—a value skewed by the single $14$-day outlier that no customer actually experiences.
  - A model trained with *absolute error* outputs the median: *$2$ days*, which accurately reflects a typical delivery.

  *Takeaway:* Choose the loss function based on the target statistic your application actually needs.]
  
  #note[When using saturating output units to predict probabilities, both squared and absolute errors suffer from vanishingly small gradients; cross-entropy avoids this saturation and works much better.]

Designing the output layer of a neural network follows a straightforward rule: *first decide which probability distribution best models $y | bold(x)$; the appropriate output activation unit and loss function follow automatically.*

#table(
  columns: (auto, auto, auto, auto),
  inset: 8pt,
  align: left + horizon,
  stroke: (x: none, y: 0.5pt + luma(180)),
  table.header(
    [*Target $y$*], [*Distribution $p(y | bold(x))$*], [*Output Unit*], [*Loss Function*]
  ),
  [A real number], [Gaussian (bell curve) centered at $hat(y)$], [Linear: $hat(y) = z$], [Squared error],
  [Binary (`yes` / `no`)], [Bernoulli: $P(y = 1) = hat(y)$], [Sigmoid: $hat(y) = sigma(z)$], [Binary cross-entropy],
  [One of $k$ classes], [Categorical (one probability per class)], [Softmax], [Cross-entropy],
  [Several of $k$ labels], [$k$ independent Bernoulli (`yes` / `no`)], [$k$ Sigmoids], [Sum of binary cross-entropies],
  [A real number with multiple plausible values], [Mixture of Gaussians], [Softmax ($pi_i$) + Linear ($mu_i$) + $"exp"(s_i)$], [Mixture negative log-likelihood]
)
==  Linear Units: Modelling the Gaussian Output

For continuous regression targets, a linear output unit computes an affine transformation of the hidden features $bold(h)$ without applying any non-linear squashing function:

$ hat(y) = bold(w)^top bold(h) + b, quad p(y | bold(x)) = cal(N)(y; hat(y), s^2) quad arrow.r.double quad "Squared Error Loss" $

*Optimization Advantage:* Because a linear unit has a constant slope of $1$ everywhere, it never saturates. This guarantees that gradients never vanish due to the output layer itself, allowing smooth learning regardless of how far the prediction is from the target.

#block(
  fill: palettes.light.def.transparentize(86%),
  stroke: (left: 3pt + palettes.light.def),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  *Predicting Uncertainty (Heteroscedastic Regression):*
  Instead of assuming a fixed noise level, the network can output two numbers: the predicted mean $hat(y)$ and an unconstrained spread parameter $v$. To ensure the variance $s^2$ remains strictly positive, we pass $v$ through the *softplus* function:
  $ s^2 = zeta(v) = log(1 + e^v) > 0 $
]
#example[When predicting house prices, the model can express both value and confidence—such as *"300k EUR $plus.minus$ 20k"* for a standard apartment, versus *"1.2M EUR $plus.minus$ 300k"* for a unique villa.
]

#figure(
  image("../images/2/16.png", width: 60%),
  caption: [Unlike saturating activation functions whose slopes flatten out at extreme values, a linear unit maintains a constant derivative.]
)

== Sigmoid Units: Deriving the Bernoulli Output
For binary classification: 
$ y in {0, 1} $

the network must output a valid probability: 
$ P(y = 1 | bold(x)) in [0, 1] $
Starting from a single scalar logit $z$, we assume the unnormalized log-probability is linear in $z$:

$ log tilde(P)(y) = y z quad arrow.r.double quad tilde(P)(y) = e^(y z) $

Evaluating for both classes gives $tilde(P)(1) = e^z$ and $tilde(P)(0) = 1$. Normalizing by their sum yields the *sigmoid* function $sigma(z)$:

$ P(y = 1) = e^z / (1 + e^z) = sigma(z), quad P(y = 0) = 1 / (1 + e^z) = sigma(-z) $

Both cases can be written compactly as $P(y) = sigma((2y - 1)z)$. Taking the negative logarithm gives the binary cross-entropy loss in terms of the softplus function $zeta(a) = log(1 + e^a)$:

$ ell = -log sigma((2y - 1)z) = zeta((1 - 2y)z) $

#figure(
  image("../images/2/17.png", width: 60%),
  caption: [The loss penalizes wrong predictions linearly while flattening out only when the logit strongly favors the correct class.]
)

=== Why Cross-Entropy Beats Squared Error on Sigmoids
Pairing a sigmoid output with squared error loss $(1 - sigma(z))^2$ causes severe training bottlenecks due to saturation. Differentiating squared error with respect to the logit $z$ reveals:

$ (partial) / (partial z) (1 - sigma(z))^2 = -2(1 - sigma(z)) underbrace(sigma(z)(1 - sigma(z)), "slope of " sigma arrow.r 0 " when saturated") $

#example[
Consider a confident mistake: the network predicts $hat(y) = 0.007$ ($z = -5$), even though the correct label is $y = 1$. 

#figure(
  image("../images/2/18.png", width: 80%),
  caption: [Cross-entropy maintains a large gradient when $z$ is far on the wrong side, whereas squared error's gradient vanishes.]
)

The sigmoid is saturated in this region, so its derivative is almost zero:

- *Squared error:* The gradient has magnitude only *$0.013$*, roughly $75 times$ weaker than the cross-entropy gradient. The model therefore receives very little feedback precisely when it needs the most correction.
- *Cross-entropy:* The logarithm cancels the sigmoid's saturation, reducing the gradient to $hat(y) - y$. Here, this is $0.007 - 1 approx -0.993$, which provides a strong corrective signal. As the prediction becomes correct, the gradient smoothly approaches $0$.
]


== 4. Softmax Units for Multi-Class Outputs
To generalize binary classification to $k$ mutually exclusive classes, the network outputs a vector of raw logits $bold(z) in RR^k$ and normalizes them into a categorical probability distribution via the *softmax* function:

$ "softmax"(bold(z))_i = e^(z_i) / (sum_(j=1)^k e^(z_j)), quad i = 1, dots, k $

For a true target class $y$, the negative log-likelihood loss simplifies to:

$ ell = -log "softmax"(bold(z))_y = -z_y + log sum_j e^(z_j) $

*Intuition & Gradient:* The first term ($-z_y$) directly pushes the true class logit upward, while the second term ($log sum_j e^(z_j) approx max_j z_j$) pushes all logits downward—penalizing the largest incorrect logit most heavily. The gradient takes the clean, intuitive form:
  $ nabla_(bold(z)) ell = "softmax"(bold(z)) - bold(e)_y quad ("predicted probabilities minus one-hot target") $

#example[*Worked Example ($k = 3$, True Class $y = 2$):*
#figure(
  image("../images/2/19.png", width: 70%),
  caption: [Softmax exponentiates and normalizes raw logits so they form a valid probability distribution summing to $1$.]
)  Given raw logits $bold(z) = (2, 1, 0.1)$:
  1. Exponentiate: $e^(bold(z)) = (7.39, 2.72, 1.11)$, with a sum of $11.21$.
  2. Normalize: $"softmax"(bold(z)) = (0.659, 0.242, 0.099)$.
  3. Compute Loss: $ell = -log(0.242) = 1.42$.
  4. Compute Gradient: $nabla_(bold(z)) ell = (0.659, 0.242 - 1, 0.099) = (0.659, -0.758, 0.099)$.
]

=== Softmax in Practice: Numerical Stability and Saturation
 *Preventing Overflow via Shifting:* Adding any constant $c$ to every logit leaves the softmax output mathematically unchanged because $e^c$ cancels out in the numerator and denominator. In practice, we always subtract the maximum logit first to prevent floating-point overflow:
  $ "softmax"(bold(z)) = "softmax"(bold(z) - max_i z_i) $

  #figure(
    image("../images/2/20.png", width: 50%),
    caption: [As a single logit grows much larger or smaller than the rest, the softmax output saturates near $1$ or $0$.]
  )
  #example[*For $bold(z) = (1000, 1001, 1002)$*:
  - Computing $e^(1000) approx 10^(434)$ directly exceeds standard 64-bit floating-point limits ($approx 10^(308)$), causing `NaN` errors. 
  - Shifting by subtracting $1002$ yields $(-2, -1, 0)$, whose exponentials $(0.135, 0.368, 1)$ safely normalize to $(0.090, 0.245, 0.665)$.
  ]

*Handling Saturation:* When one logit dominates the others, softmax behaves like a *"winner-takes-all"* switch—pushing the winning probability toward $1$ and all others toward $0$. Just as with sigmoids, pairing softmax with *cross-entropy* allows the logarithm to undo the exponential saturation so learning continues smoothly, whereas pairing it with squared error causes gradients to vanish and training to stall.

== Mixture Density Networks (MDNs) for Multimodal Targets
Standard regression models output a single conditional mean, which fails when a single input $bold(x)$ corresponds to multiple valid target values $y$ (a multimodal distribution). 

*Mixture Density Networks* solve this by modeling $p(y | bold(x))$ as a weighted sum of $K$ Gaussian bell curves:

$ p(y | bold(x)) = sum_(c=1)^K pi_c (bold(x)) cal(N)(y; mu_c (bold(x)), s_c^2 (bold(x))) $

To parameterize this mixture, the neural network outputs three distinct groups of parameters for each component $c = 1, dots, K$:
- *Mixing Weights $pi_c (bold(x))$:* Computed via a *softmax* layer over $K$, ensuring all weights are positive and sum to $1$.
- *Centers (Means) $mu_c (bold(x))$:* Computed using *linear units* to represent the peak locations of each Gaussian component.
- *Spreads (Variances) $s_c^2 (bold(x))$:* Passed through a strictly positive activation function such as *softplus* ($zeta$) or *exponential* ($"exp"$).

#figure(
  image("../images/2/21.png", width: 50%),
  caption: [At $x = 0.5$, the conditional distribution $p(y | x = 0.5)$ exhibits three distinct peaks, which a 3-component Gaussian mixture captures accurately.]
)

#block(
  fill: palettes.light.def.transparentize(86%),
  stroke: (left: 2pt + palettes.light.def),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  *Why MDNs Matter (Inverse Problems):*
  In inverse kinematics—such as predicting a robot arm's joint angles from a desired hand position—multiple distinct angle configurations can place the hand at the exact same coordinates. 
  
  Training a standard network with *squared error* forces it to predict the *average* of those valid angles, producing an intermediate posture that is physically wrong. MDNs preserve all valid solutions simultaneously as distinct peaks.
]

== Designing and Training Output Layers
The complete workflow for designing and optimizing neural network outputs follows four sequential steps:

+ *Choose the Distribution $p_"model" (y | bold(x))$:* Match the probabilistic model to the target domain (Gaussian, Bernoulli, Categorical, or Mixture of Gaussians).
+ *Select the Output Unit:* Use the appropriate activation to parameterize that distribution (Linear for mean $hat(y)$, Sigmoid for $P(y = 1)$, or Softmax for $k$ class probabilities).
+ *Derive the Loss Function:* Apply the negative log-likelihood $-log p_"model"(y | bold(x))$ (yielding Squared Error, Binary Cross-Entropy, Cross-Entropy, or Mixture NLL).
+ *Train with Mini-Batch SGD:* Optimize parameters iteratively using noisy but unbiased gradient estimates $hat(bold(g)) approx nabla_(bold(theta)) J$.

#block(
  fill: palettes.light.thm.transparentize(86%),
  stroke: (left: 2pt + palettes.light.thm),
  inset: 12pt,
  radius: 4pt,
  width: 100%,
)[
  *Three Golden Rules to Remember:*
  - *The loss sets the statistic:* Squared error converges to the *mean*, whereas absolute error converges to the *median* (e.g., on data $1, 1, 2, 2, 14$, squared error predicts $4$ while absolute error predicts $2$).
  - *Match unit and loss:* Always pair sigmoid or softmax units with cross-entropy so the gradient simplifies to $hat(y) - y$, staying strong when predictions are wrong. Using squared error causes gradients to vanish upon saturation.
  - *Compute safely:* Always compute losses directly *"with logits"* rather than taking the logarithm of raw probabilities that might underflow to $0$, and shift softmax inputs by subtracting $"max"_i z_i$ to prevent numerical overflow.
]

== Hidden Layer Design and Activation Functions

These represent the two main overarching objectives of the
lecture on neural network architecture:

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  [
    #yourturn[
    Which activation function should the hidden units use?"
    #line(length: 17em, stroke: palettes.light.eg)
    The choice of activation function depends on several factors:

    - *Network depth:* deeper networks require activation functions
      that allow gradients to propagate effectively.
    - *Data distribution:* the input distribution influences the
      activation values and the risk of neuron saturation.
    - *Learning dynamics:* activation functions should provide
      suitable gradients to ensure effective training.

    For example, ReLU is often preferred over sigmoid in deep
    networks because it does not saturate for positive inputs.
  ]
  ],
  [
    #yourturn[
    How many layers and how many units should the network have?
    #line(length: 17em, stroke: palettes.light.eg)
    The choice of activation function depends on several factors:
      The network architecture should be selected according to:

      - *Problem complexity:* more complex tasks may require greater
        representational capacity.
      - *Training data:* the number and distribution of available
        samples influence the appropriate network size.
      - *Overfitting:* excessively large networks may memorize the
        training data instead of generalizing.
      - *Gradient propagation:* network depth and activation
        functions must be chosen to avoid vanishing gradients.

      The final architecture should provide sufficient
      representational capacity while maintaining stable training
      and good generalization.
    ]
  ],
)

These questions refer to the introductory exercise on signal
propagation through a chain of ten sigmoid activation functions,
highlighting the *vanishing gradient problem*.

#example[Maximum Sigmoid Derivative][
  The sigmoid activation function is defined as:

  $
    sigma(z) = 1 / (1 + e^(-z))
  $

  Its derivative is:

  $
    sigma'(z) = sigma(z)(1 - sigma(z))
  $

  Since the maximum of $x(1-x)$ over $x in [0,1]$
  occurs at $x = 0.5$, the largest possible derivative is:

  $
    sigma'(0) = 0.5 (1 - 0.5) = 0.25
  $
]

#theorem[Maximum Gradient Product][
  Consider a chain of ten sigmoid activation functions.
  Since each derivative is bounded by $0.25$, their product
  cannot exceed:

  $
    product_(i=1)^10 sigma'(z_i)
    <= (0.25)^10
    approx 9.54 dot 10^(-7)
  $

  Therefore, even under the most favorable conditions,
  the gradient is reduced to an extremely small value.
]

#definition[Vanishing Gradient Problem][
  During backpropagation, gradients are propagated backwards
  through the network by repeatedly applying the chain rule.

  When sigmoid activation functions are stacked across
  multiple layers, their derivatives are multiplied together,
  causing the gradient to decrease exponentially.

  Consequently, the gradient reaching the first layer
  becomes extremely small, resulting in:

  - Almost zero updates to the weights of early layers.
  - Very slow learning in the first layers.
  - Difficulty learning useful low-level features.
]

#note[
  *Key intuition*

  The deeper the network, the more derivatives are multiplied
  during backpropagation. If these derivatives are consistently
  smaller than one, the gradient can become vanishingly small
  before reaching the earliest layers.

  This is one of the main motivations for using alternative
  activation functions, such as ReLU, in deep neural networks.
]

== Choosing the Hidden Unit

Every hidden unit performs a two-step computation: an *affine pre-activation* followed by a point-wise *non-linear activation*. Since units share the same linear structure, they differ *only* in the choice of $g$:
$ z = bold(w)^top bold(x) + b quad arrow.r.long quad h = g(z) $


#definition[Desiderata for the Activation Function $g$][
  For a deep network to train effectively and express complex functions, $g$ should satisfy three properties:
  + *Non-linearity:* Without non-linearity, composing multiple layers collapses into a single affine transformation (e.g., failing on non-linearly separable tasks like XOR).
  + *Non-zero gradient ($g'(z) != 0$):* Because gradient-based optimization updates weights via $g'(z)$, the slope must remain non-zero across the typical domain of $z$ to prevent vanishing gradients.
  + *Computational efficiency:* Evaluated millions of times across forward and backward passes, requiring fast, low-overhead operations.
] <def:activation-desiderata>

#remark[
  *Model Selection Rule:* Determining which $g$ works best analytically is rarely possible. In practice, test a small set of standard candidates and compare their performance on the *validation set*.
]

#example[Modern Default: Rectified Linear Unit (ReLU)][
  The standard default activation for modern deep architectures is defined as:
  
    $ "ReLU"(z) = max(0, z) $
  #align(center)[
    #canvas({
      import cetz.draw: *

      // Axes
      line((-4.5, 0), (4.5, 0), mark: (end: ">"))
      line((0, -0.5), (0, 4.5), mark: (end: ">"))

      // Axis labels
      content((4.6, 0), [$z$], anchor: "west")
      content((0, 4.6), [$f(z)$], anchor: "south")

      // ReLU negative branch
      line((-4, 0), (0, 0), stroke: (paint: palettes.light.eg, thickness: 2pt))

      // ReLU positive branch
      line((0, 0), (4, 4), stroke: (paint: palettes.light.eg, thickness: 2pt))

      // Origin
      content((-0.15, -0.25), [$0$])

      // Labels
      content((-2.5, 0.3), [$f(z)=0$])
      content((1.8, 2.8), [$f(z)=z$])
    })
  ]
]

#figure(
  image("../images/2/22.png", width: 100%),
  caption: [Diffferent types of activation functions and their derivatives.]
)


#example[Numerical Comparison ($z = -0.15$)][
  
#grid(
  columns: (auto, auto),
  gutter: 1.5em,
  align: horizon,
  [
    Consider a single hidden unit with:
    - inputs: $bold(x) = (0.1, 0.4)^top$
    - weights: $bold(w) = (0.5, -0.5)^top$
    - bias: $b = 0$

    $ z = (0.5)(0.1) + (-0.5)(0.4) = -0.15 $
  ],
  [ #figure(
      image("../images/2/23.png", width: 100%)
    )
  ],
  [
   
  ]
)
 #align(center)[
      #table(
        columns: 3,
        stroke: none,
        align: (left, center, center),
        table.hline(),
        [*Metric*], [*Sigmoid $sigma(z)$*], [*Hyperbolic Tangent $tanh(z)$*],
        table.hline(),
        [Output $g(z)$], [$0.463$], [$-0.149$],
        [Slope $g'(z)$], [$0.249$], [*$0.978$*],
        table.hline(),
      )
    ]
  - *Stronger gradient flow:* Near $z = 0$, $tanh$ propagates a gradient roughly *4 times larger* than sigmoid, since $tanh'(0) = 1$ whereas $sigma'(0) = 1/4$.
  - *Zero-centered output:* For small $z$, $tanh(z) approx 0$, whereas $sigma(z) approx 0.5$ (strictly positive).
]

#remark[
  *Geometric Equivalence:* $tanh$ is simply a rescaled and shifted version of the logistic sigmoid:
  $ tanh(z) = 2 sigma(2z) - 1 $
  Stretching the codomain from $(0, 1)$ to $(-1, 1)$ increases the maximum slope by a factor of $4$ while preserving the identical S-shaped curve.
]

#note[
  *Non-Zero Centered Outputs (Sigmoid):* Because $sigma(z) > 0$ for all $z$, every activation $h_j$ fed into the next layer is strictly positive. Since the gradient with respect to incoming weights is
  $ frac(partial J, partial w_j) = delta dot h_j $
  all weight updates for a given unit share the exact same sign ($"sign"(delta)$). Consequently, weights can only increase together or decrease together, forcing optimization along an inefficient *zig-zag path*.
]

#remark[
  *Where Sigmoids Remain Useful:* Despite these drawbacks in deep hidden layers, $sigma$ and $tanh$ remain standard choices for *output layers* (e.g., modeling probabilities in binary classification) and as *gating mechanisms* in recurrent architectures (LSTM, GRU).
]

== Vanishing Gradients

#theorem[Exponential Gradient Decay in Deep Sigmoid Networks][
  Consider an $L$-layer scalar network defined by $h_l = g(z_l)$, $z_l = w_l h_(l-1) + b_l$, and $h_0 = x$. By the chain rule, since $partial h_l / partial h_(l-1) = g'(z_l) w_l$, the gradient at the first layer is:
  $ frac(partial J, partial w_1) = frac(partial J, partial h_L) dot g'(z_L) w_L dots.c g'(z_2) w_2 dot g'(z_1) x $
  Because $sigma'(z_l) <= 1/4$ for all $z_l$, if weights have magnitude $|w_l| approx 1$, the multiplicative factor across $L = 10$ layers is bounded by:
  $ (1/4)^(10) approx 9.5 times 10^(-7) $
] <thm:vanishing-gradients>

#remark[
  *Consequence & Comparison with ReLU:*
  - *Sigmoid ($L = 10$):* The earliest layer receives a gradient signal roughly *one million times weaker* than the final layer, causing learning to stall in deep networks.
  - *ReLU:* On active units ($z_l > 0$), $g'(z_l) = 1$, so the product factor remains $1^L = 1$ regardless of depth (generalizing from scalars to Jacobian matrices in multi-unit layers).
]

== Rectified Linear Units (ReLU)

#definition[Rectified Linear Unit][
  The ReLU activation and its derivative are defined piecewise as:
  $ g(z) = max(0, z), quad g'(z) = cases(1 & "if" z > 0, 0 & "if" z < 0) $

    #align(center)[
    #canvas({
      import cetz.draw: *

      // Axes
      line((-4.5, 0), (4.5, 0), mark: (end: ">"))
      line((0, -0.5), (0, 4.5), mark: (end: ">"))

      // Axis labels
      content((4.6, 0), [$z$], anchor: "west")
      content((0, 4.6), [$f(z)$], anchor: "south")

      // ReLU negative branch
      line((-4, 0), (0, 0), stroke: (paint: palettes.light.def, thickness: 2pt))

      // ReLU positive branch
      line((0, 0), (4, 4), stroke: (paint: palettes.light.def, thickness: 2pt))

      // Origin
      content((-0.15, -0.25), [$0$])

      // Labels
      content((-2.5, 0.3), [$f(z)=0$])
      content((1.8, 2.8), [$f(z)=z$])
    })
    ]

] <def:relu>

#note[
  *Key Advantages of ReLU:*
  - *Unattenuated gradient flow ($g'(z) = 1$ for $z > 0$):* Active units pass the error signal backward without attenuation, preventing saturation on the positive half-line.
  - *Sparsity and computational efficiency:* Negative pre-activations map to exact zeros, yielding sparse representations (roughly half of the units are inactive for typical inputs) at negligible computational cost.
]

#remark[
  *Subgradients & Non-Differentiability at $z = 0$:* At the kink $z = 0$, the left derivative is $0$ and the right derivative is $1$. Deep learning frameworks simply return a subgradient (typically $0$). In practice, this has no adverse effect: in floating-point arithmetic $z$ is almost never identically $0$, and stochastic gradient descent does not require exact differentiability.
]

===  Dead ReLu Units

#definition[Dead ReLU Unit][
  If $z < 0$ across *every* training example in the dataset, a ReLU unit outputs $0$ identically. Because $g'(z) = 0$ for all inputs, its gradient is permanently zero and its parameters *never update again*.
] <def:dead-unit>

#note[
  *Causes & Remedies:*
  - *Root causes:* Initializing biases to large negative values, or using an excessively large learning rate $eta$ where a single large gradient step pushes $b << 0$.
  - *Practical remedies:* Initialize biases to a small positive constant (e.g., $b = 0.1$), use a smaller learning rate $eta$, or adopt *leaky variants* with a non-zero slope for $z < 0$.
]

#example[Diagnostic Check: ReLU Units on XOR Inputs][
  Consider three ReLU units evaluated on the four binary inputs of XOR:
  #align(center)[
    #table(
      columns: 5,
      stroke: none,
      align: (left, center, center, center, center),
      table.hline(),
      [*Unit Parameters*], [$(0, 0)$], [$(0, 1)$], [$(1, 0)$], [$(1, 1)$],
      table.hline(),
      [A: $bold(w) = (1, 1), quad b = 0$], [$0$], [$1$], [$1$], [$2$],
      [B: $bold(w) = (1, -1), quad b = 0$], [$0$], [$-1$], [$1$], [$0$],
      [C: $bold(w) = (-1, -1), quad b = -0.5$], [$-0.5$], [$-1.5$], [$-1.5$], [$-2.5$],
      table.hline(),
    )
  ]
  *Conclusion:* *Unit C* is dead—since $z < 0$ for every input, its gradient vanishes across the entire dataset and it can never learn.
]

=== Generalizations of the Rectifier

#definition[Parametric Rectifier Family][
  Generalizing ReLU introduces a non-zero slope $alpha$ for negative pre-activations:
  $ g(z) = max(0, z) + alpha min(0, z) $
  All members coincide with standard ReLU for $z > 0$ and differ only on $z < 0$.
] <def:rectifier-family>

#align(center)[
  #table(
    columns: 3,
    stroke: none,
    align: (left, center, left),
    table.hline(),
    [*Variant*], [*Slope $alpha$*], [*Key Property*],
    table.hline(),
    [Absolute Value], [$-1$], [$g(z) = |z|$; symmetric response for $plus.minus z$],
    [Leaky ReLU], [$0.01$], [Small fixed leak prevents units from dying permanently],
    [Parametric ReLU (PReLU)], [Learned], [The network learns the optimal negative slope $alpha$ from data],
    table.hline(),
  )
]

#remark[
  *Softplus ($zeta(z) = log(1 + e^z)$):* A smooth, everywhere-differentiable approximation to ReLU (outside the piecewise-linear family). Although smoothness might appear theoretically desirable, *empirically Softplus performs worse* than ReLU in deep networks.
]


=== Maxout: Learning the Activation Itself

#definition[Maxout Unit][
  Unlike traditional activation functions, Maxout does not
  use a predefined activation function. Instead, it computes
  $k$ independent affine transformations and selects the
  maximum output:

  $
    h(bold(x)) =
    max_(j in {1, dots, k})
    (bold(w)_j^top bold(x) + b_j)
  $

  The network learns the parameters of these transformations
  during training, effectively learning the activation shape.
]

#example[Recovering Standard Activations ($k = 2$)][
  By choosing suitable affine transformations, Maxout can
  reproduce existing activation functions:

  - $max(0, x) = "ReLU"(x)$
  - $max(x, -x) = |x|$ (Absolute Value)
  - $max(0.01x, x)$ (Leaky ReLU)
]

#note[
  *Key intuition:* Maxout evaluates multiple linear
  functions and selects the largest one. Unlike ReLU or
  sigmoid, its activation shape is learned from data.
]

#remark[
  *Parameter Overhead:* Each unit requires $k$ weight
  vectors and $k$ biases instead of just one. This increases
  computational cost and may require more training data
  or stronger regularization.
]


=== Activations in Modern Architectures

#note[
  Modern Transformer architectures replace standard ReLU in their two-layer position-wise feedforward blocks with smooth, gated activations:
  #align(center)[
    #table(
      columns: 3,
      stroke: none,
      align: (left, left, left),
      table.hline(),
      [*Activation*], [*Mathematical Definition*], [*Notable Architectures*],
      table.hline(),
      [GELU], [$z dot Phi(z)$], [BERT, GPT-2 / GPT-3, ViT],
      [SiLU (Swish)], [$z dot sigma(z)$], [EfficientNet],
      [SwiGLU], [$(bold(W)_a^top bold(x)) dot.o "SiLU"(bold(W)_b^top bold(x))$], [LLaMA, PaLM],
      table.hline(),
    )
  ]
  where $Phi(z) = P(Z <= z)$ for $Z tilde cal(N)(0, 1)$ is the standard normal cumulative distribution function (CDF).
]

=== GELU: A ReLU with a Probabilistic Soft Gate

#definition[Gaussian Error Linear Unit (GELU)][
  Whereas ReLU applies a deterministic *hard gate* $bb(1)[z > 0] in {0, 1}$, GELU weights the input $z$ by a smooth *probabilistic gate* $Phi(z)$:
  $ "GELU"(z) = z dot Phi(z), quad Phi(z) = P(Z <= z), quad Z tilde cal(N)(0, 1) $
  In practice, it is often computed via the fast sigmoid approximation $"GELU"(z) approx z dot sigma(1.702 z)$.
] <def:gelu>

#example[Numerical Behavior Across Regimes][
  #align(center)[
    #table(
      columns: 6,
      stroke: none,
      align: (left, center, center, center, center, center),
      table.hline(),
      [$z$], [$-2$], [$-0.75$], [$0$], [$1$], [$2$],
      table.hline(),
      [Gate $Phi(z)$], [$0.02$], [$0.23$], [$0.50$], [$0.84$], [$0.98$],
      [$"GELU"(z)$], [$-0.05$], [*$-0.17$*], [$0$], [$0.84$], [$1.95$],
      [$"ReLU"(z)$], [$0$], [$0$], [$0$], [$1$], [$2$],
      table.hline(),
    )
  ]
  - *Asymptotic equivalence:* Matches ReLU closely for large $|z|$ while remaining infinitely smooth around $z = 0$.
  - *Non-monotonic dip:* Reaches a global minimum of $approx -0.17$ near $z approx -0.75$, providing a small non-zero gradient for negative inputs that reduces dead units.
]

=== SwiGLU: Decoupling Content and Gate

#definition[Swish-Gated Linear Unit (SwiGLU)][
  Unlike GELU and SiLU ($"SiLU"(z) = z dot sigma(z)$), where $z$ gates itself, SwiGLU uses a *separate linear projection* to compute the gate:
  $ bold(h) = underbrace((bold(W)_a^top bold(x)), "content" bold(a)) dot.o underbrace("SiLU"(bold(W)_b^top bold(x)), "learned gate" bold(s)), quad hat(bold(y)) = bold(W)_2^top bold(h) $
  where $dot.o$ denotes the Hadamard (element-wise) product—analogous to gating mechanisms in LSTMs embedded inside a feedforward layer.
] <def:swiglu>

#example[Selective Feature Gating][
  Suppose the content vector is $bold(a) = (2, 2)^top$ and the gate pre-activation is $bold(W)_b^top bold(x) = (3, -3)^top$:
  $ bold(s) = ("SiLU"(3), "SiLU"(-3))^top = (2.86, -0.14)^top $
  $ bold(h) = bold(a) dot.o bold(s) = (5.72, -0.28)^top $
  Despite identical content values, entry 1 is amplified while entry 2 is nearly suppressed.
]

#remark[
  *Parameter Parity Comparison:*
  #align(center)[
    #table(
      columns: 3,
      stroke: none,
      align: (left, center, center),
      table.hline(),
      [*Property*], [*Standard FFN Block*], [*SwiGLU Block*],
      table.hline(),
      [Output mapping], [$bold(W)_2^top "GELU"(bold(W)_1^top bold(x))$], [$bold(W)_2^top (bold(a) dot.o bold(s))$],
      [Weight matrices], [$2$ ($bold(W)_1, bold(W)_2$)], [$3$ ($bold(W)_a, bold(W)_b, bold(W)_2$)],
      [Gating mechanism], [Self-gated by $z$], [Learned via separate projection $bold(W)_b^top bold(x)$],
      table.hline(),
    )
  ]
  To keep the total parameter count constant when adding the third matrix, the hidden dimension is scaled by $2/3$ (e.g., LLaMA uses $frac(8, 3) d$ instead of $4d$).
]

== Weight Initialization

While activation functions govern *how* signals are transformed at each unit, parameter initialization determines *whether* signals and gradients propagate cleanly across deep layers without collapsing or diverging at the start of training.

=== Breaking Symmetry

#definition[The Symmetry Problem][
  If all hidden units in a layer start with identical parameters (and share identical downstream weights), they compute the exact same activation and receive the exact same gradient at every step. Consequently, all units remain identical *clones* forever, reducing a layer of $H$ units to an effective width of $1$.
  #figure(
    cetz.canvas(length: 0.9cm, {
      import cetz.draw: *

      // Palette colori
      let green-fill = rgb("#e6f2eb")
      let green-stroke = rgb("#1b5e3a")
      let grey-fill = rgb("#f1f5f9")
      let grey-stroke = rgb("#475569")
      let blue-accent = rgb("#1d4ed8")
      let orange-accent = rgb("#c2410c")
      let red-text = rgb("#991b1b")

      // Helper per disegnare una singola rete neurale (2 -> 3 -> 1)
      let draw-network(offset-x, title, subtitle, w-in, w-out, broken: false) = {
        group({
          translate(x: offset-x)

          // Titoli sopra la rete
          content((3.2, 4.3), text(weight: "bold", size: 10.5pt, title))
          content((3.2, 3.8), text(size: 9pt, fill: rgb("#334155"), subtitle))

          // Posizioni dei nodi
          let x-coords = ((0, 2.3), (0, 0.7))
          let h-coords = ((3.2, 3.0), (3.2, 1.5), (3.2, 0.0))
          let y-coord = (6.2, 1.5)

          // Colori dei neuroni nascosti
          let h-styles = if broken {
            (
              (fill: rgb("#dbeafe"), stroke: blue-accent),
              (fill: rgb("#ffedd5"), stroke: orange-accent),
              (fill: green-fill, stroke: green-stroke),
            )
          } else {
            (
              (fill: grey-fill, stroke: grey-stroke),
              (fill: grey-fill, stroke: grey-stroke),
              (fill: grey-fill, stroke: grey-stroke),
            )
          }

          // Archi Input -> Hidden
          for i in range(2) {
            for j in range(3) {
              let p1 = x-coords.at(i)
              let p2 = h-coords.at(j)
              let col = if broken { h-styles.at(j).stroke } else { grey-stroke }
              line(
                (p1.at(0) + 0.42, p1.at(1)),
                (p2.at(0) - 0.42, p2.at(1)),
                stroke: 1.1pt + col,
                mark: (end: ">", fill: col, size: 0.16)
              )
            }
          }

          // Archi Hidden -> Output
          for j in range(3) {
            let p1 = h-coords.at(j)
            let col = if broken { h-styles.at(j).stroke } else { grey-stroke }
            line(
              (p1.at(0) + 0.42, p1.at(1)),
              (y-coord.at(0) - 0.42, y-coord.at(1)),
              stroke: 1.1pt + col,
              mark: (end: ">", fill: col, size: 0.16)
            )
          }

          // Etichette pesi selezionati (pulite, senza sovrapposizioni)
          content((1.3, 2.95), text(size: 7.5pt, fill: if broken { blue-accent } else { grey-stroke }, w-in.at(0)))
          content((1.3, 1.95), text(size: 7.5pt, fill: if broken { orange-accent } else { grey-stroke }, w-in.at(1)))
          content((1.3, 0.25), text(size: 7.5pt, fill: if broken { green-stroke } else { grey-stroke }, w-in.at(2)))

          content((4.8, 2.55), text(size: 7.5pt, fill: if broken { blue-accent } else { grey-stroke }, w-out.at(0)))
          content((4.8, 1.72), text(size: 7.5pt, fill: if broken { orange-accent } else { grey-stroke }, w-out.at(1)))
          content((4.8, 0.50), text(size: 7.5pt, fill: if broken { green-stroke } else { grey-stroke }, w-out.at(2)))

          // Nodi Input (x1, x2)
          for (idx, pos) in x-coords.enumerate() {
            circle(pos, radius: 0.4, fill: green-fill, stroke: 1.3pt + green-stroke)
            content(pos, $x_#(idx + 1)$)
          }

          // Nodi Hidden (h1, h2, h3)
          for (idx, pos) in h-coords.enumerate() {
            let st = h-styles.at(idx)
            circle(pos, radius: 0.4, fill: st.fill, stroke: 1.3pt + st.stroke)
            content(pos, $h_#(idx + 1)$)
          }

          // Nodo Output (y)
          circle(y-coord, radius: 0.4, fill: green-fill, stroke: 1.3pt + green-stroke)
          content(y-coord, $hat(y)$)

          // Didascalia inferiore
          if broken {
            content((3.2, -1.5), align(center, text(size: 8.5pt, fill: palettes.light.ink)[
              *Symmetry Broken:* distinct weights yield\
              distinct gradients $nabla_(bold(w)_1) J != nabla_(bold(w)_2) J != nabla_(bold(w)_3) J$.\
              Each unit learns a unique feature.
            ]))
          } else {
            content((3.2, -1.5), align(center, text(size: 8.5pt, fill: palettes.light.ink)[
              *No Symmetry Breaking:* identical weights yield\
              identical gradients $nabla_(bold(w)_1) J = nabla_(bold(w)_2) J = nabla_(bold(w)_3) J$.\
              Effective layer width $= 1$.
            ]))
          }
        })
      }

      // Disegna le due reti affiancate
      draw-network(
        0,
        "Symmetric Initialization",
        "(All weights identical: w = 0.5)",
        ($0.5$, $0.5$, $0.5$),
        ($0.5$, $0.5$, $0.5$),
        broken: false
      )

      // Linea tratteggiata centrale
      line((7.3, -1.5), (7.3, 4.5), stroke: (dash: "dashed", paint: rgb("#cbd5e1"), thickness: 1pt))

      draw-network(
        8.4,
        "Random Initialization",
        "(Small zero-centered random weights)",
        ($0.24$, $-0.15$, $-0.41$),
        ($0.12$, $0.41$, $-0.35$),
        broken: true
      )
    })
  )
] <def:symmetry-problem>

#example[Identical Updates on Two Units][
  Consider two hidden units initialized with $bold(w)_1 = bold(w)_2 = (0.5, 0.5)^top$, $b_1 = b_2 = -0.5$, and equal output weights. Evaluated on input $bold(x) = (1, 2)^top$:
  $ nabla_(bold(w)_1) J = vec(-0.269, -0.538) = nabla_(bold(w)_2) J $
  Because the parameter vectors and gradients remain equal at every iteration, the two units can never specialize to learn distinct features.
]

#note[
  *Practical Initialization Rules:*
  - *Weights:* Sample randomly from a small, zero-centered distribution to break symmetry across units.
  - *Biases:* Initialize to $0$ (or a small positive constant such as $0.1$ for ReLU layers to keep units active early in training). Since weights already break symmetry, setting all biases to $0$ does not prevent units from diverging.
]

=== Preserving Signal Variance Across Depth

#theorem[Variance-Preserving Initialization Schemes][
  Passing a signal through $L$ layers repeatedly multiplies it by random weight matrices: if weight variance is too small, activations *vanish* exponentially; if too large, they *explode*. To keep activation variance stable across layers with fan-in $n_"in"$ and fan-out $n_"out"$:
  #align(center)[
    #table(
      columns: 3,
      stroke: none,
      align: (left, center, left),
      table.hline(),
      [*Scheme*], [*Weight Variance $"Var"(w)$*], [*Target Activations*],
      table.hline(),
      [Glorot (Xavier)], [$frac(2, n_"in" + n_"out")$], [$tanh$, logistic sigmoid],
      [He (Kaiming)], [$frac(2, n_"in")$], [ReLU and variants],
      table.hline(),
    )
  ]
  Because ReLU zeroes out roughly half of its inputs (halving the output variance), *He* initialization introduces an extra factor of $2$ compared to $1 / n_"in"$.
] <thm:init-schemes>

== Choosing Activations in Practice

#note[
  *Architectural Guidelines:*
  #align(center)[
    #table(
      columns: 3,
      stroke: none,
      align: (left, left, left),
      table.hline(),
      [*Context*], [*Recommended Default*], [*Rationale*],
      table.hline(),
      [MLPs & CNNs (hidden layers)], [ReLU (+ He init)], [Unit slope on active units, fast, well-understood],
      [Transformer FFN blocks], [GELU or SwiGLU], [Smooth gating yields consistent empirical gains at scale],
      [Recurrent networks], [Sigmoid (gates), $tanh$ (state)], [Gates require bounded outputs in $(0, 1)$],
      [Output layer], [Determined by $p(y | bold(x))$], [Matches the target likelihood / loss function],
      [High rate of dead units], [Leaky ReLU + smaller $eta$], [Preserves a small non-zero gradient for $z < 0$],
      table.hline(),
    )
  ]
]

#remark[
  *Rule of Thumb:* Start with *ReLU + He initialization* as your baseline, and switch to alternatives only when supported by validation set performance.
]

=== Summary: Keeping the Backward Signal Alive

#note[
  - *The Problem:* Gradient-based learning propagates through $g'(z)$. Saturating activations ($sigma, tanh$) yield $g'(z) approx 0$, causing gradients across $L$ layers to decay exponentially as $(1/4)^L$.
  - *The Architectural Fix:* Piecewise-linear units (ReLU) maintain $g'(z) = 1$ when active; leaky variants prevent dead units, while modern architectures use smooth/learned gates (GELU, SwiGLU).
  - *The Starting Point:* Random, zero-centered weights break unit symmetry, while variance-scaled distributions (Glorot, He) preserve signal magnitude across depth.
]

#remark[
  *Looking Ahead:* Everything so far focused on keeping the *backward* gradient signal alive during optimization. Next, we examine the *forward* pass: what functions multi-layer networks can represent, and why depth matters.
]

== Network Architecture & Expressivity

Having established how activation functions and weight initialization keep gradient signals flowing during optimization, we now examine the *forward pass*: what functions neural networks can represent, and how *depth* ($L$) and *width* ($d_l$) govern expressivity and approximation accuracy.


In a feedforward network with $L$ layers, each hidden representation is computed recursively as:
$ bold(h)^((l)) = g(bold(W)^((l)top) bold(h)^((l-1)) + bold(b)^((l))), quad l = 1, dots, L $
with $bold(h)^((0)) = bold(x)$. Designing an architecture requires choosing the *depth* $L$ and the *width* $d_l$ of each layer.

#figure(
  image("../images/2/24.png", width: 75%),
  caption: [Comparison between a shallow, wide network (left) and a deep, narrow network (right).]
)

#note[
  *Core Architectural Trade-offs:*
  - *Universal expressivity:* A single hidden layer ($L = 1$) of sufficient width can approximate *any* continuous function on a compact domain.
  - *Efficiency & generalization:* Deep architectures often represent complex functions using *exponentially fewer total units* than shallow ones and tend to generalize better.
  - *Optimization difficulty:* Deeper networks are harder to train due to vanishing/exploding gradients and more complex loss landscapes.
  - *Model selection:* In practice, depth and width are selected empirically by minimizing *validation error*.
]

=== From Sigmoids to Step Functions

#definition[Reparameterizing a Scalar Sigmoid Unit][
  A single-input sigmoid unit $sigma(w x + b)$ can be written in centered form as:
  $ sigma(w x + b) = sigma(k (x - a)), quad "where" k = w, quad a = -frac(b, w) $
  - The *steepness parameter* $k = w$ controls the transition sharpness, with slope $k / 4$ at the midpoint $x = a$.
  - The *threshold location* $a = -b / w$ determines where the transition occurs.


#figure(
  image("../images/2/25.png", width: 50%),
  caption: [Effect of increasing $k$ on $sigma(k(x - 0.5))$ for $k in {1, 10, 100}$.]
)

] <def:steep-sigmoid>

#example[Approaching a Heaviside Step Function][
  Evaluated just $0.1$ units past the threshold ($x = a + 0.1$), the unit output is $sigma(0.1 k)$:
  - $k = 1 arrow.r.double sigma(0.1) approx 0.52$ (gradual linear-like transition)
  - $k = 10 arrow.r.double sigma(1.0) approx 0.73$ (moderate transition)
  - $k = 100 arrow.r.double sigma(10) approx 0.99995$ (sharp step function)

  Increasing the weight magnitude $k$ turns a smooth sigmoid into an arbitrarily sharp *step function*; combining two opposing steps yields a localized *bump*.
]

=== Building Localized Bumps from Two Sigmoids

#definition[Two-Unit Bump Construction][
  Consider a one-hidden-layer network with scalar input $x$, two hidden sigmoid units shifted to $a_1 < a_2$, and output weights $v_1 = 1, v_2 = -1$:
  $ hat(y)(x) = sigma(w (x - a_1)) - sigma(w (x - a_2)) $


#figure(
  image("../images/2/26.png", width: 50%),
  caption: [Difference of two shifted sigmoids ($a_1 = 0.3, a_2 = 0.7, w = 30$) forming a localized bump on $[0.3, 0.7]$.]
)

] <def:sigmoid-bump>

#note[
  *Geometric Control of the Bump:*
  - Each hidden unit acts as a soft step centered at $a_1$ and $a_2$, respectively, with edge sharpness controlled by $w$.
  - Subtracting the second step from the first isolates a rectangular *bump* supported on $[a_1, a_2]$.
  - Adjusting $(a_1, a_2, w)$ and the output weight $v$ allows us to translate, widen, sharpen, or invert the bump—providing the elementary building blocks for function approximation.
]

=== Constructive Approximation with One Hidden Layer

#theorem[Staircase Approximation via Shared Steps][
  To approximate a target function $f: [0, 1] arrow.r RR$ using $N$ subintervals of width $1/N$:
  + Partition $[0, 1]$ into $N$ equal intervals and evaluate the midpoint height $h_i = f(c_i)$ for $i = 1, dots, N$.
  + Place a bump of height $h_i$ over each interval $i$ and sum them to form a piecewise-constant staircase.
  + Because adjacent bumps share interior step boundaries ($a_i = (i - 1)/N$), telescoping the sum reduces the representation to *only $N - 1$ sigmoid units* plus a constant bias:
  $ hat(f)(x) = h_1 + sum_(i=2)^N (h_i - h_(i-1)) sigma(k (x - a_i)) $
  where every hidden unit has weight $k$, bias $-k a_i$, and output weight $v_i = h_i - h_(i-1)$.
] <thm:staircase-approx>

#figure(
  image("../images/2/27.png", width: 50%),
  caption: [Approximation of $f(x) = x^2$ on $[0, 1]$ using $N = 4$ intervals ($k = 200$, maximum error $0.23$ at $x = 1$).]
)

=== Approximation Behavior Across Function Regimes

#figure(
  image("../images/2/28.png", width: 100%),
  caption: [Approximating $f(x) = 0.5 + 0.4 sin(2 pi x)$ across varying unit counts $N$ and steepness values $k$.]
)

#note[
  *Effect of Width $N$ and Steepness $k$ on Smooth Targets:*
  - *Increasing width ($N$):* Refining the partition from $N = 5$ to $N = 20$ units shrinks the staircase step width and reduces the maximum approximation error from $0.24$ to $0.06$.
  - *Moderating steepness ($k$):* For smooth target functions, sigmoids do not need to be sharp steps; using a moderate $k$ (e.g., $k = 80$ instead of $k = 400$) allows neighboring transitions to overlap smoothly, eliminating staircase ripples.
]

#figure(
  image("../images/2/29.png", width: 100%),
  caption: [Approximating a narrow Gaussian peak $f(x) = e^(-(x - 0.5)^2 / 0.02)$ and a non-differentiable kink $f(x) = 1 - |2x - 1|$ with $N = 8$ and $N = 30$ units.]
)

#remark[
  *Continuity Is Sufficient:* Whether the target exhibits sharp peaks or non-differentiable corners (kinks), a single hidden layer can approximate *any continuous function* arbitrarily well—regions of rapid variation simply require narrower intervals (higher local unit density $N$).
]

#figure(
  image("../images/2/30.png", width: 100%),
  caption: [Approximating a discontinuous step function with jumps at $x = 0.4$ and $x = 0.7$ for $k in {10, 50, 500}$.]
)

#remark[
  *Discontinuous Targets (Jumps):*
  - Increasing $k$ compresses the high-error transition zone around a jump (width $approx 4.4 / k$: $0.44$ for $k=10$, $0.09$ for $k=50$, $0.009$ for $k=500$).
  - However, because any finite sum of sigmoids is everywhere *continuous*, the network must pass through the midpoint of the jump—achieving arbitrarily small *mean squared error (MSE)*, though pointwise error at the discontinuity never reaches zero.
]

=== Approximation Error vs. Layer Width

Having observed qualitatively how increasing the number of hidden units $N$ improves the fit across smooth curves, sharp peaks, and discontinuities, we now quantify how fast the approximation error decays as layer width grows.

#example[Empirical Error Scaling in 1D][
  #align(center)[
    #table(
      columns: 3,
      stroke: none,
      align: (center, center, center),
      table.hline(),
      [*Units $N$*], [*Max Error ($x^2$)*], [*Max Error (Sine Wave)*],
      table.hline(),
      [$5$], [$0.19$], [$0.24$],
      [$10$], [$0.10$], [$0.12$],
      [$20$], [$0.05$], [$0.06$],
      [$50$], [$0.02$], [$0.03$],
      [$100$], [$0.01$], [$0.01$],
      table.hline(),
    )
  ]
  *Linear Convergence Rate ($O(1/N)$):* Doubling the number of hidden units halves the maximum approximation error. This constructive argument illustrates the *Universal Approximation Theorem*: *a single hidden layer is sufficient* to approximate any continuous function to arbitrary precision.
]

#figure(
  image("../images/2/31.png", width: 60%),
  caption: [Log-log decay of maximum approximation error versus number of hidden units $N$ (with $k = 20 N$ on $[0, 1]$).]
)

== The Universal Approximation Theorem

#theorem[Universal Approximation (Hornik et al., 1989; Cybenko, 1989; Leshno et al., 1993)][
  Let $K subset RR^d$ be a compact (closed and bounded) subset, $f: K arrow.r RR$ any continuous function, and $epsilon > 0$ any desired error tolerance. Then there exists a feedforward network with *one hidden layer* of $N$ units and a linear output layer:
  $ hat(f)(bold(x)) = sum_(i=1)^N v_i g(bold(w)_i^top bold(x) + b_i) $
  such that $sup_(bold(x) in K) |f(bold(x)) - hat(f)(bold(x))| < epsilon$, provided the activation function $g$ is continuous and *non-polynomial* (e.g., sigmoid, $tanh$, or ReLU).
] <thm:universal-approx>

#note[
  *What @thm:universal-approx Guarantees vs. What It Does Not:*
  - *Guaranteed (Expressivity):* A single hidden layer has the *representational capacity* to approximate any continuous function on a compact domain to arbitrary precision.
  - *Not guaranteed (Width efficiency):* In the worst case, the required number of hidden units $N$ grows *exponentially* with the input dimension $d$ (cf. Barron, 1993).
  - *Not guaranteed (Optimization & Generalization):* The theorem proves existence of suitable parameters, *not* that gradient-based training will find them or that the learned model will generalize to unseen test data.
]

Because modern networks rely on ReLUs rather than sigmoids, we construct piecewise-linear approximations directly using "hat" functions and broken lines.

#example[Building a Hat Function and Approximating Curves in 1D][
  Three shifted ReLUs combine to form a localized triangular *hat function* on $[0.5, 2.5]$:
  $ "hat"(x) = max(0, x - 0.5) - 2 max(0, x - 1.5) + max(0, x - 2.5) $
  More generally, a single ReLU hidden layer with scalar input $x$ computes a continuous piecewise-linear function with up to $N$ kinks at thresholds $t_i$:
  $ hat(f)(x) = a + sum_(i=1)^N c_i max(0, x - t_i) $
  where each unit introduces a slope change $c_i$ at $x = t_i$.
]

#figure(
  grid(
    columns: 2,
    gutter: 1em,
    image("../images/2/32.png", width: 100%),
    image("../images/2/33.png", width: 100%),
  ),
  caption: [Left: constructing a triangular hat from three ReLUs. Right: approximating $sin(x)$ on $[0, 2 pi]$ using $4$ linear pieces (max error $0.21$) versus $12$ pieces (max error $0.033$).]
)

== Scaling to Higher Dimensions: Walls and the Curse of Dimensionality

While partitioning a 1D interval into $N$ segments is inexpensive, extending the same construction to $d$ input dimensions reveals why shallow networks suffer from exponential width growth.

#figure(
  image("../images/2/34.png", width: 100%),
  caption: [Left: a single 2D sigmoid unit $h = sigma(w_1 x_1 + w_2 x_2 + b)$ forms an infinite hyperplane step ("wall"). Right: combining multiple units creates flat regions bounded by linear steps.]
)

#note[
  *From Walls to Towers — The Exponential Price of Shallow Grids:*
  - *Infinite extent of a single wall:* In $RR^2$, $h = sigma(w_1 x_1 + w_2 x_2 + b)$ is constant along every line $w_1 x_1 + w_2 x_2 + b = c$, creating a step across an infinitely long line rather than a localized bump.
  - *Enclosing a localized "tower":* Bounding a small region in $RR^d$ requires intersecting walls from multiple orientations.
  - *Exponential grid scaling:* Partitioning each of the $d$ input axes into $10$ intervals requires $10$ cells in 1D, $10^2 = 100$ cells in 2D, and $10^d$ towers in $d$ dimensions—making shallow grid-based approximation intractable for high-dimensional inputs.
]

=== Geometric Combinations in 2D: Band, Corner, and Wedge

With two hidden sigmoid units on $bold(x) = (x_1, x_2)^top$, each hidden unit defines a linear half-space cut, and the output layer combines them via linear weights:
$ hat(y)(bold(x)) = v_A sigma(bold(w)_A^top bold(x) + b_A) + v_B sigma(bold(w)_B^top bold(x) + b_B) $

#definition[How a Single 2D Sigmoid Unit Cuts the Plane][
  A single unit $h = sigma(w_1 x_1 + w_2 x_2 + b)$ acts as a smooth half-space step across the decision line $w_1 x_1 + w_2 x_2 + b = 0$:
  - *On the line:* $h = 0.5$ identically.
  - *Off side ($w_1 x_1 + w_2 x_2 + b << 0$):* $h approx 0$.
  - *On side ($w_1 x_1 + w_2 x_2 + b >> 0$):* $h approx 1$.

  Larger weights produce a sharper transition (e.g., with weight magnitude $4$, $sigma(plus.minus 2) in {0.12, 0.88}$ at orthogonal distance $0.5$ from the line). To analyze any two-unit network:
  + Draw the zero-level line of each hidden unit $A$ and $B$.
  + Label each planar region (away from the boundaries) with $(A, B) in {0, 1}^2$.
  + Evaluate the linear output score $hat(y) = v_A A + v_B B$ and compare it against the classification threshold.
] <def:2d-sigmoid-cut>

#figure(
  image("../images/2/39.png", width: 60%),
  caption: [A single 2D sigmoid unit $sigma(4x_1 - 4x_2)$ transitions smoothly across the line $x_2 = x_1$ from $0$ (top-left) to $1$ (bottom-right).]
)

#note[
  *Network Architectures Behind the Three Shapes:*
  #figure(
    image("../images/2/40.png", width: 100%),
    caption: [Exact hidden and output weights generating the band (left), curved corner (center), and wedge (right).]
  )
  - *Band ($x_2$ weights $= 0$):* Both units ignore $x_2$, producing two parallel vertical cuts at $x_1 = -0.5$ and $x_1 = 0.5$.
  - *Corner vs. Wedge (identical hidden layer):* Both use the exact same crossing cuts ($x_2 = plus.minus x_1$) and differ *only* in the sign of the second output weight ($v_B = +1$ vs. $v_B = -1$).
  - *Decision threshold:* Because $hat(y)$ is an uncalibrated score rather than a probability, the gold contour marks the classification threshold ($0.5$ for band and wedge; $1.5$ for curved corner, equivalent to setting the output bias to $-"threshold"$).
]

#example[Detailed Analysis of the Three 2D Regions][
  #align(center)[
    #table(
      columns: 6,
      stroke: none,
      align: (left, left, center, center, center, left),
      table.hline(),
      [*Region*], [*Hidden Cuts*], [*Output*], [*Threshold*], [*Logic*], [*Formula*],
      table.hline(),
      [Band], [Parallel ($x_1 = plus.minus 0.5$)], [$A - B$], [$0.5$], [$A and not B$], [$sigma(4 x_1 + 2) - sigma(4 x_1 - 2)$],
      [Curved corner], [Crossing ($x_2 = plus.minus x_1$)], [$A + B$], [$1.5$], [$A and B$], [$sigma(4 x_1 + 4 x_2) + sigma(4 x_1 - 4 x_2)$],
      [Wedge], [Crossing ($x_2 = plus.minus x_1$)], [$A - B$], [$0.5$], [$A and not B$], [$sigma(4 x_1 + 4 x_2) - sigma(4 x_1 - 4 x_2)$],
      table.hline(),
    )
  ]

  - *1. Band (Two Parallel Cuts):* Unit $A = sigma(4x_1 + 2)$ turns on for $x_1 > -0.5$, while $B = sigma(4x_1 - 2)$ turns on for $x_1 > 0.5$. Subtracting $hat(y) = A - B$ isolates the vertical strip $-0.5 < x_1 < 0.5$ (peaking at $x_1 = 0$ with $0.88 - 0.12 = 0.76$), which is not linearly separable because it requires two parallel boundaries.
  - *2. Curved Corner (Two Crossing Cuts, Added):* The lines $x_2 = -x_1$ and $x_2 = x_1$ partition $RR^2$ into four sectors where $hat(y) = A + B in {0, 1, 2}$. Setting the threshold at $1.5$ selects the right sector ($A and B$). The tip is smoothly rounded rather than sharp: at the origin $(0, 0)$, $hat(y) = 0.5 + 0.5 = 1 < 1.5$, so the contour crosses the $x_1$-axis where $2 sigma(4 x_1) = 1.5$, i.e., $x_1 = frac(1, 4) ln 3 approx 0.27$.
  - *3. Wedge (Same Cuts, Subtracted):* Flipping $v_B$ from $+1$ to $-1$ gives $hat(y) = A - B in {-1, 0, +1}$. The right sector ($A approx 1, B approx 1$) cancels out to $1 - 1 = 0$, while the top sector ($A approx 1, B approx 0$) reaches $+1$, carving an upward-opening V-shaped region ($A and not B$) whose rounded vertex sits at $x_2 = frac(1, 4) ln 3 approx 0.27$.
]

#figure(
  image("../images/2/35.png", width: 100%),
  caption: [Output contours of two hidden sigmoid units forming a band (left), a curved corner (center), and a wedge (right), with decision boundaries highlighted in gold.]
)

=== Why Depth Matters: Exponential Region Folding

Rather than tiling the input space with exponentially many units in a single layer, *deep networks* compose functions across layers, multiplying linear regions exponentially with depth $L$.

#figure(
  image("../images/2/36.png", width: 100%),
  caption: [Iterated composition of a two-ReLU tent function $t(x)$ produces $2$ linear pieces at $L = 1$, $4$ pieces at $L = 2$, and $16$ pieces at $L = 4$.]
)

#theorem[Exponential Linear Regions in Deep ReLU Networks (Montúfar et al., 2014)][
  In 1D, composing the two-ReLU "tent" map $t(x) = 2 max(0, x) - 4 max(0, x - 1/2)$ with itself $L$ times uses only $2 L$ units to generate $2^L$ linear pieces—whereas a shallow network requires $Omega(2^L)$ units to represent the identical sawtooth function.

  More generally, a ReLU network with $d$ inputs and $L$ hidden layers of width $q >= d$ can partition the input space into up to:
  $ O lr( (q / d)^(d(L - 1)) q^d ) $
  distinct linear regions—growing *exponentially with depth $L$*.
] <thm:montufar-regions>

#figure(
  image("../images/2/37.png", width: 80%),
  caption: [Recursive folding of the 2D input space across layers, creating $2, 4, 8, dots$ symmetric copies (adapted from Goodfellow et al., Fig. 6.5).]
)

#remark[
  *Geometric Intuition & Inductive Bias:* An absolute-value unit $g(z) = |z|$ maps a point and its reflection across $z = 0$ to the same output, *folding* the input space like a sheet of paper. Subsequent layers operate simultaneously on all folded copies, yielding $2^L$ symmetric regions after $L$ folds. Deep architectures thus encode a structural *prior* that the target function is a composition of simpler functions or exhibits hierarchical symmetry.
]

== Chain Connectivity


#example[Depth Improves Generalization Beyond Parameter Count (SVHN)][
  On the Street View House Numbers (SVHN) benchmark (Goodfellow et al., 2014), test accuracy increases steadily as depth grows from $3$ to $11$ hidden layers. Crucially, this gain is *not* merely due to higher parameter capacity: shallow $3$-layer networks begin to overfit beyond $approx 20"M"$ parameters, whereas $11$-layer architectures continue improving past $60"M"$ parameters—demonstrating that depth provides a superior inductive bias for visual recognition.
]

Depth alone is only one architectural axis; how units are connected across layers encodes domain-specific *inductive biases* into the hypothesis space:

#align(center)[
  #table(
    columns: 4,
    stroke: none,
    align: (left, left, left, left),
    table.hline(),
    [*Property*], [*MLP*], [*CNN*], [*RNN*],
    table.hline(),
    [Typical data], [Tabular, fixed-size vectors], [Images, spatial grids], [Sequences, time series],
    [Connectivity], [Dense (all-to-all)], [Sparse, local receptive fields], [Recurrent across time steps],
    [Parameter sharing], [None], [Across spatial positions], [Across time steps],
    [Built-in prior], [None beyond composition depth], [Translation equivariance], [Sequential order matters],
    table.hline(),
  )
]

#figure(
  image("../images/2/38.png", width: 60%),
  caption: [Test accuracy on SVHN house-number recognition as a function of network depth (Goodfellow et al., Fig. 6.6).]
)

#note[
  *Skip Connections (Residual Networks; He et al., 2016):* Instead of forcing a layer to learn an unreferenced mapping, a residual block adds a learned correction to its input:
  $ bold(h)^((l+1)) = bold(h)^((l)) + F(bold(h)^((l))) $
  By providing an unimpeded identity pathway for gradients to *skip* intermediate layers, residual connections alleviate vanishing gradients and enable the reliable training of networks exceeding $100$ layers.
]

== Exercise: Building Functions with ReLUs

#yourturn[*Constructing Piecewise-Linear Functions & Counting Parameters*
  #set enum(numbering: "a)")
  + Express $f(x) = |x|$ as a one-hidden-layer network with *two ReLU hidden units* and a linear output unit.

  + Construct a triangular *hat function* supported on $[0, 2]$ with peak height $1$ at $x = 1$ using *three ReLU units*.

  + Consider composing the tent map $t(x)$ ten times, $t^((10))(x) = t(t(dots.c t(x)))$.
    - How many linear pieces does the resulting function have?
    - How many ReLU units does the deep network require?
    - At least how many ReLU units would a *single* hidden layer need to represent the exact same function?

  + Given input dimension $d = 100$ and a single scalar output ($1$ unit), count the total number of trainable parameters (weights and biases) for:
    + One hidden layer of $1000$ units;
    + Three hidden layers of $100$ units each.

  *Bonus:* Why can a network composed exclusively of *linear* units—regardless of its depth or width—never represent the function in *(a)*?
  #set enum(numbering: "1)")
  #line(length: 400pt, stroke: (paint: palettes.light.eg, thickness: 1pt))
  *(a) Absolute Value with Two ReLUs:*
  $ |x| = max(0, x) + max(0, -x) $
  Here $h_1 = "ReLU"(x)$ (weight $w_1 = 1$, bias $b_1 = 0$), $h_2 = "ReLU"(-x)$ (weight $w_2 = -1$, bias $b_2 = 0$), and the linear output computes $hat(y) = h_1 + h_2$.

  *(b) Triangular Hat on $[0, 2]$ with Three ReLUs:*
  $ "hat"(x) = max(0, x) - 2 max(0, x - 1) + max(0, x - 2) $
  - For $x <= 0$: $0 - 0 + 0 = 0$.
  - For $0 < x <= 1$: slope $+1$, rising from $0$ to $1$.
  - For $1 < x <= 2$: slope $1 - 2 = -1$, descending from $1$ back to $0$.
  - For $x > 2$: slope $1 - 2 + 1 = 0$, remaining identically $0$.

  *(c) Ten-Fold Tent Composition ($L = 10$):*
  - *Linear pieces:* Each application doubles the number of linear segments, yielding $2^(10) = 1024$ pieces.
  - *Deep network units:* Each tent layer requires $2$ ReLUs, so $10$ layers require $2 times 10 = 20$ ReLU units in total.
  - *Shallow network units:* A single hidden layer can introduce at most $1$ kink per ReLU; representing $1024$ linear pieces ($1023$ interior kinks) requires *at least $1023$ ReLU units* (or $1024$ if boundary endpoints are included).

  *(d) Parameter Counts ($d = 100$, output $= 1$):*
  - *(i) Shallow wide ($100 -> 1000 -> 1$):*
    $ (100 times 1000 + 1000) + (1000 times 1 + 1) = 101,000 + 1,001 = 102,001 "parameters" $
  - *(ii) Deep narrow ($100 -> 100 -> 100 -> 100 -> 1$):*
    $ underbrace((100 times 100 + 100), "layer 1") + underbrace((100 times 100 + 100), "layer 2") + underbrace((100 times 100 + 100), "layer 3") + underbrace((100 times 1 + 1), "output")  \ = 3(10,100) + 101 = 30,401 "parameters" $

  *Bonus (Why Linear Networks Fail on $|x|$):*
  Any composition of affine transformations $bold(x) mapsto bold(W)^((L)) dots.c (bold(W)^((1)) bold(x) + bold(b)^((1))) + dots.c + bold(b)^((L))$ collapses algebraically into a single affine map $bold(W)_"eff" bold(x) + bold(b)_"eff"$. Since $f(x) = |x|$ is non-linear (its slope changes from $-1$ to $+1$ at $x = 0$), no linear network of any depth can represent it.
]

// --- SLIDES 36–37: Synthesis & Looking Ahead to Back-Propagation ---
== Synthesis & The Computational Bottleneck of Training
=== Key Takeaways on Expressivity & Depth
#note[
  - *Wide is sufficient:* Adding localized bumps or triangular hats in a single hidden layer can approximate any continuous function on a compact domain (*Universal Approximation Theorem*).
  - *Deep is efficient:* Function composition across layers multiplies linear regions exponentially ($2 L$ units can yield $2^L$ linear pieces), achieving superior parameter efficiency and generalization on structured real-world data.
  - *The caveat:* Representation theorems make no guarantees about *optimization*—and deeper networks create longer paths for gradient propagation.
]

#remark[
  *Transition to Back-Propagation:* We now possess an expressive *forward* architecture. To train it via Stochastic Gradient Descent (SGD), however, we must compute the gradient $nabla_(bold(theta)) J$ with respect to *every* parameter—potentially millions or billions of weights—at every update step.
]

=== Why Numerical Differentiation Is Intractable

Consider a modest feedforward network with architecture $784 - 512 - 512 - 10$, which contains $P = 669,706$ trainable parameters. One naive approach to computing $nabla_(bold(theta)) J$ is *finite-difference approximation*, perturbing one parameter $theta_j$ at a time along the $j$-th standard basis vector $bold(e)_j$:
$ frac(partial J, partial theta_j) approx frac(J(bold(theta) + epsilon bold(e)_j) - J(bold(theta)), epsilon) $

#yourturn[*Cost of Numerical Gradients*
  Assuming a network with $P = 669,706$ parameters and a forward pass taking $1" ms"$ per minibatch:
  + How many forward passes are required to estimate *one* full gradient vector $nabla_(bold(theta)) J$?
  + How long does *one* SGD parameter update step take?
  + If full training requires $10^5$ SGD steps, how long would training take in total?
 #line(length: 400pt, stroke: (paint: palettes.light.eg, thickness: 1pt))

  + *Forward passes per gradient:* We need $1$ baseline evaluation $J(bold(theta))$ plus $1$ perturbed evaluation $J(bold(theta) + epsilon bold(e)_j)$ for each parameter, totaling:
    $ P + 1 = 669,707 "forward passes" $
  + *Time per SGD step:* At $1" ms"$ per forward pass, one step requires:
    $ 669,707" ms" approx 669.7" seconds" approx 11.16" minutes" $
  + *Total training time ($10^5$ steps):*
    $ 10^5 times 669.7" s" approx 6.7 times 10^7" seconds" approx 775" days" approx 2.12" years" $
  This prohibitive $O(P)$ forward-pass scaling motivates the *back-propagation algorithm*, which computes the exact gradient with respect to all $P$ parameters in a single forward and backward pass ($O(1)$ passes).
]