import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'resumen_screen.dart';

class CuentaItem {
  String nombre;
  String subtipo;
  double monto;
  IconData icono;

  CuentaItem({
    required this.nombre,
    required this.subtipo,
    required this.monto,
    required this.icono,
  });
}

class CajaHomeScreen extends StatefulWidget {
  const CajaHomeScreen({super.key});

  @override
  State<CajaHomeScreen> createState() => _CajaHomeScreenState();
}

class _CajaHomeScreenState extends State<CajaHomeScreen> {
  // Saldo del sistema ahora es editable
  double _saldoSistema = 12450.00;

  final List<CuentaItem> _cuentas = [
    CuentaItem(nombre: 'Efectivo en Caja', subtipo: 'Billetes y monedas', monto: 4200.00, icono: Icons.payments),
    CuentaItem(nombre: 'Banco Principal', subtipo: 'Transferencias', monto: 6100.00, icono: Icons.account_balance),
    CuentaItem(nombre: 'Terminal POS', subtipo: 'Tarjetas', monto: 2150.00, icono: Icons.point_of_sale),
  ];

  double get _totalFisico {
    return _cuentas.fold(0.0, (sum, item) => sum + item.monto);
  }

  double get _diferencia {
    return _totalFisico - _saldoSistema;
  }

  // Diálogo genérico con teclado numérico para editar cualquier monto
  void _mostrarTecladoNumerico({
    required String titulo,
    required double valorActual,
    required ValueChanged<double> onGuardar,
  }) {
    final controller = TextEditingController(text: valorActual.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo, style: Theme.of(context).textTheme.headlineSmall),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          style: Theme.of(context).textTheme.headlineMedium,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final nuevoMonto = double.tryParse(controller.text) ?? valorActual;
              onGuardar(nuevoMonto);
              Navigator.pop(context);
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }

  // Modal simplificado para agregar cuenta (Solo Nombre y Descripción)
  void _mostrarAgregarCuentaModal() {
    final nombreController = TextEditingController();
    final subtipoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Nueva Cuenta', style: Theme.of(context).textTheme.headlineSmall),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nombre de la cuenta (Obligatorio)'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: subtipoController,
                decoration: const InputDecoration(labelText: 'Descripción (Opcional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final nombre = nombreController.text.trim();
              final subtipo = subtipoController.text.trim();

              if (nombre.isNotEmpty) {
                setState(() {
                  _cuentas.add(CuentaItem(
                    nombre: nombre,
                    subtipo: subtipo.isEmpty ? 'Cuenta física' : subtipo,
                    monto: 0.0, // Inicia en 0 para que el usuario le dé click y lo edite al toque
                    icono: Icons.account_balance_wallet,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Crear Cuenta'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool esSobrante = _diferencia > 0;
    final bool esExacto = _diferencia == 0;

    return Scaffold(
      backgroundColor: AppTheme.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            const Icon(Icons.account_balance_wallet, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text('Caja App', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.onSurfaceVariant),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                // 1. Tarjeta Saldo del Sistema (Editable con click en el monto)
                InkWell(
                  onTap: () {
                    _mostrarTecladoNumerico(
                      titulo: 'Editar Saldo del Sistema',
                      valorActual: _saldoSistema,
                      onGuardar: (nuevoValor) {
                        setState(() {
                          _saldoSistema = nuevoValor;
                        });
                      },
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('SALDO DEL SISTEMA', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2)),
                            const SizedBox(width: 4),
                            const Icon(Icons.edit, size: 14, color: AppTheme.outline),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('\$ ${_saldoSistema.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(height: 8),
                        Text('Toca el monto para editar', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.primaryContainer)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Título y Botón Agregar Cuenta Simplificado
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Desglose Físico', style: Theme.of(context).textTheme.headlineSmall),
                    TextButton.icon(
                      onPressed: _mostrarAgregarCuentaModal,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Agregar cuenta'),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Lista de Cuentas Físicas
                ..._cuentas.asMap().entries.map((entry) {
                  int index = entry.key;
                  CuentaItem cuenta = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _buildAccountCard(context, cuenta, index),
                  );
                }),
              ],
            ),
          ),
          
          // Panel Inferior con Cálculos en Vivo
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.outlineVariant.withOpacity(0.3))),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, -8))],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Sistema', style: Theme.of(context).textTheme.labelSmall),
                          Text('\$ ${_saldoSistema.toStringAsFixed(2)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Físico', style: Theme.of(context).textTheme.labelSmall),
                          Text('\$ ${_totalFisico.toStringAsFixed(2)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Container(width: 1, height: 30, color: AppTheme.outlineVariant.withOpacity(0.5)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Diferencia', style: Theme.of(context).textTheme.labelSmall),
                          Row(
                            children: [
                              Icon(
                                esExacto ? Icons.check_circle : (esSobrante ? Icons.arrow_upward : Icons.arrow_downward),
                                color: esExacto ? AppTheme.secondary : (esSobrante ? AppTheme.secondary : AppTheme.error),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_diferencia >= 0 ? '+' : ''}\$ ${_diferencia.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: esExacto || esSobrante ? AppTheme.secondary : AppTheme.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ResumenScreen(
                              saldoSistema: _saldoSistema,
                              totalFisico: _totalFisico,
                              diferencia: _diferencia,
                              cuentas: _cuentas,
                            ),
                          ),
                        );
                      },
                      child: const Text('Guardar Operación'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        selectedIndex: 0,
        indicatorColor: AppTheme.secondaryContainer,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Caja'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
        ],
      ),
    );
  }

  // Tarjeta de cuenta con monto interactivo (clic para abrir teclado numérico)
  Widget _buildAccountCard(BuildContext context, CuentaItem cuenta, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(cuenta.icono, color: AppTheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cuenta.nombre, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                Text(cuenta.subtipo, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          // Al hacer clic en el monto se abre el teclado numérico de edición
          InkWell(
            onTap: () {
              _mostrarTecladoNumerico(
                titulo: 'Editar ${cuenta.nombre}',
                valorActual: cuenta.monto,
                onGuardar: (nuevoValor) {
                  setState(() {
                    _cuentas[index].monto = nuevoValor;
                  });
                },
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '\$ ${cuenta.monto.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.primaryContainer),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit, size: 14, color: AppTheme.outline),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 20),
            onPressed: () {
              setState(() {
                _cuentas.removeAt(index);
              });
            },
          ),
        ],
      ),
    );
  }
} 