import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/firestore_collections.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Não foi possível criar a conta.');
    }

    await user.updateDisplayName(nome.trim());
    await _firestore.collection(FirestoreCollections.users).doc(user.uid).set({
      'nome': nome.trim(),
      'email': email.trim(),
      'role': 'citizen',
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login({
    required String email,
    required String senha,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  Future<void> recuperarSenha(String email) {
    return _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }
}
