import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/auth_repository.dart';
import 'data/incidencia_repository.dart';
import 'logic/incidencias_controller.dart';
import 'screens/inicio_screen.dart';

/// App completa. Recibe los repositorios para poder cambiar de dónde salen los
/// datos (servidor o memoria) sin tocar las pantallas.
class AquaLuzApp extends StatelessWidget {
  const AquaLuzApp({super.key, required this.repositorio, required this.auth});

  final IncidenciaRepository repositorio;
  final AuthRepository auth;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          IncidenciasController(repositorio: repositorio, auth: auth)
            ..iniciar(),
      child: MaterialApp(
        title: 'AquaLuz Campus',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00796B)),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const InicioScreen(),
      ),
    );
  }
}
