# AquaLuz Campus: alcance del proyecto

**Sector:** Ambiente. **Plataformas:** Android y web desde un mismo proyecto Flutter.

## Necesidad

Las fugas de agua y las luces o equipos encendidos sin uso no tienen seguimiento en el campus, y no se sabe qué atender primero.

## Usuarios

| Rol | Acceso | Qué puede hacer |
|---|---|---|
| Persona que reporta (estudiante, docente o trabajador) | Sin crear cuenta | Registrar incidencias, consultarlas, filtrarlas y ver el resumen |
| Responsable de mantenimiento o del equipo ambiental | Correo y contraseña | Todo lo anterior, además de editar y cambiar el estado |

## Entidad principal: incidencia

| Campo | Valores |
|---|---|
| Tipo | Fuga de agua; luz o equipo encendido |
| Zona | Pabellón de aulas, Laboratorios, Biblioteca, Comedor, Servicios higiénicos, Áreas verdes, Oficinas administrativas |
| Detalle del lugar | Texto obligatorio (3 a 80 caracteres) |
| Gravedad | Baja, media, alta |
| Descripción | Texto obligatorio (10 a 300 caracteres) |
| Estado | Pendiente, en proceso, atendida |
| Fechas | Reporte y atención |
| Foto | Opcional, se adjunta al reportar; comprimida, hasta 700 KB |

## Flujo que se demuestra

Registrar una incidencia → filtrar por zona, estado o tipo → marcarla como atendida → ver el cambio en el resumen.

## Indicador y decisión

Incidencias sin atender por zona y días de espera. La prioridad de una zona es la suma, sobre sus incidencias sin atender, de:

`peso de la gravedad (baja 1, media 2, alta 3) × (1 + días sin atender)`

La zona con mayor puntaje se atiende primero.

## Vistas

Listado, formulario y resumen. En pantalla ancha, el listado muestra además el detalle a un lado. El responsable tiene una pantalla de acceso.

## Persistencia

Cloud Firestore, compartido entre Android y web, con caché local.

## Ampliaciones

Incluidas: mapa de prioridad en el resumen y foto opcional del lugar. La foto se guarda en Cloud Firestore, en una colección aparte, y se descarga solo al abrir el detalle.

## Fuera de alcance

Registro de usuarios desde la app, mapas, GPS y notificaciones. Es un prototipo con datos de ejemplo, sin conexión con las oficinas reales de la universidad.
