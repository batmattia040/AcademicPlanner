
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../control/settings/log_reg_controller.dart';
import '../view/register_pageUI.dart';
import '../theme/app_colors.dart';

class LoginPageUI extends ConsumerStatefulWidget {
  const LoginPageUI({super.key});

  @override
  ConsumerState<LoginPageUI> createState() => _LoginPageUIState();
}

class _LoginPageUIState extends ConsumerState<LoginPageUI> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _performLogin() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Per favore, inserisci email e password.")),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).login(
      _emailController.text,
      _passwordController.text,
    );

    if (!success && mounted) {
      final errorMsg = ref.read(authNotifierProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg ?? "Errore sconosciuto"), backgroundColor: Colors.redAccent),
      );
    }
  }

  // Richiesta recupero password
  Future<void> _performPasswordReset() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Inserisci il tuo indirizzo email."),
        ),
      );
      return;
    }

    final success = await ref
        .read(authNotifierProvider.notifier)
        .resetPassword(email);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Se l'email è associata a un account, "
                "riceverai un link per reimpostare la password.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      final errorMsg = ref.read(authNotifierProvider).errorMessage;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg ?? "Errore sconosciuto"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).extension<AppThemeColors>()!;

    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  size: 80,
                  color: AppColors.purpleSfumatura,
                ),
                const SizedBox(height: 30),

                Text(
                  "Bentornato",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Accedi",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.mutedText,
                  ),
                ),
                const SizedBox(height: 50),

                // Inserimento Email
                TextField(
                  controller: _emailController,
                  style: TextStyle(color: colors.text),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: "Email",
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: colors.card,
                    prefixIcon: Icon(Icons.email_outlined, color: colors.mutedText),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: AppColors.purpleSfumatura, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Inserimento password
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: TextStyle(color: colors.text),
                  decoration: InputDecoration(
                    hintText: "Password",
                    hintStyle: TextStyle(color: colors.mutedText),
                    filled: true,
                    fillColor: colors.card,
                    prefixIcon: Icon(Icons.lock_outline, color: colors.mutedText),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: AppColors.purpleSfumatura, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 5),

                // Recupero password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: authState.isLoading
                        ? null
                        : _performPasswordReset,
                    child: const Text(
                      "Hai dimenticato la password?",
                      style: TextStyle(
                        color: AppColors.purpleSfumatura,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                //Tasto per login
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: authState.isLoading ? null : _performLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purpleSfumatura,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),
                    child: authState.isLoading
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: AppColors.bianco,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Text(
                      "Accedi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bianco,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                //Registrazione
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPageUI()));
                  },
                  child: Text(
                    "Non hai un account? Regisrati",
                    style: TextStyle(color: colors.mutedText),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
