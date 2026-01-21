# Primo assignment

Risposte alle note:

- Il ristorante è a gestione familiare, di conseguenza il fattorino per gli ordini sul sito non è stato compreso tra gli stakeholder. Questo perchè il committente è anche il fattorino, siccome la persona che abbiamo intervistato è sia il gestore del ristorante che colei che si occupa di consegnare gli ordini ricevuti dal sito. Da ciò ne consegue che tutte le informazioni utili arrivano da colei che è di fatto il fattorino e inolte è il committente. Quindi il fattorino è stato integrato nel committente.

- I requisiti attesi che sono posti in forma "vaga" se sono le classi di requisiti definite durante la definizione generica delle attività sono accettabili, siccome stiamo definendo delle classi generiche di requisiti ancora prima di andare a definire la struttura e il contenuto specifico per esempio di interviste e questionari.
Altrimenti se non è stata fornita una versione più concreta, si motiva tale scelta in quanto non si dovrebe essere ancora certi del tipo di requisito che avremmo dovuto ricevere. Possiamo dare una versione concreta e non vaga se quel requisito deriva dalla classificazione  di un requisito estratto da uno degli artefatti di una delle fasi di elictation. **In caso sia un requisito vago che non dovrebbe essere li, lo leggiamo e troviamo una motivazione**. Si da per certo
che il primo requisito dell'intervista col committente è il più vago e unico di tutti siccome alle domande poste a inizio elicitazione prima di ricevere i requisiti effettivi possiamo solo dare una definizione vaga. Certo è che avremmo potuto scrivere: **Raccolta dei requisiti relativi all'estensione del sito per migliorare la gestione interna degli orari comunicabili dal cliente**. Tuttavia questo requisito è stato scritto nella forma consegnata in quanto è stato pensato come se ancora dovessimo ricevere l'effettiva modifica del system_as_is e,come effetivamente è la realta, noi non saremmo la precedente "azienda" alla quale è stata commissionata la versione 1.0 del sito. Si sa come fosse il sito, per l'unico fatto che uno dei componente del gruppo fa parte della famiglia.

- Il team di sviluppo non è incluso tra gli stakeholder in quanto durante la sessione di domande intermedie, è stato detto che tale stakholder non era obbligatorio da introdurre durante la fase di elicitation. Noi abbiamo inteso che il team di sviluppo andasse preso in considerazione assieme gli altri stakeholder solo se ci saremmo interfaccati per la creazione degli artefatti richiesti dalla consegna, che possono essere delle interviste, questionari e così via. E' stato inteso come stakeholder da includere quelli che erano coinvolti attivamente dalla nostra attività di elicitazione. Siccome il team di sviluppo è un componente separato da noi ma non necessitava di essere attivamente intervistato, per esempio, non lo abbiamo incluso. Siccome gli artefatti prodotti sono anche utili a loro, e per alcune parti del workflow, come gli scenari, serve una competenza da programmatore, non li abbiamo considerati stakeholder in quanto non fanno parte dell'elicitazione dei requisiti, ma della loro rielaborazione utile all'ultimo step del workflow, ossia l'intervista con l'utente singolo.

- Il box con grafica diversa si presenta in tale forma e senza enumerazione perchè era da intendersi come una fase implicita di rielaborazione che viene fatta allo step 6, siccome i punti 3,4 sono indipendenti l'uno dall'altro. Il punto 5 potrebbe non necessitare di tutti e due i documenti prodotto nella fase 3 e 4. Inoltre se anche li dovesse comprendere, la fase di creazione degli scenari non rielabora tutto il contenuto ma solo lo stretto necessario alla lora creazione. Di conseguenza questa fase *intermedia* di rielaborazione è da intendere come una *rielaboraziona* completa e strutturata degli artefatti prodotti in 3,4 e 5 ai fini di produrre dei mockup o prototipi che rispecchino al 100% i requisiti trovati, così da poter condurre una intervista ottimale con gli utenti singoli i quali vedono i risultati di tutto il workflow in una maniera visuale e efficace per la loro comprensione. Siccome è integrato nello step 6, era necessario esplicitarlo in quanto il diagramma del workflow è puramente informativo e di veloce comprensine, e quindi avrebbe contenuto troppo testo rispetto a ciò che si produce. E' stata chiesto questo aspetto durante la chiamata intermedia per le  domande, e abbiamo ricevuto come risposta che sarebbe stato sufficiente dare una grafica diversa a quella fase per rendere evidente che non fosse una fase principale ma solo una evidenziazione di qualcosa che altrimenti sarebbe rimasto sottointeso. Aabbiamo di conseguenza deciso di risaltare questa sottoparte dello stadio 6 del workflow. 

# Secondo assignment

- Il report riporta le motivazioni della cosciente presenza di comandi clean duplicati nella sezione **maven target directory cache**. In quanto per esempio il tool spotbugs può dare problemi se la build non viene generata nuovamente prima di lanciarlo. Questo perche anche se i compilati sono aggioranti, può rilevare discrepanze che danno errore e non viene avviata l'analisi. Si è resto quundi indispensabile aggiungere il comando clean. Siccome siamo coscienti che non sia una scelta vantaggiosa per l'efficienza della pipeline lo abbiamo apliamente documentato. 
NO MVN CLEAN VIENE ESEGUITO SOLEMENTE DUE VOLTE, ED È DOCUMENTATA LA SCELTA. 

- Durante la sessione di domande è emersa una affermazione da parte vostra che comunicava in maniera forte di tenere attenzione alla gestione di cache e artifacts in quanto non fossero ne intercambiabili l'una con l'altra ne che ne andasse usata una sola per fare tutto. Siccome gia la cartella ./m2 di maven veniva cachata per una maggiore efficienza riguardo al download delle dipendenze da maven central,a questa è stato deciso di affiancare anche il caching per esempio dei file compilati in quanto non sono artifatti di tipo documentale. Abbiamo reputato il concetto ARTIFACTS come un artefatto ti dipo documentale o testuale che fosse immediatamente utile alla sua lettura e che potesse essere omesso dal terminale interno(in quanto venisse messo in backgroubd) dello stage in esecuzione e in caso di completamento con successo di quel job, un suo versionamento come artifacts era utile per la lettura per esempio dei log dei test. Sono stati versionati sia la documentazione creata con javadoc, che i log dei test e delle analisi. Non è stato ritenuto utile al versioning i file compilati e i file JAR in quanto se quello stage va a buon fine e abbiamo disponibile il versioning delle varie immagini docker sul registro post realise, se servisse eseguire il progetto per anilisi per esempio di qualità del prodotto, si passarebbe dall'imagine docker pushata su tale registro, in quanto questa è la sua utilità. In quanto l'utilità degli stage precedenti era unicamente per poter proseguire alla corretta esecuzione dei test, della anlisi e della realise. Quindi abbiamo ritenuto che tutto cio che non fosse un file leggibile, era utile al caching per le altre fasi, e quindi mettere tutto in cache avrebbe velocizzato l'intera pipeline, ma avrebbe anche, a lungo termine, ingigantito la memorizazzione di ogni singolo artifacts a ogni singolo avvio, perche si fa notare che dopo un meso di run, si era arrivati a 1.4 giga di artifacts.
Abbiamo cachato:
    - Dipdendenze
    - File compilati
    - Pacchetto JAR.

    PRIMA DELL'INCONTRO, ARTIFACTS FUNGEVA DA DA CACHE ANCHE PER I COMPILATI E I JAR, la cartela ./m2 invece era gia cachata.

    NON SALVIAMO IN ARTIFACTS I COMPILATI E I JAR SIA PERCHE OCCUPANO MEMORIA, SIA PERCHE SE ARRIVVIAMO ALLA CREAZIONE DELL'IMMAGINE DOCKER E ALLA SUA PUBLICAZIONE SUL REGISTRY, VERSIONARE I COMPILATI E I JAR RISULTA INUTILE IN QUANTO STIAMO GIA VERSIONANSO LE IMMAGINI DOCKER DISPONIBILI SUL REGISTRY.

- Abbiamo avuto dei problemi con l'inserimento dei secret del DB su gitlab criptati. Ci siamo quindi premurati che funzionasse tutto prima di nasconderle. Siccome sono emersi problemi nel loro inserimento su gitlab, abbiamo cercato di capire come nasconderle nei secret nella maniera più veloce possibile in quanto nei primi tentativi, NON venivano pescate automaticamente dalla pipeline. Una volta che siamo riusciti a salvare correttamente le variabili come secret, sono rimaste globali per una questione di funzionamento. Avessimo avuto il tempo avremmo spostato tutto nel job. Tuttavia per rispetto delle consegne degli altri colleghi abbiamo lasciato l'ultima commit con la pipeline completamente funzionante senza spostare le variabili per avere una consegna che non sforasse troppo l'orario di consegna comune.
- Postre 15: per lo stesso motivo scritto sopra, siccome il progetto originale aveva su linux problemi di avvio, essendo l'immagine docker della pipeline un'immagine linux per poter fare andare l'analisi dinamica, dovevamo far funzionare tutto correttamente. Per il motivo sopra della consegna fuori tempo, per un fattore di funzionamento l'abbiamo lasciata globale. Siamo consapevoli fosse da spostare localmente.

# Terzo assignment

- Tutte le query custom di employee servono ai fini dell'utilizzo della piattaforma da parte del dipendente:
    - Il sitema è pensare come se fosse una bacheca con dei postIt con sopra scritte tutte le task che un dipendente può voler vedere. 
    - Un dipendente può essere sia un dipendente normale che un supervisore, quindi alcune QUERY sono condivise ma ristrette(*Manager*)
    - I metodi con prefisso: findTasksByEmployeeByTaskState --> servono a un dipendente normale per filtrare le task assegnate e non
    - I metodi con prefisso: **findEmployeeByEmployeeRole** e **findEmployeeByMonthlySalary**--> servono a un supervisore per gestire i dipendenti solo se quel supervisore è **manager**
    - Il metodo **countEmailsStartingWithEmailPrefix** serve per il controllo delle email così da gestire le mail uniche prima che **(email=unique)** lanci errore da SQL. In caso ci siano problemi con la generazione delle mail automatiche questa eccezione verrebbe comqunque lanciata.
-  Tutte le query custom di supervisor che gli servono per il suo lavoro sono ereditate da employee. I metodi di supervisor sono utili invece alla gestione dei supervisori per modifiche di salario, impiego e mansioni di supervisione.
- Tutte le query custom di team servono ai fini della corretta gestione del mapping e delle relazioni tra il team e i dipendenti e tra il team e le il task set che gli è stato assegnato. 
- Cosa avremmo potuto migliorare per le entità person, employee e supervisor:
    1. Person viene rinominata in Worker che possiede le informazioni di base di una persona piu stipendio e ruolo
    2. Cosi un possibile lavoratore esterno che viene assunto a pagamento può diventare worker senza dover essere anche employee: era cosi anche prima, poi potrebbe comunque risultare utile manetenere separato person da worker: 
    
            |person -
                    | - worker  -
                                | - employee
                                | - supervisor
                    | - consulent

    Questo è utile se ci chiede il motivo dell'errore: 117 frames omittet.

    Qui ci sono problemi con la creazone delle FK keys di Team che possiede employee come lista, ma anche supervisor come oggetto, ma supervisor eredita tutto di employee e questo crea problemi. Separando employye e supverisor sotto worker, uno ha la lista, l'altro l'oggetto ma uno non può avere entrambi e questo non crerebbe problemi.

    Allo stesso modo avremmo potuto a sto punto gestire separatemente i ruoli di employee e supervisor, quindi avremmo potuto gestire in worker un interfaccia enum comune e poi avremmo usato le implementazioni specifiche con injection per employee e supervisor.
- Tutte le query custom di task vengono utilizzate per dashboard amministrative e per la supervisione dei flussi di lavoro:

    - Monitoraggio e Reportistica dello Stato:
        - **`findByTaskState(TaskState taskState)`**
            - **Caso d'uso:** Elencare tutti i task in una specifica fase (es. visualizzare tutti i task "DONE" per un report mensile o quelli "STARTED" per monitorare il lavoro attivo).
        - **`countByTaskState(TaskState taskState)`**
            * **Caso d'uso:** Generare statistiche rapide per i manager, come calcolare il rapporto tra task completati e task ancora da iniziare ("TO_BE_STARTED").
    - Gestione del Carico di Lavoro Individuale, query dedicate all'analisi dell'impegno dei singoli dipendenti:
        - **`findTasksByEmployee(Employee employee)`**
            * **Caso d'uso:** Visualizzare la "To-Do list" personale di un dipendente nel suo profilo o permettere a un manager di valutare quante attività sono attualmente assegnate a una risorsa specifica.
    - Allocazione delle Risorse e Ottimizzazione
        Aiutano a identificare falle organizzative o task che richiedono attenzione immediata.
        - **`findTasksWithoutEmployee()`**
            - **Caso d'uso:** Identificare "colli di bottiglia" trovando task creati ma non ancora assegnati a nessun dipendente, garantendo che nessuna attività venga trascurata.
        - **`findTasksByStateWithEmployees(TaskState taskState)`**
            - **Caso d'uso:** Filtrare task operativi (es. in stato "STARTED") che hanno già personale assegnato per verificare l'effettivo avanzamento dei lavori in tempo reale.
        - **`findTasksByStateAndEmployeesCount(TaskState taskState, int numEmployees)`**
            -**Caso d'uso:** Audit e controllo qualità. Ad esempio, trovare task completati che avevano esattamente un solo dipendente assegnato per valutarne la performance individuale.

    - Analisi della Complessità e Gestione Team, Query per la gestione macro del progetto e delle strutture di squadra:

        - **`findTasksWithMoreThanNEmployees(int minEmployees)`**
            - **Caso d'uso:** Identificazione di "Complex Tasks". Se un task supera una certa soglia di assegnamenti (es. > 3 dipendenti), viene segnalato come critico e potrebbe richiedere una supervisione più stretta da parte di un `Supervisor` o di un `Manager`.
        - **`findTasksByTeamId(Long teamId)`**
            - **Caso d'uso:** Visualizzazione a livello di Team. Permette a un supervisore di vedere tutti i task associati alla sua squadra (`Team`), fornendo una visione d'insieme della produttività del gruppo indipendentemente dalle assegnazioni singole.

    - Potrebbero lamentarsi del diagramma dell'architettura. La nostra architettura è rilassata, cosa vuol dire? La nostra architettura è one way, ma inoltre non è rigida, ossia posso solo passare da un layer all'altro senza poterli passare. E' possibile che il service salti un livello, e al posto di passare da repository passi dalle entità, ossia non solo semplicemente riceve dalle API di repository gli oggetti POJO, ma ci comunica direttamente senza passare da repository. Avremmo dovuto modellare anche questa freccia, cosa che mi sono dimenticato di fare...... Ma lo sappiamo e se chiede rispondiamo.