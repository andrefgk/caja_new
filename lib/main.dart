import 'package:flutter/material.dart';
import 'package:caja/theme/app_theme.dart'; // Ajusta "caja" al nombre de tu paquete
import 'package:intl/date_symbol_data_local.dart';
//import 'package:caja/screens/login_screen.dart'; 
import 'package:caja/screens/caja_home_screen.dart';
//import 'package:caja/screens/register_screen.dart';// <--- Nueva importación

void main() async {
  // 2. Asegura que Flutter esté listo antes de ejecutar código asíncrono
  WidgetsFlutterBinding.ensureInitialized(); 
  
  // 3. Inicializa el formato de fechas en español de Perú
  await initializeDateFormatting('es_PE', null); 

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caja App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const CajaHomeScreen(), // <--- Cargamos el nuevo Login
    );
  }
}