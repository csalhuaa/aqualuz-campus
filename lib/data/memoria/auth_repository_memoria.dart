import 'dart:async';

import '../auth_repository.dart';

/// Sesiones en memoria, con una única cuenta de responsable.
class AuthRepositoryMemoria implements AuthRepository {
  AuthRepositoryMemoria({required this.correo, required this.clave});

  static const _anonima = Sesion(uid: 'anonimo');

  final String correo;
  final String clave;

  final _cambios = StreamController<Sesion>.broadcast();
  Sesion? _sesion;

  @override
  Stream<Sesion> observar() {
    return Stream.multi((oyente) {
      final actual = _sesion;
      if (actual != null) oyente.add(actual);
      final suscripcion = _cambios.stream.listen(oyente.add);
      oyente.onCancel = suscripcion.cancel;
    });
  }

  @override
  Future<void> asegurarSesion() async {
    if (_sesion == null) _cambiar(_anonima);
  }

  @override
  Future<void> iniciarSesionResponsable(String correo, String clave) async {
    if (correo.trim() != this.correo || clave != this.clave) {
      throw const AuthException('Correo o contraseña incorrectos');
    }
    _cambiar(
      Sesion(uid: 'responsable', esResponsable: true, correo: this.correo),
    );
  }

  @override
  Future<void> cerrarSesion() async => _cambiar(_anonima);

  void _cambiar(Sesion sesion) {
    _sesion = sesion;
    _cambios.add(sesion);
  }
}
