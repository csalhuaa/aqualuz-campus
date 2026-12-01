import 'dart:async';
import 'dart:typed_data';

import 'package:aqualuz_campus/data/incidencia_repository.dart';
import 'package:aqualuz_campus/data/memoria/auth_repository_memoria.dart';
import 'package:aqualuz_campus/data/memoria/incidencia_repository_memoria.dart';
import 'package:aqualuz_campus/logic/incidencias_controller.dart';
import 'package:aqualuz_campus/models/incidencia.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repositorio que permite simular fallas del servicio.
class _RepositorioInestable implements IncidenciaRepository {
  final datos = StreamController<InstantaneaIncidencias>.broadcast();
  Future<void> Function() alEscribir = () => Completer<void>().future;

  @override
  Stream<InstantaneaIncidencias> observar() => datos.stream;

  @override
  String nuevoId() => 'nuevo';

  @override
  Future<void> crear(Incidencia incidencia, {Uint8List? foto}) => alEscribir();

  @override
  Future<Uint8List?> leerFoto(String id) async => null;

  @override
  Future<void> actualizar(Incidencia incidencia) => alEscribir();
}

/// Deja que se procesen los eventos pendientes.
Future<void> esperar() => Future<void>.delayed(Duration.zero);

void main() {
  late AuthRepositoryMemoria auth;

  setUp(() {
    auth = AuthRepositoryMemoria(correo: 'resp@unsa.edu.pe', clave: 'secreta');
  });

  Future<IncidenciasController> iniciar(
    IncidenciaRepository repositorio,
  ) async {
    final controlador = IncidenciasController(
      repositorio: repositorio,
      auth: auth,
      ahora: () => DateTime(2026, 12, 2),
    );
    await controlador.iniciar();
    await esperar();
    return controlador;
  }

  Incidencia? registrar(IncidenciasController controlador) {
    return controlador.crear(
      tipo: TipoIncidencia.fugaAgua,
      zona: Zona.laboratorios,
      detalleLugar: '  Baño del segundo piso  ',
      gravedad: Gravedad.alta,
      descripcion: '  El caño no cierra  ',
    );
  }

  test(
    'flujo central: registrar, filtrar, atender y ver el indicador',
    () async {
      final controlador = await iniciar(IncidenciaRepositoryMemoria());

      final creada = registrar(controlador)!;
      await esperar();
      expect(creada.detalleLugar, 'Baño del segundo piso');
      expect(controlador.resumenPorZona.single.puntaje, 3);

      controlador.filtrar(controlador.filtro.conZona(Zona.comedor));
      expect(controlador.incidenciasFiltradas, isEmpty);
      expect(controlador.hayRegistros, isTrue);
      controlador.limpiarFiltro();

      await controlador.iniciarSesion('resp@unsa.edu.pe', 'secreta');
      await esperar();
      controlador.seleccionar(creada.id);
      expect(
        controlador.cambiarEstado(creada, EstadoIncidencia.atendida),
        isTrue,
      );
      await esperar();

      expect(controlador.seleccionada!.estaAtendida, isTrue);
      expect(controlador.resumenPorZona, isEmpty);
      expect(controlador.totales[EstadoIncidencia.atendida], 1);
      controlador.dispose();
    },
  );

  test('quien no es responsable no puede cambiar el estado', () async {
    final controlador = await iniciar(IncidenciaRepositoryMemoria());
    final creada = registrar(controlador)!;
    await esperar();

    final aceptado = controlador.cambiarEstado(
      creada,
      EstadoIncidencia.atendida,
    );

    expect(aceptado, isFalse);
    expect(controlador.errorOperacion, isNotNull);
    expect(controlador.porId(creada.id)!.estaAtendida, isFalse);
    controlador.dispose();
  });

  test('muestra el error de acceso y permite cerrar sesión', () async {
    final controlador = await iniciar(IncidenciaRepositoryMemoria());

    expect(
      await controlador.iniciarSesion('resp@unsa.edu.pe', 'mala'),
      isFalse,
    );
    expect(controlador.errorSesion, 'Correo o contraseña incorrectos');

    expect(
      await controlador.iniciarSesion('resp@unsa.edu.pe', 'secreta'),
      isTrue,
    );
    await esperar();
    expect(controlador.esResponsable, isTrue);

    await controlador.cerrarSesion();
    await esperar();
    expect(controlador.esResponsable, isFalse);
    controlador.dispose();
  });

  test('informa una falla de carga y se recupera al reintentar', () async {
    final repositorio = _RepositorioInestable();
    final controlador = await iniciar(repositorio);

    repositorio.datos.addError(Exception('sin red'));
    await esperar();
    expect(controlador.errorCarga, isNotNull);
    expect(controlador.cargando, isFalse);

    await controlador.reintentar();
    repositorio.datos.add(const InstantaneaIncidencias([], desdeCache: true));
    await esperar();
    expect(controlador.errorCarga, isNull);
    expect(controlador.desdeCache, isTrue);
    controlador.dispose();
  });

  test('guardar no espera al servidor y avisa si luego falla', () async {
    final repositorio = _RepositorioInestable();
    final controlador = await iniciar(repositorio);

    // La escritura nunca termina, como ocurre sin conexión.
    expect(registrar(controlador), isNotNull);
    expect(controlador.errorOperacion, isNull);

    repositorio.alEscribir = () => Future.error(Exception('rechazado'));
    registrar(controlador);
    await esperar();
    expect(controlador.errorOperacion, 'No se pudo guardar el cambio');
    controlador.dispose();
  });

  test('ignora las respuestas que llegan después de cerrarse', () async {
    final repositorio = _RepositorioInestable();
    final controlador = await iniciar(repositorio);
    final escritura = Completer<void>();
    repositorio.alEscribir = () => escritura.future;
    registrar(controlador);

    controlador.dispose();
    escritura.completeError(Exception('tarde'));
    await esperar();
  });
}
