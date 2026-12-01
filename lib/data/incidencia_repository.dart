import '../models/incidencia.dart';

/// Estado de los datos en un momento dado.
class InstantaneaIncidencias {
  const InstantaneaIncidencias(
    this.incidencias, {
    this.desdeCache = false,
    this.cambiosPendientes = false,
  });

  final List<Incidencia> incidencias;

  /// Los datos vienen de la copia local, sin confirmar con el servidor.
  final bool desdeCache;

  /// Hay cambios hechos en este equipo que aún no llegan al servidor.
  final bool cambiosPendientes;
}

/// Acceso a las incidencias guardadas.
///
/// El [Future] de una escritura puede completarse recién cuando el servidor la
/// confirma. Sin conexión queda en espera, así que la interfaz no debe
/// bloquearse esperándolo.
abstract interface class IncidenciaRepository {
  /// Emite los datos actuales y cada cambio posterior.
  Stream<InstantaneaIncidencias> observar();

  /// Identificador para una incidencia nueva.
  String nuevoId();

  Future<void> crear(Incidencia incidencia);

  Future<void> actualizar(Incidencia incidencia);
}
