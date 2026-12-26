#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3": *

// Shared palette for all diagrams (matching the Encoder–Decoder document)
#let col-purple      = rgb("#6B3FA0")
#let col-purple-mid  = rgb("#9B72CF")
#let col-purple-pale = rgb("#EFE9F7")
#let col-green       = rgb("#2D6A4F")
#let col-green-mid   = rgb("#52B788")
#let col-green-pale  = rgb("#E8F5EE")
#let col-dark        = rgb("#1B4332")
#let col-accent      = rgb("#D65A31")
#let col-amber       = rgb("#D97706")
#let col-slate       = rgb("#334155")
#let col-gray-light  = rgb("#F1F5F9")
#let col-teal        = rgb("#0F766E")
#let col-teal-pale   = rgb("#CCFBF1")

= Transformers

Transformers are a type of neural network architecture that have gained significant attention in recent years, particularly in the field of natural language processing (NLP).

The network input is a series of *high-dimensional embeddings* representing words or word fragments.

Language datasets share some of the characteristics of image data:
+ The number of input variables can be very large.
+ The statistics are similar at every position (no need to re-learn the meaning of the word dog at every possible position in a body of text).
+ Language datasets have the complication that input sequences are of variable length, and unlike images, there is no easy way to resize them.

Consider the following passage:

#quote(block: true)[
  "The restaurant refused to serve me a ham sandwich because *it* only cooks vegetarian food. In the end, they just gave me two slices of bread. Their ambiance was just as good as the food and service."
]

The goal is to design a neural network that processes this text into a representation suitable for downstream tasks—for example, classifying the review as positive or negative, or answering questions such as *"Does the restaurant serve steak?"*

#figure(
  canvas({
    import draw: *

    // Tokens
    let tokens = (
      (0.0, 1.5, [The], col-gray-light, col-slate),
      (1.6, 3.8, [*restaurant*], col-purple-pale, col-purple),
      (3.9, 5.7, [refused ...], col-gray-light, col-slate),
      (5.8, 8.6, [ham sandwich], rgb("#FEF3C7"), col-amber),
      (8.7, 10.3, [because], col-gray-light, col-slate),
      (10.4, 11.4, [*it*], col-accent, white),
      (11.5, 13.7, [only cooks ...], col-gray-light, col-slate),
    )

    for t in tokens {
      rect((t.at(0), 0), (t.at(1), 0.75), radius: 0.1, fill: t.at(3), stroke: (paint: col-slate, thickness: 0.7pt))
      content(((t.at(0) + t.at(1)) / 2, 0.375), text(size: 7.8pt, fill: t.at(4))[#t.at(2)])
    }

    // Strong attention arc: "it" -> "restaurant"
    bezier((10.9, 0.8), (2.7, 0.8), (8.5, 2.3), (5.0, 2.3),
      stroke: (paint: col-purple, thickness: 1.8pt), mark: (end: ">", fill: col-purple))
    content((6.8, 2.15), text(size: 7.5pt, weight: "bold", fill: col-purple)[High attention weight (correct coreference)])

    // Weak attention arc: "it" -> "ham sandwich"
    bezier((10.9, 0.8), (7.2, 0.8), (9.8, 1.45), (8.2, 1.45),
      stroke: (paint: col-amber, thickness: 0.9pt, dash: "dashed"), mark: (end: ">", fill: col-amber))
    content((9.1, 1.38), text(size: 6.5pt, fill: col-amber)[Low attention])
  }),
  caption: [Self-attention resolves linguistic ambiguity by dynamically linking the pronoun *"it"* to *"restaurant"* rather than *"ham sandwich"*.]
)

#remark[From this example, we can make three key observations that motivate architectures beyond standard fully connected networks:

+ *Very large input size:* Assuming a $1024$-dimensional embedding, a $37$-word passage yields an input length of $37 times 1024 = 37888$. Realistic texts can contain hundreds or thousands of words, making fully connected neural networks impractical.
+ *Variable input length:* In NLP problems, each input has a different length, so it is not even clear how to apply a standard fully connected network. This suggests that the network should *share parameters across words at different input positions* (much like CNNs share parameters across spatial positions in images).
+ *Ambiguity of language:* From syntax alone, it is unclear that the pronoun *"it"* refers to *"the restaurant"* rather than *"the ham sandwich"*. To truly understand the text, the model must be able to connect the word *"it"* directly to the word *"restaurant"* across the sentence.
]

== Dot-Product Self-Attention

To effectively process text, a model must satisfy two key requirements:
+ Use *parameter sharing* to cope with long input passages of differing lengths.
+ Contain *connections between word representations* that depend on the words themselves.

The *Transformer* achieves both properties through *dot-product self-attention*.

While a standard neural network layer $f[bold(x)]$ takes a single $D times 1$ input vector $bold(x)$ and applies a linear transformation followed by a non-linear activation function $a[dot]$:

$ f[bold(x)] = a[bold(W) bold(x) + bold(b)] $

where $bold(b)$ contains the biases and $bold(W)$ contains the weights, a self-attention block works on an entire *sequence* of inputs at once.

#definition[Self-Attention Block][
A *self-attention block* $"sa"[dot]$ takes $N$ inputs $bold(x)_1, dots, bold(x)_N$, each of dimension $D times 1$, and returns $N$ output vectors $"sa"[bold(x)_1], dots, "sa"[bold(x)_N]$ of the same size $D times 1$.

In NLP, each input $bold(x)_n$ represents a word (or word fragment/token) embedding.
]

#definition[Attention Weight][
The scalar $a[bold(x)_m, bold(x)_n]$ is the *attention weight* that quantifies how much the $n$-th output $"sa"[bold(x)_n]$ attends to the $m$-th input $bold(x)_m$. For each fixed $n$, the weights are non-negative and sum to one:
$ a[bold(x)_m, bold(x)_n] >= 0, quad sum_(m=1)^N a[bold(x)_m, bold(x)_n] = 1. $
]

At a high level, the self-attention block computes each output in two conceptual steps (we will derive how the weights $a[bold(x)_m, bold(x)_n]$ themselves are computed right after):

+ *Value projection:* For each input $bold(x)_n$, a *value vector* $bold(v)_n$ is computed using the *same shared parameters* across all positions:
  $ bold(v)_n = bold(W)_v bold(x)_n + bold(b)_v $
  where $bold(b)_v$ is the bias vector and $bold(W)_v$ is the weight matrix for the values.

+ *Weighted routing (Aggregation):* The $n$-th output $"sa"[bold(x)_n]$ is a weighted sum of *all* value vectors $bold(v)_1, dots, bold(v)_N$:
  $ "sa"[bold(x)_n] = sum_(m=1)^N a[bold(x)_m, bold(x)_n] bold(v)_m $

#figure(
  canvas({
    import draw: *

    // Helper to draw a vertical D=4 vector of circles
    let draw-vec(x, y-base, fill-c, stroke-c) = {
      for i in range(4) {
        circle((x, y-base + i * 0.34), radius: 0.12, fill: fill-c, stroke: (paint: stroke-c, thickness: 0.9pt))
      }
    }

    // Y base positions for the 3 tokens (bottom to top: x3, x2, x1)
    let y3 = 0.0
    let y2 = 1.9
    let y1 = 3.8

    // Soft background frame
    rect((-2, -0.9), (12.1, 5.55), radius: 0.2, fill: col-gray-light, stroke: (paint: rgb("#CBD5E1"), dash: "dashed"))

    // Column titles
    content((0.0, 5.2), text(size: 8pt, weight: "bold", fill: col-slate)[1. Inputs ($N=3, D=4$)])
    content((4.2, 5.2), text(size: 8pt, weight: "bold", fill: col-slate)[2. Shared Linear Map])
    content((6.7, 5.2), text(size: 8pt, weight: "bold", fill: col-slate)[Values $bold(v)_m$])
    content((10.5, 5.2), text(size: 8pt, weight: "bold", fill: col-slate)[3. Output Routing])

    // --- Input vectors ---
    draw-vec(0.0, y1, col-teal-pale, col-teal)
    content((-0.65, y1 + 0.51), text(weight: "bold", fill: col-teal)[$bold(x)_1$])

    draw-vec(0.0, y2, col-purple-pale, col-purple)
    content((-0.65, y2 + 0.51), text(weight: "bold", fill: col-purple)[$bold(x)_2$])

    draw-vec(0.0, y3, rgb("#FCE8E2"), col-accent)
    content((-0.65, y3 + 0.51), text(weight: "bold", fill: col-accent)[$bold(x)_3$])

    // --- Shared linear projection boxes ---
    for (i, (yb, fc, sc)) in ((y1, col-teal, col-teal), (y2, col-purple, col-purple), (y3, col-accent, col-accent)).enumerate() {
      line((0.25, yb + 0.51), (2.25, yb + 0.51), stroke: (paint: sc, thickness: 1pt), mark: (end: ">", fill: sc))
      rect((2.35, yb + 0.08), (5.55, yb + 0.94), radius: 0.12, fill: white, stroke: (paint: sc, thickness: 1.1pt))
      content((3.95, yb + 0.62), text(size: 7.5pt, weight: "bold", fill: sc)[$bold(W)_v bold(x)_(#(i + 1)) + bold(b)_v$])
      content((3.95, yb + 0.3), text(size: 6.2pt, fill: col-slate)[Shared weights $bold(W)_v, bold(b)_v$])
      line((5.65, yb + 0.51), (6.45, yb + 0.51), stroke: (paint: sc, thickness: 1pt), mark: (end: ">", fill: sc))
    }

    // --- Value vectors ---
    draw-vec(6.7, y1, col-teal-pale, col-teal)
    content((6.7, y1 - 0.32), text(size: 7.5pt, weight: "bold", fill: col-teal)[$bold(v)_1$])

    draw-vec(6.7, y2, col-purple-pale, col-purple)
    content((6.7, y2 - 0.32), text(size: 7.5pt, weight: "bold", fill: col-purple)[$bold(v)_2$])

    draw-vec(6.7, y3, rgb("#FCE8E2"), col-accent)
    content((6.7, y3 - 0.32), text(size: 7.5pt, weight: "bold", fill: col-accent)[$bold(v)_3$])

    // --- Weighted routing arrows to sa[x1] ---
    line((6.95, y1 + 0.51), (9.95, y1 + 0.51), stroke: (paint: col-teal, thickness: 1.2pt), mark: (end: ">", fill: col-teal))
    content((8.45, y1 + 0.78), text(size: 7.5pt, weight: "bold", fill: col-teal)[$0.1$])

    line((6.95, y2 + 0.51), (9.95, y1 + 0.35), stroke: (paint: col-purple, thickness: 1.8pt), mark: (end: ">", fill: col-purple))
    content((8.25, y2 + 1.55), text(size: 7.5pt, weight: "bold", fill: col-purple)[$0.3$])

    line((6.95, y3 + 0.51), (9.95, y1 + 0.18), stroke: (paint: col-accent, thickness: 2.5pt), mark: (end: ">", fill: col-accent))
    content((8.55, y2 + 0.25), text(size: 7.5pt, weight: "bold", fill: col-accent)[$0.6$])

    // --- Output vectors (sa[x1] active, others faded) ---
    draw-vec(10.2, y1, col-green-pale, col-dark)
    content((11.15, y1 + 0.51), text(weight: "bold", fill: col-dark)[$"sa"[bold(x)_1]$])

    draw-vec(10.2, y2, white, rgb("#CBD5E1"))
    content((11.15, y2 + 0.51), text(fill: rgb("#94A3B8"))[$"sa"[bold(x)_2]$])

    draw-vec(10.2, y3, white, rgb("#CBD5E1"))
    content((11.15, y3 + 0.51), text(fill: rgb("#94A3B8"))[$"sa"[bold(x)_3]$])

    // Bottom formula summary
    content((5.5, -0.58), text(size: 8pt, fill: col-slate)[$"sa"[bold(x)_1] = 0.1 bold(v)_1 + 0.3 bold(v)_2 + 0.6 bold(v)_3$   (weights sum to $1.0$)])
  }),
  caption: [Dot-product self-attention computation for the first output $"sa"[bold(x)_1]$: shared linear projection produces value vectors $bold(v)_m$, which are then routed via attention weights.]
)

The core intuition behind self-attention is simple: *the meaning of a word depends on the context in which it appears*. Rather than processing each word in isolation (as a standard fully connected layer does), a self-attention block allows every token in a sequence to "look at" all other tokens and gather the information it needs to refine its own representation.

It is designed around three key principles:

+ *Content-based routing (dynamic weights):* In a traditional neural network, the weights connecting two inputs are *fixed* after training. In self-attention, the weights $a[bold(x)_m, bold(x)_n]$ are *computed dynamically from the inputs themselves*. This means the connection between *"it"* and *"restaurant"* is strong only when the words in the sentence warrant it.
+ *Parameter sharing across positions:* The projection matrix $bold(W)_v$ and bias $bold(b)_v$ are reused identically for every token $bold(x)_1, dots, bold(x)_N$. Consequently, the number of parameters does not depend on the sequence length $N$, allowing the same layer to process a 5-word phrase or a 1,000-word document seamlessly.
+ *Convex combination for stability:* Because the attention weights are non-negative and sum to $1$ ($sum_(m=1)^N a[bold(x)_m, bold(x)_n] = 1$), each output $"sa"[bold(x)_n]$ is a *convex combination* of the value vectors $bold(v)_m$. Intuitively, each token receives a $100\%$ "attention budget" and decides how to distribute it across the sequence without causing the vector magnitudes to explode.

#remark[
*What happens during aggregation?* Using the routing mechanism shown above, when the model computes the output for the pronoun *"it"*, it assigns a high attention weight to the value vector of *"restaurant"* and very low weights to unrelated words like *"ham sandwich"*. As a result, the new vector $"sa"[bold(x)_("it")]$ absorbs the semantic properties of *"restaurant"*, resolving the ambiguity in a single step—regardless of how far apart the two words are in the text.
]

#example[Routing with $N = 3$ and $D = 4$][
Suppose we have $N = 3$ input vectors $bold(x)_1, bold(x)_2, bold(x)_3$, each of size $D times 1 = 4 times 1$. First, the shared linear map computes three value vectors $bold(v)_1, bold(v)_2, bold(v)_3$. Then, each output combines all three values using its own attention weights:
- $"sa"[bold(x)_1] = 0.1 bold(v)_1 + 0.3 bold(v)_2 + 0.6 bold(v)_3$
- $"sa"[bold(x)_2] = 0.5 bold(v)_1 + 0.2 bold(v)_2 + 0.3 bold(v)_3$
- $"sa"[bold(x)_3] = 0.1 bold(v)_1 + 0.2 bold(v)_2 + 0.7 bold(v)_3$

Notice that in every row the weights are positive and sum to $1$ ($0.1+0.3+0.6=1$, $0.5+0.2+0.3=1$, $0.1+0.2+0.7=1$).
]

#figure(
  canvas({
    import draw: *

    // Helper mini panel for routing diagram
    let draw-panel(ox, title, active-idx, weights, border-c) = {
      let draw-vec(x, yb, fc, sc) = {
        for i in range(4) {
          circle((x, yb + i * 0.24), radius: 0.085, fill: fc, stroke: (paint: sc, thickness: 0.7pt))
        }
      }

      let ys = (2.3, 1.25, 0.2) // v1, v2, v3
      let cols = (col-teal, col-purple, col-accent)
      let pales = (col-teal-pale, col-purple-pale, rgb("#FCE8E2"))

      // Panel title
      content((ox + 1.9, 3.45), text(size: 8.5pt, weight: "bold", fill: border-c)[#title])

      // Routing highlight box
      rect((ox + 1.05, 0.0), (ox + 3.05, 3.2), radius: 0.12, fill: white, stroke: (paint: border-c, thickness: 1.1pt))

      // Inputs & Value vectors
      for idx in range(3) {
        let yb = ys.at(idx)
        draw-vec(ox + 0.0, yb, pales.at(idx), cols.at(idx))
        line((ox + 0.15, yb + 0.36), (ox + 1.1, yb + 0.36), stroke: (paint: cols.at(idx), thickness: 0.8pt), mark: (end: ">", fill: cols.at(idx)))
        draw-vec(ox + 1.28, yb, pales.at(idx), cols.at(idx))
      }

      // Outputs (highlight active)
      for idx in range(3) {
        let yb = ys.at(idx)
        if idx == active-idx {
          draw-vec(ox + 2.75, yb, col-green-pale, col-dark)
          content((ox + 3.42, yb + 0.36), text(size: 7.2pt, weight: "bold", fill: col-dark)[$"sa"[bold(x)_#(idx + 1)]$])
        } else {
          draw-vec(ox + 2.75, yb, white, rgb("#CBD5E1"))
          content((ox + 3.42, yb + 0.36), text(size: 7pt, fill: rgb("#94A3B8"))[$"sa"[bold(x)_#(idx + 1)]$])
        }
      }

      // Weighted arrows from all 3 values to active output
      let target-y = ys.at(active-idx) + 0.36
      for idx in range(3) {
        let sy = ys.at(idx) + 0.36
        let w = weights.at(idx)
        let lw = 0.6pt + w * 2.4pt
        line((ox + 1.44, sy), (ox + 2.58, target-y), stroke: (paint: cols.at(idx), thickness: lw), mark: (end: ">", fill: cols.at(idx)))
        content((ox + 2.02, (sy + target-y) / 2 + 0.14), text(size: 6.2pt, weight: "bold", fill: cols.at(idx))[#w])
      }

      // Labels below
      content((ox + 0.0, -0.25), text(size: 6.5pt, fill: col-slate)[Inputs])
      content((ox + 1.28, -0.25), text(size: 6.5pt, fill: col-slate)[Values])
      content((ox + 2.75, -0.25), text(size: 6.5pt, fill: col-slate)[Outputs])

      // Weight summary box
      rect((ox + 0.25, -1.6), (ox + 3.55, -0.55), radius: 0.1, fill: col-gray-light, stroke: (paint: border-c, thickness: 0.9pt))
      content((ox + 1.9, -0.78), text(size: 6.6pt, fill: col-slate)[$a[bold(x)_1, bold(x)_#(active-idx + 1)] = #weights.at(0)$])
      content((ox + 1.9, -1.07), text(size: 6.6pt, fill: col-slate)[$a[bold(x)_2, bold(x)_#(active-idx + 1)] = #weights.at(1)$])
      content((ox + 1.9, -1.36), text(size: 6.6pt, fill: col-slate)[$a[bold(x)_3, bold(x)_#(active-idx + 1)] = #weights.at(2)$])
    }

    draw-panel(0.0,  [(a) Output $"sa"[bold(x)_1]$], 0, (0.1, 0.3, 0.6), col-accent)
    draw-panel(4.6,  [(b) Output $"sa"[bold(x)_2]$], 1, (0.5, 0.2, 0.3), col-purple)
    draw-panel(9.2,  [(c) Output $"sa"[bold(x)_3]$], 2, (0.1, 0.2, 0.7), col-teal)
  }),
  caption: [Complete routing overview for $N=3$ inputs and $D=4$ dimensions: each output $"sa"[bold(x)_n]$ combines all three value vectors with its own set of non-negative weights summing to $1$.]
)

== Computing and Weighting Values

To see why self-attention is so efficient compared to a fully connected layer, we can view both operations as matrix multiplications over the entire sequence at once:

- *Value weights (linear scaling):* The same weight matrix $bold(W)_v$ (of size $D times D$) and bias vector $bold(b)_v$ (of size $D times 1$) are applied independently to each input $bold(x)_n$. Across the whole sequence of $N$ tokens, this forms a *sparse block-diagonal matrix multiplication with shared parameters*—far fewer parameters than connecting all $D N$ inputs to all $D N$ outputs.
- *Attention weights (quadratic in $N$, independent of $D$):* There is only *one scalar weight* $a[bold(x)_m, bold(x)_n]$ for each ordered pair of inputs $(bold(x)_m, bold(x)_n)$, regardless of the embedding dimension $D$. Thus, the attention matrix consists of scaled identity blocks $a[bold(x)_m, bold(x)_n] bold(I)_D$, meaning its size grows quadratically with sequence length $N$ but does not depend on $D$.

#figure(
  canvas({
    import draw: *

    // Helper: draw a 3x3 grid of 4x4 mini-blocks representing a (3*4)x(3*4) matrix
    let draw-block-diag(ox, oy, title, x-lbl, y-lbl) = {
      content((ox + 1.8, oy + 4.1), text(size: 8pt, weight: "bold", fill: col-slate)[#x-lbl])
      content((ox - 0.65, oy + 1.8), angle: 90deg, text(size: 8pt, weight: "bold", fill: col-slate)[#y-lbl])
      content((ox + 1.8, oy - 0.55), text(size: 8.2pt, weight: "bold", fill: col-purple)[#title])

      // Grid indices 1, 2, 3
      for i in range(3) {
        content((ox + i * 1.2 + 0.6, oy + 3.78), text(size: 7pt, fill: col-slate)[#(i + 1)])
        content((ox - 0.22, oy + (2 - i) * 1.2 + 0.6), text(size: 7pt, fill: col-slate)[#(i + 1)])
      }

      // 3x3 blocks
      for r in range(3) {
        for c in range(3) {
          let bx = ox + c * 1.2
          let by = oy + (2 - r) * 1.2
          if r == c {
            // Diagonal shared block W_v
            rect((bx, by), (bx + 1.12, by + 1.12), fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1pt))
            for sr in range(4) {
              for sc in range(4) {
                let shade = if sr == sc { col-purple } else if calc.rem(sr + sc, 2) == 0 { col-purple-mid } else { rgb("#DDD0F2") }
                rect((bx + sc * 0.28, by + sr * 0.28), (bx + (sc + 1) * 0.28, by + (sr + 1) * 0.28), fill: shade, stroke: (paint: white, thickness: 0.35pt))
              }
            }
          } else {
            // Zero block
            rect((bx, by), (bx + 1.12, by + 1.12), fill: white, stroke: (paint: rgb("#CBD5E1"), thickness: 0.6pt))
            content((bx + 0.56, by + 0.56), text(size: 7pt, fill: rgb("#94A3B8"))[$0$])
          }
        }
      }
      // Label bottom-right block
      content((ox + 2.96, oy - 0.22), text(size: 7.2pt, fill: col-purple, weight: "bold")[$bold(W)_v$])
    }

    // Helper: draw the attention weight matrix (scaled identity blocks)
    let draw-attn-mat(ox, oy, title, x-lbl, y-lbl) = {
      content((ox + 1.8, oy + 4.1), text(size: 8pt, weight: "bold", fill: col-slate)[#x-lbl])
      content((ox - 0.65, oy + 1.8), angle: 90deg, text(size: 8pt, weight: "bold", fill: col-slate)[#y-lbl])
      content((ox + 1.8, oy - 0.55), text(size: 8.2pt, weight: "bold", fill: col-dark)[#title])

      for i in range(3) {
        content((ox + i * 1.2 + 0.6, oy + 3.78), text(size: 7pt, fill: col-slate)[#(i + 1)])
        content((ox - 0.22, oy + (2 - i) * 1.2 + 0.6), text(size: 7pt, fill: col-slate)[#(i + 1)])
      }

      let intensities = (
        (col-dark, rgb("#B7E4C7"), col-green-mid),
        (col-green-mid, col-dark, col-green),
        (col-green, col-green-mid, col-dark),
      )

      for r in range(3) {
        for c in range(3) {
          let bx = ox + c * 1.2
          let by = oy + (2 - r) * 1.2
          rect((bx, by), (bx + 1.12, by + 1.12), fill: white, stroke: (paint: rgb("#CBD5E1"), thickness: 0.6pt))
          let fill-c = intensities.at(r).at(c)
          for k in range(4) {
            rect((bx + k * 0.28, by + (3 - k) * 0.28), (bx + (k + 1) * 0.28, by + (4 - k) * 0.28), fill: fill-c, stroke: (paint: white, thickness: 0.3pt))
          }
        }
      }
      // Highlight a[x_3, x_1]
      rect((ox - 0.05, oy - 0.05), (ox + 1.17, oy + 1.17), stroke: (paint: col-accent, thickness: 1.1pt, dash: "dashed"))
      content((ox + 0.56, oy - 0.25), text(size: 7pt, fill: col-accent, weight: "bold")[$a[bold(x)_3, bold(x)_1] bold(I)_D$])
    }

    draw-block-diag(0.6, 0.4, [Value weights (shared)], [Inputs], [Values])
    draw-attn-mat(6.8, 0.4, [Attention weights (sparse)], [Values], [Outputs])
  }),
  caption: [Sparse matrix view of self-attention for $N = 3, D = 4$. Left: the shared value projection $bold(W)_v$ appears only on the block diagonal. Right: each attention block is a scalar $a[bold(x)_m, bold(x)_n]$ times the identity matrix $bold(I)_D$.]
)

=== Computing Attention Weights (Queries, Keys & Softmax)

We have seen that the outputs result from *two chained linear transformations*: the value vectors are computed independently from each input, and then linearly combined by the attention weights. However, the overall self-attention block is *nonlinear*, because the attention weights are themselves nonlinear functions of the input.

#note[ This is an example of a *hypernetwork*, where one branch of the network computes the weights used by another branch.]

To compute these weights dynamically from the inputs, we apply two more shared linear transformations to every token:

- *Queries:* $bold(q)_n = bold(W)_q bold(x)_n + bold(b)_q$ (what token $n$ is looking for).
- *Keys:* $bold(k)_m = bold(W)_k bold(x)_m + bold(b)_k$ (what token $m$ offers).

#definition[Attention Score][
The similarity between the $n$-th query and the $m$-th key is measured via their *dot product* $bold(k)_m^top bold(q)_n$. Passing these scores through a *softmax* guarantees that the attention weights are strictly positive and sum to one:

$ a[bold(x)_m, bold(x)_n] = "softmax"_m [bold(k)_bullet^top bold(q)_n] = (exp[bold(k)_m^top bold(q)_n]) / (sum_(m'=1)^N exp[bold(k)_(m')^top bold(q)_n]) $]

#remark[
*Scaled Dot-Product Attention:* In practice, the dot product is scaled by $1 / sqrt(D_q)$ (where $D_q$ is the dimension of the query and key vectors) before applying the softmax:
$ a[bold(x)_m, bold(x)_n] = "softmax"_m [(bold(k)_bullet^top bold(q)_n) / sqrt(D_q)] $
This prevents large dot-product magnitudes from pushing the softmax into regions with vanishingly small gradients.
]

#figure(
  canvas({
    import draw: *

    let draw-mini-mat(ox, oy, label, cols) = {
      content((ox + 0.75, oy + 1.85), text(size: 7.5pt, weight: "bold", fill: col-slate)[#label])
      for r in range(3) {
        for c in range(3) {
          let fc = cols.at(r).at(c)
          rect((ox + c * 0.5, oy + (2 - r) * 0.5), (ox + (c + 1) * 0.5, oy + (3 - r) * 0.5), fill: fc, stroke: (paint: white, thickness: 0.7pt))
        }
      }
      rect((ox, oy), (ox + 1.5, oy + 1.5), stroke: (paint: col-slate, thickness: 0.9pt))
    }

    // Inputs box
    rect((0.0, 1.35), (1.4, 3.05), radius: 0.12, fill: col-gray-light, stroke: (paint: col-slate, thickness: 1pt))
    content((0.7, 2.6), text(size: 7.5pt, weight: "bold", fill: col-slate)[Inputs])
    content((0.7, 2.0), text(size: 7.5pt, fill: col-slate)[$bold(x)_1, bold(x)_2, bold(x)_3$])

    // Queries branch (top)
    line((1.45, 2.55), (2.2, 3.35), stroke: (paint: col-purple, thickness: 1.1pt), mark: (end: ">", fill: col-purple))
    rect((2.25, 2.75), (4.85, 3.95), radius: 0.12, fill: col-purple-pale, stroke: (paint: col-purple, thickness: 1.1pt))
    content((3.55, 3.55), text(size: 8pt, weight: "bold", fill: col-purple)[Queries $bold(q)_n$])
    content((3.55, 3.12), text(size: 7.2pt, fill: col-slate)[$bold(W)_q bold(x)_n + bold(b)_q$])

    // Keys branch (bottom)
    line((1.45, 1.85), (2.2, 1.05), stroke: (paint: col-teal, thickness: 1.1pt), mark: (end: ">", fill: col-teal))
    rect((2.25, 0.45), (4.85, 1.65), radius: 0.12, fill: col-teal-pale, stroke: (paint: col-teal, thickness: 1.1pt))
    content((3.55, 1.25), text(size: 8pt, weight: "bold", fill: col-teal)[Keys $bold(k)_m$])
    content((3.55, 0.82), text(size: 7.2pt, fill: col-slate)[$bold(W)_k bold(x)_m + bold(b)_k$])

    // Arrows into Dot products
    line((4.9, 3.35), (5.75, 2.55), stroke: (paint: col-purple, thickness: 1.1pt), mark: (end: ">", fill: col-purple))
    line((4.9, 1.05), (5.75, 1.85), stroke: (paint: col-teal, thickness: 1.1pt), mark: (end: ">", fill: col-teal))

    // Dot products 3x3 matrix
    draw-mini-mat(5.8, 1.45, [Dot products], (
      (col-purple, rgb("#F1E8FA"), col-purple-mid),
      (col-purple-mid, col-purple, col-accent),
      (col-accent, col-purple-mid, col-purple),
    ))
    content((6.55, 1.15), text(size: 6.8pt, fill: col-slate)[$bold(k)_m^top bold(q)_n$])

    // Softmax arrow
    line((7.35, 2.2), (8.45, 2.2), stroke: (paint: col-accent, thickness: 1.2pt), mark: (end: ">", fill: col-accent))
    content((7.9, 2.5), text(size: 7pt, weight: "bold", fill: col-accent)[softmax])

    // Attention weights 3x3 matrix
    draw-mini-mat(8.5, 1.45, [Attentions], (
      (col-dark, rgb("#D8F3DC"), col-green-mid),
      (col-green-mid, col-dark, col-green),
      (col-green, col-green-mid, col-dark),
    ))
    content((9.25, 1.15), text(size: 6.8pt, fill: col-dark)[$a[bold(x)_m, bold(x)_n]$])

    // Arrow to output routing
    line((10.05, 2.2), (10.75, 2.2), stroke: (paint: col-dark, thickness: 1.2pt), mark: (end: ">", fill: col-dark))
    rect((10.8, 1.45), (13.2, 2.95), radius: 0.12, fill: col-green-pale, stroke: (paint: col-dark, thickness: 1.1pt))
    content((12, 2.22), text(size: 7.5pt, weight: "bold", fill: col-dark)[Weight Values $bold(v)_m$])

  }),
  caption: [Pipeline for computing dot-product attention weights: shared projections yield queries $bold(q)_n$ and keys $bold(k)_m$, whose pairwise dot products are normalized by a softmax to produce $a[bold(x)_m, bold(x)_n]$.]
)

#remark[
*Information Retrieval Interpretation:* The names *"queries"* and *"keys"* come from information retrieval:
- The dot product measures the *similarity* between its inputs, so the weights $a[bold(x)_bullet, bold(x)_n]$ depend on the relative similarity between each query and all keys.
- The softmax function makes the key vectors *"compete"* with one another to contribute to the final result.

*Dimension constraint:* Queries and keys must share the same dimension $D_q$, whereas this dimension can differ from that of the *values* (which is usually kept equal to the input dimension $D$ so that the representation does not change size).
]
=== Understanding Queries and Keys

The terms *query* and *key* come from the field of *information retrieval* (such as search engines or databases).

Imagine searching for a video online:
- The *query* ($bold(q)_n$) is the search text you type—it represents the *question* token $n$ is asking: *"what information am I looking for?"*
- The *key* ($bold(k)_m$) is the title or tag attached to each video—it represents the *label* token $m$ exposes: *"what kind of information do I offer?"*
- The *value* ($bold(v)_m$) is the actual video content retrieved once a good match is found.

#definition[Query vector][
The *query vector* $bold(q)_n = bold(W)_q bold(x)_n + bold(b)_q$ is a linear projection of the $n$-th input $bold(x)_n$ that represents what the token is "looking for" in the rest of the sequence.
]

#definition[Key vector][
The *key vector* $bold(k)_m = bold(W)_k bold(x)_m + bold(b)_k$ is a linear projection of the $m$-th input $bold(x)_m$ that represents what the token is "offering" to other tokens.
]

*Why use separate projection matrices ($bold(W)_q != bold(W)_k$)?*
Asking a question and offering an answer are *asymmetric* roles. If we compared raw input vectors directly via $bold(x)_m^top bold(x)_n$, the similarity would always be symmetric and each token would tend to attend mostly to itself. Learning separate matrices $bold(W)_q$ and $bold(W)_k$ allows the network to extract two distinct facets from every embedding: one for *searching* and one for *being found*.

#example[Resolving "it" with Queries and Keys][
In the passage *"The restaurant refused to serve me a ham sandwich because *it* only cooks vegetarian food"*:
- The *query* $bold(q)_("it")$ looks for a singular noun capable of cooking.
- The *key* $bold(k)_("restaurant")$ advertises an entity/place that prepares food.
- The *key* $bold(k)_("sandwich")$ advertises a food item (not something that cooks).

Their dot product yields a high score for $bold(k)_("restaurant")^top bold(q)_("it")$ and a low score for $bold(k)_("sandwich")^top bold(q)_("it")$. After the softmax, *"it"* assigns most of its attention weight to the *value* vector of *"restaurant"*.
]

#remark[
*Dimension constraint:* Queries and keys must have the *same dimension* $D_q$ so that their dot product $bold(k)_m^top bold(q)_n$ is well-defined. The *value* vectors $bold(v)_m$, however, can have a different dimension (usually kept equal to the input dimension $D$ so that the sequence representation does not change size).
]

#figure(
  canvas(length: 0.9cm, {
    import draw: *

    // Helper: draw a vertical D=4 vector of circles
    let draw-vec(x, yb, step, r, fc, sc) = {
      for i in range(4) {
        circle((x, yb + i * step), radius: r, fill: fc, stroke: (paint: sc, thickness: 0.7pt))
      }
    }

    // Helper: 3x3 heatmap matrix
    let draw-3x3(ox, oy, cell, cols, title, sub) = {
      content((ox + cell * 1.5, oy + cell * 3 + 0.42), text(size: 6.5pt, weight: "bold", fill: col-slate)[#title])
      for r in range(3) {
        for c in range(3) {
          rect(
            (ox + c * cell, oy + (2 - r) * cell),
            (ox + (c + 1) * cell, oy + (3 - r) * cell),
            fill: cols.at(r).at(c),
            stroke: (paint: white, thickness: 0.5pt),
          )
        }
      }
      rect((ox, oy), (ox + cell * 3, oy + cell * 3), stroke: (paint: col-slate, thickness: 0.85pt))
      content((ox + cell * 1.5, oy - 0.34), text(size: 5.8pt, fill: col-slate)[#sub])
    }

    // Soft outer frame
    rect((-0.9, -0.85), (14.4, 6.2), radius: 0.2, fill: col-gray-light, stroke: (paint: rgb("#CBD5E1"), dash: "dashed"))

    // ---------------------------------------------------------
    // 1. INPUTS (x1, x2, x3)
    // ---------------------------------------------------------
    content((0.0, 5.75), text(size: 6.8pt, weight: "bold", fill: col-slate)[1. Inputs])
    content((0.0, 5.4), text(size: 5.5pt, fill: col-slate)[($N=3, D=4$)])

    let in-ys = (4.0, 2.35, 0.7)
    let in-cols = (col-teal, col-purple, col-accent)
    let in-pales = (col-teal-pale, col-purple-pale, rgb("#FCE8E2"))

    for idx in range(3) {
      let yb = in-ys.at(idx)
      draw-vec(0.0, yb, 0.27, 0.095, in-pales.at(idx), in-cols.at(idx))
      content((-0.52, yb + 0.405), text(size: 6.5pt, weight: "bold", fill: in-cols.at(idx))[$bold(x)_#(idx + 1)$])
    }

    // ---------------------------------------------------------
    // 2. DUAL PROJECTION: QUERIES (top) & KEYS (bottom)
    // ---------------------------------------------------------
    content((3.15, 5.75), text(size: 6.8pt, weight: "bold", fill: col-purple)[2a. Queries ($bold(W)_q, bold(b)_q$)])
    content((3.15, 2.72), text(size: 6.8pt, weight: "bold", fill: col-teal)[2b. Keys ($bold(W)_k, bold(b)_k$)])

    // Queries branch (3 mini shared boxes)
    let q-ys = (4.65, 3.9, 3.15)
    for idx in range(3) {
      let qy = q-ys.at(idx)
      line((0.18, in-ys.at(idx) + 0.4), (1.25, in-ys.at(idx) + 0.4), (1.25, qy + 0.22), (1.55, qy + 0.22),
        stroke: (paint: in-cols.at(idx), thickness: 0.7pt), mark: (end: ">", fill: in-cols.at(idx)))
      rect((1.6, qy), (3.35, qy + 0.45), radius: 0.08, fill: white, stroke: (paint: col-purple, thickness: 0.85pt))
      content((2.475, qy + 0.225), text(size: 5.5pt, weight: "bold", fill: col-purple)[$bold(W)_q bold(x)_#(idx + 1) + bold(b)_q$])
      line((3.4, qy + 0.225), (3.8, qy + 0.225), stroke: (paint: col-purple, thickness: 0.75pt), mark: (end: ">", fill: col-purple))
      rect((3.85, qy + 0.02), (4.35, qy + 0.43), radius: 0.06, fill: col-purple-pale, stroke: (paint: col-purple, thickness: 0.85pt))
      content((4.1, qy + 0.225), text(size: 6.2pt, weight: "bold", fill: col-purple)[$bold(q)_#(idx + 1)$])
    }

    // Keys branch (3 mini shared boxes)
    let k-ys = (1.65, 0.9, 0.15)
    for idx in range(3) {
      let ky = k-ys.at(idx)
      line((0.18, in-ys.at(idx) + 0.4), (0.95, in-ys.at(idx) + 0.4), (0.95, ky + 0.22), (1.55, ky + 0.22),
        stroke: (paint: in-cols.at(idx), thickness: 0.7pt, dash: "dashed"), mark: (end: ">", fill: in-cols.at(idx)))
      rect((1.6, ky), (3.35, ky + 0.45), radius: 0.08, fill: white, stroke: (paint: col-teal, thickness: 0.85pt))
      content((2.475, ky + 0.225), text(size: 5.5pt, weight: "bold", fill: col-teal)[$bold(W)_k bold(x)_#(idx + 1) + bold(b)_k$])
      line((3.4, ky + 0.225), (3.8, ky + 0.225), stroke: (paint: col-teal, thickness: 0.75pt), mark: (end: ">", fill: col-teal))
      rect((3.85, ky + 0.02), (4.35, ky + 0.43), radius: 0.06, fill: col-teal-pale, stroke: (paint: col-teal, thickness: 0.85pt))
      content((4.1, ky + 0.225), text(size: 6.2pt, weight: "bold", fill: col-teal)[$bold(k)_#(idx + 1)$])
    }

    // ---------------------------------------------------------
    // 3. DOT PRODUCTS MATRIX (3x3)
    // ---------------------------------------------------------
    line((4.4, 4.12), (5.05, 3.0), (5.4, 3.0), stroke: (paint: col-purple, thickness: 1pt), mark: (end: ">", fill: col-purple))
    line((4.4, 1.12), (5.05, 2.35), (5.4, 2.35), stroke: (paint: col-teal, thickness: 1pt), mark: (end: ">", fill: col-teal))

    draw-3x3(5.5, 1.9, 0.45, (
      (col-purple, rgb("#F1E8FA"), col-purple-mid),
      (col-purple-mid, col-purple, col-accent),
      (col-accent, col-purple-mid, col-purple),
    ), [3. Dot products], [$bold(k)_m^top bold(q)_n$])

    line((5.73, 1.88), (5.73, 1.05), stroke: (paint: col-accent, thickness: 0.75pt), mark: (start: ">", fill: col-accent))
    content((5.85, 0.82), text(size: 5.8pt, fill: col-accent, weight: "bold")[$bold(k)_3^top bold(q)_1$])

    // ---------------------------------------------------------
    // 4. SOFTMAX -> ATTENTIONS (3x3)
    // ---------------------------------------------------------
    line((6.9, 2.58), (7.85, 2.58), stroke: (paint: col-accent, thickness: 1.1pt), mark: (end: ">", fill: col-accent))
    content((7.375, 2.86), text(size: 5.8pt, weight: "bold", fill: col-accent)[softmax])
    content((7.375, 2.3), text(size: 5.2pt, fill: col-slate)[$sqrt(D_q)$])

    draw-3x3(7.95, 1.9, 0.45, (
      (col-dark, rgb("#D8F3DC"), col-green-mid),
      (col-green-mid, col-dark, col-green),
      (col-green, col-green-mid, col-dark),
    ), [4. Attentions], [$a[bold(x)_m, bold(x)_n]$])

    line((8.18, 1.88), (8.18, 1.05), stroke: (paint: col-dark, thickness: 0.75pt), mark: (start: ">", fill: col-dark))
    content((8.3, 0.82), text(size: 5.8pt, fill: col-dark, weight: "bold")[$a[bold(x)_3, bold(x)_1]$])

    // ---------------------------------------------------------
    // 5. FULL SPARSE ATTENTION WEIGHT MATRIX (3x3 blocks of I_D)
    // ---------------------------------------------------------
    line((9.35, 2.58), (10.15, 2.58), stroke: (paint: col-dark, thickness: 1.1pt), mark: (end: ">", fill: col-dark))

    let mx = 10.25
    let my = 0.85
    let bs = 1.12
    content((mx + bs * 1.5, my + bs * 3 + 0.52), text(size: 6.8pt, weight: "bold", fill: col-dark)[5. Attention weight matrix])
    content((mx + bs * 1.5, my + bs * 3 + 0.16), text(size: 5.5pt, fill: col-slate)[(each block is $a[bold(x)_m, bold(x)_n] bold(I)_D$)])

    let block-cols = (
      (col-dark, rgb("#B7E4C7"), col-green-mid),
      (col-green-mid, col-dark, col-green),
      (col-green, col-green-mid, col-dark),
    )

    for r in range(3) {
      for c in range(3) {
        let bx = mx + c * bs
        let by = my + (2 - r) * bs
        rect((bx, by), (bx + bs - 0.06, by + bs - 0.06), fill: white, stroke: (paint: rgb("#CBD5E1"), thickness: 0.55pt))
        let fc = block-cols.at(r).at(c)
        let sub = (bs - 0.06) / 4
        for k in range(4) {
          rect(
            (bx + k * sub, by + (3 - k) * sub),
            (bx + (k + 1) * sub, by + (4 - k) * sub),
            fill: fc,
            stroke: (paint: white, thickness: 0.25pt),
          )
        }
      }
    }

    rect((mx - 0.05, my - 0.05), (mx + bs - 0.01, my + bs - 0.01), stroke: (paint: col-accent, thickness: 1pt, dash: "dashed"))
    content((mx + 0.52, my - 0.32), text(size: 5.8pt, weight: "bold", fill: col-accent)[$a[bold(x)_3, bold(x)_1] bold(I)_D$])

    // Bottom explanatory legend
    content((6.75, -0.45), text(size: 6pt, fill: col-slate)[Solid lines: query path ($bold(q)_n$) #h(0.8cm) Dashed lines: key path ($bold(k)_m$) #h(0.8cm) Each column sums to $1.0$])
  }),
  caption: [Full pipeline for computing dot-product attention weights ($N = 3, D = 4$): inputs are projected into queries $bold(q)_n$ and keys $bold(k)_m$ via shared parameters, combined through pairwise dot products, normalized by softmax, and expanded into the sparse attention weight matrix $a[bold(x)_m, bold(x)_n] bold(I)_D$.]
)

=== Scaled Dot-Product Self-Attention

As the query/key dimension $D_q$ grows, the variance of the dot product $q dot k$ scales proportionally to $D_q$. Large scores push Softmax into flat, saturated regions where *gradients nearly vanish*, stalling training.

To keep score variance around $1$ (assuming unit-variance inputs), the dot products are divided by $sqrt(D_q)$:

$
  "Sa"[X] = V dot "Softmax"(frac(K^T Q, sqrt(D_q)))
$

#figure(
  canvas(length: 1.04cm, {
    import draw: *

    // --- Panel 1: Raw vs Scaled Scores ---
    content((2.1, 3.65), [*1. Dot-product scores ($D_q = 4$)*])
    content((2.1, 3.2), text(size: 7.5pt, fill: rgb("#555555"))[Raw inputs: $q dot k_1 = 4.0$, $q dot k_2 = 0.0$])

    // Grid & axes
    for y in (0.5, 1.0, 1.5, 2.0, 2.5) {
      line((0, y), (4.2, y), stroke: (paint: rgb("#E5E5E5"), thickness: 0.5pt, dash: "dotted"))
    }
    line((0, 0), (4.2, 0), stroke: 0.9pt + rgb("#333333"))
    line((0, 0), (0, 2.75), stroke: 0.9pt + rgb("#333333"))

    // Y-axis ticks
    for (val, label) in ((0.0, "0"), (1.25, "2"), (2.5, "4")) {
      line((-0.1, val), (0, val), stroke: 0.8pt)
      content((-0.2, val), anchor: "east", text(size: 7.5pt)[#label])
    }

    // Unscaled group (k1=4 -> 2.5, k2=0 -> 0.06)
    rect((0.4, 0), (1.05, 2.5), fill: rgb("#C9B6E4"), stroke: 0.8pt + rgb("#7A4E9D"), radius: (north: 2pt))
    content((0.725, 2.7), text(size: 7.5pt, weight: "bold")[4.0])
    content((0.725, 0.25), text(size: 7pt, fill: rgb("#3A1F5D"))[$k_1$])

    rect((1.15, 0), (1.8, 0.06), fill: rgb("#C9B6E4"), stroke: 0.8pt + rgb("#7A4E9D"))
    content((1.475, 0.25), text(size: 7.5pt)[0.0 ($k_2$)])
    content((1.1, -0.35), text(size: 8pt, weight: "bold")[Unscaled])

    // Scaled group (k1=2 -> 1.25, k2=0 -> 0.06)
    rect((2.35, 0), (3.0, 1.25), fill: rgb("#D8E9DF"), stroke: 0.8pt + rgb("#40916C"), radius: (north: 2pt))
    content((2.675, 1.45), text(size: 7.5pt, weight: "bold")[2.0])
    content((2.675, 0.25), text(size: 7pt, fill: rgb("#1B4332"))[$k_1$])

    rect((3.1, 0), (3.75, 0.06), fill: rgb("#D8E9DF"), stroke: 0.8pt + rgb("#40916C"))
    content((3.425, 0.25), text(size: 7.5pt)[0.0 ($k_2$)])
    content((3.05, -0.35), text(size: 8pt, weight: "bold")[Scaled ($÷ 2$)])

    // --- Connector Arrow ---
    line((4.45, 1.35), (5.35, 1.35), mark: (end: ">"), stroke: 1.1pt + rgb("#555555"))
    content((4.9, 1.65), text(size: 7.5pt, weight: "bold")[Softmax])

    // --- Panel 2: Attention Weights ---
    content((7.8, 3.65), [*2. Attention weights ($alpha_i$)*])
    content((7.8, 3.2), text(size: 7.5pt, fill: rgb("#555555"))[Sum of weights = 100%])

    let bar_x = 5.7
    let max_w = 3.2

    // Unscaled bars
    content((bar_x, 2.55), anchor: "west", text(size: 8pt, weight: "bold", fill: rgb("#5A327A"))[Unscaled — saturated (winner takes all)])
    rect((bar_x, 1.95), (bar_x + max_w * 0.982, 2.33), fill: rgb("#7A4E9D"), radius: 2pt)
    content((bar_x + max_w * 0.982 + 0.15, 2.14), anchor: "west", text(size: 7.5pt, weight: "bold")[98.2% ($k_1$)])

    rect((bar_x, 1.48), (bar_x + max_w * 0.018, 1.86), fill: rgb("#40916C"), radius: 1pt)
    content((bar_x + max_w * 0.018 + 0.15, 1.67), anchor: "west", text(size: 7.5pt)[1.8% ($k_2$) — nearly ignored])

    // Divider line
    line((bar_x, 1.25), (bar_x + 4.3, 1.25), stroke: (paint: rgb("#E0E0E0"), thickness: 0.6pt))

    // Scaled bars
    content((bar_x, 0.95), anchor: "west", text(size: 8pt, weight: "bold", fill: rgb("#1B4332"))[Scaled — smoother distribution])
    rect((bar_x, 0.35), (bar_x + max_w * 0.881, 0.73), fill: rgb("#7A4E9D"), radius: 2pt)
    content((bar_x + max_w * 0.881 + 0.15, 0.54), anchor: "west", text(size: 7.5pt, weight: "bold")[88.1% ($k_1$)])

    rect((bar_x, -0.12), (bar_x + max_w * 0.119, 0.26), fill: rgb("#40916C"), radius: 2pt)
    content((bar_x + max_w * 0.119 + 0.15, 0.07), anchor: "west", text(size: 7.5pt)[11.9% ($k_2$) — contributes])

    // --- Panel 3: Gradient Impact ---
    rect((10.85, -0.25), (14.1, 2.85),
      fill: rgb("#F8F9FA"),
      stroke: (paint: rgb("#B0BEC5"), thickness: 0.8pt, dash: "dashed"),
      radius: 4pt)
    content((12.475, 3.65), [*3. Training signal*])
    content((12.475, 3.2), text(size: 7.5pt, fill: rgb("#555555"))[Softmax gradient $p_1(1 - p_1)$])

    // Mini gradient bar comparison
    content((11.15, 2.35), anchor: "west", text(size: 7.5pt)[*Unscaled:* `0.018`])
    rect((11.15, 1.9), (11.15 + 0.43, 2.18), fill: rgb("#7A4E9D"), radius: 1pt)

    content((11.15, 1.45), anchor: "west", text(size: 7.5pt)[*Scaled:* `0.105`])
    rect((11.15, 1.0), (11.15 + 2.5, 1.28), fill: rgb("#40916C"), radius: 1pt)

    line((11.15, 0.72), (13.8, 0.72), stroke: 0.5pt + rgb("#CCCCCC"))
    content((12.475, 0.25), align(center)[
      #text(size: 8pt, fill: rgb("#1B4332"))[
        *~6× stronger gradient*\
        #text(size: 7pt, fill: rgb("#444444"))[avoids vanishing updates]
      ]
    ])
  }),
  caption: [Effect of scaling for $D_q = 4$.]
)

#note[*Key takeaways*:
- *Prevents Softmax saturation:* Keeps attention scores in a well-behaved range regardless of $D_q$.
- *Stabilizes training:* Larger gradients flow through Softmax back into $W^Q$ and $W^K$.
- *Zero overhead:* Adds no trainable parameters and only a negligible $O(n^2)$ scaling step on top of the $O(n^2 D_q)$ matrix multiplication.
]

=== Self-Attention Summary

The $n$-th output is a weighted sum of the same linear transformation $bold(v)_m = bold(W)_v bold(x)_m + bold(b)_v$ applied to all inputs, where the attention weights are non-negative and sum to one. These weights depend on a measure of similarity between input $bold(x)_n$ and all other inputs.

Although there is no traditional activation function (such as ReLU), the mechanism is overall *nonlinear* due to the dot products and the *softmax* operation used to compute the attention weights.

#remark[
This mechanism fulfills both of our initial requirements:
+ *Parameter sharing:* There is a single shared set of parameters
  $ bold(phi) = {bold(W)_v, bold(b)_v, bold(W)_q, bold(b)_q, bold(W)_k, bold(b)_k} $
  which is independent of the sequence length $N$. The same network can therefore be applied to sequences of different lengths.
+ *Dynamic, content-dependent connections:* There are direct connections between all inputs (words), and the strength of each connection depends on the inputs themselves via the attention weights $a[bold(x)_m, bold(x)_n]$.
]

== Self-Attention in Matrix Form

Instead of looping over each token separately, the _self-attention_ mechanism can be computed in parallel by stacking the $N$ input vectors $x_1, dots, x_N in RR^D$ as the *columns* of a single matrix:

$
  X = mat(x_1, x_2, dots, x_N) in RR^(D times N)
$

Here, $D$ is the feature (embedding) dimension of each token and $N$ is the sequence length.

=== Linear Projections: Queries, Keys, and Values

To obtain the *Queries* ($Q$), *Keys* ($K$), and *Values* ($V$) for all tokens simultaneously, we apply three learned affine transformations:

$
  V[X] &= b_v bold(1)^T + W_v X \
  Q[X] &= b_q bold(1)^T + W_q X \
  K[X] &= b_k bold(1)^T + W_k X
$

- *$W_v, W_q, W_k in RR^(D times D)$* are learnable weight matrices (assuming the projection preserves the input dimension $D$).
- *$b_v, b_q, b_k in RR^(D times 1)$* are learnable bias vectors.
- *$bold(1)^T in RR^(1 times N)$* is a row vector of ones. The outer product $b bold(1)^T$ *broadcasts* the bias vector across all $N$ columns so every token receives the same bias offset.

=== Computing the Self-Attention Output

Once $Q, K, V$ are computed, the self-attention layer outputs:

$
  "sa"[X] = V[X] dot "softmax" [(K[X]^T Q[X]) / sqrt(D_q)]
  = V dot "softmax" [(K^T Q) / sqrt(D_q)]
$

How each operation works:
+ *Similarity Scores ($K^T Q$):* Computes all pairwise dot products between keys and queries, producing an $N times N$ matrix where entry $(i, j)$ measures how much token $j$ (query) attends to token $i$ (key).
+ *Column-wise Softmax ($"Softmax"[dot]$):* Applied *independently to each column* $j$ of $K^T Q$. This converts raw similarity scores into non-negative attention weights that sum to $1$ for every query token.
+ *Weighted Aggregation ($V dot A$):* Multiplies $V$ ($D times N$) by the attention matrix $A = "Softmax"[K^T Q]$ ($N times N$). Each column $j$ of the output is a convex combination of all value vectors, weighted by how relevant each token is to token $j$.

#align(center,
  table(
    columns: (auto, auto, auto),
    inset: 7pt,
    align: (left, center, left),
    fill: (_, y) => if y == 0 { palettes.light.def.transparentize(86%)},
    stroke: none,
    table.hline(stroke: 1pt + palettes.light.def),
    [*Tensor / Term*], [*Shape*], [*Meaning*],
    table.hline(stroke: 1pt + palettes.light.def),
    [$X$], [$D times N$], [Input sequence ($N$ column vectors)],
    [$Q, K, V$], [$D times N$], [Projected queries, keys, and values],
    [$K^T Q$], [$N times N$], [Pairwise key–query similarity scores],
    [$A = "Softmax"[K^T Q]$], [$N times N$], [Column-normalized attention weights],
    [$"sa"[X] = V dot A$], [$D times N$], [Context-aware output embeddings],
    table.hline(stroke: 1pt + palettes.light.def)
  )
)
#note[
  *Practical Note:* In standard Transformer architectures (e.g., _Attention Is All You Need_), the dot product $K^T Q$ is typically divided by $sqrt(D)$ before applying Softmax (_scaled dot-product attention_) to prevent large values from saturating the softmax gradients.
]

#align(center)[
  #canvas(length: 0.9cm, {
    import draw: *

    // --- Palette colori ---
    let bg-box      = rgb("#e1f2ef")
    let border-box  = rgb("#68a69c")
    let title-col   = rgb("#1f645b")
    let ink         = rgb("#1f2933")
    let grid-col    = rgb("#7b8794")
    let dim-col     = rgb("#52606d")

    let wire-style  = (stroke: 0.85pt + ink)
    let arrow-style = (mark: (end: ">", fill: ink, scale: 0.6), stroke: 0.85pt + ink)

    // --- Funzione matrice ---
    // Disegna la griglia centrata in (cx, cy) e restituisce i suoi limiti
    let draw-matrix(
      name, cx, cy, rows, cols,
      cell: 0.23,
      row-label: "",
      col-label: "",
      caption: none,
    ) = {
      let w = cols * cell
      let h = rows * cell
      let x0 = cx - w / 2
      let y0 = cy - h / 2

      // Fondo bianco + ombra leggerissima per dare profondità
      rect(
        (x0 + 0.05, y0 - 0.05), (x0 + w + 0.05, y0 + h - 0.05),
        fill: rgb(0, 0, 0, 12), stroke: none
      )
      rect((x0, y0), (x0 + w, y0 + h), fill: white, stroke: none)

      // Griglia interna sottile
      for r in range(1, rows) {
        line((x0, y0 + r * cell), (x0 + w, y0 + r * cell), stroke: 0.45pt + grid-col)
      }
      for c in range(1, cols) {
        line((x0 + c * cell, y0), (x0 + c * cell, y0 + h), stroke: 0.45pt + grid-col)
      }

      // Bordo esterno netto
      rect((x0, y0), (x0 + w, y0 + h), fill: none, stroke: 0.75pt + ink)

      // Etichette dimensioni (D a sinistra, N in alto)
      if row-label != "" {
        content((x0 - 0.16, cy), anchor: "east", text(size: 8.5pt, fill: dim-col)[#row-label])
      }
      if col-label != "" {
        content((cx, y0 + h + 0.14), anchor: "south", text(size: 8.5pt, fill: dim-col)[#col-label])
      }

      // Didascalia sotto la matrice
      if caption != none {
        content(
          (cx, y0 - 0.18),
          anchor: "north",
          align(center)[#set par(leading: 0.45em); #text(size: 8.5pt, fill: ink)[#caption]]
        )
      }

      // Ancore esatte sui bordi
      anchor(name + "-L", (x0, cy))
      anchor(name + "-R", (x0 + w, cy))
    }

    // --- Coordinate principali (layout simmetrico) ---
    let cell = 0.23
    let x-in  = 0.75
    let x-qkv = 4.60
    let x-att = 8.90
    let x-out = 13.30

    let lift  =  0.70
    let y-q   =  3.05 + lift
    let y-k   =  0.00 + lift
    let y-v   = -3.05 + lift
    let y-att =  1.525 + lift // esattamente a metà tra Q e K

    // Distanza da centro matrice al bordo sinistro/destro
    let hw-5 = (5 * cell) / 2  // 0.575

    // --- Contenitore "Self-attention" ---
    rect(
      (2.25, -4.65), (11.20, 5.95),
      radius: 0.45,
      fill: bg-box,
      stroke: 1pt + border-box
    )
    content(
      (8, 5.5),
      anchor: "east",
      text(size: 11pt, weight: "bold", fill: title-col)[Self-attention]
    )

    // --- 1. Input X ---
    draw-matrix(
      "X", x-in, y-k, 8, 5, cell: cell,
      row-label: $D$, col-label: $N$,
      caption: [*Input*, $bold(X)$]
    )

    // --- 2. Queries Q ---
    draw-matrix(
      "Q", x-qkv, y-q, 8, 5, cell: cell,
      row-label: $D$, col-label: $N$,
      caption: [*Queries*\ $bold(Q) = bold(b)_q bold(1)^T + bold(B)_q bold(X)$]
    )

    // --- 3. Keys K ---
    draw-matrix(
      "K", x-qkv, y-k, 8, 5, cell: cell,
      row-label: $D$, col-label: $N$,
      caption: [*Keys*\ $bold(K) = bold(b)_k bold(1)^T + bold(B)_k bold(X)$]
    )

    // --- 4. Values V ---
    draw-matrix(
      "V", x-qkv, y-v, 8, 5, cell: cell,
      row-label: $D$, col-label: $N$,
      caption: [*Values*\ $bold(V) = bold(b)_v bold(1)^T + bold(B)_v bold(X)$]
    )

    // --- 5. Attention Matrix ---
    draw-matrix(
      "A", x-att, y-att, 5, 5, cell: cell,
      row-label: $N$, col-label: $N$,
      caption: [*Attention*\ $"Softmax"[bold(K)^T bold(Q)]$]
    )

    // --- 6. Output ---
    draw-matrix(
      "O", x-out, y-k, 8, 5, cell: cell,
      row-label: $D$, col-label: $N$,
      caption: [*Output*\ $bold(V) dot "Softmax"[bold(K)^T bold(Q)]$]
    )

    // --- Collegamenti e frecce ortogonali ---

    // Input X -> biforcazione verso Q, K, V
    let x-split = 2.85
    let target-qkv = x-qkv - hw-5 - 0.55 // si ferma prima dell'etichetta "D"

    line("X-R", (x-split, y-k), ..wire-style)
    line((x-split, y-q), (x-split, y-v), ..wire-style)
    line((x-split, y-q), (target-qkv, y-q), ..arrow-style)
    line((x-split, y-k), (target-qkv, y-k), ..arrow-style)
    line((x-split, y-v), (target-qkv, y-v), ..arrow-style)

    // Q e K -> Attention Matrix
    let x-merge-qk = 6.75
    let target-att = x-att - hw-5 - 0.55

    line("Q-R", (x-merge-qk, y-q), ..wire-style)
    line("K-R", (x-merge-qk, y-k), ..wire-style)
    line((x-merge-qk, y-q), (x-merge-qk, y-k), ..wire-style)
    line((x-merge-qk, y-att), (target-att, y-att), ..arrow-style)

    // Attention e V -> Output
    let x-merge-out = 10.65
    let target-out = x-out - hw-5 - 0.55

    line("A-R", (x-merge-out, y-att), ..wire-style)
    line("V-R", (x-merge-out, y-v), ..wire-style)
    line((x-merge-out, y-att), (x-merge-out, y-v), ..wire-style)
    line((x-merge-out, y-k), (target-out, y-k), ..arrow-style)
  })
]


== Positional Encoding

The self-attention mechanism is *permutation equivariant*: it compares every token with every other token, completely ignoring their order in the sentence. Without positional information, the model effectively treats a sentence as an unordered bag of words.

#example[_"The woman ate the chicken"_ and _"The chicken ate the woman"_ contain the exact same words. Without positional encoding, self-attention would give them the exact same representation, even though their meanings are completely opposite.]

To solve this, we must explicitly inject information about token order into the model. There are two main strategies:
- *Absolute position embeddings* (marking *where* each word sits)
- *Relative position embeddings* (marking *how far apart* two words are)

=== Absolute Position Embeddings

Absolute positional encoding works like putting a unique timestamp or seat number on every position in the sentence. Before the tokens enter self-attention, each word's semantic representation (what the word *means*) is combined with a positional representation (where the word *is*—first, second, third, etc.).

As a result, the model receives a single representation that carries both meaning and location. Even if the exact same word appears twice in a sentence (e.g., _"The"_ at position 0 and _"the"_ at position 3), the model can now tell them apart because they carry different position tags.

There are two ways to create these position tags:

- *Sinusoidal (fixed):* Introduced in the original Transformer (Vaswani et al., 2017), it generates a unique wave-like pattern for each position using repeating signals at different speeds—some change rapidly from one word to the next to capture fine-grained order, while others change slowly to capture broad position across long texts. Because this pattern is fixed in advance, the model doesn't have to learn it and can even assign meaningful tags to sentences longer than anything it saw during training.

  For position $"pos"$ and dimension pair index $m$:

  $
    "PE"_("pos", 2m) = sin(frac("pos", 10000^((2m)/d))), quad
    "PE"_("pos", 2m+1) = cos(frac("pos", 10000^((2m)/d)))
  $

  The frequency decreases across dimensions:
  - Low dimensions ($m$ small) oscillate *fast*, capturing local differences between adjacent positions.
  - High dimensions ($m$ large) oscillate *slowly*, capturing global position across the sequence.

- *Learned:* Instead of using a fixed rule, the model treats each position tag as something to discover during training, just like word meanings. This allows the model to tailor position cues specifically to the patterns of the data it is trained on. The downside is that it uses extra memory/parameters and only works up to the maximum sentence length the model was trained on.

  Each position $i$ has a trainable vector $p_i in RR^d$, stacked into the matrix:

  $
    P = [p_0; p_1; dots; p_(n-1)]
  $

where all $p_i$ are learned via backpropagation

#figure(
  canvas({
    import draw: *

    let n = 4
    let w = 1.6
    let gap = 0.28
    let tokens = ("The", "woman", "ate", "it")

    // Left labels
    content((-0.3, 3.32), anchor: "east", [*Input word*])
    content((-0.3, 2.52), anchor: "east", [*Meaning*])
    content((-0.3, 1.47), anchor: "east", [*Position tag*])
    content((-0.3, 0.42), anchor: "east", [*Combined*])

    for i in range(n) {
      let x = i * (w + gap)
      let cx = x + w / 2

      // Raw token label
      content((cx, 3.32), text(style: "italic", fill: rgb("#444444"))[#tokens.at(i)])

      // Meaning box
      rect((x, 2.25), (x + w, 2.8),
        fill: rgb("#EFE6DD"),
        stroke: (paint: rgb("#7A4E9D"), thickness: 0.9pt),
        radius: 3pt)
      content((cx, 2.52), text(size: 8.5pt)[Meaning])

      // Plus symbol
      content((cx, 2.0), text(weight: "bold", fill: rgb("#555555"))[$+$])

      // Position tag box
      rect((x, 1.2), (x + w, 1.75),
        fill: rgb("#C9B6E4"),
        stroke: (paint: rgb("#7A4E9D"), thickness: 0.9pt),
        radius: 3pt)
      content((cx, 1.47), text(size: 8.5pt)[Pos #i])

      // Arrow down
      line((cx, 1.15), (cx, 0.78), mark: (end: ">"), stroke: 0.8pt + rgb("#1B4332"))

      // Combined box
      rect((x, 0.15), (x + w, 0.7),
        fill: rgb("#D8E9DF"),
        stroke: (paint: rgb("#1B4332"), thickness: 0.9pt),
        radius: 3pt)
      content((cx, 0.42), text(size: 8pt)[#tokens.at(i) (at #i)])
    }

    // Right annotation
    rect((7.55, 0.5), (10.5, 3.5),
      fill: rgb("#F8F8F8"),
      stroke: (paint: rgb("#CCCCCC"), thickness: 0.7pt, dash: "dashed"),
      radius: 4pt)
    content((9, 1.98), align(center)[
      #text(size: 8.5pt)[
        *What it does:*\
        Stamps each word\
        with its exact seat\
        number *once*,\
        before self-attention\
        begins.
      ]
    ])
  }),
  caption: [Absolute positional encoding: each word's meaning is combined with a tag representing its exact index in the sentence before the model compares words.]
)

=== Relative Position Embeddings

In language, knowing *how far apart* two words are is often much more useful than knowing their exact position from the start of the sentence. 

#example[Whether a noun sits right next to the verb that describes it matters the same whether the phrase appears at the beginning of a sentence or near the end.
]
Relative position embeddings shift the focus from absolute location to *pairwise distance* between words. Instead of stamping each word with a fixed seat number before attention starts, the model injects distance information directly *inside* the attention step when comparing a word with another word.

To keep things practical on very long texts, distances beyond a certain limit are usually grouped together (capping how far apart two words are treated as being).

- *Relative attention bias:* The simplest version nudges the attention score up or down depending on how many steps apart two words are.
- *Full relative representations (Shaw et al., 2018):* A richer version lets the distance directly influence both *which words get attended to* and *what information is pulled from them*.

This makes relative encodings especially strong at capturing local grammar, recognizing the same phrase patterns anywhere in a text, and handling sequences of varying lengths.


#figure(
  canvas({
    import draw: *
    let n = 4
    let cell = 1.3
    let tokens = ("The", "woman", "ate", "it")

    // Axis titles
    content((2.3, 5.9), [*Word being attended to (Key)*])
    content((-1.45, 2.3), angle: 90deg, [*Current word (Query)*])

    for i in range(n) {
      let y = (n - i - 0.5) * cell
      let x = (i + 0.5) * cell
      content((-0.65, y), align(right)[#text(size: 8.5pt)[#tokens.at(i)]])
      content((x, n * cell + 0.3), text(size: 8.5pt)[#tokens.at(i)])
    }

    for i in range(n) {
      for j in range(n) {
        let d = j - i
        let shade = if d == 0 { rgb("#C9B6E4") }
          else if d > 0 { rgb("#D8E9DF") }
          else { rgb("#EFE6DD") }
        let label = if d == 0 { "self" }
          else if d > 0 { "+" + str(d) + " ahead" }
          else { str(d) + " back" }

        rect((j * cell, (n - i - 1) * cell),
          ((j + 1) * cell, (n - i) * cell),
          fill: shade,
          stroke: (paint: rgb("#777777"), thickness: 0.7pt))
        content(((j + 0.5) * cell, (n - i - 0.5) * cell), text(size: 8pt)[*#label*])
      }
    }

    // Legend
    let lx = 5.85
    content((lx + 1, 3.7), [*Direction*])
    rect((lx, 3.0), (lx + 0.4, 3.35), fill: rgb("#C9B6E4"), stroke: 0.6pt)
    content((lx + 0.55, 3.17), anchor: "west", text(size: 8.5pt)[Same word])
    rect((lx, 2.45), (lx + 0.4, 2.8), fill: rgb("#D8E9DF"), stroke: 0.6pt)
    content((lx + 0.55, 2.62), anchor: "west", text(size: 8.5pt)[Following word])
    rect((lx, 1.9), (lx + 0.4, 2.25), fill: rgb("#EFE6DD"), stroke: 0.6pt)
    content((lx + 0.55, 2.07), anchor: "west", text(size: 8.5pt)[Preceding word])
    content((lx + 1.5, 0.95), align(left)[
      #text(size: 8pt, fill: rgb("#555555"))[
        Every diagonal shares\
        the exact same distance,\
        so relationships work the\
        same anywhere in the text.
      ]
    ])
  }),
  caption: [Relative distance matrix: each cell shows how many words ahead or behind another word is relative to the current word.]
)

== Multi-Head Self-Attention

In practice, multiple self-attention mechanisms are applied *in parallel*; this is known as *multi-head self-attention*. 

Given $H$ heads, we compute $H$ distinct sets of values, keys, and queries:

$
  V_h [X] &= b_(v h) bold(1)^T + W_(v h) X \
  Q_h [X] &= b_(q h) bold(1)^T + W_(q h) X \
  K_h [X] &= b_(k h) bold(1)^T + W_(k h) X
$

The $h$-th self-attention mechanism (*head*) is then written as:

$
  "Sa"_h [X] = V_h dot "Softmax"[frac(K_h^T Q_h, sqrt(D_q))]
$

Each head has its own learnable parameters ($W_(v h), W_(q h), W_(k h)$ and $b_(v h), b_(q h), b_(k h)$). Typically, if the input dimension is $D$ and there are $H$ heads, the dimension of $V_h, Q_h, K_h$ is set to *$D slash H$* for efficient implementation.

=== Combining the Heads

The outputs of all $H$ heads are vertically concatenated and combined using a final linear transformation $W_c$:

$
  "MhSa"[X] = W_c [ "Sa"_1 [X]^T, "Sa"_2 [X]^T, dots, "Sa"_H [X]^T ]
$

Using multiple heads appears to be essential for Transformers to perform well, likely because it allows the model to attend to different representation subspaces simultaneously and makes the network more robust to poor initializations.

#align(center)[
  #canvas(length: 0.9cm, {
    import draw: *

    // --- Palette colori ---
    let head1-bg     = rgb("#dff2ef")
    let head1-border = rgb("#62a89d")
    let head1-title  = rgb("#1c645b")

    let head2-bg     = rgb("#f0dfd5")
    let head2-border = rgb("#c98867")
    let head2-title  = rgb("#8a4626")

    let ink          = rgb("#1f2933")
    let grid-col     = rgb("#7b8794")
    let dim-col      = rgb("#52606d")

    let wire-style   = (stroke: 0.8pt + ink)
    let arrow-style  = (mark: (end: ">", fill: ink, scale: 0.55), stroke: 0.8pt + ink)

    // --- Funzione matrice ---
    let draw-matrix(
      name, cx, cy, rows, cols,
      cell: 0.21,
      row-label: "",
      col-label: "",
      caption: none,
      fill-color: white,
      split-at: none,
      split-color: none,
    ) = {
      let w = cols * cell
      let h = rows * cell
      let x0 = cx - w / 2
      let y0 = cy - h / 2

      // Ombra leggera
      rect(
        (x0 + 0.04, y0 - 0.04), (x0 + w + 0.04, y0 + h - 0.04),
        fill: rgb(0, 0, 0, 12), stroke: none
      )
      // Sfondo base
      rect((x0, y0), (x0 + w, y0 + h), fill: fill-color, stroke: none)

      // Eventuale riempimento bicolore per la matrice concatenata finale
      if split-at != none and split-color != none {
        rect((x0, y0 + split-at * cell), (x0 + w, y0 + h), fill: split-color.at(0), stroke: none)
        rect((x0, y0), (x0 + w, y0 + split-at * cell), fill: split-color.at(1), stroke: none)
      }

      // Griglia interna
      for r in range(1, rows) {
        line((x0, y0 + r * cell), (x0 + w, y0 + r * cell), stroke: 0.4pt + grid-col)
      }
      for c in range(1, cols) {
        line((x0 + c * cell, y0), (x0 + c * cell, y0 + h), stroke: 0.4pt + grid-col)
      }

      // Bordo esterno netto
      rect((x0, y0), (x0 + w, y0 + h), fill: none, stroke: 0.7pt + ink)

      // Etichette dimensioni
      if row-label != "" {
        content((x0 - 0.14, cy), anchor: "east", text(size: 7.2pt, fill: dim-col)[#row-label])
      }
      if col-label != "" {
        content((cx, y0 + h + 0.10), anchor: "south", text(size: 7.2pt, fill: dim-col)[#col-label])
      }

      // Didascalia sotto
      if caption != none {
        content(
          (cx, y0 - 0.14),
          anchor: "north",
          align(center)[#set par(leading: 0.4em); #text(size: 7.8pt, fill: ink)[#caption]]
        )
      }

      anchor(name + "-L", (x0, cy))
      anchor(name + "-R", (x0 + w, cy))
    }

    // --- Helper per disegnare una singola Head ---
    let draw-head(prefix, y-center, bg, border, title-col, title-text, out-label) = {
      let y-q   = y-center + 1.95
      let y-k   = y-center + 0.00
      let y-v   = y-center - 1.95
      let y-att = y-center + 0.975

      // Box della Head
      rect(
        (2.45, y-center - 3.10), (12.15, y-center + 3.15),
        radius: 0.35,
        fill: bg,
        stroke: 0.9pt + border
      )
      content(
        (11.85, y-center + 2.82),
        anchor: "east",
        text(size: 9.5pt, weight: "bold", fill: title-col)[#title-text]
      )

      let cell = 0.21
      let hw   = (5 * cell) / 2 // 0.525
      let x-qkv = 4.40
      let x-att = 7.45
      let x-out = 10.75

      draw-matrix(prefix + "Q", x-qkv, y-q, 4, 5, cell: cell, row-label: $D slash H$, col-label: $N$, caption: [Queries])
      draw-matrix(prefix + "K", x-qkv, y-k, 4, 5, cell: cell, row-label: $D slash H$, col-label: $N$, caption: [Keys])
      draw-matrix(prefix + "V", x-qkv, y-v, 4, 5, cell: cell, row-label: $D slash H$, col-label: $N$, caption: [Values])
      draw-matrix(prefix + "A", x-att, y-att, 5, 5, cell: cell, row-label: $N$, col-label: $N$, caption: [Attention])
      draw-matrix(prefix + "O", x-out, y-k, 4, 5, cell: cell, row-label: $D slash H$, col-label: $N$, caption: out-label)

      // Biforcazione interna -> Q, K, V
      let x-in-split = 2.70
      let target-qkv = x-qkv - hw - 0.85
      line((x-in-split, y-q), (x-in-split, y-v), ..wire-style)
      line((x-in-split, y-q), (target-qkv, y-q), ..arrow-style)
      line((x-in-split, y-k), (target-qkv, y-k), ..arrow-style)
      line((x-in-split, y-v), (target-qkv, y-v), ..arrow-style)

      // Q e K -> Attention
      let x-qk = 5.70
      let target-att = x-att - hw - 0.45
      line(prefix + "Q-R", (x-qk, y-q), ..wire-style)
      line(prefix + "K-R", (x-qk, y-k), ..wire-style)
      line((x-qk, y-q), (x-qk, y-k), ..wire-style)
      line((x-qk, y-att), (target-att, y-att), ..arrow-style)

      // Attention e V -> Head Output
      let x-av = 8.9
      let target-ho = x-out - hw - 0.9
      line(prefix + "A-R", (x-av, y-att), ..wire-style)
      line(prefix + "V-R", (x-av, y-v), ..wire-style)
      line((x-av, y-att), (x-av, y-v), ..wire-style)
      line((x-av, y-k), (target-ho, y-k), ..arrow-style)

      anchor(prefix + "-in",  (x-in-split, y-k))
      anchor(prefix + "-out", (x-out + hw, y-k))
    }

    // --- Disegno delle due Head ---
    draw-head("H1",  3.55, head1-bg, head1-border, head1-title, "Head 1", [Head 1 Output,\ $bold("Sa")_1[bold(X)]$])
    draw-head("H2", -3.55, head2-bg, head2-border, head2-title, "Head 2", [Head 2 Output,\ $bold("Sa")_2[bold(X)]$])

    // --- Input X (esterno a sinistra) ---
    draw-matrix(
      "X", 0.65, 0.0, 8, 5, cell: 0.21,
      row-label: $D$, col-label: $N$,
      caption: [*Input*, $bold(X)$]
    )

    // --- Output finale concatenato (esterno a destra) ---
    draw-matrix(
      "OUT", 14.55, 0.0, 8, 5, cell: 0.21,
      row-label: $D$, col-label: $N$,
      split-at: 4, split-color: (head1-bg, head2-bg),
      caption: [Concatenate\ and transform,\ $bold(W)_c [bold("Sa")_1[bold(X)]; bold("Sa")_2[bold(X)]]$]
    )

    // --- Connessioni esterne ---
    // Da Input X alle due Head
    let x-ext-split = 1.90
    line("X-R", (x-ext-split, 0.0), ..wire-style)
    line((x-ext-split, 3.55), (x-ext-split, -3.55), ..wire-style)
    line((x-ext-split, 3.55), "H1-in", ..wire-style)
    line((x-ext-split, -3.55), "H2-in", ..wire-style)

    // Dalle due Head all'Output finale
    let x-ext-merge = 12.75
    line("H1-out", (x-ext-merge, 3.55), ..wire-style)
    line("H2-out", (x-ext-merge, -3.55), ..wire-style)
    line((x-ext-merge, 3.55), (x-ext-merge, -3.55), ..wire-style)
    line((x-ext-merge, 0.0), (13.65, 0.0), ..arrow-style)
  })
]

=== The mean of the Final Linear Combination 

During Multi-Head Attention, each head operates *independently* in its own subspace, capturing a different aspect of the sequence (e.g., syntax, coreference, or local context). Concatenating their outputs simply places these separate views side by side without letting them interact.

The final linear projection ($W_c$) solves this by:
- *Fusing the perspectives:* It mixes and weights the information from all heads into a single unified representation, as if they had been learned jointly.
- *Matching dimensions:* It projects the concatenated vector back to the original embedding size ($d_"model"$), ready for the next layer.

=== Learned and Dynamic Merging of Attention Heads

In standard Multi-Head Attention, the final projection matrix $W_c$ is *learned* during training, but it remains *static*: it combines the heads in the exact same way for every input.

To make the merging process richer or adaptive (similar in spirit to how architectures like WhisperAT learn weighted combinations across layers), several variants exist:

- *Talking-Heads Attention (Shazeer et al., 2020):* Introduces learned linear projections that mix the attention scores across heads both *before* and *after* the Softmax. This lets the heads interact throughout the attention step rather than staying independent until the end.

- *Gated Multi-Head Attention:* Learns an input-dependent gate $g_i$ for each head (often via a sigmoid) that dynamically scales how much each head contributes before applying $W_c$:
  $
    "Output" = W_c dot "Concat"(g_1 dot "head"_1, dots, g_h dot "head"_h)
  $

- *Mixture-of-Heads (MoH):* Inspired by Mixture-of-Experts, a learned router selects and weights only a subset of heads for each token, dynamically deciding which perspectives matter most for that specific input.

== Transformer Layers

Self-attention is only one component of a full *Transformer layer*. Each layer processes the sequence of token representations through two main sub-blocks:

- *Multi-head self-attention:* Allows token representations to interact with each other and exchange context across the sequence.
- *Parallel neural networks (MLP):* A fully connected network applied *independently* to each token representation to transform its features.

Both sub-blocks use two key architectural ingredients:
- *Residual connections:* The output of each sub-block is added back to its original input. This creates a direct shortcut for information—and especially for gradients during backpropagation—making deep networks much easier to train.
- *LayerNorm:* Applied after each residual addition (similar to BatchNorm, but normalizing across the features of tokens within a *single* sequence). It keeps activations well-scaled and stabilizes training.

In a real Transformer, many of these layers are stacked sequentially.

#figure(
  canvas(length: 0.95cm, {
    import draw: *

    // Helper labels
    content((0.6, 3.65), anchor: "west", [*1. Forward Pass (data flows left → right)*])

    // Container
    rect((1.3, 0.35), (12.7, 3.25),
      fill: rgb("#F4F6F8"),
      stroke: (paint: rgb("#90A4AE"), thickness: 0.8pt),
      radius: 6pt)

    // Input & Output
    rect((0.0, 1.0), (0.95, 2.0), fill: rgb("#FFFFFF"), stroke: 0.8pt)
    content((0.475, 0.7), text(size: 7.5pt)[Input])
    line((0.95, 1.5), (2.25, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))

    // Multi-head self-attention
    rect((2.25, 0.95), (4.65, 2.05),
      fill: rgb("#E08D6E"),
      stroke: (paint: rgb("#9E4B2E"), thickness: 0.8pt),
      radius: 5pt)
    content((3.45, 1.5), align(center)[#text(size: 8pt, weight: "bold")[Multi-head\ self-attention]])

    // Add 1
    circle((5.35, 1.5), radius: 0.22, fill: white, stroke: 0.8pt)
    content((5.35, 1.5), text(size: 9pt)[$+$])
    line((4.65, 1.5), (5.13, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))

    // Residual 1
    line((1.7, 1.5), (1.7, 2.7), stroke: 0.9pt + rgb("#333333"))
    line((1.7, 2.7), (5.35, 2.7), stroke: 0.9pt + rgb("#333333"))
    line((5.35, 2.7), (5.35, 1.72), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    content((3.52, 2.93), text(size: 7.2pt)[Residual connection])

    // LayerNorm 1
    line((5.57, 1.5), (6.05, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    rect((6.05, 0.95), (7.25, 2.05),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.8pt),
      radius: 4pt)
    content((6.65, 1.5), text(size: 7.5pt, weight: "bold")[Layer\ Norm])

    // Parallel MLP
    line((7.25, 1.5), (8.05, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    for k in range(5) {
      let y = 0.92 + k * 0.26
      rect((8.05, y), (9.6, y + 0.16),
        fill: rgb("#C8D8E4"),
        stroke: (paint: rgb("#5C7A91"), thickness: 0.5pt),
        radius: 1pt)
    }
    content((8.825, 0.62), text(size: 7pt)[Parallel MLP])

    // Add 2
    circle((10.3, 1.5), radius: 0.22, fill: white, stroke: 0.8pt)
    content((10.3, 1.5), text(size: 9pt)[$+$])
    line((9.6, 1.5), (10.08, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))

    // Residual 2
    line((7.65, 1.5), (7.65, 2.7), stroke: 0.9pt + rgb("#333333"))
    line((7.65, 2.7), (10.3, 2.7), stroke: 0.9pt + rgb("#333333"))
    line((10.3, 2.7), (10.3, 1.72), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    content((8.97, 2.93), text(size: 7.2pt)[Residual connection])

    // LayerNorm 2
    line((10.52, 1.5), (11.0, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    rect((11.0, 0.95), (12.2, 2.05),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.8pt),
      radius: 4pt)
    content((11.6, 1.5), text(size: 7.5pt, weight: "bold")[Layer\ Norm])

    // Output
    line((12.2, 1.5), (13.05, 1.5), mark: (end: ">"), stroke: 0.9pt + rgb("#333333"))
    rect((13.05, 1.0), (14.0, 2.0), fill: rgb("#FFFFFF"), stroke: 0.8pt)
    content((13.525, 0.7), text(size: 7.5pt)[Output])
  }),
  caption: [Forward pass through a single Transformer layer: data flows from left to right through Multi-head self-attention, residual additions, LayerNorm, and the parallel MLP.]
)

In backpropagation, the gradient flows in the opposite direction (right → left). The residual connections provide a direct path for the gradient to flow back through the network and is kept unchanged, which helps mitigate the vanishing gradient problem and allows for more effective training of deep Transformer models.

#figure(
  canvas(length: 0.95cm, {
    import draw: *

    content((0.6, 3.65), anchor: "west", [*2. Backpropagation (gradient flows right → left)*])

    // Container
    rect((1.3, 0.35), (12.7, 3.25),
      fill: rgb("#F4F6F8"),
      stroke: (paint: rgb("#90A4AE"), thickness: 0.8pt),
      radius: 6pt)

    // Faded blocks (same layout as forward pass)
    rect((0.0, 1.0), (0.95, 2.0), fill: rgb("#FFFFFF"), stroke: 0.6pt + rgb("#999999"))
    content((0.475, 0.7), text(size: 7.5pt, fill: rgb("#555555"))[Input])

    rect((2.25, 0.95), (4.65, 2.05),
      fill: rgb("#F0C5B4"),
      stroke: (paint: rgb("#B87A62"), thickness: 0.6pt),
      radius: 5pt)
    content((3.45, 1.5), align(center)[#text(size: 8pt)[Multi-head\ self-attention]])

    circle((5.35, 1.5), radius: 0.22, fill: white, stroke: 0.6pt + rgb("#888888"))
    content((5.35, 1.5), text(size: 9pt)[$+$])

    rect((6.05, 0.95), (7.25, 2.05),
      fill: rgb("#CBEFEA"),
      stroke: (paint: rgb("#6BA8A2"), thickness: 0.6pt),
      radius: 4pt)
    content((6.65, 1.5), text(size: 7.5pt)[Layer\ Norm])

    for k in range(5) {
      let y = 0.92 + k * 0.26
      rect((8.05, y), (9.6, y + 0.16),
        fill: rgb("#DDE6EE"),
        stroke: (paint: rgb("#8EA4B5"), thickness: 0.5pt),
        radius: 1pt)
    }
    content((8.825, 0.62), text(size: 7pt, fill: rgb("#555555"))[Parallel MLP])

    circle((10.3, 1.5), radius: 0.22, fill: white, stroke: 0.6pt + rgb("#888888"))
    content((10.3, 1.5), text(size: 9pt)[$+$])

    rect((11.0, 0.95), (12.2, 2.05),
      fill: rgb("#CBEFEA"),
      stroke: (paint: rgb("#6BA8A2"), thickness: 0.6pt),
      radius: 4pt)
    content((11.6, 1.5), text(size: 7.5pt)[Layer\ Norm])

    rect((13.05, 1.0), (14.0, 2.0), fill: rgb("#FFFFFF"), stroke: 0.6pt + rgb("#999999"))
    content((13.525, 0.7), text(size: 7.5pt, fill: rgb("#555555"))[Output])

    // --- Red Backpropagation Flow Line (right -> left) ---
    let bp = rgb("#C62828")
    let bp_stroke = (paint: bp, thickness: 1.3pt, dash: "dashed")

    // Main backward path
    line((13.05, 1.5), (12.2, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((11.0, 1.5), (10.52, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((10.08, 1.5), (9.6, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((8.05, 1.5), (7.25, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((6.05, 1.5), (5.57, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((5.13, 1.5), (4.65, 1.5), mark: (end: ">"), stroke: bp_stroke)
    line((2.25, 1.5), (0.95, 1.5), mark: (end: ">"), stroke: bp_stroke)

    // Residual shortcut 2 (gradient highway)
    line((10.3, 1.72), (10.3, 2.7), stroke: bp_stroke)
    line((10.3, 2.7), (7.65, 2.7), mark: (end: ">"), stroke: bp_stroke)
    line((7.65, 2.7), (7.65, 1.5), stroke: bp_stroke)
    content((8.97, 2.95), text(size: 7pt, fill: bp)[*Unchanged gradient highway*])

    // Residual shortcut 1 (gradient highway)
    line((5.35, 1.72), (5.35, 2.7), stroke: bp_stroke)
    line((5.35, 2.7), (1.7, 2.7), mark: (end: ">"), stroke: bp_stroke)
    line((1.7, 2.7), (1.7, 1.5), stroke: bp_stroke)
    content((3.52, 2.95), text(size: 7pt, fill: bp)[*Unchanged gradient highway*])
  }),
  caption: [Backpropagation through the Transformer layer (dashed red line): gradients flow from right to left. The residual connections act as direct highways, letting gradients bypass each sub-block without vanishing.]
)

== Transformer for NLP

So far we have looked at the Transformer block. 

A complete NLP pipeline built on Transformers processes text through three main stages:
1. *Tokenization:* Splits raw text into a vocabulary of smaller constituent units (tokens).
2. *Embeddings:* Maps each token to a learned vector representation.
3. *Transformer layers:* Passes the sequence of embeddings through a stack of Transformer layers.

=== Tokenization

Treating full words as tokens introduces several practical issues:
- *Out-of-vocabulary words:* Rare words or proper names will inevitably be missing from the vocabulary.
- *Punctuation:* Marks like `?` carry crucial meaning and must be explicitly encoded.
- *Morphological variants:* Words sharing the same root (e.g., _walk, walks, walked, walking_) would require separate, unrelated tokens.

Using individual characters avoids these issues, but splits text into overly small pieces and forces the network to re-learn how letters form words.

In practice, models use *sub-word tokenizers* such as *Byte Pair Encoding (BPE)*: a compromise between characters and full words that iteratively merges the most frequently occurring character pairs/sub-strings into a vocabulary containing both common words and reusable fragments.

=== Embeddings

Each token in the vocabulary $cal(V)$ is mapped to a fixed learned vector of size $D$ (the same token always maps to the same embedding):
- The $N$ input tokens are represented as a matrix $T in RR^(|cal(V)| times N)$, where each column is a one-hot vector for one token.
- The vocabulary embeddings are stored in a learned matrix $W_e in RR^(D times |cal(V)|)$.
- The input embedding matrix is computed as:
  $
    X = W_e T
  $

With typical values such as $D = 1024$ and $|cal(V)| = 30,000$, the embedding layer alone already contains a very large number of trainable parameters.

=== Transformer Model Families

Depending on the task, the embedding matrix $X$ is passed through a stack of Transformer layers arranged into one of three architectures:
1. *Encoder:* Transforms text embeddings into contextual representations useful for a variety of downstream tasks.
2. *Decoder:* Autoregressively generates a new token that continues the input sequence.
3. *Encoder-Decoder:* Used for sequence-to-sequence tasks where one text string is converted into another (e.g., machine translation).

=== Encoder Model Example: BERT

*BERT* is an encoder-only model that exploits *transfer learning*:
- *Pretraining:* Parameters are learned via *self-supervision* on a large text corpus by predicting missing (masked) words, allowing the model to learn general language statistics.
- *Fine-tuning:* The pretrained network is adapted to a specific task using a smaller supervised dataset.

*Specifications:*
- *Vocabulary:* 30,000 tokens
- *Embedding size:* $D = 1024$
- *Depth:* 24 Transformer layers (16 attention heads each; query, key, and value dimension = 64, i.e., projection matrices are $1024 times 64$)
- *MLP hidden size:* 4096
- *Parameters:* ~340 million

A masked input sentence is passed through the embedding layer and then through the stack of Transformer layers. The output is a contextual representation for each token, which is then used to predict the masked word.

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- 0. Encoder Layer Container (DISENATO PER PRIMO così non copre le frecce) ---
    rect((2.3, 0.15), (10.6, 3.85),
      fill: rgb("#F4F6F8"),
      stroke: (paint: rgb("#5C7A91"), thickness: 0.9pt),
      radius: 5pt)
    content((6.45, 3.55), text(size: 7.8pt, weight: "bold", fill: rgb("#2C3E50"))[24× Encoder Layer (inside view)])

    // --- 1. Input Tokens (stacked vertically) ---
    let tokens = ("The", "[MASK]", "ate")
    let ty = (2.8, 1.9, 1.0)
    content((0.75, 3.65), text(size: 7.5pt, weight: "bold")[Input])
    for i in range(3) {
      rect((0.0, ty.at(i) - 0.3), (1.5, ty.at(i) + 0.3),
        fill: if i == 1 { rgb("#C9B6E4") } else { rgb("#EFE6DD") },
        stroke: (paint: rgb("#7A4E9D"), thickness: 0.7pt),
        radius: 3pt)
      content((0.75, ty.at(i)), text(size: 6.5pt, weight: if i == 1 { "bold" } else { "regular" })[#tokens.at(i)])
      // Arrow directly into Bidirectional Self-Attention
      line((1.5, ty.at(i)), (2.65, ty.at(i)), mark: (end: ">"), stroke: 0.7pt + rgb("#555555"))
    }
    // Backslash davanti al + per evitare che Typst lo trasformi in "1."
    content((0.75, 0.35), text(size: 6pt, fill: rgb("#555555"))[\+ Pos. Enc.])

    // --- 2a. Bidirectional Self-Attention Box ---
    rect((2.65, 0.65), (5.05, 3.15),
      fill: rgb("#FCEAE4"),
      stroke: (paint: rgb("#9E4B2E"), thickness: 0.8pt),
      radius: 4pt)
    content((3.85, 2.9), text(size: 6.3pt, weight: "bold", fill: rgb("#9E4B2E"))[Bidirectional])
    content((3.85, 2.62), text(size: 6.3pt, weight: "bold", fill: rgb("#9E4B2E"))[Self-Attention])

    // Left & right attention nodes with cross-connections
    let ny = (2.15, 1.55, 0.95)
    for i in range(3) {
      for j in range(3) {
        line((3.05, ny.at(i)), (4.65, ny.at(j)),
          stroke: (paint: rgb("#D47A59"), thickness: if i == j { 0.8pt } else { 0.45pt }))
      }
    }
    for i in range(3) {
      circle((3.05, ny.at(i)), radius: 0.13, fill: rgb("#E08D6E"), stroke: 0.6pt + rgb("#9E4B2E"))
      circle((4.65, ny.at(i)), radius: 0.13, fill: rgb("#E08D6E"), stroke: 0.6pt + rgb("#9E4B2E"))
    }
    content((3.85, 0.4), text(size: 5.8pt, fill: rgb("#555555"))[16 heads ($d_k = 64$)])

    // Residual 1 junction dot + shortcut arc above attention
    line((2.47, 2.85), (2.47, 3.32), stroke: 0.8pt + rgb("#5C7A91"))
     line((2.47, 1.95), (2.47, 2.75), stroke: 0.8pt + rgb("#5C7A91"))
      line((2.47, 1.05), (2.47, 1.85), stroke: 0.8pt + rgb("#5C7A91"))
    line((2.47, 3.32), (5.55, 3.32), stroke: 0.8pt + rgb("#5C7A91"))
    line((5.55, 3.32), (5.55, 2.06), mark: (end: ">"), stroke: 0.8pt + rgb("#5C7A91"))

    // Attention -> Add 1
    line((5.05, 1.9), (5.39, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    circle((5.55, 1.9), radius: 0.16, fill: white, stroke: 0.7pt)
    content((5.55, 1.9), text(size: 7pt)[$+$])

    // Add 1 -> LayerNorm 1 (estesa fino a 6.05)
    line((5.71, 1.9), (6.05, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    rect((6.05, 1.25), (6.55, 2.55),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.7pt),
      radius: 2pt)
    content((6.3, 1.9), angle: 90deg, text(size: 6pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])

    // LayerNorm 1 -> MLP
    line((6.55, 1.9), (7.0, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))

    // Residual 2 junction dot + shortcut arc above MLP

    line((6.75, 1.9), (6.75, 3.32), stroke: 0.65pt + rgb("#5C7A91"))
    line((6.75, 3.32), (9.4, 3.32), stroke: 0.65pt + rgb("#5C7A91"))
    line((9.4, 3.32), (9.4, 2.06), mark: (end: ">"), stroke: 0.65pt + rgb("#5C7A91"))

    // --- 2b. Mini MLP (Fully Connected) ---
    rect((7.0, 0.65), (8.9, 3.15),
      fill: rgb("#EBF2F7"),
      stroke: (paint: rgb("#5C7A91"), thickness: 0.8pt),
      radius: 4pt)
    content((7.95, 2.9), text(size: 6.3pt, weight: "bold", fill: rgb("#2C3E50"))[MLP (FFN)])

    let in_y = (2.15, 1.55, 0.95)
    let hid_y = (2.35, 1.9, 1.45, 1.0)
    let out_y = (2.15, 1.55, 0.95)

    // Connections: input -> hidden
    for iy in in_y {
      for hy in hid_y {
        line((7.3, iy), (7.95, hy), stroke: (paint: rgb("#7FA3BC"), thickness: 0.4pt))
      }
    }
    // Connections: hidden -> output
    for hy in hid_y {
      for oy in out_y {
        line((7.95, hy), (8.6, oy), stroke: (paint: rgb("#7FA3BC"), thickness: 0.4pt))
      }
    }
    // Nodes
    for iy in in_y {
      circle((7.3, iy), radius: 0.1, fill: rgb("#C8D8E4"), stroke: 0.5pt + rgb("#456173"))
    }
    for hy in hid_y {
      circle((7.95, hy), radius: 0.1, fill: rgb("#89B0C9"), stroke: 0.5pt + rgb("#456173"))
    }
    for oy in out_y {
      circle((8.6, oy), radius: 0.1, fill: rgb("#C8D8E4"), stroke: 0.5pt + rgb("#456173"))
    }
    content((7.95, 0.4), text(size: 5.8pt, fill: rgb("#555555"))[Hidden: 4096])

    // MLP -> Add 2
    line((8.9, 1.9), (9.24, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    circle((9.4, 1.9), radius: 0.16, fill: white, stroke: 0.7pt)
    content((9.4, 1.9), text(size: 7pt)[$+$])

    // Add 2 -> LayerNorm 2
    line((9.56, 1.9), (9.85, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    rect((9.85, 1.25), (10.3, 2.55),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.7pt),
      radius: 2pt)
    content((10.075, 1.9), angle: 90deg, text(size: 5.8pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])

    // --- 3. Output / Task Head ---
    line((10.3, 1.9), (10.95, 1.9), mark: (end: ">"), stroke: 0.9pt + rgb("#444444"))
    rect((10.95, 0.9), (13.05, 2.9),
      fill: rgb("#D8E9DF"),
      stroke: (paint: rgb("#1B4332"), thickness: 0.9pt),
      radius: 4pt)
    content((12.0, 2.4), text(size: 7.5pt, weight: "bold", fill: rgb("#1B4332"))[Task Head])
    line((11.25, 2.05), (12.75, 2.05), stroke: 0.5pt + rgb("#81B29A"))
    content((12.0, 1.45), align(center)[#text(size: 6.5pt, fill: rgb("#1B4332"))[Predicts\ #emph["woman"]\ for `[MASK]`]])
  }),
  caption: [High-level architecture of BERT (Encoder): input tokens pass through 24 stacked layers, each containing bidirectional self-attention, residual connections, LayerNorm, and a token-wise MLP, before reaching the final task head.]
)


#note[BERT stands for Bidirectional Encoder Representations from Transformers. It is bidirectional because the self-attention mechanism allows each token to attend to all other tokens in the input sequence, regardless of their position.]
=== Decoder Model Example: GPT-3

While structurally very similar to an encoder, a *decoder* has a different goal: generating the next token in a sequence. *GPT-3* is an *autoregressive* generative language model that factors the joint probability of $N$ observed tokens into a product of conditional probabilities:

$
  Pr(t_1, t_2, dots, t_N) = Pr(t_1) product_(n=2)^N Pr(t_n mid(|) t_1, dots, t_(n-1))
$

Because it defines a probability distribution over text sequences, it can be used to generate new text:
1. We start with an initial prompt (or a special `<start>` token) and pass it into the network.
2. The decoder outputs a probability distribution over the next possible token.
3. We either pick the most likely token or sample from this distribution.
4. The extended sequence is fed back into the decoder to predict the next token, repeating the process to generate long passages.

*Specifications:*
- *Context length:* 2,048 tokens (batch size: 3.2 million tokens processed in parallel)
- *Embedding size:* $D = 12,288$
- *Depth:* 96 Transformer layers (some implementing sparse attention)
- *Attention heads:* 96 heads per layer ($d_q = d_k = d_v = 128$)
- *Training & size:* Trained on 300 billion tokens; *175 billion parameters*

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- 0. Decoder Layer Container ---
    rect((2.3, 0.15), (10.6, 3.85),
      fill: rgb("#F4F6F8"),
      stroke: (paint: rgb("#5C7A91"), thickness: 0.9pt),
      radius: 5pt)
    content((6.45, 3.55), text(size: 7.8pt, weight: "bold", fill: rgb("#2C3E50"))[96× Decoder Layer (inside view)])

    // --- 1. Input Tokens (stacked vertically) ---
    let tokens = ("It", "takes", "great")
    let ty = (2.8, 1.9, 1.0)
    content((0.75, 3.65), text(size: 7.5pt, weight: "bold")[Prompt])
    for i in range(3) {
      rect((0.0, ty.at(i) - 0.3), (1.5, ty.at(i) + 0.3),
        fill: rgb("#EFE6DD"),
        stroke: (paint: rgb("#7A4E9D"), thickness: 0.7pt),
        radius: 3pt)
      content((0.75, ty.at(i)), text(size: 6.5pt)[#tokens.at(i)])
      line((1.5, ty.at(i)), (2.65, ty.at(i)), mark: (end: ">"), stroke: 0.7pt + rgb("#555555"))
    }
    content((0.75, 0.35), text(size: 6pt, fill: rgb("#555555"))[\+ Pos. Enc.])

    // --- 2a. Masked (Causal) Self-Attention Box ---
    rect((2.65, 0.65), (5.05, 3.15),
      fill: rgb("#FCEAE4"),
      stroke: (paint: rgb("#9E4B2E"), thickness: 0.8pt),
      radius: 4pt)
    content((3.85, 2.9), text(size: 6.3pt, weight: "bold", fill: rgb("#9E4B2E"))[Masked (Causal)])
    content((3.85, 2.62), text(size: 6.3pt, weight: "bold", fill: rgb("#9E4B2E"))[Self-Attention])

    let ny = (2.15, 1.55, 0.95)
    for i in range(3) {
      for j in range(3) {
        if j <= i {
          line((3.05, ny.at(j)), (4.65, ny.at(i)),
            stroke: (paint: rgb("#D47A59"), thickness: if i == j { 0.85pt } else { 0.5pt }))
        }
      }
    }
    for i in range(3) {
      circle((3.05, ny.at(i)), radius: 0.13, fill: rgb("#E08D6E"), stroke: 0.6pt + rgb("#9E4B2E"))
      circle((4.65, ny.at(i)), radius: 0.13, fill: rgb("#E08D6E"), stroke: 0.6pt + rgb("#9E4B2E"))
    }
    content((3.85, 0.4), text(size: 5.8pt, fill: rgb("#555555"))[96 heads ($d_k = 128$)])

    // Residual 1 shortcut arc above attention
    line((2.47, 1.0), (2.47, 3.32), stroke: 0.8pt + rgb("#5C7A91"))
    line((2.47, 3.32), (5.55, 3.32), stroke: 0.8pt + rgb("#5C7A91"))
    line((5.55, 3.32), (5.55, 2.06), mark: (end: ">"), stroke: 0.8pt + rgb("#5C7A91"))

    // Attention -> Add 1
    line((5.05, 1.9), (5.39, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    circle((5.55, 1.9), radius: 0.16, fill: white, stroke: 0.7pt)
    content((5.55, 1.9), text(size: 7pt)[$+$])

    // Add 1 -> LayerNorm 1
    line((5.71, 1.9), (6.05, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    rect((6.05, 1.25), (6.55, 2.55),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.7pt),
      radius: 2pt)
    content((6.3, 1.9), angle: 90deg, text(size: 6pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])

    // LayerNorm 1 -> MLP
    line((6.55, 1.9), (7.0, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))

    // Residual 2 shortcut arc above MLP
    circle((6.75, 1.9), radius: 0.05, fill: rgb("#5C7A91"), stroke: none)
    line((6.75, 1.9), (6.75, 3.32), stroke: 0.65pt + rgb("#5C7A91"))
    line((6.75, 3.32), (9.4, 3.32), stroke: 0.65pt + rgb("#5C7A91"))
    line((9.4, 3.32), (9.4, 2.06), mark: (end: ">"), stroke: 0.65pt + rgb("#5C7A91"))

    // --- 2b. Mini MLP (Fully Connected) ---
    rect((7.0, 0.65), (8.9, 3.15),
      fill: rgb("#EBF2F7"),
      stroke: (paint: rgb("#5C7A91"), thickness: 0.8pt),
      radius: 4pt)
    content((7.95, 2.9), text(size: 6.3pt, weight: "bold", fill: rgb("#2C3E50"))[MLP (FFN)])

    let in_y = (2.15, 1.55, 0.95)
    let hid_y = (2.35, 1.9, 1.45, 1.0)
    let out_y = (2.15, 1.55, 0.95)

    for iy in in_y {
      for hy in hid_y {
        line((7.3, iy), (7.95, hy), stroke: (paint: rgb("#7FA3BC"), thickness: 0.4pt))
      }
    }
    for hy in hid_y {
      for oy in out_y {
        line((7.95, hy), (8.6, oy), stroke: (paint: rgb("#7FA3BC"), thickness: 0.4pt))
      }
    }
    for iy in in_y { circle((7.3, iy), radius: 0.1, fill: rgb("#C8D8E4"), stroke: 0.5pt + rgb("#456173")) }
    for hy in hid_y { circle((7.95, hy), radius: 0.1, fill: rgb("#89B0C9"), stroke: 0.5pt + rgb("#456173")) }
    for oy in out_y { circle((8.6, oy), radius: 0.1, fill: rgb("#C8D8E4"), stroke: 0.5pt + rgb("#456173")) }
    content((7.95, 0.4), text(size: 5.8pt, fill: rgb("#555555"))[$D = 12288$])

    // MLP -> Add 2
    line((8.9, 1.9), (9.24, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    circle((9.4, 1.9), radius: 0.16, fill: white, stroke: 0.7pt)
    content((9.4, 1.9), text(size: 7pt)[$+$])

    // Add 2 -> LayerNorm 2
    line((9.56, 1.9), (9.85, 1.9), mark: (end: ">"), stroke: 0.7pt + rgb("#444444"))
    rect((9.85, 1.25), (10.3, 2.55),
      fill: rgb("#99E2DC"),
      stroke: (paint: rgb("#2A7F78"), thickness: 0.7pt),
      radius: 2pt)
    content((10.075, 1.9), angle: 90deg, text(size: 5.8pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])

    // --- 3. Output / LM Head (Softmax) ---
    line((10.3, 1.9), (10.95, 1.9), mark: (end: ">"), stroke: 0.9pt + rgb("#444444"))
    rect((10.95, 0.9), (13.05, 2.9),
      fill: rgb("#D8E9DF"),
      stroke: (paint: rgb("#1B4332"), thickness: 0.9pt),
      radius: 4pt)
    content((12.0, 2.4), text(size: 7.5pt, weight: "bold", fill: rgb("#1B4332"))[LM Head])
    line((11.25, 2.05), (12.75, 2.05), stroke: 0.5pt + rgb("#81B29A"))
    content((12.0, 1.45), align(center)[#text(size: 6.3pt, fill: rgb("#1B4332"))[Softmax →\ next token:\ #emph["courage"]]])

    // --- 4. Autoregressive Feedback Loop ---
    let loop_stroke = (paint: rgb("#C62828"), thickness: 0.9pt, dash: "dashed")
    line((12.0, 0.9), (12.0, -0.3), stroke: loop_stroke)
    line((12.0, -0.3), (0.75, -0.3), stroke: loop_stroke)
    line((0.75, -0.3), (0.75, 0.15), mark: (end: ">"), stroke: loop_stroke)
    content((6.45, -0.58), text(size: 6.5pt, fill: rgb("#C62828"))[*Autoregressive loop:* append predicted token and repeat])
  }),
  caption: [High-level architecture of GPT-3 (Decoder): input tokens pass through 96 stacked layers using causal/masked self-attention (attending only to past and current tokens), residual connections, LayerNorm, and a token-wise MLP. The LM Head outputs the next token, which is appended back to the prompt.]
)

Structurally, a decoder layer (like in GPT-3) is nearly identical to an encoder layer (like in BERT): both stack Self-Attention, residual connections, LayerNorm, and a token-wise MLP. Inside the layer, the main difference is *causal masking*, which ensures each token only attends to itself and previous tokens.

At the macro level, the red feedback arrow in GPT-3 represents an *autoregressive loop*, which can visually resemble a backward skip connection or backpropagation, though it does something completely different:
- *Not backpropagation:* It does not propagate gradients or update weights. The model parameters stay frozen during generation.
- *Sequential forward passes:* Instead, the newly predicted token is simply appended to the input prompt, and the entire extended sequence runs through a fresh forward pass to predict the next token.

=== Encoder–Decoder Example: Machine Translation

Sequence-to-sequence tasks like machine translation (e.g., English → Italian) require both an *Encoder* to understand the source sentence and a *Decoder* to generate the target sentence:
- The *Encoder* processes the entire source sentence bidirectionally through Transformer layers to build output representations $X_e$ for every token.
- During training, the *Decoder* receives the ground-truth target sentence $X_d$ and learns to predict the next token at each position. During inference, it generates the translation autoregressively, one token at a time.
- *Cross-attention (encoder–decoder attention):* In the decoder layers, an extra attention block lets the decoder consult the encoder's output at every step:
  - *Queries ($Q$)* come from the *Decoder* input $X_d$ (what the decoder is currently trying to translate).
  - *Keys ($K$) and Values ($V$)* come from the *Encoder* output $X_e$ (the full meaning of the source sentence).

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- 1. Source Input (EN) ---
    rect((0.0, 0.9), (1.75, 2.7),
      fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((0.875, 2.3), text(size: 6.8pt, weight: "bold", fill: col-purple)[Source (EN)])
    content((0.875, 1.5), align(center)[#text(size: 6.2pt, style: "italic")["The cat\ sleeps"]])
    line((1.75, 1.8), (2.25, 1.8), mark: (end: ">"), stroke: 0.9pt + col-purple)

    // --- 2. Encoder Stack ---
    rect((2.25, 0.65), (4.95, 2.95),
      fill: col-purple, stroke: 0.9pt + col-purple, radius: 5pt)
    content((3.6, 2.62), text(size: 7.2pt, weight: "bold", fill: white)[ENCODER])
    rect((2.55, 0.95), (4.65, 2.25),
      fill: white, stroke: none, radius: 3pt)
    content((3.6, 1.6), align(center)[#text(size: 6.2pt, fill: col-purple)[*Bidirectional*\ Self-Attention\ + MLP + Norm]])

    // --- Cross-Attention Bridge (K, V) ---
    line((4.95, 1.8), (6.05, 1.8), mark: (end: ">"), stroke: 1.1pt + col-accent)
    content((5.5, 2.15), text(size: 6.5pt, weight: "bold", fill: col-accent)[$K, V$])
    content((5.5, 1.48), text(size: 5.3pt, fill: col-slate)[$X_e$])

    // --- 3. Decoder Stack ---
    rect((6.05, 0.65), (10.55, 2.95),
      fill: col-green, stroke: 0.9pt + col-dark, radius: 5pt)
    content((8.3, 2.62), text(size: 7.2pt, weight: "bold", fill: white)[DECODER])

    rect((6.35, 0.95), (8.25, 2.25),
      fill: col-accent, stroke: none, radius: 3pt)
    content((7.3, 1.6), align(center)[#text(size: 6.2pt, weight: "bold", fill: white)[Cross-\ Attention\ ($Q, K, V$)]])

    line((8.25, 1.6), (8.55, 1.6), mark: (end: ">"), stroke: 0.8pt + white)

    rect((8.55, 0.95), (10.25, 2.25),
      fill: white, stroke: none, radius: 3pt)
    content((9.4, 1.6), align(center)[#text(size: 6.2pt, fill: col-dark)[*Masked SA*\ + MLP\ + Softmax]])

    // --- 4. Target Output (IT) ---
    line((10.55, 1.8), (11.05, 1.8), mark: (end: ">"), stroke: 0.9pt + col-dark)
    rect((11.05, 0.9), (12.8, 2.7),
      fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((11.925, 2.3), text(size: 6.8pt, weight: "bold", fill: col-dark)[Target (IT)])
    content((11.925, 1.5), align(center)[#text(size: 6.2pt, style: "italic")["Il gatto\ dorme"]])

    // --- Autoregressive Feedback Loop (Q) ---
    let loop_stroke = (paint: col-dark, thickness: 0.85pt, dash: "dashed")
    line((11.925, 0.9), (11.925, 0.25), stroke: loop_stroke)
    line((11.925, 0.25), (7.3, 0.25), stroke: loop_stroke)
    line((7.3, 0.25), (7.3, 0.65), mark: (end: ">"), stroke: loop_stroke)
    content((9.6, 0.0), text(size: 5.8pt, fill: col-dark)[*Autoregressive $Q$:* previous target tokens fed back])
  }),
  caption: [High-level Encoder–Decoder architecture for machine translation: the encoder maps the source sentence to $X_e$ (providing $K, V$), while the decoder generates the target sentence token by token.]
)

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- Modern Cross-Attention Zoom ---
    rect((2.3, 0.35), (10.3, 3.65),
      fill: col-gray-light, stroke: (paint: col-dark, thickness: 0.9pt), radius: 5pt)
    content((6.3, 3.35), text(size: 7.2pt, weight: "bold", fill: col-dark)[Inside Cross-Attention (Decoder ↔ Encoder)])

    // Decoder Input X_d
    rect((0.0, 2.25), (1.85, 3.15), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((0.925, 2.7), align(center)[#text(size: 6.3pt, weight: "bold", fill: col-dark)[$X_d$\ (Target Decoder)]])
    line((1.85, 2.7), (2.75, 2.7), mark: (end: ">"), stroke: 0.85pt + col-dark)

    // Encoder Output X_e
    rect((0.0, 0.85), (1.85, 1.75), fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((0.925, 1.3), align(center)[#text(size: 6.3pt, weight: "bold", fill: col-purple)[$X_e$\ (Source Encoder)]])
    line((1.85, 1.3), (2.45, 1.3), stroke: 0.85pt + col-purple)
    circle((2.45, 1.3), radius: 0.05, fill: col-purple, stroke: none)
    line((2.45, 1.3), (2.45, 1.75), stroke: 0.8pt + col-purple)
    line((2.45, 1.75), (2.75, 1.75), mark: (end: ">"), stroke: 0.8pt + col-purple)
    line((2.45, 1.3), (2.45, 0.88), stroke: 0.8pt + col-purple)
    line((2.45, 0.88), (2.75, 0.88), mark: (end: ">"), stroke: 0.8pt + col-purple)

    // Projection Boxes Q, K, V
    rect((2.75, 2.38), (5.05, 3.02), fill: col-green, stroke: none, radius: 3pt)
    content((3.9, 2.7), text(size: 6pt, weight: "bold", fill: white)[$Q = b_q bold(1)^T + W_q X_d$])

    rect((2.75, 1.43), (5.05, 2.07), fill: col-purple, stroke: none, radius: 3pt)
    content((3.9, 1.75), text(size: 6pt, weight: "bold", fill: white)[$K = b_k bold(1)^T + W_k X_e$])

    rect((2.75, 0.56), (5.05, 1.2), fill: col-purple, stroke: none, radius: 3pt)
    content((3.9, 0.88), text(size: 6pt, weight: "bold", fill: white)[$V = b_v bold(1)^T + W_v X_e$])

    // Attention Scores Box
    line((5.05, 2.7), (5.55, 2.7), stroke: 0.8pt + col-slate)
    line((5.55, 2.7), (5.55, 2.22), stroke: 0.8pt + col-slate)
    line((5.05, 1.75), (5.55, 1.75), stroke: 0.8pt + col-slate)
    line((5.55, 1.75), (5.55, 2.22), stroke: 0.8pt + col-slate)
    line((5.55, 2.22), (5.95, 2.22), mark: (end: ">"), stroke: 0.85pt + col-slate)

    rect((5.95, 1.75), (8.25, 2.7), fill: col-accent, stroke: none, radius: 4pt)
    content((7.1, 2.22), align(center)[#text(size: 6.2pt, weight: "bold", fill: white)[Attention Weights\ $"Softmax"[K^T Q / sqrt(d_k)]$]])

    // Weighted Sum with V
    line((8.25, 2.22), (8.75, 2.22), stroke: 0.8pt + col-slate)
    line((8.75, 2.22), (8.75, 1.6), mark: (end: ">"), stroke: 0.8pt + col-slate)
    line((5.05, 0.88), (8.75, 0.88), stroke: 0.8pt + col-slate)
    line((8.75, 0.88), (8.75, 1.24), mark: (end: ">"), stroke: 0.8pt + col-slate)

    circle((8.75, 1.42), radius: 0.18, fill: white, stroke: 0.8pt + col-dark)
    content((8.75, 1.42), text(size: 7pt, weight: "bold", fill: col-dark)[$times$])

    // Output
    line((8.93, 1.42), (10.75, 1.42), mark: (end: ">"), stroke: 0.9pt + col-dark)
    rect((10.75, 0.92), (12.8, 1.92), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((11.775, 1.42), align(center)[#text(size: 6.2pt, weight: "bold", fill: col-dark)[Output\ $V dot "Softmax"[dots]$]])
  }),
  caption: [Detailed view of Cross-Attention: Queries ($Q$) are projected from the decoder target $X_d$, while Keys ($K$) and Values ($V$) are projected from the encoder source $X_e$.]
)

=== Encoder–Decoder Example: Whisper (Speech-to-Text)

*Whisper* uses the *exact same* Encoder–Decoder Transformer paradigm, simply replacing input text tokens with *audio features*:
1. Raw audio is converted into a *Log-Mel Spectrogram* (a 2D time–frequency representation).
2. Two *1D convolutions* process the spectrogram and downsample the time axis before passing it to the *Transformer Encoder*.
3. The *Transformer Decoder* takes special task tokens (e.g., `<|start|>`, `<|en|>`, `<|transcribe|>`) and uses *Cross-Attention* over the encoder's audio features to generate the text transcription autoregressively.
#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- 1. Audio Input ---
    rect((0.0, 0.95), (1.75, 2.65),
      fill: col-gray-light, stroke: 0.8pt + col-slate, radius: 4pt)
    content((0.875, 2.28), text(size: 6.6pt, weight: "bold", fill: col-slate)[Audio Wave])
    line((0.22, 1.55), (0.38, 1.9), (0.54, 1.3), (0.7, 1.95), (0.86, 1.35), (1.02, 1.85), (1.18, 1.35), (1.34, 1.8), (1.5, 1.55),
      stroke: (paint: col-purple, thickness: 0.9pt))

    line((1.75, 1.8), (2.2, 1.8), mark: (end: ">"), stroke: 0.85pt + col-slate)

    // --- 2. Log-Mel Spectrogram ---
    rect((2.2, 0.95), (3.85, 2.65),
      fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((3.025, 2.0), align(center)[#text(size: 6.3pt, weight: "bold", fill: col-purple)[Log-Mel\ Spectrogram]])
    content((3.025, 1.32), text(size: 5.5pt, fill: col-slate)[(80 × T)])

    line((3.85, 1.8), (4.3, 1.8), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // --- 3. Whisper Encoder ---
    rect((4.3, 0.65), (6.65, 2.95),
      fill: col-purple, stroke: 0.9pt + col-purple, radius: 5pt)
    content((5.475, 2.62), text(size: 7pt, weight: "bold", fill: white)[ENCODER])
    rect((4.55, 0.95), (6.4, 2.25),
      fill: white, stroke: none, radius: 3pt)
    content((5.475, 1.6), align(center)[#text(size: 6.1pt, fill: col-purple)[*2× Conv1D*\ + Transformer\ Encoder layers]])

    // --- Cross-Attention Bridge ---
    line((6.65, 1.8), (7.65, 1.8), mark: (end: ">"), stroke: 1.1pt + col-accent)
    content((7.15, 2.12), text(size: 6.3pt, weight: "bold", fill: col-accent)[$K, V$])
    content((7.15, 1.48), text(size: 5.3pt, fill: col-slate)[audio])

    // --- 4. Whisper Decoder ---
    rect((7.65, 0.65), (10.55, 2.95),
      fill: col-green, stroke: 0.9pt + col-dark, radius: 5pt)
    content((9.1, 2.62), text(size: 7pt, weight: "bold", fill: white)[DECODER])
    rect((7.95, 0.95), (10.25, 2.25),
      fill: col-accent, stroke: none, radius: 3pt)
    content((9.1, 1.6), align(center)[#text(size: 6.2pt, weight: "bold", fill: white)[Masked SA +\ Cross-Attention\ + MLP]])

    // --- 5. Text Output ---
    line((10.55, 1.8), (11.05, 1.8), mark: (end: ">"), stroke: 0.85pt + col-dark)
    rect((11.05, 0.95), (12.8, 2.65),
      fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((11.925, 2.28), text(size: 6.6pt, weight: "bold", fill: col-dark)[Transcript])
    content((11.925, 1.55), align(center)[#text(size: 6.1pt, style: "italic")["The cat\ sleeps."]])

    // Task tokens feeding decoder
    content((9.1, 0.25), text(size: 5.6pt, fill: col-dark)[`<|start|> <|en|> <|transcribe|>`])
    line((9.1, 0.42), (9.1, 0.65), mark: (end: ">"), stroke: 0.75pt + col-dark)
  }),
  caption: [Whisper (1/5) — High-level architecture: an Encoder–Decoder Transformer where the encoder converts a Log-Mel spectrogram into audio features ($K, V$) and the decoder autoregressively transcribes them into text.]
)

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- Whisper Encoder Inside View ---
    rect((2.0, 0.35), (10.6, 2.95),
      fill: col-gray-light, stroke: (paint: col-purple, thickness: 0.9pt), radius: 5pt)
    content((6.3, 2.65), text(size: 7.2pt, weight: "bold", fill: col-purple)[Inside Whisper Encoder (Audio Feature Pipeline)])

    // Input spectrogram
    rect((0.0, 0.9), (1.55, 2.1), fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((0.775, 1.5), align(center)[#text(size: 6pt, weight: "bold", fill: col-purple)[Log-Mel\ 80 × T]])
    line((1.55, 1.5), (2.35, 1.5), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // Conv1D 1
    rect((2.35, 0.9), (4.05, 2.1), fill: col-purple, stroke: none, radius: 4pt)
    content((3.2, 1.5), align(center)[#text(size: 6.1pt, weight: "bold", fill: white)[Conv1D + GELU\ #text(size: 5.3pt, weight: "regular")[stride 1]]])
    line((4.05, 1.5), (4.5, 1.5), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // Conv1D 2 (downsampling)
    rect((4.5, 0.9), (6.2, 2.1), fill: col-purple, stroke: none, radius: 4pt)
    content((5.35, 1.5), align(center)[#text(size: 6.1pt, weight: "bold", fill: white)[Conv1D + GELU\ #text(size: 5.3pt, weight: "regular")[stride 2 (T/2)]]])
    line((6.2, 1.5), (6.65, 1.5), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // + Sinusoidal Pos Enc
    circle((6.88, 1.5), radius: 0.22, fill: white, stroke: 0.8pt + col-purple)
    content((6.88, 1.5), text(size: 7.5pt, weight: "bold", fill: col-purple)[$+$])
    content((6.88, 0.78), text(size: 5.3pt, fill: col-slate)[Sinusoidal\ Pos. Enc.])
    line((7.1, 1.5), (7.55, 1.5), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // Transformer Encoder Blocks
    rect((7.55, 0.8), (10.2, 2.2), fill: col-accent, stroke: none, radius: 4pt)
    content((8.875, 1.5), align(center)[#text(size: 6.2pt, weight: "bold", fill: white)[N× Transformer\ Encoder Blocks\ #text(size: 5.3pt, weight: "regular")[Self-Attn + MLP]]])

    // Output to Decoder Cross-Attention
    line((10.2, 1.5), (11.05, 1.5), mark: (end: ">"), stroke: 0.9pt + col-accent)
    rect((11.05, 0.9), (13.8, 2.1), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((12.4, 1.5), align(center)[#text(size: 6pt, weight: "bold", fill: col-dark)[Audio $K, V$ → Decoder]])
  }),
  caption: [Whisper (2/5) — Audio feature pipeline in the Encoder: two 1D convolutions (the second with stride 2 to halve the temporal length) extract local acoustic patterns before sinusoidal positional encodings and Transformer blocks.]
)

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- Extended Whisper Cross-Attention (Audio <-> Text) ---
    rect((2.3, 0.35), (10.3, 3.65),
      fill: col-gray-light, stroke: (paint: col-dark, thickness: 0.9pt), radius: 5pt)
    content((6.3, 3.35), text(size: 7.2pt, weight: "bold", fill: col-dark)[Inside Whisper Cross-Attention (Text Decoder ↔ Audio Encoder)])

    // Decoder Input X_d (task tokens + previous text)
    rect((0.0, 2.25), (1.85, 3.15), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((0.925, 2.7), align(center)[#text(size: 6.1pt, weight: "bold", fill: col-dark)[$X_d$ (Text)\ #text(size: 5.1pt, weight: "regular")[tokens + prompt]]])
    line((1.85, 2.7), (2.75, 2.7), mark: (end: ">"), stroke: 0.85pt + col-dark)

    // Encoder Output X_e (audio features)
    rect((0.0, 0.85), (1.85, 1.75), fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((0.925, 1.3), align(center)[#text(size: 6.1pt, weight: "bold", fill: col-purple)[$X_e$ (Audio)\ #text(size: 5.1pt, weight: "regular")[Encoder output]]])
    line((1.85, 1.3), (2.45, 1.3), stroke: 0.85pt + col-purple)
    circle((2.45, 1.3), radius: 0.05, fill: col-purple, stroke: none)
    line((2.45, 1.3), (2.45, 1.75), stroke: 0.8pt + col-purple)
    line((2.45, 1.75), (2.75, 1.75), mark: (end: ">"), stroke: 0.8pt + col-purple)
    line((2.45, 1.3), (2.45, 0.88), stroke: 0.8pt + col-purple)
    line((2.45, 0.88), (2.75, 0.88), mark: (end: ">"), stroke: 0.8pt + col-purple)

    // Projection Boxes Q, K, V
    rect((2.75, 2.38), (5.05, 3.02), fill: col-green, stroke: none, radius: 3pt)
    content((3.9, 2.7), text(size: 6pt, weight: "bold", fill: white)[$Q = b_q bold(1)^T + W_q X_d$])

    rect((2.75, 1.43), (5.05, 2.07), fill: col-purple, stroke: none, radius: 3pt)
    content((3.9, 1.75), text(size: 6pt, weight: "bold", fill: white)[$K = b_k bold(1)^T + W_k X_e$])

    rect((2.75, 0.56), (5.05, 1.2), fill: col-purple, stroke: none, radius: 3pt)
    content((3.9, 0.88), text(size: 6pt, weight: "bold", fill: white)[$V = b_v bold(1)^T + W_v X_e$])

    // Attention Scores Box
    line((5.05, 2.7), (5.55, 2.7), stroke: 0.8pt + col-slate)
    line((5.55, 2.7), (5.55, 2.22), stroke: 0.8pt + col-slate)
    line((5.05, 1.75), (5.55, 1.75), stroke: 0.8pt + col-slate)
    line((5.55, 1.75), (5.55, 2.22), stroke: 0.8pt + col-slate)
    line((5.55, 2.22), (5.95, 2.22), mark: (end: ">"), stroke: 0.85pt + col-slate)

    rect((5.95, 1.75), (8.25, 2.7), fill: col-accent, stroke: none, radius: 4pt)
    content((7.1, 2.22), align(center)[#text(size: 6.2pt, weight: "bold", fill: white)[Attention Weights\ $"Softmax"[K^T Q / sqrt(d_k)]$]])

    // Weighted Sum with V
    line((8.25, 2.22), (8.75, 2.22), stroke: 0.8pt + col-slate)
    line((8.75, 2.22), (8.75, 1.6), mark: (end: ">"), stroke: 0.8pt + col-slate)
    line((5.05, 0.88), (8.75, 0.88), stroke: 0.8pt + col-slate)
    line((8.75, 0.88), (8.75, 1.24), mark: (end: ">"), stroke: 0.8pt + col-slate)

    circle((8.75, 1.42), radius: 0.18, fill: white, stroke: 0.8pt + col-dark)
    content((8.75, 1.42), text(size: 7pt, weight: "bold", fill: col-dark)[$times$])

    // Output
    line((8.93, 1.42), (10.75, 1.42), mark: (end: ">"), stroke: 0.9pt + col-dark)
    rect((10.75, 0.92), (13.5, 1.92), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((12.1, 1.42), align(center)[#text(size: 6.2pt, weight: "bold", fill: col-dark)[Output → Next Token]])
  }),
  caption: [Whisper (3/5) — Extended view of Cross-Attention: text Queries ($Q$) from the decoder ($X_d$) attend to audio Keys ($K$) and Values ($V$) from the encoder ($X_e$) to align spoken audio with the predicted transcript.]
)

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- Outer Container ---
    rect((1.8, 0.3), (11.2, 3.6),
      fill: col-gray-light, stroke: (paint: col-purple, thickness: 0.9pt), radius: 5pt)
    content((6.5, 3.25), text(size: 7.2pt, weight: "bold", fill: col-purple)[Inside Whisper Encoder Block (repeated $N$ times)])

    // Input
    rect((0.0, 1.15), (1.35, 2.25), fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((0.675, 1.7), align(center)[#text(size: 5.8pt, weight: "bold", fill: col-purple)[Audio\ Tokens]])
    line((1.35, 1.7), (2.25, 1.7), mark: (end: ">"), stroke: 0.85pt + col-purple)

    // Residual 1 shortcut
    line((2.0, 1.7), (2.0, 2.85), stroke: 0.75pt + col-purple)
    line((2.0, 2.85), (5.55, 2.85), stroke: 0.75pt + col-purple)
    line((5.55, 2.85), (5.55, 1.88), mark: (end: ">"), stroke: 0.75pt + col-purple)

    // LayerNorm 1
    rect((2.25, 1.05), (2.75, 2.35), fill: rgb("#99E2DC"), stroke: 0.7pt + rgb("#2A7F78"), radius: 2pt)
    content((2.5, 1.7), angle: 90deg, text(size: 5.4pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])
    line((2.75, 1.7), (3.1, 1.7), mark: (end: ">"), stroke: 0.8pt + col-slate)

    // Self-Attention
    rect((3.1, 1.05), (5.05, 2.35), fill: col-purple, stroke: none, radius: 4pt)
    content((4.075, 1.7), align(center)[#text(size: 6pt, weight: "bold", fill: white)[Multi-Head\ Self-Attention\ #text(size: 5pt, weight: "regular")[(unmasked)]]])
    line((5.05, 1.7), (5.37, 1.7), mark: (end: ">"), stroke: 0.8pt + col-slate)

    // Add 1
    circle((5.55, 1.7), radius: 0.18, fill: white, stroke: 0.8pt + col-purple)
    content((5.55, 1.7), text(size: 7pt, weight: "bold", fill: col-purple)[$+$])
    line((5.73, 1.7), (6.3, 1.7), mark: (end: ">"), stroke: 0.8pt + col-slate)

    // Residual 2 shortcut

    line((6.0, 1.7), (6.0, 2.85), stroke: 0.75pt + col-purple)
    line((6.0, 2.85), (10.35, 2.85), stroke: 0.75pt + col-purple)
    line((10.35, 2.85), (10.35, 1.88), mark: (end: ">"), stroke: 0.75pt + col-purple)

    // LayerNorm 2
    rect((6.3, 1.05), (6.8, 2.35), fill: rgb("#99E2DC"), stroke: 0.7pt + rgb("#2A7F78"), radius: 2pt)
    content((6.55, 1.7), angle: 90deg, text(size: 5.4pt, weight: "bold", fill: rgb("#114B47"))[LayerNorm])
    line((6.8, 1.7), (7.15, 1.7), mark: (end: ">"), stroke: 0.8pt + col-slate)

    // MLP
    rect((7.15, 1.05), (9.85, 2.35), fill: col-accent, stroke: none, radius: 4pt)
    content((8.5, 1.7), align(center)[#text(size: 6pt, weight: "bold", fill: white)[MLP (FFN)\ #text(size: 5pt, weight: "regular")[Linear → GELU → Linear]]])
    line((9.85, 1.7), (10.17, 1.7), mark: (end: ">"), stroke: 0.8pt + col-slate)

    // Add 2
    circle((10.35, 1.7), radius: 0.18, fill: white, stroke: 0.8pt + col-purple)
    content((10.35, 1.7), text(size: 7pt, weight: "bold", fill: col-purple)[$+$])

    // Output
    line((10.53, 1.7), (11.55, 1.7), mark: (end: ">"), stroke: 0.85pt + col-purple)
    rect((11.55, 1.15), (12.8, 2.25), fill: col-purple-pale, stroke: 0.8pt + col-purple, radius: 4pt)
    content((12.175, 1.7), align(center)[#text(size: 5.8pt, weight: "bold", fill: col-purple)[$X_e$\ (Audio)]])
  }),
  caption: [Whisper (4/5) — Inside a single Encoder block (Pre-Norm architecture): LayerNorm precedes both unmasked Multi-Head Self-Attention and the GELU MLP, each wrapped in a residual connection.]
)

#figure(
  canvas(length: 1cm, {
    import draw: *

    // --- Outer Container ---
    rect((1.6, 0.3), (11.35, 3.85),
      fill: col-gray-light, stroke: (paint: col-dark, thickness: 0.9pt), radius: 5pt)
    content((6.475, 3.5), text(size: 7.2pt, weight: "bold", fill: col-dark)[Inside Whisper Decoder Block (repeated $N$ times)])

    // Input (text tokens)
    rect((0.0, 1.35), (1.25, 2.45), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((0.625, 1.9), align(center)[#text(size: 5.6pt, weight: "bold", fill: col-dark)[Text\ Tokens]])
    line((1.25, 1.9), (2.0, 1.9), mark: (end: ">"), stroke: 0.8pt + col-dark)

    // --- Sub-block 1: Masked Self-Attention ---
    line((1.8, 1.95), (1.8, 3.05), stroke: 0.7pt + col-dark)
    line((1.8, 3.05), (4.4, 3.05), stroke: 0.7pt + col-dark)
    line((4.4, 3.05), (4.4, 2.07), mark: (end: ">"), stroke: 0.7pt + col-dark)

    rect((2.0, 1.25), (2.42, 2.55), fill: rgb("#99E2DC"), stroke: 0.65pt + rgb("#2A7F78"), radius: 2pt)
    content((2.21, 1.9), angle: 90deg, text(size: 5.2pt, weight: "bold", fill: rgb("#114B47"))[LN])
    line((2.42, 1.9), (2.62, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    rect((2.62, 1.25), (4.0, 2.55), fill: col-green, stroke: none, radius: 4pt)
    content((3.31, 1.9), align(center)[#text(size: 5.6pt, weight: "bold", fill: white)[Masked\ Self-Attn\ #text(size: 4.8pt, weight: "regular")[(causal)]]])
    line((4.0, 1.9), (4.23, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    circle((4.4, 1.9), radius: 0.16, fill: white, stroke: 0.75pt + col-dark)
    content((4.4, 1.9), text(size: 6.5pt, weight: "bold", fill: col-dark)[$+$])
    line((4.56, 1.9), (5.0, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    // --- Sub-block 2: Cross-Attention (Audio K, V) ---
    line((4.78, 1.95), (4.78, 3.05), stroke: 0.7pt + col-dark)
    line((4.78, 3.05), (7.55, 3.05), stroke: 0.7pt + col-dark)
    line((7.55, 3.05), (7.55, 2.07), mark: (end: ">"), stroke: 0.7pt + col-dark)

    rect((5.0, 1.25), (5.42, 2.55), fill: rgb("#99E2DC"), stroke: 0.65pt + rgb("#2A7F78"), radius: 2pt)
    content((5.21, 1.9), angle: 90deg, text(size: 5.2pt, weight: "bold", fill: rgb("#114B47"))[LN])
    line((5.42, 1.9), (5.62, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    rect((5.62, 1.25), (7.15, 2.55), fill: col-accent, stroke: none, radius: 4pt)
    content((6.385, 1.9), align(center)[#text(size: 5.6pt, weight: "bold", fill: white)[Cross-\ Attention\ #text(size: 4.8pt, weight: "regular")[$Q$ text · $K, V$ audio]]])

    // Audio K, V coming from Encoder (bottom)
    line((6.385, 0.52), (6.385, 1.25), mark: (end: ">"), stroke: 0.9pt + col-purple)
    content((6.385, 0.12), text(size: 5.5pt, weight: "bold", fill: col-purple)[Audio $K, V$ (from Encoder $X_e$)])

    line((7.15, 1.9), (7.38, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)
    circle((7.55, 1.9), radius: 0.16, fill: white, stroke: 0.75pt + col-dark)
    content((7.55, 1.9), text(size: 6.5pt, weight: "bold", fill: col-dark)[$+$])
    line((7.71, 1.9), (8.15, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    // --- Sub-block 3: MLP (FFN) ---
    line((7.93, 1.95), (7.93, 3.05), stroke: 0.7pt + col-dark)
    line((7.93, 3.05), (10.75, 3.05), stroke: 0.7pt + col-dark)
    line((10.75, 3.05), (10.75, 2.07), mark: (end: ">"), stroke: 0.7pt + col-dark)

    rect((8.15, 1.25), (8.57, 2.55), fill: rgb("#99E2DC"), stroke: 0.65pt + rgb("#2A7F78"), radius: 2pt)
    content((8.36, 1.9), angle: 90deg, text(size: 5.2pt, weight: "bold", fill: rgb("#114B47"))[LN])
    line((8.57, 1.9), (8.77, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    rect((8.77, 1.25), (10.35, 2.55), fill: col-green, stroke: none, radius: 4pt)
    content((9.56, 1.9), align(center)[#text(size: 5.6pt, weight: "bold", fill: white)[MLP (FFN)\ #text(size: 4.8pt, weight: "regular")[Linear → GELU\ → Linear]]])
    line((10.35, 1.9), (10.58, 1.9), mark: (end: ">"), stroke: 0.75pt + col-slate)

    circle((10.75, 1.9), radius: 0.16, fill: white, stroke: 0.75pt + col-dark)
    content((10.75, 1.9), text(size: 6.5pt, weight: "bold", fill: col-dark)[$+$])

    // Output
    line((10.91, 1.9), (11.65, 1.9), mark: (end: ">"), stroke: 0.85pt + col-dark)
    rect((11.65, 1.35), (12.8, 2.45), fill: col-green-pale, stroke: 0.8pt + col-dark, radius: 4pt)
    content((12.225, 1.9), align(center)[#text(size: 5.6pt, weight: "bold", fill: col-dark)[Next\ Layer /\ Logits]])
  }),
  caption: [Whisper (5/5) — Inside a single Decoder block: causal Masked Self-Attention, Cross-Attention (text Queries $Q$ with audio Keys/Values $K, V$ from the encoder), and a GELU MLP, each preceded by LayerNorm (`LN`) and wrapped in a residual connection.]
)