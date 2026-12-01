import 'dart:convert';
import 'dart:typed_data';

import 'package:aqualuz_campus/app.dart';
import 'package:aqualuz_campus/data/memoria/auth_repository_memoria.dart';
import 'package:aqualuz_campus/data/memoria/incidencia_repository_memoria.dart';
import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:aqualuz_campus/widgets/selector_foto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Imagen PNG válida de un píxel.
final pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  Future<void> tocar(WidgetTester tester, Finder objetivo) async {
    await tester.ensureVisible(objetivo);
    await tester.pumpAndSettle();
    await tester.tap(objetivo);
    await tester.pumpAndSettle();
  }

  Future<IncidenciaRepositoryMemoria> abrirFormulario(
    WidgetTester tester,
    Uint8List foto,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repositorio = IncidenciaRepositoryMemoria();
    await tester.pumpWidget(
      AquaLuzApp(
        repositorio: repositorio,
        auth: AuthRepositoryMemoria(correo: 'a@b.pe', clave: 'x'),
        elegirFoto: (_, _) async => foto,
      ),
    );
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Reportar'));
    return repositorio;
  }

  testWidgets('adjunta una foto al reporte y la muestra en el detalle', (
    tester,
  ) async {
    final repositorio = await abrirFormulario(tester, pixel);
    await tocar(tester, find.byKey(Key('opcion-${TipoIncidencia.fugaAgua}')));
    await tocar(tester, find.byKey(Key('opcion-${Zona.comedor}')));
    await tester.enterText(find.byKey(const Key('campoDetalle')), 'Lavadero');
    await tocar(tester, find.byKey(Key('opcion-${Gravedad.baja}')));
    await tester.enterText(
      find.byKey(const Key('campoDescripcion')),
      'Gotea sin parar',
    );
    await tocar(tester, find.text('Elegir imagen'));
    expect(find.bySemanticsLabel('Foto elegida'), findsOneWidget);

    await tocar(tester, find.text('Registrar'));
    // Los datos se leen fuera del reloj simulado de las pruebas.
    await tester.runAsync(() async {
      final datos = await repositorio.observar().first;
      final guardada = datos.incidencias.single;
      expect(guardada.tieneFoto, isTrue);
      expect(await repositorio.leerFoto(guardada.id), pixel);
    });

    await tocar(tester, find.text('Lavadero'));
    expect(find.bySemanticsLabel('Ampliar la foto del lugar'), findsOneWidget);
  });

  testWidgets('rechaza una foto demasiado pesada', (tester) async {
    await abrirFormulario(tester, Uint8List(maxBytesFoto + 1));

    await tocar(tester, find.text('Elegir imagen'));

    expect(find.textContaining('demasiado pesada'), findsOneWidget);
    expect(find.text('Quitar foto'), findsNothing);
  });
}
