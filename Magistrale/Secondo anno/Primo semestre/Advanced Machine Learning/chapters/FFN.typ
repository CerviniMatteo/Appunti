#import "@preview/scholia:0.1.0": *

= Feed-Forward Neural Networks
#figure(
  image("../images/2/1.png", width: 100%)
)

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
  [$bold(X) in RR^(n times d)$], [all inputs, one example per row], [The design matrix stacking all $n$ training samples horizontally, allowing vectorized computations.],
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
    Only regression is linear in $bold(x)$. The others apply a fixed non-linear output function to a *linear score* (generalized linear models), so their decision boundary is still a hyperplane: ${z = 0}$, or ${z_i = z_j}$ for softmax. Softmax, $"softmax"(bold(z))_i = e^(z_i) \/ sum_j e^(z_j)$, turns $k$ scores into $k$ positive numbers that sum to $1$.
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
#v(0.4em)

#grid(
  columns: (38%, 62%),
  gutter: 1em,
  [
    #align(center)[
      #table(
        columns: (auto, 1fr, 1fr),
        stroke: 0.6pt + palettes.light.def,
        inset: 8pt,
        [$x_2 backslash x_1$], [$0$], [$1$],
        [$0$], [#text(fill: accent-gold)[$y = 0$]], [#text(fill: primary-green)[$y = 1$]],
        [$1$], [#text(fill: primary-green)[$y = 1$]], [#text(fill: accent-gold)[$y = 0$]],
      )

      #v(0.3em)
      #set text(size: 8.5pt)
      XOR: $y = 1$ when exactly one input is $1$. \
      Here $f^* = "XOR"$.
    ]
  ],
  [
    Suppose a linear classifier $hat(y) = 1 <==> bold(w)^top bold(x) + b >= 0$ existed:

    #align(center)[
      $
        (0, 0): & quad b < 0, & quad (0, 1): & quad w_2 + b >= 0, \
        (1, 0): & quad w_1 + b >= 0, & quad (1, 1): & quad w_1 + w_2 + b < 0.
      $
    ]

    Adding the two middle inequalities: $w_1 + w_2 + 2b >= 0$, so
    $w_1 + w_2 + b >= -b > 0,$
    contradicting the last one. *No such $bold(w), b$ exists.*

    #v(0.5em)

    #block(
      width: 100%,
      radius: 4pt,
      clip: true,
      fill: box-bg,
      [
        #block(
          width: 100%,
          fill: box-header-bg,
          inset: (x: 0.7em, y: 0.45em),
          text(size: 11pt, fill: primary-green)[And with least squares?]
        )
        #block(
          width: 100%,
          inset: (x: 0.7em, y: 0.55em),
          [
            Fitting $f(bold(x)) = bold(w)^top bold(x) + b$ to the four points by minimizing
            $J = 1/4 sum_bold(x) (f^*(bold(x)) - f(bold(x)))^2$ gives $bold(w) = bold(0)$, $b = 1/2$: output $0.5$ everywhere.
          ]
        )
      ]
    )
  ]
)