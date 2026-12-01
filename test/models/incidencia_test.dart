import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ayudas.dart';

void main() {
  test('se guarda y se recupera sin perder datos', () {
    final original = incidencia().conEstado(
      EstadoIncidencia.atendida,
      DateTime(2026, 12, 1),
    );

    final copia = Incidencia.fromMap(original.id, original.toMap());

    expect(copia.id, original.id);
    expect(copia.toMap(), original.toMap());
  });

  test('al atender registra la fecha y la conserva si ya estaba atendida', () {
    final primera = DateTime(2026, 12, 1);

    final atendida = incidencia().conEstado(EstadoIncidencia.atendida, primera);
    final repetida = atendida.conEstado(
      EstadoIncidencia.atendida,
      DateTime(2026, 12, 5),
    );

    expect(atendida.fechaAtencion, primera);
    expect(repetida.fechaAtencion, primera);
  });

  test('al reabrir borra la fecha de atención', () {
    final reabierta = incidencia()
        .conEstado(EstadoIncidencia.atendida, DateTime(2026, 12, 1))
        .conEstado(EstadoIncidencia.pendiente, DateTime(2026, 12, 2));

    expect(reabierta.fechaAtencion, isNull);
  });
}
