import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../auth/auth_controller.dart';

class ClientHomeScreen extends ConsumerWidget { // <-- ASEGÚRATE QUE DIGA CLIENT
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userData = ref.watch(userDataProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facendas Gym - Mi Pase'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('¡Hola, ${userData?.name ?? "Cargando..."}!', 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            if (userData != null)
              QrImageView(
                data: userData.uid,
                version: QrVersions.auto,
                size: 250.0,
                gapless: false,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.indigo),
              ),
            const SizedBox(height: 20),
            const Text('Muestra este QR en recepción'),
          ],
        ),
      ),
    );
  }
}