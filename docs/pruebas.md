# Pruebas

## Estado actual

| Caso | Automático | Manual en equipo |
|---|---|---|
| 1. Registro válido | Correcto | Pendiente |
| 2. Registro inválido | Correcto | Pendiente |
| 3. Recuperación de datos | Parcial | Pendiente |
| 4. Flujo central en la segunda plataforma (Android) | No cubierto | Pendiente |

**Automático** significa que se ejecutó el 01/12/2026 en el entorno de pruebas de Flutter, con datos en memoria, o contra los emuladores locales de Firebase. No sustituye la comprobación en un navegador y en Android reales: esa se registra en las filas «Manual» cuando se realice.

## Resultados automáticos

| Comprobación | Resultado | Salida |
|---|---|---|
| `flutter analyze` | Sin problemas | [analisis.txt](evidencias/analisis.txt) |
| `flutter test` | 32 de 32 correctas | [pruebas-app.txt](evidencias/pruebas-app.txt) |
| Reglas de Firestore (emuladores) | 26 comprobaciones, 0 fallas | [pruebas-reglas.txt](evidencias/pruebas-reglas.txt) |

Se vuelven a generar con `python tool/evidencias.py`.

| Archivo de prueba | Cantidad | Qué cubre |
|---|---|---|
| `test/app_test.dart` | 8 | Flujo completo, validación, lista vacía, adaptación, deshacer, resumen |
| `test/logic/incidencias_controller_test.dart` | 6 | Flujo, permisos, fallas de carga y de guardado |
| `test/logic/prioridad_test.dart` | 5 | Días, puntaje, empates, totales y filtros |
| `test/logic/validadores_test.dart` | 4 | Límites de cada campo |
| `test/models/incidencia_test.dart` | 3 | Guardado, recuperación y fechas |
| `test/data/firebase_test.dart` | 3 | Lectura de documentos y mensajes de acceso |
| `test/foto_test.dart` | 2 | Adjuntar foto y rechazar una muy pesada |
| `test/mapa_prioridad_test.dart` | 1 | Reparto del mapa |

---

## Caso 1: registro válido

**Condición inicial:** app abierta con conexión.

**Pasos:** Reportar → Fuga de agua, Laboratorios, «Baño del segundo piso», Alta, «El caño no cierra y el agua corre sin parar.» → Registrar.

**Resultado esperado:** aparece «Incidencia registrada», la ficha figura como Pendiente y reportada hoy, y Laboratorios suma 3 puntos en el resumen.

**Resultado obtenido (automático):** correcto. La prueba «registrar, atender como responsable y ver el resumen» crea el registro y lo encuentra en el listado; las reglas aceptan una incidencia válida (`crear uno`, HTTP 200).

**Evidencia:**

<img src="img/04-formulario-completo.png" alt="Formulario completo" width="240"> <img src="img/05-registro-creado.png" alt="Registro en el listado" width="240"> <img src="img/06-resumen-con-pendiente.png" alt="Resumen actualizado" width="240">

**Resultado obtenido (manual):** _pendiente_

---

## Caso 2: registro inválido

**Condición inicial:** formulario nuevo.

**Pasos:** pulsar Registrar sin completar nada. Luego escribir «ab» en el detalle y «corto» en la descripción.

**Resultado esperado:** no se guarda; cada campo muestra su mensaje. Con textos cortos: «Escribe al menos 3 caracteres» y «Escribe al menos 10 caracteres».

**Resultado obtenido (automático):** correcto. La prueba «un formulario vacío muestra los errores y no guarda» encuentra los cinco mensajes; las pruebas de validadores comprueban los límites; el servidor rechaza datos inválidos (`detalle-corto`, `descripcion-larga`, `zona-inventada`, `campo-extra`: HTTP 403).

**Evidencia:**

<img src="img/03-formulario-errores.png" alt="Mensajes de validación" width="240">

**Resultado obtenido (manual):** _pendiente_

---

## Caso 3: recuperación de datos

**Condición inicial:** al menos una incidencia registrada, en modo normal (sin `DEMO`).

**Pasos:**

1. Anotar las incidencias visibles y capturar la pantalla.
2. En la web, recargar la página. En Android, cerrar la app desde las aplicaciones recientes y abrirla.
3. Comparar.

**Resultado esperado:** se muestran los mismos registros, con sus estados y fotos.

**Resultado obtenido (automático):** parcial. Se comprobó que una incidencia se guarda y se recupera sin perder datos y que los documentos de Firestore se leen correctamente. La recarga y el reinicio reales no se automatizan.

**Evidencia manual:** guardar como `evidencias/caso3-antes.png` y `evidencias/caso3-despues.png`.

**Resultado obtenido (manual):** _pendiente_

---

## Caso 4: flujo central en la segunda plataforma

**Condición inicial:** app instalada en Android y cuenta de responsable creada.

**Pasos:**

1. Registrar una incidencia con foto tomada con la cámara.
2. Filtrar por su zona.
3. Entrar como responsable y marcarla como atendida.
4. Abrir el resumen.
5. Abrir la web y buscar la misma incidencia.

**Resultado esperado:** el flujo se completa en Android, la zona deja de sumar esos puntos, aumenta el total de atendidas y la web muestra el mismo registro.

**Resultado obtenido (automático):** el flujo está cubierto en el entorno de pruebas, pero no en Android.

**Evidencia manual:** capturas del equipo o emulador en `evidencias/caso4-*.png`.

**Resultado obtenido (manual):** _pendiente_

---

## Otras comprobaciones

| Situación | Esperado | Automático | Evidencia | Manual |
|---|---|---|---|---|
| Lista sin registros | Mensaje y cómo empezar | Correcto | [captura](img/01-lista-vacia.png) | Pendiente |
| Filtro sin coincidencias | Mensaje y quitar filtros | No cubierto | | Pendiente |
| Pantalla estrecha y amplia | Cambian navegación y distribución | Correcto | [estrecha](img/12-listado.png), [amplia](img/15-amplia-lista-detalle.png) | Pendiente |
| Sin conexión | Aviso y datos guardados | Captura con servicio simulado | [captura](img/18-aviso-sin-conexion.png) | Pendiente |
| Falla de carga | Mensaje y Reintentar | Correcto | [captura](img/19-error-de-carga.png) | Pendiente |
| Falla al guardar | Aviso posterior | Correcto | | Pendiente |
| Quien reporta intenta cambiar el estado | Rechazado | Correcto, app y reglas | [captura](img/07-detalle-sin-permiso.png) | Pendiente |
| Deshacer un cambio de estado | Vuelve al anterior | Correcto | [captura](img/10-atendida-con-deshacer.png) | Pendiente |
| Foto mayor que el límite | Rechazada | Correcto, app y reglas | | Pendiente |
| Cámara en navegador y Android | Pide permiso, captura y adjunta | No cubierto | | Pendiente |

Para probar sin conexión: abrir la app con internet, desconectar (modo avión, o **Red → Sin conexión** en las herramientas de Chrome), registrar una incidencia, comprobar el aviso y reconectar.

## Cómo completar una prueba manual

Reemplazar «_pendiente_» por: fecha, quién probó, equipo o navegador, qué ocurrió, «Correcto» o «Falla», y el enlace a la captura. Actualizar después la tabla del inicio. Si algo falla, anotarlo tal como ocurrió.
