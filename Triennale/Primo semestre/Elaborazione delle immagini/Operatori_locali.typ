= Operatori locali
Abbiamo visto che se ho una sequenza video o una serie di immagini e l’oggetto non si
muove posso mediare i diversi fotogrammi.

== Rumore e illuminazione

Anche le condizioni di illuminazione della scena possono influenzare l’esito della stima.

Spesso si assume che negli istanti di tempo t=0,...,N-1 non ci siano variazioni di
illuminazione.


Questo può essere falso in particolare nel caso di luci artificiali fluorescenti.


#figure(
  image("images/img_diff_luce.png", width: 70%),
  caption: [Differenza tra due foto scattate una dopo l'altra con delle luci fluorescentui come illuminazione. La differenza tra le due immagini mostra come in realta luci fluorescenti non siano un metodo di luce costante.],
)

Acquisiamo una sequenza di immagini della stessa scena e in ogni pixel (i,j)
calcoliamo il valore di grigio medio e la deviazione standard:


#figure(
  image("images/img_diff_luce.png", width: 70%),
  caption: [Processo di media e deviazione standard per ogni pixel della sequenza di immagini.],
)

dove la deviazione standard $sigma$ descrive come si distribuiscono i valori della variabile
aleatoria che descrive il contenuto del pixel (i,j) rispetto al valore medio stimato.

La media su tutta l’immagine di $sigma(i,j)$ e’ una stima del rumore medio.

Il massimo su tutta l’immagine di $sigma(i,j)$ e’ una stima del rumore nel caso peggiore.

Serve veramente ridurre il rumore ?

Come farlo su una singola immagine ?

#figure(
  image("images/monnalisa.png", width: 70%),
  caption: [Immagine non degrata della monnalisa e del rumore random],
)
La monnalisa è tristeo o felice ? 

Il rumore non degrada solamente la qualità delle immagini, a volte ne modifica il
significato. 

Facciamo un piccolo esperimento:

– Aggiungiamo all’immagine del rumore “random” (valori positivi o negativi, media 0)
– Facciamolo N volte.
- Cosa otterremo ? 
- Diverse immagini (di volti, in questo caso) che a priori potremmo considerare equivalenti. Ma è vero?


#figure(
  image("images/monnalisa_deg.png", width: 70%),
  caption: [Immagine non degrata della monnalisa degradate con rumore random.],
)

Applicato il rumore random all’immagine della monnalisa, otteniamo due immagini:

+ Una a destra dove il rumore ha reso la monnalisa felice.
+ Una a sinistra dove il rumore ha reso la monnalisa triste.

Siccome il nostro cervello si è evolto per leggere le microesperssioni facciali, quando il rumoe si combina con strutture facciali usate per dedurre le emozioni, il rumore random da l'impressione di modificare le mimiche facciali.

Il rumore può influenzare tantissimo l’interpretazione di una immagini da parte di un osservatore. Pensiamo alla diagnosi medica, ad esempio.

Oppure il rumore puo’ influenzare tantissimo l’interpretazione di un'immagine da parte di un sistema AI (a Convolutional Neural Networkin questo esempio ):
#figure(
  image("images/rumore_AI.png", width: 80%),
  caption: [Immagine non degrada della monnalisa e del rumore random. L'immagine a sinistra è stata classificata come "monna lisa" mentre l'immagine a destra è stata classificata come "cane".],
)

== Restauro di immagini degradate
Il processo di degrado può essere modellato come una funzione di degrado H che,
unitamente ad un termine di rumore additivo, agisce sull’immagine di ingresso f(x,y) per produrre l’immagine degradata g(x,y).

Data la g(x, y) e una certa conoscenza della funzione di degrado H e del termine di rumore additivo l’obiettivo del restauro è di ottenere la migliore stima possibile dell’immagine non degradata $hat(f)(x,y)$:

#figure(
  image("images/degrado.png", width: 80%),
  caption: [Modello di degrado di un'immagine. L'immagine degradata g(x,y) è il risultato dell'applicazione della funzione di degrado H all'immagine originale f(x,y) e del rumore additivo n(x,y).],
)
Per semplicità di trattazione, si supporrà da ora in poi che il rumore sia indipendente dalle coordinate spaziali, e non correlato rispetto all’immagine.

In queste condizioni, un descrittore spaziale appropriato per il rumore è il comportamento statistico del livello di grigio della componente di rumore $eta(x, y)$ presente nel modello del processo di degrado/restauro.

Il livello di grigio può essere considerato una variabile random, come già visto,
caratterizzata attraverso la funzione densità di probabilità *(pdf)*.

Diversi sistemi di acquisizione generano diversi tipi di rumore.

Diversi tipo di rumore hanno diverse distribuzioni statistiche riconoscibili dall’istogramma:

#figure(
  image("images/rumore_prob.png", width:100%),
  caption: [Istogramma di diversi tipi di rumore. Da sinistra a destra: rumore gaussiano, rumore impulsivo, rumore uniforme, rumore speckle.],
)

Nella pratica, due tra i più comuni modelli del rumore sono il rumore
Gaussiano (o normale) e il rumore impulsivo (o salt-and-pepper).

#figure(
  image("images/rumore_tipi.png", width:100%),
  caption: [Immagine originale e imagini degradate coi rispettivi istogrammi.],
)

In genere il rumore gaussiano dipende dal rumore dei circuiti elettronici e dal rumore proprio dei sensori, che si manifesta in particolare alle alte temperature o per scarsa illuminazione.

Il rumore impulsivo è attribuibile a ripidi transitori dei componenti, dovuti per
esempio a commutazioni erronee durante il processo di imaging.

I parametri delle *pdf* del rumore gaussiano o impulsivo possono essere determinati a
partire dalle specifiche dei sensori, acquisendo specifici target o analizzando sotto-parti omogenei delle immagini già acquisite.

In genere n(i,j) e’ sconosciuta.

In assenza di informazioni spesso si assume che possa venire modellata come un segnale
Gaussiano a media 0 (rumore bianco):
#figure(
  image("images/gaussiana.png", width:40%),
  caption: [Grafico della funzione densità di probabilità del rumore gaussiano. La curva rappresenta la distribuzione normale con media 0 e deviazione standard sigma.],
)

In ogni pixel (i,j) i valori di n(i,j) si possono modellare attraverso una variabile aleatoria che segue la legge di probabilità Normale o Gaussiana: N(0,$sigma^2$).

Assumiamo inoltre che il rumore che colpisce il pixel (i,j) all’istante t sia completamente indipendente da pixel e istanti vicini

Un certo punto $x$ viene mappato secondo la distribuzione di probabilità del rumore gaussiano, descritta dalla formula:

$ g(x) = 1 / sqrt(2 pi sigma) e^((-(x-mu)^2)/(2 sigma^2)) $

Più una distribuzione statistica è “larga” e più è frequente trovare grandi scarti d_i=x_i-media, sia positivi che negativi.

Quindi, come la media può essere utilizzata per valutare la posizione tipica dei dati
sperimentali, così la media degli scarti potrebbe essere utilizzata come misura della
dispersione dei dati. Ma poichégli scarti positivi sono compensati da scarti negativi, la
media degli scarti, presi con il loro segno, è nulla.

Si potrebbe ovviare a questo inconveniente considerando la media del modulo degli
scarti, ma per comodità si preferisce calcolare la media dei quadrati degli scarti e
prendere poi la radice quadrata (positiva). Queste due grandezze sono chiamate
rispettivamente varianza e deviazione standard (o scarto quadratico medio). 

I parametri delle *pdf* del rumore gaussiano o impulsivo possono essere determinati a
partire dalle specifiche dei sensori, acquisendo specifici target o analizzando sotto-parti omogenei delle immagini già acquisite. 

Ma come lo quantifichiamo ?

Il rumore è solitamente modellato dal SNR (Signal Noise Ratio),
ovvero dal rapporto segnale-rumore (eventualmente espresso in Decibel):

$ "SNR"  = sigma_s / sigma_eta quad "SNR"_(d B) ? 10 log_10 sigma_s/sigma_eta $

== Metriche oggettive - confronto con immagine di riferimento
Come faccio a quantificare di quanto è “peggiorata l’immagine” se tolgo un bit plane?

Definiamo alcune metriche oggettive per confrontare due immagini, una di riferimento e una degradata:
- MSE (Mean Square Error): misura la media dei quadrati delle differenze tra i pixel delle due immagini.

$ "MSE" = 1/N sum_(i=1)^N (x_i - y_i)^2 $

- PSNR (Peak Signal-to-Noise Ratio): misura il rapporto tra il valore massimo possibile

$ "PSNR" = 10 log_10 (L^2 / "MSE") $

dove N è il numero di pixel presenti nell’immagine.

N=n*m, n ed m rappresentano l’altezza e la larghezza dell’immagine.

L'indice i è l’indice dell’i-esimo pixel, nell’immagine di riferimento e nell’immagine distorta.

L è il range dinamico dei valori dei pixel (per un segnale che presenta n bits/pixel, L è uguale a 2n-1).

+ MSE e PSNR sono molto usati perché semplici da calcolare.
+ Tuttavia, spesso non danno risultati in accordo con il sistema visivo umano. 
+ All'immagine sotto viene applicato lo stesso rumore prima alla metà immagine e poi all'altra metà. 
#figure(
  image("images/texture_masking.png", width:70%),
  caption: [Esempio di texture masking],
)

Visivamente vediamo molto di più il rumore sullo sfondo come il cielo che occupa molta parte dell’immagine, mentre non vediamo quasi nulla del rumore applicato alle rocce, ma lo notiamo nel mare perchè omogeneo.

== Filtri spaziali per la riduzione del rumore 

Le tecniche di riduzione del rumore possono essere classificate in base al dominio in cui
operano:

1. tecniche nel dominio spaziale (in genere appropriate quando il degrado è attribuibile
soltanto alla presenza di rumore additivo)
2. tecniche nel dominio della frequenza (in genere preferibili quando il problema non
consente soluzioni basate sull’uso di piccole maschere spaziali)

Noi faremo solo teniche nel dominio spaziale, che si basano sull’uso di maschere di filtraggio (o kernel) che operano su piccole regioni dell’immagine.

Un filtro spaziale è caratterizzato da un intorno e un'operazione che deve essere
eseguita sui pixel dell'immagine in quell'intorno.

#figure(
  image("images/filtro.png", width:70%),
  caption: [Esempio di filtro spaziale],
)

Il processo di filtraggio genera una nuova immagine spostando il filtro lungo tutta
l'immagine.

Se l'operazione eseguita è lineare parliamo di filtri spaziali lineari. Altrimenti
parliamo di filtri non lineari.

In generale, il filtraggio lineare di una immagine f di dimensione M x N con una maschera di dimensione m x n può essere descritto dalla seguente equazione:
$ g(x,y) = sum_(s=-a)^a sum_(t=-b)^b w(s,t) f(x+s,y+t) $

con $a = (m-1)/2$  e  $b=(n-1)/2$

#figure(
  image("images/pesi_maschere.png", width:70%),
  caption: [Esempio di maschere di filtraggio con pesi diversi. La maschera a sinistra è una maschera media, mentre la maschera a destra è una maschera gaussiana.],
)

La somma dei pesi delle maschere è sempre 1. Questo significa che in una zona
dell’immagine uniformemente grigia l’applicazione del filtro, correttamente, non altera i valori dei pixel: in tal modo il filtro non introduce bias di intensità

#figure(
  image("images/filtraggio.png", width:70%),
  caption: [Esempio di filtraggio di un'immagine con una maschera di filtraggio. L'immagine originale è a sinistra, mentre l'immagine filtrata è a destra.],
)

Le maschere hanno generalmente dimensioni dispari (3×3, 5×5, ...) per avere un *pixel centrale* attorno al quale definire l'intorno.

Per applicare il filtro dobbiamo riscrivere l'immagine, quindi abbiamo bisogno di un *buffer di appoggio*. Non possiamo modificare l'immagine originale mentre calcoliamo i nuovi valori dei pixel, perché si avrebbero effetti di trascinamento: gli intorni dei pixel ancora da filtrare conterrebbero già valori modificati e non più quelli originali.

Un operatore spaziale può rendere un'immagine piu sfuocata oppure più nitida. In generale, un operatore spaziale può essere utilizzato per applicare effetti di smoothing (blur) o sharpening (enhancement).

Nessun operatore puntuale può applicare un effetto di *blur*, perché non dispone di informazioni sui pixel vicini. Per ottenere un effetto di *blur* è quindi necessario utilizzare un *filtro spaziale*, che considera l'intorno di ogni pixel e combina i valori dei pixel vicini, riducendo così i dettagli e le variazioni locali dell'immagine.

#figure(
  image("images/filtro_blur.png", width:70%),
  caption: [Esempio di applicazione di un filtro di smoothing (blur) su un'immagine. L'immagine originale è a sinistra, mentre l'immagine filtrata è a destra.],
)

Nel caso la finstra raggiunga i bordi dell’immagine, si possono adottare diverse strategie per gestire i pixel mancanti nelle zone periferiche dell’immagine (contorno):
- Si aggiungono dei pixel sui contorni a valore costante (neri, grigi,...)
- Si duplicano i pixel terminali
- Si usano nei calcoli solo i pixel dell’immagine compresi nella maschera
- Si considera l’immagine avvolta su un toro
- si riduce l’area dell’immagine (nessuna aggiunta di informazione)
#figure(
  image("images/contorni.png", width:55%),
  caption: [ Esempio di gestione dei contorni durante l'applicazione di un filtro spaziale.],
)

== Correlazione e convoluzione
La correlazione è un'operazione matematica che misura la somiglianza tra due segnali o immagini. In particolare, la correlazione tra un'immagine f e una maschera w può essere definita come:
$ C(m,n) = sum_k sum_r f[m,n] h_"template" [m+k,n+r] $
La convoluzione è un'operazione simile alla correlazione, ma con una differenza fondamentale: la maschera viene ruotata di 180 gradi prima di essere applicata all'immagine. La convoluzione tra un'immagine f e una maschera w può essere definita come:
$ g(m,n) = f[m,n] * h_"filter"[m,n] = sum_k sum_r f[m,n h_"filter" [k-m, r-n] $

Il calcolo della convoluzione f ∗ h in (x, y) consiste quindi nell’integrazione del prodotto fra i due segnali dopo aver riflesso rispetto agli assi e traslato in (x, y) il segnale h:
#figure(
  image("images/convoluzione.png", width:55%),
  caption: [Esempio di calcolo della convoluzione tra un'immagine e una maschera di filtraggio. La maschera viene ruotata di 180 gradi prima di essere applicata all'immagine.],
)

== Operatori locali nel dominio spaziale
