= Binarizzazione

In numerosissime applicazioni le immagini da elaborare sono intrinsecamente binarie: l’immagine “ideale” della scena è costituita da due soli livelli di grigio significativi, un livello chiaro ed un livello scuro. 

Tipico esempio un testo dattiloscritto o manoscritto.

Spesso però in acquisizione si ottiene un’immagine che occupa una porzione
significativa dell’intervallo dei livelli di grigio disponibili.

Le principali ragioni della comparsa di questi livelli spuri sono: l’illuminazione non perfettamente omogenea; il rumore di acquisizione, la non uniformità del sensore, la risoluzione.

Per “binarizzazione dell’immagine”, intendiamo la trasformazione dell’immagine a livelli di grigio in un’immagine a due soli livelli (immagine binaria) mantenendo il contenuto informativo fondamentale della scena.

La binarizzazione non riesce a dirci il numero di oggetti, né a distinguere tra oggetti e sfondo, ma ci permette di separare le due classi di pixel (oggetti e sfondo) in modo da poterle trattare separatamente.

#figure(
image("images/istogrammi_b.png", width: 40%),
caption: [Istrogrammi di due e tre modi dominanti]
)

L’istoramma (a) presenta due modi dominanti.

L’istoramma (b) presenta tre modi dominanti.

L'istrogramma b pottrebbe anche non avere 3 classi, ma uno sfondo scruo e un oggetto chiero, o il viceversa, e un flash che provoca una zona altamente bianca che non è parte dell'oggetto, ma un artefatto della scena.  

In Binarizzazione, si assume che:
- i pixel dell’immagine possano appartenere solo a due classi(sfondo, oggetti di interesse)
- il livello di grigio dei pixel permetta di discriminare le due classi

Allora è possibile segmentare l’immagine mediante una soglia T.

Diversi valori di T determineranno un diverso assegnamento dei pixel dell’immagine alle due classi.

Il risultato dipende fortemente dall’immagine (proprietà degli oggetti e condizioni di illuminazione) 

== Sogliatura

Il successo del processo di binarizzazione dipende dalla separazione dei modi (picchi)
dell’istogramma.

I fattori principali che determinano la forma dell’istogramma sono:
- Il rumore di acquisizione;
- L’uniformità dell’illuminazione;
- Le proprietà di riflettanza dell’immagine;
- Le dimensioni degli oggetti nella scena.
#figure(
image("images/rumore_acq.png", width: 80%),
caption: [Istrogrammi con rumore di acquisizione]
)

=== Rumore e sogliatura

Il rumore può rovinare gli istogrami, mischiandosi con i livelli di grigio del sfondo e dell'oggetto, e uniformare su tutto il range dinamico i livelli di grigio, rendendo difficile la sogliatura.

Una soluzione è il filtraggio dell’immagine prima della sogliatura, per ridurre il rumore.

L'immagine mostra come l'appliaccazione di un filtro finestra costante (media) riduca il rumore di acquisizione, su un'immagine con poco rumore, porti alla creazione di un istogramma con tre modi dominanti, generando una nuova classe che non esisteva nell'immagine originale, ma che è un artefatto del filtraggio:
#figure(
image("images/istogrammi_rumore.png", width: 80%),
caption: [Istrogrammi con rumore di acquisizione rimosso con filtraggio]
)
sarebbe stato piu consono un filtro mediano, che preserva i bordi e non genera nuovi modi dominanti.

Un altra soluzione è quella di non considare il pixel isolato, ma usare delle finestre di classificazione e labgling del livello di grigio medio.

=== Sogliatura interattiva 

La sogliatura interattiva non ha una soglia globale, dipende da immagine a immagine.

I risultato dipende fortemente dalle proprietà degli oggetti, dalle condizioni di
illuminazione. 

#figure(
image("images/threshold_chiavi.png", width: 50%),
caption: [Sogliatura interattiva al variare del valore della soglia]
)

E' possibile determinare la soglia ottimale automaticamente e manualmente?

L’immagine:

#figure(
image("images/sogliatura.png", width: 50%),
caption: [La sogliatura di questa immagine non è possibile con una soglia globale]
)


è intrinsecamente binaria ma a causa della forte variazione dell’illuminazione nella scena i valori di intensità non sono nettamente distinti nell’istogramma.

Quindi questa immagine non e’ binarizzabile con una soglia globale.

Comunque questa venga determinata: manualmente o automaticamente 

=== Sogliatura automatica

Analizzando l’istogramma è possibile determinare automaticamente la soglia per la binarizzazione.

Alcuni vantaggi associati all’impiego di un algoritmo di soglia automatica rispetto alla scelta manuale della soglia sono:
- La scelta manuale della soglia richiedere tempo.
- La scelta manuale e’ soggettiva.
- La determinazione automatica permette di automatizzare il processo anche adattandosi a possibili variazioni dell’illuminazione.
- Un possibile limite può essere il costo computazionale.
- Un secondo, e forse più importante limite, è che non abbiamo una verifica del risultato.

Vogliamo trovare $T$  automaticamente:

  $ g(x,y) = cases(
    1 quad "se " f(x,y) > T,
    0 quad "se " f(x,y) <= T
  ) $

Nella sua forma piu' generale si puo' esprimere cosi':


$ T = T[x, y, p(x,y), f(x,y)] $


- Dove p(x,y) rappresenta una proprietà locale del pixel considerato.

- La soglia è detta #text(fill: red)[globale] se T dipende solo da f(x,y),
- la soglia è detta #text(fill: red)[locale] se dipende sia f(x,y) che da p(x,y)
- la soglia e' detta #text(fill: red)[dinamica] se dipende da (x,y)

==== Metodo della media

#figure(
image("images/sogliatura_automatica.png", width: 50%),
caption: [Sogliatura automatica tramite media dei valori di grigio dell'istogramma]
)

La soglia T è la media fra il massimo e il i minimo dei valori di grigio dell’immagine. 

Si basa sul presupposto che, grosso modo, metà dei pixel appartenga all’oggetto e metà allo sfondo

Tuttavia se i valori di nero sono molto maggiori di quelli di bianco, la soglia sarà troppo bassa e viceversa.

==== Metodo del P-tile

Col metodo del P-tile si assume nota l’area o la percentuale dell’immagine occupata dagli oggetti e sceglie la soglia in base a tale valore.

#figure(
image("images/p-tile.png", width: 50%),
caption: [Sogliatura automatica tramite P-tile]
)

Solitamente usato per segmentare pagine di testo(caratteri/sfondo).

==== Metodo della sogliatura iterativa iterativa
Raffinamento iterativo del valore di soglia:
+ Si seleziona una soglia T (eg. valore medio).
+ Si segmenta l’immagine in base a T.
+ Si calcola il valore medio delle due classi/regioni (m1, m2)
+ Si seleziona una nuova soglia 

$ T= (m_1 + m_2)/25 $

+ Si ripetono i passi 2, 3, 4 fino a quando i valori medi sistabilizzano.

#figure(
image("images/sogliatura_iter.png", width: 40%),
caption: [Sogliatura automatica tramite iterazione]
)

==== Metod della sogliature ad isteresi
Si usa una soglia $T_1$ per estrarre il nucleo dell’oggetto.

La segmentazione viene raffinata tramite un’altra soglia 
$T_2>T_1$
  + Si selezionano 2 soglie $T_1,T_2$ con $T_2>T_1$
  + Si partiziona l’immagine in 3 classi:
    
    $R_1$, contenente i pixel con livello di grigio =< $T_1$.

    $R_2$, contenente i pixel con $T_1$< livello di grigio < $T_2$.

    $R_3$, contenente i pixel con livello di grigio >= $T_2$.
  + Si visita ogni pixel (x,y) di $R_2$ e se ha un vicino (w,z) in $R_1$, allora si assegna (x,y) ad $R_1$.
  + Si ripete (3) finche’ non ci sono più pixel da riassegnare.
  + I pixel (x,y) rimasti in $R_2$ vengono assegnati alla classe $R_3$

==== Sogliatura automatica - Metodo di Otsu (1979)

*Idea di base:* Suddividere i pixel dell'immagine in due gruppi omogenei, cercando il valore di soglia $t$ che minimizza la *varianza intra-gruppo* $sigma_W^2$.

Definiamo le probabilità che un pixel appartenga a uno dei due gruppi:
$ q_1(t) = sum_(i=1)^t p(i)  quad "e" quad  q_2(t) = sum_(i=t+1)^L p(i) $

Medie e varianze dei due gruppi:
$ mu_1(t) = sum_(i=1)^t (i p(i)) / q_1(t) quad &, quad sigma_1^2(t) = sum_(i=1)^t ((i - mu_1(t))^2 p(i)) / q_1(t) \
  mu_2(t) = sum_(i=t+1)^L (i p(i)) / q_2(t) quad &, quad sigma_2^2(t) = sum_(i=t+1)^L ((i - mu_2(t))^2 p(i)) / q_2(t) $

La *varianza intra-gruppo* da minimizzare è:
$ sigma_W^2(t) = q_1(t)sigma_1^2(t) + q_2(t)sigma_2^2(t) $

Tuttavia, calcolare tutte le varianze per ogni livello di grigio è computazionalmente oneroso. Si introduce quindi la *varianza inter-gruppo* $sigma_B^2$.
Sapendo che la varianza totale $sigma^2$ è indipendente da $t$:
$ sigma^2 = sigma_W^2(t) + sigma_B^2(t) $

Ne consegue che *minimizzare $sigma_W^2$ equivale a massimizzare $sigma_B^2$*, il che è molto più vantaggioso perché richiede meno calcoli:
$ sigma_B^2(t) = q_1(t)(1 - q_1(t))(mu_1(t) - mu_2(t))^2 $

La ricerca del valore $t$ che massimizza $sigma_B^2$ richiede solo $q_1(t)$, $mu_1(t)$ e $mu_2(t)$, che possono essere calcolati in modo efficiente tramite queste relazioni ricorsive:

#align(center)[
  #box(stroke: black + 1pt, inset: 10pt)[
    $ q_1(t+1) &= q_1(t) + p(t+1) \
      mu_1(t+1) &= (q_1(t)mu_1(t) + (t+1)p(t+1)) / q_1(t+1) \
      mu_2(t+1) &= (mu - q_1(t+1)mu_1(t+1)) / (1 - q_1(t+1)) $
  ]
]

#figure(
image("images/otsu.png", width: 50%),
caption: [Sogliatura automatica tramite metodo di Otsu]
)

=== Prefiltraggio e sogliatura

Prendiamo gli istogrammi in figura:
#figure(
image("images/prefiltering.png", width: 50%),
caption: [Prefiltraggio e sogliatura]
)

Cosa dobbiamo filtrare? L’immagine o l’istogramma?

Siccome il rumore è correlato spazialmente, e non rispetto ai livelli di grigio, è più efficace filtrare l’immagine prima della sogliatura.

In base al rumore presente nell’immagine, si può scegliere un filtro più o meno aggressivo.

Tentiamo di binarizzare l'immagine sopra analizzata che presenta rumore salt and pepper aggressivo:

#figure(
image("images/prefiltering_2.png", width: 50%),
caption: [Prefiltraggio e sogliatura]
)

l'immagine è effettivametne binarizzata all'occhio umano, ma a livello di classi il rumore salt non scompare.

Se prima applichiamo un filtro gaussiano(in quanto gli edge non sono sfuocati) e poi sogliamo, otteniamo un risultato migliore, l'istogramma ha due modi dominanti e la binarizzazione è più efficace.

=== Compensazione dello sfondo

Se le condizioni di illuminazione non sono uniformi bisogna effettuare una compensazione
dello sfondo:
+ Acquisizione di un’immagine dello sfondo (senza oggetti) e se non disponbiile uso una funzione di generazione di uno sfondo gradiente che copre tutto il range dinamico.
+ Faccio il prodotto convolutivo dell’immagine con lo sfondo stimato così da ottenere un’immagine con illuminazione uniforme e quindi binarizzabile.

#figure(
image("images/compensazione_sfondo.png", width: 50%),
caption: [Compensazione dello sfondo]
)

=== Correzione puntuale dell'illuminazione

Le cause di degradazione in un'immagine possono essere molteplici:
- L'illuminazione della scena può non essere uniforme.
- L'ottica può attenuare maggiormente la luce in certe zone.
- I sensori possono essere non perfettamente omogenei in sensitività.

Se la degradazione dell'immagine è di natura *sistematica*, possiamo procedere come segue. Definiamo:
- $g(i,j)$: immagine ideale (non degradata)
- $e(i,j)$: descrive il cambiamento rispetto al sistema ideale
- $f(i,j)$: immagine degradata

Il modello di degradazione è dato da:
$ f(i,j) = e(i,j) g(i,j) $

La componente $e(i,j)$ può essere stimata se si acquisisce un'immagine costante di cui si conosce la luminosità (brightness) $C$:
$ f_c(i,j) = e(i,j) C quad => quad e(i,j) = f_c(i,j) / C $

Sostituendo, possiamo ricavare l'immagine ideale $g(i,j)$:
$ g(i,j) = f(i,j) / e(i,j) = (f(i,j) C) / f_c(i,j) $

*Nota bene:* Questo approccio è applicabile *solo* se la degradazione è stabile e il sistema risulta calibrabile.

== Sogliatura automatica - locale

Nella sogliatura locale, la soglia T dipende da una proprietà locale del pixel considerato.

Si procede a dividere l’immagine in finestre di dimensione fissa, e per ogni finestra si calcola la soglia T in base ai valori di grigio dei pixel contenuti nella finestra:
#figure(
image("images/sogliatura_locale.png", width: 50%),
caption: [Sogliatura locale]
)

Metodo iterativo e di applicati a immagine con rumore non ha un ottimo risultato, anzi introduce più rumore su sfondo e in caso sul foreground.

Se applichiamo invece otsu usando la sogliatura locale, otteniamo un risultato notevolmente migliore.

Tuttavia abbiamo fatto due assunzioni:
+ Sfondo omogeneo, quindi la soglia locale è valida per tutta la finestra.
+ La finestra era sufficientemente grande da contenere un numero significativo di pixel, ma non troppo grande da includere più oggetti, ma abbastanza da poter individuare qualitivamente le due classi. 

  Qui invece alcune finstre erano troppo piccole e quindi non contenevano un numero sufficiente di pixel per poter individuare le due classi.

L'immagine sotto mostra quanto quelle assunzioni erano quasi essenziali:

#figure(
image("images/sogliatura_locale_2.png", width: 50%),
caption: [Sogliatura locale]
)

Otsu rischia di scambiare una classe minorotiaria localmente con del rumore.

Una possibile soluzione al problema consiste nell’assegnare il valore di soglia determinato per il blocco esclusivamente al punto centrale del blocco, e ricavare poi la soglia per tutti gli altri pixel dell’immagine mediante un procedimento di interpolazione. 

In questo caso la soglia viene ad essere una funzione del punto, T = T(x, y).

Spesso, per ottenere una funzione T = T(x, y) maggiormente regolare si adotta una suddivisione dell’immagine in blocchi parzialmente sovrapposti (“overlapped partitioning ”).

La funzione T = T(x, y) può essere ricavata a partire dai valori assegnati ai punti centrali di ogni blocco mediante interpolazione bilineare:

#figure(
image("images/sogliatura_locale_3.png", width: 50%),
caption: [Sogliatura locale e interpolazione bilineare]
)

Se lo sfondo aumenta gradualmente dal nero al bianco verticalmente, e la soglia T viene calcolata localmente su finestre verticali, allora la soglia T(x,y) sarà una funzione crescente di y.

Per questa soluzione dobbiamo prima effettuare  una compensazione dello sfondo, e poi applicare la sogliatura locale.

#figure(
image("images/sogliatura_locale_4.png", width: 50%),
caption: [Sogliatura locale e compensazione dello sfondo]
)

La possibilità di una valida selezione della soglia può essere incrementata se si riesce a ricondurre l’istogramma ad esibire picchi alti e stretti, separati da valli profonde.

Diversi approcci in tale direzione prendono in considerazione l’uso delle informazioni che possono essere tratte da una immagine gradiente mettendole in relazione alle dimensioni (attese) degli oggetti e dello sfondo (i.e. se si puo’ usare una
base di conoscenza).

#figure(
image("images/segmentazione_K.png", width: 50%),
caption: [Pipeline si analisi delle immagini con focus sulla segmentazione e la Knowledge base]
)

Prendiamo un'immagine di un bosone con rumore:

#figure(
image("images/sogliatura_locale_5.png", width: 50%),
caption: [Sogliatura locale e maschera media per ridurre il rumore]
)

e applichiamo Otsu per effettuare la sogliatura locale. Otteniamo però un risultato molto rumoroso, con numerosi pixel classificati erroneamente.

Procediamo allora ad applicare una *maschera media* all'immagine e calcoliamo nuovamente l'istogramma. Rispetto al caso precedente, senza filtraggio, il picco relativo ai livelli di grigio risulta molto più stretto e alto.

Questo è dovuto all'effetto del filtraggio medio, che riduce il rumore e quindi la dispersione dei livelli di grigio.

Tuttavia, il risultato della sogliatura locale con Otsu non è ottimale e può risultare addirittura peggiore rispetto al caso senza filtraggio. Questo accade perché la sogliatura locale con Otsu dipende fortemente dalle caratteristiche statistiche locali dell'immagine e, nel nostro caso, il filtraggio medio non è sufficiente a preservare le informazioni necessarie per distinguere correttamente le due classi.

Il problema è particolarmente evidente perché il bosone è molto piccolo rispetto alla dimensione della maschera. La maschera media finisce quindi per coinvolgere molti pixel dello sfondo insieme a pochi pixel appartenenti al bosone, facendo sì che i loro livelli di grigio vengano mediati e resi più simili.

Di conseguenza, la differenza tra le due classi si riduce proprio nelle regioni in cui sarebbe necessario distinguerle. Otsu, basandosi sulla distribuzione dei livelli di grigio nella finestra locale, trova quindi una separazione poco efficace tra bosone e sfondo.

Il risultato finale è un'immagine ancora molto rumorosa e con una binarizzazione non corretta.

Spesso gli istogrammi non sono spiccatamente bimodali.

Se sappiamo che gli oggetti di interesse occupano circa la stessa area dello sfondo... …allora possiamo escludere il pixel di alto gradiente.

Così che i pixel di gradiente basso, che sono la maggior parte, saranno o da una parte o dall’altra, e quindi l’istogramma sarà bimodale.

Infatti togliendo i pixel di alto gradiente:

#figure(
image("images/sogliatura_locale_6.png", width: 70%),
caption: [Sogliatura locale e maschera media per ridurre il rumore e rimuovere i pixel di alto gradiente]
)

l’istogramma diventa più spiccatamente bimodale e la sogliatura locale con Otsu produce un risultato molto migliore.

Se gli oggetto occupano una piccola area rispetto allo sfondo … allora costruiamo un istogramma dei soli pixel ad alto gradiente

Ora l’area degli oggetti e’ molto piccola, ma abbiamo problemi nel definire la soglia.

Allora calcoliamo l’istogramma relativo solo a ai pixel di alto gradiente che sono meno dipendenti dalle dimensioni degli oggetti:

#figure(
image("images/sogliatura_locale_7.png", width: 70%),
caption: [Sogliatura locale e maschera media per ridurre il rumore e tenere solo i pixel di alto gradiente]
)

== Sogliatura locale adattiva

Posso avere una soglia distinta per ogni pixel dell’immagine il cui valore dipende delle caratteristiche dell’immagine in un blocco di dimensione opportuna centrato nel pixel.

Sussiste il problema della dimensione del blocco. 

Vengono scelti generalmente blocchi piccoli (5x5, 7x7, 9x9, . . . ) al fine di limitare il carico computazionale dell’elaborazione.

Per limitare il carico computazionale, si adotta generalmente un metodo semplice per la determinazione automatica della soglia.

L’uso di una soglia locale e’ particolarmente adeguato per immagini in cui c’è un’alta probabilità che in un blocco piccolo siano presenti sia pixel dell’oggetto sia pixel dello sfondo. 

Applichiamo l'algoritmo di sogliatura locale adattiva a un'immagine con illuminazione non uniforme:

#figure(
image("images/sogliatura_adattiva.png", width: 70%),
caption: [Sogliatura locale adattiva]
)

Il testo viene binarizzato correttamente, ma il rumore di fondo non viene rimosso in quanto lo sfondo non è omogeneo.

Se dividessi l'immagine in blocchi più piccoli e effettuassi la sogliatura locale adattiva in base alla varianza locale dei livelli di grigio, potrei ottenere un risultato migliore, ma a costo di un aumento significativo del carico computazionale.

Faccio passare poi un optical character recognition (OCR) nella zona di testo per leggere il testo binarizzato.

