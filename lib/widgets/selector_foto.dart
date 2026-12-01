import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../screens/camara_screen.dart';
import '../theme/tema.dart';

/// Tamaño máximo de la foto ya comprimida. Las reglas exigen lo mismo.
const int maxBytesFoto = 700 * 1024;

enum OrigenFoto { camara, galeria }

/// Devuelve la foto tomada o elegida, o `null` si la persona cancela.
typedef ElegirFoto = Future<Uint8List?> Function(
  BuildContext context,
  OrigenFoto origen,
);

/// Usa la cámara de la app, o los archivos reduciendo antes la imagen.
Future<Uint8List?> elegirFotoDelDispositivo(
  BuildContext context,
  OrigenFoto origen,
) async {
  if (origen == OrigenFoto.camara) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<Uint8List>(builder: (_) => const CamaraScreen()));
  }
  final archivo = await ImagePicker().pickImage(
    source: ImageSource.gallery,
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
      foto = await elegir(context, origen);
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
        // Visor: muestra la foto o invita a tomarla.
        Material(
          color: Paleta.tinta,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 180,
            child: foto != null
                ? Image.memory(
                    foto,
                    fit: BoxFit.contain,
                    semanticLabel: 'Foto elegida',
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        'No se puede mostrar esta imagen',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                : InkWell(
                    onTap: () => _elegir(OrigenFoto.camara),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Icon(Icons.photo_camera, color: Paleta.luz, size: 48),
                        Text(
                          'Una foto ayuda a encontrar el problema',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(foto == null ? 'Tomar foto' : 'Tomar otra'),
                onPressed: () => _elegir(OrigenFoto.camara),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.image_outlined),
                label: const Text('Elegir imagen'),
                onPressed: () => _elegir(OrigenFoto.galeria),
              ),
            ),
          ],
        ),
        if (foto != null)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Quitar foto'),
            onPressed: _quitar,
          ),
        if (error != null)
          Text(error, style: const TextStyle(color: Paleta.alerta)),
      ],
    );
  }
}
