import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/filtros.dart';
import '../logic/incidencias_controller.dart';
import '../models/incidencia.dart';
import '../theme/tema.dart';
import '../widgets/comunes.dart';
import '../widgets/mapa_prioridad.dart';

/// Indicador: mapa de prioridad por zona y totales por estado.
class ResumenScreen extends StatelessWidget {
  const ResumenScreen({super.key, required this.alElegirZona});

  /// Se llama después de filtrar el listado por la zona elegida.
  final VoidCallback alElegirZona;

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final zonas = controlador.resumenPorZona;
    final totales = controlador.totales;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (zonas.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    spacing: 12,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 72,
                        color: Paleta.resuelto,
                      ),
                      Text(
                        'No hay incidencias por atender',
                        textAlign: TextAlign.center,
                        style: rotulo(30),
                      ),
                    ],
                  ),
                )
              else ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      'Atender primero: ${zonas.first.zona.etiqueta}',
                      style: rotulo(34),
                    ),
                    Text(
                      'Su reporte más antiguo: '
                      '${textoEspera(zonas.first.diasMasAntiguo).toLowerCase()}. '
                      'Toca una zona para ver sus incidencias.',
                      style: const TextStyle(color: Paleta.tintaSuave),
                    ),
                  ],
                ),
                MapaPrioridad(
                  zonas: zonas,
                  alElegir: (resumen) {
                    controlador.filtrar(FiltroIncidencias(zona: resumen.zona));
                    alElegirZona();
                  },
                ),
                const Text(
                  'Cada incidencia suma el peso de su gravedad (baja 1, '
                  'media 2, alta 3) multiplicado por 1 más sus días de espera.',
                  style: TextStyle(fontSize: 13, color: Paleta.tintaSuave),
                ),
              ],
              _Totales(totales),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra repartida según el estado de todas las incidencias, con sus cifras.
class _Totales extends StatelessWidget {
  const _Totales(this.totales);

  final Map<EstadoIncidencia, int> totales;

  static Color _color(EstadoIncidencia estado) => switch (estado) {
    EstadoIncidencia.pendiente => Paleta.alerta,
    EstadoIncidencia.enProceso => Paleta.luz,
    EstadoIncidencia.atendida => Paleta.resuelto,
  };

  @override
  Widget build(BuildContext context) {
    final hayDatos = totales.values.any((n) => n > 0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Todas las incidencias', style: rotulo(22)),
          if (hayDatos)
            SizedBox(
              height: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  for (final estado in EstadoIncidencia.values)
                    if (totales[estado]! > 0)
                      Expanded(
                        flex: totales[estado]!,
                        child: ColoredBox(color: _color(estado)),
                      ),
                ],
              ),
            ),
          Row(
            children: [
              for (final estado in EstadoIncidencia.values)
                Expanded(
                  child: Column(
                    key: Key('total-${estado.name}'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${totales[estado]}', style: rotulo(40)),
                      Row(
                        spacing: 6,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            color: _color(estado),
                          ),
                          Flexible(child: Text(estado.etiqueta)),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
