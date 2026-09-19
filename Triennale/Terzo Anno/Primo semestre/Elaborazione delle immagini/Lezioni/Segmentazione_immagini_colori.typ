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

== Smoothing sequenziale dell’istogramma 

Lo smoothing viene eseguito per mezzo di una convoluzione tra la sequenza originale h(i) e quella di smoothing S(k). 

L’istogramma smussato è ottenuto con la seguente formula:

$ s(j) = 1/L quad "per" 0 <= j < L $

$ h_S(i) = sum_(k=0)^(L-1) S(k) dot h(i-k) $

#figure(
image("images/smooth_isto.png", width: 40%),
caption: [Smoothing sequenziale dell’istogramma]
)

== Smoothin gaussiano dell’istogramma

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

== Scale space dell'istogramma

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
image("images/shreck.png", width: 60%),
caption: [Quantizzazione per bande colore con 3 bit per il rosso, 3 per il verde e 2 per il blue]
)

in quanto non ottengo una distribuzione uniforme dei colori nell’immagine quantizzata.

Un altra possibilità è quella dividere lo spazio colore in regioni di uguale volume, e rappresento i colori dell'immagine usando una palette fissa di colori(come GIF)

#figure(
image("images/tiff.png", width: 55%),
caption: [Clasica immagine di donna cinese]
)

se quantifichiamo con 4 bit per canale, abbiamo un totale di 64

#figure(
image("images/tiff_2.png", width: 55%),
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