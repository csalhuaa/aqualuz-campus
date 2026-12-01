import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../data/incidencia_repository.dart';
import '../models/incidencia.dart';
import 'filtros.dart';
import 'prioridad.dart';

/// Estado de la app: conecta las pantallas con los datos y avisa cuando cambian.
class IncidenciasController extends ChangeNotifier {
  IncidenciasController({
    required this._repositorio,
    required this._auth,
    this._ahora = DateTime.now,
  });

  final IncidenciaRepository _repositorio;
  final AuthRepository _auth;
  final DateTime Function() _ahora;

  StreamSubscription<InstantaneaIncidencias>? _datos;
  StreamSubscription<Sesion>? _sesiones;
  bool _cerrado = false;

  List<Incidencia> _incidencias = const [];
  String? _seleccionadaId;
  FiltroIncidencias _filtro = const FiltroIncidencias();

  bool _cargando = true;
  bool _desdeCache = false;
  bool _cambiosPendientes = false;
  String? _errorCarga;
  String? _errorOperacion;
  String? _errorSesion;
  Sesion? _sesion;

  bool get cargando => _cargando;
  bool get desdeCache => _desdeCache;
  bool get cambiosPendientes => _cambiosPendientes;
  String? get errorCarga => _errorCarga;
  String? get errorOperacion => _errorOperacion;
  String? get errorSesion => _errorSesion;
  Sesion? get sesion => _sesion;
  bool get esResponsable => _sesion?.esResponsable ?? false;
  FiltroIncidencias get filtro => _filtro;
  bool get hayRegistros => _incidencias.isNotEmpty;
  DateTime get ahora => _ahora();

  /// Primero las no atendidas, por prioridad y luego las más recientes.
  List<Incidencia> get incidenciasFiltradas {
    final momento = _ahora();
    return _filtro.aplicar(_incidencias)..sort((a, b) {
      if (a.estaAtendida != b.estaAtendida) return a.estaAtendida ? 1 : -1;
      final diferencia = puntaje(b, momento) - puntaje(a, momento);
      if (diferencia != 0) return diferencia;
      return b.fechaReporte.compareTo(a.fechaReporte);
    });
  }

  /// Incidencia abierta en el detalle, siempre con sus datos más recientes.
  Incidencia? get seleccionada => porId(_seleccionadaId);

  Incidencia? porId(String? id) {
    for (final incidencia in _incidencias) {
      if (incidencia.id == id) return incidencia;
    }
    return null;
  }

  List<ResumenZona> get resumenPorZona =>
      calcularResumen(_incidencias, _ahora());

  Map<EstadoIncidencia, int> get totales => contarPorEstado(_incidencias);

  /// Abre la sesión y empieza a escuchar los datos.
  Future<void> iniciar() async {
    _cargando = true;
    _errorCarga = null;
    _avisar();
    try {
      await _sesiones?.cancel();
      _sesiones = _auth.observar().listen((sesion) {
        _sesion = sesion;
        _avisar();
      }, onError: (Object _) => _fallarCarga());
      await _auth.asegurarSesion();
      if (_cerrado) return;
      await _datos?.cancel();
      _datos = _repositorio.observar().listen((instantanea) {
        _incidencias = instantanea.incidencias;
        _desdeCache = instantanea.desdeCache;
        _cambiosPendientes = instantanea.cambiosPendientes;
        _cargando = false;
        _errorCarga = null;
        _avisar();
      }, onError: (Object _) => _fallarCarga());
    } catch (_) {
      _fallarCarga();
    }
  }

  Future<void> reintentar() => iniciar();

  void filtrar(FiltroIncidencias filtro) {
    _filtro = filtro;
    _avisar();
  }

  void limpiarFiltro() => filtrar(const FiltroIncidencias());

  void seleccionar(String? id) {
    _seleccionadaId = id;
    _avisar();
  }

  void limpiarErrorOperacion() {
    _errorOperacion = null;
    _avisar();
  }

  /// Registra una incidencia. Devuelve `null` si todavía no hay sesión.
  Incidencia? crear({
    required TipoIncidencia tipo,
    required Zona zona,
    required String detalleLugar,
    required Gravedad gravedad,
    required String descripcion,
    Uint8List? foto,
  }) {
    final sesion = _sesion;
    if (sesion == null) {
      _rechazar(
        'No se pudo registrar: todavía no hay conexión con el servicio',
      );
      return null;
    }
    final incidencia = Incidencia(
      id: _repositorio.nuevoId(),
      tipo: tipo,
      zona: zona,
      detalleLugar: detalleLugar.trim(),
      gravedad: gravedad,
      descripcion: descripcion.trim(),
      fechaReporte: _ahora(),
      reportadoPor: sesion.uid,
      tieneFoto: foto != null,
    );
    _escribir(_repositorio.crear(incidencia, foto: foto));
    return incidencia;
  }

  Future<Uint8List?> leerFoto(String id) => _repositorio.leerFoto(id);

  /// Corrige los datos de una incidencia. Solo para responsables.
  bool editar(
    Incidencia incidencia, {
    required TipoIncidencia tipo,
    required Zona zona,
    required String detalleLugar,
    required Gravedad gravedad,
    required String descripcion,
  }) {
    return _actualizar(
      incidencia.copyWith(
        tipo: tipo,
        zona: zona,
        detalleLugar: detalleLugar.trim(),
        gravedad: gravedad,
        descripcion: descripcion.trim(),
      ),
    );
  }

  /// Cambia el estado de una incidencia. Solo para responsables.
  bool cambiarEstado(Incidencia incidencia, EstadoIncidencia estado) =>
      _actualizar(incidencia.conEstado(estado, _ahora()));

  Future<bool> iniciarSesion(String correo, String clave) async {
    _errorSesion = null;
    _avisar();
    try {
      await _auth.iniciarSesionResponsable(correo.trim(), clave);
      return true;
    } on AuthException catch (error) {
      _errorSesion = error.mensaje;
    } catch (_) {
      _errorSesion = 'No se pudo iniciar sesión. Revisa tu conexión';
    }
    _avisar();
    return false;
  }

  Future<void> cerrarSesion() async {
    try {
      await _auth.cerrarSesion();
    } catch (_) {
      _rechazar('No se pudo cerrar la sesión. Revisa tu conexión');
    }
  }

  bool _actualizar(Incidencia incidencia) {
    // Las reglas del servidor aplican la misma restricción.
    if (!esResponsable) {
      _rechazar('Solo un responsable puede modificar incidencias');
      return false;
    }
    _escribir(_repositorio.actualizar(incidencia));
    return true;
  }

  /// No se espera la confirmación del servidor: sin conexión tardaría
  /// indefinidamente. Si la escritura falla, se avisa después.
  void _escribir(Future<void> operacion) {
    unawaited(
      operacion.catchError((Object _) {
        _rechazar('No se pudo guardar el cambio');
      }),
    );
  }

  void _rechazar(String mensaje) {
    _errorOperacion = mensaje;
    _avisar();
  }

  void _fallarCarga() {
    _cargando = false;
    _errorCarga = 'No se pudieron cargar las incidencias. Revisa tu conexión';
    _avisar();
  }

  /// Una respuesta puede llegar cuando el controlador ya se cerró.
  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _datos?.cancel();
    _sesiones?.cancel();
    super.dispose();
  }
}
