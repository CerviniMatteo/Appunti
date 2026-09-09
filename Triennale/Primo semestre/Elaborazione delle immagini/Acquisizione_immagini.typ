= Acquisizione e Tipi di Immagini

== Lo spettro elettromagnetico

Le immagini possono essere ottenute utilizzando praticamente qualsiasi regione dello *spettro elettromagnetico*, a seconda del tipo di sensore utilizzato.

La banda dello spettro elettromagnetico percepibile dal sistema visivo umano corrisponde alla *luce visibile*, che si estende approssimativamente da *400 nm a 700 nm*. Questa rappresenta solamente una piccola porzione dell'intero spettro elettromagnetico.

Al di fuori della luce visibile esistono numerose altre regioni dello spettro che possono essere utilizzate per acquisire immagini, tra cui *ultravioletto, infrarosso, microonde e raggi X*. L'utilizzo di sensori sensibili a diverse regioni dello spettro permette di ottenere informazioni che non sono percepibili direttamente dall'occhio umano.

Con lo sviluppo tecnologico vengono inoltre realizzati nuovi sensori in grado di rilevare differenti tipi di radiazione e di trasformarli in immagini.

#figure(
  image("images/spettro.png", width: 70%),
  caption: [Spettro elettromagnetico e principali regioni utilizzate per l'acquisizione di immagini.],
)

Una radiazione composta da una sola onda di ampiezza e frequenza fisse è detta monocromatica. La luce non è composta da una sola onda ma dalla somma di onde di ampiezze e frequenze diverse (somma di onde monocromatiche). Lo spettro descrive le ampiezze delle onde monocromatiche che compongono la radiazione.

== Interazione tra radiazione e materia

Diverse tipologie di sensori possono acquisire diversi tipi di radiazione elettromagnetica. Il modo in cui la radiazione interagisce con la materia determina il tipo di informazione che può essere acquisita.

In base all'interazione tra radiazione e materia, si possono distinguere tre principali modalità di acquisizione delle immagini:

- *Trasmissione:* la radiazione attraversa l'oggetto e viene rilevata da un sensore posto dalla parte opposta rispetto alla sorgente. L'attenuazione della radiazione dipende dalle proprietà e dalla struttura interna dell'oggetto. Questo tipo di acquisizione è tipico delle immagini a raggi X, nelle quali ossa e tessuti molli attenuano la radiazione in modo diverso, permettendo di visualizzare le strutture interne del corpo.

- *Riflessione:* la radiazione proveniente da una sorgente illumina l'oggetto e viene parzialmente riflessa dalla sua superficie verso il sensore. Questo tipo di acquisizione è comune nelle immagini fotografiche, nelle quali la luce visibile viene riflessa dagli oggetti e catturata da una fotocamera.

- *Emissione:* l'oggetto stesso emette radiazione, che viene rilevata dal sensore. Questo tipo di acquisizione è tipico delle immagini termiche, nelle quali gli oggetti emettono radiazione infrarossa in funzione della loro temperatura, permettendo di visualizzare le differenze termiche presenti nella scena.

#figure(
  image("images/interazione_radio.png", width: 40%),
  caption: [Principali modalità di interazione tra radiazione e materia.],
)

L'interazione tra radiazione e materia permette di ricavare diverse informazioni sulle proprietà degli oggetti presenti nella scena.

In particolare, possiamo misurare la *distribuzione spettrale* della radiazione emessa o riflessa da un oggetto. Lo spettro può fornire informazioni sulla sua composizione chimica e sulle sue proprietà fisiche. Ad esempio, l'analisi spettrale può essere utilizzata per identificare differenti materiali presenti in un'immagine satellitare o per analizzare la composizione di un campione.

Possiamo inoltre misurare la *riflettanza*, cioè il rapporto tra la quantità di radiazione riflessa da una superficie e la quantità di radiazione incidente su di essa. La riflettanza dipende dalle proprietà della superficie e può quindi essere utilizzata per caratterizzare e distinguere diversi materiali. Ad esempio, può essere utilizzata per distinguere differenti tipi di vegetazione in un'immagine aerea oppure per rilevare difetti superficiali in applicazioni industriali.

Un'altra quantità importante è l'*illuminazione*, cioè la quantità di radiazione incidente sulla superficie di un oggetto. Essa dipende dalla sorgente luminosa e dalla geometria della scena. La combinazione tra illuminazione e riflettanza determina la quantità di radiazione che viene riflessa verso il sensore. Questo principio è alla base della formazione delle immagini fotografiche.

#figure(
  image("images/quantità.png", width: 80%),
  caption: [Relazione tra illuminazione, riflettanza e radiazione osservata dal sensore.],
)

Possiamo infine misurare la *trasmissione*, cioè il rapporto tra la quantità di radiazione che attraversa un oggetto e la quantità di radiazione incidente. La trasmissione dipende dalle proprietà del materiale e dalla sua struttura interna e può quindi fornire informazioni sull'oggetto osservato. Ad esempio, nelle immagini a raggi X, la diversa attenuazione della radiazione permette di visualizzare le strutture interne del corpo.

#figure(
  image("images/quantita_2.png", width: 80%),
  caption: [Relazione tra illuminazione, trasmissione e radiazione rilevata dal sensore.],
)

== Immagini fisiche non visibili

Le *immagini fisiche non visibili* sono immagini ottenute a partire da fenomeni fisici che non sono direttamente percepibili dall'occhio umano. Possono quindi utilizzare radiazioni elettromagnetiche al di fuori della banda della luce visibile oppure altri fenomeni fisici.

Ad esempio, le immagini a *infrarossi*, ultravioletti, microonde e raggi X utilizzano regioni dello spettro elettromagnetico non visibili all'occhio umano.

Esistono inoltre tecniche di acquisizione basate su fenomeni fisici diversi dalla radiazione elettromagnetica. Le *ecografie*, ad esempio, utilizzano onde ultrasoniche, cioè onde meccaniche, per ottenere informazioni sulla struttura interna dei tessuti.

Altri esempi sono:

- *Radar*, che utilizza onde elettromagnetiche, generalmente nella regione delle radiofrequenze e delle microonde;
- *LiDAR*, che utilizza impulsi di luce, generalmente laser, per misurare distanze e ricostruire la geometria della scena;
- *scanner 3D*, che permettono di acquisire la geometria tridimensionale degli oggetti;
- *sensori di pressione*, che possono produrre immagini della distribuzione della pressione esercitata su una superficie, ad esempio nelle impronte digitali.

Queste tecniche permettono quindi di ottenere informazioni che non possono essere ricavate direttamente da una normale immagine nel visibile.

== Immagini sintetiche

Le *immagini sintetiche* sono immagini generate artificialmente mediante un computer, generalmente attraverso tecniche di *computer graphics*. Possono essere generate a partire da modelli geometrici, modelli tridimensionali, texture, sorgenti luminose e algoritmi di rendering.

Queste immagini vengono utilizzate in numerosi ambiti, tra cui:

- animazione;
- videogiochi;
- simulazione;
- realtà virtuale;
- progettazione e visualizzazione scientifica.

Le immagini sintetiche possono essere utilizzate sia per rappresentare scene realistiche sia per visualizzare concetti astratti, dati scientifici o fenomeni difficili da osservare direttamente.

== Immagini vettoriali

Le *immagini vettoriali* rappresentano il contenuto grafico attraverso *oggetti geometrici*, come punti, linee, curve, poligoni e altre primitive, anziché attraverso una griglia di pixel.

Questa rappresentazione è particolarmente adatta alla grafica di tipo illustrativo e alla creazione di *loghi, icone, diagrammi e disegni tecnici*, poiché gli oggetti geometrici possono essere ridimensionati senza introdurre la perdita di qualità tipica delle immagini raster.

A differenza delle immagini raster, nelle quali l'informazione è associata ai singoli pixel, nelle immagini vettoriali l'informazione è descritta attraverso *forme geometriche e le relative proprietà*, come posizione, dimensioni, colore e spessore.

== Scala delle immagini

La dimensione degli oggetti che noi potremmo voler acquisire può variare da pochi nanometri ($10^(-10)$ m) a centinaia di chilometri ($10^(30)$ m). Per questo motivo, le immagini possono essere acquisite a diverse scale, a seconda delle dimensioni degli oggetti di interesse e della risoluzione richiesta:

#figure(
  image("images/scala_immagini.png", width: 80%),
  caption: [Relazione tra dimensione degli oggetti e scala delle immagini.],
)

Una stessa immagine può contenere oggetti di interesse a scale diverse oppure certi oggetti possono avere particolari di interesse a scale diverse.

== Imaging

L'*imaging* è il processo di acquisizione, elaborazione e analisi delle immagini al fine di ottenere informazioni utili sulla scena o sugli oggetti osservati. Può essere utilizzato in diversi ambiti, come la medicina, l'astronomia, la geologia, l'ingegneria e la sicurezza.

#figure(
  image("images/imaging.png", width: 70%),
  caption: [Diagramma del processo fisico di acquisizione di un'immagine.],
)

Il processo di imaging può essere descritto considerando una *sorgente di radiazione*, un *oggetto osservato* e un *sensore*. La sorgente presenta una distribuzione spettrale caratteristica ed emette radiazione elettromagnetica a diverse lunghezze d'onda, con una determinata distribuzione di energia:

#align(center, $E(lambda)$)

La radiazione interagisce con l'oggetto osservato, caratterizzato dalle sue proprietà fisiche e chimiche, rappresentate dalla funzione:

#align(center,
  $R(lambda)$
) 

A seconda del fenomeno considerato, la radiazione può essere *riflessa, trasmessa o emessa* dall'oggetto.

Il sensore, o _imaging device_, rileva la radiazione risultante dall'interazione con l'oggetto e la converte in un *segnale elettrico*. Il segnale prodotto dipende dalla quantità di radiazione ricevuta e dalla sensibilità del sensore alle diverse lunghezze d'onda. Successivamente, il segnale viene elaborato e digitalizzato per ottenere un'immagine digitale che rappresenta le caratteristiche della scena osservata.

Nel caso di un sensore a colori, il dispositivo presenta diverse curve di sensibilità spettrale. Possiamo indicarle con:

#align(center,
  [$ S_1 (lambda), quad S_2 (lambda), quad text("e"), quad S_3 (lambda) $]
)

associate rispettivamente ai canali *rosso, verde e blu*. Queste funzioni determinano quanto il sensore risponde alla radiazione presente a ciascuna lunghezza d'onda.

Il segnale prodotto da ciascun canale è quindi ottenuto combinando la distribuzione spettrale della radiazione, le proprietà dell'oggetto e la sensibilità del sensore. I tre segnali ottenuti costituiscono le componenti dell'immagine *RGB*.

In generale, il processo di acquisizione può essere descritto mediante un integrale che somma i contributi delle diverse lunghezze d'onda:

$ I_i = integral E(lambda) R(lambda) S_i (lambda) dif lambda $

dove:

- $E(lambda)$ rappresenta la *distribuzione spettrale della radiazione incidente*;
- $R(lambda)$ rappresenta le *proprietà spettrali dell'oggetto*, ad esempio la riflettanza o la trasmissione;
- $S_i (lambda)$ rappresenta la *sensibilità spettrale del canale $i$ del sensore*;
- $I_i$ rappresenta il *segnale prodotto dal canale $i$*.

Nel caso di un sensore RGB, l'indice $i$ assume tre valori, corrispondenti ai canali rosso, verde e blu. L'immagine a colori risultante è quindi formata dai tre segnali $I_1$, $I_2$ e $I_3$.

Riassumendo, l'integrale significa:

#block(
  stroke: 1pt,
  inset: 10pt,
  width: 90%,
)[
  La radiazione emessa dal luminante, indicata con $E(lambda)$, viene riflessa dall'oggetto in funzione della sua *riflettanza spettrale*, indicata con $R(lambda)$.

  La radiazione proveniente dall'oggetto e incidente sull'occhio umano è quindi proporzionale al prodotto spettrale $E(lambda) R(lambda)$ e stimola i recettori presenti nella retina o nel dispositivo di acquisizione, caratterizzati da una sensibilità spettrale $S_i (lambda)$. Il segnale elettrico $I_i$ prodotto da ciascun recettore o canale è proporzionale all'integrale del prodotto spettrale $E(lambda) R(lambda) S_i (lambda)$:

  $ I_i = integral E(lambda) R(lambda) S_i (lambda) dif lambda $
]

#figure(
  image("images/color_imaging.png", width: 80%),
  caption: [Diagramma che rappresenta il processo di acquisizione di un'immagine a colori.],
)

#block(
  stroke: 1pt,
  inset: 10pt,
  width: 90%,
)[
  La lunghezza d'onda della sorgente deve essere minore delle dimensioni del più piccolo degli oggetti da acquisire, altrimenti non sarà possibile distinguere i dettagli della scena. Ad esempio, per acquisire immagini di oggetti microscopici, come cellule o batteri, è necessario utilizzare radiazioni con lunghezze d'onda molto più piccole rispetto alla luce visibile, come i raggi X o gli elettroni.
]