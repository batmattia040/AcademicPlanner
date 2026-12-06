import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthState {
  final bool isLoading;
  final String? errorMessage;

  AuthState({this.isLoading = false, this.errorMessage});
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return AuthState();
  }

  // Login
  Future<bool> login(String email, String password) async {
    state = AuthState(isLoading: true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      state = AuthState(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = "Si è verificato un errore durante l'acesso.";
      if (e.code == 'user-not-found') {
        msg = "Nessun utente trovato per questa mail.";
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        msg = "Email o password errati.";
      } else if (e.code == 'invalid-email') {
        msg = "L'indirizzo email non è valido.";
      }
      state = AuthState(isLoading: false, errorMessage: msg);
      return false;
    }
  }

  // Recupero password
  Future<bool> resetPassword(String email) async {
    state = AuthState(isLoading: true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.trim(),
      );

      state = AuthState(isLoading: false);
      return true;

    } on FirebaseAuthException catch (e) {
      String msg = "Errore durante il recupero della password.";

      if (e.code == 'user-not-found') {
        state = AuthState(isLoading: false);
        return true;
      } else if (e.code == 'invalid-email') {
        msg = "L'indirizzo email non è valido.";
      } else if (e.code == 'network-request-failed') {
        msg = "Controlla la tua connessione Internet.";
      } else if (e.code == 'too-many-requests') {
        msg = "Troppi tentativi. Riprova più tardi.";
      }

      state = AuthState(
        isLoading: false,
        errorMessage: msg,
      );

      return false;
    } catch (e) {
      state = AuthState(
        isLoading: false,
        errorMessage: "Errore durante il recupero della password.",
      );

      return false;
    }
  }

  //Registrazione
  Future<bool> register({
    required String email,
    required String password,
    required String nome,
    required String matricola,
    required String corso,
  }) async {
    state = AuthState(isLoading: true);
    try {
      // Creazione utente
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Dati della Card
      if (userCredential.user != null) {
        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'nome': nome.trim(),
          'matricola': matricola.trim(),
          'corso': corso.trim(),
        });
      }

      state = AuthState(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = "Errore durante la registrazione.";
      if (e.code == 'email-already-in-use') {
        msg = "L'email è già in uso da un altro account.";
      } else if (e.code == 'weak-password') {
        msg = "La password è troppo debole 'min. 6 caratteri'.";
      }
      state = AuthState(isLoading: false, errorMessage: msg);
      return false;
    }
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});