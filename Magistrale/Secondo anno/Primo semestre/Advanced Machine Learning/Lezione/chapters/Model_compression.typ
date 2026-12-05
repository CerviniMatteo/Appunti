#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3"
= Model Compression
Model compression is a set of techniques aimed at reducing the size of deep neural networks (DNNs) while maintaining their performance. This is particularly important for deploying models on resource-constrained devices, such as mobile phones, embedded systems, and IoT devices, where memory and computational resources are limited.

== Why Model Compression Matters
Deploying models on resource-constrained devices is challenging because large networks require significant memory and computational power to run efficiently.

When deploying deep neural networks (DNNs) on mobile devices, developers must also consider app-store download limits, as the model directly contributes to the overall application size.

From a hardware perspective, different operations have vastly different *energy costs* (as shown in the figure below):
#figure(
  image("../images/5/1.png", width: 70%),
)
- *Arithmetic operations:* Adding two 32-bit integers serves as our baseline unit of energy cost ($0.1 "pJ"$, relative cost $= 1$). By comparison, 32-bit floating-point addition is $9 times$ more expensive ($0.9 "pJ"$). Multiplication is significantly costlier for both data types ($31 times$ for integers and $37 times$ for floats).
- *Memory access (the main bottleneck):* Fetching data from memory dominates energy consumption. Accessing on-chip SRAM cache costs $50 times$ more energy than an integer addition, while accessing off-chip DRAM costs *$6,400 times$* more ($640 "pJ"$).

Because memory reads—especially from DRAM—are orders of magnitude more expensive than arithmetic operations, reducing model size and minimizing off-chip memory access are critical for efficient hardware execution.

While computing on the cloud is often more efficient than on-device computation, it introduces latency and privacy concerns. Therefore, model compression techniques are essential for deploying DNNs on resource-constrained devices.
#figure(
  image("../images/5/2.png", width: 40%),
)
Model compression techniques and compact architectures aim to reduce the number of parameters and floating-point operations (FLOPs) in a network while preserving accuracy:

- *Scaling vs. Efficiency in CNNs:* Historically, larger convolutional neural networks (CNNs) with more parameters achieved higher accuracy on ImageNet at the cost of heavy computation and memory usage. Modern, more efficient architectures drastically reduce parameters and FLOPs while maintaining competitive accuracy. For example, EfficientNet systematically balances network depth, width, and input resolution to achieve a superior accuracy-to-computation trade-off.
#figure(
  image("../images/5/3.png", width: 40%),
)

- *Exponential Growth of Transformers:* The parameter growth in Transformer networks—shown below—is even more pronounced, largely because dense, fully connected layers inside each self-attention and feed-forward block contain a massive number of parameters:
#figure(
  image("../images/5/4.png", width: 70%),
)
  - *Megatron-LM:* A 72-layer GPT-2 model with $8.3$ billion parameters, trained using 8-way model parallelism and 64-way data parallelism across $512$ GPUs.
  - *GPT-3:* An autoregressive language model scaling up to $175$ billion parameters.

- *Broader Motivation for Compression:* Storing—let alone training—these massive CNN and Transformer models requires multi-GPU clusters that are out of reach for most practitioners. Consez  quently, the motivation for model compression has expanded beyond mobile and edge deployment: it is now equally critical for training and running models under tighter hardware constraints, such as using fewer GPUs
#text(size: 0.85em)[
#table(
  
  columns: (auto, auto, auto),
  stroke:none,
  fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { none },
  table.hline(stroke: 0.05em + palettes.light.def),
  [*Approach*], [*How it works*], [*Potential benefit*],
  table.hline(stroke: 0.05em + palettes.light.def),
  [Weight sharing], [Reuse parameter values across multiple weights, for example by assigning weights to shared groups or codebook entries.], [Reduces the number of distinct values that need to be stored; often works well with compact encoding.],
  [Network pruning], [Remove weights, connections, channels, or other components that contribute little to the model's predictions.], [Can reduce model size and computation; speed gains depend on hardware support for sparse or smaller models.],
  [Low-rank matrix and \ tensor decomposition], [Approximate large weight matrices or tensors using products of smaller, lower-rank factors.], [Reduces parameter count and may lower computation, with possible accuracy loss if the approximation is too aggressive.],
  [Knowledge distillation], [Train a smaller student model to imitate a larger teacher's predictions or learned representations.], [Transfers useful behavior into a compact model, including one with a different architecture.],
  [Quantization], [Represent weights and sometimes activations with fewer bits than standard floating-point formats.], [Lowers storage and memory traffic; can accelerate inference on hardware supporting low-precision operations.],
  [Low-resource and \ efficient architectures], [Design networks with efficient operations and compact blocks, balancing depth, width, and input resolution for the target hardware.], [Builds efficiency into the model, balancing accuracy against parameter count, computation, and device constraints.],
  table.hline(stroke: 0.05em + palettes.light.def)
)
]

== Standard Weight Sharing (Convolutional Connectivity)
Unlike post-training compression methods (such as pruning or quantization), standard weight sharing is an *architectural constraint applied prior to training*.

Which involves sharing weights between layers or structures within layers (e.g., filters in CNNs)

#figure(
  cetz.canvas(length: 0.8cm, {
    import cetz.draw: *

    // Palette fedele all'originale
    let fill-front = rgb("#ebd3d3")
    let fill-side  = rgb("#dfbfbf")
    let fill-top   = rgb("#f5e6e6")
    let stroke-vol = 0.7pt + rgb("#4a3b3b")

    let fill-patch-front = rgb("#d9b3b3")
    let fill-patch-side  = rgb("#c49696")
    let fill-patch-top   = rgb("#e6c7c7")
    let stroke-patch     = 0.7pt + rgb("#3a2a2a")

    // Parametri parallelepipedo 32x32x3
    let x0 = 0
    let y0 = 0
    let w = 0.35   // profondità (3)
    let h = 3.8    // altezza (32)
    let dx = 1.1   // proiezione profondità X (32)
    let dy = 1.1   // proiezione profondità Y (32)

    // 1. Volume principale (32x32x3)
    // Faccia laterale destra (in prospettiva)
    line(
      (x0 + w, y0),
      (x0 + w + dx, y0 + dy),
      (x0 + w + dx, y0 + h + dy),
      (x0 + w, y0 + h),
      close: true,
      fill: fill-side, stroke: stroke-vol
    )
    // Faccia superiore
    line(
      (x0, y0 + h),
      (x0 + dx, y0 + h + dy),
      (x0 + w + dx, y0 + h + dy),
      (x0 + w, y0 + h),
      close: true,
      fill: fill-top, stroke: stroke-vol
    )
    // Faccia frontale (sottile, larghezza = 3)
    rect(
      (x0, y0),
      (x0 + w, y0 + h),
      fill: fill-front, stroke: stroke-vol
    )

    // 2. Patch 5x5x3 (posizionato sulla faccia destra e sporgente verso il neurone)
    // Coordinate sulla faccia destra del volume
    let px = x0 + w + 0.32
    let py = y0 + 1.55
    let pdx = 0.42  // larghezza patch (5)
    let pdy = 0.42  // profondità patch (5)
    let ph  = 1.05  // altezza patch (5)
    let pw  = 0.22  // spessore in rilievo verso destra

    // Faccia superiore del patch
    line(
      (px, py + ph),
      (px + pdx, py + ph + pdy),
      (px + pdx + pw, py + ph + pdy),
      (px + pw, py + ph),
      close: true,
      fill: fill-patch-top, stroke: stroke-patch
    )
    // Faccia frontale-sinistra del patch (verso l'osservatore)
    rect(
      (px, py),
      (px + pw, py + ph),
      fill: fill-patch-front, stroke: stroke-patch
    )
    // Faccia destra del patch (da cui partono i 4 collegamenti)
    line(
      (px + pw, py),
      (px + pw + pdx, py + pdy),
      (px + pw + pdx, py + ph + pdy),
      (px + pw, py + ph),
      close: true,
      fill: fill-patch-side, stroke: stroke-patch
    )

    // 3. Neurone nascosto (cerchio azzurro)
    let neuron = (3.4, 2.35)
    let r = 0.16

    // 4. Raggi di connessione (dai 4 vertici della faccia destra del patch al neurone)
    let ray-stroke = 0.65pt + rgb("#222222")
    line((px + pw, py), (neuron.at(0) - r, neuron.at(1)), stroke: ray-stroke)
    line((px + pw, py + ph), (neuron.at(0) - r, neuron.at(1)), stroke: ray-stroke)
    line((px + pw + pdx, py + pdy), (neuron.at(0) - r, neuron.at(1)), stroke: ray-stroke)
    line((px + pw + pdx, py + ph + pdy), (neuron.at(0) - r, neuron.at(1)), stroke: ray-stroke)

    // Disegna il cerchio sopra le punte dei raggi
    circle(neuron, radius: r, fill: rgb("#c6d9f1"), stroke: 0.7pt + rgb("#2b3a4a"))

    // 5. Etichette esattamente come nell'immagine originale
    // "3" sotto la base frontale
    content((x0 + w / 2, y0 - 0.25), text(size: 8.5pt)[3])
    // "32" lungo il bordo diagonale inferiore
    content((x0 + w + dx / 2 + 0.35, y0 + dy / 2 - 0.15), text(size: 8.5pt)[32])
    // "32" a destra dell'altezza
    content((x0 + w + dx + 0.35, y0 + dy + h * 0.72), text(size: 8.5pt)[32])
    // "a hidden neuron in next layer" in blu sopra il neurone
    content(
      (neuron.at(0) - 0.55, neuron.at(1) + 0.75),
      text(fill: rgb("#1f497d"), size: 7.5pt)[a hidden neuron\ in next layer]
    )
  })
)

- *Mechanism (Local Connectivity + Shared Kernels):* Instead of connecting a hidden neuron to the entire $32 times 32 times 3$ input volume ($3,072$ weights), each neuron connects only to a small local receptive field (e.g., a $5 times 5 times 3$ patch, requiring just $75$ weights). Connectivity remains *local in space* ($5 times 5$) yet *full in depth* (spanning all $3$ input channels), with the same filter weights shared across spatial positions.
- *Key Advantages:* Dramatically reduces the total parameter count and memory footprint while preserving dense matrix operations—completely *avoiding the irregular sparsity* overhead introduced by unstructured pruning.
- *Main Limitation:* Determining the optimal degree of weight sharing (e.g., kernel size or grouping strategy) is non-trivial; sharing too aggressively can cause significant accuracy degradation depending on the network architecture and task.

#figure(
  cetz.canvas(length: 0.9cm, {
    import cetz.draw: *

    // Palette coerente con il grafico precedente
    let fill-in   = rgb("#ebd3d3")
    let stroke-in = 0.8pt + rgb("#4a3b3b")
    let fill-hid  = rgb("#c6d9f1")
    let stroke-hid = 0.8pt + rgb("#2b3a4a")

    // Colori per i 3 gruppi di pesi condivisi (w1, w2, w3)
    let c-w1 = rgb("#c0392b") // rosso mattone
    let c-w2 = rgb("#2980b9") // blu
    let c-w3 = rgb("#27ae60") // verde salvia

    let r = 0.24
    let x-in = 0
    let x-hid = 3.2

    // Coordinate nodi Input (4 nodi)
    let in-nodes = (
      (x-in, 3.0),
      (x-in, 2.0),
      (x-in, 1.0),
      (x-in, 0.0),
    )

    // Coordinate nodi Hidden (3 nodi)
    let hid-nodes = (
      (x-hid, 2.5),
      (x-hid, 1.5),
      (x-hid, 0.5),
    )

    // Matrice di assegnazione dei pesi condivisi: (indice_in, indice_hid, colore, stile)
    let connections = (
      (0, 0, c-w1, "solid"),
      (0, 1, c-w2, "dashed"),
      (0, 2, c-w3, "dotted"),
      (1, 0, c-w3, "dotted"),
      (1, 1, c-w1, "solid"),
      (1, 2, c-w2, "dashed"),
      (2, 0, c-w2, "dashed"),
      (2, 1, c-w3, "dotted"),
      (2, 2, c-w1, "solid"),
      (3, 0, c-w1, "solid"),
      (3, 1, c-w2, "dashed"),
      (3, 2, c-w3, "dotted"),
    )

    // Disegna le connessioni colorate/stilizzate in base al peso condiviso
    for conn in connections {
      let (i, j, col, dash-style) = conn
      let p1 = in-nodes.at(i)
      let p2 = hid-nodes.at(j)
      line(
        (p1.at(0) + r, p1.at(1)),
        (p2.at(0) - r, p2.at(1)),
        stroke: (paint: col, thickness: 1pt, dash: if dash-style == "solid" { none } else { dash-style })
      )
    }

    // Disegna i nodi Input
    for (idx, pos) in in-nodes.enumerate() {
      circle(pos, radius: r, fill: fill-in, stroke: stroke-in)
      content(pos, text(size: 8pt)[$x_#(idx + 1)$])
    }

    // Disegna i nodi Hidden
    for (idx, pos) in hid-nodes.enumerate() {
      circle(pos, radius: r, fill: fill-hid, stroke: stroke-hid)
      content(pos, text(size: 8pt)[$h_#(idx + 1)$])
    }

    // Etichette dei layer
    content((x-in, 3.65), text(size: 8.5pt, weight: "bold")[Input Layer])
    content((x-hid, 3.65), text(size: 8.5pt, weight: "bold")[Hidden Layer])

    // Legenda / Codebook dei pesi condivisi a destra
    let lx = 4.6
    rect((lx - 0.3, 0.3), (lx + 3.4, 2.8), fill: rgb("#faf7f7"), stroke: 0.6pt + rgb("#b28d8d"), radius: 3pt)
    content((lx + 1.55, 2.45), text(size: 8.5pt, weight: "bold")[Shared Weight Pool])

    // Voce w1
    line((lx, 1.9), (lx + 0.7, 1.9), stroke: (paint: c-w1, thickness: 1.3pt))
    content((lx + 0.9, 1.9), text(size: 8pt)[$w_1$ (4 connections)], anchor: "west")

    // Voce w2
    line((lx, 1.35), (lx + 0.7, 1.35), stroke: (paint: c-w2, thickness: 1.3pt, dash: "dashed"))
    content((lx + 0.9, 1.35), text(size: 8pt)[$w_2$ (4 connections)], anchor: "west")

    // Voce w3
    line((lx, 0.8), (lx + 0.7, 0.8), stroke: (paint: c-w3, thickness: 1.3pt, dash: "dotted"))
    content((lx + 0.9, 0.8), text(size: 8pt)[$w_3$ (4 connections)], anchor: "west")

    // Nota riassuntiva in basso
    content(
      (lx + 1.55, -0.15),
      text(size: 7.5pt, fill: rgb("#444444"))[$4 times 3 = 12$ edges $arrow.r$ only *$3$ unique weights*]
    )
  }),
  caption: [Weight sharing in a fully connected layer: multiple edges share the same parameter value from a shared weight pool ($w_1, w_2, w_3$).]
)

== Model Compression: Network Pruning
Network pruning is one of the most widely used techniques for reducing the parameter count, storage footprint, and inference latency of a pretrained DNN.

#figure(
  cetz.canvas(length: 0.72cm, {
    import cetz.draw: *

    // Stili coerenti con la slide
    let node-fill   = rgb("#cfe2f3")
    let node-stroke = 0.8pt + rgb("#2b3a4a")
    let edge-stroke = 0.75pt + rgb("#1a1a1a")
    let dash-stroke = 0.65pt + rgb("#333333")
    let r = 0.28

    // Helper per calcolare i centri dei nodi di una rete centrata in cx
    let get-layers(cx) = (
      (-2.0, -1.0, 0.0, 1.0, 2.0).map(dx => (cx + dx, 4.5)),
      (-1.5, -0.5, 0.5, 1.5).map(dx => (cx + dx, 3.0)),
      (-1.0, 0.0, 1.0).map(dx => (cx + dx, 1.5)),
      (-0.5, 0.5).map(dx => (cx + dx, 0.0)),
    )

    // Helper per disegnare un arco orientato dal bordo del nodo p1 al bordo del nodo p2
    let draw-edge(p1, p2) = {
      let dx = p2.at(0) - p1.at(0)
      let dy = p2.at(1) - p1.at(1)
      let dist = calc.sqrt(dx * dx + dy * dy)
      let ux = dx / dist
      let uy = dy / dist
      line(
        (p1.at(0) + ux * r, p1.at(1) + uy * r),
        (p2.at(0) - ux * r, p2.at(1) - uy * r),
        stroke: edge-stroke,
        mark: (end: ">", size: 0.12, fill: rgb("#1a1a1a"))
      )
    }

    // 1. ORIGINAL NETWORK
    let cx1 = 0.0
    let L1 = get-layers(cx1)
    content((cx1, 5.3), text(size: 8.5pt)[original network])

    for l in range(3) {
      for p1 in L1.at(l) {
        for p2 in L1.at(l + 1) {
          draw-edge(p1, p2)
        }
      }
    }
    for layer in L1 {
      for pos in layer {
        circle(pos, radius: r, fill: node-fill, stroke: node-stroke)
      }
    }

    // 2. PRUNING
    let cx2 = 6.2
    let L2 = get-layers(cx2)
    content((cx2, 5.3), text(size: 8.5pt)[pruning])

    let pruned-edges = (
      (0, 0, 2), (1, 0, 0), (2, 0, 3), (3, 0, 0), (4, 0, 2),
      (0, 1, 0), (2, 1, 0), (2, 1, 2), (3, 1, 2),
      (0, 2, 1), (2, 2, 0),
    )

    for (i, l, j) in pruned-edges {
      draw-edge(L2.at(l).at(i), L2.at(l + 1).at(j))
    }

    let active-nodes = (
      (0, 0), (0, 1), (0, 2), (0, 3), (0, 4),
      (1, 0), (1, 2), (1, 3),
      (2, 0), (2, 2),
      (3, 0), (3, 1),
    )
    for (l, i) in active-nodes {
      circle(L2.at(l).at(i), radius: r, fill: node-fill, stroke: node-stroke)
    }

    content((cx2 - 2.5, 3.75), text(size: 7.5pt)[pruning\ synapses], anchor: "east")
    line((cx2 - 2.5, 3.75), (cx2 - 1.5, 3.75), stroke: (dash: "dashed", thickness: 0.7pt), mark: (end: ">", size: 0.12))

    content((cx2 - 3.0, 1.5), text(size: 7.5pt)[pruning\ neurons], anchor: "east")
    line((cx2 - 2.85, 1.5), (cx2 - 1.5, 1.5), stroke: (dash: "dashed", thickness: 0.7pt), mark: (end: ">", size: 0.12))

    // 3. WEIGHT SHARING
    let cx3 = 12.2
    let L3 = get-layers(cx3)
    content((cx3, 5.3), text(size: 8.5pt)[weight sharing])

    for (i, l, j) in pruned-edges {
      draw-edge(L3.at(l).at(i), L3.at(l + 1).at(j))
    }
    for (l, i) in active-nodes {
      circle(L3.at(l).at(i), radius: r, fill: node-fill, stroke: node-stroke)
    }

    let box1 = (cx3 - 2.55, 3.35)
    rect((box1.at(0) - 0.65, box1.at(1) - 0.25), (box1.at(0) + 0.65, box1.at(1) + 0.25), fill: white, stroke: 0.7pt + black)
    content(box1, text(size: 7pt, font: "DejaVu Sans Mono")[0x3d9c])

    line((cx3 - 1.3, 4.15), (box1.at(0), box1.at(1) + 0.25), stroke: (dash: "dotted", thickness: 0.7pt), mark: (end: ">", size: 0.1))
    line((cx3 + 0.3, 4.15), (box1.at(0) + 0.25, box1.at(1) + 0.25), stroke: (dash: "dotted", thickness: 0.7pt), mark: (end: ">", size: 0.1))

    let box2 = (cx3 - 2.35, 1.45)
    rect((box2.at(0) - 0.65, box2.at(1) - 0.25), (box2.at(0) + 0.65, box2.at(1) + 0.25), fill: white, stroke: 0.7pt + black)
    content(box2, text(size: 7pt, font: "DejaVu Sans Mono")[0xf48a])

    line((cx3 - 1.35, 2.45), (box2.at(0), box2.at(1) + 0.25), stroke: (dash: "dotted", thickness: 0.7pt), mark: (end: ">", size: 0.1))
    line((cx3 + 0.1, 2.45), (box2.at(0) + 0.25, box2.at(1) + 0.25), stroke: (dash: "dotted", thickness: 0.7pt), mark: (end: ">", size: 0.1))
  })
)



- *Core Workflow:* After removing low-importance synapses or neurons, predictive performance is typically recovered by *retraining (fine-tuning)* the remaining weights.
- *Iterative Pruning:* Instead of removing all parameters in a single step, *iterative weight pruning* alternates between pruning and retraining across multiple cycles until the target compression ratio or accuracy–size trade-off is reached.

#figure(
  cetz.canvas(length: 0.72cm, {
    import cetz.draw: *

    // Stili coerenti con la slide
    let box-fill    = rgb("#c6d9f1")
    let box-stroke  = 1pt + rgb("#222222")
    let arrow-fill  = rgb("#cfe2f3")
    let node-fill   = rgb("#cfe2f3")
    let node-stroke = 0.8pt + rgb("#2b3a4a")
    let edge-stroke = 0.75pt + rgb("#1a1a1a")
    let r = 0.28

    // ==========================================
    // 1. DIAGRAMMA DI FLUSSO A SINISTRA
    // ==========================================
    let bx = -5.5
    let bw = 3.8
    let bh = 1.15

    // Blocco 1: Train Connectivity
    rect((bx - bw/2, 3.8), (bx + bw/2, 3.8 + bh), fill: box-fill, stroke: box-stroke, radius: 4pt)
    content((bx, 3.8 + bh/2), text(size: 8.5pt, weight: "bold")[Train Connectivity])

    // Freccia a blocco verso il basso (1 -> 2)
    line(
      (bx - 0.14, 3.75), (bx + 0.14, 3.75),
      (bx + 0.14, 3.35), (bx + 0.28, 3.35),
      (bx, 3.05),
      (bx - 0.28, 3.35), (bx - 0.14, 3.35),
      close: true, fill: arrow-fill, stroke: 0.7pt + black
    )

    // Blocco 2: Prune Connections
    let y2 = 1.85
    rect((bx - bw/2, y2), (bx + bw/2, y2 + bh), fill: box-fill, stroke: box-stroke, radius: 4pt)
    content((bx, y2 + bh/2), text(size: 8.5pt, weight: "bold")[Prune Connections])

    // Freccia a blocco verso il basso (2 -> 3)
    line(
      (bx - 0.14, 1.8), (bx + 0.14, 1.8),
      (bx + 0.14, 1.4), (bx + 0.28, 1.4),
      (bx, 1.1),
      (bx - 0.28, 1.4), (bx - 0.14, 1.4),
      close: true, fill: arrow-fill, stroke: 0.7pt + black
    )

    // Blocco 3: Train Weights
    let y3 = -0.1
    rect((bx - bw/2, y3), (bx + bw/2, y3 + bh), fill: box-fill, stroke: box-stroke, radius: 4pt)
    content((bx, y3 + bh/2), text(size: 8.5pt, weight: "bold")[Train Weights])

    // Freccia di ciclo iterativo a destra (Train Weights -> Prune Connections)
    let rx = bx + bw/2
    let loop-x = rx + 0.55
    let ym3 = y3 + bh/2
    let ym2 = y2 + bh/2
    line(
      (rx + 0.05, ym3 - 0.1),
      (loop-x + 0.1, ym3 - 0.1),
      (loop-x + 0.1, ym2 + 0.1),
      (rx + 0.32, ym2 + 0.1),
      (rx + 0.32, ym2 + 0.24),
      (rx + 0.05, ym2),
      (rx + 0.32, ym2 - 0.24),
      (rx + 0.32, ym2 - 0.1),
      (loop-x - 0.1, ym2 - 0.1),
      (loop-x - 0.1, ym3 + 0.1),
      (rx + 0.05, ym3 + 0.1),
      close: true, fill: arrow-fill, stroke: 0.7pt + black
    )

    // ==========================================
    // HELPER RETI NEURALI
    // ==========================================
    let get-layers(cx) = (
      (-2.0, -1.0, 0.0, 1.0, 2.0).map(dx => (cx + dx, 4.5)),
      (-1.5, -0.5, 0.5, 1.5).map(dx => (cx + dx, 3.0)),
      (-1.0, 0.0, 1.0).map(dx => (cx + dx, 1.5)),
      (-0.5, 0.5).map(dx => (cx + dx, 0.0)),
    )

    let draw-edge(p1, p2) = {
      let dx = p2.at(0) - p1.at(0)
      let dy = p2.at(1) - p1.at(1)
      let dist = calc.sqrt(dx * dx + dy * dy)
      let ux = dx / dist
      let uy = dy / dist
      line(
        (p1.at(0) + ux * r, p1.at(1) + uy * r),
        (p2.at(0) - ux * r, p2.at(1) - uy * r),
        stroke: edge-stroke,
        mark: (end: ">", size: 0.12, fill: rgb("#1a1a1a"))
      )
    }

    // ==========================================
    // 2. BEFORE PRUNING (cx = 0.5)
    // ==========================================
    let cx1 = 0.5
    let L1 = get-layers(cx1)
    content((cx1, 5.25), text(size: 8.5pt)[before pruning])

    for l in range(3) {
      for p1 in L1.at(l) {
        for p2 in L1.at(l + 1) {
          draw-edge(p1, p2)
        }
      }
    }
    for layer in L1 {
      for pos in layer {
        circle(pos, radius: r, fill: node-fill, stroke: node-stroke)
      }
    }

    // ==========================================
    // 3. AFTER PRUNING (cx = 6.8)
    // ==========================================
    let cx2 = 6.8
    let L2 = get-layers(cx2)
    content((cx2, 5.25), text(size: 8.5pt)[after pruning])

    let pruned-edges = (
      (0, 0, 2), (1, 0, 0), (2, 0, 3), (3, 0, 0), (4, 0, 2),
      (0, 1, 0), (2, 1, 0), (2, 1, 2), (3, 1, 2),
      (0, 2, 1), (2, 2, 0),
    )

    for (i, l, j) in pruned-edges {
      draw-edge(L2.at(l).at(i), L2.at(l + 1).at(j))
    }

    let active-nodes = (
      (0, 0), (0, 1), (0, 2), (0, 3), (0, 4),
      (1, 0), (1, 2), (1, 3),
      (2, 0), (2, 2),
      (3, 0), (3, 1),
    )
    for (l, i) in active-nodes {
      circle(L2.at(l).at(i), radius: r, fill: node-fill, stroke: node-stroke)
    }

    // Annotazioni centrali tra le due reti
    content((cx2 - 3.0, 3.75), text(size: 7.5pt)[pruning\ synapses], anchor: "east")
    line((cx2 - 2.85, 3.75), (cx2 - 2.1, 3.75), stroke: (dash: "dashed", thickness: 0.7pt), mark: (end: ">", size: 0.12))

    content((cx2 - 3.0, 1.5), text(size: 7.5pt)[pruning\ neurons], anchor: "east")
    line((cx2 - 2.85, 1.5), (cx2 - 2.1, 1.5), stroke: (dash: "dashed", thickness: 0.7pt), mark: (end: ">", size: 0.12))
  }),
  caption: [Pipeline iterativa di Network Pruning (Han et al., 2015): addestramento iniziale della connettività, rimozione di sinapsi e neuroni ridondanti, e ri-addestramento dei pesi rimanenti.]
)

#note[
  *Biological Analogy (Synaptic Pruning in the Brain):* From a neuroscience perspective, human learning relies on an analogous iterative pruning mechanism to eliminate redundant connections:
  - *Birth (first few months):* approximately $50$ trillion synapses are formed.
  - *1 year old:* Synaptic density peaks at approximately $1,000$ trillion synapses.
  - *Childhood (by age 10):* Active pruning eliminates unused pathways, stabilizing at roughly $500$ trillion synapses.
  #figure(
    image("../images/5/5.png", width: 70%),
  )
]

=== Magnitude-Based Pruning (MBP)

Pruning methods can be grouped into four main categories based on how parameter importance is determined:

1. *Magnitude-Based Pruning:* Removes weights with the smallest absolute values ($|w|$) based on a fixed threshold or target sparsity percentage, applied either layer-wise or globally.
2. *Regularization-Based Pruning:* Adds a sparsity-inducing penalty term (such as $L_1$, $L_2$, or Lasso regularization) to the training objective to drive unimportant weights toward zero before pruning them.
3. *Sensitivity-Based Pruning:* Evaluates how much the loss function changes when individual weights are removed (e.g., via first- or second-order Taylor approximations) and prunes those with minimal impact on loss.
4. *Search-Based Approaches:* Uses optimization or search strategies—such as evolutionary algorithms, particle filters, or reinforcement learning—to discover and retain the most salient subnetworks or pathways for a given task.

=== Magnitude-Based Pruning (MBP)

The simplest and most common pruning strategy removes parameters whose absolute values are closest to zero:

- *Selection Criteria:* Weights (or entire units, scored by the $L_1$-norm / sum of absolute incoming weights) are removed either by setting a *magnitude threshold* or by specifying a *target pruning percentage*.
- *Global vs. Layer-Wise Pruning:* Pruning thresholds or percentages can be applied per layer or globally across the entire network. *Global MBP* generally outperforms layer-wise MBP because it allocates sparsity flexibly—keeping critical, salient layers denser while pruning redundant layers more aggressively.
- *Practical Appeal:* MBP is straightforward to implement and performs reliably across a wide range of architectures and tasks.

// Helper per blocchi algoritmo coerenti con lo stile scholia
#let algo-box(title, body) = {
  block(
    width: 100%,
    inset: 10pt,
    fill: palettes.light.def.transparentize(94%),
    stroke: (left: 2.5pt + palettes.light.def, rest: 0.5pt + palettes.light.def.transparentize(60%)),
    [
      #text(weight: "bold", fill: palettes.light.def)[#title]
      #v(4pt)
      #line(length: 100%, stroke: 0.4pt + palettes.light.def.transparentize(50%))
      #v(4pt)
      #body
    ]
  )
}

In *Magnitude-Based Pruning (MBP)*, parameter importance is approximated directly by the absolute value of each weight ($|w_i|$): weights close to zero contribute very little to the output activations and can be safely zeroed out using a binary mask $M in {0, 1}^(|W|)$.

Depending on how pruning and fine-tuning are scheduled, MBP is applied in two main ways:

- *One-Shot Pruning + Retraining:* All target weights below a threshold $tau$ (or bottom $p%$) are pruned in a single step, followed by a single retraining phase. While fast, removing a large fraction of parameters at once can cause a severe accuracy drop from which the network struggles to recover.

#algo-box("Algorithm 1: One-Shot MBP")[
  *Input:* Architecture $f(x; W)$, threshold $tau$ \
  1. *Initialize* network weights $W$ \
  2. *Train* $f(x; W)$ until convergence \
  3. *Compute mask:* $M_i = bb(1)(|W_i| >= tau)$ \
  4. *Prune:* $W arrow.l W dot.o M$ \
  5. *Retrain* surviving weights ($W_i$ where $M_i = 1$) until convergence \
  *Output:* Sparse network $f(x; W dot.o M)$
]
- *Iterative Pruning + Retraining:* Pruning is performed gradually over $K$ cycles. In each iteration, only a small fraction of the remaining weights is removed before retraining, allowing the surviving connections to adapt and redistribute representational capacity. This consistently achieves higher sparsity with minimal accuracy degradation.

#algo-box("Algorithm 2: Iterative MBP")[
  *Input:* Architecture $f(x; W)$, iterations $K$, schedule ${tau_k}_(k=1)^K$ \
  1. *Initialize* weights $W$ and mask $M = bold(1)$ \
  2. *Train* $f(x; W)$ until convergence \
  3. *For* $k = 1, dots, K$ *do:* \
      #h(1em) *a.* Update mask: $M_i arrow.l M_i dot bb(1)(|W_i| >= tau_k)$ \
      #h(1em) *b.* Apply pruning: $W arrow.l W dot.o M$ \
      #h(1em) *c.* *Retrain* active weights until convergence \
  4. *End For* \
  *Output:* Sparse network $f(x; W dot.o M)$
]

#note[*Key Implementation Detail (Masking During Retraining):* During step 4/3c (retraining), pruned weights must remain frozen at zero—both forward passes ($W dot.o M$) and gradient updates ($nabla_W cal(L) dot.o M$) are masked so previously removed synapses cannot regrow.]


  #figure(
    image("../images/5/6.png", width: 90%),
  )
    #figure(
    image("../images/5/7.png", width: 90%),
    caption:  [Alex net layers performance and memory occupancy after wight pruning]
  )

=== Pruning Using Weight Regularization
A straightforward yet effective pruning strategy is to encourage weights to stay close to zero *during training* by adding a regularization penalty term $Omega(W)$ to the loss function, and subsequently deleting the weights closest to zero post-training:
$ cal(L)_("total")(W) = cal(L)_("task")(W) + lambda Omega(W) $
where $lambda > 0$ controls the trade-off between task accuracy and weight shrinkage.
- *$L_2$ Regularization (Weight Decay):* The most common quadratic penalty is defined as:
  $ Omega_(L_2)(W) = 1/2 norm(W)_2^2 = 1/2 sum_i w_i^2 $

  *Two-layer network formulation:* For a multi-layer network (e.g., with input-to-hidden weights $bold(w)$ and hidden-to-output weights $bold(v)$), the penalty sums across all weight matrices:
  $ C(bold(w), bold(v)) = epsilon / 2 ( sum_(m=1)^h sum_(l=1)^n bold(w)_(m l)^2 + sum_(m=1)^h sum_(p=1)^C bold(v)_(p m)^2 ) $
  *Limitation for pruning:* Taking the gradient gives $nabla_(w_i) Omega_(L_2)(W) = w_i$, meaning all parameters decay proportionally to their current magnitude at the same exponential rate ($w_i arrow.l (1 - eta lambda) w_i$). Consequently, $L_2$ disproportionately penalizes *large* weights while applying a vanishingly small pull on weights already near zero—failing to induce exact sparsity.
- *$L_1$ Regularization (Lasso):* To overcome this, an $L_1$ penalty is typically preferred for pruning:
  $ Omega_(L_1)(W) = norm(W)_1 = sum_i |w_i| $
  *Why it works better:* Its subgradient is constant in magnitude ($partial_(w_i) Omega_(L_1)(W) = "sign"(w_i)$ for $w_i != 0$). Every weight is pushed toward zero by a constant step regardless of size, driving redundant weights *all the way to zero* while preserving large, informative weights.

#figure(
  cetz.canvas(length: 0.85cm, {
    import cetz.draw: *

    let c-l2   = rgb("#2980b9") // blu per L2
    let c-l1   = rgb("#c0392b") // rosso mattone per L1
    let c-axis = rgb("#333333")
    let c-grid = rgb("#e6e6e6")

    // ==========================================
    // 1. GRAFICO SINISTRO: FUNZIONI DI PENALITÀ
    // ==========================================
    let ox1 = 0.0
    let oy1 = 0.0

    // Griglia leggera
    for gx in (-2, -1, 1, 2) {
      line((ox1 + gx, oy1), (ox1 + gx, oy1 + 3.2), stroke: 0.4pt + c-grid)
    }
    for gy in (1, 2, 3) {
      line((ox1 - 2.3, oy1 + gy), (ox1 + 2.3, oy1 + gy), stroke: 0.4pt + c-grid)
    }

    // Assi
    line((ox1 - 2.4, oy1), (ox1 + 2.4, oy1), stroke: 0.8pt + c-axis, mark: (end: ">", size: 0.12))
    line((ox1, oy1 - 0.2), (ox1, oy1 + 3.4), stroke: 0.8pt + c-axis, mark: (end: ">", size: 0.12))
    content((ox1 + 2.55, oy1), text(size: 8pt)[$w$], anchor: "west")
    content((ox1, oy1 + 3.6), text(size: 8pt, weight: "bold")[Penalty $Omega(w)$])

    // Curva L2: 0.7 * w^2
    let pts-l2 = range(-20, 21).map(i => {
      let w = i * 0.1
      (ox1 + w, oy1 + 0.7 * w * w)
    })
    line(..pts-l2, stroke: 1.3pt + c-l2)

    // Curva L1: 1.3 * |w|
    line(
      (ox1 - 2.0, oy1 + 2.6),
      (ox1, oy1),
      (ox1 + 2.0, oy1 + 2.6),
      stroke: (paint: c-l1, thickness: 1.3pt, dash: "dashed")
    )

    // Evidenziazione intorno a w = 0
    circle((ox1, oy1), radius: 0.35, stroke: (paint: rgb("#27ae60"), thickness: 0.8pt, dash: "dotted"))
    content((ox1 + 0.45, oy1 + 0.35), text(size: 6.8pt, fill: rgb("#1e8449"))[flat slope\ near $0$ ($L_2$)], anchor: "west")

    // ==========================================
    // 2. GRAFICO DESTRO: FORZA DI AGGIORNAMENTO (GRADIENTE)
    // ==========================================
    let ox2 = 6.5
    let oy2 = 1.6

    // Assi
    line((ox2 - 2.4, oy2), (ox2 + 2.4, oy2), stroke: 0.8pt + c-axis, mark: (end: ">", size: 0.12))
    line((ox2, oy2 - 1.6), (ox2, oy2 + 1.8), stroke: 0.8pt + c-axis, mark: (end: ">", size: 0.12))
    content((ox2 + 2.55, oy2), text(size: 8pt)[$w$], anchor: "west")
    content((ox2, oy2 + 2.0), text(size: 8pt, weight: "bold")[Gradient $partial Omega \/ partial w$])

    // Retta L2: diff(0.5 w^2)/dw = w
    line((ox2 - 1.8, oy2 - 1.35), (ox2 + 1.8, oy2 + 1.35), stroke: 1.3pt + c-l2)

    // Funzione segno L1: sign(w)
    line((ox2 - 2.0, oy2 - 0.9), (ox2, oy2 - 0.9), stroke: (paint: c-l1, thickness: 1.3pt, dash: "dashed"))
    line((ox2, oy2 + 0.9), (ox2 + 2.0, oy2 + 0.9), stroke: (paint: c-l1, thickness: 1.3pt, dash: "dashed"))
    circle((ox2, oy2 - 0.9), radius: 0.06, fill: white, stroke: 1pt + c-l1)
    circle((ox2, oy2 + 0.9), radius: 0.06, fill: white, stroke: 1pt + c-l1)

    // Annotazioni confronto sui pesi grandi vs piccoli
    content((ox2 + 1.7, oy2 + 1.55), text(size: 6.8pt, fill: c-l2)[large push on big $w$], anchor: "east")
    content((ox2 + 1.9, oy2 + 0.65), text(size: 6.8pt, fill: c-l1)[constant push\ down to $0$], anchor: "east")

    // ==========================================
    // LEGENDA IN BASSO
    // ==========================================
    let ly = -0.85
    line((1.2, ly), (1.9, ly), stroke: 1.4pt + c-l2)
    content((2.05, ly), text(size: 7.5pt)[$L_2$ penalty ($1/2 w^2$): shrinks large weights heavily, weak near $0$], anchor: "west")

    line((1.2, ly - 0.5), (1.9, ly - 0.5), stroke: (paint: c-l1, thickness: 1.4pt, dash: "dashed"))
    content((2.05, ly - 0.5), text(size: 7.5pt)[$L_1$ penalty ($|w|$): constant shrinkage toward $0$ (promotes sparsity)], anchor: "west")
  }),
  caption: [Comparison of $L_2$ and $L_1$ regularization: the flat slope of $L_2$ near the origin reduces small weights only slightly, while the constant gradient of $L_1$ pushes them exactly to zero.]
)

=== Optimal Brain Damage
Early foundational method for model compression and speedup were based on deleting parameters with low *saliency*.

#definition[Saliency of a parameter][The saliency of a parameter is a measure of its importance to the model's performance. It is defined as the induced perturbation (increase) on the training error $E$ when the parameter is set to zero.]
  - *Theoretical Saliency Measure:* Using a second-order Taylor expansion of the objective function around a local minimum (where first-order gradient terms vanish, $g_i approx 0$) and assuming a diagonal Hessian approximation (ignoring cross-parameter interactions, $h_(i j) approx 0$ for $i != j$), the saliency of parameter $theta_i$ is given by:
    $ S_i = (partial^2 E) / (partial theta_i^2) (theta_i^2) / 2 = 1/2 h_(i i) theta_i^2 $
    where $h_(i i)$ is the $i$-th diagonal element of the Hessian matrix $H$.
  - *"Low Saliency" Selection Criteria:* Because OBD provides no closed-form cutoff, low-saliency parameters are selected heuristically via:
    - *Percentile / Fixed Fraction:* Removing the bottom $p\%$ of sorted parameters per iteration (iterative pruning schedule).
    - *Error-Budget Threshold ($tau$):* Removing parameters with $S_i < tau$, bounding the estimated pre-retraining error increase ($Delta E approx sum_(i in "pruned") S_i$).
    - *Histogram Inspection:* Setting the cutoff at the valley separating the near-zero peak (redundant parameters) from the high-saliency tail.
  - *Trade-off:* Theoretically much more principled and "optimal" than magnitude-based pruning (as it accounts for local loss curvature rather than just weight size), but significantly more computationally expensive due to second-order derivative estimation.

#algo-box("Optimal Brain Damage (OBD) Pruning")[
    + Choose a reasonable neural network architecture.
    + Train the network until a reasonable solution (local minimum) is obtained.
    + Compute the second derivatives $h_(i i) = (partial^2 E) / (partial theta_i^2)$ (diagonal Hessian) for each parameter.
    + Compute the saliency for each parameter: $S_i = 1/2 h_(i i) theta_i^2$.
    + Sort the parameters by saliency and delete (zero out) a subset of low-saliency parameters.
    + Iterate back to Step 2 (retrain/fine-tune) until the desired compression-accuracy trade-off is reached.
  ]

  #figure(
    image("../images/5/8.png", width: 50%),
    caption: [Optimal Brain Damage (OBD) pruning vs magnitude-based pruning.]
  )

=== Structured vs unstructured pruning

Another important distinction to be made is that between structured and unstructured pruning techniques:
- *Structured:* Aims to preserve network density for computational efficiency (faster computation at the expense of less flexibility) by removing groups of weights.
- *Unstructured:* Is unconstrained to which weights or activations are removed, meaning the sparsity does not change the dimensionality of the layers. 

  Hence, sparsity in unstructured pruning techniques provides good performance at the expense of slower computation.

  #example[MBP produces a sparse network that requires sparse matrix multiplication (SMP) libraries to take full advantage of the memory reduction and speed benefits for inference.]
  #note[However, SMP is generally slower than dense matrix multiplication, and therefore there has been work towards preserving subnetworks which omit the need for SMP libraries.]

==== Structured pruning via weight regularization

Since standard pruning leads to non-structured connectivity, structured pruning can be used to reduce memory and increase speed since hardware is more amenable to dealing with dense matrix multiplications, with little to no zero entries in matrices and tensors. CNNs in particular are suitable for this type of pruning since they are made up of sparse connections.

===== Group sparsity regularization

Group sparse regularizers enforce a subset of weight groupings, such as filters in CNNs, to be close to zero when trained using stochastic gradient descent. Consider a convolutional kernel represented as a tensor $K(i, j, s, :)$, the group-wise $l_(2,1)$-norm is given as

$ omega_(2,1)(K) = lambda sum_(i,j,s) norm(Gamma_(i j s)) = lambda sum_(i j s) sqrt(sum_(t=1)^T K(i, j, s, t)^2) $

where $Gamma_(i j s)$ is the group of kernel tensor entries $K(i, j, s, :)$ across all output channels $t in {1, dots, T}$ (where $T$ is the total number of output feature maps or filters in the layer), and $(i, j)$ denotes the spatial coordinates (row and column) within the kernel for the $s$-th input feature map.

By applying an $l_2$-norm across the output dimension $t$ and an $l_1$-norm across all groups $(i, j, s)$, this regularization term acts as a group-level selector. Specifically, it forces entire vectors $Gamma_(i j s) in RR^T$ to shrink toward zero simultaneously during training. When a group $Gamma_(i j s)$ becomes negligible and is pruned, the corresponding weight connection at spatial position $(i, j)$ of the $s$-th input channel is completely eliminated across *every* output filter. This creates regular, structured sparsity (often referred to as *shape-wise* or *fiber-wise* sparsity) that allows the network to bypass redundant computations without relying on inefficient sparse matrix formats.

=== Low-Rank Factorization & SVD Compression

The idea starts from the observation that most weights are in the fully connected (FC) layers, and that FC layers are implemented with a single matrix multiplication, i.e., connections from an FC layer with $N$ units into one with $M$ units can be stored in an $N times M$ matrix.

#definition[
  *Singular Value Decomposition (SVD)* is a matrix factorization technique that decomposes any matrix $W in RR^(m times k)$ into three matrices:
  $ W = U S V^T $
  where $U in RR^(m times m)$ and $V^T in RR^(k times k)$ are orthogonal matrices, and $S in RR^(m times k)$ is a diagonal matrix containing the *singular values* ($w_1, w_2, dots$) ordered by decreasing magnitude along the main diagonal.

  The singular values are the square roots of the eigenvalues of the square matrices $W W^T$ and $W^T W$, and they quantify the amount of variance captured by each corresponding singular vector. The rank of the matrix is equal to the number of non-zero singular values
]
==== SVD for Model Compression
SVD enables *low-rank approximation* to compress dense weight matrices. 

By truncating the decomposition and keeping only the top $t < k$ largest singular values, we obtain a compressed matrix $tilde(W) = tilde(U) tilde(S) tilde(V)^T$ of rank $t$, significantly reducing memory footprint and computational cost (FLOPs) with minimal loss in model accuracy.


==== Full vs. Truncated SVD Decomposition

Given a weight matrix $W in RR^(m times k)$, the exact decomposition is represented as:

$ W = U S V^T, quad "with" U in RR^(m times m), S in RR^(m times k), V^T in RR^(k times k) $

where $S$ holds the singular values in decreasing order ($w_1 >= w_2 >= w_3 >= dots$).

By keeping only the $t < k$ singular values with the largest magnitude, we approximate $W$ with a lower-rank matrix $tilde(W)$:

$ tilde(W) = tilde(U) tilde(S) tilde(V)^T, quad "with" tilde(W) in RR^(m times k), tilde(U) in RR^(m times t), tilde(S) in RR^(t times t), tilde(V)^T in RR^(t times k) $

This reduces the rank of the weight matrix from $op("Rank")(W) = k$ down to $op("Rank")(tilde(W)) = t < k$.

==== Storage, Compression Rate, and Theoretical Error

Replacing the original dense layer $W$ with its factorized components ($tilde(U), tilde(S), tilde(V)^T$) changes the memory and error profile as follows:

- *Original Storage ($W$):* $O(m k)$
- *Compressed Storage ($tilde(W)$):* $O(m t + t + t k)$
- *Compression Rate:* $O( (m k) / (m t + t + t k) )$
- *Theoretical Error Bound:* For an input activation matrix $A$, the approximation error in Frobenius norm is strictly bounded by the first discarded singular value ($w_(t+1)$):
  $ norm(A W - A tilde(W))_F <= w_(t+1) norm(A)_F $

== Knowledge distillation
Knowledge distillation involves learning a smaller network from a large network using
supervision from the larger network and minimizing the entropy, distance or
divergence between their probabilistic estimates.

#note[Probably the first work about KD is from Bucilua et al. where they explored the idea of reducing model size by learning a student network from an ensemble of models.
- They use a teacher network to label a large amount of unlabeled data and train a
student network using supervision from the pseudo labels provided by the teacher.
- They find performance is close to the original ensemble with 1000x smaller network.
]
#note[Hinton et al. showed a neural network knowledge distillation approach where a small model is trained using supervision (class probability outputs) from the original
“teacher” model.

They showed that learning from the larger network outperformed the smaller network
learning from scratch in the standard supervised classification setup. 
]
 #figure(
    image("../images/5/9.png", width: 80%),
    caption: [Knowledge distillation: The student network is trained to mimic the teacher network by minimizing the divergence between their output distributions.]
  )

== Quantization

*Quantization* is the process of representing numerical values with a reduced number of bits. In neural networks, this can be applied to *weights*, *activations*, and *gradient values* to speed up training, accelerate inference, and reduce memory bandwidth requirements across hardware platforms (CPUs, GPUs, FPGAs, and ASICs).

=== Numerical Formats & Precision Trade-offs

Typically, GPU training relies on 32-bit floating point (*FP-32*) single precision, while half-precision (*FP-16*, *INT-16*) and ultra-low integer precisions (*INT-8*, *INT-4*, *INT-2*, down to 1-bit) are used for optimization.

#table(
  columns: (auto, 1.3fr, 1.1fr, 1.8fr),
  align: horizon,
  stroke: none,
  gutter: 0em,
  table.hline(stroke: 0.05em + palettes.light.def),
  table.header(
    [*Format*], [*Representable Range*], [*Distinct Values \ (Bit Spacing)*], [*Key Characteristics & Hardware Behavior*]
  ),
  table.hline(stroke: 0.05em + palettes.light.def),
  [*FP-32* \ (Single Precision)],
  [$plus.minus 3.4 times 10^(38)$],
  [$approx 4.2 times 10^9$],
  [Standard GPU training format. Represents a vast array of distributions, but incurs high computational and memory costs.],

  [*FP-16*],
  [Wider dynamic range than INT-16],
  [$2^(16)$ (non-uniform spacing)],
  [Lower precision than INT-16. Multiplication results are accumulated into *FP-32* and subsequently downconverted back to FP-16.],

  [*INT-16*],
  [$[-2^(15), 2^(15) - 1]$],
  [$2^(16) = 65,536$],
  [Provides higher numerical precision than FP-16, but suffers from a much narrower dynamic range.],

  [*Signed INT-$n$* \ (INT-8, INT-4, \ INT-2, 1-bit)],
  [$[-2^(n-1), 2^(n-1) - 1]$],
  [$2^n$ (uniform spacing)],
  [Significantly faster arithmetic and lower memory bandwidth, but severely limited range requiring careful scaling.],
  table.hline(stroke: 0.05em + palettes.light.def),
)

=== Extreme Quantization: BitNet b1.58

*BitNet b1.58* is an extreme quantization technique for Large Language Models (LLMs) that replaces standard 16-bit floating-point weights (*FP16/BF16*) with ternary values restricted to ${-1, 0, 1}$. Representing 3 distinct states requires $log_2(3) approx 1.58$ bits per parameter.

==== Pareto Improvement (Cost vs. Performance)

- *Standard Transformer LLMs:* Store weights in 16-bit floating point (e.g., $0.2961, -0.0495, -0.4765$), achieving strong accuracy at a high memory, latency, and energy cost.
- *BitNet b1.58:* Constrains every weight entry in $W$ to ${-1, 0, 1}$, matching the performance of full-precision FP16 models while drastically reducing computational and memory overhead.

 #figure(
    image("../images/5/10.png", width: 100%)
  )

==== Eliminating Matrix Multiplications

In standard neural networks, computing the layer output $Y = W times X$ relies on costly floating-point *Multiply-Accumulate (MAC)* operations:

- *FP16 (GPU):* Each input activation $x_i$ is multiplied by a floating-point weight before summation:
  $ y_0 = 0.2961 x_0 - 0.0495 x_1 - 0.0924 x_2 - 0.4765 x_3 $

- *1.58-bit (New Hardware):* Because weights are strictly $1$, $-1$, or $0$, floating-point multiplications are completely eliminated:
  - Multiplying by $1$ retains $x_i$ unchanged.
  - Multiplying by $-1$ simply flips the sign via a conditional addition/subtraction—implemented at the hardware level as a *bitwise XOR* on the sign bit of the floating-point representation, which is far cheaper than a full floating-point multiplication.
  - Multiplying by $0$ skips the term entirely (introducing natural sparsity).

  The matrix-vector product reduces purely to *conditional addition and subtraction*:
  $ y_0 = x_0 - x_1 - x_2 + x_3 $

#note[
This eliminates power-hungry floating-point multipliers on GPUs and enables specialized, ultra-efficient *new AI hardware* (ASICs/FPGAs) with significantly lower energy consumption and memory bandwidth requirements.]


=== Key Features & Mixed-Precision (MP)

Two critical properties govern any quantization scheme: the *representable range* of values and the *bit spacing* (resolution).

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  align: horizon,
  stroke: none,
  table.hline(stroke: 0.1em + palettes.light.def),
  table.header(
    [*Concept*], [*Mechanism & Role in Neural Networks*]
  ),
  table.hline(stroke: 0.1em + palettes.light.def),
  
  [*Floating-Point \ vs. Integer*],
  [Floating-point formats capture wide value distributions naturally, which benefits neural network convergence, whereas integer formats offer far cheaper, faster hardware execution at the cost of a restricted range.],

  [*Mixed-Precision \ (MP)*],
  [To represent weights and activations using low-bit integers without losing accuracy, a floating-point scale factor (typically *FP-32*) is paired with integer tensors. This hybrid format—mostly integers scaled by FP-32 numbers—is known as *mixed-precision*.],

  [*Overflow \ Prevention*],
  [Because low-resolution integer formats have narrow dynamic ranges, dedicated MP strategies (such as FP-32 accumulation during matrix multiplications) are required to prevent numerical overflow during training and inference.],
  
  table.vline(x: 0, stroke: 0.1em + palettes.light.def),
  table.vline(x: 1, stroke: 0.1em + palettes.light.def),
  table.vline(x: 2, stroke: 0.1em + palettes.light.def),
  table.hline(stroke: 0.1em + palettes.light.def),
)

== Model Compression: Low Resource and Efficient Architectures

The last mode of model compression is to design efficient architectures that are inherently low-resource and parameter-efficient. These architectures are often designed for deployment on edge devices with limited memory and compute capabilities.

=== DenseNet
Gradients can vanish in very deep networks because the error becomes more difficult to backpropagate as the number of matrix multiplications increases:
- DenseNets address gradient vanishing by connecting the feature maps of all preceding layers to the inputs of subsequent layers, similar to ResNet skip connections.
- This feature reuse makes the network highly parameter-efficient.
- Although deep and thin DenseNets are parameter-efficient, they incur a memory and speed trade-off compared to shallower, wider networks because all intermediate feature maps must be stored in memory to perform backpropagation.
- However, DenseNets can also be designed wider and shallower to improve memory efficiency when required.
#figure(
    image("../images/5/11.png", width: 80%),
    caption: [A 5-layer dense block with a growth rate of $k = 4$. Each layer takes all preceding feature-maps as input.]
  )
  #figure(
    image("../images/5/12.png", width: 100%),
    caption: [A deep DenseNet with three dense blocks. The layers between two adjacent blocks are referred to as transition layers and change feature-map sizes via convolution and pooling. (Nota: la parola "change" nell'immagine risulta leggermente tagliata sul bordo destro]
  )
=== MobileNet
Compresses convolutional neural networks for embedded and mobile vision applications using *depth-wise separable convolutions (DSC)* alongside two hyperparameters that trade off latency and accuracy:

DSCs factorize a standard convolution into two distinct operations: a *depthwise convolution* and a *$1 times 1$ pointwise convolution*:
- Each input channel is first filtered independently by a depthwise filter, followed by a pointwise $1 times 1$ convolution that linearly combines the outputs across channels.
- Splitting the convolution into sequential spatial filtering and channel combination reduces computational cost, making it a matrix/tensor factorization approach.

==== Spatially Separable Convolution
A spatially separable convolution decomposes a 2D convolutional kernel into two sequential 1D kernels (e.g., a $3 times 3$ kernel factored into a $3 times 1$ column vector and a $1 times 3$ row vector):

$ mat(3, 6, 9; 4, 8, 12; 5, 10, 15) = mat(3; 4; 5) times mat(1, 2, 3) $

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    // --- Simple Convolution ---
    content((4.5, 4.3), [*Simple Convolution*])

    rect((0, 2.5), (2.2, 3.8), fill: rgb("#3b6db3"), stroke: none, name: "img1")
    content("img1", text(fill: white, size: 9pt)[Image])

    line((2.5, 3.15), (6.5, 3.15), mark: (end: ">"), stroke: 1.2pt + rgb("#3b6db3"), name: "arr1")
    content((4.5, 3.55), text(size: 8pt)[Convolution with $3 times 3$ kernel])
    content((4.5, 2.55), text(size: 8pt)[$mat(3, 6, 9; 4, 8, 12; 5, 10, 15)$])

    rect((6.8, 2.5), (9.0, 3.8), fill: rgb("#6ba547"), stroke: none, name: "out1")
    content("out1", text(fill: white, size: 9pt)[Output Image])

    // --- Spatial Separable Convolution ---
    content((4.5, 1.4), [*Spatial Separable Convolution*])

    rect((-1.2, -0.4), (0.8, 0.9), fill: rgb("#3b6db3"), stroke: none, name: "img2")
    content("img2", text(fill: white, size: 8.5pt)[Image])

    line((1.0, 0.25), (3.3, 0.25), mark: (end: ">"), stroke: 1.2pt + rgb("#3b6db3"))
    content((2.15, 0.65), text(size: 7.5pt)[$3 times 1$ kernel])
    content((2.15, -0.35), text(size: 7.5pt)[$mat(3; 4; 5)$])

    rect((3.5, -0.4), (5.5, 0.9), fill: rgb("#008b8b"), stroke: none, name: "inter")
    content("inter", text(fill: white, size: 8pt)[Intermediate \ Image])

    line((5.7, 0.25), (8.0, 0.25), mark: (end: ">"), stroke: 1.2pt + rgb("#3b6db3"))
    content((6.85, 0.65), text(size: 7.5pt)[$1 times 3$ kernel])
    content((6.85, -0.35), text(size: 7.5pt)[$mat(1, 2, 3)$])

    rect((8.2, -0.4), (10.2, 0.9), fill: rgb("#6ba547"), stroke: none, name: "out2")
    content("out2", text(fill: white, size: 8.5pt)[Output Image])
  })
]

=== SqueezeNet
Reduces network parameters by replacing standard $3 times 3$ filters with $1 times 1$ filters (*squeeze layer*):
- Uses squeeze layers to decrease the number of input channels feeding into $3 times 3$ filters, while delaying downsampling until later in the network to prevent early information bottlenecks and improve accuracy.
- Built around *Fire modules*, each consisting of a squeeze layer ($1 times 1$ filters) feeding into an *expand layer* composed of a mix of $1 times 1$ and $3 times 3$ convolution filters.
- The number of filters per Fire module increases progressively toward the final layers of the network.

  #figure(
    image("../images/5/13.png", width: 60%),
    caption: [  #text(size: 8.5pt)[*Fire Module Architecture* ($s_(1 times 1) = 3$, $e_(1 times 1) = 4$, $e_(3 times 3) = 4$)]]
  )

=== ShuffleNet
Combines *pointwise group convolutions* (applying distinct filter groups to subsets of input channels for parallelization) with *channel shuffle* operations to maintain cross-channel information flow while reducing compute:
- Uses economical $3 times 3$ depthwise convolutions and replaces dense $1 times 1$ layers with pointwise group convolutions followed by channel shuffling.
- Unlike earlier architectures, ShuffleNet scales efficiently to very small models under tight computational budgets.

#align(center)[
  #cetz.canvas({
    import cetz.draw: *

    let colors = (rgb("#f5b7b1"), rgb("#a9dfbf"), rgb("#aed6f1"))
    let yellow_fill = rgb("#fcf3cf")

    // Helper for drawing a 3-group bar
    let draw-bar(x0, y0, h, fills) = {
      for g in range(3) {
        rect((x0 + g * 0.9, y0), (x0 + (g + 1) * 0.9, y0 + h), fill: fills.at(g), stroke: 0.5pt + gray)
      }
    }

    // Row labels
    content((-1.0, 4.2), text(size: 8pt)[Input])
    content((-1.0, 3.35), text(size: 8pt)[GConv1])
    content((-1.0, 2.5), text(size: 8pt)[Feature])
    content((-1.0, 1.45), text(size: 8pt)[GConv2])
    content((-1.0, 0.4), text(size: 8pt)[Output])

    // --- Column (a): No cross talk ---
    draw-bar(0, 4.0, 0.35, colors)
    draw-bar(0, 2.95, 0.85, colors)
    draw-bar(0, 2.35, 0.35, colors)
    draw-bar(0, 1.0, 1.0, colors)
    draw-bar(0, 0.25, 0.35, colors)
    content((1.35, -0.25), text(size: 8pt)[*(a)* No cross-talk])

    // --- Column (b): Cross-group routing ---
    let x_b = 3.5
    draw-bar(x_b, 4.0, 0.35, colors)
    draw-bar(x_b, 2.95, 0.85, colors)

    // Subdivided feature bar
    for g in range(3) {
      for sub in range(3) {
        let sx = x_b + g * 0.9 + sub * 0.3
        rect((sx, 2.35), (sx + 0.3, 2.7), fill: colors.at(g), stroke: 0.4pt + gray)
        // Cross-routing arrows to GConv2 groups
        let target_x = x_b + sub * 0.9 + g * 0.3 + 0.15
        line((sx + 0.15, 2.35), (target_x, 1.85), mark: (end: ">"), stroke: 0.6pt + gray)
      }
    }

    draw-bar(x_b, 1.0, 0.8, (yellow_fill, yellow_fill, yellow_fill))
    draw-bar(x_b, 0.25, 0.35, (yellow_fill, yellow_fill, yellow_fill))
    content((x_b + 1.35, -0.25), text(size: 8pt)[*(b)* Cross-group routing])

    // --- Column (c): Channel Shuffle ---
    let x_c = 7.0
    draw-bar(x_c, 4.0, 0.35, colors)
    draw-bar(x_c, 2.95, 0.85, colors)
    draw-bar(x_c, 2.35, 0.35, colors)

    // Shuffled bar
    rect((x_c - 0.1, 1.75), (x_c + 2.8, 2.2), stroke: (dash: "dashed", paint: orange, thickness: 0.7pt))
    for i in range(9) {
      let sx = x_c + i * 0.3
      rect((sx, 1.82), (sx + 0.3, 2.13), fill: colors.at(calc.rem(i, 3)), stroke: 0.4pt + gray)
    }
    content((x_c + 3.45, 1.98), text(size: 7pt)[Channel \ Shuffle])

    draw-bar(x_c, 0.95, 0.65, (yellow_fill, yellow_fill, yellow_fill))
    draw-bar(x_c, 0.25, 0.35, (yellow_fill, yellow_fill, yellow_fill))
    content((x_c + 1.35, -0.25), text(size: 8pt)[*(c)* Channel shuffle])
  })
]

  #figure(
    image("../images/5/14.png", width: 100%)
  )