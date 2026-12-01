import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/prioridad.dart';
import '../models/incidencia.dart';
import '../widgets/comunes.dart';
import '../widgets/detalle_incidencia.dart';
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
      children: [
        const SizedBox(width: 380, child: _Lista()),
        const VerticalDivider(width: 1),
        Expanded(
          child: seleccionada == null
              ? const MensajeCentral(
                  icono: Icons.touch_app_outlined,
                  texto: 'Selecciona una incidencia para ver su detalle',
                )
              : DetalleIncidencia(seleccionada, key: Key(seleccionada.id)),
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

    return Column(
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
              accion: TextButton(
                onPressed: controlador.limpiarFiltro,
                child: const Text('Quitar filtros'),
              ),
            ),
            _ => ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: incidencias.length,
              itemBuilder: (context, indice) => _Elemento(incidencias[indice]),
            ),
          },
        ),
      ],
    );
  }
}

class _Elemento extends StatelessWidget {
  const _Elemento(this.incidencia);

  final Incidencia incidencia;

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final amplia = esPantallaAmplia(context);
    final espera = incidencia.estaAtendida
        ? incidencia.gravedad.etiqueta
        : textoEspera(diasSinAtender(incidencia, controlador.ahora));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        selected: amplia && controlador.seleccionada?.id == incidencia.id,
        leading: Icon(iconoDeTipo(incidencia.tipo)),
        title: Text(
          incidencia.detalleLugar,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${incidencia.zona.etiqueta}\n$espera'),
        isThreeLine: true,
        trailing: EtiquetaEstado(incidencia.estado),
        onTap: () {
          controlador.seleccionar(incidencia.id);
          if (amplia) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DetalleScreen(id: incidencia.id),
            ),
          );
        },
      ),
    );
  }
}
