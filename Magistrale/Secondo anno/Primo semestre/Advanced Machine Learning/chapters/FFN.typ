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

// --- 1. FORMALISMO MATEMATICO ---
#block(
  width: 100%,
  radius: 4pt,
  fill: palettes.light.bg,
  inset: (x: 0.8em, y: 0.45em),
  [
    #set text(size: 8.8pt)
    *Function Composition & Recurrence ($l = 1, dots, L$):* Given input $bold(h)^((0)) = bold(x) in bb(R)^(d_0)$, the network computes $f(bold(x); bold(theta)) = (f^((L)) compose dots.c compose f^((1)))(bold(x))$ via:
    #v(-0.2em)
    #align(center)[
      $
        bold(z)^((l)) = bold(W)^((l)top) bold(h)^((l-1)) + bold(b)^((l)), #h(1.6em)
        bold(h)^((l)) = g^((l))(bold(z)^((l))) in bb(R)^(d_l), #h(1.6em)
        bold(W)^((l)) in bb(R)^(d_(l-1) times d_l), quad bold(b)^((l)) in bb(R)^(d_l)
      $
    ]
    #v(-0.2em)
    #align(center)[
      #text(size: 8pt, fill: luma(85))[
        where $g^((l))$ is applied element-wise for hidden layers ($l < L$), and $g^((L)) = o$ is the task-specific output map.
      ]
    ]
  ]
)

#v(0.15em)

// --- 2. SCREENSHOT DELLA RETE ---
#align(center)[
  #image("../images/2/7.png", width: 76%)
]

#v(0.15em)

// --- 3. QUATTRO CONCETTI CHIAVE ---
#let term-box(title, body) = {
  block(
    width: 100%,
    height: 7.4em,
    radius: 4pt,
    fill: palettes.light.bg,
    stroke: (top: 2.5pt + palettes.light.def),
    inset: (x: 0.6em, y: 0.5em),
    [
      #text(size: 9pt, weight: "bold", fill: palettes.light.def)[#upper(title)]
      #v(0.2em)
      #set text(size: 8pt)
      #body
    ]
  )
}

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  gutter: 0.6em,

  term-box("Depth")[
    Length $L$ of the longest path of parameterized affine + non-linear maps (here $L = 3$; $bold(x)$ excluded).
  ],

  term-box("Width")[
    Dimensionality $d_l$ of the latent representation space $bb(R)^(d_l)$ at layer $l$.
  ],

  term-box("Hidden")[
    Intermediate activations $bold(h)^((l))$ ($l < L$) have no direct supervision; learning infers latent features.
  ],

  term-box("Feedforward")[
    Computation forms a *Directed Acyclic Graph (DAG)* ($bold(x) -> hat(bold(y))$); cycles yield _recurrent_ nets.
  ]
)

#v(0.25em)

// --- 4. OBIETTIVO DI TRAINING ---
#note[
  #set text(size: 8.5pt)
  #text(fill: palettes.light.def, weight: "bold")[Learning & Generalization:]
  Optimize the parameter tuple $bold(theta) = ((bold(W)^((l)), bold(b)^((l))))_(l=1)^L$ to minimize expected risk $bb(E)_((bold(x), bold(y)) tilde p_"data") [cal(L)(f(bold(x); bold(theta)), bold(y))]$, approximating $f^*(bold(x))$ beyond the empirical training set.
]

== Anatomy of a Unit and of a Layer
#v(0.3em)

#grid(
  columns: (38%, 1fr),
  gutter: 1.2em,
  align: (center + top, left + top),

  // --- COLONNA SINISTRA: Diagramma Unità e Definizione ---
  [
    #figure(
      image("../images/2/8.png", width: 88%)
    )
    #v(0.3em)
    #definition[Pre-activation and Activation][
      #set text(size: 8.5pt)
      $z = bold(w)^top bold(x) + b$ is the *pre-activation*: a weighted sum plus bias. \
      $h = g(z)$ is the *activation*; $g$ is a fixed non-linear function, e.g., the ReLU $g(z) = max{0, z}$.
    ]
    #v(0.2em)
  ],

  // --- COLONNA DESTRA: Layer di m unità, Esempio e Batch ---
  [
    #set text(size: 9pt)
    *One layer of $m$ units* (all read the same $bold(x)$):
    #align(center)[
      $ bold(h) = g(bold(W)^top bold(x) + bold(b)), #h(1.2em) bold(x) in bb(R)^d, quad bold(W) in bb(R)^(d times m), quad bold(b) in bb(R)^m $
    ]
    #v(-0.2em)
    Column $j$ of $bold(W)$ holds the weights of unit $j$; $g$ is applied element-wise.

    #v(0.4em)

    // --- BOX ESEMPIO SVOLTO ---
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
          inset: (x: 0.75em, y: 0.4em),
          text(size: 9.5pt, weight: "bold", fill: white)[
            Worked example: $d = 3$ inputs, $m = 2$ ReLU units
          ]
        )
        #block(
          width: 100%,
          inset: (x: 0.75em, y: 0.55em),
          [
            #set text(size: 8.6pt)
            $
              bold(x) = (1, 0, 2), #h(1.2em)
              bold(W) = mat(1, -1; 0, 2; 1, 1), #h(1.2em)
              bold(b) = (0, -1)
            $
            #v(0.15em)
            $
              bold(z) &= bold(W)^top bold(x) + bold(b) = (1 + 0 + 2, -1 + 0 + 2) + (0, -1) = (3, 0) \
              bold(h) &= max{0, bold(z)} = (3, 0)
            $
          ]
        )
      ]
    )

    #v(0.45em)

    // --- FORMULAZIONE BATCH ---
    #note[
      #set text(size: 8.6pt)
      #text(fill: palettes.light.def, weight: "bold")[Batch processing ($n$ examples at once):] \
      $bold(H) = g(bold(X) bold(W) + bold(1) bold(b)^top)$, where $bold(X) in bb(R)^(n times d)$ and row $i$ of $bold(H) in bb(R)^(n times m)$ is the layer output for example $i$.
    ]
  ]
)