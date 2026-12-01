import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../auth_repository.dart';

/// Sesiones con Firebase Authentication. Es responsable la cuenta que tiene un
/// documento en la colección `responsables`.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<Sesion> observar() {
    return _auth
        .authStateChanges()
        .where((usuario) => usuario != null)
        .asyncMap((usuario) async {
          return Sesion(
            uid: usuario!.uid,
            correo: usuario.email,
            esResponsable:
                !usuario.isAnonymous && await _esResponsable(usuario.uid),
          );
        });
  }

  @override
  Future<void> asegurarSesion() async {
    // La primera emisión llega cuando ya se recuperó la sesión guardada.
    final usuario = await _auth.authStateChanges().first;
    if (usuario == null) await _auth.signInAnonymously();
  }

  @override
  Future<void> iniciarSesionResponsable(String correo, String clave) async {
    final UserCredential credencial;
    try {
      credencial = await _auth.signInWithEmailAndPassword(
        email: correo,
        password: clave,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(mensajeDeAcceso(error.code));
    }
    if (!await _esResponsable(credencial.user!.uid)) {
      await cerrarSesion();
      throw const AuthException('Esta cuenta no tiene permiso de responsable');
    }
  }

  /// Pasa directamente a una sesión anónima. No se usa `signOut` porque, sin
  /// sesión, las reglas cortarían la lectura de incidencias.
  @override
  Future<void> cerrarSesion() async {
    await _auth.signInAnonymously();
  }

  Future<bool> _esResponsable(String uid) async {
    try {
      final documento = await _firestore
          .collection('responsables')
          .doc(uid)
          .get();
      return documento.exists;
    } on FirebaseException {
      // Sin conexión y sin copia local no se puede confirmar el permiso.
      return false;
    }
  }
}

/// Traduce los códigos de error de Firebase.
String mensajeDeAcceso(String codigo) => switch (codigo) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-email' => 'Correo o contraseña incorrectos',
  'network-request-failed' => 'Sin conexión. Inténtalo cuando tengas internet',
  'too-many-requests' => 'Demasiados intentos. Espera unos minutos',
  'user-disabled' => 'Esta cuenta está deshabilitada',
  'operation-not-allowed' =>
    'El acceso con correo no está habilitado en el proyecto',
  _ => 'No se pudo iniciar sesión ($codigo)',
};
