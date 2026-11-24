#import "config.typ": *

// ---------- palette ----------
#let navy = rgb("#1f3a5f")
#let teal = rgb("#2a9d8f")
#let orange = rgb("#e76f51")
#let muted = rgb("#6b7280")
#let blue = rgb("#3b82f6")
#let c-in = rgb("#dbeafe")
#let c-out = rgb("#d1fae5")
#let c-key = rgb("#ffedd5")
#let c-card = rgb("#f6f8fa")
#let c-r = rgb("#f4a6a0")
#let c-g = rgb("#a8dfa5")
#let c-b = rgb("#9fc5f0")

// ---------- impostazioni globali (usare con: #show: deck) ----------
#let deck(body) = {
  set page(
    width: 25.4cm,
    height: 14.29cm,
    margin: (x: 1.2cm, top: 1.0cm, bottom: 1.0cm),
    footer: context {
      set text(size: 9pt, fill: muted)
      [Elaborazione di immagini in MATLAB #h(1fr) #counter(page).display()]
    },
  )
  set text(font: ("Inter", "Liberation Sans", "DejaVu Sans"), size: 13pt, lang: "it", fill: rgb("#1f2937"))
  set par(leading: 0.55em, spacing: 0.7em)
  show raw: set text(font: ("DejaVu Sans Mono", "Liberation Mono"), size: 0.85em, fill: navy)
  show raw.where(block: false): box.with(fill: rgb("#eef2f7"), inset: (x: 3pt), outset: (y: 3pt), radius: 2pt)
  body
}

// ---------- componenti ----------
#let arr = text(size: 17pt, fill: navy, weight: "bold")[→]
#let arrd = text(size: 17pt, fill: navy, weight: "bold")[↓]

#let node(body, kind: "proc", sub: none, w: 100%) = {
  let (f, s) = if kind == "in" { (c-in, blue) } else if kind == "out" { (c-out, teal) } else if kind == "key" { (c-key, orange) } else { (white, navy) }
  box(
    width: w, inset: (x: 6pt, y: 6pt), radius: 5pt, fill: f, stroke: 1.2pt + s,
    align(center)[
      #text(size: 11pt, weight: "medium")[#body]
      #if sub != none [#linebreak()#text(size: 8.5pt, fill: muted)[#sub]]
    ],
  )
}

#let flow(..items, gap: 3pt) = {
  let its = items.pos()
  let cols = ()
  let cells = ()
  for (i, it) in its.enumerate() {
    cols.push(1fr)
    cells.push(it)
    if i < its.len() - 1 {
      cols.push(auto)
      cells.push(arr)
    }
  }
  grid(columns: cols, column-gutter: gap, align: center + horizon, ..cells)
}

#let vflow(..items, gap: 3pt) = {
  let its = items.pos()
  let cells = ()
  for (i, it) in its.enumerate() {
    cells.push(it)
    if i < its.len() - 1 { cells.push(arrd) }
  }
  stack(dir: ttb, spacing: gap, ..cells.map(c => align(center, c)))
}

#let card(body, title: none, w: 100%, fill: c-card, accent: teal) = block(
  width: w, inset: 9pt, radius: 6pt, fill: fill, stroke: (left: 3pt + accent),
  {
    if title != none { text(size: 12pt, weight: "bold", fill: navy)[#title]; v(2pt) }
    text(size: 11pt)[#body]
  },
)

#let slide(title, sec: none, body) = {
  pagebreak(weak: true)
  block(width: 100%, below: 8pt)[
    #if sec != none [#text(size: 9.5pt, fill: teal, weight: "bold")[#upper(sec)]\ ]
    #text(size: 23pt, weight: "bold", fill: navy)[#title]
    #v(-3pt)
    #line(length: 100%, stroke: 1.5pt + teal)
  ]
  body
}

// grafici di funzioni (schematici)
#let plotfn(f, w, h, stroke, n: 80) = {
  let pts = range(0, n + 1).map(i => {
    let t = i / n
    (t * w, (1 - f(t)) * h)
  })
  curve(stroke: stroke, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p)))
}
#let plotbox(w, h, ..curves) = box(width: w, height: h, {
  place(top + left, line(start: (0pt, h), end: (w, h), stroke: 0.9pt + muted))
  place(top + left, line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.9pt + muted))
  for c in curves.pos() { place(top + left, c) }
})
#let dotc(cx, cy, r, fill, stroke: none) = place(
  top + left, dx: cx - r, dy: cy - r, circle(radius: r, fill: fill, stroke: stroke),
)


// ---------- figure e valori aggiornabili (vedi config.typ) ----------
#let val(x, suffix: "") = if x == none { "—" } else { str(x) + suffix }

#let fig(key, h: 5cm, caption: none) = {
  let p = figs.at(key, default: none)
  stack(
    dir: ttb, spacing: 4pt,
    if p == none {
      rect(
        width: 100%, height: h, fill: luma(245), radius: 5pt,
        stroke: (paint: luma(180), dash: "dashed"),
        align(center + horizon, text(size: 10pt, fill: muted)[figura da inserire \ #raw(key)]),
      )
    } else {
      image(p, width: 100%, height: h, fit: "contain")
    },
    if caption != none { align(center, text(size: 10pt, fill: muted)[#caption]) },
  )
}

#let figrow(items, h: 5.4cm) = grid(
  columns: (1fr,) * items.len(), gutter: 12pt,
  ..items.map(it => fig(it.at(0), h: h, caption: it.at(1))),
)

#let res-slide(title, sec, items, h: 5.6cm, extra: none) = slide(title, sec: sec)[
  #figrow(items, h: h)
  #if extra != none [#v(10pt) #extra]
]
