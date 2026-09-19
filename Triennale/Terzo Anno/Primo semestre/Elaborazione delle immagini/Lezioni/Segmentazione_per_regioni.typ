= Segmentazione e regioni

La segmentazione per regioni è un approccio alla segmentazione delle immagini che si basa sull'idea di raggruppare i pixel in regioni omogenee, caratterizzate da proprietà simili, come colore, intensità o texture. Questo metodo è particolarmente efficace per le immagini a colori, dove le differenze tra le regioni possono essere più facilmente identificate.

Potrebbe essere fondamentale, per una segmentazione sensata in
relazione ad un certo problema, tenere conto anche della forma
delle regioni che si devono ottenere.

== Accrescimento di regioni (region growing) 

La aggregazione ha luogo a partire da punti di “seme”, opportunamente selezionati.

Nell’algoritmo bisogna operare alcune scelte:
- Si scelgono i seed (come si definiscono, quanti e come si distribuiscono nell’immagine)
- Definisco regola per accrescimento regioni
- Definisco regola di arresto (dell’accrescimento delle regioni)
- Devo definire le strategie per risolvere i conflitti (lo stesso pixel potrebbe essere inglobato da
diverse regioni)
- Deffinisco la regola di adiacenza adottata (quando due pixel sono adiacenti)

Esempio di un semplice algoritmo di accrescimento:

#figure(
image("images/accrescimento.png", width: 70%),
caption: [Esempio di accrescimento di regioni]
)

a differenza, in valore assoluto, tra il seed ed un punto candidato non deve superare il 10% della gamma dinamica dell’immagine (che in questo caso è 255).

Ogni pixel aggiunto alla regione deve essere 8-connesso con almeno un pixel già incluso nella regione.

Per quanto riguarda la selezione dei seed, spesso la natura del problema in esame può dare precise indicazioni.

Per esempio, nell’analisi di immagini ad infrarossi spesso sono di interesse le zone più luminose, che corrispondono ad oggetti a temperatura più alta dello sfondo
(mezzi in movimento, esseri viventi, etc.).

In casi come questo è naturale selezionare come seed i pixel di valore più elevato:

In assenza di tale indizi si possono usare criteri statistici.  

#figure(
image("images/accrescimento_2.png", width: 70%),
caption: [Esempio di accrescimento di regioni con selezione dei seed basata su criteri di luminosità]
)
  
=== Criteri di accrescimento

Se la regione e' rappresentata dal valore medio dei seed sui pixel, due possibili criteri per guidare l'accrescimento delle regioni valutano

- la varianza dei valori dei pixel

  $ x in R_j <=> "Var"[R_j union {x}] < T $

- lo scostamento massimo dei valori dei pixel rispetto al valore medio

  $ x in R_j <=> max_(z in R_j union {x}) |z - mu_(R_j union {x})| < T $

tuttavia lo scostamento massimo usato su un gradiente molto smooth, aggiornado man mando il valore medio della regione, rischio di spostare il valore medio della regione verso il valore del gradiente, e quindi di inglobare pixel che non dovrei inglobare.

== Split and merge

L’intera immagine viene inizialmente considerata come un’unica regione e viene suddivisa in parti disgiunte, via via più piccole.

Ad ogni livello della suddivisione, il predicato $P$ viene verificato per tutte le regioni ottenute: se il predicato non è soddisfatto, la regione viene ulteriormente suddivisa, e così via.

Una volta effettuato lo splitting, si considerano le regioni adiacenti e si verifica se possono essere fuse. Se la loro unione soddisfa il predicato $P$, le regioni vengono accorpate, costruendo regioni più grandi che rispettano i criteri previsti dalla segmentazione.

#figure(
image("images/split_and_merge_0.png", width: 90%),
caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

Si definisce un predicato, e.g.:

$ P(R) = 1$ se la varianza $> T $

$ P(R) = 0$ se la varianza $<= T $

* Si inizializza l’immagine $I$ come un’unica regione $R$.
* Si calcola $P(R)$: se è uguale ad $1$, la regione $R$ viene divisa in 4 sottoregioni (*split*).
* Si consideri l’unione di due o più regioni adiacenti: se $P(R)$ è vero sulla loro unione, le regioni vengono fuse (*merge*).
* Si iterano le operazioni di *split* e *merge* fino a quando non è più possibile effettuare né suddivisioni né fusioni.

*Nota:* spesso si dà la "precedenza" al *merging* di regioni della stessa dimensione.

#figure(
image("images/split_and_merge.png", width: 60%),
caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

Fino ad ora gli esempi hanno mostrato solamente lo *splitting*, senza effettuare operazioni di *merge*. In questo caso, invece, le regioni che sono state suddivise e che presentano caratteristiche simili vengono successivamente fuse.

L’ordine con cui vengono eseguite le operazioni di *merge* può influenzare il risultato finale della segmentazione. Infatti, fondendo iterativamente regioni adiacenti, il risultato può dipendere dall’ordine con cui vengono considerate le fusioni: dopo ogni *merge* cambia la regione risultante e, di conseguenza, possono cambiare le caratteristiche utilizzate dal predicato $P$.

#figure(
image("images/split_and_merge_1.png", width: 50%),
caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

*Osservazioni:*

- Il criterio utilizzato per lo *splitting* può essere diverso da quello utilizzato per il *merging*.
- La forma delle regioni ottenute può essere diversa da quella delle regioni generate durante lo *splitting*.

*Problemi:*

- Il *merging* non dovrebbe dipendere dall’ordine con cui vengono valutate le similarità tra le regioni.
- I contorni possono risultare seghettati.
- È necessario aggiornare le descrizioni delle regioni dopo ogni fusione: è sempre necessario riconsiderare tutti i pixel?

*Vantaggi:*

Per il *merging* si possono definire strategie complesse e articolate che, ad esempio:

- fondono regioni con caratteristiche simili;
- eliminano edge non certi;
- sfruttano proprietà topologiche delle regioni;
- sfruttano informazioni sulla forma degli oggetti.

Un criterio di *splitting* e *merging* può essere:

$ P(R_i) = "true" quad "if:" quad |z_j - mu_i| <= 2 mu_i $

dove $z_j$ rappresenta il valore del pixel $j$-esimo della regione $R_i$, mentre $mu_i$ rappresenta il valore medio dei pixel della regione.

Il criterio verifica quindi quanto i singoli pixel della regione si discostano dalla sua media. Esso deve essere soddisfatto da una data percentuale di pixel della regione.

Nell'immagine sotto, la percentuale di pixel che deve soddisfare il predicato è pari all'80%:

#figure(
image("images/split_and_merge_3.png", width: 70%),
caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

Se almeno l'80% dei pixel soddisfa il predicato, la regione viene considerata sufficientemente omogenea. In caso contrario, durante lo *splitting*, la regione viene ulteriormente suddivisa.

Un criterio alternativo per valutare la similarità tra due regioni può essere:

$ |mu_(i k) - mu_(j k)| >= 2 |mu_(i k) + mu_(j k)| $

dove $mu_(i k)$ e $mu_(j k)$ rappresentano i valori medi delle regioni $R_i$ e $R_j$ rispetto alla componente $k$.

In questo caso non vengono confrontati i singoli pixel con la media della propria regione, ma vengono confrontate direttamente le caratteristiche medie di due regioni.

Il termine

$ |mu_(i k) - mu_(j k)| $

misura la differenza tra le due regioni, mentre il termine

$ |mu_(i k) + mu_(j k)| $

fornisce un riferimento rispetto ai valori medi delle due regioni.

Quindi, il primo criterio valuta principalmente l'*omogeneità interna* di una regione, mentre il secondo valuta la *similarità tra due regioni* e può essere utilizzato per stabilire se esse possono essere fuse durante il *merging*.

Inoltre la qualità della segmentazione può essere influenzata da quanto è la dimensione  minima ammessa per una regione.

L'immagine mostra la segmentazione di una supernova acquisita dal telescopio spaziale Hubble. 

La segmentazione più qualitativa è quella con la regione minima più piccola, che permette di distinguere meglio le diverse strutture presenti nell'immagine.

#figure(
image("images/split_and_merge_4.png", width: 55%),
caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

Spesso si deve considerare sia la distribuzione dei livelli di grigio delle regioni che la lunghezza del contorno comune, utile per eliminare degli edge non certi.

Dove *w* è il numero di pixel a basso gradiente:

#figure(
image("images/split_and_merge_5.png", width: 50%),
caption: [Esempio di segmentazione per regioni con eliminazione degli edge non certi con approccio split and merge]
)

nel caso sopra si tenderà a manetere il contorno tra $R_1$ e $R_2$, mentre si tenderà a eliminare il contorno tra $R_1$ e $R_3$.

*Conlsusioni:*

- La fase di splitting puo’ essere fatta in vari modi con diversi criteri.
- I criteri per lo splitting possono essere diversi da quelli di merging.
- Gli algoritmi di split-and-merge possono essere combinati con algoritmi di region   \ growing per risolvere il problema della blocchettizzazione de contorni.

== Diagramma di Voronoi

Dato un insieme $cal(P)$ di $n$ punti sul piano, *la cella di Voronoi* 

  $ cal(V)(P) $

di un punto $P in cal(P)$ è definita come l'insieme dei punti del piano $Q$ tali che:

$ forall R in cal(P), quad R != P $ 

si abbia 

$ norm(Q - P) < norm(Q - R)
$

#figure(
image("images/voronoi.png", width: 40%),
caption: [Esempio di diagramma di Voronoi]
)

=== Criteri di splitting 
Vediamo alcuni criteri di splitting e merging. partendo da un diagramma di Voronoi. più sofisticati, che tengono conto della distribuzione dei livelli di grigio delle regioni e della lunghezza del contorno comune.

=== Criterio di splitting
Arresto lo splitting quando il colore medio delle sotto-regioni non cambia:

$ (min_k (mu_(h k), mu_(h_s k))) / (max_k (mu_(h k), mu_(h_s k))) >= T_1 quad forall k, h_s $

Più alto e' il valore di soglia (vicino ad 1), più stretto e' il criterio di omogeneità

#figure(
image("images/voronoi_criteri.png", width: 40%),
caption: [Esempio di segmentazione per regioni con approccio split and merge su un diagramma di Voronoi]
)


=== Criterio di merging
Distanza di Fisher, tengo conto non solo della media ma anche della numerosità e della varianza:

$ max_k (sqrt(n_i + n_j) |mu_(k i) - mu_(k j)|) / sqrt(n_i sigma_(k i)^2 + n_j sigma_(k j)^2) <= T_2 $

#figure(
image("images/voronoi_criteri_2.png", width: 40%),
caption: [Esempio di segmentazione per regioni con approccio split and merge su un diagramma di Voronoi]
)

=== Raffinamento dei bordi
I pixel di frontiera vengono riassegnati mediante region growing.

Prese infatti le due immagini segmentante, i contorni possono essere sistemente usando un algoritmo di region growing, partendo dai pixel di confine tra le due regioni.

#figure(
image("images/region_g.png", width: 40%),
caption: [Esempio di applicazione di region growing per il raffinamento dei bordi tra due regioni]
)

== Grafio della adiacenze

Dobbiamo definire un meccanisco per rappresentare le adiacenze tra le regioni, in modo da poterle confrontare e decidere se fonderle o meno.

#figure(
image("images/merging.png", width: 40%),
caption: [Esempio di rappresentazione delle adiacenze]
)

La segmentazione iniziale puo’ essere ottenuta con qualsiasi algoritmo.

Posso costruire un grafo in cui ogni nodo rappresenta una regione, e due nodi sono collegati da un link se le rispettive regioni sono adiacenti.

Ad ogni nodo posso associare una descrizione della regione.

Ad ogni link delle proprietà comuni alle regione.

#figure(
image("images/merging_2.png", width: 40%),
caption: [Esempio di rappresentazione delle adiacenze]
)

Tipi di feature associabili ad un nodo del grafo:

- Varianza della regione
- Intensità
- Varianza del gradiente
- Centroide
- Coordinate Max e Min di una regione
- Dimensione
- Lunghezza/altezza bounding box
- Perimetro
- Bimodalità dell'istogramma
- Uniformità
- Contrasto

Tipi di feature associabili ad un arco grafo:

- Perimetro condiviso
- Forza del gradiente
- Similarità

Per garantire che non si creino fusioni inconsistenti, assumendo che gli archi siano etichettati con la similarita’:

+ Si fondono solo due regioni alla volta, e si aggiorna il grafo delle adienze (connessioni, proprita’ dei nodi, degli archi). 
+ Il processo è iterato fino a che non è più possibile fondere regioni.

La fusione di due regioni si può basare su una misura di similarità 

Esempio:

- Differenza fra le medie delle regioni minore di T

La fusione di regioni potrebbe anche basarsi su regole. 

Esempio: 

- IF: RegionSize IS Very Low
  - Adiacency with another Region IS High
  - Difference in RegionFeature-1 IS not High
  - Difference in RegionFeature-2 IS not High
  - Difference in RegionFeature-3 IS not High
- THEN: merge the 2 Regions

I metodi basati solo sulle proprietà locali dei pixel (e.g colore) possono dare luogo a segmentazioni rumorose.

Le tecniche di segmentazioni per regioni raffinano iterativamente le regioni allo scopo di:

- Eliminare i falsi contorni e le regioni spurie
- Separare regioni che contengono oggetti distinti tenendo conto della similiarita’ dei pixel e della loro vicinanza spaziale.

Tale classe di algoritmi permette piu’ facilmente di:
- Considerare le proprietà topologiche delle regioni.
- Utilizzare informazioni sulla forma degli oggetti.
- Utilizzare informazione semantica sulla scena.

