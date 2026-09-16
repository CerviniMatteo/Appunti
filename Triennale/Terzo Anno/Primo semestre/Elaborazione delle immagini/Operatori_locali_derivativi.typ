
#let profilo(d) = align(center, image(
  bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='-2 -20 64 40'>
    <path d='" + d + "' fill='none' stroke='black' stroke-width='1.5'/>
  </svg>"),
  format: "svg",
  width: 20%,
))

= Operatori locali derivativi

Gli operatori locali derivativi sono utilizzati per l'estrazione dei contorni e la rilevazione dei bordi nelle immagini. Questi operatori calcolano le derivate spaziali dell'immagine, evidenziando le variazioni di intensità che corrispondono ai bordi degli oggetti presenti nell'immagine.

== Bande di Mach

L'intensità percepita non dipende solo dal valore assoluto dell'intensità luminosa, ma anche dalle intensità presenti nelle regioni vicine.

Le *bande di Mach* sono bande con intensità uniforme. Tuttavia, in corrispondenza del confine tra due bande, la regione più scura appare ancora più scura vicino al bordo, mentre la regione più chiara appare ancora più chiara.

#figure(
image("images/bande_mach.png", width: 20%),
caption: [Bande di Mach in un'immagine.]
)

Bande con livelli di grigio costanti vengono quindi percepite come non uniformi. Questo fenomeno, chiamato *effetto Mach*, mostra che il sistema visivo è più sensibile alle *variazioni locali di intensità* che ai valori assoluti.

Il sistema visivo, infatti, confronta l'intensità di una regione con quella delle regioni circostanti, enfatizzando le variazioni di intensità e producendo la percezione di bordi e contorni anche quando non esiste una reale variazione all'interno della banda.

== Sharpening mediante filtri spaziali 

Se un immagine presenta rumore sale e pepe, l'applicazione di un filtro gaussiano o di smoothing può ridurre il rumore, ma può anche sfocare i bordi. In questi casi, gli operatori locali derivativi possono essere utilizzati per rilevare i bordi e preservare i dettagli dell'immagine. Viene quindi poi applicato un filtro di sharpening per migliorare la nitidezza dei bordi:

#figure(
image("images/sharp_smooth.png", width: 20%),
caption: [Confronto tra l'applicazione di un filtro di smoothing e un filtro di sharpening su un'immagine.]
)

Complementari ai filtri di smoothing, i filtri di *sharpening* sono utilizzati per aumentare il contrasto locale dell’immagine, in modo da arricchire i dettagli fini ed evidenziare i contorni degli oggetti.

Possono provocare l’aumento del rumore presente nell’immagine. 

I contorni sono cambiamenti significativi di intensità locale all’interno di un’immagine. 

Tipicamente si verificano in prossimità dei bordi degli oggetti, dove l’intensità dell’immagine cambia bruscamente.

Gli edge trovati non corrispondono nmecessariamente a contorni reali, ma possono essere dovuti a rumore o texture.

#figure(
image("images/edge.png", width: 80%),
caption: [Esempio di edge trovati in un'immagine.]
)

== Metodi base per l'individuazione dei bordi:
I metodi per l’individuazione dei bordi si basano sull’analisi delle *variazioni locali di intensità*.

Per individuare i bordi, sfruttiamo le nozioni di *derivata prima e seconda*.

La derivata prima permette di individuare le variazioni di intensità osservando la *pendenza della retta tangente* al profilo dell'intensità.

La derivata seconda permette invece di individuare i *cambiamenti di pendenza* della retta tangente, evidenziando in particolare le zone in cui la variazione di intensità raggiunge un massimo o un minimo.


#figure(
image("images/derivate.png", width: 60%),
caption: [Esempio di derivate prima e seconda di un segnale.]
)

Consideriamo il profilo di intensità $f(x)$ lungo una direzione dell'immagine:

#profilo("M 0 10 L 16 10 C 26 10, 34 -10, 44 -10 L 60 -10")

In corrispondenza del bordo, l'intensità varia rapidamente. Per evidenziare
questa variazione possiamo utilizzare la *derivata prima*.

La derivata prima misura la *pendenza* del profilo di intensità:

#profilo("M 0 0 L 12 0 C 22 0, 24 -18, 30 -18 C 36 -18, 38 0, 48 0 L 60 0")

In forma discreta, la derivata prima può essere approssimata come:

$ (partial f)/(partial x) approx f(x + 1) - f(x) $

Il valore della derivata prima assume quindi valori elevati dove l'intensità
cambia rapidamente. Queste zone corrispondono ai possibili *bordi dell'immagine*.

Possiamo inoltre considerare la *derivata seconda*, che misura la variazione
della pendenza della derivata prima:

#profilo("M 0 0 L 12 0 C 20 -22, 22 -22, 30 0 C 38 22, 40 22, 48 0 L 60 0")

In forma discreta:

$ (partial^2 f)/(partial x^2) approx f(x + 1) + f(x - 1) - 2 f(x) $

La derivata seconda permette quindi di individuare i *cambiamenti di pendenza*
del profilo. In particolare, in corrispondenza di un bordo, presenta un
cambiamento di segno.

Invertendo il segno della derivata seconda otteniamo:

#profilo("M 0 0 L 12 0 C 20 22, 22 22, 30 0 C 38 -22, 40 -22, 48 0 L 60 0")

Questa operazione permette di evidenziare la variazione di intensità nella
direzione opposta.

Possiamo infine combinare il profilo originale con la derivata seconda:

#profilo("M 0 10 L 12 10 C 19 10, 20 16, 24 16 C 27 16, 28 0, 30 0 C 32 0, 33 -16, 36 -16 C 40 -16, 41 -10, 48 -10 L 60 -10")

Questo comportamento è alla base dell'*effetto Mach*: in prossimità di una
variazione di intensità, il sistema visivo tende a enfatizzare il contrasto
locale, facendo apparire la zona chiara ancora più chiara e quella scura ancora
più scura.

Nel caso bidimensionale, possiamo applicare lo stesso principio lungo entrambe
le direzioni dell'immagine. La derivata seconda rispetto a $x$ può essere
approssimata mediante:

$ (partial^2 f(x,y))/(partial x^2) approx f(x + 1, y) - 2 f(x,y) + f(x - 1, y) $

In modo analogo si può calcolare la derivata seconda rispetto a $y$. La
combinazione delle due derivate seconde porta al *Laplaciano* dell'immagine:

$ nabla^2 f(x,y) = (partial^2 f)/(partial x^2) + (partial^2 f)/(partial y^2) $

Il Laplaciano permette quindi di individuare le variazioni rapide di intensità
in un'immagine e viene utilizzato nei metodi di *rilevamento dei bordi*.

=== Derivata prima e tipologie di bordi

Possiamo tracciare una linea orizzontale sull'immagine e rappresentare con una successione di valori l'andamento deiv valori di grigio, 

#figure(
image("images/andamento_edge.png", width: 80%),
caption: [Andamento del Laplaciano lungo una linea orizzontale dell'immagine, evidenziando i bordi.]
)

calcoliamo dopo derivata priam e il Laplaciano lungo questa linea. 

In corrispondenza dei bordi, il Laplaciano presenta un cambiamento di segno:
#figure(
image("images/derivate_bordi.png", width: 80%),
caption: [Andamento della derivata prima e del Laplaciano lungo una linea orizzontale dell'immagine, evidenziando i bordi.]
)

La derivata prima permette di analizzare le *variazioni locali di intensità* e quindi di individuare la presenza di bordi nell'immagine.

L'andamento della derivata prima dipende dal tipo di variazione presente nel profilo di intensità:

- Nel *livello piatto*, l'intensità rimane costante. Non ci sono quindi variazioni tra pixel adiacenti e la derivata prima assume valore prossimo a zero.

- Nella *rampa*, l'intensità varia gradualmente lungo più pixel. La derivata prima assume quindi valori diversi da zero per un intervallo più ampio. Se la rampa è crescente, la derivata è positiva; se è decrescente, è negativa. La variazione dell'intensità è quindi distribuita su più pixel e non concentrata in un singolo punto.

Mette in evidenza l'inizio e la fine della rampa, dove la variazione di intensità è più marcata.

- Nel *punto isolato*, l'intensità presenta una variazione molto brusca e localizzata. La derivata prima assume quindi un valore elevato in corrispondenza della salita e un valore di segno opposto in corrispondenza della discesa. Si osservano quindi due picchi ravvicinati.

  Il punto isoltato è messo in evidenza dalla derivata seconda, che è molto aggressiva, produce molta più differenza di segnale.

- Nel *bordo*, l'intensità passa bruscamente da un livello a un altro. La derivata prima presenta quindi un unico picco, positivo o negativo a seconda che il bordo sia crescente o decrescente. Per questo motivo, i massimi della derivata prima possono essere utilizzati per individuare la posizione dei bordi.

  Qui la derivata seconda ha valore duplice, positivo prima del bordo e negativo dopo il bordo, quindi il massimo della derivata seconda corrisponde al punto di massima variazione di intensità.

In generale, quindi, una variazione di intensità più brusca produce una risposta più elevata della derivata prima, mentre una variazione più graduale produce una risposta distribuita su più pixel.


La derivata prima è diversa da 0 lungo tutta la rampa, mentre la derivata seconda è diversa
da 0 solo all’inizio e alla fine della rampa. Poiché i contorni nelle immagini digitali sono
generalmente rampe, si può concludere che la derivata prima produce edge piuttosto
spessi, mentre la derivata seconda dà luogo a edge più sottili ma “doppi”.

In corrispondenza di punti isolati, la risposta della derivata seconda è più intensa dato il carattere più aggressivo della derivata seconda rispetto alla derivata prima nella
evidenziare le brusche variazioni dei livelli di grigio. Quindi la derivata seconda è in grado di accentuare i dettagli fini (linee sottili e il rumore) più della derivata prima.

Laplaciano: risposta positiva quando la rampa inizia, negativa quando la rampa termina

== Operatore Laplaciano

Il laplaciano in coordinate cartesiane è definito come la somma delle derivate
parziali seconde non miste rispetto alle coordinate.

L'operatore di Laplace può operare da due fino ad n dimensioni e può essere applicato sia a campi scalari, sia a
campi vettoriali.
La sua risposta e’ indipendente dalla direzione della discontinuità nell’immagine
(operatore isotropo).

L’implementazione del laplaciano per immagini digitali si realizza utilizzando le
implementazioni delle derivate seconde con delle maschere (approccio simile al filtraggio):

Per la derivata seconda rispetto a $x$:

$ (partial^2 f)/(partial x^2)
approx [f(x+1,y) - f(x,y)] - [f(x,y) - f(x-1,y)] $

$ (partial^2 f)/(partial x^2)
approx f(x+1,y) - 2f(x,y) + f(x-1,y) $

Analogamente, per la derivata seconda rispetto a $y$:

$ (partial^2 f)/(partial y^2)
approx [f(x,y+1) - f(x,y)] - [f(x,y) - f(x,y-1)] $

$ (partial^2 f)/(partial y^2)
approx f(x,y+1) - 2f(x,y) + f(x,y-1) $

Sostituendo le due espressioni nel Laplaciano:

$ nabla^2 f(x,y)
approx f(x+1,y) - 2f(x,y) + f(x-1,y)

f(x,y+1) - 2f(x,y) + f(x,y-1) $

Infine, raccogliendo i termini:

$ nabla^2 f(x,y)
approx [ f(x+1,y) + f(x-1,y)

f(x,y+1) + f(x,y-1) ] - 4f(x,y) $

La derivata prima in punto è: il gradiente dei livelli di luminosità di f(x,y)

Il Laplaciano in un punto è: la somma delle derivate seconde rispetto a x e y.


// Definisco una piccola funzione per disegnare facilmente i kernel come tabelle
#let kernel(..cells) = table(
  columns: (30pt, 30pt, 30pt),
  rows: (30pt, 30pt, 30pt),
  align: center + horizon,
  ..cells
)


Le matrici riprodotte sotto mostrano le quattro maschere (o *kernel*) $3 times 3$ più comuni utilizzate nell'elaborazione delle immagini per calcolare il *Laplaciano discreto*. Si tratta dell'applicazione pratica, tramite l'operazione di *convoluzione*, delle derivate seconde.
// Griglia centrale per esporre le 4 matrici
#align(center)[
  #grid(
    columns: 2,
    gutter: 20pt,
    
    // Riga in alto
    kernel(
      [0], [1], [0],
      [1], [$-4$], [1],
      [0], [1], [0]
    ),
    kernel(
      [1], [1], [1],
      [1], [$-8$], [1],
      [1], [1], [1]
    ),
    
    // Riga in basso
    kernel(
      [0], [$-1$], [0],
      [$-1$], [4], [$-1$],
      [0], [$-1$], [0]
    ),
    kernel(
      [$-1$], [$-1$], [$-1$],
      [$-1$], [8], [$-1$],
      [$-1$], [$-1$], [$-1$]
    )
  )
]
#v(1em)

Queste matrici sono filtri passa-alto usati per l'*edge detection* (rilevamento dei contorni) o per lo *sharpening* (miglioramento della nitidezza). Poiché il Laplaciano è un operatore di derivata seconda, è estremamente sensibile ai cambiamenti rapidi di intensità dei pixel, evidenziando i contorni degli oggetti presenti nell'immagine.

- *Colonna di sinistra (Filtri a 4 connessioni):* Considerano solo i pixel adiacenti in orizzontale e verticale (su, giù, destra, sinistra). Sono l'esatta traduzione matriciale della formula delle differenze finite per la derivata seconda 2D:
  $ f(x+1,y) + f(x-1,y) + f(x,y+1) + f(x,y-1) - 4f(x,y) $

- *Colonna di destra (Filtri a 8 connessioni):* Includono anche i pixel diagonali. Questi filtri sono generalmente preferiti perché sono più "isotropici", ovvero rispondono in modo più uniforme ai contorni, indipendentemente dalla loro direzione o orientamento.

Come si può notare, i kernel nella riga in basso sono semplicemente l'inverso (moltiplicati per $-1$) di quelli nella riga in alto:
- I kernel con il *centro negativo* ($-4, -8$) restituiscono valori negativi per i picchi di intensità.
- I kernel con il *centro positivo* ($4, 8$) restituiscono valori positivi.

Dal punto di vista della rilevazione dei contorni sono matematicamente equivalenti. La scelta dipende solitamente da come si imposta la formula successiva per lo *sharpening* (se sommare o sottrarre il Laplaciano all'immagine originale).

Se si sommano tutti i numeri all'interno di ciascuna di queste quattro matrici, il risultato sarà sempre *zero*. Questa è la regola d'oro dei filtri derivativi: passando questo filtro su una zona dell'immagine completamente piatta e uniforme (es. un cielo azzurro), il risultato sarà esattamente 0. Il filtro produce valori diversi da zero solo dove c'è un gradiente spaziale.

== Sharpening mediante il Laplaciano
Possiamo utilizzare il Laplaciano per migliorare la nitidezza di un'immagine. L'operazione di *sharpening* consiste nel sottrarre il Laplaciano dall'immagine originale, enfatizzando così i dettagli e i contorni:

$ g(x,y) = cases(
  f(x,y) - nabla^2 f(x,y) quad "Se il coefficente centrale dell maschera Laplaciana è negativo ",
  f(x,y) + nabla^2 f(x,y) quad "Se il coefficente centrale dell maschera Laplaciana è positibo "
) $

=== Applicazione del Laplaciano: sharpening

Ora prendiamo una applicazione reale del Laplaciano per lo *sharpening* di un'immagine. Consideriamo una fotografia della Luna della NASA:

#figure(
image("images/NASA.png", width: 50%),
caption: [Foto della Luna della NASA. L'immagine originale viene elaborata con un filtro Laplaciano per migliorarne la nitidezza.]
)

Nella figura:

* l’immagine *A* rappresenta l’immagine originale;
* l’immagine *B* rappresenta il risultato dell’applicazione del *filtro Laplaciano*;
* l’immagine *C* è ottenuta riscalando l’immagine *B* per rendere più visibili le variazioni presenti;
* l’immagine *D* è ottenuta sottraendo l’immagine *C* dall’immagine originale *A*.

L’obiettivo dell’immagine *B* è evidenziare i *bordi* e le variazioni locali di intensità. Il Laplaciano, infatti, misura le variazioni di secondo ordine dell’intensità e assume valori significativi nelle regioni in cui l’intensità dell’immagine varia rapidamente, come in corrispondenza dei bordi.

Una caratteristica importante del risultato del Laplaciano è che esso può assumere *valori sia positivi sia negativi*. In corrispondenza di un bordo, infatti, il segno del Laplaciano dipende dalla forma della variazione di intensità e dalla direzione del cambiamento. Se il risultato viene rappresentato direttamente come immagine a livelli di grigio, i valori negativi possono essere soggetti a *clipping*, cioè essere portati al valore minimo rappresentabile. In questo caso, le variazioni negative vengono visualizzate come zone scure, mentre quelle positive come zone chiare.

Per rendere maggiormente visibili queste variazioni, il risultato del Laplaciano viene quindi *riscalato*, ottenendo l’immagine *C*. Il riscalamento permette di distribuire i valori del risultato nell’intervallo di intensità disponibile per la visualizzazione, rendendo più evidenti anche variazioni di intensità che nell’immagine originale risultavano poco visibili.

Nell’immagine *C*, le regioni uniformi risultano relativamente omogenee, mentre in corrispondenza dei bordi compaiono variazioni più marcate. Questo comportamento è dovuto al fatto che il Laplaciano assume valori elevati dove l’intensità dell’immq agine presenta variazioni locali rapide.

L’immagine *C* può quindi essere interpretata come una rappresentazione delle *variazioni locali di intensità* dell’immagine *A*, con particolare evidenza delle strutture corrispondenti ai bordi.

Infine, sottraendo l’immagine *C* dall’immagine originale *A* si ottiene:

$$
D = A - C
$$

In questo modo, le variazioni locali evidenziate dal Laplaciano vengono utilizzate per modificare l’immagine originale. Le transizioni associate ai bordi vengono rese più marcate e il risultato *D* presenta quindi un maggiore contrasto locale e dettagli più evidenti rispetto all’immagine *A*, producendo un effetto di *sharpening* (aumento della nitidezza). 

Se valutiamo due diversi filtri Laplaciani applicati alla stessa immagine:
#figure(
image("images/differenza_l.png", width: 50%),
caption: [Confronto tra due diversi filtri Laplaciani applicati alla stessa immagine.]
)
il secondo filtro presenta valori non nulli anche negli angoli, questo permette di filtrare l'immagine anche in dierezione obliqua.

Osservando l'immagine nelle direzioni vertiali e orizzontali il filtraggio è pressoche identico, ma osservando l'immagine in direzione obliqua, per esempio lungo le fibre diagonali, il secondo filtro produce un risultato più uniforme e meno soggetto a distorsioni.

#text(red)[I metodi basati sul laplaciano sono molto sensibili al rumore]

=== Unsharp masking - high-boost filtering
Siccome il Laplaciano è sensibile al rumore, un approccio alternativo per lo *sharpening* consiste nell’utilizzare il metodo di *unsharp masking* (mascheratura non nitida). Questo metodo si basa sull’idea di sottrarre all’immagine originale una versione “sfocata” della stessa, ottenendo così un’immagine che evidenzia le variazioni locali di intensità.

Il procedimento di unsharp masking si puo’ implementare in due passi:
+ Si sottrae all’immagine originaria una versione “smooth” della stessa
  #figure(
  image("images/unsharping.png", width: 60%),
  caption: [Esempio di unsharp masking: l’immagine originale di lena viene filtrata con un filtro di smoothing per ottenere una versione sfocata, che viene poi sottratta dall’immagine originale.]
  )
+ Quindi si somma l’immagine risultante all’immagine originaria
  #figure(
  image("images/unsharping_2.png", width: 60%),
  caption: [Pipeline di unsharp masking.]
  )

Alcune volte la correzione è troppo forte e genera un effetto halo sui bordi, si può quindi modulare l’intensità della correzione con un fattore di *boosting*:
#figure(
  image("images/boosting_u.png", width: 30%),
  caption: [Schema di unsharp masking con boosting..]
  )

I filtri unsharp masking enfatizzano le alte frequenze basandosi sul fatto che una immagine dei dettagli (alte frequenze) può essere ottenuta sottraendo all’originale una immagine filtrata con un passa basso.

Tipicamente nel sommare l’immagine *“high-pass” (g(x, y))* all’immagine originaria si usa un opportuno fattore di scala che controlla l’entità’ dell’effetto di esaltazione dei contorni.

Possiamo anche pesare il Lapliaciano:
#figure(
  image("images/laplaciano_A.png", width: 80%),
  caption: [Esempio di Pesatura del Laplaciano.]
  )

- Se A = 0 otteniamo il Laplaciano puro, che evidenzia i contorni ma non produce un effetto di sharpening.
- Se A = 1 otteniamo un effetto di sharpening, che enfatizza i contorni e aumenta il contrasto locale dell’immagine.
- Se A > 1 otteniamo un effetto di sharpening più marcato e un aumento del contrasto, che può produrre un aumento del rumore e la comparsa di artefatti indesiderati.

Infatti ricordiamo sempre che il Laplaciano è sensibile al rumore, quindi un aumento eccessivo del contrasto locale può portare a un peggioramento della qualità dell’immagine.

== Filtri Derivativi e Calcolo del Gradiente nelle Immagini

L'elaborazione delle immagini richiede spesso di quantificare quanto rapidamente cambiano i valori di intensità dei pixel nello spazio. Questo ci permette di individuare strutture fondamentali, come i contorni degli oggetti. A tale scopo, si ricorre all'uso di filtri derivativi e al calcolo del gradiente.

=== Approssimazione Discreta delle Derivate

Nel dominio continuo, la derivata parziale di una funzione $f(x,y)$ rispetto alla variabile $x$ (o $y$) è definita tramite l'operazione di limite per un incremento che tende a zero. Ad esempio, per la derivata orizzontale e verticale abbiamo:

$ (partial f(x, y)) / (partial x) = lim_(epsilon -> 0) (f(x + epsilon, y) - f(x, y)) / epsilon $
$ (partial f(x, y)) / (partial y) = lim_(epsilon -> 0) (f(x, y + epsilon) - f(x, y)) / epsilon $

Tuttavia, un'immagine digitale è un segnale campionato su una griglia discreta di pixel. Non è quindi possibile calcolare il limite per $epsilon -> 0$. Si ricorre pertanto a un'approssimazione discreta, sostituendo l'incremento infinitesimo con un intervallo finito, tipicamente la distanza tra due pixel adiacenti ($Delta x$ o $Delta y$):

$ (partial f(x, y)) / (partial x) approx (f(x_(n+1), y_m) - f(x_n, y_m)) / (Delta x) $
$ (partial f(x, y)) / (partial y) approx (f(x_n, y_(m+1)) - f(x_n, y_m)) / (Delta y) $

Queste approssimazioni possono essere implementate calcolando la convoluzione dell'immagine con specifici _kernel_ (o maschere). Ad esempio, l'approssimazione in avanti per la derivata orizzontale corrisponde all'applicazione del kernel $mat(1, -1)$, mentre per quella verticale si utilizza il vettore colonna $mat(1; -1)$.

Un metodo alternativo e spesso più robusto consiste nell'utilizzare le differenze centrali, che considerano i pixel antecedenti e successivi al punto di interesse. Partendo dalla definizione:

$ (partial I(x, y)) / (partial y) = lim_(h -> 0) (I(x, y + h) - I(x, y - h)) / (2h) $

La sua trasposizione nel dominio discreto delle immagini diventa:

$ I_y [x, y] = (partial I) / (partial y) [x, y] = 1/2 (I[x, y + 1] - I[x, y - 1]) $

In termini di convoluzione, il kernel per la derivata parziale rispetto a $y$ utilizzando la differenza centrale si esprime come:

$ partial_y = 1/2 mat(-1; 0; 1) $

#figure(
  image("images/derivata.png", width: 60%),
  caption: [Appicazione dei kernel per il calcolo delle derivate parziali.]
  )

=== Il Gradiente dell'Immagine

Estendendo il concetto di derivata alle due dimensioni spaziali dell'immagine, si introduce il gradiente. Il gradiente di un'immagine è a tutti gli effetti un campo vettoriale. 

Ogni vettore di questo campo possiede un'interpretazione geometrica e fisica molto precisa: punta nella direzione in cui localmente l'immagine presenta il maggior incremento di intensità, e ha una lunghezza (o norma) che rappresenta proprio il tasso di tale variazione.

Matematicamente, il vettore gradiente in un punto $[x,y]$ raggruppa le derivate parziali calcolate rispetto a $x$ e $y$:

$ nabla I[x,y] = mat(I_x [x,y]; I_y [x,y]) $

Essendo un vettore, il gradiente può essere utilmente rappresentato in coordinate polari, definendone la lunghezza e l'angolo di orientamento come funzioni delle derivate dell'immagine originale:

- *Norma (Modulo):* $||nabla I[x,y]|| = sqrt((I_x [x,y])^2 + (I_y [x,y])^2)$
- *Fase (Angolo):* $phi(x,y) = "atan2"(I_y [x,y], I_x [x,y])$

#figure(
  image("images/gradiente.png", width: 40%),
  caption: [Schema del significato geometrico del gradiente di un'immagine: la direzione del vettore indica la direzione di massima variazione di intensità, mentre la lunghezza rappresenta l'entità di tale variazione.]
)

Quando parleremo di gradiente per *l'enhancement* di un'immagine, ci riferiremo sempre al modulo del gradiente, che rappresenta l'entità della variazione di intensità locale. L'angolo del gradiente, invece, indica la direzione in cui avviene tale variazione.

#figure(
  image("images/gradiente_fiore.png", width: 60%),
  caption: [Esempio di calcolo del gradiente su un'immagine reale: la lunghezza dei vettori rappresenta l'entità della variazione di intensità, mentre il colore indica la direzione del gradiente.]
)

L'angolo del gradiente comunica anche i livelli di grigio che si incontrano lungo la direzione del gradiente. Infatti, se il gradiente punta verso l'alto, significa che la zona più chiara si trova in alto e quella più scura in basso. Se il gradiente punta verso destra, la zona più chiara si trova a destra e quella più scura a sinistra. 

Questo è utile per l'individuazione dei contorni, poiché il gradiente punta sempre verso la zona più chiara, e quindi la direzione del gradiente può essere utilizzata per determinare la posizione dei bordi.

== Filtri derivativi:
Gradiente:

$ nabla f = mat(G_x; G_y) = mat((partial f)/(partial x); (partial f)/(partial y)) $

il modulo:

$ nabla f = sqrt(G_x^2 + G_y^2) approx |G_x| + |G_y| $

e la direazione:
$ alpha(x,y) = "atan2"(G_y / G_x) $

Storicamente i calcolatori di immagini hanno utilizzato operatori derivativi discreti per calcolare il gradiente, come gli operatori di Sobel, Prewitt e Roberts. Questi operatori sono implementati tramite kernel di convoluzione che approssimano le derivate parziali dell'immagine.

Preso un filtro derivativo:

#figure(
  image("images/filtro_z.png", width: 20%),
  caption: [Esempio di un filtro derivativo discreto utilizzato per calcolare il gradiente di un'immagine.]
)

G_x e G_y erano così calcolati:
$ G_x = (z_8 - z_5) quad "e" quad G_y = (z_6 - z_5) $

oppure un altra scelta poteva essere:

$ G_x = (z_9 - z_5) quad "e" quad G_y = (z_8 - z_6) $

l'apporissimazione quindi considerava solo coppie di pixel.

=== L'Operatore di Roberts

L'operatore di Roberts è uno dei metodi più semplici per l'estrazione dei contorni. A differenza di altri filtri che valutano le variazioni lungo gli assi orizzontale e verticale, l'operatore di Roberts si concentra sulle differenze incrociate lungo le diagonali di un intorno di pixel $2 times 2$.

L'ampiezza (o norma) del gradiente $nabla f$ è calcolata teoricamente come la radice quadrata della somma dei quadrati delle differenze diagonali tra i valori di intensità dei pixel (qui denotati come $z$):

$ nabla f = [ (z_9 - z_5)^2 + (z_8 - z_6)^2 ]^(1/2) $

Per ridurre il carico computazionale, questa operazione viene molto spesso approssimata sommando direttamente il valore assoluto delle differenze diagonali:

$ nabla f approx |z_9 - z_5| + |z_8 - z_6| $

A livello pratico, questo calcolo si traduce nell'applicare all'immagine due maschere di convoluzione di dimensione minima ($2 times 2$):

$ mat(-1, 0; 0, 1) quad "e" quad mat(0, -1; 1, 0) $

L'operatore di Roberts presenta alcuni vantaggi e svantaggi distintivi:
- *Efficienza:* È estremamente facile e veloce da calcolare. Richiede l'analisi di soli quattro pixel per generare ogni valore di uscita, utilizzando esclusivamente operazioni basilari come somme e sottrazioni.
- *Semplicità d'uso:* Non richiede l'impostazione di alcun parametro specifico.
- *Svantaggi:* Essendo la maschera molto piccola, il calcolo della derivata coinvolge pochissimi pixel. Questo rende l'operatore di Roberts particolarmente sensibile al rumore, rischiando di generare falsi contorni in presenza di variazioni di intensità spurie.

== Pipeline per l'Individuazione dei Bordi

Per ovviare alla sensibilità al rumore dei filtri più semplici, si utilizzano comunemente maschere leggermente più ampie, come l'operatore di Sobel ($3 times 3$), che intrinsecamente forniscono un blando effetto di smoothing. 

Il processo standard per isolare i bordi di un'immagine $I$ segue un flusso di lavoro composto da tre fasi principali:

1. *Calcolo delle Derivate Discrete:* L'immagine originale viene convoluta in parallelo con due kernel spaziali che ne approssimano le derivate. Nel caso dei filtri di Sobel, la derivata orizzontale ($d/(d x) I$) viene calcolata con la maschera $mat(1, 0, -1; 2, 0, -2; 1, 0, -1)$, mentre la derivata verticale ($d/(d y) I$) utilizza la maschera $mat(1, 2, 1; 0, 0, 0; -1, -2, -1)$.
2. *Calcolo della Norma del Gradiente:* Le due componenti direzionali ottenute vengono fuse per calcolare la magnitudo del gradiente pixel per pixel. Questa operazione quantifica la forza della variazione d'intensità complessiva, calcolata come $sqrt( (d/(d x)I)^2 + (d/(d y)I)^2 )$.
3. *Sogliatura (Thresholding):* L'immagine risultante contiene valori elevati in corrispondenza delle transizioni marcate e valori bassi nelle aree omogenee. Per estrarre i contorni finali (*Edges*), si applica una soglia: solo i pixel il cui gradiente supera un determinato livello di intensità vengono mantenuti, separando così i bordi effettivi dal resto dell'immagine.
=== Estrazione dei Contorni (Edge Detection)

La teoria dei filtri derivativi e del gradiente trova la sua applicazione per eccellenza nell'individuazione dei contorni (edge detection). L'intero processo può essere descritto come una _pipeline_ sequenziale di operazioni.

Dato un'immagine di input $I$, il primo passo consiste nell'estrarre le derivate discrete. Invece di usare le semplici differenze finite viste in precedenza, è prassi comune applicare kernel più ampi che includono un effetto di smussamento (smoothing) per mitigare il rumore, come gli operatori di Sobel. 
L'immagine viene convoluta separatamente con due maschere $3 times 3$:

1. Per la derivata orizzontale $d / (d x) I$: 
   $ mat(1, 0, -1; 2, 0, -2; 1, 0, -1) $
2. Per la derivata verticale $d / (d y) I$:
   $ mat(1, 2, 1; 0, 0, 0; -1, -2, -1) $

Una volta ottenute le mappe delle derivate lungo i due assi, queste vengono combinate calcolando la norma del gradiente pixel per pixel:

$ sqrt( (d/(d x)I)^2 + (d/(d y)I)^2 ) $

La mappa delle norme del gradiente evidenzia con valori alti le zone di forte transizione di intensità (i potenziali contorni). L'ultimo passaggio della pipeline prevede l'applicazione di una sogliatura (*Threshold*) su questi valori: i pixel la cui norma supera una soglia prestabilita vengono classificati come contorni effettivi (*Edges*), producendo in output un'immagine binaria che delinea la struttura degli oggetti presenti.
