import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../models/incidencia.dart';
import '../screens/acceso_screen.dart';
import '../screens/formulario_screen.dart';
import '../theme/tema.dart';
import 'comunes.dart';
import 'foto_incidencia.dart';
import 'recorrido_estado.dart';

/// Datos completos de una incidencia y acciones del responsable.
class DetalleIncidencia extends StatelessWidget {
  const DetalleIncidencia(this.incidencia, {super.key});

  final Incidencia incidencia;

  /// Cambia el estado y ofrece deshacerlo, por si fue un toque equivocado.
  void _cambiarEstado(BuildContext context, EstadoIncidencia estado) {
    final anterior = incidencia.estado;
    if (estado == anterior) return;
    final controlador = context.read<IncidenciasController>();
    if (!controlador.cambiarEstado(incidencia, estado)) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Estado: ${estado.etiqueta}'),
          persist: false,
          action: SnackBarAction(
            label: 'Deshacer',
            textColor: Paleta.luz,
            onPressed: () {
              final actual = controlador.porId(incidencia.id);
              if (actual != null) controlador.cambiarEstado(actual, anterior);
            },
          ),
        ),
      );
  }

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
                      ? (estado) => _cambiarEstado(context, estado)
                      : null,
                ),
                // El siguiente paso habitual, como botón principal.
                if (controlador.esResponsable && !incidencia.estaAtendida)
                  _SiguientePaso(
                    actual: incidencia.estado,
                    alElegir: (estado) => _cambiarEstado(context, estado),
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
                else ...[
                  const Text(
                    'Solo un responsable puede editar o cambiar el estado.',
                    style: TextStyle(color: Paleta.tintaSuave),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.badge_outlined),
                    label: const Text('Entrar como responsable'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AccesoScreen(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SiguientePaso extends StatelessWidget {
  const _SiguientePaso({required this.actual, required this.alElegir});

  final EstadoIncidencia actual;
  final ValueChanged<EstadoIncidencia> alElegir;

  @override
  Widget build(BuildContext context) {
    final empezar = actual == EstadoIncidencia.pendiente;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: empezar
            ? null
            : FilledButton.styleFrom(backgroundColor: Paleta.resuelto),
        icon: Icon(empezar ? Icons.build : Icons.check_circle),
        label: Text(empezar ? 'Empezar atención' : 'Marcar como atendida'),
        onPressed: () => alElegir(
          empezar ? EstadoIncidencia.enProceso : EstadoIncidencia.atendida,
        ),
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
