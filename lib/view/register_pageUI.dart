import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../control/settings/log_reg_controller.dart';
import '../theme/app_colors.dart';

class RegisterPageUI extends ConsumerStatefulWidget {
  const RegisterPageUI({super.key});

  @override
  ConsumerState<RegisterPageUI> createState() => _RegisterPageUIState();
}

class _RegisterPageUIState extends ConsumerState<RegisterPageUI> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nomeController = TextEditingController();
  final _matricolaController = TextEditingController();
  final _corsoController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nomeController.dispose();
    _matricolaController.dispose();
    _corsoController.dispose();
    super.dispose();
  }

  void _performRegistration() async {
    // Controllo i campi che sono vuoti
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty ||
        _nomeController.text.isEmpty || _matricolaController.text.isEmpty || _corsoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Per favore, compila tutti i campi.")),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).register(
      email: _emailController.text,
      password: _passwordController.text,
      nome: _nomeController.text,
      matricola: _matricolaController.text,
      corso: _corsoController.text,
    );

    if (success && mounted) {
      Navigator.pop(context);
    } else if (mounted) {
      final errorMsg = ref.read(authNotifierProvider).errorMessage;

      final colors = Theme.of(context).extension<AppThemeColors>()!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg ?? "Errore sconosciuto"), backgroundColor: colors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).extension<AppThemeColors>()!;

    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Benvenuto",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: colors.text),
                ),
                const SizedBox(height: 8),
                Text(
                  "Inserisci i tuoi dati accademici",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: colors.mutedText),
                ),
                const SizedBox(height: 40),

                _buildTextField(_nomeController, "Nome e Cognome", Icons.person_outline, colors),
                const SizedBox(height: 15),
                _buildTextField(_matricolaController, "Matricola", Icons.badge_outlined, colors),
                const SizedBox(height: 15),
                _buildTextField(_corsoController, "Corso di Laurea", Icons.school_outlined, colors),
                const SizedBox(height: 15),
                _buildTextField(_emailController, "Email Universitaria", Icons.email_outlined, colors),
                const SizedBox(height: 15),
                _buildTextField(_passwordController, "Password", Icons.lock_outline, colors, isPassword: true),
                const SizedBox(height: 40),

                // Bottone Registrati
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: authState.isLoading ? null : _performRegistration,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purpleSfumatura,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: authState.isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Text("Registrati", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, AppThemeColors colors, {bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword,
      style: TextStyle(color: colors.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: colors.mutedText),
        filled: true,
        fillColor: colors.card,
        prefixIcon: Icon(icon, color: colors.mutedText),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: AppColors.purpleSfumatura, width: 2)),
      ),
    );
  }
}