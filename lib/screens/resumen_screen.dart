import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import 'caja_home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/operacion_model.dart';
import '../persistence/firestore_repository.dart';

class ResumenScreen extends StatelessWidget {
  final double saldoSistema;
  final double totalFisico;
  final double diferencia;
  final List<CuentaItem> cuentas;
  final bool esSoloLectura;
  final VoidCallback? onGuardadoExitoso; // <--- Agregamos este callback

  const ResumenScreen({
    super.key,
    required this.saldoSistema,
    required this.totalFisico,
    required this.diferencia,
    required this.cuentas,
    this.esSoloLectura = false,
    this.onGuardadoExitoso, // <--- Lo pedimos en el constructor
  });

  @override
  Widget build(BuildContext context) {
    final bool esSobrante = diferencia > 0;
    final bool esExacto = diferencia == 0;

    return Scaffold(
      backgroundColor: AppTheme.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceContainerLow,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.onSurfaceVariant),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Resumen de Operación',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppTheme.primaryContainer,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildStatusCard(context),
            const SizedBox(height: 16),
            _buildBalanceCard(context, 'SALDO SISTEMA', '\$${saldoSistema.toStringAsFixed(2)}', AppTheme.onSurface),
            const SizedBox(height: 16),
            _buildBalanceCard(context, 'TOTAL CUENTAS', '\$${totalFisico.toStringAsFixed(2)}', AppTheme.primaryContainer),
            const SizedBox(height: 16),
            _buildDifferenceCard(context, diferencia, esSobrante, esExacto),
            const SizedBox(height: 24),
            _buildBreakdownSection(context, cuentas, totalFisico),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryContainer,
                  side: const BorderSide(color: AppTheme.primaryContainer),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Volver Atrás'),
              ),
            ),
            const SizedBox(height: 12),
            
            if (!esSoloLectura)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                  // 1. Verificamos si hay un usuario logueado
                  final user = FirebaseAuth.instance.currentUser;
                  
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Error: Debes iniciar sesión para guardar.'),
                        backgroundColor: AppTheme.error,
                      ),
                    );
                    return; // Detenemos la ejecución
                  }

                  try {
                    // 2. Transformamos nuestras cuentas de la UI al formato de Firebase
                    final cuentasMapeadas = cuentas.map((c) => {
                      'nombre': c.nombre,
                      'monto': c.monto,
                    }).toList();

                    // 3. Creamos el modelo de la operación
                    final nuevaOperacion = OperacionModel(
                      userId: user.uid,
                      totalCuentas: totalFisico,
                      saldoSistema: saldoSistema,
                      diferencia: diferencia,
                      timestamp: DateTime.now(),
                      cuentas: cuentasMapeadas,
                    );

                    // 4. Lo enviamos a nuestro repositorio
                    await FirestoreRepository().guardarOperacion(nuevaOperacion);

                    // 5. Limpiamos la caja y mostramos éxito
                    onGuardadoExitoso?.call();
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('¡Operación guardada exitosamente!')),
                      );
                      Navigator.pop(context);
                    }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Hubo un error al guardar: $e'),
                            backgroundColor: AppTheme.error,
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Confirmar y Guardar'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    String formatearFechaActual() {
      final formatter = DateFormat("EEEE, d 'de' MMMM 'de' yyyy, HH:mm", "es_PE");
      String fechaStr = formatter.format(DateTime.now());
      return "${fechaStr[0].toUpperCase()}${fechaStr.substring(1)}";
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cierre de Caja', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(formatearFechaActual(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.onSurfaceVariant)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: esSoloLectura ? AppTheme.secondary.withOpacity(0.1) : AppTheme.primaryContainer.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              esSoloLectura ? 'Completado' : 'Pendiente de\nConfirmación',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: esSoloLectura ? AppTheme.secondary : AppTheme.primaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, String title, String amount, Color amountColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text(amount, style: Theme.of(context).textTheme.displayMedium?.copyWith(color: amountColor)),
        ],
      ),
    );
  }

  Widget _buildDifferenceCard(BuildContext context, double dif, bool esSobrante, bool esExacto) {
    final colorTema = esExacto || esSobrante ? AppTheme.secondary : AppTheme.error;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text('DIFERENCIA', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                esExacto ? Icons.check_circle : (esSobrante ? Icons.arrow_upward : Icons.arrow_downward),
                color: colorTema,
                size: 32,
              ),
              const SizedBox(width: 8),
              Text(
                '${dif >= 0 ? '+' : ''}\$${dif.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(color: colorTema),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: colorTema.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              esExacto ? 'Cuadrado' : (esSobrante ? 'Sobrante' : 'Faltante'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colorTema),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection(BuildContext context, List<CuentaItem> listaCuentas, double total) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('Desglose de Cuentas', style: Theme.of(context).textTheme.headlineSmall),
                ),
                Text('${listaCuentas.length} items ingresados', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.onSurfaceVariant)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.outlineVariant),
          ...listaCuentas.map((c) => Column(
            children: [
              _buildBreakdownItem(context, c.icono, c.nombre, c.subtipo, '\$${c.monto.toStringAsFixed(2)}'),
              const Divider(height: 1, color: AppTheme.outlineVariant),
            ],
          )),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Sumado', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                Text('\$${total.toStringAsFixed(2)}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.primaryContainer)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(BuildContext context, IconData icon, String title, String subtitle, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppTheme.onSurfaceVariant, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          Text(amount, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}