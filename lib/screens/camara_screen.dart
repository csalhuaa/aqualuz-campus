import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Cámara dentro de la app, igual en Android y en la web. Al cerrarse entrega
/// la foto aceptada, o `null`.
class CamaraScreen extends StatefulWidget {
  const CamaraScreen({super.key});

  @override
  State<CamaraScreen> createState() => _CamaraScreenState();
}

class _CamaraScreenState extends State<CamaraScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _camaras = const [];
  int _indice = 0;
  CameraController? _camara;
  Uint8List? _foto;
  String? _error;
  bool _disparando = false;

  /// Cada apertura invalida las anteriores que sigan en curso.
  int _apertura = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _abrir();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _apertura++;
    _camara?.dispose();
    super.dispose();
  }

  /// La cámara se libera al salir de la app y se recupera al volver.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused) {
      _cerrar();
    } else if (estado == AppLifecycleState.resumed &&
        _camara == null &&
        _foto == null &&
        _error == null) {
      _abrir();
    }
  }

  void _cerrar() {
    _apertura++;
    final anterior = _camara;
    if (anterior == null) return;
    setState(() => _camara = null);
    unawaited(anterior.dispose());
  }

  Future<void> _abrir() async {
    final turno = ++_apertura;
    CameraController? nueva;
    try {
      if (_camaras.isEmpty) {
        _camaras = await availableCameras();
        // Para fotografiar el lugar conviene empezar por la cámara trasera.
        final trasera = _camaras.indexWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
        );
        _indice = trasera < 0 ? 0 : trasera;
      }
      if (_camaras.isEmpty) {
        _fallar(turno, 'No se encontró ninguna cámara en este equipo');
        return;
      }
      // Resolución moderada para que la foto pese poco.
      nueva = CameraController(
        _camaras[_indice],
        ResolutionPreset.high,
        enableAudio: false,
      );
      await nueva.initialize();
      if (!mounted || turno != _apertura) {
        await nueva.dispose();
        return;
      }
      setState(() => _camara = nueva);
    } on CameraException catch (error) {
      await nueva?.dispose();
      _fallar(
        turno,
        error.code.contains('AccessDenied') || error.code.contains('permission')
            ? 'Falta el permiso de la cámara. Actívalo y vuelve a intentar'
            : 'No se pudo abrir la cámara',
      );
    } catch (_) {
      await nueva?.dispose();
      _fallar(turno, 'No se pudo abrir la cámara');
    }
  }

  void _fallar(int turno, String mensaje) {
    if (!mounted || turno != _apertura) return;
    setState(() => _error = mensaje);
  }

  void _reintentar() {
    setState(() => _error = null);
    _abrir();
  }

  void _cambiar() {
    _cerrar();
    _indice = (_indice + 1) % _camaras.length;
    _abrir();
  }

  Future<void> _disparar() async {
    final camara = _camara;
    if (camara == null || _disparando) return;
    setState(() => _disparando = true);
    try {
      final archivo = await camara.takePicture();
      final bytes = await archivo.readAsBytes();
      if (!mounted) return;
      _cerrar();
      setState(() => _foto = bytes);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo tomar la foto');
    } finally {
      if (mounted) setState(() => _disparando = false);
    }
  }

  void _repetir() {
    setState(() => _foto = null);
    _abrir();
  }

  @override
  Widget build(BuildContext context) {
    final foto = _foto;
    final error = _error;
    final camara = _camara;

    final Widget vista;
    if (foto != null) {
      vista = Image.memory(foto, semanticLabel: 'Foto tomada');
    } else if (error != null) {
      vista = Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Icon(Icons.no_photography, color: Paleta.luz, size: 56),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            FilledButton(
              style: _botonClaro,
              onPressed: _reintentar,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    } else if (camara != null) {
      vista = CameraPreview(camara);
    } else {
      vista = const CircularProgressIndicator(color: Paleta.luz);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Foto del lugar')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: Center(child: vista)),
            Container(
              color: Paleta.tinta,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: foto != null
                  ? Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          icon: const Icon(Icons.replay),
                          label: const Text('Repetir'),
                          onPressed: _repetir,
                        ),
                        FilledButton.icon(
                          style: _botonClaro,
                          icon: const Icon(Icons.check),
                          label: const Text('Usar foto'),
                          onPressed: () => Navigator.of(context).pop(foto),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 24,
                      children: [
                        // Hueco que mantiene centrado el disparador.
                        const SizedBox(width: 48),
                        _Disparador(
                          alTocar: camara == null || _disparando
                              ? null
                              : _disparar,
                        ),
                        SizedBox(
                          width: 48,
                          child: camara != null && _camaras.length > 1
                              ? IconButton(
                                  tooltip: 'Cambiar de cámara',
                                  color: Colors.white,
                                  icon: const Icon(Icons.cameraswitch),
                                  onPressed: _cambiar,
                                )
                              : null,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

final _botonClaro = FilledButton.styleFrom(
  backgroundColor: Paleta.luz,
  foregroundColor: Paleta.tinta,
);

class _Disparador extends StatelessWidget {
  const _Disparador({required this.alTocar});

  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Tomar la foto',
      iconSize: 40,
      style: IconButton.styleFrom(
        fixedSize: const Size(76, 76),
        backgroundColor: Paleta.luz,
        foregroundColor: Paleta.tinta,
        disabledBackgroundColor: Paleta.tintaSuave,
        side: const BorderSide(color: Colors.white, width: 4),
      ),
      icon: const Icon(Icons.photo_camera),
      onPressed: alTocar,
    );
  }
}
