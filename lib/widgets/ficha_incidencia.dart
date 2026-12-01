import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../theme/tema.dart';
import 'comunes.dart';

/// Incidencia en el listado. El bloque de color indica el tipo y muestra en
/// grande los días que lleva esperando.
class FichaIncidencia extends StatelessWidget {
  const FichaIncidencia({
    super.key,
    required this.incidencia,
    required this.dias,
    required this.seleccionada,
    required this.alTocar,
  });

  final Incidencia incidencia;
  final int dias;
  final bool seleccionada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final atendida = incidencia.estaAtendida;
    final (fondo, sobreFondo) = atendida
        ? (Paleta.linea, Paleta.tinta)
        : coloresDeTipo(incidencia.tipo);
    final radio = BorderRadius.circular(10);

    return Semantics(
      selected: seleccionada,
      button: true,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radio,
          side: seleccionada
              ? const BorderSide(color: Paleta.tinta, width: 3)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: alTocar,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Bloque(
                  fondo: fondo,
                  color: sobreFondo,
                  tipo: incidencia.tipo,
                  dias: atendida ? null : dias,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(
                          incidencia.detalleLugar,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: rotulo(22),
                        ),
                        Text(
                          incidencia.zona.etiqueta,
                          style: const TextStyle(color: Paleta.tintaSuave),
                        ),
                        Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 6,
                              children: [
                                MedidorGravedad(incidencia.gravedad),
                                Text(
                                  incidencia.gravedad.etiqueta,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                            EtiquetaEstado(incidencia.estado),
                            if (incidencia.tieneFoto)
                              const Icon(
                                Icons.photo_camera,
                                size: 18,
                                color: Paleta.tintaSuave,
                                semanticLabel: 'Con foto',
                              ),
                          ],
                        ),
                      ],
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
}

class _Bloque extends StatelessWidget {
  const _Bloque({
    required this.fondo,
    required this.color,
    required this.tipo,
    required this.dias,
  });

  final Color fondo;
  final Color color;
  final TipoIncidencia tipo;

  /// `null` cuando ya fue atendida.
  final int? dias;

  @override
  Widget build(BuildContext context) {
    final espera = dias;
    return Semantics(
      label:
          '${tipo.etiqueta}. '
          '${espera == null ? 'Atendida' : textoEspera(espera)}',
      excludeSemantics: true,
      child: Container(
        width: 82,
        color: fondo,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconoDeTipo(tipo), color: color, size: 22),
            if (espera == null)
              Icon(Icons.check, color: color, size: 36)
            else ...[
              FittedBox(
                child: Text(
                  espera == 0 ? 'Hoy' : '$espera',
                  style: rotulo(40, color: color),
                ),
              ),
              if (espera > 0)
                Text(
                  espera == 1 ? 'día' : 'días',
                  style: TextStyle(color: color, fontSize: 13),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
