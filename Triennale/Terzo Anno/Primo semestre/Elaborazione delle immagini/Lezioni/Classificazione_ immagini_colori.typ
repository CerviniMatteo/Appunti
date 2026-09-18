= Classificazione delle Immagini a Colori

#figure(
image("images/intro.png", width: 60%),
)

#figure(
image("images/intro_2.png", width: 70%),
caption: [Immagini introduttive alla classificazione delle immagini a colori]
)

L'analisi di *basso livello* delle immagini a colori si occupa di estrarre informazioni direttamente dai pixel dell'immagine. In particolare, vengono analizzate caratteristiche come il colore, la luminosità, i bordi e la texture.

In output si ottengono una o più matrici, ciascuna delle quali descrive una particolare caratteristica (*feature*) rilevata nell'immagine.

L'analisi di *livello intermedio* utilizza queste informazioni per estrarre caratteristiche più strutturate e significative. Tra le principali operazioni troviamo la segmentazione dell'immagine, l'estrazione delle regioni e la descrizione degli oggetti.

In questo caso, l'obiettivo è individuare e descrivere le diverse regioni o gli oggetti presenti nell'immagine attraverso caratteristiche come la forma, la dimensione, la posizione, il colore e la texture.

In output si ottengono quindi dei parametri che descrivono le caratteristiche delle regioni o degli oggetti individuati.

L'analisi di *alto livello* utilizza le informazioni estratte ai livelli precedenti per interpretare il contenuto dell'immagine. Attraverso queste caratteristiche è possibile effettuare operazioni di classificazione e riconoscimento, ad esempio identificando la presenza di determinati oggetti o categorizzando una scena.

In questo contesto vengono utilizzate tecniche di *machine learning* e *deep learning* per addestrare modelli in grado di apprendere la relazione tra le caratteristiche dell'immagine e le categorie di interesse.

L'obiettivo generale è avvicinarsi al funzionamento della visione umana, passando dalla semplice elaborazione dei dati visivi alla loro interpretazione.

In output si ottiene quindi una *classe* o una categoria, che può essere, ad esempio, binaria oppure appartenere a un insieme di più categorie.

== Dalla Visione Classica alla Visione "Learning-Based"

Negli approcci classici, le *feature* vengono progettate manualmente e successivamente estratte dall'immagine. Alcuni esempi sono i bordi, le caratteristiche di texture e le informazioni cromatiche.

Negli approcci moderni *learning-based*, invece, le feature vengono apprese automaticamente dai dati durante l'addestramento del modello.

Il modello apprende quindi rappresentazioni gerarchiche dell'immagine, passando progressivamente da caratteristiche semplici a caratteristiche più complesse.

La pipeline può essere schematizzata come:

$ "Input" -> "Feature automatiche" -> "Decisione" $

== Convolutional Neural Networks (CNN)

Le *Convolutional Neural Networks* (CNN) sono architetture di *deep learning* particolarmente adatte all'analisi delle immagini e, in parte, ispirate al funzionamento della visione biologica.

I principali blocchi che le compongono sono:

- *convoluzione*: estrae caratteristiche locali dall'immagine;
- *pooling*: riduce la dimensione delle rappresentazioni mantenendo le informazioni più significative;
- *fully connected*: utilizza le caratteristiche estratte per effettuare la decisione finale.

Durante l'elaborazione, i diversi livelli della rete apprendono pattern progressivamente più complessi: dai bordi e dalle strutture semplici nei primi livelli, fino a forme e oggetti più complessi nei livelli successivi.

Alcuni esempi di architetture CNN sono *AlexNet* (2012), *VGG*, *ResNet* ed *EfficientNet*.

Le CNN possono essere utilizzate in diversi compiti di visione artificiale, tra cui:

- classificazione delle immagini;
- object detection;
- segmentazione delle immagini.

== Pipeline dell'elaborazione delle immagini

L'elaborazione e l'analisi di un'immagine possono essere viste come una sequenza di fasi, che vanno dalla modifica dei pixel fino all'interpretazione del contenuto dell'immagine.

- *Pre-processing – Image Enhancement*: modifica della distribuzione dei valori di intensità dei pixel con l'obiettivo di migliorare la qualità dell'immagine o rendere più evidenti determinate caratteristiche. Ad esempio, è possibile modificare il contrasto o la luminosità.

#figure(
image("images/p_1.png", width: 70%),
caption: [Esempio di pre-processing: equalizzazione dell'istogramma]
)


- *Pre-processing – Image Filtering nel dominio spaziale*: modifica dei valori di intensità dei pixel tenendo conto anche dei valori dei pixel vicini. Si tratta quindi di un'operazione locale, in cui il nuovo valore di un pixel dipende dai valori presenti all'interno di una finestra che lo circonda.

#figure(
image("images/p_2.png", width: 60%),
caption: [Esempio di pre-processing filtering e enhancement]
)

- *Segmentazione*: suddivisione dell'immagine in regioni significative, generalmente caratterizzate da proprietà omogenee. Esistono moltissimi approcci alla segmentazione, basati ad esempio sull'intensità, sul colore, sui bordi o sulla texture.

#figure(
image("images/p_3.png", width: 80%),
caption: [Esempio di pre-processing: segmentazione]
)

- *Individuazione dei contorni*: particolare approccio alla segmentazione in cui l'obiettivo è individuare i contorni che delimitano le diverse regioni o gli oggetti presenti nell'immagine.

#figure(
image("images/p_4.png", width: 80%),
caption: [Esempio di pre-processing: gradiente e individuazione dei contorni]
)

- *Operazioni fra immagini*: combinazione o confronto di più immagini attraverso operazioni matematiche, ad esempio somme, differenze, prodotti o interpolazioni.

#figure(
image("images/p_5.png", width: 80%),
caption: [Esempio di pre-processing: operazioni fra immagini]
)

- *Rappresentazione e descrizione*: individuazione degli oggetti di interesse e descrizione delle loro caratteristiche attraverso opportuni parametri, come forma, dimensione, posizione, colore e texture.

#figure(
image("images/p_6.png", width: 80%),
caption: [Esempio di pre-processing: rappresentazione e descrizione]
)

- *Processo decisionale – Classificazione e riconoscimento*: utilizzo delle caratteristiche estratte per prendere una decisione sull'immagine o sugli oggetti individuati. La classificazione associa l'oggetto o l'immagine a una determinata classe, mentre il riconoscimento permette di identificare quale oggetto o categoria è presente.

#figure(
image("images/p_7.png", width: 80%),
caption: [Esempio di classificazione e riconoscimento]
)

Questa pipeline rappresenta l'approccio classico all'elaborazione delle immagini, nel quale le diverse caratteristiche vengono generalmente progettate ed estratte esplicitamente.

Negli approcci *learning-based*, invece, molte di queste caratteristiche possono essere apprese automaticamente dai dati. Le *Convolutional Neural Networks* (CNN), ad esempio, apprendono gerarchicamente le feature direttamente dalle immagini, utilizzandole successivamente per compiti come classificazione, riconoscimento, detection e segmentazione.

Tuttavia la magior parte dei metodi di segmentazione per contorni sono in deprecazione, in quanto i metodi di segmentazione per regioni sono più efficaci e robusti, soprattutto in contesti di immagini a colori.