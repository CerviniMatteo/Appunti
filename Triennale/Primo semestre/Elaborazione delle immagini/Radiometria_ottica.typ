= Radiometria e Proprietà Ottiche

== Radiometria

Ai fini dello studio della interazione con la materia, si considera la luce come una radiazione elettromagnetica, e si definiscono alcune grandezze fisiche che ne descrivono le proprietà. La *radiometria* è la branca della fisica che si occupa della misura della radiazione elettromagnetica, indipendentemente dalla sua percezione visiva. Essa studia il trasferimento di energia radiante tramite un insieme di grandezze fisiche scalari (ovvero non vettoriali). Queste grandezze sono funzioni della lunghezza d'onda $lambda$ (spettri).

== Rifrazione

Nel vuoto la velocità della luce è costante e pari a $c approx 3 dot 10^8 "m/s"$. Quando la luce attraversa un mezzo trasparente, come l'acqua o il vetro, la sua velocità diminuisce e dipende dalle proprietà del mezzo stesso. L'indice di rifrazione $n$ di un mezzo è definito come il rapporto tra la velocità della luce nel vuoto e la velocità della luce nel mezzo:

$ n = c / v $

La rifrazione è la deviazione subita da un'onda che ha luogo quando questa passa da un mezzo ad un altro nel quale la sua velocità di propagazione è diversa.

== Grandezze radiometriche fondamentali

Le grandezze spettrali viste sono funzioni della lunghezza d'onda $lambda$. Spesso nelle misure e applicazioni industriali si usano piuttosto i valori totali in cui si considera la quantità di energia a prescindere dalla composizione spettrale.

La radianza è:

$ L_e = integral_lambda L_e (lambda) dif lambda $

L'*energia totale (o raggiante) $Q$* corrisponde all'energia che arriva sul ricevitore e che si misura in Joule.

Il *flusso raggiante $F$* è dato dal rapporto tra l'energia totale $Q$ e il tempo necessario al corpo per ricevere una tale energia e si misura in Watt (W).

$ F = Q / (Delta t) $

L'*irraggiamento (o irradianza) $E$* è il rapporto tra il flusso raggiante che arriva su una certa superficie e la superficie stessa e si misura in $"Watt"\/"m"^2$.

$ E = F / A $

L'*intensità radiante $I$* si riferisce ad una sorgente puntiforme e ne caratterizza l'emissione in una determinata direzione. È definita come il rapporto tra il flusso raggiante in un certo angolo solido attorno a una certa direzione e l'angolo solido stesso. Si misura in $"W"\/"Steradianti"$.

$ I = (dif F) / (dif Omega) $

La *radianza $L$* caratterizza invece l'emissione di una sorgente estesa. La radianza in un determinato punto $P$ di una superficie che emette in una data direzione è il rapporto tra l'intensità di radiazione in quella direzione emessa da un elemento $dif S$ di superficie intorno a $P$ e il valore $dif S$ dello stesso. Si misura in $"Watt"\/("Sr" dot "m"^2)$.

$ L = (dif I) / (dif S dot cos theta) = (dif^2 F) / (dif S dot cos theta dot dif Omega) $

Il *flusso raggiante $F$* (o potenza radiante) rappresenta la quantità di energia radiante emessa, trasferita o ricevuta nell'unità di tempo.

È definito matematicamente come la derivata dell'energia totale $Q$ rispetto al tempo $t$, si misura in Watt (W) ed è una grandezza scalare:

$ F = (dif Q) / (dif t) $

Nel caso in cui l'energia venga emessa o ricevuta in modo uniforme nel tempo, la formula si semplifica nel rapporto diretto:

$ F = Q / (Delta t) $

== Sorgenti non monocromatiche

Alcune sorgenti luminose, come il sole o le lampade a incandescenza, emettono radiazione su un ampio intervallo di lunghezze d'onda. Queste sorgenti sono dette *non monocromatiche* e la loro emissione può essere descritta mediante una curva spettrale, che mostra la distribuzione dell'energia emessa in funzione della lunghezza d'onda:

#figure(
  image("images/sorgenti_non_mono.png", width: 70%),
  caption: [Esempio di curva spettrale di una sorgente luminosa non monocromatica, che mostra la distribuzione dell'energia emessa in funzione della lunghezza d'onda.],
)

== Riflettanza
Come si descrive la superficie di un oggetto che è colpita, quindi interagisce, con la radiazione elettromagnetica? La riflettanza è una grandezza fisica che descrive la capacità di una superficie di riflettere la radiazione incidente. Essa dipende dalle proprietà del materiale e dalla sua struttura superficiale.

Dove R($lambda$) è una funzione della lunghezza d'onda e rappresenta la percentuale di radiazione riflessa rispetto a quella incidente. La riflettanza può variare in funzione della lunghezza d'onda, e quindi può essere rappresentata mediante una curva spettrale che mostra la riflettanza in funzione della lunghezza d'onda:
#figure(
  image("images/curva_spettrale.png", width: 50%),
  caption: [Esempio di curva spettrale di una sorgente luminosa, che mostra la distribuzione dell'energia emessa in funzione della lunghezza d'onda.],
)
Assumendo che la luce che viene emessa dalla sorgente sia bianca, quindi composta da tutte le lunghezze d’onda dello spettro visibile, vediamo come rispondono una mela e un imputo alla riflettanza della luce, e  quale colore percepito dall’occhio umano:
#figure(
  align(center,
    stack(
      spacing: 2em,
      image("images/mela_imbuto.png", width: 59%),
      image("images/spettro_mela_imbuto.png", width: 60%),
    )
  ),
  caption: [
    Esempio di riflettanza di una mela e di un imbuto, con le rispettive
    curve spettrali che mostrano la riflettanza in funzione della
    lunghezza d'onda.
  ],
)
Guardando il grafico della riflettanza della mela, vediamo che nella zona compresa tra circa **550 e 400 nm**, corrispondente alle lunghezze d’onda dal verde scuro al blu, fino al violetto, la luce viene **fortemente assorbita**. Al contrario, nella regione del verde acceso viene **parzialmente riflessa**, mentre nella regione compresa tra circa **630 e 670 nm**, corrispondente all’arancione, viene **abbastanza assorbita**, per poi essere **abbastanza ben riflessa** dopo i 680 nm e **totalmente riflessa** dopo i 700 nm. Nella regione del rosso, quindi, la riflettanza è molto elevata, indicando che una grande parte della luce rossa viene riflessa.

L'assorbimento della lunghezza d'onda dal blu in poi ci fa capire il perchè la mela non appaia blu, ma il fatto che il rosso venga totalmente riflesso non ci fa, per ora, capire perchè la mela appaia di colore verde acceso.



=== Componente speculare

Inoltre, sia sulla mela che sulla brocca ci sono alcune zone caratterizzate da un **alto riflesso bianco**. Questa è detta **componente speculare**.

La componente speculare è la parte della luce che viene **riflessa direttamente dalla superficie dell'oggetto**, senza essere diffusa. Questo fenomeno è dovuto alla **legge della riflessione**, secondo la quale l'angolo di riflessione è uguale all'angolo di incidenza.

Questa componente è responsabile dei riflessi brillanti e lucidi che si osservano sulle superfici lisce e lucide.

=== Componente diffusa

La componente diffusa, invece, è la parte della luce che viene **diffusa in tutte le direzioni** a causa delle irregolarità della superficie dell'oggetto. Questa componente è responsabile del colore percepito dell'oggetto e della sua luminosità complessiva.

=== Combinazione delle componenti
Come vediamo dall'immagine sotto, la componente speculare ha un angolo di riflessione uguale all'angolo di incidenza, mentre la componente diffusa viene riflessa in tutte le direzioni. La combinazione di queste due componenti determina l'aspetto visivo dell'oggetto e il colore percepito dall'occhio umano.

#figure(
image("images/riflettanza.png", width: 60%),
caption: [Esempio delle componenti emesse e riflesse della luce su una superficie, con la componente speculare e diffusa evidenziata.],
)

Le riflessioni interne all'oggetto, in base al tipo di materiale e alla sua struttura, possono influenzare la quantità di luce riflessa e diffusa. Nel caso della riflessione diffusa, la luce può penetrare all'interno dell'oggetto e interagire con il materiale: alcune lunghezze d'onda vengono assorbite, mentre altre vengono riflesse e riemesse verso l'esterno. Il colore della luce che fuoriesce dipende quindi dalle lunghezze d'onda che non sono state assorbite dal materiale.

Come mostra infatti la figura, gli oggetti presenti all'interno della superficie in analisi sono gialli e la **riflessione diffusa presenta quindi un colore giallastro**.

=== Relazione fra le caratteristiche della superficie e l'apparenza del colore
Prendiamo una vecchia fotografia stampata su carta lucida, che presenta una pellicola di plastica trasparente sopra la carta fotografica. La luce che colpisce la superficie della fotografia viene in parte **riflessa dalla pellicola** e in parte **trasmessa attraverso di essa**, raggiungendo la carta fotografica sottostante. La luce che raggiunge la carta fotografica viene assorbita e diffusa, e una parte di essa viene riflessa nuovamente verso l'esterno, attraversando a sua volta la pellicola.

#figure(
image("images/incidenza.png", width: 50%),
caption: [Esempio di come l'angolo di incidenza della luce influisce sulla riflessione speculare e diffusa, e quindi sull'apparenza del colore percepito.],
)


Se la pellicola viene rimossa, la luce che colpisce direttamente la carta fotografica viene assorbita e diffusa, e una parte di essa viene riflessa nuovamente verso l'esterno. In questo caso, la luce riflessa dalla carta fotografica ha caratteristiche diverse rispetto a quella riflessa dalla pellicola, e di conseguenza **l'apparenza complessiva della fotografia cambia**.

#figure(
image("images/lucidezza.png", width: 70%),
caption: [Esempio di come la presenza di una pellicola lucida sopra una fotografia può influenzare l'apparenza del colore percepito.],
)

Il nostro cervello percepisce un colore caratterizzato da una determinata **tinta** e da un certo livello di **saturazione**. Se il colore è poco saturo, il nostro cervello lo percepisce come più vicino al grigio; al contrario, se il colore è molto saturo, viene percepito come più **puro e vivido**.

La **saturazione** è quindi una misura della purezza del colore e dipende anche dal rapporto tra la luce diffusa e la luce riflessa specularmente. Una superficie lucida, come la pellicola sopra la fotografia, può aumentare la componente speculare e modificare la saturazione del colore percepito, rendendolo apparentemente **meno saturo e meno vivido**. Al contrario, una superficie opaca permette alla componente diffusa di predominare, facendo percepire maggiormente il colore dell'oggetto.

=== Riflettanza e colore percepito
La riflettanza di un oggetto determina il colore percepito dall'occhio umano.

L'immagine mostra la relazione tra la lunghezza d'onda della luce e il colore percepito dall'occhio umano. La luce con lunghezze d'onda comprese tra circa 400 e 700 nm viene percepita come colori diversi, che vanno dal violetto al rosso. La riflettanza di un oggetto determina quali lunghezze d'onda vengono riflesse e quindi quali colori vengono percepiti.

#figure(
image("images/colori_lunghezza_onda.png", width: 100%),
caption: [Tabella che mostra la relazione tra lunghezza d'onda della luce e colore percepito dall'occhio umano.],
)
