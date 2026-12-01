import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../models/incidencia.dart';

/// Filtros por estado, zona y tipo.
class FiltrosBarra extends StatelessWidget {
  const FiltrosBarra({super.key});

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final filtro = controlador.filtro;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Selector<EstadoIncidencia>(
            todos: 'Todos los estados',
            valor: filtro.estado,
            opciones: {for (final e in EstadoIncidencia.values) e: e.etiqueta},
            alCambiar: (v) => controlador.filtrar(filtro.conEstado(v)),
          ),
          _Selector<Zona>(
            todos: 'Todas las zonas',
            valor: filtro.zona,
            opciones: {for (final z in Zona.values) z: z.etiqueta},
            alCambiar: (v) => controlador.filtrar(filtro.conZona(v)),
          ),
          _Selector<TipoIncidencia>(
            todos: 'Todos los tipos',
            valor: filtro.tipo,
            opciones: {for (final t in TipoIncidencia.values) t: t.etiqueta},
            alCambiar: (v) => controlador.filtrar(filtro.conTipo(v)),
          ),
          if (!filtro.estaVacio)
            TextButton.icon(
              icon: const Icon(Icons.clear),
              label: const Text('Limpiar'),
              onPressed: controlador.limpiarFiltro,
            ),
        ],
      ),
    );
  }
}

class _Selector<T> extends StatelessWidget {
  const _Selector({
    required this.todos,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
  });

  /// Texto de la opción que no filtra.
  final String todos;
  final T? valor;
  final Map<T, String> opciones;
  final ValueChanged<T?> alCambiar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 175,
      child: DropdownButton<T?>(
        value: valor,
        isExpanded: true,
        items: [
          DropdownMenuItem<T?>(child: _texto(todos)),
          for (final MapEntry(:key, :value) in opciones.entries)
            DropdownMenuItem<T?>(value: key, child: _texto(value)),
        ],
        onChanged: alCambiar,
      ),
    );
  }

  Widget _texto(String texto) =>
      Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis);
}
