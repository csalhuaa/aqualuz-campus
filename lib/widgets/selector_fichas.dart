import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Campo de formulario donde todas las opciones están a la vista como botones.
class SelectorFichas<T> extends FormField<T> {
  SelectorFichas({
    super.key,
    required String titulo,
    required List<T> opciones,
    required String Function(T) etiqueta,
    required ValueChanged<T> alElegir,
    Widget Function(T opcion, Color color)? adorno,
    (Color, Color) Function(T)? colores,
    bool enFila = false,
    bool enCuadricula = false,
    super.initialValue,
    super.validator,
  }) : super(
         builder: (campo) {
           Widget ficha(T opcion) {
             final elegida = campo.value == opcion;
             final (fondo, texto) = elegida
                 ? colores?.call(opcion) ?? (Paleta.tinta, Colors.white)
                 : (Colors.white, Paleta.tinta);
             return Semantics(
               button: true,
               selected: elegida,
               child: Material(
                 color: fondo,
                 shape: RoundedRectangleBorder(
                   borderRadius: BorderRadius.circular(8),
                   side: BorderSide(
                     color: elegida ? Paleta.tinta : Paleta.linea,
                     width: elegida ? 2 : 1.5,
                   ),
                 ),
                 clipBehavior: Clip.antiAlias,
                 child: InkWell(
                   key: Key('opcion-$opcion'),
                   onTap: () {
                     campo.didChange(opcion);
                     alElegir(opcion);
                   },
                   child: Padding(
                     padding: const EdgeInsets.symmetric(
                       horizontal: 12,
                       vertical: 8,
                     ),
                     // En cuadrícula el adorno va al lado; si no, encima.
                     child: Flex(
                       direction: enCuadricula
                           ? Axis.horizontal
                           : Axis.vertical,
                       mainAxisSize: MainAxisSize.min,
                       mainAxisAlignment: MainAxisAlignment.center,
                       spacing: enCuadricula ? 8 : 6,
                       children: [
                         if (adorno != null) adorno(opcion, texto),
                         Flexible(
                           fit: enCuadricula ? FlexFit.tight : FlexFit.loose,
                           child: Text(
                             etiqueta(opcion),
                             textAlign: enCuadricula
                                 ? TextAlign.start
                                 : TextAlign.center,
                             style: TextStyle(
                               color: texto,
                               fontWeight: FontWeight.w700,
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                 ),
               ),
             );
           }

           final error = campo.errorText;
           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             spacing: 8,
             children: [
               Text(titulo, style: rotulo(22)),
               if (enFila)
                 IntrinsicHeight(
                   child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                     spacing: 8,
                     children: [
                       for (final o in opciones) Expanded(child: ficha(o)),
                     ],
                   ),
                 )
               else if (enCuadricula)
                 LayoutBuilder(
                   builder: (context, limites) {
                     final columnas = limites.maxWidth >= 520 ? 3 : 2;
                     final ancho =
                         (limites.maxWidth - 8 * (columnas - 1)) / columnas;
                     return Wrap(
                       spacing: 8,
                       runSpacing: 8,
                       children: [
                         for (final o in opciones)
                           SizedBox(width: ancho, height: 64, child: ficha(o)),
                       ],
                     );
                   },
                 )
               else
                 Wrap(
                   spacing: 8,
                   runSpacing: 8,
                   children: [for (final o in opciones) ficha(o)],
                 ),
               if (error != null)
                 Text(error, style: const TextStyle(color: Paleta.alerta)),
             ],
           );
         },
       );
}
