import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/incidencias_controller.dart';
import '../theme/tema.dart';
import '../widgets/avisos.dart';
import '../widgets/comunes.dart';
import 'acceso_screen.dart';
import 'formulario_screen.dart';
import 'listado_screen.dart';
import 'resumen_screen.dart';

/// Estructura principal: navegación entre el listado y el resumen.
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  static const _secciones = [
    (icono: Icons.list_alt, nombre: 'Incidencias'),
    (icono: Icons.bar_chart, nombre: 'Resumen'),
  ];

  int _seccion = 0;

  void _ir(int seccion) => setState(() => _seccion = seccion);

  void _abrir(Widget pantalla) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<IncidenciasController>();
    final amplia = esPantallaAmplia(context);
    final error = controlador.errorCarga;
    final listo = !controlador.cargando && error == null;

    final Widget contenido;
    if (controlador.cargando) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      contenido = MensajeCentral(
        icono: Icons.cloud_off,
        texto: error,
        accion: FilledButton(
          onPressed: controlador.reintentar,
          child: const Text('Reintentar'),
        ),
      );
    } else if (_seccion == 0) {
      contenido = const ListadoScreen();
    } else {
      contenido = ResumenScreen(alElegirZona: () => _ir(0));
    }

    return Scaffold(
      appBar: AppBar(
        title: const _Marca(),
        actions: [
          // En pantalla amplia, reportar va arriba para no tapar el detalle.
          if (amplia && listo)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Paleta.luz,
                  foregroundColor: Paleta.tinta,
                  minimumSize: const Size(64, 40),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Reportar'),
                onPressed: () => _abrir(const FormularioScreen()),
              ),
            ),
          if (controlador.esResponsable)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Paleta.luz),
              icon: const Icon(Icons.logout),
              label: const Text('Salir'),
              onPressed: controlador.cerrarSesion,
            )
          else
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.badge_outlined),
              label: const Text('Responsable'),
              onPressed: () => _abrir(const AccesoScreen()),
            ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (amplia) ...[
              NavigationRail(
                selectedIndex: _seccion,
                onDestinationSelected: _ir,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final s in _secciones)
                    NavigationRailDestination(
                      icon: Icon(s.icono),
                      label: Text(s.nombre),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
            ],
            Expanded(
              child: Column(
                children: [
                  const Avisos(),
                  Expanded(child: contenido),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: listo && !amplia
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Reportar'),
              onPressed: () => _abrir(const FormularioScreen()),
            )
          : null,
      bottomNavigationBar: amplia
          ? null
          : NavigationBar(
              selectedIndex: _seccion,
              onDestinationSelected: _ir,
              destinations: [
                for (final s in _secciones)
                  NavigationDestination(icon: Icon(s.icono), label: s.nombre),
              ],
            ),
    );
  }
}

/// Nombre de la app con los dos recursos que cuida.
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    Widget sello(IconData icono, Color fondo, Color color) => Container(
      width: 26,
      height: 32,
      color: fondo,
      child: Icon(icono, size: 18, color: color),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              sello(Icons.water_drop, Paleta.agua, Colors.white),
              sello(Icons.lightbulb, Paleta.luz, Paleta.tinta),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(child: Text('AquaLuz', overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
