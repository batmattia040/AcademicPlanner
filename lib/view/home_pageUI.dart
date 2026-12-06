import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:accademicplanner/control/home/home_controller.dart';
import 'nuovo_impegno_pageUI.dart';
import '../control/home/nuovo_impegno_controller.dart';
import '../theme/app_colors.dart';

class HomePageUI extends ConsumerWidget { //consumerwidget --> grazie al riverpod il suo compito principale è ricevere i dati e mostrarli
  const HomePageUI({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) { //funzione primaria chiamata ogni volta che la pagina viene
    //disegnata o aggiornata
    final state = ref.watch(homeProvider);// leggiamo i dati in tempo reale
    //riceviamo i comandi dal controller e li disegniamo (esattamente la logica che ho descritto nell'altro file)
    final controller = ref.read(homeProvider.notifier);

    final colors = Theme.of(context).extension<AppThemeColors>()!;

    //array dei mesi
    final mesi = ["Gennaio", "Febbraio", "Marzo", "Aprile", "Maggio", "Giugno", "Luglio", "Agosto", "Settembre", "Ottobre", "Novembre", "Dicembre"];

    //testi dinamici che cambiano in base allo stato
    final titoloMese = "${mesi[state.focusedMonth.month - 1]} ${state.focusedMonth.year}";
    final titoloImpegni = "IMPEGNI DEL ${state.selectedDate.day} ${mesi[state.selectedDate.month - 1].toUpperCase()}";

    //istanziamo il pagecontroller qui per mantenere il widget stateless (esso partirà da un index)
    final pageController = PageController(initialPage: HomeController.initialPage);

    return SafeArea( //struttura generale della pagina
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            //header dinamico
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("AGENDA", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
                    color: colors.text)),
                Text(titoloMese, style: TextStyle(fontSize: 14, color: colors.mutedText, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),

            //calendario dinamico
            _buildDynamicCalendar(context, pageController, state, controller, colors),

            const SizedBox(height: 25),

            //sottotitole della task dinamico
            Text(titoloImpegni, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold,
                color: colors.mutedText)),
            const SizedBox(height: 15),

            //lista impegni DINAMICA collegata allo stato
            Expanded(
              child: _buildImpegniList(state, controller, context, ref, colors),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  //widget privati

  //disegna lo sfondo del calendario con le varie intestazione etc..
  Widget _buildDynamicCalendar(BuildContext context, PageController pageController, HomeState state,
      HomeController controller, AppThemeColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          //header giorni della settimana
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["L", "M", "M", "G", "V", "S", "D"].map((g) => Text(g, style:
              TextStyle(color: colors.mutedText, fontWeight: FontWeight.bold, fontSize: 12))).toList(),
            ),
          ),

          //pageview per lo swipe
          SizedBox(
            height: 280,
            child: PageView.builder( //permette di fare lo swipe
              controller: pageController,
              onPageChanged: (index) => controller.changeMonth(index), //cambia mese allo swipe avvisando il controller
              itemBuilder: (context, index) { //inizia la costruzione
                final meseCorrente = controller.getDateTimeFromIndex(index);
                return _buildGrid(meseCorrente, state, controller, colors);
              },
            ),
          ),
        ],
      ),
    );
  }

  //calcola e disegna la griglia con tutti i giorni
    Widget _buildGrid(DateTime meseRiferimento, HomeState state, HomeController controller, AppThemeColors colors) {    final primoGiorno = DateTime(meseRiferimento.year, meseRiferimento.month, 1);
    final ultimoGiorno = DateTime(meseRiferimento.year, meseRiferimento.month + 1, 0);
    int offset = primoGiorno.weekday - 1;

    List<DateTime?> giorni = List.generate(offset, (i) => null); //lista vuota per i giorni
    for (int i = 1; i <= ultimoGiorno.day; i++) {
      giorni.add(DateTime(meseRiferimento.year, meseRiferimento.month, i)); //riempimento lista
    }

    return GridView.builder( //dissegna fisicamente la tabella
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7, //forza ad essere una tabella con 7 colonne
        mainAxisExtent: 45,
      ),
      itemCount: giorni.length,
      itemBuilder: (context, i) { //per ogni casella della tabella controlla se è vuota -> casella trasparente
        //se è un numero viene disegnata
        final dataGiorno = giorni[i];

        if (dataGiorno == null) return const SizedBox(); // celle vuote di offset

        //controllo se questo giorno è quello selezionato nello stato
        bool isSelected = dataGiorno.day == state.selectedDate.day &&
            dataGiorno.month == state.selectedDate.month &&
            dataGiorno.year == state.selectedDate.year;

        //calcolo dei pallini degli impegni dei giorni
        int count = state.impegni.where((imp) =>
        imp.data.day == dataGiorno.day &&
            imp.data.month == dataGiorno.month &&
            imp.data.year == dataGiorno.year).length;

        int numDots = 0;
        if (count >= 1 && count <= 2) {numDots = 1;}
        else if (count >= 3 && count <= 4) {numDots = 2;}
        else if (count >= 5) {numDots = 3;}

        return GestureDetector( //rende il giorno cliccabile
          onTap: () => controller.selectDate(dataGiorno),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30, height: 30,
                decoration: isSelected
                    ? const BoxDecoration(color: AppColors.purpleSfumatura, shape: BoxShape.circle)
                    : null,
            child: Center(
                  child: Text(
                    "${dataGiorno.day}",
                     style: TextStyle(color: isSelected ? AppColors.bianco : colors.text, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 2), // spazio

              //disegno dei pallini
              if (numDots == 0) const SizedBox(height: 4)
              else Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(numDots, (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  width: 4, height: 4,
                  decoration: const BoxDecoration(color: AppColors.purpleSfumatura, shape: BoxShape.circle),
                )),
              )
            ],
          ),
        );
      },
    );
  }

  //lista reale che legge gli impegni dallo state
  Widget _buildImpegniList(HomeState state, HomeController controller, BuildContext context,
      WidgetRef ref, AppThemeColors colors) {
    //filtro per gli impegni del giorno selezionato
    final impegniGiorno = state.impegni.where((i) =>
    i.data.day == state.selectedDate.day &&
        i.data.month == state.selectedDate.month &&
        i.data.year == state.selectedDate.year
    ).toList();

    if (impegniGiorno.isEmpty) {
      return Center(child: Text("Nessun impegno per oggi", style: TextStyle(color: colors.mutedText)));
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: impegniGiorno.length,
      itemBuilder: (context, index) {
        final impegno = impegniGiorno[index];

        return GestureDetector(
          onTap: () {
            //carica i vecchi dati dell'impegno nei controller grafici prima di effettuare il push
            ref.read(nuovoImpegnoProvider.notifier).inizializzaPerModifica(impegno);

            Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NuovoImpegnoPageUI(impegnoDaModificare: impegno))
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  width: 4, height: 40,
                  decoration: BoxDecoration(
                    color: impegno.colore, //colore dinamico dell'impegno
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(impegno.titolo, style: TextStyle(color: colors.text, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("${impegno.checklist.length} task • ${impegno.tipo.name.toUpperCase()}", style:
                      TextStyle(color: colors.mutedText, fontSize: 12)
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                  onPressed: () => controller.eliminaImpegno(impegno.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}