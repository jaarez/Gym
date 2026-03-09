class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role; 
  final String paymentStatus; 

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.paymentStatus = 'red',
  });

  // Convierte los datos de Firebase a nuestro modelo de Dart
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      email: map['email'] ?? '',
      name: map['name'] ?? 'Usuario',
      role: map['role'] ?? 'client',
      paymentStatus: map['paymentStatus'] ?? 'red',
    );
  }

  // Convierte nuestro modelo a datos para guardar en Firebase
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'paymentStatus': paymentStatus,
    };
  }
}