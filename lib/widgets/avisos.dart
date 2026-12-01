import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';

/// Avisos de conexión y de operaciones que fallaron.
class Avisos extends StatelessWidget {
  const Avisos({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final colores = Theme.of(context).colorScheme;
    final error = controlador.errorOperacion;
    final sinSincronizar =
        !controlador.cargando &&
        (controlador.desdeCache || controlador.cambiosPendientes);

    return Column(
      children: [
        if (sinSincronizar)
          Material(
            color: colores.tertiaryContainer,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.cloud_off),
              title: Text(
                controlador.cambiosPendientes
                    ? 'Hay cambios por sincronizar'
                    : 'Sin conexión: se muestran los datos guardados',
              ),
            ),
          ),
        if (error != null)
          Material(
            color: colores.errorContainer,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.error_outline),
              title: Text(error),
              trailing: IconButton(
                tooltip: 'Cerrar aviso',
                icon: const Icon(Icons.close),
                onPressed: controlador.limpiarErrorOperacion,
              ),
            ),
          ),
      ],
    );
  }
}
