import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_model.dart';

// Proveedor de Riverpod para acceder a este repositorio desde cualquier parte
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
});

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthRepository({required this.auth, required this.firestore});

  // Escucha si hay un usuario logueado o no
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Obtiene los datos extra del usuario (rol, estado) desde Firestore
  Future<UserModel?> getUserData(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, uid);
    }
    return null;
  }

  // Función para iniciar sesión
  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }
// Función para registrar un nuevo usuario
  Future<void> registerUser({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    // 1. Crea el usuario en Firebase Authentication
    final userCredential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    final user = userCredential.user;
    if (user != null) {
      // 2. Guarda los datos del perfil (incluyendo el rol) en Firestore
      final newUser = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        role: role,
        paymentStatus: 'green', // Todo nuevo usuario empieza al día (verde)
      );
      await firestore.collection('users').doc(user.uid).set(newUser.toMap());
    }
  }
  // Función para cerrar sesión
  Future<void> signOut() async {
    await auth.signOut();
  }
}