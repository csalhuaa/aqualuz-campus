/// Validadores de formulario. Devuelven el mensaje de error, o `null` si el
/// valor es correcto.
library;

const int minDetalle = 3;
const int maxDetalle = 80;
const int minDescripcion = 10;
const int maxDescripcion = 300;

String? validarDetalleLugar(String? valor) => _validarTexto(
  valor,
  campo: 'el detalle del lugar',
  minimo: minDetalle,
  maximo: maxDetalle,
);

String? validarDescripcion(String? valor) => _validarTexto(
  valor,
  campo: 'la descripción',
  minimo: minDescripcion,
  maximo: maxDescripcion,
);

/// Para listas desplegables: [campo] completa la frase "Selecciona ...".
String? validarSeleccion(Object? valor, String campo) =>
    valor == null ? 'Selecciona $campo' : null;

String? validarCorreo(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Ingresa el correo';
  final formato = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  return formato.hasMatch(texto) ? null : 'Ingresa un correo válido';
}

String? validarClave(String? valor) =>
    (valor == null || valor.isEmpty) ? 'Ingresa la contraseña' : null;

String? _validarTexto(
  String? valor, {
  required String campo,
  required int minimo,
  required int maximo,
}) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Ingresa $campo';
  if (texto.length < minimo) return 'Escribe al menos $minimo caracteres';
  if (texto.length > maximo) return 'Escribe como máximo $maximo caracteres';
  return null;
}
