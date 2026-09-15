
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

- l'immagine *A* rappresenta l'immagine originale;
- l'immagine *B* rappresenta il risultato dell'applicazione del filtro Laplaciano;
- l'immagine *C* è ottenuta riscalando l'immagine *B* per rendere più visibili i dettagli;
- l'immagine *D* è ottenuta sottraendo l'immagine *C* dall'immagine originale *A*.

L'obiettivo dell'immagine *B* è evidenziare i *bordi* e le variazioni locali di intensità. Per questo motivo, il risultato del Laplaciano viene successivamente riscalato per ottenere l'immagine *C* e rendere visibili le variazioni presenti.

Nell'immagine *C*, le zone uniformi risultano relativamente omogenee, mentre in corrispondenza dei bordi compaiono variazioni più marcate. Questo è dovuto al fatto che il Laplaciano assume valori significativi dove l'intensità dell'immagine varia rapidamente.

In particolare, il Laplaciano può assumere valori *positivi e negativi* in corrispondenza di un bordo. Dopo il riscalamento, questi valori vengono rappresentati attraverso differenti livelli di grigio, rendendo il bordo particolarmente evidente.

L'immagine *C* costituisce quindi una rappresentazione delle *variazioni locali di intensità* dell'immagine *A*, con particolare evidenza dei bordi.

Infine, sottraendo l'immagine *C* dall'immagine originale *A* otteniamo:

$ D = A - C $

In questo modo, le variazioni evidenziate dal Laplaciano vengono utilizzate per modificare localmente l'immagine originale. Il risultato *D* presenta quindi bordi e dettagli più marcati rispetto all'immagine *A*, ottenendo l'effetto di *sharpening*.
