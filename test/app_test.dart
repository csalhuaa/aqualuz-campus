import 'package:aqualuz_campus/app.dart';
import 'package:aqualuz_campus/data/memoria/auth_repository_memoria.dart';
import 'package:aqualuz_campus/data/memoria/incidencia_repository_memoria.dart';
import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:aqualuz_campus/screens/detalle_screen.dart';
import 'package:aqualuz_campus/widgets/ficha_incidencia.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

void main() {
  const correo = 'resp@unsa.edu.pe';
  const clave = 'secreta';

  /// Abre la app con un tamaño de pantalla determinado.
  Future<void> abrir(
    WidgetTester tester, {
    Size tamano = const Size(390, 844),
    List<Incidencia> datos = const [],
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AquaLuzApp(
        repositorio: IncidenciaRepositoryMemoria(datos),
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

  testWidgets('muestra el estado de lista vacía', (tester) async {
    await abrir(tester);

    expect(find.textContaining('Todavía no hay incidencias'), findsOneWidget);
  });

  testWidgets('un formulario vacío muestra los errores y no guarda', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Reportar'));
    await tocar(tester, find.text('Registrar'));

    expect(find.text('Selecciona el tipo'), findsOneWidget);
    expect(find.text('Selecciona la zona'), findsOneWidget);
    expect(find.text('Ingresa el detalle del lugar'), findsOneWidget);
    expect(find.text('Selecciona la gravedad'), findsOneWidget);
    expect(find.text('Ingresa la descripción'), findsOneWidget);
  });

  testWidgets('registrar, atender como responsable y ver el resumen', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Reportar'));
    await elegir(tester, TipoIncidencia.fugaAgua);
    await elegir(tester, Zona.laboratorios);
    await tester.enterText(find.byKey(const Key('campoDetalle')), 'Baño 201');
    await elegir(tester, Gravedad.alta);
    await tester.enterText(
      find.byKey(const Key('campoDescripcion')),
      'El caño no cierra y gotea',
    );
    await tocar(tester, find.text('Registrar'));
    expect(find.text('Baño 201'), findsOneWidget);

    await tocar(tester, find.text('Responsable'));
    await tester.enterText(find.byKey(const Key('campoCorreo')), correo);
    await tester.enterText(find.byKey(const Key('campoClave')), clave);
    await tocar(tester, find.text('Ingresar'));

    await tocar(tester, find.text('Baño 201'));
    await tocar(tester, find.byKey(const Key('paso-atendida')));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Resumen'));

    expect(find.text('No hay incidencias por atender'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('total-atendida')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('el responsable avanza el estado y puede deshacerlo', (
    tester,
  ) async {
    await abrir(tester, datos: [incidencia()]);
    await tocar(tester, find.text('Baño del segundo piso'));
    await tocar(tester, find.text('Entrar como responsable'));
    await tester.enterText(find.byKey(const Key('campoCorreo')), correo);
    await tester.enterText(find.byKey(const Key('campoClave')), clave);
    await tocar(tester, find.text('Ingresar'));

    await tocar(tester, find.text('Empezar atención'));
    expect(find.text('Marcar como atendida'), findsOneWidget);

    await tocar(tester, find.text('Deshacer'));
    expect(find.text('Empezar atención'), findsOneWidget);
  });

  testWidgets('pide confirmación al salir de un formulario a medias', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Reportar'));
    await elegir(tester, Zona.comedor);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);

    await tocar(tester, find.text('Salir'));
    expect(find.textContaining('Todavía no hay incidencias'), findsOneWidget);
  });

  testWidgets('en pantalla estrecha abre el detalle en otra página', (
    tester,
  ) async {
    await abrir(tester, datos: [incidencia()]);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await tocar(tester, find.text('Baño del segundo piso'));

    expect(find.byType(DetalleScreen), findsOneWidget);
    expect(find.textContaining('Solo un responsable'), findsOneWidget);
  });

  testWidgets('en pantalla amplia muestra lista y detalle juntos', (
    tester,
  ) async {
    await abrir(tester, tamano: const Size(1280, 800), datos: [incidencia()]);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.textContaining('Selecciona una incidencia'), findsOneWidget);

    await tocar(tester, find.text('Baño del segundo piso'));

    expect(find.byType(FichaIncidencia), findsOneWidget);
    expect(find.text('El caño no cierra y gotea sin parar'), findsOneWidget);
  });

  testWidgets('el resumen indica la zona prioritaria y filtra al tocarla', (
    tester,
  ) async {
    await abrir(
      tester,
      datos: [
        incidencia(id: 'a', gravedad: Gravedad.alta),
        incidencia(id: 'b', zona: Zona.biblioteca, gravedad: Gravedad.baja),
      ],
    );
    await tocar(tester, find.text('Resumen'));
    expect(find.text('Atender primero: Laboratorios'), findsOneWidget);

    await tocar(tester, find.byKey(const Key('zona-biblioteca')));

    expect(find.byType(FichaIncidencia), findsOneWidget);
    expect(find.text('Limpiar'), findsOneWidget);
  });
}
