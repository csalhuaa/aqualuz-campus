import 'package:aqualuz_campus/widgets/mapa_prioridad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el mapa reparte el área en proporción a cada peso, sin huecos', () {
    const area = Rect.fromLTWH(0, 0, 400, 300);
    final pesos = [9.0, 5.0, 3.0, 2.0, 1.0];

    final marcos = repartirArea(pesos, area);

    final total = pesos.reduce((a, b) => a + b);
    for (var i = 0; i < pesos.length; i++) {
      expect(
        marcos[i].width * marcos[i].height,
        closeTo(area.width * area.height * pesos[i] / total, 0.01),
      );
      for (var j = i + 1; j < pesos.length; j++) {
        final cruce = marcos[i].intersect(marcos[j]);
        expect(cruce.width <= 0.01 || cruce.height <= 0.01, isTrue);
      }
    }
  });
}
