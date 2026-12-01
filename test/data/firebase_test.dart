import 'package:aqualuz_campus/data/firebase/firebase_auth_repository.dart';
import 'package:aqualuz_campus/data/firebase/firestore_incidencia_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ayudas.dart';

void main() {
  test('lee un documento convirtiendo las fechas de Firestore', () {
    final original = incidencia();
    final guardado = {
      ...original.toMap(),
      'fechaReporte': Timestamp.fromDate(original.fechaReporte),
    };

    final leida = leerDocumento('abc', guardado)!;

    expect(leida.id, 'abc');
    expect(leida.fechaReporte, original.fechaReporte);
  });

  test('descarta un documento dañado', () {
    expect(leerDocumento('abc', {'tipo': 'desconocido'}), isNull);
  });

  test('explica los errores de acceso en español', () {
    expect(
      mensajeDeAcceso('invalid-credential'),
      'Correo o contraseña incorrectos',
    );
    expect(mensajeDeAcceso('network-request-failed'), contains('conexión'));
    expect(mensajeDeAcceso('otro'), contains('otro'));
  });
}
