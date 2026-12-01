/// Identidad visual: señalética de campus. El azul siempre significa agua y el
/// amarillo siempre significa luz.
library;

import 'package:flutter/material.dart';

abstract final class Paleta {
  static const tinta = Color(0xFF0E2233);
  static const tintaSuave = Color(0xFF4A5D6C);
  static const agua = Color(0xFF0B5FA5);
  static const luz = Color(0xFFFFC83D);
  static const niebla = Color(0xFFEAF1F4);
  static const linea = Color(0xFFC9D8DF);
  static const alerta = Color(0xFFC62F35);
  static const resuelto = Color(0xFF17694B);
}

/// Tipografía de señalética, para títulos y cifras.
const fuenteRotulo = 'BarlowCondensed';

/// Tipografía pensada para leerse con facilidad, para todo lo demás.
const fuenteTexto = 'AtkinsonHyperlegible';

/// Estilo de rótulo con el tamaño indicado.
TextStyle rotulo(
  double tamano, {
  Color color = Paleta.tinta,
  FontWeight peso = FontWeight.w700,
}) => TextStyle(
  fontFamily: fuenteRotulo,
  fontSize: tamano,
  fontWeight: peso,
  height: 1.05,
  color: color,
);

ThemeData crearTema() {
  const esquema = ColorScheme.light(
    primary: Paleta.agua,
    onPrimary: Colors.white,
    secondary: Paleta.luz,
    onSecondary: Paleta.tinta,
    surface: Colors.white,
    onSurface: Paleta.tinta,
    onSurfaceVariant: Paleta.tintaSuave,
    outline: Paleta.tintaSuave,
    outlineVariant: Paleta.linea,
    error: Paleta.alerta,
    onError: Colors.white,
  );

  OutlineInputBorder borde(Color color, [double grosor = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: color, width: grosor),
      );

  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
  const textoBoton = TextStyle(
    fontFamily: fuenteTexto,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  return ThemeData(
    colorScheme: esquema,
    fontFamily: fuenteTexto,
    scaffoldBackgroundColor: Paleta.niebla,
    appBarTheme: AppBarTheme(
      backgroundColor: Paleta.tinta,
      foregroundColor: Colors.white,
      titleTextStyle: rotulo(26, color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: borde(Paleta.linea),
      enabledBorder: borde(Paleta.linea),
      focusedBorder: borde(Paleta.agua, 2.5),
      errorBorder: borde(Paleta.alerta),
      focusedErrorBorder: borde(Paleta.alerta, 2.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Paleta.tinta,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        shape: forma,
        textStyle: textoBoton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Paleta.tinta,
        minimumSize: const Size(64, 48),
        side: const BorderSide(color: Paleta.tinta, width: 1.5),
        shape: forma,
        textStyle: textoBoton,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Paleta.tinta,
      foregroundColor: Colors.white,
      shape: forma,
      extendedTextStyle: textoBoton,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Paleta.luz,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Paleta.tinta,
      indicatorColor: Paleta.luz,
      selectedIconTheme: IconThemeData(color: Paleta.tinta),
      unselectedIconTheme: IconThemeData(color: Colors.white),
      selectedLabelTextStyle: TextStyle(
        fontFamily: fuenteTexto,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontFamily: fuenteTexto,
        color: Colors.white,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Paleta.tinta,
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: Paleta.linea),
  );
}
