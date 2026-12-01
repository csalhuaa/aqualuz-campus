import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/filtros.dart';
import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../models/incidencia.dart';
import '../widgets/comunes.dart';

/// Indicador: totales por estado y zonas ordenadas por prioridad.
class ResumenScreen extends StatelessWidget {
  const ResumenScreen({super.key, required this.alElegirZona});

  /// Se llama después de filtrar el listado por la zona elegida.
  final VoidCallback alElegirZona;

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final zonas = controlador.resumenPorZona;
    final totales = controlador.totales;
    final textos = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 8,
                children: [
                  for (final estado in EstadoIncidencia.values)
                    Expanded(
                      child: _Total(
                        key: Key('total-${estado.name}'),
                        nombre: estado.etiqueta,
                        cantidad: totales[estado]!,
                      ),
                    ),
                ],
              ),
              if (zonas.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay incidencias por atender',
                    textAlign: TextAlign.center,
                  ),
                )
              else ...[
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.priority_high),
                    title: const Text('Atender primero'),
                    subtitle: Text(
                      zonas.first.zona.etiqueta,
                      style: textos.titleLarge,
                    ),
                  ),
                ),
                Text('Sin atender por zona', style: textos.titleMedium),
                for (final resumen in zonas)
                  _BarraZona(
                    resumen: resumen,
                    maximo: zonas.first.puntaje,
                    alTocar: () {
                      controlador.filtrar(
                        FiltroIncidencias(zona: resumen.zona),
                      );
                      alElegirZona();
                    },
                  ),
                Text(
                  'Puntos = peso de la gravedad (baja 1, media 2, alta 3) × '
                  '(1 + días sin atender).',
                  style: textos.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({super.key, required this.nombre, required this.cantidad});

  final String nombre;
  final int cantidad;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              '$cantidad',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(nombre, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Fila del gráfico: la barra es proporcional a la zona con más puntos.
class _BarraZona extends StatelessWidget {
  const _BarraZona({
    required this.resumen,
    required this.maximo,
    required this.alTocar,
  });

  final ResumenZona resumen;
  final int maximo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final cantidad = resumen.pendientes == 1
        ? '1 incidencia'
        : '${resumen.pendientes} incidencias';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text(
                resumen.zona.etiqueta,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              LinearProgressIndicator(
                value: resumen.puntaje / maximo,
                minHeight: 10,
                borderRadius: BorderRadius.circular(4),
                semanticsLabel: 'Prioridad de ${resumen.zona.etiqueta}',
              ),
              Text(
                '${resumen.puntaje} puntos · $cantidad · '
                'la más antigua: ${textoEspera(resumen.diasMasAntiguo).toLowerCase()}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
