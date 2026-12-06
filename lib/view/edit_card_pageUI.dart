import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../control/settings/settings_controller.dart';
import '../theme/app_colors.dart';

class EditCardPage extends ConsumerStatefulWidget {
  final UserModel user;
  const EditCardPage({super.key, required this.user});

  @override
  ConsumerState<EditCardPage> createState() => _EditCardPageState();
}

class _EditCardPageState extends ConsumerState<EditCardPage> {
  late final _nameCtrl = TextEditingController(text: widget.user.nome);
  late final _corsoCtrl = TextEditingController(text: widget.user.corso);
  late final _matCtrl = TextEditingController(text: widget.user.matricola);

  @override
  Widget build(BuildContext context) {
    //Per la modalità chiara/scura
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: colors.text),
            onPressed: () => Navigator.pop(context)
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Modifica Profilo", style: TextStyle(color: colors.text,
                fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),

            _buildCampi("Nome Completo", _nameCtrl, colors),
            _buildCampi("Corso di Studi", _corsoCtrl,colors),
            _buildCampi("Matricola", _matCtrl,colors),

            const Spacer(),

            // Bottone Salva
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.purpleSfumatura, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () async {
                  await ref.read(cardControllerProvider).updateCard(
                      widget.user.id, _nameCtrl.text, _corsoCtrl.text, _matCtrl.text
                  );
                  if (!context.mounted) return;
                },
                child: const Text("Salva", style: TextStyle(color: AppColors.purpleSfumatura, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 50)
          ],
        ),
      ),
    );
  }

  // Widget per i campi di testo
  Widget _buildCampi(String label, TextEditingController ctrl, AppThemeColors colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: colors.mutedText, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl,
            style: TextStyle(color: colors.text),
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}