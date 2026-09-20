= Segmentazione di immagini a colori

Ogni banda colore RGB è considerata una immagine a livelli di grigio. 

Si usano le tecniche messe a punto per le immagini a livell odi grigio. 

Il risultato finale è l’intersezione delle singole segmentazioni.

Si possono creare regioni spurie

RGB non è uno spazio ottimale.

== Metodi di segmentazione 

+ Si smussa l’istogramma.
+ Si determinano i picchi più elevati dell'istogramma H che sono distanti tra loro per almeno una certa quantità.
+ Si usa il punto più basso tra fra i picchi come soglia.

La distanza tra picco e valle è ignorata, è un approccio generalizzabile al caso di n oggetti.

=== Smoothing sequenziale dell’istogramma 

Lo smoothing viene eseguito per mezzo di una convoluzione tra la sequenza originale h(i) e quella di smoothing S(k). 

L’istogramma smussato è ottenuto con la seguente formula:

$ s(j) = 1/L quad "per" 0 <= j < L $

$ h_S(i) = sum_(k=0)^(L-1) S(k) dot h(i-k) $

#figure(
image("images/smooth_isto.png", width: 40%),
caption: [Smoothing sequenziale dell’istogramma]
)

=== Smoothing gaussiano dell’istogramma

Consente di “levigare” un istogramma applicando ad esso una convoluzione con una distribuzione gaussiana:

$ F(x, tau) = sum_(u=0)^"Max" f(u) 1/(sqrt(2pi)tau) dot e^(-(x-u)^2/(2 tau^2)) $


Possiamo usare la derivata prima per identificare i picchi e le valli dell’istogramma smussato.

Se nell'intorno di uno zero il segno della derivata varia da negativo a positivo,
allora tale punto identifica una valle, altrimenti un picco.


#figure(
image("images/zero_crossing.png", width: 40%),
caption: [Smoothing gaussiano dell’istogramma vs derivata prima]
)

Se nell’intorno di uno zero della derivata seconda si ha una variazione
di segno da positivo a negativo, essa individua una valle sinistra;
viceversa, se si ha una variazione da segno negativo a positivo,
si è localizzata una valle destra.

Per ogni coppia di valli, sinistra e destra, si calcolano i valori dell’istogramma originale per i punti tra esse compresi e si sceglie come locazione del picco il punto per cui l’altezza dell’istogramma è massima

#figure(
image("images/zero_crossing_2.png", width: 40%),
caption: [Smoothing gaussiano dell’istogramma vs derivata seconda]
)

=== Scale space dell'istogramma

Dato un segnale continuo x, lo scale-space ad esso associato è definito
come uno spazio bidimensionale rappresentato dalla seguente funzione
al variare di $tau$:

$ F(x, tau) = f(x) * g(x, tau) = integral_(-oo)^(+oo) f(u) 1 / (sqrt(2 pi) tau) dot e^(-(x-u)^2 / (2 tau^2)) d u $

Una "fetta" dello scale-space per $tau=tau_0$ corrisponde al segnale
smussato con una funzione gaussiana di deviazione standard $tau_0$.

#figure(
image("images/scale_space.png", width: 60%),
caption: [Scale space dell'istogramma]
)


Di solito non si visualizza direttamente lo scale-space di un segnale;
si rappresenta invece un'immagine binaria costituita dagli zero-crossing
della derivata prima o della derivata seconda nello scale-space.

#figure(
image("images/scale_space_2.png", width: 60%),
caption: [Scale space dell'istogramma con zero-crossing della derivata prima e seconda]
)


Tale rappresentazioni sono dette "fingerprint".
Gli zero-crossing sono i punti in cui la derivata prima o
seconda del segnale continuo si annullano. 

Esiste un'altra specifica motivazione per cui si utilizza il kernel gaussiano: la stabilità degli zero-crossing della derivata del segnale convoluto, cioè al decrescere di $tau$ possono comparire nuovi zero-crossing nel "fingerprint" dello scale-space, senza che quelli già esistenti scompaiano. 

#figure(
image("images/scale_space_3.png", width: 60%),
caption: [Scale space dell'istogramma con zero-crossing della derivata prima e seconda e individuazione dei picchi e delle valli]
)

Solo la convoluzione con una distribuzione gaussiana soddisfa questa condizione. 

Lo smoothing gaussiano produce due effetti:
- una semplificazione qualitativa
- ed una distorsione della funzione operata.

Quest'ultimo è un inconveniente che può essere superato grazie
ad una tecnica che prende il nome di "Coarse to Fine Tracking".

Questa prevede che l'identificazione di un certo evento, picco o
valle o cambio di concavità, avvenga con l'utilizzo di una scala
grossolana (alto), mentre la localizzazione, che fissa la corretta
posizione degli zero-crossing, è determinato dall'inseguimento
("tracking") del contorno
di uno zero, a partire dai punti individuati alla scala "grezza",
fino ai corrispondenti che giacciono sul piano fissato da $tau=1$. 

Una "fetta" dello scale-space per $tau=tau_0$ corrisponde al segnale smussato con una funzione gaussiana di deviazione standard $tau_0$.

== Modelli del colore

Lo scopo di un modello del colore è di consentirne la rappresentazione con
modalità standardizzate, che fanno normalmente riferimento ad un
sistema di coordinate 3-D, o meglio ad un suo sotto-spazio, nel quale
ogni colore è rappresentato da un punto.

I modelli del colore più utilizzati in image processing sono orientati o
all’hardware (RGB, CMY), alla trasmissione (YUV, YIQ) e compressione
(YCbCr), ed alla elaborazione “intuitiva” (HSI, HSV, ...).


Problema: troppi modelli, nomi spesso ambigui, differenti versioni dello
stesso modello. 

Caratteristiche in base alle quali scegliere il modello colore:
+ Indipendenza dal dispositivo
+ Uniformita’ percettiva
+ Linerita’ vs .Non-linearita’
+ Presenza di singolarità
+ Costo della trasformazione
+ Intuitività delle coordinate
+ Robustezza ai cambiamenti nelle condizioni di imaging

Le rappresentazioni del tipo HSI si prestano bene a segmentazioni basate sul valore della tinta, o della tinta e della saturazione.

#figure(
image("images/HSI_4.png", width: 30%),
caption: [Rappresentazione del cilindro HSI]
)

La tinta è una grandezza ciclica, quindi la distanza tra due tinte deve essere calcolata come la distanza più breve lungo il cerchio.

La tinta (hue) e’ una grandezza angolare, per garantire la corretta
localizzazione dei picchi nell’istogramma solitamente si analizzano
congiuntamente due cicli concatenando due istogrammi della tinta.

#figure(
image("images/tinta_ciclica.png", width: 35%),
caption: [Rappresentazione della tinta come grandezza ciclica]
)

Per ridurre l’effetto dell’illuminazione, talvolta e’ utile NON usare l’Intensita’ (Lightness, value, ...) 

#figure(
image("images/tinta.png", width: 35%),
caption: [Rappresentazione della tinta come grandezza ciclica]
)

quindi è meglio non lavorare in RGB, ma in HSI, HSV, HSL.

== Segmentazione nello spazio delle caratteristiche

Si assume che cluster omogenei nello spazio delle caratteristiche corrispondano a regioni omogenee nell’immagine.

I principali metodi sono:
+ Quantizzazione (vedi lezioni separata)
+ Analisi ricorsiva degli istogrammi
+ Clustering
+ Classificazione (vedremo in seguito)

=== Quantizzazione dei colori

Come la risoluzione spaziale anche la risoluzione cromatica è un compromesso costo prestazioni:
- Non sempre è necessario avere a disposizione tutti i colori delle immagini true-color (24 bit per pixel,8 per ogni canale), specie in applicazioni tipiche della grafica.
- E’ possibile risparmiare spazio di memorizzazione e ridurre il carico computazionale, riducendo il numero di colori.
- Per ridurre il numero di livelli di colore: 
  - Si usano meno bit per banda (es. 5-5-5 o 5-6-5 nel caso dell’hicolor a 15 e 16 bit rispettivamente) 
  - Si usa una look-up table (mappa di colori): si sceglie un numero finito di colori (es. 256) memorizzati su una tabella ed il valore del pixel e’ un puntatore a tale tabella che contiene terne RGB
  - L’elenco dei colori disponibili è chiamato palette


Per passare da 24 a 8 bit si si usano 3 bit per il rosso, 3 per il verde e 2 per il blue(chiameremo questa quantizzazione 3-3-2).

#figure(
image("images/byte.png", width: 35%),
caption: [Rappresentazione di un byte come combinazione di 3 bit per il rosso, 3 per il verde e 2 per il blue]
)

Se riduco semplicemente il numero di bit per banda, ottengo una quantizzazione uniforme, ma non ottimale:
#figure(
image("images/shreck.png", width: 35%),
caption: [Quantizzazione per bande colore con 3 bit per il rosso, 3 per il verde e 2 per il blue]
)

in quanto non ottengo una distribuzione uniforme dei colori nell’immagine quantizzata.

Un altra possibilità è quella dividere lo spazio colore in regioni di uguale volume, e rappresento i colori dell'immagine usando una palette fissa di colori(come GIF)

#figure(
image("images/tiff.png", width: 40%),
caption: [Clasica immagine di donna cinese]
)

se quantifichiamo con 4 bit per canale, abbiamo un totale di 64

#figure(
image("images/tiff_2.png", width: 40%),
caption: [Clasica immagine di donna cinese quantizzata con 4 bit per canale, per un totale di 64 colori]
)

oppure possiamo quantizzare convertendo l'immagine nello spazio colore HSV mantenendo 64 colori

#figure(
image("images/tiff_3.png", width: 55%),
caption: [Clasica immagine di donna cinese quantizzata nello spazio colore HSV mantenendo 64 colori]
)


e poi 11 colori:

#figure(
image("images/tiff_4.png", width: 50%),
caption: [Clasica immagine di donna cinese quantizzata nello spazio colore HSV mantenendo 11 colori]
)

tra tutte queste quantizzazioni, la scelta migliore dipende dall'applicazione.

L'ultima quantizzazione è molto comoda come pre-processing per la segmentazione, in quanto riduce il numero di colori e quindi il numero di picchi nell'istogramma.

Per quantizzare con coscienza:
+ Si estraggono delle opportune statistiche dall’immagine
+ Si definiscono i colori della palette in base a queste statistiche
+ Si mappano i colori dell’immagine su i colori della palette
+ Si ridisegna l’immagine con i colori quantizzati 

Un esempio di algoritmo adattivo è l'Algoritmo Median Cut Algorithm (Paul Heckbert, 1980):

+ Si calcola l’istogramma tridimensionale dei colori contenuti nell’immagine;
+ Si trova il minimo parallelepipedo orientato come gli assi che contenga tutti i colori
+ Si sceglie la direzione più lunga del box e si taglia nel punto che lascia (circa) lo stesso numero di elementi nelle due metà (taglio mediano)
+ Si ripete il taglio del box con più elementi (o il più grande come volume) fino a quando non si sono ottenuti tanti box quanti i colori richiesti.

+ I colori rappresentativi saranno dati dalla media dei colori inclusi nel box. 

+ Si assegnano i colori della palette all’immagine 

Solitamente la metrica e’ distanza euclidea nello spazio RGB, che sappiamo non essere percettivamente uniforme

=== Anaslisi ricorsiva degli istogrammi

+ Si calcola l'istogramma
+ Si selezionano i picchi più significativi
+ Si creano delle immagini binarie corrispondenti ai picchi (se esistono più picchi, più immagini vengono messe in stack)
+ Si filtrano le immagini binarie per ridurre il rumore
+ Si mettono le immagini nello stack per l'analisi ricorsiva
+ L'analisi dell'istogramma si arresta quando l'istogramma ha un solo picco.
+ L'algoritmo si arresta quando lo stack è vuoto.

#figure(
image("images/stack_isto.png", width: 70%),
caption: [Caso di analisi ricorsiva degli istogrammi]
)

Esistono possibili variazioni all'algoritmo base.

A volte i cluster si “nascondono” quanto sono proiettati su un
determinato asse. 

Per questo spesso si usano molto piu’ feature.

Ad esempio per il colore ne hanno usate nove: R,G,B, Y, I, Q, H,S, I 


#figure(
image("images/analisi_ricorsiva_isto.png", width: 50%),
caption: [Caso di analisi ricorsiva degli istogrammi]
)

=== Clustering

Il clustering è partizionamento di un dato insieme di N oggetti in un certo numero M di gruppi, chiamati con il termine inglese cluster, in modo tale che la somiglianzasia massima fra oggetti dello stesso gruppo e sia minima fra oggetti di gruppi diversi.

Il problema del clustering ha molteplici applicazioni in diverse discipline (machine learning, data mining, data base, ...)

#figure(
image("images/cluster.png", width: 80%),
caption: [Esempio di clustering sulla base del colore]
)

Non solo le classi del problema sono sconosciute, ma spesso nemmeno il loro numero è noto.

Il partizionamento ottimo di un insieme di N oggetti in M cluster risulta essere un problema di tipo NP-completo, cioè un problema la cui complessità è una funzione non
polinomiale del numero di parametri (in questo caso del numero di oggetti da classificare).

*Esempio:* la suddivisione di 20 oggetti in 4 cluster può essere effettuata in $4.52 times  10^10$ modi diversi (oltre 45 miliardi di possibili soluzioni al problema).
L'esame di tutte le possibili soluzioni verrebbe compiuto in tempi inaccettabili: anche considerando possibile l'esame di una soluzione in tempi estremamente ridotti,
ad esempio 100 msec, l'intera ricerca impiegherebbe più di 52 giorni.

*Clustering* è una tecnica di analisi dei dati che consiste nel raggruppare insiemi di oggetti simili in base a determinati criteri.

==== Tipi di Clustering

La maggior parte delle soluzioni proposte possono essere ricondotte alle due famiglie: - 

- *Clustering gerarchico:* attraverso operazioni spesso di tipo "bottom-up" organizza i dati in una sequenza innestata di gruppi che possono essere visualizzati come un dendogramma (albero).

  #figure(
  image("images/c_ger.png", width: 60%),
  caption: [Esempio di clustering gerarchico]
  )

  Gli algoritmi possono essere bottom-up (agglomerativi) o top-down(divisivi).

  Nel primo caso si parte cercando di aggregare singoli elementi e ad ogni passo (livello) si aggregano in cluster gli elementi o i sottocluster che sono tra loro più simili rispetto a una soglia (che dipende dal livello).

  Nel secondo (più complesso e quindi meno utilizzato) si parte con un singolo cluster e ad ogni livello si suddividono in sotto-cluster gli elementi più diversi.
  In entrambi i casi il risultato può essere rappresentato attraverso un dendogramma.

  I metodi gerarchici permettono di applicare criteri di somiglianza “ad-hoc” per controllare l’aggregazione e la divisione. Sono quindi da preferirsi quando non si dispone di uno spazio metrico delle feature.

- *Clustering partizionale:* individua solitamente attraverso algoritmi euristici iterativi partizioni che minimizzano un dato criterio di clustering, ad esempio la somma dei quadrati degli errori.

    Gli algoritmi più comunemente utilizzati sono:

    - *K-means:* assegna iterativamente ogni punto al cluster con centroide più vicino e aggiorna i centroidi, minimizzando la distanza quadratica intra-cluster.
    - *Fuzzy K-means:* estende K-means permettendo a ogni punto di appartenere a più cluster con diversi gradi di appartenenza.
    - *Expectation-Maximization (EM):* alterna la stima dell'appartenenza dei punti ai cluster e l'aggiornamento dei parametri dei cluster, massimizzando la probabilità dei dati.
    - *DBSCAN:* raggruppa i punti in base alla loro densità, individuando regioni dense separate da regioni a bassa densità. Non richiede di specificare a priori il numero di cluster e permette di identificare anche i punti considerati rumore.
    - *ISODATA:* algoritmo di clustering partizionale simile a K-means che modifica dinamicamente il numero di cluster durante l'esecuzione.
  Fonde cluster troppo vicini, divide quelli con elevata dispersione ed elimina quelli troppo piccoli.

    Molto spesso si usa una generazione random (scartando semi troppo"vicini").

    Alcuni algoritmi sfruttano l’analisi degli istogrammi

==== K-means

Si tratta di un metodo molto semplice che ottimizza il criterio "somma dei quadrati degli errori":

$ sum_(i in "clusters") { sum_(j in "elements of i'th cluster") norm(x_j - mu_i)^2 } $

Richiede in input il numero di cluster (s) e una soluzione iniziale (partizione).

Fornisce buoni risultati a patto di fornire una ragionevole soluzione di partenza e un numero adeguato di classi.

Il tipo di ottimizzazione è iterativa e locale; pertanto il metodo può convergere a massimi locali della soluzione. 

La convergenza si ottiene solitamente in pochi passi: < 10.

La partizione iniziale può essere formata scegliendo a priori un insieme di punti-seme. 

Un insieme di $K$ pattern che sono ben separati uno dall'altro può essere ottenuto considerando, ad esempio, il centroide di tutti i dati come primo punto-seme e selezionando successivamente punti-seme che sono almeno ad una certa distanza dai punti-seme appena scelti.

#figure(
  image("images/k-mean.png", width: 60%),
  caption: [Algoritmo di clustering partizionale con K-means]
  )

Identifica cluster iper-sferici nel caso in cui venga utilizzata la distanza euclidea come misura di distanza tra i pattern.

#figure(
  image("images/clustering.png", width: 60%),
  caption: [Clustering partizionale con K-means]
  )

Un grande problema di K-means è che il numero di cluster deve essere specificato a priori e che cerca sempre di partizionare tutti i dati in K cluster, anche se non esistono K cluster ben definiti.

Inoltre tende a creare sempre delle sfere di cluster, anche se i dati non sono distribuiti in questo modo.

==== Isodata

Algoritmo di clustering sequenziale in cui viene implementato il K-means passo dopo passo. 

Data una partizione iniziale, per ogni punto $P$, rappresentato dal suo vettore delle feature, viene determinato il centroide più vicino. 

Se la distanza è minore di una soglia $T_1$, il punto viene assegnato al cluster e la media del cluster viene aggiornata; altrimenti, $P$ diventa il centroide di un nuovo cluster.

Se la distanza minima tra i centroidi di due cluster è minore di una soglia $T_2$, i due cluster vengono fusi e viene ricalcolata la posizione del nuovo centroide. 

Il problema di definire correttamente il numero di cluster viene quindi ricondotto alla scelta dei valori di $T_1$ e $T_2$.

Essendo un algoritmo sequenziale, il risultato dipende fortemente dall'ordine con cui vengono analizzati i dati.

=== Segmentazione di immagini mediante clustering

Nel clustering:
  - Ogni pixel e' rappresentato da un vettore n-Dimensionale (e.g. il colore).
  - Il clustering partiziona quindi M x N pixel in K classi.
  - Data una inzializzazione random, non sempre converge alla stessa soluzione.
  - Spesso si clusterizza solo un sottoinsieme dei pixel dell'immagine.
  - I pixel rimanenti vengono assegnati a posteriori ai centroidi.

Per usare l'algoritmo K-means si deve assumere noto il numero di cluster.

L'algoritmo potrebbe essere applicato N volte con numero di cluster variabili

Una metrica per valutare la bontà di un clustering è la seguente:

$ S_k = frac(min_(l != k) sum_(j=1)^d (m_j^((k)) - m_j^((l)))^2, { 1/n_k sum_(i=1)^(n_k) sum_(j=1)^d (x_(i j)^((k)) - m_j^((k)))^2 }^(1/2)) $[cite: 4]

dove:
  - $n_k$ = il numero di pattern appartenenti al cluster $k$
  - $m_j^((k))$ = il valore medio della $j$-esima feature per il cluster $k$
  - $d$ = il numero di feature
  - $x_(i j)^((k))$ = il valore della $j$-esima feature del $i$-esimo pattern appartenente al cluster $k$

Valori alti di $S_k$ corrispondono a cluster isolati, quindi, solitamente, a "buone segmentazioni".

=== Scelta delle feature dei pixel

La scelta delle feature dei pixel è un aspetto cruciale per il successo della segmentazione basata sul clustering. 

Altrimenti si rischia di ottenere cluster che non corrispondono a regioni omogenee nell'immagine perchè il modello non sta sfruttando le informazioni più rilevanti e tende a scartare parti di oggetti che fanno invece parte della stessa regione.

Si possono usare diverse caratteristiche del pixel o del suo intorno (anche congiuntamente).

Ad esempio:
- feature colore /intensita’ dei pixel
- Istogramma dell’intorno
- FFT dell’intorno
- Caratteristiche di tessitura (texture)
- Coordinate spaziali – ...

#figure(
  image("images/feature.png", width: 50%),
  caption: [Esempio di scelta delle feature dei pixel per il clustering]
  )

#figure(
  image("images/feature_2.png", width: 70%),
  caption: [Esempio di scelta delle feature dei pixel per il clustering]
  )

=== Valutazione degli algoritmi di segmentazione 

  #figure(
  image("images/feature_3.png", width: 70%),
  caption: [Esempio di scelta delle feature dei pixel per il clustering]
  )

  Come valutare il risultato di una segmentazione in assenza di misure certe: sono stati suggeriti da Haralik e Shapiro i seguenti criteri.

  Le regioni estratte devono essere:
  - Uniformi ed omogenee.
  - Senza buchi interni.
  - Differenti dalle regioni adiacenti (secondo il criterio diuniformità).
  - Con confini semplici e non seghettati.

Nella valutazione degli algoritmi di segmentazione delle immagini a colori, si possono utilizzare diverse metriche quantitative.

Una prima metrica di valutazione è la funzione $F(I)$, definita nel modo seguente

$ F(I) = 1 / (1000(N times M)) sqrt(R) sum_(i=1)^R e_i^2 / sqrt(A_i) $

In questa formula, $N times M$ indicano le dimensioni dell'immagine $I$, $R$ rappresenta il numero di regioni in cui l'immagine è stata segmentata, $e_i$ è l'errore medio calcolato sulla regione $i$-esima, e $A_i$ è l'area della regione $i$-esima. 

Questa funzione ha il vantaggio di non richiedere l'impostazione di soglie; in generale, un valore più basso restituito dalla funzione indica una migliore segmentazione dell'immagine. 

Tuttavia, la funzione presenta dei limiti: non penalizza in modo sufficiente le segmentazioni molto rumorose e restituisce il valore zero nel caso di immagini non segmentate.

Per ovviare ad alcune di queste limitazioni, è possibile introdurre una variazione, definendo $R(A)$ come il numero di regioni che hanno un'area esattamente uguale ad $A$. 

Da questo si ottiene la funzione $F'(I)$:

$ F'(I) = 1 / (10000(N times M)) sqrt(sum_(A=1)^"Max" [R(A)]^(1 + 1/A)) times sum_(i=1)^R e_i^2 / sqrt(A_i) $

Questa variante è concepita per penalizzare in modo più marcato le segmentazioni che presentano un numero elevato di regioni piccole, sebbene esista il rischio che tale penalizzazione risulti eccessiva.

Un'ulteriore alternativa per la valutazione quantitativa è data dalla funzione $Q(I)$:

$ Q(I) = 1 / (10000(N times M)) sqrt(R) times sum_(i=1)^R [ e_i^2 / (1 + log A_i) + (R(A_i) / A_i)^2 ] $

Analizzando la sommatoria di questa formula, si nota che il primo termine tende ad assumere valori grandi per regioni di ampie dimensioni che presentano un elevato errore di approssimazione. Al contrario, il secondo termine diventa preponderante nelle segmentazioni molto rumorose, ovvero quelle caratterizzate da molteplici regioni composte da pochissimi pixel.

Queste funzioni trovano riferimento nella letteratura scientifica di settore, come nel lavoro di Liu e Yang (1994) sulla segmentazione multirisoluzione, e nello studio di Borsotti, Campadelli e Schettini (1998) dedicato specificamente alla valutazione quantitativa dei risultati di segmentazione delle immagini a colori.


#figure(
  image("images/segmentazione_qualita.png", width: 80%),
  caption: [Esempio di valutazione della qualità della segmentazione di un'immagine a colori]
  )
