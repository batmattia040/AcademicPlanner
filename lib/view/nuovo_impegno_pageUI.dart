import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_models.dart';
import '../control/home/nuovo_impegno_controller.dart';
import '../control/home/home_controller.dart';
import '../theme/app_colors.dart';

//estendiamo consumerwidget per permettere alla UI di interagire con lo stato di Riverpod
class NuovoImpegnoPageUI extends ConsumerWidget {
  //parametro opzionale (utile per la modifica): se passato-> la pagina è in modalità "modifica", altrimenti -> "creazione"
  final Impegno? impegnoDaModificare;

  const NuovoImpegnoPageUI({super.key, this.impegnoDaModificare});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //ref.watch ascolta lo stato, se cambia qualcosa (es: colore), la UI si aggiorna in tempo reale
    final state = ref.watch(nuovoImpegnoProvider);
    //ref.read ottiene il controller per invocare le funzioni (es. aggiungitask) senza innescare rebuild inutili
    final controller = ref.read(nuovoImpegnoProvider.notifier);
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    //variabili per lo stile della pagina
    final Color bgColor = colors.background;
    final Color txtColor = colors.text;
    final Color hintColor = colors.mutedText;
    final Color containerColor = colors.card;
    final Color sectionTitleColor = colors.mutedText;

    //queste serve a capire l'altezza della tastiera per evitare che copra l'interfaccia quando aperta
    final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final List<Color> palette = [Colors.purple, Colors.orange, Colors.red, Colors.blue, Colors.green, AppColors.purpleSfumatura];

    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: false, //disabilitato perché lo scroll viene gestito manualmente dal padding inferiore
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: Icon(Icons.close, color: txtColor),
            onPressed: () {
              //puliamo i dati in memoria quando l'utente annulla l'operazione
              controller.pulisciForm();
              Navigator.pop(context); // pop pagina precedente (torna alla pagina precedente)
            }
        ),
        actions: [
          //tasto per salvare
          IconButton(
            icon: const Icon(Icons.check, color: AppColors.purpleSfumatura, size: 30),
            onPressed: () {
              //mantiene l'id esistente se in modifica, altrimenti ne genera uno nuovo tramite timestamp
              final String idFinale = impegnoDaModificare?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

              //creazione dell'oggetto con i dati inseriti
              final nuovo = Impegno(
                id: idFinale,
                titolo: controller.titoloController.text.isEmpty ? "Impegno senza titolo" : controller.titoloController.text,
                data: DateTime(state.dataSelezionata.year, state.dataSelezionata.month, state.dataSelezionata.day, state.oraInizio.hour, state.oraInizio.minute),
                tipo: state.tipoScelto,
                colore: state.coloreScelto,
                icona: state.iconaScelta,
                checklist: state.tasks,
              );

              //controllo per capire se dobbiamo aggiornare o creare da zero
              if (impegnoDaModificare != null) {
                ref.read(homeProvider.notifier).modificaImpegno(nuovo);
              } else {
                ref.read(homeProvider.notifier).aggiungiImpegno(nuovo);
              }

              //ripristiniamo il form allo stato iniziale prima di chiudere la pagina
              controller.pulisciForm();
              Navigator.pop(context);
            },
          )
        ],
      ),

      body: SingleChildScrollView(
        //il padding inferiore usa keyboardheight per far scorrere il contenuto sopra la tastiera
        padding: EdgeInsets.fromLTRB(25, 25, 25, 25 + keyboardHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // titolo
            TextField(
              controller: controller.titoloController, // direttamente collegato al controller di riverpod
              style: TextStyle(color: txtColor, fontSize: 26, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                  hintText: "Titolo impegno...",
                  hintStyle: TextStyle(color: hintColor),
                  border: InputBorder.none
              ),
            ),
            const SizedBox(height: 30),

            // categoria scelta
            _sectionTitle("CATEGORIA", sectionTitleColor),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildChoiceChip("Personale", TipoImpegno.personale, Icons.person, txtColor, containerColor, state, controller),
                const SizedBox(width: 10),
                _buildChoiceChip("Studio", TipoImpegno.accademico, Icons.school, txtColor, containerColor, state, controller),
              ],
            ),

            const SizedBox(height: 40),

            //scelta del colore che apparirà di fianco l'impegno
            _sectionTitle("PERSONALIZZA COLORE", sectionTitleColor),
            const SizedBox(height: 15),
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: palette.length,
                itemBuilder: (context, i) => GestureDetector(
                  //cliccando aggiorna il colore nello stato
                  onTap: () => controller.cambiaColore(palette[i]),
                  child: Container(
                    width: 45, margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                        color: palette[i],
                        borderRadius: BorderRadius.circular(12),
                        //mostra un bordo bianco attorno al colore che hai selezionatp
                        border: state.coloreScelto == palette[i] ? Border.all(color: txtColor, width: 2) : null
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // le checklist (che in realtà non sono più checklist ma sono belle così)
            _sectionTitle("CHECKLIST", sectionTitleColor),
            const SizedBox(height: 15),

            //disegna dinamicamente tutti i task attuali convertendoli in widget tramite _buildTaskTile
            ...state.tasks.asMap().entries.map((entry) => _buildTaskTile(entry.value, entry.key, txtColor, containerColor, controller)),

            //spazio testo per aggiungere un nuovo sottotask alla checklist
            TextField(
              controller: controller.taskController,
              style: TextStyle(color: txtColor),
              onSubmitted: (_) {
                controller.aggiungiTask();
                FocusScope.of(context).unfocus(); //chiude la tastiera dopo l'invio (altrimenti si crea una sorta di bug visivo)
              },
              decoration: InputDecoration(
                hintText: "Aggiungi sotto-task...",
                hintStyle: TextStyle(color: hintColor),
                prefixIcon: IconButton(
                  icon: const Icon(Icons.add, color: Colors.orange),
                  onPressed: () {
                    controller.aggiungiTask();
                    FocusScope.of(context).unfocus(); //chiude la tastiera anche se si preme il tasto +
                  },
                ),
                filled: true,
                fillColor: containerColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //metodi helper(utili per tenere più ordinato e pulito il metodo principale) :

  //disegna il singolo bottone della categoria (personale o studio)
  Widget _buildChoiceChip(String label, TipoImpegno tipo, IconData iconDelChip, Color txtColor, Color unselectedBg, NuovoImpegnoState state, NuovoImpegnoController controller) {
    bool isSel = state.tipoScelto == tipo; //controlla se è la categoria attiva
    Color fgColor = isSel ? Colors.white : txtColor.withAlpha(150);

    return GestureDetector(
      onTap: () => controller.cambiaCategoria(tipo),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSel ? AppColors.purpleSfumatura : unselectedBg, //evidenzia il bottone  selezionato
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(iconDelChip, size: 16, color: fgColor),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: fgColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  //disegna la riga singola per un elemento della checklist
  Widget _buildTaskTile(ToDoItem item, int index, Color txtColor, Color bgColor, NuovoImpegnoController controller) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
    child: Row(children: [
      Icon(Icons.circle_rounded, color: txtColor.withAlpha(60), size: 15),
      const SizedBox(width: 10),
      Expanded(child: Text(item.titolo, style: TextStyle(color: txtColor))),
      GestureDetector(
        onTap: () => controller.rimuoviTask(index), //rimuove il task cliccando sulla x
        child: Icon(Icons.close, size: 16, color: txtColor.withAlpha(80)),
      )
    ]),
  );

  //genera lo stile standard per i titoletti delle sezioni (es: "categoria", "checklist")
  Widget _sectionTitle(String t, Color color) => Text(t, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5));
}