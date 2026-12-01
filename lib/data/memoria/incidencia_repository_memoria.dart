import 'dart:async';

import '../../models/incidencia.dart';
import '../incidencia_repository.dart';

/// Guarda las incidencias en memoria. Sirve para las pruebas y para ejecutar la
/// app sin servidor; los datos se pierden al cerrarla.
class IncidenciaRepositoryMemoria implements IncidenciaRepository {
  IncidenciaRepositoryMemoria([Iterable<Incidencia> iniciales = const []]) {
    for (final incidencia in iniciales) {
      _datos[incidencia.id] = incidencia;
    }
  }

  final Map<String, Incidencia> _datos = {};
  final _cambios = StreamController<InstantaneaIncidencias>.broadcast();
  int _contador = 0;

  InstantaneaIncidencias get _actual =>
      InstantaneaIncidencias(List.unmodifiable(_datos.values));

  @override
  Stream<InstantaneaIncidencias> observar() {
    return Stream.multi((oyente) {
      oyente.add(_actual);
      final suscripcion = _cambios.stream.listen(oyente.add);
      oyente.onCancel = suscripcion.cancel;
    });
  }

  @override
  String nuevoId() => 'local-${++_contador}';

  @override
  Future<void> crear(Incidencia incidencia) async => _guardar(incidencia);

  @override
  Future<void> actualizar(Incidencia incidencia) async => _guardar(incidencia);

  void _guardar(Incidencia incidencia) {
    _datos[incidencia.id] = incidencia;
    _cambios.add(_actual);
  }
}
