import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../control/settings/security_controller.dart';
import '../theme/app_colors.dart';

class SecurityPageUI extends ConsumerStatefulWidget {
  const SecurityPageUI({super.key});

  @override
  ConsumerState<SecurityPageUI> createState() => _SecurityPageUIState();
}

class _SecurityPageUIState extends ConsumerState<SecurityPageUI> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _isLoading = false;
  bool _showPasswordForm = false;

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _clearPasswords() {
    _currentPassword.clear();
    _newPassword.clear();
    _confirmPassword.clear();
  }

  // Messaggi relativi alle operazioni di sicurezza.
  String _errorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'La password attuale non è corretta.';
      case 'weak-password':
        return 'La nuova password non soddisfa i requisiti di sicurezza.';
      case 'network-request-failed':
        return 'Controlla la tua connessione Internet.';
      case 'too-many-requests':
        return 'Troppi tentativi. Riprova più tardi.';
      case 'requires-recent-login':
      case 'user-token-expired':
      case 'no-current-user':
      case 'user-not-found':
        return 'Accedi nuovamente al tuo account e riprova.';
      case 'no-password-provider':
        return 'Il tuo account non utilizza una password.';
      default:
        return 'Non è stato possibile completare l’operazione.';
    }
  }

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.redAccent : Colors.green,
      ),
    );
  }

  // Impedisce l'esecuzione contemporanea di più richieste.
  Future<void> _runAction(
    Future<void> Function() action,
    String successMessage, {
    VoidCallback? onSuccess,
  }) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      await action();
      if (!mounted) return;
      onSuccess?.call();
      _showMessage(successMessage);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(_errorMessage(e), error: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Si è verificato un errore. Riprova.', error: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _changePassword() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final currentPassword = _currentPassword.text.trim();
    final newPassword = _newPassword.text.trim();
    final controller = ref.read(securityControllerProvider);

    await _runAction(
      () => controller.changePassword(currentPassword, newPassword),
      'Password modificata correttamente.',
      onSuccess: () {
        _clearPasswords();
        setState(() => _showPasswordForm = false);
      },
    );
  }

  Widget _passwordField(
    TextEditingController controller,
    String label,
    AppThemeColors colors,
    String? Function(String?) validator,
  ) {
    return TextFormField(
      controller: controller,
      enabled: !_isLoading,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(color: colors.text),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colors.mutedText),
        filled: true,
        fillColor: colors.background,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;
    final userAsync = ref.watch(securityUserProvider);
    final controller = ref.read(securityControllerProvider);
    final cardDecoration = BoxDecoration(
      color: colors.card,
      borderRadius: BorderRadius.circular(15),
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Sicurezza'),
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: userAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.purpleSfumatura),
        ),
        error: (_, _) => Center(
          child: Text('Impossibile caricare l’account.', style: TextStyle(color: colors.text)),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Text('Accedi nuovamente al tuo account.', style: TextStyle(color: colors.text)),
            );
          }
          final canChangePassword = user.email != null &&
              user.providerData.any((p) => p.providerId == 'password');

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.security, size: 60, color: AppColors.purpleSfumatura),
                  const SizedBox(height: 12),
                  Text('Proteggi il tuo account', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colors.text)),
                  const SizedBox(height: 6),
                  Text('Gestisci le credenziali di accesso', textAlign: TextAlign.center,
                    style: TextStyle(color: colors.settingsSubtitle)),
                  const SizedBox(height: 30),

                  // Informazioni account e verifica dell'indirizzo email.
                  Container(
                    decoration: cardDecoration,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.email_outlined, color: AppColors.purpleSfumatura),
                          title: Text('Indirizzo email', style: TextStyle(color: colors.text, fontWeight: FontWeight.w600)),
                          subtitle: Text(user.email ?? 'Non disponibile', style: TextStyle(color: colors.settingsSubtitle)),
                        ),
                        Divider(color: colors.divider, indent: 10, endIndent: 10),
                        ListTile(
                          leading: Icon(
                            user.emailVerified ? Icons.verified_user_outlined : Icons.info_outline,
                            color: user.emailVerified ? colors.success : AppColors.purpleSfumatura,
                          ),
                          title: Text('Verifica email', style: TextStyle(color: colors.text, fontWeight: FontWeight.w600)),
                          subtitle: Text(user.emailVerified ? 'Email verificata' : 'Email non verificata',
                            style: TextStyle(color: user.emailVerified ? colors.success : colors.settingsSubtitle)),
                        ),
                        if (!user.emailVerified && user.email != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: AppColors.purpleSfumatura),
                              onPressed: _isLoading ? null : () => _runAction(
                                controller.sendVerificationEmail,
                                'Controlla la posta in arrivo e lo spam per il link di verifica.',
                              ),
                              child: const Text('Invia email di verifica'),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: AppColors.purpleSfumatura),
                            onPressed: _isLoading ? null : () => _runAction(
                              controller.refreshUser,
                              'Stato della verifica aggiornato.',
                            ),
                            child: const Text('Aggiorna stato verifica'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Modifica della password.
                  Container(
                    decoration: cardDecoration,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.lock_outline, color: AppColors.purpleSfumatura),
                          title: Text('Cambia password', style: TextStyle(color: colors.text, fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            canChangePassword ? 'Aggiorna la password di accesso' : 'Non disponibile per questo account',
                            style: TextStyle(color: colors.settingsSubtitle),
                          ),
                          trailing: Icon(_showPasswordForm ? Icons.expand_less : Icons.expand_more, color: colors.settingsSubtitle),
                          onTap: _isLoading || !canChangePassword ? null : () {
                            if (_showPasswordForm) _clearPasswords();
                            setState(() => _showPasswordForm = !_showPasswordForm);
                          },
                        ),
                        if (_showPasswordForm && canChangePassword)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _passwordField(_currentPassword, 'Password attuale', colors, (value) {
                                    if ((value ?? '').trim().isEmpty) return 'Inserisci la password attuale';
                                    return null;
                                  }),
                                  const SizedBox(height: 15),
                                  _passwordField(_newPassword, 'Nuova password', colors, (value) {
                                    final password = (value ?? '').trim();
                                    if (password.length < 6) return 'Inserisci almeno 6 caratteri';
                                    if (password == _currentPassword.text.trim()) return 'Scegli una password diversa';
                                    return null;
                                  }),
                                  const SizedBox(height: 15),
                                  _passwordField(_confirmPassword, 'Conferma nuova password', colors, (value) {
                                    if ((value ?? '').trim() != _newPassword.text.trim()) return 'Le password non coincidono';
                                    return null;
                                  }),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _changePassword,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.purpleSfumatura,
                                        foregroundColor: AppColors.bianco,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      ),
                                      child: const Text('Salva nuova password'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator(color: AppColors.purpleSfumatura)),
                  ],
                  const SizedBox(height: 20),

                  // Informazioni sulla gestione delle credenziali.
                  Container(
                    decoration: cardDecoration,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline, color: AppColors.purpleSfumatura),
                            const SizedBox(width: 10),
                            Expanded(child: Text('Informazioni sulla sicurezza',
                              style: TextStyle(fontWeight: FontWeight.bold, color: colors.text))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Le password sono gestite da Firebase Authentication e non vengono salvate nel database Cloud Firestore. '
                          'Utilizza una password unica e non condividere i link di recupero con altre persone.',
                          style: TextStyle(color: colors.settingsSubtitle, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
