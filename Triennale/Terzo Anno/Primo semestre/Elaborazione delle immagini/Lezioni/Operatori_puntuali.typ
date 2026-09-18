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
image("images/termica.png", width: 10%),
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
  image("images/istogramma_picchi.png", width: 50%),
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
  image("images/valore_medio_dev_std_isto.png", width: 70%),
  caption: [Formula di calcolo del valore medio e della deviazione standard dei livelli di grigio a partire dall'istogramma di un'immagine digitale.]
)

=== Istrogramma cumulativo

L'*istogramma cumulativo* rappresenta la percentuale di pixel con livello di grigio minore o uguale a $k$ ed è definito come:
Si definisce come:

#align(center)[
$A(k) = sum_(j <= k) P(j)$
]

dove $P(j)$ è l'istogramma normalizzato, ovvero la frequenza relativa di occupazione dei diversi livelli di grigio, inoltre A(k) rispetto ad A(k-1) rappresenta la percentuale di pixel con livello di grigio esattamente uguale a $k$:

#align(center)[
$A(k) - A(k-1) = P(k)$
]

Inoltre per ogni livello di grigio $k$ vale la relazione:

#align(center)[
$sum_(forall j) P(j) = 1$
]

#figure(
  image("images/isto_cum.png", width: 40%),
  caption: [Esempio di istogramma cumulativo di un'immagine digitale.]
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
  image("images/contrasto_form.png", width: 40%),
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
    image("images/contrasto_dollaro.png", width: 70%),
    image("images/luminanza_dollaro.png", width: 70%),
  ),
  caption: [Esempio di immagini con luminosità diverse]
)

invece la definizione di contrasto sulle immagini è più ambigua, in genere si dice che una immagine è ben contrastata se “sfrutta” l’intero range di possibili valori:
#figure(
  image("images/contrasto_dollaro_.png", width: 60%),
  caption: [Esempio di immagini con contrasti diversi]
)

osservando l'istogramma dei chicchi di caffe:
#figure(
  image("images/istogramma_caffe.png", width: 70%),
  caption: [Esempio di istogramma di un'immagine digitale con chicchi di caffè]
)
+ Quello in alto a sinistra ci dice che l'immagine non ha un alto contrasto perche i grigi sono tutti distribuiti a metà range dinamico, non è ne chiara, ne scura, ma è grigia.
+ Quello in basso a sinistra ci dice che l'immagine ha un alto contrasto, perche usa tutto il range dinamico
+ Quella in alto a destra ci dice che l'immagine è scura, perche i grigi sono tutti distribuiti nella parte sinistra del range dinamico e quindi non ha un alto contrasto.
+ Quella in basso a destra ci dice che l'immagine è chiara, perche i grigi sono tutti distribuiti nella parte destra del range dinamico e quindi non ha un alto contrasto.

#figure(
  image("images/contrasti.png", width: 60%),
  caption: [Immagini e commenti sui relativi istogrammi e contrasto]
)

Osservando l'immagine di lena:
#figure(
  image("images/lena_isto.png", width: 60%),
  caption: [Esempio di immagine di Lena e relativo istogramma]
)

l'immagine in alto di Lena ha piu contrasto, perche sfrutta tutto il range dinamico, mentre quella in basso ha meno contrasto, perche i grigi sono tutti distribuiti a metà range dinamico.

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
    image("images/dollari_p.png", width: 65%),
    image("images/grafico_dollari_p.png", width: 100%),
  ),
  caption: [ Esempio di operatore puntuale lineare di traslazione della scala dei grigi applicato a un'immagine digitale]
)

=== Operatore di thresholding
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
  image("images/threshold.png", width: 30%),
  caption: [Grafico della funzione di trasformazione dell’operatore di thresholding]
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
  image("images/ragazza_1.png", width: 50%),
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

$P = 0.2$ comprime i livelli di grigio.

Quindi i livelli che prima erano distribuiti su un intervallo molto ampio vengono concentrati in una zona ristretta, circa tra $200$ e $251$. Di conseguenza l'immagine perde *contrasto* e appare sbiadita.

Anche l'istogramma mostra chiaramente questo comportamento: quello originale ha un ottimo contrasto in quanto sfrutta tutto il range dinamico $0$-$255$, mentre quello trasformato viene *spostato verso destra e compresso* intorno ai valori alti.


#figure(
  image("images/ragazza_2.png", width: 50%),
  caption: [Applicazione dell'operatore puntuale lineare per lo scaling dell'intensità su un'immagine digitale di una ragazza]
)


Nella seconda immagine(sopra) viene mostrato l'effetto dello *scaling dell'intensità*:

Partendo dall'immagine ottenuta precedentemente, i livelli di grigio vengono riscalati per aumentare la differenza tra le intensità:

#align(center,
$g(n) = P f(n)$
)

con un valore di $P$ maggiore di $1$.

Quando $P > 1$, le differenze tra i livelli di grigio vengono *amplificate*.

Se un valore supera il massimo rappresentabile, ossia: $K - 1 = 255$, allora si verifica la *saturazione*:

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
  image("images/contrasto_cielo_stelle.png", width: 45%),
  caption: [Esempio di applicazione dell'operatore di contrast stretching per migliorare la visibilità di un'immagine digitale del cielo stellato]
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
image("images/sogliatura_1.png", width: 30%),
caption: [Esempio di applicazione dell’operatore puntuale di sogliatura interattiva per la binarizzazione di un'immagine digitale]
)

La soglia va scelta opportunamente, altrimendi alcuni dettagli e bordi vengono persi,
se messa troppo bassa si rischia di perdere dettagli importanti, se messa troppo alta si rischia di includere rumore e dettagli non desiderati.

Una scelta intermedia della soglia permette di ottenere un buon compromesso tra la conservazione dei dettagli e la riduzione del rumore.

Sotto vediamo un esempio di sogliatura interattiva con tre diverse soglie, che mostrano come la scelta della soglia influisca sul risultato finale della binarizzazione, e che esse si possano scegliere in base alle caratteristiche del suo isotramma, come la posizione dei picchi e la distribuzione dei livelli di grigio:

#figure(
image("images/sogliatura_2.png", width: 50%),
caption: [Esempio di applicazione dell’operatore puntuale di sogliatura interattiva per la binarizzazione di un'immagine digitale]
)

infatti è possibile automatizzare la scelta della soglia T in base all'istogramma dell'immagine, utilizzando metodi come l'algoritmo di Otsu, che cerca di minimizzare la varianza intra-classe dei pixel binarizzati.

#figure(
image("images/sogliatura_3.png", width: 60%),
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
image("images/slicing.png", width: 60%),
caption: [Esempio di applicazione dell’operatore puntuale di slicing per la evidenziazione di un intervallo di livelli di grigio]
)

Il bit-plane slicing consiste nello scomporre un’immagine in N (solitimente 8) immagini
binarie, rappresentate dai vari piani.

#figure(
image("images/bit_slicing.png", width: 35%),
caption: [Esempio di bit-plane slicing di un'immagine digitale, che mostra i diversi piani di bit separati]
)FL

== Operatori puntuali non lineari
Altri operatori puntuali non lineari possono essere utilizzati per migliorare la qualità visiva di un'immagine digitale. Questi operatori non seguono una relazione lineare tra i valori di ingresso e uscita, ma possono includere trasformazioni più complesse come funzioni logaritmiche, esponenziali o altre forme di mapping non lineare.

=== Scaling logaritmico
La trasformazione realizza l’espansione della dinamica per bassi valori di r, e la compressione della dinamica per alti valori di r:

#align(center,
$s = C log(1 + r)$
)

dove C è una costante di scala, che va scelta opportunamente per far rientrare i valori trasformati nel range corretto, cioè in [0, L-1]
#figure(
  image("images/operatore_log.png", width: 20%),
  caption: [Grafico della funzione di trasformazione dell’operatore puntuale logaritmico]
)

Prendiamo come riferimento un'immagine che rappresenta lo spettro della trasformata di fourier di una immagine sconosciuta, con range dinamico:
#align(center,
$[0, 1.5 dot 10^6]$
)
quantizzata a 8 bit e applichiamo l'operatore puntuale logaritmico con C = 1:
#figure(
  image("images/fourier_spectr.png", width: 50%),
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
  image("images/scaling_log.png", width: 30%),
  caption: [Esempio di applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale con range dinamico elevato]
)

invece in quella seguente:
#figure(
  image("images/scaling_log_2.png", width: 30%),
  caption: [Esempio di applicazione dell'operatore puntuale logaritmico per migliorare la visibilità di un'immagine digitale con range dinamico elevato]
)

l'operatore fa il suo lavoro, ma schiarendo l'immagine fa risaltare il rumore, quindi non è sempre la scelta migliore per migliorare la visibilità dei dettagli.

Lo scaling logaritmico è appropriato quando vogliamo migliorare la leggibilità dei dettagli nei toni scuri e possiamo sacrificare (comprimere) i toni chiari.

Motivo per cui per migliorare l'immagine sotto non è la scelta corretta utilizzare un operatore logaritmico, in quanto l'immagine è già molto chiara e l'uso di questo operatore farebbe risaltare il rumore presente nei toni chiari:
#figure(
  image("images/scaling_log_3.png", width: 20%),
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

Se i valori in ingresso appartengono a un range dinamico come $[0, 255]$, o comunque a un intervallo con limite superiore maggiore, è buona abitudine *normalizzare i valori di ingresso e di uscita nell’intervallo $[0,1]$*. Questo rende più semplice la scelta del parametro $gamma$ e la comprensione degli effetti della trasformazione:

$ y arrow y/255, x arrow x/255 : quad y/255 = (x/255)^r arrow y = 255^(1-r) x^r $

$ P_(o u t) = 255^(1-r) P_(i n)^r $

Successivamente si può applicare la gamma correction ai valori normalizzati e poi rimappare i valori ottenuti nel range originale.

==== Applicazioni della gamma correction

Osservando l’immagine medica di una risonanza magnetica della spina dorsale, possiamo notare diverse applicazioni della gamma correction, con valori differenti di $gamma$, utilizzate per migliorare la visibilità dei dettagli nelle zone scure o chiare dell’immagine:

#figure(
image("images/gamma_correction_1.png", width: 60%),
caption: [Esempio di applicazione dell’operatore puntuale di gamma correction per migliorare la visibilità dei dettagli in un’immagine digitale di una risonanza magnetica della spina dorsale]
)

Possiamo vedere come l’immagine in basso a destra espanda eccessivamente i valori chiari, rendendo l’immagine troppo luminosa in alcune zone e causando una perdita di dettagli nelle regioni più chiare. Questo è dovuto al fatto che il parametro $gamma$ è stato impostato a un valore troppo basso ($gamma < 1$), causando una *forte espansione dei toni scuri e una compressione dei toni chiari*.

Se $gamma$ fosse impostato a un valore ancora più basso, ad esempio $0.4$ o inferiore, l’immagine diventerebbe ulteriormente più chiara, con una possibile perdita di dettagli nelle zone chiare e un aumento della visibilità del rumore nelle regioni scure.

Questa osservazione può essere verificata anche attraverso l’analisi dell’istogramma, che può mostrare molti valori concentrati verso il $255$. In questo caso si può verificare un *clipping dei toni chiari*, cioè una saturazione dei pixel al valore massimo, con conseguente perdita di informazione nelle zone più luminose.

Questa immagine, catturata da un elicottero:

#figure(
image("images/gamma_correction_2.png", width: 60%),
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
image("images/gamma_tratti.png", width: 70%),
caption: [Grafico della funzione di trasformazione dell’operatore puntuale di gamma correction a tratti]
)



#figure(
image("images/gamma_2.png", width: 70%),
caption: [Grafico della funzione di trasformazione dell’operatore puntuale di gamma correction a tratti]
)

La caratteristica ingresso/uscita di molti sensori e dispositivi per la resa delle immagini è non lineare e può essere approssimata con la relazione y = xγ.

L’operatore di elevazione a potenza può allora essere impiegato per compensare la non linearità del sensore o del dispositivo (r = 1/γ). 

Siccome per alcune elaborazioni è necessario che l’immagine sia lineare(applicazione operatore media per esempio), l'impostazione di deafult dei dispositivi di gamma correction andrebbe rimossa.

#figure(
image("images/gamma_3.png", width: 85%),
caption: [Pipeline di elaborazione delle immagini con gamma correction]
)

== Equalizzazione dell'istogramma

Il limite degli operatori puntuali è che devono essere applicati con supervisione, in quanto non sono in grado di adattarsi automaticamente alle caratteristiche dell'immagine.

Un altro punto di debolezza è che agiscono localmente su un singolo pixel, senza considerare il contesto circostante.

Tuttavia, esistono operatori che possono essere applicati in modo *automatico e adattivo*, come l'equalizzazione dell'istogramma.

Si tratta di una tecnica di *image enhancement* che tende ad *aumentare il contrasto* dell'immagine. È molto popolare, anche se spesso abusata, in quanto non richiede la scelta di alcun parametro.

L'equalizzazione sfrutta il concetto alla base del *contrast stretching*, ovvero utilizzare il maggior numero possibile di livelli di grigio per accentuare il contrasto.

A differenza del *contrast stretching*, però, l'equalizzazione tende a *modificare la forma dell'istogramma*, cercando di ottenere una distribuzione il più possibile uniforme dei livelli di grigio.

In particolare:

- il *contrast stretching* tende a *stirare l'istogramma senza mutarne la forma*;
- l'equalizzazione tende a *mutare la forma dell'istogramma* per ottenere una distribuzione il più possibile uniforme.

Cerchiamo quindi di definire una trasformazione dell'istogramma che:

- mantenga l'*ordine dei livelli di grigio*, quindi sia una trasformazione monotona;
- renda l'istogramma risultante il più possibile *piatto*;
- mantenga l'istogramma sullo *stesso range di valori*;
- sia *completamente automatica*.

=== Definizione della Trasformazione

Supponiamo inizialmente che:

1. $r$ sia una variabile continua normalizzata, con $r in [0,1]$;
2. l'operazione sia definita come $s = T(r)$.

La trasformazione $T(r)$ deve soddisfare due condizioni:

- *a)* $T(r)$ deve essere una funzione a un solo valore e *monotonicamente crescente* nell'intervallo $0 <= r <= 1$;
- *b)* $0 <= T(r) <= 1$ per $0 <= r <= 1$.


#figure(
  image("images/eq_valido.png", width: 60%),
  caption: [Esempio di funzione di trasformazione valida e non valida per l'equalizzazione dell'istogramma]
)
Una funzione $T(r)$ che soddisfa entrambe le condizioni può quindi essere utilizzata per trasformare i livelli di grigio mantenendone l'ordine e il range.

La trasformazione inversa è:

$ r = T^(-1)(s) $

per $0 <= s <= 1$.

Si assume che anche $T^(-1)(s)$ soddisfi le condizioni a) e b) rispetto a $s$.

Se $r$ e $s$ sono viste come variabili aleatorie nell'intervallo $[0,1]$, possono essere caratterizzate mediante le rispettive *densità di probabilità*, indicate con:
$p_r(r)$ e $p_s(s)$.

Dalla teoria della probabilità, se $p_r(r)$ e $T(r)$ sono note e $T^(-1)(s)$ soddisfa la condizione a), si ha:

#align(center)[
  $ p_s(s) = [ p_r(r) (d r)/(d s) ]_(r = T^(-1)(s)) $
]

Difatti, considerati gli intervalli $[r, r + d r]$ e $[s, s + d s]$, tutti i punti di $[r, r + d r]$ devono essere trasformati in punti di $[s, s + d s]$.

Ne segue che le *aree, cioè le probabilità, devono essere uguali*:

$ p_r(r) d r = p_s(s) d s ==> p_s(s) = p_r(r) |(d r)/(d s)| $

Si consideri ora la trasformazione costituita dalla *funzione di distribuzione cumulativa (CDF)* di $r$:

$ s = T(r) = integral_0^r p_r(w) d w, quad 0 <= r <= 1 $

La CDF soddisfa entrambe le condizioni poste per $T(r)$.

Derivando $s$ rispetto a $r$ si ottiene, per il teorema fondamentale del calcolo integrale (regola di Leibniz):

$ (d s)/(d r) = p_r(r) $

e quindi:

$ (d r)/(d s) = 1 / (p_r(r)) $

Sostituendo nella relazione delle densità:

$ p_s(s) = [ p_r(r) (d r)/(d s) ]_(r = T^(-1)(s)) = p_r(r) . 1/(p_r(r)) = 1, quad 0 <= s <= 1 $

Pertanto, la trasformazione mediante la CDF produce una variabile $s$ con *densità uniforme* di valore $1$ nell'intervallo $[0,1]$.


Nei sistemi di elaborazione delle immagini a $L$ livelli di grigio (ad esempio $L = 256$), la trasformazione mediante CDF viene scalata nell'intervallo $[0, L-1]$:

$ s = T(r) = (L - 1) integral_0^r p_r(w) d w, quad 0 <= r <= L - 1 $

Derivando $s$ rispetto a $r$:

$ (d s)/(d r) = (d T(r))/(d r) = (L - 1) d/(d r) [ integral_0^r p_r(w) d w ] = (L - 1) p_r(r) $

Sostituendo nella formula della densità di probabilità:

$ p_s(s) = p_r(r) |(d r)/(d s)| = p_r(r) . 1 / ((L - 1) p_r(r)) = 1 / (L - 1), quad 0 <= s <= L - 1 $

Anche in questo caso, l'area totale si conserva ed è unitaria:

$ integral_0^(L-1) p_s(s) d s = integral_0^(L-1) 1 / (L - 1) d s = 1 $


La densità di probabilità della variabile trasformata è uniforme nel suo intervallo di
definizione, indipendentemente dalla funzione di trasformazione inversa:
 
#align(center,
$ T^(-1)(s) $
)
 
Utilizzando come trasformazione la funzione di distribuzione cumulativa CDF di r si ottiene dunque una immagine con densità di probabilità uniforme dei livelli di grigio,
indipendentemente dalla densità di probabilità iniziale.

Ne deriva un incremento nella gamma dinamica dei pixel che può avere notevoli effetti
sulla "apparenza" della immagine.

#figure(
  image("images/eq_esempio.png", width: 50%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

=== Caso discreto

Interpretiamo il livello di grigio come una variabile aleatoria discreta. Probabilità di occorrenza dei livelli di grigio:

$ p_r (r_k) = n_k / n quad "per" 0 <= r_k <= 1 "e" k = 0, dots, L-1 $

#v(0.5em)

La funzione per l'equalizzazione dell'istogramma nel caso discreto:

$ s_k = T(r_k) = sum_(j=0)^k p_r (r_j) = sum_(j=0)^k n_j / n, quad 0 <= r_k <= 1 "e" k = 0, 1, dots, L-1 $

dove:


- *Livello di grigio normalizzato ($r_k$)*: Intensità del pixel riscaldata nell'intervallo $[0, 1]$, dove $L$ è il numero totale di livelli di grigio (es. $L = 256$).
- *Probabilità di occorrenza ($p_r(r_k)$)*: $p_r(r_k) = n_k / n$, dove $n_k$ è il conteggio dei pixel di livello $r_k$ ed $n$ è il numero totale di pixel.
- *Funzione di trasformazione ($T(r_k)$)*: Coincide con la funzione di distribuzione cumulativa (CDF).

La trasformazione consiste nel trasformare ogni pixel di livello $r_k$ in un pixel di livello $s_k$, attraverso la $T(r_k)$ che si calcola direttamente dall'istogramma dell'immagine di input.


- Si consideri la seguente immagine di dimensione *20x20*.
- La prima colonna larga 10 ha colore 0, la seconda colonna larga 5, ha colore 1, la terza colonna larga 3 con colore 3, la quarta colonna larga 2 con colore 4.

#figure(
  image("images/eq_tab.png", width: 50%),
  caption: [Esempio di estrazione dell'istogramma di un'immagine digitale di dimensione 20x20 con 4 livelli di grigio]
)

L’operatore T(r) utilizza le frequenze cumulate per definire i valori s_k
come segue:

#figure(
  image("images/eq_lut.png", width: 50%),
  caption: [Esempio applicazione mappaggio dei livelli di grigio tramite la funzione di trasformazione T(r) per l'equalizzazione dell'istogramma]
)

e applicando la funzione di trasformazione T(r) a tutti i pixel dell'immagine originale, si ottiene l'immagine equalizzata:
#figure(
  image("images/eq_lut2.png", width: 50%),
  caption: [Esempio applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

=== Esempio di equalizzazione dell'istogramma positiva
Di seguito viene mostrato un esempii di equalizzazione dell'istogramma positiva su un'immagine digitale, con il relativo istogramma prima e dopo l'applicazione dell'operatore puntuale di equalizzazione:

#figure(
  image("images/eq_pos_1.png", width: 100%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

#figure(
  image("images/eq_pos_2.png", width: 100%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

#figure(
  image("images/eq_pos_3.png", width: 70%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

#figure(
  image("images/eq_pos_4.png", width: 70%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma per migliorare la visibilità di un'immagine digitale]
)

=== Esempio di equalizzazione dell'istogramma negativa
Di seguito viene mostrato un esempii di equalizzazione dell'istogramma negativa su un'immagine digitale, con il relativo istogramma prima e dopo l'applicazione dell'operatore puntuale di equalizzazione.


In questo caso, l'istogramma dell'immagine equalizzata risulta più uniforme rispetto a quello originale, ma presenta un *picco molto alto verso i toni chiari*. Questo può rendere il rumore più evidente e peggiorare la qualità visiva dell'immagine.

Il risultato dipende dalla *forma dell'istogramma di partenza*. Se sono presenti picchi molto concentrati e distanti tra loro, l'equalizzazione può distribuire i livelli di grigio in modo poco uniforme, enfatizzando alcune zone dell'immagine e causando un aumento del rumore o una perdita di dettagli nelle zone più scure o più chiare.


#figure(
  image("images/eq_neg_1.png", width: 65%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma che peggiora la visibilità di un'immagine digitale]
)


Per questo motivo, l'equalizzazione dell'istogramma *non è sempre adatta*: in presenza di istogrammi con picchi molto marcati può produrre risultati indesiderati, come l'amplificazione del rumore e la perdita di dettagli.


#figure(
  image("images/eq_neg_2.png", width: 50%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma che peggiora la visibilità di un'immagine digitale]
)

Anche immagini che in partenza sono già ben contrastate, possono risultare peggiorate dall'equalizzazione dell'istogramma, in quanto l'operatore cerca di appiattire la distribuzione dei livelli di grigio, portando a una perdita di dettagli e a un aumento del rumore nelle zone più scure o più chiare dell'immagine.

=== Percezione visiva e equalizzazione dell'istogramma

Se prendiamo un'immagine digitale e applichiamo *tre diversi tipi di degradazione*, ottenendo quindi tre immagini separate.

Se applichiamo l'equalizzazione dell'istogramma a ciascuna di esse, possiamo osservare come l'effetto visivo finale dipenda fortemente dalla *percezione visiva* e dalla *distribuzione dei livelli di grigio* nelle immagini degradate in quanto non è detto che gli istrogrammi post equalizzazione siano uguali:

#figure(
  image("images/eq_neutro.png", width: 60%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma su tre immagini degradate, mostrando come la percezione visiva e la distribuzione dei livelli di grigio influenzino il risultato finale]
)

L’equalizzazione non sempre migliora la qualità dell’immagine:
- Non tiene conto delle caratteristiche locali dell’immagine; 
- Per immagini che hanno un istogramma spiccatamente bimodale o basso contrasto si possono creare falsi contorni;
- Può esaltare il rumore e sgranare l’immagine.
- Utile nel confronto fra immagini prese con condizioni di illuminazione diverse.
- E’ possibile generalizzare la trasformazione al fine di ottenere che gli istogrammi risultanti assumano una certa forma (non necessariamente piatta). 

=== Equalizzazione dell'istogramma locale

L’equalizzazione dell’istogramma da buoni risultati quando
– Sia il background che il foreground sono molto chiari o molto scuri, quindi nelle
fotografie sotto-esposte o sovra-esposte.
– Cosa possiamo fare quando l’immagine ha regione con caratteristiche diverse in
termini di esposizione ? 

#figure(
  image("images/eq_sagrada.png", width: 45%),
  caption: [Esempio di istogramma di un'immagine digitale della Sagrada Familia]
)


Il contrasto nella regione dell’edificio è buono, mentre nella regione del cielo non sono ben distinguibili le nuvole. Si noti che il picco situato nella zona “alta” dell’istogramma è dovuto al numero elevato dei pixel situati nella regione del cielo.

Con l’equalizzazione la qualità complessiva dell’immagine peggiora:
#figure(
  image("images/eq_sagrada_2.png", width: 50%),
  caption: [Esempio di istogramma di un'immagine digitale della Sagrada Familia e applicazione dell'operatore puntuale di equalizzazione dell'istogramma che peggiora la visibilità dei dettagli nell'immagine]
)

E’ possibile definire la funzione di trasformazione sulla base di una sotto-regione
dell’immagine. 

L’equalizzazione si può applicare localmente, considerando opportuni
intorni dei pixel.
- Diverse strategie per la scelta degli intorni.
- Se uso finestre non sovrapposte posso creare artefatti.
#figure(
  image("images/eq_pizel.png", width:  60%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma locale su un'immagine digitale, mostrando come la scelta della finestra di intorno influisca sul risultato finale]
)
- Se uso una singola finestra per ogni pixel (7x7 nell’esempio mostrato) ho un costo computazionale molto elevato.
- Non è necessario ricalcolare completamente l’istogramma delle sotto finestre: basta
aggiornarlo.
- Analogo discorso per molte statistiche locali comunemente usate quali media e varianza:

$ p'_r(r_k) = p_r(r_k) + 1/n [b_k - a_k] $

- Applichiamo allora l'equalizazione su ogni sotto-finestra, ottenendo un'immagine finale con un contrasto migliorato in tutte le regioni, senza perdere dettagli nelle zone più scure o più chiare.

#figure(
  image("images/eq_pizel_2.png", width: 60%),
  caption: [Esempio di applicazione dell'operatore puntuale di equalizzazione dell'istogramma locale su un'immagine digitale, mostrando come la scelta della finestra di intorno influisca sul risultato finale]
)

== Miglioramento locale

Come si gestisce un'immagine che presenta parti già ben contrastate e altre parti con basso contrasto?

Prendiamo l'immagine di un filamento in tungsteno:

#figure(
  image("images/m_locale.png", width: 25%),
  caption: [Esempio di applicazione dell'operatore puntuale di miglioramento locale su un'immagine digitale, mostrando come la scelta della finestra di intorno influisca sul risultato finale]
)

Possiamo considerare, per ogni pixel, una *finestra di intorno* $S_{x y}$ e analizzare la distribuzione dei livelli di grigio all'interno della finestra.

Se nella finestra sono presenti contemporaneamente *pixel scuri, pixel chiari e valori intermedi*, significa che localmente è presente una buona variazione di intensità. L'equalizzazione locale permette di adattare la trasformazione al contenuto della finestra, migliorando il *contrasto e la visibilità dei dettagli locali*.

La finestra viene quindi fatta scorrere sull'immagine e la trasformazione viene calcolata in modo *locale*, tenendo conto dei pixel presenti nell'intorno di ciascun pixel.

Per evitare di alterare le regioni già ben contrastate e intervenire solo su quelle scure e a basso contrasto, si utilizzano le *statistiche locali* calcolate all'interno dell'intorno $S_{x y}$:

- *Intensità media locale ($m_{S_{x y}}$)*: misura la luminosità media dell'intorno.
  $ m = sum_(i=0)^(L-1) r_i p(r_i) $

- *Varianza locale ($sigma^2_{S_{x y}}$)*: misura la variazione o contrasto dell'intorno (la deviazione standard $sigma$ ne è la radice quadrata).
  $ sigma^2(r) = \mu_2(r) = sum_(i=0)^(L-1) (r_i - m)^2 p(r_i) $


Per applicare l'amplificazione del contrasto $E$ solo nelle zone d'interesse (ovvero aree scure e a basso contrasto), si definisce una funzione di trasformazione condizionale:

$ g(x, y) = cases(
  E dot f(x, y) &quad "se" m_{S_{x y}} <= k_0 M_G "AND" k_1 D_G <= sigma_{S_{x y}} <= k_2 D_G, 
  f(x, y)   &quad "altrimenti"
) $

Dove:
- $M_G$ è la media globale dell'intera immagine.
- $D_G$ è la deviazione standard globale dell'intera immagine.
- $k_0, k_1, k_2$ sono parametri scalari di soglia (es. $E = 4.0, k_0 = 0.4, k_1 = 0.02, k_2 = 0.4$):

In questo modo:
1. La condizione $m_{S_{x y}} <= k_0 M_G$ individua solo le regioni *scure*.
2. La condizione $k_1 D_G <= sigma_{S_{x y}} <= k_2 D_G$ individua solo le regioni a *basso contrasto*, evitando di toccare le aree con varianza molto alta o nulla.

Calcoliamo 3 immagini 

#figure(
  image("images/m_locale_2.png", width: 60%),
  caption: [Esempio di applicazione dell'operatore puntuale di miglioramento locale su un'immagine digitale, mostrando come la scelta della finestra di intorno influisca sul risultato finale]
)

dove:
- Nella prima immagine sostituiamo ogni pixel con la *media dei pixel dell'intorno* $S_(x y)$. Abbiamo quindi applicato un *filtro di media locale*, che permette di ridurre il rumore e uniformare le variazioni locali dell'immagine.

- Nella seconda immagine sostituiamo ogni pixel con la *deviazione standard dei pixel dell'intorno* $S_(x y)$. Abbiamo quindi applicato un *filtro di deviazione standard locale*, che permette di evidenziare le zone in cui sono presenti variazioni di intensità. Le aree a basso contrasto risultano più scure, mentre le zone con forti variazioni chiaro/scuro, come i *bordi*, risultano più evidenti. Per questo motivo può essere utilizzato anche per mettere in evidenza i contorni degli oggetti: *edge detection*.

- Nella terza immagine sostituiamo ogni pixel con il *prodotto tra la media e la deviazione standard* dei pixel dell'intorno $S_(x y)$. Abbiamo quindi applicato un *filtro di prodotto locale*, che combina l'informazione sulla luminosità media con quella sulla variazione locale. In questo modo permette di evidenziare i dettagli nelle zone scure con maggiore variabilità, evitando di modificare significativamente le zone già ben contrastate.

Se il nostro obbiettivo è quello di migliorare la visibilità dei dettagli nelle zone scure e a basso contrasto, possiamo applicare l'amplificazione del contrasto $E$ solo nelle aree che soddisfano le condizioni sopra descritte. 

Un esempio di costanti corrette secondo il nostro algoritmo di miglioramento locale è il seguente:
- $E = 4.0$
- $k_0 = 0.4$
- $k_1 = 0.02$
- $k_2 = 0.4$

#figure(
  image("images/m_locale_3.png", width: 40%),
  caption: [Esempio di applicazione dell'operatore puntuale di miglioramento locale su un'immagine digitale, mostrando come la scelta della finestra di intorno influisca sul risultato finale]
)

tuttavia va osservato l'effetto di *Halo* sui contorni degli oggetti.

Quando si valuta un'immagine è sempre bene osservare i bordi.

Se dovessimo valutare l'algoritmo, esso presenta troppe costanti scalari, che vanno scelte opportunamente per ogni immagine, e quindi non è un algoritmo completamente automatico. 

Non è facilmente generalizzabile, se dovessimo applicarlo per valutare al posto dello stato di un filo di tungsteno, lo stato di un filo di rame, dovremmo ricalibrare tutte le costanti scalari.

L'algrotimo funzione qundi bene se sappiamo trovare il giusto valore delle costanti e dell’intorno su cui calcolare media e varianza. 

Quando definiamo un metodo dobbiamo sempre chiederci come facciamo a definirne i parametri.

Il DiSCO ha sviluppato un metodo per la scelta automatica dei parametri di un algoritmo di contrast enhancement, basato sulla gamma correction adattiva, e mostra come rispetto al metodo di equalizzazione dell'istrogramma, il metodo automatico sviluppato dal DiSCO sia più efficente:
#figure(
  image("images/eq_vs_gamma_corr_ad.png", width: 60%),
  caption: [Esempio di confronto tra l'operatore puntuale di equalizzazione dell'istogramma e l'operatore puntuale di gamma correction adattiva sviluppato dal DiSCO per migliorare la visibilità di un'immagine digitale]
)
== Algoritmi genetici

Gli algoritmi genetici sono metodi di ottimizzazione ispirati al processo di *selezione naturale*. Una soluzione al problema viene rappresentata come un individuo, mentre i suoi parametri costituiscono i suoi geni. Attraverso generazioni successive, le soluzioni migliori vengono selezionate e combinate per cercare una soluzione ottimale.

Nel caso del *contrast enhancement*, possiamo utilizzare un algoritmo genetico per determinare automaticamente i valori ottimali dei parametri dell'algoritmo di miglioramento del contrasto. Ad esempio, i parametri possono essere i coefficienti di una trasformazione, i limiti dell'intervallo dei livelli di grigio o altri parametri che controllano l'aumento del contrasto.

Per valutare ogni possibile combinazione di parametri si definisce una *funzione di errore* o una *funzione obiettivo*. Ad esempio, possiamo confrontare pixel per pixel l'immagine ottenuta con un'immagine di riferimento utilizzando il *Mean Squared Error (MSE)*:

#align(center,
$ "MSE" = 1/(N) sum_(i=1)^N (I_i - I'_i)^2 $
)

dove $I_i$ è il valore del pixel dell'immagine di riferimento, mentre $I'_i$ è il valore del pixel dell'immagine ottenuta con i parametri considerati.

L'algoritmo genetico modifica progressivamente i parametri e valuta l'errore ottenuto. Le combinazioni che producono un errore minore vengono considerate migliori e hanno maggiore probabilità di essere selezionate nelle generazioni successive.

In questo modo, la scelta dei parametri del contrast enhancement può essere automatizzata: invece di scegliere manualmente i parametri, l'algoritmo cerca la combinazione che minimizza l'errore rispetto al risultato desiderato

== Grid Search e Random Search

Per automatizzare la scelta dei parametri di un algoritmo di *contrast enhancement*, possiamo utilizzare metodi di ricerca come *Grid Search* e *Random Search*.

Per ogni combinazione di parametri applichiamo l'algoritmo all'immagine e calcoliamo una funzione di errore, ad esempio il *Mean Squared Error (MSE)*.

+ *Grid Search*: definiamo a priori un insieme di valori possibili per ogni parametro e proviamo *tutte le combinazioni*. Ad esempio, se $a in {0.5, 1, 1.5}$ e $b in {1, 2, 3}$, vengono provate tutte le 9 combinazioni. La combinazione che produce l'MSE minore viene scelta come soluzione ottimale.

+ *Random Search*: invece di provare sistematicamente tutte le combinazioni, scegliamo *casualmente* un certo numero di combinazioni di parametri e calcoliamo l'MSE per ciascuna. Anche in questo caso viene scelta la combinazione che produce l'errore minore.

La differenza principale è quindi che la *Grid Search* esplora sistematicamente tutto lo spazio dei parametri considerato, mentre la *Random Search* ne esplora casualmente una parte. Entrambi i metodi permettono di *automatizzare*


== Operatori logici
Le operazioni logiche di AND e di OR possono essere utilizzate, in particolare per
l’estrazione dalla immagine di una parte significativa (ROI –Region of Interest) che debba essere successivamente elaborata. 

Questa operazione, detta anche di masking, può essere condotta come mostrano gli
esempi seguenti, ricordando che l’operazione logica è effettuata bit per bit, tra pixel
nella stessa posizione nelle due immagini.

#figure(
  image("images/op_log.png", width: 40%),
  caption: [Esempio di applicazione dell'operatore logico di AND, XOR e di OR per l'estrazione di una regione di interesse (ROI) da un'immagine digitale]
)

Defianiamo l’operazione di estrazione della (ROI –Region of Interest) come:

$ "masking" $

la quale
può essere facilmente implementata mediante operatori logici applicati bit per bit,
tra pixel nella stessa posizione nelle due immagini. 

Per ottenere una certa porzione di immagine, si può utilizzare un’immagine di maschera (mask) che contenga valori binari (0 o 1) per indicare quali pixel dell’immagine originale devono essere mantenuti e quali devono essere eliminati.

Se applichiamo l'AND tra l'immagine originale e la maschera, otteniamo un'immagine in cui solo i pixel corrispondenti ai valori 1 nella maschera vengono mantenuti, mentre gli altri vengono impostati a 0, e come sfondo otteniamo un'immagine nera. In questo modo possiamo isolare la regione di interesse (ROI) dall'immagine originale.

Se applichiamo l'OR tra l'immagine originale e la maschera, otteniamo un'immagine in cui 
i pixel corrispondenti ai valori 1 nella maschera vengono mantenuti, mentre gli altri vengono impostati a 1, e come sfondo otteniamo un'immagine bianca. In questo modo possiamo evidenziare la regione di interesse (ROI) sull'immagine originale.

#figure(
  image("images/lena_or_and.png", width: 50%),
  caption: [Esempio di applicazione dell'operatore logico di AND e di OR per l'estrazione di una regione di interesse (ROI) da un'immagine digitale]
)

#figure(
  image("images/guglia_or_and.png", width: 50%),
  caption: [Esempio di applicazione dell'operatore logico di AND e di OR per l'estrazione di una regione di interesse (ROI) da un'immagine digitale]
)

== Operazioni aritmetiche fra pixel

Supponiamo di avere n  immagini f_1, … , f_n di dimensioni 

$ N times M $

e di avere le 4 operazioni aritmetiche elementari:
- somma
- differenza
- moltiplicazione 
- divisione

fra le immagini che sono definite fra pixel omologhi (ovvero fra pixel e pixel nella stessa posizione)

Sono operazioni puntuali in quanto il risultato nella generica posizione (x,y) dipende
solo dal valore dei pixel nella stessa posizione nelle immagini di input.

=== Slicing

Se effettuiamo un’analisi dei piani di bit di un’immagine digitale, possiamo osservare che i piani di bit più significativi contengono informazioni sulla struttura dell’immagine, mentre quelli via via meno significativi forniscono i dettagli sempre più piccoli:

#figure(
  image("images/slicing_2.png", width: 30%),
  caption: [Esempio di applicazione dell'operatore puntuale di slicing per evidenziare i piani di bit più significativi di un'immagine digitale]
)

=== Miglioramento delle immagini differenze
Possiamo effettuare anche enhancement tramite differenze fra immagini. Ad esempio, possiamo sottrarre un’immagine da un’altra per evidenziare le differenze tra di esse. Questo può essere utile per rilevare cambiamenti o anomalie in una scena:

#figure(
  image("images/diff_contr.png", width: 50%),
  caption: [Esempio di applicazione dell'operatore puntuale di differenza per evidenziare le differenze tra due immagini digitali]
)

Possiamo applicare la differenza tra un immagine e la stessa con slicing a livello di bit per evidenziare le variazioni di luminosità o di colore tra due scatti della stessa scena,
per poi applicare equalizzazione dell'istogramma o altri operatori per migliorare la qualità dell'immagine:
#figure(
  image("images/eq.png", width: 40%),
  caption: [Esempio di applicazione dell'operatore puntuale di differenza tra un'immagine digitale e la stessa con slicing a livello di bit, seguito da equalizzazione dell'istogramma per migliorare la qualità dell'immagine]
)

== Correzzione puntuale dall'illuminazione
Nelle immagini digitali acquisite da sensori ottici, la luminosità dei pixel può essere influenzata da diversi fattori, tra cui:

- L'illuminazione della scena può non essere uniforme.
- L'ottica può attenuare maggiormente la luce in certe zone.
- I sensori possono essere non perfettamente omogenei in sensitività.

Se la degradazione dell'immagine è stabile possiamo procedere come segue.

- $g(i,j)$, immagine ideale (non degradata)
- $e(i,j)$ descrive il cambiamento rispetto al sistema ideale
- $f(i,j)$, immagine degradata.

#v(0.5em)

$ f(i,j) = e(i,j) g(i,j) $

#v(0.5em)

$e(i,j)$ può essere stimata se si acquisisce una immagine costante di cui si conosce la brightness $C$.

#v(0.8em)

$ f_c (i,j) = e(i,j) C quad ==> quad e(i,j) = (f_c (i,j)) / C quad ==> quad g(i,j) = f(i,j) / e(i,j) = f(i,j) C / (f_c (i,j)) $

Questa catena di formule descrive l'operazione di *Flat-Field Correction*, usata per compensare artefatti di illuminazione non uniforme o ombreggiature introdotte dalle lenti (vignettatura):

1. *Modello Teorico del Degrado*:
   L'immagine osservata $f(i,j)$ è modellata come il prodotto pixel per pixel tra l'immagine reale $g(i,j)$ e la mappa di efficienza/degrado del sensore $e(i,j)$.

2. *Passo 1: Stima del degrado $e(i,j)$*:
   Si acquisisce un'immagine di test $f_c(i,j)$ inquadrando una superficie a luminosità uniforme nota $C$ (ad esempio un pannello bianco omogeneo). Poiché l'ingresso è una costante $C$, qualsiasi variazione nell'immagine acquisita $f_c$ è dovuta unicamente al sensore:
   $ e(i,j) = (f_c (i,j)) / C $

3. *Passo 2: Ripristino dell'immagine ideale $g(i,j)$*:
   Isolando $g(i,j)$ dalla formula iniziale si divide l'immagine degradata $f(i,j)$ per la mappa $e(i,j)$. Sostituendo l'espressione di $e(i,j)$ trovata al punto precedente si ottiene la formula di correzione:
   $ g(i,j) = f(i,j) / e(i,j) = f(i,j) dot C / (f_c (i,j)) $

 Se in una zona la lente attenuava la luce ($f_c (i,j) < C$), il fattore di correzione $C / (f_c (i,j))$ sarà maggiore di $1$, amplificando il segnale e riportando il valore al suo valore reale non degradato.

== Miglioramento delle immagini - media

Noi valuteremo solo rumori addittivi, quindi rumori che si sommano al segnale.

Non consideriamo rumori moltiplicativi, come il rumore di speckle, che si manifesta in immagini radar o medicali.

Assumiamo rumore con media zero e posizione aleatoria, quindi il rumore non è costante e non è prevedibile.

Una immagine rumorosa con rumores correlato a media zero può essere scritto come:

$ g(x,y) = f(x,y) + eta (x,y) $

l'obbiettivo è quello di ridurre il rumore mediando N immagini rumorose:

$ {g_i(x,y)}_(i=1,dots,K) = {f(x,y) + eta_i(x,y)}_(i=1,dots,K) $

#figure(
  image("images/rumore_media.png", width: 30%),
  caption: [Esempio di applicazione dell'operatore puntuale di media per ridurre il rumore in un'immagine digitale, mostrando come la media di più immagini rumorose possa migliorare la qualità complessiva dell'immagine]
)

Più una distribuzione statistica è “larga” e più è frequente trovare grandi scarti d_i=x_i-media, sia positivi che negativi. 

Quindi, come la media può essere utilizzata per valutare la posizione tipica dei dati sperimentali, così
la media degli scarti potrebbe essere utilizzata come misura della dispersione dei dati.

Ma poiche’ gli scarti positivi sono compensati da scarti negativi, la media degli scarti, presi con il loro segno, è nulla. 

Si potrebbe ovviare a questo inconveniente considerando la media del modulo degli scarti, ma per comodità si preferisce calcolare la media dei quadrati degli scarti e prendere poi la radice quadrata (positiva). 

Queste due grandezze sono chiamate rispettivamente varianza e deviazione standard (o scarto quadratico medio). I simboli utilizzati in questo testo sono Var e $sigma^2$ per la varianza, e $sigma$  per la deviazione standard:

#figure(
  image("images/rumore_2.png", width: 40%),
  caption: [ Esempio di applicazione dell'operatore puntuale di media per ridurre il rumore in un'immagine digitale, mostrando come la media di più immagini rumorose possa migliorare la qualità complessiva dell'immagine]
)

Dato il modello dell'immagine corrotta da rumore additivo $eta(x, y)$:

$ g(x, y) = f(x, y) + eta(x, y) $

Definiamo la media di $K$ immagini corrotte distinte:

$ bar(g) = 1/K sum_(i=1)^K g_i = 1/K sum_(i=1)^K f_i + 1/K sum_(i=1)^K eta_i $


Il valore atteso della media mostra che l'operazione è non distorta (unbiased):

$ E{bar(g)(x, y)} = f(x, y) $

Calcoliamo la varianza dell'immagine mediata $bar(g)$:

$ sigma_(bar(g))^2 = sigma_(bar(f))^2 + 1/K^2 [sigma_(eta_1)^2 + sigma_(eta_2)^2 + dots + sigma_(eta_K)^2] $


Ipotizzando che il rumore abbia varianza costante $sigma_eta^2$ e sia non correlato:

$ sigma_(bar(g))^2 = K/K^2 sigma_eta^2 = 1/K sigma_eta^2 $

Ne consegue che la deviazione standard dell'immagine mediata si riduce di un fattore $sqrt(K)$:

$ sigma_(bar(g)(x,y)) = 1/sqrt(K) sigma_(eta(x,y)) $

- Il valore massimo di $g$ è sicuramente minore o uguale a $255$.

- Di conseguenza posso normalizzare l'immagine mediata $bar(g)$ nell'intervallo $[0, 255]$.

