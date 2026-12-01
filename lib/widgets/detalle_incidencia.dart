import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../models/incidencia.dart';
import '../screens/formulario_screen.dart';
import '../theme/tema.dart';
import 'comunes.dart';
import 'foto_incidencia.dart';
import 'recorrido_estado.dart';

/// Datos completos de una incidencia y acciones del responsable.
class DetalleIncidencia extends StatelessWidget {
  const DetalleIncidencia(this.incidencia, {super.key});

  final Incidencia incidencia;

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final atencion = incidencia.fechaAtencion;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Cabecera(
            incidencia,
            dias: diasSinAtender(incidencia, controlador.ahora),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Text(
                  incidencia.descripcion,
                  style: const TextStyle(fontSize: 18, height: 1.45),
                ),
                if (incidencia.tieneFoto)
                  FotoIncidencia(incidencia.id, key: ValueKey(incidencia.id)),
                RecorridoEstado(
                  actual: incidencia.estado,
                  alElegir: controlador.esResponsable
                      ? (estado) =>
                            controlador.cambiarEstado(incidencia, estado)
                      : null,
                ),
                Wrap(
                  spacing: 32,
                  runSpacing: 16,
                  children: [
                    _Dato(
                      'Gravedad',
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          MedidorGravedad(incidencia.gravedad),
                          Text(incidencia.gravedad.etiqueta),
                        ],
                      ),
                    ),
                    _Dato(
                      'Reportada',
                      Text(formatoFecha(incidencia.fechaReporte)),
                    ),
                    if (atencion != null)
                      _Dato('Atendida', Text(formatoFecha(atencion)))
                    else
                      _Dato(
                        'Prioridad',
                        Text(
                          '${puntaje(incidencia, controlador.ahora)} puntos',
                        ),
                      ),
                  ],
                ),
                if (controlador.esResponsable)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar datos'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            FormularioScreen(incidencia: incidencia),
                      ),
                    ),
                  )
                else
                  const Text(
                    'Solo un responsable puede editar o cambiar el estado. '
                    'Usa el botón de acceso de la parte superior.',
                    style: TextStyle(color: Paleta.tintaSuave),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Franja con el color del tipo, el lugar y el tiempo de espera.
class _Cabecera extends StatelessWidget {
  const _Cabecera(this.incidencia, {required this.dias});

  final Incidencia incidencia;
  final int dias;

  @override
  Widget build(BuildContext context) {
    final (fondo, color) = coloresDeTipo(incidencia.tipo);
    return Container(
      color: fondo,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(iconoDeTipo(incidencia.tipo), color: color),
              Expanded(
                child: Text(
                  incidencia.tipo.etiqueta,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          Text(incidencia.detalleLugar, style: rotulo(40, color: color)),
          Text(
            incidencia.zona.etiqueta,
            style: TextStyle(color: color, fontSize: 16),
          ),
          if (!incidencia.estaAtendida)
            Text(textoEspera(dias), style: rotulo(26, color: color)),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.nombre, this.valor);

  final String nombre;
  final Widget valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          nombre,
          style: const TextStyle(fontSize: 13, color: Paleta.tintaSuave),
        ),
        valor,
      ],
    );
  }
}
