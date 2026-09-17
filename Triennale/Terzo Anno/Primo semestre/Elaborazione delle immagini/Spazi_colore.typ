= Spazi Colore
Lo scopo di un modello del colore è di consentirne la rappresentazione con modalità standardizzate, che fanno normalmente riferimento ad un sistema di coordinate 3-D, o meglio ad un suo sotto-spazio, nel quale ogni colore è rappresentato da un punto.

I modelli del colore più utilizzati in image processing sono orientati o all’hardware (RGB, CMY), alla trasmissione (YUV, YIQ) e compressione(YCbCr), ed alla elaborazione “intuitiva” (HSI, HSV, ...)

Problema: troppi modelli, nomi spesso ambigui, differenti versioni dello stesso modello.

== Sintesi additivi e sottrativa
La sintesi additiva è quella che si ottiene combinando luci di colore diverso, come avviene in un monitor(RGB). La sintesi sottrattiva è quella che si ottiene combinando pigmenti di colore diverso, come avviene in una stampa a colori(CMY).

#figure(
image("images/sintesi.png", width: 40%),
caption: [Sintesi additiva e sottrattiva]
)

#figure(
image("images/sintesi_2.png", width: 70%),
caption: [Sintesi additiva e sottrattiva]
)

Il problema di questi modelli è che non sono uniformi, cioè la distanza tra due colori non è proporzionale alla differenza percepita dall’occhio umano. 

Inoltre in alcune frequenze, colori i diversi canali si sovrappongono, e quindi non è possibile distinguere due colori diversi. 

Per questo motivo sono stati sviluppati modelli di colore uniformi.

Per esempio se uso CYM, il colore verde viene completamente generato unendo una porzione del canale Ciano e una porzione del canale Giallo, ma se uso RGB, il colore verde viene generato solo dal canale Verde:

#figure(
image("images/sintesi_3.png", width: 50%),
caption: [Sovrapposizione del canale G in CYM]
)

Un immagine RGB non presenta 3 canali colorati, ma 3 canali di intensità in scala di grigi, che rappresentano la quantità di luce rossa, verde e blu presente in ogni pixel.
#figure(
image("images/sintesi_4.png", width: 60%),
caption: [Immagine scomposta nei 3 canali RGB]
)

quindi i canali sopra, sono stati colorati artificialmente per rendere più chiara la loro interpretazione.

Stesso concetto per CMY:

#figure(
image("images/sintesi_5.png", width: 50%),
caption: [Immagine scomposta nei 3 canali RGB]
)

#figure(
image("images/sintesi_6.png", width: 50%),
caption: [Immagine scomposta nei 3 canali CMY]
)


#figure(
image("images/sintesi_7.png", width: 50%),
caption: [Immagine scomposta nei 3 canali CMY]
)

=== Spazio colore CMY

In CMY, i colori primari sono Ciano, Magenta e Giallo, e i colori secondari sono Rosso, Verde e Blu:
+ Ciano + Magenta = Blu
+ Ciano + Giallo = Verde
+ Magenta + Giallo = Rosso
In quanto il ciano assorbe il rosso, il magenta assorbe il verde e il giallo assorbe il blu.

#figure(
image("images/CYM.png", width: 35%),
caption: [Schema di funzionamento del modello CMY]
)


CYM è stato creato per la stampa a colori. 

Il ciano controlla la quantità di rosso:
- Se il ciano è basso, il rosso è alto (anche alto G e B)
- Se il ciano è alto, il rosso è basso (alto G e B)
#figure(
image("images/CMY_2.png", width: 40%),
caption: [Schema di funzionamento del canale C del modello CMY]
)

=== Spazio colore CMYK

Il modello CMY è un modello teorico di sintesi sottrattiva, ma nella pratica non è possibile ottenere il nero perfetto combinando i tre colori primari. 

Per questo motivo è stato introdotto il canale K (Key) che rappresenta il nero.

Se stampassimo solo con CMY, il nero sarebbe ottenuto combinando Ciano, Magenta e Giallo, ma in realtà il nero ottenuto è un marrone scuro, quindi per ottenere un nero più intenso si aggiunge il canale K.

C'è stato il tentativo di utilizzare piu pigmenti per ottenere un nero più intenso, ma questo ha portato a problemi di saturazione, di costi e di elevata umidità del foglio che lo portava a deformarsi, bagnarsi e bucarsi.

Allora la scelta più conveniente è stata quella di aggiungere un canale K, che rappresenta il nero, e quindi stampare con 4 colori invece che 3.

#figure(
image("images/CMYK.png", width: 70%),
caption: [Schema di funzionamento del canale K del modello CMYK]
)

Un ulteriore motivo è stato che il nero:
+ Migliora il contrasto
+ Uso di nero economico al posto di costosi colori colorati
+ La sovrapposizione di più colori causa la lacerazione della carta bagnata

== Fotocamera  digitale a spazio colore RGB
Le fotocamere digitali utilizzano principalmente sensori bidimensionali basati su tecnologia *CCD* (*Charge-Coupled Device*) oppure *CMOS* (*Complementary Metal-Oxide-Semiconductor*).

Rispetto ai CCD, i sensori CMOS presentano generalmente un *SNR* (Signal-to-Noise Ratio) inferiore, ma hanno il vantaggio di essere prodotti attraverso un processo di fabbricazione che permette di integrare direttamente nel sensore altri componenti elettronici, come gli *ADC* (Analog-to-Digital Converter).

=== Sensori con filtri a scorrimento

Un approccio alternativo consiste nell'utilizzare un singolo sensore monocromatico, davanti al quale vengono fatti scorrere in sequenza dei filtri colorati, ad esempio rosso, verde e blu. Ogni filtro permette di acquisire una componente cromatica dell'immagine e le diverse acquisizioni vengono poi combinate per ottenere l'immagine a colori.


#figure(
image("images/RGB_1.png", width: 40%)
)

#figure(
image("images/RGB_2.png", width: 40%)
)

#figure(
image("images/RGB_3.png", width: 55%),
caption: [Schema di funzionamento dei sensori con filtri a scorrimento]
)


Il principale svantaggio è che le tre componenti vengono acquisite in *istanti diversi*. Per questo motivo questi sensori funzionano bene solo con soggetti immobili: se la scena o la fotocamera si muove durante l'acquisizione, le diverse componenti risultano disallineate, producendo *artefatti di colore* e immagini sfocate.

=== Sensori con prismi 
Un'altra soluzione utilizza un sistema di *prismi* che separa la luce proveniente dall'obiettivo nelle sue componenti RGB. Ogni componente viene indirizzata verso un *sensore dedicato*, permettendo di acquisire contemporaneamente le tre componenti cromatiche.

Il vantaggio principale è quindi l'assenza dei problemi dovuti all'acquisizione sequenziale dei filtri a scorrimento: anche soggetti in movimento possono essere acquisiti correttamente.

#figure(
image("images/CCD.png", width: 50%),
caption: [Schema di funzionamento dei sensori con prismi]
)

Gli svantaggi principali sono:

- sono necessari *tre sensori* invece di uno, aumentando notevolmente il costo;
- il sistema ottico è più *complesso* e ingombrante;
- è necessario un *allineamento molto preciso* tra i tre sensori;
- parte della luce può essere persa o attenuata durante la separazione ottica;
- le dimensioni e il peso del sistema aumentano, rendendolo poco adatto a fotocamere compatte.

=== Filtri di Bayer

I *filtri di Bayer* sono una matrice di filtri colorati posta sopra il sensore della fotocamera. La configurazione più comune è:

#align(center,
$
mat(
G, R, G, R;
B, G, B, G;
G, R, G, R;
B, G, B, G
)
$
)

Ogni fotosito del sensore è quindi associato a un solo filtro:

- *R (rosso)*: lascia passare principalmente la componente rossa della luce.
- *G (verde)*: lascia passare principalmente la componente verde.
- *B (blu)*: lascia passare principalmente la componente blu.

Il fotosito misura quindi direttamente una sola componente cromatica. Per ottenere un'immagine RGB completa, le componenti mancanti vengono stimate a partire dai valori dei fotositi vicini tramite un processo chiamato *demosaicing*.

#figure(
image("images/filtro_bayern.png", width: 40%),
caption: [Schema di funzionamento dei sensori con prismi]
)

La matrice di Bayer contiene:

- 50% di filtri verdi;
- 25% di filtri rossi;
- 25% di filtri blu.

La scelta è legata alla *luminanza*, cioè alla componente dell'immagine associata alla percezione della luminosità e dei dettagli.

L'occhio umano è infatti maggiormente sensibile alla regione del verde. Una possibile approssimazione della luminanza è:

$ Y approx 0.2126 R + 0.7152 G + 0.0722 B $

Il contributo del verde è quindi molto maggiore rispetto a quello del rosso e soprattutto del blu.

Avere un numero maggiore di fotositi verdi permette di ottenere una misura più precisa e dettagliata dell'informazione legata alla luminanza.

Questo non significa che il verde sia intrinsecamente più luminoso degli altri colori, ma che *l'occhio umano è più sensibile alla componente verde*.

#figure(
image("images/camere.png", width: 75%),
caption: [Differenze tra catture con filtri di Bayer e Foveon X3]
)

Il sensore converte i fotoni ricevuti in un segnale elettrico.

Il numero di fotoni che raggiunge un fotosito presenta però una variazione casuale, chiamata *photon shot noise*.

Se un fotosito riceve mediamente $N$ fotoni:

$ "segnale" approx N $

$ "rumore" approx sqrt(N) $

e quindi:

$ "SNR" approx N / sqrt(N) = sqrt(N) $

Di conseguenza, aumentando il numero di fotoni raccolti aumenta anche l'SNR.

I filtri di Bayer lasciano passare solo una determinata componente della luce e ne attenuano le altre. Di conseguenza, ogni fotosito utilizza solo una parte della luce incidente e raccoglie un numero limitato di fotoni.

In condizioni di scarsa illuminazione il numero di fotoni diminuisce e il *shot noise* diventa relativamente più significativo, causando una riduzione dell'SNR.

Inoltre, durante il *demosaicing*, due delle tre componenti RGB di ogni pixel devono essere stimate dai fotositi vicini. Il rumore presente nelle misure può quindi propagarsi anche nell'immagine RGB ricostruita.


=== Risposte cromatiche del sensore

Le risposte cromatiche prodotte da un sistema di acquisizione dipendono dalla luce che illumina l'oggetto, dalle proprietà dell'oggetto e dalla sensibilità spettrale del sensore.

Le tre esposizioni R, G e B possono essere calcolate come:

$ R_"exp" = k_"cr" integral S(lambda) R(lambda) r_c(lambda) d lambda $

$ G_"exp" = k_"cg" integral S(lambda) R(lambda) g_c(lambda) d lambda $

$ B_"exp" = k_"cb" integral S(lambda) R(lambda) b_c(lambda) d lambda $

dove:

- $R_"exp"$, $G_"exp"$ e $B_"exp"$ sono i valori di esposizione delle componenti rossa, verde e blu;
- $S(lambda)$ è la *distribuzione spettrale di potenza* della sorgente luminosa;
- $R(lambda)$ è la *riflettanza spettrale* dell'oggetto, oppure la trasmittanza nel caso di un oggetto trasparente;
- $r_c(lambda)$, $g_c(lambda)$ e $b_c(lambda)$ sono le *responsività spettrali* del sensore nei canali rosso, verde e blu;
- $k_"cr"$, $k_"cg"$ e $k_"cb"$ sono fattori di normalizzazione.

L'integrale combina quindi tre informazioni:

$ S(lambda) dot R(lambda) dot r_c(lambda) $

per il canale rosso, e analogamente per i canali verde e blu.

In altre parole, il valore misurato dal sensore dipende da *quanta luce viene emessa dalla sorgente*, da *quanta di questa luce viene riflessa dall'oggetto* e da *quanto il sensore è sensibile a quella specifica lunghezza d'onda*.

I fattori di normalizzazione vengono generalmente scelti in modo che, quando l'oggetto è un *bianco perfetto*, si ottenga:

$ R_"exp" = G_"exp" = B_"exp" = 1.0 $

In questo modo il bianco perfetto costituisce il riferimento per la normalizzazione delle tre componenti cromatiche.

Camere diverse hanno risposte cromatiche differenti, anche se sono progettate per catturare lo stesso colore. Questo è dovuto a differenze nella progettazione dei filtri, nelle caratteristiche dei sensori e nelle condizioni di illuminazione:
#figure(
image("images/camere_2.png", width: 40%),
caption: [Differenze tra le risposte cromatiche di due fotocamere diverse]
)
Ossia gli spazi colore che vengono usati dai dispositivi di acquisizione non sono standardizzati, non usano RGB.

Si parla di *spazio colore dipendenti dal dispositivo* per indicare lo spazio colore specifico di un dispositivo di acquisizione, come una fotocamera digitale o uno scanner.

Una camera digitale usa una pipeleine di elaborazione per convertire i valori RGB acquisiti in uno spazio colore standardizzato, come sRGB o Adobe RGB. Questo processo può includere la correzione del bilanciamento del bianco, la compensazione della gamma e la mappatura dei colori.
#figure(
image("images/pipeline_camera.png", width: 70%),
caption: [Pipeline di elaborazione del colore in una fotocamera digitale]
)

Fotocamere professionali e scanner di alta qualità spesso forniscono la possibilità di salvare le immagini in formato RAW, che conserva i dati grezzi acquisiti dal sensore senza applicare correzioni o compressioni. Questo permette ai fotografi e ai professionisti dell'immagine di avere un maggiore controllo sul processo di post-elaborazione e sulla resa finale dei colori.


=== Display

I sistemi di colore additivi generano i colori attraverso la combinazione di luce.

Esempi di sistemi additivi sono:

- monitor;
- display CRT;
- display a pannello piatto, come LCD, LED e plasma;
- proiettori digitali.

Il principio è sempre lo stesso: vengono combinate tre immagini luminose corrispondenti ai tre colori primari rosso (R), verde (G) e blu (B).

La combinazione può avvenire in diversi modi:

- tramite una mosaicatura dei tre colori;
- sovrapponendo le tre immagini;
- presentando le tre immagini in sequenza.

In tutti i casi, è la somma della luce rossa, verde e blu a determinare il colore percepito.

Ad esempio:

$ R + G = "giallo" $

$ R + B = "magenta" $

$ G + B = "ciano" $

$ R + G + B = "bianco" $

L'assenza di luce corrisponde invece al nero:

$ R + G + B = 0 => "nero" $

Nei moderni monitor e televisori, ogni pixel è generalmente costituito da tre *subpixel*, uno per ciascun colore primario *rosso, verde e blu*. I subpixel sono disposti a una certa distanza tra loro in modo da evitare che vengano distinti separatamente dall'osservatore.

La distanza tra i subpixel deve essere sufficientemente piccola rispetto alla distanza di osservazione: se un dispositivo viene osservato da vicino, i subpixel devono essere molto ravvicinati per fare in modo che l'occhio non riesca a distinguerli singolarmente. Al contrario, aumentando la distanza di osservazione, i tre subpixel vengono percepiti sempre più facilmente come un'unica sorgente luminosa.

La diversa intensità della luce emessa dai tre subpixel viene quindi combinata dal sistema visivo, determinando il *colore percepito* dall'osservatore.

Nei negozi di elettronica, i monitor e i televisori sono spesso impostati con una luminosità molto elevata per attirare l'attenzione dei clienti e mostrano tutti la stessa immagine.

I televisori non mostrano tutti lo stesso colore in negozio, ma la luminosità è impostata al massimo per rendere l'immagine più accattivante.

Televisori con pannelli diversi possono avere una resa cromatica differente, quindi si usano immagini diverse per mostrare al meglio le caratteristiche di ciascun modello.

Tuttavia, questa luminosità può essere eccessiva per un uso prolungato, causando affaticamento visivo. Per questo motivo, è consigliabile regolare la luminosità del display in base alle condizioni di illuminazione dell'ambiente circostante.

=== Color printing

Le stampanti a colori utilizzano un processo di sintesi sottrattiva, combinando inchiostri ciano, magenta e giallo (CMY) per produrre una vasta gamma di colori. 

Le stampanti non stampano in maniera continua, ma utilizzano una tecnica chiamata *halftoning*, che consiste nel creare l'illusione di colori continui attraverso la disposizione di punti di inchiostro di dimensioni variabili:
#figure(
image("images/halftoning.png", width: 70%)
)

#figure(
image("images/halftoning_2.png", width: 70%),
caption: [Esempio di halftoning]
)

le stampanti inoltre non usano lo spazio colore CMYK teorio, ma una versione modificata, che tiene conto della resa dei pigmenti e della carta:
#figure(
image("images/CMYK_s.png", width: 70%),
caption: [Resa dei colori in stampa]
)

=== Canale colore RGB lineare e non lineare

Quando un'immagine viene acquisita da una fotocamera digitale, all'immagine viene applicata una gamma correction, che è una trasformazione non lineare dei valori di intensità dei pixel.

La gamma correction serve a compensare la risposta non lineare dell'occhio umano alla luce e a migliorare la percezione dei dettagli nelle aree scure e luminose dell'immagine.
#figure(
image("images/gamma.png", width: 70%),
caption: [Gamma correction: confronto tra canale lineare e non lineare]
)

Un monitor o un display non lineare, come quelli basati su tecnologia CRT, applicano una curva di risposta non lineare per visualizzare correttamente le immagini. 

La gamma correction viene quindi applicata all'immagine prima della visualizzazione per garantire che i colori appaiano corretti all'occhio umano.

Viene quindi effettuata una gamma correction inversa per riportare i valori dei pixel a uno spazio colore lineare, che è più adatto per l'elaborazione delle immagini e per le operazioni matematiche sui pixel.

Chiaramente la gamma correction non è versamente inversa, ma tenta comunque di riportare i valori dei pixel a uno spazio colore lineare che secondo i test mediamente ha un effetto visivo più gradevole al nostro occhio, che è più adatto per l'elaborazione delle immagini e per le operazioni matematiche sui pixel.

#figure(
image("images/gamma2.png", width: 70%),
caption: [Esempi di gamma correction di camere digitali e scanner rispetto a monitor e stampanti]
)

Una camera digitale cattura un'immagine nello spazio colore RGB, ma una stampante a colori utilizza lo spazio colore CMYK. Per questo motivo, quando si stampa un'immagine acquisita da una fotocamera digitale, è necessario convertire i valori dei pixel dallo spazio colore RGB a quello CMYK.

#figure(
image("images/c_s.png", width: 70%),
caption: [Conversione tra spazi colore RGB e CMYK]
)

== Spazi colore HSI, HSV, HSL

Gli spazi RGB (e CMYK) sono stati concepiti in funzione dei dispositivi di visualizzazione (monitor e stampanti), ma non rispecchiano affatto la nostra percezione.

Un modello alternativo molto più vicino al nostro modo di “vedere” i colori sono i modelli HSL (Hure, Saturation, Lightness), HSI (Hue, Saturation and Intensity), o HSV (Hue, Saturation and value)..

#figure(
image("images/spazi_HSX.png", width: 70%),
caption: [Rappresentazione degli spazi colore HSI, HSV e HSL]
)

I modelli HSI o HSV vengono spesso usati nell’ambito dell’analisi di
immagini.

=== Spazio colore HSI

Lo spazio colore HSI è un modello di rappresentazione dei colori che si basa su tre componenti principali: tonalità (Hue), saturazione (Saturation) e intensità (Intensity).

#figure(
image("images/HSI.png", width: 60%),
caption: [Rappresentazione dei colori nello spazio HSI a partire dal cubo RGB]
)

Lo spazio colore HSI può essere interpretato a partire dal cubo RGB considerando un asse verticale che va dal nero al bianco. Attorno a questo asse vengono rappresentati i diversi colori in base alla loro tonalità.

La rappresentazione della componente cromatica può essere vista come un *esagono HSI*, ottenuto osservando il cubo RGB lungo l'asse che collega il nero al bianco. I sei vertici dell'esagono corrispondono ai sei colori fondamentali ottenuti combinando i tre colori primari RGB e i loro complementari: rosso, giallo, verde, ciano, blu e magenta.

#figure(
image("images/HSI_2.png", width: 60%),
caption: [Esagono HSI ottenuto osservando il cubo RGB lungo l'asse nero-bianco]
)

Nell'esagono, la *tonalità (Hue)* è rappresentata dall'angolo rispetto a un riferimento, mentre la *saturazione (Saturation)* è rappresentata dalla distanza dal centro. Il centro dell'esagono corrisponde ai colori acromatici, cioè alle tonalità di grigio, mentre avvicinandosi ai vertici aumenta la saturazione.

La terza componente, l'*intensità (Intensity)*, è rappresentata lungo l'asse verticale: il nero si trova alla base, il bianco alla sommità e i diversi livelli di intensità si trovano tra questi due estremi.

In questo modo, lo spazio HSI separa la componente cromatica, descritta da tonalità e saturazione, dalla quantità di luce, descritta dall'intensità.

Prendiamo in analisi i modelli a primadiali e a cono e scomponiamo il modello additivo RGB in 3 componenti HSI:
+ HUE
+ SATURATION
+ INTENSITY

#figure(
image("images/HSI_3.png", width: 80%),
caption: [Esagono HSI ottenuto osservando il cubo RGB lungo l'asse nero-bianco]
)

Considerando la  rappresentazione RGB con valori compresi tra $0$ e $255$, nell'immagine originale in alto a sinistra i tre colori primari sono rappresentati alla loro massima intensità. Dalla loro sovrapposizione si ottengono i colori secondari (giallo, ciano e magenta), mentre nella zona centrale, dove sono presenti e sovrapposti tutti e tre i colori, si ottiene il bianco.= Tonalità / Hue (Riquadro b).

La componente di saturazione (in basso a sinistra) indica la pienezza del colore, ossia quanto il colore è puro o, al contrario, quanto tende al grigio. 

La pienezza è data dalla distanza del colore dal centro dell'esagono: più un colore è lontano dal centro, maggiore è la sua saturazione. Il centro dell'esagono rappresenta i colori acromatici, cioè le tonalità di grigio.Nella rappresentazione della saturazione, i colori vengono mostrati in scala di grigi in base al loro grado di purezza: le regioni corrispondenti ai colori puri (primari e secondari) hanno saturazione massima (appaiono bianche), mentre nella zona centrale la saturazione è nulla (appare nera), poiché il bianco è un colore acromatico.= Intensità (Riquadro d)

L'intensità (in basso a destra) rappresenta la quantità di luce presente in un colore. 

I colori con intensità bassa appaiono più scuri, mentre quelli con intensità alta appaiono più chiari, definendo una scala che va dal nero (intensità minima) al bianco (intensità massima).

Considerando i valori RGB normalizzati nell'intervallo $[0, 1]$, l'intensità viene calcolata come:
$ I = (R + G + B) / 3 $

Di conseguenza, il nero ha intensità $0$ e il bianco ha intensità $1$. 

I colori primari (rosso, verde e blu) hanno intensità pari a $1/3$, motivo per cui appaiono in grigio scuro. 

I colori secondari (ciano, magenta e giallo) hanno invece intensità pari a $2/3$, apparendo in grigio più chiaro poiché sono combinazioni di due colori primari sovrapposti.

La tonalità è più difficle da interpretare, in quanto viene preso un angolo come riferimento, e quindi non è immediato capire quale colore rappresenti.

Per la tonalità (in alto a destra), il valore viene rappresentato come un angolo. 

L'Hue ha quindi un valore numerico espresso in gradi, compreso tra $0°$ e $360°$, che indica la posizione del colore lungo l'esagono dei colori. 

L'angolo di riferimento viene scelto in corrispondenza del rosso, che si trova a $0°$. 
Procedendo lungo l'esagono, troviamo:
- Rosso: $0°$
- Giallo: $60°$
- Verde: $120°$
- Ciano: $180°$
- Blu: $240°$
- Magenta: $300°$
Arrivando a $360°$, si torna nuovamente al rosso ($0°$ e $360°$ rappresentano la stessa tonalità).= Saturazione (Riquadro c)

#line(length: 100%, stroke: 0.5pt + gray)

In sintesi: l'angolo determina la tonalità (Hue), la distanza dal centro determina la saturazione, mentre l'intensità determina la chiarezza o scurezza del colore.

$ V = 1/3 (R + G + B) $

$ S = 1 - 3/(R + G + B) [min(R, G, B)] $

$ H = cases(
  theta quad B <= G,
  360 - theta quad B > G
) $

$ theta = cos^(-1) { (1/2 [(R - G) + (R - B)]) / ([(R - G)^2 + (R - B)(G - B)]^(1/2)) } $

=== Spazi colore HSV e HSL

Questi due spazi colore sono simili a HSI, ma differiscono nel modo in cui la componente di luminosità viene rappresentata.

#figure(
image("images/HSV-S.png", width: 50%),
caption: [Cilindro HSV e HSL]
)

In *HSV* (Hue, Saturation, Value), la componente di luminosità è rappresentata dal valore (Value), che indica la massima intensità tra i tre canali RGB.


#figure(
image("images/HSV.png", width: 60%),
caption: [Piramide HSV ]
)

$ "Max" = max(R, G, B) $
$ "Min" = min(R, G, B) $

$ V = "Max" $

$ S = ("Max - Min") / "Max" $

$ H = pi/6 cases(
  (G - B) / ("Max - Min") quad & "Max" = R,
  2 + (B - R) / ("Max - Min") quad &"Max" = G,
  4 + (R - G) / ("Max - Min") quad &"Max" = B
) $


In *HSL* (Hue, Saturation, Lightness), la componente di luminosità è rappresentata dalla luminosità (Lightness), che indica la media tra il valore massimo e quello minimo dei tre canali RGB.



#figure(
image("images/HSL.png", width: 60%),
caption: [Esagono HSL]
)

$ "Max" = max(R, G, B) $
$ "Min" = min(R, G, B) $

$ L = ("Max" + "Min") / 2 $

$ S = cases(
  ("Max - Min") / ("Max + Min") quad &L <= 0.5,
  ("Max - Min") / (2 - ("Max + Min")) quad &L > 0.5
) $

$ H = pi/6 cases(
  (G - B) / ("Max - Min") quad &"Max" = R,
  2 + (B - R) / ("Max - Min") quad &"Max" = G,
  4 + (R - G) / ("Max - Min") quad &"Max" = B
) $

Gli spazi colore HSV e HSL sono però dipendenti dal dispositivo, in quanto la loro rappresentazione dipende dai valori RGB acquisiti dalla fotocamera o dal display.

=== Spazi colore HSI, HSV e HSL

Gli spazi colore *HSI, HSV e HSL* descrivono un colore attraverso tre componenti: *tonalità (Hue)*, *saturazione* e una terza componente legata alla luminosità o all'intensità. Sono molto utilizzati perché separano, almeno concettualmente, l'informazione cromatica da quella relativa alla quantità di luce.

*HSI – Hue, Saturation, Intensity*

L'*HSI* separa la tonalità e la saturazione dall'*intensità*, definita come la media dei valori RGB:

$ I = (R + G + B) / 3 $

È particolarmente utile nell'*elaborazione e analisi delle immagini*, quando si vuole trattare separatamente l'informazione cromatica e l'intensità dell'immagine.

*Pregi:*

- L'intensità rappresenta direttamente la componente media dei tre canali RGB.
- È utile per operazioni di *analisi e processamento delle immagini* indipendenti dal colore.

*Difetti:*

- La componente di intensità non rappresenta necessariamente la *luminosità percepita* dall'occhio umano.
- Presenta discontinuità e comportamenti particolari in prossimità dei colori acromatici.
- Non è percettivamente uniforme.

*HSV – Hue, Saturation, Value*

L'*HSV* utilizza come terza componente il *Value*, corrispondente al massimo dei tre valori RGB:

$ V = max(R, G, B) $

È particolarmente utilizzato in *grafica, interfacce e selezione dei colori*, perché permette di scegliere intuitivamente una tonalità e modificarne la saturazione e la luminosità apparente.

*Pregi:*

- È intuitivo per la *selezione e manipolazione dei colori*.
- La componente $V$ indica direttamente il livello massimo raggiunto da uno dei canali RGB.
- È semplice da calcolare e da utilizzare.

*Difetti:*

- $V$ non rappresenta realmente la luminosità percepita.
- La saturazione può comportarsi in modo poco intuitivo rispetto alla percezione umana.
- Non è percettivamente uniforme.

*HSL – Hue, Saturation, Lightness*

L'*HSL* utilizza la *Lightness*, calcolata come media tra il valore massimo e quello minimo dei canali RGB:

$ L = (max(R,G,B) + min(R,G,B)) / 2 $

È molto utilizzato nel *web design e nella grafica*, dove è utile modificare facilmente la tonalità, la saturazione e la chiarezza di un colore.

*Pregi:*

- È intuitivo per la *manipolazione dei colori*.
- Permette di modificare la chiarezza di un colore mantenendo separata la tonalità.
- È particolarmente comodo in *CSS e interfacce grafiche*.

*Difetti:*

- La lightness non corrisponde alla luminosità percepita.
- La saturazione non ha un significato percettivo uniforme.
- Come HSV e HSI, non è percettivamente uniforme.

*Confronto e utilizzo*

In generale:

- *HSI* → principalmente per *elaborazione e analisi delle immagini*.
- *HSV* → principalmente per *selezione e manipolazione intuitiva dei colori* nella grafica.
- *HSL* → principalmente per *grafica, web design e interfacce*, dove è utile controllare la chiarezza del colore.

Tutti e tre presentano però alcuni limiti comuni: sono *dipendenti dal dispositivo*, le loro componenti sono *parzialmente correlate* e *non sono percettivamente uniformi*. Di conseguenza, non sono ideali quando è necessario descrivere le differenze di colore in modo coerente con la percezione umana.

#figure(
image("images/color_p.png", width: 70%),
caption: [Esempio di color processing]
)

#figure(
image("images/hue.png", width: 70%),
caption: [Esempio di variazione della tonalità (Hue) in uno spazio colore HSI]
)

== Spazio YCbCr

Lo spazio colore YCbCr è un modello di rappresentazione dei colori utilizzato principalmente nei sistemi di compressione video(MPEG) e immagini(JPEG) e nelle trasmissioni televisive. 

In questo modello, il colore viene separato in una componente di luminanza (Y) e due componenti di crominanza (Cb e Cr).

In questo spazio colore l'informazione viene separata in modo diverso rispetto al sistema RGB:
- Y (Luma): Rappresenta la luminosità o l'intensità dell'immagine (l'equivalente di un'immagine in bianco e nero). È calcolata dando un peso molto alto al verde (circa 58%) e molto basso al blu, rispecchiando la sensibilità dell'occhio umano alla luce.
- Cb (Chroma Blue): È la componente di crominanza (colore) che rappresenta la differenza tra il canale blu e la Luma.
- Cr (Chroma Red): È la componente di crominanza che rappresenta la differenza tra il canale rosso e la Luma.

Le seguenti formule illustrano il procedimento standard per convertire i segnali RGB in valori YCbCr per il formato NTSC digitale:

$ tilde(r) eq.delta (r / r_(w p))^(1/gamma) $
$ tilde(g) eq.delta (g / g_(w p))^(1/gamma) $
$ tilde(b) eq.delta (b / b_(w p))^(1/gamma) $

$ Y = 0.326 tilde(r) + 0.578 tilde(g) + 0.096 tilde(b) $

$ mat(Y_d; c_b; c_r) = mat(
  219Y + 16;
  (112(tilde(b) - Y)) / 0.886 + 128;
  (112(tilde(r) - Y)) / 0.701 + 128
) $

$ mat(Y_d; c_b; c_r) = mat(16; 128; 128) + mat(
  65.738, 129.057, 25.064;
  -37.945, -74.494, 112.439;
  112.439, -94.154, -18.285
) mat(tilde(r); tilde(g); tilde(b)) $

La seguente immagine mostra le varie relazioni tra gli spazi colore RGB, CMY, HSI, HSV, HSL e YCbCr.

#figure(
image("images/spazi_colore.png", width: 70%),
caption: [Diagramma di relazione tra gli spazi colore]
)

#figure(
image("images/spazi_colore_2.png", width: 70%),
caption: [Tabella delle caratteristiche degli gli spazi colore]
)

Questa rappresentazione è utile in quanto il nostro sistema visivo percepisce i colori in modo diverso rispetto a come vengono rappresentati nei modelli RGB o CMY.

Infatti il nostro cervello è più sensibile alle variazioni di luminosità rispetto a quelle di colore, quindi separare la luminanza dalla crominanza permette di ottenere una rappresentazione più vicina alla percezione umana.

Siccome il verde ha un peso maggiore nella percezione della luminosità, la componente Y (luminanza) viene calcolata dando un peso maggiore al canale verde rispetto a quello rosso e blu.

In questo modo in YCbCr, la componente Y rappresenta la luminosità percepita, mentre le componenti Cb e Cr rappresentano le informazioni di colore, e queste due componenti contengono meno informazioni rispetto alla luminanza, permettendo di comprimere i dati senza perdere qualità visiva, di fatti vengono campionate per esempio in JEPG, con un rapporto di 4:2:0, dove la luminanza viene campionata a piena risoluzione, mentre le componenti di crominanza vengono campionate a metà risoluzione sia in orizzontale che in verticale.

== Operatori sulle immagini