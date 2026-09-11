= Risposta dei coni agli stimoli

Nel nostro sistema visivo, la sensibilità dell'occhio umano ha un range che passa per il *blu* (circa 400 nm), il *verde* (circa 550 nm) e il *rosso* (circa 700 nm).

Siccome i grafici della sensibilità ai vari colori sono normalizzati, le curve delle varie distribuzioni spettrali si incontrano in certi punti, ed è impossibile eccitare solo un tipo di cono. La curva grigia rappresenta il chiaro/scuro, ossia la sensibilità dell'occhio umano alla luce del giorno/notte.
#figure(
image("images/sensibilità_coni.png", width: 75%),
caption: [Sensibilità spettrale dei tre tipi di coni dell'occhio umano.]
)

Il *blu appare più scuro* rispetto al verde perché l'occhio umano è meno sensibile alle lunghezze d'onda del blu. Infatti, la massima sensibilità visiva si trova intorno ai *555 nm*, nella regione del verde-giallo. A parità di energia, quindi, una luce blu viene percepita come meno luminosa.

== Formazione dell'immagine
Siccome le curve di sensibilità non sono costanti, ma hanno un andamento a campana, un certo stimolo che raggiunge i coni *M (verdi)* con un'intensità bassa, ma vicino al massimo della curva, può produrre la stessa risposta di uno stimolo più intenso posto ai margini della curva, dove la sensibilità del cono è minore:
#figure(
image("images/risposta_cono.png", width: 55%),
caption: [Risposta dei coni medi dell'occhio umano a stimoli di diversa intensità e lunghezza d'onda.]
)

== Stimolo al colore

Data una distribuzione spettrale di energia $E(lambda)$ iniziale, essa viene filtrata dalle sensibilità spettrali dei tre tipi di coni dell'occhio umano.

Le nuove distribuzioni risultanti non sono quindi le stesse rispetto a quella originale, poiché ciascun cono risponde in modo diverso alle varie lunghezze d'onda.

#figure(
image("images/stimolo_colore.png", width: 75%),
caption: [Risposta dei coni medi dell'occhio umano a stimoli di diversa intensità e lunghezza d'onda.]
)

Una volta integrate, *l'energia che passa è proporzionale all'area sotto la curva di sensibilità del relativo cono*. Le tre risposte producono *tre segnali elettrici*:

#align(center,
  $rho_i = integral E(lambda) times R(lambda) times S_i(lambda) dif lambda$
)

che vengono inviati al cervello, il quale interpreta la loro combinazione come un colore specifico.
#figure(
image("images/formazione_immagine.png", width: 74%),
caption: [Formazione dell'immagine a colori nell'occhio umano.]
)

== Metameria
Date 3 diverse distribuzioni spettrali di energia, esse possono produrre la stessa risposta nei coni dell'occhio umano. In questo caso, le tre distribuzioni spettrali sono dette *metameriche*.

Le 3 distribuzioni in figura:
#figure(
image("images/metameria.png", width: 74%),
caption: [Tre distribuzioni spettrali di energia diverse che producono la stessa risposta nei coni dell'occhio umano.]
)
eccitano in modo identico i coni, e sono quindi indistinguibili per l'occhio umano, anche se sono completamente diverse tra loro.

Queste distribuzioni sono dette *metameriche* e il fenomeno è detto *metamerismo*. In altre parole, il metamerismo è la condizione in cui sorgenti luminose diverse producono la stessa percezione del colore nell'occhio umano.

Se però cambia la sensibilità spettrale del dispositivo di imaging, le distribuzioni spettrali che prima erano metameriche non lo saranno più, e viceversa. In altre parole, il metamerismo è un fenomeno legato al dispositivo di imaging e non alla distribuzione spettrale in sé.

I due grafici sotto: 
#figure(
image("images/metameria_2.png", width: 74%),
caption: [Tre distribuzioni spettrali di energia diverse che producono la stessa risposta nei coni dell'occhio umano.]
)
producono la stessa risposta nei coni dell'occhio umano.

=== Applicazione reale del metamerismo e dell'illuminazione
Osserviamo la figura sotto e le distribuzioni spettrale di due diverse sorgenti luminose: una lampada al *tungsteno* (*Tungsten*) e la luce del cielo (*Blue Sky*). Esse hanno una distribuzione spettrale molto diversa, ma possono produrre risposte simili nei coni dell'occhio umano. Questo fenomeno è legato al *metamerismo*.

Nelle colonne della figura non vediamo tre luci emesse, bensì le curve di riflettanza di tre superfici diverse: *gialla* (*Yellow*), *rossa* (*Red*) e *blu* (*Blue*).

- *Superficie Gialla:* Per la superficie gialla, la lampada al tungsteno ha una distribuzione spettrale della luce riflessa ad andamento lineare e crescente verso le lunghe lunghezze d'onda, mentre la luce del cielo (*Blue Sky*) emette più energia nelle corte lunghezze d'onda. Ciononostante, entrambe stimolano fortemente i coni $L$ (rosso) e $M$ (verde) e pochissimo i coni $S$ (blu), producendo la stessa percezione del colore giallo.

- *Superficie Rossa:* Per la superficie rossa, la distribuzione riflessa con il tungsteno ha un andamento lineare e continuo, mentre con la luce del cielo presenta una forma più a campana, adattandosi alla riflettanza del rosso classico.

- *Superficie Blu:* Arrivati alla superficie blu, la lampada al tungsteno genera una luce riflessa quasi inesistente nel blu (distribuzione piatta sulle corte lunghezze d'onda). Al contrario, la luce *Blue Sky* emette una quantità di blu molto maggiore rispetto al verde e al rosso, producendo un'attivazione dominante del cono $S$ (rappresentata dall'alta barra blu nell'istogramma).


#figure(
image("images/distribuzioni_colore.png", width: 74%),
caption: [Distribuzioni spettrali di due sorgenti luminose diverse: una lampada al tungsteno (*Tungsten*) e la luce del cielo (*Blue Sky*).]
)


I segnali recepiti dall'occhio ($L, M, S$) non sono una semplice somma delle distribuzioni spettrali, ma il risultato dell'*integrale del prodotto* tra la sensibilità dei coni, lo spettro dell'illuminante e la riflettanza della superficie:

La lampada al *tungsteno* produce un andamento spettrale lineare e continuo, mentre la luce *Blue Sky* produce un andamento non lineare con un alto picco nel blu. Il nostro sistema visivo riduce tutta questa informazione spettrale a soli tre valori numerici ($L, M, S$); per questo motivo, spettri di luce completamente diversi possono essere percepiti come lo stesso identico colore.

== Adattamento del sistema visivo alle condizioni ambientali

=== Adattamento alla luce e al buio

* Permette all’occhio di *adattare la visione ai diversi livelli di illuminazione*.
* L’adattamento *non è istantaneo*.
* Può richiedere circa *5–30 minuti*.
* La gamma di luminosità a cui l’occhio può adattarsi è *enorme*.
* L’occhio, però, *non funziona contemporaneamente sull’intera gamma* dei livelli di luce.
* In ogni momento l’occhio si adatta a un determinato *livello di luminosità*.

*$B_a$* = livello di brillanza a cui l’osservatore è adattato.

*$B_b$* = estremo inferiore della gamma di adattamento.
* È importante ricordare che la scala della luminosità è *logaritmica*.
* La *brillanza* è una funzione logaritmica dell’intensità luminosa.

#figure(
image("images/adatatmento_luce.png", width: 34%),
caption: [Adattamento alla luce e al buio: l’occhio si adatta a un determinato livello di luminosità, e non funziona contemporaneamente sull’intera gamma dei livelli di luce.]
)

=== Adattamento cromatico

- Permette al sistema visivo di *neutralizzare le dominanti di colore* presenti nell'illuminazione.
- È un meccanismo associato ai *fotorecettori*.
- Anche questo adattamento *non è istantaneo*.
- Richiede circa *40–50 secondi*.
- Può avere anche una *componente cognitiva*.

È l'abilità del sistema visivo umano di compensare il colore dell'illuminazione preservando approssimativamente l'apparenza dell'oggetto.

L'immagine:
#figure(
  image("images/adattamento_cromatico.png", width: 60%),
  caption: [Confronto tra sistema visivo umano (Eye) e sensore fisico (Sensor) al variare dell'illuminante.]
)

mostra la differenza fondamentale tra come un sensore ottico registra la scena e come la percepisce l'occhio umano quando cambia la sorgente luminosa (*Illuminant*).

Analizziamo i due case:

- *Caso Superiore (Luce diurna/Cielo):* Luce solare/fredda con una componente spettrale tendente al blu.
- *Caso Inferiore (Lampadina ad incandescenza):* Luce calda con una marcata dominante spettrale giallo/arancione.

La scena fisica reale rappresenta un kayaker in acqua. I colori intrinseci della superficie sono costanti: kayak rosa, giubbotto blu e casco giallo.

Un sensore fotografico (o misuratore fisico) senza bilanciamento del bianco registra passivamente la radiazione spettrale incidente:
- *Sotto luce fredda:* La foto risulta visibilmente *bluastra/fredda*.
- *Sotto luce calda:* La foto acquisisce una forte *dominante gialla/arancione*.

A differenza del sensore fisso, l'occhio applica l'*adattamento cromatico*:
- Sia sotto la luce diurna che sotto la luce della lampadina, l'occhio *neutralizza la dominante di colore*.
- Il percepirsi del kayak resta costante (*costanza del colore*): il rosa rimane rosa e il blu rimane blu in entrambi gli scenari.

#block(
  fill: rgb("f0f0f0"),
  inset: 10pt,
  radius: 4pt,
  [
    *Conclusione:* \
    Mentre il *Sensore* registra fisicamente lo spettro di luce riflessa (cambiando colore al variare della lampada), l'*Occhio umano* "sconta" la sorgente luminosa grazie all'adattamento cromatico dei fotorecettori e al rielaboramento cognitivo, mantenendo costante l'aspetto visivo degli oggetti.
  ]
)

*Adattamento alla luce e al buio →* riguarda l’*intensità della luce*

*Adattamento cromatico →* riguarda il *colore della luce*

== Leggi della percezione visiva
La percezione visiva è regolata da leggi empiriche che descrivono come l'occhio umano percepisce le variazioni di intensità e colore degli stimoli luminosi.

=== Legge di Weber

La legge di Weber descrive la relazione tra l'intensità di uno stimolo e la minima variazione di intensità necessaria per percepire una differenza.

In generale, la legge afferma che il rapporto tra la soglia differenziale ($Δ I$) e l'intensità dello stimolo di riferimento ($I$) è costante:

#align(center,
$(Δ I) / I = K$
)

dove:

*$I$* è l'intensità dello stimolo di riferimento;
*$Δ I$* è il minimo incremento di intensità necessario per percepire una differenza;
*$K$* è la costante di Weber, che dipende dalla modalità sensoriale e dalle condizioni dell'esperimento.

Questo significa che la differenza necessaria per percepire un cambiamento non è assoluta, ma dipende dall'intensità dello stimolo di partenza. All'aumentare dell'intensità dello stimolo, aumenta proporzionalmente anche la differenza necessaria per percepire un cambiamento.

Per esempio, in un ambiente molto rumoroso è necessario un aumento maggiore dell'intensità della voce per percepire una differenza, mentre in un ambiente silenzioso è sufficiente un aumento molto più piccolo.

==== Applicazione alla visione della legge di Weber

Nel caso della visione, l'intensità dello stimolo viene espressa in termini di luminanza.

Consideriamo un punto isolato di luminanza $L$ inserito in uno sfondo uniforme di luminanza $L_B$.

#figure(
image("images/legge_weber.png", width: 30%),
caption: [Applicazione della legge di Weber alla visione: un punto isolato di luminanza $L$ inserito in uno sfondo uniforme di luminanza $L_B$.]
)

La domanda è: qual è la minima differenza di luminanza necessaria affinché l'osservatore riesca a distinguere il punto dallo sfondo?

Per rispondere, si può variare la luminanza del punto e determinare il minimo incremento che permette di distinguerlo dallo sfondo. Ripetendo l'esperimento con molti osservatori e mediando i risultati, si ottiene la soglia di differenza percepibile.

In questo caso, la legge di Weber diventa:

#align(center,
$C = (Δ L) / L_B$
)
dove:

*$L_B$* è la luminanza dello sfondo;
*$Δ L$* è la differenza minima di luminanza necessaria per distinguere il punto dallo sfondo;
*$C$* è la costante di Weber.

Quindi, nella visione, la legge afferma che la differenza minima di luminanza percepibile aumenta in proporzione alla luminanza dello sfondo.

==== Just Noticeable Difference (JND)

La differenza minima necessaria per percepire un cambiamento viene chiamata *differenza appena distinguibile* (JND, *Just Noticeable Difference*).

Nel nostro esperimento, $Δ L_(J N D)$ rappresenta la differenza di luminanza tra lo stimolo e lo sfondo necessaria affinché un osservatore percepisca una differenza. Convenzionalmente, la soglia viene spesso definita come il livello al quale la differenza viene rilevata nel 50% delle prove.

Se variamo la luminanza dello sfondo e misuriamo ogni volta la JND, osserviamo che $Δ L_(J N D)$ tende ad aumentare all'aumentare di $L_B$.

In altre parole:

#align(center,
$Δ L_(J N D) ∝ L_B$
)

e quindi:

#align(center,
$(Δ L_(J N D)) / L_B = C$
)

==== Limiti della legge di Weber

La legge di Weber è una legge empirica: descrive bene la percezione solo entro determinati intervalli di intensità dello stimolo.

Nella visione, tende a non essere valida alle luminanze estremamente basse o estremamente elevate:

- A luminanze molto basse, i meccanismi della visione operano in condizioni in cui la relazione di Weber non descrive adeguatamente la sensibilità;
-  Aa luminanze molto elevate, possono intervenire fenomeni come l'abbagliamento, che modificano la percezione.

Pertanto, la legge di Weber non deve essere interpretata come una relazione valida in ogni condizione, ma come un'approssimazione della sensibilità percettiva in un determinato intervallo di intensità.

==== Differenza tra legge generale e applicazione alla visione

La legge generale di Weber esprime un principio percettivo valido per diverse modalità sensoriali:

#align(center,
$(Δ I) / I = K$
)

Nella visione, invece, la stessa relazione viene applicata agli stimoli luminosi e l'intensità viene espressa attraverso la luminanza:

#align(center,
$(Δ L) / L_B = C$
)

La differenza, quindi, non è nella struttura della legge, ma nel modo in cui viene definita l'intensità dello stimolo. Nel caso della visione, l'intensità fisica rilevante è la luminanza.

La legge di Weber permette dunque di descrivere la sensibilità dell'osservatore alle variazioni relative di luminanza: ciò che conta non è soltanto quanto cambia la luminanza, ma quanto è grande il cambiamento rispetto alla luminanza di fondo.

==== Legge di Stevens

La *legge di Stevens* descrive la relazione tra l'intensità fisica dello stimolo e la *scala della sensazione percepita*:

#align(center,
$S = K I^a$
)

#figure(
image("images/stevens.png", width: 50%),
caption: [La legge di Stevens descrive la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita..]
)

incrementi costanti dell'intensità fisica dello stimolo non producono necessariamente incrementi costanti nella sensazione percepita. L'andamento della relazione dipende dal valore dell'esponente $a$:

- se $a < 1$  , la sensazione cresce più lentamente dell'intensità fisica;
- se $a = 1$  , la sensazione cresce proporzionalmente all'intensità fisica;
- se $a > 1$  , la sensazione cresce più rapidamente dell'intensità fisica.

Pertanto, osservando l'immagine sottostante:

#figure(
image("images/weber_vs_stevens.png", width: 80%),
caption: [
Confronto tra la legge di Weber e la legge di Stevens: la legge di Weber descrive la relazione tra l'intensità dello stimolo e la soglia differenziale, mentre la legge di Stevens descrive la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita.
]
)

consideriamo un monitor che emette livelli di intensità luminosa costanti. Tuttavia, incrementi costanti dell'intensità fisica dello stimolo non producono incrementi costanti nella sensazione percepita.

Come osserviamo nei primi livelli di intensità, la legge di Stevens mostra che la sensazione cresce linearmente e in maniera costante con l'incremento dell'intensità della luce, passando dal nero, a un grigio scuro, a un grigio medio, a un grigio chiaro e, infine, al bianco.

In questo caso, è stato perso uno step di intensità fisica dello stimolo: il colore grigio ancora più chiaro non è stato percepito dall'occhio umano.

Qui la legge di Stevens mostra che la sensazione cresce più lentamente rispetto all'intensità fisica dello stimolo e, di conseguenza, l'occhio umano non percepisce il cambiamento di colore.

Il motivo è dovuto al campionamento dell'immagine di partenza, in quanto l'immagine, oltre a mostrarci i colori percepiti dall'occhio umano in relazione al focus del nostro campionamento, ossia rispetto a come abbiamo scelto di campionare l'immagine, mostra anche la curva di sensibilità percettiva dell'occhio umano alla brillantezza.

La seconda palette di colori percepiti è stata ottenuta considerando immagini con un campionamento più ampio, effettuato in relazione alla curva di sensibilità percettiva non lineare. Questo ha permesso di catturare correttamente le diverse intensità di brillantezza che portano l'occhio umano a distinguere correttamente $7$ colori differenti, rispetto ai $6$ colori percepiti nella prima palette di colori.

Con la *Gamma correction* si gestisce la non linearità della percezione.
=== Leggi a confronto

La *legge di Weber* riguarda la capacità di discriminare due stimoli che differiscono per intensità. Essa stabilisce che la minima differenza di intensità percepibile, indicata con $Delta I$, è proporzionale all'intensità dello stimolo di riferimento $I$, dove invece la *legge di Stevens* descrive la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita secondo una legge che diventa lineare o non lineare a seconda del valore dell'esponente $a$.

Di conseguenza, al crescere dell'intensità dello stimolo, è necessario un incremento assoluto sempre maggiore per percepire una differenza. Ad esempio, nel caso della luminanza, una piccola variazione può essere percepibile quando la luminanza di riferimento è bassa, mentre per una luminanza più elevata è necessario un incremento maggiore per rilevare la stessa differenza percettiva relativa.

Nel caso della *luminanza*, è quindi necessario distinguere la grandezza fisica dello stimolo, cioè la luminanza, dalla sensazione soggettiva di luminosità. La legge di Stevens può descrivere la relazione tra queste due grandezze attraverso una funzione di potenza, mentre la legge di Weber descrive la capacità di discriminare differenze di luminanza attraverso la soglia differenziale.

Tuttavia come visto in precedenza, la risposta dell'occhio umano alla brillantezza non è lineare. Questo significa che la percezione della luminosità non aumenta in modo proporzionale all'aumento della luminanza fisica, ma segue un andamento più complesso.

In sintesi, la *legge di Weber* riguarda la discriminazione tra stimoli, mentre la *legge di Stevens* riguarda la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita. Le due leggi descrivono quindi aspetti diversi della relazione tra stimolo fisico e percezione.

== After image

L'effetto *afterimage* (immagine residua) si verifica quando un oggetto viene osservato per un certo periodo di tempo e successivamente rimosso dal campo visivo. Anche dopo la sua rimozione, l'occhio continua per un breve periodo a percepire un'immagine residua dell'oggetto.

Questo fenomeno è dovuto principalmente all'**adattamento cromatico**: osservando a lungo una scena, i fotorecettori dell'occhio riducono progressivamente la propria sensibilità ai colori predominanti, adattandosi alla stimolazione ricevuta.

=== Afterimage negativa

Si supponga di osservare attentamente la bandiera in figura, mantenendo gli occhi fissi per almeno 30 secondi sul pallino nero al centro della bandiera:

#figure(
image("images/flag.png", width: 37%),
caption: [Bandiera con pallino nero al centro]
)

Successivamente, osservando una superficie bianca:

#figure(
image("images/bianco.png", width: 45%),
caption: [Superficie bianca]
)

l'occhio si è adattato ai colori predominanti della bandiera. Di conseguenza, i fotorecettori che rispondono maggiormente a tali colori risultano temporaneamente meno sensibili, mentre la risposta relativa ai colori **complementari** diventa predominante.

Si percepisce quindi un'immagine residua costituita dai **colori complementari** rispetto a quelli presenti nella bandiera originale. Questo fenomeno è detto **afterimage negativa**.

L'occhio tende quindi a bilanciare la percezione dei colori, compensando l'adattamento cromatico e producendo un'immagine residua che appare come un negativo della scena osservata, così da rendere in qualche modo neutra, la percezione visiva dei colori.

=== Afterimage positiva

Lo stesso meccanismo può essere applicato a un immagine che presenta un errato bilanciamento del colore volontario, dove a metà immagine di destra ha una color correction errata che mostra più azzurro, e a sinistra una color correction errata che mostra più giallo:
#figure(
image("images/casa.png", width: 40%),
caption: [Casa con color correction errata: a sinistra più giallo, a destra più azzurro.]
)
se ora si osserva questa immagine per almeno 30 secondi, che presenta a metà immagine di destra solo azzurro, e a sinistra solo giallo:
#figure(
image("images/giallo_blu.png", width: 40%),
caption: [Immagine metà azzurra, meta gialla.]
)
e si torna a osservare l'immagine con la casa, magicamente l'occhio percepisce la casa con i colori corretti, come se fosse stata applicata una color correction corretta, e non più con la color correction errata. Questo fenomeno è detto **afterimage positiva**.

=== Applicazioni pratiche dell'afterimage
Questo fenomeno è un problema per la visione dei colori di sensori meccanici come può essere una fotocamera digitale, ma questo problema può tranqullamente sistemato usando un software di post-processing che corregge la color correction errata, oppure usando un software di color grading che corregge la color correction errata.

Tuttavia, sistemi autonomi di visione artificiale, come può essere un robot, non possono correggere la color correction errata se il problema non viene preso in considerazione in fase di progettazione, e quindi il fenomeno dell'afterimage può essere un problema per la visione dei colori di sensori meccanici come può essere una fotocamera digitale.

In ambito agricolo, ad esempio, un robot che deve riconoscere frutti maturi da frutti acerbi, se non viene progettato correttamente, può avere problemi di percezione dei colori dei frutti a causa dell'afterimage, e quindi può confondere frutti maturi con frutti acerbi. Siccome il modello è stato addestrato con immagini di frutti maturi e acerbi in presenza di luce artificiale sempre uguale, se il robot non è progettato correttamente, può confondere frutti maturi con frutti acerbi a causa dell'afterimage dovuto ai cambiamenti di orario e quindi dell'intensità e colore della luce solare naturale, e quindi può commettere errori di percezione dei colori dei frutti.

== Descrizione del colore in termini psicologici (soggettivi)

- *Hue (tinta):* attributo della sensazione visiva secondo cui un'area osservata appare simile a uno o a una combinazione, secondo opportune proporzioni, di due dei seguenti colori percepiti: rosso, giallo, verde, blu.

- *Lightness (chiarezza):* attributo del colore secondo cui si giudica la brillanza di un'area rispetto ad un'area similmente illuminata che appare bianca.

- *Colorfulness:* pienezza della sensazione visiva secondo cui un'area appare più o meno ricca della sua tinta. Spesso viene impropriamente chiamata *saturation (saturazione)*.

*Hue, Lightness* e *Colorfulness* sono grandezze psicologiche e non hanno associata alcuna metrica.

== Contrasto simultaneo
La percezione di aree di colore uguali sono influenzate da aree di colore circostanti. Questo fenomeno è noto come *effetto di contrasto simultaneo*.

Le immagini che seguono presentano vari effetti visivi dovuti al contrasto simultaneo, in cui la percezione del colore di un'area è influenzata dai colori circostanti:

#figure(
image("images/CS_1.png", width: 50%),
caption: [I quadrati interni hanno tutti lo stesso colore, ma il cambiamento di colore dello sfondo ne fa cambiare la percezione visiva, rendendoli di colori diversi.]
)

#figure(
image("images/CS_2.png", width: 35%),
caption: [I quadrati interni hanno tutti lo stesso colore, ma se lo sfondo di avvicina troppo al colore del quadrato, esso appare quasi identico allo sfondo in quanto quello è il suo colore effettivo. Se messo su sfondo scuro si schiarisce, su sfondo bianco appare più scuro.]
)

#figure(
image("images/CS_3.png", width: 40%),
caption: [Colori di sfondo complementari fanno apparire diverso il colore dei quadrati interni, seppue di colori uguali.]
)

#figure(
image("images/CS_4.png", width: 40%),
caption: [Colori di sfondo diversi fanno apparire uguali i colori dei quadrati interni, seppue di colori diversi.]
)

#figure(
image("images/CS_5.png", width: 60%),
caption: [Il contesto spaziale influisce sulla percezione del colore.]
)

#figure(
image("images/CS_6.png", width: 40%),
caption: [Il contesto spaziale influisce sulla percezione del colore.]
)

Quando si progettano i sistemi è essenziale valutare come i colori inducano altri colori, il blu per esempio induce il giallo, il rosso induce il verde, e così via. 
#figure(
image("images/CS_7.png", width: 100%),
caption: [Tabella e la sua manifestazione visiva: i colori circostanti influenzano la percezione dei colori.]
)