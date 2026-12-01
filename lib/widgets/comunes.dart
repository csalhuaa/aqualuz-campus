/// Piezas de interfaz que usan varias pantallas.
library;

import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../theme/tema.dart';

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
  TipoIncidencia.fugaAgua => Icons.water_drop,
  TipoIncidencia.energiaEncendida => Icons.lightbulb,
};

IconData iconoDeZona(Zona zona) => switch (zona) {
  Zona.aulas => Icons.school_outlined,
  Zona.laboratorios => Icons.science_outlined,
  Zona.biblioteca => Icons.local_library_outlined,
  Zona.comedor => Icons.restaurant,
  Zona.serviciosHigienicos => Icons.wc,
  Zona.areasVerdes => Icons.park_outlined,
  Zona.oficinas => Icons.business_center_outlined,
};

/// Color de fondo del tipo y color que contrasta sobre él.
(Color, Color) coloresDeTipo(TipoIncidencia tipo) => switch (tipo) {
  TipoIncidencia.fugaAgua => (Paleta.agua, Colors.white),
  TipoIncidencia.energiaEncendida => (Paleta.luz, Paleta.tinta),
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
          spacing: 16,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 40, color: Paleta.agua),
            ),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            ?accion,
          ],
        ),
      ),
    );
  }
}

/// Estado con color y forma propios, para distinguirlo sin depender del color.
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado(this.estado, {super.key});

  final EstadoIncidencia estado;

  static IconData icono(EstadoIncidencia estado) => switch (estado) {
    EstadoIncidencia.pendiente => Icons.radio_button_unchecked,
    EstadoIncidencia.enProceso => Icons.timelapse,
    EstadoIncidencia.atendida => Icons.check_circle,
  };

  @override
  Widget build(BuildContext context) {
    final color = switch (estado) {
      EstadoIncidencia.pendiente => Paleta.alerta,
      EstadoIncidencia.enProceso => Paleta.tinta,
      EstadoIncidencia.atendida => Paleta.resuelto,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icono(estado), size: 16, color: color),
        Text(
          estado.etiqueta,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Medidor de tres segmentos: cuantos más llenos, más grave.
class MedidorGravedad extends StatelessWidget {
  const MedidorGravedad(this.gravedad, {super.key, this.color});

  final Gravedad gravedad;

  /// Color de los segmentos llenos; por defecto depende de la gravedad.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final lleno =
        color ?? (gravedad == Gravedad.alta ? Paleta.alerta : Paleta.tinta);
    return Semantics(
      label: 'Gravedad ${gravedad.etiqueta.toLowerCase()}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 2,
        children: [
          for (var nivel = 1; nivel <= 3; nivel++)
            Container(
              width: 6,
              height: 4.0 + nivel * 4,
              color: nivel <= gravedad.peso
                  ? lleno
                  : lleno.withValues(alpha: 0.22),
            ),
        ],
      ),
    );
  }
}
