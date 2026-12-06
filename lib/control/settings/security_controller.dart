import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final securityUserProvider = StreamProvider.autoDispose<User?>((ref) {
  return FirebaseAuth.instance.userChanges();
});

final securityControllerProvider = Provider<SecurityController>((ref) {
  return SecurityController();
});

class SecurityController {
  User _requireUser() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    return user;
  }

  // Modifica della password dopo una nuova autenticazione.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null || !user.providerData.any((p) => p.providerId == 'password')) {
      throw FirebaseAuthException(code: 'no-password-provider');
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword.trim(),
    );
    await user.reauthenticateWithCredential(credential);

    if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    await user.updatePassword(newPassword.trim());
  }

  // Invio del link di verifica all'indirizzo associato all'account.
  Future<void> sendVerificationEmail() async {
    final user = _requireUser();
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // Aggiornamento dello stato dopo la conferma tramite email.
  Future<void> refreshUser() async {
    await _requireUser().reload();
  }
}
