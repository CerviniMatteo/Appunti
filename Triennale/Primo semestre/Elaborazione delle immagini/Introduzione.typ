#set document(title: "Elaborazione delle Immagini", author: "")
#set page(numbering: "1")
#set heading(numbering: "1.")

#align(center, text(24pt, weight: "bold")[
  Elaborazione delle Immagini
])

#align(center, text(12pt)[
  Corso di Magistrale
])

#v(2em)

#outline(
  title: "Indice dei Contenuti",
  indent: auto
)

#pagebreak()

= Fondamenti dell'Elaborazione delle Immagini

Il nostro obbiettivo è quello di fornire una panoramica generale dei principali concetti e tecniche utilizzate nell'elaborazione delle immagini. In particolare, ci concentreremo su come le immagini digitali possono essere rappresentate, manipolate e analizzate utilizzando strumenti matematici e algoritmi computazionali.

Un immagine digitale una volta acquisita non necessariamente è visualizzabile come la scena originale, ma può essere elaborata per migliorarne la qualità o per estrarre informazioni utili. L'elaborazione delle immagini è un campo interdisciplinare che combina conoscenze di matematica, informatica, fisica e ingegneria.

Abbiamo due principali componenti del pre-processamento delle immagini:

- *Miglioramento delle immagini o Enhancement:* Tecniche per migliorare la qualità visiva delle immagini, come la riduzione del rumore, l'aumento del contrasto e la correzione dei colori.
- *Restoration:* Metodi per ripristinare immagini degradate o danneggiate, come la rimozione di artefatti o la correzione di distorsioni.

#figure(
  image("images/pipeline_immagini.png", width: 60%),
  caption: [Pipeline di elaborazione delle immagini.],
) <fig:pipeline>

== Analisi di basso livello

Nell'analisi di basso livello si parte dalle immagini ottenute durante il processo di acquisizione tramite sensori e si elaborano direttamente i valori dei pixel, con l'obiettivo di ottenere informazioni relative alle caratteristiche visive dell'immagine, come intensità, colore, contrasto, bordi e texture.

Dal punto di vista computazionale, l'analisi di basso livello:

- *È indipendente dal tipo di applicazione finale*;
- *si basa su algoritmi di elaborazione delle immagini e, in alcuni casi, su modelli statistici*;
- *è legata al processo di riduzione del rumore*, cioè alla rimozione di disturbi e distorsioni introdotti durante l'acquisizione, la digitalizzazione e la trasmissione delle immagini.

In generale, *entra in ingresso un'immagine ed esce un'altra immagine*, eventualmente migliorata o trasformata.

L'immagine deve essere innanzitutto digitalizzata, passando da una rappresentazione continua a una rappresentazione discreta. Il segnale viene quindi:

+ *campionato*, secondo il teorema di Nyquist, ottenendo una rappresentazione discreta nello spazio;

#figure(
  image("images/campionamento.png", width: 80%),
  caption: [Campionamento di un'immagine a livelli diversi con qualità decrescente.],
)

+ *quantizzato* in un numero finito di livelli di intensità.

#figure(
  image("images/quantizzazione.png", width: 70%),
  caption: [Quantizzazione di un'immagine a livelli diversi con qualità decrescente.],
)

Una volta digitalizzata, l'immagine può presentare problemi dovuti alle condizioni di acquisizione. Ad esempio, se nel sensore entra *troppa luce*, l'immagine risulta *sovraesposta*, con perdita di dettaglio nelle zone più luminose e un conseguente *ridotto contrasto*:

#figure(
  image("images/contrasto.png", width: 90%),
  caption: [Contrasto ridotto in immagini sovraesposte.],
)

Al contrario, se entra *troppa poca luce*, l'immagine risulta *sottoesposta*, con perdita di dettaglio nelle zone più scure. Altri esempi sono le immagini *sott'acqua*, che possono presentare una dominante di colore blu o verde, oppure le immagini acquisite in presenza di *nebbia o foschia*, nelle quali la visibilità e il contrasto risultano ridotti:

#figure(
  image("images/contrasto_2.png", width: 60%),
  caption: [Contrasto ridotto in immagini sott'acqua e in presenza di nebbia.],
)

In questi casi, l'elaborazione delle immagini può essere utilizzata per *migliorare la qualità visiva* dell'immagine, ad esempio attraverso tecniche di *correzione del colore*, *aumento del contrasto*, *riduzione del rumore* e *rimozione della nebbia*.

== Analisi di livello intermedio

La descrizione della scena basata esclusivamente sui singoli pixel è generalmente troppo dettagliata e poco significativa per le applicazioni pratiche. Il primo passo per ottenere una descrizione più significativa consiste nella *segmentazione dell'immagine*, attraverso la quale l'immagine viene suddivisa in regioni o oggetti caratterizzati da proprietà omogenee.

Successivamente, a tali regioni vengono applicati dei *descrittori*, che permettono di estrarre caratteristiche significative, dette *feature*, come forma, colore, texture o proprietà geometriche.

Complessivamente, si ottiene una trasformazione da *immagine a feature*:

#figure(
  image("images/segmentazione.png", width: 50%),
  caption: [Segmentazione di un'immagine in regioni omogenee.],
)

== Analisi di alto livello

L'analisi di alto livello viene definita in analogia con la *visione umana*, in quanto ha l'obiettivo di interpretare il contenuto della scena.

In genere, riceve in ingresso le *feature e i descrittori* ottenuti durante l'analisi di livello intermedio e produce in output una rappresentazione semantica dell'immagine, ad esempio *etichette, classi o simboli* che ne descrivono il contenuto.

Per questo livello possono essere utilizzate tecniche di *intelligenza artificiale e machine learning*, con l'obiettivo di riconoscere e interpretare gli elementi presenti nella scena:

#figure(
  image("images/alto_livello.png", width: 70%),
  caption: [Analisi di alto livello di un'immagine.],
)

Tra le principali applicazioni dell'analisi di alto livello troviamo:

- *classificazione delle immagini*;
- *rilevamento e riconoscimento degli oggetti*;
- *riconoscimento facciale*;
- *riconoscimento di scene e attività*;
- *comprensione del contesto visivo*.

In sintesi, i tre livelli possono essere interpretati come una progressiva trasformazione:

#align(center)[
  #box(stroke: 1pt, inset: 10pt)[
    $ "Immagine" arrow "Feature" arrow "Informazione semantica" $
  ]
]

#figure(
  image("images/alto_livello_2.png", width: 100%),
  caption: [Esempio di riconoscimento del movimento, in cui un oggetto in movimento viene riconosciuto e tracciato nel video.],
)

dove l'analisi di basso livello opera principalmente sui *pixel*, quella di livello intermedio estrae *feature e descrittori*, mentre quella di alto livello interpreta tali informazioni per ottenere una *comprensione semantica della scena*.

#figure(
  image("images/matching_volto.png", width: 60%),
  caption: [Esempio di riconoscimento facciale, in cui un volto viene confrontato con un database di immagini per identificare la persona.],
)

== Visione Umana e Visione Artificiale

Il processo visivo può essere analizzato mettendo a confronto il sistema biologico umano con i corrispondenti livelli di elaborazione della visione artificiale.

Nella fase iniziale, la visione umana si affida alla visione retinica, la quale si occupa della pre-elaborazione del segnale immagine, della sua compressione, della selezione della regione di interesse e della focalizzazione dell'attenzione. Parallelamente, nel campo dell'intelligenza artificiale, questo stadio primario corrisponde alle tecniche di elaborazione di immagini.

Successivamente, il flusso biologico passa alla visione corticale, dove i fotorecettori e le strutture cerebrali preposte eseguono l'estrazione delle primitive visuali, come il colore, le forme primitive e le tessiture. In modo analogo, il sistema artificiale procede con la fase di analisi di immagini per estrarre le medesime caratteristiche fondamentali del contenuto visivo.

Infine, si giunge alla fase finale della visione vera e propria. Nel sistema umano, questo livello comporta l'associazione a modelli di conoscenza, il riconoscimento, il ragionamento visuale, la localizzazione, la pianificazione, nonché i processi di classificazione e apprendimento. Nella visione artificiale, questo stadio culmina nella comprensione delle immagini, consentendo alle macchine di interpretare e dare un significato semantico ai dati visivi acquisiti.

- *Livello 1 (Acquisizione e Pre-elaborazione):* Visione Retinica (Umano) $arrow.long$ Elaborazione di immagini (Artificiale)
- *Livello 2 (Estrazione Feature):* Visione Corticale (Umano) $arrow.long$ Analisi di immagini (Artificiale)
- *Livello 3 (Interpretazione e Cognizione):* Visione (Umano) $arrow.long$ Comprensione delle immagini (Artificiale)

