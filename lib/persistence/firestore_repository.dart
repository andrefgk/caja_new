import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/operacion_model.dart';
import '../models/usuario_model.dart';

class FirestoreRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Crear documento en la colección 'users' al registrarse
  Future<void> registrarUsuario(UsuarioModel usuario) async {
    await _db.collection('users').doc(usuario.uid).set(usuario.toFirestore());
  }

  // 2. Guardar el documento en la colección 'operations' tras confirmar resumen
  Future<void> guardarOperacion(OperacionModel operacion) async {
    await _db.collection('operations').add(operacion.toFirestore());
  }

  // 3. Traer las operaciones del usuario logueado para la pantalla de Historial
  Future<List<Map<String, dynamic>>> obtenerHistorial(String userId) async {
    final snapshot = await _db
        .collection('operations')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }
}
