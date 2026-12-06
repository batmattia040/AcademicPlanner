//DA RIVEDERE POICHE' POTREBBE CONTENERE FUNZIONI NON PIU' UTILI (DALLA VECCHIA VESIONE)
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ToDoItem {
  String titolo;
  bool completato;

  ToDoItem({required this.titolo, this.completato = false});

  //converte l'oggetto in mappa per Firebase
  Map<String, dynamic> toMap() {
    return {
      'titolo': titolo,
      'completato': completato,
    };
  }

  //crea l'oggetto dalla mappa di Firebase
  factory ToDoItem.fromMap(Map<String, dynamic> map) {
    return ToDoItem(
      titolo: map['titolo'] ?? '',
      completato: map['completato'] ?? false,
    );
  }
}

enum TipoImpegno { accademico, personale }

class Impegno {
  final String id;
  final String titolo;
  final DateTime data;
  final TipoImpegno tipo;
  final List<ToDoItem> checklist;
  final int durataMinuti;

  //salviamo il valore intero del colore nel DB
  final int colorValue;

  Impegno({
    required this.id,
    required this.titolo,
    required this.data,
    required this.tipo,
    List<ToDoItem>? checklist,
    this.durataMinuti = 60,
    int? colorValue, //opzionale nel costruttore
    Color? colore, // placeholder
    IconData? icona, //manteniamo la firma ma l'icona è derivata
  }) :
        checklist = checklist ?? [],
  //se passiamo un colore, prendiamo il suo valore, altrimenti usiamo il default (viola)
        colorValue = colore?.toARGB32() ?? colorValue ?? 0xFF7B61FF;

  // GETTER UTILI PER L'UI
  // quando l'UI chiede .colore, noi lo trasformiamo dall'intero
  Color get colore => Color(colorValue);

  // l'icona la deduciamo dal tipo per risparmiare spazio e complessità nel DB
  IconData get icona => tipo == TipoImpegno.accademico ? Icons.school : Icons.person;

  // serializzazione pr firebase:

  //da oggetto a firebase (Scrittura)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titolo': titolo,
      'data': Timestamp.fromDate(data), //firebase usa Timestamp
      'tipo': tipo.index, //salviamo 0 per accademico, 1 per personale
      'checklist': checklist.map((x) => x.toMap()).toList(),
      'colorValue': colorValue,
      'durataMinuti': durataMinuti,
    };
  }

  //da firebase a gggetto (lettura)
  factory Impegno.fromFirestore(Map<String, dynamic> map, String docId) {
    return Impegno(
      id: docId,
      titolo: map['titolo'] ?? '',
      //conversione sicura da timestamp a datetime
      data: (map['data'] as Timestamp).toDate(),
      //conversione da intero a enum (0 -> accademico, 1 -> personale)
      tipo: TipoImpegno.values[map['tipo'] ?? 0],
      checklist: (map['checklist'] as List<dynamic>?)
          ?.map((x) => ToDoItem.fromMap(x))
          .toList() ?? [],
      colorValue: map['colorValue'] ?? 0xFF7B61FF,
      durataMinuti: map['durataMinuti'] ?? 60,
    );
  }
}