import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../persistence/firestore_repository.dart';
import 'caja_home_screen.dart'; // Para usar el modelo CuentaItem
import 'resumen_screen.dart';

class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtenemos al usuario logueado actualmente
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: Text(
          'Historial de Cierres',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // Si por alguna razón no hay usuario, mostramos un mensaje
      body: user == null
          ? const Center(
              child: Text('Debes iniciar sesión para ver tu historial'),
            )
          : FutureBuilder<List<Map<String, dynamic>>>(
              // Llamamos a nuestro repositorio para traer solo las operaciones de ESTE usuario
              future: FirestoreRepository().obtenerHistorial(user.uid),
              builder: (context, snapshot) {
                // 1. Estado de carga
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2. Estado de error
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error al cargar historial: ${snapshot.error}'),
                  );
                }

                final historiales = snapshot.data ?? [];

                // 3. Estado Vacío (Usuario nuevo)
                if (historiales.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.history_toggle_off,
                          size: 64,
                          color: AppTheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aún no tienes operaciones',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tus cierres y arqueos aparecerán aquí',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  );
                }

                // 4. Estado con Datos Reales
                return ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: historiales.length,
                  itemBuilder: (context, index) {
                    final item = historiales[index];

                    // Parseamos los datos que vienen de Firebase
                    final double total = (item['totalCuentas'] as num)
                        .toDouble();
                    final double dif = (item['diferencia'] as num).toDouble();
                    final double saldoSistema = (item['saldoSistema'] as num)
                        .toDouble();
                    final Timestamp timestamp = item['timestamp'] as Timestamp;

                    // Lógica visual
                    final bool esFaltante = dif < 0;
                    final String estadoText = dif == 0
                        ? 'Cuadrado'
                        : (esFaltante ? 'Faltante' : 'Sobrante');
                    final Color estadoColor = dif == 0
                        ? AppTheme.secondary
                        : (esFaltante ? AppTheme.error : AppTheme.secondary);

                    // Formateamos la fecha de Firebase al texto deseado
                    final fechaFormat = DateFormat(
                      "d MMM, HH:mm 'hrs'",
                      "es_PE",
                    ).format(timestamp.toDate());

                    return FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      delay: Duration(milliseconds: 50 * index),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: GestureDetector(
                          onTap: () {
                            // Mapeamos las cuentas de la BD de vuelta al modelo de la UI
                            final List<dynamic> cuentasDb =
                                item['cuentas'] ?? [];
                            final List<CuentaItem> cuentasMapeadas = cuentasDb
                                .map(
                                  (c) => CuentaItem(
                                    nombre: c['nombre'],
                                    subtipo: 'Registro guardado',
                                    monto: (c['monto'] as num).toDouble(),
                                    icono: Icons.account_balance_wallet,
                                  ),
                                )
                                .toList();

                            // Abrimos el resumen en modo solo lectura con datos de Firebase
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ResumenScreen(
                                  saldoSistema: saldoSistema,
                                  totalFisico: total,
                                  diferencia: dif,
                                  cuentas: cuentasMapeadas,
                                  esSoloLectura: true,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.outlineVariant.withOpacity(0.3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primary.withOpacity(
                                              0.08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: const Icon(
                                            LucideIcons.fileClock,
                                            color: AppTheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Cierre de Caja',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.headlineSmall,
                                            ),
                                            Text(
                                              fechaFormat,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.labelMedium,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: estadoColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        estadoText,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: estadoColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(
                                  height: 32,
                                  color: AppTheme.outlineVariant,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Cuentas',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                        Text(
                                          '\$${FormatUtils.number(total)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Diferencia',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                        Text(
                                          FormatUtils.difference(dif),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: estadoColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
