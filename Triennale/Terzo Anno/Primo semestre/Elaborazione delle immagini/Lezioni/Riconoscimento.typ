= Riconoscimento di immagini

Il *riconoscimento di un'immagine* consiste nell'identificare l'oggetto o gli oggetti presenti nell'immagine e nel determinare a quale classe appartengono. In questo caso, l'obiettivo è quindi stabilire *che cosa è presente nell'immagine* e, eventualmente, *dove si trova*.

#figure(
image("images/pipeline_immagini.png", width: 50%),
)

#figure(
image("images/c_r.png", width: 70%),
caption: [Pipeline di elaborazione delle immagini per il riconoscimento e la classificazione. .],
)

La classificazione può essere *binaria*, quando sono presenti soltanto due classi, oppure *multiclasse*, quando le classi possibili sono più di due.

Nel caso di un'immagine contenente più oggetti, il problema può diventare più complesso: non è sufficiente stabilire a quale classe appartiene l'intera immagine, ma è nece

== Tamplate Matching

Il termine template matching è molto generico nell’ambito del Pattern recognition, ma normalmente fa riferimento allo “ricerca” di un template T all’interno di un’immagine I con l’obiettivo di determinare se I contiene l’oggetto (match) e in quale posizione T appare nell’immagine. 

Global template matching: tutto l’oggetto

Local template matching: se si cerca una caratteristica visuale, come
un corner, un marchio, un particolare, un esempio è l'applicazione della Trasformata di Hough per la ricerca di linee o cerchi.

Ricerca di una sotto-immagine nota in un’immagine(template).

Dato il template ( un pattern di pixel), si verifica la sua presenza e l’eventuale posizione confrontando i valori dei pixel.

Sono possibili diverse misure per valutare il matching.

#figure(
image("images/template_matching.png", width: 55%),
caption: [Pipeline di elaborazione delle immagini per il riconoscimento e la classificazione. .],
)

Se il template e’ sovrapposto correttamente alla immagine avremo un valore alto. 

#figure(
image("images/template_matching_2.png", width: 70%),
caption: [Esempio di template matching. Il template è sovrapposto correttamente all’immagine, quindi il valore di matching è alto.],
)

Il template *T* è costituito da un oggetto rigido (normalmente una piccola immagine in formato raster). 

Normalmente i template hanno dimensione inferiore all’immagine; in caso contrario bisogna fare attenzione agli effetti di bordo ! 

T viene sovrapposto a I in tutte le possibili posizioni (rispetto agli assi X e Y), ma a seconda dell’applicazione, può essere anche necessario ruotarlo e scalarlo (trasformazione AFFINE).

Nel seguito denominiamo $T_i$ le istanze di T ottenute dalle trasformazioni precedenti (spostamento in X e Y, rotazione, scala).

Per ogni istanza $T_i$ il grado di similarità viene solitamente calcolato massimizzando la correlazione con la porzione di immagine I “coperta” da $T_i$ (che ha la stessa dimensione di $T_i$).

Possibili problemi:
- Se l’oggetto nell’immagine appare scalato, ruotato o distorto (prospettiva), avremo una matching errato.

- Se l’oggetto è parzialmente occluso, avremo una matching errato.

- Se ci sono cambiamenti nella scena (illuminazione ad esempio) il matching potrebbe essere compromesso.

#figure(
image("images/template_matching_3.png", width: 60%),
caption: [Esempio di template matching.],
)

Guardiamo al problema della localizzazione di una data immagine di riferimento (template) R all'interno di un'immagine di maggiore intensità (scala di grigi) I, che chiamiamo l'immagine di ricerca. 

Il compito è quello di trovare quelle posizioni in cui il contenuto dell'immagine di riferimento R e la corrispondente sotto-immagine di I sono uguali o più simili.

#figure(
image("images/template_matching_4.png", width: 50%),
caption: [Esempio di template matching.],
)

L'immagine di riferimento R viene spostata attraverso l'immagine di ricerca I da un offset (r, s) utilizzando le origini delle due immagini come punti di riferimento. 

Le dimensioni dell'immagine di ricerca $(w_I times h_I )$ e dell'immagine
di riferimento $ (w_R times h_R)$  determinano la regione di ricerca massima per questo confronto.

Sono state proposte diverse misure di distanza per le immagini di intensità bidimensionale, comprese le seguenti tre definizioni di base:


Somma delle differenze assolute:

$ d_A(r, s) = sum_{(i,j) in cal(R)} |I(r + i, s + j) - R(i, j)| $

Differenza massima:

$ d_M(r, s) = max_{(i,j) in cal(R)} |I(r + i, s + j) - R(i, j)| $

Somma delle differenze al quadrato:

$ d_E(r, s) = [ sum_{(i,j) in cal(R)} (I(r + i, s + j) - R(i, j))^2 ]^(1/2) $

Per trovare la migliore corrispondenza tra l'immagine di riferimento
R e l'immagine di ricerca I, è sufficiente ridurre al minimo il
quadrato di dE (che è sempre positivo), che può essere espanso a:

$ d_E^2(r, s) &= sum_((i,j) in R) (I(r+i, s+j) - R(i,j))^2  #h(4em) (11.5) \
            &= underbrace(sum_((i,j) in R) I^2(r+i, s+j), A(r,s))
            + underbrace(sum_((i,j) in R) R^2(i,j), B)
            - underbrace(2 dot sum_((i,j) in R) I(r+i, s+j) dot R(i,j), C(r,s)) . $

Il termine B nell'equazione sopra è la somma dei valori al quadrato dei pixel
dell'immagine di riferimento R, un valore costante (indipendente da r, s)
che può quindi essere ignorato. 

Se supponiamo che A(r,s) - l' "energia del segnale" - sia costante in tutta l'immagine I, allora anche
A(r, s) può essere ignorato e la posizione della massima correlazione
trasversale C(r, s) coincide con la migliore corrispondenza tra R e I.

* Minimizzare la distanza dE è equivalente a massimizzare la correlazione trasversale C(r, s) tra R e I.*

L'ipotesi fatta sopra che A(r, s) sia costante non vale per la maggior parte delle immagini, e quindi il risultato della correlazione incrociata varia fortemente con i cambiamenti di intensità nell'immagine I. 

La correlazione incrociata normalizzata compensa questa dipendenza tenendo conto dell'energia nell'immagine di riferimento e nella sotto-immagine corrente.

$ C_N(r, s) &= (C(r, s)) / sqrt(A(r, s) dot B) = (C(r, s)) / (sqrt(A(r, s)) dot sqrt(B)) \
            &= (sum_((i,j) in R) I(r+i, s+j) dot R(i,j)) / ( [sum_((i,j) in R) I^2(r+i, s+j)]^(1/2) dot [sum_((i,j) in R) R^2(i,j)]^(1/2) ) . $

$C_N(r, s)$ è sempre nell'intervallo [0, 1], indipendentemente dai rimanenti contenuti in I e R.

$ (w star f)(x, y) = sum_s sum_t w(s, t) f(x + s, y + t) $

$ gamma(x, y) = (sum_s sum_t [w(s, t) - bar(w)] [f(x + s, y + t) - bar(f)_(x y)]) / 
  ({sum_s sum_t [w(s, t) - bar(w)]^2 sum_s sum_t [f(x + s, y + t) - bar(f)_(x y)]^2}^(1/2)) $

#figure(
image("images/template_matching_5.png", width: 40%),
caption: [Schema di funzionamento del template matching.],
)

== Rigid Template matching


#figure(
image("images/RTM.png", width: 50%)
)


#figure(
image("images/RTM_2.png", width: 50%)
)

#figure(
image("images/RTM_3.png", width: 50%),
caption: [Esempi di rigid template matching.],
)

#figure(
image("images/RTM_4.png", width: 70%),
caption: [Esempi di rigid template matching.],
)


#figure(
image("images/RTM_5.png", width: 60%),
caption: [Esempi di rigid template matching.],
)

== Insiemi di addestramento e valutazione

Come faccio a trovare il giusto valore di soglia? 

Si parte sempre da una Raccolta dei Dati.

Dati che sono usati per training (per allenare il classificatore/riconoscitore) o di test (per testareil classificatore /riconoscitore).

Il riconoscimento (si/no) e’ un problema di classificazione binario, dove le due classi corrispondono a esempi Positivi (vera classe) e Negativi (classe resto del mondo).

L'apprendimento di un riconoscitore/classificatore supervisionato è tipicamente effettuato a partire da un insieme di addestramento (training set).

L'insieme di esempi utilizzati per valutare le prestazioni di un sistema prende il nome di test set .

Training set e test set sono disgiunti.

In un sistema di riconoscimento/localizzazione di oggetti, abbiamo due tipi di errori: 
- False riconoscimento/localizzazione : percentuale di casi in cui il sistema localizza un oggetto non corretto (questi errori sono detti anche false). 

- Mancato riconoscimento: percentuale di casi in cui il sistema non riconosce / localizza nessun oggetto, sebbene l’oggetto sia presente (questi errori sono detti anche drop o miss).

False e mancate localizzazioni sono spesso legate tra loro ed entrambe funzione di alcuni parametri di tolleranza del sistema: se si rende il sistema meno
tollerante ai falsi in modo da evitare che vengano localizzati oggetti non esistenti, aumenta la probabilità di perdere anche qualche oggetto genuino.

Viceversa, se si rende il sistema più tollerante in modo da localizzare tutti gli oggetti presenti (anche quelli “difficili”) allora aumenta la probabilità di localizzare anche qualche falso oggetto. 

I sistemi possono in genere essere regolati per operare a diversi livelli di tolleranza.

Nel nostro caso, la curva ROC viene creata tracciando il valore del True Positive Rate (TPR, frazione di veri positivi) rispetto al False Positive Rate (FPR, frazione di falsi positivi) a varie impostazioni di soglia. 

#figure(
image("images/soglia.png", width: 80%),
caption: [Diagramma delle soglie e curve ROC.],
)

Il numero di operazioni richieste cresce linearmente con il numero
di istanze e con il numero di pixel di I e T (e quindi quadraticamente
rispetto al lato di I e di T).

In pratica, per applicazioni real-time, l’approccio di base è
raramente applicabile.

== Multi-risoluzione

Si segue la ricerca su una gerarchia crescente di risoluzioni:
- Viene creata una “piramide” di risoluzioni sia per I che per T (ad esempio dimezzando la risoluzione ad ogni livello)
- La ricerca viene eseguita inizialmente sulla risoluzione più bassa, e ai
livelli successivi vengono analizzate solo le istanze promettenti (la cui correlazione al livello inferiore eccedeva una data soglia)
- Consente di eseguire una “scrematura” ai livelli iniziali e di perfezionare la localizzazione e filtrare “false somiglianze” ai livelli successivi, per esempio:
  - A metà risoluzione le operazioni si riducono di 16 volte.
  - A 1/4 quarto di risoluzione di 256 volte.
  - A $1/2^n$ di risoluzione di $2^{4n}$ volte, ma tipicamente oltre a 3, 4
  livelli non è possibile operare per mancanza di dettagli

Per ridurre il costo computazionale, gestire cambiamenti di scala, orientamento, prospettiva, piccole variazioni negli oggetti, rumore, etc, si puo’:
+ Adottare un approccio multi-risoluzione; la strategia di matching diventa però molto più complessa.
+ Usare solo le informazioni sui contorni; quando è possibile.
+ Aumentare il livello di astrazione, ovvero... (vedi slide successive)

== Matching fra contorni 

#figure(
image("images/matching.png", width: 80%),
caption: [Matching fra contorni.],
)

Il concetto classico di distanza non tiene conto della forma
degli oggetti, ma solo della distanza fra i pixel:

#figure(
image("images/matching_2.png", width: 50%),
caption: [Matching fra contorni usando la distanza tra contorni.],
)

=== Distanza di Hausdorff
 
La sitanza di Hausdorff è una misura di distanza tra due insiemi di punti, che tiene conto della forma degli oggetti:

$ h(A,B) = "Max"_"a appartiene ad A" ("min"_"b appartiene B" ("Dist" (a,b))) $

- La distanza di Hausdorff e' la distanza massima di un insieme di punti rispetto ad un altro insieme.
- La distanza di Hausdorff è orientata ovvero $h(A,B) != h(B,A)$.
- Quindi, siano $h(A,B)$ è la distanza da A a B (_forward_) E $h(B,A)$ distanza da B ad A (_backward_), la distanza di Hausdorff generalizzata e' definita come:

$ H(A,B) = "Max" (h(A,B), h(B,A)) $

Quando si parla di distanze di solito intendiamo quelle minime. 

Esempio: Se un punto X è alla distanza D da un poligono P intendiamo dire che X
è a distanza D dal punto più vicino di P.

Lo stesso dicasi per due poligoni. 

Se A e B sono due poligoni, la distanza minima
è quella più corta tra tutti i punti di A e quelli di B.

Quindi se D è la funzione distanza, Per ogni punto a della curva A trova il punto
della curva di B a distanza minima.

Quindi trova tra tutti i punti di A quello che ha minima distanza:



$ D(A,B) = min_"a appartiene ad A" (min_"b appartiene B" ("Dist" (a,b))) $

Si può considerare “Dist(∙, ∙)” come la distanza Euclidea.

Distanza di Hausdorff degli estremi dei triangoli P1 e  P2 degli esempi 1 e 2.

#figure(
image("images/matching_3.png", width: 30%),
caption: [Matching fra triangoli usando la distanza di Hausdorff.],
)

In ogni figura, i cerchi hanno raggio H( P1 , P2). 