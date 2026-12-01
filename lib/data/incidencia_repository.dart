import 'dart:typed_data';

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

  /// Guarda la incidencia y, si se adjunta, su foto.
  Future<void> crear(Incidencia incidencia, {Uint8List? foto});

  /// Foto de una incidencia, o `null` si no tiene.
  Future<Uint8List?> leerFoto(String id);

  Future<void> actualizar(Incidencia incidencia);
}
