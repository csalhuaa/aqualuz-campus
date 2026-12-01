import 'package:aqualuz_campus/logic/filtros.dart';
import 'package:aqualuz_campus/logic/prioridad.dart';
import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ayudas.dart';

void main() {
  final ahora = DateTime(2026, 12, 2, 10);

  test('cuenta días de calendario y nunca valores negativos', () {
    int dias(DateTime fecha) =>
        diasSinAtender(incidencia(fechaReporte: fecha), ahora);

    expect(dias(DateTime(2026, 12, 2, 8)), 0);
    expect(dias(DateTime(2026, 12, 1, 23, 59)), 1);
    expect(dias(DateTime(2026, 11, 30, 9)), 2);
    expect(dias(DateTime(2026, 12, 3)), 0);
  });

  test('prioriza como en el ejemplo del alcance', () {
    final resumen = calcularResumen([
      for (var i = 0; i < 3; i++)
        incidencia(
          id: 'b$i',
          zona: Zona.biblioteca,
          gravedad: Gravedad.baja,
          fechaReporte: ahora,
        ),
      incidencia(
        id: 'lab',
        gravedad: Gravedad.alta,
        fechaReporte: DateTime(2026, 11, 30),
      ),
    ], ahora);

    expect(resumen.map((r) => r.zona), [Zona.laboratorios, Zona.biblioteca]);
    expect(resumen.map((r) => r.puntaje), [9, 3]);
    expect(resumen.first.diasMasAntiguo, 2);
    expect(resumen.last.pendientes, 3);
  });

  test('las atendidas no suman y las zonas sin pendientes no aparecen', () {
    final lista = [incidencia(estado: EstadoIncidencia.atendida)];

    expect(puntaje(lista.first, ahora), 0);
    expect(calcularResumen(lista, ahora), isEmpty);
    expect(contarPorEstado(lista)[EstadoIncidencia.atendida], 1);
    expect(contarPorEstado(lista)[EstadoIncidencia.pendiente], 0);
  });

  test('en un empate va primero la zona con más incidencias', () {
    final resumen = calcularResumen([
      incidencia(
        id: 'a',
        zona: Zona.aulas,
        gravedad: Gravedad.media,
        fechaReporte: ahora,
      ),
      incidencia(
        id: 'b',
        zona: Zona.comedor,
        gravedad: Gravedad.baja,
        fechaReporte: ahora,
      ),
      incidencia(
        id: 'c',
        zona: Zona.comedor,
        gravedad: Gravedad.baja,
        fechaReporte: ahora,
      ),
    ], ahora);

    expect(resumen.first.zona, Zona.comedor);
  });

  test('combina los filtros y permite quitar uno solo', () {
    final lista = [
      incidencia(id: 'a', zona: Zona.aulas),
      incidencia(
        id: 'b',
        zona: Zona.aulas,
        tipo: TipoIncidencia.energiaEncendida,
      ),
      incidencia(id: 'c', zona: Zona.comedor),
    ];
    const filtro = FiltroIncidencias(
      zona: Zona.aulas,
      tipo: TipoIncidencia.fugaAgua,
    );

    expect(filtro.aplicar(lista).map((i) => i.id), ['a']);
    expect(filtro.conTipo(null).aplicar(lista).map((i) => i.id), ['a', 'b']);
    expect(const FiltroIncidencias().aplicar(lista), hasLength(3));
    expect(const FiltroIncidencias().estaVacio, isTrue);
  });
}
