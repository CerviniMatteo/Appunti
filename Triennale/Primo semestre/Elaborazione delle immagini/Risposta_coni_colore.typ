= Risposta dei coni ai diversi colori

Nel nostro sistema visivo, la sensibilità dell'occhio umano ha un range che passa per il **blu** (circa 400 nm), il **verde** (circa 550 nm) e il **rosso** (circa 700 nm).

Siccome i grafici della sensibilità ai vari colori sono normalizzati, le curve delle varie distribuzioni spettrali si incontrano in certi punti, ed è impossibile eccitare solo un tipo di cono. La curva grigia rappresenta il chiaro/scuro, ossia la sensibilità dell'occhio umano alla luce del giorno/notte.
#figure(
image("images/sensibilità_coni.png", width: 75%),
caption: [Sensibilità spettrale dei tre tipi di coni dell'occhio umano.]
)

Il **blu appare più scuro** rispetto al verde perché l'occhio umano è meno sensibile alle lunghezze d'onda del blu. Infatti, la massima sensibilità visiva si trova intorno ai **555 nm**, nella regione del verde-giallo. A parità di energia, quindi, una luce blu viene percepita come meno luminosa.

== Formazione dell'immagine
Siccome le curve di sensibilità non sono costanti, ma hanno un andamento a campana, un certo stimolo che raggiunge i coni **M (verdi)** con un'intensità bassa, ma vicino al massimo della curva, può produrre la stessa risposta di uno stimolo più intenso posto ai margini della curva, dove la sensibilità del cono è minore:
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

Una volta integrate, **l'energia che passa è proporzionale all'area sotto la curva di sensibilità del relativo cono**. Le tre risposte producono **tre segnali elettrici**:

#align(center,
  $rho_i = integral E(lambda) times R(lambda) times S_i(lambda) dif lambda$
)

che vengono inviati al cervello, il quale interpreta la loro combinazione come un colore specifico.
#figure(
image("images/formazione_immagine.png", width: 74%),
caption: [Formazione dell'immagine a colori nell'occhio umano.]
)

== Metameria
Date 3 diverse distribuzioni spettrali di energia, esse possono produrre la stessa risposta nei coni dell'occhio umano. In questo caso, le tre distribuzioni spettrali sono dette **metameriche**.

Le 3 distribuzioni in figura:
#figure(
image("images/metameria.png", width: 74%),
caption: [Tre distribuzioni spettrali di energia diverse che producono la stessa risposta nei coni dell'occhio umano.]
)
eccitano in modo identico i coni, e sono quindi indistinguibili per l'occhio umano, anche se sono completamente diverse tra loro.

Queste distribuzioni sono dette **metameriche** e il fenomeno è detto **metamerismo**. In altre parole, il metamerismo è la condizione in cui sorgenti luminose diverse producono la stessa percezione del colore nell'occhio umano.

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

== Adattamento alla luce e al buio