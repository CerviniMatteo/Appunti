#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.3"
= Model Compression
Model compression is a set of techniques aimed at reducing the size of deep neural networks (DNNs) while maintaining their performance. This is particularly important for deploying models on resource-constrained devices, such as mobile phones, embedded systems, and IoT devices, where memory and computational resources are limited.

== Why Model Compression Matters
Deploying models on resource-constrained devices is challenging because large networks require significant memory and computational power to run efficiently.

When deploying deep neural networks (DNNs) on mobile devices, developers must also consider app-store download limits, as the model directly contributes to the overall application size.

From a hardware perspective, different operations have vastly different *energy costs* (as shown in the figure below):
#figure(
  image("../images/5/1.png"),
)
- *Arithmetic operations:* Adding two 32-bit integers serves as our baseline unit of energy cost ($0.1 "pJ"$, relative cost $= 1$). By comparison, 32-bit floating-point addition is $9 times$ more expensive ($0.9 "pJ"$). Multiplication is significantly costlier for both data types ($31 times$ for integers and $37 times$ for floats).
- *Memory access (the main bottleneck):* Fetching data from memory dominates energy consumption. Accessing on-chip SRAM cache costs $50 times$ more energy than an integer addition, while accessing off-chip DRAM costs *$6,400 times$* more ($640 "pJ"$).

Because memory reads—especially from DRAM—are orders of magnitude more expensive than arithmetic operations, reducing model size and minimizing off-chip memory access are critical for efficient hardware execution.

While computing on the cloud is often more efficient than on-device computation, it introduces latency and privacy concerns. Therefore, model compression techniques are essential for deploying DNNs on resource-constrained devices.
#figure(
  image("../images/5/2.png", width: 70%),
)
Model compression techniques and compact architectures aim to reduce the number of parameters and floating-point operations (FLOPs) in a network while preserving accuracy:

- *Scaling vs. Efficiency in CNNs:* Historically, larger convolutional neural networks (CNNs) with more parameters achieved higher accuracy on ImageNet at the cost of heavy computation and memory usage. Modern, more efficient architectures drastically reduce parameters and FLOPs while maintaining competitive accuracy. For example, EfficientNet systematically balances network depth, width, and input resolution to achieve a superior accuracy-to-computation trade-off.
#figure(
  image("../images/5/3.png", width: 80%),
)

- *Exponential Growth of Transformers:* The parameter growth in Transformer networks—shown below—is even more pronounced, largely because dense, fully connected layers inside each self-attention and feed-forward block contain a massive number of parameters:
#figure(
  image("../images/5/4.png", width: 80%),
)
  - *Megatron-LM:* A 72-layer GPT-2 model with $8.3$ billion parameters, trained using 8-way model parallelism and 64-way data parallelism across $512$ GPUs.
  - *GPT-3:* An autoregressive language model scaling up to $175$ billion parameters.

- *Broader Motivation for Compression:* Storing—let alone training—these massive CNN and Transformer models requires multi-GPU clusters that are out of reach for most practitioners. Consequently, the motivation for model compression has expanded beyond mobile and edge deployment: it is now equally critical for training and running models under tighter hardware constraints, such as using fewer GPUs
#table(
  columns: (auto, auto, auto),
  stroke:none,
  fill: (x, y) => if y == 0 { palettes.light.def.transparentize(86%) } else { none },
  table.hline(stroke: 0.05em + palettes.light.def),
  [*Approach*], [*How it works*], [*Potential benefit*],
  table.hline(stroke: 0.05em + palettes.light.def),
  [Weight sharing], [Reuse parameter values across multiple weights, for example by assigning weights to shared groups or codebook entries.], [Reduces the number of distinct values that need to be stored; often works well with compact encoding.],
  [Network pruning], [Remove weights, connections, channels, or other components that contribute little to the model's predictions.], [Can reduce model size and computation; speed gains depend on hardware support for sparse or smaller models.],
  [Low-rank matrix and tensor decomposition], [Approximate large weight matrices or tensors using products of smaller, lower-rank factors.], [Reduces parameter count and may lower computation, with possible accuracy loss if the approximation is too aggressive.],
  [Knowledge distillation], [Train a smaller student model to imitate a larger teacher's predictions or learned representations.], [Transfers useful behavior into a compact model, including one with a different architecture.],
  [Quantization], [Represent weights and sometimes activations with fewer bits than standard floating-point formats.], [Lowers storage and memory traffic; can accelerate inference on hardware supporting low-precision operations.],
  [Low-resource and efficient architectures], [Design networks with efficient operations and compact blocks, balancing depth, width, and input resolution for the target hardware.], [Builds efficiency into the model, balancing accuracy against parameter count, computation, and device constraints.],
  table.hline(stroke: 0.05em + palettes.light.def)
)

== Standard Weight Sharing (Convolutional Connectivity)
Unlike post-training compression methods (such as pruning or quantization), standard weight sharing is an *architectural constraint applied prior to training*.

Which involves sharing weights between layers or structures within layers (e.g., filters in CNNs)

#figure(
  cetz.canvas(length: 0.85cm, {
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
    image("../images/5/5.png", width: 80%),
  )
]

=== Magnitude-Based Pruning (MBP)
The simplest and most common pruning strategy removes parameters whose absolute values are closest to zero:

- *Selection Criteria:* Weights (or entire units, scored by the $L_1$-norm / sum of absolute incoming weights) are removed either by setting a *magnitude threshold* or by specifying a *target pruning percentage*.
- *Global vs. Layer-Wise Pruning:* Pruning thresholds or percentages can be applied per layer or globally across the entire network. *Global MBP* generally outperforms layer-wise MBP because it allocates sparsity flexibly—keeping critical, salient layers denser while pruning redundant layers more aggressively.
- *Practical Appeal:* MBP is straightforward to implement and performs reliably across a wide range of architectures and tasks.

Pruning methods can be grouped into four main categories based on how parameter importance is determined:

1. *Magnitude-Based Pruning:* Removes weights with the smallest absolute values ($|w|$) based on a fixed threshold or target sparsity percentage, applied either layer-wise or globally.
2. *Regularization-Based Pruning:* Adds a sparsity-inducing penalty term (such as $L_1$, $L_2$, or Lasso regularization) to the training objective to drive unimportant weights toward zero before pruning them.
3. *Sensitivity-Based Pruning:* Evaluates how much the loss function changes when individual weights are removed (e.g., via first- or second-order Taylor approximations) and prunes those with minimal impact on loss.
4. *Search-Based Approaches:* Uses optimization or search strategies—such as evolutionary algorithms, particle filters, or reinforcement learning—to discover and retain the most salient subnetworks or pathways for a given task.

=== Magnitude-Based Pruning (MBP)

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

- *Key Implementation Detail (Masking During Retraining):* During step 4/3c (retraining), pruned weights must remain frozen at zero—both forward passes ($W dot.o M$) and gradient updates ($nabla_W cal(L) dot.o M$) are masked so previously removed synapses cannot regrow.


  #figure(
    image("../images/5/6.png", width: 100%),
  )
    #figure(
    image("../images/5/7.png", width: 100%),
    caption:  [Alex net layers performance and memory occupancy after wight pruning]
  )

=== Pruning Using Weight Regularization
A straightforward yet effective pruning strategy is to encourage weights to stay close to zero *during training* by adding a regularization penalty term $Omega(W)$ to the loss function, and subsequently deleting the weights closest to zero post-training:
$ cal(L)_("total")(W) = cal(L)_("task")(W) + lambda Omega(W) $
where $lambda > 0$ controls the trade-off between task accuracy and weight shrinkage.

- *$L_2$ Regularization (Weight Decay):* The most common quadratic penalty is defined as:
  $ Omega_(L_2)(W) = 1/2 norm(W)_2^2 = 1/2 sum_i w_i^2 $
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