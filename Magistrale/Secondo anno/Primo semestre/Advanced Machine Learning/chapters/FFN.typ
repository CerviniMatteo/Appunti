#import "@preview/scholia:0.1.0": *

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
  block(breakable: false)[
    #set text(size: 0.85em)
    #table(
      columns: (auto, 1fr, 1.3fr),
      stroke: (x, y) => (
        top: if y == 1 { none } else { 1pt + palettes.light.def },
        bottom: 0pt + palettes.light.def,
      ),
      fill: (x, y) => if y <= 1 { palettes.light.def.transparentize(84%) } else { none },
      inset: 4.5pt,
      table.cell(colspan: 3, align: center)[#text(fill: palettes.light.def)[*#title*]],
      [#text(fill: palettes.light.def)[*Symbol*]],
      [#text(fill: palettes.light.def)[*Definition*]],
      [#text(fill: palettes.light.def)[*Explanation*]],
      ..rows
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

The input is propagated from the first layer to the last. Each layer performs an *affine transformation* followed by a non-linear activation.

// Parametri geometrici per allineamento preciso
#let node-d = 1.25cm
#let node-gap = 12pt
#let conn-w = 2.2cm

#let neuron(label, color) = box(
  width: node-d,
  height: node-d,
  radius: 50%,
  fill: color.lighten(88%),
  stroke: 1.2pt + color,
  align(center + horizon)[$ #label $],
)

#let layer(title, neurons, color, subtitle) = block(width: 2.2cm)[
  #align(center)[
    #text(weight: "bold", size: 10pt)[#title]
    #v(10pt)
    #stack(
      dir: ttb,
      spacing: node-gap,
      ..neurons.map(n => neuron(n, color)),
    )
    #v(10pt)
    #box(height: 1.2em, align(center + top)[
      #text(size: 8.5pt, fill: luma(60))[#subtitle]
    ])
  ]
]

// Disegna le 9 connessioni vettoriali tra i 3 neuroni di sinistra e i 3 di destra
#let connections(number, is-last: false) = {
  let total-h = 3 * node-d + 2 * node-gap
  let y-centers = (
    node-d / 2,
    node-d * 1.5 + node-gap,
    node-d * 2.5 + 2 * node-gap,
  )

  block(width: conn-w)[
    #align(center)[
      // Spazio corrispondente al titolo del layer per allineare i nodi
      #text(weight: "bold", size: 10pt)[#hide[Title]]
      #v(10pt)
      #box(width: conn-w, height: total-h)[
        #for y1 in y-centers {
          for y2 in y-centers {
            let stroke-color = if is-last { palettes.light.eg.lighten(35%) } else { palettes.light.def.lighten(35%) }
            place(top + left, line(
              start: (2pt, y1),
              end: (conn-w - 2pt, y2),
              stroke: 0.75pt + stroke-color,
            ))
          }
        }
        // Piccola freccia centrale indicativa della direzione
        #place(center + horizon, rect(
          fill: white,
          inset: 2pt,
          radius: 3pt,
          text(size: 8pt, fill: if is-last { palettes.light.eg } else { palettes.light.def })[▶]
        ))
      ]
      #v(10pt)
      #box(height: 1.2em, align(center + top)[
        #text(size: 8.5pt)[$W^((#number)), b^((#number))$]
      ])
    ]
  ]
}

// Intestazione
#align(center)[
  #text(size: 16pt, weight: "bold")[Feed-Forward Neural Network]
  #v(2pt)
  #text(size: 9.5pt, fill: luma(100))[Four-layer architecture — forward and backward propagation]
]

#v(18pt)

// Diagramma principale
#align(center)[
  #grid(
    columns: (auto, auto, auto, auto, auto, auto, auto),
    column-gutter: 2pt,
    align: top + center,

    layer(
      "Input",
      ($x_1$, $x_2$, $x_3$),
      palettes.light.def,
      [$h^((0)) = x$],
    ),

    connections(1),

    layer(
      "Hidden 1",
      ($h_1^((1))$, $h_2^((1))$, $h_3^((1))$),
      palettes.light.def,
      [$h^((1)) = g(z^((1)))$],
    ),

    connections(2),

    layer(
      "Hidden 2",
      ($h_1^((2))$, $h_2^((2))$, $h_3^((2))$),
      palettes.light.def,
      [$h^((2)) = g(z^((2)))$],
    ),

    connections(3, is-last: true),

    layer(
      "Output",
      ($hat(y)_1$, $hat(y)_2$, $hat(y)_3$),
      palettes.light.eg,
      [$hat(y) = sigma(z^((3)))$],
    ),
  )
]

#v(20pt)

// Box riassuntivi Forward e Backward Pass
#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  
  box(
    width: 100%,
    fill: palettes.light.def.lighten(92%),
    stroke: 0.7pt + palettes.light.def.lighten(40%),
    radius: 6pt,
    inset: 10pt,
  )[
    #text(size: 9pt, weight: "bold", fill: palettes.light.def)[FORWARD PASS $arrow.r$]
    #v(4pt)
    #text(size: 8.5pt)[
      Input $x$ $arrow.r$ weighted sum $z^((l)) = W^((l))h^((l-1)) + b^((l))$ $arrow.r$ activation $h^((l))$ $arrow.r$ prediction $hat(y)$
    ]
  ],

  box(
    width: 100%,
    fill: palettes.light.eg.lighten(92%),
    stroke: 0.7pt + palettes.light.eg.lighten(40%),
    radius: 6pt,
    inset: 10pt,
  )[
    #text(size: 9pt, weight: "bold", fill: palettes.light.eg)[$arrow.l$ BACK-PROPAGATION]
    #v(4pt)
    #text(size: 8.5pt)[
      Error gradient flows backward: $delta^((3)) = hat(y) - y quad arrow.l quad delta^((2)) quad arrow.l quad delta^((1))$
    ]
  ]
)
#pagebreak()

#note[*Layer computations*

  For each layer $l$, the forward pass computes:

  $z^((l)) = (W^((l)))^top h^((l-1)) + b^((l))$

  $h^((l)) = g(z^((l)))$

  During back-propagation, the error signal is propagated backwards:

  $delta^((l)) =
    (W^((l+1)) delta^((l+1)))
    dot.c g'^((l))(z^((l)))$

  The gradients are then computed as:

  $frac(partial ell, partial W^((l))) =
    h^((l-1)) (delta^((l)))^top$

  $frac(partial ell, partial b^((l))) = delta^((l))$
]

 For layer $l$, the computation is:

$
z^((l)) = (W^((l)))^top h^((l-1)) + b^((l))
$

$
h^((l)) = g^((l))(z^((l))), \qquad h^((0)) = x
$

Here, $W^((l))$ contains the weights connecting the previous layer to the current one, $b^((l))$ contains the biases, and $z^((l))$ is the vector of *pre-activations*. The activation function $g^((l))$, applied element-wise, produces $h^((l))$. Hidden layers commonly use ReLU, $g(z)=max(0,z)$, although other functions are possible.

At the output layer, the network converts the final pre-activation into a prediction:

$
hat(y) = o(z^((L)))
$

For a $k$-class classification problem, a common choice is softmax:

$
hat(y)_j = frac(e^(z_j^((L))), sum_(r=1)^k e^(z_r^((L))) )
$

The output is a probability vector: each component is between zero and one, and all components sum to one. The predicted class is the one with the largest probability.

#note[
  *What is computed in this phase?* The network evaluates the layers in order, from $l=1$ to $l=L$. The intermediate values $z^((l))$ and $h^((l))$ are retained because they will be needed later to calculate the gradients during back-propagation.
]

== Loss evaluation: measuring the prediction error

The prediction is compared with the ground-truth target through a *loss function*. For multi-class classification, the usual choice is categorical cross-entropy:

$
ell(hat(y),y) = -sum_(j=1)^k y_j log(hat(y)_j)
$

When the target is encoded as a one-hot vector, only the component corresponding to the correct class $c$ is equal to one. The expression therefore simplifies to:

$
ell(hat(y),y) = -log(hat(y)_c)
$

For example, assigning probability $0.9$ to the correct class gives a small loss, $-log(0.9)$, whereas assigning probability $0.1$ gives a much larger loss, $-log(0.1)$. Thus, the loss penalizes confident but incorrect predictions.

For a training set containing $n$ examples, the objective is the average loss:

$
J(theta) = frac(1,n) sum_(i=1)^n
ell(hat(y)^((i)),y^((i)))
$

Training aims to find the parameters $theta$, that is, all weights and biases, that minimize $J(theta)$. In practice, the average is often computed over a *mini-batch* of $m$ examples rather than over the entire dataset.

== Back-propagation: computing the gradients

Back-propagation computes how much the loss would change if each weight or bias changed slightly. In mathematical terms, it calculates the partial derivatives of the cost with respect to all network parameters:

$
nabla_theta J =
frac(partial J, partial W^((1))),
frac(partial J, partial b^((1))),
dots,
frac(partial J, partial W^((L))),
frac(partial J, partial b^((L)))
$

The key idea is to apply the *chain rule* in reverse order. The forward pass computes the intermediate quantities from the input towards the output; back-propagation starts from the output error and propagates gradient information towards the first layer.

=== Start at the output layer

For softmax combined with categorical cross-entropy, the derivative of the loss with respect to the output pre-activations has a particularly simple form:

$
delta^((L)) = frac(partial ell, partial z^((L))) = hat(y)-y
$

The vector $delta^((L))$ is called the *error signal* (or output delta). It measures the difference between the predicted probability vector and the target vector. For the correct class, the corresponding component is negative when its predicted probability is below one; for incorrect classes, the components are positive.

This simplification is one reason why softmax and cross-entropy are commonly used together.

===. Propagate the error to the hidden layers

A hidden unit does not have a target label of its own. Its error signal is therefore computed from the error signals of the layer immediately after it.

For each hidden layer $l=L-1,dots,1$, the chain rule gives:

$
delta^((l)) =
(W^((l+1)) delta^((l+1)))
 dot.c g'^((l))(z^((l)))
$

The expression consists of two operations:

- $W^((l+1)) delta^((l+1))$ propagates the downstream error through the weights connecting layer $l$ to layer $l+1$.
- $g'^((l))(z^((l)))$ accounts for the derivative of the activation function. It determines how sensitive each unit's output is to a change in its pre-activation.

For ReLU, the derivative is:

$
g'(z) = cases(1 & "if " z>0, 0 & "if " z<0)
$

Therefore, a ReLU unit with a positive pre-activation passes the gradient backwards, while a unit with a negative pre-activation blocks it. The derivative at exactly zero is conventionally assigned a chosen subgradient, commonly zero.

The same calculation is repeated layer by layer until the error signal of the first hidden layer has been obtained.

=== Compute the gradients of weights and biases

Once the error signal $delta^((l))$ of a layer is known, the derivatives with respect to its parameters follow directly from the affine transformation:

$
z^((l)) = (W^((l)))^top h^((l-1)) + b^((l))
$

For an individual training example:

$
frac(partial ell, partial W^((l))) =
h^((l-1)) (delta^((l)))^top
$

$
frac(partial ell, partial b^((l))) = delta^((l))
$

The weight gradient is an outer product between the activation entering the layer and its error signal. Consequently, each weight receives a gradient proportional to the input it receives and to the error attributed to the unit it feeds. The bias gradient is simply the error signal because the derivative of a pre-activation with respect to its bias is one.

For a mini-batch of $m$ examples, the gradients are averaged:

$
frac(partial J, partial W^((l))) =
frac(1,m) sum_(i=1)^m
h^((l-1),(i)) (delta^((l),(i)))^top
$

$
frac(partial J, partial b^((l))) =
frac(1,m) sum_(i=1)^m delta^((l),(i))
$

Thus, back-propagation does not update the parameters immediately: it first calculates all the gradients, one layer at a time, from the output towards the input.

#note[
  *Why is back-propagation efficient?* A direct approach would compute the effect of changing each parameter separately. Back-propagation instead reuses intermediate derivatives through the chain rule. Each layer's error signal is computed once and then used to obtain the gradients of all weights and biases in that layer.
]

=== A numerical example

Consider a network with one input, one ReLU hidden unit and one sigmoid output unit. Let the input be $x=2$, the target be $y=1$, and the initial parameters be:

$
w_1=0.5, quad b_1=0, quad w_2=1, quad b_2=0
$

*Forward pass.*

The hidden unit computes:

$
z_1=w_1x+b_1=0.5 dot 2+0=1
$

$
h=g(z_1)=max(0,1)=1
$

The output unit computes:

$
z_2=w_2h+b_2=1 dot 1+0=1
$

$
hat(y)=sigma(z_2)=frac(1,1+e^(-1)) approx 0.7311
$

*Loss.*

For binary cross-entropy and target $y=1$:

$
ell=-y log(hat(y))-(1-y)log(1-hat(y))
$

$
ell=-log(0.7311) approx 0.3133
$

*Back-propagation.*

At the sigmoid output combined with binary cross-entropy, the output error signal is:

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

The hidden-layer error is propagated through $w_2$ and the ReLU derivative. Since $z_1=1>0$, $g'(z_1)=1$:

$
delta_1=w_2 delta_2 g'(z_1)
=1 dot (-0.2689) dot 1=-0.2689
$

Therefore:

$
frac(partial ell,partial w_1)=x delta_1
=2 dot (-0.2689)=-0.5378
$

$
frac(partial ell,partial b_1)=delta_1=-0.2689
$

*Interpretation.* The negative gradients indicate that increasing these parameters locally decreases the loss. The first weight has a gradient with twice the magnitude of the hidden bias because its gradient is also multiplied by the input $x=2$.

=== Parameter update: gradient descent

After all gradients have been computed, the parameters are updated simultaneously in the direction opposite to the gradient:

$
theta_("new")=theta_("old")-eta nabla_theta J
$

For each layer, this means:

$
W^((l)) <- W^((l))-eta frac(partial J,partial W^((l)))
$

$
b^((l)) <- b^((l))-eta frac(partial J,partial b^((l)))
$

The learning rate $eta$ controls the step size. A value that is too large can make optimization unstable; a value that is too small can make convergence very slow.

In the numerical example, using $eta=0.1$:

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

The new parameters define a slightly different network. The next training iteration performs another forward pass, evaluates the new loss, computes new gradients and updates the parameters again.

#note[
  *One complete training iteration:* (1) compute and store all layer activations; (2) evaluate the loss; (3) compute the output error; (4) propagate error signals backwards and calculate weight and bias gradients; (5) update all parameters. Repeating these steps over mini-batches and epochs gradually minimizes the training objective.
]


== Warm-up: Three Questions from Machine Learning

#example[
  *Questions:*
  + *A logistic regression on two features: what shape is its decision boundary?*

  + *Write $partial ell \/ partial bold(w)$ for $ell = -y log sigma(bold(w)^top bold(x) + b) - (1 - y) log(1 - sigma(bold(w)^top bold(x) + b))$.*

  + *Can any choice of $bold(w), b$ separate the XOR points? Argue in two lines.*
]

#block(
  breakable: true,
  fill: palettes.light.eg.transparentize(84%),
  stroke: (left: 2.5pt + palettes.light.eg),
  inset: 12pt,
)[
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


=== Without a Non-linearity, Depth Adds Nothing

Stacking multiple layers does not necessarily increase the representational power of a neural network. If all activation functions are linear, i.e. $g(z)=z$, the entire network is equivalent to a single affine transformation.

== Matrix proof: two linear layers

Consider two consecutive layers:

#align(center)[
  $
    bold(h) &= bold(W)_1^top bold(x) + bold(b)_1 \
    bold(y) &= bold(W)_2^top bold(h) + bold(b)_2
  $
]

Substituting the first equation into the second:

$
  bold(y)
  &= bold(W)_2^top (
      bold(W)_1^top bold(x) + bold(b)_1
    ) + bold(b)_2 \
  &= bold(W)_2^top bold(W)_1^top bold(x)
     + bold(W)_2^top bold(b)_1 + bold(b)_2 \
  &= (bold(W)_1 bold(W)_2)^top bold(x)
     + bold(W)_2^top bold(b)_1 + bold(b)_2
$

Defining an equivalent weight matrix and bias vector:

$
  bold(W)' &= bold(W)_1 bold(W)_2 \
  bold(b)' &= bold(W)_2^top bold(b)_1 + bold(b)_2
$

we obtain:

#align(center)[
  #block(fill: palettes.light.def, radius: 4pt, inset: 10pt)[
    #set text(fill: white)
    $
      bold(y) = bold(W)'^top bold(x) + bold(b)'
    $
    #align(center)[
      #text(size: 9pt, fill: white)[Equivalent single affine transformation]
    ]
  ]
]

Thus, the composition of two affine transformations is itself an affine transformation. The same reasoning extends to any number of layers.

#example[
  *Single scalar input*

  Suppose the first layer computes:

  #align(center)[$h = 3x + 1$]

  and the second layer computes:

  #align(center)[$y = 2h - 5$]

  Substituting the first expression into the second:

  #align(center)[
    $
      y &= 2(3x+1)-5 \
        &= 6x-3
    $
  ]

  #block(fill: palettes.light.eg, radius: 4pt, inset: 8pt)[
    #set text(fill: white)
    *Interpretation*

    The result is still a straight line. A single layer with weight $6$ and bias $-3$ performs exactly the same mapping as the original two-layer network.
  ]
]

== Why non-linearity matters

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  [
    #block(fill: palettes.light.eg, radius: 4pt, inset: 10pt)[
      #set text(fill: white)
      *Without non-linearity*

      Any composition of affine transformations can be reduced to a single affine map, regardless of the number of layers.

      Consequently, increasing depth does not increase expressive power. Problems such as XOR, which are not linearly separable, remain unsolvable.
    ]
  ],
  [
    #block(fill: palettes.light.def, radius: 4pt, inset: 10pt)[
      #set text(fill: white)
      *With non-linearity*

      Introducing an activation function $g$ between layers prevents their composition from collapsing into a single affine transformation.

      Functions such as ReLU, GELU and Tanh allow the network to learn non-linear decision boundaries and more complex mappings.
    ]
  ]
)

#note[
  *Main takeaway*

  Depth alone is not sufficient to increase the expressive power of a neural network. The introduction of non-linear activation functions is what allows multiple layers to learn increasingly complex representations.
]


#set page(
  paper: "a4",
  margin: (x: 1.8cm, y: 1.8cm)
)
#set text(font: "New Computer Modern", size: 10.5pt, fill: rgb("#1e2421"))
#set par(justify: true, leading: 0.65em)
#set heading(numbering: none)

#let green-card(body) = block(
  width: 100%,
  fill: palettes.light.def,
  radius: 5pt,
  inset: 10pt,
  breakable: true,
)[
  #set text(fill: white)
  #body
]

#let orange-card(body) = block(
  width: 100%,
  fill: palettes.light.eg,
  radius: 5pt,
  inset: 10pt,
  breakable: true,
)[
  #set text(fill: white)
  #body
]

#let slide-title(title) = {
  text(size: 19pt, weight: "bold", fill: rgb("#1e2421"))[ #title ]
  v(0.5em)
  line(length: 100%, stroke: 1.2pt + palettes.light.def)
  v(0.8em)
}

#let dark-green = palettes.light.def
#let orange = palettes.light.eg
#let gold-fill = rgb("#a67c1e")
#let bar-blue = rgb("#b4b4ff")
#let text-blue = rgb("#1a1aff")

// =====================================================================
// SLIDE 1: WITHOUT NON-LINEARITY
// =====================================================================

#slide-title("Without a Non-linearity, Depth Adds Nothing")

Consider two consecutive layers with identity activation functions, i.e. $g(z)=z$. Their composition is:

#green-card[
  **Composition of two affine transformations**

  #align(center)[
    $
      bold(W)_2^top (
        bold(W)_1^top bold(x) + bold(b)_1
      ) + bold(b)_2
      \
      = (bold(W)_1 bold(W)_2)^top bold(x)
      + (
        bold(W)_2^top bold(b)_1 + bold(b)_2
      )
      \
      = bold(W)'^top bold(x) + bold(b)'
    $
  ]
]

The two weight matrices collapse into a single equivalent matrix, while the biases merge into a single vector. Therefore, stacking linear layers does not increase the expressive power of the network.

#v(0.4em)

#orange-card[
  **Example: a single scalar input**

  Suppose the first layer computes $h=3x+1$, while the second computes $y=2h-5$.

  Substituting the first expression into the second:

  #align(center)[
    $
      y = 2(3x+1)-5 = 6x-3
    $
  ]

  The result is still a straight line. A single layer with weight $6$ and bias $-3$ performs exactly the same mapping.
]

#v(0.7em)

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    #green-card[
      **Consequence**

      Any stack of linear layers, regardless of its depth or width, reduces to a single affine map.

      Consequently, non-linearly separable problems such as XOR remain unsolvable.
    ]
  ],
  [
    #orange-card[
      **The role of the activation function**

      Introducing a non-linear function $g$ between layers prevents this collapse.

      Functions such as ReLU, GELU and Tanh allow the network to learn more complex mappings and non-linear decision boundaries.
    ]
  ]
)

#pagebreak()

// =====================================================================
// SLIDE 2: SOLVING XOR
// =====================================================================

#slide-title("Solving XOR with One Hidden Layer")

A single hidden layer with non-linear activation functions is sufficient to solve the XOR problem, which cannot be solved by a linear classifier.

#grid(
  columns: (0.85fr, 1.15fr),
  gutter: 1.2em,
  align: horizon,

  // LEFT COLUMN: NEURAL NETWORK DIAGRAM
  align(center)[
    #text(size: 9pt, weight: "bold", fill: dark-green)[
      NETWORK ARCHITECTURE
    ]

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

      // Weight labels
      #place(top + left, dx: 112pt, dy: 113pt,
        text(fill: dark-green, size: 8pt)[$bold(W)^(1), bold(b)^(1)$])
      #place(top + left, dx: 100pt, dy: 32pt,
        text(fill: gold-fill, size: 8pt)[$bold(w)^(2), b^(2)$])

      // Output node
      #place(top + left, dx: 52.5pt, dy: 10pt,
        circle(
          radius: 15pt,
          fill: gold-fill,
          stroke: 1pt + gold-fill,
          align(center + horizon,
            text(fill: white, size: 9pt)[$hat(y)$]
          )
        )
      )

      // Hidden nodes
      #place(top + left, dx: 15pt, dy: 65pt,
        circle(
          radius: 15pt,
          fill: dark-green,
          stroke: 1pt + dark-green,
          align(center + horizon,
            text(fill: white, size: 9pt)[$h_1$]
          )
        )
      )
      #place(top + left, dx: 90pt, dy: 65pt,
        circle(
          radius: 15pt,
          fill: dark-green,
          stroke: 1pt + dark-green,
          align(center + horizon,
            text(fill: white, size: 9pt)[$h_2$]
          )
        )
      )

      // Input nodes
      #place(top + left, dx: 15pt, dy: 130pt,
        circle(
          radius: 15pt,
          fill: rgb("#e6f0ea"),
          stroke: 1pt + dark-green,
          align(center + horizon,
            text(fill: dark-green, size: 9pt)[$x_1$]
          )
        )
      )
      #place(top + left, dx: 90pt, dy: 130pt,
        circle(
          radius: 15pt,
          fill: rgb("#e6f0ea"),
          stroke: 1pt + dark-green,
          align(center + horizon,
            text(fill: dark-green, size: 9pt)[$x_2$]
          )
        )
      )
    ]

    #text(size: 8.5pt, fill: gray)[
      Input layer → Hidden layer → Output layer
    ]
  ],

  // RIGHT COLUMN: MATHEMATICAL MODEL
  [
    **Network computation**

    The hidden layer applies ReLU, while the output layer is linear:

    #green-card[
      $
        hat(y) =
        bold(w)^(2)^top
        max(0, bold(W)^(1)^top bold(x)
        + bold(b)^(1))
        + b^(2)
      $
    ]

    **Parameters**

    $
      bold(W)^(1) &= mat(1, 1; 1, 1) \
      bold(b)^(1) &= vec(0, -1) \
      bold(w)^(2) &= vec(1, -2) \
      b^(2) &= 0
    $

    #v(0.4em)

    #orange-card[
      **Model capacity**

      2 inputs, 2 hidden units and 1 output.

      $
        4 + 2 + 2 + 1 = 9
      $

      The network has only 9 trainable parameters.
    ]
  ]
)

#pagebreak()

// =====================================================================
// SLIDE 3: XOR STEP BY STEP
// =====================================================================

#slide-title("XOR Step by Step: The Whole Batch in Five Matrices")

Instead of processing each input independently, the four XOR examples can be processed simultaneously as a single batch.

#green-card[
  **The complete forward pass**

  #align(center)[
    $
      underbrace(
        mat(0, 0; 0, 1; 1, 0; 1, 1),
        bold(X)
      )
      \
      arrow.r
      underbrace(
        mat(0, 0; 1, 1; 1, 1; 2, 2),
        bold(X) bold(W)^(1)
      )
      \
      arrow.r
      underbrace(
        mat(0, -1; 1, 0; 1, 0; 2, 1),
        "Add " bold(b)^(1) " to each row"
      )
      \
      arrow.r
      underbrace(
        mat(0, 0; 1, 0; 1, 0; 2, 1),
        "ReLU"
      )
      \
      arrow.r
      underbrace(
        vec(0, 1, 1, 0),
        bold(X) "OR output"
      )
    $
  ]
]

#v(0.6em)

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    #green-card[
      **Reading the rows**

      Each row represents one input example.

      The inputs $(0,1)$ and $(1,0)$ are mapped to the same hidden representation $(1,0)$.

      ReLU sets the negative activation $-1$ to zero, introducing the non-linearity needed to separate the classes.
    ]
  ],
  [
    #orange-card[
      **Interpretation**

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

#pagebreak()

// =====================================================================
// SLIDE 4: LEARNED REPRESENTATION
// =====================================================================

#slide-title("The Hidden Layer Learned a Representation")

The hidden layer transforms the input space into a new representation in which the classes become linearly separable.

#grid(
  columns: (1.2fr, 0.8fr),
  gutter: 1em,
  align: horizon,

  // LEFT COLUMN: GEOMETRIC TRANSFORMATION
  align(center)[
    #box(width: 280pt, height: 135pt)[

      // INPUT SPACE
      #place(top + left, dx: 15pt, dy: 15pt,
        rect(width: 65pt, height: 65pt, stroke: 0.8pt + gray))

      // (0,0): negative
      #place(top + left, dx: 11pt, dy: 76pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + gold-fill, fill: white))

      // (0,1): positive
      #place(top + left, dx: 11pt, dy: 11pt,
        circle(radius: 4pt, fill: dark-green))

      // (1,0): positive
      #place(top + left, dx: 76pt, dy: 76pt,
        circle(radius: 4pt, fill: dark-green))

      // (1,1): negative
      #place(top + left, dx: 76pt, dy: 11pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + gold-fill, fill: white))

      #place(top + left, dx: 8pt, dy: 95pt,
        text(fill: dark-green, size: 8.5pt)[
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
          stroke: 1.5pt + gold-fill, fill: white))

      // (0,1),(1,0) -> (1,0)
      #place(top + left, dx: 201pt, dy: 76pt,
        circle(radius: 4pt, fill: dark-green))

      #place(top + left, dx: 185pt, dy: 85pt,
        text(fill: dark-green, size: 7.5pt)[$(0,1),(1,0)$])

      // (1,1) -> (2,1)
      #place(top + left, dx: 261pt, dy: 11pt,
        rect(width: 8pt, height: 8pt,
          stroke: 1.5pt + gold-fill, fill: white))

      // Decision boundary
      #place(top + left, dx: 175pt, dy: 15pt,
        line(
          start: (0pt, 65pt),
          end: (110pt, 5pt),
          stroke: (
            paint: dark-green,
            thickness: 1pt,
            dash: "dashed"
          )
        )
      )

      #place(top + left, dx: 278pt, dy: 35pt,
        text(fill: dark-green, size: 7pt)[
          $h_1-2h_2=1/2$
        ])

      #place(top + left, dx: 162pt, dy: 105pt,
        text(fill: dark-green, size: 8.5pt)[
          Hidden space $(h_1,h_2)$
        ])
    ]

    #v(0.4em)

    #text(size: 8pt, fill: gray)[
      Circles: positive class · Squares: negative class
    ]
  ],

  // RIGHT COLUMN: EXPLANATION
  [
    **Input space**

    In the original $bold(x)$-space, no straight line can separate the two XOR classes.

    #v(0.5em)

    **Hidden representation**

    After applying the ReLU transformation:

    - The two positive points coincide at $(1,0)$.
    - The negative points are mapped to $(0,0)$ and $(2,1)$.

    #v(0.5em)

    #green-card[
      **Linear separation**

      The decision boundary:

      $
        h_1 - 2h_2 = 1/2
      $

      separates the positive and negative points.
    ]
  ]
)

#v(0.6em)

#orange-card[
  **Key takeaway**

  The output layer still computes a linear score, but it operates on the learned representation $bold(h)=phi(bold(x))$ rather than directly on the original input.

  A feedforward network can therefore be understood as:

  #align(center)[
    *Learned representation + Linear score*
  ]
]

#pagebreak()

// =====================================================================
// SLIDE 5: GRADIENT DESCENT AND WIDTH
// =====================================================================

#slide-title("Learning XOR by Gradient Descent: Width Helps Optimization")

Theoretically, two hidden ReLU units are sufficient to represent XOR. However, finding the correct parameters through gradient descent is not always easy.

#grid(
  columns: (1.05fr, 0.95fr),
  gutter: 1em,
  align: top,

  // LEFT COLUMN: EXPERIMENT
  [
    #text(fill: dark-green, weight: "bold", size: 10pt)[
      THE EXPERIMENT
    ]

    - **Data:** the four XOR input points.
    - **Architecture:** 2 inputs, one hidden layer of ReLU units and a linear output.
    - **Initialization:** small random weights.
    - **Optimization:** minimize squared error using gradient descent.
    - **Training:** 5000 steps with learning rate $eta=0.1$.
    - **Success criterion:** all four outputs must be within $0.1$ of their target values.
    - **Repetitions:** 200 independent random initializations for each hidden-layer width.
  ],

  // RIGHT COLUMN: BAR CHART
  align(center)[
    #text(fill: dark-green, weight: "bold", size: 10pt)[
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
        rect(width: 22pt, height: 21.85pt, fill: bar-blue))
      #place(top + left, dx: 53pt, dy: 82pt,
        text(fill: text-blue, size: 8pt)[23])
      #place(top + left, dx: 59pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 56pt, dy: 121pt,
        text(size: 8pt)[2])

      // Bar 2: 4 units -> 71%
      #place(top + left, dx: 85pt, dy: 47.55pt,
        rect(width: 22pt, height: 67.45pt, fill: bar-blue))
      #place(top + left, dx: 90pt, dy: 36pt,
        text(fill: text-blue, size: 8pt)[71])
      #place(top + left, dx: 96pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 93pt, dy: 121pt,
        text(size: 8pt)[4])

      // Bar 3: 8 units -> 98%
      #place(top + left, dx: 122pt, dy: 21.9pt,
        rect(width: 22pt, height: 93.1pt, fill: bar-blue))
      #place(top + left, dx: 127pt, dy: 10pt,
        text(fill: text-blue, size: 8pt)[98])
      #place(top + left, dx: 133pt, dy: 115pt,
        line(start: (0pt, 0pt), end: (0pt, 4pt),
          stroke: 0.7pt + black))
      #place(top + left, dx: 130pt, dy: 121pt,
        text(size: 8pt)[8])

      // Bar 4: 16 units -> 100%
      #place(top + left, dx: 159pt, dy: 20pt,
        rect(width: 22pt, height: 95pt, fill: bar-blue))
      #place(top + left, dx: 162pt, dy: 9pt,
        text(fill: text-blue, size: 8pt)[100])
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

#v(0.5em)

#orange-card[
  **Why does width help?**

  With exactly the minimum capacity required (2 hidden units), training often gets stuck because one of the neurons can become a *dead ReLU neuron*.

  This happens when its pre-activation is negative for all four training examples. Since ReLU outputs zero and its gradient is also zero in this region, the neuron receives no gradient and cannot recover through ordinary gradient descent.

  Increasing the number of hidden units makes it easier to find a suitable configuration of weights and biases.
]

#v(0.4em)

#green-card[
  **Experimental conclusion**

  The success rate increases substantially with hidden-layer width:

  #align(center)[
    $23% quad -> quad 71% quad -> quad 98% quad -> quad 100%$
  ]

  A wider network provides additional optimization flexibility, even when a narrower network is already theoretically expressive enough to represent the target function.
]
