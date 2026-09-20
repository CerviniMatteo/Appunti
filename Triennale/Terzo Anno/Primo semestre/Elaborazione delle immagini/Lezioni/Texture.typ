= Texture

La tessitura, insieme al colore e alla forma, è una delle caratteristiche di basso livello più utilizzate, sia a scopo di segmentazione, sia di classificazione, sia di retrieval visuale basato sul contenuto.

Mentre il colore è una feature puntuale, la tessitura può essere considerata una feature locale:

#figure(
image("images/ghepardo.png", width: 30%),
caption: [Texture in bianco e nero e a colori di un ghepardo. La tessitura è una caratteristica locale, che può essere utilizzata per segmentare o classificare le immagini.]
)

Alcune definizioni di texture:

- Funzione dei livelli di grigio costituita da una o più configurazioni prototipo basilari, spazialmente giustapposte e ripetute senza variazioni significative.
- Struttura composta da un elevato numero di configurazioni prototipo simili, che si ripetono dando origine a un aspetto macroscopico armonico.
- Struttura composta da un elevato numero di elementi più o meno simili, nessuno dei quali è singolarmente percepibile.
- Fenomeno organizzato su base regionale.

Una delle difficoltà che si incontrano nell'analisi delle tessiture è la dipendenza dalla dimensione della finestra di osservazione utilizzata:

#figure(
image("images/texture_dim.png", width: 30%),
caption: [La percezione della tessitura dipende dalla dimensione della finestra di osservazione.]
)

Per avere l'impressione di una tessitura, è necessario che la finestra includa un certo numero di configurazioni elementari.

Aumentando le dimensioni della finestra si ottiene quindi una maggiore stazionarietà, ma anche una minore risoluzione dei confini fra regioni adiacenti caratterizzate da texture diverse e un maggiore tempo di calcolo.

#figure(
image("images/texture.png", width: 25%),
caption: [Immagini di texture che si adattano a diverse definizioni di texture.]
)

Nell'ambito dell'analisi di texture possiamo distinguere tre categorie di problemi, di crescente complessità:

- *Riconoscimento di una texture:* constatare se una texture corrisponde o meno a un modello di riferimento.
- *Classificazione della texture:* determinare a quale delle N classi prestabilite appartiene la texture in esame.
- *Segmentazione di texture:* determinare i confini fra regioni a tessitura differente, nel caso in cui né il numero né le caratteristiche delle tessiture siano note a priori.

Per risolvere tali problemi è necessario definire dei descrittori di texture a partire dalla funzione dei livelli di grigio, ovvero dall'immagine.

La tessitura di una regione è solitamente rappresentata mediante un vettore di numeri, i cui valori rappresentano i descrittori utilizzati. La regione viene quindi rappresentata mediante un punto in un opportuno spazio delle texture.

La distanza tra due punti in questo spazio fornisce una misura della dissimilarità tra le regioni corrispondenti e può essere calcolata utilizzando appropriate funzioni di distanza, per esempio la distanza euclidea o la distanza city-block.

Quanto più i descrittori sono significativi dal punto di vista percettivo, tanto più la distanza matematica tra due tessiture sarà rappresentativa della loro distanza percettiva.

Tre sono gli approcci principali:

- *Strutturale:* presenta uno scarso interesse pratico ed è maggiormente utilizzato per la sintesi delle texture.
- *Statistico:* predilige gli aspetti tonali. Le statistiche vengono calcolate, nella maggior parte dei casi, sui livelli di grigio. Spesso ci si limita alle statistiche del secondo ordine.
- *Spettrale:* utilizza diverse trasformate. Le wavelet sono molto utilizzate. In questo approccio la texture viene analizzata in funzione della scala.

Esistono innumerevoli insiemi di descrittori di texture.

Molti descrittori sono correlati tra loro. A seconda del problema, è quindi fondamentale individuare i descrittori più significativi e minimali, in modo da ridurre il tempo di calcolo.

Le prestazioni dei descrittori dipendono fortemente dal problema specifico.

Molti lavori applicativi si basano ancora su metodologie consolidate e su un'analisi teorica relativamente limitata.

== Approccio strutturale

Una tessitura che corrisponde ad un modello puramente strutturale consiste nella giustapposizioni di configurazioni elementari che rappresentano l’entità della tessitura più piccola che si ripete regolarmente (textel).

Una descrizione si compone quindi della descrizione delle:
- Singole configurazioni elementari
- Configurazioni di livello intermedio (se esistono)
- Distribuzione spaziale delle configurazioni

#figure(
image("images/tessitura_strutturale.png", width: 65%),
caption: [Tessitura strutturale. La tessitura è costituita da una configurazione elementare (textel) che si ripete regolarmente.]
)

Quando le primitive di texture sono sufficientemente grandi da poter essere separate attraverso segmentazione è possibile descrivere la tessitura attraverso:
- Analisi morfologica tesa a determinare la tipologia delle primitive (cerchi, quadrati, ecc.) dette texel
- Descrizione della distribuzione spaziale delle primitive. Una descrizione strutturale può anche essere vista come una serie di istruzioni che permettono di ricostruire esattamente la texture.

#figure(
image("images/tessitura_strutturale_2.png", width: 50%),
caption: [Tessitura strutturale. La tessitura è costituita da una configurazione elementare (textel) che si ripete regolarmente.]
)

I colori sono spesso descritti con grandezze correlate alla variabili psicologiche tinta, saturazione e chiarezza (hue, saturation e lightness).

Esiste un corrispettivo per la texture:
- Granularità: dimensione delle aree caratterizzate da variazioni di intensità luminosa
- Direzionalità: presenza di una direzione preferenziale lungo cui si dispongono le variazioni di intensità luminosa
- Ripetitività: presenza di configurazioni ricorrenti
- Contrasto: visibilità della texture rispetto all’immagine

#figure(
image("images/texture_2.png", width: 60%),
caption: [Esempi microscopici di texture.]
)

#figure(
image("images/texture_3.png", width: 90%),
caption: [Esempi microscopici di texture.]
)

PPossiamo analizzare la natura della tessitura e i pattern guardando un istrogramma:
- Un patter ineare che ha solo differenze locali e ridotte di gradiente di grigio, avrà l'istogramma sarà concentrato in un intervallo ristretto con un singolo picco.
- Pattern con alta luminosità e contrasto, con continui cambiamenti di texture ripetute, avranno un istogramma più distribuito(potenzialmente sfruttando tutto il range dinamico) e con più picchi molto ravvicinati tra loro.
- Pattern a bande più o meno distanti ma con pochi colori ben definiti e distanti sulla scala dei grigi, avranno un istogramma con picchi ben definiti e distanti tra loro.
#figure(
image("images/texture_4.png", width: 80%),
caption: [Esempi microscopici di texture.]
)

== Approccio statistico
L'approccio statistico consente misure di tessitura basate sui momenti statistici
dell’istogramma dei livelli di grigio dell’immagine o della regione. 

Questo approccio consente misure di tessitura basate sui momenti statistici dell'istogramma dei
livelli di grigio dell'immagine o della regione.

Sia $z$ una variabile random discreta che rappresenta il livello di grigio, e
sia $p(z_i)$ il suo istogramma, con $i = 0, 1, dots, L-1$, essendo $L$ i
livelli di grigio possibili. 

Il momento di $z$ di ordine $n$ rispetto alla media è:

$ mu_n (z) = sum_(i=0)^(L-1) (z_i - m)^n p(z_i) , $

dove $m$ è il valore medio di $z$:

$ m = sum_(i=0)^(L-1) z_i p(z_i) . $

=== Momento del secondo ordine: il contrasto

Il momento di ordine $2$, cioè la varianza dei livelli di grigio, è indicativo
del *contrasto* della regione:

$ sigma^2 (z) = mu_2 (z) = sum_(i=0)^(L-1) (z_i - m)^2 p(z_i) . $

La varianza può essere utilizzata per costruire descrittori di levigatezza
relativa, come ad esempio

$ R = 1 - 1 / (1 + sigma^2 (z)) . $

Il descrittore $R$ tende a zero nelle zone a basso contrasto (varianza
piccola), mentre assume valori tendenti a $1$ nelle zone ad alto contrasto
(varianza elevata).

=== Momenti di ordine superiore

Anche i momenti di ordine più elevato (ma in genere non oltre il quinto o il
sesto), anch'essi correlati alla forma dell'istogramma, possono essere
utilizzati per la costruzione di misure della tessitura, e quindi per la
discriminazione tra regioni a tessitura diversa. Ad esempio il momento di
ordine $3$ dà una misura della sghembatezza (asimmetria) dell'istogramma:

$ mu_3 (z) = sum_(i=0)^(L-1) (z_i - m)^3 p(z_i) . $

=== Uniformità ed entropia

Altre misure di tessitura basate sull'istogramma, ma non direttamente legate
ai momenti statistici, sono per esempio

$ U = sum_(i=0)^(L-1) p^2 (z_i) , quad
  e = - sum_(i=0)^(L-1) p(z_i) log_2 p(z_i) . $

$U$ può essere considerata una misura di uniformità (è massima quando i
livelli di grigio sono uguali), mentre $e$ è una misura dell'entropia media
della regione.

A titolo di esempio, confrontando tre sottoimmagini a tessitura liscia
(_smooth_), grossolana (_coarse_) e regolare (_regular_) — tipicamente
immagini al microscopio di superfici di materiali — i rispettivi descrittori
(media, deviazione standard, $R$ normalizzato, momento del terzo ordine,
uniformità, entropia) mostrano un andamento coerente: la tessitura liscia ha
deviazione standard e $R$ minimi e uniformità massima, mentre la tessitura
grossolana mostra i valori opposti, con entropia elevata.

#figure(
image("images/entropia.png", width: 60%),
caption: [Esempi microscopici di texture e le relative misure di entropia sul tipo di tessitura.]
)

=== Densità degli edge

Una descrizione della tessitura può essere espressa anche in relazione alla
maggiore o minore presenza di edge nella regione considerata. Da questo punto
di vista un descrittore molto semplice è la *densità degli edge*, definita
come il rapporto tra il numero di pixel di edge — di valore maggiore di una
soglia prefissata — e il numero totale $N$ dei pixel nella regione:

$ "Fedgeness" = (|{p mid(|) "gradient_magnitude"(p) >= "threshold"}|) / N . $

Questo descrittore può essere specializzato in relazione alla direzionalità
della tessitura se gli edge sono calcolati utilizzando operatori direzionali.

A questo si può affiancare l'informazione fornita dalle mappe degli edge nel
loro complesso: a partire dall'immagine originale si calcola una mappa degli
edge (per esempio con l'operatore di Frei-Chen), la si soglia e se ne
costruisce l'istogramma delle direzioni.

#figure(
image("images/edge_2.png", width: 60%),
caption: [Calcolo degli edge con l'operatore di Frei-Chen.]
)

Tessiture diverse — per esempio un motivo decorativo circolare e un insieme di triangoli — producono istogrammi
delle direzioni degli edge nettamente distinti: nel primo caso la
distribuzione è pressoché uniforme, nel secondo è concentrata su poche
direzioni dominanti.

#figure(
image("images/edge_3.png", width: 60%),
caption: [Calcolo degli edge con mappatura degli istogrammi delle direzioni.]
)


*Limite fondamentale.* Le misure di tessitura basate sugli istogrammi non
danno alcuna informazione sulla posizione dei pixel rispetto agli altri
pixel. 

Sono stati pertanto sviluppati approcci all'analisi di tessitura che
consentono di tenere conto anche di questa informazione.


=== La matrice di co-occorrenza

Sia $P$ un operatore di posizione e sia $A$ una matrice $k times k$ il cui
elemento $a_(i j)$ è il numero di volte che punti con livello di grigio pari a
$z_i$ si trovano nella posizione specificata da $P$ rispetto a punti con
livello di grigio $z_j$, con $1 <= i, j <= K$.

Se $n$ è il numero totale di coppie di pixel dell'immagine che soddisfano $P$,
si può costruire una matrice $C$ il cui elemento $c_(i j)$ è ottenuto dividendo
$a_(i j)$ per $n$:

$ c_(i j) = a_(i j) / n . $

L'elemento $c_(i j)$ rappresenta una stima della _probabilità congiunta_ che
due punti che soddisfano il criterio $P$ abbiano valori $(z_i, z_j)$.

La matrice $C$ è chiamata *matrice di co-occorrenza* dei livelli di grigio.

Si consideri la seguente immagine, che ha solo tre livelli di grigio
$z_1 = 0$, $z_2 = 1$, $z_3 = 2$:

$ I = mat(
  0, 0, 0, 1, 2;
  1, 1, 0, 1, 1;
  2, 2, 1, 0, 0;
  1, 1, 0, 2, 0;
  0, 0, 1, 0, 1;
) $

Se $P$ è definito come «un pixel a destra e un pixel sotto», la matrice $A$ è

$ A = mat(4, 2, 1; 2, 3, 2; 0, 2, 0), quad n = 16 , $

dove $n = 16$ è il numero totale di coppie di pixel che soddisfano $P$. La
matrice $C$ si ottiene dividendo ciascun elemento di $A$ per $n$.

=== Il vettore di spostamento

In forma equivalente l'operatore di posizione si esprime come un vettore di
spostamento

$ d = (Delta i, Delta j) $

Per l'immagine

$ mat(
  1,1,0,0; 1,1,0,0; 0,0,2,2; 0,0,2,2; 0,0,2,2; 0,0,2,2;
) quad "con" quad d = (3, 1) $

si ottiene la matrice di co-occorrenza

$ C_d = mat(1,0,3; 2,0,2; 0,0,1) . $


  *Due problemi pratici.* Le dimensioni di $A$ dipendono dal numero di livelli
  di grigio distinti presenti nell'immagine: l'approccio può quindi richiedere
  una *riquantizzazione* dei livelli di grigio, affinché $A$ rimanga
  gestibile.

  *Problema non risolto:* la determinazione ottimale di $d$. Spesso si usano
  diversi valori.


Tipicamente si calcolano più matrici, una per ogni combinazione di raggio e
orientazione: per esempio $R = 1$ e $theta = {0degree, 45degree, 90degree,
135degree}$ produce quattro matrici $M_(0degree)$, $M_(45degree)$,
$M_(90degree)$, $M_(135degree)$, ciascuna normalizzata rispetto al proprio
numero di coppie.

Poiché $C$ dipende da $P$, la presenza di determinati pattern di tessitura in
un'immagine può essere investigata definendo opportunamente $P$. 

Più inn generale, il problema può essere posto in questi termini: analizzare la matrice $C$ calcolata per una certa regione, al fine di categorizzare la tessitura
della regione stessa. 

A tal fine è conveniente definire alcuni descrittori del
contenuto di $C$.

Alcuni descrittori sintetici del contenuto della matrice $C$ che
caratterizzano il tipo di texture sono i seguenti.

#table(
  columns: (auto, 1fr),
  stroke: none,
  align: (left + horizon, left + horizon),
  inset: (x: 8pt, y: 7pt),
  table.hline(),
  [$ max_(i,j) (c_(i j)) $], [probabilità massima],
  table.hline(stroke: 0.3pt + luma(200)),
  [$ sum_i sum_j (i - j)^k c_(i j) $], [momento della differenza di ordine $k$],
  table.hline(stroke: 0.3pt + luma(200)),
  [$ sum_i sum_j c_(i j) / (i - j)^k , quad i != j $], [momento inverso della differenza di ordine $k$],
  table.hline(stroke: 0.3pt + luma(200)),
  [$ sum_i sum_j c_(i j)^2 $], [uniformità (energia)],
  table.hline(stroke: 0.3pt + luma(200)),
  [$ - sum_i sum_j c_(i j) log_2 c_(i j) $], [entropia],
  table.hline(),
)

A questi si affiancano, nella formulazione classica di Gonzalez, la
*correlazione*

$ sum_i sum_j ((i - m_r)(j - m_c) c_(i j)) / (sigma_r sigma_c) ,
  quad sigma_r != 0, sigma_c != 0 , $

che misura quanto un pixel è correlato al suo vicino sull'intera immagine (con
intervallo di valori da $-1$ a $1$: $1$ corrisponde a correlazione positiva
perfetta, $-1$ a correlazione negativa perfetta), il *contrasto*

$ sum_i sum_j (i - j)^2 c_(i j) , $

che misura il contrasto di intensità fra un pixel e il suo vicino sull'intera
immagine (vale $0$ per una matrice costante), e l'*omogeneità*

$ sum_i sum_j c_(i j) / (1 + |i - j|) , $

che misura la vicinanza alla diagonale della distribuzione degli elementi di
$C$ (intervallo da $0$ a $1$, con il massimo raggiunto quando $C$ è
diagonale).

Questi descrittori caratterizzano il contenuto di $C$, in quanto i loro valori
sono indicativi del modo in cui si distribuiscono i valori degli elementi di
$C$. 

Per esempio:

- il primo descrittore fornisce un'indicazione della risposta a $P$ più forte;
- il secondo ha valori relativamente bassi quando gli elementi di $C$ hanno
  valori più elevati vicino alla diagonale principale, dove le differenze
  $i - j$ sono più piccole;
- il quarto ha valori più elevati quando i $c_(i j)$ sono uguali fra loro.

I descrittori possono essere adoperati calcolando e memorizzando i loro valori
per un insieme di differenti tessiture tipiche (*database delle
caratteristiche*). Una tessitura incognita può a questo punto essere
classificata in base alla *distanza* tra i descrittori che la caratterizzano e
quelli memorizzati nel database delle caratteristiche.

A titolo di esempio, confrontando un'immagine a rumore casuale, una a pattern
periodico verticale e una a pattern misto, le rispettive matrici di
co-occorrenza normalizzate $G_1 slash n_1$, $G_2 slash n_2$, $G_3 slash n_3$
mostrano valori di entropia decrescenti (dal rumore, massimamente disordinato,
al pattern regolare) e valori di uniformità e omogeneità crescenti.

=== Maschere energetiche e maschere di Laws

Alcune caratteristiche di tessitura, quali lo stato grezzo, la finezza oppure
l'orientazione, possono essere stimate tramite tecniche di filtraggio lineare
locale, ovvero tramite opportune maschere. L'immagine originale viene
convoluta con una maschera e l'immagine trasformata evidenzia la
caratteristica di interesse (per esempio con una maschera «ripple detector»).

Si definiscono cioè un insieme di trasformazioni lineari dei valori di grigio
locali (filtri) in modo tale che la statistica del primo ordine del pixel
trasformato differisca in modo significativo a seconda del tipo di tessitura.

#figure(
image("images/gabbiano.png", width: 40%),
caption: [Applicazione di maschere di Laws a un'immagine di un gabbiano. Le maschere evidenziano le caratteristiche di tessitura dell'immagine.]
)


Le maschere di Laws si costruiscono a partire da quattro vettori
monodimensionali:

#align(center)[
  #table(
    columns: 3,
    stroke: none,
    inset: (x: 10pt, y: 5pt),
    align: (left, left, left),
    [L5], [(Level)], [$[space 1 quad 4 quad 6 quad 4 quad 1 space]$],
    [E5], [(Edge)], [$[space -1 quad -2 quad 0 quad 2 quad 1 space]$],
    [S5], [(Spot)], [$[space -1 quad 0 quad 2 quad 0 quad -1 space]$],
    [R5], [(Ripple)], [$[space 1 quad -4 quad 6 quad -4 quad 1 space]$],
  )
]

con il significato seguente:

- *L5* (gaussiana) fornisce una media locale pesata al centro;
- *E5* (gradiente) risponde agli step edge di riga o di colonna;
- *S5* (LOG) rileva gli spot;
- *R5* (Gabor) rileva le increspature (ripple).

Le configurazioni base possono avere diverse lunghezze; quella a cinque
elementi è la più comune.

A partire dalle configurazioni base si possono creare diverse maschere
bidimensionali, che avranno risposte diverse alle strutture presenti
nell'immagine. 

Le maschere 1D vengono «moltiplicate» per costruire le maschere
2D: per esempio la maschera E5L5 è il prodotto esterno di E5 e L5,

$ vec(-1, -2, 0, 2, 1) times mat(1, 4, 6, 4, 1) =
  mat(
    -1, -4, -6, -4, -1;
    -2, -8, -12, -8, -2;
     0,  0,   0,  0,  0;
     2,  8,  12,  8,  2;
     1,  4,   6,  4,  1;
  ) . $

Le immagini filtrate sono solitamente elaborate con maschere di smoothing più
ampie, per omogeneizzare il risultato.

+ Per ogni pixel si sottrae la media del suo intorno, per ridurre l'effetto
  dell'illuminazione.
+ Si calcolano le maschere $5 times 5$ e si convolvono con l'immagine.
+ Si calcolano le seguenti feature, ottenute mediando le coppie simmetriche:

#align(center)[
  #table(
    columns: 2,
    stroke: none,
    inset: (x: 16pt, y: 4pt),
    align: left,
    [L5E5 / E5L5], [L5S5 / S5L5],
    [L5R5 / R5L5], [E5E5],
    [E5S5 / S5E5], [E5R5 / R5E5],
    [S5S5], [S5R5 / R5S5],
    [R5R5], [],
  )
]

Si ottengono così nove misure di energia di tessitura per ogni pixel.


Applicando le nove feature a un mosaico di campi di texture di Brodatz si
ottengono nove mappe di microstruttura, ciascuna sensibile a un tipo diverso
di struttura locale; le regioni del mosaico risultano nettamente separabili.

Su una scena naturale (tigre nell'erba, recinzione, bandiera, fiori) le stesse
misure, date in pasto a un algoritmo di clustering, producono una
segmentazione in quattro cluster coerente con le regioni percepite. I valori
medi delle nove misure su ciascuna regione (tigre, acqua, recinzione,
bandiera, erba, fiori piccoli, fiori grandi, bordi) costituiscono la firma
numerica della tessitura corrispondente.

=== Momenti di inerzia

Un'ulteriore famiglia di descrittori è data dai momenti invarianti
$phi.alt_1, dots, phi.alt_7$. La loro proprietà caratteristica è di rimanere
sostanzialmente costanti quando l'immagine viene traslata, scalata (per
esempio a metà dimensione), specchiata o ruotata di $45degree$ o $90degree$:
le variazioni riguardano al più il segno, e non il modulo. 

#figure(
image("images/momenti_inerzia.png", width: 50%),
caption: [Esempi di momenti invarianti calcolati su immagini di tessitura. I momenti invarianti rimangono sostanzialmente costanti quando l'immagine viene traslata, scalata, specchiata o ruotata.]
)


=== LBP — Local Binary Pattern

Il Local Binary Pattern è un operatore introdotto da Ojala per l'analisi della
tessitura delle immagini. L'operatore assegna ai pixel di un'immagine, in un
intorno di dimensione $3 times 3$, un valore binario ($0$ o $1$): il valore
binario è assegnato confrontando il valore del pixel con quello del pixel
centrale dell'intorno. 

Se il pixel ha valore superiore o uguale a quello del
pixel centrale gli è assegnato il valore $1$, $0$ in caso contrario.

Le etichette binarie così ottenute vengono moltiplicate per potenze di $2$ e
sommate, in modo da ottenere l'etichetta intera del pixel in esame. Per
esempio, con i pesi

$ mat(1, 2, 4; 128, , 8; 64, 32, 16) $

un pattern $11110001_2$ dà

$ "LBP" = 1 + 16 + 32 + 64 + 128 = 241 . $

Accanto all'etichetta si può calcolare una *misura del contrasto*

$ C = (6 + 7 + 9 + 7) / 5 - (5 + 2 + 1) / 3 = 4.7 , $

cioè la differenza fra la media dei livelli dei pixel «alti» e quella dei
pixel «bassi».


  L'etichetta LBP così ottenuta è invariante rispetto a cambi localmente
  uniformi dei valori di grigio. Inoltre LBP è molto semplice da calcolare.

Nella versione generalizzata di LBP, per ogni pixel viene considerato un
intorno circolare di $P$ punti e di raggio $R$. 

Se gli elementi non ricadono
esattamente su un unico pixel, i loro valori sono ottenuti per
interpolazione.

Il numero di vicini scelto è generalmente pari a $8$;
configurazioni tipiche sono $(P = 8, R = 1.0)$, $(P = 12, R = 2.5)$,
$(P = 16, R = 4.0)$.

Data un'immagine $I(x, y)$, sia $g_c$ il valore del pixel $(x, y)$ e sia $g_p$
il valore di un punto campionato nell'intorno circolare di $(x, y)$ di raggio
$R$ costituito da $P$ punti. 

La tessitura locale nel punto $(x, y)$ è caratterizzata dalla distribuzione congiunta dei valori di grigio dei $P + 1$ punti:

$ T = t(g_c, g_0, g_1, dots, g_(P-1)) . $

Senza perdita di informazione si può sottrarre il valore del pixel centrale ai
punti dell'intorno:

$ T = t(g_c, g_0 - g_c, g_1 - g_c, dots, g_(P-1) - g_c) . $

La distribuzione è poi approssimata assumendo che il valore del pixel centrale
sia statisticamente indipendente dalle differenze:

$ T approx t(g_c) space t(g_0 - g_c, g_1 - g_c, dots, g_(P-1) - g_c) . $

Il primo fattore $t(g_c)$ è la distribuzione dei valori di grigio
nell'immagine $I(x, y)$ e non contiene informazioni interessanti ai fini
dell'analisi delle texture; ci si concentra pertanto sul secondo termine.

Delle differenze viene considerato solo il segno:

$ T approx t(s(g_0 - g_c), s(g_1 - g_c), dots, s(g_(P-1) - g_c)) . $

L'operatore LBP è dunque definito come

$ "LBP"_(P,R)(x, y) = sum_(p=0)^(P-1) s(g_p - g_c) dot 2^p , $

dove $P$ è il numero di punti nell'intorno, $R$ è il raggio dell'intorno e

$ s(z) = cases(1 &"se" z >= 0, 0 &"se" z < 0) $

è la funzione segno.

Il calcolo procede dunque in quattro passi: 
- campionamento dell'intorno
- differenza rispetto al centro
- sogliatura
- moltiplicazione per le potenze di due e somma.

#figure(
image("images/LBP.png", width: 60%),
caption: [Esempio di applicazione dell'operatore LBP.]
)

Sia $U$ la misura di uniformità di un pattern, ovvero il numero di «cambi» da
$1$ a $0$ e viceversa, considerando il pattern in modo circolare. Un pattern è
detto *uniforme* se $U$ è al massimo pari a $2$: per esempio $10000011$,
$11110000$ e $00000000$ sono uniformi, mentre pattern con $U = 4$, $U = 6$ o
$U = 8$ non lo sono.

I pattern binari più interessanti sono quelli uniformi, in quanto
rappresentano le strutture locali più rilevanti (edge, spot, ecc.).
Considerare solo i pattern uniformi permette inoltre di risparmiare memoria: i
pattern totali sono $2^P$, mentre quelli uniformi sono soltanto
$P(P - 1) + 2$.

Poiché in natura i pattern LBP sono generalmente uniformi, possiamo decidere
di scartare quelli non uniformi. Ponendo $P = 8$, tali pattern individuano
delle primitive (micro-texton): *spot*, *spot/flat*, *line end*, *edge*,
*corner*.

#figure(
image("images/LBP_2.png", width: 60%),
caption: [Esempio di applicazione dell'operatore LBP.]
)

==== Il vettore di feature

Il vettore di feature associato a un'immagine è un istogramma (eventualmente
normalizzato) calcolato come segue:

+ l'immagine è partizionata in $k^2$ sottofinestre;
+ per ogni sottofinestra è costruito un istogramma in cui ciascun bin è
  associato a uno specifico pattern; i bin sono in totale $P(P - 1) + 3$:
  $P(P - 1)$ bin per i pattern con $2$ transizioni, $2$ bin per i pattern con
  $0$ transizioni, $1$ bin per i pattern non uniformi;
+ il vettore di feature si ottiene concatenando gli istogrammi calcolati per
  tutte le sottofinestre.

==== Invarianza alla rotazione

LBP è naturalmente invariante ai cambi di illuminazione locale, ma non alla
rotazione: ruotando l'immagine, lo stesso edge produce codici diversi
($15, 30, 60, 120, 240, 225, 195, 135$).

L'invarianza può essere raggiunta mappando tutte le possibili rotazioni dello
stesso pattern su un pattern univoco. Dato che i pattern sono numeri binari,
questo può essere fatto «ruotando» i pattern fino a trovare la configurazione
il cui valore è minimo — nell'esempio precedente, $15$.

Ciò viene ottenuto formalmente definendo l'operatore LBP invariante alla
rotazione nel seguente modo:

$ "LBP"_(P,R)^("ri") = min_i { "ROR"("LBP"_(P,R), i) bar i = 0, dots, P - 1 } , $

dove $"ROR"(x, i)$ rappresenta la rotazione destra bit a bit di $x$ di $i$
posizioni. Ad esempio i pattern $10000010_2$, $00101000_2$ e $00000101_2$
vengono tutti mappati con il codice di valore minimo $00000101_2$.

==== Analisi multiscala

L'operatore può essere applicato a più raggi contemporaneamente: gli
istogrammi calcolati alle diverse scale vengono concatenati, ottenendo una
descrizione multiscala della tessitura.

==== Segmentazione non supervisionata di tessiture

LBP/C — pattern più misura di contrasto — può essere utilizzato per definire
se due pixel «appartengono alla stessa popolazione», cioè alla stessa
tessitura o meno. Sulla base di questo operatore è possibile usare un
algoritmo che consiste in tre fasi:

+ *hierarchical splitting*;
+ *agglomerative merging*;
+ *pixelwise classification*.

==== Texture a colori

Per le tessiture a colori esistono due possibili approcci:

- *colore + texture* calcolata sull'immagine monocromatizzata;
- *texture multispettrale*, calcolata cioè direttamente sui canali.

Nel caso di LBP, l'operatore può essere applicato a immagini RGB concatenando
gli istogrammi relativi a sei operatori LBP: i tre operatori applicati ai
singoli canali RGB e i pattern ottenuti considerando il pixel centrale di un
canale e l'intorno di un altro canale. Nello specifico si utilizzano le
combinazioni

$ (R, G, B, R"-"G, R"-"B, G"-"B) . $

#figure(
image("images/LBP_4.png", width: 60%),
caption: [Esempio di applicazione dell'operatore LBP.]
)

== Approcci nel dominio delle frequenze

L'analisi della tessitura può essere effettuata anche nel dominio delle
frequenze, tramite le trasformate. 

Consintono nel calcolare lo spettro di frequenza dell'immagine, che può essere
ottenuto tramite la trasformata di Fourier o la trasformata wavelet, e ottenere descrittori della tessitura a partire dalle caratteristiche dello spettro.

=== Trasformata di Fourier

La trasformata di Fourier è opportuna per la descrizione della direzionalità
di pattern 2-D di tessitura periodici o semi-periodici, in genere più
facilmente distinguibili come picchi ad alta energia nello spettro di quanto
non siano rilevabili con tecniche operanti nel dominio spaziale, a causa della
località di queste ultime.

Confrontando lo spettro di un'immagine di oggetti disposti casualmente con
quello di oggetti allineati, nel secondo caso si osservano picchi netti lungo
direzioni ben definite.

Una descrizione più globale si può ottenere sommando (integrando) le funzioni
$S_theta (r)$ e $S_r (theta)$ come segue:

$ S(r) = sum_(theta = 0)^(pi) S_theta (r) , quad
  S(theta) = sum_(r = 1)^(R) S_r (theta) , $

dove $R$ è il raggio della circonferenza centrata nell'origine. Queste due
funzioni 1-D costituiscono una descrizione basata sul contenuto di energia
spettrale della tessitura in una regione o in un'intera immagine. Descrittori
quantitativi di queste funzioni possono a loro volta essere determinati nel
modo usuale: media e varianza, posizione del massimo, ecc.

=== Trasformata wavelet
La trasformata wavelet è un'operazione di filtraggio multirisoluzione che
consente di analizzare l'immagine a diverse scale. 

L'immagine viene decomposta in sottobande di frequenza, ciascuna delle quali contiene informazioni su una specifica gamma di frequenze spaziali.

In pratica a ogni divisione, manteniamo una parte di informazione a bassa frequenza (sottobanda LL) e tre parti di informazione ad alta frequenza (sottobande LH, HL, HH).

Alla fine della decomposizione, l'immagine originale è rappresentata da un insieme di sottobande che contengono informazioni su diverse scale e orientamenti.

Un possibile descrittore di texture è dato da media
e varianza delle sotto-finestre ottenute ai vari livelli di decomposizione.

=== Texture mapping

Il texture mapping consiste nell'applicare una tessitura campione alla
superficie di un oggetto tridimensionale, ottenendo un rendering realistico a
partire da una geometria e da un'immagine di tessitura.
