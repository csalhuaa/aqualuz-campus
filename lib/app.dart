import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/auth_repository.dart';
import 'data/incidencia_repository.dart';
import 'logic/incidencias_controller.dart';
import 'screens/inicio_screen.dart';
import 'theme/tema.dart';
import 'widgets/selector_foto.dart';

/// App completa. Recibe los repositorios para poder cambiar de dónde salen los
/// datos (servidor o memoria) sin tocar las pantallas.
class AquaLuzApp extends StatelessWidget {
  const AquaLuzApp({
    super.key,
    required this.repositorio,
    required this.auth,
    this.elegirFoto = elegirFotoDelDispositivo,
  });

  final ElegirFoto elegirFoto;

  final IncidenciaRepository repositorio;
  final AuthRepository auth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ElegirFoto>.value(value: elegirFoto),
        ChangeNotifierProvider(
          create: (_) =>
              IncidenciasController(repositorio: repositorio, auth: auth)
                ..iniciar(),
        ),
      ],
      child: MaterialApp(
        title: 'AquaLuz Campus',
        debugShowCheckedModeBanner: false,
        theme: crearTema(),
        home: const InicioScreen(),
      ),
    );
  }
}
