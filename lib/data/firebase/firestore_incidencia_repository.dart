import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/incidencia.dart';
import '../incidencia_repository.dart';

/// Incidencias guardadas en Cloud Firestore, compartidas entre plataformas.
class FirestoreIncidenciaRepository implements IncidenciaRepository {
  FirestoreIncidenciaRepository(this._firestore)
    : _coleccion = _firestore.collection('incidencias'),
      _fotos = _firestore.collection('fotos');

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _fotos;
  final CollectionReference<Map<String, dynamic>> _coleccion;

  @override
  Stream<InstantaneaIncidencias> observar() {
    // Los cambios de metadatos avisan cuándo se recupera la conexión.
    return _coleccion
        .snapshots(includeMetadataChanges: true)
        .map(
          (consulta) => InstantaneaIncidencias(
            [
              for (final documento in consulta.docs)
                ?leerDocumento(documento.id, documento.data()),
            ],
            desdeCache: consulta.metadata.isFromCache,
            cambiosPendientes: consulta.metadata.hasPendingWrites,
          ),
        );
  }

  @override
  String nuevoId() => _coleccion.doc().id;

  @override
  Future<void> crear(Incidencia incidencia, {Uint8List? foto}) {
    // En un mismo lote: se guardan las dos cosas o ninguna.
    final lote = _firestore.batch()
      ..set(_coleccion.doc(incidencia.id), incidencia.toMap());
    if (foto != null) {
      lote.set(_fotos.doc(incidencia.id), {'datos': Blob(foto)});
    }
    return lote.commit();
  }

  @override
  Future<Uint8List?> leerFoto(String id) async {
    final documento = await _fotos.doc(id).get();
    return (documento.data()?['datos'] as Blob?)?.bytes;
  }

  @override
  Future<void> actualizar(Incidencia incidencia) {
    // El autor y la fecha de reporte nunca cambian. Además, la web pierde los
    // microsegundos de las fechas y las reglas rechazarían la diferencia.
    final datos = incidencia.toMap()
      ..remove('reportadoPor')
      ..remove('fechaReporte');
    return _coleccion.doc(incidencia.id).update(datos);
  }
}

/// Convierte un documento en incidencia. Devuelve `null` si está dañado, para
/// que un registro incorrecto no oculte los demás.
Incidencia? leerDocumento(String id, Map<String, dynamic> datos) {
  try {
    return Incidencia.fromMap(id, {
      for (final MapEntry(:key, :value) in datos.entries)
        key: value is Timestamp ? value.toDate() : value,
    });
  } catch (_) {
    return null;
  }
}
