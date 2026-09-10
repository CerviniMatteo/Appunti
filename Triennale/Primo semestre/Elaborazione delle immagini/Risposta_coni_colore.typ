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
image("images/adatatmento_luce.png", width: 50%),
caption: [Adattamento alla luce e al buio: l’occhio si adatta a un determinato livello di luminosità, e non funziona contemporaneamente sull’intera gamma dei livelli di luce.]
)

=== Adattamento cromatico

* Permette al sistema visivo di *neutralizzare le dominanti di colore* presenti nell’illuminazione.
* È un meccanismo associato ai *fotorecettori*.
* Anche questo adattamento *non è istantaneo*.
* Richiede circa *40–50 secondi*.
* Può avere anche una* componente cognitiva.

#figure(
image("images/adattamento_cromatico.png", width: 70%),
caption: [Adattamento cromatico: il sistema visivo si adatta ai diversi colori di luce.]
)

È l’abilità del sistema visivo umano di compensare il colore dell’illuminazione
preservando approssimativamente l’apparenza dell’oggetto.

*Adattamento alla luce e al buio →* riguarda l’*intensità della luce*

*Adattamento cromatico →* riguarda il *colore della luce*

*=== Legge di Weber*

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
image("images/legge\_weber.png", width: 30%),
caption: [Applicazione della legge di Weber alla visione: un punto isolato di luminanza $L$ inserito in uno sfondo uniforme di luminanza $L_B$.]
)

La domanda è: qual è la minima differenza di luminanza necessaria affinché l'osservatore riesca a distinguere il punto dallo sfondo?

Per rispondere, si può variare la luminanza del punto e determinare il minimo incremento che permette di distinguerlo dallo sfondo. Ripetendo l'esperimento con molti osservatori e mediando i risultati, si ottiene la soglia di differenza percepibile.

In questo caso, la legge di Weber diventa:

#align(center,
$C = (Δ L) / L_B$
)

#figure(
image("images/weber.png", width: 35%),
caption: [Applicazione della legge di Weber alla visione: la differenza minima di luminanza percepibile aumenta in proporzione alla luminanza dello sfondo.]
)

dove:

*$L_B$* è la luminanza dello sfondo;
*$Δ L$* è la differenza minima di luminanza necessaria per distinguere il punto dallo sfondo;
*$C$* è la costante di Weber.

Quindi, nella visione, la legge afferma che la differenza minima di luminanza percepibile aumenta in proporzione alla luminanza dello sfondo.

==== Just Noticeable Difference (JND)

La differenza minima necessaria per percepire un cambiamento viene chiamata *differenza appena distinguibile* (JND, *Just Noticeable Difference*).

Nel nostro esperimento, $Δ L_(JND)$ rappresenta la differenza di luminanza tra lo stimolo e lo sfondo necessaria affinché un osservatore percepisca una differenza. Convenzionalmente, la soglia viene spesso definita come il livello al quale la differenza viene rilevata nel 50% delle prove.

Se variamo la luminanza dello sfondo e misuriamo ogni volta la JND, osserviamo che $Δ L_(JND)$ tende ad aumentare all'aumentare di $L_B$.

In altre parole:

#align(center,
$Δ L_(JND) ∝ L_B$
)

e quindi:

#align(center,
$(Δ L_(JND)) / L_B = C$
)

*==== Limiti della legge di Weber*

La legge di Weber è una legge empirica: descrive bene la percezione solo entro determinati intervalli di intensità dello stimolo.

Nella visione, tende a non essere valida alle luminanze estremamente basse o estremamente elevate:

* a luminanze molto basse, i meccanismi della visione operano in condizioni in cui la relazione di Weber non descrive adeguatamente la sensibilità;
* a luminanze molto elevate, possono intervenire fenomeni come l'abbagliamento, che modificano la percezione.

Pertanto, la legge di Weber non deve essere interpretata come una relazione valida in ogni condizione, ma come un'approssimazione della sensibilità percettiva in un determinato intervallo di intensità.

*==== Differenza tra legge generale e applicazione alla visione*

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

*=== Legge di Stevens*

#figure(
image("images/weber\_vs\_stevens.png", width: 80%),
caption: [Confronto tra la legge di Weber e la legge di Stevens: la legge di Weber descrive la relazione tra l'intensità dello stimolo e la soglia differenziale, mentre la legge di Stevens descrive la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita.]
)

È importante distinguere ciò che descrivono le due leggi.

La *legge di Weber* riguarda la capacità di discriminare due stimoli che differiscono per intensità. Essa stabilisce che la minima differenza di intensità percepibile, indicata con $Delta I$, è proporzionale all'intensità dello stimolo di riferimento $I$:

#align(center,
$(Δ I) / I = K$
)

Di conseguenza, al crescere dell'intensità dello stimolo, è necessario un incremento assoluto sempre maggiore per percepire una differenza. Ad esempio, nel caso della luminanza, una piccola variazione può essere percepibile quando la luminanza di riferimento è bassa, mentre per una luminanza più elevata è necessario un incremento maggiore per rilevare la stessa differenza percettiva relativa.

La *legge di Stevens*, invece, descrive la relazione tra l'intensità fisica dello stimolo e la *magnitudine della sensazione percepita*:

#align(center,
$S = K I^a$
)

In questo caso, incrementi uguali dell'intensità fisica dello stimolo non producono necessariamente incrementi uguali nella sensazione percepita. L'andamento della relazione dipende dal valore dell'esponente $a$:

* se $a < 1$ * , la sensazione cresce più lentamente dell'intensità fisica;
* se $a = 1$ * , la sensazione cresce proporzionalmente all'intensità fisica;
* se $a > 1$ * , la sensazione cresce più rapidamente dell'intensità fisica.

Pertanto, considerando una serie di stimoli con incrementi fisici costanti, la legge di Stevens permette di descrivere come varia la magnitudine della sensazione percepita. La relazione può essere non lineare e, di conseguenza, differenze fisiche uguali possono corrispondere a differenze percettive di ampiezza diversa.

Nel caso della *luminanza*, è quindi necessario distinguere la grandezza fisica dello stimolo, cioè la luminanza, dalla sensazione soggettiva di luminosità. La legge di Stevens può descrivere la relazione tra queste due grandezze attraverso una funzione di potenza, mentre la legge di Weber descrive la capacità di discriminare differenze di luminanza attraverso la soglia differenziale.

In sintesi, la *legge di Weber* riguarda la discriminazione tra stimoli, mentre la *legge di Stevens* riguarda la relazione tra l'intensità fisica dello stimolo e la magnitudine della sensazione percepita. Le due leggi descrivono quindi aspetti diversi della relazione tra stimolo fisico e percezione.

*=== Distribuzione spettrale della luce solare*

La distribuzione spettrale della luce solare non è costante, ma varia in funzione delle condizioni atmosferiche e della posizione del Sole.

In particolare, essa cambia in relazione alla *latitudine*, alla *stagione* e all'*ora del giorno*. Anche le condizioni atmosferiche, come la presenza di nuvole, aerosol e altre particelle nell'atmosfera, possono modificare la distribuzione spettrale della radiazione solare che raggiunge la superficie terrestre.
