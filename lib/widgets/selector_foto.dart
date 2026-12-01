import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../theme/tema.dart';

/// Tamaño máximo de la foto ya comprimida. Las reglas exigen lo mismo.
const int maxBytesFoto = 700 * 1024;

enum OrigenFoto { camara, galeria }

/// Devuelve la foto elegida, o `null` si la persona cancela.
typedef ElegirFoto = Future<Uint8List?> Function(OrigenFoto origen);

/// Abre la cámara o los archivos y reduce la imagen antes de entregarla.
Future<Uint8List?> elegirFotoDelDispositivo(OrigenFoto origen) async {
  final archivo = await ImagePicker().pickImage(
    source: origen == OrigenFoto.camara
        ? ImageSource.camera
        : ImageSource.gallery,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 60,
  );
  return archivo?.readAsBytes();
}

/// Foto opcional del formulario, con vista previa.
class SelectorFoto extends StatefulWidget {
  const SelectorFoto({super.key, required this.alCambiar});

  final ValueChanged<Uint8List?> alCambiar;

  @override
  State<SelectorFoto> createState() => _SelectorFotoState();
}

class _SelectorFotoState extends State<SelectorFoto> {
  Uint8List? _foto;
  String? _error;

  Future<void> _elegir(OrigenFoto origen) async {
    final elegir = context.read<ElegirFoto>();
    Uint8List? foto;
    String? error;
    try {
      foto = await elegir(origen);
      if (foto == null) return;
      if (foto.length > maxBytesFoto) {
        error = 'La foto es demasiado pesada. Elige otra';
        foto = null;
      }
    } catch (_) {
      error = 'No se pudo abrir la foto. Revisa los permisos';
    }
    if (!mounted) return;
    setState(() {
      _error = error;
      if (foto != null) _foto = foto;
    });
    widget.alCambiar(_foto);
  }

  void _quitar() {
    setState(() => _foto = null);
    widget.alCambiar(null);
  }

  @override
  Widget build(BuildContext context) {
    final foto = _foto;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Foto del lugar (opcional)', style: rotulo(22)),
        if (foto != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              foto,
              height: 200,
              fit: BoxFit.cover,
              semanticLabel: 'Foto elegida',
              errorBuilder: (_, _, _) =>
                  const Text('No se puede mostrar esta imagen'),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // En la web el navegador ya ofrece la cámara al elegir archivo.
            if (!kIsWeb)
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Tomar foto'),
                onPressed: () => _elegir(OrigenFoto.camara),
              ),
            OutlinedButton.icon(
              icon: const Icon(Icons.image_outlined),
              label: const Text('Elegir imagen'),
              onPressed: () => _elegir(OrigenFoto.galeria),
            ),
            if (foto != null)
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Quitar foto'),
                onPressed: _quitar,
              ),
          ],
        ),
        if (error != null)
          Text(error, style: const TextStyle(color: Paleta.alerta)),
      ],
    );
  }
}
