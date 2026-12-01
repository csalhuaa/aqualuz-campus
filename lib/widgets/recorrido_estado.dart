import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../theme/tema.dart';
import 'comunes.dart';

/// Los tres pasos de la atención. Si [alElegir] no es nulo, se pueden tocar.
class RecorridoEstado extends StatelessWidget {
  const RecorridoEstado({super.key, required this.actual, this.alElegir});

  final EstadoIncidencia actual;
  final ValueChanged<EstadoIncidencia>? alElegir;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(alElegir == null ? 'Avance' : 'Cambiar estado', style: rotulo(22)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final estado in EstadoIncidencia.values)
              Expanded(
                child: _Paso(
                  estado: estado,
                  alcanzado: estado.index <= actual.index,
                  esActual: estado == actual,
                  alTocar: alElegir == null ? null : () => alElegir!(estado),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
    required this.estado,
    required this.alcanzado,
    required this.esActual,
    required this.alTocar,
  });

  final EstadoIncidencia estado;
  final bool alcanzado;
  final bool esActual;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    // Verde solo cuando el paso representa el trabajo terminado.
    final color = estado == EstadoIncidencia.atendida
        ? Paleta.resuelto
        : Paleta.tinta;
    return Semantics(
      button: alTocar != null,
      selected: esActual,
      child: InkWell(
        key: Key('paso-${estado.name}'),
        onTap: alTocar,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            spacing: 8,
            children: [
              // Tramo de la línea de avance.
              Container(height: 8, color: alcanzado ? color : Paleta.linea),
              Icon(
                EtiquetaEstado.icono(estado),
                color: esActual ? color : Paleta.tintaSuave,
                size: esActual ? 32 : 24,
              ),
              Text(
                estado.etiqueta,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: esActual ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
