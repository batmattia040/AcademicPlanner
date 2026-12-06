import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:accademicplanner/theme/app_colors.dart';
import '../control/studio/studio_controller.dart';
import 'package:accademicplanner/control/home/home_controller.dart';
import 'package:accademicplanner/models/app_models.dart';


class StudioPageUI extends ConsumerWidget {
  const StudioPageUI({super.key});

  void _showTimeInputDialog(BuildContext context, WidgetRef ref) {
    final TextEditingController inputController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).extension<AppThemeColors>()!;
        return AlertDialog(
          backgroundColor: colors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Imposta minuti", style: TextStyle(color: colors.text, fontSize: 18, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: inputController,
            keyboardType: TextInputType.number, // Apre direttamente la tastiera numerica
            autofocus: true,
            style: TextStyle(color: colors.text, fontSize: 18),
            decoration: InputDecoration(
              hintText: "Inserisci durata",
              hintStyle: TextStyle(color: colors.mutedText),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.purpleSfumatura)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Annulla", style: TextStyle(color: colors.mutedText)),
            ),
            TextButton(
              onPressed: () {
                final int? minutes = int.tryParse(inputController.text);
                if (minutes != null && minutes > 0) {
                  ref.read(studioProvider.notifier).setCustomTime(minutes);
                }
                Navigator.pop(context);
              },
              child: const Text("Conferma", style: TextStyle(color: AppColors.purpleSfumatura, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    final studioState = ref.watch(studioProvider);
    final studioNotifier = ref.read(studioProvider.notifier);

    final homeState = ref.watch(homeProvider);
    final dataDiOggi = DateTime.now();

    // Filtro degli impegni: solo accademici (studio) e solo di oggi
    final impegniStudioDiOggi = homeState.impegni.where((impegno) {
      final stessoGiorno = impegno.data.year == dataDiOggi.year &&
          impegno.data.month == dataDiOggi.month &&
          impegno.data.day == dataDiOggi.day;
      final verificaStudio = impegno.tipo == TipoImpegno.accademico;
      return stessoGiorno && verificaStudio;
    }).toList();

    final Color activeColor = studioState.currentMode == "Focus"
        ? colors.success
        : colors.info;

    double progressProgress = studioState.maxSeconds > 0
        ? (studioState.remainingSeconds / studioState.maxSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Questa tab permette di vedere i timer relativi alla sessione studio, pausa corta e pausa lunga
              Container(
                height: 55,
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    _buildModeTab("Focus", activeColor, studioState.currentMode, studioNotifier.updateMode, colors),
                    _buildModeTab("Corta", activeColor, studioState.currentMode, studioNotifier.updateMode, colors),
                    _buildModeTab("Lunga", activeColor, studioState.currentMode, studioNotifier.updateMode, colors),
                  ],
                ),
              ),

              const SizedBox(height: 15),
              Text(
                "Sessione corrente: #${studioState.sessionCounter}",
                style: TextStyle(color: colors.mutedText, fontSize: 13),
              ),

              const SizedBox(height: 50),

              // TIMER -> ghiera circolare
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 280, height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.card,
                      boxShadow: [
                        BoxShadow(color: colors.timerShadowTop, offset: const Offset(-10, -10), blurRadius: 20),
                        BoxShadow(color: colors.timerShadowBottom, offset: const Offset(10, 10), blurRadius: 20),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 250, height: 250,
                    child: CircularProgressIndicator(
                      value: progressProgress,
                      strokeWidth: 6,
                      backgroundColor: colors.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                    ),
                  ),

                  GestureDetector(
                    onTap: studioState.isRunning
                        ? null // Se il timer è attivo, disabilita il tocco
                        : () => _showTimeInputDialog(context, ref), // Apre il popup di modifica
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          StopWatchTimer.getDisplayTime(
                            studioState.remainingSeconds * 1000,
                            hours: false,
                            milliSecond: false,
                          ),
                          style: TextStyle(fontSize: 65, fontWeight: FontWeight.w200, color: colors.text),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          studioState.isRunning
                              ? "${studioState.currentMode.toUpperCase()} IN CORSO"
                              : "PRONTO (TOCCA PER MODIFICARE)",
                          style: TextStyle(color: activeColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 60),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildIconButton(Icons.stop_rounded, colors.error, studioNotifier.stopSession, colors),
                  const SizedBox(width: 25),
                  _buildPlayButton(activeColor, studioState.isRunning, studioNotifier.toggleTimer),
                  const SizedBox(width: 25),
                  _buildIconButton(Icons.skip_next_rounded, colors.skipIcon, studioNotifier.handleTimerComplete, colors),
                ],
              ),
              const SizedBox(height: 40),
              _buildImpegniList(impegniStudioDiOggi, ref, colors),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeTab(String mode, Color activeColor, String currentMode, Function(String) onTap, AppThemeColors colors) {
    final bool isSelected = currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(mode),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration( color: isSelected ? activeColor : Colors.transparent, borderRadius: BorderRadius.circular(20) ),
          alignment: Alignment.center,
          child: Text(mode, style: TextStyle(color: isSelected
              ? colors.text
              : colors.inactiveTab,
          fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      ),
    );
  }

  Widget _buildPlayButton(Color activeColor, bool isRunning, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140, height: 55,
        decoration: BoxDecoration( color: activeColor.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(20), border: Border.all(color: activeColor.withValues(alpha: 0.5), width: 2) ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, color: activeColor),
            const SizedBox(width: 8),
            Text(isRunning ? "PAUSA" : "AVVIA", style: TextStyle(color: activeColor, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, Color color, VoidCallback onTap, AppThemeColors colors) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration( color: colors.card, borderRadius: BorderRadius.circular(18) ),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }

  Widget _buildImpegniList(List<Impegno> listaImpegni, WidgetRef ref, AppThemeColors colors) {
    if (listaImpegni.isEmpty) {
      return Center(
        child: Text(
          "Nessun impegno di studio per oggi!",
          style: TextStyle(color: colors.mutedText, fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: listaImpegni.length,
      itemBuilder: (context, index) {
        final impegno = listaImpegni[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(15),
          ),
          child: ExpansionTile(
            iconColor: colors.text,
            collapsedIconColor: colors.mutedText,
            leading: Container(
              width: 12, height: 12,
              decoration: BoxDecoration(color: impegno.colore, shape: BoxShape.circle),
            ),
            title: Text(
              impegno.titolo,
              style: TextStyle(color: colors.text, fontWeight: FontWeight.bold),
            ),
            children: [
              for (int i = 0; i < impegno.checklist.length; i++) ...[
                ListTile(
                  leading: IconButton(
                    icon: Icon(
                      impegno.checklist[i].completato
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: impegno.checklist[i].completato ? impegno.colore : colors.mutedText,
                    ),
                    onPressed: () => _cambiaSpuntaSottotask(ref, impegno, i),
                  ),
                  title: Text(
                    impegno.checklist[i].titolo,
                    style: TextStyle(
                      color: impegno.checklist[i].completato
                          ? colors.mutedText
                          : colors.text,
                      decoration: impegno.checklist[i].completato ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ]
            ],
          ),
        );
      },
    );
  }

  void _cambiaSpuntaSottotask(WidgetRef ref, Impegno impegno, int indiceTask) {
    // In questo modo modifichiamo direttamente la spunta: se la task è già spuntata, interagendo andiamo a togliere la spunta e viceversa
    impegno.checklist[indiceTask].completato = !impegno.checklist[indiceTask].completato;
    ref.read(homeProvider.notifier).modificaImpegno(impegno);
  }
}