= Componenti connesse

Le componenti connesse sono insiemi di pixel in un'immagine che sono collegati tra loro secondo una specifica relazione di adiacenza. In altre parole, due pixel appartengono alla stessa componente connessa se esiste un percorso continuo di pixel adiacenti che li collega.

Sono sfruttare per identificare e separare oggetti o regioni all'interno di un'immagine, specialmente in immagini binarie, dove i pixel sono classificati come appartenenti a un oggetto (foreground) o allo sfondo (background).

== La legge della Gestalt

Le parti di un insieme percettivo vengono raccolte in unità conformi.

- Legge della vicinanza
- Legge della somiglianza
- Legge della chiusura
- Legge della “curva buona”
- Legge della “buona forma”
- Legge dell'esperienza

Siamo portati a percepire le immagini come un insieme di oggetti e regioni, piuttosto che come un insieme di singoli pixel. La segmentazione per regioni sfrutta questa tendenza percettiva per individuare e separare le diverse regioni presenti in un'immagine.

L'obiettivo è quindi isolare gruppi di pixel che appartengono alla stessa regione o classe, in modo da poterli analizzare separatamente. In un'immagine possono infatti essere presenti più regioni appartenenti a classi differenti, che devono essere separate sulla base delle loro caratteristiche.

La segmentazione per regioni può essere utilizzata in diversi contesti, come il riconoscimento degli oggetti, l'analisi delle scene e la classificazione delle immagini.

#figure(
image("images/gestalt.png", width: 40%),
caption: [Esempio di legge della Gestalt]
)

Quelle parti di una figura che vanno nella stessa direzione o che formano una “curva buona” tendono a costituirsi in unità più facilmente percepibili rispetto alle altre.

- Tendiamo a unire tra loro gli oggetti che presentano caratteristiche di simmetria.

- Tendiamo a seguire le linee continue e a percepire come un tutt'uno anche linee che presentano delle interruzioni.

- Tendiamo a chiudere i contorni e a percepire le figure come chiuse, anche quando il contorno non è completamente presente.
- Tendiamo a classificare come appartenenti alla stessa unità gli oggetti che sono simili per forma, allineamento o vicinanza, piuttosto che quelli più distanti o dissimili.

#figure(
image("images/gestalt_4.png", width: 40%),
caption: [Esempio di legge della Gestalt]
)

- Tendiamo a percepire il senso di oggetti quando hanno una buona forma
#figure(
image("images/gestalt_3.png", width: 40%),
caption: [Esempio di legge della Gestalt]
)

#figure(
image("images/gestalt_2.png", width: 30%),
caption: [Esempio di legge della Gestalt]
)

Il nostro obbiettivo è poter effettuare il meglio possibile la seguente pipeline:
#figure(
image("images/pipeline.png", width: 60%),
caption: [Pipeline dell'elaborazione delle immagini]
)

== Segmentazione 

La segmentazione consiste nel partizionare l’immagine in insieme di punti omogenei rispetto ad una data caratteristica pittorica.

Lo scopo finale è di separare oggetti dallo sfondo e di distinguere oggetti tra loro in base a tali caratteristiche visuali.

La segmentazione delle immagini è uno dei passi piu’ importanti dell’elaborazione di immagini ed è il processo indispensabile dell’analisi di immagini.

Due i principali approcci:
- segmentazione per contorni
- segmentazione per regioni

Moltissime le tecniche (tenendo anche conto delle moltissime tipologie di immagini e dei diversi domini applicativi) 

#figure(
image("images/segmentazione_contorni.png", width: 60%),
caption: [Esempi diversi di estrazione di contorni o regioni in un'immagine]
)

La segmentazione per contorni sfrutta le informazioni di discontinuità dei pixel (gradiente) per individuare i contorni degli oggetti presenti nell’immagine.

Invece la segmentazione per regioni si basa sull’idea di raggruppare i pixel in regioni omogenee, caratterizzate da proprietà simili, come colore, intensità o texture.

#figure(
image("images/seg_vs_cont.png", width: 60%),
caption: [Confronto tra segmentazione per contorni e segmentazione per regioni]
)

Una regione è un oggetto o parte di un oggetto.

Per individuare le regioni posso lavorare solo nel dominio delle caratteristiche (livello di grigio, colore, …) o nel dominio spaziale (coordinate spaziali + livello di grigio, colore,…).


#figure(
image("images/segmentazione_ingannevole.png", width: 40%),
caption: [La texture può ingannare: texture simili possono portare a ingannare una tigre con una zebra]
)


Potrebbe essere fondamentale, per una segmentazione sensata in relazione ad un certo problema, tenere conto anche della forma delle regioni che si devono ottenere.

La scelta delle proprietà da utilizzare per la segmentazione è legata non solo al problema in esame, ma anche alla natura dei dati a disposizione: 
- colore
- intensità
- tessitura
- e altre proprietà spaziali possono di norma essere utilizzate

Data una immagine I ed un predicato P(criterio di omogeneità), segmentare una immagine significa trovare un partizione S di I in un insieme di regioni $R_1, dots, R_N$ tale che:
$ union_k R_k = I $
  
$ R_K inter R_h = emptyset quad forall k != h $
  
Il Predicato P deve essere tale che :
  
$ P(R_k) = "vero" quad forall k $
  
$ P(R_k union R_h) = "falso" quad forall k != h quad "con " R_k " adiacente " R_h $

In altre parole, la segmentazione deve arrivare a una situazione in cui:

- ogni regione è omogenea;
- regioni diverse non si sovrappongono;
- tutte le regioni insieme ricoprono l'intera immagine;
- due regioni adiacenti non possono essere fuse senza perdere l'omogeneità.

Esempio: se \(P\) stabilisce che una regione è omogenea quando la differenza di intensità tra i suoi pixel è inferiore a una certa soglia, la segmentazione raggruppa insieme i pixel con intensità simili. Se due regioni adiacenti hanno invece valori abbastanza diversi, unirle farebbe superare la soglia e quindi$(P(R_k union R_h)$ diventerebbe falso.

== Relazioni fra pixel - vicinato 

Dato un pixel di coordinate (x,y), i quattro vicini (in orizzontale e verticale) hanno coordinate: (x+1,y), (x-1,y), (x,y+1), (x,y-1).

Essi costituiscono l’insieme $N_4(p)$ dei vicini (4 neighbours) di P.

Dato un pixel di coordinate (x,y), i quattro vicini (in diagonale) hanno coordinate: (x+1,y+1), (x-1,y-1), (x-1,y+1), (x+1,y-1).

Essi costituiscono l’insieme $N_D(p)$ dei vicini (D neighbours) di P

#figure(
image("images/vicinato.png", width: 50%),
caption: [Esempio di vicinato 8 e vicinato diagonale di un pixel P]
)

Due pixel sono connessi se, oltre ad essere tra loro in relazione di adiacenza spaziale, i loro livelli di grigio soddisfano uno specifico criterio di similarità, per esempio sono uguali o hanno valore di grigio in un certo intervallo V (solitamente trattiamo immagini binarie, ma questa definizione è piu’ generale).

- 4-connettività: due pixel p e q con valori di grigio in V si dicono 4-connessi se q è nel set $N_4(p)$
- 8-connettività: due pixel p e q con valori di grigio in V si dicono 8 connessi se q è nel set $N_8(p)$

Dal concetto di *connessione* fra pixel è possibile definire il *percorso* (*path*) fra due pixel $P_1$ e $P_2$ come una sequenza di pixel, ognuno vicino al precedente, che conduce da $P_1$ a $P_2$.

== Relazione tra pixel - connessione

Due pixel sono detti *connessi* se esiste un percorso che li collega. La relazione di connessione gode delle seguenti proprietà:

+ *Riflessività*: ogni pixel $P$ è connesso a sé stesso.
+ *Commutatività*: se $P$ è connesso a $Q$, allora anche $Q$ è connesso a $P$.
+ *Transitività*: se $P$ è connesso a $Q$ e $Q$ è connesso a $R$, allora anche $P$ è connesso a $R$.

Di conseguenza, una *regione* (o *componente) connessa* è un insieme di pixel tale che, per ogni coppia di pixel appartenenti alla regione, esiste un percorso che li collega. In altre parole, tutti i pixel della regione sono connessi tra loro.


#figure(
image("images/componenti_connesse.png", width: 50%),
caption: [Esempio di componenti connesse in un'immagine binaria]
)
 Non sempre una curva chiusa divide l'immagine in due parti. 
 
Si verifica un'ambiguità’ di appartenenza di pixel

Soluzione per le immagini binarie: 
- 8-vicinanza per gli oggetti
- 4-vicinanza per lo sfondo (o viceversa)

== Labeling delle componenti connesse

Il labeling delle componenti connesse di un'immagine binaria è un'operazione mediante cui le diverse regioni connesse presenti nell'immagine vengono individuate e a ciascuna di esse viene associata un'etichetta (*label*) simbolica univoca.

Il processo può essere generalizzato anche al caso in cui l'immagine non sia binaria.

Data, ad esempio, un'immagine di monete:

#figure(
image("images/binarizzazione.png", width: 10%),
caption: [Esempio di binarizzazione di un'immagine di monete]
)

Dopo la binarizzazione, i pixel chiari rappresentano gli oggetti di interesse. Tuttavia, rimane da stabilire a quale moneta appartenga ciascun pixel.

*Come faccio a sapere che un pixel chiaro appartiene a una moneta e non a un'altra? Quante monete ci sono?*

Il labeling delle componenti connesse permette di distinguere tra loro le diverse componenti connesse, attribuendo ai pixel appartenenti a ciascuna componente una *label* univoca.

In questo modo, tutti i pixel appartenenti alla stessa componente condividono la stessa etichetta, mentre componenti diverse hanno etichette differenti. Ciò consente di effettuare successivamente operazioni sulle singole componenti in modo selettivo, ad esempio contando gli oggetti presenti nell'immagine o analizzandone le caratteristiche.

Il labeling può essere effettuato attraverso una scansione dell'immagine. Per ogni pixel da etichettare:

- se il pixel è connesso a un pixel già etichettato, gli viene assegnata la stessa etichetta;
- altrimenti, viene creata una nuova etichetta.

#figure(
image("images/labling_cc.png", width: 45%),
caption: [Esempio di labeling delle componenti connesse]
)

Durante questa procedura può accadere che due o più etichette diverse vengano assegnate a pixel che, considerando le connessioni presenti nell'immagine, appartengono in realtà alla stessa componente. Per questo motivo vengono definite delle *classi di equivalenza*, che permettono di stabilire quali etichette rappresentano la stessa componente connessa.

Infine, si effettua una seconda scansione dell'immagine, nella quale ogni etichetta viene sostituita dall'etichetta rappresentativa della propria classe di equivalenza.

#figure(
image("images/classi_eq.png", width: 45%),
caption: [Esempio di classi di equivalenza tra etichette assegnate a pixel appartenenti alla stessa componente connessa]
)

Al termine del processo, ogni componente connessa è quindi identificata da una singola etichetta univoca.

#figure(
image("images/labling_completa.png", width: 70%),
caption: [Esempio di labeling delle componenti connesse]
)


Supponiamo che una immagine contenga K regioni connesse, nessuna della quali tocchi il bordo. 

Sia $R_U$ l'unione delle regioni, il complemento di RU, indicato con $(R_U)^c$ e’ detto background.

$R_U$ è chiamato foreground.

== Relazioni fra pixel: distanze

Dati i pixel $p$, $q$ e $z$, rispettivamente di coordinate $(x,y)$, $(s,t)$ e $(v, w)$, una funzione $D$ è considerata una distanza (o metrica) se e solo se soddisfa le seguenti proprietà:
+ $D(p,q) >= 0$ (con $D(p,q) = 0 " if " p = q$)
+ $D(p,q) = D(q,p)$
+ $D(p,z) <= D(p,q) + D(q,z)$

=== Distanza Euclidea ($D_e$)
La distanza Euclidea tra due pixel è definita dalla formula:
$ D_e(p,q) = sqrt((x - s)^2 + (y - t)^2]) $

La distanza Euclidea è una misura semplice dal punto di vista intuitivo, in quanto rappresenta la classica distanza in "linea d'aria". Tuttavia, dal punto di vista computazionale, risulta onerosa a causa della presenza dell'operatore di radice quadrata e della generazione di valori non interi.

=== Distanza City-block ($D_4$)
La distanza city-block rappresenta il numero minimo di passi in una griglia necessari per raggiungere un pixel a partire da un altro, muovendosi esclusivamente in orizzontale o in verticale:
$ D_4(p,q) = |x - s| + |y - t| $

=== Distanza Chess-board ($D_8$)
La distanza $D_8$, nota anche come distanza chess-board, calcola la distanza basandosi sul numero di mosse che farebbe il re agli scacchi (includendo quindi anche i movimenti diagonali con costo 1):
$ D_8(p,q) = max(|x - s|, |y - t|) $

=== Considerazioni finali e aggregati di pixel
Nella pratica dell'elaborazione delle immagini, le distanze $D_4$ e $D_8$ sono misure spesso più convenienti rispetto alla distanza Euclidea per la loro semplicità e leggerezza computazionale. 

Un aggregato di pixel che si trova entro una distanza limite $r$ (dove ogni pixel ha distanza $<= r$ dal centro) è chiamato "disco di raggio $r$". La forma geometrica risultante di tale disco dipenderà strettamente dalla metrica utilizzata per la misura della distanza.