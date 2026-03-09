import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_repository.dart';
import 'user_model.dart';

// 1. Proveedor del estado de autenticación (Firebase)
final authStateProvider = StreamProvider<User?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

// 2. Proveedor de los datos del usuario (Firestore)
final userDataProvider = FutureProvider<UserModel?>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  
  final authRepo = ref.watch(authRepositoryProvider);
  return await authRepo.getUserData(user.uid);
});

// 3. Controlador de lógica (Login, Registro, Logout)
// Usamos NotifierProvider que es el estándar actual
final authControllerProvider = NotifierProvider<AuthController, bool>(() {
  return AuthController();
});

class AuthController extends Notifier<bool> {
  @override
  bool build() => false; // false significa "no está cargando"

  Future<void> signIn(String email, String password) async {
    state = true;
    try {
      await ref.read(authRepositoryProvider).signIn(email, password);
    } finally {
      state = false;
    }
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
  }

  Future<void> register(String email, String password, String name, String role) async {
    state = true;
    try {
      await ref.read(authRepositoryProvider).registerUser(
        email: email, 
        password: password, 
        name: name, 
        role: role,
      );
    } finally {
      state = false;
    }
  }
}