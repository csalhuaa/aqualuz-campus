import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../theme/tema.dart';

/// Foto de una incidencia. Se pide al mostrarse y se amplía al tocarla.
class FotoIncidencia extends StatefulWidget {
  const FotoIncidencia(this.id, {super.key});

  final String id;

  @override
  State<FotoIncidencia> createState() => _FotoIncidenciaState();
}

class _FotoIncidenciaState extends State<FotoIncidencia> {
  late Future<Uint8List?> _foto = _pedir();

  Future<Uint8List?> _pedir() =>
      context.read<IncidenciasController>().leerFoto(widget.id);

  void _ampliar(Uint8List foto) {
    showDialog<void>(
      context: context,
      builder: (contexto) => Dialog.fullscreen(
        backgroundColor: Paleta.tinta,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(child: Image.memory(foto)),
            ),
            SafeArea(
              child: IconButton.filled(
                tooltip: 'Cerrar foto',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(contexto).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _foto,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final foto = estado.data;
        if (foto == null) {
          return OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('No se pudo cargar la foto. Reintentar'),
            onPressed: () => setState(() {
              _foto = _pedir();
            }),
          );
        }
        return Semantics(
          button: true,
          label: 'Ampliar la foto del lugar',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            // Contain keeps the whole photo visible: cover cropped wide
            // or tall images into unrecognizable strips.
            child: Material(
              color: Paleta.niebla,
              child: InkWell(
                onTap: () => _ampliar(foto),
                child: Image.memory(
                  foto,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      const Text('No se puede mostrar esta imagen'),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
