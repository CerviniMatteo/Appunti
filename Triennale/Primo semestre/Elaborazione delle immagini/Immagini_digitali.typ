= Immagini digitali
Le immagini digitali sono rappresentazioni bidimensionali di oggetti o scene, create e memorizzate in formato digitale. Queste immagini sono composte da una griglia di pixel, dove ogni pixel rappresenta un punto dell'immagine e contiene informazioni sul colore e sulla luminosità.

== Tipi di immagini digitali
Ci sono più tipi di immagini digitali.

=== Immagini binarie
Ogni pixel ha un valore che rappresenta lo stato di accensione o spegnimento del pixel stesso. Il valore può essere 0 (spento) o 1 (acceso):

#align(center,
$l(x,y) in [a,b] quad  text(a = 0 quad e quad b = 1)$ 
)

#figure(
image("images/binario.png", width: 60%),
caption: [Immagine binaria]
)


=== Immagini in scala di grigi
Ogni pixel ha un valore che rappresenta la luminosità del pixel stesso. Il valore può essere rappresentato con un numero intero compreso tra 0 e 255 (8 bit). Il valore 0 rappresenta il nero, mentre il valore massimo rappresenta il bianco:


#align(center,
$l(x,y) in [a,b] quad  text(a = 0 quad e quad b = 255)$ 
)

#figure(
image("images/scala_grigi.png", width: 80%),
caption: [Immagine in scala di grigi]
)

=== Immagini a colori
Ogni pixel ha un valore che rappresenta il colore del pixel stesso. Il colore può essere rappresentato con tre valori interi compresi tra 0 e 255 (8 bit per canale). I tre valori rappresentano i canali rosso, verde e blu (RGB):

#align(center,
$R(x,y) in [a,b] quad G(x,y) in [a,b] quad B(x,y) in [a,b] 
quad text(a = 0 quad e quad b = 255)$ 
)

#figure(
image("images/immagini_colori.png", width: 80%),
caption: [Immagine a colori]
)

=== Immagini multispettrali

Ogni pixel di un'immagine multispettrale è associato a più valori, che rappresentano l'intensità della luce rilevata in diverse *bande spettrali*. Queste immagini sono utilizzate in applicazioni come il telerilevamento e l'analisi ambientale, nelle quali è importante acquisire informazioni relative a diverse lunghezze d'onda della luce.

Ogni pixel può quindi essere rappresentato mediante un *vettore di valori*, con un valore per ciascuna banda spettrale. Nel caso in cui ogni banda sia codificata utilizzando 8 bit, ciascun valore è un numero intero compreso tra 0 e 255:

#align(center,
$l_1(x,y) in [a,b], dots, l_n(x,y) in [a,b] quad
text(a = 0 quad e quad b = 255)$
)

#figure(
image("images/immagini_multiscala.png", width: 80%),
caption: [Immagine multispettrale]
)

=== Immagini multi acquisite
Le immagini multi acquisite sono immagini che vengono scattate in istanti temporali vicinissimi, cos' da poi essere blendate insieme per ottenere un'immagine finale. Queste immagini sono utilizzate in applicazioni come la fotografia HDR (High Dynamic Range), dove più immagini con esposizioni diverse vengono combinate per ottenere una maggiore gamma dinamica:
#figure(
image("images/multiimmagine.png", width: 72%),
caption: [Immagine multi acquisite]
)

== Digitalizzazione di immagini e video

- Una *immagine analogica* è un'immagine 2D $F(x,y)$ definita su coordinate spaziali continue $x,y$ e con valori di intensità continui. In un modello ideale, sia la posizione sia l'intensità possono assumere un numero infinito di valori.

- Una *immagine digitale* è un'immagine 2D $I(r,c)$ rappresentata mediante una matrice discreta di campioni, ognuno dei quali è rappresentato con una precisione limitata e può quindi assumere valori appartenenti a un insieme discreto.

Per convertire un'immagine analogica in un'immagine digitale si applicano due processi distinti:

- *Campionamento spaziale*
- *Quantizzazione*

#figure(
image("images/pipeline_dig.png", width: 60%),
caption: [Pipeline di digitalizzazione di immagini e video]
)

L'acquisizione deve produrre come risultato un'immagine numerica memorizzabile su un supporto accessibile da un dispositivo di calcolo.

Il processo di formazione dell'immagine implica il *mapping* di una scena 3D in un'immagine 2D:

#figure(
image("images/mapping.png", width: 60%),
caption: [Mapping di una scena 3D in un'immagine 2D]
)

Evidentemente, ciò comporta una perdita di informazione.

Spesso ci si riferisce a $f(x,y)$ come a una *distribuzione bidimensionale di intensità*.

L'immagine non ci dice direttamente la distanza dei punti 3D dalla camera: ci dice soltanto che la luce proveniente da una determinata direzione ha raggiunto un certo punto dell'immagine. Non possiamo quindi stabilire, a partire da una singola immagine, a quale distanza lungo quel raggio si trovi il punto della scena.

La perdita di informazione associata alla formazione dell'immagine fa sì che il problema di ricostruire la struttura 3D della scena a partire da un'unica immagine non ammetta, in generale, una soluzione univoca.

=== Formazione dell'immagine

Nella formazione dell’immagine intervengono:
- Parametri geometrici: 
  - tipo di proiezione
  - posizione della telecamera nello spazio
  - distorsione prospettica
- Parametri ottici: 
  - tipo di lente
  - focale
  - apertura
- Parametri fotometrici: 
  - intensità e direzione dell’illuminazione
  - proprietà di riflettanza delle superfici
- più ovviamente tutti i parametri del sensore

Consideriamo una scena costituita, ad esempio, da un pomodoro, un peperone, una carota e un peperoncino.

Quando gli oggetti vengono illuminati, la luce interagisce con le loro superfici e viene riflessa o diffusa in diverse direzioni.

Un oggetto quindi non invia necessariamente un unico raggio luminoso verso la camera, ma può produrre un *insieme di raggi luminosi che si propagano in diverse direzioni*.

L'occhio o una fotocamera ricevono soltanto la parte della luce che raggiunge il loro sistema ottico. In particolare, una fotocamera registra la luce che entra attraverso la sua apertura e che successivamente viene proiettata sul piano immagine.

Ogni punto dell'immagine è quindi associato alla luce proveniente da una determinata direzione della scena.

Per comprendere meglio questo processo, possiamo considerare diversi casi.

Se immaginiamo che tutta la luce proveniente dalla scena possa raggiungere liberamente un piano, senza alcun sistema ottico che selezioni le direzioni di provenienza:

  #figure(
  image("images/riflesso_random.png", width: 45%),
  caption: [Propagazione della luce riflessa dalla scena]
  )

  un punto del piano può ricevere luce proveniente da molte direzioni diverse. Non esiste quindi ancora una corrispondenza univoca tra un punto della scena e un punto del piano.

Se invece utilizziamo un sistema che fa corrispondere le diverse direzioni della luce a punti specifici di un piano, possiamo ottenere una *proiezione della scena*:

  #figure(
  image("images/verdure_punto.png", width: 35%),
  caption: [Proiezione di una scena su un piano con la verdura]
  )

  #figure(
  image("images/proiezione.png", width: 50%),
  caption: [Proiezione di una scena su un piano]
  )

  In questo caso, la luce proveniente da un determinato punto della scena viene associata a una determinata posizione sul piano immagine.

=== La camera pinhole

Un modo molto semplice per ottenere questa corrispondenza è utilizzare una *camera pinhole*:

#figure(
image("images/pin_hole_camera.png", width: 60%),
caption: [Pinhole camera]
)

#figure(
image("images/verdure_camera_scura.png", width: 35%),
caption: [Applicazione pinhole camera verdura]
)

La *pinhole camera* è il più semplice dispositivo in grado di formare un'immagine di una scena tridimensionale.

È costituita essenzialmente da una camera oscura con un *piccolissimo foro* su un lato e una superficie sensibile sul lato opposto. La luce proveniente dalla scena passa attraverso il foro e forma sul piano sensibile un'immagine invertita della scena.

Geometricamente, l'immagine può essere costruita tracciando dei *raggi rettilinei* che partono dai punti della scena e intersecano il piano immagine passando attraverso il foro.

Il foro svolge quindi il ruolo di punto di proiezione: a ciascun punto della scena corrisponde una posizione sul piano immagine.

La formazione dell'immagine può essere interpretata come una *proiezione prospettica* della scena 3D sul piano 2D.

#figure(
image("images/3D_2D.png", width: 70%),
caption: [Proiezione 3D in 2D]
)

La camera pinhole presenta però un importante limite: essendo il foro molto piccolo, lascia passare una quantità limitata di luce. Di conseguenza, per ottenere un'immagine sufficientemente luminosa è necessario utilizzare una superficie con un'elevata sensibilità oppure utilizzare tempi di esposizione molto lunghi.

Se decidessimo di far entrare più luce nella camera pinhole, potremmo aumentare le dimensioni del foro, ma questo comporterebbe una perdita di nitidezza dell'immagine.

Infatti, aumentando le dimensioni del foro, i raggi luminosi provenienti da un singolo punto della scena non passerebbero più attraverso un unico punto di proiezione. Di conseguenza, essi potrebbero raggiungere una regione più ampia del piano immagine, producendo una *sfocatura*.

Per questo motivo la *pinhole camera* richiede un foro molto piccolo.

Questo problema viene risolto mediante l'introduzione delle *lenti*, che permettono di concentrare sul piano immagine i raggi provenienti da un determinato punto della scena. In questo modo è possibile utilizzare un'apertura maggiore, facendo entrare più luce senza perdere necessariamente la corrispondenza geometrica tra punti della scena e punti dell'immagine.

=== Sensore per la digitalizzazione

Un sensore è un dispositivo che converte la luce in un segnale elettrico.

Quello in esame è un *sensore ad array di fotodiodi*, in grado di convertire la luce incidente in un segnale elettrico proporzionale alla sua intensità:

#figure(
  image("images/sensore_array.png", width: 60%),
  caption: [Sensore ad array di fotodiodi]
)

Il sensore è formato da:
- *housing*, ovvero l'involucro che contiene e protegge il sensore;
- *materiale fotosensibile*, che interagisce con la luce incidente;
- *filtro*, che seleziona le lunghezze d'onda della luce che raggiungono il materiale fotosensibile;
- *alimentazione*, necessaria per il funzionamento del sensore.

L'*energia in ingresso* è costituita dalla radiazione luminosa incidente sul sensore. 
Il materiale fotosensibile converte tale energia in un segnale elettrico, la cui ampiezza è proporzionale all'intensità della luce ricevuta.

La *lunghezza d'onda* della luce incidente influenza la risposta del sensore e, in particolare, la tensione di output generata.
=== Irradianza e illuminazione
L'intensità (irradianza) dell’immagine può essere rappresentata come il prodotto di due termini: l’illuminazione *i(x,y)* e la riflettanza degli oggetti nella scena *r(x,y)*:

#align(center,
$f(x,y) = i(x,y) r(x,y)$
)

La componente di illuminazione da solitamente luogo a variazioni lente di luminosità (basse frequenze spaziali), mentre la componente di riflettanza dà solitamente luogo alle variazioni brusche di luminosità, per esempio in corrispondenza dei ai contorni degli oggetti (alte frequenze spaziali)

#figure(
  image("images/irradiazione.png", width: 60%),
  caption: [Irradianza e illuminazione]
)

=== Immagini monocromatiche
Una immagine monocromatica è una funzione $f(x,y)$:
- Per immagini di emissione $0 < f(x,y) < infinity$
- Per immagini di riflessione f(x,y) = i(x,y) r(x,y) con  $0 < i(x,y) < infinity$ e 0 < r(x,y) < 1
- Per immagini di trasmissione f(x,y) = i(x,y) t(x,y) con $0 < i(x,y) < infinity$e 0 < t(x,y) < 1

Per immagini monocromatiche spesso l'intensità viene chiamata livello di grigio (l). 

Nel punto x0 ,y0:


$l=f(x_0,y_0)$

Ovviamente :
$0< L_(m i n) < l < L_(m a x)< infinity$

L’intervallo $[L_(m i n), L_(m a x)]$ e’ il range della scala di grigio, spesso traslato per far coincidere $L_(m i n)$ con zero.

== Campionamento spaziale e quantizzazione
Con il *campionamento* prendiamo un numero finito di punti nel dominio spaziale 

Con la *quantizzazione* prendiamo un numero finito di valori nel range di f(x,y)

#figure(
  image("images/campionamento_quantizzazione.png", width: 60%),
  caption: [Campionamento e quantizzazione]
)

Il campionameto se fatto nel rispetto del teorema di Nyquist-Shannon permette di non perdere informazioni e ricostruire l'immagine originale a partire dai campioni. La quantizzazione invece introduce un errore che non può essere eliminato.


#figure(
  image("images/campionamento_quantizzazione_2.png", width: 44%),
  caption: [Immagine catturata correttamente da un sensore ad array di fotodiodi, e la stessa mal campionata/quantizzata]
)

=== Sensore ad array e campionamento spaziale
Un sensore ad array di fotodiodi è costituito da una matrice di elementi fotosensibili, ciascuno dei quali è in grado di convertire la luce incidente in un segnale elettrico proporzionale alla sua intensità.

Il sensore realizza un campionamento spaziale della scena acquisita. 

Ogni pixel
rappresenta l’intensità nella corrispondente posizione della griglia di campionamento:
#figure(
  image("images/immagine_pixel.png", width: 100%),
  caption: [Corrispondenza tra pixel e griglia di campionamento]
)

Un pixel rappresenta in realtà non soltanto un punto dell’immagine, ma piuttosto una regione rettangolare coincidente con una cella della griglia.

Il valore associato al pixel deve rappresentare pertanto la intensità media nella cella.

Maggiore è la distanza tra i pixel, minore è la risoluzione spaziale dell'immagine e maggiore è la probabilità di perdere informazioni sulle variazioni di intensità presenti nella scena. Infatti, una griglia di campionamento troppo poco fitta può non essere in grado di rappresentare correttamente dettagli spaziali di dimensioni inferiori alla distanza tra i campioni.

Al contrario, se i pixel sono molto piccoli, ciascun pixel raccoglie una quantità minore di luce. Di conseguenza, il segnale generato dal sensore può risultare più debole rispetto al rumore, riducendo il rapporto segnale/rumore e rendendo più difficile distinguere correttamente le variazioni di intensità.

=== Megapixel
Nei telefoni cellulari e nelle fotocamere digitali, la risoluzione di un'immagine è spesso espressa in *megapixel* (MP).


I *megapixel (MP)* indicano il numero totale di pixel che compongono un'immagine digitale. Un megapixel corrisponde a $1.000.000$ di pixel.

Il numero totale di pixel si ottiene moltiplicando la larghezza per l'altezza dell'immagine:

$N = N_x dot N_y$

Ad esempio, un'immagine con risoluzione $4000 times 3000$ pixel contiene:

$4000 dot 3000 = 12.000.000 = 12 "MP"$

In generale, un maggior numero di megapixel permette di rappresentare una maggiore quantità di dettagli, ma non determina da solo la qualità dell'immagine, che dipende anche da fattori come ottica, dimensione dei pixel e rumore del sensore.

Il numero di megapixel può rappresentare anche un espediente commerciale, poiché un numero maggiore di megapixel non implica necessariamente una maggiore qualità dell'immagine. Ad esempio, due fotocamere con lo stesso numero di megapixel possono produrre immagini di qualità diversa, a causa di fattori come la dimensione dei pixel, la qualità del sensore, l'ottica e il rapporto segnale/rumore.

== Risoluzione

Il concetto di *risoluzione* è relativo e deve essere considerato in funzione della specifica situazione.

- *Risoluzione dell'apparecchiatura di acquisizione:* indica la densità dei sensori o degli elementi di acquisizione per unità lineare di misura, generalmente espressa in *DPI* (*Dots Per Inch*).

- *Risoluzione dell'apparecchiatura di resa:* riguarda la densità degli elementi utilizzati per la visualizzazione o la stampa dell'immagine per unità lineare di misura.
  - *Stampanti:* possono raggiungere $3000$ DPI e oltre.
  - *Schermi:* la risoluzione dipende dalla densità dei pixel, generalmente espressa in *PPI* (*Pixels Per Inch*).

- *Risoluzione di ripresa di una scena:* è determinata dalla combinazione della risoluzione dell'apparecchiatura di ripresa, della distanza degli oggetti dai sensori e delle caratteristiche del sistema ottico. 

L'immagine seguente mostra una fotografia di una barca caratterizzata da un'elevata quantità di pixel, inizialmente associata a una risoluzione di $72$ DPI. La stessa immagine viene poi associata a risoluzioni di $300$ DPI e $1500$ DPI, mantenendo invariato il numero di pixel.

#figure(
  image("images/dpi.png", width: 100%),
  caption: [Corrispondenza tra pixel e griglia di campionamento]
)

Aumentando i DPI, l'immagine viene rappresentata su una dimensione fisica sempre più piccola, ma la sua qualità non aumenta, poiché il numero di pixel rimane invariato. Infatti, modificare la risoluzione in DPI senza modificare il numero di pixel non introduce nuove informazioni nell'immagine. Se l'immagine viene ingrandita nuovamente, sarà quindi possibile osservare un effetto di pixelizzazione.

Invece, nell'immagine sottostante la dimensione fisica dell'immagine rimane invariata, mentre viene progressivamente ridotta la risoluzione in DPI. Di conseguenza, diminuisce anche il numero di pixel utilizzati per rappresentare la stessa superficie e l'immagine perde progressivamente qualità: i dettagli più fini vengono persi e l'immagine appare sempre più pixelizzata.

#figure(
  image("images/orologi.png", width: 60%),
  caption: [Effetto della riduzione della risoluzione in DPI]
)

Se invece prendiamo un'immagine e la rimpiccioliamo, riducendo il numero di pixel, l'immagine apparirà più piccola, ma i dettagli principali rimarranno ancora visibili.

#figure(
  image("images/fiori_1.png", width: 60%),
  caption: [Fiori progressivamente rimpiccioliti mediante la riduzione del numero di pixel]
)

Successivamente, se ingrandiamo nuovamente tutte le immagini fino alla dimensione della più grande ($1024 times 1024$):

#figure(
  image("images/fiori_2.png", width: 60%),
  caption: [Fiori progressivamente ingranditi fino alla dimensione della più grande]
)
procedendo verso l'immagine originariamente più piccola, l'immagine apparirà progressivamente più sfocata e presenterà una maggiore perdita di dettaglio.

Questo avviene perché la riduzione del numero di pixel comporta una perdita di informazioni che non può essere recuperata durante il successivo ingrandimento. L'ingrandimento può infatti aumentare le dimensioni dell'immagine, ma non può ricostruire i dettagli che sono stati persi durante la riduzione.

Questo principio può essere utilizzato, ad esempio, per mascherare i volti nelle riprese televisive, rendendoli non riconoscibili attraverso la pixelizzazione.


In conclusione, è difficile stabilire un legame diretto tra il numero di pixel e la qualità dell'immagine, poiché quest'ultima dipende da molteplici fattori, tra cui la risoluzione, la qualità del sensore, l'ottica e le condizioni di illuminazione.

La dimensione dei pixel dovrebbe essere piccola in relazione alla scala degli oggetti presenti nella scena, in modo da catturare adeguatamente i dettagli. Tuttavia, pixel troppo piccoli possono ridurre la quantità di luce raccolta, aumentando il rumore e riducendo la qualità complessiva dell'immagine.

Normalmente è la tecnologia dei sensori a determinare la dimensione dei pixel e non l'applicazione che stiamo implementando. 

== Alisaing

La frequenza di campionamento(sampling rate) di una immagine è data dal numero di campioni per unità di distanza (in entrambe le direzioni spaziali):
- Se l’immagine è sotto-campionata, la versione campionata è quindi corrotta da un fenomeno noto come aliasing
- L’aliasing consiste nell’aggiunta di componenti di alta frequenza non presenti nell’immagine originale (frequenze di aliasing)
- Questo porta a distorsioni e artefatti visivi, come il moiré pattern, che possono compromettere la qualità dell'immagine.

#figure(
  image("images/aliasing.png", width: 45%),
  caption: [Campionamento ben eseguito, non c'èaliasing]
)

#figure(
  image("images/aliasing_2.png", width: 45%),
  caption: [Campionamento non ben eseguito, c'è aliasing]
)

- L'aliasing è un fenomeno strettamente legato al processo di campionamento
- Si creano strutture nell'immagine che in realtà non esistono
- Il fenomeno di aliasing puo’ apparire anche quando si
ricampiona un segnale già campionato (quindi da digitale a digitale).

La finestra in figura: 

#figure(
  image("images/finestra.png", width: 60%),
  caption: [Campionamento ben eseguito, non c'èaliasing]
)

non presenta grossi problemi di aliasing, ma lo sfondo a tinta unita rende più evidente il fenomeno di aliasing.



== Quantizzazione

La risoluzione dei livelli di grigio è la più piccola differenza del livello di grigio che riusciamo di discriminare. 

Livelli di grigio (quantizzazione di f ):  solitamente L=2K

Ma quanti livelli di grigio servono?
#figure(
  image("images/livelli_grigio.png", width: 50%),
  caption: [Livelli di grigio]
)

Con la quantizzazione prendiamo un numero finito di valori nel range di f(x,y).

Solitamente bastano 8 bits, 256 livelli di grigio. 

Il Numero di livelli di grigio dipende dalla applicazione.

Gli artefatti dovuti alla quantizzazione possono essereridotti mediante tecniche operando nel dominio spaziale 

#figure(
  image("images/q.png", width: 40%),
  caption: [Livelli di grigio]
)

La quantizzazione può essere non uniforme per ottenere immagini qualitativamente
migliori (per l’analisi visuale).

Metteremo quindi più campioni dove l’occhio nel range di valori che l’occhio umano discrimina meno:

#figure(
  image("images/q_0.png", width: 100%),
  caption: [Quantizzazione non uniforme]
)

=== Applicazioni su immagini generiche
Diminuire il numero di livelli di grigio significa diminuire la quantità di dettagli di intensità che possono essere rappresentati. Questo comporta l'utilizzo di un numero minore di bit per rappresentare ciascun pixel e, quindi, una minore quantità di informazioni relative all'intensità luminosa.

Di conseguenza, valori di intensità differenti possono essere quantizzati allo stesso livello di grigio, producendo un effetto di *appiattimento* dei valori e causando la perdita di alcune variazioni di intensità.

Le immagini che seguono mostrano come la riduzione del numero di livelli di grigio possa, in alcuni casi, produrre perdite di informazione trascurabili, mentre in altri casi può causare una perdita significativa di dettagli. L'effetto della quantizzazione può risultare poco evidente quando l'immagine viene osservata da lontano, mentre diventa più evidente osservandola da vicino.

Quando si utilizzano pochi bit per rappresentare i livelli di grigio, la perdita di informazioni diventa sempre più significativa, come nel caso della fotografia del volto di una persona. In particolare, passando da $8$ o $7$ bit a $2$ o $1$ bit, si possono perdere importanti variazioni di intensità, rendendo l'immagine poco o per nulla fruibile per una rappresentazione realistica.

Con $2$ o $1$ bit si può inoltre osservare un marcato effetto di *posterizzazione*, caratterizzato dalla presenza di poche tonalità distinte e da transizioni molto nette tra di esse. Questo effetto può essere utilizzato intenzionalmente come effetto artistico, ma non è adatto alla rappresentazione fedele di immagini realistiche.

#figure(
  image("images/q_2.png", width: 60%),
  caption: [Livelli di grigio]
)


#figure(
  image("images/q_3.png", width: 60%),
  caption: [Livelli di grigio]
)


#figure(
  image("images/q_4.png", width: 80%),
  caption: [Livelli di grigio]
)

=== Applicazioni in ambito medico

In alcune applicazioni, come quelle in ambito medico, un immagine come la seguente: 


presenta problemi. Diminuire i livelli di grigio, significa diminuire al quantità di dettagli fini che possono essere rappresentati. In questo caso, l'aliasing può portare a una perdita di informazioni importanti per la diagnosi medica. Dove il medico vede un dettaglio, in realtà potrebbe non esserci nulla, o viceversa.

Per questo motivo, in ambito medico, in certe applicazioni si usano immagini in scala di grigi fino a 1024 livelli, per catturare più dettagli possibili e ridurre il rischio di aliasing.

== Tempo di Acquisizione e di Esposizione


L'immagine sotto illustra il concetto di *tempo di esposizione* (o tempo di acquisizione) in fotografia e visione artificiale, evidenziandone gli effetti su due parametri fondamentali: la *luminosità* della scena e il *congelamento del movimento*:

La prima riga mostra come la durata di apertura dell'otturatore influenzi la quantità di luce catturata dal sensore:


- *Tempo di esposizione corretto (Sinistra):* La quantità di luce è bilanciata. I dettagli della struttura e dell'oggetto risultano nitidi e ben definiti.

- *... troppo lungo (Centro):* Il sensore raccoglie un'eccessiva quantità di luce, causando la *sovraesposizione*. L'immagine appare "bruciata" (troppo chiara) e le informazioni nei punti luce vanno perse.
- *... troppo corto (Destra):* La luce fatta entrare è insufficiente, portando alla *sottoesposizione*. L'immagine risulta scura e i dettagli rimangono nascosti nelle ombre.
  

#figure(
  image("images/tempo_esp.png", width: 90%),
  caption: [Effetto del tempo di esposizione sulla luminosità e sul movimento del soggetto]
)

La seconda riga dimostra la relazione tra la velocità dinamica del soggetto e il tempo di scatto minimo necessario a prevenire il *motion blur* (effetto mosso):

- *1/125 s (Walking people):* Tempo sufficiente per bloccare il movimento lento di pedoni o passeggini.
- *1/250 s (Running people):* Frazione di secondo necessaria per catturare una persona in corsa senza sfocature sugli arti.
- *1/500 s (Car):* Valore indispensabile per "congelare" veicoli che viaggiano a media velocità.
- *1/1000 s (Fast train):* Tempo di scatto ultra-rapido, richiesto per catturare vetture o treni ad alta velocità senza scie di movimento.

#block(
  fill: rgb("#f0f4f8"),
  inset: 10pt,
  radius: 4pt
)[
  Per soggetti in rapido movimento occorrono tempi d'acquisizione molto brevi (es. $1/1000$ s), che tuttavia riducono la luce in ingresso rischiando la sottoesposizione. Al contrario, tempi lunghi aumentano la luminosità ma rendono la scena vulnerabile all'effetto mosso.
]

== Range dinamico
Il *range dinamico* è il rapporto fra le intensità massima e minima rivelabili nella scena.

Il limite più alto viene indicato come “saturazione”. 

Oltre tale limite i valori vengono “clippati”.

Il limite inferiore non corrisponde ad una assenza
assoluta di segnale, in quanto vi è il “rumore” del
dispositivo. 

#figure(
  image("images/range_dinamico.png", width: 50%),
  caption: [Range dinamico di un'immagine.]
)

La bassa esposizione porta a una perdita di dettagli nelle zone scure, mentre l'eccessiva esposizione può causare la saturazione dei pixel nelle aree luminose, portando alla perdita di informazioni in quelle regioni.

Nell'immagine sotto:
#figure(
  image("images/differenza_alta_bassa_esposizione.png", width: 100%),
  caption: [Differenza alta e bassa esposizione.]
)

Se mantengo un range dinamico basso, non riesco a catturare dettagli sia nelle zone scure che in quelle luminose. Quindi se faccio entrare poca luce nel sensore, non riesco a catturare dettagli nelle zone scure, ma catturo bene i dettagli nelle zone luminose, senza saturare i pixel. Se invece faccio entrare troppa luce, rischio di saturare i pixel nelle zone luminose, perdendo informazioni in quelle aree, e magari riesco a catturare qualche dettaglio nelle zone scure.

Tuttavia l'immagine più comoda tra le due, è quella a sinistra. In quella a destra, la saturazione non permette di catturare dettagli nelle zone luminose, mentre nella prima immagine, pur non catturando dettagli nelle zone scure, riesco a catturare dettagli nelle zone luminose senza saturare i pixel. E in quelle buie, con tecniche di post-processing, come la gamma-correction, posso recuperare qualche dettaglio.

=== Saturazione contro il rumore
Il *rumore* è un segnale indesiderato che può essere introdotto durante il processo di acquisizione dell'immagine, influenzando la qualità complessiva dell'immagine digitale. Può derivare da diverse fonti, come il sensore stesso, l'elettronica del dispositivo o le condizioni ambientali.

Un esempio di rumore può essere dato da elettroni rimasti intrappolati nel sensore, dovuti a una sottoesposizione o a un tempo di acquisizione troppo breve. In questo caso, il segnale generato dal sensore può risultare debole rispetto al rumore, il rumoe si foned con il segnale, rendendo difficile distinguere correttamente le variazioni di intensità.

Invece la *saturazione* si verifica quando l'intensità della luce incidente supera la capacità del sensore di registrarla, portando a valori massimi che non possono essere ulteriormente aumentati. In questo caso, i pixel diventano "saturi" e non possono rappresentare correttamente le variazioni di intensità.

Nell'immagine sotto, il bianco sui petali troppo intenso rispetto al colore grigiastro dei petali risulta apparire come se ci fosse una torcia puntata sul fiore. In questo caso si parla di saturazione. 

Invece quelle che appaino come sfocatue di fianco alle zone satuate, sono dovute al rumore:
#figure(
  image("images/noise_vs_sat.png", width: 60%),
  caption: [Rumore e saturazione in un'immagine digitale]
)

== Cenni di spazi colore

Per rappresentare le immagini a colori, è necessario utilizzare un sistema di codifica dei colori, noto come *spazio colore*. Gli spazi colore definiscono come i colori vengono rappresentati numericamente e come vengono interpretati dai dispositivi di acquisizione e visualizzazione.

Parlando di spazio colore RGB, ogni colore è rappresentato attraverso una combinazione di tre componenti: rosso (R), verde (G) e blu (B). Nel caso di una rappresentazione a $8$ bit per componente, ciascuna componente può assumere valori compresi tra $0$ e $255$, permettendo di rappresentare fino a $256^3 = 16.777.216$ combinazioni di colore.

Per catturare separatamente le tre componenti del colore è necessario separare la luce proveniente dalla scena nelle diverse bande spettrali. Una possibile soluzione consiste nell'utilizzare dei filtri colorati:

#figure(
  image("images/filtri_colore.png", width: 60%),
  caption: [Diagramma dei filtri colorati per la cattura delle componenti RGB]
)

Per catturare la componente rossa si utilizza un filtro che lascia passare prevalentemente la luce nella banda del rosso; analogamente, si utilizzano filtri verdi e blu per le rispettive componenti. In questo modo, il sensore misura l'intensità della luce all'interno di una specifica banda spettrale.

Un possibile sistema consiste nell'utilizzare tre sensori distinti, uno per ciascuna componente RGB. In questo modo è possibile acquisire contemporaneamente le tre componenti della luce, evitando di dover effettuare tre acquisizioni successive. Questo è importante perché la scena potrebbe cambiare tra un'acquisizione e l'altra.

Un'altra soluzione consiste nell'utilizzare un prisma, che separa otticamente la luce incidente nelle tre componenti RGB e le indirizza verso tre sensori distinti:

#figure(
  image("images/prisma.png", width: 60%),
  caption: [Diagramma del prisma per la separazione delle componenti RGB]
)

Tuttavia, questa soluzione presenta alcuni problemi:

+ *Costo elevato:* sono necessari tre sensori e un sistema ottico in grado di separare e indirizzare correttamente le tre componenti della luce.
+ *Ingombro:* il sistema ottico risulta più complesso e voluminoso.
+ *Peso:* la presenza di più sensori e componenti ottici aumenta il peso complessivo del dispositivo.

Nei telefoni e nelle fotocamere compatte viene generalmente utilizzato un singolo sensore associato a un *filtro di Bayer*, che permette di acquisire le informazioni relative ai tre colori in modo più efficiente e compatto.

Il filtro di Bayer è costituito da una matrice di filtri colorati disposti secondo un pattern specifico, composto da filtri rossi, verdi e blu:

#figure(
  image("images/filtro_bayern.png", width: 40%),
  caption: [Diagramma del filtro di Bayer per la cattura delle componenti RGB]
)

Il numero di filtri verdi è maggiore rispetto a quello dei filtri rossi e blu, poiché il sistema visivo umano presenta una maggiore sensibilità alle variazioni di luminanza nella regione dello spettro corrispondente al verde. 

Inoltre, il nostro sistema visivo è maggiormente sensibile alle variazioni di *luminanza* rispetto alle variazioni di *crominanza*. Infatti, gran parte delle informazioni relative ai dettagli spaziali di una scena è contenuta nella componente di luminanza, mentre le informazioni relative al colore sono meno importanti per la percezione dei dettagli fini.

Poiché la componente verde contribuisce maggiormente alla luminanza percepita, il filtro di Bayer contiene un numero maggiore di filtri verdi rispetto ai filtri rossi e blu. In questo modo è possibile acquisire una maggiore quantità di informazioni relative alla luminanza e ottenere una migliore rappresentazione dei dettagli della scena.
Il pattern più comune è quindi costituito dal $50%$ di filtri verdi, $25%$ di filtri rossi e $25%$ di filtri blu.

Ogni elemento del sensore è associato a un solo filtro colorato e misura quindi una sola componente della luce. Di conseguenza, ciascun elemento del sensore non acquisisce direttamente il colore RGB completo. Il valore delle componenti mancanti viene successivamente stimato mediante un processo di interpolazione chiamato *demosaicing*.

Sopra il filtro di Bayer sono inoltre presenti delle **micro-lenti**, che permettono di concentrare la luce sulla superficie fotosensibile del sensore, migliorando l'efficienza della raccolta della luce.

Il filtro di Bayer può essere rappresentato come una matrice delle stesse dimensioni del sensore, in cui ogni elemento indica il filtro colorato associato al corrispondente elemento fotosensibile:

#figure(
  image("images/bayer_pattern.png", width: 40%),
  caption: [Diagramma del pattern del filtro di Bayer]
)

Oltretutto dentro i sensori che sfruttano filtri di Bayer, i pixel non sono disposti in una griglia regolare, ma seguono un pattern specifico che alterna i filtri rossi, verdi e blu. Questo pattern è progettato per massimizzare la quantità di informazioni raccolte sulla luminanza e sul colore della scena. Inoltre non sono presenti sempre tutti i colori in ogni pixel, ma ogni pixel misura solo una componente del colore (rosso, verde o blu). Le informazioni mancanti vengono successivamente ricostruite attraverso il processo di demosaicing. Ossia viene effettuata una media dei pixel vicini per stimare il valore delle componenti mancanti, basandosi sulle informazioni disponibili dai pixel circostanti.
Successivamente le 3 matrici cromatiche vengono combinate per ottenere l'immagine a colori finale:
#figure(
  image("images/demosaic.png", width: 90%),
  caption: [Diagramma del processo di demosaicing per la ricostruzione dell'immagine a colori a partire dai dati acquisiti con il filtro di Bayer]
)

=== Spazio colore RGB
È molto comune descrivere i colori riferendosi allo spazio colore *RGB* (*Red, Green, Blue*).

Lo spazio RGB è basato sul fatto che ogni colore possa essere rappresentato da una “miscela” dei tre colori primari *Red*, *Green* e *Blue*.

I vari contributi sono assunti indipendenti l’uno dall’altro e sono quindi rappresentati da direzioni perpendicolari tra loro.

La retta che congiunge il nero e il bianco è la *retta dei grigi*.

Lo spazio RGB è molto usato nelle videocamere e nei monitor, dato che risulta essere uno spazio colore semplice per registrare e visualizzare immagini digitali a colori.

Lo spazio RGB può essere rappresentato graficamente tramite il *cubo RGB*:
#figure(
  image("images/cubo_RGB.png", width: 70%),
  caption: [Rappresentazione grafica dello spazio colore RGB tramite il cubo RGB]
)
Il cubo rappresentato utilizza coordinate normalizzate, con un intervallo $[0, 1]$ per ciascuna componente. Il fatto che i valori siano compresi tra $0$ e $1$ non significa che l'immagine non sia digitale, ma indica semplicemente una rappresentazione normalizzata, utile per facilitare la visualizzazione e l'analisi dei colori.

L'utilizzo di valori normalizzati è inoltre comodo nei software di manipolazione delle immagini, come MATLAB, poiché permette di effettuare i calcoli sulle componenti del colore in modo più semplice, evitando alcuni problemi legati alla gestione dei valori interi discreti. Al termine delle elaborazioni è possibile riportare facilmente i valori alla scala originale, oppure effettuare un *rescaling* in base alle esigenze, ad esempio su $256$, $64$ o $1024$ livelli.

In questa rappresentazione, il colore nero corrisponde al punto $(0,0,0)$, mentre il colore bianco corrisponde al punto $(1,1,1)$.

I colori primari si trovano agli angoli del cubo:

- rosso: $(1,0,0)$;
- verde: $(0,1,0)$;
- blu: $(0,0,1)$.

Anche i colori secondari si trovano agli angoli del cubo:

- ciano: $(0,1,1)$;
- magenta: $(1,0,1)$;
- giallo: $(1,1,0)$.

Tutti gli altri colori possono essere ottenuti combinando le tre componenti $R$, $G$ e $B$ in proporzioni diverse. 

I nostri monitor, per produrre un determinato colore, utilizzano tre componenti indipendenti corrispondenti ai canali *RGB*. Queste componenti vengono combinate per ottenere il colore desiderato, controllando l'intensità dei tre sub-pixel *Red*, *Green* e *Blue* in proporzioni diverse.

Ad esempio, per ottenere il colore arancione, il monitor utilizza principalmente le componenti rosso e verde, impostandone le intensità in proporzioni tali da produrre la tonalità desiderata.
#figure(
  image("images/monitor_RGB.png", width: 80%),
  caption: [Rappresentazione del funzionamento ad alto livello di un monitor RGB, che combina le componenti rosso, verde e blu per produrre una vasta gamma di colori]
)

=== Matrice 3D di un'immagine a colori RGB
#figure(
  image("images/matrice_3D_RGB.png", width: 70%),
  caption: [Rappresentazione della matrice 3D di un'immagine a colori nello spazio RGB]
)

L'immagine mostra come una fotografia digitale viene rappresentata matematicamente dal calcolatore, utilizzando l'opera d'arte Red Blue Green (1963) di Ellsworth Kelly come esempio visivo.

Struttura della matrice dell'immagineDimensioni spaziali ($N times M$): 
- L'immagine ha un'altezza di $N$ pixel e una larghezza di $M$ pixel. 
- Ogni singolo punto dello schermo corrisponde a una riga e a una colonna all'interno di questa griglia 2D.
- Terza dimensione (Canali colore RGB): Poiché l'immagine è a colori, l'oggetto matematico img è un tensore 3D di dimensioni $N times M times 3$. 
- Il terzo asse contiene i tre canali cromatici fondamentali:
  - Canale R (Red / Rosso)
  - Canale G (Green / Verde)
  - Canale B (Blue / Blu)

Ogni pixel nella posizione $(i, j)$ non contiene un solo valore, ma un triplo di intensità $[r, g, b]$ (solitamente registrati come interi da 0 a 255):
- Zona Rossa: Valori del tipo $[255, 0, 0]$ (canale R al massimo, G e B a zero).
- Zona Verde: Valori del tipo $[0, 255, 0]$ (canale G al massimo).
- Zona Blu: Valori del tipo $[0, 0, 255]$ (canale B al massimo).

La scelta dell'opera *Red Blue Green* di Ellsworth Kelly è un parallelismo didattico efficace: l'artista minimalista ha isolato e accostato forme pure di colori primari e secondari, in modo analogo a come un computer gestisce i dati di un'immagine separando lo spazio cromatico nei suoi canali fondamentali.

Se isoliamo i tre canali otteniamo tre immagini monocromatiche, ossia `img(:,:,1|2|3)` per i canali `R|G|B`. Ciascuna immagine rappresenta l'intensità della relativa componente del colore.

+ *Componente Rossa:* `img(:,:,1)` rappresenta l'intensità del canale rosso.

  Vediamo come la componente rossa dell'immagine a colori sia rappresentata come un'immagine monocromatica, in cui le tonalità di grigio indicano l'intensità della componente rossa in ciascun pixel.

  Siccome l'immagine di partenza presenta tre colori, la componente rossa mostra in chiaro l'area in cui il rosso è presente, mentre le aree prive di rosso appaiono scure. Il rosso puro ha intensità massima, pari a $255$, e quindi appare bianco nell'immagine monocromatica. L'area senza componente rossa, come quelle blu, appaiono invece nere. L' area verdie è grigio scuro perchè contengono una piccola componente rossa, indicando che il verde presente nell'immagine non è completamente puro.

  #figure(
  image("images/componente_R.png", width: 80%),
  caption: [Componente Rossa dell'immagine a colori, rappresentata come immagine monocromatica]
  )

+ *Componente Verde:* `img(:,:,2)` rappresenta l'intensità del canale verde.

  La componente verde mostra in un colore vicino al nero nelle aree in cui il verde è presente in bassisima percentuale come quella blu, ed è completametne nero nell'area rossa. Al contrario, l'area contenente il verde risulta più chiare. In particolare, il verde dell'immagine è  grigio chiaro siccome la suaintensità è elevata ma non massima, indicando che il colore non è completamente puro e che è presente anche una componente degli altri canali.

  #figure(
  image("images/componente_V.png", width: 80%),
  caption: [Componente Verde dell'immagine a colori, rappresentata come immagine monocromatica]
  )

+ *Componente Blu:* `img(:,:,3)` rappresenta l'intensità del canale blu.

  La componente blu mostra in nero le aree in cui il blu è assente, come quelle rosse e verdi. L'area contenente blu risulta invece più chiara. Se una regione appare grigio chiaro, significa che la componente blu ha un'intensità elevata, ma non necessariamente massima. Questo permette di capire che il colore originale non è costituito esclusivamente dalla componente blu, ma dalla combinazione di più componenti RGB.

  #figure(
  image("images/componente_B.png", width: 80%),
  caption: [Componente Blu dell'immagine a colori, rappresentata come immagine monocromatica]
  )


=== Spazio colore HSI, HSV, HSL ... 
Gli spazi RGB (e CMYK) sono stati concepiti in funzione dei dispositivi di visualizzazione
(monitor e stampanti), ma non rispecchiano affatto la nostra percezione.

Un modello alternativo molto più vicino al nostro modo di “vedere” i colori sono i
modelli HSL (Hue, Saturation, Lightness), HSI (Hue, Saturation and Intensity), o HSV (Hue,
Saturation and value).

I modelli HSI o HSV vengono spesso usati nell’ambito dell’analisi di immagini.

  #figure(
  image("images/spazi_colore_H.png", width: 100%),
  caption: [Rappresentazione grafica dello spazio colore HSI, HSV e HSL, che si basano sulle componenti di tonalità (Hue), saturazione (Saturation) e luminosità o intensità (Lightness/Value)]
  )

== Occupazione in memoria, formati e compressione di un'immagine digitale

La quantità di memoria necessaria per memorizzare un'immagine digitale dipende dal numero di pixel, dal numero di bande e dal numero di bit utilizzati per rappresentare ciascun componente.

=== Occupazione in memoria
Consideriamo un'immagine composta da $M times N$ pixel, con $K$ bande e $b$ bit per ogni componente. L'occupazione in memoria è quindi:

#align(center, $O = M dot N dot K dot b " bit"$)

Il numero di livelli di intensità rappresentabili con $b$ bit è:

#align(center, $L = 2^b$)

da cui:

#align(center, $b = log_2(L)$)

e quindi:

#align(center, $O = M dot N dot K dot log_2(L) " bit"$)

Nel caso di un'immagine a livelli di grigio è presente una sola banda, quindi $K=1$ e l'occupazione è:

#align(center, $O = M dot N dot b " bit"$)

Nel caso di un'immagine a colori RGB sono invece presenti tre bande, una per ciascuna componente *Red*, *Green* e *Blue*, quindi $K=3$ e:

#align(center, $O = M dot N dot 3 dot b " bit"$)

#figure(
image("images/occupazione_memoria.png", width: 100%),
caption: [Calcolo dell'occupazione in memoria di un'immagine digitale, considerando il numero di pixel e il numero di bit per componente, sia per immagini a livelli di grigio sia per immagini a colori RGB]
)

=== Formati e compressione

Le immagini digitali devono essere memorizzate e scambiate utilizzando formati standard. I principali formati possono essere suddivisi in due categorie, in base al tipo di compressione utilizzata: 
- Compressione *lossless*, cioè senza perdita di informazioni
- Compressione *lossy*, cioè con perdita di informazioni.

La **compressione *lossless*** permette di ridurre la quantità di dati senza perdere informazioni: l'immagine può infatti essere ricostruita perfettamente a partire dal file compresso. È particolarmente utilizzata quando è necessaria una fedeltà assoluta all'immagine originale, ad esempio in ambito scientifico, medico o negli archivi digitali.

Tra i principali formati che possono utilizzare una compressione *lossless* troviamo **BMP**, **PNG** e **TIFF**. Il formato PNG è particolarmente utilizzato per la grafica e per le immagini che richiedono trasparenze, mentre il TIFF è comune nell'editing professionale, nella scansione e nella stampa di alta qualità. Anche il GIF utilizza una compressione senza perdita, ma è limitato a una tavolozza di 256 colori ed è quindi adatto soprattutto a immagini semplici e animazioni.

La **compressione *lossy***, invece, riduce maggiormente la quantità di dati eliminando parte dell'informazione considerata meno importante dal punto di vista percettivo. Un esempio molto comune è il formato **JPEG**, particolarmente utilizzato per le fotografie, il web e tutti quei casi in cui è importante ridurre le dimensioni del file.

Il vantaggio principale della compressione *lossy* è una drastica riduzione della dimensione del file, a fronte però di una perdita di qualità. All'aumentare del **fattore di compressione**, il file diventa progressivamente più piccolo, ma nell'immagine decompressa possono comparire **artefatti visivi**, come blocchi, aloni e perdita di dettaglio.

Il formato scelto influisce quindi sulla **dimensione del file**, sulla **qualità percepita dell'immagine** e sul **tempo necessario per l'elaborazione e la trasmissione**. Il compromesso ottimale dipende dall'applicazione e dalle risorse di memoria e di rete disponibili.

Alcuni formati più recenti, come **HEIC** e **WebP**, permettono di ottenere una compressione più efficiente rispetto ai formati tradizionali, mantenendo una qualità comparabile a parità di dimensione del file.

In generale, si utilizza un formato **lossless** quando è necessaria la massima fedeltà all'immagine originale, mentre si preferisce un formato **lossy** quando è accettabile una certa perdita percettiva in cambio di un significativo risparmio di memoria e banda.

Un'importante operazione di elaborazione delle immagini consiste inoltre nella **rimozione degli artefatti introdotti dalla compressione**, con l'obiettivo di restaurare, per quanto possibile, l'immagine originale.
