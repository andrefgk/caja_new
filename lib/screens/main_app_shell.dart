import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'caja_home_screen.dart';
import 'historial_screen.dart';

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;

  // Las dos pantallas que vivirán dentro del contenedor
  final List<Widget> _screens = [
    const CajaHomeScreen(),
    const HistorialScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Solo cambiamos el body dependiendo del índice seleccionado
      body: _screens[_selectedIndex],
      
      // La barra de navegación ahora vive aquí, no en las pantallas individuales
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        selectedIndex: _selectedIndex,
        indicatorColor: AppTheme.secondaryContainer,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Caja'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
        ],
      ),
    );
  }
}