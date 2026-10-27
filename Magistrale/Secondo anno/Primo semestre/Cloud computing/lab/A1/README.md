# Assignment

Backend REST sviluppato con **Java 21**, **Spring Boot** e **Maven**, con persistenza dei dati tramite PostgreSQL.

## Prerequisiti

- Docker
- Docker Compose

Per eseguire il progetto tramite Docker non è necessario installare Java o Maven sul sistema host.

## Avvio dell'applicazione

Entrare nella cartella backend

``` bash
cd backend
```

Avviare i container con:

```bash
docker compose up --build -d
```


Il comando costruisce l'immagine dell'applicazione e avvia i servizi definiti nel file `compose.yaml` (o `docker-compose.yml`).

Per visualizzare i log:

```bash
docker compose logs -f
```

Per arrestare i container:

```bash
docker compose down
```

Per arrestare i container e rimuovere anche i volumi associati:

```bash
docker compose down -v
```

**Attenzione:** il comando `down -v` elimina i volumi gestiti da Compose e può comportare la perdita dei dati del database.

## Funzionamento

L'applicazione è composta dai seguenti elementi:

- **Backend:** applicazione Java basata su Spring Boot, che espone API REST.
- **Database:** PostgreSQL, utilizzato per la persistenza dei dati.
- **Docker:** esegue i servizi in container separati e ne gestisce la configurazione.

Il backend comunica con PostgreSQL utilizzando le variabili d'ambiente definite nel file Compose. All'avvio, Spring Boot carica la configurazione del profilo `prod`.

## Configurazione

La configurazione dei servizi è definita nel file Docker Compose.

Le principali variabili d'ambiente del backend sono:

| Variabile | Descrizione |
|---|---|
| `SPRING_PROFILES_ACTIVE` | Profilo Spring da utilizzare |
| `DB_HOST` | Host del database |
| `DB_PORT` | Porta del database |
| `DB_NAME` | Nome del database |
| `DB_USERNAME` | Utente del database |
| `DB_PASSWORD` | Password del database |

Le credenziali devono essere configurate tramite variabili d'ambiente o file `.env`, evitando di inserire password reali direttamente nei file versionati.

## API

Le API sono esposte sulla porta configurata per il backend.

Per esempio, se il servizio pubblica la porta `8081`:

```text
http://localhost:8081
```

Gli endpoint disponibili dipendono dai controller REST implementati nel progetto.

