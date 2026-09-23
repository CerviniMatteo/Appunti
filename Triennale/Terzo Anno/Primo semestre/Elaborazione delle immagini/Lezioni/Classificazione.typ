#import "@preview/cetz:0.5.2"

= Riconoscimento di immagini

La *classificazione di un'immagine* consiste nell'assegnare l'immagine a una delle *classi predefinite*. Il sistema analizza le caratteristiche dell'immagine e determina la classe che meglio la rappresenta.

Ad esempio, considerando le due classi *gatto* e *cane*, un sistema di classificazione può ricevere un'immagine e stabilire che appartiene alla classe *gatto*. Nel caso del riconoscimento, oltre a identificare l'oggetto come gatto, si può anche determinarne la posizione all'interno dell'immagine.

In generale, il processo di riconoscimento e classificazione può essere suddiviso in diverse fasi:

- *Acquisizione dell'immagine*: l'immagine viene acquisita tramite una fotocamera o un altro dispositivo.
- *Pre-elaborazione*: l'immagine può essere filtrata, normalizzata o modificata per ridurre il rumore e rendere più evidenti le informazioni utili.
- *Estrazione delle caratteristiche*: vengono individuate caratteristiche significative dell'immagine, come forma, contorni, texture, colore o altre proprietà.
- *Classificazione*: le caratteristiche estratte vengono utilizzate da un classificatore per assegnare l'immagine a una delle classi disponibili.
- *Riconoscimento*: il sistema interpreta il risultato della classificazione per identificare gli oggetti presenti nell'immagine.

Lo scopo è definire un sistema per riconoscere automaticamente un oggetto o evento.

#figure(
  image("images/classificazione.png", width: 80%),
  caption: [Schema di classificazione.]
)

Data la descrizione di un oggetto che può appartenere ad una tra N classi possibili, compito del sistema è attribuire l’oggetto ad una classe, utilizzando una base di conoscenza precedentemente costruita.

La classificazione ha il compito di associare ad ogni pattern una classe compresa in un insieme di classi predefinite.

Un termine molto usato al posto di Classificazione è Riconoscimento. 

Molto usata in:
- Applicazioni industriali
- Analisi di immagini biomediche
- Analisi di immagini telerilevate
- Riconoscimento di caratteri ottici (OCR)
- Data mining.
- Identificazione delle impronta digitale
- Identificazione di una sequenza di DNA
- Riconoscimento di segnali vocali

== Definzioni e terminologia

Oggetti simili producono segnali simili:
- Una CLASSE è un insieme di oggetti simili.
- I PATTERN sono l’unione dei segnali che provengono da oggetti simili.
- PATTERN CLASSIFICATION è il processo di identificazione del segnale come originato da una particolare classe di oggetti
- CLASSIFICATORE: è un sistema che dato un oggetto lo classifica rispetto a classi predefinite.
- FEATURE: insieme delle caratteristiche che descrivono un oggetto

E' essenziale dare una descrizione appropriata degli oggetti, fisici o concettuali, in termini di caratteristiche (feature), appartenenti a uno spazio di rappresentazione:
- Specificare uno spazio di interpretazione (lo spazio delle classi)
- Fornire un mapping fra lo spazio di rappresentazione e quello di interpretazione.
- Determinare un operatore (algoritmo) che esegua questomapping, ovvero che esegua la classificazione

== Feature selection

Usare meno feature possibile permette di:
+ Ridurre il numero di esempi del training set.
+ Aumenta la qualità della funzione di riconoscimento

Usare feature che ben discriminino tra classi permette di usare meno feature!

Selezione delle feature (feature selection): abbiamo bisogno di un metodo per scegliere le feature.

Tra tutte le feature calcolabili, scegliere l’insieme minimo discriminante ed affidabile che migliora le prestazioni: abbiamo bisogno di un metodo per valutare le prestazioni! -> i.e errore

Approccio forza bruta:
- M feature (totali), N feature (ridotte), N < M
- testare tutte le possibili combinazioni di N feature per addestrare il classificatore
- Calcolare l’errore per ogni sottoinsieme
- Scegliere quello che porta all’errore più piccolo

Il metodo più efficiente è:
  - Date 2 feature $x$ e $y$; training set di oggetti da M classi, $N_j$ numero di oggetti classe j; $x_(i j)$, $y_(i j)$ valore feature dell'i-esimo oggetto $in$ classe j.
  - Calcolo delle medie (stimati sulla base del training set):
    $ hat(mu)_(x_j) = 1/N_j sum_(i=1)^(N_j) x_(i j) #h(4em) hat(mu)_(y_j) = 1/N_j sum_(i=1)^(N_j) y_(i j) $
  - Calcolo varianze:
    $ hat(sigma)_(x_j) = 1/N_j sum_(i=1)^(N_j) (x_(i j) - hat(mu)_(x_j))^2 #h(4em) hat(sigma)_(y_j) = 1/N_j sum_(i=1)^(N_j) (y_(i j) - hat(mu)_(y_j))^2 $
  - Calcolo correlazione di x e y nella classe j:
    $ hat(sigma)_(x y_j) = (1/N_j sum_(i=1)^(N_j) (x_(i j) - hat(mu)_(x_j)) dot (y_(i j) - hat(mu)_(y_j))) / (hat(sigma)_(x_j) hat(sigma)_(y_j)) $

dove $ -1 <= hat(sigma)_(x y_j) <= 1 $

#pad(left: 2em)[
  #grid(
    columns: (auto, auto),
    column-gutter: 1em,
    row-gutter: 0.5em,
    $ hat(sigma)_(x y_j) approx 0 => $, [feature scorrelate],
    $ hat(sigma)_(x y_j) approx 1 => $, [feature fortemente correlate \ (meglio combinarle o scartarne una)],
    $ hat(sigma)_(x y_j) approx -1 => $, [feature correlate ma inversamente proporzionali \ (meglio combinarle o scartarne una)]
  )
]

Distanza di separazione tra le classi j e k per la feature $x$:

  $ hat(D)_(x_(j k)) = (|hat(mu)_(x_j) - hat(mu)_(x_k)|) / sqrt(hat(sigma)_(x_j)^2 + hat(sigma)_(x_k)^2) $

  e si scegli la feature che produce la distanza più elevata

== Selezione delle feature 

L’onere computazionale della classificazione cambia al variare del numero di feature a disposizione con un andamento che dipende del tipo di classificatore:
- La riduzione delle feature è motivata da due aspetti principali:  
  - Minimizzare il costo realizzativo del sistema di riconoscimento (riducendo il numero di misure da effettuare e, di conseguenza, l’onere computazionale comportato dall’ elaborazione delle misure).
  - Ridurre i problemi di stima delle statistiche delle classi informative dovuti al numero limitato di campioni di training disponibili.
- Si cerca un buon compromesso tra numero di feature ed accuratezza di classificazione. 
- Esistono due approcci principali alla riduzione delle feature:
  - Trasformazione dello spazio delle feature
  - Ordinamento e selezione delle feature in base alla loro capacità di discriminare le diverse classi informative

Con il termine *feature invarianti* si denotano caratteristiche estratte dai pattern che siano costanti (il più possibile) rispetto alle possibili variazioni intra-classe:

#figure(
  image("images/feature_4.png", width: 80%),
  caption: [Feature invarianti: le feature estratte dai pattern sono costanti rispetto alle possibili variazioni intra-classe.]
)

== Feature vs Classificazione

Uno dei maggiori dilemmi in applicazioni di PR è se l’invarianza dei pattern
debba essere gestita a livello di feature (attraverso la scelta e l’estrazione
di feature invarianti) o a livello di classificazione (attraverso la scelta e il
progetto di metodi in grado di sopportare feature non invarianti).

Generalmente se l’invarianza è gestita a livello di feature, la classificazione è molto più veloce; questo può far propendere per tale soluzione nel caso ad esempio di riconoscimento rispetto a un elevato numero di classi (es: identificazione di un individuo su un database di 1 milione di individui).

Spesso la gestione dell’invarianza a livello di feature è più difficile, e i metodi che utilizzano classificatori robusti (e feature non invarianti) forniscono maggiore accuratezza e affidabilità.

== Normalizzazione delle feature

In caso di feature omogenee è opportuna una normalizzazione dimensionale per avere delle metriche di immediata interpretazione:

#figure(
  image("images/norm.png", width: 70%),
  caption: [Confronto tra feature normalizzate e non normalizzate.]
)

Anche se le feature non sono omogenee potrebbe essere opportuna una normalizzazione che renda, ad esempio, le varianze uguali:

#figure(
  image("images/norm_2.png", width: 60%),
  caption: [Confronto tra feature normalizzate e non normalizzate.]
)

#grid(
  columns: (1fr, auto),
  row-gutter: 2em,
  column-gutter: 2em,
  align(horizon)[
    Il valore Z-standard viene calcolato come segue, ove u è la *media* dei campioni di addestramento, e $sigma$ è la *deviazione standard* dei campioni di addestramento e $x_i$ è il valore che si vuole standardizzare.
  ],
  align(horizon)[
    $ Z = (x_i - u) / sigma $
  ],

  align(horizon)[
    Un metodo alternativo alla standardizzazione è la *normalizzazione* (o *Min-Max Scaling*)
  ],
  align(horizon)[
    $ Z = (x - min(x)) / (max(x) - min(x)) $
  ],

  align(horizon)[
    In alcune situazioni, si può preferire mappare i dati su un intervallo [-1,1]
  ],
  align(horizon)[
    $ Z = (x - "media"(x)) / (max(x) - min(x)) $
  ]
)

== Pattern recognition

Ci sono 4 approcci principali per il riconoscimento dei pattern:

+ *Template matching:* costruire uno o più pattern modello (template) e vien e cercato all’interno dell’immagine misurando il grado di “matching” nelle diverse possibili posizioni.

+ *Approccio Statistico:* Ogni pattern è rappresentato da un punto nello spazio multidimensionale.

  Prevede una fase di estrazione delle caratteristiche (feature) che mappa il pattern nel punto e una fase di classificazione che associa il punto a una classe.
  I classificatori utilizzati sono fondati su solide basi statistiche
+ *Approccio Strutturale (sintattico):* I pattern sono codificati in termini di  omponenti primitive e di relazioni che intercorrono tra esse.

  Il confronto avviene confrontando primitive e relazioni.
+ *Reti Neurali:* sono costituite da grafi orientati i cui nodi (neuroni) processano
le informazioni trasmesse da altri neuroni ad essi collegati.

  Consentono di “codificare” complessi mapping non-lineari, che
  vengono solitamente “appresi” da esempi.

== Progetto di applicazioni di classificazione 

Vediamo come si può progettare un sistema di classificazione di immagini.

#figure(
  image("images/pipeline_completa.png", width: 50%),
  caption: [Pipeline completa di un sistema di classificazione di immagini.]
)

=== Acquisizione delle immagini

L’ingresso di un sistema di riconoscimento viene spesso alimentato da uno o più
trasduttori (telecamera, microfono,...).

Le caratteristiche e le limitazioni del trasduttore (banda passante, risoluzione,
distorsione, rapporto segnale/rumore) giocano un ruolo importante nella
progettazione e sulle prestazioni di un sistema di riconoscimento.

=== Pre-elaborazione

In questa fase, i dati acquisiti subiscono alcune operazioni finalizzate a facilitare il processo di riconoscimento (ad esempio, filtraggio, correzioni radiometriche e/o geometriche ecc.).

I pattern vengono eventualmente isolati l’uno dall’altro mediante un processo di segmentazione.

=== Estrazione di Feature

Lo scopo di un estrattore di feature è di trovare misure e/o caratteristiche che
permettano di discriminare al meglio oggetti differenti e che siano (se richiesto
dall’applicazione) insensibili a problemi di traslazione, di rotazione oppure di scala.

=== Classificazione

E' il processo decisionale vero e proprio.

=== Post-elaborazione

Permette di sfruttare i risultati forniti dal/i classificatore/i per migliorare le prestazioni della classificazione usando ad esempio l’informazione contestuale spaziale.

=== Supervisore

Alla luce dei risultati ottenuti, il supervisore decide di apportare una o più modifiche al sistema di riconoscimento in funzione dell’applicazione scelta
(ad es., nuova regolazione dei parametri di acquisizione di una telecamera, cambiamento
dell’insieme delle feature, cambiamento della regola di classificazione);

=== Raccolta dei Dati

Come sapere se è stato raccolto un insieme di campioni di training (per allenare il
classificatore) o di test (per testare il classificatore) sufficientemente
grande e rappresentativo?

Per guidare la scelta delle featureda usare per descrivere un oggetto, occorre evidenziare alcune proprietà che queste dovrebbero soddisfare:
- Assumere valori significativamente diversi per oggetti appartenenti a classi diverse (proprietà di discriminazione);
- Assumere valori simili per oggetti appartenenti alla stessa classe (proprietà di affidabilità);
- Risultare indipendenti l'una dall'altra (proprietà di indipendenza);
- Essere in numero minimo (proprietà di minima cardinalità).
- Essere insensibili al rumore di acquisizione 

=== Selezione del Modello
Il modello scelto per la classificazione può giocare un ruolo fondamentale nelle prestazioni ottenute. 

Maggiore è la complessità dei dati e dell’ applicazione considerata, maggiore deve essere la complessità del classificatore per poter raggiungere risultati
soddisfacenti.

=== Addestramento del Classificatore

L’addestramento consiste nell’utilizzare i campioni di training per determinare i parametri del modello del classificatore.

=== Parametri per la Valutazione di un Classificatore

- Accuratezza: uno dei criteri più utilizzati nella valutazione dei risultati della   classificazione dei campioni di test è l’accuratezza, cioè il numero di campioni correttamente classificati rispetto al numero totale di campioni classificati(in classificazioni binarie). 

  In classificazioni multi classe, l'accuratezza non tiene conto della distribuzione delle classi e può essere fuorviante. In questi casi è più opportuno utilizzare la *matrice di confusione* oppure metriche come la *f1-score* per classe.
- Onere Computazionale: un altro criterio importante è la complessità del sistema di riconoscimento e, quindi, il suo impatto sul tempo di elaborazione. 
 
  Tale impatto può essere più o meno critico a secondo dell’applicazione considerata (applicazione off-line oppure in tempo reale). 

== Classificatore a Minima Distanza

Un classificatore semplice, già utilizzato per la segmentazione e il
clustering, è il classificatore a minima distanza.

In un classificatore a minima distanza, a ciascuna classe $i$ è associata
la media del vettore delle feature, indicata con $m_i$.

Dato un vettore di ingresso $x$, lo si assegna alla classe $j$ per cui la
distanza euclidea dalla media è minima:

#align(center)[
  $j = arg min_i ||x - m_i||$
]

Il metodo funziona correttamente solo se tutte le feature sono discriminanti
e hanno una scala comparabile. È quindi necessario normalizzare le feature,
stimare le medie durante la fase di training e definire una funzione di
distanza.

La partizione dello spazio delle feature che rappresenta le classi è un
diagramma di Voronoi.

#figure(
  image("images/MD.png", width: 70%)
)

#figure(
  image("images/MD_2.png", width: 50%),
  caption: [Partizione dello spazio delle feature con il classificatore a minima distanza.]
)

In questo metodo, si suppone:
  - che i campioni abbiano poca variabilità attorno ad un pattern tipico e rappresentativo della classe;
  - oppure che tutte le classi abbiano lo stesso andamento statistico (stessa matrice di covarianza);

Ciascuna classe verrà modellata nello spazio delle feature tramite il suo vettore medio (statistica di 1° ordine) che giocherà il ruolo del prototipo della classe. 

Non tiene conto della variabilità statistica delle classi

La classificazione di una data osservazione (campione sconosciuto) verrà fatta sulla base della minima distanza tra l'osservazione ed i prototipi delle classi. 

Semplice, onere computazionale basso

Un classificatore basato sulla minima distanza è caratterizzato da frontiere di decisione lineari.

Non efficace per molte applicazioni reali. QUANDO ... le feature ....?

Algortimo di classificazione a minima distanza:

+ Calcolare il baricentro $bold(b)_i$ ($i = 1, 2, ..., C$) di ciascuna delle $C$ classi informative;
+ Per classificare un campione sconosciuto $X=[x_1, x_2, ..., x_N]$ dello spazio delle feature di dimensione $N$, scegliere la classe $omega^*$ che soddisfa la seguente condizione:
  
  $ omega^* = op("argmin")_(i=1,2,...,C) d(X, bold(b)_i) $
  
  dove $d(.)$ rappresenta un'opportuna funzione di distanza.

== Metodo del Parallelepipedo

Al contrario del metodo della minima distanza, il metodo del parallelepipedo ("Box Classifier") tiene conto, anche se in modo molto primitivo, della statistica di secondo ordine delle classi.

Questo metodo modella ciascuna classe nello spazio delle feature con una densità di probabilità uniforme contenuta in un rettangolo multidimensionale:
  - centrato nel suo baricentro;
  - di dimensioni espresse in funzione delle deviazioni standard della classe lungo ciascuna direzione delle feature;

In pratica, i rettangoli multidimensionali possono essere visti come le regioni di decisione associate alle classi.


Una data osservazione verrà assegnata ad una classe se appartiene alla sua regione di decisione. 

Semplice, onere computazionale basso.

Algoritmo:

+ Calcolare il baricentro $bold(b)_i$ ($i = 1,..., C$) di ciascuna delle $C$ classi informative;
+ Calcolare la deviazione standard $sigma_(i j)$ di ciascuna delle classi $omega_i$ ($i = 1,..., C$) lungo ciascuna delle feature $x_j$ ($j = 1,..., N$);
+ Per classificare un campione sconosciuto $X=[x_1, x_2, ..., x_N]$ dello spazio delle feature di dimensione $N$, scegliere la classe $omega_k$ che soddisfa la seguente condizione:
  
  $ b_(k j) - alpha . sigma_(k j) <= x_j <= b_(k j) + alpha . sigma_(k j) , quad forall j=1,..., N $

Alpha e' il fattore di ingrandimento. Se si verifica il caso in cui l'osservazione non appartiene a nessuna regione di decisione (rettangolo), allora essa non verrà etichettata. 

Il fattore a viene spesso scelto in modo da minimizzare il numero di osservazioni rimaste non classificate. Al limite, si può utilizzare il massimo valore del fattore d'ingrandimento al di sopra del quale almeno due regioni iniziano a sovrapporsi.

#figure(
  image("images/PP.png", width: 50%),
  caption: [Classificazione di un campione sconosciuto con il metodo del parallelepipedo.]
)

Questo metodo permette di avere delle classi di rigetto, ovvero delle osservazioni che non appartengono a nessuna classe.

== Classificatore Nearest Neighbour

Data una metrica $d(.)$ nello spazio multidimensionale (es. distanza euclidea), il classificatore *nearest-neighbour* (letteralmente "il più vicino tra i vicini") assegna un pattern $x$ alla stessa classe dell'elemento $x'$ ad esso più vicino nel training set.

La regola NN produce una tassellazione di Voronoi: ogni elemento $x_i$ del TS determina un tassello, all'interno del quale i pattern saranno assegnati alla stessa classe di $x_i$.

Basta che un solo elemento del training set non sia molto "affidabile" (*outlier*) affinché tutti i pattern nelle sue vicinanze siano etichettati non correttamente.

Un modo generalmente più robusto, che può essere visto come estensione della regola NN (in questo caso detta *1-NN*), è il cosiddetto classificatore *k-nearest-neighbour* (*k-NN*). La regola *k-NN* determina i $k$ elementi più vicini al pattern $x$ da classificare; ogni pattern tra i $k$ vicini "vota" per la classe cui esso stesso appartiene. Il pattern $x$ viene assegnato alla classe che ha ottenuto il maggior numero di voti. Nell'esempio, il classificatore *5-NN* assegna $x$ alla classe "nera", in quanto quest'ultima ha ricevuto 3 voti su 5.

#align(center)[
#cetz.canvas({
import cetz.draw: *

// Assi
line((0,0), (6,0), mark: (end: ">"))
line((0,0), (0,5), mark: (end: ">"))

content((6.2, 0), $X_1$)
content((0, 5.2), $X_2$)

// Disegno i punti sparsi neri e rossi
let black_pts = ((0.5, 4), (1, 1.5), (1.5, 2.5), (1.2, 4.5), (2, 3.5), (2.5, 1), (3, 4.5), (3.5, 3), (4, 1.5), (4.5, 2.5), (5, 4), (1.8, 2.2), (3.2, 3.8), (1.4, 3.4))

let red_pts = ((0.8, 3.5), (1.2, 2.5), (1.8, 1.2), (2.5, 4.5), (3.2, 1.5), (3.8, 4), (4.2, 2), (4.8, 3.5), (0.5, 2), (1.5, 3.8), (2.2, 1.8), (3.5, 2.2))

for p in black_pts { circle(p, radius: 0.05, fill: black) }
for p in red_pts { circle(p, radius: 0.05, fill: red) }

// Punto centrale x e cerchio delimitante per il k-NN
content((2.8, 2.8), $bold(x)$)
circle((2.8, 2.6), radius: 0.8, stroke: black)

// Punti all'interno del cerchio (3 neri e 2 rossi, simulando 5-NN)
circle((2.6, 2.8), radius: 0.05, fill: black)
circle((3.0, 2.9), radius: 0.05, fill: black)
circle((2.9, 2.3), radius: 0.05, fill: black)
circle((2.4, 2.5), radius: 0.05, fill: red)
circle((3.2, 2.4), radius: 0.05, fill: red)

})
]

È preferibile scegliere $k$ dispari per evitare "pareggi" nel caso di due classi. Per questo metodo è quindi necessario memorizzare tutti i campioni di training.

Per la scelta del valore del parametro $k$, non esiste un metodo teorico per stimarlo. Questo valore dipende molto da come sono distribuite e sovrapposte le classi nello spazio delle feature. Una scelta indicativa può essere $k = sqrt(T)$, dove $T$ è il numero di campioni del training set.

Il comportamento di un classificatore è strettamente legato alla metrica (funzione distanza) adottata.

La distanza euclidea, che rappresenta il caso $L_2$ nella definizione delle metriche di Minkowski, è sicuramente la metrica più spesso utilizzata.

Nella pratica, prima di adottare semplicemente la distanza euclidea, è bene valutare lo spazio di variazione delle componenti (o feature) e la presenza di eventuali forti correlazioni tra le stesse.

Supponiamo, ad esempio, di voler classificare le persone sulla base dell'altezza e della lunghezza del piede. Ogni pattern $x$ (bidimensionale) risulta costituito da due feature ($x_1$ = altezza, $x_2$ = lunghezza del piede). Lo spazio di variazione dell'altezza $(210 - 140 = 70 " cm")$ risulta molto maggiore di quello della lunghezza del piede $(40 - 20 = 20 " cm")$.

#align(center)[
#cetz.canvas({
import cetz.draw: *

// Assi
line((0,0), (6,0), mark: (end: ">"))
line((0,0), (0,4), mark: (end: ">"))

content((6.2, 0), $X_1$)
content((0, 4.2), $X_2$)

// Linee tratteggiate e annotazioni (limiti dello spazio di variazione)
line((1, 0), (1, 1), stroke: (dash: "dashed", paint: gray))
line((0, 1), (1, 1), stroke: (dash: "dashed", paint: gray))

content((1, -0.3), text(fill: red, size: 8pt)[140 cm])
content((-0.6, 1), text(fill: red, size: 8pt)[20 cm])

line((5, 0), (5, 3), stroke: (dash: "dashed", paint: gray))
line((0, 3), (5, 3), stroke: (dash: "dashed", paint: gray))

content((5, -0.3), text(fill: red, size: 8pt)[210 cm])
content((-0.6, 3), text(fill: red, size: 8pt)[40 cm])

// Disegno di una forma oblunga per rappresentare la varianza correlata
line(
  (1, 1),
  (3, 2.5),
  (5, 3),
  (3, 1.5),
  close: true,
  fill: rgb("cce5ff").transparentize(20%),
  stroke: rgb("99ccff")
)

})
]

Pertanto, se la similarità tra pattern venisse misurata con la semplice distanza euclidea, la componente altezza "peserebbe" molto di più della componente lunghezza del piede.

Per evitare i problemi legati ai diversi spazi di variazione delle feature, ogni feature $i$-esima dovrebbe essere normalizzata per il relativo spazio di variazione $v_i$. Gli spazi di variazione $v_i$, con $i = 1, ..., d$, possono essere derivati dal Training Set come differenza tra il massimo e il minimo valore per la feature $i$-esima, o meglio, come massimo meno minimo dopo aver rimosso il 2--5% dei valori più alti e più bassi, così da escludere gli outlier.

Volendo, è anche possibile esplicitare pesi $p_i$ diversi per le diverse feature.

I pesi $p_i$, con $i = 1, ..., d$ (anch'essi derivati dal Training Set), possono essere scelti proporzionalmente al potere discriminante delle feature, calcolabile ad esempio come rapporto:

#align(center)[
#rect(stroke: red.darken(20%), inset: 1em)[
$p_i = ("variabilità-interclasse"_i) / ("variabilità-intraclasse"_i)$
]
]

Per *variabilità intraclasse* si intende la variabilità della feature $i$-esima nell'ambito di ciascuna classe e può essere calcolata come media degli scarti quadratici dei valori di $x_i$ all'interno di ciascuna classe.

Per *variabilità interclasse* si intende invece la variabilità della feature $i$-esima tra classi diverse. Può essere calcolata, ad esempio, come scarto quadratico tra le medie delle diverse classi.

La metrica di Minkowski può quindi essere modificata introducendo sia la normalizzazione per gli spazi di variazione $v_i$ sia i pesi $p_i$:

#align(center)[
#grid(
columns: (auto, auto, auto),
align: horizon,
column-gutter: 1em,

rect(stroke: red.darken(20%), inset: 1em)[
  $L_k(bold(a), bold(b)) = (sum_(i=1)^d |a_i - b_i|^k)^(1/k)$
],

text(fill: red, size: 2em)[$arrow.r$],

rect(stroke: red.darken(20%), inset: 1em)[
  $L_k(bold(a), bold(b)) =
  (sum_(i=1)^d (p_i dot (|a_i - b_i|) / v_i)^k)^(1/k)$
]

)
]

Il classificatore *k-NN* è semplice e non ha bisogno di una fase di addestramento esplicita; è applicabile a qualsiasi tipo di distribuzione statistica e può raggiungere un'accuratezza elevata, se $k$ è scelto in modo appropriato.

Tuttavia, presenta un onere computazionale elevato durante la fase di classificazione: per ogni pattern da classificare è necessario ricercare i $k$ campioni più vicini nel training set. Spesso si ricorre quindi a tecniche di partizione dello spazio, ad esempio il *k-d tree*, per accelerare la ricerca dei $k$ punti vicini.

== Binarizzazione mediante la classificazione

I colori di interesse possono essere racchiusi da cubi (ipercubo) di larghezza W e centrati a (a1, a2, ..., an).

I colori di interesse possono essere racchiusi da sfere (iperspere) di raggio R0 e centrati a (a1, a2, ..., an).

#align(center)[
  #image("images/fragole.png", width: 80%)
]

Come posso definire il centroide (colore atteso) e il suo intorno?

Il colore atteso $mu$, viene tipicamente stimato a partire da una (o più) immagini di training. Interpretando quindi il colore di un pixel dell'oggetto come una variabile aleatoria a tre dimensioni, il colore atteso è ottenuto stimandone il valor medio a partire dai training sample disponibili.

#align(center)[
  #image("images/cubi.png", width: 60%)
]

Denotando quindi il colore di un pixel come: I(p) la segmentazione di un'immagine può essere ottenuta calcolando per ogni pixel la distanza (e.g. euclidea) rispetto al colore atteso ($mu$) dell'oggetto di interesse e marcando come #text(fill: red)[sfondo] i pixel per i quali tale distanza è inferiore ad una soglia (#text(fill: red)[intorno]):

$ forall p in bold("I"): cases(
  d(bold("I")(p), mu) <= T arrow.r O(p) = F,
  d(bold("I")(p), mu) > T arrow.r O(p) = B
) $

$ d(bold("I")(p), mu) = ((I_r (p) - mu_r)^2 + (I_g (p) - mu_g)^2 + (I_b (p) - mu_b)^2)^(1/2) $

Data un'immagine a colori RGB I = (IR, IG, IB) con una sottoregione Rk, possiamo calcolare la media locale e la varianza per ogni canale di colore come

$ mu_k (I, u, v) = mat(mu_k (I_R, u, v); mu_k (I_G, u, v); mu_k (I_B, u, v)) , quad sigma_k^2 (I, u, v) = mat(sigma_k^2 (I_R, u, v); sigma_k^2 (I_G, u, v); sigma_k^2 (I_B, u, v)) $

La varianza complessiva $sigma_("2k")$ può essere definita in modi diversi, ad esempio, come la somma delle varianze nei singoli canali di colore, cioè

$ sigma_{k,"RGB"}^2 (I, u, v) = sigma_k^2 (I_R, u, v) + sigma_k^2 (I_G, u, v) + sigma_k^2 (I_B, u, v). $

In alternativa si potrebbe definire la varianza di colore combinata come la norma della matrice di covarianza del colore 3x3 per la sottoregione Rk,

$ Sigma_k (I, u, v) = mat(
  sigma_{k,"RR"}, sigma_{k,"RG"}, sigma_{k,"RB"};
  sigma_{k,"GR"}, sigma_{k,"GG"}, sigma_{k,"GB"};
  sigma_{k,"BR"}, sigma_{k,"BG"}, sigma_{k,"BB"}
) $

$ "with" quad sigma_{k,p q} = 1 / |R_k| sum_((i,j) in R_k) [I_p (u+i, v+j) - mu_k (I_p, u, v)] dot [I_q (u+i, v+j) - mu_k (I_q, u, v)], $

$ sigma_{k,"RGB"}^2 = ||Sigma_k (I, u, v)||_2^2 = sum_(p,q in {"R","G","B"}) (sigma_{k,p q})^2 $

Come posso trovare il miglior valore per W o R? Le formule matematiche per le trasformazioni di "color-slicing" (rilevamento dei colori all'interno del cubo o della sfera) sono definite come segue:

$ s_i = cases(
  0.5 & "if" [|r_j - a_j| > W/2]_("any" 1 <= j <= n),
  r_i & "otherwise"
), quad i = 1, 2, ..., n. $

$ s_i = cases(
  0.5 & "if" sum_(j=1)^n (r_j - a_j)^2 > R_0^2,
  r_i & "otherwise"
), quad i = 1, 2, ..., n. $


== Valutazione quantitativa e classificazione

Non si può fare valutazione quantitativa senza dati!

La valutazione quantitativa fornisce risultati numerici, ricavati dal confronto tra i risultati della classificazione fornita ed un sottoinsieme della realtà che prende il nome di INSIEME DI VERIFICA (test set). 

Le questioni principali da affrontare prima di intraprendere una valutazione quantitativa sono la scelta dell'insieme di verifica e la dimensione dell'insieme stesso. Training e test set non dovrebbero mai sovrapporsi, neanche parzialmente, con l'insieme di addestramento, altrimenti si falserebbero le accuratezze in senso ottimistico.

La dimensione del campione utilizzato deve essere sufficientemente grande da risultare statisticamente rappresentativo. Spesso si effettua un unico campionamento per poi distribuire casualmente i campioni tra i due insiemi.

Come si valuta la classificazione in pratica? Prendiamo ad esempio una classificazione binaria come uno "skin detector", che divide i pixel in 2 classi: "skin" e "no skin". Si definiscono i True positive (TP) come il numero di pixel correttamente assegnati alla classe di skin. I False positive (FP) sono il numero di pixel non-skin assegnati in maniera errata alla classe skin, mentre i False negative (FN) indicano il numero di pixel skin assegnati in maniera errata alla classe non-skin.

Per valutare un classificatore si usano metriche specifiche:

$ "Recall" = (T P) / (T P + F N) $

$ "Precision" = (T P) / (T P + F P) $

In genere al crescere della precisione diminuisce la recall e viceversa. Se al sistema è concesso di rigettare pattern (ovvero di non classificarli o di riconoscerli in caso di elevata incertezza), è necessario misurare le prestazioni e gli errori di classificazione in funzione della percentuale di reiezione concessa.

Quando si utilizzano più modelli, si ricorre alla combinazione dei classificatori tramite i metodi di voto (Voting methods):

1. Sum rule: $ C_"sum" = union_(i=1)^N C_i $
2. Unanimity: $ C_"product" = inter(i=1)^N C_i $
3. Majority: $ C_"majority" = { sum_(i=1)^N C_i >= N/2 } $


== Valutazione di un classificatore a n classi e Matrice di Confusione

Consideriamo ora una classificazione in cui ogni caso è assegnato a una fra k classi predefinite. Dal punto di vista conoscitivo la misura ovvia per una classificazione è la percentuale di casi ben classificati, oppure, vista al contrario, la percentuale di errori di classificazione. Se le classi sono due, possiamo chiamarle Positivi e Negativi e ragionare in termini di costo dei falsi positivi e dei falsi negativi.

Lo strumento principale per questa valutazione è la matrice di confusione. Sulla diagonale principale si trovano gli elementi correttamente classificati. Gli elementi fuori diagonale rappresentano errori di classificazione. Si parla di errore di omissione (omission error) quando un pixel appartenente alla classe considerata non vi è inserito, e di errore di inclusione (commission error) quando un pixel è assegnato alla classe considerata pur non appartenendovi.

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    align: center + horizon,
    stroke: 0.5pt,
    [], [], table.cell(colspan: 3)[*Classi di realtà a terra*],
    [], [], [*Acqua*], [*Vegetazione*], [*Urbano*],
    table.cell(rowspan: 3)[*Classi\ assegnate*], [*Acqua*], [1345], [73], [84],
    [*Vegetazione*], [62], [2315], [37],
    [*Urbano*], [123], [49], [678]
  )
]

L'accuratezza totale dà una misura complessiva di quanto la classificazione è stata ben fatta, ma non distingue tra gli errori commessi nelle diverse classi, che sono trattate tutte allo stesso modo. A volte però si è specificamente interessati ad una classe in particolare, perciò sarebbe opportuno definire indici di accuratezza legati ad una specifica classe. Ad esempio, il destinatario della mappa di classificazione potrebbe essere interessato a sapere quanto si può fidare del fatto che un pixel assegnato alla classe vegetazione sia effettivamente appartenente a quella classe.

L'accuratezza per l'utente è definita come il rapporto tra il numero di pixel correttamente classificati nella classe considerata ed il numero di pixel assegnati in totale a quella classe. 

Analogamente si può definire l'accuratezza per il produttore, che misura quanto dell'insieme di verifica pertinente ad una determinata classe è stato effettivamente assegnato a quella classe.

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto, auto, auto),
    align: center + horizon,
    stroke: 0.5pt,
    [], [], table.cell(colspan: 5)[*Riferimento*],
    [], [], [*veget.*], [*urb.*], [*acqua*], [*suolo*], [*totale*],
    table.cell(rowspan: 5)[*Classificazione*], [*veget.*], text(fill: red)[50], [0], [1], [3], text(fill: blue)[54],
    [*urb.*], [8], [60], [9], [0], [77],
    [*acqua*], [6], [0], [71], [0], [77],
    [*suolo*], [0], [0], [1], [60], [61],
    [*totale*], text(fill: teal)[64], [60], [82], [63], [269]
  )
]

Prendendo come esempio la classe "vegetazione" (alberi) dalla matrice soprastante: l'accuratezza per l'utente si calcola come i pixel corretti fratto il totale dei pixel così classificati (50 / 54 = 92,6%). L'accuratezza del produttore si calcola invece come i pixel corretti fratto il totale dei pixel di riferimento in quella classe (50 / 64 = 78,125%).

Altri modi, sostanzialmente analoghi, di valutare la "bontà" della classificazione distinguendo tra classi è quella dei cosiddetti tassi di errore. Il tasso d'errore di omissione per gli alberi è calcolato come 14 / 64 = 21,875%, mentre il tasso d'errore di inclusione è 4 / 54 = 7,4%.

Il fatto che i pixel classificati correttamente si trovino tutti e soli sulla diagonale principale suggerisce un modo univoco per valutare la bontà complessiva del sistema. Si può infatti definire la cosiddetta accuratezza totale (overall accuracy) come il rapporto fra il numero totale di pixel correttamente classificati, calcolabile attraverso la somma ($Sigma$) dei contenuti degli elementi sulla diagonale principale (ovvero la traccia della matrice), ed il numero totale di pixel considerati nell'insieme di verifica.