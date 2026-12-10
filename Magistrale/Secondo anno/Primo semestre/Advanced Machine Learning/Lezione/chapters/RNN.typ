#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": *
#import "@preview/cetz:0.5.3" as cetz

#let c-box-fill = rgb("#dcf2cb")
#let c-box-stroke = rgb("#6b8e4e")
#let c-layer-fill = rgb("#f6e896")
#let c-op-fill = rgb("#f5c2cb")
#let c-x-fill = rgb("#a9cce3")
#let c-h-fill = rgb("#d7bde2")
#let c-faded = rgb("#9fb393")

#let lstm-single-cell(highlight: "none") = {
  import cetz.draw: *

  let is-active(part) = highlight == "all" or highlight == part
  let st(part) = if is-active(part) { black } else { c-faded }
  let lw(part) = if is-active(part) { 1.3pt } else { 1.0pt }
  let f-layer(part) = if is-active(part) { c-layer-fill } else { rgb("#e5f2d6") }
  let f-op(part) = if is-active(part) { c-op-fill } else { rgb("#e5f2d6") }

  // Main LSTM green cell container
  rect((-2.3, -1.35), (2.3, 1.35), radius: 0.35, fill: c-box-fill, stroke: 1.2pt + c-box-stroke)

  // --- 1. Cell State Highway (Top Line) ---
  line((-2.9, 0.85), (2.9, 0.85), stroke: lw("cell") + st("cell"), mark: (end: ">", fill: st("cell")))
  content((-2.95, 1.05), text(fill: st("cell"), size: 9pt)[$C^(t-1)$])
  content((2.85, 1.05), text(fill: st("cell"), size: 9pt)[$C^(t)$])

  // --- 2. Input & Hidden State Bus (Bottom Line) ---
  line((-2.9, -0.85), (-1.65, -0.85), stroke: lw("bus") + st("bus"))
  content((-2.95, -0.62), text(fill: st("bus"), size: 9pt)[$h^(t-1)$])
  line((-2.0, -1.75), (-2.0, -1.05), stroke: lw("bus") + st("bus"))
  bezier((-2.0, -1.05), (-1.8, -0.85), (-2.0, -0.85), stroke: lw("bus") + st("bus"))
  content((-2.25, -1.65), text(fill: st("bus"), size: 9pt)[$x^(t)$])

  // Bus segments along bottom
  line((-1.65, -0.85), (-0.85, -0.85), stroke: lw("input") + st("input"))
  line((-0.85, -0.85), (-0.1, -0.85), stroke: lw("input") + st("input"))
  line((-0.1, -0.85), (0.65, -0.85), stroke: lw("output") + st("output"))

  // --- 3. Forget Gate ---
  line((-1.65, -0.85), (-1.65, -0.52), stroke: lw("forget") + st("forget"))
  rect((-1.92, -0.52), (-1.38, -0.22), fill: f-layer("forget"), stroke: 0.9pt + st("forget"))
  content((-1.65, -0.37), text(fill: st("forget"), size: 8.5pt)[$sigma$])
  line((-1.65, -0.22), (-1.65, 0.70), stroke: lw("forget") + st("forget"), mark: (end: ">", fill: st("forget")))
  content((-1.88, 0.25), text(fill: st("forget"), size: 8.5pt)[$f^(t)$])

  // Pointwise multiply on cell state
  circle((-1.65, 0.85), radius: 0.14, fill: f-op("cell"), stroke: 0.9pt + st("cell"))
  content((-1.65, 0.85), text(fill: st("cell"), size: 7.5pt)[$times$])

  // --- 4. Input Gate & Candidate State ---
  line((-0.85, -0.85), (-0.85, -0.52), stroke: lw("input") + st("input"))
  rect((-1.12, -0.52), (-0.58, -0.22), fill: f-layer("input"), stroke: 0.9pt + st("input"))
  content((-0.85, -0.37), text(fill: st("input"), size: 8.5pt)[$sigma$])
  line((-0.85, -0.22), (-0.85, 0.12), stroke: lw("input") + st("input"))
  bezier((-0.85, 0.12), (-0.65, 0.30), (-0.85, 0.30), stroke: lw("input") + st("input"))
  line((-0.65, 0.30), (-0.25, 0.30), stroke: lw("input") + st("input"), mark: (end: ">", fill: st("input")))
  content((-1.05, 0.15), text(fill: st("input"), size: 8.5pt)[$i^(t)$])

  // Candidate tanh
  line((-0.1, -0.85), (-0.1, -0.52), stroke: lw("input") + st("input"))
  rect((-0.45, -0.52), (0.25, -0.22), fill: f-layer("input"), stroke: 0.9pt + st("input"))
  content((-0.1, -0.37), text(fill: st("input"), size: 7.5pt)[tanh])
  line((-0.1, -0.22), (-0.1, 0.16), stroke: lw("input") + st("input"))
  content((-0.34, -0.02), text(fill: st("input"), size: 8pt)[$tilde(C)^(t)$])

  // Pointwise multiply (i_t * C_tilde)
  circle((-0.1, 0.30), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((-0.1, 0.30), text(fill: st("update"), size: 7.5pt)[$times$])
  line((-0.1, 0.44), (-0.1, 0.70), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))

  // Pointwise add on cell state
  circle((-0.1, 0.85), radius: 0.14, fill: f-op("cell"), stroke: 0.9pt + st("cell"))
  content((-0.1, 0.85), text(fill: st("cell"), size: 7.5pt)[$+$])

  // --- 5. Output Gate ---
  bezier((0.65, -0.85), (0.85, -0.65), (0.85, -0.85), stroke: lw("output") + st("output"))
  line((0.85, -0.65), (0.85, -0.52), stroke: lw("output") + st("output"))
  rect((0.58, -0.52), (1.12, -0.22), fill: f-layer("output"), stroke: 0.9pt + st("output"))
  content((0.85, -0.37), text(fill: st("output"), size: 8.5pt)[$sigma$])
  line((0.85, -0.22), (0.85, 0.12), stroke: lw("output") + st("output"))
  bezier((0.85, 0.12), (1.05, 0.30), (0.85, 0.30), stroke: lw("output") + st("output"))
  line((1.05, 0.30), (1.42, 0.30), stroke: lw("output") + st("output"), mark: (end: ">", fill: st("output")))
  content((0.65, 0.15), text(fill: st("output"), size: 8.5pt)[$o^(t)$])

  // Branch from cell state through tanh
  line((1.58, 0.85), (1.58, 0.68), stroke: lw("output") + st("output"))
  circle((1.58, 0.56), radius: (0.32, 0.12), fill: f-op("output"), stroke: 0.9pt + st("output"))
  content((1.58, 0.56), text(fill: st("output"), size: 7pt)[tanh])

  // Pointwise multiply for h_t
  circle((1.58, 0.30), radius: 0.14, fill: f-op("output"), stroke: 0.9pt + st("output"))
  content((1.58, 0.30), text(fill: st("output"), size: 7.5pt)[$times$])

  // h_t output routing (right & up with bridge gap over C_t)
  line((1.58, 0.16), (1.58, -0.65), stroke: lw("output") + st("output"))
  bezier((1.58, -0.65), (1.78, -0.85), (1.58, -0.85), stroke: lw("output") + st("output"))
  line((1.78, -0.85), (2.9, -0.85), stroke: lw("output") + st("output"), mark: (end: ">", fill: st("output")))
  content((2.8, -0.62), text(fill: st("output"), size: 9pt)[$h^(t)$])

  // Upward copy of h_t
  bezier((1.85, -0.85), (2.05, -0.65), (2.05, -0.85), stroke: lw("output") + st("output"))
  line((2.05, -0.65), (2.05, 0.72), stroke: lw("output") + st("output"))
  line((2.05, 0.98), (2.05, 1.85), stroke: lw("output") + st("output"), mark: (end: ">", fill: st("output")))
  content((1.82, 1.75), text(fill: st("output"), size: 9pt)[$h^(t)$])
}

#let gru-single-cell(highlight: "none") = {
  import cetz.draw: *

  let is-active(part) = highlight == "all" or highlight == part
  let st(part) = if is-active(part) { black } else { c-faded }
  let lw(part) = if is-active(part) { 1.3pt } else { 1.0pt }
  let f-layer(part) = if is-active(part) { c-layer-fill } else { rgb("#e5f2d6") }
  let f-op(part) = if is-active(part) { c-op-fill } else { rgb("#e5f2d6") }

  // Main GRU green cell container
  rect((-2.2, -1.35), (2.2, 1.35), radius: 0.35, fill: c-box-fill, stroke: 1.2pt + c-box-stroke)

  // Hidden-state highway
  line((-2.75, 0.85), (2.8, 0.85), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
  content((-2.85, 1.05), text(fill: st("update"), size: 9pt)[$h^(t-1)$])
  line((2.35, 1.05), (2.35, 1.75), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
  content((2.12, 1.68), text(fill: st("update"), size: 9pt)[$h^(t)$])

  // Input and concatenation buses
  line((-1.85, -1.75), (-1.85, -0.65), stroke: lw("bus") + st("bus"))
  content((-2.1, -1.65), text(fill: st("bus"), size: 9pt)[$x^(t)$])
  line((-1.85, -0.65), (-0.45, -0.65), stroke: lw("reset") + st("reset"))

  // Reset gate
  rect((-0.82, -0.45), (-0.28, -0.15), fill: f-layer("reset"), stroke: 0.9pt + st("reset"))
  content((-0.55, -0.30), text(fill: st("reset"), size: 8.5pt)[$sigma$])
  line((-0.55, -0.15), (-0.55, 0.15), stroke: lw("reset") + st("reset"), mark: (end: ">", fill: st("reset")))
  content((-0.78, -0.02), text(fill: st("reset"), size: 8.5pt)[$r^(t)$])

  // Reset pointwise multiplication
  circle((-1.3, 0.15), radius: 0.14, fill: f-op("reset"), stroke: 0.9pt + st("reset"))
  content((-1.3, 0.15), text(fill: st("reset"), size: 7.5pt)[$times$])
  line((-1.3, 0.01), (-1.3, -1.05), stroke: lw("reset") + st("reset"))

  // Update gate
  rect((0.03, -0.45), (0.57, -0.15), fill: f-layer("update"), stroke: 0.9pt + st("update"))
  content((0.3, -0.30), text(fill: st("update"), size: 8.5pt)[$sigma$])
  content((0.08, -0.02), text(fill: st("update"), size: 8.5pt)[$z^(t)$])
  line((0.3, -0.15), (0.3, 0.38), stroke: lw("update") + st("update"))
  circle((0.3, 0.38), radius: (0.24, 0.13), fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((0.3, 0.38), text(fill: st("update"), size: 7pt)[$1-z^(t)$])

  // Candidate hidden state
  rect((1.15, -0.45), (1.85, -0.15), fill: f-layer("reset"), stroke: 0.9pt + st("reset"))
  content((1.5, -0.30), text(fill: st("reset"), size: 7.5pt)[tanh])
  line((1.5, -0.15), (1.5, 0.15), stroke: lw("reset") + st("reset"))
  content((1.82, -0.02), text(fill: st("reset"), size: 8.5pt)[$tilde(h)^(t)$])

  // Interpolation operations
  circle((0.3, 0.85), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((0.3, 0.85), text(fill: st("update"), size: 7.5pt)[$times$])
  circle((1.5, 0.15), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((1.5, 0.15), text(fill: st("update"), size: 7.5pt)[$times$])
  circle((1.5, 0.85), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((1.5, 0.85), text(fill: st("update"), size: 7.5pt)[$+$])
  line((1.5, 0.29), (1.5, 0.71), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
}

= Recurrent Neural Networks
Recurrent Neural Networks (RNNs) are a family of neural networks specifically designed to process sequential data. Unlike conventional feedforward networks, which process each input independently, RNNs maintain a hidden state that carries information from previous time steps. This allows them to capture temporal dependencies and process sequences of variable length, making them suitable for tasks involving sequential inputs and outputs.

== RNN Architecture

An RNN processes an input sequence $x^(1), dots, x^(tau)$ one element at a time. At each time step, the network updates its hidden state using the current input and the previous hidden state, then produces an output.

The architecture is characterized by three weight matrices:
- $U$: input-to-hidden connections.
- $W$: hidden-to-hidden recurrent connections.
- $V$: hidden-to-output connections.

The network produces an output sequence $o^(1), dots, o^(tau)$, where each output is associated with a corresponding training target $y^(t)$.

The training loss $L$ measures the discrepancy between the predicted outputs and their corresponding targets. When using softmax outputs, the network produces unnormalized log probabilities (logits) $o^(t)$. The loss function internally applies the softmax operation:

$
hat(y)^(t) = "softmax"(o^(t))
$

and compares the resulting probability distribution with the target $y^(t)$, typically using cross-entropy loss.

#figure(
  image("../images/6/1.png", width: 20%)
)

=== Unfolding the RNN

The recurrent architecture can be represented in a time-unfolded form, where each node is associated with a specific time step.

Instead of representing the recurrent connection as a loop, the network is expanded into a sequence of identical computational units. Each unit receives the current input $x^(t)$ and the hidden state from the previous time step $h^(t-1)$, producing a new hidden state $h^(t)$ and an output $o^(t)$.

#figure(
  image("../images/6/2.png", width: 65%)
)

The forward propagation is described by:

$
h^(t) = f(U x^(t) + W h^(t-1))
$
The current output is then computed from the hidden state:

$
o^(t) = g(V h^(t))
$

#note[The same weight matrices $U$, $W$ and $V$ are shared across all time steps.

This means that the network performs the same computation at every step, while processing different inputs.
]
Each output $o^(t)$ is compared with its corresponding target $y^(t)$ through a loss function $L^(t)$. The total training loss is obtained by combining the losses over the entire sequence:

$
L = sum_(t=1)^tau L^(t)
$

=== RNNs with Recurrent Connections from Outputs to Hidden Units

Another possible RNN architecture produces an output at each time step, but uses the previous output as the recurrent input to the hidden layer.

Unlike the previous architecture, where the hidden state $h^(t-1)$ is passed to the next time step, this model feeds back the output $o^(t-1)$.

#figure(
  image("../images/6/3.png", width: 65%)
)

The hidden state is therefore computed using both the current input and the previous output:

$
h^(t) = f(U x^(t) + W o^(t-1))
$

The current output is then computed from the hidden state:

$
o^(t) = g(V h^(t))
$

#note[The matrices $U$, $W$ and $V$ are shared across all time steps, as in the previous architecture.
]

The main difference is the information propagated between consecutive time steps: the previous hidden state in the first architecture, and the previous output in this architecture.

=== RNNs with Recurrent Hidden Connections and a Single Output

This architecture processes an entire input sequence and produces a single output only after the sequence has been fully analyzed.

The network maintains recurrent connections between hidden units, allowing information from previous time steps to be propagated through the hidden state.

#figure(
  image("../images/6/4.png", width: 60%)
)

At each time step, the hidden state is updated using the current input and the previous hidden state:

$
h^(t) = f(U x^(t) + W h^(t-1))
$

Unlike the previous architectures, an output is not generated at every time step. Instead, the final hidden state $h^(tau)$ summarizes the information collected from the entire sequence and is used to produce a single output:

$
o = g(V h^(tau))
$

Where:
- $U$ parametrizes the input-to-hidden connections.
- $W$ parametrizes the recurrent connections between hidden units.
- $V$ parametrizes the hidden-to-output connections.
- $h^(tau)$ represents the final hidden state.
- $f$ and $g$ are activation functions.

#note[
  This architecture is particularly suitable for tasks where the entire sequence must be considered before making a prediction, such as video classification or sequence classification.
]

== Deep RNNs

The computation in most RNNs can be decomposed into three blocks of parameters and associated transformations:

+ *Input-to-hidden:* transforms the current input $x^(t)$ into the hidden representation, using the weight matrix $U$.
+ *Hidden-to-hidden:* transforms the previous hidden state $h^(t-1)$ to compute the next hidden state, using the weight matrix $W$.
+ *Hidden-to-output:* transforms the current hidden state $h^(t)$ into the output $o^(t)$, using the weight matrix $V$.

In the RNN architectures considered so far, each of these three blocks is associated with a single weight matrix.

This raises the question of whether it would be advantageous to introduce additional layers (depth) within each of these transformations.

The motivation is to increase the representational capacity of the network, allowing it to learn more complex transformations.

Experimental evidence supports the idea that introducing depth into these computational blocks can be advantageous.

Let's analyse the following three architectures that introduce additional depth into the RNN computation: 
#figure(
  image("../images/6/5.png", width: 60%),
  caption: [A recurrent neural network can be made deep in many ways (Pascanu et al., 2014a). (a)The hidden recurrent state can be broken down into groups organized hierarchically. (b)Deeper computation (e.g., an MLP) can be introduced in the input-to-hidden, hidden-to-hidden and hidden-to-output parts. This may lengthen the shortest path linking different time steps. (c)The path-lengthening effect can be mitigated by introducing skip connections.]
)

=== Deep RNN with Recurrent Connections at Multiple Layers

This architecture introduces recurrent connections at multiple hidden layers, rather than only at a single hidden layer.

The input $x$ is processed by the first hidden layer $h$, whose representation is then passed to a second hidden layer $z$. Both hidden layers maintain recurrent connections, allowing information from previous time steps to be propagated through the network.

The output $y$ is computed from the final hidden representation $z$.

=== RNN with Additional Depth in the Input-to-Hidden and Hidden-to-Output Transformations

This architecture introduces additional computational layers within the transformations between the input, hidden state and output.

Instead of performing each transformation through a single computational unit, additional intermediate units are introduced to increase the depth of the network.

This allows the network to learn more complex representations before producing the final output.

=== RNN with Additional Depth in the Recurrent Transformation

This architecture introduces additional computational depth into the recurrent connections.

The information propagated from one time step to the next undergoes additional transformations before contributing to the computation of the current hidden state.

This allows the recurrent mechanism to perform more complex computations when processing sequential information.

== Training Recurrent Neural Networks

Training a Recurrent Neural Network is similar to training a traditional Feedforward Neural Network: both use backpropagation to compute gradients and update their parameters.

However, RNNs introduce an additional complication: the same parameters are shared across all time steps. Therefore, the gradient associated with a parameter depends on its contribution to the computations performed at multiple time steps.

To account for this temporal dependency, the standard backpropagation algorithm is extended through the sequence of time steps. This approach is known as *Backpropagation Through Time (BPTT)*.

=== Forward Propagation and Loss Function

Consider an RNN with recurrent connections between hidden units. Its forward propagation can be described by:

$
h^(t) = tanh(U x^(t) + W h^(t-1))
$

The predicted output is obtained by applying the softmax function to the hidden representation:

$
hat(y)^(t) = "softmax"(V h^(t))
$

For each time step, the prediction is compared with the corresponding target using the cross-entropy loss:

$
E^(t)(y^(t), hat(y)^(t))
= - sum_i y_i^(t) log(hat(y)_i^(t))
$

The total loss over the sequence is obtained by summing the individual losses:

$
E(y, hat(y)) = sum_(t=1)^tau E^(t)(y^(t), hat(y)^(t))
$

=== Backpropagation Through Time (BPTT)

The goal of BPTT is to calculate the gradients of the total error with respect to the network parameters $U$, $V$ and $W$, which are then used to update these parameters through Stochastic Gradient Descent.

Unlike a traditional Feedforward Neural Network, an RNN reuses the same parameters at every time step. Consequently, each parameter contributes to multiple computations throughout the sequence.

The total gradient for each parameter is therefore obtained by summing its contributions across all time steps:

$
(partial E) / (partial U)
= sum_(t=1)^tau (partial E^(t)) / (partial U)
$

$
(partial E) / (partial V)
= sum_(t=1)^tau (partial E^(t)) / (partial V)
$

$
(partial E) / (partial W)
= sum_(t=1)^tau (partial E^(t)) / (partial W)
$

To calculate these gradients, BPTT applies the chain rule of differentiation, propagating the gradients backwards through the unfolded computational graph.

While the gradient with respect to $V$ is relatively straightforward to compute, the gradients with respect to $U$ and $W$ are more complex because they depend on the recurrent connections between consecutive hidden states.

For example, computing the gradient at time step $t=4$ requires propagating the error backwards through the previous time steps, accounting for the contribution of each recurrent computation.

#note[
BPTT explicitly unfolds the RNN through time, performing forward propagation to compute outputs and losses, and backward propagation to calculate gradients.
]

=== Vanishing and Exploding Gradients

During BPTT, computing gradients with respect to earlier hidden states involves repeatedly applying the chain rule through the recurrent connections.

This requires multiplying several gradient terms together. Depending on their magnitude, two different problems may arise:

- *Exploding gradients:* repeated multiplication by values greater than one can cause gradients to grow excessively.
- *Vanishing gradients:* repeated multiplication by values smaller than one can cause gradients to become progressively smaller.

==== Exploding Gradients

#definition[Exploding gradients][
Exploding gradients occur when the gradients increase excessively during backpropagation.
]

As a result, parameter updates can become extremely large, making the training process unstable.

A common solution is *gradient clipping*, which limits the magnitude of the gradients by scaling them when they exceed a predefined threshold.

==== Vanishing Gradients

#definition[Vanishing gradients][
Vanishing gradients occur when gradients become progressively smaller as they are propagated backwards through time.
]

As a consequence, the contributions from earlier time steps become increasingly insignificant and may eventually approach zero.

#remark[This creates a major limitation for RNNs: they struggle to learn long-term dependencies because information from distant time steps has little influence on the parameter updates.]

RNNs are particularly susceptible to this problem because their unfolded computational graph can become very deep, with a *depth proportional to the sequence length*.

The vanishing gradient problem also occurs in deep Feedforward Neural Networks, although it is particularly relevant in RNNs due to their recurrent structure.

=== Solutions to the Vanishing Gradient Problem

Several techniques can help mitigate the vanishing gradient problem.

==== Activation Functions

The choice of activation function influences how gradients propagate through the network.

In particular, the ReLU activation function can help prevent gradients from shrinking when its input is positive, since its derivative is equal to one in that region:

$
"ReLU"(x) = max(0, x)
$

#figure(
  image("../images/6/6.png", width: 50%),
  caption: [Derivatives of a bunch of activation functions.]
)

==== Parameter Initialization

Appropriate weight initialization can help preserve gradient magnitudes during backpropagation.

One possible approach is to initialize recurrent weight matrices using the identity matrix and biases using zero:

$
W = I
quad
b = 0
$

This initialization helps prevent recurrent transformations from excessively shrinking the propagated information.

==== Network Architecture

Another approach is to introduce more complex recurrent units equipped with *gates*.

Gates control which information is retained, updated or propagated through time, helping the network preserve relevant information over longer sequences.

== Gated Recurrent Neural Networks

Gated Recurrent Neural Networks are among the most effective sequence models used in practical applications. They include two major architectures:

- *Long Short-Term Memory (LSTM).*
- *Gated Recurrent Unit (GRU).*

Gated RNNs are designed to address the vanishing gradient problem by introducing gates that control the flow of information through the network.

Their main idea is to create paths through time along which gradients can propagate without vanishing or exploding, allowing the network to preserve information over longer sequences.

To achieve this, gated architectures use adaptive connections whose effective weights can change at every time step, depending on the current input and the previous hidden state.

Unlike conventional RNNs, which apply the same recurrent transformation at every time step, gated RNNs can dynamically control how much information is retained, updated or discarded.

=== Long Short-Term Memory (LSTM)
In standard RNNs, the repeating modules contain a relatively simple computational unit. In contrast, Long Short-Term Memory (LSTM) networks use a more complex structure organized into cells, each containing several operations.

// Figure 1: Standard RNN Chain (Image 1)
#figure(
  cetz.canvas(length: 0.95cm, {
    import cetz.draw: *

    for (idx, lbl) in ((-4.6, "t-1"), (0, "t"), (4.6, "t+1")) {
      let active = (idx == 0)
      let st = if active { black } else { c-faded }
      let lw = if active { 1.3pt } else { 1.0pt }

      // Green RNN cell
      rect((idx - 1.8, -1.1), (idx + 1.8, 1.1), radius: 0.35, fill: c-box-fill, stroke: 1.2pt + c-box-stroke)

      // x_t input node & arrow
      circle((idx - 1.3, -1.85), radius: 0.38, fill: c-x-fill, stroke: 1pt + black)
      content((idx - 1.3, -1.85), text(size: 8.5pt)[$x^(#lbl)$])
      line((idx - 1.3, -1.57), (idx - 1.3, -0.8), stroke: 1.2pt + black)
      bezier((idx - 1.3, -0.8), (idx - 1.1, -0.6), (idx - 1.3, -0.6), stroke: lw + st)
      line((idx - 1.1, -0.6), (idx - 0.15, -0.6), stroke: lw + st)
      bezier((idx - 0.15, -0.6), (idx, -0.45), (idx, -0.6), stroke: lw + st)

      // Incoming h_{t-1}
      line((idx - 1.8, 0.55), (idx - 0.95, 0.55), stroke: lw + st)
      bezier((idx - 0.95, 0.55), (idx - 0.8, 0.35), (idx - 0.8, 0.55), stroke: lw + st)
      line((idx - 0.8, 0.35), (idx - 0.8, -0.4), stroke: lw + st)
      bezier((idx - 0.8, -0.4), (idx - 0.6, -0.6), (idx - 0.8, -0.6), stroke: lw + st)

      if active {
        line((idx, -0.45), (idx, -0.22), stroke: 1.3pt + black, mark: (end: ">", fill: black))
        rect((idx - 0.35, -0.18), (idx + 0.35, 0.12), fill: c-layer-fill, stroke: 1pt + black)
        content((idx, -0.03), text(size: 7.5pt)[tanh])
        line((idx, 0.12), (idx, 0.35), stroke: 1.3pt + black)
        bezier((idx, 0.35), (idx + 0.2, 0.55), (idx, 0.55), stroke: 1.3pt + black)
      } else {
        bezier((idx, -0.45), (idx + 0.2, 0.55), (idx, 0.55), stroke: lw + st)
        content((idx, -0.05), text(size: 22pt, weight: "medium")[A])
      }

      // Outgoing h_t right & up
      line((idx + 0.2, 0.55), (idx + 1.8, 0.55), stroke: lw + st)
      bezier((idx + 1.15, 0.55), (idx + 1.35, 0.75), (idx + 1.35, 0.55), stroke: 1.2pt + black)
      line((idx + 1.35, 0.75), (idx + 1.35, 1.52), stroke: 1.2pt + black, mark: (end: ">", fill: black))

      // h_t output node
      circle((idx + 1.35, 1.85), radius: 0.38, fill: c-h-fill, stroke: 1pt + black)
      content((idx + 1.35, 1.85), text(size: 8.5pt)[$h^(#lbl)$])
    }

    // Inter-cell arrows
    line((-2.8, 0.55), (-1.8, 0.55), stroke: 1.3pt + black, mark: (end: ">", fill: black))
    line((1.8, 0.55), (2.8, 0.55), stroke: 1.3pt + black, mark: (end: ">", fill: black))
    line((6.4, 0.55), (6.9, 0.55), stroke: 1.3pt + black, mark: (end: ">", fill: black))
  }),
  caption: [Repeating module in a standard RNN containing a single `tanh` layer.]
)

An LSTM introduces an internal state variable, called the cell state $C^(t)$, which is passed from one cell to the next and selectively modified through three types of gates:
- Forget gate: determines which information from the previous cell state should be discarded.
- Input gate: determines which new information should be stored in the cell state.
- Output gate: determines which information from the cell state should contribute to the hidden state.

// Figure 2: Full LSTM Architecture + Legend (Image 2)
#figure(
  cetz.canvas(length: 0.85cm, {
    import cetz.draw: *

    // Three cells (t-1 faded, t active, t+1 faded)
    for (idx, lbl, active) in ((-5.2, "t-1", false), (0, "t", true), (5.2, "t+1", false)) {
      let st = if active { black } else { c-faded }
      let lw = if active { 1.2pt } else { 0.9pt }
      let f-lay = if active { c-layer-fill } else { rgb("#e5f2d6") }
      let f-op = if active { c-op-fill } else { rgb("#e5f2d6") }

      rect((idx - 2.1, -1.25), (idx + 2.1, 1.25), radius: 0.35, fill: c-box-fill, stroke: 1.1pt + c-box-stroke)

      // Cell state top line
      line((idx - 2.1, 0.8), (idx + 2.1, 0.8), stroke: lw + st)
      // Bottom bus
      line((idx - 2.1, -0.8), (idx + 0.75, -0.8), stroke: lw + st)

      // x_t input
      circle((idx - 1.8, -1.95), radius: 0.38, fill: c-x-fill, stroke: 1pt + black)
      content((idx - 1.8, -1.95), text(size: 8pt)[$x^(#lbl)$])
      line((idx - 1.8, -1.67), (idx - 1.8, -1.0), stroke: 1.2pt + black)
      bezier((idx - 1.8, -1.0), (idx - 1.6, -0.8), (idx - 1.8, -0.8), stroke: lw + st)

      // Gates
      for (gx, glbl, w) in ((-1.45, $sigma$, 0.24), (-0.75, $sigma$, 0.24), (-0.05, [tanh], 0.34), (0.75, $sigma$, 0.24)) {
        line((idx + gx, -0.8), (idx + gx, -0.48), stroke: lw + st)
        rect((idx + gx - w, -0.48), (idx + gx + w, -0.2), fill: f-lay, stroke: 0.85pt + st)
        content((idx + gx, -0.34), text(fill: st, size: 7pt)[#glbl])
      }

      // Forget vertical
      line((idx - 1.45, -0.2), (idx - 1.45, 0.66), stroke: lw + st, mark: (end: ">", fill: st))
      circle((idx - 1.45, 0.8), radius: 0.13, fill: f-op, stroke: 0.85pt + st)
      content((idx - 1.45, 0.8), text(fill: st, size: 7pt)[$times$])

      // Input & candidate
      bezier((idx - 0.75, -0.2), (idx - 0.55, 0.08), (idx - 0.75, 0.08), stroke: lw + st)
      line((idx - 0.55, 0.08), (idx - 0.19, 0.08), stroke: lw + st, mark: (end: ">", fill: st))
      line((idx - 0.05, -0.2), (idx - 0.05, 0.04), stroke: lw + st)
      circle((idx - 0.05, 0.08), radius: 0.13, fill: f-op, stroke: 0.85pt + st)
      content((idx - 0.05, 0.08), text(fill: st, size: 7pt)[$times$])
      line((idx - 0.05, 0.2), (idx - 0.05, 0.66), stroke: lw + st, mark: (end: ">", fill: st))
      circle((idx - 0.05, 0.8), radius: 0.13, fill: f-op, stroke: 0.85pt + st)
      content((idx - 0.05, 0.8), text(fill: st, size: 7pt)[$+$])

      // Output gate
      bezier((idx + 0.75, -0.2), (idx + 0.95, 0.08), (idx + 0.75, 0.08), stroke: lw + st)
      line((idx + 0.95, 0.08), (idx + 1.31, 0.08), stroke: lw + st, mark: (end: ">", fill: st))
      line((idx + 1.45, 0.8), (idx + 1.45, -0.64), stroke: lw + st)
      circle((idx + 1.45, 0.53), radius: (0.28, 0.18), fill: f-op, stroke: 0.85pt + st)
      content((idx + 1.45, 0.53), text(fill: st, size: 6pt)[tanh])
      circle((idx + 1.45, 0.08), radius: 0.13, fill: f-op, stroke: 0.85pt + st)
      content((idx + 1.45, 0.08), text(fill: st, size: 7pt)[$times$])

      // h_t output routing
      line((idx + 1.45, -0.05), (idx + 1.45, -0.6), stroke: lw + st)
      bezier((idx + 1.45, -0.6), (idx + 1.65, -0.8), (idx + 1.45, -0.8), stroke: lw + st)
      line((idx + 1.65, -0.8), (idx + 2.1, -0.8), stroke: lw + st)

      // h_t upward copy
      bezier((idx + 1.68, -0.8), (idx + 1.85, -0.6), (idx + 1.85, -0.8), stroke: lw + st)
      line((idx + 1.85, -0.6), (idx + 1.85, 0.68), stroke: lw + st)
      line((idx + 1.85, 0.92), (idx + 1.85, 1.65), stroke: 1.2pt + black, mark: (end: ">", fill: black))
      circle((idx + 1.85, 1.98), radius: 0.38, fill: c-h-fill, stroke: 1pt + black)
      content((idx + 1.85, 1.98), text(size: 8pt)[$h^(#lbl)$])

      if not active {
        content((idx, 0.05), text(size: 22pt, weight: "medium")[A])
      }
    }

    // Inter-cell arrows
    for x in (-3.1, 2.1) {
      line((x, 0.8), (x + 1.0, 0.8), stroke: 1.2pt + black, mark: (end: ">", fill: black))
      line((x, -0.8), (x + 1.0, -0.8), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    }
    line((7.3, 0.8), (7.8, 0.8), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    line((7.3, -0.8), (7.8, -0.8), stroke: 1.2pt + black, mark: (end: ">", fill: black))

    // Bottom Legend
    let ly = -2.85
    rect((-5.2, ly - 0.18), (-4.2, ly + 0.18), fill: c-layer-fill, stroke: 0.9pt + black)
    content((-4.7, ly - 0.55), align(center, text(size: 7.5pt)[Neural Network\ Layer]))

    circle((-2.3, ly), radius: 0.18, fill: c-op-fill, stroke: 0.9pt + black)
    content((-2.3, ly - 0.55), align(center, text(size: 7.5pt)[Pointwise\ Operation]))

    line((-0.4, ly), (0.6, ly), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    content((0.1, ly - 0.55), align(center, text(size: 7.5pt)[Vector\ Transfer]))

    bezier((1.8, ly + 0.18), (2.4, ly), (2.1, ly), stroke: 1.2pt + black)
    bezier((1.8, ly - 0.18), (2.4, ly), (2.1, ly), stroke: 1.2pt + black)
    line((2.4, ly), (2.9, ly), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    content((2.35, ly - 0.55), align(center, text(size: 7.5pt)[Concatenate]))

    line((4.1, ly), (4.6, ly), stroke: 1.2pt + black)
    bezier((4.6, ly), (5.2, ly + 0.18), (4.9, ly), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    bezier((4.6, ly), (5.2, ly - 0.18), (4.9, ly), stroke: 1.2pt + black, mark: (end: ">", fill: black))
    content((4.65, ly - 0.55), align(center, text(size: 7.5pt)[Copy]))
  }),
  caption: [Repeating module in an LSTM containing four interacting layers.]
)

==== Cell State and Forget Gate
The cell state $C^(t)$ maintains information throughout the sequence and has the same dimensionality as the hidden state $h^(t)$.

// Figure 3: Cell State Conveyor Belt (Image 3)
#figure(
  cetz.canvas(length: 0.95cm, {
    lstm-single-cell(highlight: "cell")
  }),
  caption: [The cell state acts as a conveyor belt running straight down the entire chain with only minor linear interactions.]
)

Information can be added to or removed from the cell state through the input and forget gates.
The forget gate determines which information from the previous cell state $C^(t-1)$ should be retained or discarded.
It takes the previous hidden state $h^(t-1)$ and the current input $x^(t)$, concatenates them and applies a linear transformation followed by a sigmoid activation:
$
f^(t) = sigma(W_f [h^(t-1), x^(t)] + b_f)
$
Since the sigmoid function produces values between 0 and 1, the forget gate controls how much of the previous cell state is preserved:
- If $f^(t) = 0$, the corresponding information is completely forgotten.
- If $f^(t) = 1$, the corresponding information is passed through unchanged.

// Figure 4: Forget Gate Step (Image 4)
#figure(
  cetz.canvas(length: 0.95cm, {
    lstm-single-cell(highlight: "forget")
  }),
  caption: [Step 1: The forget gate layer decides what information to discard from the cell state.]
)

==== Input Gate
The input gate determines which new information should be stored in the cell state. It involves two operations.
First, the input gate computes which entries of the cell state should be updated, using a sigmoid activation:
$
i^(t) = sigma(W_i [h^(t-1), x^(t)] + b_i)
$
Then, a candidate cell state is computed using a hyperbolic tangent activation, producing values between -1 and 1:
$
tilde(C)^(t) = tanh(W_C [h^(t-1), x^(t)] + b_C)
$
The sigmoid output determines which entries should be updated, while the candidate cell state determines what information should be added.

// Figure 5: Input Gate Step (Image 5)
#figure(
  cetz.canvas(length: 0.95cm, {
    lstm-single-cell(highlight: "input")
  }),
  caption: [Step 2: The input gate layer and `tanh` layer create candidate values to add to the state.]
)

==== Updating the Cell State
The cell state is updated by combining the previous cell state with the new candidate information:
$
C^(t) = f^(t) dot.o C^(t-1) + i^(t) overbrace(, dot) tilde(C)^(t)
$
The update involves two operations:
- The previous cell state is multiplied component-wise by the forget gate, determining which information is retained.
- The candidate cell state is multiplied component-wise by the input gate, determining which new information is included.
The resulting vectors are then added to obtain the updated cell state.

// Figure 6: Cell State Update Step (Image 6)
#figure(
  cetz.canvas(length: 0.95cm, {
    import cetz.draw: *
    lstm-single-cell(highlight: "cell")
    // Re-overlay active update arrows from f_t, i_t, and C_tilde
    line((-1.65, -0.22), (-1.65, 0.70), stroke: 1.3pt + black, mark: (end: ">", fill: black))
    content((-1.88, 0.25), text(fill: black, size: 8.5pt)[$f^(t)$])
    bezier((-0.85, -0.22), (-0.65, 0.30), (-0.85, 0.30), stroke: 1.3pt + black)
    line((-0.65, 0.30), (-0.25, 0.30), stroke: 1.3pt + black, mark: (end: ">", fill: black))
    content((-1.05, 0.15), text(fill: black, size: 8.5pt)[$i^(t)$])
    line((-0.1, -0.22), (-0.1, 0.16), stroke: 1.3pt + black)
    content((-0.34, -0.02), text(fill: black, size: 8pt)[$tilde(C)^(t)$])
    circle((-0.1, 0.30), radius: 0.14, fill: c-op-fill, stroke: 0.9pt + black)
    content((-0.1, 0.30), text(fill: black, size: 7.5pt)[$times$])
    line((-0.1, 0.44), (-0.1, 0.70), stroke: 1.3pt + black, mark: (end: ">", fill: black))
  }),
  caption: [Step 3: Updating the old cell state $C^(t-1)$ into the new cell state $C^(t)$.]
)

==== Output Gate
The output gate determines which information from the updated cell state should contribute to the new hidden state.
First, a sigmoid activation computes which elements of the cell state should be exposed:
$
o^(t) = sigma(W_o [h^(t-1), x^(t)] + b_o)
$
The hidden state is then obtained by applying the tanh activation to the updated cell state and filtering the result through the output gate:
$
h^(t) = o^(t) dot.o tanh(C^(t))
$
The resulting hidden state represents the information selected for output at the current time step.

// Figure 7: Output Gate Step (Image 7)
#figure(
  cetz.canvas(length: 0.95cm, {
    lstm-single-cell(highlight: "output")
  }),
  caption: [Step 4: The output gate filters the `tanh`-activated cell state to produce $h^(t)$.]
)

#note[The reason for applying the tanh activation to the cell state is to ensure that the hidden state values remain within a bounded range, typically between -1 and 1. This helps stabilize the learning process and prevents the hidden state from growing too large, which could lead to numerical instability during training.]

==== LSTM: Key Concepts
LSTM networks use gates to control the flow of information through the sequence:
1. The forget gate removes irrelevant information from the previous cell state.
2. The input gate determines which new information should be stored.
3. The cell state update selectively combines retained and newly acquired information.
4. The output gate selects which information from the cell state contributes to the hidden state.
An important property of LSTMs is their ability to maintain a relatively uninterrupted gradient flow through the cell state during Backpropagation Through Time (BPTT), helping mitigate the vanishing gradient problem and allowing the network to learn long-term dependencies.

// Figure 8: Uninterrupted Gradient Flow / BPTT (Image 8)
#figure(
  cetz.canvas(length: 0.85cm, {
    import cetz.draw: *

    // Top global BPTT red gradient arrow
    line((7.3, 2.3), (-7.3, 2.3), stroke: 1.5pt + red, mark: (end: ">", fill: red))

    for (idx, step) in ((-4.8, 1), (0, 2), (4.8, 3)) {
      // Cell box
      rect((idx - 1.9, -1.2), (idx + 1.9, 1.2), radius: 0.35, fill: rgb("#a8d5a2"), stroke: 1.1pt + rgb("#3b6e3c"))

      // x_t input
      circle((idx - 1.5, -1.85), radius: 0.38, fill: c-x-fill, stroke: 0.8pt + gray)
      content((idx - 1.5, -1.85), text(size: 8pt)[$x_#step$])
      line((idx - 1.5, -1.57), (idx - 1.5, -0.8), stroke: 1.1pt + black)

      // y_t output
      line((idx + 1.5, -0.8), (idx + 1.5, 1.65), stroke: 1.1pt + black, mark: (end: ">", fill: black))
      circle((idx + 1.5, 2.0), radius: 0.38, fill: c-h-fill, stroke: 0.8pt + gray)
      content((idx + 1.5, 2.0), text(size: 8pt)[$y_#step$])

      // Forward Cell State & Hidden Bus
      line((idx - 2.3, 0.75), (idx + 2.3, 0.75), stroke: 1.1pt + black, mark: (end: ">", fill: black))
      line((idx - 2.3, -0.8), (idx + 2.3, -0.8), stroke: 1.1pt + black, mark: (end: ">", fill: black))

      // Gates
      for (gx, glbl, w) in ((-1.3, $sigma$, 0.22), (-0.7, $sigma$, 0.22), (-0.05, [tanh], 0.32), (0.65, $sigma$, 0.22)) {
        line((idx + gx, -0.8), (idx + gx, -0.45), stroke: 1pt + black)
        rect((idx + gx - w, -0.45), (idx + gx + w, -0.18), fill: rgb("#eee2b5"), stroke: 0.8pt + black)
        content((idx + gx, -0.31), text(size: 6.5pt)[#glbl])
      }

      // Forget op
      line((idx - 1.3, -0.18), (idx - 1.3, 0.62), stroke: 1pt + black, mark: (end: ">", fill: black))
      circle((idx - 1.3, 0.75), radius: 0.13, fill: rgb("#e87a90"), stroke: 0.8pt + black)
      content((idx - 1.3, 0.75), text(size: 6.5pt)[$times$])

      // Input op
      bezier((idx - 0.7, -0.18), (idx - 0.5, 0.25), (idx - 0.7, 0.25), stroke: 1pt + black)
      line((idx - 0.5, 0.25), (idx - 0.18, 0.25), stroke: 1pt + black, mark: (end: ">", fill: black))
      line((idx - 0.05, -0.18), (idx - 0.05, 0.12), stroke: 1pt + black)
      circle((idx - 0.05, 0.25), radius: 0.13, fill: rgb("#e87a90"), stroke: 0.8pt + black)
      content((idx - 0.05, 0.25), text(size: 6.5pt)[$times$])
      line((idx - 0.05, 0.38), (idx - 0.05, 0.62), stroke: 1pt + black, mark: (end: ">", fill: black))
      circle((idx - 0.05, 0.75), radius: 0.13, fill: rgb("#e87a90"), stroke: 0.8pt + black)
      content((idx - 0.05, 0.75), text(size: 6.5pt)[$+$])

      // Output op
      bezier((idx + 0.65, -0.18), (idx + 0.85, 0.25), (idx + 0.65, 0.25), stroke: 1pt + black)
      line((idx + 0.85, 0.25), (idx + 1.12, 0.25), stroke: 1pt + black, mark: (end: ">", fill: black))
      line((idx + 1.25, 0.75), (idx + 1.25, 0.60), stroke: 1pt + black)
      rect((idx + 0.92, 0.40), (idx + 1.58, 0.60), radius: 0.08, fill: rgb("#d96b82"), stroke: 0.8pt + black)
      content((idx + 1.25, 0.50), text(size: 6pt)[tanh])
      circle((idx + 1.25, 0.25), radius: 0.13, fill: rgb("#e87a90"), stroke: 0.8pt + black)
      content((idx + 1.25, 0.25), text(size: 6.5pt)[$times$])
      line((idx + 1.25, 0.12), (idx + 1.25, -0.8), stroke: 1pt + black)

      // Red backward gradient arrows along the cell state highway
      line((idx + 1.1, 0.92), (idx + 0.15, 0.92), stroke: 1.2pt + red, mark: (end: ">", fill: red))
      line((idx - 0.25, 0.92), (idx - 1.1, 0.92), stroke: 1.2pt + red, mark: (end: ">", fill: red))
      line((idx - 1.5, 0.58), (idx - 2.4, 0.58), stroke: 1.2pt + red, mark: (end: ">", fill: red))
    }

    // Cell state labels
    content((-7.3, 0.95), text(size: 8.5pt)[$C_0$])
    content((-2.4, 0.95), text(size: 8.5pt)[$C_1$])
    content((2.4, 0.95), text(size: 8.5pt)[$C_2$])
    content((7.3, 0.95), text(size: 8.5pt)[$C_3$])
  }),
  caption: [Uninterrupted gradient flow (red arrows) along the cell state highway during Backpropagation Through Time (BPTT).]
)

#let gru-single-cell(highlight: "none") = {
  import cetz.draw: *

  let is-active(part) = highlight == "all" or highlight == part
  let st(part) = if is-active(part) { black } else { c-faded }
  let lw(part) = if is-active(part) { 1.35pt } else { 0.95pt }
  let f-layer(part) = if is-active(part) { c-layer-fill } else { rgb("#e5f2d6") }
  let f-op(part) = if is-active(part) { c-op-fill } else { rgb("#e5f2d6") }

  // Contenitore principale della cella GRU
  rect((-2.35, -1.45), (2.35, 1.45), radius: 0.35, fill: c-box-fill, stroke: 1.2pt + c-box-stroke)

  // =========================================================================
  // 1. HIGHWAY SUPERIORE DELLO STATO NASCOSTO h^(t-1) -> h^(t) (y = 1.20)
  // =========================================================================
  line((-2.95, 1.20), (2.95, 1.20), stroke: lw("highway") + st("highway"), mark: (end: ">", fill: st("highway")))
  content((-3.3, 1.2), text(fill: st("highway"), size: 9pt)[$h^(t-1)$])
  content((3.1, 1.2), text(fill: st("highway"), size: 9pt)[$h^(t)$])

  // Ramo di uscita verso l'alto h^(t)
  bezier((2.00, 1.20), (2.20, 1.40), (2.20, 1.20), stroke: lw("update") + st("update"))
  line((2.20, 1.40), (2.20, 1.85), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
  content((1.95, 1.78), text(fill: st("update"), size: 9pt)[$h^(t)$])

  // =========================================================================
  // 2. INGRESSO x^(t) E DIRAMAZIONI DI h^(t-1)
  // =========================================================================
  // x^(t) dal basso (x = -1.95)
  line((-1.95, -1.85), (-1.95, -0.80), stroke: lw("bus") + st("bus"))
  content((-2.20, -1.75), text(fill: st("bus"), size: 9pt)[$x^(t)$])

  // Ramo A di h^(t-1) che scende al bus dei gate (x = -1.95)
  bezier((-2.30, 1.20), (-1.95, 0.85), (-1.95, 1.20), stroke: lw("bus") + st("bus"))
  line((-1.95, 0.85), (-1.95, -0.45), stroke: lw("bus") + st("bus"))
  bezier((-1.95, -0.45), (-1.75, -0.65), (-1.95, -0.65), stroke: lw("bus") + st("bus"))

  // x^(t) si unisce al bus superiore dei gate (y = -0.65)
  bezier((-1.95, -0.85), (-1.75, -0.65), (-1.95, -0.65), stroke: lw("bus") + st("bus"))
  line((-1.75, -0.65), (0.35, -0.65), stroke: lw("bus") + st("bus"))

  // Ramo B di h^(t-1) che scende al moltiplicatore del reset gate (x = -1.35)
  bezier((-1.70, 1.20), (-1.35, 0.85), (-1.35, 1.20), stroke: lw("reset") + st("reset"))
  line((-1.35, 0.85), (-1.35, 0.34), stroke: lw("reset") + st("reset"))

  // =========================================================================
  // 3. RESET GATE r^(t) (x = -0.60)
  // =========================================================================
  line((-0.60, -0.65), (-0.60, -0.45), stroke: lw("reset") + st("reset"))
  rect((-0.87, -0.45), (-0.33, -0.15), fill: f-layer("reset"), stroke: 0.9pt + st("reset"))
  content((-0.60, -0.30), text(fill: st("reset"), size: 8.5pt)[$sigma$])

  // Freccia r^(t) dal gate sigma al moltiplicatore (-1.35, 0.20)
  line((-0.60, -0.15), (-0.60, 0.02), stroke: lw("reset") + st("reset"))
  bezier((-0.60, 0.02), (-0.78, 0.20), (-0.60, 0.20), stroke: lw("reset") + st("reset"))
  line((-0.78, 0.20), (-1.17, 0.20), stroke: lw("reset") + st("reset"), mark: (end: ">", fill: st("reset")))
  content((-0.82, 0.02), text(fill: st("reset"), size: 8.5pt)[$r^(t)$])

  // Moltiplicazione pointwise r^(t) * h^(t-1)
  circle((-1.35, 0.20), radius: 0.14, fill: f-op("reset"), stroke: 0.9pt + st("reset"))
  content((-1.35, 0.20), text(fill: st("reset"), size: 7.5pt)[$times$])

  // =========================================================================
  // 4. BUS INFERIORE PER IL CANDIDATO h_tilde (y = -1.05)
  // =========================================================================
  // Uscita di (r^(t) * h^(t-1)) scende al bus inferiore
  line((-1.35, 0.06), (-1.35, -0.85), stroke: lw("candidate") + st("candidate"))
  bezier((-1.35, -0.85), (-1.15, -1.05), (-1.35, -1.05), stroke: lw("candidate") + st("candidate"))

  // x^(t) si unisce al bus inferiore
  bezier((-1.95, -1.25), (-1.75, -1.05), (-1.95, -1.05), stroke: lw("candidate") + st("candidate"))
  line((-1.75, -1.05), (1.35, -1.05), stroke: lw("candidate") + st("candidate"))

  // =========================================================================
  // 5. UPDATE GATE z^(t) (x = 0.35)
  // =========================================================================
  line((0.35, -0.65), (0.35, -0.45), stroke: lw("update") + st("update"))
  rect((0.08, -0.45), (0.62, -0.15), fill: f-layer("update"), stroke: 0.9pt + st("update"))
  content((0.35, -0.30), text(fill: st("update"), size: 8.5pt)[$sigma$])
  content((0.12, 0.02), text(fill: st("update"), size: 8.5pt)[$z^(t)$])

  // Ramo 1 di z^(t): sale dritto attraverso (1-) fino al moltiplicatore superiore
  line((0.35, 0.0), (0.35, 1.1), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
  line((0.35, -0.15), (0.35, 0.32), stroke: lw("update") + st("update"))
  circle((0.35, 0.46), radius: (0.25, 0.14), fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((0.35, 0.46), text(fill: st("update"), size: 7pt)[*1-*])


  // Moltiplicatore superiore: (1 - z^(t)) * h^(t-1)
  circle((0.35, 1.20), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((0.35, 1.20), text(fill: st("update"), size: 7.5pt)[$times$])

  // Ramo 2 di z^(t): curva a destra verso il moltiplicatore del candidato
  bezier((0.35, 0.02), (0.55, 0.20), (0.35, 0.20), stroke: lw("update") + st("update"))
  line((0.55, 0.20), (1.37, 0.20), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))

  // =========================================================================
  // 6. CANDIDATE HIDDEN STATE h_tilde (x = 1.55)
  // =========================================================================
  bezier((1.35, -1.05), (1.55, -0.85), (1.55, -1.05), stroke: lw("candidate") + st("candidate"))
  line((1.55, -0.85), (1.55, -0.45), stroke: lw("candidate") + st("candidate"))
  rect((1.20, -0.45), (1.90, -0.15), fill: f-layer("candidate"), stroke: 0.9pt + st("candidate"))
  content((1.55, -0.30), text(size: 7.5pt, fill: st("candidate"))[tanh])
  line((1.55, -0.15), (1.55, 0.06), stroke: lw("candidate") + st("candidate"))
  content((1.90, 0.23), text(fill: st("candidate"), size: 8.5pt)[$tilde(h)^(t)$])

  // Moltiplicatore: z^(t) * h_tilde
    line((1.55, 0.0), (1.55, 1.1), stroke: lw("update") + st("update"), mark: (end: ">", fill: st("update")))
  circle((1.55, 0.20), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((1.55, 0.20), text(fill: st("update"), size: 7.5pt)[$times$])


  // Somma finale sulla highway
  circle((1.55, 1.20), radius: 0.14, fill: f-op("update"), stroke: 0.9pt + st("update"))
  content((1.55, 1.20), text(fill: st("update"), size: 7.5pt)[$+$])
}

// =========================================================================
// SEZIONE GRU COMPLETA
// =========================================================================

=== Gated Recurrent Unit (GRU)

The Gated Recurrent Unit (GRU) is an alternative recurrent architecture to LSTM that uses fewer gates to control the flow of information through the network.

Unlike LSTM, GRU combines the forget and input gates into a single *update gate* and eliminates the separate cell state vector $C^(t)$. Consequently, the hidden state $h^(t)$ itself is responsible for both maintaining long-term memory and exposing the output representation at each time step.

The main characteristics of GRUs are:
- They combine the forget and input gates into an *update gate* $z^(t)$.
- They use a *reset gate* $r^(t)$ to control how much information from the previous hidden state contributes to the candidate state.
- They eliminate the separate cell state vector used by LSTMs, merging $C^(t)$ and $h^(t)$ into a single state vector.
- They generally have fewer parameters than LSTMs (three weight matrices per state instead of four) and can therefore train faster.

// Figura 1: Architettura GRU completa ed equazioni
#figure(
  cetz.canvas(length: 0.95cm, {
    import cetz.draw: *
    gru-single-cell(highlight: "all")
  }),
  caption: [Internal structure of a Gated Recurrent Unit (GRU) cell and its governing equations.]
)

==== GRU: Reset Gate and Candidate Hidden State

The *reset gate* determines how much information from the previous hidden state $h^(t-1)$ should be considered when computing the new candidate hidden state.

First, the previous hidden state $h^(t-1)$ and the current input $x^(t)$ are concatenated and passed through a linear layer with a sigmoid activation:
$
r^(t) = sigma(W_r [h^(t-1), x^(t)] + b_r)
$

The resulting vector $r^(t) in (0, 1)^d$ scales $h^(t-1)$ element-wise before computing the candidate hidden state $tilde(h)^(t)$ via a hyperbolic tangent activation:
$
tilde(h)^(t) = tanh(W_h [r^(t) dot.o h^(t-1), x^(t)] + b_h)
$

By controlling the contribution of the previous hidden state, the reset gate allows the network to drop irrelevant historical context when processing the current input:
- If $r^(t) approx 0$, the previous hidden state is suppressed, forcing the candidate state $tilde(h)^(t)$ to depend almost exclusively on the current input $x^(t)$ (effectively resetting the memory).
- If $r^(t) approx 1$, the entire previous hidden state is preserved and combined with $x^(t)$, behaving like a standard RNN update.

// Figura 2: Step 1 - Reset Gate e Stato Candidato
#figure(
  cetz.canvas(length: 0.95cm, {
    import cetz.draw: *
    gru-single-cell(highlight: "reset")

    // Evidenzia anche il ramo candidato tanh
    line((-1.35, 0.06), (-1.35, -0.85), stroke: 1.35pt + black)
    bezier((-1.35, -0.85), (-1.15, -1.05), (-1.35, -1.05), stroke: 1.35pt + black)
    bezier((-1.95, -1.25), (-1.75, -1.05), (-1.95, -1.05), stroke: 1.35pt + black)
    line((-1.75, -1.05), (1.35, -1.05), stroke: 1.35pt + black)
    bezier((1.35, -1.05), (1.55, -0.85), (1.55, -1.05), stroke: 1.35pt + black)
    line((1.55, -0.85), (1.55, -0.45), stroke: 1.35pt + black)
    rect((1.20, -0.45), (1.90, -0.15), fill: c-layer-fill, stroke: 0.9pt + black)
    content((1.55, -0.30), text(size: 7.5pt)[tanh])
    line((1.55, -0.15), (1.55, 0.06), stroke: 1.35pt + black)
    content((1.90, 0.23), text(size: 8.5pt)[$tilde(h)^(t)$])
  }),
  caption: [Step 1: The reset gate $r^(t)$ filters $h^(t-1)$ to compute the candidate hidden state $tilde(h)^(t)$.]
)

==== GRU: Update Gate and Hidden State Interpolation

The *update gate* combines the functions of the forget and input gates found in LSTMs into a single gating mechanism:

$
z^(t) = sigma(W_z [h^(t-1), x^(t)] + b_z)
$

Unlike an LSTM—where the forget gate $f^(t)$ and input gate $i^(t)$ operate independently—a GRU couples them through a *convex combination* to compute the final hidden state:

$
h^(t) =
(1 - z^(t)) dot.o h^(t-1)
+ z^(t) dot.o tilde(h)^(t)
$

#definition[Convex Combination][
A *convex combination* of two vectors $a$ and $b$ is a weighted sum:

$
c = (1 - lambda) a + lambda b
$

where $lambda in [0,1]$ is the weighting coefficient. Since both weights are non-negative and sum to one, the resulting vector interpolates between the two input vectors:
- If $lambda = 0$, then $c = a$.
- If $lambda = 1$, then $c = b$.
- If $0 < lambda < 1$, then $c$ is a weighted combination of both.
]
In a GRU, the update gate $z^(t)$ acts as this weighting coefficient, determining the balance between memory retention and the incorporation of new information:
- When $z^(t) approx 0$, $(1 - z^(t)) approx 1$, so the previous hidden state $h^(t-1)$ is copied forward almost unchanged ($h^(t) approx h^(t-1)$), allowing information and gradients to propagate across many time steps with reduced decay.
- When $z^(t) approx 1$, the old state is largely replaced by the new candidate state ($h^(t) approx tilde(h)^(t)$).
- Intermediate values allow the GRU to combine past information with newly computed information.

Since $z^(t)$ is a vector, this weighting is performed element-wise, allowing different components of the hidden state to retain or update information independently.

// Figura 3: Step 2 - Update Gate e Interpolazione
#figure(
  cetz.canvas(length: 0.95cm, {
    import cetz.draw: *
    gru-single-cell(highlight: "update")

    // Evidenzia il flusso diretto superiore da h^(t-1)
    line((-2.95, 1.20), (2.95, 1.20), stroke: 1.35pt + black, mark: (end: ">", fill: black))
    content((-3.3, 1.2), text(size: 9pt)[$h^(t-1)$])
    circle((0.35, 1.20), radius: 0.14, fill: c-op-fill, stroke: 0.9pt + black)
    content((0.35, 1.20), text(size: 7.5pt)[$times$])
    circle((1.55, 1.20), radius: 0.14, fill: c-op-fill, stroke: 0.9pt + black)
    content((1.55, 1.20), text(size: 7.5pt)[$+$])
  }),
  caption: [Step 2: The update gate $z^(t)$ interpolates between the previous state $h^(t-1)$ and the candidate state $tilde(h)^(t)$.]
)

==== GRU: Key Concepts and Comparison with LSTM

GRUs simplify the LSTM architecture while preserving the ability to capture long-term dependencies and mitigate the vanishing gradient problem via additive state updates along the upper highway.

#figure(
  table(
    columns: (auto, auto, auto),
    inset: 7pt,
    align: left,
    stroke: none,
    fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { none },
    table.hline(stroke: 0.1em + palettes.light.def),
    [*Feature*], [*LSTM*], [*GRU*],    
    table.hline(stroke: 0.1em + palettes.light.def),
    [*State vectors*], [Two: Cell state $C^(t)$ and hidden state $h^(t)$], [One: Hidden state $h^(t)$ only],
    [*Gates*], [Three: Forget ($f^(t)$), Input ($i^(t)$), Output ($o^(t)$)], [Two: Reset ($r^(t)$), Update ($z^(t)$)],
    [*Memory update*], [Independent forget and input gates ($f^(t) dot.o C^(t-1) + i^(t) dot.o tilde(C)^(t)$)], [Coupled convex interpolation ($(1 - z^(t)) dot.o h^(t-1) + z^(t) dot.o tilde(h)^(t)$)],
    [*Output exposure*], [Controlled separately by the output gate $o^(t)$], [Full state $h^(t)$ is exposed directly],
    [*Parameter count*], [Higher ($4 times (d_h^2 + d_h d_x + d_h)$)], [Lower (~25% fewer: $3 times (d_h^2 + d_h d_x + d_h)$)],
    table.hline(stroke: 0.1em + palettes.light.def)
  ),
  caption: [Structural comparison between LSTM and GRU architectures.]
)

Their main advantages include:
- Fewer gates and parameters compared to LSTMs, reducing memory footprint and overfitting risk on smaller datasets.
- No separate cell state, since long-term and short-term information are maintained directly in $h^(t)$.
- Faster per-epoch training due to fewer matrix multiplications.

Despite these differences, neither architecture is universally superior. GRUs often perform comparably to LSTMs while training faster, whereas LSTMs can excel on tasks requiring complex, unbounded counting or separate internal memory shielding via the output gate.

// Color palette for RNN/LSTM application architectures
#let arch-bg = rgb("#f2f2f2")
#let arch-in-fill = rgb("#f4cccc")
#let arch-in-stroke = rgb("#a64d4d")
#let arch-hid-fill = rgb("#d9ead3")
#let arch-hid-stroke = rgb("#558b2f")
#let arch-out-fill = rgb("#c9daf8")
#let arch-out-stroke = rgb("#3c78d8")

#let arch-rec-stroke = rgb("#38761d")
#let arch-in-arrow = rgb("#a64d4d")
#let arch-out-arrow = rgb("#3c78d8")

// Helper to draw a single recurrent architecture
#let draw-arch-block(
  x-offset,
  title,
  n-steps,
  inputs,
  outputs,
  caption-text: none,
  scale-x: 1.0,
  step-spacing: 0.52,
  io-offset: 1.12,
  input-labels: none,
  output-labels: none,
) = {
  import cetz.draw: *

  let step-w = step-spacing * scale-x
  let box-w = 0.30 * scale-x
  let box-h = 0.56

  let total-w = (n-steps - 1) * step-w + box-w + 0.44 * scale-x
  let x-start = x-offset - ((n-steps - 1) * step-w) / 2

  // Background container
  rect(
    (x-offset - total-w / 1.5, -1.85),
    (x-offset + total-w / 1.5, 1.95),
    radius: 0.18,
    fill: arch-bg,
    stroke: none,
  )

  // Architecture title
  content(
    (x-offset, 1.65),
    align(center, text(size: 7.8pt, weight: "medium")[#title]),
  )

  // Recurrent time steps
  for i in range(n-steps) {
    let cx = x-start + i * step-w

    // Hidden state block
    rect(
      (cx - box-w / 2, -box-h / 2),
      (cx + box-w / 2, box-h / 2),
      radius: 0.04,
      fill: arch-hid-fill,
      stroke: 0.8pt + arch-hid-stroke,
    )
    content(
      (cx, 0),
      text(size: 6.5pt)[$h^(#(i + 1))$],
    )

    // Recurrent connection
    if i < n-steps - 1 {
      let next-cx = x-start + (i + 1) * step-w

      line(
        (cx + box-w / 2, 0),
        (next-cx - box-w / 2, 0),
        stroke: 0.9pt + arch-rec-stroke,
        mark: (end: ">", size: 0.09, fill: arch-rec-stroke),
      )
    }

    // Input block
    if i in inputs {
      rect(
        (cx - box-w / 2, -io-offset),
        (cx + box-w / 2, -io-offset + box-h),
        radius: 0.04,
        fill: arch-in-fill,
        stroke: 0.8pt + arch-in-stroke,
      )

      line(
        (cx, -io-offset + box-h),
        (cx, -box-h / 2),
        stroke: 0.9pt + arch-in-arrow,
        mark: (end: ">", size: 0.09, fill: arch-in-arrow),
      )
    }

    // Output block
    if i in outputs {
      rect(
        (cx - box-w / 2, io-offset - box-h),
        (cx + box-w / 2, io-offset),
        radius: 0.04,
        fill: arch-out-fill,
        stroke: 0.8pt + arch-out-stroke,
      )

      line(
        (cx, box-h / 2),
        (cx, io-offset - box-h),
        stroke: 0.9pt + arch-out-arrow,
        mark: (end: ">", size: 0.09, fill: arch-out-arrow),
      )
    }
  }

  // Optional caption below the architecture
  if caption-text != none {
    content(
      (x-offset, -1.58),
      align(center, text(size: 7.2pt)[#caption-text]),
    )
  }

  // Optional sequence labels, anchored to the input and output blocks.
  if input-labels != none {
    for i in range(n-steps) {
      if i in inputs and i < input-labels.len() {
        let cx = x-start + i * step-w
        content(
          (cx, -1.42),
          text(size: 7.5pt)[#input-labels.at(i)],
        )
      }
    }
  }

  if output-labels != none {
    for i in range(n-steps) {
      if i in outputs and i < output-labels.len() {
        let cx = x-start + i * step-w
        content(
          (cx, 1.32),
          text(size: 7.5pt)[#output-labels.at(i)],
        )
      }
    }
  }
}

== Summary of Recurrent Application Architectures

Recurrent neural networks (RNNs), including LSTMs and GRUs, maintain an internal hidden state that carries information across consecutive time steps. This allows them to process sequential data and support different input-output configurations.

Depending on how input sequences are provided and output sequences are generated, recurrent architectures can be organized into four main paradigms:

- *One-to-Many:* A single input is used to generate a sequence of outputs.
- *Many-to-One:* An entire input sequence is mapped to a single output.
- *Many-to-Many (Delayed):* An input sequence is encoded before a separate output sequence is generated.
- *Many-to-Many (Synchronized):* An output is generated at every input time step.

#figure(
  cetz.canvas(length: 1.05cm, {
    import cetz.draw: *

    // One-to-many
    group({
      set-origin((-3.7, 2.1))
      draw-arch-block(
        0,
        "one → many",
        4,
        (0,),
        (1, 2, 3),
        caption-text: [Image captioning],
        scale-x: 1.6,
        step-spacing: 0.62,
        io-offset: 1.17,
        input-labels: ([$x$], none, none, none),
        output-labels: (none, [$y^(1)$], [$y^(2)$], [$y^(3)$]),
      )
    })

    // Many-to-one
    group({
      set-origin((3.7, 2.1))
      draw-arch-block(
        0,
        "many → one",
        3,
        (0, 1, 2),
        (2,),
        caption-text: [Sequence classification],
        scale-x: 1.6,
        step-spacing: 0.62,
        io-offset: 1.17,
        input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
        output-labels: (none, none, [$y$]),
      )
    })

    // Delayed many-to-many
    group({
      set-origin((-3.7, -2.1))
      draw-arch-block(
        0,
        "many → many (delayed)",
        6,
        (0, 1, 2),
        (3, 4, 5),
        caption-text: [Machine translation],
        scale-x: 1.6,
        step-spacing: 0.62,
        io-offset: 1.17,
        input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
        output-labels: (none, none, none, [$y^(1)$], [$y^(2)$], [$y^(3)$]),
      )
      line(
        (0, -0.95),
        (0, 0.95),
        stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"),
      )
    })

    // Synchronized many-to-many
    group({
      set-origin((3.7, -2.1))
      draw-arch-block(
        0,
        "many → many (synchronized)",
        3,
        (0, 1, 2),
        (0, 1, 2),
        caption-text: [Sequence labeling],
        scale-x: 1.6,
        step-spacing: 0.62,
        io-offset: 1.17,
        input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
        output-labels: ([$y^(1)$], [$y^(2)$], [$y^(3)$]),
      )
    })
  }),
  caption: [Input-output patterns in recurrent networks. Red: inputs; green: hidden states; blue: outputs. In the delayed architecture, the dashed line separates encoding from decoding.],
)

=== One-to-Many Architecture

In a *one-to-many* configuration, the network receives a single input vector and uses it to generate a variable-length output sequence:

$
x arrow.r (y^(1), y^(2), dots, y^(T_y))
$

The input provides the initial context for the recurrent network, while the hidden state is updated at each subsequent time step to generate the output sequence.

In practice, the input can be used to initialize the decoder's hidden state or be provided as its first input. Subsequent outputs are typically generated autoregressively, meaning that previously generated outputs are used to produce the next ones.

#figure(
  cetz.canvas(length: 1.4cm, {
    import cetz.draw: *

    draw-arch-block(
      0,
      "one to many",
      4,
      (0,),
      (1, 2, 3),
      scale-x: 1.25,
      input-labels: ([$x$],),
      output-labels: (none, [$y^(1)$], [$y^(2)$], [$y^(3)$]),
    )
  }),
  caption: [One-to-many architecture: a single input conditions the generation of an output sequence.],
)

*Common Usages:*
- *Image Captioning:* Mapping a static image representation into a natural-language description.
- *Music Generation:* Generating a sequence of musical notes conditioned on an initial input, such as a genre or style representation.
- *Text Generation:* Producing a sequence of words from an initial prompt or context representation.

#example[
  *Image Captioning:*

  A Convolutional Neural Network (CNN) extracts a feature vector $x$ from an input photograph. An LSTM decoder uses this representation as its initial context and generates a caption one word at a time:

  $
  x arrow.r ["A", "brown", "dog", "leaps", "to", "catch", "a", "red", "frisbee", "<EOS>"]
  $

  Each generated token contributes to the context used to predict the next token, until the end-of-sequence token is produced.
]

=== Many-to-One Architecture

In a *many-to-one* configuration, the network processes an entire input sequence:

$
(x^(1), x^(2), dots, x^(T_x)) arrow.r y
$

At each time step, the recurrent cell receives a new input and updates its hidden state. After processing the final input $x^(T_x)$, the resulting hidden state $h^(T_x)$ summarizes the information accumulated throughout the sequence and is used to produce a single output prediction:

$
y = g(V h^(T_x))
$

#figure(
  cetz.canvas(length: 1.4cm, {
    import cetz.draw: *

    draw-arch-block(
      0,
      "many to one",
      3,
      (0, 1, 2),
      (2,),
      scale-x: 1.25,
      input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
      output-labels: (none, none, [$y$]),
    )
  }),
  caption: [Many-to-one architecture: an entire input sequence is mapped to a single prediction.],
)

*Common Usages:*
- *Text and Sentiment Classification:* Classifying an entire document or sentence according to its overall meaning or sentiment.
- *Video Activity Recognition:* Identifying the activity represented by a sequence of video frames.
- *Time-Series Classification:* Predicting a class or detecting an anomaly from a sequence of historical measurements.

#example[
  *Sentiment Analysis:*

  Given a movie review represented as a sequence of word embeddings, an LSTM processes each word and updates its hidden state. The final hidden state is passed to a classifier:

  $
  ["The", "plot", "was", "thrilling", "and", "unpredictable"]
  arrow.r
  h^(T)
  arrow.r
  y = 0.96
  $

  The predicted probability indicates a *positive* sentiment.
]

=== Many-to-Many (Delayed / Encoder-Decoder) Architecture

In a *delayed many-to-many* configuration, an input sequence is first processed by an encoder, which produces a context representation used by a decoder to generate the target sequence.

The input and output sequences can have different lengths and do not need to be aligned one-to-one:

$
(x^(1), dots, x^(T_x))
arrow.r
(y^(1), dots, y^(T_y))
$

The architecture consists of two main stages:

- *Encoder:* Processes the entire input sequence and compresses its relevant information into a context representation, typically the final hidden state.
- *Decoder:* Uses this representation to generate the output sequence step by step, often in an autoregressive manner.

The decoder can therefore begin generating outputs only after the encoder has processed the input sequence.

#figure(
  cetz.canvas(length: 1.4cm, {
    import cetz.draw: *

    draw-arch-block(
      0,
      "many to many (delayed)",
      6,
      (0, 1, 2),
      (3, 4, 5),
      scale-x: 1.15,
      input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
      output-labels: (none, none, none, [$y^(1)$], [$y^(2)$], [$y^(3)$]),
    )

    // Encoder-decoder boundary
    line(
      (0, -1.85),
      (0, 1.95),
      stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"),
    )

    // Stage labels
    content(
      (-0.897, 0.5),
      text(size: 6.5pt, fill: arch-hid-stroke)[Encoder],
    )
    content(
      (0.897, 1.5),
      text(size: 6.5pt, fill: arch-out-stroke)[Decoder],
    )
  }),
  caption: [Delayed many-to-many architecture: the encoder processes the input sequence before the decoder generates the output sequence.],
)

*Common Usages:*
- *Machine Translation:* Translating a sentence from one language into another, where word order and sentence length may differ.
- *Video Captioning:* Encoding a sequence of video frames and generating a textual description.
- *Text Summarization:* Encoding a long document and generating a shorter summary.
- *Question Answering:* Encoding a question and its context before generating an answer.

#example[
  *Neural Machine Translation:*

  An encoder processes the complete English sentence and generates a context representation. A decoder then generates the corresponding Italian translation:

  $
  ["I", "am", "hungry"]
  arrow.r
  ["Ho", "fame", "<EOS>"]
  $

  The input and output sequences have different lengths and their words do not necessarily correspond position by position.
]

=== Many-to-Many (Synchronized) Architecture

In a *synchronized many-to-many* configuration, the network produces an output at every time step, processing the input sequence and generating the corresponding output sequence:

$
(x^(1), x^(2), dots, x^(T))
arrow.r
(y^(1), y^(2), dots, y^(T))
$

Each output $y^(t)$ is generated from the hidden state $h^(t)$ computed after processing the corresponding input $x^(t)$:

$
y^(t) = g(V h^(t))
$

Consequently, the input and output sequences have the same number of time steps and are temporally aligned.

#figure(
  cetz.canvas(length: 1.4cm, {
    import cetz.draw: *

    draw-arch-block(
      0,
      "many to many (synchronized)",
      3,
      (0, 1, 2),
      (0, 1, 2),
      scale-x: 1.25,
      input-labels: ([$x^(1)$], [$x^(2)$], [$x^(3)$]),
      output-labels: ([$y^(1)$], [$y^(2)$], [$y^(3)$]),
    )
  }),
  caption: [Synchronized many-to-many architecture: one output is generated at every input time step.],
)

*Common Usages:*
- *Sequence Labeling:* Assigning a label to every token in a sentence, such as in Named Entity Recognition (NER) and Part-of-Speech (POS) tagging.
- *Language Modeling:* Predicting the next token at each position in a text sequence.
- *Frame-by-Frame Classification:* Assigning a class label to each frame of a video.
- *Time-Series Prediction:* Predicting a future value at each time step based on the observed sequence.

#example[
  *Language Modeling and Named Entity Recognition:*

  - *Language Modeling:* At each time step, the model predicts the next token based on the current and previous tokens. The target sequence is therefore shifted by one position:

    $
    ["Deep", "learning", "models"]
    arrow.r
    ["learning", "models", "<EOS>"]
    $

  - *Named Entity Recognition:* Each word in a sentence receives a corresponding entity label at the same position:

    $
    ["Marie", "Curie", "worked", "in", "Paris"]
    arrow.r
    ["B-PER", "I-PER", "O", "O", "B-LOC"]
    $
]

#note[
  *Architectural distinction:*

  One-to-many, many-to-one, and many-to-many describe how input and output sequences are organized around a recurrent network. They are not different recurrent cell architectures: the same RNN, LSTM, or GRU can be used in different configurations depending on the task.

  The main distinction lies in when inputs are provided and when outputs are generated.
]