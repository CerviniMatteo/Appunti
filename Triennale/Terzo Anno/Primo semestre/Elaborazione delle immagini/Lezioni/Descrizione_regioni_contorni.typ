= Descrizione regioni e contorni

La descrizione delle regioni e dei contorni di un'immagine è un aspetto fondamentale nell'elaborazione delle immagini. Essa permette di identificare e analizzare le caratteristiche strutturali presenti in un'immagine, facilitando compiti come il riconoscimento di oggetti, la segmentazione e l'analisi delle forme.

== Matching e Riconoscimento di forme

Schema degli algoritmi di riconoscimento:
+ Rappresentazione/descrizione del modello
+ Identificazione di possibili candidati (ROI) nell’immagine (e.g. mediante segmentazione)
+ Rappresentazione/descrizione dei candidati
+ Confronto delle rappresentazioni/descrizioni dei modelli e dei candidati
+ Decisione 

#figure(
image("images/riconoscimento.png", width: 40%),
  caption: [Esempio di riconoscimento di forme mediante matching di descrittori.],
)

Per confrontare le descrizioni/rappresentazioni degli oggetti ho bisogno di definire una distanza.

Una distanza deve soddisfare le seguenti proprietà:
$
P_1 &: d(I,I) = d(J,J)              && "self-similarity" \
P_2 &: d(I,J) >= d(I,I)             && "minimality" \
P_3 &: d(I,J) = d(J,I)              && "symmetry" \
P_4 &: d(I,K) + d(K,J) >= d(I,J)    && "triangular inequality"
$

L’analisi dell’immagine o degli oggetti dell’immagine serve per:
- Classificare le immagini (globalmente).
- Misurare, localizzare, riconoscere gli oggetti nella scena

#figure(
image("images/riconoscimento_2.png", width: 70%),
  caption: [Esempio reale di pipeline di riconoscimento.],
)

== Rappresentazione

Idealmente la descrizione dovrebbe essere:
- Sufficiente (per il raggiungimento dello scopo)
  #figure(
  image("images/rappresentazione_2.png", width: 50%),
    caption: [Esempio di rappresentazione sufficiente.],
  )
- Si ampia applicabilità (capace di descrivere molte classi di oggetti)
  #figure(
  image("images/rappresentazione_3.png", width: 40%),
    caption: [Esempio di rappresentazione ampia.],
  )
- Non ambigua (due oggetti distinti non possono avere la medesima rappresentazione)
- Unica (ogni oggetto distinto ha una univoca descrizione)
  #figure(
  image("images/rappresentazione_4.png", width: 50%),
    caption: [Esempio di rappresentazione non ambigua e unica.],
  )
- Stabile rispetto al rumore o a picole perterbazioni (la rappresentazione non cambia significativamente se l’oggetto cambia leggermente):

  #figure(
  image("images/rappresentazione_7.png", width: 50%),
    caption: [Esempio di rappresentazione stabile.],
  )

  - Stabile rispetto al rumore o a grandi perterbazioni 
  #figure(
  image("images/rappresentazione_8.png", width: 70%),
    caption: [Esempio di rappresentazione stabile.],
  )
  - Nella pratica non sempre la differenza fra pixel omologhi e’ significativa.
  - E’ spesso necessario trasformare/elaborare l’immagine
- Invariante per rotazione, traslazione e scala (se richiesto)
  #figure(
  image("images/rappresentazione_5.png", width: 30%),
    caption: [Esempio di rappresentazione invariante.],
  )
- Generativa (e’ possibile ricostruire l’oggetto a partire dalla sua rappresentazione)
  #figure(
  image("images/rappresentazione_6.png", width: 30%),
    caption: [Esempio di generazione.],
  )
- Conveniente (per gli scopi dell’applicazione)
  #figure(
  image("images/rappresentazione_9.png", width: 80%),
    caption: [Esempio di rappresentazione conveniente.],
  )
#figure(
image("images/rappresentazione.png", width: 50%),
  caption: [Esempio reale di pipeline di rappresentazione.],
)


 #figure(
  image("images/rappresentazione_10.png", width: 50%),
    caption: [Esempio di rappresentazione stabile.],
  )

Molto spesso non riusciamo ad individuare le feature da usare se non in termini troppi vaghi .
Altrettanto spesso le feature a cui noi ci riferiamo o ci piacerebbe
usare sono di “alto livello”:
#figure(
image("images/rappresentazione_11.png", width: 50%),
  caption: [Esempio di rappresentazione di alto livello.],
)

#figure(
image("images/rappresentazione_12.png", width: 50%),
  caption: [Esempio di rappresentazione a diversi livelli.],
)

Supponiamo fatto il labeling delle componenti connesse.

Ogni componente connessa e’ una regione:

#figure(
image("images/rappresentazione_13.png", width: 50%),
  caption: [Esempio di rappresentazione di regioni.]
)

La rappresentazione di una regione può essere basata su
caratteristiche esterne (cioè del boundary), su caratteristiche interne (cioè legate ai pixel che la compongono), o su caratteristiche topologiche (cioè legate a caratteristiche che rimangono inalterate quando una figura viene deformata a piacere).

In generale, una rappresentazione esterna è conveniente quando sono importanti le caratteristiche di forma della regione, mentre una rappresentazione interna è più adeguata se si ritengono importanti caratteristiche della superficie, come il colore o la tessitura.

Spesso piu’ tipi di caratteristiche sono importanti (per esempio, nel retrieval di immagini basato sul contenuto).

Una volta scelte le caratteristiche da rappresentare, ne va effettuata una descrizione appropriata allo scopo finale della elaborazione, mediante appositi descrittori.

Tre possibili approcci per la rappresentazione e la descrizione:
- Contorni (boundary-based)
  #figure(
  image("images/rappresentazione_14.png", width: 50%),
    caption: [Esempio di rappresentazione di regioni tramite contorni.]
  )
- Regioni: 
  - Binarie vs non binarie
  - Relazioni fra regioni
  #figure(
    image("images/rappresentazione_16.png", width: 60%),
      caption: [Esempio di rappresentazione di regioni.]
    )
- Topologia (topology-based)
#figure(
image("images/rappresentazione_15.png", width: 50%),
  caption: [Esempio di rappresentazione di regioni tramite topologia.]
)

Il contorno C di una figura F è il sottoinsieme di F i cui punti hanno distanza unitaria da F\*.

== Estrazone dei contorni

Per l’estrazione del contorno di un oggetto (ovvero della sequenza ordinata di pixel che lo compongono) viene normalmente impiegata una semplice tecnica di inseguimento che percorre il bordo sempre nella stessa direzione fino ad incontrare un pixel già visitato

#figure(
image("images/contorno_3.png", width: 28%),
  caption: [Esempio di estrazione dei contorni.],
)

Si può effettuare l'etichettatura combinata di regioni e contorno. 

L'immagine viene attraversata dall'alto a sinistra in basso a destra una riga alla volta. 

#figure(
image("images/contorni_4.png", width: 40%),
  caption: [Esempio di estrazione dei contorni.],
)

In (a), si trova il primo punto A sul bordo esterno della regione. 

Partendo dal punto A, i pixel sul bordo lungo il contorno esterno vengono visitati ed etichettati fino a raggiungere nuovamente A. 

In (b), si trova il primo punto B su un contorno interno. 

I pixel lungo il contorno interno vengono visitati ed etichettati fino a raggiungere nuovamente il punto B (c). 

In (d), sivtrova un punto C già etichettato su un contorno interno. 

La sua etichetta si propaga lungo la riga dell'immagine all'interno della regione

== Chain code

Il chian code (o Codice di Freeman) descrive esattamente oggetti binari.

Il contorno e’ considerato come un percorso 4- o 8-connesso.

Dato un punto di inizio (x,y), si codifica la sequenza ordinata dei singoli passi di cui consiste il contorno. 

I passi sono ordinati come in figura.


#figure(
image("images/chain.png", width: 70%),
  caption: [Esempio di chain code.],
)

Forte compressione dei dati.

Generativo.

Non invariante. 

Molto sensibile al rumore.

#figure(
image("images/chain_2.png", width: 70%),
  caption: [Esempio di chain code.],
)
#figure(
image("images/chain_3.png", width: 50%),
  caption: [Esempio di chain code diversi dello stesso contorno.],
)

Possiamo ruotare la stringa $S_2$, confrontandola con $S_1$.

Se una delle rotazioni di $S_2$ coincide con $S_1$, allora i due contorni sono uguali.

#figure(
image("images/chain_4.png", width: 60%),
  caption: [Esempio di chain code a 4 e 8 connesso.],
)

A partire dal chain code si possono calcolare area, perimentro ed
altre feature.

Per renderlo invariante rispetto a traslazioni, rotazioni e scale, si può usare il differenziale del chain code.

Codifichiamo quindi le differenze fra i passi successivi del chain code, ottenendo un nuovo codice che descrive la sequenza di angoli fra i passi successivi.

#figure(
image("images/chain_5.png", width: 70%),
  caption: [Esempio di chain code angolo invariante.],
)

Si prende poi il modulo 8 di ogni differenza, ottenendo un nuovo codice che descrive la sequenza di angoli fra i passi successivi.

E si tiene come buono quello con il numero più piccolo.

== Aprossimazione poligonale

Dato il boundary, si considera un poligono di perimetro minimo contenuto in un insieme di celle concatenate. 

#figure(
image("images/pol.png", width: 70%),
  caption: [Esempio di applicazione dell'approssimazione poligonale.],
)

Il poligono di minimo perimetro è quello che meglio approssima la geometria della striscia di celle, appoggiandosi alle pareti delle celle e seguendo, in genere, il percorso più breve


#figure(
image("images/pol_2.png", width: 60%),
  caption: [Esempio di applicazione dell'approssimazione poligonale.],
)

Gli algoritmi per l’approssimazione poligonale possono essere
classificati in:
- algoritmi di accrescimento
- algoritmi di scomposizione
- algoritmi mist

=== Algoritmo di accrescimento: esempio.
+ Identificazione di un punto di inizio e specifica dell’errore massimo H
+ Accrescimento del tratto considerato sino che questi e’ contenutoin una finestra di altezza H
+ Approssimazione del tratto considerato con un segmento
+ Iterazione dei passi 2) e 3) 

#figure(
image("images/pol_3.png", width: 60%),
  caption: [Esempio di applicazione dell'approssimazione poligonale di tipo accrescimento.],
)
=== Algoritmo di scomposizione: esempio.
+ dividere la curva in tratti compresi fra i vertici piu’ “pronunciati”
+ Identificare i tratti che non soddisfano il criterio scelto. E.g.:
  - massimo errore
  - errore medio
+ Dividere i tratti che non soddisfano il criterio usando
  - il punto piu’ lontano dalla retta approssimante
  - il vertice piu’ “pronunciato”
+ Per ogni tratto, iterare i punti 2) e 3)
+  approssimazione dei tratti risultanti con segmenti

#figure(
image("images/pol_4.png", width: 60%),
  caption: [Esempio di applicazione dell'approssimazione poligonale di tipo scomposizione.],
)

=== Algoritmo misto (split and merge) esempio.
+ Applicazione di un algoritmo di scomposizione
+ Pppressione dei vertici spuri


#figure(
image("images/pol_5.png", width: 60%),
  caption: [Esempio di applicazione dell'approssimazione poligonale di tipo misto.],
)

== Signature

La *signature* è una rappresentazione *unidimensionale del contorno* di una regione, ottenuta descrivendo il contorno rispetto a un opportuno punto di riferimento.

L'idea è trasformare il contorno bidimensionale dell'oggetto in una sequenza di valori, più semplice da rappresentare e confrontare.

Un modo comune per costruire una signature consiste nello scegliere un punto di riferimento, ad esempio il centroide della regione, e misurare la distanza tra tale punto e ciascun punto del contorno:

$ r(theta) = d(C, P(theta)) $

dove:

- $C$ è il punto di riferimento, ad esempio il centroide;
- $P(theta)$ è un punto del contorno;
- $r(theta)$ è la distanza tra il punto di riferimento e il punto del contorno.

Facendo variare $theta$ lungo il contorno, si ottiene una funzione unidimensionale che costituisce la *signature* della regione.

#figure(
image("images/signature.png", width: 60%),
caption: [Esempio di signature.]
)

La signature permette quindi di *semplificare la descrizione della forma*, passando da una rappresentazione bidimensionale del contorno a una rappresentazione monodimensionale:

$ 2D -> 1D $

=== Invarianza

La signature può essere resa invariante rispetto ad alcune trasformazioni geometriche:

- *Traslazione:* scegliendo il centroide come punto di riferimento, la signature dipende dalle distanze relative tra il centroide e il contorno e non dalla posizione assoluta dell'oggetto nell'immagine.

- *Rotazione:* è necessario definire una direzione di riferimento coerente per stabilire da quale punto iniziare la scansione del contorno. Ad esempio, si può utilizzare il punto del contorno più lontano dal centroide.

- *Scala:* i valori della signature possono essere normalizzati rispetto a una grandezza caratteristica dell'oggetto, rendendoli indipendenti dalla sua dimensione.

=== Signature basate su altre caratteristiche

La signature non deve necessariamente essere costruita utilizzando la distanza dal punto di riferimento. È possibile utilizzare anche altre caratteristiche del contorno, come ad esempio la tangente alla curva.

#figure(
image("images/signature__2.png", width: 60%),
caption: [Esempio di signature basata sulla tangente alla curva.]
)

La signature consente quindi di ottenere una descrizione compatta della forma, dalla quale è possibile estrarre ulteriori caratteristiche, ad esempio mediante:

- istogrammi;
- momenti.

#figure(
image("images/signature__3.png", width: 60%),
caption: [Esempio di descrittori derivati dalla signature.]
)

Le signature possono essere utilizzate per *confrontare forme diverse* e verificare quanto siano simili.

Ad esempio, per una circonferenza, se il punto di riferimento coincide con il centro, la distanza dal centro a ogni punto del contorno è costante:

$ r(theta) = R $

per ogni $theta$.

La signature di una circonferenza risulta quindi costante. Confrontando la signature di un oggetto con questo andamento è possibile verificare quanto la sua forma si avvicini a quella circolare.

#figure(
image("images/signature__4.png", width: 60%),
caption: [Esempio di riconoscimento di una forma circolare mediante signature.]
)

== Minimo insieme convesso

Un insieme $R$ (nel caso in considerazione, una regione) si dice *convesso* se, e solo se, per qualunque coppia di punti $P_i$ e $P_j$ appartenenti a $R$, il segmento che li congiunge risulta completamente incluso in $R$.

#figure(
image("images/conv.png", width: 60%),
caption: [Esempio di insieme convesso.]
)

In un poligono convesso:

- gli angoli interni sono tutti minori di $180°$;
- il segmento che unisce due qualsiasi vertici del poligono è completamente contenuto nel poligono.

#figure(
image("images/conv_2.png", width: 60%),
caption: [Esempio di poligono convesso.]
)

- *Convex hull ($H$):* è il minimo insieme convesso che contiene l'oggetto $S$.
- La differenza $(H - S)$ può essere analizzata ricorsivamente per ottenere una rappresentazione dell'oggetto $S$.
- Il *convex hull* può essere utilizzato per segmentare il contorno. Se il contorno non è sufficientemente regolare, può essere preventivamente smussato.
- Esistono diversi algoritmi per il calcolo del *convex hull*.
#figure(
image("images/conv_3.png", width: 60%),
caption: [Esempio di poligono convesso.]
)

Le singole parti possono essere descritte sia per contorni che per regioni.

Si può generare un albero di rappresentazione delle parti, in cui ogni nodo rappresenta una parte dell’oggetto e i rami rappresentano le relazioni tra le parti.

#figure(
image("images/conv_4.png", width: 60%),
caption: [Esempio di poligono convesso.]
)

== Trasformata distanza

La trasformata distanza di F rispetto a F\* è una replica di F in cui i pixel sono etichettati con il valore della loro distanza da F\*, calcolata secondo una data metrica.

Un massimo locale è un pixel di F che nella trasformata distanza di F è caratterizzato da una distanza p da F\* maggiore o uguale della distanza da F\* dei suoi vicini $n_i$.

La trasformata distanza è una funzione da una immagine binaria ad una a livelli di grigio.

Nell'immagine prodotta i pixel di sfondo rimangono a 0, i pixel della figura vengono etichettati con la loro distanza dallo sfondo.

La distanza dipende dal tipo di connessione che si assume per la figura (4/8 connessione).

Per quanto la distanza sia intrinsecamente una informazione globale, essa può essere calcolata attraverso la propagazione di un’informazione locale di distanza.

Esistono in letteratura algoritmi sequenziali ed algoritmi paralleli per il
calcolo della DT. 

Nel caso dei primi, definito un ordine di scansione, la trasformata in p è calcolata in funzione della trasformata nei vicini già scanditi e del valore non trasformato di p. 

Nel caso degli algoritmi paralleli tutti i punti possono essere aggiornati simultaneamente.

La trasformata distanza inversa consente di costruire a partire da un pixel etichettato con il valore di distanza *d* il “cerchio” di “diametro” *2d−1* contenente tutti i pixel aventi distanza da p minore di d.

#figure(
image("images/dist.png", width: 70%),
caption: [Esempio di trasformata distanza.]
)

#figure(
image("images/dist_2.png", width: 50%),
caption: [Esempio di trasformata distanza.]
)


#figure(
image("images/dist_3.png", width: 45%),
caption: [Esempio di trasformata distanza.]
)


#figure(
image("images/dist_4.png", width: 50%),
caption: [Esempio di trasformata distanza.]
)

== Media Axis Transform

La MAT è definita come segue: Un punto p dell’oggetto appartiene all’asse mediano (“scheletro”) se, detta d la distanza minima fra p ed il contorno della figura, esistono
almeno due punti del contorno situati a distanza d da p.

La MAT e’ definita nei punti appartenenti all’asse mediano ed il suo valore è dato dalla distanza minima del punto dal contorno.

Gli algoritmi piu’ diffusi si basano sulla valutazione della distanza fra i punti interni ed il contorno della figura o lo sfondo.

La definizione della MAT dipende ovviamente dal tipo di distanza
utilizzata

#figure(
image("images/axes.png", width: 70%),
caption: [Esempi di assi mediani.]
)


L’asse mediano puo’ anche essere definito come il luogo dei centri dei cerchi (almeno) bi-tangenti al contorno interamente contenuti nella figura.

I valori dei raggi di tali cerchi sono i valori della MAT.

#figure(
image("images/axes_2.png", width: 40%),
caption: [Esempi di assi mediani creati da cerchi bi-tangenti.]
) 

A partire dalla MAT è possibile ricostruire esattamente la forma dell’oggetto: la figura originaria è ottenibile come l’unione dei cerchi bi-tangenti centrati nei punti dell’asse mediano aventi raggio pari al valore della MAT. 

La MAT è quindi uno schema di rappresentazione generativo, ovvero che consente di compattare i dati senza alcuna perdita di informazione

A partire dalla MAT e’ possibile derivare dei descrittori di forma.

Ad esempio, forme qualitativamente diverse possono essere distinte sulla
base del numero di giunzioni (“branch points”) dello asse mediano.

#figure(
image("images/axes_5.png", width: 50%),
caption: [Esempi di assi mediani creati da cerchi bi-tangenti.]
) 

#figure(
image("images/axes_3.png", width: 50%),
caption: [Esempi di assi mediani]
) 

La MAT e’ una rappresentazione:
- Non ambigua (due oggetti distinti non possono avere la medesima rappresentazione );
- Unica (ogni oggetto distinto ha una univoca descrizione)

Poiche’ anche piccole imperfezioni del contorno hanno conseguenze molto visibili è molto usata per il controllo qualità. 

#figure(
image("images/axes_4.png", width: 40%),
caption: [Esempi di assi mediani usati per il controllo qualità.]
) 

== Scheletrizzazione

In numerose applicazioni si ha a che fare con immagini che contengono linee, oggetti sottili, oggetti di forma allungata. 

In questi casi la forma dell’oggetto è rappresentabile efficacemente mediante una “linea sottile” localizzata approssimativamente in corrispondenza dell’asse mediano. 

Si pensi, a titolo di esempio, alle applicazioni di OCR.

#figure(
image("images/ocr.png", width: 45%),
caption: [Esempio di applicazione di OCR.]
) 

Proprietà generali:
- lo scheletro devo consistere di linee di spessore unitario
- le proprietà topologiche dell’oggetto devono rimanere immutate
- lo scheletro deve coincidere il piu’ possibile con la linea mediana
- deve essere poco sensibile al rumore e deve essere stabile

Gli algoritmi di thinning (o scheletrizzazione) operano iterativamente
cancellando i punti di bordo della regione, a condizione che tale
cancellazione:
- non rimuova punti terminali dello scheletro
- non interrompa la connessione della regione
- non causi erosione eccessiva della regione 

#figure(
image("images/schel.png", width: 45%),
caption: [Esempio di scheletrizzazione.]
) 

Si settano ad 1 i pixel dell’oggetto.

Si settano a 0 i pixel dello sfondo.

I pixel di contorno (hanno valore 1) ed hanno almeno un pixel dell’intorno che ha il valore 0.

Algoritmo di thinning iterativo in due step:
+ applicare STEP 1 ai pixel di contorno
+ cancellare i pixel che soddisfano la condizione
+ applicare STEP 2 ai pixel di contorno
+ cancellare i pixel che soddisfano la condizione
+ Iterare finche’ nessuno pixel puo’ piu’ essere cancellato.

La cancellazione effettiva (1 -> 0) di tutti i punti di contorno marcati per la cancellazione viene effettuata alla fine degli STEP, cioè solo dopo che tutti i punti di contorno sono stati esaminati, per non modificare la struttura dati durante l’esecuzione algoritmo

#figure(
image("images/schel_3.png", width: 60%),
caption: [Esempio di scheletrizzazione.]
) 

== Descrizione di regioni

Un buon descrittore di regione dovrebbe possedere le seguenti caratteristiche:

- *di ampia applicabilità*: deve essere in grado di descrivere molte classi di oggetti;
- *non ambiguo*: due oggetti distinti non dovrebbero avere la medesima rappresentazione;
- *unico*: ogni oggetto distinto deve avere una descrizione univoca;
- *stabile rispetto al rumore*: piccole variazioni dovute al rumore non dovrebbero modificare significativamente la descrizione;
- *non invariante rispetto a rotazione, traslazione e scala*;
- *generativo*: deve essere possibile ricostruire l'oggetto a partire dalla sua rappresentazione;
- *oneroso da confrontare*: il confronto tra le rappresentazioni di oggetti diversi può richiedere un costo computazionale elevato.

=== Proiezioni

Un utile descrittore di tipo globale è fornito dalle *proiezioni*, che rappresentano la distribuzione dei pixel della regione secondo alcune direzioni.

La *proiezione verticale* è definita come il numero di pixel appartenenti alla regione in ogni colonna.

La *proiezione orizzontale* è invece definita come il numero di pixel appartenenti alla regione in ogni riga.

È possibile definire anche *proiezioni diagonali*, che contano il numero di pixel appartenenti alla regione lungo le diagonali dell'immagine.

#figure(
  image("images/proiezione_2.png", width: 40%),
  caption: [Esempio di proiezioni di una regione.]
)

#figure(
  image("images/proiezione_3.png", width: 50%),
  caption: [Proiezioni e feature.]
)

Oltre ad essere impiegate come descrittori globali, le proiezioni possono essere utilizzate per separare regioni differenti. La presenza di un intervallo a valore nullo identifica, infatti, un *gap* tra regioni distinte.

In una tecnica nota come *signature parsing*, le proiezioni verticali vengono utilizzate per separare regioni orizzontali distinte, ad esempio le righe di un testo. Successivamente, su ogni regione individuata, si considerano le proiezioni orizzontali per separare regioni verticali distinte, ad esempio i caratteri presenti su una riga di testo.

Alternando queste due fasi in maniera ricorsiva è possibile identificare singoli oggetti distribuiti orizzontalmente e verticalmente all'interno di una regione ampia, come caratteri e disegni presenti in una pagina di testo.

=== Area e perimetro

L'area $A$, nel caso più semplice, è data dal numero di pixel appartenenti alla regione.

Il perimetro $P$ è definito come la lunghezza del contorno di una regione.

Esistono due modi principali per stimare la lunghezza del perimetro:

- conteggio dei pixel appartenenti al contorno;
- somma delle distanze euclidee tra pixel di contorno consecutivi.

Se $N$ è il numero di pixel di contorno, la distanza tra due pixel consecutivi $P_i$ e $P_(i+1)$ assume valore $1$ per i pixel 4-vicini e valore $sqrt(2)$ per i pixel disposti diagonalmente.

#figure(
  image("images/area.png", width: 60%),
  caption: [Descrizione di regione tramite il conteggio dei pixel.]
)

Il perimetro può essere definito considerando il *contorno interno* dell'oggetto. Un punto appartiene al contorno interno se appartiene alla regione e almeno uno dei suoi vicini appartiene allo sfondo.

La definizione del contorno dipende quindi dalla connessione adottata, che può essere 4-connessione o 8-connessione.

#figure(
  image("images/perimetro.png", width: 60%),
  caption: [Descrizione di regione tramite il conteggio dei pixel del contorno.]
)

Quando si calcola il perimetro di un'immagine digitale, le approssimazioni basate sulle adiacenze $P_4$ e $P_8$ presentano dei limiti: $P_4$ tende a sovrastimare la lunghezza effettiva del perimetro, mentre $P_8$ tende a sottostimarla.

Una semplice stima del perimetro effettivo può quindi essere ottenuta come media delle due approssimazioni:

$ tilde(P) = (P_4 + P_8) / 2 $

Ad esempio, se $P_4 = 15$ e $P_8 = 13$:

$ tilde(P) = (15 + 13) / 2 = 14 $

Una stima più accurata può essere ottenuta considerando esplicitamente la distanza tra pixel consecutivi. In particolare, ai pixel 4-vicini viene assegnato un contributo pari a $1$, mentre ai pixel connessi diagonalmente viene assegnato un contributo pari a $sqrt(2)$:

$ tilde(P)_8 = \# {p_k : p_(k+1) in N_4(p_k)} + sqrt(2) dot \# {p_k : p_(k+1) in N_8(p_k) - N_4(p_k)} $

=== Compattezza

La *compattezza*, detta anche *Form Factor*, è un descrittore della forma definito a partire dall'area e dal perimetro:

$ C = (4 pi A) / P^2 $

Il valore massimo della compattezza è $1$, ottenuto nel caso della circonferenza. Il parametro è inoltre invariante rispetto a variazioni di scala, poiché area e perimetro vengono scalati rispettivamente con il quadrato e con la prima potenza del fattore di scala.

Per alcune figure geometriche notevoli si ottengono valori costanti:

#v(1em)

#align(center)[
#grid(
  columns: (1.5fr, 3fr),
  gutter: 20pt,
  align: horizon + left,

  [
    #grid(
      columns: 2,
      align: horizon,
      gutter: 10pt,
      [
        Area = $pi r^2$ \
        Perimetro = $2 pi r$
      ],
      circle(radius: 25pt, stroke: 1pt)
    )
  ],

  [
    $ C = (4 pi dot pi r^2) / (4 pi^2 r^2) = 1 $
  ],

  [
    #grid(
      columns: 2,
      align: horizon,
      gutter: 10pt,
      [
        #rect(width: 40pt, height: 40pt, stroke: 1pt)
      ],
      [$l$]
    )
  ],

  [
    $ C = (4 pi dot l^2) / (16 l^2) = pi / 4 approx 0.7854 $
  ],

  [
    #grid(
      columns: 3,
      align: horizon,
      gutter: 5pt,
      [$l$],
      [
        #polygon(
          stroke: 1pt,
          (0pt, 40pt),
          (40pt, 40pt),
          (0pt, 0pt)
        )
      ],
      [$l sqrt(2)$ \ $l$]
    )
  ],

  [
    $ C = (4 pi l^2 / 2) / (l^2 (2 + sqrt(2))^2) = (2 pi) / (2 + sqrt(2))^2 approx 0.539 $
  ]
)
]

=== Baricentro e rettangolarità

Il *baricentro* di una regione è il punto $B(i_b, j_b)$ le cui coordinate sono date dalla media delle coordinate dei pixel appartenenti alla regione:

$ i_b = 1/A sum_(p(i,j) in R) i quad "e" quad j_b = 1/A sum_(p(i,j) in R) j $

La *rettangolarità* misura quanto la forma di una regione occupi il rettangolo che la contiene. È definita come:

$ R(O) = A(O) / A(R) $

dove $A(O)$ è l'area dell'oggetto e $A(R)$ è l'area del rettangolo che lo contiene.

Nel caso di un *bounding box* asse-allineato, i limiti del rettangolo sono determinati dalle coordinate estreme dei pixel dell'oggetto:

$ i_min, i_max, j_min, j_max $

La rettangolarità dipende quindi dall'orientamento della regione: una stessa forma può avere valori differenti a seconda della sua rotazione.

#align(center)[
#grid(
  columns: 2,
  gutter: 40pt,

  [
    #box(stroke: 1pt, inset: 0pt)[
      #box(inset: 3pt)[
        #polygon(
          fill: red,
          stroke: none,
          (5pt, 15pt),
          (15pt, 5pt),
          (30pt, 10pt),
          (45pt, 0pt),
          (60pt, 15pt),
          (65pt, 35pt),
          (50pt, 45pt),
          (10pt, 40pt)
        )
      ]
    ]
  ],

  [
    #box(stroke: 1pt, inset: 5pt)[
      #rotate(-45deg)[
        #rect(width: 80pt, height: 25pt, fill: red)
      ]
    ]
  ]
)
]

=== Diametro, eccentricità e orientamento

Il *diametro* di una regione è definito come la massima distanza tra due punti appartenenti alla regione:

$ "Diam"(R) = max_(h,k) ["Dist"(p_h, p_k)] $

Il diametro individua quindi la direzione principale lungo la quale la regione presenta la maggiore estensione.

A partire dal diametro è possibile costruire un *rettangolo orientato*, con un lato parallelo e l'altro ortogonale alla direzione del diametro. Questo permette di descrivere la forma indipendentemente dall'orientamento degli assi dell'immagine.

#align(center)[
#box(width: 120pt, height: 80pt)[
  #place(center + horizon)[
    #polygon(
      fill: red,
      stroke: none,
      (0pt, 10pt),
      (20pt, 0pt),
      (50pt, 5pt),
      (80pt, 15pt),
      (75pt, 40pt),
      (50pt, 35pt),
      (10pt, 30pt)
    )
  ]

  #place(center + horizon)[
    #rotate(-15deg)[
      #rect(
        width: 90pt,
        height: 45pt,
        stroke: (paint: green, thickness: 1.5pt)
      )
    ]
  ]

  #place(center + horizon)[
    #line(
      start: (-40pt, -10pt),
      end: (40pt, 10pt),
      stroke: (paint: black, thickness: 1pt)
    )
  ]
]
]

Il rapporto tra i lati del rettangolo orientato fornisce una misura dell'*eccentricità* della forma e indica quanto l'oggetto sia allungato.

L'*orientamento* è invece definito come l'angolo tra la direzione del diametro e il verso positivo dell'asse orizzontale.

=== Numero di Eulero

Il *numero di Eulero* $E$ è definito come:

$ E = C - H $

dove $C$ è il numero di componenti connesse dell'immagine e $H$ è il numero di buchi, ovvero le componenti connesse che non appartengono allo sfondo.

#figure(
  image("images/eulero.png", width: 60%),
  caption: [Esempi di immagini con differenti valori del numero di Eulero.]
)

Il numero di Eulero:

- può assumere anche valori negativi;
- è invariante rispetto a trasformazioni continue della forma, come le trasformazioni di tipo "rubber sheet";
- può essere utilizzato come caratteristica visuale di un oggetto quando l'immagine contiene un singolo oggetto.

#align(center)[
  $ E = C - H $
]

Ad esempio, se un'immagine contiene due oggetti e complessivamente tre buchi:

#figure(
  image("images/eulero_2.png", width: 50%),
  caption: [Esempi di immagini con differenti valori del numero di Eulero.]
)

#align(center)[
  $ C = 2, quad H = 3 quad -> quad E = C - H = -1 $
]

Per calcolare il numero di Eulero è quindi necessario determinare il numero di componenti connesse e il numero di buchi.

Consideriamo una regione binaria:

- $S$ è l'insieme dei pixel appartenenti agli oggetti;
- $T$ è l'insieme dei pixel rimanenti;
- il *background* è la componente connessa che raggiunge il bordo dell'immagine;
- un *buco* è una componente connessa che non appartiene al background.

=== L'algoritmo dei Bit Quads

Un metodo standard per il calcolo del numero di Eulero consiste nel confrontare l'immagine con tutti i possibili pattern $2 times 2$ di pixel, chiamati *Bit Quads*.

#let bq(c1, c2, c3, c4) = box(
  grid(
    columns: (14pt, 14pt),
    rows: (14pt, 14pt),
    stroke: 0.5pt + luma(100),
    align: center + horizon,
    text(size: 9pt)[#c1],
    text(size: 9pt)[#c2],
    text(size: 9pt)[#c3],
    text(size: 9pt)[#c4]
  )
)

#align(center)[
  #grid(
    columns: (1fr, 1fr),
    row-gutter: 2em,
    align: center,

    [
      $Q_0$ #bq("0", "0", "0", "0")
    ],

    [
      $Q_3$
      #bq("1", "1", "0", "1")
      #bq("0", "1", "1", "1")
      #bq("1", "0", "1", "1")
      #bq("1", "1", "1", "0")
    ],

    [
      $Q_1$
      #bq("1", "0", "0", "0")
      #bq("0", "1", "0", "0")
      #bq("0", "0", "0", "1")
      #bq("0", "0", "1", "0")
    ],

    [
      $Q_4$ #bq("1", "1", "1", "1")
    ],

    [
      $Q_2$
      #bq("1", "1", "0", "0")
      #bq("0", "1", "0", "1")
      #bq("0", "0", "1", "1")
      #bq("1", "0", "1", "0")
    ],

    [
      $Q_D$
      #bq("1", "0", "0", "1")
      #bq("0", "1", "1", "0")
    ]
  )
]

È possibile dimostrare che il numero di Eulero può essere calcolato contando le occorrenze dei diversi tipi di Bit Quad:

$ E_4 = 1/4 [n(Q_1) - n(Q_3) + 2n(Q_D)] $

$ E_8 = 1/4 [n(Q_1) - n(Q_3) - 2n(Q_D)] $

dove $E_4$ ed $E_8$ indicano il numero di Eulero ottenuto rispettivamente considerando una 4-connessione e una 8-connessione.

=== Esempi di calcolo con i Bit Quads

#let draw-grid(cols, rows, ..cells) = box(
  grid(
    columns: array.range(cols).map(_ => 14pt),
    rows: array.range(rows).map(_ => 14pt),
    stroke: 0.5pt + luma(150),
    align: center + horizon,
    ..cells.pos().map(c => text(size: 9pt)[#c])
  )
)

#align(center)[
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 1em,
    align: center,

    [
      #draw-grid(
        4, 5,
        "", "", "", "",
        "", "", "1", "",
        "", "", "", "1",
        "", "", "", "",
        "", "", "", ""
      )

      #v(1em)
      $Q_1 = 6, quad Q_3 = 0, quad Q_D = 1$

      $E_4 = 2, quad E_8 = 1$
    ],

    [
      #draw-grid(
        5, 5,
        "", "", "", "", "",
        "", "", "1", "", "",
        "", "1", "", "1", "",
        "", "", "1", "", "",
        "", "", "", "", ""
      )

      #v(1em)
      $Q_1 = 8, quad Q_3 = 0, quad Q_D = 4$

      $E_4 = 4, quad E_8 = 0$
    ],

    [
      #draw-grid(
        5, 5,
        "", "", "", "", "",
        "", "1", "1", "1", "",
        "", "1", "", "1", "",
        "", "1", "1", "1", "",
        "", "", "", "", ""
      )

      #v(1em)
      $Q_1 = 4, quad Q_3 = 4, quad Q_D = 0$

      $E_4 = 0, quad E_8 = 0$
    ]
  )
]

== Momenti di un'immagine

Il *momento di ordine $(p,q)$* di un'immagine continua $f(x,y)$ è definito come:

$ m_(p q) = integral_(-infinity)^(infinity) integral_(-infinity)^(infinity) x^p y^q f(x,y) d x d y $

con $p, q >= 0$. La quantità $p + q$ è detta *ordine del momento*.

Per un'immagine digitale $g(x,y)$ di dimensioni $M times N$, il momento diventa:

$ m_(p q) = sum_(x=0)^(N-1) sum_(y=0)^(M-1) x^p y^q g(x,y) $

Consideriamo ora un'immagine binaria $F(i,j)$ di dimensioni $n_r times n_c$:

$ F(i,j) = cases(
  1 & "se " (i,j) in R,
  0 & "se " (i,j) !in R
) $

I momenti di ordine $(m,n)$ sono quindi:

$ M_(m n) = sum_(i=0)^(n_r - 1) sum_(j=0)^(n_c - 1) i^m j^n F(i,j) $

Se l'immagine contiene un singolo oggetto, i momenti costituiscono descrittori legati alla sua forma. Dopo aver segmentato e identificato i diversi oggetti presenti nell'immagine, è quindi possibile calcolare separatamente i momenti di ciascuno di essi.

=== Momenti e proprietà geometriche

Alcuni momenti corrispondono a proprietà geometriche già introdotte.

Il momento $M_(00)$ coincide con l'area della regione:

$ M_(00) = sum_(i=0)^(n_r - 1) sum_(j=0)^(n_c - 1) F(i,j) = A $

Le coordinate del baricentro si ottengono invece dai momenti $M_(10)$ e $M_(01)$:

$ M_(10) = sum_(i=0)^(n_r - 1) sum_(j=0)^(n_c - 1) i F(i,j) $

$ i_b = M_(10) / M_(00) $

$ M_(01) = sum_(i=0)^(n_r - 1) sum_(j=0)^(n_c - 1) j F(i,j) $

$ j_b = M_(01) / M_(00) $

In generale, l'insieme completo dei momenti determina univocamente la forma dell'oggetto. Nella pratica è quindi possibile utilizzare un sottoinsieme opportunamente scelto dei momenti come descrittore della forma.

=== Descrittori invarianti

I momenti definiti precedentemente non sono invarianti rispetto alla traslazione: spostando l'oggetto rispetto all'origine, i valori dei momenti cambiano.

Per ottenere descrittori invarianti rispetto alla traslazione si introducono i *momenti centrali*, calcolati rispetto al baricentro della regione:

$ M'_(m n) = sum_(i=0)^(n_r - 1) sum_(j=0)^(n_c - 1) (i - i_b)^m (j - j_b)^n F(i,j) $

I momenti centrali sono invarianti rispetto alla traslazione, ma non rispetto alla rotazione.

Hu ha mostrato che è possibile costruire, a partire dai momenti centrali, descrittori invarianti rispetto a traslazione, rotazione e scala.

Per ottenere l'invarianza rispetto alla scala si introducono i *momenti centrali normalizzati*:

$ V_(m n) = (M'_(m n)) / (M_(00))^alpha $

dove

$ alpha = (m + n) / 2 + 1 $

=== Momenti invarianti di Hu

I sette *momenti invarianti di Hu* sono costruiti a partire dai momenti centrali normalizzati e risultano invarianti rispetto a traslazione, rotazione e scala.

$ h_1 = V_(20) + V_(02) $

$ h_2 = (V_(20) - V_(02))^2 + 4 V_(11)^2 $

$ h_3 = (V_(30) - 3 V_(12))^2 + (V_(03) - 3 V_(21))^2 $

$ h_4 = (V_(30) + V_(12))^2 + (V_(03) + V_(21))^2 $

$ h_5 = (V_(30) - 3 V_(12))(V_(30) + V_(12))((V_(30) + V_(12))^2 - 3(V_(03) + V_(21))^2)
+ (3V_(21) - V_(03))(V_(03) + V_(21))(3(V_(30) + V_(12))^2 - (V_(03) + V_(21))^2) $

$ h_6 = (V_(20) - V_(02))((V_(30) + V_(12))^2 - (V_(03) + V_(21))^2)
+ 4V_(11)(V_(30) + V_(12))(V_(03) + V_(21)) $

$ h_7 = (3V_(21) - V_(03))(V_(30) + V_(12))((V_(30) + V_(12))^2 - 3(V_(03) + V_(21))^2)
+ (3V_(12) - V_(30))(V_(03) + V_(21))(3(V_(30) + V_(12))^2 - (V_(03) + V_(21))^2) $

I momenti di Hu sono inoltre utilizzati per ottenere descrittori invarianti rispetto a trasformazioni speculari, con opportune considerazioni sul segno del settimo momento.

=== Verifica dell'invarianza rispetto alla scala

Consideriamo una stessa forma rappresentata a risoluzioni differenti. I momenti centrali cambiano sensibilmente con la scala dell'immagine, mentre i momenti normalizzati $V_(m n)$ rimangono pressoché costanti.

#align(center)[
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 10pt,
    align: center,

    [
      #box(width: 120pt, height: 110pt, stroke: 1pt)[
        #place(center + horizon)[
          #rotate(-45deg)[#ellipse(width: 90pt, height: 45pt, fill: black)]
        ]
      ]

      Immagine 256x256
    ],

    [
      #box(width: 90pt, height: 90pt, stroke: 1pt)[
        #place(center + horizon)[
          #rotate(-45deg)[#ellipse(width: 67.5pt, height: 34pt, fill: black)]
        ]
      ]

      Immagine 128x128 ($S = 1/2$)
    ],

    [
      #box(width: 60pt, height: 60pt, stroke: 1pt)[
        #place(center + horizon)[
          #rotate(-45deg)[#ellipse(width: 45pt, height: 22.5pt, fill: black)]
        ]
      ]

      Immagine 64x64 ($S = 1/4$)
    ]
  )
]

I momenti centrali seguono la variazione di scala, mentre i momenti normalizzati compensano tale variazione.

#align(center)[
  Momenti normalizzati $V_(m n)$
]

#table(
  columns: 4,
  stroke: (x, y) => if x == 0 and y > 0 {
    (right: 1pt + black)
  } else {
    none
  },
  align: (center, center, center, center),

  [], [*256x256*], [*128x128*], [*64x64*],

  [$V_(20)$], [$0.1035$], [$0.1037$], [$0.1037$],
  [$V_(02)$], [$0.1096$], [$0.1096$], [$0.1096$],
  [$V_(11)$], [$-0.0663$], [$-0.0664$], [$-0.0663$],
  [$V_(30)$], [$-0.0016$], [$-0.0015$], [$-0.0015$],
  [$V_(03)$], [$0.0033$], [$0.0034$], [$0.0035$],
  [$V_(21)$], [$0.0087$], [$0.0087$], [$0.0088$],
  [$V_(12)$], [$-0.0097$], [$-0.0097$], [$-0.0098$],
)

=== Geometria dei momenti

I momenti centrali possono essere utilizzati per descrivere alcune proprietà geometriche della regione.

Lo *spread* $S$ rappresenta il momento d'inerzia della regione rispetto al suo centroide:

$ S = M'_(02) + M'_(20) $

Lo spread è invariante rispetto a traslazioni e rotazioni.

La distribuzione dei pixel può inoltre essere approssimata mediante un'ellisse avente assi principali $alpha$ e $beta$:

$ alpha = sqrt((2 [M'_(20) + M'_(02) + sqrt((M'_(20) - M'_(02))^2 + 4M'_(11)^2)]) / M'_(00)) $

$ beta = sqrt((2 [M'_(20) + M'_(02) - sqrt((M'_(20) - M'_(02))^2 + 4M'_(11)^2)]) / M'_(00)) $

I valori di $alpha$ e $beta$ sono invarianti rispetto a traslazione e rotazione e rappresentano rispettivamente le lunghezze dei due assi principali dell'ellisse equivalente.

L'orientamento è angolo tra l'asse principale della regione e l'asse $x$.

$ phi = 1/2 arctan((2M'_(11)) / (M'_(20) - M'_(02))) $

La thickness è rapporto tra gli assi principali dell'ellisse equivalente. Descrive approssimativamente la forma della regione ed è invariante per scala, rotazione e traslazione.

  $ t = beta / alpha = cases(
    approx 0 quad text("per una regione sottile e allungata"),
    approx 1 quad text("per una regione circolare")
  ) $

#figure(
  image("images/momento.png", width: 50%),
  caption: [Esempio di ellisse equivalente a partire dai momenti centrali.]
)

#figure(
  image("images/momento_2.png", width: 50%),
  caption: [Esempio di ellisse equivalente a partire dai momenti centrali su un immagine a cui è applicata una trasformazione di tipo sfuocamento.]
)

=== Minimo Rettangolo Orientato

Il *Minimo Rettangolo Orientato* è il rettangolo di area minima che contiene l’oggetto e può essere calcolato a partire dai momenti centrali:

+ Si calcola l’asse maggiore
+ Si calcola l’asse minore (il suo ortogonale passante per il
baricentro)
+ Si calcolano i 4 punti di massima distanza dagli assi C1,C2,C3,C4
+ Si calcolano gli assi paralleli agli assi maggiori e minori passanti per C1,,C4 (l1,l2,w1,w2)
+ Si calcolano i vertici del Minimo Rettangolo (orientato) V1,V2,V3 e V4 come intersezione di tali assi

Rettangolarita’: 
$ R(O)=A(O)/A(R O) $

A(O) are dell’oggetto/Area del Minimo Rettangolo orientato)