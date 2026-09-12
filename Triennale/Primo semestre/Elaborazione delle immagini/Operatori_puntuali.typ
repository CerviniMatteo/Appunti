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
  image("images/operatori_puntuali_curve.png", width: 80%),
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
[*#text(fill: red.darken(20%))[IN]*], [0], [1], [2], [3], [4], [5], [6], [7], [...],
[*#text(fill: red.darken(20%))[OUT]*], [$F(0)$], [$F(1)$], [$F(2)$], [$F(3)$], [$F(4)$], [$F(5)$], [$F(6)$], [$F(7)$], [...]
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
image("images/istogramma.png", width: 60%),
caption: [Esempio di istogramma di un'immagine digitale]
)

=== Istogramma normalizzato

L'*istogramma normalizzato* rappresenta la frequenza relativa di occupazione dei diversi livelli di grigio ed è interpretato come una stima della probabilità che un pixel scelto casualmente dall'immagine abbia valore $k$.

Si definisce come:

#align(center)[
$p(k) = H(k) / (N M)$
]

dove $N M$ è il numero totale di pixel dell'immagine.

L'istogramma fornisce quindi una *descrizione compatta del contenuto dell'immagine* ed è utilizzato in molti contesti dell'elaborazione delle immagini.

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

In questo caso, l'istogramma dei livelli di grigio mostra una tipica distribuzione *bimodale*(ovvero con due picchi ben distinti), corrispondente a due gruppi principali di valori:
- *Valori bassi di $k$ (attorno a 80):* corrispondono ai pixel che compongono l'oggetto scuro al centro;
- *Valori alti di $k$ (attorno a 140):* corrispondono ai pixel dello sfondo chiaro e del piccolo cerchio interno.

La posizione, l'ampiezza e l'altezza dei picchi forniscono informazioni fondamentali sulle caratteristiche geometriche e radiometriche dell'immagine.

#figure(
  image("images/istogramma_picchi.png", width: 65%),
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
   - Può essere stimato osservando la *distanza tra i picchi* e la *larghezza dell'intervallo occupato* dai valori di grigio.
   - Picchi molto vicini indicano un intervallo dinamico ridotto e quindi un *basso contrasto* (come nell'esempio, in cui l'intero istogramma è ristretto tra 70 e 150, rendendo l'immagine grigia e poco staccata).
   - Picchi ben separati e sparsi su tutto l'asse $k$ indicano un *elevato contrasto*.

==== Interpretazione quantitativa delle aree dell'immagine

L'altezza (frequenza $n_k$) di ciascun picco è direttamente proporzionale all'estensione superficiale (numero di pixel) della regione corrispondente nell'immagine:
- *Altezza del picco dello sfondo ($k approx 140$):* raggiunge quasi 17.000 pixel, poiché lo sfondo chiaro e il cerchio centrale occupano la maggior parte della superficie dell'immagine.
- *Altezza del picco dell'oggetto ($k approx 80$):* si ferma a circa 5.000 pixel, riflettendo il fatto che la superficie del quadrato scuro è inferiore rispetto a quella dello sfondo.

Quindi si può concludere che l'immagine non è così tanto contrastata, in quanto i picchi sono vicini tra loro e non si estendono su tutto il range dinamico, ossia l'intervallo dei livelli di grigio disponibili.

=== Valore medio e deviazione standard dei livelli di grigio
Dall'istogramma è possibile calcolare il valore medio e la deviazione standard dei livelli di grigio, che forniscono ulteriori informazioni sulla luminosità e sul contrasto dell'immagine.
#figure(
  image("images/valore_medio_dev_std_isto.png", width: 100%),
  caption: [Formula di calcolo del valore medio e della deviazione standard dei livelli di grigio a partire dall'istogramma di un'immagine digitale.]
)
== Contrasto e luminosita’ 
La *luminosità* di un'immagine è definita come il valore medio dei livelli di grigio dei pixel che la compongono. In altre parole, rappresenta la quantità di luce percepita nell'immagine:
#figure(
  image("images/luminosità.png", width: 50%),
  caption: [Esempio di grafico della luminosità di un'immagine.]
)

Il *contrasto* di un'immagine, invece, rappresenta la differenza tra le aree chiare e scure dell'immagine stessa. Un contrasto elevato significa che le differenze tra le zone luminose e quelle scure sono marcate, mentre un contrasto basso indica che le differenze sono meno evidenti,
normalizzando l'intervallo dei livelli di grigio tra il valore minimo e massimo presente nell'immagine, otteniamo il contrasto *C* dell'immagine:
#align(center,
  $ C = abs((I_p - I_n) / I_n) $
)
tuttavia questa formula non rispecchia fedelmente la percezione visiva del contrasto, poiché non tiene conto della distribuzione dei livelli di grigio nell'immagine:
#figure(
  image("images/contrasto_form.png", width: 35%),
  caption: [Esempio di applicazione della formula del contrasto a un'immagine digitale.]
)

=== Luminosità media
Definiamo la luminosità l'area sotto la curva del valore l, con l funzione che associa il livello di grigio di un punto, integrato per ogni variabile, diventando il volumo, e normalizzato per ottenre un valore compreso tra 0 e 1:
#align(center,
  $ l_(a v g) = (integral_y integral_x l(x, y) d x  d y) / (integral_y integral_x 1 d x d y) $
) 

#figure(
  grid(
    align: center,
    columns: 2,
    image("images/contrasto_dollaro.png", width: 60%),
    image("images/luminanza_dollaro.png", width: 70%),
  ),
  caption: [Esempio di immagini con luminosità diverse]
)

invece la definizione di contrasto sulle immagini è più ambigua, in genere si dice che una immagine è ben contrastata se “sfrutta” l’intero range di possibili valori:
#figure(
  image("images/contrasto_dollaro_.png", width: 70%),
  caption: [Esempio di immagini con contrasti diversi]
)

osservando l'istogramma dei chicchi di caffe:
#figure(
  image("images/istogramma_caffe.png", width: 90%),
  caption: [Esempio di istogramma di un'immagine digitale con chicchi di caffè]
)
+ Quello in alto a sinistra ci dice che l'immagine non ha un alto contrasto perche i grigi sono tutti distribuiti a metà range dinamico, non è ne chiara, ne scura, ma è grigia.
+ Quello in basso a sinistra ci dice che l'immagine ha un alto contrasto, perche usa tutto il range dinamico
+ Quella in alto a destra ci dice che l'immagine è scura, perche i grigi sono tutti distribuiti nella parte sinistra del range dinamico e quindi non ha un alto contrasto.
+ Quella in basso a destra ci dice che l'immagine è chiara, perche i grigi sono tutti distribuiti nella parte destra del range dinamico e quindi non ha un alto contrasto.

#figure(
  image("images/contrasti.png", width: 100%),
  caption: [Immagini e commenti sui relativi istogrammi e contrasto]
)

Osservando l'immagine di lena:
#figure(
  image("images/lena_isto.png", width: 70%),
  caption: [Esempio di immagine di Lena e relativo istogramma]
)

l'immagine in alto di Lena ha piu contrasto, perche sfrutta tutto il range dinamico, mentre quella in basso ha meno contrasto, perche i grigi sono tutti distribuiti a metà range dinamico.

== Operatore di thresholding
Un operatore puntuale calcola il valore di un pixel dell’immagine di uscita in funzione esclusivamente del valore del corrispondente pixel dell’immagine ingresso.

Di conseguenza l’operatore e’ definito mediante una funzione di trasformazione (“mapping function”):

#align(center,
$S = M(r)$
)

Un esempio di operatore puntuale e l’operatore di “Thresholding” (sogliatura):
#align(center,
$ 
M(r) = cases(
  0 & quad "if" r <= T,
 L-1 & quad "if" r > T
)
$
)

#figure(
  image("images/threshold.png", width: 35%),
  caption: [Grafico della funzione di trasformazione dell’operatore di thresholding]
)

== Operatori puntuali lineari
Un operatore puntuale $h$ applicato all'immagine $f(n)$ è una funzione che viene applicata identicamente a ogni pixel, creando una nuova immagine $g(n)$:
- Per ogni pixel di coordinate $n$ (ovvero il vettore di coordinate $(x,y)$), si ha:
  $ g(n) = h(f(n)) $
- Le operazioni puntuali lineari possono essere definite come:
  $ g(n) = P f(n) + L $
- Dove $P$ è un fattore di scala moltiplicativo, mentre $L$ è un fattore di offset.
- Nella scelta dei fattori $P$ e $L$ è necessario evitare condizioni di saturazione, ovvero:
  $ g(n) < 0 $
  e
  $ g(n) > K - 1 $

  Operativamente, se:
  $ g(n) < 0 $
  allora si pone:
  $ g(n) = 0 $

  mentre se:
  $ g(n) > K - 1 $
  allora si pone:
  $ g(n) = K - 1 $

- Ponendo P=1, g(n) =P f(n) + L diventa 
  $ g(n) = f(n) + L $ 
  e quindi l'operatore puntuale lineare diventa un operatore di traslazione della scala dei grigi

#figure(
  grid(
    align: center,
    columns: 2,
    image("images/dollari_p.png", width: 70%),
    image("images/grafico_dollari_p.png", width: 100%),
  ),
  caption: [ Esempio di operatore puntuale lineare di traslazione della scala dei grigi applicato a un'immagine digitale]
)

=== Negativo di un'immagine

Per ottenere il negativo di un'immagine, si può utilizzare un operatore
puntuale lineare con:

#align(center,
  $ P = -1 " e " L = K - 1 $
)

dove $K$ è il numero di livelli di grigio dell'immagine. 

La scelta di $P = -1$ permette di invertire l'ordine dei livelli di grigio, mentre
$L = K - 1$ trasla il risultato nell'intervallo valido $[0, K-1]$.

In questo modo, ogni pixel dell'immagine di uscita sarà calcolato come:

#align(center,
  $ g(n) = -f(n) + K - 1$
)

uguale a 
#align(center,
  $ g(n) = K - 1 - f(n) $
)

#figure(
  image("images/orologio_grigio.png", width: 70%),
  caption: [Applicazione dell'operatore puntuale lineare per ottenere il negativo di un'immagine digitale di un orologio bianco]
)

A volte, per esempio in ambito medico, si preferisce visualizzare le immagini in negativo, poiché in alcuni casi i dettagli risultano più evidenti. 

Questo è dovuto al nostro sistema visivo, che percepisce meglio i dettagli in aree scure rispetto a quelle chiare. In altre parole, il contrasto tra le diverse strutture dell'immagine può essere più facilmente individuato quando i toni sono invertiti:

#figure(
  image("images/seno_grigi.png", width: 80%),
  caption: [Applicazione dell'operatore puntuale lineare per ottenere il negativo di un'immagine digitale di una mammografia]
)

=== Modifica del contrasto di un'immagine

Pendiamo la seguente immagine:

#figure(
  image("images/ragazza_1.png", width: 80%),
  caption: [Applicazione dell'operatore puntuale lineare per la riduzione del contrasto su un'immagine digitale di una ragazza]
)

dopo vari tentativi, soto stati appliccati questi due parametri:

#align(center,
$g(n) = 0.2 f(n) + 200$
)

quindi:

#align(center,
$P = 0.2, quad L = 200$
)

*Effetto sulla luminosità:*

La traslazione $L = 200$ sposta tutti i livelli di grigio verso valori elevati. L'immagine diventa quindi *molto più chiara*.

*Effetto sul contrasto:*

$P = 0.2$ comprime i livelli di grigio. Ad esempio:

#align(center,
$0 arrow.r 200$
)

#align(center,
$100 arrow.r 220$
)

#align(center,
$200 arrow.r 240$
)

#align(center,
$255 arrow.r 251$
)

Quindi i livelli che prima erano distribuiti su un intervallo molto ampio vengono concentrati in una zona ristretta, circa tra $200$ e $251$. Di conseguenza l'immagine perde *contrasto* e appare sbiadita.

Anche l'istogramma mostra chiaramente questo comportamento: quello originale ha un ottimo contrasto in quanto sfrutta tutto il range dinamico $0$-$255$, mentre quello trasformato viene *spostato verso destra e compresso* intorno ai valori alti.

Nella seconda immagine viene mostrato l'effetto dello *scaling dell'intensità*:

#figure(
  image("images/ragazza_2.png", width: 70%),
  caption: [Applicazione dell'operatore puntuale lineare per lo scaling dell'intensità su un'immagine digitale di una ragazza]
)

Partendo dall'immagine ottenuta precedentemente, i livelli di grigio vengono riscalati per aumentare la differenza tra le intensità:

#align(center,
$g(n) = P f(n)$
)

con un valore di $P$ maggiore di $1$.

Quando $P > 1$, le differenze tra i livelli di grigio vengono *amplificate*.

Ad esempio, se $P = 2$:

#align(center,
$50 arrow.r 100$
)

#align(center,
$100 arrow.r 200$
)

#align(center,
$150 arrow.r 300$
)

Quest'ultimo valore supera il massimo rappresentabile $K - 1 = 255$, quindi si verifica la *saturazione*:

#align(center,
$300 arrow.r 255$
)

Per questo, nell'immagine finale si vedono zone molto scure e molto chiare più marcate: il *contrasto aumenta*, ma alcuni pixel possono perdere informazione a causa della saturazione.

L'istogramma, infatti, viene *allargato* rispetto a quello iniziale. Le intensità si distribuiscono maggiormente lungo l'intervallo disponibile, mentre i valori che superano $255$ vengono accumulati sul valore massimo.

Utilizzando l'intero range disponibile, il contrasto aumenta tornando vicino a quello dell'immagine originale.

Inoltre, il nuovo istogramma presenta molti meno livelli di grigio rispetto a quello originale.

Nonostante la perdita di informazione, l'immagine risulta però *visivamente molto simile a quella originale*. Questo è dovuto anche al fatto che il nostro sistema visivo non percepisce le differenze tra i livelli di luminanza in modo lineare: la sensibilità alle variazioni di intensità dipende dal livello di luminanza stesso.

Di conseguenza, la rimozione di alcuni livelli di grigio, soprattutto quando questi sono molto vicini tra loro, può risultare *poco o per nulla percepibile dall'occhio umano*. In altre parole, una perdita di informazione numerica non implica necessariamente una perdita di informazione *percettivamente significativa*.

Su questo principio si basano molte tecniche di compressione delle immagini, come ad esempio il formato JPEG, che sfrutta la percezione visiva per ridurre la quantità di dati senza compromettere eccessivamente la qualità percepita dell'immagine.

=== Stretch del contrasto

L'operatore di *contrast stretching* migliora il contrasto dell'immagine espandendo la dinamica dei livelli di grigio su un intervallo più ampio. 

Detti $G_"min"$ e $G_"max"$ i livelli di grigio minimo e massimo dell'immagine iniziale, viene utilizzata una funzione di mapping lineare per espandere la dinamica nell'intervallo desiderato [$G'_"min"$, $G'_"max"$]:

$ P_"out" = (P_"in" - G_"min") dot ((G'_"max" - G'_"min") / (G_"max" - G_"min")) + G'_"min" $

Tipicamente, la dinamica viene espansa sull'intero intervallo disponibile, $[0, 255]$:

$ P_"out" = (P_"in" - G_"min") dot (255 / (G_"max" - G_"min")) $

La funzione di mapping precedentemente definita è poco robusta rispetto all'eventuale presenza di *outlier* (pixel fuori range con livello di grigio molto basso o molto alto): l'intervallo [$G_"min"$, $G_"max"$] risulterà più esteso di quanto effettivamente sia, riducendo o annullando l'effetto di miglioramento del contrasto.

- In questi casi si preferisce determinare $G_"min"$ e $G_"max"$ selezionando degli opportuni valori percentuali sull'istogramma dei livelli di grigio (ad esempio 5% e 95%).
- Determinati $G_"min"$ e $G_"max"$, dall'immagine stessa o eventualmente da un insieme rappresentativo di immagini, avremo la seguente trasformazione con saturazione/clipping:

$ P_"out" = cases(
  G'_"min" & quad "se " P_"in" < G_"min",
  (P_"in" - G_"min") dot ((G'_"max" - G'_"min") / (G_"max" - G_"min")) + G'_"min" & quad  "se " G_"min" <= P_"in" <= G_"max",
  G'_"max" & quad "se " P_"in" > G_"max"
) $

#figure(
  image("images/contrasto_cielo_stelle.png", width: 60%),
  caption: [Esempio di applicazione dell'operatore di contrast stretching per migliorare la visibilità di un'immagine digitale del cielo stellato]
)

== Operatori puntuali non lineari
Altri operatori puntuali non lineari possono essere utilizzati per migliorare la qualità visiva di un'immagine digitale. Questi operatori non seguono una relazione lineare tra i valori di ingresso e uscita, ma possono includere trasformazioni più complesse come funzioni logaritmiche, esponenziali o altre forme di mapping non lineare.

=== Scaling logaritmico
La trasformazione realizza l’espansione della dinamica per bassi valori di r, e la compressione della dinamica per alti valori di r:

#align(center,
$s = C log(1 + r)$
)

dove C è una costante di scala, che va scelta opportunamente per far rientrare i valori trasformati nel range corretto, cioè in [0, L-1]
#figure(
  image("images/operatore_log.png", width: 40%),
  caption: [Grafico della funzione di trasformazione dell’operatore puntuale logaritmico]
)

Prendiamo come riferimento un'immagine che rappresenta lo spettro della trasformata di fourier di una immagine sconosciuta, con range dinamico:
#align(center,
$[0, 1.5 dot 10^6]$
)
quantizzata a 8 bit e applichiamo l'operatore puntuale logaritmico con C = 1:
#figure(
  image("images/fourier_spectr.png", width: 90%),
  caption: [Esempio dell'applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale dello spettro della trasformata di Fourier]
)

come vediamo l'immagine sulla destra ha un contrasto migliore rispetto a quella sulla sinistra, in quanto i dettagli delle frequenze più basse sono più visibili grazie all'espansione della dinamica per i valori di r più bassi.

Otteniamo un nuovo range dinamico pari a 
#align(center,
$[0, 0.62]$
)

Per sapere come calcolare la costante C, possiamo utilizzare la seguente formula:
#align(center,
$C = ((L-1) / (log_r))$
)

in quanto:
#align(center,
$s < c log(1 + r) $
)
- Siccome c è una costante di scala, possiamo scegliere un valore di c tale che il massimo valore di s sia uguale a L-1
- Siccome il range dei valori di partenza è 

#align(center,
$0  r < R$
 )
  si ha 
  
#align(center,
$0 < s < c log(1+R)$
)
- Se R>>1, come normalmente avviene, per esempio, per lo spettro di Fourier di una immagine, si può porre: 
#align(center,
$c log_R = L-1$ 
)

da cui 

#align(center,
$c = (L-1)/log_R$
)

Nell'esempio sotto l'uso dell'operatore puntuale logaritmico ha permesso di migliorare la visibilità dei dettagli dell'immagine, rendendo più evidenti le frequenze più basse e comprimendo quelle più alte, senza perdere informazioni importanti:

#figure(
  image("images/scaling_log.png", width: 40%),
  caption: [Esempio di applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale con range dinamico elevato]
)

invece in quella seguente:
#figure(
  image("images/scaling_log_2.png", width: 40%),
  caption: [Esempio di applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale con range dinamico elevato]
)

l'operatore fa il suo lavoro, ma schiarendo l'immagine fa risaltare il rumore, quindi non è sempre la scelta migliore per migliorare la visibilità dei dettagli.

Lo scaling logaritmico è appropriato quando vogliamo migliorare la leggibilità dei dettagli nei toni scuri e possiamo sacrificare (comprimere) i toni chiari.

Motivo per cui per migliorare l'immagine sotto non è la scelta corretta utilizzare un operatore logaritmico, in quanto l'immagine è già molto chiara e l'uso di questo operatore farebbe risaltare il rumore presente nei toni chiari:
#figure(
  image("images/scaling_log_3.png", width: 35%),
  caption: [Esempio di applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale con range dinamico elevato]
)

=== Gamma correction

Se l’immagine è sottoesposta, i particolari nelle zone scure sono poco evidenti; in tal caso può essere utile *espandere la dinamica associata ai livelli scuri e comprimere quella dei livelli chiari*.

Viceversa, se l’immagine è sovraesposta, i particolari nelle zone chiare possono essere poco evidenti; in tal caso può essere utile *comprimere la dinamica associata ai livelli scuri ed espandere quella dei livelli chiari*.

L’espansione non uniforme della dinamica dell’immagine può essere ottenuta mediante elevazione a potenza dei livelli di intensità originari. Tale operazione è spesso denominata *gamma correction*:

#align(center,
$s = c r^gamma$
)

Gli effetti della trasformazione sono facilmente controllabili agendo sul parametro $gamma$, che consente di adattare la trasformazione stessa a un’ampia varietà di situazioni.

$C$ e $gamma$ sono costanti positive:

- $C$ è solitamente posta a $1$ oppure scelta in modo da normalizzare i valori nel range desiderato.
- $gamma$ è un parametro che controlla l'entità della trasformazione.

Gli effetti della trasformazione dipendono principalmente dal valore di $gamma$:

  - Se $0 < gamma < 1$, la funzione *espande la dinamica dei valori scuri e comprime quella dei valori chiari*.
  - Se $gamma > 1$, la funzione *comprime la dinamica dei valori scuri ed espande quella dei valori chiari*.

#figure(
image("images/gamma_correction.png", width: 30%),
caption: [Grafico della funzione di trasformazione dell’operatore puntuale di gamma correction]
)

Se i valori in ingresso appartengono a un range dinamico come $[0, 255]$, o comunque a un intervallo con limite superiore maggiore, è buona abitudine *normalizzare i valori di ingresso e di uscita nell’intervallo $[0,1]$*. Questo rende più semplice la scelta del parametro $gamma$ e la comprensione degli effetti della trasformazione.

Successivamente si può applicare la gamma correction ai valori normalizzati e poi rimappare i valori ottenuti nel range originale.

==== Applicazioni della gamma correction

Osservando l’immagine medica di una risonanza magnetica della spina dorsale, possiamo notare diverse applicazioni della gamma correction, con valori differenti di $gamma$, utilizzate per migliorare la visibilità dei dettagli nelle zone scure o chiare dell’immagine:

#figure(
image("images/gamma_correction_1.png", width: 100%),
caption: [Esempio di applicazione dell’operatore puntuale di gamma correction per migliorare la visibilità dei dettagli in un’immagine digitale di una risonanza magnetica della spina dorsale]
)

Possiamo vedere come l’immagine in basso a destra espanda eccessivamente i valori chiari, rendendo l’immagine troppo luminosa in alcune zone e causando una perdita di dettagli nelle regioni più chiare. Questo è dovuto al fatto che il parametro $gamma$ è stato impostato a un valore troppo basso ($gamma < 1$), causando una *forte espansione dei toni scuri e una compressione dei toni chiari*.

Se $gamma$ fosse impostato a un valore ancora più basso, ad esempio $0.4$ o inferiore, l’immagine diventerebbe ulteriormente più chiara, con una possibile perdita di dettagli nelle zone chiare e un aumento della visibilità del rumore nelle regioni scure.

Questa osservazione può essere verificata anche attraverso l’analisi dell’istogramma, che può mostrare molti valori concentrati verso il $255$. In questo caso si può verificare un *clipping dei toni chiari*, cioè una saturazione dei pixel al valore massimo, con conseguente perdita di informazione nelle zone più luminose.

Questa immagine, catturata da un elicottero:

#figure(
image("images/gamma_correction_2.png", width: 100%),
caption: [Esempio di applicazione dell’operatore puntuale di gamma correction per migliorare la visibilità dei dettagli in un’immagine digitale catturata da un elicottero]
)

mostra un’immagine originale con un contrasto relativamente basso e una distribuzione dei livelli di grigio che rende alcune zone dell’immagine eccessivamente luminose. Questo porta a una perdita di dettagli nelle zone scure e può rendere più evidente il rumore nelle zone chiare.

L’applicazione della gamma correction con un valore di $gamma > 1$ permette di *comprimere la dinamica dei toni scuri ed espandere quella dei toni chiari*.

Un valore di $gamma = 3$ può fornire un buon compromesso, rendendo l’immagine più scura e migliorando la leggibilità di alcune strutture.

Tuttavia, con $gamma = 4$ e $gamma = 5$, la trasformazione può diventare eccessiva: l’immagine diventa troppo scura, in particolare nelle zone con vegetazione, e alcuni dettagli possono andare persi.

==== Operatore di gamma correction a tratti

Possiamo applicare la gamma correction a tratti, definendo una funzione di mapping a tratti che combina diverse trasformazioni di gamma per diverse regioni dell’immagine. Questo approccio consente di adattare la correzione in modo più preciso alle caratteristiche specifiche dell’immagine, migliorando la visibilità dei dettagli sia nelle zone scure che in quelle chiare:
#align(center,
$T(r) = cases(
  0 & quad "se" r < r_1,
  ((r-r_1)/(r_2 - r_1)^g) & quad "se " r_1 <= r < r_2,
  1 & quad "se " r >= r_2
)$
)

#figure(
image("images/gamma_tratti.png", width: 100%),
caption: [Grafico della funzione di trasformazione dell’operatore puntuale di gamma correction a tratti]
)



#figure(
image("images/gamma_2.png", width: 100%),
caption: [Grafico della funzione di trasformazione dell’operatore puntuale di gamma correction a tratti]
)

La caratteristica ingresso/uscita di molti sensori e dispositivi per la resa delle immagini è non lineare e può essere approssimata con la relazione y = xγ.

L’operatore di elevazione a potenza può allora essere impiegato per compensare la non linearità del sensore o del dispositivo (r = 1/γ). 

Siccome per alcune elaborazioni è necessario che l’immagine sia lineare(applicazione operatore media per esempio), l'impostazione di deafult dei dispositivi di gamma correction andrebbe rimossa.

#figure(
image("images/gamma_3.png", width: 85%),
caption: [Pipeline di elaborazione delle immagini con gamma correction]
)


=== Binarizzazione di un'immagine

La binarizzazione o sogliatura e’ uno degli esempi più semplici di operatore puntuale locale nell'elaborazione di immagini a livello di pixel.

L’immagine di output è un’immagine binaria:

#align(center,
$T(r) = cases(
  M(r) = 0 & quad "se" r < T,
  L-1 & quad "se" r ≥ T
)$
)

)

T e’ una soglia opportuna.

=== Sogliatura interattiva

Tecnica interattiva per la selezione della soglia T, il risultato dipende fortemente dall'immagine, ossia dalle proprietà degli oggetti e dalla condizioni di illuminazione:

#figure(
image("images/sogliatura_1.png", width: 40%),
caption: [Esempio di applicazione dell’operatore puntuale di sogliatura interattiva per la binarizzazione di un'immagine digitale]
)

La soglia va scelta opportunamente, altrimendi alcuni dettagli e bordi vengono persi,
se messa troppo bassa si rischia di perdere dettagli importanti, se messa troppo alta si rischia di includere rumore e dettagli non desiderati.

Una scelta intermedia della soglia permette di ottenere un buon compromesso tra la conservazione dei dettagli e la riduzione del rumore.

Sotto vediamo un esempio di sogliatura interattiva con tre diverse soglie, che mostrano come la scelta della soglia influisca sul risultato finale della binarizzazione, e che esse si possano scegliere in base alle caratteristiche del suo isotramma, come la posizione dei picchi e la distribuzione dei livelli di grigio:

#figure(
image("images/sogliatura_2.png", width: 70%),
caption: [Esempio di applicazione dell’operatore puntuale di sogliatura interattiva per la binarizzazione di un'immagine digitale]
)

infatti è possibile automatizzare la scelta della soglia T in base all'istogramma dell'immagine, utilizzando metodi come l'algoritmo di Otsu, che cerca di minimizzare la varianza intra-classe dei pixel binarizzati.

#figure(
image("images/sogliatura_3.png", width: 80%),
caption: [Esempio di applicazione automatica dell’operatore puntuale di sogliatura interattiva per la binarizzazione di un'immagine digitale]
)

=== Slicing

Lo *slicing* permette di evidenziare uno specifico intervallo di livelli di grigio $[a,b]$.

#align(center,
  $s = cases(
    255 "se" a <= r <= b,
    0 "altrimenti"
  )$
)

In questo modo i pixel appartenenti all’intervallo selezionato vengono evidenziati, mentre gli altri vengono portati a nero.

#figure(
image("images/slicing.png", width: 90%),
caption: [Esempio di applicazione dell’operatore puntuale di slicing per la evidenziazione di un intervallo di livelli di grigio]
)

Il bit-plane slicing consiste nello scomporre un’immagine in N (solitimente 8) immagini
binarie, rappresentate dai vari piani.

#figure(
image("images/bit_slicing.png", width: 70%),
caption: [Esempio di bit-plane slicing di un'immagine digitale, che mostra i diversi piani di bit separati]
)

== Equalizzazione dell'istogramma