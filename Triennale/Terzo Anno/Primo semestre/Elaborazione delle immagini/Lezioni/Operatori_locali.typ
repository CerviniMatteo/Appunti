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

=== Perché ridurre il rumore?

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

=== Restauro di immagini degradate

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
  image("images/texture_masking.png", width: 60%),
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
  image("images/pesi_maschere.png", width: 45%),
  caption: [Esempi di maschere di filtraggio con pesi differenti.]
)

Nei filtri di smoothing è comune utilizzare maschere normalizzate, cioè con
somma dei coefficienti pari a $1$:

$ sum_s sum_t w(s,t) = 1 $

In questo modo, se tutti i pixel dell'intorno hanno valore costante $c$:

$ g(x,y) = c sum_s sum_t w(s,t) = c $

quindi una regione uniformemente grigia rimane invariata.

#figure(
  image("images/filtraggio.png", width: 60%),
  caption: [Esempio di applicazione di un filtro spaziale.]
)

=== Maschera e kernel

La *maschera* è una matrice di coefficienti che stabilisce quali pixel
dell'intorno partecipano al calcolo e con quale peso.

Il termine *kernel* viene comunemente utilizzato per indicare questa matrice
quando viene impiegata in un'operazione di filtraggio.

Ad esempio, consideriamo il kernel:

#figure(
  image("images/kernel_f.png", width: 45%),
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

=== Dimensione delle maschere

Le maschere utilizzate nei filtri spaziali hanno generalmente dimensioni
dispari, ad esempio:

$ 3 times 3, 5 times 5, 7 times 7 $

In questo modo è possibile definire un pixel centrale attorno al quale
costruire l'intorno.

La maschera non deve però essere necessariamente quadrata: sono possibili anche
maschere come $1 times 3$, $3 times 1$, $3 times 5$, ecc.

=== Buffer di appoggio

Durante il filtraggio è necessario utilizzare un *buffer di appoggio*.

Non bisogna infatti modificare direttamente l'immagine originale mentre si
calcolano i nuovi valori.

Se lo facessimo, i pixel successivi utilizzerebbero nell'intorno alcuni valori
già modificati, producendo effetti di trascinamento e rendendo il risultato
dipendente dall'ordine di elaborazione.

È quindi preferibile leggere dall'immagine originale e scrivere i risultati in
una nuova immagine.

=== Gestione dei contorni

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
  image("images/casa_rumore.png", width: 70%),
  caption: [Esempio di immagine degradata da rumore gaussiano.]
)

quale dimensione del filtro scegliamo tra efficacia e complessità computazionale? Un filtro 3 x 3 oppure 5 x 5?

Dobbiamo considerare quello che applica il minore MSE oppure PSNR e considerare inoltre la complessità computazionale. In generale, un filtro più grande può ridurre meglio il rumore, ma aumenta anche il costo computazionale e può introdurre più sfocatura.

=== Smoothing gaussiano
Una gaussiana bidimensionale è ottenibile come prodotto di due gaussiane 1D orientate secondo gli assi. 

G(x, y) è caratterizzata da simmetria circolare rispetto all’origine (in
coordinate polari: x2 +y2 =r2 ) e segue la segeunte equazione:
$  G(x, y) = G(x) G(y) = 1/(2 π sigma^2) e^(- (x^2 + y^2) / (2 sigma^2))  $

Il comportamento del filtro gaussiano è determinato dal valore del parametro $sigma$:
quanto più $sigma$ è elevato tanto maggiore è l’effetto di smoothing. All’aumentare di $sigma$ diminuiscono i pesi dei pixel più vicini all’origine vicini ed aumentano quelli dei pixel più lontani:
#figure(
  image("images/gaussiana_dis.png", width: 45%),
  caption: [Esempio di maschera discreta rappresentata su un grafico 3D. I pesi dei pixel più vicini all’origine sono maggiori rispetto a quelli più lontani. La somma dei pesi è normalizzata a 1.]
)

Una gaussiana bidimensionale con media (0,0) e $sigma$ =1.
 Il kernel contiene valori (pesi) che approssimano il comportamento di una Gaussiana bidimensionale.

In realtà il kernel sarà un’approssimazione di una Gaussiana troncata.

Se vogliamo che il nostro kernel approssimi al meglio una Gaussiana deve contenerla quasi
interamente.

Esiste quindi una relazione tra la $sigma$ della Gaussiana e l’ampiezza W del kernel:

$
  #grid(
    columns: (auto, 4em, auto),
    align: (right + horizon, center + horizon, left + horizon),
    row-gutter: 1.2em,
    
    // Colonna di sinistra
    $
      |x| <= sigma &=> 0.68 \
       |x| <= 2 sigma &=> 0.95 \
      |x| <= 3 sigma &=> 0.99
    $,
    
    "", // Spazio centrale
    
    // Colonna di destra
    $
      sigma = 1 &=> 7 x 7 \
      sigma = 1.5 &=> 11 x 11 \
      sigma = 2 &=> 13 x 13 \
      sigma = 3 &=> 19 x 19
    $
  )
$

L'immagine è una tipica maschera gaussiana con dimensione del kernel crescente al crescere di $sigma$:
#figure(
  image("images/gaussian_square_filter.png", width: 60%),
  caption: [Maschera gaussiana con dimensione del kernel crescente al crescere di $sigma$..]
)
Tipicamente al fine di ridurre il tempo di calcolo si preferisce eseguire la convoluzione con un kernel a coefficienti interi. Un kernel intero può essere ottenuto da un kernel a coefficienti reali dividendo per il coefficiente reale più piccolo (che quindi viene reso
pari ad 1), arrotondando il risultato e dividendo poi per la somma dei coefficienti
ottenuti dopo l’arrotondamento. (formulazione approssimata):
#figure(
  image("images/somma_gaussiana.png", width: 45%),
  caption: [Esempio di maschera media e maschera gaussiana normalizzata. La somma dei pesi della maschera gaussiana è pari a 1, garantendo che una regione uniformemente grigia rimanga invariata.]
)

Aumentanto $sigma$, il kernel diventa più grande e i pesi dei pixel più lontani dall’origine aumentano, migliorando l'effetto di smoothing:

#figure(
  image("images/smoothing.png", width: 70%),
  caption: [Esempio di applicazione di un filtro gaussiano con $sigma$ crescente. L'effetto di smoothing aumenta al crescere di $sigma$.]
)

L’implementazione del filtro gaussiano può richiedere la convoluzione con un kernel di dimensioni notevoli (già con $sigma$ = 2 il kernel e’ 13x13). 

La proprietà di *separabilità* del filtro gaussiano consente di effettuare la convoluzione 2D eseguendo una convoluzione 1D nella direzione x (o y) seguita da una convoluzione 1D nella direzione y (o x).

$ G(x,y) = g_F(x)  g_F(y) $

fruttando la proprietà di separabilità del filtro gaussiano il numero di operazioni
elementari prodotto + somma) per pixel passa da (2k + 1)2
a 2(2k + 1):
- $sigma = 1$: $49 -> 14$ ($3.5 : 1$)
- $sigma = 2$: $169 -> 26$ ($6.5 : 1$)
- $sigma = 3$: $361 -> 38$ ($9.5 : 1$)

=== Smoothing in immagini con rumore

La riduzione dell’evidenza dei dettagli presenti nell’immagine è una operazione che
riduce le componenti di alta frequenza spaziale presenti nell’immagine, e pertanto
queste operazioni sono dei filtraggi passa-basso. Nell’esempio il rumore gaussiano è
ridotto, ma l’immagine è sfuocata.:
#figure(
  image("images/smoothing_lena_r.png", width: 45%),
  caption: [Esempio di applicazione di un filtro gaussiano su un'immagine con rumore.]
)

Invece il rumore "sale e pepe" uniformemente distribuito non e’ eliminato, ma SPALMATO sui pixel vicini
#figure(
  image("images/smoothing_lena_sp.png", width: 45%),
  caption: [Esempio di applicazione di un filtro gaussiano su un'immagine con rumore sale e pepe.]
)

I filtri di smoothing sono usati per il blurring dell’immagine e per la riduzione del rumore.

I filtri si smoothing realizzano un’operazione di media mobile, in quanto sostituiscono a
ciascun pixel la media dei valori nell’intorno, quindi un valore di grigio non  necessariamente presente nell’immagine iniziale.

I filtri di smoothing sono usati per il blurring dell’immagine e per la riduzione del rumore L’operazione di blurring è normalmente utilizzata in fase di preelaborazione, allo scopo di eliminare piccoli dettagli.

Se abbiamo un immagine foto acquisita da hubble, non rumorosa, che presenta corpi celesti grandi e corpi celesti piccoli:
#figure(
  image("images/hubble.png", width: 50%),
  caption: [Esempio di immagine acquisita dal telescopio Hubble. L'immagine contiene sia corpi celesti grandi che piccoli.]
)

come studio un filtro che possa eliminare i corpi celesti piccoli e mantenere quelli grandi? 
In questo caso, un filtro di smoothing con dimensione dell’intorno maggiore rispetto ai corpi celesti piccoli può essere efficace. L’effetto di smoothing sarà più marcato per i dettagli più piccoli, mentre i dettagli più grandi saranno meno influenzati.

Tuttavia un filtro del genere 15x15 può essere computazionalmente costoso e introduce troppo sfuocamento, non riesco più a distinguere i dettagli più grandi.

Una valida soluzion e continuare la pipepline, applicando binarizzazione all'immagine filtrata, questo funziona, ma mettendo tutto a 0 oppure 1, non riesco a distinguere i dettagli della galassia sullo sfondo, però i corpi celesti grandi vengono mantenuti e sono ben visibili.

L’effetto di smoothing e’ tanto più accentuato quanto più grande è la dimensione
dell’intorno.
#figure(
  image("images/smoothing_variare_intorno.png", width: 60%),
  caption: [Esempio di applicazione di un filtro gaussiano con dimensione dell'intorno crescente. L'effetto di smoothing aumenta al crescere della dimensione dell'intorno.]
)

=== Smoothing e distribuzione spaziale dei pixel

Gli istogrammi di queste due immagini:

#figure(
  image("images/scacchi.png", width: 35%),
  caption: [Esempio di immagine con pattern a scacchi e una con pattern a bande dove la distribuzione dei dei colori bianco e grigio è la stessa, quindi gli istogrammi sono identici.]
)

sono inizialmente identici, poiché contengono la stessa quantità di pixel bianchi e grigi, anche se questi sono distribuiti spazialmente in modo diverso.

Dopo aver applicato un filtro di *blur*, invece, gli istogrammi diventano diversi, perché il filtro modifica i valori dei pixel in base a quelli presenti nel loro intorno.

- Nell'immagine a sinistra, le due regioni sono uniformi e molto estese. Il blur modifica significativamente i pixel solo in prossimità del confine tra le due regioni, creando valori di grigio intermedi. La maggior parte dei pixel rimane invece vicina ai valori originali. L'istogramma presenterà quindi ancora due picchi corrispondenti al grigio chiaro e al nero, con una piccola quantità di valori intermedi.

- Nell'immagine a destra, ogni pixel è circondato da pixel di intensità diversa. Il blur combina quindi frequentemente valori chiari e scuri, producendo molti valori di grigio intermedi. L'istogramma sarà quindi maggiormente concentrato attorno al valore medio, mentre i picchi corrispondenti al nero e al grigio chiaro diminuiranno.

I due istogrammi risultano quindi diversi perché il filtro di blur non dipende solo dalla quantità di pixel con una determinata intensità, ma anche dalla loro *distribuzione spaziale* nell'immagine.

L'immgine sotto mostra un diagramma di funzionamento di un filtro gaussiano di smoothing applicato iterativamente. 
#figure(
  image("images/smoothin_it.png", width: 50%),
  caption: [Esempio di applicazione iterativa di un filtro gaussiano di smoothing.]
)

Cosa succede ad ampliare la dimensione della maschera di smoothing :
#figure(
  image("images/smoothing_maschera.png", width: 30%),
  caption: [Esempio di applicazione di maschere di smoothing di diverse dimensioni.]
)

Per le prime quattro dimensioni della maschera, l'effetto di smoothing non è sufficiente a eliminare i dettagli più piccoli, mentre per le ultime due dimensioni l'effetto di smoothing è tale da eliminare anche i dettagli più grandi.

Nella quinta immagine iniziamo a perdere alcuni dettagli più grandi. Il triangolo formato da pallini colorati vede i pallini più chiari fondersi leggermente con lo sfondo, mentre i rettangoli contenenti rumore scompaiono quasi del tutto. Gli oggetti piccoli ma di colore più scuro rimangono invece visibili, anche se iniziano a subire maggiormente l'effetto del blur.

Le bande nere verticali, inizialmente nere, diventano progressivamente più grigie, avvicinandosi al valore medio dello sfondo.

Nella sesta immagine, l'effetto di smoothing è ancora maggiore e ingloba quasi completamente nello sfondo i dettagli più piccoli precedentemente discussi. Le forme nere non sono più chiaramente distinguibili perché subiscono un forte effetto di blur.

La cosa più importante da notare è l'effetto sulle bande nere verticali: inizialmente erano bande nere larghe e distanziate, ben distinguibili dallo sfondo; aumentando la dimensione della maschera diventano progressivamente più grigie e, nell'ultima immagine, il pattern cambia completamente. Si osservano infatti bande larghe del colore dello sfondo, separate da bande molto più sottili di colore nero.

Questo comportamento è legato alla perdita delle *alte frequenze spaziali*: aumentando la dimensione della maschera, il filtro di smoothing attenua sempre maggiormente le variazioni rapide dell'immagine, facendo perdere i dettagli fini e modificando l'aspetto del pattern delle bande.

=== Considerazioni finali sullo smoothing

Vantaggi:
- Efficace sul rumore di tipo gaussiano
- Facile da implementare ed ottimizzare (è lineare)
Svantaggi:
- Si alterano anche i contorni
- Diffonde il rumore sale e pepe
La sfuocatura può essere un vantaggio (elimina i dettagli) o uno svantaggio (sfuoca i
contorni degli oggetti significativi) a seconda della applicazione.

Aumentando la dimensione della finestra aumenta lo sfuocatura della immagine, ma
non necessariamente si elimina il rumore impulsivo (salt-and-pepper)

== Filtro mediano

L'idea è forzare i pixel ad assumere un valore uguale a quello di uno dei pixel circostanti, eliminando così eventuali picchi isolati di intensità:

- Il valore del pixel di uscita è dato dal valore mediano dei pixel dell’immagine di ingresso in un intorno desiderato (si ricorda che Il mediano M di un insieme di valori è tale che metà dei valori sono minori di e metà dei valori sono maggiori di M).
- Il filtro mediano forza i pixel ad assumere un valore uguale a quello di uno dei pixel circostanti (nessuno valore nuovo è introdotto).
- Elimina molto bene gli eventuali pixel isolati che solitamente orrispondono al rumore di tipo impulsivo
- La media quindi rappresenta bene un campione statistico, se non ci sono outliers
- Nel nostro caso il filtro mediano è più efficace del filtro di smoothing per eliminare il rumore impulsivo, ma meno efficace per il rumore gaussiano. 

In presenza di rumore salt and pepper, il filtro mediano è più efficace del filtro di smoothing:
#figure(
  image("images/lena_mediano.png", width: 60%),
  caption: [Esempio di applicazione del filtro mediano a lena con rumore salt and pepper.]
)

se invece applicato a un'immagine con rumore gaussiano, il filtro mediano non è efficace come il filtro di smoothing:


#figure(
  image("images/lena_gauss.png", width: 55%),
  caption: [Esempio di applicazione del filtro mediano a lena con rumore gaussiano.]
)

#figure(
  image("images/filtro_mediano.png", width: 80%),
  caption: [Digramma di funzionamento del filtro mediano.]
)
 

Il filtro mediano è un filtro non lineare:

$ "MED"{f(i) + g(i)} != "MED"{f(i)} + "MED"{g(i)} $

quindi non può essere implementato come una convoluzione. Tuttavia, può essere implementato in modo efficiente utilizzando algoritmi di ordinamento ottimizzati per piccole finestre.

Il filtro mediano è commutativo rispetto a una costante moltiplicativa:

$ "MED"{a dot f(i)} = a dot "MED"{f(i)} $

=== Applicazione iterativa del filtro mediano

Preniamo un immagine ottenuta tramite x-ray di un circuito stampato, con rumore salt and pepper, al quale applichiamo due filtri, uno di smoothing e uno mediano, entrambi con intorno 3x3:
#figure(
  image("images/x-rayt.png", width: 80%),
  caption: [Esempio di immagine x-ray di un circuito stampato con rumore salt and pepper.]
)

e osserviamo come l'effetto del filtro mediano sia quasi perfettamente efficace nel rimuovere il rumore impulsivo, mentre il filtro di smoothing non riesce a eliminare completamente i pixel anomali, lasciando residui di rumore nell'immagine filtrata.

Ora l'applicazione iterativa del filtro mediano può essere utile per rimuovere ulteriormente il rumore residuo, ma il miglioramento è mediamente poco significativo:
#figure(
  image("images/x-ray_iter.png", width: 60%),
  caption: [Esempio di applicazione iterativa del filtro mediano su un'immagine x-ray di un circuito stampato con rumore salt and pepper.]
)

Tuttavia quando un certo dettaglio piccolo viene mantenuto e quando viene assimilato al rumore?

Dipende dalla dimensione dell'intorno, dalla distribuzione dei pixel circostanti, dalla dimensione del dettaglio rispetto alla dimensione del rumore. Se il dettaglio piccolo è circondato da pixel con valori simili, il filtro mediano tenderà a preservarlo. Se invece il dettaglio è isolato o circondato da pixel con valori molto diversi, il filtro mediano potrebbe considerarlo come rumore e sostituirlo con un valore mediano, eliminandolo dall'immagine.

In alcuni casi certi spot dovuti al rumore non vengono eliminati anche con l’applicazione
iterativa del filtro mediano:

#figure(
  image("images/med_iter.png", width: 40%),
  caption: [Esempio di applicazione iterativa del filtro mediano su un'immagine con rumore salt and pepper. Alcuni dettagli piccoli non vengono eliminati anche dopo più iterazioni del filtro mediano.]
)


 perché il dettaglio è troppo grande rispetto alla dimensione dell’intorno e quindi non viene considerato come rumore. In questi casi, per rimuovere il rumore residuo, può essere necessario aumentare la dimensione dell’intorno del filtro mediano, ma questo potrebbe anche portare a una maggiore perdita di dettagli fini nell'immagine.

=== Filtro media vs filtro mediano
Il filtro media tende a uniformare i valori dei pixel nell'intorno, riducendo le variazioni locali. Il filtro mediano, invece, sostituisce il valore del pixel centrale con il valore mediano dei pixel presenti nell'intorno, preservando meglio i dettagli e i bordi.

Nell'immagine sottostante analizziamo due casi:

- *Segnale impulsivo*: abbiamo un impulso centrato nell'origine, di intensità $i$.

  - Il filtro media tende ad abbassare l'intensità dell'impulso, distribuendone il contributo anche sui pixel vicini.

  Ne consegue un effetto si *sfuocatura*.
  - Nel filtro mediano, invece, i valori della finestra vengono ordinati. Poiché l'impulso $i$ è l'unico valore diverso da zero e tutti gli altri valori sono nulli, l'impulso rappresenta il valore massimo della finestra. La mediana sarà quindi $0$.

  Ne consegue che il filtro mediano *annulla l'impulso*.

- *Bordo*: abbiamo un segnale formato da due regioni con valori differenti.

  - Il filtro media tende a ridurre il contrasto del bordo, portando i pixel vicini ad assumere valori intermedi tra quelli delle due regioni. Si ottiene quindi un segnale a multi-gradino più uniforme e con transizioni più graduali.
  - Il filtro mediano, invece, tende a sostituire il valore del pixel centrale con uno dei valori già presenti nell'intorno. Per questo motivo non introduce nuovi valori intermedi e preserva meglio il contrasto e la posizione del bordo.

  Il *filtro mediano* tende a mentenere i vordi.

#figure(
  image("images/media_vs_mediana.png", width: 60%),
  caption: [Esempio di confronto tra filtro media e filtro mediano.]
)

Il filtro mediano, su una sequenza di k punti lascia immutata una sequenza
monotona della durata di:

$ m = (K+1)/2 "punti" $

Nell’esempio K = 3:
#figure(
  image("images/media_vs_mediana_2.png", width: 60%),
  caption: [Esempio di confronto tra filtro media e filtro mediano.]
)

Analizziamo ancora l'immagine di lena con del rumore salt and pepper, confrontando l'effetto del filtro mediano con quello del filtro di media:

#figure(
  image("images/lena_sp_m_m.png", width: 70%),
  caption: [Confronto tra rumore salt and pepper e filtraggio con filtro media e filtro mediano.]
)

Il filtro media riduce leggermente il rumore, ma introduce sfuocatura e non elimina completamente i pixel anomali. Il filtro mediano, invece, rimuove efficacemente il rumore impulsivo senza introdurre sfocatura significativa e guadagna dettagli.

Invece se applichiamo del rumore gaussiano all'immagine di lena e confrontiamo l'effetto del filtro mediano con quello del filtro di media:
#figure(
  image("images/lena_g_m_m.png", width: 70%),
  caption: [Confronto tra rumore gaussiano e filtraggio con filtro media e filtro mediano.]
) 

Entrambi i filtri rimuovono il rumore, ma il filtro media perde qualità sui dettagli, mentre il filtro mediano li preserva. In quanto il filtro mediano preserva bene i bordi, quindi i cambiamenti rapidi di intensità, è più efficace nel rimuovere il rumore impulsivo senza introdurre sfocatura significativa.

Tuttavia perde efficacia nel rimuovere il rumore gaussiano, se troppo intenso, mentre il filtro media può essere più efficace in questo caso.
=== Funzionamento del filtro mediano

Il filtro mediano sostituisce il valore del pixel centrale con la mediana dei valori presenti nell'intorno.

Per fare in modo che il filtro mediano elimini un rumore impulsivo doppio, triplo e così via, è necessario che la dimensione della regione occupata dal rumore soddisfi:

$ I_R <= (dim(K) / 2) - 1 $

dove $I_R$ rappresenta la dimensione del rumore e $dim(K)$ la dimensione della maschera.

Se uno spot bianco non viene eliminato dalla maschera, mentre il rumore impulsivo viene eliminato, significa che lo spot è sufficientemente grande da essere considerato dal filtro come parte del segnale anziché come rumore.

Questo accade perché, dopo aver ordinato i valori presenti nella maschera, il rumore impulsivo occupa generalmente una posizione agli estremi dell'array ordinato, mentre un dettaglio sufficientemente esteso occupa una parte significativa delle posizioni centrali.

Di conseguenza, il rumore impulsivo viene considerato un *outlier* e viene eliminato dalla mediana, mentre il dettaglio viene considerato parte del segnale e viene quindi preservato.

In conclusione:
+ Il filtro mediano è decisamente superiore al filtraggio lineare nell’eliminazione del rumore impulsivo;
+ E’ oneroso computazionalmente (non è lineare).
+ Sfuoca molto meno i contorni del filtraggio lineare
+ Se il rumore impulsivo è molto pronunciato perde efficacia, e’ da valutare l’applicazione di un filtraggio adattativo.
+ Se il rumore gaussiano è molto pronunciato perde efficacia, è da preferirsi il filtraggio lineare

== Filtro di rango

I Filtri di rango sono filtri non lineari, il più famoso è il mediano:
- min-filter: ogni valore di grigio viene sostituito dal minimo entro la finestra dell’operatore:
   - I dettagli chiari vengono cancellati
   - Le zone scure si espandono.
   
  $ hat(f)(x,y) = min_( (s,t) in S_(x,y) ) {g(s,t)} $
- max filter: ogni valore di grigio viene sostituito dal massimo entro la finestra dell’operatore:
   - I dettagli scuri vengono cancellati.
   - Le zone chiare si espandono.   

  $ hat(f)(x,y) = max_( (s,t) in S_(x,y) ) {g(s,t)} $
- Si applicano i maniera sequenziale per ridurre il rumore peper oppure il rumore salt:
    + MAX e poi MIN per il rumore di tipo pepper.
    + MIN e poi MAX per il rumore di tipo salt

#figure(
  image("images/filtro_s_p.png", width: 80%),
  caption: [Confronto tra rumore peper e rumore salt e i relativi filtraggi.]
) 

== Geometric mean, Mid-point e Alpha Trimmed mean filter
- *Filtro di Media Geometrica*: operatore di filtraggio spaziale non lineare definito come la radice $m n$-esima del prodotto dei livelli di grigio dei pixel all'interno della finestra $S_(x y)$:

$ hat(f)(x, y) = [ product_((s, t) in S_(x y)) g(s, t) ]^(1 / (m n)) $

Preserva i dettagli meglio della media aritmetica ed è efficace sul rumore gaussiano, ma viene azzerato dalla presenza di rumore impulsivo nero (valori pari a 0).

- *Mid-point filter*: ogni valore di grigio viene sostituito dalla media del massimo e del minimo entro la finestra dell'operatore.

$ hat(f)(x, y) = 1/2 [ max_{(s, t) in S_(x y)} {g(s, t)} + min_{(s, t) in S_(x y)} {g(s, t)} ] $

- *Alpha Trimmed mean filter*: ordinati i valori dei pixel entro la finestra dell'operatore, non vengono considerati i $d/2$ valori più bassi e i $d/2$ valori più alti.

 Dei rimanenti $(m x n - d)$ pixel viene calcolato il valore medio.

$ hat(f)(x, y) = 1 / (m n - d) sum_{(s, t) in S_(x y)} g_r (s, t) $

  Utile quando abbiamo diversi tipi di rumore (e.g. gaussiano ed impulsivo) contemporaneamente.

  Nell'immagine sotto è stata presa un'immagine x-ray di un circuito stampato, a cui è stato aggiunto del rumore  uniforme additivo(a) e e poi gli è stata aggiunto del rumore ulteiorei di tipoe salt and pepepr(b).

  Le altre 4 immagini mostrano l'effetto di diversi filtri applicati all'immagine con rumore combinato(b).

  L'immagine (c) mostra l'effetto del filtro media aritetica, mentre l'immagine (d) mostra l'effetto del filtro media geometrico e l'immagine e(e) un filtro mediana tutti 5x5. Invece l'immagine (f) mostra l'effetto del filtro alfa-trimmed mean con d=5.
  #figure(
    grid(
      columns: 1,
      rows: (auto, auto, auto), 
      row-gutter: -0.5em,       
      align: center,          
    image("images/x-ray_1.png", width: 60%),
    image("images/x-ray_2.png", width: 57%),
    image("images/x-ray_3.png", width: 59%),
  )
)

Osserviamo, come già precedentemente osservato, che il filtro mediano è più efficace del filtro di smoothing nel rimuovere il rumore impulsivo, mentre il filtro alfa-trimmed mean con il parametro d=5 è praticamente uguale al filtro mediano, ma con un costo computazionale maggiore.

== Filto locale adattativo
Il filtraggio puo’ essere reso adattativo rispetto alle caratteristiche statistiche locali dell’immagine, ovvero rispetto alla regione definita dal maschera del filtro.

Ha migliori performance ma una maggiore complessità di definizione.

Un semplice filtro adattivo per la riduzione del rumore si può ottenere a partire dalla conoscenza di media e varianza dell’immagine 
$ g(x, y) $

all’interno della regione rettangolare 

$ m_L quad "e" quad sigma^2_L $
e della varianza del rumore additivo 

$ sigma_eta $

 che va stimata.

*Caratteristiche*: Un filtro adattivo ha un effetto decisamente migliore rispetto ai filtri di media aritmetica e geometrica, in quanto, nonostante l'ampiezza della maschera, mantiene un livello di dettaglio accettabile. #text(fill: red)[È computazionalmente pesante.]

Intuitivamente:
 + Se $ sigma^2_eta = 0$: il filtro deve restituire l'immagine originale, poiché non c'è rumore da rimuovere.
 + Se $ sigma^2_L > sigma^2_eta$: il filtro deve restituire un valore prossimo a g(x, y), poiché la varianza locale è maggiore di quella del rumore. Siamo in prossimità di una zona ad alto contrasto, con bordi che devono essere preservati.
 + Se $ sigma^2_L = sigma^2_eta$: il filtro deve restituire la media dei valori presenti nella regione, dato che si tratta probabilmente di una zona in cui il rumore deve essere ridotto.

Un possibile filtro è:

$ hat(f)(x, y) = g(x, y) -  sigma^2_eta / sigma^2_L [ g(x, y) - m_L ] $

Vi e’ l’assunzione implicita che la varianza della sotto-immagine sia maggiore della varianza dell’immagine corrotta dal rumore: 

$ sigma^2_L > sigma^2_eta $

Se questa assunzione non e’ valida che cosa puo’ succedere? Che cosa possiamo fare perche’ non accada o per correggere il risultato?

- Se $sigma^2_eta > sigma^2_L$ allora il filtro puo’ produrre valori negativi, che non hanno senso per un’immagine, causata dalla luminosità media della regione:
  + Testo la condizione prima di applicarlo. 

    Se $sigma_eta^2 > sigma_L^2$ allora pongo il rapporto a 1. 
    
    #text(fill: red)[Il filtro diventa NON LINEARE.]

  + Applico il filtro, e correggo a posteriori i valori negativi. \
    #text(fill: red)[Clipping o scaling comprimono il range dinamico.]

- Se $sigma^2_L = 0$ 
  + Lo considero un caso particolare del precedente...:
   
    Testo la condizione prima di applicarlo. 
     
    Se $sigma_eta^2 > sigma_L^2$ allora pongo il rapporto a 1.
    
     #text(fill: red)[Il filtro diventa NON LINEARE.]

  + Lo considero e lo tratto come caso particolare. 
  
  #text(fill: red)[Il filtro diventa NON LINEARE.]

  + Aggiungo un valore molto piccolo al denominatore per prevenire la divisione per zero.

- Se non stimo $sigma^2_eta$ correttamte?:
 + Sottostimo: l’algoritmo adattivo restituisce una immagine molto simile a quella iniziale, poiché le correzioni risultano più piccole di quanto dovrebbero
 + Sovrastimo: l’effetto è quello di un più frequente clipping del rapporto delle varianze a 1, e di conseguenza di un più frequente effetto di media
== Filtro mediano adattativo

*Caratteristiche*: A differenza del normale filtro mediano, il filtro mediano adattativo è in grado di trattare rumore impulsivo molto più diffuso o con un'ampiezza di impulso considerevole, limitando al minimo la perdita di dettaglio. #text(fill: red)[Computazionalmente è oneroso?]

Definiti i seguenti parametri:

- $S_(x y) =$ Finestra
- $Z_"min" =$ Valore minimo di livello di grigio in $S_(x y)$
- $Z_"max" =$ Valore massimo di livello di grigio in $S_(x y)$
- $Z_"med" =$ Valore di livello di grigio mediano in $S_(x y)$
- $Z_(x y) =$ Livello di grigio alle coordinate $(x,y)$
- $S_"max" =$ Valore massimo di ampiezza per $S_(x y)$

Il filtro mediano adattativo lavora con un algoritmo su due livelli:


*LIVELLO A:*

$ A_1 = Z_"med" - Z_"min" $ 
$ A_2 = Z_"med" - Z_"max" $

Se $A_1 > 0$ e $A_2 < 0$ vai al LIVELLO B \
Altrimenti incrementa la grandezza di $S_(x y)$ \
Se la grandezza di $S_(x y) <= S_"max"$ ripeti LIVELLO A \
Altrimenti assegna al pixel centrale il valore $Z_(x y)$

*LIVELLO B:*

$ B_1 = Z_(x y) - Z_"min" $ 
$ B_2 = Z_(x y) - Z_"max" $
  
Se

$ B_1 > 0 " e " B_2 < 0 $ 

assegna al pixel centrale il valore $Z_(x y) $
Altrimenti assegna al pixel centrale il valore $Z_"med"$



== Filtri di jitter

Il filtro "jitter" per ogni posizione dell'immagine, seleziona una variabile spaziale kernel del filtro (di dimensione $2r + 1$) contenente un singolo, casuale impulso di posto:

$ H_(u, v) = mat(
  0, 0, 0, 1, 0;
  0, 0, 0, 0, 0;
  0, 0, 0, 0, 0;
  0, 0, 0, 0, 0;
  0, 0, 0, 0, 0;
) $

#figure(
  image("images/jitter.png", width: 80%),
  caption: [Applicazione del filtro jitter su un'immagine con r crescente]
) 

== Filtri con maschera rotante

Un filtro con maschera rotante è un filtro lineare che utilizza una maschera (kernel) che può essere ruotata per adattarsi alla direzione dei dettagli presenti nell'immagine. Questo tipo di filtro è particolarmente utile per preservare i bordi e le strutture orientate in specifiche direzioni, riducendo al contempo il rumore:
+ Si calcola la varianza di 9 sotto-finestre entro la finestra 5x5
+ L’output è la media dei pixel della sotto-finestra con varianza minore 


#figure(
  image("images/filtro_rotante.png", width: 70%),
  caption: [Ruotazione della maschera del filtro con maschera rotante]
) 


#figure(
  image("images/filtri_donna.png", width: 40%),
  caption: [Applicazione di filtri diversi su un immagine di una donna ]
) 

== Recap 

#figure(
  image("images/filtri_recap.png", width: 50%),
  caption: [Diagramma delle relazioni tra i diversi filtri discussi]
)

*Obiettivo*: ridurre il rumore preservando i dettagli- scelta del filtro in base al tipo di rumore:

#figure(
  image("images/filtri_recap_2.png", width: 85%),
)  

#figure(
  image("images/filtri_recap_3.png", width: 70%),
  caption: [Tabelle riassuntive dei filtri e delle loro caratteristiche principali, con indicazioni sul tipo di rumore per cui sono più efficaci.]
)

Se applico un filtro di smoothing e uno mediano su una immagine:

#figure(
  image("images/ragazza_filtri.png", width: 40%),
  caption: [Confronto tra l'applicazione di un filtro di smoothing e un filtro mediano su un'immagine.]
)  

il filtro gaussiano smussa i bordi, perdendo dettagli, mentre il filtro mediano preserva i bordi e rimuove il rumore impulsivo senza introdurre sfocatura significativa, se quindi faccio una immagine differenza tra orignale e filtrata con la mediana, ottengo un immagine con solo i bordi:

#figure(
  image("images/ragazza_bordi.png", width: 30%),
  caption: [Immagine differenza tra l'immagine originale e quella filtrata con il filtro mediano, evidenziando i bordi.]
)  

Suggerimenti operativi:
- Aumentare la dimensione del kernel → maggiore smoothing, minori deƩagli.
- Usare kernel interi normalizzati per ridurre il costo computazionale.
- Preferire implementazioni separabili per kernel grandi ($sigma$ ≥ 1.5).
- Verificare sempre il risultato visivo e il PSNR rispetto all’originale.