= Morfologia matematica

La Morfologia Binaria è un sistema di operatori algebrici che permette:

- Di eliminare distorsioni di forma negli oggetti presenti in un’immagine binaria, tipicamente dovute a rumore di acquisizione
- Caratterizzare morfologicamente gli oggetti, permettendo di scomporre oggetti di forma complessa in un insieme di forme più semplici 

Gli operatori di morfologia si applicano sui pixel di una immagine normalmente binaria impiegando un elemento strutturante.

Gli elementi strutturanti (structuring elements) sono immagini tipicamente di dimensioni ridotte  che parametrizzano le operazioni.

Operazioni fondamentali: DILATION e EROSION

Dette anche somma e sottrazione di Minkowski.

Operatori più complessi:
 - apertura (opening)
 - chiusura (closing)

sono costruiti come combinazione dei precedenti

Non è detto che un elemento strutturante abbia il suo centro in un pixel dell’immagine, ma può essere posizionato in qualsiasi punto dell’immagine, punti dell'immagine non considerati non sono da considerarsi come pixel di valore 0, ma come pixel di valore non definito e non trattato e valutato.

#figure(
image("images/elemento_strutturante.png", width: 60%),
caption: [Esempi di elemento strutturante.]
)

L’elemento strutturante solitamente è un disco, ma può essere di qualsiasi forma, anche composto da più regioni, ed il suo punto di riferimento può non coincidere con il baricentro.

#figure(
image("images/erosione_dilatazione_piano_continuo.png", width: 80%),

)

== Dilatazione

La *dilatazione* è l’insieme dei punti di riferimento $p$ per i quali $B_p$ e $A$ hanno almeno un punto in comune.

Intuitivamente, l’operazione consiste nel far scorrere l’elemento strutturante $B$ sull’immagine $A$ e considerare come appartenenti al risultato tutti i punti per i quali $B_p$ interseca $A$.

In questo modo, $A$ viene *espansa* secondo la forma e le dimensioni dell’elemento strutturante $B$. Aumentando le dimensioni di $B$, l’oggetto risultante diventa progressivamente più grande e i suoi contorni tendono a diventare più *smooth*, assumendo sempre più la forma dell’elemento strutturante piuttosto che quella originale di $A$.
#figure(
image("images/dilatazione.png", width: 80%),
  caption: [Esempio di dilatazione.]
)

Generalmente gli elementi strutturanti usati per la dilatazione contengono l’origine e sono simmetrici rispetto ad essa. L’effetto della trasformazione e’ allora quello di espandere, dilatare isotropicamente le regioni dell’immagine binaria che corrispondono agli oggetti 

#figure(
image("images/dilatazione_2.png", width: 80%),
  caption: [Esempio di dilatazione.]
)

#figure(
image("images/dilatazione_3.png", width: 80%),
  caption: [Esempio di dilatazione esplicito]
)

Però la dilatazione può anche avere nell'oggetto B, un punto che non viene considerato come appartenente all'oggetto

#figure(
image("images/dilatazione_4.png", width: 80%),
  caption: [Esempio di dilatazione esplicito con un punto di B non appartenente all'oggetto B]
)

e quindi non viene considerato come punto di riferimento per la dilatazione, in questo caso l'oggetto A viene dilatato solo in alcune direzioni:
#figure(
image("images/dilatazione_5.png", width: 80%),
  caption: [Esempio di dilatazione esplicito]
)

La dilation ingradisce l'oggetto A, e quindi se l'oggetto A è un oggetto di forma complessa, la dilatazione può essere usata per semplificare la forma dell'oggetto A, e quindi per caratterizzare morfologicamente l'oggetto A.

L'elemento strutturante quando viene fatto scorrere sull'oggetto A, ne aumenta le dimensioni di un coefficente pari a metà della dimensione dell'elemento strutturante.

#figure(
image("images/dilatazione_67.png", width: 80%),
  caption: [Esempio di dilatazione esplicito]
)

L’impiego più comune e’ il miglioramento della qualità delle immagini ottenute dalla binarizzazione nei casi in cui le regioni degli oggetti presentano lacune e/o parti dell’oggetto che dovrebbero essere connesse risultano frammentate.

Alcune proprietà della dilatazione:
- La dilatazione è commutativa: 

$ A xor B = B xor A $

- La dilatazione è associativa:

$ A xor (B xor C) = (A xor B) xor C $

- La dilatazione è una trasformazione estensiva(l'insieme dilatato contiene sempre l'insieme originale):

$  A subset.eq A xor B $

- La dilatazione è una trasformazione monotona crescente: 

$ "se" A subset.eq C " allora " A xor B subset.eq C xor B $

L’associatività’ della dilatazione (“chain rule”) consente di decomporre l’elemento strutturante in elementi di taglia inferiore ed eseguire l’operazione più velocemente mediante una successione di dilatazioni per gli elementi risultanti dalla decomposizione.

L’elemento strutturante di gran lunga più usato è il quadrato. 

L’implementazione della dilatazione per un quadrato 3x3 consiste semplicemente nell’aggiungere all’oggetto tutti i punti di sfondo che hanno almeno un vicino (nel senso della 8-connettivita’ ) appartenente all’oggetto. 

In pratica, i contorni dell’oggetto vengono espansi di un pixel in tutte le direzioni.

Sfruttando la proprietà associativa, si implementa tipicamente solo l’elemento base 3x3. 

Gli operatori di taglia maggiore vengono implementati mediante successioni di dilatazioni per l’elemento base: con n dilatazioni per l’elemento base si ottiene un risultato equivalente alla dilatazione per un quadrato (2n + 1) x (2n + 1).

Riempimento dei contorni estratti $I_B$ mediante un edge detector, conoscendo almeno un pixel interno $X_0$

Sia B l'elemento strutturante:

$ mat(0, 1, 0;
    1, 1, 1;
    0, 1, 0) $

iteriamo la relazione:

$ X_(n+1) = X_n xor B " AND"  overline(I_b) $

quando il calcolo della relazione

$ X_(n+19 = X_n $

converge allora:

$ I_O = X_n " OR " I_B $

#figure(
image("images/dilatazione_7.png", width: 80%),
  caption: [Esempio di dilatazione esplicito]
)

== Erosione

L’erosion è l’insieme dei punti di riferimento p, per cui $B_p$ è interamente contenuto in $A$. 

Intuitivamente, è l’immagine disegnata dal centro dell’elemento strutturante B quando viene ruotato all’INTERNO del bordo dell’altro oggetto A

#figure(
image("images/erosione.png", width: 80%),
  caption: [Esempio di erosione]
)

Generalmente gli elementi strutturanti usati per l’erosione contengono
l’origine e sono simmetrici rispetto ad essa. 

L’effetto della trasformazione è allora quello di contrarre, rimpicciolire isotropicamente le regioni dell’immagine binaria che corrispondono agli oggetti:


#figure(
image("images/erosione_2.png", width: 80%),
  caption: [Esempio di erosione]
)

#figure(
image("images/erosione_3.png", width: 60%),
  caption: [Esempio di erosione]
)

#figure(
image("images/erosione_4.png", width: 40%),
  caption: [Esempio di erosione]
)

#figure(
image("images/erosione_5.png", width: 60%),
  caption: [Esempio di erosione]
)

L’applicazione di erosione e dilatazione in sequenza non ricostituisce
la forma originale (solo in alcuni casi).

Solo alcuni oggetti possono quindi essere dilatati od erosi in modo reversibile. 

L’effetto di setacciamento selettivo rispetto alla grandezza dipende solo dalla forma e dimensione dell’elemento strutturante.

Alcune proprietà della erosione:
- La dilatazione NON e’ commutativa: 

$ A Theta B != B Theta A$

- La dilatazione e’ associativa quando l’elemento strutturante e’ decomponibile in termini di dilatazioni:

$ A Theta  (B Theta C) != (B Theta A) Theta C$

- La dilatazione e’ una trasformazione estensiva(l’insieme eroso e’ contenuto nell’insieme originario):

 $ A Theta B subset.eq A $

- La dilatazione e’ una trasformazione crescente:

$ "se" A subset.eq C " allora " A Theta B  subset.eq C Theta B $

L'erosione segue lo stesso principio della dilatazione rispetto alla chain rule, e quindi l'elemento strutturante può essere scomposto in elementi più piccoli, e quindi l'erosione può essere implementata come una successione di erosioni per gli elementi più piccoli.

#figure(
image("images/erosione_6.png", width: 60%),
  caption: [Esempio di erosione]
)

Erosion e Dilation hanno delle proprieta’ che possono essere sfruttate per sviluppare algoritmi o realizzare gli operatori morfologici in hardware. 

$ A xor (B_1 union B_2) = (A xor B_1) union (A xor B_2) $

$ A Theta (B_1 union B_2) = (A Theta B_1) inter (A Theta B_2) $

Da cui segue che l’erosione e la dilatazione, possono essere realizzate mediante traslazioni dell’immagine e susseguenti operazione logiche fra le immagine traslate punto per punto. 

== Opening

L’ apertura di A con B è la successione di una erosione (erosion) con B ed di una espansione(dilation) con B 
#figure(
image("images/erosione_6.png", width: 60%),
  caption: [Esempio di opening]
)

$ A compose B= (A Theta B) xor B$

Serve per correggere l’immagine, eliminare piccole regioni, separando tra loro oggetti vicini uniti da piccoli difetti morfologici.

Una sequenza di aperture ha lo stesso effetto di una singola apertura:

$ (A compose B) compose C = A compose B $

#figure(
image("images/opening.png", width: 60%),
  caption: [Esempio di opening]
)

== Closing

La chiusura di A con B è la successione di una espansione di A (dilation) con B,
seguita dalla erosione (erosion) con B.

$ A bullet B = (A xor B) Theta B $

Serve per correggere l’immagine, chiudendo piccoli buchi, ed unendo tra loro parti di oggetto vicine separate da piccoli difetti morfologici.

Apertura e chiusura godono delle proprietà di idempotenza
(applicate piu’ volte non cambiano il risultato finale):

$ (A bullet B) bullet B = A bullet B $

#figure(
image("images/closing.png", width: 60%),
  caption: [Esempio di closing]
)

Se volessimo rimuovere i fori piccoli:

potremmo eseguire un’operazione di closing con un elemento strutturante circolare di diametro maggiore di quello dei fori piccoli e minore di quello dei fori grandi.

Si noti che l’operazione di closing rimuove anche il contorno circolare
interno.

#figure(
image("images/closing_2.png", width: 60%),
  caption: [Esempio di closing]
)

Altre proprietà di apertura e chiusura:
- Opening e closing non sono commutative
  $ A compose B != B compose A, quad A bullet B != B bullet A $

- La trasformazione di opening e' antiestensiva, quella di closing e' estensiva
  $ A compose B subset.eq A, quad A bullet B supset.eq A $

- Opening e closing sono trasformazioni crescenti
  $ A subset.eq C => A compose B subset.eq C compose B, quad A bullet B subset.eq C bullet B $

#figure(
image("images/closing_3.png", width: 60%),
  caption: [Esempio di closing]
)

#figure(
image("images/opening_5.png", width: 60%),
  caption: [Esempio di opening]
)

== Proprietà degli operatori morfologici

Indichiamo con $A^((r))$ una sequenza di $r$ dilazioni, e con $A^((-r))$ un sequenza di $r$ erosioni con cerchio unitario.

 Regolando $r$, che corrisponde al variare le dimensioni dell'elemento strutturante, si possono estrarre o eliminare diverse caratteristiche facendo dei "filtraggi".

$ A^((-n)) subset A^((-m)) quad &"per" n > m $
$ A^((n)) supset A^((m)) quad &"per" n > m $
$ (A^((n)))^((-m)) supset.eq A supset.eq (A^((-n)))^((m)) $

- Passa basso
  $ T = (A^((r)))^((-r)) $

- Passa alto
  $ H = A - (A^((-r)))^((r)) $

- passa banda
  $ P = (A^((n)))^((-n)) - (A^((m)))^((-m)) quad "con" n > m $

Osserviamo che, se si considera come elemento strutturante il cerchio unitario, l’erosione è l’insieme dei punti dell’oggetto i cui 8-vicini sono tutti elementi dell’oggetto.

La dilation è l’insieme dei punti del piano che o sono elementi dell’oggetto o hanno fra i loro 8-vicini almeno un elemento dell’oggetto.

== Estrazione del contorno

Se sottraggo l'immagine originale, all'immagine ottenuta con erosione, ottengo il contorno dell'oggetto.

#figure(
image("images/contorno.png", width: 60%),
  caption: [Esempio di estrazione del contorno]
)

È possibile ottenere un’immagine contenente solo i pixel appartenenti al contorno di F sottraendo il risultato dell’erosione all’immagine stessa.

L’elemento strutturante determina lo spessore del contorno:

#figure(
image("images/contorno_2.png", width: 60%),
  caption: [Esempio di estrazione del contorno]
)


Gli operatori possono essere combinati per estrarre caratteristiche specifiche dalle immagini

== Corner detection

#figure(
image("images/corner.png", width: 60%),
  caption: [Esempio di estrazione del corner]
)

== Trasformata hit-and-miss

Operatore morfologico impiegato per individuare “features” in immagini binarie.


Negli operatori morfologici precedentemente studiati (opening, closing) i punti dell’elemento strutturante che determinano l’azione svolta dall’operatore sono in realta’ solo quelli a “1”, mentre quelli a “0” possono essere visti come condizioni di indifferenza.

Viceversa, l’azione svolta dalla trasformata hit-and-miss dipende sia dai punti a “1” sia dai punti a “0” dell’elemento strutturante.

Dato un elemento strutturante B contenente sia punti appartenenti all’oggetto (“1”) sia punti appartenenti allo sfondo (“0”), il risultato della trasformata hit-and-miss e “1” solo nei punti in cui vi p un match perfetto fra B e l’immagine elaborata.

La trasformata hit-and-miss può essere espressa come:

$ A xor (B_1, B_0) = (A Theta B_1) inter (A^c Theta B_0) $

$ B_1 inter B_0 = emptyset. $

L'erosion e' l'insieme dei punti di riferimento p, per cui $B_p$ e' interamente contenuto in $A$

$B_1$ e $B_0$ sono rispettivamente l'insieme dei punti a "1" e l'insieme dei punti a "0" dell'elemento strutturante $B$.

Ad esempio, considerando l'elemento strutturante $B$ in grado di individuare i punti isolati (4-connettivita'):

$ B = mat(
  , 0, ;
  0, 1, 0;
  , 0,
) => B_1 = {(0,0)}, B_0 = {(-1,0), (1,0), (0,-1), (0,1)} $

$ A xor (B_1, B_0) = (A Theta B_1) inter (A^c Theta B_0) quad B_1 inter B_0 = emptyset. $

I quattro elementi strutturanti che possono essere utilizzati per individuare i "corner" in un'immagine binaria (si tratta dello stesso elemento base nelle 4 possibili orientazioni). 

L'output e' l'OR delle quattro operazioni.

#figure(
image("images/HM.png", width: 60%),
  caption: [Esempio di trasformata hit-and-miss]
)

== Trasformata distanza

La trasformata distanza è una funzione da una immagine binaria ad una gray-level.

Nella immagine prodotta i pixel di sfondo rimangono a 0.

I pixel della figura vengono etichettati con la loro distanza dallo sfondo.

La distanza dipende dal tipo di connessione che si assume per la figura (4/8 connessione)

#figure(
image("images/distanza.png", width: 60%),
  caption: [Esempio di trasformata distanza]
)

I massimi locali sono una rappresentazione compatta della figura.

I massimi locali possono essere utilizzati per ricostruire la figura: è l’unione dei dischi aventi per dimensione il valore del massimo.

La forma dei dischi dipende dall’elemento strutturante, e si ottiene iterando una operazione di dilation tramite l’elemento strutturante.

#figure(
image("images/distanza_2.png", width: 60%),
  caption: [Esempio di trasformata distanza]
)

Il contorno di una figura secondo la 4 connessione è solo 8 connesso.

Il contorno di una figura secondo la 8 connessione è 4 connesso.

== Morfologia matematica

La morfologia matematica è una teoria per l'elaborazione di immagini derivata dall'insiemistica.

- Rimuove particolari irrilevanti e mantiene le informazioni importanti delle forme.
- L'*elemento strutturante* (SE, _structuring element_) parametrizza le operazioni.
- Operazioni di base: *espansione* (dilatazione), *erosione*, *apertura*, *chiusura*.
- Possibili operatori più complessi: _hit-or-miss_, labelling delle componenti connesse, scheletrizzazioni, minimo insieme convesso, ...

#block(
  fill: rgb("#fdecea"),
  inset: 10pt,
  radius: 4pt,
  width: 100%,
)[
  #text(fill: red)[Può essere estesa a immagini a livelli di grigio.]
]

=== Elementi strutturanti flat e non flat

Gli elementi strutturanti possono essere di due tipi, ciascuno con il proprio profilo di intensità (lungo una sezione orizzontale passante per il centro):

#figure(
  table(
    columns: 2,
    align: center + horizon,
    stroke: 0.5pt + luma(180),
    inset: 10pt,
    [*SE non flat*], [*SE flat*],
    [Profilo di intensità a "cupola" \ (valori variabili all'interno del SE)],
    [Profilo di intensità rettangolare \ (valore costante all'interno del SE)],
  ),
  // Se hai le immagini, sostituisci la tabella con:
  // image("fig9_34.png", width: 80%),
  caption: [Elementi strutturanti non flat e flat, con i corrispondenti profili di intensità orizzontali passanti per il centro (Fig. 9.34).],
)

#figure(
image("images/morf.png", width: 50%),
  caption: [Esempio di profilo di intensità.]
)

La morfologia su immagini a livelli di grigio è difficile da trattare da un punto di vista formale. Gli operatori che si estendono con più facilità sono la *dilatazione* e la *erosione* degli 8-vicini, usando rispettivamente:

- il *massimo* livello di grigio dei vicini per la *dilatazione*:
  $ A^((1)) = max_(z in B) A(z) $

- il *minimo* livello di grigio dei vicini per la *erosione*:
  $ A^((-1)) = min_(z in B) A(z) $

Gli operatori morfologici per le immagini a livelli di grigio hanno le stesse proprietà dei corrispondenti operatori per le immagini binarie.

Un'immagine a livelli di grigio può essere vista come un *paesaggio* (_landscape_), in cui il livello di grigio di ciascun pixel corrisponde alla quota in quel punto.

#figure(
image("images/morf_1.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)

#figure(
image("images/morf_3.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)

#figure(
image("images/morf_4.png", width: 50%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)

#figure(
image("images/morf_5.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)

#figure(
image("images/morf_6.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)

#figure(
image("images/morf_7.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un paesaggio.]
)
=== Erosione

L'erosione con SE flat a disco abbassa i picchi e restringe le zone chiare: il paesaggio erosa si trova sempre *sotto* l'originale.

#figure(
image("images/morf_8.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un cavallo.]
)
=== Dilatazione

La dilatazione con SE flat a disco allarga i picchi e fa crescere le zone chiare: il paesaggio dilatato si trova sempre *sopra* l'originale.

#figure(
image("images/morf_9.png", width: 60%),
  caption: [Esempio di applicazione di erosione e dilatazione su un chip.]
)

=== Opening e Closing
L’opening elimina il picco, il closing riempie la valle. In entrambi i casi le altre parti del profilo rimangono inalterate.
#figure(
image("images/morf_10.png", width: 60%),
  caption: [Esempio di applicazione di opening e closing.]
)

L’opening elimina i dettagli chiari.

Il closing elimina i dettagli scuri.

Le operazione di opening e closing si possono alternare
per fare un filtraggio morfologico, anche incrementando le dimensioni dell’elemento strutturante.

#figure(
image("images/morf_11.png", width: 60%),
  caption: [Esempio di applicazione di opening e closing su lena.]
)

L’opening elimina i dettagli chiari.
Il closing elimina i dettagli scuri.

#figure(
image("images/morf_12.png", width: 60%),
  caption: [Esempio di applicazione di opening e closing su un palazzo.]
)

== Smoothing morfologico

E’ possibile ottenere un operatore di smoothing morfologico eseguendo in successione opening e closing: l’opening regolarizza la funzione dall’alto, riducendo i picchi, il closing dal basso,
riempiendo le vallee.

L’operatore risultante è simmetrico e non introduce spostamenti di fase.

$ "MorphSmooth"(F) = ((f compose k) bullet k) $

#figure(
image("images/morf_13.png", width: 60%),
  caption: [Esempio di applicazione di smoothing morfologico.]
)

== Gradiente morfologico

E’ possibile ottenere un operatore morfologico “di tipo passa-alto”, detto gradiente morfologico eseguendo la sottrazione di dilatazione ed erosione:

$ "MorphGrad"(F) = (F xor k) - (F Theta k) $

#figure(
image("images/morf_14.png", width: 50%),
  caption: [Esempio di applicazione di gradiente morfologico.]
)

#figure(
image("images/morf_15.png", width: 50%),
  caption: [Esempio di applicazione di gradiente morfologico.]
)

== Transformata Hat

La Trasformata Top-Hat e’ definito come il residuo dell’opening:

$ "TopHat"(F) = F - (F compose k) $

L’opening elimina i picchi della funzione più piccoli dell’elemento strutturante,
la differenza fra la funzione originaria e l’opening e’ una funzione in cui sono presenti solo tali picchi.

La trasformata Top-Hat consente quindi di evidenziare e/o individuare i picchi della funzione di dimensione inferiore all’elemento strutturante.

Nel caso delle immagini l’operatore viene impiegato per evidenziare e/o individuare  dettagli chiari, piccoli rispetto
all’elemento strutturante.

#figure(
image("images/morf_16.png", width: 60%),
  caption: [Esempio di applicazione della trasformata Top-Hat.]
)


La *hat transform* è la differenza tra l'immagine originale e la sua apertura (o chiusura). Serve per evidenziare picchi o depressioni locali.

Solo quello che entra nel "cappello" e ciò che resta fuori viene evidenziato. 

#figure(
image("images/morf_17.png", width: 50%),
  caption: [Esempio di applicazione di gradiente morfologico.]
)

Mette in eveidenza i dettagli più piccoli di dimensione dell'elemento strutturante, di contrasto più forte rispetto al background, e quindi più facilmente visibili.

Prima di questa trasformata, avevamo solo a disposizione l'opening, quindi calcolare il numero di fanali di un'immagine acquisita di notte con i riflessi dei fanali sulla strata era difficile:

#figure(
image("images/morf_18.png", width: 50%),
  caption: [Esempio di applicazione di gradiente morfologico.]
)

non impossibile, con qualche accortezza e degli escamotage, il risultato era ottenibile, ma con la trasformata Top-Hat, il risultato è molto più semplice da ottenere:

#figure(
image("images/morf_19.png", width: 50%),
  caption: [Esempio di applicazione di gradiente morfologico.]
)

in quanto la trasformata Top-Hat evidenzia i picchi più piccoli dell'elemento strutturante e ciò che ha alto contrasto con lo sfondo, e quindi i fanali dei veicoli, e non i riflessi dei fanali sulla strada in quanto scegliamo un elemento strutturante di dimensione quadrata o di dimensione rettangolare disposto in orizzontale, così che i rilessi dei fanali sulla strada disposti verticalmente e abbastanza estesi in altezza non vengono evidenziati, in quanto più grandi dell'elemento strutturante.

A questo punto si binarizza l'immagine, con un treshold molto alto cos' che l'automobile diventa parte dello sfondo, e quindi non viene considerata, e i fanali dei veicoli vengono evidenziati, e quindi contati.

