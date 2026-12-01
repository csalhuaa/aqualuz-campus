/// Piezas de interfaz que usan varias pantallas.
library;

import 'package:flutter/material.dart';

import '../models/incidencia.dart';

/// A partir de este ancho se muestra la distribución de pantalla amplia.
const double anchoAmplio = 840;

bool esPantallaAmplia(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= anchoAmplio;

String formatoFecha(DateTime fecha) {
  final local = fecha.toLocal();
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(local.day)}/${dos(local.month)}/${local.year} '
      '${dos(local.hour)}:${dos(local.minute)}';
}

String textoEspera(int dias) => switch (dias) {
  0 => 'Reportada hoy',
  1 => 'Hace 1 día',
  _ => 'Hace $dias días',
};

IconData iconoDeTipo(TipoIncidencia tipo) => switch (tipo) {
  TipoIncidencia.fugaAgua => Icons.water_drop_outlined,
  TipoIncidencia.energiaEncendida => Icons.lightbulb_outline,
};

/// Mensaje centrado para listas vacías y errores.
class MensajeCentral extends StatelessWidget {
  const MensajeCentral({
    super.key,
    required this.icono,
    required this.texto,
    this.accion,
  });

  final IconData icono;
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(icono, size: 48, color: Theme.of(context).colorScheme.outline),
            Text(texto, textAlign: TextAlign.center),
            ?accion,
          ],
        ),
      ),
    );
  }
}

/// Etiqueta de color según el estado.
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado(this.estado, {super.key});

  final EstadoIncidencia estado;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final (fondo, texto) = switch (estado) {
      EstadoIncidencia.pendiente => (
        colores.errorContainer,
        colores.onErrorContainer,
      ),
      EstadoIncidencia.enProceso => (
        colores.tertiaryContainer,
        colores.onTertiaryContainer,
      ),
      EstadoIncidencia.atendida => (
        colores.secondaryContainer,
        colores.onSecondaryContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado.etiqueta,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: texto),
      ),
    );
  }
}
