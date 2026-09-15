= Operatori locali

Se disponiamo di una sequenza video o di una serie di immagini della stessa scena e
l'oggetto osservato non si muove, possiamo utilizzare i diversi fotogrammi per
ridurre il rumore mediante mediazione.

== Rumore e illuminazione

Anche le condizioni di illuminazione della scena possono influenzare l'esito della
stima. Spesso si assume che, negli istanti di tempo
$t = 0, dots, N - 1$, l'illuminazione della scena rimanga costante.

Questa ipotesi può essere falsa, in particolare quando vengono utilizzate
lampade fluorescenti.

#figure(
  image("images/img_diff_luce.png", width: 70%),
  caption: [Differenza tra due fotografie consecutive scattate con illuminazione fluorescente. La differenza evidenzia che l'illuminazione può variare anche tra acquisizioni molto ravvicinate.]
)

Consideriamo una sequenza di $N$ immagini della stessa scena. Per ogni pixel
$(i,j)$ possiamo calcolare il valore medio e la deviazione standard dei valori
assunti dal pixel nelle diverse immagini.

La media del pixel $(i,j)$ è:

$ mu(i,j) = 1/N sum_(t=0)^(N-1) I_t(i,j) $

La deviazione standard è:

$ sigma(i,j) = sqrt(1/N sum_(t=0)^(N-1) (I_t(i,j) - mu(i,j))^2) $

La deviazione standard descrive quanto i valori del pixel $(i,j)$ si discostano
dal valore medio stimato.

La media delle deviazioni standard su tutta l'immagine può essere utilizzata
come stima del rumore medio:

$ sigma_"medio" = 1/(M N) sum_i sum_j sigma(i,j) $

dove $M N$ è il numero complessivo di pixel.

Il massimo delle deviazioni standard può invece essere utilizzato come stima
del rumore nel caso peggiore:

$ sigma_"max" = max_(i,j) sigma(i,j) $

== Perché ridurre il rumore?

Il rumore non degrada solamente la qualità visiva di un'immagine: in alcuni casi
può modificarne anche l'interpretazione.

#figure(
  image("images/monnalisa.png", width: 55%),
  caption: [Immagine originale della Monna Lisa e esempio di rumore casuale.]
)

Consideriamo un'immagine e aggiungiamo un rumore casuale con media nulla.
Ripetendo l'operazione più volte otteniamo immagini differenti.

In linea di principio potremmo considerarle equivalenti, poiché la differenza
tra esse è dovuta soltanto al rumore. Tuttavia, il sistema visivo umano può
interpretare queste piccole variazioni in modo significativo.

#figure(
  image("images/monnalisa_deg.png", width: 55%),
  caption: [Esempi della stessa immagine degradata con differenti realizzazioni di rumore casuale.]
)

Nel caso di un volto, il rumore può modificare la percezione delle
micro-espressioni facciali. Il nostro sistema visivo è infatti particolarmente
sensibile a piccole variazioni nella configurazione del volto.

Di conseguenza, il rumore può influenzare significativamente l'interpretazione
di un'immagine da parte di un osservatore.

Questo problema è particolarmente importante in applicazioni come la diagnosi
medica, dove piccole variazioni possono avere conseguenze rilevanti.

Il rumore può inoltre influenzare i sistemi automatici di analisi delle immagini,
come le reti neurali convoluzionali.

#figure(
  image("images/rumore_AI.png", width: 80%),
  caption: [Esempio dell'effetto del rumore sulla classificazione automatica di un'immagine.]
)

== Restauro di immagini degradate

Il processo di degradazione di un'immagine può essere modellato come:

$ g(x,y) = H[f(x,y)] + eta(x,y) $

dove:

- $f(x,y)$ è l'immagine originale;
- $H$ è la funzione o operatore di degradazione;
- $eta(x,y)$ è il rumore additivo;
- $g(x,y)$ è l'immagine degradata.

#figure(
  image("images/degrado.png", width: 80%),
  caption: [Modello di degradazione di un'immagine.]
)

Dato $g(x,y)$ e una certa conoscenza dell'operatore di degradazione $H$ e del
rumore, l'obiettivo del restauro è ottenere la migliore stima possibile
dell'immagine originale:

$ hat(f)(x,y) $

Per semplicità, supponiamo che il rumore sia indipendente dalle coordinate
spaziali e non correlato con l'immagine.

In queste condizioni, il rumore può essere descritto statisticamente attraverso
la funzione densità di probabilità, o *PDF* (*Probability Density Function*),
del suo livello di grigio.

Sistemi di acquisizione differenti possono generare differenti tipi di rumore.
I diversi modelli di rumore possono essere riconosciuti anche attraverso
l'istogramma dei valori.

#figure(
  image("images/rumore_prob.png", width: 100%),
  caption: [Esempi di distribuzioni di diversi tipi di rumore: gaussiano, impulsivo, uniforme e speckle.]
)

Tra i modelli più comuni troviamo:

- rumore gaussiano o normale;
- rumore impulsivo o salt-and-pepper.

#figure(
  image("images/rumore_tipi.png", width: 100%),
  caption: [Immagine originale, immagini degradate da differenti tipi di rumore e relativi istogrammi.]
)

=== Rumore gaussiano

Il rumore gaussiano è spesso associato al rumore elettronico dei circuiti e dei
sensori. Può diventare particolarmente significativo in condizioni di scarsa
illuminazione o a temperature elevate.

In assenza di informazioni più precise, il rumore può essere modellato come una
variabile aleatoria gaussiana a media nulla:

$ eta(i,j) ~ N(0, sigma^2) $

La funzione densità di probabilità della distribuzione gaussiana è:

$ p(x) = 1/(sqrt(2 pi) sigma) exp(-((x-mu)^2)/(2 sigma^2)) $

Nel caso di rumore a media nulla si ha $mu = 0$.

La deviazione standard $sigma$ controlla la larghezza della distribuzione:
quanto maggiore è $sigma$, tanto maggiore è la probabilità di osservare
scostamenti elevati dal valore medio.

Assumiamo inoltre che il rumore presente in un pixel a un determinato istante
sia indipendente dal rumore presente negli altri pixel e negli altri istanti.

=== Media, varianza e deviazione standard

Consideriamo una serie di valori $x_i$ e la loro media:

$ bar(x) = 1/N sum_(i=1)^N x_i $

Lo scarto del valore $x_i$ rispetto alla media è:

$ d_i = x_i - bar(x) $

La media degli scarti con il loro segno è nulla:

$ 1/N sum_i d_i = 0 $

Per misurare la dispersione dei dati utilizziamo quindi il quadrato degli
scarti.

La varianza è:

$ sigma^2 = 1/N sum_(i=1)^N (x_i - bar(x))^2 $

La deviazione standard è la radice quadrata della varianza:

$ sigma = sqrt(1/N sum_(i=1)^N (x_i - bar(x))^2) $

La deviazione standard è quindi una misura della dispersione dei valori
rispetto alla media.

=== Rumore impulsivo

Il rumore impulsivo, detto anche *salt-and-pepper*, è caratterizzato dalla
presenza di valori anormalmente elevati o bassi rispetto ai pixel circostanti.

Può essere dovuto, ad esempio, a errori o transitori durante il processo di
acquisizione.

Questo tipo di rumore è particolarmente evidente nell'immagine perché produce
pixel molto chiari o molto scuri.

I parametri statistici dei diversi modelli di rumore possono essere stimati a
partire dalle specifiche dei sensori, da acquisizioni di target specifici o
analizzando regioni omogenee delle immagini.

== Quantificazione del rumore: SNR

Il rapporto segnale-rumore, o *SNR* (*Signal-to-Noise Ratio*), permette di
quantificare il rapporto tra la componente utile del segnale e quella dovuta
al rumore.

Una forma comune è:

$ "SNR" = sigma_s / sigma_eta $

dove:

- $sigma_s$ è una misura della potenza o deviazione del segnale;
- $sigma_eta$ è una misura della potenza o deviazione del rumore.

Quando si utilizza la potenza del segnale e del rumore, l'SNR espresso in
decibel è normalmente definito come:

$ "SNR"_("dB") = 10 log_10(P_s / P_eta) $

Se invece si utilizzano ampiezze o deviazioni standard, equivalentemente:

$ "SNR"_("dB") = 20 log_10(sigma_s / sigma_eta) $

== Metriche oggettive: confronto con un'immagine di riferimento

Per quantificare quanto un'immagine sia stata degradata possiamo confrontarla
con un'immagine di riferimento non degradata.

=== MSE

Il *Mean Square Error* (MSE) misura la media dei quadrati delle differenze tra
i pixel delle due immagini:

$ "MSE" = 1/N sum_(i=1)^N (x_i - y_i)^2 $

dove:

- $x_i$ è il valore del pixel nell'immagine di riferimento;
- $y_i$ è il valore del pixel nell'immagine degradata;
- $N$ è il numero complessivo di pixel.

Un MSE piccolo indica una differenza media piccola tra le due immagini.

=== PSNR

Il *Peak Signal-to-Noise Ratio* (PSNR) è una metrica derivata dall'MSE:

$ "PSNR" = 10 log_10(L^2 / "MSE") $

dove $L$ è il massimo valore rappresentabile dal pixel.

Per un'immagine con $b$ bit per pixel:

$ L = 2^b - 1 $

Un PSNR elevato indica una maggiore somiglianza numerica tra l'immagine
degradata e quella di riferimento.

MSE e PSNR sono molto utilizzati perché sono semplici da calcolare.
Tuttavia, non sempre corrispondono alla percezione del sistema visivo umano.

=== Texture masking

La percezione del rumore dipende anche dal contenuto locale dell'immagine.

#figure(
  image("images/texture_masking.png", width: 70%),
  caption: [Esempio di texture masking.]
)

Nelle zone uniformi il rumore può essere facilmente percepito, mentre nelle zone
molto strutturate o caratterizzate da texture complesse può essere meno evidente.

Questo fenomeno è chiamato *texture masking*.

Per questo motivo due immagini con lo stesso MSE possono essere percepite come
molto diverse dal punto di vista qualitativo.

== Filtri spaziali per la riduzione del rumore

Le tecniche di riduzione del rumore possono essere classificate in base al
dominio nel quale operano:

+ tecniche nel dominio spaziale;
+ tecniche nel dominio della frequenza.

Le tecniche nel dominio spaziale operano direttamente sui pixel dell'immagine,
generalmente utilizzando piccole regioni locali.

Le tecniche nel dominio della frequenza operano invece sulla rappresentazione
in frequenza dell'immagine.

In questa trattazione consideriamo principalmente i filtri spaziali.

== Operatori locali

Un operatore locale calcola il nuovo valore di un pixel utilizzando le
informazioni contenute in un intorno del pixel stesso.

Per definire un operatore locale sono quindi necessari:

- un *intorno*;
- una *maschera* o *kernel*;
- un'operazione da applicare ai pixel dell'intorno.

#figure(
  image("images/filtro.png", width: 70%),
  caption: [Esempio di operatore locale.]
)

Il filtro viene fatto scorrere sull'intera immagine e, per ogni posizione,
calcola il nuovo valore del pixel centrale.

Se l'operazione è lineare, si parla di *filtro spaziale lineare*.
Se l'operazione non è lineare, si parla di *filtro spaziale non lineare*.

== Filtri spaziali lineari

Consideriamo un'immagine $f$ e una maschera $w$ di dimensione $m times n$.

Poniamo:

$ a = (m-1)/2 $

$ b = (n-1)/2 $

Il filtraggio lineare può essere espresso come:

$ g(x,y) = sum_(s=-a)^a sum_(t=-b)^b w(s,t) f(x+s,y+t) $

La maschera contiene i coefficienti che determinano quanto ciascun pixel
dell'intorno contribuisce al risultato.

#figure(
  image("images/pesi_maschere.png", width: 70%),
  caption: [Esempi di maschere di filtraggio con pesi differenti.]
)

Nei filtri di smoothing è comune utilizzare maschere normalizzate, cioè con
somma dei coefficienti pari a $1$:

$ sum_s sum_t w(s,t) = 1 $

In questo modo, se tutti i pixel dell'intorno hanno valore costante $c$:

$ g(x,y) = c sum_s sum_t w(s,t) = c $

quindi una regione uniformemente grigia rimane invariata.

#figure(
  image("images/filtraggio.png", width: 70%),
  caption: [Esempio di applicazione di un filtro spaziale.]
)

== Maschera e kernel

La *maschera* è una matrice di coefficienti che stabilisce quali pixel
dell'intorno partecipano al calcolo e con quale peso.

Il termine *kernel* viene comunemente utilizzato per indicare questa matrice
quando viene impiegata in un'operazione di filtraggio.

Ad esempio, consideriamo il kernel:

#figure(
  image("images/kernel_f.png", width: 55%),
  caption: [Esempio di applicazione di un kernel a un intorno di pixel.]
)

Se i coefficienti non nulli sono $1/2$, $1$ e $1/2$, la loro somma è:

$ 1/2 + 1 + 1/2 = 2 $

Il kernel non è quindi normalizzato.

Una maschera può essere rettangolare e non deve necessariamente essere
quadrata.

È inoltre importante distinguere tra *kernel* e *filtro*: il kernel è l'insieme
dei coefficienti, mentre il filtro è l'operazione complessiva che utilizza il
kernel per elaborare l'immagine.

== Dimensione delle maschere

Le maschere utilizzate nei filtri spaziali hanno generalmente dimensioni
dispari, ad esempio:

$ 3 times 3, 5 times 5, 7 times 7 $

In questo modo è possibile definire un pixel centrale attorno al quale
costruire l'intorno.

La maschera non deve però essere necessariamente quadrata: sono possibili anche
maschere come $1 times 3$, $3 times 1$, $3 times 5$, ecc.

== Buffer di appoggio

Durante il filtraggio è necessario utilizzare un *buffer di appoggio*.

Non bisogna infatti modificare direttamente l'immagine originale mentre si
calcolano i nuovi valori.

Se lo facessimo, i pixel successivi utilizzerebbero nell'intorno alcuni valori
già modificati, producendo effetti di trascinamento e rendendo il risultato
dipendente dall'ordine di elaborazione.

È quindi preferibile leggere dall'immagine originale e scrivere i risultati in
una nuova immagine.

== Gestione dei contorni

Quando la maschera raggiunge il bordo dell'immagine, alcuni pixel dell'intorno
si trovano al di fuori dell'immagine.

Esistono diverse strategie per gestire questi casi:

- aggiungere pixel esterni con valore costante;
- duplicare i pixel del bordo;
- utilizzare solo i pixel effettivamente presenti nell'immagine;
- considerare l'immagine periodica, come se fosse avvolta su un toro;
- ridurre l'area dell'immagine risultante.

#figure(
  image("images/contorni.png", width: 40%),
  caption: [Esempi di gestione dei contorni durante il filtraggio.]
)

== Correlazione e convoluzione

La *correlazione* misura la somiglianza tra due segnali o immagini.

Nel filtraggio, la correlazione applica direttamente il kernel all'intorno
dell'immagine.

La *convoluzione* è simile alla correlazione, ma prima dell'applicazione il
kernel viene ruotato di $180 degree$.

Per una convoluzione bidimensionale:

$ g(x,y) = sum_s sum_t f(x-s,y-t) h(s,t) $

La differenza fondamentale è quindi la riflessione del kernel rispetto ai due
assi.

#figure(
  image("images/convoluzione.png", width: 40%),
  caption: [Esempio di convoluzione tra un'immagine e una maschera.]
)

Se il kernel è simmetrico rispetto al centro, correlazione e convoluzione
producono lo stesso risultato.

== Filtro identità e traslazione

Un *filtro identità* non modifica l'immagine.

Il suo kernel contiene un valore $1$ nella posizione centrale e valori $0$
nelle altre posizioni.

#figure(
  image("images/filtro_occhio_lin.png", width: 55%),
  caption: [Esempi di filtri lineari.]
)

Un kernel non centrato può invece produrre uno spostamento dell'immagine.

È importante distinguere correlazione e convoluzione: nella convoluzione il
kernel viene ruotato di $180 degree$.

Per questo motivo, uno spostamento che intuitivamente sembrerebbe avvenire in
una certa direzione può apparire nella direzione opposta quando il kernel viene
applicato mediante convoluzione.

#figure(
  image("images/filtro_occhio_lin_2.png", width: 55%),
  caption: [Effetto della convoluzione con un kernel direzionale.]
)

== Filtro blur orizzontale

Consideriamo il kernel:

$ mat(
  1/3, 1/3, 1/3
) $

Il nuovo valore del pixel è la media dei tre pixel disposti orizzontalmente:

$ g(x,y) = 1/3 (f(x,y-1) + f(x,y) + f(x,y+1)) $

Il filtro riduce le differenze di intensità tra pixel adiacenti.

Di conseguenza:

- i dettagli fini vengono attenuati;
- i bordi vengono resi meno netti;
- le variazioni rapide vengono ridotte;
- l'immagine appare più sfocata.

#figure(
  image("images/filtro_occhio_lin_3.png", width: 60%),
  caption: [Esempio di applicazione di un filtro di sfocamento.]
)

Applicando il filtro più volte, l'effetto di sfocatura aumenta progressivamente.

== Filtri passa basso

Un filtro di smoothing è generalmente un *filtro passa basso*.

Dal punto di vista della frequenza, un'immagine può essere descritta attraverso
componenti a frequenza diversa:

- le basse frequenze descrivono variazioni lente dell'intensità;
- le alte frequenze descrivono variazioni rapide, come bordi e dettagli fini.

Un filtro passa basso attenua principalmente le alte frequenze e conserva
maggiormente le basse frequenze.

Il risultato è una riduzione dei dettagli fini e una maggiore sfocatura.

=== Effetto del filtro su un impulso

Consideriamo un impulso di intensità $8$ circondato da pixel di valore nullo.

Applicando un filtro passa basso orizzontale con coefficienti $1/3$:

$ g = 1/3 (0 + 8 + 0) = 8/3 approx 2.67 $

Il valore dell'impulso viene quindi ridotto.

Contemporaneamente, il contributo dell'impulso viene distribuito ai pixel
coinvolti dal filtro.

#figure(
  image("images/filtro_passabasso.png", width: 60%),
  caption: [Effetto di un filtro passa basso su un impulso di intensità.]
)

L'impulso viene quindi *spalmato* su una regione più ampia.

Questo comportamento riduce il contrasto locale e rende le variazioni
dell'immagine più graduali.

=== Effetto del filtro su un bordo

Consideriamo un bordo, cioè una transizione netta tra due regioni con
intensità differenti.

#figure(
  image("images/filtro_edge.png", width: 60%),
  caption: [Effetto di un filtro passa basso su un bordo.]
)

Lontano dal bordo, i pixel appartengono a regioni uniformi e vengono modificati
poco.

In prossimità del bordo, invece, il filtro combina valori appartenenti alle due
regioni.

La transizione netta viene quindi trasformata in una transizione più graduale.

Il filtro passa basso:

- riduce il contrasto locale;
- attenua i bordi;
- riduce i dettagli fini;
- rende l'immagine più sfocata.

In termini di segnale, uno *scalino* viene trasformato in una transizione più
graduale.

=== Effetto del filtro nelle diverse regioni dell'immagine

L'effetto di un filtro passa basso dipende dalla struttura locale dell'immagine.

Nelle aree uniformi, i pixel dell'intorno hanno valori simili. Il filtro tende
quindi a modificare poco l'immagine e può essere utile per ridurre il rumore.

Nelle aree caratterizzate da bordi o dettagli fini, i pixel dell'intorno
possono avere valori molto differenti. Il filtro media questi valori,
riducendo le variazioni locali.

Il risultato complessivo è:

- riduzione delle variazioni rapide;
- attenuazione delle alte frequenze;
- riduzione del rumore;
- perdita di alcuni dettagli;
- sfocatura dei bordi.

=== Rumore impulsivo e filtro mediano

Il filtro gaussiano o, più in generale, un filtro lineare di mediazione può
essere efficace contro il rumore ad alta frequenza, ma è meno adatto al rumore
impulsivo.

Un singolo valore anomalo può infatti influenzare fortemente la media e
distribuire il proprio contributo sui pixel vicini.

Per il rumore impulsivo è quindi spesso preferibile il *filtro mediano*.

Il filtro mediano sostituisce il valore del pixel centrale con la mediana dei
valori contenuti nell'intorno.

Ad esempio, dati i valori:

$ 2, 3, 4, 5, 100 $

la media è:

$ (2 + 3 + 4 + 5 + 100) / 5 = 22.8 $

mentre la mediana è:

$ 4 $

Il valore anomalo $100$ influenza fortemente la media, ma non modifica la
mediana.

Per questo motivo il filtro mediano è particolarmente robusto rispetto agli
outlier.

A differenza di un filtro lineare di mediazione, il filtro mediano non
distribuisce direttamente l'intensità di un impulso sui pixel vicini.

== Differenza tra smoothing e sharpening

Lo *smoothing* consiste nell'appianare le variazioni locali dell'immagine.

I suoi principali effetti sono:

- riduzione del rumore;
- attenuazione dei dettagli fini;
- attenuazione dei bordi;
- sfocatura.

Lo *sharpening*, al contrario, mira a enfatizzare bordi e dettagli.

I due processi hanno quindi obiettivi opposti:

$ "smoothing" -> "riduzione delle variazioni" $

$ "sharpening" -> "enfatizzazione delle variazioni" $

=== Costruzione di un filtro di nitidezza

Consideriamo un'immagine $I$ e una sua versione sfocata ottenuta mediante un
filtro passa basso $L$.

La componente ad alta frequenza può essere ottenuta come:

$ H = I - L $

Poiché il filtro passa basso conserva principalmente le basse frequenze,
la differenza mette in evidenza le variazioni rapide, come bordi e dettagli.

Per ottenere una versione più nitida dell'immagine possiamo sommare questa
componente all'immagine originale:

$ I_"sharp" = I + k H $

dove $k$ controlla l'intensità della nitidezza.

Sostituendo $H$:

$ I_"sharp" = I + k(I-L) $

Questo tipo di operazione è alla base di tecniche di sharpening come
l'*unsharp masking*.

#figure(
  image("images/differenza_filtri.png", width: 55%),
  caption: [Esempio di estrazione dei dettagli mediante differenza tra immagine originale e versione filtrata.]
)

Il risultato mette in evidenza:

- bordi;
- dettagli fini;
- variazioni rapide di intensità.

L'operazione complessiva costituisce un processo di *enhancement*, cioè di
miglioramento della percezione dei dettagli.

#figure(
  image("images/filtro_nitidezza.png", width: 55%),
  caption: [Esempio di applicazione di un filtro di nitidezza.]
)

=== Filtro di nitidezza e rumore

Uno sharpening troppo aggressivo può amplificare anche il rumore.

Questo accade perché il rumore contiene spesso componenti ad alta frequenza,
proprio quelle che il filtro di nitidezza tende a enfatizzare.

#figure(
  image("images/filtro_nitidezza_2.png", width: 60%),
  caption: [Esempio di sharpening eccessivamente aggressivo che amplifica il rumore.]
)

Di conseguenza, un filtro di nitidezza può produrre:

- maggiore evidenza dei dettagli;
- maggiore evidenza dei bordi;
- amplificazione del rumore;
- artefatti lungo i contorni;
- effetto di bordo eccessivamente marcato.

È quindi necessario scegliere con attenzione l'intensità dello sharpening.

== Smoothing

Effettuare uno *smoothing* significa appianare o levigare le variazioni
dell'immagine.

Lo smoothing può essere utile per:

- ridurre il rumore;
- eliminare piccole variazioni indesiderate;
- preparare l'immagine a successive elaborazioni.

Allo stesso tempo, può produrre un effetto di *blurring*, cioè di sfocatura.

Esiste quindi un compromesso fondamentale:

$ "riduzione del rumore" <-> "perdita di dettaglio" $

Uno smoothing troppo forte può infatti eliminare non solo il rumore, ma anche
informazioni utili dell'immagine.

=== Filtri di smoothing lineari

Un filtro di smoothing lineare può essere espresso come una media pesata:

$ g(x,y) =
  (sum_(s=-a)^a sum_(t=-b)^b w(s,t) f(x+s,y+t))
  /
  (sum_(s=-a)^a sum_(t=-b)^b w(s,t)) $

La normalizzazione mediante la somma dei pesi garantisce che una regione
uniforme rimanga invariata.

In particolare, se tutti i pixel dell'intorno hanno valore $c$:

$ g(x,y) =
  (c sum_s sum_t w(s,t))
  /
  (sum_s sum_t w(s,t))
  = c $

Quindi il filtro non introduce un bias globale sull'intensità delle regioni
uniformi.

Le maschere utilizzate per lo smoothing hanno generalmente dimensioni dispari
e non devono necessariamente essere quadrate.

=== Filtro di media e filtro gaussiano

Un filtro di *media semplice* utilizza una maschera in cui tutti i coefficienti
sono uguali.

Ad esempio, per una maschera $3 times 3$:

$ 
 1/9 dot mat(
  1, 1, 1;
  1, 1, 1;
  1, 1, 1
)  
 =
  mat(
  1/9, 1/9, 1/9;
  1/9, 1/9, 1/9;
  1/9, 1/9, 1/9
) $

Tutti i pixel dell'intorno hanno quindi lo stesso peso.

Un *filtro gaussiano*, invece, assegna pesi differenti ai pixel dell'intorno:
i coefficienti sono maggiori vicino al centro della maschera e diminuiscono
progressivamente allontanandosi dal centro.

Un esempio di maschera gaussiana $3 times 3$ è:

$ 1/16 mat(
  1, 2, 1;
  2, 4, 2;
  1, 2, 1
) $

In questo caso:

- il pixel centrale ha il peso maggiore;
- i pixel immediatamente vicini hanno un peso intermedio;
- i pixel agli angoli hanno un peso minore.

La somma dei coefficienti è pari a $1$, quindi il filtro è normalizzato.

La differenza fondamentale è quindi:

$ "media semplice" -> "tutti i pixel hanno lo stesso peso" $

$ "filtro gaussiano" -> "i pixel vicini al centro hanno peso maggiore" $

Il filtro gaussiano tende quindi a dare maggiore importanza ai pixel vicini al
pixel centrale e produce uno smoothing più graduale rispetto al filtro di media
semplice.

Prendiamo un'immagine con del rumore gaussiano:
#figure(
  image("images/casa_rumore.png", width: 80%),
  caption: [Esempio di immagine degradata da rumore gaussiano.]
)

quale dimensione del filtro scegliamo tra efficacia e complessità computazionale? Un filtro 3 x 3 oppure 5 x 5?

Dobbiamo considerare quello che applica il minore MSE oppure PSNR e considerare inoltre la complessità computazionale. In generale, un filtro più grande può ridurre meglio il rumore, ma aumenta anche il costo computazionale e può introdurre più sfocatura.

=== Smoothing gaussiano