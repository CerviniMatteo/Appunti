= Segmentazione e regioni

La segmentazione per regioni è un approccio alla segmentazione delle immagini che si basa sull'idea di raggruppare i pixel in regioni omogenee, caratterizzate da proprietà simili, come colore, intensità o texture. Questo metodo è particolarmente efficace per le immagini a colori, dove le differenze tra le regioni possono essere più facilmente identificate.

Potrebbe essere fondamentale, per una segmentazione sensata in
relazione ad un certo problema, tenere conto anche della forma
delle regioni che si devono ottenere.

== Accrescimento di regioni (region growing) 

La aggregazione ha luogo a partire da punti di “seme”, opportunamente selezionati.

Nell’algoritmo bisogna operare alcune scelte:
- Si scelgono i seed (come si definiscono, quanti e come si distribuiscono nell’immagine)
- Definisco regola per accrescimento regioni
- Definisco regola di arresto (dell’accrescimento delle regioni)
- Devo definire le strategie per risolvere i conflitti (lo stesso pixel potrebbe essere inglobato da
diverse regioni)
- Deffinisco la regola di adiacenza adottata (quando due pixel sono adiacenti)

Esempio di un semplice algoritmo di accrescimento:

#figure(
image("images/accrescimento.png", width: 70%),
caption: [Esempio di accrescimento di regioni]
)

-a differenza, in valore assoluto, tra il seed ed un punto candidato non deve superare il 10% della gamma dinamica dell’immagine (che in questo caso è 255).

Ogni pixel aggiunto alla regione deve essere 8-connesso con almeno un pixel già incluso nella regione.

Per quanto riguarda la selezione dei seed, spesso la natura del problema in esame può dare precise indicazioni.

Per esempio, nell’analisi di immagini ad infrarossi spesso sono di interesse le zone più luminose, che corrispondono ad oggetti a temperatura più alta dello sfondo
(mezzi in movimento, esseri viventi, etc.).

In casi come questo è naturale selezionare come seed i pixel di valore più elevato:

In assenza di tale indizi si possono usare criteri statistici.  

#figure(
image("images/accrescimento_2.png", width: 70%),
caption: [Esempio di accrescimento di regioni con selezione dei seed basata su criteri di luminosità]
)

=== Criteri di accrescimento

Se la regione e' rappresentata dal valore medio dei seed sui pixel, due possibili criteri per guidare l'accrescimento delle regioni valutano

- la varianza dei valori dei pixel

  $ x in R_j <=> "Var"[R_j union {x}] < T $

- lo scostamento massimo dei valori dei pixel rispetto al valore medio

  $ x in R_j <=> max_(z in R_j union {x}) |z - mu_(R_j union {x})| < T $

tuttavia lo scostamento massimo usato su un gradiente molto smooth, aggiornado man mando il valore medio della regione, rischio di spostare il valore medio della regione verso il valore del gradiente, e quindi di inglobare pixel che non dovrei inglobare.

=== Spleet and merge

L’intera immagine è suddivisa in parti disgiunte via via più piccole.

Ad ogni livello della suddivisione, il predicato $P$ viene verificato per tutte le parti divise (splittate): se esso risulta falso, la parte viene ulteriormente suddivisa, e così via.

Si fondono le parti adiacenti con caratteristiche simili, per costruire regioni più grandi che continuano a soddisfare i criteri previsti dalla segmentazione.

#figure(
  image("images/spleet_and_merge.png", width: 70%),
  caption: [Esempio di segmentazione per regioni con approccio split and merge]
)

Si definisce un predicato, e.g.: 

$ P(R) = 1$ se la varianza $> T $ 

$ P(R) = 0$ se la varianza $<= T $

+ Si inizializza l'immagine $I$ come una regione unica $R$.
+ Si calcola $P(R)$, se è uguale ad $1$ allora dividi la regione $R$ in 4 sottoregioni (split).
+ Si consideri l’unione di due o più regioni adiacenti: se $P(R)$ è vero sulla loro unione, le regioni si fondono (merge).
+ Si iterano i passi 2 e 3 fino a che non si hanno più split e merge.

*Nota:* Spesso si dà la "precedenza" al merging di regioni della stessa dimensione.