import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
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
  final VoidCallback? onGuardadoExitoso;

  const ResumenScreen({
    super.key,
    required this.saldoSistema,
    required this.totalFisico,
    required this.diferencia,
    required this.cuentas,
    this.esSoloLectura = false,
    this.onGuardadoExitoso,
  });

  @override
  Widget build(BuildContext context) {
    final bool esSobrante = diferencia > 0;
    final bool esExacto = diferencia == 0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primary, AppTheme.primary.withBlue(255)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Resumen de Operación',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 500),
              child: _buildStatusCard(context),
            ),
            const SizedBox(height: 24),
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: const Duration(milliseconds: 100),
              child: _buildBalanceCard(
                context,
                'SALDO SISTEMA',
                '\$${FormatUtils.number(saldoSistema)}',
                AppTheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: const Duration(milliseconds: 200),
              child: _buildBalanceCard(
                context,
                'TOTAL FÍSICO',
                '\$${FormatUtils.number(totalFisico)}',
                AppTheme.primaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: const Duration(milliseconds: 300),
              child: _buildDifferenceCard(
                context,
                diferencia,
                esSobrante,
                esExacto,
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: const Duration(milliseconds: 400),
              child: _buildBreakdownSection(context, cuentas, totalFisico),
            ),
            const SizedBox(height: 48),

            FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: const Duration(milliseconds: 500),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryContainer,
                    side: BorderSide(
                      color: AppTheme.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: const Text('Volver atrás y Editar'),
                ),
              ),
            ),

            if (!esSoloLectura) ...[
              const SizedBox(height: 16),
              FadeInUp(
                duration: const Duration(milliseconds: 500),
                delay: const Duration(milliseconds: 600),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;

                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Error: Debes iniciar sesión para guardar.',
                            ),
                            backgroundColor: AppTheme.error,
                          ),
                        );
                        return;
                      }

                      try {
                        final cuentasMapeadas = cuentas
                            .map((c) => {'nombre': c.nombre, 'monto': c.monto})
                            .toList();

                        final nuevaOperacion = OperacionModel(
                          userId: user.uid,
                          totalCuentas: totalFisico,
                          saldoSistema: saldoSistema,
                          diferencia: diferencia,
                          timestamp: DateTime.now(),
                          cuentas: cuentasMapeadas,
                        );

                        await FirestoreRepository().guardarOperacion(
                          nuevaOperacion,
                        );

                        onGuardadoExitoso?.call();

                        if (context.mounted) {
                          final nav = Navigator.of(
                            context,
                            rootNavigator: true,
                          );
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => Center(
                              child: ZoomIn(
                                duration: const Duration(milliseconds: 500),
                                child: Container(
                                  padding: const EdgeInsets.all(32),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.secondary.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        LucideIcons.checkCircle2,
                                        color: AppTheme.secondary,
                                        size: 64,
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Guardado Exitoso',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.secondary,
                                              decoration: TextDecoration.none,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );

                          await Future.delayed(
                            const Duration(milliseconds: 1500),
                          );

                          nav.pop(); // Close success dialog
                          nav.pop(); // Pop back to dashboard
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
                    icon: const Icon(LucideIcons.checkCircle2, size: 24),
                    label: const Text(
                      'Confirmar y Guardar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      elevation: 6,
                      shadowColor: AppTheme.primary.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    String formatearFechaActual() {
      final formatter = DateFormat("EEEE, d 'de' MMMM, HH:mm", "es_PE");
      String fechaStr = formatter.format(DateTime.now());
      return "${fechaStr[0].toUpperCase()}${fechaStr.substring(1)}";
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.calendarDays,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cierre de Caja',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatearFechaActual(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: esSoloLectura
                  ? AppTheme.secondary.withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              esSoloLectura ? 'Completado' : 'Borrador',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: esSoloLectura
                    ? AppTheme.secondary
                    : Colors.orange.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(
    BuildContext context,
    String title,
    String amount,
    Color amountColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.5,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            amount,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: amountColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifferenceCard(
    BuildContext context,
    double dif,
    bool esSobrante,
    bool esExacto,
  ) {
    final colorTema = esExacto || esSobrante
        ? AppTheme.secondary
        : AppTheme.error;
    final bgTema = colorTema.withOpacity(0.1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: bgTema,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorTema.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            'DIFERENCIA FINAL',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.5,
              color: colorTema,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                esExacto
                    ? LucideIcons.checkCircle2
                    : (esSobrante
                          ? LucideIcons.arrowUpRight
                          : LucideIcons.arrowDownRight),
                color: colorTema,
                size: 32,
              ),
              const SizedBox(width: 8),
              Text(
                FormatUtils.difference(dif),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: colorTema,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: colorTema,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              esExacto
                  ? 'Cuadrado Perfectamente'
                  : (esSobrante ? 'Sobrante Registrado' : 'Faltante Detectado'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection(
    BuildContext context,
    List<CuentaItem> listaCuentas,
    double total,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Desglose Físico',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${listaCuentas.length} items',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.outlineVariant),
          ...listaCuentas.map(
            (c) => Column(
              children: [
                _buildBreakdownItem(
                  context,
                  c.icono,
                  c.nombre,
                  c.subtipo,
                  c.monto,
                ),
                const Divider(height: 1, color: AppTheme.outlineVariant),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Ingresado',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '\$${FormatUtils.number(total)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    double amount,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          Text(
            '\$${FormatUtils.number(amount)}',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
