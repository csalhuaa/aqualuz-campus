import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../models/incidencia.dart';
import '../screens/formulario_screen.dart';
import 'comunes.dart';

/// Datos completos de una incidencia y acciones del responsable.
class DetalleIncidencia extends StatelessWidget {
  const DetalleIncidencia(this.incidencia, {super.key});

  final Incidencia incidencia;

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final textos = Theme.of(context).textTheme;
    final atencion = incidencia.fechaAtencion;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(incidencia.detalleLugar, style: textos.headlineSmall),
          EtiquetaEstado(incidencia.estado),
          Text(incidencia.descripcion, style: textos.bodyLarge),
          _Dato('Tipo', incidencia.tipo.etiqueta),
          _Dato('Zona', incidencia.zona.etiqueta),
          _Dato('Gravedad', incidencia.gravedad.etiqueta),
          _Dato('Reportada', formatoFecha(incidencia.fechaReporte)),
          if (atencion != null)
            _Dato('Atendida', formatoFecha(atencion))
          else
            _Dato(
              'Prioridad',
              '${puntaje(incidencia, controlador.ahora)} puntos',
            ),
          const Divider(),
          if (controlador.esResponsable) ...[
            Text('Cambiar estado', style: textos.titleMedium),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final estado in EstadoIncidencia.values)
                  ChoiceChip(
                    label: Text(estado.etiqueta),
                    selected: incidencia.estado == estado,
                    onSelected: (_) =>
                        controlador.cambiarEstado(incidencia, estado),
                  ),
              ],
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar datos'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FormularioScreen(incidencia: incidencia),
                ),
              ),
            ),
          ] else
            const Text(
              'Solo un responsable puede editar o cambiar el estado. '
              'Usa el botón de acceso de la parte superior.',
            ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.nombre, this.valor);

  final String nombre;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nombre, style: Theme.of(context).textTheme.labelMedium),
        Text(valor),
      ],
    );
  }
}
