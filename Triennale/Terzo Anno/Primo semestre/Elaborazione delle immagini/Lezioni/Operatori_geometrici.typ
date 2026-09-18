= Operatori geometrici

Le trasformazioni geometriche trovano impiego nell’elaborazione delle immagini.

#figure(
image("images/targa.png", width: 100%),
caption: [Esempio di applicazione di un operatore geometrico per ottenere la corretta visione di una targa automobilistica.],
)

Un operatore geometrico modifica la *posizione spaziale dei pixel* nell'immagine, senza modificarne direttamente il valore.

Le trasformazioni geometriche sono:

+ *dipendenti dalle coordinate* del pixel;
+ *indipendenti dal contesto* dei pixel circostanti;
+ *indipendenti dal valore* del pixel.

Se $f_x$ applicato alle coordinate $(x,y)$ produce la nuova coordinata $x'$ e $f_y$ produce la nuova coordinata $y'$, allora la trasformazione geometrica può essere rappresentata come:

$ x' = f_x(x,y) $ 
$ y' = f_y(x,y) $

La trasformazione complessiva delle coordinate è quindi:

#align(center,
$(x',y') = (f_x(x,y), f_y(x,y))$
)

Il valore del pixel viene invece mantenuto, quindi:

#align(center,
$I'(x',y') = I(x,y)$
)

In altre parole, l'operatore geometrico *sposta il pixel* dalla posizione $(x,y)$ alla posizione $(x',y')$, lasciandone invariato il valore.

#figure(
image("images/trasformata_geom.png", width: 50%),
caption: [Esempio di trasformazione geometrica di un'immagine.],
)

Un problema di alcune trasformazioni geometriche compare nelle rotazioni, dove una parte di immagine risulta esere nera:

#figure(
image("images/rotazione.png", width: 60%),
caption: [Esempio di rotazione di un'immagine.],
)

Che problemi possono sorgere se la trasformazione fosse:

$ X’=0.66X+Y quad "e" quad Y’=0.5X+2Y $

#figure(
image("images/t_1.png", width: 50%),
caption: [Esempio di trasformazione geometrica con valori a virgola mobile.],
)

Se la trasformazione spaziale applicata fosse quella dell’esempio, i pixel dopo la
trasformazione potrebbero venirsi a trovare in posizioni “intermedie” fra quelle possibili.

Le coordinate dei pixel possono assumere solo certi valori, quindi se la trasformazione produce coordinate non intere, il pixel risultante non può essere rappresentato correttamente.

In prima approssimazione potremmo arrotondare le coordinate risultanti all’intero più vicino.

== Scaling d'immagini

Considerazioni analoghe alle precedenti possono essere fatte per quanto riguarda il cambiamento di scala delle immagini, detto *scaling*, che comprende sia la *magnificazione* sia la *contrazione*.

Le operazioni di *sovra-campionamento* (*zooming* o magnificazione) e *sottocampionamento* (*shrinking* o contrazione) vengono effettuate direttamente sulle immagini digitali.

Anche lo scaling richiede due fasi:

+ Creazione di nuove locazioni di pixel
+ Assegnazione dei valori di grigio ai nuovi pixel

Un caso particolare di questo metodo di interpolazione è la *replicazione dei pixel*, utile quando il rapporto di magnificazione è un numero intero. È anche il metodo utilizzato per mostrare gli effetti della variazione di risoluzione a parità di dimensioni dell'immagine.

Ad esempio, per uno zoom di fattore $2$ è sufficiente duplicare ogni colonna e, successivamente, duplicare ogni riga dell'immagine così ottenuta.


=== Zooming per replicazione

La risoluzione di un'immagine può essere fittiziamente aumentata mediante un'operazione di *zooming*.

#figure(
image("images/zoom.png", width: 60%),
caption: [Esempio di zooming di un'immagine.],
)


Il più semplice operatore di zooming è la *replicazione*: per ogni pixel dell'immagine si copia lo stesso valore in una griglia di $N times N$ pixel.

Ad esempio, con $N = 2$, ogni pixel viene replicato in una griglia di $2 times 2$ pixel, mantenendo quindi lo stesso valore di grigio nelle quattro nuove posizioni.
#figure(
image("images/zoom_2.png", width: 60%),
caption: [Esempio di zooming di un'immagine con replicazione con immagine ridotta di 2^N a N crescete, e poi ingrandita a 1024x1024.],
)

== ForwardMapping dei pixel 

Nelle trasformazioni geometriche e nello scalining non è appropriato fare un forward mapping:

#figure(
image("images/mapping_3.png", width: 60%),
caption: [Problema del forward mapping.],
)

ed assegnare semplicemente il valore del pixel di ingresso al pixel di uscita più
vicino (nearest neighbor mapping): infatti l’immagine di uscita potrebbe contenere dei
punti nei quali nessun pixel di ingresso risulta trasferito ovvero dei punti provenienti da
più pixel dell’immagine di ingresso:
#figure(
image("images/mapping_2.png", width: 60%),
caption: [Esempio teorico di forward mapping a valori non interi.],
)

Problema: l’immagine di destinazione può avere dei “buchi” (valori non definiti)

Risultati che si potrebbero ottenere applicando ai pixel dell’immagine di
ingresso una trasformazione geometrica ipotizzata di scaling e di rotazione:
#figure(
image("images/mapping_4.png", width: 60%),
caption: [Esempio di forward mapping con buchi nell'immagine di uscita.],
)

== Inverse Mapping dei pixel

L'*inverse mapping* è un metodo utilizzato per evitare i problemi del *forward mapping*.

=== Soluzione 1

Nel *forward mapping*, ogni pixel dell'immagine di ingresso viene trasformato e portato nella corrispondente posizione dell'immagine di uscita. Questo può generare problemi, ad esempio pixel dell'immagine di uscita non assegnati.

Con l'*inverse mapping* si procede al contrario: per ogni pixel dell'immagine di uscita si calcola la posizione del pixel corrispondente nell'immagine di ingresso.

Si genera quindi un'immagine di uscita vuota delle dimensioni corrette e, per ogni suo pixel, si calcolano le coordinate corrispondenti nell'immagine di ingresso mediante la trasformazione inversa:

#align(center,
$(x,y) = f^(-1)(x',y')$
)

Il valore del pixel dell'immagine di ingresso viene quindi assegnato al corrispondente pixel dell'immagine di uscita.

#figure(
image("images/mapping_6.png", width: 60%),
caption: [Esempio di inverse mapping.],
)

Un esempio virtuale di inverse mapping è il seguente: per ogni pixel dell'immagine di uscita si calcola la posizione del pixel corrispondente nell'immagine di ingresso e si assegna il valore del pixel di ingresso al pixel di uscita.

#figure(
image("images/mapping_7.png", width: 60%),
caption: [Esempio di inverse mapping.],
)

=== Soluzione 2

Un altro problema da considerare è che il mapping inverso può generare *coordinate non intere*.

Per ogni pixel dell'immagine di uscita si ottiene quindi una posizione che può non corrispondere esattamente a un pixel dell'immagine di ingresso.

Che valore diamo quindi al pixel?

È necessario stimare un valore approssimato analizzando l'intorno della posizione calcolata nell'immagine originale. Esistono diverse strategie di interpolazione, che permettono di stimare il valore del pixel da riportare nell'immagine finale.

#figure(
image("images/mapping_8.png", width: 40%),
caption: [Esempio di inverse mapping.],
)

Una delle strategie più semplici è la *Nearest Neighbor Interpolation*, che assegna al pixel il valore del pixel dell'immagine originale più vicino alla posizione calcolata.

È una tecnica molto veloce, ma produce immagini di qualità non elevata, soprattutto quando è necessario ingrandire o trasformare significativamente l'immagine.

=== Interpolazione

Quando il mapping inverso produce coordinate non intere, il punto calcolato non coincide con un pixel dell'immagine originale. È quindi necessario stimare il valore del pixel corrispondente.

Una possibilità è utilizzare l'*interpolazione lineare*, in cui il valore viene stimato considerando i pixel vicini e assegnando loro un peso in funzione della distanza dalla posizione calcolata.

#figure(
image("images/int.png", width: 70%),
caption: [Esempio di inverse mapping con interpolazione lineare.],
)

=== Interpolazione bilineare

L'*interpolazione bilineare* considera i *4 pixel che circondano* la posizione calcolata.

Il valore del nuovo pixel viene ottenuto come *media pesata* dei valori dei quattro pixel, dove il peso di ciascun pixel dipende dalla sua distanza dalla posizione da interpolare: i pixel più vicini hanno un peso maggiore, mentre quelli più lontani hanno un peso minore.

L'interpolazione viene effettuata in due passaggi:

+ Prima si applica l'interpolazione lineare lungo una direzione, ad esempio orizzontale;
+ Poi si applica nuovamente l'interpolazione lineare lungo l'altra direzione, ad esempio verticale.

#figure(
image("images/int_2.png", width: 70%),
caption: [Esempio di inverse mapping con interpolazione bilineare.],
)

In questo modo si ottiene un valore più preciso rispetto alla *Nearest Neighbor Interpolation* e un'immagine generalmente più uniforme e di qualità migliore.

L'interpolazione produce un risultato piu smooth rispetto alla soluzione con il nearest neighbor, ma richiede più calcoli rispetto alla semplice assegnazione del valore del pixel più vicino:
#figure(
image("images/int_3.png", width: 70%),
caption: [Esempio di inverse mapping con interpolazione lineare.],
)
#figure(
image("images/int_4.png", width: 50%),
caption: [Esempio di inverse mapping con interpolazione bilineare.],
)

Ora vediamo un esempio di applicazione di nearset neighbor, dell'interpolazione bilineare e dell'interpolazione bicubica su un'immagine di esempio:
 #figure(
image("images/int_5.png", width: 50%),
caption: [Esempio di inverse mapping con interpolazione bilineare.],
)

=== Tipi di interpolazione
Ci sono diversi tipi di interpolazione, ognuno con i propri vantaggi e svantaggi:

+ *Nearest Neighbor Interpolation*: è la più semplice e veloce, ma produce immagini di qualità inferiore e può generare un effetto a blocchi.

+ *Interpolazione lineare*: stima il valore del pixel utilizzando una media pesata dei pixel vicini. È più precisa della Nearest Neighbor, ma richiede un numero maggiore di calcoli.

+ *Interpolazione bilineare*: applica l'interpolazione lineare lungo entrambe le direzioni, considerando i 4 pixel che circondano la posizione da stimare. Offre una qualità migliore, ma richiede più calcoli.

+ *Interpolazione cubica*: utilizza una funzione cubica per stimare il valore del pixel considerando un numero maggiore di pixel vicini. Permette di ottenere risultati più uniformi, ma è più complessa e lenta.

+ *Interpolazione bicubica*: estende l'interpolazione cubica a entrambe le direzioni dell'immagine. Considera un intorno di $4 times 4$ pixel e permette generalmente di ottenere una qualità elevata, a costo di un maggiore numero di calcoli.


== Trasformazioni geometriche di base
Le trasformazioni geometriche di base comprendono:
+ Traslazione
+ Scaling
+ Riflessione
+ Rotazione

=== Traslazione
La traslazione è una trasformazione geometrica che sposta ogni pixel dell'immagine di un certo numero di unità lungo le direzioni orizzontale e verticale:

$ (x,y) arrow (x + a, y + b) $

 #figure(
image("images/translate.png", width: 35%),
caption: [Esempio di traslazione di un'immagine.],
)

=== Scaling

Lo scaling è una trasformazione geometrica che modifica le dimensioni dell'immagine, ingrandendola o riducendola. La trasformazione può essere rappresentata come:

$ (x,y) arrow (a x, b y) $

#figure(
  image("images/scaling.png", width: 35%),
  caption: [Esempio di scaling di un'immagine.],
)

Ci aspetteremmo che l'immagine risultante sia più grande o più piccola rispetto all'originale, a seconda dei valori di $a$ e $b$. 

In realtà, la corretta soluzione, nell'immagine sopra, è la seconda. Anche se stiamo semplicemente moltiplicando le coordinate, questo significa modificare la *distanza tra i pixel*: se $a$ o $b$ sono maggiori di $1$, le distanze aumentano e l'immagine viene ingrandita; se invece sono compresi tra $0$ e $1$, le distanze diminuiscono e l'immagine viene ridotta.

In particolare, l'operazione matematica di scaling $ (x,y) arrow (a x, b y) $ avviene sempre *rispetto all'origine degli assi* $(0,0)$, non rispetto al centro o a un vertice dell'oggetto. Analizzando i due casi mostrati nell'immagine:

- *Il primo riquadro (ancorato all'origine):* Il vertice in basso a sinistra della figura coincide con l'origine degli assi $(0,0)$. Poiché $0 dot a = 0$ e $0 dot b = 0$, le coordinate di quel vertice rimangono inalterate. L'oggetto si espande "sul posto" perché il suo punto di ancoraggio è vincolato all'origine.
- *Il secondo riquadro (la soluzione generale corretta):* Il quadrato originale è staccato dall'origine. Moltiplicando le coordinate di ogni suo punto per i fattori di scala (in questo caso $a=2$ e $b=3$), non aumenti solo le dimensioni dell'oggetto, ma scali anche la sua *distanza dall'origine*. Di conseguenza, la figura non solo si ingrandisce, ma subisce un vero e proprio spostamento nello spazio, finendo più a destra e più in alto.

Questo è il motivo per cui, nella grafica computerizzata, se si desidera ingrandire un oggetto mantenendolo fermo nella sua posizione originale (come ci si aspetterebbe intuitivamente), è necessario comporre più operazioni: prima traslare l'oggetto in modo che il suo centro coincida con l'origine, poi applicare lo scaling, e infine applicare la traslazione inversa per riportarlo al punto di partenza:
#figure(
  image("images/scaling_2.png", width: 30%),
  caption: [Esempio di scaling di un'immagine.],
)

=== Riflessione

La *riflessione* ribalta l'immagine rispetto a una retta, modificando il verso delle coordinate ma mantenendo inalterate le dimensioni e le distanze tra i pixel.

La riflessione rispetto all'asse $x$ mantiene invariata la coordinata $x$ e cambia il segno di $y$:

$ (x,y) arrow (x,-y) $

La corrispondente matrice è:

$
mat(
x';
y'
)
=

mat(
1, 0;
0, -1
)
mat(
x;
y
)
$

Analogamente, la riflessione rispetto all'asse $y$ mantiene invariata $y$ e cambia il segno di $x$:

$ (x,y) arrow (-x,y) $

con matrice:

$
mat(
x';
y'
)
=

mat(
-1, 0;
0, 1
)
mat(
x;
y
)
$

Infine, una riflessione rispetto all'origine cambia il segno di entrambe le coordinate:

$ (x,y) arrow (-x,-y) $

e può essere rappresentata dalla matrice:

$
mat(
-1, 0;
0, -1
)
$

#figure(
  image("images/riflessione.png", width: 30%),
  caption: [Esempio di riflessione di un'immagine.]
)

=== Rotazione

La *rotazione* modifica l'orientamento dell'immagine ruotando ogni punto attorno a un centro di rotazione.

Considerando una rotazione attorno all'origine di un angolo $theta$, le nuove coordinate sono:

$
(x,y) arrow (x cos(theta) - y sin(theta), x sin(theta) + y cos(theta))
$

La trasformazione può essere rappresentata tramite la matrice di rotazione:

$
mat(
x';
y'
)
=
mat(
cos(theta), -sin(theta);
sin(theta), cos(theta)
)
mat(
x;
y
)
$

dove $theta > 0$ indica una rotazione antioraria, mentre $theta < 0$ indica una rotazione oraria.

La rotazione mantiene inalterate le distanze tra i punti e quindi non modifica le dimensioni dell'immagine, ma cambia la sua orientazione.

#figure(
  image("images/rotazione_1.png", width: 35%),
  caption: [Esempio di rotazione di un'immagine.]
)

=== Shear

Lo *shear* è una trasformazione geometrica che inclina l'immagine lungo una delle due direzioni. 

A differenza della rotazione, non ruota semplicemente l'immagine, ma modifica progressivamente la posizione dei pixel in funzione della loro coordinata.

Lo *shear orizzontale* modifica la coordinata $x$ in funzione di $y$:

$ (x,y) arrow (x + a y, y) $

e può essere rappresentato dalla matrice:

$
mat(
x';
y'
)
=

mat(
1, a;
0, 1
)
mat(
x;
y
)
$

dove $a$ determina l'intensità e la direzione dell'inclinazione.

Analogamente, lo *shear verticale* modifica la coordinata $y$ in funzione di $x$:

$ (x,y) arrow (x, y + b x) $

con matrice:

$
mat(
x';
y'
)
=

mat(
1, 0;
b, 1
)
mat(
x;
y
)
$

dove $a$ determina l'intensità e la direzione dell'inclinazione.

Analogamente, lo *shear verticale* modifica la coordinata $y$ in funzione di $x$:

$ (x,y) arrow (x, y + b x) $

con matrice:

$
mat(
x';
y'
)
=

mat(
1, 0;
b, 1
)
mat(
x;
y
)
$

In entrambi i casi, le dimensioni dei pixel non vengono uniformemente scalate: l'immagine viene invece *deformata*, assumendo un aspetto inclinato.

#figure(
  image("images/shear.png", width: 30%),
  caption: [Esempio di trasformazione shear.]
)

=== Recap trasformazioni geometriche di base

#figure(
  image("images/geom.png", width: 55%),
  caption: [Tabella riassuntiva delle trasformazioni geometriche di base.]
)

== Trasformazioni geometriche in coordinate omogenee

Per semplificare la concatenazione delle operazione le coordinate regolari
possono essere convertite in coordinate omogenee. 

Una coordinata omogenea è rappresentata da un vettore a tre componenti $(x,y,w)$, dove $w$ è un fattore di scala:

$
 v = mat(x;y) quad hat(v) = mat(hat(x); hat(y); w) = mat(w x; w y; w)  $


 Le coordinate regolari possono essere ottenute dividendo le prime due componenti per $w$:

$
(x,y) = mat(x/w; y/w)
$

Possiamo riscrivere le trasformazioni geometriche di base in forma matriciale utilizzando le coordinate omogenee:
#figure(
  image("images/matrici_affini.png", width: 70%),
  caption: [Tabella riassuntiva delle trasformazioni geometriche di base in coordinate omogenee.]
)

Possiamo allora concatenare le trasformazioni geometriche di base in un'unica *matrice di trasformazione*, che può essere applicata a tutte le coordinate dei pixel dell'immagine.

=== Matrice di trasformazione

Utilizzando le *coordinate omogenee*, un punto dell'immagine viene rappresentato come:

$
mat(x; y; 1)
$

Una trasformazione geometrica può quindi essere espressa attraverso una matrice $3 times 3$:

$
mat(x'; y'; 1) =
A_"tot" dot mat(x; y; 1)
$

dove la matrice complessiva ha la forma:

$
A_"tot" =
mat(
a_11, a_12, a_13;
a_21, a_22, a_23;
0, 0, 1
)
$

I primi quattro coefficienti descrivono principalmente le trasformazioni lineari, come *rotazione*, *scaling* e *shear*, mentre $a_13$ e $a_23$ descrivono la *traslazione*.

=== Concatenazione delle trasformazioni

Più trasformazioni possono essere concatenate semplicemente moltiplicando le rispettive matrici.

Ad esempio, una traslazione di $(d_x, d_y)$ può essere rappresentata come:

$
mat(x'; y'; 1) =

mat(x + d_x; y + d_y; 1)
$

e quindi:

$
mat(x'; y'; 1) = 
mat(
1, 0, d_x;
0, 1, d_y;
0, 0, 1
)
dot
mat(x; y; 1)
$

Se abbiamo più trasformazioni, le relative matrici vengono moltiplicate tra loro ottenendo una singola matrice $A_"tot"$.

L'ordine delle trasformazioni è importante, perché la moltiplicazione tra matrici *non è commutativa*.

=== Rotazione attorno a un punto

Consideriamo ora il caso in cui vogliamo ruotare un'immagine di un angolo $alpha$ attorno a un punto generico $(x_c, y_c)$.

Per farlo dobbiamo concatenare tre trasformazioni:

+ *Traslazione*: spostiamo il centro $(x_c, y_c)$ nell'origine.
+ *Rotazione*: ruotiamo l'immagine di un angolo $alpha$ attorno all'origine.
+ *Traslazione*: riportiamo l'origine nella posizione originale.

La trasformazione complessiva è quindi:

$
mat(x'; y'; 1) = 
underbrace(
mat(
1, 0, x_c;
0, 1, y_c;
0, 0, 1
),
text("translation by (x_c, y_c)")
)
dot
underbrace(
mat(
cos alpha, -sin alpha, 0;
sin alpha, cos alpha, 0;
0, 0, 1
),
text("rotation by alpha")
)
dot
underbrace(
mat(
1, 0, -x_c;
0, 1, -y_c;
0, 0, 1
),
text("translation by (-x_c, -y_c)")
)
dot
mat(x; y; 1)
$

=== Matrice complessiva

Moltiplicando le tre matrici otteniamo un'unica matrice di trasformazione:

$
A_"tot" = mat(
cos alpha, -sin alpha, x_c · (1 - cos alpha) + y_c · sin alpha;
sin alpha, cos alpha, y_c · (1 - cos alpha) - x_c · sin alpha;
0, 0, 1
)
$

Pertanto, invece di applicare separatamente le tre trasformazioni, possiamo applicare direttamente $A_"tot"$ al punto:

$
mat(x'; y'; 1) = A_"tot" dot mat(x; y; 1)
$

Sviluppando il prodotto matriciale otteniamo le coordinate del punto trasformato:

$
mat(
x_c + (x - x_c) · cos alpha - (y - y_c) · sin alpha;
y_c + (x - x_c) · sin alpha + (y - y_c) · cos alpha;
1
)
$

ovvero:

$
x' = x_c + (x - x_c) · cos alpha - (y - y_c) · sin alpha
$

$
y' = y_c + (x - x_c) · sin alpha + (y - y_c) · cos alpha
$

In questo modo possiamo rappresentare una trasformazione complessa attraverso una *singola matrice*, semplificando l'applicazione della trasformazione a tutti i pixel dell'immagine.


Usando le coordinate omogenee possiamo quindi esprimere qualsiasi combinazione di traslazione, rotazione e scala e sgambatura con un singola matrice chiamata “affine mapping” che avrà la seguente forma e i cui coefficienti sono trovati semplicemente combinando le diverse trasformazioni:

$
 mat(x';y';1) = mat(a_11, a_12, a_13; a_21, a_22, a_23; a_31, a_32, a_33) mat(x; y; 1)  $


Le trasformazioni geometriche che abbiamo visto sono trasformazioni puntuali che non
dovrebbero modificare il valore del pixel.
In alcuni casi tale valore può non essere definito. 

Vi è quindi la necessità di applicare le strategie di approssimazione del valore dei pixel precedentemente illustrati. 

== Combinazioni di immagini - dissolvenza

Un modo semplice per combinare due immagini consiste nell'interpolare i valori dei pixel delle due immagini.

L'immagine risultante può essere ottenuta come combinazione pesata:

$ I_t = (1 - t) I_1 + t I_2 $

dove $t in [0, 1]$ determina quanto ciascuna immagine contribuisce al risultato.

+ Per $t = 0$ si ottiene interamente $I_1$.
+ Per $t = 1$ si ottiene interamente $I_2$.
+ Per $t = 0.5$ si ottiene un'immagine a metà strada tra le due.

Nell'industria cinematografica questa operazione è chiamata *dissolvenza incrociata* (*cross-fade*).

Il problema è che questa operazione presuppone che le due immagini siano *allineate*. Se, invece, le immagini non sono allineate, i pixel corrispondenti nelle due immagini potrebbero rappresentare punti diversi della scena.

In questo caso è necessario combinare:

* *trasformazioni geometriche*, per allineare le immagini;
* *operazioni puntuali sui pixel*, per combinarne i valori.

Per applicare una trasformazione geometrica è necessario stimarne i parametri. Questo viene fatto utilizzando delle *coppie di punti corrispondenti*, costituite da un punto nell'immagine sorgente e dal corrispondente punto nell'immagine destinazione.

A partire da queste corrispondenze è quindi possibile stimare la trasformazione geometrica necessaria per allineare le due immagini, per poi procedere con la loro combinazione.

#figure(
  image("images/comb_i.png", width: 40%),
  caption: [Esempio di combinazione di immagini con dissolvenza incrociata.],
)

== Metamorfosi
Per la metamorfosi di due immagini è necessario definire una sequenza di trasformazioni geometriche e di combinazioni dei pixel:

#figure(
  image("images/metaù.png", width: 40%),
  caption: [Esempio di metamorfosi di due immagini.],
)

- Si definiscono l’immagine d’origine e di destinazione
- si definiscono alcune caratteristiche (feature) che devono corrispondere
- si trasformano geometricamente le immagini sull’immagine intermedia
- si combinano con pesi diversi le immagini d’origine e di destinazione

#figure(
  image("images/meta_1.png", width: 40%),
  caption: [Esempio di combinazione di immagini con dissolvenza incrociata.],
)

== Animazione facciale

Possiamo animare un volto umano in modo realistico utilizzando delle molle per simulare la pelle e i muscoli del viso ancorando una serie di punti di controllo (feature) a delle posizioni fisse e muovendo altri punti di controllo per deformare l’immagine del volto:
#figure(
  image("images/anim.png", width: 40%),
  caption: [Esempio di combinazione di immagini con dissolvenza incrociata.],
)
