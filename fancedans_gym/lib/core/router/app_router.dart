import '../../features/auth/register_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/auth_wrapper.dart';
import '../../features/owner/owner_home_screen.dart';
import '../../features/client/client_home_screen.dart';
import '../../features/owner/owner_home_screen.dart';
import '../../features/client/client_home_screen.dart';


final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        // Nuestra ruta inicial ahora es el AuthWrapper, él decide a dónde llevarnos
        builder: (context, state) => const AuthWrapper(),
      ),
      // Mantenemos estas rutas por si necesitamos navegar a ellas directamente después
      GoRoute(
        path: '/owner',
        builder: (context, state) => const OwnerHomeScreen(),
      ),
      GoRoute(
        path: '/client',
        builder: (context, state) => const ClientHomeScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
    ],
  );
});