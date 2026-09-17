= Elaborazioni delle immagini a colori

Chiarito che le immagini a colori non sono necessariamente e solamente immagini RGB, in questa trattazione ci concentreremo principalmente sulle immagini RGB e vedremo come le principali operazioni di image processing possono essere applicate ad esse.

Esistono due approcci principali:

- Si elabora ogni banda di colore separatamente e poi si combinano i risultati. È l'approccio più seguito.
- Il colore viene considerato come una grandezza vettoriale e quindi elaborato direttamente come vettore.

I due approcci non sono sempre equivalenti.

#figure(
image("images/op_img.png", width: 65%),
caption: [Operatori sulle immagini a coloriq]
)

== Operatori sulle immagini

Abbiamo già visto gli operatori definiti su un intorno. Da questa classe di operatori prendiamo un generico operatore $T$, definito su un intorno di $(x,y)$:

* La forma e la dimensione dell'intorno dipendono dall'applicazione. Se $T$ considera solamente il valore del pixel $(x,y)$, allora l'operatore è puntuale, ossia definito su un intorno $1 times 1$.
* Per le immagini a livello di grigio scrivevamo:

$ s = T(r) $

Per le immagini a colori, considerando $n$ componenti, scriveremo:

$ s_i = T_i(r_1, r_2, dots, r_n) quad i=1,...,n $

#figure(
image("images/scelta_colore.png", width: 60%),
caption: [Scelta dello spazio colore in un'immagine RGB]
)

#figure(
image("images/RGB_vs_HLS.png", width: 55%),
caption: [Confronto tra lo spazio colore RGB e HLS]
)

Per la modifica del contrasto ricordiamo che:

* Se la pendenza della curva di mapping è minore di 45°, si parla di compressione del contrasto.
* Se è maggiore di 45°, si parla di espansione del contrasto.

#figure(
image("images/contrasto_img.png", width: 45%),
caption: [Curva di mapping per la modifica del contrasto in un'immagine]
)

Anche gli operatori puntuali possono essere applicati alle immagini a colori per modificarne l'intensità. Ogni spazio colore, però, ha una risposta diversa. Per esempio, nello spazio HLS l'operatore puntuale può agire solamente sul canale $L$, mentre nello spazio RGB agisce su tutti e tre i canali.

#figure(
image("images/color_editing.png", width: 50%),
caption: [Modifica del contrasto in un'immagine a colori nello spazio RGB e nello spazio HLS]
)

Come vediamo, operazioni eseguite nello spazio colore RGB possono essere equivalenti a quelle eseguite nello spazio YCbCr se utilizziamo una trasformazione complementare appropriata.

Invece, la stessa operazione eseguita nello spazio HLS non è necessariamente equivalente. Agendo sul canale $L$ si modifica la luminosità dell'immagine, mentre agendo sui canali $H$ e $S$ si modificano le componenti cromatiche. Quindi, per aumentare la luminosità senza modificare il colore, è sufficiente modificare il canale $L$, lasciando invariati $H$ e $S$.

Allo stesso modo, l'operazione per ottenere il negativo di un'immagine a colori non è equivalente se eseguita nello spazio RGB o nello spazio HSI:

Nello spazio RGB è sufficiente applicare il negativo a ciascun canale. Se i valori sono normalizzati nell'intervallo $[0,1]$, la trasformazione è:

$ s = 1-r $

mentre, se i valori sono rappresentati nell'intervallo $[0,L-1]$, diventa:

$ s = (L-1)-r $

Nello spazio HSI, invece, bisogna considerare separatamente le tre componenti. La componente $I$ può essere invertita per modificare la luminosità, mentre la saturazione $S$ deve rimanere invariata. La componente $H$, invece, richiede particolare attenzione perché rappresenta un angolo sul cerchio dei colori.

#figure(
image("images/color_editing_2.png", width: 50%),
caption: [Modifica del negativo in un'immagine a colori nello spazio RGB e nello spazio H]
)

Essendo definito come un angolo, il canale $H$ deve essere trattato considerando la periodicità del cerchio cromatico. Se vogliamo ottenere il colore complementare del rosso, che ha un valore di hue pari a 0°, otteniamo il ciano, che ha un valore di hue pari a 180°.

Per ottenere questo effetto è quindi necessario sommare 180° al valore del canale $H$ e applicare il modulo 360°:

$ s_H = (r_H + 180) mod 360 $

Questa trasformazione fa quindi "girare" il valore di hue sul cerchio dei colori: il rosso diventa ciano, il giallo diventa blu, il verde diventa magenta e così via.

Graficamente questa trasformazione non è intuitiva come una normale curva di mapping applicata alla componente di intensità o ai canali RGB.

Per la modifica del contrasto si può utilizzare la gamma correction, un operatore puntuale definito come:

$ s = c * r^gamma $

dove $c$ e $gamma$ sono costanti positive.

$ c $ è solitamente posta a 1 oppure scelta in modo da normalizzare i valori nel range desiderato.

Gli effetti della trasformazione sono facilmente controllabili agendo sul parametro $gamma$:

* Per valori di $gamma < 1$, la trasformazione espande maggiormente la dinamica dei bassi valori di $r$, producendo un'immagine più chiara.
* Per valori di $gamma > 1$, la trasformazione produce l'effetto opposto, comprimendo maggiormente i bassi valori e producendo un'immagine più scura.

#figure(
image("images/gamma_correction.png", width: 30%),
caption: [Curva di gamma correction]
)

Possiamo inoltre scomporre un'immagine nei suoi tre canali RGB:

#figure(
image("images/gaspa.png", width: 20%),
caption: [Immagine di donna]
)

#figure(
image("images/gaspa_RGB.png", width: 70%),
caption: [Immagine di donna scomposta nei canali RGB]
)

Se operiamo una gamma correction con $gamma = 0.4$ sul canale del verde, i valori bassi del canale vengono aumentati maggiormente rispetto a quelli alti. Di conseguenza, l'immagine diventa più chiara e viene aumentata la componente verde, rendendo l'immagine complessivamente più verde.

Lo stesso tipo di operazione potrebbe essere applicato anche agli altri due canali.

#figure(
image("images/gaspa_gamma.png", width: 60%),
caption: [Immagine di donna con gamma correction di 0.4 sul canale verde]
)

Possiamo inoltre convertire l'immagine in YCbCr e applicare la stessa operazione sul canale $Y$, confrontandola con l'operazione eseguita sui singoli canali RGB.

Come vediamo, l'immagine diventa più chiara, ma il colore rimane sostanzialmente invariato. Questo avviene perché il canale $Y$ rappresenta la componente di luminanza, mentre $C b$ e $C r$ rappresentano le componenti cromatiche.

La gamma correction applicata al canale $Y$ modifica quindi principalmente la luminanza dell'immagine senza modificare direttamente le componenti cromatiche.

#figure(
image("images/gaspa_gamma_Y.png", width: 40%),
caption: [Immagine di donna con gamma correction di 0.6 sul canale $Y$ e sui canali RGB]
)

Se invece applichiamo la gamma correction al canale $S$ nello spazio HSI, l'immagine diventa più satura. La trasformazione modifica infatti la distribuzione dei valori di saturazione, rendendo i colori più o meno intensi a seconda del valore di $gamma$.

#figure(
image("images/gaspa_gamma_S.png", width: 40%),
caption: [Immagine di donna con gamma correction di 0.6 sul canale $S$ in HSI]
)

Se applichiamo invece una gamma correction al canale $H$ nello spazio HSI, cambiamo la distribuzione delle tonalità presenti nell'immagine e quindi il colore dei pixel.

A differenza di $S$ e $I$, però, $H$ è una grandezza angolare e quindi la gamma correction non rappresenta una trasformazione particolarmente naturale per questa componente. La trasformazione può inoltre modificare la relazione tra le tonalità presenti nell'immagine.

#figure(
image("images/gaspa_gamma_H.png", width: 50%),
caption: [Immagine di donna con gamma correction di 0.6 sul canale $H$ in HSI]
)

Le componenti di uno spazio colore come HSI non sono completamente indipendenti tra loro. Una modifica della saturazione può infatti influenzare indirettamente anche la distribuzione dei valori di intensità quando l'immagine viene ricostruita.

È inoltre possibile applicare la stessa correzione gamma a tutti e tre i canali RGB.

In questo caso, il rapporto relativo tra i tre canali viene mantenuto, quindi non si introduce direttamente una dominante cromatica come avverrebbe modificando un solo canale.

L'immagine viene globalmente schiarita o scurita a seconda del valore di $gamma$ e la distribuzione dei livelli di intensità viene modificata.

Il *Contrast Stretching* tende a stirare l'istogramma senza modificarne sostanzialmente la forma, aumentando la dinamica dei livelli di intensità.

L'equalizzazione, invece, tende a modificare la forma dell'istogramma in modo da ottenere una distribuzione più uniforme dei livelli di intensità, idealmente con un istogramma piatto.

#figure(
image("images/eq_colori.png", width: 50%),
caption: [Immagine di donna con equalizzazione dei canali RGB e HLS]
)

Nel caso delle immagini a colori, l'equalizzazione dei tre canali RGB viene effettuata in modo indipendente. Questo può modificare in maniera diversa la distribuzione dei tre canali e quindi alterare il rapporto tra le componenti cromatiche dei pixel.

Di conseguenza, il colore dei pixel può cambiare in modo non prevedibile, introducendo possibili dominanti o distorsioni cromatiche. Per questo motivo, l'equalizzazione indipendente dei canali RGB deve essere utilizzata con prudenza come strumento generale per il miglioramento della qualità delle immagini.

Un approccio alternativo consiste nel convertire l'immagine in uno spazio colore che separi la componente di intensità da quelle cromatiche e applicare la tecnica di miglioramento del contrasto solamente al canale di intensità.

In questo modo si modifica la luminosità e il contrasto dell'immagine senza modificare direttamente le componenti cromatiche, evitando quindi le distorsioni di colore introdotte dall'elaborazione indipendente dei canali RGB.

In questo caso, l'equalizzazione viene applicata al canale $I$ nello spazio HSI, mentre i canali $H$ e $S$ rimangono invariati.

In spazi colore come YCbCr, l'equalizzazione può essere applicata al canale $Y$, che rappresenta la luminanza, mentre i canali $C b$ e $C r$ rappresentano le componenti di crominanza.

Equalizzando solamente il canale di luminanza $Y$, l'immagine non dovrebbe presentare distorsioni cromatiche, poiché le componenti di crominanza $C b$ e $C r$ vengono lasciate invariate.

Questo, però, non significa necessariamente che il risultato sia migliore: l'equalizzazione può infatti produrre un contrasto eccessivo, amplificare il rumore o generare un aspetto poco naturale dell'immagine.

Quindi, lavorare solamente sulla luminanza evita di modificare direttamente i colori, ma non garantisce che il miglioramento del contrasto produca un risultato visivamente soddisfacente.

Equalizzando il canale $H$ nello spazio HSI, si modifica la distribuzione delle tonalità presenti nell'immagine, poiché la hue è una grandezza ciclica. Può succedere che le tinte delle varie regioni cambino in maniera marcata.

== Rumore nelle immagini a colori
Prendiamo l'immagine di lena e estraiamo i canali RGB:
#figure(
image("images/lena_RGB.png", width: 50%),
caption: [Immagine di lena scomposta nei canali RGB]
)

come vediamo il canale del rosso ha un'altissimo contrasto e luminanza, in quanto l'immagine è prevalentemente rossa.

Se la convertiamo nello spazio HSI, in quanto di norma il canale $H$ imposta lo zero sul rosso, il canale H sembra quasi in negativo, essendo poi prevalentemente rossa l'immagine il canale $S$ è molto alto.
#figure(
image("images/lena_HSI.png", width: 50%),
caption: [Immagine di lena scomposta nei canali HSI]
)

Se applichiamo un filtro di smoothing, come il filtro gaussiano, possiamo confrontare i risultati ottenuti applicando il filtro ai canali RGB e ai canali HSI:
#figure(
image("images/lena_s.png", width: 50%),
caption: [Immagine di lena con filtro gaussiano applicato ai canali RGB e HSI]
)

se sottriamo le due immagini otteniamo le differenze tra i due approcci, notiamo come lo sfondo sia grigio, ciò vuol dire che l'immagine è stata successivamente scalata, questo permette però di notare come le differenze siano concentrate nei bordi, in quanto il filtro gaussiano applicato ai canali HSI ha modificato la saturazione e la hue, mentre applicato ai canali RGB ha modificato solo la luminanza.

Se sporchiamo lena su ogni canale colore RGB con rumore gaussiano con media 0 e varianza 800, l'immagine a colori esce molto sporca:
#figure(
image("images/lena_gaus.png", width: 50%),
caption: [Immagine di lena con filtro gaussiano applicato ai canali RGB]
)
se invece lo applichiamo ai canali HSI, l'immagine esce molto più pulita
image("images/lena_gaus_h.png", width: 50%),
caption: [Immagine di lena con filtro gaussiano applicato ai canali HSI]
)

e questo è molto evidente in quanto il canale I è praticamente privo di rumore.

Il motivo è che nel canale I la luminanza è molto più uniforme e quindi il filtro gaussiano che è aleatorio viene equamente distribuito in tutto il canale I che ne esce quindi intatto.

Invece sugli altri canali H e S il rumore gaussiano si nota enormemente.

Se ora applichiamo però del rumore impulsivo sui canali RGB l'effetto sui singoli canali cambia.

Nel rumore gaussiano il rumore è distribuito in maniera uniforme, e i 3 canali per comporre il canale I hanno effettuano una media, e quindi la distribuzione del rumore è uniforme, quindi il rumore gaussiano viene distribuito uniformemente anche sul canale I.

Invece nel rumore impulsivo, il rumore è concentrato in alcuni pixel, e quindi la media dei 3 canali non riesce a distribuirlo uniformemente sul canale I, e quindi il rumore impulsivo si nota anche sul canale I.
#figure(
image("images/lena_imp.png", width: 40%),
caption: [Immagine di lena con filtro impulsivo applicato ai canali RGB]
)

== Operatori locali sulle immagini a colori

Gli operatori locali, come i filtri passa basso e passa alto, possono essere applicati alle immagini a colori in modo simile a quanto avviene per le immagini in scala di grigi.

Permettono di effettuare smoothing, sharpening e altre operazioni di filtraggio spaziale.

#figure(
image("images/op_local.png", width: 60%),
caption: [Operatori locali sulle immagini a colori]
)

Un filtro spaziale applica una maschera di convoluzione a ciascun canale dell'immagine a colori. La maschera può essere la stessa per tutti i canali o può variare a seconda delle caratteristiche desiderate per ciascun canale.

La maschera può essere normalizzata con un fattore di normalizzazione in modo da preservare la luminosità complessiva dell'immagine, oppure può essere progettata per enfatizzare o attenuare specifiche caratteristiche dei canali di colore.

Lo smoothing può essere applicato a ciascun canale separatamente, oppure può essere applicato a uno spazio colore che separa la luminanza dalle componenti cromatiche, come HSI o YCbCr.

#figure(
image("images/lena_smoothing.png", width: 70%),
caption: [Immagine di lena con smoothing applicato ai canali RGB e HSI]
)

Un filtro di sharpening può essere applicato in modo simile, con l'obiettivo di aumentare il contrasto locale e migliorare la nitidezza dell'immagine.

#figure(
image("images/lena_sharp.png", width: 70%),
caption: [Immagine di lena con sharpening applicato ai canali RGB e HSI]
)

Un filtro mediano può essere applicato per ridurre il rumore impulsivo, sostituendo ciascun pixel con la mediana dei valori dei pixel nell'intorno definito dalla maschera.

#figure(
image("images/bambino_mediano.png", width: 70%),
caption: [Immagine di lena con filtro mediano applicato ai canali RGB e HSI]
)

Mediando però i valori dei pixel nei canali RGB, si può introdurre una dominante cromatica indesiderata, poiché la mediana non preserva necessariamente le relazioni tra i canali di colore.

Il filtraggio non linerare, ad esempio il filtro mediano spesso non è applicato alle immagini a colori. Perchè?
+ Se applicato alle singole bande, è oneroso, e può creare artefatti.
+ Non esiste un'ovvia estensione di elemento mediano su insiemi vettoriali.

#align(center)[
  $ cases(
    C_"VM1" in {C_1, C_2, ..., C_N},
    sum_(i=1)^N || C_"VM1" - C_i ||_1 <= sum_(i=1)^N || C_j - C_i ||_1 quad j = 1 "to" N
  ) $
]


La formula descrive la definizione matematica del *Filtro Mediano Vettoriale* (Vector Median Filter - VMF), che rappresenta un'estensione del classico filtro mediano applicata alle immagini a colori o multi-canale. 

Il filtro lavora analizzando una "finestra" (o intorno) di $N$ pixel. Il suo obiettivo è trovare il pixel "mediano" all'interno di questa finestra per sostituire il pixel centrale, rimuovendo così il rumore (come il rumore sale e pepe) senza sfocare i bordi. Il sistema si basa su due regole:

+ *Il vincolo di appartenenza* ($C_"VM1" in {C_1, C_2, ..., C_N}$):
  Il risultato del filtro, ovvero il pixel "mediano vettoriale" $C_"VM1"$, *deve* essere scelto tra i pixel esatti che compongono la finestra originale di dimensione $N$. A differenza dei filtri lineari (come la media), questo vincolo assicura che non vengano generati "falsi colori" che non esistono già nell'intorno locale.

+ *Il criterio di minimizzazione della distanza*:
  Non potendo ordinare i vettori di colore dal più piccolo al più grande come si fa con i numeri scalari (es. i toni di grigio), il concetto di "mediano" viene ridefinito come il punto più centrale rispetto agli altri. Per ogni pixel $C_j$ nella finestra, si calcola la somma delle sue distanze (usando la norma $L_1$, o distanza di Manhattan) rispetto a tutti gli altri pixel $C_i$. Il pixel eletto come mediano ($C_"VM1"$) è quello con la somma delle distanze minore o uguale rispetto a qualsiasi altro candidato $j$. 

In sintesi, il filtro seleziona e restituisce il pixel che, considerando la distanza rispetto a tutti gli altri pixel della finestra analizzata, risulta complessivamente più vicino agli altri.

#figure(
image("images/mediana_colore.png", width: 70%),
caption: [Applicazione del filtro mediano vettoriale su un'immagine a colori con rumore gaussiano]
)

A differenza dell'applicazione del filtro mediano separatamente su ciascun canale RGB, il filtro mediano vettoriale considera il pixel come un unico vettore di colore. In questo modo, la scelta del pixel da restituire tiene conto simultaneamente di tutte le componenti cromatiche.

Il risultato tende quindi a preservare meglio i bordi e le transizioni di colore, evitando che l'elaborazione indipendente dei singoli canali produca combinazioni di colori che non erano presenti nell'immagine originale.

Tuttavia, come il filtro mediano tradizionale, il filtro mediano vettoriale è meno efficace nel rimuovere il rumore gaussiano. Questo perché il rumore gaussiano non è costituito da valori isolati particolarmente lontani dai pixel vicini: le variazioni sono distribuite nell'immagine e il filtro può quindi selezionare un pixel rumoroso che risulta comunque simile agli altri presenti nella finestra.

Il filtro mediano risulta invece particolarmente efficace contro il *rumore impulsivo*, caratterizzato da valori anomali isolati rispetto ai pixel circostanti.

#figure(
image("images/mediana_imp.png", width: 70%),
caption: [Applicazione del filtro mediano vettoriale su un'immagine a colori con rumore impulsivo]
)

L'immagine infatti riesce a rimuovere la maggior parte dei pixel rumorosi, preservando i dettagli e i bordi dell'immagine originale. QUalche pixel colorato rimane sullo sfondo, ma l'effetto complessivo è molto più pulito rispetto all'applicazione del filtro mediano separatamente sui canali RGB.

Gli operatori per l'edge detection possono essere applicati alle immagini a colori in modo simile a quanto avviene per le immagini in scala di grigi. Tuttavia, l'interpretazione dei risultati può essere più complessa, poiché i bordi possono essere definiti da variazioni di colore piuttosto che da variazioni di intensità.

Non sempre la soluzione facile è quella migliore:
#figure(
image("images/edge_colori.png", width: 55%),
caption: [Applicazione di operatori per l'edge detection su un'immagine a colori]
)

La somma del modulo dei tre gradienti nel punto centrale è la stessa per entrambe le immagini:

$ G(x,y) = || nabla I_r(x,y) ||_2 + || nabla I_g(x,y) ||_2 + || nabla I_b(x,y) ||_2 $
#figure(
image("images/edge_det_colori.png", width: 45%),
caption: [Applicazione di operatori per l'edge detection su un'immagine a colori]
)

Per la prima immagine dovrebbe essere maggiore poiché i gradienti dei tre canali
sono concordi, mentre nella seconda solo due gradienti su tre hanno la stessa direzione.

Vi e’ quindi un metodo piu’corretto e sofisticato per calcolarlo.

Applicazioni diverse di edge detection su immagini a colori possono ottenere risultati differenti a seconda dello spazio colore utilizzato e della strategia di combinazione dei gradienti dei canali.
#figure(
image("images/edge_det_colori_diversi.png", width: 45%),
caption: [Applicazione di operatori per l'edge detection su un'immagine a colori in diversi spazi colore]
)

== Color image processing 

In alcune applicazioni l’oggetto di interesse può essere segmentato rispetto allo sfondo sulla base del colore.

Denotando quindi il colore di un pixel come: 
$ I (p) $

la segmentazione di un’immagine può essere ottenuta calcolando per ogni pixel la distanza (e.g. euclidea) rispetto al colore atteso ( $mu$ ) dell’oggetto di interesse e marcando come sfondo i pixel per i quali tale distanza è inferiore ad una soglia:

#align(center)[
  $ s_i = cases(
    0.5 quad &"if" quad [|r_j - a_j| > W/2]_("any " 1 <= j <= n),
    r_i quad &"otherwise"
  ), quad i = 1, 2, ..., n. $

  $ s_i = cases(
    0.5 quad & "if" quad sum_(j=1)^n (r_j - a_j)^2 > R_0^2,
    r_i quad &"otherwise"
  ), quad i = 1, 2, ..., n. $
]

Queste due equazioni rappresentano tecniche di *Color Slicing* (segmentazione basata sul colore), utilizzate nell'elaborazione delle immagini digitali per isolare una specifica gamma di colori di interesse e oscurare o attenuare i colori rimanenti nello sfondo.

In entrambe le espressioni:
- $r_i$ rappresenta il valore originario della componente $i$-esima del pixel in ingresso (ad esempio $i=1, 2, 3$ per i canali RGB).
- $s_i$ è il valore della componente $i$-esima del pixel nell'immagine in uscita.
- $a_j$ è il colore "bersaglio" (o colore medio di riferimento) che si desidera mettere in risalto.
- Il valore $0.5$ (spesso corrispondente a un grigio neutro a media intensità) viene assegnato allo sfondo per de-enfatizzarlo, mentre ai pixel di interesse viene mantenuto il colore originale ($r_i$).

Le due formule differiscono per la forma geometrica del volume di tolleranza attorno al colore bersaglio:

La prima equazione valuta il colore utilizzando una metrica di distanza basata sui valori assoluti massimi. 
Il pixel viene "scartato" (impostato a $0.5$) se *almeno una* delle sue componenti cromatiche ($j$) si discosta dal colore bersaglio $a_j$ per un valore superiore a $W/2$. Geometricamente, questo definisce un volume di tolleranza a forma di cubo (o ipercubo per $n > 3$) di lato $W$ centrato in $a$. È computazionalmente molto veloce ma meno preciso rispetto alla percezione visiva umana.

La seconda equazione utilizza la distanza euclidea al quadrato. 
Il pixel viene scartato se la somma dei quadrati delle differenze tra i suoi canali e quelli del colore bersaglio supera il raggio al quadrato ($R_0^2$). Questo definisce un volume di tolleranza sferico centrato in $a$. Sebbene richieda operazioni di moltiplicazione (più costose in termini di calcolo rispetto alla prima), questa metrica isola il colore in modo molto più naturale, poiché tutti i punti sul bordo della sfera sono equidistanti dal colore centrale.

#figure(
image("images/color_processing.png", width: 55%),
caption: [Segmentazione di un'immagine a colori basata sulla distanza del colore dei pixel rispetto al colore atteso dell'oggetto di interesse]
)

I tre grafici tridimensionali mostrano lo spazio dei colori RGB con gli assi Rosso (R), Verde (G) e Blu (B):

#figure(
image("images/seg_rgb.png", width: 90%),
caption: [Segmentazione di un'immagine a colori nello spazio RGB: (a) volume sferico, (b) volume ellissoidale, (c) volume cubico]
)

 Le figure geometriche rappresentano tre diversi approcci matematici per definire un "volume di appartenenza" attorno a un colore di riferimento (il centro). Tutti i pixel dell'immagine il cui colore cade all'interno di questo volume vengono classificati come appartenenti all'oggetto di interesse, gli altri vengono scartati.

- *Sfera (Figura a):* Utilizza la distanza Euclidea. Corrisponde alla seconda formula vista in precedenza. Definisce un raggio di tolleranza uniforme in tutte le direzioni (canali).
- *Ellissoide (Figura b):* Utilizza la distanza di Mahalanobis. È un approccio più avanzato che tiene conto della varianza e della correlazione tra i canali cromatici. È utile quando la "nuvola" dei punti colore del nostro oggetto non è sferica ma allungata lungo certe direzioni nello spazio RGB.
- *Cubo (Figura c):* Utilizza la distanza di Chebyshev (o norma massima). Corrisponde alla prima formula analizzata. Definisce una tolleranza a forma di "scatola" limitando i valori massimi di scostamento per i singoli canali. È il più semplice e veloce da calcolare.

I quattro punti elencati in basso riassumono l'algoritmo decisionale per implementare la segmentazione:

+ *Scelta dei centroidi (colori rappresentativi):* Identificare il vettore o i vettori colore esatti ($a_j$ nelle formule) che rappresentano l'oggetto da isolare.
+ *Scelta dello spazio colore:* Stabilire in quale sistema di coordinate operare. Spesso si usa RGB (come nella figura), ma a seconda dell'applicazione potrebbero essere più efficaci spazi come HSI, YCbCr o CIELAB.
+ *Metrica per valutare la similarità:* Scegliere quale formula di distanza applicare per calcolare quanto un pixel differisce dal centroide (ovvero decidere se usare la sfera, l'ellissoide o il cubo).
+ *Condizioni di appartenenza:* Definire la soglia di tolleranza numerica (il raggio della sfera $R_0$, la larghezza del cubo $W$) che stabilisce il limite esatto tra "appartenente alla regione" e "appartenente allo sfondo".

Nella segmentazione i colori sono importanti.

Alcuni colori sono piu’ importanti di altri, quindi quando si effettua classificazione tramie la segmentazione, è necessario considerare:
- Disponibilità di training set adeguati
- Scelta dello spazio colore 