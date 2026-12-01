/// Persona que está usando la app.
class Sesion {
  const Sesion({required this.uid, this.esResponsable = false, this.correo});

  final String uid;

  /// Solo un responsable puede editar y cambiar el estado de las incidencias.
  final bool esResponsable;
  final String? correo;
}

/// Error de acceso con un mensaje listo para mostrar.
class AuthException implements Exception {
  const AuthException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Manejo de la sesión: anónima para reportar, con correo para atender.
abstract interface class AuthRepository {
  /// Emite la sesión actual y cada cambio posterior.
  Stream<Sesion> observar();

  /// Abre una sesión anónima si no hay ninguna.
  Future<void> asegurarSesion();

  /// Lanza [AuthException] si no se puede entrar.
  Future<void> iniciarSesionResponsable(String correo, String clave);

  /// Vuelve a la sesión anónima.
  Future<void> cerrarSesion();
}
