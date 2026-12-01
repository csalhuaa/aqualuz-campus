import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../widgets/avisos.dart';
import '../widgets/comunes.dart';
import '../widgets/detalle_incidencia.dart';

/// Detalle a pantalla completa, usado en pantallas estrechas.
class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final incidencia = context.watch<IncidenciasController>().porId(id);
    // La barra continúa el color de la cabecera del detalle.
    final colores = incidencia == null ? null : coloresDeTipo(incidencia.tipo);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colores?.$1,
        foregroundColor: colores?.$2,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Avisos(),
            Expanded(
              child: incidencia == null
                  ? const MensajeCentral(
                      icono: Icons.search_off,
                      texto: 'Esta incidencia ya no está disponible',
                    )
                  : DetalleIncidencia(incidencia),
            ),
          ],
        ),
      ),
    );
  }
}
