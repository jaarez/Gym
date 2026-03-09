import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_controller.dart';

class OwnerHomeScreen extends ConsumerStatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  ConsumerState<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends ConsumerState<OwnerHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facendas Gym', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          )
        ],
      ),
      // INSTRUCCIÓN 2: El cuerpo ahora decide qué función mostrar según el índice
      body: _currentIndex == 0
          ? _buildClientsList(firestore)
          : _currentIndex == 1
              ? _buildQRScanner(context)
              : const Center(child: Text('Ajustes del Gimnasio')),
              
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Escanear QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Próximamente: Agregar cliente')),
                );
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Nuevo Cliente'),
            )
          : null,
    );
  }

  // --- FUNCIONES DE APOYO (Paso 3) ---

  // 1. Genera la lista de clientes desde Firestore
  Widget _buildClientsList(FirebaseFirestore firestore) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection('users')
          .where('role', isEqualTo: 'client')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Error al cargar'));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('Sin clientes registrados'));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final isPaid = data['paymentStatus'] == 'green';

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isPaid ? Colors.green : Colors.red,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(data['name'] ?? 'Cliente'),
              subtitle: Text(isPaid ? 'Al día' : 'Pago pendiente'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            );
          },
        );
      },
    );
  }

  // 2. Genera la interfaz visual del Escáner
  Widget _buildQRScanner(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text('Apunta al código QR del cliente', 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.indigo, width: 4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_scanner, size: 80, color: Colors.indigo),
                  SizedBox(height: 10),
                  Text('Cámara lista', style: TextStyle(color: Colors.indigo)),
                ],
              ),
            ),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Simulando escaneo...')),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
          icon: const Icon(Icons.camera_alt),
          label: const Text('Activar Cámara'),
        ),
        const SizedBox(height: 50),
      ],
    );
  }
}