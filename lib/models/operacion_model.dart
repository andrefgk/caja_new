import 'package:cloud_firestore/cloud_firestore.dart';

class OperacionModel {
  final String userId;
  final double totalCuentas;
  final double saldoSistema;
  final double diferencia;
  final DateTime timestamp;
  final List<Map<String, dynamic>> cuentas;

  OperacionModel({
    required this.userId,
    required this.totalCuentas,
    required this.saldoSistema,
    required this.diferencia,
    required this.timestamp,
    required this.cuentas,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'totalCuentas': totalCuentas,
      'saldoSistema': saldoSistema,
      'diferencia': diferencia,
      'timestamp': Timestamp.fromDate(timestamp),
      'cuentas': cuentas,
    };
  }
}
