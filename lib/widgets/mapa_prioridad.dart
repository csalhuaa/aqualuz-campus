import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/prioridad.dart';
import '../theme/tema.dart';
import 'comunes.dart';

/// Peso mínimo de una zona respecto de la mayor, para que siempre se lea.
const double _pesoMinimo = 0.28;

/// Reparte [area] en un rectángulo por cada peso, con superficie proporcional.
/// Divide la lista en dos mitades de peso parecido y corta por el lado largo,
/// y repite con cada mitad.
List<Rect> repartirArea(List<double> pesos, Rect area) {
  if (pesos.isEmpty) return const [];
  if (pesos.length == 1) return [area];

  final total = pesos.fold(0.0, (a, b) => a + b);
  var corte = 1;
  var primera = pesos.first;
  while (corte < pesos.length - 1 && primera + pesos[corte] / 2 < total / 2) {
    primera += pesos[corte];
    corte++;
  }
  final fraccion = primera / total;

  final horizontal = area.width >= area.height;
  final a = horizontal
      ? Rect.fromLTWH(area.left, area.top, area.width * fraccion, area.height)
      : Rect.fromLTWH(area.left, area.top, area.width, area.height * fraccion);
  final b = horizontal
      ? Rect.fromLTRB(a.right, area.top, area.right, area.bottom)
      : Rect.fromLTRB(area.left, a.bottom, area.right, area.bottom);

  return [
    ...repartirArea(pesos.sublist(0, corte), a),
    ...repartirArea(pesos.sublist(corte), b),
  ];
}

/// Mosaico de zonas: cuanto más espacio ocupa una, más urgente es atenderla.
class MapaPrioridad extends StatelessWidget {
  const MapaPrioridad({super.key, required this.zonas, required this.alElegir});

  /// De mayor a menor prioridad.
  final List<ResumenZona> zonas;
  final ValueChanged<ResumenZona> alElegir;

  @override
  Widget build(BuildContext context) {
    final maximo = zonas.first.puntaje;
    final pesos = [
      for (final z in zonas) math.max(z.puntaje / maximo, _pesoMinimo),
    ];
    final animar = !MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, limites) {
        final ancho = limites.maxWidth;
        final alto = ancho < 600 ? 440.0 : 420.0;
        final marcos = repartirArea(pesos, Rect.fromLTWH(0, 0, ancho, alto));

        // Las zonas aparecen creciendo una sola vez, al abrir el resumen.
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: animar ? 0 : 1, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, avance, _) => SizedBox(
            height: alto,
            child: Stack(
              children: [
                for (var i = 0; i < zonas.length; i++)
                  Positioned.fromRect(
                    rect: marcos[i].deflate(3),
                    child: Transform.scale(
                      scale: 0.7 + 0.3 * avance,
                      child: Opacity(
                        opacity: avance,
                        child: _Mosaico(
                          resumen: zonas[i],
                          primera: i == 0,
                          intensidad: zonas[i].puntaje / maximo,
                          alTocar: () => alElegir(zonas[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Mosaico extends StatelessWidget {
  const _Mosaico({
    required this.resumen,
    required this.primera,
    required this.intensidad,
    required this.alTocar,
  });

  final ResumenZona resumen;
  final bool primera;
  final double intensidad;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    // La más urgente va en rojo; las demás, más oscuras cuanto más puntaje.
    final (fondo, color) = switch (intensidad) {
      _ when primera => (Paleta.alerta, Colors.white),
      >= 0.4 => (Paleta.tinta, Colors.white),
      >= 0.25 => (const Color(0xFF2F5873), Colors.white),
      _ => (Colors.white, Paleta.tinta),
    };
    final cantidad = resumen.pendientes == 1
        ? '1 incidencia'
        : '${resumen.pendientes} incidencias';

    return Semantics(
      button: true,
      label:
          '${resumen.zona.etiqueta}: ${resumen.puntaje} puntos, $cantidad, '
          'la más antigua ${textoEspera(resumen.diasMasAntiguo).toLowerCase()}',
      excludeSemantics: true,
      child: Material(
        color: fondo,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('zona-${resumen.zona.name}'),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.all(10),
            // Se reduce el contenido si el mosaico es pequeño.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${resumen.puntaje}',
                    style: rotulo(primera ? 96 : 48, color: color),
                  ),
                  Text(
                    resumen.zona.etiqueta,
                    style: rotulo(primera ? 30 : 22, color: color),
                  ),
                  Text(cantidad, style: TextStyle(color: color, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
