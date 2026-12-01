import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../widgets/comunes.dart';
import '../widgets/detalle_incidencia.dart';
import '../widgets/ficha_incidencia.dart';
import '../widgets/filtros_barra.dart';
import 'detalle_screen.dart';

/// Lista filtrable. En pantalla amplia muestra el detalle a un lado.
class ListadoScreen extends StatelessWidget {
  const ListadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!esPantallaAmplia(context)) return const _Lista();

    final seleccionada = context.watch<IncidenciasController>().seleccionada;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(width: 420, child: _Lista()),
        const VerticalDivider(width: 1),
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: seleccionada == null
                ? const MensajeCentral(
                    icono: Icons.touch_app_outlined,
                    texto: 'Selecciona una incidencia para ver su detalle',
                  )
                : DetalleIncidencia(seleccionada, key: Key(seleccionada.id)),
          ),
        ),
      ],
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista();

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final incidencias = controlador.incidenciasFiltradas;
    final amplia = esPantallaAmplia(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FiltrosBarra(),
        Expanded(
          child: switch (incidencias) {
            _ when !controlador.hayRegistros => const MensajeCentral(
              icono: Icons.inbox_outlined,
              texto:
                  'Todavía no hay incidencias.\n'
                  'Usa «Reportar» para registrar la primera.',
            ),
            [] => MensajeCentral(
              icono: Icons.filter_alt_off_outlined,
              texto: 'Ninguna incidencia coincide con los filtros',
              accion: OutlinedButton(
                onPressed: controlador.limpiarFiltro,
                child: const Text('Quitar filtros'),
              ),
            ),
            _ => ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
              itemCount: incidencias.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, indice) {
                final incidencia = incidencias[indice];
                return FichaIncidencia(
                  key: ValueKey(incidencia.id),
                  incidencia: incidencia,
                  dias: diasSinAtender(incidencia, controlador.ahora),
                  seleccionada:
                      amplia && controlador.seleccionada?.id == incidencia.id,
                  alTocar: () {
                    controlador.seleccionar(incidencia.id);
                    if (amplia) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DetalleScreen(id: incidencia.id),
                      ),
                    );
                  },
                );
              },
            ),
          },
        ),
      ],
    );
  }
}
