import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AutenticacaoServico {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String?> cadastrarUsuario({
    required String email,
    required String senha,
    required String nome,
  }) async {
    try {
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: senha);

      await userCredential.user!.updateDisplayName(nome);

      User? user = userCredential.user;
      if (user != null) {
        Map<String, dynamic> userData = {
          'uid': user.uid,
          'nome': nome,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _db.collection('users').doc(user.uid).set(userData);
      }

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == "email-already-in-use") {
        return "Este e-mail já está cadastrado!";
      } else if (e.code == "weak-password") {
        return "A senha é muito fraca. Tente uma mais forte.";
      } else if (e.code == "invalid-email") {
        return "O formato do e-mail é inválido.";
      }
      return e.message;
    }
  }

  Future<String?> logarUsuario({
    required String email,
    required String senha,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == "invalid-credential") {
        return "E-mail ou senha inválidos.";
      }
      return e.message;
    }
  }

  Future<void> deslogar() {
    return _firebaseAuth.signOut();
  }
}
