# Documentación de AquaLuz Campus

| Documento | Responde a | Útil para |
|---|---|---|
| [Alcance](alcance.md) | ¿Qué problema resuelve y qué incluye? | Introducción y objetivos |
| [Manual de uso](manual-de-uso.md) | ¿Cómo se usa, pantalla por pantalla? | Descripción de la solución y demostración |
| [Diseño de la interfaz](diseno.md) | ¿Por qué se ve así y cómo se adapta? | Diseño y experiencia de uso |
| [Arquitectura](arquitectura.md) | ¿Cómo está construida? | Desarrollo e implementación |
| [Datos y seguridad](datos-y-seguridad.md) | ¿Qué se guarda, dónde y quién puede cambiarlo? | Persistencia y seguridad |
| [Instalación y ejecución](instalacion.md) | ¿Cómo se pone en marcha? | Reproducir el proyecto |
| [Pruebas](pruebas.md) | ¿Qué se comprobó y qué falta? | Resultados y evidencias |
| [Proceso de desarrollo](desarrollo.md) | ¿Qué se hizo, qué falló y qué queda pendiente? | Metodología, limitaciones y conclusiones |
| [Guía de exposición](exposicion.md) | ¿Cómo presentarlo y qué pueden preguntar? | Presentación oral |

## Carpetas de apoyo

- [`img/`](img/): capturas de la app generadas con `flutter test tool/capturas_test.dart --update-goldens`. Usan datos de ejemplo y se dibujan en el entorno de pruebas de Flutter, no en un equipo físico.
- [`evidencias/`](evidencias/): salidas del análisis y de las pruebas automáticas, generadas con `python tool/evidencias.py`.
