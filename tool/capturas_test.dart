// Genera las capturas de la documentación en docs/img, con datos de ejemplo.
//
// Uso, desde la carpeta del proyecto:
//     flutter test tool/capturas_test.dart --update-goldens
import 'dart:io';

import 'package:aqualuz_campus/app.dart';
import 'package:aqualuz_campus/data/incidencia_repository.dart';
import 'package:aqualuz_campus/data/memoria/auth_repository_memoria.dart';
import 'package:aqualuz_campus/data/memoria/datos_de_ejemplo.dart';
import 'package:aqualuz_campus/data/memoria/incidencia_repository_memoria.dart';
import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const movil = Size(390, 844);
const amplia = Size(1366, 768);
const correo = 'responsable@aqualuz.test';
const clave = 'demo1234';

/// Repositorio que simula estados del servicio: sin conexión o con error.
class RepositorioSimulado extends IncidenciaRepositoryMemoria {
  RepositorioSimulado(this.flujo);

  final Stream<InstantaneaIncidencias> flujo;

  @override
  Stream<InstantaneaIncidencias> observar() => flujo;
}

Future<void> cargarFuente(String familia, List<String> rutas) async {
  final cargador = FontLoader(familia);
  for (final ruta in rutas) {
    cargador.addFont(
      Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())),
    );
  }
  await cargador.load();
}

void main() {
  setUpAll(() async {
    await cargarFuente('BarlowCondensed', [
      'assets/fonts/BarlowCondensed-SemiBold.ttf',
      'assets/fonts/BarlowCondensed-Bold.ttf',
    ]);
    await cargarFuente('AtkinsonHyperlegible', [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
    final flutter = Platform.environment['FLUTTER_ROOT'];
    await cargarFuente('MaterialIcons', [
      '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  /// Prueba que dibuja las sombras como en un equipo real.
  void escena(String nombre, Future<void> Function(WidgetTester) cuerpo) {
    testWidgets(nombre, (tester) async {
      debugDisableShadows = false;
      try {
        await cuerpo(tester);
      } finally {
        debugDisableShadows = true;
      }
    });
  }

  Future<void> abrir(
    WidgetTester tester,
    Size tamano, {
    IncidenciaRepository? repositorio,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AquaLuzApp(
        repositorio:
            repositorio ??
            IncidenciaRepositoryMemoria(datosDeEjemplo(DateTime.now())),
        auth: AuthRepositoryMemoria(correo: correo, clave: clave),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, Finder objetivo) async {
    await tester.ensureVisible(objetivo);
    await tester.pumpAndSettle();
    await tester.tap(objetivo);
    await tester.pumpAndSettle();
  }

  Future<void> elegir(WidgetTester tester, Object opcion) =>
      tocar(tester, find.byKey(Key('opcion-$opcion')));

  Future<void> capturar(WidgetTester tester, String nombre) async {
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        Uri.file('${Directory.current.path}/docs/img/$nombre.png'),
      ),
    );
  }

  Future<void> entrar(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('campoCorreo')), correo);
    await tester.enterText(find.byKey(const Key('campoClave')), clave);
    await tocar(tester, find.text('Ingresar'));
  }

  escena('flujo central en pantalla estrecha', (tester) async {
    await abrir(tester, movil, repositorio: IncidenciaRepositoryMemoria());
    await capturar(tester, '01-lista-vacia');

    // El formulario se dibuja alto para que se vea completo.
    tester.view.physicalSize = const Size(390, 1500);
    await tocar(tester, find.text('Reportar'));
    await capturar(tester, '02-formulario');
    await tocar(tester, find.text('Registrar'));
    await capturar(tester, '03-formulario-errores');

    await elegir(tester, TipoIncidencia.fugaAgua);
    await elegir(tester, Zona.laboratorios);
    await tester.enterText(
      find.byKey(const Key('campoDetalle')),
      'Baño del segundo piso',
    );
    await elegir(tester, Gravedad.alta);
    await tester.enterText(
      find.byKey(const Key('campoDescripcion')),
      'El caño no cierra y el agua corre sin parar.',
    );
    await capturar(tester, '04-formulario-completo');
    await tocar(tester, find.text('Registrar'));

    tester.view.physicalSize = movil;
    await tester.pump(const Duration(seconds: 5));
    await capturar(tester, '05-registro-creado');

    await tocar(tester, find.text('Resumen'));
    await capturar(tester, '06-resumen-con-pendiente');
    await tocar(tester, find.text('Incidencias'));

    await tocar(tester, find.text('Baño del segundo piso'));
    await capturar(tester, '07-detalle-sin-permiso');
    await tocar(tester, find.text('Entrar como responsable'));
    await capturar(tester, '08-acceso');
    await entrar(tester);
    await capturar(tester, '09-detalle-responsable');

    await tocar(tester, find.byKey(const Key('paso-atendida')));
    await capturar(tester, '10-atendida-con-deshacer');
    await tester.pump(const Duration(seconds: 6));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Resumen'));
    await capturar(tester, '11-resumen-atendida');
  });

  escena('listado, filtros y resumen', (tester) async {
    await abrir(tester, movil);
    await capturar(tester, '12-listado');
    await tocar(tester, find.byKey(const Key('filtro-enProceso')));
    await capturar(tester, '13-listado-filtrado');
    await tocar(tester, find.byKey(const Key('filtro-todas')));
    await tocar(tester, find.text('Resumen'));
    await capturar(tester, '14-resumen');
  });

  escena('pantalla amplia', (tester) async {
    await abrir(tester, amplia);
    await tocar(tester, find.text('Baño del segundo piso'));
    await capturar(tester, '15-amplia-lista-detalle');
    await tocar(tester, find.text('Resumen'));
    await capturar(tester, '16-amplia-resumen');
    await tocar(tester, find.text('Reportar'));
    await capturar(tester, '17-amplia-formulario');
  });

  escena('sin conexión', (tester) async {
    await abrir(
      tester,
      movil,
      repositorio: RepositorioSimulado(
        Stream.value(
          InstantaneaIncidencias(
            datosDeEjemplo(DateTime.now()),
            desdeCache: true,
          ),
        ),
      ),
    );
    await capturar(tester, '18-aviso-sin-conexion');
  });

  escena('error de carga', (tester) async {
    await abrir(
      tester,
      movil,
      repositorio: RepositorioSimulado(Stream.error(Exception('sin red'))),
    );
    await capturar(tester, '19-error-de-carga');
  });
}
