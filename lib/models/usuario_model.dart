import 'package:cloud_firestore/cloud_firestore.dart';

class UsuarioModel {
  final String uid;
  final String email;
  final String nombre;
  final DateTime createdAt;

  UsuarioModel({
    required this.uid,
    required this.email,
    required this.nombre,
    required this.createdAt,
  });

  // Convierte el objeto a un mapa exacto para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'nombre': nombre,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
