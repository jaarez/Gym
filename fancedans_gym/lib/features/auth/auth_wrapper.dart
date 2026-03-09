import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_controller.dart';
import 'login_screen.dart';
import '../owner/owner_home_screen.dart';
import '../client/client_home_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Verificamos si hay un usuario logueado en Firebase Auth
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        // Si no hay usuario, mostramos la pantalla de login
        if (user == null) {
          return const LoginScreen();
        }
        
        // 2. Si hay usuario, buscamos su rol en Firestore
        final userData = ref.watch(userDataProvider);
        
        return userData.when(
          data: (userModel) {
            // Si no tiene datos en Firestore aún, mostramos un error amable
            if (userModel == null) {
              return const Scaffold(
                body: Center(child: Text('Configurando tu perfil... o perfil no encontrado.')),
              );
            }
            // 3. Redirigimos según el rol
            if (userModel.role == 'owner') {
              return const OwnerHomeScreen();
            } else {
              return const ClientHomeScreen();
            }
          },
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (err, stack) => Scaffold(body: Center(child: Text('Error cargando datos: $err'))),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error de autenticación: $err'))),
    );
  }
}