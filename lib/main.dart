import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart'; // <--- Importación de Firebase
import 'firebase_options.dart'; // <--- Archivo generado por flutterfire
import 'package:caja/theme/app_theme.dart'; 
import 'package:caja/screens/main_app_shell.dart'; 
import 'package:caja/screens/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  
  // Inicializamos Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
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
      home: const AuthGate(), // <--- Firebase ahora decide qué pantalla mostrar
    );
  }
}