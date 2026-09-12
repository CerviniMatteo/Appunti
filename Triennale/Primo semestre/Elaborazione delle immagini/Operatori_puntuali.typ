= Introduzione agli operatori

In questa sezione parleremo degli operatori puntuali, locali e globali, che sono strumenti fondamentali per il miglioramento delle immagini (*image enhancement*).
== Introduzione all'analisi di basso livello

Quando parliamo di preprocessamento dei dati, in ingresso abbiamo le immagini provenienti dai sensori, mentre in uscita si ottiene un'immagine trasformata oppure un insieme di matrici, ognuna delle quali descrive un particolare attributo (*feature*) rilevato nella scena.

#figure(
image("images/pre.png", width: 60%),
caption: [Esempio di pipeline di preprocessamento dei dati]
)

Dal punto di vista computazionale, il preprocessamento:

+  è spesso indipendente dal tipo di applicazione finale;
+ si basa su modelli statistici legati a proprietà locali;
+ è spesso legato al processo di riduzione dei disturbi e delle distorsioni introdotte durante l'acquisizione e la trasmissione.

Invece, l'*enhancement* di basso livello è un processo che agisce direttamente sui pixel dell'immagine:

#figure(
image("images/enhancement.png", width: 45%),
caption: [Esempio di pipeline di enhancement di basso livello]
)

È un'operazione di *image processing* di basso livello che può essere effettuata sia nel dominio spaziale sia nel dominio delle frequenze.

+ Richiede conoscenza del dominio applicativo.
+ Dovrebbe essere non supervisionata, cioè richiedere poca conoscenza del contenuto specifico dell'immagine.
+ La scelta del metodo e/o dei parametri avviene spesso tramite *trial and error*.
+ La valutazione del risultato è spesso soggettiva e dipendente dall'applicazione.

*== Introduzione agli operatori su immagini*

Nel miglioramento delle immagini (*enhancement*) si possono applicare:

+ *Operatori puntuali*: il valore di ogni pixel dell'immagine di uscita è funzione solo del valore del corrispondente pixel dell'immagine di ingresso. Le relazioni spaziali fra i pixel dell'immagine non vengono quindi considerate.

+ *Operatori locali*: il valore di ogni pixel dell'immagine di uscita è funzione del valore del pixel di ingresso corrispondente e dei valori dei pixel appartenenti a un suo intorno locale (*pixel neighborhood*).

+ *Operatori globali*: i pixel dell'immagine di uscita dipendono dai valori di tutti i pixel dell'immagine di ingresso.

#figure(
image("images/operatori.png", width: 60%),
caption: [Esempio di operatori puntuali, locali e globali applicati a un'immagine digitale]
)

Definiamo un operatore $T$ come un operatore che agisce su un intorno del pixel $(x,y)$ dell'immagine di ingresso per produrre il pixel corrispondente nell'immagine di uscita.

Nel caso generale, il valore del pixel di uscita dipende quindi dal valore del pixel corrispondente e, eventualmente, dai valori dei pixel circostanti:

#figure(
image("images/operatore.png", width: 70%),
caption: [Esempio di operatori puntuali, locali e globali applicati a un'immagine digitale]
)

+ $T$ è un operatore definito su un intorno di $(x,y)$.
+ La forma e la dimensione dell'intorno dipendono dall'applicazione.
+ Se $T$ considera solamente il valore del pixel $(x,y)$, allora l'operatore è puntuale e l'intorno ha dimensione $1 times 1$. In questo caso possiamo scrivere:

#align(center,
$s = T(r)$
)

dove $r$ è il valore del pixel in ingresso e $s$ è il valore del pixel in uscita.

+ $T$ può anche agire su più immagini contemporaneamente, ad esempio nel caso della somma di due immagini.

== Elaborazioni puntuali

Il risultato di una *elaborazione puntuale omogenea* dipende solo dal valore del pixel a cui viene applicata. Tali elaborazioni vengono quindi anche dette manipolazioni della scala dei grigi o dei colori.

Se invece il risultato dell'elaborazione dipende anche dalla posizione del pixel nell'immagine, si parla di *elaborazione puntuale non omogenea*.

Alcune tipiche elaborazioni puntuali omogenee sono:

+ aggiunta o sottrazione di una costante a tutti i pixel;
+ inversione della scala dei grigi (immagine negativa);
+ *clipping* (troncamento);
+ modifiche del contrasto mediante trasformazioni lineari e non lineari della scala dei grigi;
+ equalizzazione dell'istogramma;
+ presentazione in falso colore.

Alcuni esempi di elaborazioni di basso livello sono:

+ *Super-resolution*: ripristino di dettagli persi a causa della bassa risoluzione dell'immagine acquisita. In questo caso si cerca di ricostruire un'immagine ad alta risoluzione a partire da una o più immagini a bassa risoluzione.

  #figure(
  image("images/super.png", width: 55%),
  caption: [Esempio di super-resolution di un'immagine digitale]
  )

+ *Riduzione del rumore:*

  #figure(
  image("images/rumore.png", width: 55%),
  caption: [Esempio di riduzione del rumore in un'immagine digitale]
  )

+ *Miglioramento del contrasto*: si cerca di aumentare la differenza tra le aree chiare e scure dell'immagine, rendendo i dettagli più visibili.

  #figure(
  image("images/contrasto.png", width: 60%),
  caption: [Esempio di miglioramento del contrasto in un'immagine digitale]
  )

+ *Miglioramento della visibilità*: si cerca di rendere l'immagine più chiara e leggibile, ad esempio aumentando la luminosità o regolando il bilanciamento del colore.

  #figure(
  image("images/contrasto_2.png", width: 60%),
  caption: [Esempio di miglioramento della visibilità in un'immagine digitale]
  )

+ *Restauro di immagini compresse:*

  #figure(
  image("images/restauro.png", width: 70%),
  caption: [Esempio di restauro di un'immagine digitale compressa]
  )

= Operatori puntuali
In questa sezione parleremo degli operatori puntuali, ovvero operatori che agiscono su ogni elemento di un insieme in modo indipendente dagli altri elementi. Questi operatori sono fondamentali nell'elaborazione delle immagini, poiché permettono di trasformare o manipolare i valori dei pixel senza considerare il contesto spaziale circostante.


Nell'uso degli operatori puntuali, il valore di ogni pixel dell'immagine di uscita è funzione esclusivamente del valore del corrispondente pixel dell'immagine di ingresso. In altre parole, le relazioni spaziali fra i pixel dell'immagine non vengono considerate:

+ La trasformazione $T$ è definita sul valore del pixel nel punto $(x,y)$.
+ $r$ = valore del pixel in ingresso (*input gray level*).
+ $s$ = valore del pixel in uscita (*output gray level*).
+ $T$ dipende esclusivamente dal valore di un singolo pixel.

Possiamo quindi scrivere:

#align(center,
$s = T(r)$
)

Questa notazione chiarisce la relazione tra il valore di ingresso $r$ e il valore di uscita $s$.

#figure(
image("images/operatori_punt.png", width: 60%),
caption: [Relazione tra la trasformazione $T$ e l'operatore puntuale applicato a un'immagine digitale]
)

== Funzioni di trasformazione

Un operatore puntuale può effettuare diverse operazioni, tra cui:

+ *Negativo*: $T$ è monotona decrescente.

  #figure(
  image("images/negativo.png", width: 27%),
  caption: [Esempio di operatore puntuale negativo applicato a un'immagine digitale]
  )

+ *Binarizzazione*: $T$ è una trasformazione a soglia.

+ *Contrast stretching*: $T$ è generalmente monotona crescente.

  #figure(
  image("images/stretch.png", width: 27%),
  caption: [Esempio di operatore puntuale di contrast stretching applicato a un'immagine digitale]
  )

Nell'immagine sopra vengono mostrati diversi tipi di *contrast stretching*, tra cui:

+ *Linear contrast stretching*: aumenta il contrasto lineare dell'immagine, mappando i valori dei pixel in un intervallo più ampio.

+ *Dynamic range reduction*: riduce il range dinamico dell'immagine, comprimendo i valori dei pixel in un intervallo più ristretto e quindi riducendo il contrasto nell'intervallo $(s_1, r_1)$.

+ *Dynamic range expansion*: espande il range dinamico dell'immagine, aumentando la differenza tra i valori dei pixel in un intervallo più ampio e quindi aumentando il contrasto nell'intervallo $(s_2, r_2)$.

Nell'immagine sotto vengono effettuate diverse operazioni:

#figure(
image("images/contrasto_p.png", width: 90%),
caption: [Esempio di operatore puntuale di contrasto applicato a un'immagine digitale]
)

*L'immagine a sinistra:*

+ per i valori a sinistra dei punti medi, imposta tutto a 0, scurendo l'immagine, abbattendo le ombre e riducendo il rumore;
+ per i valori al centro, aumenta gradualmente il contrasto, rendendo più visibili i dettagli;
+ per i valori a destra dei punti medi, imposta tutto a 255, schiarendo l'immagine.

*L'immagine a destra:*

+ per i valori a sinistra dei punti medi, imposta tutto a 0 senza una transizione graduale, scurendo l'immagine e abbattendo le ombre;
+ per i valori al centro, effettua un salto netto portando i valori a 255;
+ per i valori a destra dei punti medi, imposta tutto a 255 senza una transizione graduale, schiarendo l'immagine e abbattendo le luci.

Per una generica immagine $1024 times 1024$, un operatore puntuale applicato alla sola intensità richiederebbe più di un milione di volte la sequenza:

+ conversione intero-float;
+ calcolo dell'operatore, che, come vedremo, può includere elevamento a potenza, trasformazioni logaritmiche e moltiplicazioni;
+ conversione float-intero.

== Funzioni di trasformazione base di immagini in scala di grigi

Possiamo rappresentare graficamente nel dominio $[0, L-1] times [0, L-1]$ le principali curve degli operatori puntuali, come mostrato nell'immagine sottostante:

#figure(
  image("images/operatori_puntuali_curve.png", width: 100%),
  caption: [Curve di trasformazione base dei livelli di grigio per il miglioramento dell'immagine.]
)

dove $L$ è il numero di livelli di grigio dell'immagine (ad esempio da $0$ a $255$, dato dalla relazione $L = 2^n$ per immagini a $n$ bit). Spesso, come nell'immagine sopra, i valori vengono normalizzati ponendo $L - 1 = 1$ affinché il range sia compreso tra $0$ e $1$.

Le trasformazioni puntuali operano sui singoli pixel secondo la relazione $s = T(r)$, dove $r$ è il livello di grigio in input e $s$ è il livello di grigio in output.

Per comprendere l'effetto di ciascuna curva sull'immagine finale, occorre analizzare la pendenza della curva rispetto alla linea dell'identità ($s = r$):

- *Identità ($s = r$):* la retta a 45° lascia l'immagine inalterata.
- *Negativo ($s = L - 1 - r$):* ribalta i toni, trasformando i pixel neri ($r = 0$) in bianchi ($s = L-1$) e viceversa.
- *Funzioni Log e Radice ($n$-th root):* la curva si trova *sopra* la linea dell'identità.
  - *Toni scuri ($r$ vicino a $0$):* la pendenza è molto elevata. Piccole variazioni nei toni d'ombra producono ampie variazioni nell'output, portando a un'*espansione dei toni scuri* e rendendo più visibili i dettagli nelle zone d'ombra.
  - *Toni chiari ($r$ vicino a $L-1$):* la pendenza diminuisce, causando una *compressione dei toni chiari*. Maggiore è l'indice $n$ della radice, più la curva si sposta verso l'alto schiarendo l'immagine.
- *Funzioni Potenza ($n$-th power) e Logaritmo inverso:* la curva si trova *sotto* la linea dell'identità.
  - *Toni scuri ($r$ vicino a $0$):* la curva è quasi piatta, causando una *compressione dei toni scuri* che rende i neri ancora più profondi.
  - *Toni chiari ($r$ vicino a $L-1$):* la pendenza aumenta rapidamente, ottenendo un'*espansione dei toni chiari*. Maggiore è la potenza $n$, più la curva si schiaccia verso il basso scurendo complessivamente l'immagine.
== Look Up Table (LUT)

Un'implementazione più efficiente delle elaborazioni puntuali si può ottenere ricorrendo a una tabella di *look-up* (LUT), cioè una tabella contenente tante entry quanti sono i possibili valori di ingresso dell'operazione.

+ Ogni entry della LUT contiene il valore, precedentemente calcolato, della trasformazione corrispondente al valore di grigio che costituisce l'indice.
+ Il calcolo viene quindi sostituito dalla semplice operazione di lettura della tabella: dato un valore di grigio in ingresso, si utilizza quel valore come indice della LUT e si ottiene direttamente il valore trasformato.

L'operazione è ancora più efficiente se le LUT sono realizzate direttamente in hardware.

Un operatore che, preso in input il valore di un pixel, ne restituisce uno modificato si dice *puntuale* se il valore prodotto in output dipende esclusivamente dal valore del pixel in ingresso.

Un pixel di un'immagine a toni di grigio ha tipicamente 256 possibili valori. Poiché un operatore puntuale dipende solo dal valore del pixel, esso è completamente descritto da una tabella come quella che segue:


#align(center)[
#table(
columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
align: center +  horizon,
fill: (col, row) => if row == 0 { rgb("fde8e8") } else { rgb("e6f2ff") },
[**#text(fill: red.darken(20%))[IN]**], [0], [1], [2], [3], [4], [5], [6], [7], [...],
[**#text(fill: red.darken(20%))[OUT]**], [$F(0)$], [$F(1)$], [$F(2)$], [$F(3)$], [$F(4)$], [$F(5)$], [$F(6)$], [$F(7)$], [...]
)
]

Una tabella di questo tipo si chiama *Look Up Table (LUT)*, ovvero tabella di consultazione, perché contiene direttamente il risultato della trasformazione associato a ciascun valore di ingresso.

Consideriamo, per esempio, una rappresentazione *truecolor*, in cui ogni pixel è rappresentato da tre valori $(R,G,B)$, ciascuno dei quali può assumere 256 valori. In questo caso, se si applica una trasformazione puntuale indipendente a ciascun canale, è possibile utilizzare tre LUT, una per ciascun canale di colore:

#figure(
image("images/trucolor.png", width: 90%),
caption: [Esempio di Look Up Table (LUT) per un'immagine truecolor]
)

Una LUT separata per ciascun canale richiede quindi 256 entry per canale. Tuttavia, se la trasformazione dipende contemporaneamente dai tre canali RGB, una LUT completa dovrebbe invece considerare tutte le possibili combinazioni dei tre valori, risultando molto più onerosa in termini di memoria.

Un'alternativa consiste nell'utilizzare una *palette di colori*, ovvero una tabella contenente 256 colori, ciascuno dei quali è rappresentato da un valore RGB a 24 bit. In questo caso, ogni pixel dell'immagine può essere rappresentato da un solo byte (8 bit), che funge da indice nella palette per ottenere il colore corrispondente.

In questo modo si riduce la memoria necessaria per memorizzare i pixel dell'immagine, ma si limita il numero di colori disponibili a 256:

#figure(
image("images/palette_color.png", width: 70%),
caption: [Esempio di Look Up Table (LUT) per un'immagine a 8 bit con palette di colori]
)

In una LUT ogni valore di ingresso è associato al corrispondente valore di uscita:

+ è spesso utilizzata per la visualizzazione in pseudo-colori;
+ è fondamentale per implementare in modo efficiente gli operatori puntuali;
+ spesso le LUT sono implementate direttamente in hardware.

#figure(
image("images/LUT.png", width: 70%),
caption: [Esempio di Look Up Table (LUT) applicata a un'immagine digitale]
)

Una LUT può essere, per esempio, applicata a un'immagine per ottenere una rappresentazione termica, nella quale i colori rappresentano le diverse temperature rilevate dai sensori:

#figure(
image("images/termica.png", width: 20%),
caption: [Esempio di Look Up Table (LUT) applicata a un'immagine digitale per ottenere una rappresentazione termica]
)

== Istogramma di un'immagine

L'*istogramma* $H(k)$ di un'immagine rappresenta il numero di pixel che hanno livello di grigio uguale a $k$:

#align(center)[
$H(k) = "numero di pixel con livello di grigio uguale a" k$
]

L'analisi dell'istogramma fornisce generalmente utili informazioni sulle proprietà dell'immagine legate alla frequenza dei diversi livelli di grigio. Tuttavia, nell'istogramma *l'informazione spaziale è persa*, poiché non viene considerata la posizione dei pixel nell'immagine.

Se l'immagine ha dimensioni $N times M$, l'istogramma può assumere valori compresi tra:

#align(center)[
$0 <= H(k) <= N M$
]

Infatti, $H(k) = 0$ se nessun pixel ha livello di grigio $k$, mentre $H(k) = N M$ se tutti i pixel dell'immagine hanno lo stesso livello di grigio $k$.

Inoltre, considerando tutti i possibili livelli di grigio, vale:

#align(center)[
$sum_(k=0)^(L-1) H(k) = N M$
]

dove $L$ è il numero di possibili livelli di grigio. Per un'immagine a 8 bit, ad esempio, $L = 256$ e quindi $k in {0, 1, ..., 255}$.

#figure(
image("images/istogramma.png", width: 70%),
caption: [Esempio di istogramma di un'immagine digitale]
)

=== Istogramma normalizzato

L'*istogramma normalizzato* rappresenta la frequenza relativa di occupazione dei diversi livelli di grigio ed è interpretato come una stima della probabilità che un pixel scelto casualmente dall'immagine abbia valore $k$.

Si definisce come:

#align(center)[
$p(k) = H(k) / (N M)$
]

dove $N M$ è il numero totale di pixel dell'immagine.

L'istogramma fornisce quindi una **descrizione compatta del contenuto dell'immagine** ed è utilizzato in molti contesti dell'elaborazione delle immagini.

#figure(
image("images/istogramma_norm.png", width: 70%),
caption: [Esempio di istogramma normalizzato di un'immagine digitale]
)

Tuttavia, *immagini diverse possono avere lo stesso istogramma*, poiché l'istogramma non contiene informazioni sulla posizione dei pixel.

#figure(
image("images/istogrammi.png", width: 90%),
caption: [Relazione tra immagini diverse e istogrammi identici]
)

Esiste quindi un caso particolare in cui, conoscendo esclusivamente l'istogramma, è possibile ricostruire l'immagine: ciò avviene quando l'istogramma contiene un solo valore non nullo, cioè quando tutti i pixel hanno lo stesso livello di grigio. In questo caso l'immagine è necessariamente uniforme.

In generale, invece, l'istogramma non permette di ricostruire l'immagine originale.

Vi è comunque una certa corrispondenza tra l'istogramma e l'apparenza dell'immagine: la distribuzione dei livelli di grigio può fornire informazioni, ad esempio, sulla luminosità e sul contrasto dell'immagine.

=== Esempio: Oggetto scuro su sfondo chiaro

Consideriamo un'immagine costituita da un *oggetto scuro su uno sfondo chiaro*.

In questo caso, l'istogramma dei livelli di grigio mostra una tipica distribuzione **bimodale** (ovvero con due picchi ben distinti), corrispondente a due gruppi principali di valori:
- *Valori bassi di $k$ (attorno a 80):* corrispondono ai pixel che compongono l'oggetto scuro al centro;
- *Valori alti di $k$ (attorno a 140):* corrispondono ai pixel dello sfondo chiaro e del piccolo cerchio interno.

La posizione, l'ampiezza e l'altezza dei picchi forniscono informazioni fondamentali sulle caratteristiche geometriche e radiometriche dell'immagine.

#figure(
  image("images/istogramma_picchi.png", width: 75%),
  caption: [Esempio di istogramma di un'immagine con oggetto scuro su sfondo chiaro e relativo profilo bimodal del conteggio dei pixel.]
)

==== Stima di Luminosità e Contrasto dall'Istogramma

Dall'analisi dell'istogramma è possibile stimare direttamente due proprietà visive primarie dell'immagine:

1. *Luminosità media:*
   - Può essere valutata osservando la posizione complessiva dei picchi lungo l'asse orizzontale $k$.
   - Se i picchi si concentrano verso valori bassi ($k approx 0$), l'immagine risulterà globale o prevalentemente scura (sottoesposta).
   - Se i picchi si concentrano verso valori alti ($k approx L-1$), l'immagine risulterà chiara o sovraesposta.
   - Nell'esempio specifico, i picchi si trovano nella fascia medio-alta del range (tra 80 e 150 su 255), indicando un'immagine con luminosità media moderatamente chiara.

2. *Contrasto:*
   - Può essere stimato osservando la **distanza tra i picchi** e la **larghezza dell'intervallo occupato** dai valori di grigio.
   - Picchi molto vicini indicano un intervallo dinamico ridotto e quindi un *basso contrasto* (come nell'esempio, in cui l'intero istogramma è ristretto tra 70 e 150, rendendo l'immagine grigia e poco staccata).
   - Picchi ben separati e sparsi su tutto l'asse $k$ indicano un *elevato contrasto*.

==== Interpretazione quantitativa delle aree dell'immagine

L'altezza (frequenza $n_k$) di ciascun picco è direttamente proporzionale all'estensione superficiale (numero di pixel) della regione corrispondente nell'immagine:
- *Altezza del picco dello sfondo ($k approx 140$):* raggiunge quasi 17.000 pixel, poiché lo sfondo chiaro e il cerchio centrale occupano la maggior parte della superficie dell'immagine.
- *Altezza del picco dell'oggetto ($k approx 80$):* si ferma a circa 5.000 pixel, riflettendo il fatto che la superficie del quadrato scuro è inferiore rispetto a quella dello sfondo.

Quindi si può concludere che l'immagine non è così tanto contrastata, in quanto i picchi sono vicini tra loro e non si estendono su tutto il range dinamico, ossia l'intervallo dei livelli di grigio disponibili.

== Contrasto e luminosita’ locale 