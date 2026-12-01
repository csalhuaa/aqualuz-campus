import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../logic/validadores.dart';
import '../models/incidencia.dart';
import '../theme/tema.dart';
import '../widgets/comunes.dart';
import '../widgets/selector_foto.dart';
import '../widgets/selector_fichas.dart';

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
  Uint8List? _foto;

  // Mantienen cada campo al cambiar de distribución y permiten desplazarse
  // hasta el primero con error.
  final _claveFoto = GlobalKey();
  final _claveTipo = GlobalKey();
  final _claveZona = GlobalKey();
  final _claveDetalle = GlobalKey();
  final _claveGravedad = GlobalKey();
  final _claveDescripcion = GlobalKey();

  @override
  void initState() {
    super.initState();
    _detalle.addListener(_actualizar);
    _descripcion.addListener(_actualizar);
  }

  void _actualizar() => setState(() {});

  /// Datos obligatorios en el orden del formulario, con su nombre corto.
  List<({GlobalKey clave, String nombre, bool completo})> get _requisitos => [
    (clave: _claveTipo, nombre: 'tipo', completo: _tipo != null),
    (clave: _claveZona, nombre: 'zona', completo: _zona != null),
    (
      clave: _claveDetalle,
      nombre: 'lugar',
      completo: validarDetalleLugar(_detalle.text) == null,
    ),
    (clave: _claveGravedad, nombre: 'gravedad', completo: _gravedad != null),
    (
      clave: _claveDescripcion,
      nombre: 'descripción',
      completo: validarDescripcion(_descripcion.text) == null,
    ),
  ];

  bool get _hayCambios {
    final original = widget.incidencia;
    return _tipo != original?.tipo ||
        _zona != original?.zona ||
        _gravedad != original?.gravedad ||
        _detalle.text != (original?.detalleLugar ?? '') ||
        _descripcion.text != (original?.descripcion ?? '') ||
        _foto != null;
  }

  /// Pide confirmación antes de perder lo escrito.
  Future<void> _confirmarSalida() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Salir sin guardar?'),
        content: const Text('Se perderá lo que completaste.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Seguir editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (salir == true && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _detalle.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formulario.currentState!.validate()) {
      final pendiente = _requisitos.where((r) => !r.completo).firstOrNull;
      final destino = pendiente?.clave.currentContext;
      if (destino != null) {
        Scrollable.ensureVisible(
          destino,
          alignment: 0.05,
          duration: const Duration(milliseconds: 300),
        );
      }
      return;
    }

    final controlador = context.read<IncidenciasController>();
    final original = widget.incidencia;
    final bool guardado;
    if (original == null) {
      final nueva = controlador.crear(
        tipo: _tipo!,
        zona: _zona!,
        gravedad: _gravedad!,
        detalleLugar: _detalle.text,
        descripcion: _descripcion.text,
        foto: _foto,
      );
      // En pantalla amplia el reporte nuevo queda abierto a un lado.
      if (nueva != null) controlador.seleccionar(nueva.id);
      guardado = nueva != null;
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

    // La foto solo se adjunta al reportar.
    final foto = editando
        ? null
        : SelectorFoto(
            key: _claveFoto,
            alCambiar: (f) => setState(() => _foto = f),
          );
    final tipo = KeyedSubtree(
      key: _claveTipo,
      child: SelectorFichas<TipoIncidencia>(
        titulo: '¿Qué encontraste?',
        opciones: TipoIncidencia.values,
        etiqueta: (t) => t.etiqueta,
        adorno: (t, color) => Icon(iconoDeTipo(t), color: color, size: 36),
        colores: coloresDeTipo,
        enFila: true,
        initialValue: _tipo,
        alElegir: (v) => setState(() => _tipo = v),
        validator: (v) => validarSeleccion(v, 'el tipo'),
      ),
    );
    final zona = KeyedSubtree(
      key: _claveZona,
      child: SelectorFichas<Zona>(
        titulo: '¿En qué zona?',
        opciones: Zona.values,
        etiqueta: (z) => z.etiqueta,
        adorno: (z, color) => Icon(iconoDeZona(z), color: color, size: 22),
        enCuadricula: true,
        initialValue: _zona,
        alElegir: (v) => setState(() => _zona = v),
        validator: (v) => validarSeleccion(v, 'la zona'),
      ),
    );
    final detalle = KeyedSubtree(
      key: _claveDetalle,
      child: TextFormField(
        key: const Key('campoDetalle'),
        controller: _detalle,
        maxLength: maxDetalle,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Detalle del lugar',
          hintText: 'Ej. baño del segundo piso',
        ),
        validator: validarDetalleLugar,
      ),
    );
    final gravedad = KeyedSubtree(
      key: _claveGravedad,
      child: SelectorFichas<Gravedad>(
        titulo: '¿Qué tan grave es?',
        opciones: Gravedad.values,
        etiqueta: (g) => g.etiqueta,
        adorno: (g, color) => MedidorGravedad(g, color: color),
        enFila: true,
        initialValue: _gravedad,
        alElegir: (v) => setState(() => _gravedad = v),
        validator: (v) => validarSeleccion(v, 'la gravedad'),
      ),
    );
    final descripcion = KeyedSubtree(
      key: _claveDescripcion,
      child: TextFormField(
        key: const Key('campoDescripcion'),
        controller: _descripcion,
        maxLength: maxDescripcion,
        minLines: 3,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Descripción',
          hintText: '¿Qué está pasando?',
          alignLabelWithHint: true,
        ),
        validator: validarDescripcion,
      ),
    );

    Widget columna(List<Widget> hijos) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: hijos,
    );

    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _confirmarSalida();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(editando ? 'Editar incidencia' : 'Reportar incidencia'),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: esPantallaAmplia(context) ? 1000 : 600,
                      ),
                      child: Form(
                        key: _formulario,
                        child: esPantallaAmplia(context)
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 32,
                                children: [
                                  Expanded(
                                    child: columna([?foto, tipo, gravedad]),
                                  ),
                                  Expanded(
                                    child: columna([
                                      zona,
                                      detalle,
                                      descripcion,
                                    ]),
                                  ),
                                ],
                              )
                            : columna([
                                ?foto,
                                tipo,
                                zona,
                                detalle,
                                gravedad,
                                descripcion,
                              ]),
                      ),
                    ),
                  ),
                ),
              ),
              _BarraEnvio(
                completos: [for (final r in _requisitos) r.completo],
                faltan: [
                  for (final r in _requisitos)
                    if (!r.completo) r.nombre,
                ],
                texto: editando ? 'Guardar cambios' : 'Registrar',
                alEnviar: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra fija con el avance del formulario y el botón para enviarlo.
class _BarraEnvio extends StatelessWidget {
  const _BarraEnvio({
    required this.completos,
    required this.faltan,
    required this.texto,
    required this.alEnviar,
  });

  final List<bool> completos;
  final List<String> faltan;
  final String texto;
  final VoidCallback alEnviar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                // Un tramo por dato obligatorio.
                ExcludeSemantics(
                  child: Row(
                    spacing: 4,
                    children: [
                      for (final completo in completos)
                        Expanded(
                          child: Container(
                            height: 6,
                            color: completo ? Paleta.resuelto : Paleta.linea,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  faltan.isEmpty ? 'Todo listo' : 'Falta: ${faltan.join(', ')}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Paleta.tintaSuave,
                  ),
                ),
                FilledButton(onPressed: alEnviar, child: Text(texto)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
