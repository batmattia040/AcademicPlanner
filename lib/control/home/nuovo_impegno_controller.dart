import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_models.dart';
import '../home/home_controller.dart';

//classe stato -> rappresentazione dei dati inseriti nel form in un dato momento.
// n.b. (In riverpod lo stato è immutabile -> non si modifica, si ricrea aggiornato)
class NuovoImpegnoState {
  final DateTime dataSelezionata;
  final TimeOfDay oraInizio;
  final TipoImpegno tipoScelto;
  final Color coloreScelto;
  final IconData iconaScelta;
  final List<ToDoItem> tasks;

  NuovoImpegnoState({
    required this.dataSelezionata,
    required this.oraInizio,
    required this.tipoScelto,
    required this.coloreScelto,
    required this.iconaScelta,
    required this.tasks,
  });

  //crea una copia esatta dello stato attuale,ma sovrascrive solo i parametri passati (per aggiornare
  // la UI in modo sicuro)
  NuovoImpegnoState copyWith({
    DateTime? dataSelezionata,
    TimeOfDay? oraInizio,
    TipoImpegno? tipoScelto,
    Color? coloreScelto,
    IconData? iconaScelta,
    List<ToDoItem>? tasks,
  }) {
    return NuovoImpegnoState(
      dataSelezionata: dataSelezionata ?? this.dataSelezionata,
      oraInizio: oraInizio ?? this.oraInizio,
      tipoScelto: tipoScelto ?? this.tipoScelto,
      coloreScelto: coloreScelto ?? this.coloreScelto,
      iconaScelta: iconaScelta ?? this.iconaScelta,
      tasks: tasks ?? this.tasks,
    );
  }
}

//controller : contiene la logica e aggiorna lo stato, la UI comunicherà con questa classe per cambiare i dati
class NuovoImpegnoController extends Notifier<NuovoImpegnoState> {
  //controller per i campi di testo (titolo e nuovo elemento checklist)
  late final TextEditingController titoloController;
  late final TextEditingController taskController;

  //metodo iniziale ,viene chiamato appena il provider viene creato
  @override
  NuovoImpegnoState build() {
    titoloController = TextEditingController();
    taskController = TextEditingController();

    //recupera la data che l'utente sta attualmente visualizzando nella pagina home così il nuovo
    // impegno viene pre-impostato nel giorno giusto.
    final dataHome = ref.read(homeProvider).selectedDate;

    //inizializza lo stato con i valori di default
    return _statoIniziale(dataHome);
  }

  //helper privato per creare uno stato nuovo con valori predefiniti
  NuovoImpegnoState _statoIniziale(DateTime dataDiDefault) {
    return NuovoImpegnoState(
      dataSelezionata: dataDiDefault,
      oraInizio: TimeOfDay.now(),
      tipoScelto: TipoImpegno.accademico,
      coloreScelto: const Color(0xFF7B61FF),
      iconaScelta: Icons.school,
      tasks: [],
    );
  }

  //svuota i campi di testo e ripristina lo stato a zero,utile dopo aver salvato un impegno o chiuso il
  // popup per non lasciare dati residui.
  void pulisciForm() {
    titoloController.clear();
    taskController.clear();
    final dataHome = ref.read(homeProvider).selectedDate;
    state = _statoIniziale(dataHome); //assegnare un nuovo stato fa aggiornare la UI
  }

  //pre-compila il form con i dati di un impegno esistente,permette di riutilizzare questa stessa schermata/logica
  //per la modifica di un impegno.
  void inizializzaPerModifica(Impegno daModificare) {
    titoloController.text = daModificare.titolo;
    taskController.clear();
    state = NuovoImpegnoState(
      dataSelezionata: daModificare.data,
      oraInizio: TimeOfDay(hour: daModificare.data.hour, minute: daModificare.data.minute),
      tipoScelto: daModificare.tipo,
      coloreScelto: daModificare.colore,
      //assegna l'icona in base al tipo recuperato
      iconaScelta: daModificare.tipo == TipoImpegno.accademico ? Icons.school : Icons.person,
      //crea una copia della lista dei task per evitare modifiche accidentali all'originale
      tasks: List.from(daModificare.checklist),
    );
  }

  //aggiunge un nuovo elemento alla checklist e svuota il campo di testo.
  void aggiungiTask() {
    String testo = taskController.text.trim();
    if (testo.isNotEmpty) {
      //usa l'operatore spread per copiare i vecchi task e aggiungere il nuovo
      state = state.copyWith(tasks: [...state.tasks, ToDoItem(titolo: testo)]);
      taskController.clear();
    }
  }

  //rimuove un elemento dalla checklist in base alla sua posizione.
  void rimuoviTask(int index) {
    //crea una nuova lista a partire da quella vecchia, poi rimuove l'elemento
    final nuovaLista = List<ToDoItem>.from(state.tasks)..removeAt(index);
    state = state.copyWith(tasks: nuovaLista);
  }

  //cambia il tipo di impegno (es. Accademico o Personale) e aggiorna automaticamente l'icona.
  void cambiaCategoria(TipoImpegno tipo) {
    state = state.copyWith(
      tipoScelto: tipo,
      iconaScelta: tipo == TipoImpegno.accademico ? Icons.school : Icons.person,
    );
  }

  //aggiorna il colore selezionato per l'impegno.
  void cambiaColore(Color colore) {
    state = state.copyWith(coloreScelto: colore);
  }
}

// provider che rende accessibile il controller e lo stato ai Widget dell'interfaccia
// (i widget useranno ref.watch(nuovoImpegnoProvider) per leggerlo)
final nuovoImpegnoProvider = NotifierProvider<NuovoImpegnoController, NuovoImpegnoState>(() {
  return NuovoImpegnoController();
});