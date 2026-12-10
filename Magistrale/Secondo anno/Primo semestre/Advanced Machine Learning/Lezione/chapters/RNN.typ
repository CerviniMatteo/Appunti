#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": *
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
  image("../images/6/3.png", width: 70%)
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
  image("../images/6/4.png", width: 70%)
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

This architecture is particularly suitable for tasks where the entire sequence must be considered before making a prediction, such as video classification or sequence classification.