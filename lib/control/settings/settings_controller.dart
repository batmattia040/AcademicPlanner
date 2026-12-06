import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String id;
  final String nome;
  final String matricola;
  final String corso;

  UserModel({
    required this.id,
    required this.nome,
    required this.matricola,
    required this.corso,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    String nomeCompleto = map['nome'];

    return UserModel(
      id: documentId,
      nome: nomeCompleto,
      matricola: map['matricola'],
      corso: (map['corso']).toString().toUpperCase(),
    );
  }
}

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(authStateProvider).value;

  if (user == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      return UserModel.fromMap(snapshot.data()!, snapshot.id);
    }
    return null;
  });
});

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController();
});

class AuthController {
  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }
}

class CardController {
  Future<void> updateCard(String uid, String nome, String corso, String matricola) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'nome': nome,
      'corso': corso,
      'matricola': matricola,
    }, SetOptions(merge: true));
  }
}
final cardControllerProvider = Provider((ref) => CardController());

final notificationsEnabledProvider = StateProvider<bool>((ref) => true);