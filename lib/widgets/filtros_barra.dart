import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../models/incidencia.dart';
import '../theme/tema.dart';

/// Filtros: el estado siempre a la vista; zona y tipo en menús.
class FiltrosBarra extends StatelessWidget {
  const FiltrosBarra({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final filtro = controlador.filtro;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // Se desplaza en horizontal si no entra en el ancho disponible.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                for (final estado in [null, ...EstadoIncidencia.values])
                  ChoiceChip(
                    key: Key('filtro-${estado?.name ?? 'todas'}'),
                    label: Text(estado?.etiqueta ?? 'Todas'),
                    selected: filtro.estado == estado,
                    showCheckmark: false,
                    padding: const EdgeInsets.all(4),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    backgroundColor: Colors.white,
                    selectedColor: Paleta.tinta,
                    labelStyle: TextStyle(
                      fontFamily: fuenteTexto,
                      fontWeight: FontWeight.w700,
                      color: filtro.estado == estado
                          ? Colors.white
                          : Paleta.tinta,
                    ),
                    side: const BorderSide(color: Paleta.linea),
                    onSelected: (_) =>
                        controlador.filtrar(filtro.conEstado(estado)),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _Menu<Zona>(
                todos: 'Todas las zonas',
                icono: Icons.place_outlined,
                valor: filtro.zona,
                opciones: {for (final z in Zona.values) z: z.etiqueta},
                alElegir: (v) => controlador.filtrar(filtro.conZona(v)),
              ),
              _Menu<TipoIncidencia>(
                todos: 'Todos los tipos',
                icono: Icons.category_outlined,
                valor: filtro.tipo,
                opciones: {
                  for (final t in TipoIncidencia.values) t: t.etiqueta,
                },
                alElegir: (v) => controlador.filtrar(filtro.conTipo(v)),
              ),
              if (!filtro.estaVacio)
                TextButton.icon(
                  icon: const Icon(Icons.clear),
                  label: const Text('Limpiar'),
                  onPressed: controlador.limpiarFiltro,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Menu<T> extends StatelessWidget {
  const _Menu({
    required this.todos,
    required this.icono,
    required this.valor,
    required this.opciones,
    required this.alElegir,
  });

  /// Texto de la opción que no filtra.
  final String todos;
  final IconData icono;
  final T? valor;
  final Map<T, String> opciones;
  final ValueChanged<T?> alElegir;

  @override
  Widget build(BuildContext context) {
    final activo = valor != null;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: () => alElegir(null), child: Text(todos)),
        for (final MapEntry(:key, :value) in opciones.entries)
          MenuItemButton(onPressed: () => alElegir(key), child: Text(value)),
      ],
      builder: (context, menu, _) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: activo ? Paleta.luz : Colors.white,
          side: BorderSide(color: activo ? Paleta.tinta : Paleta.linea),
        ),
        icon: Icon(icono, size: 18),
        label: Text(
          activo ? opciones[valor]! : todos,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
