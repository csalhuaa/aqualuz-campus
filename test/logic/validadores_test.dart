import 'package:aqualuz_campus/logic/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el detalle del lugar exige entre 3 y 80 caracteres', () {
    expect(validarDetalleLugar(null), isNotNull);
    expect(validarDetalleLugar('   '), isNotNull);
    expect(validarDetalleLugar(' ab '), isNotNull);
    expect(validarDetalleLugar('abc'), isNull);
    expect(validarDetalleLugar('a' * 80), isNull);
    expect(validarDetalleLugar('a' * 81), isNotNull);
  });

  test('la descripción exige entre 10 y 300 caracteres', () {
    expect(validarDescripcion('a' * 9), isNotNull);
    expect(validarDescripcion('a' * 10), isNull);
    expect(validarDescripcion('a' * 300), isNull);
    expect(validarDescripcion('a' * 301), isNotNull);
  });

  test('las listas desplegables son obligatorias', () {
    expect(validarSeleccion(null, 'una zona'), 'Selecciona una zona');
    expect(validarSeleccion('x', 'una zona'), isNull);
  });

  test('valida el correo y la contraseña', () {
    expect(validarCorreo(''), isNotNull);
    expect(validarCorreo('responsable'), isNotNull);
    expect(validarCorreo(' responsable@unsa.edu.pe '), isNull);
    expect(validarClave(''), isNotNull);
    expect(validarClave('secreta'), isNull);
  });
}
