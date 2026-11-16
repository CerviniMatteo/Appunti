#import "@preview/scholia:0.1.0": *

#let pal = palettes.light
/// Deep-network diagram (visible / hidden layers).
/// Scales to the width of its container, so it works inside `figure`.
#let network-diagram(pal: palettes.light) = layout(size => {
  let k = size.width / 860pt

  // ---------- helpers ----------
  // absolute placement (unitless numbers = pt)
  let at(x, y, body) = place(top + left, dx: x * 1pt, dy: y * 1pt, body)

  // arrow (x1,y1) -> (x2,y2); s0/s1 shorten start/end (e.g. node radius)
  let arrow(x1, y1, x2, y2, c: pal.muted, w: 1pt, h: 6, s0: 0, s1: 0) = {
    let dx = x2 - x1
    let dy = y2 - y1
    let len = calc.sqrt(dx * dx + dy * dy)
    let ux = dx / len
    let uy = dy / len
    let ax = x1 + ux * s0
    let ay = y1 + uy * s0
    let tx = x2 - ux * s1
    let ty = y2 - uy * s1
    let bx = tx - ux * h
    let by = ty - uy * h
    let q = h * 0.42
    at(0, 0, line(
      start: (ax * 1pt, ay * 1pt),
      end: (bx * 1pt, by * 1pt),
      stroke: (paint: c, thickness: w, cap: "round"),
    ))
    at(0, 0, polygon(
      fill: c,
      stroke: none,
      (tx * 1pt, ty * 1pt),
      ((bx - uy * q) * 1pt, (by + ux * q) * 1pt),
      ((bx + uy * q) * 1pt, (by - ux * q) * 1pt),
    ))
  }

  // ---------- tiny procedural "images" ----------
  let face(w, h, seed) = {
    let g = 80 + calc.rem(seed * 53, 70)
    box(
      width: w * 1pt, height: h * 1pt, clip: true, radius: 2pt,
      fill: luma(g), stroke: 0.5pt + pal.hairline,
      {
        place(center + horizon, ellipse(width: w * 0.62 * 1pt, height: h * 0.82 * 1pt, fill: luma(g + 60), stroke: none))
        place(top + left, dx: w * 0.32 * 1pt, dy: h * 0.38 * 1pt, circle(radius: w * 0.05 * 1pt, fill: pal.ink))
        place(top + left, dx: w * 0.60 * 1pt, dy: h * 0.38 * 1pt, circle(radius: w * 0.05 * 1pt, fill: pal.ink))
        place(top + left, dx: w * 0.38 * 1pt, dy: h * 0.68 * 1pt, rect(width: w * 0.24 * 1pt, height: 1.2pt, radius: 1pt, fill: pal.ink))
      },
    )
  }

  let pixels(x0, y0, cols, rows, cw, ch) = {
    for i in range(cols) {
      for j in range(rows) {
        let v = 40 + calc.rem(i * 37 + j * 91 + i * j * 13, 190)
        at(x0 + i * cw, y0 + j * ch, rect(width: cw * 1pt, height: ch * 1pt, fill: luma(v), stroke: none))
      }
    }
  }

  let part(s, seed) = {
    let kind = calc.rem(seed, 4)
    let c = pal.def
    box(
      width: s * 1pt, height: s * 1pt, clip: true, radius: 2pt,
      fill: c.lighten(86%), stroke: 0.5pt + c.lighten(55%),
      {
        if kind == 0 {
          place(center + horizon, ellipse(width: s * 0.6 * 1pt, height: s * 0.36 * 1pt, fill: pal.bg, stroke: 1pt + c))
          place(center + horizon, circle(radius: s * 0.11 * 1pt, fill: c))
        } else if kind == 1 {
          place(center + horizon, rect(width: s * 0.22 * 1pt, height: s * 0.7 * 1pt, radius: 2pt, fill: c.lighten(40%), stroke: none))
        } else if kind == 2 {
          place(center + horizon, rect(width: s * 0.7 * 1pt, height: s * 0.16 * 1pt, radius: 2pt, fill: c, stroke: none))
        } else {
          place(center + horizon, ellipse(width: s * 0.66 * 1pt, height: s * 0.5 * 1pt, fill: none, stroke: 1.6pt + c.lighten(25%)))
        }
      },
    )
  }

  // ---------- layer boxes & bands ----------
  let layer(y, label, c, fill) = at(
    25, y - 23,
    rect(
      width: 110pt, height: 46pt, radius: 6pt, fill: fill, stroke: 1.1pt + c, inset: 0pt,
      align(center + horizon, text(size: 10.5pt, weight: "medium")[#label]),
    ),
  )

  let band(y, h, c) = at(
    12, y,
    rect(width: 836pt, height: h * 1pt, radius: 8pt, fill: c.lighten(92%), stroke: 0.7pt + c.lighten(60%)),
  )

  // ---------- network geometry ----------
  let nx = (470, 565, 605, 645, 685)
  let r = 10
  let yx = 450
  let y1 = 300
  let y2 = 215
  let yy = 52
  let ybx = 600

  let links1 = ((0, 1), (0, 4), (1, 0), (1, 2), (2, 1), (2, 3), (3, 2), (3, 4), (4, 0), (4, 3), (4, 2))
  let links2 = ((0, 0), (0, 2), (1, 1), (1, 4), (2, 0), (2, 3), (3, 2), (3, 4), (4, 1), (4, 3))

  let node(x, y, c) = at(x - r, y - r, circle(radius: r * 1pt, fill: pal.bg, stroke: 1.2pt + c))

  // ---------- drawing ----------
  scale(k * 100%, reflow: true, origin: top + left, box(width: 860pt, height: 550pt, {
    set text(size: 11pt, fill: pal.ink)

    // bands + labels
    band(90, 82, pal.eg)
    band(178, 174, pal.def)
    band(358, 154, pal.thm)
    at(748, 120, text(size: 12pt, weight: "semibold", fill: pal.eg)[Mapping])
    at(748, 238, text(size: 12pt, weight: "semibold", fill: pal.def)[Hidden \ layers])
    at(748, 418, text(size: 12pt, weight: "semibold", fill: pal.thm)[Visible \ layers])

    // left: layer stack
    layer(48, [Output], pal.ink, pal.bg)
    layer(132, [Mapping \ from features], pal.eg, pal.eg.lighten(85%))
    layer(265, [High-level \ features], pal.def, pal.def.lighten(85%))
    layer(400, [Features], pal.thm, pal.thm.lighten(85%))
    layer(475, [Input], pal.ink, pal.bg)
    arrow(80, 452, 80, 424, w: 1.2pt)
    arrow(80, 376, 80, 290, w: 1.2pt)
    arrow(80, 241, 80, 156, w: 1.2pt)
    arrow(80, 108, 80, 73, w: 1.2pt)

    // middle: image column
    for i in range(4) { at(180 + i * 52, 449, face(44, 52, i + 2)) }
    pixels(232, 377, 8, 5, 12, 9)
    for i in range(7) { for j in range(4) { at(203 + i * 22, 221 + j * 22, part(20, i * 3 + j * 5 + 1)) } }
    for i in range(6) { for j in range(2) { at(194 + i * 29, 20 + j * 29, face(26, 26, i * 2 + j * 7 + 3)) } }
    arrow(280, 446, 280, 424, c: pal.ink, w: 2.2pt, h: 9)
    arrow(280, 374, 280, 314, c: pal.ink, w: 2.2pt, h: 9)
    arrow(280, 218, 280, 82, c: pal.ink, w: 2.2pt, h: 9)

    // right: network
    for (a, b) in links1 {
      arrow(nx.at(a), yx, nx.at(b), y1, c: pal.muted, w: 0.8pt, h: 5, s0: r, s1: r)
    }
    for (a, b) in links2 {
      arrow(nx.at(a), y1, nx.at(b), y2, c: pal.muted, w: 0.8pt, h: 5, s0: r, s1: r)
    }
    for a in range(5) {
      arrow(nx.at(a), y2, ybx, yy, c: pal.thm, w: 0.9pt, h: 5, s0: r, s1: r)
    }
    for x in nx { node(x, yx, pal.thm) }
    for x in nx { node(x, y1, pal.def) }
    for x in nx { node(x, y2, pal.def) }
    node(ybx, yy, pal.ink)
    for yv in (yx, y1, y2) {
      at(504, yv - 9, text(size: 14pt, fill: pal.muted)[…])
    }
    at(703, yx - 9, text(size: 13pt)[$bold(x)$])
    at(703, y1 - 9, text(size: 13pt)[$bold(h)^((1))$])
    at(703, y2 - 9, text(size: 13pt)[$bold(h)^((2))$])
    at(ybx + 18, yy - 9, text(size: 13pt)[$y$])

    // captions
    at(180, 524, box(width: 200pt, align(center, text(size: 9.5pt, weight: "semibold", fill: pal.muted, tracking: 1.5pt)[IMAGE])))
    at(500, 524, box(width: 200pt, align(center, text(size: 9.5pt, weight: "semibold", fill: pal.muted, tracking: 1.5pt)[MODEL])))
  }))
})
