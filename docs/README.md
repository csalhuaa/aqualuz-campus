# Documentación de AquaLuz Campus

| Documento | Responde a |
|---|---|
| [Alcance](alcance.md) | ¿Qué problema resuelve y qué incluye? |
| [Manual de uso](manual-de-uso.md) | ¿Cómo se usa, pantalla por pantalla? |
| [Diseño de la interfaz](diseno.md) | ¿Por qué se ve así y cómo se adapta? |
| [Arquitectura](arquitectura.md) | ¿Cómo está construida? |
| [Datos y seguridad](datos-y-seguridad.md) | ¿Qué se guarda, dónde y quién puede cambiarlo? |
| [Instalación y ejecución](instalacion.md) | ¿Cómo se pone en marcha? |
| [Pruebas](pruebas.md) | ¿Qué se comprobó y qué falta? |
| [Proceso de desarrollo](desarrollo.md) | ¿Qué se hizo, qué falló y qué queda pendiente? |

## Carpetas de apoyo

- [`img/`](img/): capturas de la app generadas con `flutter test tool/capturas_test.dart --update-goldens`. Usan datos de ejemplo y se dibujan en el entorno de pruebas de Flutter, no en un equipo físico.
- [`evidencias/`](evidencias/): salidas del análisis y de las pruebas automáticas, generadas con `python tool/evidencias.py`.
