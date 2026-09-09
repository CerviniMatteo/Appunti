= La luce 
Come si descrive l'effetto che una data distribuzione spettrale ha su un osservatore? La risposta è data dalla funzione di sensibilità spettrale dell'occhio umano, che descrive la risposta dell'occhio alla luce in funzione della lunghezza d'onda. La sensibilità spettrale dell'occhio umano varia con la lunghezza d'onda della luce, e può essere rappresentata da una curva che mostra la risposta relativa dell'occhio a diverse lunghezze d'onda.

== Brightness
La brillanza è un attributo della sensazione visiva che descrive la percezione della quantità di luce emessa o riflessa da una superficie. 
Si può giudicare la brillanza sia per colori isolati, che per colori non isolati e si esprime cn gli aggettivi fioco, debole, intenso, abbagliante, luminoso, lucente, brillante, splendete, ... 

La brillanza dipende dalle condizioni di visione. Per esempio la luce di una motocicletta di notte appare di elevata brillanza, di giorno la brillanza appare molto minore. La brillanza dipende anche dalla lunghezza d'onda della luce, e può essere influenzata da fattori come la saturazione del colore e la luminosità dell'ambiente circostante.

== Luminosità
Il termine luminosità non è un termine tecnico, non è un termine della colorimetria nè della fotometria, ma del linguaggio comune. 

Scientificamente è meglio espressa da uno dei seguenti attributi:
- Luminanza: è una grandezza fotometrica misurabile
- Brillanza: è un attributo della percezione visiva secondo il quale un'area appare emettere o riflettere più o meno luce
- Chiarezza: è un attributo del colore secondo cui si giudica la brillanza di un'area rispetto ad un'area similarmente illuminata che appare bianca.

La relazione tra luminanza e brillanza/chiarezza non è lineare.

== Fotometria
Una radiazione elettromagnetica come viene percepita da un osservatore umano?

la valutazione visiva di uno stimolo radiometrico è oggetto della fotometria. 

La funzione di efficacia luminosa spettrale relativa:
#align(center,
  $V(lambda)$
)
valuta la sensibilità alle radiazioni elettromagnetiche dell'oservatore mano medio.

#figure(
image("images/spettro_elettro.png", width: 80%),
caption: [Spettro elettromagnetico, con evidenziata la banda visibile.],
)

La funzione di efficacia luminosa spettrale è stata misurata sperimentalmente su un campione di soggetti umani e ottenuta come media dei valori rilevati.

== Tipi di visione
L'occhio umano può percepire la luce in diverse condizioni di illuminazione, e la sua sensibilità spettrale varia a seconda della quantità di luce presente. In generale, si distinguono tre tipi di visione:
- Visione fotopica: 
  + Avviene in condizioni di luce intensa:
    #align(center, text[Illuminamento > 50 lux])
    ed è mediata principalmente dai coni, che consentono la visione dei colori.
  + La sensibilità spettrale dell'occhio è indipendente dal livello di illuminamento 
  + Processo visivo governato dai coni
  + Visione tricoromatica, con tre tipi di coni sensibili a diverse lunghezze d'onda della luce (rosso, verde e blu).
- Visione scotopica:
  + Avviene in condizioni di luce bassa:
    #align(center, text[Illuminamento < 0.05 lux fino a 3 microlux])
  + Processo visivo governato dai bastoncelli
  + Percezione dei colori assente

- Visione mesopica:
  + Avviene in condizioni di luce intermedia, tra la visione fotopica e quella scotopica:
    #align(center, text[Illuminamento < 50 lux fino a 0.05 lux])
  + La visione dei colori dipende dal livello di illuminamento e dalla lunghezza d'onda della luce, con una maggiore sensibilità ai colori blu e verde rispetto ai colori rossi.

== Efficacia luminosa spettrale

L'*efficacia luminosa spettrale* $K(lambda)$ descrive quanto efficacemente una radiazione di una determinata *lunghezza d'onda* $lambda$ viene percepita dall'occhio umano in termini di luminosità.

Si può esprimere come:

$ K(lambda) = K_m V(lambda) $

dove:

- *$K(lambda)$* → efficacia luminosa spettrale, espressa in $mat("lm/W")$;
- *$V(lambda)$* → funzione di efficienza luminosa spettrale relativa, adimensionale;
- *$K_m$* → efficacia luminosa massima;
- *$lambda_m$* → lunghezza d'onda alla quale l'occhio ha la massima sensibilità.

=== Efficacia luminosa massima

Per la *visione fotopica*:

$ K_m = 683 mat("lm/W") $

È il valore massimo dell'efficacia luminosa. Si raggiunge alla lunghezza d'onda:

$ lambda_m = 555 mat("nm") $

Quindi, a *555 nm*, una radiazione monocromatica produce la massima sensazione di luminosità a parità di potenza radiativa.

#figure(
image("images/efficacia_luminosa.png", width: 80%),
caption: [Efficacia luminosa spettrale $K(lambda)$ in funzione della lunghezza d'onda $lambda$.],
)


== Lunghezza d'onda di massima sensibilità
La lunghezza d'onda di massima sensibilità dell'occhio umano è di circa: $ lambda_m = 555 mat("nm") $

che corrisponde alla regione *giallo-verde* dello spettro visibile. A questa lunghezza d'onda, l'occhio umano percepisce la massima luminosità per una data quantità di energia radiante.

Pertanto:

$ K(555) = K_m V(555) = 683 dot 1 = 683 mat("lm/W") $

Mentre allontanandosi da $555 mat("nm")$, $V(lambda)$ diminuisce e quindi diminuisce anche $K(lambda)$.

*In pratica, per ricordarlo:*

$ 
K(lambda) =
underbrace(K_m, "683 lm/W")
underbrace(V(lambda), "sensibilità relativa")
$

con *massimo a* $lambda_m = 555 mat("nm")$. 

Questo è il motivo per il quale la mela verde, seppure presentando una riflettanza elevata alle lunghezze d'onda oltre i $700 mat("nm")$, appare verde e non rossa: **l'occhio umano è molto poco sensibile a tali lunghezze d'onda**, che si trovano al limite superiore dello spettro visibile e oltre.

**== Curve di efficienza luminosa**

Le *curve di efficienza luminosa* descrivono la sensibilità dell'occhio umano alle diverse lunghezze d'onda in condizioni di illuminazione differenti.

In particolare, si distinguono due curve:

* **visione fotopica** $V(lambda)$: descrive la sensibilità dell'occhio in condizioni di **illuminazione elevata**, quando prevale l'attività dei coni;
* **visione scotopica** $V'(lambda)$: descrive la sensibilità dell'occhio in condizioni di **illuminazione molto bassa**, quando prevale l'attività dei bastoncelli.

#figure(
image("images/curve_efficienza_lum.png", width: 80%),
caption: [Curve di efficienza luminosa per la visione fotopica e scotopica.]
)

Osservando le curve si nota che il **valore di picco della sensibilità si trova a lunghezze d'onda diverse** nei due tipi di visione:

* nella **visione fotopica**, il massimo si trova a circa $555 mat("nm")$, nella regione giallo-verde;
* nella **visione scotopica**, il massimo si trova a circa $507 mat("nm")$, nella regione blu-verde.

Questo spostamento della massima sensibilità verso lunghezze d'onda più corte passando dalla visione fotopica a quella scotopica è noto come **effetto di Purkinje**.

In condizioni di scarsa illuminazione, quindi, l'occhio diventa relativamente più sensibile alle lunghezze d'onda **blu-verdi** e meno sensibile a quelle **rosse**.

#box(
inset: 10pt,
[
*Effetto di Purkinje:* passando da condizioni di illuminazione elevata a condizioni di scarsa illuminazione, la massima sensibilità dell'occhio si sposta da circa $555 mat("nm")$ a circa $507 mat("nm")$.
]
)

*Digressione: mela verde e mela rossa*

Un esempio utile per comprendere il ruolo della sensibilità spettrale dell'occhio è il confronto tra una **mela verde** e una **mela rossa**.

Una **mela verde** presenta una riflettanza elevata nella regione del verde dello spettro visibile. Può inoltre presentare una riflettanza molto elevata alle lunghezze d'onda superiori a $700 mat("nm")$, ma questa radiazione appartiene al **vicino infrarosso**, al quale l'occhio umano è praticamente insensibile. Per questo motivo la mela appare verde e non assume il colore associato alla radiazione infrarossa.

Analogamente, una **mela rossa** presenta una riflettanza elevata nella regione delle **lunghezze d'onda rosse**, tipicamente verso la parte superiore dello spettro visibile. In questo caso, però, tali lunghezze d'onda rientrano ancora nella regione percepibile dall'occhio umano e contribuiscono quindi alla sensazione di colore rosso.

Il colore percepito non dipende quindi esclusivamente dalla quantità di luce riflessa dall'oggetto, ma dal **prodotto tra lo spettro della luce incidente, la riflettanza dell'oggetto e la sensibilità spettrale dell'occhio**.

In particolare, la radiazione proveniente dall'oggetto è proporzionale a:

$ E(lambda) R(lambda) $

mentre la risposta visiva dipende anche dalla funzione di efficienza luminosa $V(lambda)$. Di conseguenza, una lunghezza d'onda fortemente riflessa non produce necessariamente una forte sensazione luminosa se l'occhio presenta una bassa sensibilità a quella regione dello spettro.

== Fotometria
Ad ogni grandezza radiometria corrisponde una grandezza fotometrica pesata dalla funzione di efficienza luminosa spettrale relativa $V(lambda)$.

Essendo $V(lambda)$ uguale a zero al di fuori del campo visibile(380-780nm), le grandezze fotometriche sono definite solo per la radiazione visibile.

Per convenzione, nelle *grandezze fotometriche* si utilizza il pedice v (*visivo*) anziché il pedice e (*energetico*), utilizzato invece per le corrispondenti grandezze radiometriche.

Definiamo due flussi:
+ Flusso radiante:
#align(center, 
$Phi_e(lambda) = (d Q_e(lambda))/(d t)$
)
+ Flusso luminoso:
#align(center, 
$Phi_v(lambda) = Q_e(lambda) dot V(lambda)$
)

e le grandezze integrali:
+ Radianza:
  #align(center,
    $L_e(lambda) = (d^2 Phi_e(lambda))/(d omega d A d cos theta)$
    )
    e la radienza totale:
    #align(center,
    $L_e = integral L_e(lambda) d lambda$
    ) 

+ Luminanza:
  #align(center,
  $L_lambda(lambda) = V(lambda) dot L_e (lambda)= V(lambda) dot (d^2 Phi_e(lambda))/(d omega d A d cos theta)$
  )

    e la luminanza totale:
  #align(center,
  $L_e = integral_380^780 L_v(lambda) d lambda$
  ) 

  #figure(
image("images/grandezze_integrali.png", width: 49%),
caption: [Rappresentazione delle grandezze integrali.],
)