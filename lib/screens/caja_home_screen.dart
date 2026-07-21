import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';
import 'resumen_screen.dart';
import '../services/auth_service.dart';
import '../widgets/currency_input_formatter.dart';
import '../utils/format_utils.dart';

class CuentaItem {
  String nombre;
  String subtipo;
  double monto;
  IconData icono;
  TextEditingController? controller;

  CuentaItem({
    required this.nombre,
    required this.subtipo,
    required this.monto,
    required this.icono,
    this.controller,
  });
}

class CajaHomeScreen extends StatefulWidget {
  const CajaHomeScreen({super.key});

  @override
  State<CajaHomeScreen> createState() => _CajaHomeScreenState();
}

class _CajaHomeScreenState extends State<CajaHomeScreen> {
  double _saldoSistema = 0.0;

  final List<CuentaItem> _cuentas = [
    CuentaItem(
      nombre: 'BCP',
      subtipo: 'Cuenta',
      monto: 0.0,
      icono: LucideIcons.landmark,
    ),
    CuentaItem(
      nombre: 'Interbank',
      subtipo: 'Cuenta',
      monto: 0.0,
      icono: LucideIcons.creditCard,
    ),
    CuentaItem(
      nombre: 'BBVA',
      subtipo: 'Cuenta',
      monto: 0.0,
      icono: LucideIcons.landmark,
    ),
    CuentaItem(
      nombre: 'Efectivo',
      subtipo: 'Billetes',
      monto: 0.0,
      icono: LucideIcons.banknote,
    ),
  ];

  double get _totalFisico {
    return _cuentas.fold(0.0, (sum, item) => sum + item.monto);
  }

  double get _diferencia {
    return _totalFisico - _saldoSistema;
  }

  late TextEditingController _saldoSistemaController;

  @override
  void initState() {
    super.initState();
    _saldoSistemaController = TextEditingController(
      text: _saldoSistema == 0.0 ? '' : FormatUtils.number(_saldoSistema),
    );
    for (var cuenta in _cuentas) {
      cuenta.controller = TextEditingController(
        text: cuenta.monto == 0.0 ? '' : FormatUtils.number(cuenta.monto),
      );
    }
  }

  @override
  void dispose() {
    _saldoSistemaController.dispose();
    for (var cuenta in _cuentas) {
      cuenta.controller?.dispose();
    }
    super.dispose();
  }

  void _mostrarAgregarCuentaModal() {
    final nombreController = TextEditingController();
    final subtipoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(LucideIcons.plusCircle, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              'Nueva Cuenta',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nombre de la cuenta',
                  hintText: 'Ej. Caja Fuerte',
                  prefixIcon: const Icon(
                    LucideIcons.wallet,
                    color: AppTheme.outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: subtipoController,
                decoration: InputDecoration(
                  labelText: 'Descripción (Opcional)',
                  hintText: 'Ej. Solo billetes grandes',
                  prefixIcon: const Icon(
                    LucideIcons.alignLeft,
                    color: AppTheme.outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.onSurfaceVariant),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final nombre = nombreController.text.trim();
              final subtipo = subtipoController.text.trim();

              if (nombre.isNotEmpty) {
                setState(() {
                  _cuentas.add(
                    CuentaItem(
                      nombre: nombre,
                      subtipo: subtipo.isEmpty ? 'Cuenta física' : subtipo,
                      monto: 0.0,
                      icono: LucideIcons.wallet,
                      controller: TextEditingController(),
                    ),
                  );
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
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        flexibleSpace: Container(
          decoration: const BoxDecoration(color: AppTheme.primary),
        ),
        elevation: 0,
        title: Row(
          children: [
            const Icon(LucideIcons.wallet, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              'Dashboard  SuperGiros',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.logOut, color: Colors.white),
            onPressed: () async {
              await AuthService().cerrarSesion();
            },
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
                FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'SALDO DEL SISTEMA',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Colors.white70,
                                    letterSpacing: 1.5,
                                  ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              LucideIcons.edit2,
                              size: 14,
                              color: Colors.white70,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '\$ ',
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(color: Colors.white, fontSize: 48),
                            ),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  '  ${_saldoSistemaController.text.isEmpty ? "0.00" : _saldoSistemaController.text}  ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        color: Colors.transparent,
                                        fontSize: 48,
                                      ),
                                ),
                                Positioned.fill(
                                  child: TextField(
                                    controller: _saldoSistemaController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [CurrencyInputFormatter()],
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: 48,
                                        ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      isCollapsed: true,
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      fillColor: Colors.transparent,
                                      hintText: '0.00',
                                      hintStyle: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(
                                            color: Colors.white54,
                                            fontSize: 48,
                                          ),
                                    ),
                                    onChanged: (val) {
                                      final numStr = val.replaceAll(',', '');
                                      setState(() {
                                        _saldoSistema =
                                            double.tryParse(numStr) ?? 0.0;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Haz click arriba para editar',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  delay: const Duration(milliseconds: 100),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Desglose Físico',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      TextButton.icon(
                        onPressed: _mostrarAgregarCuentaModal,
                        icon: const Icon(LucideIcons.plus, size: 20),
                        label: const Text('Agregar'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ..._cuentas.asMap().entries.map((entry) {
                  int index = entry.key;
                  CuentaItem cuenta = entry.value;
                  return FadeInUp(
                    duration: const Duration(milliseconds: 500),
                    delay: Duration(milliseconds: 150 + (index * 50)),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: _buildAccountCard(context, cuenta, index),
                    ),
                  );
                }),
              ],
            ),
          ),

          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 24,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Sistema',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '\$ ${FormatUtils.number(_saldoSistema)}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppTheme.outlineVariant.withOpacity(0.5),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Cuentas',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '\$ ${FormatUtils.number(_totalFisico)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppTheme.outlineVariant.withOpacity(0.5),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Diferencia',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      Icon(
                                        esExacto
                                            ? LucideIcons.checkCircle2
                                            : (esSobrante
                                                  ? LucideIcons.trendingUp
                                                  : LucideIcons.trendingDown),
                                        color: esExacto
                                            ? AppTheme.secondary
                                            : (esSobrante
                                                  ? AppTheme.secondary
                                                  : AppTheme.error),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        FormatUtils.difference(_diferencia),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: esExacto || esSobrante
                                                  ? AppTheme.secondary
                                                  : AppTheme.error,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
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
                                onGuardadoExitoso: () {
                                  setState(() {
                                    _saldoSistema = 0.0;
                                    for (var c in _cuentas) {
                                      c.monto = 0.0;
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Cerrar Operación',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context, CuentaItem cuenta, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(cuenta.icono, color: AppTheme.primary, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cuenta.nombre,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cuenta.subtipo,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '\$ ',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.onSurfaceVariant,
                                fontSize: 18,
                              ),
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Texto invisible para definir el ancho según lo escrito
                            Text(
                              '  ${cuenta.controller?.text.isEmpty == true ? "0.00" : cuenta.controller!.text}  ',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.transparent, // Invisible
                                    fontSize: 18,
                                  ),
                            ),
                            // TextField superpuesto ocupando solo el ancho del texto
                            Positioned.fill(
                              child: TextField(
                                controller: cuenta.controller,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [CurrencyInputFormatter()],
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: AppTheme.onSurface,
                                      fontSize: 18,
                                    ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  fillColor: Colors.transparent,
                                  hintText: '0.00',
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppTheme.outline,
                                        fontSize: 18,
                                      ),
                                ),
                                onChanged: (val) {
                                  final numStr = val.replaceAll(',', '');
                                  setState(() {
                                    cuenta.monto =
                                        double.tryParse(numStr) ?? 0.0;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          LucideIcons.edit2,
                          size: 14,
                          color: AppTheme.outline,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(
                  LucideIcons.trash2,
                  color: AppTheme.error,
                  size: 22,
                ),
                onPressed: () {
                  setState(() {
                    _cuentas.removeAt(index);
                  });
                },
                tooltip: 'Eliminar cuenta',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
