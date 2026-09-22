= Edge detection

L'edge detection è la localizzazione in un’immagine dei contorni degli oggetti rappresentati

Non è una definizione operativa: la decomposizione della scena in oggetti (segmentazione) non è (necessariamente) nota quando si esegue l’edge detection.

Occorre una definizione legata alla natura fisica di un edge.

#figure(
  image("images/edge_d.png", width: 50%),
  caption: [Esempio di edge in un'immagine..],
)

Un *edge* è costituito da pixel adiacenti posizionati lungo una discontinuità rilevante di intensità:
- Un edge non è necessariamente legato al bordo di un oggetto
- Anche il rumore di acquisizione può causare discontinuità
- Una quantizzazione dell’immagine può alterare le discontinuità

Diversi aspetti di una scena possono produrre (o alterare) discontinuità in un’immagine:
- Proprietà geometriche degli oggetti
- Variazioni di riflettanza degli oggetti 
- Ombre

Gli edge si possono manifestare sotto forma di diverse variazioni di intensità:
- A gradino (ideale) quando la variazione è localizzata
- A rampa quando la variazione è graduale

#figure(
  image("images/edge_d2.png", width: 50%),
  caption: [Esempio di edge a gradino e a rampa in un'immagine..],
)

L’edge a gradino in una immagine digitale “reale” di fatto non esiste, in quanto:
- campionamento
- rumore
contribuiscono a smussare la discontinuità, producendo un edge a rampa.

La pendenza della rampa è inversamente proporzionale al grado di smussamento dell’edge (blurring) e dipende:
- dall’illuminante
- dalla frequenza di campionamento

Esistono anche edge a cresta e a tetto. 

Questi possono essere considerati coppie di edge a gradino o a rampa:

#figure(
  image("images/edge_d3.png", width: 50%),
  caption: [Esempio di edge a cresta e a tetto in un'immagine..],
)

Il concetto di variazione locale di intensità può essere catturato da quello di derivata

La derivata prima è:
- Nulla dove il segnale è piatto
- Positiva quando il segnale è crescente (da scuro a chiaro)
- Negativa quando il segnale è decrescente (da chiaro a scuro)
- Di modulo proporzionale all’entità della variazione

#figure(
  image("images/edge_d4.png", width: 70%),
  caption: [Esempio di edge e le loro derivate.],
)

Gli edge sono legati alle frequenze.

Si consideri ad esempio il segnale:
$ sin(omega x) $

e la sua derivata

$ omega cos(omega x) $

Il guadagno è proporzionale alla frequenza spaziale:


#figure(
  image("images/edge_d5.png", width: 70%),
  caption: [Seno di frequenza spaziale omega e la sua derivata.],
)

- Variazioni di intensità lente = basse frequenze = bassa variabilità f’
- Variazioni di intensità repentine = alte frequenze = alta variabilità f’

== Filtri derivativi

I filtri derivativi (solitamente lineari) si ottengono tramite un’approssimazione discreta della derivata prima.

Esempio in una dimensione:

$ f'(x) approx (f(x+h) - f(x))/h $

Ponendo a 1 il passo h:

$ f'(x) approx f(x+1) - f(x) arrow "[-1, +1]" $

Equivale a fare la convoluzone/correlazione sul segnale:

$ f'(x) approx f(x) xor [-1, +1] $

Le tecniche derivative selezionano gli edge in due passi:
- Viene utilizzato un filtro derivativo per accentuare le variazioni in intensità
- Gli edge vengono effettivamente selezionati considerando i pixel con derivata (in modulo) superiore ad una certa soglia

#figure(
  image("images/edge_d_5.png", width: 70%),
  caption: [Pixel di un edge e la loro derivata.],
)

La derivata seconda di $ omega cos (omega x) $ è:
$ f''(x) = -omega^2 sin(omega x) $

e la sua rappresentazione può essere sfruttata per effettuare sogliatura:
#figure(
  image("images/edge_d6.png", width:50%),
  caption: [Derivata seconda di un edge e sogliatura.],
)

invece la derivata prima viene sfruttata per identificare le regioni:

#figure(
  image("images/edge_d7.png", width:50%),
  caption: [Derivata seconda di un edge e identificazione delle regioni.],
)

Il gradiente costituisce l’estensione bidimensionale della derivata prima:

$ nabla I(x_0, y_0) = mat(
  (partial I(x_0, y_0)) / (partial x);
  (partial I(x_0, y_0)) / (partial y)
) = mat(
  I_x (x_0, y_0);
  I_y (x_0, y_0)
) $

Proprietà del gradiente:
  - posizione dell'edge $(x_0, y_0)$
  #figure(
  image("images/pos.png", width: 20%),
  caption: [Posizione dell'edge.],
)
  - Gradiente
    $ nabla f(x,y) equiv text("grad")[f(x,y)] equiv mat(g_x (x,y); g_y (x,y)) = mat((partial f(x,y)) / (partial x); (partial f(x,y)) / (partial y)) $
  - direzione Gradiente
    $ alpha(x,y) = tan^(-1) [ (g_y (x,y)) / (g_x (x,y)) ] $
  - magnitudine dell'edge
    $ ||nabla I(x_0, y_0)||_2 = sqrt(I_x (x_0, y_0)^2 + I_y (x_0, y_0)^2) $
    $ ||nabla I(x_0, y_0)||_1 = |I_x (x_0, y_0)| + |I_y (x_0, y_0)| $

== Differenze mobili
 Approssimazione delle componenti del gradiente tramite differenze finite
  $ I_x (x_0, y_0) approx I(x_0 + 1, y_0) - I(x_0, y_0) $
  $ I_y (x_0, y_0) approx I(x_0, y_0 + 1) - I(x_0, y_0) $

Realizzabili tramite convoluzione/correlazione con filtri lineari
  $ I_x approx I xor mat(-1, +1) $
  $ I_y approx I xor mat(-1; +1) $

 #figure(
  image("images/diff.png", width: 50%),
  caption: [Differenze mobili.],
)

=== Filtri di Roberts

Le derivate non devono necessariamente essere orizzontali o verticali (es. filtri di Roberts)
  $ mat(-1, 0; 0, 1) quad quad mat(0, 1; -1, 0) $


 #figure(
  image("images/diff_2.png", width: 50%),
  caption: [Differenze mobili con filtri di Roberts.],
)

=== Filtri di Sobel

I filtri a due componenti hanno il difetto di non posizionare l'edge in corrispondenza del centro del filtro, per risolvere il problema si usano filtri leggermente modificati
  $ I_x approx I xor mat(-1, 0, +1) $
  $ I_y approx I xor mat(-1; 0; +1) $
  $ I_x(x,y) xor f(x+1, y) - f(x-1, y) $
  $ I_y(x,y) xor f(x, y+1) - f(x, y-1) $

 #figure(
  image("images/diff_3.png", width: 80%),
  caption: [Differenze mobili binarie con filtri di Sobel.],
)

 #figure(
  image("images/diff_4.png", width: 60%),
  caption: [Differenze mobili con filtri di Sobel.],
)

== Filtri derivativi e rumore

Il rumore è messo in evidenza dalla derivata!
  $ f(x) = hat(f)(x) + e(x) $

  $ f(x+1) - f(x-1) = underbrace(hat(f)(x+1) - hat(f)(x-1), text("Valore corretto")) + underbrace(e(x+1) - e(x-1), text("Rumore")) $

   #figure(
  image("images/diff_5.png", width: 70%),
  caption: [Differenze mobili e rumore.],
   )

      #figure(
  image("images/diff_7.png", width: 70%),
  caption: [Derivate e rumore.],
   )

      #figure(
  image("images/diff_8.png", width: 70%),
  caption: [Derivate e rumore.],
   )

== Smoothing

I filtri di smoothing hanno la funzione di ridurre il rumore

  #figure(
  image("images/smooth.png", width: 70%),
  caption: [Pipeline di smoothing.],
   )

$ I xor "Smoothing") xor "Derivativo" xor I xor("Smoothing" xor "Derivativo") $

=== Filtri di Prewitt

Edge verticali
  $ mat(0, 1, 0; 0, 1, 0; 0, 1, 0) xor mat(-1, 0, +1) = mat(+1, 0, -1; +1, 0, -1; +1, 0, -1) $

Edge orizzontali
  $ mat(0, 0, 0; 1, 1, 1; 0, 0, 0) xor mat(-1; 0; +1) = mat(+1, +1, +1; 0, 0, 0; -1, -1, -1) $

=== Filtri di Sobel

Edge verticali
  $ mat(0, 1, 0; 0, 2, 0; 0, 1, 0) xor mat(-1, 0, +1) = mat(+1, 0, -1; +2, 0, -2; +1, 0, -1) $

Edge orizzontali
  $ mat(0, 0, 0; 1, 2, 1; 0, 0, 0) xor mat(-1; 0; +1) = mat(+1, +2, +1; 0, 0, 0; -1, -2, -1) $

    #figure(
  image("images/sobel.png", width: 70%),
  caption: [Applicazione dei filtri di Sobel.],
   )

=== Filtri gaussiani

Il filtro Gaussiano è uno dei filtri di smoothing più utilizzati:

$ G(x, y) = exp(- (x^2 + y^2) / (2 sigma^2)) $

$ (partial G(x, y)) / (partial x) = - x / sigma^2 exp(- (x^2 + y^2) / (2 sigma^2)) = G_x (x, y) $

$ (partial G(x, y)) / (partial y) = - y / sigma^2 exp(- (x^2 + y^2) / (2 sigma^2)) = G_y (x, y) $

#figure(
image("images/gauss_1.png", width: 65%),
caption: [Applicazione del filtro Gaussiano.],
)

L’entità dello smoothing, determinata dal parametro $sigma$, determina il livello di dettaglio degli edge:

#figure(
image("images/gauss_2.png", width: 55%)
)

#figure(
image("images/gauss_3.png", width: 55%),
caption: [Applicazione del filtro Gaussiano al variare del parametro $sigma$.],
)

#figure(
image("images/gauss_4.png", width: 55%),
caption: [Applicazione del filtro Gaussiano al variare del parametro $sigma$.],
)

== Filtri derivativi del secondo ordine

Come si sceglie la soglia per trovare gli edge?

I picchi locali (min e max) nella derivata prima di un segnale corrispondono ai punti in cui la derivata seconda si annulla:

#figure(
image("images/der.png", width: 70%)
)

Nota: cercare i punti in cui la derivata seconda si annulla non
è sufficiente!

La derivata prima deve essere non nulla (in pratica il modulo deve superare una soglia):

$ |f'(x)| > t and f''(x) = 0 $

Per via del campionamento, nel segnale discreto la derivata
seconda può cambiare segno senza assumere mai il valore 0): si cerca il cambio di segno (zero-crossing).

In due dimensioni si considera il Laplaciano.

E’ dato dalla somma di due derivate seconde.

$ nabla^2 I(x_0, y_0) = (partial^2 I(x_0, y_0)) / (partial x^2) + (partial^2 I(x_0, y_0)) / (partial y^2) $

Assume valore nullo in corrispondenza degli edge e dove l’intensità varia linearmente.

Il Laplaciano può essere approssimato (tramite differenze
finite) con uno dei seguenti filtri lineari:

$ mat(0, -1, 0; -1, 4, -1; 0, -1, 0) quad quad mat(-1, -1, -1; -1, 8, -1; -1, -1, -1) $

Dato che il Laplaciano è la somma di due derivate, è molto sensibile al rumore.

Conviene sempre applicarlo dopo aver effettuato uno smoothing.

#figure(
image("images/laplace.png", width: 70%),
caption: [Applicazione del Laplaciano.],
)

== Laplaciano del Gaussiano

L’applicazione combinata di un filtro Gaussiano e di uno Laplaciano produce un filtro lineare detto Laplaciano del Gaussiano

$ g(x) = exp(- x^2 / (2 sigma^2)) $

$ g'(x) = - x / sigma^2 exp(- x^2 / (2 sigma^2)) $

$ g''(x) = (x^2 / sigma^4 - 1 / sigma^2) exp(- x^2 / (2 sigma^2)) $

#figure(
image("images/gauss_5.png", width: 55%),
caption: [Applicazione del filtro Laplaciano del Gaussiano.],
)

#figure(
image("images/gauss_6.png", width: 55%),
caption: [Laplaciano del Gaussiano.],
)

#figure(
image("images/gauss_7.png", width: 65%),
caption: [Pipeline di smoothing e Laplaciano del Gaussiano.],
)

Gli edge nell’immagine ottenuta dall’analisi delle derivate seconde (zero-crossing) sono ben localizzati (edge sottile).

Nell’immagine degli edge ottenuta con la LoG si presentano numerosi artefatti a forma di cicli chiusi, (effetto spaghetti).

== Tecnniche derivative

Le tecniche derivative per l’edge detection sono:
- Semplici da comprendere e implementare– computazionalmente poco onerose
- L’approccio locale delle tecniche derivative determina anche difetti:
  - individuazione di edge spuri (rumore, …)
  - edge frastagliati, interrotti
  - scarsa localizzazione (dipende dall’entità dello smoothing)

  #figure(
image("images/der_2.png", width: 30%),
caption: [Esempio di problemi negli edge rilevati con tecniche derivative.],
)

== Canny edge detector

Approccio analitico per l’edge detection.

Usa un modello matematico per edge e rumore.

Formalizza criteri di ottimalità per l’edge detection.
 
Determina un filtro lineare ottimale.

I risultati sperimentali confermano la bontà dell’approccio.

Costituisce una delle tecniche più utilizzate, ad esempio, per la computer vision.

Modello di edge:
- Un edge (monodimensionale) viene modellato come una funzione a gradino (di altezza $h_E$, situato nell’origine)
Modello di rumore:
  - rumore gaussiano bianco (di deviazione $omega_n$)

    #figure(
image("images/canny.png", width: 33%),
caption: [Esempio di rumoregaussiano bianco.],
)

Il “filtro di edge” f(x) deve essere tale da avere:
- Buona Rilevazione
- La probabilità di non individuare un edge presente e la probabilità di individuare falsi edge devono essere minime
- Buona Localizzazione
- La distanza fra il punto di edge individuato e la sua effettiva posizione deve essere minima
- Risposta Singola
- Per un edge ci deve essere un’unica risposta

Canny ha determinato una funzione analitica dei tre criteri e li ha combinati massimizzando la risposta finale del filtro, il filtro ottimale ha la forma:
    #figure(
image("images/canny_2.png", width: 33%),
caption: [Filtro ottimale di Canny.],
)

Può essere approssimato alla derivata della Gaussiana, soluzione adottata nella maggior parte delle implementazioni.

l lavoro di Canny è analitico e preciso nel caso monodimensionale e in un contesto ideale (edge a gradino).

Canny introduce alcune euristiche per l’estensione al dominio bidimensionale delle immagini reali:
- gli edge sono i massimi locali del gradiente
- uso di due soglie: una per individuare gli edge più netti ed un’altra per gli edge più deboli
- analisi degli edge per avere una risposta singola

Algoritmo:
+ Smooth dell’immagine con un filtro Gaussiano di parametro $sigma$
+ Calcolo del gradiente dell’immagine (magnitudine e direzione)
+ Identificazione dei possibili edge (non-maximum-suppression)
+ Rimozione degli edge non rilevanti (isteresi) mediante analisi a doppia soglia (a,b)

    #figure(
image("images/canny_3.png", width: 33%),
caption: [Applicazione del filtro di Canny.],
)

Vengono selezionati solo i punti che sono di massimo locale nella magnitudine del gradiente, in direzione normale all’edge:

    #figure(
image("images/supp.png", width: 55%),
caption: [Esempio di non-maximum-suppression.],
)

L’individuazione dei punti di massimo richiede un’interpolazione dei valori della magnitudine del gradiente.

Un pixel viene “soppresso” se la magnitudine è inferiore ad almeno uno dei valori interpolati:
    #figure(
image("images/supp_2.png", width: 60%),
caption: [Esempio di non-maximum-suppression.],
)

    #figure(
image("images/supp_4.png", width: 60%),
caption: [Sharpenning degli edge trovati con il metodo di Canny.],
)

Il metodo di Canny si conclude con un processo di sogliatura applicata alla magnitudine dei pixel selezionati dalla fase di non-maximum suppression.


Il metodo prevede due soglie *a e b*:
$ a < b $

Se la magnitudine è inferiore alla soglia a il pixel viene scartato (non edge).

Se la magnitudine è superiore alla soglia b il pixel viene selezionato (edge forti).

Se la magnitudine assume un valore intermedio i pixel vengono considerati edge (deboli) solo se sono connessi a edge forti, tramite altri edge (forti o deboli).

    #figure(
image("images/canny_4ù.png", width: 70%),
caption: [Applicazione della sogliatura a doppia soglia.],
)

    #figure(
image("images/canny_5.png", width: 70%),
caption: [Applicazione della sogliatura a doppia soglia.],
)

== Edge detection nelle immagini a colori

Nelle immagini a livelli di grigio gli edge vengono individuati analizzando le variazioni di intensità.

Il colore nelle immagini introduce un ulteriore fattore da tenere in considerazione.

Soluzione semplice: localizzazione degli edge nell’immagine di luminanza.

Spesso il risultato è soddisfacente.

Per alcune immagini il risultato non è ottimale.

In luminanza alcuni particolari si appiattiscono.

Un possibile approccio è il calcolo degli edge sui singoli canali e poi la combinazione delle mappe di edge:

    #figure(
image("images/edge_4.png", width: 70%),
caption: [Applicazione della sogliatura a immagini a colori.],
)

    #figure(
image("images/edge_6.png", width: 50%),
caption: [Applicazione di Prewitt a immagini a colori con AND e OR.],
)

Un altro semplice approccio prevede il calcolo della somma delle magnitudini dei gradienti di ciascun canale:

$ G(x, y) = ||nabla I_R(x, y)||_2 + ||nabla I_G(x, y)||_2 + ||nabla I_B(x, y)||_2 $

Viene comunque persa l’informazione che riguarda la struttura dell’edge (come varia il colore nell’intorno di un pixel ?)

    #figure(
image("images/edge_5.png", width: 50%),
caption: [Applicazione di Prewitt a immagini con somma delle magnitudini.],
)

La somma del modulo dei tre gradienti nel punto centrale è la stessa per entrambe le immagini:

    #figure(
image("images/edge_7.png", width: 50%),
caption: [Applicazione del gradiente a immagini a colori con somma delle magnitudini.],
)

Per la prima immagine dovrebbe essere maggiore poiché i gradienti dei tre canali sono concordi, mentre nella seconda solo due gradienti su tre hanno la stessa direzione.

=== Metodo di Di Zenzo

Il metodo di *Di Zenzo* è una tecnica per il *rilevamento dei bordi nelle immagini a colori*.

A differenza dei metodi applicati separatamente ai singoli canali, considera congiuntamente le variazioni dei diversi canali dell'immagine.

Il metodo costruisce una *matrice $2 times 2$* a partire dalle derivate spaziali dei canali e ne analizza gli autovalori per determinare la *forza* e la *direzione del bordo*.

In questo modo è possibile rilevare sia i bordi dovuti a variazioni di intensità, sia quelli dovuti a variazioni di colore.


=== Color edge detection

Il metodo di Di Zenzo risulta spesso più efficace rispetto alle tecniche derivative applicate all’immagine di luminanza.

La maggiore accuratezza si paga come costo computazionale.

Il risultato dei metodi di color edge detection dipendono anche dallo spazio colore di lavoro:

    #figure(
image("images/color_detection.png", width: 80%)
)

    #figure(
image("images/color_detection_2.png", width: 80%)
    )

    #figure(
image("images/color_detection_2.png", width: 80%),
caption: [Applicazione del metodo di Di Zenzo a immagini a colori con spazio colore HSV.],
)

== Edge Linking


    #figure(
image("images/edge_l.png", width: 80%),
caption: [Esempio di edge linking con treshold diversi],
)

I metodi di edge linking consentono di rielaborare una mappa degli edge:
  - Connettendo edge interrotti
  - Rimuovendo edge spuri
Metodi locali:
- Gli edge sono raggruppati considerando le relazioni fra pixel che appartengono ad uno stesso vicinato
Metodi globali:
- Tutti gli edge dell’immagine sono considerati per cercare sottoinsiemi che abbiano determinate proprietà di similarità, ad esempio l’appartenenza ad una stessa curva

=== Metodi locali

Per ogni pixel di edge, si analizzano le caratteristiche dei pixel vicini, alla ricerca di pixel “simili”: 
- Magnitudine del gradiente
- Direzione (normale) del gradiente

$ ( abs(norm(nabla I(x_1, y_1))_2 - norm(nabla I(x_2, y_2))_2) < t ) and ( abs(n(x_1, y_1) dot n(x_2, y_2)) < s ) $

Pixel simili vengono connessi e inclusi in un unico contorno.

Dopo aver raggruppato gli edge in insiemi è possibile eliminare i piccoli gruppi di edge.

Questo modo di procedere suggerisce di impostare i parametri per la localizzazione degli edge in modo da selezionare molti punti.

=== Trasformata di Hough: Metodi globali

•utti i punti di edge nell’immagine vengono considerati e vengono mantenuti solo quelli che soddisfano determinati criteri globali come, ad esempio, l’appartenenza a
determinate forme.

Un esempio tipico consiste nella ricerca nella mappa degli edge di punti collineari, cioè che giacciono su una stessa retta:
- Dati n punti edge ci sono n(n-1)/2 possibili rette
- Per ogni retta occorre calcolare la distanza dagli n punti
- Totale: O($$n^3$$) confronti

La trasformata di Hough è  una tecnica che permette di riconoscere particolari
configurazioni di punti presenti nell’immagine, come segmenti, curve o altre forme prefissate.

E’ un tipico operatore globale.

Il principio fondamentale è che la forma cercata può essere espressa tramite una funzione nota che fa uso di un insieme di parametri.

Una particolare istanza della forma cercata è quindi completamente precisata dal valore assunto dall’insieme di parametri.

Consente di analizzare la collinearità dei punti di edge in modo efficiente.

Permette di individuare la presenza di particolari curve parametriche (circonferenze, ellissi, parabole, …).

La trasformata di Hough è un esempio di metodo ad accumulo di evidenza.

Ogni pixel di edge contribuisce ad indicare la presenza delle curve a cui appartiene.

Una retta (non verticale) nel piano cartesiano può essere
determinata dalla coppia di parametri (m,q):
- m è il coefficiente angolare e rappresenta la pendenza della retta
- q indica l’intersezione con l’asse delle ordinate (x=0)

#figure(
image("images/retta.png", width: 40%),
caption: [Esempio di retta nel piano cartesiano.],
)

Dato il punto nel piano di coordinate $(x_i ,y_i)$, ci sono infinite rette che passano per esse (fascio).

I parametri di ciascuna retta del fascio soddisfano la relazione:

$ q = y_i - m x_i $

Disegnando in un grafico i parametri delle rette del fascio passanti per $(x_i ,y_i)$ si ottiene una retta nello spazio dei parametri.

Ad un punto nel piano cartesiano corrisponde una retta nello spazio dei parametri:

    #figure(
image("images/retta_2.png", width: 70%),
caption: [Esempio di retta nello spazio dei parametri.],
)

Dati due punti, le rette corrispondenti nello spazio dei parametri si intersecano, individuando i parametri (m\*,q\*) della retta passante per entrambi i punti:

    #figure(
image("images/retta_3.png", width: 70%),
caption: [Esempio di retta nello spazio dei parametri.],
)

Punti collineari producono intersezioni nello spazio dei parametri:

    #figure(
image("images/retta_4.png", width: 70%),
caption: [Esempio di retta nello spazio dei parametri.],
)

La trasformata di Hough individua le rette su cui giacciono i punti collineari tramite l’analisi dello spazio dei parametri opportunamente discretizzato.

Il piano dei parametri è quantizzato con una matrice A , i cui elementi (inizializzati a 0) fungono da accumulatori.

La dimensione di A dipende dal numero di valori nei quali sono stati discretizzati i parametri m e q.

Per ciascun pixel di edge $(x_k,, y_k)$ si individua l’insieme dei valori ${(m_i,q_j)}$ (m e q discretizzati) tale per cui:

$ y_k = m_i x_k + q_j $ 

è soddisfatta.

Per ogni elemento in ${(m_i ,q_j)}$ si aggiorna A:

$ A(i , j ) = A(i , j ) +1 $

Al termine del calcolo della trasformata, l’elemento A(i , j ) contiene il numero di punti nel piano cartesiano che giacciono (circa) sulla retta di equazione:

$ y = m_i x + q_j $

Grandi valori di A sono rappresentativi di linee significative,
mentre piccoli valori corrispondono o a punti isolati o a
segmenti corti che possono essere rimossi.

La trasformata non risente di eventuali interruzioni lungo le
linee nel piano cartesiano.

La quantizzazione uniforme del coefficiente angolare m
causa una disomogeneità della precisione della trasformata
rispetto all’inclinazioni delle rette.

Ad esempio, prendendo m a valori interi nell’intervallo [-3,3]:

    #figure(
image("images/retta_5.png", width: 60%),
caption: [Esempio di retta nello spazio dei parametri.],
)

La parametrizzazione della retta $y= m_i x+ q$ non è quindi particolarmente adatta:

- Per m grande in modulo corrisponde un piccolo angolo della retta corrispondente (se mè quantizzato uniformemente)
- Non possono essere rappresentate rette verticali. occorrerebbe $ m = +infinity $ 
- Questo tipo di problemi può essere risolto considerando una parametrizzazione differente: 

$ x cos(theta ) + y sin (theta ) = r, quad theta\in[0, 2 pi), r >= 0 $

    #figure(
image("images/retta_6.png", width: 60%),
caption: [Esempio di retta nello spazio dei parametri.],
)

Di solito i contorni vengono rilevati in maniera frammentaria: la trasformata di Hough può essere utilizzata come strumento di edge linking.

Le rette corrispondenti ai punti di massima accumulazione indicano le rette su cui giacciono gli edge.

Una procedura di edge linking tramite la trasformata di
Hough può essere organizzata nei seguenti passi:
+ Calcolo del gradiente
+ Sogliatura del gradiente e formazione di un’immagine binaria
+ Quantizzazione dello spazio dei parametri e costruzione della matrice di accumulazione
+ Ricerca dei massimi nell’array di accumulazione
+ Analisi delle relazioni fra i pixel accumulati in una determinata cella
 (soprattutto in termini di continuità).

  Ad esempio le lacune fra punti allineati, ma disconnessi sono
  considerate significative se superiori ad un certo valore di soglia.

    #figure(
image("images/retta_7.png", width: 70%),
caption: [Applicazione della trasformata di Hough per l’edge linking.],
)

    #figure(
image("images/retta_8.png", width:60%),
caption: [Applicazione della trasformata di Hough per l’edge linking in presenza di 0 rette.],
)

Più in generale, la trasformata di Hough può essere utilizzata per rilevare forme parametriche:

$ F (x,y,p_1, p_2,…,p_N)=0 $-
- Cerchi
- Parabole
- Ellissi 
-  …

Gli estremi del dominio quantizzato dello spazio dei parametri sono scelti in modo da potere includere tutte le rette significative nell’immagine.

Se m è quantizzato in M valori:
- Per ogni punto di edge si ottengono allora M coppie (m,q)
- Se i punti di edge sono n il numero degli aggiornamenti è nM

C’è un trade-off tra localizzazione e sensibilità al rumore

    #figure(
image("images/retta_9.png", width: 70%),
caption: [Applicazione della trasformata di Hough per l’edge linking in presenza di rumore.],
)