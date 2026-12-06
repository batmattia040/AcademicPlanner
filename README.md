# Academic Planner

!\[Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter\&logoColor=white)
!\[Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart\&logoColor=white)
!\[Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase\&logoColor=black)
!\[Riverpod](https://img.shields.io/badge/State%20management-Riverpod-7B61FF)

**Organizza gli impegni universitari, gestisci il tempo di studio e tieni a portata di mano il tuo profilo studente.**

Academic Planner è un progetto sviluppato in Flutter per aiutare gli studenti universitari a organizzare la propria routine accademica. L'applicazione integra un calendario, un timer Pomodoro e una tessera universitaria digitale a uso personale (non un documento ufficiale), con autenticazione tramite Firebase.

## Funzionalità

* **Calendario:** navigazione tra mesi e giorni; aggiunta, modifica ed eliminazione di impegni accademici e personali, con colori e checklist.
* **Timer Pomodoro:** sessioni di concentrazione, pause brevi e lunghe, durata personalizzabile, contatore delle sessioni e notifiche locali.
* **Profilo studente:** visualizzazione e modifica di nome, matricola e corso di studi, salvati su Cloud Firestore.
* **Account:** registrazione, accesso, logout, recupero password tramite email, cambio password con riautenticazione e verifica dell'indirizzo email.
* **Personalizzazione:** tema chiaro e scuro gestiti tramite `ThemeData` e `ThemeExtension`, e impostazioni delle notifiche.

## Tecnologie

|Tecnologia|Utilizzo|
|-|-|
|Flutter / Dart|Interfaccia e logica applicativa|
|Riverpod|Gestione reattiva dello stato|
|Firebase Authentication|Autenticazione e gestione credenziali|
|Cloud Firestore|Persistenza del profilo studente|
|table\_calendar|Calendario|
|stop\_watch\_timer|Timer Pomodoro|
|flutter\_local\_notifications|Notifiche locali|

## Architettura

```text
lib/
├── control/
│   ├── home/       # Logica calendario e impegni
│   ├── studio/     # Logica Pomodoro
│   └── settings/   # Account, sicurezza, tema e notifiche
├── models/         # Modelli dati
├── theme/          # Palette e tema Flutter
├── view/           # Schermate e componenti UI
└── main.dart       # Inizializzazione e navigazione
```

La logica applicativa è separata dall'interfaccia. Riverpod gestisce lo stato e Flutter propaga i cambiamenti del tema attraverso il proprio sistema di theming.

## Installazione ed esecuzione

### Prerequisiti

* Flutter SDK compatibile con i requisiti Dart indicati in `pubspec.yaml`.
* Android SDK e un dispositivo o emulatore Android (per iOS sono necessari macOS e Xcode).
* Un account Google e un proprio progetto Firebase.
* Firebase CLI e FlutterFire CLI.

### 1\. Clona il repository

Copia l'URL HTTPS dal pulsante **Code** di GitHub, quindi esegui:

```bash
# Sostituisci URL\\\_DEL\\\_REPOSITORY con l'URL copiato
git clone URL\\\_DEL\\\_REPOSITORY
cd AcademicPlanner
flutter pub get
```

### 2\. Configura Firebase

1. Crea un progetto nella [Firebase Console](https://console.firebase.google.com/).
2. In Authentication abilita il metodo Email/Password.
3. Crea il database Cloud Firestore `(default)` in modalità produzione.
4. Nella scheda Rules di Firestore, copia il contenuto di [`firestore.rules`](firestore.rules) e pubblicalo. Le regole consentono a ogni utente autenticato di leggere e modificare solo il proprio documento in `users/{uid}`.
5. Installa e configura le CLI (per `npm` è necessario Node.js):

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire\\\_cli
```

Dalla cartella del progetto, esegui:

```bash
flutterfire configure
```

Seleziona il tuo progetto Firebase e almeno Android per il primo test. FlutterFire genera `lib/firebase\\\_options.dart` e i file di configurazione della piattaforma. Se il comando non è nel PATH, puoi usare `dart pub global run flutterfire\\\_cli:flutterfire configure`.

La configurazione Firebase degli autori non è inclusa nel repository: ogni sviluppatore deve generare la propria. Il file `firebase\\\_options.dart` deve essere generato prima di compilare o analizzare l'app.

Per ulteriori informazioni: [documentazione ufficiale FlutterFire](https://firebase.google.com/docs/flutter/setup).

### 3\. Avvia l'app

```bash
flutter pub get
flutter analyze --no-pub
flutter devices
flutter run
```

Seleziona un dispositivo Android. La registrazione di un nuovo account crea automaticamente il documento del profilo in Firestore.

## Sicurezza e privacy

Le password sono gestite da Firebase Authentication e non sono salvate in Cloud Firestore. Il recupero password invia un link di reimpostazione, non la password originale. La configurazione Firebase locale e le chiavi private di firma sono escluse dal repository. Le regole di esempio devono essere pubblicate sul proprio database; per un utilizzo in produzione occorre verificare ulteriormente regole, limiti e protezioni antiabuso.

## Stato del progetto

Progetto universitario, versione iniziale 1.0. Il profilo studente viene salvato in Firestore; gli impegni e le checklist sono gestiti in memoria tramite Riverpod e non sono ancora sincronizzati o salvati in modo persistente. Il test di riferimento è Android; la compatibilità completa con altre piattaforme non è dichiarata.

## Autori e contributi

Academic Planner è un progetto universitario sviluppato in collaborazione da:



\- \[@batmattia040](https://github.com/batmattia040)

\- \[@Cristian03m](https://github.com/Cristian03m)

\- \[@juliapalmieri](https://github.com/juliapalmieri)

