import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_models.dart';

//var aka dati della schermata
class HomeState {
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final DateTime anchorDate;
  final List<Impegno> impegni;

  HomeState({ // costruttore con parametri richiesti
    required this.selectedDate,
    required this.focusedMonth,
    required this.anchorDate,
    this.impegni = const [], // Inizializzazione vuota di default
  });

  //helper per aggiornare solo i dati che cambiano
  HomeState copyWith({
    DateTime? selectedDate,
    DateTime? focusedMonth,
    DateTime? anchorDate,
    List<Impegno>? impegni,
  }) {
    return HomeState(
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      anchorDate: anchorDate ?? this.anchorDate,
      impegni: impegni ?? this.impegni,
    );
  }
}

// notifier per gestire la logica
class HomeController extends Notifier<HomeState> {
  static const int initialPage = 1200;

  @override
  HomeState build() { // metodo obbligatorio nel notifier , ed è la prima cosa eseguita
    final now = DateTime.now();
    // init dello stato con la data odierna
    return HomeState(
      selectedDate: now,
      focusedMonth: now,
      anchorDate: DateTime(now.year, now.month, 1),
      impegni: [], // lista inizialmente vuota (puoi caricarla dal database qui in futuro)
    );//questo homestate viene salvato in una variabile interna state
  }
  /*adesso con l'uso di copywith , state  avvisa in automatico il provider comunicando i dati aggiornati (e a sua volta
   *il provider comunica alla ui)*/

  //function per la UI:

  // data selezionata in base al click dell'utente
  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  // mese aggiornato che varia in base lo swipe
  void changeMonth(int pageIndex) {
    final newMonth = getDateTimeFromIndex(pageIndex);
    state = state.copyWith(focusedMonth: newMonth);
  }

  // calcolo del mese da mostrare (indice - mese swippato = differenza da sommare al mese corrente)
  DateTime getDateTimeFromIndex(int index) {
    int difference = index - initialPage;
    return DateTime(state.anchorDate.year, state.anchorDate.month + difference, 1);
  }


  //le 3 funzioni fondamentali  per la gestione degli impegni
  void aggiungiImpegno(Impegno nuovo) {
    state = state.copyWith(impegni: [...state.impegni, nuovo]);
  }

  void eliminaImpegno(String id) {
    final nuovaLista = state.impegni.where((i) => i.id != id).toList();
    state = state.copyWith(impegni: nuovaLista);
  }

  void modificaImpegno(Impegno modificato) {
    final nuovaLista = state.impegni.map((i) {
      if (i.id == modificato.id) return modificato;
      return i;
    }).toList();
    state = state.copyWith(impegni: nuovaLista);
  }
}

// provider che restituice il controller alla UI
final homeProvider = NotifierProvider<HomeController, HomeState>(() {
  return HomeController();
});