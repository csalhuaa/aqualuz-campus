# AquaLuz Campus

App para **reportar fugas de agua y luces o equipos encendidos** en el campus, darles seguimiento y decidir **qué zona atender primero**. Funciona en Android y en la web desde un mismo proyecto Flutter, con datos compartidos en la nube.

<p>
  <img src="docs/img/12-listado.png" alt="Listado de incidencias" width="240">
  <img src="docs/img/04-formulario-completo.png" alt="Formulario de reporte" width="240">
  <img src="docs/img/14-resumen.png" alt="Resumen con mapa de prioridad" width="240">
</p>

![Pantalla amplia con lista y detalle](docs/img/15-amplia-lista-detalle.png)

**Web:** <https://aqualuz-campus.web.app> · **Android:** APK en la sección Releases del repositorio.

## Qué hace

- Reportar sin crear cuenta, con foto opcional tomada desde la app.
- Consultar y filtrar por estado, zona y tipo.
- Atender y editar incidencias (solo responsables, con correo y contraseña).
- Mostrar un mapa de prioridad por zona y los totales por estado.
- Seguir funcionando sin conexión y sincronizar al recuperarla.
- Adaptar la distribución a pantallas estrechas y amplias.

## Inicio rápido

```bash
flutter pub get
flutter run -d chrome                           # datos reales en Firebase
flutter run -d chrome --dart-define=DEMO=true   # datos de ejemplo, sin servidor
```

En el modo de demostración, el acceso de responsable es `responsable@aqualuz.test` con la contraseña `demo1234`.

## Tecnologías

Flutter 3.47.9 (Dart 3.13.7), `provider`, Cloud Firestore, Firebase Authentication, `camera` e `image_picker`.

## Documentación

El índice completo está en [docs/README.md](docs/README.md).

## Desarrollado por

- Cristian
- Ivan
- Alan
- Francis
