# Proceso de desarrollo

## Cómo se trabajó

Desarrollo incremental: cada avance se comprobó y se guardó en un commit antes de seguir. Primero la lógica con datos en memoria, después las pantallas y al final el servicio en la nube.

## Etapas

| Fecha | Etapa | Resultado |
|---|---|---|
| 30/11/2026 | Base y alcance | Proyecto Flutter para Android y web; necesidad, usuarios e indicador definidos |
| 30/11/2026 | Modelo y lógica | Entidad, validaciones, filtros, prioridad y sus pruebas |
| 30/11/2026 | Datos y estado | Contratos de repositorio, versión en memoria y controlador |
| 30/11/2026 | Interfaz | Pantallas adaptables, acceso de responsables, identidad visual y mapa de prioridad |
| 30/11/2026 | Nube | Reglas de seguridad probadas en emuladores y conexión con Firebase |
| 30/11/2026 | Foto | Foto opcional guardada en Firestore |
| 01/12/2026 | Mejoras de uso | Cámara dentro de la app, formulario reorganizado y atención más directa |

El detalle de cada cambio está en el historial (`git log`).

## Decisiones principales

| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Datos en la nube (Firestore) | Almacenamiento local en cada equipo | Quien reporta y quien atiende usan equipos distintos |
| Reportar sin cuenta | Registro obligatorio | Menos pasos, más reportes |
| Dos roles | Todos pueden cambiar estados | Evita que se marque como atendido algo sin resolver |
| Foto en Firestore | Firebase Storage | Storage exige plan de pago |
| Zonas fijas | GPS o mapa | Suficiente para decidir dónde atender, sin pedir ubicación |
| Mapa de prioridad | Gráfico de barras | El tamaño muestra de inmediato qué es más urgente |

## Problemas y soluciones

| Problema | Solución |
|---|---|
| El Android SDK estaba en una ruta con espacios | Enlace a una ruta sin espacios y actualización de la configuración |
| Las listas desplegables se desbordaban en pantallas angostas | Selectores visuales con todas las opciones a la vista |
| En la vista amplia el detalle quedaba descentrado y en móvil un filtro se cortaba | Ajuste de la distribución y filtros desplazables |
| Cerrar sesión impedía seguir leyendo | Al salir se abre una sesión anónima en vez de cerrar del todo |
| La web pierde los microsegundos de las fechas y las reglas rechazaban actualizaciones | Al actualizar no se reenvían el autor ni la fecha de reporte |
| La base se crea por defecto en otra región | La región se declaró en `firebase.json` |
| En la web de escritorio no había forma de usar la cámara | Cámara propia con el paquete `camera` |
| Android no compilaba: Kotlin fallaba con el proyecto y la caché de paquetes en discos distintos | `kotlin.incremental=false` en `android/gradle.properties` |
| La foto quedaba escondida al final del formulario | Se movió al inicio y el botón de envío quedó fijo |

## Limitaciones

- Prototipo sin conexión con las oficinas reales de la universidad.
- No hay notificaciones: el responsable debe abrir la app.
- La foto no se puede cambiar ni borrar después de reportar.
- No se borran incidencias desde la app.
- No hay protección contra reportes repetidos o falsos.
- Se descargan todas las incidencias; con muchos registros habría que paginar.
- La primera apertura necesita conexión.
- Solo se contemplan Android y web; la app está en español.
- No se han hecho pruebas con usuarios.

## Mejoras posibles

1. Avisar al responsable cuando llega un reporte.
2. Historial de cambios de cada incidencia y foto de la reparación.
3. Aviso de reportes parecidos en la misma zona.
4. Tiempos de atención por zona en el resumen.
5. App Check y límite de envíos.
6. Paginación y archivo de incidencias antiguas.
