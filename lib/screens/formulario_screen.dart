import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/validadores.dart';
import '../models/incidencia.dart';

/// Registra una incidencia nueva o edita [incidencia].
class FormularioScreen extends StatefulWidget {
  const FormularioScreen({super.key, this.incidencia});

  final Incidencia? incidencia;

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formulario = GlobalKey<FormState>();
  late final _detalle = TextEditingController(
    text: widget.incidencia?.detalleLugar,
  );
  late final _descripcion = TextEditingController(
    text: widget.incidencia?.descripcion,
  );
  late TipoIncidencia? _tipo = widget.incidencia?.tipo;
  late Zona? _zona = widget.incidencia?.zona;
  late Gravedad? _gravedad = widget.incidencia?.gravedad;

  @override
  void dispose() {
    _detalle.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formulario.currentState!.validate()) return;

    final controlador = context.read<IncidenciasController>();
    final original = widget.incidencia;
    final bool guardado;
    if (original == null) {
      guardado =
          controlador.crear(
            tipo: _tipo!,
            zona: _zona!,
            gravedad: _gravedad!,
            detalleLugar: _detalle.text,
            descripcion: _descripcion.text,
          ) !=
          null;
    } else {
      // Se parte de la versión más reciente para no pisar un cambio de estado.
      guardado = controlador.editar(
        controlador.porId(original.id) ?? original,
        tipo: _tipo!,
        zona: _zona!,
        gravedad: _gravedad!,
        detalleLugar: _detalle.text,
        descripcion: _descripcion.text,
      );
    }

    final mensajes = ScaffoldMessenger.of(context);
    if (!guardado) {
      mensajes.showSnackBar(
        SnackBar(content: Text(controlador.errorOperacion ?? 'No se guardó')),
      );
      return;
    }
    mensajes.showSnackBar(
      SnackBar(
        content: Text(
          original == null ? 'Incidencia registrada' : 'Cambios guardados',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.incidencia != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar incidencia' : 'Reportar incidencia'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    DropdownButtonFormField<TipoIncidencia>(
                      initialValue: _tipo,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Tipo'),
                      items: [
                        for (final t in TipoIncidencia.values)
                          DropdownMenuItem(value: t, child: Text(t.etiqueta)),
                      ],
                      onChanged: (v) => _tipo = v,
                      validator: (v) => validarSeleccion(v, 'el tipo'),
                    ),
                    DropdownButtonFormField<Zona>(
                      initialValue: _zona,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Zona'),
                      items: [
                        for (final z in Zona.values)
                          DropdownMenuItem(value: z, child: Text(z.etiqueta)),
                      ],
                      onChanged: (v) => _zona = v,
                      validator: (v) => validarSeleccion(v, 'la zona'),
                    ),
                    TextFormField(
                      key: const Key('campoDetalle'),
                      controller: _detalle,
                      maxLength: maxDetalle,
                      decoration: const InputDecoration(
                        labelText: 'Detalle del lugar',
                        hintText: 'Ej. baño del segundo piso',
                      ),
                      validator: validarDetalleLugar,
                    ),
                    DropdownButtonFormField<Gravedad>(
                      initialValue: _gravedad,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Gravedad'),
                      items: [
                        for (final g in Gravedad.values)
                          DropdownMenuItem(value: g, child: Text(g.etiqueta)),
                      ],
                      onChanged: (v) => _gravedad = v,
                      validator: (v) => validarSeleccion(v, 'la gravedad'),
                    ),
                    TextFormField(
                      key: const Key('campoDescripcion'),
                      controller: _descripcion,
                      maxLength: maxDescripcion,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        hintText: '¿Qué está pasando?',
                      ),
                      validator: validarDescripcion,
                    ),
                    FilledButton(
                      onPressed: _guardar,
                      child: Text(editando ? 'Guardar cambios' : 'Registrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
